# ZeD-UI regression - 2026-12-07 14:35 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 14:35:27 |
| Finished | 2026-12-07 14:37:31 (2 min 4 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\wt_first_only.txt (4 scripts) |
| Result | **4/4 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42523 to 42528 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42527, 42528)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | wt_kit.lua | wtk | PASS | 1 |  |  |
| 3 | wt_first.lua | wfo | PASS | 1 |  |  |
| 4 | wt_prof.lua | wtf | PASS | 11 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 42523 at 14:36:42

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
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. wt_kit.lua (`ZEDQA wtk`) - PASS, 1 s

- go 42524 at 14:36:46

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtk ready: WT.run(world, tag, last); the driver's files zedqa_wt_req.txt and zedqa_wt_ack.txt
[ZeD.QA] run #2 ok=true
ZEDQA wtk VERDICT PASS 1
ZEDQA wtk DONE
```

### 3. wt_first.lua (`ZEDQA wfo`) - PASS, 1 s

- go 42525 at 14:36:51

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA wfo PASS wt_prof set to the right-click menu, 3 tries each
ZEDQA wfo DONE
```

### 4. wt_prof.lua (`ZEDQA wtf`) - PASS, 11 s

- go 42526 at 14:36:55

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtf the Context menu setting was 2 (1 the icon strip, 2 the List)
ZEDQA wtf window timings in the plain world, 3840x2160; asking the driver
[ZeD.QA] run #4 ok=true
ZEDQA wtf PASS the driver answers: ok driver pid 10536
ZEDQA wtf part zed: 3 steps
ZEDQA wtf WT|plain|zed|walk_menu_r1|react=97|frames=4|settle=112|idle=16.7|avg=17.6|worst=44|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r1|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=27/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=2/1 b_menu_prerender1=2/1 b_menu_render1=0/1 c_list_prerender1=1/1 c_list_render1=0/1
ZEDQA wtf WT|plain|zed|walk_menu_r2|react=100|frames=5|settle=116|idle=16.6|avg=16.7|worst=31|slow=0|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r2|b_menu_prerender1=0/1 b_menu_render1=0/1 c_list_prerender1=0/1 c_list_render1=0/1 d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=15/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=1/1
ZEDQA wtf WT|plain|zed|walk_menu_r3|react=89|frames=4|settle=101|idle=16.6|avg=17.5|worst=38|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r3|b_menu_prerender1=0/1 b_menu_render1=0/1 c_list_prerender1=1/1 c_list_render1=0/1 d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=16/1 b_addDefault=1/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=1/1
ZEDQA wtf part game: 3 steps
ZEDQA wtf WT|plain|game|walk_menu_r1|react=102|frames=5|settle=112|idle=16.7|avg=16.7|worst=35|slow=1|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r1|b_menu_prerender1=0/2 b_menu_render1=0/2 c_list_prerender1=0/1 c_list_render1=0/1 d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=18/1 b_addDefault=0/77
ZEDQA wtf WT|plain|game|walk_menu_r2|react=100|frames=5|settle=112|idle=16.7|avg=16.7|worst=34|slow=1|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r2|b_addDefault=0/81 b_menu_prerender1=2/2 b_menu_render1=0/2 d_worldPress=0/1 a_fill_appliances=1/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=18/1
ZEDQA wtf WT|plain|game|walk_menu_r3|react=97|frames=5|settle=97|idle=16.7|avg=16.6|worst=30|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r3|b_addDefault=0/80 b_menu_prerender1=0/2 b_menu_render1=1/2 d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=17/1
ZEDQA wtf 6 lines, 0 inputs the game never saw, 0 the driver could not do, 0 new Lua errors
ZEDQA wtf VERDICT PASS 1
ZEDQA wtf DONE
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
