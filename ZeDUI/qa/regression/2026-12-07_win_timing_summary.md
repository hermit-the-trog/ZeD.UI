# Window timings, ZeD against the game's own windows (Dec 7)

Real mouse and keyboard, driven by `tools/qa/wt_drive.ps1`, measured in game by `tools/qa/wt_kit.lua`.
The ZeD part runs first, then the same actions on the game's own windows (safe mode).
Sizes: 4K fullscreen and 1280x800 windowed. Worlds: plain, and the worst hellscape step (40 cars, 250 zombies,
250 dead, 1,500 strewn items). Times are from the press (or the release, for close) to the first frame that shows it.
Build ffc357439. Raw lines: `2026-12-07_win_timing_4k.txt` and `2026-12-07_win_timing_deck.txt`.

## Plain world (4K / 1280x800)

| Action | ZeD | The game |
|---|---|---|
| Pin, unpin | same frame | same frame |
| Rolls itself up when the pointer leaves | 1.96 s / 2.00 s (its 2 s setting) | 10.8 s / 4.1 s (counts only while the pointer moves) |
| Comes back when the pointer rests on the bar | 0.13 s / 0.12 s (its 0.12 s rest) | at once |
| Click on a rolled bar (5 tries) | 0.08 to 0.09 s / 0.06 to 0.08 s | (comes back on the hover) |
| Pointer sweeps across a rolled bar | stays rolled (pass) | |
| Dragging a rolled bar | stays rolled until the release, back 0.11 to 0.13 s after (pass) | |
| Close box, after the release | 0.05 s / 0.10 s | same frame |
| Open by the inventory key | 0.11 s / 0.11 s | 0.11 s / 0.10 s |
| Drag, grow, height (tab open and shut) | keeps up with the pointer; grow trails 3 to 4 px at 4K | keeps up |
| Tab click open, switch, close | same frame; drawer slide 0.23 s | same frame |
| Skills key | 0.13 s / 0.11 s | 0.12 s / 0.10 s |
| Right-click menu on a tile | 0.15 s / 0.16 s, one 75 to 97 ms frame as it opens | 0.10 s / 0.10 s |
| Click on Walk to (the pick-a-spot pointer) | same frame | same frame |
| Click on the tile to the first step | 0.30 s / 0.32 s | 0.19 s / 0.18 s |
| Walk speed, run speed | 2.0 and 3.3 to 3.4 tiles a second | 1.9 and 3.2 to 3.3 |

## Worst world

Same shape: every window action keeps up with the pointer; the right-click menu 0.13 s / 0.09 s against
0.06 s / 0.09 s; the first step 0.55 s / 0.92 s against 0.36 s / 0.43 s.
Frame times here are not a fair ZeD against game comparison: in the ZeD part the horde stood on the character,
in the game part the character had walked off and the horde was off screen (see the two walk-menu pictures).
The hellscape share test (`hell_s1..3`, same spot, safe mode) is the measure for frame cost.

## Gaps for Build

1. The close box acts 0.05 to 0.10 s after the release (the game: the same frame). The spread fits the 0.1 s update tick.
2. The right-click menu opens about 0.05 s later than the game's, with one long frame (75 to 97 ms) as it opens.
3. After the tile click with the walk-to pointer, the first step comes about 0.1 s later than with ZeD off
   (plain world, both sizes; the game queues the walk at 0.55 s, ZeD at 0.59 s).

## Test notes

- B42 "Walk to" puts up a pick-a-spot pointer; a second click on a tile walks. The test times both clicks.
  The pointer stays up after the walk in both ZeD and the game, so the test clears it.
- Walks and runs here are real clicks and keys, not test moves.
