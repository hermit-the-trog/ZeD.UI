# ZeD-UI regression - 2026-12-06 22:03 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-06 22:03:13 |
| Finished | 2026-12-06 22:05:28 (2 min 15 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.23 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\respawn_traits_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42294 to 42298 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42297, 42298)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | respawn_traits.lua | rspt | PASS | 18 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 42294 at 22:04:32

```text
[ZeD.QA] state #1 speed=1 paused=false player=910,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 910,13039,0 to the drag strip
ZEDQA pre clock 18.16 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.23 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 42295 at 22:04:40

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. respawn_traits.lua (`ZEDQA rspt`) - PASS, 18 s

- go 42296 at 22:04:45

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA rspt PASS the game is the throwaway copy (the character will die) | ZeD-Shots-Respawn
ZEDQA rspt PASS ZeD's respawn desk and the traits window are loaded
ZEDQA rspt the character dies
ZEDQA rspt PASS the death screen came up
ZEDQA rspt PASS Restart ran without an error
ZEDQA rspt PASS Restart: ZeD's respawn desk (the town list or, with one place to start, traits) | traits
ZEDQA rspt Restart landed on traits
ZEDQA rspt shot rspt_4k_01_restart (view traits)
ZEDQA rspt PASS Next: the occupation and traits window on the desk | traits
ZEDQA rspt PASS the traits window is all on the screen | 995,303 1850x1356 on 3840x2160
ZEDQA rspt PASS the game's occupations and traits are there | 25 occupations, 81 traits
ZEDQA rspt PASS it is the desk's traitsWin
ZEDQA rspt points at the start 8, occupation unemployed
ZEDQA rspt shot rspt_4k_02_traits (view traits)
ZEDQA rspt PASS an occupation picked in the window is the game's pick | lumberjack
ZEDQA rspt points with Lumberjack 0
ZEDQA rspt shot rspt_4k_03_lumberjack (view traits)
ZEDQA rspt PASS a trait taken in the window is on the game's list | Sunday Driver (-1), 1 to 2
ZEDQA rspt PASS the points go down by its cost | 0 to 1
ZEDQA rspt shot rspt_4k_04_trait_taken (view traits)
ZEDQA rspt PASS giving it back puts the list and the points back | 1, 0
ZEDQA rspt PASS Random: an occupation and traits with the points not below zero | smither, 1
ZEDQA rspt Random picked row 2 (smither), occupation column scroll 0
ZEDQA rspt shot rspt_4k_05_random (view traits)
ZEDQA rspt PASS Back from traits: the death screen, the desk down | main, desk nil
ZEDQA rspt shot rspt_4k_06_back_from_traits (view main)
ZEDQA rspt PASS Restart again ran without an error
ZEDQA rspt PASS again: the traits window on the desk | traits
ZEDQA rspt PASS the points allow Next | 8
ZEDQA rspt PASS Next from traits: the looks window | looks
ZEDQA rspt shot rspt_4k_07_looks (view looks)
ZEDQA rspt PASS Back from looks: the traits window | traits
ZEDQA rspt PASS the traits window is all on the screen again | 995,303 1850x1356 on 3840x2160
ZEDQA rspt shot rspt_4k_08_back_to_traits (view traits)
ZEDQA rspt PASS Next again: the looks window | looks
ZEDQA rspt Play
ZEDQA rspt PASS Play: the desk is down and a new character is in the world | IsoPlayer{ Name:null, ID:87 }, desk nil
ZEDQA rspt the new character's occupation: unemployed
ZEDQA rspt shot rspt_4k_09_new_character (view main)
ZEDQA rspt end: 23 pass, 0 fail
ZEDQA rspt VERDICT PASS 23
ZEDQA rspt DONE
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
