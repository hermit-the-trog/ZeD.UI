# ZeD-UI regression - 2026-12-08 12:47 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-08 12:47:41 |
| Finished | 2026-12-08 12:50:43 (3 min 2 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\coroner_ref.txt (2 scripts) |
| Result | **2/2 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 10000 to 10003 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam -cachedir=%USERPROFILE%\ZomboidBranch (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 10002, 10003)
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (7 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | coroner_ref.lua | cor | PASS | 76 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 12:48:54

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre clock 17.64 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.25 dir=%USERPROFILE%\ZomboidBranch\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. coroner_ref.lua (`ZEDQA cor`) - PASS, 76 s

- go 10001 at 12:49:02

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA cor armed
[ZeD.QA] run #2 ok=true
ZEDQA cor start: TCA true, ExamUI true, AutopsyUI true, ReferenceUI true
ZEDQA cor Doctor level 9
ZEDQA cor scene: table true (a table to TCA: true, long true), drawer true (containers 0), floor body true, second body true
ZEDQA cor a body on the table: true
ZEDQA cor corpse menu: Tile Report: blends_natural_01_54 | Coordinates Report x: 925, y: 13042, z: 0 | Seed: | Debug | Gardening | Sit on ground | Walk to | Coroner | Grab
ZEDQA cor corpse submenu opened: true
ZEDQA cor corpse submenu rows: Estimate time of death | [DEBUG]
ZEDQA cor SHOT coroner_01_menu_corpse.png
ZEDQA cor SHOT coroner_02_exam.png
ZEDQA cor SHOT coroner_03_exam_guide.png
ZEDQA cor SHOT coroner_04_exam_wounds.png
ZEDQA cor table menu: Tile Report: location_community_medical_01_76 | Coordinates Report x: 927, y: 13038, z: 0 | Seed: | Debug | Morgue Table | Sit on ground | Walk to | Coroner | Disassemble | Grab
ZEDQA cor table submenu opened: true
ZEDQA cor table submenu rows: Perform an autopsy | Remove corpse from table | Estimate time of death | [DEBUG]
ZEDQA cor SHOT coroner_05_menu_table.png
ZEDQA cor autopsy window true, stages 0..15
ZEDQA cor SHOT coroner_06_autopsy_incision.png
ZEDQA cor SHOT coroner_07_autopsy_open.png
ZEDQA cor SHOT coroner_08_autopsy_ribs.png
ZEDQA cor SHOT coroner_09_autopsy_plastron.png
ZEDQA cor SHOT coroner_10_autopsy_organs.png
ZEDQA cor SHOT coroner_11_autopsy_report.png
ZEDQA cor SHOT coroner_12_reference.png
ZEDQA cor drawer menu: Tile Report: location_community_medical_01_66 | Coordinates Report x: 922, y: 13040, z: 0 | Seed: | Debug | Gardening | Sit on ground | Walk to | Coroner | Disassemble
ZEDQA cor SHOT coroner_13_menu_drawer.png
ZEDQA cor thermometer menu: Debug | Place Item | Favorite | Set Unwanted | Move to | Set to be Unusable in Recipes | Equip Primary | Equip Secondary | Drop | Take your temperature | Rename
ZEDQA cor SHOT coroner_14_menu_thermometer.png
ZEDQA cor SHOT coroner_15_organ_card.png
ZEDQA cor DONE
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
