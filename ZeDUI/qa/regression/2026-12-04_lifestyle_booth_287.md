# Lifestyle: Hobbies DJ booth plate, punch 287 (QA, Dec 4 2026)

On 42.23 (RC2 a394c913e1), main at 2728b1bd9, at 4K (fullscreen) and 1280x800 (windowed), with the mouse (QA's real
pointer for the hover and the real clicks) and the pad, on the throwaway save Saves/Sandbox/ZeD-Shots-LsZed (made and
deleted by `lifestyle_side_run.ps1 -Man lifestyle_dj_only.txt -Mouse`). QA's test `ZeDUI/tools/qa/lifestyle_dj.lua`
(lsd) was redone for the plate's 41 controls, found by id from `DJ.stops(deck)`. It plays the booth four times: the
mouse at Music 0 with no Disco Floor; Music 10 with a floor; the pad; safe mode for windows. Reports in this folder:
`2026-12-04_lifestyle_side_zed_287.md`, `..._287b.md`, `..._287c.md`, `..._287d.md` (4K) and
`..._1280x800_287.md`, `..._1280x800_287c.md` (1280x800).

## Verdicts

| run | lsd, the booth | the misses |
|---|---|---|
| 4K (_287) | 147/151 | the effects pads (3); the test's own A2 (1) |
| 1280x800 (_287) | 145/148 | the effects pads (3) |
| 4K (_287b) | 149/152 | the effects pads (3) |
| 4K (_287c, the pictures retimed) | 149/152 | the effects pads (3) |
| 1280x800 (_287c, the pictures retimed) | 145/148 | the effects pads (3) |
| 4K (_287d, the pictures' steps split) | 149/152 | the effects pads (3) |

No new errors in any run. The three misses in every run are one finding (1, below). The pictures for the review are
from _287d (4K) and _287c (1280x800).

### The test's misses, fixed in the test
- A2 (4K, the first run): "none of the mod's art" counted 0 of the booth's pictures. The game names a picture by its
  whole path with backslashes, and the test looked for "djbooth/". It now turns the slashes and keeps the last folder
  and the file, which also keeps the user folder out of the report. From the next run on: 18 of the booth's pictures
  over two frames (the plate twice), none of the mod's.
- The pictures lsdz_03 (ELECTRO B) and lsdz_04 (REC lit) in the first three runs showed the booth from before their
  step's clicks (LOFI:A, then ELECTRO:B): the game saves the frame it drew before the call. The runner now takes each
  picture three frames after its step (_287c). Five steps went on after their picture (the zoom back, the pad's walk,
  B closing the booth, safe mode off, the playing stopped), so those now come in a step of their own (_287d at 4K;
  the 1280x800 _287c run already had it).
- A1 at 1280x800 passed as "clear of the character (at the screen's foot)". At the foot the booth is not clear of
  the character: it fits neither under the feet nor over the head. The check now says that instead (the _287c runs).

## Build's list

1. No mod art; the booth clear of the character and wholly on screen; the close box closes it.
   - No mod art at either size (A2 counts every picture drawn over two frames).
   - 4K: under the feet with the 16u gap (28 px), whole (A1); zoomed out it follows the feet (D2); with the pad's
     strip too (P0).
   - 1280x800: whole, but at the screen's foot, up to the character's boots (finding 2).
   - The close box closes it, with the mouse and with B. The music plays on, as with the mod's own Close.
2. Both records turn while it plays, the arms down; a click on either scratches (the mod's sound) and rocks that
   record. Pass.
3. Each drum pad and effects pad plays the mod's sound and sinks for a moment. A right click or X on a drum pad
   records: REC lit, the LCD reads REC, MEMORY 1. On an effects pad it does nothing (finding 1).
4. Sampler keys 1 to 4 switch the loop modes (the lamp, the Music levels as the mod's); BANK A to D play that mode's
   loops, the LCD reading DREAM:D, LOFI:A, ELECTRO:B; Drumbeats has no D (the error sound, the LCD keeps DRUMS:C);
   STOP and CUSTOM work; MEMORY lamps light while recording and go out after STOP. Pass.
5. TEMPO up and down (the digit follows the mod's speed); TRACK back and forward on each CD half (the song changes,
   the half counts 1 to 9 and wraps); a miss lights MISS and lifts the arms, and the records stand still. Pass, with
   note 1.
6. The light rockers: with no Disco Floor every lamp red and the error sound; with a floor the rocker lights and the
   floor's scheme changes (ELEC 1 then DISCO: spiralDisco; hexagonalElec1 to lineDisco; triangleElec1 to
   glitchPixelsDisco, the mod picks among its schemes). Pass.
7. Safe mode for windows gives back the mod's deck (860x320, all its pictures and buttons); off again, ZeD's booth.
   Pass.
- The pad: it lands on Kick, walks the plate's stops, the mark stays on the plate, the strip's prompts follow the
  stop (A Press, X Record Loop on a pad, B Close), A presses, B closes. Pass.

## Findings for Build

1. The effects pads don't record. A right click or X on REWIND to SIRENS does nothing: no sound, no REC (C3, R2 and
   P4, every run). The strip still offers X Record Loop there. `DJ.act` (LifestyleHobbies_DJ.lua:246) takes
   `(el and el.onRightMouseUp) or deck.onMouseUpRecorder`. The effects pads are the mod's ISImages with no handler of
   their own, so `el.onRightMouseUp` is the game's empty `ISUIElement:onRightMouseUp` (ISUIElement.lua:1555) and the
   recorder is never reached. lifestyle_dj_sim passes because its ISImage stand-in inherits nothing. The mod's
   recorder starts a loop whatever pad calls it. In the mod's own deck the effects pads never recorded, so leaving
   X Record Loop off them is the other way.
2. 1280x800: the booth fits neither under the feet nor over the head, so it sits at the screen's foot and its top
   comes up to the character's boots: about 12 px under them with the mouse, touching them with the pad's strip. It
   covers the HUD's bottom row (the hands, the belt, the time), and one icon from that row, the white page with a
   count badge at the row's right end, draws over the booth's ELEC 2 rocker.

## Notes
1. TRACK during the mod's rest (its keyPause): ZeD's CD half counts on (it reads 3) but the song stays (K2, every
   run).
2. Design's mockup lights the lamps over keys 1 and 3; the game lights only the mode that plays, since the mod keeps
   one loop mode at a time. Otherwise the plate in game matches the mockup.
3. A miss gives the character A Bit Embarrassed, and ZeD's note for the new moodle rises from the HUD's bottom row over
   the booth for its few seconds (over the sampler at 4K, the mixer at 1280x800).

## Pictures
QA's review page for Build and Hermit: the booth beside Design's mockup
(ZeDUI/mockups/zed_dj_booth_v2/booth_playing.png) at 4K and at 1280x800, then the 4K run's 14 pictures (lsdz_01 to
lsdz_14), then five at 1280x800 and two zooms on the character's boots. Four of the 4K pictures are also in
Zomboid/Screenshots/v1_0_x_report/ as dj_booth_287_*.png.

## Recheck: Build's fix for the two findings (main at 519ffcb1e, Dec 4 evening)

Build went the mod's way on the effects pads (no X Record Loop on them; a right click or X there does nothing) and
made the booth always on top while it sits at the screen's foot (an ordinary window anywhere else and in safe mode).
QA's test, updated for it:
- C3, R2 and P4 now expect an effects pad to be silent with no REC; the second loop now comes from a drum pad
  (SAFARI), after a right click on REWIND that records nothing; on an effects pad the strip's prompts are A Press,
  B Close (no X). A new picture of the pad on an effects pad (pad_fx).
- At every place the booth takes (A1, D2, P0, Z2) the test checks its on-top state against where it sits, and at the
  foot it reads the game's window list for anything drawn over the booth. (The game moves every always-on-top
  element after the others each frame, in the order they stand, so the list order is the drawing order: read from
  the game's UIManager.update.)
- W1: the Character window is closed and opened again with the booth up, moved down over the booth's left half for
  a picture, then put back at its own place.
- Z1: in safe mode the mod's deck is not always on top.

| run | lsd, the booth | the misses |
|---|---|---|
| 1280x800 (_287e) | 166/166 | none (W1 then moved a Character window open since the start, not one opened over the booth) |
| 4K (_287e) | 165/166 | W1, the test's own: the Character window open since the start is older than the booth in the game's list, so the booth drew over it; the test now opens it with the booth up |
| 1280x800 (_287f) | 167/167 | none |
| 4K (_287f) | 167/167 | none |

No new errors in any run. Reports in this folder: `2026-12-04_lifestyle_side_zed_287e.md`, `..._287f.md` (4K),
`..._1280x800_287e.md`, `..._1280x800_287f.md`.

### Build's checks
1. 1280x800, the white page icon no longer draws over the ELEC 2 rocker: pass. The booth is always on top at the
   foot (A1, D2 zoomed out and back, P0 with the strip, Z2 after safe mode) and last in the game's list, with nothing
   after it over its area. The ELEC 2 corner before and after is the review's first picture.
2. An effects pad's right click and X are silent with no REC: pass (C3 below Music 5; R2, REWIND at Music 10, MEMORY 1
   alone after it; P4, X on WOOSH, and the strip there reads A Press, B Close).
3. A drum pad's right click and X still record: pass (R1 KICK; R2 SAFARI records the second loop, MEMORY 2; Q3, QA's
   real right click on OPEN HAT; P4, X on E KICK).
4. 4K, the Character window opened over the booth still covers it: pass (_287f). At 4K the booth is an ordinary
   window under the feet at every check. In safe mode the mod's deck is an ordinary window (Z1), and with safe mode
   off the booth is on top at the foot again (Z2, 1280x800).

### Notes
1. At 1280x800, while the booth sits at the foot, an ordinary window over its area stays under it, even one just
   opened or clicked: W1's Character window, opened with the booth up and moved down, vanished under it. ZeD's
   windows open at the top, clear of it. A layer that keeps itself on top and comes later still draws over it:
   ZeD's moodle note did (the miss in the first 1280x800 run), and by the game's code a question box would (not
   tried in game).
2. Once in the four runs (1280x800 _287e), the picture three frames after the first REC showed the sampler without
   its REC pictures (the LCD at LOOP:-, no lamp on REC, no MEMORY 1), while R1 had just found the deck recording. The
   other three runs drew them. Most likely the state pictures loading the first time they are drawn: only the plate
   waits for its picture to be ready (`texReady` in `DJ.drawPlate`). A blink of a frame or two at most; asking for the
   state pictures as the booth opens would avoid it.

Build's answer (Dec 4): note 1 stays as it is. At the screen's foot the booth covers the HUD's row, so staying over
ordinary windows there is the trade, and ZeD's windows open clear of it. Note 2 is done at 907c4507e: the first time
the booth opens it waits for all its state pictures, not only the plate. Not run in game yet; QA checks it in the
next Lifestyle pass.

### Pictures
QA's second review page: the ELEC 2 corner before and after at 1280x800, nine pictures at 1280x800 (the second run;
the miss from the first), four at 4K. Three are also in Zomboid/Screenshots/v1_0_x_report/ as
dj_booth_287_1280_*.png.
