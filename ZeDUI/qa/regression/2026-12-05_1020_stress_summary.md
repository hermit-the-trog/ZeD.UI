# [STABLE] and Unstable 1.0.20: QA's stress run (Dec 5 2026)

Hermit, Dec 5 (through Build): "with that fix, can you do stress tests and get a release ready for stable?" Then the same
build goes to Unstable as 1.0.20 too. One pass on Build's frozen code, main c8530899c (mod.info 1.0.20; nothing under
42/ changed during the run; the chain checked before every run). Steam build 27118762 (42.23). Chain:
ZeDUI/tools/qa/night_stable_20261205.ps1, log ZeDUI/qa/night_stable_20261205.log, 16:07 to 17:37.

## Verdict: no blockers

| Run | Result |
|---|---|
| Punch 289 by hand, real pointer drags, 4K and 1280x800 | pass (2026-12-05_289_drag_check.md) |
| Release test 4K | 16/16 |
| Release test the Deck (1280x800 window) | 15/16 first, then rt_hud alone again: 3/3 (see below) |
| Release test 4K Large text | 16/16 |
| Release test 4K High contrast + Large | 16/16 |
| Release test 4K Light + Lite | 16/16 |
| Lifestyle: Hobbies with ZeD, 4K, QA's real pointer: art card 47, playlists 94, DJ booth 167 (mouse and pad), workbench 69, HUD fade 80 | 7/7 |
| The same at 1280x800 | 7/7 |
| Main menu scripts at 4K: mu_desk 188, mu_new 116, mu_ljh 102, mu_opt 196, mu_mods 124, mu_order 84, the corkboard picture | all pass, 0 fail |
| The same at 1280x800 | all pass, 0 fail |

## The one failure, and why it is not a blocker

The Deck's rt_hud failed one of its 243 checks once: "balloon: dismissed, it stays down while its control still asks"
(10 game ticks after the dismiss, either a balloon was up or the probe had been asked to draw). The same check passed
in the four other setups of this run, in every Deck run since Dec 2 (1.0.17, 42.22, 1.0.18, 1.0.19), and in rt_hud run
again by itself at 1280x800 on the same frozen code right after the chain (VERDICT PASS 243,
2026-12-05_1020_rt_hud_deck_again.md). The only mod code changed since 1.0.19 is punch 289 (the lists' press and drag
in ZeD_CharacterWindow.lua and ZeD_WorldWindow.lua) and mod.info; nothing touches the balloon. Read as a timing flake of
the check in a window (the real pointer is not held off the game there), for QA to harden after the upload.

## After the upload (not blockers)

1. From the 289 look: the right press that cancels a drag also does its own right click where the pointer is (punch
   list 290/291, Build's notes from QA's check).
2. From the 289 look: at 1280x800 the "Right Click" key label in the hint above the belt is too small to read.
3. QA: harden rt_hud's dismissed balloon check against a stray balloon in a windowed run.

Put back after the chain: latestSave.ini (the director's), ModOptions.ini, fontSize=3, keysB42.ini, mod_storage. The
lock was set free and the game handed to Dishes.
