# Mac laptop: by-eye checks, crowded scene, Lightest

zedqa_run_mac.py, started 2026-12-07 12:05, manifest feel.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | stress_probe.lua | sst | PASS | 1 |
| 4 | feel_logger.lua | feel | PASS | 152 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:282> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:282> [ZeD.QA] FPS readout on
LOG  : Lua          f:282> [ZeD.QA] windows reset (R)
LOG  : Lua          f:282> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:282> ZEDQA pre start
LOG  : Lua          f:282> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:283> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:342> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:342> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:342> ZEDQA layout pre default
LOG  : Lua          f:342> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:342> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:342> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:342> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:342> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:702> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:702> [ZeD.QA] windows reset (R)
LOG  : Lua          f:702> ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:702> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:707> ZEDQA p292 DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1152> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1152> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1152> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1152> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1212> ZEDQA sst DONE
```

## feel_logger.lua (feel, PASS)

```
LOG  : Lua          f:1632> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1632> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1632> ZEDQA feel on for 150 s: char:true:995:0:0:loot|world:true:1738:0:0:loot
LOG  : Lua          f:1632> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:3137> ZEDQA feel in   12678 key I
LOG  : Lua          f:3142> ZEDQA feel seen    key I: first change on screen after 36 ms (slowest frame meanwhile 9 ms)
LOG  : Lua          f:3173> ZEDQA feel settled key I: windows still 36 ms after the input (slowest frame 12 ms) [char:false:-1:-1:0:|world:false:-1:-1:0:]
LOG  : Lua          f:3571> ZEDQA feel in   16291 key I
LOG  : Lua          f:3575> ZEDQA feel seen    key I: first change on screen after 39 ms (slowest frame meanwhile 14 ms)
LOG  : Lua          f:3609> ZEDQA feel settled key I: windows still 39 ms after the input (slowest frame 19 ms) [char:true:994:0:0:loot|world:true:1738:0:0:loot]
LOG  : Lua          f:4019> ZEDQA feel in   20091 key I
LOG  : Lua          f:4022> ZEDQA feel seen    key I: first change on screen after 25 ms (slowest frame meanwhile 10 ms)
LOG  : Lua          f:4053> ZEDQA feel settled key I: windows still 25 ms after the input (slowest frame 12 ms) [char:false:-1:-1:0:|world:false:-1:-1:0:]
LOG  : Lua          f:4438> ZEDQA feel in   23583 key I
LOG  : Lua          f:4442> ZEDQA feel seen    key I: first change on screen after 42 ms (slowest frame meanwhile 13 ms)
LOG  : Lua          f:4477> ZEDQA feel settled key I: windows still 42 ms after the input (slowest frame 19 ms) [char:true:1005:0:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:5221> ZEDQA feel in   30155 press 1037,243
LOG  : Lua          f:5222> ZEDQA feel seen    press 1037,243: first change on screen after 23 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:5232> ZEDQA feel in   30263 release 1037,243
LOG  : Lua          f:5233> ZEDQA feel seen    release 1037,243: first change on screen after 14 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:5271> ZEDQA feel settled release 1037,243: windows still 109 ms after the input (slowest frame 18 ms) [char:true:22:0:993:health|world:true:1759:0:0:loot]
LOG  : Lua          f:5987> ZEDQA feel in   36824 press 55,243
LOG  : Lua          f:5993> ZEDQA feel seen    press 55,243: first change on screen after 49 ms (slowest frame meanwhile 8 ms)
LOG  : Lua          f:6002> ZEDQA feel in   36947 release 55,243
LOG  : Lua          f:6005> ZEDQA feel seen    release 55,243: first change on screen after 25 ms (slowest frame meanwhile 7 ms)
LOG  : Lua          f:6041> ZEDQA feel settled release 55,243: windows still 75 ms after the input (slowest frame 15 ms) [char:true:1005:0:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:6823> ZEDQA feel in   43796 press 1259,24
LOG  : Lua          f:6838> ZEDQA feel seen    press 1259,24: first change on screen after 127 ms (slowest frame meanwhile 15 ms)
LOG  : Lua          f:7083> ZEDQA feel in   45973 release 2267,1207
LOG  : Lua          f:7083> ZEDQA feel drag    19 frames moved, window trails the pointer by 254 to 254 px (spread 0)
LOG  : Lua          f:7089> ZEDQA feel settled press 1259,24: windows still 1976 ms after the input (slowest frame 17 ms) [char:true:2013:1183:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:7739> ZEDQA feel in   51576 key ESCAPE
LOG  : Lua          f:7739> ZEDQA feel seen    release 2267,1207: first change on screen after 5609 ms (slowest frame meanwhile 18 ms)
LOG  : Lua          f:7739> ZEDQA feel seen    key ESCAPE: first change on screen after 6 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:7739> ZEDQA feel settled key ESCAPE: windows still 6 ms after the input (slowest frame 22 ms) [char:false:2013:1183:0:loot|world:false:1759:0:0:loot]
LOG  : Lua          f:7739> ZEDQA feel in   57564 press 1730,1024
LOG  : Lua          f:7739> ZEDQA feel in   57689 release 1730,1024
LOG  : Lua          f:7741> ZEDQA feel seen    press 1730,1024: first change on screen after 220 ms (slowest frame meanwhile 18 ms)
LOG  : Lua          f:7741> ZEDQA feel seen    release 1730,1024: first change on screen after 95 ms (slowest frame meanwhile 18 ms)
LOG  : Lua          f:7775> ZEDQA feel settled release 1730,1024: windows still 95 ms after the input (slowest frame 21 ms) [char:true:2013:1183:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:18763> ZEDQA feel frames 17874 over 150 s: median 8 ms, p95 14 ms, worst 27 ms; interface draws 3000 (20.0 a second)
LOG  : Lua          f:18763> ZEDQA feel DONE
```
