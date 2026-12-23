# ZeDUI/tools/qa/zedqa_lib.ps1  (Dec 22 2026, QA's bug hunt, p2): what every script here that starts the game needs, in one
# place: the shared lock with its owner's name in it, the player's own files kept on disk before they are changed, a
# console.txt that is this start's and not the last one's, a program known by more than its number. runner_test/ tries all
# of it, and the runners, on a stand-in for the game.
# Dot-source it. The lock and the keeping need $LuaDir (the Lua folder of the game folder in use) and $LockFile set first:
#     . (Join-Path $PSScriptRoot "zedqa_lib.ps1")

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Text([string]$Path, [string]$Text) {
    # (a report is pushed to the public repo: the user folder goes out as %USERPROFILE%, in either slash form)
    if ($Path -like "*.md" -and $env:USERPROFILE) {
        $home1 = $env:USERPROFILE; $home2 = $home1.Replace("\", "/")
        $Text = [regex]::Replace($Text, [regex]::Escape($home1), "%USERPROFILE%", "IgnoreCase")
        $Text = [regex]::Replace($Text, [regex]::Escape($home2), "%USERPROFILE%", "IgnoreCase")
        $Text = [regex]::Replace($Text, "C--Users-" + [regex]::Escape((Split-Path $home1 -Leaf)), "C--Users-you", "IgnoreCase")
    }
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8NoBom)
}

function Read-Text([string]$Path) {
    try { return [string](Get-Content -LiteralPath $Path -Raw -ErrorAction Stop) } catch { return $null }
}

# (the runner keeps these for its report; any other script only prints them)
function Add-Note([string]$Text) {
    if ($null -ne $script:RunNotes) { $script:RunNotes.Add($Text) }
    Write-Host "  $Text"
}

# ---- is a game running? tasklist, as the lock rule says; Get-Process as a second opinion
function Test-GameRunning {
    $out = ""
    try { $out = (& tasklist.exe /FI "IMAGENAME eq ProjectZomboid64.exe" /NH 2>$null) -join "`n" } catch { }
    if ($out -match 'ProjectZomboid64\.exe') { return $true }
    return [bool](Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue)
}
# the cheap check inside the wait loops
function Test-GameAlive { return [bool](Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue) }

# ---- the lock (p2-B7: a killed run left it busy for good, and two runs could take it at once). It says who holds it:
# "busy pid=<id> start=<ticks> <script>". A lock whose process is gone, or whose number now belongs to another program,
# reads as free. A plain "busy" (a session or an older script holds the game) stays busy.
function Test-LockText([string]$Text) {
    $s = $Text.Trim().ToLowerInvariant()
    $m = [regex]::Match($s, '^busy pid=(\d+) start=(\d+)')
    if ($m.Success) {
        $p = Get-Process -Id ([int]$m.Groups[1].Value) -ErrorAction SilentlyContinue
        $at = ""
        if ($p) { try { $at = "$($p.StartTime.Ticks)" } catch { $at = $m.Groups[2].Value } }   # (one that can't be asked: taken as the owner)
        if ($at -ne $m.Groups[2].Value) { return "free" }
    }
    return $s
}
# (what stands in it; "" without a file. Held by this process: "free", see Enter-Lock)
function Get-LockState {
    $t = Read-Text $LockFile
    if ($null -eq $t) { return "" }
    $s = Test-LockText $t
    if ($s -match "^busy pid=$PID ") { return "free" }
    return $s
}
function Set-Lock([string]$State) {
    try { Write-Text $LockFile $State } catch { Write-Warning "could not write $LockFile ($State): $($_.Exception.Message)" }
}
# Read and written while the file is held for writing, so only one run gets it. "" when it is this script's, else what stands
# in it. One that this very process holds already (zedqa_mods_run.ps1 calls the runner) is its caller's: used, not taken, and
# left to the caller to free.
function Enter-Lock([string]$By) {
    if (-not (Test-Path -LiteralPath $LuaDir)) { New-Item -ItemType Directory -Force $LuaDir | Out-Null }
    try { $fs = [IO.File]::Open($LockFile, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::Read) }
    catch { return "busy (another run is taking it)" }
    try {
        $buf = New-Object byte[] ([int]$fs.Length)
        [void]$fs.Read($buf, 0, $buf.Length)
        $s = Test-LockText ([Text.Encoding]::UTF8.GetString($buf))
        if ($s -match "^busy pid=$PID ") { return "" }
        if ($s -match '^busy') { return $s }
        $b = $Utf8NoBom.GetBytes("busy pid=$PID start=$((Get-Process -Id $PID).StartTime.Ticks) $By")
        $fs.SetLength(0); $fs.Position = 0; $fs.Write($b, 0, $b.Length)
        return ""
    }
    finally { $fs.Dispose() }
}
function Test-LockMine([string]$By) { return (([string](Read-Text $LockFile)).Trim() -match ("^busy pid=$PID start=\d+ " + [regex]::Escape($By) + '$')) }
function Exit-Lock([string]$By) {
    if (Test-LockMine $By) { Set-Lock "free"; return }
    $t = [string](Read-Text $LockFile)
    if ($t -notmatch "^busy pid=$PID ") { Write-Warning "$LockFile is no longer this run's (it reads '$t'): left as it is" }
}

# ---- what a run changes of the player's own, kept on disk first (p2-B8: the originals were in the scripts' memory only,
# so a killed run left them changed and the next one took the changed ones for the player's). Zomboid\Lua holds
# zedqa_keep_<name>: the file's bytes, or .none for one that was not there; .at says where it belongs.
function Get-KeepPath([string]$Path) { return (Join-Path $LuaDir ("zedqa_keep_" + (Split-Path $Path -Leaf))) }
function Save-Kept([string]$Path) {
    $k = Get-KeepPath $Path
    if ((Test-Path -LiteralPath $k) -or (Test-Path -LiteralPath "$k.none")) { return }   # (still there from an earlier run: that is the original)
    [IO.File]::WriteAllText("$k.at", $Path)
    if (Test-Path -LiteralPath $Path) { [IO.File]::WriteAllBytes($k, [IO.File]::ReadAllBytes($Path)) } else { [IO.File]::WriteAllText("$k.none", "") }
}
function Restore-Kept([string]$Path, [string]$When = "the run had changed it") {
    $k = Get-KeepPath $Path; $name = Split-Path $Path -Leaf
    if (Test-Path -LiteralPath $k) {
        $was = [IO.File]::ReadAllBytes($k); $now = $null
        if (Test-Path -LiteralPath $Path) { $now = [IO.File]::ReadAllBytes($Path) }
        $same = ($null -ne $now) -and ($now.Length -eq $was.Length) -and ([Convert]::ToBase64String($now) -eq [Convert]::ToBase64String($was))
        if (-not $same) { [IO.File]::WriteAllBytes($Path, $was); Add-Note "$name put back byte for byte ($When)" }
        Remove-Item -LiteralPath $k -Force
    }
    elseif (Test-Path -LiteralPath "$k.none") {
        if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Force; Add-Note "$name removed (there was none before the run)" }
        Remove-Item -LiteralPath "$k.none" -Force
    }
    if (Test-Path -LiteralPath "$k.at") { Remove-Item -LiteralPath "$k.at" -Force }
}
# A whole folder the same way (the test save, mod_storage): zedqa_keep_<name>.folder says where it belongs and where its copy
# is. Files that were not there go, files whose size or time is another come back.
function Save-KeptFolder([string]$Path) {
    $k = "$(Get-KeepPath $Path).folder"
    if (Test-Path -LiteralPath $k) { return }
    $copy = Join-Path ([IO.Path]::GetTempPath()) ("zedqa_keep_{0}_{1}_{2}" -f (Split-Path $Path -Leaf), (Get-Date -Format "yyyyMMdd_HHmmss"), $PID)
    New-Item -ItemType Directory -Force $copy | Out-Null
    if (Test-Path -LiteralPath $Path) { Get-ChildItem -LiteralPath $Path -Force | Copy-Item -Destination $copy -Recurse -Force }
    [IO.File]::WriteAllText($k, "$Path`n$copy")
}
function Restore-KeptFolder([string]$Path) {
    $k = "$(Get-KeepPath $Path).folder"; $name = Split-Path $Path -Leaf
    if (-not (Test-Path -LiteralPath $k)) { return }
    $copy = (([string](Read-Text $k)) -split "`n")[-1].Trim()
    if (-not $copy -or -not (Test-Path -LiteralPath $copy)) { Remove-Item -LiteralPath $k -Force; throw "its copy is gone ($copy)" }
    $gone = 0; $back = 0
    foreach ($f in @(Get-ChildItem -LiteralPath $Path -Recurse -File -Force -ErrorAction SilentlyContinue)) {
        if (-not (Test-Path -LiteralPath (Join-Path $copy $f.FullName.Substring($Path.Length + 1)))) { Remove-Item -LiteralPath $f.FullName -Force; $gone++ }
    }
    foreach ($f in @(Get-ChildItem -LiteralPath $copy -Recurse -File -Force)) {
        $to = Join-Path $Path $f.FullName.Substring($copy.Length + 1); $now = Get-Item -LiteralPath $to -Force -ErrorAction SilentlyContinue
        if ($now -and $now.Length -eq $f.Length -and $now.LastWriteTimeUtc -eq $f.LastWriteTimeUtc) { continue }
        New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        Copy-Item -LiteralPath $f.FullName -Destination $to -Force; $back++
    }
    Remove-Item -LiteralPath $k -Force
    Remove-Item -LiteralPath $copy -Recurse -Force
    if ($gone -or $back) { Add-Note "$name put back as found ($gone written by the run removed, $back restored)" }
}
# At the start of a run, with the lock held and no game up: whatever a run before this one left behind, whichever script it
# was. The player may have played since, so what stands there now goes to Zomboid\zed_backups first (not the test save).
function Restore-Left {
    $left = @(Get-ChildItem -LiteralPath $LuaDir -Filter "zedqa_keep_*" -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in ".at", ".folder" })
    if ($left.Count -eq 0) { return }
    Add-Note "a run before this one was cut short ($(@($left).Count) things to put back)"
    $aside = Join-Path (Split-Path $LuaDir) "zed_backups\before_put_back_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    foreach ($a in $left) {
        $to = (([string](Read-Text $a.FullName)) -split "`n")[0].Trim()
        if ($to -and (Test-Path -LiteralPath $to) -and $to -notmatch '[\\/]Saves[\\/]') { New-Item -ItemType Directory -Force $aside | Out-Null; Copy-Item -LiteralPath $to -Destination $aside -Recurse -Force }
    }
    foreach ($a in $left | Where-Object { $_.Extension -eq ".at" }) {
        $to = ([string](Read-Text $a.FullName)).Trim()
        if ($to) { Invoke-PutBack (Split-Path $to -Leaf) { Restore-Kept $to "a run before this one was cut short" } }
    }
    foreach ($a in $left | Where-Object { $_.Extension -eq ".folder" }) {
        $to = (([string](Read-Text $a.FullName)) -split "`n")[0].Trim()
        if ($to) { Invoke-PutBack (Split-Path $to -Leaf) { Restore-KeptFolder $to } }
    }
}
# The first start of two on a throwaway game folder (stage_branch_run.ps1 -Then, ZEDQA_LEAVE=1): the second one is to find every
# file as this one left it, so what was kept is let go of. Never in the player's own Zomboid folder.
function Remove-Kept {
    foreach ($a in @(Get-ChildItem -LiteralPath $LuaDir -Filter "zedqa_keep_*.folder" -File -ErrorAction SilentlyContinue)) {
        $copy = (([string](Read-Text $a.FullName)) -split "`n")[-1].Trim()
        if ($copy -and (Split-Path $copy -Leaf) -like "zedqa_keep_*" -and (Test-Path -LiteralPath $copy)) { Remove-Item -LiteralPath $copy -Recurse -Force }
    }
    Get-ChildItem -LiteralPath $LuaDir -Filter "zedqa_keep_*" -File -ErrorAction SilentlyContinue | Remove-Item -Force
}
# one put-back that fails must not take the others with it
function Invoke-PutBack([string]$What, [scriptblock]$Do) {
    try { & $Do } catch { Add-Note "NOT put back: $What ($($_.Exception.Message))" }
}

# ---- mod_storage: on 42.23 a mod's own reads and writes go to Zomboid\mod_storage\<mod id>\ first, reads falling back to
# Zomboid\Lua. ZeD's and the stand-in's (ZeDQAShim, the runs without ZeD) are kept as found and put back after a run.
$ModStores = @(if ($LuaDir) { "zed_ui", "zedqashim" | ForEach-Object { Join-Path (Split-Path $LuaDir) "mod_storage\$_" } })
# the bridge's own files there: an old "0" hides the "1" a runner writes to Zomboid\Lua
function Clear-ModStoreFlags {
    foreach ($ms in $ModStores) {
        foreach ($n in "zedqa.autoload", "zedqa.go", "zedqa.counter", "zedqa.lua", "zedqa.lock") {
            $q = Join-Path $ms $n
            if (Test-Path -LiteralPath $q) { Remove-Item -LiteralPath $q -Force }
        }
    }
}
# (Dec 4 2026, QA: a ModOptions.ini or keysB42.ini in mod_storage\zed_ui is never ZeD's (those are the game's files, in
# Zomboid\Lua); it is a copy a test's put-back left, and on 42.23 it shadows the game's file for every read from ZeD's code,
# ZeD's settings load and QA's checks alike. So one found before a run is moved aside into Zomboid\zed_backups.)
function Move-StaleCopies {
    foreach ($n in "ModOptions", "keysB42") {
        $q = Join-Path $ModStores[0] "$n.ini"
        if (-not (Test-Path -LiteralPath $q)) { continue }
        $dir = Join-Path (Split-Path $LuaDir) "zed_backups"
        New-Item -ItemType Directory -Force $dir | Out-Null
        $to = Join-Path $dir ("mod_storage_zed_ui_${n}_" + (Get-Item -LiteralPath $q).LastWriteTime.ToString("yyyyMMdd_HHmmss") + ".ini")
        Move-Item -LiteralPath $q -Destination $to -Force
        Add-Note "a stale $n.ini in mod_storage\zed_ui (a test's; it shadows the game's own) moved aside to zed_backups\$(Split-Path $to -Leaf)"
    }
}
function Save-ModStore { Clear-ModStoreFlags; Move-StaleCopies; foreach ($ms in $ModStores) { Save-KeptFolder $ms } }
function Restore-ModStore { foreach ($ms in $ModStores) { Invoke-PutBack "mod_storage\$(Split-Path $ms -Leaf)" { Restore-KeptFolder $ms } } }

# ---- the console.txt of this start (p2-S6: the last session's stands there for some seconds after the start, before the
# game moves it to Logs, and it says "loaded" and "armed" too). Take the mark before the start, then read through it: ""
# until the text is not the old one, or was written since.
function Get-ConsoleMark([string]$Path) {
    return @{ Path = $Path; Old = ([string](Read-Text $Path)) -replace "`0", ""; At = (Get-Date).AddSeconds(-2) }
}
function Read-FreshConsole($Mark) {
    $c = Read-Text $Mark.Path
    if (-not $c) { return "" }
    $t = $c -replace "`0", ""
    if ($Mark.Old.Length -eq 0 -or $t.Length -lt $Mark.Old.Length -or -not $t.StartsWith($Mark.Old, [StringComparison]::Ordinal)) { return $t }
    try { if ((Get-Item -LiteralPath $Mark.Path -ErrorAction Stop).LastWriteTime -ge $Mark.At) { return $t } } catch { }
    return ""
}

# ---- a program a script here started and stops later (p2-B6: a number alone goes to another program once the first has
# closed, and a stop then closed that one). <file> holds the number, <file>.start the moment it started.
function Save-Owned([string]$File, $Process) {
    [IO.File]::WriteAllText($File, "$($Process.Id)")
    [IO.File]::WriteAllText("$File.start", "$($Process.StartTime.Ticks)")
}
function Get-Owned([string]$File, [string]$Name) {
    $id = ([string](Read-Text $File)).Trim()
    if ($id -notmatch '^\d+$') { return $null }
    $p = Get-Process -Id ([int]$id) -ErrorAction SilentlyContinue
    if (-not $p -or $p.ProcessName -notlike $Name) { return $null }
    $at = ""; try { $at = "$($p.StartTime.Ticks)" } catch { }
    if ($at -ne ([string](Read-Text "$File.start")).Trim()) { return $null }
    return $p
}
function Remove-Owned([string]$File) { Remove-Item -LiteralPath $File, "$File.start" -Force -ErrorAction SilentlyContinue }

# ---- "click to start" on one game's window when more than one is up (the test server's players): brought to the front, then
# a click at its middle, but only when what lies under that point is that game (else it would land on somebody's own window)
function Invoke-WindowClick($Process) {
    if (-not $Process -or $Process.MainWindowHandle -eq [IntPtr]::Zero) { return "no click (no game window)" }
    if (-not ('ZedQaClick' -as [type])) {
        Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedQaClick {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT p);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
}
"@
    }
    [void][ZedQaClick]::SetProcessDPIAware()
    try { & (Join-Path $PSScriptRoot "pzfront.ps1") -ProcId $Process.Id | Out-Null } catch { }
    $r = New-Object ZedQaClick+RECT; [void][ZedQaClick]::GetWindowRect($Process.MainWindowHandle, [ref]$r)
    $pt = New-Object ZedQaClick+POINT; $pt.X = [int](($r.L + $r.R) / 2); $pt.Y = [int](($r.T + $r.B) / 2)
    $under = [uint32]0; [void][ZedQaClick]::GetWindowThreadProcessId([ZedQaClick]::WindowFromPoint($pt), [ref]$under)
    if ($under -ne [uint32]$Process.Id) { return "no click (process $under lies over the game)" }
    [void][ZedQaClick]::SetCursorPos($pt.X, $pt.Y); Start-Sleep -Milliseconds 400
    [void][ZedQaClick]::SetCursorPos($pt.X + 2, $pt.Y + 2); Start-Sleep -Milliseconds 300
    [ZedQaClick]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150; [ZedQaClick]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    return "$($pt.X),$($pt.Y)"
}
