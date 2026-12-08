# ZeD-UI regression - 2026-12-07 20:00 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 20:00:34 |
| Finished | 2026-12-07 20:03:05 (2 min 30 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lprobe.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42694 to 42698 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42697, 42698)
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 3 | lprobe_measure.lua | lprobe | PASS | 29 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 42694 at 20:01:57

```text
[ZeD.QA] state #1 speed=1 paused=false player=910,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 910,13039,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 42695 at 20:02:07

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. lprobe_measure.lua (`ZEDQA lprobe`) - PASS, 29 s

- go 42696 at 20:02:11

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA lprobe probe starts; screen 3840x2160
[ZeD.QA] run #3 ok=true
ZEDQA lprobe staged step 1 (heavy) at 3.3 s, live zombies 100
ZEDQA lprobe staged step 2 (heavier) at 7.9 s, live zombies 250
ZEDQA lprobe NOTE 6 crates made tough
ZEDQA lprobe NOTE char window: 1 panels keep list models (char content)
ZEDQA lprobe NOTE world window: 1 panels keep list models (world content)
ZEDQA lprobe REBUILD|ms=29|char/char content|new=true|cacheN=1|type=none|parent=IsoPlayer|inv=ItemContainer:[type:none, parent:IsoPlay...|pastDue=-|diff=none
ZEDQA lprobe REBUILD|ms=29|world/world content|new=true|cacheN=2|type=floor|parent=nil|inv=ItemContainer:[type:floor, parent:null]|pastDue=-|diff=none
ZEDQA lprobe REBUILD|ms=29|world/world content|new=true|cacheN=2|type=inventoryfemale|parent=IsoDeadBody@925,13039|inv=ItemContainer:[type:inventoryfemale, par...|pastDue=-|diff=none
ZEDQA lprobe REBUILD|ms=2542|char/char content|new=false|cacheN=1|type=none|parent=IsoPlayer|inv=ItemContainer:[type:none, parent:IsoPlay...|pastDue=true(7ms)|diff=none
ZEDQA lprobe REBUILD|ms=2934|world/world content|new=false|cacheN=2|type=inventoryfemale|parent=IsoDeadBody@925,13039|inv=ItemContainer:[type:inventoryfemale, par...|pastDue=true(7ms)|diff=none
ZEDQA lprobe REBUILD|ms=5540|char/char content|new=false|cacheN=1|type=none|parent=IsoPlayer|inv=ItemContainer:[type:none, parent:IsoPlay...|pastDue=true(6ms)|diff=none
ZEDQA lprobe REBUILD|ms=5950|world/world content|new=false|cacheN=2|type=inventoryfemale|parent=IsoDeadBody@925,13039|inv=ItemContainer:[type:inventoryfemale, par...|pastDue=true(22ms)|diff=none
ZEDQA lprobe REBUILD|ms=8571|char/char content|new=false|cacheN=1|type=none|parent=IsoPlayer|inv=ItemContainer:[type:none, parent:IsoPlay...|pastDue=true(25ms)|diff=none
ZEDQA lprobe REBUILD|ms=8940|world/world content|new=false|cacheN=2|type=inventoryfemale|parent=IsoDeadBody@925,13039|inv=ItemContainer:[type:inventoryfemale, par...|pastDue=true(13ms)|diff=none
ZEDQA lprobe SUMMARY|frames=340|lines=9|rebuild lines by panel (the first frame's baseline included): char/char content=4, world/world content=5
ZEDQA lprobe shot hell_4k_lprobe_stand.png
ZEDQA lprobe PASS no Lua error while probing | 0 new
ZEDQA lprobe RESULT PASS
ZEDQA lprobe DONE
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
