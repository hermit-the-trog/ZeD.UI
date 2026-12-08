#Requires -Version 7.0
<#
.SYNOPSIS
    What the game's hidden windows cost under ZeD, lag first (Dec 7 2026, QA; measuring only, Build trims after):
    hui.txt at 4K on a throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Hell, deleted after: the hellscape's
    steps 1 and 2 are staged in it), with wt_drive.ps1 beside the game for the real Tab key. ModOptions.ini,
    options.ini and latestSave.ini are put back after.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hui_run.ps1
    The second measuring (Dec 7 2026, Build's fixes 1 to 4): -Manifest hui2.txt -Tag hui2 -Out hidden_ui2
#>
param([string]$Manifest = "hui.txt", [string]$Tag = "hui", [string]$Out = "hidden_ui")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$save = "$Z\Saves\Sandbox\ZeD-Shots-Hell"
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
$latest = "$Z\latestSave.ini"; $latestKeep = [IO.File]::ReadAllBytes($latest)
$optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
$day = Get-Date -Format yyyy-MM-dd
$drv = $null
try {
    if (Test-Path $save) { throw "ZeD-Shots-Hell is already there: look, then delete it" }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    $drv = Start-Process pwsh -ArgumentList @("-NoProfile", "-File", "$qa\wt_drive.ps1") -WindowStyle Hidden -PassThru
    "   the driver runs, pid $($drv.Id)"
    & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$Manifest" -Mode fullscreen4k -ShotSave "ZeD-Shots-Hell" -Report "$reg\$($day)_$($Out)_4k.md" 2>&1 | Select-Object -Last 12
    $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
    $lines = [regex]::Matches($l, "ZEDQA ($Tag|hkit) [^\r\n]*") | ForEach-Object { $_.Value.Substring(6) }
    $lines | ForEach-Object { $_ -replace [regex]::Escape($env:USERPROFILE), "%USERPROFILE%" } | Set-Content "$reg\$($day)_$($Out)_4k.txt"
    $lines | Where-Object { $_ -match "^$Tag (SCENE|BEAT|staged|FAIL|PASS|RESULT|NOTE)" } | ForEach-Object { "   " + $_ }
}
finally {
    if ($drv -and -not $drv.HasExited) { Stop-Process -Id $drv.Id -Force -EA SilentlyContinue; "   the driver stopped" }
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep); [IO.File]::WriteAllBytes($latest, $latestKeep)
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
    }
    else { "NOT put back: the game still runs (options.ini, ModOptions.ini, latestSave.ini, ZeD-Shots-Hell left)" }
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"HUI DONE $(Get-Date -Format HH:mm:ss)"
