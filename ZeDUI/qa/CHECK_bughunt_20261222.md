# QA to Build: the full bug hunt (Dec 22 2026)

**Where it ended (Dec 23, first hours):** 1.1.8 and 1.2.4 passed their release tests (CHECK_release_1_1_8_20261222.md,
CHECK_release_1_2_4_20261222.md) and are both live. Two parts were added after this edition: part 10, pressed in the
running game (bughunt_20261222/pressed_in_the_game.md), and part 11, after both went out
(bughunt_20261222/after_both_went_out.md), which has one new fault of grade B, map-1. What follows is the list as it stood
at 19:20.

Fifth edition, Dec 22, 19:20. New in it: **part 9 of read_of_fixes.md, the lists at rest: fifteen findings, all on 1.2, all in one tried patch (bughunt_20261222/tried_fixes_lists.patch). Please put it into 1.2 before its release test.** The stable line does not have them; its release test is running now on 753c59983. Your mends of the evening are read too, both lines, and are right.

Hermit asked for a bug hunt that reads everything and tests everything: code, logic and processes. Are they done clean, lean and stable? This is the list of recommended changes.

## The read of your fixes

Everything you changed on 1.2 from d9a51de3f to b6a6c61b0 was read line by line by readers who did not know your own checks, and every finding in the code was then tried again by a second reader. The list, with the place, the case, the fix and a way to see each: bughunt_20261222/read_of_fixes.md.

- The fixes hold. No fault of grade A in them. Of the 494 items asked for, 405 are done, 29 partly and 60 not, and most of those 60 need no change by the list's own words.
- N14 to N18 are in on both lines (67ad9a8d3, 2998b1540), and so are the five of grade B below.
- Five of grade B are new with the fixes, so they come before the next send:
  - craft2-1 Log stairs can't be built from the Build tab any more, and wooden stairs or a log wall stop halfway when he already carries a fair load.
  - craft2-3 Planks in the backpack he wears are moved out first: a wall takes 20 seconds in place of 5.
  - glue-1 After people made by hand in Last Ones Standing, his own character comes back in random clothes.
  - maps2-1 With search mode off, the Forage tab shows the figures of the last time it was on.
  - menus-1 The controller's weapon chord no longer takes the fresh one of the same kind from the bag.
- Eight smaller ones are new too, 21 older ones of grade B, S1 or S2 came up beside the fixes, 19 small older ones, and 12 in the translations.
- The stable line has every fix line that is not 1.2's own, but for one part of c01-B2 (WorldRoutes.lua, Check zone with two zones of one name).
- Your three commits after b6a6c61b0 (clicks under a see-through layer, panels at rest) are read too: part 8. The kept drawings hold. Three small ones are new with them (click-1, still-1, still-2: one line, four lines and three lines, all tried), and one older of grade B showed beside them: click-2, in the first tour a thing dragged or clicked with a small slip lands on the ground. Its fix is two lines in ZeD_Tutorial.lua. All four are on both lines but the two still- ones, which are 1.2's.
- Everything after them to 67ad9a8d3 and 2998b1540 is read: part 9. The two that matter most came with the lists at rest: Immersive Searching and Loot Tracker are no longer told of a container (press-1), and the wheel one crate too far and back, then a quick press, takes the other crate's thing (rows-1). tried_fixes_lists.patch has all fifteen, with a sim; tried_fixes_both.patch has two small ones for both lines.
- Still open and not in build_answer.md: pad-1 (B, both lines), the only one of grade B left.
- The 1.2 line and its tags are on this PC's one disk only. See the end of part 9.

What reading can't settle is in bughunt_20261222/to_see_in_game.md, 77 lines. QA goes through it with the release test, once both lines are frozen. **Say when they are.**

## QA's own scripts are mended

The faults of p2 to p5 in the runner, the kit and the release test are fixed and on main with this file. What it means for you:

- A fail inside a release script fails the script. A check that was skipped and may not be is a fail. A script that checked nothing is a fail. An error of ZeD's own outside every script is a fail.
- The runner does not start a release test when a static check fails (`python ZeDUI/tools/qa/static_checks.py`, ten seconds: the game's own compiler with and without -debug, and the guards).
- A run that is killed leaves nothing of the player's changed: the next run puts it back. The lock names its owner, so a dead run no longer holds the game.
- The runner needs zedqa_lib.ps1, beside it or in the tools folder it is pointed at. whole_run.py's changes to the runner were tried on it: all of them still find their places.
- After a change to a script that starts the game: `pwsh -File ZeDUI/tools/qa/runner_test/run_tests.ps1` (four minutes, no game, 141 checks).
- Seen in the game at 4K on main's code: 13 of 16 scripts pass. rt_kbmap fails until p5-B1 is on main (yours, on both other lines already). rt_windows fails on a fault of the mod's own that the old test could not see: pad-1 in read_of_fixes.md. rt_pad failed on a hand at the mouse; the runner now writes that down, and it passes.

## Two players on a server, 42.23

One script now drives a whole server run by itself: `mp_run.ps1 -Steps <list> -Report <name> -ZedDir <tree>` starts the test server, the admin's game and the second player's, plays the list and puts everything back (README, "On the test server"). First full run on 1.2 at fe024bd3f, 16:12 to 16:32: the trade from both sides, claims and safehouses, letters and the staff's cards. **No fault of the mod in it.** What failed was the old scripts' own (the same ones failed in November), and they are mended:

- 42.23's server takes the health cheat only from staff, so the second player can't wound himself for the doctor's test any more.
- A changed server option reaches the clients only after `/reloadoptions`. Your PvP log card sends it as it closes, so the mod is right; the test did not send it.
- The first Escape puts an open card away and only the second opens the pause menu. The test pressed once.

Then, on 0ea8d2ec6 and 67ad9a8d3: being kicked, being banned and refused, the leave screens, the rules at joining (asked, agreed, not answered and kicked after five minutes), a mute that lasts over a second connection, letters written off line. **No fault of the mod.** Still to run: what one player alone sees of a server, and the cards' pictures.

## The short answer

- Stable: mostly. The release test passes except for one check that is the test's own fault. The hunt found 20 faults of the top grade in the mod, and two more since this list first went up (N17 and N18). Seven faults are already fixed on both lines today (punch 327), and QA saw all seven work in the game on the 1.2 line (3c46d7c45). The rest are under Fix first, worst first. The top one can freeze the game. Since then your fix groups (13:15 to 13:49, with the compat group still to come in) name every fault of the two top grades in the mod on 1.2. QA has not read those commits yet.
- Clean: the code is, on the whole. Both lines compile, and no stray global or doubled event hook was found by script. The faults cluster in a few habits, listed under Patterns. Fixing the habit is cheaper than fixing each case.
- Lean: not yet. The biggest cost is one habit: screens that rebuild everything they show on every drawn frame.
- Processes: this is the weakest part. The tests can pass while a feature is missing or a click does nothing, and the send tools can put the wrong build or an old page on a live item.

## New since this list first went up

**Done on both lines in the evening (67ad9a8d3, 2998b1540).** Five faults are open. Please take them before the next send, in this order. The fixes are ready to apply, the same lines for both, and since the afternoon one patch serves both lines: bughunt_20261222/tried_fixes_1.2.patch (made on bridges-12 at 03618984c with your compat group a8a2f22f2 joined in; its one place in SPNCC.lua needs that group) and tried_fixes_main.patch (made on punch-nov30 at 5b20b0400). Ten files, one of them new. Take them straight from git, so the line endings stay as made: `git show origin/main:ZeDUI/qa/bughunt_20261222/tried_fixes_1.2.patch | git apply --3way`. It finds its places when lines have moved, and the words are under each fault too. On both lines the sims pass with the patch in. The sims are in bughunt_20261222/sims: please copy them over ZeDUI/tools/qa. Two of them, lifestyle_dj_sim and lifestyle_looks_sim, stop at the start today, for they do not load Lifestyle's new file.

1. N18 (A, both, in 1.1.7) The settings of every mod that is off are lost when ZeD saves one of its own. One change to the theme, or a press on the Equip tab's list or doll button, is enough. It is the game's own fault on 42.23, but ZeD saves far more often than the game does. Seen in this PC's own settings file and in the game, and right with the fix, which also brings back what had run together.
2. N17 (A, both, in 1.1.7) New game can start a world without the player's mods. Open a server's settings, change nothing, pick New game from the menu bar: the server's mods are still the ones loaded. Rare, but it can't be put right afterwards. Seen in the game, right into the new world, and right with the fix.
3. N15 (B, both, in 1.1.7) A tab scrolled out of the strip's sight can't be opened by its key, by the wheel or by a button. Seen in the game, and right with the fix. It is also why Skills and Radio failed in your noon release test.
4. N16 (B, both, in 1.1.7) New server settings are lost, and every mod goes off at the main menu, when ZeD is not among the mods picked for the server. A new server starts with none picked. Seen in the game, and right with the fix.
5. N14 (C, both, came in with punch 328, so in no release yet) After Apply answers a held move at the main menu, the next Back in Options makes that move again (Mods opens, or Quit asks). Seen in the game, and right with the fix.

Three more are in 1.1.7 and already mended by you in the compat group. QA read those three commits, and they are right:

- LS1 (your c46-B2, 64f3919b0) With Lifestyle's Dec 21 update the mod's own notes come up in giant letters no one can read. It meets players whose text is 26 px or larger and who leave "Keep other mods' notes in Messages" off, as it is for a new player.
- LS8 (c46-B1, 6a996b0ec) The Lifestyle folder at the main menu flickers: four pictures a second at 120 frames, and nothing at all in a third of the frames. More than three flashes a second is over the usual limit for people sensitive to it. Your 3.2 seconds is the truer count: the mod's menu counts ten a second.
- LS2 (c46-B3, e9387be90) Safe mode, or ZeD's windows turned off, while the DJ booth is up leaves the mod's deck too small, and its Close button can't be pressed.

With QA's own form of six of these (N14, N15, N16, LS1, LS2, LS8) laid over 1.2 at d9a51de3f the full release test passed 17 of 18 at 4K, and the one line that failed is nearbyLootKey.

The N ones are at the end of fixes_and_new.md, the LS ones in lifestyle.md.

Fixed by you since, and read by QA, no fault in them:

- N3, N4, N5 and N7 (punch 328). QA read every line of punches 325 to 328, to d9a51de3f, and pressed through the main menu's part in the game: Join keeps what was typed and forgets the password, streamer mode, Host, and the question on leaving the server settings (19 checks, all pass). ZeD_FormCard's mouse was not pressed in the game.
- c19-B4 Load a setup brings the Nearby loot key back (c67185f79, 9583e27be).
- c53-O2 The 32 font files nothing loads (0f0dcaa64, d9a51de3f).

Everything else up to b6a6c61b0 is read too since: see The read of your fixes.

Your noon release test (00_rt_nodebug_watch, 9 of 16), line by line:

- Skills and Radio: N15. The frame catcher gave the Character window four extra pages; e0d1be875 stopped that.
- Water, wash, kiln and rack look like the place the save stands in, not the mod. nearbyLootKey is the test's own (p3-B1).
- The two fade lines in rt_hud (gone 14.1 s after the close, and a mood going away): not a fault. Without -debug the game does not turn God Mode on (setCheat asks the player's role first), so that character has moods of its own, Heavy load among them, and a mood that changes brings the HUD back, as it should. With God Mode off and no other mood moving both steps pass in the game: gone 10,972 ms after the close, and Thirst going away wakes nothing. For a run without -debug, empty the bags and set the stats before those two steps.

## What is left

Counted by the ids your commits, comments and sims name, on bridges-12 with the compat group in (491 commits since the morning's 1e0345559). An id nobody names may still be done.

- The mod, top two grades: only the five above. p6-B2 is for 1.1.x alone and is on punch-nov30 now.
- The mod, grade C: N11 (Looks: Save outfit writes over a saved outfit with no question), c01-B3, c04-B4, c07-B3, c08-B3, c13-B4, c17-B1, c17-B2, c27-B2, c29-B3, c35-B4, c39-S8, c43-B4, c48-B7, c53-O3.
- The mod, S2: c19-S1, c26-S1, c34-S2. S3: 49 of them, none of which has to be done.
- The send tools and the written steps (all of p1 but the visibility fault): yours, **with a tried version ready to put in**: bughunt_20261222/tried_send_tools.patch and the note beside it. p1-B4 is done (8e4974b65).
- The runner, the kit, the release test and the other test scripts (p2, p3, p4, p5): done by QA, see above. whole_run.py (p2-B3), QABridge.lua (p2-S5, p2-B11) and the send tools stay yours.

## Hermit's answers on the six small calls, Dec 23

QA asked him in QA's own session, with a recommendation for each. His answer: "Yes, all six". Each goes in on both lines. The cases and the places in the code are in bughunt_20261222/mod_bugs_small.md under the ids.

1. c08-B3, the filter on a crate: only crates the player filtered keep it. Drop the `save(S)` in sync (InventoryFilter.lua), and correct the header and sync's comment, which describe the old way.
2. c13-B4, Open window and Close window on the car's part card: take both out, with their rows in the verb tables and in runVerb.
3. c29-B3, the infection odds page: First Aid 10 opens it, by the three lines in F.has. Correct the header's line on volume I.
4. c43-B4, the World window: it keeps opening on Loot. Drop activeTab, drawerMode and drawerOpen from what is saved for a fresh open, and correct the comment at the restore. The Character window keeps its tab as now.
5. c48-B7, This Is Your Life's journal: no change. Closing it sets normal speed, as the game's own guide does.
6. c04-B4, the right-click menu: in the English pass a group word counts only at the start of a word, in the lookup and in englishCategory. The localized pass stays as it is.

What to look at after: for 6, "Treat Problem", "Turn Headlights on" and "off", "Turn AC/Heater on" and "off", and that Eat, Drink, Read and the light switches sit where they did. For 1, that a crate the player filtered still opens filtered and that Clear holds. QA presses all five in the game with the release test of the next 1.1.x.

## What was done

- The mod's code on 1.2.3 (bridges-12, 1e0345559) was read whole, all 490 Lua files, in 59 lots. 1.1.7 (main, 5bde798e6) was read by its differences. The release tools, the runner and the release test's scripts were read. The other QA scripts and the sims were not.
- Every finding then had a second look by someone told to disprove it. 555 stand (476 in the mod, 79 in the processes) and 34 were thrown out.
- 5 of those are the same fault found twice, and are marked so.
- A third pass then tried each serious fix on copies of both lines, looked for more of each bad habit, and checked this report. It found 13 new faults. For 12 of the fixes it gives a better form. Where fixes_and_new.md and another file differ, fixes_and_new.md is right.
- The worst ones were shown in the game (42.23.0, 4K).
- Four full release tests on 1.2.3 today (normal text and Large text in a 1280x800 window; High contrast with Large, and Light with Lite, at 4K), and one more at 4K on 3c46d7c45 with punch 327 in it. Every script passed each time but rt_system, whose one fail is always the nearbyLootKey check (p3-B1); in Lite it names nearbyLoot too. No error from ZeD in any log.
- The last run had the frame cap off, checked inside the game at the start and the end: 72,244 frames in the whole test, average 7.3 ms, half under 5 ms, 95 of 100 under 17 ms, 99 of 100 under 23 ms. 16 frames took 100 ms or more, the longest 753 ms; which step made them was not logged, and the test opens every window and takes pictures. Debug was on, which overstates ZeD's cost. (Asking for no cap in options.ini does not stick; switch it off from Lua.)
- The sims: all 390 on 1.2.3 and 310 on 1.1.7 were run. The ones that failed in the first pass did so because that copy had no docs or git history; the 1.2 ones, run again on 3c46d7c45 from a full copy, pass (1.1.7's were not run again). Three have nothing to run against here (luaconsole93 is not built, Summer Car and Wounds Overhaul are not on disk). Two stopped because Lifestyle itself was updated on Dec 21: its windows now scale themselves through a new file, ISUI/LSUIScale.lua, which the sims did not load. Corrected copies are in bughunt_20261222/sims. lifestyle_looks_sim passes; lifestyle_dj_sim kept two fails, and they were a real fault (LS2, mended since).
- The afternoon's runs: the release test once more at 4K with the cap off, on d9a51de3f with six of the new fixes laid over it: 17 of 18 scripts pass, rt_system has 194 pass and 1 fail (nearbyLootKey), and no error from ZeD. Its frame times are not worth comparing: other sessions had the processor at 35 to 87 percent when it was looked at just after the run (42,904 frames, average 13.0 ms, against 7.3 ms earlier today). A fair comparison on a quiet PC is still owed.
- The main menu's side of punch 328, the tab keys, Lifestyle's folder and all eight of Lifestyle's pages were pressed through by script, and each new fix was run without it and with it. The scripts are in ZeDUI/tools/qa (ig_328, ig_tabkey, mu_328, mu_optback, mu_newserver, mu_newserver2, mu_srvleave, mu_srvleave2, mu_lsfolder, and the corrected lifestyle_ ones).

Grades. A: loses something, takes the interface down, or acts on the wrong thing. B: a feature is broken or wrong. C: small. S1: a frame cost a player can feel. S2 and S3: smaller costs.
The mod's count, before the third pass: 17 A, 68 B, 157 C, 9 S1, 95 S2, 130 S3.
The word in brackets after an id is the line it is on: both, 1.1 or 1.2. Where, why and the exact fix for every id are in the folder bughunt_20261222 (fixes_and_new, mod_bugs_serious, mod_speed, mod_bugs_small, processes, lean, extras, and lifestyle for LS1 to LS11). Line numbers are 1.2.3's.

## Done today, and seen working in the game (3c46d7c45)

- c13-B1 the trailer's animal card, c02-B1 Create zone (one zone, the question closes, right-click comes back), c38-B1 Lock then Done, c38-B2 a paper opened over a notebook, c15-B1 the fluid card's question, c40-X1 the Messages buttons (four pressed, four answered), c40-B1 the guide's Next.
- QA also read the fixes beside the third pass's warnings. None of the traps it found is in them.
- p1-B1, the visibility fault in the send tools (5b52ccc68).
- N3, N4, N5 and N7 (punch 328), later the same day. Lot c28 calls ZeD_FormCard's mouse fine; that is wrong, N4 is right.

## Fix first, in the next 1.1.x (and on 1.2)

Seen in the game today:

1. c36-B2 The error reader feeds on its own error, and the game freezes. A mod throws, then asks a question that gets answered, then throws again: the new error is filed onto the question, which has no count. That throws, the throw is itself a new error, and the same text is read again on the next frame with more added each time. In the game: errors 6 to 1,218 and ZeD stepped aside. It does not stop there. Ten minutes later the game drew one frame in 20 seconds. ZeD_Messages.lua:623-633 and 670-698. Fix: clear `pending` before filing, and find the error card by `k == "err"`, not by its place. (QA put the answered question in the list by script; the errors were real.)
2. c50-B4 An endless loop when another mod wraps a function ZeD wraps. Prompts.lua:57-84 and ContextMenu.lua:236, 274-281 put ZeD back on top of a wrapper that already calls ZeD. In the game, with a stand-in for such a mod: one question went 500 calls deep and was still going. By the code, Hardship: Bonds hangs the game when the resolution is changed in Options, or at any question while ZeD is in safe mode, and Neat Building before ZeD with SaucedCarts after it ends every right-click in the world in a stack overflow. Use the corrected fix; the first one breaks other mods' menus.
3. N1 The fire card burns recipe clippings. ObjectCardFire.lua:223 asks for getTeachedRecipes, which 42.23 does not have, so nothing that teaches a recipe is kept. In the game: a clipping teaches 1 recipe, the method is missing, and the clipping is in the game's fuel list, so All fuel takes it. Light can pick clippings and recipe magazines first. Fix: getLearnedRecipes. The sim passes because its stand-in items have the old method; rename it there too.
4. c16-B1 and c10-B3 Clicks go through. The object cards and the item card read the mouse themselves and never ask what is on top, so a click on a window or menu over a card also presses the card. Seen: the Character window over an object card, one click, the card under it closed. (The mouse was stood in for by the script; the item card was read, not run.) ObjectCards.lua:1796-1838, ItemCard.lua:1443-1646. Ask the window's pointerOn(), and take only a press that began on the card.

Read more than once, not shown in the game:

5. N2 A click in the pause window's own menu also presses the pause button under it, Save and quit included. ZeD_MainMenu.lua:2854. The same cause as 4.
6. c29-B1 A key changed in ZeD's keyboard map is lost at the next start: on 42.23 the file helper writes to the mod storage folder, not the game's keys file. This PC has both files. The test reads the same wrong file, so it passes. Fix: the game's own file object (GameFile.KEYS_B42), written as in fixes_and_new.md. Do not use saveKeys; an error half way cuts the player's keys file short.
7. c34-S1 Load game: Delete, then Return, deletes the save though the mark is on Cancel. ZeD_MainMenuSaves.lua:966-969. In Memoriam has the same lines and needs the same fix.
8. c32-B1 Discard changes on a save's or a server's mod list writes the main menu's order over it. ZeD_MainMenuMods.lua:795-819.
9. c35-B2 Edit spawn points opens empty on 42.23 though the file has points. Save stays gray, but a player who fills the page in again as it asks writes over the points that were there.
10. N3 Server settings: leaving by the menu bar, a desktop icon, Continue or Quit dropped every unsaved edit with no question, and so did the Options screen (N5). Both fixed today in punch 328.
11. c34-B1 Discard does not put back a mod's key, and the next Apply saves it.
12. c09-B2 Take all under one column can empty another when two containers share a key (stacked crates, two bodies on a square).
13. c42-B2 A Workshop description loses words by going through the editor (quote authors, tables in capitals, stray text in tables).
14. c51-B1 On a server one player can push every waiting letter out of an offline player's mailbox. c11-B2: marks on a paper map never reach the server. c34-B2: Find on the Invite page undoes an Allow or Deny.
15. c49-B2 Another mod's fault can still take all of ZeD down. Nothing on this PC sets it off today; it needs a mod update or a third mod. See Patterns, 3.

Not of the top grade, but small to fix and worth taking along: c44-B6 (on any server a quick note is never written; delete ZeD_WriteNoteAction.lua:160), c35-B1 (Back on Traits leaves the player connected to the server), N4 (the mouse did nothing on the Sharing card and the Edit item card; fixed today in punch 328).

And for 1.1.x alone, already fixed on 1.2:

- p6-S1 The slow frame each second on the Craft and Build tabs with a big recipe list: 9f90a5b83, with the one CraftingCore line from 00923f24f.
- p6-B1 70 lines untranslated in all 27 languages: copy 1.2's UI.json files for the languages other than English.
- p6-B2 Draw On The Map's tools on a paper map: copy DRAW_ON_MAP.lua.
- p6-L2 Five small mod fixes copy over alone (9694ada02, d6e10075f, d5c93599f, 6b0f10f35, e416d7d0c). Three more need ZeD.StepAside.ownerOfFn carried first; 280c7c14d without it throws on the first open of the Mods screen. See extras.md.
- Nothing on main is missing from 1.2.

Before 1.2 goes stable: c05-B1 (the Enable skip: two causes, both need fixing), c37-B1 (Moodles in Lua never turns on), c39-B1, c32-B3, c32-B2, c36-B6 and the 62 lines 1.2 still lacks in all 27 languages (p6-B3).

## Speed: do these first

A drawn frame here is one drawing of the interface. The game draws the interface at its own rate (uiRenderFPS, 60 on this PC), not once for every frame of the game, so at 120 frames a second these costs land on about every other frame. They show as uneven frames more than as a lower average.

- c04-S1 (both) The list menu works out its heading again every frame, with a 25-square scan
- c24-S1 (both) The list's controller stops are rebuilt for the whole container on every scrolled frame, for mouse players too
- c31-S1 (both) Join reads the saved servers from the game's database twice every frame
- c32-B2 (1.2) Sort by Added, Updated or Kind sorts the whole library with the game's slow table.sort (over a million compares at 1,500 mods)
- c32-S1 (both) A folder's box turning a big folder off runs the game's whole-library refresh once per mod
- c33-S2 (both) The turn-off safety check walks every active mod each frame
- c34-S3 (both) Sandbox Find reads every setting on every page each frame
- c36-S1 (both) The turn-off grade walks every active mod on every draw [the same as c33-S2]
- p6-S1 (1.1) Craft and Build tabs on stable: one slow frame a second with a big recipe list, and a hitch on first open

Timed today: c04-S1, the right-click menu's heading, is worked out again on every drawn frame. Beside 100 things on the floor that is 8.2 ms each time the interface is drawn, and on plain ground 0.55 ms. (Debug was on, which overstates it.) Work it out once in open() and again in refreshTree. The case with a big mod collection is c32-S1, c33-S2 and c36-S1: the turn-off check walks every active mod each frame.

c31-S1 is worse than the reader said: `#getServerList()` runs twice a frame on the Join screen, and each call builds a picture for every played account. By the code that is about 30 MB of video memory a second while the screen is up. Not measured.

## Patterns: fix the habit

1. Rebuilt every frame. Most of the S1 and S2 entries are a page that makes its rows, words or measures again on every drawn frame. One shared helper (keep the result until its key changes: scroll, width, data stamp, text size) used in the list below would take most of them away.
2. A press kept as a table. A window that rebuilds its rects each frame must compare ids. Messages and the Simple guide are fixed, and ZeD_FormCard since (N4).
3. ZeD.logOnce counts as a fault every time it is called, not once. A fault that repeats for two seconds, 15 times or more with no gap over a quarter second, takes ZeD down for the session. So another mod's bad data in anything drawn every frame can do it; a fault once a second cannot. Add a quiet twin (print once, no fault) and use it wherever the fault is another mod's. The full list of places is in extras.md.
4. Reading the mouse raw. Anything that polls the button needs one shared "is anything over me" test: the cards (c16-B1, c10-B3), the pause window (N2), rolled-up halves, six scroll bars and drawing an animal zone (all in fixes_and_new.md).
5. `rawget` on a game class. On 42.23 it falls through to the class, so "has this mod drawn on it" answers yes or no wrongly. Three uses are wrong today: c36-B6, c37-B1 and Overrides/ForagePins.lua:178. All 84 are sorted in extras.md.
6. The file helpers. On 42.23 mod files go to the mod storage folder. Anything meant for the game's own file must use the game's file object (c29-B1). The other half: 16 game calls are skipped by version number as refused, and the installed 42.23 refuses none of them (c34-S2); that is what empties the spawn page in c35-B2.
7. Stand-ins that have what the game no longer has. The fire card's sim passed on a method 42.23 dropped (N1). A sim's stand-in items should be checked against the game's own method list.
8. The 200 local limit. Settings.lua's main chunk went over it the same day (dfa525fd5): with -debug the game skipped the file, so ZeD had no settings in every test run. Fixed in 164c28c05 and f0abaab77, with a check that counts them (debug_locals_sim.lua). It passes on both lines, on 1.1.7 (198) and on 1.2.3 (199), so no player had it. FocusManager's _handleSpatialNav has 8 left, WorldWindow's drawWorldContainerStrip 13 and InventoryRenderer's main chunk 19 on 1.2. KCheck cannot see the debug limit; the one-line fix is under c19 in extras.md.

## Release tools and tests

Already done today: the visibility fault (p1-B1), in 5b52ccc68. Thank you.

The frame readout in QA's pictures and reports now counts the game's own frames (your find): zedqa_run.ps1 on main has it, and whole_run.py works with it as it stands. Your own patch of that line in stage() can go whenever you like: a line already changed is left as it is. The Mac runner has it too.

Points 1 to 3 are written and tried (Dec 22, 17:10): bughunt_20261222/tried_send_tools.md says what is in it and how to put it in. Before the next send, please.

In this order:

1. Tie a stage to its branch. The stage script writes a small stamp (branch, commit, version, clean or not) beside the staged folder, and both send tools stop unless it matches the item, the version and the branch they run from. That closes p1-B2, B3, B7 and S4. The written steps in DEVELOPING.md still say to send every stable build to Unstable; cut that.
2. Read the live page before writing over it, and stop with the lines that differ. Hermit edits pages on Steam (p1-B5).
3. Take away the old tools that can still change live items: retitle.py (it would name the stable item "ZeD-GUI [STABLE] [v1.0]"), release_1_0.py's 1.0 day commands, set_preview_gif.ps1 (p1-B6). make_vdf.py uploads nothing, but it is dead too (p1-B10).
4. Fix the nearbyLootKey check (p3-B1, two lines, given in processes.md). It has failed at every send since 1.1.4 and is waved through by hand, which hides any new fail in the same script.
5. Count skips. A missing feature becomes a skip and nothing reads skips. Give each script a list of skips it may have; any other skip is a fail (p3-B2, B10, p4-B5, p5-B4).
6. Make a fail fail. A script's own FAIL line, a ZeD file that throws at load, and whole_run.py's lost result all end in exit code 0 (p2-B2, B3, B4, B9). One saved report reads 2 of 2 pass while ZeD_MainMenuServer.lua threw at load. For the load check match `MOD:ZeD` with "Exception thrown"; every clean run has about 13 of the game's own errors.
7. Press, then wait a frame, then let go. The tests call the button's function when the press does not land, or press and let go in the same frame. The Messages check calls the button's function outright and the guide's check only opens the window, so their dead clicks passed. The same habit is in p3-B8, p4-B3 and p5-B5. Your new click_across_frames_sim is the right model.
8. "On screen" checks must fail when they saw nothing (p3-B3, B4, p4-B2, p5-B6).
9. Keep what a run changes on disk, not in memory, and put it back at the start of the next run (p2-B8). A run whose game is slow to quit can leave Hermit's real mod list changed. The process stops must check the program's name and start time before stopping anything (p2-B6).
10. Give 1.2's features checks of their own: the 1.2 release test has none (p5-B3). Put the look runs and the small screen run back in what is run before a send (p5-S1).

## Lean

- extras.md and lean.md hold every dead piece with the second look's word on it. Follow the "Second look" part: a few things the readers called dead are still used (c14-L2, c14-L3, part of c16-L1, part of c24-L2, c09's buildContainers).
- 32 unused font files, 2.0 MB of the download (c53).
- mod.info's url points at Unstable on both lines (c53); stable's should point at its own page.
- About 880 of the 2,439 QA files are one-off scripts that could move to archive. That count was not checked a second time.

## Not checked

- No real mouse and no real controller: the game checks called the handlers or stood in for the pointer.
- 1.1.7 itself was not run for this hunt. Its faults rest on the same code being there.
- No server, no second client, no split screen in the game, no language but English, no long session, and no save or settings carried from 1.1.7 to 1.2.
- Most of the QA scripts (picture and probe scripts) and the art generators were not read.
- c12: a click on the drawer's own map may never reach the buttons drawn over it. It needs one real mouse click: open Maps in the drawer, open the key panel, press one of its buttons.
- A big collection's right-click menus were not run today.
- Lifestyle's ball at the main menu was not picked up and thrown with the mouse; the folder's button throws it, and that is right.
- The same kind of loss as N17 or N18 in other mods' own files was not looked for.
- Unsure, and left so:
- c01-B5 (both) Multiplayer: a run judges "left undone" from the client's copy the moment the action ends (not checked)
- c19-B2 (both) Stop on a general station still goes the way that was found not to work on machines
- c19-B5 (both) A mod's oven handler that fails after sending makes ZeD send the toggle a second time
- c32-B8 (both) A throw inside the game's accept leaves the leave question off until the screen is opened again
- c44-S3 (both) (not checked) A stop without a numeric w or h throws inside the D-pad move
- c47-B2 (1.2) RealismV: the body rows are built from the mod's data with no guard, every frame, in the Character window's draw
- c47-B4 (1.2) RealismV: the wrap of the mod's rollAndApply drops its arguments and its return value
- c53-O4 (both) versionMin says 42.17.0

## The third pass's new faults, and N14 to N18

- N1 (A, both) The fire card no longer protects recipe clippings and recipe magazines: All fuel burns clippings, and Light goes to them as if they were plain paper
- N2 (A, both) A click in the pause window's own menu also presses the pause button under it, Save and quit included
- N3 (A, both) Server settings: leaving by the menu bar, a desktop icon, Continue or Quit throws away every unsaved edit with no question [taken, punch 328]
- N4 (B, both) The map mark's Sharing card and the admin's Edit item card ignore the mouse: no choice, no Accept, no Save [taken, punch 328]
- N5 (B, both) Options: leaving by the menu bar, a desktop icon, Continue or Quit drops the changes not applied yet with no question, and a changed key still shows as if it were set [taken, punch 328]
- N6 (B, both) Console scratchpad: saving a second snippet with the same first line replaces the first one, silently
- N7 (B, both) In-game mail: Back or B on a half-written letter drops it with no question, though the desk's Mail asks [taken, punch 328]
- N8 (C, both) A click on a window lying over a rolled-up half unrolls the window underneath
- N9 (C, both) Six scroll bars answer a press on a window that covers them
- N10 (C, both) Drawing an animal zone starts when the player drags any window other than Character or World
- N11 (C, both) Looks: Save outfit writes over a saved outfit with no question, and offers the loaded outfit's own name
- N12 (C, both) Console scratchpad: clicking a snippet throws away the script being typed
- N13 (C, both) Sandbox: Save as preset writes over a preset of the same name with no question
- N14 (C, both) Options: a move answered with Apply is made again by the next visit's Back [new with punch 328]
- N15 (B, both) A tab scrolled out of the strip's sight can't be opened by its key, by the wheel or by a button
- N16 (B, both) New server settings are lost, and every mod goes off, when ZeD is not among the mods picked for the server
- N17 (A, both) New game can start a world without the player's mods
- N18 (A, both) The settings of every mod that is off are lost when ZeD saves one of its own

## Lifestyle's Dec 21 update

- LS1 (B) [mended since, 64f3919b0] Lifestyle's top-right notes come up in giant, cut-off letters at game font size 26 px and up
- LS2 (C) [mended since, e9387be90] Turning on Safe mode, or handing ZeD's windows back, while the DJ booth is up leaves the mod's deck too small for its controls at larger text
- LS3 (B) The new S3 robot is listed as livestock in ZeD's Animals tab, with raw text for its species
- LS4 (B) The trailer card offers the S3 robot for loading, and the button does nothing
- LS5 (C) The new robot management window fills a 4K screen with ZeD at the default font size
- LS6 (C) Lifestyle's own windows scale differently with ZeD than without it
- LS7 (C) Two new robot actions read only WORKING on ZeD's action bar
- LS8 (B, both, also with the old Lifestyle) [mended since, 6a996b0ec] The Lifestyle folder at the main menu flickers: four pictures a second, most of them shown before they have loaded
- LS9 (C) The DJ check stops because it never loads LSUIScale, and one of its checks expects the old fixed deck size
- LS10 (S2) lifestyle_looks_sim.lua stops before its checks with the new Lifestyle
- LS11 (S2) lifestyle_sim.lua tests the note against stand-ins, so it passes while the real note is broken

## Every other serious bug in the mod (B)

- c01-B1 (both) Animals inside a hutch drop out of the zone count, the totals and the alerts
- c01-B2 (both) Two zones with the same name share one page: the second zone's row opens the first zone
- c02-B5 (both) Split view: the zone drawing is shown and picked for player 1 only
- c03-B1 (both) A wall or stairs build throws away the materials the Build tab just queued to fetch
- c04-B2 (both) The chosen base is kept as a place in a list that is sorted again every second
- c05-B1 (1.2) Recipe card: controller Down and Up skip card rows that are out of view (the known fault, confirmed and widened)
- c05-B3 (both) Half card (stacked view): the mouse wheel scrolls the hidden list, never the recipe card
- c05-B4 (both) Half card (stacked view): choosing an alternative opens a list that is never drawn
- c06-B1 (both) A thing worn at a body location ZeD does not list is missing from the equipment pages (the inventory list still shows it)
- c06-B2 (both) A double-click on a hand's row unhooks a belt weapon from its belt slot and leaves it in the hand
- c08-B1 (both) A drag flicked off an add-on's grid and let go within a quarter second is treated as a drop on that grid
- c08-B2 (both) Identity card: Body hair reads "None" for every character, chest hair or not
- c09-B1 (both) Side-by-side columns: a click on a sort heading of the rightmost column is undone on the next frame
- c09-B4 (both) The picked line counts a closed stack as one thing when the pick is not in the last column
- c10-B1 (both) A lighter, battery or thread card never shows how much is left (getUsedDelta is not on drainables in 42.23)
- c10-B2 (both) Wash on a garment that is in a bag, a crate or on the floor walks to the water and then does nothing
- c10-B5 (both) The recipe preview's fact rows come from the old card: English only, hunger and thirst off by one, unhappiness shown as "Boredom"
- c11-B1 (both) Journal > Recipes: the "can make" answer is wiped twice a second, and the first 15 rows sort out of place
- c12-B1 (both) Side list rows that are scrolled out of sight still take clicks, over the toolbar and the band
- c14-B1 (both) The mouse wheel on the older scroll bars moves 5% of the list per notch, whatever its length
- c18-B2 (both) A radio name with a period in it loses everything before the period
- c19-B1 (both) A click on the station header presses buttons that are scrolled out of view under it
- c22-B1 (both) The pad's place on the belt is a box number, and nothing moves it when the row is laid out again
- c23-B1 (both) Car radio: the controller's focus mark on a key is drawn above the key, by the height of the close-box lid
- c24-B1 (both) A scroll bar press let go outside the list leaves the bar dragging
- c24-B2 (both) With several containers side by side, only the last column's scroll thumb can be dragged
- c25-B1 (both) A controller cannot send a typed chat line
- c27-B1 (both) The heater can be on at temperature 0, where the game neither heats nor cools, and the dash still shows heat
- c28-S6 (both) A draw handler another mod adds late is cut by the error box's clip
- c29-B1 (both) The keyboard map saves keys to ZeD's own copy of keysB42.ini on 42.23, not the game's file
- c31-B1 (both) Join: the game's own upkeep of the public server list never runs
- c31-B2 (both) Documents: the Return that confirms a rename also opens the note
- c31-B3 (both) Documents and Mail: the list does not follow the controller
- c32-B3 (1.2) Right-click on a mod with Sort by kind on and no folders opens the menu for a different mod
- c32-B4 (both) A Workshop download finishing while the screen is up wipes the record of unsaved changes
- c33-B1 (both) Right-click on a mod row opens the separator's menu when a separator (or a dimmed row) is picked
- c33-B2 (both) A controller cannot pick a color in the Mods window's palette
- c33-B3 (both) A mod moved under an off separator is said to be off, and shown as a dimmed row, when the save kept it on
- c34-B1 (both) Discard does not put back a mod's key binding, and the next Apply saves it
- c35-B1 (both) Back on Traits while joining a server shows New Game and stays connected
- c35-B2 (both) Edit spawn points opens empty on 42.23 for a region that has a file; filling it in again and saving loses the points that were there
- c36-B1 (both) Messages window: a mouse click on any card button or band button does nothing [the same as c40-X1] [fixed today, seen working]
- c36-B3 (both) Mods screen Auto order no longer matches the game's own Auto sort
- c36-B4 (both) On 42.23 the helper's held file copies are frozen and still load over the mods' newer files
- c36-B6 (1.2) "Drawn on by" tabs: rawget on a game class falls through to its parent
- c37-B1 (1.2) Moodles in Lua support never turns on: the handle test uses rawget, which answers with the class's render
- c37-B2 (both) The Mods screen's Sandbox tab misreads every mod that writes several fields on one line
- c39-B1 (1.2) A mod's controller button on the seat picker always fails, and three presses turn the mod's keys off too
- c39-B2 (both) A speed key restarts the game behind the studio
- c40-B1 (both) Simple guide window: mouse clicks on Previous, Next and the startup box do nothing; no hover anywhere [fixed today, seen working]
- c40-X1 (both) Messages window: a mouse click on any button does nothing (Mark all read, Copy, Delete, Open in Mods) [fixed today, seen working]
- c41-B1 (both) Dying with a trade open leaves the game's trade guard on for the next character
- c41-B2 (both) The shipped list of the game's Lua files is for 42.22; the game is 42.23
- c42-B1 (both) The worn watch's alarm keys never tell the server
- c42-B3 (both) The watch shows the alarm at H:00 whatever its minutes
- c42-B4 (both) The description count is in characters; Steam's limit is in bytes
- c43-B1 (both) The saved width creeps one pixel on every open at some scales (1080p with Large text among them)
- c43-B2 (both) Bodies and car boxes are never opened up by ZeD's own scan, so a fresh corpse can show only its clothes
- c44-B2 (both) While the game is paused the input mode never updates, so A, X, Y and the bumpers can be dead for the whole pause
- c44-B6 (both) A quick note is never written on a server or a hosted game: ZeD_WriteNoteAction lives in client/ only
- c46-B2 (both) With large text, the Lifestyle note ZeD re-sizes is scaled a second time by the mod and moves back up toward the watch
- c47-B1 (both) Mask Filter Indicator: in split screen the second player's mask box opens a menu that acts on player one
- c48-B1 (both) SPNCC first look: the game is paused, so ZeD's paused glass covers the tab and Save cannot be pressed
- c48-B2 (both) SPNCC: the mod's window is swallowed when ZeD's Character window cannot open
- c48-B3 (both) SPNCC in multiplayer: after Save the tab goes back to the old picks, and the next Save undoes the first
- c50-B2 (both) Hiding the left column drops two things the game draws from it: the Place Item key help and the Display FPS text
- c51-B2 (both) The log ring loses a busy account's newest lines while its older ones stay
- p6-B2 (1.1) Draw On The Map: its tools do not come up on a paper map on stable, so the mod's Drawing Paper cannot be drawn on

## Every serious fault in the processes (A)

- p1-B2 (1.1) The written stable steps put a 1.1.x build on the Unstable item
- p1-B3 (both) Nothing ties a staged folder or a page file to the branch it came from
- p1-B5 (both) Every send that carries a page overwrites the live page without looking at it
- p1-B6 (both) `retitle.py` renames the stable item to "ZeD-GUI [STABLE] [v1.0]"
- p1-B10 (both) Superseded tools that should go: two can still change live items (make_vdf.py uploads nothing)
- p2-B2 (both) A script's own FAIL line outside the kit only makes WARN, and WARN exits 0: the three deep runs go on in the wrong setup when the setup did not take
- p2-B3 (1.2) whole_run.py --rt runs the 1.2 line's release test with both release gates off, with main's test scripts, and drops the result code (v12 only)
- p2-B4 (both) A Lua error outside a script's window never fails a run: a file that fails to load at startup still gives exit 0
- p2-B6 (both) The second-client and server tools stop whatever process now holds a saved id
- p2-B8 (both) What a run changes is remembered only in the runner's memory: a killed run leaves the font size, keys, tour word, mod files and latestSave.ini changed, and the next run then records the changed values as the director's
- p2-B9 (both) Wrapper scripts return 0 whatever the runner returned
- p3-B1 (both) The standing "nearbyLootKey" FAIL is the script's own: it looks for a key option's row the wrong way
- p3-B2 (both) A missing ZeD feature becomes a SKIP, and nothing counts skips
- p3-B8 (both) Fallbacks that go around the input path and still let the check pass
- p3-B10 (both) Checks that vanish without a line when their condition is off
- p4-B1 (both) The controller's moves are checked on one list only, so a skipped stop anywhere else passes
- p4-B2 (both) "On screen" measures whole windows only and passes when it saw nothing
- p4-B3 (both) The Journal's "button is live" checks pass with the click handler broken
- p4-B4 (both) Escape is never required to work
- p4-B5 (both) A skipped check never reaches the score
- p4-B7 (both) Card width and resize cap checks that pass when nothing happened
- p5-B1 (both) Keyboard map: a changed key is not written to the game's key file on 42.23, and the test passes against the wrong file [the same as c29-B1]
- p5-B4 (both) A skip is free: whole sections vanish and the run still passes
- p5-B5 (both) Helpers fall back to calling the code directly, so the click or the pad step under test is not proven
- p5-B8 (both) The release test has ended in a fail at every send since 1.1.4, waived by hand as "the script's" [the same as p3-B1]

## Processes, B

- p1-B7 (both) `send_unstable.py` sends whatever is staged, under the new title
- p1-B8 (both) From the 1.2 worktree the stage script builds a folder the send tool does not accept
- p1-B9 (both) `verify` ends with exit code 0 when it finds problems, and passes a hidden Unstable item
- p2-B1 (both) The release test's "checks nothing" rule cannot fire for a kit script: the kit's own "VERDICT PASS 0" line is counted as a check
- p2-B5 (both) The ledger check skips any FEATURE_MAP row that does not split into 8 cells, and never looks at server Lua
- p2-B7 (both) The lock has no owner and is taken by check-then-write; a dead run leaves it busy for good
- p2-S1 (both) None of the static checks is part of any run, stage or send, and four of them can pass having checked nothing
- p3-B3 (both) rt_hud's "the menu is on screen" measures a layer as big as the screen, so it cannot fail
- p3-B4 (both) RT.bounds passes when it measured nothing
- p3-B9 (both) Checks that compare nothing, or the game, or far too loosely
- p3-B12 (both) Features of the mod that no check in these scripts (or in the manifest) exercises
- p4-B6 (both) rt_pad checks two things it has just done itself
- p4-B8 (both) Smaller checks that cannot fail, or that test the script's own hand
- p5-B2 (both) The ledger gate proves that words appear in a script, not that a check ran; two thirds of the rows prove nothing
- p5-B3 (1.2) The 1.2 line's release test has no check for any 1.2 feature
- p5-B6 (both) "Every ZeD window and pop-up inside the screen" passes with nothing seen and cannot see tooltips, hints or full-screen layers
- p5-B7 (both) Checks that can never fail, or that read back what the script just wrote
- p5-S1 (both) The look runs and the Deck run are not part of what is run before a send any more
- p5-S2 (both) Partial manifests escape both guards
- p5-S5 (both) rt_vehicles silently drops checks once the character is out of the seat

## Processes, smaller

- p1-B4 (both) Every stable build ships a mod.info that links to the Unstable item
- p1-S1 (both) `run_steamcmd` can pass a run that did not succeed, and can hang unseen
- p1-S2 (both) Nothing checks the staged folder before it goes up
- p1-S3 (both) Seven steps of a send live only in memory
- p1-S4 (both) Uncommitted work goes up on a warning, and the warning can be missing
- p1-S5 (both) The byte limit is not checked for the Unstable page or for any change note
- p1-S6 (both) Ids, titles, visibility and paths are written in many places, and two have drifted
- p1-S7 (both) The written steps do not match the tools
- p1-S8 (this PC) The item folders hold old workshop.txt files with live ids
- p2-B10 (both) Nothing checks that the QA bridge is absent from what gets uploaded, and one documented step copies it into the staged copy by hand
- p2-B11 (both) The bridge continues "the latest save" without looking at which save it is; the guard lives only in zedqa_run.ps1
- p2-S2 (both) Known engine traps with no static check at all
- p2-S4 (both) A kit script that finds the kit missing waits out its whole timeout
- p2-S5 (both) An empty read of zedqa.go counts as a new go value
- p2-S6 (both) Stale console.txt can satisfy two side launchers
- p2-S7 (both) The whole console.txt is read again every 2 seconds
- p3-B5 (both) rt_cards's "everything placed or built is taken away" stops at the first thing that was never placed
- p3-B6 (both) The kit's take-back leaves things that are on the ground
- p3-B7 (both) "The bar follows the action" passes when the bar is gone
- p3-B11 (both) Put-back checks that test the value the script set one step earlier, or pass on nil
- p3-S1 (both) Waits are counted in drawn frames, so their length changes with the frame rate
- p3-S2 (both) Fade checks with a margin of one slow frame
- p3-S3 (both) rt_cards turns safe mode on in mid-script and wraps the game's craft action, for no check
- p3-S4 (both) State the scripts leave behind
- p3-S5 (both) The player's real settings: what the scripts touch and what protects them
- p4-B9 (both) Features these four scripts do not exercise (biggest only)
- p4-S1 (both) Waits are counted in drawn frames against things that take real time
- p4-S2 (both) Nothing in the scripts stops them on a real save
- p4-S3 (both) Fails that would be the script's fault
- p4-S4 (both) State left changed for the scripts that follow
- p5-S3 (both) Keyboard map reset: the "double click changes nothing" check depends on frame rate
- p5-S4 (both) rt_tour moves the real pointer and leaves it there; one check needs 4.5 s of nobody touching the mouse
- p5-S6 (both) Left behind by the kit and by timeouts

## Smaller speed costs (S2)

- c01-S1 (both) The Admin tab rebuilds its safehouse, faction and More tools rows every frame
- c01-S2 (both) The selection band recounts milk and wool for every ticked animal every frame
- c01-S3 (both) The kept tool checks only grow and hold every animal ever checked
- c02-S1 (both) The ranch overview draws every row each frame, also the ones scrolled out of view
- c02-S2 (both) The Butcher roster is filtered, weighed and sorted again every frame
- c02-S4 (both) A disabled context cell is stippled with 242 rects a frame
- c03-S1 (both) Four stores keyed by window are never emptied, so every closed prompt, menu and popout stays in memory
- c03-S3 (both) CT.syncFocus builds a signature string every frame for both windows, controller or not
- c04-S2 (both) The Cooking tab's once-a-second look can be heavy, worst when nothing goes in
- c04-S3 (both) The Cooking tab draws and measures rows that are scrolled out of sight, and rebuilds its pop-up lists every frame
- c05-S1 (both) Lists of more than 4000 rows rebuild every row's controller stop on every refresh
- c05-S2 (both) An open card that "has everything but cannot start" scans the squares around the player every frame
- c05-S3 (both) Chosen ingredients: the batch's most is worked out again each time the containers are regathered
- c07-S1 (both) The face pop-out's prompt check runs many times a frame for a controller player
- c07-S2 (both) The Forage tab works the search radius out again every frame, and looks the zone up twice
- c07-S4 (both) The water scan costs a closure and a pcall per square, every half second while the World window is open
- c08-S2 (both) Every shaped cell's outline is worked out again on each model rebuild, about once a second per grid column
- c09-S3 (both) A pick that loses more than 300 things in one look is never pruned
- c10-S1 (1.2) ItemTipRows keeps one reading per player, so two open cards read the game's tooltip on every model build
- c11-S1 (both) The Journal's log lays out and draws every entry every frame, in view or not, and the log has no cap
- c11-S2 (both) On the dark Survey map every mark is recolored and put back each frame, about a dozen game calls a mark
- c12-S1 (both) The world map kept "for the next unfold" is lost with the World window, so the Map key still builds a new map on every press
- c12-S3 (both) The pens are looked for four times a second for as long as the Maps tab shows
- c13-S1 (both) The trailer page reads every animal and both containers again each frame
- c13-S2 (both) The Vehicle tab rebuilds its lists and readings each frame beside the caches it already has
- c14-S1 (both) A held scroll arrow repeats once per drawn frame, so its speed follows the frame rate
- c14-S3 (both) The dishwasher card redraws its tiled wall and cabinets rect by rect every frame
- c15-S1 (both) A body control that throws on a mouse click runs again every frame (framework, outside this lot)
- c15-S2 (both) The farm card counts every crop's seeds four times a second on plowed land
- c16-S1 (both) A card control whose handler throws is run again every frame while the pointer rests on it
- c16-S3 (both) The craft preview builds a new item and reads the inventory again four times a second
- c16-S5 (both) The trough card scans the whole inventory twice every 250 ms with a new closure and a pcall per item
- c18-S4 (both) The read-mark cache holds one player at a time
- c19-S1 (both) Settings.lua's main chunk is one local away from failing to load under -debug
- c19-S2 (both) The oven view reads every item through about ten guarded Java calls on every frame
- c19-S3 (both) The machine and general views refresh by frame count, not by the clock
- c20-S1 (both) The QA stamp in the strip decorators runs in players' games and only grows
- c20-S3 (both) The thermal gather reads seven of the eight getters twice per body part
- c21-S1 (both) The action bar builds a mod action's label from scratch every frame
- c22-S2 (both) The PvP marker's words are worked out from scratch every frame on a server
- c22-S3 (both) The zones card reads every zone and safehouse two or three times a frame while a zone is being added
- c22-S5 (both) The users list is read whole every second while a Users or Account card shows
- c23-S1 (both) A notice's lines are cleaned, wrapped and measured again every frame while it shows
- c25-S1 (both) The chat window rebuilds its tab list and tab words every frame it is drawn
- c26-S1 (both) The list menu works out its heading from the world again on every frame [the same as c04-S1]
- c27-S2 (both) Every control gets two new tables and three new closures each frame, with the mouse as well as the pad
- c28-S2 (both) The hair menu read still hands the scissors test to Java, once per style
- c29-S1 (both) The hint strip writes ZeD_hints.txt on every counted press for as long as "First hours" is on
- c29-S2 (both) Journal: the carried notebooks are rescanned every 30 asks, not every half second
- c30-S1 (both) The pause window rebuilds its whole content every frame, the mod list included
- c30-S4 (both) The description editor measures and writes the whole description several times a frame
- c31-S3 (both) Workshop items: the rows are built twice a frame
- c32-S2 (both) The list and its grouped view are built again twice a second while nothing changes
- c32-S3 (both) The Files tab does its per-file work for every file each frame, in sight or not
- c32-S4 (both) The Profiles page draws every line of its on and off lists each frame
- c33-S1 (both) The file picker works out the whole difference of the two copies every frame
- c34-S2 (both) The installed 42.23 holds no "is not available to mods" refusal, yet ZeD treats 16 calls as refused by version
- c34-S4 (both) Load game's preview asks the game about every mod of the picked save each frame
- c34-S5 (both) The button map page rebuilds everything each frame
- c34-S6 (both) The advanced sounds page reads the game's sound lists each frame
- c35-S4 (both) Find in the server settings rebuilds every row's search text each frame
- c36-S2 (both) The Messages window lays out every card on every draw
- c37-S2 (both) A read piece in the journal lays its words out and draws its whole page word by word every frame
- c38-S1 (both) Put things back: PB.incoming keeps every dragged or moved item for the whole session
- c38-S3 (both) In-game sandbox: Find rebuilds every row's search text every frame
- c39-S1 (1.2) ownerOfFn reads the whole mod list again on every call made without a list
- c40-S1 (both) Simple guide window lays out its whole list and topic on every drawn frame
- c40-S2 (both) The book measures and wraps text while drawing, with the uncached text manager
- c41-S1 (both) The trade regroups the whole main inventory four times a second
- c42-S1 (both) The Lite clock rebuilds its whole layout every frame
- c42-S2 (both) Three closures and three type lookups a frame for the worn watch, one more for the small watch
- c42-S3 (both) The description preview lays every block out twice a frame, and parse lower-cases the whole page once per block
- c43-S1 (both) drawWorldContainerStrip stands at 160 declared locals, 187 slots with its loops, of 200
- c43-S2 (both) The reach check rebuilds the whole container list every frame of a drag over a rolled World window
- c44-S1 (both) Landings asked for "soon" do not run while paused, then replay oldest last
- c45-S1 (both) The capacity bar keeps a record for every container ever shown, for the whole session
- c45-S2 (both) Clear Skill Sheet's tag is worked out from scratch for every skill row on every frame
- c45-S3 (both) Armor Makes Sense's rows are rebuilt every frame from the mod's data with no shape checks, and a throw there counts toward Safe mode
- c46-S1 (both) The playlist window rebuilds and sorts its song list every frame; with True Music that is the whole cassette table
- c46-S2 (both) The Lifestyle folder keeps every picture it shows in memory and asks for a song every frame when none can play
- c47-S1 (both) One-slot caches keyed on the last character empty themselves on every ask in split screen
- c47-S2 (1.2) Project Writing: the per-map store is a weak table, which Kahlua ignores, so it keeps every map panel
- c47-S5 (both) Loot Tracker: after the mod's map draw has failed, ZeD keeps calling it every frame
- c48-S1 (both) TheCoroner: about 60 of the mod's methods are called every frame with no check that they exist
- c48-S2 (both) SPNCC's Looks rows run unguarded every frame from the Looks screen
- c48-S3 (both) TIYL journal book rebuilds each page's data every frame
- c48-S4 (both) SPNCC tab: full option lists and three inventory scans every 30 frames, and layout every frame
- c48-S5 (both) TIYL jobs page: 25 list scans a frame
- c49-S1 (both) This Is Your Life's trait form reads saved_builds.txt from disk every frame
- c49-S2 (both) This Is Your Life's trait form builds every trait's row again each frame
- c49-S4 (both) Better Folders: a folder's name is asked of the mod for every row, every frame
- c49-S5 (both) Traits As Skills tab: the details and the step boxes are built again each frame
- c50-S1 (both) One throwing Escape taker, or a throwing prompt, takes Escape away from the pause menu
- c51-S1 (both) Two failure lines have no pace: a standing error writes a log line every second or every command
- p6-S2 (1.1) First open of a long right-click menu is slower on stable

## Small bugs (C)

- c01-B3 (both) Nine of the game's 28 genetic disorders have no catalog row and never show
- c01-B4 (both) Split screen: one run slot and one zone cache serve every local player
- c02-B2 (both) Butcher yields are keyed by animal names the game does not use
- c02-B3 (both) The stress sources line starts with three stray characters, not an arrow
- c02-B4 (both) A "Breeding" head with nothing under it at Husbandry 3 and 4
- c02-B6 (both) Back from an animal that has no zone goes through a zone page that has no zone
- c02-B7 (both) Controller: a Save that is refused (name taken) is handled as a save
- c02-B8 (both) Cancel and Back hide the rename box without taking the keyboard from it (controller)
- c03-B2 (1.2) The "Worn and held" line piles up click zones in the band's kept list; after a scroll, a click where the line was opens the Equipment tab
- c03-B4 (both) getTool never finds a tool, so the tool a build recipe names is never set on the cursor
- c03-B6 (both) A held balloon is skipped on alternate frames when frames are shorter than 4 ms
- c04-B1 (both) The ingredient list is kept across a change of dish when the pot is the same
- c04-B3 (both) The object card never tells the cook clock a food left the heat
- c04-B4 (both) Group words match inside other words
- c05-B2 (both) A right-click on the band or header can pin a recipe row that is scrolled out of view
- c05-B5 (both) Controller cannot reach alternatives below the fold
- c05-B6 (both) Journal recipe card: the "How to learn" block is counted shorter than it is drawn
- c06-B3 (both) The Equip tab's scroll-follow fights the wheel and counts every stop as one row high
- c06-S1 (both) A press in the pinned heading can land on a row scrolled under it
- c07-B1 (both) Multiplayer: "bait used" on a fishing trip never counts
- c07-B2 (both) The held-mouse pull on Reel in / Let out line fires on any held button passing over it
- c07-B3 (both) Split view (the opt-in test switch): four places in this lot still work for the first player only
- c07-B4 (both) Recent finds stay for the next character
- c07-B5 (both) The face pop-out's controller prompt is tied to A, the game's follows the Interact binding
- c08-B3 (both) A filter cleared in one place comes back: it is written on to every container shown beside a filtered one, and Clear only wipes the ones on screen
- c08-B4 (both) Pad place mode: after the layout is remade the ghost keeps its old yes or no
- c09-B3 (both) Side-by-side columns: a click in any column but the last hands that column's picks table to the last column
- c10-B4 (both) The Defense facts fold on a clothing card needs two clicks and is forgotten on the next item
- c10-B6 (1.2) ItemTipRows: the "already swapped" branch of slotsOn turns the recorder into endless recursion
- c10-B7 (both) A facts factory that throws takes the card down every frame
- c10-B8 (1.2) Split screen: a pot or bottle's wear rows use player 1's Maintenance
- c10-B9 (both) The one-press "remove patch" fallback queues the action without bringing the needle or garment over
- c11-B3 (both) The Survey map prints Knox County's towns, lakes, grid and zone edge on any world
- c11-B4 (both) Journal > Recipes rows are reused by position, and nothing re-sorts when the character learns something
- c11-B6 (both) The kill rows can add up to less than the total, though the header says they always add up
- c12-B2 (both) On a controller the side list never scrolls to the row that has the focus
- c12-B3 (both) With a pen and a pencil the first mark is still made in pencil (the MP33 fix does not take)
- c12-B5 (both) An extension's hold on the mouse outlives a release the map never heard (Draw On The Map keeps drawing)
- c12-B6 (both) Split view: the map's menus belong to the first player
- c12-B7 (both) An empty note box previews nothing but places a note
- c13-B2 (both) Split screen: one player's World window ends the other player's look at a car
- c13-B3 (both) The towing key on a car's summary is clipped by a rect left over from a trailer page (or by none)
- c13-B4 (both) Open window and Close window can never be pressed
- c14-B2 (both) A press on the dropdown's own box while its list is scrolled picks a hidden choice
- c14-B3 (both) The text entry's outline keeps the color of the theme it was made in
- c14-B4 (both) A stat label wider than the fixed 80-unit column can be drawn over by its value
- c15-B2 (both) A padlock coming off selects the container in the first player's window, whoever opened it
- c15-B3 (both) Stepping to another object and back drops what the card knew about the first one
- c15-B4 (both) A rotation slider dragged to its right end jumps back to the left end
- c16-B2 (both) With a scrolling card, the right 6 units of the header's last button and of the foot's main button scroll the body instead of pressing
- c16-B3 (both) A quick tap on an object card's button is missed when the interface draws 20 or 30 times a second
- c16-B4 (both) Trough card: pressing Add or Take several times before the first transfer ends moves one item
- c16-B5 (both) UI.section takes some words on its right side for a count
- c17-B1 (both) The small-print line on the black radio, the red radio and the CD player is cut to two thirds of its glass, so short texts march that would fit
- c17-B2 (both) The hand-built radio's display asks for the small face in its cells, the template draws 5 x 7 cells, and the lower row runs to the bottom edge of the glass
- c19-B3 (both) The appliance's own window grows past the screen when the oven holds many items
- c19-B4 (both) A loaded setup drops the Nearby loot key that Save setup wrote
- c20-B1 (both) Thermal grid is measured at one width and drawn at another, so its column count can differ
- c20-B2 (both) With a controller the station list cannot scroll: an eighth station in reach cannot be picked
- c20-B3 (both) A pop-out face closed in the middle of a drag keeps the mouse capture
- c22-B3 (both) A new safe zone passes ZeD's size test where the game's own window refuses it
- c23-B2 (both) A speech balloon whose "half" is read late stays up for as long again (MAX_MS is not a maximum)
- c23-B3 (1.2) Plant card: with the farming cheat on, four of the game's own rows are shown as a mod's
- c24-B3 (both) Dragging a bag to a new place in the strip is undone half a second later when the strip is sorted by weight or type
- c24-B5 (both) The Y button hook swallows every Y prompt action, not only the game's inventory
- c25-B2 (both) `ZeD_ChatWindow:_watchBoxes` is defined twice, so the chat's own pin help never shows
- c25-B3 (both) A join screen that fails to draw closes and the question is never asked again
- c25-B5 (both) A slash command sent from chat does not hold the Enter key back from the game
- c25-B6 (both) The ban appeal line is written to this computer's file as the server sent it
- c25-B7 (both) The console sends a line with no leading slash to the server as a command and says "Sent"
- c26-B1 (both) The list menu loses its lit row when the mouse wheel turns over it
- c26-B2 (both) The strip shows empty cells after a group jump (LB, RB, Tab, the paper bumpers) on a long menu
- c26-B3 (both) A scratchpad run that fails is logged as the game's error, and most likely twice
- c26-B4 (both) A print whose words hold "Exception" becomes an error row and a print row
- c27-B2 (both) The dash does not come back when the interface is shown again from inside the car
- c27-B3 (both) The dash's climate buttons turn the heater on in a car with no key in and the engine off; the heater key refuses the same
- c27-B4 (both) A notes index that cannot be opened once is read as "no notes", and the next save writes the index without them
- c27-B5 (both) N.freshName can answer a name longer than NAME_MAX; after a restart it is cut and two notes can share a name
- c28-B1 (both) The pad's PvP switch cannot be reached in split screen
- c28-B2 (both) The Tabs ring drops every tab past the eleventh, without a word
- c28-B3 (both) "Done: hair is now ..." shows after a cut that did not happen
- c28-B4 (both) Which weapon stands for its kind on the wheel depends on the bag order
- c29-B2 (both) The hint strip's hook removes the corner prompts of windows that supply their own
- c29-B3 (both) Hidden facts: a character with First Aid 10 can never open the infection odds page
- c29-B4 (both) In memoriam: a reports file that fails to read once is replaced by the next death
- c29-B5 (both) The log's wait mark is cleared by a late refusal of an older read
- c29-B6 (1.2) Health part lines: the game's debug stiffness lines are taken for a mod's lines
- c30-B1 (both) A letter waiting in the Outbox shows "nil" as its header
- c30-B2 (both) "Fresh" tag on food that never goes off (cans, chips, anything without DaysFresh)
- c30-B3 (both) Controller: Back from a letter does not return to that letter's row
- c30-B4 (both) The same letter can be reported more than once (the server stops at five)
- c30-S7 (both) A failed read of the mailbox index is taken as "no mailboxes"
- c31-B4 (both) Desktop picker: a stencil inside the body's stencil when the window scrolls
- c31-B5 (both) Join: moving the selection with the D-pad never asks for the server's details
- c31-B6 (both) Join: editing a saved account sets its sign-in kind to password
- c31-B7 (both) Join: after a save, the second of two servers on one address is not the one picked
- c31-B10 (both) Connect: the button reads Back while the game's still reads Abort
- c32-B5 (both) A folder's pane cannot be scrolled with a controller
- c32-B6 (both) X and Y on the file picker page run the load order's move
- c32-B7 (both) A pasted preset can keep a blank mod id (not checked in the game)
- c33-B4 (both) An add-on's hidden row is hidden or shown depending on what was built earlier in the visit
- c33-B5 (both) The picked mod can sit inside a collapsed separator when the load order page opens (and after Undo)
- c33-B6 (both) An add-on group placed `after` a group that Lite leaves out is dropped in Lite, with no log line
- c33-B7 (both) Find never offers the twelve chord rows
- c34-B4 (both) Rename trusts an answer about the new name from an earlier rename
- c34-B5 (both) Two mods' key bindings with the same label share one "changed" record
- c35-B4 (both) Remove make-up is done on the client only
- c35-B5 (both) The danger list marks every row that starts with "Remove ", "Smash " or "Drop " and misses named rows in languages that put the name first
- c36-B7 (both) Pad guest open of Messages reads the layout before the picked source is laid out
- c36-B8 (both) Conflict scan lists mod folders by a lowercased path
- c37-B4 (both) A pinned book shows the copy's own page count, not what the character has read
- c37-B5 (both) Split view: players 3 and 4 get no pause glass and no "paused" line
- c37-B6 (both) Chrome badge at scale 2 or more takes the wrong shading rows (latent)
- c38-B3 (both) Put things back: a thing goes back into a container the player has walked away from
- c38-B4 (both) Put things back: something the player grabbed mid-run can be filed into the wrong container
- c38-B5 (both) Prompt: a long question or rich yes/no text pushes the answers off the screen
- c38-S4 (both) Save access: the row to delete is picked now and used a moment later
- c39-S2 (1.2) A mod's column button hidden by the belt can miss the list that shows it again
- c39-S8 (both) An inventory answer is filed under the last player asked
- c40-B2 (both) Simple guide window: Find also searches the hidden markup, so short words list nearly every topic
- c41-B3 (both) The tour's roll-up hold skips the World window when the Character window is gone
- c41-B4 (both) One game call that throws leaves the calls queued behind it waiting
- c41-B5 (both) A player named ALL or MORE cannot be picked in the queue's player filter
- c41-B6 (both) The trade looks at the first player's World window whoever is trading (split view only)
- c42-B5 (both) In split view the window box's menu draws in the first player's theme
- c42-B6 (both) The pointed slice on the game's wheels follows the pointer only about ten times a second
- c42-B7 (both) Saved window places are not kept per player in split view
- c43-B3 (both) Hold X and D-pad on a container button does nothing, except throw away the chosen sort
- c43-B4 (both) The tab and drawer the save keeps are wiped on every fresh open (check the intent)
- c43-B5 (both) The two hook guards cannot hold after this file is loaded again (development only)
- c43-B6 (both) The main list's pad stops are checked by count, first and last item only
- c44-B3 (both) Down past the last worn item in the Equip tab (and Craft's "this very item" rows) jumps to Transfer all in the list's footer
- c44-B4 (both) A hold that is still down when its window loses the pad fires later, on a window that no longer has it
- c44-B5 (both) A landing redirected to a zone's entry stop announces the other stop
- c46-B1 (both) The Lifestyle folder's slideshow counts frames, so it runs about six times too fast at 60 fps and faster with the cap off
- c46-B3 (both) Safe mode turned on with the DJ booth up puts the mod's deck back at 860 by 320 even when the mod made it larger
- c47-B6 (both) Summer Car: the engine window is placed against the whole screen, not the player's part of it
- c48-B4 (both) SPNCC: a Shave row stays on "Shaving" when the action is cancelled
- c48-B5 (both) SPNCC: a picture tile's hover never clears
- c48-B6 (both) TIYL journal book: the Life page's figure keeps the outfit from the first time the book was opened
- c48-B7 (both) TIYL journal book: closing always sets the game to normal speed
- c49-B1 (both) Traits As Skills tab: the All | With a trait radio buttons stay clickable where they were after they scroll away
- c49-B3 (both) Traits As Skills in split screen: players 2 to 4 see player 1's levels, and Find, the radio pair and the folds are shared
- c49-B4 (both) Wounds Overhaul: one failed refresh ends Examine for the session while the parts stay held back
- c50-B1 (both) Found ground items, stashes and tracks lose their own pointer placement (the rawget trap)
- c50-B3 (both) When ZeD's menu cannot be made, the game's menu that shows in its place has no submenus
- c50-B5 (both) With Neat Building loaded before ZeD, the trade's hold on the world right-click is dropped for the whole game
- c50-B7 (both) A station whose script names its own open function gets ZeD's general view instead
- c51-B3 (both) World map retry ticks never stop if the call inside them throws
- c51-B4 (both) A tow of the car with id 0 is never logged
- c52-B1 (both) The text manager stand-in measures a nil string as the word "nil"; the game returns 0
- c52-B2 (both) Mod options owner lookup takes the first "/mods/" in a path, so an install under a folder named "mods" gives every mod one owner
- c52-B3 (both) A dedicated server gets a global PZAPI table it never has in the plain game
- c53-O1 (both) The stable build's mod.info links to the Unstable item's page
- c53-O2 (both) Thirty-two font files ship that nothing loads (2.0 MB), two faces with no license line
- c53-O3 (both) Stale tool files inside 42 (not shipped: the stage script leaves them out)
- p6-B3 (1.2) The 62 new lines of 1.2 have no translation in any of the 27 languages

## Smallest costs (S3)

- c02-S3 (both) AnimalsTab.lua's file body declares 169 of the 200 locals a function may have
- c02-S5 (both) The automatic zone name loops with no end if the name has no number
- c02-S6 (both) A pop-out's close box is never drawn under 4 frames a second
- c03-S2 (both) A button spec without an id draws as focused and stops the band's controller stops from updating
- c03-S4 (both) A balloon on screen builds its content signature (a table and a joined string) once or twice a frame
- c03-S5 (both) The hint layer joins four field names every frame for as long as its window is open
- c03-S6 (both) The character side's "shown" table is filled but never pruned
- c06-S2 (both) The belt rows rebuild their words, measures and zone tables every frame
- c06-S3 (both) An add-on section costs several new strings a frame for log labels that are almost never used
- c06-S4 (1.2) DrawTape's put-back of a stand-in sits after two early returns
- c07-S3 (both) One bad place in any mod's flyer table makes the visit check throw once a second for good
- c07-S5 (both) The fishing tab and the trophy wall build everything again each frame
- c08-S1 (both) A provider's huge row or y number freezes the game inside shape(), where the pcall cannot help
- c08-S3 (both) Health tab: three "measured once" caches build their key string every frame
- c08-S4 (both) Identity tab works its whole layout out every frame it is open (no rest tape here)
- c09-S1 (both) The list model's check builds strings and a closure every frame, in every column, even while the list is played back
- c09-S2 (both) The pad's footer prompts work the row out again every frame
- c09-S4 (both) The cooking poll builds tables every tick with no card open
- c10-S2 (both) The care verbs re-derive the item's kind every frame though the model already holds it
- c11-S3 (both) A Survey restyle that fails is tried again every frame, silently
- c12-S2 (both) The extension plumbing does the same work several times a frame
- c12-S4 (both) A stash map whose LootMaps.Init throws would throw on every frame and leave the map's clip on
- c12-S5 (both) A world map that cannot be built is tried again every second without end
- c13-S3 (both) Every part card reads all items in reach every 700 ms, for verbs that do not use them
- c13-S4 (both) Feed search hands a Lua test to the game's inventory search, every 700 ms while an animal's card is open
- c14-S2 (both) The one list's round box draws about 125 one-pixel rects with sine and cosine every frame
- c14-S4 (both) Three row kinds cut their names with an uncached binary search each frame
- c14-S5 (both) Nearby loot makes a closure and a pcall per place per frame, and N.on() does the same several times a frame
- c14-S6 (both) Small tables made per frame that are safe to hoist
- c15-S4 (both) The laundry card's wall and floor are worked out again every frame
- c15-S5 (both) A failed carcass figure leaves a child panel on the card
- c15-S6 (both) Small per-frame work in the farm garden
- c16-S2 (both, part 1.2) Two calls in the card's draw run without the guard the kind's other calls have; one sits inside the stencil
- c16-S4 (both) A refresh that throws before it sets t.d is tried again every frame
- c17-S1 (both) The header says a tool writes this file; the tools can no longer make it, and three of them overwrite it with no guard
- c18-S1 (both) The radios' tab strip is rebuilt and measured from nothing every frame
- c18-S2 (both) A radio's state is read twice a frame on the plain card, and a TV that is on walks the whole channel list each read
- c18-S3 (both) Two wall-clock caches have no guard for the clock going back
- c18-S5 (both) RecipeIndex's "weak" memo is a strong one
- c19-S4 (both) The Skills tab builds the same strings again for every row on every frame
- c19-S5 (both) The machine and general views make new tables, closures and id strings for every row each frame
- c20-S2 (both) A rolled window side makes several tables, a string and a text measure every frame
- c20-S4 (both) A two-way face reads the whole radio afresh every frame
- c21-S2 (both) The zone help's opening line is rebuilt every frame the Animals zone header draws
- c21-S4 (both) The admin cards measure and rebuild their controls every frame
- c22-S4 (both) The belt makes a few dozen small tables and closures every frame with nothing changing
- c23-S2 (both) A failing plain car radio card prints a line every frame
- c23-S3 (both) Two closures are made every frame for every local player to read the game's speed
- c24-S2 (both) The item card's stops are rebuilt every frame for every player
- c24-S3 (both) With a controller in use, each tab's stop list is built in full every frame before the change check
- c24-S4 (both) Small steady garbage in the three draw paths that run every frame
- c25-S2 (both) The claims model reads everything once a second for the whole session
- c25-S3 (both) Small strings and tables made each frame while a claims or rules card shows
- c26-S2 (both) Inside a submenu the strip rebuilds its cell list, the Back cell and two translations each frame
- c26-S3 (both) The list's balloon builds its whole signature string each frame
- c27-S1 (both) Three closures and a lowercased string are still made every frame the dash draws
- c28-S1 (both) The tab-opening tick stays on OnTick for good if the strip's click throws
- c28-S3 (both) The error box walks every message four or five times each frame
- c28-S4 (both) Every showing of the hair figures leaves one stand-in survivor behind for the session
- c28-S5 (both) The hair section's reads are counted in frames, so a faster game reads more often
- c28-S7 (both) The server extras card builds the defaults five tables at a time, several times a frame
- c29-S3 (both) Journal: every page of every notebook is read each frame
- c29-S4 (both) Hidden facts: a recipe index that fails to build is rebuilt on every draw
- c29-S5 (both) In memoriam report: facts and obituary are rebuilt every frame and laid out twice
- c29-S6 (both) Pad keyboard: the whole layout is rebuilt every frame
- c29-S7 (both) HUD fade: with the fade Off the tick still walks four players each frame
- c30-S2 (both) After an "hour", "frozen" or "perm" refusal the Outbox stops for the whole connection and the card does not say why
- c30-S3 (both) The hidden pause window still works about ten times a second during play
- c30-S5 (both) The desktop's icon list is rebuilt every frame, up to three times on a small screen
- c30-S6 (both) The Write card works out "why Send is gray" three times a frame over the whole letter
- c31-S2 (both) Join's details pane redoes its string work on the description and the mods list every frame
- c31-S4 (both) Looks: the rows, their colors and the clothing order are rebuilt every frame
- c32-S5 (both) Each row in sight builds its chips from scratch every frame
- c32-S6 (both) Tables keyed by the game's records keep entries for records that no longer exist
- c32-S7 (both) The jump from an error to its file gives up after a count of frames
- c33-S3 (both) A mod's Options tab rebuilds its rows and counts every frame
- c33-S4 (both) The notepad compares its whole page on every update, shown or not
- c33-S5 (both) G.stateKey is rebuilt on every groupCache call, several times a frame
- c34-S7 (both) The pause window's Players and Invite pages redo their lookups each frame
- c34-S8 (both) Delete on 42.23 trusts the game's list's selected row a pass later (cross-lot)
- c35-S2 (both) World and Spawn Next do not use MM.handOver
- c35-S3 (both) A disk check per file suffix every frame on the server file pages
- c35-S5 (both) The Traits panes are rebuilt every frame
- c35-S6 (both) The Workshop form asks Java for the tag list and the text room every frame
- c35-S7 (both) The preview retry count is for the whole window, not per folder
- c35-S8 (both) The Terms text is split again every frame
- c36-S3 (both) The four toast elements allocate on every draw with nothing to show
- c36-S4 (both) Files tab asks the game's version for every row on every draw
- c36-S5 (both) The Files scan's word lists stay in memory through the game
- c36-S7 (both) ZeD_picks.txt is written straight over itself
- c37-S1 (both) Title bar pins: a whole-inventory search per item pin on every frame
- c37-S3 (both) The game's page trees are kept for every piece and zoom ever opened
- c37-S4 (both) Small tables and strings made every frame in the pixel and plate drawing
- c38-S2 (both) Put things back: three more tables that are never swept
- c38-S5 (both) In-game sandbox: a failed defaults read is tried again on every row
- c38-S6 (both) Save access: every list refresh marks every loaded save picture for a reload, and 42.23 rows ask for their picture every frame
- c38-S7 (1.2) Radio extras: the "kept" table is probably not weak
- c38-S8 (both) Small per-frame work in the reader and the prompt
- c39-S3 (1.2) The slide-out press leaves the class's pointer functions pinned on the mod's element
- c39-S4 (1.2) The dashboard guard passes one argument and one result
- c39-S5 (both) A wreck's seat places are looked up again every frame
- c39-S6 (both) The split-view speed strip ticks twice and raises itself every tick
- c39-S7 (both) The studio leaves the controller live while paused
- c40-S3 (both) TabFill.focusables makes two closures and a table per zone on each call, and the Character window calls it every frame with a controller
- c41-S2 (both) An open card rebuilds its foot and rewraps a hidden field every frame
- c41-S3 (both) Two small per-row and per-frame costs in the queue
- c42-S4 (both) Every wheel opening asks the game for 31 phrases per slice
- c43-S3 (both) The container light pass builds tables and closures every frame
- c43-S4 (both) Strings built every frame only to see that nothing changed
- c43-S5 (both) New tables and repeated reads every frame in the list header and the two strips
- c43-S6 (both) Every read of the container list empties and refills the shared floor container
- c45-S4 (both) Evolving Traits World's own tab lays out its whole list again on every frame
- c45-S5 (both) In multiplayer the drawing eraser sends the same removal many times
- c46-S3 (both) The mirror section builds its whole layout on every frame it is shown
- c46-S5 (both) ZeD's code inside the DJ deck's update, prerender and render runs unprotected
- c46-S6 (both) The Ambitions page sorts the ambition list four to five times a frame to count it
- c47-S3 (both) Players On Map: the player list is rebuilt and sorted every frame while the map draws
- c47-S4 (both, part 1.2) Minimal Hotbar and Minimal Sidebar read the mod's options every frame per belt
- c47-S6 (both, part 1.2) Small work done each frame that could be done on change
- c48-S6 (both) ThisIsYourLife: `Z.ready()` rescans the active mod list on every call
- c48-S7 (both) SPNCC.openTab's tick can throw forever
- c48-S8 (both) TIYL stand-ins cover exactly today's calls
- c49-S3 (1.2) Weak tables do nothing in Kahlua: TV and Radio ReInvented's stand-ins are kept all session
- c50-S2 (both) Work redone every frame in the override draws (each only while its screen is up; the death screen already keeps its result)
- c51-S2 (both) Every stored log line scans the whole ring
- c51-S3 (both) HideWorldMap can fall through to the game's function with no game map made
- c52-S1 (both) X.fitEntry formats a color key string every frame for every ZeD text box
- c52-S2 (both) mcFrame makes a new closure for pcall on every UI frame
- c52-S3 (both) The zoomed font stand-in builds a new function on every method lookup
- p6-S3 (1.1) The tab speed work is on 1.2 only
