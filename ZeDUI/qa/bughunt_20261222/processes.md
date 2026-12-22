# Release tools, tests and the runner

Look an id up here from ../CHECK_bughunt_20261222.md. Line numbers are 1.2.3 (1e0345559) unless a line says main (1.1.7, 5bde798e6). "The reader" is the first look; what stands here is the second look.

### p1-B1 `send_page.py unstable` hides the public Unstable item (main's `send_unstable.py` too)
  CONFIRMED  grade A  lines: both (send_page.py), main only (send_unstable.py)
- Where: ZeDUI/tools/release/send_page.py:29 (same file on both lines); main: ZeDUI/tools/release/send_unstable.py:34.
  v12's send_unstable.py:36 is already `"0"`.
- Case: `py send_page.py unstable 1.2.3 --go` builds `("visibility", "3")` at line 49 from line 29 and sends it with
  the page; 3 is Unlisted, so the public Unstable item leaves Workshop searches. Nothing between line 25 and line 51
  looks at the value. main's `send_unstable.py` writes the same row with a whole build. I looked for a guard and found
  none; main: STATE.md:65-67 names the fault itself.
  It has very likely fired once already: `%TEMP%/zed_release_1_0/unstable_page.vdf` (visibility 3) was written
  Dec 17 12:54, and SteamCMD's `workshop_log.txt` records "Upload finished for workshop item 3824968485 : OK" at
  12:54:28. Six minutes later a file no tool writes, `unstable_page_public.vdf` (visibility 0), went up (13:00:10).
  So the item was Unlisted for about six minutes and was put right by hand; the tool was left as it was. (Read from
  file times and the log, not seen on Steam.)
- Proof without Steam: `py send_page.py unstable 1.2.3` with no `--go`; the printed line must read "visibility 0" and
  the row in `%TEMP%/zed_release_1_0/unstable_page.vdf` must read `"visibility"		"0"`. On main, a run of
  `send_unstable.py` with no `--go` must stop with the new message.
- Fix: send_page.py:29 `item, vis = "3824968485", "0"` on both lines, and its header line 3 ("Unstable stays
  Unlisted" to "Unstable is Public"). On main, first line after the imports of send_unstable.py:
  `raise SystemExit("STOP: Unstable ships from bridges-12 (Zomboid/wt/v12), not from main")`.

### p1-B2 The written stable steps put a 1.1.x build on the Unstable item
  CONFIRMED  grade A  lines: main (the page of steps is the same on both; the harm runs through main's tool)
- Where: main: DEVELOPING.md:247-248, 260-262, 267-268; main: ZeDUI/tools/release/send_unstable.py:23-35.
- Case: followed as written for a stable build from the main checkout: step 3 stages main into
  `Workshop/ZeD-GUI-Unstable`, step 4 says "Send Unstable the same way". main's `send_unstable.py` has one test
  (line 24, the `42` folder exists), then sends the 1.1.x files to 3824968485 titled `ZeD-GUI [UNSTABLE] [v1.1.x]`,
  with main's page file (1,184 bytes, still "Build 42.22: Yes | Build 42.23 RC: Yes" and "the same as the stable
  version, for now"; the 1.2 page on bridges-12 is 2,858 bytes) and visibility 3. Four wrongs in one send: the 1.2
  build replaced by 1.1.x, the title, the page, and the item hidden. Step 3's wording is "when Unstable gets the same
  build", so it needs someone to take that branch of the page; nothing in code stops them.
- Proof without Steam: read the rewritten page; on main `py send_unstable.py x 1.1.8` (no `--go`) stops with the
  message from B1's fix.
- Fix: B1's stop line on main covers the tool. In DEVELOPING.md cut "Since Dec 5 every stable build also goes to the
  Unstable item under the same number" (247-248), the bracket in step 3 (261-262) and "Send Unstable the same way"
  (267-268), and say that Unstable is staged and sent from the bridges-12 checkout.

### p1-B3 Nothing ties a staged folder or a page file to the branch it came from
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/release/stage_workshop.ps1:92, 101-109; send_stable.py:30-37, 49; send_unstable.py:23-27;
  release_1_0.py:34-38.
- Case: no tool reads a branch name or HEAD, and the two halves of a send come from different places: the files from
  a fixed folder under the home folder (`R.WS`, send_unstable.py:23), the page, cover and tool code from whichever
  checkout the tool is started in (`REPO` from `__file__`). Two traces that nothing stops:
  1. The main checkout staged into `ZeD-GUI-Unstable` (DEVELOPING.md step 3 says to), then v12's `send_unstable.py
     changenote_unstable_1.2.4.txt 1.2.4 --go`: line 24 passes (`mods/ZeD-UI/42` is there), no version test exists
     (B7), and 1.1.x files go up as `[v1.2.4]` with the 1.2 page.
  2. v12's `send_stable.py` on a good main stage: I ran its two swaps and its byte count by hand on v12's
     `description_1.0_v4.bbcode`: the "Build 42.23 RC" row is found once, the Version row once, 7,925 bytes of 7,940,
     no double quote. Every check passes and the live stable page goes back to "Build 42.22: Yes | Build 42.23 RC:
     Yes" (main: STATE.md:67-68 marks this file as a leftover).
  One correction to the reader: part (a) as written (v12's stage script with `-ItemFolder ZeD-GUI`, then
  `send_stable.py`) is stopped today at send_stable.py:31, because that stage lands in `mods/v12` (B8). It opens the
  moment B8 is fixed, so fix B8 and B3 together. Part (c), the default `-ItemFolder ZeD-UI`, ends in a loud "nothing
  staged" unless an old stage was left behind: grade C on its own.
- Proof without Steam: stage for real from the main checkout into `ZeD-GUI-Unstable` (local files only), run v12's
  `send_unstable.py` with no `--go`: it must stop and name the branch. Run v12's `send_stable.py` with no `--go`: it
  must stop on "this checkout is bridges-12". Remove `Contents` after.
- Fix: as the reader says. Last step of stage_workshop.ps1: write `stage.json` beside `Contents` (branch from
  `git rev-parse --abbrev-ref HEAD`, commit, dirty count, version, file count). One helper in release_1_0.py,
  `require_stage(content, branch, version)`, called by both send tools: stop unless the stamp's branch is the wanted
  one (`main` for stable, `bridges-12` for Unstable), dirty is 0, the version matches, and
  `git -C REPO rev-parse --abbrev-ref HEAD` gives the same branch. Make `-ItemFolder` mandatory with
  `[ValidateSet('ZeD-GUI','ZeD-GUI-Unstable')]`.

### p1-B5 Every send that carries a page overwrites the live page without looking at it
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/release/send_stable.py:49-63; send_unstable.py:27 and 33-38 (v12), 27 and 32-35 (main);
  send_page.py:30-49; send_page_stable.py:15-23.
- Case: every one of these puts a `description` row built from the saved file into the item file and sends it. No
  release tool reads the live page first: the only read of Steam's record in the folder is `verify`
  (release_1_0.py:373-375), after the fact. So a line the director changed on Steam since the saved file was last
  brought in is replaced without a word. v12's `--keep-page` (line 33) is the only way to leave the page, it is off
  by default, and it is in no usage line and not in DEVELOPING.md; main's `send_unstable.py` and `send_stable.py`
  have no such switch. Today's Unstable send carried a page (`unstable_build.vdf`, Dec 22 08:36, has a description
  row). What protects the page now is a habit, not code.
- Proof without Steam: put the compare in one function that takes the live text as an argument; feed it the saved
  page with one line changed and run the send tool with no `--go`: it must stop and print that line. Feed it the
  saved page unchanged: the plan prints as before. (The real fetch is a read of Steam's public record, not a send;
  the test does not need it.)
- Fix: `live_page(item_id)` in release_1_0.py from lines 370-375, and `check_live(item_id, page)` that normalizes
  line ends, drops the game's foot lines and the Version line, and stops with the differing lines unless
  `--page-reviewed` is given. Call it from the four tools before `vdf()`. In `send_unstable.py` make keeping the page
  the default (`--send-page` to send it) and name the switch in the usage lines.

### p1-B6 `retitle.py` renames the stable item to "ZeD-GUI [STABLE] [v1.0]"
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/release/retitle.py:21-27; main: DEVELOPING.md:299-300; retitle_stable.py:2-3.
- Case: `py retitle.py 1.2.3 --go` writes `retitle_stable.vdf` with `("title", "ZeD-GUI [STABLE] [v1.0]")` for
  3848838351 (line 23) and sends it first (line 27): the director's "ZeD-GUI - UI Overhaul" is gone. The version
  typed is only used for the Unstable title, so nothing about the run looks like it touches stable, and
  DEVELOPING.md:299-300 offers the tool as the way to change titles. No guard. `retitle_stable.py`'s header says the
  tool is unused because "it would set the Unstable item public", which is no reason now. A plan-only run also
  overwrites `retitle_stable.vdf`, the same file name `retitle_stable.py` uses, with the old title (harmless until
  sent, since each tool rewrites its file first).
- Proof without Steam: after the cut, `py retitle.py 1.2.3` (no `--go`) prints one line, for 3824968485 only, and
  lists one item file. If deleted: grep the tools and DEVELOPING.md for `retitle.py`.
- Fix: delete retitle.py (v12's `send_unstable.py` sets the Unstable title on every send) and the sentence in
  DEVELOPING.md; or drop lines 21 and 23 and send `[b]` alone. Correct retitle_stable.py's header.

### p1-B10 Superseded tools that should go: two can still change live items (make_vdf.py uploads nothing)
  CONFIRMED in part  grade A  lines: both
- Where: ZeDUI/tools/release/release_1_0.py:486-501 (`steam-golive`), 104-107 (`placeholders`);
  set_preview_gif.ps1:64, 68-73, 77, 89-96; make_vdf.py:22-33; release_1_0.py:294-300, 461-483 (`steam-final`).
- Case, what holds:
  - `py release_1_0.py steam-golive --go` needs nothing staged. Both ids are found
    (`Workshop/ZeD-GUI/workshop.txt` and `Workshop/ZeD-Loadouts/workshop.txt` are on disk), the Unstable page is
    filled, `placeholders()` does not know the word `UNSTABLE_VERSION` (its pattern, line 105, has only the ZEDGUI
    and LOADOUTS words), so line 493 passes and `golive_beta` goes up: title `ZeD-GUI [UNSTABLE]` (the version
    gone) and a page that reads "Version: UNSTABLE_VERSION". One command, a live retitle and page overwrite: A.
  - `set_preview_gif.ps1 -SteamUser <account>`: the item is read from `Workshop/ZeD-UI/workshop.txt`, which holds
    3824968485; the picture defaults to the stable cover; the item file (89-96) has no visibility row. The project's
    own record of Nov 30 (release_1_0.py:473-474) is that such a file flips visibility. That it would hide the
    Unstable item rests on that record; I could not test it.
- What does not hold as written:
  - `make_vdf.py` cannot be run for any current build: line 22 reads `tester_description_<version>.bbcode`, and the
    newest one in either commit is 0.3.0-beta21c, so any version since 1.0 ends in FileNotFoundError before a file is
    written. It also uploads nothing itself. Dead weight, not a live risk: C.
  - `steam-final --go` setting an item Hidden needs a missing workshop.txt; all three are on disk and read
    `visibility=public`, and the command stops at line 470 unless all three folders are staged (Multi-Slot's is
    not). Not live today.
- Proof without Steam: `py release_1_0.py steam-golive` and `steam-final` with no `--go` must stop with "1.0 release
  day only" and write no item file; `stage` and `ids` the same. The two deleted files are gone and nothing names
  them (grep).
- Fix: first line of `cmd_stage`, `cmd_ids`, `cmd_steam_final` and `cmd_steam_golive`:
  `raise SystemExit("STOP: 1.0 release day only (Nov 30 2026)")`. Delete set_preview_gif.ps1 and make_vdf.py (the
  message at release_1_0.py:148 and DEVELOPING.md:173-177 name them).

### p2-B2 A script's own FAIL line outside the kit only makes WARN, and WARN exits 0: the three deep runs go on in the wrong setup when the setup did not take
  CONFIRMED  grade A  lines: both
- Where: zedqa_run.ps1:850, 853, 991, 1346; zedqa_cfg_large.lua, zedqa_cfg_hicon_large.lua, zedqa_cfg_light_lite.lua
- Case: proven above. Only the words "VERDICT FAIL" fail a script. A FAIL line from a script without the kit scores WARN and the run exits 0. It is common: 297 saved reports have 0 fail, 0 timeout, nothing skipped, and a script FAIL line in them (for example 2026-12-05_1021_smoke_4k.md, 8/12 pass, 4 warn). It covers zedqa_release_check.lua, whose "RESULT FAIL" is also only a WARN.
- Limits: the summary line does say "n warn", so a reader who insists on "all PASS" (RELEASE_TEST.md:53) sees it; only the exit code and "0 fail" mislead. The three cfg scripts have never failed (19 runs in the reports, all PASS), so the "deep run in the wrong setup" case is possible, not seen. The kit scripts of release_test.txt are not affected.
- Game check: not needed.
- Fix: in the cfg scripts and zedqa_release_check.lua print "VERDICT FAIL n" before DONE. In the runner, for a release_test or release_check manifest, let WARN exit 1. Do not turn every WARN into FAIL for all manifests: many old probes print FAIL on purpose.

### p2-B3 whole_run.py --rt runs the 1.2 line's release test with both release gates off, with main's test scripts, and drops the result code (v12 only)
  CONFIRMED  grade A (exit code) and B (gates)  lines: 1.2 only
- Where: collections/whole_run.py:45, 157-166, 242-244, 257-259, 276-277, 297; zedqa_run.ps1:184, 507, 525, 983, 1148
- Case, each part checked:
  - The name: --rt writes the manifest as ZomboidWhole/qa/whole.txt and passes that path. Lines 983 and 1148 test `$Manifest -match 'release_test'`, so both are off. Nothing else in the path contains the words. Confirmed.
  - Main's scripts: QA (line 45) is the main checkout, and the runner's $QaDir (184) is a fixed path to the main checkout, so every relative rt_*.lua line comes from there. The mod itself is git archive REF from the worktree. Confirmed. Today all rt_*.lua, rt_kit.lua, zedqa_prelude.lua and release_test.txt are identical on the two lines, so no wrong result yet.
  - The exit code: subprocess.run's result is not kept and main() returns None. A failed release test ends 0. Confirmed and happening: the saved 00_rt report and rt123_4k_c.log read "15/16 pass, 1 fail". The last 14 log lines are printed, so a person reading them does see the fail.
  - What the skipped ledger gate would have said: I ran rt_coverage.ps1 (it only reads) on both hunt copies; 0 problems each. The gate being off has hidden nothing yet.
- Game check: not needed.
- Fix: the reader's fix does not work as written. rt_coverage.ps1 finds the code and FEATURE_MAP.md from its own folder, so a copy in ZomboidWhole/qa looks in the wrong place, and $QaDir = $PSScriptRoot would make the staged runner look for rt_*.lua beside itself. Instead, in whole_run.py: with --rt first run REPO/ZeDUI/tools/qa/rt_coverage.ps1 and stop if it is not 0; set QA for the kit, manifest and scripts to REPO's folder and patch the staged runner's $QaDir line to it (as the other text patches do); keep `r = subprocess.run(...)` and end with sys.exit(r.returncode) after the finally. For the "checks nothing" rule write the manifest as release_test_whole.txt and patch line 1148 out of the staged runner.

### p2-B4 A Lua error outside a script's window never fails a run: a file that fails to load at startup still gives exit 0
  CONFIRMED  grade A  lines: both
- Where: zedqa_run.ps1:1021-1041, 1111-1130, 1346
- Case: proven above, and it has happened: 2026-12-11_1754_fullscreen4k.md reads "2/2 pass, 0 warn, 0 fail" while its outside list holds "Lua((MOD:ZeD-GUI)).ZeD_MainMenuServer.lua> Exception thrown :: attempted index of non-table", a ZeD file that threw at load. 2026-12-09_rack_on_4k.md is another (3/3 pass, ZeD's "finish" threw). No saved release test report has one. The rt scripts' own getLuaDebuggerErrorCount checks compare with a count taken when the script starts, so they do not see it either. A load error in a file whose feature a check touches would still fail that check.
- Game check: one run could show it: put `error("x")` at the end of a spare ZeD file in a copy and run a two-line manifest; exit 0. Not needed.
- Fix: count outside entries whose head matches `MOD:ZeD` and "Exception thrown", add one FAIL row for them. Not the reader's "any for release_test": every clean run has about 13 kinds of the game's own ERROR lines there (fonts, fluid names, room ids), and older ones list "Exception thrown" for missing ZeD-UI AnimSets folders, so matching on "ZeD-UI" or on any error would fail every run.

### p2-B6 The second-client and server tools stop whatever process now holds a saved id
  CONFIRMED (one part refuted)  grade A  lines: both
- Where: mp_client2.ps1:24, 26-33 (also 48-52, 68); mp_server.ps1:34-40, 48
- Case, exactly what is checked before the stop: that client.pid exists, and that some process with that number exists (`Get-Process -Id`). Nothing else: no name, path, command line or start time. After up to 60 s of waiting it runs Stop-Process -Force. So yes, it can be a program of the user's, any one, unsaved work included. mp_server asks that the name starts with "java", which "javaw" also meets, so another Java program (a Java game or editor) can be stopped.
- What it takes: a client.pid left behind (the second game crashed or was closed by hand, or the batch was killed, and nobody ran -Stop) and Windows giving that number to something else. No client.pid or server.pid is on this PC now, so nothing is at risk today. Also with a stale file: -Click brings that program to the front and clicks its middle (48-52), and -Start says "already running" and exits 0 (68).
- Refuted part: "the quit script sits in the shared Lua folder, so the first client quits instead". Without -Main, $Lua is zedqa_p2\Lua (line 16), the second client's own folder.
- Game check: not showable in one run.
- Fix: write the id and `$proc.StartTime.Ticks`; count it as ours only when ProcessName is ProjectZomboid64 (java for the server) and the start time matches; delete the file otherwise.

### p2-B8 What a run changes is remembered only in the runner's memory: a killed run leaves the font size, keys, tour word, mod files and latestSave.ini changed, and the next run then records the changed values as the director's
  CONFIRMED  grade A  lines: both
- Where: zedqa_run.ps1:311-334, 1210-1218, 1253-1260, 1289-1339; zedqa_menu_mods_run.ps1:37, 49-51, 85, 127-129, 154
- Case: all originals named are in script variables only. Killed run:
  - fontSize stays at the run's pin, and the next run takes that as the director's line (315) and puts it back for good. Confirmed.
  - latestSave.ini: only with -ShotSave (1211). A plain run never writes it. Confirmed for -ShotSave; the next plain run refuses to start.
  - keysB42.ini and ZeD_tutorial.txt: left changed only if the kill falls while a test has them changed.
  - mods/default.txt, the real mod list: overwritten at zedqa_menu_mods_run.ps1:85, original in $keepDefault only. Confirmed. zedqa_off_run.ps1:87 also rewrites it with the original in memory only; zedqa_modload_run.ps1:66 keeps a copy on disk first.
- Worse than the reader says: no kill is needed for the mod list. If the game takes more than about two minutes to quit, line 127 prints "NOT put back", the original is dropped when the script ends, and line 154 still frees the lock, so the next run records the test list as his.
- Also confirmed: Read-T gives "" on a failed read, and 129 then writes an empty default.txt. The exit at 1218 after 1211 is real but needs the game's exe to be missing (C). One throw in 1289-1336 skips the later put-backs.
- Already safe against a kill: ModOptions.ini and the volumes in zedqa_run.ps1 (keep files), and the four window lines. ModOptions.ini is not safe in zedqa_menu_mods_run.ps1 (memory only, 50 and 88).
- Weight: the director has said he has no settings to protect; it still meets the grade.
- Game check: not needed.
- Fix: write each original to a zedqa_keep_* file before the change; at the start of every run restore from any still there; one try per put-back; in the menu runner stop when default.txt can't be read.

### p2-B9 Wrapper scripts return 0 whatever the runner returned
  CONFIRMED  grade A  lines: both (whole_run.py 1.2 only)
- Where: stage_branch_run.ps1:69-75; zedqa_mods_run.ps1:55-67; release_check.ps1:17-29; mp_client2.ps1:55-66
- Case: rebuilt the three wrapper shapes with an inner script that prints "2 fail" and ends `exit 1` (hunt/run/p2/v2_a, v2_b, v2_c.ps1); each outer `pwsh -File` ended 0. release_check.ps1 prints "no report in ..." and still ends 0. mp_client2 -Run prints TIMEOUT and exits 0, and with no -Tag its pattern is "ZEDQA  DONE" (two spaces), which nothing prints.
- Fix: keep `$code = $LASTEXITCODE` right after the call and end with `exit $code`; release_check.ps1 also exits 1 on no report or a FAIL line; mp_client2 -Run exits 1 on TIMEOUT or a closed client, and -Tag is required with -Run.

### p3-B1 The standing "nearbyLootKey" FAIL is the script's own: it looks for a key option's row the wrong way
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_system.lua:271-283 (H.setupRow; the match is line 277), used by the check at 546-600 (line 591 adds the id).
- Case: `nearbyLootKey` is ZeD's only key option (42/media/lua/client/ZeD/Settings.lua:273, `opts:addKeyBind`; type "keybind" per the game's client/PZAPI/ModOptions.lua:183). The game builds its row in client/OptionScreens/MainOptions.lua:2957-2991: it makes an ISLabel and an ISButton `btn`, sets `option.element = btn` at 2976 and then overwrites it at 2991 with `option.element = keyTextElement`, a plain table `{ txt, keyCode, defaultKeyCode, altCode, btn, shift, ctrl, left, isModBind }`. So `o.element` is not a control. The mod's page reader makes the row from the button (42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua:208, `control = c.el`, kind "key" at 217), and buildSetup matches it by the button (ZeD_MainMenuOptionGroups.lua:514, `opt.element.btn == r.control`), copies it (copyRow keeps `control`) and places it in the Windows group (201, in Full). The script's line 277 compares `r.control == el` with `el` the key entry table: never equal. The zedIds pass (279-281) finds nothing (the row is not merged). H.setupRow returns nil, the option enters the loop because a table is truthy (584), `rows` is counted, and 591 `not (r and r.control)` adds "nearbyLootKey". Run 123 line 2091: `FAIL ZeD setup: ... | 7 groups, 45 rows, wrong: nearbyLootKey`, then `VERDICT FAIL 1`; it is the script's only FAIL. Nothing stops it. After the fix the second half of 591 also holds: `r.labelKey` is "UI_ZeD_Settings_NearbyLootKey" (Settings.lua:1020) and EN/UI.json:2743 has its text. Same in main (main's ZeD_MainMenuOptionGroups.lua:514 and Settings.lua:273 are the same lines). Grade A because the standing FAIL makes rt_sys read FAIL on every run, so a second, real FAIL in that script changes only "VERDICT FAIL 1" to "2" and the table row reads the same.
- Game check: one run of release_test.txt (or rt_menus_sys_only.txt). Fixed, the line reads `ZEDQA rt_sys PASS ZeD setup: every group has its heading and a named row for each of its options | 7 groups, 45 rows` (the same 45 rows: the row was counted before, only called wrong), the script ends `ZEDQA rt_sys VERDICT PASS <n>` and the table's row 16 reads PASS with no "its own checks failed" note.
- Fix: the reader's one-liner is right in substance. Exact lines, replacing rt_system.lua:277 (`    for _, r in ipairs(rows) do if r.control == el then return r end end`):
```lua
    -- (a key option's element is the game's key entry, a plain table whose button is the row's control: the game's
    -- MainOptions.lua "keybind"; matched as ZeD_MainMenuOptionGroups' buildSetup matches it)
    local btn = (o.type == "keybind" and type(el) == "table") and el.btn or nil
    for _, r in ipairs(rows) do if r.control == el or (btn ~= nil and r.control == btn) then return r end end
```
  (`btn ~= nil` is there so a heading row, which has no control, can never match a key entry without a button; the reader's form `el.btn == r.control` would match the first heading row in that case.) Second edit, same check, line 573: `local LITE_ROWS = { watchPlace = true, nearbyLoot = true, nearbyLootKey = true }`. Read, not run: the mod hides every `fullOnly` row in Lite (ZeD_MainMenuOptionGroups.lua:607) and three rows carry it (nearbyLoot, nearbyLootKey at 201, watchPlace at 204), so in release_test_light_lite.txt the script would call both Nearby rows wrong. Keep the check.

### p3-B2 A missing ZeD feature becomes a SKIP, and nothing counts skips
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:50 and 80-82; ZeDUI/tools/qa/zedqa_run.ps1:853 and 980-990; skip sites rt_hud.lua:416-419, 1963-1966, 2017, 2187-2190, rt_system.lua:1373.
- Case: Q.skip only adds to `Q.skips`, printed in the "end:" line; the verdict is `VERDICT PASS n` whatever the count, and the runner reads only `VERDICT FAIL`, exceptions, a lost game and "no PASS or FAIL line". With `ZeD.HudFade` nil: the kit's hold is skipped (rt_kit.lua:217 guards), rt_hud.lua:1037 and 1043 return, 2187 prints one SKIP, and every fade step returns on `S.hfSkip`; the module list at 92-93 does not name HudFade; rt_hud ends VERDICT PASS. Same shape for `_G._zedPromptKeys` (1963), `Z.ErrorBox` (416, with a reason that blames ISUIHandler) and `Z.MiniMapOff` (2017, reason blames the game). Run 123 printed 31 SKIP lines over the 16 scripts and no line of the table shows one.
- Game check: in one run, before rt_hud, set `ZeD.HudFade = nil` from the console (or a one-line script in the manifest before it): rt_hud still ends `VERDICT PASS`. Fixed, it ends `VERDICT FAIL` with "every HUD module is loaded" failing.
- Fix: add `Z.HudFade and Z.ErrorBox and Z.MiniMapOff and Z.Balloon and Z.Pins and Z.PausedLook` to the list at rt_hud.lua:92; at 416, 1963 and 2187 use `Q.check(false, ...)` when it is ZeD's own table or hook that is missing (keep Q.skip for the game's part); at 2017 skip only when `mm` is nil. In rt_kit.lua:82 print `"VERDICT PASS " .. Q.pass .. ((Q.skips > 0) and (" (" .. Q.skips .. " skipped)") or "")` (the runner matches only `VERDICT FAIL`; welcome_run.ps1:101 matches `: VERDICT PASS`, still true) and have the runner put the skip count in the table's notes.

### p3-B8 Fallbacks that go around the input path and still let the check pass
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_cards.lua:727-740, 1262-1268, 1618-1624.
- Case: (a) when the wait at 727 finds no "PRI" stop, S.armA is false, so H.queueA presses nothing (265, 271), and 738 writes `w._equipSelected = "PRI"` itself; the check at 748 then passes on what the script set. (b) with no "cc:<idx>" hit zone, 1267 and 1623 call ContainerControls.press directly, and "the gears button opens ZeD's laundry card" (1276) passes for a button no pointer could press. Only a NOTE line is printed, scored by nothing. Neither NOTE fired in run 123, so today's PASS lines are honest; the fault is what a later break would do.
- Game check: not showable in one run without removing the stop or the zone.
- Fix: before each fallback add `Q.check(false, "the Equip tab has a primary hand stop")` and `Q.check(false, "laundry: the gears button has a hit zone")` (and the dishwasher's twin), then go on with the fallback; for (b) better still, make the wait at 1254 and 1610 also wait for the zone.

### p3-B10 Checks that vanish without a line when their condition is off
  CONFIRMED  grade A  lines: both
- Where: rt_cards.lua:1015, 1134, 1278; rt_system.lua:1433; also rt_hud.lua:528, 767, 1033 and rt_system.lua:429, 1220 (those five are C).
- Case: the card sites are the A part. The wait at 1006-1009 needs `e.t.d ~= nil`, but its callback ignores `ok`: the check at 1012 passes on the card's id and object alone, and `if d then` drops "reads its fuel and condition" and "says it is off" without a line when the card's data never came. Same at 1124-1134 (fire) and 1270-1278 (laundry). A card that opens with no readings passes. rt_system.lua:1433 drops the safe mode Messages check when `MS.wouldKeep` is missing. The rt_hud.lua:1599 and 1607 returns follow a failed check, so they are fine.
- Game check: not showable in one run without breaking a card's reader.
- Fix: at the three card sites `if not Q.check(ok and d ~= nil, "<card>: the card has its readings") then ... end` before the `if d`; at 1433 an else with `Q.check(false, "Messages.wouldKeep is there")`; at 429 and 1220 an else with Q.skip.

### p4-B1 The controller's moves are checked on one list only, so a skipped stop anywhere else passes
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_pad.lua:159-165 is the only check of which stop a D-pad step lands on (Down then Up on the
  bag list's first two rows). The other sends check less or nothing: rt_pad.lua:220 (the card follows wherever it
  lands), 659-660, 783, 849 (no landing read), rt_inventory.lua:1118-1127 (lands on some other row), and one the
  reader did not count, rt_pad.lua:1250-1254 (the game's own ISDPadWheels.onDisplayDown: "the index changed").
  No rt_ script calls Focus.previewMove or Focus.flatElements (grep over rt_*.lua and release_test.txt: 0);
  rt_menus.lua's onJoypadDir* calls are on the context menu, not a window.
- Case: Craft open on a recipe, the pad on the card's first row, Down. FocusManager.lua:2885 dispatchJoypadDir runs
  _handleSpatialNav (1989); if its pick lands three rows down, nothing in the 16 scripts reads that zone's landing,
  so rt_pad and rt_windows both end VERDICT PASS. I looked for a guard and found none: the tab walk
  (rt_windows.lua:311-359) checks active tab, card width, title and error count only.
- The reader's list of what dispatch cannot reach also holds: the window's own stubs (Organisms.lua:2011-2048,
  Focus.padTarget at FocusManager.lua:669) are never in the path. The helper below has `stub = true` for that.
- Game check: paste the helper into rt_kit.lua after RT.padDown (line 142) and add the three calls under it. One run
  of rt_pad.lua then prints, per call, two lines: "PASS focus: the bag's rows: D-pad down lands on every stop of
  charMainInv in turn | 15 of 15 stops in 14 moves, ended: left for charCtl" and the same for up. On the recipe card
  the known miss must show as "FAIL Craft: the recipe card: D-pad down lands on every stop of worldTabContent in
  turn | ... 3 never landed on: worldTabContent|craft:slotAlt:...; passed over: ... to ... past ..." until the mod is
  fixed, then PASS. If that line is PASS before any fix, the list given in `only` does not name the skipped rows:
  dump Focus.flatElements(RT.ww()) on the card and correct it.
- Fix: the helper, as it would be pasted. How it was checked: syntax and behavior in LuaJIT against a stand-in focus
  manager fed with six of the pad maps recorded on Oct 29 (Zomboid/Lua/zqa_pm_run_*.json): a clean list passes
  (15 of 15 both ways), a Down made to jump from row 3 to row 7 fails with "3 never landed on" and "passed over",
  an Up made to jump fails the Up line only, a view that keeps two presses (pad scroll) does not end the walk, a
  1,171 row list is judged as far as 40 presses got, and the focus index is put back. It was not run in Kahlua or
  in the game; every name it calls was read in the source: Focus.flatElements (2868, gives zone, ei, id, x, y, w,
  h, el), Focus.focusWhere (1075, pred(e, ei), clears _navLast), Focus.getFocusedZone / getFocusedElement
  (720, 727), Focus.getFocusedWindow / claimFocus (644, 590), el.scrollView, el.scrollFixed, el.onDpadDir, w._navLast,
  w._focusIdx, w._focusRing[i].focusedElementIdx (the put-back is the one zedqa_padmap.lua:114-136 uses).
  A copy of the same text: (QA scratch) p4sim\padwalk.lua
- One thing the brief's wording cannot do as written, so the helper has an option for it: "every stop of the zone"
  from one Down walk only holds for a zone with one column. On the recorded maps the default (no `only`) passes on
  5 of 33 zones and fails on 28 because stops sit side by side (Skills: two columns, 32 of 60 reached; the lists:
  the header's view button). So the default stays as the brief says (every stop Focus.flatElements gives), and a
  caller names the column with `only`, or passes `loose = true` for a sweep with no list, where only a stop passed
  over fails. The passed-over rule gave 0 false fails on all recorded zones, and the item-row lists passed on all.

```lua
-- ===================================================================== the pad: one zone walked Down, then Up
-- RT.padWalk(Q, w, zone, opts) queues one wait that walks the D-pad through one zone of window w: from the first
-- stop Down until the focus stops changing, then Up until it stops again, each press through RT.padDir
-- (FocusManager's own dispatch, the move a real press runs). Two checks, Down and Up. Each fails when a stop on
-- the list was never landed on, was landed on out of its turn (top to bottom going Down, the same backwards going
-- Up), or when a press passed over a stop lying between the stop it left and the stop it landed on.
--   w     the window, or a function giving it when the walk starts (RT.cw, RT.ww)
--   zone  the zone's name as FocusManager has it ("charMainInv", "charTabContent", "worldTabContent", ...)
--   opts  only(s)        which of the zone's stops are on the list (s.el is the stop itself, s.id its id);
--                        default: every stop Focus.flatElements gives for the zone. A zone with stops side by
--                        side needs it (one Down walk takes one column): name the column's rows.
--         first(el, ei)  the stop to start from; default: the topmost stop on the list
--         loose = true   for a zone with stops side by side and no list given: the walk takes whatever column
--                        the first stop heads, and only a stop passed over fails (not one never landed on)
--         when()         asked when the walk's turn comes: false leaves the walk out, with no line (an empty
--                        tab slot, the Loot tab with no drawer)
--         label          the check's first words (a string, or a function giving one)
--         gap            drawn frames between presses (3); max: presses each way (60; a longer list is judged
--                        as far as the walk got); stub = true: press through the window's own onJoypadDirDown /
--                        onJoypadDirUp (ZeD_Window's stubs, Focus.padTarget in the path) and not RT.padDir
-- Call it while the queue is built (as Q.step), with the input mode held on the pad; the window must be open when
-- its turn comes. A press the view keeps (FocusManager's padScroll) is not the end: the walk goes on while the
-- focused stop's view moves. The focus and the last move are put back as found; the views' scroll is not.
local function padView(w, el)
    local v = el and el.scrollView
    if type(v) == "function" then
        local ok, r = pcall(v, w, el)
        v = ok and r or nil
    end
    if type(v) == "table" then return v end
    return nil
end
local function padKey(zone, id, ei)
    if id == nil then id = "#" .. tostring(ei) end
    return tostring(zone) .. "|" .. tostring(id)
end
-- where the pad is on w: the zone, the stop's key, how far the stop's view is scrolled, and whether the stop has
-- its own D-pad handler
local function padAt(F, w)
    local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
    if not (z and el) then return nil end
    local v = padView(w, el)
    return { zone = z.zone, key = padKey(z.zone, el.id, z.focusedElementIdx or 1), off = v and v.off or 0, own = el.onDpadDir ~= nil }
end
-- the zone's stops as Focus.flatElements has them, top to bottom. A row its view has scrolled out of sight counts
-- at the view's edge (FocusManager's own rule in _handleSpatialNav), so a foot fixed under a long list sorts after
-- the list's rows. vk: the view the stop scrolls with ("" for none, and for a stop fixed outside it).
local function padStops(F, w, zone)
    local out = {}
    for _, f in ipairs(F.flatElements(w)) do
        if f.zone == zone then
            local el = f.el
            local v = (el and not el.scrollFixed) and padView(w, el) or nil
            local a = f.y
            if v and type(el.y) == "number" then
                local top = (v.y or 0) + (f.y - el.y)
                a = math.max(top, math.min(f.y, top + (v.h or 0) - 0.01))
            end
            out[#out + 1] = { key = padKey(zone, f.id, f.ei), id = f.id, el = el, a = a, x = f.x, y = f.y, w = f.w or 0, h = f.h or 0,
                vk = v and tostring(v.key) or "" }
        end
    end
    table.sort(out, function(p, q)
        if p.a ~= q.a then return p.a < q.a end
        if p.y ~= q.y then return p.y < q.y end
        return p.x < q.x
    end)
    return out
end
function RT.padWalk(Q, w, zone, opts)
    opts = opts or {}
    local gap, cap = opts.gap or 3, opts.max or 60
    local st = { phase = "start", f = 0, n = 0, seq = { down = {}, up = {} }, ends = {}, over = { down = {}, up = {} }, capped = {} }
    local function sameKey(key) return function(e, ei) return padKey(zone, e.id, ei) == key end end
    local function press(W, dir)
        if not opts.stub then return RT.padDir(dir, W) end
        local fn = W[(dir == "down") and "onJoypadDirDown" or "onJoypadDirUp"]
        if not fn then return false end
        return pcall(fn, W, { player = RT.pn }) and true or false
    end
    -- the start: the window takes the pad, the list is read, the focus goes to the first stop. An error's words, or nil.
    local function begin(F)
        local W = w
        if type(W) == "function" then W = W() end
        if not (F and F.flatElements and F.focusWhere and W and W:isVisible()) then return "no window open, or no FocusManager" end
        st.W, st.idx0, st.nav0, st.el0 = W, W._focusIdx, W._navLast, {}
        for zi, z in ipairs(W._focusRing or {}) do st.el0[zi] = z.focusedElementIdx end
        if F.getFocusedWindow(RT.pn) ~= W then F.claimFocus(W) end
        if F.getFocusedWindow(RT.pn) ~= W then return "the window did not take the pad" end
        st.all, st.by, st.want, st.pos = padStops(F, W, zone), {}, {}, {}
        for _, s in ipairs(st.all) do
            if st.by[s.key] then return "two stops of the zone share the id " .. tostring(s.id) end
            st.by[s.key] = s
            if opts.only == nil or opts.only(s) then
                st.want[#st.want + 1] = s
                st.pos[s.key] = #st.want
            end
        end
        if #st.want == 0 then return "no stop to walk (" .. #st.all .. " in the zone)" end
        if not F.focusWhere(W, zone, opts.first or sameKey(st.want[1].key)) then return "the first stop could not be focused" end
        local at = padAt(F, W)
        if not (at and st.pos[at.key]) then return "the walk does not start on a stop of the list" end
        st.top, st.last, st.seen = st.pos[at.key], at, { [at.key] = true }
        st.seq.down[1] = at.key
        st.phase = "down"
        return nil
    end
    -- a stop lying wholly between the stop left and the stop landed on, in the left stop's column (stops that
    -- scroll together, or that do not scroll: their places at the start still say who lies between)
    local function passed(dir, fromKey, toKey)
        local a, c = st.by[fromKey], st.by[toKey]
        if not (a and c and a.vk == c.vk) then return nil end
        for _, b in ipairs(st.all) do
            if b ~= a and b ~= c and b.vk == a.vk and b.x < a.x + a.w and b.x + b.w > a.x then
                if dir == "down" and b.y >= a.y + a.h and b.y + b.h <= c.y then return b end
                if dir == "up" and b.y + b.h <= a.y and b.y >= c.y + c.h then return b end
            end
        end
        return nil
    end
    -- every gap frames: read where the last press landed, then press again. True when the walk is over.
    local function step(F)
        local W, dir = st.W, st.phase
        if st.pressed then
            st.pressed = false
            local at = padAt(F, W)
            local why = nil
            if not at then why = "the focus was lost"
            elseif at.zone ~= zone then why = "left for " .. tostring(at.zone)
            elseif at.key ~= st.last.key then
                if st.seen[at.key] then why = "came round to " .. at.key
                else
                    local b = passed(dir, st.last.key, at.key)
                    if b then st.over[dir][#st.over[dir] + 1] = st.last.key .. " to " .. at.key .. " past " .. b.key end
                    st.seen[at.key] = true
                    st.seq[dir][#st.seq[dir] + 1] = at.key
                    st.last = at
                end
            elseif at.off ~= st.last.off then st.last = at   -- (the view kept the press and scrolled: not the end)
            else why = st.last.own and "stayed (the stop has its own D-pad handler)" or "stayed" end
            if not why and st.n >= cap then why = "stopped after " .. cap .. " presses"; st.capped[dir] = true end
            if why then
                st.ends[dir] = why
                if not at or at.key ~= st.last.key then F.focusWhere(W, zone, sameKey(st.last.key)) end
                if dir == "up" then return true end
                st.phase, dir = "up", "up"
                st.seen, st.n = { [st.last.key] = true }, 0
                st.seq.up[1] = st.last.key
                W._navLast = nil   -- (each Up is the picker's own: no "back the way you came" from the last Down)
            end
        end
        st.n = st.n + 1
        if not press(W, dir) then st.err = "the D-pad " .. dir .. " press threw (or the window has no stub for it)"; return true end
        st.pressed = true
        return false
    end
    Q.waitFor(1, 2 * (cap + 2) * gap + 30, function()
        local F = RT.focus()
        if st.phase == "start" then
            if opts.when and not opts.when() then st.left = true; return true end
            local okB, e = pcall(begin, F)
            if not okB or e then st.err = tostring(e); return true end
            return false
        end
        st.f = st.f + 1
        if st.f < gap then return false end
        st.f = 0
        local okS, done = pcall(step, F)
        if not okS then st.err = tostring(done); return true end
        return done
    end, function(ok)
        if st.left then return end
        local W, lb = st.W, opts.label
        if type(lb) == "function" then lb = lb() end
        lb = tostring(lb or zone)
        if W then   -- the focus and the last move as found
            W._focusIdx, W._navLast = st.idx0, st.nav0
            for zi, z in ipairs(W._focusRing or {}) do if st.el0[zi] then z.focusedElementIdx = st.el0[zi] end end
        end
        if st.err or not ok then
            Q.check(false, lb .. ": the D-pad walk of " .. zone .. " ran", st.err or ("not over in its frames, " .. st.phase .. " press " .. st.n))
            return
        end
        -- far: the last stop of the list Down reached (Up starts there; a capped Down is judged that far)
        local far = st.top
        for _, k in ipairs(st.seq.down) do if st.pos[k] and st.pos[k] > far then far = st.pos[k] end end
        for _, dir in ipairs({ "down", "up" }) do
            local lo, hi = st.top, far
            if dir == "down" and not st.capped.down then hi = #st.want end
            if dir == "up" and st.capped.up then
                lo = far
                for _, k in ipairs(st.seq.up) do local p = st.pos[k]; if p and p >= st.top and p < lo then lo = p end end
            end
            local got, seen = {}, {}
            for _, k in ipairs(st.seq[dir]) do
                local p = st.pos[k]
                if p and p >= lo and p <= hi then got[#got + 1] = k; seen[k] = true end
            end
            local never, nNever, order, j = {}, 0, nil, 0
            for i = lo, hi do
                local k = st.want[(dir == "down") and i or (hi + lo - i)].key
                if not seen[k] then
                    nNever = nNever + 1
                    if nNever <= 6 then never[#never + 1] = k end
                else
                    j = j + 1
                    if not order and got[j] ~= k then order = tostring(got[j]) .. " came where " .. k .. " was next" end
                end
            end
            local bad = {}
            if opts.loose then nNever, order = 0, nil end   -- (no list to hold the walk to: only a stop passed over fails)
            if nNever > 0 then bad[#bad + 1] = nNever .. " never landed on: " .. table.concat(never, ", ") end
            if order then bad[#bad + 1] = "out of turn: " .. order end
            if #st.over[dir] > 0 then bad[#bad + 1] = "passed over: " .. table.concat(st.over[dir], "; ") end
            Q.check(#bad == 0, lb .. ": D-pad " .. dir .. (opts.loose and (" passes over no stop of " .. zone) or (" lands on every stop of " .. zone .. " in turn")),
                #got .. " of " .. (hi - lo + 1) .. " stops in " .. (#st.seq[dir] - 1) .. " moves, ended: " .. tostring(st.ends[dir])
                .. ((#bad > 0) and ("; " .. table.concat(bad, "; ")) or ""))
        end
    end)
end
```

  The calls (real names; the second list is from CraftingCore.lua:5498-5524, confirm it against a stop dump):

```lua
-- rt_pad.lua, after the step that ends at line 167 (the pair open on Loot, the mode held on the pad since line 126)
RT.padWalk(Q, RT.cw, "charMainInv", { label = "focus: the bag's rows",
    only = function(s) return s.el ~= nil and s.el.item ~= nil end })
-- the known miss: the World window on Craft with a recipe's card open, the mode held on the pad
RT.padWalk(Q, RT.ww, "worldTabContent", { label = "Craft: the recipe card",
    only = function(s) local k = s.el and s.el.craftKind; return k == "cardSection" or k == "slotAlt" end })
-- every tab, no list: in rt_windows.lua's tabWalk(k), after the waitFor that ends at line 359, with
-- ZeD.Input.Detector.setLockedMode("gamepad") held round the walk as rt_windows.lua:1185-1186 does
RT.padWalk(Q, function() return wOf(k) end, (k == "c") and "charTabContent" or "worldTabContent", { loose = true,
    when = function() return S.cur ~= nil and S.cur ~= "loot" end,
    label = function() return nameOf(k) .. " tab " .. tostring(S.cur) end })
```

### p4-B2 "On screen" measures whole windows only and passes when it saw nothing
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:165-211; 48 calls (inventory 5, media 20, windows 11, pad 12).
- Case: rt_pad.lua:267 `RT.bounds(Q, "the pad's item card")`. The card is drawn by ZeD.Balloon.draw into
  ZeD.InvTip's layer, `ISPanel:new(0, 0, 1, 1)` (ZeD_InvTip.lua:94): its Type is not ZeD's and it is 1 px, so
  rt_kit.lua:199-201 drops it twice. The check then measures the two windows and prints PASS "2 seen" with the card
  half off a 1280x800 screen. `#bad == 0` is also true with 0 seen. Nothing else in the four scripts measures a
  card, a balloon, the license card or a page inside a drawer. Whole windows, wheels, the reader and pop-outs are
  roots with a ZeD Type and are measured for real.
- Game check: after the fix, one run of rt_pad.lua at 1280x800 prints "PASS on screen (the pad's item card): ... |
  2 seen, named 812,96 372x410" (the card's own rectangle in the detail); today the detail is "2 seen" only. A named
  thing that is not up prints FAIL "nothing to measure".
- Fix: a third argument, a function giving the named thing's rectangle in screen px, checked with the roots and
  failed when it gives nothing:
```lua
function RT.bounds(Q, label, rect)
    ...
    local named = ""
    if rect then
        local okR, r = pcall(rect)
        if not (okR and type(r) == "table" and type(r.x) == "number") then bad[#bad + 1] = "nothing to measure"
        elseif r.x < -1 or r.y < -1 or r.x + r.w > W + 1 or r.y + r.h > H + 1 then bad[#bad + 1] = string.format("named %d,%d %dx%d", r.x, r.y, r.w, r.h)
        else named = string.format(", named %d,%d %dx%d", r.x, r.y, r.w, r.h) end
    end
    return Q.check(#bad == 0, ..., (#bad == 0) and (seen .. " seen" .. named) or table.concat(bad, "; "))
end
-- rt_pad.lua:267 (the balloon's box is screen px: Balloon.lua:785, B._slot at 689, B.up at 701)
RT.bounds(Q, "the pad's item card", function() local B = ZeD.Balloon; return B.up() and B._slot.box or nil end)
```
  For a page in a drawer the rectangle is the drawer panel's: `{ x = d:getAbsoluteX(), y = d:getAbsoluteY(),
  w = d:getWidth(), h = d:getHeight() }` with d = w._drawerPanel. Correct rt_kit.lua:8 to say what is measured.

### p4-B3 The Journal's "button is live" checks pass with the click handler broken
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_media.lua:1164-1171 (H.press), used at 1203, 1210, 1225, 1237, 1245; 1323-1326.
- Case: J.onClick (ZeD_JournalReaders.lua:1191-1218) returns true only on a hit. Make its hit test miss every zone
  (a wrong clip at 1212). H.press("write") at 1237: zone found, onClick false, line 1168 prints a note, 1169 calls
  z.fn() itself, 1170 returns true. "the quick note's Write button is live" passes, and the line is then written
  by the direct call, so 1239-1240 pass too. Same for the flyer's row (1203, 1208), Back (1210), the notebook's
  row (1225, 1229) and Open full (1245). 1323-1326 does it with togglePick. Nothing stops it: no check reads the
  note line.
- Game check: one run of rt_media.lua. Today a broken click handler shows only as "(write sat outside the page's
  view: pressed through its zone)" among PASS lines. After the fix the same run prints "FAIL the quick note's Write
  button is live".
- Fix: delete rt_media.lua:1168-1170 and end H.press with `return J.onClick(H.CW(), z.x + 2, z.y + 2) == true`;
  at 1323 put the result in a Q.check and drop the togglePick call. Where the 1280x800 run then fails because a
  zone really is under the fold, add one step before that press: `H.CW()._jr.scroll:setScrollPos(1)` (the page's
  own scroll, ZeD_JournalReaders.lua:67, 572) and two frames.

### p4-B4 Escape is never required to work
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_media.lua:224-231, 1406-1410, 1530-1533, 1585-1599.
- Case: the key hook never lands (Prompts.lua:187 returns early, or apply never reaches hookKeys at 259), so
  `_G._zedPromptKeys` is nil. H.escape (1407) returns false. Line 225 closes the face with ZeD.TwoWayFull.close,
  and 229 checks only that the face is gone: PASS "Escape puts the popped face away", with the truth in the detail.
  1532 turns the book's Escape into a skip, and S.escSkip then drops the whole Simple guide section (1586-1599)
  with no line at all. The script ends VERDICT PASS with Escape dead in the game. A narrow case (it needs the hook
  missing; a hook that is in place but does not close the face does fail 229).
- Game check: one run of rt_media.lua prints the new line "PASS ZeD's Escape handler is in place"; with the hook
  missing it prints FAIL there and at "Escape puts the popped face away".
- Fix: one check where the pop-out section starts: `Q.check(_G._zedPromptKeys == true and ToggleEscapeMenu ~= nil,
  "ZeD's Escape handler is in place")`; line 229: `Q.check(S.popEsc and ZeD.TwoWayFull.showing(pn) == nil and not
  H.pauseMenuUp(), ...)`; line 1532: `Q.check(false, "Escape closes the guide", ...)` in place of the skip.

### p4-B5 A skipped check never reaches the score
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:50, 80-82; ZeDUI/tools/qa/zedqa_run.ps1:980-992. 38 Q.skip sites (inventory 11,
  media 9, windows 6, pad 12).
- Case: rt_inventory.lua:603-604. The filter bar builds no category chip (the feature broken), H.zoneStarts gives
  nil, the script prints "SKIP Filter: a category chip (the bar shows no chip at this width)" and returns; the chip
  checks never run. Verdict "VERDICT PASS n". The runner fails a script on VERDICT FAIL, an exception, ok=false or no
  check at all (989), never on a SKIP line, and the report has no skip count. rt_windows.lua:1259 does the same for
  every wheel check when ZeD.DpadWheels or ZeD.QuickChords is missing. Most of the 38 are honest (no beard, one
  foraging focus); the fault is that an honest one and a broken feature look the same in the score.
- Game check: one run of any of the four scripts. Today: "end: 212 pass, 0 fail, 3 skipped" then "VERDICT PASS
  212". After the fix a skip that is not on the script's list prints "FAIL nothing skipped that is not on the
  script's list | <what>" and the verdict is FAIL; listed ones print as before and the verdict line carries the count.
- Fix (rt_kit.lua:50 and 82):
```lua
function Q.skip(what, why)
    Q.skips = Q.skips + 1
    Q.say("SKIP " .. tostring(what) .. " (" .. tostring(why) .. ")")
    local may = false
    for _, p in ipairs(Q.maySkip or {}) do if string.find(tostring(what), p, 1, true) == 1 then may = true end end
    if not may then Q.check(false, "nothing skipped that is not on the script's list (Q.maySkip)", tostring(what)) end
end
-- line 82
Q.say((Q.fail > 0 and ("VERDICT FAIL " .. Q.fail) or ("VERDICT PASS " .. Q.pass)) .. ", " .. Q.skips .. " skipped")
```
  Each script sets `Q.maySkip = { "Hair and beard: the part switch", ... }` (the start of each allowed skip's words).
  The runner's match on "VERDICT FAIL" (zedqa_run.ps1:853) still holds.

### p4-B7 Card width and resize cap checks that pass when nothing happened
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_windows.lua:193-207 (X.cardCheck) and 1100-1104.
- Case 1: a fault in the width rule gives every full-card tab the half card at 4K. cardCheck line 201 takes the
  first full-card tab's card ("half") as the window's, 202 passes each one after it as "the same card", and line
  345 accepts half or full. "Drawer widths per tab" passes with no tab at full width. Nothing reads whether the
  window is really holding the drawer in.
- Case 2: line 1098 drags past the cap; if X.drag throws (S.dragErr set at 1082) or moves nothing, the window is
  still the narrowed width from 1089, and 1103 `w:getWidth() <= cap + 1` passes. S.dragErr is read at 1094 only.
- Game check: one run of rt_windows.lua at 4K: each full-card tab's line reads "a full-card tab gets the full card
  (held in: false) | full"; at 1280x800 "(held in: true) | half". The resize line's detail shows the width grew.
- Fix: read the mod's own held-in answer. The World window has it: `ZeD_WorldWindow.heldIn(win, full)`
  (ZeD_WorldWindow.lua:2371). The Character window computes the same in a local (ZeD_CharacterWindow.lua:526-530):
  move those lines into `ZeD_CharacterWindow.heldIn(win, full)` and call it there. Then in cardCheck:
  `local held = ((k == "c") and ZeD_CharacterWindow or ZeD_WorldWindow).heldIn(w, T.px(480)); Q.check(card == (held
  and "half" or "full"), ...)`, and one line per window on the 4K run: `Q.check(not held, "at 4K the full card
  fits")`. Line 1103: `Q.check(S.dragErr == nil and w:getWidth() > S.rz.w0 - T.px(40) + 1 and w:getWidth() <= cap + 1, ...)`.

### p5-B1 Keyboard map: a changed key is not written to the game's key file on 42.23, and the test passes against the wrong file
  CONFIRMED  grade A  lines: both
- Answer, plainly: on 42.23 a key changed in ZeD's keyboard map is NOT kept after a restart. It works for the
  session only. The one way it survives is by accident: the player later changes something in Options and presses
  Apply in the same session (the game's saveKeys then writes its own list, which ZeD did update).
- Where: 42/media/lua/client/ZeD/ZeD_KeyboardMap.lua:177-194 (readLines, writeLines), :81-105 (modsOf, same reader),
  :244-267 (KM.setKey), :270-284 (KM.resetAll); 42/media/lua/shared/ZeD/GameCompat.lua:138-167 (C.fileReader,
  C.fileWriter); ZeDUI/tools/qa/rt_kbmap.lua:63-82 (H.readLines, H.writeLines), checks at :360, :574, :609.
  ZeD_KeyboardMap.lua and these helpers are identical on main.
- What the game does (projectzomboid.jar of Dec 14, 42.23.0, javap -c):
  - getFileWriter(name, ..) and getFileReader(name, ..) both start with LuaManager.legacyModStorage(), which takes
    the mod id of the nearest Lua frame and returns ModStorage.forMod(id); a caller with no mod id is refused
    ("only for mods ... the game's own Lua uses GameFile"). getModStorage() is ModStorage.resolve(), same object.
  - ModStorage.writer/appender -> open() -> file(name) = <cache dir>/mod_storage/<mod id, lower case>/<name>.
    There is no path from a mod's writer to Zomboid/Lua. So C.fileWriter("keysB42.ini") writes
    Zomboid/mod_storage/zed_ui/keysB42.ini on either branch of the helper.
  - ModStorage.reader -> existingFile(name): the mod_storage copy if it exists, else a renamed-from mod's copy,
    else the old file in Zomboid/Lua. So the first read comes from the real key file, and every read after the
    first write comes from ZeD's own copy.
  - The game's key file is GameFile.KEYS_B42 = LuaManager.getLuaCacheDir() + "keysB42.ini" = Zomboid/Lua/keysB42.ini.
    "keysB42.ini" appears in exactly one class of the whole jar (zombie/Lua/GameFile.class): no Java loads keys.
    The only loader is the game's Lua, MainOptions.loadKeys (MainOptions.lua:3442, reads GameFile.KEYS_B42:lines()
    at :3491-3498), called from MainOptions:create (:403) at every launch and from Back (:3653). The only writers
    are MainOptions:create's rewrite (:417) and MainOptions.saveKeys (:3668), called only from MainOptions:apply
    (:3709). Both use GameFile.KEYS_B42:writer().
  - The mod's other paths: getCore():addKeyBinding (KeyboardMap.lua:262, :277) sets the session only. syncOptions
    (:227-241) puts the key into MainOptions.keyText, which reaches the real file only when MainOptions:apply
    runs (ZeD_MainMenuOptions.lua:868, o:apply). No ZeD file names GameFile or saveKeys (grep of v12/42 and main/42).
    ZeD's Options Back with nothing changed calls MainOptions.loadKeys (ZeD_MainMenuOptions.lua:814; Discard at
    :832), which re-reads the real file and undoes the key in the same session.
- Case: the player opens the keyboard map, clicks the Toggle Music box, presses K (37). KM.setKey: addKeyBinding
  (works now), writeLines -> mod_storage/zed_ui/keysB42.ini gets "Toggle Music=key:37", keyText gets 37. The player
  quits. Next launch: MainOptions:create -> loadKeys reads Zomboid/Lua/keysB42.ini, which still says key:0 -> the
  key is gone. The header's promise at :10-12 ("so it holds after a restart") is false on 42.23.
- Why the test passes: the QA bridge compiles scripts with loadstring (QABridge.lua:120), and Kahlua gives a
  loadstring chunk its caller's origin (LuaCompiler.loadstring -> ChunkOrigin.ofCaller), so rt_kbmap's
  getFileReader/getFileWriter resolve to mod zed_ui too. Its three file checks read back the copy the mod just
  wrote. The Dec 21 report (game 42.23.0) shows all three PASS, and the runner's "keysB42.ini put back byte for
  byte (the run had changed it)" note (zedqa_run.ps1:1311-1318) is in the Dec 1-2 reports and in none since.
- On this PC now: Zomboid/Lua/keysB42.ini (1,966 bytes, 96 lines) and Zomboid/mod_storage/zed_ui/keysB42.ini
  (1,943 bytes, 95 lines) both exist and differ by one line ("Nearby loot key=key:0" only in the real one).
- Game check (one run, no restart needed; loadKeys is exactly what a launch does):
  `local n = "Toggle Music"; ZeD.KeyboardMap.setKey(n, 37)` then
  `local L = GameFile.KEYS_B42:lines(); for i = 0, L:size() - 1 do if L:get(i):find(n, 1, true) then print(L:get(i)) end end`
  prints key:0 before the fix and key:37 after; then `MainOptions.loadKeys(); print(getCore():getKey(n))` prints 0
  before the fix and 37 after. Put back with `ZeD.KeyboardMap.setKey(n, 0)`.
- Fix (smallest): in ZeD_KeyboardMap.lua use the game's own file object where it exists. GameFile.writer() and
  lines() have no caller check in the jar (the class is UsedFromLua; the guards live only in LuaManager and
  ModStorage), and the game's Lua already calls them from the same global.
  ```lua
  local function gameKeys() return (GameFile and GameFile.KEYS_B42) or nil end
  local function readLines()
      local gf = gameKeys()
      if gf then
          local lines = {}
          pcall(function() local L = gf:lines(); for i = 0, L:size() - 1 do lines[#lines + 1] = L:get(i) end end)
          return (#lines > 0) and lines or nil
      end
      -- (42.22: the old reader, unchanged)
  end
  local function writeLines(lines)
      local gf = gameKeys()
      local ok, w = pcall(function() if gf then return gf:writer() end return ZeD.Compat.fileWriter(KM.FILE) end)
      -- (the rest unchanged)
  end
  ```
  and have modsOf (:85) read through readLines(). In rt_kbmap.lua make H.readLines / H.writeLines use
  GameFile.KEYS_B42:lines() / :writer() the same way, so the three checks look at the file the game loads, and add
  one check after the change: `pcall(MainOptions.loadKeys)` then getCore():getKey(S.name) == S.new. The stale copy
  in mod_storage is then never read; it can be left or removed with the storage's own delete("keysB42.ini").

### p5-B4 A skip is free: whole sections vanish and the run still passes
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:50 (Q.skip), :80-82 (verdict from fails only); zedqa_run.ps1:853-854, :983-990
  (skips never counted); rt_addon.lua:172-173, :180, :186, :194 then :208.
- Case: if the Character window does not open within 300 frames, rt_addon.lua:180 sets S.skip, :208 prints one
  SKIP and returns, the grid checks after it return on S.skip, and the script ends VERDICT PASS. The Dec 21 report
  has 31 SKIP lines across the run and its results table shows none.
- Game check: with the fix, force it once: `ZeD_CharacterWindow.toggleBothPaired = function() end` before
  rt_addon runs; today the script passes with one SKIP, after the fix it prints FAIL "the Character window opens".
- Fix: rt_addon.lua:180, :186, :194: Q.check(false, <the reason>) instead of S.skip for faults of the mod or the
  setup; in the runner add a skips column and an allowed-skips list per manifest.

### p5-B5 Helpers fall back to calling the code directly, so the click or the pad step under test is not proven
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_vehicles.lua:78-86 (H.ignition), used at :190, :200, :209; rt_lite.lua:104-118
  (H.stepTo), caller :353 ignores the result; rt_kit.lua:109-117 (RT.goTab returns true without looking at the tab).
- Case: a dash with no "ignition" hit: H.ignition prints a NOTE, calls d:_fire("ignition", false), and "dash: a
  click on the ignition puts the key in" (:194) and "starts the engine" (:214) pass. A dead pad step: w:nudge
  moves nothing, H.stepTo sets c.selected and calls onChange itself, the Style checks pass. Latent so far: the
  NOTE is in none of the December release reports (grep).
- Game check: with the fix, `d._hit = {}` on the dash just before the ignition step gives a FAIL "the dash has an
  ignition hit"; today the run passes.
- Fix: the reader's: Q.check(false, ...) in H.ignition before the direct call; H.stepTo returns false when nudge
  did not move it and rt_lite.lua:353 checks it.

### p5-B8 The release test has ended in a fail at every send since 1.1.4, waived by hand as "the script's"
  CONFIRMED  grade A  lines: both
- Where: ZeDUI/tools/qa/rt_system.lua:271-283 (H.setupRow), check at :586-599; reports 2026-12-17 line 2092 and
  2026-12-21 line 2093 ("wrong: nearbyLootKey").
- Case, and the cause the reader left open: it is the script's. A key option's element is the game's key entry
  (a table) whose button is the row's control; the mod knows this (ZeD_MainMenuOptionGroups.lua:513-514,
  `opt.element.btn == r.control`), H.setupRow only tries `r.control == el`, finds no row, and reports the id.
  With this standing fail rt_sys is FAIL in every report, so any new fail among its 194 checks changes nothing
  in the results table (15/16 either way): a real failure there is hidden unless someone reads the lines.
- Game check: after the fix the release test reads 16/16 and "ZeD setup: every group has its heading ..." is PASS
  with 45 rows.
- Fix: rt_system.lua:277:
  `for _, r in ipairs(rows) do if r.control == el or (type(el) == "table" and el.btn ~= nil and el.btn == r.control) then return r end end`

### p1-B7 `send_unstable.py` sends whatever is staged, under the new title
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/release/send_unstable.py:17-29 (both lines); the checks it lacks are send_stable.py:33-37 and
  58-59.
- Case: bridges-12's `mod.info` reads `modversion=1.2` and the builds go 1.2.1, 1.2.2, 1.2.3, so the stamp in the
  staged copy is the only thing that tells two builds apart. With the 1.2.3 stage still in
  `Workshop/ZeD-GUI-Unstable` (removing it is a hand step), `py send_unstable.py changenote_unstable_1.2.4.txt 1.2.4
  --go` passes line 24 and sends 1.2.3's files titled `[v1.2.4]`. The same for a stage that stopped half way: the
  copy loop (stage_workshop.ps1:310-314) runs after the wipe and before the stamp, files go in path order, and
  `42/icon.png` and `42/media/...` are copied before `42/mod.info`, so the `42` folder exists from the first file.
  It needs one slip first (today `ZeD-GUI-Unstable` holds no `Contents`), hence B and not A. `sys.argv[1]` at
  line 17 also throws with no arguments (the reader's L8, true).
- Proof without Steam: stage locally with `-Version 1.2.3`, then `py send_unstable.py changenote_unstable_1.2.3.txt
  1.2.4` with no `--go` must stop on the version; with a note whose first line is not `1.2.3:` it must stop on the
  note.
- Fix: move send_stable.py:33-37 and 58-59 into `R.require_version(content, version)` and
  `R.require_note(note, version)` and call both from the two tools (this folds into B3's `require_stage`).

### p1-B8 From the 1.2 worktree the stage script builds a folder the send tool does not accept
  CONFIRMED  grade B  lines: both (the script is the same; it bites only where bridges-12 lives, in `Zomboid/wt/v12`)
- Where: ZeDUI/tools/release/stage_workshop.ps1:101-103, 109; send_unstable.py:24; release_1_0.py:35.
- Case: from `C:/Users/<user>/Zomboid/wt/v12`: `$ModRoot` is `.../wt/v12`, `$ModFolder` is `v12`, `$Zomboid`
  (two levels up) is still `.../Zomboid`, so the stage is `Workshop/<item>/Contents/mods/v12/42`. v12's
  `send_unstable.py:24` wants `mods/ZeD-UI/42` and stops with "nothing staged". From a worktree under
  `mods/ZeD-UI/.claude/worktrees/<name>` two levels up is `mods/ZeD-UI/.claude`, the stage is built in
  `.claude/Workshop/...`, the inside-the-folder test at 303-306 passes (it compares against that same wrong root)
  and the script ends with exit code 0. The result is a refusal, not a wrong upload, so B; but every Unstable send
  since Dec 17 has needed a hand step to get `mods/ZeD-UI` (the subscribed Unstable copy has that folder), and I
  found that step written nowhere: not in DEVELOPING.md, STATE.md or the handoff on either branch. An unwritten
  hand step inside the staged folder is exactly where B3 and B7 get in.
- Proof without Steam: `pwsh -File <wt/v12>/ZeDUI/tools/release/stage_workshop.ps1 -DryRun -ItemFolder
  ZeD-GUI-Unstable` writes nothing and prints "Would build ..." (line 272): today it ends in `mods\v12`, after the
  fix in `Zomboid\Workshop\ZeD-GUI-Unstable\Contents\mods\ZeD-UI`.
- Fix: line 102 `$ModFolder = 'ZeD-UI'`; line 103
  `$Zomboid = Join-Path ([Environment]::GetFolderPath('UserProfile')) 'Zomboid'`, as release_1_0.py:35 does.
  set_preview_gif.ps1:63 has the same two-levels-up line.

### p1-B9 `verify` ends with exit code 0 when it finds problems, and passes a hidden Unstable item
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/release/release_1_0.py:368-398, 506-507.
- Case: `cmd_verify` has no return, so line 507 is `sys.exit(None or 0)`: exit code 0 with "3 PROBLEMS" on screen
  (`cmd_check` returns 1 at 252). For the Unstable item, "result 9" goes to `ok(...)` and `continue` (382-384), which
  adds nothing to `problems`, so a hidden Unstable item ends in "ALL PUBLIC AND RIGHT": the one answer that would
  show B1 reads as a pass. When the item is visible, the `else` at 396-397 prints it and compares nothing. No item's
  update time or title is looked at. `ids.json` (line 369) is on disk in the main checkout only and is in neither
  commit (`git cat-file -e` fails for both), so from `wt/v12` the command ends in a FileNotFoundError.
- Proof without Steam: a ten-line test that swaps `urllib.request.urlopen` for a canned answer: with
  `{"publishedfileid": "3824968485", "result": 9}` the exit code must be 1 and the last line "1 PROBLEMS"; with all
  four at result 1, visibility 0 and matching pages, 0. Run it from `wt/v12` too: no traceback.
- Fix: `return 1 if problems else 0` at the end of `cmd_verify`; delete lines 380-384; replace line 369 with
  `ids = {"zed": "3848838351", "loadouts": "3848812318", "multislot": MS_ID, "beta": BETA_ID}`; in the `else` at 396
  call `bad` unless `d.get("visibility") == 0`.

### p2-B1 The release test's "checks nothing" rule cannot fire for a kit script: the kit's own "VERDICT PASS 0" line is counted as a check
  CONFIRMED  grade B  lines: both
- Where: zedqa_run.ps1:854 and 983; rt_kit.lua:82
- Case: proven above. The regex ' (PASS|FAIL) ' matches "VERDICT PASS 0", so Checks is 1 and the rule stays quiet. Two limits on the reader's wording. (1) "Can never fire" holds only for scripts built on rt_kit; the rule did fire once, on the one script without the kit (2026-11-20_release_test_large_deck.md, zedqa_textlarge.lua). (2) It has not hidden anything so far: no saved release test report holds an "end: 0 pass, 0 fail", and in the ten rt_ scripts whose opening steps I read (not rt_windows, rt_menus, rt_cards, rt_lite) at least one check runs whatever is skipped. So it is a dead gate, not a false pass seen today; hence B.
- Related and more real: a large part of a script can skip and still pass. rt_addon.lua:173 skips the whole grid hook part when ZeD.GridLayout is missing or too old, which is the fault it should report. No rule covers that.
- Game check: not needed; the script above shows it.
- Fix: rt_kit.lua:82: when Q.pass + Q.fail == 0 say "VERDICT FAIL 0 (no checks ran)". zedqa_run.ps1:854: add `-and $head -cnotmatch 'VERDICT '`.

### p2-B5 The ledger check skips any FEATURE_MAP row that does not split into 8 cells, and never looks at server Lua
  CONFIRMED  grade B  lines: both
- Where: rt_coverage.ps1:91, 27-28, 35-40
- Case: counted with the same split: v12 FEATURE_MAP.md lines 738 (9 cells), 1048 (10), 1081 (9), 1442 (5); main 712, 1021, 1053, 1381. The gate says 0 problems on both. 1442 really has no Check cell; the other three are only a "|" inside a cell. server/ZeD (10 files) and server/Items/ZeD_WatchLoot.lua are outside both scanned folders.
- Game check: not needed.
- Fix: as the reader says; skip two-cell rows (the legend table at lines 11-19) or the new rule fails on them.

### p2-B7 The lock has no owner and is taken by check-then-write; a dead run leaves it busy for good
  CONFIRMED in part  grade B (stale lock), C (the rest)  lines: both; whole_run.py 1.2 only
- Where: zedqa_run.ps1:251-255, 376-378, 1203-1205, 1248, 1290; whole_run.py:221-226, 290-294; zedqa_menu_mods_run.ps1:46-61; zedqa_mods_run.ps1:46
- Case:
  - A killed runner leaves the lock busy with no owner: confirmed. The finally at 1340 is the only thing that frees it and a killed process never reaches it. It fails safe (later runs refuse), so it costs time, not data.
  - Two runners at once: confirmed by reading (1203 reads, 1248 writes, nothing between makes it one step). The gap is well under a second in zedqa_run.ps1.
  - 1290 quitting a game the run did not start: all but unreachable. 1205 has just refused a running game, and $Launched is set before any start, so a game must start in the moment between 1205 and a throw at 1249-1263. It must also run with -debug, or the bridge does nothing. C.
  - whole_run.py --dry ignores the lock: confirmed, but it still refuses while a game runs (217), so it can only rebuild the folder under a run that is still staging or has just closed its game. C.
  - zedqa_mods_run.ps1 does check the lock itself (36) before it writes the save's mods.txt, and it puts the save back. Harmless.
- Fix: the lock file holds "busy <pid> <start ticks> <script>"; a lock whose process is gone reads as free. Use FileMode.CreateNew for the take. Line 1290: `if ($script:Launched)`.

### p2-S1 None of the static checks is part of any run, stage or send, and four of them can pass having checked nothing
  CONFIRMED  grade B  lines: both (locals_guard.py 1.2 only)
- Where: kahlua_guard.py:18-51; KCheck.java:23; locals_guard.py:9; run_sims.py:31, 63-70
- Case: grep over the tools and docs: no runner, stage or send calls any of them (only the Lua console's tools call kahlua_guard). Ran two of them from an empty folder: locals_guard printed "0 locals, 0 failed, RESULT: PASS", exit 0; kahlua_guard --path on it PASS, exit 0. KCheck has no exit code. run_sims would take "0 checks, 0 failed" as ok; no sim prints that today. Run properly, both guards pass on v12.
- Note: of the 22 sims not clean, three only lack files (luaconsole93, summercar_contract, woundsov).
- Fix: as the reader says.

### p3-B3 rt_hud's "the menu is on screen" measures a layer as big as the screen, so it cannot fail
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_hud.lua:192-201 (S.menuOk, line 198) and 305-309.
- Case: `m` is the context menu's `_zedMenu`, a ZeD_ContextList, built as `ZeD_Panel:new(0, 0, sw, sh)` (42/media/lua/client/ZeD/ZeD_ContextList.lua:42-43), so S.onScreen(0, 0, sw, sh) is always true and at 308 `bx >= 0 - slack and bx <= sw + slack` is true for any slot. RT.bounds skips the layer too (rt_kit.lua:201). Run 123 lines 779, 783, 787, 790 all read `0,0 3840x2160`. "A menu opens" (196) is a real check; only the place is untested. Nothing stops it.
- Game check: not needed to prove (the run's own lines show the layer's size). Fixed, the detail reads the list's own rectangle, for example `1650,1780 420x310`, not `0,0 3840x2160`.
- Fix: move H.menuOnScreen (rt_cards.lua:178-189) into the kit and use it in S.menuOk; at 308 compare `bx` with `m._levels[1].x` and `.w` and test that level's rectangle on screen (fall back to the element's own rectangle when `m._levels` is nil, the game's own menu).

### p3-B4 RT.bounds passes when it measured nothing
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:193-211 (line 209).
- Case: `Q.check(#bad == 0, ...)`; `seen` is only in the detail. Run 123 has five PASS lines with "0 seen" (rt_menu 533 and 536, rt_lite 1553 and 1595, rt_sys 2084): Options is a full-screen layer, skipped at 201. No guard.
- Game check: run 123 already shows it. Fixed, those five calls either name a count above 0 or are gone.
- Fix: `function RT.bounds(Q, label, atLeast)` with `atLeast = atLeast or 1` and `Q.check(#bad == 0 and seen >= atLeast, ...)`; at the five Options calls measure the window's inner panel or drop the call.

### p3-B9 Checks that compare nothing, or the game, or far too loosely
  CONFIRMED  grade B  lines: both
- Where: rt_cards.lua:918-919; rt_system.lua:1594-1599 and 66 with 1848; rt_hud.lua:1744 and 807.
- Case: 918-919 both wait for `ISRepairClothing` (H.toolVerb, 894): run 123 lines 618 and 622 show three actions against one, which the check ignores. rt_system.lua:1598 tests the constant `SA.SUPPORTED.AutoHideHotbar == true` and `#hit == 0` over an empty `found`; the hand-back checks (1585-1591) sit behind `pairs(found)` and run 123 line 2225 is the SKIP, so they have never run. 1744 counts any non-empty stat for a level 10 skill (C, the QA character is level 0). 807 tests the game (C). SOAK_KB is 256 MB; run 123 grew 12 MB.
- Game check: run 123 shows the first two as they are. Fixed, pad all reads a count of 3 and repair all 1 in a compared detail.
- Fix: give H.toolVerb an optional `count` and check `#queue == count`; stage one stand-in screen class so SA.detect() finds something, or print the constant check as a NOTE; SOAK_KB to 65536 (five times the growth seen; the reader's 32 MB leaves under three times).

### p3-B12 Features of the mod that no check in these scripts (or in the manifest) exercises
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/release_test.txt (16 scripts) against 42/media/lua/client/ZeD/ObjectCard*.lua.
- Case: a grep of the 14 rt_*.lua scripts in the manifest for the card ids "plant", "hutch", "hook", "lock", "medic", "trough", "trade", "track" and for Hutch, Trough, Farm finds nothing; "fluid" appears once, in rt_addon.lua:622, and that is the item bar, not the fluid card; "placement" in rt_cards.lua:293 is a comment. No script names PostDeath, In memoriam or ZeD_Chat. Run 123 confirms the standing skips (the mini-map 966, the stash pointer 903, StationGeneral 690, step-aside 2225, four controller highlights 2183-2186). Other sims outside the manifest were not checked.
- Game check: not a fault to show; a new script's PASS lines would be the proof.
- Fix: one new script on rt_cards's generator pattern that places a crop, a rain barrel, a hutch, a trough and a padlocked door and opens each card.

### p4-B6 rt_pad checks two things it has just done itself
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_pad.lua:142-155 and 842-845.
- Case: ensureBothOpenForGamepad leaves the pad on the World window. Line 146 sees it, 147 prints a note, 148 claims
  the pad for the Character window, and 155 "focus: the Character window has the pad" passes on the script's own
  claim. At 842 the script calls CW.ensureBothOpenForGamepad itself and 845 checks the pair is open. Graded B, not
  A, because the feature is checked for real elsewhere: rt_pad.lua:1163 (LB on a wheel opens the pair, "the pad on
  the Character window") and rt_windows.lua:1194-1196 (a tap of Y through Focus.qaButton opens both).
- Game check: one run of rt_pad.lua: the new line "focus: opening for the pad gives the Character window the pad"
  prints PASS or FAIL where today only a note can appear.
- Fix: line 146: `Q.check(F.getFocusedWindow(S.pn) == w, "focus: opening for the pad gives the Character window the
  pad", tostring(F.getFocusedWindow(S.pn)))`, then claim as now so the later steps go on, and drop the check at 155.
  At 845 change the words to what is tested ("ensureBothOpenForGamepad opens both windows"); Y has its check.

### p4-B8 Smaller checks that cannot fail, or that test the script's own hand
  CONFIRMED  grade B  lines: both
- Where and case, one by one (7 of the 8 hold):
  - rt_inventory.lua:1503-1516 license card: holds. IdentityTab.lua:988 and 1668 read qaLayout and qaStyle,
    1727 copies them to win._idTall and win._idSimple, and the check waits for exactly those two. It shows the tab
    drew once in each form; the RT.bounds after it measures the window (p4-B2).
  - rt_inventory.lua:1435-1462 Find: holds. It sets the text with ZeD.TabFind.setText and reads TF.equipOff, the
    mod's own answer; no row or field is touched. Grade C: the answer is the logic the tab draws from.
  - rt_pad.lua:737: holds. `#S.ptr.calls == 0 or ...` passes with no call made; the comment at 734 says so.
  - rt_inventory.lua:1269 To floor: holds, only with a floor already at 50 kg (every thing counts as "no room").
  - rt_inventory.lua:579 filter: holds. It never compares the rows shown with fr.matched.
  - rt_kit.lua:109-116 RT.goTab: holds (true when the zone exists). At rt_media.lua:143 the next wait (145-151)
    does check the face drew in the tab, so the weak return costs little there.
  - rt_media.lua:446-453 the TV: holds. It checks the flag `ISObjectClickHandler._zedFacePop == true` and calls
    ZeD.FacePop.worldClick itself; the game's click never runs.
  - rt_pad.lua:1383-1406 Place Item: does not hold. The press goes through the cursor's own
    `S.cursor:onJoypadPressButton(0, S.jd, Joypad.AButton)` (1400), ZeD's wrap included, and the item must end in
    the world (1406). Only the flag check at 1392 is a flag.
  - rt_windows.lua:1293-1294 wheels: holds. The pointed slice is set by hand (ZeD.Wheel.qaPoint, m._zedPoint).
- Game check: one run of each script; each fix below adds or changes one line that can fail: the pointer line needs
  one call, To floor shows "n on the floor" with n above 0, the filter line shows "shown = matched".
- Fix: pointer: `Q.check(#S.ptr.calls > 0 and S.ptrLast() == S.ptrShow, ...)`, or read the pointer's state and say
  so. To floor: read the floor's weight before the press and require `onFloor > 0` unless it was already at 50.
  Filter: add `and hit == (fr.matched or -1)`. goTab: return `clicked or already on it`, and let callers check
  `win._activeTab == tab` two frames later. License card: check one measured thing per form (the card's own zones
  inside the drawer). The TV and the wheels' pointing need a real pointer or stick: say so in the check's words.

### p5-B2 The ledger gate proves that words appear in a script, not that a check ran; two thirds of the rows prove nothing
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_coverage.ps1:91 (rows not of 8 cells dropped without a word), :95 (only empty or TODO
  fails), :98-104 (plain Contains over the whole script text); ZeDUI/tools/qa/FEATURE_MAP.md.
- Case: recounted with my own awk copy of the rules: v12 1,085 rows, 350 in the form rt_tag: "words", 735 free
  text (246 "not here", 339 "elsewhere", 17 "not yet", 10 "by hand", 10 "not checkable", 113 other wording);
  main 954 rows, 350 proven. Rows with a cell count other than 8 that are real features: FEATURE_MAP.md:738 (9),
  :1048 (10), :1081 (9), :1442 (5), never looked at. Row :197's words ("figure: the strained arms with no wound
  show the strain tint") occur once in rt_strain.lua, in the comment at :463, in no Q.check. Rows :781, :1060 and
  :342 match a line that printed SKIP in the Dec 21 report (lines 1513, 536, 463 of that report). The six files
  named by "elsewhere" cells and not in the repo: all six confirmed absent (find).
- Game check: not a game matter; run `pwsh -File ZeDUI/tools/qa/rt_coverage.ps1` after the fix: it must list the
  four odd rows and row :197, and print the three counts.
- Fix: as the reader wrote: look the phrase up only in Q.check( label text; report a row whose cell count is not 8;
  print proven / elsewhere / not-here counts each run; require a named "elsewhere" file to exist.

### p5-B3 The 1.2 line's release test has no check for any 1.2 feature
  CONFIRMED  grade B  lines: 1.2 only
- Where: ZeDUI/tools/qa (all 15 rt_ scripts incl. the kit, all rt_ and release_test manifests, rt_coverage.ps1).
- Case: cmp of every one of those files between v12 and main: no difference. Proven rows per tag are the same
  on both ledgers (rt_sys 74, rt_hud 51, rt_win 40, rt_pad 37, rt_media 36, rt_cards 32, rt_inv 30, rt_addon 19,
  rt_veh 11, rt_menu 11, rt_lite 7, rt_strain 1, rt_kbmap 1, rt_tour 1 = 350), while v12 has 131 more rows.
  So a 1.2 release test that passes says the 1.1 set still works on 1.2 code; none of the 131 added rows has a
  release-test check.
- Game check: after the fix the 1.2 release test's report has a new script's section (stand-in exercise, dash
  extra, radio name, craft button) with PASS lines, and the v12 proven count is above 350.
- Fix: the reader's: one rt_ script for 1.2 that drives each bridge hook with a stand-in, as rt_addon.lua does.

### p5-B6 "Every ZeD window and pop-up inside the screen" passes with nothing seen and cannot see tooltips, hints or full-screen layers
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:193-211 (RT.bounds), :165-170 (RT.isZeD).
- Case: the check passes on `#bad == 0` whatever `seen` is: 5 of the 169 "on screen" lines in the Dec 21 report
  passed with "0 seen". The tooltip layers are plain ISPanels of 1 x 1 (ZeD_InvTip.lua:94, ZeD_SpecialTip.lua:439)
  and the hint layer 10 x 10 (Atoms.lua:1649): no ZeD in Type and under the 2 px floor or drawn outside their
  own rectangle, so never measured.
- Game check: after the fix the 5 "0 seen" lines turn into fails or carry a real count; a tooltip held at the
  right screen edge on a 1280x800 run is listed with its drawn rectangle.
- Fix: the reader's: a minimum seen (default 1), and `_zedDrawn = {x, y, w, h}` published by the layers.

### p5-B7 Checks that can never fail, or that read back what the script just wrote
  CONFIRMED  grade B  lines: both
- Where and what I found at each: rt_menus.lua:672-681 (SKIP in the Dec 21 report, line 536; the only reachable
  state is the skipped one); rt_lite.lua:516-524 (SKIP, report line 1569); rt_addon.lua:690-695 (SKIP, report
  line 1513; no file in v12/42 defines ZeD.Lists); rt_addon.lua:920 (S.dropped is nil from :464/:484 and nothing
  can set it before :920); rt_addon.lua:571-573 (mailBack assigns MSt.io = S.mIo, then compared with S.mIo);
  rt_strain.lua:784-791 (the wound read is inside pcall, a throw leaves the list empty and passes);
  rt_strain.lua:132-155, :508 (without HT.figureColor the script expects the old tint and skips the rest).
  rt_lite.lua:433-436 pass on an empty row list but :437 in the same block fails then, so that one is covered.
  rt_menus.lua:748 and rt_strain.lua:764 read the game's value back after setting it: weak, not empty.
- Game check: after the fix the run's SKIP list no longer has the three always-skips (they are deleted or moved
  to "not yet" in the ledger) and the proven count drops by the rows that leaned on them (:781, :1060, :342).
- Fix: the reader's list; smallest part: delete rt_lite.lua:516-524's first branch and rt_addon.lua:920, and move
  the three ledger rows to "not yet".

### p5-S1 The look runs and the Deck run are not part of what is run before a send any more
  CONFIRMED  grade B  lines: both
- Where: release_test_hicon_large.txt, release_test_large.txt, release_test_light_lite.txt (none lists rt_strain;
  the other 13 scripts are there); rt_coverage.ps1:73 reads release_test.txt only; ZeDUI/qa/regression.
- Case: the newest look reports are 2026-12-05 (1.0.20), the newest Deck-size release test 2026-12-09 (1.0.25);
  the Dec 17 and Dec 21 reports are one 4K dark run each.
- Game check: after the fix a look run's report has an rt_strain section, and rt_coverage fails when a
  release_test_*.txt lacks a script release_test.txt has.
- Fix: the reader's.

### p5-S2 Partial manifests escape both guards
  CONFIRMED  grade B  lines: both
- Where: zedqa_run.ps1:983 and :1148 (`$Manifest -match 'release_test'`); collections/whole_run.py:242-244 (copies
  release_test.txt to qa\whole.txt).
- Case: the Dec 21 report's Manifest line is "...\ZomboidWhole\qa\whole.txt": the "checks nothing" rule and the
  ledger gate were both off for it (and for Dec 17). A script ending VERDICT PASS 0 there scores PASS.
- Game check: not a game matter: run whole_run.py --rt with a one-line script that only prints DONE in the
  manifest: PASS today, FAIL "checks nothing" after the fix.
- Fix: key both guards on the tags (any tag starting rt_) instead of the manifest's file name.

### p5-S5 rt_vehicles silently drops checks once the character is out of the seat
  CONFIRMED  grade B  lines: both
- Where: ZeDUI/tools/qa/rt_vehicles.lua:49 (H.inCar), 16 bare `if not H.inCar() then return end`, only :171 asserts.
- Case: anything that puts him out of the seat after :171 (a dash click that fires Exit, say) drops every later
  check without a line and the script still ends VERDICT PASS with fewer checks. The radio section is one SKIP
  when the car has no radio (:252); the Dec 21 car had one (0 skips).
- Game check: with the fix, `S.p:getVehicle():exit(S.p)` between two steps gives FAIL "still in the car" lines;
  today the pass count just drops (58 in the Dec 21 report).
- Fix: the reader's H.needCar(what).

### p1-S4 Uncommitted work goes up on a warning, and the warning can be missing
  CONFIRMED  grade S1  lines: both
- Where: ZeDUI/tools/release/stage_workshop.ps1:172-187, 252-253, 291-296, 419.
- Case: `$dirty` only feeds a yellow line (291-296) and the script ends `exit 0`; on every current run that line
  sits among two other standing yellow lines (252-253, "no -Description", "no -ChangeNote", printed whenever
  `-Version` is given). With git off the path, `$dirty` stays `@()` and nothing is said (the `elseif` at 185 only
  looks for a merge). With git failing (a "dubious ownership" refusal, say) line 184 returns nothing, the exit code
  is not read, and the tree counts as clean. Only `42` and `common` are asked about; `ZeDUI/picks_mod` and `LICENSE`
  ship too. The main checkout is shared between sessions (NEXT_SESSION_HANDOFF.md:101), and
  `zed_backups/staged_0.2.0-t1_with_uncommitted` shows it has happened once. Both trees are clean today. S1 here
  means: another session's half-done work can go to players with a yellow line as the only sign.
- Proof without Steam: in a scratch worktree change one file under `42/` and run with `-DryRun`: it must print
  REFUSED and end with exit code 1; with `-AllowDirty` it must go on. Run with `$env:PATH` cut so git is not found:
  REFUSED.
- Fix: `if (-not $git) { Fail 'git not found: the tree cannot be checked' }`; after line 184
  `if ($LASTEXITCODE -ne 0) { Fail 'git status failed' }`; status over `42 common ZeDUI/picks_mod LICENSE`; a new
  `[switch]$AllowDirty` and `if ($dirty.Count -gt 0 -and -not $AllowDirty) { Fail ... }`; drop the two warnings at
  252-253.

### p1-B4 Every stable build ships a mod.info that links to the Unstable item
  CONFIRMED  grade C  lines: both (the file is the same; it is wrong only on stable sends, from main)
- Where: 42/mod.info:7 on both lines; ZeDUI/tools/release/stage_workshop.ps1:325-338 (stamps `modversion=` only);
  release_1_0.py:347-354 (the 1.0-day step that pointed `url=` at the item, not part of today's flow).
- Case: the subscribed stable copy on this PC, `workshop/content/108600/3848838351/mods/ZeD-UI/42/mod.info`, reads
  `modversion=1.1.5` and `url=...?id=3824968485`, the Unstable page. The game shows and opens that link in its own
  mod list (game: OptionScreens/ModSelector/ModInfoPanelParam.lua:27-34). ZeD's own Mods screen does not read the
  url (it uses `getWorkshopID`, ZeD_MainMenuMods.lua:1941), so a player meets the link mostly in the game's list
  before ZeD is on. A wrong link, no lost data: C, at the top of C because every stable copy carries it.
- Proof without Steam: stage locally with `-ItemFolder ZeD-GUI -Version 9.9.9` and read line 7 of the staged
  `Contents/mods/ZeD-UI/42/mod.info`: it must end in 3848838351; with `-ItemFolder ZeD-GUI-Unstable`, 3824968485.
- Fix: in the `if ($Version)` loop of stage_workshop.ps1 add, next to the modversion stamp,
  `$id = @{ 'ZeD-GUI' = '3848838351'; 'ZeD-GUI-Unstable' = '3824968485' }[$ItemName]` and, when `$id`,
  `$t = [regex]::Replace($t, '(?m)^url=.*?(\r?)$', { param($mm) "url=https://steamcommunity.com/sharedfiles/filedetails/?id=$id" + $mm.Groups[1].Value })`.
  Do it outside `if ($Version)` so a stage without a version gets it too.

### p2-B10 Nothing checks that the QA bridge is absent from what gets uploaded, and one documented step copies it into the staged copy by hand
  CONFIRMED  grade C  lines: both
- Where: ../release/stage_workshop.ps1:136-139, 160; send_stable.py; send_unstable.py; release_1_0.py:439-458 (run_steamcmd)
- Case: neither sender nor run_steamcmd looks for the bridge in Contents; the stage step leaves it out unless -KeepDevTools. It needs a slip by hand. The live files hold none (the reader's list, hunt/ws_files.txt), and the bridge does nothing without -debug. C, but the fix is three lines.
- Fix: in run_steamcmd or both senders: stop when Contents holds QABridge.lua, TestInventory.lua or zedqa*.

### p2-B11 The bridge continues "the latest save" without looking at which save it is; the guard lives only in zedqa_run.ps1
  CONFIRMED but much narrower  grade C  lines: both
- Where: ../../../42/media/lua/client/ZeD/QABridge.lua:192-209, 258-267; pzlaunchwin.ps1:33
- Case: the bridge continues the newest save without looking at its name; true. But the callers are guarded: only pzlaunchwin.ps1, zedqa_run.ps1, zedqa_off_run.ps1 and zedqa_modload_run.ps1 write "1" (grep; mac/ aside), and the last three check latestSave.ini. The current runners that call pzlaunchwin.ps1 are zedqa_run.ps1, after its check, and the menu ones with -MainMenu, which writes "0". The "about 26 side runners, most through it" is wrong.
- A leftover "1": the bridge sets the flag to "0" once the main menu comes up, so it stays only when the runner dies before that, and then a start by hand with -debug continues the newest save, or yes to a save conversion. Continuing alone runs no test script: that needs a new zedqa.go. What is left is a person running pzlaunchwin.ps1 by itself.
- Game check: not advised (it would need a real save as the newest).
- Fix: in autoload(), go on only when MainScreen.latestSaveWorld is "ZeD-QA" or starts with "ZeD-Shots-" (the field exists: the game's MainScreen.lua:24).

### p2-S2 Known engine traps with no static check at all
  CONFIRMED for what is unguarded, UNSURE for the counts  grade C  lines: both
- Where: kahlua_guard.py, KCheck.java, locals_guard.py
- Case: the guards cover only what the reader lists. ZeD_MainMenuOptionGroups.lua:501-502 does record the game failing on the 200 locals while KCheck passed. The local counts: my own count of top-level names gives InventoryRenderer.lua 181 and AnimalsTab.lua 169 (same as the reader), Settings.lua 111 before loops and nested blocks, so its 199 rests on the reader's tokenizer. Missing fact: the true count; get it from the compiler (luac -l, or KCheck printing the chunk's count).
- Fix: the locals count is the one worth adding; use a real parser's number, not a text guess.

### p2-S4 A kit script that finds the kit missing waits out its whole timeout
  CONFIRMED  grade C  lines: both
- Where: the eight rt_*.lua with `if not RT`; zedqa_run.ps1:942 and 849; QABridge.lua:123-124
- Case: the guard's DONE prints inside the chunk, before the "run #" line, and DONE counts only after it. The script waits out its 600 to 1,800 s. The verdict is still a failure, and the run stops there. It needs a manifest without rt_kit.lua, or the kit failing.
- Fix: in the guard use `error("rt_kit.lua is not loaded")`; the bridge then prints ok=false and the runner fails it at once.

### p2-S5 An empty read of zedqa.go counts as a new go value
  CONFIRMED  grade C  lines: both
- Where: QABridge.lua:127-137
- Case: by reading; "" differs from the last value, so it runs, then runs again on the number. The write is a few bytes and the runner marks a double run WARN. Not seen.
- Fix: `if not go or go == "" then return end`.

### p2-S6 Stale console.txt can satisfy two side launchers
  CONFIRMED  grade C  lines: both
- Where: pzlaunchwin.ps1:36-45; zedqa_menu_mods_run.ps1:99-114
- Case: no freshness test in either. It needs the game to take over 10 s to replace console.txt. It also covers the runner's windowed mode (Start-GameWindowed calls pzlaunchwin.ps1), so the Deck release test. Not seen.
- Fix: as the reader says; or delete console.txt before the start, as mp_client2.ps1:80 does.

### p3-B5 rt_cards's "everything placed or built is taken away" stops at the first thing that was never placed
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_cards.lua:2515-2520.
- Case: `ipairs({ S.gen, S.washer, S.fridge, S.stove, S.kiln })` ends at the first nil; with S.gen nil it runs zero times and prints "0 left". S.dw (1590), S.rack (1749) and H.build's pieces are not in the list, and S.placed and S.built are emptied at 2492. Did not bite in run 123 (all five placed; an unplaced generator fails its own check earlier).
- Game check: not showable in one run without breaking a placement by hand.
- Fix: before 2492 `S.removed = {}` filled from S.placed and S.built; count `getObjectIndex() >= 0` over S.removed.

### p3-B6 The kit's take-back leaves things that are on the ground
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:154-161 (line 158).
- Case: only `it:getContainer():Remove(it)`; an item a script dropped keeps its world item on the square while RT.given is emptied. rt_cards.lua:2468-2481 and rt_hud.lua:1397-1422 and 1523-1530 carry their own sweeps for that reason.
- Game check: RT.give an item, drop it, call RT.takeBack(): the item is still on the square.
- Fix: in RT.takeBack, before the container line: `pcall(function() local wi = it:getWorldItem(); if wi then local sq = wi:getSquare(); if sq then sq:transmitRemoveItemFromSquare(wi) end; it:setWorldItem(nil) end end)`.

### p3-B7 "The bar follows the action" passes when the bar is gone
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_hud.lua:609-613 (line 611).
- Case: `now = st and (...) or 1`; AB.state returns nil when the queue is empty (42/media/lua/client/ZeD/ZeD_ActionBar.lua:457-460), so a bar gone 700 ms into four 90-tick moves reads 1 and passes. The later checks (Done drawn at 614-620, four in the bag at 625) catch most ways that could happen, hence C.
- Game check: not showable in one run without breaking the bar.
- Fix: `Q.check(st ~= nil and now > (S.prog0 or 0), ...)`.

### p3-B11 Put-back checks that test the value the script set one step earlier, or pass on nil
  CONFIRMED  grade C  lines: both
- Where: rt_system.lua:1185 and 1198 (`o == nil or ...`, `ls == nil or ...`: true when the option is missing); rt_hud.lua:2517-2522; rt_cards.lua:2506-2510; the other lines the reader lists.
- Case: read as the reader says: most read back a value set a few lines above, and rt_cards.lua:2507 looks at four items of the many given. They are harmless and a few do test the mod's reaction (rt_system.lua:1153 reads ZeD.currentBase), so I would not strip them; only the two `== nil or` forms can pass on a missing option.
- Game check: not showable in one run.
- Fix: 1185 `Q.check(o ~= nil and o:getValue() == was, ...)`, 1198 the same with `ls`. Leave the rest.

### p4-B9 Features these four scripts do not exercise (biggest only)
  CONFIRMED  grade C  lines: both
- Where: grep over all 16 rt_*.lua: Animals appears as a tab id and one route (rt_pad.lua:998-1001, the tab opens);
  no script names Chat, Trade, Admin, Claims, Tickets, the Server tab or the main menu's Mods screens; Build and
  Furniture are opened by the tab walk only.
- Case: a list of what is not tested, not a faulty check, so C. Two corrections: split view is touched a second
  time, rt_system.lua:1053-1076 (a stand-in player 2's theme); and multiplayer has its own manifests outside the
  release test (mp_*.txt with zedqa_run.ps1 -Mp), which the entry does not say.
- Game check: not showable in one run (it is an absence).
- Fix: the loose padWalk per tab (p4-B1) is the cheapest wide gain; then one "press the first stop" step per tab.

### p5-S3 Keyboard map reset: the "double click changes nothing" check depends on frame rate
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_kbmap.lua:529 and :537 (two Q.step(5)), feature at ZeD_KeyboardMap.lua:549-557 (300 ms).
- Case: 5 frames of 60 ms or more (or one long frame) between the two Reset clicks puts the second past 300 ms:
  the keys reset as designed and "a second Reset press at once changes nothing" fails. Not seen in a report.
- Game check: not showable on purpose in one run (needs a stall between two steps).
- Fix: do both clicks in the same step (H.clickReset() twice), then check.

### p5-S4 rt_tour moves the real pointer and leaves it there; one check needs 4.5 s of nobody touching the mouse
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_tour.lua:378, :387 (Mouse.setXY away), :389 (waitMs 4500), :404 (Mouse.setXY(20, 20)
  left there for rt_strain and rt_system).
- Game check: not showable in one run without touching the mouse.
- Fix: keep the pointer's place at :378 and put it back at :404.

### p5-S6 Left behind by the kit and by timeouts
  CONFIRMED  grade C  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:217 (hold "qa_rt" set, released nowhere in the kit; rt_hud.lua lets go and
  re-takes it); rt_menus_sys_only.txt (timeout=600 for rt_menus and rt_lite against maxMs 1,200,000 and
  1,500,000 at rt_kit.lua:34 and rt_lite.lua:41).
- Game check: not showable in a normal run (needs -KeepOpen or a hang).
- Fix: the reader's.

### p1-S1 `run_steamcmd` can pass a run that did not succeed, and can hang unseen
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/release/release_1_0.py:449-458.
- Case: line 457 is `returncode or (ERROR in out and SUCCESS not in out)`, both tested in capitals. The reader put
  the false pass at "low"; SteamCMD's own log makes it higher. Since Dec 17 every run on this PC logs
  "roaming config store loaded successfully - 334 bytes." (13 times in `C:/steamcmd/logs/console_log.txt`, once per
  run). If that line is in the captured output, "SUCCESS" is always there and the word test can never fire: only the
  exit code is left. The same log has two real failures, Dec 1 17:43:16 and 17:43:59, "ERROR! Failed to update
  workshop item (Timeout)." The one fact missing: SteamCMD's exit code after such a line, and whether the roaming
  line goes to stdout. If the code is 0, a send that timed out is reported as sent and, in `retitle.py`, the second
  file still goes. The printed tail (last six lines) would show the ERROR line to someone reading it, which is why
  this is S2 and not higher. The hang is as the reader says: output captured, no timeout, stdin inherited, so a
  password or Steam Guard prompt (the log has two `password:` prompts from Nov 3) waits unseen. Only
  `projectzomboid64` is looked for in the task list.
- Proof without Steam: move the rule into a pure function `sent_ok(returncode, out)` and test it on text copied
  from console_log.txt: the Dec 1 17:43 run with the roaming line added and code 0 must be False; the Dec 22 08:36
  run must be True; an empty output with code 0 must be False.
- Fix: `ok = r.returncode == 0 and re.search(r"(?m)^(\[[^\]]*\] )?Success\.\s*$", out) and not re.search(r"(?m)^(\[[^\]]*\] )?ERROR", out)`;
  `subprocess.run(..., stdin=subprocess.DEVNULL, timeout=1800)`; stop (never close) when `steam.exe` is in the
  task list.

### p1-S2 Nothing checks the staged folder before it goes up
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/release/stage_workshop.ps1:136-139, 160, 347, 356; send_stable.py:31-37; send_unstable.py:24.
- Case: a stage made with `-KeepDevTools` differs from a normal one only by a line in the summary; the send tools
  look for the `42` folder and (stable) the version, so `QABridge.lua` and `TestInventory.lua` would go up. A missing
  LICENSE or ZeD_Picks is a yellow line and exit code 0. The copies sent so far are right (the subscribed copies
  hold neither file), so this is a missing fence, not a fault that has happened.
- Proof without Steam: stage locally with `-KeepDevTools`, run a send tool with no `--go`: it must stop and name
  `QABridge.lua`. Remove `mods/ZeD_Picks` from the stage: it must stop again.
- Fix: in B3's `require_stage`: walk `Contents`; stop on a file named `QABridge.lua` or `TestInventory.lua`, on any
  `.py`, `.ps1`, `.md` or `.bat`, on a missing `mods/ZeD_Picks/42/mod.info` or `mods/ZeD-UI/42/media/LICENSE.txt`,
  and on a file count that differs from the stamp.

### p1-S3 Seven steps of a send live only in memory
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/release/send_stable.py:11-13; release_1_0.py:123-130 (the picture check, reached only from
  `cmd_check`); main: DEVELOPING.md:253-257, 269-273, 318-321.
- Case: read as claimed: none of the seven steps is done or checked by code, and the picture-link check runs only
  inside `check`, which can never pass again (it wants modversion 1.0.0, line 201). The two that matter for a wrong
  send are the look at Steam after it (B9) and the saved page being the page sent (B5); the rest are housekeeping.
  I did not check the remark that QA's runner will not start while `Contents` is there.
- Proof without Steam: the after-send check as a function over a canned answer, as in B9; the picture check with a
  page that names a picture not on `origin/main` must stop a run with no `--go`.
- Fix: call the `[img]` loop of `check_page` (123-130) from the four page-carrying tools; after a good `--go`, call
  the corrected `verify` for that one item and print the tag command with the commit from B3's stamp.

### p1-S6 Ids, titles, visibility and paths are written in many places, and two have drifted
  CONFIRMED  grade S2  lines: both
- Where: as listed by the reader; I checked every line number given for the two ids, the Loadouts and Quick Loot
  ids, the Unstable visibility and the stable title, and each is right.
- Case: the two drifts are real: Unstable going public reached send_unstable.py on v12 and retitle.py but not
  send_page.py or main's send_unstable.py (B1); the stable title reached retitle_stable.py but not retitle.py or
  release_1_0.py:53 (B6).
- Proof without Steam: grep the folder for `3848838351` and `3824968485`: one place each.
- Fix: one table in release_1_0.py next to `BETA_ID`
  (`ITEM = {"stable": dict(id=..., folder="ZeD-GUI", branch="main", vis="0"), "unstable": dict(id=..., folder="ZeD-GUI-Unstable", branch="bridges-12", vis="0")}`)
  and the send tools read it. A JSON file is only needed if stage_workshop.ps1 takes its url table (B4) from it.

### p1-S7 The written steps do not match the tools
  CONFIRMED  grade S2  lines: both (the same page on both)
- Where: main: DEVELOPING.md:247-250, 260-262, 267-273, 283, 290-292, 299-300, 316-318;
  ZeDUI/tools/release/RELEASE_1_0_MAP.md:15-16; RELEASE_CHECKLIST.md.
- Case: each quoted line is there. Two softenings: DEVELOPING.md:149-153 already calls the numbered beta steps and
  RELEASE_CHECKLIST.md history ("kept as the betas' history; where the two differ, follow this page"), so those two
  are labeled, not traps. The live trap is the pair of current lists: "every stable build also goes to Unstable"
  (B2), "visibility 3, Unlisted" for Unstable (B1), `retitle.py` as the titles tool (B6), `verify` taking a hidden
  Unstable as meant (B9), and no word on which checkout Unstable is staged from or on `--keep-page`.
- Proof without Steam: read the page against the tools after the fixes.
- Fix: rewrite the two lists from the tools once B1 to B9 are in; move the two old files to the archive.

### p1-S8 The item folders hold old workshop.txt files with live ids
  CONFIRMED  grade S2  lines: outside the repo (this PC)
- Where: `Zomboid/Workshop/ZeD-GUI/workshop.txt` (id 3848838351, title "ZeD-GUI - UI Overhaul [42.22 & 42.23]",
  visibility public, the Dec 4 page) and `Zomboid/Workshop/ZeD-UI/workshop.txt` (id 3824968485, title
  "ZeD-GUI [UNSTABLE] [v1.0.15]", tag WIP).
- Case: the game's own Upload sends what workshop.txt holds: `SteamWorkshop.SubmitWorkshopItem` calls
  `n_SetItemTitle(getTitle())`, `n_SetItemDescription(getSubmitDescription())` and the visibility (javap). So an
  Upload pressed in the game's Workshop window while a build sits in `Workshop/ZeD-GUI/Contents` would put the old
  title and the Dec 4 page on the live stable item. It needs a person to press Upload during the minutes a stage
  exists, and no step of today's flow opens that window: S2.
  The reader's second way to fix it is wrong: `getSubmitDescription` builds the text from the description plus the
  two id lines, so with the description lines emptied an Upload would send a page that is only those id lines.
- Proof without Steam: put the workshop.txt writer in a function and run it on a copy of the file; the title line
  must read "ZeD-GUI - UI Overhaul" and the description lines the page just planned.
- Fix: the reader's first way: after a good send, `send_stable.py` rewrites `title=` and the `description=` lines of
  `Workshop/ZeD-GUI/workshop.txt` with what it sent (`write_ws_txt`, release_1_0.py:256-266, with the old title
  taken out of `ITEMS`). Leave `Workshop/ZeD-UI/workshop.txt` alone until set_preview_gif.ps1 is gone (B10), then
  the folder can go to the archive.

### p3-S1 Waits are counted in drawn frames, so their length changes with the frame rate
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:36-37 and 52-72 (Q.tick on OnPreUIDraw; `s.left` counts frames).
- Case: the mechanism is as read: every wait and step is a count of drawn frames. Eleven waits allow 60 frames or fewer (the reader's list checked line by line). Run 123 drew about 46 frames a second in rt_sys (line 2216: 2034 ms, 94 frames), so 60 frames was 1.3 s there; at 300 frames a second it is 0.2 s. Not proven to bite: no run with the cap off was read.
- Game check: one run of rt_hud with the frame cap off; look for FAIL on the waits at rt_hud.lua:301, 388, 1587, 1611, 1955, 1979, 1993.
- Fix: the reader's change as written would shorten waits below 60 frames a second (60 sixtieths at 46 frames a second is 46 frames) and could make new flakes. Keep the frame count and add a floor on the clock, in Q.tick: `s.t0 = s.t0 or getTimestampMs()` when the step starts, and at line 71 `if not res and (s.left > 0 or getTimestampMs() - s.t0 < s.max * 1000 / 60) then return end`; for Q.step hold the step until both n frames and n sixtieths of a second have passed.

### p3-S2 Fade checks with a margin of one slow frame
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/qa/rt_hud.lua:2225-2240.
- Case: 2230 sets 9.9 s alone and 2234 reads one frame later needing alpha >= 0.999: the fade starts at 10 s (HF.FADE_MS 1000, 42/media/lua/client/ZeD/ZeD_HudFade.lua:27 and 89), so a frame of 101 ms or more fails it. 2235 sets 10.5 s and 2240 needs 0.4 to 0.6 one frame later: again 100 ms of room. The other lines the reader names have 200 to 300 ms of room against run times; not re-measured here.
- Game check: not showable on demand (needs a slow frame at that step).
- Fix: HF.alpha is computed from the clock when asked (ZeD_HudFade.lua:139-142), so read it in the same step: `S.hfIdle(9500); Q.check(S.hfA() >= 0.999, ...); S.hfIdle(10500); local a = S.hfA(); Q.check(a >= 0.4 and a <= 0.6, ...)`.

### p3-S3 rt_cards turns safe mode on in mid-script and wraps the game's craft action, for no check
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/qa/rt_cards.lua:1823-1877 and 1921-2042.
- Case: the block wraps ISGenericCraftStart.isValid and perform (1851, 1861), sets the safe mode option to On (opt:setValue(2), Sf.reread()), opens the game's own window, calls cancelCraft and prints only NOTE and SKIP lines: 15 NOTE lines in run 123 (699-714), no PASS or FAIL. One part of the finding is wrong: a throw inside it does not leave the rest of rt_cards in safe mode, because the step at 2037-2039 runs `pcall(H.rkCmpBack)` right after the block whenever S.rkArm is set, and the put-back runs it again (2442). Run 123 line 714 does show the rack left running after it.
- Game check: one run; fixed, no "NOTE rack Cancel" line is printed and `ZeD.Safe.on()` never reads true inside rt_cards.
- Fix: delete the two ranges and the lines that call their helpers: 1883, 1885, 1889, 1918, 1919 (H.rkUseNow, H.rkReq, H.rkWrap, H.rkUnwrap inside the Stop steps, which would throw once the helpers are gone) and 2442 (`pcall(H.rkCmpBack)`). Keep the Stop check itself (1909-1917).

### p4-S1 Waits are counted in drawn frames against things that take real time
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:36-37, 60-72 (frames only; Q.waitMs alone reads the clock); rt_inventory.lua:1611;
  rt_pad.lua:1363, 839.
- Case: frame cap off, 400 fps. rt_inventory.lua:1611 waits 1,500 frames = 3.75 s for a notice that stays 4,000 ms
  (ZeD_Moodles.lua:796): FAIL "the notice shows its few seconds and leaves" with the mod right. With three notices
  queued (12 s) it fails from 125 fps up. rt_pad.lua:1363 gives a transfer, a drink and a transfer back 2,400
  frames: 8 s at 300 fps. The other way, rt_pad.lua:839 waits 60 frames for nothing to open: 0.2 s at 300 fps, a
  weaker check. The tap claim also holds by the numbers (4 frames against the 400 ms hold, FocusManager.lua:161:
  a hold under 10 fps). No fps was measured.
- Game check: one run with the cap off: today these lines can fail by fps; after the fix their timing is the same
  at any fps (the notice line passes at 4 to 12 s).
- Fix (rt_kit.lua:67-72), max read as frames at 60 fps and never less than that in time:
```lua
if s.cond then
    s.left = (s.left or s.max) - 1
    s.t0 = s.t0 or getTimestampMs()
    local okc, done = pcall(s.cond)
    res = (okc and done) and true or false
    if not res and (s.left > 0 or getTimestampMs() - s.t0 < s.max * 1000 / 60) then return end
end
```

### p4-S2 Nothing in the scripts stops them on a real save
  CONFIRMED  grade S2  lines: both
- Where: ZeDUI/tools/qa/rt_kit.lua:25-30 (no save check); 42/media/lua/client/ZeD/QABridge.lua:165-167, 182-184
  (armed in any -debug game); the save test at QABridge.lua:174-175 guards the map reveal only.
- Case: a -debug game on another save (ZeD-Playtest is in Saves/Sandbox) and a script bumped by hand: rt_media sets
  the time of day (1187), places televisions and writes map notes; rt_inventory writes mod data. What stops it on
  a normal run: zedqa_run.ps1:742-746 refuses to run any script when the loaded save is not ZeD-QA (or the named
  ZeD-Shots- save). So only a bump outside the runner is exposed.
- Game check: one run of rt_kit.lua on ZeD-QA prints "kit ready" as now. On any other save it would print "FAIL
  the world is <name>" and the next script stops at its first line (not to be tried on a real save).
- Fix: the guard hell_kit.lua:27-29 already has, at the top of rt_kit.lua before `RT = RT or {}`. The kit is loaded
  by about 150 manifests, among them shot saves and one multiplayer run (mp_chatwin.txt), so it allows those:
```lua
local okWorld, world = pcall(function() return getWorld():getWorld() end)
world = tostring(world)
if not (isClient() or (okWorld and (world == "ZeD-QA" or world:find("ZeD-Shots-", 1, true) == 1))) then
    print("ZEDQA rtk FAIL the world is " .. world .. ", not ZeD-QA or a ZeD-Shots- save: the kit does not load here")
    print("ZEDQA rtk VERDICT FAIL 1")
    RT = nil
    return
end
```

### p1-S5 The byte limit is not checked for the Unstable page or for any change note
  CONFIRMED  grade S3  lines: both
- Where: ZeDUI/tools/release/send_unstable.py:27-40 (v12), 27-35 (main); stage_workshop.ps1:241-242.
- Case: true that `send_unstable.py` never calls `R.nbytes` and no tool measures a change note. The page is 2,858
  bytes against 7,940 and the longest note in the folder is 2,649, so nothing is near. The double quote is still
  caught, by `vdf()` (release_1_0.py:426-428). Not worth a change on its own; it comes free with a shared page check.
- Proof without Steam: a scratch copy of the page padded past 7,940 bytes, a run with no `--go`: it must stop.
- Fix: `R.check_page_text(page)` holding send_page.py:42-48, called by the four tools.

### p2-S7 The whole console.txt is read again every 2 seconds
  CONFIRMED  grade S3  lines: both
- Where: zedqa_run.ps1:387-409, polled every 1 s in a script (933), 2 s while loading; mp_client2.ps1:22, 59
- Case: the whole file is read each poll. The release test's console.txt is 439 KB, a small read. Only very long runs would feel it. Not measured.
- Fix: not worth a change now.

### p3-S4 State the scripts leave behind
  CONFIRMED  grade S3  lines: both
- Where: rt_hud.lua:808 and 89; rt_system.lua:1512; rt_hud.lua:938 and 1124; rt_kit.lua:217; rt_cards.lua:2182-2184.
- Case: each read as the reader says: 5 Woodwork XP added and never taken back (808; the reader calls it Carpentry, the perk is Woodwork), the speed set to 1 and not kept (89), the trip file emptied (1512), the kit's hold never let go (217), getMouseX and getMouseY swapped for up to 900 frames and put back at 2128 and 2193. One part is wrong: ISModalDialog.new is already restored in the put-back (rt_system.lua:2034, `if S.newWas then ISModalDialog.new = S.newWas end`), so that change is not needed. None of it changed a result in run 123.
- Game check: read Woodwork XP before and after one run of rt_hud: 5 higher.
- Fix: at 808 read the perk's XP first (`S.xp0 = S.p:getXp():getXP(Perks.Woodwork)`) and set it back to that value in S.putHalo (the setter was not checked against the 42.23 jar here); at 89 keep `S.speedWas = getGameSpeed()` and restore it in the put-back.

### p3-S5 The player's real settings: what the scripts touch and what protects them
  CONFIRMED  grade S3  lines: both
- Where: ZeDUI/tools/qa/rt_system.lua:350-372; ZeDUI/tools/qa/zedqa_run.ps1:1231 and 1248-1256.
- Case: as read: the script saves ModOptions.ini with a changed Style, writes its kept copy back and checks it line for line (372 and again in the put-back), and the runner keeps its own copy (zedqa_modoptions_keep.ini) and the key file. Run 123 also ran on its own cache folder (-cachedir=ZomboidWhole). No fault.
- Game check: none needed.
- Fix: none.

### p4-S3 Fails that would be the script's fault
  CONFIRMED  grade S3  lines: both
- Where: as listed by the reader; I read rt_media.lua:865-866, 1054 (exact alphas 0.30, 0.85, 0.55),
  rt_inventory.lua:876 (the clamp worked out again), rt_pad.lua:339-342 and 397-401 (exact slice names and counts),
  rt_pad.lua:364 and 1516, rt_media.lua:662-666.
- Case: all hold as read, and all are a fail by the script's own fault after a restyle or a new slice, not a hidden
  fault; exact slice lists are also a wanted alarm. The one clear slip: rt_pad.lua:1516 compares
  `ISDPadWheels.onShout == S.shoutWas`, and S.shoutWas is set at 364 only, so a jump to the put-back from before
  that step adds a second FAIL to the timeout's. The pcall point holds for -debug: the game's Lua main loop logs a
  thrown error itself (KahluaThread.luaMainloop calls ExceptionLogger.logException; pcall(int) has no logging of
  its own), and QABridge.lua:149-152 says the same. Whether a run without -debug still logs it I did not settle.
- Game check: not showable in one run (each needs a restyle, or a run that times out early).
- Fix: rt_pad.lua:1516: `(S.shoutWas == nil or ISDPadWheels.onShout == S.shoutWas)`. The rest: leave.

### p4-S4 State left changed for the scripts that follow
  CONFIRMED  grade S3  lines: both
- Where and case:
  - rt_media.lua:1738 then 1743 with 1417 and 1428: holds, only after a jump to the put-back from inside the guide
    section (1429-1600). S.g.style is read at 1428 after 211 or 444 forced Style to 1, so H.putGuide (1417) sets 1
    over the found value that 1738 had just put back. On a run that ends in time 1600 clears S.gBack first and
    1738 has the last word.
  - rt_inventory.lua:1413: holds on every run. `w._equipListExpanded = true` and S.eqExp (1403) is never put back.
  - rt_kit.lua:154-161 RT.takeBack: holds as read (hands and container only).
  - rt_kit.lua:26 RT.p read once: holds; a new character mid run is already a failed run.
- Game check: one run of rt_inventory.lua then `print(RT.cw()._equipListExpanded)`: today true whatever it was.
- Fix: rt_media.lua:1417: delete the line (the put-back step owns Style). rt_inventory.lua:1413: keep the line and
  add `w._equipListExpanded = S.eqExp` to the script's put-back. takeBack: before the container line,
  `pcall(function() local wi = it:getWorldItem(); if wi then wi:removeFromSquare(); wi:removeFromWorld() end end)`.

