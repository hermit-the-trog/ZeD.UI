# ZeD-UI regression - 2026-12-01 16:14 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-01 16:14:10 |
| Finished | 2026-12-01 16:16:22 (2 min 11 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC1 1abdfefce2 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\tiyl_game_van.txt (1 scripts) |
| Result | **0/1 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 39292 to 39294 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 39293, 39294)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (2 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | tiyl_game.lua | tiylg | **FAIL** | 28 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. tiyl_game.lua (`ZEDQA tiylg`) - FAIL, 28 s

- go 39292 at 16:15:29
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] run #1 ok=true
ZEDQA tiylg PASS the game is a throwaway copy with the mod | ZeD-Shots-TiylVan, ZeD false
ZEDQA tiylg PASS This Is Your Life is loaded
ZEDQA tiylg PASS the Survivor Journal opens
ZEDQA tiylg journal page 1 (1)
ZEDQA tiylg shot tiylgv_01_journal_page_1
ZEDQA tiylg journal page 2 (2)
ZEDQA tiylg shot tiylgv_02_journal_page_2
ZEDQA tiylg journal page 3 (3)
ZEDQA tiylg shot tiylgv_03_journal_page_3
ZEDQA tiylg journal page 4 (4)
ZEDQA tiylg shot tiylgv_04_journal_page_4
ZEDQA tiylg PASS the Riverside Survey opens
ZEDQA tiylg shot tiylgv_05_riverside_survey
ZEDQA tiylg PASS a milestone pop-up is queued (the mod's first milestone) | survive_1_day
ZEDQA tiylg shot tiylgv_06_milestone_popup
ZEDQA tiylg abilities in this version: false, hotbar false
ZEDQA tiylg PASS the ability slot draws on its own (the game never shows it in this version)
ZEDQA tiylg shot tiylgv_07_ability_slot
ZEDQA tiylg This Is Your Voice on: true
ZEDQA tiylg PASS the voice engine speaks a line (very_hungry)
ZEDQA tiylg shot tiylgv_08_voice_line
ZEDQA tiylg design brief: true true Drafting a prototype design brief.
ZEDQA tiylg PASS the design brief starts (TIYL.DesignBrief.begin) | Drafting a prototype design brief.
ZEDQA tiylg shot tiylgv_09_design_brief_action
ZEDQA tiylg FAIL the design brief made a schematic | nil
ZEDQA tiylg shot tiylgv_10_design_brief_study_option
ZEDQA tiylg end: 8 pass, 1 fail
ZEDQA tiylg VERDICT FAIL 1
ZEDQA tiylg DONE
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
