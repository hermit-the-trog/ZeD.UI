# ZeD-UI regression - 2026-12-05 13:33 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-05 13:33:11 |
| Finished | 2026-12-05 13:35:09 (1 min 57 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.19 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\gallery_clicks_keep.txt (9 scripts) |
| Result | **9/9 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 41073 to 41081 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- -KeepOpen: the game was left running
- -KeepOpen: options.ini still has the run's fontSize=3
- -KeepOpen: ZeD settings are still the test's; the director's file is %USERPROFILE%\Zomboid\Lua\zedqa_modoptions_keep.ini

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | gallery_v2_world.lua | wld | PASS | 10 |  |  |
| 3 | gallery_v2_tidy.lua | tdy | PASS | 1 |  |  |
| 4 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 5 | gallery_b11_look.lua | g14l | PASS | 1 |  |  |
| 6 | gallery_daylight.lua | day | PASS | 2 |  |  |
| 7 | gallery_b10_glasses.lua | gls | PASS | 1 |  |  |
| 8 | gallery_hidecon.lua | hcn | PASS | 1 |  |  |
| 9 | gallery_unload.lua | unl | PASS | 1 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 41073 at 13:34:16

```text
[ZeD.QA] state #1 speed=1 paused=false player=12064,7131 grid=19 inCar=false vehicles=4 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 12064,7131,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ERROR: General f:209 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.19 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. gallery_v2_world.lua (`ZEDQA wld`) - PASS, 10 s

- go 41074 at 13:34:25

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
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
ZEDQA wld seen: 8451 squares round 925,13030
ZEDQA wld seen: 8512 squares round 932,13033
ZEDQA wld seen: 8842 squares round 943,13040
ZEDQA wld seen: 8961 squares round 938,13053
ZEDQA wld seen: 8565 squares round 925,13058
ZEDQA wld seen: 9859 squares round 912,13053
ZEDQA wld seen: 9750 squares round 907,13040
ZEDQA wld seen: 9743 squares round 912,13027
ZEDQA wld seen: 8445 squares round 925,13022
ZEDQA wld seen: 8845 squares round 938,13027
ZEDQA wld seen: 8472 squares round 925,13040
ZEDQA wld look round: done, back on his spot
ZEDQA wld DONE
```

### 3. gallery_v2_tidy.lua (`ZEDQA tdy`) - PASS, 1 s

- go 41075 at 13:34:38

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA tdy defined
[ZeD.QA] run #3 ok=true
ZEDQA tdy DONE
```

### 4. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 41076 at 13:34:43

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #4 ok=true
ZEDQA pnw DONE
```

### 5. gallery_b11_look.lua (`ZEDQA g14l`) - PASS, 1 s

- go 41077 at 13:34:47

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA g14l desk menu bar: Debug left out true
ZEDQA g14l position readout and cheat lines off true
ZEDQA g14l left-edge column hidden true
ZEDQA g14l look dark teal small | GAL_LOOK dark teal, GAL_STILL 20
[ZeD.QA] run #5 ok=true
ZEDQA g14l DONE
```

### 6. gallery_daylight.lua (`ZEDQA day`) - PASS, 2 s

- go 41078 at 13:34:51

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA day time 9.17 -> 11.00
[ZeD.QA] run #6 ok=true
ZEDQA day DONE
```

### 7. gallery_b10_glasses.lua (`ZEDQA gls`) - PASS, 1 s

- go 41079 at 13:34:56

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA gls short sighted false, prescription glasses off
[ZeD.QA] run #7 ok=true
ZEDQA gls DONE
```

### 8. gallery_hidecon.lua (`ZEDQA hcn`) - PASS, 1 s

- go 41080 at 13:35:00

```text
[ZeD.QA] state #8 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hcn the debug console kept hidden
[ZeD.QA] run #8 ok=true
ZEDQA hcn DONE
```

### 9. gallery_unload.lua (`ZEDQA unl`) - PASS, 1 s

- go 41081 at 13:35:04

```text
[ZeD.QA] state #9 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=15 missing=get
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

## Clips made on this run (QA, Dec 5 2026)

Hermit: "Some things are done with context menu. Others would be done with dragging and dropping, like just show
different ways of doing things." Five more moving pictures, built by ZeDUI/workshop/gallery/clicks/clicks_gif.py from
the raw frames in Zomboid/Screenshots/gallery_clicks/<clip>/ (nothing uploaded):

| Clip | The way shown | Length | Size |
|---|---|---|---|
| dblclick | double-click the apple: he eats it | 7.0 s | 1.42 MB |
| drag | drag the mug from the cupboard into his bag | 4.3 s | 1.35 MB |
| card | press the bread knife, then the card's Grab button | 6.3 s | 1.26 MB |
| takeall | Take all at the cupboard's foot | 5.3 s | 1.18 MB |
| belt | drag the bat from the bag onto the belt's hand: both hands | 7.0 s | 1.60 MB |

Seen while shooting (for Hermit, not yet on the punch list): while an item is dragged out of either window, that
window's drawer opens and stays blank for the whole drag, and after the drop it can stay open and blank (the bat's
card, once the bat was in his hands). It shows in the drag and belt clips. It happens whether the drawer was shut or
already showing the item's card before the drag.
