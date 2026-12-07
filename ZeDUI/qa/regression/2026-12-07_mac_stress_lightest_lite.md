# Mac laptop, lightest, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:54, manifest perf_stress_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | stress_probe.lua | sst | PASS | 1 |
| 6 | perf_now.lua | pnow | PASS | 101 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:192> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:192> [ZeD.QA] FPS readout on
LOG  : Lua          f:192> [ZeD.QA] windows reset (R)
LOG  : Lua          f:192> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:192> ZEDQA pre start
LOG  : Lua          f:192> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:193> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:252> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:252> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:252> ZEDQA layout pre default
LOG  : Lua          f:252> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:252> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:252> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:252> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:252> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:582> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:582> [ZeD.QA] windows reset (R)
LOG  : Lua          f:582> ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:582> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:587> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1062> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1062> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1062> ZEDQA pnw pinned both windows
LOG  : Lua          f:1062> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1082> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:1542> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1542> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1542> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:1542> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1572> ZEDQA stl DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:2022> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:2022> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2022> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:2022> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2082> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2502> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:2502> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2502> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2502> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:3165> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.347|p95=11.0|worst=17
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=828|sum=0.20 ms/frame
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.062 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.015 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.012 ms/frame|0.17 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.010 ms/frame|0.17 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.005 ms/frame|0.33 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.005 ms/frame|10.00 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer render 1x1 d0 vis=true Action bar
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ZeD_MoodleLayer prerender 48x0 d0 vis=true Moodles
LOG  : Lua          f:3765> ZEDQA pnow UIE|hud|0.003 ms/frame|0.67 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true 
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=17.1|ISUIElement draw calls per frame=1.4|TM calls per frame=5.2
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|LEAN|16.1|ZeD_BeltHUD|drawRect 12.3, drawTextureScaledAspect 2.4, drawText 1.4
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|TM|3.3|MeasureStringX
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:4005> ZEDQA pnow CEN|hud|TM|1.7|getFontHeight
LOG  : Lua          f:4669> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.333|p95=14.0|worst=18
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=0.68
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.432 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.100 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.058 ms/frame|0.33 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.053 ms/frame|0.33 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.042 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.023 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.007 ms/frame|0.33 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.42 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.08 calls/frame|ZeD_Button update 124x54 d2
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.17 calls/frame|ISPanel update 724x869 d1
LOG  : Lua          f:5269> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=88.2|ISUIElement draw calls per frame=2.2|TM calls per frame=30.4
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|LEAN|62.3|ZeD_Panel|drawRect 40.3, drawText 9.3, drawTextureScaledAspect 7.0, drawTextureScaled 4.7, drawRectBorder 1.0
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|UIE|0.8|ZeD_Panel|setStencilRect 0.8
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|TM|24.8|MeasureStringX
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5509> ZEDQA pnow CEN|pair_loot|TM|5.5|getFontHeight
LOG  : Lua          f:5513> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6174> ZEDQA pnow FRAME|card|frames=600|avgMs=8.422|p95=15.0|worst=22
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|frames=600|frameMs=8.34|sumPreRender=0.80
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.438 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.137 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.073 ms/frame|0.17 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.035 ms/frame|0.17 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.030 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.028 ms/frame|0.33 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.005 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.005 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.005 ms/frame|0.33 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.003 ms/frame|0.17 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6774> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ZeD_Panel render 455x769 d1
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=105.7|ISUIElement draw calls per frame=2.6|TM calls per frame=34.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|64.4|ZeD_Panel|drawRect 41.7, drawText 9.4, drawTextureScaledAspect 7.5, drawTextureScaled 4.8, drawRectBorder 1.0
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|16.1|ZeD_BeltHUD|drawRect 12.3, drawTextureScaledAspect 2.4, drawText 1.4
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|14.2|ZeD_ItemCard|drawRect 10.9, drawText 3.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|7.2|ZeD_Window|drawRect 5.5, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|2.9|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3, drawText 0.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|TM|28.3|MeasureStringX
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:7014> ZEDQA pnow CEN|card|TM|5.8|getFontHeight
LOG  : Lua          f:7677> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.418|p95=17.0|worst=21
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|frames=600|frameMs=8.36|sumPreRender=0.94
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.252 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.228 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.135 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.087 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.085 ms/frame|0.17 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.043 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.032 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.030 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.025 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.018 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:8277> ZEDQA pnow PROF|maps|0.002 ms/frame|0.08 calls/frame|ZeD_WindowOverlay update 745x869 d1
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=127.2|ISUIElement draw calls per frame=8.2|TM calls per frame=33.9
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|LEAN|101.2|ZeD_Panel|drawRect 76.8, drawText 10.3, drawTextureScaledAspect 8.2, drawTextureScaled 4.7, drawRectBorder 1.2
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|LEAN|6.7|ZeD_Window|drawRect 5.0, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|UIE|5.8|ZeD_WorldMap|drawRect 4.8, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|TM|26.8|MeasureStringX
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8517> ZEDQA pnow CEN|maps|TM|7.0|getFontHeight
LOG  : Lua          f:9180> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.455|p95=15.0|worst=26
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|frames=600|frameMs=8.51|sumPreRender=0.95
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.262 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.240 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.205 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.105 ms/frame|0.68 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.032 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.032 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.027 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.018 ms/frame|0.51 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.005 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9780> ZEDQA pnow PROF|craft|0.002 ms/frame|0.17 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=104.2|ISUIElement draw calls per frame=2.7|TM calls per frame=38.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|74.5|ZeD_Panel|drawRect 48.3, drawText 11.8, drawTextureScaledAspect 8.5, drawTextureScaled 4.8, drawRectBorder 1.0
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|16.1|ZeD_BeltHUD|drawRect 12.3, drawTextureScaledAspect 2.4, drawText 1.4
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|7.3|ZeD_Window|drawRect 5.6, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|2.6|ZeD_SearchField|drawRect 2.4, drawRectBorder 0.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|TM|30.0|MeasureStringX
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:10020> ZEDQA pnow CEN|craft|TM|8.0|getFontHeight
LOG  : Lua          f:10683> ZEDQA pnow FRAME|health|frames=600|avgMs=8.415|p95=17.0|worst=24
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|frames=600|frameMs=8.37|sumPreRender=0.97
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.258 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.235 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.198 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.132 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.042 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.027 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.025 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.022 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.015 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.005 ms/frame|0.17 calls/frame|ZeD_Panel render 587x769 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.005 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.002 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:11283> ZEDQA pnow PROF|health|0.002 ms/frame|0.33 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=116.3|ISUIElement draw calls per frame=2.6|TM calls per frame=50.6
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|LEAN|89.7|ZeD_Panel|drawRect 59.8, drawText 15.7, drawTextureScaledAspect 7.2, drawTextureScaled 5.5, drawRectBorder 1.5
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|LEAN|16.1|ZeD_BeltHUD|drawRect 12.3, drawTextureScaledAspect 2.4, drawText 1.4
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|LEAN|6.8|ZeD_Window|drawRect 5.1, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|TM|30.0|MeasureStringX
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
LOG  : Lua          f:11523> ZEDQA pnow CEN|health|TM|20.5|getFontHeight
LOG  : Lua          f:12186> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.333|p95=15.0|worst=17
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|frames=600|frameMs=8.33|sumPreRender=0.98
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.267 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.240 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.203 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.118 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.042 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.033 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.020 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12786> ZEDQA pnow PROF|skills|0.002 ms/frame|0.50 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=118.6|ISUIElement draw calls per frame=2.7|TM calls per frame=44.0
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|89.3|ZeD_Panel|drawRect 58.3, drawText 17.6, drawTextureScaledAspect 7.2, drawTextureScaled 4.8, drawRectBorder 1.5
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|16.1|ZeD_BeltHUD|drawRect 12.3, drawTextureScaledAspect 2.4, drawText 1.4
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|6.8|ZeD_Window|drawRect 5.1, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|2.6|ZeD_TabFindField|drawRect 2.4, drawRectBorder 0.2
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|TM|32.5|MeasureStringX
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
LOG  : Lua          f:13026> ZEDQA pnow CEN|skills|TM|11.3|getFontHeight
LOG  : Lua          f:13689> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.355|p95=16.0|worst=24
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|frames=600|frameMs=8.32|sumPreRender=1.00
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.263 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.245 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.222 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.092 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.047 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.028 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.028 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.012 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.008 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.007 ms/frame|0.17 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.007 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:14289> ZEDQA pnow PROF|equip|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=127.8|ISUIElement draw calls per frame=5.5|TM calls per frame=42.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|99.2|ZeD_Panel|drawRect 66.5, drawText 17.7, drawTextureScaledAspect 8.2, drawTextureScaled 5.3, drawRectBorder 1.5
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|15.7|ZeD_BeltHUD|drawRect 12.0, drawTextureScaledAspect 2.3, drawText 1.3
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|6.8|ZeD_Window|drawRect 5.2, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|2.5|ZeD_TabFindField|drawRect 2.3, drawRectBorder 0.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|UIE|4.0|ZeD_Panel|drawTextureScaledUniform 2.8, setStencilRect 1.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|TM|29.6|MeasureStringX
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
LOG  : Lua          f:14529> ZEDQA pnow CEN|equip|TM|12.5|getFontHeight
LOG  : Lua          f:14541> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14541> ZEDQA pnow DONE
```
