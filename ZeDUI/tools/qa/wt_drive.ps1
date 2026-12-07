#Requires -Version 7.0
<#
.SYNOPSIS
    The real mouse and keyboard for the window timings (Dec 7 2026, QA; wt_kit.lua). Started by wt_run.ps1 before the
    game; it waits for the game, then does what wt_kit.lua asks in Zomboid/Lua/zedqa_wt_req.txt ("seq|op args", game
    pixels) and answers in zedqa_wt_ack.txt ("seq|ok" or "seq|ERR|why"). Ops:
        hello                      answers ok
        move X Y                   the pointer glides there (250 ms)
        click X Y                  glide, rest, press, release (70 ms)
        grab X1 Y1 X2 Y2 MS        a drag pressed as the pointer arrives (no rest before the press)
        path X1 Y1 X2 Y2 MS       glide to the start, then across to the end in MS (a sweep, no button)
        wander X Y MS             glide there, then circle 60 px round it for MS (the pointer kept moving)
        tap X Y                 a quick glide (120 ms) and the press as the pointer arrives: no rest
        dclick X Y                 glide, rest, two clicks 120 ms apart
        rclick X Y                 glide, rest, right press, release
        drag X1 Y1 X2 Y2 MS        glide to the start, press, glide to the end over MS, release
        key NAME HOLD              one key (the game's name: W, TAB, LSHIFT, F1) held HOLD ms
        keys A+B HOLD              both keys held together HOLD ms
        end                        the driver stops
    Real input only while the game is the front window: it brings the game to the front once (pzfront.ps1), and
    answers ERR if it still is not. It stops on "end", when the game closes, or after -Minutes.
#>
param([int]$Minutes = 90)
# (the game writes a mod's files in Zomboid/mod_storage/<mod folder>, zed_ui for ZeD; any other folder there is
# found by the request file)
$MS = "$env:USERPROFILE\Zomboid\mod_storage"
$Lua = Join-Path $MS "zed_ui"
$req = Join-Path $Lua "zedqa_wt_req.txt"; $ack = Join-Path $Lua "zedqa_wt_ack.txt"
function FindReq {
    if (Test-Path $script:req) { return }
    $f = Get-ChildItem $MS -Recurse -Filter "zedqa_wt_req.txt" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($f) { $script:req = $f.FullName; $script:ack = Join-Path $f.DirectoryName "zedqa_wt_ack.txt"; Log "requests found in $($f.DirectoryName)" }
}
$logFile = Join-Path $env:TEMP "zedqa_wt_drive.log"
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class WtIn {
  [StructLayout(LayoutKind.Sequential)] public struct PT { public int X; public int Y; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out PT p);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref PT p);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint type);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  public static int[] Origin(IntPtr h) { PT p; p.X = 0; p.Y = 0; ClientToScreen(h, ref p); return new int[] { p.X, p.Y }; }
  public static int[] Cursor() { PT p; GetCursorPos(out p); return new int[] { p.X, p.Y }; }
}
"@
[void][WtIn]::SetProcessDPIAware()
$sw = [Diagnostics.Stopwatch]::StartNew()
function Log($s) { Add-Content -Path $logFile -Value ("{0,8} {1}" -f $sw.ElapsedMilliseconds, $s) }
Set-Content -Path $logFile -Value "wt_drive $(Get-Date -Format s)"
Get-ChildItem $MS -Recurse -Include "zedqa_wt_req.txt", "zedqa_wt_ack.txt" -ErrorAction SilentlyContinue | Remove-Item -ErrorAction SilentlyContinue

# the game's key names to Windows key codes
$KeyMap = @{ TAB = 0x09; RETURN = 0x0D; ESCAPE = 0x1B; SPACE = 0x20; BACK = 0x08; CAPITAL = 0x14
    LSHIFT = 0xA0; RSHIFT = 0xA1; LCONTROL = 0xA2; RCONTROL = 0xA3; LMENU = 0xA4; RMENU = 0xA5
    UP = 0x26; DOWN = 0x28; LEFT = 0x25; RIGHT = 0x27; GRAVE = 0xC0; MINUS = 0xBD; EQUALS = 0xBB
    LBRACKET = 0xDB; RBRACKET = 0xDD; SEMICOLON = 0xBA; APOSTROPHE = 0xDE; COMMA = 0xBC; PERIOD = 0xBE; SLASH = 0xBF; BACKSLASH = 0xDC }
for ($i = 1; $i -le 12; $i++) { $KeyMap["F$i"] = 0x6F + $i }
function VkOf([string]$n) {
    $n = $n.ToUpper()
    if ($KeyMap.ContainsKey($n)) { return $KeyMap[$n] }
    if ($n.Length -eq 1 -and $n -match '[A-Z0-9]') { return [int][char]$n }
    return $null
}
function KeyDown($vk) {
    $sc = [byte][WtIn]::MapVirtualKey([uint32]$vk, 0)
    $ext = if ($vk -in 0x25, 0x26, 0x27, 0x28, 0xA3, 0xA5) { 1 } else { 0 }
    [WtIn]::keybd_event([byte]$vk, $sc, $ext, [UIntPtr]::Zero)
}
function KeyUp($vk) {
    $sc = [byte][WtIn]::MapVirtualKey([uint32]$vk, 0)
    $ext = if ($vk -in 0x25, 0x26, 0x27, 0x28, 0xA3, 0xA5) { 1 } else { 0 }
    [WtIn]::keybd_event([byte]$vk, $sc, (2 -bor $ext), [UIntPtr]::Zero)
}

# wait for the game (wt_run.ps1 starts this first)
$game = $null
while (-not $game -and $sw.Elapsed.TotalMinutes -lt 15) {
    $game = Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if (-not $game) { Start-Sleep -Milliseconds 500 }
}
if (-not $game) { Log "no game in 15 minutes"; exit 1 }
Log "game pid $($game.Id)"

function Front {
    $fg = [WtIn]::GetForegroundWindow(); $fp = [uint32]0; [void][WtIn]::GetWindowThreadProcessId($fg, [ref]$fp)
    return $fp -eq [uint32]$game.Id
}
function EnsureFront {
    if (Front) { return $true }
    Log "not in front: bringing the game forward"
    & "$PSScriptRoot\pzfront.ps1" -ProcId $game.Id | Out-Null
    return (Front)
}
# game pixels to screen pixels (the window's client corner: 0,0 when fullscreen)
function Scr([int]$x, [int]$y) {
    $o = [WtIn]::Origin($game.MainWindowHandle)
    return @(($x + $o[0]), ($y + $o[1]))
}
function Glide([int]$x, [int]$y, [int]$ms) {
    $c = [WtIn]::Cursor(); $x0 = $c[0]; $y0 = $c[1]
    $steps = [math]::Max(1, [int]($ms / 10))
    $t = [Diagnostics.Stopwatch]::StartNew()
    for ($i = 1; $i -le $steps; $i++) {
        $f = $i / $steps
        [void][WtIn]::SetCursorPos([int]($x0 + ($x - $x0) * $f), [int]($y0 + ($y - $y0) * $f))
        $wait = [int]($i * $ms / $steps - $t.ElapsedMilliseconds)
        if ($wait -gt 0) { Start-Sleep -Milliseconds $wait }
    }
    [void][WtIn]::SetCursorPos($x, $y)
}
function Down($b) { [WtIn]::mouse_event($(if ($b -eq "r") { 0x8 } else { 0x2 }), 0, 0, 0, [UIntPtr]::Zero) }
function Up($b) { [WtIn]::mouse_event($(if ($b -eq "r") { 0x10 } else { 0x4 }), 0, 0, 0, [UIntPtr]::Zero) }
function Answer([string]$s) {
    for ($i = 0; $i -lt 20; $i++) {
        try { [IO.File]::WriteAllText($ack, "$s`n"); return } catch { Start-Sleep -Milliseconds 10 }
    }
    Log "could not write the answer $s"
}
function ReadReq {
    try {
        $fs = [IO.File]::Open($req, 'Open', 'Read', 'ReadWrite')
        try { $r = New-Object IO.StreamReader($fs); return $r.ReadLine() } finally { $fs.Close() }
    } catch { return $null }
}

$last = 0; $lastFind = 0
while ($sw.Elapsed.TotalMinutes -lt $Minutes) {
    if ($game.HasExited) { Log "the game closed"; break }
    $line = ReadReq
    if (-not $line) { if ($sw.ElapsedMilliseconds - $lastFind -gt 1000) { FindReq; $lastFind = $sw.ElapsedMilliseconds }; Start-Sleep -Milliseconds 15; continue }
    if ($line -notmatch '^(\d+)\|(.*)$') { Start-Sleep -Milliseconds 15; continue }
    $seq = [int]$Matches[1]; $op = $Matches[2].Trim()
    if ($seq -le $last) { Start-Sleep -Milliseconds 15; continue }
    $last = $seq
    $a = $op -split '\s+'
    Log "#$seq $op"
    if ($a[0] -eq "end") { Answer "$seq|ok"; Log "end"; break }
    if ($a[0] -eq "hello") { Answer "$seq|ok driver pid $PID"; continue }
    if (-not (EnsureFront)) { Answer "$seq|ERR|the game is not the front window"; continue }
    try {
        switch ($a[0]) {
            "move" { $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 250 }
            "click" { $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 220; Start-Sleep -Milliseconds 150; Down "l"; Start-Sleep -Milliseconds 70; Up "l" }
            "wander" {
                # (the game's own page counts towards its roll-up only while the pointer moves outside it: the pointer
                # circles 60 px round the spot, as a player looking round the world does)
                $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 250
                Start-Sleep -Milliseconds 100   # (a frame or more on the spot: the test times from the arrival)
                $t = [Diagnostics.Stopwatch]::StartNew()
                while ($t.ElapsedMilliseconds -lt [int]$a[3]) {
                    $ang = $t.ElapsedMilliseconds / 1500.0 * 2 * [math]::PI
                    [void][WtIn]::SetCursorPos([int]($p[0] + 60 * [math]::Sin($ang)), [int]($p[1] - 60 + 60 * [math]::Cos($ang)))
                    Start-Sleep -Milliseconds 10
                }
            }
            "path" { $p = Scr $a[1] $a[2]; $q = Scr $a[3] $a[4]; Glide $p[0] $p[1] 200; Start-Sleep -Milliseconds 30; Glide $q[0] $q[1] ([int]$a[5]) }
            "grab" {
                # (a drag pressed as the pointer arrives: a rest on a rolled bar would bring the window back first)
                $p = Scr $a[1] $a[2]; $q = Scr $a[3] $a[4]
                Glide $p[0] $p[1] 120; Down "l"; Start-Sleep -Milliseconds 60
                Glide $q[0] $q[1] ([int]$a[5]); Start-Sleep -Milliseconds 60
                Up "l"
            }
            "tap" { $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 120; Down "l"; Start-Sleep -Milliseconds 70; Up "l" }
            "dclick" {
                $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 220; Start-Sleep -Milliseconds 150
                Down "l"; Start-Sleep -Milliseconds 50; Up "l"; Start-Sleep -Milliseconds 120; Down "l"; Start-Sleep -Milliseconds 50; Up "l"
            }
            "rclick" { $p = Scr $a[1] $a[2]; Glide $p[0] $p[1] 220; Start-Sleep -Milliseconds 150; Down "r"; Start-Sleep -Milliseconds 70; Up "r" }
            "drag" {
                $p = Scr $a[1] $a[2]; $q = Scr $a[3] $a[4]
                Glide $p[0] $p[1] 220; Start-Sleep -Milliseconds 200
                Down "l"; Start-Sleep -Milliseconds 120
                Glide $q[0] $q[1] ([int]$a[5]); Start-Sleep -Milliseconds 200
                Up "l"
            }
            "key" {
                $vk = VkOf $a[1]; if ($null -eq $vk) { throw "no key code for $($a[1])" }
                KeyDown $vk; Start-Sleep -Milliseconds ([int]$a[2]); KeyUp $vk
            }
            "keys" {
                $ks = @($a[1] -split '\+' | ForEach-Object { $v = VkOf $_; if ($null -eq $v) { throw "no key code for $_" }; $v })
                foreach ($k in $ks) { KeyDown $k; Start-Sleep -Milliseconds 40 }
                Start-Sleep -Milliseconds ([int]$a[2])
                [array]::Reverse($ks); foreach ($k in $ks) { KeyUp $k; Start-Sleep -Milliseconds 20 }
            }
            default { throw "unknown op $($a[0])" }
        }
        Answer "$seq|ok"
    } catch {
        Log "ERR $($_.Exception.Message)"
        Answer "$seq|ERR|$($_.Exception.Message)"
    }
}
Log "stopped"
