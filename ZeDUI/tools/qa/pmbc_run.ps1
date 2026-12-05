#Requires -Version 7.0
<#
.SYNOPSIS
    Picking Meister (3422220305) and Better Containers (3586216562) with ZeD, one mod a run (Dec 4 2026, QA, for a
    Workshop player's question on the stable page). Better Containers also runs alone (ZeD off) for its load errors.

.DESCRIPTION
    Throwaway copies of the QA save (deleted after): ZeD-Shots-PmZed (ZeD_UI, P4PickingMeister), ZeD-Shots-BcZed
    (ZeD_UI, EURY_CONTAINERS), ZeD-Shots-BcVan (ZeDQAShim, EURY_CONTAINERS). Each runs pmbc_side.lua through
    zedqa_run.ps1 -ShotSave at 4K. The mods are copied into Zomboid/mods from the Steam library on E: (already
    downloaded there; -nosteam loads mods from Zomboid/mods) and taken out again after. Pictures pmbc_* in
    Zomboid/Screenshots. latestSave.ini, fontSize=3 and language=EN are put back.
        pwsh -File ZeDUI/tools/qa/pmbc_run.ps1 [-Only pmz|bcz|bcv]
#>
param([string]$Only = "")
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$lib = "E:\Project Zomboid\steamapps\workshop\content\108600"
$copies = @(
    @{ src = "$lib\3422220305\mods\P4PickingMeister"; dst = "$Z\mods\P4PickingMeister" },
    @{ src = "$lib\3586216562\mods\BetterContainers"; dst = "$Z\mods\BetterContainers" }
)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$mine = @()
foreach ($c in $copies) {
    if (Test-Path $c.dst) { "STOP: $($c.dst) is already there: look first"; exit 1 }
    if (-not (Test-Path $c.src)) { "STOP: $($c.src) is missing"; exit 1 }
    Copy-Item $c.src $c.dst -Recurse; $mine += $c.dst; "copied in: $($c.dst)"
}
$env:ZEDQA_NOSTEAM = "1"
$dog = Start-Job -ArgumentList "$Z\console.txt" -ScriptBlock {
    param($console)
    while ($true) {
        Start-Sleep 10
        $g = Get-Process ProjectZomboid64 -EA SilentlyContinue
        if (-not $g) { continue }
        $age = ((Get-Date) - (Get-Item $console).LastWriteTime).TotalSeconds
        $up = ((Get-Date) - $g.StartTime).TotalSeconds
        $tail = ((Get-Content $console -Tail 40 -EA SilentlyContinue) -replace "`0", "") | Where-Object { $_ -match "ZEDQA " } | Select-Object -Last 1
        if (($age -gt 150 -and $up -gt 180) -or ($age -gt 60 -and $tail -match "ZEDQA \S+ DONE")) {
            "$(Get-Date -Format HH:mm:ss) STALL: console quiet $([int]$age) s (last: $tail), game $($g.Id) closed"
            Stop-Process -Id $g.Id -Force; Start-Sleep 20
        }
    }
}
$runs = @(
    @{ save = "ZeD-Shots-PmZed"; mods = @("ZeD_UI", "P4PickingMeister"); man = "pmbc_side_zed.txt"; tag = "pmz" },
    @{ save = "ZeD-Shots-BcZed"; mods = @("ZeD_UI", "EURY_CONTAINERS"); man = "pmbc_side_zed.txt"; tag = "bcz" },
    @{ save = "ZeD-Shots-BcVan"; mods = @("ZeDQAShim", "EURY_CONTAINERS"); man = "pmbc_side_van.txt"; tag = "bcv" }
)
if ($Only) { $runs = @($runs | Where-Object { $_.tag -eq $Only }) }
try {
    foreach ($r in $runs) {
        $save = "$Z\Saves\Sandbox\$($r.save)"
        try {
            if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
            Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
            $mods = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($r.mods | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
            [IO.File]::WriteAllText("$save\mods.txt", $mods)
            "== $($r.tag): $($r.save), mods $($r.mods -join ', ') $(Get-Date -Format HH:mm:ss)"
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$($r.man)" -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_pmbc_$($r.tag)" 2>&1 | Select-Object -Last 2
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            "   loaded: " + [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*").Value
            [regex]::Matches($l, "ZEDQA pmbc [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
            "   error lines in the console:"
            [regex]::Matches($l, "(?m)^.*(ERROR|Exception|attempted index|STACK TRACE)[^\r\n]*") | Select-Object -First 25 | ForEach-Object { "   ! " + $_.Value.Trim() }
            Copy-Item "$Z\console.txt" "$env:TEMP\pmbc_console_$($r.tag).txt" -Force
        }
        finally {
            if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
                if (Test-Path $save) { Remove-Item $save -Recurse -Force; "   the throwaway save deleted" }
            } else { "NOT put back: the game still runs ($($r.save) left)" }
        }
    }
}
finally {
    Receive-Job $dog; Stop-Job $dog; Remove-Job $dog
    if (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) {
        foreach ($d in $mine) { Remove-Item $d -Recurse -Force; "taken out: $d" }
    } else { "NOT taken out: the game still runs" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "PMBC DONE $(Get-Date -Format HH:mm:ss)"
}
