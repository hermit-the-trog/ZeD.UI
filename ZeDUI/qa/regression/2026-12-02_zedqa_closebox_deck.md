# ZeD-UI regression - 2026-12-02 00:48 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-02 00:48:41 |
| Finished | 2026-12-02 00:50:48 (2 min 7 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zedqa_closebox_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39784 to 39788 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39787, 39788)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zedqa_closebox.lua | cbx | PASS | 17 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39784 at 00:49:56

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.0 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 39785 at 00:50:02

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zedqa_closebox.lua (`ZEDQA cbx`) - PASS, 17 s

- go 39786 at 00:50:06

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA cbx PASS the game is the throwaway copy | ZeD-Shots-TiylZed
ZEDQA cbx PASS the close box atom is there (AtomExtensions popClose*)
ZEDQA vp cbx player=925,13040 grid=15 chunks (120 tiles) loaded x 864-984 y 12984-13104 sq=917,13030 dist=13.5 chunk=true inMap=true car=Base.ModernCarLightsMeadeSheriff at 917.0,13030.0 dist=13.5 vehicles=9
ZEDQA car cbx Base.CarLightsPolice spawned on spot 11 (917,13030)
ZEDQA cbx PASS a police car beside the character, the character in the driver's seat | nil
ZEDQA cbx PASS the car radio up close: it opens and draws its close box | ZeD_CarRadio, drawn frames 3
ZEDQA cbx PASS the car radio up close: the box is inside the panel | box 0,0 10x10 on a 500x152 panel
ZEDQA cbx PASS the car radio up close: at the top-left | 0,0
ZEDQA cbx the car radio up close on screen at 534,464
ZEDQA cbx shot cbx_deck_01_the_car_radio_up_close
ZEDQA cbx shot cbx_deck_02_the_car_radio_up_close_later
ZEDQA cbx PASS the car radio up close: a press on the box let go off it does not close
ZEDQA cbx PASS the car radio up close: a press and a release on the box close it
ZEDQA cbx PASS the car radio up close: B still closes it
ZEDQA cbx PASS the car radio up close: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx PASS the siren controller: it opens and draws its close box | ZeD_SirenController, drawn frames 3
ZEDQA cbx PASS the siren controller: the box is inside the panel | box 0,0 10x10 on a 440x162 panel
ZEDQA cbx PASS the siren controller: at the top-left | 0,0
ZEDQA cbx the siren controller on screen at 594,454
ZEDQA cbx shot cbx_deck_03_the_siren_controller
ZEDQA cbx shot cbx_deck_04_the_siren_controller_later
ZEDQA cbx PASS the siren controller: a press on the box let go off it does not close
ZEDQA cbx PASS the siren controller: a press and a release on the box close it
ZEDQA cbx PASS the siren controller: B still closes it
ZEDQA cbx PASS the siren controller: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx PASS the seat pop-out: it opens and draws its close box | ZeD_SeatPopout, drawn frames 3
ZEDQA cbx PASS the seat pop-out: the box is inside the panel | box 68,0 10x10 on a 361x345 panel
ZEDQA cbx PASS the seat pop-out: at the top-left | 68,0
ZEDQA cbx the seat pop-out on screen at 120,362
ZEDQA cbx shot cbx_deck_05_the_seat_pop_out
ZEDQA cbx shot cbx_deck_06_the_seat_pop_out_later
ZEDQA cbx PASS the seat pop-out: a press on the box let go off it does not close
ZEDQA cbx PASS the seat pop-out: a press and a release on the box close it
ZEDQA cbx PASS the seat pop-out: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx PASS out of the car, the car taken away
ZEDQA cbx PASS the radio's face popped out: it opens and draws its close box | ZeD_TwoWayFull, drawn frames 3
ZEDQA cbx PASS the radio's face popped out: the box is inside the panel | box 0,0 10x10 on a 337x216 panel
ZEDQA cbx PASS the radio's face popped out: at the top-left | 0,0
ZEDQA cbx the radio's face popped out on screen at 704,321
ZEDQA cbx shot cbx_deck_07_the_radio_s_face_popped_out
ZEDQA cbx shot cbx_deck_08_the_radio_s_face_popped_out_later
ZEDQA cbx PASS the radio's face popped out: a press on the box let go off it does not close
ZEDQA cbx PASS the radio's face popped out: a press and a release on the box close it
ZEDQA cbx PASS the radio's face popped out: B still closes it
ZEDQA cbx PASS the radio's face popped out: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx PASS the radio's face opens at its saved dragged place (the panel's top-left, the box on it) | at 150,113, saved 150,113
ZEDQA cbx saved place: box at 150,113, the face 12 px lower (the lid)
ZEDQA cbx shot cbx_deck_09_radio_face_saved_place
ZEDQA cbx PASS the Survival Guide book: it opens and draws its close box | ZeD_GuideBook, drawn frames 3
ZEDQA cbx PASS the Survival Guide book: the box is inside the panel | box 128,61 10x10 on a 1280x800 panel
ZEDQA cbx PASS the Survival Guide book: at the top-left (of the book on its full-screen panel) | 128,61
ZEDQA cbx the Survival Guide book on screen at 128,61
ZEDQA cbx shot cbx_deck_10_the_survival_guide_book
ZEDQA cbx shot cbx_deck_11_the_survival_guide_book_later
ZEDQA cbx PASS the Survival Guide book: a press on the box let go off it does not close
ZEDQA cbx PASS the Survival Guide book: a press and a release on the box close it
ZEDQA cbx PASS the Survival Guide book: B still closes it
ZEDQA cbx PASS the Survival Guide book: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx PASS the This Is Your Life journal: it opens and draws its close box | ZeD_TIYLBook, drawn frames 3
ZEDQA cbx PASS the This Is Your Life journal: the box is inside the panel | box 141,55 10x10 on a 1280x800 panel
ZEDQA cbx PASS the This Is Your Life journal: at the top-left (of the book on its full-screen panel) | 141,55
ZEDQA cbx the This Is Your Life journal on screen at 141,55
ZEDQA cbx shot cbx_deck_12_the_this_is_your_life_journal
ZEDQA cbx shot cbx_deck_13_the_this_is_your_life_journal_later
ZEDQA cbx PASS the This Is Your Life journal: a press on the box let go off it does not close
ZEDQA cbx PASS the This Is Your Life journal: a press and a release on the box close it
ZEDQA cbx PASS the This Is Your Life journal: B still closes it
ZEDQA cbx PASS the This Is Your Life journal: Escape still closes it, no pause menu | open false, pause false
ZEDQA cbx end: 46 pass, 0 fail
ZEDQA cbx VERDICT PASS 46
ZEDQA cbx DONE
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
