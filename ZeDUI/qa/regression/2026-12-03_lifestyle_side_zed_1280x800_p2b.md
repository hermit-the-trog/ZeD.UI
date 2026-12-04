# ZeD-UI regression - 2026-12-03 16:23 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-03 16:23:59 |
| Finished | 2026-12-03 16:26:52 (2 min 52 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_popups_zed.txt (4 scripts) |
| Result | **2/4 pass**, 0 warn, 2 fail, 0 timeout |
| Go numbers | 40479 to 40484 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40483, 40484)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_side.lua | lss | **FAIL** | 20 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |
| 4 | lifestyle_popups.lua | lsp | **FAIL** | 27 |  | 2 ERR line(s); its own checks failed (VERDICT FAIL) |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 40479 at 16:25:24

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=15 inCar=false vehicles=28 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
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

- go 40480 at 16:25:33

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_side.lua (`ZEDQA lss`) - FAIL, 20 s

- go 40481 at 16:25:37
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA lss PASS the game is a throwaway copy with the mod | ZeD-Shots-LsZed, ZeD true
ZEDQA lss PASS Lifestyle: Hobbies is loaded | LSMoodleManager true, LSUtil true, LSAmbtMng true
ZEDQA lss 0. the mod's sandbox switches: Music true, Hygiene true, Art true, Ambitions true
ZEDQA lss PASS 0. the mod's things are given | 7 items
ZEDQA lss 1. the mod's moodles lit: 0 of 35 (the mod's own column spans nothing)
ZEDQA lss PASS 1. the mod's beauty score icon is on the screen | LSBeautyScoreIcon 1205,680 32x32 visible true
ZEDQA lss shot lssz_01_moodles_hud
ZEDQA lss PASS 1b. all the mod's lit moodles are in ZeD's column | 35 of 35 (the game's 1)
ZEDQA lss PASS 1b. the mod's moodles come after the game's | first LS 2, last game 1
ZEDQA lss PASS 1b. the mod's own column is hidden | none showing
ZEDQA lss PASS 1b. ZeD's moodle stack is on the screen | bottom at 36,631 1208x106, 36 in it, 2 rows of 21
ZEDQA lss 1b. Zen's balloon: Zen | A clear mind and a centered chi will help you improve your body faster. Namaste!
ZEDQA lss PASS 1b. each of the mod's moodles shows the level the mod gives it | all match
ZEDQA lss PASS 1b. each balloon has the mod's own words | all have
ZEDQA lss shot lssz_02_moodles_zed_column
ZEDQA lss PASS 1b. ZeD setup's bottom row takes the moodles | bottom
ZEDQA lss PASS 1b. in the bottom row the mod's moodles follow the game's | 35 LS, first at 2, last game 1
ZEDQA lss 1b. the bottom row: bottom at 36,631 1208x106, 36 in it, 2 rows of 21
ZEDQA lss PASS 1b. the bottom row is on the screen | bottom at 36,631 1208x106, 36 in it, 2 rows of 21
ZEDQA lss shot lssz_03_moodles_bottom_row
ZEDQA lss PASS 1b. the right-hand column is on the screen | right at 1048,194 222x512, 36 in it, 4 columns of 9
ZEDQA lss PASS 1b. the right-hand column is under the watch and above the belt | watch bottom 186
ZEDQA lss shot lssz_04_moodles_right_column
ZEDQA lss PASS 1b. Zen rising shows its moodle notice | LS:Zen in the notices
ZEDQA lss shot lssz_05_moodle_notice_zen
ZEDQA lss shot lssz_06_inventory
ZEDQA lss 3. the guitar's menu: 21 rows: Practice Acoustic Guitar | Debug - Learn All | Equip Primary | Equip Secondary | Craft | Unequip | Drop | Place Item | Put in Container (Corpse) | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes | Move to | Move to > Corpse | Move to > Fanny Pack | Move to > Leather Satchel | Move to > Military Backpack | Move to > Floor | Rename | Pin to title bar
ZEDQA lss PASS 3. the guitar's menu has the mod's Practice Acoustic Guitar | Practice Acoustic Guitar
ZEDQA lss PASS 3. ZeD draws the guitar's menu | 17 rows in ZeD's menu
ZEDQA lss shot lssz_07_menu_guitar
ZEDQA lss 3. the perfume's menu: 22 rows: Apply Fragrance | Equip Primary | Equip Secondary | Fluid | Fluid > Container Info | Fluid > Transfer Liquid | Fluid > Empty | Drop | Place Item | Put in Container (Corpse) | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes | Move to | Move to > Corpse | Move to > Fanny Pack | Move to > Leather Satchel | Move to > Military Backpack | Move to > Floor | Rename | Pin to title bar
ZEDQA lss PASS 3. the perfume's menu has the mod's Apply Fragrance | Apply Fragrance
ZEDQA lss PASS 3. ZeD draws the perfume's menu | 15 rows in ZeD's menu
ZEDQA lss shot lssz_08_menu_perfume
ZEDQA lss 3. the spiffo's menu: 18 rows: Spiffo | Spiffo > Play with toy | Equip Primary | Equip Secondary | Drop | Place Item | Put in Container (Corpse) | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes | Move to | Move to > Corpse | Move to > Fanny Pack | Move to > Leather Satchel | Move to > Military Backpack | Move to > Floor | Rename
ZEDQA lss PASS 3. the spiffo's menu has the mod's Play with toy | Spiffo > Play with toy
ZEDQA lss PASS 3. ZeD draws the spiffo's menu | 13 rows in ZeD's menu
ZEDQA lss shot lssz_09_menu_spiffo
ZEDQA lss 3. the sheet_music's menu: 17 rows: Can't make sense of this book | Equip Primary | Equip Secondary | Drop | Place Item | Put in Container (Corpse) | More | More > Favorite | More > Set Unwanted | More > Set to be Unusable in Recipes | Move to | Move to > Corpse | Move to > Fanny Pack | Move to > Leather Satchel | Move to > Military Backpack | Move to > Floor | Rename
ZEDQA lss PASS 3. the sheet_music's menu has the mod's Learn Songs (or Can't make sense of this book) | Can't make sense of this book
ZEDQA lss PASS 3. ZeD draws the sheet_music's menu | 13 rows in ZeD's menu
ZEDQA lss shot lssz_10_menu_sheet_music
ZEDQA lss 4. the emote wheel: 6 slices: Friendly | Hostile | Group | Signal | Shout | Ambitions
ZEDQA lss PASS 4. the emote wheel has the mod's Ambitions | there
ZEDQA lss shot lssz_11_emote_wheel
ZEDQA lss PASS 5. the mod's Ambitions window opens on the screen | LSAmbitionsMenu 140,50 650x650 visible true
ZEDQA lss shot lssz_12_ambitions
ZEDQA lss FAIL 5. with ZeD's Messages catch on, the mod's note is kept in Messages | the mod's note does not show, the line false
ZEDQA lss shot lssz_13_note
ZEDQA lss PASS 5. the mod's wardrobe question opens on the screen | WardrobeConfirm 480,270 320x260 visible true
ZEDQA lss shot lssz_14_wardrobe_question
ZEDQA lss PASS 6. a Lifestyle skill switched off in the sandbox leaves ZeD's Skills tab | Art listed: switch on true, off false
ZEDQA lss 6. the Lifestyle skills: Music 1, Art 1, Dancing 1, Meditation 1, Cleaning 0
ZEDQA lss shot lssz_15_skills
ZEDQA lss PASS 7. practicing the guitar runs | PlayInstrumentTraining
ZEDQA lss 7. the action PlayInstrumentTraining: the mod's progress bar nil; ZeD's words PRACTICING, ZeD's bar PRACTICING
ZEDQA lss PASS 7. ZeD's action bar names the mod's practicing | PRACTICING / PRACTICING
ZEDQA lss shot lssz_16_practicing_guitar
ZEDQA lss end: 30 pass, 1 fail
ZEDQA lss VERDICT FAIL 1
ZEDQA lss DONE
```

### 4. lifestyle_popups.lua (`ZEDQA lsp`) - FAIL, 27 s

- go 40482 at 16:26:01
- 2 ERR line(s)
- its own checks failed (VERDICT FAIL)

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #4 ok=true
ZEDQA lsp PASS the game is the throwaway copy with ZeD and the mod | ZeD-Shots-LsZed, ZeD's Lifestyle support true
ZEDQA lsp PASS Lifestyle: Hobbies is loaded
ZEDQA lsp 0. Messages catch was 2, the mod let pop up false; the mod's name Lifestyle: Hobbies
ZEDQA lsp PASS 0. with the catch on ZeD takes the mod's pop-ups | L.catching() true
ZEDQA lsp 1. three notes made; the mod's queue holds 2
ZEDQA lsp PASS 1. the mod's own note does not show | none
ZEDQA lsp PASS 1. ZeD's stand-in keeps the mod's place in its queue | note
ZEDQA lsp PASS 1. a line is kept in Messages under the mod's name, in its words | QA: Music went up a level, as the mod's level-up note says.
ZEDQA lsp PASS 1. a balloon comes with the mod's words | Lifestyle: Hobbies: QA: Music went up a level, as the mod's level-up note says.
ZEDQA lsp PASS 1. the balloon comes out of the belt's Messages note | balloon from 959,749, tail true
ZEDQA lsp PASS 1. one note at a time: the two behind it wait | 1 lines, the queue 2
ZEDQA lsp shot lspz_01_note_balloon
ZEDQA lsp PASS 2. the tutorial comes next | 4.3 s after the first
ZEDQA lsp PASS 2. not before the first note's time is up (4 s) | 4.3 s
ZEDQA lsp PASS 3. the same kind again comes after it | 11.7 s after the first
ZEDQA lsp PASS 3. the same kind twice makes one line, with the newest words | 1 lines of the kind: QA: Music went up again, the same kind of note.
ZEDQA lsp PASS 3. two lines in all | 2 lines
ZEDQA lsp PASS 2. none of the mod's own pop-ups shows
ZEDQA lsp PASS 2. Messages opens on the mod's lines | open
ZEDQA lsp PASS 2. the tutorial's line has More Info... and Don't show this again | More Info..., Don't show this again
ZEDQA lsp shot lspz_02_messages_lines
ZEDQA lsp PASS 2. More Info... adds the tutorial to the line | helpOpen true, 603 characters
ZEDQA lsp PASS 2. the line stays open and its More Info... goes | Don't show this again
ZEDQA lsp shot lspz_03_messages_more_info
ZEDQA lsp PASS 2. Don't show this again answers the line and its buttons go | done true, buttons
ZEDQA lsp PASS 2. the mod sets it aside for good (LSNoteExclude.ini) | LSNoteMng true, file true
ZEDQA lsp shot lspz_04_messages_dont_show
ZEDQA lsp PASS 2. the tutorial set aside does not come back | 2 lines, the queue 0
ZEDQA lsp PASS 4. the mod's own ambition note does not show | none
ZEDQA lsp PASS 4. a balloon: <ambition>: Ambition Unlocked | Blade Master: Ambition Unlocked
ZEDQA lsp PASS 4. a line in Messages for it | <H1> Blade Master <LINE> Ambition Unlocked
ZEDQA lsp shot lspz_05_ambition_unlocked
ZEDQA lsp PASS 4. completed: the mod's own note does not show
ZEDQA lsp PASS 4. a balloon: <ambition>: Ambition Completed | Blade Master: Ambition Completed
ZEDQA lsp PASS 4. a line in Messages for it | 4 lines
ZEDQA lsp PASS 5. the mod's own warning does not show
ZEDQA lsp PASS 5. a balloon: <title>: <text> | QA warning: The gadget failed, as the workbench says.
ZEDQA lsp PASS 5. a line in Messages for it | 5 lines
ZEDQA lsp shot lspz_06_warning_balloon
ZEDQA lsp PASS 5b. the mod's level-up line has the skill's icon | %USERPROFILE%\Zomboid\mods\Lifestyle\common\media\ui\guitaracoustic_icon.png 32x32
ZEDQA lsp FAIL 5b. the ambition's line has its picture | none
ZEDQA lsp PASS 5b. the warning's line has no picture | none
ZEDQA lsp PASS 5b. the level-up's words wrap beside the picture | widest line 223, room 309 (card 363, picture 30)
ZEDQA lsp PASS 5b. the level-up's card is tall enough for the picture | card 363x125, picture 30
ZEDQA lsp PASS 5b. the ambition's words wrap beside the picture | widest line 90, room 309 (card 363, picture 30)
ZEDQA lsp PASS 5b. the ambition's card is tall enough for the picture | card 363x70, picture 30
ZEDQA lsp shot lspz_07_messages_pictures
ZEDQA lsp PASS 6. with the catch off ZeD lets the mod's pop-ups be | L.catching() false
ZEDQA lsp PASS 6. catch off: the mod's own note shows | LSNote 880,194 300x50 visible true
ZEDQA lsp PASS 6. catch off: no line is kept | 6 lines
ZEDQA lsp shot lspz_08_catch_off_mod_note
ZEDQA lsp PASS 6. the mod let pop up: ZeD lets its pop-ups be | L.catching() false
ZEDQA lsp PASS 6. let pop up: the mod's own note shows | LSNote 880,194 300x50 visible true
ZEDQA lsp PASS 6. let pop up: no line is kept | 6 lines
ZEDQA lsp 6. safe mode: not tried here (it needs the game started in safe mode)
ZEDQA lsp PASS 7. no new errors in Messages' error list | none
ZEDQA lsp 7. put back: catch 2, let pop up false, QA name in the file false
ZEDQA lsp end: 44 pass, 1 fail
ZEDQA lsp VERDICT FAIL 1
ZEDQA lsp DONE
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
