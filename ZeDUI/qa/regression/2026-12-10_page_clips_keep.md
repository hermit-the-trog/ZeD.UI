# ZeD-UI regression - 2026-12-10 12:19 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-10 12:19:49 |
| Finished | 2026-12-10 12:22:10 (2 min 21 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC4 07fd1381b1 |
| Mod version | 1.2 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\gallery_clicks_keep.txt (9 scripts) |
| Result | **9/9 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43320 to 43328 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- -KeepOpen: the game was left running
- -KeepOpen: options.ini still has the run's fontSize=3 and its volumes at 0 (Lua/zedqa_volumes_was.txt holds the director's)
- -KeepOpen: ZeD settings are still the test's; the director's file is %USERPROFILE%\Zomboid\Lua\zedqa_modoptions_keep.ini

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | gallery_v2_world.lua | wld | PASS | 10 |  |  |
| 3 | gallery_v2_tidy.lua | tdy | PASS | 1 |  |  |
| 4 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 5 | gallery_b11_look.lua | g14l | PASS | 1 |  |  |
| 6 | gallery_daylight.lua | day | PASS | 2 |  |  |
| 7 | gallery_b10_glasses.lua | gls | PASS | 1 |  |  |
| 8 | gallery_hidecon.lua | hcn | PASS | 1 |  |  |
| 9 | gallery_unload.lua | unl | PASS | 1 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 43320 at 12:21:16

```text
[ZeD.QA] state #1 speed=1 paused=false player=12064,7131 grid=19 inCar=false vehicles=4 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 12064,7131,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ERROR: General f:213 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.2 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. gallery_v2_world.lua (`ZEDQA wld`) - PASS, 10 s

- go 43321 at 12:21:26

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wld weather: 3 climate values (fog, rain, cloud) held at 0
ZEDQA wld zoom levels: down to 0.125 (now 1.00)
ZEDQA wld map: West Point visited (11000-12700 x 6300-7600), the country round it known
ZEDQA wld seen: 8472 squares round 925,13040
ZEDQA wld buildings within 45 squares marked explored: 2
ZEDQA wld invisible, God mode and zombies don't attack: on
[ZeD.QA] run #2 ok=true
ZEDQA wld look round from 925,13040: 0 lookouts up high, 0 rooms, 17 spots in all
ZEDQA wld seen: 8725 squares round 935,13040
ZEDQA wld seen: 8566 squares round 932,13047
ZEDQA wld seen: 8570 squares round 925,13050
ZEDQA wld seen: 9148 squares round 918,13047
ZEDQA wld seen: 9606 squares round 915,13040
ZEDQA wld seen: 9095 squares round 918,13033
ZEDQA wld zombies at Jon's elbow taken away: 1
ZEDQA wld seen: 8451 squares round 925,13030
ZEDQA wld seen: 8512 squares round 932,13033
ZEDQA wld zombies at Jon's elbow taken away: 1
ZEDQA wld seen: 8842 squares round 943,13040
ZEDQA wld seen: 8961 squares round 938,13053
ZEDQA wld seen: 8565 squares round 925,13058
ZEDQA wld seen: 9859 squares round 912,13053
ZEDQA wld seen: 9750 squares round 907,13040
ZEDQA wld seen: 9743 squares round 912,13027
ZEDQA wld seen: 8445 squares round 925,13022
ZEDQA wld seen: 8845 squares round 938,13027
ZEDQA wld seen: 8472 squares round 925,13040
ZEDQA wld zombies at Jon's elbow taken away: 1
ZEDQA wld look round: done, back on his spot
ZEDQA wld DONE
```

### 3. gallery_v2_tidy.lua (`ZEDQA tdy`) - PASS, 1 s

- go 43322 at 12:21:40

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA tdy defined
[ZeD.QA] run #3 ok=true
ZEDQA tdy DONE
```

### 4. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 43323 at 12:21:44

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #4 ok=true
ZEDQA pnw DONE
```

### 5. gallery_b11_look.lua (`ZEDQA g14l`) - PASS, 1 s

- go 43324 at 12:21:48

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA g14l desk menu bar: Debug left out true
ZEDQA g14l position readout and cheat lines off true
ZEDQA g14l left-edge column hidden true
ZEDQA g14l look dark teal small | GAL_LOOK dark teal, GAL_STILL 20
[ZeD.QA] run #5 ok=true
ZEDQA g14l DONE
```

### 6. gallery_daylight.lua (`ZEDQA day`) - PASS, 2 s

- go 43325 at 12:21:52

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA day time 9.18 -> 11.00
[ZeD.QA] run #6 ok=true
ZEDQA day DONE
```

### 7. gallery_b10_glasses.lua (`ZEDQA gls`) - PASS, 1 s

- go 43326 at 12:21:57

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA gls short sighted false, prescription glasses off
[ZeD.QA] run #7 ok=true
ZEDQA gls DONE
```

### 8. gallery_hidecon.lua (`ZEDQA hcn`) - PASS, 1 s

- go 43327 at 12:22:01

```text
[ZeD.QA] state #8 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hcn the debug console kept hidden
[ZeD.QA] run #8 ok=true
ZEDQA hcn DONE
```

### 9. gallery_unload.lua (`ZEDQA unl`) - PASS, 1 s

- go 43328 at 12:22:05

```text
[ZeD.QA] state #9 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
[ZeD.QA] windows reset (R)
ZEDQA unl before: 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl the load 1.4 kg is within the carry limit 12 kg: nothing taken out
ZEDQA unl after: 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl pointer parked at 3837,1080 and hidden
[ZeD.QA] run #9 ok=true
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl DONE
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0   (x3)
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    1x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    1x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
```
