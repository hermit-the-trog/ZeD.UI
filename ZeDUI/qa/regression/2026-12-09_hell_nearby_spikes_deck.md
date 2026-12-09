# ZeD-UI regression - 2026-12-09 09:36 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-09 09:36:43 |
| Finished | 2026-12-09 09:43:48 (7 min 5 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\hell_nearby.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43077 to 43084 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43083, 43084)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 3 | hell_s1.lua | hs1 | PASS | 61 |  |  |
| 4 | hell_s2.lua | hs2 | PASS | 68 |  |  |
| 5 | hell_s3.lua | hs3 | PASS | 83 |  |  |
| 6 | hell_nearby.lua | hnb | PASS | 95 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43077 at 09:37:58

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 1280x800
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.25 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 43078 at 09:38:02

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. hell_s1.lua (`ZEDQA hs1`) - PASS, 61 s

- go 43079 at 09:38:06

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 1280x800
[ZeD.QA] run #3 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 2.7 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=9.1|p95=13|worst=36|errs=0
ZEDQA hs1 shot hell_deck_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=16.5|p95=20|worst=27|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_deck_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=21.4|p95=25|worst=37|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=1902|avgMs=16.6|p95=26|worst=53|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=8.6|p95=13|worst=20|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_deck_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=9.1|loot=16.5|equip=21.4|walk=16.6|game=8.6|windows=7.4|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 4. hell_s2.lua (`ZEDQA hs2`) - PASS, 68 s

- go 43080 at 09:39:10

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=39 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 1280x800
[ZeD.QA] run #4 ok=true
ZEDQA hs2 live zombies in the loaded cells: 249
ZEDQA hs2 staged step 2 (heavier) in 2.4 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=13.3|p95=18|worst=25|errs=0
ZEDQA hs2 shot hell_deck_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=21.0|p95=27|worst=50|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_deck_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=26.3|p95=32|worst=44|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1471|avgMs=21.6|p95=30|worst=44|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=12.0|p95=16|worst=26|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_deck_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=13.3|loot=21.0|equip=26.3|walk=21.6|game=12.0|windows=7.7|live=232
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 5. hell_s3.lua (`ZEDQA hs3`) - PASS, 83 s

- go 43081 at 09:40:22

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=69 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 1280x800
[ZeD.QA] run #5 ok=true
ZEDQA hs3 live zombies in the loaded cells: 482
ZEDQA hs3 staged step 3 (worst) in 4.6 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=19.7|p95=26|worst=36|errs=0
ZEDQA hs3 shot hell_deck_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=26.5|p95=36|worst=54|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_deck_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=33.5|p95=43|worst=81|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=1060|avgMs=30.0|p95=42|worst=62|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=19.8|p95=24|worst=33|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_deck_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=19.7|loot=26.5|equip=33.5|walk=30.0|game=19.8|windows=6.8|live=474
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 6. hell_nearby.lua (`ZEDQA hnb`) - PASS, 95 s

- go 43082 at 09:41:48

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=109 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hnb armed
[ZeD.QA] run #6 ok=true
ZEDQA hnb PASS Columns: no round box
ZEDQA hnb columns: 95 containers in reach, shown 23
ZEDQA hnb shot hell_deck_nb_columns.png
ZEDQA hnb SPIKES|columns-still|0 over 100 ms
ZEDQA hnb FRAME|nb|columns-still|frames=300|avgMs=27.4|p95=36|worst=64|errs=0
ZEDQA hnb SPIKES|columns-walk|0 over 100 ms
ZEDQA hnb FRAME|nb|columns-walk|frames=1073|avgMs=29.6|p95=41|worst=62|errs=0
ZEDQA hnb one list: 95 places, 3624 things
ZEDQA hnb PASS the one list is shown in the hellscape
ZEDQA hnb shot hell_deck_nb_onelist.png
ZEDQA hnb SLOW|WW.list.prerender|ms=112|at=511
ZEDQA hnb SLOW|WW.list.prerender|ms=111|at=3492
ZEDQA hnb SLOW|WW.list.prerender|ms=117|at=6504
ZEDQA hnb SLOW|WW.list.prerender|ms=112|at=9518
ZEDQA hnb SPIKE|onelist-still|at=487|ms=137|since=-
ZEDQA hnb SPIKE|onelist-still|at=3463|ms=142|since=2976
ZEDQA hnb SPIKE|onelist-still|at=6473|ms=150|since=3010
ZEDQA hnb SPIKE|onelist-still|at=9478|ms=154|since=3005
ZEDQA hnb SPIKES|onelist-still|4 over 100 ms
ZEDQA hnb FRAME|nb|onelist-still|frames=300|avgMs=33.8|p95=48|worst=154|errs=0
ZEDQA hnb SPIKES|onelist-walk|0 over 100 ms
ZEDQA hnb FRAME|nb|onelist-walk|frames=1040|avgMs=30.6|p95=43|worst=59|errs=0
ZEDQA hnb SHARE|nb|columns still 27.4 walk 29.6|onelist still 33.8 walk 30.6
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
