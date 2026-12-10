#requires -Version 7.1
<#
.SYNOPSIS
    Reports which browser Windows currently opens http and https links with.

.DESCRIPTION
    Read-only. Asks Windows to resolve the association instead of reading the
    registry. Newer Windows 11 builds keep the live choice under
    UserChoiceLatest and can leave a stale value in the older UserChoice key.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

if (-not $IsWindows) {
    [ordered]@{ reason = 'unsupported-platform' } | ConvertTo-Json
    return
}

if (-not ('MbBrowser.Association' -as [type])) {
    Add-Type -Namespace MbBrowser -Name Association -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("shlwapi.dll", CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
public static extern int AssocQueryString(int flags, int str, string assoc, string extra, System.Text.StringBuilder output, ref uint length);
'@
}

$result = [ordered]@{}
foreach ($scheme in 'http', 'https') {
    $buffer = [System.Text.StringBuilder]::new(1024)
    [uint32]$length = 1024
    # 0x1000 = treat the name as a protocol; 20 = return its ProgId.
    $code = [MbBrowser.Association]::AssocQueryString(0x1000, 20, $scheme, $null, $buffer, [ref]$length)
    $progId = if ($code -eq 0) { $buffer.ToString() } else { $null }
    $product = switch -regex ($progId) {
        '^ChromeHTML' { 'Google Chrome'; break }
        '^MSEdge' { 'Microsoft Edge'; break }
        '^Brave' { 'Brave'; break }
        '^Firefox' { 'Firefox'; break }
        default { 'unknown' }
    }
    $result[$scheme] = [ordered]@{ product = $product; progId = $progId }
}
$result | ConvertTo-Json
