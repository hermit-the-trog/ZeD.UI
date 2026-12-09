#Requires -Version 7.0
<#
.SYNOPSIS
    Punch 295c and 295d with the real mouse and keys (Dec 9 2026, QA). p295_hand.lua, run alone on the ZeD-QA save
    (a fresh load: no prelude), prints "D READY x y" (the bar's bag button) and "C READY x y" (the ground beside the
    character); this script answers with user32: four left clicks on the bag button 2.5 s apart, then a right-click on
    the ground and three Escapes (down, 80 ms, up) 2 s apart. The verdicts are the game script's ("ZEDQA p95").
        pwsh -File ZeDUI/tools/qa/p295_hand_run.ps1 -Size deck|4k -Wrapper <a script that runs zedqa_run.ps1 on p295_hand.txt>
    -Wrapper: the caller's own run script (it points latestSave.ini at ZeD-QA and puts it back); it gets -Size, -Man
    p295_hand, -Tag p95 and -Rep <date>_p295_hand.
    Not working yet (Dec 9 2026): a game started from this session showed no window to this script (EnumWindows found
    none for its process, at 1280x800 and 4K, started by this script or beside it), so it stops at "no game window found"
    and presses nothing.
#>
param([string]$Size = "deck", [Parameter(Mandatory)][string]$Wrapper)
$Z = "$env:USERPROFILE\Zomboid"; $qa = "$Z\mods\ZeD-UI\ZeDUI\tools\qa"
Add-Type -Namespace P95 -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, System.UIntPtr extra);
[StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
[DllImport("user32.dll")] public static extern bool ClientToScreen(System.IntPtr hWnd, ref POINT p);
[DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, System.UIntPtr extra);
[DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
public delegate bool EnumProc(System.IntPtr h, System.IntPtr l);
[DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc f, System.IntPtr l);
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(System.IntPtr h, out uint pid);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(System.IntPtr h);
[DllImport("user32.dll")] public static extern System.IntPtr GetWindow(System.IntPtr h, uint cmd);
[DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int cmd);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(System.IntPtr h);
[DllImport("user32.dll")] public static extern bool BringWindowToTop(System.IntPtr h);
[DllImport("user32.dll")] public static extern void SwitchToThisWindow(System.IntPtr h, bool alt);
[DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
[DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
public static int Seen = 0;
// every top-level window of process pid, shown or not, with its owner (for the STOP line)
public static string AllOf(uint pid) {
    var sb = new System.Text.StringBuilder();
    EnumWindows(delegate(System.IntPtr h, System.IntPtr l) {
        uint p; GetWindowThreadProcessId(h, out p);
        if (p == pid) sb.Append(h.ToString() + (IsWindowVisible(h) ? " shown" : " hidden") + " owner " + GetWindow(h, 4).ToString() + "; ");
        return true;
    }, System.IntPtr.Zero);
    return sb.ToString();
}
// the visible, unowned top-level window of process pid (0 if none), and how many windows EnumWindows walked
public static System.IntPtr WindowOf(uint pid) {
    System.IntPtr found = System.IntPtr.Zero; Seen = 0;
    EnumWindows(delegate(System.IntPtr h, System.IntPtr l) {
        Seen++; uint p; GetWindowThreadProcessId(h, out p);
        if (p == pid && IsWindowVisible(h) && GetWindow(h, 4) == System.IntPtr.Zero) { found = h; return false; }
        return true;
    }, System.IntPtr.Zero);
    return found;
}
'@
[P95.U]::SetProcessDPIAware() | Out-Null
# (Dec 9 2026, the first try: the game's window was not found, and the clicks went to bare desktop places. Nothing is
# pressed now unless the game's window is found and is the front window; otherwise the script stops.)
# (the second try: the game's process was seen with MainWindowHandle 0, so its window is looked up by EnumWindows)
function Game {
    $all = @(Get-Process ProjectZomboid64 -EA SilentlyContinue)
    if ($all.Count -ne 1 -or $all[0].StartTime -lt $began -or ($run -and $run.HasExited)) { return $null }   # (only our own run's one game)
    $p = $all[0]
    if (-not $p) { return $null }
    $h = $p.MainWindowHandle
    if ($h -eq 0) { $h = [P95.U]::WindowOf([uint32]$p.Id) }
    if ($h -eq 0) { return $null }
    return [pscustomobject]@{ Id = $p.Id; H = $h }
}
function Front {
    $g = Game
    if (-not $g) { "STOP: no game window found (processes: $((Get-Process | Where-Object Name -like '*omboid*' | ForEach-Object { "$($_.Name) $($_.Id) $($_.MainWindowHandle)" }) -join '; '); windows walked $([P95.U]::Seen); the game's windows: $((Get-Process ProjectZomboid64 -EA SilentlyContinue | ForEach-Object { [P95.U]::AllOf([uint32]$_.Id) }) -join ' | '))"; exit 3 }
    # (pzfront.ps1's steps, on the handle found here)
    $fg = [P95.U]::GetForegroundWindow(); $fp = [uint32]0; $ft = [P95.U]::GetWindowThreadProcessId($fg, [ref]$fp); $me = [P95.U]::GetCurrentThreadId()
    [void][P95.U]::AttachThreadInput($me, $ft, $true)
    [P95.U]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [P95.U]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [void][P95.U]::ShowWindow($g.H, 9); [void][P95.U]::BringWindowToTop($g.H); [void][P95.U]::SetForegroundWindow($g.H); [P95.U]::SwitchToThisWindow($g.H, $true)
    [void][P95.U]::AttachThreadInput($me, $ft, $false)
    Start-Sleep -Milliseconds 1200
    "front: game window $($g.H), the front window $([P95.U]::GetForegroundWindow())"
}
function Sure {
    $g = Game
    if (-not $g -or [P95.U]::GetForegroundWindow() -ne $g.H) { Write-Host "STOP: the game is not the front window; nothing pressed"; exit 3 }
    return $g
}
function At([int]$x, [int]$y) {
    $pz = Sure
    $pt = New-Object P95.U+POINT; $pt.X = $x; $pt.Y = $y
    [P95.U]::ClientToScreen($pz.H, [ref]$pt) | Out-Null
    [P95.U]::SetCursorPos($pt.X, $pt.Y) | Out-Null
    Start-Sleep -Milliseconds 250   # (the game reads the cursor every frame: let it see the move first)
    return "$($pt.X),$($pt.Y)"
}
function Click([int]$x, [int]$y, [string]$btn) {
    $w = At $x $y
    $down, $up = if ($btn -eq "right") { 0x8, 0x10 } else { 0x2, 0x4 }
    [P95.U]::mouse_event($down, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 120; [P95.U]::mouse_event($up, 0, 0, 0, [UIntPtr]::Zero)
    "  $(Get-Date -Format HH:mm:ss.fff) $btn click at game $x,$y (desktop $w)"
}
function Escape {
    Sure | Out-Null
    [P95.U]::keybd_event(0x1B, 0x01, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [P95.U]::keybd_event(0x1B, 0x01, 2, [UIntPtr]::Zero)
    "  $(Get-Date -Format HH:mm:ss.fff) Escape"
}
function Wait-Line([string]$pat, [int]$sec) {
    $until = (Get-Date).AddSeconds($sec)
    while ((Get-Date) -lt $until) {
        $t = ""; try { if ((Get-Item "$Z\console.txt").LastWriteTime -gt $began) { $t = ([IO.File]::ReadAllText("$Z\console.txt")) -replace "`0", "" } } catch {}
        $m = [regex]::Match($t, $pat); if ($m.Success) { return $m }
        Start-Sleep -Milliseconds 250
    }
    return $null
}
# (Dec 9 2026, the third try pressed into another session's game: this script's run had refused to start, the game
# was theirs. Now: nothing starts unless the game is shut and both locks read free; a press needs this script's own
# run still going and the one game that started after this script did.)
if (Get-Process ProjectZomboid64 -EA SilentlyContinue) { "STOP: a game is already running"; exit 1 }
foreach ($f in @("$Z\Lua\zedqa.lock", "$env:USERPROFILE\ZomboidBranch\Lua\zedqa.lock")) { $l = Get-Content $f -Raw -EA SilentlyContinue; if ($l -and $l.Trim() -ne "free") { "STOP: $f reads $($l.Trim())"; exit 1 } }
$began = Get-Date
$rep = "$(Get-Date -Format yyyy-MM-dd)_p295_hand"
# (-Wrapper none, Dec 9 2026: a game this script starts through a hidden window has no window on the desktop the
# presses reach, so the caller starts the run itself, a few seconds after this script, and this one only presses)
$run = $null
if ($Wrapper -ne "none") { $run = Start-Process pwsh -ArgumentList @("-NoProfile", "-File", $Wrapper, "-Size", $Size, "-Man", "p295_hand", "-Tag", "p95", "-Rep", $rep) -PassThru -WindowStyle Hidden; "run started (pid $($run.Id)), waiting for the game" }
else { "waiting for the caller's run to start the game" }
$until = (Get-Date).AddMinutes(4)
while (-not (Get-Process ProjectZomboid64 -EA SilentlyContinue) -and (Get-Date) -lt $until) { Start-Sleep 1 }
"game process seen at $(Get-Date -Format HH:mm:ss)"
Start-Sleep 5   # (the run's fresh console.txt)
if ($run -and $run.HasExited) { "STOP: the run ended before the game came (it refused?)"; exit 1 }
$d = Wait-Line "ZEDQA p95 D READY (\d+) (\d+)" 300
if ($d) {
    "D READY at $($d.Groups[1].Value),$($d.Groups[2].Value)"
    Front
    for ($i = 1; $i -le 4; $i++) { Click ([int]$d.Groups[1].Value) ([int]$d.Groups[2].Value) "left"; Start-Sleep -Milliseconds 2500 }
} else { "no D READY line" }
$c = Wait-Line "ZEDQA p95 C READY (\d+) (\d+)" 60
if ($c) {
    "C READY at $($c.Groups[1].Value),$($c.Groups[2].Value)"
    Front
    Click ([int]$c.Groups[1].Value) ([int]$c.Groups[2].Value) "right"
    Start-Sleep -Milliseconds 1500
    for ($i = 1; $i -le 3; $i++) { Escape; Start-Sleep -Milliseconds 2500 }
} else { "no C READY line" }
if ($run) { $run.WaitForExit() } else { while (Get-Process ProjectZomboid64 -EA SilentlyContinue) { Start-Sleep 2 } }
"run ended"
