# Punch 292, cheaper to draw (5dd878879): measured and looked at (QA, Dec 6 2026)

Code: before = 467e58a27 (main just before the change), after = 5dd878879. The On numbers are against this
morning's main 9e97dabee (2026-12-06_p292_check.md), so they also carry punches 297 and 298; read them as a check
that nothing got worse, not as the change's own gain. Steam build 42.23.0-RC2.
How: perf292_batch.ps1, the same as this morning (each run from its own fresh separate game folder with the same copy
of the ZeD-QA save; the real Zomboid folder never touched), the Full style only (perf_now, suite_perf, perf_micro and
the function profile pfn). Off at 4K: two runs of each version; Off at 1280x800 and On at both sizes: one run.
Run reports: 2026-12-06c (after), 2026-12-06e (after, second 4K), 2026-12-06d and 2026-12-06f (before)
_p292_<off|on>_<4k|deck>_full.md. The eye checks: perf292_keep.ps1 at 4K and at 1280x800, game left open.
Pictures: Zomboid/Screenshots/qa_p292 (p292c_*, not in the repo).

## Result

| Check | Result |
|---|---|
| Draw calls (CEN) down | yes in every scene but the HUD: 4K 8 to 20%, 1280x800 10 to 39% (card 567 to 348, Equip 863 to 672). The HUD's count rises (66 to 78) because the belt's borders are now plain rects, which the census counts one each where a border counted one for four; the Java calls under them fall (about 74 to 48 a frame on the HUD) and the belt's own time falls (0.62 to 0.56 ms a frame) |
| 1280x800, Off: time down | yes, a real gain: ZeD's UI ms a frame on the card 5.6 to 4.2, Equip 10.2 to 7.8, Loot pair 3.1 to 2.9, Craft 3.8 to 3.5; suite_perf lower on 11 of 13 tabs (Equip 15.5 to 13.5, Health 11.7 to 9.1, Build 12.8 to 10.9). Equip's frame 16.8 to 13.5 ms |
| 4K, Off: time down | modest: suite_perf (the steadier measure) lower on 11 of 13 tabs in both runs, by 0.2 to 1.5 ms a tick (Journal 11.3 / 11.7 to 10.2 / 10.1, Maps 12.8 / 13.1 to 11.9 / 11.9). The scene averages overlap between the two versions (one first pass read slower; its second run and the before's own second run show it was noise) |
| On: nothing worse | within noise at 1280x800 (a little lower in most scenes); at 4K within this morning's 2 ms spread, Equip 9.1 to 10.3 the largest |
| perf_micro | unchanged (the machine the same) |
| Same pixels, 4K Light | pass: the two title bars (close box, stripes, title, stats) and the four window corners with their grow boxes match a picture taken before the change pixel for pixel (0 pixels differ) |
| Grow boxes lit while dragging | pass in Light, Dark and High contrast at 4K and 1280x800: the ridges turn the accent while the grip is held (p292c_04_*, p292c_1280_*_griplit) |
| Close boxes, plain and hovered | pass in all three themes at both sizes: the hover fill shows; the X is a clean 1-pixel cross at 1x (p292c_03_*, p292c_1280_*_closehover) |
| Title bar stripes beside the title and the stats | pass in all three themes at both sizes, the gap round the words as before |
| The belt bar follows a weapon's condition | pass: the shotgun on Belt 1 set to 5 of 10, then 1 of 10; 0.6 s later the bar read 3 amber blocks, then 1 red, from 5 green (p292c_05_belt_*) |

## Notes

- One Lua error line in the 1280x800 eye-check game, after its start list (the run report, written at the end of the
  start list, is clean). It was most likely my own: a check line I sent the game read "then ;", which the game's Lua
  does not take, and that call never answered. The folder was removed before I read the line, so this is not proven.
- The mirrored corner grip (a window docked the other way round) was not on screen in this layout; the corners that
  were (all four of both windows) matched.
- Not done: the Lite style (Build asked for Full), Strong, a slow machine.

## Put back

Every run in the separate folder, removed after with the save copy; the batch's scratch trees removed (git worktree
list shows only the usual ones). The real Zomboid folder: options.ini untouched since Dec 5, no perfMode line in
ModOptions.ini, no ZeD_perfmode_was.txt, latestSave the director's, the lock free, the game closed.

## The numbers

#### 4K, Off, two runs each: before (467e58a27) and after (5dd878879)

| Scene | frame avg, before (run 1 / 2) | after (run 1 / 2) | ZeD UI ms, before | after | draw calls, before | after |
|---|---|---|---|---|---|---|
| hud | 8.3 / 8.3 | 8.3 / 8.4 | 1.1 / 1.1 | 1.1 / 1.1 | 65.6 / 65.0 | 78.0 / 78.0 |
| pair_loot | 9.5 / 9.5 | 10.1 / 9.9 | 3.3 / 3.6 | 3.6 / 3.9 | 321.4 / 370.6 | 295.4 / 311.3 |
| card | 11.8 / 14.4 | 14.4 / 13.2 | 6.1 / 7.1 | 6.7 / 7.0 | 653.3 / 728.8 | 597.1 / 608.1 |
| maps | 13.3 / 15.4 | 13.9 / 13.7 | 5.9 / 6.7 | 6.6 / 5.5 | 708.6 / 734.3 | 617.2 / 611.5 |
| craft | 10.6 / 11.2 | 11.6 / 10.1 | 4.0 / 5.1 | 5.0 / 4.3 | 397.2 / 456.2 | 360.7 / 349.6 |
| health | 10.9 / 13.8 | 13.7 / 12.6 | 6.9 / 7.5 | 7.0 / 7.0 | 613.7 / 657.2 | 555.2 / 565.4 |
| skills | 13.1 / 15.2 | 13.9 / 14.4 | 6.8 / 8.2 | 7.3 / 7.6 | 721.3 / 736.8 | 617.8 / 584.8 |
| equip | 17.7 / 18.4 | 18.1 / 17.9 | 10.9 / 11.2 | 10.5 / 11.0 | 920.1 / 920.1 | 836.5 / 840.0 |

| Tab | before (1 / 2) | after (1 / 2) |
|---|---|---|
| char loot | 9.41 / 9.77 | 9.36 / 9.51 |
| char equip | 17.97 / 18.43 | 17.45 / 18.03 |
| char health | 13.21 / 14.07 | 12.61 / 12.87 |
| char thermal | 16.17 / 17.07 | 16.86 / 16.81 |
| char identity | 12.89 / 14.05 | 11.92 / 13.08 |
| char journal | 11.34 / 11.69 | 10.19 / 10.09 |
| char skills | 14.26 / 15.12 | 13.69 / 13.04 |
| world craft | 10.17 / 10.52 | 10.16 / 9.61 |
| world build | 14.54 / 15.86 | 15.18 / 15.52 |
| world maps | 12.79 / 13.11 | 11.88 / 11.86 |
| world forage | 11.92 / 12.52 | 11.73 / 11.02 |
| world animals | 9.74 / 10.35 | 9.55 / 9.27 |
| world loot | 9.20 / 9.46 | 9.01 / 8.90 |

#### 1280x800, mode Off: just before (467e58a27) to now (5dd878879)

| Scene | frame ms avg (p95) | ZeD UI ms a frame | draw calls a frame |
|---|---|---|---|
| hud | 8.3 (13) to 8.3 (12) | 1.1 to 1.1 | 58.0 to 58.5 |
| pair_loot | 8.5 (17) to 8.4 (16) | 3.1 to 2.9 | 270.3 to 209.9 |
| card | 10.4 (17) to 9.2 (17) | 5.6 to 4.2 | 566.7 to 347.5 |
| maps | 9.7 (17) to 10.1 (19) | 4.5 to 4.3 | 422.5 to 371.8 |
| craft | 8.6 (17) to 8.7 (18) | 3.8 to 3.5 | 304.8 to 248.0 |
| health | 9.4 (17) to 9.8 (19) | 4.5 to 4.7 | 400.0 to 349.7 |
| skills | 9.7 (17) to 10.7 (19) | 4.9 to 4.8 | 420.3 to 380.9 |
| equip | 16.8 (21) to 13.5 (20) | 10.2 to 7.8 | 862.8 to 672.0 |

suite_perf ms a tick: char loot 8.50 to 8.33, char equip 15.46 to 13.49, char health 11.72 to 9.13, char thermal 13.33 to 12.70, char identity 11.01 to 10.00, char journal 9.22 to 8.57, char skills 11.88 to 10.23, world craft 9.03 to 8.52, world build 12.75 to 10.89, world maps 10.38 to 9.28, world forage 8.70 to 8.54, world animals 8.52 to 8.54, world loot 8.56 to 8.48

#### 4K, mode On: morning (9e97dabee) to now (5dd878879)

| Scene | frame ms avg (p95) | ZeD UI ms a frame | draw calls a frame |
|---|---|---|---|
| hud | 8.3 (12) to 8.3 (12) | 0.6 to 0.7 | 30.5 to 37.1 |
| pair_loot | 8.4 (18) to 8.4 (19) | 1.6 to 1.6 | 147.4 to 119.2 |
| card | 8.7 (20) to 9.0 (22) | 2.0 to 2.2 | 178.0 to 187.2 |
| maps | 8.7 (20) to 8.8 (21) | 2.0 to 2.2 | 203.4 to 186.7 |
| craft | 8.5 (19) to 8.6 (20) | 1.8 to 1.9 | 158.9 to 138.9 |
| health | 8.5 (19) to 9.2 (23) | 2.2 to 2.4 | 180.6 to 161.1 |
| skills | 9.1 (23) to 8.7 (22) | 2.3 to 2.6 | 192.5 to 189.3 |
| equip | 9.1 (23) to 10.3 (25) | 2.8 to 3.3 | 278.0 to 283.6 |

suite_perf ms a tick: char loot 8.33 to 8.33, char equip 9.67 to 10.39, char health 8.52 to 8.69, char thermal 8.71 to 9.34, char identity 8.76 to 9.08, char journal 8.37 to 8.40, char skills 8.52 to 8.53, world craft 8.39 to 8.45, world build 8.52 to 8.66, world maps 8.43 to 8.85, world forage 8.61 to 8.67, world animals 8.31 to 8.41, world loot 8.32 to 8.34

#### 1280x800, mode On: morning (9e97dabee) to now (5dd878879)

| Scene | frame ms avg (p95) | ZeD UI ms a frame | draw calls a frame |
|---|---|---|---|
| hud | 8.3 (12) to 8.3 (12) | 0.7 to 0.6 | 26.4 to 27.0 |
| pair_loot | 8.4 (19) to 8.3 (17) | 2.1 to 1.5 | 130.4 to 102.5 |
| card | 9.0 (20) to 8.6 (19) | 2.0 to 2.1 | 157.9 to 149.1 |
| maps | 8.5 (19) to 8.5 (19) | 2.0 to 1.9 | 177.7 to 151.8 |
| craft | 8.4 (16) to 8.4 (18) | 1.8 to 1.7 | 143.9 to 117.6 |
| health | 8.5 (20) to 8.4 (19) | 2.0 to 2.0 | 160.2 to 134.2 |
| skills | 8.4 (19) to 8.5 (20) | 2.1 to 2.1 | 180.6 to 148.3 |
| equip | 9.0 (23) to 8.9 (22) | 3.1 to 2.8 | 254.5 to 202.2 |

suite_perf ms a tick: char loot 8.33 to 8.48, char equip 9.64 to 8.59, char health 8.52 to 8.33, char thermal 8.68 to 8.43, char identity 8.39 to 8.37, char journal 8.39 to 8.35, char skills 8.41 to 8.33, world craft 8.40 to 8.43, world build 8.81 to 8.38, world maps 8.46 to 8.34, world forage 8.38 to 8.33, world animals 8.33 to 8.38, world loot 8.32 to 8.33
