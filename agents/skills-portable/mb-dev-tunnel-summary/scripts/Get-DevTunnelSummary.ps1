<#
.SYNOPSIS
    Reports whether a Microsoft Dev Tunnel is running, whether the public can
    reach it, and at what URL.

.DESCRIPTION
    Read-only: it never signs in, creates, hosts, stops or deletes anything.

    Nothing needs configuring. Every tunnel of the signed-in account is
    reported unless -TunnelName narrows the list. The verdicts come from live
    evidence, in this order:

      - the tunnel service (ports, access rules, host connections);
      - `devtunnel ... host` processes on this machine;
      - a request to each local port; and
      - a request to each public URL that carries no credentials.

    A running host process alone does not prove the link works, and the
    service's host count can lag after a host stops. The public request is what
    decides "publicly accessible".

    Covers tunnels made with the devtunnel CLI. Ports forwarded from inside an
    editor may not appear.

.PARAMETER TunnelName
    Report only this tunnel (name, with or without the cluster suffix).

.PARAMETER TimeoutSeconds
    How long to wait for each web request. Default 20.

.PARAMETER Json
    Emit JSON instead of text.

.EXAMPLE
    ./Get-DevTunnelSummary.ps1
.EXAMPLE
    ./Get-DevTunnelSummary.ps1 -TunnelName my-app -Json
#>
#Requires -Version 7.1
[CmdletBinding()]
param(
    [string]$TunnelName,
    [ValidateRange(1, 300)]
    [int]$TimeoutSeconds = 20,
    [switch]$Json
)

$ErrorActionPreference = 'Stop'

function Write-Summary {
    param(
        [Parameter(Mandatory)][string]$Headline,
        [object[]]$Tunnels = @()
    )

    if ($Json) {
        [ordered]@{
            checkedAtUtc = (Get-Date).ToUniversalTime().ToString('o')
            headline     = $Headline
            tunnels      = @($Tunnels)
        } | ConvertTo-Json -Depth 6
        return
    }

    Write-Output $Headline
    foreach ($tunnel in $Tunnels) {
        Write-Output ''
        Write-Output "Tunnel:  $($tunnel.tunnel)"
        Write-Output "Running: $($tunnel.running) - $($tunnel.runningDetail)"
        foreach ($port in $tunnel.ports) {
            Write-Output "  Port $($port.port)"
            Write-Output "    URL:                 $($port.url)"
            Write-Output "    Publicly accessible: $($port.publicAccess) - $($port.publicDetail)"
            Write-Output "    Local service:       $($port.localDetail)"
        }
        if (-not $tunnel.ports) { Write-Output '  No ports, so there is no URL.' }
        Write-Output "Expires: $($tunnel.expires)"
    }
}

function Invoke-DevTunnelJson {
    # The CLI can print notices around the JSON, and plain text on failure.
    param([Parameter(Mandatory)][string[]]$Arguments)

    $raw = (& devtunnel @Arguments --json 2>$null) -join "`n"
    $start = $raw.IndexOf('{')
    $end = $raw.LastIndexOf('}')
    if ($start -lt 0 -or $end -le $start) { return $null }
    try { return $raw.Substring($start, $end - $start + 1) | ConvertFrom-Json } catch { return $null }
}

function Invoke-Probe {
    # One GET with no credentials and no redirect following.
    param([Parameter(Mandatory)][string]$Url, [hashtable]$Headers = @{})

    try {
        $response = Invoke-WebRequest -Uri $Url -Headers $Headers -TimeoutSec $TimeoutSeconds `
            -MaximumRedirection 0 -SkipHttpErrorCheck -SkipCertificateCheck:($Url -like 'https://localhost*') `
            -ErrorAction SilentlyContinue -ErrorVariable probeError
        if ($null -eq $response) {
            return @{ status = 0; location = ''; error = "$($probeError | Select-Object -First 1)" }
        }
        return @{ status = [int]$response.StatusCode; location = "$($response.Headers['Location'])"; error = '' }
    }
    catch {
        return @{ status = 0; location = ''; error = $_.Exception.Message }
    }
}

function Get-LocalState {
    param([int]$Port, [string]$Protocol)

    $scheme = if ($Protocol -eq 'https') { 'https' } else { 'http' }
    $probe = Invoke-Probe -Url "${scheme}://localhost:$Port/"
    if ($probe.status -gt 0) { return @{ up = $true; detail = "answers on localhost:$Port (HTTP $($probe.status))" } }
    return @{ up = $false; detail = "no HTTP answer on localhost:$Port ($($probe.error))" }
}

function Get-PublicState {
    param([string]$Url, [bool]$AnonymousAllowed)

    # The header skips the browser-only warning page that Dev Tunnels shows first.
    $probe = Invoke-Probe -Url $Url -Headers @{ 'X-Tunnel-Skip-AntiPhishing-Page' = 'true' }
    $status = $probe.status

    if ($status -eq 0) {
        return @{ verdict = 'NO'; detail = "the public link did not answer ($($probe.error))" }
    }
    $signInRedirect = $status -in 301, 302, 303, 307, 308 -and
        $probe.location -match 'login\.microsoftonline\.com|github\.com/login|/auth/|tunnels\.api\.visualstudio\.com'
    if ($status -in 401, 403 -or $signInRedirect) {
        return @{ verdict = 'NO'; detail = "private: sign-in required (HTTP $status)" }
    }
    if ($status -ge 500) {
        return @{ verdict = 'NO'; detail = "the tunnel answered with an error (HTTP $status)" }
    }
    if ($status -eq 404 -and -not $AnonymousAllowed) {
        return @{ verdict = 'NO'; detail = 'HTTP 404 and no anonymous access rule' }
    }
    if ($status -ge 400) {
        return @{ verdict = 'UNKNOWN'; detail = "HTTP $status; open the link to see whether the app or the tunnel sent it" }
    }
    if (-not $AnonymousAllowed) {
        return @{ verdict = 'UNKNOWN'; detail = "HTTP $status although no anonymous access rule was found" }
    }
    return @{ verdict = 'YES'; detail = "answered without signing in (HTTP $status)" }
}

if ($null -eq (Get-Command devtunnel -ErrorAction SilentlyContinue)) {
    Write-Summary -Headline 'Dev tunnel: NOT AVAILABLE. The devtunnel CLI is not installed or not on PATH.'
    return
}

$account = (& devtunnel user show 2>&1) -join ' '
if ($account -notmatch 'Logged in as') {
    Write-Summary -Headline 'Dev tunnel: UNKNOWN. Not signed in to Dev Tunnels (run: devtunnel user login).'
    return
}

$hostProcesses = @(Get-Process -Name devtunnel -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match '\shost(\s|$)' })

if ($TunnelName) {
    $ids = @($TunnelName)
}
else {
    $listing = Invoke-DevTunnelJson -Arguments 'list'
    if ($null -eq $listing) {
        Write-Summary -Headline 'Dev tunnel: UNKNOWN. The tunnel list could not be read.'
        return
    }
    $ids = @($listing.tunnels | ForEach-Object { $_.tunnelId } | Where-Object { $_ })
}

if ($ids.Count -eq 0) {
    $headline = 'Dev tunnel: NONE. This account has no tunnels.'
    if ($hostProcesses) { $headline += " Host process(es) still running: PID $($hostProcesses.Id -join ', ')." }
    Write-Summary -Headline $headline
    return
}

$results = foreach ($id in $ids) {
    $tunnel = (Invoke-DevTunnelJson -Arguments 'show', $id).tunnel
    if ($null -eq $tunnel) {
        [ordered]@{
            tunnel = $id; running = 'UNKNOWN'; runningDetail = 'the tunnel could not be read (it may not exist)'
            ports = @(); expires = 'unknown'
        }
        continue
    }

    $shortName = ($tunnel.tunnelId -split '\.')[0]
    $pattern = "\shost\s+$([regex]::Escape($shortName))(\.\w+)?(\s|$)"
    $localHosts = @($hostProcesses | Where-Object { $_.CommandLine -match $pattern })
    $connections = [int]$tunnel.hostConnections

    $ports = foreach ($entry in @($tunnel.ports)) {
        if ($null -eq $entry) { continue }
        # A rule on the port or on the whole tunnel can open it.
        $rules = @($tunnel.accessControl) + @($entry.accessControl)
        $portRules = (Invoke-DevTunnelJson -Arguments 'access', 'list', $id, '-p', "$($entry.portNumber)").accessControlEntries
        $rules += @($portRules)
        $anonymous = [bool]($rules | Where-Object { $_.type -eq 'Anonymous' -and -not $_.isDeny -and $_.scopes -contains 'connect' })

        $url = "$($entry.portUri)".TrimEnd('/')
        $local = Get-LocalState -Port $entry.portNumber -Protocol $entry.protocol
        $public = if ($url) { Get-PublicState -Url $url -AnonymousAllowed $anonymous }
        else { @{ verdict = 'NO'; detail = 'the service gave no URL (the tunnel has probably never been hosted)' } }

        [ordered]@{
            port         = $entry.portNumber
            url          = $url
            anonymous    = $anonymous
            publicAccess = $public.verdict
            publicDetail = $public.detail
            localUp      = $local.up
            localDetail  = $local.detail
        }
    }
    $ports = @($ports)
    $reachable = [bool]($ports | Where-Object { $_.publicAccess -eq 'YES' })

    $pids = $localHosts.Id -join ', '
    if ($localHosts -and $connections -gt 0) {
        $running = 'YES'; $detail = "hosted on this machine (PID $pids), connected to the service"
    }
    elseif ($localHosts) {
        $running = if ($reachable) { 'YES' } else { 'STUCK' }
        $detail = "host process alive (PID $pids) but the service reports no host connection"
    }
    elseif ($connections -gt 0) {
        $running = if ($reachable) { 'YES' } else { 'UNKNOWN' }
        $detail = 'no host process here; the service reports a host (another machine, or one that has just stopped)'
    }
    else {
        $running = 'NO'; $detail = 'no host process here and the service reports no host connection'
    }

    [ordered]@{
        tunnel = $tunnel.tunnelId; running = $running; runningDetail = $detail
        ports = $ports; expires = "$($tunnel.tunnelExpiration)"
    }
}
$results = @($results)

$open = @($results | ForEach-Object { $_.ports } | Where-Object { $_.publicAccess -eq 'YES' })
$headline = if ($open) { "Dev tunnel: PUBLIC at $($open.url -join ', ')" }
elseif ($results | Where-Object { $_.running -eq 'STUCK' }) { 'Dev tunnel: NOT PUBLIC. A host process is running but looks stuck.' }
elseif ($results | Where-Object { $_.running -eq 'YES' }) { 'Dev tunnel: RUNNING, but public access was not confirmed.' }
else { 'Dev tunnel: NOT PUBLIC. See the detail below.' }

Write-Summary -Headline $headline -Tunnels $results
