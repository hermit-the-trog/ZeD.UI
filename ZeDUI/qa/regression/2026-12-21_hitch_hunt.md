# The hitch hunt (Dec 21 2026, Build)

Hermit: steady frames over high ones. This counts the slow frames (33 ms and over, 50, 100) scene by scene and names
what ran in each. bridges-12 at 218346dbd (1.2.1), 4K fullscreen, frame cap off, Build 42.23, this PC.

Tools (ZeDUI/tools/qa/collections): `look_hitch.lua` (the scenes, two passes: PLAIN counts, NAMED times ZeD's
functions and every window), `whole_run.py --look look_hitch [--game] [--mem 8] [--gclog] [--arg tabs_named]`,
`hitch_gc.py <run folder>` (a slow frame against Java's own record). Results: ~/Zomboid/qa_whole/00_look_hitch,
00_look_hitch_game, 00_look_hitch_tabs_named, 06_look_hitch, 06_look_hitch_8g, 06_look_hitch_game.

## What the slow frames are

| | game alone | ZeD-GUI alone | collection 6, game | collection 6, ZeD-GUI 3 GB | 8 GB |
|---|---|---|---|---|---|
| standing, windows open | 229 fps, usual 4 ms | 148 fps, usual 5 ms | 111 fps, usual 10 ms | 77 fps, usual 14 ms | 77 fps |
| right-click a blow torch | under 33 ms | 37 ms | 599 ms (1,223 rows inside) | 1,927 ms | 1,808 ms |
| right-click a welding mask | under 33 ms | 38 ms | 562 ms | 1,846 ms | 1,714 ms |
| right-click a kitchen knife | 38 ms | 101 ms (238 rows inside) | 53 ms | 140 ms | 130 ms |
| the Maps tab, first open | | 456 to 572 ms | | 509 ms | 413 ms |
| the Craft tab, first open | | 43 to 46 ms | | 92 ms | 92 ms |
| the Build tab, first open | | 41 ms | | 45 ms | |
| every tab, opened again | | no slow frame | | no slow frame | no slow frame |
| memory taken a second, windows open | 10 MB | 24 MB (36 to 43 on some tabs) | 22 MB | 31 MB | 29 MB |

1. **Right-click menus with many rows inside (ours, the biggest).** The game measures every row of a menu again each
   time it adds one (ISContextMenu:addOption calls calcWidth, a loop over all rows). ZeD-GUI replaces
   getTextManager() with its own (Scale.lua), so each of those measures is a Lua call: 1,200 rows are hundreds of thousands
   of them. NAMED: TM.MeasureStringX 1,495 ms of the 2,383 ms. Then ZeD's own list is built from every row, also the
   rows inside (Registry.buildActionsFromVanilla 165 ms, Registry.categorize 50 ms of it). The stable line has the
   same code.
2. **The Maps tab's first open (ours).** MapsSurvey.lakes makes its picture layers on the first draw: 221 ms; the map
   itself takes the rest.
3. **Other first opens (ours, small).** Craft (rowsRun, logicScan), Build (prebakeInputs), Identity: one frame of 35
   to 90 ms each. A card's first draw for some things: 55 to 65 ms.
4. **A stall of 160 to 180 ms about every 77 seconds (not ours).** In every run, the game alone too, with the windows
   shut too. It comes after the interface is drawn and Java's record shows no stop there. The game or this PC.
5. **Memory.** No stop for memory during any scene, at 3 GB or 8 GB, and 8 GB changed none of the slow frames. ZeD's
   windows take two to four times the memory a second the game's do; the game clears it in the background.

Everything else was steady: no slow frame standing, opening and shutting the windows, opening a tab again, things
coming and going, or walking, beyond the stall in 4 and a 35 to 57 ms frame when the map loads new ground (the game's).
