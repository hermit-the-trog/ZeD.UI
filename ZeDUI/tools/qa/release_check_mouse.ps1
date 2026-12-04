# ZeDUI/tools/qa/release_check_mouse.ps1  (Nov 2 2026, QA; punch list 70)
# The release check's real mouse. Watches %USERPROFILE%\Zomboid\Lua\zedqa_click.txt ("right x y", "left x y" or "move x y" (the cursor only, Nov 3 2026),
# "sweep x1 y1 x2 y2 ms" (a steady move, Dec 4 2026), "wheel x y n" (n notches, up when positive, Dec 4 2026),
# the game's pixels, turned into the desktop's through the game window's client corner); for each request brings the game to the front (pzfront.ps1), moves the desktop cursor there and
# presses the button, then writes "done" to zedqa_click_done.txt and deletes the request. Stops by itself after
# -MaxMinutes, or when the file zedqa_click_stop.txt appears. Started by release_check.ps1; never on its own while the
# director uses the machine.
param([int]$MaxMinutes = 15, [string]$LuaDir = "")
$ErrorActionPreference = "Stop"
# (Dec 2 2026: on 42.23 a script run through ZeD writes its files to Zomboid/mod_storage/zed_ui, not Zomboid/Lua: -LuaDir
# points the helper there; its "done" is read back from there first)
$lua = $(if ($LuaDir) { $LuaDir } elseif ($env:ZEDQA_ZDIR) { Join-Path $env:ZEDQA_ZDIR "Lua" } else { "$($env:USERPROFILE)\Zomboid\Lua" })
$req = Join-Path $lua "zedqa_click.txt"
$done = Join-Path $lua "zedqa_click_done.txt"
$stop = Join-Path $lua "zedqa_click_stop.txt"
Add-Type -Namespace ZedQA -Name Mouse -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, System.UIntPtr extra);
[StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
[DllImport("user32.dll")] public static extern bool ClientToScreen(System.IntPtr hWnd, ref POINT p);
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, System.UIntPtr extra);
'@
[ZedQA.Mouse]::SetProcessDPIAware() | Out-Null
$front = Join-Path $PSScriptRoot "pzfront.ps1"
# (Dec 2 2026: the game reads the done file every few frames; a write that met its open read stopped the helper for good
# under ErrorAction Stop, mid-run. The answer is tried again for a second.)
function Write-Done([string]$text) {
    for ($i = 0; $i -lt 20; $i++) {
        try { Set-Content -Path $done -Value $text -NoNewline -ErrorAction Stop; return } catch { Start-Sleep -Milliseconds 50 }
    }
}
# the game's pixels to the desktop's (a windowed game's start at its client corner); returns @(x, y)
function To-Screen([int]$x, [int]$y) {
    $pz = $(if ($env:ZEDQA_FRONT_PID) { Get-Process -Id ([int]$env:ZEDQA_FRONT_PID) -ErrorAction SilentlyContinue } else { Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1 })
    if ($pz) {
        $pt = New-Object ZedQA.Mouse+POINT
        $pt.X = $x; $pt.Y = $y
        [ZedQA.Mouse]::ClientToScreen($pz.MainWindowHandle, [ref]$pt) | Out-Null
        return @($pt.X, $pt.Y)
    }
    return @($x, $y)
}
$until = (Get-Date).AddMinutes($MaxMinutes)
while ((Get-Date) -lt $until -and -not (Test-Path $stop)) {
    # (Nov 9 2026: a read or delete that races the game's write of the request used to stop the helper for good under
    # ErrorAction Stop, and every later step said "the mouse helper never answered"; now that request is tried again)
    if (Test-Path $req) {
        try { $line = ([string](Get-Content $req -Raw -ErrorAction Stop)).Trim(); Remove-Item $req -Force -ErrorAction Stop }
        catch { Start-Sleep -Milliseconds 100; continue }
        if ($line -match '^(keydown|keyup)\s+(\d+)\s+(\d+)$') {   # (Nov 11 2026, the cinema shots: a key held, e.g. W to drive; virtual key + scan code)
            $kd, $vk, $sc = $Matches[1], [byte][int]$Matches[2], [byte][int]$Matches[3]
            if (Test-Path $front) { & $front | Out-Null }
            Start-Sleep -Milliseconds 200
            [ZedQA.Mouse]::keybd_event($vk, $sc, $(if ($kd -eq "keyup") { 2 } else { 0 }), [UIntPtr]::Zero)
            Write-Done "done $kd $vk"
            Write-Output "release_check_mouse: $kd $vk"
        }
        elseif ($line -match '^sweep\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)$') {
            # (Dec 4 2026, the HUD fade: "sweep x1 y1 x2 y2 ms" moves the cursor in a straight line from the first point
            # to the second over ms, a step about every 15 ms, never still for long; the moves done one by one rest
            # half a second each, which the fade counts as the pointer resting)
            $x1, $y1, $x2, $y2, $ms = [int]$Matches[1], [int]$Matches[2], [int]$Matches[3], [int]$Matches[4], [int]$Matches[5]
            if (Test-Path $front) { & $front | Out-Null }
            Start-Sleep -Milliseconds 300
            $a = To-Screen $x1 $y1; $b = To-Screen $x2 $y2
            [ZedQA.Mouse]::SetCursorPos($a[0], $a[1]) | Out-Null
            Start-Sleep -Milliseconds 250
            $n = [Math]::Max(1, [int]($ms / 15))
            $sw = [Diagnostics.Stopwatch]::StartNew()
            for ($i = 1; $i -le $n; $i++) {
                $f = $i / $n
                [ZedQA.Mouse]::SetCursorPos([int]($a[0] + ($b[0] - $a[0]) * $f), [int]($a[1] + ($b[1] - $a[1]) * $f)) | Out-Null
                while ($sw.ElapsedMilliseconds -lt [int]($ms * $f)) { Start-Sleep -Milliseconds 1 }
            }
            Write-Done "done sweep $($b[0]) $($b[1])"
            Write-Output "release_check_mouse: sweep to $($b[0]),$($b[1]) in $($sw.ElapsedMilliseconds) ms"
        }
        elseif ($line -match '^wheel\s+(\d+)\s+(\d+)\s+(-?\d+)$') {
            # (Dec 4 2026, the HUD fade: "wheel x y n" moves the cursor there, then turns the wheel n notches: up for a
            # positive n, down for a negative one)
            $x, $y, $n = [int]$Matches[1], [int]$Matches[2], [int]$Matches[3]
            if (Test-Path $front) { & $front | Out-Null }
            Start-Sleep -Milliseconds 300
            $a = To-Screen $x $y
            [ZedQA.Mouse]::SetCursorPos($a[0], $a[1]) | Out-Null
            Start-Sleep -Milliseconds 250
            $data = [BitConverter]::ToUInt32([BitConverter]::GetBytes([int](120 * $n)), 0)
            [ZedQA.Mouse]::mouse_event(0x800, 0, 0, $data, [UIntPtr]::Zero)
            Write-Done "done wheel $($a[0]) $($a[1]) $n"
            Write-Output "release_check_mouse: wheel $n at $($a[0]),$($a[1])"
        }
        elseif ($line -match '^(right|left|move|down|up)\s+(\d+)\s+(\d+)$') {   # (down, up: Nov 6 2026, the left button held for a real drag)
            $btn, $x, $y = $Matches[1], [int]$Matches[2], [int]$Matches[3]
            if (Test-Path $front) { & $front | Out-Null }
            Start-Sleep -Milliseconds 300
            # the game's pixels are its window's client area: in a windowed game they start at the client's corner
            $pz = $(if ($env:ZEDQA_FRONT_PID) { Get-Process -Id ([int]$env:ZEDQA_FRONT_PID) -ErrorAction SilentlyContinue } else { Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1 })   # (ZEDQA_FRONT_PID, Nov 12 2026: that copy of the game when several run)
            if ($pz) {
                $pt = New-Object ZedQA.Mouse+POINT
                $pt.X = $x; $pt.Y = $y
                [ZedQA.Mouse]::ClientToScreen($pz.MainWindowHandle, [ref]$pt) | Out-Null
                $x, $y = $pt.X, $pt.Y
            }
            [ZedQA.Mouse]::SetCursorPos($x, $y) | Out-Null
            Start-Sleep -Milliseconds 250   # (the game reads the cursor every frame: let it see the move first)
            if ($btn -eq "down") { [ZedQA.Mouse]::mouse_event(0x2, 0, 0, 0, [UIntPtr]::Zero) }
            elseif ($btn -eq "up") { [ZedQA.Mouse]::mouse_event(0x4, 0, 0, 0, [UIntPtr]::Zero) }
            elseif ($btn -ne "move") {
                $down, $up = if ($btn -eq "right") { 0x8, 0x10 } else { 0x2, 0x4 }
                [ZedQA.Mouse]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero)
                Start-Sleep -Milliseconds 120   # (held past one 100 ms UI update)
                [ZedQA.Mouse]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
            }
            Write-Done "done $btn $x $y"
            Write-Output "release_check_mouse: $btn-click at $x,$y"
        }
    }
    Start-Sleep -Milliseconds 200
}
if (Test-Path $stop) { Remove-Item $stop -Force }
