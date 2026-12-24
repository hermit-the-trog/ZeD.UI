#Requires -Version 7.0
<#
.SYNOPSIS
    ZeDUI/tools/qa/mp_run.ps1  (Dec 22 2026, QA's bug hunt): one run on the local test server with one player or two, from a list of steps.
.DESCRIPTION
    Starts the test server (mp_server.ps1), the admin's game (zedqa_run.ps1 -Mp, side A) and, when a step asks for it, a second
    player's (mp_client2.ps1, "bob", side B), all three on the ZeD of one tree (-ZedDir, a branch's worktree), does the steps
    and writes a report. In place of the batch_*.ps1 of November, each of which held its own copy of all this.
      pwsh -File mp_run.ps1 -Steps mp_steps_two.txt -Report two_players -ZedDir <worktree>
    A steps file, one step a line ("#" starts a comment, also after a step with two spaces before it; a space on each side of "|"):
      A | <script.lua> | <tag> | <seconds>     runs it on the admin's game and waits for "ZEDQA <tag> DONE"
                                               (a fifth field "setup": it checks nothing, rt_kit.lua for one)
      B | ...                                  the same on bob's
      B in                                     bob's game starts and he is in the game (any B line does this when he is not up)
      A+ | ...   B+ | ...                      starts it and goes on with the next line; its lines are taken at "wait"
      wait   A wait   B wait                   waits for everything started with a "+", or for that side's alone
      A marker | <regex> | <seconds>           waits for a line in the console of A since its last "+" script began (B marker too)
      B menu                                   waits until bob's game is back at its main menu (a kick, a ban, leaving); when it
                                               does not come back that is a fail, his game is closed and the next B step starts it anew
      B join                                   bob, at his main menu, joins again and is in the game
      B refused | <seconds>                    he tries to join and must still be out after that time (a ban)
      B leave   A rejoin                       bob leaves to his main menu; the admin leaves and joins again
      server | <name=value;...>                settings of the server this list needs (on top of -Set), wherever it stands
    Scripts are taken from this folder, from ZEDQA_EXTRA_QADIR, or by a full path.
    A script fails on a FAIL or ERR line, on no DONE and on a Java "Exception thrown" while it ran. Exit codes: 0 every script
    passed, 1 not, 2 not started.
    What it changes and puts back: the server's settings and database when the world is the lasting one ("zedqa"); -NewWorld
    makes a world of its own for this run ("zedqa_new"). The admin's game has its own folder (%USERPROFILE%\ZomboidMpA), bob's is
    Zomboid\zedqa_p2. The games and the server are closed by the numbers the kit saved. Never ban by IP: all are 127.0.0.1.
#>
param(
    [Parameter(Mandatory)][string[]]$Steps, [Parameter(Mandatory)][string]$Report,
    [string]$ZedDir = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI", [switch]$NewWorld,
    [string]$Set = "PlayerSafehouse=true;AdminSafehouse=true;DoLuaChecksum=false;SafehouseAllowNonResidential=true;FactionDaySurvivedToCreate=0",
    [string[]]$ServerLua = @(), [int]$Width = 1280, [int]$Height = 800, [switch]$Check,
    [string]$ModList = ""   # other mods for the server and both games: a file of lines "<id>|<the mod's folder>" ("#" starts a comment)
)
$ErrorActionPreference = "Stop"
$Qa = $PSScriptRoot
$Z = "$($env:USERPROFILE)\Zomboid"; $LuaDir = "$Z\Lua"; $LockFile = "$LuaDir\zedqa.lock"
. (Join-Path $Qa "zedqa_lib.ps1")
$StgA = "$($env:USERPROFILE)\ZomboidMpA"; $Mark = "$StgA\made_by_mp_run.txt"; $Cache = "$Z\zedqa_mp"
$World = $(if ($NewWorld) { "zedqa_new" } else { "zedqa" })
if (-not [IO.Path]::IsPathRooted($Report)) { $Report = Join-Path (Split-Path (Split-Path $Qa)) "qa\regression\$(Get-Date -Format 'yyyy-MM-dd_HHmm')_$Report.md" }
$Side = @{ A = @{ Name = "the admin"; Dir = $StgA; Up = $false }; B = @{ Name = "bob"; Dir = "$Z\zedqa_p2"; Up = $false; Menus = 0 } }

# ---- the steps, read and looked over before anything starts
function Find-Script([string]$f) {
    foreach ($p in $f, "$Qa\$f", $(if ($env:ZEDQA_EXTRA_QADIR) { "$env:ZEDQA_EXTRA_QADIR\$f" })) { if ($p -and [IO.Path]::IsPathRooted($p) -and (Test-Path -LiteralPath $p)) { return $p } }
    return $null
}
$plan = @(); $bad = @()
foreach ($sf in $Steps) {
    $path = $(if (Test-Path -LiteralPath $sf) { $sf } else { Find-Script $sf })
    if (-not $path) { $bad += "no steps file $sf"; continue }
    $n = 0
    foreach ($l in (Get-Content -LiteralPath $path)) {
        $n++; $t = ($l -replace '(^|\s\s+)#.*$', '').Trim(); if (-not $t) { continue }
        $p = @($t -split '\s+\|\s+'); $at = "$(Split-Path $path -Leaf):$n"
        if ($p[0] -cmatch '^([AB])(\+?)$' -and ($p.Count -eq 4 -or ($p.Count -eq 5 -and $p[4] -eq "setup")) -and $p[2] -match '^\w+$' -and $p[3] -match '^\d+$') {
            $f = Find-Script $p[1]
            if (-not $f) { $bad += "$at no script $($p[1])" }
            $plan += @{ Do = "run"; S = $p[0].Substring(0, 1); With = $p[0].Length -gt 1; File = $f; Name = $p[1]; Tag = $p[2]; Sec = [int]$p[3]; Setup = $p.Count -eq 5; At = $at }
        }
        elseif ($t -cmatch '^(wait|A wait|B wait|B in|B menu|B join|B leave|A rejoin)$') { $plan += @{ Do = $t; At = $at } }
        elseif ($p[0] -ceq "server" -and $p.Count -eq 2 -and $p[1] -match '^\w+=[^;]*(;\w+=[^;]*)*$') { $Set = "$Set;$($p[1])" }
        elseif ($p[0] -cmatch '^([AB]) marker$' -and $p.Count -eq 3 -and $p[2] -match '^\d+$') { $plan += @{ Do = "marker"; S = $p[0].Substring(0, 1); Re = $p[1]; Sec = [int]$p[2]; At = $at } }
        elseif ($p[0] -ceq "B refused" -and $p.Count -eq 2 -and $p[1] -match '^\d+$') { $plan += @{ Do = "refused"; Sec = [int]$p[1]; At = $at } }
        else { $bad += "$at not a step: $t" }
    }
}
if ($bad.Count) { $bad; "not started"; exit 2 }
if ($Check) { "$($plan.Count) steps, $(@($plan | Where-Object { $_.Do -eq 'run' }).Count) scripts: fine"; exit 0 }
$modDirs = @()
if ($ModList) {
    $modDirs = @(Get-Content -LiteralPath $ModList | Where-Object { $_ -match '\|' -and $_ -notmatch '^\s*#' } | ForEach-Object { ($_ -split '\|')[1].Trim() })
    foreach ($d in $modDirs) { if (-not (Test-Path -LiteralPath $d)) { "no such mod folder: $d, not started"; exit 2 } }
}
# the other mods beside ZeD in one game's own folder (the games take the list of what is on from the server as they join)
function Add-Mods([string]$to) { foreach ($d in $modDirs) { $t = "$to\$(Split-Path $d -Leaf)"; if (Test-Path -LiteralPath $t) { Remove-Item -LiteralPath $t -Recurse -Force }; Copy-Item -LiteralPath $d $t -Recurse } }
if (-not (Test-Path "$ZedDir\42\mod.info")) { "no 42\mod.info in $ZedDir"; exit 2 }
if ((Test-Path $StgA) -and -not (Test-Path $Mark)) { "$StgA is there and this script did not make it: not started"; exit 2 }
if (Test-GameRunning) { "a game is running: not started"; exit 2 }
if ((& "$Qa\mp_server.ps1" -Status) -match '^running') { "the test server is running already: not started"; exit 2 }
$held = Enter-Lock "mp_run.ps1"
if ($held) { "$LockFile says $held`: not started"; exit 2 }

# ---- one side's console and bridge
function Con($s) { return ([string](Read-Text "$($s.Dir)\console.txt")) -replace "`0", "" }
function Since($s, [int]$from) { $t = Con $s; if ($t.Length -ge $from) { return $t.Substring($from) }; return $t }
function Count-Of([string]$t, [string]$re) { return ([regex]::Matches($t, $re)).Count }
# (Dec 24 2026) the frame readout of zedqa_run.ps1 in bob's game too: the admin's has it from its start. One source: its lines are read from there.
$FpsPrefix = ""
$runText = [string](Read-Text "$Qa\zedqa_run.ps1")
if (-not $env:ZEDQA_NOFPS -and $runText -match '(?s)\r?\n(\$FpsPrefix = .*?\$FpsPrefix\.Replace\([^\r\n]*)') { . ([scriptblock]::Create($Matches[1])) }
function Send($s, [string]$lua) {
    if ($FpsPrefix -and $s.Dir -ne $StgA) { $lua = $FpsPrefix + $lua }
    foreach ($m in "zed_ui", "zedqashim") { foreach ($n in "zedqa.go", "zedqa.counter", "zedqa.lua") { $q = "$($s.Dir)\mod_storage\$m\$n"; if (Test-Path $q) { Remove-Item $q -Force } } }
    $c = "$($s.Dir)\Lua\zedqa.counter"; [long]$n = 9999; if (([string](Read-Text $c)).Trim() -match '^\d+$') { $n = [long]([string](Read-Text $c)).Trim() }
    Write-Text "$($s.Dir)\Lua\zedqa.lua" $lua; $n++; Write-Text $c "$n"; Write-Text "$($s.Dir)\Lua\zedqa.go" "$n"
}
function Up($s) { if ($s.Dir -eq $StgA) { return [bool](Get-Process ProjectZomboid64 -ErrorAction SilentlyContinue | Where-Object { $_.Id -eq $script:PidA }) }; return [bool](Get-Owned "$($s.Dir)\client.pid" "ProjectZomboid64") }
$InGame = '\[ZeD\.QA\] bridge armed \(in game'; $AtMenu = '\[ZeD\.QA\] bridge armed \(main menu'

# ---- the report
$script:Rows = @(); $script:Log = New-Object System.Collections.Generic.List[string]; $script:RunNotes = New-Object System.Collections.Generic.List[string]; $script:Bad = 0
function Take($r, [string]$why) {   # one script's lines: what counts, and the ones the report shows
    $t = Since $Side[$r.S] $r.From
    $lines = @(($t -split "\r?\n") | Where-Object { $_ -match "ZEDQA $($r.Tag) " } | ForEach-Object { $_ -replace '^.*?ZEDQA ', '' })
    $script:Log.Add("== $($r.S) $($r.Name)"); foreach ($l in $lines) { $script:Log.Add($l) }
    $thrown = @(($t -split "\r?\n") | Where-Object { $_ -match 'Exception thrown|attempted index of non-table' })
    $pass = @($lines | Where-Object { $_ -cmatch "^$($r.Tag) PASS" }).Count
    $fails = @($lines | Where-Object { $_ -cmatch "^$($r.Tag) (FAIL|ERR|VERDICT FAIL)\b" })
    $show = @($lines | Where-Object { $_ -cmatch "^$($r.Tag) (FAIL|ERR|SKIP|MANUAL|VERDICT)\b" })
    $ok = (-not $why) -and $fails.Count -eq 0 -and $thrown.Count -eq 0 -and ($pass -gt 0 -or $r.Setup)
    if (-not $ok) { $script:Bad++ }
    $script:Rows += [pscustomobject]@{ S = $r.S; Name = $r.Name; Ok = $ok; Pass = $pass; Fail = $fails.Count; Thrown = $thrown.Count; Why = $(if ($why) { $why } elseif ($pass -eq 0 -and -not $r.Setup) { "nothing checked" } else { "" }); Show = $show; Ex = @($thrown | Select-Object -First 5); Sec = [int]((Get-Date) - $r.T0).TotalSeconds }
    Write-Host ("  {0} {1} {2}: {3} pass, {4} fail{5}{6}" -f $(if ($ok) { "PASS" } else { "FAIL" }), $r.S, $r.Name, $pass, $fails.Count, $(if ($thrown.Count) { ", $($thrown.Count) thrown" }), $(if ($why) { ", $why" }))
}
$script:Open = @()
function Begin-Script($st) {
    $s = $Side[$st.S]; $r = @{ S = $st.S; Name = $st.Name; Tag = $st.Tag; Sec = $st.Sec; Setup = $st.Setup; From = (Con $s).Length; T0 = (Get-Date) }
    Send $s ([IO.File]::ReadAllText($st.File)); return $r
}
function End-Script($r) {
    $s = $Side[$r.S]
    while ((Since $s $r.From) -notmatch "ZEDQA $($r.Tag) DONE") {
        if (((Get-Date) - $r.T0).TotalSeconds -gt $r.Sec) { Take $r "no DONE in $($r.Sec) s"; return }
        if (-not (Up $s)) { Take $r "the game closed"; return }
        Start-Sleep -Milliseconds 700
    }
    Take $r ""
}
function Wait-Until($s, [scriptblock]$cond, [int]$sec, [string]$what) {
    $t0 = Get-Date
    while (-not (& $cond)) {
        if (-not (Up $s)) { throw "$($s.Name)'s game closed ($what)" }
        if (((Get-Date) - $t0).TotalSeconds -gt $sec) { throw "$what`: not in $sec s" }
        Start-Sleep 2
    }
}
# (the windows side by side: the click on "click to start" has to land on its own game)
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedMpWin {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int hh, bool repaint);
}
"@
function Place($id, [int]$x) {
    try {
        [void][ZedMpWin]::SetProcessDPIAware(); $h = (Get-Process -Id $id).MainWindowHandle; if ($h -eq [IntPtr]::Zero) { return }
        $r = New-Object ZedMpWin+RECT; [void][ZedMpWin]::GetWindowRect($h, [ref]$r); [void][ZedMpWin]::MoveWindow($h, $x, 40, $r.R - $r.L, $r.B - $r.T, $true)
    } catch { }
}
# bob from the moment he connects to standing in the game; a new account comes back to the menu once, for its character
function Wait-Bob([int]$from) {
    $s = $Side.B; $t0 = Get-Date; $made = $false; $menus = 1
    while (((Get-Date) - $t0).TotalSeconds -lt 420) {
        if (-not (Up $s)) { throw "bob's game closed while joining" }
        $t = Since $s $from
        if ($t -match $InGame) { Start-Sleep 6; $s.Up = $true; $s.Menus = Count-Of (Con $s) $AtMenu; return }
        if (-not $made -and (Count-Of $t $AtMenu) -ge $menus) { $made = $true; Start-Sleep 5; Send $s ([IO.File]::ReadAllText("$Qa\mp_p2_newchar.lua")) }
        if ($t -match 'game loading took') { & "$Qa\mp_client2.ps1" -Click | Out-Null }
        Start-Sleep 6
    }
    throw "bob never reached the game"
}
function Start-Bob {
    Add-Note "bob's game starts"
    New-Item -ItemType Directory -Force "$($Side.B.Dir)\mods" | Out-Null
    if (Test-Path "$($Side.B.Dir)\mods\ZeDQAShim") { Remove-Item "$($Side.B.Dir)\mods\ZeDQAShim" -Recurse -Force }
    Copy-Item "$Cache\mods\ZeDQAShim" "$($Side.B.Dir)\mods\ZeDQAShim" -Recurse
    Add-Mods "$($Side.B.Dir)\mods"
    & "$Qa\mp_client2.ps1" -Start -ModSrc $ZedDir | Out-Null
    $p = Get-Owned "$($Side.B.Dir)\client.pid" "ProjectZomboid64"; if (-not $p) { throw "bob's game did not start" }
    Place $script:PidA 20; Place $p.Id ($Width + 60)
    # (-Start returns once the connect call is out, with the first arm at the menu behind it)
    $t = Con $Side.B; Wait-Bob ($t.LastIndexOf("bridge armed (main menu") + 24)
}
$Join = "local r = getFileReader('zedqa_mp.txt', false); local u, p = 'zedqa', nil; if r then local l = r:readLine(); while l do local k, v = l:match('^(%w+)=(.*)`$'); if k == 'user' then u = v elseif k == 'password' then p = v end; l = r:readLine() end; r:close() end`nConnectToServer.instance:connect(MainScreen.instance, '', u, p, '127.0.0.1', '127.0.0.1', '16261', '', false, true, 1)"

$code = 1; $script:PidA = 0; $t00 = Get-Date
try {
    Restore-Left
    if (-not $NewWorld) { foreach ($f in "Server\$World.ini", "Server\${World}_SandboxVars.lua", "db\$World.db") { Save-Kept "$Cache\$f" } }
    # the admin's own game folder, made anew
    if (Test-Path $StgA) { Remove-Item $StgA -Recurse -Force }
    foreach ($d in "mods\ZeD-UI", "Lua", "Screenshots", "Saves") { New-Item -ItemType Directory -Force "$StgA\$d" | Out-Null }
    Set-Content $Mark "a test game folder: mp_run.ps1 empties it for each run"
    Copy-Item "$ZedDir\42" "$StgA\mods\ZeD-UI\42" -Recurse; New-Item -ItemType Directory -Force "$StgA\mods\ZeD-UI\common" | Out-Null
    foreach ($f in "options.ini", "version.txt") { if (Test-Path "$Z\$f") { Copy-Item "$Z\$f" "$StgA\$f" } }
    Copy-Item "$LuaDir\ModOptions.ini" "$StgA\Lua\" -ErrorAction SilentlyContinue
    Copy-Item "$Z\mods\reset-mods-*.txt" "$StgA\mods\" -ErrorAction SilentlyContinue
    Write-Text "$StgA\mods\default.txt" "VERSION = 1,`r`n`r`nmods`r`n{`r`n    mod = ZeD_UI,`r`n}`r`n`r`nmaps`r`n{`r`n}`r`n"
    Write-Text "$StgA\Lua\zedqa.lock" "free"

    $srv = @{ Start = $true; Mods = "ZeD_UI;ZeDQAShim"; Set = $Set; ModSrc = $ZedDir; World = $World; ServerLua = $ServerLua }
    if ($modDirs.Count) { $srv.Extra = $modDirs }
    if ($NewWorld) { $srv.NewWorld = $true }
    $o = @(& "$Qa\mp_server.ps1" @srv); if ($LASTEXITCODE -ne 0) { throw "the server did not start: $($o | Select-Object -Last 3)" }
    Add-Note "the server: $($o | Select-Object -Last 1), world $World, set: $Set"
    Copy-Item "$LuaDir\zedqa_mp.txt" "$StgA\Lua\"
    Copy-Item "$Cache\mods\ZeDQAShim" "$StgA\mods\ZeDQAShim" -Recurse
    Add-Mods "$StgA\mods"

    $env:ZEDQA_NOSTEAM = "1"; $env:ZEDQA_ZDIR = $StgA
    & "$Qa\zedqa_run.ps1" -Manifest "$Qa\mp_pin_only.txt" -Mp -Mode windowed -Width $Width -Height $Height -KeepOpen -Report "$StgA\start.md" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "the admin did not get into the game: see $StgA\start.md" }
    $script:PidA = (Get-Process ProjectZomboid64 | Select-Object -First 1).Id; $Side.A.Up = $true
    Add-Note "the admin is in the game after $([int]((Get-Date) - $t00).TotalSeconds) s"

    foreach ($st in $plan) {
        $fresh = ($st.S -eq "B" -or $st.Do -match '^B (?!wait)') -and -not (Up $Side.B); if ($fresh) { Start-Bob }
        switch -Regex ($st.Do) {
            "^run$" { $r = Begin-Script $st; if ($st.With) { $script:Open += $r; Start-Sleep 5 } else { End-Script $r } }
            "wait$" { $of = $(if ($st.Do -match '^([AB]) ') { $Matches[1] } else { "[AB]" }); foreach ($r in $script:Open | Where-Object { $_.S -match $of }) { End-Script $r }; $script:Open = @($script:Open | Where-Object { $_.S -notmatch $of }) }
            "^marker$" {
                $from = @($script:Open | Where-Object { $_.S -eq $st.S } | Select-Object -Last 1); $f0 = $(if ($from.Count) { $from[0].From } else { 0 })
                try { Wait-Until $Side[$st.S] { (Since $Side[$st.S] $f0) -match $st.Re } $st.Sec "the line '$($st.Re)'" } catch { $script:Bad++; Add-Note "$($st.At): $($_.Exception.Message)" }
            }
            "^B menu$" {
                $m = $Side.B.Menus
                try { Wait-Until $Side.B { (Count-Of (Con $Side.B) $AtMenu) -gt $m } 240 "bob back at his main menu"; Start-Sleep 5; $Side.B.Menus = Count-Of (Con $Side.B) $AtMenu }
                catch { $script:Bad++; Add-Note "$($st.At): FAIL $($_.Exception.Message); his game is closed, the next step starts it anew"; & "$Qa\mp_client2.ps1" -Stop | Out-Null }
            }
            "^B leave$" { Send $Side.B "getCore():quit()"; $m = $Side.B.Menus; Wait-Until $Side.B { (Count-Of (Con $Side.B) $AtMenu) -gt $m } 120 "bob back at his main menu"; Start-Sleep 5; $Side.B.Menus = Count-Of (Con $Side.B) $AtMenu }
            "^B join$" { if ($fresh) { break }; $from = (Con $Side.B).Length; Send $Side.B ($Join.Replace("'zedqa', nil", "'bob', nil")); Wait-Bob $from }
            "^refused$" {
                $from = (Con $Side.B).Length; Send $Side.B ($Join.Replace("'zedqa', nil", "'bob', nil")); Start-Sleep $st.Sec; $t = Since $Side.B $from
                $said = @(($t -split "\r?\n") | Where-Object { $_ -match 'ban|refus|denied|disconnect' } | Select-Object -Last 3)
                if ($t -match $InGame) { $script:Bad++; Add-Note "$($st.At): FAIL bob is in the game, he should have been refused" } else { Add-Note "$($st.At): bob was refused ($($said -join ' / '))" }
            }
            "^A rejoin$" {
                $from = (Con $Side.A).Length; Send $Side.A "getCore():quit()"; Wait-Until $Side.A { (Since $Side.A $from) -match $AtMenu } 120 "the admin back at the main menu"; Start-Sleep 5
                $from = (Con $Side.A).Length; Send $Side.A $Join; $t0 = Get-Date
                Wait-Until $Side.A { if (((Get-Date) - $t0).TotalSeconds -gt 20 -and (Since $Side.A $from) -match 'game loading took|LoadingQueueState|entering InGameState') { [void](Invoke-WindowClick (Get-Process -Id $script:PidA)) }; (Since $Side.A $from) -match $InGame } 300 "the admin in the game again"; Start-Sleep 6
                Send $Side.A ([IO.File]::ReadAllText("$Qa\zedqa_pin_windows.lua")); Start-Sleep 5
            }
        }
    }
    foreach ($r in $script:Open) { End-Script $r }; $script:Open = @()
    $code = $(if ($script:Bad -eq 0 -and $script:Rows.Count) { 0 } else { 1 })
}
catch { $script:Bad++; Add-Note "STOPPED: $($_.Exception.Message) ($($_.InvocationInfo.ScriptLineNumber))"; foreach ($r in $script:Open) { Take $r "the run stopped" } }
finally {
    if (Up $Side.B) { Invoke-PutBack "bob's game closed" { & "$Qa\mp_client2.ps1" -Stop | Out-Null } }
    if ($script:PidA -and (Up $Side.A)) {
        for ($k = 0; $k -lt 2 -and (Up $Side.A); $k++) {
            Send $Side.A "if MainScreen and MainScreen.instance and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() else getCore():quitToDesktop() end"
            for ($i = 0; $i -lt 20 -and (Up $Side.A); $i++) { Start-Sleep 2 }
        }
        if (Up $Side.A) { Stop-Process -Id $script:PidA -Force; Add-Note "the admin's game did not quit: closed by its number" }
    }
    Invoke-PutBack "the server stopped" { & "$Qa\mp_server.ps1" -Stop | Out-Null }
    if ($modDirs.Count) { Invoke-PutBack "the other mods out of bob's folder" { foreach ($d in $modDirs) { $t = "$($Side.B.Dir)\mods\$(Split-Path $d -Leaf)"; if (Test-Path -LiteralPath $t) { Remove-Item -LiteralPath $t -Recurse -Force } } } }
    $srvBad = @((([string](Read-Text "$Cache\server-stdout.txt")) -split "\r?\n") | Where-Object { $_ -match 'Exception thrown|attempted index of non-table|LuaError|function: .*ZeD' })
    if (-not $NewWorld) { foreach ($f in "Server\$World.ini", "Server\${World}_SandboxVars.lua", "db\$World.db") { Invoke-PutBack (Split-Path $f -Leaf) { Restore-Kept "$Cache\$f" } } }
    Remove-Item Env:\ZEDQA_ZDIR -ErrorAction SilentlyContinue
    $rev = ""; try { $rev = (& git -C $ZedDir log -1 --format="%h %s" 2>$null | Out-String).Trim() } catch { }
    $md = @("# On the test server: $(Split-Path $Report -Leaf)", "", "- Run $(Get-Date $t00 -Format 'yyyy-MM-dd HH:mm') to $(Get-Date -Format 'HH:mm'), window ${Width}x$Height, world $World", "- ZeD: $rev", "- Verdict: $(if ($code -eq 0) { 'every script passed' } else { "$($script:Bad) not passed" })", "")
    foreach ($n in $script:RunNotes) { $md += "- $n" }
    $md += "", "| Side | Script | Verdict | Pass | Fail | Thrown | Seconds | |", "|---|---|---|---|---|---|---|---|"
    foreach ($r in $script:Rows) { $md += "| $($r.S) | $($r.Name) | $(if ($r.Ok) { 'PASS' } else { 'FAIL' }) | $($r.Pass) | $($r.Fail) | $($r.Thrown) | $($r.Sec) | $($r.Why) |" }
    foreach ($r in $script:Rows | Where-Object { $_.Show.Count -or $_.Ex.Count }) { $md += "", "## $($r.S) $($r.Name)", '```'; $md += $r.Show; $md += $r.Ex; $md += '```' }
    $md += "", "The server's own console: $($srvBad.Count) error lines"; if ($srvBad.Count) { $md += '```'; $md += @($srvBad | Select-Object -First 20); $md += '```' }
    Write-Text $Report (($md -join "`n") + "`n")
    [IO.File]::WriteAllText("$StgA\lines.txt", ($script:Log -join "`n"))
    Exit-Lock "mp_run.ps1"
    "$Report | all lines: $StgA\lines.txt | pictures: $StgA\Screenshots"
}
exit $code
