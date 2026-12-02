# ZeD-UI regression - 2026-12-01 23:11 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-01 23:11:48 |
| Finished | 2026-12-01 23:13:40 (1 min 51 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=6 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lc93_gallery_deck_zed.txt (2 scripts) |
| Result | **1/2 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 39632 to 39635 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=6 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39634, 39635)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_goto_westpoint.lua | gowp | PASS | 9 |  |  |
| 2 | gallery_lc93_deck.lua | lc93g | **FAIL** | 3 |  | 4 Java exception(s) in the log |

## Scripts

### 1. zedqa_goto_westpoint.lua (`ZEDQA gowp`) - PASS, 9 s

- go 39632 at 23:13:01

```text
[ZeD.QA] run #1 ok=true
ZEDQA gowp PASS the character is in the West Point kitchen | 12029,7084
ZEDQA gowp VERDICT PASS 1
ZEDQA gowp DONE
```

### 2. gallery_lc93_deck.lua (`ZEDQA lc93g`) - FAIL, 3 s

- go 39633 at 23:13:14
- 4 Java exception(s) in the log

```text
[ZeD.QA] run #2 ok=true
ERROR: General f:1800> Lua((MOD:Trail Markers)).readMarker> Exception thrown
    se.krka.kahlua.vm.KahluaException: could not load marker 15: no coordinates at BaseLib.error(BaseLib.java:307).
    Lua((MOD:Trail Markers)).readMarker(TrailMarkers.lua:8)
    Lua((MOD:Trail Markers)).onTick(TrailMarkers.lua:16)
ERROR: General f:1800 at KahluaThread.flushErrorMessage > -------------------------------------------------------------
    attempted index: minutes of non-table: null
ERROR: General f:1800> Lua((MOD:Camp Stove Plus)).fuelOf> Exception thrown
    java.lang.RuntimeException: attempted index: minutes of non-table: null at KahluaThread.tableget(KahluaThread.java:1417).
    Lua((MOD:Camp Stove Plus)).fuelOf(CampStove.lua:6)
    Lua((MOD:Camp Stove Plus)).onTick(CampStove.lua:14)
ERROR: General f:1801> Lua((MOD:Trail Markers)).readMarker> Exception thrown
    se.krka.kahlua.vm.KahluaException: could not load marker 15: no coordinates at BaseLib.error(BaseLib.java:307).
    Lua((MOD:Trail Markers)).readMarker(TrailMarkers.lua:8)
    Lua((MOD:Trail Markers)).onTick(TrailMarkers.lua:16)
ERROR: General f:1802> Lua((MOD:Trail Markers)).readMarker> Exception thrown
    se.krka.kahlua.vm.KahluaException: could not load marker 15: no coordinates at BaseLib.error(BaseLib.java:307).
    Lua((MOD:Trail Markers)).readMarker(TrailMarkers.lua:8)
    Lua((MOD:Trail Markers)).onTick(TrailMarkers.lua:16)
ZEDQA lc93g NOTE open true, window 675x360
ZEDQA lc93g NOTE rows shown 10 of 10, errors 2
ZEDQA lc93g NOTE row ran | Console | | > print("Kentucky time: " .. getGameTime():getHour() .. ":00") | x1
ZEDQA lc93g NOTE row print | Trail Markers | | [Trail Markers] loaded 14 markers from the save | x1
ZEDQA lc93g NOTE row print | Trail Markers | | [Trail Markers] map layer ready: 3 routes, 14 markers | x1
ZEDQA lc93g NOTE row print | Camp Stove Plus | | [Camp Stove Plus] loaded 12 fuels, 4 stoves | x1
ZEDQA lc93g NOTE row print | Camp Stove Plus | | [Camp Stove Plus] stove at 10612,9411 lit for 45 minutes | x1
ZEDQA lc93g NOTE row print | Radio Logbook | | [Radio Logbook] 3 stations logged today | x1
ZEDQA lc93g NOTE row print | Radio Logbook | | [Radio Logbook] new entry: 91.2 MHz, Automated Emergency Broadcast | x1
ZEDQA lc93g NOTE row print | Game | | Kentucky time: 11:00 | x1
ZEDQA lc93g NOTE row error | Trail Markers | TrailMarkers.lua:8 | could not load marker 15: no coordinates | x3
ZEDQA lc93g NOTE row error | Camp Stove Plus | CampStove.lua:6 | attempted index: minutes of non-table: null | x1
ZEDQA lc93g shot shot6_deck
ZEDQA lc93g DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    2x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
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
