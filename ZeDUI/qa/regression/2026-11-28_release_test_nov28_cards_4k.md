# ZeD-UI regression - 2026-11-28 12:08 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-11-28 12:08:45 |
| Finished | 2026-11-28 12:11:29 (2 min 44 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.22.2 3d39148846 |
| Mod version | 0.3.0-beta21c |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\rt_cards_only.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 35652 to 35656 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 35655, 35656)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 7 |  |  |
| 2 | rt_kit.lua | rtk | PASS | 1 |  |  |
| 3 | rt_cards.lua | rt_cards | PASS | 46 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 7 s

- go 35652 at 12:10:03

```text
[ZeD.QA] state #1 speed=1 paused=false player=911,13039 grid=19 inCar=false vehicles=44 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 911,13039,0 to the drag strip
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

- go 35653 at 12:10:14

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rtk kit ready: player 0, screen 3840x2160
[ZeD.QA] run #2 ok=true
ZEDQA rtk DONE
```

### 3. rt_cards.lua (`ZEDQA rt_cards`) - PASS, 46 s

- go 35654 at 12:10:18

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA rt_cards start (260 steps)
[ZeD.QA] run #3 ok=true
ZEDQA rt_cards PASS an apple, a bat, a book and a pencil are given | Apple, Baseball Bat, Book: "Agent Under Fire", by Sir Hugo Klebb, Pencil
ZEDQA rt_cards PASS a berry is named as the game's list names it | Unknown Berry (Fresh) (want Unknown Berry, Herbalist false)
ZEDQA rt_cards PASS an unpackaged apple shows its nutrition only to a Nutritionist | shown false, Nutritionist false
ZEDQA rt_cards PASS the Character window's list shows the main inventory | none
ZEDQA rt_cards PASS pad: the focus lands on the apple's row (FocusManager, charMainInv)
ZEDQA rt_cards PASS pad: A on the apple's row opens its card | Apple
ZEDQA rt_cards PASS pad: the card is half or full wide | 385
ZEDQA rt_cards PASS on screen (the apple's item card (pad)): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_cards PASS pad: the focus goes back to the apple's row, its card still open
ZEDQA rt_cards PASS pad: A on the row whose card is open opens the game's menu for the apple (ZeD's menu) | menu ZeD_ContextList, on the apple true
ZEDQA rt_cards PASS on screen (the apple's menu (pad A)): every ZeD window and pop-up inside 3840x2160 | 6 seen
ZEDQA rt_cards PASS on screen (the apple's menu (pad A)): every level of the list | 1 levels
ZEDQA rt_cards PASS eat: the card shows EAT and the pad's focus lands on it | EAT MORE
ZEDQA rt_cards PASS eat: A held on Eat queues the game's own eat (ISEatFoodAction) | ISEatFoodAction
ZEDQA rt_cards PASS mouse: its row is in the Character window's list | Baseball Bat
ZEDQA rt_cards PASS mouse: a click on the bat's row opens its card | Baseball Bat
ZEDQA rt_cards PASS mouse: the card is half (220) or full (480) wide | 385
ZEDQA rt_cards PASS facts: the card shows the bat's weight | 2.0 kg (want 2.0 kg)
ZEDQA rt_cards PASS facts: the card's facts show the bat's condition | 15 / 15 (want 15 / 15)
ZEDQA rt_cards PASS on screen (the bat's item card): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS width: the drawer's card is the compact one (under 320) and it draws its name row, back bar and verbs | 385 wide, 2 verbs
ZEDQA rt_cards PASS rename: the pad's focus lands on the card's name row (name_row)
ZEDQA rt_cards PASS rename: A on the name row opens the rename prompt with the bat's name | Baseball Bat
ZEDQA rt_cards PASS on screen (the rename prompt): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS rename: OK names the bat as typed | ZeD QA bat
ZEDQA rt_cards PASS rename: the prompt opens again
ZEDQA rt_cards PASS rename: Cancel leaves the name as it was | ZeD QA bat
ZEDQA rt_cards PASS lists: the card shows its Lists mark and the pad's focus lands on it (toggle_lists) | true
ZEDQA rt_cards PASS lists: A on the Lists mark opens the lists' pop-up | Baseball Bat in lists
ZEDQA rt_cards PASS on screen (the Lists pop-up): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS on screen (the Lists pop-up): every level of the list | 1 levels
ZEDQA rt_cards PASS lists: the pop-up opens at the card (from the mark's lower left) | 957+443 vs card 812
ZEDQA rt_cards PASS read: its row is in the Character window's list | Book: "Agent Under Fire", by Sir Hugo Klebb
ZEDQA rt_cards PASS read: a click on the book's row opens its card | Book: "Agent Under Fire", by Sir Hugo Klebb
ZEDQA rt_cards PASS read: the card shows READ and the pad's focus lands on it | READ MORE
ZEDQA rt_cards PASS read: Read queues the game's own read (ISReadABook) | ISReadABook
ZEDQA rt_cards PASS equip: its row is in the Character window's list | Baseball Bat
ZEDQA rt_cards PASS equip: the bat's card opens again | Baseball Bat
ZEDQA rt_cards PASS equip: the card shows EQUIP and the pad's focus lands on it | EQUIP MORE
ZEDQA rt_cards PASS equip: Equip puts the bat in the hand (the game's equip action) | Baseball Bat
ZEDQA rt_cards PASS equip: the card now reads the bat as equipped | equipped
ZEDQA rt_cards PASS width: the Equip tab opens the bat's card at full width (480) and it draws its back bar and verbs | 840 wide, item Baseball Bat
ZEDQA rt_cards PASS on screen (the Equip tab's card): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS width: the card's back key returns the Equip tab to its list
ZEDQA rt_cards PASS drop: its row is in the Character window's list | Pencil
ZEDQA rt_cards PASS drop: a click on the pencil's row opens its card | Pencil
ZEDQA rt_cards PASS drop: the card shows MORE and the pad's focus lands on it | EQUIP MORE
ZEDQA rt_cards PASS drop: MORE opens the pencil's whole context menu | true
ZEDQA rt_cards PASS more: the menu MORE opens is the pencil's, and it shows | ZeD_ContextList, on the pencil true
ZEDQA rt_cards PASS on screen (the pencil's MORE menu): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS on screen (the pencil's MORE menu): every level of the list | 1 levels
ZEDQA rt_cards PASS drop: the menu has the game's Drop and it can be picked | picked
ZEDQA rt_cards PASS drop: Drop puts the pencil on the ground (the game's drop action) | world item true, container nil
ZEDQA rt_cards PASS tool verbs: a dull knife, a whetstone, a dirty shirt, sewing things and a barrel of water | knife true, shirt true, water true
ZEDQA rt_cards PASS sharpen: its row is in the Character window's list | Hunting Knife
ZEDQA rt_cards PASS sharpen: the card offers sharpen and the pad's focus lands on it
ZEDQA rt_cards NOTE sharpen: one frame after A the queue holds none
ZEDQA rt_cards PASS sharpen: A on it queues the game's own action (Craft) | ISHandcraftAction
ZEDQA rt_cards PASS repair: its row is in the Character window's list | Hunting Knife
ZEDQA rt_cards PASS repair: with no fixing for the knife, the card offers no repair (verb_repair) | card true, repair stop false
ZEDQA rt_cards PASS wash: its row is in the Character window's list | T-shirt
ZEDQA rt_cards PASS wash: the card offers wash and the pad's focus lands on it
ZEDQA rt_cards NOTE wash: one frame after A the queue holds none
ZEDQA rt_cards PASS wash: A on it queues the game's own action (ISWashClothing) | ISWashClothing
ZEDQA rt_cards PASS pad all: its row is in the Character window's list | T-shirt
ZEDQA rt_cards PASS pad all: the card offers pad_all and the pad's focus lands on it
ZEDQA rt_cards NOTE pad all: one frame after A the queue holds none
ZEDQA rt_cards PASS pad all: A on it queues the game's own action (ISRepairClothing) | ISRepairClothing ISRepairClothing ISRepairClothing
ZEDQA rt_cards PASS repair all: its row is in the Character window's list | T-shirt
ZEDQA rt_cards PASS repair all: the card offers repair_all and the pad's focus lands on it
ZEDQA rt_cards NOTE repair all: one frame after A the queue holds none
ZEDQA rt_cards PASS repair all: A on it queues the game's own action (ISRepairClothing) | ISRepairClothing
ZEDQA rt_cards PASS preview: the Craft tab lists a recipe row in view
ZEDQA rt_cards PASS preview: a click on the recipe's row opens its craft card (the icon at its top) | RipClothing
ZEDQA rt_cards PASS preview: a click on the craft card's icon opens the recipe preview card | preview
ZEDQA rt_cards PASS preview: the preview card is the half card (220) | 385
ZEDQA rt_cards PASS on screen (the recipe preview card): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS preview: picking another recipe closes the preview card | nil
ZEDQA rt_cards PASS generator: placed beside the character
ZEDQA rt_cards PASS generator: ZeD's hook is on the game's Info
ZEDQA rt_cards PASS generator: the game's Info opens ZeD's generator card on it | generator
ZEDQA rt_cards PASS generator: the card is the full card (480) | 840
ZEDQA rt_cards PASS generator: the card reads its fuel and condition | 10 / 90 (want 10 / 90)
ZEDQA rt_cards PASS generator: the card says it is off | Off
ZEDQA rt_cards PASS on screen (the generator card): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS generator: connected with fuel, its engine switch is live (gen:engine)
ZEDQA rt_cards PASS generator: the engine switch starts it (the game's own activate)
ZEDQA rt_cards PASS generator: running, its card reads it on | Running
ZEDQA rt_cards PASS generator: the engine switch again stops it
ZEDQA rt_cards PASS generator: with no fuel the engine switch refuses (nothing to run) | reason Turn on: needs fuel, zone run true, verb on false, queued none, on false
ZEDQA rt_cards PASS fire: a campfire made beside the character (the game's campfire system)
ZEDQA rt_cards PASS fire: ZeD's hook is on the campfire's Info
ZEDQA rt_cards PASS fire: the campfire is in the world
ZEDQA rt_cards PASS fire: the campfire's Info opens ZeD's fire card | fire campfire
ZEDQA rt_cards PASS fire: a new campfire reads no fuel and not lit | 0 false
ZEDQA rt_cards PASS fire: the card says Out | Out
ZEDQA rt_cards PASS on screen (the fire card): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS fire: with fuel carried, the card lists it to add (fire:fuel:1)
ZEDQA rt_cards PASS fire: Add fuel adds fuel time (the game's add fuel) | 0 -> 120
ZEDQA rt_cards PASS fire: with matches and paper, the card offers Light (fire:light:1)
ZEDQA rt_cards PASS fire: Light lights it (the game's light) and the pill reads burning | Burning
ZEDQA rt_cards PASS fire: a lit campfire beside the character logs no exception (its flame has no window) | pcall true, answer false
ZEDQA rt_cards PASS fire: Put out puts the lit campfire out (the game's put-out action)
ZEDQA rt_cards PASS laundry: a washer placed beside the character | appliances_laundry_01_4
ZEDQA rt_cards PASS laundry: the washer is in the World window's container list
ZEDQA rt_cards PASS laundry: the washer's container row has ZeD's gears button | take same floor obj:ZeDLaundry
ZEDQA rt_cards PASS laundry: the gears button opens ZeD's laundry card on the washer | laundry
ZEDQA rt_cards PASS laundry: the card says it is off | Off
ZEDQA rt_cards PASS laundry: the card reads the power as the game has it | false vs false
ZEDQA rt_cards PASS on screen (the laundry card): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS fridge: a fridge placed beside the character, milk inside | true
ZEDQA rt_cards PASS fridge: the World window lists the fridge by name | Fridge
ZEDQA rt_cards PASS fridge: it opens in the Loot pane
ZEDQA rt_cards PASS fridge: the pane lists what is inside (the milk) | 7
ZEDQA rt_cards PASS on screen (the fridge in the Loot pane): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS stove: a range placed beside the character
ZEDQA rt_cards PASS stove: ZeD's hook is on the game's stove settings
ZEDQA rt_cards PASS stove: the game's stove settings open ZeD's stove (its face popped out, or the Craft tab on it) | face true, station nil
ZEDQA rt_cards PASS stove: its state reads as the game has it (power, switch) | No power (want No power)
ZEDQA rt_cards PASS on screen (the stove): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS band: the stove's container row draws its button band
ZEDQA rt_cards SKIP band: the stove's buttons scroll sideways (they all fit the list's 651 px here (no overflow))
ZEDQA rt_cards PASS oven: the stove has power (the grid, or the generator beside it run for the test)
ZEDQA rt_cards PASS oven: the stove is bound in the Craft tab, its panel's controls drawn
ZEDQA rt_cards PASS oven: a knob or key on its panel changes the stove's setting | heat: heat 200 -> 250, timer -1 -> -1
ZEDQA rt_cards PASS oven: its timer knob sets the timer | -1 -> 60
ZEDQA rt_cards PASS oven: its power key turns the stove on (the game's stove command) | on
ZEDQA rt_cards PASS oven: pressed again it turns off
ZEDQA rt_cards PASS pop-out: the stove's panel (Simple) has its pop-out button
ZEDQA rt_cards PASS pop-out: the stove opens in its own window, centred | up true, middle 1919 of 3840
ZEDQA rt_cards PASS on screen (the stove's own window): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS pop-out: the tab's bring-it-back closes the stove's window
ZEDQA rt_cards PASS pop-out: letting the station go closes its window | opened again true
ZEDQA rt_cards PASS station: a Primitive Kiln built beside the character (a craft bench) | 1 objects
ZEDQA rt_cards PASS station: the game's station option binds the kiln in the World window's Craft tab | Primitive Kiln
ZEDQA rt_cards PASS station: the kiln reads in use by you | In use by you
ZEDQA rt_cards PASS station: the kiln holds the game's one-player lock for you
ZEDQA rt_cards PASS on screen (the kiln in the Craft tab): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards SKIP a mod's general station card (StationGeneral.lua) (no mod station is installed on the release-test save)
ZEDQA rt_cards PASS rack: a herb drying rack built beside the character | 2 objects
ZEDQA rt_cards PASS rack: bound in the Craft tab, its Add offers the basil carried
ZEDQA rt_cards NOTE rack Add: queue ISItemSlotAddAction ISItemSlotAddAction, free output slots 20, distance 1.4, basil 2
ZEDQA rt_cards PASS rack: Add puts the basil into its input slots (the game's slot action) | 2 -> 0 carried
ZEDQA rt_cards PASS rack: its input slots show the basil to take
ZEDQA rt_cards SKIP rack: Take all empties the output (nothing has dried (the drying takes 24 game hours); a slot's take is checked instead)
ZEDQA rt_cards PASS rack: a slot's take brings the basil back out (the game's slot action) | 0 -> 1 carried
ZEDQA rt_cards PASS rack: Start runs it (isRunning)
ZEDQA rt_cards NOTE rack stop: at the press, isUsingPlayer true (getUsingPlayer you), isStopRequested false, isRunning true, Start zone true running false
ZEDQA rt_cards NOTE rack stop: just after the press, queue none, isUsingPlayer true (getUsingPlayer you), isStopRequested true
ZEDQA rt_cards PASS rack: Start pressed again stops it (its stop request is taken) | isRunning false, isStopRequested false, queue none
ZEDQA rt_cards NOTE rack stop: at the check, isUsingPlayer true (getUsingPlayer you)
ZEDQA rt_cards NOTE rack stop (ZeD Stop): unwrapped; isValid ran 0 times, perform 0 times
ZEDQA rt_cards NOTE rack Cancel: the first stop stopped it; Start pressed again before the comparison
ZEDQA rt_cards NOTE rack Cancel: before the comparison, isRunning true, isStopRequested false, queue none, restarted true
ZEDQA rt_cards NOTE rack Cancel: safe mode on (was 1), ZeD.Safe.on() true, isUsingPlayer true (getUsingPlayer you)
ZEDQA rt_cards NOTE rack Cancel: the game's window is open, isUsingPlayer false (getUsingPlayer nil), isRunning true, isStopRequested false, same component as ZeD's false
ZEDQA rt_cards NOTE rack stop (game Cancel): isValid ran (call 1) -> false, funcCanStart true, isUsingPlayer false (getUsingPlayer nil)
ZEDQA rt_cards NOTE rack Cancel: cancelCraft called, queue ISGenericCraftStart
ZEDQA rt_cards NOTE rack stop (game Cancel): isValid ran (call 2) -> false, funcCanStart true, isUsingPlayer false (getUsingPlayer nil)
ZEDQA rt_cards NOTE rack Cancel: queue empty, after the game's Cancel isRunning true, isStopRequested false, isUsingPlayer false (getUsingPlayer nil)
ZEDQA rt_cards NOTE rack stop (game Cancel): unwrapped; isValid ran 2 times, perform 0 times
ZEDQA rt_cards NOTE rack Cancel: safe mode option put back to 1, ZeD.Safe.on() false
ZEDQA rt_cards NOTE rack Cancel: with ZeD back, isRunning true, isStopRequested false, ZeD.Safe.on() false
ZEDQA rt_cards PASS tab strip (Character window): a press on Skills opens it | tab skills
ZEDQA rt_cards PASS tab strip (Character window): Skills pressed again folds back to Loot | tab loot
ZEDQA rt_cards PASS Loot snaps the Character window to the inventory alone, its right edge kept | 777 wide, want 777; right 1911, anchor 1911
ZEDQA rt_cards SKIP tab strip scroll arrows (the strip shows every tab at this size (no overflow, no arrows))
ZEDQA rt_cards PASS tab strip (World window): a press on Craft opens it | tab craft
ZEDQA rt_cards PASS tab strip (World window): Craft pressed again folds back to Loot | tab loot
ZEDQA rt_cards NOTE halves at the wait's end: pad=false, cw.drag=table 0x598269993{ active=false, pending=false, ghostCount=0, ghostX=0, ghostY=0, startX=0, startY=0, threshold=4 }, cw.dragActive=false, ww.drag=table 0x728426660{ active=false, pending=false, ghostCount=0, ghostX=0, ghostY=0, startX=0, startY=0, threshold=4 }, ww.dragActive=false, moving=nil, pinned=false, outSince-now=nil, halves=table 0x369123791{ key=char, side=left, strip=_tabStripPanel, zone=charTitlePins, inv=table 0x114518228, drawer=table 0x1654552975, rightRect=table 0x516788912, both=table 0x190219967, dragMine=false, invShown=true, lastEffW=840, foldTab=skills, leftRect=table 0x383699657 }, halves.drawer=table 0x1654552975{ pinned=false, rolled=true }, drawer.out=nil, drawer.rolled=true, drawer.pinned=false, invDrawerOpen=true, _drawerOpen=false, _drawerMode=nil, mouseDown0=false, mouseDown1=false, absX=294, absY=0, width=1617, shownH=735, spot=1920,24, mouse=1920,24, split=903, hit(drawer)=false/false
ZEDQA rt_cards PASS halves: the unpinned drawer rolls up after 2 s with the pointer away | 2088 ms
ZEDQA rt_cards PASS halves: the rolled drawer keeps its tab (Skills) | folded skills, shaded false, tab skills
ZEDQA rt_cards PASS queued transfers: both moves waiting show on their rows (InvTip.queued) | 2 of 2
ZEDQA rt_cards PASS queued transfers: the queue stopped, no row shows a move waiting | 0 still shown
ZEDQA rt_cards PASS watch: the game's clock and speed controls are parked off screen | clock y -4000, speed controls y -3928
ZEDQA rt_cards PASS Maps: the header has its Key button
ZEDQA rt_cards PASS Maps: the Key button opens the map's key | true
ZEDQA rt_cards PASS on screen (the map's key): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS Maps: the key's close box shuts it | false
ZEDQA rt_cards PASS Read Map: a town map is given |
ZEDQA rt_cards PASS Read Map on a paper map opens ZeD's map on that paper (a pop-out) | Base.MuldraughMap:zombie.inventory.types.MapItem@194655e2
ZEDQA rt_cards PASS on screen (the paper map): every ZeD window and pop-up inside 3840x2160 | 7 seen
ZEDQA rt_cards PASS Read Map: the paper gone from the main inventory, its map folds away
ZEDQA rt_cards PASS wheel: the game's emote wheel opens drawn ZeD's way (menu._zed) | opened true, zed true
ZEDQA rt_cards PASS on screen (the emote wheel): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS wheel: a click towards a slice runs that slice's command | slice under the click 2, ran 2
ZEDQA rt_cards PASS form card: it opens from its spec and shows
ZEDQA rt_cards PASS on screen (the form card): every ZeD window and pop-up inside 3840x2160 | 8 seen
ZEDQA rt_cards PASS form card: A on its check row runs the row | 1 runs
ZEDQA rt_cards PASS form card: B is its cancel and the card closes | cancel 1, finished 1
ZEDQA rt_cards PASS put back: the things given are taken back | 0 left
ZEDQA rt_cards PASS put back: the campfire is gone
ZEDQA rt_cards PASS put back: everything placed or built is taken away | 0 left
ZEDQA rt_cards end: 168 pass, 0 fail, 4 skipped
ZEDQA rt_cards VERDICT PASS 168
ZEDQA rt_cards DONE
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
