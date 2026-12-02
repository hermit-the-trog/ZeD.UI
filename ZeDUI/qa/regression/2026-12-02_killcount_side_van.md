# ZeD-UI regression - 2026-12-02 11:29 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 11:29:22 |
| Finished | 2026-12-02 11:31:13 (1 min 50 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\killcount_side_van.txt (1 scripts) |
| Result | **1/1 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39847 to 39849 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39848, 39849)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | killcount_side.lua | kcs | PASS | 11 |  |  |

## Scripts

### 1. killcount_side.lua (`ZEDQA kcs`) - PASS, 11 s

- go 39847 at 11:30:37

```text
[ZeD.QA] run #1 ok=true
ZEDQA kcs PASS the game is a throwaway copy with the mod | ZeD-Shots-KcVan, ZeD false
ZEDQA kcs PASS KillCount is loaded
ZEDQA kcs seeded: 203 kills through the mod (197 weapon, 6 vehicle), fire 4, explosion 2; game count 205
ZEDQA kcs weapon types the game doesn't know: none
ZEDQA kcs PASS the mod's Kills tab opens | Kills
ZEDQA kcs shot kcsv_01_kills_tab_folded
ZEDQA kcs every category open (10 buttons)
ZEDQA kcs window 375x924 at 1732,360
ZEDQA kcs shot kcsv_02_kills_tab_open
ZEDQA kcs PASS the mod's player picker is built from its shared table
ZEDQA kcs shot kcsv_03_kills_tab_players
ZEDQA kcs dead characters shown, picker on Bob.1
ZEDQA kcs shot kcsv_04_kills_tab_dead_player
ZEDQA kcs PASS the Info tab opens | Info
ZEDQA kcs shot kcsv_05_info_tab
ZEDQA kcs end: 5 pass, 0 fail
ZEDQA kcs VERDICT PASS 5
ZEDQA kcs DONE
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
