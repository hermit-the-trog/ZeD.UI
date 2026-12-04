#Requires -Version 7.0
<#
.SYNOPSIS
    Place item and furniture with the real cursor, the game alone and with ZeD (Dec 3 2026, QA: the Unstable 1.0.16 report "The option to place objects in the scene has stopped working").

.DESCRIPTION
    Two throwaway copies of the QA save (deleted after): Saves/Sandbox/ZeD-Shots-PlVan (ZeDQAShim: ZeD off) and
    ZeD-Shots-PlZed (ZeD_UI). Each runs place_side.lua through zedqa_run.ps1 -ShotSave at 4K, with the real cursor
    (release_check_mouse.ps1, in Zomboid/mod_storage/zed_ui on 42.23, Zomboid/Lua before). Pictures plrv_* and
    plrz_* in Zomboid/Screenshots. A watchdog closes a game that stays open a minute after DONE. latestSave.ini,
    fontSize=3 and language=EN are put back.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/place_side_run.ps1 [-Only van|zed] [-Width 1280 -Height 800]
    -Width and -Height run windowed at that size (the Deck: 1280x800); the reports then end _<w>x<h>.
#>
param([string]$Only = "", [int]$Width = 0, [int]$Height = 0, [string]$Suffix = "", [switch]$Pad)   # -Pad: zedqa_place_a.lua (A on a real pad), with ZeD only
$size = if ($Width -gt 0 -and $Height -gt 0) { @("-Mode", "windowed", "-Width", "$Width", "-Height", "$Height") } else { @("-Mode", "fullscreen4k") }
$sfx = $(if ($Width -gt 0 -and $Height -gt 0) { "_${Width}x${Height}" } else { "" }) + $Suffix   # -Suffix _rerun keeps the first reports
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$env:ZEDQA_NOSTEAM = "1"
# the real cursor's helper, in the folder a mod's files go to on this build
Add-Type -AssemblyName System.IO.Compression.FileSystem
$jar = [IO.Compression.ZipFile]::OpenRead("E:\Project Zomboid\SteamApps\common\ProjectZomboid\projectzomboid.jar")
$hasStore = @($jar.Entries | Where-Object { $_.Name -eq "ModStorage.class" }).Count -gt 0; $jar.Dispose()
$clickDir = if ($hasStore) { "$Z\mod_storage\zed_ui" } else { "$Z\Lua" }
New-Item -ItemType Directory -Force $clickDir | Out-Null
Remove-Item "$clickDir\zedqa_click_stop.txt", "$clickDir\zedqa_click.txt", "$clickDir\zedqa_click_done.txt" -EA SilentlyContinue
$helper = Start-Process pwsh -ArgumentList "-NoProfile", "-File", "$qa\release_check_mouse.ps1", "-MaxMinutes", "20", "-LuaDir", $clickDir -WindowStyle Hidden -PassThru
# (Dec 4 2026: on 42.23 a game-alone run's script runs under ZeDQAShim's bridge, so its clicks go to the shim's own
# folder: a second helper watches that one)
$clickDir2 = if ($hasStore) { "$Z\mod_storage\zedqashim" } else { $null }
$helper2 = $null
if ($clickDir2) {
    New-Item -ItemType Directory -Force $clickDir2 | Out-Null
    Remove-Item "$clickDir2\zedqa_click_stop.txt", "$clickDir2\zedqa_click.txt", "$clickDir2\zedqa_click_done.txt" -EA SilentlyContinue
    $helper2 = Start-Process pwsh -ArgumentList "-NoProfile", "-File", "$qa\release_check_mouse.ps1", "-MaxMinutes", "20", "-LuaDir", $clickDir2 -WindowStyle Hidden -PassThru
}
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
    @{ save = "ZeD-Shots-PlVan"; mods = @("ZeDQAShim"); man = "place_side_van.txt"; tag = "van" },
    @{ save = "ZeD-Shots-PlZed"; mods = @("ZeD_UI"); man = "place_side_zed.txt"; tag = "zed" }
)
if ($Pad) { $runs = @(@{ save = "ZeD-Shots-PlZed"; mods = @("ZeD_UI"); man = "place_pad_zed.txt"; tag = "pad" }) }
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
            # (Dec 2 2026: twice latestSave.ini went back to 2026-11-14_09-44-42 half a second after the runner pointed
            # it at the copy: another session's refused run script (ki5_run.ps1, since fixed) put it back in its finally
            # block. This guard closes a game it sees start while latestSave.ini names any other save, before a save loads.)
            $guard = Start-Job -ArgumentList "$Z\latestSave.ini", "$Z\console.txt", $r.save, (Get-Date) -ScriptBlock {
                param($ini, $console, $want, $t0)
                $armed = $false
                for ($i = 0; $i -lt 1200; $i++) {
                    Start-Sleep -Milliseconds 250
                    $first = ((Get-Content $ini -TotalCount 1 -EA SilentlyContinue) + "").Trim()
                    if ($first -eq $want) { $armed = $true }
                    $g = Get-Process ProjectZomboid64 -EA SilentlyContinue | Where-Object { $_.StartTime -gt $t0 }
                    if ($armed -and $g -and $first -ne $want) {
                        $loaded = (Test-Path $console) -and ((Get-Item $console).LastWriteTime -gt $t0) -and (((Get-Content $console -Raw) -replace "`0", "") -match "Loading WorldDictionary")
                        if (-not $loaded) { Stop-Process -Id $g.Id -Force; "GUARD: latestSave.ini read '$first', game $($g.Id) closed before a save loaded"; return }
                        "GUARD: latestSave.ini read '$first' after a save loaded"; return
                    }
                    if ($g -and ((Get-Item $console).LastWriteTime -gt $t0) -and (((Get-Content $console -Raw) -replace "`0", "") -match "Loading WorldDictionary")) { return }
                }
            }
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$($r.man)" @size -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_place_side_$($r.tag)$sfx" 2>&1 | Select-Object -Last 2
            Receive-Job $guard; Stop-Job $guard; Remove-Job $guard
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            "   loaded: " + [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*").Value
            [regex]::Matches($l, "ZEDQA pl[ra] [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(10) }
            [regex]::Matches($l, "(?m)^.*(ERROR|Exception|attempted index)[^\r\n]*") | Select-Object -First 6 | ForEach-Object { "   ! " + $_.Value.Trim() }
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
    New-Item "$clickDir\zedqa_click_stop.txt" -ItemType File -Force | Out-Null
    if ($clickDir2) { New-Item "$clickDir2\zedqa_click_stop.txt" -ItemType File -Force | Out-Null }
    Start-Sleep 3
    if (-not $helper.HasExited) { Stop-Process -Id $helper.Id -Force -EA SilentlyContinue }
    if ($helper2 -and -not $helper2.HasExited) { Stop-Process -Id $helper2.Id -Force -EA SilentlyContinue }
    Remove-Item "$clickDir\zedqa_click.txt", "$clickDir\zedqa_click_done.txt" -EA SilentlyContinue
    if ($clickDir2) { Remove-Item "$clickDir2\zedqa_click.txt", "$clickDir2\zedqa_click_done.txt", "$clickDir2\zedqa_click_stop.txt" -EA SilentlyContinue }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "PLACE SIDE DONE $(Get-Date -Format HH:mm:ss)"
}
