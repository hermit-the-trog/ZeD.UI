# You Are Here support (punch 301), checked in game - Dec 7 2026, QA

You Are Here: The 1993 Atlas 0.3.5 (mod id YouAreHere1993, Workshop 3833987918), run from the steamcmd download on a
throwaway copy of the QA save, at 4K (3840x2160 fullscreen, ZeD 1.0.24 from the working copy, game 42.23 RC2). The real
mouse and keyboard came from wt_drive.ps1; the pad is ZeD's own pad calls (no pad is bound on this machine).

Script: `tools/qa/yah_check.lua` through `al_run.ps1 -WorkshopId 3833987918 -ModIds YouAreHere1993 -Tag yah -Out you_are_here
-Manifest tools/qa/yah_manifest.txt`, and again with `-NoMod`. Raw lines: `2026-12-07_you_are_here_4k.txt` (with the mod)
and `2026-12-07_you_are_here_nomod_4k.txt` (without). The run reports beside them list the pictures.

## Result

- With the mod: 71 pass; the one fail is expected (the mod caps its sketch at zoom 18, below). No Lua error from ZeD
  or the mod.
- Without the mod: all pass. The Maps tab is as before: Survey, Color and Paper, the full Survey key, Show survey on
  Paper's key.

## With the mod

1. The mod runs here (single player, Knox County, the whole map not known) and ZeD's pencil hook is on.
2. The Maps tab, in the drawer and unfolded:
   - the pencil style and no Survey / Color / Paper choice; the band at the foot holds only the key button (no empty
     space where the choice was);
   - the key panel shows one line of words, "You Are Here draws this map in pencil as you explore, while you carry
     paper and something to write with.", and no Show survey;
   - no street names at zoom 14, names at 16 (from 15).
3. The sketch fills in only while carrying paper and a pencil. The QA save already knows almost all of its map
   (8,820 of 9,156 sampled units), so for the run a stretch of ground 110 to 420 squares east of the character was
   made unexplored again, then he was test-moved there (a glide: no Lua call makes the walk run).
   - Without paper or pencil: the mod drew nothing on the way (its count 0 to 0), the ground he stands on stays blank.
   - Given a pencil and a sheet of paper: the mod drew where he stands within its half-second check, and more along a
     further 60 squares. The picture shows the blank square round him, then its middle drawn in.
4. A printed map read (Rosewood; its ground made unexplored first): it opens in ZeD's paper map window, and its area
   then shows on the Maps tab in pencil. The mod's printed overlays are left out, as Build planned.
5. World map off in the sandbox (set for the run, put back):
   - M with blank paper and a pencil starts the mod's drawing (its 200-tick action, "Working" over his head). The paper
     becomes the Hand-Drawn Map and it opens in ZeD's paper map window on the character at zoom 18, held by the mod
     with ZeD's close. Street names on at 18, off at 13.
   - M puts it away and the mod lets go; M opens it again. The same after Escape (the pause menu stays shut), after
     the close box (a real click) and after the pad's B. Each M opens it in about 0.8 s: that is the game's own Read
     Map action (30 ticks and the reading pose), the same as any paper map.
   - The paper's right-click menu (ZeD's) has Draw a Map; picked there, it draws the map and opens it.
   - The World window's Maps tab says Map unavailable while the world map is off, as it should.
6. Mouse and pad on all three maps (drawer, unfolded, hand-drawn): a real mouse drag pans each; the pad's cursor pushed
   at an edge pans each; the pad's trigger zooms the drawer and the unfolded map (16 to 16.5).
   - Expected, not a fault: on the hand-drawn map the pad's zoom-in trigger did not zoom (18.00 before and after).
     The mod caps its sketch at zoom 18 (YAH_Sketch.lua, setMaxZoom(18), read by Build and confirmed) and opens its
     map at 18, so zooming in has nowhere to go; the mod's own window does the same. yah_check.lua now zooms out at
     the cap instead (not yet run again).
7. Frames while panning the sketch (149 frames each, the map moved every frame):

| Map | Zoom 12 | Zoom 15 | Zoom 18 | Zoom 20 |
|---|---|---|---|---|
| Drawer, pencil | 13.7 ms, worst 24 | 16.4 ms, worst 25 | 14.2 ms, worst 32 | |
| Unfolded, pencil | 14.4 ms, worst 23 | 17.0 ms, worst 25 | 14.7 ms, worst 26 | 16.2 ms, worst 30 |
| Hand-drawn | 12.6 ms, worst 23 | 15.3 ms, worst 24 | 12.3 ms, worst 29 | 12.9 ms, worst 28 |
| Drawer, Survey (no mod) | 17.9 ms, worst 68 | 17.6 ms, worst 30 | 16.2 ms, worst 24 | |
| Unfolded, Survey (no mod) | 18.8 ms, worst 27 | 19.0 ms, worst 27 | 17.8 ms, worst 26 | 17.4 ms, worst 28 |

   No frame over 33 ms on the pencil maps; the pencil sketch pans a little faster than Survey. (The FPS readout's
   "slowest" in the pictures, up to 1.2 s, is the 4K screenshot itself, which stalls the game; it shows without the
   mod too.)

## Without the mod

The Maps tab shows Survey with the Survey / Color / Paper choice; the full key; Paper's key has Show survey, which takes
the map back to Survey; street names at 14 and 16 as Survey always had them; mouse and pad as above. No Lua error.

## Test notes

- The hand-drawn map's first opening (draw, then open) took 6.3 s from the key: the mod's 200-tick drawing, then Read Map.
- The QA scripts' own map scans were kept out of the frame timings above.
