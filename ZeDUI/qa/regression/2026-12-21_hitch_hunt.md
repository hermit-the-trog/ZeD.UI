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
4. **A stall of 160 to 180 ms about every 77 seconds (not ours, and found: see "The stall" below).** In every run,
   the game alone too, with the windows shut too. It comes after the interface is drawn and Java's record shows no
   stop there. This PC's unplugged network port going to sleep and waking.
5. **Memory.** No stop for memory during any scene, at 3 GB or 8 GB, and 8 GB changed none of the slow frames. ZeD's
   windows take two to four times the memory a second the game's do; the game clears it in the background.

Everything else was steady: no slow frame standing, opening and shutting the windows, opening a tab again, things
coming and going, or walking, beyond the stall in 4 and a 35 to 57 ms frame when the map loads new ground (the game's).

## The fixes (Hermit: "Fix them"), measured

bridges-12 defe55ef6 and 36afd5c7f; the stable line 4e357134f (menus) and f4c7177b3 (lakes). Same scenes, same PC,
PLAIN pass. Before folders: ~/Zomboid/qa_whole/06_look_hitch_before, 00_look_hitch_before, 06_look_hitch_menus_before,
00_look_hitch_tabs_named_before; after: the same names without "_before".

| | before | after | the game alone, same mods |
|---|---|---|---|
| collection 6, right-click a blow torch (1,231 rows inside) | 1,927 to 2,076 ms | 235 ms the first time, 130 to 170 ms after | 599 ms |
| collection 6, right-click a welding mask (1,186 rows) | 1,846 to 2,040 ms | 246 ms the first time, 163 ms after | 562 ms |
| collection 6, right-click a kitchen knife (262 rows) | 136 to 167 ms | 60 to 84 ms | 53 ms |
| ZeD-GUI alone, right-click a kitchen knife (238 rows) | 101 ms | 55 ms | 38 ms |
| the Maps tab, first open (alone / collection 6) | 433 to 572 / 509 ms | 223 to 252 / 221 ms | |
| the Craft tab, first open (alone / collection 6) | 43 to 51 / 92 ms | under 33 / 39 ms | |
| the Build tab, first open (alone / collection 6) | 41 to 49 / 45 ms | under 33 / under 33 ms | |
| slow frames in the whole run, collection 6 (33 ms+, 50+, 100+) | 31, 17, 11 | 25, 12, 4 | |
| slow frames in the whole run, alone | 14, 8, 4 | 8, 4, 1 | |

The stable line's own code in the game (`whole_run.py 6 --look look_hitch --arg menus --ref punch-nov30`, f4c7177b3,
folder 06_look_hitch_menus_punch-nov30): the welding mask 244 ms the first time and 159 after, the blow torch 130 to
170 ms, createMenu 58 to 72 ms, the list's build 38 ms. The same as the 1.2 line.

What each fix is:

- **Menus.** `Overrides/ContextMenu.lua` measures a menu's row once while the menu fills and hands the game's own
  calcWidth a view holding the widest row (the game measured every row again after each row added; with ZeD's text
  manager in the game's place each measure was a Lua call). createMenu for the blow torch: 1,571 to 1,654 ms before,
  59 to 68 ms after. `ContextMenuRegistry.lua` keeps what a row's name alone decides (group, icon, id): the list's
  build for 1,231 rows 148 ms before, 37 ms after once the names are known (groups 44 to 1, icons 48 to 2). The names
  kept: 36,000, not 4,000 (one big menu filled 4,000 and the next found them forgotten). Sim: ctx_calcwidth_sim.lua.
- **Maps.** The 59 lake pictures are read three a tick from the game's start (MapsSurvey.restyle 223 ms before, 9
  after). What is left of the first open (about 220 ms, once a session) is the game's own map drawn for the first
  time; none of ZeD's functions shows in it.
- **Craft and Build (1.2 only).** The Craft list's rows are made 2 ms a tick while the tab is shut, and the Build
  catalog is made ahead once (`CC.rowsAhead`, `CC.aheadAdd`; sim: first_list_ahead_sim.lua). Not carried to the stable
  line: it has no rowsRun to hang them on, and the frames were 40 to 90 ms.

Left as it is: the first right-click of a 1,200-row menu in a session (about 240 ms: the mods' own fill 60 to 70, the
list's build for names not yet seen). Making the rows inside a big submenu only when the player goes in would take
about 40 ms more off; a dozen readers of `def.children` would need to change with it.

## The stall (Hermit: "Yes, hunt it"): this PC's unplugged network port

**What it is.** The PC's built-in network port (Windows calls it "Ethernet", Realtek PCIe 2.5GbE) has no cable in
it, so Windows puts it to sleep. Whenever any program asks Windows for the network adapters' statistics, Windows wakes
the port; about 77 seconds later it puts it back to sleep. Each wake and each sleep stops the whole PC's screen
hand-over for 150 to 185 ms. With something asking all the time, that is a stall, 77 seconds, a stall, a few seconds, a
stall, 77 seconds, and so on: the "every 77 seconds" of the first hunt. Not the game, not ZeD-GUI, not Java.

**How it was found.**

1. Java's flight recorder (`whole_run.py --jfr`, read with the game's own jre64/bin/jfr.exe): in a stall the game's
   logic thread has no samples and the drawing thread sits in `glfwSwapBuffers` (the finished frame handed to the
   screen) for the whole of it. Nothing of Java's or Lua's runs.
2. `whole_run.py --perf` (typeperf, once a second): Windows' own "System" process, usually 6% of a core, is at 20 to
   54% in the second of every stall.
3. Windows' record of its hardware providers starting (`wmi_starts.ps1`): its network adapter provider started 140
   to 200 ms before several stalls. The asker caught in that record: the Delivery Optimization service, asking for
   the statistics of "Ethernet 2" every 2 seconds for stretches at a time.
4. Asking on purpose beside a watching game (`look_beat.lua --arg poke`, `beat_poke.ps1`): an asking for an
   adapter's statistics that takes about 490 ms instead of 30 brings a stall 75 to 90 ms after it starts, whichever
   adapter is named; a second stall comes 76.9 s after each; askings in between are quick and bring nothing; the next
   asking after the second stall is slow again. The last watch (00_look_beat_game_poke, 620 s): 13 stalls, all 13
   on that cycle. No service starts or stops with them and Windows sends no "hardware changed" notice
   (`dev_watch.ps1`).
5. Each network device's power state read while asking (no game needed): only the Realtek PCIe 2.5GbE changes. Asleep
   (D3) when left alone, awake (D0) right after an asking, asleep again about 80 seconds later.

**What would end it (Hermit's PC, his to choose; nothing was changed).** Turn that port off in Windows (Settings,
Network and internet, Advanced network settings, "Ethernet", Disable: not "Ethernet 2", the live one), or plug a
cable into it, or stop Windows turning it off to save power (Device Manager, the adapter, Power Management). Then
`whole_run.py 0 --game --look look_beat --perf` once more: no stall of 100 ms or over is the pass.

Also seen, with no stall from it: a Bluetooth keyboard dropping off (Windows' notice at 18:10:36 in the last watch).

Tools: `look_beat.lua` (stands still and writes each frame of 60 ms and over), `beat_poke.ps1` (askings at set
moments: -Set ways, adapters or one), `wmi_starts.ps1`, `dev_watch.ps1`, `hitch_beat.py <run folder>` (the stalls beside
all of them), `whole_run.py --jfr --perf`.
