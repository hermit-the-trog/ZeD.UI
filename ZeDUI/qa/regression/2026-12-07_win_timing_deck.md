# ZeD-UI regression - 2026-12-07 13:21 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-07 13:21:02 |
| Finished | 2026-12-07 13:31:31 (10 min 29 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\win_timing.txt (8 scripts) |
| Result | **8/8 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42475 to 42484 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42483, 42484)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | wt_kit.lua | wtk | PASS | 1 |  |  |
| 3 | wt_plain.lua | wtp | PASS | 123 |  |  |
| 4 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 5 | hell_s1.lua | hs1 | PASS | 64 |  |  |
| 6 | hell_s2.lua | hs2 | PASS | 71 |  |  |
| 7 | hell_s3.lua | hs3 | PASS | 94 |  |  |
| 8 | wt_worst.lua | wtw | PASS | 149 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 42475 at 13:22:17

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 1280x800
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. wt_kit.lua (`ZEDQA wtk`) - PASS, 1 s

- go 42476 at 13:22:22

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtk ready: WT.run(world, tag, last); the driver's files zedqa_wt_req.txt and zedqa_wt_ack.txt
[ZeD.QA] run #2 ok=true
ZEDQA wtk VERDICT PASS 1
ZEDQA wtk DONE
```

### 3. wt_plain.lua (`ZEDQA wtp`) - PASS, 123 s

- go 42477 at 13:22:27

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtp window timings in the plain world, 1280x800; asking the driver
[ZeD.QA] run #3 ok=true
ZEDQA wtp PASS the driver answers: ok driver pid 27880
ZEDQA wtp part zed: 29 steps
ZEDQA wtp WT|plain|zed|unpin|react=0|frames=0|settle=0|idle=16.5|avg=16.6|worst=20|slow=0|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtp WT|plain|zed|pin|react=0|frames=0|settle=0|idle=16.9|avg=16.2|worst=21|slow=0|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtp WT|plain|zed|roll_up_hand|react=0|frames=0|settle=0|idle=16.7|avg=16.3|worst=22|slow=0|lag=-|behind=-|a double-click on the title bar rolls the window up
ZEDQA wtp WT|plain|zed|roll_down_hand|react=0|frames=0|settle=0|idle=16.7|avg=16.9|worst=25|slow=0|lag=-|behind=-|a double-click on the bar rolls it down
ZEDQA wtp WT|plain|zed|auto_roll_up|react=1998|frames=120|settle=1998|idle=16.6|avg=16.7|worst=23|slow=0|lag=-|behind=-|the pointer leaves the unpinned window and rests on the world (ZeD's set time: 2 s)
ZEDQA wtp WT|plain|zed|auto_roll_down|react=119|frames=7|settle=119|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|the pointer rests on the rolled window's bar (ZeD's set time: 0.12 s since 06b1fbbe6, 0.3 s before) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar|react=64|frames=4|settle=64|idle=16.7|avg=16.7|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_2|react=83|frames=5|settle=83|idle=16.7|avg=17.0|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_3|react=82|frames=5|settle=82|idle=16.7|avg=16.7|worst=23|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_4|react=66|frames=4|settle=66|idle=16.7|avg=16.9|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|click_rolled_bar_5|react=65|frames=4|settle=65|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtp WT|plain|zed|sweep_rolled_bar|react=-|frames=-|settle=-|idle=16.6|avg=16.6|worst=19|slow=0|lag=-|behind=-|the pointer sweeps across the rolled bar on its way to the world (no change seen) | PASS still rolled after the pointer crossed its bar in 0.2 s
ZEDQA wtp WT|plain|zed|drag_rolled_bar|react=0|frames=0|settle=800|idle=16.6|avg=16.7|worst=23|slow=0|lag=-|behind=-|the rolled window dragged by its bar | PASS moved 218 px, rolled until the release, back 127 ms after it (the pointer resting on the bar)
ZEDQA wtp WT|plain|zed|pin_rolled_bar|react=0|frames=0|settle=0|idle=16.6|avg=16.4|worst=23|slow=0|lag=-|behind=-|a click on the pin of a rolled bar (pinning a half brings it back, as it always has) | PASS the pin changed (0 to 1), rolled false
ZEDQA wtp WT|plain|zed|close|react=99|frames=6|settle=99|idle=16.6|avg=16.3|worst=23|slow=0|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtp WT|plain|zed|open|react=114|frames=6|settle=114|idle=16.7|avg=17.1|worst=31|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtp WT|plain|zed|drag|react=0|frames=0|settle=878|idle=16.8|avg=16.6|worst=23|slow=0|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtp WT|plain|zed|grow|react=0|frames=0|settle=907|idle=16.7|avg=16.7|worst=24|slow=0|lag=0.0/0|behind=0.00/0|the grow box dragged (the window wider and taller)
ZEDQA wtp WT|plain|zed|height_tab_shut|react=0|frames=0|settle=901|idle=16.7|avg=16.6|worst=21|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged, no tab open
ZEDQA wtp WT|plain|zed|height_tab_open|react=0|frames=0|settle=900|idle=16.8|avg=19.0|worst=26|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged with a tab open
ZEDQA wtp WT|plain|zed|tab_open|react=0|frames=0|settle=214|idle=16.6|avg=17.4|worst=24|slow=0|lag=-|behind=-|a click on a tab opens its drawer (settle = the drawer's slide)
ZEDQA wtp WT|plain|zed|tab_switch|react=0|frames=0|settle=0|idle=16.8|avg=16.2|worst=21|slow=0|lag=-|behind=-|a click on another tab switches the drawer
ZEDQA wtp WT|plain|zed|tab_close|react=0|frames=0|settle=217|idle=16.6|avg=16.6|worst=21|slow=0|lag=-|behind=-|a click on the open tab closes the drawer
ZEDQA wtp WT|plain|zed|tab_key_open|react=113|frames=6|settle=317|idle=16.8|avg=16.7|worst=30|slow=0|lag=-|behind=-|the skills key opens the Skills tab
ZEDQA wtp WT|plain|zed|tab_key_close|react=129|frames=8|settle=346|idle=16.7|avg=16.5|worst=22|slow=0|lag=-|behind=-|the skills key again closes it
ZEDQA wtp WT|plain|zed|walk_menu|react=164|frames=5|settle=175|idle=16.7|avg=19.7|worst=97|slow=1|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtp WT|plain|zed|walk_go|react=0|frames=0|settle=0|idle=16.7|avg=16.7|worst=20|slow=0|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 1010,683, menus open now 0, walk-to pointer up true
ZEDQA wtp WT|plain|zed|walk_pick|react=319|frames=18|settle=2768|idle=16.6|avg=17.3|worst=58|slow=2|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.9 tiles in 2.4 s = 2.0 tiles a second) | note: clicked 960,616, actions queued now 0, most queued 1 at 557 ms, empty again at 3352 ms, the walk-to pointer was still up (cleared)
ZEDQA wtp WT|plain|zed|run|react=15|frames=1|settle=3213|idle=16.6|avg=16.9|worst=30|slow=0|lag=-|behind=-|the run key and forward held 2.5 s (10.6 tiles in 3.2 s = 3.3 tiles a second)
ZEDQA wtp part game: 16 steps
ZEDQA wtp WT|plain|game|unpin|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=20|slow=0|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtp WT|plain|game|pin|react=0|frames=0|settle=0|idle=16.6|avg=16.7|worst=19|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtp WT|plain|game|auto_roll_up|react=4099|frames=246|settle=4099|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|the pointer leaves the unpinned page and moves about the world (the game: a count of 120, about 1.6 s) | note: the page's count 615.9500467590988, pin false, rolled true, shown true
ZEDQA wtp WT|plain|game|auto_roll_down|react=0|frames=0|settle=0|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|the pointer on the rolled page's bar (the game: at once)
ZEDQA wtp WT|plain|game|close|react=0|frames=0|settle=0|idle=16.6|avg=16.5|worst=22|slow=0|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtp WT|plain|game|open|react=102|frames=6|settle=102|idle=16.7|avg=16.8|worst=21|slow=0|lag=-|behind=-|the inventory key opens it
ZEDQA wtp WT|plain|game|drag|react=0|frames=0|settle=884|idle=16.7|avg=16.7|worst=21|slow=0|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtp WT|plain|game|grow|react=0|frames=0|settle=884|idle=16.7|avg=16.6|worst=21|slow=0|lag=0.0/0|behind=0.00/0|the grow box dragged out
ZEDQA wtp WT|plain|game|height|react=0|frames=0|settle=884|idle=16.6|avg=16.7|worst=21|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged
ZEDQA wtp WT|plain|game|info_key_open|react=102|frames=6|settle=102|idle=16.7|avg=16.8|worst=20|slow=0|lag=-|behind=-|the skills key opens the character info window on Skills
ZEDQA wtp WT|plain|game|info_tab|react=0|frames=0|settle=0|idle=16.8|avg=16.5|worst=21|slow=0|lag=-|behind=-|a click on its first tab switches to it
ZEDQA wtp WT|plain|game|info_close|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=20|slow=0|lag=-|behind=-|a click on its close box closes it
ZEDQA wtp WT|plain|game|walk_menu|react=96|frames=5|settle=96|idle=16.7|avg=16.6|worst=30|slow=0|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtp WT|plain|game|walk_go|react=0|frames=0|settle=0|idle=16.7|avg=16.6|worst=18|slow=0|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 963,686, menus open now 0, walk-to pointer up true
ZEDQA wtp WT|plain|game|walk_pick|react=184|frames=11|settle=2599|idle=16.6|avg=16.7|worst=22|slow=0|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.6 tiles in 2.4 s = 1.9 tiles a second) | note: clicked 917,614, actions queued now 0, most queued 1 at 535 ms, empty again at 3169 ms, the walk-to pointer was still up (cleared)
ZEDQA wtp WT|plain|game|run|react=0|frames=0|settle=3129|idle=16.6|avg=16.8|worst=31|slow=0|lag=-|behind=-|the run key and forward held 2.5 s (10.2 tiles in 3.1 s = 3.3 tiles a second)
ZEDQA wtp 45 lines, 0 inputs the game never saw, 0 the driver could not do, 0 new Lua errors
ZEDQA wtp VERDICT PASS 1
ZEDQA wtp DONE
```

### 4. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 42478 at 13:24:33

```text
[ZeD.QA] state #4 speed=1 paused=false player=920,13026 grid=15 inCar=false vehicles=10 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #4 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 5. hell_s1.lua (`ZEDQA hs1`) - PASS, 64 s

- go 42479 at 13:24:37

```text
[ZeD.QA] state #5 speed=1 paused=false player=920,13026 grid=15 inCar=false vehicles=10 missing=get
[ZeD.QA] windows reset (R)
ZEDQA home hs1 moved from 920,13026,0 to the drag strip
ZEDQA hs1 step 1 (heavy) at 925,13040, screen 1280x800
[ZeD.QA] run #5 ok=true
ZEDQA hs1 live zombies in the loaded cells: 100
ZEDQA hs1 staged step 1 (heavy) in 2.8 s: cars 30, zombies 100, dead 100, dead in reach 6, crates 6, piles 360, strewn 500, in the bags 60
ZEDQA hs1 FRAME|s1|shut|frames=301|avgMs=9.0|p95=14|worst=25|errs=0
ZEDQA hs1 shot hell_deck_s1_shut.png
ZEDQA hs1 FRAME|s1|loot|frames=301|avgMs=19.0|p95=24|worst=39|errs=0
ZEDQA hs1 PASS the World window is up on Loot in the heavy world
ZEDQA hs1 shot hell_deck_s1_loot.png
ZEDQA hs1 FRAME|s1|equip|frames=301|avgMs=24.3|p95=30|worst=39|errs=0
ZEDQA hs1 FRAME|s1|walk|frames=2077|avgMs=15.2|p95=24|worst=65|errs=0
ZEDQA hs1 FRAME|s1|game|frames=301|avgMs=8.6|p95=12|worst=19|errs=0
ZEDQA hs1 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs1 shot hell_deck_s1_game.png
ZEDQA hs1 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs1 PASS no Lua error while step 1 ran | 0 new
ZEDQA hs1 SHARE|s1|heavy|shut=9.0|loot=19.0|equip=24.3|walk=15.2|game=8.6|windows=10.0|live=100
ZEDQA hs1 end: 3 pass, 0 fail
ZEDQA hs1 VERDICT PASS 3
ZEDQA hs1 DONE
```

### 6. hell_s2.lua (`ZEDQA hs2`) - PASS, 71 s

- go 42480 at 13:25:45

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=39 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs2 step 2 (heavier) at 925,13040, screen 1280x800
[ZeD.QA] run #6 ok=true
ZEDQA hs2 live zombies in the loaded cells: 250
ZEDQA hs2 staged step 2 (heavier) in 2.8 s: cars 30, zombies 150, dead 150, dead in reach 6, crates 6, piles 360, strewn 1000, in the bags 60
ZEDQA hs2 FRAME|s2|shut|frames=301|avgMs=14.7|p95=21|worst=26|errs=0
ZEDQA hs2 shot hell_deck_s2_shut.png
ZEDQA hs2 FRAME|s2|loot|frames=301|avgMs=22.1|p95=29|worst=35|errs=0
ZEDQA hs2 PASS the World window is up on Loot in the heavier world
ZEDQA hs2 shot hell_deck_s2_loot.png
ZEDQA hs2 FRAME|s2|equip|frames=301|avgMs=27.7|p95=36|worst=47|errs=0
ZEDQA hs2 FRAME|s2|walk|frames=1366|avgMs=23.2|p95=34|worst=48|errs=0
ZEDQA hs2 FRAME|s2|game|frames=301|avgMs=13.1|p95=17|worst=22|errs=0
ZEDQA hs2 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs2 shot hell_deck_s2_game.png
ZEDQA hs2 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs2 PASS no Lua error while step 2 ran | 0 new
ZEDQA hs2 SHARE|s2|heavier|shut=14.7|loot=22.1|equip=27.7|walk=23.2|game=13.1|windows=7.3|live=250
ZEDQA hs2 end: 3 pass, 0 fail
ZEDQA hs2 VERDICT PASS 3
ZEDQA hs2 DONE
```

### 7. hell_s3.lua (`ZEDQA hs3`) - PASS, 94 s

- go 42481 at 13:26:59

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=69 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hs3 step 3 (worst) at 925,13040, screen 1280x800
[ZeD.QA] run #7 ok=true
ZEDQA hs3 live zombies in the loaded cells: 500
ZEDQA hs3 staged step 3 (worst) in 5.6 s: cars 40, zombies 250, dead 250, dead in reach 8, crates 6, piles 540, strewn 1500, in the bags 60
ZEDQA hs3 FRAME|s3|shut|frames=301|avgMs=23.7|p95=32|worst=40|errs=0
ZEDQA hs3 shot hell_deck_s3_shut.png
ZEDQA hs3 FRAME|s3|loot|frames=301|avgMs=34.9|p95=51|worst=62|errs=0
ZEDQA hs3 PASS the World window is up on Loot in the worst world
ZEDQA hs3 shot hell_deck_s3_loot.png
ZEDQA hs3 FRAME|s3|equip|frames=301|avgMs=39.7|p95=57|worst=86|errs=0
ZEDQA hs3 FRAME|s3|walk|frames=958|avgMs=33.2|p95=47|worst=89|errs=0
ZEDQA hs3 FRAME|s3|game|frames=301|avgMs=21.8|p95=28|worst=39|errs=0
ZEDQA hs3 safe mode on for the game scene: true, the game's inventory true, loot true
ZEDQA hs3 shot hell_deck_s3_game.png
ZEDQA hs3 PASS ZeD is back after safe mode, both windows on Loot | safe mode false
ZEDQA hs3 PASS no Lua error while step 3 ran | 0 new
ZEDQA hs3 SHARE|s3|worst|shut=23.7|loot=34.9|equip=39.7|walk=33.2|game=21.8|windows=11.2|live=499
ZEDQA hs3 end: 3 pass, 0 fail
ZEDQA hs3 VERDICT PASS 3
ZEDQA hs3 DONE
```

### 8. wt_worst.lua (`ZEDQA wtw`) - PASS, 149 s

- go 42482 at 13:28:37

```text
[ZeD.QA] state #8 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=109 missing=get
[ZeD.QA] windows reset (R)
ZEDQA wtw window timings in the worst world, 1280x800; asking the driver
[ZeD.QA] run #8 ok=true
ZEDQA wtw PASS the driver answers: ok driver pid 27880
ZEDQA wtw part zed: 29 steps
ZEDQA wtw WT|worst|zed|unpin|react=0|frames=0|settle=0|idle=33.9|avg=36.7|worst=49|slow=3|lag=-|behind=-|a click on the pin unpins the window (ZeD acts on the release in its update, 10 a second)
ZEDQA wtw WT|worst|zed|pin|react=0|frames=0|settle=0|idle=39.2|avg=34.8|worst=51|slow=4|lag=-|behind=-|a click on the pin pins the window again
ZEDQA wtw WT|worst|zed|roll_up_hand|react=0|frames=0|settle=0|idle=33.0|avg=28.5|worst=43|slow=2|lag=-|behind=-|a double-click on the title bar rolls the window up
ZEDQA wtw WT|worst|zed|roll_down_hand|react=0|frames=0|settle=0|idle=28.5|avg=33.6|worst=59|slow=3|lag=-|behind=-|a double-click on the bar rolls it down
ZEDQA wtw WT|worst|zed|auto_roll_up|react=1870|frames=50|settle=1870|idle=34.0|avg=36.6|worst=101|slow=32|lag=-|behind=-|the pointer leaves the unpinned window and rests on the world (ZeD's set time: 2 s)
ZEDQA wtw WT|worst|zed|auto_roll_down|react=127|frames=5|settle=127|idle=28.6|avg=37.2|worst=69|slow=5|lag=-|behind=-|the pointer rests on the rolled window's bar (ZeD's set time: 0.12 s since 06b1fbbe6, 0.3 s before) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar|react=73|frames=2|settle=73|idle=30.0|avg=38.2|worst=60|slow=4|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_2|react=76|frames=3|settle=76|idle=29.4|avg=32.1|worst=58|slow=2|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_3|react=56|frames=2|settle=56|idle=32.1|avg=36.2|worst=65|slow=4|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_4|react=48|frames=2|settle=48|idle=31.2|avg=33.9|worst=59|slow=2|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|click_rolled_bar_5|react=28|frames=1|settle=28|idle=29.9|avg=36.8|worst=59|slow=3|lag=-|behind=-|a click on the rolled window's bar, pressed as the pointer arrives (the game's own page: back at once) | note: width 276 before the roll-up, 276 now (list)
ZEDQA wtw WT|worst|zed|sweep_rolled_bar|react=-|frames=-|settle=-|idle=30.8|avg=35.1|worst=53|slow=4|lag=-|behind=-|the pointer sweeps across the rolled bar on its way to the world (no change seen) | PASS still rolled after the pointer crossed its bar in 0.2 s
ZEDQA wtw WT|worst|zed|drag_rolled_bar|react=0|frames=0|settle=889|idle=30.5|avg=38.2|worst=63|slow=22|lag=-|behind=-|the rolled window dragged by its bar | PASS moved 218 px, rolled until the release, back 128 ms after it (the pointer resting on the bar)
ZEDQA wtw WT|worst|zed|pin_rolled_bar|react=0|frames=0|settle=0|idle=31.7|avg=36.3|worst=62|slow=2|lag=-|behind=-|a click on the pin of a rolled bar (pinning a half brings it back, as it always has) | PASS the pin changed (0 to 1), rolled false
ZEDQA wtw WT|worst|zed|close|react=108|frames=3|settle=108|idle=38.4|avg=34.8|worst=45|slow=4|lag=-|behind=-|a click on the close box closes the window
ZEDQA wtw WT|worst|zed|open|react=93|frames=2|settle=93|idle=28.9|avg=39.4|worst=66|slow=6|lag=-|behind=-|the inventory key opens it
ZEDQA wtw WT|worst|zed|drag|react=0|frames=0|settle=905|idle=35.9|avg=36.9|worst=58|slow=17|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtw WT|worst|zed|grow|react=0|frames=0|settle=877|idle=35.7|avg=37.9|worst=67|slow=21|lag=3.5/4|behind=4.67/11|the grow box dragged (the window wider and taller)
ZEDQA wtw WT|worst|zed|height_tab_shut|react=0|frames=0|settle=944|idle=42.8|avg=39.0|worst=80|slow=22|lag=0.0/0|behind=0.00/0|the bottom edge dragged, no tab open
ZEDQA wtw WT|worst|zed|height_tab_open|react=0|frames=0|settle=844|idle=43.1|avg=46.7|worst=84|slow=24|lag=3.0/3|behind=5.60/11|the bottom edge dragged with a tab open
ZEDQA wtw WT|worst|zed|tab_open|react=0|frames=0|settle=203|idle=40.1|avg=55.6|worst=70|slow=9|lag=-|behind=-|a click on a tab opens its drawer (settle = the drawer's slide)
ZEDQA wtw WT|worst|zed|tab_switch|react=0|frames=0|settle=0|idle=44.4|avg=50.8|worst=97|slow=5|lag=-|behind=-|a click on another tab switches the drawer
ZEDQA wtw WT|worst|zed|tab_close|react=0|frames=0|settle=207|idle=42.9|avg=36.5|worst=54|slow=7|lag=-|behind=-|a click on the open tab closes the drawer
ZEDQA wtw WT|worst|zed|tab_key_open|react=111|frames=3|settle=345|idle=36.5|avg=45.1|worst=100|slow=14|lag=-|behind=-|the skills key opens the Skills tab
ZEDQA wtw WT|worst|zed|tab_key_close|react=193|frames=3|settle=338|idle=41.8|avg=39.7|worst=109|slow=7|lag=-|behind=-|the skills key again closes it
ZEDQA wtw WT|worst|zed|walk_menu|react=85|frames=2|settle=121|idle=36.8|avg=36.1|worst=52|slow=5|lag=-|behind=-|a right-click on a bare square opens the menu (from the press)
ZEDQA wtw WT|worst|zed|walk_go|react=0|frames=0|settle=0|idle=38.1|avg=32.2|worst=40|slow=2|lag=-|behind=-|a click on Walk to in the ZeD menu puts up the walk-to pointer | note: clicked 1010,683, menus open now 0, walk-to pointer up true
ZEDQA wtw WT|worst|zed|walk_pick|react=915|frames=23|settle=3389|idle=35.0|avg=38.9|worst=78|slow=71|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (4.8 tiles in 2.5 s = 1.9 tiles a second) | note: clicked 960,616, actions queued now 0, most queued 1 at 579 ms, empty again at 4218 ms, the walk-to pointer was still up (cleared)
ZEDQA wtw WT|worst|zed|run|react=48|frames=1|settle=3145|idle=33.2|avg=35.6|worst=58|slow=51|lag=-|behind=-|the run key and forward held 2.5 s (8.8 tiles in 3.1 s = 2.9 tiles a second)
ZEDQA wtw part game: 16 steps
ZEDQA wtw WT|worst|game|unpin|react=0|frames=0|settle=0|idle=24.6|avg=24.3|worst=38|slow=1|lag=-|behind=-|a click on the page's pin unpins it
ZEDQA wtw WT|worst|game|pin|react=0|frames=0|settle=0|idle=25.6|avg=24.5|worst=31|slow=0|lag=-|behind=-|a click on the pin pins it again
ZEDQA wtw WT|worst|game|auto_roll_up|react=1958|frames=78|settle=1958|idle=26.6|avg=25.0|worst=45|slow=4|lag=-|behind=-|the pointer leaves the unpinned page and moves about the world (the game: a count of 120, about 1.6 s) | note: the page's count 1202.702822983265, pin false, rolled true, shown true
ZEDQA wtw WT|worst|game|auto_roll_down|react=0|frames=0|settle=0|idle=24.5|avg=24.5|worst=34|slow=2|lag=-|behind=-|the pointer on the rolled page's bar (the game: at once)
ZEDQA wtw WT|worst|game|close|react=0|frames=0|settle=0|idle=28.6|avg=29.7|worst=40|slow=3|lag=-|behind=-|a click on the close box closes the page
ZEDQA wtw WT|worst|game|open|react=123|frames=5|settle=123|idle=24.3|avg=25.5|worst=35|slow=1|lag=-|behind=-|the inventory key opens it
ZEDQA wtw WT|worst|game|drag|react=0|frames=0|settle=908|idle=24.5|avg=24.7|worst=36|slow=1|lag=0.0/0|behind=0.00/0|the title bar dragged across the screen
ZEDQA wtw WT|worst|game|grow|react=0|frames=0|settle=913|idle=25.1|avg=25.8|worst=38|slow=3|lag=0.0/0|behind=0.00/0|the grow box dragged out
ZEDQA wtw WT|worst|game|height|react=0|frames=0|settle=906|idle=24.8|avg=24.5|worst=33|slow=0|lag=0.0/0|behind=0.00/0|the bottom edge dragged
ZEDQA wtw WT|worst|game|info_key_open|react=126|frames=5|settle=126|idle=24.4|avg=25.3|worst=33|slow=0|lag=-|behind=-|the skills key opens the character info window on Skills
ZEDQA wtw WT|worst|game|info_tab|react=0|frames=0|settle=0|idle=24.9|avg=22.9|worst=31|slow=0|lag=-|behind=-|a click on its first tab switches to it
ZEDQA wtw WT|worst|game|info_close|react=0|frames=0|settle=0|idle=29.8|avg=23.1|worst=27|slow=0|lag=-|behind=-|a click on its close box closes it
ZEDQA wtw WT|worst|game|walk_menu|react=94|frames=3|settle=117|idle=24.5|avg=24.3|worst=43|slow=1|lag=-|behind=-|a right-click on a bare square opens the game's menu (from the press)
ZEDQA wtw WT|worst|game|walk_go|react=0|frames=0|settle=0|idle=25.2|avg=26.0|worst=39|slow=1|lag=-|behind=-|a click on Walk to in the game's menu puts up the walk-to pointer | note: clicked 1025,706, menus open now 0, walk-to pointer up true
ZEDQA wtw WT|worst|game|walk_pick|react=431|frames=18|settle=3161|idle=25.1|avg=27.6|worst=47|slow=8|lag=-|behind=-|a click on the tile with the walk-to pointer and the character sets off (5.4 tiles in 2.7 s = 2.0 tiles a second) | note: clicked 979,634, actions queued now 0, most queued 1 at 549 ms, empty again at 4003 ms, the walk-to pointer was still up (cleared)
ZEDQA wtw WT|worst|game|run|react=24|frames=1|settle=3142|idle=25.3|avg=26.7|worst=51|slow=12|lag=-|behind=-|the run key and forward held 2.5 s (8.9 tiles in 3.1 s = 2.8 tiles a second)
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
