# ZeD-UI regression - 2026-12-03 15:23 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-03 15:23:52 |
| Finished | 2026-12-03 15:26:43 (2 min 51 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\place_side_van.txt (1 scripts) |
| Result | **0/1 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 40424 to 40426 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40425, 40426)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | place_side.lua | plr | **FAIL** | 71 |  | 3 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. place_side.lua (`ZEDQA plr`) - FAIL, 71 s

- go 40424 at 15:25:07
- 3 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] run #1 ok=true
ZEDQA plr ZeD false, build 42.22.2 3d39148846, at 911,13039,0
ZEDQA plr PASS 0. the things are given | mug true, bag with 4 mugs true, chair furniture_seating_indoor_01_0
ZEDQA plr 1. Place item from the inventory: Place Item; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 1. Place item from the inventory: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 1. the floor tile 914,13040 at screen 2048,1264
ZEDQA plr PASS 1. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 914,13040,0, cursor 2048,1263
ZEDQA plr shot plrv_01_Place_item_from_the_inventory_ghost
ZEDQA plr 1. 1.8 s after the click; the action queue's first: none
ZEDQA plr PASS 1. the click places it | at 914,13040; drag after the click nil
ZEDQA plr shot plrv_02_Place_item_from_the_inventory_after_click
ZEDQA plr 2. Place item from a bag on the floor: Place Item; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 2. Place item from a bag on the floor: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 2. the floor tile 918,13041 at screen 2176,1328
ZEDQA plr PASS 2. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 918,13041,0, cursor 2176,1327
ZEDQA plr shot plrv_03_Place_item_from_a_bag_on_the_floor_ghost
ZEDQA plr 2. 6.9 s after the click; the action queue's first: none
ZEDQA plr PASS 2. the click places it | at mug 1 on the floor true; drag after the click nil
ZEDQA plr shot plrv_04_Place_item_from_a_bag_on_the_floor_after_click
ZEDQA plr 3. Place All from a bag on the floor: Place One | Place Half | Place All; drag before nil, after picking ISPlace3DItemCursor
ZEDQA plr PASS 3. Place All from a bag on the floor: picking it puts the place cursor up | ISPlace3DItemCursor
ZEDQA plr 3. the floor tile 923,13042 at screen 2240,1360
ZEDQA plr PASS 3. the ghost follows the cursor onto the tile | ISPlace3DItemCursor over 923,13042,0, cursor 2240,1359
ZEDQA plr shot plrv_05_Place_All_from_a_bag_on_the_floor_ghost
ZEDQA plr 3. 12.0 s after the click; the action queue's first: ISWalkToTimedAction
ZEDQA plr FAIL 3. the click places it | at 0 of 3 on the floor; drag after the click ISPlace3DItemCursor over 926,13041,0
ZEDQA plr shot plrv_06_Place_All_from_a_bag_on_the_floor_after_click
ZEDQA plr 4. Place furniture: ISMoveableCursor place, furniture_seating_indoor_01_0; drag before nil, after picking ISMoveableCursor, mode place
ZEDQA plr PASS 4. Place furniture: picking it puts the place cursor up | ISMoveableCursor, mode place
ZEDQA plr 4. the floor tile 926,13041 at screen 2235,1341
ZEDQA plr PASS 4. the ghost follows the cursor onto the tile | ISMoveableCursor, mode place, cursor 2235,1340
ZEDQA plr shot plrv_07_Place_furniture_ghost
ZEDQA plr 4. 12.0 s after the click; the action queue's first: none
ZEDQA plr FAIL 4. the click places it | at chair on the tile false, still in the inventory true; drag after the click ISMoveableCursor, mode place
ZEDQA plr shot plrv_08_Place_furniture_after_click
ZEDQA plr end: 11 pass, 2 fail
ZEDQA plr VERDICT FAIL 2
ZEDQA plr DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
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
