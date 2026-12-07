# Mac laptop, off, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:00, manifest perf292_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | perf_now.lua | pnow | PASS | 101 |
| 5 | suite_perf.lua | perf | PASS | 23 |
| 6 | perf_micro.lua | pmic | PASS | 40 |
| 7 | perf_fnprof_now.lua | pfn | PASS | 24 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:523> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:523> [ZeD.QA] FPS readout on
LOG  : Lua          f:523> [ZeD.QA] windows reset (R)
LOG  : Lua          f:523> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:523> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:523> ZEDQA pre start
LOG  : Lua          f:523> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:524> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:547 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:547 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:559 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:572 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:573 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
LOG  : Lua          f:822> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:822> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:822> ZEDQA layout pre default
LOG  : Lua          f:822> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:822> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:822> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:822> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:822> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1273> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:1273> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1273> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1273> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1278> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1783> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:1783> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1783> ZEDQA pnw pinned both windows
LOG  : Lua          f:1783> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1803> ZEDQA pnw DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2263> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:2263> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2263> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2263> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2926> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=11.0|worst=12
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.44 ms/frame
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.227 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.025 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.018 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.007 ms/frame|4.17 calls/frame|ISTickBox update 23x23 d4 vis=true HELLO?
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|MainScreen update 3456x2234 d0 vis=false 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3526> ZEDQA pnow UIE|hud|0.005 ms/frame|1.00 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=54.5|ISUIElement draw calls per frame=4.5|TM calls per frame=14.2
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|TM|8.7|MeasureStringX
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3766> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:4430> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=14.0|worst=15
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=1.39
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.722 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.263 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.155 ms/frame|1.00 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.148 ms/frame|1.00 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.087 ms/frame|2.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.00 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|1.00 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|2.00 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5030> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=188.5|ISUIElement draw calls per frame=7.0|TM calls per frame=48.2
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|LEAN|107.0|ZeD_Panel|drawRect 64.5, drawTextureScaled 16.5, drawTextureScaledAspect 13.5, drawText 12.5
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|LEAN|19.0|ZeD_Window|drawRect 14.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|UIE|2.5|ZeD_Panel|setStencilRect 2.5
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|TM|30.7|MeasureStringX
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
LOG  : Lua          f:5270> ZEDQA pnow CEN|pair_loot|TM|17.0|getFontHeight
LOG  : Lua          f:5274> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5935> ZEDQA pnow FRAME|card|frames=600|avgMs=8.340|p95=15.0|worst=21
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=1.64
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.735 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.280 ms/frame|0.50 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.265 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.072 ms/frame|0.50 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.067 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.058 ms/frame|1.00 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.053 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.045 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.033 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.012 ms/frame|0.50 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.002 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:6535> ZEDQA pnow PROF|card|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=233.5|ISUIElement draw calls per frame=8.0|TM calls per frame=57.2
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|109.0|ZeD_Panel|drawRect 66.0, drawTextureScaled 16.5, drawTextureScaledAspect 14.5, drawText 12.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|41.0|ZeD_ItemCard|drawRect 30.0, drawText 9.5, drawTextureScaledAspect 1.5
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|20.5|ZeD_Window|drawRect 15.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|8.5|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0, drawText 0.5
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|TM|39.2|MeasureStringX
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
LOG  : Lua          f:6775> ZEDQA pnow CEN|card|TM|17.5|getFontHeight
LOG  : Lua          f:7438> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.330|p95=15.0|worst=16
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=1.92
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.487 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.310 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.290 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.288 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.203 ms/frame|0.50 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.100 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.067 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.065 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.050 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.045 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.005 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.003 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.002 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8038> ZEDQA pnow PROF|maps|0.002 ms/frame|0.50 calls/frame|ZeD_WorldMap prerender 993x541 d2
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=278.5|ISUIElement draw calls per frame=25.0|TM calls per frame=58.7
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|LEAN|196.5|ZeD_Panel|drawRect 147.0, drawTextureScaledAspect 17.0, drawTextureScaled 16.5, drawText 15.5, drawRectBorder 0.5
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|LEAN|19.5|ZeD_Window|drawRect 14.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|UIE|17.5|ZeD_WorldMap|drawRect 14.5, drawText 1.5, drawRectBorder 1.0, setStencilRect 0.5
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|TM|36.7|MeasureStringX
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|TM|0.5|MeasureStringY
LOG  : Lua          f:8278> ZEDQA pnow CEN|maps|TM|21.5|getFontHeight
LOG  : Lua          f:8941> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.333|p95=14.0|worst=19
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|frames=600|frameMs=8.33|sumPreRender=1.65
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.460 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.253 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.248 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.242 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.108 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.080 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.067 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.063 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.053 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.025 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.008 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.008 ms/frame|0.50 calls/frame|ZeD_SearchField prerender 527x54 d2
LOG  : Lua          f:9541> ZEDQA pnow PROF|craft|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=213.0|ISUIElement draw calls per frame=8.5|TM calls per frame=57.2
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|122.0|ZeD_Panel|drawRect 76.0, drawTextureScaled 16.5, drawText 16.0, drawTextureScaledAspect 13.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|21.0|ZeD_Window|drawRect 16.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|7.5|ZeD_SearchField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|TM|36.2|MeasureStringX
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
LOG  : Lua          f:9781> ZEDQA pnow CEN|craft|TM|20.5|getFontHeight
LOG  : Lua          f:10444> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=15.0|worst=16
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|frames=600|frameMs=8.39|sumPreRender=2.04
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.695 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.502 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.255 ms/frame|2.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.233 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.102 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.072 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.065 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.060 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.037 ms/frame|1.51 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.005 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.003 ms/frame|1.01 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:11044> ZEDQA pnow PROF|health|0.003 ms/frame|0.33 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=258.1|ISUIElement draw calls per frame=8.1|TM calls per frame=106.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|LEAN|175.4|ZeD_Panel|drawRect 110.9, drawText 30.8, drawTextureScaled 18.7, drawTextureScaledAspect 13.6, drawRectBorder 1.5
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|LEAN|51.9|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.6, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|LEAN|19.7|ZeD_Window|drawRect 14.6, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|LEAN|8.1|ZeD_WindowOverlay|drawRect 7.1, drawRectBorder 1.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|TM|44.5|MeasureStringX
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|TM|0.5|MeasureStringY
LOG  : Lua          f:11284> ZEDQA pnow CEN|health|TM|61.0|getFontHeight
LOG  : Lua          f:11947> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.357|p95=15.0|worst=24
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|frames=600|frameMs=8.32|sumPreRender=2.09
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.758 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.498 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.258 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.232 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.087 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.060 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.058 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.057 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.047 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.028 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.013 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.013 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.013 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12547> ZEDQA pnow PROF|skills|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=271.0|ISUIElement draw calls per frame=8.5|TM calls per frame=85.7
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|181.5|ZeD_Panel|drawRect 114.0, drawText 36.0, drawTextureScaled 16.5, drawTextureScaledAspect 13.5, drawRectBorder 1.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|19.5|ZeD_Window|drawRect 14.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|7.5|ZeD_TabFindField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|TM|51.7|MeasureStringX
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|TM|0.5|MeasureStringY
LOG  : Lua          f:12787> ZEDQA pnow CEN|skills|TM|33.5|getFontHeight
LOG  : Lua          f:13450> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.333|p95=16.0|worst=17
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|frames=600|frameMs=8.33|sumPreRender=2.14
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.752 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.497 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.280 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.222 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.098 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.063 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.060 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.058 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.052 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.045 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.022 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.013 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.010 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14050> ZEDQA pnow PROF|equip|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=294.0|ISUIElement draw calls per frame=17.0|TM calls per frame=83.7
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|204.0|ZeD_Panel|drawRect 129.5, drawText 37.5, drawTextureScaled 18.5, drawTextureScaledAspect 17.0, drawRectBorder 1.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|51.5|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|20.0|ZeD_Window|drawRect 15.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|7.5|ZeD_TabFindField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|UIE|12.0|ZeD_Panel|drawTextureScaledUniform 8.5, setStencilRect 3.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|TM|45.2|MeasureStringX
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|TM|0.5|MeasureStringY
LOG  : Lua          f:14290> ZEDQA pnow CEN|equip|TM|38.0|getFontHeight
LOG  : Lua          f:14302> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14302> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14773> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:14773> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14773> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:14983> ZEDQA perf char loot        avg=8.33ms/tick max=11ms
LOG  : Lua          f:15193> ZEDQA perf char equip       avg=8.33ms/tick max=11ms
LOG  : Lua          f:15403> ZEDQA perf char health      avg=8.33ms/tick max=10ms
LOG  : Lua          f:15613> ZEDQA perf char thermal     avg=8.33ms/tick max=10ms
LOG  : Lua          f:15823> ZEDQA perf char identity    avg=8.33ms/tick max=11ms
LOG  : Lua          f:16033> ZEDQA perf char journal     avg=8.43ms/tick max=17ms
LOG  : Lua          f:16243> ZEDQA perf char skills      avg=8.34ms/tick max=11ms
LOG  : Lua          f:16453> ZEDQA perf world craft      avg=8.33ms/tick max=12ms
LOG  : Lua          f:16663> ZEDQA perf world build      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16873> ZEDQA perf world maps       avg=8.33ms/tick max=11ms
LOG  : Lua          f:17083> ZEDQA perf world forage     avg=8.33ms/tick max=11ms
LOG  : Lua          f:17293> ZEDQA perf world animals    avg=8.33ms/tick max=11ms
LOG  : Lua          f:17503> ZEDQA perf world loot       avg=8.33ms/tick max=11ms
LOG  : Lua          f:17503> ZEDQA perf world craft build: 3 elements, 0.00 ms per build
LOG  : Lua          f:17503> ZEDQA perf done
```

## perf_micro.lua (pmic, PASS)

```
LOG  : Lua          f:17953> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:17953> [ZeD.QA] windows reset (R)
LOG  : Lua          f:17953> ZEDQA pmic start 20 tests, 400 calls x 120 frames
LOG  : Lua          f:17953> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:18193> ZEDQA pmic MIC|rect wrapper|0.85 us per call
LOG  : Lua          f:18433> ZEDQA pmic MIC|rect java|0.33 us per call
LOG  : Lua          f:18673> ZEDQA pmic MIC|rect java cached|0.23 us per call
LOG  : Lua          f:18913> ZEDQA pmic MIC|text wrapper|3.88 us per call
LOG  : Lua          f:19153> ZEDQA pmic MIC|text java|0.42 us per call
LOG  : Lua          f:19393> ZEDQA pmic MIC|tex aspect wrapper|1.79 us per call
LOG  : Lua          f:19633> ZEDQA pmic MIC|tex aspect java|0.23 us per call
LOG  : Lua          f:19873> ZEDQA pmic MIC|measure TM|1.04 us per call
LOG  : Lua          f:20113> ZEDQA pmic MIC|text lean (ZeD classes)|1.52 us per call
LOG  : Lua          f:20353> ZEDQA pmic MIC|text lean, 16 letters|1.83 us per call
LOG  : Lua          f:20593> ZEDQA pmic MIC|rect lean (ZeD classes)|0.60 us per call
LOG  : Lua          f:20833> ZEDQA pmic MIC|Text.zoomOf|0.67 us per call
LOG  : Lua          f:21071> ZEDQA pmic MIC|Text.scriptSwap|0.65 us per call
LOG  : Lua          f:21310> ZEDQA pmic MIC|Text.width|3.35 us per call
LOG  : Lua          f:21550> ZEDQA pmic MIC|T.px|0.31 us per call
LOG  : Lua          f:21790> ZEDQA pmic MIC|ZeD.tr|1.31 us per call
LOG  : Lua          f:22030> ZEDQA pmic MIC|Safe.on|0.40 us per call
LOG  : Lua          f:22270> ZEDQA pmic MIC|Safe.guard of an empty function|0.56 us per call
LOG  : Lua          f:22510> ZEDQA pmic MIC|pcall of a new closure|0.23 us per call
LOG  : Lua          f:22750> ZEDQA pmic MIC|empty loop|0.04 us per call
LOG  : Lua          f:22750> ZEDQA pmic DONE
```

## perf_fnprof_now.lua (pfn, PASS)

```
LOG  : Lua          f:23143> [ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=16 missing=get
LOG  : Lua          f:23143> [ZeD.QA] windows reset (R)
LOG  : Lua          f:23143> ZEDQA pfn start
LOG  : Lua          f:23143> [ZeD.QA] run #7 ok=true
LOG  : Lua          f:23177> ZEDQA pfn wrapped 1358 functions
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|frames=600
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|2.380 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.897 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.323 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.292 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.252 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.232 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.210 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.168 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.150 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.147 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.122 ms/frame|114.5 calls/frame|Panel.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.108 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.100 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.097 ms/frame|5.0 calls/frame|Surface.fill
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.090 ms/frame|196.9 calls/frame|T.px
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.090 ms/frame|3.5 calls/frame|M.drawIconButton
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.077 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.068 ms/frame|2.0 calls/frame|M.drawButton
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.067 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.063 ms/frame|5.5 calls/frame|A.borderRounded
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.062 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.057 ms/frame|8.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.057 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.052 ms/frame|30.7 calls/frame|TM.MeasureStringX
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.050 ms/frame|1.0 calls/frame|M.drawBand
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.048 ms/frame|52.0 calls/frame|Window.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.047 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.043 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|27.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|16.5 calls/frame|Panel.drawText
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|5.5 calls/frame|A.drawDividerH
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.037 ms/frame|15.7 calls/frame|ZeD.tr
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.033 ms/frame|1.0 calls/frame|IR.headFit
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.032 ms/frame|1.0 calls/frame|A.surfaceFill
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.032 ms/frame|2.0 calls/frame|BeltHUD.wanted
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|15.3 calls/frame|Safe.on
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|4.0 calls/frame|M.buttonW
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|21.5 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:23877> ZEDQA pfn FPROF|pair_loot|0.027 ms/frame|0.5 calls/frame|BeltHUD._layoutCached
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|196.9 calls/frame|0.090 ms/frame|T.px
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|114.5 calls/frame|0.122 ms/frame|Panel.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|52.0 calls/frame|0.048 ms/frame|Window.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|47.5 calls/frame|0.067 ms/frame|Overlay.drawRect
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|30.7 calls/frame|0.052 ms/frame|TM.MeasureStringX
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|27.2 calls/frame|0.042 ms/frame|Safe.pieceOff
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|23.0 calls/frame|0.015 ms/frame|Panel.addHitZone
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|21.5 calls/frame|0.028 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|20.5 calls/frame|0.017 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|19.1 calls/frame|0.010 ms/frame|Window.titleBarHeight
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|18.5 calls/frame|0.002 ms/frame|IR.modelGen
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|17.0 calls/frame|0.022 ms/frame|TM.getFontHeight
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|16.5 calls/frame|0.042 ms/frame|Panel.drawText
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|15.7 calls/frame|0.037 ms/frame|ZeD.tr
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|15.3 calls/frame|0.030 ms/frame|Safe.on
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|13.7 calls/frame|0.017 ms/frame|ZeD.windowsFor
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|11.0 calls/frame|0.015 ms/frame|T.line
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|11.0 calls/frame|0.013 ms/frame|Focus.liveZone
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|10.1 calls/frame|0.005 ms/frame|Settings.lite
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|9.5 calls/frame|0.000 ms/frame|Scale.root
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|9.5 calls/frame|0.007 ms/frame|A.lineJo
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|9.0 calls/frame|0.012 ms/frame|Det.getMode
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|2.380 ms/frame|Safe.guard
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|0.012 ms/frame|M.lite
LOG  : Lua          f:23877> ZEDQA pfn FCALLS|pair_loot|8.0 calls/frame|0.057 ms/frame|A.drawPxIcon
LOG  : Lua          f:23887> ZEDQA pfn card opened true
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|frames=600
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|2.490 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.950 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.382 ms/frame|0.5 calls/frame|ItemCard.renderBody
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.358 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.260 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.255 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.193 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.182 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.155 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.143 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.140 ms/frame|240.4 calls/frame|T.px
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.138 ms/frame|4.5 calls/frame|M.drawIconButton
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.137 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.133 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.132 ms/frame|116.0 calls/frame|Panel.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.125 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.110 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.093 ms/frame|7.5 calls/frame|A.borderRounded
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.092 ms/frame|6.0 calls/frame|Surface.fill
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.085 ms/frame|0.5 calls/frame|M.drawCardBackBar
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.080 ms/frame|2.5 calls/frame|M.drawFactsRow
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.078 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.070 ms/frame|2.5 calls/frame|M.drawButton
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.068 ms/frame|0.5 calls/frame|M.drawCardFlagStrip
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.062 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.060 ms/frame|10.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.060 ms/frame|53.5 calls/frame|Window.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.047 ms/frame|1.0 calls/frame|M.drawBand
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.047 ms/frame|30.0 calls/frame|ItemCard.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.045 ms/frame|9.5 calls/frame|ItemCard.drawText
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.045 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.045 ms/frame|16.0 calls/frame|Panel.drawText
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.045 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.043 ms/frame|20.6 calls/frame|ZeD.tr
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.040 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.040 ms/frame|39.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.040 ms/frame|1.5 calls/frame|A.surfaceFill
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.037 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.037 ms/frame|7.0 calls/frame|TP.colorSet
LOG  : Lua          f:24577> ZEDQA pfn FPROF|card|0.035 ms/frame|1.0 calls/frame|Surface.drawBody
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|240.4 calls/frame|0.140 ms/frame|T.px
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|116.0 calls/frame|0.132 ms/frame|Panel.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|53.5 calls/frame|0.060 ms/frame|Window.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|47.5 calls/frame|0.045 ms/frame|Overlay.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|39.2 calls/frame|0.040 ms/frame|TM.MeasureStringX
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|30.0 calls/frame|0.047 ms/frame|ItemCard.drawRect
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|27.2 calls/frame|0.033 ms/frame|Safe.pieceOff
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|23.0 calls/frame|0.027 ms/frame|Panel.addHitZone
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|22.5 calls/frame|0.025 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|20.6 calls/frame|0.043 ms/frame|ZeD.tr
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|20.5 calls/frame|0.033 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|19.6 calls/frame|0.007 ms/frame|Window.titleBarHeight
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|18.5 calls/frame|0.007 ms/frame|IR.modelGen
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|17.5 calls/frame|0.032 ms/frame|TM.getFontHeight
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|16.0 calls/frame|0.045 ms/frame|Panel.drawText
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|15.3 calls/frame|0.027 ms/frame|Safe.on
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|13.7 calls/frame|0.005 ms/frame|ZeD.windowsFor
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|13.5 calls/frame|0.003 ms/frame|T.line
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|12.1 calls/frame|0.003 ms/frame|Settings.lite
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|11.0 calls/frame|0.005 ms/frame|Focus.liveZone
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|10.5 calls/frame|0.010 ms/frame|Text.measureEpoch
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.060 ms/frame|A.drawPxIcon
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.017 ms/frame|M.lite
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.010 ms/frame|ZeD.btnCase
LOG  : Lua          f:24577> ZEDQA pfn FCALLS|card|9.5 calls/frame|0.008 ms/frame|Scale.root
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|frames=600
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|2.948 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.940 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.352 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.285 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.237 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.213 ms/frame|209.0 calls/frame|Panel.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.212 ms/frame|8.0 calls/frame|M.drawIconButton
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.208 ms/frame|0.5 calls/frame|MapsSurvey.drawMap
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.195 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.192 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.158 ms/frame|239.9 calls/frame|T.px
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.145 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.140 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.138 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.135 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.123 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.110 ms/frame|10.0 calls/frame|A.borderRounded
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.108 ms/frame|5.5 calls/frame|Surface.fill
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.098 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.088 ms/frame|1.5 calls/frame|A.drawRadio
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.072 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.067 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.067 ms/frame|2.0 calls/frame|M.drawButton
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.065 ms/frame|1.5 calls/frame|M.drawBand
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.065 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.062 ms/frame|36.7 calls/frame|TM.MeasureStringX
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.057 ms/frame|19.5 calls/frame|Panel.drawText
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.052 ms/frame|10.0 calls/frame|A.mouseIn
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.050 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.048 ms/frame|52.5 calls/frame|Window.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.048 ms/frame|25.7 calls/frame|ZeD.tr
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.047 ms/frame|8.5 calls/frame|A.drawPxIcon
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.040 ms/frame|1.5 calls/frame|A.surfaceFill
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.038 ms/frame|7.0 calls/frame|A.drawDividerH
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.035 ms/frame|0.5 calls/frame|BeltHUD._layoutCached
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.035 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.035 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.035 ms/frame|2.0 calls/frame|TP.drawLitPanel
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.032 ms/frame|7.0 calls/frame|TP.colorSet
LOG  : Lua          f:25277> ZEDQA pfn FPROF|maps|0.032 ms/frame|25.0 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|239.9 calls/frame|0.158 ms/frame|T.px
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|209.0 calls/frame|0.213 ms/frame|Panel.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|52.5 calls/frame|0.048 ms/frame|Window.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|47.5 calls/frame|0.050 ms/frame|Overlay.drawRect
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|36.7 calls/frame|0.062 ms/frame|TM.MeasureStringX
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|27.2 calls/frame|0.030 ms/frame|Safe.pieceOff
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|25.7 calls/frame|0.048 ms/frame|ZeD.tr
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|25.0 calls/frame|0.032 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|23.0 calls/frame|0.030 ms/frame|Panel.addHitZone
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|21.5 calls/frame|0.025 ms/frame|TM.getFontHeight
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|20.5 calls/frame|0.032 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|19.5 calls/frame|0.057 ms/frame|Panel.drawText
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|19.4 calls/frame|0.013 ms/frame|Window.titleBarHeight
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|18.5 calls/frame|0.010 ms/frame|IR.modelGen
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|15.3 calls/frame|0.025 ms/frame|Safe.on
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|14.6 calls/frame|0.010 ms/frame|Settings.lite
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|14.0 calls/frame|0.010 ms/frame|T.line
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|13.7 calls/frame|0.007 ms/frame|ZeD.windowsFor
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|13.0 calls/frame|0.025 ms/frame|M.lite
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|12.5 calls/frame|0.012 ms/frame|Focus.liveZone
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|12.0 calls/frame|0.015 ms/frame|Focus.cuesVisible
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|11.0 calls/frame|0.007 ms/frame|Scale.root
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.110 ms/frame|A.borderRounded
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.007 ms/frame|A.lineJo
LOG  : Lua          f:25277> ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.052 ms/frame|A.mouseIn
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|frames=600
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|2.823 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.928 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.340 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.285 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.277 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.265 ms/frame|0.5 calls/frame|Craft.render
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.210 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.198 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.177 ms/frame|141.5 calls/frame|Panel.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.163 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.143 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.138 ms/frame|225.1 calls/frame|T.px
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.125 ms/frame|0.5 calls/frame|Craft.renderBand
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.123 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.113 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.112 ms/frame|6.0 calls/frame|Surface.fill
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.112 ms/frame|3.5 calls/frame|M.drawIconButton
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.110 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.087 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.080 ms/frame|6.0 calls/frame|A.borderRounded
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.080 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.078 ms/frame|8.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.078 ms/frame|20.1 calls/frame|Panel.drawText
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.075 ms/frame|0.5 calls/frame|Craft.renderStaticHeader
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.075 ms/frame|2.5 calls/frame|M.drawButton
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.068 ms/frame|2.0 calls/frame|A.drawTriangleDown
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.065 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.065 ms/frame|1.5 calls/frame|M.drawBand
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.063 ms/frame|0.5 calls/frame|Stations.drawSelect
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.062 ms/frame|47.7 calls/frame|Overlay.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.058 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.050 ms/frame|54.2 calls/frame|Window.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.048 ms/frame|2.0 calls/frame|A.surfaceFill
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.048 ms/frame|1.0 calls/frame|M.drawPopupMenu
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.045 ms/frame|36.3 calls/frame|TM.MeasureStringX
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.043 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.042 ms/frame|6.5 calls/frame|A.drawDividerH
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.042 ms/frame|0.5 calls/frame|Craft.renderRecipeList
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.038 ms/frame|23.3 calls/frame|ZeD.tr
LOG  : Lua          f:25977> ZEDQA pfn FPROF|craft|0.037 ms/frame|5.5 calls/frame|M.buttonW
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|225.1 calls/frame|0.138 ms/frame|T.px
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|141.5 calls/frame|0.177 ms/frame|Panel.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|54.2 calls/frame|0.050 ms/frame|Window.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|47.7 calls/frame|0.062 ms/frame|Overlay.drawRect
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|36.3 calls/frame|0.045 ms/frame|TM.MeasureStringX
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|27.2 calls/frame|0.032 ms/frame|Safe.pieceOff
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|23.3 calls/frame|0.038 ms/frame|ZeD.tr
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|23.1 calls/frame|0.028 ms/frame|Panel.addHitZone
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|21.6 calls/frame|0.030 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|20.6 calls/frame|0.028 ms/frame|TM.getFontHeight
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|20.6 calls/frame|0.028 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|20.1 calls/frame|0.078 ms/frame|Panel.drawText
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|19.5 calls/frame|0.012 ms/frame|Window.titleBarHeight
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|18.6 calls/frame|0.007 ms/frame|IR.modelGen
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|15.3 calls/frame|0.023 ms/frame|Safe.on
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|13.7 calls/frame|0.005 ms/frame|ZeD.windowsFor
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|12.0 calls/frame|0.018 ms/frame|T.line
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|11.5 calls/frame|0.007 ms/frame|Focus.liveZone
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|11.0 calls/frame|0.018 ms/frame|A.lineJo
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|10.6 calls/frame|0.008 ms/frame|Settings.lite
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|10.5 calls/frame|0.007 ms/frame|Scale.root
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|9.5 calls/frame|0.015 ms/frame|ZeD.btnCase
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.015 ms/frame|M.lite
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.013 ms/frame|Surface.windowOf
LOG  : Lua          f:25977> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.003 ms/frame|Text.measureEpoch
LOG  : Lua          f:26017> ZEDQA pfn DONE
```
