# Mac laptop, before, lite style (v1.0.22)

zedqa_run_mac.py, started 2026-12-07 10:57, manifest perf292_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 102 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:464> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:464> [ZeD.QA] FPS readout on
LOG  : Lua          f:464> [ZeD.QA] windows reset (R)
LOG  : Lua          f:464> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:464> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:464> ZEDQA pre start
LOG  : Lua          f:464> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:465> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:478 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:478 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:491 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:504 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
ERROR: General      f:505 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:506 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:548 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:763> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:763> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:763> ZEDQA layout pre default
LOG  : Lua          f:763> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:763> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:763> ZEDQA pre ZeD version=1.0.22 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:763> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:763> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1214> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:1214> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1214> ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1214> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1219> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1694> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:1694> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1694> ZEDQA pnw pinned both windows
LOG  : Lua          f:1694> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1714> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:2174> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:2174> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2174> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:2174> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2204> ZEDQA stl DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2654> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=23 missing=get
LOG  : Lua          f:2654> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2654> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2654> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:3317> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.332|p95=11.0|worst=15
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=819|sum=0.46 ms/frame
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.243 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.035 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.033 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.022 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.010 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.007 ms/frame|9.67 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.005 ms/frame|2.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3917> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=40.0|ISUIElement draw calls per frame=3.5|TM calls per frame=14.2
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|LEAN|37.0|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|TM|8.7|MeasureStringX
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:4157> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:4821> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=13.0|worst=15
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.36|sumPreRender=1.51
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.783 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.265 ms/frame|2.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.213 ms/frame|1.00 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.140 ms/frame|1.00 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.095 ms/frame|2.01 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.012 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.01 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|2.01 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.00 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:5421> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=269.0|ISUIElement draw calls per frame=6.0|TM calls per frame=51.2
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|LEAN|140.0|ZeD_Panel|drawRect 97.5, drawTextureScaled 16.5, drawTextureScaledAspect 13.5, drawText 12.5
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|LEAN|45.0|ZeD_Window|drawRect 40.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|LEAN|37.0|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|UIE|2.5|ZeD_Panel|setStencilRect 2.5
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|TM|33.7|MeasureStringX
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
LOG  : Lua          f:5661> ZEDQA pnow CEN|pair_loot|TM|17.0|getFontHeight
LOG  : Lua          f:5665> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6326> ZEDQA pnow FRAME|card|frames=600|avgMs=8.363|p95=15.0|worst=24
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|frames=600|frameMs=8.32|sumPreRender=1.88
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.850 ms/frame|1.00 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.283 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.283 ms/frame|0.50 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.108 ms/frame|0.50 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.077 ms/frame|1.00 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.077 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.073 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.068 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.030 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.010 ms/frame|0.50 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.005 ms/frame|0.50 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6926> ZEDQA pnow PROF|card|0.003 ms/frame|1.00 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=314.5|ISUIElement draw calls per frame=7.0|TM calls per frame=60.2
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|142.0|ZeD_Panel|drawRect 99.0, drawTextureScaled 16.5, drawTextureScaledAspect 14.5, drawText 12.0
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|46.5|ZeD_Window|drawRect 41.5, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|44.5|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0, drawText 0.5
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|41.5|ZeD_ItemCard|drawRect 32.0, drawText 9.5
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|37.0|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|TM|42.2|MeasureStringX
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
LOG  : Lua          f:7166> ZEDQA pnow CEN|card|TM|17.5|getFontHeight
LOG  : Lua          f:7829> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.333|p95=17.0|worst=18
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|frames=600|frameMs=8.35|sumPreRender=2.37
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.550 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.390 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.347 ms/frame|0.50 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.317 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.295 ms/frame|2.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.117 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.097 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.090 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.073 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.072 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.028 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.010 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.007 ms/frame|1.00 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:8429> ZEDQA pnow PROF|maps|0.003 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=389.2|ISUIElement draw calls per frame=24.2|TM calls per frame=62.2
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|LEAN|258.6|ZeD_Panel|drawRect 208.7, drawTextureScaledAspect 17.1, drawTextureScaled 16.6, drawText 15.6, drawRectBorder 0.5
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|LEAN|45.9|ZeD_Window|drawRect 40.8, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|LEAN|44.4|ZeD_WindowOverlay|drawRect 43.4, drawRectBorder 1.0
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|LEAN|37.3|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|UIE|17.6|ZeD_WorldMap|drawRect 14.6, drawText 1.5, drawRectBorder 1.0, setStencilRect 0.5
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|UIE|3.0|ZeD_Panel|setStencilRect 3.0
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|TM|40.0|MeasureStringX
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|TM|0.5|MeasureStringY
LOG  : Lua          f:8669> ZEDQA pnow CEN|maps|TM|21.7|getFontHeight
LOG  : Lua          f:9332> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.422|p95=16.0|worst=21
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|frames=600|frameMs=10.54|sumPreRender=3.71
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|1.025 ms/frame|0.62 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.620 ms/frame|0.62 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.565 ms/frame|0.62 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.537 ms/frame|2.49 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.212 ms/frame|0.62 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.208 ms/frame|0.62 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.160 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.142 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.108 ms/frame|1.86 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.042 ms/frame|0.62 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.023 ms/frame|0.62 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.015 ms/frame|0.10 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.013 ms/frame|0.62 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9932> ZEDQA pnow PROF|craft|0.012 ms/frame|1.24 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=299.0|ISUIElement draw calls per frame=7.6|TM calls per frame=60.7
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|159.3|ZeD_Panel|drawRect 112.9, drawTextureScaled 16.6, drawText 16.1, drawTextureScaledAspect 13.6
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|47.4|ZeD_Window|drawRect 42.4, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|44.4|ZeD_WindowOverlay|drawRect 43.4, drawRectBorder 1.0
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|37.3|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|7.6|ZeD_SearchField|drawRect 7.1, drawRectBorder 0.5
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|TM|39.5|MeasureStringX
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
LOG  : Lua          f:10172> ZEDQA pnow CEN|craft|TM|20.7|getFontHeight
LOG  : Lua          f:10835> ZEDQA pnow FRAME|health|frames=600|avgMs=8.500|p95=17.0|worst=21
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|frames=600|frameMs=8.36|sumPreRender=2.28
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.783 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.543 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.323 ms/frame|2.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.258 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.093 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.080 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.077 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.065 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.042 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.005 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.005 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:11435> ZEDQA pnow PROF|health|0.002 ms/frame|2.01 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=347.9|ISUIElement draw calls per frame=7.1|TM calls per frame=109.1
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|LEAN|217.3|ZeD_Panel|drawRect 152.8, drawText 30.8, drawTextureScaled 18.7, drawTextureScaledAspect 13.6, drawRectBorder 1.5
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|LEAN|45.9|ZeD_Window|drawRect 40.8, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|LEAN|44.4|ZeD_WindowOverlay|drawRect 43.4, drawRectBorder 1.0
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|LEAN|37.3|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|TM|47.6|MeasureStringX
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|TM|0.5|MeasureStringY
LOG  : Lua          f:11675> ZEDQA pnow CEN|health|TM|61.0|getFontHeight
LOG  : Lua          f:12338> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.332|p95=16.0|worst=19
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|frames=600|frameMs=8.33|sumPreRender=2.28
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.753 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.555 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.273 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.245 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.098 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.092 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.077 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.072 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.048 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.028 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.022 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.015 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12938> ZEDQA pnow PROF|skills|0.008 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=354.4|ISUIElement draw calls per frame=7.6|TM calls per frame=89.4
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|216.3|ZeD_Panel|drawRect 148.2, drawText 36.3, drawTextureScaled 16.6, drawTextureScaledAspect 13.6, drawRectBorder 1.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|45.9|ZeD_Window|drawRect 40.8, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|44.4|ZeD_WindowOverlay|drawRect 43.4, drawRectBorder 1.0
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|37.3|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|7.6|ZeD_TabFindField|drawRect 7.1, drawRectBorder 0.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|TM|55.1|MeasureStringX
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|TM|0.5|MeasureStringY
LOG  : Lua          f:13178> ZEDQA pnow CEN|skills|TM|33.8|getFontHeight
LOG  : Lua          f:13841> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.358|p95=17.0|worst=22
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|frames=600|frameMs=8.32|sumPreRender=2.39
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.815 ms/frame|0.50 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.552 ms/frame|0.50 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.285 ms/frame|2.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.278 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.123 ms/frame|0.50 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.075 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.068 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.052 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.045 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.035 ms/frame|0.50 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.018 ms/frame|0.50 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.010 ms/frame|0.50 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.008 ms/frame|2.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:14441> ZEDQA pnow PROF|equip|0.005 ms/frame|0.50 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=388.0|ISUIElement draw calls per frame=16.0|TM calls per frame=86.7
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|250.5|ZeD_Panel|drawRect 176.0, drawText 37.5, drawTextureScaled 18.5, drawTextureScaledAspect 17.0, drawRectBorder 1.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|46.0|ZeD_Window|drawRect 41.0, drawRectBorder 3.0, drawText 1.0, drawTextureScaledAspect 1.0
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|44.0|ZeD_WindowOverlay|drawRect 43.0, drawRectBorder 1.0
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|37.0|ZeD_BeltHUD|drawRect 16.0, drawRectBorder 10.0, drawTextureScaledAspect 7.0, drawText 4.0
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|7.5|ZeD_TabFindField|drawRect 7.0, drawRectBorder 0.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|UIE|12.0|ZeD_Panel|drawTextureScaledUniform 8.5, setStencilRect 3.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|UIE|0.5|ISTextEntryBox|drawText 0.5
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|TM|48.2|MeasureStringX
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|TM|0.5|MeasureStringY
LOG  : Lua          f:14681> ZEDQA pnow CEN|equip|TM|38.0|getFontHeight
LOG  : Lua          f:14693> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14693> ZEDQA pnow DONE
```
