# ZeD-UI regression - 2026-12-06 14:30 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 14:30:58 |
| Finished | 2026-12-06 14:37:02 (6 min 4 s) |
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
| 6 | perf_micro.lua | pmic | PASS | 81 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 27 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 4 s

- go 10000 at 14:32:17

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

- go 10001 at 14:32:25

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 2 uiRenderFPS 30 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 14:32:29

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 104 s

- go 10003 at 14:32:33

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=12.0|worst=15
ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=834|sum=0.61 ms/frame
ZEDQA pnow UIE|hud|0.308 ms/frame|0.25 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.028 ms/frame|0.25 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.023 ms/frame|0.25 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.020 ms/frame|0.25 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.015 ms/frame|0.25 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.015 ms/frame|0.25 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.013 ms/frame|0.25 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.012 ms/frame|0.25 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.012 ms/frame|0.08 calls/frame|ISHotbar update 318x82 d0 vis=true
ZEDQA pnow UIE|hud|0.012 ms/frame|3.84 calls/frame|ISTickBox update 23x23 d4 vis=true HELLO?
ZEDQA pnow UIE|hud|0.010 ms/frame|0.25 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ZeD_MMWindow update 400x300 d1 vis=true Project Zomboid
ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow UIE|hud|0.007 ms/frame|0.25 calls/frame|ISButton prerender 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.007 ms/frame|1.01 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=24.7|ISUIElement draw calls per frame=2.3|TM calls per frame=10.3
ZEDQA pnow CEN|hud|LEAN|23.4|ZeD_BeltHUD|drawRect 13.0, drawTextureScaledAspect 4.1, drawRectBorder 3.3, drawText 3.0
ZEDQA pnow CEN|hud|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|hud|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|hud|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|hud|TM|6.5|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.3|MeasureStringY
ZEDQA pnow CEN|hud|TM|3.6|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.342|p95=17.0|worst=22
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.90|sumPreRender=1.52
ZEDQA pnow PROF|pair_loot|0.840 ms/frame|0.51 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.298 ms/frame|1.02 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.153 ms/frame|0.51 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.148 ms/frame|0.51 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.068 ms/frame|1.02 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.028 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|0.51 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.02 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.51 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|1.02 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.51 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.51 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 27x278 d1
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=98.9|ISUIElement draw calls per frame=3.6|TM calls per frame=31.7
ZEDQA pnow CEN|pair_loot|LEAN|59.7|ZeD_Panel|drawRect 37.1, drawText 8.1, drawTextureScaled 7.9, drawTextureScaledAspect 5.8, drawRectBorder 0.8
ZEDQA pnow CEN|pair_loot|LEAN|23.4|ZeD_BeltHUD|drawRect 13.0, drawTextureScaledAspect 4.1, drawRectBorder 3.3, drawText 3.0
ZEDQA pnow CEN|pair_loot|LEAN|10.2|ZeD_Window|drawRect 7.4, drawRectBorder 1.5, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|pair_loot|LEAN|4.3|ZeD_WindowOverlay|drawRect 3.8, drawRectBorder 0.5
ZEDQA pnow CEN|pair_loot|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|pair_loot|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|pair_loot|UIE|1.3|ZeD_Panel|setStencilRect 1.3
ZEDQA pnow CEN|pair_loot|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|pair_loot|TM|21.5|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.3|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|9.9|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=8.612|p95=19.0|worst=28
ZEDQA pnow PROF|card|frames=600|frameMs=8.60|sumPreRender=2.13
ZEDQA pnow PROF|card|0.870 ms/frame|0.52 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.508 ms/frame|0.26 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.313 ms/frame|1.03 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.097 ms/frame|0.26 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.073 ms/frame|0.52 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.073 ms/frame|0.26 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.073 ms/frame|0.26 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.053 ms/frame|0.26 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.037 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.035 ms/frame|0.08 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.015 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.007 ms/frame|0.26 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|card|0.007 ms/frame|0.26 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.007 ms/frame|0.52 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=145.0|ISUIElement draw calls per frame=4.1|TM calls per frame=39.6
ZEDQA pnow CEN|card|LEAN|60.5|ZeD_Panel|drawRect 37.9, drawTextureScaled 7.9, drawText 7.9, drawTextureScaledAspect 6.1, drawRectBorder 0.8
ZEDQA pnow CEN|card|LEAN|44.4|ZeD_ItemCard|drawRect 34.0, drawText 8.4, drawTextureScaledAspect 1.0, drawRectBorder 0.8, drawTextureScaled 0.3
ZEDQA pnow CEN|card|LEAN|23.4|ZeD_BeltHUD|drawRect 13.0, drawTextureScaledAspect 4.1, drawRectBorder 3.3, drawText 3.0
ZEDQA pnow CEN|card|LEAN|10.9|ZeD_Window|drawRect 8.1, drawRectBorder 1.5, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|card|LEAN|4.6|ZeD_WindowOverlay|drawRect 3.8, drawRectBorder 0.5, drawText 0.3
ZEDQA pnow CEN|card|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|card|UIE|1.5|ZeD_Panel|setStencilRect 1.5
ZEDQA pnow CEN|card|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|card|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|card|UIE|0.3|ZeD_ItemCard|setStencilRect 0.3
ZEDQA pnow CEN|card|TM|29.1|MeasureStringX
ZEDQA pnow CEN|card|TM|0.3|MeasureStringY
ZEDQA pnow CEN|card|TM|10.2|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=8.462|p95=19.0|worst=26
ZEDQA pnow PROF|maps|frames=600|frameMs=8.41|sumPreRender=1.94
ZEDQA pnow PROF|maps|0.833 ms/frame|0.51 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.303 ms/frame|1.01 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.288 ms/frame|0.25 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.193 ms/frame|0.25 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.083 ms/frame|0.25 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.070 ms/frame|0.25 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.062 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.053 ms/frame|0.76 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.040 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.005 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.003 ms/frame|0.51 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.003 ms/frame|0.51 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|maps|0.002 ms/frame|0.76 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=143.9|ISUIElement draw calls per frame=7.9|TM calls per frame=36.0
ZEDQA pnow CEN|maps|LEAN|104.5|ZeD_Panel|drawRect 78.8, drawText 9.4, drawTextureScaled 7.9, drawTextureScaledAspect 7.6, drawRectBorder 0.8
ZEDQA pnow CEN|maps|LEAN|23.4|ZeD_BeltHUD|drawRect 13.0, drawTextureScaledAspect 4.1, drawRectBorder 3.3, drawText 3.0
ZEDQA pnow CEN|maps|LEAN|10.4|ZeD_Window|drawRect 7.6, drawRectBorder 1.5, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|maps|LEAN|4.3|ZeD_WindowOverlay|drawRect 3.8, drawRectBorder 0.5
ZEDQA pnow CEN|maps|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|maps|UIE|4.1|ZeD_WorldMap|drawRect 2.5, drawText 0.8, drawRectBorder 0.5, setStencilRect 0.3
ZEDQA pnow CEN|maps|UIE|1.5|ZeD_Panel|setStencilRect 1.5
ZEDQA pnow CEN|maps|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|maps|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|maps|TM|23.8|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.3|MeasureStringY
ZEDQA pnow CEN|maps|TM|11.9|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.398|p95=18.0|worst=28
ZEDQA pnow PROF|craft|frames=600|frameMs=8.43|sumPreRender=1.73
ZEDQA pnow PROF|craft|0.778 ms/frame|0.51 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.295 ms/frame|1.01 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.295 ms/frame|0.25 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.092 ms/frame|0.25 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.072 ms/frame|0.25 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.070 ms/frame|0.76 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.060 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.035 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.030 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.013 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 172x21 d3
ZEDQA pnow PROF|craft|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.005 ms/frame|0.25 calls/frame|ZeD_SearchField prerender 190x20 d2
ZEDQA pnow PROF|craft|0.005 ms/frame|0.25 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|craft|0.003 ms/frame|0.51 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=113.2|ISUIElement draw calls per frame=4.4|TM calls per frame=36.8
ZEDQA pnow CEN|craft|LEAN|68.5|ZeD_Panel|drawRect 43.7, drawText 10.1, drawTextureScaled 8.0, drawTextureScaledAspect 5.9, drawRectBorder 0.8
ZEDQA pnow CEN|craft|LEAN|23.8|ZeD_BeltHUD|drawRect 13.2, drawTextureScaledAspect 4.1, drawRectBorder 3.4, drawText 3.1
ZEDQA pnow CEN|craft|LEAN|11.4|ZeD_Window|drawRect 8.5, drawRectBorder 1.6, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|craft|LEAN|4.4|ZeD_WindowOverlay|drawRect 3.9, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|3.9|ZeD_SearchField|drawRect 3.6, drawRectBorder 0.3
ZEDQA pnow CEN|craft|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|craft|UIE|1.8|ZeD_Panel|setStencilRect 1.8
ZEDQA pnow CEN|craft|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|craft|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|craft|UIE|0.3|ISTextEntryBox|drawText 0.3
ZEDQA pnow CEN|craft|TM|24.7|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.3|MeasureStringY
ZEDQA pnow CEN|craft|TM|11.9|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=8.403|p95=19.0|worst=26
ZEDQA pnow PROF|health|frames=600|frameMs=8.38|sumPreRender=2.04
ZEDQA pnow PROF|health|0.765 ms/frame|0.50 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|0.632 ms/frame|0.25 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.285 ms/frame|1.01 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.105 ms/frame|0.25 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.077 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.070 ms/frame|0.25 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.050 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.050 ms/frame|0.76 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.030 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.003 ms/frame|0.50 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.50 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.25 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.002 ms/frame|0.33 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=130.1|ISUIElement draw calls per frame=4.1|TM calls per frame=60.4
ZEDQA pnow CEN|health|LEAN|90.7|ZeD_Panel|drawRect 57.2, drawText 17.3, drawTextureScaled 8.9, drawTextureScaledAspect 5.8, drawRectBorder 1.5
ZEDQA pnow CEN|health|LEAN|23.4|ZeD_BeltHUD|drawRect 13.0, drawTextureScaledAspect 4.1, drawRectBorder 3.3, drawText 3.0
ZEDQA pnow CEN|health|LEAN|10.4|ZeD_Window|drawRect 7.6, drawRectBorder 1.5, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|health|LEAN|4.3|ZeD_WindowOverlay|drawRect 3.8, drawRectBorder 0.5
ZEDQA pnow CEN|health|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|health|UIE|1.8|ZeD_Panel|setStencilRect 1.8
ZEDQA pnow CEN|health|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|health|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|health|TM|28.1|MeasureStringX
ZEDQA pnow CEN|health|TM|0.3|MeasureStringY
ZEDQA pnow CEN|health|TM|32.0|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=8.487|p95=20.0|worst=27
ZEDQA pnow PROF|skills|frames=600|frameMs=8.41|sumPreRender=2.07
ZEDQA pnow PROF|skills|0.777 ms/frame|0.50 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|0.617 ms/frame|0.25 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.253 ms/frame|1.01 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.127 ms/frame|0.25 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.073 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.068 ms/frame|0.25 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.042 ms/frame|0.76 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.038 ms/frame|0.25 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.018 ms/frame|0.25 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.015 ms/frame|0.25 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.015 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|skills|0.013 ms/frame|0.25 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.007 ms/frame|0.25 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=143.8|ISUIElement draw calls per frame=4.5|TM calls per frame=51.9
ZEDQA pnow CEN|skills|LEAN|99.2|ZeD_Panel|drawRect 62.2, drawText 21.0, drawTextureScaled 8.1, drawTextureScaledAspect 6.0, drawRectBorder 1.8
ZEDQA pnow CEN|skills|LEAN|24.2|ZeD_BeltHUD|drawRect 13.4, drawTextureScaledAspect 4.2, drawRectBorder 3.4, drawText 3.2
ZEDQA pnow CEN|skills|LEAN|10.8|ZeD_Window|drawRect 7.9, drawRectBorder 1.6, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|skills|LEAN|4.5|ZeD_WindowOverlay|drawRect 3.9, drawRectBorder 0.5
ZEDQA pnow CEN|skills|LEAN|3.9|ZeD_TabFindField|drawRect 3.7, drawRectBorder 0.3
ZEDQA pnow CEN|skills|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|skills|UIE|1.8|ZeD_Panel|setStencilRect 1.8
ZEDQA pnow CEN|skills|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|skills|UIE|1.0|WaterMarkUI|drawTextRight 1.0
ZEDQA pnow CEN|skills|UIE|0.3|ISTextEntryBox|drawText 0.3
ZEDQA pnow CEN|skills|TM|33.0|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.3|MeasureStringY
ZEDQA pnow CEN|skills|TM|18.6|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=8.893|p95=22.0|worst=28
ZEDQA pnow PROF|equip|frames=600|frameMs=9.42|sumPreRender=2.78
ZEDQA pnow PROF|equip|1.197 ms/frame|0.27 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|0.802 ms/frame|0.54 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.328 ms/frame|1.07 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.103 ms/frame|0.27 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.080 ms/frame|0.27 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.062 ms/frame|0.80 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.058 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.057 ms/frame|0.27 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.030 ms/frame|0.27 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|equip|0.022 ms/frame|0.27 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.012 ms/frame|0.27 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.010 ms/frame|0.27 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=193.1|ISUIElement draw calls per frame=9.1|TM calls per frame=62.6
ZEDQA pnow CEN|equip|LEAN|147.5|ZeD_Panel|drawRect 91.2, drawText 33.9, drawTextureScaledAspect 11.5, drawTextureScaled 9.3, drawRectBorder 1.6
ZEDQA pnow CEN|equip|LEAN|24.5|ZeD_BeltHUD|drawRect 13.6, drawTextureScaledAspect 4.3, drawRectBorder 3.5, drawText 3.2
ZEDQA pnow CEN|equip|LEAN|11.2|ZeD_Window|drawRect 8.3, drawRectBorder 1.6, drawText 0.8, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|equip|LEAN|4.5|ZeD_WindowOverlay|drawRect 4.0, drawRectBorder 0.5
ZEDQA pnow CEN|equip|LEAN|4.0|ZeD_TabFindField|drawRect 3.7, drawRectBorder 0.3
ZEDQA pnow CEN|equip|LEAN|1.3|ZeD_ErrorNotice|drawRect 0.8, drawRectBorder 0.3, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|equip|UIE|6.4|ZeD_Panel|drawTextureScaledUniform 4.5, setStencilRect 1.9
ZEDQA pnow CEN|equip|UIE|1.3|ISButton|drawTexture 0.3, drawTextureScaledAspect 0.3, drawRect 0.3, drawRectBorder 0.3, drawText 0.3
ZEDQA pnow CEN|equip|UIE|1.1|WaterMarkUI|drawTextRight 1.1
ZEDQA pnow CEN|equip|UIE|0.3|ISTextEntryBox|drawText 0.3
ZEDQA pnow CEN|equip|TM|33.5|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.3|MeasureStringY
ZEDQA pnow CEN|equip|TM|28.8|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 23 s

- go 10004 at 14:34:21

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.48ms/tick max=17ms
ZEDQA perf char equip avg=8.59ms/tick max=20ms
ZEDQA perf char health avg=8.33ms/tick max=16ms
ZEDQA perf char thermal avg=8.43ms/tick max=21ms
ZEDQA perf char identity avg=8.37ms/tick max=20ms
ZEDQA perf char journal avg=8.35ms/tick max=16ms
ZEDQA perf char skills avg=8.33ms/tick max=16ms
ZEDQA perf world craft avg=8.43ms/tick max=22ms
ZEDQA perf world build avg=8.38ms/tick max=18ms
ZEDQA perf world maps avg=8.34ms/tick max=16ms
ZEDQA perf world forage avg=8.33ms/tick max=17ms
ZEDQA perf world animals avg=8.38ms/tick max=18ms
ZEDQA perf world loot avg=8.33ms/tick max=16ms
ZEDQA perf world craft build: 3 elements, 0.00 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 81 s

- go 10005 at 14:34:48

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|1.77 us per call
ZEDQA pmic MIC|rect java|0.56 us per call
ZEDQA pmic MIC|rect java cached|0.48 us per call
ZEDQA pmic MIC|text wrapper|7.65 us per call
ZEDQA pmic MIC|text java|0.88 us per call
ZEDQA pmic MIC|tex aspect wrapper|3.06 us per call
ZEDQA pmic MIC|tex aspect java|0.79 us per call
ZEDQA pmic MIC|measure TM|1.83 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|3.17 us per call
ZEDQA pmic MIC|text lean, 16 letters|3.73 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.48 us per call
ZEDQA pmic MIC|Text.zoomOf|1.17 us per call
ZEDQA pmic MIC|Text.scriptSwap|1.73 us per call
ZEDQA pmic MIC|Text.width|7.33 us per call
ZEDQA pmic MIC|T.px|0.31 us per call
ZEDQA pmic MIC|ZeD.tr|2.40 us per call
ZEDQA pmic MIC|Safe.on|0.48 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|0.96 us per call
ZEDQA pmic MIC|pcall of a new closure|0.38 us per call
ZEDQA pmic MIC|empty loop|0.02 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 27 s

- go 10006 at 14:36:12

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1357 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|2.590 ms/frame|4.4 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|1.097 ms/frame|0.5 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|0.387 ms/frame|0.3 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.267 ms/frame|0.5 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.218 ms/frame|1.8 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.212 ms/frame|0.5 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.212 ms/frame|0.5 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.150 ms/frame|3.6 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.145 ms/frame|125.4 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.138 ms/frame|0.5 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.138 ms/frame|0.5 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.112 ms/frame|1.8 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.108 ms/frame|0.5 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.107 ms/frame|3.6 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.105 ms/frame|55.8 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.088 ms/frame|0.5 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.073 ms/frame|2.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.067 ms/frame|1.6 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.063 ms/frame|21.9 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.062 ms/frame|0.5 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.060 ms/frame|0.9 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.058 ms/frame|2.6 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.058 ms/frame|11.4 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.055 ms/frame|0.5 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|pair_loot|0.053 ms/frame|10.9 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.052 ms/frame|1.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.052 ms/frame|21.4 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.052 ms/frame|0.3 calls/frame|A.drawFillBar
ZEDQA pfn FPROF|pair_loot|0.050 ms/frame|4.1 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|24.3 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|0.5 calls/frame|IR.headFit
ZEDQA pfn FPROF|pair_loot|0.042 ms/frame|0.3 calls/frame|A.drawSegFill
ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|0.4 calls/frame|Window._autoCollapse
ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|3.6 calls/frame|TP.colorSet
ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|13.4 calls/frame|Panel.addHitZone
ZEDQA pfn FPROF|pair_loot|0.038 ms/frame|8.5 calls/frame|ZeD.tr
ZEDQA pfn FPROF|pair_loot|0.037 ms/frame|2.1 calls/frame|M.buttonW
ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|0.5 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.035 ms/frame|0.3 calls/frame|A.drawSegBar
ZEDQA pfn FPROF|pair_loot|0.033 ms/frame|1.5 calls/frame|BeltHUD.wanted
ZEDQA pfn FCALLS|pair_loot|125.4 calls/frame|0.145 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|55.8 calls/frame|0.105 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|24.3 calls/frame|0.042 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|21.9 calls/frame|0.063 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|21.4 calls/frame|0.052 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|16.3 calls/frame|0.027 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|13.7 calls/frame|0.003 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|13.4 calls/frame|0.038 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|12.5 calls/frame|0.010 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|11.4 calls/frame|0.058 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|11.1 calls/frame|0.020 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|10.9 calls/frame|0.053 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|10.3 calls/frame|0.023 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|10.1 calls/frame|0.017 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|8.5 calls/frame|0.038 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|8.0 calls/frame|0.013 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|7.3 calls/frame|0.012 ms/frame|Det.getMode
ZEDQA pfn FCALLS|pair_loot|7.0 calls/frame|0.020 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|5.7 calls/frame|0.010 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|5.4 calls/frame|0.007 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|5.4 calls/frame|0.008 ms/frame|A.lineJo
ZEDQA pfn FCALLS|pair_loot|5.2 calls/frame|0.002 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|5.1 calls/frame|0.015 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FCALLS|pair_loot|4.9 calls/frame|0.005 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|4.6 calls/frame|0.012 ms/frame|Text.measureEpoch
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|3.020 ms/frame|5.0 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|1.222 ms/frame|0.6 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|0.625 ms/frame|0.3 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|0.462 ms/frame|0.3 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.273 ms/frame|0.6 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.272 ms/frame|0.6 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.238 ms/frame|2.1 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.205 ms/frame|187.7 calls/frame|T.px
ZEDQA pfn FPROF|card|0.197 ms/frame|0.6 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.188 ms/frame|0.6 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.173 ms/frame|64.6 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.158 ms/frame|4.1 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.152 ms/frame|0.6 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.148 ms/frame|2.7 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.137 ms/frame|4.1 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.125 ms/frame|0.6 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.122 ms/frame|0.6 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.113 ms/frame|3.5 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.110 ms/frame|4.1 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.107 ms/frame|1.5 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.105 ms/frame|4.4 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.097 ms/frame|0.3 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.097 ms/frame|35.0 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.087 ms/frame|0.3 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.073 ms/frame|12.7 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.067 ms/frame|1.8 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.063 ms/frame|11.6 calls/frame|Safe.on
ZEDQA pfn FPROF|card|0.063 ms/frame|10.9 calls/frame|ItemCard.drawText
ZEDQA pfn FPROF|card|0.063 ms/frame|6.2 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.062 ms/frame|6.5 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.060 ms/frame|1.1 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|card|0.058 ms/frame|24.7 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|card|0.058 ms/frame|16.7 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.057 ms/frame|0.6 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.055 ms/frame|22.7 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.048 ms/frame|1.6 calls/frame|BeltHUD.wanted
ZEDQA pfn FPROF|card|0.047 ms/frame|5.9 calls/frame|A.truncateText
ZEDQA pfn FPROF|card|0.045 ms/frame|11.8 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|card|0.045 ms/frame|1.2 calls/frame|A.drawScrollArrow
ZEDQA pfn FPROF|card|0.043 ms/frame|0.6 calls/frame|Surface.drawBody
ZEDQA pfn FCALLS|card|187.7 calls/frame|0.205 ms/frame|T.px
ZEDQA pfn FCALLS|card|64.6 calls/frame|0.173 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|35.0 calls/frame|0.097 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|25.4 calls/frame|0.042 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|24.7 calls/frame|0.058 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|22.7 calls/frame|0.055 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|18.6 calls/frame|0.040 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|16.7 calls/frame|0.058 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|15.6 calls/frame|0.010 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|15.3 calls/frame|0.025 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|13.0 calls/frame|0.010 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|12.7 calls/frame|0.073 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|12.7 calls/frame|0.013 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|card|12.1 calls/frame|0.022 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|11.8 calls/frame|0.045 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|11.6 calls/frame|0.063 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|10.9 calls/frame|0.063 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|9.7 calls/frame|0.012 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|9.4 calls/frame|0.017 ms/frame|T.line
ZEDQA pfn FCALLS|card|9.1 calls/frame|0.013 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|7.7 calls/frame|0.012 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|7.5 calls/frame|0.017 ms/frame|Det.getMode
ZEDQA pfn FCALLS|card|7.1 calls/frame|0.017 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|6.8 calls/frame|0.017 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|card|6.5 calls/frame|0.062 ms/frame|A.mouseIn
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|3.718 ms/frame|5.2 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|1.252 ms/frame|0.6 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|0.467 ms/frame|0.3 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.297 ms/frame|0.6 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.277 ms/frame|119.3 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.262 ms/frame|0.6 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.252 ms/frame|4.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.247 ms/frame|0.6 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.242 ms/frame|2.2 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.217 ms/frame|174.0 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.203 ms/frame|0.3 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.175 ms/frame|0.6 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.165 ms/frame|0.6 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.162 ms/frame|4.3 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.143 ms/frame|6.2 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.142 ms/frame|3.4 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.135 ms/frame|4.3 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.132 ms/frame|0.9 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.130 ms/frame|0.6 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.120 ms/frame|0.6 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.088 ms/frame|28.9 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.075 ms/frame|6.2 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.073 ms/frame|1.1 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.072 ms/frame|15.1 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.072 ms/frame|0.9 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.070 ms/frame|1.8 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.062 ms/frame|1.2 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.062 ms/frame|5.2 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.053 ms/frame|0.9 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|maps|0.053 ms/frame|0.6 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.052 ms/frame|15.0 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.052 ms/frame|14.5 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|maps|0.047 ms/frame|25.9 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.045 ms/frame|19.4 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.043 ms/frame|14.5 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|maps|0.043 ms/frame|4.3 calls/frame|TP.colorSet
ZEDQA pfn FPROF|maps|0.042 ms/frame|2.5 calls/frame|M.buttonW
ZEDQA pfn FPROF|maps|0.038 ms/frame|24.9 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|maps|0.038 ms/frame|0.5 calls/frame|Window._autoCollapse
ZEDQA pfn FPROF|maps|0.038 ms/frame|3.1 calls/frame|A.drawTextRight
ZEDQA pfn FCALLS|maps|174.0 calls/frame|0.217 ms/frame|T.px
ZEDQA pfn FCALLS|maps|119.3 calls/frame|0.277 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|28.9 calls/frame|0.088 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|25.9 calls/frame|0.047 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|24.9 calls/frame|0.038 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|19.4 calls/frame|0.045 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|16.3 calls/frame|0.012 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|16.0 calls/frame|0.038 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|15.1 calls/frame|0.072 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|15.0 calls/frame|0.052 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|14.5 calls/frame|0.052 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|14.5 calls/frame|0.043 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|13.4 calls/frame|0.028 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|12.7 calls/frame|0.018 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|maps|11.8 calls/frame|0.030 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|10.2 calls/frame|0.025 ms/frame|T.line
ZEDQA pfn FCALLS|maps|9.6 calls/frame|0.022 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|9.0 calls/frame|0.020 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|8.0 calls/frame|0.037 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|7.8 calls/frame|0.027 ms/frame|Det.getMode
ZEDQA pfn FCALLS|maps|7.7 calls/frame|0.008 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|7.4 calls/frame|0.008 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|7.4 calls/frame|0.008 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|6.8 calls/frame|0.023 ms/frame|A.lineJo
ZEDQA pfn FCALLS|maps|6.7 calls/frame|0.018 ms/frame|Focus.getFocusedWindow
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|3.307 ms/frame|4.7 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|1.203 ms/frame|0.6 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|0.393 ms/frame|0.3 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.288 ms/frame|0.6 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.280 ms/frame|0.3 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.275 ms/frame|0.6 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.215 ms/frame|0.6 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.202 ms/frame|1.9 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.187 ms/frame|0.6 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.173 ms/frame|69.4 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.148 ms/frame|0.6 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.143 ms/frame|0.3 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.138 ms/frame|0.6 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.133 ms/frame|149.5 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.132 ms/frame|0.6 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.130 ms/frame|3.9 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.127 ms/frame|1.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.125 ms/frame|3.3 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.097 ms/frame|3.9 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.095 ms/frame|3.3 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.085 ms/frame|1.4 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.085 ms/frame|26.5 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.083 ms/frame|0.8 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.080 ms/frame|0.3 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.070 ms/frame|1.0 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.067 ms/frame|0.6 calls/frame|CT.layout
ZEDQA pfn FPROF|craft|0.067 ms/frame|4.4 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.065 ms/frame|14.1 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.063 ms/frame|24.5 calls/frame|Safe.pieceOff
ZEDQA pfn FPROF|craft|0.057 ms/frame|11.2 calls/frame|Safe.on
ZEDQA pfn FPROF|craft|0.057 ms/frame|1.7 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.052 ms/frame|0.3 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.050 ms/frame|13.2 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.048 ms/frame|1.1 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.045 ms/frame|17.4 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|craft|0.043 ms/frame|11.1 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|craft|0.043 ms/frame|3.6 calls/frame|A.drawDividerH
ZEDQA pfn FPROF|craft|0.043 ms/frame|24.1 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.042 ms/frame|1.4 calls/frame|A.hStripes
ZEDQA pfn FPROF|craft|0.042 ms/frame|1.6 calls/frame|BeltHUD.wanted
ZEDQA pfn FCALLS|craft|149.5 calls/frame|0.133 ms/frame|T.px
ZEDQA pfn FCALLS|craft|69.4 calls/frame|0.173 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|26.5 calls/frame|0.085 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|24.5 calls/frame|0.063 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|24.1 calls/frame|0.043 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|17.4 calls/frame|0.045 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|14.7 calls/frame|0.018 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|14.4 calls/frame|0.025 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|14.1 calls/frame|0.065 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|13.2 calls/frame|0.050 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|12.7 calls/frame|0.030 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|12.6 calls/frame|0.017 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|craft|12.0 calls/frame|0.010 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|11.2 calls/frame|0.057 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|11.1 calls/frame|0.043 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|9.7 calls/frame|0.018 ms/frame|Craft.refreshRow
ZEDQA pfn FCALLS|craft|8.6 calls/frame|0.012 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|8.0 calls/frame|0.017 ms/frame|T.line
ZEDQA pfn FCALLS|craft|7.4 calls/frame|0.020 ms/frame|Det.getMode
ZEDQA pfn FCALLS|craft|6.6 calls/frame|0.013 ms/frame|A.lineJo
ZEDQA pfn FCALLS|craft|6.4 calls/frame|0.005 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|6.4 calls/frame|0.017 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|6.1 calls/frame|0.010 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|craft|5.9 calls/frame|0.013 ms/frame|Settings.lite
ZEDQA pfn FCALLS|craft|5.8 calls/frame|0.010 ms/frame|Surface.windowOf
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
