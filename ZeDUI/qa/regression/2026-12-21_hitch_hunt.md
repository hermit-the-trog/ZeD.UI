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

**Ended, Dec 22.** Hermit turned the port off in Windows ("Ethernet", Realtek PCIe 2.5GbE: Disabled; "Ethernet 2"
up). The same watch as item 4 again (`look_beat.lua --arg poke`, `beat_poke.ps1 -Set one`, the game's own windows,
621 s, 28 askings 20 s apart):

| | port asleep (Dec 21) | port off (Dec 22) |
|---|---|---|
| stops of 60 ms and over | 13 (145 to 182 ms) | 0 |
| askings that took about 490 ms | every fourth | none (29 to 52 ms each) |

Runs: ~/Zomboid/qa_whole/00_look_beat_game_poke (port off) and 00_look_beat_game_poke_portasleep (before). A lone
frame of 150 ms or over on this PC is no longer expected: one seen from here on is something new.

Also seen, with no stall from it: a Bluetooth keyboard dropping off (Windows' notice at 18:10:36 in the last watch).

Tools: `look_beat.lua` (stands still and writes each frame of 60 ms and over), `beat_poke.ps1` (askings at set
moments: -Set ways, adapters or one), `wmi_starts.ps1`, `dev_watch.ps1`, `hitch_beat.py <run folder>` (the stalls beside
all of them), `whole_run.py --jfr --perf`.

## The steady frame (Hermit: "find more optimizations"), Dec 21 to 22

An ordinary frame, standing still, nothing happening: what the interface costs on each of its 60 draws a second.
bridges-12 ef5b8e8ba to cf0dc51c0. 4K, the ZeD-QA save, -nosteam, 42.23.

**Debug mode made every earlier time too high.** QA's runner starts the game with -debug, and so did every run in
this note above. In debug mode the game keeps a record of each Lua call's locals, which slows all Lua, ZeD's most of
all (the game's own windows are Lua too, but do less of it a frame). `whole_run.py --nodebug` runs the game as
players do. Without it ZeD-GUI alone already ran more frames a second than the game's own interface (273 against 200
with the windows shut, 222 against 205 with both open). Times taken with -debug are good for before and after, not
for what a player gets.

**A mistake of Dec 17 had switched every draw tape off in the game.** `DT.sheet` kept no tapes for a panel "someone
watches", tested as `rawget(owner, "drawText") ~= nil`. The game's `rawget` is not Lua's: when the table has no such
key it goes on to the table's metatable, and every panel's class is its metatable, so the test was true for every
panel (`KahluaTableImpl.rawget`, read from 42.23's bytecode; `docs/reference/kahlua2-internals.md` section 7). The sims
run plain Lua and saw nothing. So 1.2.0 to 1.2.2 on Unstable drew every list row, title bar, help line, belt box and
the Health tab anew 60 times a second. Fixed (`watched()` compares the panel's function with its class's);
drawtape_sim.lua now swaps `rawget` for the game's. The same cause in two more places (70b792de3): the item card
asked the game's tooltip for rows about once a second with no mod on (`ItemTipRows.renderWrapped`), and Lifestyle's
DJ pads (`LifestyleHobbies_DJ.lua`, also on the stable line, 50c7753e7). The stable line has no draw tapes.

**What was built.**

- A whole list at rest plays back in one go (`DT.wholeStart`, `wholeStop`; `InventoryRenderer` `listTaped`,
  `listKept`): its columns, heading, stripes, rows, click zones, clips and surface claims, written down once and
  played for a quarter second. Never while a button is held, the pointer is in the list, the controller is on it,
  the Filter is open, a row cooks or moves, or the band asks a question. A list is written down from rows drawn anew
  (7805b62e7).
- Other mods' row marks no longer switch that off: `RowMarks.gen` counts up only when a mark changes (112d6817b).
- A belt part a fade mod has faded right out is not drawn; the others keep their tapes at full strength.
- The 14 tabs of the two strips and the belt's bag button and speed keys keep tapes of their own (d5bd0663e).
- A window's close box, window box and pins are not watched while the pointer is off its title bar (11a14807f).
- A belt box, a belt button or a tab icon whose draw someone has put a function of their own over stays off tape and
  is called on every frame as before (cf0dc51c0; `B._box0`, `B._button0`, `TP._icon0`, `TP._panel0`). look_hitch's
  NAMED timers are such functions and tell the two files so (`ownDraws`).
- `ContextMenuRegistry`: group words lowered once, a pattern tried only when the name holds its longest plain piece.
  Without debug mode this makes no difference a run can show (createMenu 4 to 16 ms before and after), so it is not
  carried to the stable line.

**Measured** (`look_hitch.lua --arg steady --nodebug`, PLAIN pass, 15 s with both windows open; a draw's ms is the
mean of the frames that held one). Frames a second move a few in a hundred between two runs of the same code; the
draw's ms is the steadier number.

| | windows shut | windows open | an interface draw, windows open | worst frame |
|---|---|---|---|---|
| the game's own windows, alone | 200 fps | 205 fps | about 3.0 ms | |
| ZeD-GUI alone, 1.2.2 as sent (tapes off) | 273 fps | 222 fps | 4.1 ms | 13 ms |
| ZeD-GUI alone, ef5b8e8ba | 279 fps | 246 fps | 3.0 ms | 12 ms |
| ZeD-GUI alone, 11a14807f | 286 fps | 268 fps | 2.8 ms | 11 ms |
| the game's own windows, collection 6 (130 mods) | 140 fps | 134 fps | about 3.3 ms | 25 ms |
| ZeD-GUI, collection 6, 1.2.2 as sent | 170 fps | 128 fps | 4.75 ms | 18 ms |
| ZeD-GUI, collection 6, ef5b8e8ba | 182 fps | 153 fps | 3.75 ms | 14 ms |
| ZeD-GUI, collection 6, 112d6817b | 184 fps | 157 fps | 3.0 ms | 15 ms |
| ZeD-GUI, collection 6, 11a14807f | 181 fps | 157 fps | 2.9 ms | 17 ms |

No frame of 33 ms or over in any of these. Folders in ~/Zomboid/qa_whole: 00_ and 06_look_hitch_steady_nodebug
(11a14807f), with `_before` (1.2.2), `_mid` (ef5b8e8ba) and 06's `_mid2` (112d6817b).

**Where a draw goes** (Java's recorder without debug, `jfr_ui.py`): 85% in the Lua interpreter (table reads 26%, its
loop 21%, closing upvalues 10%), 12% in the Java calls that draw. Each panel's own share at 112d6817b, ZeD alone
(`look_hitch.lua --arg panels`): all 17 panels 2.54 ms a draw; the Character window's list side 0.58, the belt 0.50,
the World window's list side 0.29, the two tab strips 0.18 and 0.16, the windows' frames 0.13 and 0.12.

**Checks.**

- `look_tape.lua --nodebug` at 7805b62e7: every scene drawn for real and from tape, call for call, with click
  zones, toggles, the band, row places and claims: 0 frames unlike in all 17 scenes (lists, grids, scrolled, picked,
  stacks open, whole lists with the pointer parked, another tab lit on each window and back). Both lists with 47
  rows: 3.2 ms a drawn frame with tapes off, 1.8 with the rows' tapes alone, 1.3 with whole lists.
- The same with a row-marking mod on (`--mods SkillRecoveryJournal`, 112d6817b): 0 frames unlike, whole lists
  played in every scene.
- `look_belt.lua --nodebug`: 0 frames unlike; the belt 0.70 ms a frame with tapes off, 0.46 to 0.48 on.
- `look_rest.lua --nodebug`: 0 frames unlike; the Health tab 0.75 to 0.22 ms, title bars 0.23 to 0.13, help lines
  0.15 to 0.10.
- `look_hitch.lua --arg tapes --nodebug`, collection 6: a whole list played 113 of 120 times a second, title bars
  and help lines the same.
- `look_hitch.lua --arg tapes --nodebug`, ZeD alone, cf0dc51c0: each tab played 57 of 60 times a second, the belt's
  boxes and buttons 728 plays a second.
- All sims at 11a14807f: 390, the same 4 not clean as before (lifestyle_dj, lifestyle_looks, summercar_contract,
  woundsov: those mods' files). The three guards pass. After it the belt's and the tabs' sims were run again.
- The release test on this line (`whole_run.py 0 --rt`, 4K): 15 of 16 at cf0dc51c0. The one failure is the known
  script row (rt_sys, "ZeD setup ... wrong: nearbyLootKey"), as on 1.2.2. At 11a14807f it was 14 of 16: rt_lite
  counts the belt's speed keys through its own `_drawButton` and found "8 keys drawn, 2 lit" with the keys on tape;
  cf0dc51c0's rule is the fix (165 drawn, 33 lit).

**Not built.** A moodle notice's thought bubble costs about 0.5 ms a draw for the four seconds it stands (off for a
new player). The Messages note in the corner 0.07 to 0.12 ms. A surface claim played from a whole list's tape is
worked out again each time (about 0.1 ms a draw). What a list still works out before its tape plays (columns, model,
heights): about 0.27 ms for both. A tape for the whole belt would save under 0.4 ms and has many moving parts.

Tools: `whole_run.py --nodebug` and `--ref <commit>`; `look_hitch.lua --arg steady | tapes | panels | bench | menus`;
`look_tape.lua`, `look_belt.lua`, `look_rest.lua` (real draw against taped draw); `jfr_ui.py`.
