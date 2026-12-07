# Mac laptop, lightest, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:16, manifest perf292_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | perf_now.lua | pnow | PASS | 101 |
| 5 | suite_perf.lua | perf | PASS | 23 |
| 6 | perf_micro.lua | pmic | PASS | 120 |
| 7 | perf_fnprof_now.lua | pfn | PASS | 24 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:462> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:462> [ZeD.QA] FPS readout on
LOG  : Lua          f:462> [ZeD.QA] windows reset (R)
LOG  : Lua          f:462> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:462> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:462> ZEDQA pre start
LOG  : Lua          f:462> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:464> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:483 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:483 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:495 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:513 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:515 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:517 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
ERROR: General      f:530 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
ERROR: General      f:571 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:761> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:761> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:761> ZEDQA layout pre default
LOG  : Lua          f:761> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:761> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:761> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:761> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:761> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1242> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:1242> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1242> ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1242> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1247> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1752> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:1752> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1752> ZEDQA pnw pinned both windows
LOG  : Lua          f:1752> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1772> ZEDQA pnw DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2232> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:2232> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2232> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2232> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2895> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=10.0|worst=11
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.19 ms/frame
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.073 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.022 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.015 ms/frame|0.08 calls/frame|ISHotbar update 194x82 d0 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.012 ms/frame|0.17 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.010 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|MainScreen update 3456x2234 d0 vis=false 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.003 ms/frame|0.33 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.003 ms/frame|10.00 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.003 ms/frame|4.17 calls/frame|ISTickBox update 23x23 d4 vis=true HELLO?
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.002 ms/frame|0.17 calls/frame|ISHotbar prerender 194x82 d0 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.002 ms/frame|0.33 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:3495> ZEDQA pnow UIE|hud|0.002 ms/frame|0.67 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=18.6|ISUIElement draw calls per frame=1.2|TM calls per frame=5.0
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|LEAN|17.6|ZeD_BeltHUD|drawRect 13.7, drawTextureScaledAspect 2.6, drawText 1.4
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|TM|3.1|MeasureStringX
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:3735> ZEDQA pnow CEN|hud|TM|1.7|getFontHeight
LOG  : Lua          f:4401> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.332|p95=13.0|worst=13
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=0.47
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.220 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.113 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.055 ms/frame|0.33 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.048 ms/frame|0.33 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.030 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.67 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5001> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=62.8|ISUIElement draw calls per frame=2.0|TM calls per frame=16.2
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|LEAN|35.7|ZeD_Panel|drawRect 21.5, drawTextureScaled 5.5, drawTextureScaledAspect 4.5, drawText 4.2
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|LEAN|6.3|ZeD_Window|drawRect 4.7, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|UIE|0.8|ZeD_Panel|setStencilRect 0.8
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|TM|10.3|MeasureStringX
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5241> ZEDQA pnow CEN|pair_loot|TM|5.7|getFontHeight
LOG  : Lua          f:5245> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5906> ZEDQA pnow FRAME|card|frames=600|avgMs=8.333|p95=13.0|worst=17
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=0.57
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.250 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.092 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.090 ms/frame|0.17 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.052 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.035 ms/frame|0.17 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.022 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.018 ms/frame|0.33 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.007 ms/frame|0.17 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.007 ms/frame|0.33 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.003 ms/frame|0.17 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:6506> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=77.8|ISUIElement draw calls per frame=2.3|TM calls per frame=19.2
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|36.3|ZeD_Panel|drawRect 22.0, drawTextureScaled 5.5, drawTextureScaledAspect 4.8, drawText 4.0
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|13.7|ZeD_ItemCard|drawRect 10.0, drawText 3.2, drawTextureScaledAspect 0.5
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|6.8|ZeD_Window|drawRect 5.2, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|2.8|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3, drawText 0.2
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|TM|13.2|MeasureStringX
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:6746> ZEDQA pnow CEN|card|TM|5.8|getFontHeight
LOG  : Lua          f:7409> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.332|p95=14.0|worst=15
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=0.65
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.152 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.117 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.107 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.087 ms/frame|0.17 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.072 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.035 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.027 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.013 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.012 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:8009> ZEDQA pnow PROF|maps|0.002 ms/frame|0.33 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=92.8|ISUIElement draw calls per frame=8.0|TM calls per frame=19.7
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|LEAN|65.5|ZeD_Panel|drawRect 49.0, drawTextureScaledAspect 5.7, drawTextureScaled 5.5, drawText 5.2, drawRectBorder 0.2
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|UIE|5.8|ZeD_WorldMap|drawRect 4.8, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|TM|12.3|MeasureStringX
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8249> ZEDQA pnow CEN|maps|TM|7.2|getFontHeight
LOG  : Lua          f:8912> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.335|p95=15.0|worst=20
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|frames=600|frameMs=8.34|sumPreRender=0.60
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.158 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.123 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.085 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.083 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.033 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.032 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.020 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.017 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.008 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.002 ms/frame|0.33 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.002 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9512> ZEDQA pnow PROF|craft|0.002 ms/frame|0.17 calls/frame|ZeD_WindowOverlay prerender 1728x869 d1
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=71.0|ISUIElement draw calls per frame=2.5|TM calls per frame=19.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|40.7|ZeD_Panel|drawRect 25.3, drawTextureScaled 5.5, drawText 5.3, drawTextureScaledAspect 4.5
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|7.0|ZeD_Window|drawRect 5.3, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|2.5|ZeD_SearchField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|TM|12.2|MeasureStringX
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:9752> ZEDQA pnow CEN|craft|TM|6.8|getFontHeight
LOG  : Lua          f:10415> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=15.0|worst=16
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|frames=600|frameMs=8.32|sumPreRender=0.70
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.243 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.173 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.075 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.067 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.040 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.028 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.027 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.022 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.012 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.005 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.002 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.002 ms/frame|0.17 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:11015> ZEDQA pnow PROF|health|0.000 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=85.3|ISUIElement draw calls per frame=2.3|TM calls per frame=35.2
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|LEAN|58.0|ZeD_Panel|drawRect 36.7, drawText 10.2, drawTextureScaled 6.2, drawTextureScaledAspect 4.5, drawRectBorder 0.5
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|TM|14.8|MeasureStringX
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
LOG  : Lua          f:11255> ZEDQA pnow CEN|health|TM|20.2|getFontHeight
LOG  : Lua          f:11918> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=16.0|worst=17
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|frames=600|frameMs=8.33|sumPreRender=0.74
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.218 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.173 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.097 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.060 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.055 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.030 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.028 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.025 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.023 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.008 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.003 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.002 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:12518> ZEDQA pnow PROF|skills|0.002 ms/frame|0.17 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=90.3|ISUIElement draw calls per frame=2.5|TM calls per frame=28.7
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|60.5|ZeD_Panel|drawRect 38.0, drawText 12.0, drawTextureScaled 5.5, drawTextureScaledAspect 4.5, drawRectBorder 0.5
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|2.5|ZeD_TabFindField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|TM|17.3|MeasureStringX
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
LOG  : Lua          f:12758> ZEDQA pnow CEN|skills|TM|11.2|getFontHeight
LOG  : Lua          f:13421> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.335|p95=14.0|worst=15
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|frames=600|frameMs=8.34|sumPreRender=0.72
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.247 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.177 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.093 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.082 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.038 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.025 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.018 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.015 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.012 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.012 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.012 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.008 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14021> ZEDQA pnow PROF|equip|0.003 ms/frame|0.34 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=98.0|ISUIElement draw calls per frame=5.3|TM calls per frame=28.0
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|68.0|ZeD_Panel|drawRect 43.2, drawText 12.5, drawTextureScaled 6.2, drawTextureScaledAspect 5.7, drawRectBorder 0.5
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|6.7|ZeD_Window|drawRect 5.0, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|2.5|ZeD_TabFindField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|UIE|4.0|ZeD_Panel|drawTextureScaledUniform 2.8, setStencilRect 1.2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|UIE|0.3|WaterMarkUI|drawTextRight 0.3
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|TM|15.2|MeasureStringX
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
LOG  : Lua          f:14261> ZEDQA pnow CEN|equip|TM|12.7|getFontHeight
LOG  : Lua          f:14273> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14273> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14742> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:14742> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14742> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:14952> ZEDQA perf char loot        avg=8.33ms/tick max=11ms
LOG  : Lua          f:15162> ZEDQA perf char equip       avg=8.33ms/tick max=10ms
LOG  : Lua          f:15372> ZEDQA perf char health      avg=8.33ms/tick max=10ms
LOG  : Lua          f:15582> ZEDQA perf char thermal     avg=8.33ms/tick max=11ms
LOG  : Lua          f:15792> ZEDQA perf char identity    avg=8.33ms/tick max=10ms
LOG  : Lua          f:16002> ZEDQA perf char journal     avg=8.33ms/tick max=16ms
LOG  : Lua          f:16212> ZEDQA perf char skills      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16422> ZEDQA perf world craft      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16632> ZEDQA perf world build      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16842> ZEDQA perf world maps       avg=8.33ms/tick max=11ms
LOG  : Lua          f:17052> ZEDQA perf world forage     avg=8.33ms/tick max=11ms
LOG  : Lua          f:17262> ZEDQA perf world animals    avg=8.33ms/tick max=11ms
LOG  : Lua          f:17472> ZEDQA perf world loot       avg=8.33ms/tick max=11ms
LOG  : Lua          f:17472> ZEDQA perf world craft build: 3 elements, 0.00 ms per build
LOG  : Lua          f:17472> ZEDQA perf done
```

## perf_micro.lua (pmic, PASS)

```
LOG  : Lua          f:17952> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:17952> [ZeD.QA] windows reset (R)
LOG  : Lua          f:17952> ZEDQA pmic start 20 tests, 400 calls x 120 frames
LOG  : Lua          f:17952> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:18667> ZEDQA pmic MIC|rect wrapper|0.77 us per call
LOG  : Lua          f:19387> ZEDQA pmic MIC|rect java|0.25 us per call
LOG  : Lua          f:20107> ZEDQA pmic MIC|rect java cached|0.25 us per call
LOG  : Lua          f:20827> ZEDQA pmic MIC|text wrapper|3.65 us per call
LOG  : Lua          f:21547> ZEDQA pmic MIC|text java|0.23 us per call
LOG  : Lua          f:22267> ZEDQA pmic MIC|tex aspect wrapper|1.56 us per call
LOG  : Lua          f:22987> ZEDQA pmic MIC|tex aspect java|0.31 us per call
LOG  : Lua          f:23707> ZEDQA pmic MIC|measure TM|0.96 us per call
LOG  : Lua          f:24427> ZEDQA pmic MIC|text lean (ZeD classes)|1.62 us per call
LOG  : Lua          f:25147> ZEDQA pmic MIC|text lean, 16 letters|1.60 us per call
LOG  : Lua          f:25867> ZEDQA pmic MIC|rect lean (ZeD classes)|0.71 us per call
LOG  : Lua          f:26586> ZEDQA pmic MIC|Text.zoomOf|0.71 us per call
LOG  : Lua          f:27305> ZEDQA pmic MIC|Text.scriptSwap|0.96 us per call
LOG  : Lua          f:28025> ZEDQA pmic MIC|Text.width|3.46 us per call
LOG  : Lua          f:28745> ZEDQA pmic MIC|T.px|0.29 us per call
LOG  : Lua          f:29465> ZEDQA pmic MIC|ZeD.tr|1.21 us per call
LOG  : Lua          f:30185> ZEDQA pmic MIC|Safe.on|0.25 us per call
LOG  : Lua          f:30905> ZEDQA pmic MIC|Safe.guard of an empty function|0.44 us per call
LOG  : Lua          f:31625> ZEDQA pmic MIC|pcall of a new closure|0.15 us per call
LOG  : Lua          f:32345> ZEDQA pmic MIC|empty loop|0.04 us per call
LOG  : Lua          f:32345> ZEDQA pmic DONE
```

## perf_fnprof_now.lua (pfn, PASS)

```
LOG  : Lua          f:32742> [ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=22 missing=get
LOG  : Lua          f:32742> [ZeD.QA] windows reset (R)
LOG  : Lua          f:32742> ZEDQA pfn start
LOG  : Lua          f:32742> [ZeD.QA] run #7 ok=true
LOG  : Lua          f:32776> ZEDQA pfn wrapped 1358 functions
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|frames=600
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.813 ms/frame|2.8 calls/frame|Safe.guard
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.323 ms/frame|0.3 calls/frame|IR.renderItemList
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.102 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.090 ms/frame|0.3 calls/frame|Window._drawTop
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.090 ms/frame|0.3 calls/frame|Window._drawFrame
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|0.3 calls/frame|Window._drawHelpLine
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.070 ms/frame|0.3 calls/frame|Window._drawTitleBar
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.047 ms/frame|0.3 calls/frame|A.drawGrowBox
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.047 ms/frame|1.2 calls/frame|M.drawIconButton
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.045 ms/frame|2.3 calls/frame|TP.drawTab
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.043 ms/frame|0.3 calls/frame|A.drawResizeRidges
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.043 ms/frame|39.5 calls/frame|Panel.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|0.8 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|0.3 calls/frame|CT.draw
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|66.3 calls/frame|T.px
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|2.3 calls/frame|TP.drawIcon
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.025 ms/frame|0.7 calls/frame|M.drawButton
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.023 ms/frame|1.8 calls/frame|A.borderRounded
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.022 ms/frame|0.3 calls/frame|CT.layout
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.020 ms/frame|1.3 calls/frame|BeltHUD.wanted
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.020 ms/frame|1.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.018 ms/frame|1.7 calls/frame|Surface.fill
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.018 ms/frame|2.8 calls/frame|M.lite
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.018 ms/frame|15.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.018 ms/frame|2.7 calls/frame|A.drawPxIcon
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.018 ms/frame|17.3 calls/frame|Window.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|10.3 calls/frame|TM.MeasureStringX
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|2.3 calls/frame|TP.colorSet
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|0.3 calls/frame|IR.headFit
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.013 ms/frame|5.5 calls/frame|Panel.drawText
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.013 ms/frame|0.8 calls/frame|Window._watchBoxes
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.012 ms/frame|9.3 calls/frame|Safe.on
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.012 ms/frame|1.3 calls/frame|M.buttonW
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.012 ms/frame|7.2 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.012 ms/frame|1.0 calls/frame|Window.drawRectBorder
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.010 ms/frame|23.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.010 ms/frame|0.3 calls/frame|A.drawCloseBox
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.010 ms/frame|7.7 calls/frame|Panel.addHitZone
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.008 ms/frame|0.3 calls/frame|Surface.drawBody
LOG  : Lua          f:33476> ZEDQA pfn FPROF|pair_loot|0.008 ms/frame|2.0 calls/frame|ZeD.contrast
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|66.3 calls/frame|0.040 ms/frame|T.px
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|39.5 calls/frame|0.043 ms/frame|Panel.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|23.2 calls/frame|0.010 ms/frame|Safe.pieceOff
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|17.3 calls/frame|0.018 ms/frame|Window.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|15.8 calls/frame|0.018 ms/frame|Overlay.drawRect
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|12.0 calls/frame|0.003 ms/frame|ZeD.windowsFor
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|10.3 calls/frame|0.015 ms/frame|TM.MeasureStringX
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|9.3 calls/frame|0.012 ms/frame|Safe.on
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|8.1 calls/frame|0.005 ms/frame|Window.titleBarHeight
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|7.7 calls/frame|0.010 ms/frame|Panel.addHitZone
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|7.2 calls/frame|0.012 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|7.0 calls/frame|0.005 ms/frame|Det.getMode
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|6.2 calls/frame|0.003 ms/frame|IR.modelGen
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|5.7 calls/frame|0.003 ms/frame|TM.getFontHeight
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|5.5 calls/frame|0.013 ms/frame|Panel.drawText
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|5.5 calls/frame|0.002 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|5.3 calls/frame|0.003 ms/frame|ZeD.tr
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|4.7 calls/frame|0.005 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|4.0 calls/frame|0.002 ms/frame|WW.getObjectCard
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.7 calls/frame|0.002 ms/frame|Focus.liveZone
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.7 calls/frame|0.002 ms/frame|T.line
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.4 calls/frame|0.005 ms/frame|Settings.lite
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.2 calls/frame|0.002 ms/frame|A.lineJo
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.2 calls/frame|0.007 ms/frame|Window.windowBoxRect
LOG  : Lua          f:33476> ZEDQA pfn FCALLS|pair_loot|3.2 calls/frame|0.002 ms/frame|Scale.root
LOG  : Lua          f:33486> ZEDQA pfn card opened true
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|frames=600
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.840 ms/frame|2.8 calls/frame|Safe.guard
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.293 ms/frame|0.3 calls/frame|IR.renderItemList
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.143 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.138 ms/frame|0.2 calls/frame|ItemCard.renderBody
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.077 ms/frame|0.3 calls/frame|Window._drawTop
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.072 ms/frame|0.3 calls/frame|Window._drawFrame
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.070 ms/frame|2.3 calls/frame|TP.drawTab
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.062 ms/frame|1.5 calls/frame|M.drawIconButton
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.060 ms/frame|0.3 calls/frame|Window._drawHelpLine
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.055 ms/frame|40.0 calls/frame|Panel.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.053 ms/frame|0.3 calls/frame|Window._drawTitleBar
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.052 ms/frame|0.3 calls/frame|CT.draw
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.045 ms/frame|0.3 calls/frame|A.drawGrowBox
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.043 ms/frame|0.8 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.043 ms/frame|0.3 calls/frame|A.drawResizeRidges
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.043 ms/frame|2.3 calls/frame|TP.drawIcon
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.043 ms/frame|0.2 calls/frame|M.drawCardBackBar
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.042 ms/frame|80.7 calls/frame|T.px
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.038 ms/frame|1.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.037 ms/frame|2.0 calls/frame|Surface.fill
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.035 ms/frame|2.5 calls/frame|A.borderRounded
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.032 ms/frame|0.8 calls/frame|Window._watchBoxes
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.028 ms/frame|3.3 calls/frame|A.drawPxIcon
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.027 ms/frame|0.2 calls/frame|Window.update
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.027 ms/frame|0.8 calls/frame|M.drawButton
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.022 ms/frame|0.3 calls/frame|CT.layout
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.022 ms/frame|13.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.020 ms/frame|5.3 calls/frame|Panel.drawText
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.018 ms/frame|0.3 calls/frame|M.drawCardStatRow
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.018 ms/frame|0.2 calls/frame|M.drawTopStatsList
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.018 ms/frame|10.0 calls/frame|ItemCard.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.018 ms/frame|2.3 calls/frame|TP.colorSet
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.017 ms/frame|1.3 calls/frame|BeltHUD.wanted
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.017 ms/frame|0.2 calls/frame|M.drawCardFlagStrip
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.015 ms/frame|9.3 calls/frame|Safe.on
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.015 ms/frame|15.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.015 ms/frame|0.5 calls/frame|A.surfaceFill
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.015 ms/frame|0.2 calls/frame|M.drawCloseKey
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.013 ms/frame|0.2 calls/frame|BeltHUD._drawStrap
LOG  : Lua          f:34176> ZEDQA pfn FPROF|card|0.013 ms/frame|12.0 calls/frame|ZeD.windowsFor
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|80.7 calls/frame|0.042 ms/frame|T.px
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|40.0 calls/frame|0.055 ms/frame|Panel.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|23.2 calls/frame|0.012 ms/frame|Safe.pieceOff
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|17.8 calls/frame|0.012 ms/frame|Window.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|15.8 calls/frame|0.015 ms/frame|Overlay.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|13.2 calls/frame|0.022 ms/frame|TM.MeasureStringX
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|12.0 calls/frame|0.013 ms/frame|ZeD.windowsFor
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|10.0 calls/frame|0.018 ms/frame|ItemCard.drawRect
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|9.3 calls/frame|0.015 ms/frame|Safe.on
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|8.3 calls/frame|0.003 ms/frame|Window.titleBarHeight
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|7.7 calls/frame|0.008 ms/frame|Panel.addHitZone
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|7.5 calls/frame|0.010 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|7.0 calls/frame|0.002 ms/frame|Det.getMode
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|6.9 calls/frame|0.007 ms/frame|ZeD.tr
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|6.2 calls/frame|0.005 ms/frame|IR.modelGen
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|5.8 calls/frame|0.007 ms/frame|TM.getFontHeight
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|5.5 calls/frame|0.010 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|5.3 calls/frame|0.020 ms/frame|Panel.drawText
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|4.7 calls/frame|0.000 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|4.5 calls/frame|0.000 ms/frame|T.line
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|4.1 calls/frame|0.000 ms/frame|Settings.lite
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|4.0 calls/frame|0.002 ms/frame|WW.getObjectCard
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|3.7 calls/frame|0.010 ms/frame|Focus.liveZone
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|3.5 calls/frame|0.000 ms/frame|Text.measureEpoch
LOG  : Lua          f:34176> ZEDQA pfn FCALLS|card|3.3 calls/frame|0.028 ms/frame|A.drawPxIcon
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|frames=600
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|1.000 ms/frame|2.8 calls/frame|Safe.guard
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.308 ms/frame|0.3 calls/frame|IR.renderItemList
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.107 ms/frame|0.3 calls/frame|Window._drawFrame
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.105 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.092 ms/frame|0.3 calls/frame|Window._drawTop
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.087 ms/frame|23.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.082 ms/frame|0.3 calls/frame|Window._drawTitleBar
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.078 ms/frame|2.7 calls/frame|M.drawIconButton
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.072 ms/frame|71.0 calls/frame|Panel.drawRect
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.058 ms/frame|0.3 calls/frame|Window._drawHelpLine
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.055 ms/frame|0.2 calls/frame|MapsSurvey.drawMap
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.052 ms/frame|2.3 calls/frame|TP.drawTab
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.048 ms/frame|0.3 calls/frame|A.drawGrowBox
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.047 ms/frame|3.3 calls/frame|A.borderRounded
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.047 ms/frame|0.3 calls/frame|A.drawResizeRidges
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.045 ms/frame|80.6 calls/frame|T.px
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.045 ms/frame|0.8 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.038 ms/frame|0.5 calls/frame|A.drawRadio
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.037 ms/frame|2.3 calls/frame|TP.drawIcon
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.035 ms/frame|0.3 calls/frame|CT.draw
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.033 ms/frame|1.8 calls/frame|Surface.fill
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.027 ms/frame|9.3 calls/frame|Safe.on
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.027 ms/frame|17.5 calls/frame|Window.drawRect
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.025 ms/frame|0.8 calls/frame|Window._watchBoxes
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.023 ms/frame|12.3 calls/frame|TM.MeasureStringX
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.023 ms/frame|0.4 calls/frame|Window._autoCollapse
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.022 ms/frame|0.7 calls/frame|A.hStripes
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.020 ms/frame|0.2 calls/frame|M.drawCategoryRow
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.018 ms/frame|0.3 calls/frame|A.drawCloseBox
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.017 ms/frame|0.5 calls/frame|M.drawBand
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.017 ms/frame|6.5 calls/frame|Panel.drawText
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.017 ms/frame|2.3 calls/frame|TP.colorSet
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.017 ms/frame|1.3 calls/frame|BeltHUD.wanted
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.017 ms/frame|0.7 calls/frame|M.drawButton
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.015 ms/frame|0.3 calls/frame|CT.layout
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.015 ms/frame|2.8 calls/frame|A.drawPxIcon
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.013 ms/frame|1.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.013 ms/frame|3.3 calls/frame|A.mouseIn
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.013 ms/frame|0.7 calls/frame|TP.drawLitPanel
LOG  : Lua          f:34876> ZEDQA pfn FPROF|maps|0.013 ms/frame|2.3 calls/frame|A.drawDividerH
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|80.6 calls/frame|0.045 ms/frame|T.px
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|71.0 calls/frame|0.072 ms/frame|Panel.drawRect
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|23.2 calls/frame|0.087 ms/frame|Safe.pieceOff
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|17.5 calls/frame|0.027 ms/frame|Window.drawRect
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|15.8 calls/frame|0.012 ms/frame|Overlay.drawRect
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|12.3 calls/frame|0.023 ms/frame|TM.MeasureStringX
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|12.0 calls/frame|0.007 ms/frame|ZeD.windowsFor
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|9.3 calls/frame|0.027 ms/frame|Safe.on
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|8.7 calls/frame|0.008 ms/frame|ZeD.tr
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|8.3 calls/frame|0.012 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|8.1 calls/frame|0.007 ms/frame|Window.titleBarHeight
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|7.7 calls/frame|0.002 ms/frame|Panel.addHitZone
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|7.2 calls/frame|0.007 ms/frame|Det.getMode
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|7.2 calls/frame|0.005 ms/frame|TM.getFontHeight
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|6.5 calls/frame|0.017 ms/frame|Panel.drawText
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|6.2 calls/frame|0.000 ms/frame|IR.modelGen
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|5.5 calls/frame|0.007 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|5.3 calls/frame|0.007 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.9 calls/frame|0.003 ms/frame|Settings.lite
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.7 calls/frame|0.010 ms/frame|T.line
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.3 calls/frame|0.005 ms/frame|M.lite
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.2 calls/frame|0.002 ms/frame|Focus.liveZone
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.0 calls/frame|0.003 ms/frame|WW.getObjectCard
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|4.0 calls/frame|0.002 ms/frame|Focus.cuesVisible
LOG  : Lua          f:34876> ZEDQA pfn FCALLS|maps|3.7 calls/frame|0.000 ms/frame|Scale.root
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|frames=600
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|1.022 ms/frame|2.8 calls/frame|Safe.guard
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.310 ms/frame|0.3 calls/frame|IR.renderItemList
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.130 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.090 ms/frame|0.3 calls/frame|Window._drawFrame
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.088 ms/frame|0.3 calls/frame|Window._drawTop
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.080 ms/frame|0.2 calls/frame|Craft.render
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.077 ms/frame|48.3 calls/frame|Panel.drawRect
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.075 ms/frame|2.3 calls/frame|TP.drawTab
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.072 ms/frame|0.3 calls/frame|Window._drawTitleBar
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.057 ms/frame|0.3 calls/frame|Window._drawHelpLine
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.053 ms/frame|0.3 calls/frame|CT.draw
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.050 ms/frame|75.4 calls/frame|T.px
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.050 ms/frame|2.3 calls/frame|TP.drawIcon
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.050 ms/frame|0.3 calls/frame|A.drawGrowBox
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.047 ms/frame|23.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.047 ms/frame|0.8 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.047 ms/frame|0.2 calls/frame|Craft.renderBand
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.042 ms/frame|0.3 calls/frame|A.drawResizeRidges
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.032 ms/frame|2.0 calls/frame|Surface.fill
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.030 ms/frame|0.8 calls/frame|M.drawButton
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.030 ms/frame|0.5 calls/frame|M.drawBand
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.028 ms/frame|1.2 calls/frame|M.drawIconButton
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.027 ms/frame|2.0 calls/frame|A.borderRounded
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.025 ms/frame|0.4 calls/frame|Window._autoCollapse
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.023 ms/frame|4.7 calls/frame|Focus.getFocusedWindow
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.022 ms/frame|0.8 calls/frame|Window._watchBoxes
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.020 ms/frame|0.7 calls/frame|TP.drawLitPanel
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.020 ms/frame|0.3 calls/frame|CT.layout
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.020 ms/frame|1.0 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.018 ms/frame|9.3 calls/frame|Safe.on
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.018 ms/frame|6.7 calls/frame|Panel.drawText
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.018 ms/frame|15.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.018 ms/frame|12.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.017 ms/frame|1.3 calls/frame|BeltHUD.wanted
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.017 ms/frame|0.7 calls/frame|A.surfaceFill
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.015 ms/frame|0.2 calls/frame|BeltHUD._layoutCached
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.015 ms/frame|2.3 calls/frame|TP.colorSet
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.015 ms/frame|8.1 calls/frame|Craft.refreshRow
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.015 ms/frame|1.8 calls/frame|M.buttonW
LOG  : Lua          f:35576> ZEDQA pfn FPROF|craft|0.015 ms/frame|7.0 calls/frame|Det.getMode
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|75.4 calls/frame|0.050 ms/frame|T.px
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|48.3 calls/frame|0.077 ms/frame|Panel.drawRect
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|23.2 calls/frame|0.047 ms/frame|Safe.pieceOff
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|18.0 calls/frame|0.013 ms/frame|Window.drawRect
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|15.8 calls/frame|0.018 ms/frame|Overlay.drawRect
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|12.2 calls/frame|0.018 ms/frame|TM.MeasureStringX
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|12.0 calls/frame|0.012 ms/frame|ZeD.windowsFor
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|9.3 calls/frame|0.018 ms/frame|Safe.on
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|8.1 calls/frame|0.007 ms/frame|Window.titleBarHeight
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|8.1 calls/frame|0.015 ms/frame|Craft.refreshRow
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|7.8 calls/frame|0.008 ms/frame|ZeD.tr
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|7.7 calls/frame|0.010 ms/frame|Panel.addHitZone
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|7.2 calls/frame|0.002 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|7.0 calls/frame|0.015 ms/frame|Det.getMode
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|6.8 calls/frame|0.002 ms/frame|TM.getFontHeight
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|6.7 calls/frame|0.018 ms/frame|Panel.drawText
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|6.2 calls/frame|0.000 ms/frame|IR.modelGen
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|5.5 calls/frame|0.007 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|4.7 calls/frame|0.023 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|4.0 calls/frame|0.003 ms/frame|T.line
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|4.0 calls/frame|0.002 ms/frame|WW.getObjectCard
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|3.8 calls/frame|0.002 ms/frame|Focus.liveZone
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|3.7 calls/frame|0.002 ms/frame|Craft.perkLevelOf
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|3.7 calls/frame|0.003 ms/frame|A.lineJo
LOG  : Lua          f:35576> ZEDQA pfn FCALLS|craft|3.6 calls/frame|0.000 ms/frame|Settings.lite
LOG  : Lua          f:35616> ZEDQA pfn DONE
```
