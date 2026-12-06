# ZeD-UI regression - 2026-12-06 10:19 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 10:19:27 |
| Finished | 2026-12-06 10:23:34 (4 min 7 s) |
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
| 1 | zedqa_prelude.lua | pre | PASS | 5 |  |  |
| 2 | perf292_probe.lua | p292 | PASS | 1 |  |  |
| 3 | zedqa_pin_windows.lua | pnw | PASS | 1 |  |  |
| 4 | zedqa_style_lite.lua | stl | PASS | 1 |  |  |
| 5 | perf_now.lua | pnow | PASS | 122 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 10:20:46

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

- go 10001 at 10:20:54

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 10:20:59

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. zedqa_style_lite.lua (`ZEDQA stl`) - PASS, 1 s

- go 10003 at 10:21:03

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA stl Style Lite set true, lite() true
[ZeD.QA] run #4 ok=true
ZEDQA stl DONE
```

### 5. perf_now.lua (`ZEDQA pnow`) - PASS, 122 s

- go 10004 at 10:21:07

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #5 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=13.0|worst=16
ZEDQA pnow UIE|hud|frames=600|frameMs=8.31|top-level=27 elements=828|sum=0.97 ms/frame
ZEDQA pnow UIE|hud|0.505 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 522x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.065 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.047 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.028 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.027 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.025 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.018 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.017 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.015 ms/frame|9.56 calls/frame|ISComboBox update 195x23 d4 vis=true
ZEDQA pnow UIE|hud|0.015 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|WaterMarkUI prerender 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.012 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 0x48 d0 vis=true Moodles
ZEDQA pnow UIE|hud|0.010 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.010 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Ground
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=44.0|ISUIElement draw calls per frame=4.5|TM calls per frame=20.2
ZEDQA pnow CEN|hud|LEAN|41.5|ZeD_BeltHUD|drawRect 21.5, drawTextureScaledAspect 7.5, drawRectBorder 6.5, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|TM|12.7|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.0|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.557|p95=16.0|worst=21
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.60|sumPreRender=3.22
ZEDQA pnow PROF|pair_loot|1.682 ms/frame|1.03 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.587 ms/frame|2.07 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.403 ms/frame|1.03 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.292 ms/frame|1.03 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.207 ms/frame|2.07 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.028 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.017 ms/frame|1.03 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.017 ms/frame|1.03 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.013 ms/frame|2.07 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.005 ms/frame|1.03 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.07 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.002 ms/frame|0.42 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.33 calls/frame|ZeD_Panel update 27x278 d1
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=301.4|ISUIElement draw calls per frame=7.7|TM calls per frame=71.7
ZEDQA pnow CEN|pair_loot|LEAN|165.6|ZeD_Panel|drawRect 116.6, drawText 17.6, drawTextureScaled 17.0, drawTextureScaledAspect 12.6, drawRectBorder 1.6
ZEDQA pnow CEN|pair_loot|LEAN|51.7|ZeD_Window|drawRect 45.6, drawRectBorder 3.3, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|pair_loot|LEAN|45.6|ZeD_BeltHUD|drawRect 23.6, drawTextureScaledAspect 8.2, drawRectBorder 7.2, drawText 6.6
ZEDQA pnow CEN|pair_loot|LEAN|35.8|ZeD_WindowOverlay|drawRect 34.6, drawRectBorder 1.1
ZEDQA pnow CEN|pair_loot|LEAN|2.8|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|pair_loot|UIE|2.8|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|pair_loot|UIE|2.8|ZeD_Panel|setStencilRect 2.8
ZEDQA pnow CEN|pair_loot|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|pair_loot|TM|49.7|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.6|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|21.4|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=9.282|p95=17.0|worst=21
ZEDQA pnow PROF|card|frames=600|frameMs=8.71|sumPreRender=3.64
ZEDQA pnow PROF|card|1.675 ms/frame|1.05 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|0.597 ms/frame|0.52 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.515 ms/frame|2.09 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.192 ms/frame|0.52 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.173 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.152 ms/frame|0.52 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.145 ms/frame|1.05 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.098 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.052 ms/frame|1.05 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.027 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.012 ms/frame|0.52 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.008 ms/frame|1.05 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|card|0.007 ms/frame|0.52 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow PROF|card|0.007 ms/frame|0.42 calls/frame|ZeD_SearchField update 150x20 d2
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=351.5|ISUIElement draw calls per frame=8.5|TM calls per frame=86.0
ZEDQA pnow CEN|card|LEAN|162.1|ZeD_Panel|drawRect 114.7, drawTextureScaled 16.5, drawText 16.5, drawTextureScaledAspect 12.8, drawRectBorder 1.6
ZEDQA pnow CEN|card|LEAN|55.5|ZeD_ItemCard|drawRect 36.3, drawText 17.6, drawRectBorder 1.6
ZEDQA pnow CEN|card|LEAN|51.7|ZeD_Window|drawRect 45.9, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|card|LEAN|44.3|ZeD_BeltHUD|drawRect 22.9, drawTextureScaledAspect 8.0, drawRectBorder 6.9, drawText 6.4
ZEDQA pnow CEN|card|LEAN|35.2|ZeD_WindowOverlay|drawRect 33.6, drawRectBorder 1.1, drawText 0.5
ZEDQA pnow CEN|card|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|card|UIE|3.2|ZeD_Panel|setStencilRect 3.2
ZEDQA pnow CEN|card|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|card|UIE|2.1|WaterMarkUI|drawTextRight 2.1
ZEDQA pnow CEN|card|UIE|0.5|ZeD_ItemCard|setStencilRect 0.5
ZEDQA pnow CEN|card|TM|64.2|MeasureStringX
ZEDQA pnow CEN|card|TM|0.5|MeasureStringY
ZEDQA pnow CEN|card|TM|21.3|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=10.077|p95=19.0|worst=24
ZEDQA pnow PROF|maps|frames=600|frameMs=9.49|sumPreRender=4.32
ZEDQA pnow PROF|maps|1.738 ms/frame|1.14 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.713 ms/frame|0.57 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.605 ms/frame|2.28 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.412 ms/frame|0.57 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.213 ms/frame|0.57 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.175 ms/frame|0.57 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.163 ms/frame|0.57 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.143 ms/frame|0.57 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.133 ms/frame|1.71 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.023 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.022 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.008 ms/frame|1.14 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.008 ms/frame|0.57 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|maps|0.005 ms/frame|0.57 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=509.6|ISUIElement draw calls per frame=20.3|TM calls per frame=96.4
ZEDQA pnow CEN|maps|LEAN|347.4|ZeD_Panel|drawRect 281.3, drawText 24.2, drawTextureScaled 20.3, drawTextureScaledAspect 19.6, drawRectBorder 2.0
ZEDQA pnow CEN|maps|LEAN|62.1|ZeD_Window|drawRect 55.0, drawRectBorder 3.9, drawText 2.0, drawTextureScaledAspect 1.3
ZEDQA pnow CEN|maps|LEAN|54.3|ZeD_BeltHUD|drawRect 28.1, drawTextureScaledAspect 9.8, drawRectBorder 8.5, drawText 7.8
ZEDQA pnow CEN|maps|LEAN|42.5|ZeD_WindowOverlay|drawRect 41.2, drawRectBorder 1.3
ZEDQA pnow CEN|maps|LEAN|3.3|ZeD_ErrorNotice|drawRect 2.0, drawRectBorder 0.7, drawTextureScaledAspect 0.7
ZEDQA pnow CEN|maps|UIE|10.5|ZeD_WorldMap|drawRect 6.5, drawText 2.0, drawRectBorder 1.3, setStencilRect 0.7
ZEDQA pnow CEN|maps|UIE|3.9|ZeD_Panel|setStencilRect 3.9
ZEDQA pnow CEN|maps|UIE|3.3|ISButton|drawTexture 0.7, drawTextureScaledAspect 0.7, drawRect 0.7, drawRectBorder 0.7, drawText 0.7
ZEDQA pnow CEN|maps|UIE|2.6|WaterMarkUI|drawTextRight 2.6
ZEDQA pnow CEN|maps|TM|65.0|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.7|MeasureStringY
ZEDQA pnow CEN|maps|TM|30.7|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=9.420|p95=18.0|worst=175
ZEDQA pnow PROF|craft|frames=600|frameMs=8.63|sumPreRender=3.35
ZEDQA pnow PROF|craft|1.592 ms/frame|1.04 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.522 ms/frame|2.07 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.457 ms/frame|0.52 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.175 ms/frame|0.52 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.158 ms/frame|0.52 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.153 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.120 ms/frame|0.52 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.068 ms/frame|1.56 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.030 ms/frame|0.52 calls/frame|ISTextEntryBox prerender 172x20 d3
ZEDQA pnow PROF|craft|0.023 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.017 ms/frame|0.52 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.015 ms/frame|0.52 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|craft|0.012 ms/frame|0.52 calls/frame|ZeD_SearchField prerender 190x20 d2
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
ZEDQA pnow FRAME|health|frames=600|avgMs=9.505|p95=18.0|worst=20
ZEDQA pnow PROF|health|frames=600|frameMs=9.24|sumPreRender=4.40
ZEDQA pnow PROF|health|1.800 ms/frame|1.11 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.313 ms/frame|0.56 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.533 ms/frame|2.22 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.208 ms/frame|0.56 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.183 ms/frame|0.56 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.123 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.110 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.083 ms/frame|1.66 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.017 ms/frame|0.56 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.013 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.013 ms/frame|1.11 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.007 ms/frame|0.56 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.005 ms/frame|1.66 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=435.7|ISUIElement draw calls per frame=10.1|TM calls per frame=154.1
ZEDQA pnow CEN|health|LEAN|278.7|ZeD_Panel|drawRect 195.1, drawText 43.1, drawTextureScaled 22.2, drawTextureScaledAspect 14.6, drawRectBorder 3.8
ZEDQA pnow CEN|health|LEAN|60.2|ZeD_Window|drawRect 53.2, drawRectBorder 3.8, drawText 1.9, drawTextureScaledAspect 1.3
ZEDQA pnow CEN|health|LEAN|52.6|ZeD_BeltHUD|drawRect 27.2, drawTextureScaledAspect 9.5, drawRectBorder 8.2, drawText 7.6
ZEDQA pnow CEN|health|LEAN|41.2|ZeD_WindowOverlay|drawRect 39.9, drawRectBorder 1.3
ZEDQA pnow CEN|health|LEAN|3.2|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.4|ZeD_Panel|setStencilRect 4.4
ZEDQA pnow CEN|health|UIE|3.2|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.5|WaterMarkUI|drawTextRight 2.5
ZEDQA pnow CEN|health|TM|73.7|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|79.8|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=9.497|p95=17.0|worst=22
ZEDQA pnow PROF|skills|frames=600|frameMs=9.84|sumPreRender=4.75
ZEDQA pnow PROF|skills|1.785 ms/frame|1.16 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.483 ms/frame|0.58 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.597 ms/frame|2.31 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.185 ms/frame|0.58 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.160 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.160 ms/frame|0.58 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.158 ms/frame|0.58 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.095 ms/frame|1.74 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.040 ms/frame|0.58 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.028 ms/frame|0.58 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.023 ms/frame|0.58 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.022 ms/frame|0.10 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.020 ms/frame|0.58 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.013 ms/frame|0.10 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=554.1|ISUIElement draw calls per frame=12.9|TM calls per frame=154.2
ZEDQA pnow CEN|skills|LEAN|336.7|ZeD_Panel|drawRect 229.8, drawText 60.7, drawTextureScaled 23.5, drawTextureScaledAspect 17.4, drawRectBorder 5.3
ZEDQA pnow CEN|skills|LEAN|72.0|ZeD_Window|drawRect 63.7, drawRectBorder 4.6, drawText 2.3, drawTextureScaledAspect 1.5
ZEDQA pnow CEN|skills|LEAN|67.3|ZeD_WindowOverlay|drawRect 64.6, drawRectBorder 2.1, drawText 0.6
ZEDQA pnow CEN|skills|LEAN|62.9|ZeD_BeltHUD|drawRect 32.6, drawTextureScaledAspect 11.4, drawRectBorder 9.9, drawText 9.1
ZEDQA pnow CEN|skills|LEAN|11.4|ZeD_TabFindField|drawRect 10.6, drawRectBorder 0.8
ZEDQA pnow CEN|skills|LEAN|3.8|ZeD_ErrorNotice|drawRect 2.3, drawRectBorder 0.8, drawTextureScaledAspect 0.8
ZEDQA pnow CEN|skills|UIE|5.3|ZeD_Panel|setStencilRect 5.3
ZEDQA pnow CEN|skills|UIE|3.8|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
ZEDQA pnow CEN|skills|UIE|3.0|WaterMarkUI|drawTextRight 3.0
ZEDQA pnow CEN|skills|UIE|0.8|ISTextEntryBox|drawText 0.8
ZEDQA pnow CEN|skills|TM|99.6|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.8|MeasureStringY
ZEDQA pnow CEN|skills|TM|53.8|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=15.218|p95=21.0|worst=28
ZEDQA pnow PROF|equip|frames=600|frameMs=14.24|sumPreRender=8.95
ZEDQA pnow PROF|equip|3.823 ms/frame|0.85 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|2.777 ms/frame|1.71 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|0.883 ms/frame|3.41 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.312 ms/frame|0.85 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.308 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.255 ms/frame|0.85 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.187 ms/frame|0.85 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.130 ms/frame|2.56 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.100 ms/frame|0.85 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|equip|0.053 ms/frame|0.85 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.037 ms/frame|0.85 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.025 ms/frame|0.85 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|equip|0.025 ms/frame|0.14 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|equip|0.025 ms/frame|0.14 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=899.5|ISUIElement draw calls per frame=32.2|TM calls per frame=227.3
ZEDQA pnow CEN|equip|LEAN|621.4|ZeD_Panel|drawRect 421.8, drawText 120.1, drawTextureScaledAspect 40.7, drawTextureScaled 33.1, drawRectBorder 5.7
ZEDQA pnow CEN|equip|LEAN|90.8|ZeD_Window|drawRect 80.4, drawRectBorder 5.7, drawText 2.8, drawTextureScaledAspect 1.9
ZEDQA pnow CEN|equip|LEAN|89.9|ZeD_WindowOverlay|drawRect 86.1, drawRectBorder 2.8, drawText 0.9
ZEDQA pnow CEN|equip|LEAN|78.5|ZeD_BeltHUD|drawRect 40.7, drawTextureScaledAspect 14.2, drawRectBorder 12.3, drawText 11.4
ZEDQA pnow CEN|equip|LEAN|14.2|ZeD_TabFindField|drawRect 13.2, drawRectBorder 0.9
ZEDQA pnow CEN|equip|LEAN|4.7|ZeD_ErrorNotice|drawRect 2.8, drawRectBorder 0.9, drawTextureScaledAspect 0.9
ZEDQA pnow CEN|equip|UIE|22.7|ZeD_Panel|drawTextureScaledUniform 16.1, setStencilRect 6.6
ZEDQA pnow CEN|equip|UIE|4.7|ISButton|drawTexture 0.9, drawTextureScaledAspect 0.9, drawRect 0.9, drawRectBorder 0.9, drawText 0.9
ZEDQA pnow CEN|equip|UIE|3.8|WaterMarkUI|drawTextRight 3.8
ZEDQA pnow CEN|equip|UIE|0.9|ISTextEntryBox|drawText 0.9
ZEDQA pnow CEN|equip|TM|124.2|MeasureStringX
ZEDQA pnow CEN|equip|TM|0.9|MeasureStringY
ZEDQA pnow CEN|equip|TM|102.2|getFontHeight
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
