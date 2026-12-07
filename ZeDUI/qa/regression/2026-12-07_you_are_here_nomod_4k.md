# ZeD-UI regression - 2026-12-07 15:00 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 15:00:39 |
| Finished | 2026-12-07 15:02:59 (2 min 19 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\yah_manifest.txt (2 scripts) |
| Result | **2/2 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42543 to 42546 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42545, 42546)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | yah_check.lua | yah | PASS | 32 | zqa_yah_2_drawer_nomod.png, zqa_yah_2_drawer_key_nomod.png, zqa_yah_2_drawer_paper_nomod.png, zqa_yah_2_unfolded_key_nomod.png |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 42543 at 15:01:58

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

### 2. yah_check.lua (`ZEDQA yah`) - PASS, 32 s

- go 42544 at 15:02:02
- screenshots: zqa_yah_2_drawer_nomod.png, zqa_yah_2_drawer_key_nomod.png, zqa_yah_2_drawer_paper_nomod.png, zqa_yah_2_unfolded_key_nomod.png

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #2 ok=true
ZEDQA yah NOTE the mod not loaded
ZEDQA yah PASS 1 without the mod: no pencil hook
ZEDQA yah PASS 1 without the mod: ZeD's support not loaded
ZEDQA yah PASS 2 the World window's Maps tab
ZEDQA yah PASS 2 the drawer's map is there
ZEDQA yah PASS 2 without the mod: the drawer's style is Survey, Color or Paper (survey)
ZEDQA yah PASS 2 without the mod: the Survey / Color / Paper choice is there (3 style zones, paper picture true)
ZEDQA yah NOTE without the mod, street names at 14 / 16: true / true
ZEDQA yah PASS 2 without the mod: the key panel shows
ZEDQA yah PASS 2 without the mod: Paper's key has Show survey
ZEDQA yah PASS 2 without the mod: the style back as found (survey)
ZEDQA yah PASS 6 drawer: a real mouse drag pans the map (moved 469 squares, driver ok)
ZEDQA yah PASS 6 drawer: the pad's cursor pushed at the edge pans the map (focus nil, moved 2768 squares)
ZEDQA yah PASS 6 drawer: the pad's trigger zooms (16.00 to 16.50)
ZEDQA yah FRAMES drawer nomod zoom 12: 149 frames panning, average 17.9 ms (56 FPS), worst 68 ms, over 33 ms 2, over 50 ms 2
ZEDQA yah FRAMES drawer nomod zoom 15: 149 frames panning, average 17.6 ms (57 FPS), worst 30 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES drawer nomod zoom 18: 149 frames panning, average 16.2 ms (62 FPS), worst 24 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah PASS 2 the unfolded map is there
ZEDQA yah PASS 2 without the mod: unfolded, not pencil (survey)
ZEDQA yah PASS 6 unfolded: a real mouse drag pans the map (moved 146 squares, driver ok)
ZEDQA yah PASS 6 unfolded: the pad's cursor pushed at the edge pans the map (focus table 0x1362134556{ x=0, y=65, w=2764, h=1470, id=map:canvas:cursor, isCanvasCursor=true, mapWin=ZeD_Window 0x1042491142, extraPrompts=table 0x76912043, onFocus=closure 0x397703748, onActivate=closure 0x214340392, onContextMenu=closure 0x1502868682, onCancel=closure 0x1904413342, promptB=Fold }, moved 458 squares)
ZEDQA yah PASS 6 unfolded: the pad's trigger zooms (16.00 to 16.50)
ZEDQA yah FRAMES unfolded nomod zoom 12: 149 frames panning, average 18.8 ms (53 FPS), worst 27 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded nomod zoom 15: 149 frames panning, average 19.0 ms (53 FPS), worst 27 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded nomod zoom 18: 149 frames panning, average 17.8 ms (56 FPS), worst 26 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah FRAMES unfolded nomod zoom 20: 149 frames panning, average 17.4 ms (57 FPS), worst 28 ms, over 33 ms 0, over 50 ms 0
ZEDQA yah NOTE put back: 0 things, the position, the sandbox values
ZEDQA yah PASS no Lua error over the whole run (0)
ZEDQA yah RESULT PASS
ZEDQA yah DONE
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
