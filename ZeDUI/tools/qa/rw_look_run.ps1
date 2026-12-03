#Requires -Version 7.0
<#
.SYNOPSIS
    Roadworthy (Workshop 3828608843) on Vehicle Kit Library (3828607335), the game alone and with ZeD, for the
    director's side by side and Build's support (punch list 281; Dec 2 2026, QA).

.DESCRIPTION
    Two throwaway copies of the QA save (deleted after): Saves/Sandbox/ZeD-Shots-RwVan (ZeDQAShim and the two mods:
    ZeD off) and ZeD-Shots-RwZed (ZeD_UI and the two mods). Each runs rw_look.lua at 4K through zedqa_run.ps1
    -ShotSave. The mods must be in Zomboid/mods/VehicleSwissKnife and Zomboid/mods/RealisticDrivingOverhaul
    (steamcmd anonymous copies; take them out after, the director plays them from the Workshop). Pictures rwlv_* and
    rwlz_* in Zomboid/Screenshots. The mods' own Lua error lines from console.txt are printed after each run. Settings
    are put back only after a run of ours (never after a refused start). -Only van|zed runs one side. -Test rw_pump runs
    rw_pump.lua (tag rwp, pictures rwpv_* and rwpz_*: refueling at a station found near the drag strip) in place of rw_look.lua; -Test rw_fig the car drawing (punch 281,
    tag rwf; -Only zed with Roadworthy, -Only zednr ZeD alone; -Mode windowed -Width 1280 -Height 800 for the Deck; it
    starts release_check_mouse.ps1 for the real cursor and stops it after).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/rw_look_run.ps1
#>
param([string]$Only = "", [string]$Test = "rw_look", [string]$Mode = "fullscreen4k", [int]$Width = 1920, [int]$Height = 1080)
# (rw_diesel, Dec 2 2026: Roadworthy's diesel side and the action bar's words for its actions; -Only zed)
$tags = @{ rw_look = "rwl"; rw_pump = "rwp"; rw_fig = "rwf"; rw_diesel = "rwd" }; $tg = $tags[$Test]; if (-not $tg) { "STOP: -Test is rw_look, rw_pump, rw_fig or rw_diesel"; exit 1 }
$tmo = @{ rw_look = 300; rw_pump = 420; rw_fig = 1500; rw_diesel = 720 }[$Test]
$size = if ($Mode -eq "windowed") { "_${Width}x${Height}" } else { "" }
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
foreach ($m in "VehicleSwissKnife", "RealisticDrivingOverhaul") { if (-not (Test-Path "$Z\mods\$m")) { "STOP: copy the mod to Zomboid/mods/$m first"; exit 1 } }
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ save = "ZeD-Shots-RwVan"; first = "ZeDQAShim"; tag = "van"; pre = "" },
    @{ save = "ZeD-Shots-RwZed"; first = "ZeD_UI"; tag = "zed"; pre = "zedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n" },
    @{ save = "ZeD-Shots-RwZedNr"; first = "ZeD_UI"; tag = "zednr"; nordo = $true; pre = "zedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n" }
)
# zednr (ZeD alone, no Roadworthy) only when asked: -Only zednr, or a list -Only zed,zednr
if ($Only) { $want = $Only -split ","; $runs = @($runs | Where-Object { $want -contains $_.tag }) } else { $runs = @($runs | Where-Object { -not $_.nordo }) }
# rw_fig moves the real cursor: the release check's mouse helper, ours to stop after
$helper = $null
if ($Test -eq "rw_fig") {
    # (42.23: the script's requests land in mod_storage\zed_ui, the mod's own file folder. Dec 3 2026: 42.22 has no mod
    # storage and they land in Zomboid\Lua; the 42.22 run's cursor checks all went unanswered. Pick by the game's jar)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $jar = [IO.Compression.ZipFile]::OpenRead("E:\Project Zomboid\SteamApps\common\ProjectZomboid\projectzomboid.jar")
    $hasStore = @($jar.Entries | Where-Object { $_.Name -eq "ModStorage.class" }).Count -gt 0; $jar.Dispose()
    $clickDir = if ($hasStore) { "$Z\mod_storage\zed_ui" } else { "$Z\Lua" }
    New-Item -ItemType Directory -Force $clickDir | Out-Null
    # (Dec 3 2026: a request left from an earlier run met the helper before the game was up; its bring-to-front then
    # threw and the helper died unseen. Clear old requests and answers first)
    Remove-Item "$clickDir\zedqa_click_stop.txt", "$clickDir\zedqa_click.txt", "$clickDir\zedqa_click_done.txt" -EA SilentlyContinue
    $helper = Start-Process pwsh -ArgumentList "-NoProfile", "-File", "$qa\release_check_mouse.ps1", "-MaxMinutes", "90", "-LuaDir", $clickDir -WindowStyle Hidden -PassThru -RedirectStandardError "$env:TEMP\rw_mouse_err.txt" -RedirectStandardOutput "$env:TEMP\rw_mouse_out.txt"
}
$ran = $false
foreach ($r in $runs) {
    $save = "$Z\Saves\Sandbox\$($r.save)"; $notOurs = $false
    $man = "$qa\$($Test)_$($r.tag).txt"
    [IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/$($Test)_$($r.tag).txt  (Dec 2 2026, QA): ONLY through rw_look_run.ps1 (a throwaway save).`r`n$($r.pre)$($Test).lua | $tg | timeout=$tmo`r`n")
    try {
        if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        $mods = if ($r.nordo) { "    mod = $($r.first),`r`n" } else { "    mod = $($r.first),`r`n    mod = VehicleSwissKnife,`r`n    mod = RealisticDrivingOverhaul,`r`n" }
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n$mods}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($r.tag): $($r.save) $(Get-Date -Format HH:mm:ss)"
        $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode $Mode -Width $Width -Height $Height -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_$($Test)_$($r.tag)$size" 2>&1 | Select-Object -Last 2
        $out
        if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
        $ran = $true
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA $tg [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(7 + $tg.Length) }
        # the mods' own errors: error lines naming one of their files (RDO_*, VSK_*)
        $lines = $l -split "`r?`n"
        $hits = for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match "RDO_|VSK_|ISRDO") {
                if ($lines[$i] -match "ERROR|attempted|Exception|function: |Stack") { "   ! " + $lines[$i].Trim() }
            }
        }
        "   mod error lines: " + @($hits).Count
        $hits | Select-Object -Unique -First 25
    }
    catch { "   " + $_.Exception.Message; if ($notOurs) { break } }
    finally {
        if ($notOurs -or -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
        } else { "NOT put back: the game still runs ($($r.save) left)" }
    }
}
if ($helper) { New-Item "$clickDir\zedqa_click_stop.txt" -ItemType File -Force | Out-Null; Start-Sleep 2; if (-not $helper.HasExited) { Stop-Process -Id $helper.Id -Force -EA SilentlyContinue } }
if ($ran -and -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"RW LOOK DONE $(Get-Date -Format HH:mm:ss)"
