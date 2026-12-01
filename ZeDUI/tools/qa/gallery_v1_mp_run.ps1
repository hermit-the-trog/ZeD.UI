#Requires -Version 7.0
<#
    ZeDUI/tools/qa/gallery_v1_mp_run.ps1  (Nov 17 2026, QA; ZeD-GUI 1.0 gallery, picture 75 "Playing on a Server", a
    retake: the old captures were half black, the map not yet loaded after a teleport). b10_ban_run.ps1's shape, with
    cinema_angel_close.ps1's other players:
      1. the local test server (mp_server.ps1 -Start, through Start-Process with its output in a file), its database,
         settings, sandbox file, the admin's ModOptions and chat window place copied aside first. Names over heads
         shown as user names without a mouse-over, players behind the character not hidden.
      2. the admin joins (zedqa_run.ps1 -Mp, 3840x2160 window, kept open) and runs gallery_v1_mp.txt: the look with no
         debug lines, the console hidden, gallery_v1_mp_stage.lua (11:00, a Muldraugh street, the map loaded around
         it), gallery_unload.lua (the load under its limit, the pointer hidden)
      3. the other players, real clients on QA's own test accounts: mp_client2.ps1 -Slot 2..n (bob, carl, dave), each
         through the new-character screens; each runs gallery_v1_mp_guest.lua in the background, the admin brings them
         over (gallery_cinema_angel_gather.lua), they take their squares and each says a line on General
      4. the admin's window to the front, gallery_v1_mp_shot.lua takes g1_75_server.png (and g1_75_chat.png when the
         two windows do not fit in one picture), gallery_reload.lua puts the load back
      5. every client this run started and the server (only if this run started it) closed by the PIDs the kit saved;
         the copies put back; the lock "free". No process this run did not start is ever stopped.
    Lines go to gallery_v1_mp_run.log as they happen (stall_watch.ps1 can watch it).
      pwsh -File ZeDUI/tools/qa/gallery_v1_mp_run.ps1 [-Guests bob,carl,dave]
#>
param([string[]]$Guests = @("bob", "carl", "dave"), [int]$FirstSlot = 2)   # (-FirstSlot, Nov 30 2026: -Guests dave -FirstSlot 4 keeps dave in his own folder; slots 2 and 3 hung after loading that night)   # (zedqa_p2..p4: the terms of service accepted there by the director, Nov 6 and Nov 12)
$env:ZEDQA_NOSTEAM = "1"
$Qa = $PSScriptRoot
$Root = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI"
$Z = "$($env:USERPROFILE)\Zomboid"
$Lua = "$Z\Lua"
$Lock = "$Lua\zedqa.lock"
$Cache = "$Z\zedqa_mp"
$Log = Join-Path $Qa "gallery_v1_mp_run.log"
$Tmp = Join-Path $Qa "gallery_v1_mp_tmp"
$Keep = "$Z\zedqa_g1mp_keep"
$Ws = "$Z\Workshop\ZeD-UI"
function L($s) { "$(Get-Date -Format 'HH:mm:ss') $s" | Add-Content $Log }
# (Nov 17 2026) a file another process still holds (the server and the game clients inherit the redirected output of the
# script that started them) is read shared, never with a plain Get-Content: that threw "being used by another process"
function ConText($p) {
    for ($try = 0; $try -lt 5; $try++) {
        try {
            $fs = [IO.File]::Open($p, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete)
            try { $sr = New-Object IO.StreamReader($fs); return ($sr.ReadToEnd() -replace "`0", "") } finally { $fs.Dispose() }
        } catch [IO.FileNotFoundException] { return "" } catch [IO.DirectoryNotFoundException] { return "" } catch { Start-Sleep -Milliseconds 400 }
    }
    return ""
}
function Slot($i) { return $i + $FirstSlot }
function GuestCon($i) { return "$Z\zedqa_p$(Slot $i)\console.txt" }
function GuestAlive($i) { $f = "$Z\zedqa_p$(Slot $i)\client.pid"; if (-not (Test-Path $f)) { return $false }; return [bool](Get-Process -Id ([int](Get-Content $f -Raw).Trim()) -ErrorAction SilentlyContinue) }
function MenuCount($i) { return ([regex]::Matches((ConText (GuestCon $i)), 'bridge armed \(main menu')).Count }
# a pwsh script as a child with its output in a file (never piped: a server started in a pipeline keeps it open);
# waits for the child itself, never for the processes it started
function Child([string]$Name, [string[]]$ScriptArgs, [int]$TimeoutSec = 900) {
    $out = "$Tmp\$Name.out"
    $p = Start-Process pwsh -ArgumentList (@("-NoProfile", "-File") + $ScriptArgs) -RedirectStandardOutput $out -RedirectStandardError "$Tmp\$Name.err" -NoNewWindow -PassThru
    if (-not $p.WaitForExit($TimeoutSec * 1000)) { L "child $Name timed out after $TimeoutSec s (PID $($p.Id))"; try { Stop-Process -Id $p.Id -Force } catch {} }
    $t = ConText $out
    foreach ($l in ($t -split "`r?`n" | Where-Object { $_.Trim() })) { L "$Name> $l" }
    return $t
}
function Main($file, $tag, $sec) { return Child "admin_$tag" @("$Qa\mp_client2.ps1", "-Main", "-Run", "$Qa\$file", "-Tag", $tag, "-TimeoutSec", "$sec") ($sec + 60) }
function Guest-Start($i) {
    $s = Slot $i; $u = $Guests[$i]
    $shim = "$Z\zedqa_p$s\mods\ZeDQAShim"; if (Test-Path $shim) { Remove-Item $shim -Recurse -Force }
    if (Test-Path "$Z\mods\ZeDQAShim") { New-Item -ItemType Directory -Force "$Z\zedqa_p$s\mods" | Out-Null; Copy-Item "$Z\mods\ZeDQAShim" $shim -Recurse }
    [void](Child "start_$u" @("$Qa\mp_client2.ps1", "-Start", "-Slot", "$s", "-User", $u) 420)
    if (GuestAlive $i) { $script:Started += $i }
    $t0 = Get-Date; $newchar = $false
    while (((Get-Date) - $t0).TotalSeconds -lt 420) {
        if (-not (GuestAlive $i)) { L "[$u] the client closed while loading"; return $false }
        $t = ConText (GuestCon $i)
        if ($t -match 'bridge armed \(in game') { L "[$u] in game"; Start-Sleep 6; return $true }
        if ((MenuCount $i) -ge 2 -and -not $newchar) {
            $newchar = $true; Start-Sleep 6
            [void](Child "newchar_$u" @("$Qa\mp_client2.ps1", "-Slot", "$s", "-Run", "$Qa\mp_p2_newchar.lua", "-Tag", "pnc", "-TimeoutSec", "240") 300)
        }
        if ($t -match 'game loading took') { [void](Child "click_$u" @("$Qa\mp_client2.ps1", "-Slot", "$s", "-Click") 30) }
        Start-Sleep 8
    }
    L "[$u] never reached the game"
    return $false
}

New-Item -ItemType Directory -Force $Tmp, $Keep | Out-Null
"== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') start: picture 75 on the test server, guests $($Guests -join ', ')" | Set-Content $Log
if (Test-Path "$Ws\Contents") { L "a build is staged in Workshop\ZeD-UI\Contents: not starting"; exit 3 }
if (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue) { L "the game is running: not starting"; exit 2 }
if ((Test-Path $Lock) -and ((Get-Content $Lock -Raw) -match 'busy')) { L "Lua/zedqa.lock says busy: not starting"; exit 2 }
$srvStatus = Child "server_status" @("$Qa\mp_server.ps1", "-Status") 60
if ($srvStatus -match 'running, PID') { L "a test server is already running and this run did not start it: not starting"; exit 2 }

# copies before anything changes
$ini = "$Cache\Server\zedqa.ini"; $sbx = "$Cache\Server\zedqa_SandboxVars.lua"; $MO = "$Lua\ModOptions.ini"; $ChatPlace = "$Lua\ZeD_chatwin.txt"
foreach ($pair in @(@("$Cache\db\zedqa.db", "zedqa.db"), @($ini, "zedqa.ini"), @($sbx, "zedqa_SandboxVars.lua"), @($MO, "ModOptions.ini"), @($ChatPlace, "ZeD_chatwin.txt"))) {
    $k = Join-Path $Keep $pair[1]
    if (Test-Path $k) { Remove-Item $k -Force }
    if (Test-Path $pair[0]) { Copy-Item $pair[0] $k -Force }
}
L "copies of the server's db, ini and sandbox file, ModOptions and the chat window's place kept in $Keep"

# (the director, Nov 17: no "zedqa" in the picture) the admin plays as a QA test name. mp_server.ps1's own admin stays
# "zedqa" (it starts the server); this run makes the account $AdminName over RCON (adduser, setaccesslevel admin: a
# -debug client may only join as an admin) and points the join file Lua/zedqa_mp.txt at it for the admin's join only.
# The server's db copy put back after takes the account away again; the join file is put back as soon as the admin is in.
$AdminName = $(if ($env:ZEDQA_MP_ADMIN) { $env:ZEDQA_MP_ADMIN } else { "" })   # (Nov 30 2026: none by default; was "angel")
$AdminPw = -join ((48..57) + (97..122) | Get-Random -Count 16 | ForEach-Object { [char]$_ })
$RconPw = -join ((48..57) + (97..122) | Get-Random -Count 24 | ForEach-Object { [char]$_ })
$JoinFile = "$Lua\zedqa_mp.txt"
if (Test-Path $JoinFile) { Copy-Item $JoinFile "$Keep\zedqa_mp.txt" -Force } else { L "no Lua/zedqa_mp.txt: mp_server.ps1 makes it on its first start" }
function Put-JoinBack { if (Test-Path "$Keep\zedqa_mp.txt") { Copy-Item "$Keep\zedqa_mp.txt" $JoinFile -Force } }
# one RCON command (the Source RCON packets the game's server speaks: auth type 3, a command type 2); the reply's text
function Rcon([string]$Cmd) {
    $tc = New-Object System.Net.Sockets.TcpClient
    try {
        $tc.Connect("127.0.0.1", 27015); $s = $tc.GetStream(); $s.ReadTimeout = 5000
        $send = {
            param($id, $type, $body)
            $b = [Text.Encoding]::ASCII.GetBytes($body)
            $ms = New-Object IO.MemoryStream
            $w = New-Object IO.BinaryWriter($ms)
            $w.Write([int](10 + $b.Length)); $w.Write([int]$id); $w.Write([int]$type); $w.Write($b); $w.Write([byte]0); $w.Write([byte]0); $w.Flush()
            $a = $ms.ToArray(); $s.Write($a, 0, $a.Length)
        }
        $read = {
            $r = New-Object IO.BinaryReader($s)
            $len = $r.ReadInt32(); $id = $r.ReadInt32(); $type = $r.ReadInt32()
            $body = [Text.Encoding]::ASCII.GetString($r.ReadBytes($len - 8)).TrimEnd([char]0)
            return @($id, $type, $body)
        }
        # (Nov 17 2026, the first try read nothing back: the login is answered by an EMPTY response (type 0) and then
        # the auth response (type 2); that second packet was read as the command's answer. As zed_rcon_helper.py:
        # packets are read until the auth response, then until a type-0 answer with the command's own id)
        & $send 1 3 $RconPw
        $ok = $false
        for ($k = 0; $k -lt 4; $k++) {
            $a = & $read
            if ($a[1] -eq 2) { if ($a[0] -eq -1) { return "RCON auth refused" }; $ok = $true; break }
        }
        if (-not $ok) { return "RCON: no answer to the login" }
        & $send 2 2 $Cmd
        for ($k = 0; $k -lt 8; $k++) {
            $a = & $read
            if ($a[0] -eq 2 -and $a[1] -eq 0) { return $a[2] }
        }
        return "RCON: no answer to the command"
    } catch { return "RCON error: $($_.Exception.Message)" } finally { $tc.Close() }
}

$serverOurs = $false; $adminPid = 0; $script:Started = @(); $joined = @()
try {
    # (outside the repo: mp_server.ps1 prints the throwaway RCON password, and the server keeps this file open while it
    # runs, so it is never written to here; deleted once the server is stopped)
    $srvOut = Join-Path $env:TEMP "zedqa_g1mp_server_start.out"
    # (no test server ran before this run, checked above: whatever mp_server.ps1 starts now is this run's, and every
    # way out of here stops it by the PID mp_server.ps1 saved, before the files go back)
    $serverOurs = $true
    # (Nov 30 2026, the 1.0 gallery, Build's OK: the test server's own db copy is a QA file) zedqa's old character (a
    # woman, Bette Shah) taken out of players.db before the server starts (it holds the file open), kept aside and put back after; the admin's join goes through character
    # creation as Jon Zomboid, a man (mp_newchar_jon.lua, for the admin's join only)
    $PDb = "$Cache\Saves\Multiplayer\zedqa\players.db"
    if (Test-Path $PDb) {
        Copy-Item $PDb "$Keep\players.db" -Force
        $py = "$($env:USERPROFILE)\Documents\ComfyUI\.venv\Scripts\python.exe"
        $gone = & $py -I -c "import sqlite3,sys; c=sqlite3.connect(sys.argv[1]); n=c.execute('delete from networkPlayers where username=?',('zedqa',)).rowcount; c.commit(); print(n)" $PDb
        L "zedqa's character taken out of players.db: $gone row(s); a copy kept"
        if (-not $gone) { throw "zedqa's character could not be taken out of players.db" }
    }
    $sp = Start-Process pwsh -ArgumentList "-NoProfile", "-File", "$Qa\mp_server.ps1", "-Start", "-Mods", "ZeD_UI;ZeDQAShim", "-Set", "DoLuaChecksum=false;DisplayUserName=false;ShowFirstAndLastName=true;MouseOverToSeeDisplayName=false;HidePlayersBehindYou=false;RCONPort=27015;RCONPassword=$RconPw" -RedirectStandardOutput $srvOut -NoNewWindow -PassThru; $sp.WaitForExit()
    $st = ConText $srvOut
    L "server start exit $($sp.ExitCode): $(($st -split "`r?`n" | Where-Object { $_.Trim() -and $_ -notmatch 'RCONPassword' } | Select-Object -Last 2) -join ' | ')"
    if ($st -notmatch 'ready') { throw "the server did not get ready" }

    # the admin's account under a QA test name
    # (Nov 30 2026, Build for the 1.0 gallery: no new account; names over heads are the characters' names, the admin's
    # character named Jon Zomboid by gallery_v1_mp_stage.lua) the admin joins as the server's own account; ZEDQA_MP_ADMIN=
    # "angel" brings back the old way
    if ($AdminName) {
    Start-Sleep 3
    L "rcon adduser $AdminName> $(Rcon "adduser `"$AdminName`" `"$AdminPw`"")"
    $acc = Rcon "setaccesslevel `"$AdminName`" `"admin`""
    L "rcon setaccesslevel $AdminName admin> $acc"
    if ($acc -notmatch 'is now') { throw "the $AdminName account did not get the admin role" }
    Set-Content -Path $JoinFile -Value "user=$AdminName`npassword=$AdminPw" -Encoding ascii
    } else { L "the admin joins as the server's own account (no account made)" }

    $env:ZEDQA_JOINSCRIPT = "mp_newchar_jon.lua"
    # the admin in, staged, kept open
    $rp = Start-Process pwsh -ArgumentList "-NoProfile -File $Qa\zedqa_run.ps1 -Mp -Mode windowed -Width 3840 -Height 2160 -KeepOpen -Manifest $Qa\gallery_v1_mp.txt -Report $Root\ZeDUI\qa\regression\$(Get-Date -Format yyyy-MM-dd_HHmm)_g1mp_admin.md" -RedirectStandardOutput "$Tmp\admin_run.out" -RedirectStandardError "$Tmp\admin_run.err" -NoNewWindow -PassThru
    if (-not $rp.WaitForExit(1200 * 1000)) { L "the admin's runner did not finish in 20 minutes" }
    Remove-Item Env:ZEDQA_JOINSCRIPT -ErrorAction SilentlyContinue
    L "admin run exit $($rp.ExitCode): $(((ConText "$Tmp\admin_run.out") -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -Last 2) -join ' | ')"
    Put-JoinBack; L "the join file put back (zedqa's)"
    $adminPid = (Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1).Id   # (the only copy so far: the guests start after, and none ran before this run)
    if (-not $adminPid) { throw "the admin client is not running" }
    L "admin PID $adminPid"
    $env:ZEDQA_FRONT_PID = "$adminPid"   # (pzfront.ps1 brings THIS window forward, never a guest's: a guest in front iconified the admin and its picture came out black, Nov 12)
    $con = ConText "$Z\console.txt"
    if ($con -notmatch 'ZEDQA g1mst PASS map loaded') { L "the stage did not report the map loaded: $((([regex]::Matches($con, 'ZEDQA g1mst [^\r\n]*') | Select-Object -Last 3) | ForEach-Object { $_.Value }) -join ' / ')" }
    Set-Content $Lock "busy" -NoNewline

    # the other players
    for ($i = 0; $i -lt $Guests.Count; $i++) { try { if (Guest-Start $i) { $joined += $Guests[$i] } } catch { L "[$($Guests[$i])] $($_.Exception.Message)" } }
    L "joined: $($joined -join ', ')"
    if ($joined.Count -eq 0) { throw "no other player reached the game" }
    Set-Content "$Lua\zedqa_cang_guests.txt" ($joined -join "`n") -NoNewline   # (read by gallery_cinema_angel_gather.lua and gallery_v1_mp_shot.lua)
    $jobs = @()
    for ($i = 0; $i -lt $Guests.Count; $i++) {
        if ($joined -notcontains $Guests[$i]) { continue }
        $jobs += Start-Job -ScriptBlock { param($q, $slot) $env:ZEDQA_NOSTEAM = "1"; & "$q\mp_client2.ps1" -Slot $slot -Run "$q\gallery_v1_mp_guest.lua" -Tag g1mpg -TimeoutSec 300 } -ArgumentList $Qa, (Slot $i)
    }
    Start-Sleep 10
    [void](Main "gallery_cinema_angel_gather.lua" "cangg" 60)
    foreach ($j in $jobs) { Receive-Job -Job $j -Wait -AutoRemoveJob | ForEach-Object { L "guest> $_" } }

    # the picture
    L "front: $((& "$Qa\pzfront.ps1" -ProcId $adminPid) -join ' ')"
    [void](Main "gallery_v1_mp_shot.lua" "g1mps" 600)
    # (Nov 30 2026, Build: mps_09, the Admin tab with a player picked, in the same run; the whole surfaces set, numbered in order)
    [void](Main "mp_surfaces_shots.lua" "mss" 300)
    L "g1_75_server.png: $(Test-Path "$Z\Screenshots\g1_75_server.png") | g1_75_chat.png: $(Test-Path "$Z\Screenshots\g1_75_chat.png")"
    [void](Main "gallery_reload.lua" "rel" 60)
}
catch { L "STOPPED: $($_.Exception.Message)" }
finally {
    $env:ZEDQA_FRONT_PID = $null
    Put-JoinBack
    # the other players this run started (mp_client2 quits each through its bridge, then by the PID it saved)
    # (each step in its own try: a failure here must never skip the server's stop below)
    foreach ($i in $script:Started) { try { [void](Child "stop_$($Guests[$i])" @("$Qa\mp_client2.ps1", "-Stop", "-Slot", "$(Slot $i)") 120) } catch { L "stop $($Guests[$i]): $($_.Exception.Message)" } }
    # the admin: quit through the bridge; only the copy this run started, by its PID, if it will not go
    if ($adminPid -and (Get-Process -Id $adminPid -ErrorAction SilentlyContinue)) { try {
        Set-Content "$Lua\zedqa.lua" "if MainScreen and MainScreen.instance and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() else getCore():quitToDesktop() end" -NoNewline
        $c = "$Lua\zedqa.counter"; [long]$n = 9999
        if (Test-Path $c) { $n = [long](Get-Content $c -Raw).Trim() }
        $n++; Set-Content $c "$n" -NoNewline; Set-Content "$Lua\zedqa.go" "$n" -NoNewline
        for ($k = 0; $k -lt 40 -and (Get-Process -Id $adminPid -ErrorAction SilentlyContinue); $k++) { Start-Sleep 2 }
        $ap = Get-Process -Id $adminPid -ErrorAction SilentlyContinue
        if ($ap -and $ap.ProcessName -eq "ProjectZomboid64") { L "the admin did not quit; stopping PID $adminPid (started by this run)"; Stop-Process -Id $adminPid -Force }
        [void](Child "restorewin" @("$Qa\pzrestorewin.ps1") 60)
    } catch { L "admin quit: $($_.Exception.Message)" } }
    # the server, only when this run started it, by the PID mp_server.ps1 saved
    if ($serverOurs) { try {
        $stopOut = "$Tmp\server_stop.out"
        Start-Process pwsh -ArgumentList "-NoProfile", "-File", "$Qa\mp_server.ps1", "-Stop" -RedirectStandardOutput $stopOut -NoNewWindow -PassThru | ForEach-Object { $_.WaitForExit() }
        L "server stop: $(((ConText $stopOut) -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -Last 1) -join ' ')"
        if ((ConText $stopOut) -notmatch 'stopped|not running') { L "the server stop did not report stopped: check mp_server.ps1 -Status" }
        Remove-Item (Join-Path $env:TEMP "zedqa_g1mp_server_start.out") -ErrorAction SilentlyContinue
        Start-Sleep 3
    } catch { L "server stop: $($_.Exception.Message) (check mp_server.ps1 -Status)" } }
    if (Test-Path "$Keep\zedqa.db") { Copy-Item "$Keep\zedqa.db" "$Cache\db\zedqa.db" -Force }
    if (Test-Path "$Keep\players.db") { Copy-Item "$Keep\players.db" "$Cache\Saves\Multiplayer\zedqa\players.db" -Force }
    if (Test-Path "$Keep\zedqa.ini") { Copy-Item "$Keep\zedqa.ini" $ini -Force }
    if (Test-Path "$Keep\zedqa_SandboxVars.lua") { Copy-Item "$Keep\zedqa_SandboxVars.lua" $sbx -Force }
    if (Test-Path "$Keep\ModOptions.ini") { Copy-Item "$Keep\ModOptions.ini" $MO -Force }
    if (Test-Path "$Keep\ZeD_chatwin.txt") { Copy-Item "$Keep\ZeD_chatwin.txt" $ChatPlace -Force } elseif (Test-Path $ChatPlace) { Remove-Item $ChatPlace -Force }
    Remove-Item "$Lua\zedqa_cang_guests.txt" -ErrorAction SilentlyContinue
    Set-Content $Lock "free" -NoNewline
    L "put back: server db, ini, sandbox file, ModOptions, chat window place; lock free; game still running: $([bool](Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue))"
    "== $(Get-Date -Format 'HH:mm:ss') end" | Add-Content $Log
}
