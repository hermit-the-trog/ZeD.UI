# ZeD-UI regression - 2026-12-06 10:34 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:34:35 |
| Finished | 2026-12-06 10:41:24 (6 min 49 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.23 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\perf292_full.txt (7 scripts) |
| Result | **7/7 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 10000 to 10008 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 10007, 10008)
- pzrestorewin.ps1: fullScreen=false height=2160 width=3840
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (7 written by the run removed, 0 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 4 |  |  |
| 2 | perf292_probe.lua | p292 | PASS | 1 |  |  |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 4 | perf_now.lua | pnow | PASS | 104 |  |  |
| 5 | suite_perf.lua | perf | PASS | 23 |  |  |
| 6 | perf_micro.lua | pmic | PASS | 121 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 27 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 4 s

- go 10000 at 10:35:58

```text
[ZeD.QA] state #1 speed=1 paused=false player=915,13029 grid=15 inCar=false vehicles=18 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre moved from 915,13029,0 to the drag strip
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 17, Medium 14, Code 12; screen 1280x800
ZEDQA pre char true world true speed 1 ticks 299 frames 300
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 360,0 276x315 rolled false pinned true/true
ZEDQA pre layout world 644,0 276x315 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.23 dir=%USERPROFILE%\ZomboidStaged\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. perf292_probe.lua (`ZEDQA p292`) - PASS, 1 s

- go 10001 at 10:36:06

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:36:10

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 104 s

- go 10003 at 10:36:14

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.353|p95=12.0|worst=25
ZEDQA pnow UIE|hud|frames=600|frameMs=8.94|top-level=27 elements=828|sum=0.48 ms/frame
ZEDQA pnow UIE|hud|0.198 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.020 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.020 ms/frame|0.17 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.018 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.018 ms/frame|0.17 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.013 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.012 ms/frame|0.17 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.010 ms/frame|0.17 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.010 ms/frame|0.34 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.010 ms/frame|0.17 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.008 ms/frame|0.17 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.007 ms/frame|0.57 calls/frame|ISButton update 16x16 d1 vis=true
ZEDQA pnow UIE|hud|0.007 ms/frame|0.68 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true
ZEDQA pnow UIE|hud|0.007 ms/frame|0.08 calls/frame|ZeD_MMWindow update 400x300 d1 vis=true Project Zomboid
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=16.6|ISUIElement draw calls per frame=1.5|TM calls per frame=7.0
ZEDQA pnow CEN|hud|LEAN|15.7|ZeD_BeltHUD|drawRect 8.7, drawTextureScaledAspect 2.7, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|hud|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|hud|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|hud|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|hud|TM|4.4|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
ZEDQA pnow CEN|hud|TM|2.4|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.362|p95=16.0|worst=20
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.37|sumPreRender=1.05
ZEDQA pnow PROF|pair_loot|0.598 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.228 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.087 ms/frame|0.34 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.082 ms/frame|0.34 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.047 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.037 ms/frame|0.16 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.67 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.34 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.40 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.34 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.34 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.32 calls/frame|ZeD_Panel update 27x278 d1
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=85.9|ISUIElement draw calls per frame=2.4|TM calls per frame=21.9
ZEDQA pnow CEN|pair_loot|LEAN|41.1|ZeD_Panel|drawRect 25.6, drawText 5.6, drawTextureScaled 5.4, drawTextureScaledAspect 4.0, drawRectBorder 0.5
ZEDQA pnow CEN|pair_loot|LEAN|16.4|ZeD_Window|drawRect 14.5, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|pair_loot|LEAN|16.1|ZeD_BeltHUD|drawRect 8.9, drawTextureScaledAspect 2.8, drawRectBorder 2.3, drawText 2.1
ZEDQA pnow CEN|pair_loot|LEAN|11.4|ZeD_WindowOverlay|drawRect 11.0, drawRectBorder 0.4
ZEDQA pnow CEN|pair_loot|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|pair_loot|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|pair_loot|UIE|0.9|ZeD_Panel|setStencilRect 0.9
ZEDQA pnow CEN|pair_loot|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|pair_loot|TM|14.9|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|6.8|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=8.417|p95=17.0|worst=24
ZEDQA pnow PROF|card|frames=600|frameMs=8.35|sumPreRender=1.30
ZEDQA pnow PROF|card|0.585 ms/frame|0.33 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.237 ms/frame|0.17 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.182 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.068 ms/frame|0.17 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.048 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.047 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.045 ms/frame|0.33 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.038 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.023 ms/frame|0.33 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.007 ms/frame|0.17 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|card|0.005 ms/frame|0.17 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=103.4|ISUIElement draw calls per frame=2.7|TM calls per frame=26.6
ZEDQA pnow CEN|card|LEAN|40.7|ZeD_Panel|drawRect 25.5, drawTextureScaled 5.3, drawText 5.3, drawTextureScaledAspect 4.1, drawRectBorder 0.5
ZEDQA pnow CEN|card|LEAN|18.3|ZeD_ItemCard|drawRect 11.4, drawText 5.6, drawTextureScaledAspect 0.7, drawRectBorder 0.5
ZEDQA pnow CEN|card|LEAN|16.6|ZeD_Window|drawRect 14.7, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|card|LEAN|15.7|ZeD_BeltHUD|drawRect 8.7, drawTextureScaledAspect 2.7, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|card|LEAN|11.3|ZeD_WindowOverlay|drawRect 10.8, drawRectBorder 0.3, drawText 0.2
ZEDQA pnow CEN|card|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|card|UIE|1.0|ZeD_Panel|setStencilRect 1.0
ZEDQA pnow CEN|card|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|card|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
ZEDQA pnow CEN|card|TM|19.6|MeasureStringX
ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
ZEDQA pnow CEN|card|TM|6.8|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=8.428|p95=17.0|worst=28
ZEDQA pnow PROF|maps|frames=600|frameMs=8.44|sumPreRender=1.41
ZEDQA pnow PROF|maps|0.558 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.230 ms/frame|0.68 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.225 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.132 ms/frame|0.17 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.065 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.060 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.058 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.040 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.025 ms/frame|0.51 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.023 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.007 ms/frame|0.17 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.005 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.002 ms/frame|0.51 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=114.1|ISUIElement draw calls per frame=5.3|TM calls per frame=24.3
ZEDQA pnow CEN|maps|LEAN|70.2|ZeD_Panel|drawRect 53.0, drawText 6.3, drawTextureScaled 5.3, drawTextureScaledAspect 5.1, drawRectBorder 0.5
ZEDQA pnow CEN|maps|LEAN|16.2|ZeD_Window|drawRect 14.4, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|maps|LEAN|15.7|ZeD_BeltHUD|drawRect 8.7, drawTextureScaledAspect 2.7, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|maps|LEAN|11.1|ZeD_WindowOverlay|drawRect 10.8, drawRectBorder 0.3
ZEDQA pnow CEN|maps|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|maps|UIE|2.7|ZeD_WorldMap|drawRect 1.7, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
ZEDQA pnow CEN|maps|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|maps|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|maps|TM|16.1|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
ZEDQA pnow CEN|maps|TM|8.0|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.450|p95=16.0|worst=29
ZEDQA pnow PROF|craft|frames=600|frameMs=8.46|sumPreRender=1.28
ZEDQA pnow PROF|craft|0.530 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.253 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.212 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.088 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.048 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.045 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.025 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.025 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.025 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.018 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 172x21 d3
ZEDQA pnow PROF|craft|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.008 ms/frame|0.17 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|craft|0.007 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|craft|0.005 ms/frame|0.17 calls/frame|ZeD_Panel update 222x278 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=94.5|ISUIElement draw calls per frame=3.0|TM calls per frame=25.0
ZEDQA pnow CEN|craft|LEAN|46.4|ZeD_Panel|drawRect 29.6, drawText 6.8, drawTextureScaled 5.4, drawTextureScaledAspect 4.0, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|17.2|ZeD_Window|drawRect 15.2, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|craft|LEAN|16.1|ZeD_BeltHUD|drawRect 8.9, drawTextureScaledAspect 2.8, drawRectBorder 2.3, drawText 2.1
ZEDQA pnow CEN|craft|LEAN|11.4|ZeD_WindowOverlay|drawRect 11.0, drawRectBorder 0.4
ZEDQA pnow CEN|craft|LEAN|2.6|ZeD_SearchField|drawRect 2.4, drawRectBorder 0.2
ZEDQA pnow CEN|craft|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|craft|UIE|1.2|ZeD_Panel|setStencilRect 1.2
ZEDQA pnow CEN|craft|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|craft|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|craft|TM|16.8|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
ZEDQA pnow CEN|craft|TM|8.0|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=8.455|p95=18.0|worst=23
ZEDQA pnow PROF|health|frames=600|frameMs=8.38|sumPreRender=1.37
ZEDQA pnow PROF|health|0.540 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|0.437 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.162 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.072 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.047 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.042 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.038 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.025 ms/frame|0.50 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.003 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.003 ms/frame|0.25 calls/frame|ZeD_Panel update 0x278 d1
ZEDQA pnow PROF|health|0.002 ms/frame|0.34 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=107.4|ISUIElement draw calls per frame=2.8|TM calls per frame=41.6
ZEDQA pnow CEN|health|LEAN|62.5|ZeD_Panel|drawRect 39.4, drawText 11.9, drawTextureScaled 6.1, drawTextureScaledAspect 4.0, drawRectBorder 1.0
ZEDQA pnow CEN|health|LEAN|16.6|ZeD_Window|drawRect 14.7, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|health|LEAN|16.1|ZeD_BeltHUD|drawRect 8.9, drawTextureScaledAspect 2.8, drawRectBorder 2.3, drawText 2.1
ZEDQA pnow CEN|health|LEAN|11.4|ZeD_WindowOverlay|drawRect 11.0, drawRectBorder 0.4
ZEDQA pnow CEN|health|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|health|UIE|1.2|ZeD_Panel|setStencilRect 1.2
ZEDQA pnow CEN|health|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|health|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|health|TM|19.4|MeasureStringX
ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
ZEDQA pnow CEN|health|TM|22.0|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=8.410|p95=19.0|worst=27
ZEDQA pnow PROF|skills|frames=600|frameMs=9.03|sumPreRender=1.46
ZEDQA pnow PROF|skills|0.550 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|0.458 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.185 ms/frame|0.69 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.063 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.057 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.035 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.032 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.030 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.025 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.015 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|skills|0.013 ms/frame|0.17 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.012 ms/frame|0.17 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.005 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=111.0|ISUIElement draw calls per frame=2.9|TM calls per frame=33.8
ZEDQA pnow CEN|skills|LEAN|64.6|ZeD_Panel|drawRect 40.5, drawText 13.7, drawTextureScaled 5.3, drawTextureScaledAspect 3.9, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|16.2|ZeD_Window|drawRect 14.4, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|skills|LEAN|15.7|ZeD_BeltHUD|drawRect 8.7, drawTextureScaledAspect 2.7, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|skills|LEAN|11.1|ZeD_WindowOverlay|drawRect 10.8, drawRectBorder 0.3
ZEDQA pnow CEN|skills|LEAN|2.6|ZeD_TabFindField|drawRect 2.4, drawRectBorder 0.2
ZEDQA pnow CEN|skills|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
ZEDQA pnow CEN|skills|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|skills|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|skills|TM|21.5|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
ZEDQA pnow CEN|skills|TM|12.1|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=8.587|p95=21.0|worst=26
ZEDQA pnow PROF|equip|frames=600|frameMs=8.59|sumPreRender=1.74
ZEDQA pnow PROF|equip|0.765 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|0.552 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.150 ms/frame|0.69 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.067 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.048 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.038 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.037 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.030 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.018 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|equip|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.015 ms/frame|0.17 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.007 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.005 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=154.9|ISUIElement draw calls per frame=6.4|TM calls per frame=44.0
ZEDQA pnow CEN|equip|LEAN|103.7|ZeD_Panel|drawRect 64.1, drawText 23.8, drawTextureScaledAspect 8.1, drawTextureScaled 6.6, drawRectBorder 1.1
ZEDQA pnow CEN|equip|LEAN|18.0|ZeD_Window|drawRect 15.9, drawRectBorder 1.1, drawText 0.6, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|equip|LEAN|17.2|ZeD_BeltHUD|drawRect 9.6, drawTextureScaledAspect 3.0, drawRectBorder 2.4, drawText 2.2
ZEDQA pnow CEN|equip|LEAN|12.2|ZeD_WindowOverlay|drawRect 11.8, drawRectBorder 0.4
ZEDQA pnow CEN|equip|LEAN|2.8|ZeD_TabFindField|drawRect 2.6, drawRectBorder 0.2
ZEDQA pnow CEN|equip|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.6, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|equip|UIE|4.5|ZeD_Panel|drawTextureScaledUniform 3.2, setStencilRect 1.3
ZEDQA pnow CEN|equip|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|equip|UIE|0.8|WaterMarkUI|drawTextRight 0.8
ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|equip|TM|23.6|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
ZEDQA pnow CEN|equip|TM|20.2|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 23 s

- go 10004 at 10:38:01

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.43ms/tick max=19ms
ZEDQA perf char equip avg=8.88ms/tick max=32ms
ZEDQA perf char health avg=8.46ms/tick max=22ms
ZEDQA perf char thermal avg=8.64ms/tick max=20ms
ZEDQA perf char identity avg=8.43ms/tick max=19ms
ZEDQA perf char journal avg=8.33ms/tick max=15ms
ZEDQA perf char skills avg=8.47ms/tick max=21ms
ZEDQA perf world craft avg=8.37ms/tick max=25ms
ZEDQA perf world build avg=8.42ms/tick max=21ms
ZEDQA perf world maps avg=8.47ms/tick max=18ms
ZEDQA perf world forage avg=8.33ms/tick max=17ms
ZEDQA perf world animals avg=8.34ms/tick max=16ms
ZEDQA perf world loot avg=8.32ms/tick max=14ms
ZEDQA perf world craft build: 3 elements, 0.00 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 121 s

- go 10005 at 10:38:28

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|1.52 us per call
ZEDQA pmic MIC|rect java|0.50 us per call
ZEDQA pmic MIC|rect java cached|0.33 us per call
ZEDQA pmic MIC|text wrapper|7.40 us per call
ZEDQA pmic MIC|text java|0.69 us per call
ZEDQA pmic MIC|tex aspect wrapper|2.92 us per call
ZEDQA pmic MIC|tex aspect java|0.52 us per call
ZEDQA pmic MIC|measure TM|1.73 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|3.27 us per call
ZEDQA pmic MIC|text lean, 16 letters|4.00 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.46 us per call
ZEDQA pmic MIC|Text.zoomOf|1.31 us per call
ZEDQA pmic MIC|Text.scriptSwap|1.54 us per call
ZEDQA pmic MIC|Text.width|7.27 us per call
ZEDQA pmic MIC|T.px|0.35 us per call
ZEDQA pmic MIC|ZeD.tr|2.38 us per call
ZEDQA pmic MIC|Safe.on|0.40 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|0.88 us per call
ZEDQA pmic MIC|pcall of a new closure|0.33 us per call
ZEDQA pmic MIC|empty loop|0.10 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 27 s

- go 10006 at 10:40:32

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1351 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|1.875 ms/frame|2.9 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|0.743 ms/frame|0.3 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|0.302 ms/frame|0.2 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.167 ms/frame|1.2 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.157 ms/frame|0.3 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.143 ms/frame|0.3 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.132 ms/frame|0.3 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.108 ms/frame|37.4 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.087 ms/frame|84.4 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.085 ms/frame|1.2 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.082 ms/frame|0.3 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.080 ms/frame|2.4 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.078 ms/frame|0.3 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.067 ms/frame|0.3 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.065 ms/frame|2.4 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.063 ms/frame|23.3 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|1.7 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|0.3 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|7.6 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.058 ms/frame|14.7 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.055 ms/frame|1.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.050 ms/frame|9.3 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.048 ms/frame|0.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.045 ms/frame|2.8 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.043 ms/frame|1.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|0.7 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|0.3 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.037 ms/frame|0.4 calls/frame|Window._autoCollapse
ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|14.4 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|1.3 calls/frame|BeltHUD.wanted
ZEDQA pfn FPROF|pair_loot|0.030 ms/frame|5.7 calls/frame|ZeD.tr
ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|10.9 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|2.4 calls/frame|TP.colorSet
ZEDQA pfn FPROF|pair_loot|0.028 ms/frame|0.2 calls/frame|A.drawFillBar
ZEDQA pfn FPROF|pair_loot|0.027 ms/frame|0.3 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.027 ms/frame|2.9 calls/frame|Panel.drawRectBorder
ZEDQA pfn FPROF|pair_loot|0.025 ms/frame|0.2 calls/frame|A.drawSegFill
ZEDQA pfn FPROF|pair_loot|0.025 ms/frame|1.4 calls/frame|M.buttonW
ZEDQA pfn FPROF|pair_loot|0.023 ms/frame|0.3 calls/frame|IR.headFit
ZEDQA pfn FPROF|pair_loot|0.023 ms/frame|2.1 calls/frame|A.drawHardShadow
ZEDQA pfn FCALLS|pair_loot|84.4 calls/frame|0.087 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|37.4 calls/frame|0.108 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|23.3 calls/frame|0.063 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|14.7 calls/frame|0.058 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|14.4 calls/frame|0.035 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|12.0 calls/frame|0.017 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|10.9 calls/frame|0.028 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|9.3 calls/frame|0.050 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|9.2 calls/frame|0.005 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|9.0 calls/frame|0.017 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|8.3 calls/frame|0.013 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|7.6 calls/frame|0.060 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|6.9 calls/frame|0.017 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|6.9 calls/frame|0.012 ms/frame|Det.getMode
ZEDQA pfn FCALLS|pair_loot|6.8 calls/frame|0.008 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|5.7 calls/frame|0.030 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|5.4 calls/frame|0.013 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|4.7 calls/frame|0.012 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|4.4 calls/frame|0.003 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FCALLS|pair_loot|4.0 calls/frame|0.003 ms/frame|WW.getObjectCard
ZEDQA pfn FCALLS|pair_loot|3.8 calls/frame|0.010 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|3.6 calls/frame|0.008 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|3.5 calls/frame|0.007 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|3.3 calls/frame|0.008 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|3.2 calls/frame|0.020 ms/frame|Window.windowBoxRect
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|2.035 ms/frame|3.3 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|0.852 ms/frame|0.4 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|0.463 ms/frame|0.2 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|0.268 ms/frame|0.2 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.212 ms/frame|0.4 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.165 ms/frame|0.4 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.157 ms/frame|122.2 calls/frame|T.px
ZEDQA pfn FPROF|card|0.145 ms/frame|1.3 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.143 ms/frame|2.7 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.133 ms/frame|0.4 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.107 ms/frame|2.7 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.098 ms/frame|42.0 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.088 ms/frame|1.7 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.080 ms/frame|0.2 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.077 ms/frame|2.7 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.077 ms/frame|0.2 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.075 ms/frame|22.8 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.070 ms/frame|0.4 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.070 ms/frame|2.3 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.068 ms/frame|0.4 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.065 ms/frame|1.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.055 ms/frame|2.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.053 ms/frame|9.7 calls/frame|Safe.on
ZEDQA pfn FPROF|card|0.053 ms/frame|8.2 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.053 ms/frame|0.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|card|0.047 ms/frame|23.5 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|card|0.045 ms/frame|0.4 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.043 ms/frame|4.2 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.043 ms/frame|0.8 calls/frame|A.drawFlagChip
ZEDQA pfn FPROF|card|0.042 ms/frame|4.0 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.042 ms/frame|0.4 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.042 ms/frame|0.4 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.040 ms/frame|10.9 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.038 ms/frame|1.2 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.038 ms/frame|0.5 calls/frame|Window._autoCollapse
ZEDQA pfn FPROF|card|0.037 ms/frame|14.8 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.033 ms/frame|16.5 calls/frame|Window.drawRect
ZEDQA pfn FPROF|card|0.033 ms/frame|1.9 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|card|0.032 ms/frame|0.8 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|card|0.032 ms/frame|7.1 calls/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|122.2 calls/frame|0.157 ms/frame|T.px
ZEDQA pfn FCALLS|card|42.0 calls/frame|0.098 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|23.5 calls/frame|0.047 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|22.8 calls/frame|0.075 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|16.5 calls/frame|0.033 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|14.8 calls/frame|0.037 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|12.1 calls/frame|0.015 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|card|12.1 calls/frame|0.020 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|10.9 calls/frame|0.040 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|10.2 calls/frame|0.010 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|10.0 calls/frame|0.028 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|9.7 calls/frame|0.053 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|9.4 calls/frame|0.010 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|8.2 calls/frame|0.053 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|7.9 calls/frame|0.025 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|7.7 calls/frame|0.018 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|7.1 calls/frame|0.032 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|7.0 calls/frame|0.003 ms/frame|Det.getMode
ZEDQA pfn FCALLS|card|6.3 calls/frame|0.010 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|6.1 calls/frame|0.008 ms/frame|T.line
ZEDQA pfn FCALLS|card|5.9 calls/frame|0.015 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|5.0 calls/frame|0.017 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|4.7 calls/frame|0.017 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|4.5 calls/frame|0.003 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FCALLS|card|4.4 calls/frame|0.015 ms/frame|ZeD.btnCase
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|2.457 ms/frame|3.3 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|0.862 ms/frame|0.4 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|0.283 ms/frame|0.2 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.203 ms/frame|74.2 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.200 ms/frame|3.1 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.190 ms/frame|0.4 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.178 ms/frame|0.4 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.155 ms/frame|0.4 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.135 ms/frame|2.7 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.132 ms/frame|0.4 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.128 ms/frame|3.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.125 ms/frame|0.2 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.122 ms/frame|1.3 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.100 ms/frame|2.7 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.095 ms/frame|0.4 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.092 ms/frame|108.4 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.092 ms/frame|0.6 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.083 ms/frame|0.4 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.080 ms/frame|2.1 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.073 ms/frame|0.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.070 ms/frame|0.4 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.055 ms/frame|0.8 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.050 ms/frame|9.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.048 ms/frame|9.4 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.047 ms/frame|16.1 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.045 ms/frame|23.5 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|maps|0.045 ms/frame|12.1 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.043 ms/frame|0.6 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.043 ms/frame|18.0 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.042 ms/frame|9.7 calls/frame|Safe.on
ZEDQA pfn FPROF|maps|0.038 ms/frame|0.4 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.038 ms/frame|3.3 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.035 ms/frame|1.2 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.032 ms/frame|0.6 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|maps|0.030 ms/frame|3.8 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.030 ms/frame|2.7 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|maps|0.028 ms/frame|0.4 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|maps|0.028 ms/frame|0.8 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|maps|0.028 ms/frame|1.4 calls/frame|BeltHUD.wanted
ZEDQA pfn FPROF|maps|0.027 ms/frame|3.5 calls/frame|Window.windowBoxRect
ZEDQA pfn FCALLS|maps|108.4 calls/frame|0.092 ms/frame|T.px
ZEDQA pfn FCALLS|maps|74.2 calls/frame|0.203 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|23.5 calls/frame|0.045 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|18.0 calls/frame|0.043 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|16.1 calls/frame|0.047 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|12.1 calls/frame|0.025 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|maps|12.1 calls/frame|0.045 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|10.2 calls/frame|0.012 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|10.0 calls/frame|0.012 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|9.7 calls/frame|0.042 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|9.4 calls/frame|0.048 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|9.4 calls/frame|0.050 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|9.2 calls/frame|0.015 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|9.0 calls/frame|0.025 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|9.0 calls/frame|0.025 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|7.2 calls/frame|0.007 ms/frame|Det.getMode
ZEDQA pfn FCALLS|maps|6.3 calls/frame|0.018 ms/frame|T.line
ZEDQA pfn FCALLS|maps|5.9 calls/frame|0.012 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|5.6 calls/frame|0.020 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|5.3 calls/frame|0.008 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FCALLS|maps|5.0 calls/frame|0.018 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|4.8 calls/frame|0.017 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|4.7 calls/frame|0.007 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|4.6 calls/frame|0.005 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|4.0 calls/frame|0.007 ms/frame|WW.getObjectCard
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|2.330 ms/frame|3.1 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|0.777 ms/frame|0.4 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|0.272 ms/frame|0.2 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.215 ms/frame|0.4 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.183 ms/frame|0.2 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.167 ms/frame|0.4 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.140 ms/frame|0.4 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.133 ms/frame|45.6 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.118 ms/frame|1.3 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.115 ms/frame|98.4 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.105 ms/frame|0.2 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.097 ms/frame|0.4 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.085 ms/frame|0.4 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.075 ms/frame|2.5 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.070 ms/frame|0.5 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.068 ms/frame|2.5 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.067 ms/frame|1.3 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.065 ms/frame|2.2 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.058 ms/frame|17.4 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.057 ms/frame|0.2 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.053 ms/frame|2.2 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.048 ms/frame|0.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.048 ms/frame|0.4 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.047 ms/frame|9.3 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.043 ms/frame|23.4 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|craft|0.043 ms/frame|1.4 calls/frame|BeltHUD.wanted
ZEDQA pfn FPROF|craft|0.043 ms/frame|0.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.042 ms/frame|15.8 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.042 ms/frame|1.1 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.040 ms/frame|0.2 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.038 ms/frame|0.4 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.037 ms/frame|2.9 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.035 ms/frame|9.5 calls/frame|Safe.on
ZEDQA pfn FPROF|craft|0.035 ms/frame|9.7 calls/frame|Craft.refreshRow
ZEDQA pfn FPROF|craft|0.035 ms/frame|0.7 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.033 ms/frame|8.7 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.033 ms/frame|2.0 calls/frame|M.buttonW
ZEDQA pfn FPROF|craft|0.032 ms/frame|0.4 calls/frame|Window._autoCollapse
ZEDQA pfn FPROF|craft|0.030 ms/frame|1.3 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|craft|0.030 ms/frame|0.4 calls/frame|A.drawCloseBox
ZEDQA pfn FCALLS|craft|98.4 calls/frame|0.115 ms/frame|T.px
ZEDQA pfn FCALLS|craft|45.6 calls/frame|0.133 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|23.4 calls/frame|0.043 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|17.4 calls/frame|0.058 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|15.8 calls/frame|0.042 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|12.1 calls/frame|0.028 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|craft|11.4 calls/frame|0.013 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|9.7 calls/frame|0.035 ms/frame|Craft.refreshRow
ZEDQA pfn FCALLS|craft|9.6 calls/frame|0.003 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|9.5 calls/frame|0.035 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|9.4 calls/frame|0.025 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|9.3 calls/frame|0.047 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|8.8 calls/frame|0.005 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|8.7 calls/frame|0.033 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|8.4 calls/frame|0.017 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|7.3 calls/frame|0.018 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|6.9 calls/frame|0.010 ms/frame|Det.getMode
ZEDQA pfn FCALLS|craft|5.6 calls/frame|0.018 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|5.3 calls/frame|0.002 ms/frame|T.line
ZEDQA pfn FCALLS|craft|4.5 calls/frame|0.008 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FCALLS|craft|4.4 calls/frame|0.013 ms/frame|Craft.perkLevelOf
ZEDQA pfn FCALLS|craft|4.2 calls/frame|0.002 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|4.2 calls/frame|0.007 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|4.0 calls/frame|0.017 ms/frame|WW.getObjectCard
ZEDQA pfn FCALLS|craft|4.0 calls/frame|0.015 ms/frame|ZeD.btnCase
ZEDQA pfn DONE
```

## Console errors outside scripts

ERROR lines from launch to quit that fall in no script's window, once each (count first).

```text
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/mainfont2_0.png
    1x ERROR: General f:N at AngelCodeFont.parseFnt > AngelCodeFont failed to load page 0 texture E:/Project Zomboid/SteamApps/common/ProjectZomboid/media/fonts/zomboidDialogue.bmfc_0.png
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Large Bucket', name may not contain whitespaces.
    3x ERROR: General f:N at FluidContainerScript.load > Sanitizing container name 'Fuel Pump', name may not contain whitespaces.
    1x ERROR: General f:N at CraftRecipeComponentScript.getIconTexture> CraftRecipeComponentScript: Recipe Piano missing UiConfigScript - falling back to SpriteConfigScript first world object face for recipe icon.
    1x ERROR: Lua f:N at Lua(Vanilla).handleMannequinZone > ERROR: Mannequin zone missing properties in media/maps/Muldraugh, KY/objects.lua coords: 13583, 1299, 0
    1x ERROR: General f:N at Basements.mergeRoomsOntoMetaCell > duplicate RoomDef.metaID for room at 10707,9484,0
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #231 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327914 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #327911 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at IsoMetaGrid.load > invalid room metaID #655594 in cell 25,33 while reading map_meta.bin
    1x ERROR: General f:N at LuaManager.getFunctionObject > no such function "Vehicles.Init.Radio"
```
