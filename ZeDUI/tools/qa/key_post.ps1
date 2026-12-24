<#
.SYNOPSIS
    ZeDUI/tools/qa/key_post.ps1  (Dec 23 2026, QA): real keys for a test script, sent to the test game's own window.
.DESCRIPTION
    A script in the game prints "ZEDQA KEY <scan code>" (1 is Escape, 43 is \). This reads the test game's console and posts that key's
    down and up to the window of the game that runs on this test folder (-Stg, by its command line) and to no other. The keyboard itself
    is not touched and no window is brought to the front. It ends after -Minutes, or with the game once it was there.
      pwsh -File key_post.ps1 -Minutes 15
#>
param([int]$Minutes = 15, [string]$Stg = "$($env:USERPROFILE)\ZomboidBranch")
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedPost {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint type);
}
"@
function Get-Ours { Get-CimInstance Win32_Process -Filter "Name='ProjectZomboid64.exe'" | Where-Object { $_.CommandLine -like "*-cachedir=$Stg*" } | Select-Object -First 1 }
$log, $end, $at, $seen, $sent, $born = "$Stg\console.txt", (Get-Date).AddMinutes($Minutes), 0L, $false, 0, $null
while ((Get-Date) -lt $end) {
    $p = Get-Ours
    if (-not $p) { if ($seen) { break }; Start-Sleep 2; continue }
    if (-not $seen) { $seen = $true; $at = 0L; $born = $p.CreationDate }
    $w = (Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue).MainWindowHandle
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 100
        $f = Get-Item $log -ErrorAction SilentlyContinue
        if (-not $f -or $f.LastWriteTime -lt $born) { continue }
        if ($f.Length -lt $at) { $at = 0L }
        if ($f.Length -eq $at) { continue }
        $s = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite'); [void]$s.Seek($at, 'Begin')
        $b = [byte[]]::new($s.Length - $at); $n = $s.Read($b, 0, $b.Length); $s.Close()
        $text = [Text.Encoding]::UTF8.GetString($b, 0, $n)
        $cut = $text.LastIndexOf("`n"); if ($cut -lt 0) { continue }
        $at += [Text.Encoding]::UTF8.GetByteCount($text.Substring(0, $cut + 1))
        foreach ($m in [regex]::Matches($text.Substring(0, $cut), 'ZEDQA KEY (\d+)')) {
            $scan = [uint32]$m.Groups[1].Value; $vk = [ZedPost]::MapVirtualKey($scan, 1)
            $w = (Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue).MainWindowHandle
            [void][ZedPost]::PostMessage($w, 0x100, [IntPtr][int]$vk, [IntPtr][long](1 -bor ($scan -shl 16)))
            Start-Sleep -Milliseconds 90
            [void][ZedPost]::PostMessage($w, 0x101, [IntPtr][int]$vk, [IntPtr][long](0xC0000001L -bor ([long]$scan -shl 16)))
            $sent++; "$(Get-Date -Format HH:mm:ss) scan $scan, key $vk, window $w"
        }
    }
}
"sent $sent"
