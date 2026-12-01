#Requires -Version 7.0
<#
.SYNOPSIS
    ZeD's save picture in ONE game process (Dec 1 2026, QA; punch list 276, Build 4c9330e84).

.DESCRIPTION
    The game keeps every picture path it once failed to load (Texture.nullTextures) until it restarts, so the picture
    must be checked the way a player meets it, all in one process: the main menu with no picture of ZeD-QA on disk
    (its Continue card looks for one), the game, Escape (ZeD takes the picture), the game's own Exit to the main menu,
    then the Continue card and the Load preview (zedqa_nov30m.lua). zedqa_run.ps1 -KeepOpen runs the in-game half
    (zedqa_276_oneproc.lua); this script then drives the bridge itself: Exit, the menu check, the quit to the desktop.
    Puts back the staged copy, latestSave, options.ini's font size and language, ModOptions.ini, keysB42.ini,
    mod_storage\zed_ui and the lock. Never kills the game. Needs ZEDQA_NOSTEAM=1, the lock free and no game running.
        pwsh -File ZeDUI/tools/qa/zedqa_276_oneproc.ps1
    -Probe: the same one-process walk with zedqa_thumb_probe.lua in both halves instead (the game's own square
    thumb.png: does ZeD's code load it, and does Texture.reload bring the one the Exit wrote; Build's question).
#>
param([switch]$Probe)
$ErrorActionPreference = "Stop"
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$Lua = "$Z\Lua"; $Go = "$Lua\zedqa.go"; $Counter = "$Lua\zedqa.counter"; $Bridge = "$Lua\zedqa.lua"; $Lock = "$Lua\zedqa.lock"
$Console = "$Z\console.txt"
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
function WaitLog([string]$pattern, [int]$sec, [int]$from) {
    $t0 = Get-Date
    while (((Get-Date) - $t0).TotalSeconds -lt $sec) {
        Start-Sleep -Seconds 2
        $l = LogText; if ($l.Length -gt $from -and $l.Substring($from) -match $pattern) { return $true }
        if (-not (Running)) { return $false }
    }
    return $false
}

if (Running) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content $Lock -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if ($env:ZEDQA_NOSTEAM -ne "1") { "STOP: set ZEDQA_NOSTEAM=1"; exit 1 }
$t0 = Get-Date
$pic = "$Z\Screenshots\ZeD_save_Sandbox_ZeD-QA.png"
if (Test-Path $pic) { Remove-Item $pic -Force; "removed an old $([IO.Path]::GetFileName($pic)) (the menu must find none)" }
$MS = "$Z\mod_storage\zed_ui"; $msWas = @{}
if (Test-Path $MS) { Get-ChildItem $MS -File | ForEach-Object { $msWas[$_.Name] = [IO.File]::ReadAllBytes($_.FullName) } }
$keys = "$Z\Lua\keysB42.ini"; $keysWas = if (Test-Path $keys) { [IO.File]::ReadAllBytes($keys) } else { $null }
$st = "$Z\Workshop\ZeD-GUI\Contents"; $aside = "$Z\zed_backups\ZeD-GUI_staged_Contents_aside_20261130"; $moved = $false
$man = "$qa\zedqa_276_oneproc.txt"; $gameTag = "q276p"; $menuFile = "$qa\zedqa_nov30m.lua"; $menuTag = "q30m"; $lastShot = "q30m_load.png"
$thumb = "$Z\Saves\Sandbox\ZeD-QA\thumb.png"; $S = "$env:TEMP\zedqa_thumb_probe"
if ($Probe) {
    $man = "$qa\zedqa_thumb_probe.txt"; $gameTag = "q276t"; $menuFile = "$qa\zedqa_thumb_probe.lua"; $menuTag = "q276t"; $lastShot = "q276t_menu_after.png"
    Remove-Item $S -Recurse -Force -EA SilentlyContinue; New-Item -ItemType Directory $S | Out-Null
    if (Test-Path $thumb) { Copy-Item $thumb "$S\thumb_before.png"; "the save's thumb.png before: $((Get-Item $thumb).LastWriteTime)" }
}
try {
    if (Test-Path $st) { Move-Item $st $aside; $moved = $true }
    W "$Z\latestSave.ini" "ZeD-QA`r`nSandbox`r`n"
    "== in game $(Get-Date -Format HH:mm:ss)"
    & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest $man -Mode fullscreen4k -KeepOpen -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_276_oneproc_4k" 2>&1 | Select-Object -Last 2
    $l = LogText
    [regex]::Matches($l, "ZEDQA $gameTag [^\r\n]*") | ForEach-Object { "   " + ($_.Value -replace "^ZEDQA $gameTag ", '') }
    if (-not (Running)) { throw "the game is not running after the in-game half" }
    W $Lock "busy (QA: zedqa_276_oneproc.ps1, the game kept open for the Exit and the menu check)"   # (the runner wrote free)
    $script:heldLock = $true
    "== the game's own Exit to the main menu, same process $(Get-Date -Format HH:mm:ss)"
    W "$Lua\zedqa.autoload" "0"
    $from = (LogText).Length
    W $Bridge "-- zedqa_276_oneproc.ps1: the game's own Exit (save and exit to the main menu)`nif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end`n"
    $null = Bump
    # After the Exit the console file is not read back reliably while the game runs (twice the menu's "bridge armed"
    # line was only on disk once the game had closed), and a bridge that arms primes itself on the go number it finds.
    # So the menu check is sent again every 15 s for 5 minutes, guarded to run once, and its lines are read after the
    # game has closed.
    Start-Sleep -Seconds 20   # (the in-game bridge runs the Exit first: nothing else is sent until the game has left)
    "== the menu half, $([IO.Path]::GetFileName($menuFile)) (sent until it runs) $(Get-Date -Format HH:mm:ss)"
    if ($Probe -and (Test-Path $thumb)) { "   the save's thumb.png after the Exit: $((Get-Item $thumb).LastWriteTime)" }
    $menu = "if not ZEDQA_ONEPROC_MENU then ZEDQA_ONEPROC_MENU = true`n" + [IO.File]::ReadAllText($menuFile) + "`nend`n"
    W $Bridge $menu
    $m0 = Get-Date
    $shot = "$Z\Screenshots\$lastShot"
    while ((Running) -and ((Get-Date) - $m0).TotalSeconds -lt 300) {
        $null = Bump
        Start-Sleep -Seconds 15
        # (the menu half's last picture on disk means it ran: the console is not read back here)
        if ((Test-Path $shot) -and (Get-Item $shot).LastWriteTime -gt $m0) { break }
    }
    Start-Sleep -Seconds 10
    $script:menuSent = $true
}
finally {
    # the quit to the desktop, through the game's own menu function (a vanilla frame)
    if (Running) {
        W $Bridge "-- zedqa_276_oneproc.ps1: quit`nif MainScreen and MainScreen.instance and not MainScreen.instance.inGame and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() elseif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end`n"
        $null = Bump
        $q0 = Get-Date; $again = 0
        while ((Running) -and ((Get-Date) - $q0).TotalSeconds -lt 90) { Start-Sleep -Seconds 3; if (((Get-Date) - $q0).TotalSeconds -ge (20 * ($again + 1)) -and $again -lt 3) { $null = Bump; $again++ } }
    }
    if ($script:menuSent -and -not (Running)) {
        # the menu half's lines: everything after the game left (its last IngameState exit)
        $l = LogText; $i = $l.LastIndexOf("STATE: exit zombie.gameStates.IngameState")
        $tail = if ($i -ge 0) { $l.Substring($i) } else { $l }
        # (not $ms: PowerShell names ignore case, and $MS is the mod_storage folder)
        $menuLines = [regex]::Matches($tail, "ZEDQA $menuTag [^\r\n]*")
        if ($menuLines.Count -eq 0) { "   the menu half never ran (no ZEDQA $menuTag line after the in-game half)" }
        $menuLines | ForEach-Object { "   " + ($_.Value -replace "^ZEDQA $menuTag ", '') }
    }
    if (Running) { "NOT put back: the game still runs (close it, then run this file's put-backs by hand)" }
    else {
        if ($moved -and (Test-Path $aside)) { Move-Item $aside $st }
        if (Test-Path "$Lua\zedqa_modoptions_keep.ini") { Copy-Item "$Lua\zedqa_modoptions_keep.ini" "$Lua\ModOptions.ini" -Force; Remove-Item "$Lua\zedqa_modoptions_keep.ini" -Force; "ModOptions.ini put back" }
        if ($null -ne $keysWas) { [IO.File]::WriteAllBytes($keys, $keysWas) }
        if (Test-Path $MS) { Get-ChildItem $MS -File | Where-Object { -not $msWas.ContainsKey($_.Name) } | Remove-Item -Force }
        foreach ($k in $msWas.Keys) { [IO.File]::WriteAllBytes((Join-Path $MS $k), $msWas[$k]) }
        Get-ChildItem "$Z\Screenshots\ZeD_save_*.png" -EA SilentlyContinue | Where-Object { $_.LastWriteTime -gt $t0 } | ForEach-Object { Remove-Item $_.FullName -Force; "removed $($_.Name)" }
        if ($script:heldLock) { W $Lock "free" }
    }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content $Lock -Raw)
    "ONEPROC DONE $(Get-Date -Format HH:mm:ss)"
}
