# ZeD-UI regression - 2026-12-03 21:44 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-03 21:44:42 |
| Finished | 2026-12-03 21:48:18 (3 min 36 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\lifestyle_popups_zed.txt (6 scripts) |
| Result | **6/6 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 40571 to 40578 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 40577, 40578)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (0 written by the run removed, 2 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | lifestyle_side.lua | lss | PASS | 22 |  |  |
| 4 | lifestyle_popups.lua | lsp | PASS | 30 |  |  |
| 5 | lifestyle_ambitions.lua | lsa | PASS | 9 |  |  |
| 6 | lifestyle_looks.lua | lsl | PASS | 26 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 40571 at 21:46:05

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

- go 40572 at 21:46:13

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. lifestyle_side.lua (`ZEDQA lss`) - PASS, 22 s

- go 40573 at 21:46:18

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #3 ok=true
ZEDQA lss PASS the game is a throwaway copy with the mod | ZeD-Shots-LsZed, ZeD true
ZEDQA lss PASS Lifestyle: Hobbies is loaded | LSMoodleManager true, LSUtil true, LSAmbtMng true
ZEDQA lss 0. the mod's sandbox switches: Music true, Hygiene true, Art true, Ambitions true
ZEDQA lss PASS 0. the mod's things are given | 7 items
ZEDQA lss 1. the mod's moodles lit: 0 of 35 (the mod's own column spans nothing)
ZEDQA lss PASS 1. with ZeD the mod's beauty score icon is not shown (Identity has Beauty) | visible false
ZEDQA lss shot lssz_01_moodles_hud
ZEDQA lss PASS 1b. all the mod's lit moodles are in ZeD's column | 35 of 35 (the game's 1)
ZEDQA lss PASS 1b. the mod's moodles come after the game's | first LS 2, last game 1
ZEDQA lss PASS 1b. the mod's own column is hidden | none showing
ZEDQA lss PASS 1b. ZeD's moodle stack is on the screen | bottom at 36,631 1208x106, 36 in it, 2 rows of 21
ZEDQA lss 1b. Zen's balloon: Zen | A clear mind and a centered chi will help you improve your body faster. Namaste!
ZEDQA lss PASS 1b. each of the mod's moodles shows the level the mod gives it | all match
ZEDQA lss PASS 1b. each balloon has the mod's own words | all have
ZEDQA lss PASS 1b. each of the mod's moodles has its picture (none drawn blank) | all have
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
ZEDQA lss PASS 5. with ZeD, Ambitions opens on the Journal's Ambitions page (not the mod's window) | page true, the mod's window false
ZEDQA lss shot lssz_12_ambitions
ZEDQA lss 5. the note's line came 2.3 s after it was made
ZEDQA lss PASS 5. with ZeD's Messages catch on, the mod's note is kept in Messages | the mod's note does not show, the line true
ZEDQA lss shot lssz_13_note
ZEDQA lss PASS 5. the mod's wardrobe question opens on the screen (as ZeD's question) | ZeD_Prompt 1036,676 237x117 visible true
ZEDQA lss shot lssz_14_wardrobe_question
ZEDQA lss PASS 6. a Lifestyle skill switched off in the sandbox leaves ZeD's Skills tab | Art listed: switch on true, off false
ZEDQA lss 6. the Lifestyle skills: Music 1, Art 1, Dancing 1, Meditation 1, Cleaning 0
ZEDQA lss shot lssz_15_skills
ZEDQA lss PASS 7. practicing the guitar runs | PlayInstrumentTraining
ZEDQA lss 7. the action PlayInstrumentTraining: the mod's progress bar nil; ZeD's words PRACTICING, ZeD's bar PRACTICING
ZEDQA lss PASS 7. ZeD's action bar names the mod's practicing | PRACTICING / PRACTICING
ZEDQA lss shot lssz_16_practicing_guitar
ZEDQA lss end: 32 pass, 0 fail
ZEDQA lss VERDICT PASS 32
ZEDQA lss DONE
```

### 4. lifestyle_popups.lua (`ZEDQA lsp`) - PASS, 30 s

- go 40574 at 21:46:43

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
ZEDQA lsp PASS 2. the tutorial comes next | 6.7 s after the first
ZEDQA lsp PASS 2. not before the first note's time is up (4 s) | 6.7 s
ZEDQA lsp PASS 3. the same kind again comes after it | 14.2 s after the first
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
ZEDQA lsp PASS 5b. the ambition's line has its picture | %USERPROFILE%\Zomboid\mods\Lifestyle\common\media\ui\Ambitions\LSBladeMaster.png 64x64
ZEDQA lsp PASS 5b. the warning's line has no picture | none
ZEDQA lsp PASS 5b. the level-up's words wrap beside the picture | widest line 223, room 309 (card 363, picture 30)
ZEDQA lsp PASS 5b. the level-up's card is tall enough for the picture | card 363x125, picture 30
ZEDQA lsp PASS 5b. the ambition's words wrap beside the picture | widest line 90, room 309 (card 363, picture 30)
ZEDQA lsp PASS 5b. the ambition's card is tall enough for the picture | card 363x70, picture 30
ZEDQA lsp shot lspz_07_messages_pictures
ZEDQA lsp PASS 5c. Zen rising shows its moodle notice with Messages open | LS:Zen in the notices
ZEDQA lsp PASS 5c. the moodle note layer draws over the open Messages window | note layer at 80, Messages at 79 in the game's list
ZEDQA lsp PASS 5c. the note layer takes no clicks, so Messages keeps them | onMouseDown gives false
ZEDQA lsp shot lspz_08_moodle_balloon_over_messages
ZEDQA lsp PASS 6. with the catch off ZeD lets the mod's pop-ups be | L.catching() false
ZEDQA lsp PASS 6. catch off: the mod's own note shows | LSNote 880,194 300x50 visible true
ZEDQA lsp PASS 6. catch off: no line is kept | 6 lines
ZEDQA lsp shot lspz_09_catch_off_mod_note
ZEDQA lsp PASS 6. the mod let pop up: ZeD lets its pop-ups be | L.catching() false
ZEDQA lsp PASS 6. let pop up: the mod's own note shows | LSNote 880,194 300x50 visible true
ZEDQA lsp PASS 6. let pop up: no line is kept | 6 lines
ZEDQA lsp 6. safe mode: not tried here (it needs the game started in safe mode)
ZEDQA lsp PASS 7. no new errors in Messages' error list | none
ZEDQA lsp 7. put back: catch 2, let pop up false, QA name in the file false
ZEDQA lsp end: 48 pass, 0 fail
ZEDQA lsp VERDICT PASS 48
ZEDQA lsp DONE
```

### 5. lifestyle_ambitions.lua (`ZEDQA lsa`) - PASS, 9 s

- go 40575 at 21:47:17

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA lsa PASS the game is the throwaway copy with ZeD and the mod | ZeD-Shots-LsZed, page code true
ZEDQA lsa PASS 0. ambitions are on in this game's sandbox (LSAmbt.Toggle) | Toggle true
ZEDQA lsa 0. limits: 1 in progress, 3 total, cooldown 36 h; ambitions listed 19
ZEDQA lsa PASS 1. the emote wheel has the Ambitions slice | Ambitions
ZEDQA lsa PASS 1. the mod's own Ambitions window does not show | 0 of the mod's windows showing
ZEDQA lsa PASS 1. the slice opens the Character window on the Journal's Ambitions page | open true, tab journal, page 5 of 5
ZEDQA lsa PASS 1. the page is in the Journal's strip, after Recipes | strip pages 1,2,3,4,5; recipes 4, loadouts nil, ambitions 5
ZEDQA lsa PASS 1. its tab reads Ambitions (the slice's own word) | Ambitions
ZEDQA lsa shot lsaz_01_page
ZEDQA lsa PASS 2. one scroll for the page (the page's own, the wheel's) | table 0x1392713427{ x=349, y=46, height=204, reserveBottom=0, scrollPos=0, barSizeRatio=0.3487179487179487, dragging=false, dragStartY=0, dragStartPos=0, thumbHover=false, upHover=false, downHover=false, upPressed=false, downPressed=false, visible=true }
ZEDQA lsa 2. sections: active, Athletic, Collectibles, Combat, Creativity, Handiness, Survival; 19 rows
ZEDQA lsa PASS 2. Active first, then the mod's groups as folds in its order | drawn active,Athletic,Collectibles,Combat,Creativity,Handiness,Survival | the mod's active,Athletic,Collectibles,Combat,Creativity,Handiness,Survival
ZEDQA lsa 2. active at the start: 0
ZEDQA lsa PASS 2. every ambition the mod lists has a row | 19 rows, 19 listed
ZEDQA lsa 2. states: 0 completed, 0 active, 1 passive, 10 hidden, 8 with no state
ZEDQA lsa PASS 2. a hidden one reads Hidden Ambition, not its name | Hidden Ambition
ZEDQA lsa PASS 2. the page scrolls to a hidden one | row at 56
ZEDQA lsa PASS 2. pressing a hidden one opens nothing | open nil
ZEDQA lsa shot lsaz_02_hidden
ZEDQA lsa PASS 3. an ambition to take up is in view | LSBladeMaster (Blade Master, Combat)
ZEDQA lsa PASS 3. the row takes the press | row:LSBladeMaster
ZEDQA lsa PASS 3. pressing the row opens it | open LSBladeMaster
ZEDQA lsa PASS 3. it opens in place, under its row (the rows below move down) | row 23 high, next zone row:LSTerminator 171.05078125 below
ZEDQA lsa PASS 3. the view moves to show the open part, its row in sight | row at 79, open part to 250, view 46 to 250
ZEDQA lsa 3. its goals: [ ] 0 out of 40000 Experience Points (while active)
ZEDQA lsa 3. its words: While others led a carefree life, you studied the blade. After practicing with bladed weapons for a long time, they strike faster and deal m
ZEDQA lsa shot lsaz_03_open
ZEDQA lsa PASS 3. pressing it again closes it | open nil
ZEDQA lsa PASS 4. the band counts in progress and total | 0/1 in progress | 0/3 total
ZEDQA lsa PASS 4. the open one's Activate is in the band | open LSBladeMaster, verb 293.45703125,254
ZEDQA lsa PASS 7. the pad's stops: sections, rows and the band's Activate | 1 sections, 2 rows, 1 verb, modal false
ZEDQA lsa PASS 4. Activate asks first, in the band | asking LSBladeMaster
ZEDQA lsa PASS 4. while it asks, the open part (the hours at its top) is in view | row at 62, open part to 250, view 46 to 250
ZEDQA lsa 4. the question: Activate this ambition?; over the band: Cannot change this decision for 37 hours
ZEDQA lsa PASS 7. while the question is up the pad has only Cancel and the verb, Cancel first | modal true, stops lsa:ask:cancel,lsa:ask:verb, lands on 1
ZEDQA lsa shot lsaz_04_ask
ZEDQA lsa PASS 4. Cancel changes nothing | asking nil, active nil, cooldown nil, 0/1 in progress | 0/3 total
ZEDQA lsa PASS 4. the verb activates it and the count goes up | active true, 0/1 in progress | 0/3 total -> 1/1 in progress | 1/3 total
ZEDQA lsa PASS 4. its cooldown starts (the sandbox's hours) | cd 37, sandbox 36
ZEDQA lsa PASS 4. it moves to Active | under active
ZEDQA lsa shot lsaz_05_activated
ZEDQA lsa PASS 5. while it cools down its Deactivate is shut | on false, why wait
ZEDQA lsa PASS 5. pressing the shut Deactivate asks nothing | asking nil
ZEDQA lsa pad ring: charTabBar(7) charTabContent(13) charMainInv(35) charItemCard(0) charContainerStrip(4) charCtl(3) charTitlePins(2); lsa:verb in charTabContent
ZEDQA lsa 5. the pad on the verb: true, live lsa:verb
ZEDQA lsa PASS 5. the help line says how many hours | Can change again in 37 hours.
ZEDQA lsa shot lsaz_06_cooling
ZEDQA lsa PASS 5. another one to take up is listed | LSBrushmaster
ZEDQA lsa 5. 1/1 in progress, 1/3 total: every slot taken true
ZEDQA lsa PASS 5. with every slot taken, Activate is shut on another one | open LSBrushmaster, why full
ZEDQA lsa PASS 5. pressing the shut Activate asks nothing | asking nil
ZEDQA lsa pad ring: charTabBar(7) charTabContent(10) charMainInv(35) charItemCard(0) charContainerStrip(4) charCtl(3) charTitlePins(2); lsa:verb in charTabContent
ZEDQA lsa PASS 5. the help line says why (every slot is taken) | Every slot is taken. Deactivate an ambition first.
ZEDQA lsa PASS 7. the shut Activate is a pad stop too (so the pad can show why) | 0 sections, 3 rows, 1 verb, modal false; live lsa:verb
ZEDQA lsa shot lsaz_07_full
ZEDQA lsa PASS 6. the Journal header's search is up on the page | visible true
ZEDQA lsa PASS 6. the search finds ambitions by name | 'Blade': LSBladeMaster
ZEDQA lsa shot lsaz_08_search
ZEDQA lsa PASS 6. a search with no match lists no ambition (the page says so) | 0 rows
ZEDQA lsa shot lsaz_09_search_none
ZEDQA lsa PASS 8. with ambitions off the page is not in the Journal's strip | strip pages 1,2,3,4
ZEDQA lsa shot lsaz_10_off_journal
ZEDQA lsa 8. the slice with ambitions off: not on the wheel (the mod's own call made)
ZEDQA lsa PASS 8. with ambitions off the slice opens the mod's own window | LSAmbitionsMenu 140,50 650x650 visible true, Character window open false
ZEDQA lsa shot lsaz_11_off_mods_window
ZEDQA lsa PASS ambitions put back on | true
ZEDQA lsa PASS no new errors | 0 -> 0
ZEDQA lsa end: 44 pass, 0 fail
ZEDQA lsa VERDICT PASS 44
ZEDQA lsa DONE
```

### 6. lifestyle_looks.lua (`ZEDQA lsl`) - PASS, 26 s

- go 40576 at 21:47:30

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #6 ok=true
ZEDQA lsl PASS the game is the throwaway copy with ZeD and the mod's Looks code | ZeD-Shots-LsZed, Looks code true
ZEDQA lsl 0. the mod's beauty icon made as the mod makes it at the character's start
ZEDQA lsl 0. tattoos (Ellie's Tattoo Parlor): false; the character is male
ZEDQA lsl PASS 0. beauty is on (the sandbox's Art and the mod's overlay) | true
ZEDQA lsl 0. moved indoors to 892,13040 (a room's floor)
ZEDQA lsl PASS B1. the mod's bottom-right beauty icon is not shown (ZeD's Character window in use) | icon true, visible false, ZeD has it true
ZEDQA lsl PASS B2. the Character window is open on Identity | tab identity
ZEDQA lsl PASS B2. Identity has the Beauty section | lsbeauty(76)
ZEDQA lsl PASS B2. no beauty moodle: it says the surroundings do nothing | Your surroundings are doing nothing to you right now.
ZEDQA lsl PASS B6. Show scores and How beauty works are pad stops | identity:photo,identity:studio,hb:part,hb:do,hb:row:h:untie:FabianCurly,lsb:show,lsb:about,identity:trait:Dextrous,identity:trait:Dislikes Jazz Music,identity:trait:Fast Reader,identity:trait:High Weight,identity:trait:Likes Rock Music,identity:trait:Speed Demon,identity:trait:Strong,identity:trait:Vehicle Knowledge,identity:trait:Hearty Appetite,identity:trait:Prone to Illness,identity:trait:Reluctant Fighter,identity:trait:Slow Healer,identity:trait:Smoker
ZEDQA lsl shot lslz_01_beauty
ZEDQA lsl PASS B3. Show scores (A on it) turns the floor scores on | show true
ZEDQA lsl PASS B3. the button now reads Hide scores | Hide scores
ZEDQA lsl PASS B3. the mod's floor numbers are drawn while the page is open | overlay true, floors numbered 31 (indoors)
ZEDQA lsl shot lslz_02_scores
ZEDQA lsl PASS B4. another tab turns Show scores off and the numbers go | show false, numbers false
ZEDQA lsl PASS B4. Show scores on again | true
ZEDQA lsl PASS B4. closing the window turns Show scores off and the numbers go | show false, numbers false
ZEDQA lsl PASS B5. How beauty works folds open (A on it) | open true
ZEDQA lsl PASS B5. the mod's help in six parts | 6: Beauty and Aesthetics (1 lines); Beauty Scores (4 lines); Beauty Need Mechanics (4 lines); Improving Your Environment (6 lines); Trait Modifiers (6 lines); Sandbox Options (8 lines)
ZEDQA lsl PASS B5. each part's head is in the section | 6 of 6
ZEDQA lsl PASS B5. the opened help is brought into view (its end in view, or its head near the top) | head at 0, end at 881, view 0 to 278
ZEDQA lsl shot lslz_03_about
ZEDQA lsl PASS H. the pointer on ZeD's Beauty moodle shows the floor numbers (the hover faked) | true
ZEDQA lsl shot lslz_04_moodle_hover
ZEDQA lsl PASS H. off the moodle the numbers go | true
ZEDQA lsl PASS B7. with the Character window given back (ZeD setup), the mod's icon is back | at 1205,680, visible true
ZEDQA lsl shot lslz_05_safe_icon
ZEDQA lsl PASS B7. put back: the icon is gone again | switch 1
ZEDQA lsl M0. before: hair Grungey, color 0.58,0.25,0.25, beard , lips none; dye 1.00 in 1 bottle(s)
ZEDQA lsl PASS M1. the mod's mirror window does not show | 0 showing
ZEDQA lsl PASS M1. the Character window opens on Identity with the mirror's section | mirror true, tab identity, sections lsmirror(141),lsbeauty(76)
ZEDQA lsl PASS M1. the mod's action runs (its flag up) | true
ZEDQA lsl PASS M1. the section is scrolled into view | top 0.4296875, view 0 to 278
ZEDQA lsl M1. folds: Hairstyle 24, Hair color 1, Full Face 7, Lips 6
ZEDQA lsl PASS M1. Hairstyle, Beard style (a man), Hair color, the make-up folds | 4 folds
ZEDQA lsl PASS M1. the missing-tools line names the eyeshadow left out | Not found nearby: Eye Makeup.
ZEDQA lsl PASS M7. the folds and the foot's three are pad stops | 4 folds; undoall true, discard true, apply true
ZEDQA lsl shot lslz_06_mirror
ZEDQA lsl PASS M2. A on Hairstyle opens its fold | true
ZEDQA lsl PASS M7. the open fold's rows are pad stops | 24 rows
ZEDQA lsl PASS M2. a row tries the hairstyle on | Grungey -> Braids (Braids)
ZEDQA lsl PASS M2. the fold says Changed | true
ZEDQA lsl PASS M2. Undo this change is in the fold (a pad stop) | true
ZEDQA lsl shot lslz_07_hair_tried
ZEDQA lsl PASS M2. Undo this change puts the hair back | Grungey, changed false
ZEDQA lsl PASS M3. a hair color row dyes the hair (tried on), Changed | 0.58,0.25,0.25 -> 1.00,0.84,0.45 (the dye's 1.00,0.84,0.45)
ZEDQA lsl PASS M3. trying the dye on uses none of it | 1.00 -> 1.00
ZEDQA lsl PASS M3. a lipstick row puts it on, Changed | lips Base.MakeUp_LipsRed
ZEDQA lsl shot lslz_08_tried
ZEDQA lsl PASS M4. Apply (A on it) closes the mirror's section | mirror false, sections lsbeauty(76)
ZEDQA lsl PASS M4. Apply keeps the hairstyle and the color | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed
ZEDQA lsl M4. the dye: 1.000 -> 0.000 (0 bottle(s) with 0.5 or more)
ZEDQA lsl PASS M4. Apply uses the hair dye | 1.000 -> 0.000
ZEDQA lsl PASS M4. the lipstick kept is worn and in the inventory | worn Base.MakeUp_LipsRed, in the inventory true
ZEDQA lsl PASS M4. the mod's action ends | false
ZEDQA lsl PASS M4. after Apply by pad the pad lands on Beauty's Show scores | live lsb:show
ZEDQA lsl shot lslz_09_applied
ZEDQA lsl PASS M4. the dye is used once (no more after a second) | 0.000 -> 0.000
ZEDQA lsl M5. before: hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed; dye 0.000
ZEDQA lsl PASS M5. a click on Hairstyle (the mouse) | took the click
ZEDQA lsl PASS M5. a click on a row tries it on | Braids -> Buffont
ZEDQA lsl PASS M5. Remove takes the lipstick off, Changed | lips none
ZEDQA lsl PASS M5. Undo all puts everything back | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed
ZEDQA lsl M6. tried again: hair Buffont, color 1.00,0.84,0.45, beard , lips none
ZEDQA lsl shot lslz_10_before_discard
ZEDQA lsl PASS M6. Discard (a click) puts everything back | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed
ZEDQA lsl PASS M6. Discard uses no dye | 0.000 -> 0.000
ZEDQA lsl PASS M6. the mod's action ends | false
ZEDQA lsl M8. tried: Buffont; closing the window
ZEDQA lsl PASS M8. closing the Character window discards (and the action ends) | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed, flag false
ZEDQA lsl M9. tried: Buffont; the action stopped
ZEDQA lsl PASS M9. the action stopping (walking away) discards and the section goes | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed, mirror false, sections lsbeauty(76)
ZEDQA lsl shot lslz_11_after_walk_away
ZEDQA lsl M10. tried: Buffont; Discard by pad
ZEDQA lsl PASS M10. Discard (A on it) puts everything back | hair Braids, color 1.00,0.84,0.45, beard , lips Base.MakeUp_LipsRed
ZEDQA lsl PASS M10. after Discard by pad the pad lands on Beauty's Show scores | live lsb:show
ZEDQA lsl shot lslz_12_pad_discard
ZEDQA lsl PASS W1. Set Casual Clothes asks ZeD's question | 1 prompts, kind question
ZEDQA lsl PASS W1. the mod's own WardrobeConfirm does not show | 0 showing
ZEDQA lsl PASS W1. it asks with the mod's three lines | Replace the configuration for this outfit / This action cannot be undone / Are you sure?
ZEDQA lsl shot lslz_13_wardrobe
ZEDQA lsl PASS W2. No leaves the set as it was (empty) | 0 items kept, 0 prompts
ZEDQA lsl PASS W3. Yes saves what is worn now as the set | 18 items kept (19 worn)
ZEDQA lsl PASS no new errors | 0 -> 0
ZEDQA lsl end: 61 pass, 0 fail
ZEDQA lsl VERDICT PASS 61
ZEDQA lsl DONE
ERROR: General f:9626 at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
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
