#Requires -Version 7.0
<#
.SYNOPSIS
    The window timings (Dec 7 2026, QA; the director: "check timings ... Clunky could mean that we aren't building it
    responsive"; "compare these actions to vanilla as well"): win_timing.txt at 4K and in a 1280x800 window, each size
    on a fresh throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Hell, deleted after), with wt_drive.ps1 started
    beside the game for the real mouse and keyboard. ModOptions.ini, options.ini and latestSave.ini are put back after
    each size. The WT lines are written to qa/regression/<date>_win_timing_<size>.txt.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/wt_run.ps1 [-Only 4k|deck] [-Manifest <txt>]
#>
param([string]$Only = "", [string]$Manifest = "", [string]$Out = "win_timing")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
$latest = "$Z\latestSave.ini"; $latestKeep = [IO.File]::ReadAllBytes($latest)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = if ($Manifest) { $Manifest } else { "$qa\win_timing.txt" }
$save = "$Z\Saves\Sandbox\ZeD-Shots-Hell"
$day = Get-Date -Format yyyy-MM-dd
foreach ($size in @(@{ tag = "4k"; args = @("-Mode", "fullscreen4k") }, @{ tag = "deck"; args = @("-Mode", "windowed", "-Width", "1280", "-Height", "800") })) {
    if ($Only -and $size.tag -ne $Only) { continue }
    $optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
    $drv = $null
    try {
        if (Test-Path $save) { throw "ZeD-Shots-Hell is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText($latest, "ZeD-QA`r`nSandbox")
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        $drv = Start-Process pwsh -ArgumentList @("-NoProfile", "-File", "$qa\wt_drive.ps1") -WindowStyle Hidden -PassThru
        "   the driver runs, pid $($drv.Id)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @($size.args) -ShotSave "ZeD-Shots-Hell" -Report "$reg\$($day)_$($Out)_$($size.tag).md" 2>&1 | Select-Object -Last 12
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        $lines = [regex]::Matches($l, "ZEDQA (wtk|wtp|wtw|wtf|hkit|hs\d) (WT\||PROF\||FAIL|PASS|SKIP|part|window|SHARE|staged|note|the Context|\d+ lines)[^\r\n]*") | ForEach-Object { $_.Value.Substring(6) }
        $lines | Set-Content "$reg\$($day)_$($Out)_$($size.tag).txt"
        $lines | ForEach-Object { "   " + $_ }
    }
    finally {
        if ($drv -and -not $drv.HasExited) { Stop-Process -Id $drv.Id -Force -EA SilentlyContinue; "   the driver stopped" }
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep); [IO.File]::WriteAllBytes($latest, $latestKeep)
            if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        }
        else { "NOT put back: the game still runs (options.ini, ModOptions.ini, latestSave.ini, ZeD-Shots-Hell left)" }
    }
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"WT DONE $(Get-Date -Format HH:mm:ss)"
