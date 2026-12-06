# ZeD-UI regression - 2026-12-06 10:13 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:13:16 |
| Finished | 2026-12-06 10:19:10 (5 min 54 s) |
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
| 4 | perf_now.lua | pnow | PASS | 115 |  |  |
| 5 | suite_perf.lua | perf | PASS | 26 |  |  |
| 6 | perf_micro.lua | pmic | PASS | 41 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 41 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 10:14:35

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

- go 10001 at 10:14:44

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:14:48

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 115 s

- go 10003 at 10:14:52

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=12.0|worst=15
ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=828|sum=1.12 ms/frame
ZEDQA pnow UIE|hud|0.538 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.102 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.072 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.050 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.032 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.025 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.023 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.022 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.022 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 0x48 d0 vis=true Moodles
ZEDQA pnow UIE|hud|0.015 ms/frame|9.56 calls/frame|ISComboBox update 195x23 d4 vis=true
ZEDQA pnow UIE|hud|0.015 ms/frame|2.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|1.00 calls/frame|ISButton prerender 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=51.5|ISUIElement draw calls per frame=6.5|TM calls per frame=20.2
ZEDQA pnow CEN|hud|LEAN|49.0|ZeD_BeltHUD|drawRect 21.5, drawTextureScaledAspect 8.0, drawTextureScaled 7.0, drawRectBorder 6.5, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|UIE|2.0|ZeD_BeltHUD|setStencilRect 2.0
ZEDQA pnow CEN|hud|TM|12.7|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.0|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.665|p95=16.0|worst=20
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.78|sumPreRender=3.20
ZEDQA pnow PROF|pair_loot|1.775 ms/frame|1.05 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.593 ms/frame|2.11 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.327 ms/frame|1.05 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.285 ms/frame|1.05 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.175 ms/frame|2.11 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.038 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.017 ms/frame|1.05 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.05 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.007 ms/frame|1.05 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.11 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.11 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.05 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.09 calls/frame|ISUI3DModel update 90x90 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.09 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=275.4|ISUIElement draw calls per frame=10.0|TM calls per frame=68.9
ZEDQA pnow CEN|pair_loot|LEAN|130.2|ZeD_Panel|drawRect 80.9, drawText 17.7, drawTextureScaled 17.2, drawTextureScaledAspect 12.7, drawRectBorder 1.7
ZEDQA pnow CEN|pair_loot|LEAN|54.3|ZeD_BeltHUD|drawRect 23.8, drawTextureScaledAspect 8.9, drawTextureScaled 7.8, drawRectBorder 7.2, drawText 6.6
ZEDQA pnow CEN|pair_loot|LEAN|52.1|ZeD_Window|drawRect 46.0, drawRectBorder 3.3, drawText 1.7, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|pair_loot|LEAN|36.0|ZeD_WindowOverlay|drawRect 34.9, drawRectBorder 1.1
ZEDQA pnow CEN|pair_loot|LEAN|2.8|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|pair_loot|UIE|2.8|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|pair_loot|UIE|2.8|ZeD_Panel|setStencilRect 2.8
ZEDQA pnow CEN|pair_loot|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|pair_loot|UIE|2.2|ZeD_BeltHUD|setStencilRect 2.2
ZEDQA pnow CEN|pair_loot|TM|46.7|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.6|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|21.6|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=9.270|p95=17.0|worst=23
ZEDQA pnow PROF|card|frames=600|frameMs=8.72|sumPreRender=3.66
ZEDQA pnow PROF|card|1.593 ms/frame|1.05 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.667 ms/frame|0.52 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.535 ms/frame|2.09 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.172 ms/frame|0.52 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.170 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.142 ms/frame|0.52 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.140 ms/frame|1.05 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.100 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.065 ms/frame|1.05 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.018 ms/frame|0.52 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.015 ms/frame|1.05 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|card|0.015 ms/frame|0.52 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow PROF|card|0.010 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=341.1|ISUIElement draw calls per frame=11.2|TM calls per frame=86.7
ZEDQA pnow CEN|card|LEAN|132.9|ZeD_Panel|drawRect 83.2, drawTextureScaled 17.3, drawText 17.3, drawTextureScaledAspect 13.4, drawRectBorder 1.7
ZEDQA pnow CEN|card|LEAN|59.7|ZeD_ItemCard|drawRect 37.4, drawText 18.4, drawTextureScaledAspect 2.2, drawRectBorder 1.7
ZEDQA pnow CEN|card|LEAN|54.7|ZeD_BeltHUD|drawRect 24.0, drawTextureScaledAspect 8.9, drawTextureScaled 7.8, drawRectBorder 7.3, drawText 6.7
ZEDQA pnow CEN|card|LEAN|54.2|ZeD_Window|drawRect 48.0, drawRectBorder 3.4, drawText 1.7, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|card|LEAN|36.8|ZeD_WindowOverlay|drawRect 35.2, drawRectBorder 1.1, drawText 0.6
ZEDQA pnow CEN|card|LEAN|2.8|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|card|UIE|3.4|ZeD_Panel|setStencilRect 3.4
ZEDQA pnow CEN|card|UIE|2.8|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|card|UIE|2.2|ZeD_BeltHUD|setStencilRect 2.2
ZEDQA pnow CEN|card|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|card|UIE|0.6|ZeD_ItemCard|setStencilRect 0.6
ZEDQA pnow CEN|card|TM|63.8|MeasureStringX
ZEDQA pnow CEN|card|TM|0.6|MeasureStringY
ZEDQA pnow CEN|card|TM|22.3|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=9.140|p95=17.0|worst=20
ZEDQA pnow PROF|maps|frames=600|frameMs=9.87|sumPreRender=4.31
ZEDQA pnow PROF|maps|1.720 ms/frame|1.13 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.643 ms/frame|0.56 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.595 ms/frame|2.26 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.417 ms/frame|0.56 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.255 ms/frame|0.56 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.195 ms/frame|0.56 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.155 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.152 ms/frame|1.70 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.140 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.020 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.012 ms/frame|1.13 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.010 ms/frame|0.56 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.007 ms/frame|1.70 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=396.0|ISUIElement draw calls per frame=20.6|TM calls per frame=83.0
ZEDQA pnow CEN|maps|LEAN|241.5|ZeD_Panel|drawRect 182.1, drawText 21.7, drawTextureScaled 18.2, drawTextureScaledAspect 17.6, drawRectBorder 1.8
ZEDQA pnow CEN|maps|LEAN|57.6|ZeD_BeltHUD|drawRect 25.3, drawTextureScaledAspect 9.4, drawTextureScaled 8.2, drawRectBorder 7.6, drawText 7.0
ZEDQA pnow CEN|maps|LEAN|55.8|ZeD_Window|drawRect 49.4, drawRectBorder 3.5, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|maps|LEAN|38.2|ZeD_WindowOverlay|drawRect 37.0, drawRectBorder 1.2
ZEDQA pnow CEN|maps|LEAN|2.9|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|maps|UIE|9.4|ZeD_WorldMap|drawRect 5.9, drawText 1.8, drawRectBorder 1.2, setStencilRect 0.6
ZEDQA pnow CEN|maps|UIE|3.5|ZeD_Panel|setStencilRect 3.5
ZEDQA pnow CEN|maps|UIE|2.9|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|maps|UIE|2.4|WaterMarkUI|drawTextRight 2.4
ZEDQA pnow CEN|maps|UIE|2.4|ZeD_BeltHUD|setStencilRect 2.4
ZEDQA pnow CEN|maps|TM|54.8|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.6|MeasureStringY
ZEDQA pnow CEN|maps|TM|27.6|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.660|p95=17.0|worst=29
ZEDQA pnow PROF|craft|frames=600|frameMs=8.58|sumPreRender=3.36
ZEDQA pnow PROF|craft|1.553 ms/frame|1.03 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.540 ms/frame|2.05 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.443 ms/frame|0.51 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.180 ms/frame|0.51 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.177 ms/frame|0.51 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.150 ms/frame|0.51 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.107 ms/frame|0.51 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.095 ms/frame|1.54 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.037 ms/frame|0.51 calls/frame|ISTextEntryBox prerender 172x20 d3
ZEDQA pnow PROF|craft|0.023 ms/frame|0.51 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.015 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|0.51 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|1.03 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=291.2|ISUIElement draw calls per frame=11.2|TM calls per frame=75.9
ZEDQA pnow CEN|craft|LEAN|141.3|ZeD_Panel|drawRect 90.1, drawText 20.8, drawTextureScaled 16.5, drawTextureScaledAspect 12.3, drawRectBorder 1.6
ZEDQA pnow CEN|craft|LEAN|52.3|ZeD_BeltHUD|drawRect 22.9, drawTextureScaledAspect 8.5, drawTextureScaled 7.5, drawRectBorder 6.9, drawText 6.4
ZEDQA pnow CEN|craft|LEAN|52.3|ZeD_Window|drawRect 46.4, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|craft|LEAN|34.7|ZeD_WindowOverlay|drawRect 33.6, drawRectBorder 1.1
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
ZEDQA pnow FRAME|health|frames=600|avgMs=9.052|p95=17.0|worst=20
ZEDQA pnow PROF|health|frames=600|frameMs=8.86|sumPreRender=4.22
ZEDQA pnow PROF|health|1.597 ms/frame|1.06 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.355 ms/frame|0.53 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.565 ms/frame|2.13 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.183 ms/frame|0.53 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.142 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.130 ms/frame|0.53 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.118 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.088 ms/frame|1.60 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.032 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.017 ms/frame|1.06 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.007 ms/frame|0.53 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.007 ms/frame|0.53 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.005 ms/frame|1.06 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=369.4|ISUIElement draw calls per frame=11.9|TM calls per frame=141.4
ZEDQA pnow CEN|health|LEAN|212.7|ZeD_Panel|drawRect 134.1, drawText 40.5, drawTextureScaled 20.9, drawTextureScaledAspect 13.7, drawRectBorder 3.6
ZEDQA pnow CEN|health|LEAN|58.4|ZeD_BeltHUD|drawRect 25.6, drawTextureScaledAspect 9.5, drawTextureScaled 8.3, drawRectBorder 7.7, drawText 7.2
ZEDQA pnow CEN|health|LEAN|56.6|ZeD_Window|drawRect 50.0, drawRectBorder 3.6, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|health|LEAN|38.7|ZeD_WindowOverlay|drawRect 37.5, drawRectBorder 1.2
ZEDQA pnow CEN|health|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.2|ZeD_Panel|setStencilRect 4.2
ZEDQA pnow CEN|health|UIE|3.0|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.4|ZeD_BeltHUD|setStencilRect 2.4
ZEDQA pnow CEN|health|UIE|2.4|WaterMarkUI|drawTextRight 2.4
ZEDQA pnow CEN|health|TM|65.7|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|75.1|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=9.060|p95=16.0|worst=21
ZEDQA pnow PROF|skills|frames=600|frameMs=9.06|sumPreRender=4.43
ZEDQA pnow PROF|skills|1.613 ms/frame|1.09 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.425 ms/frame|0.55 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.582 ms/frame|2.18 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.210 ms/frame|0.55 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.143 ms/frame|0.55 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.118 ms/frame|0.55 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.103 ms/frame|0.55 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.077 ms/frame|1.64 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.062 ms/frame|0.55 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.023 ms/frame|0.55 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.022 ms/frame|0.55 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.020 ms/frame|0.55 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.015 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=388.1|ISUIElement draw calls per frame=12.4|TM calls per frame=116.8
ZEDQA pnow CEN|skills|LEAN|223.6|ZeD_Panel|drawRect 140.2, drawText 47.3, drawTextureScaled 18.3, drawTextureScaledAspect 13.6, drawRectBorder 4.1
ZEDQA pnow CEN|skills|LEAN|58.0|ZeD_BeltHUD|drawRect 25.4, drawTextureScaledAspect 9.5, drawTextureScaled 8.3, drawRectBorder 7.7, drawText 7.1
ZEDQA pnow CEN|skills|LEAN|56.2|ZeD_Window|drawRect 49.7, drawRectBorder 3.6, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|skills|LEAN|38.5|ZeD_WindowOverlay|drawRect 37.3, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|8.9|ZeD_TabFindField|drawRect 8.3, drawRectBorder 0.6
ZEDQA pnow CEN|skills|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|skills|UIE|4.1|ZeD_Panel|setStencilRect 4.1
ZEDQA pnow CEN|skills|UIE|3.0|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|skills|UIE|2.4|ZeD_BeltHUD|setStencilRect 2.4
ZEDQA pnow CEN|skills|UIE|2.4|WaterMarkUI|drawTextRight 2.4
ZEDQA pnow CEN|skills|UIE|0.6|ISTextEntryBox|drawText 0.6
ZEDQA pnow CEN|skills|TM|74.2|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.6|MeasureStringY
ZEDQA pnow CEN|skills|TM|42.0|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=11.918|p95=18.0|worst=23
ZEDQA pnow PROF|equip|frames=600|frameMs=11.60|sumPreRender=7.07
ZEDQA pnow PROF|equip|3.097 ms/frame|0.70 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|2.188 ms/frame|1.39 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.710 ms/frame|2.79 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.303 ms/frame|0.70 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.172 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.172 ms/frame|0.70 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.148 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.125 ms/frame|2.09 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.047 ms/frame|0.70 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|equip|0.032 ms/frame|0.70 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.032 ms/frame|0.70 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.027 ms/frame|0.11 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.022 ms/frame|0.11 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.015 ms/frame|0.70 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=769.6|ISUIElement draw calls per frame=35.1|TM calls per frame=216.8
ZEDQA pnow CEN|equip|LEAN|511.5|ZeD_Panel|drawRect 316.4, drawText 117.5, drawTextureScaledAspect 39.8, drawTextureScaled 32.4, drawRectBorder 5.6
ZEDQA pnow CEN|equip|LEAN|90.6|ZeD_BeltHUD|drawRect 39.8, drawTextureScaledAspect 14.8, drawTextureScaled 13.0, drawRectBorder 12.0, drawText 11.1
ZEDQA pnow CEN|equip|LEAN|88.8|ZeD_Window|drawRect 78.6, drawRectBorder 5.6, drawText 2.8, drawTextureScaledAspect 1.8
ZEDQA pnow CEN|equip|LEAN|60.1|ZeD_WindowOverlay|drawRect 58.3, drawRectBorder 1.8
ZEDQA pnow CEN|equip|LEAN|13.9|ZeD_TabFindField|drawRect 13.0, drawRectBorder 0.9
ZEDQA pnow CEN|equip|LEAN|4.6|ZeD_ErrorNotice|drawRect 2.8, drawRectBorder 0.9, drawTextureScaledAspect 0.9
ZEDQA pnow CEN|equip|UIE|22.2|ZeD_Panel|drawTextureScaledUniform 15.7, setStencilRect 6.5
ZEDQA pnow CEN|equip|UIE|4.6|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
ZEDQA pnow CEN|equip|UIE|3.7|ZeD_BeltHUD|setStencilRect 3.7
ZEDQA pnow CEN|equip|UIE|3.7|WaterMarkUI|drawTextRight 3.7
ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
ZEDQA pnow CEN|equip|TM|115.9|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
ZEDQA pnow CEN|equip|TM|99.9|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 26 s

- go 10004 at 10:16:50

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.34ms/tick max=14ms
ZEDQA perf char equip avg=11.30ms/tick max=24ms
ZEDQA perf char health avg=9.67ms/tick max=169ms
ZEDQA perf char thermal avg=11.54ms/tick max=177ms
ZEDQA perf char identity avg=9.24ms/tick max=21ms
ZEDQA perf char journal avg=8.61ms/tick max=18ms
ZEDQA perf char skills avg=9.27ms/tick max=19ms
ZEDQA perf world craft avg=8.58ms/tick max=21ms
ZEDQA perf world build avg=9.71ms/tick max=19ms
ZEDQA perf world maps avg=9.09ms/tick max=19ms
ZEDQA perf world forage avg=8.71ms/tick max=17ms
ZEDQA perf world animals avg=8.43ms/tick max=15ms
ZEDQA perf world loot avg=8.34ms/tick max=17ms
ZEDQA perf world craft build: 3 elements, 0.03 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 41 s

- go 10005 at 10:17:20

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|1.58 us per call
ZEDQA pmic MIC|rect java|0.54 us per call
ZEDQA pmic MIC|rect java cached|0.40 us per call
ZEDQA pmic MIC|text wrapper|6.75 us per call
ZEDQA pmic MIC|text java|0.60 us per call
ZEDQA pmic MIC|tex aspect wrapper|3.52 us per call
ZEDQA pmic MIC|tex aspect java|0.62 us per call
ZEDQA pmic MIC|measure TM|1.75 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|2.90 us per call
ZEDQA pmic MIC|text lean, 16 letters|3.67 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.38 us per call
ZEDQA pmic MIC|Text.zoomOf|1.58 us per call
ZEDQA pmic MIC|Text.scriptSwap|2.06 us per call
ZEDQA pmic MIC|Text.width|6.60 us per call
ZEDQA pmic MIC|T.px|0.42 us per call
ZEDQA pmic MIC|ZeD.tr|2.56 us per call
ZEDQA pmic MIC|Safe.on|0.46 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|1.06 us per call
ZEDQA pmic MIC|pcall of a new closure|0.15 us per call
ZEDQA pmic MIC|empty loop|0.02 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 41 s

- go 10006 at 10:18:04

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1351 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|6.268 ms/frame|10.6 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|2.485 ms/frame|1.2 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|1.070 ms/frame|0.6 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.640 ms/frame|1.2 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.552 ms/frame|4.4 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.512 ms/frame|1.2 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.502 ms/frame|1.2 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.350 ms/frame|301.0 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.305 ms/frame|129.7 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.293 ms/frame|1.2 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.270 ms/frame|1.2 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.268 ms/frame|8.7 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.230 ms/frame|1.2 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.213 ms/frame|4.4 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.207 ms/frame|1.2 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.203 ms/frame|8.7 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.172 ms/frame|27.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.163 ms/frame|6.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.162 ms/frame|52.6 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.143 ms/frame|1.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.140 ms/frame|6.2 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.140 ms/frame|2.5 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.128 ms/frame|10.0 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.127 ms/frame|51.7 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.127 ms/frame|1.2 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.127 ms/frame|3.7 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.107 ms/frame|0.6 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|pair_loot|0.092 ms/frame|32.4 calls/frame|Panel.addHitZone
ZEDQA pfn FPROF|pair_loot|0.092 ms/frame|5.6 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|pair_loot|0.088 ms/frame|39.3 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|pair_loot|0.085 ms/frame|1.2 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|pair_loot|0.080 ms/frame|6.2 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|pair_loot|0.078 ms/frame|1.2 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.077 ms/frame|20.2 calls/frame|ZeD.tr
ZEDQA pfn FPROF|pair_loot|0.073 ms/frame|0.6 calls/frame|A.drawFillBar
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|1.2 calls/frame|IR.headFit
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|8.9 calls/frame|Window.windowBoxRect
ZEDQA pfn FPROF|pair_loot|0.070 ms/frame|17.5 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.067 ms/frame|6.9 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|pair_loot|0.067 ms/frame|0.6 calls/frame|A.drawSegFill
ZEDQA pfn FCALLS|pair_loot|301.0 calls/frame|0.350 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|129.7 calls/frame|0.305 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|52.6 calls/frame|0.162 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|51.7 calls/frame|0.127 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|39.3 calls/frame|0.088 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|33.0 calls/frame|0.038 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|32.4 calls/frame|0.092 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|28.7 calls/frame|0.063 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|28.0 calls/frame|0.058 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|27.4 calls/frame|0.172 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|24.9 calls/frame|0.060 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|24.3 calls/frame|0.053 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|23.7 calls/frame|0.045 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|20.2 calls/frame|0.077 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|17.5 calls/frame|0.070 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|16.8 calls/frame|0.022 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|14.3 calls/frame|0.032 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|13.7 calls/frame|0.028 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|13.1 calls/frame|0.013 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|12.5 calls/frame|0.020 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|11.8 calls/frame|0.020 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|11.2 calls/frame|0.025 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|pair_loot|10.6 calls/frame|6.268 ms/frame|Safe.guard
ZEDQA pfn FCALLS|pair_loot|10.6 calls/frame|0.045 ms/frame|Panel.drawRectBorder
ZEDQA pfn FCALLS|pair_loot|10.6 calls/frame|0.043 ms/frame|M.lite
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|10.170 ms/frame|16.9 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|3.962 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|2.230 ms/frame|1.0 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|1.715 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.978 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.793 ms/frame|6.9 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.742 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.735 ms/frame|628.7 calls/frame|T.px
ZEDQA pfn FPROF|card|0.735 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.693 ms/frame|13.9 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.527 ms/frame|8.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.500 ms/frame|209.2 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.490 ms/frame|13.9 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.482 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.473 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.380 ms/frame|117.4 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.377 ms/frame|11.9 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.373 ms/frame|14.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.370 ms/frame|1.0 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.362 ms/frame|13.9 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.315 ms/frame|5.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.298 ms/frame|1.0 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.297 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.265 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.255 ms/frame|20.8 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.243 ms/frame|6.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.237 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.228 ms/frame|21.8 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.223 ms/frame|85.3 calls/frame|Window.drawRect
ZEDQA pfn FPROF|card|0.217 ms/frame|55.8 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.180 ms/frame|36.7 calls/frame|ItemCard.drawText
ZEDQA pfn FPROF|card|0.180 ms/frame|76.4 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.180 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|card|0.178 ms/frame|4.0 calls/frame|A.drawFlagChip
ZEDQA pfn FPROF|card|0.173 ms/frame|42.6 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.170 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|card|0.133 ms/frame|40.7 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|card|0.133 ms/frame|2.0 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|card|0.130 ms/frame|19.8 calls/frame|A.truncateText
ZEDQA pfn FPROF|card|0.125 ms/frame|1.0 calls/frame|M.drawTopStatsList
ZEDQA pfn FCALLS|card|628.7 calls/frame|0.735 ms/frame|T.px
ZEDQA pfn FCALLS|card|209.2 calls/frame|0.500 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|117.4 calls/frame|0.380 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|85.3 calls/frame|0.223 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|76.4 calls/frame|0.180 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|62.5 calls/frame|0.115 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|55.8 calls/frame|0.217 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|52.6 calls/frame|0.042 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|51.6 calls/frame|0.102 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|44.6 calls/frame|0.100 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|42.6 calls/frame|0.173 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|40.7 calls/frame|0.133 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|39.7 calls/frame|0.098 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|38.9 calls/frame|0.047 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|36.7 calls/frame|0.180 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|33.3 calls/frame|0.060 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|32.7 calls/frame|0.047 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|31.7 calls/frame|0.042 ms/frame|T.line
ZEDQA pfn FCALLS|card|25.8 calls/frame|0.040 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|24.3 calls/frame|0.100 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|23.9 calls/frame|0.045 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|22.8 calls/frame|0.037 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|card|21.8 calls/frame|0.030 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|card|21.8 calls/frame|0.228 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|card|21.0 calls/frame|0.018 ms/frame|Scale.root
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|12.042 ms/frame|16.9 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|4.223 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|1.647 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.950 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.947 ms/frame|376.5 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.840 ms/frame|15.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.795 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.780 ms/frame|7.0 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.732 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.673 ms/frame|558.3 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.622 ms/frame|1.0 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.522 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.477 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.477 ms/frame|19.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.452 ms/frame|13.9 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.435 ms/frame|3.0 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.340 ms/frame|10.9 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.333 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.322 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.310 ms/frame|13.9 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.268 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.263 ms/frame|48.7 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.257 ms/frame|92.7 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.245 ms/frame|19.9 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.238 ms/frame|6.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.233 ms/frame|4.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.232 ms/frame|3.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.202 ms/frame|48.1 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.197 ms/frame|16.9 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.197 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.183 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|maps|0.153 ms/frame|4.0 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|maps|0.147 ms/frame|83.4 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.142 ms/frame|62.6 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.140 ms/frame|13.9 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|maps|0.132 ms/frame|9.9 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|maps|0.132 ms/frame|2.0 calls/frame|IR.headFit
ZEDQA pfn FPROF|maps|0.130 ms/frame|9.9 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|maps|0.125 ms/frame|3.0 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|maps|0.120 ms/frame|16.9 calls/frame|Panel.drawRectBorder
ZEDQA pfn FCALLS|maps|558.3 calls/frame|0.673 ms/frame|T.px
ZEDQA pfn FCALLS|maps|376.5 calls/frame|0.947 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|92.7 calls/frame|0.257 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|83.4 calls/frame|0.147 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|62.6 calls/frame|0.142 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|52.6 calls/frame|0.032 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|51.7 calls/frame|0.092 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|48.7 calls/frame|0.263 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|48.1 calls/frame|0.202 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|46.7 calls/frame|0.115 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|46.7 calls/frame|0.098 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|44.7 calls/frame|0.092 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|38.6 calls/frame|0.038 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|33.3 calls/frame|0.070 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|32.8 calls/frame|0.055 ms/frame|T.line
ZEDQA pfn FCALLS|maps|28.9 calls/frame|0.030 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|25.8 calls/frame|0.097 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|24.8 calls/frame|0.045 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|24.3 calls/frame|0.107 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|24.0 calls/frame|0.027 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|23.8 calls/frame|0.057 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.477 ms/frame|A.borderRounded
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.245 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.033 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|maps|17.9 calls/frame|0.032 ms/frame|ZeD.btnCase
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|10.270 ms/frame|15.1 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|3.632 ms/frame|1.8 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|1.495 ms/frame|0.9 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.865 ms/frame|1.8 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.840 ms/frame|0.9 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.758 ms/frame|6.2 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.740 ms/frame|1.8 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.663 ms/frame|1.8 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.627 ms/frame|478.7 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.522 ms/frame|216.3 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.470 ms/frame|1.8 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.468 ms/frame|0.9 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.462 ms/frame|1.8 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.423 ms/frame|12.5 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.348 ms/frame|6.2 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.335 ms/frame|1.8 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.325 ms/frame|10.7 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.320 ms/frame|12.5 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.307 ms/frame|1.8 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.298 ms/frame|4.4 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.292 ms/frame|84.8 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.287 ms/frame|10.7 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.253 ms/frame|2.7 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.252 ms/frame|45.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.238 ms/frame|1.8 calls/frame|CT.layout
ZEDQA pfn FPROF|craft|0.208 ms/frame|5.3 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.198 ms/frame|0.9 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.175 ms/frame|2.5 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.170 ms/frame|77.4 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.162 ms/frame|42.2 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.153 ms/frame|14.2 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.152 ms/frame|3.6 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.137 ms/frame|56.1 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|craft|0.137 ms/frame|0.9 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.135 ms/frame|0.9 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|craft|0.130 ms/frame|1.8 calls/frame|M.drawPopupMenu
ZEDQA pfn FPROF|craft|0.125 ms/frame|12.5 calls/frame|TP.colorSet
ZEDQA pfn FPROF|craft|0.118 ms/frame|9.8 calls/frame|M.buttonW
ZEDQA pfn FPROF|craft|0.117 ms/frame|1.8 calls/frame|IR.headFit
ZEDQA pfn FPROF|craft|0.112 ms/frame|40.9 calls/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|478.7 calls/frame|0.627 ms/frame|T.px
ZEDQA pfn FCALLS|craft|216.3 calls/frame|0.522 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|84.8 calls/frame|0.292 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|77.4 calls/frame|0.170 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|56.1 calls/frame|0.137 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|47.2 calls/frame|0.037 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|46.3 calls/frame|0.100 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|45.4 calls/frame|0.252 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|42.2 calls/frame|0.162 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|40.9 calls/frame|0.112 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|40.0 calls/frame|0.097 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|35.6 calls/frame|0.095 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|34.4 calls/frame|0.055 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|32.0 calls/frame|0.057 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|25.8 calls/frame|0.030 ms/frame|T.line
ZEDQA pfn FCALLS|craft|22.4 calls/frame|0.090 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|20.8 calls/frame|0.022 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|20.5 calls/frame|0.022 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|19.6 calls/frame|0.022 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|craft|18.8 calls/frame|0.042 ms/frame|Settings.lite
ZEDQA pfn FCALLS|craft|18.7 calls/frame|0.043 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|craft|18.7 calls/frame|0.037 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|craft|16.0 calls/frame|0.057 ms/frame|M.lite
ZEDQA pfn FCALLS|craft|15.7 calls/frame|0.018 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|craft|15.1 calls/frame|10.270 ms/frame|Safe.guard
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
