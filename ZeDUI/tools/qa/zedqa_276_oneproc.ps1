#Requires -Version 7.0
<#
.SYNOPSIS
    The save picture in ONE game process, compared by picture (Dec 1 2026, QA; punch list 276, Build 4fb906081: the
    picture is the game's own square thumb.png, written at every save).

.DESCRIPTION
    The game remembers every picture path it once failed to load and keeps loaded pictures by path, so the picture is
    checked the way a player meets it, all in one process, on a throwaway copy of the QA save (Saves/Sandbox/
    ZeD-Shots-Thumb, its thumb.png taken away):
      1. the main menu finds no picture; in game still none, Escape opens the pause screen at once
         (zedqa_276_oneproc.lua through zedqa_run.ps1 -KeepOpen);
      2. the game's own Exit (save and exit): thumb.png is written; at the menu the Continue card and the Load preview
         are drawn at 256 px (zedqa_276_oneproc_menu.lua, round 1) and compared with that thumb.png; the save is
         continued;
      3. in game the clock goes to midnight and the game's own Exit saves again (zedqa_276_oneproc_night.lua): a new,
         darker thumb.png; at the menu round 2 must show the new one, not the first.
    The console is not read back while the game runs after an Exit (its lines reach the disk late), so each stop is
    sent until its result shows on disk (thumb.png's time, a picture) and the lines are read after the quit.
    Puts back the staged copy, latestSave, options.ini's font size and language, ModOptions.ini, keysB42.ini,
    mod_storage\zed_ui and the lock, and deletes the throwaway save. Never kills the game.
        $env:ZEDQA_NOSTEAM = "1"; pwsh -File ZeDUI/tools/qa/zedqa_276_oneproc.ps1
#>
$ErrorActionPreference = "Stop"
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"; $reg = "$Z\mods\ZeD-UI\ZeDUI\qa\regression"
$Lua = "$Z\Lua"; $Go = "$Lua\zedqa.go"; $Counter = "$Lua\zedqa.counter"; $Bridge = "$Lua\zedqa.lua"; $Lock = "$Lua\zedqa.lock"
$Console = "$Z\console.txt"; $Shots = "$Z\Screenshots"
$U8 = New-Object System.Text.UTF8Encoding($false)
$Py = "$env:USERPROFILE\Documents\ComfyUI\.venv\Scripts\python.exe"
function W([string]$p, [string]$t) { [IO.File]::WriteAllText($p, $t, $U8) }
function Running { [bool](Get-Process ProjectZomboid64 -EA SilentlyContinue) }
function LogText { try { ([IO.File]::ReadAllText($Console)) -replace "`0", "" } catch { "" } }
function Bump {
    [long]$n = 9999; $t = (Get-Content $Counter -Raw -EA SilentlyContinue)
    if ($t -and $t.Trim() -match '^\d+$') { $n = [long]$t.Trim() }
    if ($n -lt 9999) { $n = 9999 }; $n++
    W $Counter "$n"; W $Go "$n`n"; return $n
}
# sends $chunk every 15 s until $done returns true (up to $sec), the game still running
function SendUntil([string]$chunk, [scriptblock]$done, [int]$sec) {
    W $Bridge $chunk
    $s0 = Get-Date
    while ((Running) -and ((Get-Date) - $s0).TotalSeconds -lt $sec) {
        $null = Bump
        Start-Sleep -Seconds 15
        if (& $done) { return $true }
    }
    return [bool](& $done)
}
# (continuing a save from the menu resets Lua and shows the game's photosensitivity warning again, which waits for a
# click: the same click zedqa_run.ps1 gives at launch, at the centre of the 4K screen, only with the game in front)
function StartClick {
    $proc = Get-Process -Name ProjectZomboid64 -EA SilentlyContinue | Select-Object -First 1
    if (-not $proc -or $proc.MainWindowHandle -eq [IntPtr]::Zero) { return "no click (no game window)" }
    if (-not ('ZedQaOneProcInput' -as [type])) {
        Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedQaOneProcInput {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
}
"@
    }
    [void][ZedQaOneProcInput]::SetProcessDPIAware()
    try { & "$qa\pzfront.ps1" | Out-Null } catch { }
    $fg = [uint32]0
    [void][ZedQaOneProcInput]::GetWindowThreadProcessId([ZedQaOneProcInput]::GetForegroundWindow(), [ref]$fg)
    if ($fg -ne [uint32]$proc.Id) { return "no click (the game is not the front window)" }
    [void][ZedQaOneProcInput]::SetCursorPos(1920, 1080); Start-Sleep -Milliseconds 400
    [void][ZedQaOneProcInput]::SetCursorPos(1922, 1082); Start-Sleep -Milliseconds 300
    [ZedQaOneProcInput]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150
    [ZedQaOneProcInput]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    return "clicked"
}
function Stamp([string]$p) { if (Test-Path $p) { (Get-Item $p).LastWriteTime } else { [datetime]::MinValue } }
function ShotDone([string]$name, [datetime]$after) {
    $p = Join-Path $Shots $name
    if (-not (Test-Path $p)) { return $false }
    $i = Get-Item $p
    return ($i.LastWriteTime -gt $after -and $i.Length -gt 100000)
}

if (Running) { "STOP: the game runs"; exit 1 }
$lk = (Get-Content $Lock -Raw -EA SilentlyContinue); if ($lk -and $lk.Trim() -ne "free") { "STOP: lock $lk"; exit 1 }
if ($env:ZEDQA_NOSTEAM -ne "1") { "STOP: set ZEDQA_NOSTEAM=1"; exit 1 }
$t0 = Get-Date
$save = "$Z\Saves\Sandbox\ZeD-Shots-Thumb"; $thumb = "$save\thumb.png"
$work = "$env:TEMP\zedqa_276_oneproc"; Remove-Item $work -Recurse -Force -EA SilentlyContinue; New-Item -ItemType Directory $work | Out-Null
$MS = "$Z\mod_storage\zed_ui"; $msWas = @{}
if (Test-Path $MS) { Get-ChildItem $MS -File | ForEach-Object { $msWas[$_.Name] = [IO.File]::ReadAllBytes($_.FullName) } }
$keys = "$Z\Lua\keysB42.ini"; $keysWas = if (Test-Path $keys) { [IO.File]::ReadAllBytes($keys) } else { $null }
$st = "$Z\Workshop\ZeD-GUI\Contents"; $aside = "$Z\zed_backups\ZeD-GUI_staged_Contents_aside_20261130"; $moved = $false
$result = @{}
try {
    if (Test-Path $save) { throw "Saves/Sandbox/ZeD-Shots-Thumb is already there (a run that stopped?): look, then delete it" }
    Copy-Item "$Z\Saves\Sandbox\ZeD-QA" $save -Recurse
    if (Test-Path $thumb) { Remove-Item $thumb -Force }
    "the throwaway save: a copy of ZeD-QA with no thumb.png"
    if (Test-Path $st) { Move-Item $st $aside; $moved = $true }
    "== 1. in game $(Get-Date -Format HH:mm:ss)"
    & pwsh -NoProfile -File "$qa\zedqa_run.ps1" -Manifest "$qa\zedqa_276_oneproc.txt" -Mode fullscreen4k -KeepOpen -ShotSave "ZeD-Shots-Thumb" -Report "$reg\$(Get-Date -Format yyyy-MM-dd)_276_oneproc_4k" 2>&1 | Select-Object -Last 2
    if (-not (Running)) { throw "the game is not running after the in-game half" }
    W $Lock "busy (QA: zedqa_276_oneproc.ps1, the game kept open for the saves and the menu)"   # (the runner wrote free)
    $script:heldLock = $true
    W "$Lua\zedqa.autoload" "0"
    W "$Z\latestSave.ini" "ZeD-Shots-Thumb`r`nSandbox`r`n"   # (the runner put the director's back: the Continue card is the copy's)

    "== 2. the game's own Exit $(Get-Date -Format HH:mm:ss)"
    $exit = "-- zedqa_276_oneproc.ps1: the game's own Exit (save and exit to the main menu)`nif getPlayer and getPlayer() ~= nil and MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) end`n"
    $ok = SendUntil $exit { (Stamp $thumb) -gt $t0 } 240
    if (-not $ok) { throw "no thumb.png after the first Exit" }
    Start-Sleep -Seconds 5
    Copy-Item $thumb "$work\thumb1.png"; "   thumb.png written $((Get-Item $thumb).LastWriteTime)"
    Start-Sleep -Seconds 15   # (the in-game bridge is gone: what is sent next is for the menu)
    $r1 = Get-Date
    $ok = SendUntil ("ZEDQA_TH_ROUND = 1`n" + [IO.File]::ReadAllText("$qa\zedqa_276_oneproc_menu.lua")) { ShotDone "q276m_round1.png" $r1 } 300
    if (-not $ok) { throw "the menu's round 1 never ran" }
    Start-Sleep -Seconds 8
    Copy-Item "$Shots\q276m_round1.png" "$work\round1.png"
    "   round 1 at the menu, then the save continued"

    "== 3. in game at midnight, the game's own Exit again $(Get-Date -Format HH:mm:ss)"
    $s1 = Stamp $thumb
    foreach ($k in 1..3) { Start-Sleep -Seconds 8; "   start click: " + (StartClick) }
    $ok = SendUntil ([IO.File]::ReadAllText("$qa\zedqa_276_oneproc_night.lua")) { (Stamp $thumb) -gt $s1 } 400
    if (-not $ok) { throw "no new thumb.png after the second Exit" }
    Start-Sleep -Seconds 5
    Copy-Item $thumb "$work\thumb2.png"; "   thumb.png written again $((Get-Item $thumb).LastWriteTime)"
    Start-Sleep -Seconds 15
    $r2 = Get-Date
    $ok = SendUntil ("ZEDQA_TH_ROUND = 2`n" + [IO.File]::ReadAllText("$qa\zedqa_276_oneproc_menu.lua")) { ShotDone "q276m_round2.png" $r2 } 300
    if (-not $ok) { throw "the menu's round 2 never ran" }
    Start-Sleep -Seconds 8
    Copy-Item "$Shots\q276m_round2.png" "$work\round2.png"
    $script:allSent = $true
}
finally {
    if (Running) {
        W $Bridge "-- zedqa_276_oneproc.ps1: quit`nif MainScreen and MainScreen.instance and not MainScreen.instance.inGame and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() elseif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end`n"
        $null = Bump
        $q0 = Get-Date; $again = 0
        while ((Running) -and ((Get-Date) - $q0).TotalSeconds -lt 150) { Start-Sleep -Seconds 3; if (((Get-Date) - $q0).TotalSeconds -ge (20 * ($again + 1)) -and $again -lt 6) { $null = Bump; $again++ } }
    }
    if (-not (Running)) {
        # the lines of every stop, read now that the game has closed
        $l = LogText
        foreach ($tag in "q276p", "q276m", "q276n") { [regex]::Matches($l, "ZEDQA $tag [^\r\n]*") | ForEach-Object { "   " + $_.Value.Substring(6) } }
        # by picture: each round's two drawn squares against the two thumb.png files
        if ((Test-Path "$work\round1.png") -and (Test-Path "$work\thumb1.png")) {
            & $Py -I -c @"
import sys
from PIL import Image, ImageChops, ImageStat
w = sys.argv[1]
def d(a, b): return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 3
t1 = Image.open(w + '/thumb1.png').convert('RGB')
t2 = Image.open(w + '/thumb2.png').convert('RGB') if __import__('os').path.exists(w + '/thumb2.png') else None
if t2 is not None: print('   the two thumb.png files differ by %.1f (0 = the same picture)' % d(t1, t2))
for r in (1, 2):
    p = w + '/round%d.png' % r
    if not __import__('os').path.exists(p): continue
    s = Image.open(p).convert('RGB')
    for name, x in (('the Continue card', 20), ('the Load preview', 300)):
        c = s.crop((x, 20, x + 256, 276))
        a = d(c, t1); b = d(c, t2) if t2 is not None else None
        want = t1 if r == 1 else t2
        if b is None: verdict = 'PASS' if a < 8 else 'FAIL'
        else: verdict = 'PASS' if ((r == 1 and a < b) or (r == 2 and b < a)) and min(a, b) < 8 else 'FAIL'
        print('   %s round %d: %s shows %s (off the first thumb by %.1f%s)' % (verdict, r, name, 'the first save picture' if r == 1 else 'the newer save picture', a, '' if b is None else ', off the second by %.1f' % b))
"@ $work
        }
        if ($moved -and (Test-Path $aside)) { Move-Item $aside $st }
        if (Test-Path "$Lua\zedqa_modoptions_keep.ini") { Copy-Item "$Lua\zedqa_modoptions_keep.ini" "$Lua\ModOptions.ini" -Force; Remove-Item "$Lua\zedqa_modoptions_keep.ini" -Force; "ModOptions.ini put back" }
        if ($null -ne $keysWas) { [IO.File]::WriteAllBytes($keys, $keysWas) }
        if (Test-Path $MS) { Get-ChildItem $MS -File | Where-Object { -not $msWas.ContainsKey($_.Name) } | Remove-Item -Force }
        foreach ($k in $msWas.Keys) { [IO.File]::WriteAllBytes((Join-Path $MS $k), $msWas[$k]) }
        if (Test-Path $save) { Remove-Item $save -Recurse -Force; "the throwaway save deleted" }
        if ($script:heldLock) { W $Lock "free" }
    } else { "NOT put back: the game still runs (close it, then put back by hand; the throwaway save is Saves/Sandbox/ZeD-Shots-Thumb)" }
    Copy-Item "$Z\zed_backups\latestSave_director_20261114.ini" "$Z\latestSave.ini" -Force
    $ini = "$Z\options.ini"; $t = [IO.File]::ReadAllText($ini)
    $t = [regex]::Replace($t, '(?m)^fontSize=.*$', 'fontSize=3'); $t = [regex]::Replace($t, '(?m)^language=.*$', 'language=EN')
    [IO.File]::WriteAllText($ini, $t)
    "lock: " + (Get-Content $Lock -Raw)
    "ONEPROC DONE $(Get-Date -Format HH:mm:ss) (pictures in $work)"
}
