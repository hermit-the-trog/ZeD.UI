#Requires -Version 7.0
<#
.SYNOPSIS
    1.1 (Dec 10 2026, QA, Hermit: "Yes, run it"): Nearby loot and melixrism's mods, at 4K, -nosteam.

.DESCRIPTION
    Two runs on throwaway copies of the QA save (deleted after):
      plain  ZeD-Shots-OneOneA, ZeD_UI alone: zedqa_11_plain.txt (Nearby loot, then ZeD alone); sets the key to K
      mods   ZeD-Shots-OneOneB, ZeD_UI and the five mods: zedqa_11_mods.txt (the key still K after the restart first)
    The mods are copied to Zomboid/mods from the SteamCMD downloads for the run and taken out after (-nosteam loads
    mods from there). ModOptions.ini is copied first and put back after (the key, the moodle place). latestSave.ini,
    fontSize=3 and language=EN are put back. Reports qa/regression/<date>_11_<plain|mods>_4k.md; each run's console
    to $env:TEMP\z11_<run>_console.txt.
        pwsh -File ZeDUI/tools/qa/zedqa_11_run.ps1 [-Only plain|mods] [-Recheck]
    -Recheck runs zedqa_11_key.txt (ZeD alone: the key by ZeD setup's Apply) then zedqa_11_mods2.txt (the mods: the key
    still K, the Pop's card, the gas mask, the Burden fold's rows and buttons); reports _11_key_4k and _11_mods2_4k.
#>
param([string]$Only = "", [switch]$Recheck, [switch]$Recheck2)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$WC = "C:\steamcmd\steamapps\workshop\content\108600"
$mods = @(
    @{ ws = "3824857053"; dir = "LimberUp"; id = "LimberUp" },
    @{ ws = "3848118948"; dir = "NutritionReborn"; id = "NutritionReborn" },
    @{ ws = "3677430162"; dir = "ArmorMakesSense"; id = "ArmorMakesSense" },
    @{ ws = "3794631052"; dir = "HighlightDeadAnimals"; id = "HighlightDeadAnimals" },
    @{ ws = "3794630177"; dir = "HighlightInreractibles"; id = "HighlightInteractibles" }
)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
foreach ($m in $mods) {
    if (Test-Path "$Z\mods\$($m.dir)") { "STOP: Zomboid/mods/$($m.dir) is already there: look first"; exit 1 }
    if (-not (Test-Path "$WC\$($m.ws)\mods\$($m.dir)")) { "STOP: no SteamCMD download $($m.ws)"; exit 1 }
}
$env:ZEDQA_NOSTEAM = "1"
$modOpts = "$Z\Lua\ModOptions.ini"; if (-not (Test-Path $modOpts)) { $modOpts = "$Z\ModOptions.ini" }
$keepOpts = if (Test-Path $modOpts) { [IO.File]::ReadAllBytes($modOpts) } else { $null }
"ModOptions.ini kept: $modOpts ($(if ($keepOpts) { $keepOpts.Length } else { 'missing' }) bytes)"
$copied = @()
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
    @{ tag = "plain"; save = "ZeD-Shots-OneOneA"; ids = @("ZeD_UI"); man = "zedqa_11_plain.txt"; grep = "nl11" },
    @{ tag = "mods"; save = "ZeD-Shots-OneOneB"; ids = @("ZeD_UI") + ($mods | ForEach-Object { $_.id }); man = "zedqa_11_mods.txt"; grep = "m11" }
)
if ($Recheck) {
    $runs[0].tag = "key"; $runs[0].man = "zedqa_11_key.txt"; $runs[0].grep = "k11"
    $runs[1].tag = "mods2"; $runs[1].man = "zedqa_11_mods2.txt"; $runs[1].grep = "m11b"
}
if ($Recheck2) {
    # (the key line ZeD setup's Apply wrote in zedqa_11_key.lua, carried into the file this one run starts with)
    $runs = @($runs[1]); $runs[0].tag = "mods3"; $runs[0].man = "zedqa_11_mods3.txt"; $runs[0].grep = "m11c"
    $t = [IO.File]::ReadAllText($modOpts)
    $t = [regex]::Replace($t, '(?m)^keybind\|ZeD_UI\|nearbyLootKey\|\d+', 'keybind|ZeD_UI|nearbyLootKey|37')
    if ($t -notmatch '(?m)^keybind\|ZeD_UI\|nearbyLootKey\|') { $t = $t.TrimEnd() + "`r`nkeybind|ZeD_UI|nearbyLootKey|37`r`n" }
    [IO.File]::WriteAllText($modOpts, $t)
    "ModOptions.ini: " + ((Select-String -Path $modOpts -Pattern "nearbyLootKey").Line)
}
if ($Only) { $runs = @($runs | Where-Object { $_.tag -eq $Only }) }
try {
    foreach ($m in $mods) { Copy-Item "$WC\$($m.ws)\mods\$($m.dir)" "$Z\mods\$($m.dir)" -Recurse; $copied += $m.dir }
    "mods copied in: $($copied -join ', ')"
    foreach ($r in $runs) {
        $save = "$Z\Saves\Sandbox\$($r.save)"
        try {
            if (Test-Path $save) { throw "$($r.save) is already there: look, then delete it" }
            Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
            $txt = "VERSION = 1,`r`n`r`nmods`r`n{`r`n" + (($r.ids | ForEach-Object { "    mod = $_," }) -join "`r`n") + "`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
            [IO.File]::WriteAllText("$save\mods.txt", $txt)
            "== $($r.tag): $($r.save), mods $($r.ids -join ', ') $(Get-Date -Format HH:mm:ss)"
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\$($r.man)" -Mode fullscreen4k -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_11_$($r.tag)_4k" 2>&1 | Select-Object -Last 3
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            [IO.File]::WriteAllText("$env:TEMP\z11_$($r.tag)_console.txt", $l)
            "   loaded: " + [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*").Value
            [regex]::Matches($l, "ZEDQA $($r.grep) [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) }
            [regex]::Matches($l, "(?m)^.*\[ZeD\][^\r\n]*") | Select-Object -First 30 | ForEach-Object { "   zed: " + $_.Value.Trim() }
            [regex]::Matches($l, "(?m)^.*(ERROR|Exception|attempted index|tried to call nil|not available to mods)[^\r\n]*") | Select-Object -First 12 | ForEach-Object { "   ! " + $_.Value.Trim() }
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
        foreach ($d in $copied) { Remove-Item "$Z\mods\$d" -Recurse -Force }
        if ($copied.Count) { "mods taken out of Zomboid/mods: $($copied -join ', ')" }
        if ($keepOpts) { [IO.File]::WriteAllBytes($modOpts, $keepOpts); "ModOptions.ini put back" }
    } else { "NOT put back: the game still runs (mods and ModOptions.ini left)" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "latestSave: " + ((Get-Content "$Z\latestSave.ini") -join " ") + "; lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "Z11 DONE $(Get-Date -Format HH:mm:ss)"
}
