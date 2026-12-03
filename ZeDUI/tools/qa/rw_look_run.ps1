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
    are put back only after a run of ours (never after a refused start). -Only van|zed runs one side.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/rw_look_run.ps1
#>
param([string]$Only = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
foreach ($m in "VehicleSwissKnife", "RealisticDrivingOverhaul") { if (-not (Test-Path "$Z\mods\$m")) { "STOP: copy the mod to Zomboid/mods/$m first"; exit 1 } }
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ save = "ZeD-Shots-RwVan"; first = "ZeDQAShim"; tag = "van"; pre = "" },
    @{ save = "ZeD-Shots-RwZed"; first = "ZeD_UI"; tag = "zed"; pre = "zedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n" }
)
if ($Only) { $runs = @($runs | Where-Object { $_.tag -eq $Only }) }
$ran = $false
foreach ($r in $runs) {
    $save = "$Z\Saves\Sandbox\$($r.save)"; $notOurs = $false
    $man = "$qa\rw_look_$($r.tag).txt"
    [IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/rw_look_$($r.tag).txt  (Dec 2 2026, QA): ONLY through rw_look_run.ps1 (a throwaway save).`r`n$($r.pre)rw_look.lua | rwl | timeout=300`r`n")
    try {
        if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = $($r.first),`r`n    mod = VehicleSwissKnife,`r`n    mod = RealisticDrivingOverhaul,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($r.tag): $($r.save) $(Get-Date -Format HH:mm:ss)"
        $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_rw_look_$($r.tag)" 2>&1 | Select-Object -Last 2
        $out
        if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
        $ran = $true
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA rwl [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(11) }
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
if ($ran -and -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
}
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"RW LOOK DONE $(Get-Date -Format HH:mm:ss)"
