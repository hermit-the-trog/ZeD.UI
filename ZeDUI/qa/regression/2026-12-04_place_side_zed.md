# ZeD-UI regression - 2026-12-04 10:07 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 10:07:45 |
| Finished | 2026-12-04 10:12:00 (4 min 14 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\place_side_zed.txt (3 scripts) |
| Result | **2/3 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 40641 to 40645 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40644, 40645)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | place_side.lua | plr | **FAIL** | 74 |  | 3 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 40641 at 10:10:07

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 40642 at 10:10:16

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. place_side.lua (`ZEDQA plr`) - FAIL, 74 s

- go 40643 at 10:10:21
- 3 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA plr ZeD true, build 42.23.0-RC2 a394c913e1, at 925,13040,0
ZEDQA plr PASS 0. the things are given | mug true, bag with 4 mugs true, chair furniture_seating_indoor_01_0
ZEDQA plr 1. Place item from the inventory: Place Item; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 1. Place item from the inventory: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 1. the floor tile 929,13041 at screen 2112,1296
ZEDQA plr PASS 1. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 929,13041,0, cursor 2112,1295
ZEDQA plr shot plrz_01_Place_item_from_the_inventory_ghost
ZEDQA plr 1. 3.0 s after the click; the action queue's first: none
ZEDQA plr PASS 1. the click places it | at 929,13041; drag after the click nil
ZEDQA plr shot plrz_02_Place_item_from_the_inventory_after_click
ZEDQA plr 2. Place item from a bag on the floor: Place Item; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 2. Place item from a bag on the floor: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 2. the floor tile 933,13041 at screen 2112,1296
ZEDQA plr PASS 2. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 933,13041,0, cursor 2112,1295
ZEDQA plr shot plrz_03_Place_item_from_a_bag_on_the_floor_ghost
ZEDQA plr 2. 9.3 s after the click; the action queue's first: ISInventoryTransferAction
ZEDQA plr PASS 2. the click places it | at mug 1 on the floor true; drag after the click nil
ZEDQA plr shot plrz_04_Place_item_from_a_bag_on_the_floor_after_click
ZEDQA plr 3. Place All from a bag on the floor: Place One | Place Half | Place All; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 3. Place All from a bag on the floor: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 3. the floor tile 937,13042 at screen 2176,1328
ZEDQA plr PASS 3. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 937,13042,0, cursor 2176,1327
ZEDQA plr shot plrz_05_Place_All_from_a_bag_on_the_floor_ghost
ZEDQA plr 3. 12.0 s after the click; the action queue's first: ISWalkToTimedAction
ZEDQA plr FAIL 3. the click places it | at 0 of 3 on the floor; drag after the click ISPlace3DItemCursor over 938,13042,0
ZEDQA plr shot plrz_06_Place_All_from_a_bag_on_the_floor_after_click
ZEDQA plr 4. Place furniture: ISMoveableCursor place, furniture_seating_indoor_01_0; drag before nil, after picking ISMoveableCursor, mode place
ZEDQA plr PASS 4. Place furniture: picking it puts the place cursor up | ISMoveableCursor, mode place
ZEDQA plr 4. the floor tile 940,13042 at screen 2240,1357
ZEDQA plr PASS 4. the ghost follows the cursor onto the tile | ISMoveableCursor, mode place, cursor 2240,1356
ZEDQA plr shot plrz_07_Place_furniture_ghost
ZEDQA plr 4. 12.0 s after the click; the action queue's first: none
ZEDQA plr FAIL 4. the click places it | at chair on the tile false, still in the inventory true; drag after the click ISMoveableCursor, mode place
ZEDQA plr shot plrz_08_Place_furniture_after_click
ZEDQA plr end: 11 pass, 2 fail
ZEDQA plr VERDICT FAIL 2
ZEDQA plr DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
