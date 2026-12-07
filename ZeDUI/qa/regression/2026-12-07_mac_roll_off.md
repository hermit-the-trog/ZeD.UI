# Mac laptop: roll-up and close timings, Off

zedqa_run_mac.py, started 2026-12-07 12:13, manifest feel_roll.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | unpin_halves.lua | unp | PASS | 1 |
| 4 | feel_logger.lua | feel | PASS | 244 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:343> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:343> [ZeD.QA] FPS readout on
LOG  : Lua          f:343> [ZeD.QA] windows reset (R)
LOG  : Lua          f:343> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:343> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:343> ZEDQA pre start
LOG  : Lua          f:343> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:344> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:347 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:347 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:359 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:373 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:376 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
LOG  : Lua          f:642> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:642> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:642> ZEDQA layout pre default
LOG  : Lua          f:642> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:642> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:642> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:642> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:642> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1093> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:1093> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1093> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1093> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1098> ZEDQA p292 DONE
```

## unpin_halves.lua (unp, PASS)

```
LOG  : Lua          f:1573> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:1573> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1573> ZEDQA unp unpinned 4 halves; pinned now: char false/false
LOG  : Lua          f:1573> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1593> ZEDQA unp DONE
```

## feel_logger.lua (feel, PASS)

```
LOG  : Lua          f:2083> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:2083> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2083> ZEDQA feel on for 240 s: char:true:995:0:723x869:0:loot:id|world:true:1738:0:723x869:0:loot:id
LOG  : Lua          f:2083> [ZeD.QA] run #4 ok=true
ERROR: General      f:2856 at KahluaThread.flushErrorMessage      > dumping Lua stack trace
ERROR: General      f:2856> Lua(Vanilla).onKey> Exception thrown
	java.lang.ArrayIndexOutOfBoundsException: Index 10000 out of bounds for length 256 at Keyboard.getKeyName(Keyboard.java:308).
LOG  : Lua          f:2856> ZEDQA feel in    6450 key 10000
LOG  : Lua          f:2857> ZEDQA feel in    6455 press 1728,1762
LOG  : Lua          f:2858> ZEDQA feel seen    key 10000: first change on screen after 14 ms (slowest frame meanwhile 15 ms)
LOG  : Lua          f:2858> ZEDQA feel seen    press 1728,1762: first change on screen after 9 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:2865> ZEDQA feel in    6517 release 1728,1762
LOG  : Lua          f:2890> ZEDQA feel settled press 1728,1762: windows still 9 ms after the input (slowest frame 12 ms) [char:true:995:0:723x54:0:loot:IDS|world:true:1738:0:723x54:0:loot:IDS]
LOG  : Lua          f:3777> ZEDQA feel in   14115 press 1309,24
LOG  : Lua          f:3790> ZEDQA feel in   14224 release 1309,24
LOG  : Lua          f:3838> ZEDQA feel seen    release 1728,1762: first change on screen after 8110 ms (slowest frame meanwhile 12 ms)
LOG  : Lua          f:3838> ZEDQA feel seen    press 1309,24: first change on screen after 512 ms (slowest frame meanwhile 12 ms)
LOG  : Lua          f:3838> ZEDQA feel seen    release 1309,24: first change on screen after 403 ms (slowest frame meanwhile 12 ms)
LOG  : Lua          f:3870> ZEDQA feel settled release 1309,24: windows still 403 ms after the input (slowest frame 13 ms) [char:true:995:0:745x869:0:loot:id|world:true:1738:0:723x54:0:loot:IDS]
LOG  : Lua          f:4904> ZEDQA feel in   23509 press 1602,2139
LOG  : Lua          f:4919> ZEDQA feel in   23631 release 1602,2139
LOG  : Lua          f:5170> ZEDQA feel seen    press 1602,2139: first change on screen after 2216 ms (slowest frame meanwhile 16 ms)
LOG  : Lua          f:5170> ZEDQA feel seen    release 1602,2139: first change on screen after 2094 ms (slowest frame meanwhile 16 ms)
LOG  : Lua          f:5202> ZEDQA feel settled release 1602,2139: windows still 2094 ms after the input (slowest frame 16 ms) [char:true:995:0:745x54:0:loot:IdS|world:true:1738:0:723x54:0:loot:IDS]
LOG  : Lua          f:5977> ZEDQA feel in   32447 press 1309,24
LOG  : Lua          f:5996> ZEDQA feel in   32607 release 1309,24
LOG  : Lua          f:6033> ZEDQA feel seen    press 1309,24: first change on screen after 479 ms (slowest frame meanwhile 17 ms)
LOG  : Lua          f:6033> ZEDQA feel seen    release 1309,24: first change on screen after 319 ms (slowest frame meanwhile 17 ms)
LOG  : Lua          f:6065> ZEDQA feel settled release 1309,24: windows still 319 ms after the input (slowest frame 17 ms) [char:true:995:0:745x869:0:loot:id|world:true:1738:0:723x54:0:loot:IDS]
LOG  : Lua          f:6853> ZEDQA feel in   39759 press 1027,24
LOG  : Lua          f:6868> ZEDQA feel in   39881 release 1027,24
LOG  : Lua          f:6873> ZEDQA feel seen    press 1027,24: first change on screen after 165 ms (slowest frame meanwhile 12 ms)
LOG  : Lua          f:6873> ZEDQA feel seen    release 1027,24: first change on screen after 43 ms (slowest frame meanwhile 11 ms)
LOG  : Lua          f:6905> ZEDQA feel settled release 1027,24: windows still 43 ms after the input (slowest frame 11 ms) [char:false:-1:-1:0x0:0::--|world:true:1738:0:723x54:0:loot:IDS]
LOG  : Lua          f:7714> ZEDQA feel in   46940 key I
LOG  : Lua          f:7715> ZEDQA feel seen    key I: first change on screen after 5 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:7747> ZEDQA feel settled key I: windows still 5 ms after the input (slowest frame 15 ms) [char:true:1006:0:745x869:0:loot:id|world:true:1760:0:723x54:0:loot:IDS]
ERROR: General      f:8608 at KahluaThread.flushErrorMessage      > dumping Lua stack trace
ERROR: General      f:8608> Lua(Vanilla).onKey> Exception thrown
	java.lang.ArrayIndexOutOfBoundsException: Index 10000 out of bounds for length 256 at Keyboard.getKeyName(Keyboard.java:308).
LOG  : Lua          f:8608> ZEDQA feel in   54389 key 10000
LOG  : Lua          f:8609> ZEDQA feel seen    key 10000: first change on screen after 4 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:8609> ZEDQA feel in   54394 press 2267,1636
LOG  : Lua          f:8624> ZEDQA feel in   54514 release 2267,1636
LOG  : Lua          f:8641> ZEDQA feel settled key 10000: windows still 4 ms after the input (slowest frame 13 ms) [char:true:1006:0:745x54:0:loot:IdS|world:true:1760:0:723x54:0:loot:IDS]
LOG  : Lua          f:9087> ZEDQA feel in   58374 press 1309,24
LOG  : Lua          f:9098> ZEDQA feel in   58464 release 1309,24
LOG  : Lua          f:9143> ZEDQA feel seen    press 2267,1636: first change on screen after 4448 ms (slowest frame meanwhile 15 ms)
LOG  : Lua          f:9143> ZEDQA feel seen    release 2267,1636: first change on screen after 4328 ms (slowest frame meanwhile 15 ms)
LOG  : Lua          f:9143> ZEDQA feel seen    press 1309,24: first change on screen after 468 ms (slowest frame meanwhile 11 ms)
LOG  : Lua          f:9143> ZEDQA feel seen    release 1309,24: first change on screen after 378 ms (slowest frame meanwhile 11 ms)
LOG  : Lua          f:9175> ZEDQA feel settled release 1309,24: windows still 378 ms after the input (slowest frame 12 ms) [char:true:1006:0:745x869:0:loot:id|world:true:1760:0:723x54:0:loot:IDS]
LOG  : Lua          f:30876> ZEDQA feel frames 28794 over 240 s: median 8 ms, p95 12 ms, worst 21 ms; interface draws 14401 (60.0 a second)
LOG  : Lua          f:30876> ZEDQA feel DONE
```
