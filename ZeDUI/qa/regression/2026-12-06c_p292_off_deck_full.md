# ZeD-UI regression - 2026-12-06 14:24 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 14:24:41 |
| Finished | 2026-12-06 14:30:41 (6 min 0 s) |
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
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | perf292_probe.lua | p292 | PASS | 1 |  |  |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 4 | perf_now.lua | pnow | PASS | 121 |  |  |
| 5 | suite_perf.lua | perf | PASS | 27 |  |  |
| 6 | perf_micro.lua | pmic | PASS | 41 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 43 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 14:26:00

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

- go 10001 at 14:26:08

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 14:26:13

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 121 s

- go 10003 at 14:26:17

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.332|p95=12.0|worst=17
ZEDQA pnow UIE|hud|frames=600|frameMs=8.89|top-level=27 elements=834|sum=1.06 ms/frame
ZEDQA pnow UIE|hud|0.540 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.082 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.075 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.043 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.027 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.027 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.013 ms/frame|1.01 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ISButton prerender 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 0x48 d0 vis=true Moodles
ZEDQA pnow UIE|hud|0.010 ms/frame|1.83 calls/frame|HorizontalLine update 877x2 d4 vis=true
ZEDQA pnow UIE|hud|0.010 ms/frame|3.92 calls/frame|ISTickBox update 23x23 d4 vis=true HELLO?
ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=51.9|ISUIElement draw calls per frame=6.6|TM calls per frame=20.3
ZEDQA pnow CEN|hud|LEAN|49.4|ZeD_BeltHUD|drawRect 21.7, drawTextureScaledAspect 8.1, drawTextureScaled 7.1, drawRectBorder 6.6, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|UIE|2.0|ZeD_BeltHUD|setStencilRect 2.0
ZEDQA pnow CEN|hud|TM|12.8|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.1|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.392|p95=16.0|worst=21
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.51|sumPreRender=2.91
ZEDQA pnow PROF|pair_loot|1.628 ms/frame|1.02 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.538 ms/frame|2.05 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.290 ms/frame|1.02 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.235 ms/frame|1.02 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.157 ms/frame|2.05 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.028 ms/frame|0.16 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.025 ms/frame|1.02 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.015 ms/frame|1.02 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.012 ms/frame|1.02 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.05 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.02 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.41 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.05 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=200.8|ISUIElement draw calls per frame=9.1|TM calls per frame=63.2
ZEDQA pnow CEN|pair_loot|LEAN|119.5|ZeD_Panel|drawRect 74.2, drawText 16.3, drawTextureScaled 15.8, drawTextureScaledAspect 11.7, drawRectBorder 1.5
ZEDQA pnow CEN|pair_loot|LEAN|49.8|ZeD_BeltHUD|drawRect 21.9, drawTextureScaledAspect 8.1, drawTextureScaled 7.1, drawRectBorder 6.6, drawText 6.1
ZEDQA pnow CEN|pair_loot|LEAN|20.3|ZeD_Window|drawRect 14.7, drawRectBorder 3.0, drawText 1.5, drawTextureScaledAspect 1.0
ZEDQA pnow CEN|pair_loot|LEAN|8.6|ZeD_WindowOverlay|drawRect 7.6, drawRectBorder 1.0
ZEDQA pnow CEN|pair_loot|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.5|ZeD_Panel|setStencilRect 2.5
ZEDQA pnow CEN|pair_loot|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|pair_loot|UIE|2.0|ZeD_BeltHUD|setStencilRect 2.0
ZEDQA pnow CEN|pair_loot|TM|42.9|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|19.8|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=9.165|p95=17.0|worst=23
ZEDQA pnow PROF|card|frames=600|frameMs=8.99|sumPreRender=4.24
ZEDQA pnow PROF|card|1.687 ms/frame|1.08 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|1.040 ms/frame|0.54 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.627 ms/frame|2.16 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.177 ms/frame|0.54 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.173 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.158 ms/frame|0.54 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.157 ms/frame|1.08 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.123 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.037 ms/frame|1.08 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.018 ms/frame|1.08 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|card|0.017 ms/frame|0.54 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.017 ms/frame|0.54 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|card|0.015 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=335.8|ISUIElement draw calls per frame=11.7|TM calls per frame=90.6
ZEDQA pnow CEN|card|LEAN|138.8|ZeD_Panel|drawRect 86.9, drawTextureScaled 18.1, drawText 18.1, drawTextureScaledAspect 14.0, drawRectBorder 1.8
ZEDQA pnow CEN|card|LEAN|101.3|ZeD_ItemCard|drawRect 77.4, drawText 19.2, drawTextureScaledAspect 2.3, drawRectBorder 1.8, drawTextureScaled 0.6
ZEDQA pnow CEN|card|LEAN|57.2|ZeD_BeltHUD|drawRect 25.1, drawTextureScaledAspect 9.3, drawTextureScaled 8.2, drawRectBorder 7.6, drawText 7.0
ZEDQA pnow CEN|card|LEAN|25.1|ZeD_Window|drawRect 18.7, drawRectBorder 3.5, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|card|LEAN|10.5|ZeD_WindowOverlay|drawRect 8.8, drawRectBorder 1.2, drawText 0.6
ZEDQA pnow CEN|card|LEAN|2.9|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|card|UIE|3.5|ZeD_Panel|setStencilRect 3.5
ZEDQA pnow CEN|card|UIE|2.9|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|card|UIE|2.3|ZeD_BeltHUD|setStencilRect 2.3
ZEDQA pnow CEN|card|UIE|2.3|WaterMarkUI|drawTextRight 2.3
ZEDQA pnow CEN|card|UIE|0.6|ZeD_ItemCard|setStencilRect 0.6
ZEDQA pnow CEN|card|TM|66.7|MeasureStringX
ZEDQA pnow CEN|card|TM|0.6|MeasureStringY
ZEDQA pnow CEN|card|TM|23.3|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=10.083|p95=19.0|worst=24
ZEDQA pnow PROF|maps|frames=600|frameMs=9.74|sumPreRender=4.33
ZEDQA pnow PROF|maps|1.827 ms/frame|1.17 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.668 ms/frame|0.58 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.605 ms/frame|2.34 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.402 ms/frame|0.58 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.193 ms/frame|0.58 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.167 ms/frame|0.58 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.147 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.145 ms/frame|1.76 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.120 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.028 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.017 ms/frame|0.58 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.010 ms/frame|0.58 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|maps|0.008 ms/frame|1.76 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=350.4|ISUIElement draw calls per frame=21.4|TM calls per frame=86.6
ZEDQA pnow CEN|maps|LEAN|251.7|ZeD_Panel|drawRect 189.9, drawText 22.7, drawTextureScaled 19.0, drawTextureScaledAspect 18.4, drawRectBorder 1.8
ZEDQA pnow CEN|maps|LEAN|60.0|ZeD_BeltHUD|drawRect 26.3, drawTextureScaledAspect 9.8, drawTextureScaled 8.6, drawRectBorder 8.0, drawText 7.4
ZEDQA pnow CEN|maps|LEAN|25.1|ZeD_Window|drawRect 18.4, drawRectBorder 3.7, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|maps|LEAN|10.4|ZeD_WindowOverlay|drawRect 9.2, drawRectBorder 1.2
ZEDQA pnow CEN|maps|LEAN|3.1|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|maps|UIE|9.8|ZeD_WorldMap|drawRect 6.1, drawText 1.8, drawRectBorder 1.2, setStencilRect 0.6
ZEDQA pnow CEN|maps|UIE|3.7|ZeD_Panel|setStencilRect 3.7
ZEDQA pnow CEN|maps|UIE|3.1|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|maps|UIE|2.4|WaterMarkUI|drawTextRight 2.4
ZEDQA pnow CEN|maps|UIE|2.4|ZeD_BeltHUD|setStencilRect 2.4
ZEDQA pnow CEN|maps|TM|57.2|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.6|MeasureStringY
ZEDQA pnow CEN|maps|TM|28.8|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.745|p95=18.0|worst=30
ZEDQA pnow PROF|craft|frames=600|frameMs=8.83|sumPreRender=3.48
ZEDQA pnow PROF|craft|1.597 ms/frame|1.06 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.553 ms/frame|2.12 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.527 ms/frame|0.53 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.170 ms/frame|0.53 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.163 ms/frame|0.53 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.140 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.107 ms/frame|1.59 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.105 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.040 ms/frame|0.53 calls/frame|ISTextEntryBox prerender 172x21 d3
ZEDQA pnow PROF|craft|0.027 ms/frame|0.53 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|craft|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.012 ms/frame|0.53 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.012 ms/frame|1.06 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=236.8|ISUIElement draw calls per frame=11.2|TM calls per frame=75.9
ZEDQA pnow CEN|craft|LEAN|141.3|ZeD_Panel|drawRect 90.1, drawText 20.8, drawTextureScaled 16.5, drawTextureScaledAspect 12.3, drawRectBorder 1.6
ZEDQA pnow CEN|craft|LEAN|52.3|ZeD_BeltHUD|drawRect 22.9, drawTextureScaledAspect 8.5, drawTextureScaled 7.5, drawRectBorder 6.9, drawText 6.4
ZEDQA pnow CEN|craft|LEAN|23.5|ZeD_Window|drawRect 17.6, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|craft|LEAN|9.1|ZeD_WindowOverlay|drawRect 8.0, drawRectBorder 1.1
ZEDQA pnow CEN|craft|LEAN|8.0|ZeD_SearchField|drawRect 7.5, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|craft|UIE|3.7|ZeD_Panel|setStencilRect 3.7
ZEDQA pnow CEN|craft|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|craft|UIE|2.1|ZeD_BeltHUD|setStencilRect 2.1
ZEDQA pnow CEN|craft|UIE|2.1|WaterMarkUI|drawTextRight 2.1
ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
ZEDQA pnow CEN|craft|TM|50.8|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
ZEDQA pnow CEN|craft|TM|24.5|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=9.835|p95=19.0|worst=23
ZEDQA pnow PROF|health|frames=600|frameMs=9.83|sumPreRender=4.67
ZEDQA pnow PROF|health|1.860 ms/frame|1.18 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.443 ms/frame|0.59 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.627 ms/frame|2.36 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.223 ms/frame|0.59 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.133 ms/frame|0.59 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.127 ms/frame|0.59 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.122 ms/frame|0.59 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.078 ms/frame|1.77 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.017 ms/frame|0.59 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.013 ms/frame|1.18 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.010 ms/frame|0.59 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.008 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.008 ms/frame|1.18 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=336.7|ISUIElement draw calls per frame=13.0|TM calls per frame=154.3
ZEDQA pnow CEN|health|LEAN|232.0|ZeD_Panel|drawRect 146.2, drawText 44.2, drawTextureScaled 22.8, drawTextureScaledAspect 15.0, drawRectBorder 3.9
ZEDQA pnow CEN|health|LEAN|63.7|ZeD_BeltHUD|drawRect 28.0, drawTextureScaledAspect 10.4, drawTextureScaled 9.1, drawRectBorder 8.4, drawText 7.8
ZEDQA pnow CEN|health|LEAN|26.6|ZeD_Window|drawRect 19.5, drawRectBorder 3.9, drawText 2.0, drawTextureScaledAspect 1.3
ZEDQA pnow CEN|health|LEAN|11.0|ZeD_WindowOverlay|drawRect 9.8, drawRectBorder 1.3
ZEDQA pnow CEN|health|LEAN|3.2|ZeD_ErrorNotice|drawRect 2.0, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.6|ZeD_Panel|setStencilRect 4.6
ZEDQA pnow CEN|health|UIE|3.2|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.6|ZeD_BeltHUD|setStencilRect 2.6
ZEDQA pnow CEN|health|UIE|2.6|WaterMarkUI|drawTextRight 2.6
ZEDQA pnow CEN|health|TM|71.7|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|81.9|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=10.725|p95=19.0|worst=172
ZEDQA pnow PROF|skills|frames=600|frameMs=9.98|sumPreRender=4.82
ZEDQA pnow PROF|skills|1.787 ms/frame|1.20 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.533 ms/frame|0.60 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.617 ms/frame|2.40 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.217 ms/frame|0.60 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.155 ms/frame|0.60 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.135 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.132 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.107 ms/frame|1.80 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.035 ms/frame|0.60 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.027 ms/frame|0.60 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.022 ms/frame|0.60 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.015 ms/frame|0.10 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.013 ms/frame|0.60 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.013 ms/frame|1.20 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=367.0|ISUIElement draw calls per frame=13.9|TM calls per frame=130.7
ZEDQA pnow CEN|skills|LEAN|250.4|ZeD_Panel|drawRect 157.0, drawText 53.0, drawTextureScaled 20.5, drawTextureScaledAspect 15.2, drawRectBorder 4.6
ZEDQA pnow CEN|skills|LEAN|64.9|ZeD_BeltHUD|drawRect 28.5, drawTextureScaledAspect 10.6, drawTextureScaled 9.3, drawRectBorder 8.6, drawText 8.0
ZEDQA pnow CEN|skills|LEAN|27.2|ZeD_Window|drawRect 19.9, drawRectBorder 4.0, drawText 2.0, drawTextureScaledAspect 1.3
ZEDQA pnow CEN|skills|LEAN|11.3|ZeD_WindowOverlay|drawRect 9.9, drawRectBorder 1.3
ZEDQA pnow CEN|skills|LEAN|9.9|ZeD_TabFindField|drawRect 9.3, drawRectBorder 0.7
ZEDQA pnow CEN|skills|LEAN|3.3|ZeD_ErrorNotice|drawRect 2.0, drawRectBorder 0.7, drawTextureScaledAspect 0.7
ZEDQA pnow CEN|skills|UIE|4.6|ZeD_Panel|setStencilRect 4.6
ZEDQA pnow CEN|skills|UIE|3.3|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
ZEDQA pnow CEN|skills|UIE|2.6|ZeD_BeltHUD|setStencilRect 2.6
ZEDQA pnow CEN|skills|UIE|2.6|WaterMarkUI|drawTextRight 2.6
ZEDQA pnow CEN|skills|UIE|0.7|ISTextEntryBox|drawText 0.7
ZEDQA pnow CEN|skills|TM|83.0|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.7|MeasureStringY
ZEDQA pnow CEN|skills|TM|47.0|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=13.467|p95=20.0|worst=29
ZEDQA pnow PROF|equip|frames=600|frameMs=13.22|sumPreRender=7.84
ZEDQA pnow PROF|equip|3.488 ms/frame|0.79 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|2.375 ms/frame|1.59 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.835 ms/frame|3.17 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.267 ms/frame|0.79 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.210 ms/frame|0.79 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.193 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.157 ms/frame|0.79 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.110 ms/frame|2.38 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.053 ms/frame|0.79 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|equip|0.042 ms/frame|0.79 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.035 ms/frame|0.79 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.033 ms/frame|0.79 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|equip|0.025 ms/frame|0.12 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.022 ms/frame|0.12 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=638.8|ISUIElement draw calls per frame=33.2|TM calls per frame=205.0
ZEDQA pnow CEN|equip|LEAN|483.9|ZeD_Panel|drawRect 299.2, drawText 111.1, drawTextureScaledAspect 37.6, drawTextureScaled 30.6, drawRectBorder 5.2
ZEDQA pnow CEN|equip|LEAN|85.8|ZeD_BeltHUD|drawRect 37.6, drawTextureScaledAspect 14.0, drawTextureScaled 12.2, drawRectBorder 11.4, drawText 10.5
ZEDQA pnow CEN|equip|LEAN|36.8|ZeD_Window|drawRect 27.1, drawRectBorder 5.2, drawText 2.6, drawTextureScaledAspect 1.8
ZEDQA pnow CEN|equip|LEAN|14.9|ZeD_WindowOverlay|drawRect 13.1, drawRectBorder 1.8
ZEDQA pnow CEN|equip|LEAN|13.1|ZeD_TabFindField|drawRect 12.2, drawRectBorder 0.9
ZEDQA pnow CEN|equip|LEAN|4.4|ZeD_ErrorNotice|drawRect 2.6, drawRectBorder 0.9, drawTextureScaledAspect 0.9
ZEDQA pnow CEN|equip|UIE|21.0|ZeD_Panel|drawTextureScaledUniform 14.9, setStencilRect 6.1
ZEDQA pnow CEN|equip|UIE|4.4|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
ZEDQA pnow CEN|equip|UIE|3.5|ZeD_BeltHUD|setStencilRect 3.5
ZEDQA pnow CEN|equip|UIE|3.5|WaterMarkUI|drawTextRight 3.5
ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
ZEDQA pnow CEN|equip|TM|109.7|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
ZEDQA pnow CEN|equip|TM|94.5|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 27 s

- go 10004 at 14:28:21

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.33ms/tick max=15ms
ZEDQA perf char equip avg=13.49ms/tick max=21ms
ZEDQA perf char health avg=9.13ms/tick max=16ms
ZEDQA perf char thermal avg=12.70ms/tick max=21ms
ZEDQA perf char identity avg=10.00ms/tick max=19ms
ZEDQA perf char journal avg=8.57ms/tick max=16ms
ZEDQA perf char skills avg=10.23ms/tick max=23ms
ZEDQA perf world craft avg=8.52ms/tick max=22ms
ZEDQA perf world build avg=10.89ms/tick max=20ms
ZEDQA perf world maps avg=9.28ms/tick max=18ms
ZEDQA perf world forage avg=8.54ms/tick max=15ms
ZEDQA perf world animals avg=8.54ms/tick max=17ms
ZEDQA perf world loot avg=8.48ms/tick max=15ms
ZEDQA perf world craft build: 3 elements, 0.03 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 41 s

- go 10005 at 14:28:52

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|1.42 us per call
ZEDQA pmic MIC|rect java|0.58 us per call
ZEDQA pmic MIC|rect java cached|0.60 us per call
ZEDQA pmic MIC|text wrapper|7.42 us per call
ZEDQA pmic MIC|text java|0.65 us per call
ZEDQA pmic MIC|tex aspect wrapper|3.29 us per call
ZEDQA pmic MIC|tex aspect java|0.46 us per call
ZEDQA pmic MIC|measure TM|1.50 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|3.17 us per call
ZEDQA pmic MIC|text lean, 16 letters|3.46 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.54 us per call
ZEDQA pmic MIC|Text.zoomOf|1.40 us per call
ZEDQA pmic MIC|Text.scriptSwap|1.58 us per call
ZEDQA pmic MIC|Text.width|6.67 us per call
ZEDQA pmic MIC|T.px|0.38 us per call
ZEDQA pmic MIC|ZeD.tr|2.46 us per call
ZEDQA pmic MIC|Safe.on|0.54 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|0.83 us per call
ZEDQA pmic MIC|pcall of a new closure|0.38 us per call
ZEDQA pmic MIC|empty loop|0.15 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 43 s

- go 10006 at 14:29:36

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1357 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|7.438 ms/frame|12.5 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|3.125 ms/frame|1.5 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|1.192 ms/frame|0.7 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.685 ms/frame|1.5 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.617 ms/frame|1.5 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.557 ms/frame|1.5 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.537 ms/frame|5.1 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.417 ms/frame|1.5 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.402 ms/frame|1.5 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.378 ms/frame|354.1 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.367 ms/frame|152.5 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.358 ms/frame|10.3 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.323 ms/frame|1.5 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.320 ms/frame|5.1 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.293 ms/frame|1.5 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.275 ms/frame|10.3 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.220 ms/frame|7.3 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.212 ms/frame|8.1 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.200 ms/frame|1.5 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.197 ms/frame|2.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.193 ms/frame|61.8 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.192 ms/frame|32.3 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.183 ms/frame|4.4 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.172 ms/frame|11.7 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.142 ms/frame|2.0 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.132 ms/frame|0.7 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|pair_loot|0.118 ms/frame|60.9 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.113 ms/frame|3.7 calls/frame|A.hStripes
ZEDQA pfn FPROF|pair_loot|0.113 ms/frame|1.5 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.110 ms/frame|1.5 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|pair_loot|0.110 ms/frame|23.8 calls/frame|ZeD.tr
ZEDQA pfn FPROF|pair_loot|0.108 ms/frame|7.3 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|pair_loot|0.103 ms/frame|29.3 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|pair_loot|0.095 ms/frame|46.2 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|pair_loot|0.087 ms/frame|1.5 calls/frame|IR.headFit
ZEDQA pfn FPROF|pair_loot|0.085 ms/frame|6.6 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|pair_loot|0.085 ms/frame|2.9 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|pair_loot|0.082 ms/frame|19.5 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.082 ms/frame|10.3 calls/frame|TP.colorSet
ZEDQA pfn FPROF|pair_loot|0.080 ms/frame|33.0 calls/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|354.1 calls/frame|0.378 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|152.5 calls/frame|0.367 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|61.8 calls/frame|0.193 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|60.9 calls/frame|0.118 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|46.2 calls/frame|0.095 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|38.9 calls/frame|0.028 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|38.1 calls/frame|0.077 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|33.0 calls/frame|0.080 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|32.3 calls/frame|0.192 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|30.1 calls/frame|0.060 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|29.3 calls/frame|0.103 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|28.6 calls/frame|0.067 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|27.8 calls/frame|0.035 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|23.8 calls/frame|0.110 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|19.8 calls/frame|0.023 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|19.5 calls/frame|0.082 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|16.1 calls/frame|0.018 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|15.6 calls/frame|0.012 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|15.4 calls/frame|0.030 ms/frame|A.lineJo
ZEDQA pfn FCALLS|pair_loot|14.9 calls/frame|0.037 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|14.8 calls/frame|0.033 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|13.9 calls/frame|0.035 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|13.2 calls/frame|0.018 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|pair_loot|12.5 calls/frame|7.438 ms/frame|Safe.guard
ZEDQA pfn FCALLS|pair_loot|12.5 calls/frame|0.067 ms/frame|Panel.drawRectBorder
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|9.940 ms/frame|16.8 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|3.832 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|2.108 ms/frame|1.0 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|1.585 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.963 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.827 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.768 ms/frame|6.9 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.752 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.737 ms/frame|625.5 calls/frame|T.px
ZEDQA pfn FPROF|card|0.677 ms/frame|13.8 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.620 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.500 ms/frame|13.8 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.483 ms/frame|208.2 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.470 ms/frame|8.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.460 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.452 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.425 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.363 ms/frame|13.8 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.360 ms/frame|11.8 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.347 ms/frame|116.7 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.332 ms/frame|14.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.328 ms/frame|1.0 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.313 ms/frame|1.0 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.302 ms/frame|4.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.242 ms/frame|5.9 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.240 ms/frame|20.7 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.212 ms/frame|55.5 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.202 ms/frame|42.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.195 ms/frame|76.0 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.192 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.188 ms/frame|36.5 calls/frame|ItemCard.drawText
ZEDQA pfn FPROF|card|0.177 ms/frame|84.9 calls/frame|Window.drawRect
ZEDQA pfn FPROF|card|0.175 ms/frame|21.7 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.162 ms/frame|3.9 calls/frame|A.drawFlagChip
ZEDQA pfn FPROF|card|0.157 ms/frame|62.2 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|card|0.155 ms/frame|2.0 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|card|0.153 ms/frame|19.7 calls/frame|A.truncateText
ZEDQA pfn FPROF|card|0.143 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|card|0.143 ms/frame|16.8 calls/frame|Panel.drawRectBorder
ZEDQA pfn FPROF|card|0.142 ms/frame|3.9 calls/frame|TP.drawLitPanel
ZEDQA pfn FCALLS|card|625.5 calls/frame|0.737 ms/frame|T.px
ZEDQA pfn FCALLS|card|208.2 calls/frame|0.483 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|116.7 calls/frame|0.347 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|84.9 calls/frame|0.177 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|76.0 calls/frame|0.195 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|62.2 calls/frame|0.157 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|55.5 calls/frame|0.212 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|52.3 calls/frame|0.030 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|51.3 calls/frame|0.100 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|44.4 calls/frame|0.090 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|42.4 calls/frame|0.202 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|40.5 calls/frame|0.132 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|39.5 calls/frame|0.070 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|38.5 calls/frame|0.040 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|36.5 calls/frame|0.188 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|33.2 calls/frame|0.068 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|32.6 calls/frame|0.058 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|31.6 calls/frame|0.060 ms/frame|T.line
ZEDQA pfn FCALLS|card|25.7 calls/frame|0.030 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|24.2 calls/frame|0.095 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|23.8 calls/frame|0.037 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|22.7 calls/frame|0.028 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|card|21.7 calls/frame|0.175 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|card|21.7 calls/frame|0.033 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|card|20.9 calls/frame|0.010 ms/frame|Scale.root
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|11.995 ms/frame|16.9 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|4.140 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|1.573 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.973 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.898 ms/frame|375.8 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.883 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.857 ms/frame|15.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.803 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.745 ms/frame|6.9 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.703 ms/frame|557.3 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.597 ms/frame|1.0 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.565 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.555 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.482 ms/frame|19.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.443 ms/frame|13.9 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.440 ms/frame|3.0 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.425 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.397 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.382 ms/frame|10.9 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.327 ms/frame|13.9 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.273 ms/frame|4.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.255 ms/frame|6.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.247 ms/frame|92.6 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.235 ms/frame|3.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.235 ms/frame|48.0 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.233 ms/frame|48.6 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.228 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.225 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.200 ms/frame|16.9 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.192 ms/frame|19.8 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.160 ms/frame|83.3 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.148 ms/frame|3.0 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|maps|0.142 ms/frame|13.9 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|maps|0.140 ms/frame|13.9 calls/frame|TP.colorSet
ZEDQA pfn FPROF|maps|0.135 ms/frame|46.6 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|maps|0.135 ms/frame|4.0 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|maps|0.132 ms/frame|62.5 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.125 ms/frame|9.9 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|maps|0.123 ms/frame|46.6 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|maps|0.123 ms/frame|5.0 calls/frame|A.hStripes
ZEDQA pfn FCALLS|maps|557.3 calls/frame|0.703 ms/frame|T.px
ZEDQA pfn FCALLS|maps|375.8 calls/frame|0.898 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|92.6 calls/frame|0.247 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|83.3 calls/frame|0.160 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|62.5 calls/frame|0.132 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|52.6 calls/frame|0.055 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|51.6 calls/frame|0.105 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|48.6 calls/frame|0.233 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|48.0 calls/frame|0.235 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|46.6 calls/frame|0.123 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|46.6 calls/frame|0.135 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|44.6 calls/frame|0.097 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|38.5 calls/frame|0.077 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|33.3 calls/frame|0.067 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|32.7 calls/frame|0.062 ms/frame|T.line
ZEDQA pfn FCALLS|maps|28.9 calls/frame|0.043 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|25.8 calls/frame|0.108 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|24.8 calls/frame|0.055 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|24.3 calls/frame|0.098 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|24.0 calls/frame|0.017 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|23.8 calls/frame|0.025 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|21.8 calls/frame|0.050 ms/frame|A.lineJo
ZEDQA pfn FCALLS|maps|19.8 calls/frame|0.482 ms/frame|A.borderRounded
ZEDQA pfn FCALLS|maps|19.8 calls/frame|0.192 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|maps|19.8 calls/frame|0.033 ms/frame|Surface.windowOf
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|10.233 ms/frame|15.3 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|3.613 ms/frame|1.8 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|1.470 ms/frame|0.9 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.915 ms/frame|1.8 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.800 ms/frame|0.9 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.747 ms/frame|1.8 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.738 ms/frame|1.8 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.733 ms/frame|6.3 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.542 ms/frame|484.1 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.505 ms/frame|218.7 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.480 ms/frame|1.8 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.455 ms/frame|1.8 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.438 ms/frame|12.6 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.402 ms/frame|0.9 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.375 ms/frame|10.8 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.340 ms/frame|1.8 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.322 ms/frame|1.8 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.320 ms/frame|12.6 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.320 ms/frame|6.3 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.272 ms/frame|4.5 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.268 ms/frame|2.7 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.257 ms/frame|10.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.242 ms/frame|45.9 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.237 ms/frame|85.8 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.237 ms/frame|0.9 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.215 ms/frame|1.8 calls/frame|CT.layout
ZEDQA pfn FPROF|craft|0.207 ms/frame|5.4 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.187 ms/frame|14.4 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.178 ms/frame|2.5 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.163 ms/frame|78.3 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.157 ms/frame|42.7 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.153 ms/frame|3.6 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.147 ms/frame|0.9 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.130 ms/frame|1.8 calls/frame|M.drawPopupMenu
ZEDQA pfn FPROF|craft|0.125 ms/frame|0.9 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|craft|0.123 ms/frame|0.9 calls/frame|A.drawFillBar
ZEDQA pfn FPROF|craft|0.122 ms/frame|9.9 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|craft|0.120 ms/frame|4.5 calls/frame|A.hStripes
ZEDQA pfn FPROF|craft|0.118 ms/frame|1.8 calls/frame|Surface.drawBody
ZEDQA pfn FPROF|craft|0.115 ms/frame|9.9 calls/frame|M.buttonW
ZEDQA pfn FCALLS|craft|484.1 calls/frame|0.542 ms/frame|T.px
ZEDQA pfn FCALLS|craft|218.7 calls/frame|0.505 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|85.8 calls/frame|0.237 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|78.3 calls/frame|0.163 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|56.7 calls/frame|0.108 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|47.7 calls/frame|0.037 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|46.8 calls/frame|0.098 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|45.9 calls/frame|0.242 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|42.7 calls/frame|0.157 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|41.4 calls/frame|0.075 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|40.5 calls/frame|0.088 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|36.0 calls/frame|0.070 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|34.7 calls/frame|0.037 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|32.1 calls/frame|0.060 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|26.1 calls/frame|0.043 ms/frame|T.line
ZEDQA pfn FCALLS|craft|22.6 calls/frame|0.085 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|21.6 calls/frame|0.045 ms/frame|A.lineJo
ZEDQA pfn FCALLS|craft|20.9 calls/frame|0.015 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|20.7 calls/frame|0.030 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|19.8 calls/frame|0.038 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|craft|19.0 calls/frame|0.042 ms/frame|Settings.lite
ZEDQA pfn FCALLS|craft|18.9 calls/frame|0.025 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|craft|18.9 calls/frame|0.033 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|craft|16.2 calls/frame|0.073 ms/frame|M.lite
ZEDQA pfn FCALLS|craft|15.8 calls/frame|0.020 ms/frame|ZeD.windowsFor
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
