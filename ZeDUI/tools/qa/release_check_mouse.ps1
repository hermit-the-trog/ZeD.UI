# ZeDUI/tools/qa/release_check_mouse.ps1  (Nov 2 2026, QA; punch list 70)
# The release check's real mouse. Watches %USERPROFILE%\Zomboid\Lua\zedqa_click.txt ("right x y", "left x y" or "move x y" (the cursor only, Nov 3 2026),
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
