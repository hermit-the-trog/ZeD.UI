# ZeD-UI regression - 2026-12-07 14:04 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 14:04:11 |
| Finished | 2026-12-07 14:10:02 (5 min 50 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\wt_prof_only.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42493 to 42497 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42496, 42497)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |  |  |
| 2 | wt_kit.lua | wtk | PASS | 1 |  |  |
| 3 | wt_prof.lua | wtf | PASS | 240 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 1 s

- go 42493 at 14:05:28

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. wt_kit.lua (`ZEDQA wtk`) - PASS, 1 s

- go 42494 at 14:05:33

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtk ready: WT.run(world, tag, last); the driver's files zedqa_wt_req.txt and zedqa_wt_ack.txt
[ZeD.QA] run #2 ok=true
ZEDQA wtk VERDICT PASS 1
ZEDQA wtk DONE
```

### 3. wt_prof.lua (`ZEDQA wtf`) - PASS, 240 s

- go 42495 at 14:05:37

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtf the Context menu setting was 2 (1 the icon strip, 2 the List)
ZEDQA wtf window timings in the plain world, 3840x2160; asking the driver
[ZeD.QA] run #3 ok=true
ZEDQA wtf PASS the driver answers: ok driver pid 11956
ZEDQA wtf part zed: 56 steps
ZEDQA wtf WT|plain|zed|unpin_r1|react=0|frames=0|settle=0|idle=16.9|avg=17.1|worst=21|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r1|react=0|frames=0|settle=0|idle=16.2|avg=16.9|worst=24|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r1|react=20|frames=1|settle=20|idle=16.6|avg=16.5|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r1|
ZEDQA wtf WT|plain|zed|open_r1|react=113|frames=6|settle=113|idle=16.6|avg=16.9|worst=29|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r1|react=157|frames=5|settle=157|idle=16.6|avg=19.7|worst=88|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r1|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=30/1 b_addDefault=0/1 b_build=34/1 b_pins=0/1 b_strip_new=0/1 b_strip_init=0/1 b_strip_open=1/1 b_menu_prerender1=35/1 b_menu_render1=0/1 c_strip_prerender1=2/1 c_strip_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r1|react=-|frames=-|settle=-|idle=16.8|avg=15.6|worst=24|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer (no change seen) | note: clicked 79,113, menus open now 0, walk-to pointer up false
ZEDQA wtf WT|plain|zed|walk_pick_r1|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|zed|walk_pick_r1|
ZEDQA wtf WT|plain|zed|unpin_r2|react=0|frames=0|settle=0|idle=16.8|avg=16.4|worst=24|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r2|react=0|frames=0|settle=0|idle=16.7|avg=16.9|worst=24|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r2|react=29|frames=1|settle=29|idle=16.5|avg=16.9|worst=29|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r2|
ZEDQA wtf WT|plain|zed|open_r2|react=93|frames=5|settle=93|idle=16.7|avg=17.0|worst=28|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r2|react=114|frames=6|settle=114|idle=16.7|avg=17.4|worst=34|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r2|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=16/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_strip_new=1/1 b_strip_init=0/1 b_strip_open=0/1 b_menu_prerender1=1/1 b_menu_render1=0/1 c_strip_prerender1=1/1 c_strip_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r2|react=-|frames=-|settle=-|idle=16.3|avg=16.7|worst=22|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer (no change seen) | note: clicked 79,113, menus open now 0, walk-to pointer up false
ZEDQA wtf WT|plain|zed|walk_pick_r2|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|zed|walk_pick_r2|
ZEDQA wtf WT|plain|zed|unpin_r3|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=22|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r3|react=0|frames=0|settle=0|idle=16.6|avg=16.8|worst=22|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r3|react=16|frames=1|settle=16|idle=16.6|avg=16.6|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r3|
ZEDQA wtf WT|plain|zed|open_r3|react=103|frames=6|settle=103|idle=16.6|avg=17.1|worst=23|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r3|react=98|frames=5|settle=98|idle=16.6|avg=17.6|worst=36|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r3|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=18/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_strip_new=0/1 b_strip_init=0/1 b_strip_open=0/1 b_menu_prerender1=0/1 b_menu_render1=0/1 c_strip_prerender1=1/1 c_strip_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r3|react=-|frames=-|settle=-|idle=16.6|avg=16.4|worst=19|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer (no change seen) | note: clicked 79,113, menus open now 0, walk-to pointer up false
ZEDQA wtf WT|plain|zed|walk_pick_r3|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|zed|walk_pick_r3|
ZEDQA wtf WT|plain|zed|unpin_r4|react=0|frames=0|settle=0|idle=16.9|avg=16.1|worst=23|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r4|react=0|frames=0|settle=0|idle=16.9|avg=16.3|worst=25|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r4|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|a click on the close box closes the window (the game never saw the input: up)
ZEDQA wtf PROF|zed|close_r4|
ZEDQA wtf WT|plain|zed|open_r4|react=97|frames=6|settle=97|idle=17.2|avg=16.6|worst=27|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r4|react=112|frames=5|settle=112|idle=16.5|avg=17.6|worst=39|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r4|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=22/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_strip_new=0/1 b_strip_init=0/1 b_strip_open=0/1 b_menu_prerender1=0/1 b_menu_render1=0/1 c_strip_prerender1=1/1 c_strip_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r4|react=-|frames=-|settle=-|idle=16.8|avg=16.2|worst=34|slow=1|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer (no change seen) | note: clicked 79,113, menus open now 0, walk-to pointer up false
ZEDQA wtf WT|plain|zed|walk_pick_r4|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|zed|walk_pick_r4|
ZEDQA wtf WT|plain|zed|unpin_r5|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=19|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r5|react=0|frames=0|settle=0|idle=16.7|avg=16.7|worst=21|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r5|react=13|frames=1|settle=13|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r5|
ZEDQA wtf WT|plain|zed|open_r5|react=123|frames=7|settle=123|idle=16.7|avg=16.9|worst=23|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r5|react=99|frames=5|settle=99|idle=16.5|avg=17.5|worst=34|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r5|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=2/1 a_createMenu=18/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_strip_new=0/1 b_strip_init=0/1 b_strip_open=0/1 b_menu_prerender1=0/1 b_menu_render1=0/1 c_strip_prerender1=0/1 c_strip_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r5|react=-|frames=-|settle=-|idle=16.7|avg=16.6|worst=21|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer (no change seen) | note: clicked 79,113, menus open now 0, walk-to pointer up false
ZEDQA wtf WT|plain|zed|walk_pick_r5|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|zed|walk_pick_r5|
ZEDQA wtf WT|plain|zed|unpin_r6|react=0|frames=0|settle=0|idle=16.7|avg=16.5|worst=20|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r6|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=23|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r6|react=22|frames=1|settle=22|idle=16.7|avg=16.6|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r6|
ZEDQA wtf WT|plain|zed|open_r6|react=106|frames=6|settle=106|idle=16.8|avg=16.8|worst=21|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r6|react=100|frames=5|settle=112|idle=16.6|avg=16.8|worst=33|slow=0|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r6|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=17/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=3/1 b_menu_prerender1=3/1 b_menu_render1=0/1 c_list_prerender1=1/1 c_list_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r6|react=0|frames=0|settle=0|idle=16.8|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 2357,1453, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|zed|walk_pick_r6|react=325|frames=18|settle=2786|idle=16.3|avg=17.3|worst=59|slow=2|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.5 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 593 ms, empty again at 3350 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|zed|walk_pick_r6|d_worldPress=0/1
ZEDQA wtf WT|plain|zed|unpin_r7|react=0|frames=0|settle=0|idle=16.4|avg=17.0|worst=23|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r7|react=0|frames=0|settle=0|idle=16.5|avg=16.4|worst=22|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r7|react=0|frames=0|settle=0|idle=16.7|avg=16.4|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r7|
ZEDQA wtf WT|plain|zed|open_r7|react=107|frames=6|settle=107|idle=16.7|avg=16.8|worst=24|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r7|react=102|frames=5|settle=114|idle=16.6|avg=17.5|worst=39|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r7|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=16/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=1/1 b_menu_prerender1=1/1 b_menu_render1=0/1 c_list_prerender1=2/1 c_list_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r7|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=21|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 2357,1453, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|zed|walk_pick_r7|react=290|frames=16|settle=3138|idle=16.7|avg=17.2|worst=38|slow=1|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.8 s = 1.7 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 566 ms, empty again at 3749 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|zed|walk_pick_r7|d_worldPress=0/1
ZEDQA wtf WT|plain|zed|unpin_r8|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=32|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtf WT|plain|zed|pin_r8|react=0|frames=0|settle=0|idle=16.6|avg=16.9|worst=21|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtf WT|plain|zed|close_r8|react=0|frames=0|settle=0|idle=16.7|avg=16.4|worst=24|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtf PROF|zed|close_r8|
ZEDQA wtf WT|plain|zed|open_r8|react=105|frames=6|settle=105|idle=16.7|avg=16.9|worst=22|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|zed|walk_menu_r8|react=105|frames=5|settle=126|idle=16.7|avg=17.4|worst=37|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtf PROF|zed|walk_menu_r8|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=21/1 b_addDefault=0/1 b_build=0/1 b_pins=0/1 b_list_new=0/1 b_list_init=0/1 b_list_open=2/1 b_menu_prerender1=2/1 b_menu_render1=0/1 c_list_prerender1=0/1 c_list_render1=0/1
ZEDQA wtf WT|plain|zed|walk_go_r8|react=0|frames=0|settle=0|idle=16.3|avg=16.8|worst=27|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 2357,1453, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|zed|walk_pick_r8|react=282|frames=17|settle=2749|idle=16.5|avg=16.8|worst=29|slow=0|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.5 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 589 ms, empty again at 3371 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|zed|walk_pick_r8|d_worldPress=0/1
ZEDQA wtf part game: 56 steps
ZEDQA wtf WT|plain|game|unpin_r1|react=0|frames=0|settle=0|idle=16.8|avg=16.5|worst=24|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r1|react=0|frames=0|settle=0|idle=16.7|avg=16.4|worst=20|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r1|react=0|frames=0|settle=0|idle=16.7|avg=16.4|worst=19|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r1|
ZEDQA wtf WT|plain|game|open_r1|react=102|frames=6|settle=102|idle=16.6|avg=16.7|worst=19|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r1|react=101|frames=5|settle=109|idle=16.7|avg=16.7|worst=32|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r1|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=16/1 b_addDefault=0/77 b_menu_prerender1=0/2 b_menu_render1=0/2
ZEDQA wtf WT|plain|game|walk_go_r1|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2319,1408, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|game|walk_pick_r1|react=286|frames=17|settle=2682|idle=16.6|avg=16.7|worst=25|slow=0|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.4 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 550 ms, empty again at 3333 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|game|walk_pick_r1|d_worldPress=0/1
ZEDQA wtf WT|plain|game|unpin_r2|react=0|frames=0|settle=0|idle=16.7|avg=16.8|worst=22|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r2|react=0|frames=0|settle=0|idle=16.5|avg=16.7|worst=21|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r2|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r2|
ZEDQA wtf WT|plain|game|open_r2|react=101|frames=6|settle=101|idle=16.5|avg=16.8|worst=22|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r2|react=97|frames=5|settle=97|idle=16.6|avg=17.6|worst=30|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r2|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=19/1 b_addDefault=0/37 b_menu_prerender1=0/1 b_menu_render1=0/1
ZEDQA wtf WT|plain|game|walk_go_r2|react=0|frames=0|settle=0|idle=16.7|avg=16.5|worst=19|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2319,1363, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|game|walk_pick_r2|react=268|frames=16|settle=3755|idle=16.6|avg=16.8|worst=50|slow=2|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 3.5 s = 1.4 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 549 ms, empty again at 4368 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|game|walk_pick_r2|d_worldPress=0/1
ZEDQA wtf WT|plain|game|unpin_r3|react=0|frames=0|settle=0|idle=16.9|avg=16.4|worst=20|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r3|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=21|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r3|react=0|frames=0|settle=0|idle=16.8|avg=16.2|worst=19|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r3|
ZEDQA wtf WT|plain|game|open_r3|react=122|frames=7|settle=122|idle=16.7|avg=16.7|worst=22|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r3|react=101|frames=5|settle=101|idle=16.3|avg=17.3|worst=33|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r3|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=0/1 a_createMenu=18/1 b_addDefault=0/38 b_menu_prerender1=0/1 b_menu_render1=0/1
ZEDQA wtf WT|plain|game|walk_go_r3|react=0|frames=0|settle=0|idle=16.7|avg=16.7|worst=22|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2319,1363, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|game|walk_pick_r3|react=284|frames=17|settle=2749|idle=16.7|avg=17.1|worst=59|slow=2|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.5 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 568 ms, empty again at 3333 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|game|walk_pick_r3|d_worldPress=0/1
ZEDQA wtf WT|plain|game|unpin_r4|react=0|frames=0|settle=0|idle=16.6|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r4|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r4|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r4|
ZEDQA wtf WT|plain|game|open_r4|react=101|frames=6|settle=101|idle=16.7|avg=16.7|worst=23|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r4|react=101|frames=5|settle=101|idle=16.7|avg=16.7|worst=35|slow=1|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtf PROF|game|walk_menu_r4|d_worldPress=0/1 a_fill_appliances=0/1 a_fill_furniture=0/1 a_fill_all=1/1 a_createMenu=20/1 b_addDefault=0/39 b_menu_prerender1=2/1 b_menu_render1=0/1
ZEDQA wtf WT|plain|game|walk_go_r4|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=22|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2319,1363, menus open now 0, walk-to pointer up true
ZEDQA wtf WT|plain|game|walk_pick_r4|react=300|frames=18|settle=2734|idle=16.7|avg=17.0|worst=42|slow=3|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.4 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 502 ms, empty again at 3354 ms, the walk-to pointer was still up (cleared)
ZEDQA wtf PROF|game|walk_pick_r4|d_worldPress=0/1
ZEDQA wtf WT|plain|game|unpin_r5|react=0|frames=0|settle=0|idle=16.8|avg=16.4|worst=27|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r5|react=0|frames=0|settle=0|idle=16.6|avg=17.1|worst=22|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r5|react=0|frames=0|settle=0|idle=16.7|avg=16.5|worst=20|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r5|
ZEDQA wtf WT|plain|game|open_r5|react=100|frames=6|settle=100|idle=16.5|avg=16.9|worst=20|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r5|react=-|frames=-|settle=-|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press) (no change seen)
ZEDQA wtf PROF|game|walk_menu_r5|d_worldPress=1/1
ZEDQA wtf WT|plain|game|walk_go_r5|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP no Walk to row in the open menu (Walk to); rows:
ZEDQA wtf WT|plain|game|walk_pick_r5|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|game|walk_pick_r5|
ZEDQA wtf WT|plain|game|unpin_r6|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=20|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r6|react=0|frames=0|settle=0|idle=16.6|avg=16.8|worst=20|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r6|react=0|frames=0|settle=0|idle=16.6|avg=16.6|worst=21|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r6|
ZEDQA wtf WT|plain|game|open_r6|react=103|frames=6|settle=103|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r6|react=-|frames=-|settle=-|idle=16.6|avg=16.7|worst=19|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press) (no change seen)
ZEDQA wtf PROF|game|walk_menu_r6|d_worldPress=1/1
ZEDQA wtf WT|plain|game|walk_go_r6|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP no Walk to row in the open menu (Walk to); rows:
ZEDQA wtf WT|plain|game|walk_pick_r6|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|game|walk_pick_r6|
ZEDQA wtf WT|plain|game|unpin_r7|react=0|frames=0|settle=0|idle=16.7|avg=16.7|worst=23|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r7|react=0|frames=0|settle=0|idle=16.7|avg=16.7|worst=20|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r7|react=0|frames=0|settle=0|idle=16.7|avg=16.5|worst=20|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r7|
ZEDQA wtf WT|plain|game|open_r7|react=101|frames=6|settle=101|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r7|react=-|frames=-|settle=-|idle=16.7|avg=16.7|worst=20|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press) (no change seen)
ZEDQA wtf PROF|game|walk_menu_r7|d_worldPress=0/1
ZEDQA wtf WT|plain|game|walk_go_r7|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP no Walk to row in the open menu (Walk to); rows:
ZEDQA wtf WT|plain|game|walk_pick_r7|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|game|walk_pick_r7|
ZEDQA wtf WT|plain|game|unpin_r8|react=0|frames=0|settle=0|idle=16.7|avg=16.5|worst=22|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtf WT|plain|game|pin_r8|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtf WT|plain|game|close_r8|react=0|frames=0|settle=0|idle=16.7|avg=16.4|worst=19|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtf PROF|game|close_r8|
ZEDQA wtf WT|plain|game|open_r8|react=119|frames=7|settle=119|idle=16.7|avg=16.7|worst=27|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtf WT|plain|game|walk_menu_r8|react=-|frames=-|settle=-|idle=16.7|avg=16.7|worst=20|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press) (no change seen)
ZEDQA wtf PROF|game|walk_menu_r8|d_worldPress=0/1
ZEDQA wtf WT|plain|game|walk_go_r8|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP no Walk to row in the open menu (Walk to); rows:
ZEDQA wtf WT|plain|game|walk_pick_r8|react=-|frames=-|settle=-|idle=-|avg=-|worst=-|slow=-|lag=-|behind=-|SKIP the walk-to pointer is not up
ZEDQA wtf PROF|game|walk_pick_r8|
ZEDQA wtf 112 lines, 1 inputs the game never saw, 0 the driver could not do, 0 new Lua errors
ZEDQA wtf VERDICT PASS 1
ZEDQA wtf DONE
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
