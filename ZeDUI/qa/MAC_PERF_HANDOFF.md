# Hand-off: a performance test of ZeD-GUI on a Mac laptop

Written December 7, 2026 by the Build session on the gaming PC, for a new Claude session the director
starts on a Mac laptop. Read this whole page first, then `DEVELOPING.md` (the section "How a change is
checked"), then the Dec 6 performance report named below.

## Who you are working for

Hermit is the director: he/him, not a coder. He decides what ZeD looks like and does; you never ask him to
make a technical choice. When you write to him:

- Use plain words, short sentences and no jargon. Use American spelling.
- Use no Oxford comma ("A, B and C"), no middle dots and no all caps.
- Answer a question first, from what you already know, before you run anything.
- When you need a decision, give numbered choices with your pick first.
- Show him pictures of anything on screen; a description can't be approved.

## Why this test

1. **Performance mode needs a slower machine.** ZeD 1.0.23 (on the Unstable Workshop item since Dec 7) added
   Performance mode in ZeD setup, Look: Off, Lighter or Lightest. On the gaming PC it cut ZeD's drawing time
   by 45 to 83 percent. But the slowest 5 percent of frames rose 2 to 5 ms, because the interface is drawn 30
   or 20 times a second and a few frames carry all of it. The open question from that test: **does that
   unevenness show as stutter on a machine that isn't a big gaming PC?** Nobody has looked on one yet. This
   laptop is that machine.
2. **A player said ZeD feels clunky.** On Dec 7 the player said opening, closing and moving the windows feels
   slow and unresponsive compared to the game's own UI. Find out whether that shows here and where: opening
   the inventory, the side drawer sliding out, dragging a window, closing with Escape.

Never call any computer slow or weak, in the report or to Hermit. Say "the laptop" and give its specs.

## What to measure

Use the laptop's own screen, fullscreen at its native resolution, with the game's default UI scale. Write
both into the report.

1. **The numbers**, for each of the six setups (Performance mode Off, Lighter and Lightest, each in the Full
   style and the Lite style):
   - `ZeDUI/tools/qa/perf_now.lua`: the eight scenes (frame times, p95, the slowest frame)
   - `ZeDUI/tools/qa/suite_perf.lua`: ms a tick on each tab
   - `ZeDUI/tools/qa/perf_micro.lua`: the machine's own draw cost, once is enough

   Also run the same scripts once on the v1.0.22 tag, mode-free, as the "what players had" line. The
   manifests `perf292_full.txt` and `perf292_lite.txt` show the order the PC used.
2. **By eye**, Off against Lightest:
   - open and close the Character and World windows
   - slide the drawer out
   - drag a window across the screen
   - switch tabs
   - scroll a long inventory list

   Note anything that hitches or lags. If you can, record a short clip; if not, take screenshots.
3. **The machine**: Mac model, chip, memory, macOS version, the game's build number. Leave out serial
   numbers, names and anything else personal.

Compare against the PC: `ZeDUI/qa/regression/2026-12-06_p292_check.md` (the summary) and the
`2026-12-06_p292_*` run reports beside it.

## How to run it on the Mac

The PC's runner, `zedqa_run.ps1`, is PowerShell and Windows paths. You don't need it: the test bridge is only
files.

1. **The mod.** Get the repository (`github.com/hermit-the-trog/ZeD.UI`, public) at tag `v1.0.23`, so the
   game loads it as `~/Zomboid/mods/ZeD-UI/42/`.
   - The dev copy has `QABridge.lua`; the Workshop copy doesn't.
   - If the Steam account is subscribed to ZeD-GUI on the Workshop, launch with `-nosteam`, or the Workshop
     copy wins over the dev copy.
   - Check first which mod folder the game actually loads.
2. **Launch with `-debug`.** The bridge does nothing without it.
3. **The QA save.**
   - Test in `~/Zomboid/Saves/Sandbox/ZeD-QA` only, never in a real save.
   - If it isn't there, `ZeDUI/tools/qa/zedqa_new_qa_save.lua` builds it: run it at the main menu, then once
     in game.
   - Its `mods.txt` must list `mod = ZeD_UI,`.
4. **The bridge.**
   - Copy a test script to `~/Zomboid/Lua/zedqa.lua`, then change the text of `~/Zomboid/Lua/zedqa.go`; the
     game runs the script.
   - Read its `ZEDQA <tag>` lines in `~/Zomboid/console.txt`. That file is replaced at every launch, so copy
     it before you relaunch.
   - Run `zedqa_prelude.lua` first, then `zedqa_pin_windows.lua`, as the manifests do.
5. **The FPS readout stays on, in every run and every picture.** Hermit asked for it. Put the Lua in
   `$FpsPrefix` near line 181 of `ZeDUI/tools/qa/zedqa_run.ps1` in front of each script; it draws FPS, the
   frame time, the slowest frame and the game's average in the corner.
6. **Performance mode.** Set it in ZeD setup by hand, or by script through `ZeD.Settings.perfModeOption` and
   `ZeD.Settings.perfApply` (`42/media/lua/client/ZeD/Settings.lua`, near line 660). Lighter and Lightest also
   set two of the game's own options (the interface rate and offscreen UI), and Off puts them back. Check that
   each run loaded what you meant: `perf292_probe.lua` prints the version, the mode and the rate.
   Style (Full or Lite) is in ZeD setup, Look.

## Rules on this machine

- Install nothing without asking Hermit first, with numbered choices. Use what the Mac already has.
- Never use Chrome. Never sign in to anything or type a password.
- Never close or kill programs you didn't start, and never touch his real saves or his own game settings.
  If a test needs settings changed, note what they were and put them back.
- Change no mod code. This session measures and reports; the Build session on the PC makes any fixes.
- The repository is public: no personal information in anything you commit (no user names in paths, no
  e-mail addresses, no serial numbers).

## What to hand back

- A report, `ZeDUI/qa/regression/2026-12-07_mac_perf.md`, containing:
  - the machine
  - a table of the six setups and the v1.0.22 line against the PC's numbers
  - the by-eye notes
  - a plain answer to the two questions above
- Pictures downscaled to JPG under 1 MB each; keep full-size captures out of the repository.
- Commit on a branch named `mac-perf` and push it if this Mac can push to GitHub. If it can't, leave the
  files and tell Hermit where they are; the Build session picks them up.
- Then a short note to Hermit, in his words: what you found and any choice he needs to make, as numbered
  options.
