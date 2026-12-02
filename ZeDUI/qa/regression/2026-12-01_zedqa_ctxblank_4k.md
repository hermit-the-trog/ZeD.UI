# ZeD-UI regression - 2026-12-01 20:34 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-01 20:34:07 |
| Finished | 2026-12-01 20:36:47 (2 min 40 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zedqa_ctxblank_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39532 to 39536 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39535, 39536)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zedqa_ctxblank.lua | ctxb | PASS | 47 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 39532 at 20:35:22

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

- go 39533 at 20:35:32

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zedqa_ctxblank.lua (`ZEDQA ctxb`) - PASS, 47 s

- go 39534 at 20:35:36

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA ctxb PASS the game is the throwaway copy | ZeD-Shots-TiylZed
ZEDQA ctxb targets: ground true, a vehicle's square true, world kinds: 6
ZEDQA ctxb items: ThisIsYourLife.PreservedJournal, Base.HuntingKnife
ZEDQA ctxb PASS bare ground: the game's menu was asked for
ZEDQA ctxb PASS bare ground: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS bare ground: no heading without words | heading true, name 'Ground'
ZEDQA ctxb PASS bare ground: the heading is words, not a code name | 'Ground'
ZEDQA ctxb PASS bare ground: the heading is not a generic group | 'Ground'
ZEDQA ctxb PASS bare ground: headed by the ground | 'Ground'
ZEDQA ctxb bare ground: heading 'Ground'; 5 rows: Extended 3D Placement, Gardening, Sit on ground, Walk to, Grab
ZEDQA ctxb PASS bare ground: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_01_bare_ground
ZEDQA ctxb PASS bare ground: the submenu Extended 3D Placement opens
ZEDQA ctxb PASS bare ground > Extended 3D Placement: every row has words | 3 rows
ZEDQA ctxb shot ctxb_4k_02_bare_ground_sub
ZEDQA ctxb PASS bare ground: the submenu Gardening opens
ZEDQA ctxb PASS bare ground > Gardening: every row has words | 1 rows
ZEDQA ctxb PASS bare ground: the submenu Grab opens
ZEDQA ctxb PASS bare ground > Grab: every row has words | 3 rows
ZEDQA ctxb PASS pad: Down walks the rows | 1 > 2
ZEDQA ctxb PASS pad: B closes the menu
ZEDQA ctxb PASS mouse: the ground's menu has Walk to | Walk to
ZEDQA ctxb PASS mouse: picking Walk to closes the menu
ZEDQA ctxb walking: false
ZEDQA ctxb world 1 is location_farm_accesories_01
ZEDQA ctxb PASS world 1: the game's menu was asked for
ZEDQA ctxb PASS world 1: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 1: no heading without words | heading true, name 'Ground'
ZEDQA ctxb PASS world 1: the heading is words, not a code name | 'Ground'
ZEDQA ctxb PASS world 1: the heading is not a generic group | 'Ground'
ZEDQA ctxb world 1: heading 'Ground'; 5 rows: Hutch, Extended 3D Placement, Sit on ground, Walk to, Grab
ZEDQA ctxb PASS world 1: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_03_world_1
ZEDQA ctxb PASS world 1: the submenu Hutch opens
ZEDQA ctxb PASS world 1 > Hutch: every row has words | 3 rows
ZEDQA ctxb shot ctxb_4k_04_world_1_sub
ZEDQA ctxb PASS world 1: the submenu Extended 3D Placement opens
ZEDQA ctxb PASS world 1 > Extended 3D Placement: every row has words | 1 rows
ZEDQA ctxb PASS world 1: the submenu Grab opens
ZEDQA ctxb PASS world 1 > Grab: every row has words | 1 rows
ZEDQA ctxb world 2 is crafted_04
ZEDQA ctxb PASS world 2: the game's menu was asked for
ZEDQA ctxb PASS world 2: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 2: no heading without words | heading true, name 'Egg'
ZEDQA ctxb PASS world 2: the heading is words, not a code name | 'Egg'
ZEDQA ctxb PASS world 2: the heading is not a generic group | 'Egg'
ZEDQA ctxb world 2: heading 'Egg'; 6 rows: Extended 3D Placement, Butcher Hook, Gardening, Sit on ground, Walk to, Grab
ZEDQA ctxb PASS world 2: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_05_world_2
ZEDQA ctxb PASS world 2: the submenu Extended 3D Placement opens
ZEDQA ctxb PASS world 2 > Extended 3D Placement: every row has words | 1 rows
ZEDQA ctxb shot ctxb_4k_06_world_2_sub
ZEDQA ctxb PASS world 2: the submenu Gardening opens
ZEDQA ctxb PASS world 2 > Gardening: every row has words | 1 rows
ZEDQA ctxb PASS world 2: the submenu Grab opens
ZEDQA ctxb PASS world 2 > Grab: every row has words | 1 rows
ZEDQA ctxb world 3 is f_bushes_1
ZEDQA ctxb PASS world 3: the game's menu was asked for
ZEDQA ctxb PASS world 3: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 3: no heading without words | heading true, name 'Spicebush'
ZEDQA ctxb PASS world 3: the heading is words, not a code name | 'Spicebush'
ZEDQA ctxb PASS world 3: the heading is not a generic group | 'Spicebush'
ZEDQA ctxb world 3: heading 'Spicebush'; 3 rows: Gardening, Sit on ground, Walk to
ZEDQA ctxb PASS world 3: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_07_world_3
ZEDQA ctxb PASS world 3: the submenu Gardening opens
ZEDQA ctxb PASS world 3 > Gardening: every row has words | 2 rows
ZEDQA ctxb shot ctxb_4k_08_world_3_sub
ZEDQA ctxb world 4 is lighting_outdoor_01
ZEDQA ctxb PASS world 4: the game's menu was asked for
ZEDQA ctxb PASS world 4: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 4: no heading without words | heading true, name 'Ground'
ZEDQA ctxb PASS world 4: the heading is words, not a code name | 'Ground'
ZEDQA ctxb PASS world 4: the heading is not a generic group | 'Ground'
ZEDQA ctxb world 4: heading 'Ground'; 3 rows: Gardening, Sit on ground, Walk to
ZEDQA ctxb PASS world 4: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_09_world_4
ZEDQA ctxb PASS world 4: the submenu Gardening opens
ZEDQA ctxb PASS world 4 > Gardening: every row has words | 1 rows
ZEDQA ctxb shot ctxb_4k_10_world_4_sub
ZEDQA ctxb world 5 is street_decoration_01
ZEDQA ctxb PASS world 5: the game's menu was asked for
ZEDQA ctxb PASS world 5: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 5: no heading without words | heading true, name 'Concrete Barrier'
ZEDQA ctxb PASS world 5: the heading is words, not a code name | 'Concrete Barrier'
ZEDQA ctxb PASS world 5: the heading is not a generic group | 'Concrete Barrier'
ZEDQA ctxb world 5: heading 'Concrete Barrier'; 3 rows: Sit on ground, Walk to, Disassemble
ZEDQA ctxb PASS world 5: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_11_world_5
ZEDQA ctxb PASS world 5: the submenu Disassemble opens
ZEDQA ctxb PASS world 5 > Disassemble: every row has words | 1 rows
ZEDQA ctxb shot ctxb_4k_12_world_5_sub
ZEDQA ctxb world 6 is e_newgrass_1
ZEDQA ctxb PASS world 6: the game's menu was asked for
ZEDQA ctxb PASS world 6: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS world 6: no heading without words | heading true, name 'Ground'
ZEDQA ctxb PASS world 6: the heading is words, not a code name | 'Ground'
ZEDQA ctxb PASS world 6: the heading is not a generic group | 'Ground'
ZEDQA ctxb world 6: heading 'Ground'; 3 rows: Gardening, Sit on ground, Walk to
ZEDQA ctxb PASS world 6: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_13_world_6
ZEDQA ctxb PASS world 6: the submenu Gardening opens
ZEDQA ctxb PASS world 6 > Gardening: every row has words | 2 rows
ZEDQA ctxb shot ctxb_4k_14_world_6_sub
ZEDQA vp ctxb player=925,13040 grid=19 chunks (152 tiles) loaded x 848-1000 y 12968-13120 sq=917,13030 dist=13.5 chunk=true inMap=true car=Base.CarNormal at 917.0,13030.0 dist=13.5 vehicles=32
ZEDQA car ctxb Base.CarNormal spawned on spot 11 (917,13030)
ZEDQA ctxb the car: true nil
ZEDQA ctxb the vehicle at 2048,528
ZEDQA ctxb PASS a vehicle: the game's menu was asked for
ZEDQA ctxb PASS a vehicle: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS a vehicle: no heading without words | heading true, name 'Ground'
ZEDQA ctxb PASS a vehicle: the heading is words, not a code name | 'Ground'
ZEDQA ctxb PASS a vehicle: the heading is not a generic group | 'Ground'
ZEDQA ctxb a vehicle: heading 'Ground'; 5 rows: Extended 3D Placement, Pick up Broken Glass, Sit on ground, Walk to, Grab
ZEDQA ctxb PASS a vehicle: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_15_a_vehicle
ZEDQA ctxb PASS a vehicle: the submenu Extended 3D Placement opens
ZEDQA ctxb PASS a vehicle > Extended 3D Placement: every row has words | 1 rows
ZEDQA ctxb shot ctxb_4k_16_a_vehicle_sub
ZEDQA ctxb PASS a vehicle: the submenu Grab opens
ZEDQA ctxb PASS a vehicle > Grab: every row has words | 1 rows
ZEDQA ctxb PASS the mod's journal (item): the game's menu was asked for
ZEDQA ctxb PASS the mod's journal (item): ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS the mod's journal (item): no heading without words | heading true, name 'Angel Cross's Journal'
ZEDQA ctxb PASS the mod's journal (item): the heading is words, not a code name | 'Angel Cross's Journal'
ZEDQA ctxb PASS the mod's journal (item): the heading is not a generic group | 'Angel Cross's Journal'
ZEDQA ctxb the mod's journal (item): heading 'Angel Cross's Journal'; 11 rows: Place Item, Put in Container (Corpse), Favorite, Set Unwanted, Move to, Open Journal, Set to be Unusable in Recipes, Equip Primary, Equip Secondary, Drop, Rename
ZEDQA ctxb PASS the mod's journal (item): every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_17_the_mod_s_journal_item_
ZEDQA ctxb PASS the mod's journal (item): the submenu Move to opens
ZEDQA ctxb PASS the mod's journal (item) > Move to: every row has words | 5 rows
ZEDQA ctxb shot ctxb_4k_18_the_mod_s_journal_item__sub
ZEDQA ctxb PASS a plain item: the game's menu was asked for
ZEDQA ctxb PASS a plain item: ZeD's list menu opens | ZeD_ContextList
ZEDQA ctxb PASS a plain item: no heading without words | heading true, name 'Hunting Knife'
ZEDQA ctxb PASS a plain item: the heading is words, not a code name | 'Hunting Knife'
ZEDQA ctxb PASS a plain item: the heading is not a generic group | 'Hunting Knife'
ZEDQA ctxb a plain item: heading 'Hunting Knife'; 13 rows: Attach, Place Item, Put in Container (Corpse), Favorite, Set Unwanted, Move to, Pin to title bar, Craft, Set to be Unusable in Recipes, Equip Primary, Equip Secondary, Drop, Rename
ZEDQA ctxb PASS a plain item: every row has words, rules only between groups
ZEDQA ctxb shot ctxb_4k_19_a_plain_item
ZEDQA ctxb PASS a plain item: the submenu Attach opens
ZEDQA ctxb PASS a plain item > Attach: every row has words | 2 rows
ZEDQA ctxb shot ctxb_4k_20_a_plain_item_sub
ZEDQA ctxb PASS a plain item: the submenu Move to opens
ZEDQA ctxb PASS a plain item > Move to: every row has words | 5 rows
ZEDQA ctxb end: 102 pass, 0 fail
ZEDQA ctxb VERDICT PASS 102
ZEDQA ctxb DONE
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
