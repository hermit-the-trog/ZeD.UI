# ZeD-UI regression - 2026-12-02 00:40 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-02 00:40:23 |
| Finished | 2026-12-02 00:43:06 (2 min 43 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\tiyl_windows_zed.txt (4 scripts) |
| Result | **3/4 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 39767 to 39772 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39771, 39772)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (4 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zedqa_goto_westpoint.lua | gowp | PASS | 15 |  |  |
| 4 | tiyl_windows.lua | tiylw | **FAIL** | 36 |  | 1 Java exception(s) in the log |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39767 at 00:41:37

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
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

- go 39768 at 00:41:43

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zedqa_goto_westpoint.lua (`ZEDQA gowp`) - PASS, 15 s

- go 39769 at 00:41:47

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA gowp PASS the character is in the West Point kitchen | 12029,7084
ZEDQA gowp VERDICT PASS 1
ZEDQA gowp DONE
```

### 4. tiyl_windows.lua (`ZEDQA tiylw`) - FAIL, 36 s

- go 39770 at 00:42:06
- 1 Java exception(s) in the log

```text
[ZeD.QA] state #4 speed=1 paused=false player=12029,7084 grid=19 inCar=false vehicles=19 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #4 ok=true
ZEDQA tiylw PASS the game is the throwaway copy with the mod and ZeD | ZeD-Shots-TiylZed
ZEDQA tiylw PASS ZeD's survey card is hooked on the mod's open
ZEDQA tiylw PASS ZeD's milestone notice is hooked on the mod's note
ZEDQA tiylw survey file lines before: 0
ZEDQA tiylw PASS the mod's open brings up ZeD's survey card
ZEDQA tiylw PASS and not the mod's own window
ZEDQA tiylw PASS the card is inside the screen | 1553,568 735x1025
ZEDQA tiylw shot tiylw_4k_01_survey
ZEDQA tiylw PASS a category radio picks its category | 3 (road)
ZEDQA tiylw PASS typing: the three fields hold their words | QA porch / QA-4k-1 / QA check, Dec 1
ZEDQA tiylw shot tiylw_4k_02_survey_typed
ZEDQA tiylw PASS pad: Down, Down from the first radio is the third | cat3
ZEDQA tiylw PASS pad: A on a radio picks it | 4
ZEDQA tiylw shot tiylw_4k_03_survey_pad_radio
ZEDQA tiylw PASS pad: the walk ends on Capture point | capture
ZEDQA tiylw PASS pad: Left along the band to Close | close
ZEDQA tiylw shot tiylw_4k_04_survey_pad_capture
ZEDQA tiylw status: Saved QA-4k-1 at 12029, 7084, 0
ZEDQA tiylw PASS Capture point saves the card's point (the mod's status words) | Saved QA-4k-1 at 12029, 7084, 0
ZEDQA tiylw shot tiylw_4k_05_survey_captured
ZEDQA tiylw PASS Escape shuts the card with no pause menu | card false, pause false
ZEDQA tiylw shot tiylw_4k_06_survey_escape
ZEDQA tiylw PASS safe mode: the mod's own survey window | TIYLRiversideSurvey
ZEDQA tiylw shot tiylw_4k_07_survey_safe_mode
ZEDQA tiylw PASS the mod's milestones are there | 31
ERROR: General f:2439 at KahluaThread.flushErrorMessage > -------------------------------------------------------------
    attempted index: items of non-table: null
ERROR: General f:2439> Lua((MOD:ZeD-GUI)).pcall> Exception thrown
    java.lang.RuntimeException: attempted index: items of non-table: null at KahluaThread.tableget(KahluaThread.java:1417).
    Lua((MOD:ZeD-GUI)).pcall(QABridge.lua:201)
    Lua((MOD:ZeD-GUI)).step(QABridge.lua:201)
    Lua((MOD:ZeD-GUI)).tick(QABridge.lua:316)
ZEDQA tiylw three milestones queued: survive_1_day, survive_7_days, survive_30_days
ZEDQA tiylw shot tiylw_4k_08_milestone_1
ZEDQA tiylw shot tiylw_4k_09_milestone_2
ZEDQA tiylw shot tiylw_4k_10_milestone_3
ZEDQA tiylw PASS three milestones queued: three balloons, one after another | First Night (1 / 1 days) ; One Week Later (7 / 7 days) ; Settling In (30 / 30 days)
ZEDQA tiylw PASS one balloon at a time | most at once 1
ZEDQA tiylw PASS balloon 1 stays about as long as the mod's note (4750 ms) | 4728 ms
ZEDQA tiylw PASS balloon 2 stays about as long as the mod's note (4750 ms) | 4741 ms
ZEDQA tiylw PASS balloon 3 stays about as long as the mod's note (4750 ms) | 4746 ms
ZEDQA tiylw PASS the balloon is off the screen's middle | 0,0 1x1
ZEDQA tiylw PASS each milestone leaves a line in Messages | 0 -> 3
ZEDQA tiylw PASS a fourth milestone's balloon
ZEDQA tiylw clicked the balloon at 0,0
ZEDQA tiylw PASS a click on the balloon opens the journal on Milestones | book true, page 2
ZEDQA tiylw PASS the clicked balloon goes
ZEDQA tiylw shot tiylw_4k_11_milestone_click_journal
ZEDQA tiylw PASS safe mode: the mod's own milestone note | TIYLMilestoneNotice
ZEDQA tiylw shot tiylw_4k_12_milestone_safe_mode
ZEDQA tiylw safe mode back to 1
ZEDQA tiylw end: 27 pass, 0 fail
ZEDQA tiylw VERDICT PASS 27
ZEDQA tiylw DONE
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
