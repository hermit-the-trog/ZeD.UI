# Mac perf results: hand-off to the Build session (Dec 7 2026)

From the Mac QA session to the Build session on the PC. It answers `ZeDUI/qa/MAC_PERF_HANDOFF.md` and lists what can
be acted on. The full numbers, tables and pictures are in `ZeDUI/qa/regression/2026-12-07_mac_perf.md`. Everything
here was measured on v1.0.23 (origin/main 0caaed7c) and v1.0.22; no mod code was changed.

## Getting the files

The Mac can't push. The work is one commit on a local branch `mac-perf` (on top of origin/main 0caaed7c), carried to
the PC as a git bundle, `mac-perf.bundle`. On the PC, in the ZeD.UI checkout:

```
git bundle verify mac-perf.bundle
git fetch mac-perf.bundle mac-perf:mac-perf
git checkout mac-perf
```

It adds only new files: the report and this hand-off, 20 run reports `ZeDUI/qa/regression/2026-12-07_mac_*.md`, 8
pictures in `ZeDUI/qa/mac_perf_pics/` and the macOS runner and QA scripts in `ZeDUI/tools/qa/mac/`. It can be merged
as it is. If the bundle doesn't reach the PC, this file alone is enough to act on.

## The short version

1. **Performance mode: no action needed.** No stutter on the laptop. The PC's 2 to 5 ms rise in p95 did not repeat.
2. **"Feels slow": act on this.** A rolled-up half takes 0.3 to 0.5 s to come back, and clicking its bar makes it
   later. The game's own inventory comes back at once. It's responsiveness, not frame rate. Fix A below.
3. **A lead, not a bug:** ZeD's draw calls double when the loot lists are long. Item C below.
4. Two small things to check (item D).

**Hermit has decided (Dec 7): do A1 to A3, and keep the instant roll-up on a click on the ground.** Do not do A4.

## The laptop

MacBook Pro 16-inch (2024), Apple M4 Pro (10 performance and 4 efficiency cores), 48 GB, macOS 26.7.3, plugged in.
Built-in screen fullscreen 3456 x 2234 at 120 Hz, frame cap 120. Project Zomboid 42.22.2 (the PC ran 42.23.0-RC2).
ZeD UI scale Auto, font size 2. Mods: ZeD UI, ZeD Loadouts, Dishes. Each run in its own `-cachedir` copy.

## 1. Performance mode (no action)

- **Normal scene:** all eight setups (v1.0.22, and v1.0.23 Off, Lighter and Lightest, each in Full and Lite) hold
  the 120 fps cap in all eight perf_now scenes: 8.3 to 8.5 ms average, p95 10 to 17 ms. Lighter's and Lightest's p95
  is the same as Off's or a little lower. ZeD's own cost a frame (Full): Off 0.4 to 2.1 ms, Lighter 0.3 to 1.1,
  Lightest 0.2 to 0.7. The PC at 4K: 3.3 to 10.9.
- **Crowded scene** (300 zombies, 80 bodies, 54 cars, 240 floor items, 800 trunk items, 157 inventory items): with
  the windows open the game falls to 10 to 11 ms (Full) and 11 to 14 ms (Lite) in Off (v1.0.22: up to 13 and 15).
  Lighter gets most of that back (8.4 to 10.5 ms), Lightest holds 8.3 to 8.5 in every scene. p95 and worst frames with the mode on are no worse
  than Off (Lightest p95 15 to 17, worst 13 to 26).
- **By eye** (crowded scene): open and close 9 to 25 ms in Off, 25 to 42 in Lightest. Drawer starts in 12 to 16 ms
  (Off) and 14 to 49 (Lightest), and is done in about 150 ms (Off) or 75 to 109 (Lightest, fewer bigger steps).
  Drag locked to the pointer in both (0 px spread). Escape: 6 ms, closes both windows and opens the pause menu in one
  press, Resume restores them. Nothing hitched.
- perf_micro: text wrapper 3.4 to 3.9 us a call (the PC about 7).

**Read for the Build session:** the PC's p95 rise looks tied to the PC (4K, 1.75x scale, the RC2 build or its GPU
driver), not to the mode itself. Nothing to fix in the mode from this side. If it needs chasing, rerun the PC's
`perf292_batch.ps1` once at 1440p to see if the rise follows the resolution.

## 2. Fix A: a rolled half comes back too slowly (act on this)

### What was measured

Normal scene, v1.0.23 Off, both windows' halves unpinned (`2026-12-07_mac_roll_off.md`). The timer
(`tools/qa/mac/feel_logger.lua`) logs each input and the first interface draw that shows a change.

| What | Time to the change on screen |
|---|---|
| Left click on the ground: unpinned halves roll up | 4 to 14 ms, in one step (869 px to 54 px) |
| Pointer leaves the window: it rolls up | 2216 ms |
| **Click a rolled title bar: it comes back** | **468 to 512 ms after the press, 319 to 403 ms after the release** |
| Close box | 43 ms after the release (165 after the press) |
| Reopen with the inventory key | 5 ms |

The game held 120 fps throughout (median 8 ms, p95 12, worst 21). In Lightest each change can show up to 50 ms
later (20 interface draws a second); the roll run was not repeated there.

The game's own `ISInventoryPage` comes back **at once** on any mouse move over its title bar, rolls up only after the
pointer has been moving outside for a while (`collapseCounter > 120`), and never rolls on a click on the ground. So
ZeD rolls away faster than the game and comes back slower. That is the most likely "feels slow."

### Why it takes that long

All in `42/media/lua/client/ZeD/WindowHalves.lua`:

1. `H.REST_MS = 300` (line 46): the pointer must rest on the rolled bar for 300 ms.
2. `H.update` (line 768) runs only on the engine's 100 ms UI tick (`ZeD_Window:_autoCollapse`, called from
   `Organisms.lua` line 1854). So the 300 ms is measured in 100 ms steps: 300 to 400 ms in practice.
3. **A press holds every timer.** In `H.update` the `hold` test (line 808) includes `isMouseButtonDown(0)`, and
   the `else` branch clears `restSince`. A player who clicks the rolled bar (the natural thing to do) restarts the
   wait, and the half only comes back 300 to 400 ms after the release. That's why the time from the press was about
   half a second.

### The fix (my pick, A1 to A3 together)

- **A1. Lower `H.REST_MS` to about 120.** Still long enough that a pointer passing over the bar on its way elsewhere
  does not unroll it (that's what the rest is for, per the comment above line 826).
- **A2. Check the rest every frame, not every 100 ms.** For example, run just the rolled-bar rest part of
  `H.update` from a per-frame hook. `ZeD_Window._drawTop` (Organisms.lua line 1294) already calls
  `_watchBoxes()` every drawn frame for the same reason ("update() runs only every 100 ms"). Keep it cheap: only the
  rolled halves, only `H.hit` and the clock. In Lightest the window still shows the change at the next of 20 draws a
  second, which is fine.
- **A3. A left press on a rolled half's bar brings it back at once**, like the game's own pages, instead of holding
  the timer. Keep the existing guards: not on the pin (`H.onPin`), not while aiming, not a half rolled by hand
  (`st.hand`), not with a controller, not while an item is dragged (the drag already has its own rule at the top of
  `H.update`).

Expected result: hovering brings a half back in about 0.12 to 0.15 s; clicking it brings it back in under 20 ms.

### Hermit's choice: 1 (decided Dec 7)

1. **A1 to A3 only. Chosen: keep the ground-click roll-up as it is.**
2. (Not chosen.) A1 to A3, and A4: stop rolling up on a click on the ground (`H.worldPress`, line 1015, hooked to
   `OnMouseDown` and `OnRightMouseDown` at the end of the file). The 2 s timer and aiming would still roll the halves
   up, as the game's own inventory does. The windows would stay over the world longer after a click.
3. (Not chosen.) Leave it as it is.

### How to check the fix

`tools/qa/mac/feel_logger.lua` and `tools/qa/mac/unpin_halves.lua` are plain Lua and run on the PC through the normal
bridge. A PC manifest (paths are from `ZeDUI/tools/qa`):

```
zedqa_prelude.lua | pre | timeout=120
perf292_probe.lua | p292 | timeout=60
mac/unpin_halves.lua | unp | timeout=60
mac/feel_logger.lua | feel | timeout=300
```

While it runs (240 s), do by hand: click the ground, click a rolled title bar, hover a rolled bar without clicking,
move off the window and wait, the close box, the inventory key. Then grep `ZEDQA feel`. Each "seen" line gives the
time from an input to the first change on screen. Pass: a rolled bar comes back within about 150 ms of a hover and
20 ms of a click. Also check by hand that sweeping the pointer across a rolled bar on the way to the world doesn't
unroll it.

Note on reading the log: each input is matched to the next change on screen, so an input that changes nothing shows
up later against an unrelated change (for example "release ... after 8110 ms"). Read the lines in order.

## 3. Item C: draw calls grow with long loot lists (a lead)

In the crowded scene ZeD's own cost in Off doubles in the window scenes (equip 2.1 to 4.2 ms a frame) and so do its
draw calls (equip 311 to 631 a frame; pair_loot 196 to 300; maps 304 to 495). The only window-side difference is
longer lists: 240 items on the floor and 157 in the inventory (26 item types). Lighter and Lightest hide it (equip
1.6 and 0.9 ms). Worth a look on the PC: are list rows that are scrolled out of view still drawn or measured? If the
lists already skip hidden rows, it's just more visible rows and nothing to fix. The crowded save is easy to rebuild:
`tools/qa/mac/stress_build.lua` (tag sbd) on a copy of ZeD-QA, then quit to the menu so it saves; numbers can be
changed through `ZEDQA_STRESS`.

## 4. Item D: small things to check

- **Character window width after the first roll-down:** in the roll run the Character window was 723 px wide before
  rolling up and 745 px after it came back, and stayed 745 after a close and reopen. Probably `H.gridHug` fitting the
  grid. Check it's on purpose; if not, the window grows a little the first time it unrolls.
- **The "Error 1" badge seen once in the Mac runs came from the QA timer, not ZeD.** `Keyboard.getKeyName` throws for a
  mouse button sent as key 10000; `feel_logger.lua` now wraps it in pcall. Nothing to fix in the mod. It's a reminder
  that `Keyboard.getKeyName` throws for a code past the keyboard (mouse buttons come in as 10000 and up). In the mod,
  most calls are already in pcall. One is not: `ZeD_Belt.lua` line 341, `B.keyLabel`, calls
  `Keyboard.getKeyName(code)` on the Hotbar binding. If a player can bind a hotbar slot to a mouse button, the belt
  label would throw. Not reproduced; a pcall there (as in `ZeD_SurvivalGuide.lua` line 138) costs nothing. The
  unguarded calls in `ZeD_MainMenuModsPanes.lua` line 268 and `ZeD_Dashboard.lua` lines 2501 to 2502 use the global
  `getKeyName`, which may handle those codes; worth the same look.

## 5. Not done on the Mac

- A battery run with Low Power Mode (Hermit hasn't answered; it needs the charger unplugged).
- Video clips (no recorder installed); timings and pictures instead.
- The roll timings in Lightest (expected: the same plus up to 50 ms).

## 6. The macOS runner, for later Mac runs

`ZeDUI/tools/qa/mac/` (Python 3 and bash, nothing installed): `stage_mac.sh` makes a `~/ZomboidStaged*` game folder
from a git ref; `zedqa_run_mac.py` runs a manifest through the bridge (each launch needs one click on "click to
start"); `perf_mac_batch.sh` runs before, off, lighter and lightest in both styles; `mac_compare.py` makes the
tables. The Mac's inventory key is I, not Tab. Two lessons: `git archive ... 42 common` fails on main (no common
folder) while the pipe exits 0, so archive to a file first; and don't edit a bash script while it's running.

## 7. What the Build session did (Dec 7 2026)

- **A1 to A3 (built, not yet checked in the game).** `H.REST_MS` is 120. `H.frameRest` in WindowHalves.lua runs every
  drawn frame from `ZeD_Window._drawTop`: the rest on a rolled bar is timed frame by frame, and a click on a rolled
  bar brings the half back on the release. It counts on the release, not the press, so a press that drags the
  window by its rod or title bar is not unrolled under it. A click is a press and release within 4 px with the window
  unmoved. The guards are as asked: not on a pin, not aiming, not a half rolled by hand, not with a controller, not
  while an item is held. The roll-up on a click on the ground is unchanged (no A4). dual_pin_sim has 23 new checks
  (FRAME) and its REST and EVEN timings are updated for 120 ms.
- **C: nothing to fix.** List rows and stack headings (InventoryRenderer, `y + rowH <= contentTop or y >= h`) and
  grid cells (`drawGridCell`) scrolled out of view are already skipped, so the extra draw calls are from more
  visible rows.
- **D: the key names.** `B.keyLabel` (ZeD_Belt.lua) and the mods pane's key row (ZeD_MainMenuModsPanes.lua) now call
  the key-name functions in pcall. ZeD_Dashboard.lua's were already in one.
- **D: the width after the first roll-down (723 to 745 px).** Not changed. It is most likely `H.gridHug` fitting a
  grid to whole columns once the window is still. It's worth one look in QA's feel run: it should happen only in grid
  view.
