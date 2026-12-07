# Mac laptop, lightest, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:22, manifest perf292_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 101 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:342> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:342> [ZeD.QA] FPS readout on
LOG  : Lua          f:342> [ZeD.QA] windows reset (R)
LOG  : Lua          f:342> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:342> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:342> ZEDQA pre start
LOG  : Lua          f:342> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:344> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:372 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:372 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:384 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:397 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:400 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
LOG  : Lua          f:641> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:641> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:641> ZEDQA layout pre default
LOG  : Lua          f:641> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:641> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:641> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:641> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:641> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1092> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:1092> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1092> ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1092> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1097> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1602> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:1602> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1602> ZEDQA pnw pinned both windows
LOG  : Lua          f:1602> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1622> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:2082> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:2082> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2082> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:2082> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2112> ZEDQA stl DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2562> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=17 missing=get
LOG  : Lua          f:2562> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2562> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2562> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:3225> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.335|p95=10.0|worst=13
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.19 ms/frame
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.052 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.020 ms/frame|0.08 calls/frame|ISHotbar update 194x82 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.015 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.012 ms/frame|0.17 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.010 ms/frame|0.58 calls/frame|ISButton update 48x36 d1 vis=false 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.005 ms/frame|0.33 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.005 ms/frame|0.33 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.003 ms/frame|0.67 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.003 ms/frame|0.08 calls/frame|MainScreen update 3456x2234 d0 vis=false 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:3825> ZEDQA pnow UIE|hud|0.002 ms/frame|0.17 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=16.7|ISUIElement draw calls per frame=1.2|TM calls per frame=4.8
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|TM|3.0|MeasureStringX
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:4065> ZEDQA pnow CEN|hud|TM|1.7|getFontHeight
LOG  : Lua          f:4733> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=13.0|worst=14
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.32|sumPreRender=0.48
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.250 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.105 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.045 ms/frame|0.33 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.042 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.035 ms/frame|0.33 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.67 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=72.3|ISUIElement draw calls per frame=2.0|TM calls per frame=17.2
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|46.7|ZeD_Panel|drawRect 32.5, drawTextureScaled 5.5, drawTextureScaledAspect 4.5, drawText 4.2
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|6.3|ZeD_Window|drawRect 4.7, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|0.8|ZeD_Panel|setStencilRect 0.8
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|11.3|MeasureStringX
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|5.7|getFontHeight
LOG  : Lua          f:5577> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6238> ZEDQA pnow FRAME|card|frames=600|avgMs=8.338|p95=13.0|worst=16
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|frames=600|frameMs=8.32|sumPreRender=0.59
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.282 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.097 ms/frame|0.17 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.068 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.035 ms/frame|0.17 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.033 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.025 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.022 ms/frame|0.33 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.013 ms/frame|0.33 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.010 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.003 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.002 ms/frame|0.17 calls/frame|ISPanel update 724x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.000 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=87.5|ISUIElement draw calls per frame=2.3|TM calls per frame=20.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|47.3|ZeD_Panel|drawRect 33.0, drawTextureScaled 5.5, drawTextureScaledAspect 4.8, drawText 4.0
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|13.8|ZeD_ItemCard|drawRect 10.7, drawText 3.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|6.8|ZeD_Window|drawRect 5.2, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|2.8|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3, drawText 0.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|14.2|MeasureStringX
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|5.8|getFontHeight
LOG  : Lua          f:7741> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.332|p95=14.0|worst=15
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=0.70
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.172 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.130 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.105 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.092 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.065 ms/frame|0.17 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.043 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.033 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.015 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.002 ms/frame|0.17 calls/frame|ISPanel update 724x869 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.002 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=111.3|ISUIElement draw calls per frame=8.0|TM calls per frame=20.7
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|85.5|ZeD_Panel|drawRect 69.0, drawTextureScaledAspect 5.7, drawTextureScaled 5.5, drawText 5.2, drawRectBorder 0.2
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|5.8|ZeD_WorldMap|drawRect 4.8, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|13.3|MeasureStringX
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|7.2|getFontHeight
LOG  : Lua          f:9244> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.333|p95=15.0|worst=21
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|frames=600|frameMs=8.32|sumPreRender=0.62
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.173 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.130 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.112 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.093 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.050 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.025 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.022 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.018 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.013 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.005 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.005 ms/frame|0.33 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=81.5|ISUIElement draw calls per frame=2.5|TM calls per frame=20.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|52.7|ZeD_Panel|drawRect 37.3, drawTextureScaled 5.5, drawText 5.3, drawTextureScaledAspect 4.5
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|7.0|ZeD_Window|drawRect 5.3, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|2.5|ZeD_SearchField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|13.2|MeasureStringX
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|6.8|getFontHeight
LOG  : Lua          f:10747> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=16.0|worst=17
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|frames=600|frameMs=8.33|sumPreRender=0.72
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.252 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.182 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.093 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.088 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.032 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.023 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.015 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.013 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.003 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.003 ms/frame|0.33 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.002 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=97.7|ISUIElement draw calls per frame=2.3|TM calls per frame=36.2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|71.8|ZeD_Panel|drawRect 50.5, drawText 10.2, drawTextureScaled 6.2, drawTextureScaledAspect 4.5, drawRectBorder 0.5
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|15.8|MeasureStringX
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|20.2|getFontHeight
LOG  : Lua          f:12250> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=15.0|worst=19
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|frames=600|frameMs=8.32|sumPreRender=0.76
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.235 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.185 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.100 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.078 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.043 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.022 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.010 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.002 ms/frame|0.25 calls/frame|ZeD_Panel update 0x769 d1
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=99.8|ISUIElement draw calls per frame=2.5|TM calls per frame=29.7
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|71.5|ZeD_Panel|drawRect 49.0, drawText 12.0, drawTextureScaled 5.5, drawTextureScaledAspect 4.5, drawRectBorder 0.5
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|2.5|ZeD_TabFindField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|18.3|MeasureStringX
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|11.2|getFontHeight
LOG  : Lua          f:13753> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.333|p95=15.0|worst=16
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|frames=600|frameMs=8.33|sumPreRender=0.77
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.257 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.183 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.105 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.082 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.045 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.025 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.013 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.007 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.005 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.003 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.003 ms/frame|0.17 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=112.0|ISUIElement draw calls per frame=5.3|TM calls per frame=29.0
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|83.5|ZeD_Panel|drawRect 58.7, drawText 12.5, drawTextureScaled 6.2, drawTextureScaledAspect 5.7, drawRectBorder 0.5
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|6.7|ZeD_Window|drawRect 5.0, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|2.5|ZeD_TabFindField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|4.0|ZeD_Panel|drawTextureScaledUniform 2.8, setStencilRect 1.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|16.2|MeasureStringX
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|12.7|getFontHeight
LOG  : Lua          f:14605> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14605> ZEDQA pnow DONE
```
