#Requires -Version 7.0
<#
.SYNOPSIS
    Punch 299 after a death (Dec 6 2026, QA): respawn_traits.lua (tag rspt) at 4K and in a 1280x800 window, each size on
    a fresh throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Respawn, deleted after: the character dies in it).
    ZeD alone with the QA save's own mod list. ModOptions.ini and options.ini are put back after each size.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/respawn_traits_run.ps1 [-Only 4k|deck]
#>
param([string]$Only = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = "$qa\respawn_traits_zed.txt"
$save = "$Z\Saves\Sandbox\ZeD-Shots-Respawn"
foreach ($size in @(@{ tag = "4k"; args = @("-Mode", "fullscreen4k") }, @{ tag = "deck"; args = @("-Mode", "windowed", "-Width", "1280", "-Height", "800") })) {
    if ($Only -and $size.tag -ne $Only) { continue }
    $optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
    try {
        if (Test-Path $save) { throw "ZeD-Shots-Respawn is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @($size.args) -ShotSave "ZeD-Shots-Respawn" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_respawn_traits_$($size.tag).md" 2>&1 | Select-Object -Last 2
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA rspt [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(11) }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep)
            if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        }
        else { "NOT put back: the game still runs (options.ini, ModOptions.ini, ZeD-Shots-Respawn left)" }
    }
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"RESPAWN TRAITS DONE $(Get-Date -Format HH:mm:ss)"
