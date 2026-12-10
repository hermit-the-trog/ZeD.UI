#Requires -Version 7.0
<#
.SYNOPSIS
    Punch 307 (Dec 9 2026, QA): B42 Comfortable Drying Rack Handling (3800366689, mod id B42CDRH) with ZeD, the mod
    on and off, rack_check.txt at 4K or in a window.

.DESCRIPTION
    Throwaway copies of the QA save (deleted after): Saves/Sandbox/ZeD-Shots-RackOn (ZeD_UI and B42CDRH) and
    ZeD-Shots-RackOff (ZeD_UI alone). The mod is copied to Zomboid/mods/B42CDRH from the SteamCMD download for the
    run and taken out after (-nosteam loads mods from there). Reports qa/regression/<date>_rack_<on|off><size>.md.
    latestSave.ini, fontSize=3 and language=EN are put back. Lifestyle_side_run.ps1's guards.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/rack_run.ps1 [-Only on|off] [-Width 1280 -Height 800]
#>
param([string]$Only = "", [int]$Width = 0, [int]$Height = 0)
$size = if ($Width -gt 0 -and $Height -gt 0) { @("-Mode", "windowed", "-Width", "$Width", "-Height", "$Height") } else { @("-Mode", "fullscreen4k") }
$sfx = if ($Width -gt 0 -and $Height -gt 0) { "_${Width}x${Height}" } else { "_4k" }
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$src = "C:\steamcmd\steamapps\workshop\content\108600\3800366689\mods\B42CDRH"
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content "$Z\Lua\zedqa.lock" -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop"; exit 1 }
$copied = $false
if (-not (Test-Path "$Z\mods\B42CDRH")) {
    if (-not (Test-Path $src)) { "STOP: download the mod (3800366689) with SteamCMD first"; exit 1 }
    Copy-Item $src "$Z\mods\B42CDRH" -Recurse; $copied = $true; "the mod copied to Zomboid/mods/B42CDRH"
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
    @{ save = "ZeD-Shots-RackOn"; mods = @("ZeD_UI", "B42CDRH"); tag = "on" },
    @{ save = "ZeD-Shots-RackOff"; mods = @("ZeD_UI"); tag = "off" }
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
            & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\rack_check.txt" @size -ShotSave $r.save -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_rack_$($r.tag)$sfx" 2>&1 | Select-Object -Last 2
            Receive-Job $guard; Stop-Job $guard; Remove-Job $guard
            $l = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", ""
            "   loaded: " + [regex]::Match($l, "Loading WorldDictionary:[^\r\n]*").Value
            [regex]::Matches($l, "ZEDQA dr7 [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(10) }
            [regex]::Matches($l, "(?m)^.*(ERROR|Exception|attempted index)[^\r\n]*") | Select-Object -First 8 | ForEach-Object { "   ! " + $_.Value.Trim() }
            Copy-Item "$Z\console.txt" "$env:TEMP\rack_$($r.tag)$sfx`_console.txt" -Force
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
    if ($copied -and -not (Get-Process ProjectZomboid64 -EA SilentlyContinue)) { Remove-Item "$Z\mods\B42CDRH" -Recurse -Force; "the mod's copy taken out of Zomboid/mods" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content "$Z\Lua\zedqa.lock" -Raw)
    "RACK DONE $(Get-Date -Format HH:mm:ss)"
}
