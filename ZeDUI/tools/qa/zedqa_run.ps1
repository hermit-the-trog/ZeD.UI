#Requires -Version 7.0
<#
.SYNOPSIS
    Unattended ZeD-UI regression run through the QA bridge (Oct 19 2026).

.DESCRIPTION
    Launches Project Zomboid with -debug on the ZeD-QA save (a 1920x1080 window,
    or the director's 3840x2160 fullscreen), runs every script listed in a
    manifest through the QA bridge (Zomboid/Lua/zedqa.lua + zedqa.go), quits
    the game and writes a Markdown report.

    The game is one shared instance. The runner refuses to start (exit 2) while
    Zomboid/Lua/zedqa.lock says "busy" or ProjectZomboid64.exe is running. It
    writes "busy pid=... start=... zedqa_run.ps1" for the whole run and "free" at
    the end, also when the run fails or the runner itself errors. A lock whose
    runner is no longer there (it was killed) reads as free.

    Per script: copy it to Zomboid/Lua/zedqa.lua, bump zedqa.go (a counter kept
    in Zomboid/Lua/zedqa.counter, above 9999), then read only what console.txt
    gained since the bump until "ZEDQA <tag> DONE" (counted only after this
    bump's own "[ZeD.QA] run #" line), "[ZeD.QA] run #N ok=false" or the
    timeout. No console line at all within 20 s of the bump: bump once more (a
    game that is logging is never bumped twice). A timeout, a paused game (the
    prelude's "ERR OnTick never ran", after two more clicks), the game closing or
    dropping to the main menu stops the run: the rest are SKIP. Every tag in the
    manifest must be unique.

      PASS     reached DONE with no ERR line and no Lua error
      WARN     DONE with an ERR line of its own (ERR, FAIL, "spawn failed",
               "step error", "step <n> failed"), or the script ran twice
      FAIL     ok=false / compile error, a Java "Exception thrown" or
               "attempted index" in the window (minus the manifest's expect=),
               or the game closed / dropped to the main menu during it; for a
               release test script (tag rt_...) also: no check ran at all
      TIMEOUT  no DONE before the timeout (the run stops there)
      SKIP     not run (the run stopped before it)
    "(expect ...)" prints are shown in the report, not checked. A Lua error of
    ZeD's own outside every script (a file that throws while the game loads, say)
    adds one FAIL row, "outside". Checks a script skipped are counted in its notes.

    Before every script the windows go back to their default spread, as the
    footer's R does (ZeD_Window.resetLayout), so no script inherits another's
    window places or sizes (director, Oct 22 2026).

    ZeD's UI scale is set for the run in Zomboid/Lua/ModOptions.ini: 1.75x in
    fullscreen4k (director, Oct 22 2026: "for 4k, set scale to 1.75"), Auto in the
    1080p window. The director's own ModOptions.ini is copied aside first and put
    back once the game has closed (kept in the game's Lua folder as zedqa_modoptions_keep.ini
    if it could not be put back).

    What a run changes in the game's folder (font size, volumes, ModOptions.ini,
    keysB42.ini, ZeD_tutorial.txt, latestSave.ini) is written to a keep file in
    Zomboid/Lua first and comes back from there, so a run that was killed is
    mended at the start of the next one.

    Exit codes: 0 no FAIL / TIMEOUT / SKIP, 1 otherwise, 2 refused to start. For the
    release test and the release check a WARN is 1 too.

.PARAMETER Manifest
    The manifest (default regression.txt beside this script). One script per
    line, relative to ZeDUI/tools/qa:
        <script> | <tag> | timeout=<s> | end=<regex> | expect=<regex>   # comment

.PARAMETER Mode
    fullscreen4k (default since Oct 22 2026, "test it at real play scale"):
    pzrestorewin.ps1 first, then the director's own options (3840x2160
    fullscreen), the start click at the screen centre.
    windowed: pzlaunchwin.ps1, a 1920x1080 window (or -Width / -Height, Oct 29 2026:
    1280x800 for the Steam Deck, 1280x720 for an old laptop; the report's name then
    carries the size); the fullscreen options are put back with pzrestorewin.ps1 once
    the game has closed.

.PARAMETER TimeoutSec
    Seconds per script (default 180); a manifest line's timeout= wins.

.PARAMETER Report
    The report path (default ZeDUI/qa/regression/<yyyy-MM-dd_HHmm>_<mode>.md).

.PARAMETER KeepOpen
    Leave the game running at the end (no quit, no options restore).

.PARAMETER Check
    Read and check the manifest only (scripts, tags, the allowlist rule) and
    list the QA scripts it leaves out. Touches neither the lock nor the game.

.EXAMPLE
    & %USERPROFILE%/Zomboid/mods/ZeD-UI/ZeDUI/tools/qa/zedqa_run.ps1
.EXAMPLE
    & %USERPROFILE%/Zomboid/mods/ZeD-UI/ZeDUI/tools/qa/zedqa_run.ps1 -Mode fullscreen4k
.EXAMPLE
    & %USERPROFILE%/Zomboid/mods/ZeD-UI/ZeDUI/tools/qa/zedqa_run.ps1 -Check
#>
[CmdletBinding()]
param(
    [string]$Manifest = "$($env:USERPROFILE.Replace('\','/'))/Zomboid/mods/ZeD-UI/ZeDUI/tools/qa/regression.txt",
    [ValidateSet("windowed", "fullscreen4k")][string]$Mode = "fullscreen4k",   # (director, Oct 22 2026: test at real play scale)
    [ValidateRange(640, 7680)][int]$Width = 1920,     # windowed only: the window's client size (Oct 29 2026, small screens:
    [ValidateRange(480, 4320)][int]$Height = 1080,    #   1280x800 is the Steam Deck, 1280x720 an old laptop)
    [ValidateRange(5, 86400)][int]$TimeoutSec = 180,
    [string]$Report = "",
    [switch]$KeepOpen,
    [switch]$Check,
    [switch]$StagedCopy,  # (the release check on a staged copy: allowed only when the staged copy carries the QA bridge)
    [switch]$Mp,          # (Nov 5 2026, multiplayer QA) launch with -nosteam, join the local test server (mp_server.ps1 -Start) as its admin from the main menu, run the manifest on the multiplayer client
    [string]$ShotSave = "",  # (Nov 4 2026, the gallery) continue Saves/Sandbox/<ShotSave> (a ZeD-Shots-* save) instead of ZeD-QA; latestSave.ini is put back after
    [ValidateRange(1, 20)][int]$Rounds = 1   # (Dec 22 2026, QA) the whole list this many times in the same game, with what is alive in memory counted after each round: what goes on growing is never let go
)

# ============================================================================
# Places (fixed: the director's machine)
# ============================================================================
$ZomboidDir  = $(if ($env:ZEDQA_ZDIR) { $env:ZEDQA_ZDIR } else { "$($env:USERPROFILE)\Zomboid" })   # (Nov 6 2026) ZEDQA_ZDIR: a separate game folder, -cachedir
$LuaDir      = Join-Path $ZomboidDir "Lua"
$LockFile    = Join-Path $LuaDir "zedqa.lock"
$GoFile      = Join-Path $LuaDir "zedqa.go"
$BridgeLua   = Join-Path $LuaDir "zedqa.lua"
$CounterFile = Join-Path $LuaDir "zedqa.counter"
$AutoFile    = Join-Path $LuaDir "zedqa.autoload"
$ConsoleFile = Join-Path $ZomboidDir "console.txt"
$ShotDir     = Join-Path $ZomboidDir "Screenshots"
$LatestSave  = Join-Path $ZomboidDir "latestSave.ini"
$OptionsIni  = Join-Path $ZomboidDir "options.ini"
$ModOptions  = Join-Path $LuaDir "ModOptions.ini"
$ResetPrefix = 'pcall(function() if ZeD_Window and ZeD_Window.resetLayout then ZeD_Window.resetLayout(); print("[ZeD.QA] windows reset (R)") end end); '
# (Dec 4 2026, the director: "have the FPS counter and performance counter ... displayed on the screen while you're
# running tests from now on") A QA-only readout in the bottom right corner, right-aligned just above the game's own debug lines (version, coordinates and resolution, God Mode; their stack is about 5.4 small-font lines tall (Small is 17 px at 1280x800, the stack's top 92 px up; 154 px at 4K), so the readout's height comes from the small font: the director, Dec 4: "live above that") on every test run: the game's frames in the last
# second, the average frame time, the slowest frame of that second and how often the interface was drawn (UI). The
# game's own FPS graph can't be turned on from a script (its key never reaches Java), so this draws its own line in an
# OnPostUIDraw handler, added once a game session (global ZEDQA_FPS), never a UI element (nothing on the UI list, no
# clicks taken). ZeD's error-box clip must stay the frame's last OnPostUIDraw (ZeD_ErrorBox.lua), so lastInLine() runs
# after the add. One line, no newline, so the script's line numbers still match. Gallery and Workshop pictures carry
# it too (the director, Dec 4 2026: "I do not care if those show up in the gallery ... it would look like we're not
# trying to hide anything"). ZEDQA_NOFPS=1 turns it off for one run, only when the director asks.
$FpsPrefix = 'pcall(function() if ZEDQA_FPS then return end; local t = getTimestampMs(); ZEDQA_FPS = { n = 0, t0 = t, last = t, worst = 0, fps = 0, ms = 0, slow = 0 }; Events.OnPostUIDraw.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; local now = getTimestampMs(); local d = now - F.last; F.last = now; F.n = F.n + 1; if d > F.worst then F.worst = d end; local span = now - F.t0; if span >= 1000 then F.fps = math.floor(F.n * 1000 / span + 0.5); F.ms = math.floor(span * 10 / F.n + 0.5) / 10; F.slow = F.worst; F.n = 0; F.worst = 0; F.t0 = now end; local eng = 0; pcall(function() eng = math.floor(getAverageFPS() + 0.5) end); local s = "FPS " .. tostring(F.fps) .. "  " .. tostring(F.ms) .. " ms  slowest " .. tostring(F.slow) .. " ms  avg " .. tostring(eng); local tm = getTextManager(); local f = UIFont.Small; local c = getCore(); local fh = tm:getFontHeight(f); if not F.told then F.told = true; print("[ZeD.QA] FPS readout: font heights Small " .. tostring(fh) .. ", Medium " .. tostring(tm:getFontHeight(UIFont.Medium)) .. ", Code " .. tostring(tm:getFontHeight(UIFont.Code)) .. "; screen " .. tostring(c:getScreenWidth()) .. "x" .. tostring(c:getScreenHeight())) end; local x = c:getScreenWidth() - tm:MeasureStringX(f, s) - 8; local y = c:getScreenHeight() - math.floor(fh * 5.4) - fh - 4; tm:DrawString(f, x + 2, y + 2, s, 0, 0, 0, 0.9); tm:DrawString(f, x, y, s, 0.9, 0.9, 0.85, 1) end); if ZeD and ZeD.ErrorBox and ZeD.ErrorBox.lastInLine then ZeD.ErrorBox.lastInLine() end; print("[ZeD.QA] FPS readout on") end); '
# (Dec 22 2026, Hermit asked what it counts; Build found it) Frames are counted on OnRenderTick, once for every frame of the
# game. Before today they were counted on OnPostUIDraw, which runs only when the interface is drawn (uiRenderFPS, 60 here), so
# FPS, ms and slowest in pictures and reports before Dec 22 are the interface's redraws, never above 60. The change is made
# here, after the line, because collections/whole_run.py rewrites the line above in its own copy and stops when it is not
# there; a line already changed stays as it is. Once whole_run.py no longer does that, put the two together.
$FpsFix = @(
    @('Events.OnPostUIDraw.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; local now', 'Events.OnRenderTick.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; local now'),
    @('F.n = 0; F.worst = 0; F.t0 = now end; local eng = 0; pcall(function() eng = math.floor(getAverageFPS() + 0.5) end); ', 'F.n = 0; F.worst = 0; F.ui = math.floor((F.un or 0) * 1000 / span + 0.5); F.un = 0; F.t0 = now end end); Events.OnPostUIDraw.Add(function() local F = ZEDQA_FPS; if not F or F.off then return end; F.un = (F.un or 0) + 1; '),
    @('local s = "FPS "', 'local s = "Game FPS "'),
    @('" ms  avg " .. tostring(eng)', '" ms  UI " .. tostring(F.ui or 0)')
)
foreach ($x in $FpsFix) { $FpsPrefix = $FpsPrefix.Replace($x[0], $x[1]) }
$FpsOn = -not $env:ZEDQA_NOFPS
$VersionTxt  = Join-Path $ZomboidDir "version.txt"
# (the main checkout's, also for a copy of this file elsewhere (collections/whole_run.py); ZEDQA_QADIR: a worktree's own
# scripts, tried in the game before they are on main)
$QaDir       = $(if ($env:ZEDQA_QADIR) { $env:ZEDQA_QADIR } else { "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa" })
$ReportDir   = "$($env:USERPROFILE)\Zomboid\mods\ZeD-UI\ZeDUI\qa\regression"
$ModInfo     = Join-Path $ZomboidDir "mods\ZeD-UI\42\mod.info"
$GameDir     = "E:\Project Zomboid\SteamApps\common\ProjectZomboid"
$GameExe     = Join-Path $GameDir "ProjectZomboid64.exe"
$LaunchWin   = Join-Path $QaDir "pzlaunchwin.ps1"
$RestoreWin  = Join-Path $QaDir "pzrestorewin.ps1"
$FrontWin    = Join-Path $QaDir "pzfront.ps1"

# Never unattended (director): a save, the character's death, the Workshop,
# the overnight / main-menu / design-capture scripts. Matched on the file name.
$NeverRun = @(
    '^zedqa_new_qa_save', '^zedqa_mod_workshop', '^zedqa_mods_', 'workshop', 'upload',
    '^zedqa_overnight_', '^zedqa_menu_', '^zedqa_desktop', '^zedqa_desk_v3', '^zedqa_menushot',
    '^zedqa_titlevideo', '^zedqa_death_sleep', '^zedqa_modapi_probe', '^zedqa_body',
    '^zedqa_avatar', '^zedqa_figure_tabs'
)
# A script that can quit the game, make a save, reach the Workshop or only runs
# at the main menu is refused whatever its name.
$NeverSource = 'getCore\(\)\s*:\s*quit|quitToDesktop|createWorld\s*\(|workshopSubmit|SteamWorkshop|MM\.act\.(quit|workshop)|Events\.OnFETick'

$PausedAbort = "the game is paused (OnTick never ran)"   # the prelude's "ERR OnTick never ran"

$EntryStart = '^(\[[^\]]*\]\s*)?(LOG|WARN|ERROR|DEBUG|INFO|TRACE|FATAL)\s*:'

# run state (script scope)
$script:ConsoleLog         = New-Object System.Text.StringBuilder   # console.txt of this launch, NULs stripped
$script:ConsoleSeen = 0                                      # bytes of console.txt taken in
$script:ConsoleZero = -1                                     # where the last read met a zero (Update-Log)
$script:RunNotes    = New-Object System.Collections.Generic.List[string]
$script:GoNumbers   = New-Object System.Collections.Generic.List[long]
$script:Launched    = $false
$script:Hands       = [System.Collections.Generic.List[string]]::new()   # (the scripts a hand on the mouse or the keyboard was in)

# ============================================================================
# Small helpers (the lock, what is kept on disk, the console of this start: zedqa_lib.ps1, shared with the other scripts)
# ============================================================================
$lib = Join-Path $PSScriptRoot "zedqa_lib.ps1"   # (beside this file; a patched copy elsewhere, whole_run.py's say, takes the tools folder's)
if (-not (Test-Path -LiteralPath $lib)) { $lib = Join-Path $QaDir "zedqa_lib.ps1" }
. $lib
# ZeD's settings to their defaults for the run; the director's own file is kept to put back
$script:ModOptionsSaved = $null
function Reset-ZeDSettings([string]$RunMode, [string]$Keep) {
    $t = Read-Text $ModOptions
    if ($null -eq $t) { $t = "" }
    # (Dec 5 2026, QA: a -KeepOpen run leaves the kept file behind; a second launch before it was put back copied the
    # first run's test settings over the director's. A kept file already there is his: keep it, and put it back after.)
    $had = Read-Text $Keep
    if ($null -ne $had -and $had -ne "") {
        $script:ModOptionsSaved = $had
        Add-Note "ZeD settings: the director's file was still kept aside from an earlier -KeepOpen run; kept as it was"
    } else {
        $script:ModOptionsSaved = $t
        Write-Text $Keep $t
    }
    if ($env:ZEDQA_KEEP_ADDITIONS) { Add-Note "ZeD settings: left as the caller wrote them"; return }   # (Nov 6 2026: the Vanilla Access repair check brings its own)
    # the UI scale: 1.75x at 4K, ZeD's default (Auto) in the 1080p window; the look stays the director's
    # The additions (ammo on the belt, read marks, loadouts, restock ...) start off for a new player since Oct 30 2026
    # (the Vanilla preset), and the test scripts were written with them on: every run sets the Vanilla Plus preset and
    # each addition's on value (restock 2: Casual), so the regression keeps its meaning. Ids as in Settings.lua.
    $additions = @("ammoBox", "readMarks", "readNext", "dimRead", "dashLamps", "moodleNotices",
                   "messagesCatch", "messagesToast", "putBack", "sandboxInGame", "loadouts")
    $ids = @("uiScale", "additionsPreset", "restock") + $additions
    $lines = @(($t -split "\r?\n") | Where-Object {
        $line = $_
        $line -ne "" -and -not ($ids | Where-Object { $line -match ('\|ZeD_UI\|' + $_ + '\|') })
    })
    $set = "UI scale Auto (${Width}x${Height} window)"
    if ($RunMode -eq "fullscreen4k") { $lines += "combobox|ZeD_UI|uiScale|7"; $set = "UI scale 1.75x (4K)" }
    $lines += "combobox|ZeD_UI|additionsPreset|2"
    $lines += "combobox|ZeD_UI|restock|2"
    foreach ($id in $additions) { $lines += "combobox|ZeD_UI|$id|2" }
    $set += ", additions Vanilla Plus (all on, Restock Casual)"
    Write-Text $ModOptions (($lines -join "`r`n") + "`r`n")
    Add-Note "ZeD settings: $set (the director's ModOptions.ini kept aside)"
}
function Restore-ZeDSettings([string]$Keep) {
    if ($null -eq $script:ModOptionsSaved) { return }
    if (Test-GameRunning) { Add-Note "ZeD settings NOT put back (the game is still running): copy $Keep over $ModOptions once it has closed"; return }
    Write-Text $ModOptions $script:ModOptionsSaved
    Remove-Item -LiteralPath $Keep -ErrorAction SilentlyContinue
    Add-Note "ZeD settings: the director's ModOptions.ini put back"
}

# The game's own Font Size (Nov 11 2026, director: "19"): every run pins fontSize=2 (19px) in options.ini, so the
# vanilla text in a capture can't drift (the Mac rig's "Scale with window height" blew it up at 4K, Nov 10). The
# director's own line goes back once the game has closed; a missing key is added for the run and taken out after.
$PinFontSize = 2
# (Nov 25 2026, the director: "change the font size in the QA runs for 4K to 26 pixel instead of 19 pixel": a 4K run
# pins fontSize=3 (26px); the windowed runs (1280x800 and the rest) keep 19px. ZEDQA_FONTSIZE below still wins.)
if ($Mode -eq "fullscreen4k") { $PinFontSize = 3 }
# (Nov 17 2026, the director: a vanilla capture is taken at the vanilla game's default font setting. The game's own default
# is 6, "Scale with window height" (Core: IntegerConfigOption("fontSize", 1, 6, 6)); zedqa_mods_run.ps1 -NoZeD sets it.)
if ($env:ZEDQA_FONTSIZE -match '^[1-6]$') { $PinFontSize = [int]$env:ZEDQA_FONTSIZE }
$FontWasFile = Join-Path $LuaDir "zedqa_fontsize_was.txt"   # (his line, until it is back: a killed run is mended by the next)
function Set-FontSize {
    if (Test-Path -LiteralPath $FontWasFile) { $script:FontSizeWas = ([string](Read-Text $FontWasFile)).Trim(); Restore-FontSize }
    $t = Read-Text $OptionsIni
    if ($null -eq $t) { Add-Note "font size NOT pinned (no options.ini)"; return }
    $m = [regex]::Match($t, '(?m)^fontSize=[^\r\n]*')
    $script:FontSizeWas = $(if ($m.Success) { $m.Value } else { "" })
    [IO.File]::WriteAllText($FontWasFile, $script:FontSizeWas)
    $pin = "fontSize=$PinFontSize"
    if ($m.Success) { $t = $t.Substring(0, $m.Index) + $pin + $t.Substring($m.Index + $m.Length) }
    else { $t = $t.TrimEnd("`r", "`n") + "`r`n" + $pin + "`r`n" }
    [IO.File]::WriteAllText($OptionsIni, $t)
    Add-Note "font size: $pin for the run (was $(if ($m.Success) { $m.Value } else { 'no fontSize line' }))"
}
function Restore-FontSize {
    if ($null -eq $script:FontSizeWas) { return }
    if (Test-GameRunning) { Add-Note "font size NOT put back (the game is still running): set $(if ($script:FontSizeWas) { $script:FontSizeWas } else { 'no fontSize line' }) once it has closed"; return }
    $t = Read-Text $OptionsIni
    if ($null -eq $t) { return }
    $m = [regex]::Match($t, '(?m)^fontSize=[^\r\n]*(\r?\n)?')
    if ($m.Success) {
        $new = $(if ($script:FontSizeWas) { $script:FontSizeWas + $m.Groups[1].Value } else { "" })
        $t = $t.Substring(0, $m.Index) + $new + $t.Substring($m.Index + $m.Length)
        [IO.File]::WriteAllText($OptionsIni, $t)
    }
    Remove-Item -LiteralPath $FontWasFile -Force -ErrorAction SilentlyContinue
    Add-Note "font size: the director's line put back ($(if ($script:FontSizeWas) { $script:FontSizeWas } else { 'none' }))"
}

# The game's sound (Dec 7 2026, the director: "turn off game sounds when you do QAs, unless you need the sound on"):
# every volume in options.ini goes to 0 for the run and the director's lines go back once the game has closed.
# ZEDQA_SOUND=1 keeps his volumes (a run that needs sound). His lines are also kept in Lua/zedqa_volumes_was.txt until
# they are back, so a run that died before putting them back is mended at the start of the next one.
$VolKeys = @("soundVolume", "musicVolume", "ambientVolume", "vehicleEngineVolume", "jumpScareVolume", "voiceVolumePlayers")
$VolWasFile = Join-Path $LuaDir "zedqa_volumes_was.txt"
function Set-VolumeLines([string]$t, [hashtable]$lines) {
    foreach ($k in $lines.Keys) {
        $m = [regex]::Match($t, "(?m)^$k=[^\r\n]*")
        if ($m.Success) { $t = $t.Substring(0, $m.Index) + $lines[$k] + $t.Substring($m.Index + $m.Length) }
    }
    return $t
}
function Restore-Quiet {
    if (-not (Test-Path -LiteralPath $VolWasFile)) { return }
    if (Test-GameRunning) { Add-Note "sound NOT put back (the game is still running): Lua/zedqa_volumes_was.txt holds the director's volumes"; return }
    $t = Read-Text $OptionsIni
    if ($null -eq $t) { return }
    $was = @{}
    foreach ($l in (Get-Content -LiteralPath $VolWasFile)) { if ($l -match '^(\w+)=') { $was[$Matches[1]] = $l } }
    [IO.File]::WriteAllText($OptionsIni, (Set-VolumeLines $t $was))
    Remove-Item -LiteralPath $VolWasFile -Force
    Add-Note "sound: the director's volumes put back ($((($was.Values) | Sort-Object) -join ' '))"
}
function Set-Quiet {
    Restore-Quiet   # (a run that died before putting them back)
    if ($env:ZEDQA_SOUND -eq "1") { Add-Note "sound: on for this run (ZEDQA_SOUND=1)"; return }
    $t = Read-Text $OptionsIni
    if ($null -eq $t) { Add-Note "sound NOT turned off (no options.ini)"; return }
    $was = @(); $zero = @{}
    foreach ($k in $VolKeys) {
        $m = [regex]::Match($t, "(?m)^$k=[^\r\n]*")
        if ($m.Success) { $was += $m.Value; $zero[$k] = "$k=0" }
    }
    if ($was.Count -eq 0) { Add-Note "sound NOT turned off (no volume lines)"; return }
    Set-Content -LiteralPath $VolWasFile -Value $was
    [IO.File]::WriteAllText($OptionsIni, (Set-VolumeLines $t $zero))
    Add-Note "sound: off for the run (every volume 0; was $($was -join ' '))"
}

# ============================================================================
# console.txt: everything this launch wrote, taken in whole lines
# ============================================================================
# Reads the bytes console.txt gained since the last read and appends its complete lines to $script:ConsoleLog; returns
# the log's length. If the file got shorter, the game started a new one (it does when the log grows large): the new
# file is taken from its start.
# (Dec 22 2026: it read the whole file as text each second, dropped the zeros in it and counted letters. A read while the
# game writes can find zeros where letters are still to come, so the count slipped by one and the next line was cut:
# "OG  : Lua ... DONE", and a script that had passed was called TIMEOUT. A zero is waited for now, for one read; one that
# stays is dropped.)
function Update-Log {
    $had = $script:ConsoleLog.Length
    $fs = $null
    try {
        $fs = [IO.FileStream]::new($ConsoleFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, ([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
        $size = $fs.Length
        $first = New-Object byte[] ([int][Math]::Min(400, $size))
        $head = [Text.Encoding]::Latin1.GetString($first, 0, $fs.Read($first, 0, $first.Length))
        # (Nov 6 2026: a read can come back short while the game writes. The same file, not a new one: taking it from its start again
        # re-reads the whole log, the launch's main menu line included, and the run stops as if the game had dropped to the menu)
        if ($size -lt $script:ConsoleSeen -and $head.Length -gt 0 -and $head -ceq $script:ConsoleHead) { return $had }
        if ($head.Length -ge 400) { $script:ConsoleHead = $head }
        if ($size -lt $script:ConsoleSeen) {
            $script:RunNotes.Add("console.txt restarted at $(Get-Date -Format 'HH:mm:ss') (the game starts a new one when it grows large); anything between the last read and the restart is missing")
            $script:ConsoleSeen = 0
        }
        if ($size -le $script:ConsoleSeen) { return $had }
        [void]$fs.Seek($script:ConsoleSeen, [IO.SeekOrigin]::Begin)
        $b = New-Object byte[] ([int]($size - $script:ConsoleSeen))
        $n = 0
        while ($n -lt $b.Length) { $got = $fs.Read($b, $n, $b.Length - $n); if ($got -le 0) { break }; $n += $got }
    } catch { return $had }
    finally { if ($fs) { $fs.Dispose() } }
    $zero = $(if ($n -gt 0) { [Array]::IndexOf($b, [byte]0, 0, $n) } else { -1 })
    if ($zero -ge 0 -and $script:ConsoleZero -ne ($script:ConsoleSeen + $zero)) {
        $script:ConsoleZero = $script:ConsoleSeen + $zero
        $n = $zero
    }
    $nl = $(if ($n -gt 0) { [Array]::LastIndexOf($b, [byte]10, $n - 1) } else { -1 })
    if ($nl -ge 0) {
        [void]$script:ConsoleLog.Append([Text.Encoding]::UTF8.GetString($b, 0, $nl + 1).Replace("`0", ""))
        $script:ConsoleSeen += $nl + 1
    }
    return $script:ConsoleLog.Length
}

function Get-LogText([int]$From, [int]$To = -1) {
    $len = $script:ConsoleLog.Length
    if ($To -lt 0 -or $To -gt $len) { $To = $len }
    if ($From -lt 0) { $From = 0 }
    if ($From -ge $To) { return "" }
    return $script:ConsoleLog.ToString($From, $To - $From)
}

# A log entry is a line starting with "LOG :", "ERROR:", ... (console.txt) or
# "[timestamp] LOG :" (a Logs/*_DebugLog.txt) plus the lines under it.
function Split-Entries([string]$Text) {
    $entries = New-Object System.Collections.Generic.List[psobject]
    $cur = $null
    foreach ($line in ($Text -split "`n")) {
        $l = $line -replace "`r", ""   # (the logger can leave a CR inside a line, before its closing ".")
        if ($l.Trim() -eq "") { continue }
        if ($null -eq $cur -or $l -match $EntryStart) {
            $cur = [pscustomobject]@{ Head = $l; More = (New-Object System.Collections.Generic.List[string]) }
            $entries.Add($cur)
        } else {
            $cur.More.Add($l)
        }
    }
    return , $entries
}

# A line as the report shows it: Lua prints lose the "LOG : Lua f:123>" prefix.
function Get-Display([string]$Line) {
    $s = $Line -replace '^(\[[^\]]*\]\s*)?LOG\s*:\s*Lua\s+f:\d+>\s*', ''
    return ($s -replace '\s{2,}', ' ').Trim()
}

# The lines under an ERROR entry worth keeping: the message and the Lua frames,
# not the dashes or the Java frames.
function Get-ErrorDetail($Entry, [int]$Max = 6) {
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($m in $Entry.More) {
        $t = $m.Trim()
        if ($t -eq "" -or $t -match '^-+\.?$' -or $t -match '^(DEBUG-MODE )?STACK TRACE:?\.?$' -or $t -match '^Stack trace:$') { continue }
        if ($t -match '^(se|zombie|java|jdk|sun|org|com)\.[\w\.$<>/]+\(.*\)\.?$' -and $t -notmatch ': ') { continue }
        $out.Add($t)
        if ($out.Count -ge $Max) { break }
    }
    return $out.ToArray()   # callers wrap it in @()
}

# -debug prints every Lua error three more times as stack dumps ("dumping Lua
# stack trace", "DEBUG-MODE STACK TRACE" and its frames as ERROR lines); the
# report keeps the message and the "Exception thrown" entry only.
function Test-StackDump([string]$Head) {
    if ($Head -match 'dumping Lua stack trace|DEBUG-MODE STACK TRACE') { return $true }
    return ($Head -match '^(\[[^\]]*\]\s*)?ERROR\s*:\s*Lua\s+f:\d+>\s*Lua\([^)]*\)\.\S+\(.*\)\.?\s*$')
}

# ============================================================================
# Scripts and the manifest
# ============================================================================
# The tag a script prints after "ZEDQA ": its say() prefix, else the tag of
# its DONE line, else the first "ZEDQA <word>" in it.
function Get-ScriptTag([string]$Source) {
    $m = [regex]::Match($Source, 'function\s+say\s*\([^)]*\)\s*print\s*\(\s*"ZEDQA (\w+)')
    if ($m.Success) { return $m.Groups[1].Value }
    $m = [regex]::Match($Source, '"ZEDQA (\w+)[^"\r\n]*\bDONE\b')
    if ($m.Success) { return $m.Groups[1].Value }
    $m = [regex]::Match($Source, '"ZEDQA (\w+):? done\b', 'IgnoreCase')
    if ($m.Success) { return $m.Groups[1].Value }
    $m = [regex]::Match($Source, '"ZEDQA (\w+)')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# Screenshot name stems: in a script's source the quoted "zqa_bw_" /
# "zedqa_win_100" strings it builds names from; in its output (-Printed) the
# names it printed ("zqa_x_1.png").
function Get-ShotPrefixes([string]$Text, [switch]$Printed) {
    $set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $rx = $(if ($Printed) { '(z(?:ed)?qa_[\w\-]+)\.png' } else { '["''](z(?:ed)?qa_[A-Za-z0-9_\-]*)' })
    foreach ($m in [regex]::Matches($Text, $rx)) { [void]$set.Add($m.Groups[1].Value) }
    return [string[]]@($set)
}

# A line that ends a script: the manifest's end=, "ZEDQA <tag> ... DONE", or
# "ZEDQA <tag> done" (the suites print it in lower case).
function Test-DoneLine([string]$Line, [string]$Tag, [string]$EndRegex) {
    if ($Line -notmatch 'ZEDQA') { return $false }
    if ($EndRegex -and $Line -match $EndRegex) { return $true }
    $t = [regex]::Escape($Tag)
    if ($Line -cmatch ('ZEDQA\s+' + $t + '\b.*\bDONE\b')) { return $true }
    if ($Line -match ('ZEDQA\s+' + $t + ':?\s+done\b')) { return $true }
    return $false
}

function Read-Manifest([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "manifest not found: $Path" }
    $items = New-Object System.Collections.Generic.List[psobject]
    $problems = New-Object System.Collections.Generic.List[string]
    $root = [System.IO.Path]::GetFullPath($QaDir).TrimEnd('\') + '\'
    $no = 0
    foreach ($raw in (Get-Content -LiteralPath $Path)) {
        $no++
        $line = ($raw -replace '\s+#.*$', '').Trim()
        if ($line -eq "" -or $line.StartsWith("#")) { continue }
        $parts = @($line -split '\|' | ForEach-Object { $_.Trim() })
        $rel = $parts[0]
        $tag = ""; $timeout = $TimeoutSec; $end = $null; $expect = $null; $noReset = $false
        for ($i = 1; $i -lt $parts.Count; $i++) {
            $p = $parts[$i]
            if ($p -match '^timeout\s*=\s*(\d+)$') { $timeout = [int]$Matches[1] }
            elseif ($p -match '^end\s*=\s*(.+)$') { $end = $Matches[1].Trim() }
            elseif ($p -match '^expect\s*=\s*(.+)$') { $expect = $Matches[1].Trim() }
            elseif ($p -eq 'noreset') { $noReset = $true }   # the windows stay where the save left them (keep_b.lua)
            elseif ($i -eq 1 -and $p -match '^\w+$') { $tag = $p }
            elseif ($p -ne "") { $problems.Add("line ${no}: '$p' is not a tag, timeout=, end=, expect= or noreset") }
        }
        $full = [System.IO.Path]::GetFullPath((Join-Path $QaDir $rel))
        $name = [System.IO.Path]::GetFileName($full)
        # (Nov 15 2026) ZEDQA_EXTRA_QADIR: an add-on's own tests folder (stage_branch_run.ps1 -ExtraQaDir); a manifest line may name a script there by its full path
        $extraRoot = $(if ($env:ZEDQA_EXTRA_QADIR) { [System.IO.Path]::GetFullPath($env:ZEDQA_EXTRA_QADIR).TrimEnd("\") + "\" } else { $null })
        if ($extraRoot -and [System.IO.Path]::IsPathRooted($rel)) { $full = [System.IO.Path]::GetFullPath($rel); $name = [System.IO.Path]::GetFileName($full) }
        if (-not ($full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -or ($extraRoot -and $full.StartsWith($extraRoot, [StringComparison]::OrdinalIgnoreCase)))) { $problems.Add("line ${no}: $rel is outside $QaDir"); continue }
        if ($name -notmatch '\.lua$') { $problems.Add("line ${no}: $rel is not a .lua script"); continue }
        if (-not (Test-Path -LiteralPath $full)) { $problems.Add("line ${no}: $rel not found"); continue }
        $bad = @($NeverRun | Where-Object { $name.ToLowerInvariant() -match $_ })
        if ($bad.Count -gt 0) { $problems.Add("line ${no}: $name is never run unattended (director's rule)"); continue }
        $src = [string](Get-Content -LiteralPath $full -Raw)
        if ($src -match $NeverSource) { $problems.Add("line ${no}: $name can quit the game, make a save, reach the Workshop or runs at the main menu ('$($Matches[0])')"); continue }
        foreach ($rx in @($end, $expect)) {
            if ($rx) { try { [void][regex]::new($rx) } catch { $problems.Add("line ${no}: bad regex '$rx'") } }
        }
        $inferred = Get-ScriptTag $src
        if (-not $tag) { $tag = $inferred }
        if (-not $tag) { $problems.Add("line ${no}: no ZEDQA tag in $name; give one as '$rel | <tag>'"); continue }
        $items.Add([pscustomobject]@{
            Line = $no; Rel = $rel; Name = $name; Path = $full; Tag = $tag; Inferred = $inferred; NoReset = $noReset
            Timeout = $timeout; End = $end; Expect = $expect; Prefixes = (Get-ShotPrefixes $src)
        })
    }
    # one tag per script across the whole manifest: a script's DONE and ERR lines
    # are told apart from another's by the tag alone
    $byTag = @{}
    foreach ($it in $items) {
        $k = $it.Tag.ToLowerInvariant()
        if ($byTag.ContainsKey($k)) { $problems.Add("line $($it.Line): tag '$($it.Tag)' ($($it.Name)) is already line $($byTag[$k].Line)'s ($($byTag[$k].Name)); every script needs its own tag") }
        else { $byTag[$k] = $it }
    }
    if ($problems.Count -gt 0) { throw ("manifest problems in ${Path}:`n  " + ($problems -join "`n  ")) }
    if ($items.Count -eq 0) { throw "the manifest lists no script: $Path" }
    $allTags = @($items | ForEach-Object { $_.Tag })
    foreach ($it in $items) {
        $own = $it.Tag
        $it | Add-Member -NotePropertyName Others -NotePropertyValue ([string[]]@($allTags | Where-Object { $_ -ne $own }))
    }
    return , $items
}

# ============================================================================
# The bridge
# ============================================================================
# Writes the next number to zedqa.go (the counter lives in zedqa.counter and
# starts above 9999 so it never repeats numbers written by hand).
function Invoke-Bump {
    [long]$n = 9999
    $t = Read-Text $CounterFile
    if ($t -and $t.Trim() -match '^\d+$') { $n = [long]$t.Trim() }
    if ($n -lt 9999) { $n = 9999 }
    $n++
    $cur = Read-Text $GoFile
    if ($cur -and $cur.Trim() -eq "$n") { $n++ }
    Write-Text $CounterFile "$n"
    Write-Text $GoFile "$n`n"
    $script:GoNumbers.Add($n)
    return $n
}

# ============================================================================
# Launch and quit
# ============================================================================
function Initialize-Input {
    if (-not ('ZedQaRunnerInput' -as [type])) {
        Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class ZedQaRunnerInput {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [StructLayout(LayoutKind.Sequential)] public struct LASTINPUT { public uint cbSize; public uint dwTime; }
  [DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LASTINPUT p);
  public static uint IdleMs() { LASTINPUT l = new LASTINPUT(); l.cbSize = 8; GetLastInputInfo(ref l); return unchecked((uint)Environment.TickCount - l.dwTime); }
}
"@
    }
    [void][ZedQaRunnerInput]::SetProcessDPIAware()
}

# (Dec 22 2026, QA) A hand on the mouse or the keyboard while the game has the front: when, or nothing. The game takes it
# as play: in the shakedown of Dec 22 a placed mug went where the real pointer was and a key made the character climb a
# wall, and the script's FAIL looked like the mod's. The runner itself touches the mouse only for "click to start".
function Get-HandTime {
    try {
        Initialize-Input
        $idle = [ZedQaRunnerInput]::IdleMs()
        $fg = [uint32]0
        [void][ZedQaRunnerInput]::GetWindowThreadProcessId([ZedQaRunnerInput]::GetForegroundWindow(), [ref]$fg)
        if (@(Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue | Where-Object { [uint32]$_.Id -eq $fg }).Count -eq 0) { return $null }
        return (Get-Date).AddMilliseconds(-[double]$idle)
    } catch { return $null }
}

# The "click to start" click: the game's window to the front (pzfront.ps1),
# then a left click at its centre (4K fullscreen: the screen centre 1920,1080).
function Invoke-StartClick {
    # never click the desktop: only with the game's window there
    $proc = Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $proc -or $proc.MainWindowHandle -eq [IntPtr]::Zero) { return "no click (no game window)" }
    Initialize-Input
    try { & $FrontWin | Out-Null } catch { }
    # (Oct 23: clicks went in while another window held the front; a click at
    # the centre would land on the director's own window) only on the game
    $fgPid = [uint32]0
    [void][ZedQaRunnerInput]::GetWindowThreadProcessId([ZedQaRunnerInput]::GetForegroundWindow(), [ref]$fgPid)
    if ($fgPid -ne [uint32]$proc.Id) { return "no click (the game is not the front window; process $fgPid is)" }
    $x = 1920; $y = 1080
    if ($Mode -eq "windowed") {
        $h = $proc.MainWindowHandle
        $r = New-Object ZedQaRunnerInput+RECT
        [void][ZedQaRunnerInput]::GetClientRect($h, [ref]$r)
        $pt = New-Object ZedQaRunnerInput+POINT
        $pt.X = [int](($r.R - $r.L) / 2); $pt.Y = [int](($r.B - $r.T) / 2)
        [void][ZedQaRunnerInput]::ClientToScreen($h, [ref]$pt)
        $x = $pt.X; $y = $pt.Y
    }
    [void][ZedQaRunnerInput]::SetCursorPos($x, $y); Start-Sleep -Milliseconds 400
    [void][ZedQaRunnerInput]::SetCursorPos($x + 2, $y + 2); Start-Sleep -Milliseconds 300
    [ZedQaRunnerInput]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150
    [ZedQaRunnerInput]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
    return "$x,$y"
}

function Start-GameWindowed {
    $global:LASTEXITCODE = 0
    Clear-ModStoreFlags
    $script:Launched = $true   # (pzlaunchwin.ps1 changes options.ini first thing)
    # (Nov 5 2026: -Mp windowed, the Deck on the test server: stop at the main menu without Steam, then join)
    $out = $(if ($Mp) { (& $LaunchWin -MainMenu -NoSteam -Width $Width -Height $Height 2>&1 | Out-String).Trim() } elseif ($env:ZEDQA_NOSTEAM) { (& $LaunchWin -NoSteam -Width $Width -Height $Height 2>&1 | Out-String).Trim() } else { (& $LaunchWin -Width $Width -Height $Height 2>&1 | Out-String).Trim() })
    $code = $LASTEXITCODE
    Add-Note "pzlaunchwin.ps1: $($out -replace '\s*\r?\n\s*', ' / ')"
    if ($code -ne 0 -or $out -match 'never reached') { throw "the game did not finish loading (pzlaunchwin.ps1 exit $code)" }
    if ($Mp) { Join-MpServer }
}

function Start-Game4K {
    $global:LASTEXITCODE = 0
    Clear-ModStoreFlags
    $out = (& $RestoreWin 2>&1 | Out-String).Trim()
    Add-Note "pzrestorewin.ps1 (before a fullscreen run): $($out -replace '\s*\r?\n\s*', ' / ')"
    Write-Text $AutoFile $(if ($Mp) { "0" } else { "1" })
    $script:Launched = $true
    $mark = Get-ConsoleMark $ConsoleFile   # (the last session's console.txt also says "game loading took": only this start's counts)
    # (Nov 6 2026: ZEDQA_NOSTEAM: with the Steam account subscribed to ZeD itself, Steam's copy shadows the dev mod, which alone has the bridge)
$gameArgs = $(if ($Mp -or $env:ZEDQA_NOSTEAM) { "-debug -nosteam" } else { "-debug" })
if ($env:ZEDQA_NODEBUG -and -not $Mp) { $gameArgs = "-nosteam" }   # (stage_branch_run.ps1 -NoDebug)
if ($env:ZEDQA_ZDIR) { $gameArgs += " -cachedir=$env:ZEDQA_ZDIR" }
    Start-Process -FilePath $GameExe -ArgumentList $gameArgs -WorkingDirectory $GameDir | Out-Null
    Add-Note "started ProjectZomboid64.exe $gameArgs (fullscreen, the director's options.ini)"
    Start-Sleep -Seconds 10   # the game moves the old console.txt to Logs/ as it starts
    $loaded = $false
    for ($i = 0; $i -lt 300; $i++) {   # (up to 10 minutes: a long mod list loads slowly)
        Start-Sleep -Seconds 2
        if (-not (Test-GameAlive)) { throw "the game closed (or never started) while loading" }
        if ((Read-FreshConsole $mark) -match $(if ($Mp) { '\[ZeD\.QA\] bridge armed \(main menu' } else { 'game loading took' })) { $loaded = $true; break }   # (-Mp: no save loads before the join)
    }
    if (-not $loaded) { throw "the game never reached 'game loading took' (10 minutes)" }
    Start-Sleep -Seconds 4
    if ($Mp) { Join-MpServer; return }
    $at = Invoke-StartClick
    Add-Note "loaded; clicked the screen centre ($at) to pass 'click to start'"
}

# Multiplayer (Nov 5 2026): at the main menu, once the bridge has armed there, join the local test server through the
# game's own connect call (ConnectToServer:connect, as the server list does) as the admin in Lua/zedqa_mp.txt. The
# world then loads; Wait-BridgeInGame clicks through "click to start".
function Join-MpServer {
    $t0 = Get-Date
    while (-not ((Update-Log) -ge 0 -and $script:ConsoleLog.ToString() -match '\[ZeD\.QA\] bridge armed \(main menu')) {
        if (((Get-Date) - $t0).TotalSeconds -ge 90) { throw "the bridge never armed at the main menu" }
        Start-Sleep -Seconds 2
    }
    Start-Sleep -Seconds 3
    Write-Text $BridgeLua @'
-- zedqa_run.ps1 -Mp: join the local test server (mp_server.ps1) as its admin
local r = getFileReader("zedqa_mp.txt", false)
local u, p = "zedqa", nil
if r then local l = r:readLine(); while l do local k, v = l:match("^(%w+)=(.*)$"); if k == "user" then u = v elseif k == "password" then p = v end; l = r:readLine() end; r:close() end
if not p then print("ZEDQA mpj ERR no Lua/zedqa_mp.txt (run mp_server.ps1 -Start)") return end
print("ZEDQA mpj connecting to 127.0.0.1:16261 as " .. u)
ConnectToServer.instance:connect(MainScreen.instance, "", u, p, "127.0.0.1", "127.0.0.1", "16261", "", false, true, 1)
'@
    $null = Invoke-Bump
    Add-Note "multiplayer: at the main menu, joining 127.0.0.1:16261 as the test server's admin"
}

# Waits for the bridge to arm in game (clicking again if "click to start" did
# not take), then makes sure the save is Saves/Sandbox/ZeD-QA. With -Prelude
# (the manifest's zedqa_prelude.lua and its result) it also runs the prelude,
# and while the prelude finds the game paused ("ERR OnTick never ran": the
# bridge can arm before "click to start" is passed) it clicks again and runs the
# prelude again, twice at most; a prelude still paused after that leaves the
# abort in its result.
function Wait-BridgeInGame($Prelude = $null, $PreludeRes = $null) {
    $t0 = Get-Date; $clicks = 1
    while ($true) {
        Start-Sleep -Seconds 2
        $null = Update-Log
        $all = $script:ConsoleLog.ToString()
        if ($all -match '\[ZeD\.QA\] bridge armed \(in game') { break }
        if ($all -match '\[ZeD\.QA\] autoload: no Continue') { throw "the main menu had no Continue for the autoload" }
        if (-not (Test-GameAlive)) { throw "the game closed while loading" }
        $el = ((Get-Date) - $t0).TotalSeconds
        if ($el -ge 30 * $clicks -and $clicks -lt 5) {
            $at = Invoke-StartClick; $clicks++
            Add-Note "clicked again at $at (the bridge had not armed in game after $([int]$el) s)"
        }
        # (Nov 6 2026: a character left dead on the server stops the join at the new character's screens, after the join's Lua reset: press through them)
        if ($Mp -and (($el -ge 25 -and -not $script:NewCharRan) -or ($el -ge 75 -and $script:NewCharRan -eq 1))) {
            $script:NewCharRan = $(if ($script:NewCharRan) { 2 } else { 1 })
            Write-Text $BridgeLua (Get-Content (Join-Path $PSScriptRoot $(if ($env:ZEDQA_JOINSCRIPT) { $env:ZEDQA_JOINSCRIPT } else { 'mp_newchar.lua' })) -Raw)
            $null = Invoke-Bump
        }
        if ($el -ge $(if ($Mp) { 240 } else { 120 })) { throw "the bridge never armed in game (no '[ZeD.QA] bridge armed (in game' in console.txt)" }
    }
    Start-Sleep -Seconds 3
    $null = Update-Log
    $all = $script:ConsoleLog.ToString()
    $m = [regex]::Match($all, 'Loading WorldDictionary:([^\r\n]*)')
    if ($m.Success) { $isQa = $m.Groups[1].Value -match 'Saves[\\/]+Sandbox[\\/]+ZeD-QA[\\/]' }
    else { $isQa = $all -match '\[ZeD\.QA\] ZeD-QA: the whole map known' }
    if ($ShotSave) { $isQa = $m.Success -and ($m.Groups[1].Value -match ('Saves[\\/]+Sandbox[\\/]+' + [regex]::Escape($ShotSave) + '[\\/]')) }
    if ($Mp) { $isQa = $true }
    if (-not $isQa) { throw "the loaded save is not the expected one ($($m.Groups[1].Value)); no script was run" }
    Add-Note $(if ($Mp) { "the bridge armed in game on the multiplayer server ($($m.Groups[1].Value.Trim()))" } else { "the bridge armed in game on Saves/Sandbox/ZeD-QA" })
    if (-not $Prelude) { return }
    for ($try = 1; ; $try++) {
        Invoke-QaScript $Prelude $PreludeRes
        if ($PreludeRes.Abort -ne $PausedAbort -or $try -ge 3) { break }
        $at = Invoke-StartClick
        Add-Note "the prelude found the game paused (OnTick never ran): clicked again at $at and ran it again"
        Reset-Result $PreludeRes
    }
}

# Quit through the bridge: autoload off, getCore():quit() once (in game: to the
# main menu, with a Lua reload), then again once the bridge has re-armed at the
# menu (to the desktop). Gives up after about a minute per step, never kills.
function Stop-Game {
    if (-not (Test-GameRunning)) { return "the game was not running" }
    Write-Text $AutoFile "0"
    Write-Text $BridgeLua "-- zedqa_run.ps1: quit (in game to the main menu, at the menu to the desktop)`nif MainScreen and MainScreen.instance and not MainScreen.instance.inGame and MainScreen.instance.quitToDesktop then MainScreen.instance:quitToDesktop() elseif MainScreen and MainScreen.onMenuItemMouseDownMainMenu then MainScreen.onMenuItemMouseDownMainMenu({ internal = [[EXIT]] }, 0, 0) else getCore():quit() end`n"
    $from = Update-Log
    $n1 = Invoke-Bump
    $t0 = Get-Date
    while (((Get-Date) - $t0).TotalSeconds -lt 60) {
        Start-Sleep -Seconds 2
        if (-not (Test-GameRunning)) { return "quit (go $n1)" }
        $null = Update-Log
        if ((Get-LogText $from) -match '\[ZeD\.QA\] bridge armed \(main menu') { break }
    }
    Start-Sleep -Seconds 4
    $n2 = Invoke-Bump; $bumps = "$n1, $n2"
    $t0 = Get-Date; $again = $false
    while (((Get-Date) - $t0).TotalSeconds -lt 60) {
        Start-Sleep -Seconds 2
        if (-not (Test-GameRunning)) { return "quit to the main menu, then to the desktop (go $bumps)" }
        if (-not $again -and ((Get-Date) - $t0).TotalSeconds -ge 20) { $bumps += ", $(Invoke-Bump)"; $again = $true }
    }
    return "the game was still running after the quit (go $bumps); close it by hand"
}

# ============================================================================
# One script
# ============================================================================
# Everything a script window (bump to the next bump) says: the verdict and the
# lines the report keeps.
#
# DONE counts only after the window's own "[ZeD.QA] run #" line (the bridge
# prints it once the chunk has returned; every script prints DONE from a later
# tick), so a late DONE of the script before cannot end this one.
# ERR lines: a "ZEDQA" line is charged to this script unless its first word is
# another manifest entry's tag (-OtherTags): that is late output of that script,
# listed as such. Untagged prints ("ZEDQA step error: ...", the suites' "ZEDQA
# after ...") stay charged to this script. Charged when the line has ERR or FAIL
# (case-sensitive words), "spawn failed", "step error" or "step <n> failed".
# "(expect ...)" prints are shown, not checked.
function Measure-Window([string]$Text, [string]$Tag, [string]$EndRegex, [string]$ExpectRegex, [string[]]$OtherTags = @()) {
    $v = [pscustomobject]@{
        Done = $false; OkFalse = $false; Responded = $false; MainMenu = $false; Paused = $false
        Runs = 0; ErrLines = 0; Exceptions = 0; Expected = 0; Verdict = $false; Checks = 0; Skips = 0
        Late = [ordered]@{}
        Lines = (New-Object System.Collections.Generic.List[string])
    }
    $others = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($o in @($OtherTags)) { if ($o -and $o -ne $Tag) { [void]$others.Add($o) } }
    $entries = Split-Entries $Text
    # which exception entries count (the "Exception thrown" ones when there are
    # any, else every "attempted index" entry): each of them is always shown
    $thrown = 0; $evidence = 0; $expThrown = 0; $expEvidence = 0
    $kind = New-Object 'object[]' ($entries.Count)
    for ($x = 0; $x -lt $entries.Count; $x++) {
        $e = $entries[$x]
        if ($e.Head -match '\[ZeD\.QA\]|ZEDQA') { continue }
        $all = $e.Head
        if ($e.More.Count -gt 0) { $all = $e.Head + "`n" + ($e.More -join "`n") }
        if ($all -notmatch 'Exception thrown|attempted index') { continue }
        $expected = [bool]($ExpectRegex -and $all -match $ExpectRegex)
        $isThrown = [bool]($e.Head -match 'Exception thrown')
        $kind[$x] = [pscustomobject]@{ Expected = $expected; Thrown = $isThrown }
        if ($expected) { $expEvidence++; if ($isThrown) { $expThrown++ } }
        else { $evidence++; if ($isThrown) { $thrown++ } }
    }
    $ran = $false
    for ($x = 0; $x -lt $entries.Count; $x++) {
        $e = $entries[$x]; $head = $e.Head
        if ($head -match '\[ZeD\.QA\]') {
            $v.Lines.Add((Get-Display $head))
            if ($head -match '\[ZeD\.QA\] run #\d+') { $v.Runs++; $ran = $true }
            if ($head -match '\[ZeD\.QA\] (run #\d+|compile error|zedqa\.lua missing)') { $v.Responded = $true }
            if ($head -match '\[ZeD\.QA\] (run #\d+ ok=false|compile error|zedqa\.lua missing)') { $v.OkFalse = $true }
            if ($head -match '\[ZeD\.QA\] bridge armed \(main menu') { $v.MainMenu = $true }
            continue
        }
        if ($head -match 'ZEDQA') {
            $mt = [regex]::Match($head, 'ZEDQA\s+(\w+)')
            $lineTag = $(if ($mt.Success) { $mt.Groups[1].Value } else { "" })
            $own = [bool]($head -match ('ZEDQA\s+' + [regex]::Escape($Tag) + '\b'))
            if (-not $own -and $lineTag -and $others.Contains($lineTag)) {
                $v.Lines.Add((Get-Display $head) + "   (late output from $lineTag)")
                foreach ($m in $e.More) { $v.Lines.Add("    " + $m.Trim()) }
                if ($v.Late.Contains($lineTag)) { $v.Late[$lineTag] = $v.Late[$lineTag] + 1 } else { $v.Late[$lineTag] = 1 }
                continue
            }
            $v.Lines.Add((Get-Display $head))
            foreach ($m in $e.More) { $v.Lines.Add("    " + $m.Trim()) }
            if ($ran -and (Test-DoneLine $head $Tag $EndRegex)) { $v.Done = $true }
            if ($head -cmatch '\b(ERR|FAIL)\b' -or $head -match 'spawn failed|step error|step \d+ failed') { $v.ErrLines++ }
            if ($head -match 'ERR OnTick never ran') { $v.Paused = $true }
            # (Nov 18 2026, the release test, rt_kit.lua: a script's own failed checks make it FAIL, not WARN)
            if ($head -cmatch 'VERDICT FAIL') { $v.Verdict = $true }
            # (Dec 22 2026, p2-B1: "VERDICT PASS 0" was counted as a check, so "checks nothing" could never show)
            if ($head -cmatch ' (PASS|FAIL) ' -and $head -cnotmatch 'VERDICT ') { $v.Checks++ }
            if ($head -cmatch 'ZEDQA\s+\w+\s+SKIP ') { $v.Skips++ }
            continue
        }
        $all = $head
        if ($e.More.Count -gt 0) { $all = $head + "`n" + ($e.More -join "`n") }
        $k = $kind[$x]
        $expected = [bool]($k -and $k.Expected)
        $counted = $false
        if ($k) {
            if ($k.Expected) { $counted = ($expThrown -eq 0) -or $k.Thrown }
            else { $counted = ($thrown -eq 0) -or $k.Thrown }
        }
        if ($head -match '^(\[[^\]]*\]\s*)?ERROR\s*:' -and $all -match 'ZeD|Lua' -and -not (Test-StackDump $head)) {
            $v.Lines.Add((Get-Display $head) + $(if ($expected) { "   (expected)" } else { "" }))
            foreach ($d in @(Get-ErrorDetail $e)) { $v.Lines.Add("    " + $d) }
        }
        elseif ($counted) {
            # an entry counted as an exception is always shown: its head and first detail line
            $v.Lines.Add((Get-Display $head) + $(if ($expected) { "   (expected)" } else { "" }))
            $d = @(Get-ErrorDetail $e 1)
            if ($d.Count -eq 0) { $d = @($e.More | Where-Object { $_.Trim() -ne "" } | Select-Object -First 1 | ForEach-Object { $_.Trim() }) }
            if ($d.Count -gt 0) { $v.Lines.Add("    " + $d[0]) }
        }
    }
    $v.Exceptions = $(if ($evidence -eq 0) { 0 } elseif ($thrown -gt 0) { $thrown } else { $evidence })
    $v.Expected = $(if ($expEvidence -eq 0) { 0 } elseif ($expThrown -gt 0) { $expThrown } else { $expEvidence })
    return $v
}

# Repeated lines once, with a count; at most $Max lines.
function Compress-Lines($Lines, [int]$Max = 400) {
    $out = New-Object System.Collections.Generic.List[string]
    $arr = @($Lines)
    $i = 0
    while ($i -lt $arr.Count) {
        $j = $i
        while ($j + 1 -lt $arr.Count -and $arr[$j + 1] -eq $arr[$i]) { $j++ }
        $n = $j - $i + 1
        $out.Add($(if ($n -gt 1) { "$($arr[$i])   (x$n)" } else { [string]$arr[$i] }))
        $i = $j + 1
    }
    if ($out.Count -gt $Max) {
        $extra = $out.Count - $Max
        $out.RemoveRange($Max, $extra)
        $out.Add("... ($extra more lines; see console.txt)")
    }
    return $out.ToArray()   # callers wrap it in @()
}

function Get-Shots($Prefixes, [datetime]$Since) {
    $pre = @($Prefixes | Where-Object { $_ })
    if ($pre.Count -eq 0 -or -not (Test-Path -LiteralPath $ShotDir)) { return @() }
    $since2 = $Since.AddSeconds(-2)
    return @(Get-ChildItem -LiteralPath $ShotDir -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -ge $since2 } |
        Where-Object { $n = $_.Name; @($pre | Where-Object { $n.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) }).Count -gt 0 } |
        Sort-Object LastWriteTime | ForEach-Object { $_.Name })
}

function Invoke-QaScript($Item, $Res) {
    # every script starts from the windows' default spread: the footer's R (ZeD_Window.resetLayout)
    # is pressed first (director, Oct 22 2026: "reset the window location ... they keep jumping
    # around or are opening at too large of scale"). It goes on the script's own first line,
    # before whatever is there ("-- header" becomes a comment after it), so line numbers in
    # errors still match the file.
    $body = [System.IO.File]::ReadAllText($Item.Path)
    if (-not $Item.NoReset) { $body = $ResetPrefix + $body }
    if ($FpsOn) { $body = $FpsPrefix + $body }
    try { Write-Text $BridgeLua $body }
    catch { Start-Sleep -Seconds 1; Write-Text $BridgeLua $body }
    $from = Update-Log
    $t0 = Get-Date
    $Res.Started = $t0
    $Res.From = $from
    $Res.Go.Add((Invoke-Bump))
    $deadline = $t0.AddSeconds($Item.Timeout)
    $scan = $from; $responded = $false; $ran = $false; $rebumped = $false; $waitNoted = $false
    $done = $false; $failNow = $false; $menu = $false; $gone = $false; $timedOut = $false
    $handN = 0; $handAt = $t0
    while ($true) {
        Start-Sleep -Milliseconds 1000
        $hand = Get-HandTime
        if ($hand -and $hand -gt $handAt.AddMilliseconds(200)) { $handN++; $handAt = $hand }
        $len = Update-Log
        if ($len -gt $scan) {
            foreach ($line in ((Get-LogText $scan $len) -split "`n")) {
                if ($line -match '\[ZeD\.QA\] run #\d+') { $ran = $true }
                if ($line -match '\[ZeD\.QA\] (run #\d+|compile error|zedqa\.lua missing)') { $responded = $true }
                if ($line -match '\[ZeD\.QA\] (run #\d+ ok=false|compile error|zedqa\.lua missing)') { $failNow = $true }
                if ($line -match '\[ZeD\.QA\] bridge armed \(main menu') { $menu = $true }
                # (only after this window's own "run #" line: see Measure-Window)
                if ($ran -and (Test-DoneLine $line $Item.Tag $Item.End)) { $done = $true }
            }
            $scan = $len
        }
        if ($done -or $failNow -or $menu) { break }
        if (-not (Test-GameAlive)) { $gone = $true; break }
        $el = ((Get-Date) - $t0).TotalSeconds
        if (-not $responded -and -not $rebumped -and $el -ge 20) {
            # bump again only when the game has written nothing at all since the
            # bump; a game that is logging but slow gets no second bump (it would
            # run the script twice)
            if ($len -le $from) {
                $Res.Go.Add((Invoke-Bump)); $rebumped = $true
                $Res.Notes.Add("no console line at all within 20 s of the bump: bumped again")
            } elseif (-not $waitNoted) {
                $waitNoted = $true
                $Res.Notes.Add("no '[ZeD.QA] run #' within 20 s, but the game was logging: not bumped again")
            }
        }
        if ((Get-Date) -ge $deadline) { $timedOut = $true; break }
    }
    $Res.Seconds = [int][math]::Round(((Get-Date) - $t0).TotalSeconds)
    # the 3 s between scripts: trailing lines and screenshots belong to this one
    if (-not $gone) { Start-Sleep -Seconds 3 }
    $Res.To = Update-Log
    $v = Measure-Window (Get-LogText $Res.From $Res.To) $Item.Tag $Item.End $Item.Expect @($Item.Others)
    $Res.Lines = @(Compress-Lines $v.Lines)
    $printed = @(Get-ShotPrefixes ((@($v.Lines) | Where-Object { $_ -match '\.png' }) -join "`n") -Printed)
    $Res.Shots = @(Get-Shots (@($Item.Prefixes) + $printed) $t0)
    $lost = $false
    if ($gone) { $Res.Abort = "the game closed during this script"; $lost = $true }
    elseif ($v.MainMenu) { $Res.Abort = "the game dropped to the main menu during this script"; $lost = $true }
    elseif ($timedOut -and -not $v.Done) { $Res.Abort = "no DONE within $($Item.Timeout) s; the script may still be running in the game" }
    elseif ($v.Paused) { $Res.Abort = $PausedAbort }
    if ($v.OkFalse) { $Res.Notes.Add("the bridge reported ok=false / a compile error") }
    if ($v.Exceptions -gt 0) { $Res.Notes.Add("$($v.Exceptions) Java exception(s) in the log") }
    if ($v.Expected -gt 0) { $Res.Notes.Add("$($v.Expected) expected exception(s) ignored (expect=)") }
    if ($v.ErrLines -gt 0) { $Res.Notes.Add("$($v.ErrLines) ERR line(s)") }
    if ($v.Verdict) { $Res.Notes.Add("its own checks failed (VERDICT FAIL)") }
    # (Nov 18 2026, the director: a test that checks nothing must never come back) in the release test every script
    # but the prelude and the kit prints PASS / FAIL lines; one that prints none fails as "checks nothing"
    # (Dec 22 2026, p5-S2: by the script's tag, not by the manifest's file name: whole_run.py --rt and the partial
    # manifests run the same scripts under other names)
    $noChecks = (($Item.Tag -cmatch '^rt_' -or ($Manifest -match 'release_test' -and $Item.Tag -notin @('pre', 'rtk'))) -and $v.Checks -eq 0 -and $v.Done)
    if ($noChecks) { $Res.Notes.Add("checks nothing: no PASS or FAIL line (the release test needs real checks)") }
    if ($v.Skips -gt 0) { $Res.Notes.Add("$($v.Skips) check(s) skipped"); $Res.Skips = $v.Skips }
    if ($handN -gt 0) {
        $Res.Notes.Add("a hand was on the mouse or the keyboard in $handN second(s) of it, the last at $($handAt.ToString('HH:mm:ss')): the game took that as play")
        $script:Hands.Add("$($Item.Tag) ($handN s, last $($handAt.ToString('HH:mm:ss')))")
    }
    if ($v.Runs -gt 1) { $Res.Notes.Add("the script ran twice (re-bump)") }
    foreach ($lt in $v.Late.Keys) { $Res.Notes.Add("late output from $lt ($($v.Late[$lt]) line(s), not counted)") }
    if (-not $v.Done -and -not $timedOut) { $Res.Notes.Add("no DONE") }
    if ($Res.Abort) { $Res.Notes.Add($Res.Abort) }
    $Res.Status = $(if ($v.OkFalse -or $v.Exceptions -gt 0 -or $lost -or $v.Verdict -or $noChecks) { "FAIL" }
        elseif (-not $v.Done) { "TIMEOUT" }
        elseif ($v.ErrLines -gt 0 -or $v.Runs -gt 1) { "WARN" }
        else { "PASS" })
}

# (Dec 22 2026, QA's bug hunt) What is alive in the game's memory after a full clean-up, by the JDK's jcmd (Lua's tables and
# functions are Java objects here). One line for the report, "" when there is no JDK on this PC. The game stands still for a
# second or two, so it is asked between two rounds only.
$Jcmd = @(Get-ChildItem "$env:ProgramFiles\Java\*\bin\jcmd.exe" -ErrorAction SilentlyContinue | Select-Object -Last 1 -ExpandProperty FullName)[0]
$script:Heap = New-Object System.Collections.Generic.List[psobject]
function Measure-Heap([int]$Round) {
    $g = Get-Process -Name ProjectZomboid64 -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $Jcmd -or -not $g) { Add-Note "memory after round $Round`: not counted ($(if ($g) { 'no jcmd.exe on this PC' } else { 'no game' }))"; return }
    $t = (& $Jcmd $g.Id GC.class_histogram 2>&1 | Out-String)
    $n = { param([string]$cls) $m = [regex]::Match($t, '(?m)^\s*\d+:\s+(\d+)\s+(\d+)\s+' + [regex]::Escape($cls) + '(\s|$)'); if ($m.Success) { [long]$m.Groups[1].Value } else { 0 } }
    $all = [regex]::Match($t, '(?m)^Total\s+(\d+)\s+(\d+)')
    if (-not $all.Success) { Add-Note "memory after round $Round`: not counted ($((($t -split '\r?\n') | Where-Object { $_.Trim() } | Select-Object -Last 1)))"; return }
    $script:Heap.Add([pscustomobject]@{ Round = $Round; MB = [math]::Round([long]$all.Groups[2].Value / 1MB); Tables = (& $n "se.krka.kahlua.j2se.KahluaTableImpl"); Functions = (& $n "se.krka.kahlua.vm.LuaClosure"); Elements = (& $n "zombie.ui.UIElement"); Textures = (& $n "zombie.core.textures.Texture") })
    [IO.File]::WriteAllText(($Report -replace '\.md$', "_heap$Round.txt"), $t)
}

# A result back to "not run", for the prelude's second try.
function Reset-Result($Res) {
    $Res.Status = "SKIP"; $Res.Seconds = 0; $Res.Abort = $null
    $Res.Notes.Clear(); $Res.Lines = @(); $Res.Shots = @(); $Res.Skips = 0
}

# ============================================================================
# The report
# ============================================================================
function Get-Counts($Results) {
    $c = @{ PASS = 0; WARN = 0; FAIL = 0; TIMEOUT = 0; SKIP = 0 }
    foreach ($r in $Results) { $c[$r.Status] = $c[$r.Status] + 1 }
    return $c
}

# The one stdout line: "<pass>/<total> pass, <warn> warn, <fail> fail, <timeout> timeout[, <n> not run] -> <report>"
# (scripts not run count in the total, so the line adds up; the report names them).
function Get-SummaryLine($Results, [string]$Path) {
    $c = Get-Counts $Results
    $skip = $(if ($c.SKIP -gt 0) { ", $($c.SKIP) not run" } else { "" })
    return "$($c.PASS)/$(@($Results).Count) pass, $($c.WARN) warn, $($c.FAIL) fail, $($c.TIMEOUT) timeout$skip -> $Path"
}

function ConvertTo-Cell([string]$s) { return ($s -replace '\|', '\|' -replace '\r?\n', ' ') }

# ERROR entries of this launch outside every script window, once each with a count.
function Get-OutsideErrors($Results) {
    $wins = @($Results | Where-Object { $null -ne $_.From -and $null -ne $_.To } | Sort-Object From)
    $segments = New-Object System.Collections.Generic.List[string]
    $pos = 0
    foreach ($w in $wins) {
        if ($w.From -gt $pos) { $segments.Add((Get-LogText $pos $w.From)) }
        if ($w.To -gt $pos) { $pos = $w.To }
    }
    $segments.Add((Get-LogText $pos))
    $seen = [ordered]@{}
    foreach ($seg in $segments) {
        foreach ($e in (Split-Entries $seg)) {
            if ($e.Head -notmatch '^(\[[^\]]*\]\s*)?ERROR\s*:' -or (Test-StackDump $e.Head)) { continue }
            $key = (Get-Display $e.Head) -replace '^\[[^\]]*\]\s*', '' -replace 'f:\d+', 'f:N'
            $d = @(Get-ErrorDetail $e 1)
            if ($d.Count -gt 0) { $key += "  :: " + $d[0] }
            if ($seen.Contains($key)) { $seen[$key] = $seen[$key] + 1 } else { $seen[$key] = 1 }
        }
    }
    return $seen
}

# (Dec 22 2026, QA's bug hunt p2-B4: a ZeD file that threw while the game loaded left the run at "0 fail".) A Lua error of
# ZeD's own (its add-ons' too) that falls in no script's window is one FAIL row of its own.
function Add-OutsideRow($Results) {
    if (@($Results | Where-Object { $_.Tag -eq 'outside' }).Count) { return }
    $own = [ordered]@{}
    $all = Get-OutsideErrors $Results
    foreach ($k in $all.Keys) { if ($k -match 'MOD:ZeD' -and $k -match 'Exception thrown') { $own[$k] = $all[$k] } }
    if ($own.Count -eq 0) { return }
    $n = 0; foreach ($v in $own.Values) { $n += $v }
    $Results.Add([pscustomobject]@{
        Script = "(outside the scripts)"; Tag = "outside"; Status = "FAIL"; Seconds = 0; Started = $null
        From = $null; To = $null; Go = (New-Object System.Collections.Generic.List[long]); Skips = 0
        Notes = (New-Object System.Collections.Generic.List[string]); Lines = @($own.Keys | ForEach-Object { "{0,5}x {1}" -f $own[$_], $_ }); Shots = @(); Abort = $null
    })
    $Results[$Results.Count - 1].Notes.Add("$n Lua error(s) of ZeD's own outside every script (loading, the main menu, between two scripts)")
}

function Write-Report($Results, [string]$Path, $Info) {
    $sb = New-Object System.Text.StringBuilder
    function Add([string]$s = "") { [void]$sb.AppendLine($s) }
    $c = Get-Counts $Results
    $total = @($Results).Count
    $logText = $script:ConsoleLog.ToString()
    $build = [regex]::Match($logText, 'version=(\S+\s+\S+)\s+demo=')
    $buildText = $(if ($build.Success) { $build.Groups[1].Value } else { $v = Read-Text $VersionTxt; if ($v) { ($v -split "`n")[0].Trim() + " (version.txt)" } else { "unknown" } })
    $modVer = "unknown"
    $mi = Read-Text $ModInfo
    if ($mi -and $mi -match '(?m)^modversion=(.+)$') { $modVer = $Matches[1].Trim() }
    $finished = $(if ($Info.Finished) { $Info.Finished } else { Get-Date })
    $dur = $finished - $Info.Started

    Add "# ZeD-UI regression - $($Info.Started.ToString('yyyy-MM-dd HH:mm')) - $($Info.ModeText)"
    Add ""
    Add "| | |"
    Add "|---|---|"
    Add "| Started | $($Info.Started.ToString('yyyy-MM-dd HH:mm:ss')) |"
    Add "| Finished | $($finished.ToString('yyyy-MM-dd HH:mm:ss')) ($([math]::Floor($dur.TotalMinutes)) min $($dur.Seconds) s)$(if (-not $Info.Finished) { ' - still running' }) |"
    Add "| Mode | $(ConvertTo-Cell $Info.ModeText) |"
    Add "| Display | $(ConvertTo-Cell $Info.Display) |"
    Add "| Game build | $(ConvertTo-Cell $buildText) |"
    Add "| Mod version | $(ConvertTo-Cell $modVer) |"
    Add "| Save | Saves/Sandbox/ZeD-QA |"
    Add "| Manifest | $(ConvertTo-Cell $Info.Manifest) ($total scripts) |"
    Add "| Result | **$($c.PASS)/$total pass**, $($c.WARN) warn, $($c.FAIL) fail, $($c.TIMEOUT) timeout$(if ($c.SKIP) { ", $($c.SKIP) not run" }) |"
    $skipped = 0; foreach ($r in $Results) { $skipped += [int]$r.Skips }
    if ($skipped -gt 0) { Add "| Checks skipped | $skipped (the scripts' SKIP lines say why) |" }
    if ($script:GoNumbers.Count -gt 0) { Add "| Go numbers | $($script:GoNumbers[0]) to $($script:GoNumbers[$script:GoNumbers.Count - 1]) |" }
    Add ""
    Add "Screenshots are in ``$($env:USERPROFILE.Replace('\','/'))/Zomboid/Screenshots`` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. ""(expect ...)"" prints are shown, not checked."
    Add ""
    if ($script:RunNotes.Count -gt 0) {
        Add "## Run notes"
        Add ""
        foreach ($n in $script:RunNotes) { Add "- $n" }
        Add ""
    }
    if ($script:Heap.Count) {
        Add "## In memory after each round"
        Add ""
        Add "What is alive after a full clean-up, at the same point of each round. A number that goes on growing from the second round on is something never let go; the whole counts by kind are beside this report (_heap<round>.txt)."
        Add ""
        Add "| Round | MB | Lua tables | Lua functions | Screen elements | Textures |"
        Add "|---:|---:|---:|---:|---:|---:|"
        foreach ($h in $script:Heap) { Add "| $($h.Round) | $($h.MB) | $($h.Tables) | $($h.Functions) | $($h.Elements) | $($h.Textures) |" }
        Add ""
    }
    Add "## Results"
    Add ""
    Add "| # | Script | Tag | Status | Seconds | Screenshots | Notes |"
    Add "|---:|---|---|---|---:|---|---|"
    $i = 0
    foreach ($r in $Results) {
        $i++
        $st = $(if ($r.Status -in @("FAIL", "TIMEOUT")) { "**$($r.Status)**" } else { $r.Status })
        $shots = $(if (@($r.Shots).Count) { (@($r.Shots) -join ", ") } else { "" })
        $sec = $(if ($r.Status -eq "SKIP") { "" } else { "$($r.Seconds)" })
        Add "| $i | $(ConvertTo-Cell $r.Script) | $(ConvertTo-Cell $r.Tag) | $st | $sec | $(ConvertTo-Cell $shots) | $(ConvertTo-Cell (@($r.Notes) -join '; ')) |"
    }
    Add ""
    Add "## Scripts"
    $i = 0
    foreach ($r in $Results) {
        $i++
        Add ""
        $sec = $(if ($r.Status -eq "SKIP") { "not run" } else { "$($r.Seconds) s" })
        Add "### $i. $($r.Script) (``ZEDQA $($r.Tag)``) - $($r.Status), $sec"
        Add ""
        if (@($r.Go).Count) { Add "- go $((@($r.Go)) -join ', ')$(if ($r.Started) { ' at ' + $r.Started.ToString('HH:mm:ss') })" }
        foreach ($n in $r.Notes) { Add "- $n" }
        if (@($r.Shots).Count) { Add "- screenshots: $(@($r.Shots) -join ', ')" }
        if (@($r.Lines).Count) {
            Add ""
            Add '```text'
            foreach ($l in $r.Lines) { Add $l }
            Add '```'
        }
    }
    Add ""
    Add "## Console errors outside scripts"
    Add ""
    if ($logText.Length -eq 0) { Add "(console.txt was never read: the game did not start)" }
    else {
        $out = Get-OutsideErrors $Results
        if ($out.Count -eq 0) { Add "None." }
        else {
            Add "ERROR lines from launch to quit that fall in no script's window, once each (count first)."
            Add ""
            Add '```text'
            $k = 0
            foreach ($key in $out.Keys) {
                $k++
                if ($k -gt 300) { Add "... ($($out.Count - 300) more kinds)"; break }
                Add ("{0,5}x {1}" -f $out[$key], $key)
            }
            Add '```'
        }
    }
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Write-Text $Path $sb.ToString()
}

# Dot-sourced (". .\zedqa_run.ps1"): the functions only, nothing runs.
if ($MyInvocation.InvocationName -eq '.') { return }

# ============================================================================
# Main
# ============================================================================
try { $items = Read-Manifest $Manifest }
catch { Write-Output "zedqa_run: not starting: $($_.Exception.Message)"; exit 2 }

# (Nov 18 2026, the director: an intake when something is added or removed) the release test runs only while its
# ledger is whole: rt_coverage.ps1 checks FEATURE_MAP.md against the code and release_test.txt (a gap, a removed
# feature still listed, a new file with no row); the game is not started while it fails.
# (Dec 22 2026, p5-S2: the whole test under another name counts too: whole_run.py --rt's whole.txt had no gate)
$IsRelease = ($Manifest -match 'release_test') -or (@($items | Where-Object { $_.Tag -cmatch '^rt_' }).Count -ge 12)
# (Dec 22 2026, p2-S1: and the checks that need no game, on the copy of the mod this run loads: a file the game's compiler
# does not take stops there and ZeD goes on without it. Nothing ran them before)
if ($IsRelease -and -not $Check) {
    $py = "$($env:USERPROFILE)\Documents\ComfyUI\.venv\Scripts\python.exe"
    if (-not (Test-Path -LiteralPath $py)) { $py = "py" }
    $st = @(& $py -I (Join-Path $QaDir "static_checks.py") --root (Split-Path -Parent (Split-Path -Parent $ModInfo)) 2>&1)
    $stCode = $LASTEXITCODE
    Write-Output ($st | Select-Object -Last 1)
    if ($stCode -ne 0) {
        $st | Select-Object -SkipLast 1 | Where-Object { "$_" -notmatch '^ok ' } | Select-Object -First 30 | ForEach-Object { Write-Output "  $_" }
        Write-Output "zedqa_run: not starting: the checks that need no game fail (ZeDUI/tools/qa/static_checks.py lists them)"
        exit 2
    }
    $cov = & pwsh -NoProfile -File (Join-Path $QaDir "rt_coverage.ps1") 2>&1
    $covCode = $LASTEXITCODE
    Write-Output ($cov | Select-Object -Last 1)
    if ($covCode -ne 0) {
        $cov | Where-Object { $_ -match '^FAIL' } | Select-Object -First 20 | ForEach-Object { Write-Output "  $_" }
        Write-Output "zedqa_run: not starting: the release test's ledger has problems (pwsh -File ZeDUI/tools/qa/rt_coverage.ps1 lists them)"
        exit 2
    }
}

if ($Check) {
    Write-Host "Manifest $Manifest : $($items.Count) scripts"
    $k = 0
    foreach ($it in $items) {
        $k++
        $extra = @()
        if ($it.Inferred -and $it.Inferred -ne $it.Tag) { $extra += "script says '$($it.Inferred)'" }
        if ($it.Timeout -ne $TimeoutSec) { $extra += "timeout=$($it.Timeout)" }
        if ($it.End) { $extra += "end=$($it.End)" }
        if ($it.Expect) { $extra += "expect=$($it.Expect)" }
        Write-Host ("{0,3}. {1,-40} {2,-8} {3}" -f $k, $it.Rel, $it.Tag, ($extra -join "  "))
    }
    $listed = @($items | ForEach-Object { $_.Name.ToLowerInvariant() })
    $manText = (Get-Content -LiteralPath $Manifest -Raw)
    $missing = @(Get-ChildItem -LiteralPath $QaDir -File -Filter "*.lua" |
        Where-Object { $_.Name -match '^(zedqa_|suite_)' -and $listed -notcontains $_.Name.ToLowerInvariant() } |
        Where-Object { $manText -notmatch [regex]::Escape($_.Name) } | ForEach-Object { $_.Name })
    if ($missing.Count -and (Split-Path -Leaf $Manifest) -eq "regression.txt") { Write-Host "Not in the manifest and not named in its comments: $($missing -join ', ')" }
    else { Write-Host "Every zedqa_*.lua / suite_*.lua here is either listed or named in a comment." }
    exit 0
}

# the list again for each further round, in the same game
$once = $items.Count
if ($Rounds -gt 1) {
    $all = New-Object System.Collections.Generic.List[psobject]
    for ($r = 1; $r -le $Rounds; $r++) { foreach ($it in $items) { $c = $it.PSObject.Copy(); if ($r -gt 1) { $c.Rel = "$($it.Rel) (round $r)" }; $all.Add($c) } }
    $items = $all
}

# refuse to start: a Workshop staging copy of ZeD-UI would shadow the dev mod (checked before the lock is read or written)
$staged = @(Get-ChildItem -Path "$($env:USERPROFILE.Replace('\','/'))/Zomboid/Workshop/*/Contents/mods/*/42/mod.info", "$($env:USERPROFILE.Replace('\','/'))/Zomboid/Workshop/*/Contents/mods/*/common/mod.info", "$($env:USERPROFILE.Replace('\','/'))/Zomboid/Workshop/*/Contents/mods/*/mod.info" -ErrorAction SilentlyContinue |
    Where-Object { Select-String -LiteralPath $_.FullName -Pattern '^\s*id=ZeD_UI\s*$' -Quiet -ErrorAction SilentlyContinue } |
    ForEach-Object { $_.FullName -replace '[\\/]mods[\\/].*$', '' } | Select-Object -Unique)
if ($env:ZEDQA_ZDIR) { $staged = @() }   # (a separate game folder never reads the real Workshop folder)
# (Dec 4 2026, QA: nor does a -nosteam game, which every launch here is with ZEDQA_NOSTEAM set: with the 1.0.18 stage in
# Workshop/ZeD-GUI-Unstable, that day's -nosteam runs loaded Zomboid/mods/ZeD-UI/42 (console.txt) and ran its QA
# bridge, which the stage leaves out)
if ($env:ZEDQA_NOSTEAM -and -not $StagedCopy) { $staged = @() }
if ($staged.Count -gt 0 -and $StagedCopy) {
    # -StagedCopy (release_check.ps1 -Staged): run against the staged copy on purpose; it needs the bridge put in for the run
    foreach ($folder in $staged) {
        if (-not (Test-Path (Join-Path $folder "mods/ZeD-UI/42/media/lua/client/ZeD/QABridge.lua"))) { Write-Output "-StagedCopy: $folder has no QA bridge (copy 42/media/lua/client/ZeD/QABridge.lua in for the run, take it out after)"; exit 3 }
        Write-Output "-StagedCopy: running against the staged copy at $folder"
    }
}
elseif ($staged.Count -gt 0) {
    foreach ($folder in $staged) { Write-Output "A Workshop staging copy of ZeD-UI is at $folder; the game would load it instead of the dev mod. Remove its Contents folder (stage it again right before an upload)." }
    exit 3
}

# refuse to start: the shared game
$lock = Get-LockState
if ($lock -match '^busy') { Write-Output "zedqa_run: not starting: $LockFile says busy (another session holds the game)"; exit 2 }
if (Test-GameRunning) { Write-Output "zedqa_run: not starting: ProjectZomboid64.exe is running"; exit 2 }
if (-not (Test-Path -LiteralPath $GameExe)) { Write-Output "zedqa_run: not starting: $GameExe not found"; exit 2 }

$started = Get-Date
# the report's name carries the window size when it is not the 1080p window (windowed1280x800)
$ModeTag = $Mode
if ($Mode -eq "windowed" -and ($Width -ne 1920 -or $Height -ne 1080)) { $ModeTag = "windowed${Width}x${Height}" }
if (-not $Report) { $Report = Join-Path $ReportDir ("{0}_{1}.md" -f $started.ToString("yyyy-MM-dd_HHmm"), $ModeTag) }
# (Nov 12 2026) a bare name (no folder) goes to the report folder, dated, as a .md: it used to land in the current folder
# (the repo root, for the callers that passed "release_check") with no scrub. Every report is a .md in a folder.
if ($Report -notlike "*.md") { $Report += ".md" }
if (-not [System.IO.Path]::IsPathRooted($Report) -and -not ($Report.Contains("\") -or $Report.Contains("/"))) { $Report = Join-Path $ReportDir ("{0}_{1}" -f $started.ToString("yyyy-MM-dd"), $Report) }
$Report = [System.IO.Path]::GetFullPath($Report)
# the director's ModOptions.ini kept aside lives in the game's Lua folder, never beside the report (the repo tree)
$KeepIni = Join-Path $LuaDir "zedqa_modoptions_keep.ini"
$info = [pscustomobject]@{
    Started = $started; Finished = $null; Manifest = $Manifest
    ModeText = $(if ($Mode -eq "windowed") { "windowed (${Width}x${Height} window)" } else { "fullscreen4k (3840x2160 fullscreen)" })
    Display = "not launched"
}
$results = New-Object System.Collections.Generic.List[psobject]
foreach ($it in $items) {
    $results.Add([pscustomobject]@{
        Script = $it.Rel; Tag = $it.Tag; Status = "SKIP"; Seconds = 0; Started = $null
        From = $null; To = $null; Go = (New-Object System.Collections.Generic.List[long]); Skips = 0
        Notes = (New-Object System.Collections.Generic.List[string]); Lines = @(); Shots = @(); Abort = $null
    })
}

$held = Enter-Lock "zedqa_run.ps1"
if ($held) { Write-Output "zedqa_run: not starting: $LockFile says $held"; exit 2 }
function Stop-Early([string]$Why) { Exit-Lock "zedqa_run.ps1"; Write-Output "zedqa_run: not starting: $Why"; exit 2 }
if (Test-LockMine "zedqa_run.ps1") { Restore-Left }   # (what a killed run left changed, this script's or another's; not what the script that calls this one has just prepared)
# the save to continue: the test save, or -ShotSave's; the one the player would continue comes back after the run
if (-not $Mp) {
    $save = $(if ($ShotSave) { $ShotSave } else { "ZeD-QA" })
    if (($ShotSave -and $ShotSave -notmatch '^ZeD-Shots-[A-Za-z]+$') -or -not (Test-Path -LiteralPath (Join-Path $ZomboidDir "Saves\Sandbox\$save"))) { Stop-Early "no save Saves/Sandbox/$save" }
    Save-Kept $LatestSave
    [IO.File]::WriteAllText($LatestSave, "$save`r`nSandbox`r`n")
}
Write-Host "zedqa_run: $($items.Count) scripts, $Mode; report $Report"
try {
    Save-ModStore
    # (Nov 19 2026, QA: the keyboard map checks change the director's key file, Zomboid/Lua/keysB42.ini. Every run
    # keeps its bytes and writes them back at the end, so line endings and all come back exact. ZEDQA_KEEPKEYS=1 skips
    # that, for kbmap_run.ps1's restart pair, which carries one key across two launches and restores it itself.)
    $script:KeysIni = Join-Path $LuaDir "keysB42.ini"
    if (-not $env:ZEDQA_KEEPKEYS) { Save-Kept $script:KeysIni }
    # (the same for the tour's word, Zomboid/Lua/ZeD_tutorial.txt: rt_tour starts and stops the tour, and Stop writes
    # "0"; the file comes back as it was, or goes again when there was none)
    $script:TutFile = Join-Path $LuaDir "ZeD_tutorial.txt"
    Save-Kept $script:TutFile
    Reset-ZeDSettings $Mode $KeepIni
    Set-FontSize
    Set-Quiet
    if ($Mode -eq "windowed") { Start-GameWindowed } else { Start-Game4K }
    $opt = Read-Text $OptionsIni
    if ($opt) { $info.Display = ((([regex]::Matches($opt, '(?m)^(fullScreen|width|height|fontSize)=\S+')) | ForEach-Object { $_.Value }) -join " ") }
    # the prelude runs inside Wait-BridgeInGame (a paused game gets another click)
    $preludeFirst = ($items[0].Name -ieq "zedqa_prelude.lua")
    if ($preludeFirst) { Wait-BridgeInGame $items[0] $results[0] } else { Wait-BridgeInGame }
    for ($i = 0; $i -lt $items.Count; $i++) {
        $it = $items[$i]; $res = $results[$i]
        Write-Host ("[{0}/{1}] {2} ({3}) ..." -f ($i + 1), $items.Count, $it.Rel, $it.Tag) -NoNewline
        if (-not ($i -eq 0 -and $preludeFirst)) { Invoke-QaScript $it $res }
        Write-Host " $($res.Status) $($res.Seconds) s$(if ($res.Notes.Count) { ' - ' + ($res.Notes -join '; ') })"
        if ($Rounds -gt 1 -and -not $res.Abort -and ($i + 1) % $once -eq 0) { Measure-Heap (($i + 1) / $once) }
        try { Write-Report $results $Report $info } catch { }
        if ($res.Abort) {
            for ($j = $i + 1; $j -lt $items.Count; $j++) { $results[$j].Notes.Add("not run: $($res.Abort)") }
            Add-Note "stopped after $($it.Rel): $($res.Abort)"
            break
        }
        # (the 3 s between scripts are inside Invoke-QaScript, so they count to the script before)
    }
}
catch {
    Add-Note "runner stopped: $($_.Exception.Message) (zedqa_run.ps1 line $($_.InvocationInfo.ScriptLineNumber))"
    foreach ($r in $results) { if ($r.Status -eq "SKIP" -and $r.Notes.Count -eq 0) { $r.Notes.Add("not run: the runner stopped") } }
}
finally {
    try {
        # (only a game this run started: one that came up in the moment between the check and here is somebody else's)
        if ($script:Launched) {
            if ($KeepOpen) {
                Add-Note "-KeepOpen: the game was left running$(if ($Mode -eq 'windowed') { '; run pzrestorewin.ps1 after closing it' })"
            } else {
                Add-Note ("quit: " + (Stop-Game))
            }
            $null = Update-Log
        }
        if ($Mode -eq "windowed" -and $script:Launched -and -not $KeepOpen) {
            if (Test-GameRunning) { Add-Note "options.ini is still the 1080p window: run pzrestorewin.ps1 once the game has closed" }
            else {
                Invoke-PutBack "the fullscreen options" {
                    $global:LASTEXITCODE = 0
                    $out = (& $RestoreWin 2>&1 | Out-String).Trim()
                    Add-Note "pzrestorewin.ps1: $($out -replace '\s*\r?\n\s*', ' / ')"
                }
            }
        }
        if (-not $KeepOpen) {
            Invoke-PutBack "the font size" { Restore-FontSize }
            Invoke-PutBack "the volumes" { Restore-Quiet }
            $leave = $env:ZEDQA_LEAVE -and $env:ZEDQA_ZDIR   # (the first start of two in a folder made for them)
            if ($leave) { Remove-Item -LiteralPath $KeepIni -Force -ErrorAction SilentlyContinue; Remove-Kept; Add-Note "ZEDQA_LEAVE: the settings, the keys and the mods' files stay as this start left them, for the next one" }
            else { Invoke-PutBack "ModOptions.ini" { Restore-ZeDSettings $KeepIni } }
            if ($leave) { }
            elseif (-not (Test-GameRunning)) {
                Restore-ModStore
                if (-not $env:ZEDQA_KEEPKEYS -and $script:KeysIni) { Invoke-PutBack "keysB42.ini" { Restore-Kept $script:KeysIni } }
                if ($script:TutFile) { Invoke-PutBack "ZeD_tutorial.txt" { Restore-Kept $script:TutFile } }
            }
            else { Add-Note "the game is still running: the key file, the tour's word and mod_storage come back at the start of the next run (Lua/zedqa_keep_*)" }
        }
        else {
            Add-Note "-KeepOpen: options.ini still has the run's fontSize=$PinFontSize and its volumes at 0 (Lua/zedqa_fontsize_was.txt and zedqa_volumes_was.txt hold the director's; the next run puts them back)"
            Add-Note "-KeepOpen: ZeD settings are still the test's; the director's file is $KeepIni"
        }
        $info.Finished = Get-Date
        Add-OutsideRow $results
        if ($script:Hands.Count) { Add-Note "a hand was on the mouse or the keyboard, with the game in front, during: $($script:Hands -join ', '); a FAIL in one of these may be that hand's" }
        if ($IsRelease -and $script:Launched) {
            # (p5-B2: the ledger's gate proves that a row's words stand in a check; this says how many of those checks ran)
            $said = [IO.Path]::GetTempFileName()
            try {
                [IO.File]::WriteAllText($said, $script:ConsoleLog.ToString())
                Add-Note "$(& pwsh -NoProfile -File (Join-Path $QaDir "rt_coverage.ps1") -Ran $said 2>&1 | Select-Object -Last 1)"
            }
            catch { Add-Note "the ledger's count of the checks that ran could not be made: $($_.Exception.Message)" }
            finally { Remove-Item -LiteralPath $said -Force -ErrorAction SilentlyContinue }
        }
        Write-Report $results $Report $info
    }
    catch { Write-Warning "zedqa_run: the end of the run failed: $($_.Exception.Message)" }
    finally {
        if (-not $Mp) { Invoke-PutBack "latestSave.ini" { Restore-Kept $LatestSave } }
        Exit-Lock "zedqa_run.ps1"
    }
}

Write-Output (Get-SummaryLine $results $Report)
$cnt = Get-Counts $results
if ($cnt.FAIL -gt 0 -or $cnt.TIMEOUT -gt 0 -or $cnt.SKIP -gt 0) { exit 1 }
# (Dec 22 2026, p2-B2: before an upload a WARN is a no as well: "all PASS" is the rule, and only the words said so)
if ($cnt.WARN -gt 0 -and ($IsRelease -or $Manifest -match 'release_check')) { exit 1 }
exit 0
