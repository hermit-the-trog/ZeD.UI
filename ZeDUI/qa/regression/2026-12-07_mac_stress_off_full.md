# Mac laptop, off, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:35, manifest perf_stress_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | stress_probe.lua | sst | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 125 |
| 6 | suite_perf.lua | perf | PASS | 33 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:193> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:193> [ZeD.QA] FPS readout on
LOG  : Lua          f:193> [ZeD.QA] windows reset (R)
LOG  : Lua          f:193> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:193> ZEDQA pre start
LOG  : Lua          f:193> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:194> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:253> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:253> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:253> ZEDQA layout pre default
LOG  : Lua          f:253> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:253> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:253> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:253> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:253> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:553> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:553> [ZeD.QA] windows reset (R)
LOG  : Lua          f:553> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:553> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:558> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:883> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:883> [ZeD.QA] windows reset (R)
LOG  : Lua          f:883> ZEDQA pnw pinned both windows
LOG  : Lua          f:883> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:903> ZEDQA pnw DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1213> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1213> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1213> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1213> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1273> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:1573> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1573> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1573> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:1573> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2236> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.337|p95=11.0|worst=13
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|frames=600|frameMs=8.33|top-level=27 elements=828|sum=0.53 ms/frame
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.228 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.043 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.043 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.042 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.013 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|ZeD_MMWindow update 745x455 d1 vis=true Project Zomboid
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.007 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:2836> ZEDQA pnow UIE|hud|0.005 ms/frame|0.50 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=55.0|ISUIElement draw calls per frame=5.0|TM calls per frame=14.5
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|LEAN|51.9|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.6, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|UIE|1.5|WaterMarkUI|drawTextRight 1.5
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|TM|9.0|MeasureStringX
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3076> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:3740> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=10.335|p95=14.0|worst=18
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=10.08|sumPreRender=2.36
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|1.502 ms/frame|1.21 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.325 ms/frame|2.42 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.203 ms/frame|1.21 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.195 ms/frame|1.21 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.107 ms/frame|2.42 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.020 ms/frame|0.19 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.018 ms/frame|1.21 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|1.21 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.42 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.21 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.21 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.10 calls/frame|ISUI3DModel update 248x248 d1
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.10 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4340> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.39 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=291.1|ISUIElement draw calls per frame=9.2|TM calls per frame=107.8
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|LEAN|189.9|ZeD_Panel|drawRect 108.5, drawText 34.5, drawTextureScaledAspect 25.9, drawTextureScaled 17.3, drawRectBorder 3.7
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|LEAN|63.5|ZeD_BeltHUD|drawRect 44.4, drawTextureScaledAspect 9.2, drawTextureScaled 4.9, drawText 4.9
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|LEAN|24.0|ZeD_Window|drawRect 17.9, drawRectBorder 3.7, drawText 1.2, drawTextureScaledAspect 1.2
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|LEAN|9.9|ZeD_WindowOverlay|drawRect 8.6, drawRectBorder 1.2
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|LEAN|3.7|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 1.2, drawTextureScaledAspect 0.6
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|UIE|3.1|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|UIE|3.1|ZeD_Panel|setStencilRect 3.1
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|UIE|1.8|WaterMarkUI|drawTextRight 1.8
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|UIE|1.2|ZeD_BeltHUD|setStencilRect 1.2
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|TM|86.8|MeasureStringX
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|TM|0.6|MeasureStringY
LOG  : Lua          f:4580> ZEDQA pnow CEN|pair_loot|TM|20.4|getFontHeight
LOG  : Lua          f:4584> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5245> ZEDQA pnow FRAME|card|frames=600|avgMs=10.163|p95=15.0|worst=17
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|frames=600|frameMs=9.94|sumPreRender=2.72
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|1.500 ms/frame|1.19 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.345 ms/frame|0.60 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.335 ms/frame|2.39 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.153 ms/frame|0.60 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.083 ms/frame|0.60 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.080 ms/frame|1.19 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.062 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.055 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.033 ms/frame|1.19 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.020 ms/frame|0.60 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.018 ms/frame|0.60 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.015 ms/frame|0.10 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.012 ms/frame|1.19 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5845> ZEDQA pnow PROF|card|0.008 ms/frame|0.60 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=350.6|ISUIElement draw calls per frame=10.6|TM calls per frame=120.5
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|194.4|ZeD_Panel|drawRect 111.2, drawText 34.4, drawTextureScaledAspect 27.5, drawTextureScaled 17.5, drawRectBorder 3.8
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|64.4|ZeD_BeltHUD|drawRect 45.0, drawTextureScaledAspect 9.4, drawTextureScaled 5.0, drawText 5.0
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|51.2|ZeD_ItemCard|drawRect 37.5, drawText 11.9, drawTextureScaledAspect 1.9
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|26.2|ZeD_Window|drawRect 20.0, drawRectBorder 3.8, drawText 1.2, drawTextureScaledAspect 1.2
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|10.6|ZeD_WindowOverlay|drawRect 8.8, drawRectBorder 1.2, drawText 0.6
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|LEAN|3.8|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 1.2, drawTextureScaledAspect 0.6
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|UIE|3.8|ZeD_Panel|setStencilRect 3.8
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|UIE|3.1|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|UIE|1.9|WaterMarkUI|drawTextRight 1.9
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|UIE|1.2|ZeD_BeltHUD|setStencilRect 1.2
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|UIE|0.6|ZeD_ItemCard|setStencilRect 0.6
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|TM|98.6|MeasureStringX
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|TM|0.6|MeasureStringY
LOG  : Lua          f:6085> ZEDQA pnow CEN|card|TM|21.2|getFontHeight
LOG  : Lua          f:6748> ZEDQA pnow FRAME|maps|frames=600|avgMs=11.070|p95=16.0|worst=19
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|frames=600|frameMs=11.00|sumPreRender=3.30
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.880 ms/frame|0.66 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.812 ms/frame|0.66 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.428 ms/frame|0.66 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.340 ms/frame|2.64 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.287 ms/frame|0.66 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.138 ms/frame|0.66 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.117 ms/frame|0.66 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.093 ms/frame|1.98 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.083 ms/frame|0.66 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.082 ms/frame|0.66 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.018 ms/frame|0.10 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.015 ms/frame|0.66 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.010 ms/frame|1.32 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7348> ZEDQA pnow PROF|maps|0.008 ms/frame|0.66 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=459.1|ISUIElement draw calls per frame=35.9|TM calls per frame=137.9
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|LEAN|342.9|ZeD_Panel|drawRect 240.1, drawText 43.7, drawTextureScaledAspect 34.5, drawTextureScaled 19.7, drawRectBorder 4.9
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|LEAN|72.5|ZeD_BeltHUD|drawRect 50.7, drawTextureScaledAspect 10.6, drawTextureScaled 5.6, drawText 5.6
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|LEAN|28.2|ZeD_Window|drawRect 21.1, drawRectBorder 4.2, drawText 1.4, drawTextureScaledAspect 1.4
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|LEAN|11.3|ZeD_WindowOverlay|drawRect 9.9, drawRectBorder 1.4
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|LEAN|4.2|ZeD_ErrorNotice|drawRect 2.1, drawRectBorder 1.4, drawTextureScaledAspect 0.7
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|UIE|24.6|ZeD_WorldMap|drawRect 20.4, drawText 2.1, drawRectBorder 1.4, setStencilRect 0.7
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|UIE|4.2|ZeD_Panel|setStencilRect 4.2
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|UIE|3.5|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|UIE|2.1|WaterMarkUI|drawTextRight 2.1
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|UIE|1.4|ZeD_BeltHUD|setStencilRect 1.4
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|TM|107.6|MeasureStringX
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|TM|0.7|MeasureStringY
LOG  : Lua          f:7588> ZEDQA pnow CEN|maps|TM|29.6|getFontHeight
LOG  : Lua          f:8251> ZEDQA pnow FRAME|craft|frames=600|avgMs=10.408|p95=15.0|worst=43
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|frames=600|frameMs=9.60|sumPreRender=2.69
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.760 ms/frame|0.58 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.712 ms/frame|0.58 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.375 ms/frame|0.58 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.327 ms/frame|2.31 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.108 ms/frame|0.58 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.103 ms/frame|0.58 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.082 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.077 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.065 ms/frame|1.73 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.035 ms/frame|0.58 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.013 ms/frame|0.58 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8851> ZEDQA pnow PROF|craft|0.008 ms/frame|0.58 calls/frame|ZeD_SearchField prerender 527x54 d2
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=330.5|ISUIElement draw calls per frame=10.9|TM calls per frame=130.4
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|219.9|ZeD_Panel|drawRect 127.5, drawText 41.7, drawTextureScaledAspect 30.2, drawTextureScaled 16.9, drawRectBorder 3.6
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|62.2|ZeD_BeltHUD|drawRect 43.5, drawTextureScaledAspect 9.1, drawTextureScaled 4.8, drawText 4.8
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|26.0|ZeD_Window|drawRect 19.9, drawRectBorder 3.6, drawText 1.2, drawTextureScaledAspect 1.2
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|9.7|ZeD_WindowOverlay|drawRect 8.5, drawRectBorder 1.2
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|9.1|ZeD_SearchField|drawRect 8.5, drawRectBorder 0.6
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|LEAN|3.6|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 1.2, drawTextureScaledAspect 0.6
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|UIE|4.2|ZeD_Panel|setStencilRect 4.2
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|UIE|3.0|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|UIE|1.8|WaterMarkUI|drawTextRight 1.8
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|UIE|1.2|ZeD_BeltHUD|setStencilRect 1.2
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|UIE|0.6|ISTextEntryBox|drawText 0.6
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|TM|101.4|MeasureStringX
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|TM|0.6|MeasureStringY
LOG  : Lua          f:9091> ZEDQA pnow CEN|craft|TM|28.4|getFontHeight
LOG  : Lua          f:9754> ZEDQA pnow FRAME|health|frames=600|avgMs=10.392|p95=15.0|worst=18
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|frames=600|frameMs=10.41|sumPreRender=3.30
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.893 ms/frame|0.62 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.855 ms/frame|0.62 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.720 ms/frame|0.62 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.378 ms/frame|2.50 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.142 ms/frame|0.62 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.090 ms/frame|0.62 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.075 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.063 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.045 ms/frame|1.88 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.015 ms/frame|0.10 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.010 ms/frame|0.62 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.008 ms/frame|2.50 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.008 ms/frame|0.10 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10354> ZEDQA pnow PROF|health|0.007 ms/frame|1.25 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=389.5|ISUIElement draw calls per frame=10.9|TM calls per frame=185.3
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|LEAN|283.6|ZeD_Panel|drawRect 171.3, drawText 59.0, drawTextureScaledAspect 27.0, drawTextureScaled 20.5, drawRectBorder 5.8
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|LEAN|66.1|ZeD_BeltHUD|drawRect 46.2, drawTextureScaledAspect 9.6, drawTextureScaled 5.1, drawText 5.1
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|LEAN|25.7|ZeD_Window|drawRect 19.2, drawRectBorder 3.8, drawText 1.3, drawTextureScaledAspect 1.3
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|LEAN|10.3|ZeD_WindowOverlay|drawRect 9.0, drawRectBorder 1.3
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|LEAN|3.8|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 1.3, drawTextureScaledAspect 0.6
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|UIE|4.5|ZeD_Panel|setStencilRect 4.5
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|UIE|3.2|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|UIE|1.9|WaterMarkUI|drawTextRight 1.9
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|UIE|1.3|ZeD_BeltHUD|setStencilRect 1.3
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|TM|107.7|MeasureStringX
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
LOG  : Lua          f:10594> ZEDQA pnow CEN|health|TM|77.0|getFontHeight
LOG  : Lua          f:11257> ZEDQA pnow FRAME|skills|frames=600|avgMs=10.248|p95=15.0|worst=18
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|frames=600|frameMs=10.30|sumPreRender=3.35
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.930 ms/frame|0.62 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.853 ms/frame|0.62 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.717 ms/frame|0.62 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.330 ms/frame|2.47 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.115 ms/frame|0.62 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.112 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.093 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.085 ms/frame|0.62 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.042 ms/frame|1.86 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.023 ms/frame|0.62 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.017 ms/frame|0.10 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.012 ms/frame|0.62 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:11857> ZEDQA pnow PROF|skills|0.010 ms/frame|0.62 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=403.4|ISUIElement draw calls per frame=11.4|TM calls per frame=158.2
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|289.4|ZeD_Panel|drawRect 174.2, drawText 65.2, drawTextureScaledAspect 26.6, drawTextureScaled 17.7, drawRectBorder 5.7
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|65.2|ZeD_BeltHUD|drawRect 45.6, drawTextureScaledAspect 9.5, drawTextureScaled 5.1, drawText 5.1
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|25.3|ZeD_Window|drawRect 19.0, drawRectBorder 3.8, drawText 1.3, drawTextureScaledAspect 1.3
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|10.1|ZeD_WindowOverlay|drawRect 8.9, drawRectBorder 1.3
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|9.5|ZeD_TabFindField|drawRect 8.9, drawRectBorder 0.6
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|LEAN|3.8|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 1.3, drawTextureScaledAspect 0.6
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|UIE|4.4|ZeD_Panel|setStencilRect 4.4
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|UIE|3.2|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|UIE|1.9|WaterMarkUI|drawTextRight 1.9
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|UIE|1.3|ZeD_BeltHUD|setStencilRect 1.3
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|UIE|0.6|ISTextEntryBox|drawText 0.6
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|TM|115.8|MeasureStringX
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|TM|0.6|MeasureStringY
LOG  : Lua          f:12097> ZEDQA pnow CEN|skills|TM|41.8|getFontHeight
LOG  : Lua          f:12760> ZEDQA pnow FRAME|equip|frames=600|avgMs=10.193|p95=15.0|worst=19
ERROR: General      f:13204 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_22
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|frames=600|frameMs=12.86|sumPreRender=4.16
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|1.127 ms/frame|0.75 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|1.103 ms/frame|0.75 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.833 ms/frame|0.75 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.452 ms/frame|2.99 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.148 ms/frame|0.75 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.137 ms/frame|0.75 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.102 ms/frame|0.75 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.095 ms/frame|0.75 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.062 ms/frame|2.24 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.030 ms/frame|0.75 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.022 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.020 ms/frame|0.75 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.017 ms/frame|0.75 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13360> ZEDQA pnow PROF|equip|0.012 ms/frame|0.75 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=598.7|ISUIElement draw calls per frame=32.2|TM calls per frame=195.1
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|432.2|ZeD_Panel|drawRect 267.8, drawText 85.7, drawTextureScaledAspect 43.7, drawTextureScaled 29.5, drawRectBorder 5.5
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|94.8|ZeD_BeltHUD|drawRect 66.3, drawTextureScaledAspect 13.8, drawTextureScaled 7.4, drawText 7.4
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|37.6|ZeD_Window|drawRect 28.4, drawRectBorder 5.5, drawText 1.8, drawTextureScaledAspect 1.8
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|14.7|ZeD_WindowOverlay|drawRect 12.9, drawRectBorder 1.8
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|13.8|ZeD_TabFindField|drawRect 12.9, drawRectBorder 0.9
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|LEAN|5.5|ZeD_ErrorNotice|drawRect 2.8, drawRectBorder 1.8, drawTextureScaledAspect 0.9
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|UIE|22.1|ZeD_Panel|drawTextureScaledUniform 15.7, setStencilRect 6.4
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|UIE|4.6|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|UIE|2.8|WaterMarkUI|drawTextRight 2.8
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|UIE|1.8|ZeD_BeltHUD|setStencilRect 1.8
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|TM|125.1|MeasureStringX
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
LOG  : Lua          f:13600> ZEDQA pnow CEN|equip|TM|69.1|getFontHeight
LOG  : Lua          f:13612> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:13612> ZEDQA pnow DONE
ERROR: General      f:13735 at CellLoader.DoTileObjectCreation     > CellLoader> missing tile vegetation_groundcover_01_19
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:13903> [ZeD.QA] state #6 speed=1 paused=false player=937,13042 grid=19 inCar=false vehicles=45 missing=get
LOG  : Lua          f:13903> [ZeD.QA] windows reset (R)
LOG  : Lua          f:13903> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:14113> ZEDQA perf char loot        avg=11.39ms/tick max=20ms
LOG  : Lua          f:14323> ZEDQA perf char equip       avg=12.58ms/tick max=17ms
LOG  : Lua          f:14533> ZEDQA perf char health      avg=12.47ms/tick max=19ms
LOG  : Lua          f:14743> ZEDQA perf char thermal     avg=13.49ms/tick max=18ms
LOG  : Lua          f:14953> ZEDQA perf char identity    avg=12.47ms/tick max=19ms
LOG  : Lua          f:15163> ZEDQA perf char journal     avg=12.22ms/tick max=17ms
LOG  : Lua          f:15373> ZEDQA perf char skills      avg=12.52ms/tick max=17ms
LOG  : Lua          f:15583> ZEDQA perf world craft      avg=11.81ms/tick max=26ms
LOG  : Lua          f:15793> ZEDQA perf world build      avg=12.87ms/tick max=19ms
LOG  : Lua          f:16003> ZEDQA perf world maps       avg=12.98ms/tick max=26ms
LOG  : Lua          f:16213> ZEDQA perf world forage     avg=11.87ms/tick max=16ms
LOG  : Lua          f:16423> ZEDQA perf world animals    avg=11.14ms/tick max=17ms
LOG  : Lua          f:16633> ZEDQA perf world loot       avg=10.98ms/tick max=17ms
LOG  : Lua          f:16633> ZEDQA perf world craft build: 9 elements, 0.03 ms per build
LOG  : Lua          f:16633> ZEDQA perf done
```
