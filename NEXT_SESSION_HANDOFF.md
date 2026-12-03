# Next session handoff (rewritten Nov 30 2026, the day 1.0 went out)

Read this first, then STATE.md for what is true now. Earlier versions of this file are in git history.

## Where things stand

- **1.0 is out, Public since Nov 30 2026:** ZeD-GUI 1.0 on Workshop item 3848838351, ZeD-GUI: Loadouts on 3848812318,
  ZeD-GUI: Multi-Slot on 3841153250. `release_1_0.py verify` matches all four items; tag v1.0.0 is on all three
  repositories.
- **The Unstable channel:** the old beta item, 3824968485, is now "ZeD-GUI [UNSTABLE]" with the same 1.0 build, its
  own animated cover and a short page that links to 1.0. Players can subscribe to both but turn on only one in a
  playthrough. New builds go to the Unstable item first, by "The Unstable item" in DEVELOPING.md.
- **Finished after the release (Nov 30):** the required items are set (Loadouts and Multi-Slot require 3848838351;
  Multi-Slot no longer requires the Unstable item), and `CHANGELOG_1.0.md` lists every change in 1.0, linked from the
  1.0 change note.
- **The 42.23 Pre-Release:** main runs on the game's Pre-Release 42.23.0 RC1 and QA passed it on Nov 30 (eee4aec73).
  It went to the Unstable item that evening as "1.0.1 Unstable 1" (tag `v1.0.1-unstable1`, `send_unstable.py`); stable
  1.0 stays as released for 42.22. What 42.23 refuses to mods, ZeD's
  answers (`ZeD.Compat` in `shared/ZeD/GameCompat.lua`, `ZeD.SaveAccess` in `client/ZeD/ZeD_SaveAccess.lua`) and the
  known limits are in STATE.md.
- **1.0.12 (sent as 1.0.1 Unstable 2), Dec 1:** on the Unstable item (tag `v1.0.1-unstable2`, 882eccbd0), with punch list 269, 273 to 277,
  279 and 280 and the 42.23 Files tab, listed in STATE.md. QA passed it on 34c3b1ca4 and on f1bef9696; verify reads
  all four items Public and right.
- **1.0.13 (sent as 1.0.1 Unstable 3), Dec 1, live now as ZeD-GUI [UNSTABLE] [v1.0.13]:** on the Unstable item (tag `v1.0.1-unstable3`, 6faffaee3) with 278, Pay your respects
  (In Memoriam), built from Hermit's approved mockup and checked by QA on 42.23 (bb8a7bd3e): a button on the death
  screen and a gravestone app on the desk, the reports kept outside the save. Details in STATE.md.
- **1.0.14, Dec 2, live now as ZeD-GUI [UNSTABLE] [v1.0.14]:** on the Unstable item (tag `v1.0.14`, 4b9c27c29), the
  first build sent under a plain number. It adds This Is Your Life support in ZeD's parts (the mod's new-character
  pages full screen over the desk in the mod's layout and art, its Survivor Journal as a ZeD book, its voice lines in
  ZeD's speech bubble), close boxes on every pop-out, cleaner right-click menus with Enter Vehicle and Vehicle
  Mechanics on a car, and the Looks rows fix. QA's full run before it passed. Details in STATE.md.
- **1.0.15, Dec 2, live now as ZeD-GUI [UNSTABLE] [v1.0.15]:** on the Unstable item (tag `v1.0.15`, 92a86d452) with
  KillCount support (the Journal's Zombies Killed list reads the mod's counts), WorldMap Name Symbols support (its
  place names on ZeD's map) and the Journal write box fix. Details in STATE.md.
- **Lua Console 93 1.0.1, live since Dec 2** (tag `lc93-v1.0.1`, 087f98cfe, Workshop 3839217454): on 42.23 its help
  and messages name `Zomboid/mod_storage/luaconsole93`; new page and gallery. Details in STATE.md.

## What comes next

- Roadworthy (Workshop 3828608843) is the next mod to get full support (punch list 281, Hermit Dec 2).
- The next Unstable build is 1.0.16 (`send_unstable.py <note> 1.0.16`). A version is numbers and dots only; the builds
  sent as "1.0.1 Unstable 1" to "3" are 1.0.11 to 1.0.13 (DEVELOPING.md, "The Unstable item").
- Later builds for the Unstable item (3824968485) go up by "The Unstable item" in DEVELOPING.md, once Hermit approves
  the change note and gives the go.
- When Hermit edits a page on Steam, copy his text into the page file so `release_1_0.py verify` keeps matching (his
  Nov 30 edit to the 1.0 page's compatibility line is in `description_1.0_v3.bbcode`, 4dc0c78ca).
- Waiting on The Indie Stone: Hermit posted the 42.23 question (`ZeDUI/workshop/tis_question_42_23_saves.txt`) on the
  Project Zomboid Discord, and another mod author raised Mod Storage and getModFileWriter in #mod_development the same
  day. Their answer bears on punch list 275 (a chat color picked in ZeD's chat isn't kept on 42.23) and on how ZeD's
  Load screen works on 42.23.
- After-1.0 work in the project memory: ZeD's own map drawing; ModSupport for Map Legend UI, Authentic Z and Bandits
  NPC; right-click rows from other mods with no icon; the game's poster on the desk.
- The open calls in `ZeDUI/RELEASE_1.0_READINESS.md` part 4 (the version watermark, growing seasons, the FPS overlay,
  the multiplayer leftovers, the trims, split screen) have no answer in the repo.
- How 1.0 went up is in `ZeDUI/tools/release/RELEASE_1_0_MAP.md`, with the rehearsal's lessons; DEVELOPING.md,
  "How a build goes to the Workshop", has the beta steps and the 1.0 route.

## The sessions

- **Build ZeD-GUI** owns the code and these docs' facts. **QA ZeD-GUI** tests, shoots the gallery and owns the in-game
  scripts. **Design** draws and writes the handoffs in `ZeDUI/HANDOFF_design_*.md`. **Docs** (from Nov 30) keeps the front
  door current: README, DEVELOPING, STATE, this file, the punch list's and readiness file's status, and the paths in
  `docs/`. Tell Docs when a release step, a tool or a path changes.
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
