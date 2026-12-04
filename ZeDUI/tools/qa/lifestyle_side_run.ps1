#Requires -Version 7.0
<#
.SYNOPSIS
    Lifestyle: Hobbies (3403870858), the mod alone and with ZeD (Dec 3 2026, QA, for the director's side by side; punch 283).

.DESCRIPTION
    Two throwaway copies of the QA save with the mod added (deleted after): Saves/Sandbox/ZeD-Shots-LsVan (ZeDQAShim
    and LifestyleHobbies: ZeD off) and ZeD-Shots-LsZed (ZeD_UI and LifestyleHobbies). Each runs lifestyle_side.lua through
    zedqa_run.ps1 -ShotSave at 4K. The mod is copied to Zomboid/mods/Lifestyle from the SteamCMD download first
    (-nosteam loads mods from there). Pictures lssv_* and lssz_* in Zomboid/Screenshots. A watchdog closes a game
    that stays open a minute after DONE. latestSave.ini, fontSize=3 and language=EN are put back.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/lifestyle_side_run.ps1 [-Only van|zed] [-Width 1280 -Height 800] [-Popups]
    -Width and -Height run windowed at that size (the Deck: 1280x800); the reports then end _<w>x<h>.
    -Mouse starts QA's real pointer (release_check_mouse.ps1) for the run: the HUD fade's pointer and click checks.
#>
param([string]$Only = "", [int]$Width = 0, [int]$Height = 0, [string]$Suffix = "", [switch]$Popups, [string]$Man = "", [string]$ManVan = "", [switch]$Mouse)   # -ManVan: the mod alone (ZeD off), that manifest (piece 6's before pictures: lifestyle_hobbies_van.txt); -Popups: with ZeD only, lifestyle_side.lua then lifestyle_popups.lua (punch 284 piece 2); -Man: with ZeD only, that manifest (piece 6: lifestyle_hobbies_zed.txt)
$size = if ($Width -gt 0 -and $Height -gt 0) { @("-Mode", "windowed", "-Width", "$Width", "-Height", "$Height") } else { @("-Mode", "fullscreen4k") }
$sfx = $(if ($Width -gt 0 -and $Height -gt 0) { "_${Width}x${Height}" } else { "" }) + $Suffix   # -Suffix _rerun keeps the first reports
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$src = "C:\steamcmd\steamapps\workshop\content\108600\3403870858\mods\Lifestyle"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
if (-not (Test-Path "$Z\mods\Lifestyle")) {
    if (-not (Test-Path $src)) { "STOP: download Lifestyle: Hobbies (3403870858) with SteamCMD first"; exit 1 }
    Copy-Item $src "$Z\mods\Lifestyle" -Recurse; "the mod copied to Zomboid/mods/Lifestyle"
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
# (-Mouse, Dec 4 2026, the HUD fade: QA's real pointer, release_check_mouse.ps1, for the run; one copy watches each
# place a script's files can land: Zomboid/mod_storage/zed_ui on 42.23, Zomboid/Lua before)
$mouseDirs = @("$Z\mod_storage\zed_ui", "$Z\Lua")
$mouseJobs = @()
if ($Mouse) {
    foreach ($d in $mouseDirs) {
        Remove-Item "$d\zedqa_click.txt", "$d\zedqa_click_done.txt", "$d\zedqa_click_stop.txt" -EA SilentlyContinue
        $mouseJobs += Start-Job -ArgumentList "$qa\release_check_mouse.ps1", $d -ScriptBlock { param($s, $d) & pwsh -NoProfile -File $s -MaxMinutes 120 -LuaDir $d 2>&1 }
    }
    "the real pointer's helper is on (two copies)"
}
$runs = @(
    @{ save = "ZeD-Shots-LsVan"; mods = @("ZeDQAShim", "LifestyleHobbies"); man = "lifestyle_side_van.txt"; tag = "van" },
    @{ save = "ZeD-Shots-LsZed"; mods = @("ZeD_UI", "LifestyleHobbies"); man = "lifestyle_side_zed.txt"; tag = "zed" }
)
if ($Popups) { $runs = @(@{ save = "ZeD-Shots-LsZed"; mods = @("ZeD_UI", "LifestyleHobbies"); man = "lifestyle_popups_zed.txt"; tag = "zed" }) }
if ($Man) { $runs = @(@{ save = "ZeD-Shots-LsZed"; mods = @("ZeD_UI", "LifestyleHobbies"); man = $Man; tag = "zed" }) }
if ($ManVan) { $runs = @(@{ save = "ZeD-Shots-LsVan"; mods = @("ZeDQAShim", "LifestyleHobbies"); man = $ManVan; tag = "van" }) }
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
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$($r.man)" @size -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_lifestyle_side_$($r.tag)$sfx" 2>&1 | Select-Object -Last 2
            Receive-Job $guard; Stop-Job $guard; Remove-Job $guard
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            "   loaded: " + [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*").Value
            [regex]::Matches($l, "ZEDQA (ls[spalwjdbi]|hf) [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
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
    if ($mouseJobs.Count -gt 0) {
        foreach ($d in $mouseDirs) { Set-Content "$d\zedqa_click_stop.txt" "stop" -EA SilentlyContinue }
        Start-Sleep 2
        foreach ($j in $mouseJobs) { Receive-Job $j | Select-Object -Last 30 | ForEach-Object { "   mouse: $_" }; Stop-Job $j; Remove-Job $j }
        foreach ($d in $mouseDirs) { Remove-Item "$d\zedqa_click_stop.txt", "$d\zedqa_click.txt", "$d\zedqa_click_done.txt" -EA SilentlyContinue }
    }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "LIFESTYLE SIDE DONE $(Get-Date -Format HH:mm:ss)"
}
