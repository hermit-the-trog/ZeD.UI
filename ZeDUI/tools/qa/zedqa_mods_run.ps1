#Requires -Version 7.0
<#
.SYNOPSIS
    The regression with other Workshop mods on (Oct 24 2026, before a public
    test: "run tests with the popular mods on").

.DESCRIPTION
    Takes a copy of the ZeD-QA save, writes the save's mod list as -ModList (one
    mod id per line, requirements first) with ZeD_UI after them (or first with
    -ZeDFirst), runs zedqa_run.ps1 (-Mode, -Manifest passed on) and always puts
    the ZeD-QA save back from the copy afterwards, so the other mods leave no
    trace in it (a killed run's copy is put back by the next run, whichever
    script that is). The main menu's mod list (mods/default.txt) is not touched.
    Ends with the runner's exit code (0 every script passed, 1 not, 2 not started).
    The report goes to ZeDUI/qa/regression/<yyyy-MM-dd_HHmm>_mods_<mode>.md,
    with the mod list beside it (.mods.txt).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ModList,
    [ValidateSet("windowed", "fullscreen4k")][string]$Mode = "windowed",
    [string]$Manifest = "",
    [switch]$ZeDFirst,
    [switch]$NoZeD,     # (Nov 8 2026) no ZeD_UI in the list: the ZeD-off baseline (put ZeDQAShim in the list so the bridge runs)
    [int]$Width = 0,    # (Nov 2 2026) windowed only: passed to zedqa_run.ps1 (1280x800 the Deck, 1280x720)
    [int]$Height = 0,
    [switch]$KeepOpen   # (Dec 5 2026, QA) passed on: the game stays open for checks by hand; ZeD-QA comes back at the start of the next run
)
$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$QaDir   = $PSScriptRoot
$QaSave  = "$($env:USERPROFILE)\Zomboid\Saves\Sandbox\ZeD-QA"
$LuaDir  = "$($env:USERPROFILE)\Zomboid\Lua"
$LockFile = "$LuaDir\zedqa.lock"
. (Join-Path $QaDir "zedqa_lib.ps1")
$stamp   = Get-Date -Format "yyyy-MM-dd_HHmm"
$Report  = [System.IO.Path]::GetFullPath((Join-Path $QaDir "..\..\qa\regression\${stamp}_mods_$Mode.md"))

if (Test-GameRunning) { Write-Output "not starting: the game is running"; exit 2 }
$ids = @(Get-Content $ModList | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne "ZeD_UI" })
$all = $(if ($NoZeD) { $ids } elseif ($ZeDFirst) { @("ZeD_UI") + $ids } else { $ids + @("ZeD_UI") })
$txt = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($all | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
[System.IO.File]::WriteAllText("$Report.mods.txt", $txt, $Utf8NoBom)

$held = Enter-Lock "zedqa_mods_run.ps1"   # (the runner, called below in this same process, uses it too)
if ($held) { Write-Output "not starting: $LockFile says $held"; exit 2 }
$code = 1
try {
    Restore-Left
    Save-KeptFolder $QaSave
    Write-Output "zedqa_mods_run: $($ids.Count) mods + $(if ($NoZeD) { 'no ZeD' } elseif ($ZeDFirst) { 'ZeD_UI first' } else { 'ZeD_UI last' }); ZeD-QA kept aside"
    [System.IO.File]::WriteAllText((Join-Path $QaSave "mods.txt"), $txt, $Utf8NoBom)
    $a = @{ Mode = $Mode; Report = $Report }
    if ($Manifest) { $a.Manifest = $Manifest }
    if ($Width -gt 0) { $a.Width = $Width; $a.Height = $Height }
    if ($KeepOpen) { $a.KeepOpen = $true }
    # (Nov 17 2026, the director: the vanilla baseline is taken at the vanilla game's default font setting, 6 "Scale with
    # window height", not the 19px every ZeD run pins)
    $fontWas = $env:ZEDQA_FONTSIZE
    if ($NoZeD -and -not $fontWas) { $env:ZEDQA_FONTSIZE = "6" }
    try { & (Join-Path $QaDir "zedqa_run.ps1") @a 2>&1 | ForEach-Object { Write-Output $_ }; $code = $LASTEXITCODE }
    finally { $env:ZEDQA_FONTSIZE = $fontWas }
}
finally {
    if (Test-GameRunning) { Write-Output "zedqa_mods_run: the game is still running; ZeD-QA comes back at the start of the next run, of any of these scripts" }
    else { Invoke-PutBack "the ZeD-QA save" { Restore-KeptFolder $QaSave } }
    Exit-Lock "zedqa_mods_run.ps1"
}
exit $code
