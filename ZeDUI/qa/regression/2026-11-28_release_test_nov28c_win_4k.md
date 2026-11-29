# ZeD-UI regression - 2026-11-28 13:23 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-11-28 13:23:41 |
| Finished | 2026-11-28 13:26:12 (2 min 30 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 0.3.0-beta21c |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rt_windows_only.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 35748 to 35752 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 35751, 35752)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 6 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rt_windows.lua | rt_win | PASS | 37 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 6 s

- go 35748 at 13:24:56

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
ZEDQA pre clock 17.16 -> 11.00 (daylight)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=0.3.0-beta21c dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. rt_kit.lua (`ZEDQA rtk`) - PASS, 1 s

- go 35749 at 13:25:05

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rt_windows.lua (`ZEDQA rt_win`) - PASS, 37 s

- go 35750 at 13:25:10

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rt_win start (262 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rt_win screen 3840x2160, half card 385 / 455 px, full card 840 px, pair open true
ZEDQA rt_win PASS mouse: the inventory key's action closes both windows | Character false, World false
ZEDQA rt_win PASS mouse: the inventory key's action opens both windows | Character true, World true
ZEDQA rt_win PASS on screen (both windows open): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS mouse: the inventory key's action closes both windows again | Character false, World false
ZEDQA rt_win PASS Character window: its strip offers its tabs | loot, equip, health, thermal, identity, journal, skills
ZEDQA rt_win PASS Character strip: every tab has its lit pixel icon (ZeD.TabPx.has) | 7 tabs
ZEDQA rt_win PASS Character strip: each tab's zone is what hitZoneAt finds at its middle | 7 zones
ZEDQA rt_win PASS Character tab loot: pressed on the strip, it is the active tab | active loot
ZEDQA rt_win PASS Character tab loot: no drawer, or the half or the full card | 0 px = closed
ZEDQA rt_win PASS Character tab loot: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab loot: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab loot): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab equip: pressed on the strip, it is the active tab | active equip
ZEDQA rt_win PASS Character tab equip: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab equip: the title names the open tab | title 'Angel Cross + Equipment', want 'Angel Cross + Equipment'
ZEDQA rt_win PASS Character tab equip: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab equip: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab equip: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab equip): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab health: pressed on the strip, it is the active tab | active health
ZEDQA rt_win PASS Character tab health: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab health: the title names the open tab | title 'Angel Cross + Health', want 'Angel Cross + Health'
ZEDQA rt_win PASS Character tab health: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab health: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab health: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab health): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab thermal: pressed on the strip, it is the active tab | active thermal
ZEDQA rt_win PASS Character tab thermal: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab thermal: the title names the open tab | title 'Angel Cross + Temperature', want 'Angel Cross + Temperature'
ZEDQA rt_win PASS Character tab thermal: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab thermal: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab thermal: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab thermal): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab identity: pressed on the strip, it is the active tab | active identity
ZEDQA rt_win PASS Character tab identity: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab identity: the title names the open tab | title 'Angel Cross + Info', want 'Angel Cross + Info'
ZEDQA rt_win PASS Character tab identity: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab identity: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab identity: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab identity): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab journal: pressed on the strip, it is the active tab | active journal
ZEDQA rt_win PASS Character tab journal: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab journal: the title names the open tab | title 'Angel Cross + Journal', want 'Angel Cross + Journal'
ZEDQA rt_win PASS Character tab journal: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab journal: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab journal: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab journal): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character tab skills: pressed on the strip, it is the active tab | active skills
ZEDQA rt_win PASS Character tab skills: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS Character tab skills: the title names the open tab | title 'Angel Cross + Skills', want 'Angel Cross + Skills'
ZEDQA rt_win PASS Character tab skills: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS Character tab skills: the other window did not move or change size | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character tab skills: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (Character tab skills): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World window: its strip offers its tabs | loot, craft, build, furniture, maps, forage, animals
ZEDQA rt_win PASS World strip: every tab has its lit pixel icon (ZeD.TabPx.has) | 7 tabs
ZEDQA rt_win PASS World strip: each tab's zone is what hitZoneAt finds at its middle | 7 zones
ZEDQA rt_win PASS World tab loot: pressed on the strip, it is the active tab | active loot
ZEDQA rt_win PASS World tab loot: no drawer, or the half or the full card | 0 px = closed
ZEDQA rt_win PASS World tab loot: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab loot: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab loot): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab craft: pressed on the strip, it is the active tab | active craft
ZEDQA rt_win PASS World tab craft: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab craft: the title names the open tab | title 'Corpse + Crafting', want 'Corpse + Crafting'
ZEDQA rt_win PASS World tab craft: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab craft: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab craft: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab craft): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab build: pressed on the strip, it is the active tab | active build
ZEDQA rt_win PASS World tab build: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab build: the title names the open tab | title 'Corpse + Building', want 'Corpse + Building'
ZEDQA rt_win PASS World tab build: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab build: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab build: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab build): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab furniture: pressed on the strip, it is the active tab | active furniture
ZEDQA rt_win PASS World tab furniture: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab furniture: the title names the open tab | title 'Corpse + Furniture', want 'Corpse + Furniture'
ZEDQA rt_win PASS World tab furniture: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab furniture: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab furniture: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab furniture): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab maps: pressed on the strip, it is the active tab | active maps
ZEDQA rt_win PASS World tab maps: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab maps: the title names the open tab | title 'Corpse + Maps', want 'Corpse + Maps'
ZEDQA rt_win PASS World tab maps: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab maps: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab maps: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab maps): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab forage: pressed on the strip, it is the active tab | active forage
ZEDQA rt_win PASS World tab forage: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab forage: the title names the open tab | title 'Corpse + Foraging', want 'Corpse + Foraging'
ZEDQA rt_win PASS World tab forage: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab forage: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab forage: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab forage): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS World tab animals: pressed on the strip, it is the active tab | active animals
ZEDQA rt_win PASS World tab animals: its drawer is the half card or the full card, nothing between | 840 px = full
ZEDQA rt_win PASS World tab animals: the title names the open tab | title 'Corpse + Animals', want 'Corpse + Animals'
ZEDQA rt_win PASS World tab animals: a full-card tab, the same card as the window's other full-card tabs | full (the window's: full)
ZEDQA rt_win PASS World tab animals: the other window did not move or change size | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World tab animals: it opened and drew with no Lua error | errors 0 -> 0
ZEDQA rt_win PASS on screen (World tab animals): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Character curtain: the side rolls up under its rod (on skills) | rolled true, rod true
ZEDQA rt_win PASS Character curtain: rolled, the window is its box less the side | 294,0 1617x735 less 714 -> 294,0 903x735
ZEDQA rt_win PASS on screen (Character curtain rolled): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_win PASS Character curtain: the rod's tab rolls the side back down | rolled false
ZEDQA rt_win PASS Character curtain: unrolled, the window is back in the same box to the pixel | 294,0 1617x735 -> 294,0 1617x735
ZEDQA rt_win PASS Character curtain: the rod is gone from the screen
ZEDQA rt_win PASS Character curtain: the other window never moved | 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win PASS Character curtain: no Lua error through the roll | 0 -> 0
ZEDQA rt_win PASS World curtain: the side rolls up under its rod (on maps) | rolled true, rod true
ZEDQA rt_win PASS World curtain: rolled, the window is its box less the side | 1929,0 1617x735 less 714 -> 2643,0 903x735
ZEDQA rt_win PASS on screen (World curtain rolled): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_win PASS World curtain: the rod's tab rolls the side back down | rolled false
ZEDQA rt_win PASS World curtain: unrolled, the window is back in the same box to the pixel | 1929,0 1617x735 -> 1929,0 1617x735
ZEDQA rt_win PASS World curtain: the rod is gone from the screen
ZEDQA rt_win PASS World curtain: the other window never moved | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS World curtain: no Lua error through the roll | 0 -> 0
ZEDQA rt_win PASS Equip: the doll button shows the doll view, the option follows | view doll, option 2
ZEDQA rt_win PASS Equip: the list button brings the list back | view list
ZEDQA rt_win PASS Equip: a group heading pressed folds or opens its group (head) | false -> true
ZEDQA rt_win PASS Equip: pressed again, the group is back as it was | false
ZEDQA rt_win PASS Equip: a press on a column divider starts its drag (slot)
ZEDQA rt_win PASS Equip: the drag sets the column's width from the pointer | 147 -> 129, want 129
ZEDQA rt_win PASS Equip: the release ends the column drag
ZEDQA rt_win PASS Health: the figure's heading pressed folds or opens the figure | true -> false
ZEDQA rt_win PASS Health: pressed again, the figure is back as it was
ZEDQA rt_win PASS Health: the exercise box opens its list
ZEDQA rt_win PASS Health: a row picked is the exercise, the list shut | pushups, open false
ZEDQA rt_win PASS Health: the session time's + steps it 10 minutes | 10 -> 20
ZEDQA rt_win PASS Health: the other button steps it back | 10
ZEDQA rt_win PASS Health: + at 60 minutes holds at 60 | 60
ZEDQA rt_win PASS Thermal: the figure's heading pressed folds or opens the figure | true -> false
ZEDQA rt_win PASS Thermal: pressed again, the figure is back as it was
ZEDQA rt_win PASS Thermal: the View box opens its list
ZEDQA rt_win PASS Thermal: the View list offers 7 views | 7 rows
ZEDQA rt_win PASS Thermal: a view picked is the view, the list shut | 2, open false
ZEDQA rt_win PASS Thermal: temperatures follow the game's Celsius option | option false: '98.6°F' (C '37.0°C', F '98.6°F')
ZEDQA rt_win PASS Character title: the health pixel is drawn, its help line gives the health | Health: 100% (want Health: 100%)
ZEDQA rt_win PASS Skills: the grid's heading pressed folds or opens the grid | true -> false
ZEDQA rt_win PASS Skills: pressed again, the grid is back as it was
ZEDQA rt_win PASS Show all: first the unpinned halves roll (the pad's aim)
ZEDQA rt_win PASS Show all: brought back (a bumper or Y), no half rolled and the window not shaded | anyRolled false, shaded false
ZEDQA rt_win PASS Half pins: a half's pin pressed flips it, saved with the character | inv: true -> false, charInv false
ZEDQA rt_win PASS Half pins: pressed again, the pin is back as it was | inv
ZEDQA rt_win PASS Half pins: a half's pin pressed flips it, saved with the character | drawer: true -> false, charTabs false
ZEDQA rt_win PASS Half pins: pressed again, the pin is back as it was | drawer
ZEDQA rt_win PASS Identity: one controller stop per trait row | 11 stops, 11 rows
ZEDQA rt_win PASS Craft: the Sort box opens its list
ZEDQA rt_win PASS Craft: a Sort choice picked is the order, the list shut | known
ZEDQA rt_win PASS Craft: the Show box opens its list
ZEDQA rt_win PASS Craft: a Show choice picked is what the list shows, the list shut | all
ZEDQA rt_win PASS Craft: the Category select opens its list
ZEDQA rt_win PASS Craft: a category picked filters the list, the select shut | armor (want armor)
ZEDQA rt_win PASS Craft: a right-click on a recipe row pins it, saved with the character | TakeACigarette
ZEDQA rt_win PASS Craft: a right-click on it again unpins it | TakeACigarette
ZEDQA rt_win PASS Foraging: the focus drop-down opens
ZEDQA rt_win PASS Foraging: a focus picked is the game's search focus, the drop-down shut | Tracks, the game's Tracks
ZEDQA rt_win PASS Foraging: More detail pressed opens or folds it | false -> true
ZEDQA rt_win PASS Foraging: pressed again, More detail is back as it was
ZEDQA rt_win PASS World extension tabs: each one added (addTab) is registered and on the tab list | admin, fishing
ZEDQA rt_win PASS Character extension tabs: each one added (addTab) is registered and on the tab list | server, cooking
ZEDQA rt_win PASS Window menu: the window box pulls its menu down | menu true, box open true
ZEDQA rt_win PASS on screen (the window menu): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Window menu: no Controller highlight row without a pad (KISS #40) | 13 rows
ZEDQA rt_win PASS Window menu: it has its rows (Theme to ZeD setup) | 13 rows
ZEDQA rt_win PASS Window menu: no Hide interface row (a mouse has no way back from it); the pad's View wheel keeps it (QA K1-6) | row in the menu false, on the View wheel true
ZEDQA rt_win PASS Window menu: Accent > Red is this window's own accent | red
ZEDQA rt_win PASS Window menu: Accent > Same as Accent color clears it | nil
ZEDQA rt_win PASS Window menu: it closes | box open nil
ZEDQA rt_win PASS Save position: the window's place is in the file under char, read back | char x 648.00 y 0.00 w 444.00
ZEDQA rt_win PASS Save position: a note says it was saved
ZEDQA rt_win PASS Go to saved position: the window is back at its saved place | 1134,0 777x735 -> 1134,0 777x735
ZEDQA rt_win PASS on screen (after Go to saved position): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Reset this window: the Character window is back in the spread (right edge mid-screen less 5 px), on Loot | right 1911 (want 1911), y 0, tab loot
ZEDQA rt_win PASS Reset both windows: the World window is back in the spread (left edge mid-screen plus 5 px), on Loot | x 1929 (want 1929), tab loot
ZEDQA rt_win PASS on screen (after Reset both windows): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Resize: the edge dragged 40 units in, the window follows and keeps the inventory's new width | 777 -> 707, inventory 372 -> 332
ZEDQA rt_win PASS Resize: dragged past it, the window stops at the half-screen cap | 1920 (cap 1920)
ZEDQA rt_win PASS Resize: dragged back, the window is its old width | 777 (was 777)
ZEDQA rt_win PASS on screen (after the resize): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Layout kept: closed on Skills, the character keeps the window's place and tab | tab skills, drawer tab true
ZEDQA rt_win PASS The game's inventory and loot pages stay hidden (the pair closed) | inventory false, loot false
ZEDQA rt_win PASS Layout kept: opened again, the Character window is back on Skills | tab skills
ZEDQA rt_win PASS The game's inventory and loot pages stay hidden (the pair open) | inventory false, loot false
ZEDQA rt_win PASS Force close (safe mode's hand-back): the World window is gone | window false
ZEDQA rt_win PASS Force close: the inventory key's action opens the World window again
ZEDQA rt_win PASS Paused: the inventory key's action opens the Character window alone | Character true, World false
ZEDQA rt_win PASS on screen (paused, the Character window alone): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Paused: the key again closes it
ZEDQA rt_win PASS pad: before Y, both windows are closed
ZEDQA rt_win PASS pad: a tap of Y opens both windows | Character true, World true
ZEDQA rt_win PASS on screen (opened by the pad): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_win PASS pad: a second tap of Y closes both windows (KISS #25) | Character false, World false, rolled false
ZEDQA rt_win PASS pad: a third tap of Y opens both windows again, neither rolled
ZEDQA rt_win PASS pad: holding Y closes both windows | Character false, World false
ZEDQA rt_win PASS wheels: the same direction again (D-pad Left) closes the wheel
ZEDQA rt_win PASS wheels: B on the wheel's top level closes it
ZEDQA rt_win PASS wheels: another direction (D-pad Right) swaps to that wheel | dir right
ZEDQA rt_win PASS on screen (the World wheel, swapped to): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS chord: LB held and A on the pointed slice puts it on LB + A, the wheel stays open | character:1 (want character:1)
ZEDQA rt_win PASS Controller map: it opens
ZEDQA rt_win PASS on screen (the Controller map): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_win PASS Controller map: B closes it (A does not) and it lets go of the pad | after A true, after B false, holds the pad false
ZEDQA rt_win PASS balloon line: both windows show a drawer beside the list (the line is there) | Character health line 903, World craft line 714
ZEDQA rt_win PASS balloon line: the windows' content panels take the staged hint
ZEDQA rt_win PASS balloon line: the Character window's line leaves out the balloon's rows | pieces 2, line x 1197, balloon x 1187 to 1539
ZEDQA rt_win PASS balloon line: the World window's line leaves out the balloon's rows | pieces 2, line x 2643, balloon x 2633 to 2985
ZEDQA rt_win PASS balloon line: once the balloon is down, the line is whole again (both windows) | Character 1 (balloon pad:view:all:obj:925,13040,0:inventorymale), World 2 (balloon pad:view:all:obj:925,13040,0:inventorymale)
ZEDQA layout rt_win put back
ZEDQA rt_win PASS put back: both windows are where and as big as they were | Character 1134,0 777x735 -> 1134,0 777x735, World 1929,0 777x735 -> 1929,0 777x735
ZEDQA rt_win end: 212 pass, 0 fail, 0 skipped
ZEDQA rt_win VERDICT PASS 212
ZEDQA rt_win DONE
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
