# ZeD-UI regression - 2026-12-06 10:02 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:02:48 |
| Finished | 2026-12-06 10:08:41 (5 min 53 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.22 |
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
| 4 | perf_now.lua | pnow | PASS | 117 |  |  |
| 5 | suite_perf.lua | perf | PASS | 26 |  |  |
| 6 | perf_micro.lua | pmic | PASS | 41 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 41 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 10:04:07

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
ZEDQA pre ZeD version=1.0.22 dir=%USERPROFILE%\ZomboidStaged\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. perf292_probe.lua (`ZEDQA p292`) - PASS, 1 s

- go 10001 at 10:04:16

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:04:20

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 117 s

- go 10003 at 10:04:25

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=13.0|worst=17
ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=826|sum=1.14 ms/frame
ZEDQA pnow UIE|hud|0.600 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.083 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.065 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.042 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.032 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.022 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.017 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 0x48 d0 vis=true Moodles
ZEDQA pnow UIE|hud|0.015 ms/frame|2.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|WaterMarkUI prerender 252x22 d0 vis=true
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=51.5|ISUIElement draw calls per frame=6.5|TM calls per frame=20.2
ZEDQA pnow CEN|hud|LEAN|49.0|ZeD_BeltHUD|drawRect 21.5, drawTextureScaledAspect 8.0, drawTextureScaled 7.0, drawRectBorder 6.5, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|UIE|2.0|ZeD_BeltHUD|setStencilRect 2.0
ZEDQA pnow CEN|hud|TM|12.7|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.0|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.665|p95=16.0|worst=23
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.65|sumPreRender=2.96
ZEDQA pnow PROF|pair_loot|1.600 ms/frame|1.04 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.578 ms/frame|2.08 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.315 ms/frame|1.04 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.253 ms/frame|1.04 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.152 ms/frame|2.08 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.047 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.025 ms/frame|1.04 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.015 ms/frame|1.04 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.04 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|2.08 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|2.08 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.34 calls/frame|ZeD_Panel update 0x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=265.1|ISUIElement draw calls per frame=9.6|TM calls per frame=66.3
ZEDQA pnow CEN|pair_loot|LEAN|125.3|ZeD_Panel|drawRect 77.9, drawText 17.1, drawTextureScaled 16.5, drawTextureScaledAspect 12.3, drawRectBorder 1.6
ZEDQA pnow CEN|pair_loot|LEAN|52.3|ZeD_BeltHUD|drawRect 22.9, drawTextureScaledAspect 8.5, drawTextureScaled 7.5, drawRectBorder 6.9, drawText 6.4
ZEDQA pnow CEN|pair_loot|LEAN|50.1|ZeD_Window|drawRect 44.3, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|pair_loot|LEAN|34.7|ZeD_WindowOverlay|drawRect 33.6, drawRectBorder 1.1
ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.7|ZeD_Panel|setStencilRect 2.7
ZEDQA pnow CEN|pair_loot|UIE|2.1|WaterMarkUI|drawTextRight 2.1
ZEDQA pnow CEN|pair_loot|UIE|2.1|ZeD_BeltHUD|setStencilRect 2.1
ZEDQA pnow CEN|pair_loot|TM|45.0|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|20.8|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=9.955|p95=18.0|worst=22
ZEDQA pnow PROF|card|frames=600|frameMs=9.90|sumPreRender=4.30
ZEDQA pnow PROF|card|1.835 ms/frame|1.19 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.778 ms/frame|0.60 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.648 ms/frame|2.38 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.215 ms/frame|0.60 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.198 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.173 ms/frame|0.60 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.155 ms/frame|1.19 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.132 ms/frame|0.60 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.085 ms/frame|1.19 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.025 ms/frame|0.10 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.022 ms/frame|0.60 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.013 ms/frame|0.60 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow PROF|card|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.012 ms/frame|1.19 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=402.2|ISUIElement draw calls per frame=13.2|TM calls per frame=102.2
ZEDQA pnow CEN|card|LEAN|156.7|ZeD_Panel|drawRect 98.1, drawTextureScaled 20.4, drawText 20.4, drawTextureScaledAspect 15.8, drawRectBorder 2.0
ZEDQA pnow CEN|card|LEAN|70.4|ZeD_ItemCard|drawRect 44.1, drawText 21.7, drawTextureScaledAspect 2.6, drawRectBorder 2.0
ZEDQA pnow CEN|card|LEAN|64.5|ZeD_BeltHUD|drawRect 28.3, drawTextureScaledAspect 10.5, drawTextureScaled 9.2, drawRectBorder 8.6, drawText 7.9
ZEDQA pnow CEN|card|LEAN|63.9|ZeD_Window|drawRect 56.6, drawRectBorder 4.0, drawText 2.0, drawTextureScaledAspect 1.3
ZEDQA pnow CEN|card|LEAN|43.4|ZeD_WindowOverlay|drawRect 41.5, drawRectBorder 1.3, drawText 0.7
ZEDQA pnow CEN|card|LEAN|3.3|ZeD_ErrorNotice|drawRect 2.0, drawRectBorder 0.7, drawTextureScaledAspect 0.7
ZEDQA pnow CEN|card|UIE|4.0|ZeD_Panel|setStencilRect 4.0
ZEDQA pnow CEN|card|UIE|3.3|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
ZEDQA pnow CEN|card|UIE|2.6|ZeD_BeltHUD|setStencilRect 2.6
ZEDQA pnow CEN|card|UIE|2.6|WaterMarkUI|drawTextRight 2.6
ZEDQA pnow CEN|card|UIE|0.7|ZeD_ItemCard|setStencilRect 0.7
ZEDQA pnow CEN|card|TM|75.3|MeasureStringX
ZEDQA pnow CEN|card|TM|0.7|MeasureStringY
ZEDQA pnow CEN|card|TM|26.3|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=10.313|p95=19.0|worst=23
ZEDQA pnow PROF|maps|frames=600|frameMs=10.63|sumPreRender=4.57
ZEDQA pnow PROF|maps|1.735 ms/frame|1.21 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.660 ms/frame|0.61 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.660 ms/frame|0.61 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.640 ms/frame|2.43 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.198 ms/frame|0.61 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.163 ms/frame|0.61 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.163 ms/frame|0.61 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.153 ms/frame|0.61 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.138 ms/frame|1.82 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.022 ms/frame|0.61 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.010 ms/frame|1.21 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|maps|0.010 ms/frame|0.10 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.008 ms/frame|0.61 calls/frame|ZeD_Window render 276x315 d0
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
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.635|p95=17.0|worst=26
ZEDQA pnow PROF|craft|frames=600|frameMs=8.55|sumPreRender=3.18
ZEDQA pnow PROF|craft|1.453 ms/frame|1.03 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.517 ms/frame|2.05 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.468 ms/frame|0.51 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.165 ms/frame|0.51 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.137 ms/frame|0.51 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.132 ms/frame|0.51 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.113 ms/frame|0.51 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.085 ms/frame|1.54 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.045 ms/frame|0.51 calls/frame|ISTextEntryBox prerender 172x20 d3
ZEDQA pnow PROF|craft|0.025 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.020 ms/frame|0.51 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.013 ms/frame|0.51 calls/frame|ZeD_SearchField prerender 190x20 d2
ZEDQA pnow PROF|craft|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.012 ms/frame|0.51 calls/frame|ZeD_Window render 636x315 d0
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
ZEDQA pnow FRAME|health|frames=600|avgMs=9.028|p95=17.0|worst=24
ZEDQA pnow PROF|health|frames=600|frameMs=9.22|sumPreRender=4.28
ZEDQA pnow PROF|health|1.583 ms/frame|1.11 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.360 ms/frame|0.55 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.622 ms/frame|2.21 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.192 ms/frame|0.55 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.150 ms/frame|0.55 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.128 ms/frame|0.55 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.108 ms/frame|0.55 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.098 ms/frame|1.66 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.022 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.012 ms/frame|0.55 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.010 ms/frame|1.11 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.005 ms/frame|0.55 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.005 ms/frame|1.11 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=351.3|ISUIElement draw calls per frame=11.3|TM calls per frame=134.5
ZEDQA pnow CEN|health|LEAN|202.3|ZeD_Panel|drawRect 127.5, drawText 38.5, drawTextureScaled 19.8, drawTextureScaledAspect 13.0, drawRectBorder 3.4
ZEDQA pnow CEN|health|LEAN|55.5|ZeD_BeltHUD|drawRect 24.4, drawTextureScaledAspect 9.1, drawTextureScaled 7.9, drawRectBorder 7.4, drawText 6.8
ZEDQA pnow CEN|health|LEAN|53.8|ZeD_Window|drawRect 47.6, drawRectBorder 3.4, drawText 1.7, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|health|LEAN|36.8|ZeD_WindowOverlay|drawRect 35.7, drawRectBorder 1.1
ZEDQA pnow CEN|health|LEAN|2.8|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.0|ZeD_Panel|setStencilRect 4.0
ZEDQA pnow CEN|health|UIE|2.8|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.3|ZeD_BeltHUD|setStencilRect 2.3
ZEDQA pnow CEN|health|UIE|2.3|WaterMarkUI|drawTextRight 2.3
ZEDQA pnow CEN|health|TM|62.5|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|71.4|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=9.198|p95=17.0|worst=21
ZEDQA pnow PROF|skills|frames=600|frameMs=9.04|sumPreRender=4.32
ZEDQA pnow PROF|skills|1.633 ms/frame|1.09 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.317 ms/frame|0.54 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.542 ms/frame|2.17 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.198 ms/frame|0.54 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.130 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.128 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.122 ms/frame|0.54 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.082 ms/frame|1.63 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.045 ms/frame|0.54 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|skills|0.040 ms/frame|0.54 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.022 ms/frame|0.54 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.018 ms/frame|0.54 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.018 ms/frame|1.09 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=377.2|ISUIElement draw calls per frame=12.1|TM calls per frame=113.5
ZEDQA pnow CEN|skills|LEAN|217.4|ZeD_Panel|drawRect 136.3, drawText 46.0, drawTextureScaled 17.8, drawTextureScaledAspect 13.2, drawRectBorder 4.0
ZEDQA pnow CEN|skills|LEAN|56.4|ZeD_BeltHUD|drawRect 24.7, drawTextureScaledAspect 9.2, drawTextureScaled 8.0, drawRectBorder 7.5, drawText 6.9
ZEDQA pnow CEN|skills|LEAN|54.6|ZeD_Window|drawRect 48.3, drawRectBorder 3.4, drawText 1.7, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|skills|LEAN|37.4|ZeD_WindowOverlay|drawRect 36.2, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|8.6|ZeD_TabFindField|drawRect 8.0, drawRectBorder 0.6
ZEDQA pnow CEN|skills|LEAN|2.9|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|skills|UIE|4.0|ZeD_Panel|setStencilRect 4.0
ZEDQA pnow CEN|skills|UIE|2.9|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|skills|UIE|2.3|ZeD_BeltHUD|setStencilRect 2.3
ZEDQA pnow CEN|skills|UIE|2.3|WaterMarkUI|drawTextRight 2.3
ZEDQA pnow CEN|skills|UIE|0.6|ISTextEntryBox|drawText 0.6
ZEDQA pnow CEN|skills|TM|72.1|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.6|MeasureStringY
ZEDQA pnow CEN|skills|TM|40.8|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=11.857|p95=18.0|worst=23
ZEDQA pnow PROF|equip|frames=600|frameMs=11.74|sumPreRender=7.09
ZEDQA pnow PROF|equip|3.205 ms/frame|0.70 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|2.130 ms/frame|1.41 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.737 ms/frame|2.82 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.258 ms/frame|0.70 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.173 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.160 ms/frame|0.70 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.147 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.112 ms/frame|2.12 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.048 ms/frame|0.70 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|equip|0.030 ms/frame|0.70 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.028 ms/frame|0.70 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.023 ms/frame|0.11 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.022 ms/frame|0.70 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|equip|0.010 ms/frame|2.12 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=731.5|ISUIElement draw calls per frame=33.4|TM calls per frame=206.0
ZEDQA pnow CEN|equip|LEAN|486.2|ZeD_Panel|drawRect 300.7, drawText 111.7, drawTextureScaledAspect 37.8, drawTextureScaled 30.8, drawRectBorder 5.3
ZEDQA pnow CEN|equip|LEAN|86.2|ZeD_BeltHUD|drawRect 37.8, drawTextureScaledAspect 14.1, drawTextureScaled 12.3, drawRectBorder 11.4, drawText 10.6
ZEDQA pnow CEN|equip|LEAN|84.4|ZeD_Window|drawRect 74.7, drawRectBorder 5.3, drawText 2.6, drawTextureScaledAspect 1.8
ZEDQA pnow CEN|equip|LEAN|57.1|ZeD_WindowOverlay|drawRect 55.4, drawRectBorder 1.8
ZEDQA pnow CEN|equip|LEAN|13.2|ZeD_TabFindField|drawRect 12.3, drawRectBorder 0.9
ZEDQA pnow CEN|equip|LEAN|4.4|ZeD_ErrorNotice|drawRect 2.6, drawRectBorder 0.9, drawTextureScaledAspect 0.9
ZEDQA pnow CEN|equip|UIE|21.1|ZeD_Panel|drawTextureScaledUniform 14.9, setStencilRect 6.2
ZEDQA pnow CEN|equip|UIE|4.4|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
ZEDQA pnow CEN|equip|UIE|3.5|ZeD_BeltHUD|setStencilRect 3.5
ZEDQA pnow CEN|equip|UIE|3.5|WaterMarkUI|drawTextRight 3.5
ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
ZEDQA pnow CEN|equip|TM|110.2|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
ZEDQA pnow CEN|equip|TM|95.0|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 26 s

- go 10004 at 10:06:25

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.34ms/tick max=16ms
ZEDQA perf char equip avg=11.19ms/tick max=19ms
ZEDQA perf char health avg=8.90ms/tick max=16ms
ZEDQA perf char thermal avg=10.02ms/tick max=21ms
ZEDQA perf char identity avg=8.78ms/tick max=18ms
ZEDQA perf char journal avg=10.38ms/tick max=179ms
ZEDQA perf char skills avg=9.39ms/tick max=17ms
ZEDQA perf world craft avg=8.53ms/tick max=20ms
ZEDQA perf world build avg=10.91ms/tick max=18ms
ZEDQA perf world maps avg=10.83ms/tick max=19ms
ZEDQA perf world forage avg=8.89ms/tick max=20ms
ZEDQA perf world animals avg=8.52ms/tick max=15ms
ZEDQA perf world loot avg=8.32ms/tick max=14ms
ZEDQA perf world craft build: 3 elements, 0.00 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 41 s

- go 10005 at 10:06:54

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|1.62 us per call
ZEDQA pmic MIC|rect java|0.29 us per call
ZEDQA pmic MIC|rect java cached|0.50 us per call
ZEDQA pmic MIC|text wrapper|7.04 us per call
ZEDQA pmic MIC|text java|0.77 us per call
ZEDQA pmic MIC|tex aspect wrapper|2.98 us per call
ZEDQA pmic MIC|tex aspect java|0.42 us per call
ZEDQA pmic MIC|measure TM|1.60 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|2.98 us per call
ZEDQA pmic MIC|text lean, 16 letters|3.19 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.96 us per call
ZEDQA pmic MIC|Text.zoomOf|1.15 us per call
ZEDQA pmic MIC|Text.scriptSwap|1.35 us per call
ZEDQA pmic MIC|Text.width|6.42 us per call
ZEDQA pmic MIC|T.px|0.46 us per call
ZEDQA pmic MIC|ZeD.tr|2.33 us per call
ZEDQA pmic MIC|Safe.on|0.75 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|0.79 us per call
ZEDQA pmic MIC|pcall of a new closure|0.31 us per call
ZEDQA pmic MIC|empty loop|0.04 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 41 s

- go 10006 at 10:07:38

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1348 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|6.543 ms/frame|11.7 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|2.715 ms/frame|1.4 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|1.092 ms/frame|0.7 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.607 ms/frame|1.4 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.502 ms/frame|4.8 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.500 ms/frame|1.4 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.482 ms/frame|1.4 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.368 ms/frame|143.5 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.348 ms/frame|333.2 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.340 ms/frame|1.4 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.335 ms/frame|1.4 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.315 ms/frame|9.7 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.277 ms/frame|4.8 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.245 ms/frame|1.4 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.240 ms/frame|9.7 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.228 ms/frame|1.4 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.193 ms/frame|7.6 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.178 ms/frame|4.1 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.168 ms/frame|2.8 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.168 ms/frame|6.9 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.158 ms/frame|30.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.153 ms/frame|1.4 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.148 ms/frame|58.2 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.132 ms/frame|11.0 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.107 ms/frame|0.7 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|pair_loot|0.103 ms/frame|1.4 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|pair_loot|0.102 ms/frame|1.9 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.100 ms/frame|57.3 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.095 ms/frame|6.9 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|pair_loot|0.092 ms/frame|1.4 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.092 ms/frame|31.0 calls/frame|Panel.drawTextureScaled
ZEDQA pfn FPROF|pair_loot|0.088 ms/frame|43.5 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|pair_loot|0.082 ms/frame|18.7 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.080 ms/frame|1.4 calls/frame|IR.headFit
ZEDQA pfn FPROF|pair_loot|0.078 ms/frame|8.3 calls/frame|A.drawHardShadow
ZEDQA pfn FPROF|pair_loot|0.077 ms/frame|2.8 calls/frame|TP.drawLitPanel
ZEDQA pfn FPROF|pair_loot|0.073 ms/frame|7.6 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|pair_loot|0.073 ms/frame|11.7 calls/frame|Panel.drawRectBorder
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|9.7 calls/frame|TP.colorSet
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|0.7 calls/frame|M.drawCategoryRow
ZEDQA pfn FCALLS|pair_loot|333.2 calls/frame|0.348 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|143.5 calls/frame|0.368 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|58.2 calls/frame|0.148 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|57.3 calls/frame|0.100 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|43.5 calls/frame|0.088 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|36.6 calls/frame|0.033 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|35.9 calls/frame|0.063 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|31.0 calls/frame|0.092 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|30.4 calls/frame|0.158 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|29.5 calls/frame|0.050 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|27.6 calls/frame|0.067 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|26.9 calls/frame|0.070 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|26.3 calls/frame|0.018 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|22.4 calls/frame|0.065 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|18.7 calls/frame|0.082 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|18.6 calls/frame|0.033 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|15.2 calls/frame|0.032 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|14.7 calls/frame|0.020 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|14.5 calls/frame|0.015 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|13.9 calls/frame|0.028 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|13.1 calls/frame|0.037 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|12.4 calls/frame|0.022 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|pair_loot|11.7 calls/frame|6.543 ms/frame|Safe.guard
ZEDQA pfn FCALLS|pair_loot|11.7 calls/frame|0.073 ms/frame|Panel.drawRectBorder
ZEDQA pfn FCALLS|pair_loot|11.7 calls/frame|0.050 ms/frame|M.lite
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|9.513 ms/frame|16.6 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|3.745 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|2.052 ms/frame|1.0 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|1.525 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.982 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.763 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.750 ms/frame|6.8 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.723 ms/frame|619.1 calls/frame|T.px
ZEDQA pfn FPROF|card|0.708 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.642 ms/frame|13.7 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.485 ms/frame|8.8 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.482 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.460 ms/frame|13.7 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.458 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.417 ms/frame|206.1 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.380 ms/frame|11.7 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.373 ms/frame|1.0 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.353 ms/frame|115.6 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.353 ms/frame|13.7 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.333 ms/frame|14.6 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.318 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.303 ms/frame|4.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.297 ms/frame|1.0 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.278 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.238 ms/frame|42.0 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.235 ms/frame|20.5 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.227 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.218 ms/frame|5.9 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.217 ms/frame|54.9 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.202 ms/frame|84.0 calls/frame|Window.drawRect
ZEDQA pfn FPROF|card|0.200 ms/frame|21.5 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.172 ms/frame|2.7 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|card|0.170 ms/frame|36.1 calls/frame|ItemCard.drawText
ZEDQA pfn FPROF|card|0.168 ms/frame|75.2 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.158 ms/frame|3.9 calls/frame|A.drawFlagChip
ZEDQA pfn FPROF|card|0.158 ms/frame|19.5 calls/frame|A.truncateText
ZEDQA pfn FPROF|card|0.143 ms/frame|2.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|card|0.138 ms/frame|2.9 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|card|0.137 ms/frame|3.9 calls/frame|A.drawScrollArrow
ZEDQA pfn FPROF|card|0.135 ms/frame|16.6 calls/frame|Panel.drawRectBorder
ZEDQA pfn FCALLS|card|619.1 calls/frame|0.723 ms/frame|T.px
ZEDQA pfn FCALLS|card|206.1 calls/frame|0.417 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|115.6 calls/frame|0.353 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|84.0 calls/frame|0.202 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|75.2 calls/frame|0.168 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|61.5 calls/frame|0.130 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|54.9 calls/frame|0.217 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|51.8 calls/frame|0.033 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|50.8 calls/frame|0.093 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|44.0 calls/frame|0.068 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|42.0 calls/frame|0.238 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|40.0 calls/frame|0.095 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|39.1 calls/frame|0.105 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|38.0 calls/frame|0.055 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|36.1 calls/frame|0.170 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|33.1 calls/frame|0.080 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|32.2 calls/frame|0.052 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|31.3 calls/frame|0.048 ms/frame|T.line
ZEDQA pfn FCALLS|card|25.4 calls/frame|0.048 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|24.0 calls/frame|0.120 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|23.6 calls/frame|0.068 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|22.5 calls/frame|0.030 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|card|21.5 calls/frame|0.200 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|card|21.5 calls/frame|0.032 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|card|20.7 calls/frame|0.010 ms/frame|Scale.root
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|11.530 ms/frame|16.9 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|3.953 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|1.615 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.938 ms/frame|377.7 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.915 ms/frame|1.0 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.888 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.865 ms/frame|15.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.802 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.773 ms/frame|7.0 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.670 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.655 ms/frame|560.2 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.517 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.507 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.492 ms/frame|19.9 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.473 ms/frame|3.0 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.407 ms/frame|14.0 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.350 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.332 ms/frame|11.0 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.322 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.315 ms/frame|14.0 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.275 ms/frame|4.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.247 ms/frame|48.8 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.243 ms/frame|93.0 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.230 ms/frame|6.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.203 ms/frame|16.9 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.202 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.193 ms/frame|48.3 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.177 ms/frame|3.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.175 ms/frame|62.8 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.172 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.170 ms/frame|19.9 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.148 ms/frame|2.0 calls/frame|IR.headFit
ZEDQA pfn FPROF|maps|0.133 ms/frame|83.7 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.127 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|maps|0.125 ms/frame|10.0 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|maps|0.125 ms/frame|46.8 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|maps|0.123 ms/frame|24.4 calls/frame|Safe.on
ZEDQA pfn FPROF|maps|0.118 ms/frame|2.0 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|maps|0.115 ms/frame|46.8 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|maps|0.115 ms/frame|1.0 calls/frame|A.drawFillBar
ZEDQA pfn FCALLS|maps|560.2 calls/frame|0.655 ms/frame|T.px
ZEDQA pfn FCALLS|maps|377.7 calls/frame|0.938 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|93.0 calls/frame|0.243 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|83.7 calls/frame|0.133 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|62.8 calls/frame|0.175 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|52.8 calls/frame|0.020 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|51.8 calls/frame|0.100 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|48.8 calls/frame|0.247 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|48.3 calls/frame|0.193 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|46.8 calls/frame|0.125 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|46.8 calls/frame|0.115 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|44.8 calls/frame|0.077 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|38.8 calls/frame|0.048 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|33.3 calls/frame|0.083 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|32.9 calls/frame|0.057 ms/frame|T.line
ZEDQA pfn FCALLS|maps|29.0 calls/frame|0.043 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|25.9 calls/frame|0.097 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|24.9 calls/frame|0.050 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|24.4 calls/frame|0.123 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|24.1 calls/frame|0.020 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|23.9 calls/frame|0.028 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.492 ms/frame|A.borderRounded
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.027 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|maps|19.9 calls/frame|0.170 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|maps|17.9 calls/frame|0.023 ms/frame|Text.measureEpoch
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|8.625 ms/frame|13.4 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|3.058 ms/frame|1.6 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|1.245 ms/frame|0.8 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.735 ms/frame|1.6 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.698 ms/frame|0.8 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.602 ms/frame|5.5 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.592 ms/frame|1.6 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.553 ms/frame|1.6 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.510 ms/frame|424.0 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.432 ms/frame|191.6 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.417 ms/frame|1.6 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.403 ms/frame|11.0 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.390 ms/frame|0.8 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.338 ms/frame|5.5 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.328 ms/frame|1.6 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.325 ms/frame|11.0 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.310 ms/frame|9.5 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.268 ms/frame|40.2 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.235 ms/frame|1.6 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.235 ms/frame|2.4 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.232 ms/frame|9.5 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.222 ms/frame|75.1 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.212 ms/frame|1.6 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.205 ms/frame|3.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.187 ms/frame|0.8 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.178 ms/frame|2.2 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.172 ms/frame|4.7 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.170 ms/frame|1.6 calls/frame|CT.layout
ZEDQA pfn FPROF|craft|0.165 ms/frame|37.4 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.153 ms/frame|68.6 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.137 ms/frame|0.8 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.133 ms/frame|12.6 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.128 ms/frame|0.8 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|craft|0.127 ms/frame|3.2 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.113 ms/frame|1.6 calls/frame|Surface.drawBody
ZEDQA pfn FPROF|craft|0.110 ms/frame|35.5 calls/frame|Panel.drawTextureScaled
ZEDQA pfn FPROF|craft|0.105 ms/frame|49.7 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|craft|0.103 ms/frame|11.0 calls/frame|TP.colorSet
ZEDQA pfn FPROF|craft|0.100 ms/frame|8.7 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|craft|0.100 ms/frame|7.9 calls/frame|A.drawTextRight
ZEDQA pfn FCALLS|craft|424.0 calls/frame|0.510 ms/frame|T.px
ZEDQA pfn FCALLS|craft|191.6 calls/frame|0.432 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|75.1 calls/frame|0.222 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|68.6 calls/frame|0.153 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|49.7 calls/frame|0.105 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|41.8 calls/frame|0.035 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|41.0 calls/frame|0.080 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|40.2 calls/frame|0.268 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|37.4 calls/frame|0.165 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|36.3 calls/frame|0.075 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|35.5 calls/frame|0.110 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|31.5 calls/frame|0.065 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|30.7 calls/frame|0.068 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|30.5 calls/frame|0.037 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|22.9 calls/frame|0.038 ms/frame|T.line
ZEDQA pfn FCALLS|craft|20.5 calls/frame|0.095 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|18.4 calls/frame|0.012 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|18.1 calls/frame|0.043 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|17.3 calls/frame|0.028 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|craft|16.7 calls/frame|0.030 ms/frame|Settings.lite
ZEDQA pfn FCALLS|craft|16.6 calls/frame|0.032 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|craft|16.6 calls/frame|0.027 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|craft|15.2 calls/frame|0.015 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|craft|14.2 calls/frame|0.075 ms/frame|M.lite
ZEDQA pfn FCALLS|craft|13.4 calls/frame|8.625 ms/frame|Safe.guard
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
