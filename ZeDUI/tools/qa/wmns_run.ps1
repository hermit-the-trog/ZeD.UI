#Requires -Version 7.0
<#
.SYNOPSIS
    WorldMap Name Symbols (Workshop 3342110208) with the game alone and with ZeD, for the director's side by side
    and Build's fix (Dec 2 2026, QA).

.DESCRIPTION
    Two throwaway copies of the QA save (deleted after): Saves/Sandbox/ZeD-Shots-WmVan (ZeDQAShim and the mod: ZeD off)
    and ZeD-Shots-WmZed (ZeD_UI and the mod). Each runs wmns_look.lua at 4K through zedqa_run.ps1 -ShotSave. The mod
    must be in Zomboid/mods/WorldMap Name Symbols (a steamcmd anonymous copy). Pictures wmnsv_* and wmnsz_* in
    Zomboid/Screenshots. The mod's own Lua errors from console.txt are printed after each run. Settings are put back
    only after a run of ours (never after a refused start). -Only van|zed runs one side.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/wmns_run.ps1
#>
param([string]$Only = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Test-Path "$Z\mods\WorldMap Name Symbols")) { "STOP: copy the mod to Zomboid/mods/WorldMap Name Symbols first"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ save = "ZeD-Shots-WmVan"; first = "ZeDQAShim"; tag = "van"; pre = "" },
    @{ save = "ZeD-Shots-WmZed"; first = "ZeD_UI"; tag = "zed"; pre = "zedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n" }
)
if ($Only) { $runs = @($runs | Where-Object { $_.tag -eq $Only }) }
$ran = $false
foreach ($r in $runs) {
    $save = "$Z\Saves\Sandbox\$($r.save)"; $notOurs = $false
    $man = "$qa\wmns_look_$($r.tag).txt"
    [IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/wmns_look_$($r.tag).txt  (Dec 2 2026, QA): ONLY through wmns_run.ps1 (a throwaway save).`r`n$($r.pre)wmns_look.lua | wmns | timeout=300`r`n")
    try {
        if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = $($r.first),`r`n    mod = WorldMapNameSymbols,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($r.tag): $($r.save) $(Get-Date -Format HH:mm:ss)"
        $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_wmns_$($r.tag)" 2>&1 | Select-Object -Last 2
        $out
        if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
        $ran = $true
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA wmns [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(11) }
        # the mod's own errors: each error line that names one of its files, with the line before it
        $lines = $l -split "`r?`n"
        $hits = for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match "WorldMap Name Symbols\.lua|WorldMapNameSymbols_") {
                if ($lines[$i] -match "ERROR|attempted|Exception|function: |at ") { "   ! " + $lines[$i].Trim() }
            }
        }
        "   mod error lines: " + @($hits).Count
        $hits | Select-Object -Unique -First 20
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
"WMNS DONE $(Get-Date -Format HH:mm:ss)"
