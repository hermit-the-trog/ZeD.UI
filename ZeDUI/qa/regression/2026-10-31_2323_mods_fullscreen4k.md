# ZeD-UI regression - 2026-10-31 23:23 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-10-31 23:23:51 |
| Finished | 2026-10-31 23:26:15 (2 min 23 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fullScreen=true height=2160 width=3840 |
| Game build | 42.22.0 e013dbb529 |
| Mod version | 0.1.1242300k |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | C:\Users\you\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\isearch_manifest.txt (2 scripts) |
| Result | **2/2 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 17376 to 17379 |

Screenshots are in `C:/Users/you/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 17378, 17379)
- ZeD settings: the director's ModOptions.ini put back

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | zedqa_isearch.lua | is | PASS | 12 | zqa_is_zed_1_before.png, zqa_is_zed_2_zed_pick.png, zqa_is_zed_3_mid.png, zqa_is_zed_3_after.png |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 17376 at 23:25:30

```text
[ZeD.QA] windows reset (R)
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA pre DONE
```

### 2. zedqa_isearch.lua (`ZEDQA is`) - PASS, 12 s

- go 17377 at 23:25:36
- screenshots: zqa_is_zed_1_before.png, zqa_is_zed_2_zed_pick.png, zqa_is_zed_3_mid.png, zqa_is_zed_3_after.png

```text
[ZeD.QA] windows reset (R)
ZEDQA is start zed
[ZeD.QA] run #2 ok=true
ZEDQA is Immersive Searching loaded true, ZeD true, sandbox SearchAll 1
ZEDQA is bag true, things in it 6
ZEDQA is 1 before any search: searched false; vanilla pane on bag true (0 things listed); bag active false, ZeD reads false things; button true, ? icon true; queue []
ZEDQA is 2 ZeD selectContainer -> true
ZEDQA is 2 after ZeD's pick: searched false; vanilla pane on bag true (0 things listed); bag active true, ZeD reads 6 things; button true, ? icon true; queue []
ZEDQA is 3 vanilla selectContainer called
ZEDQA is 3 mid-search: searched false; vanilla pane on bag true (0 things listed); bag active true, ZeD reads 6 things; button true, ? icon true; queue [ImmersiveSearching_ISSearch]
ZEDQA is 3 after the search: searched true; vanilla pane on bag true (6 things listed); bag active true, ZeD reads 6 things; button true, ? icon false; queue []
ZEDQA is 4 handlers after search: TakeAll=true TransferAll=true
ZEDQA is bag taken away
ZEDQA is DONE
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
    2x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
