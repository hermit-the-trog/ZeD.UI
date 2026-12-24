<#
.SYNOPSIS
    ZeDUI/tools/qa/key_post.ps1  (Dec 23 2026, QA): real keys and a real mouse for a test script, sent to the test game's own window.
.DESCRIPTION
    A script in the game prints a line; this reads the test game's console and posts what the line asks for to the window of the game that
    runs on this test folder (-Stg, by its command line) and to no other. The PC's own keyboard and pointer are not touched and no window
    is brought to the front. It ends after -Minutes, or with the game once it was there.
      ZEDQA KEY <scan code>               a key down and up (1 is Escape, 43 is \, 28 is Enter, 42 is the left Shift, 29 the left Ctrl)
      ZEDQA KEYDOWN <scan code>, KEYUP    one half of it: a key held while another is pressed
      ZEDQA MOUSE MOVE <x> <y>            the pointer, in the game's own pixels
      ZEDQA MOUSE DOWN <L|R|M|4|5> <x> <y>, MOUSE UP the same way
      ZEDQA MOUSE WHEEL <notches> <x> <y> up is above 0
      ZEDQA MOUSE FREE                    the real pointer has the game again
    The lines are read ten times a second and done in their order, each with a few frames of its own, so a script waits for what it wants
    to see and not for a time. From the first MOUSE line to FREE the pointer is told again and again, and the fifth button is held down:
    the game's window takes hold of the mouse at the first button that goes down, and Windows then tells it where the real pointer is.
      pwsh -File key_post.ps1 -Minutes 15
#>
param([int]$Minutes = 15, [string]$Stg = "$($env:USERPROFILE)\ZomboidBranch")
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedPost {
  [StructLayout(LayoutKind.Sequential)] public struct P { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint type);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref P p);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
[void][ZedPost]::SetProcessDPIAware()
function Get-Ours { Get-CimInstance Win32_Process -Filter "Name='ProjectZomboid64.exe'" | Where-Object { $_.CommandLine -like "*-cachedir=$Stg*" } | Select-Object -First 1 }
# (a key's word: bit 24 for the second set of keys, which the game's own codes number from 128 on)
function Send-Key([IntPtr]$w, [int]$code, [bool]$down) {
    $ext = $code -ge 128; $scan = if ($ext) { $code - 128 } else { $code }
    $vk = [ZedPost]::MapVirtualKey([uint32]$(if ($ext) { 0xE000 + $scan } else { $scan }), 3)
    $l = 1L -bor ([long]$scan -shl 16); if ($ext) { $l = $l -bor 0x1000000L }; if (-not $down) { $l = $l -bor 0xC0000000L }
    [void][ZedPost]::PostMessage($w, $(if ($down) { 0x100 } else { 0x101 }), [IntPtr][int]$vk, [IntPtr][long]$l)
}
$held, $last = 0, $null
$buttons = @{ L = @(0x201, 0x202, 1, 0); R = @(0x204, 0x205, 2, 0); M = @(0x207, 0x208, 16, 0); '4' = @(0x20B, 0x20C, 32, 1); '5' = @(0x20B, 0x20C, 64, 2) }
# (a pointer on the window's dot 500 reads 499 in the game: down by one)
function Send-Mouse([IntPtr]$w, [string]$what, [string]$b, [int]$x, [int]$y) {
    $y++
    $at = [IntPtr][long]((([long]$y -band 0xFFFF) -shl 16) -bor ([long]$x -band 0xFFFF))
    if ($what -eq 'MOVE') { [void][ZedPost]::PostMessage($w, 0x200, [IntPtr]$script:held, $at); return }
    if ($what -eq 'WHEEL') {
        $p = New-Object ZedPost+P; $p.X = $x; $p.Y = $y; [void][ZedPost]::ClientToScreen($w, [ref]$p)
        $turn = ([long]([int]$b * 120) -band 0xFFFF) -shl 16
        [void][ZedPost]::PostMessage($w, 0x20A, [IntPtr][long]($turn -bor $script:held), [IntPtr][long]((([long]$p.Y -band 0xFFFF) -shl 16) -bor ([long]$p.X -band 0xFFFF))); return
    }
    $m = $buttons[$b]; if (-not $m) { return }
    if ($what -eq 'DOWN') { $script:held = $script:held -bor $m[2] } else { $script:held = $script:held -band (-bnot $m[2]) }
    [void][ZedPost]::PostMessage($w, $(if ($what -eq 'DOWN') { $m[0] } else { $m[1] }), [IntPtr][long](([long]$m[3] -shl 16) -bor $script:held), $at)
}
"pid $PID"
$log, $end, $at, $seen, $sent, $born = "$Stg\console.txt", (Get-Date).AddMinutes($Minutes), 0L, $false, 0, $null
while ((Get-Date) -lt $end) {
    $p = Get-Ours
    if (-not $p) { if ($seen) { break }; Start-Sleep 2; continue }
    if (-not $seen) { $seen = $true; $at = 0L; $born = $p.CreationDate }
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds $(if ($last) { 40 } else { 100 })
        if ($last) { Send-Mouse $w 'MOVE' '' $last[0] $last[1] }
        $f = Get-Item $log -ErrorAction SilentlyContinue
        if (-not $f -or $f.LastWriteTime -lt $born) { continue }
        if ($f.Length -lt $at) { $at = 0L }
        if ($f.Length -eq $at) { continue }
        $s = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite'); [void]$s.Seek($at, 'Begin')
        $b = [byte[]]::new($s.Length - $at); $n = $s.Read($b, 0, $b.Length); $s.Close()
        $text = [Text.Encoding]::UTF8.GetString($b, 0, $n)
        $cut = $text.LastIndexOf("`n"); if ($cut -lt 0) { continue }
        $at += [Text.Encoding]::UTF8.GetByteCount($text.Substring(0, $cut + 1))
        foreach ($m in [regex]::Matches($text.Substring(0, $cut), 'ZEDQA (KEY|KEYDOWN|KEYUP) (\d+)|ZEDQA MOUSE (?:(MOVE) ()|(DOWN|UP) ([LRM45]) |(WHEEL) (-?\d+) )(-?\d+) (-?\d+)|ZEDQA MOUSE (FREE)')) {
            $w = (Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue).MainWindowHandle
            if ($m.Groups[1].Success) {
                $code = [int]$m.Groups[2].Value
                if ($m.Groups[1].Value -ne 'KEYUP') { Send-Key $w $code $true }
                if ($m.Groups[1].Value -eq 'KEY') { Start-Sleep -Milliseconds 90 }
                if ($m.Groups[1].Value -ne 'KEYDOWN') { Send-Key $w $code $false }
            } elseif ($m.Groups[11].Success) {
                if ($last) { Send-Mouse $w 'UP' '5' $last[0] $last[1] }; $last = $null
            } else {
                $what = "$($m.Groups[3])$($m.Groups[5])$($m.Groups[7])"; $x, $y = [int]$m.Groups[9].Value, [int]$m.Groups[10].Value
                if (-not $last) { Send-Mouse $w 'MOVE' '' $x $y; Send-Mouse $w 'DOWN' '5' $x $y; Start-Sleep -Milliseconds 60 }
                Send-Mouse $w 'MOVE' '' $x $y; $last = $x, $y
                if ($what -ne 'MOVE') { Start-Sleep -Milliseconds 50; Send-Mouse $w $what "$($m.Groups[6])$($m.Groups[8])" $x $y }
                Start-Sleep -Milliseconds 50
            }
            $sent++; "$(Get-Date -Format HH:mm:ss) $($m.Value), window $w"
        }
    }
}
"sent $sent"
