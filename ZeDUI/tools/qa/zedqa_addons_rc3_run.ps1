#Requires -Version 7.0
<#
.SYNOPSIS
    Loadouts and Multi-Slot, a short run each on the game 42.23 release candidate (it was RC4 07fd1381b1 by the time they ran; Dec 10 2026, QA, Hermit: "yes, run them now").
.DESCRIPTION
    Each runs on a throwaway copy of the QA save (deleted after) with ZeD_UI and that add-on only, at 4K and -nosteam:
      lo  ZeDLoadouts, from Zomboid/mods (already there)            zedqa_lo_rc3.txt
      ms  ZeDMultiSlot, copied from Zomboid/ZeD-MultiSlot for the run and taken out after   ZeD-MultiSlot/tests/qa/multislot.txt
    The Multi-Slot repo itself isn't a mod folder, so its 42 and common folders are copied.
        pwsh -File ZeDUI/tools/qa/zedqa_addons_rc3_run.ps1 [-Only lo|ms]
#>
param([string]$Only = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
$env:ZEDQA_EXTRA_QADIR = "$Z\ZeD-MultiSlot\tests\qa"
$msDst = "$Z\mods\ZeD-MultiSlot"
$runs = @(
    @{ tag = "lo"; save = "ZeD-Shots-AddA"; ids = @("ZeD_UI", "ZeDLoadouts"); man = "$qa\zedqa_lo_rc3.txt"; grep = "lorc3" },
    @{ tag = "ms"; save = "ZeD-Shots-AddB"; ids = @("ZeD_UI", "ZeDMultiSlot"); man = "$Z\ZeD-MultiSlot\tests\qa\multislot.txt"; grep = "zms" }
)
if ($Only) { $runs = @($runs | Where-Object { $_.tag -eq $Only }) }
$copied = $false
try {
    foreach ($r in $runs) {
        if ($r.tag -eq "ms" -and -not $copied) {
            if (Test-Path $msDst) { "STOP: Zomboid/mods/ZeD-MultiSlot is already there"; break }
            New-Item -ItemType Directory $msDst | Out-Null; $copied = $true
            foreach ($d in "42", "common") { if (Test-Path "$Z\ZeD-MultiSlot\$d") { Copy-Item "$Z\ZeD-MultiSlot\$d" "$msDst\$d" -Recurse } }
        }
        $save = "$Z\Saves\Sandbox\$($r.save)"
        try {
            if (Test-Path $save) { throw "$($r.save) is already there" }
            Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
            $txt = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($r.ids | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
            [IO.File]::WriteAllText("$save\mods.txt", $txt)
            "== $($r.tag): mods $($r.ids -join ', ') $(Get-Date -Format HH:mm:ss)"
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $r.man -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_rc4_$($r.tag)_4k" 2>&1 | Select-Object -Last 3
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            [IO.File]::WriteAllText("$env:TEMP\rc3_$($r.tag)_console.txt", $l)
            "   loaded: " + (([regex]::Matches($l, "loading [A-Za-z0-9_]*(ZeD|Loadouts|MultiSlot)[^\r\n]*") | Select-Object -First 4 | ForEach-Object { $_.Value }) -join " / ")
            [regex]::Matches($l, "ZEDQA $($r.grep) [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
            [regex]::Matches($l, "(?m)^.*(ERROR|Exception|attempted index|tried to call nil|not available to mods)[^\r\n]*") | Select-Object -First 12 | ForEach-Object { "   ! " + $_.Value.Trim() }
        }
        finally { if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" } } else { "NOT put back: the game still runs" } }
    }
}
finally {
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue) -and $copied) { Remove-Item $msDst -Recurse -Force; "ZeD-MultiSlot taken out of Zomboid/mods" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "RC3 DONE $(Get-Date -Format HH:mm:ss)"
}
