#Requires -Version 7.0
<#
.SYNOPSIS
    Punch 308 (Dec 9 2026, QA): mu_308.lua in one of its modes on 42.23 RC3 (new, safe, old), on throwaway saves.

.DESCRIPTION
    new   ZeDQA_tmp_a (a copy of the QA save) for a save's Choose mods accept (its mods.txt must be written again),
          then a new Sandbox world named ZeDQA_tmp_new is started
    safe  ZeDQA_tmp_a, safe mode's own menu Continue
    old   ZeDQA_tmp_old (a copy of ZeD-Shots-Kohners_backup, world version 249), Continue's question to convert it
    latestSave.ini points at the throwaway save for the run and is put back; every ZeDQA_tmp_* save is removed after.
    Then the console: the world loaded (Loading WorldDictionary with the save's name), no "is not available to mods",
    no "tried to call nil". The console is copied to $env:TEMP\mu308_<mode>_<size>_console.txt.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/zedqa_308_more_run.ps1 -Mode new|safe|old [-Width 1280 -Height 800]
#>
param([Parameter(Mandatory)][ValidateSet("new", "safe", "old")][string]$Mode, [int]$Width = 0, [int]$Height = 0)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
$size = if ($Width -gt 0) { "${Width}x${Height}" } else { "4k" }
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
$tmp = @("ZeDQA_tmp_a", "ZeDQA_tmp_old", "ZeDQA_tmp_old_backup", "ZeDQA_tmp_new")
foreach ($n in $tmp) { if (Test-Path "$Z\Saves\Sandbox\$n") { "STOP: Saves/Sandbox/$n is already there: look, then delete it"; exit 1 } }
$keepLatest = [IO.File]::ReadAllBytes("$Z\latestSave.ini")
$mods = "$env:TEMP\mu308_mods.txt"; Set-Content $mods "ZeD_UI"
$flagDirs = @("$Z\Lua", "$Z\mod_storage\zed_ui")
. "$qa\zedqa_308_common.ps1"
Save-308Settings
$t0 = Get-Date
try {
    if ($Mode -eq "old") {
        Copy-Item "$Z\Saves\Sandbox\ZeD-Shots-Kohners_backup" "$Z\Saves\Sandbox\ZeDQA_tmp_old" -Recurse
        $save = "ZeDQA_tmp_old"
    } else {
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" "$Z\Saves\Sandbox\ZeDQA_tmp_a" -Recurse
        $save = "ZeDQA_tmp_a"
    }
    $modsTxt = "$Z\Saves\Sandbox\$save\mods.txt"
    if (Test-Path $modsTxt) { (Get-Item $modsTxt).LastWriteTime = (Get-Date).AddHours(-1) }
    $modsAt = if (Test-Path $modsTxt) { (Get-Item $modsTxt).LastWriteTime } else { $null }
    [IO.File]::WriteAllText("$Z\latestSave.ini", "$save`r`nSandbox`r`n")
    foreach ($d in $flagDirs) { if (Test-Path $d) { Set-Content "$d\zedqa_308mode.txt" $Mode } }
    "== mu308 $Mode $size, $save $(Get-Date -Format HH:mm:ss)"
    $a = @("-ModList", $mods, "-Script", "$qa\mu_308.lua", "-Tag", "mu308", "-TimeoutSec", $(if ($Mode -eq "old") { "150" } else { "420" }))   # (old: the load begins in the same moment as Yes, so DONE never comes: the timeout ends the wait)
    if ($Width -gt 0) { $a += @("-Width", "$Width", "-Height", "$Height") }
    & pwsh -NoProfile -File "$qa\zedqa_menu_mods_run.ps1" @a 2>&1
    Stop-308Game $t0
    $l = Read-308Console
    [IO.File]::WriteAllText("$env:TEMP\mu308_${Mode}_${size}_console.txt", $l)
    $want = if ($Mode -eq "new") { "ZeDQA_tmp_new" } else { $save }
    $loaded = [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*$want[^\r\n]*").Value
    # (a new world reads no WorldDictionary.bin: its start is the load's end line, with the save's folder made)
    if (-not $loaded -and $Mode -eq "new" -and (Test-Path "$Z\Saves\Sandbox\$want") -and $l -match "game loading took[^\r\n]*") { $loaded = "new world: $($Matches[0]), Saves/Sandbox/$want made" }
    "   the world loaded: " + $(if ($loaded) { "yes ($($loaded.Trim()))" } else { "NO (no Loading WorldDictionary for $want)" })
    if ($Mode -eq "new") {
        $now = if (Test-Path $modsTxt) { (Get-Item $modsTxt).LastWriteTime } else { $null }
        "   the save's mods.txt written by the accept: " + $(if ($now -and $modsAt -and $now -gt $modsAt) { "yes ($($now.ToString('HH:mm:ss')))" } else { "NO ($now)" })
        if (Test-Path $modsTxt) { "   its mods: " + ((Get-Content $modsTxt | Where-Object { $_ -match "mod = " } | ForEach-Object { $_.Trim() }) -join " ") }
    }
    $ref = [regex]::Matches($l, "(?m)^.*is not available to mods[^\r\n]*")
    "   refusals in console.txt: $($ref.Count)"
    $ref | Select-Object -First 4 | ForEach-Object { "   ! " + $_.Value.Trim() }
    $nil = [regex]::Matches($l, "(?m)^.*tried to call nil[^\r\n]*")
    "   'tried to call nil' in console.txt: $($nil.Count)"
    $nil | Select-Object -First 3 | ForEach-Object { "   ! " + $_.Value.Trim() }
}
finally {
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        foreach ($n in $tmp) { if (Test-Path "$Z\Saves\Sandbox\$n") { Remove-Item "$Z\Saves\Sandbox\$n" -Recurse -Force; "   Saves/Sandbox/$n removed" } }
    } else { "NOT put back: the game still runs (the throwaway saves left)" }
    Restore-308Settings
    [IO.File]::WriteAllBytes("$Z\latestSave.ini", $keepLatest)
    foreach ($d in $flagDirs) { Remove-Item "$d\zedqa_308mode.txt" -EA SilentlyContinue }
    Remove-Item $mods -EA SilentlyContinue
    "latestSave.ini put back; lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "MU308 $Mode DONE $(Get-Date -Format HH:mm:ss)"
}
