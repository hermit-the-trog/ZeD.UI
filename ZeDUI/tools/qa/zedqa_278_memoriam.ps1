#Requires -Version 7.0
<#
.SYNOPSIS
    Punch list 278, In Memoriam, in one game process (Dec 1 2026, QA; Build 3b4c25e40).

.DESCRIPTION
    A throwaway copy of the QA save (Saves/Sandbox/ZeD-Shots-Memoriam, deleted after): in game, kills, skills, books and
    a recipe, then the character dies and the report, the alert's row, the pad and the window are checked
    (zedqa_278_memoriam.lua, through zedqa_run.ps1 -KeepOpen). Then the alert's own Main menu takes the same game to the
    desk, where the In Memoriam app is checked (zedqa_278_memoriam_menu.lua, sent until it runs: the console reaches
    the disk late while the game runs, so each stop waits for its pictures and the lines are read after the quit).
    Puts back latestSave, options.ini's font size and language, ModOptions.ini, keysB42.ini, mod_storage\zed_ui (the
    report file the death wrote included), the clipboard is the script's own job, and the lock. Never kills the game.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/zedqa_278_memoriam.ps1 [-Window]
#>
param([switch]$Window, [switch]$Safe)   # -Safe: zedqa_278_safe.lua alone (safe mode's death screen), no desk half
$ErrorActionPreference = "Stop"
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$Lua = "$Z\Lua"; $Go = "$Lua\zedqa.go"; $Counter = "$Lua\zedqa.counter"; $Bridge = "$Lua\zedqa.lua"; $Lock = "$Lua\zedqa.lock"
$Console = "$Z\console.txt"; $Shots = "$Z\Screenshots"
$U8 = New-Object System.Text.UTF8Encoding($false)
function W([string]$p, [string]$t) { [IO.File]::WriteAllText($p, $t, $U8) }
function Running { [bool](Get-Process ProjectZomboid64 -EA SilentlyContinue) }
function LogText { try { ([IO.File]::ReadAllText($Console)) -replace "`0", "" } catch { "" } }
function Bump {
    [long]$n = 9999; $t = (Get-Content $Counter -Raw -EA SilentlyContinue)
    if ($t -and $t.Trim() -match '^\d+$') { $n = [long]$t.Trim() }
    if ($n -lt 9999) { $n = 9999 }; $n++
    W $Counter "$n"; W $Go "$n`n"; return $n
}
function ShotDone([string]$name, [datetime]$after) {
    $p = Join-Path $Shots $name
    if (-not (Test-Path $p)) { return $false }
    $i = Get-Item $p
    return ($i.LastWriteTime -gt $after -and $i.Length -gt 100000)
}

if (Running) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content $Lock -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if ($env:ZEDQA_NOSTEAM -ne "1") { "STOP: set ZEDQA_NOSTEAM=1"; exit 1 }
if (Test-Path "$Z\Workshop\ZeD-GUI\Contents") { "STOP: a staged ZeD-GUI copy is in Zomboid/Workshop (move it aside first)"; exit 1 }
$t0 = Get-Date
$save = "$Z\Saves\Sandbox\ZeD-Shots-Memoriam"
$MS = "$Z\mod_storage\zed_ui"; $msWas = @{}
if (Test-Path $MS) { Get-ChildItem $MS -File | ForEach-Object { $msWas[$_.Name] = [IO.File]::ReadAllBytes($_.FullName) } }
$luaMem = "$Lua\ZeD_InMemoriam.txt"; $luaMemWas = if (Test-Path $luaMem) { [IO.File]::ReadAllBytes($luaMem) } else { $null }
$keys = "$Z\Lua\keysB42.ini"; $keysWas = if (Test-Path $keys) { [IO.File]::ReadAllBytes($keys) } else { $null }
$size = if ($Window) { "deck" } else { "4k" }
$mode = if ($Window) { @("-Mode", "windowed", "-Width", "1280", "-Height", "800") } else { @("-Mode", "fullscreen4k") }
try {
    if (Test-Path $save) { throw "Saves/Sandbox/ZeD-Shots-Memoriam is already there (a run that stopped?): look, then delete it" }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    "the throwaway save: a copy of ZeD-QA"
    if ($Safe) {
        "== safe mode: in game, the death $(Get-Date -Format HH:mm:ss)"
        & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\zedqa_278_safe.txt" @mode -ShotSave "ZeD-Shots-Memoriam" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_278_safe_$size" 2>&1 | Select-Object -Last 2
        $script:safeDone = $true
        return
    }
    "== 1. in game, the death $(Get-Date -Format HH:mm:ss)"
    & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\zedqa_278_memoriam.txt" @mode -KeepOpen -ShotSave "ZeD-Shots-Memoriam" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_278_memoriam_$size" 2>&1 | Select-Object -Last 2
    if (-not (Running)) { throw "the game is not running after the in-game half" }
    W $Lock "busy (QA: zedqa_278_memoriam.ps1, the game kept open for the desk check)"
    $script:heldLock = $true
    W "$Lua\zedqa.autoload" "0"
    "== 2. the alert's Main menu, the same game $(Get-Date -Format HH:mm:ss)"
    W $Bridge "-- zedqa_278_memoriam.ps1: the death alert's own Main menu`nlocal a = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[0]`nif a and a:isVisible() and a.onExit then a:onExit() end`n"
    $null = Bump
    Start-Sleep -Seconds 30
    "== 3. the desk's In Memoriam app (sent until it runs) $(Get-Date -Format HH:mm:ss)"
    W $Bridge ([IO.File]::ReadAllText("$qa\zedqa_278_memoriam_menu.lua"))
    $m0 = Get-Date
    while ((Running) -and ((Get-Date) - $m0).TotalSeconds -lt 360) {
        $null = Bump
        Start-Sleep -Seconds 15
        if (ShotDone "q278m_delete_ask.png" $m0) { break }
    }
    Start-Sleep -Seconds 12
    $script:menuSent = $true
    # the report file as the death wrote it (before the desk's Delete took the entry out: read now for the record)
}
finally {
    if (Running) {
        W $Bridge "-- zedqa_278_memoriam.ps1: quit`nif MainScreen and MainScreen.instance and not MainScreen.instance.inGame and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() elseif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end`n"
        $null = Bump
        $q0 = Get-Date; $again = 0
        while ((Running) -and ((Get-Date) - $q0).TotalSeconds -lt 150) { Start-Sleep -Seconds 3; if (((Get-Date) - $q0).TotalSeconds -ge (20 * ($again + 1)) -and $again -lt 6) { $null = Bump; $again++ } }
    }
    if (-not (Running)) {
        $l = LogText
        foreach ($tag in "q278", "q278m", "q278s") { [regex]::Matches($l, "ZEDQA $tag [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) } }
        # the game's error lines that name ZeD's own files (not this check's)
        $zedErr = [regex]::Matches($l, "(?m)^.*(ERROR|Exception)[^\r\n]*\r?\n(?:[^\r\n]*\r?\n){0,6}") | Where-Object { $_.Value -match 'MOD:ZeD-GUI' -and $_.Value -notmatch 'QABridge\.lua' }
        "   error blocks naming ZeD's files (not the QA bridge): " + @($zedErr).Count
        $zedErr | Select-Object -First 3 | ForEach-Object { ($_.Value -split "`n" | Select-Object -First 6 | ForEach-Object { "     " + $_.TrimEnd() }) -join "`n" }
        $mf = @("$MS\ZeD_InMemoriam.txt", $luaMem) | Where-Object { Test-Path $_ } | Select-Object -First 1
        "   the report file after the run: " + $(if ($mf) { $mf.Replace($env:USERPROFILE, '%USERPROFILE%') + " ($((Get-Item $mf).Length) bytes)" } else { "none" })
        if ($Window) { & "$qa\pzrestorewin.ps1" 2>&1 | Select-Object -Last 1 }
        if (Test-Path "$Lua\zedqa_modoptions_keep.ini") { Copy-Item "$Lua\zedqa_modoptions_keep.ini" "$Lua\ModOptions.ini" -Force; Remove-Item "$Lua\zedqa_modoptions_keep.ini" -Force; "ModOptions.ini put back" }
        if ($null -ne $keysWas) { [IO.File]::WriteAllBytes($keys, $keysWas) }
        if (Test-Path $MS) { Get-ChildItem $MS -File | Where-Object { -not $msWas.ContainsKey($_.Name) } | Remove-Item -Force }
        foreach ($k in $msWas.Keys) { [IO.File]::WriteAllBytes((Join-Path $MS $k), $msWas[$k]) }
        if ($null -ne $luaMemWas) { [IO.File]::WriteAllBytes($luaMem, $luaMemWas) } elseif (Test-Path $luaMem) { Remove-Item $luaMem -Force }
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "the throwaway save deleted" }
        if ($script:heldLock) { W $Lock "free" }
    } else { "NOT put back: the game still runs (close it, then put back by hand; the throwaway save is Saves/Sandbox/ZeD-Shots-Memoriam)" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content $Lock -Raw)
    "MEMORIAM DONE $(Get-Date -Format HH:mm:ss)"
}
