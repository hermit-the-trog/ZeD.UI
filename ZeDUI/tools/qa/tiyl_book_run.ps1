#Requires -Version 7.0
<#
.SYNOPSIS
    This Is Your Life's Survivor Journal as ZeD's book, its voice lines and action labels (Dec 1 2026, QA; Build
    769438b2c and 59b4a58a6), at 4K and in a 1280x800 window. Each size on a fresh throwaway copy of the QA save with
    the mod added (Saves/Sandbox/ZeD-Shots-TiylZed, deleted after: the character dies in it).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/tiyl_book_run.ps1
#>
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Test-Path "$Z\mods\ThisIsYourLife")) { "STOP: copy the mod to Zomboid/mods/ThisIsYourLife first"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = "$qa\tiyl_book_zed.txt"
[IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/tiyl_book_zed.txt  (Dec 1 2026, QA): the journal book check, ONLY through tiyl_book_run.ps1 (the character dies).`r`nzedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`ntiyl_book.lua | tiylb | timeout=420`r`n")
$save = "$Z\Saves\Sandbox\ZeD-Shots-TiylZed"
foreach ($size in @(@{ tag = "4k"; args = @("-Mode", "fullscreen4k") }, @{ tag = "deck"; args = @("-Mode", "windowed", "-Width", "1280", "-Height", "800") })) {
    try {
        if (Test-Path $save) { throw "ZeD-Shots-TiylZed is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n    mod = ThisIsYourLife,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @($size.args) -ShotSave "ZeD-Shots-TiylZed" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_tiyl_book_$($size.tag)" 2>&1 | Select-Object -Last 2
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA tiylb [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(12) }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" } }
        else { "NOT put back: the game still runs (ZeD-Shots-TiylZed left)" }
    }
}
Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"TIYL BOOK DONE $(Get-Date -Format HH:mm:ss)"
