# ZeD-UI regression - 2026-12-10 14:51 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-10 14:51:50 |
| Finished | 2026-12-10 14:53:46 (1 min 55 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC4 07fd1381b1 |
| Mod version | 1.2 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\gallery_scenes_keep.txt (11 scripts) |
| Result | **11/11 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43830 to 43840 |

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
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | gallery_scene_nolook.lua | snl | PASS | 1 |  |  |
| 3 | gallery_v2_world.lua | wld | PASS | 1 |  |  |
| 4 | gallery_v2_tidy.lua | tdy | PASS | 1 |  |  |
| 5 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 6 | gallery_b11_look.lua | g14l | PASS | 1 |  |  |
| 7 | gallery_daylight.lua | day | PASS | 1 |  |  |
| 8 | gallery_b10_glasses.lua | gls | PASS | 1 |  |  |
| 9 | gallery_hidecon.lua | hcn | PASS | 1 |  |  |
| 10 | gallery_unload.lua | unl | PASS | 1 |  |  |
| 11 | gallery_scene_kit.lua | skt | PASS | 1 |  | late output from unl (4 line(s), not counted) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 43830 at 14:52:55

```text
[ZeD.QA] state #1 speed=1 paused=false player=12064,7131 grid=19 inCar=false vehicles=4 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 12064,7131,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ERROR: General f:260 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ERROR: General f:264 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.2 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. gallery_scene_nolook.lua (`ZEDQA snl`) - PASS, 1 s

- go 43831 at 14:53:05

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #2 ok=true
ZEDQA snl DONE
```

### 3. gallery_v2_world.lua (`ZEDQA wld`) - PASS, 1 s

- go 43832 at 14:53:09

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wld weather: 3 climate values (fog, rain, cloud) held at 0
ZEDQA wld zoom levels: down to 0.125 (now 1.00)
ZEDQA wld map: West Point visited (11000-12700 x 6300-7600), the country round it known
ZEDQA wld seen: 8472 squares round 925,13040
ZEDQA wld buildings within 45 squares marked explored: 2
ZEDQA wld invisible, God mode and zombies don't attack: on
[ZeD.QA] run #3 ok=true
ZEDQA wld the rooftop look is off for this run (GAL_NO_LOOK)
ZEDQA wld DONE
```

### 4. gallery_v2_tidy.lua (`ZEDQA tdy`) - PASS, 1 s

- go 43833 at 14:53:13

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA tdy defined
[ZeD.QA] run #4 ok=true
ZEDQA tdy DONE
```

### 5. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 43834 at 14:53:17

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #5 ok=true
ZEDQA pnw DONE
```

### 6. gallery_b11_look.lua (`ZEDQA g14l`) - PASS, 1 s

- go 43835 at 14:53:21

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA g14l desk menu bar: Debug left out true
ZEDQA g14l position readout and cheat lines off true
ZEDQA g14l left-edge column hidden true
ZEDQA g14l look dark teal small | GAL_LOOK dark teal, GAL_STILL 20
[ZeD.QA] run #6 ok=true
ZEDQA g14l DONE
```

### 7. gallery_daylight.lua (`ZEDQA day`) - PASS, 1 s

- go 43836 at 14:53:25

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA day time 9.15 -> 11.00
[ZeD.QA] run #7 ok=true
ZEDQA day DONE
```

### 8. gallery_b10_glasses.lua (`ZEDQA gls`) - PASS, 1 s

- go 43837 at 14:53:30

```text
[ZeD.QA] state #8 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA gls short sighted false, prescription glasses off
[ZeD.QA] run #8 ok=true
ZEDQA gls DONE
```

### 9. gallery_hidecon.lua (`ZEDQA hcn`) - PASS, 1 s

- go 43838 at 14:53:34

```text
[ZeD.QA] state #9 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hcn the debug console kept hidden
[ZeD.QA] run #9 ok=true
ZEDQA hcn DONE
```

### 10. gallery_unload.lua (`ZEDQA unl`) - PASS, 1 s

- go 43839 at 14:53:38

```text
[ZeD.QA] state #10 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA unl before: 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl the load 1.4 kg is within the carry limit 12 kg: nothing taken out
ZEDQA unl after: 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl pointer parked at 3837,1080 and hidden
[ZeD.QA] run #10 ok=true
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0
ZEDQA unl DONE
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0   (x3)
```

### 11. gallery_scene_kit.lua (`ZEDQA skt`) - PASS, 1 s

- go 43840 at 14:53:42
- late output from unl (4 line(s), not counted)

```text
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0   (late output from unl)
[ZeD.QA] state #11 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=20 missing=get
[ZeD.QA] windows reset (R)
ZEDQA skt ready
[ZeD.QA] run #11 ok=true
ZEDQA skt DONE
ZEDQA unl load 1.4 of 12 kg, 8 items, Heavy Load 0   (late output from unl)   (x3)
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
