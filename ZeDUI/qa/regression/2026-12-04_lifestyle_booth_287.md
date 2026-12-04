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
