#Requires -Version 7.0
<#
.SYNOPSIS
    Hotfix 1.0.25.1 (Dec 9 2026, QA, Hermit: "Yes"): ZeD's Workshop window on 42.23 RC3, with Steam on, at 4K.

.DESCRIPTION
    The uploader page exists only in Steam mode, and with Steam on the game would load the Workshop downloads of ZeD
    (stable 3848838351, Unstable 3824968485) before the dev mod, so both are moved aside for the run and put back
    after (as gallery_v4_steam_upload_run.ps1 did on Nov 30). Nothing is uploaded: mu_ws_hotfix.lua never presses
    Upload. Continue loads ZeDQA_tmp_a, a copy of the QA save, removed after. The console is copied to
    $env:TEMP\mws_4k_console.txt and checked for "is not available to mods".
        pwsh -File ZeDUI/tools/qa/zedqa_ws_hotfix_run.ps1      (Steam running, ZEDQA_NOSTEAM unset)
#>
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
$WC = "E:\Project Zomboid\steamapps\workshop\content\108600"
$ids = @("3848838351", "3824968485")
$Hold = "E:\zed_steamrun_hold"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Get-Process steam -EA SilentlyContinue)) { "STOP: Steam is not running"; exit 1 }
foreach ($id in $ids) { if (Test-Path "$Hold\$id") { "STOP: $Hold\$id already there (an earlier run did not put it back)"; exit 1 } }
if (Test-Path "$Z\Saves\Sandbox\ZeDQA_tmp_a") { "STOP: Saves/Sandbox/ZeDQA_tmp_a is already there: look, then delete it"; exit 1 }
Remove-Item Env:ZEDQA_NOSTEAM -EA SilentlyContinue
. "$qa\zedqa_308_common.ps1"
Save-308Settings
$keepLatest = [IO.File]::ReadAllBytes("$Z\latestSave.ini")
$mods = "$env:TEMP\mws_mods.txt"; Set-Content $mods "ZeD_UI"
$moved = @()
$t0 = Get-Date
try {
    New-Item -ItemType Directory -Force $Hold | Out-Null
    foreach ($id in $ids) {
        if (Test-Path "$WC\$id") { Move-Item -LiteralPath "$WC\$id" -Destination "$Hold\$id"; $moved += $id; "moved aside: Workshop download $id -> $Hold\$id" }
    }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Z\Saves\Sandbox\ZeDQA_tmp_a" -Recurse
    [IO.File]::WriteAllText("$Z\latestSave.ini", "ZeDQA_tmp_a`r`nSandbox`r`n")
    "== Workshop window, Steam on, 4K $(Get-Date -Format HH:mm:ss)"
    & pwsh -NoProfile -File "$qa\zedqa_menu_mods_run.ps1" -ModList $mods -Script "$qa\mu_ws_hotfix.lua" -Tag mws -TimeoutSec 300 2>&1
    Stop-308Game $t0
    $l = Read-308Console
    [IO.File]::WriteAllText("$env:TEMP\mws_4k_console.txt", $l)
    "   steam in the log: " + (([regex]::Matches($l, "(?m)^[^\r\n]*(SteamUtils initialised|Steam is not running|zomboid.steam=1)[^\r\n]*") | Select-Object -First 2 | ForEach-Object { $_.Value.Trim() }) -join " / ")
    $loaded = [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*ZeDQA_tmp_a[^\r\n]*").Value
    "   Continue: " + $(if ($loaded) { "the world loaded ($($loaded.Trim()))" } else { "NO world load seen for ZeDQA_tmp_a" })
    $ref = [regex]::Matches($l, "(?m)^.*is not available to mods[^\r\n]*")
    "   refusals in console.txt: $($ref.Count)"
    $ref | Select-Object -First 4 | ForEach-Object { "   ! " + $_.Value.Trim() }
    "   'tried to call nil' in console.txt: " + [regex]::Matches($l, "tried to call nil").Count
    "   loaded from Workshop content (should be none): " + [regex]::Matches($l, "workshop\\content\\108600\\(3848838351|3824968485)").Count
}
finally {
    if (Get-Process ProjectZomboid64 -EA SilentlyContinue) {
        "the game still runs: the Workshop downloads stay at $Hold and ZeDQA_tmp_a stays until it closes; put them back by hand"
    } else {
        foreach ($id in $moved) { Move-Item -LiteralPath "$Hold\$id" -Destination "$WC\$id"; "put back: Workshop download $id (" + (Test-Path "$WC\$id\mods") + ")" }
        if (-not @(Get-ChildItem $Hold -EA SilentlyContinue).Count) { Remove-Item $Hold -EA SilentlyContinue }
        if (Test-Path "$Z\Saves\Sandbox\ZeDQA_tmp_a") { Remove-Item "$Z\Saves\Sandbox\ZeDQA_tmp_a" -Recurse -Force; "   Saves/Sandbox/ZeDQA_tmp_a removed" }
        Restore-308Settings
    }
    [IO.File]::WriteAllBytes("$Z\latestSave.ini", $keepLatest)
    Remove-Item $mods -EA SilentlyContinue
    "latestSave.ini put back: " + ((Get-Content "$Z\latestSave.ini") -join " ") + "; lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "MWS DONE $(Get-Date -Format HH:mm:ss)"
}
