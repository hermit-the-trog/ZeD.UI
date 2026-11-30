# Next session handoff (rewritten Nov 30 2026, the day before the 1.0 release date)

Read this first, then STATE.md for what is true now. The Nov 11 version of this file (the beta 12 plan) is in git history.

## Where things stand

- **Live:** 0.3.0-beta21c on Workshop item 3824968485 (Nov 22). No more betas; nothing goes to the Workshop before Dec 1.
- **On main:** 1.0.0. `42/mod.info` reads `modversion=1.0.0`, `name=ZeD-GUI`; the corkboard reads V1.0 / PLEASE / HELP /
  TRANSLATE. The 1.0 pages, covers and the 70-picture gallery are done and merged.
- **The plan (Hermit, Nov 29):** on Dec 1, or earlier once all is wrapped up, and only on his go, everything goes up
  together: ZeD-GUI 1.0 as a new Workshop item, ZeD-GUI: Loadouts as a new item (its code is public at
  https://github.com/hermit-the-trog/ZeD-Loadouts, branch master; tag v1.0.0 at release), ZeD-GUI: Multi-Slot updated in place on
  3841153250 without [BETA]. Until then the only work is compatibility testing; a game-breaking bug from the final QA pass
  is fixed before release, everything else after.

## Before the 1.0 upload

1. QA: the release test on main as it is now, at 4K and at 1280x800 (`ZeDUI/qa/RELEASE_TEST.md`), ZeD alone and ZeD
   with Loadouts. The last full run (Nov 28, 61a7db4e4) predates eight merges; STATE.md lists them.
2. Build: the upload route for a new item. `ZeDUI/tools/release/make_vdf.py` writes the beta item's id and reads the
   `tester_*` files; 1.0 needs the new item, `description_1.0_v2.bbcode` and a change note (none exists yet). `url=` in
   `42/mod.info` names the beta item.
3. Build: stage (`stage_workshop.ps1 -DryRun`, then `-Version 1.0.0`) and the true staged check from `ZomboidStaged` at
   4K and Deck size.
4. Hermit: the go, then the SteamCMD line for each item. After the new item exists, fill `ZEDGUI_ID` and `ZEDGUI_LINK`
   in the three pages and the add-on pages' links.
5. After the upload: remove the staged Contents, tag `v1.0.0`, push the tag; README's Workshop link moves to the new
   item; the beta page's "December 4" line is retired with it.

DEVELOPING.md, "How a build goes to the Workshop", has the steps the betas used.

## The sessions

- **Build ZeD-GUI** owns the code and these docs' facts. **QA ZeD-GUI** tests, shoots the gallery and owns the in-game
  scripts. **Design** draws and writes the handoffs in `ZeDUI/HANDOFF_design_*.md`. **Docs** (from Nov 30) keeps the front
  door current: README, DEVELOPING, STATE, this file, the punch list's and readiness file's status, and the paths in
  `docs/`. Tell Docs when a release step, a tool or a path changes.
- Multi-Slot has its own session, which does its mod.info and staging for 1.0. Its code is public at
  https://github.com/hermit-the-trog/ZeD-MultiSlot (branch master).

## Only Hermit can do these

- Approve the pages, change notes and corkboard; give the upload go; run SteamCMD.
- Add the gallery pictures on each item page by hand.
- The open calls in `ZeDUI/RELEASE_1.0_READINESS.md` part 4 (the version watermark, growing seasons, the FPS overlay, the
  multiplayer leftovers, the trims, split screen at 1.0, which release checks to run) have no answer in the repo.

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
