# Mac laptop, lightest, full style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:50, manifest perf_stress_full.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 1 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | stress_probe.lua | sst | PASS | 1 |
| 5 | perf_now.lua | pnow | PASS | 101 |
| 6 | suite_perf.lua | perf | PASS | 23 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:282> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:282> [ZeD.QA] FPS readout on
LOG  : Lua          f:282> [ZeD.QA] windows reset (R)
LOG  : Lua          f:282> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:282> ZEDQA pre start
LOG  : Lua          f:282> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:283> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:342> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:342> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:342> ZEDQA layout pre default
LOG  : Lua          f:342> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:342> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:342> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:342> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:342> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:702> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:702> [ZeD.QA] windows reset (R)
LOG  : Lua          f:702> ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:702> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:707> ZEDQA p292 DONE
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1182> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1182> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1182> ZEDQA pnw pinned both windows
LOG  : Lua          f:1182> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1202> ZEDQA pnw DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:1662> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1662> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1662> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:1662> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1722> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2142> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:2142> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2142> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2142> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2805> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=11.0|worst=13
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=828|sum=0.26 ms/frame
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.095 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 1434x116 d0 vis=true Belt
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.025 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.013 ms/frame|0.17 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISBackButtonWheel update 708x708 d0 vis=false 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ISHotbar update 194x82 d0 vis=true 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|ZeD_MMSandboxIG update 745x455 d1 vis=false Project Zomboid
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ISButton render 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.005 ms/frame|0.33 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.005 ms/frame|0.17 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ZeD_MMWindow update 745x455 d1 vis=true Project Zomboid
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.003 ms/frame|0.17 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.003 ms/frame|10.00 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.003 ms/frame|0.08 calls/frame|ZeD_MMOptions update 745x455 d1 vis=false Project Zomboid
LOG  : Lua          f:3405> ZEDQA pnow UIE|hud|0.003 ms/frame|0.83 calls/frame|ISGradientBar update 320x10 d3 vis=false 
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=18.6|ISUIElement draw calls per frame=1.4|TM calls per frame=5.2
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|LEAN|17.6|ZeD_BeltHUD|drawRect 13.7, drawTextureScaledAspect 2.6, drawText 1.4
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|TM|3.3|MeasureStringX
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
LOG  : Lua          f:3645> ZEDQA pnow CEN|hud|TM|1.7|getFontHeight
LOG  : Lua          f:4309> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.357|p95=15.0|worst=18
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.33|sumPreRender=0.67
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.428 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.105 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.063 ms/frame|0.33 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.038 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.027 ms/frame|0.33 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.015 ms/frame|0.17 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.67 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_Panel update 597x769 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_WindowOverlay update 745x869 d1
LOG  : Lua          f:4909> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=78.7|ISUIElement draw calls per frame=2.2|TM calls per frame=29.4
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|LEAN|51.3|ZeD_Panel|drawRect 29.3, drawText 9.3, drawTextureScaledAspect 7.0, drawTextureScaled 4.7, drawRectBorder 1.0
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|LEAN|6.5|ZeD_Window|drawRect 4.8, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|UIE|0.8|ZeD_Panel|setStencilRect 0.8
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|TM|23.8|MeasureStringX
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
LOG  : Lua          f:5149> ZEDQA pnow CEN|pair_loot|TM|5.5|getFontHeight
LOG  : Lua          f:5153> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:5814> ZEDQA pnow FRAME|card|frames=600|avgMs=8.337|p95=15.0|worst=17
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|frames=600|frameMs=8.33|sumPreRender=0.78
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.427 ms/frame|0.33 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.108 ms/frame|0.17 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.100 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.030 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.028 ms/frame|0.17 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.027 ms/frame|0.33 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.027 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.022 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.007 ms/frame|0.33 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.005 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ZeD_Panel render 455x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.002 ms/frame|0.17 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6414> ZEDQA pnow PROF|card|0.002 ms/frame|0.33 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=93.5|ISUIElement draw calls per frame=2.5|TM calls per frame=32.4
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|51.8|ZeD_Panel|drawRect 29.7, drawText 9.2, drawTextureScaledAspect 7.3, drawTextureScaled 4.7, drawRectBorder 1.0
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|13.7|ZeD_ItemCard|drawRect 10.0, drawText 3.2, drawTextureScaledAspect 0.5
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|7.0|ZeD_Window|drawRect 5.3, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|2.8|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3, drawText 0.2
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|TM|26.6|MeasureStringX
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
LOG  : Lua          f:6654> ZEDQA pnow CEN|card|TM|5.7|getFontHeight
LOG  : Lua          f:7317> ZEDQA pnow FRAME|maps|frames=600|avgMs=8.343|p95=16.0|worst=19
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|frames=600|frameMs=8.33|sumPreRender=0.84
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.218 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.200 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.113 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.103 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.077 ms/frame|0.17 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.037 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.030 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.027 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.017 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.013 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.003 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.002 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.000 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:7917> ZEDQA pnow PROF|maps|0.000 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=108.7|ISUIElement draw calls per frame=8.2|TM calls per frame=32.9
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|LEAN|81.2|ZeD_Panel|drawRect 56.8, drawText 10.3, drawTextureScaledAspect 8.2, drawTextureScaled 4.7, drawRectBorder 1.2
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|LEAN|6.7|ZeD_Window|drawRect 5.0, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|UIE|5.8|ZeD_WorldMap|drawRect 4.8, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|TM|25.8|MeasureStringX
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
LOG  : Lua          f:8157> ZEDQA pnow CEN|maps|TM|7.0|getFontHeight
LOG  : Lua          f:8820> ZEDQA pnow FRAME|craft|frames=600|avgMs=8.398|p95=15.0|worst=22
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|frames=600|frameMs=8.51|sumPreRender=0.90
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.230 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.222 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.197 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.102 ms/frame|0.69 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.032 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.030 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.027 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.022 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.020 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.013 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.007 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_SearchField render 527x54 d2
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.002 ms/frame|0.52 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:9420> ZEDQA pnow PROF|craft|0.002 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=93.4|ISUIElement draw calls per frame=2.7|TM calls per frame=37.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|62.2|ZeD_Panel|drawRect 36.0, drawText 11.8, drawTextureScaledAspect 8.5, drawTextureScaled 4.8, drawRectBorder 1.0
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|17.6|ZeD_BeltHUD|drawRect 13.7, drawTextureScaledAspect 2.6, drawText 1.4
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|7.3|ZeD_Window|drawRect 5.6, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|2.6|ZeD_SearchField|drawRect 2.4, drawRectBorder 0.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|TM|29.0|MeasureStringX
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
LOG  : Lua          f:9660> ZEDQA pnow CEN|craft|TM|8.0|getFontHeight
LOG  : Lua          f:10323> ZEDQA pnow FRAME|health|frames=600|avgMs=8.333|p95=15.0|worst=18
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|frames=600|frameMs=8.33|sumPreRender=0.89
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.248 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.230 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.187 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.082 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.043 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.030 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.023 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.022 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.018 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.002 ms/frame|0.17 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.002 ms/frame|0.17 calls/frame|ZeD_WindowOverlay prerender 745x869 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.002 ms/frame|0.33 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:10923> ZEDQA pnow PROF|health|0.000 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=101.2|ISUIElement draw calls per frame=2.5|TM calls per frame=48.4
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|LEAN|73.7|ZeD_Panel|drawRect 44.5, drawText 15.3, drawTextureScaledAspect 7.0, drawTextureScaled 5.3, drawRectBorder 1.5
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|LEAN|17.2|ZeD_BeltHUD|drawRect 13.3, drawTextureScaledAspect 2.5, drawText 1.3
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|LEAN|6.7|ZeD_Window|drawRect 5.0, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.3, drawRectBorder 0.3
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|UIE|0.8|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|TM|28.2|MeasureStringX
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
LOG  : Lua          f:11163> ZEDQA pnow CEN|health|TM|20.0|getFontHeight
LOG  : Lua          f:11826> ZEDQA pnow FRAME|skills|frames=600|avgMs=8.352|p95=17.0|worst=19
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|frames=600|frameMs=8.41|sumPreRender=0.95
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.253 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.238 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.187 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.115 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.047 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.027 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.025 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.023 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.008 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.007 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.003 ms/frame|0.67 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:12426> ZEDQA pnow PROF|skills|0.003 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=108.8|ISUIElement draw calls per frame=2.7|TM calls per frame=43.0
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|78.1|ZeD_Panel|drawRect 47.0, drawText 17.6, drawTextureScaledAspect 7.2, drawTextureScaled 4.8, drawRectBorder 1.5
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|17.6|ZeD_BeltHUD|drawRect 13.7, drawTextureScaledAspect 2.6, drawText 1.4
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|6.8|ZeD_Window|drawRect 5.1, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|2.6|ZeD_TabFindField|drawRect 2.4, drawRectBorder 0.2
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|TM|31.5|MeasureStringX
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
LOG  : Lua          f:12666> ZEDQA pnow CEN|skills|TM|11.3|getFontHeight
LOG  : Lua          f:13329> ZEDQA pnow FRAME|equip|frames=600|avgMs=8.392|p95=16.0|worst=19
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|frames=600|frameMs=8.38|sumPreRender=0.93
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.255 ms/frame|0.17 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.228 ms/frame|0.17 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.193 ms/frame|0.17 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.117 ms/frame|0.67 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.042 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.033 ms/frame|0.17 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.022 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.018 ms/frame|0.17 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.008 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.003 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 414x54 d2
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:13929> ZEDQA pnow PROF|equip|0.003 ms/frame|0.17 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=116.7|ISUIElement draw calls per frame=5.6|TM calls per frame=42.3
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|85.8|ZeD_Panel|drawRect 52.3, drawText 18.1, drawTextureScaledAspect 8.4, drawTextureScaled 5.5, drawRectBorder 1.5
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|17.6|ZeD_BeltHUD|drawRect 13.7, drawTextureScaledAspect 2.6, drawText 1.4
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|7.0|ZeD_Window|drawRect 5.3, drawRectBorder 1.0, drawText 0.3, drawTextureScaledAspect 0.3
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|2.7|ZeD_WindowOverlay|drawRect 2.4, drawRectBorder 0.3
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|2.6|ZeD_TabFindField|drawRect 2.4, drawRectBorder 0.2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.3, drawTextureScaledAspect 0.2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|UIE|4.1|ZeD_Panel|drawTextureScaledUniform 2.9, setStencilRect 1.2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|UIE|0.5|WaterMarkUI|drawTextRight 0.5
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|TM|29.3|MeasureStringX
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
LOG  : Lua          f:14169> ZEDQA pnow CEN|equip|TM|12.8|getFontHeight
LOG  : Lua          f:14181> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14181> ZEDQA pnow DONE
```

## suite_perf.lua (perf, PASS)

```
LOG  : Lua          f:14592> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:14592> [ZeD.QA] windows reset (R)
LOG  : Lua          f:14592> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:14802> ZEDQA perf char loot        avg=8.34ms/tick max=14ms
LOG  : Lua          f:15012> ZEDQA perf char equip       avg=8.37ms/tick max=15ms
LOG  : Lua          f:15222> ZEDQA perf char health      avg=8.36ms/tick max=15ms
LOG  : Lua          f:15432> ZEDQA perf char thermal     avg=8.57ms/tick max=17ms
LOG  : Lua          f:15642> ZEDQA perf char identity    avg=8.47ms/tick max=17ms
LOG  : Lua          f:15852> ZEDQA perf char journal     avg=8.42ms/tick max=16ms
LOG  : Lua          f:16062> ZEDQA perf char skills      avg=8.45ms/tick max=15ms
LOG  : Lua          f:16272> ZEDQA perf world craft      avg=8.43ms/tick max=19ms
LOG  : Lua          f:16482> ZEDQA perf world build      avg=8.54ms/tick max=15ms
LOG  : Lua          f:16692> ZEDQA perf world maps       avg=8.37ms/tick max=16ms
LOG  : Lua          f:16902> ZEDQA perf world forage     avg=8.36ms/tick max=14ms
LOG  : Lua          f:17112> ZEDQA perf world animals    avg=8.33ms/tick max=13ms
LOG  : Lua          f:17322> ZEDQA perf world loot       avg=8.33ms/tick max=14ms
LOG  : Lua          f:17322> ZEDQA perf world craft build: 11 elements, 0.03 ms per build
LOG  : Lua          f:17322> ZEDQA perf done
```
