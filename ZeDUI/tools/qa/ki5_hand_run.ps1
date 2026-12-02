#Requires -Version 7.0
<#
.SYNOPSIS
    KI5's vehicles and trailers with ZeD, right-clicked by QA at the desktop controls (Dec 2 2026, QA; a Workshop
    player's report of a context menu error with KI5's vehicles and trailers; ki5_run.ps1's scripted pass found none).

.DESCRIPTION
    A throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-KiFive, deleted after) with ZeD_UI, damnlib, 82oshkoshM911
    and KI5trailers. ki5_hand.lua stages the vehicles and waits up to 25 minutes; QA pauses the game for 3 seconds to
    end it. Every error in console.txt is printed with the last "ki5h waiting" line before it (where the player stood).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/ki5_hand_run.ps1
#>
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
foreach ($m in "damnlib", "82oshkoshM911", "KI5trailers") { if (-not (Test-Path "$Z\mods\$m")) { "STOP: copy the mod to Zomboid/mods/$m first"; exit 1 } }
$env:ZEDQA_NOSTEAM = "1"
$man = "$qa\ki5_hand_zed.txt"
[IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/ki5_hand_zed.txt  (Dec 2 2026, QA): ONLY through ki5_hand_run.ps1 (a throwaway save).`r`nzedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`nki5_hand.lua | ki5h | timeout=1700`r`n")
$save = "$Z\Saves\Sandbox\ZeD-Shots-KiFive"; $notOurs = $false
try {
    if (Test-Path $save) { throw "ZeD-Shots-KiFive is already there: look, then delete it" }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n    mod = damnlib,`r`n    mod = 82oshkoshM911,`r`n    mod = KI5trailers,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
    "== hand $(Get-Date -Format HH:mm:ss)"
    $out = & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -ShotSave "ZeD-Shots-KiFive" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_ki5_hand" 2>&1 | Select-Object -Last 2
    $out
    if ("$out" -match "not starting") { $notOurs = $true; throw "the game was taken by another session: nothing ran" }
    $lines = (([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", "") -split "`r?`n"
    $where = "(before staging)"; $errs = 0; $inGame = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match "ZEDQA ki5h ") { $inGame = $true; $s = $l.Substring($l.IndexOf("ZEDQA ki5h") + 11); if ($s -match "^waiting") { $where = $s } else { "   " + $s } }
        if ($inGame -and $l -match "(?-i)STACK TRACE|^ERROR|Exception|attempted index|non-table|__call") {
            $errs++
            if ($errs -le 30) { "   !! [$where] " + $l.Trim(); for ($k = 1; $k -le 8 -and ($i + $k) -lt $lines.Count; $k++) { "   !!    " + $lines[$i + $k].Trim() } }
        }
    }
    "   error lines after staging began: $errs"
}
finally {
    if ($notOurs -or -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
    } else { "NOT put back: the game still runs (ZeD-Shots-KiFive left)" }
    if (-not $notOurs) {
        Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
        $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
        $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
        [IO.File]::WriteAllText($ini, $t)
    }
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "KI5 HAND DONE $(Get-Date -Format HH:mm:ss)"
}
