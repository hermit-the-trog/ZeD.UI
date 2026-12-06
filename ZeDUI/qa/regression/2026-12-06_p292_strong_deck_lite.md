# ZeD-UI regression - 2026-12-06 10:41 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:41:43 |
| Finished | 2026-12-06 10:45:37 (3 min 54 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.23 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\perf292_lite.txt (5 scripts) |
| Result | **5/5 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 10000 to 10006 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale Auto (1280x800 window), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=2 for the run (was fontSize=3)
- pzlaunchwin.ps1: launched windowed; clicked client centre (1929,1118) of 1280x800; pointer parked at (2565,1514)
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 10005, 10006)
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
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |  |  |
| 5 | perf_now.lua | pnow | PASS | 106 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 4 s

- go 10000 at 10:43:06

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

- go 10001 at 10:43:14

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 3 uiRenderFPS 20 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:43:18

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. zedqa_style_lite.lua (`ZEDQA stl`) - PASS, 1 s

- go 10003 at 10:43:23

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA stl Style Lite set true, lite() true
[ZeD.QA] run #4 ok=true
ZEDQA stl DONE
```

### 5. perf_now.lua (`ZEDQA pnow`) - PASS, 106 s

- go 10004 at 10:43:27

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #5 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.348|p95=12.0|worst=25
ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=828|sum=0.49 ms/frame
ZEDQA pnow UIE|hud|0.210 ms/frame|0.17 calls/frame|ZeD_BeltHUD prerender 522x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.025 ms/frame|0.17 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.022 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.018 ms/frame|0.17 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.018 ms/frame|0.17 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.015 ms/frame|0.17 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.012 ms/frame|9.56 calls/frame|ISComboBox update 195x23 d4 vis=true
ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ZeD_MMWindow update 400x300 d1 vis=true Project Zomboid
ZEDQA pnow UIE|hud|0.008 ms/frame|0.34 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.007 ms/frame|0.17 calls/frame|WaterMarkUI prerender 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ZeD_MMSandboxIG update 400x300 d1 vis=false Project Zomboid
ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ISInventoryPane update 395x213 d1 vis=true
ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|ISHotbar update 318x82 d0 vis=true
ZEDQA pnow UIE|hud|0.005 ms/frame|0.08 calls/frame|MainScreen update 1280x800 d0 vis=false
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=15.0|ISUIElement draw calls per frame=1.5|TM calls per frame=7.0
ZEDQA pnow CEN|hud|LEAN|14.2|ZeD_BeltHUD|drawRect 7.3, drawTextureScaledAspect 2.6, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|hud|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|hud|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|hud|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|hud|TM|4.4|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.2|MeasureStringY
ZEDQA pnow CEN|hud|TM|2.4|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.408|p95=18.0|worst=29
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.35|sumPreRender=1.03
ZEDQA pnow PROF|pair_loot|0.543 ms/frame|0.33 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.207 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.120 ms/frame|0.33 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.092 ms/frame|0.33 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.050 ms/frame|0.67 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.023 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.015 ms/frame|0.33 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.33 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.67 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.33 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.17 calls/frame|ISPanel update 276x315 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.17 calls/frame|ZeD_Panel update 222x278 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=93.6|ISUIElement draw calls per frame=2.4|TM calls per frame=22.4
ZEDQA pnow CEN|pair_loot|LEAN|51.4|ZeD_Panel|drawRect 36.2, drawText 5.5, drawTextureScaled 5.3, drawTextureScaledAspect 3.9, drawRectBorder 0.5
ZEDQA pnow CEN|pair_loot|LEAN|16.1|ZeD_Window|drawRect 14.2, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|pair_loot|LEAN|14.2|ZeD_BeltHUD|drawRect 7.3, drawTextureScaledAspect 2.6, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|pair_loot|LEAN|11.1|ZeD_WindowOverlay|drawRect 10.8, drawRectBorder 0.3
ZEDQA pnow CEN|pair_loot|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|pair_loot|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|pair_loot|UIE|0.9|ZeD_Panel|setStencilRect 0.9
ZEDQA pnow CEN|pair_loot|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|pair_loot|TM|15.5|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.2|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|6.7|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=8.625|p95=20.0|worst=27
ZEDQA pnow PROF|card|frames=600|frameMs=8.41|sumPreRender=1.29
ZEDQA pnow PROF|card|0.593 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.243 ms/frame|0.17 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.165 ms/frame|0.67 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.060 ms/frame|0.17 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.053 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.053 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.037 ms/frame|0.34 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.035 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.032 ms/frame|0.34 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.020 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.007 ms/frame|0.17 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.007 ms/frame|0.17 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|card|0.003 ms/frame|0.34 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=118.1|ISUIElement draw calls per frame=2.9|TM calls per frame=29.0
ZEDQA pnow CEN|card|LEAN|54.5|ZeD_Panel|drawRect 38.5, drawTextureScaled 5.6, drawText 5.6, drawTextureScaledAspect 4.3, drawRectBorder 0.5
ZEDQA pnow CEN|card|LEAN|18.6|ZeD_ItemCard|drawRect 12.2, drawText 5.9, drawRectBorder 0.5
ZEDQA pnow CEN|card|LEAN|17.4|ZeD_Window|drawRect 15.4, drawRectBorder 1.1, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|card|LEAN|14.9|ZeD_BeltHUD|drawRect 7.7, drawTextureScaledAspect 2.7, drawRectBorder 2.3, drawText 2.2
ZEDQA pnow CEN|card|LEAN|11.8|ZeD_WindowOverlay|drawRect 11.3, drawRectBorder 0.4, drawText 0.2
ZEDQA pnow CEN|card|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|card|UIE|1.1|ZeD_Panel|setStencilRect 1.1
ZEDQA pnow CEN|card|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|card|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|card|UIE|0.2|ZeD_ItemCard|setStencilRect 0.2
ZEDQA pnow CEN|card|TM|21.7|MeasureStringX
ZEDQA pnow CEN|card|TM|0.2|MeasureStringY
ZEDQA pnow CEN|card|TM|7.2|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=8.592|p95=20.0|worst=31
ZEDQA pnow PROF|maps|frames=600|frameMs=8.48|sumPreRender=1.40
ZEDQA pnow PROF|maps|0.607 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.235 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.190 ms/frame|0.68 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.123 ms/frame|0.17 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.068 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.060 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.053 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.030 ms/frame|0.51 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.027 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.012 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.003 ms/frame|0.24 calls/frame|ZeD_Panel update 0x278 d1
ZEDQA pnow PROF|maps|0.003 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.002 ms/frame|0.34 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=133.1|ISUIElement draw calls per frame=5.3|TM calls per frame=25.3
ZEDQA pnow CEN|maps|LEAN|90.7|ZeD_Panel|drawRect 73.5, drawText 6.3, drawTextureScaled 5.3, drawTextureScaledAspect 5.1, drawRectBorder 0.5
ZEDQA pnow CEN|maps|LEAN|16.2|ZeD_Window|drawRect 14.4, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.3
ZEDQA pnow CEN|maps|LEAN|14.2|ZeD_BeltHUD|drawRect 7.3, drawTextureScaledAspect 2.6, drawRectBorder 2.2, drawText 2.0
ZEDQA pnow CEN|maps|LEAN|11.1|ZeD_WindowOverlay|drawRect 10.8, drawRectBorder 0.3
ZEDQA pnow CEN|maps|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|maps|UIE|2.7|ZeD_WorldMap|drawRect 1.7, drawText 0.5, drawRectBorder 0.3, setStencilRect 0.2
ZEDQA pnow CEN|maps|UIE|1.0|ZeD_Panel|setStencilRect 1.0
ZEDQA pnow CEN|maps|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|maps|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|maps|TM|17.1|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.2|MeasureStringY
ZEDQA pnow CEN|maps|TM|8.0|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.503|p95=19.0|worst=30
ZEDQA pnow PROF|craft|frames=600|frameMs=8.66|sumPreRender=1.45
ZEDQA pnow PROF|craft|0.652 ms/frame|0.35 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.303 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.192 ms/frame|0.69 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.073 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.070 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.062 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.042 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.023 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.017 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 172x21 d3
ZEDQA pnow PROF|craft|0.010 ms/frame|0.17 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.003 ms/frame|0.17 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|craft|0.003 ms/frame|0.26 calls/frame|ZeD_Panel update 0x278 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=108.0|ISUIElement draw calls per frame=3.0|TM calls per frame=26.7
ZEDQA pnow CEN|craft|LEAN|60.4|ZeD_Panel|drawRect 43.2, drawText 7.0, drawTextureScaled 5.6, drawTextureScaledAspect 4.1, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|17.6|ZeD_Window|drawRect 15.6, drawRectBorder 1.1, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|craft|LEAN|14.9|ZeD_BeltHUD|drawRect 7.7, drawTextureScaledAspect 2.7, drawRectBorder 2.3, drawText 2.2
ZEDQA pnow CEN|craft|LEAN|11.6|ZeD_WindowOverlay|drawRect 11.3, drawRectBorder 0.4
ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_SearchField|drawRect 2.5, drawRectBorder 0.2
ZEDQA pnow CEN|craft|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|craft|UIE|1.3|ZeD_Panel|setStencilRect 1.3
ZEDQA pnow CEN|craft|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|craft|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|craft|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|craft|TM|18.3|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.2|MeasureStringY
ZEDQA pnow CEN|craft|TM|8.2|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=8.438|p95=20.0|worst=27
ZEDQA pnow PROF|health|frames=600|frameMs=8.52|sumPreRender=1.51
ZEDQA pnow PROF|health|0.652 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|0.475 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.160 ms/frame|0.68 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.055 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.052 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.050 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.033 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.030 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.017 ms/frame|0.51 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.015 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.003 ms/frame|0.17 calls/frame|ZeD_Panel render 360x278 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.68 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|health|0.003 ms/frame|0.34 calls/frame|ISPanel prerender 276x315 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=123.3|ISUIElement draw calls per frame=2.9|TM calls per frame=43.7
ZEDQA pnow CEN|health|LEAN|78.8|ZeD_Panel|drawRect 55.2, drawText 12.2, drawTextureScaled 6.3, drawTextureScaledAspect 4.1, drawRectBorder 1.1
ZEDQA pnow CEN|health|LEAN|17.0|ZeD_Window|drawRect 15.0, drawRectBorder 1.1, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|health|LEAN|14.9|ZeD_BeltHUD|drawRect 7.7, drawTextureScaledAspect 2.7, drawRectBorder 2.3, drawText 2.2
ZEDQA pnow CEN|health|LEAN|11.6|ZeD_WindowOverlay|drawRect 11.3, drawRectBorder 0.4
ZEDQA pnow CEN|health|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|health|UIE|1.3|ZeD_Panel|setStencilRect 1.3
ZEDQA pnow CEN|health|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|health|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|health|TM|21.0|MeasureStringX
ZEDQA pnow CEN|health|TM|0.2|MeasureStringY
ZEDQA pnow CEN|health|TM|22.6|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=8.752|p95=21.0|worst=31
ZEDQA pnow PROF|skills|frames=600|frameMs=8.60|sumPreRender=1.59
ZEDQA pnow PROF|skills|0.660 ms/frame|0.34 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|0.468 ms/frame|0.17 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.183 ms/frame|0.69 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.058 ms/frame|0.17 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.055 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.048 ms/frame|0.17 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.042 ms/frame|0.17 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.032 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.023 ms/frame|0.52 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|skills|0.017 ms/frame|0.17 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.015 ms/frame|0.17 calls/frame|ISTextEntryBox prerender 132x21 d3
ZEDQA pnow PROF|skills|0.007 ms/frame|0.34 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|skills|0.005 ms/frame|0.17 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=123.7|ISUIElement draw calls per frame=3.0|TM calls per frame=35.7
ZEDQA pnow CEN|skills|LEAN|77.7|ZeD_Panel|drawRect 53.0, drawText 14.0, drawTextureScaled 5.4, drawTextureScaledAspect 4.0, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|16.6|ZeD_Window|drawRect 14.7, drawRectBorder 1.0, drawText 0.5, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|skills|LEAN|14.5|ZeD_BeltHUD|drawRect 7.5, drawTextureScaledAspect 2.6, drawRectBorder 2.3, drawText 2.1
ZEDQA pnow CEN|skills|LEAN|11.4|ZeD_WindowOverlay|drawRect 11.0, drawRectBorder 0.4
ZEDQA pnow CEN|skills|LEAN|2.6|ZeD_TabFindField|drawRect 2.4, drawRectBorder 0.2
ZEDQA pnow CEN|skills|LEAN|0.9|ZeD_ErrorNotice|drawRect 0.5, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|skills|UIE|1.2|ZeD_Panel|setStencilRect 1.2
ZEDQA pnow CEN|skills|UIE|0.9|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|skills|UIE|0.7|WaterMarkUI|drawTextRight 0.7
ZEDQA pnow CEN|skills|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|skills|TM|23.1|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.2|MeasureStringY
ZEDQA pnow CEN|skills|TM|12.4|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=9.052|p95=23.0|worst=37
ZEDQA pnow PROF|equip|frames=600|frameMs=9.32|sumPreRender=2.13
ZEDQA pnow PROF|equip|0.958 ms/frame|0.19 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|0.690 ms/frame|0.37 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.215 ms/frame|0.75 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.082 ms/frame|0.19 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.057 ms/frame|0.19 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.048 ms/frame|0.19 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.035 ms/frame|0.19 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.022 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.018 ms/frame|0.56 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.010 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.008 ms/frame|0.19 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.008 ms/frame|0.19 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|equip|0.005 ms/frame|0.19 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|equip|0.003 ms/frame|0.19 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=176.5|ISUIElement draw calls per frame=6.5|TM calls per frame=46.2
ZEDQA pnow CEN|equip|LEAN|125.9|ZeD_Panel|drawRect 85.5, drawText 24.3, drawTextureScaledAspect 8.2, drawTextureScaled 6.7, drawRectBorder 1.2
ZEDQA pnow CEN|equip|LEAN|18.4|ZeD_Window|drawRect 16.3, drawRectBorder 1.2, drawText 0.6, drawTextureScaledAspect 0.4
ZEDQA pnow CEN|equip|LEAN|15.9|ZeD_BeltHUD|drawRect 8.2, drawTextureScaledAspect 2.9, drawRectBorder 2.5, drawText 2.3
ZEDQA pnow CEN|equip|LEAN|12.5|ZeD_WindowOverlay|drawRect 12.1, drawRectBorder 0.4
ZEDQA pnow CEN|equip|LEAN|2.9|ZeD_TabFindField|drawRect 2.7, drawRectBorder 0.2
ZEDQA pnow CEN|equip|LEAN|1.0|ZeD_ErrorNotice|drawRect 0.6, drawRectBorder 0.2, drawTextureScaledAspect 0.2
ZEDQA pnow CEN|equip|UIE|4.6|ZeD_Panel|drawTextureScaledUniform 3.3, setStencilRect 1.3
ZEDQA pnow CEN|equip|UIE|1.0|ISButton|drawTexture 0.2, drawTextureScaledAspect 0.2, drawRect 0.2, drawRectBorder 0.2, drawText 0.2
ZEDQA pnow CEN|equip|UIE|0.8|WaterMarkUI|drawTextRight 0.8
ZEDQA pnow CEN|equip|UIE|0.2|ISTextEntryBox|drawText 0.2
ZEDQA pnow CEN|equip|TM|25.3|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.2|MeasureStringY
ZEDQA pnow CEN|equip|TM|20.7|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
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
