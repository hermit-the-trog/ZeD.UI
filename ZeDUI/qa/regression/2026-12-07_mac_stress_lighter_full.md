# Mac laptop, lighter, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:43, manifest perf_stress_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | stress_probe.lua | sst | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 118 |
| 6 | suite_perf.lua | perf | PASS | 25 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:164> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:164> [ZeD.QA] FPS readout on
LOG  : Lua          f:164> [ZeD.QA] windows reset (R)
LOG  : Lua          f:164> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:164> ZEDQA pre start
LOG  : Lua          f:164> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:165> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:224> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:224> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:224> ZEDQA layout pre default
LOG  : Lua          f:224> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:224> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:224> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:224> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:224> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:524> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:524> [ZeD.QA] windows reset (R)
LOG  : Lua          f:524> ZEDQA p292 perfLevel 2 uiRenderFPS 30 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:524> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:529> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:914> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:914> [ZeD.QA] windows reset (R)
LOG  : Lua          f:914> ZEDQA pnw pinned both windows
LOG  : Lua          f:914> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:934> ZEDQA pnw DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1334> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1334> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1334> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1334> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1394> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:1724> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1724> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1724> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:1724> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2387> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.658|p95=11.0|worst=25
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|frames=600|frameMs=8.79|top-level=27 elements=828|sum=0.39 ms/frame
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.117 ms/frame|0.26 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.033 ms/frame|0.26 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.030 ms/frame|0.26 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.020 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Ground
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.018 ms/frame|0.26 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.017 ms/frame|0.26 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.015 ms/frame|0.26 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.010 ms/frame|0.26 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ZeD_MMWindow update 745x455 d1 vis=true Project Zomboid
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.008 ms/frame|0.26 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.007 ms/frame|0.26 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.007 ms/frame|0.26 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.007 ms/frame|0.26 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.005 ms/frame|0.53 calls/frame|ISButton prerender 48x36 d1 vis=true 
LOG  : Lua          f:2987> ZEDQA pnow UIE|hud|0.005 ms/frame|0.26 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=29.1|ISUIElement draw calls per frame=2.1|TM calls per frame=7.9
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|LEAN|27.5|ZeD_BeltHUD|drawRect 21.3, drawTextureScaledAspect 4.0, drawText 2.1
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|LEAN|1.6|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|TM|5.0|MeasureStringX
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|TM|0.3|MeasureStringY
LOG  : Lua          f:3227> ZEDQA pnow CEN|hud|TM|2.7|getFontHeight
LOG  : Lua          f:3893> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=10.253|p95=15.0|worst=17
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=10.29|sumPreRender=1.22
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.785 ms/frame|0.62 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.188 ms/frame|1.23 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.093 ms/frame|0.62 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.080 ms/frame|0.62 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.062 ms/frame|1.23 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.020 ms/frame|0.20 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|0.62 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.005 ms/frame|0.62 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|1.23 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.62 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.62 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.10 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.23 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4493> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.40 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=145.5|ISUIElement draw calls per frame=4.0|TM calls per frame=54.1
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|LEAN|95.0|ZeD_Panel|drawRect 54.3, drawText 17.3, drawTextureScaledAspect 13.0, drawTextureScaled 8.6, drawRectBorder 1.8
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|LEAN|31.8|ZeD_BeltHUD|drawRect 24.7, drawTextureScaledAspect 4.6, drawText 2.5
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|LEAN|12.0|ZeD_Window|drawRect 8.9, drawRectBorder 1.8, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|LEAN|4.9|ZeD_WindowOverlay|drawRect 4.3, drawRectBorder 0.6
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|LEAN|1.8|ZeD_ErrorNotice|drawRect 0.9, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|UIE|1.5|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|UIE|1.5|ZeD_Panel|setStencilRect 1.5
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|UIE|0.9|WaterMarkUI|drawTextRight 0.9
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|TM|43.7|MeasureStringX
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|TM|0.3|MeasureStringY
LOG  : Lua          f:4733> ZEDQA pnow CEN|pair_loot|TM|10.2|getFontHeight
LOG  : Lua          f:4737> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5398> ZEDQA pnow FRAME|card|frames=600|avgMs=10.310|p95=16.0|worst=19
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|frames=600|frameMs=10.00|sumPreRender=1.38
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.762 ms/frame|0.60 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.183 ms/frame|1.20 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.168 ms/frame|0.30 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.058 ms/frame|0.30 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.047 ms/frame|0.30 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.045 ms/frame|0.60 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.045 ms/frame|0.30 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.038 ms/frame|0.30 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.022 ms/frame|0.60 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.015 ms/frame|0.10 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.012 ms/frame|0.10 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.005 ms/frame|0.30 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.005 ms/frame|0.48 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:5998> ZEDQA pnow PROF|card|0.003 ms/frame|0.60 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=168.3|ISUIElement draw calls per frame=4.5|TM calls per frame=58.1
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|93.3|ZeD_Panel|drawRect 53.4, drawText 16.5, drawTextureScaledAspect 13.2, drawTextureScaled 8.4, drawRectBorder 1.8
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|30.9|ZeD_BeltHUD|drawRect 24.0, drawTextureScaledAspect 4.5, drawText 2.4
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|24.6|ZeD_ItemCard|drawRect 18.0, drawText 5.7, drawTextureScaledAspect 0.9
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|12.6|ZeD_Window|drawRect 9.6, drawRectBorder 1.8, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|5.1|ZeD_WindowOverlay|drawRect 4.2, drawRectBorder 0.6, drawText 0.3
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|LEAN|1.8|ZeD_ErrorNotice|drawRect 0.9, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|UIE|1.8|ZeD_Panel|setStencilRect 1.8
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|UIE|1.5|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|UIE|0.9|WaterMarkUI|drawTextRight 0.9
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|UIE|0.3|ZeD_ItemCard|setStencilRect 0.3
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|TM|47.6|MeasureStringX
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|TM|0.3|MeasureStringY
LOG  : Lua          f:6238> ZEDQA pnow CEN|card|TM|10.2|getFontHeight
LOG  : Lua          f:6901> ZEDQA pnow FRAME|maps|frames=600|avgMs=10.455|p95=17.0|worst=27
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|frames=600|frameMs=10.54|sumPreRender=1.61
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.422 ms/frame|0.32 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.393 ms/frame|0.32 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.202 ms/frame|0.32 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.200 ms/frame|1.27 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.140 ms/frame|0.32 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.065 ms/frame|0.32 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.052 ms/frame|0.32 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.040 ms/frame|0.95 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.040 ms/frame|0.32 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.037 ms/frame|0.32 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.008 ms/frame|0.10 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.003 ms/frame|0.32 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7501> ZEDQA pnow PROF|maps|0.003 ms/frame|1.27 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=209.2|ISUIElement draw calls per frame=15.7|TM calls per frame=63.1
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|LEAN|156.2|ZeD_Panel|drawRect 109.4, drawText 19.9, drawTextureScaledAspect 15.7, drawTextureScaled 9.0, drawRectBorder 2.2
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|LEAN|33.0|ZeD_BeltHUD|drawRect 25.7, drawTextureScaledAspect 4.8, drawText 2.6
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|LEAN|12.8|ZeD_Window|drawRect 9.6, drawRectBorder 1.9, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|LEAN|5.1|ZeD_WindowOverlay|drawRect 4.5, drawRectBorder 0.6
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|LEAN|1.9|ZeD_ErrorNotice|drawRect 1.0, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|UIE|11.2|ZeD_WorldMap|drawRect 9.3, drawText 1.0, drawRectBorder 0.6, setStencilRect 0.3
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|UIE|1.9|ZeD_Panel|setStencilRect 1.9
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|UIE|1.6|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|TM|49.3|MeasureStringX
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|TM|0.3|MeasureStringY
LOG  : Lua          f:7741> ZEDQA pnow CEN|maps|TM|13.5|getFontHeight
LOG  : Lua          f:8404> ZEDQA pnow FRAME|craft|frames=600|avgMs=9.883|p95=16.0|worst=37
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|frames=600|frameMs=9.57|sumPreRender=1.42
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.382 ms/frame|0.29 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.365 ms/frame|0.29 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.220 ms/frame|0.29 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.175 ms/frame|1.15 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.067 ms/frame|0.29 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.055 ms/frame|0.29 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.042 ms/frame|0.29 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.040 ms/frame|0.29 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.040 ms/frame|0.86 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.018 ms/frame|0.29 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.015 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.005 ms/frame|0.29 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9004> ZEDQA pnow PROF|craft|0.003 ms/frame|1.15 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=155.0|ISUIElement draw calls per frame=4.5|TM calls per frame=61.4
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|103.1|ZeD_Panel|drawRect 59.8, drawText 19.6, drawTextureScaledAspect 14.2, drawTextureScaled 7.9, drawRectBorder 1.7
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|29.2|ZeD_BeltHUD|drawRect 22.7, drawTextureScaledAspect 4.2, drawText 2.3
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|12.2|ZeD_Window|drawRect 9.4, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|4.5|ZeD_WindowOverlay|drawRect 4.0, drawRectBorder 0.6
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|4.2|ZeD_SearchField|drawRect 4.0, drawRectBorder 0.3
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|TM|47.8|MeasureStringX
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|TM|0.3|MeasureStringY
LOG  : Lua          f:9244> ZEDQA pnow CEN|craft|TM|13.3|getFontHeight
LOG  : Lua          f:9907> ZEDQA pnow FRAME|health|frames=600|avgMs=9.487|p95=16.0|worst=18
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|frames=600|frameMs=9.34|sumPreRender=1.52
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.417 ms/frame|0.28 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.407 ms/frame|0.28 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.333 ms/frame|0.28 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.140 ms/frame|1.12 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.068 ms/frame|0.28 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.043 ms/frame|0.28 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.043 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.028 ms/frame|0.84 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.025 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.007 ms/frame|0.28 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.003 ms/frame|1.12 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:10507> ZEDQA pnow PROF|health|0.003 ms/frame|0.36 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=177.0|ISUIElement draw calls per frame=4.4|TM calls per frame=84.5
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|LEAN|128.9|ZeD_Panel|drawRect 77.9, drawText 26.8, drawTextureScaledAspect 12.2, drawTextureScaled 9.3, drawRectBorder 2.6
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|LEAN|30.0|ZeD_BeltHUD|drawRect 23.3, drawTextureScaledAspect 4.4, drawText 2.3
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|LEAN|11.7|ZeD_Window|drawRect 8.8, drawRectBorder 1.8, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|LEAN|4.7|ZeD_WindowOverlay|drawRect 4.1, drawRectBorder 0.6
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|LEAN|1.8|ZeD_ErrorNotice|drawRect 0.9, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|UIE|1.5|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|UIE|0.9|WaterMarkUI|drawTextRight 0.9
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|TM|49.2|MeasureStringX
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|TM|0.3|MeasureStringY
LOG  : Lua          f:10747> ZEDQA pnow CEN|health|TM|35.0|getFontHeight
LOG  : Lua          f:11410> ZEDQA pnow FRAME|skills|frames=600|avgMs=9.512|p95=16.0|worst=27
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|frames=600|frameMs=9.43|sumPreRender=1.56
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.412 ms/frame|0.28 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.402 ms/frame|0.28 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.328 ms/frame|0.28 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.163 ms/frame|1.13 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.068 ms/frame|0.28 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.058 ms/frame|0.28 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.043 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.028 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.023 ms/frame|0.85 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.017 ms/frame|0.28 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.015 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.005 ms/frame|0.28 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:12010> ZEDQA pnow PROF|skills|0.003 ms/frame|0.57 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=185.8|ISUIElement draw calls per frame=4.7|TM calls per frame=73.1
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|133.3|ZeD_Panel|drawRect 80.2, drawText 30.0, drawTextureScaledAspect 12.2, drawTextureScaled 8.2, drawRectBorder 2.6
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|30.0|ZeD_BeltHUD|drawRect 23.3, drawTextureScaledAspect 4.4, drawText 2.3
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|11.7|ZeD_Window|drawRect 8.8, drawRectBorder 1.8, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|4.7|ZeD_WindowOverlay|drawRect 4.1, drawRectBorder 0.6
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|4.4|ZeD_TabFindField|drawRect 4.1, drawRectBorder 0.3
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|LEAN|1.8|ZeD_ErrorNotice|drawRect 0.9, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|UIE|1.5|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|UIE|0.9|WaterMarkUI|drawTextRight 0.9
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|TM|53.6|MeasureStringX
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|TM|0.3|MeasureStringY
LOG  : Lua          f:12250> ZEDQA pnow CEN|skills|TM|19.2|getFontHeight
LOG  : Lua          f:12913> ZEDQA pnow FRAME|equip|frames=600|avgMs=9.560|p95=16.0|worst=21
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|frames=600|frameMs=9.52|sumPreRender=1.58
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.443 ms/frame|0.29 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.387 ms/frame|0.29 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.348 ms/frame|0.29 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.173 ms/frame|1.15 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.067 ms/frame|0.29 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.055 ms/frame|0.29 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.032 ms/frame|0.29 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.023 ms/frame|0.29 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.022 ms/frame|0.86 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.010 ms/frame|0.29 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.008 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.007 ms/frame|0.29 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13513> ZEDQA pnow PROF|equip|0.007 ms/frame|0.29 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=193.5|ISUIElement draw calls per frame=9.4|TM calls per frame=69.9
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|142.2|ZeD_Panel|drawRect 86.7, drawText 30.0, drawTextureScaledAspect 13.9, drawTextureScaled 9.1, drawRectBorder 2.6
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|29.2|ZeD_BeltHUD|drawRect 22.7, drawTextureScaledAspect 4.2, drawText 2.3
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|11.6|ZeD_Window|drawRect 8.8, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|4.5|ZeD_WindowOverlay|drawRect 4.0, drawRectBorder 0.6
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|4.2|ZeD_TabFindField|drawRect 4.0, drawRectBorder 0.3
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|UIE|6.8|ZeD_Panel|drawTextureScaledUniform 4.8, setStencilRect 2.0
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|TM|48.3|MeasureStringX
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|TM|0.3|MeasureStringY
LOG  : Lua          f:13753> ZEDQA pnow CEN|equip|TM|21.2|getFontHeight
LOG  : Lua          f:13765> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:13765> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14174> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:14174> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14174> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:14384> ZEDQA perf char loot        avg=8.84ms/tick max=16ms
LOG  : Lua          f:14594> ZEDQA perf char equip       avg=9.41ms/tick max=18ms
LOG  : Lua          f:14804> ZEDQA perf char health      avg=9.38ms/tick max=16ms
LOG  : Lua          f:15014> ZEDQA perf char thermal     avg=9.67ms/tick max=19ms
LOG  : Lua          f:15224> ZEDQA perf char identity    avg=9.37ms/tick max=20ms
LOG  : Lua          f:15434> ZEDQA perf char journal     avg=9.47ms/tick max=25ms
LOG  : Lua          f:15644> ZEDQA perf char skills      avg=9.42ms/tick max=17ms
LOG  : Lua          f:15854> ZEDQA perf world craft      avg=9.33ms/tick max=19ms
LOG  : Lua          f:16064> ZEDQA perf world build      avg=9.64ms/tick max=18ms
LOG  : Lua          f:16274> ZEDQA perf world maps       avg=9.46ms/tick max=17ms
LOG  : Lua          f:16484> ZEDQA perf world forage     avg=9.49ms/tick max=17ms
LOG  : Lua          f:16694> ZEDQA perf world animals    avg=9.07ms/tick max=16ms
LOG  : Lua          f:16904> ZEDQA perf world loot       avg=8.85ms/tick max=16ms
LOG  : Lua          f:16904> ZEDQA perf world craft build: 11 elements, 0.03 ms per build
LOG  : Lua          f:16904> ZEDQA perf done
```
