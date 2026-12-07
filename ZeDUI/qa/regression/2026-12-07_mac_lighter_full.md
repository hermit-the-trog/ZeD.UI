# Mac laptop, lighter, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:08, manifest perf292_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | perf_now.lua | pnow | PASS | 100 |
| 5 | suite_perf.lua | perf | PASS | 23 |
| 6 | perf_micro.lua | pmic | PASS | 81 |
| 7 | perf_fnprof_now.lua | pfn | PASS | 24 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:463> [ZeD.QA] state #1 speed=1 paused=false player=10608,11151 grid=19 inCar=false vehicles=56 missing=get
LOG  : Lua          f:463> [ZeD.QA] FPS readout on
LOG  : Lua          f:463> [ZeD.QA] windows reset (R)
LOG  : Lua          f:463> ZEDQA pre moved from 10608,11151,0 to the drag strip
LOG  : Lua          f:463> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:463> ZEDQA pre start
LOG  : Lua          f:463> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:464> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
ERROR: General      f:470 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
ERROR: General      f:470 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_18
ERROR: General      f:482 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
ERROR: General      f:493 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
ERROR: General      f:494 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_21
ERROR: General      f:497 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_23
ERROR: General      f:586 at LuaManager.getFunctionObject        > no such function "Vehicles.Init.Radio"
LOG  : Lua          f:762> ZEDQA pre char true world true speed 1 ticks 299 frames 300
LOG  : Lua          f:762> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:762> ZEDQA layout pre default
LOG  : Lua          f:762> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:762> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:762> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:762> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:762> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:1243> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:1243> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1243> ZEDQA p292 perfLevel 2 uiRenderFPS 30 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:1243> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:1248> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1723> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:1723> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1723> ZEDQA pnw pinned both windows
LOG  : Lua          f:1723> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1743> ZEDQA pnw DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2203> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:2203> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2203> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2203> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:2866> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.335|p95=10.0|worst=11
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=827|sum=0.34 ms/frame
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.112 ms/frame|0.25 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.035 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Ground
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.025 ms/frame|0.25 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.013 ms/frame|0.25 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.013 ms/frame|0.25 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.012 ms/frame|0.25 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ZeD_MMSandboxIG update 745x455 d1 vis=false Project Zomboid
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ISBackButtonWheel update 708x708 d0 vis=false 
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ZeD_MMOptions update 745x455 d1 vis=false Project Zomboid
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|ISInventoryPane update 1120x691 d1 vis=true 
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.005 ms/frame|0.25 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3466> ZEDQA pnow UIE|hud|0.005 ms/frame|0.25 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=27.2|ISUIElement draw calls per frame=1.8|TM calls per frame=7.2
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|TM|4.4|MeasureStringX
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:3706> ZEDQA pnow CEN|hud|TM|2.5|getFontHeight
LOG  : Lua          f:4373> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.335|p95=13.0|worst=15
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=0.71
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.367 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.137 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.083 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.065 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.047 ms/frame|1.00 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.010 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.008 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.00 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.50 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:4973> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=94.2|ISUIElement draw calls per frame=3.0|TM calls per frame=24.2
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|LEAN|53.5|ZeD_Panel|drawRect 32.2, drawTextureScaled 8.2, drawTextureScaledAspect 6.8, drawText 6.2
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|LEAN|9.5|ZeD_Window|drawRect 7.0, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|TM|15.4|MeasureStringX
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5213> ZEDQA pnow CEN|pair_loot|TM|8.5|getFontHeight
LOG  : Lua          f:5217> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5878> ZEDQA pnow FRAME|card|frames=600|avgMs=8.347|p95=13.0|worst=19
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=0.87
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.372 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.137 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.137 ms/frame|0.25 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.053 ms/frame|0.25 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.040 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.038 ms/frame|0.50 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.037 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.027 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.018 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.010 ms/frame|0.25 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.003 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.003 ms/frame|0.25 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6478> ZEDQA pnow PROF|card|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=116.8|ISUIElement draw calls per frame=3.5|TM calls per frame=28.7
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|54.5|ZeD_Panel|drawRect 33.0, drawTextureScaled 8.2, drawTextureScaledAspect 7.2, drawText 6.0
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|20.5|ZeD_ItemCard|drawRect 15.0, drawText 4.8, drawTextureScaledAspect 0.8
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|10.2|ZeD_Window|drawRect 7.8, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|4.2|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5, drawText 0.2
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|UIE|1.5|ZeD_Panel|setStencilRect 1.5
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|TM|19.7|MeasureStringX
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:6718> ZEDQA pnow CEN|card|TM|8.8|getFontHeight
LOG  : Lua          f:7381> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.332|p95=16.0|worst=18
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=0.99
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.243 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.170 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.128 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.128 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.127 ms/frame|0.25 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.045 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.038 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.035 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.033 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.025 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.003 ms/frame|1.00 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.002 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7981> ZEDQA pnow PROF|maps|0.002 ms/frame|0.25 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=139.2|ISUIElement draw calls per frame=12.0|TM calls per frame=29.4
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|LEAN|98.2|ZeD_Panel|drawRect 73.5, drawTextureScaledAspect 8.5, drawTextureScaled 8.2, drawText 7.8, drawRectBorder 0.2
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|LEAN|9.8|ZeD_Window|drawRect 7.2, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|UIE|8.8|ZeD_WorldMap|drawRect 7.2, drawText 0.8, drawRectBorder 0.5, setStencilRect 0.2
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|UIE|1.5|ZeD_Panel|setStencilRect 1.5
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|TM|18.4|MeasureStringX
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8221> ZEDQA pnow CEN|maps|TM|10.8|getFontHeight
LOG  : Lua          f:8884> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.333|p95=14.0|worst=19
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|frames=600|frameMs=8.33|sumPreRender=0.88
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.245 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.172 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.145 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.125 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.042 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.037 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.035 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.032 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.027 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.010 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9484> ZEDQA pnow PROF|craft|0.003 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=106.5|ISUIElement draw calls per frame=3.8|TM calls per frame=28.7
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|61.0|ZeD_Panel|drawRect 38.0, drawTextureScaled 8.2, drawText 8.0, drawTextureScaledAspect 6.8
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|10.5|ZeD_Window|drawRect 8.0, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|3.8|ZeD_SearchField|drawRect 3.5, drawRectBorder 0.2
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|TM|18.2|MeasureStringX
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:9724> ZEDQA pnow CEN|craft|TM|10.2|getFontHeight
LOG  : Lua          f:10387> ZEDQA pnow FRAME|health|frames=600|avgMs=8.332|p95=14.0|worst=20
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|frames=600|frameMs=8.33|sumPreRender=1.07
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.357 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.257 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.153 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.103 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.052 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.042 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.037 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.035 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.030 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.015 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.012 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.003 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10987> ZEDQA pnow PROF|health|0.003 ms/frame|0.33 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=128.0|ISUIElement draw calls per frame=3.5|TM calls per frame=52.7
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|LEAN|87.0|ZeD_Panel|drawRect 55.0, drawText 15.2, drawTextureScaled 9.2, drawTextureScaledAspect 6.8, drawRectBorder 0.8
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|LEAN|9.8|ZeD_Window|drawRect 7.2, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|TM|22.2|MeasureStringX
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
LOG  : Lua          f:11227> ZEDQA pnow CEN|health|TM|30.2|getFontHeight
LOG  : Lua          f:11890> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=15.0|worst=18
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|frames=600|frameMs=8.33|sumPreRender=1.07
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.363 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.255 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.148 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.112 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.040 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.040 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.037 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.033 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.013 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.008 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.007 ms/frame|0.25 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.003 ms/frame|0.25 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:12490> ZEDQA pnow PROF|skills|0.003 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=135.5|ISUIElement draw calls per frame=3.8|TM calls per frame=42.9
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|90.8|ZeD_Panel|drawRect 57.0, drawText 18.0, drawTextureScaled 8.2, drawTextureScaledAspect 6.8, drawRectBorder 0.8
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|9.8|ZeD_Window|drawRect 7.2, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|3.8|ZeD_TabFindField|drawRect 3.5, drawRectBorder 0.2
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|TM|25.9|MeasureStringX
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
LOG  : Lua          f:12730> ZEDQA pnow CEN|skills|TM|16.8|getFontHeight
LOG  : Lua          f:13393> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.333|p95=15.0|worst=17
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|frames=600|frameMs=8.33|sumPreRender=1.11
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.383 ms/frame|0.25 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.260 ms/frame|0.25 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.137 ms/frame|1.00 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.125 ms/frame|0.25 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.048 ms/frame|0.25 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.033 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.033 ms/frame|0.25 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.018 ms/frame|0.75 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.013 ms/frame|0.25 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.008 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.007 ms/frame|0.25 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13993> ZEDQA pnow PROF|equip|0.003 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=147.0|ISUIElement draw calls per frame=8.0|TM calls per frame=41.9
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|102.0|ZeD_Panel|drawRect 64.8, drawText 18.8, drawTextureScaled 9.2, drawTextureScaledAspect 8.5, drawRectBorder 0.8
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|25.8|ZeD_BeltHUD|drawRect 20.0, drawTextureScaledAspect 3.8, drawText 2.0
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|10.0|ZeD_Window|drawRect 7.5, drawRectBorder 1.5, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|4.0|ZeD_WindowOverlay|drawRect 3.5, drawRectBorder 0.5
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|3.8|ZeD_TabFindField|drawRect 3.5, drawRectBorder 0.2
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.2
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|UIE|6.0|ZeD_Panel|drawTextureScaledUniform 4.2, setStencilRect 1.8
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|UIE|1.2|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|TM|22.7|MeasureStringX
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
LOG  : Lua          f:14233> ZEDQA pnow CEN|equip|TM|19.0|getFontHeight
LOG  : Lua          f:14245> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14245> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14623> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:14623> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14623> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:14833> ZEDQA perf char loot        avg=8.33ms/tick max=12ms
LOG  : Lua          f:15043> ZEDQA perf char equip       avg=8.33ms/tick max=12ms
LOG  : Lua          f:15253> ZEDQA perf char health      avg=8.29ms/tick max=12ms
LOG  : Lua          f:15463> ZEDQA perf char thermal     avg=8.33ms/tick max=12ms
LOG  : Lua          f:15673> ZEDQA perf char identity    avg=8.38ms/tick max=17ms
LOG  : Lua          f:15883> ZEDQA perf char journal     avg=8.33ms/tick max=13ms
LOG  : Lua          f:16093> ZEDQA perf char skills      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16303> ZEDQA perf world craft      avg=8.33ms/tick max=11ms
LOG  : Lua          f:16513> ZEDQA perf world build      avg=8.33ms/tick max=12ms
LOG  : Lua          f:16723> ZEDQA perf world maps       avg=8.33ms/tick max=12ms
LOG  : Lua          f:16933> ZEDQA perf world forage     avg=8.34ms/tick max=12ms
LOG  : Lua          f:17143> ZEDQA perf world animals    avg=8.33ms/tick max=12ms
LOG  : Lua          f:17353> ZEDQA perf world loot       avg=8.33ms/tick max=12ms
LOG  : Lua          f:17353> ZEDQA perf world craft build: 3 elements, 0.00 ms per build
LOG  : Lua          f:17353> ZEDQA perf done
```

## perf_micro.lua (pmic, PASS)

```
LOG  : Lua          f:17833> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:17833> [ZeD.QA] windows reset (R)
LOG  : Lua          f:17833> ZEDQA pmic start 20 tests, 400 calls x 120 frames
LOG  : Lua          f:17833> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:18313> ZEDQA pmic MIC|rect wrapper|0.73 us per call
LOG  : Lua          f:18793> ZEDQA pmic MIC|rect java|0.31 us per call
LOG  : Lua          f:19273> ZEDQA pmic MIC|rect java cached|0.21 us per call
LOG  : Lua          f:19753> ZEDQA pmic MIC|text wrapper|3.60 us per call
LOG  : Lua          f:20233> ZEDQA pmic MIC|text java|0.31 us per call
LOG  : Lua          f:20713> ZEDQA pmic MIC|tex aspect wrapper|1.81 us per call
LOG  : Lua          f:21193> ZEDQA pmic MIC|tex aspect java|0.12 us per call
LOG  : Lua          f:21673> ZEDQA pmic MIC|measure TM|0.85 us per call
LOG  : Lua          f:22153> ZEDQA pmic MIC|text lean (ZeD classes)|1.94 us per call
LOG  : Lua          f:22633> ZEDQA pmic MIC|text lean, 16 letters|1.69 us per call
LOG  : Lua          f:23113> ZEDQA pmic MIC|rect lean (ZeD classes)|0.65 us per call
LOG  : Lua          f:23593> ZEDQA pmic MIC|Text.zoomOf|0.52 us per call
LOG  : Lua          f:24073> ZEDQA pmic MIC|Text.scriptSwap|0.88 us per call
LOG  : Lua          f:24553> ZEDQA pmic MIC|Text.width|3.62 us per call
LOG  : Lua          f:25033> ZEDQA pmic MIC|T.px|0.27 us per call
LOG  : Lua          f:25513> ZEDQA pmic MIC|ZeD.tr|1.21 us per call
LOG  : Lua          f:25993> ZEDQA pmic MIC|Safe.on|0.38 us per call
LOG  : Lua          f:26472> ZEDQA pmic MIC|Safe.guard of an empty function|0.46 us per call
LOG  : Lua          f:26952> ZEDQA pmic MIC|pcall of a new closure|0.15 us per call
LOG  : Lua          f:27432> ZEDQA pmic MIC|empty loop|0.06 us per call
LOG  : Lua          f:27432> ZEDQA pmic DONE
```

## perf_fnprof_now.lua (pfn, PASS)

```
LOG  : Lua          f:27913> [ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=19 missing=get
LOG  : Lua          f:27913> [ZeD.QA] windows reset (R)
LOG  : Lua          f:27913> ZEDQA pfn start
LOG  : Lua          f:27913> [ZeD.QA] run #7 ok=true
LOG  : Lua          f:27947> ZEDQA pfn wrapped 1358 functions
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|frames=600
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|1.222 ms/frame|4.2 calls/frame|Safe.guard
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.487 ms/frame|0.5 calls/frame|IR.renderItemList
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.158 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.143 ms/frame|0.5 calls/frame|Window._drawTop
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.132 ms/frame|0.5 calls/frame|Window._drawFrame
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.118 ms/frame|0.5 calls/frame|Window._drawHelpLine
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.097 ms/frame|0.5 calls/frame|A.drawGrowBox
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.088 ms/frame|0.5 calls/frame|Window._drawTitleBar
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.085 ms/frame|0.5 calls/frame|A.drawResizeRidges
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.078 ms/frame|59.2 calls/frame|Panel.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|0.5 calls/frame|CT.draw
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.065 ms/frame|3.5 calls/frame|TP.drawTab
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|99.0 calls/frame|T.px
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|1.8 calls/frame|M.drawIconButton
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.058 ms/frame|1.2 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.053 ms/frame|3.5 calls/frame|TP.drawIcon
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.047 ms/frame|2.8 calls/frame|A.borderRounded
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.040 ms/frame|2.5 calls/frame|Surface.fill
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|0.9 calls/frame|Window._watchBoxes
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|0.5 calls/frame|CT.layout
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|23.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|1.5 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.032 ms/frame|26.0 calls/frame|Window.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|1.0 calls/frame|M.drawButton
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.027 ms/frame|0.5 calls/frame|A.drawCloseBox
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.025 ms/frame|4.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.023 ms/frame|8.2 calls/frame|Panel.drawText
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.022 ms/frame|10.8 calls/frame|Safe.on
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.022 ms/frame|0.2 calls/frame|Window.update
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.022 ms/frame|0.5 calls/frame|M.drawBand
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.020 ms/frame|15.4 calls/frame|TM.MeasureStringX
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.020 ms/frame|10.8 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.020 ms/frame|0.5 calls/frame|IR.headFit
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.017 ms/frame|7.9 calls/frame|ZeD.tr
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.017 ms/frame|2.8 calls/frame|A.drawDividerH
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|0.5 calls/frame|Window._keepOverlayLast
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|0.2 calls/frame|M.drawCategoryRow
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|2.0 calls/frame|M.buttonW
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|1.5 calls/frame|Window.drawRectBorder
LOG  : Lua          f:28647> ZEDQA pfn FPROF|pair_loot|0.015 ms/frame|1.5 calls/frame|BeltHUD.wanted
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|99.0 calls/frame|0.060 ms/frame|T.px
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|59.2 calls/frame|0.078 ms/frame|Panel.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|26.0 calls/frame|0.032 ms/frame|Window.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|24.2 calls/frame|0.013 ms/frame|Safe.pieceOff
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|23.8 calls/frame|0.035 ms/frame|Overlay.drawRect
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|15.4 calls/frame|0.020 ms/frame|TM.MeasureStringX
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|12.4 calls/frame|0.008 ms/frame|ZeD.windowsFor
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|11.5 calls/frame|0.013 ms/frame|Panel.addHitZone
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|10.8 calls/frame|0.008 ms/frame|Window.titleBarHeight
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|10.8 calls/frame|0.022 ms/frame|Safe.on
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|10.8 calls/frame|0.020 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|9.2 calls/frame|0.002 ms/frame|IR.modelGen
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|0.010 ms/frame|TM.getFontHeight
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|8.2 calls/frame|0.023 ms/frame|Panel.drawText
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|8.2 calls/frame|0.005 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|7.9 calls/frame|0.017 ms/frame|ZeD.tr
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|7.5 calls/frame|0.003 ms/frame|Det.getMode
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|5.5 calls/frame|0.005 ms/frame|T.line
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|5.5 calls/frame|0.003 ms/frame|Focus.liveZone
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|5.5 calls/frame|0.000 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|5.1 calls/frame|0.002 ms/frame|Settings.lite
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|4.8 calls/frame|0.007 ms/frame|A.lineJo
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|4.8 calls/frame|0.003 ms/frame|Scale.root
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|4.2 calls/frame|1.222 ms/frame|Safe.guard
LOG  : Lua          f:28647> ZEDQA pfn FCALLS|pair_loot|4.2 calls/frame|0.005 ms/frame|M.lite
LOG  : Lua          f:28657> ZEDQA pfn card opened true
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|frames=600
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|1.263 ms/frame|4.2 calls/frame|Safe.guard
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.495 ms/frame|0.5 calls/frame|IR.renderItemList
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.190 ms/frame|0.2 calls/frame|ItemCard.renderBody
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.160 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.138 ms/frame|0.5 calls/frame|Window._drawTop
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.132 ms/frame|0.5 calls/frame|Window._drawFrame
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.108 ms/frame|0.5 calls/frame|Window._drawHelpLine
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.100 ms/frame|0.5 calls/frame|Window._drawTitleBar
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.088 ms/frame|2.2 calls/frame|M.drawIconButton
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.083 ms/frame|0.5 calls/frame|CT.draw
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.075 ms/frame|0.5 calls/frame|A.drawGrowBox
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.070 ms/frame|120.8 calls/frame|T.px
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.068 ms/frame|0.5 calls/frame|A.drawResizeRidges
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.067 ms/frame|60.0 calls/frame|Panel.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.067 ms/frame|3.5 calls/frame|TP.drawTab
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.058 ms/frame|1.2 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.053 ms/frame|3.8 calls/frame|A.borderRounded
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.048 ms/frame|3.0 calls/frame|Surface.fill
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.047 ms/frame|3.5 calls/frame|TP.drawIcon
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.047 ms/frame|0.9 calls/frame|Window._watchBoxes
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.043 ms/frame|1.2 calls/frame|M.drawFactsRow
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.042 ms/frame|0.2 calls/frame|Window.update
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.040 ms/frame|1.2 calls/frame|M.drawButton
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.040 ms/frame|5.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.038 ms/frame|0.2 calls/frame|M.drawCardBackBar
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.033 ms/frame|0.2 calls/frame|M.drawCardFlagStrip
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.028 ms/frame|0.5 calls/frame|CT.layout
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.028 ms/frame|0.5 calls/frame|M.drawBand
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.028 ms/frame|1.5 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.027 ms/frame|10.4 calls/frame|ZeD.tr
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.027 ms/frame|23.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.025 ms/frame|19.7 calls/frame|TM.MeasureStringX
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.023 ms/frame|0.5 calls/frame|IR.headFit
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.023 ms/frame|26.8 calls/frame|Window.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.022 ms/frame|11.2 calls/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.022 ms/frame|15.0 calls/frame|ItemCard.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.022 ms/frame|0.5 calls/frame|A.drawCloseBox
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.022 ms/frame|0.8 calls/frame|A.drawFlagChip
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.020 ms/frame|10.8 calls/frame|Safe.on
LOG  : Lua          f:29347> ZEDQA pfn FPROF|card|0.020 ms/frame|1.5 calls/frame|BeltHUD.wanted
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|120.8 calls/frame|0.070 ms/frame|T.px
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|60.0 calls/frame|0.067 ms/frame|Panel.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|26.8 calls/frame|0.023 ms/frame|Window.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|24.2 calls/frame|0.008 ms/frame|Safe.pieceOff
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|23.8 calls/frame|0.027 ms/frame|Overlay.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|19.7 calls/frame|0.025 ms/frame|TM.MeasureStringX
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|15.0 calls/frame|0.022 ms/frame|ItemCard.drawRect
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|12.4 calls/frame|0.008 ms/frame|ZeD.windowsFor
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|11.5 calls/frame|0.013 ms/frame|Panel.addHitZone
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|11.2 calls/frame|0.022 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|11.1 calls/frame|0.012 ms/frame|Window.titleBarHeight
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|10.8 calls/frame|0.020 ms/frame|Safe.on
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|10.4 calls/frame|0.027 ms/frame|ZeD.tr
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|9.2 calls/frame|0.003 ms/frame|IR.modelGen
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|8.8 calls/frame|0.007 ms/frame|TM.getFontHeight
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|8.2 calls/frame|0.008 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|8.0 calls/frame|0.017 ms/frame|Panel.drawText
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|7.5 calls/frame|0.000 ms/frame|Det.getMode
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|6.8 calls/frame|0.008 ms/frame|T.line
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|6.1 calls/frame|0.012 ms/frame|Settings.lite
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|5.5 calls/frame|0.005 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|5.5 calls/frame|0.005 ms/frame|Focus.liveZone
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|5.2 calls/frame|0.007 ms/frame|Text.measureEpoch
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|5.0 calls/frame|0.040 ms/frame|A.drawPxIcon
LOG  : Lua          f:29347> ZEDQA pfn FCALLS|card|5.0 calls/frame|0.010 ms/frame|M.lite
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|frames=600
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|1.515 ms/frame|4.2 calls/frame|Safe.guard
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.492 ms/frame|0.5 calls/frame|IR.renderItemList
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.163 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.143 ms/frame|0.5 calls/frame|Window._drawTop
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.140 ms/frame|0.5 calls/frame|Window._drawFrame
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.125 ms/frame|106.5 calls/frame|Panel.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.125 ms/frame|4.0 calls/frame|M.drawIconButton
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.107 ms/frame|0.5 calls/frame|Window._drawTitleBar
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.107 ms/frame|0.5 calls/frame|Window._drawHelpLine
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.105 ms/frame|0.2 calls/frame|MapsSurvey.drawMap
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.085 ms/frame|0.5 calls/frame|A.drawGrowBox
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.075 ms/frame|0.5 calls/frame|A.drawResizeRidges
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.072 ms/frame|120.6 calls/frame|T.px
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.067 ms/frame|5.0 calls/frame|A.borderRounded
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.067 ms/frame|0.5 calls/frame|CT.draw
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.060 ms/frame|3.5 calls/frame|TP.drawTab
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.057 ms/frame|1.2 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.053 ms/frame|0.8 calls/frame|A.drawRadio
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.052 ms/frame|2.8 calls/frame|Surface.fill
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.043 ms/frame|24.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.035 ms/frame|3.5 calls/frame|TP.drawIcon
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.033 ms/frame|5.0 calls/frame|A.mouseIn
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.032 ms/frame|18.4 calls/frame|TM.MeasureStringX
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.032 ms/frame|26.2 calls/frame|Window.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.032 ms/frame|1.5 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.032 ms/frame|0.9 calls/frame|Window._watchBoxes
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.032 ms/frame|23.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.028 ms/frame|9.8 calls/frame|Panel.drawText
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.027 ms/frame|0.2 calls/frame|Window.update
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.027 ms/frame|0.5 calls/frame|CT.layout
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.027 ms/frame|0.5 calls/frame|IR.headFit
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.025 ms/frame|10.8 calls/frame|Safe.on
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.025 ms/frame|4.2 calls/frame|A.drawPxIcon
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.025 ms/frame|1.0 calls/frame|M.drawButton
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.023 ms/frame|12.9 calls/frame|ZeD.tr
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.022 ms/frame|0.5 calls/frame|A.drawCloseBox
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.022 ms/frame|1.8 calls/frame|A.drawTextRight
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.022 ms/frame|0.8 calls/frame|M.drawBand
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.020 ms/frame|3.5 calls/frame|A.drawDividerH
LOG  : Lua          f:30047> ZEDQA pfn FPROF|maps|0.017 ms/frame|0.2 calls/frame|BeltHUD._layoutCached
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|120.6 calls/frame|0.072 ms/frame|T.px
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|106.5 calls/frame|0.125 ms/frame|Panel.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|26.2 calls/frame|0.032 ms/frame|Window.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|24.2 calls/frame|0.043 ms/frame|Safe.pieceOff
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|23.8 calls/frame|0.032 ms/frame|Overlay.drawRect
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|18.4 calls/frame|0.032 ms/frame|TM.MeasureStringX
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|12.9 calls/frame|0.023 ms/frame|ZeD.tr
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|12.5 calls/frame|0.017 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|12.4 calls/frame|0.017 ms/frame|ZeD.windowsFor
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|11.5 calls/frame|0.013 ms/frame|Panel.addHitZone
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|10.9 calls/frame|0.007 ms/frame|Window.titleBarHeight
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|10.8 calls/frame|0.025 ms/frame|Safe.on
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|10.8 calls/frame|0.010 ms/frame|TM.getFontHeight
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|9.8 calls/frame|0.028 ms/frame|Panel.drawText
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|9.2 calls/frame|0.003 ms/frame|IR.modelGen
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|8.2 calls/frame|0.010 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|7.8 calls/frame|0.002 ms/frame|Det.getMode
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|7.4 calls/frame|0.010 ms/frame|Settings.lite
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|7.0 calls/frame|0.007 ms/frame|T.line
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|6.5 calls/frame|0.003 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|6.5 calls/frame|0.015 ms/frame|M.lite
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|6.2 calls/frame|0.007 ms/frame|Focus.liveZone
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|6.0 calls/frame|0.008 ms/frame|Focus.cuesVisible
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|5.5 calls/frame|0.005 ms/frame|Scale.root
LOG  : Lua          f:30047> ZEDQA pfn FCALLS|maps|5.0 calls/frame|0.067 ms/frame|A.borderRounded
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|frames=600
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|1.458 ms/frame|4.2 calls/frame|Safe.guard
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.483 ms/frame|0.5 calls/frame|IR.renderItemList
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.155 ms/frame|0.2 calls/frame|BeltHUD._prerender
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.152 ms/frame|0.5 calls/frame|Window._drawFrame
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.143 ms/frame|0.2 calls/frame|Craft.render
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.118 ms/frame|0.5 calls/frame|Window._drawTop
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.105 ms/frame|0.5 calls/frame|Window._drawTitleBar
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.090 ms/frame|0.2 calls/frame|Craft.renderBand
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.082 ms/frame|0.5 calls/frame|Window._drawHelpLine
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.080 ms/frame|72.5 calls/frame|Panel.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.068 ms/frame|0.5 calls/frame|A.drawGrowBox
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.068 ms/frame|0.5 calls/frame|CT.draw
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.067 ms/frame|112.8 calls/frame|T.px
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.062 ms/frame|3.0 calls/frame|Surface.fill
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.060 ms/frame|0.5 calls/frame|A.drawResizeRidges
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.055 ms/frame|3.5 calls/frame|TP.drawTab
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.050 ms/frame|0.9 calls/frame|Window._watchBoxes
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.050 ms/frame|0.8 calls/frame|M.drawBand
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.048 ms/frame|1.8 calls/frame|M.drawIconButton
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.047 ms/frame|1.2 calls/frame|BeltHUD._drawBox
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.047 ms/frame|3.0 calls/frame|A.borderRounded
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.042 ms/frame|24.2 calls/frame|Safe.pieceOff
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.042 ms/frame|3.5 calls/frame|TP.drawIcon
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.038 ms/frame|10.8 calls/frame|Safe.on
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.038 ms/frame|1.5 calls/frame|BeltHUD._drawButton
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.037 ms/frame|1.2 calls/frame|M.drawButton
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.037 ms/frame|0.5 calls/frame|CT.layout
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.035 ms/frame|11.7 calls/frame|ZeD.tr
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.030 ms/frame|10.0 calls/frame|Panel.drawText
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.030 ms/frame|1.0 calls/frame|A.surfaceFill
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.030 ms/frame|18.2 calls/frame|TM.MeasureStringX
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.028 ms/frame|0.5 calls/frame|M.drawPopupMenu
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.028 ms/frame|27.0 calls/frame|Window.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.027 ms/frame|0.2 calls/frame|Window.update
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.027 ms/frame|0.2 calls/frame|Craft.renderStaticHeader
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.027 ms/frame|4.0 calls/frame|A.drawPxIcon
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.025 ms/frame|1.5 calls/frame|BeltHUD.wanted
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.023 ms/frame|0.5 calls/frame|Surface.drawBody
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.023 ms/frame|23.8 calls/frame|Overlay.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FPROF|craft|0.020 ms/frame|3.5 calls/frame|TP.colorSet
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|112.8 calls/frame|0.067 ms/frame|T.px
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|72.5 calls/frame|0.080 ms/frame|Panel.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|27.0 calls/frame|0.028 ms/frame|Window.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|24.2 calls/frame|0.042 ms/frame|Safe.pieceOff
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|23.8 calls/frame|0.023 ms/frame|Overlay.drawRect
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|18.2 calls/frame|0.030 ms/frame|TM.MeasureStringX
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|12.4 calls/frame|0.013 ms/frame|ZeD.windowsFor
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|11.7 calls/frame|0.035 ms/frame|ZeD.tr
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|11.5 calls/frame|0.013 ms/frame|Panel.addHitZone
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|10.9 calls/frame|0.013 ms/frame|Window.titleBarHeight
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|10.8 calls/frame|0.038 ms/frame|Safe.on
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|10.8 calls/frame|0.008 ms/frame|Panel.drawTextureScaledAspect
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|10.2 calls/frame|0.007 ms/frame|TM.getFontHeight
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|10.0 calls/frame|0.030 ms/frame|Panel.drawText
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|9.2 calls/frame|0.002 ms/frame|IR.modelGen
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|8.2 calls/frame|0.003 ms/frame|Panel.drawTextureScaled
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|8.1 calls/frame|0.013 ms/frame|Craft.refreshRow
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|7.5 calls/frame|0.008 ms/frame|Det.getMode
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|6.0 calls/frame|0.007 ms/frame|T.line
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|5.8 calls/frame|0.005 ms/frame|Focus.liveZone
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|5.5 calls/frame|0.003 ms/frame|Focus.getFocusedWindow
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|5.5 calls/frame|0.003 ms/frame|A.lineJo
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|5.4 calls/frame|0.003 ms/frame|Settings.lite
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|5.3 calls/frame|0.003 ms/frame|Scale.root
LOG  : Lua          f:30747> ZEDQA pfn FCALLS|craft|4.8 calls/frame|0.008 ms/frame|ZeD.btnCase
LOG  : Lua          f:30787> ZEDQA pfn DONE
```
