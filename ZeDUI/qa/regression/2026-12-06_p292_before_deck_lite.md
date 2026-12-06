# ZeD-UI regression - 2026-12-06 10:08 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:08:58 |
| Finished | 2026-12-06 10:12:59 (4 min 0 s) |
| Mode | windowed (1280x800 window) |
| Display | fontSize=2 fullScreen=false height=800 width=1280 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.22 |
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
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | perf292_probe.lua | p292 | PASS | 1 |  |  |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |  |  |
| 5 | perf_now.lua | pnow | PASS | 118 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 10:10:17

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

- go 10001 at 10:10:26

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel none uiRenderFPS 60 offscreen true version 1.0.22 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:10:30

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. zedqa_style_lite.lua (`ZEDQA stl`) - PASS, 1 s

- go 10003 at 10:10:34

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA stl Style Lite set true, lite() true
[ZeD.QA] run #4 ok=true
ZEDQA stl DONE
```

### 5. perf_now.lua (`ZEDQA pnow`) - PASS, 118 s

- go 10004 at 10:10:39

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #5 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=12.0|worst=16
ZEDQA pnow UIE|hud|frames=600|frameMs=8.33|top-level=27 elements=826|sum=0.98 ms/frame
ZEDQA pnow UIE|hud|0.448 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 522x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.092 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.068 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.040 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.037 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.032 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.028 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.027 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.020 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.020 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.018 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ISButton prerender 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ISHotbar update 318x82 d0 vis=true
ZEDQA pnow UIE|hud|0.008 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow UIE|hud|0.007 ms/frame|9.67 calls/frame|ISComboBox update 195x23 d4 vis=true
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=44.0|ISUIElement draw calls per frame=4.5|TM calls per frame=20.2
ZEDQA pnow CEN|hud|LEAN|41.5|ZeD_BeltHUD|drawRect 21.5, drawTextureScaledAspect 7.5, drawRectBorder 6.5, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|TM|12.7|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.0|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.652|p95=17.0|worst=21
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.82|sumPreRender=3.24
ZEDQA pnow PROF|pair_loot|1.842 ms/frame|1.06 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.538 ms/frame|2.12 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.343 ms/frame|1.06 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.253 ms/frame|1.06 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.193 ms/frame|2.12 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.038 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.023 ms/frame|1.06 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.017 ms/frame|1.06 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|1.06 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.007 ms/frame|1.06 calls/frame|ISPanel prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.005 ms/frame|2.12 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.005 ms/frame|2.12 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.09 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|0.43 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=294.5|ISUIElement draw calls per frame=7.5|TM calls per frame=70.0
ZEDQA pnow CEN|pair_loot|LEAN|161.8|ZeD_Panel|drawRect 114.0, drawText 17.2, drawTextureScaled 16.7, drawTextureScaledAspect 12.4, drawRectBorder 1.6
ZEDQA pnow CEN|pair_loot|LEAN|50.5|ZeD_Window|drawRect 44.6, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|pair_loot|LEAN|44.6|ZeD_BeltHUD|drawRect 23.1, drawTextureScaledAspect 8.1, drawRectBorder 7.0, drawText 6.4
ZEDQA pnow CEN|pair_loot|LEAN|34.9|ZeD_WindowOverlay|drawRect 33.9, drawRectBorder 1.1
ZEDQA pnow CEN|pair_loot|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.7|ZeD_Panel|setStencilRect 2.7
ZEDQA pnow CEN|pair_loot|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|pair_loot|TM|48.6|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|21.0|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=9.415|p95=17.0|worst=22
ZEDQA pnow PROF|card|frames=600|frameMs=9.34|sumPreRender=4.08
ZEDQA pnow PROF|card|1.800 ms/frame|1.12 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.645 ms/frame|0.56 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.640 ms/frame|2.25 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.227 ms/frame|0.56 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.170 ms/frame|0.56 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.152 ms/frame|1.12 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.150 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.145 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.083 ms/frame|1.12 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.030 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.028 ms/frame|0.09 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.028 ms/frame|0.56 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.007 ms/frame|1.12 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|card|0.007 ms/frame|0.56 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=357.0|ISUIElement draw calls per frame=8.7|TM calls per frame=87.4
ZEDQA pnow CEN|card|LEAN|164.7|ZeD_Panel|drawRect 116.5, drawTextureScaled 16.8, drawText 16.8, drawTextureScaledAspect 13.0, drawRectBorder 1.6
ZEDQA pnow CEN|card|LEAN|56.3|ZeD_ItemCard|drawRect 36.8, drawText 17.9, drawRectBorder 1.6
ZEDQA pnow CEN|card|LEAN|52.5|ZeD_Window|drawRect 46.6, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|card|LEAN|45.0|ZeD_BeltHUD|drawRect 23.3, drawTextureScaledAspect 8.1, drawRectBorder 7.0, drawText 6.5
ZEDQA pnow CEN|card|LEAN|35.8|ZeD_WindowOverlay|drawRect 34.1, drawRectBorder 1.1, drawText 0.5
ZEDQA pnow CEN|card|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|card|UIE|3.2|ZeD_Panel|setStencilRect 3.2
ZEDQA pnow CEN|card|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|card|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
ZEDQA pnow CEN|card|TM|65.2|MeasureStringX
ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
ZEDQA pnow CEN|card|TM|21.7|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=10.968|p95=20.0|worst=28
ZEDQA pnow PROF|maps|frames=600|frameMs=10.10|sumPreRender=4.87
ZEDQA pnow PROF|maps|1.948 ms/frame|1.21 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.775 ms/frame|0.61 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.663 ms/frame|2.43 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.663 ms/frame|0.61 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.222 ms/frame|0.61 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.143 ms/frame|0.61 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.142 ms/frame|0.61 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.130 ms/frame|0.61 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.125 ms/frame|1.82 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.022 ms/frame|0.10 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.015 ms/frame|1.21 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.015 ms/frame|0.61 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.010 ms/frame|0.61 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=558.3|ISUIElement draw calls per frame=22.2|TM calls per frame=105.6
ZEDQA pnow CEN|maps|LEAN|380.6|ZeD_Panel|drawRect 308.2, drawText 26.5, drawTextureScaled 22.2, drawTextureScaledAspect 21.5, drawRectBorder 2.2
ZEDQA pnow CEN|maps|LEAN|68.1|ZeD_Window|drawRect 60.2, drawRectBorder 4.3, drawText 2.2, drawTextureScaledAspect 1.4
ZEDQA pnow CEN|maps|LEAN|59.5|ZeD_BeltHUD|drawRect 30.8, drawTextureScaledAspect 10.8, drawRectBorder 9.3, drawText 8.6
ZEDQA pnow CEN|maps|LEAN|46.6|ZeD_WindowOverlay|drawRect 45.2, drawRectBorder 1.4
ZEDQA pnow CEN|maps|LEAN|3.6|ZeD_ErrorNotice|drawRect 2.2, drawRectBorder 0.7, drawTextureScaledAspect 0.7
ZEDQA pnow CEN|maps|UIE|11.5|ZeD_WorldMap|drawRect 7.2, drawText 2.2, drawRectBorder 1.4, setStencilRect 0.7
ZEDQA pnow CEN|maps|UIE|4.3|ZeD_Panel|setStencilRect 4.3
ZEDQA pnow CEN|maps|UIE|3.6|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
ZEDQA pnow CEN|maps|UIE|2.9|WaterMarkUI|drawTextRight 2.9
ZEDQA pnow CEN|maps|TM|71.2|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.7|MeasureStringY
ZEDQA pnow CEN|maps|TM|33.7|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.717|p95=19.0|worst=32
ZEDQA pnow PROF|craft|frames=600|frameMs=8.72|sumPreRender=3.48
ZEDQA pnow PROF|craft|1.677 ms/frame|1.05 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.608 ms/frame|2.09 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.425 ms/frame|0.52 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.208 ms/frame|0.52 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.143 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.120 ms/frame|0.52 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.103 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.072 ms/frame|1.57 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.043 ms/frame|0.52 calls/frame|ISTextEntryBox prerender 172x21 d3
ZEDQA pnow PROF|craft|0.020 ms/frame|0.52 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.017 ms/frame|0.52 calls/frame|ZeD_SearchField prerender 190x20 d2
ZEDQA pnow PROF|craft|0.012 ms/frame|1.05 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|craft|0.008 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=326.6|ISUIElement draw calls per frame=9.2|TM calls per frame=80.3
ZEDQA pnow CEN|craft|LEAN|182.5|ZeD_Panel|drawRect 130.5, drawText 21.1, drawTextureScaled 16.8, drawTextureScaledAspect 12.5, drawRectBorder 1.6
ZEDQA pnow CEN|craft|LEAN|53.1|ZeD_Window|drawRect 47.1, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|craft|LEAN|45.0|ZeD_BeltHUD|drawRect 23.3, drawTextureScaledAspect 8.1, drawRectBorder 7.0, drawText 6.5
ZEDQA pnow CEN|craft|LEAN|35.2|ZeD_WindowOverlay|drawRect 34.1, drawRectBorder 1.1
ZEDQA pnow CEN|craft|LEAN|8.1|ZeD_SearchField|drawRect 7.6, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|craft|UIE|3.8|ZeD_Panel|setStencilRect 3.8
ZEDQA pnow CEN|craft|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|craft|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
ZEDQA pnow CEN|craft|TM|54.9|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
ZEDQA pnow CEN|craft|TM|24.9|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=8.972|p95=17.0|worst=25
ZEDQA pnow PROF|health|frames=600|frameMs=8.82|sumPreRender=4.25
ZEDQA pnow PROF|health|1.642 ms/frame|1.06 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.353 ms/frame|0.53 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.547 ms/frame|2.12 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.203 ms/frame|0.53 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.140 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.140 ms/frame|0.53 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.128 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.050 ms/frame|1.59 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.018 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.017 ms/frame|0.53 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.017 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.010 ms/frame|1.06 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.007 ms/frame|0.53 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.003 ms/frame|2.12 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=392.7|ISUIElement draw calls per frame=9.1|TM calls per frame=138.9
ZEDQA pnow CEN|health|LEAN|251.2|ZeD_Panel|drawRect 175.8, drawText 38.8, drawTextureScaled 20.0, drawTextureScaledAspect 13.1, drawRectBorder 3.4
ZEDQA pnow CEN|health|LEAN|54.2|ZeD_Window|drawRect 48.0, drawRectBorder 3.4, drawText 1.7, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|health|LEAN|47.4|ZeD_BeltHUD|drawRect 24.5, drawTextureScaledAspect 8.6, drawRectBorder 7.4, drawText 6.8
ZEDQA pnow CEN|health|LEAN|37.1|ZeD_WindowOverlay|drawRect 36.0, drawRectBorder 1.1
ZEDQA pnow CEN|health|LEAN|2.9|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.0|ZeD_Panel|setStencilRect 4.0
ZEDQA pnow CEN|health|UIE|2.9|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.3|WaterMarkUI|drawTextRight 2.3
ZEDQA pnow CEN|health|TM|66.4|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|71.9|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=8.828|p95=17.0|worst=22
ZEDQA pnow PROF|skills|frames=600|frameMs=8.94|sumPreRender=4.33
ZEDQA pnow PROF|skills|1.627 ms/frame|1.07 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.310 ms/frame|0.54 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.512 ms/frame|2.15 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.190 ms/frame|0.54 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.167 ms/frame|0.54 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.147 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.140 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.097 ms/frame|1.61 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.038 ms/frame|0.54 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.025 ms/frame|0.54 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.023 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.023 ms/frame|0.54 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.020 ms/frame|0.54 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.017 ms/frame|1.07 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=406.5|ISUIElement draw calls per frame=9.8|TM calls per frame=116.9
ZEDQA pnow CEN|skills|LEAN|255.3|ZeD_Panel|drawRect 174.2, drawText 46.0, drawTextureScaled 17.8, drawTextureScaledAspect 13.2, drawRectBorder 4.0
ZEDQA pnow CEN|skills|LEAN|54.6|ZeD_Window|drawRect 48.3, drawRectBorder 3.4, drawText 1.7, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|skills|LEAN|47.7|ZeD_BeltHUD|drawRect 24.7, drawTextureScaledAspect 8.6, drawRectBorder 7.5, drawText 6.9
ZEDQA pnow CEN|skills|LEAN|37.4|ZeD_WindowOverlay|drawRect 36.2, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|8.6|ZeD_TabFindField|drawRect 8.0, drawRectBorder 0.6
ZEDQA pnow CEN|skills|LEAN|2.9|ZeD_ErrorNotice|drawRect 1.7, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|skills|UIE|4.0|ZeD_Panel|setStencilRect 4.0
ZEDQA pnow CEN|skills|UIE|2.9|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|skills|UIE|2.3|WaterMarkUI|drawTextRight 2.3
ZEDQA pnow CEN|skills|UIE|0.6|ISTextEntryBox|drawText 0.6
ZEDQA pnow CEN|skills|TM|75.5|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.6|MeasureStringY
ZEDQA pnow CEN|skills|TM|40.8|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=12.697|p95=19.0|worst=22
ZEDQA pnow PROF|equip|frames=600|frameMs=12.23|sumPreRender=7.73
ZEDQA pnow PROF|equip|3.508 ms/frame|0.74 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|2.338 ms/frame|1.47 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.773 ms/frame|2.94 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.267 ms/frame|0.74 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.233 ms/frame|0.74 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.195 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.178 ms/frame|0.74 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.095 ms/frame|2.20 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.050 ms/frame|0.74 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|equip|0.032 ms/frame|0.74 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.028 ms/frame|0.12 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.018 ms/frame|0.12 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.017 ms/frame|0.74 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.010 ms/frame|0.74 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=851.9|ISUIElement draw calls per frame=31.4|TM calls per frame=222.3
ZEDQA pnow CEN|equip|LEAN|607.7|ZeD_Panel|drawRect 412.6, drawText 117.5, drawTextureScaledAspect 39.8, drawTextureScaled 32.4, drawRectBorder 5.6
ZEDQA pnow CEN|equip|LEAN|88.8|ZeD_Window|drawRect 78.6, drawRectBorder 5.6, drawText 2.8, drawTextureScaledAspect 1.8
ZEDQA pnow CEN|equip|LEAN|76.8|ZeD_BeltHUD|drawRect 39.8, drawTextureScaledAspect 13.9, drawRectBorder 12.0, drawText 11.1
ZEDQA pnow CEN|equip|LEAN|60.1|ZeD_WindowOverlay|drawRect 58.3, drawRectBorder 1.8
ZEDQA pnow CEN|equip|LEAN|13.9|ZeD_TabFindField|drawRect 13.0, drawRectBorder 0.9
ZEDQA pnow CEN|equip|LEAN|4.6|ZeD_ErrorNotice|drawRect 2.8, drawRectBorder 0.9, drawTextureScaledAspect 0.9
ZEDQA pnow CEN|equip|UIE|22.2|ZeD_Panel|drawTextureScaledUniform 15.7, setStencilRect 6.5
ZEDQA pnow CEN|equip|UIE|4.6|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
ZEDQA pnow CEN|equip|UIE|3.7|WaterMarkUI|drawTextRight 3.7
ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
ZEDQA pnow CEN|equip|TM|121.5|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
ZEDQA pnow CEN|equip|TM|99.9|getFontHeight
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
