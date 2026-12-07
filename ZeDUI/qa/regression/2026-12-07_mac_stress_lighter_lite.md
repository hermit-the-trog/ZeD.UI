# Mac laptop, lighter, lite style (v1.0.23)

zedqa_run_mac.py, started 2026-12-07 11:47, manifest perf_stress_lite.txt, game folder: a staged copy (-cachedir), -debug -nosteam. Quit: quit to the menu, then to the desktop.

| # | Script | Tag | Status | Seconds |
|---|---|---|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |
| 2 | perf292_probe.lua | p292 | PASS | 1 |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |
| 5 | stress_probe.lua | sst | PASS | 1 |
| 6 | perf_now.lua | pnow | PASS | 109 |

## zedqa_prelude.lua (pre, PASS)

```
LOG  : Lua          f:343> [ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:343> [ZeD.QA] FPS readout on
LOG  : Lua          f:343> [ZeD.QA] windows reset (R)
LOG  : Lua          f:343> ZEDQA pre the Lua console was open: closed
LOG  : Lua          f:343> ZEDQA pre start
LOG  : Lua          f:343> [ZeD.QA] run #1 ok=true
LOG  : Lua          f:344> [ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 3456x2234
LOG  : Lua          f:403> ZEDQA pre char true world true speed 1 ticks 60 frames 61
LOG  : Lua          f:403> ZEDQA pre search overlay: enabled false, override false, manager false
LOG  : Lua          f:403> ZEDQA layout pre default
LOG  : Lua          f:403> ZEDQA pre layout char 995,0 723x869 rolled false pinned true/true
LOG  : Lua          f:403> ZEDQA pre layout world 1738,0 723x869 rolled false pinned true/true
LOG  : Lua          f:403> ZEDQA pre ZeD version=1.0.23 dir=~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:403> ZEDQA pre tabs: Character loot | World loot
LOG  : Lua          f:403> ZEDQA pre DONE
```

## perf292_probe.lua (p292, PASS)

```
LOG  : Lua          f:823> [ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:823> [ZeD.QA] windows reset (R)
LOG  : Lua          f:823> ZEDQA p292 perfLevel 2 uiRenderFPS 30 offscreen true version 1.0.23 dir ~/ZomboidStaged/mods/ZeD-UI
LOG  : Lua          f:823> [ZeD.QA] run #2 ok=true
LOG  : Lua          f:828> ZEDQA p292 DONE
ERROR: General      f:982 at ImportedSkeleton.collectBoneFrames  > Could not find bone index for node name: "F_ALICE_PackODD"
```

## zedqa_pin_windows.lua (pnw, PASS)

```
LOG  : Lua          f:1243> [ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1243> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1243> ZEDQA pnw pinned both windows
LOG  : Lua          f:1243> [ZeD.QA] run #3 ok=true
LOG  : Lua          f:1263> ZEDQA pnw DONE
```

## zedqa_style_lite.lua (stl, PASS)

```
LOG  : Lua          f:1663> [ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:1663> [ZeD.QA] windows reset (R)
LOG  : Lua          f:1663> ZEDQA stl Style Lite set true, lite() true
LOG  : Lua          f:1663> [ZeD.QA] run #4 ok=true
LOG  : Lua          f:1693> ZEDQA stl DONE
```

## stress_probe.lua (sst, PASS)

```
LOG  : Lua          f:2113> [ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:2113> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2113> ZEDQA sst at 925,13040 ghost true: zombies 300, bodies 80 (30 tiles), cars 54, floor items 240, inventory items 157
LOG  : Lua          f:2113> [ZeD.QA] run #5 ok=true
LOG  : Lua          f:2173> ZEDQA sst DONE
```

## perf_now.lua (pnow, PASS)

```
LOG  : Lua          f:2563> [ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=54 missing=get
LOG  : Lua          f:2563> [ZeD.QA] windows reset (R)
LOG  : Lua          f:2563> ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
LOG  : Lua          f:2563> [ZeD.QA] run #6 ok=true
LOG  : Lua          f:3226> ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=11.0|worst=13
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|frames=600|frameMs=8.36|top-level=27 elements=828|sum=0.34 ms/frame
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.108 ms/frame|0.25 calls/frame|ZeD_BeltHUD prerender 1211x116 d0 vis=true Belt
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.072 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Inventory
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.025 ms/frame|0.25 calls/frame|WaterMarkUI render 228x22 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.018 ms/frame|0.25 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.010 ms/frame|0.25 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.008 ms/frame|0.25 calls/frame|WaterMarkUI prerender 228x22 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.008 ms/frame|0.50 calls/frame|ISButton render 48x36 d1 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.008 ms/frame|0.25 calls/frame|ZeD_ErrorNotice prerender 79x79 d0 vis=true ErrorNotice
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ISButton prerender 228x23 d1 vis=true 42.22.2 3d39148846 pzBul
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.005 ms/frame|0.25 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ISInventoryPage update 1152x744 d0 vis=false Ground
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.005 ms/frame|0.25 calls/frame|ISEquippedItem render 53x621 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.003 ms/frame|1.01 calls/frame|ZeD_MessagesToasts render 1x1 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.003 ms/frame|0.25 calls/frame|ISButtonPrompt prerender 1x1 d0 vis=true 
LOG  : Lua          f:3826> ZEDQA pnow UIE|hud|0.003 ms/frame|10.00 calls/frame|ISComboBox update 195x23 d4 vis=true 
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=25.4|ISUIElement draw calls per frame=2.0|TM calls per frame=7.5
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|LEAN|23.9|ZeD_BeltHUD|drawRect 18.3, drawTextureScaledAspect 3.6, drawText 2.0
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|LEAN|1.5|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|TM|4.7|MeasureStringX
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|TM|0.3|MeasureStringY
LOG  : Lua          f:4066> ZEDQA pnow CEN|hud|TM|2.5|getFontHeight
LOG  : Lua          f:4733> ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.417|p95=14.0|worst=17
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.38|sumPreRender=1.01
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.662 ms/frame|0.50 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.145 ms/frame|1.01 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.077 ms/frame|0.50 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.067 ms/frame|0.50 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.053 ms/frame|1.01 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.022 ms/frame|0.16 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.50 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.50 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.50 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 993x769 d2
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.01 calls/frame|ZeD_Panel render 74x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.50 calls/frame|ISPanel prerender 724x869 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.01 calls/frame|ZeD_Panel render 0x769 d1
LOG  : Lua          f:5333> ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 74x769 d1
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=136.7|ISUIElement draw calls per frame=3.4|TM calls per frame=46.9
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|96.6|ZeD_Panel|drawRect 62.5, drawText 14.5, drawTextureScaledAspect 10.8, drawTextureScaled 7.2, drawRectBorder 1.6
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|24.3|ZeD_BeltHUD|drawRect 18.6, drawTextureScaledAspect 3.6, drawText 2.1
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|10.1|ZeD_Window|drawRect 7.5, drawRectBorder 1.6, drawText 0.5, drawTextureScaledAspect 0.5
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|4.1|ZeD_WindowOverlay|drawRect 3.6, drawRectBorder 0.5
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|LEAN|1.6|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.5, drawTextureScaledAspect 0.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|1.3|ZeD_Panel|setStencilRect 1.3
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|38.2|MeasureStringX
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|0.3|MeasureStringY
LOG  : Lua          f:5573> ZEDQA pnow CEN|pair_loot|TM|8.5|getFontHeight
LOG  : Lua          f:5577> ZEDQA pnow NOTE card item ID Card: Ike Fontaine
LOG  : Lua          f:6238> ZEDQA pnow FRAME|card|frames=600|avgMs=8.587|p95=14.0|worst=18
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|frames=600|frameMs=8.75|sumPreRender=1.23
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.703 ms/frame|0.52 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.160 ms/frame|1.05 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.142 ms/frame|0.26 calls/frame|ZeD_ItemCard render 455x769 d2
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.050 ms/frame|0.26 calls/frame|ZeD_Window prerender 1200x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.045 ms/frame|0.52 calls/frame|ZeD_Panel prerender 455x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.040 ms/frame|0.26 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.033 ms/frame|0.26 calls/frame|ZeD_WindowOverlay render 1200x869 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.020 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.018 ms/frame|0.26 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 1200x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.008 ms/frame|0.26 calls/frame|ZeD_Window render 1200x869 d0
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.005 ms/frame|0.26 calls/frame|ZeD_ItemCard prerender 455x769 d2
LOG  : Lua          f:6838> ZEDQA pnow PROF|card|0.002 ms/frame|0.52 calls/frame|ZeD_Panel render 597x769 d1
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=170.2|ISUIElement draw calls per frame=4.1|TM calls per frame=54.9
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|103.7|ZeD_Panel|drawRect 67.1, drawText 15.1, drawTextureScaledAspect 12.1, drawTextureScaled 7.7, drawRectBorder 1.6
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|25.8|ZeD_BeltHUD|drawRect 19.8, drawTextureScaledAspect 3.8, drawText 2.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|22.8|ZeD_ItemCard|drawRect 17.6, drawText 5.2
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|11.6|ZeD_Window|drawRect 8.8, drawRectBorder 1.6, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|4.7|ZeD_WindowOverlay|drawRect 3.8, drawRectBorder 0.6, drawText 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|LEAN|1.6|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|1.6|ZeD_Panel|setStencilRect 1.6
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|UIE|0.3|ZeD_ItemCard|setStencilRect 0.3
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|45.3|MeasureStringX
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|0.3|MeasureStringY
LOG  : Lua          f:7078> ZEDQA pnow CEN|card|TM|9.4|getFontHeight
LOG  : Lua          f:7741> ZEDQA pnow FRAME|maps|frames=600|avgMs=9.342|p95=16.0|worst=19
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|frames=600|frameMs=9.26|sumPreRender=1.47
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.387 ms/frame|0.28 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.367 ms/frame|0.28 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.197 ms/frame|0.28 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.177 ms/frame|1.11 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.107 ms/frame|0.28 calls/frame|ZeD_WorldMap render 993x541 d2
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.058 ms/frame|0.28 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.047 ms/frame|0.28 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.043 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.038 ms/frame|0.84 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.035 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.007 ms/frame|0.28 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:8341> ZEDQA pnow PROF|maps|0.002 ms/frame|0.28 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=219.4|ISUIElement draw calls per frame=14.1|TM calls per frame=58.2
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|174.5|ZeD_Panel|drawRect 132.5, drawText 17.8, drawTextureScaledAspect 14.1, drawTextureScaled 8.0, drawRectBorder 2.0
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|27.0|ZeD_BeltHUD|drawRect 20.7, drawTextureScaledAspect 4.0, drawText 2.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|11.5|ZeD_Window|drawRect 8.6, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|4.6|ZeD_WindowOverlay|drawRect 4.0, drawRectBorder 0.6
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.9, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|10.1|ZeD_WorldMap|drawRect 8.3, drawText 0.9, drawRectBorder 0.6, setStencilRect 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|1.7|ZeD_Panel|setStencilRect 1.7
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|UIE|0.9|WaterMarkUI|drawTextRight 0.9
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|45.9|MeasureStringX
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|0.3|MeasureStringY
LOG  : Lua          f:8581> ZEDQA pnow CEN|maps|TM|12.1|getFontHeight
LOG  : Lua          f:9244> ZEDQA pnow FRAME|craft|frames=600|avgMs=9.142|p95=15.0|worst=25
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|frames=600|frameMs=9.14|sumPreRender=1.41
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.388 ms/frame|0.28 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.368 ms/frame|0.28 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.250 ms/frame|0.28 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.178 ms/frame|1.10 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.045 ms/frame|0.28 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.038 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.038 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.037 ms/frame|0.28 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.035 ms/frame|0.82 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.017 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.010 ms/frame|0.28 calls/frame|ISTextEntryBox prerender 477x54 d3
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.008 ms/frame|0.55 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.007 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:9844> ZEDQA pnow PROF|craft|0.005 ms/frame|0.28 calls/frame|ZeD_SearchField prerender 527x54 d2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=170.3|ISUIElement draw calls per frame=4.5|TM calls per frame=62.1
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|121.7|ZeD_Panel|drawRect 79.0, drawText 19.3, drawTextureScaledAspect 14.0, drawTextureScaled 7.8, drawRectBorder 1.7
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|26.2|ZeD_BeltHUD|drawRect 20.1, drawTextureScaledAspect 3.9, drawText 2.2
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|12.0|ZeD_Window|drawRect 9.2, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|4.5|ZeD_WindowOverlay|drawRect 3.9, drawRectBorder 0.6
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|4.2|ZeD_SearchField|drawRect 3.9, drawRectBorder 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|48.7|MeasureStringX
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|0.3|MeasureStringY
LOG  : Lua          f:10084> ZEDQA pnow CEN|craft|TM|13.1|getFontHeight
LOG  : Lua          f:10747> ZEDQA pnow FRAME|health|frames=600|avgMs=9.178|p95=15.0|worst=19
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|frames=600|frameMs=9.12|sumPreRender=1.49
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.417 ms/frame|0.27 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.395 ms/frame|0.27 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.318 ms/frame|0.27 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.153 ms/frame|1.09 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.057 ms/frame|0.27 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.053 ms/frame|0.27 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.038 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.027 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.023 ms/frame|0.82 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.005 ms/frame|0.27 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.003 ms/frame|0.55 calls/frame|ISPanel render 724x869 d1
LOG  : Lua          f:11347> ZEDQA pnow PROF|health|0.003 ms/frame|0.35 calls/frame|ZeD_SearchField update 414x54 d2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=190.1|ISUIElement draw calls per frame=4.2|TM calls per frame=82.5
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|146.6|ZeD_Panel|drawRect 97.7, drawText 25.7, drawTextureScaledAspect 11.7, drawTextureScaled 8.9, drawRectBorder 2.5
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|26.2|ZeD_BeltHUD|drawRect 20.1, drawTextureScaledAspect 3.9, drawText 2.2
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|11.2|ZeD_Window|drawRect 8.4, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|4.5|ZeD_WindowOverlay|drawRect 3.9, drawRectBorder 0.6
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|48.7|MeasureStringX
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|0.3|MeasureStringY
LOG  : Lua          f:11587> ZEDQA pnow CEN|health|TM|33.5|getFontHeight
LOG  : Lua          f:12250> ZEDQA pnow FRAME|skills|frames=600|avgMs=9.067|p95=15.0|worst=20
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|frames=600|frameMs=9.12|sumPreRender=1.52
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.415 ms/frame|0.27 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.370 ms/frame|0.27 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.327 ms/frame|0.27 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.173 ms/frame|1.09 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.052 ms/frame|0.27 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.045 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.035 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.033 ms/frame|0.27 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.015 ms/frame|0.27 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.013 ms/frame|0.82 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.012 ms/frame|0.27 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.007 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:12850> ZEDQA pnow PROF|skills|0.007 ms/frame|0.27 calls/frame|ZeD_Window render 745x869 d0
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=196.6|ISUIElement draw calls per frame=4.5|TM calls per frame=72.7
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|148.2|ZeD_Panel|drawRect 96.6, drawText 29.2, drawTextureScaledAspect 11.9, drawTextureScaled 7.9, drawRectBorder 2.6
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|26.6|ZeD_BeltHUD|drawRect 20.4, drawTextureScaledAspect 4.0, drawText 2.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|11.3|ZeD_Window|drawRect 8.5, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|4.5|ZeD_WindowOverlay|drawRect 4.0, drawRectBorder 0.6
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|4.2|ZeD_TabFindField|drawRect 4.0, drawRectBorder 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|2.0|ZeD_Panel|setStencilRect 2.0
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|53.7|MeasureStringX
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|0.3|MeasureStringY
LOG  : Lua          f:13090> ZEDQA pnow CEN|skills|TM|18.7|getFontHeight
LOG  : Lua          f:13753> ZEDQA pnow FRAME|equip|frames=600|avgMs=9.140|p95=16.0|worst=19
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|frames=600|frameMs=9.15|sumPreRender=1.58
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.442 ms/frame|0.28 calls/frame|ZeD_Panel prerender 993x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.393 ms/frame|0.28 calls/frame|ZeD_Panel prerender 587x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.338 ms/frame|0.28 calls/frame|ZeD_Panel prerender 597x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.160 ms/frame|1.10 calls/frame|ZeD_Panel prerender 74x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.060 ms/frame|0.28 calls/frame|ZeD_Window prerender 745x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.048 ms/frame|0.28 calls/frame|ZeD_Window prerender 1728x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.042 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 745x869 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.037 ms/frame|0.28 calls/frame|ZeD_WindowOverlay render 1728x869 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.025 ms/frame|0.82 calls/frame|ZeD_Panel prerender 0x769 d1
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.018 ms/frame|0.28 calls/frame|ISTextEntryBox prerender 364x54 d3
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.017 ms/frame|0.09 calls/frame|ZeD_Window update 1728x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.007 ms/frame|0.28 calls/frame|ZeD_TabFindField render 414x54 d2
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.007 ms/frame|0.09 calls/frame|ZeD_Window update 745x869 d0
LOG  : Lua          f:14353> ZEDQA pnow PROF|equip|0.003 ms/frame|0.28 calls/frame|ZeD_Window render 1728x869 d0
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=214.1|ISUIElement draw calls per frame=9.2|TM calls per frame=70.5
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|166.1|ZeD_Panel|drawRect 111.4, drawText 29.6, drawTextureScaledAspect 13.7, drawTextureScaled 8.9, drawRectBorder 2.5
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|26.2|ZeD_BeltHUD|drawRect 20.1, drawTextureScaledAspect 3.9, drawText 2.2
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|11.4|ZeD_Window|drawRect 8.7, drawRectBorder 1.7, drawText 0.6, drawTextureScaledAspect 0.6
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|4.5|ZeD_WindowOverlay|drawRect 3.9, drawRectBorder 0.6
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|4.2|ZeD_TabFindField|drawRect 3.9, drawRectBorder 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|LEAN|1.7|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.6, drawTextureScaledAspect 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|6.7|ZeD_Panel|drawTextureScaledUniform 4.7, setStencilRect 2.0
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|1.4|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|0.8|WaterMarkUI|drawTextRight 0.8
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|UIE|0.3|ISTextEntryBox|drawText 0.3
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|49.3|MeasureStringX
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|0.3|MeasureStringY
LOG  : Lua          f:14593> ZEDQA pnow CEN|equip|TM|20.9|getFontHeight
LOG  : Lua          f:14605> ZEDQA pnow END char=loot world=loot
LOG  : Lua          f:14605> ZEDQA pnow DONE
```
