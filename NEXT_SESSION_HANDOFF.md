# Next session handoff (rewritten Nov 30 2026, the day 1.0 went out; brought up to date Dec 23 2026)

Read this first, then STATE.md for what is true now. Earlier versions of this file are in git history.

## Where things stand

- **Build 42.23 is the game's Stable since Dec 14, 06:41 PST**, with no 42.22 branch to go back to. This PC has
  it too. 1.1.4's release test on it: 16 of 17, the one being the test script's by Build's reading. The stable, Loadouts
  and Multi-Slot pages read "Build 42.23: Yes" (Hermit, Dec 14).
- **Stable is 1.1.8 and Unstable 1.2.4** (both Dec 22, on Hermit's "Both go up as soon as the tests pass.": 1.1.8 at
  21:27, tag `v1.1.8` on e5f051951; 1.2.4 at 22:19, tag `v1.2.4-unstable` on 47ace4afa on bridges-12). Since Dec 17 the
  two lines go up in pairs: bug fixes as 1.1.x on stable, 1.2 on Unstable, which is public (Hermit, Dec 17). Before
  that: 1.1.5 and 1.2 (Dec 17), 1.2.1 (Dec 17), 1.1.6 and 1.2.2 (Dec 21), 1.1.7 and 1.2.3 (Dec 22 08:36). QA's verdicts
  on the newest two are `ZeDUI/qa/CHECK_release_1_1_8_20261222.md` and `CHECK_release_1_2_4_20261222.md`; the rest is in
  STATE.md.
- **Stable 1.1.9 and Unstable 1.2.5 go up once QA has given its word on each** (Hermit's go for both, Dec 23 at 14:09,
  to Build: "Send both to Steam once QA has repeated those parts."). The builds are d62df1b52 (main) and c99174cd5
  (bridges-12). QA's release test passes on both, 16 of 16 each, at 4K and at 1280x800, with the nine small faults
  mended that QA had found by reading them (punch 345: 0480681b4 on main, 9ca53c2e4 on bridges-12). Build sends both,
  tags them `v1.1.9` and `v1.2.5-unstable` and posts their short notes. Until the tags are there, push nothing under
  `42/`, `common/` or `ZeDUI/workshop/` on either branch. STATE.md, "Next", says what QA has pressed and what is still
  in its list. 1.1.8 has punches 324 to 334 but for 330; 1.2.4 has 324 to 336. 1.1.9 has 335 to 345; 1.2.5 has 337 to
  345. 340 mends the one fault known to be new in both live builds: a mod's key changed in Options and not applied goes
  back without a question. 1.1.8 alone has one more, which 336 mends: on a slow PC a part of the car's picture can stay
  missing. The other known faults of the two are older, among them leave-1 (STATE.md, "Next") and the controller's
  cross, which stays on the map when you go back to the mouse; QA has asked for no hotfix. The last step for 1.1.8 and
  1.2.4 is done: Build posted each change note's short version under its page on Dec 23 (`comment_1.1.8.txt`, and
  `comment_unstable_1.2.4.txt` on bridges-12). See STATE.md, "Stable 1.1.8 and Unstable 1.2.4, Dec 22".
- **Stable 1.1.4** (Dec 14 11:04, on Hermit's own go; tag `v1.1.4` on 4fe7cf873, note
  `ZeDUI/workshop/changenote_1.1.4.txt`): bug fixes only, punches 316 to 320.
- **Stable 1.1.3** (Dec 11 19:57, on Hermit's own go; tag `v1.1.3` on b905ac026, note
  `ZeDUI/workshop/changenote_1.1.3.txt`): punch 315 (new server settings kept when Choose Mods adds a mod) and the
  mod list's description matching the page.
- **Stable 1.1.2** (Dec 11 18:21, on Hermit's "whenever the computer's available"; tag `v1.1.2` on 54be21422, note
  `ZeDUI/workshop/changenote_1.1.2.txt`): bug fixes only, for hosting (Ache's report), the pointer, the right-click
  icons (the stray male sign), the Welcome window, the Radio tab and animal tracks.
- **Stable 1.1.1** (Dec 11, on Hermit's "Send it."; tag `v1.1.1` on 85a9579c3, note
  `ZeDUI/workshop/changenote_1.1.1.txt`): bug fixes only, punches 309 to 312 (hosting, the Host screen's warning, QA's
  notes from the picture shoot and Crafting with a big mod list).
- **Stable 1.1** (Dec 10, on Hermit's "1, and send"; tag `v1.1` on e42faf165, note
  `ZeDUI/workshop/changenote_1.1.txt`). It adds a Nearby loot switch in the windows' menu and a Nearby loot key,
  support for Limber Up, Nutrition Reborn, Armor Makes Sense, Highlight Dead Animals and Highlight Interactibles, a
  PZ Optimization entry on the desk (only with that mod installed), and other mods' exercises in the Health tab. QA
  passed it at 4K (c0009e901). Hermit had said on Dec 9 he was stepping away; on Dec 10 he was back with 1.1 and 1.2.
- **Stable 1.0.25** (Dec 9, tag `v1.0.25` on 273ebb04c, note `ZeDUI/workshop/changenote_1.0.25.txt`) on Workshop item
  3848838351. It carries the 42.23 RC3 fix (308: the main menu, saves, New game, Choose mods and the Maps tab work
  again), Nearby loot as one list (305), Ache's four bugs (306), support for The Coroner (302) and Comfortable Drying
  Rack Handling (307), and everything from Unstable 1.0.24. QA's release test on RC3 was clear after one fix
  (3b3db5d9c). **Hotfix 1.0.25.1** followed the same night on Hermit's "Hotfix" (tag `v1.0.25.1` on 27e322517): ZeD's
  Workshop window lists the player's folders again on RC3. Before 1.0.25, stable was the 1.0.23.1 hotfix (Dec 8). The
  item is public, titled "ZeD-GUI - UI Overhaul" since Dec 17 at the latest (Hermit's title, Dec 4). 1.0.25 ran on 42.22
  and on the 42.23 Pre-Release. Stable updates go up with `send_stable.py`, page-only changes with `send_page.py stable`
  (DEVELOPING.md, "How a build goes to the Workshop").
- **Unstable before 1.2** was 1.0.24 on 3824968485, Unlisted from Dec 4 to Dec 17 (Hermit). It was not
  sent with 1.0.25 to 1.1.4, so it fell behind stable until 1.2 went up on Dec 17. Until Dec 9 the rule was
  that every stable build also goes to Unstable (Hermit, Dec 5).
- **Shipped since 1.0:** 1.0.11 to 1.0.16 on Unstable, then stable 1.0.17 (Dec 3) with all of it; 1.0.18 and 1.0.19 on
  Unstable (Lifestyle: Hobbies in ZeD's windows, the HUD fade, the DJ booth); 1.0.20 and 1.0.21 on both (Dec 5); 1.0.22
  on Unstable (Loot Tracker); stable 1.0.23 and Unstable 1.0.24 on Dec 7 (below); stable 1.0.23.1 on Dec 8; stable
  1.0.25 and 1.0.25.1 on Dec 9; stable 1.1 on Dec 10, 1.1.1, 1.1.2 and 1.1.3 on Dec 11, 1.1.4 on Dec 14; stable 1.1.5
  and Unstable 1.2 and 1.2.1 on Dec 17; stable 1.1.6 and Unstable 1.2.2 on Dec 21; stable 1.1.7 and Unstable 1.2.3, then
  stable 1.1.8 and Unstable 1.2.4, on Dec 22 (above). ZeD supports This Is Your Life, KillCount, WorldMap Name Symbols,
  Roadworthy, Lifestyle: Hobbies, Loot Tracker, Atmospheric Looting, You Are Here, The Coroner: Autopsy, B42 Comfortable
  Drying Rack Handling, Limber Up, Nutrition Reborn, Armor Makes Sense, Highlight Dead Animals, Highlight Interactibles,
  PZ Optimization and One Eyed Trait. Each build is listed in STATE.md.
- **Add-ons:** ZeD-GUI: Loadouts (3848812318) is 1.0.1 since Dec 11 19:54 (the ZeD disk icon, the reviewed page), public;
  ZeD-GUI: Multi-Slot (3841153250) is still 1.0, public. ZeD-GUI:
  Quick Loot 0.2.2 (3852772195) went up Dec 7, public. ZeD-GUI: Casualties Undead (3853741437, needs Casualties
  Undead 3805748433) went up Dec 9, public, and is at 0.4.0 since Dec 11; its folder is `Zomboid/mods/ZeD-Casualties`,
  its repository https://github.com/hermit-the-trog/ZeD-Casualties.
- **Lua Console 93 1.0.1** is live since Dec 2 (tag `lc93-v1.0.1`, Workshop 3839217454).
- **Collections**, public since Dec 4: ZeD-GUI Supported Mods (3850910391), ZeD-GUI and add-ons (3850913080) and Tested
  with ZeD-GUI (3850914061). The stable page links all three.
- **Stable 1.0.23 and Unstable 1.0.24 went up Dec 7 at 21:31** on Hermit's "Yes, send both". Stable 1.0.23 (tag
  `v1.0.23`) brings Loot Tracker, the occupation and traits screen (299), list columns (298), a watch's face on its card
  (297), a world click rolling up the windows (296) and Performance mode, Off, Lighter or Lightest (292). Unstable
  1.0.24 (tag `v1.0.24`) adds support for Atmospheric Looting (300) and You Are Here (301), one Options page per mod
  (303) and the lag fixes from QA's measuring.
- **Stable hotfix 1.0.23.1 went up Dec 8 at 10:33** on Hermit's "Yes, send it", after CoolKidAnton reported that the
  inventory and loot windows open slower than the game's. It carries only the window timings from 1.0.24, cut from the
  `v1.0.23` tag. Unstable stayed at 1.0.24.

## What comes next

- First 1.1.9 and 1.2.5 (above): Hermit's go is given. After QA's word on each, Build sends both and posts their short
  notes.
- 1.2, "ZeD-GUI 1.2: Built for the biggest collections!" (Hermit, Dec 10): support every mod in the top Build 42
  collections, each whole collection on at once (Hermit, Dec 13). The code is on `bridges-12` (worktree
  `Zomboid/wt/v12`, on GitHub since Dec 22). The ten biggest collections have all run whole in the game, but for the
  mods that can't be on (Dec 17; the lists are in `ZeDUI/qa/whole/whole.md` there, the runs in `RESULTS.md` beside it).
  It has been on Unstable since Dec 17. Before it goes to stable: room on the stable page for its row of collections,
  the "every mod on at once" line of `changenote_1.2.txt` (STATE.md has why) and the add-on guide's new section
  (`addon_guide_audit_20261210.md`, B4). QA's list "Before 1.2 goes stable" (`ZeDUI/qa/CHECK_bughunt_20261222.md`) is
  done, all of it in 1.2.4, the 62 new English lines in all 27 languages with it (09ad8aea8). Casualties Undead 0.4.0,
  which 1.2 needs, went up Dec 11.
- QA's bug hunt of Dec 22 (`ZeDUI/qa/CHECK_bughunt_20261222.md`) ended in the first hours of Dec 23: Build's fixes are
  in on both lines, N14 to N18 with them. QA has read them up to 2998b1540 and 67ad9a8d3 and has pressed them in the
  running game (`pressed_in_the_game.md`): nothing found held 1.1.8 or 1.2.4 back. Mended for the versions after: six
  small faults more, five of them the controller's (punch 338), Escape and a controller's Start in a running game, which
  leave Options and Sandbox options without asking (punches 339, 342 and 344), a mod's changed key in Options (punch
  340) and the six of QA's last part (punch 341; `after_both_went_out.md` in the same folder). What is left is small and
  listed in Build's answer (`ZeDUI/qa/bughunt_20261222/build_answer.md`). Hermit said yes to QA's six small calls on Dec
  23, and Build made the five changes among them that morning (punch 343; STATE.md, "Next"). For stable, the small
  faults, the wording ones and the controller's Up in Skills and Equipment are on main since Dec 22 at 22:20, for 1.1.9.
- The new Workshop covers, "Double Window" (Hermit, Dec 22), are on Steam: light windows on stable since 1.1.8 and in
  the small copy on the Dishes page, the same with UNSTABLE in white on a red strip on Unstable since 1.2.4. The send
  tools on both lines carry them. The game's Mods screen gets the light one in 1.1.9 and 1.2.5 (Hermit, Dec 22); it is
  on main and bridges-12, and QA saw ZeD-GUI's right on ZeD's own Mods screen; the game's own screen and the copy for
  Picks are still to be seen. STATE.md, "Next", says where the files are.
- The joke lines in the Chinese About page stay as they are (Hermit, Dec 11).
- Unstable is public (Hermit, Dec 17: "Keep it public"). Every send tool sends it as Public since Dec 22 (5b52ccc68).
- Workshop page fixes (Dec 10) are live and checked: four page texts, both collections (Supported Mods 52 items,
  add-ons 7), the three first posts and the reply to Ache; then the stable page's five moving
  pictures, three gallery book pages and Loadouts' and Multi-Slot's 42.23 RC rows at Yes (passed on RC4).
- The gallery: 32 new moving pictures, one for each tab and pop-up, lead the stable page since Dec 11, ahead of the 66
  guide pictures. The zomboid-chromatic picture is 33rd. Since Dec 12, 17 of the 32 are Jan Zomboid's. See STATE.md.
- Split view (107) is out of ZeD-GUI and waits as a later add-on (Hermit, Dec 9); its switch stays off.
- Testers report in the pinned "QA, Tester, and Bug reports" thread on the Unstable item, not as contributors
  (https://steamcommunity.com/workshop/filedetails/discussion/3824968485/574930338697167281/).
- After 1.1.8 and 1.2.4 the builds go on in pairs, a 1.1.x for stable and a 1.2.x for Unstable. Uploads go only on
  Hermit's own go, after QA's one final test on the frozen code (no fix-retest loops). 1.1.9 and 1.2.5 have passed it,
  each on its own commit (Dec 23).
- When Hermit edits a page on Steam, copy his text into the page file (stable: `description_1.0_v4.bbcode`) so
  `release_1_0.py verify` keeps matching. The stable page is close to the 7,940-byte limit the tools allow.
- Waiting on The Indie Stone: Hermit posted the 42.23 question (`ZeDUI/workshop/tis_question_42_23_saves.txt`) on the
  Project Zomboid Discord. Their answer bears on punch list 275 and on how ZeD's Load screen works on 42.23.
- After-1.0 work in the project memory: ZeD's own map drawing; ModSupport for Map Legend UI, Authentic Z and Bandits
  NPC; right-click rows from other mods with no icon; the game's poster on the desk; a trailer and moving gallery pages
  (Hermit, Dec 4).
- The open calls in `ZeDUI/RELEASE_1.0_READINESS.md` part 4 (the version watermark, growing seasons, the FPS overlay,
  the multiplayer leftovers, the trims, split screen) have no answer in the repo.
- How 1.0 went up is in RELEASE_1_0_MAP.md, now only in the history (`ZeDUI/tools/release/` at tag `v1.1.7`);
  DEVELOPING.md, "How a build goes to the Workshop", has the steps for both items.

## The sessions

- **Build ZeD-GUI** owns the code and these docs' facts. **QA ZeD-GUI** tests, shoots the gallery and owns the in-game
  scripts. **Design** draws and writes the handoffs in `ZeDUI/HANDOFF_design_*.md`. **Docs** (from Nov 30) keeps the front
  door current: README, DEVELOPING, STATE, this file, the punch list's and readiness file's status and the paths in
  `docs/`. Tell Docs when a release step, a tool or a path changes.
- New add-ons have their own sessions (Dec 6): Quick Loot in `Zomboid/mods/ZeD-QuickLoot` (0.2.2 on the Workshop since
  Dec 7) and Casualties Undead in `Zomboid/mods/ZeD-Casualties` (0.4.0 on the Workshop since Dec 11). The ZeD parts
  Quick Loot calls are listed in `docs/ADDON_API.md` to keep stable.
- Multi-Slot has its own session, which does its mod.info and staging. Its code is public at
  https://github.com/hermit-the-trog/ZeD-MultiSlot (branch master).

## Only Hermit can do these

- Approve pages, change notes and the corkboard; give the go for every upload. Nothing of this is open: his go for 1.1.9
  and 1.2.5 came on Dec 23 at 14:09, after Build had told him what changed in their notes.
- Set required items on Steam (Add/Remove Required Items; the dialog doesn't open for Claude's clicks), and press
  Upload in the game's Workshop window for a new item (Claude's mouse doesn't reach the game).
- Allow the Steam app at the computer when a session has to post there, as with the short change notes after each send.
  It takes two or three taps, for the app and for control of the full screen, and the card closes after about five
  minutes.
- Start the game once with the RDO mod still off (QA asked on Dec 23): the live version then sets that mod's ten
  settings right, which had run together in his settings file.
- Answer the open calls in `ZeDUI/RELEASE_1.0_READINESS.md` part 4.

Decided: `SUCCESSORS` stays empty for 1.0 (Hermit, Nov 30). Under LICENSE section 5, an abandoned project with no one
named passes to everyone under the GPL.

## How to work

- **Build and QA are partners.** Every fix has its own check; nothing counts as done until QA has seen it in the game.
  QA writes findings and never fixes game code; Hermit decides design.
- **One session asks Hermit a given question.** Ask as numbered choices, in plain words.
- **No personal information in the repository:** write `%USERPROFILE%`, `$env:USERPROFILE`, `~` or script-relative
  paths. The shared pre-commit hook refuses the user folder: fix the file, never `--no-verify`.
- **The checkout is shared:** work on a branch in a worktree, stage files by name, never stash, check out or reset in the
  main checkout, leave other sessions' uncommitted files alone. Don't merge into main while `Zomboid/Lua/zedqa.lock`
  reads busy.
- **Shared game:** check the lock, never launch while the game runs, close it when done. QA runs set
  `$env:ZEDQA_NOSTEAM = "1"`, or Steam's Workshop copy shadows the dev mod.
- **Long runs:** Start-Process with output to a file, time limits on every wait, kills by PID only for processes the
  session started.
- **Words:** American spelling, no Oxford comma, never a middle dot; every new string in all 28 languages as labeled
  machine drafts (`AR` is Argentine Spanish). Code comments follow `docs/reference/COMMENT_VOICE.md`.
- **Gamepad rules** (Hermit): focus returns to its origin; directions match the screen; land on the primary action;
  common actions cost the fewest presses; the belt is never a trap.
