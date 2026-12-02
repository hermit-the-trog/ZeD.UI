# ZeD-UI regression - 2026-12-01 23:58 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-01 23:58:36 |
| Finished | 2026-12-02 00:00:41 (2 min 4 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\tiyl_respawn_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39710 to 39714 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39713, 39714)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (5 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | tiyl_respawn.lua | tiylr | PASS | 15 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 4 s

- go 39710 at 23:59:51

```text
[ZeD.QA] state #1 speed=1 paused=false player=910,13039 grid=15 inCar=false vehicles=28 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 910,13039,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 39711 at 23:59:59

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. tiyl_respawn.lua (`ZEDQA tiylr`) - PASS, 15 s

- go 39712 at 00:00:03

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA tiylr PASS the game is the throwaway copy with the mod and ZeD (the character will die) | ZeD-Shots-TiylZed
ZEDQA tiylr PASS ZeD's respawn and its This Is Your Life pages are loaded
ZEDQA tiylr the character dies
ZEDQA tiylr PASS the death screen came up
ZEDQA tiylr PASS Restart ran without an error
ZEDQA tiylr PASS Restart: ZeD's respawn desk with the town list | spawn
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_towns
ZEDQA tiylr shot tiylr_deck_01_respawn_towns (view spawn)
ZEDQA tiylr PASS respawn: the mod's town opens the board, full screen | tiyl
ZEDQA tiylr PASS respawn: the board covers the screen | 0,0 1280x800
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_board
ZEDQA tiylr shot tiylr_deck_02_respawn_board (view tiyl)
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_card
ZEDQA tiylr shot tiylr_deck_03_respawn_card (view tiyl)
ZEDQA tiylr PASS respawn: This is your life takes the hometown | nil
ZEDQA tiylr after This is your life: view tiylJobs, hometown riverside
ZEDQA tiylr PASS respawn: a postcard goes on to the jobs | tiylJobs
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_jobs
ZEDQA tiylr shot tiylr_deck_04_respawn_jobs (view tiylJobs)
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_clipping
ZEDQA tiylr shot tiylr_deck_05_respawn_clipping (view tiylJobs)
ZEDQA tiylr PASS respawn: Accept, the trait form | tiylTraits
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_traits
ZEDQA tiylr shot tiylr_deck_06_respawn_traits (view tiylTraits)
ZEDQA tiylr PASS respawn: Approve and continue, the ID record | tiylLooks
ZEDQA tiylr PASS respawn: the 3D figure is up on the record
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_looks
ZEDQA tiylr shot tiylr_deck_07_respawn_looks (view tiylLooks)
ZEDQA tiylr PASS respawn: Back from the record, ZeD's trait form | tiylTraits
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_back_looks
ZEDQA tiylr shot tiylr_deck_08_respawn_back_looks (view tiylTraits)
ZEDQA tiylr PASS respawn: Back from the form, the jobs | tiylJobs
ZEDQA tiylr respawn: Back from the jobs: view tiyl
ZEDQA tiylr PASS nothing of the mod's own over the desk at respawn_back_jobs
ZEDQA tiylr shot tiylr_deck_09_respawn_back_jobs (view tiyl)
ZEDQA tiylr PASS respawn: Back from the jobs, the board or the town list | tiyl
ZEDQA tiylr PASS cancel: ZeD's desk is down
ZEDQA tiylr PASS cancel: the death screen is back
ZEDQA tiylr shot tiylr_deck_10_respawn_cancel (view main)
ZEDQA tiylr PASS safe mode is on
ZEDQA tiylr PASS safe mode: Restart ran without an error
ZEDQA tiylr PASS safe mode: no ZeD desk | nil
ZEDQA tiylr PASS safe mode: the mod's own screen comes up | TIYL.OriginMapBoard
ZEDQA tiylr shot tiylr_deck_11_safe_mod_screen (view main)
ZEDQA tiylr safe mode back to 1
ZEDQA tiylr end: 30 pass, 0 fail
ZEDQA tiylr VERDICT PASS 30
ZEDQA tiylr DONE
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
