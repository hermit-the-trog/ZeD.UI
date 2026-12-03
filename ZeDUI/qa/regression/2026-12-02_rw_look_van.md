# ZeD-UI regression - 2026-12-02 16:51 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 16:51:15 |
| Finished | 2026-12-02 16:53:23 (2 min 8 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rw_look_van.txt (1 scripts) |
| Result | **1/1 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39937 to 39939 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39938, 39939)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | rw_look.lua | rwl | PASS | 31 |  |  |

## Scripts

### 1. rw_look.lua (`ZEDQA rwl`) - PASS, 31 s

- go 39937 at 16:52:27

```text
ZEDQA rwl start (30 steps)
[ZeD.QA] run #1 ok=true
ZEDQA rwl PASS the game is a throwaway copy with the mods | ZeD-Shots-RwVan, ZeD false
ZEDQA rwl PASS Roadworthy is loaded
ZEDQA rwl PASS Vehicle Kit Library is loaded
ZEDQA rwl PASS Roadworthy's options page is registered | RDO
ZEDQA rwl PASS a ModernCar spawned beside the character
ZEDQA rwl PASS the character sits in the driver's seat
ZEDQA rwl PASS the engine runs | tries 1
ZEDQA rwl 1. the dash: strip shown true, visible true, at 1831,1981 size 178x66; game dashboard visible true at 1644,2039
ZEDQA rwl shot rwlv_01_dash_running
ZEDQA rwl 2. the tips box asked for: true, shown true
ZEDQA rwl PASS Roadworthy's tips box shows | true
ZEDQA rwl the tips box: shown true at 1712,1843 size 415x130
ZEDQA rwl shot rwlv_02_tips_box
ZEDQA rwl 3. the wheel in the seat: 12 slices: Switch Seat [vehicle_changeseats] | Shut off [vehicle_ignitionOFF] | Turn Headlights on [vehicle_lightsON] | Turn AC/Heater on [vehicle_temperatureHOT] | Horn [vehicle_horn] | Device Options [vehicle_speakersON] | Open Window [vehicle_windowOPEN] | Unlock all doors [vehicle_lockdoors] | Vehicle Mechanics [vehicle_repair] | Not tired enough to sleep. [vehicle_sleep] | Exit Vehicle [vehicle_exit] | Fasten seat belt [%USERPROFILE%\Zomboid\mods\RealisticDrivingOverhaul\42\media\ui\RDO\RDO_belt_fasten.png]
ZEDQA rwl PASS the wheel has Roadworthy's seat belt slice
ZEDQA rwl shot rwlv_03_wheel_in_seat
ZEDQA rwl PASS the seat belt fastens
ZEDQA rwl 4. after the belt: strip shown true, visible true, at 1831,1981 size 178x66; game dashboard visible true at 1644,2039
ZEDQA rwl shot rwlv_04_belt_fastened
ZEDQA rwl PASS Mechanics opens
ZEDQA rwl PASS the Mechanics window is up | 5 s
ZEDQA rwl 5. the game's row GasTank: Gas Tank (Gasoline)
ZEDQA rwl 5. the game's row RDO_Ignition: Spark plugs
ZEDQA rwl 5. the game's row RDO_Radiator: Radiator
ZEDQA rwl 5. the plugs part's own name (what a list shows without Roadworthy's rename): Spark or glow plugs; Roadworthy's name: Spark plugs
ZEDQA rwl shot rwlv_05_mechanics
ZEDQA rwl PASS the radiator is picked in Mechanics
ZEDQA rwl 5. the radiator holds 8 of 8
ZEDQA rwl shot rwlv_06_mechanics_radiator
ZEDQA rwl PASS the Engine part menu is asked for
ZEDQA rwl 6. Engine part menu: 4 rows: DBG: ISVehicleMechanics.cheat=true | Part Info | Add engine oil | Drain engine oil
ZEDQA rwl shot rwlv_07_part_menu_Engine
ZEDQA rwl PASS the RDO_Radiator part menu is asked for
ZEDQA rwl 6. RDO_Radiator part menu: 6 rows: Repair | Uninstall | Part Info | DBG: ISVehicleMechanics.cheat=true | Add coolant or water | Drain coolant
ZEDQA rwl shot rwlv_08_part_menu_RDO_Radiator
ZEDQA rwl PASS the GasTank part menu is asked for
ZEDQA rwl 6. GasTank part menu: 4 rows: Uninstall | Part Info | DBG: ISVehicleMechanics.cheat=true | Drain fuel tank
ZEDQA rwl shot rwlv_09_part_menu_GasTank
ZEDQA rwl PASS the car's right-click menu is asked for
ZEDQA rwl 7. the car's right-click menu: 2 rows: Drain fuel tank | Vehicle
ZEDQA rwl shot rwlv_10_car_right_click
ZEDQA rwl the car and its key taken away
ZEDQA rwl end: 17 pass, 0 fail
ZEDQA rwl VERDICT PASS 17
ZEDQA rwl DONE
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
