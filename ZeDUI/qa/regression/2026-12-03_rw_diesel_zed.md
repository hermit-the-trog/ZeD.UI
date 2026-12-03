# ZeD-UI regression - 2026-12-03 00:36 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-03 00:36:20 |
| Finished | 2026-12-03 00:39:23 (3 min 2 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rw_diesel_zed.txt (3 scripts) |
| Result | **2/3 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 40171 to 40175 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40174, 40175)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rw_diesel.lua | rwd | **FAIL** | 70 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 40171 at 00:37:35

```text
[ZeD.QA] state #1 speed=1 paused=false player=916,13034 grid=19 inCar=false vehicles=40 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 916,13034,0 to the drag strip
ZEDQA pre clock 18.87 -> 11.00 (daylight)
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

- go 40172 at 00:37:44

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rw_diesel.lua (`ZEDQA rwd`) - FAIL, 70 s

- go 40173 at 00:37:48
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rwd start (36 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rwd PASS the game is a throwaway copy with the mods | ZeD-Shots-RwZed, ZeD true
ZEDQA rwd PASS Roadworthy's fuel parts are loaded
ZEDQA rwd 0. the character starts at 925,13040 (the save keeps the drag strip)
ZEDQA rwd 0. Base.ModernCar runs on diesel
ZEDQA rwd 0. the car on the strip at 917,13037: its physics woke true
ZEDQA rwd 0. pump squares tried round the cap 915,13038: 914,13037 diesel 500 seen
ZEDQA rwd PASS a Fossoil pump beside the car's filler cap, made diesel (the mod's debug row), seen by the game's pump finder | 914,13037, grid power true
ZEDQA rwd PASS a diesel car stands with its filler cap by a diesel pump | the drag strip, spot 1
ZEDQA rwd 0. the tank 40.0 of 55.0; the pump 500; Roadworthy: the engine runs on diesel, the tank's diesel share 0.757
ZEDQA rwd PASS the car's right-click menu is asked for
ZEDQA rwd 1. the car's right-click menu at the cap: 5 rows: Refuel from pump (Diesel) | Drain fuel tank | Vehicle | Enter Vehicle | Vehicle Mechanics
ZEDQA rwd PASS the right-click menu's pump row is named for diesel (Roadworthy) | Refuel from pump (Diesel)
ZEDQA rwd shot rwdz_01_car_right_click_diesel_pump
ZEDQA rwd 2. refuel from the diesel pump: queued [ISPathFindAction, ISRefuelFromGasPump]
ZEDQA rwd shot rwdz_02_2_refuel_from_the_diesel_pump
ZEDQA rwd PASS 2. refuel from the diesel pump: the action runs
ZEDQA rwd PASS 2. refuel from the diesel pump: the action bar reads its own words (not WORKING) | label REFUELING
ZEDQA rwd PASS 2. refuel from the diesel pump: the bar draws those words | the bar's state REFUELING
ZEDQA rwd PASS 2. the tank fills from the diesel pump | 40.0 -> 55.0 of 55.0
ZEDQA rwd PASS 2. the pump gives the fuel | 500 -> 488
ZEDQA rwd FAIL 2. Roadworthy records diesel in the diesel car's tank (nothing wrong for the engine) | diesel share 0.823, wrong 0.17700000000000005, modData rdoFuel 0.823
ZEDQA rwd 3. an empty gas can carried: Base.PetrolCan
ZEDQA rwd 3. take diesel into a can: queued [ISEquipWeaponAction, RDO_ISTakeDiesel]
ZEDQA rwd shot rwdz_03_3_take_diesel_into_a_can
ZEDQA rwd PASS 3. take diesel into a can: the action runs
ZEDQA rwd PASS 3. take diesel into a can: the action bar reads TAKING FUEL | label TAKING FUEL
ZEDQA rwd PASS 3. take diesel into a can: the bar draws those words | the bar's state TAKING FUEL
ZEDQA rwd PASS 3. the can holds the mod's diesel | 10.0 L, diesel share 1
ZEDQA rwd 4. a wrench (Base.Wrench) and a second empty can carried; the tank 55.0
ZEDQA rwd 4. drain the fuel tank: queued [ISPathFindAction, ISEquipWeaponAction, ISEquipWeaponAction, RDO_ISDrainFuelTank]
ZEDQA rwd shot rwdz_04_4_drain_the_fuel_tank
ZEDQA rwd PASS 4. drain the fuel tank: the action runs
ZEDQA rwd PASS 4. drain the fuel tank: the action bar reads DRAINING | label DRAINING
ZEDQA rwd PASS 4. drain the fuel tank: the bar draws those words | the bar's state DRAINING
ZEDQA rwd PASS 4. the tank goes down while it drains | 55.0 -> 52.3
ZEDQA rwd 5. the engine oil before: 4.5
ZEDQA rwd 5a. drain the engine oil: queued [ISPathFindAction, ISEquipWeaponAction, ISRDOEngineFluid]
ZEDQA rwd shot rwdz_05_5a_drain_the_engine_oil
ZEDQA rwd PASS 5a. drain the engine oil: the action runs
ZEDQA rwd PASS 5a. drain the engine oil: the action bar reads DRAINING | label DRAINING
ZEDQA rwd PASS 5a. drain the engine oil: the bar draws those words | the bar's state DRAINING
ZEDQA rwd 5. the engine oil after the drain: 3.6595027819275856
ZEDQA rwd 5. a jug of motor oil carried: RDO.MotorOilJug, 2 L
ZEDQA rwd 5b. pour oil into the engine: queued [ISPathFindAction, ISEquipWeaponAction, ISOpenVehicleDoor, ISRDOEngineFluid, ISCloseVehicleDoor]
ZEDQA rwd PASS 5b. pour oil into the engine: the action runs
ZEDQA rwd PASS 5b. pour oil into the engine: the action bar reads POURING | label POURING
ZEDQA rwd PASS 5b. pour oil into the engine: the bar draws those words | the bar's state POURING
ZEDQA rwd 5. the engine oil after pouring: 4.9499999999999975
ZEDQA rwd PASS 6. the character sits in the driver's seat | BaseVehicle{ Name:null, ID:101 }
ZEDQA rwd 6a. buckle the seat belt: queued [ISRDOSeatbelt]
ZEDQA rwd shot rwdz_06_6a_buckle_the_seat_belt
ZEDQA rwd PASS 6a. buckle the seat belt: the action runs
ZEDQA rwd PASS 6a. buckle the seat belt: the action bar reads BUCKLING UP | label BUCKLING UP
ZEDQA rwd PASS 6a. buckle the seat belt: the bar draws those words | the bar's state BUCKLING UP
ZEDQA rwd PASS 6a. the belt is on after buckling (Roadworthy) | true
ZEDQA rwd 6b. unbuckle the seat belt: queued [ISRDOSeatbelt]
ZEDQA rwd shot rwdz_07_6b_unbuckle_the_seat_belt
ZEDQA rwd PASS 6b. unbuckle the seat belt: the action runs
ZEDQA rwd PASS 6b. unbuckle the seat belt: the action bar reads UNBUCKLING | label UNBUCKLING
ZEDQA rwd PASS 6b. unbuckle the seat belt: the bar draws those words | the bar's state UNBUCKLING
ZEDQA rwd PASS 6b. the belt is off after unbuckling (Roadworthy) | false
ZEDQA rwd the car, its key, the cans, the jug, the wrench and the pump taken away; home to the drag strip
ZEDQA rwd end: 34 pass, 1 fail
ZEDQA rwd VERDICT FAIL 1
ZEDQA rwd DONE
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
