# ZeD-UI regression - 2026-12-02 19:39 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 19:39:40 |
| Finished | 2026-12-02 19:53:59 (14 min 19 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rw_fig_zednr.txt (3 scripts) |
| Result | **2/3 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 40031 to 40035 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40034, 40035)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 3 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rw_fig.lua | rwf | **FAIL** | 760 |  | 2 Java exception(s) in the log |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 40031 at 19:40:44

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

- go 40032 at 19:40:50

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rw_fig.lua (`ZEDQA rwf`) - FAIL, 760 s

- go 40033 at 19:40:54
- 2 Java exception(s) in the log

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=30 missing=get
[ZeD.QA] windows reset (R)
ERROR: General f:1063> Lua((MOD:ZeD-GUI)).pcall> Exception thrown
    java.lang.IllegalArgumentException: unknown SandboxOption "ZombiesDontAttack" at SandboxOptions.set(SandboxOptions.java:1324).
    Lua((MOD:ZeD-GUI)).pcall(QABridge.lua:42)
    Lua((MOD:ZeD-GUI)).zedqa.lua(QABridge.lua:42)
    Lua((MOD:ZeD-GUI)).runScript(QABridge.lua:123)
    Lua((MOD:ZeD-GUI)).poll(QABridge.lua:135)
ZEDQA rwf start: 3840x2160, Roadworthy false, 16 bodies: 4door_=Base.CarNormal, advertisingtrailer_=Base.TrailerAdvert, horsetrailer_=Base.Trailer_Horsebox, livestocktrailer_=Base.Trailer_Livestock, offroad_=Base.OffRoad, racecar_=Base.RaceCar12, smallcar_=Base.SmallCar, sportscar_=Base.SportsCar, stationwagon_=Base.CarStationWagon, suv_=Base.SUV, truck_=Base.PickUpTruck, utilitytrailer_=Base.Trailer, van_=Base.Van, van_=Base.VanSeats, 4door_=Base.CarLightsPolice, van_=Base.StepVan
[ZeD.QA] run #3 ok=true
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 848-1000 y 12968-13120 sq=917,13037 dist=9.2 chunk=true inMap=true car=Base.CarNormal at 917.0,13037.0 dist=9.2 vehicles=30
ZEDQA car rwf Base.CarNormal spawned on spot 9 (917,13037)
ZEDQA rwf CarNormal (4door_): new parts 10: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight, TrunkDoor; seats 4; out: SeatRearRight
ZEDQA rwf PASS CarNormal: inspected, the Vehicle tab on it | inspected true, the tab on Base.CarNormal, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS CarNormal: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS CarNormal: no Roadworthy column | 0 spots
ZEDQA rwf PASS CarNormal: every new part has a spot (10)
ZEDQA rwf PASS CarNormal: every part in the list has a spot (40)
ZEDQA rwf PASS CarNormal: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 101, right 297)
ZEDQA rwf PASS CarNormal: no part cut by the pane's edges
ZEDQA rwf PASS CarNormal: the seats drawn are the car's own (4) | SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_01_CarNormal_figure
ZEDQA rwf shot rwfn_3840x2160_02_CarNormal_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_03_CarNormal_row_Heater
ZEDQA rwf PASS CarNormal: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (13 of 13)
ZEDQA vp rwf player=917,13034 grid=19 chunks (152 tiles) loaded x 840-992 y 12960-13112 sq=917,13030 dist=4.2 chunk=true inMap=true car=Base.TrailerAdvert at 917.0,13030.0 dist=4.2 vehicles=40
ZEDQA car rwf Base.TrailerAdvert spawned on spot 11 (917,13030)
ZEDQA rwf TrailerAdvert (advertisingtrailer_): new parts 0: ; seats 0; out: nil
ZEDQA rwf TrailerAdvert: not reached in 20 s (4 tiles off, queue: empty): set beside it and asked again
ZEDQA rwf PASS TrailerAdvert: inspected, the Vehicle tab on it | inspected true, the tab on Base.TrailerAdvert, 1 vehicles listed, tab vehicle, the character 1 tiles off
ZEDQA rwf TrailerAdvert: no new part's spot to read the zoom from
ZEDQA rwf PASS TrailerAdvert: no Roadworthy column | 0 spots
ZEDQA rwf PASS TrailerAdvert: every new part has a spot (0)
ZEDQA rwf PASS TrailerAdvert: every part in the list has a spot (8)
ZEDQA rwf PASS TrailerAdvert: the seats drawn are the car's own (0)
ZEDQA rwf shot rwfn_3840x2160_04_TrailerAdvert_figure
ZEDQA rwf TrailerAdvert: no new part's row in view
ZEDQA rwf PASS TrailerAdvert: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (0 of 0)
ZEDQA vp rwf player=917,13029 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=910,13037 dist=10.7 chunk=true inMap=true car=Base.Trailer_Horsebox at 910.0,13037.0 dist=10.7 vehicles=38
ZEDQA car rwf Base.Trailer_Horsebox spawned on spot 12 (910,13037)
ZEDQA rwf Trailer_Horsebox (horsetrailer_): new parts 1: TrunkDoorOpened; seats 0; out: nil
ZEDQA rwf Trailer_Horsebox: not reached in 20 s (2 tiles off, queue: ISPathFindAction, ISOpenMechanicsUIAction): set beside it and asked again
ZEDQA rwf PASS Trailer_Horsebox: inspected, the Vehicle tab on it | inspected true, the tab on Base.Trailer_Horsebox, 1 vehicles listed, tab vehicle, the character 1 tiles off
ZEDQA rwf PASS Trailer_Horsebox: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS Trailer_Horsebox: no Roadworthy column | 0 spots
ZEDQA rwf PASS Trailer_Horsebox: every new part has a spot (1)
ZEDQA rwf PASS Trailer_Horsebox: every part in the list has a spot (15)
ZEDQA rwf PASS Trailer_Horsebox: the baked layout centred in its pane (with the column) | 76 px left, 77 px right
ZEDQA rwf PASS Trailer_Horsebox: no part cut by the pane's edges
ZEDQA rwf PASS Trailer_Horsebox: the seats drawn are the car's own (0)
ZEDQA rwf shot rwfn_3840x2160_05_Trailer_Horsebox_figure
ZEDQA rwf Trailer_Horsebox: no new part's row in view
ZEDQA rwf PASS Trailer_Horsebox: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (1 of 1)
ZEDQA home rwf moved from 911,13036,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 832-984 y 12960-13112 sq=917,13024 dist=18.6 chunk=true inMap=true car=Base.Trailer_Livestock at 917.0,13024.0 dist=18.6 vehicles=42
ZEDQA car rwf Base.Trailer_Livestock spawned on spot 13 (917,13024)
ZEDQA rwf Trailer_Livestock (livestocktrailer_): new parts 1: TrunkDoorOpened; seats 0; out: nil
ZEDQA rwf Trailer_Livestock: not reached in 20 s (2 tiles off, queue: ISPathFindAction, ISOpenMechanicsUIAction): set beside it and asked again
ZEDQA rwf PASS Trailer_Livestock: inspected, the Vehicle tab on it | inspected true, the tab on Base.Trailer_Livestock, 1 vehicles listed, tab vehicle, the character 1 tiles off
ZEDQA rwf PASS Trailer_Livestock: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS Trailer_Livestock: no Roadworthy column | 0 spots
ZEDQA rwf PASS Trailer_Livestock: every new part has a spot (1)
ZEDQA rwf PASS Trailer_Livestock: every part in the list has a spot (15)
ZEDQA rwf PASS Trailer_Livestock: the baked layout centred in its pane (with the column) | 76 px left, 77 px right
ZEDQA rwf PASS Trailer_Livestock: no part cut by the pane's edges
ZEDQA rwf PASS Trailer_Livestock: the seats drawn are the car's own (0)
ZEDQA rwf shot rwfn_3840x2160_06_Trailer_Livestock_figure
ZEDQA rwf Trailer_Livestock: no new part's row in view
ZEDQA rwf PASS Trailer_Livestock: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (1 of 1)
ZEDQA home rwf moved from 918,13024,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=917,13037 dist=9.2 chunk=true inMap=true car=Base.OffRoad at 917.0,13037.0 dist=9.2 vehicles=38
ZEDQA car rwf Base.OffRoad spawned on spot 9 (917,13037)
ZEDQA rwf OffRoad (offroad_): new parts 8: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, TrunkDoor; seats 2; out: SeatFrontRight
ZEDQA rwf PASS OffRoad: inspected, the Vehicle tab on it | inspected true, the tab on Base.OffRoad, 1 vehicles listed, tab vehicle, the character 2 tiles off
ZEDQA rwf PASS OffRoad: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS OffRoad: no Roadworthy column | 0 spots
ZEDQA rwf PASS OffRoad: every new part has a spot (8)
ZEDQA rwf PASS OffRoad: every part in the list has a spot (36)
ZEDQA rwf PASS OffRoad: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 94, right 297)
ZEDQA rwf PASS OffRoad: no part cut by the pane's edges
ZEDQA rwf PASS OffRoad: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_07_OffRoad_figure
ZEDQA rwf shot rwfn_3840x2160_08_OffRoad_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_09_OffRoad_row_Heater
ZEDQA rwf PASS OffRoad: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (11 of 11)
ERROR: General f:12824 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
ZEDQA vp rwf player=917,13034 grid=19 chunks (152 tiles) loaded x 840-992 y 12960-13112 sq=917,13030 dist=4.9 chunk=true inMap=true car=Base.RaceCar12 at 917.0,13030.0 dist=4.9 vehicles=40
ZEDQA car rwf Base.RaceCar12 spawned on spot 11 (917,13030)
ZEDQA rwf RaceCar12 (racecar_): new parts 8: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, TrunkDoor; seats 2; out: SeatFrontRight
ZEDQA rwf RaceCar12: not reached in 20 s (5 tiles off, queue: empty): set beside it and asked again
ZEDQA rwf PASS RaceCar12: inspected, the Vehicle tab on it | inspected true, the tab on Base.RaceCar12, 1 vehicles listed, tab vehicle, the character 2 tiles off
ZEDQA rwf PASS RaceCar12: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS RaceCar12: no Roadworthy column | 0 spots
ZEDQA rwf PASS RaceCar12: every new part has a spot (8)
ZEDQA rwf PASS RaceCar12: every part in the list has a spot (34)
ZEDQA rwf PASS RaceCar12: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 110, right 297)
ZEDQA rwf PASS RaceCar12: no part cut by the pane's edges
ZEDQA rwf PASS RaceCar12: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_10_RaceCar12_figure
ZEDQA rwf shot rwfn_3840x2160_11_RaceCar12_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_12_RaceCar12_row_Heater
ZEDQA rwf PASS RaceCar12: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (11 of 11)
ZEDQA home rwf moved from 916,13028,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=910,13037 dist=15.9 chunk=true inMap=true car=Base.SmallCar at 910.0,13037.0 dist=15.9 vehicles=38
ZEDQA car rwf Base.SmallCar spawned on spot 12 (910,13037)
ZEDQA rwf SmallCar (smallcar_): new parts 10: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight, TrunkDoor; seats 4; out: SeatRearRight
ZEDQA rwf PASS SmallCar: inspected, the Vehicle tab on it | inspected true, the tab on Base.SmallCar, 1 vehicles listed, tab vehicle, the character 2 tiles off
ZEDQA rwf PASS SmallCar: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS SmallCar: no Roadworthy column | 0 spots
ZEDQA rwf PASS SmallCar: every new part has a spot (10)
ZEDQA rwf PASS SmallCar: every part in the list has a spot (38)
ZEDQA rwf PASS SmallCar: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 107, right 297)
ZEDQA rwf PASS SmallCar: no part cut by the pane's edges
ZEDQA rwf PASS SmallCar: the seats drawn are the car's own (4) | SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_13_SmallCar_figure
ZEDQA rwf shot rwfn_3840x2160_14_SmallCar_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_15_SmallCar_row_Heater
ZEDQA rwf PASS SmallCar: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (13 of 13)
ZEDQA home rwf moved from 910,13034,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 832-984 y 12960-13112 sq=917,13024 dist=18.6 chunk=true inMap=true car=Base.SportsCar at 917.0,13024.0 dist=18.6 vehicles=42
ZEDQA car rwf Base.SportsCar spawned on spot 13 (917,13024)
ZEDQA rwf SportsCar (sportscar_): new parts 8: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, TrunkDoor; seats 2; out: SeatFrontRight
ZEDQA rwf SportsCar: not reached in 20 s (3 tiles off, queue: ISPathFindAction, ISOpenVehicleDoor, ISOpenMechanicsUIAction): set beside it and asked again
ZEDQA rwf PASS SportsCar: inspected, the Vehicle tab on it | inspected true, the tab on Base.SportsCar, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS SportsCar: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS SportsCar: no Roadworthy column | 0 spots
ZEDQA rwf PASS SportsCar: every new part has a spot (8)
ZEDQA rwf PASS SportsCar: every part in the list has a spot (34)
ZEDQA rwf PASS SportsCar: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 109, right 297)
ZEDQA rwf PASS SportsCar: no part cut by the pane's edges
ZEDQA rwf PASS SportsCar: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_16_SportsCar_figure
ZEDQA rwf shot rwfn_3840x2160_17_SportsCar_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_18_SportsCar_row_Heater
ZEDQA rwf PASS SportsCar: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (11 of 11)
ZEDQA home rwf moved from 917,13021,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12944-13096 sq=917,13037 dist=9.2 chunk=true inMap=true car=Base.CarStationWagon at 917.0,13037.0 dist=9.2 vehicles=35
ZEDQA car rwf Base.CarStationWagon spawned on spot 9 (917,13037)
ZEDQA rwf CarStationWagon (stationwagon_): new parts 10: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight, TrunkDoor; seats 4; out: SeatRearRight
ZEDQA rwf PASS CarStationWagon: inspected, the Vehicle tab on it | inspected true, the tab on Base.CarStationWagon, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS CarStationWagon: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS CarStationWagon: no Roadworthy column | 0 spots
ZEDQA rwf PASS CarStationWagon: every new part has a spot (10)
ZEDQA rwf PASS CarStationWagon: every part in the list has a spot (40)
ZEDQA rwf PASS CarStationWagon: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 108, right 297)
ZEDQA rwf PASS CarStationWagon: no part cut by the pane's edges
ZEDQA rwf PASS CarStationWagon: the seats drawn are the car's own (4) | SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_19_CarStationWagon_figure
ZEDQA rwf shot rwfn_3840x2160_20_CarStationWagon_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_21_CarStationWagon_row_Heater
ZEDQA rwf PASS CarStationWagon: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (13 of 13)
ZEDQA vp rwf player=916,13034 grid=19 chunks (152 tiles) loaded x 840-992 y 12960-13112 sq=917,13030 dist=4.2 chunk=true inMap=true car=Base.SUV at 917.0,13030.0 dist=4.2 vehicles=40
ZEDQA car rwf Base.SUV spawned on spot 11 (917,13030)
ZEDQA rwf SUV (suv_): new parts 10: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight, TrunkDoor; seats 4; out: SeatRearRight
ZEDQA rwf SUV: not reached in 20 s (5 tiles off, queue: empty): set beside it and asked again
ZEDQA rwf PASS SUV: inspected, the Vehicle tab on it | inspected true, the tab on Base.SUV, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS SUV: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS SUV: no Roadworthy column | 0 spots
ZEDQA rwf PASS SUV: every new part has a spot (10)
ZEDQA rwf PASS SUV: every part in the list has a spot (40)
ZEDQA rwf PASS SUV: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 93, right 297)
ZEDQA rwf PASS SUV: no part cut by the pane's edges
ZEDQA rwf PASS SUV: the seats drawn are the car's own (4) | SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_22_SUV_figure
ZEDQA rwf shot rwfn_3840x2160_23_SUV_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_24_SUV_row_Heater
ZEDQA rwf PASS SUV: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (13 of 13)
ZEDQA home rwf moved from 917,13027,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=910,13037 dist=15.9 chunk=true inMap=true car=Base.PickUpTruck at 910.0,13037.0 dist=15.9 vehicles=38
ZEDQA car rwf Base.PickUpTruck spawned on spot 12 (910,13037)
ZEDQA rwf PickUpTruck (truck_): new parts 8: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, TruckBedOpen; seats 2; out: SeatFrontRight
ZEDQA rwf PASS PickUpTruck: inspected, the Vehicle tab on it | inspected true, the tab on Base.PickUpTruck, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS PickUpTruck: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS PickUpTruck: no Roadworthy column | 0 spots
ZEDQA rwf PASS PickUpTruck: every new part has a spot (8)
ZEDQA rwf PASS PickUpTruck: every part in the list has a spot (33)
ZEDQA rwf PASS PickUpTruck: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 103, right 297)
ZEDQA rwf PASS PickUpTruck: no part cut by the pane's edges
ZEDQA rwf PASS PickUpTruck: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_25_PickUpTruck_figure
ZEDQA rwf shot rwfn_3840x2160_26_PickUpTruck_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_27_PickUpTruck_row_Heater
ZEDQA rwf PASS PickUpTruck: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (10 of 10)
ZEDQA home rwf moved from 910,13034,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 832-984 y 12960-13112 sq=917,13024 dist=18.6 chunk=true inMap=true car=Base.Trailer at 917.0,13024.0 dist=18.6 vehicles=42
ZEDQA car rwf Base.Trailer spawned on spot 13 (917,13024)
ZEDQA rwf Trailer (utilitytrailer_): new parts 1: TrailerTrunk; seats 0; out: nil
ZEDQA rwf Trailer: not reached in 20 s (2 tiles off, queue: ISOpenMechanicsUIAction): set beside it and asked again
ZEDQA rwf PASS Trailer: inspected, the Vehicle tab on it | inspected true, the tab on Base.Trailer, 1 vehicles listed, tab vehicle, the character 1 tiles off
ZEDQA rwf PASS Trailer: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS Trailer: no Roadworthy column | 0 spots
ZEDQA rwf PASS Trailer: every new part has a spot (1)
ZEDQA rwf PASS Trailer: every part in the list has a spot (5)
ZEDQA rwf PASS Trailer: the baked layout centred in its pane (with the column) | 83 px left, 84 px right
ZEDQA rwf PASS Trailer: no part cut by the pane's edges
ZEDQA rwf PASS Trailer: the seats drawn are the car's own (0)
ZEDQA rwf shot rwfn_3840x2160_28_Trailer_figure
ZEDQA rwf shot rwfn_3840x2160_29_Trailer_row_TrailerTrunk
ZEDQA rwf PASS Trailer: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (2 of 2)
ZEDQA home rwf moved from 917,13024,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=917,13037 dist=9.2 chunk=true inMap=true car=Base.Van at 917.0,13037.0 dist=9.2 vehicles=38
ZEDQA car rwf Base.Van spawned on spot 9 (917,13037)
ZEDQA rwf Van (van_): new parts 8: DoorRear, GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight; seats 2; out: SeatFrontRight
ZEDQA rwf PASS Van: inspected, the Vehicle tab on it | inspected true, the tab on Base.Van, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS Van: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS Van: no Roadworthy column | 0 spots
ZEDQA rwf PASS Van: every new part has a spot (8)
ZEDQA rwf PASS Van: every part in the list has a spot (34)
ZEDQA rwf PASS Van: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 101, right 297)
ZEDQA rwf PASS Van: no part cut by the pane's edges
ZEDQA rwf PASS Van: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_30_Van_figure
ZEDQA rwf shot rwfn_3840x2160_31_Van_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_32_Van_row_Heater
ZEDQA rwf PASS Van: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (11 of 11)
ZEDQA vp rwf player=917,13034 grid=19 chunks (152 tiles) loaded x 840-992 y 12960-13112 sq=917,13030 dist=4.5 chunk=true inMap=true car=Base.VanSeats at 917.0,13030.0 dist=4.5 vehicles=40
ZEDQA car rwf Base.VanSeats spawned on spot 11 (917,13030)
ZEDQA rwf VanSeats (van_): new parts 16: DoorMiddleLeft, DoorMiddleRight, DoorRear, GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatMiddleLeft, SeatMiddleRight, SeatRearLeft, SeatRearRight, WindowMiddleLeft, WindowMiddleRight; seats 6; out: SeatRearRight
ZEDQA rwf VanSeats: not reached in 20 s (5 tiles off, queue: empty): set beside it and asked again
ZEDQA rwf PASS VanSeats: inspected, the Vehicle tab on it | inspected true, the tab on Base.VanSeats, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS VanSeats: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS VanSeats: no Roadworthy column | 0 spots
ZEDQA rwf PASS VanSeats: every new part has a spot (16)
ZEDQA rwf PASS VanSeats: every part in the list has a spot (42)
ZEDQA rwf PASS VanSeats: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 101, right 297)
ZEDQA rwf PASS VanSeats: no part cut by the pane's edges
ZEDQA rwf PASS VanSeats: the seats drawn are the car's own (6) | SeatFrontLeft, SeatFrontRight, SeatMiddleLeft, SeatMiddleRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_33_VanSeats_figure
ZEDQA rwf shot rwfn_3840x2160_34_VanSeats_spot_Heater
ERROR: General f:44265> ModStorage.reader> Exception thrown
    java.io.FileNotFoundException: %USERPROFILE%\Zomboid\mod_storage\zed_ui\zedqa_click_done.txt (The process cannot access the file because it is being used by another process) at FileInputStream.open0 (Native Method).
    Lua((MOD:ZeD-GUI)).moved(QABridge.lua:50)
    Lua((MOD:ZeD-GUI)).step(QABridge.lua:325)
    Lua((MOD:ZeD-GUI)).tick(QABridge.lua:386)
ZEDQA rwf shot rwfn_3840x2160_35_VanSeats_row_Heater
ZEDQA rwf PASS VanSeats: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (19 of 19)
ZEDQA home rwf moved from 917,13027,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 840-992 y 12952-13104 sq=910,13037 dist=15.9 chunk=true inMap=true car=Base.ModernCarLightsMeadeSheriff at 910.0,13037.0 dist=15.9 vehicles=38
ZEDQA car rwf Base.CarLightsPolice spawned on spot 12 (910,13037)
ZEDQA rwf CarLightsPolice (4door_): new parts 11: GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight, TrunkDoor, lightbar; seats 4; out: SeatRearRight
ZEDQA rwf PASS CarLightsPolice: inspected, the Vehicle tab on it | inspected true, the tab on Base.ModernCarLightsMeadeSheriff, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS CarLightsPolice: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS CarLightsPolice: no Roadworthy column | 0 spots
ZEDQA rwf PASS CarLightsPolice: every new part has a spot (11)
ZEDQA rwf PASS CarLightsPolice: every part in the list has a spot (41)
ZEDQA rwf PASS CarLightsPolice: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 101, right 297)
ZEDQA rwf PASS CarLightsPolice: no part cut by the pane's edges
ZEDQA rwf PASS CarLightsPolice: the seats drawn are the car's own (4) | SeatFrontLeft, SeatFrontRight, SeatRearLeft, SeatRearRight
ZEDQA rwf shot rwfn_3840x2160_36_CarLightsPolice_figure
ZEDQA rwf shot rwfn_3840x2160_37_CarLightsPolice_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_38_CarLightsPolice_row_Heater
ZEDQA rwf PASS CarLightsPolice: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (14 of 14)
ZEDQA home rwf moved from 909,13034,0 to the drag strip
ZEDQA vp rwf player=925,13040 grid=19 chunks (152 tiles) loaded x 832-984 y 12960-13112 sq=917,13024 dist=18.6 chunk=true inMap=true car=Base.StepVan at 917.0,13024.0 dist=18.6 vehicles=42
ZEDQA car rwf Base.StepVan spawned on spot 13 (917,13024)
ZEDQA rwf StepVan (van_): new parts 8: DoorRear, GloveBox, HeadlightRearLeft, HeadlightRearRight, Heater, Radio, SeatFrontLeft, SeatFrontRight; seats 2; out: SeatFrontRight
ZEDQA rwf StepVan: not reached in 20 s (3 tiles off, queue: ISPathFindAction, ISOpenVehicleDoor, ISOpenMechanicsUIAction): set beside it and asked again
ZEDQA rwf PASS StepVan: inspected, the Vehicle tab on it | inspected true, the tab on Base.StepVan, 1 vehicles listed, tab vehicle, the character 3 tiles off
ZEDQA rwf PASS StepVan: the drawing at 2x | 2.00x (pane 418 wide, the widest figure 167)
ZEDQA rwf PASS StepVan: no Roadworthy column | 0 spots
ZEDQA rwf PASS StepVan: every new part has a spot (8)
ZEDQA rwf PASS StepVan: every part in the list has a spot (34)
ZEDQA rwf PASS StepVan: the figure spread edge to edge, in line with the summary | left edge +0, right edge +0 px from the summary's (box 357 wide; groups at left 0, car 101, right 297)
ZEDQA rwf PASS StepVan: no part cut by the pane's edges
ZEDQA rwf PASS StepVan: the seats drawn are the car's own (2) | SeatFrontLeft, SeatFrontRight
ZEDQA rwf shot rwfn_3840x2160_39_StepVan_figure
ZEDQA rwf shot rwfn_3840x2160_40_StepVan_spot_Heater
ZEDQA rwf shot rwfn_3840x2160_41_StepVan_row_Heater
ZEDQA rwf PASS StepVan: the cursor lights each new part, on its spot and on its row, with the trunk, lid, bed and rear window (11 of 11)
ZEDQA rwf end: 141 pass, 0 fail
ZEDQA rwf VERDICT PASS
ZEDQA rwf DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    2x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
