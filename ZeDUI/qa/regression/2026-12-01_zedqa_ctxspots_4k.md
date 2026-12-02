# ZeD-UI regression - 2026-12-01 21:16 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-01 21:16:18 |
| Finished | 2026-12-01 21:19:16 (2 min 58 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zedqa_ctxspots_zed.txt (3 scripts) |
| Result | **2/3 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 39577 to 39581 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39580, 39581)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zedqa_ctxspots.lua | ctxs | **FAIL** | 65 |  | 1 Java exception(s) in the log |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 39577 at 21:17:32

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

- go 39578 at 21:17:42

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zedqa_ctxspots.lua (`ZEDQA ctxs`) - FAIL, 65 s

- go 39579 at 21:17:46
- 1 Java exception(s) in the log

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA ctxs PASS the game is the throwaway copy | ZeD-Shots-TiylZed
ZEDQA vp ctxs player=925,13040 grid=19 chunks (152 tiles) loaded x 848-1000 y 12968-13120 sq=917,13030 dist=13.5 chunk=true inMap=true car=Base.CarNormal at 917.0,13030.0 dist=13.5 vehicles=32
ZEDQA car ctxs Base.CarNormal spawned on spot 11 (917,13030)
ZEDQA ctxs PASS a car beside the character at the drag strip | nil
ERROR: General f:1136> Lua((MOD:ZeD-GUI)).pcall> Exception thrown
    java.lang.RuntimeException: Object tried to call nil in pcall at KahluaUtil.fail(KahluaUtil.java:100).
    Lua((MOD:ZeD-GUI)).pcall(VehicleMechanics.lua:72)
    Lua((MOD:ZeD-GUI)).FillMenuOutsideVehicle(VehicleMechanics.lua:68)
    Lua((MOD:ZeD-GUI)).the car (outside)(QABridge.lua:161)
    Lua((MOD:ZeD-GUI)).step(QABridge.lua:94)
    Lua((MOD:ZeD-GUI)).tick(QABridge.lua:280)
ZEDQA ctxs PASS the car (outside): the game's menu was asked for
ZEDQA ctxs PASS the car (outside): ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs the car (outside): heading ''; 1 rows: Vehicle; target nil
ZEDQA ctxs PASS the car (outside): no heading without words | ''
ZEDQA ctxs PASS the car (outside): the heading is words, not a code name | ''
ZEDQA ctxs PASS the car (outside): the heading is not a generic group | ''
ZEDQA ctxs PASS the car (outside): every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_01_the_car_outside_
ZEDQA ctxs PASS the car (outside): its first submenu has words in every row | 12 rows
ZEDQA ctxs shot ctxs_4k_02_the_car_outside__sub
ZEDQA ctxs PASS the car (its square, as in play): the game's menu was asked for
ZEDQA ctxs PASS the car (its square, as in play): ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs the car (its square, as in play): heading 'Chevalier Nyala'; 5 rows: Extended 3D Placement, Pick up Broken Glass, Sit on ground, Walk to, Grab; target table
ZEDQA ctxs PASS the car (its square, as in play): no heading without words | 'Chevalier Nyala'
ZEDQA ctxs PASS the car (its square, as in play): the heading is words, not a code name | 'Chevalier Nyala'
ZEDQA ctxs PASS the car (its square, as in play): the heading is not a generic group | 'Chevalier Nyala'
ZEDQA ctxs PASS the car (its square, as in play): every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_03_the_car_its_square_as_in_play_
ZEDQA ctxs PASS the car (its square, as in play): its first submenu has words in every row | 1 rows
ZEDQA ctxs shot ctxs_4k_04_the_car_its_square_as_in_play__sub
ZEDQA ctxs the car's name as the dash writes it: Chevalier Nyala
ZEDQA ctxs at the house: 12029,7080
ZEDQA ctxs PASS the character is at the West Point house | 12029,7080
ZEDQA ctxs fridge true, door true, bare floors 35
ZEDQA ctxs shot ctxs_4k_05_house
ZEDQA ctxs PASS a bare floor in the house: the game's menu was asked for
ZEDQA ctxs PASS a bare floor in the house: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a bare floor in the house: heading 'Ground'; 4 rows: Extended 3D Placement, Sit on ground, Walk to, Grab; target table
ZEDQA ctxs PASS a bare floor in the house: no heading without words | 'Ground'
ZEDQA ctxs PASS a bare floor in the house: the heading is words, not a code name | 'Ground'
ZEDQA ctxs PASS a bare floor in the house: the heading is not a generic group | 'Ground'
ZEDQA ctxs PASS a bare floor in the house: the heading names it (ground) | 'Ground'
ZEDQA ctxs PASS a bare floor in the house: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_06_a_bare_floor_in_the_house
ZEDQA ctxs PASS a bare floor in the house: its first submenu has words in every row | 1 rows
ZEDQA ctxs shot ctxs_4k_07_a_bare_floor_in_the_house_sub
ZEDQA ctxs PASS the fridge: the game's menu was asked for
ZEDQA ctxs PASS the fridge: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs the fridge: heading 'White Fridge'; 5 rows: White Fridge, Sit on ground, Walk to, Disassemble, Take All; target table
ZEDQA ctxs PASS the fridge: no heading without words | 'White Fridge'
ZEDQA ctxs PASS the fridge: the heading is words, not a code name | 'White Fridge'
ZEDQA ctxs PASS the fridge: the heading is not a generic group | 'White Fridge'
ZEDQA ctxs PASS the fridge: the heading names it (fridge) | 'White Fridge'
ZEDQA ctxs PASS the fridge: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_08_the_fridge
ZEDQA ctxs PASS the fridge: its first submenu has words in every row | 1 rows
ZEDQA ctxs shot ctxs_4k_09_the_fridge_sub
ZEDQA ctxs PASS a door: the game's menu was asked for
ZEDQA ctxs PASS a door: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a door: heading 'Door'; 4 rows: Door, Sit on ground, Walk to, Disassemble; target table
ZEDQA ctxs PASS a door: no heading without words | 'Door'
ZEDQA ctxs PASS a door: the heading is words, not a code name | 'Door'
ZEDQA ctxs PASS a door: the heading is not a generic group | 'Door'
ZEDQA ctxs PASS a door: the heading names it (door) | 'Door'
ZEDQA ctxs PASS a door: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_10_a_door
ZEDQA ctxs PASS a door: its first submenu has words in every row | 1 rows
ZEDQA ctxs shot ctxs_4k_11_a_door_sub
ZEDQA ctxs PASS a hammer alone on the floor: the game's menu was asked for
ZEDQA ctxs PASS a hammer alone on the floor: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a hammer alone on the floor: heading 'Claw Hammer'; 4 rows: Extended 3D Placement, Sit on ground, Walk to, Grab; target table
ZEDQA ctxs PASS a hammer alone on the floor: no heading without words | 'Claw Hammer'
ZEDQA ctxs PASS a hammer alone on the floor: the heading is words, not a code name | 'Claw Hammer'
ZEDQA ctxs PASS a hammer alone on the floor: the heading is not a generic group | 'Claw Hammer'
ZEDQA ctxs PASS a hammer alone on the floor: the heading names it (hammer) | 'Claw Hammer'
ZEDQA ctxs PASS a hammer alone on the floor: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_12_a_hammer_alone_on_the_floor
ZEDQA ctxs PASS a hammer alone on the floor: its first submenu has words in every row | 1 rows
ZEDQA ctxs shot ctxs_4k_13_a_hammer_alone_on_the_floor_sub
ZEDQA ctxs at the farm: 1635,14221
ZEDQA ctxs PASS the character is at the farm | 1635,14221
ZEDQA ctxs trough true, hutch true
ZEDQA ctxs shot ctxs_4k_14_farm
ZEDQA ctxs PASS a trough at the farm: the game's menu was asked for
ZEDQA ctxs PASS a trough at the farm: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a trough at the farm: heading 'Small Metal Trough'; 5 rows: Small Metal Trough, Check Zone Home Pasture, Sit on ground, Walk to, Disassemble; target table
ZEDQA ctxs PASS a trough at the farm: no heading without words | 'Small Metal Trough'
ZEDQA ctxs PASS a trough at the farm: the heading is words, not a code name | 'Small Metal Trough'
ZEDQA ctxs PASS a trough at the farm: the heading is not a generic group | 'Small Metal Trough'
ZEDQA ctxs PASS a trough at the farm: the heading names it (trough) | 'Small Metal Trough'
ZEDQA ctxs PASS a trough at the farm: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_15_a_trough_at_the_farm
ZEDQA ctxs PASS a trough at the farm: its first submenu has words in every row | 4 rows
ZEDQA ctxs shot ctxs_4k_16_a_trough_at_the_farm_sub
ZEDQA ctxs PASS a hutch at the farm: the game's menu was asked for
ZEDQA ctxs PASS a hutch at the farm: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a hutch at the farm: heading 'Hutch'; 4 rows: Hutch, Check Zone Home Pasture, Sit on ground, Walk to; target table
ZEDQA ctxs PASS a hutch at the farm: no heading without words | 'Hutch'
ZEDQA ctxs PASS a hutch at the farm: the heading is words, not a code name | 'Hutch'
ZEDQA ctxs PASS a hutch at the farm: the heading is not a generic group | 'Hutch'
ZEDQA ctxs PASS a hutch at the farm: the heading names it (hutch) | 'Hutch'
ZEDQA ctxs PASS a hutch at the farm: every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_17_a_hutch_at_the_farm
ZEDQA ctxs PASS a hutch at the farm: its first submenu has words in every row | 3 rows
ZEDQA ctxs shot ctxs_4k_18_a_hutch_at_the_farm_sub
ZEDQA ctxs PASS the mod's journal (item): the game's menu was asked for
ZEDQA ctxs PASS the mod's journal (item): ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs the mod's journal (item): heading 'Angel Cross's Journal'; 10 rows: Place Item, Favorite, Set Unwanted, Move to, Open Journal, Set to be Unusable in Recipes, Equip Primary, Equip Secondary, Drop, Rename; target table
ZEDQA ctxs PASS the mod's journal (item): no heading without words | 'Angel Cross's Journal'
ZEDQA ctxs PASS the mod's journal (item): the heading is words, not a code name | 'Angel Cross's Journal'
ZEDQA ctxs PASS the mod's journal (item): the heading is not a generic group | 'Angel Cross's Journal'
ZEDQA ctxs PASS the mod's journal (item): the heading names it (journal) | 'Angel Cross's Journal'
ZEDQA ctxs PASS the mod's journal (item): every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_19_the_mod_s_journal_item_
ZEDQA ctxs PASS the mod's journal (item): its first submenu has words in every row | 4 rows
ZEDQA ctxs shot ctxs_4k_20_the_mod_s_journal_item__sub
ZEDQA ctxs PASS a hunting knife (item): the game's menu was asked for
ZEDQA ctxs PASS a hunting knife (item): ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxs a hunting knife (item): heading 'Hunting Knife'; 12 rows: Attach, Place Item, Favorite, Set Unwanted, Move to, Pin to title bar, Craft, Set to be Unusable in Recipes, Equip Primary, Equip Secondary, Drop, Rename; target table
ZEDQA ctxs PASS a hunting knife (item): no heading without words | 'Hunting Knife'
ZEDQA ctxs PASS a hunting knife (item): the heading is words, not a code name | 'Hunting Knife'
ZEDQA ctxs PASS a hunting knife (item): the heading is not a generic group | 'Hunting Knife'
ZEDQA ctxs PASS a hunting knife (item): the heading names it (knife) | 'Hunting Knife'
ZEDQA ctxs PASS a hunting knife (item): every row has words, rules only between groups
ZEDQA ctxs shot ctxs_4k_21_a_hunting_knife_item_
ZEDQA ctxs PASS a hunting knife (item): its first submenu has words in every row | 2 rows
ZEDQA ctxs shot ctxs_4k_22_a_hunting_knife_item__sub
ZEDQA ctxs end: 82 pass, 0 fail
ZEDQA ctxs VERDICT PASS 82
ZEDQA ctxs DONE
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
