#Requires -Version 7.0
<#
.SYNOPSIS
    KI5's M911 truck's vehicle wheel (in the seat and beside it) and right-click menu, the game alone and with ZeD, for
    the director's side by side (Dec 2 2026, QA; a Workshop player's report about KI5's vehicles and trailers).

.DESCRIPTION
    Two throwaway copies of the QA save (deleted after): Saves/Sandbox/ZeD-Shots-KiVan (ZeDQAShim, damnlib, 82oshkoshM911,
    KI5trailers: ZeD off) and ZeD-Shots-KiZed (ZeD_UI and the same three). Each runs ki5_look.lua at 4K through
    zedqa_run.ps1 -ShotSave. The three KI5 mods must be in Zomboid/mods (steamcmd anonymous copies). Pictures ki5lv_* and
    ki5lz_* in Zomboid/Screenshots. Settings are put back only after a run of ours (never after a refused start).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/ki5_look_run.ps1
#>
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
foreach ($m in "damnlib", "82oshkoshM911", "KI5trailers") { if (-not (Test-Path "$Z\mods\$m")) { "STOP: copy the mod to Zomboid/mods/$m first"; exit 1 } }
$env:ZEDQA_NOSTEAM = "1"
$runs = @(
    @{ save = "ZeD-Shots-KiVan"; first = "ZeDQAShim"; tag = "van"; pre = "" },
    @{ save = "ZeD-Shots-KiZed"; first = "ZeD_UI"; tag = "zed"; pre = "zedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n" }
)
$ran = $false
foreach ($r in $runs) {
    $save = "$Z\Saves\Sandbox\$($r.save)"; $notOurs = $false
    $man = "$qa\ki5_look_$($r.tag).txt"
    [IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/ki5_look_$($r.tag).txt  (Dec 2 2026, QA): ONLY through ki5_look_run.ps1 (a throwaway save).`r`n$($r.pre)ki5_look.lua | ki5l | timeout=300`r`n")
    try {
        if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = $($r.first),`r`n    mod = damnlib,`r`n    mod = 82oshkoshM911,`r`n    mod = KI5trailers,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($r.tag): $($r.save) $(Get-Date -Format HH:mm:ss)"
        $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_ki5_look_$($r.tag)" 2>&1 | Select-Object -Last 2
        $out
        if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
        $ran = $true
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA ki5l [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(11) }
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
"KI5 LOOK DONE $(Get-Date -Format HH:mm:ss)"
