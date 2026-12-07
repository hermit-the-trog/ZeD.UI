# Next session handoff (rewritten Nov 30 2026, the day 1.0 went out; brought up to date Dec 6 2026)

Read this first, then STATE.md for what is true now. Earlier versions of this file are in git history.

## Where things stand

- **Stable is 1.0.21** on Workshop item 3848838351, public, titled "ZeD-GUI - UI Overhaul [42.22 & 42.23]" (Hermit's
  title, Dec 4). It runs on 42.22 and on the 42.23 Pre-Release. Stable updates go up with `send_stable.py`, page-only
  changes with `send_page_stable.py` (DEVELOPING.md, "The stable item").
- **Unstable is 1.0.22** on 3824968485, "ZeD-GUI [UNSTABLE] [v1.0.22]", Unlisted since Dec 4 (Hermit). Every stable
  build also goes to Unstable under the same number; Unstable may be ahead, never behind (Hermit, Dec 5).
- **Shipped since 1.0:** 1.0.11 to 1.0.16 on Unstable, then stable 1.0.17 (Dec 3) with all of it; 1.0.18 and 1.0.19
  on Unstable (Lifestyle: Hobbies in ZeD's windows, the HUD fade, the DJ booth); 1.0.20 and 1.0.21 on both (Dec 5);
  1.0.22 on Unstable (Loot Tracker). ZeD supports This Is Your Life, KillCount, WorldMap Name Symbols, Roadworthy,
  Lifestyle: Hobbies and Loot Tracker. Each build is listed in STATE.md.
- **Add-ons:** ZeD-GUI: Loadouts (3848812318) and ZeD-GUI: Multi-Slot (3841153250) are still 1.0, public.
- **Lua Console 93 1.0.1** is live since Dec 2 (tag `lc93-v1.0.1`, Workshop 3839217454).
- **Collections**, public since Dec 4: ZeD-GUI Supported Mods (3850910391), ZeD-GUI and add-ons (3850913080) and Tested
  with ZeD-GUI (3850914061). The stable page links all three.
- **On main, not uploaded, all passed QA on Dec 6:** the performance mode and its cheaper drawing (punch 292), a click
  in the game world rolling up the windows (296), a watch's card showing its face (297), the player picking the list's
  columns (298) and the occupation and traits screen, option B (299). Build's branch `punch-nov30` is merged into main.
  `42/mod.info` reads 1.0.23.
- **Frozen since Dec 6 (Hermit):** 299 was the last feature for the next upload, which he calls 1.0.22 (ETA Monday
  Dec 8). Only fixes for what QA finds go in now.

## What comes next

- QA's release test on the frozen code, then the send on Hermit's go. Which number it goes up under is [check]
  (Unstable already has a 1.0.22). Still open: 291 and 295.
- After that upload: split view (107), support for Atmospheric Looting (300) and You Are Here: The 1993 Atlas (301),
  and the game's mod options page organized (303, not yet a punch row). The Coroner: Autopsy (302) is for the build
  after.
- Testers report in the pinned "QA, Tester, and Bug reports" thread on the Unstable item, not as contributors
  (https://steamcommunity.com/workshop/filedetails/discussion/3824968485/574930338697167281/).
- The next build is 1.0.23. Uploads go only on Hermit's own go, after QA's one final test on the frozen code (no
  fix-retest loops).
- When Hermit edits a page on Steam, copy his text into the page file (stable: `description_1.0_v4.bbcode`) so
  `release_1_0.py verify` keeps matching. The stable page is close to the 7,940-byte limit the tools allow.
- Waiting on The Indie Stone: Hermit posted the 42.23 question (`ZeDUI/workshop/tis_question_42_23_saves.txt`) on the
  Project Zomboid Discord. Their answer bears on punch list 275 and on how ZeD's Load screen works on 42.23.
- After-1.0 work in the project memory: ZeD's own map drawing; ModSupport for Map Legend UI, Authentic Z and Bandits
  NPC; right-click rows from other mods with no icon; the game's poster on the desk; a trailer and moving gallery pages
  (Hermit, Dec 4).
- The open calls in `ZeDUI/RELEASE_1.0_READINESS.md` part 4 (the version watermark, growing seasons, the FPS overlay,
  the multiplayer leftovers, the trims, split screen) have no answer in the repo.
- How 1.0 went up is in `ZeDUI/tools/release/RELEASE_1_0_MAP.md`; DEVELOPING.md, "How a build goes to the Workshop",
  has the stable and Unstable steps.

## The sessions

- **Build ZeD-GUI** owns the code and these docs' facts. **QA ZeD-GUI** tests, shoots the gallery and owns the in-game
  scripts. **Design** draws and writes the handoffs in `ZeDUI/HANDOFF_design_*.md`. **Docs** (from Nov 30) keeps the front
  door current: README, DEVELOPING, STATE, this file, the punch list's and readiness file's status, and the paths in
  `docs/`. Tell Docs when a release step, a tool or a path changes.
- New add-ons have their own sessions (Dec 6): Quick Loot in `Zomboid/mods/ZeD-QuickLoot` (0.2.0, the smaller list
  beside the character, not yet checked in the game) and Casualties Undead in `Zomboid/mods/ZeD-Casualties`. The ZeD
  parts Quick Loot calls are listed in `docs/ADDON_API.md` to keep stable.
- Multi-Slot has its own session, which does its mod.info and staging. Its code is public at
  https://github.com/hermit-the-trog/ZeD-MultiSlot (branch master).

## Only Hermit can do these

- Approve pages, change notes and the corkboard; give the go for every upload.
- Set required items on Steam (Add/Remove Required Items; the dialog doesn't open for Claude's clicks), and press
  Upload in the game's Workshop window for a new item (Claude's mouse doesn't reach the game).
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
