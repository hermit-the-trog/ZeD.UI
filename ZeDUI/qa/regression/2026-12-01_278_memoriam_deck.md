# ZeD-UI regression - 2026-12-01 14:44 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-01 14:44:50 |
| Finished | 2026-12-01 14:46:32 (1 min 42 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\zedqa_278_memoriam.txt (3 scripts) |
| Result | **2/3 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 39258 to 39260 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- -KeepOpen: the game was left running; run pzrestorewin.ps1 after closing it
- -KeepOpen: options.ini still has the run's fontSize=2
- -KeepOpen: ZeD settings are still the test's; the director's file is %USERPROFILE%\Zomboid\Lua\zedqa_modoptions_keep.ini

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | zedqa_278_memoriam.lua | q278 | **FAIL** | 14 |  | 1 Java exception(s) in the log |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 39258 at 14:46:05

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

- go 39259 at 14:46:10

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. zedqa_278_memoriam.lua (`ZEDQA q278`) - FAIL, 14 s

- go 39260 at 14:46:15
- 1 Java exception(s) in the log

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA q278 start (29 steps)
[ZeD.QA] run #3 ok=true
ZEDQA q278 PASS the game is the throwaway copy (the character will die) | ZeD-Shots-Memoriam
ZEDQA q278 before: kills 332
ZEDQA q278 killed with Base.Axe: true   (x2)
ZEDQA q278 killed with Base.Hammer: true
ZEDQA q278 killed with Base.KitchenKnife: true
ERROR: General f:1415> Lua((MOD:ZeD-GUI)).pcall> Exception thrown
    java.lang.RuntimeException: Object tried to call nil in pcall at KahluaUtil.fail(KahluaUtil.java:100).
    Lua((MOD:ZeD-GUI)).pcall(QABridge.lua:92)
    Lua((MOD:ZeD-GUI)).step(QABridge.lua:92)
    Lua((MOD:ZeD-GUI)).tick(QABridge.lua:74)
ZEDQA q278 staged: skill book true, literature true, recipe true
ZEDQA q278 the game before the death: kills 336 (Axe 2, Other 295, SmallBlade 1, SmallBlunt 1), recipes 254, skill books 1, literature 71, survivor kills 0, by a fall false, hours 540.8477168357426, Carpentry 3, Cooking 2
ZEDQA q278 PASS four kills made (axe 2, hammer 1, knife 1) | 332 -> 336
ZEDQA q278 the character dies
ZEDQA q278 PASS the death alert is up and answers | true, wait over true
ZEDQA q278 PASS the death kept a report (Pay your respects has one)
ZEDQA q278 the report: Angel Cross, kills 336, recipes 254, books 1, lit 71, survK nil, fall nil, hrs 540.8484539419783, town nil, fav Baseball Bat
ZEDQA q278 PASS report: the kills in all match the game's | 336 = 336
ZEDQA q278 PASS report: the kills by kind match the game's (axe, hammer, knife among them) | Axe 2, SmallBlunt 1, SmallBlade 1
ZEDQA q278 PASS report: recipes known match | 254 = 254
ZEDQA q278 PASS report: skill books read through match (getAlreadyReadBook, seen live) | 1 = 1
ZEDQA q278 PASS report: literature read matches (getReadLiterature, seen live) | 71 = 71
ZEDQA q278 PASS report: survivor kills match (getSurvivorKills, seen live) | nil = 0
ZEDQA q278 PASS report: killed by a fall matches (isKilledByFall, seen live) | nil / false
ZEDQA q278 PASS report: hours survived match | 540.8484539419783 ~ 540.8477168357426
ZEDQA q278 PASS report: every skill above 0 at the game's level | 6 of 6
ZEDQA q278 PASS report: Cooking raised for the run is in it | Cooking 2 = 2
ZEDQA q278 PASS the row: Pay your respects leftmost, before Shut down | respects, quit, menu, restart
ZEDQA q278 shot q278_alert
ZEDQA q278 PASS pad: A before any walk presses Restart (the default) | 1 restart(s)
ZEDQA q278 PASS pad: X is Main menu, unchanged | 1 menu press(es)
ZEDQA q278 PASS pad: B asks Shut down's question, unchanged
ZEDQA q278 PASS pad: B again cancels the question
ZEDQA q278 PASS pad: Right lands on Restart, Left walks Main menu, Shut down, Pay your respects and stops there | restart > menu > quit > respects > respects
ZEDQA q278 PASS pad: A on Pay your respects opens the In Memoriam window
ZEDQA q278 PASS pad: and Restart did not run | 1 restart(s)
ZEDQA q278 shot q278_window_dark
ZEDQA q278 shot q278_window_light
ZEDQA q278 shot q278_window_hc
ZEDQA q278 copied (1222 characters, 54 lines):
    In Memoriam
    Angel Cross
    December 16, -1 to January 8, 0 | 22 days
    Before the Knox Event, Angel Cross made a living as Mechanic. He held out for 22 days. He died on January 8, 0.
    He put down 336 of the dead. Other accounted for 295 of them. His favorite weapon was Baseball Bat.
    Of everything he learned, Mechanics went furthest: level 10. He read 72 books and magazines. He knew 254 recipes. He landed 2 fish.
    Life Facts
    Serving: one survivor
    ----------------
    Days survived: 22
    First day: December 16, -1
    Last day: January 8, 0
    ----------------
    Zombies killed: 336
    Other: 295
    Vehicle: 23
    Fire: 14
    Axe: 2
    Short Blunt: 1
    Short Blade: 1
    Profession: Mechanic
    Traits
    Dextrous
    Fast Reader
    Hearty Appetite
    High Weight
    Prone to Illness
    Reluctant Fighter
    Slow Healer
    Smoker
    Speed Demon
    Strong
    Vehicle Knowledge
    Skills: level
    Mechanics: 10
    Strength: 9
    Fitness: 5
    Cooking: 2
    Reloading: 1
    Welding: 1
    Recipes known: 254
    Books read: 72
    Skill books: 1
    Other reading: 71
    Favorite weapon: Baseball Bat
    Fish landed: 2
    Weight at death: 87 kg
    Place of death: 925 x 13040
    ----------------
    Every number is from the game or ZeD's own count. ZeD keeps this report after the save is gone.
ZEDQA q278 PASS Copy puts the report on the clipboard | 1222 characters
ZEDQA q278 PASS Copy: the text has the name and the kills
ZEDQA q278 PASS Copy: plain text (no markup)
ZEDQA q278 PASS Copy shows its check (the copied mark's time is set)
ZEDQA q278 PASS Return closes only the window (the alert still up)
ZEDQA q278 PASS Return: Restart did not run | 1 restart(s)
ZEDQA q278 PASS closing the window puts the pad's focus back on Pay your respects | respects
ZEDQA q278 PASS Escape closes only the window (the alert up, Restart never run) | 1 restart(s)
ZEDQA q278 PASS the row in DE: all four buttons inside the alert, none over another | 4 buttons, alert 450 px
ZEDQA q278 shot q278_row_de
ZEDQA q278 PASS the row in RU: all four buttons inside the alert, none over another | 4 buttons, alert 450 px
ZEDQA q278 shot q278_row_ru
ZEDQA q278 PASS the row in FR: all four buttons inside the alert, none over another | 4 buttons, alert 450 px
ZEDQA q278 shot q278_row_fr
ZEDQA q278 stubs and words put back; the alert stays up for the run script
ZEDQA q278 end: 33 pass, 0 fail, 0 skipped
ZEDQA q278 VERDICT PASS 33
ZEDQA q278 DONE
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
