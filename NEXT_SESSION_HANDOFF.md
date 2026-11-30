# Next session handoff (rewritten Nov 30 2026, the day before the 1.0 release date)

Read this first, then STATE.md for what is true now. The Nov 11 version of this file (the beta 12 plan) is in git history.

## Where things stand

- **Live:** 0.3.0-beta21c on Workshop item 3824968485 (Nov 22). No more betas; nothing goes public before Dec 1.
- **Hidden, ready for release:** ZeD-GUI 1.0 on its new item 3848812021 and ZeD-GUI: Loadouts on its new item
  3848812318, both fully dressed (pages with the real ids, galleries, threads; Hermit: "Keep them", Nov 30); Multi-Slot
  3841153250 with its 1.0 content. The staged `workshop.txt` files hold the ids.
- **On main:** 1.0.0. `42/mod.info` reads `modversion=1.0.0`, `name=ZeD-GUI`; the corkboard reads V1.0 / PLEASE / HELP /
  TRANSLATE. The 1.0 pages, covers and the 70-picture gallery are done and merged.
- **The plan (Hermit, Nov 29):** on Dec 1, or earlier once all is wrapped up, and only on his go, everything goes up
  together: ZeD-GUI 1.0 on 3848812021, ZeD-GUI: Loadouts on 3848812318 (its code is public at
  https://github.com/hermit-the-trog/ZeD-Loadouts, branch master; tag v1.0.0 at release), ZeD-GUI: Multi-Slot updated in
  place on 3841153250 without [BETA]. The beta item becomes "ZeD-GUI [UNSTABLE]" with the same 1.0 build and its own
  short page (`ZeDUI/workshop/unstable_1.0.bbcode`); from the week after 1.0, new betas go there first. Until then the
  only work is compatibility testing; a game-breaking bug from the final QA pass is fixed before release, everything
  else after.

## The 1.0 upload

`ZeDUI/tools/release/RELEASE_1_0_MAP.md` is the order, step by step, with who does each and how it is checked;
`ZeDUI/tools/release/release_1_0.py` (check, stage, ids, steam-final, steam-golive, verify) does the work that isn't a click on Steam. Where it
stands on Nov 30:

- Done: A (everything pushed in the three repositories), A2 (the release test, 16/16 at both sizes, de570a3d8), B
  (`release_1_0.py check` says READY), and the two new items made and dressed while Hidden (3848812021, 3848812318).
- Still to do while Hidden: Build's SteamCMD final uploads of all three (`release_1_0.py steam-final --go`), after
  Hermit exits the game and Steam.
- Release day, on Hermit's go: `release_1_0.py steam-golive --go` turns all three Public and gives the beta
  the 1.0 build, the title "ZeD-GUI [UNSTABLE]" and its Unstable page. Right after, Hermit sets the required items: Loadouts and Multi-Slot require ZeD-GUI 1.0
  (3848812021), and Multi-Slot's link to the beta is swapped for it. Then `release_1_0.py verify`, the full change list
  on GitHub and v1.0.0 tags in the three repositories. Build sends Docs a line, and README's Workshop link moves to
  3848812021.

DEVELOPING.md, "How a build goes to the Workshop", has the betas' steps and a summary of the 1.0 route.

## The sessions

- **Build ZeD-GUI** owns the code and these docs' facts. **QA ZeD-GUI** tests, shoots the gallery and owns the in-game
  scripts. **Design** draws and writes the handoffs in `ZeDUI/HANDOFF_design_*.md`. **Docs** (from Nov 30) keeps the front
  door current: README, DEVELOPING, STATE, this file, the punch list's and readiness file's status, and the paths in
  `docs/`. Tell Docs when a release step, a tool or a path changes.
- Multi-Slot has its own session, which does its mod.info and staging for 1.0. Its code is public at
  https://github.com/hermit-the-trog/ZeD-MultiSlot (branch master).

## Only Hermit can do these

- Approve the pages, change notes and corkboard; give the upload go.
- Exit the game and Steam so Build can run SteamCMD; on release day, right after the items go Public, set the required
  items (Steam's Add/Remove Required Items; the dialog doesn't open for Claude's clicks).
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
