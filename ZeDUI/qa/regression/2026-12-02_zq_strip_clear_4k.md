# ZeD-UI regression - 2026-12-02 09:04 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 09:04:03 |
| Finished | 2026-12-02 09:06:05 (2 min 2 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zq_strip_clear.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39825 to 39829 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39828, 39829)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zq_strip_clear.lua | zq_strip_clear | PASS | 11 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39825 at 09:05:19

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 39826 at 09:05:25

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zq_strip_clear.lua (`ZEDQA zq_strip_clear`) - PASS, 11 s

- go 39827 at 09:05:29

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA zq_strip_clear start (12 steps)
[ZeD.QA] run #3 ok=true
ZEDQA zq_strip_clear NOTE before: 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 58 ground items
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_48 +1 attached x5 at 921,13000 921,13018 921,13072 921,13073
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_54 +1 attached x6 at 921,13001 921,13005 921,13071 921,13074
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_54 +2 attached x70 at 921,13002 921,13006 923,13009 923,13077
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_48 +2 attached x68 at 921,13003 923,13001 923,13005 923,13006
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_55 +1 attached x7 at 921,13004 921,13008 921,13075 921,13077
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_53 +1 attached x2 at 921,13007 921,13012
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_53 +2 attached x60 at 921,13009 923,13000 923,13003 923,13008
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_37 +1 attached x3 at 922,13005 930,13030 940,13008
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_55 +2 attached x61 at 923,13002 923,13004 923,13071 923,13079
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_38 +1 attached x2 at 924,13006 926,13002
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_39 +1 attached x2 at 924,13019 932,13002
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_55 +3 attached x2 at 929,13000 929,13009
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_48 +3 attached x1 at 929,13006
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_54 +3 attached x1 at 931,13009
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_32 +1 attached x1 at 932,13008
ZEDQA zq_strip_clear NOTE field floor blends_natural_01_53 +3 attached x1 at 941,13009
ZEDQA zq_strip_clear NOTE field floor blends_street_01_64 +1 attached x134 at 949,13000 949,13001 949,13002 949,13004
ZEDQA zq_strip_clear NOTE field floor blends_street_01_64 +2 attached x5 at 949,13003 949,13014 949,13024 949,13076
ZEDQA zq_strip_clear NOTE field floor blends_street_01_64 x509 at 950,13000 950,13001 950,13002 950,13003
ZEDQA zq_strip_clear NOTE field floor blends_street_01_48 +1 attached x36 at 957,13000 957,13007 957,13010 957,13015
ZEDQA zq_strip_clear NOTE field floor blends_street_01_54 +1 attached x37 at 957,13001 957,13008 957,13013 957,13014
ZEDQA zq_strip_clear NOTE field floor blends_street_01_53 +1 attached x44 at 957,13002 957,13004 957,13006 957,13009
ZEDQA zq_strip_clear NOTE field floor blends_street_01_55 +1 attached x39 at 957,13003 957,13005 957,13017 957,13019
ZEDQA zq_strip_clear NOTE field floor blends_street_01_53 +2 attached x1 at 957,13031
ZEDQA zq_strip_clear NOTE field floor blends_street_01_55 +2 attached x2 at 957,13044 958,13006
ZEDQA zq_strip_clear NOTE field floor blends_street_01_54 +2 attached x2 at 957,13079 962,13078
ZEDQA zq_strip_clear NOTE field floor blends_street_01_54 x71 at 958,13000 958,13003 958,13012 958,13015
ZEDQA zq_strip_clear NOTE field floor blends_street_01_53 x84 at 958,13001 958,13009 958,13014 958,13024
ZEDQA zq_strip_clear NOTE field floor blends_street_01_48 x85 at 958,13004 958,13007 958,13011 958,13019
ZEDQA zq_strip_clear NOTE field floor blends_street_01_55 x85 at 958,13008 958,13010 958,13013 958,13020
ZEDQA zq_strip_clear NOTE picture Zomboid/Screenshots/zq_strip_clear_before.png | the drag strip before the clearing
ZEDQA zq_strip_clear NOTE removed: 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 58 ground items
ZEDQA zq_strip_clear PASS no car left on the strip | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear PASS no dead zombie or animal left on the strip | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear PASS no live animal left on the strip (farm tests run at the farm) | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear PASS the hutch and the crafted piece beside it are gone | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear PASS no bloody square left on the strip | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear PASS no item left on the ground, beside him included | 0 cars, 0 bodies, 0 live animals, 0 hutch tiles, 0 bloody squares, 0 ground items
ZEDQA zq_strip_clear NOTE picture Zomboid/Screenshots/zq_strip_clear_after.png | the drag strip after the clearing
ZEDQA zq_strip_clear end: 6 pass, 0 fail, 0 skipped
ZEDQA zq_strip_clear VERDICT PASS 6
ZEDQA zq_strip_clear DONE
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
