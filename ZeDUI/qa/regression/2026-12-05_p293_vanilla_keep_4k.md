# ZeD-UI regression - 2026-12-05 19:44 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-05 19:44:37 |
| Finished | 2026-12-05 19:45:44 (1 min 7 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=6 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.21 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\mp_keep.txt (1 scripts) |
| Result | **1/1 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 41790 to 41790 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: the director's file was still kept aside from an earlier -KeepOpen run; kept as it was
- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=6 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- -KeepOpen: the game was left running
- -KeepOpen: options.ini still has the run's fontSize=6
- -KeepOpen: ZeD settings are still the test's; the director's file is %USERPROFILE%\Zomboid\Lua\zedqa_modoptions_keep.ini

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | gallery_hidecon.lua | hcn | PASS | 1 |  |  |

## Scripts

### 1. gallery_hidecon.lua (`ZEDQA hcn`) - PASS, 1 s

- go 41790 at 19:45:39

```text
[ZeD.QA] FPS readout on
ZEDQA hcn the debug console kept hidden
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 38, Medium 45, Code 16; screen 3840x2160
ZEDQA hcn DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    1x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    1x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at CellLoader.DoTileObjectCreation > CellLoader> missing tile vegetation_groundcover_01_19
    1x ERROR: General f:N at CellLoader.DoTileObjectCreation > CellLoader> missing tile vegetation_groundcover_01_22
    1x ERROR: General f:N at CellLoader.DoTileObjectCreation > CellLoader> missing tile vegetation_groundcover_01_21
    1x ERROR: General f:N at CellLoader.DoTileObjectCreation > CellLoader> missing tile vegetation_groundcover_01_18
    1x ERROR: General f:N at CellLoader.DoTileObjectCreation > CellLoader> missing tile vegetation_groundcover_01_23
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
