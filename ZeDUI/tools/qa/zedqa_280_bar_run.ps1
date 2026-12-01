#Requires -Version 7.0
<#
.SYNOPSIS
    Punch list 280 at the main menu with a real mouse click (Dec 1 2026, QA): zedqa_menu_mods_run.ps1 runs
    zedqa_280_bar.lua; when the script prints "ZEDQA q280 CLICK x y", this gives a left click there (only with the game
    in front, as zedqa_run.ps1's start click). [-Width 1280 -Height 800] for the window; fullscreen 4K otherwise.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/zedqa_280_bar_run.ps1
#>
param([int]$Width = 0, [int]$Height = 0)
$qa = $PSScriptRoot; $Z = "$env:USERPROFILE\Zomboid"; $Console = "$Z\console.txt"
$args2 = @("-NoProfile", "-File", "$qa\zedqa_menu_mods_run.ps1", "-ModList", "$qa\zed_only_mods.txt", "-Script", "$qa\zedqa_280_bar.lua", "-Tag", "q280", "-TimeoutSec", "300")
if ($Width -gt 0) { $args2 += @("-Width", "$Width", "-Height", "$Height") }
$out = "$env:TEMP\zedqa_280_run.txt"
$p = Start-Process pwsh -ArgumentList $args2 -RedirectStandardOutput $out -PassThru -WindowStyle Hidden
if (-not ('ZedQa280Input' -as [type])) {
    Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedQa280Input {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
}
"@
}
[void][ZedQa280Input]::SetProcessDPIAware()
$t0 = Get-Date; $clicked = $false
$clickFiles = @("$Z\mod_storage\zed_ui\zedqa_click.txt", "$Z\Lua\zedqa_click.txt")
while (-not $p.HasExited -and ((Get-Date) - $t0).TotalSeconds -lt 600) {
    Start-Sleep -Seconds 2
    if ($clicked) { continue }
    # (the script writes zedqa_click.txt: the console reaches the disk late while the game runs)
    $l = ""
    foreach ($cf in $clickFiles) { if ((Test-Path $cf) -and (Get-Item $cf).LastWriteTime -gt $t0) { $l = Get-Content $cf -Raw } }
    $m = [regex]::Match([string]$l, 'CLICK (\d+) (\d+)')
    if (-not $m.Success) { continue }
    $g = Get-Process ProjectZomboid64 -EA SilentlyContinue | Select-Object -First 1
    if (-not $g -or $g.StartTime -lt $t0) { continue }
    try { & "$qa\pzfront.ps1" | Out-Null } catch { }
    Start-Sleep -Milliseconds 500
    $fg = [uint32]0
    [void][ZedQa280Input]::GetWindowThreadProcessId([ZedQa280Input]::GetForegroundWindow(), [ref]$fg)
    if ($fg -ne [uint32]$g.Id) { "no click yet $(Get-Date -Format HH:mm:ss): the game is not the front window (trying again)"; continue }
    # (the script's numbers are the game's own pixels: in a window they start at its client area)
    $pt = New-Object ZedQa280Input+POINT; $pt.X = [int]$m.Groups[1].Value; $pt.Y = [int]$m.Groups[2].Value
    [void][ZedQa280Input]::ClientToScreen($g.MainWindowHandle, [ref]$pt)
    # (the game takes a click only after the pointer has moved onto the spot: move, move a little, press, release)
    [void][ZedQa280Input]::SetCursorPos($pt.X - 2, $pt.Y - 2); Start-Sleep -Milliseconds 400
    [void][ZedQa280Input]::SetCursorPos($pt.X, $pt.Y); Start-Sleep -Milliseconds 300
    [ZedQa280Input]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 250
    [ZedQa280Input]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    "clicked the Z at $($pt.X),$($pt.Y)"; $clicked = $true
}
$p.WaitForExit()
foreach ($cf in $clickFiles) { if (Test-Path $cf) { Remove-Item $cf -Force } }
if (-not $clicked) { "no click was given (the script's click file never came, or the game never came to the front)" }
Get-Content $out | Select-Object -Last 2
$l = ([IO.File]::ReadAllText($Console)) -replace "`0", ""
[regex]::Matches($l, "ZEDQA q280 [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(11) }
