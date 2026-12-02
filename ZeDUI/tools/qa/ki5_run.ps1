#Requires -Version 7.0
<#
.SYNOPSIS
    KI5's vehicles and trailers with ZeD: every part area's right-click menu and ZeD's Mechanics (Dec 2 2026, QA; a
    Workshop player's report of a context menu error with KI5's vehicles and trailers).

.DESCRIPTION
    A throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-KiFive, deleted after) with ZeD_UI, damnlib, 82oshkoshM911
    and KI5trailers. Runs ki5_ctx.lua at 4K through zedqa_run.ps1 -ShotSave. The three KI5 mods must be in
    Zomboid/mods (copies of the Workshop items, for -nosteam): damnlib (3171167894), 82oshkoshM911 (2618213077),
    KI5trailers (3330403100), downloaded with steamcmd anonymous. After the run, every error in console.txt is printed
    with the last "MENU n begin" or "MECH begin" line before it, so each one is tied to a vehicle and a spot.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/ki5_run.ps1
    -NoZed: the same with ZeDQAShim in place of ZeD_UI (the game's own menus), to tell KI5's errors from ZeD's.
#>
param([switch]$NoZed)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
foreach ($m in "damnlib", "82oshkoshM911", "KI5trailers") { if (-not (Test-Path "$Z\mods\$m")) { "STOP: copy the mod to Zomboid/mods/$m first"; exit 1 } }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$tag = $(if ($NoZed) { "van" } else { "zed" })
$first = $(if ($NoZed) { "ZeDQAShim" } else { "ZeD_UI" })
$man = "$qa\ki5_ctx_$tag.txt"
$pre = $(if ($NoZed) { "" } else { "rt_kit.lua | rtk | timeout=60`r`n" })
[IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/ki5_ctx_$tag.txt  (Dec 2 2026, QA): ONLY through ki5_run.ps1 (a throwaway save).`r`nzedqa_prelude.lua | pre | timeout=120`r`n$($pre)ki5_ctx.lua | ki5c | timeout=600`r`n")
$save = "$Z\Saves\Sandbox\ZeD-Shots-KiFive"; $notOurs = $false
try {
    if (Test-Path $save) { throw "ZeD-Shots-KiFive is already there: look, then delete it" }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    $mods = "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = $first,`r`n    mod = damnlib,`r`n    mod = 82oshkoshM911,`r`n    mod = KI5trailers,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
    [IO.File]::WriteAllText("$save\mods.txt", $mods)
    "== $tag $(Get-Date -Format HH:mm:ss)"
    $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -ShotSave "ZeD-Shots-KiFive" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_ki5_ctx_$tag" 2>&1 | Select-Object -Last 2
    $out
    # (Dec 2 2026: another session took the game in the seconds before this launch; its console.txt was then read)
    if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
    $lines = (([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", "") -split "`r?`n"
    Copy-Item "$Z\console.txt" "$reg\$(Get-Date -Format yyyy-MM-dd)_ki5_ctx_$($tag)_console.txt" -Force
    $where = "(before the first menu)"; $errs = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match "ZEDQA ki5c (MENU \d+ begin|MECH begin)") { $where = $l.Substring($l.IndexOf("ZEDQA ki5c") + 11) }
        if ($l -match "ZEDQA ki5c ") { "   " + $l.Substring($l.IndexOf("ZEDQA ki5c") + 11) }
        if ($l -match "STACK TRACE|^ERROR|Exception|attempted index|non-table|__call") {
            $errs++
            if ($errs -le 25) { "   !! [$where] " + $l.Trim(); for ($k = 1; $k -le 6 -and ($i + $k) -lt $lines.Count; $k++) { "   !!    " + $lines[$i + $k].Trim() } }
        }
    }
    "   error lines in console.txt: $errs"
}
finally {
    if ($notOurs -or -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
    } else { "NOT put back: the game still runs (ZeD-Shots-KiFive left)" }
    # (Dec 2 2026: put back only after a run of ours. Put back after a refused start, this wrote the director's save
    # name while another session's game was starting, and that game loaded the wrong save twice.)
    if (-not $notOurs) {
        Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
        $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
        $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
        [IO.File]::WriteAllText($ini, $t)
    }
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "KI5 $tag DONE $(Get-Date -Format HH:mm:ss)"
}
