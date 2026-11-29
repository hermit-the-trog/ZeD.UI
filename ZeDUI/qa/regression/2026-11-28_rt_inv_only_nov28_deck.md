# ZeD-UI regression - 2026-11-28 17:03 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-11-28 17:03:34 |
| Finished | 2026-11-28 17:05:58 (2 min 23 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 1.0.0 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rt_inventory_only.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 35946 to 35950 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 35949, 35950)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rt_inventory.lua | rt_inv | PASS | 29 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 35946 at 17:04:53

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

- go 35947 at 17:04:59

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 1280x800
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rt_inventory.lua (`ZEDQA rt_inv`) - PASS, 29 s

- go 35948 at 17:05:03

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rt_inv start (163 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rt_inv PASS both windows are open
ZEDQA rt_inv PASS the Character window lists the character's inventory | ItemContainer:[type:none, parent:IsoPlayer{ Name:null, ID:59 }]
ZEDQA rt_inv PASS a crate stands beside the character | ItemContainer:[type:crate, parent:null:carpentry_01_16:carpentry_01_16:zombie.iso.IsoObject@5c5e3b5e]
ZEDQA rt_inv PASS the things for the test were made | crate 10 of 10, mover Base.Pan
ZEDQA rt_inv PASS the World window shows the crate (selectContainer) | Crate
ZEDQA rt_inv PASS Sort by name rising from the heading puts the bag's rows in that order | sort name true; 25 rows in order
ZEDQA rt_inv PASS Sort by name rising from the heading puts the crate's rows in that order | sort name true; 6 rows in order
ZEDQA rt_inv PASS Sort by name falling from the heading puts the bag's rows in that order | sort name false; 25 rows in order
ZEDQA rt_inv PASS Sort by name falling from the heading puts the crate's rows in that order | sort name false; 6 rows in order
ZEDQA rt_inv SKIP Sort by cat rising from the heading (bag) (the list is too narrow for that column here (by design: no heading for cat))
ZEDQA rt_inv SKIP Sort by cat rising from the heading (crate) (the list is too narrow for that column here (by design: no heading for cat))
ZEDQA rt_inv SKIP Sort by cat falling from the heading (bag) (the list is too narrow for that column here (by design: no heading for cat))
ZEDQA rt_inv SKIP Sort by cat falling from the heading (crate) (the list is too narrow for that column here (by design: no heading for cat))
ZEDQA rt_inv SKIP Sort by cond rising from the heading (bag) (the list is too narrow for that column here (by design: no heading for cond))
ZEDQA rt_inv SKIP Sort by cond rising from the heading (crate) (the list is too narrow for that column here (by design: no heading for cond))
ZEDQA rt_inv SKIP Sort by cond falling from the heading (bag) (the list is too narrow for that column here (by design: no heading for cond))
ZEDQA rt_inv SKIP Sort by cond falling from the heading (crate) (the list is too narrow for that column here (by design: no heading for cond))
ZEDQA rt_inv PASS Sort by wt rising from the heading puts the bag's rows in that order | sort wt true; 25 rows in order
ZEDQA rt_inv PASS Sort by wt rising from the heading puts the crate's rows in that order | sort wt true; 6 rows in order
ZEDQA rt_inv PASS Sort by wt falling from the heading puts the bag's rows in that order | sort wt false; 25 rows in order
ZEDQA rt_inv PASS Sort by wt falling from the heading puts the crate's rows in that order | sort wt false; 6 rows in order
ZEDQA rt_inv PASS the list draws every thing in the bag | 25 rows, 30 of 30 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS the list draws every thing in the crate | 6 rows, 10 of 10 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS the bag's pad rows (_invRowItems) are its shown rows, one each, each drawn | 25 pad rows, 25 shown rows, 0 with no place
ZEDQA rt_inv PASS the crate's pad rows (_invRowItems) are its shown rows, one each, each drawn | 6 pad rows, 6 shown rows, 0 with no place
ZEDQA rt_inv PASS the view button turns the bag to the grid, and the grid draws every thing | button true, 25 rows, 30 of 30 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS the view button turns the crate to the grid, and the grid draws every thing | button true, 6 rows, 10 of 10 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS item-colored tiles: GridTint and the Style setting are there
ZEDQA rt_inv PASS item-colored tiles in Full: the crowbar's icon gives a tile color, an unknown icon none | switch true, crowbar 0.6619999999999999,0.7133417721518986,0.8180000000000001, unknown nil
ZEDQA rt_inv PASS item-colored tiles in Lite: no tile is tinted | nil
ZEDQA rt_inv PASS the view button turns the bag back to the list | 25 rows, 30 of 30 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS the view button turns the crate back to the list | 6 rows, 10 of 10 things drawn, 0 rows with no place, 0 extra
ZEDQA rt_inv PASS on screen (the inventory lists): every ZeD window and pop-up inside 1280x800 | 6 seen
ZEDQA rt_inv PASS the crate's heading has the Filter button
ZEDQA rt_inv PASS the Filter button opens the bar
ZEDQA rt_inv PASS the filter "plank" shows the rows whose name holds it and hides the rest | 1 shown, 0 shown that do not match; 2 of 10 match
ZEDQA rt_inv PASS on screen (the filter bar open): every ZeD window and pop-up inside 1280x800 | 6 seen
ZEDQA rt_inv PASS Clear shows every row again | button true, text ""
ZEDQA rt_inv PASS the chip CookingWeapon shows that category's rows and hides the rest | 1 shown, 0 shown of another category; 1 of 10 match
ZEDQA rt_inv PASS the filter is saved on the crate's key | obj:926,13040,0:crate =
    CookingWeapon
ZEDQA rt_inv PASS the floor shown: it keeps no filter (the bar empties) | nCats 0, text ""
ZEDQA rt_inv PASS the crate shown again takes its saved filter back (the chip on, the bar open) | open true, chip true
ZEDQA rt_inv PASS Clear takes the chip off and the crate's saved filter with it | nil
ZEDQA rt_inv PASS the Filter button puts the bar away | false
ZEDQA rt_inv PASS the stack's row (three cans) shows its total weight in brackets (2.4) | row true; drew: Canned Beans (3) | (2.4) | Canned Beans (3) | (2.4) | Canned Beans (3) | (2.4)
ZEDQA rt_inv PASS the stack's triangle opens it: a row for each of the three cans | triangle true, header true, rows 3
ZEDQA rt_inv PASS the open stack's header keeps the total (2.4) | drew: Canned Beans (3) | (2.4) | Canned Beans (3) | (2.4) | Canned Beans (3) | (2.4)
ZEDQA rt_inv PASS a press on the open stack's header shuts it
ZEDQA rt_inv PASS a press on the list's empty space starts a box
ZEDQA rt_inv PASS the box drawn up over the rows selects every row it crosses | 6 of 6
ZEDQA rt_inv PASS a double-click on the list's empty space selects every row | 6 of 6
ZEDQA rt_inv PASS the pan's row drags from the bag and drops on the crate's list | dropped
ZEDQA rt_inv PASS dragged into the crate: the pan is in the crate once the transfer is done, and the counts agree | in the crate true, in the bag false; bag 29 (was 30), crate 11 (was 10)
ZEDQA rt_inv PASS the pan's row drags from the crate and drops on the bag's list | dropped
ZEDQA rt_inv PASS dragged back into the bag: the pan is in the bag and the counts agree | in the crate false, in the bag true; bag 30 (was 29), crate 10 (was 11)
ZEDQA rt_inv PASS the pan's row in the bag takes a right-click
ZEDQA rt_inv PASS the right-click opens ZeD's menu on the pan
ZEDQA rt_inv PASS the menu's Move To lists the crate (Crate) and runs it | picked
ZEDQA rt_inv PASS Move To the crate: the pan is in the crate and the counts agree | in the crate true, in the bag false; bag 29 (was 30), crate 11 (was 10)
ZEDQA rt_inv PASS the pan's row in the crate takes a right-click
ZEDQA rt_inv PASS the right-click opens ZeD's menu on the pan in the crate
ZEDQA rt_inv PASS the menu's Move To lists Inventory and runs it | picked
ZEDQA rt_inv PASS Move To the inventory: the pan is back in the bag and the counts agree | in the crate false, in the bag true; bag 30 (was 29), crate 10 (was 11)
ZEDQA rt_inv PASS a drag on the Weight divider widens the column by the drag (the list's own press, move and release) | was 44, now 59, want 59
ZEDQA rt_inv PASS the Weight heading stays inside the list after the resize | 144+59 in 222
ZEDQA rt_inv NOTE no Category heading at this width: Sort by Category set as its heading sets it
ZEDQA rt_inv PASS Sort by Category draws the category headings
ZEDQA rt_inv PASS a press on the heading CookingWeapon folds it: its rows leave the list | rows 1 -> 0
ZEDQA rt_inv PASS a second press opens it: its rows come back | 1 of 1
ZEDQA rt_inv PASS a click selects its row alone | Bandage
ZEDQA rt_inv PASS Ctrl-click adds a row | Bandage, Crowbar
ZEDQA rt_inv PASS Shift-click adds the run from the last row clicked | Bandage, Crowbar, Empty Saucepan, Plank
ZEDQA rt_inv PASS Ctrl-click on a picked row takes it out | Bandage, Empty Saucepan, Plank
ZEDQA rt_inv PASS the picked line counts the picks (a closed stack's row is its whole stack) and their weight | "5 of 10 picked | 6.9 kg", want "5 of 10 picked | 6.9 kg"
ZEDQA rt_inv PASS the crowbar's row in the crate takes a double-click
ZEDQA rt_inv PASS a double-click in the crate brings the crowbar to the bag (the game's transfer) | ItemContainer:[type:none, parent:IsoPlayer{ Name:null, ID:59 }]
ZEDQA rt_inv PASS the crowbar's row in the bag takes a double-click
ZEDQA rt_inv PASS a double-click in the bag is the game's basic action: the crowbar in the hand | Crowbar
ZEDQA rt_inv PASS pad L3 on Name A-Z turns it to Z-A | name false; 25 rows in order
ZEDQA rt_inv PASS pad L3 again goes on to Category A-Z | cat true
ZEDQA rt_inv PASS pad: the focus lands on the pan's row (charMainInv)
ZEDQA rt_inv PASS pad: hold A on the pan's row marks it (one mark) | 1 marked
ZEDQA rt_inv PASS pad: with A held, D-pad down paints the row it lands on | 2 marked, on Hunting Knife
ZEDQA rt_inv PASS pad: B clears every mark and the focus stays where it was | invrow:4 -> invrow:4
ZEDQA rt_inv PASS pad: the focus is on the pan's row for X
ZEDQA rt_inv PASS pad: X on the pan's row in the bag moves it to the crate, and the counts agree | in the crate true, in the bag false; bag 29 (was 30), crate 11 (was 10)
ZEDQA rt_inv PASS pad: the focus lands on the pan's row in the crate (worldMainInv)
ZEDQA rt_inv PASS pad: X on the pan's row in the crate moves it back to the bag, and the counts agree | in the crate false, in the bag true; bag 30 (was 29), crate 10 (was 11)
ZEDQA rt_inv PASS the crate's Loot all button presses (the band's; a Loot column's foot only in columns) | Take all
ZEDQA rt_inv PASS Loot all takes everything from the crate into the bag (all the bag has room for) | 10 of 10 in the bag, 0 too heavy for it
ZEDQA rt_inv PASS the bag's Transfer all button presses | Transfer all
ZEDQA rt_inv PASS Transfer all moves every thing it should into the crate (all the crate has room for) | 21 moved, 0 too big for what room was left
ZEDQA rt_inv the bag's own things put back: 10
ZEDQA rt_inv PASS the crate's To floor button presses | To floor
ZEDQA rt_inv PASS To floor puts every thing in the crate on the floor | 10 of 10 on the floor, 0 left in the crate
ZEDQA rt_inv PASS openTab (Character window): on Skills within 20 frames, its drawer open | returned true, tab skills, open true
ZEDQA rt_inv PASS openTab (Character window) with toggle on the open tab folds it | loot
ZEDQA rt_inv PASS the game's Health page (toggleView) opens ZeD's Health tab, the game's window hidden | tab health, game's window false, routed 0 -> 1
ZEDQA rt_inv PASS Loot columns: the given school bag is in the Character window's containers
ZEDQA rt_inv PASS toggleColumn (Character window): the bag's column opens, one more column | 0 -> 1
ZEDQA rt_inv PASS another tab than Loot closes the Character window's columns | 0 left
ZEDQA rt_inv PASS openTab (World window): isTabShowing(craft) within 20 frames | returned true
ZEDQA rt_inv PASS toggleColumn (World window): the crate's column opens, one more column | 0 -> 1
ZEDQA rt_inv PASS closeColumns (World window): back to the one list | 0 left
ZEDQA rt_inv PASS World window close: isOpen false and getWindow nil | open false, window false
ZEDQA rt_inv PASS World window open: isOpen true and the window is there again
ZEDQA rt_inv PASS the Equip tab opens on its list (for its own rows) | tab equip
ZEDQA rt_inv PASS the Equipped heading pressed folds or opens the slot list | true -> false
ZEDQA rt_inv PASS the Equipped heading pressed again is back as it was
ZEDQA rt_inv PASS a right-click on a worn slot opens the game's menu on that thing (ZeD's menu) | menu ZeD_ContextList, on it true
ZEDQA rt_inv PASS Find (Equipment): the slot that matches stays lit, others dim, none hidden | "baseball cap": 17 of 17 others dimmed, 18 of 18 slots drawn
ZEDQA rt_inv PASS Find (Equipment) cleared: every slot lit again | 18 of 18
ZEDQA rt_inv PASS the Skills tab draws its skill rows (for Find)
ZEDQA rt_inv PASS Find (Skills): the skill typed stays lit, the others dim | "aiming": 34 of 34 others dimmed
ZEDQA rt_inv PASS Find (Skills) cleared: the rows are lit again
ZEDQA rt_inv PASS License card: forced Simple and narrow, it draws Simple and narrow | simple true, tall true
ZEDQA rt_inv PASS on screen (the license card, Simple and narrow): every ZeD window and pop-up inside 1280x800 | 6 seen
ZEDQA rt_inv PASS License card: forced Immersive and wide, it draws Immersive and wide | simple false, tall false
ZEDQA rt_inv PASS on screen (the license card, Immersive and wide): every ZeD window and pop-up inside 1280x800 | 6 seen
ZEDQA rt_inv PASS Photo: a press on it swaps bust and full body | false -> true
ZEDQA rt_inv PASS Photo: on the full body the wheel zooms | 0 -> -2
ZEDQA rt_inv PASS a pot of water and food on the player: the Cooking tab is on the strip | loot equip health thermal cooking identity journal skills
ZEDQA rt_inv PASS the pot taken back: the Cooking tab leaves the strip
ZEDQA rt_inv PASS a fishing rod in the hand: the World window offers the Fishing tab | loot craft build furniture maps forage animals fishing
ZEDQA rt_inv PASS the rod put away (no water near): the Fishing tab leaves the strip
ZEDQA rt_inv PASS Moodle notices on: a moodle that changes queues its notice | boredom 0 -> 90; queued: HEAVY_LOAD BORED NOXIOUS_SMELL
ZEDQA rt_inv PASS Moodle notices: the notice shows its few seconds and leaves | left:
ZEDQA rt_inv PASS paused under a window: the Paused balloon shows at the top of the screen | box true at y 5
ZEDQA rt_inv PASS on screen (the paused balloon): every ZeD window and pop-up inside 1280x800 | 8 seen
ZEDQA rt_inv PASS playing again, the Paused balloon goes
ZEDQA rt_inv PASS an unbound controller's press files "Controller plugged in" in Messages | note true, listed true, game list box false
ZEDQA rt_inv PASS the Simple guide window opens with its topics
ZEDQA rt_inv PASS the guide window: a topic's row pressed shows that topic | vaulting, want vaulting
ZEDQA rt_inv PASS the guide window: Next shows the topic after it | aiming, want aiming
ZEDQA rt_inv PASS restock: a kind of thing the character lacks is found
ZEDQA rt_inv PASS restock: a loadout asks for a Base.Twine the crate holds
ZEDQA rt_inv PASS restock: its step shows in the thought bubble over his head while it runs | line Restock / Twine, Crate, 1 of 1; bubble RESTOCK / TWINE, CRATE, 1 OF 1; from restock; pin loaded false
ZEDQA rt_inv PASS restock: the bubble names the thing it gets next, where it is and the count | want Twine, ... 1 of 1; saw Twine, Crate, 1 of 1 (bubble TWINE, CRATE, 1 OF 1)
ZEDQA rt_inv PASS restock: the missing thing comes out of the crate to the character, the list done | done true, stopped nil
ZEDQA rt_inv PASS restock: the list done, a green check shows over his head and the bubble's line goes | check seen true, line false, bar line false
ZEDQA rt_inv PASS restock: the check alone says done (no action Done bubble under it) | the action's end seen while the check was up: false (watched 90 ticks)
ZEDQA rt_inv PASS the bag holds all its own things again | 29 of 29
ZEDQA rt_inv end: 132 pass, 0 fail, 8 skipped
ZEDQA rt_inv VERDICT PASS 132
ZEDQA rt_inv DONE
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
