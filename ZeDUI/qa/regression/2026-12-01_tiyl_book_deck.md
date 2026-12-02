# ZeD-UI regression - 2026-12-01 23:53 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-01 23:53:36 |
| Finished | 2026-12-01 23:55:44 (2 min 7 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\tiyl_book_zed.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 39700 to 39704 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39703, 39704)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (5 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | tiyl_book.lua | tiylb | PASS | 16 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 39700 at 23:54:52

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

- go 39701 at 23:55:00

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. tiyl_book.lua (`ZEDQA tiylb`) - PASS, 16 s

- go 39702 at 23:55:05

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA tiylb PASS the game is the throwaway copy with the mod and ZeD | ZeD-Shots-TiylZed
ZEDQA tiylb PASS ZeD's journal book is loaded (ZeD.TIYLJournal)
ZEDQA tiylb the journal key 37 (K)
ZEDQA tiylb before the book: speed 1, paused false, showPausedMessage true
ZEDQA tiylb PASS K opens ZeD's journal book
ZEDQA tiylb PASS and not the mod's own window
ZEDQA tiylb PASS the game pauses while the book is open | speed 0
ZEDQA tiylb PASS the game's Game Paused box is switched off while the book is open | showPausedMessage false
ZEDQA tiylb PASS it opens on Life | 1
ZEDQA tiylb PASS Life: the 3D figure sits inside its frame | frame 193,129 133x201
ZEDQA tiylb PASS Life: the place is a name or coordinates, not a zone's id | The wilderness
ZEDQA tiylb record began: January 8, 1993
ZEDQA tiylb PASS Life: the year reads 1993 (a save's small year counts from 1993) | January 8, 1993
ZEDQA tiylb shot tiylb_deck_01_life
ZEDQA tiylb PASS tab 2 opens | 2
ZEDQA tiylb shot tiylb_deck_02_milestones
ZEDQA tiylb PASS tab 3 opens | 3
ZEDQA tiylb shot tiylb_deck_03_health
ZEDQA tiylb PASS Health: a body part picked shows its injuries | Head
ZEDQA tiylb shot tiylb_deck_04_health_part
ZEDQA tiylb PASS tab 4 opens | 4
ZEDQA tiylb shot tiylb_deck_05_diary
ZEDQA tiylb shot tiylb_deck_06_diary_typed
ZEDQA tiylb PASS Save keeps the entry in the mod's own data | 0 -> 1
ZEDQA tiylb shot tiylb_deck_07_diary_saved
ZEDQA tiylb PASS safe mode closes ZeD's book
ZEDQA tiylb PASS in safe mode the mod's own window opens (not ZeD's book)
ZEDQA tiylb PASS the mod's own Diary has the entry written in ZeD's book
ZEDQA tiylb shot tiylb_deck_08_safe_mode_mod_diary
ZEDQA tiylb PASS Delete asks first
ZEDQA tiylb PASS asking removes nothing yet
ZEDQA tiylb shot tiylb_deck_09_diary_delete_ask
ZEDQA tiylb PASS yes deletes the entry | 0 left
ZEDQA tiylb PASS Escape closes the book with no pause menu | book false, pause false
ZEDQA tiylb PASS pad: RB, RB, LB walk the tabs and Y goes to Life | 2 > 3 > 2 > 1
ZEDQA tiylb PASS pad: B closes the book
ZEDQA tiylb voice reacted: true
ZEDQA tiylb shot tiylb_deck_10_voice_bubble
ZEDQA tiylb design brief: true Drafting a prototype design brief.
ZEDQA tiylb the action's label: Drafting design brief
ZEDQA tiylb shot tiylb_deck_11_design_brief_label
ZEDQA tiylb the guide open: speed 0, showPausedMessage false
ZEDQA tiylb shot tiylb_deck_12_guide_compare
ZEDQA tiylb the guide closed: speed 1, showPausedMessage true
ZEDQA tiylb the global setShowPausedMessage(false) called: true
ZEDQA tiylb shot tiylb_deck_13_paused_box_global_probe
ZEDQA tiylb the journal item: ThisIsYourLife.PreservedJournal
ZEDQA tiylb the character dies (throwaway save)
ZEDQA tiylb PASS the death preserved the journal (its item carries the archive)
ZEDQA tiylb PASS the preserved journal's Read opens ZeD's book on that life
ZEDQA tiylb shot tiylb_deck_14_archive_life
ZEDQA tiylb PASS the preserved Diary is read only (no text boxes, New adds nothing) | boxes false, entries 0 -> 0
ZEDQA tiylb shot tiylb_deck_15_archive_diary
ZEDQA tiylb end: 27 pass, 0 fail
ZEDQA tiylb VERDICT PASS 27
ZEDQA tiylb DONE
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
