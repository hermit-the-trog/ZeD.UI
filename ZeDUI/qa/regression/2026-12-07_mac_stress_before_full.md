# Mac laptop, before, full style (v1.0.22)

zedqa_run_mac.py, started 2026-12-07 11:27, manifest perf_stress_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | stress_probe.lua | sst | PASS | 2 |
| 5 | perf_now.lua | pnow | PASS | 140 |
| 6 | suite_perf.lua | perf | PASS | 33 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:252> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:252> [ZeD.QA] FPS readout on
LOG  : Lua          f:252> [ZeD.QA] windows reset (R)
LOG  : Lua          f:252> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:252> ZEDQA pre start
LOG  : Lua          f:252> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:253> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:312> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:312> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:312> ZEDQA layout pre default
LOG  : Lua          f:312> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:312> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:312> ZEDQA pre ZeD version=1.0.22 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:312> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:312> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:552> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:552> [ZeD.QA] windows reset (R)
LOG  : Lua          f:552> ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:552> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:557> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:882> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:882> [ZeD.QA] windows reset (R)
LOG  : Lua          f:882> ZEDQA pnw pinned both windows
LOG  : Lua          f:882> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:902> ZEDQA pnw DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1242> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1242> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1242> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1242> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1302> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:1662> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1662> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1662> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:1662> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2325> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.440|p95=11.0|worst=16
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|frames=600|frameMs=8.36|top-level=27 elements=820|sum=0.56 ms/frame
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.268 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.035 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.028 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.023 ms/frame|0.50 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.023 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Ground
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.008 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ZeD_MMWindow update 745x455 d1 vis=true Project Zomboid
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.007 ms/frame|2.01 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:2925> ZEDQA pnow UIE|hud|0.005 ms/frame|1.00 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=44.9|ISUIElement draw calls per frame=5.0|TM calls per frame=14.5
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|LEAN|41.8|ZeD_BeltHUD|drawRect 16.1, drawRectBorder 10.1, drawTextureScaledAspect 7.6, drawTextureScaled 4.0, drawText 4.0
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 1.0, drawTextureScaledAspect 0.5
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|UIE|1.5|WaterMarkUI|drawTextRight 1.5
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|UIE|1.0|ZeD_BeltHUD|setStencilRect 1.0
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|TM|9.0|MeasureStringX
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
LOG  : Lua          f:3165> ZEDQA pnow CEN|hud|TM|5.0|getFontHeight
LOG  : Lua          f:3829> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=10.573|p95=14.0|worst=18
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=10.57|sumPreRender=2.41
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|1.500 ms/frame|1.27 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.355 ms/frame|2.54 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.215 ms/frame|1.27 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.190 ms/frame|1.27 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.125 ms/frame|2.54 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.017 ms/frame|1.27 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.015 ms/frame|0.20 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|1.27 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.50 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.54 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.27 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.20 calls/frame|ZeD_Panel update 597x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.27 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4429> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.10 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=384.0|ISUIElement draw calls per frame=10.0|TM calls per frame=116.5
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|LEAN|205.3|ZeD_Panel|drawRect 117.3, drawText 37.3, drawTextureScaledAspect 28.0, drawTextureScaled 18.7, drawRectBorder 4.0
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|LEAN|60.7|ZeD_Window|drawRect 54.0, drawRectBorder 4.0, drawText 1.3, drawTextureScaledAspect 1.3
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|LEAN|58.7|ZeD_WindowOverlay|drawRect 57.3, drawRectBorder 1.3
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|LEAN|55.3|ZeD_BeltHUD|drawRect 21.3, drawRectBorder 13.3, drawTextureScaledAspect 10.0, drawTextureScaled 5.3, drawText 5.3
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|LEAN|4.0|ZeD_ErrorNotice|drawRect 2.0, drawRectBorder 1.3, drawTextureScaledAspect 0.7
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|UIE|3.3|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|UIE|3.3|ZeD_Panel|setStencilRect 3.3
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|UIE|2.0|WaterMarkUI|drawTextRight 2.0
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|UIE|1.3|ZeD_BeltHUD|setStencilRect 1.3
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|TM|93.9|MeasureStringX
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|TM|0.7|MeasureStringY
LOG  : Lua          f:4669> ZEDQA pnow CEN|pair_loot|TM|22.0|getFontHeight
LOG  : Lua          f:4673> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5334> ZEDQA pnow FRAME|card|frames=600|avgMs=11.360|p95=15.0|worst=65
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|frames=600|frameMs=11.23|sumPreRender=2.97
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|1.623 ms/frame|1.35 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.368 ms/frame|2.69 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.332 ms/frame|0.67 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.143 ms/frame|0.67 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.120 ms/frame|0.67 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.103 ms/frame|0.67 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.090 ms/frame|1.35 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.087 ms/frame|0.67 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.032 ms/frame|1.35 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.023 ms/frame|0.67 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.015 ms/frame|0.11 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.012 ms/frame|1.35 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.010 ms/frame|0.11 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5934> ZEDQA pnow PROF|card|0.008 ms/frame|0.67 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=468.3|ISUIElement draw calls per frame=12.0|TM calls per frame=135.8
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|219.0|ZeD_Panel|drawRect 125.3, drawText 38.7, drawTextureScaledAspect 31.0, drawTextureScaled 19.7, drawRectBorder 4.2
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|66.2|ZeD_Window|drawRect 59.2, drawRectBorder 4.2, drawText 1.4, drawTextureScaledAspect 1.4
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|62.7|ZeD_WindowOverlay|drawRect 60.6, drawRectBorder 1.4, drawText 0.7
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|58.4|ZeD_BeltHUD|drawRect 22.5, drawRectBorder 14.1, drawTextureScaledAspect 10.6, drawTextureScaled 5.6, drawText 5.6
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|57.7|ZeD_ItemCard|drawRect 42.2, drawText 13.4, drawTextureScaledAspect 2.1
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|LEAN|4.2|ZeD_ErrorNotice|drawRect 2.1, drawRectBorder 1.4, drawTextureScaledAspect 0.7
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|UIE|4.2|ZeD_Panel|setStencilRect 4.2
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|UIE|3.5|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|UIE|2.1|WaterMarkUI|drawTextRight 2.1
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|UIE|1.4|ZeD_BeltHUD|setStencilRect 1.4
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|UIE|0.7|ZeD_ItemCard|setStencilRect 0.7
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|TM|111.1|MeasureStringX
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|TM|0.7|MeasureStringY
LOG  : Lua          f:6174> ZEDQA pnow CEN|card|TM|23.9|getFontHeight
LOG  : Lua          f:6837> ZEDQA pnow FRAME|maps|frames=600|avgMs=12.668|p95=16.0|worst=18
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|frames=600|frameMs=12.76|sumPreRender=3.86
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|1.013 ms/frame|0.77 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.868 ms/frame|0.77 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.523 ms/frame|0.77 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.497 ms/frame|0.77 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.378 ms/frame|3.07 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.138 ms/frame|0.77 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.110 ms/frame|0.77 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.105 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.097 ms/frame|0.77 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.090 ms/frame|2.30 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.018 ms/frame|0.77 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.015 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.008 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:7437> ZEDQA pnow PROF|maps|0.005 ms/frame|1.53 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=595.4|ISUIElement draw calls per frame=40.2|TM calls per frame=154.2
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|LEAN|383.5|ZeD_Panel|drawRect 268.5, drawText 48.8, drawTextureScaledAspect 38.6, drawTextureScaled 22.0, drawRectBorder 5.5
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|LEAN|72.4|ZeD_Window|drawRect 64.6, drawRectBorder 4.7, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|LEAN|69.3|ZeD_WindowOverlay|drawRect 67.7, drawRectBorder 1.6
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|LEAN|65.4|ZeD_BeltHUD|drawRect 25.2, drawRectBorder 15.8, drawTextureScaledAspect 11.8, drawTextureScaled 6.3, drawText 6.3
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|LEAN|4.7|ZeD_ErrorNotice|drawRect 2.4, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|UIE|27.6|ZeD_WorldMap|drawRect 22.8, drawText 2.4, drawRectBorder 1.6, setStencilRect 0.8
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|UIE|4.7|ZeD_Panel|setStencilRect 4.7
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|UIE|3.9|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|UIE|2.4|WaterMarkUI|drawTextRight 2.4
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|UIE|1.6|ZeD_BeltHUD|setStencilRect 1.6
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|TM|120.3|MeasureStringX
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|TM|0.8|MeasureStringY
LOG  : Lua          f:7677> ZEDQA pnow CEN|maps|TM|33.1|getFontHeight
LOG  : Lua          f:8340> ZEDQA pnow FRAME|craft|frames=600|avgMs=11.358|p95=15.0|worst=45
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|frames=600|frameMs=11.30|sumPreRender=3.12
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.847 ms/frame|0.68 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.812 ms/frame|0.68 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.422 ms/frame|0.68 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.408 ms/frame|2.71 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.165 ms/frame|0.68 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.117 ms/frame|0.68 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.113 ms/frame|0.68 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.097 ms/frame|2.04 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.077 ms/frame|0.68 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.018 ms/frame|0.68 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.017 ms/frame|0.68 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.013 ms/frame|0.11 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.010 ms/frame|0.11 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8940> ZEDQA pnow PROF|craft|0.008 ms/frame|0.68 calls/frame|ZeD_SearchField prerender 527x54 d2
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=453.0|ISUIElement draw calls per frame=12.5|TM calls per frame=150.2
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|253.3|ZeD_Panel|drawRect 146.8, drawText 48.0, drawTextureScaledAspect 34.8, drawTextureScaled 19.5, drawRectBorder 4.2
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|66.1|ZeD_Window|drawRect 59.1, drawRectBorder 4.2, drawText 1.4, drawTextureScaledAspect 1.4
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|61.2|ZeD_WindowOverlay|drawRect 59.8, drawRectBorder 1.4
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|57.8|ZeD_BeltHUD|drawRect 22.3, drawRectBorder 13.9, drawTextureScaledAspect 10.4, drawTextureScaled 5.6, drawText 5.6
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|10.4|ZeD_SearchField|drawRect 9.7, drawRectBorder 0.7
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|LEAN|4.2|ZeD_ErrorNotice|drawRect 2.1, drawRectBorder 1.4, drawTextureScaledAspect 0.7
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|UIE|4.9|ZeD_Panel|setStencilRect 4.9
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|UIE|3.5|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|UIE|2.1|WaterMarkUI|drawTextRight 2.1
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|UIE|1.4|ZeD_BeltHUD|setStencilRect 1.4
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|UIE|0.7|ISTextEntryBox|drawText 0.7
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|TM|116.8|MeasureStringX
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|TM|0.7|MeasureStringY
LOG  : Lua          f:9180> ZEDQA pnow CEN|craft|TM|32.7|getFontHeight
LOG  : Lua          f:9843> ZEDQA pnow FRAME|health|frames=600|avgMs=12.298|p95=16.0|worst=25
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|frames=600|frameMs=12.31|sumPreRender=3.78
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|1.072 ms/frame|0.74 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.943 ms/frame|0.74 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.785 ms/frame|0.74 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.373 ms/frame|2.95 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.155 ms/frame|0.74 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.130 ms/frame|0.74 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.110 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.105 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.072 ms/frame|2.22 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.015 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.012 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.008 ms/frame|0.74 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.007 ms/frame|2.95 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:10443> ZEDQA pnow PROF|health|0.007 ms/frame|0.74 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=551.0|ISUIElement draw calls per frame=13.2|TM calls per frame=223.8
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|LEAN|342.6|ZeD_Panel|drawRect 206.9, drawText 71.3, drawTextureScaledAspect 32.6, drawTextureScaled 24.8, drawRectBorder 7.0
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|LEAN|71.3|ZeD_Window|drawRect 63.6, drawRectBorder 4.6, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|LEAN|68.2|ZeD_WindowOverlay|drawRect 66.6, drawRectBorder 1.6
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|LEAN|64.3|ZeD_BeltHUD|drawRect 24.8, drawRectBorder 15.5, drawTextureScaledAspect 11.6, drawTextureScaled 6.2, drawText 6.2
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|LEAN|4.6|ZeD_ErrorNotice|drawRect 2.3, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|UIE|5.4|ZeD_Panel|setStencilRect 5.4
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|UIE|3.9|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|UIE|2.3|WaterMarkUI|drawTextRight 2.3
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|UIE|1.6|ZeD_BeltHUD|setStencilRect 1.6
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|TM|130.0|MeasureStringX
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|TM|0.8|MeasureStringY
LOG  : Lua          f:10683> ZEDQA pnow CEN|health|TM|93.0|getFontHeight
LOG  : Lua          f:11346> ZEDQA pnow FRAME|skills|frames=600|avgMs=12.303|p95=16.0|worst=19
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|frames=600|frameMs=12.74|sumPreRender=4.06
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|1.108 ms/frame|0.76 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|1.013 ms/frame|0.76 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.837 ms/frame|0.76 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.453 ms/frame|3.05 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.140 ms/frame|0.76 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.130 ms/frame|0.76 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.118 ms/frame|0.76 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.110 ms/frame|0.76 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.052 ms/frame|2.29 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.027 ms/frame|0.76 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.020 ms/frame|0.76 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.018 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.017 ms/frame|0.76 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:11946> ZEDQA pnow PROF|skills|0.015 ms/frame|0.76 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=614.4|ISUIElement draw calls per frame=14.9|TM calls per frame=207.1
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|378.9|ZeD_Panel|drawRect 228.0, drawText 85.4, drawTextureScaledAspect 34.8, drawTextureScaled 23.2, drawRectBorder 7.5
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|76.3|ZeD_Window|drawRect 68.0, drawRectBorder 5.0, drawText 1.7, drawTextureScaledAspect 1.7
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|73.0|ZeD_WindowOverlay|drawRect 71.3, drawRectBorder 1.7
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|68.8|ZeD_BeltHUD|drawRect 26.5, drawRectBorder 16.6, drawTextureScaledAspect 12.4, drawTextureScaled 6.6, drawText 6.6
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|12.4|ZeD_TabFindField|drawRect 11.6, drawRectBorder 0.8
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|LEAN|5.0|ZeD_ErrorNotice|drawRect 2.5, drawRectBorder 1.7, drawTextureScaledAspect 0.8
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|UIE|5.8|ZeD_Panel|setStencilRect 5.8
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|UIE|4.1|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|UIE|2.5|WaterMarkUI|drawTextRight 2.5
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|UIE|1.7|ZeD_BeltHUD|setStencilRect 1.7
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|TM|151.6|MeasureStringX
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|TM|0.8|MeasureStringY
LOG  : Lua          f:12186> ZEDQA pnow CEN|skills|TM|54.7|getFontHeight
LOG  : Lua          f:12849> ZEDQA pnow FRAME|equip|frames=600|avgMs=13.330|p95=17.0|worst=20
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|frames=600|frameMs=13.18|sumPreRender=4.29
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|1.218 ms/frame|0.79 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|1.062 ms/frame|0.79 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.878 ms/frame|0.79 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.445 ms/frame|3.17 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.173 ms/frame|0.79 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.118 ms/frame|0.79 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.117 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.110 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.058 ms/frame|2.38 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.038 ms/frame|0.79 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.023 ms/frame|0.79 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.020 ms/frame|0.12 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.020 ms/frame|0.12 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13449> ZEDQA pnow PROF|equip|0.018 ms/frame|0.79 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=649.3|ISUIElement draw calls per frame=28.9|TM calls per frame=202.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|414.2|ZeD_Panel|drawRect 252.4, drawText 87.4, drawTextureScaledAspect 40.4, drawTextureScaled 26.4, drawRectBorder 7.4
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|76.7|ZeD_Window|drawRect 68.5, drawRectBorder 5.0, drawText 1.6, drawTextureScaledAspect 1.6
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|72.6|ZeD_WindowOverlay|drawRect 71.0, drawRectBorder 1.6
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|68.5|ZeD_BeltHUD|drawRect 26.4, drawRectBorder 16.5, drawTextureScaledAspect 12.4, drawTextureScaled 6.6, drawText 6.6
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|12.4|ZeD_TabFindField|drawRect 11.6, drawRectBorder 0.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|LEAN|5.0|ZeD_ErrorNotice|drawRect 2.5, drawRectBorder 1.6, drawTextureScaledAspect 0.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|UIE|19.8|ZeD_Panel|drawTextureScaledUniform 14.0, setStencilRect 5.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|UIE|4.1|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|UIE|2.5|WaterMarkUI|drawTextRight 2.5
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|UIE|1.6|ZeD_BeltHUD|setStencilRect 1.6
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|UIE|0.8|ISTextEntryBox|drawText 0.8
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|TM|140.1|MeasureStringX
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|TM|0.8|MeasureStringY
LOG  : Lua          f:13689> ZEDQA pnow CEN|equip|TM|61.9|getFontHeight
LOG  : Lua          f:13701> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:13701> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:13992> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:13992> [ZeD.QA] windows reset (R)
LOG  : Lua          f:13992> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:14202> ZEDQA perf char loot        avg=11.08ms/tick max=23ms
LOG  : Lua          f:14412> ZEDQA perf char equip       avg=12.97ms/tick max=18ms
LOG  : Lua          f:14622> ZEDQA perf char health      avg=12.91ms/tick max=18ms
LOG  : Lua          f:14832> ZEDQA perf char thermal     avg=13.72ms/tick max=19ms
LOG  : Lua          f:15042> ZEDQA perf char identity    avg=12.21ms/tick max=18ms
LOG  : Lua          f:15252> ZEDQA perf char journal     avg=12.49ms/tick max=17ms
LOG  : Lua          f:15462> ZEDQA perf char skills      avg=12.63ms/tick max=22ms
LOG  : Lua          f:15672> ZEDQA perf world craft      avg=11.54ms/tick max=20ms
LOG  : Lua          f:15882> ZEDQA perf world build      avg=12.95ms/tick max=19ms
LOG  : Lua          f:16092> ZEDQA perf world maps       avg=12.65ms/tick max=18ms
LOG  : Lua          f:16302> ZEDQA perf world forage     avg=11.98ms/tick max=18ms
LOG  : Lua          f:16512> ZEDQA perf world animals    avg=11.10ms/tick max=17ms
LOG  : Lua          f:16722> ZEDQA perf world loot       avg=10.68ms/tick max=16ms
LOG  : Lua          f:16722> ZEDQA perf world craft build: 11 elements, 0.03 ms per build
LOG  : Lua          f:16722> ZEDQA perf done
```
