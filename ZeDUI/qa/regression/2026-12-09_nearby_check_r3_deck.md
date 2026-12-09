# ZeD-UI regression - 2026-12-09 11:53 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-09 11:53:43 |
| Finished | 2026-12-09 11:56:54 (3 min 10 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.25 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\nearby_check.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 43114 to 43118 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- sound: off for the run (every volume 0; was soundVolume=10 musicVolume=0 ambientVolume=5 vehicleEngineVolume=10 jumpScareVolume=0 voiceVolumePlayers=5)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 43117, 43118)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- sound: the director's volumes put back (ambientVolume=5 jumpScareVolume=0 musicVolume=0 soundVolume=10 vehicleEngineVolume=10 voiceVolumePlayers=5)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | nearby_check.lua | nb1 | PASS | 82 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 43114 at 11:54:58

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 1280x800
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.25 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 43115 at 11:55:03

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. nearby_check.lua (`ZEDQA nb1`) - PASS, 82 s

- go 43116 at 11:55:07

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA nb1 armed
[ZeD.QA] run #3 ok=true
ZEDQA nb1 start deck 1280x800: NearbyLoot true, option true (was 1), Lite false, types Base.CannedCorn Base.WristWatch_Left_DigitalBlack Base.Shoes_RedTrainers Base.Pot
ZEDQA nb1 PASS Nearby loot is loaded and ZeD setup has its option
ZEDQA nb1 free squares in reach: 8
ZEDQA nb1 PASS the scene: two counters, a crate and a padlocked crate set down in reach
ZEDQA nb1 PASS Columns: no round box on the strip
ZEDQA nb1 PASS Columns: two containers Ctrl-clicked open as columns
ZEDQA nb1 shot nb1_deck_columns.png
ZEDQA nb1 PASS the pause menu opens
ZEDQA nb1 PASS Options opens from the pause menu
ZEDQA nb1 PASS ZeD setup has the Nearby loot row
ZEDQA nb1 the row: Nearby loot [Columns | One list] at 1, group nil
ZEDQA nb1 PASS the row reads Nearby loot
ZEDQA nb1 PASS the row is on Columns (the default)
ZEDQA nb1 PASS the pad is on the Nearby loot row (its help in the band)
ZEDQA nb1 help: How the World window shows the containers in reach. Columns: each container you pick opens beside the others. One list: a round box at the top of the container strip shows everything in reach as one list, and a From column says where each thing is; taking walks to each place in turn.
ZEDQA nb1 PASS the row's help names both choices
ZEDQA nb1 shot nb1_deck_setup_row.png
ZEDQA nb1 PASS the pad's Right steps the row to One list
ZEDQA nb1 shot nb1_deck_setup_onelist.png
ZEDQA nb1 PASS Apply: the option is One list
ZEDQA nb1 PASS with Lite on, the one list is off (N.on false)
ZEDQA nb1 PASS with Lite on, ZeD setup leaves the Nearby loot row out
ZEDQA nb1 PASS One list on mid-game: the columns close
ZEDQA nb1 PASS One list on: the round box is on the strip (index 0)
ZEDQA nb1 NOTE One list on mid-game: the window shows container 2 (the round box is one click away)
ZEDQA nb1 PASS the round box's heading counts the places
ZEDQA nb1 PASS the one list has the four open places in reach (2 counters, the crate, the floor)
ZEDQA nb1 PASS strip row 1 is the round box
ZEDQA nb1 PASS the Floor is down in the strip's list
ZEDQA nb1 PASS every thing in the open places is in the one list
ZEDQA nb1 PASS the padlocked crate's pot is not in the one list
ZEDQA nb1 PASS the padlocked crate is not one of the one list's places
ZEDQA nb1 PASS the padlocked crate keeps its own button on the strip
ZEDQA nb1 PASS the list shows the one list (its From column on)
ZEDQA nb1 shot nb1_deck_roundbox.png
ZEDQA nb1 From: bread 'Cupboard', hammer 'Cupboard', bat 'Ground', watch 'Crate'
ZEDQA nb1 PASS From: the bread reads counter A's name
ZEDQA nb1 PASS From: the bat on the floor reads a place
ZEDQA nb1 the corn's row: a stack of 3, From '2 places'
ZEDQA nb1 PASS the three cans of corn from two counters are one row
ZEDQA nb1 PASS the corn's From reads 2 places
ZEDQA nb1 PASS regroup: one can of corn taken from counter B (the band's grab)
ZEDQA nb1 PASS regroup: the can comes to the character
ZEDQA nb1 PASS regroup: after the take the corn's row reads a stack of 2 within 5 s
ZEDQA nb1 regroup: the row read 2 after 37 ms
ZEDQA nb1 PASS regroup: the can put back on counter B, the row reads 3 again within 5 s
ZEDQA nb1 regroup: the row read 3 after 19 ms
ZEDQA nb1 PASS sort: a click on the name header runs clean
ZEDQA nb1 sorted by name (false): Spoon, Sneakers, Digital Watch, Claw Hammer, Canned Corn, Bread (Fresh), Bleach (Bleach Bottle), Baseball Bat
ZEDQA nb1 PASS sort: the list sorts by name
ZEDQA nb1 PASS sort: a click on the cat header runs clean
ZEDQA nb1 sorted by cat (true): Digital Watch, Sneakers, Spoon, Bread (Fresh), Canned Corn, Bleach (Bleach Bottle), Baseball Bat, Claw Hammer
ZEDQA nb1 PASS sort: the list sorts by cat
ZEDQA nb1 shot nb1_deck_sort_from.png
ZEDQA nb1 PASS sort: a click on the wt header runs clean
ZEDQA nb1 sorted by wt (true): Digital Watch, Spoon, Bread (Fresh), Sneakers, Bleach (Bleach Bottle), Claw Hammer, Baseball Bat, Canned Corn
ZEDQA nb1 PASS sort: the list sorts by wt
ZEDQA nb1 the band's button: Take all
ZEDQA nb1 PASS Take all: the band's button pressed
ZEDQA nb1 Take all: 10 of 10 things taken in 4.1 s
ZEDQA nb1 PASS Take all: every thing in the open places comes to the character
ZEDQA nb1 PASS Take all: the padlocked crate's pot stays
ZEDQA nb1 PASS Take all: the next place's take is queued (ZeD_NearbyNext)
ZEDQA nb1 Take all, the order the places were taken: the floor (place 1), counter A (place 2), the crate (place 3), counter B (place 4)
ZEDQA nb1 PASS Take all: the places taken one after another, nearest first
ZEDQA nb1 shot nb1_deck_after_takeall.png
ZEDQA nb1 PASS drag: the corn stack dragged to the Character window
ZEDQA nb1 PASS drag: all three cans of corn (two counters) come to the character
ZEDQA nb1 PASS double-click: two clicks on the bread's row
ZEDQA nb1 PASS double-click: the bread comes to the character
ZEDQA nb1 PASS X on a row: the pad is on the hammer's row
ZEDQA nb1 PASS X on a row: the hammer comes to the character
ZEDQA nb1 PASS Grab: a click on the watch's row opens its card
ZEDQA nb1 the card's verbs: EAT MORE
ZEDQA nb1 PASS Grab: the card's Grab pressed
ZEDQA nb1 shot nb1_deck_card_grab.png
ZEDQA nb1 PASS Grab: the watch comes to the character
ZEDQA nb1 PASS marks: two rows marked (sneakers from the crate, the hammer from counter B)
ZEDQA nb1 the band's button with marks: Take marked
ZEDQA nb1 PASS marks: the band's button reads Take marked
ZEDQA nb1 shot nb1_deck_marked.png
ZEDQA nb1 PASS marks: Take marked pressed
ZEDQA nb1 PASS marks: both marked things come to the character, from two places
ZEDQA nb1 PASS marks: the unmarked things stay where they were
ZEDQA nb1 PASS stop mid-take: Take all pressed
ZEDQA nb1 stop mid-take: the queue at the stop: ISInventoryTransferAction ZeD_NearbyNext; 1 taken, 9 left; the queue now:
ZEDQA nb1 PASS stop mid-take: the take had begun
ZEDQA nb1 PASS stop mid-take: the rest does not run (nothing queued, things left)
ZEDQA nb1 drops: the faced container is counter A
ZEDQA nb1 PASS drops: the container the character faces is counter A
ZEDQA nb1 PASS drops: a spoon dragged onto the one list
ZEDQA nb1 PASS drops: onto the one list, the spoon lands in the faced container
ZEDQA nb1 PASS drops: a bleach bottle dragged onto the round box
ZEDQA nb1 PASS drops: onto the round box, the bleach lands in the faced container
ZEDQA nb1 PASS drops: a pot let go on the World window's title
ZEDQA nb1 PASS drops: onto the title, the pot lands in the faced container
ZEDQA nb1 No room: counter A filled with 16 Base.Plank, room left for a spoon: false
ZEDQA nb1 PASS No room: a spoon held over the one list reads no room (the faced counter A is full)
ZEDQA nb1 shot nb1_deck_noroom.png
ZEDQA nb1 PASS pad: strip row 1 is the round box
ZEDQA nb1 shot nb1_deck_pad_roundbox.png
ZEDQA nb1 pad: after A the focus is worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 PASS pad: A on row 1 shows the one list
ZEDQA nb1 PASS pad: the focus goes on to the list's first row
ZEDQA nb1 shot nb1_deck_pad_firstrow.png
ZEDQA nb1 pad: A round 1: the list 0, the focus worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 pad: A round 2: the list 0, the focus worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 pad: A round 3: the list 0, the focus worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 pad: A round 4: the list 0, the focus worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 pad: A round 5: the list 0, the focus worldMainInv:invrow:1 (Baseball Bat), the first row Baseball Bat
ZEDQA nb1 PASS pad: A on the round box from another container lands on row 1 every time
ZEDQA nb1 pad: RB from the rows shows in turn: Crate, Cupboard, Cupboard, Floor, round box, Crate, Cupboard
ZEDQA nb1 PASS pad: RB from the rows steps to the next container
ZEDQA nb1 PASS pad: the RB round comes back to the round box
ZEDQA nb1 PASS pad: RB passes the padlocked crate by
ZEDQA nb1 PASS pad X: the pad on the round box
ZEDQA nb1 PASS pad X: X on the round box takes everything in the open places
ZEDQA nb1 PASS pad X: the padlocked crate's pot stays
ZEDQA nb1 PASS Columns again: the round box shown first
ZEDQA nb1 PASS Columns again: the round box is gone from the strip
ZEDQA nb1 PASS Columns again: the window's own pick takes its place
ZEDQA nb1 shot nb1_deck_columns_again.png
ZEDQA nb1 PASS no Lua error while it ran
ZEDQA nb1 84 passed, 0 failed
ZEDQA nb1 VERDICT PASS 84
ZEDQA nb1 DONE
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
