#Requires -Version 7.0
<#
.SYNOPSIS
    This Is Your Life's Survivor Journal as ZeD's book, its voice lines and action labels (Dec 1 2026, QA; Build
    769438b2c and 59b4a58a6), at 4K and in a 1280x800 window. Each size on a fresh throwaway copy of the QA save with
    the mod added (Saves/Sandbox/ZeD-Shots-TiylZed, deleted after: the character dies in it).
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/tiyl_book_run.ps1
    -Respawn (Dec 1 2026): tiyl_respawn.lua instead (tag tiylr): the death, Restart through the mod's pages on ZeD's
    respawn desk, then safe mode's Restart (the mod's own screens). ModOptions.ini is put back after each size.
    -Lang CN (Dec 1 2026): the game's language set in options.ini for the run (put back after each size);
    -Only 4k or deck runs one size.
#>
param([switch]$Respawn, [string]$Lang = "", [string]$Only = "", [string]$Check = "", [string]$CheckTag = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$script = $(if ($Respawn) { "tiyl_respawn.lua" } else { "tiyl_book.lua" }); $tag = $(if ($Respawn) { "tiylr" } else { "tiylb" })
$name = $(if ($Respawn) { "tiyl_respawn" } else { "tiyl_book" })
# (-Check tiyl_windows.lua -CheckTag tiylw, Dec 1 2026: another in-game check on the same throwaway save; not "-Script":
# PowerShell names ignore case, and $script / $tag below would overwrite them)
if ($Check) { $script = $Check; $tag = $CheckTag; $name = [IO.Path]::GetFileNameWithoutExtension($Check) }
$modOpt = "$Z\Lua\ModOptions.ini"; $modKeep = [IO.File]::ReadAllBytes($modOpt)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (-not (Test-Path "$Z\mods\ThisIsYourLife")) { "STOP: copy the mod to Zomboid/mods/ThisIsYourLife first"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$man = "$qa\$($name)_zed.txt"
# (Dec 2 2026: the QA save stands on the Irvington drag strip, which is for car checks only (the director, Dec 1);
# every check without a car goes to the West Point house's kitchen first)
$car = @("zedqa_closebox.lua", "zedqa_ctxspots.lua", "zedqa_ctxblank.lua", "zedqa_ctxcar.lua") -contains $script
$go = $(if ($car) { "" } else { "zedqa_goto_westpoint.lua | gowp | timeout=120`r`n" })
[IO.File]::WriteAllText($man, "# ZeDUI/tools/qa/$($name)_zed.txt  (Dec 1 2026, QA): ONLY through tiyl_book_run.ps1 (the character dies).`r`nzedqa_prelude.lua | pre | timeout=120`r`nrt_kit.lua | rtk | timeout=60`r`n$go$script | $tag | timeout=420`r`n")
# (Dec 2 2026: on 42.23 the mod's survey file is Zomboid/mod_storage/thisisyourlife/TIYL_RiversideSurvey.tsv; the
# survey check's Capture point writes a line there. Its last line is shown after each size and the file put back.)
$tsv = "$Z\mod_storage\thisisyourlife\TIYL_RiversideSurvey.tsv"
$tsvKeep = $(if (Test-Path $tsv) { [IO.File]::ReadAllBytes($tsv) } else { $null })
$save = "$Z\Saves\Sandbox\ZeD-Shots-TiylZed"
foreach ($size in @(@{ tag = "4k"; args = @("-Mode", "fullscreen4k") }, @{ tag = "deck"; args = @("-Mode", "windowed", "-Width", "1280", "-Height", "800") })) {
    if ($Only -and $size.tag -ne $Only) { continue }
    $optFile = "$Z\options.ini"; $optKeep = [IO.File]::ReadAllBytes($optFile)
    try {
        if ($Lang) { $o = [IO.File]::ReadAllText($optFile) -replace "(?m)^language=.*$", "language=$Lang"; [IO.File]::WriteAllText($optFile, $o); "   language $Lang for this run" }
        if (Test-Path $save) { throw "ZeD-Shots-TiylZed is already there: look, then delete it" }
        Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
        [IO.File]::WriteAllText("$save\mods.txt", "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n    mod = ThisIsYourLife,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n")
        "== $($size.tag) $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man @($size.args) -ShotSave "ZeD-Shots-TiylZed" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_$($name)_$($size.tag)" 2>&1 | Select-Object -Last 2
        $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
        [regex]::Matches($l, "ZEDQA $tag [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(7 + $tag.Length) }
        if ($tag -eq "tiylw") {
            $last = $(if (Test-Path $tsv) { (Get-Content $tsv | Select-Object -Last 1) } else { "" })
            "   survey file's last line: $last"
            "   " + $(if ($last -match "QA-$($size.tag)-1" -and $last -match "QA porch") { "PASS" } else { "FAIL" }) + " Capture point's line is in the mod's survey file (mod_storage/thisisyourlife) with the card's words"
        }
    }
    finally {
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
            [IO.File]::WriteAllBytes($modOpt, $modKeep); [IO.File]::WriteAllBytes($optFile, $optKeep)
            if ($null -ne $tsvKeep) { [IO.File]::WriteAllBytes($tsv, $tsvKeep) } elseif (Test-Path $tsv) { Remove-Item $tsv -Force }
        }
        else { "NOT put back: the game still runs (options.ini, ModOptions.ini)" }
        if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" } }
        else { "NOT put back: the game still runs (ZeD-Shots-TiylZed left)" }
    }
}
Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
"lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
"TIYL BOOK DONE $(Get-Date -Format HH:mm:ss)"
