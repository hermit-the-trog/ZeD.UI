#Requires -Version 7.0
<#
    ZeDUI/tools/qa/runner_test/run_tests.ps1  (Dec 22 2026, QA's bug hunt, p2): the runners tried on a stand-in for the game
    (stand_in.cs, compiled here with the C# compiler Windows brings). Each case has a user folder and a program name of its
    own in the temp folder: nothing of the player's is read or written, the real game may be running, and nothing can be clicked.
      pwsh -File ZeDUI/tools/qa/runner_test/run_tests.ps1            (about three minutes; exit code: how many checks failed)
      ... -Only menu,run     some of them
      ... -Tools <folder>    another copy of the tools folder (an older one, to see it fail)
    Run it after any change to zedqa_run.ps1, zedqa_lib.ps1 or the scripts that call them.
#>
param([string]$Tools = (Split-Path $PSScriptRoot), [string[]]$Only = @(), [string]$Case = "", [string]$Work = "")
$ErrorActionPreference = "Stop"
$All = "funcs", "run", "runkill", "two", "menu", "menukill", "win", "mods", "modskill", "stage", "relcheck", "client", "mprun"

if (-not $Case) {
    $Only = @($Only | ForEach-Object { $_ -split "," } | Where-Object { $_ }); if ($Only.Count -eq 0) { $Only = $All }
    $Work = Join-Path ([IO.Path]::GetTempPath()) ("zedqa_runner_test_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
    New-Item -ItemType Directory -Force $Work | Out-Null
    $csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    & $csc /nologo /target:winexe "/out:$Work\stand_in.exe" (Join-Path $PSScriptRoot "stand_in.cs")
    if ($LASTEXITCODE -ne 0) { "the stand-in did not compile"; exit 99 }
    $ps = foreach ($c in $Only) {
        [pscustomobject]@{ Case = $c; P = (Start-Process pwsh -PassThru -WindowStyle Hidden -RedirectStandardOutput "$Work\$c.out" -RedirectStandardError "$Work\$c.err" -ArgumentList @("-NoProfile", "-File", "`"$PSCommandPath`"", "-Tools", "`"$Tools`"", "-Case", $c, "-Work", "`"$Work`"")) }
    }
    $bad = 0; $good = 0
    foreach ($x in $ps) {
        $x.P.WaitForExit()
        $t = @(Get-Content "$Work\$($x.Case).out" -ErrorAction SilentlyContinue)
        $good += @($t -cmatch "^ok ").Count; $f = @($t -cmatch "^FAIL").Count; $bad += $f
        if (-not @($t -cmatch "^case done").Count) { $bad++; "FAIL $($x.Case): it did not come to its end"; $t | Select-Object -Last 5; Get-Content "$Work\$($x.Case).err" -ErrorAction SilentlyContinue | Select-Object -First 8 }
        "$($x.Case): $(@($t -cmatch '^ok ').Count) ok, $f failed"; $t -cmatch "^FAIL|^  "
    }
    "$good checks passed, $bad failed"
    if ($bad -eq 0) { Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction SilentlyContinue } else { "kept: $Work" }
    exit $bad
}

# ============================================================================ one case, in a process of its own
$home1 = Join-Path $Work "$Case\home"; $Z = Join-Path $home1 "Zomboid"; $Game = Join-Path $Work "$Case\game"; $Exe = "ZSI$Case"; $temp = Join-Path $Work "$Case\temp"
$T = Join-Path $Z "mods\ZeD-UI\ZeDUI\tools\qa"; $L = Join-Path $Z "Lua"
foreach ($d in $Game, $temp, $T, "$L", "$Z\mods\ZeD-UI\42\media\lua\client\ZeD", "$Z\mods\ZeD-UI\ZeDUI\qa\regression", "$Z\Saves\Sandbox\ZeD-QA\map", "$Z\mod_storage\zed_ui", "$Z\Screenshots") { New-Item -ItemType Directory -Force $d | Out-Null }
Copy-Item (Join-Path $Work "stand_in.exe") (Join-Path $Game "$Exe.exe")
# the tools, with the stand-in in the game's place and cut off from the mouse, the keyboard and other programs' windows: no
# script here can click (an old mp_client2.ps1 did, on the real screen, when these tests were first tried on it)
foreach ($f in Get-ChildItem -LiteralPath $Tools -Filter *.ps1 -File) {
    $x = [IO.File]::ReadAllText($f.FullName) -replace 'E:\\Project Zomboid\\[Ss]team[Aa]pps\\common\\ProjectZomboid', $Game.Replace('$', '$$') -replace 'ProjectZomboid64', $Exe -replace '"user32\.dll"', '"cut_off_in_tests.dll"'
    [IO.File]::WriteAllText((Join-Path $T $f.Name), $x)
}
function Put([string]$p, [string]$t) { $q = Join-Path $Z $p; New-Item -ItemType Directory -Force (Split-Path $q) | Out-Null; [IO.File]::WriteAllText($q, $t) }
function Get([string]$p) { try { [IO.File]::ReadAllText((Join-Path $Z $p)) } catch { "" } }
Put "options.ini" "version=1`r`nfullScreen=true`r`nborderless=false`r`nwidth=3840`r`nheight=2160`r`nfontSize=4`r`nsoundVolume=8`r`nmusicVolume=5`r`n"
Put "latestSave.ini" "His own`r`nSandbox`r`n"; Put "version.txt" "42.23.0"; Put "mods\ZeD-UI\42\mod.info" "id=ZeD_UI`nmodversion=9.9.9`n"; Put "mods\ZeD-UI\42\media\lua\client\ZeD\QABridge.lua" "-- isDebugEnabled and isDebugEnabled()"
Put "mods\default.txt" "his mod list`r`n"; Put "Lua\ModOptions.ini" "combobox|ZeD_UI|uiScale|3`r`nhis`r`n"; Put "Lua\keysB42.ini" "VERSION=2`r`nhis keys`r`n"
Put "Saves\Sandbox\ZeD-QA\mods.txt" "his save's list`r`n"; Put "Saves\Sandbox\ZeD-QA\players.db" "players"; Put "Saves\Sandbox\ZeD-QA\map\1_1.bin" "map"
Put "mod_storage\zed_ui\ZeD_lists.txt" "his lists"; Put "mod_storage\zed_ui\ZeD_empty.txt" ""
Put "Lua\zedqa.lock" "free"; Put "Lua\zedqa.autoload" "0"
$env:USERPROFILE = $home1; $env:TEMP = $temp; $env:TMP = $temp; $env:ZEDQA_NOSTEAM = "1"
foreach ($n in "ZEDQA_ZDIR", "ZEDQA_QADIR", "ZEDQA_EXTRA_QADIR", "ZEDQA_FONTSIZE", "ZEDQA_KEEPKEYS", "ZEDQA_NOFPS", "ZEDQA_SOUND", "ZEDQA_LEAVE", "ZEDQA_KEEP_ADDITIONS", "STANDIN_LOAD", "STANDIN_DIE") { Remove-Item "Env:\$n" -ErrorAction SilentlyContinue }

function Is([string]$what, $got, $want) { if ("$got" -ceq "$want") { "ok $what" } else { "FAIL $Case, $what`: got '$got', want '$want'" } }
# every file of the made-up player but what a run may leave: the console, its logs, the bridge's own files, reports, what was set aside
function Snap { $h = @{}; foreach ($f in Get-ChildItem -LiteralPath $Z -Recurse -File -Force) { $r = $f.FullName.Substring($Z.Length + 1); if ($r -notmatch '^(console\.txt|Logs\\|zed_backups\\|Screenshots\\|zedqa_p\d\\|mods\\ZeD-UI\\ZeDUI\\|Lua\\zedqa\.(lock|go|counter|lua|autoload)$)') { $h[$r] = (Get-FileHash -LiteralPath $f.FullName).Hash } }; $h }
function Diff($a, $b) { $o = @(); foreach ($k in $a.Keys) { if (-not $b.ContainsKey($k)) { $o += "$k gone" } elseif ($b[$k] -ne $a[$k]) { $o += "$k changed" } }; foreach ($k in $b.Keys) { if (-not $a.ContainsKey($k)) { $o += "$k new" } }; ($o | Sort-Object) -join ", " }
function Run([string]$file, [string[]]$a = @()) { $script:out = (& pwsh -NoProfile -File (Join-Path $T $file) @a 2>&1 | Out-String); $script:code = $LASTEXITCODE }
function Begin([string]$file, [string[]]$a, [string]$to) { Start-Process pwsh -PassThru -WindowStyle Hidden -RedirectStandardOutput "$Work\$Case\$to" -ArgumentList (@("-NoProfile", "-File", (Join-Path $T $file)) + $a) }
function Until([string]$re, [int]$sec = 60, [string]$file = "console.txt") { for ($i = 0; $i -lt $sec * 5; $i++) { if ((Get $file) -match $re) { return $true }; Start-Sleep -Milliseconds 200 }; return $false }
function StandIns { @(Get-Process -Name $Exe -ErrorAction SilentlyContinue) }
function StopAll { StandIns | Stop-Process -Force; Start-Sleep -Milliseconds 700 }
function Lock { (Get "Lua\zedqa.lock").Trim() }
function Script([string]$name, [string[]]$lines) { [IO.File]::WriteAllText((Join-Path $T $name), "print(`"ZEDQA tp`")`n" + (($lines | ForEach-Object { "--@ $_" }) -join "`n") + "`n") }
$writes = "write Lua\ModOptions.ini|the test's", "write Lua\keysB42.ini|the test's", "write Lua\ZeD_tutorial.txt|the test's", "write Lua\ModFolders.cfg|the test's",
          "write mod_storage\zed_ui\ZeD_lists.txt|the test's", "write mod_storage\zed_ui\ZeD_new.txt|the test's", "write Saves\Sandbox\ZeD-QA\players.db|the test's", "write Saves\Sandbox\ZeD-QA\map\2_2.bin|new"
Script "tp_ok.lua" "say ZEDQA tp PASS new", "say ZEDQA tp VERDICT PASS 1", "say ZEDQA tp DONE"
Script "tp_bad.lua" "say ZEDQA tp PASS a", "say ZEDQA tp FAIL b", "say ZEDQA tp VERDICT FAIL 1", "say ZEDQA tp DONE"
Script "tp_worse.lua" "say ZEDQA tq FAIL b", "say ZEDQA tq VERDICT FAIL 1", "say ZEDQA tq DONE"
Script "tp_never.lua" "say ZEDQA tp PASS started"
Script "tp_long.lua" ($writes + "say ZEDQA tp PASS started", "wait 60000", "say ZEDQA tp DONE")
[IO.File]::WriteAllText("$T\ok.txt", "tp_ok.lua | tp`n"); [IO.File]::WriteAllText("$T\bad.txt", "tp_ok.lua | tp`ntp_worse.lua | tq`n"); [IO.File]::WriteAllText("$T\long.txt", "tp_long.lua | tp | timeout=100`n")
$list = "$Work\$Case\list.txt"; [IO.File]::WriteAllText($list, "Other_mod`n"); $rep = "$Work\$Case\rep.md"
$oldText = "LOG  : old f:1> game loading took 9 seconds`nLOG  : old f:2> [ZeD.QA] bridge armed (main menu, old)`nLOG  : old f:3> [ZeD.QA] bridge armed (in game, old)`nLOG  : old f:4> ZEDQA tp PASS old`nLOG  : old f:5> ZEDQA tp DONE`n"
function OldConsole { Put "console.txt" $oldText; (Get-Item "$Z\console.txt").LastWriteTime = (Get-Date).AddHours(-1) }
OldConsole
# the run's own changes besides the test's: what must be back after it. (keys, tour word and mod_storage: the runner; default.txt, folders: the menu runner; the save: the mods runner)
$before = Snap
$keeps = { @(Get-ChildItem -LiteralPath $L -Filter "zedqa_*keep*" -File; Get-ChildItem -LiteralPath $L -Filter "zedqa_*_was.txt" -File).Count }
$saveBack = { param($d) (($d -split ", ") -notmatch '^Saves\\' | Where-Object { $_ }) -join ", " }

switch ($Case) {
    "funcs" {
        . (Join-Path $T "zedqa_run.ps1")
        Is "free to start" (Get-LockState) "free"
        Is "enter" (Enter-Lock "zedqa_run.ps1") ""
        Is "its text" ((Lock) -match "^busy pid=$PID start=\d+ zedqa_run\.ps1$") "True"
        $other = { param($w) (& pwsh -NoProfile -Command "`$LuaDir = '$L'; `$LockFile = '$L\zedqa.lock'; . '$T\zedqa_lib.ps1'; $w" | Out-String).Trim() }
        Is "busy to another process" ((& $other "Get-LockState") -match "^busy pid=$PID") "True"
        Is "another process does not get it" ((& $other "Enter-Lock x") -match "^busy pid=$PID") "True"
        Is "free to a script this process calls" (Get-LockState) "free"
        Is "which uses it" (Enter-Lock "inner.ps1") ""; Is "and knows it is not its own" (Test-LockMine "inner.ps1") "False"; Exit-Lock "inner.ps1"
        Is "and leaves it" ((Lock) -match "^busy pid=$PID ") "True"
        Exit-Lock "zedqa_run.ps1"; Is "free after" (Lock) "free"
        Write-Text $LockFile "busy pid=999999 start=1 zedqa_run.ps1"; Is "a dead owner reads free" (Get-LockState) "free"; Is "and is taken" (Enter-Lock "x") ""; Exit-Lock "x"
        $p = Start-Process pwsh -PassThru -WindowStyle Hidden -ArgumentList "-NoProfile", "-Command", "Start-Sleep 60"
        Write-Text $LockFile "busy pid=$($p.Id) start=1 zedqa_run.ps1"; Is "a number another program has now reads free" (Get-LockState) "free"
        Write-Text $LockFile "busy pid=$($p.Id) start=$($p.StartTime.Ticks) x.ps1"; Is "a living owner is busy" ((Get-LockState) -match '^busy') "True"
        Stop-Process -Id $p.Id -Force; $p.WaitForExit(); Is "stopped: free" (Get-LockState) "free"
        foreach ($w in "busy", "BUSY note_staged") { Write-Text $LockFile $w; Is "'$w' stays busy" ((Enter-Lock "x") -match '^busy') "True" }
        Exit-Lock "x" 3>$null; Is "another's is left" (Lock) "BUSY note_staged"
        $h = [IO.File]::Open($LockFile, 'OpenOrCreate', 'ReadWrite', 'Read'); Is "held open by another" ((Enter-Lock "x") -match 'taking it') "True"; $h.Dispose(); Write-Text $LockFile "free"
        # twelve at once, one gets it
        $ps = 1..12 | ForEach-Object { Start-Process pwsh -PassThru -WindowStyle Hidden -ArgumentList "-NoProfile", "-Command", "`"`$LuaDir = '$L'; `$LockFile = '$L\zedqa.lock'; . '$T\zedqa_lib.ps1'; [IO.File]::WriteAllText('$temp\ready$_', ''); while (-not (Test-Path '$temp\go')) { Start-Sleep -Milliseconds 5 }; if ((Enter-Lock 'x') -eq '') { [IO.File]::WriteAllText('$temp\got$_', '') }; [IO.File]::WriteAllText('$temp\tried$_', ''); while (-not (Test-Path '$temp\end')) { Start-Sleep -Milliseconds 50 }`"" }
        for ($i = 0; $i -lt 600 -and @(Get-ChildItem $temp -Filter "ready*").Count -lt 12; $i++) { Start-Sleep -Milliseconds 50 }
        [IO.File]::WriteAllText("$temp\go", ""); for ($i = 0; $i -lt 200 -and @(Get-ChildItem $temp -Filter "tried*").Count -lt 12; $i++) { Start-Sleep -Milliseconds 50 }
        Is "twelve tried" @(Get-ChildItem $temp -Filter "tried*").Count 12; Is "one got it" @(Get-ChildItem $temp -Filter "got*").Count 1; [IO.File]::WriteAllText("$temp\end", ""); $ps | ForEach-Object { $_.WaitForExit() }; Write-Text $LockFile "free"
        # kept files and folders
        $f = "$L\keysB42.ini"; Save-Kept $f; Put "Lua\keysB42.ini" "the run's"; Save-Kept $f; Restore-Kept $f 6>$null; Is "a kept file is back" (Get "Lua\keysB42.ini") "VERSION=2`r`nhis keys`r`n"
        $g = "$L\ZeD_tutorial.txt"; Save-Kept $g; Put "Lua\ZeD_tutorial.txt" "0"; Restore-Kept $g 6>$null; Is "none before: gone" (Test-Path $g) "False"; Is "nothing kept any more" (& $keeps) 0
        $s = "$Z\Saves\Sandbox\ZeD-QA"; Save-KeptFolder $s; Put "Saves\Sandbox\ZeD-QA\players.db" "PLAYERS"; Put "Saves\Sandbox\ZeD-QA\new\9.bin" "x"; Remove-Item "$s\map\1_1.bin"; Restore-KeptFolder $s 6>$null; Is "a kept folder is back" (Diff $before (Snap)) ""
        Save-KeptFolder $s; $c = ((Get "Lua\zedqa_keep_ZeD-QA.folder") -split "`n")[1]; Rename-Item $c "moved_away"; $said = ""; try { Restore-KeptFolder $s } catch { $said = "$_" }; Is "its copy gone: said, and nothing taken" "$($said -match 'its copy is gone') $(Diff $before (Snap))" "True "
        # the font size, a killed run between
        $PinFontSize = 3; Set-FontSize 6>$null; Is "pinned" ((Get "options.ini") -match 'fontSize=3') "True"; $script:FontSizeWas = $null; Set-FontSize 6>$null; Restore-FontSize 6>$null; Is "his size after a killed run" (Diff $before (Snap)) ""
        # the console of this start
        $mk = Get-ConsoleMark "$Z\console.txt"; Is "the old text is not this start's" (Read-FreshConsole $mk) ""; Put "console.txt" "new"; Is "a shorter one is" (Read-FreshConsole $mk) "new"
        Put "console.txt" ($oldText + "and on"); Is "one written since is" ((Read-FreshConsole $mk) -match 'and on') "True"; Remove-Item "$Z\console.txt"; Is "none there" (Read-FreshConsole $mk) ""
        # a program known by more than its number
        $pf = "$temp\p.pid"; $me = Get-Process -Id $PID; Save-Owned $pf $me; Is "ours" (Get-Owned $pf "pwsh*").Id $PID; Is "another name is not" ($null -eq (Get-Owned $pf $Exe)) "True"
        [IO.File]::WriteAllText("$pf.start", "1"); Is "another start is not" ($null -eq (Get-Owned $pf "pwsh*")) "True"; Remove-Item "$pf.start"; Is "no start on file is not" ($null -eq (Get-Owned $pf "pwsh*")) "True"
        # the console read while the game writes it: half a letter, zeros where letters are still to come, zeros that stay, a new file
        $was = $script:ConsoleLog.ToString(); $cf = "$Z\console.txt"
        $grow = { param([byte[]]$b, $at = -1) $h = [IO.File]::Open($cf, 'OpenOrCreate', 'Write', 'ReadWrite'); if ($at -lt 0) { $at = $h.Length }; [void]$h.Seek($at, 'Begin'); $h.Write($b, 0, $b.Length); $h.Dispose() }
        $u = { param($t) , [Text.Encoding]::UTF8.GetBytes($t) }; $got = { $script:ConsoleLog.ToString().Substring($was.Length) }
        $script:ConsoleSeen = 0; $script:ConsoleHead = ""; $top = ("LOG  : the top of the log`n" * 20)
        [IO.File]::WriteAllText($cf, $top); [void](Update-Log); $w = & $u "LOG  : $([char]0x0416) one`n"
        & $grow $w[0..7]; [void](Update-Log); & $grow $w[8..($w.Length - 1)]; [void](Update-Log)
        Is "half a letter: the line is whole" (& $got) ($top + "LOG  : $([char]0x0416) one`n")
        $was = $script:ConsoleLog.ToString(); $n = (Get-Item $cf).Length; $two = & $u "LOG  : two`nLOG  : three`n"; $torn = & $u "LOG  : two`nLOG  : three`n"; $torn[7] = 0; $torn[8] = 0
        & $grow $torn; [void](Update-Log); Is "zeros are waited for" (& $got) ""
        & $grow $two $n; & $grow (& $u "LOG  : four`n"); [void](Update-Log); Is "and the lines after them are whole" (& $got) "LOG  : two`nLOG  : three`nLOG  : four`n"
        $was = $script:ConsoleLog.ToString(); & $grow (& $u "`0`0LOG  : five`n"); [void](Update-Log); [void](Update-Log); & $grow (& $u "LOG  : six`n"); [void](Update-Log); Is "zeros that stay are dropped" (& $got) "LOG  : five`nLOG  : six`n"
        $was = $script:ConsoleLog.ToString(); $c = $script:RunNotes.Count; [IO.File]::WriteAllText($cf, "LOG  : a new file`n"); [void](Update-Log); Is "a new file is taken from its top, and said" "$(& $got)$($script:RunNotes.Count - $c)" "LOG  : a new file`n1"
        Remove-Item $cf; Is "none there: nothing new" (Update-Log) $script:ConsoleLog.Length; [void]$script:ConsoleLog.Clear(); $script:RunNotes.Clear(); $script:ConsoleSeen = 0; $script:ConsoleHead = ""
        # what the runner makes of a script's lines, and of a ZeD error outside the scripts
        $pre = "LOG  : General f:1> [ZeD.QA] run #5 ok=true`n"
        $v = Measure-Window ($pre + "LOG  : Lua f:2> ZEDQA rt_x PASS a`nLOG  : Lua f:2> ZEDQA rt_x FAIL b | c`nLOG  : Lua f:2> ZEDQA rt_x SKIP d (e)`nLOG  : Lua f:2> ZEDQA rt_x VERDICT FAIL 1`nLOG  : Lua f:2> ZEDQA rt_x DONE`n") "rt_x" $null $null
        Is "checks, skips, verdict" "$($v.Checks) $($v.Skips) $($v.Verdict)" "2 1 True"
        [void]$script:ConsoleLog.Append("LOG  : General f:0> start`nERROR: General f:0> Lua((MOD:ZeD-GUI)).ZeD_MainMenuServer.lua> Exception thrown`n`tjava.lang.RuntimeException: attempted index of non-table at KahluaUtil.fail(KahluaUtil.java:100).`nERROR: General f:0> Lua((MOD:Other)).x> Exception thrown`nERROR: General f:0> Font not found`n")
        $from = $script:ConsoleLog.Length; $res = New-Object System.Collections.Generic.List[psobject]
        $res.Add([pscustomobject]@{ Script = "a.lua"; Tag = "rt_x"; Status = "PASS"; Seconds = 3; Started = (Get-Date); From = $from; To = $from; Go = @(1); Skips = 2; Notes = (New-Object System.Collections.Generic.List[string]); Lines = @(); Shots = @(); Abort = $null })
        Add-OutsideRow $res; Is "an error outside the scripts fails" "$($res.Count) $($res[1].Status)" "2 FAIL"
    }
    "run" {
        Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", $rep); Is "passes: 0" $code 0; Is "its lines are this start's" ((Get-Content $rep -Raw) -match 'PASS new' -and (Get-Content $rep -Raw) -notmatch 'PASS old') "True"
        Is "all as found" (Diff $before (Snap)) ""; Is "nothing kept any more" (& $keeps) 0; Is "the lock" (Lock) "free"; Is "the game is closed" @(StandIns).Count 0
        Run "zedqa_run.ps1" @("-Manifest", "$T\bad.txt", "-Report", $rep); Is "a fail: 1" $code 1; Is "all as found after it" (Diff $before (Snap)) ""
        Is "it continued the test save" ((Get "console.txt") -match "WorldDictionary: .*\\ZeD-QA\\") "True"
        Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", $rep, "-Rounds", "3"); $x = Get-Content $rep -Raw; Is "three rounds: 0, each in the report, one game" "$code $(([regex]::Matches($x, '(?m)^\| \d+ \| tp_ok\.lua')).Count) $($x -match 'round 3') $(@(StandIns).Count)" "0 3 True 0"; Is "all as found after them" (Diff $before (Snap)) ""
        Rename-Item "$Z\Saves\Sandbox\ZeD-QA" "gone"; Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", $rep); Is "no test save: 2" $code 2; Is "and the lock is free" (Lock) "free"; Is "and no game" @(StandIns).Count 0; Is "and his save to continue" (Get "latestSave.ini") "His own`r`nSandbox`r`n"
    }
    "runkill" {
        $p = Begin "zedqa_run.ps1" @("-Manifest", "$T\long.txt", "-Report", $rep) "a.out"
        Is "under way" (Until "tp PASS started") "True"; Start-Sleep 1; Is "changed meanwhile" ((Get "Lua\keysB42.ini") -eq "the test's") "True"
        $p | Stop-Process -Force; StopAll
        Is "the lock still names it" ((Lock) -match "^busy pid=$($p.Id) ") "True"
        Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", $rep); Is "the next run starts and passes" $code 0
        Is "all as found (but the save, which only the mods runner keeps)" (& $saveBack (Diff $before (Snap))) ""; Is "nothing kept any more" (& $keeps) 0
        Is "what stood there was set aside" (@(Get-ChildItem "$Z\zed_backups" -Recurse -Filter keysB42.ini | Get-Content -Raw) -contains "the test's") "True"
    }
    "two" {
        $a = Begin "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", "$Work\$Case\a.md") "a.out"; $b = Begin "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", "$Work\$Case\b.md") "b.out"
        $null = $a.Handle, $b.Handle; $a.WaitForExit(); $b.WaitForExit()
        Is "one runs, one says no" ((@($a.ExitCode, $b.ExitCode) | Sort-Object) -join " ") "0 2"; Is "all as found" (Diff $before (Snap)) ""; Is "the lock" (Lock) "free"
    }
    "menu" {
        Script "tp_menu.lua" (@($writes | Where-Object { $_ -notmatch "Saves|keysB42|tutorial" }) + "say ZEDQA tp PASS new", "say ZEDQA tp VERDICT PASS 1", "say ZEDQA tp DONE")
        Run "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_menu.lua", "-Tag", "tp"); Is "passes: 0" $code 0; Is "this start's lines only" "$($out -match 'PASS new') $($out -match 'PASS old')" "True False"
        Is "the list was the test's" ((Get "console.txt") -match "mods: .*Other_mod.*ZeD_UI") "True"; Is "all as found" (Diff $before (Snap)) ""; Is "nothing kept any more" (& $keeps) 0; Is "the lock" (Lock) "free"; Is "the game is closed" @(StandIns).Count 0
        Run "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_bad.lua", "-Tag", "tp"); Is "a fail: 1" $code 1
        Run "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_never.lua", "-Tag", "tp", "-TimeoutSec", "3"); Is "never done: 1" $code 1; Is "all as found at the end" (Diff $before (Snap)) ""
        Put "Lua\zedqa.lock" "busy"; Run "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_ok.lua", "-Tag", "tp"); Is "busy: 2" "$code $(Lock)" "2 busy"
    }
    "menukill" {
        $p = Begin "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_long.lua", "-Tag", "tp") "a.out"
        Is "under way" (Until "tp PASS started") "True"; Is "the mod list is the test's" ((Get "mods\default.txt") -match "Other_mod") "True"; $p | Stop-Process -Force; StopAll
        Run "zedqa_menu_mods_run.ps1" @("-ModList", $list, "-Script", "$T\tp_ok.lua", "-Tag", "tp"); Is "the next run passes" $code 0
        Is "all as found (but what this runner never kept)" ((Diff $before (Snap)) -replace '(Saves\\[^,]*|Lua\\keysB42\.ini changed|Lua\\ZeD_tutorial\.txt new)(, )?', '') ""; Is "nothing kept any more" (& $keeps) 0
    }
    "win" {
        $t0 = Get-Date; $env:STANDIN_LOAD = "12000"; Run "pzlaunchwin.ps1" @("-MainMenu", "-NoSteam", "-Width", "1280", "-Height", "800")
        Is "at the main menu: 0" $code 0; Is "it waited for this start" (((Get-Date) - $t0).TotalSeconds -ge 15) "True"; Is "the window's lines" ((Get "options.ini") -match "fullScreen=false" -and (Get "options.ini") -match "width=1280") "True"
        StopAll; Run "pzrestorewin.ps1"; Is "the options are back" (Diff $before (Snap)) ""
        OldConsole; $env:STANDIN_DIE = "load"; $t0 = Get-Date; Run "pzlaunchwin.ps1" @("-MainMenu", "-NoSteam"); Is "closed while loading: 1" $code 1; Is "said at once" (((Get-Date) - $t0).TotalSeconds -lt 60) "True"; Run "pzrestorewin.ps1"
        Is "the options are back again" (Diff $before (Snap)) ""
    }
    "mods" {
        $p = Begin "zedqa_mods_run.ps1" @("-ModList", $list, "-Mode", "fullscreen4k", "-Manifest", "$T\ok.txt") "a.out"; $null = $p.Handle
        Is "under way" (Until "bridge armed \(in game, stand") "True"; Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", "$Work\$Case\b.md"); Is "another run says no" $code 2
        $p.WaitForExit(); Is "passes: 0" $p.ExitCode 0; Is "the list was the test's" ((Get "console.txt") -match "mods: .*Other_mod.*ZeD_UI") "True"; Is "all as found" (Diff $before (Snap)) ""; Is "nothing kept any more" (& $keeps) 0; Is "the lock" (Lock) "free"
        Run "zedqa_mods_run.ps1" @("-ModList", $list, "-Mode", "fullscreen4k", "-Manifest", "$T\bad.txt"); Is "a fail: 1" $code 1; Is "all as found after it" (Diff $before (Snap)) ""
    }
    "modskill" {
        $p = Begin "zedqa_mods_run.ps1" @("-ModList", $list, "-Mode", "fullscreen4k", "-Manifest", "$T\long.txt") "a.out"; Is "under way" (Until "tp PASS started") "True"; $p | Stop-Process -Force; StopAll
        Is "the save has the test's list" ((Get "Saves\Sandbox\ZeD-QA\mods.txt") -match "Other_mod") "True"
        Run "zedqa_run.ps1" @("-Manifest", "$T\ok.txt", "-Report", $rep); Is "the next plain run passes" $code 0; Is "on his list" ((Get "console.txt") -match "mods: his save's list") "True"; Is "all as found" (Diff $before (Snap)) ""; Is "nothing kept any more" (& $keeps) 0
    }
    "stage" {
        $a = @("-ZedDir", "$Z\mods\ZeD-UI", "-Report", $rep)
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt")); Is "passes: 0" $code 0; Is "all as found" (Diff $before (Snap)) ""; Is "the lock" (Lock) "free"
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\bad.txt")); Is "a fail: 1" $code 1; Is "the lock after it" (Lock) "free"
        New-Item -ItemType Directory -Force "$home1\Papers" | Out-Null; [IO.File]::WriteAllText("$home1\Papers\mine.txt", "x"); Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt", "-Stg", "$home1\Papers")); Is "a folder it did not make: 2, and left" "$code $(Test-Path "$home1\Papers\mine.txt")" "2 True"
        Put "options.ini" ((Get "options.ini") + "uncappedFPS=false`r`nvsync=true`r`n"); $before = Snap; Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt", "-Uncapped")); $o = [IO.File]::ReadAllText("$home1\ZomboidBranch\options.ini")
        Is "no frame limit, in the run's own options only" "$code $($o -match 'uncappedFPS=true') $($o -match 'vsync=false') [$(Diff $before (Snap))]" "0 True True []"
        Put "options.ini" ((Get "options.ini") + "language=EN`r`n"); $before = Snap
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt", "-Then", "$T\bad.txt", "-SaveAs", "ZeD-Shots-Gone", "-Language", "RU", "-Rounds", "2")); $o = [IO.File]::ReadAllText("$home1\ZomboidBranch\options.ini"); $r2 = $rep -replace '\.md$', '_after.md'
        Is "two rounds, then a second start on the same copy, in Russian: 1 (the second list fails)" "$code $((Get-Content $rep -Raw) -match 'round 2') $((Get-Content $r2 -Raw) -match 'tp_worse') $($o -match 'language=RU') $([IO.File]::ReadAllText("$home1\ZomboidBranch\console.txt") -match 'WorldDictionary: .*\\ZeD-Shots-Gone\\') [$(Diff $before (Snap))]" "1 True True True True []"
        # what the first of two starts sets, the second finds: the settings, the keys and a file of the mod's own (one start alone puts them back)
        Script "tp_set.lua" "write Lua\ModOptions.ini|the first start's", "write Lua\keysB42.ini|the first start's", "write mod_storage\zed_ui\ZeD_lists.txt|the first start's", "say ZEDQA tp DONE"; [IO.File]::WriteAllText("$T\set.txt", "tp_set.lua | tp`n")
        $left = { ("Lua\ModOptions.ini", "Lua\keysB42.ini", "mod_storage\zed_ui\ZeD_lists.txt" | ForEach-Object { try { [IO.File]::ReadAllText("$home1\ZomboidBranch\$_") -ceq "the first start's" } catch { "gone" } }) -join " " }
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\set.txt", "-Then", "$T\ok.txt")); Is "two starts: the second has what the first set" "$code $(& $left) [$(Diff $before (Snap))]" "0 True True True []"
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\set.txt")); Is "one start puts back what its list set" "$code $((& $left) -match 'True')" "0 False"
        [IO.File]::WriteAllText("$T\menus.txt", "# two of the main menu's`ntp_ok.lua | tp | timeout=40`ntp_worse.lua | tq`n")
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "menus.txt", "-Menu")); $r1 = Get-Content $rep -Raw
        Is "two main menu scripts, a start each, the second fails: 1" "$code $($r1 -match 'tp_ok.lua: PASS') $($r1 -match 'tp_worse.lua: FAIL') $(@(StandIns).Count) $(Lock) [$(Diff $before (Snap))]" "1 True True 0 free []"
        foreach ($d in "one\42", "[B42] two\42.15") { New-Item -ItemType Directory -Force "$home1\others\$d" | Out-Null; [IO.File]::WriteAllText("$home1\others\$d\mod.info", "id=x`n") }
        [IO.File]::WriteAllText("$T\others.txt", "# two of them`n\Mod_one | $home1\others\one`nMod:two | $home1\others\[B42] two`n")
        Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt", "-ModFolders", "$T\others.txt")); $m = "$home1\ZomboidBranch\mods"; $ids = [regex]::Matches([IO.File]::ReadAllText("$home1\ZomboidBranch\Saves\Sandbox\ZeD-QA\mods.txt"), "mod = (.*),") | ForEach-Object { $_.Groups[1].Value.Trim() }
        Is "two other mods, ZeD after them" "$code $($ids -join ' ') $(Test-Path "$m\_Mod_one\42\mod.info") $(Test-Path "$m\Mod_two\42.15\mod.info") $(Test-Path "$m\Mod_two\common") [$(Diff $before (Snap))]" "0 \Mod_one Mod:two ZeD_UI True True True []"
        [IO.File]::WriteAllText("$T\others.txt", "Gone | $home1\others\gone`n"); Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt", "-ModFolders", "$T\others.txt")); Is "a mod that is not there: 2, and says which" "$code $($out -match 'no mod.info for Gone')" "2 True"
        Put "Lua\zedqa.lock" "busy"; Run "stage_branch_run.ps1" ($a + @("-Manifest", "$T\ok.txt")); Is "busy: 2" "$code $(Lock)" "2 busy"
    }
    "relcheck" {
        $say = { param([string[]]$l) [IO.File]::WriteAllText("$T\rel.lua", "print(`"ZEDQA rel`")`n" + (($l | ForEach-Object { "--@ say ZEDQA rel $_" }) -join "`n") + "`n") }; [IO.File]::WriteAllText("$T\rel.txt", "rel.lua | rel | timeout=60`n")
        & $say "PASS a", "RESULT PASS: all 1 checks", "VERDICT PASS 1", "DONE"; Run "release_check.ps1" @("-Manifest", "rel.txt"); Is "passes: 0" $code 0; Is "and says so" ($out -match "RESULT PASS") "True"
        & $say "PASS a", "SKIP 3 the real right-click", "RESULT PASS: all 1 checks", "VERDICT PASS 1", "DONE"; Run "release_check.ps1" @("-Manifest", "rel.txt"); Is "a skipped check: 1" $code 1
        & $say "FAIL a", "RESULT FAIL: 1 of 1 checks", "  FAIL a", "VERDICT FAIL 1", "DONE"; Run "release_check.ps1" @("-Manifest", "rel.txt"); Is "a fail: 1" $code 1
        Remove-Item "$L\zedqa_click*.txt" -ErrorAction SilentlyContinue; Put "Lua\zedqa.lock" "busy"; Run "release_check.ps1" @("-Manifest", "rel.txt"); Is "busy: 2, the running check's mouse left alone" "$code $(Test-Path "$L\zedqa_click_stop.txt")" "2 False"
    }
    "client" {
        Put "zedqa_mp\options.ini" "a=1"
        Run "mp_client2.ps1" @("-Start"); Is "it starts" $code 0; $c = @(StandIns); Is "one game" $c.Count 1; Is "its number alone in client.pid" ([IO.File]::ReadAllText("$Z\zedqa_p2\client.pid")) $c[0].Id
        Run "mp_client2.ps1" @("-Run", "$T\tp_ok.lua", "-Tag", "tp"); Is "done: 0" "$code $($out -match 'PASS new')" "0 True"
        Run "mp_client2.ps1" @("-Run", "$T\tp_never.lua", "-Tag", "tp", "-TimeoutSec", "4"); Is "never done: 1" $code 1
        Run "mp_client2.ps1" @("-Run", "$T\tp_ok.lua"); Is "no tag: 1" $code 1
        Run "mp_client2.ps1" @("-Stop"); Is "it stops" "$code $(@(StandIns).Count)" "0 0"
        $p = Start-Process pwsh -PassThru -WindowStyle Hidden -ArgumentList "-NoProfile", "-Command", "Start-Sleep 90"; [IO.File]::WriteAllText("$Z\zedqa_p2\client.pid", "$($p.Id)")   # (left by a client that crashed; the number is another program's now)
        Run "mp_client2.ps1" @("-Click"); Is "another program is not clicked" $code 1; Run "mp_client2.ps1" @("-Stop"); Is "nor stopped" $p.HasExited "False"; Stop-Process -Id $p.Id -Force
        [IO.File]::WriteAllText("$Z\zedqa_mp\server.pid", "999999"); Run "mp_server.ps1" @("-Status"); Is "no server, an old number on file" "$code $($out.Trim())" "0 not running"
    }
    "mprun" {
        # the test server with its two players: the stand-in is the server too, and makes each player's first join go by way of the menu
        New-Item -ItemType Directory -Force "$Game\jre64\bin" | Out-Null; Copy-Item (Join-Path $Work "stand_in.exe") "$Game\jre64\bin\java.exe"; $env:STANDIN_NEW = "1"; $env:STANDIN_LOAD = "500"
        Put "mods\ZeDQAShim\42\media\lua\server\ZeDQAShim\QARole.lua" "-- role"; Put "mods\ZeDQAShim\42\mod.info" "id=ZeDQAShim"; Put "zedqa_mp\Server\zedqa.ini" "Mods=ZeD_UI`r`nDoLuaChecksum=true`r`n"; Put "zedqa_mp\db\zedqa.db" "accounts"; Put "zedqa_mp\options.ini" "a=1"
        [IO.File]::WriteAllText("$T\mp_pin_only.txt", "zedqa_pin_windows.lua | pnw | timeout=30`n"); Script "zedqa_pin_windows.lua" "say ZEDQA pnw PASS a", "say ZEDQA pnw DONE"
        foreach ($n in "mp_newchar.lua", "mp_p2_newchar.lua") { [IO.File]::WriteAllText("$T\$n", "-- vwin(") }
        Script "tb_ok.lua" "say ZEDQA tb PASS b", "say ZEDQA tb MANUAL look at it", "say ZEDQA tb DONE"; Script "ta_long.lua" "say ZEDQA ta PASS a", "say ZEDQA ta HALF", "wait 9000", "say ZEDQA ta DONE"; Script "tk.lua" "say ZEDQA tk DONE"
        [IO.File]::WriteAllText("$T\mp.txt", "# all kinds of steps`nserver | PVP=true;Fresh=yes`nA | tk.lua | tk | 20 | setup`nA | tp_ok.lua | tp | 20`nA+ | ta_long.lua | ta | 60`nB | tb_ok.lua | tb | 20   # bob's`nA marker | ZEDQA ta HALF | 20`nwait`nB leave`nB join`nB+ | tb_ok.lua | tb | 20`nB wait`nA rejoin`nA | tp_ok.lua | tp | 20`n")
        # (a bob who does not come back to his menu: his game is closed and started anew. Four minutes there, five seconds here)
        [IO.File]::WriteAllText("$T\mplost.txt", "B | tb_ok.lua | tb | 20`nB menu`nB join`nB | tb_ok.lua | tb | 20`n"); $x = [IO.File]::ReadAllText("$T\mp_run.ps1"); [IO.File]::WriteAllText("$T\mp_run.ps1", $x.Replace('240 "bob back', '5 "bob back')); Is "the wait for his menu is there to shorten" ($x.Contains('240 "bob back')) "True"
        [IO.File]::WriteAllText("$T\mpbad.txt", "A | tp_bad.lua | tp | 20`nA | tk.lua | tk | 20`nA | tp_never.lua | tp | 4`nA+ | tp_ok.lua | tp | 20`nA marker | never said | 3`nserver | Fresh=yes;DoLuaChecksum=maybe`n"); [IO.File]::WriteAllText("$T\mpnone.txt", "A | not_there.lua | tp | 20`nB dance`n")
        $servers = { @(Get-Process java -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Game*" }).Count }; $mine = { param($d) (($d -split ", ") -notmatch '^(zedqa_mp|zedqa_p2|mods\\ZeDQAShim)\\|^Lua\\zedqa_mp\.txt' | Where-Object { $_ }) -join ", " }
        $before = Snap
        Run "mp_run.ps1" @("-Steps", "mpnone.txt", "-Report", $rep, "-Check"); Is "steps that can't be: 2" "$code $($out -match 'no script not_there') $($out -match 'not a step: B dance')" "2 True True"
        Run "mp_run.ps1" @("-Steps", "mp.txt", "-Report", $rep, "-Check"); Is "a good list: 0" "$code $($out -match '12 steps, 6 scripts')" "0 True"
        Run "mp_run.ps1" @("-Steps", "mp.txt", "-Report", $rep); $r = [string](Get-Content $rep -Raw -ErrorAction SilentlyContinue)
        Is "all passed: 0" $code 0; Is "and says so" ($r -match "every script passed") "True"; Is "six scripts, each with its side" ([regex]::Matches($r, "(?m)^\| [AB] \| \S+ \| PASS ")).Count 6; Is "what is left to look at stands there" ($r -match "tb MANUAL look at it") "True"; Is "the list's own settings too" ($r -match "PVP=true;Fresh=yes") "True"
        Is "nothing left running" "$(@(StandIns).Count) $(& $servers)" "0 0"; Is "the lock is free" (Lock) "free"; Is "the server's settings and accounts are back" "$((Get 'zedqa_mp\Server\zedqa.ini') -match 'DoLuaChecksum=true') $(Get 'zedqa_mp\db\zedqa.db')" "True accounts"
        Is "nothing else changed" (& $mine (Diff $before (Snap))) ""; if ($code -ne 0) { $out; $r }
        Run "mp_run.ps1" @("-Steps", "mpbad.txt", "-Report", $rep, "-NewWorld"); $r = [string](Get-Content $rep -Raw -ErrorAction SilentlyContinue)
        Is "four faults: 1" "$code $($r -match 'Verdict: 4 not passed')" "1 True"; $i = Get "zedqa_mp\Server\zedqa_new.ini"; Is "a setting changed, one added" "$($i -match '(?m)^DoLuaChecksum=maybe') $($i -match '(?m)^Fresh=yes')" "True True"; Is "a fail, nothing checked, no end, a line never said" "$($r -match 'tp FAIL b') $($r -match 'nothing checked') $($r -match 'no DONE in 4 s') $($r -match 'never said')" "True True True True"; Is "nothing left running then" "$(@(StandIns).Count) $(& $servers)" "0 0"
        Run "mp_run.ps1" @("-Steps", "mplost.txt", "-Report", $rep); $r = [string](Get-Content $rep -Raw -ErrorAction SilentlyContinue)
        Is "bob lost: one fault, the list goes on with a new start of his game" "$code $($r -match 'Verdict: 1 not passed') $($r -match 'mplost.txt:2: FAIL bob back at his main menu') $([regex]::Matches($r, '(?m)^\| B \| \S+ \| PASS ').Count) $([regex]::Matches($r, "bob's game starts").Count)" "1 True True 2 2"; Is "nothing left running after it" "$(@(StandIns).Count) $(& $servers)" "0 0"
        Put "Lua\zedqa.lock" "busy"; Run "mp_run.ps1" @("-Steps", "mp.txt", "-Report", $rep); Is "busy: 2" "$code $(Lock)" "2 busy"
        Get-Process java -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Game*" } | Stop-Process -Force
    }
}
StandIns | Stop-Process -Force
"case done"
