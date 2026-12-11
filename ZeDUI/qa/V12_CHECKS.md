# 1.2 in the game: what to check, riskiest first

Branch `bridges-12`. Nothing on it has been run in the game (Dec 10 2026). The earlier pieces' checks are their
FEATURE_MAP rows: item card rows, page buttons, mod pages, moodle frameworks, dashboard extras, the mini-map and full
map, side buttons, menu items. First, with no other mod on: the windows look and run as 1.1 does.

1. Containers mods add (Trucksmith 3812497744, Unified Carts 3841311674): list right, transfers work, nothing doubled,
   gone when he walks off or drives. Several such mods together: no errors.
2. Marks on rows (Has Been Read 2544353492, Known And Collected 2881764317, Seed Season 3734639991, Item Rarity
   3662387304): 500 items on the floor, frame cap off; `ZeD.RowMarks._worst` 2 ms or less. Marks beside long names, in
   grid and shaped cells. My So-Called Snack 2877535263 and Sunshi's Coolers 3682702613: an item changes once only.
3. Whole dashboards (Realistic Dashboard 3635591071, Banger's Retro 3739256322, Retro Digital 3743082626): load at the
   wheel, get in and out, change seats: one dash, never none or two. Dashboard unticked in ZeD setup while driving.
4. Generator card (Better Generator Info 3576056135, Visible Generator Range 2972289937): no stray window, the range goes
   with the card, the buttons by mouse and pad, frame rate. Safe mode with the card open: the range goes.
5. The Shortcut 3470659758: flick through recipes on Craft and Build; its button by mouse and pad; no slow frames.
   Practice Crafting Skills 3765795716: only its recipes go. Tool Priority 3715296334: its window opens on the recipe.
6. Reorder The Hotbar 2903771337: drag full, empty and in-hand slots; Y on a pad; number keys follow; reload; a server.
7. Context Menu Cleanup 3780688809, before and after ZeD: a row hidden in the menu and in a submenu; no pointer on a pad.
8. Plain Moodles Redone 3772979228 left, right and bottom: each moodle once. Companion Dogs 3740052292 in all three.
   The map's labels on 42.23 with Companion Dogs on.
9. Better Server Settings 2756434288: Edit, Mods, Choose mods, accept, Save, reopen: kept.
10. Plant card with Improved Farming 3470852353 (Farming 3 or more): the rows, the frame rate; sow from the card.
11. Stove with Automatic Stove Shutoff 3526968739. Horses (3661336777) on a hook and in a trailer. A trailer home's heater
    from the first seat (3402493701).
12. Better Auto Mechanics 3635856965: right-click and X on the glove box. Tsar's armor (3402491515): Uninstall gray.
13. True Music Radio 3631572046, Unseasonal Weather 3582891045 at 112.2, Multi-VHS TVs 3776747895.
14. Start map: Constown 3480990544, New Hartburg 3741334453, Tikitown 3037854728, Cedar Hill 2915656059 (its picture
    follows the picked town).
15. Minimal Hotbar 3688576740: the belt fades. TwisTonFire minimap 3572564421: shut it, bring it back from the belt.
    CH Status HUD 3776182375: hide moodles. The Psychopath Trait 3736555309: the frenzy icon.

## Second round (Dec 10 2026, evening), riskiest first

With no other mod on:

16. Dragging, the drop code was changed twice: list to list, onto the belt, the doll and the floor, from Equipment, out of
    a car, over a tab, over a game window, two quick drags in a row. Nothing doubled, lost, dropped or put on by surprise.
17. Right-click menus, both looks: a right-click elsewhere still shuts the menu; X, Y and B on a pad.
18. Crafting and Building: the once-a-second row refresh runs across frames (3,576 recipes: the worst frame was 41 ms).
    Leave Crafting and come straight back on Show: Ready: the list stays whole. Craft, search, change station meanwhile.
19. Moodles: hover and click, no blink, Hungry, Thirsty and wounds still open their lists. The 3D placing card's sliders
    run as before. The exercise list, Identity, the butcher hook, a station and the server's mods page look as in 1.1.

With mods:

20. The map (ZeD_MapLayers.lua runs the mods' drawing every frame: frame rate, pan, zoom, tilt): Military Grid
    2928660831, Reactive Sound Events 3656190498, Better World Map 3794379457, Derpy Autodrive 3775160975, Route Finder
    3794687247, Dead Man's Dossier 3675740871, Share Map Notes 3676995511. Several at once. On a server: the chat stays put.
21. Containers: Extended Categories 3650035249 and Guns of Tien 3820183693 with 500 things (a hitch when one opens?),
    Reorder Containers 2901962885, Smarter Storage 3290232938, Proximity Inventory 2847184718's key.
22. 3D Gun Racks 3784677588, 3D Equipment Lockers 3793403177, ShelterHold Beehive 3596827035, Computer Mod 3725497089:
    their windows open, things drag in and out of ZeD's lists.
23. Common Sense 2875848298 and Condition On Dash 3306168142: the ammo tab and the lamps' colors. High Beams 3438126404.
24. Picking Meister 3422220305: ticks by right-click and Y. Obvious Skill Tapes 3739168410. Item Condition Overlay
    3641048285. Horse Utility 3784003967 while riding. Medical Meister 3173649443: a click on a moodle.
25. More Car Features 3520758551: Alt and a number, the number past the last seat, Y on a pad.
26. Crafting beside a loaded pallet (Useful Pallets 3813053718); smelting Max (Break Big Rocks 3538602374).
27. Buildable Roofs & Garage Doors 3805628478: its row on the right-click menu starts a roof and a door; a pad too.
28. The Only Cure 3580276809: the First aid wheel, then an amputation from it. Interactive Tailoring 3522680786: Inspect.
    Psychopath Trait 3736555309 and Butchering Animals Plus 3432399223: the hook's window. All In One Tool 3589758717.
29. Detailed Descriptions 3387957272 (Identity, character creation), Easy Exercise 3768745256 (the list's last row), Mod
    Load Order Sorter 3423660713 (Host, a server's mods page), Mod Update and Alert 3077900375, No Welcome Window
    3389338537 (Mods, first time).

## Tab speed (Dec 10 2026, night)

30. Temperature, Equipment (list and doll), Identity's Hair and beard, Radio and Skills do less work a frame. Nothing
    should look different: opening height and full height, scrolled by mouse and pad, theme, text size and language
    changed while open, two players. Time the tabs with `ZEDQA_FRESH_STOPS` nil and true (zedqa_prelude.lua:16), then
    `ZeDUI/tools/qa/archive/zedqa_tab_cost.lua`. Tonight, with it true: Radio 21.0 ms, Temperature 20.3, Identity 20.2,
    Equipment 19.6, both windows on lists 11.4.
31. True Music 3397198968 loaded before ZeD: a boombox opens its window, a plain radio ZeD's. Wallpapers and More Paint
    2999595757: siding from the Build tab. 3D Working TVs 3821610732: a room's TV opens the game's window. A halftrack
    or Kubelwagen (3823702935, 3824835985, 3827541519): its own dash only. Project A-Life 3803984183 on the map.
32. Pad, D-pad Up with Companion Dogs 3740052292, Lifestyle and Authentic Animations: their slices come last and run.
    Draw On The Map: craft Drawing Paper, draw on it, shut it, open it. AnruisiTown's helicopter: one panel.
33. Soundoptions 3575778063: Options, Audio, Advanced, by mouse and pad, at the desk and in game. Hands 3786918614:
    Alt and a click on a row. Better Crafting 3618123324: its sort. Visible Vehicle Coupling 3807182783: row names.
