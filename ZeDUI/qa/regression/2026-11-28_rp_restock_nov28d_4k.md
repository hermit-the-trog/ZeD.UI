# ZeD-UI regression - 2026-11-28 16:06 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-11-28 16:06:12 |
| Finished | 2026-11-28 16:08:11 (1 min 58 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rp_restock.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 35895 to 35899 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 35898, 35899)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rp_restock.lua | rp_restock | PASS | 3 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 35895 at 16:07:29

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre clock 17.21 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 35896 at 16:07:39

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rp_restock.lua (`ZEDQA rp_restock`) - PASS, 3 s

- go 35897 at 16:07:43

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rp_restock start (10 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rp_restock as found: at 925,13040,0, screen 3840x2160, windows open
ZEDQA rp_restock PASS a kind of thing he lacks is found
ZEDQA rp_restock open ground for the pictures: -3,-3 from where he stood
ZEDQA rp_restock PASS a crate beside him
ZEDQA rp_restock PASS a loadout asks for a Base.Screwdriver the crate holds
ZEDQA rp_restock PASS the restock starts
ZEDQA rp_restock PASS picture rp_restock_step: a restock under way: the thought bubble over his head names the thing, where it is and the count (on screen 3 frames) | line Restock / Screwdriver, Crate, 1 of 1 (nil); bubble RESTOCK / SCREWDRIVER, CRATE, 1 OF 1
ZEDQA rp_restock PICTURE Zomboid/Screenshots/rp_restock_step.png | a restock under way: the thought bubble over his head names the thing, where it is and the count
ZEDQA rp_restock PASS picture rp_restock_done: the list done: the green check over his head, the thought bubble's line gone (on screen 3 frames) | line nil / nil (nil); bubble DONE / SCREWDRIVER
ZEDQA rp_restock PICTURE Zomboid/Screenshots/rp_restock_done.png | the list done: the green check over his head, the thought bubble's line gone
ZEDQA rp_restock PASS the Base.Screwdriver came to him, then the line went
ZEDQA rp_restock PASS put back: the crate and the Base.Screwdriver are taken away | crate left false, thing kept false
ZEDQA rp_restock PASS put back: the Loadouts and Restock switches as found
ZEDQA rp_restock PASS put back: the windows as found
ZEDQA rp_restock PASS put back: he stands where he stood | 925,13040
ZEDQA rp_restock pictures: 2 in Zomboid/Screenshots: rp_restock_step.png rp_restock_done.png
ZEDQA rp_restock end: 11 pass, 0 fail, 0 skipped
ZEDQA rp_restock VERDICT PASS 11
ZEDQA rp_restock DONE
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
