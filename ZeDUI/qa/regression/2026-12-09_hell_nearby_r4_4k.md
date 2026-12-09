# ZeD-UI regression - 2026-12-09 11:37 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-09 11:37:54 |
| Finished | 2026-12-09 11:46:23 (8 min 28 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | hell_nearby.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43098 to 43105 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43104, 43105)
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 3 | hell_s1.lua | hs1 | PASS | 72 |  |  |
| 4 | hell_s2.lua | hs2 | PASS | 87 |  |  |
| 5 | hell_s3.lua | hs3 | PASS | 122 |  |  |
| 6 | hell_nearby.lua | hnb | PASS | 110 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43098 at 11:39:09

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

- go 43099 at 11:39:13

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. hell_s1.lua (`ZEDQA hs1`) - PASS, 72 s

- go 43100 at 11:39:18

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 3840x2160
[ZeD.QA] run #3 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 3.3 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=11.8|p95=16|worst=22|errs=0
ZEDQA hs1 shot hell_4k_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=19.4|p95=24|worst=28|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_4k_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=24.3|p95=28|worst=33|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=1466|avgMs=21.6|p95=33|worst=84|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=14.5|p95=18|worst=22|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_4k_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=11.8|loot=19.4|equip=24.3|walk=21.6|game=14.5|windows=7.6|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 4. hell_s2.lua (`ZEDQA hs2`) - PASS, 87 s

- go 43101 at 11:40:33

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=62 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 3840x2160
[ZeD.QA] run #4 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 3.6 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=18.8|p95=23|worst=31|errs=0
ZEDQA hs2 shot hell_4k_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=26.8|p95=33|worst=63|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_4k_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=32.4|p95=40|worst=53|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1045|avgMs=30.4|p95=42|worst=85|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=24.4|p95=28|worst=184|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_4k_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=18.8|loot=26.8|equip=32.4|walk=30.4|game=24.4|windows=8.0|live=242
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 5. hell_s3.lua (`ZEDQA hs3`) - PASS, 122 s

- go 43102 at 11:42:03

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=92 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 3840x2160
[ZeD.QA] run #5 ok=true
ZEDQA hs3 live zombies in the loaded cells: 492
ZEDQA hs3 staged step 3 (worst) in 6.9 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=36.2|p95=43|worst=54|errs=0
ZEDQA hs3 shot hell_4k_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=45.5|p95=60|worst=87|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_4k_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=50.7|p95=67|worst=87|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=678|avgMs=47.0|p95=66|worst=164|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=38.8|p95=45|worst=54|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_4k_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=36.2|loot=45.5|equip=50.7|walk=47.0|game=38.8|windows=9.4|live=488
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 6. hell_nearby.lua (`ZEDQA hnb`) - PASS, 110 s

- go 43103 at 11:44:08

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=132 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hnb armed
[ZeD.QA] run #6 ok=true
ZEDQA hnb PASS Columns: no round box
ZEDQA hnb columns: 160 containers in reach, shown 29
ZEDQA hnb shot hell_4k_nb_columns.png
ZEDQA hnb SPIKES|columns-still|0 over 100 ms
ZEDQA hnb FRAME|nb|columns-still|frames=300|avgMs=41.2|p95=60|worst=72|errs=0
ZEDQA hnb SPIKE|columns-walk|at=15251|ms=106|since=-
ZEDQA hnb SPIKES|columns-walk|1 over 100 ms
ZEDQA hnb FRAME|nb|columns-walk|frames=721|avgMs=44.2|p95=59|worst=106|errs=0
ZEDQA hnb one list: 160 places, 3350 things
ZEDQA hnb PASS the one list is shown in the hellscape
ZEDQA hnb shot hell_4k_nb_onelist.png
ZEDQA hnb SPIKE|onelist-still|at=3171|ms=179|since=-
ZEDQA hnb SPIKES|onelist-still|1 over 100 ms
ZEDQA hnb FRAME|nb|onelist-still|frames=300|avgMs=44.1|p95=59|worst=179|errs=0
ZEDQA hnb SPIKES|onelist-walk|0 over 100 ms
ZEDQA hnb FRAME|nb|onelist-walk|frames=746|avgMs=42.8|p95=58|worst=89|errs=0
ZEDQA hnb SHARE|nb|columns still 41.2 walk 44.2|onelist still 44.1 walk 42.8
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
