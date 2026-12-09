# ZeD-UI regression - 2026-12-08 22:52 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-08 22:52:16 |
| Finished | 2026-12-08 23:01:02 (8 min 45 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\hell_nearby.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43002 to 43009 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43008, 43009)
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 3 | hell_s1.lua | hs1 | PASS | 70 |  |  |
| 4 | hell_s2.lua | hs2 | PASS | 87 |  |  |
| 5 | hell_s3.lua | hs3 | PASS | 132 |  |  |
| 6 | hell_nearby.lua | hnb | PASS | 119 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43002 at 22:53:31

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
ZEDQA pre ZeD version=1.0.25 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 43003 at 22:53:36

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. hell_s1.lua (`ZEDQA hs1`) - PASS, 70 s

- go 43004 at 22:53:40

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 3840x2160
[ZeD.QA] run #3 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 3.2 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=10.4|p95=14|worst=27|errs=0
ZEDQA hs1 shot hell_4k_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=18.0|p95=22|worst=29|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_4k_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=23.1|p95=27|worst=38|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=1663|avgMs=19.0|p95=29|worst=79|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=13.6|p95=16|worst=450|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_4k_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=10.4|loot=18.0|equip=23.1|walk=19.0|game=13.6|windows=7.6|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 4. hell_s2.lua (`ZEDQA hs2`) - PASS, 87 s

- go 43005 at 22:54:53

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=62 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 3840x2160
[ZeD.QA] run #4 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 3 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=19.0|p95=24|worst=37|errs=0
ZEDQA hs2 shot hell_4k_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=28.3|p95=36|worst=41|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_4k_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=33.7|p95=44|worst=70|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1083|avgMs=29.3|p95=42|worst=124|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=25.0|p95=30|worst=41|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_4k_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=19.0|loot=28.3|equip=33.7|walk=29.3|game=25.0|windows=9.2|live=250
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 5. hell_s3.lua (`ZEDQA hs3`) - PASS, 132 s

- go 43006 at 22:56:23

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=92 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 3840x2160
[ZeD.QA] run #5 ok=true
ZEDQA hs3 live zombies in the loaded cells: 500
ZEDQA hs3 staged step 3 (worst) in 7 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=38.3|p95=44|worst=58|errs=0
ZEDQA hs3 shot hell_4k_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=48.1|p95=62|worst=79|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_4k_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=57.1|p95=75|worst=128|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=628|avgMs=51.0|p95=68|worst=344|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=50.2|p95=55|worst=63|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_4k_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=38.3|loot=48.1|equip=57.1|walk=51.0|game=50.2|windows=9.8|live=499
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 6. hell_nearby.lua (`ZEDQA hnb`) - PASS, 119 s

- go 43007 at 22:58:38

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=132 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hnb armed
[ZeD.QA] run #6 ok=true
ZEDQA hnb PASS Columns: no round box
ZEDQA hnb columns: 202 containers in reach, shown 34
ZEDQA hnb shot hell_4k_nb_columns.png
ZEDQA hnb FRAME|nb|columns-still|frames=300|avgMs=51.5|p95=73|worst=87|errs=0
ZEDQA hnb FRAME|nb|columns-walk|frames=670|avgMs=47.6|p95=64|worst=300|errs=0
ZEDQA hnb one list: 202 places, 3142 things
ZEDQA hnb PASS the one list is shown in the hellscape
ZEDQA hnb shot hell_4k_nb_onelist.png
ZEDQA hnb FRAME|nb|onelist-still|frames=300|avgMs=51.3|p95=79|worst=162|errs=0
ZEDQA hnb FRAME|nb|onelist-walk|frames=725|avgMs=44.0|p95=59|worst=170|errs=0
ZEDQA hnb SHARE|nb|columns still 51.5 walk 47.6|onelist still 51.3 walk 44.0
ZEDQA hnb VERDICT PASS 1
ZEDQA hnb DONE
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
