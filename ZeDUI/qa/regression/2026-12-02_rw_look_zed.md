# ZeD-UI regression - 2026-12-02 19:10 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 19:10:29 |
| Finished | 2026-12-02 19:12:52 (2 min 22 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rw_look_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40018 to 40022 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40021, 40022)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rw_look.lua | rwl | PASS | 35 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 40018 at 19:11:45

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

- go 40019 at 19:11:50

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rw_look.lua (`ZEDQA rwl`) - PASS, 35 s

- go 40020 at 19:11:54

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rwl start (32 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rwl PASS the game is a throwaway copy with the mods | ZeD-Shots-RwZed, ZeD true
ZEDQA rwl PASS Roadworthy is loaded
ZEDQA rwl PASS Vehicle Kit Library is loaded
ZEDQA rwl PASS Roadworthy's options page is registered | RDO
ZEDQA rwl PASS a ModernCar spawned beside the character
ZEDQA rwl PASS the character sits in the driver's seat
ZEDQA rwl PASS the engine runs | tries 1
ZEDQA rwl 1. the dash: strip shown false, visible true, at 1893,2001 size 54x34; game dashboard visible false at 1644,2039
ZEDQA rwl shot rwlz_01_dash_running
ZEDQA rwl 2. the tips box asked for: true, shown true
ZEDQA rwl PASS Roadworthy's tip is taken | true
ZEDQA rwl PASS a line under Roadworthy in Messages | You're in neutral (N), the engine isn't driving the wheels. Shift into 1st with C
ZEDQA rwl PASS ZeD's balloon shows the tip
ZEDQA rwl 2. the balloon: source Roadworthy, head Roadworthy, text You're in neutral (N), the engine isn't driving the wheels. Shift into 1st with C
ZEDQA rwl PASS the balloon's head is its source, so its body is the text alone | Roadworthy
ZEDQA rwl PASS the tip's two sentences are apart (a full stop after the first) | You're in neutral (N), the engine isn't driving the wheels. Shift into 1st with C
ZEDQA rwl PASS the same tip again inside 30 s is held back (the mod's cooldown) | false
ZEDQA rwl the tips box: none
ZEDQA rwl PASS the mod's own box stays hidden with ZeD | none
ZEDQA rwl shot rwlz_02_tips_box
ZEDQA rwl 3. the wheel in the seat: 12 slices: Switch Seat [vehicle_changeseats] | Shut off [vehicle_ignitionOFF] | Turn Headlights on [vehicle_lightsON] | Turn AC/Heater on [vehicle_temperatureHOT] | Horn [vehicle_horn] | Device Options [vehicle_speakersON] | Open Window [vehicle_windowOPEN] | Unlock all doors [vehicle_lockdoors] | Vehicle Mechanics [vehicle_repair] | Not tired enough to sleep. [vehicle_sleep] | Exit Vehicle [vehicle_exit] | Fasten seat belt [%USERPROFILE%\Zomboid\mods\RealisticDrivingOverhaul\42\media\ui\RDO\RDO_belt_fasten.png]
ZEDQA rwl PASS the wheel has Roadworthy's seat belt slice
ZEDQA rwl shot rwlz_03_wheel_in_seat
ZEDQA rwl PASS the seat belt fastens
ZEDQA rwl 4. after the belt: strip shown false, visible true, at 1893,2001 size 54x34; game dashboard visible false at 1644,2039
ZEDQA rwl shot rwlz_04_belt_fastened
ZEDQA rwl PASS Mechanics opens
ZEDQA rwl PASS the Mechanics window is up | 5 s
ZEDQA rwl PASS ZeD's plugs row takes Roadworthy's name | Spark plugs
ZEDQA rwl PASS ZeD's gas tank row names the fuel | Gas Tank (Gasoline)
ZEDQA rwl 5. the plugs part's own name (what a list shows without Roadworthy's rename): Spark or glow plugs; Roadworthy's name: Spark plugs
ZEDQA rwl shot rwlz_05_mechanics
ZEDQA rwl PASS the radiator is picked in Mechanics
ZEDQA rwl 5. the radiator holds 8 of 8
ZEDQA rwl shot rwlz_06_mechanics_radiator
ZEDQA rwl shot rwlz_07_mechanics_gastank
ZEDQA rwl PASS the Engine part menu is asked for
ZEDQA rwl 6. Engine part menu: 4 rows: DBG: ISVehicleMechanics.cheat=true | Add engine oil | Drain engine oil | Part Info
ZEDQA rwl shot rwlz_08_part_menu_Engine
ZEDQA rwl PASS the RDO_Radiator part menu is asked for
ZEDQA rwl 6. RDO_Radiator part menu: 6 rows: DBG: ISVehicleMechanics.cheat=true | Uninstall | Add coolant or water | Drain coolant | Repair | Part Info
ZEDQA rwl shot rwlz_09_part_menu_RDO_Radiator
ZEDQA rwl PASS the GasTank part menu is asked for
ZEDQA rwl 6. GasTank part menu: 4 rows: DBG: ISVehicleMechanics.cheat=true | Uninstall | Drain fuel tank | Part Info
ZEDQA rwl shot rwlz_10_part_menu_GasTank
ZEDQA rwl PASS the car's right-click menu is asked for
ZEDQA rwl 7. the car's right-click menu: 4 rows: Drain fuel tank | Vehicle | Enter Vehicle | Vehicle Mechanics
ZEDQA rwl shot rwlz_11_car_right_click
ZEDQA rwl the car and its key taken away
ZEDQA rwl end: 25 pass, 0 fail
ZEDQA rwl VERDICT PASS 25
ZEDQA rwl DONE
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
