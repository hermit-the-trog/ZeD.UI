# Mac laptop, before, lite style (v1.0.22)

zedqa_run_mac.py, started 2026-12-07 11:31, manifest perf_stress_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | stress_probe.lua | sst | PASS | 1 |
| 6 | perf_now.lua | pnow | PASS | 157 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:161> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:161> [ZeD.QA] FPS readout on
LOG  : Lua          f:161> [ZeD.QA] windows reset (R)
LOG  : Lua          f:161> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:161> ZEDQA pre start
LOG  : Lua          f:161> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:162> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:221> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:221> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:221> ZEDQA layout pre default
LOG  : Lua          f:221> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:221> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:221> ZEDQA pre ZeD version=1.0.22 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:221> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:221> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:521> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:521> [ZeD.QA] windows reset (R)
LOG  : Lua          f:521> ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:521> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:526> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:821> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:821> [ZeD.QA] windows reset (R)
LOG  : Lua          f:821> ZEDQA pnw pinned both windows
LOG  : Lua          f:821> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:841> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:1151> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1151> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1151> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:1151> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1181> ZEDQA stl DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1511> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1511> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1511> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1511> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:1571> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:1841> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1841> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1841> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:1841> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:2504> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.587|p95=11.0|worst=12
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|frames=600|frameMs=8.85|top-level=27 elements=820|sum=0.53 ms/frame
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.243 ms/frame|0.53 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.043 ms/frame|0.53 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.027 ms/frame|0.53 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.025 ms/frame|0.53 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.022 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.020 ms/frame|0.53 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.017 ms/frame|0.53 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.012 ms/frame|1.06 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.012 ms/frame|0.53 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.010 ms/frame|0.53 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.008 ms/frame|0.53 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.008 ms/frame|0.53 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.008 ms/frame|1.06 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.007 ms/frame|0.53 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|ZeD_MMWindow update 745x455 d1 vis=true Project Zomboid
LOG  : Lua          f:3104> ZEDQA pnow UIE|hud|0.007 ms/frame|0.53 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=42.7|ISUIElement draw calls per frame=4.3|TM calls per frame=15.4
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|LEAN|39.5|ZeD_BeltHUD|drawRect 17.1, drawRectBorder 10.7, drawTextureScaledAspect 7.5, drawText 4.3
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|LEAN|3.2|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 1.1, drawTextureScaledAspect 0.5
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|UIE|1.6|WaterMarkUI|drawTextRight 1.6
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|TM|9.5|MeasureStringX
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3344> ZEDQA pnow CEN|hud|TM|5.3|getFontHeight
LOG  : Lua          f:4008> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=11.780|p95=15.0|worst=18
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=11.97|sumPreRender=2.76
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|1.770 ms/frame|1.43 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.440 ms/frame|2.87 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.228 ms/frame|1.43 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.167 ms/frame|1.43 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.118 ms/frame|2.87 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.025 ms/frame|0.23 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.015 ms/frame|1.43 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.012 ms/frame|1.43 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.87 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.43 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.43 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.57 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.87 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4608> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.11 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=458.9|ISUIElement draw calls per frame=9.4|TM calls per frame=131.1
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|LEAN|271.2|ZeD_Panel|drawRect 175.4, drawText 40.6, drawTextureScaledAspect 30.4, drawTextureScaled 20.3, drawRectBorder 4.4
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|LEAN|66.0|ZeD_Window|drawRect 58.7, drawRectBorder 4.4, drawText 1.4, drawTextureScaledAspect 1.4
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|LEAN|63.8|ZeD_WindowOverlay|drawRect 62.4, drawRectBorder 1.4
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|LEAN|53.6|ZeD_BeltHUD|drawRect 23.2, drawRectBorder 14.5, drawTextureScaledAspect 10.2, drawText 5.8
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|LEAN|4.4|ZeD_ErrorNotice|drawRect 2.2, drawRectBorder 1.4, drawTextureScaledAspect 0.7
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|UIE|3.6|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|UIE|3.6|ZeD_Panel|setStencilRect 3.6
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|UIE|2.2|WaterMarkUI|drawTextRight 2.2
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|TM|106.4|MeasureStringX
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|TM|0.7|MeasureStringY
LOG  : Lua          f:4848> ZEDQA pnow CEN|pair_loot|TM|23.9|getFontHeight
LOG  : Lua          f:4852> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5513> ZEDQA pnow FRAME|card|frames=600|avgMs=12.540|p95=16.0|worst=19
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|frames=600|frameMs=12.46|sumPreRender=3.36
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|1.868 ms/frame|1.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.385 ms/frame|2.99 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.370 ms/frame|0.75 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.182 ms/frame|0.75 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.127 ms/frame|0.75 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.110 ms/frame|0.75 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.102 ms/frame|1.50 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.093 ms/frame|0.75 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.060 ms/frame|1.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.027 ms/frame|0.75 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.017 ms/frame|0.12 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.015 ms/frame|1.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.013 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6113> ZEDQA pnow PROF|card|0.007 ms/frame|0.75 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=557.3|ISUIElement draw calls per frame=11.6|TM calls per frame=153.2
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|290.6|ZeD_Panel|drawRect 188.1, drawText 42.4, drawTextureScaledAspect 33.9, drawTextureScaled 21.6, drawRectBorder 4.6
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|72.5|ZeD_Window|drawRect 64.8, drawRectBorder 4.6, drawText 1.5, drawTextureScaledAspect 1.5
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|68.6|ZeD_WindowOverlay|drawRect 66.3, drawRectBorder 1.5, drawText 0.8
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|64.0|ZeD_ItemCard|drawRect 49.3, drawText 14.6
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|57.0|ZeD_BeltHUD|drawRect 24.7, drawRectBorder 15.4, drawTextureScaledAspect 10.8, drawText 6.2
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|LEAN|4.6|ZeD_ErrorNotice|drawRect 2.3, drawRectBorder 1.5, drawTextureScaledAspect 0.8
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|UIE|4.6|ZeD_Panel|setStencilRect 4.6
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|UIE|3.9|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|UIE|2.3|WaterMarkUI|drawTextRight 2.3
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|UIE|0.8|ZeD_ItemCard|setStencilRect 0.8
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|TM|126.2|MeasureStringX
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|TM|0.8|MeasureStringY
LOG  : Lua          f:6353> ZEDQA pnow CEN|card|TM|26.2|getFontHeight
LOG  : Lua          f:7016> ZEDQA pnow FRAME|maps|frames=600|avgMs=14.335|p95=17.0|worst=30
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|frames=600|frameMs=14.15|sumPreRender=4.44
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|1.130 ms/frame|0.85 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|1.005 ms/frame|0.85 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.622 ms/frame|0.85 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.547 ms/frame|0.85 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.487 ms/frame|3.40 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.167 ms/frame|0.85 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.138 ms/frame|0.85 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.117 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.117 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.083 ms/frame|2.55 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.018 ms/frame|0.13 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.012 ms/frame|0.13 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.008 ms/frame|0.85 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7616> ZEDQA pnow PROF|maps|0.005 ms/frame|1.70 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=802.0|ISUIElement draw calls per frame=45.3|TM calls per frame=186.7
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|LEAN|561.5|ZeD_Panel|drawRect 426.4, drawText 57.4, drawTextureScaledAspect 45.3, drawTextureScaled 25.9, drawRectBorder 6.5
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|LEAN|85.1|ZeD_Window|drawRect 75.8, drawRectBorder 5.6, drawText 1.8, drawTextureScaledAspect 1.8
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|LEAN|81.4|ZeD_WindowOverlay|drawRect 79.6, drawRectBorder 1.8
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|LEAN|68.4|ZeD_BeltHUD|drawRect 29.6, drawRectBorder 18.5, drawTextureScaledAspect 13.0, drawText 7.4
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|LEAN|5.6|ZeD_ErrorNotice|drawRect 2.8, drawRectBorder 1.8, drawTextureScaledAspect 0.9
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|UIE|32.4|ZeD_WorldMap|drawRect 26.8, drawText 2.8, drawRectBorder 1.8, setStencilRect 0.9
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|UIE|5.6|ZeD_Panel|setStencilRect 5.6
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|UIE|4.6|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|UIE|2.8|WaterMarkUI|drawTextRight 2.8
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|TM|146.9|MeasureStringX
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|TM|0.9|MeasureStringY
LOG  : Lua          f:7856> ZEDQA pnow CEN|maps|TM|38.8|getFontHeight
LOG  : Lua          f:8519> ZEDQA pnow FRAME|craft|frames=600|avgMs=13.310|p95=17.0|worst=40
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|frames=600|frameMs=13.18|sumPreRender=3.73
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|1.042 ms/frame|0.79 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.978 ms/frame|0.79 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.510 ms/frame|0.79 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.442 ms/frame|3.17 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.172 ms/frame|0.79 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.155 ms/frame|0.79 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.132 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.102 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.092 ms/frame|2.38 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.038 ms/frame|0.79 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.018 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.013 ms/frame|0.79 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.012 ms/frame|1.58 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:9119> ZEDQA pnow PROF|craft|0.012 ms/frame|0.79 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=589.1|ISUIElement draw calls per frame=13.2|TM calls per frame=183.0
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|359.7|ZeD_Panel|drawRect 233.5, drawText 56.9, drawTextureScaledAspect 41.2, drawTextureScaled 23.1, drawRectBorder 5.0
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|78.4|ZeD_Window|drawRect 70.1, drawRectBorder 5.0, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|72.6|ZeD_WindowOverlay|drawRect 71.0, drawRectBorder 1.6
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|61.0|ZeD_BeltHUD|drawRect 26.4, drawRectBorder 16.5, drawTextureScaledAspect 11.6, drawText 6.6
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|12.4|ZeD_SearchField|drawRect 11.6, drawRectBorder 0.8
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|LEAN|5.0|ZeD_ErrorNotice|drawRect 2.5, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|UIE|5.8|ZeD_Panel|setStencilRect 5.8
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|UIE|4.1|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|UIE|2.5|WaterMarkUI|drawTextRight 2.5
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|TM|143.4|MeasureStringX
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|TM|0.8|MeasureStringY
LOG  : Lua          f:9359> ZEDQA pnow CEN|craft|TM|38.8|getFontHeight
LOG  : Lua          f:10022> ZEDQA pnow FRAME|health|frames=600|avgMs=13.920|p95=17.0|worst=20
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|frames=600|frameMs=14.16|sumPreRender=4.49
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|1.240 ms/frame|0.85 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|1.172 ms/frame|0.85 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.972 ms/frame|0.85 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.475 ms/frame|3.39 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.165 ms/frame|0.85 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.123 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.122 ms/frame|0.85 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.117 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.077 ms/frame|2.54 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.025 ms/frame|0.13 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.015 ms/frame|0.85 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.013 ms/frame|0.13 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.005 ms/frame|1.70 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10622> ZEDQA pnow PROF|health|0.003 ms/frame|0.85 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=696.7|ISUIElement draw calls per frame=13.3|TM calls per frame=261.6
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|LEAN|465.9|ZeD_Panel|drawRect 310.6, drawText 81.6, drawTextureScaledAspect 37.3, drawTextureScaled 28.4, drawRectBorder 8.0
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|LEAN|81.6|ZeD_Window|drawRect 72.8, drawRectBorder 5.3, drawText 1.8, drawTextureScaledAspect 1.8
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|LEAN|78.1|ZeD_WindowOverlay|drawRect 76.3, drawRectBorder 1.8
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|LEAN|65.7|ZeD_BeltHUD|drawRect 28.4, drawRectBorder 17.8, drawTextureScaledAspect 12.4, drawText 7.1
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|LEAN|5.3|ZeD_ErrorNotice|drawRect 2.7, drawRectBorder 1.8, drawTextureScaledAspect 0.9
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|UIE|6.2|ZeD_Panel|setStencilRect 6.2
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|UIE|4.4|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|UIE|2.7|WaterMarkUI|drawTextRight 2.7
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|TM|154.2|MeasureStringX
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|TM|0.9|MeasureStringY
LOG  : Lua          f:10862> ZEDQA pnow CEN|health|TM|106.5|getFontHeight
LOG  : Lua          f:11525> ZEDQA pnow FRAME|skills|frames=600|avgMs=14.550|p95=17.0|worst=24
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|frames=600|frameMs=13.99|sumPreRender=4.58
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|1.197 ms/frame|0.84 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|1.188 ms/frame|0.84 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.983 ms/frame|0.84 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.500 ms/frame|3.35 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.157 ms/frame|0.84 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.128 ms/frame|0.84 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.113 ms/frame|0.84 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.108 ms/frame|0.84 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.067 ms/frame|2.51 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.033 ms/frame|0.84 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.033 ms/frame|0.84 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.018 ms/frame|0.84 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.015 ms/frame|1.67 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:12125> ZEDQA pnow PROF|skills|0.013 ms/frame|0.84 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=691.6|ISUIElement draw calls per frame=13.9|TM calls per frame=221.7
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|453.3|ZeD_Panel|drawRect 295.5, drawText 89.3, drawTextureScaledAspect 36.4, drawTextureScaled 24.3, drawRectBorder 7.8
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|79.7|ZeD_Window|drawRect 71.1, drawRectBorder 5.2, drawText 1.7, drawTextureScaledAspect 1.7
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|76.3|ZeD_WindowOverlay|drawRect 74.5, drawRectBorder 1.7
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|64.1|ZeD_BeltHUD|drawRect 27.7, drawRectBorder 17.3, drawTextureScaledAspect 12.1, drawText 6.9
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|13.0|ZeD_TabFindField|drawRect 12.1, drawRectBorder 0.9
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|LEAN|5.2|ZeD_ErrorNotice|drawRect 2.6, drawRectBorder 1.7, drawTextureScaledAspect 0.9
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|UIE|6.1|ZeD_Panel|setStencilRect 6.1
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|UIE|4.3|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|UIE|2.6|WaterMarkUI|drawTextRight 2.6
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|UIE|0.9|ISTextEntryBox|drawText 0.9
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|TM|163.6|MeasureStringX
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|TM|0.9|MeasureStringY
LOG  : Lua          f:12365> ZEDQA pnow CEN|skills|TM|57.2|getFontHeight
LOG  : Lua          f:13028> ZEDQA pnow FRAME|equip|frames=600|avgMs=14.017|p95=17.0|worst=19
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|frames=600|frameMs=14.21|sumPreRender=4.79
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|1.362 ms/frame|0.85 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|1.183 ms/frame|0.85 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|1.012 ms/frame|0.85 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.478 ms/frame|3.41 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.178 ms/frame|0.85 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.167 ms/frame|0.85 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.115 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.108 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.078 ms/frame|2.56 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.025 ms/frame|0.85 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.023 ms/frame|0.85 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.020 ms/frame|0.85 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.017 ms/frame|0.13 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13628> ZEDQA pnow PROF|equip|0.017 ms/frame|0.13 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=794.8|ISUIElement draw calls per frame=30.1|TM calls per frame=229.7
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|542.9|ZeD_Panel|drawRect 364.1, drawText 96.7, drawTextureScaledAspect 44.7, drawTextureScaled 29.2, drawRectBorder 8.2
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|84.9|ZeD_Window|drawRect 75.7, drawRectBorder 5.5, drawText 1.8, drawTextureScaledAspect 1.8
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|80.3|ZeD_WindowOverlay|drawRect 78.5, drawRectBorder 1.8
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|67.5|ZeD_BeltHUD|drawRect 29.2, drawRectBorder 18.2, drawTextureScaledAspect 12.8, drawText 7.3
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|13.7|ZeD_TabFindField|drawRect 12.8, drawRectBorder 0.9
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|LEAN|5.5|ZeD_ErrorNotice|drawRect 2.7, drawRectBorder 1.8, drawTextureScaledAspect 0.9
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|UIE|21.9|ZeD_Panel|drawTextureScaledUniform 15.5, setStencilRect 6.4
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|UIE|4.6|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|UIE|2.7|WaterMarkUI|drawTextRight 2.7
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|TM|160.4|MeasureStringX
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
LOG  : Lua          f:13868> ZEDQA pnow CEN|equip|TM|68.4|getFontHeight
LOG  : Lua          f:13880> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:13880> ZEDQA pnow DONE
```
