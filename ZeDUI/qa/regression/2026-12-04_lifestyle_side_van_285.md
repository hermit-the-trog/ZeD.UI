# ZeD-UI regression - 2026-12-04 12:13 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-04 12:13:18 |
| Finished | 2026-12-04 12:16:48 (3 min 29 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_workbench_van.txt (1 scripts) |
| Result | **1/1 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40695 to 40697 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40696, 40697)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (1 written by the run removed, 1 restored)
- mod_storage\zedqashim put back as found (1 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | lifestyle_workbench.lua | lsi | PASS | 12 |  |  |

## Scripts

### 1. lifestyle_workbench.lua (`ZEDQA lsi`) - PASS, 12 s

- go 40695 at 12:15:56

```text
[ZeD.QA] run #1 ok=true
ZEDQA lsi PASS the game with the mod's invention workbench (ZeD off: the mod alone) | the mod's true, ZeD's false
ZEDQA lsi PASS an empty invention workbench by the character (the mod's LS_Inventions_5) | its names Invention / Station
ZEDQA lsi the character's Inventing level ?; the mod's moods true
ZEDQA lsi PASS M1. the workbench's menu has the mod's Research and Production | Research true, Production true
ZEDQA lsi M1. inventions known at the start: 0
ZEDQA lsi PASS M1. with nothing invented both are off | Research off true, Production off true
ZEDQA lsi PASS M1. Research says why (the mod's words) | Must invent a complex gadget first.
ZEDQA lsi shot lsiv_01_menu_nothing_known
ZEDQA lsi PASS M2. the mod's debug entry Learn All is there (debug game)
ZEDQA lsi PASS M2. Learn All taught the inventions | 0 -> 79
ZEDQA lsi PASS M2. then Research and Production are on | Research off false, Production off false
ZEDQA lsi shot lsiv_02_menu_known
ZEDQA lsi PASS V1. the mod's Research window opens | 1 showing
ZEDQA lsi shot lsiv_03_mod_research
ZEDQA lsi V1. its picker: 1 showing
ZEDQA lsi shot lsiv_04_mod_research_picker
ZEDQA lsi PASS V2. the mod's Production window opens | 1 showing
ZEDQA lsi shot lsiv_05_mod_production
ZEDQA lsi shot lsiv_06_mod_production_picker
ZEDQA lsi PASS V3. Set-up for Inventing over a project shows the mod's question panel | 1 showing
ZEDQA lsi shot lsiv_07_mod_abandon_question
ZEDQA lsi end: 11 pass, 0 fail
ZEDQA lsi VERDICT PASS 11
ZEDQA lsi DONE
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
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "CleaningLiquid001"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Sponge"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Violin"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "RemoteCraftedV1"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Chainsaw"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Geometry"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Materials"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Mesh"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "ObjectCapture"
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
