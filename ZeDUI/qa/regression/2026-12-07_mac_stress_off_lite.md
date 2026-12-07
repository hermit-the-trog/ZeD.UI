# Mac laptop, off, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:39, manifest perf_stress_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | stress_probe.lua | sst | PASS | 1 |
| 6 | perf_now.lua | pnow | PASS | 147 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:162> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:162> [ZeD.QA] FPS readout on
LOG  : Lua          f:162> [ZeD.QA] windows reset (R)
LOG  : Lua          f:162> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:162> ZEDQA pre start
LOG  : Lua          f:162> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:163> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:222> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:222> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:222> ZEDQA layout pre default
LOG  : Lua          f:222> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:222> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:222> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:222> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:222> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:522> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:522> [ZeD.QA] windows reset (R)
LOG  : Lua          f:522> ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:522> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:527> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:822> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:822> [ZeD.QA] windows reset (R)
LOG  : Lua          f:822> ZEDQA pnw pinned both windows
LOG  : Lua          f:822> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:842> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:1152> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1152> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1152> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:1152> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1182> ZEDQA stl DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1482> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1482> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1482> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1482> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:1542> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:1812> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1812> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1812> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:1812> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:2475> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.448|p95=10.0|worst=13
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|frames=600|frameMs=8.54|top-level=27 elements=828|sum=0.52 ms/frame
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.215 ms/frame|0.51 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.045 ms/frame|0.51 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.023 ms/frame|0.51 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.023 ms/frame|0.51 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.018 ms/frame|0.51 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.017 ms/frame|0.51 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.017 ms/frame|0.51 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.015 ms/frame|0.51 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.012 ms/frame|0.51 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.012 ms/frame|0.51 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.010 ms/frame|1.03 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.010 ms/frame|0.51 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.008 ms/frame|0.51 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.007 ms/frame|0.51 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3075> ZEDQA pnow UIE|hud|0.007 ms/frame|2.05 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=50.4|ISUIElement draw calls per frame=4.0|TM calls per frame=14.5
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|LEAN|47.4|ZeD_BeltHUD|drawRect 36.3, drawTextureScaledAspect 7.1, drawText 4.0
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|UIE|1.5|WaterMarkUI|drawTextRight 1.5
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|TM|9.0|MeasureStringX
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3315> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:3980> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=11.442|p95=15.0|worst=21
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=11.32|sumPreRender=2.66
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|1.757 ms/frame|1.36 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.382 ms/frame|2.71 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.222 ms/frame|1.36 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.148 ms/frame|1.36 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.110 ms/frame|2.71 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.032 ms/frame|0.22 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.012 ms/frame|1.36 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.007 ms/frame|1.36 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.007 ms/frame|2.71 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.007 ms/frame|1.36 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.71 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.11 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.36 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:4580> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.43 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=372.5|ISUIElement draw calls per frame=9.2|TM calls per frame=127.3
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|LEAN|263.4|ZeD_Panel|drawRect 170.4, drawText 39.4, drawTextureScaledAspect 29.6, drawTextureScaled 19.7, drawRectBorder 4.2
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|LEAN|66.2|ZeD_BeltHUD|drawRect 50.7, drawTextureScaledAspect 9.9, drawText 5.6
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|LEAN|27.5|ZeD_Window|drawRect 20.4, drawRectBorder 4.2, drawText 1.4, drawTextureScaledAspect 1.4
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|LEAN|11.3|ZeD_WindowOverlay|drawRect 9.9, drawRectBorder 1.4
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|LEAN|4.2|ZeD_ErrorNotice|drawRect 2.1, drawRectBorder 1.4, drawTextureScaledAspect 0.7
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|UIE|3.5|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|UIE|3.5|ZeD_Panel|setStencilRect 3.5
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|UIE|2.1|WaterMarkUI|drawTextRight 2.1
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|TM|103.4|MeasureStringX
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|TM|0.7|MeasureStringY
LOG  : Lua          f:4820> ZEDQA pnow CEN|pair_loot|TM|23.2|getFontHeight
LOG  : Lua          f:4824> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5485> ZEDQA pnow FRAME|card|frames=600|avgMs=12.258|p95=16.0|worst=18
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|frames=600|frameMs=12.32|sumPreRender=3.39
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|1.943 ms/frame|1.48 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.397 ms/frame|2.95 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.358 ms/frame|0.74 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.173 ms/frame|0.74 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.112 ms/frame|0.74 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.108 ms/frame|1.48 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.102 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.095 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.045 ms/frame|1.48 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.018 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.017 ms/frame|0.74 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.013 ms/frame|0.12 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.013 ms/frame|0.74 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6085> ZEDQA pnow PROF|card|0.012 ms/frame|0.74 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=472.0|ISUIElement draw calls per frame=11.4|TM calls per frame=151.6
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|287.5|ZeD_Panel|drawRect 186.0, drawText 41.9, drawTextureScaledAspect 33.6, drawTextureScaled 21.4, drawRectBorder 4.6
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|71.7|ZeD_BeltHUD|drawRect 54.9, drawTextureScaledAspect 10.7, drawText 6.1
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|63.3|ZeD_ItemCard|drawRect 48.8, drawText 14.5
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|32.0|ZeD_Window|drawRect 24.4, drawRectBorder 4.6, drawText 1.5, drawTextureScaledAspect 1.5
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|13.0|ZeD_WindowOverlay|drawRect 10.7, drawRectBorder 1.5, drawText 0.8
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|LEAN|4.6|ZeD_ErrorNotice|drawRect 2.3, drawRectBorder 1.5, drawTextureScaledAspect 0.8
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|UIE|4.6|ZeD_Panel|setStencilRect 4.6
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|UIE|3.8|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|UIE|2.3|WaterMarkUI|drawTextRight 2.3
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|UIE|0.8|ZeD_ItemCard|setStencilRect 0.8
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|TM|124.9|MeasureStringX
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|TM|0.8|MeasureStringY
LOG  : Lua          f:6325> ZEDQA pnow CEN|card|TM|25.9|getFontHeight
LOG  : Lua          f:6988> ZEDQA pnow FRAME|maps|frames=600|avgMs=13.570|p95=17.0|worst=28
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|frames=600|frameMs=13.31|sumPreRender=4.15
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|1.132 ms/frame|0.80 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.997 ms/frame|0.80 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.588 ms/frame|0.80 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.450 ms/frame|3.18 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.362 ms/frame|0.80 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.158 ms/frame|0.80 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.130 ms/frame|0.80 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.103 ms/frame|0.80 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.095 ms/frame|2.38 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.093 ms/frame|0.80 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.020 ms/frame|0.13 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.012 ms/frame|0.13 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.012 ms/frame|0.80 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7588> ZEDQA pnow PROF|maps|0.010 ms/frame|0.80 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=626.3|ISUIElement draw calls per frame=40.2|TM calls per frame=165.6
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|LEAN|498.2|ZeD_Panel|drawRect 378.4, drawText 50.9, drawTextureScaledAspect 40.2, drawTextureScaled 23.0, drawRectBorder 5.7
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|LEAN|77.2|ZeD_BeltHUD|drawRect 59.1, drawTextureScaledAspect 11.5, drawText 6.6
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|LEAN|32.8|ZeD_Window|drawRect 24.6, drawRectBorder 4.9, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|LEAN|13.1|ZeD_WindowOverlay|drawRect 11.5, drawRectBorder 1.6
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|LEAN|4.9|ZeD_ErrorNotice|drawRect 2.5, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|UIE|28.7|ZeD_WorldMap|drawRect 23.8, drawText 2.5, drawRectBorder 1.6, setStencilRect 0.8
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|UIE|4.9|ZeD_Panel|setStencilRect 4.9
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|UIE|4.1|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|UIE|2.5|WaterMarkUI|drawTextRight 2.5
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|TM|130.3|MeasureStringX
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|TM|0.8|MeasureStringY
LOG  : Lua          f:7828> ZEDQA pnow CEN|maps|TM|34.5|getFontHeight
LOG  : Lua          f:8491> ZEDQA pnow FRAME|craft|frames=600|avgMs=12.068|p95=16.0|worst=41
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|frames=600|frameMs=12.11|sumPreRender=3.48
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|1.017 ms/frame|0.73 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.952 ms/frame|0.73 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.468 ms/frame|0.73 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.430 ms/frame|2.91 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.145 ms/frame|0.73 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.123 ms/frame|0.73 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.087 ms/frame|0.73 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.082 ms/frame|2.18 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.077 ms/frame|0.73 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.030 ms/frame|0.73 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.027 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.017 ms/frame|0.73 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.015 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9091> ZEDQA pnow PROF|craft|0.012 ms/frame|1.45 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=457.5|ISUIElement draw calls per frame=12.0|TM calls per frame=166.3
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|327.0|ZeD_Panel|drawRect 212.2, drawText 51.8, drawTextureScaledAspect 37.5, drawTextureScaled 21.0, drawRectBorder 4.5
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|70.5|ZeD_BeltHUD|drawRect 54.0, drawTextureScaledAspect 10.5, drawText 6.0
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|32.2|ZeD_Window|drawRect 24.8, drawRectBorder 4.5, drawText 1.5, drawTextureScaledAspect 1.5
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|12.0|ZeD_WindowOverlay|drawRect 10.5, drawRectBorder 1.5
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|11.2|ZeD_SearchField|drawRect 10.5, drawRectBorder 0.8
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|LEAN|4.5|ZeD_ErrorNotice|drawRect 2.2, drawRectBorder 1.5, drawTextureScaledAspect 0.8
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|UIE|5.2|ZeD_Panel|setStencilRect 5.2
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|UIE|3.8|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|UIE|2.2|WaterMarkUI|drawTextRight 2.2
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|TM|130.3|MeasureStringX
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|TM|0.8|MeasureStringY
LOG  : Lua          f:9331> ZEDQA pnow CEN|craft|TM|35.2|getFontHeight
LOG  : Lua          f:9994> ZEDQA pnow FRAME|health|frames=600|avgMs=13.080|p95=16.0|worst=25
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|frames=600|frameMs=12.83|sumPreRender=4.13
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|1.120 ms/frame|0.77 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|1.120 ms/frame|0.77 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.942 ms/frame|0.77 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.422 ms/frame|3.08 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.148 ms/frame|0.77 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.107 ms/frame|0.77 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.107 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.063 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.058 ms/frame|2.31 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.018 ms/frame|0.77 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.015 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.010 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.010 ms/frame|1.54 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10594> ZEDQA pnow PROF|health|0.007 ms/frame|0.77 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=544.8|ISUIElement draw calls per frame=12.0|TM calls per frame=235.8
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|LEAN|420.0|ZeD_Panel|drawRect 280.0, drawText 73.6, drawTextureScaledAspect 33.6, drawTextureScaled 25.6, drawRectBorder 7.2
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|LEAN|75.2|ZeD_BeltHUD|drawRect 57.6, drawTextureScaledAspect 11.2, drawText 6.4
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|LEAN|32.0|ZeD_Window|drawRect 24.0, drawRectBorder 4.8, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|LEAN|12.8|ZeD_WindowOverlay|drawRect 11.2, drawRectBorder 1.6
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|LEAN|4.8|ZeD_ErrorNotice|drawRect 2.4, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|UIE|5.6|ZeD_Panel|setStencilRect 5.6
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|UIE|4.0|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|UIE|2.4|WaterMarkUI|drawTextRight 2.4
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|TM|139.0|MeasureStringX
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|TM|0.8|MeasureStringY
LOG  : Lua          f:10834> ZEDQA pnow CEN|health|TM|96.0|getFontHeight
LOG  : Lua          f:11497> ZEDQA pnow FRAME|skills|frames=600|avgMs=13.003|p95=16.0|worst=19
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|frames=600|frameMs=12.99|sumPreRender=4.28
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|1.130 ms/frame|0.78 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|1.117 ms/frame|0.78 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.962 ms/frame|0.78 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.435 ms/frame|3.11 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.143 ms/frame|0.78 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.123 ms/frame|0.78 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.107 ms/frame|0.78 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.075 ms/frame|0.78 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.065 ms/frame|2.34 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.035 ms/frame|0.78 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.020 ms/frame|0.78 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.020 ms/frame|0.78 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.020 ms/frame|0.78 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12097> ZEDQA pnow PROF|skills|0.017 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=555.2|ISUIElement draw calls per frame=12.8|TM calls per frame=204.6
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|418.4|ZeD_Panel|drawRect 272.8, drawText 82.4, drawTextureScaledAspect 33.6, drawTextureScaled 22.4, drawRectBorder 7.2
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|75.2|ZeD_BeltHUD|drawRect 57.6, drawTextureScaledAspect 11.2, drawText 6.4
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|32.0|ZeD_Window|drawRect 24.0, drawRectBorder 4.8, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|12.8|ZeD_WindowOverlay|drawRect 11.2, drawRectBorder 1.6
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|12.0|ZeD_TabFindField|drawRect 11.2, drawRectBorder 0.8
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|LEAN|4.8|ZeD_ErrorNotice|drawRect 2.4, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|UIE|5.6|ZeD_Panel|setStencilRect 5.6
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|UIE|4.0|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|UIE|2.4|WaterMarkUI|drawTextRight 2.4
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|TM|151.0|MeasureStringX
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|TM|0.8|MeasureStringY
LOG  : Lua          f:12337> ZEDQA pnow CEN|skills|TM|52.8|getFontHeight
LOG  : Lua          f:13000> ZEDQA pnow FRAME|equip|frames=600|avgMs=13.247|p95=17.0|worst=27
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|frames=600|frameMs=12.86|sumPreRender=4.30
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|1.207 ms/frame|0.77 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|1.097 ms/frame|0.77 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.927 ms/frame|0.77 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.415 ms/frame|3.09 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.170 ms/frame|0.77 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.122 ms/frame|0.77 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.113 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.080 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.060 ms/frame|2.32 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.030 ms/frame|0.77 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.017 ms/frame|0.77 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.012 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.012 ms/frame|0.77 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13600> ZEDQA pnow PROF|equip|0.012 ms/frame|0.77 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=616.8|ISUIElement draw calls per frame=26.5|TM calls per frame=202.5
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|478.5|ZeD_Panel|drawRect 320.9, drawText 85.2, drawTextureScaledAspect 39.4, drawTextureScaled 25.7, drawRectBorder 7.2
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|75.6|ZeD_BeltHUD|drawRect 57.9, drawTextureScaledAspect 11.3, drawText 6.4
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|33.0|ZeD_Window|drawRect 24.9, drawRectBorder 4.8, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|12.9|ZeD_WindowOverlay|drawRect 11.3, drawRectBorder 1.6
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|12.1|ZeD_TabFindField|drawRect 11.3, drawRectBorder 0.8
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|LEAN|4.8|ZeD_ErrorNotice|drawRect 2.4, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|UIE|19.3|ZeD_Panel|drawTextureScaledUniform 13.7, setStencilRect 5.6
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|UIE|4.0|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|UIE|2.4|WaterMarkUI|drawTextRight 2.4
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|TM|141.4|MeasureStringX
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|TM|0.8|MeasureStringY
LOG  : Lua          f:13840> ZEDQA pnow CEN|equip|TM|60.3|getFontHeight
LOG  : Lua          f:13852> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:13852> ZEDQA pnow DONE
```
