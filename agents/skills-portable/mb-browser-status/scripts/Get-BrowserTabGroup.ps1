#requires -Version 7.1
<#
.SYNOPSIS
    Reports the name and colour of the browser tab group that holds a marked tab.

.DESCRIPTION
    Read-only. The caller first sets a tab's title to a unique marker. This script
    asks Windows (UI Automation) which tab group holds that tab, then renders the
    browser window off screen and samples only the pixels of that group's label.

    It never prints the titles of other tabs, saves no picture unless -ProofPath
    is given, and does not click, type, focus or move anything.

.PARAMETER Marker
    Text that appears only in the title of the tab to find.

.PARAMETER Browser
    Process to search: chrome (default), msedge or brave.

.PARAMETER ProofPath
    Optional PNG path. Saves only the group label, so the colour can be checked by eye.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateLength(6, 80)][string]$Marker,
    [ValidateSet('chrome', 'msedge', 'brave')][string]$Browser = 'chrome',
    [string]$ProofPath
)

$ErrorActionPreference = 'Stop'

if (-not $IsWindows) {
    [ordered]@{ found = $false; reason = 'unsupported-platform' } | ConvertTo-Json
    return
}

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Drawing.Common

if (-not ('MbBrowser.Native' -as [type])) {
    Add-Type -Namespace MbBrowser -Name Native -MemberDefinition @'
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
public struct RECT { public int Left, Top, Right, Bottom; }

[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern System.IntPtr SetThreadDpiAwarenessContext(System.IntPtr value);
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool GetWindowRect(System.IntPtr hWnd, out RECT rect);
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool IsIconic(System.IntPtr hWnd);
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool PrintWindow(System.IntPtr hWnd, System.IntPtr hdc, uint flags);
'@
}

# Per-monitor awareness, so UI Automation and the window rectangle use the same pixels.
[void][MbBrowser.Native]::SetThreadDpiAwarenessContext([System.IntPtr]::new(-4))

function Get-HueName([System.Drawing.Color]$Colour) {
    $max = [Math]::Max($Colour.R, [Math]::Max($Colour.G, $Colour.B))
    $min = [Math]::Min($Colour.R, [Math]::Min($Colour.G, $Colour.B))
    if ($max -eq 0 -or (($max - $min) / $max) -lt 0.15) { return 'grey' }
    $hue = $Colour.GetHue()
    switch ($true) {
        ($hue -lt 15) { return 'red' }
        ($hue -lt 35) { return 'orange' }
        ($hue -lt 70) { return 'yellow' }
        ($hue -lt 168) { return 'green' }
        ($hue -lt 202) { return 'cyan' }
        ($hue -lt 255) { return 'blue' }
        ($hue -lt 300) { return 'purple' }
        ($hue -lt 345) { return 'pink' }
        default { return 'red' }
    }
}

function Get-LabelColour {
    param([System.Drawing.Bitmap]$Window, [System.Drawing.Rectangle]$Area)

    $Area.Intersect([System.Drawing.Rectangle]::new(0, 0, $Window.Width, $Window.Height))
    if ($Area.Width -lt 4 -or $Area.Height -lt 4) { return $null }

    $counts = @{}
    $saturated = 0
    for ($x = $Area.Left; $x -lt $Area.Right; $x++) {
        for ($y = $Area.Top; $y -lt $Area.Bottom; $y++) {
            $pixel = $Window.GetPixel($x, $y)
            $counts[$pixel.ToArgb()] = 1 + $counts[$pixel.ToArgb()]
            if ($pixel.GetSaturation() -gt 0.35 -and $pixel.GetBrightness() -gt 0.2) { $saturated++ }
        }
    }

    $ranked = $counts.GetEnumerator() | Sort-Object Value -Descending
    $total = $Area.Width * $Area.Height
    # The label sits on the tab strip, so a coloured label is the commonest coloured
    # pixel, not always the commonest pixel. With next to no colour the label is grey.
    $pick = $null
    if (($saturated / $total) -gt 0.12) {
        $pick = $ranked | Where-Object {
            $c = [System.Drawing.Color]::FromArgb($_.Key)
            $c.GetSaturation() -gt 0.35 -and $c.GetBrightness() -gt 0.2
        } | Select-Object -First 1
    }
    if (-not $pick) { $pick = $ranked | Select-Object -First 1 }

    $colour = [System.Drawing.Color]::FromArgb($pick.Key)
    [pscustomobject]@{
        name = Get-HueName $colour
        hex  = '#{0:X2}{1:X2}{2:X2}' -f $colour.R, $colour.G, $colour.B
    }
}

$automation = [System.Windows.Automation.AutomationElement]
$byClass = { param($name) [System.Windows.Automation.PropertyCondition]::new($automation::ClassNameProperty, $name) }
$tabItem = [System.Windows.Automation.PropertyCondition]::new(
    $automation::ControlTypeProperty, [System.Windows.Automation.ControlType]::TabItem)

$processIds = @(Get-Process -Name $Browser -ErrorAction SilentlyContinue | ForEach-Object Id)
if (-not $processIds) {
    [ordered]@{ found = $false; reason = 'browser-not-running'; browser = $Browser } | ConvertTo-Json
    return
}

$windows = $automation::RootElement.FindAll('Children', [System.Windows.Automation.Condition]::TrueCondition) |
    Where-Object { $processIds -contains $_.Current.ProcessId }

foreach ($window in $windows) {
    $tabs = @($window.FindAll('Descendants', $tabItem))
    $mine = $tabs | Where-Object { $_.Current.Name -like "*$([WildcardPattern]::Escape($Marker))*" } | Select-Object -First 1
    if (-not $mine) { continue }

    $tabRect = $mine.Current.BoundingRectangle
    $headers = @($window.FindAll('Descendants', (& $byClass 'TabGroupHeader')) | Where-Object {
            [Math]::Abs($_.Current.BoundingRectangle.Top - $tabRect.Top) -lt ($tabRect.Height / 2)
        } | Sort-Object { $_.Current.BoundingRectangle.Left })
    $header = $headers | Where-Object { $_.Current.BoundingRectangle.Left -lt $tabRect.Left } | Select-Object -Last 1

    if ($mine.Current.Name -notmatch 'Part of group (?<title>.*?)(?: - |$)' -or -not $header) {
        [ordered]@{ found = $true; grouped = $false; browser = $Browser } | ConvertTo-Json
        return
    }
    $title = $Matches.title.Trim()
    $baseTitle = $title -replace '^(?:⌛|🔔|✅)\s*', ''
    $status = switch -regex ($title) {
        '^⌛' { 'working'; break }
        '^🔔' { 'needs attention'; break }
        '^✅' { 'finished'; break }
        default { 'none' }
    }

    $colour = $null
    $others = @()
    $colourReason = $null
    $handle = [System.IntPtr]$window.Current.NativeWindowHandle
    if ([MbBrowser.Native]::IsIconic($handle)) {
        $colourReason = 'window-minimised'
    }
    else {
        $bounds = [MbBrowser.Native+RECT]::new()
        [void][MbBrowser.Native]::GetWindowRect($handle, [ref]$bounds)
        $bitmap = [System.Drawing.Bitmap]::new($bounds.Right - $bounds.Left, $bounds.Bottom - $bounds.Top)
        try {
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            $hdc = $graphics.GetHdc()
            $printed = [MbBrowser.Native]::PrintWindow($handle, $hdc, 2)
            $graphics.ReleaseHdc($hdc)
            $graphics.Dispose()

            if (-not $printed) {
                $colourReason = 'window-render-failed'
            }
            else {
                $toArea = {
                    param($rect)
                    [System.Drawing.Rectangle]::new(
                        [int]($rect.Left - $bounds.Left), [int]($rect.Top - $bounds.Top),
                        [int]$rect.Width, [int]$rect.Height)
                }
                $area = & $toArea $header.Current.BoundingRectangle
                $colour = Get-LabelColour -Window $bitmap -Area $area

                # Other groups with the same base name, by position and colour only.
                $position = 0
                $others = @(foreach ($other in $headers) {
                        $position++
                        if ($other.Current.BoundingRectangle.Left -eq $header.Current.BoundingRectangle.Left) { continue }
                        if ($other.Current.Name -notlike "*$baseTitle*") { continue }
                        $sample = Get-LabelColour -Window $bitmap -Area (& $toArea $other.Current.BoundingRectangle)
                        [ordered]@{ groupPosition = $position; colour = $sample.name }
                    })

                if ($ProofPath) {
                    $area.Intersect([System.Drawing.Rectangle]::new(0, 0, $bitmap.Width, $bitmap.Height))
                    $crop = $bitmap.Clone($area, $bitmap.PixelFormat)
                    $crop.Save($ProofPath, [System.Drawing.Imaging.ImageFormat]::Png)
                    $crop.Dispose()
                }
            }
        }
        finally {
            $bitmap.Dispose()
        }
    }

    $ownPosition = 1 + @($headers | Where-Object {
            $_.Current.BoundingRectangle.Left -lt $header.Current.BoundingRectangle.Left
        }).Count

    [ordered]@{
        found             = $true
        grouped           = $true
        browser           = $Browser
        groupName         = $baseTitle
        groupStatus       = $status
        groupColour       = $colour.name
        groupColourHex    = $colour.hex
        colourReason      = $colourReason
        groupPosition     = $ownPosition
        groupsInTabStrip  = $headers.Count
        sameNameGroups    = $others
    } | ConvertTo-Json -Depth 4
    return
}

[ordered]@{ found = $false; reason = 'marker-not-found'; browser = $Browser } | ConvertTo-Json
