# ZeD-UI regression - 2026-12-07 13:09 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 13:09:27 |
| Finished | 2026-12-07 13:20:59 (11 min 32 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\win_timing.txt (8 scripts) |
| Result | **8/8 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42465 to 42474 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42473, 42474)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | wt_kit.lua | wtk | PASS | 1 |  |  |
| 3 | wt_plain.lua | wtp | PASS | 126 |  |  |
| 4 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 5 | hell_s1.lua | hs1 | PASS | 69 |  |  |
| 6 | hell_s2.lua | hs2 | PASS | 86 |  |  |
| 7 | hell_s3.lua | hs3 | PASS | 119 |  |  |
| 8 | wt_worst.lua | wtw | PASS | 166 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 42465 at 13:10:41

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

- go 42466 at 13:10:47

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtk ready: WT.run(world, tag, last); the driver's files zedqa_wt_req.txt and zedqa_wt_ack.txt
[ZeD.QA] run #2 ok=true
ZEDQA wtk VERDICT PASS 1
ZEDQA wtk DONE
```

### 3. wt_plain.lua (`ZEDQA wtp`) - PASS, 126 s

- go 42467 at 13:10:51

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtp window timings in the plain world, 3840x2160; asking the driver
[ZeD.QA] run #3 ok=true
ZEDQA wtp PASS the driver answers: ok driver pid 26500
ZEDQA wtp part zed: 29 steps
ZEDQA wtp WT|plain|zed|unpin|react=0|frames=0|settle=0|idle=16.6|avg=16.8|worst=22|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtp WT|plain|zed|pin|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=21|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtp WT|plain|zed|roll_up_hand|react=0|frames=0|settle=0|idle=16.8|avg=16.3|worst=20|slow=0|lag=-|behind=-|a double-click on the title bar rolls the window up
ZEDQA wtp WT|plain|zed|roll_down_hand|react=0|frames=0|settle=0|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|a double-click on the bar rolls it down
ZEDQA wtp WT|plain|zed|auto_roll_up|react=1961|frames=118|settle=1961|idle=16.5|avg=16.7|worst=25|slow=0|lag=-|behind=-|the pointer leaves the unpinned window and rests on the world (ZeD's set time: 2 s)
ZEDQA wtp WT|plain|zed|auto_roll_down|react=134|frames=8|settle=134|idle=16.5|avg=17.0|worst=21|slow=0|lag=-|behind=-|the pointer rests on the rolled window's bar (ZeD's set time: 0.12 s since 06b1fbbe6, 0.3 s before) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar|react=86|frames=5|settle=86|idle=16.6|avg=16.9|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_2|react=85|frames=5|settle=85|idle=16.7|avg=16.8|worst=20|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_3|react=84|frames=5|settle=84|idle=16.6|avg=17.0|worst=22|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_4|react=84|frames=5|settle=84|idle=16.6|avg=16.9|worst=28|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_5|react=88|frames=5|settle=88|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtp WT|plain|zed|sweep_rolled_bar|react=-|frames=-|settle=-|idle=16.6|avg=16.7|worst=21|slow=0|lag=-|behind=-|the pointer sweeps across the rolled bar on its way to the world (no change seen) | PASS still rolled after the pointer crossed its bar in 0.2 s
ZEDQA wtp WT|plain|zed|drag_rolled_bar|react=0|frames=0|settle=754|idle=16.6|avg=16.7|worst=26|slow=0|lag=-|behind=-|the rolled window dragged by its bar | PASS moved 634 px, rolled until the release, back 121 ms after it (the pointer resting on the bar)
ZEDQA wtp WT|plain|zed|pin_rolled_bar|react=0|frames=0|settle=0|idle=16.7|avg=16.9|worst=23|slow=0|lag=-|behind=-|a click on the pin of a rolled bar (pinning a half brings it back, as it always has) | PASS the pin changed (0 to 1), rolled false
ZEDQA wtp WT|plain|zed|close|react=47|frames=3|settle=47|idle=16.7|avg=16.5|worst=20|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtp WT|plain|zed|open|react=111|frames=6|settle=111|idle=16.7|avg=17.0|worst=27|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtp WT|plain|zed|drag|react=0|frames=0|settle=877|idle=16.6|avg=16.6|worst=26|slow=0|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtp WT|plain|zed|grow|react=0|frames=0|settle=881|idle=16.6|avg=16.7|worst=24|slow=0|lag=3.5/4|behind=10.58/11|the grow box dragged (the window wider and taller)
ZEDQA wtp WT|plain|zed|height_tab_shut|react=0|frames=0|settle=882|idle=16.5|avg=16.7|worst=25|slow=0|lag=3.0/3|behind=11.00/11|the bottom edge dragged, no tab open
ZEDQA wtp WT|plain|zed|height_tab_open|react=0|frames=0|settle=876|idle=17.9|avg=17.9|worst=23|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged with a tab open
ZEDQA wtp WT|plain|zed|tab_open|react=0|frames=0|settle=228|idle=16.8|avg=17.4|worst=24|slow=0|lag=-|behind=-|a click on a tab opens its drawer (settle = the drawer's slide)
ZEDQA wtp WT|plain|zed|tab_switch|react=0|frames=0|settle=0|idle=18.4|avg=16.8|worst=23|slow=0|lag=-|behind=-|a click on another tab switches the drawer
ZEDQA wtp WT|plain|zed|tab_close|react=0|frames=0|settle=230|idle=16.8|avg=16.3|worst=21|slow=0|lag=-|behind=-|a click on the open tab closes the drawer
ZEDQA wtp WT|plain|zed|tab_key_open|react=127|frames=7|settle=339|idle=16.8|avg=16.8|worst=31|slow=0|lag=-|behind=-|the skills key opens the Skills tab
ZEDQA wtp WT|plain|zed|tab_key_close|react=82|frames=5|settle=298|idle=16.7|avg=16.5|worst=27|slow=0|lag=-|behind=-|the skills key again closes it
ZEDQA wtp WT|plain|zed|walk_menu|react=146|frames=5|settle=162|idle=16.6|avg=19.0|worst=75|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtp WT|plain|zed|walk_go|react=0|frames=0|settle=0|idle=17.0|avg=16.2|worst=22|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 2357,1453, menus open now 0, walk-to pointer up true
ZEDQA wtp WT|plain|zed|walk_pick|react=302|frames=17|settle=2766|idle=16.8|avg=17.5|worst=60|slow=3|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.5 s = 2.0 tiles a second) | note: clicked 2240,1296, actions queued now 0, most queued 1 at 535 ms, empty again at 3347 ms, the walk-to pointer was still up (cleared)
ZEDQA wtp WT|plain|zed|run|react=0|frames=0|settle=3094|idle=16.6|avg=17.3|worst=34|slow=1|lag=-|behind=-|the run key and forward held 2.5 s (10.6 tiles in 3.1 s = 3.4 tiles a second)
ZEDQA wtp part game: 16 steps
ZEDQA wtp WT|plain|game|unpin|react=0|frames=0|settle=0|idle=17.0|avg=16.1|worst=18|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtp WT|plain|game|pin|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=19|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtp WT|plain|game|auto_roll_up|react=10779|frames=647|settle=10779|idle=16.6|avg=16.7|worst=23|slow=0|lag=-|behind=-|the pointer leaves the unpinned page and moves about the world (the game: a count of 120, about 1.6 s) | note: the page's count 218.9132428355515, pin false, rolled true, shown true
ZEDQA wtp WT|plain|game|auto_roll_down|react=0|frames=0|settle=0|idle=16.6|avg=16.9|worst=20|slow=0|lag=-|behind=-|the pointer on the rolled page's bar (the game: at once)
ZEDQA wtp WT|plain|game|close|react=0|frames=0|settle=0|idle=16.8|avg=16.3|worst=20|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtp WT|plain|game|open|react=105|frames=6|settle=105|idle=16.7|avg=17.0|worst=24|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtp WT|plain|game|drag|react=0|frames=0|settle=847|idle=16.6|avg=16.7|worst=21|slow=0|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtp WT|plain|game|grow|react=0|frames=0|settle=850|idle=16.7|avg=16.7|worst=20|slow=0|lag=0.0/0|behind=0.00/0|the grow box dragged out
ZEDQA wtp WT|plain|game|height|react=0|frames=0|settle=896|idle=16.7|avg=16.7|worst=23|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged
ZEDQA wtp WT|plain|game|info_key_open|react=119|frames=7|settle=119|idle=16.7|avg=16.7|worst=20|slow=0|lag=-|behind=-|the skills key opens the character info window on Skills
ZEDQA wtp WT|plain|game|info_tab|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=21|slow=0|lag=-|behind=-|a click on its first tab switches to it
ZEDQA wtp WT|plain|game|info_close|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=20|slow=0|lag=-|behind=-|a click on its close box closes it
ZEDQA wtp WT|plain|game|walk_menu|react=96|frames=5|settle=96|idle=16.7|avg=16.7|worst=29|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtp WT|plain|game|walk_go|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=23|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2275,1410, menus open now 0, walk-to pointer up true
ZEDQA wtp WT|plain|game|walk_pick|react=193|frames=12|settle=2620|idle=16.6|avg=16.7|worst=30|slow=0|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.6 tiles in 2.4 s = 1.9 tiles a second) | note: clicked 2196,1298, actions queued now 0, most queued 1 at 550 ms, empty again at 3211 ms, the walk-to pointer was still up (cleared)
ZEDQA wtp WT|plain|game|run|react=17|frames=1|settle=3170|idle=16.8|avg=16.8|worst=44|slow=2|lag=-|behind=-|the run key and forward held 2.5 s (10.2 tiles in 3.2 s = 3.2 tiles a second)
ZEDQA wtp 45 lines, 0 inputs the game never saw, 0 the driver could not do, 0 new Lua errors
ZEDQA wtp VERDICT PASS 1
ZEDQA wtp DONE
```

### 4. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 42468 at 13:13:01

```text
[ZeD.QA] state #4 speed=1 paused=false player=920,13026 grid=19 inCar=false vehicles=31 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #4 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 5. hell_s1.lua (`ZEDQA hs1`) - PASS, 69 s

- go 42469 at 13:13:05

```text
[ZeD.QA] state #5 speed=1 paused=false player=920,13026 grid=19 inCar=false vehicles=31 missing=get
[ZeD.QA] windows reset (R)
ZEDQA home hs1 moved from 920,13026,0 to the drag strip
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 3840x2160
[ZeD.QA] run #5 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 3.1 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=11.1|p95=15|worst=22|errs=0
ZEDQA hs1 shot hell_4k_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=19.4|p95=24|worst=35|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_4k_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=24.1|p95=28|worst=36|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=1607|avgMs=19.7|p95=28|worst=59|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=11.8|p95=16|worst=20|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_4k_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=11.1|loot=19.4|equip=24.1|walk=19.7|game=11.8|windows=8.3|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 6. hell_s2.lua (`ZEDQA hs2`) - PASS, 86 s

- go 42470 at 13:14:17

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=62 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 3840x2160
[ZeD.QA] run #6 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 3.2 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=19.3|p95=26|worst=31|errs=0
ZEDQA hs2 shot hell_4k_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=28.0|p95=36|worst=52|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_4k_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=33.0|p95=42|worst=59|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1200|avgMs=26.5|p95=37|worst=57|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=23.1|p95=27|worst=42|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_4k_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=19.3|loot=28.0|equip=33.0|walk=26.5|game=23.1|windows=8.7|live=246
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 7. hell_s3.lua (`ZEDQA hs3`) - PASS, 119 s

- go 42471 at 13:15:47

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=92 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 3840x2160
[ZeD.QA] run #7 ok=true
ZEDQA hs3 live zombies in the loaded cells: 495
ZEDQA hs3 staged step 3 (worst) in 6.8 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=33.8|p95=40|worst=50|errs=0
ZEDQA hs3 shot hell_4k_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=41.3|p95=57|worst=77|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_4k_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=47.9|p95=67|worst=77|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=760|avgMs=41.9|p95=61|worst=158|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=40.7|p95=45|worst=58|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_4k_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=33.8|loot=41.3|equip=47.9|walk=41.9|game=40.7|windows=7.5|live=490
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 8. wt_worst.lua (`ZEDQA wtw`) - PASS, 166 s

- go 42472 at 13:17:49

```text
[ZeD.QA] state #8 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=132 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtw window timings in the worst world, 3840x2160; asking the driver
[ZeD.QA] run #8 ok=true
ZEDQA wtw PASS the driver answers: ok driver pid 26500
ZEDQA wtw part zed: 29 steps
ZEDQA wtw WT|worst|zed|unpin|react=0|frames=0|settle=0|idle=41.8|avg=38.3|worst=44|slow=7|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtw WT|worst|zed|pin|react=0|frames=0|settle=0|idle=41.7|avg=37.3|worst=51|slow=5|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtw WT|worst|zed|roll_up_hand|react=0|frames=0|settle=0|idle=42.4|avg=32.4|worst=38|slow=3|lag=-|behind=-|a double-click on the title bar rolls the window up
ZEDQA wtw WT|worst|zed|roll_down_hand|react=0|frames=0|settle=0|idle=40.5|avg=45.0|worst=66|slow=6|lag=-|behind=-|a double-click on the bar rolls it down
ZEDQA wtw WT|worst|zed|auto_roll_up|react=1927|frames=49|settle=1927|idle=40.8|avg=39.3|worst=69|slow=38|lag=-|behind=-|the pointer leaves the unpinned window and rests on the world (ZeD's set time: 2 s)
ZEDQA wtw WT|worst|zed|auto_roll_down|react=134|frames=4|settle=134|idle=39.9|avg=40.1|worst=70|slow=5|lag=-|behind=-|the pointer rests on the rolled window's bar (ZeD's set time: 0.12 s since 06b1fbbe6, 0.3 s before) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar|react=82|frames=2|settle=82|idle=39.2|avg=44.2|worst=63|slow=6|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_2|react=78|frames=2|settle=78|idle=40.1|avg=39.7|worst=74|slow=4|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_3|react=82|frames=2|settle=82|idle=39.5|avg=45.2|worst=61|slow=8|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_4|react=111|frames=2|settle=111|idle=38.8|avg=40.6|worst=65|slow=6|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_5|react=70|frames=2|settle=70|idle=39.1|avg=51.0|worst=77|slow=7|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 777 before the roll-up, 777 now (list)
ZEDQA wtw WT|worst|zed|sweep_rolled_bar|react=-|frames=-|settle=-|idle=39.6|avg=42.5|worst=68|slow=4|lag=-|behind=-|the pointer sweeps across the rolled bar on its way to the world (no change seen) | PASS still rolled after the pointer crossed its bar in 0.2 s
ZEDQA wtw WT|worst|zed|drag_rolled_bar|react=0|frames=0|settle=709|idle=39.3|avg=39.0|worst=73|slow=14|lag=-|behind=-|the rolled window dragged by its bar | PASS moved 634 px, rolled until the release, back 110 ms after it (the pointer resting on the bar)
ZEDQA wtw WT|worst|zed|pin_rolled_bar|react=0|frames=0|settle=0|idle=39.9|avg=53.4|worst=74|slow=4|lag=-|behind=-|a click on the pin of a rolled bar (pinning a half brings it back, as it always has) | PASS the pin changed (0 to 1), rolled false
ZEDQA wtw WT|worst|zed|close|react=0|frames=0|settle=0|idle=38.3|avg=44.2|worst=61|slow=6|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtw WT|worst|zed|open|react=134|frames=3|settle=134|idle=38.9|avg=43.2|worst=74|slow=7|lag=-|behind=-|the inventory key opens it
ZEDQA wtw WT|worst|zed|drag|react=0|frames=0|settle=857|idle=38.8|avg=39.6|worst=62|slow=21|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtw WT|worst|zed|grow|react=0|frames=0|settle=779|idle=39.8|avg=40.8|worst=64|slow=23|lag=3.5/4|behind=11.00/11|the grow box dragged (the window wider and taller)
ZEDQA wtw WT|worst|zed|height_tab_shut|react=0|frames=0|settle=848|idle=38.0|avg=39.8|worst=68|slow=19|lag=0.0/0|behind=0.00/0|the bottom edge dragged, no tab open
ZEDQA wtw WT|worst|zed|height_tab_open|react=0|frames=0|settle=972|idle=46.8|avg=45.5|worst=72|slow=28|lag=3.0/3|behind=11.00/11|the bottom edge dragged with a tab open
ZEDQA wtw WT|worst|zed|tab_open|react=0|frames=0|settle=160|idle=40.6|avg=43.6|worst=59|slow=10|lag=-|behind=-|a click on a tab opens its drawer (settle = the drawer's slide)
ZEDQA wtw WT|worst|zed|tab_switch|react=0|frames=0|settle=0|idle=47.9|avg=47.0|worst=62|slow=6|lag=-|behind=-|a click on another tab switches the drawer
ZEDQA wtw WT|worst|zed|tab_close|react=0|frames=0|settle=197|idle=42.4|avg=41.6|worst=65|slow=10|lag=-|behind=-|a click on the open tab closes the drawer
ZEDQA wtw WT|worst|zed|tab_key_open|react=110|frames=3|settle=309|idle=41.4|avg=41.2|worst=64|slow=13|lag=-|behind=-|the skills key opens the Skills tab
ZEDQA wtw WT|worst|zed|tab_key_close|react=136|frames=3|settle=341|idle=44.2|avg=43.0|worst=61|slow=13|lag=-|behind=-|the skills key again closes it
ZEDQA wtw WT|worst|zed|walk_menu|react=134|frames=2|settle=178|idle=39.5|avg=48.8|worst=92|slow=9|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtw WT|worst|zed|walk_go|react=0|frames=0|settle=0|idle=41.6|avg=44.8|worst=97|slow=5|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 2037,1613, menus open now 0, walk-to pointer up true
ZEDQA wtw WT|worst|zed|walk_pick|react=554|frames=11|settle=4119|idle=40.6|avg=40.7|worst=106|slow=94|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (6.9 tiles in 3.6 s = 1.9 tiles a second) | note: clicked 1920,1456, actions queued now 0, most queued 1 at 710 ms, empty again at 5055 ms, the walk-to pointer was still up (cleared)
ZEDQA wtw WT|worst|zed|run|react=38|frames=1|settle=3194|idle=35.8|avg=43.0|worst=89|slow=77|lag=-|behind=-|the run key and forward held 2.5 s (8.6 tiles in 3.2 s = 2.7 tiles a second)
ZEDQA wtw part game: 16 steps
ZEDQA wtw WT|worst|game|unpin|react=0|frames=0|settle=0|idle=39.4|avg=38.1|worst=42|slow=7|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtw WT|worst|game|pin|react=0|frames=0|settle=0|idle=38.7|avg=39.7|worst=43|slow=7|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtw WT|worst|game|auto_roll_up|react=2375|frames=60|settle=2375|idle=39.9|avg=39.5|worst=52|slow=64|lag=-|behind=-|the pointer leaves the unpinned page and moves about the world (the game: a count of 120, about 1.6 s) | note: the page's count 1001.1266028881073, pin false, rolled true, shown true
ZEDQA wtw WT|worst|game|auto_roll_down|react=0|frames=0|settle=0|idle=38.7|avg=37.4|worst=40|slow=7|lag=-|behind=-|the pointer on the rolled page's bar (the game: at once)
ZEDQA wtw WT|worst|game|close|react=0|frames=0|settle=0|idle=38.4|avg=38.6|worst=48|slow=5|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtw WT|worst|game|open|react=123|frames=3|settle=123|idle=38.8|avg=41.2|worst=51|slow=8|lag=-|behind=-|the inventory key opens it
ZEDQA wtw WT|worst|game|drag|react=0|frames=0|settle=876|idle=38.7|avg=38.3|worst=50|slow=29|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtw WT|worst|game|grow|react=0|frames=0|settle=882|idle=38.6|avg=38.1|worst=52|slow=29|lag=0.0/0|behind=0.00/0|the grow box dragged out
ZEDQA wtw WT|worst|game|height|react=0|frames=0|settle=849|idle=39.0|avg=38.6|worst=49|slow=26|lag=0.0/0|behind=0.00/0|the bottom edge dragged
ZEDQA wtw WT|worst|game|info_key_open|react=98|frames=2|settle=98|idle=40.5|avg=38.7|worst=54|slow=6|lag=-|behind=-|the skills key opens the character info window on Skills
ZEDQA wtw WT|worst|game|info_tab|react=0|frames=0|settle=0|idle=39.1|avg=37.4|worst=50|slow=5|lag=-|behind=-|a click on its first tab switches to it
ZEDQA wtw WT|worst|game|info_close|react=0|frames=0|settle=0|idle=39.3|avg=37.1|worst=41|slow=6|lag=-|behind=-|a click on its close box closes it
ZEDQA wtw WT|worst|game|walk_menu|react=58|frames=1|settle=89|idle=39.4|avg=37.6|worst=58|slow=7|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtw WT|worst|game|walk_go|react=0|frames=0|settle=0|idle=39.7|avg=36.9|worst=43|slow=5|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 2307,1419, menus open now 0, walk-to pointer up true
ZEDQA wtw WT|worst|game|walk_pick|react=360|frames=9|settle=3016|idle=38.7|avg=42.7|worst=134|slow=71|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (5.0 tiles in 2.7 s = 1.9 tiles a second) | note: clicked 2228,1307, actions queued now 0, most queued 1 at 625 ms, empty again at 3823 ms, the walk-to pointer was still up (cleared)
ZEDQA wtw WT|worst|game|run|react=34|frames=1|settle=3157|idle=38.6|avg=37.9|worst=72|slow=68|lag=-|behind=-|the run key and forward held 2.5 s (8.6 tiles in 3.1 s = 2.7 tiles a second)
ZEDQA wtw 45 lines, 0 inputs the game never saw, 0 the driver could not do, 0 new Lua errors
ZEDQA wtw VERDICT PASS 1
ZEDQA wtw DONE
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
