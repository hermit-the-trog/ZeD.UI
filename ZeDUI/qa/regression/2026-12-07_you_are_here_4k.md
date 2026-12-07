# ZeD-UI regression - 2026-12-07 14:56 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 14:56:54 |
| Finished | 2026-12-07 15:00:07 (3 min 13 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\yah_manifest.txt (2 scripts) |
| Result | **1/2 pass**, 1 warn, 0 fail, 0 timeout |
| Go numbers | 42539 to 42542 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42541, 42542)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | yah_check.lua | yah | WARN | 87 | zqa_yah_2_drawer_pencil.png, zqa_yah_2_drawer_key.png, zqa_yah_2_unfolded_key.png, zqa_yah_3_no_kit.png, zqa_yah_3_with_kit.png, zqa_yah_4_printed_open.png, zqa_yah_4_printed_area_pencil.png, zqa_yah_5_drawing.png, zqa_yah_5_drawn_open.png, zqa_yah_5_drawn_reopened.png, zqa_yah_5_menu_draw.png, zqa_yah_5_menu_drawn.png | 2 ERR line(s) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 42539 at 14:58:10

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. yah_check.lua (`ZEDQA yah`) - WARN, 87 s

- go 42540 at 14:58:15
- 2 ERR line(s)
- screenshots: zqa_yah_2_drawer_pencil.png, zqa_yah_2_drawer_key.png, zqa_yah_2_unfolded_key.png, zqa_yah_3_no_kit.png, zqa_yah_3_with_kit.png, zqa_yah_4_printed_open.png, zqa_yah_4_printed_area_pencil.png, zqa_yah_5_drawing.png, zqa_yah_5_drawn_open.png, zqa_yah_5_drawn_reopened.png, zqa_yah_5_menu_draw.png, zqa_yah_5_menu_drawn.png

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #2 ok=true
ZEDQA yah NOTE the mod loaded, build 0.3.5
ZEDQA yah PASS 1 the mod draws the map here (single player, Knox County, the whole map not known) (AllowWorldMap true, MapAllKnown false)
ZEDQA yah PASS 1 ZeD's support loaded (ModSupport.YouAreHere)
ZEDQA yah PASS 1 ZeD's pencil hook on (MapsTab.pencilOn)
ZEDQA yah NOTE the mod's ledger: 0 units drawn in this save
ZEDQA yah NOTE known in this save: 8820 of 9156 sampled units
ZEDQA yah PASS 2 the World window's Maps tab
ZEDQA yah PASS 2 the drawer's map is there
ZEDQA yah PASS 2 drawer: the pencil style (pencil)
ZEDQA yah PASS 2 drawer: no Survey / Color / Paper choice (0 style zones)
ZEDQA yah PASS 2 drawer: no street names at zoom 14, names at 16 (from 15) (false / true)
ZEDQA yah PASS 2 drawer: the key panel shows
ZEDQA yah PASS 2 drawer: the key panel has no Show survey
ZEDQA yah PASS 2 the key's one line of words is translated (You Are Here draws this map in pencil as you explore, while you carry paper and something to write with.)
ZEDQA yah PASS 6 drawer: a real mouse drag pans the map (moved 469 squares, driver ok)
ZEDQA yah PASS 6 drawer: the pad's cursor pushed at the edge pans the map (focus nil, moved 2768 squares)
ZEDQA yah PASS 6 drawer: the pad's trigger zooms (16.00 to 16.50)
ZEDQA yah FRAMES drawer pencil zoom 12: 149 frames panning, average 13.7 ms (73 FPS), worst 24 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES drawer pencil zoom 15: 149 frames panning, average 16.4 ms (61 FPS), worst 25 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES drawer pencil zoom 18: 149 frames panning, average 14.2 ms (70 FPS), worst 32 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah PASS 2 the unfolded map is there
ZEDQA yah PASS 2 unfolded: the pencil style (pencil)
ZEDQA yah PASS 2 unfolded: no Survey / Color / Paper choice (0 style zones)
ZEDQA yah PASS 2 unfolded: street names from zoom 15 (14 / 16) (false / true)
ZEDQA yah PASS 2 unfolded: the key panel, no Show survey
ZEDQA yah PASS 6 unfolded: a real mouse drag pans the map (moved 146 squares, driver ok)
ZEDQA yah PASS 6 unfolded: the pad's cursor pushed at the edge pans the map (focus table 0x593411405{ x=0, y=65, w=2764, h=1470, id=map:canvas:cursor, isCanvasCursor=true, mapWin=ZeD_Window 0x1010651679, extraPrompts=table 0x1768407339, onFocus=closure 0x380747698, onActivate=closure 0x679697188, onContextMenu=closure 0x2120302508, onCancel=closure 0x693684178, promptB=Fold }, moved 458 squares)
ZEDQA yah PASS 6 unfolded: the pad's trigger zooms (16.00 to 16.50)
ZEDQA yah FRAMES unfolded pencil zoom 12: 149 frames panning, average 14.4 ms (69 FPS), worst 23 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded pencil zoom 15: 149 frames panning, average 17.0 ms (59 FPS), worst 25 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded pencil zoom 18: 149 frames panning, average 14.7 ms (68 FPS), worst 26 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded pencil zoom 20: 149 frames panning, average 16.2 ms (62 FPS), worst 30 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah NOTE took 0 pens, pencils, papers and drawn maps out of the inventory for the run
ZEDQA yah NOTE no unexplored ground within 320 squares in the QA save: the ground from 110 to 420 squares east made unexplored for the run
ZEDQA yah PASS 3 unexplored ground near the character (250 squares out)
ZEDQA yah PASS 3 no kit: no pen, pencil or paper on him
ZEDQA yah PASS 3 no kit: the ledger drew nothing on the way (0 to 0)
ZEDQA yah PASS 3 no kit: the ground he stands on stays blank on the map (false)
ZEDQA yah PASS 3 the kit given: a pencil and blank paper (tool true, paper true)
ZEDQA yah PASS 3 with the kit: the ledger drew where he stands (within the mod's 30-tick check) (0 to 10)
ZEDQA yah PASS 3 with the kit: the ground he stands on is on the map
ZEDQA yah PASS 3 with the kit, walking on: more drawn along the way (10 to 19)
ZEDQA yah PASS 3 no Lua error while drawing (0)
ZEDQA yah PASS 4 a printed map (Rosewood) in the inventory
ZEDQA yah NOTE the printed map open: 47 ticks
ZEDQA yah PASS 4 the printed map opens in ZeD's paper map window
ZEDQA yah PASS 4 reading it added its area to what is known (24 sample units newly known)
ZEDQA yah NOTE the mod noted printed areas: 0 to 1
ZEDQA yah PASS 4 the printed area on our map, in pencil (pencil)
ZEDQA yah PASS 4 no Lua error reading the printed map (0)
ZEDQA yah PASS 5 world map off: the mod's own map is active
ZEDQA yah PASS 5 no drawn map yet, blank paper and a pencil on him
ZEDQA yah NOTE game speed 1
ZEDQA yah PASS 5 M with blank paper and a pencil starts the mod's drawing (YAH_DrawMapAction)
ZEDQA yah NOTE the drawn map open: 519 ticks, 6274 ms after the key
ZEDQA yah PASS 5 the paper became the Hand-Drawn Map
ZEDQA yah PASS 5 it opens in ZeD's paper map window
ZEDQA yah PASS 5 it is the mod's own map (Y.isOwnMap)
ZEDQA yah PASS 5 on the character (1235,13060 / 1235,13060)
ZEDQA yah PASS 5 at zoom 18 (18.00)
ZEDQA yah PASS 5 the mod holds it (DrawnMap.window) with ZeD's close
ZEDQA yah PASS 5 street names on at zoom 18
ZEDQA yah PASS 5 street names off at zoom 13 (false)
ZEDQA yah PASS 6 hand-drawn: a real mouse drag pans the map (moved 36 squares, driver ok)
ZEDQA yah PASS 6 hand-drawn: the pad's cursor pushed at the edge pans the map (focus table 0x1383331605{ x=0, y=65, w=2764, h=1470, id=map:canvas:cursor, isCanvasCursor=true, mapWin=ZeD_Window 0x1010651679, extraPrompts=table 0x278256502, onFocus=closure 0x679120722, onActivate=closure 0x269296929, onContextMenu=closure 0x1569432426, onCancel=closure 0x1677434310, promptB=Close }, moved 115 squares)
ZEDQA yah FAIL 6 hand-drawn: the pad's trigger zooms (18.00 to 18.00)
ZEDQA yah FRAMES hand-drawn zoom 12: 149 frames panning, average 12.6 ms (79 FPS), worst 23 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES hand-drawn zoom 15: 149 frames panning, average 15.3 ms (65 FPS), worst 24 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES hand-drawn zoom 18: 149 frames panning, average 12.3 ms (81 FPS), worst 29 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES hand-drawn zoom 20: 149 frames panning, average 12.9 ms (77 FPS), worst 28 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah PASS 5 M again puts it away (nil)
ZEDQA yah PASS 5 the mod lets go of it
ZEDQA yah NOTE the drawn map open (the game's Read Map action first): 68 ticks, 822 ms after the key
ZEDQA yah PASS 5 M again opens it
ZEDQA yah PASS 5 opened on the character at zoom 18 again (18.00)
ZEDQA yah PASS 5 Escape puts it away
ZEDQA yah PASS 5 Escape: the game's pause menu stays shut
ZEDQA yah PASS 5 Escape: the mod lets go
ZEDQA yah NOTE the drawn map open (the game's Read Map action first): 64 ticks, 805 ms after the key
ZEDQA yah PASS 5 after Escape, M opens it again
ZEDQA yah PASS 5 the close box puts it away
ZEDQA yah PASS 5 close box: the mod lets go
ZEDQA yah NOTE the drawn map open (the game's Read Map action first): 61 ticks, 846 ms after the key
ZEDQA yah PASS 5 after the close box, M opens it again
ZEDQA yah PASS 5 the pad's B puts it away
ZEDQA yah PASS 5 B: the mod lets go
ZEDQA yah NOTE the drawn map open (the game's Read Map action first): 68 ticks, 807 ms after the key
ZEDQA yah PASS 5 after B, M opens it again
ZEDQA yah PASS 5 and M puts it away
ZEDQA yah PASS 5 no Lua error through M, Escape, the close box and B (0)
ZEDQA yah PASS 5 the paper's right-click menu has Draw a Map
ZEDQA yah PASS 5 ZeD's own menu opened for it
ZEDQA yah NOTE picked in ZeD's menu: true
ZEDQA yah NOTE the menu's drawn map: 403 ticks, 5855 ms after the key
ZEDQA yah NOTE the menu's map open: 65 ticks
ZEDQA yah PASS 5 Draw a Map from the menu draws the map
ZEDQA yah PASS 5 and it opens in ZeD's paper map window
ZEDQA yah PASS 5 no Lua error with the menu (0)
ZEDQA yah NOTE put back: 0 things, the position, the sandbox values
ZEDQA yah PASS no Lua error over the whole run (0)
ZEDQA yah RESULT FAIL 1
ZEDQA yah DONE
ERROR: General f:5808 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
