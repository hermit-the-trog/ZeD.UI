# Mac laptop, off, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:05, manifest perf292_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 101 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:522> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:522> [ZeD.QA] FPS readout on
LOG  : Lua          f:522> [ZeD.QA] windows reset (R)
LOG  : Lua          f:522> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:522> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:522> ZEDQA pre start
LOG  : Lua          f:522> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:523> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:533 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:533 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:545 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:562 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:564 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:568 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:821> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:821> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:821> ZEDQA layout pre default
LOG  : Lua          f:821> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:821> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:821> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:821> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:821> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1272> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:1272> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1272> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1272> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1277> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1782> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:1782> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1782> ZEDQA pnw pinned both windows
LOG  : Lua          f:1782> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1802> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:2262> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:2262> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2262> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:2262> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2292> ZEDQA stl DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2742> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:2742> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2742> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2742> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:3405> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=11.0|worst=12
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.46 ms/frame
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.193 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.035 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.032 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.023 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISHotbar update 194x82 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.008 ms/frame|2.01 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.003 ms/frame|0.50 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow UIE|hud|0.003 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=50.4|ISUIElement draw calls per frame=3.5|TM calls per frame=14.3
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|LEAN|47.4|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|TM|8.7|MeasureStringX
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:4245> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:4910> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=13.0|worst=20
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=1.44
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.782 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.277 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.147 ms/frame|1.00 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.123 ms/frame|1.00 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.097 ms/frame|2.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.063 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.00 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.00 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5510> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=218.8|ISUIElement draw calls per frame=6.1|TM calls per frame=51.6
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|LEAN|141.2|ZeD_Panel|drawRect 98.3, drawTextureScaled 16.6, drawTextureScaledAspect 13.6, drawText 12.6
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|LEAN|47.4|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|LEAN|19.2|ZeD_Window|drawRect 14.1, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|LEAN|8.1|ZeD_WindowOverlay|drawRect 7.1, drawRectBorder 1.0
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|UIE|2.5|ZeD_Panel|setStencilRect 2.5
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|TM|33.9|MeasureStringX
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
LOG  : Lua          f:5750> ZEDQA pnow CEN|pair_loot|TM|17.1|getFontHeight
LOG  : Lua          f:5754> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6415> ZEDQA pnow FRAME|card|frames=600|avgMs=8.332|p95=15.0|worst=17
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=1.74
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.762 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.320 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.222 ms/frame|0.50 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.092 ms/frame|0.50 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.080 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.075 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.072 ms/frame|1.00 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.055 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.037 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.008 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.007 ms/frame|0.50 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:7015> ZEDQA pnow PROF|card|0.005 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=262.5|ISUIElement draw calls per frame=7.0|TM calls per frame=60.2
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|142.0|ZeD_Panel|drawRect 99.0, drawTextureScaled 16.5, drawTextureScaledAspect 14.5, drawText 12.0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|47.0|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|41.5|ZeD_ItemCard|drawRect 32.0, drawText 9.5
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|20.5|ZeD_Window|drawRect 15.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|8.5|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0, drawText 0.5
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|TM|42.2|MeasureStringX
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
LOG  : Lua          f:7255> ZEDQA pnow CEN|card|TM|17.5|getFontHeight
LOG  : Lua          f:7918> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.360|p95=16.0|worst=21
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=1.99
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.512 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.345 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.290 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.287 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.197 ms/frame|0.50 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.093 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.075 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.068 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.062 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.048 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.003 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.003 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8518> ZEDQA pnow PROF|maps|0.003 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=334.0|ISUIElement draw calls per frame=24.0|TM calls per frame=61.7
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|LEAN|256.5|ZeD_Panel|drawRect 207.0, drawTextureScaledAspect 17.0, drawTextureScaled 16.5, drawText 15.5, drawRectBorder 0.5
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|LEAN|47.0|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|LEAN|19.5|ZeD_Window|drawRect 14.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|UIE|17.5|ZeD_WorldMap|drawRect 14.5, drawText 1.5, drawRectBorder 1.0, setStencilRect 0.5
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|TM|39.7|MeasureStringX
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|TM|0.5|MeasureStringY
LOG  : Lua          f:8758> ZEDQA pnow CEN|maps|TM|21.5|getFontHeight
LOG  : Lua          f:9421> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.333|p95=14.0|worst=20
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|frames=600|frameMs=8.33|sumPreRender=1.74
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.520 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.280 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.265 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.260 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.078 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.072 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.072 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.068 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.065 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.023 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10021> ZEDQA pnow PROF|craft|0.007 ms/frame|0.50 calls/frame|ZeD_SearchField prerender 527x54 d2
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=244.5|ISUIElement draw calls per frame=7.5|TM calls per frame=60.2
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|158.0|ZeD_Panel|drawRect 112.0, drawTextureScaled 16.5, drawText 16.0, drawTextureScaledAspect 13.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|47.0|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|21.0|ZeD_Window|drawRect 16.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|7.5|ZeD_SearchField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|TM|39.2|MeasureStringX
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
LOG  : Lua          f:10261> ZEDQA pnow CEN|craft|TM|20.5|getFontHeight
LOG  : Lua          f:10924> ZEDQA pnow FRAME|health|frames=600|avgMs=8.365|p95=16.0|worst=25
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|frames=600|frameMs=8.33|sumPreRender=2.12
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.738 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.517 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.273 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.218 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.100 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.078 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.062 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.058 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.048 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.012 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.002 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:11524> ZEDQA pnow PROF|health|0.002 ms/frame|1.50 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=293.0|ISUIElement draw calls per frame=7.0|TM calls per frame=108.2
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|LEAN|215.5|ZeD_Panel|drawRect 151.5, drawText 30.5, drawTextureScaled 18.5, drawTextureScaledAspect 13.5, drawRectBorder 1.5
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|LEAN|47.0|ZeD_BeltHUD|drawRect 36.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|LEAN|19.5|ZeD_Window|drawRect 14.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|LEAN|8.0|ZeD_WindowOverlay|drawRect 7.0, drawRectBorder 1.0
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|TM|47.2|MeasureStringX
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|TM|0.5|MeasureStringY
LOG  : Lua          f:11764> ZEDQA pnow CEN|health|TM|60.5|getFontHeight
LOG  : Lua          f:12427> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=15.0|worst=16
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|frames=600|frameMs=8.33|sumPreRender=2.21
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.735 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.550 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.262 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.253 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.095 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.080 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.073 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.055 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.037 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.025 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.025 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.013 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.013 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13027> ZEDQA pnow PROF|skills|0.010 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=302.0|ISUIElement draw calls per frame=7.6|TM calls per frame=89.4
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|216.3|ZeD_Panel|drawRect 148.2, drawText 36.3, drawTextureScaled 16.6, drawTextureScaledAspect 13.6, drawRectBorder 1.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|47.4|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|19.7|ZeD_Window|drawRect 14.6, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|8.1|ZeD_WindowOverlay|drawRect 7.1, drawRectBorder 1.0
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|7.6|ZeD_TabFindField|drawRect 7.1, drawRectBorder 0.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|TM|55.1|MeasureStringX
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|TM|0.5|MeasureStringY
LOG  : Lua          f:13267> ZEDQA pnow CEN|skills|TM|33.8|getFontHeight
LOG  : Lua          f:13930> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.332|p95=16.0|worst=17
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|frames=600|frameMs=8.33|sumPreRender=2.27
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.810 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.528 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.298 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.217 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.100 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.072 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.068 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.063 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.053 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.015 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.015 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.010 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:14530> ZEDQA pnow PROF|equip|0.008 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=338.8|ISUIElement draw calls per frame=16.1|TM calls per frame=87.4
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|252.6|ZeD_Panel|drawRect 177.5, drawText 37.8, drawTextureScaled 18.7, drawTextureScaledAspect 17.1, drawRectBorder 1.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|47.4|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|20.2|ZeD_Window|drawRect 15.1, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|8.1|ZeD_WindowOverlay|drawRect 7.1, drawRectBorder 1.0
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|7.6|ZeD_TabFindField|drawRect 7.1, drawRectBorder 0.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|UIE|12.1|ZeD_Panel|drawTextureScaledUniform 8.6, setStencilRect 3.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|TM|48.6|MeasureStringX
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|TM|0.5|MeasureStringY
LOG  : Lua          f:14770> ZEDQA pnow CEN|equip|TM|38.3|getFontHeight
LOG  : Lua          f:14782> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14782> ZEDQA pnow DONE
```
