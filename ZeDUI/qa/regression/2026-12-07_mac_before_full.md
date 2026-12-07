# Mac laptop, before, full style (v1.0.22)

zedqa_run_mac.py, started 2026-12-07 11:57, manifest perf292_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | perf_now.lua | pnow | PASS | 101 |
| 5 | suite_perf.lua | perf | PASS | 23 |
| 6 | perf_micro.lua | pmic | PASS | 41 |
| 7 | perf_fnprof_now.lua | pfn | PASS | 24 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:344> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:344> [ZeD.QA] FPS readout on
LOG  : Lua          f:344> [ZeD.QA] windows reset (R)
LOG  : Lua          f:344> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:344> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:344> ZEDQA pre start
LOG  : Lua          f:344> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:345> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:364 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:364 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:377 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:391 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:391 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:428 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:643> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:643> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:643> ZEDQA layout pre default
LOG  : Lua          f:643> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:643> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:643> ZEDQA pre ZeD version=1.0.22 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:643> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:643> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1124> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:1124> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1124> ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1124> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1129> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1604> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:1604> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1604> ZEDQA pnw pinned both windows
LOG  : Lua          f:1604> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1624> ZEDQA pnw DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2084> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:2084> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2084> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2084> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2747> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=10.0|worst=11
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=819|sum=0.53 ms/frame
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.220 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.045 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.045 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.040 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.015 ms/frame|9.67 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.008 ms/frame|2.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.005 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3347> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=44.5|ISUIElement draw calls per frame=4.5|TM calls per frame=14.2
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|TM|8.7|MeasureStringX
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3587> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:4251> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.335|p95=12.0|worst=14
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.32|sumPreRender=1.31
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.645 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.265 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.172 ms/frame|1.00 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.137 ms/frame|1.00 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.075 ms/frame|2.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.038 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.00 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4851> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=240.5|ISUIElement draw calls per frame=7.0|TM calls per frame=48.2
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|LEAN|107.0|ZeD_Panel|drawRect 64.5, drawTextureScaled 16.5, drawTextureScaledAspect 13.5, drawText 12.5
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|LEAN|45.0|ZeD_Window|drawRect 40.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|UIE|2.5|ZeD_Panel|setStencilRect 2.5
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|TM|30.7|MeasureStringX
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
LOG  : Lua          f:5091> ZEDQA pnow CEN|pair_loot|TM|17.0|getFontHeight
LOG  : Lua          f:5095> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5756> ZEDQA pnow FRAME|card|frames=600|avgMs=8.360|p95=14.0|worst=21
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=1.69
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.698 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.290 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.247 ms/frame|0.50 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.103 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.085 ms/frame|0.50 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.083 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.068 ms/frame|1.00 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.062 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.027 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.012 ms/frame|0.50 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.005 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6356> ZEDQA pnow PROF|card|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=287.9|ISUIElement draw calls per frame=8.1|TM calls per frame=57.6
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|109.9|ZeD_Panel|drawRect 66.6, drawTextureScaled 16.6, drawTextureScaledAspect 14.6, drawText 12.1
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|46.9|ZeD_Window|drawRect 41.8, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|44.9|ZeD_WindowOverlay|drawRect 43.4, drawRectBorder 1.0, drawText 0.5
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|41.8|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.6, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|41.3|ZeD_ItemCard|drawRect 30.2, drawText 9.6, drawTextureScaledAspect 1.5
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|TM|39.5|MeasureStringX
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
LOG  : Lua          f:6596> ZEDQA pnow CEN|card|TM|17.6|getFontHeight
LOG  : Lua          f:7259> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.337|p95=16.0|worst=23
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|frames=600|frameMs=8.35|sumPreRender=2.01
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.482 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.337 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.295 ms/frame|0.50 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.262 ms/frame|2.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.252 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.100 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.077 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.070 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.055 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.050 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.010 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.005 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7859> ZEDQA pnow PROF|maps|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=330.5|ISUIElement draw calls per frame=25.0|TM calls per frame=58.7
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|LEAN|196.5|ZeD_Panel|drawRect 147.0, drawTextureScaledAspect 17.0, drawTextureScaled 16.5, drawText 15.5, drawRectBorder 0.5
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|LEAN|45.5|ZeD_Window|drawRect 40.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|UIE|17.5|ZeD_WorldMap|drawRect 14.5, drawText 1.5, drawRectBorder 1.0, setStencilRect 0.5
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|TM|36.7|MeasureStringX
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|TM|0.5|MeasureStringY
LOG  : Lua          f:8099> ZEDQA pnow CEN|maps|TM|21.5|getFontHeight
LOG  : Lua          f:8762> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.335|p95=14.0|worst=19
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|frames=600|frameMs=8.33|sumPreRender=1.64
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.453 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.275 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.270 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.235 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.097 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.077 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.072 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.067 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.043 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.023 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.012 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.008 ms/frame|0.50 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9362> ZEDQA pnow PROF|craft|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=265.0|ISUIElement draw calls per frame=8.5|TM calls per frame=57.2
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|122.0|ZeD_Panel|drawRect 76.0, drawTextureScaled 16.5, drawText 16.0, drawTextureScaledAspect 13.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|47.0|ZeD_Window|drawRect 42.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|7.5|ZeD_SearchField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|TM|36.2|MeasureStringX
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
LOG  : Lua          f:9602> ZEDQA pnow CEN|craft|TM|20.5|getFontHeight
LOG  : Lua          f:10265> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=16.0|worst=18
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|frames=600|frameMs=8.33|sumPreRender=2.03
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.672 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.483 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.257 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.207 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.112 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.087 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.075 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.073 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.037 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.003 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.003 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.003 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10865> ZEDQA pnow PROF|health|0.003 ms/frame|1.00 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=308.0|ISUIElement draw calls per frame=8.0|TM calls per frame=105.2
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|LEAN|174.0|ZeD_Panel|drawRect 110.0, drawText 30.5, drawTextureScaled 18.5, drawTextureScaledAspect 13.5, drawRectBorder 1.5
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|LEAN|45.5|ZeD_Window|drawRect 40.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|TM|44.2|MeasureStringX
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|TM|0.5|MeasureStringY
LOG  : Lua          f:11105> ZEDQA pnow CEN|health|TM|60.5|getFontHeight
LOG  : Lua          f:11768> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=15.0|worst=17
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|frames=600|frameMs=8.32|sumPreRender=2.10
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.683 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.480 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.290 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.200 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.093 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.078 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.070 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.063 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.050 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.032 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.030 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.022 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.015 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12368> ZEDQA pnow PROF|skills|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=323.0|ISUIElement draw calls per frame=8.5|TM calls per frame=85.7
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|181.5|ZeD_Panel|drawRect 114.0, drawText 36.0, drawTextureScaled 16.5, drawTextureScaledAspect 13.5, drawRectBorder 1.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|45.5|ZeD_Window|drawRect 40.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|7.5|ZeD_TabFindField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|TM|51.7|MeasureStringX
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|TM|0.5|MeasureStringY
LOG  : Lua          f:12608> ZEDQA pnow CEN|skills|TM|33.5|getFontHeight
LOG  : Lua          f:13271> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.332|p95=15.0|worst=16
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|frames=600|frameMs=8.33|sumPreRender=2.18
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.807 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.485 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.252 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.233 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.108 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.070 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.068 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.058 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.043 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.037 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.012 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.010 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.007 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13871> ZEDQA pnow PROF|equip|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=346.0|ISUIElement draw calls per frame=17.0|TM calls per frame=83.7
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|204.0|ZeD_Panel|drawRect 129.5, drawText 37.5, drawTextureScaled 18.5, drawTextureScaledAspect 17.0, drawRectBorder 1.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|46.0|ZeD_Window|drawRect 41.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|41.5|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.5, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|7.5|ZeD_TabFindField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|UIE|12.0|ZeD_Panel|drawTextureScaledUniform 8.5, setStencilRect 3.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|TM|45.2|MeasureStringX
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|TM|0.5|MeasureStringY
LOG  : Lua          f:14111> ZEDQA pnow CEN|equip|TM|38.0|getFontHeight
LOG  : Lua          f:14123> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14123> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14624> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:14624> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14624> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:14834> ZEDQA perf char loot        avg=8.33ms/tick max=10ms
LOG  : Lua          f:15044> ZEDQA perf char equip       avg=8.33ms/tick max=11ms
LOG  : Lua          f:15254> ZEDQA perf char health      avg=8.33ms/tick max=10ms
LOG  : Lua          f:15464> ZEDQA perf char thermal     avg=8.33ms/tick max=11ms
LOG  : Lua          f:15674> ZEDQA perf char identity    avg=8.34ms/tick max=10ms
LOG  : Lua          f:15884> ZEDQA perf char journal     avg=8.33ms/tick max=12ms
LOG  : Lua          f:16094> ZEDQA perf char skills      avg=8.33ms/tick max=10ms
LOG  : Lua          f:16304> ZEDQA perf world craft      avg=8.43ms/tick max=18ms
LOG  : Lua          f:16514> ZEDQA perf world build      avg=8.33ms/tick max=10ms
LOG  : Lua          f:16724> ZEDQA perf world maps       avg=8.33ms/tick max=13ms
LOG  : Lua          f:16934> ZEDQA perf world forage     avg=8.34ms/tick max=11ms
LOG  : Lua          f:17144> ZEDQA perf world animals    avg=8.33ms/tick max=10ms
LOG  : Lua          f:17354> ZEDQA perf world loot       avg=8.33ms/tick max=10ms
LOG  : Lua          f:17354> ZEDQA perf world craft build: 3 elements, 0.00 ms per build
LOG  : Lua          f:17354> ZEDQA perf done
```

## perf_micro.lua (pmic, PASS)

```
LOG  : Lua          f:17804> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:17804> [ZeD.QA] windows reset (R)
LOG  : Lua          f:17804> ZEDQA pmic start 20 tests, 400 calls x 120 frames
LOG  : Lua          f:17804> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:18044> ZEDQA pmic MIC|rect wrapper|0.85 us per call
LOG  : Lua          f:18284> ZEDQA pmic MIC|rect java|0.42 us per call
LOG  : Lua          f:18524> ZEDQA pmic MIC|rect java cached|0.17 us per call
LOG  : Lua          f:18764> ZEDQA pmic MIC|text wrapper|3.38 us per call
LOG  : Lua          f:19004> ZEDQA pmic MIC|text java|0.38 us per call
LOG  : Lua          f:19244> ZEDQA pmic MIC|tex aspect wrapper|1.54 us per call
LOG  : Lua          f:19484> ZEDQA pmic MIC|tex aspect java|0.27 us per call
LOG  : Lua          f:19724> ZEDQA pmic MIC|measure TM|0.85 us per call
LOG  : Lua          f:19964> ZEDQA pmic MIC|text lean (ZeD classes)|1.46 us per call
LOG  : Lua          f:20204> ZEDQA pmic MIC|text lean, 16 letters|1.83 us per call
LOG  : Lua          f:20444> ZEDQA pmic MIC|rect lean (ZeD classes)|0.81 us per call
LOG  : Lua          f:20684> ZEDQA pmic MIC|Text.zoomOf|0.81 us per call
LOG  : Lua          f:20924> ZEDQA pmic MIC|Text.scriptSwap|0.92 us per call
LOG  : Lua          f:21164> ZEDQA pmic MIC|Text.width|3.33 us per call
LOG  : Lua          f:21403> ZEDQA pmic MIC|T.px|0.25 us per call
LOG  : Lua          f:21643> ZEDQA pmic MIC|ZeD.tr|1.21 us per call
LOG  : Lua          f:21883> ZEDQA pmic MIC|Safe.on|0.27 us per call
LOG  : Lua          f:22123> ZEDQA pmic MIC|Safe.guard of an empty function|0.46 us per call
LOG  : Lua          f:22363> ZEDQA pmic MIC|pcall of a new closure|0.17 us per call
LOG  : Lua          f:22603> ZEDQA pmic MIC|empty loop|0.02 us per call
LOG  : Lua          f:22603> ZEDQA pmic DONE
```

## perf_fnprof_now.lua (pfn, PASS)

```
LOG  : Lua          f:23084> [ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:23084> [ZeD.QA] windows reset (R)
LOG  : Lua          f:23084> ZEDQA pfn start
LOG  : Lua          f:23084> [ZeD.QA] run #7 ok=true
LOG  : Lua          f:23118> ZEDQA pfn wrapped 1349 functions
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|frames=600
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|2.378 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.877 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.377 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.285 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.220 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.212 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.162 ms/frame|134.5 calls/frame|Panel.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.155 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.152 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.137 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.135 ms/frame|206.9 calls/frame|T.px
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.135 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.135 ms/frame|3.5 calls/frame|M.drawIconButton
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.115 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.113 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.107 ms/frame|11.0 calls/frame|Panel.drawRectBorder
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.103 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.093 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.070 ms/frame|5.0 calls/frame|Surface.fill
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.065 ms/frame|8.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.063 ms/frame|52.0 calls/frame|Window.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.057 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.055 ms/frame|2.0 calls/frame|M.drawButton
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.055 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.055 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.053 ms/frame|5.5 calls/frame|A.borderRounded
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.047 ms/frame|7.0 calls/frame|TP.colorSet
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.045 ms/frame|16.5 calls/frame|Panel.drawText
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|1.0 calls/frame|M.drawBand
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|15.7 calls/frame|ZeD.tr
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|0.4 calls/frame|Window._autoCollapse
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|30.7 calls/frame|TM.MeasureStringX
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|21.5 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|2.0 calls/frame|BeltHUD.wanted
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|1.0 calls/frame|A.surfaceFill
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|1.0 calls/frame|Window.drawPinBox
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|2.0 calls/frame|TP.drawLitPanel
LOG  : Lua          f:23818> ZEDQA pfn FPROF|pair_loot|0.027 ms/frame|15.3 calls/frame|Safe.on
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|206.9 calls/frame|0.135 ms/frame|T.px
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|134.5 calls/frame|0.162 ms/frame|Panel.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|52.0 calls/frame|0.063 ms/frame|Window.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|47.5 calls/frame|0.055 ms/frame|Overlay.drawRect
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|30.7 calls/frame|0.035 ms/frame|TM.MeasureStringX
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|27.2 calls/frame|0.012 ms/frame|Safe.pieceOff
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|23.0 calls/frame|0.013 ms/frame|Panel.addHitZone
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|21.5 calls/frame|0.030 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|20.5 calls/frame|0.022 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|19.1 calls/frame|0.015 ms/frame|Window.titleBarHeight
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|18.5 calls/frame|0.010 ms/frame|IR.modelGen
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|17.0 calls/frame|0.008 ms/frame|TM.getFontHeight
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|16.5 calls/frame|0.045 ms/frame|Panel.drawText
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|15.7 calls/frame|0.040 ms/frame|ZeD.tr
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|15.3 calls/frame|0.027 ms/frame|Safe.on
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|13.7 calls/frame|0.010 ms/frame|ZeD.windowsFor
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|11.0 calls/frame|0.107 ms/frame|Panel.drawRectBorder
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|11.0 calls/frame|0.013 ms/frame|T.line
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|11.0 calls/frame|0.012 ms/frame|Focus.liveZone
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|10.1 calls/frame|0.010 ms/frame|Settings.lite
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|9.5 calls/frame|0.007 ms/frame|Scale.root
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|9.0 calls/frame|0.007 ms/frame|Det.getMode
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|2.378 ms/frame|Safe.guard
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|0.022 ms/frame|M.lite
LOG  : Lua          f:23818> ZEDQA pfn FCALLS|pair_loot|8.0 calls/frame|0.005 ms/frame|Surface.windowOf
LOG  : Lua          f:23828> ZEDQA pfn card opened true
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|frames=600
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|2.448 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.903 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.417 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.388 ms/frame|0.5 calls/frame|ItemCard.renderBody
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.245 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.218 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.183 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.175 ms/frame|136.0 calls/frame|Panel.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.162 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.155 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.152 ms/frame|250.4 calls/frame|T.px
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.127 ms/frame|4.5 calls/frame|M.drawIconButton
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.123 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.118 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.118 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.117 ms/frame|11.0 calls/frame|Panel.drawRectBorder
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.112 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.107 ms/frame|0.5 calls/frame|M.drawCardBackBar
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.098 ms/frame|6.0 calls/frame|Surface.fill
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.095 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.093 ms/frame|7.5 calls/frame|A.borderRounded
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.092 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.078 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.073 ms/frame|2.5 calls/frame|M.drawButton
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.067 ms/frame|2.5 calls/frame|M.drawFactsRow
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.062 ms/frame|0.5 calls/frame|M.drawCardFlagStrip
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.062 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.060 ms/frame|16.0 calls/frame|Panel.drawText
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.055 ms/frame|39.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.055 ms/frame|53.5 calls/frame|Window.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.047 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.043 ms/frame|10.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.038 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.038 ms/frame|1.0 calls/frame|M.drawBand
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.038 ms/frame|20.6 calls/frame|ZeD.tr
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.033 ms/frame|6.5 calls/frame|A.drawDividerH
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.033 ms/frame|1.5 calls/frame|A.surfaceFill
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.033 ms/frame|20.5 calls/frame|Panel.drawTextureScaled
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.033 ms/frame|2.0 calls/frame|TP.drawLitPanel
LOG  : Lua          f:24518> ZEDQA pfn FPROF|card|0.033 ms/frame|7.0 calls/frame|TP.colorSet
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|250.4 calls/frame|0.152 ms/frame|T.px
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|136.0 calls/frame|0.175 ms/frame|Panel.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|53.5 calls/frame|0.055 ms/frame|Window.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|47.5 calls/frame|0.062 ms/frame|Overlay.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|39.2 calls/frame|0.055 ms/frame|TM.MeasureStringX
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|30.0 calls/frame|0.030 ms/frame|ItemCard.drawRect
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|27.2 calls/frame|0.008 ms/frame|Safe.pieceOff
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|23.0 calls/frame|0.032 ms/frame|Panel.addHitZone
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|22.5 calls/frame|0.020 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|20.6 calls/frame|0.038 ms/frame|ZeD.tr
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|20.5 calls/frame|0.033 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|19.6 calls/frame|0.017 ms/frame|Window.titleBarHeight
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|18.5 calls/frame|0.005 ms/frame|IR.modelGen
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|17.5 calls/frame|0.018 ms/frame|TM.getFontHeight
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|16.0 calls/frame|0.060 ms/frame|Panel.drawText
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|15.3 calls/frame|0.027 ms/frame|Safe.on
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|13.7 calls/frame|0.007 ms/frame|ZeD.windowsFor
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|13.5 calls/frame|0.012 ms/frame|T.line
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|12.1 calls/frame|0.012 ms/frame|Settings.lite
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|11.0 calls/frame|0.117 ms/frame|Panel.drawRectBorder
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|11.0 calls/frame|0.007 ms/frame|Focus.liveZone
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|10.5 calls/frame|0.010 ms/frame|Text.measureEpoch
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.012 ms/frame|ZeD.btnCase
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.022 ms/frame|M.lite
LOG  : Lua          f:24518> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.043 ms/frame|A.drawPxIcon
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|frames=600
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|2.902 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.952 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.398 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.265 ms/frame|0.5 calls/frame|MapsSurvey.drawMap
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.238 ms/frame|229.0 calls/frame|Panel.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.233 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.233 ms/frame|8.0 calls/frame|M.drawIconButton
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.217 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.168 ms/frame|249.9 calls/frame|T.px
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.165 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.153 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.142 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.140 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.118 ms/frame|11.5 calls/frame|Panel.drawRectBorder
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.107 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.107 ms/frame|10.0 calls/frame|A.borderRounded
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.103 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.102 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.093 ms/frame|5.5 calls/frame|Surface.fill
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.092 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.082 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.080 ms/frame|1.5 calls/frame|A.drawRadio
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.080 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.070 ms/frame|8.5 calls/frame|A.drawPxIcon
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.065 ms/frame|2.0 calls/frame|M.drawButton
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.063 ms/frame|19.5 calls/frame|Panel.drawText
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.050 ms/frame|52.5 calls/frame|Window.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.050 ms/frame|10.0 calls/frame|A.mouseIn
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.047 ms/frame|1.5 calls/frame|M.drawBand
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.045 ms/frame|25.7 calls/frame|ZeD.tr
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.043 ms/frame|7.0 calls/frame|A.drawDividerH
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.042 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.038 ms/frame|21.5 calls/frame|TM.getFontHeight
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.038 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.037 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.033 ms/frame|36.7 calls/frame|TM.MeasureStringX
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.032 ms/frame|1.0 calls/frame|Surface.drawBody
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.032 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.030 ms/frame|3.5 calls/frame|A.drawTextRight
LOG  : Lua          f:25218> ZEDQA pfn FPROF|maps|0.030 ms/frame|1.0 calls/frame|IR.headFit
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|249.9 calls/frame|0.168 ms/frame|T.px
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|229.0 calls/frame|0.238 ms/frame|Panel.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|52.5 calls/frame|0.050 ms/frame|Window.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|47.5 calls/frame|0.038 ms/frame|Overlay.drawRect
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|36.7 calls/frame|0.033 ms/frame|TM.MeasureStringX
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|27.2 calls/frame|0.017 ms/frame|Safe.pieceOff
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|25.7 calls/frame|0.045 ms/frame|ZeD.tr
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|25.0 calls/frame|0.028 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|23.0 calls/frame|0.027 ms/frame|Panel.addHitZone
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|21.5 calls/frame|0.038 ms/frame|TM.getFontHeight
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|20.5 calls/frame|0.018 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|19.5 calls/frame|0.063 ms/frame|Panel.drawText
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|19.4 calls/frame|0.015 ms/frame|Window.titleBarHeight
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|18.5 calls/frame|0.007 ms/frame|IR.modelGen
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|15.3 calls/frame|0.028 ms/frame|Safe.on
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|14.6 calls/frame|0.020 ms/frame|Settings.lite
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|14.0 calls/frame|0.023 ms/frame|T.line
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|13.7 calls/frame|0.010 ms/frame|ZeD.windowsFor
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|13.0 calls/frame|0.028 ms/frame|M.lite
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|12.5 calls/frame|0.010 ms/frame|Focus.liveZone
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|12.0 calls/frame|0.012 ms/frame|Focus.cuesVisible
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|11.5 calls/frame|0.118 ms/frame|Panel.drawRectBorder
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|11.0 calls/frame|0.010 ms/frame|Scale.root
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.050 ms/frame|A.mouseIn
LOG  : Lua          f:25218> ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.107 ms/frame|A.borderRounded
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|frames=600
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|2.765 ms/frame|8.5 calls/frame|Safe.guard
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.863 ms/frame|1.0 calls/frame|IR.renderItemList
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.395 ms/frame|0.5 calls/frame|BeltHUD._prerender
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.273 ms/frame|1.0 calls/frame|Window._drawFrame
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.227 ms/frame|0.5 calls/frame|Craft.render
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.222 ms/frame|1.0 calls/frame|Window._drawTop
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.207 ms/frame|161.0 calls/frame|Panel.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.197 ms/frame|1.0 calls/frame|Window._drawTitleBar
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.140 ms/frame|1.0 calls/frame|Window._drawHelpLine
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.128 ms/frame|2.5 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.128 ms/frame|3.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.127 ms/frame|7.0 calls/frame|TP.drawTab
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.122 ms/frame|234.4 calls/frame|T.px
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.122 ms/frame|1.0 calls/frame|CT.draw
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.115 ms/frame|3.5 calls/frame|M.drawIconButton
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.115 ms/frame|11.0 calls/frame|Panel.drawRectBorder
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.110 ms/frame|0.5 calls/frame|Craft.renderBand
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.108 ms/frame|1.0 calls/frame|A.drawGrowBox
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.108 ms/frame|7.0 calls/frame|TP.drawIcon
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.102 ms/frame|6.0 calls/frame|Surface.fill
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.092 ms/frame|1.0 calls/frame|A.drawResizeRidges
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.073 ms/frame|54.0 calls/frame|Window.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.072 ms/frame|8.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.070 ms/frame|6.0 calls/frame|A.borderRounded
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.068 ms/frame|2.5 calls/frame|M.drawButton
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.062 ms/frame|1.0 calls/frame|CT.layout
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.058 ms/frame|0.5 calls/frame|Craft.renderStaticHeader
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.057 ms/frame|20.0 calls/frame|Panel.drawText
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.052 ms/frame|1.5 calls/frame|M.drawBand
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.050 ms/frame|2.0 calls/frame|A.drawTriangleDown
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.048 ms/frame|1.4 calls/frame|Window._watchBoxes
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.047 ms/frame|1.0 calls/frame|A.drawCloseBox
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.045 ms/frame|23.2 calls/frame|ZeD.tr
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.043 ms/frame|1.0 calls/frame|M.drawPopupMenu
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.043 ms/frame|0.5 calls/frame|Stations.drawSelect
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.042 ms/frame|0.5 calls/frame|M.drawCategoryRow
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.038 ms/frame|47.5 calls/frame|Overlay.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.037 ms/frame|36.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.035 ms/frame|21.5 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25918> ZEDQA pfn FPROF|craft|0.035 ms/frame|2.0 calls/frame|A.surfaceFill
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|234.4 calls/frame|0.122 ms/frame|T.px
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|161.0 calls/frame|0.207 ms/frame|Panel.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|54.0 calls/frame|0.073 ms/frame|Window.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|47.5 calls/frame|0.038 ms/frame|Overlay.drawRect
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|36.2 calls/frame|0.037 ms/frame|TM.MeasureStringX
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|27.2 calls/frame|0.022 ms/frame|Safe.pieceOff
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|23.2 calls/frame|0.045 ms/frame|ZeD.tr
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|23.0 calls/frame|0.028 ms/frame|Panel.addHitZone
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|21.5 calls/frame|0.035 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|20.5 calls/frame|0.028 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|20.5 calls/frame|0.023 ms/frame|TM.getFontHeight
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|20.0 calls/frame|0.057 ms/frame|Panel.drawText
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|19.4 calls/frame|0.005 ms/frame|Window.titleBarHeight
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|18.5 calls/frame|0.008 ms/frame|IR.modelGen
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|15.3 calls/frame|0.033 ms/frame|Safe.on
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|13.7 calls/frame|0.010 ms/frame|ZeD.windowsFor
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|12.0 calls/frame|0.007 ms/frame|T.line
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|11.5 calls/frame|0.005 ms/frame|Focus.liveZone
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|11.0 calls/frame|0.115 ms/frame|Panel.drawRectBorder
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|10.6 calls/frame|0.002 ms/frame|Settings.lite
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|10.5 calls/frame|0.008 ms/frame|Scale.root
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|9.5 calls/frame|0.010 ms/frame|ZeD.btnCase
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.007 ms/frame|Det.getMode
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.002 ms/frame|Text.measureEpoch
LOG  : Lua          f:25918> ZEDQA pfn FCALLS|craft|9.0 calls/frame|0.008 ms/frame|Surface.windowOf
LOG  : Lua          f:25958> ZEDQA pfn DONE
```
