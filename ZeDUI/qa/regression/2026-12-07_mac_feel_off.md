# Mac laptop: by-eye checks, crowded scene, Off

zedqa_run_mac.py, started 2026-12-07 12:01, manifest feel.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |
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
LOG  : Lua          f:642> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:642> [ZeD.QA] windows reset (R)
LOG  : Lua          f:642> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:642> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:647> ZEDQA p292 DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:972> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:972> [ZeD.QA] windows reset (R)
LOG  : Lua          f:972> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:972> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1032> ZEDQA sst DONE
```

## feel_logger.lua (feel, PASS)

```
LOG  : Lua          f:1332> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1332> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1332> ZEDQA feel on for 150 s: char:true:995:0:0:loot|world:true:1738:0:0:loot
LOG  : Lua          f:1332> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2440> ZEDQA feel in   12767 key TAB
LOG  : Lua          f:3738> ZEDQA feel in   27733 key I
LOG  : Lua          f:3740> ZEDQA feel seen    key TAB: first change on screen after 14986 ms (slowest frame meanwhile 23 ms)
LOG  : Lua          f:3740> ZEDQA feel seen    key I: first change on screen after 20 ms (slowest frame meanwhile 9 ms)
LOG  : Lua          f:3769> ZEDQA feel settled key I: windows still 20 ms after the input (slowest frame 12 ms) [char:false:-1:-1:0:|world:false:-1:-1:0:]
LOG  : Lua          f:4388> ZEDQA feel in   33274 key I
LOG  : Lua          f:4389> ZEDQA feel seen    key I: first change on screen after 20 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:4410> ZEDQA feel settled key I: windows still 20 ms after the input (slowest frame 25 ms) [char:true:994:0:0:loot|world:true:1738:0:0:loot]
LOG  : Lua          f:4723> ZEDQA feel in   37157 key I
LOG  : Lua          f:4724> ZEDQA feel seen    key I: first change on screen after 9 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:4754> ZEDQA feel settled key I: windows still 9 ms after the input (slowest frame 11 ms) [char:false:-1:-1:0:|world:false:-1:-1:0:]
LOG  : Lua          f:5159> ZEDQA feel in   40898 key I
LOG  : Lua          f:5161> ZEDQA feel seen    key I: first change on screen after 25 ms (slowest frame meanwhile 14 ms)
LOG  : Lua          f:5180> ZEDQA feel settled key I: windows still 25 ms after the input (slowest frame 20 ms) [char:true:1005:0:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:5836> ZEDQA feel in   48862 press 1037,243
LOG  : Lua          f:5837> ZEDQA feel seen    press 1037,243: first change on screen after 16 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:5840> ZEDQA feel in   48924 release 1037,243
LOG  : Lua          f:5840> ZEDQA feel drag    4 frames moved, window trails the pointer by 225 to 423 px (spread 198)
LOG  : Lua          f:5841> ZEDQA feel seen    release 1037,243: first change on screen after 14 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:5868> ZEDQA feel settled release 1037,243: windows still 142 ms after the input (slowest frame 20 ms) [char:true:22:0:993:health|world:true:1759:0:0:loot]
LOG  : Lua          f:6418> ZEDQA feel in   56708 press 55,243
LOG  : Lua          f:6419> ZEDQA feel seen    press 55,243: first change on screen after 12 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:6422> ZEDQA feel in   56757 release 55,243
LOG  : Lua          f:6423> ZEDQA feel seen    release 55,243: first change on screen after 13 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:6456> ZEDQA feel settled release 55,243: windows still 156 ms after the input (slowest frame 16 ms) [char:true:1005:0:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:7173> ZEDQA feel in   65289 press 1259,24
LOG  : Lua          f:7180> ZEDQA feel seen    press 1259,24: first change on screen after 78 ms (slowest frame meanwhile 14 ms)
LOG  : Lua          f:7341> ZEDQA feel in   67172 release 2267,1207
LOG  : Lua          f:7341> ZEDQA feel drag    19 frames moved, window trails the pointer by 254 to 254 px (spread 0)
LOG  : Lua          f:7348> ZEDQA feel settled press 1259,24: windows still 1708 ms after the input (slowest frame 16 ms) [char:true:2013:1183:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:7949> ZEDQA feel in   74037 key ESCAPE
LOG  : Lua          f:7949> ZEDQA feel seen    release 2267,1207: first change on screen after 6871 ms (slowest frame meanwhile 22 ms)
LOG  : Lua          f:7949> ZEDQA feel seen    key ESCAPE: first change on screen after 6 ms (slowest frame meanwhile 0 ms)
LOG  : Lua          f:7949> ZEDQA feel settled key ESCAPE: windows still 6 ms after the input (slowest frame 22 ms) [char:false:2013:1183:0:loot|world:false:1759:0:0:loot]
LOG  : Lua          f:7949> ZEDQA feel in   82211 press 1730,1024
LOG  : Lua          f:7949> ZEDQA feel in   82346 release 1730,1024
LOG  : Lua          f:7950> ZEDQA feel seen    press 1730,1024: first change on screen after 242 ms (slowest frame meanwhile 11 ms)
LOG  : Lua          f:7950> ZEDQA feel seen    release 1730,1024: first change on screen after 107 ms (slowest frame meanwhile 10 ms)
LOG  : Lua          f:7973> ZEDQA feel settled release 1730,1024: windows still 107 ms after the input (slowest frame 43 ms) [char:true:2013:1183:0:loot|world:true:1759:0:0:loot]
LOG  : Lua          f:14130> ZEDQA feel frames 13805 over 150 s: median 12 ms, p95 15 ms, worst 43 ms; interface draws 8999 (60.0 a second)
LOG  : Lua          f:14130> ZEDQA feel DONE
```
