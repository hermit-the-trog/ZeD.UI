# Mac laptop, lighter, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:13, manifest perf292_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 101 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:433> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:433> [ZeD.QA] FPS readout on
LOG  : Lua          f:433> [ZeD.QA] windows reset (R)
LOG  : Lua          f:433> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:433> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:433> ZEDQA pre start
LOG  : Lua          f:433> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:434> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:451 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:451 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:464 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:479 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:481 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
LOG  : Lua          f:732> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:732> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:732> ZEDQA layout pre default
LOG  : Lua          f:732> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:732> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:732> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:732> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:732> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1183> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:1183> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1183> ZEDQA p292 perfLevel 2 uiRenderFPS 30 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1183> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1188> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1663> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:1663> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1663> ZEDQA pnw pinned both windows
LOG  : Lua          f:1663> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1683> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:2173> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:2173> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2173> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:2173> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2203> ZEDQA stl DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2653> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:2653> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2653> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2653> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:3316> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=10.0|worst=10
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.27 ms/frame
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.113 ms/frame|0.25 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.028 ms/frame|0.25 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.015 ms/frame|0.25 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.015 ms/frame|0.25 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.012 ms/frame|0.25 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.008 ms/frame|0.25 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.008 ms/frame|0.25 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ISButton update 23x23 d6 vis=true +
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.005 ms/frame|10.00 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.005 ms/frame|0.58 calls/frame|ISButton update 46x23 d4 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.005 ms/frame|0.25 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.003 ms/frame|1.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.003 ms/frame|0.25 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3916> ZEDQA pnow UIE|hud|0.003 ms/frame|0.25 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=25.0|ISUIElement draw calls per frame=1.8|TM calls per frame=7.2
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|LEAN|23.5|ZeD_BeltHUD|drawRect 18.0, drawTextureScaledAspect 3.5, drawText 2.0
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|TM|4.4|MeasureStringX
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:4156> ZEDQA pnow CEN|hud|TM|2.5|getFontHeight
LOG  : Lua          f:4822> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=13.0|worst=14
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=0.72
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.393 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.150 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.070 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.057 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.050 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.045 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.17 calls/frame|ZeD_ItemCard update 455x769 d2
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.50 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:5422> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=108.5|ISUIElement draw calls per frame=3.0|TM calls per frame=25.7
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|LEAN|70.0|ZeD_Panel|drawRect 48.8, drawTextureScaled 8.2, drawTextureScaledAspect 6.8, drawText 6.2
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|LEAN|23.5|ZeD_BeltHUD|drawRect 18.0, drawTextureScaledAspect 3.5, drawText 2.0
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|LEAN|9.5|ZeD_Window|drawRect 7.0, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|TM|16.9|MeasureStringX
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5662> ZEDQA pnow CEN|pair_loot|TM|8.5|getFontHeight
LOG  : Lua          f:5666> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6327> ZEDQA pnow FRAME|card|frames=600|avgMs=8.332|p95=14.0|worst=17
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=0.88
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.400 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.142 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.110 ms/frame|0.25 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.048 ms/frame|0.25 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.045 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.038 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.032 ms/frame|0.50 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.025 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.013 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.008 ms/frame|0.25 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.007 ms/frame|0.25 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.002 ms/frame|0.50 calls/frame|ZeD_Panel render 455x769 d1
LOG  : Lua          f:6927> ZEDQA pnow PROF|card|0.002 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=131.2|ISUIElement draw calls per frame=3.5|TM calls per frame=30.2
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|71.0|ZeD_Panel|drawRect 49.5, drawTextureScaled 8.2, drawTextureScaledAspect 7.2, drawText 6.0
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|23.5|ZeD_BeltHUD|drawRect 18.0, drawTextureScaledAspect 3.5, drawText 2.0
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|20.8|ZeD_ItemCard|drawRect 16.0, drawText 4.8
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|10.2|ZeD_Window|drawRect 7.8, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|4.2|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5, drawText 0.2
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|UIE|1.5|ZeD_Panel|setStencilRect 1.5
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|TM|21.2|MeasureStringX
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:7167> ZEDQA pnow CEN|card|TM|8.8|getFontHeight
LOG  : Lua          f:7830> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.333|p95=15.0|worst=17
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=1.05
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.267 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.185 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.153 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.145 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.115 ms/frame|0.25 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.048 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.047 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.025 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.002 ms/frame|0.17 calls/frame|ISPanel update 724x869 d1
LOG  : Lua          f:8430> ZEDQA pnow PROF|maps|0.002 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=167.0|ISUIElement draw calls per frame=12.0|TM calls per frame=30.9
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|LEAN|128.2|ZeD_Panel|drawRect 103.5, drawTextureScaledAspect 8.5, drawTextureScaled 8.2, drawText 7.8, drawRectBorder 0.2
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|LEAN|23.5|ZeD_BeltHUD|drawRect 18.0, drawTextureScaledAspect 3.5, drawText 2.0
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|LEAN|9.8|ZeD_Window|drawRect 7.2, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|UIE|8.8|ZeD_WorldMap|drawRect 7.2, drawText 0.8, drawRectBorder 0.5, setStencilRect 0.2
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|UIE|1.5|ZeD_Panel|setStencilRect 1.5
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|TM|19.9|MeasureStringX
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8670> ZEDQA pnow CEN|maps|TM|10.8|getFontHeight
LOG  : Lua          f:9333> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.333|p95=15.0|worst=21
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|frames=600|frameMs=8.33|sumPreRender=0.93
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.262 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.158 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.157 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.150 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.045 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.042 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.038 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.035 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.032 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.022 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.017 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.007 ms/frame|0.25 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9933> ZEDQA pnow PROF|craft|0.002 ms/frame|0.50 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=122.2|ISUIElement draw calls per frame=3.8|TM calls per frame=30.2
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|79.0|ZeD_Panel|drawRect 56.0, drawTextureScaled 8.2, drawText 8.0, drawTextureScaledAspect 6.8
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|23.5|ZeD_BeltHUD|drawRect 18.0, drawTextureScaledAspect 3.5, drawText 2.0
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|10.5|ZeD_Window|drawRect 8.0, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|3.8|ZeD_SearchField|drawRect 3.5, drawRectBorder 0.2
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|TM|19.7|MeasureStringX
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:10173> ZEDQA pnow CEN|craft|TM|10.2|getFontHeight
LOG  : Lua          f:10836> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=16.0|worst=17
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|frames=600|frameMs=8.36|sumPreRender=1.11
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.382 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.273 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.145 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.128 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.050 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.035 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.033 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.027 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.025 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.018 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.008 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:11436> ZEDQA pnow PROF|health|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=148.9|ISUIElement draw calls per frame=3.6|TM calls per frame=55.1
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|LEAN|109.5|ZeD_Panel|drawRect 77.0, drawText 15.5, drawTextureScaled 9.4, drawTextureScaledAspect 6.9, drawRectBorder 0.8
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|LEAN|23.9|ZeD_BeltHUD|drawRect 18.3, drawTextureScaledAspect 3.6, drawText 2.0
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|LEAN|9.9|ZeD_Window|drawRect 7.4, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|LEAN|4.1|ZeD_WindowOverlay|drawRect 3.6, drawRectBorder 0.5
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|TM|24.1|MeasureStringX
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|TM|0.3|MeasureStringY
LOG  : Lua          f:11676> ZEDQA pnow CEN|health|TM|30.8|getFontHeight
LOG  : Lua          f:12339> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=16.0|worst=17
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|frames=600|frameMs=8.32|sumPreRender=1.13
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.362 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.287 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.140 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.132 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.058 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.038 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.033 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.025 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.020 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.018 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.007 ms/frame|0.25 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12939> ZEDQA pnow PROF|skills|0.003 ms/frame|0.08 calls/frame|ZeD_SearchField update 527x54 d2
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=152.2|ISUIElement draw calls per frame=3.8|TM calls per frame=45.2
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|109.0|ZeD_Panel|drawRect 74.7, drawText 18.3, drawTextureScaled 8.4, drawTextureScaledAspect 6.9, drawRectBorder 0.8
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|23.9|ZeD_BeltHUD|drawRect 18.3, drawTextureScaledAspect 3.6, drawText 2.0
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|9.9|ZeD_Window|drawRect 7.4, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|4.1|ZeD_WindowOverlay|drawRect 3.6, drawRectBorder 0.5
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|3.8|ZeD_TabFindField|drawRect 3.6, drawRectBorder 0.3
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|TM|27.9|MeasureStringX
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|TM|0.3|MeasureStringY
LOG  : Lua          f:13179> ZEDQA pnow CEN|skills|TM|17.0|getFontHeight
LOG  : Lua          f:13842> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.333|p95=15.0|worst=16
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|frames=600|frameMs=8.32|sumPreRender=1.18
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.383 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.290 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.143 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.130 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.063 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.043 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.038 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.027 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.027 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.010 ms/frame|0.25 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.007 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.005 ms/frame|0.25 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.003 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:14442> ZEDQA pnow PROF|equip|0.002 ms/frame|0.25 calls/frame|ISTextEntryBox render 364x54 d3
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=170.8|ISUIElement draw calls per frame=8.1|TM calls per frame=44.1
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|127.3|ZeD_Panel|drawRect 89.5, drawText 19.1, drawTextureScaled 9.4, drawTextureScaledAspect 8.6, drawRectBorder 0.8
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|23.9|ZeD_BeltHUD|drawRect 18.3, drawTextureScaledAspect 3.6, drawText 2.0
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|10.2|ZeD_Window|drawRect 7.6, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|4.1|ZeD_WindowOverlay|drawRect 3.6, drawRectBorder 0.5
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|3.8|ZeD_TabFindField|drawRect 3.6, drawRectBorder 0.3
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|UIE|6.1|ZeD_Panel|drawTextureScaledUniform 4.3, setStencilRect 1.8
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|TM|24.6|MeasureStringX
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|TM|0.3|MeasureStringY
LOG  : Lua          f:14682> ZEDQA pnow CEN|equip|TM|19.3|getFontHeight
LOG  : Lua          f:14694> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14694> ZEDQA pnow DONE
```
