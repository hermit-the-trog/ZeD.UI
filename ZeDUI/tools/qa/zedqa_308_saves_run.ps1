#Requires -Version 7.0
<#
.SYNOPSIS
    Punch 308 (Dec 9 2026, QA): ZeD's saves on 42.23 RC3, where the game runs its own save calls (ZeD_GameCall.lua).

.DESCRIPTION
    Two throwaway copies of the QA save, Saves/Sandbox/ZeDQA_tmp_a and ZeDQA_tmp_b, latestSave.ini on ZeDQA_tmp_a;
    zedqa_4223_saves.lua through zedqa_menu_mods_run.ps1 (the Continue card, the Load list with pictures, rename,
    player pick, delete). -Play then presses Play on ZeDQA_tmp_a (flag file Lua/zedqa_play.txt) and reads the load
    from the console. The throwaway saves and latestSave.ini are put back after; the console is copied to
    $env:TEMP\q308s_<size>_console.txt and checked for "is not available to mods".
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/zedqa_308_saves_run.ps1 [-Width 1280 -Height 800] [-Play]
#>
param([int]$Width = 0, [int]$Height = 0, [switch]$Play)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
$size = if ($Width -gt 0) { "${Width}x${Height}" } else { "4k" }
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
$saves = @("ZeDQA_tmp_a", "ZeDQA_tmp_b", "ZeDQA_tmp_b2")
foreach ($n in $saves) { if (Test-Path "$Z\Saves\Sandbox\$n") { "STOP: Saves/Sandbox/$n is already there: look, then delete it"; exit 1 } }
$keepLatest = [IO.File]::ReadAllBytes("$Z\latestSave.ini")
$mods = "$env:TEMP\q308_mods.txt"; Set-Content $mods "ZeD_UI"
. "$qa\zedqa_308_common.ps1"
Save-308Settings
$t0 = Get-Date
try {
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Z\Saves\Sandbox\ZeDQA_tmp_a" -Recurse
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Z\Saves\Sandbox\ZeDQA_tmp_b" -Recurse
    [IO.File]::WriteAllText("$Z\latestSave.ini", "ZeDQA_tmp_a`r`nSandbox`r`n")
    foreach ($d in @("$Z\Lua", "$Z\mod_storage\zed_ui")) { if (Test-Path $d) { Set-Content "$d\zedqa_play.txt" $(if ($Play) { "1" } else { "0" }) } }
    "== q308 saves $size $(if ($Play) { '(with Play)' }) $(Get-Date -Format HH:mm:ss)"
    $a = @("-ModList", $mods, "-Script", "$qa\zedqa_4223_saves.lua", "-Tag", "q4223s", "-TimeoutSec", "300")
    if ($Width -gt 0) { $a += @("-Width", "$Width", "-Height", "$Height") }
    # (with -Play the load runs on after DONE and stops on "click to start", where the bridge never runs: Stop-308Game
    # waits for "game loading took", then closes the game this run started)
    & pwsh -NoProfile -File "$qa\zedqa_menu_mods_run.ps1" @a 2>&1
    Stop-308Game $t0
    $l = Read-308Console
    [IO.File]::WriteAllText("$env:TEMP\q308s_${size}_console.txt", $l)
    $ref = [regex]::Matches($l, "(?m)^.*is not available to mods[^\r\n]*")
    "   refusals in console.txt: $($ref.Count)"
    $ref | Select-Object -First 4 | ForEach-Object { "   ! " + $_.Value.Trim() }
    if ($Play) {
        "   load of ZeDQA_tmp_a: " + $(if ($l -match "Loading WorldDictionary") { "the world loaded (Loading WorldDictionary)" } elseif ($l -match "ZeDQA_tmp_a") { "named in the console, no world load seen" } else { "not seen" })
    }
}
finally {
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        foreach ($n in $saves) { if (Test-Path "$Z\Saves\Sandbox\$n") { Remove-Item "$Z\Saves\Sandbox\$n" -Recurse -Force; "   Saves/Sandbox/$n removed" } }
    } else { "NOT put back: the game still runs (the throwaway saves left)" }
    Restore-308Settings
    [IO.File]::WriteAllBytes("$Z\latestSave.ini", $keepLatest)
    foreach ($d in @("$Z\Lua", "$Z\mod_storage\zed_ui")) { Remove-Item "$d\zedqa_play.txt" -EA SilentlyContinue }
    Remove-Item $mods -EA SilentlyContinue
    "latestSave.ini put back; lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "Q308 SAVES DONE $(Get-Date -Format HH:mm:ss)"
}
