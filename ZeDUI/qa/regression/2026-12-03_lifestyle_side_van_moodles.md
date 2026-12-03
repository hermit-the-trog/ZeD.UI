# ZeD-UI regression - 2026-12-03 15:05 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-03 15:05:13 |
| Finished | 2026-12-03 15:07:29 (2 min 15 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_side_van.txt (1 scripts) |
| Result | **0/1 pass**, 0 warn, 1 fail, 0 timeout |
| Go numbers | 40403 to 40405 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40404, 40405)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | lifestyle_side.lua | lss | **FAIL** | 28 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. lifestyle_side.lua (`ZEDQA lss`) - FAIL, 28 s

- go 40403 at 15:06:36
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] run #1 ok=true
ZEDQA lss PASS the game is a throwaway copy with the mod | ZeD-Shots-LsVan, ZeD false
ZEDQA lss PASS Lifestyle: Hobbies is loaded | LSMoodleManager true, LSUtil true, LSAmbtMng true
ZEDQA lss 0. the mod's sandbox switches: Music true, Hygiene true, Art true, Ambitions true
ZEDQA lss PASS 0. the mod's things are given | 7 items
ZEDQA lss 1. the mod's moodles lit: 35 of 35 (the mod's own column spans 3782,178 to 3830,2198)
ZEDQA lss PASS 1. the mod's moodles show | 35 showing
ZEDQA lss FAIL 1. the mod's moodles are on the screen | ISMoodles 3782,2150 48x48 visible true
ZEDQA lss PASS 1. the mod's beauty score icon is on the screen | LSBeautyScoreIcon 3765,2040 32x32 visible true
ZEDQA lss shot lssv_01_moodles_hud
ZEDQA lss shot lssv_02_inventory
ZEDQA lss 3. the guitar's menu: 12 rows: Practice Acoustic Guitar | Debug - Learn All | Equip Primary | Equip Secondary | Craft | Unequip | Drop | Place Item | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes
ZEDQA lss PASS 3. the guitar's menu has the mod's Practice Acoustic Guitar | Practice Acoustic Guitar
ZEDQA lss shot lssv_03_menu_guitar
ZEDQA lss 3. the perfume's menu: 13 rows: Apply Fragrance | Equip Primary | Equip Secondary | Fluid | Fluid > Container Info | Fluid > Transfer Liquid | Fluid > Empty | Drop | Place Item | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes
ZEDQA lss PASS 3. the perfume's menu has the mod's Apply Fragrance | Apply Fragrance
ZEDQA lss shot lssv_04_menu_perfume
ZEDQA lss 3. the spiffo's menu: 10 rows: Spiffo | Spiffo > Play with toy | Equip Primary | Equip Secondary | Drop | Place Item | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes
ZEDQA lss PASS 3. the spiffo's menu has the mod's Play with toy | Spiffo > Play with toy
ZEDQA lss shot lssv_05_menu_spiffo
ZEDQA lss 3. the sheet_music's menu: 9 rows: Can't make sense of this book | Equip Primary | Equip Secondary | Drop | Place Item | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes
ZEDQA lss PASS 3. the sheet_music's menu has the mod's Learn Songs (or Can't make sense of this book) | Can't make sense of this book
ZEDQA lss shot lssv_06_menu_sheet_music
ZEDQA lss 4. the emote wheel: 6 slices: Friendly | Hostile | Group | Signal | Shout | Ambitions
ZEDQA lss PASS 4. the emote wheel has the mod's Ambitions | there
ZEDQA lss shot lssv_07_emote_wheel
ZEDQA lss PASS 5. the mod's Ambitions window opens on the screen | LSAmbitionsMenu 1420,730 650x650 visible true
ZEDQA lss shot lssv_08_ambitions
ZEDQA lss PASS 5. the mod's note shows on the screen | LSNote 3180,382 560x223 visible true
ZEDQA lss shot lssv_09_note
ZEDQA lss PASS 5. the mod's wardrobe question opens on the screen | WardrobeConfirm 1760,950 320x260 visible true
ZEDQA lss shot lssv_10_wardrobe_question
ZEDQA lss 6. the Lifestyle skills: Music 1, Art 1, Dancing 1, Meditation 1, Cleaning 0
ZEDQA lss shot lssv_11_skills
ZEDQA lss PASS 7. practicing the guitar runs | PlayInstrumentTraining
ZEDQA lss 7. the action PlayInstrumentTraining: the mod's progress bar nil; ZeD's words nil, ZeD's bar nil
ZEDQA lss shot lssv_12_practicing_guitar
ZEDQA lss end: 14 pass, 1 fail
ZEDQA lss VERDICT FAIL 1
ZEDQA lss DONE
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
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "CleaningLiquid001"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Sponge"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Violin"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "RemoteCraftedV1"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Chainsaw"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Geometry"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Materials"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "Mesh"
    1x ERROR: General f:N at ImportedSkeleton.collectBoneFrames > Could not find bone index for node name: "ObjectCapture"
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
