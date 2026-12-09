# ZeD-UI regression - 2026-12-09 11:18 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-09 11:18:23 |
| Finished | 2026-12-09 11:27:10 (8 min 46 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | hell_nearby.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43090 to 43097 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43096, 43097)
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
| 4 | hell_s2.lua | hs2 | PASS | 89 |  |  |
| 5 | hell_s3.lua | hs3 | PASS | 122 |  |  |
| 6 | hell_nearby.lua | hnb | PASS | 120 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43090 at 11:19:42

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

- go 43091 at 11:19:47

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

- go 43092 at 11:19:51

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 3840x2160
[ZeD.QA] run #3 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 3.4 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=10.6|p95=16|worst=33|errs=0
ZEDQA hs1 shot hell_4k_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=17.9|p95=22|worst=31|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_4k_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=23.3|p95=28|worst=36|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=1467|avgMs=21.6|p95=34|worst=68|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=16.2|p95=21|worst=173|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_4k_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=10.6|loot=17.9|equip=23.3|walk=21.6|game=16.2|windows=7.2|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 4. hell_s2.lua (`ZEDQA hs2`) - PASS, 89 s

- go 43093 at 11:21:06

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=62 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 3840x2160
[ZeD.QA] run #4 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 3.7 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=20.4|p95=28|worst=42|errs=0
ZEDQA hs2 shot hell_4k_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=28.0|p95=37|worst=48|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_4k_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=34.6|p95=46|worst=71|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1003|avgMs=31.8|p95=48|worst=179|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=24.7|p95=33|worst=45|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_4k_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=20.4|loot=28.0|equip=34.6|walk=31.8|game=24.7|windows=7.7|live=250
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 5. hell_s3.lua (`ZEDQA hs3`) - PASS, 122 s

- go 43094 at 11:22:39

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=92 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 3840x2160
[ZeD.QA] run #5 ok=true
ZEDQA hs3 live zombies in the loaded cells: 500
ZEDQA hs3 staged step 3 (worst) in 7.5 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=35.8|p95=47|worst=54|errs=0
ZEDQA hs3 shot hell_4k_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=46.2|p95=67|worst=89|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_4k_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=48.5|p95=67|worst=129|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=667|avgMs=48.0|p95=68|worst=122|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=37.4|p95=44|worst=53|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_4k_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=35.8|loot=46.2|equip=48.5|walk=48.0|game=37.4|windows=10.4|live=500
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 6. hell_nearby.lua (`ZEDQA hnb`) - PASS, 120 s

- go 43095 at 11:24:44

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=132 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hnb armed
[ZeD.QA] run #6 ok=true
ZEDQA hnb PASS Columns: no round box
ZEDQA hnb columns: 157 containers in reach, shown 31
ZEDQA hnb shot hell_4k_nb_columns.png
ZEDQA hnb SPIKE|columns-still|at=472|ms=199|since=-
ZEDQA hnb SPIKES|columns-still|1 over 100 ms
ZEDQA hnb FRAME|nb|columns-still|frames=300|avgMs=42.8|p95=61|worst=199|errs=0
ZEDQA hnb SPIKES|columns-walk|0 over 100 ms
ZEDQA hnb FRAME|nb|columns-walk|frames=691|avgMs=46.1|p95=64|worst=97|errs=0
ZEDQA hnb one list: 157 places, 3386 things
ZEDQA hnb PASS the one list is shown in the hellscape
ZEDQA hnb shot hell_4k_nb_onelist.png
ZEDQA hnb SLOW|WW.list.prerender|ms=103|at=361
ZEDQA hnb SLOW|WW.list.prerender|ms=112|at=863
ZEDQA hnb SLOW|WW.list.prerender|ms=98|at=1397
ZEDQA hnb SLOW|WW.list.prerender|ms=113|at=1945
ZEDQA hnb SLOW|WW.list.prerender|ms=102|at=2439
ZEDQA hnb SLOW|WW.list.prerender|ms=112|at=2946
ZEDQA hnb SLOW|WW.list.prerender|ms=104|at=3476
ZEDQA hnb SLOW|WW.list.prerender|ms=127|at=4035
ZEDQA hnb SLOW|WW.list.prerender|ms=122|at=4559
ZEDQA hnb SLOW|WW.list.prerender|ms=102|at=5083
ZEDQA hnb SLOW|WW.list.prerender|ms=101|at=5615
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=6144
ZEDQA hnb SLOW|WW.list.prerender|ms=102|at=6687
ZEDQA hnb SLOW|WW.list.prerender|ms=100|at=7197
ZEDQA hnb SLOW|WW.list.prerender|ms=96|at=7722
ZEDQA hnb SLOW|WW.list.prerender|ms=100|at=8263
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=8762
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=9294
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=9794
ZEDQA hnb SLOW|WW.list.prerender|ms=96|at=10332
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=10846
ZEDQA hnb SLOW|WW.list.prerender|ms=96|at=11379
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=11892
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=12415
ZEDQA hnb SLOW|WW.list.prerender|ms=100|at=12940
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=13461
ZEDQA hnb SLOW|WW.list.prerender|ms=101|at=13986
ZEDQA hnb SLOW|WW.list.prerender|ms=98|at=14524
ZEDQA hnb SLOW|WW.list.prerender|ms=95|at=15052
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=15560
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=16086
ZEDQA hnb SLOW|WW.list.prerender|ms=96|at=16589
ZEDQA hnb SLOW|WW.list.prerender|ms=98|at=17129
ZEDQA hnb SLOW|WW.list.prerender|ms=101|at=17661
ZEDQA hnb SPIKE|onelist-still|at=300|ms=166|since=-
ZEDQA hnb SPIKE|onelist-still|at=803|ms=173|since=503
ZEDQA hnb SPIKE|onelist-still|at=1338|ms=159|since=535
ZEDQA hnb SPIKE|onelist-still|at=1863|ms=196|since=525
ZEDQA hnb SPIKE|onelist-still|at=2375|ms=169|since=512
ZEDQA hnb SPIKE|onelist-still|at=2885|ms=176|since=510
ZEDQA hnb SPIKE|onelist-still|at=3412|ms=172|since=527
ZEDQA hnb SPIKE|onelist-still|at=3958|ms=207|since=546
ZEDQA hnb SPIKE|onelist-still|at=4500|ms=185|since=542
ZEDQA hnb SPIKE|onelist-still|at=5006|ms=181|since=506
ZEDQA hnb SPIKE|onelist-still|at=5551|ms=168|since=545
ZEDQA hnb SPIKE|onelist-still|at=6087|ms=158|since=536
ZEDQA hnb SPIKE|onelist-still|at=6625|ms=166|since=538
ZEDQA hnb SPIKE|onelist-still|at=7139|ms=162|since=514
ZEDQA hnb SPIKE|onelist-still|at=7666|ms=156|since=527
ZEDQA hnb SPIKE|onelist-still|at=8203|ms=162|since=537
ZEDQA hnb SPIKE|onelist-still|at=8706|ms=157|since=503
ZEDQA hnb SPIKE|onelist-still|at=9235|ms=157|since=529
ZEDQA hnb SPIKE|onelist-still|at=9734|ms=160|since=499
ZEDQA hnb SPIKE|onelist-still|at=10275|ms=156|since=541
ZEDQA hnb SPIKE|onelist-still|at=10793|ms=154|since=518
ZEDQA hnb SPIKE|onelist-still|at=11321|ms=156|since=528
ZEDQA hnb SPIKE|onelist-still|at=11838|ms=155|since=517
ZEDQA hnb SPIKE|onelist-still|at=12356|ms=159|since=518
ZEDQA hnb SPIKE|onelist-still|at=12882|ms=161|since=526
ZEDQA hnb SPIKE|onelist-still|at=13400|ms=162|since=518
ZEDQA hnb SPIKE|onelist-still|at=13924|ms=165|since=524
ZEDQA hnb SPIKE|onelist-still|at=14462|ms=163|since=538
ZEDQA hnb SPIKE|onelist-still|at=14997|ms=153|since=535
ZEDQA hnb SPIKE|onelist-still|at=15499|ms=160|since=502
ZEDQA hnb SPIKE|onelist-still|at=16031|ms=153|since=532
ZEDQA hnb SPIKE|onelist-still|at=16531|ms=158|since=500
ZEDQA hnb SPIKE|onelist-still|at=17071|ms=158|since=540
ZEDQA hnb SPIKE|onelist-still|at=17601|ms=163|since=530
ZEDQA hnb SPIKES|onelist-still|34 over 100 ms
ZEDQA hnb FRAME|nb|onelist-still|frames=300|avgMs=59.1|p95=162|worst=207|errs=0
ZEDQA hnb SLOW|WW.list.prerender|ms=100|at=333
ZEDQA hnb SLOW|WW.list.prerender|ms=97|at=863
ZEDQA hnb SLOW|WW.list.prerender|ms=99|at=1379
ZEDQA hnb SPIKE|onelist-walk|at=273|ms=161|since=-
ZEDQA hnb SPIKE|onelist-walk|at=434|ms=102|since=161
ZEDQA hnb SPIKE|onelist-walk|at=813|ms=150|since=379
ZEDQA hnb SPIKE|onelist-walk|at=1310|ms=171|since=497
ZEDQA hnb SPIKE|onelist-walk|at=2610|ms=161|since=1300
ZEDQA hnb SPIKES|onelist-walk|5 over 100 ms
ZEDQA hnb FRAME|nb|onelist-walk|frames=672|avgMs=47.6|p95=67|worst=171|errs=0
ZEDQA hnb SHARE|nb|columns still 42.8 walk 46.1|onelist still 59.1 walk 47.6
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
