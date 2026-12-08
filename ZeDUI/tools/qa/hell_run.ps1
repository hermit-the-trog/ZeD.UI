#Requires -Version 7.0
<#
.SYNOPSIS
    The hellscape stress pass (Dec 7 2026, QA; the director: "We want to bog it down"): hell.txt at 4K and in a 1280x800
    window, each size on a fresh throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Hell, deleted after: the world
    is filled with cars, zombies, corpses and items). ModOptions.ini, options.ini and latestSave.ini are put back after
    each size.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/hell_run.ps1 [-Only 4k|deck] [-Manifest <txt>]
#>
#   (Dec 7 2026) with $env:ZEDQA_ZDIR set (a separate game folder made by tag_stage.ps1, a tagged build in its mods/), the
#   save, settings and console are that folder's; the scripts and reports stay in the repo. -Out names the reports.
param([string]$Only = "", [string]$Manifest = "", [string]$Out = "hell")
$repo = "$env:USERPROFILE\Zomboid"; $qa = "$repo\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$repo\mods\ZeD-UI\ZeDUI\qa\regression"
$Z = $(if ($env:ZEDQA_ZDIR) { $env:ZEDQA_ZDIR } else { $repo })
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
$latest = "$Z\latestSave.ini"; $latestKeep = [IO.File]::ReadAllBytes($latest)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = if ($Manifest) { $Manifest } else { "$qa\hell.txt" }
$save = "$Z\Saves\Sandbox\ZeD-Shots-Hell"
foreach ($size in @(@{ tag = "4k"; args = @("-Mode", "fullscreen4k") }, @{ tag = "deck"; args = @("-Mode", "windowed", "-Width", "1280", "-Height", "800") })) {
    if ($Only -and $size.tag -ne $Only) { continue }
    $optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
    try {
        if (Test-Path $save) { throw "ZeD-Shots-Hell is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText($latest, "ZeD-QA`r`nSandbox")
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @($size.args) -ShotSave "ZeD-Shots-Hell" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_$($Out)_$($size.tag).md" 2>&1 | Select-Object -Last 14
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA (hkit|hs\d|hmv) (FRAME|SHARE|STOP|SKIP|staged|FAIL|PASS|items|safe|live)[^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep); [IO.File]::WriteAllBytes($latest, $latestKeep)
            if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        }
        else { "NOT put back: the game still runs (options.ini, ModOptions.ini, latestSave.ini, ZeD-Shots-Hell left)" }
    }
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"HELL DONE $(Get-Date -Format HH:mm:ss)"
