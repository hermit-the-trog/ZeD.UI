# ZeD-UI regression - 2026-12-09 09:28 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-09 09:28:31 |
| Finished | 2026-12-09 09:35:38 (7 min 6 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\hell_nearby.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43069 to 43076 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43075, 43076)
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
| 3 | hell_s1.lua | hs1 | PASS | 60 |  |  |
| 4 | hell_s2.lua | hs2 | PASS | 69 |  |  |
| 5 | hell_s3.lua | hs3 | PASS | 86 |  |  |
| 6 | hell_nearby.lua | hnb | PASS | 94 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43069 at 09:29:46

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

- go 43070 at 09:29:50

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. hell_s1.lua (`ZEDQA hs1`) - PASS, 60 s

- go 43071 at 09:29:55

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 1280x800
[ZeD.QA] run #3 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 2.6 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=8.9|p95=13|worst=23|errs=0
ZEDQA hs1 shot hell_deck_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=14.9|p95=19|worst=25|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_deck_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=20.2|p95=24|worst=30|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=2048|avgMs=15.4|p95=25|worst=72|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=8.7|p95=13|worst=17|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_deck_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=8.9|loot=14.9|equip=20.2|walk=15.4|game=8.7|windows=6.1|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 4. hell_s2.lua (`ZEDQA hs2`) - PASS, 69 s

- go 43072 at 09:30:58

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=39 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 1280x800
[ZeD.QA] run #4 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 2.5 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=13.7|p95=18|worst=24|errs=0
ZEDQA hs2 shot hell_deck_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=21.5|p95=27|worst=49|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_deck_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=25.7|p95=32|worst=47|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1497|avgMs=21.2|p95=29|worst=43|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=12.3|p95=16|worst=24|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_deck_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=13.7|loot=21.5|equip=25.7|walk=21.2|game=12.3|windows=7.8|live=240
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 5. hell_s3.lua (`ZEDQA hs3`) - PASS, 86 s

- go 43073 at 09:32:10

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=69 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 1280x800
[ZeD.QA] run #5 ok=true
ZEDQA hs3 live zombies in the loaded cells: 489
ZEDQA hs3 staged step 3 (worst) in 4.9 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=21.3|p95=27|worst=39|errs=0
ZEDQA hs3 shot hell_deck_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=29.7|p95=39|worst=56|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_deck_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=35.1|p95=49|worst=64|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=1071|avgMs=29.7|p95=43|worst=117|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=19.5|p95=24|worst=34|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_deck_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=21.3|loot=29.7|equip=35.1|walk=29.7|game=19.5|windows=8.4|live=450
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 6. hell_nearby.lua (`ZEDQA hnb`) - PASS, 94 s

- go 43074 at 09:33:39

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=109 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hnb armed
[ZeD.QA] run #6 ok=true
ZEDQA hnb PASS Columns: no round box
ZEDQA hnb columns: 101 containers in reach, shown 28
ZEDQA hnb shot hell_deck_nb_columns.png
ZEDQA hnb FRAME|nb|columns-still|frames=300|avgMs=27.2|p95=36|worst=51|errs=0
ZEDQA hnb FRAME|nb|columns-walk|frames=1101|avgMs=28.9|p95=39|worst=63|errs=0
ZEDQA hnb one list: 101 places, 3624 things
ZEDQA hnb PASS the one list is shown in the hellscape
ZEDQA hnb shot hell_deck_nb_onelist.png
ZEDQA hnb FRAME|nb|onelist-still|frames=300|avgMs=31.5|p95=46|worst=177|errs=0
ZEDQA hnb FRAME|nb|onelist-walk|frames=1105|avgMs=28.7|p95=39|worst=161|errs=0
ZEDQA hnb SHARE|nb|columns still 27.2 walk 28.9|onelist still 31.5 walk 28.7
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
