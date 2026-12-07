# Mac laptop: building the crowded scene

zedqa_run_mac.py, started 2026-12-07 11:26, manifest stress_build.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | stress_build.lua | sbd | PASS | 4 |
| 3 | stress_probe.lua | sst | PASS | 2 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:491> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:491> [ZeD.QA] FPS readout on
LOG  : Lua          f:491> [ZeD.QA] windows reset (R)
LOG  : Lua          f:491> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:491> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:491> ZEDQA pre start
LOG  : Lua          f:491> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:492> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:510 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:510 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:523 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:536 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
ERROR: General      f:538 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:540 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:551 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:790> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:790> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:790> ZEDQA layout pre default
LOG  : Lua          f:790> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:790> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:790> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged_stress/mods/ZeD-UI
LOG  : Lua          f:790> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:790> ZEDQA pre DONE
```

## stress_build.lua (sbd, PASS)

```
LOG  : Lua          f:1271> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=14 missing=get
LOG  : Lua          f:1271> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1271> ZEDQA sbd at 925,13040 made: cars 40, zombies 300, bodies 80, floor items 240, trunk items 800, inventory items 150
LOG  : Lua          f:1271> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1391> ZEDQA sbd after 120 ticks: zombies in the cell 300, cars 54
LOG  : Lua          f:1391> ZEDQA sbd DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1661> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1661> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1661> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1661> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1721> ZEDQA sst DONE
```
