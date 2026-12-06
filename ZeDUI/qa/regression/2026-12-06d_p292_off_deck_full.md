# ZeD-UI regression - 2026-12-06 14:46 - windowed (1280x800 window)

| | |
|---|---|
| Started | 2026-12-06 14:46:16 |
| Finished | 2026-12-06 14:52:24 (6 min 7 s) |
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
| 4 | perf_now.lua | pnow | PASS | 126 |  |  |
| 5 | suite_perf.lua | perf | PASS | 30 |  |  |
| 6 | perf_micro.lua | pmic | PASS | 41 |  |  |
| 7 | perf_fnprof_now.lua | pfn | PASS | 42 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 5 s

- go 10000 at 14:47:35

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

- go 10001 at 14:47:44

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA p292 perfLevel 1 uiRenderFPS 60 offscreen true version 1.0.23 dir %USERPROFILE%\ZomboidStaged\mods\ZeD-UI
[ZeD.QA] run #2 ok=true
ZEDQA p292 DONE
```

### 3. zedqa_pin_windows.lua (`ZEDQA pnw`) - PASS, 1 s

- go 10002 at 14:47:48

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnw pinned both windows
[ZeD.QA] run #3 ok=true
ZEDQA pnw DONE
```

### 4. perf_now.lua (`ZEDQA pnow`) - PASS, 126 s

- go 10003 at 14:47:52

```text
[ZeD.QA] state #4 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pnow START scenes=8 settle=60 frames=600/600/240
[ZeD.QA] run #4 ok=true
ZEDQA pnow FRAME|hud|frames=600|avgMs=8.333|p95=13.0|worst=18
ZEDQA pnow UIE|hud|frames=600|frameMs=8.32|top-level=27 elements=834|sum=1.12 ms/frame
ZEDQA pnow UIE|hud|0.587 ms/frame|0.50 calls/frame|ZeD_BeltHUD prerender 624x42 d0 vis=true Belt
ZEDQA pnow UIE|hud|0.082 ms/frame|0.50 calls/frame|WaterMarkUI render 252x22 d0 vis=true
ZEDQA pnow UIE|hud|0.045 ms/frame|0.50 calls/frame|ZeD_Watch prerender 0x0 d0 vis=true Watch
ZEDQA pnow UIE|hud|0.042 ms/frame|0.50 calls/frame|ISEquippedItem prerender 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.025 ms/frame|1.00 calls/frame|ISButton render 48x36 d1 vis=true
ZEDQA pnow UIE|hud|0.023 ms/frame|0.50 calls/frame|ZeD_ActionBarLayer prerender 1x1 d0 vis=true Action bar
ZEDQA pnow UIE|hud|0.022 ms/frame|0.08 calls/frame|ISInventoryPage update 427x266 d0 vis=false Inventory
ZEDQA pnow UIE|hud|0.022 ms/frame|0.50 calls/frame|ISButton render 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.022 ms/frame|0.50 calls/frame|ZeD_MoodleNote render 1x1 d0 vis=true Moodle notes
ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ISEquippedItem render 53x621 d0 vis=true
ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ISButton prerender 252x23 d1 vis=true 42.23.0-RC2 a394c913e1 p
ZEDQA pnow UIE|hud|0.020 ms/frame|0.50 calls/frame|ZeD_ErrorNotice prerender 29x29 d0 vis=true ErrorNotice
ZEDQA pnow UIE|hud|0.017 ms/frame|0.50 calls/frame|ZeD_HintStripHUD prerender 0x0 d0 vis=true Hint strip
ZEDQA pnow UIE|hud|0.015 ms/frame|2.00 calls/frame|ZeD_MessagesToasts prerender 1x1 d0 vis=true
ZEDQA pnow UIE|hud|0.013 ms/frame|0.50 calls/frame|ZeD_MoodleLayer prerender 0x48 d0 vis=true Moodles
ZEDQA pnow UIE|hud|0.013 ms/frame|9.80 calls/frame|ISComboBox update 195x23 d4 vis=true
ZEDQA pnow CEN|hud|frames=240|LEAN draw calls per frame=51.5|ISUIElement draw calls per frame=6.5|TM calls per frame=20.2
ZEDQA pnow CEN|hud|LEAN|49.0|ZeD_BeltHUD|drawRect 21.5, drawTextureScaledAspect 8.0, drawTextureScaled 7.0, drawRectBorder 6.5, drawText 6.0
ZEDQA pnow CEN|hud|LEAN|2.5|ZeD_ErrorNotice|drawRect 1.5, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|hud|UIE|2.5|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|hud|UIE|2.0|WaterMarkUI|drawTextRight 2.0
ZEDQA pnow CEN|hud|UIE|2.0|ZeD_BeltHUD|setStencilRect 2.0
ZEDQA pnow CEN|hud|TM|12.7|MeasureStringX
ZEDQA pnow CEN|hud|TM|0.5|MeasureStringY
ZEDQA pnow CEN|hud|TM|7.0|getFontHeight
ZEDQA pnow FRAME|pair_loot|frames=600|avgMs=8.470|p95=17.0|worst=19
ZEDQA pnow PROF|pair_loot|frames=600|frameMs=8.60|sumPreRender=3.06
ZEDQA pnow PROF|pair_loot|1.588 ms/frame|1.03 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|pair_loot|0.573 ms/frame|2.07 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|pair_loot|0.422 ms/frame|1.03 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|pair_loot|0.285 ms/frame|1.03 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.148 ms/frame|2.07 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|pair_loot|0.032 ms/frame|0.17 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|pair_loot|0.013 ms/frame|1.03 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|pair_loot|0.008 ms/frame|2.07 calls/frame|ZeD_Panel render 0x278 d1
ZEDQA pnow PROF|pair_loot|0.005 ms/frame|1.03 calls/frame|ZeD_WindowOverlay prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.03 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|2.07 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.03 calls/frame|ZeD_Panel render 222x278 d1
ZEDQA pnow PROF|pair_loot|0.003 ms/frame|1.03 calls/frame|ISPanel prerender 276x315 d1
ZEDQA pnow PROF|pair_loot|0.000 ms/frame|0.08 calls/frame|ZeD_ObjectCard update 360x278 d2
ZEDQA pnow CEN|pair_loot|frames=240|LEAN draw calls per frame=260.9|ISUIElement draw calls per frame=9.4|TM calls per frame=65.3
ZEDQA pnow CEN|pair_loot|LEAN|123.4|ZeD_Panel|drawRect 76.6, drawText 16.8, drawTextureScaled 16.3, drawTextureScaledAspect 12.1, drawRectBorder 1.6
ZEDQA pnow CEN|pair_loot|LEAN|51.4|ZeD_BeltHUD|drawRect 22.6, drawTextureScaledAspect 8.4, drawTextureScaled 7.4, drawRectBorder 6.8, drawText 6.3
ZEDQA pnow CEN|pair_loot|LEAN|49.4|ZeD_Window|drawRect 43.6, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.0
ZEDQA pnow CEN|pair_loot|LEAN|34.1|ZeD_WindowOverlay|drawRect 33.1, drawRectBorder 1.0
ZEDQA pnow CEN|pair_loot|LEAN|2.6|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.6|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|pair_loot|UIE|2.6|ZeD_Panel|setStencilRect 2.6
ZEDQA pnow CEN|pair_loot|UIE|2.1|WaterMarkUI|drawTextRight 2.1
ZEDQA pnow CEN|pair_loot|UIE|2.1|ZeD_BeltHUD|setStencilRect 2.1
ZEDQA pnow CEN|pair_loot|TM|44.3|MeasureStringX
ZEDQA pnow CEN|pair_loot|TM|0.5|MeasureStringY
ZEDQA pnow CEN|pair_loot|TM|20.5|getFontHeight
ZEDQA pnow NOTE card item Digital Watch
ZEDQA pnow FRAME|card|frames=600|avgMs=10.400|p95=17.0|worst=169
ZEDQA pnow PROF|card|frames=600|frameMs=11.66|sumPreRender=5.64
ZEDQA pnow PROF|card|2.268 ms/frame|1.40 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|card|1.350 ms/frame|0.70 calls/frame|ZeD_ItemCard render 165x278 d2
ZEDQA pnow PROF|card|0.748 ms/frame|2.79 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|card|0.287 ms/frame|0.70 calls/frame|ZeD_Window prerender 441x315 d0
ZEDQA pnow PROF|card|0.205 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 441x315 d1
ZEDQA pnow PROF|card|0.200 ms/frame|0.70 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|card|0.190 ms/frame|1.40 calls/frame|ZeD_Panel prerender 165x278 d1
ZEDQA pnow PROF|card|0.187 ms/frame|0.70 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|card|0.097 ms/frame|1.40 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|card|0.048 ms/frame|0.70 calls/frame|ZeD_ItemCard prerender 165x278 d2
ZEDQA pnow PROF|card|0.037 ms/frame|0.11 calls/frame|ZeD_Window update 441x315 d0
ZEDQA pnow PROF|card|0.030 ms/frame|0.11 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|card|0.020 ms/frame|0.70 calls/frame|ZeD_Window render 441x315 d0
ZEDQA pnow PROF|card|0.015 ms/frame|0.70 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow CEN|card|frames=240|LEAN draw calls per frame=550.5|ISUIElement draw calls per frame=16.2|TM calls per frame=126.2
ZEDQA pnow CEN|card|LEAN|193.4|ZeD_Panel|drawRect 121.1, drawTextureScaled 25.2, drawText 25.2, drawTextureScaledAspect 19.5, drawRectBorder 2.4
ZEDQA pnow CEN|card|LEAN|141.0|ZeD_ItemCard|drawRect 107.7, drawText 26.8, drawTextureScaledAspect 3.2, drawRectBorder 2.4, drawTextureScaled 0.8
ZEDQA pnow CEN|card|LEAN|79.6|ZeD_BeltHUD|drawRect 34.9, drawTextureScaledAspect 13.0, drawTextureScaled 11.4, drawRectBorder 10.6, drawText 9.8
ZEDQA pnow CEN|card|LEAN|78.8|ZeD_Window|drawRect 69.9, drawRectBorder 4.9, drawText 2.4, drawTextureScaledAspect 1.6
ZEDQA pnow CEN|card|LEAN|53.6|ZeD_WindowOverlay|drawRect 51.2, drawRectBorder 1.6, drawText 0.8
ZEDQA pnow CEN|card|LEAN|4.1|ZeD_ErrorNotice|drawRect 2.4, drawRectBorder 0.8, drawTextureScaledAspect 0.8
ZEDQA pnow CEN|card|UIE|4.9|ZeD_Panel|setStencilRect 4.9
ZEDQA pnow CEN|card|UIE|4.1|ISButton|drawTexture 0.8, drawTextureScaledAspect 0.8, drawRect 0.8, drawRectBorder 0.8, drawText 0.8
ZEDQA pnow CEN|card|UIE|3.2|ZeD_BeltHUD|setStencilRect 3.2
ZEDQA pnow CEN|card|UIE|3.2|WaterMarkUI|drawTextRight 3.2
ZEDQA pnow CEN|card|UIE|0.8|ZeD_ItemCard|setStencilRect 0.8
ZEDQA pnow CEN|card|TM|92.9|MeasureStringX
ZEDQA pnow CEN|card|TM|0.8|MeasureStringY
ZEDQA pnow CEN|card|TM|32.5|getFontHeight
ZEDQA pnow FRAME|maps|frames=600|avgMs=9.697|p95=17.0|worst=24
ZEDQA pnow PROF|maps|frames=600|frameMs=9.32|sumPreRender=4.47
ZEDQA pnow PROF|maps|1.847 ms/frame|1.12 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|maps|0.673 ms/frame|0.56 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|maps|0.600 ms/frame|2.24 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|maps|0.452 ms/frame|0.56 calls/frame|ZeD_WorldMap render 360x194 d2
ZEDQA pnow PROF|maps|0.218 ms/frame|0.56 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|maps|0.202 ms/frame|0.56 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|maps|0.160 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|maps|0.157 ms/frame|1.68 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|maps|0.113 ms/frame|0.56 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|maps|0.023 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|maps|0.015 ms/frame|1.12 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|maps|0.013 ms/frame|0.56 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|maps|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|maps|0.012 ms/frame|0.56 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow CEN|maps|frames=240|LEAN draw calls per frame=401.6|ISUIElement draw calls per frame=20.9|TM calls per frame=84.2
ZEDQA pnow CEN|maps|LEAN|244.9|ZeD_Panel|drawRect 184.7, drawText 22.0, drawTextureScaled 18.5, drawTextureScaledAspect 17.9, drawRectBorder 1.8
ZEDQA pnow CEN|maps|LEAN|58.4|ZeD_BeltHUD|drawRect 25.6, drawTextureScaledAspect 9.5, drawTextureScaled 8.3, drawRectBorder 7.7, drawText 7.2
ZEDQA pnow CEN|maps|LEAN|56.6|ZeD_Window|drawRect 50.0, drawRectBorder 3.6, drawText 1.8, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|maps|LEAN|38.7|ZeD_WindowOverlay|drawRect 37.5, drawRectBorder 1.2
ZEDQA pnow CEN|maps|LEAN|3.0|ZeD_ErrorNotice|drawRect 1.8, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|maps|UIE|9.5|ZeD_WorldMap|drawRect 6.0, drawText 1.8, drawRectBorder 1.2, setStencilRect 0.6
ZEDQA pnow CEN|maps|UIE|3.6|ZeD_Panel|setStencilRect 3.6
ZEDQA pnow CEN|maps|UIE|3.0|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|maps|UIE|2.4|WaterMarkUI|drawTextRight 2.4
ZEDQA pnow CEN|maps|UIE|2.4|ZeD_BeltHUD|setStencilRect 2.4
ZEDQA pnow CEN|maps|TM|55.6|MeasureStringX
ZEDQA pnow CEN|maps|TM|0.6|MeasureStringY
ZEDQA pnow CEN|maps|TM|28.0|getFontHeight
ZEDQA pnow FRAME|craft|frames=600|avgMs=8.638|p95=17.0|worst=25
ZEDQA pnow PROF|craft|frames=600|frameMs=8.82|sumPreRender=3.78
ZEDQA pnow PROF|craft|1.735 ms/frame|1.06 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|craft|0.595 ms/frame|2.12 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|craft|0.517 ms/frame|0.53 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|craft|0.217 ms/frame|0.53 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|craft|0.165 ms/frame|0.53 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|craft|0.148 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|craft|0.142 ms/frame|0.53 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|craft|0.140 ms/frame|1.59 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|craft|0.042 ms/frame|0.53 calls/frame|ISTextEntryBox prerender 172x20 d3
ZEDQA pnow PROF|craft|0.028 ms/frame|0.53 calls/frame|ZeD_SearchField render 190x20 d2
ZEDQA pnow PROF|craft|0.022 ms/frame|0.08 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|craft|0.013 ms/frame|0.08 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|craft|0.010 ms/frame|0.53 calls/frame|ZeD_SearchField prerender 190x20 d2
ZEDQA pnow PROF|craft|0.010 ms/frame|1.06 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|craft|frames=240|LEAN draw calls per frame=293.5|ISUIElement draw calls per frame=11.3|TM calls per frame=76.5
ZEDQA pnow CEN|craft|LEAN|142.4|ZeD_Panel|drawRect 90.8, drawText 21.0, drawTextureScaled 16.7, drawTextureScaledAspect 12.4, drawRectBorder 1.6
ZEDQA pnow CEN|craft|LEAN|52.7|ZeD_BeltHUD|drawRect 23.1, drawTextureScaledAspect 8.6, drawTextureScaled 7.5, drawRectBorder 7.0, drawText 6.4
ZEDQA pnow CEN|craft|LEAN|52.7|ZeD_Window|drawRect 46.8, drawRectBorder 3.2, drawText 1.6, drawTextureScaledAspect 1.1
ZEDQA pnow CEN|craft|LEAN|34.9|ZeD_WindowOverlay|drawRect 33.9, drawRectBorder 1.1
ZEDQA pnow CEN|craft|LEAN|8.1|ZeD_SearchField|drawRect 7.5, drawRectBorder 0.5
ZEDQA pnow CEN|craft|LEAN|2.7|ZeD_ErrorNotice|drawRect 1.6, drawRectBorder 0.5, drawTextureScaledAspect 0.5
ZEDQA pnow CEN|craft|UIE|3.8|ZeD_Panel|setStencilRect 3.8
ZEDQA pnow CEN|craft|UIE|2.7|ISButton|drawTexture 0.5, drawTextureScaledAspect 0.5, drawRect 0.5, drawRectBorder 0.5, drawText 0.5
ZEDQA pnow CEN|craft|UIE|2.2|ZeD_BeltHUD|setStencilRect 2.2
ZEDQA pnow CEN|craft|UIE|2.2|WaterMarkUI|drawTextRight 2.2
ZEDQA pnow CEN|craft|UIE|0.5|ISTextEntryBox|drawText 0.5
ZEDQA pnow CEN|craft|TM|51.2|MeasureStringX
ZEDQA pnow CEN|craft|TM|0.5|MeasureStringY
ZEDQA pnow CEN|craft|TM|24.7|getFontHeight
ZEDQA pnow FRAME|health|frames=600|avgMs=9.388|p95=17.0|worst=21
ZEDQA pnow PROF|health|frames=600|frameMs=8.94|sumPreRender=4.46
ZEDQA pnow PROF|health|1.677 ms/frame|1.07 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|health|1.380 ms/frame|0.54 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|health|0.602 ms/frame|2.15 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|health|0.207 ms/frame|0.54 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|health|0.158 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|health|0.152 ms/frame|0.54 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|health|0.123 ms/frame|0.54 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|health|0.095 ms/frame|1.61 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|health|0.020 ms/frame|1.07 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow PROF|health|0.018 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow PROF|health|0.017 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|health|0.013 ms/frame|0.54 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|health|0.010 ms/frame|0.54 calls/frame|ZeD_Window render 276x315 d0
ZEDQA pnow PROF|health|0.007 ms/frame|2.15 calls/frame|ZeD_Panel render 27x278 d1
ZEDQA pnow CEN|health|frames=240|LEAN draw calls per frame=387.5|ISUIElement draw calls per frame=12.5|TM calls per frame=148.3
ZEDQA pnow CEN|health|LEAN|223.1|ZeD_Panel|drawRect 140.6, drawText 42.5, drawTextureScaled 21.9, drawTextureScaledAspect 14.4, drawRectBorder 3.8
ZEDQA pnow CEN|health|LEAN|61.2|ZeD_BeltHUD|drawRect 26.9, drawTextureScaledAspect 10.0, drawTextureScaled 8.8, drawRectBorder 8.1, drawText 7.5
ZEDQA pnow CEN|health|LEAN|59.4|ZeD_Window|drawRect 52.5, drawRectBorder 3.8, drawText 1.9, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|health|LEAN|40.6|ZeD_WindowOverlay|drawRect 39.4, drawRectBorder 1.2
ZEDQA pnow CEN|health|LEAN|3.1|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|health|UIE|4.4|ZeD_Panel|setStencilRect 4.4
ZEDQA pnow CEN|health|UIE|3.1|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|health|UIE|2.5|ZeD_BeltHUD|setStencilRect 2.5
ZEDQA pnow CEN|health|UIE|2.5|WaterMarkUI|drawTextRight 2.5
ZEDQA pnow CEN|health|TM|69.0|MeasureStringX
ZEDQA pnow CEN|health|TM|0.6|MeasureStringY
ZEDQA pnow CEN|health|TM|78.8|getFontHeight
ZEDQA pnow FRAME|skills|frames=600|avgMs=9.722|p95=17.0|worst=24
ZEDQA pnow PROF|skills|frames=600|frameMs=9.47|sumPreRender=4.92
ZEDQA pnow PROF|skills|1.888 ms/frame|1.14 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|skills|1.490 ms/frame|0.57 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|skills|0.582 ms/frame|2.27 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|skills|0.232 ms/frame|0.57 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|skills|0.187 ms/frame|0.57 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|skills|0.160 ms/frame|0.57 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|skills|0.138 ms/frame|0.57 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|skills|0.068 ms/frame|1.70 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|skills|0.042 ms/frame|0.57 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|skills|0.040 ms/frame|0.57 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|skills|0.030 ms/frame|0.57 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|skills|0.023 ms/frame|0.09 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|skills|0.022 ms/frame|0.57 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|skills|0.012 ms/frame|0.09 calls/frame|ZeD_Window update 276x315 d0
ZEDQA pnow CEN|skills|frames=240|LEAN draw calls per frame=407.3|ISUIElement draw calls per frame=13.0|TM calls per frame=122.5
ZEDQA pnow CEN|skills|LEAN|234.7|ZeD_Panel|drawRect 147.1, drawText 49.7, drawTextureScaled 19.2, drawTextureScaledAspect 14.3, drawRectBorder 4.3
ZEDQA pnow CEN|skills|LEAN|60.8|ZeD_BeltHUD|drawRect 26.7, drawTextureScaledAspect 9.9, drawTextureScaled 8.7, drawRectBorder 8.1, drawText 7.4
ZEDQA pnow CEN|skills|LEAN|59.0|ZeD_Window|drawRect 52.2, drawRectBorder 3.7, drawText 1.9, drawTextureScaledAspect 1.2
ZEDQA pnow CEN|skills|LEAN|40.4|ZeD_WindowOverlay|drawRect 39.1, drawRectBorder 1.2
ZEDQA pnow CEN|skills|LEAN|9.3|ZeD_TabFindField|drawRect 8.7, drawRectBorder 0.6
ZEDQA pnow CEN|skills|LEAN|3.1|ZeD_ErrorNotice|drawRect 1.9, drawRectBorder 0.6, drawTextureScaledAspect 0.6
ZEDQA pnow CEN|skills|UIE|4.3|ZeD_Panel|setStencilRect 4.3
ZEDQA pnow CEN|skills|UIE|3.1|ISButton|drawTexture 0.6, drawTextureScaledAspect 0.6, drawRect 0.6, drawRectBorder 0.6, drawText 0.6
ZEDQA pnow CEN|skills|UIE|2.5|ZeD_BeltHUD|setStencilRect 2.5
ZEDQA pnow CEN|skills|UIE|2.5|WaterMarkUI|drawTextRight 2.5
ZEDQA pnow CEN|skills|UIE|0.6|ISTextEntryBox|drawText 0.6
ZEDQA pnow CEN|skills|TM|77.8|MeasureStringX
ZEDQA pnow CEN|skills|TM|0.6|MeasureStringY
ZEDQA pnow CEN|skills|TM|44.1|getFontHeight
ZEDQA pnow FRAME|equip|frames=600|avgMs=16.770|p95=21.0|worst=169
ZEDQA pnow PROF|equip|frames=600|frameMs=15.76|sumPreRender=10.21
ZEDQA pnow PROF|equip|4.410 ms/frame|0.95 calls/frame|ZeD_Panel prerender 360x278 d1
ZEDQA pnow PROF|equip|3.135 ms/frame|1.89 calls/frame|ZeD_Panel prerender 222x278 d1
ZEDQA pnow PROF|equip|1.088 ms/frame|3.79 calls/frame|ZeD_Panel prerender 27x278 d1
ZEDQA pnow PROF|equip|0.390 ms/frame|0.95 calls/frame|ZeD_Window prerender 636x315 d0
ZEDQA pnow PROF|equip|0.285 ms/frame|0.95 calls/frame|ZeD_Window prerender 276x315 d0
ZEDQA pnow PROF|equip|0.257 ms/frame|0.95 calls/frame|ZeD_WindowOverlay render 276x315 d1
ZEDQA pnow PROF|equip|0.253 ms/frame|0.95 calls/frame|ZeD_WindowOverlay render 636x315 d1
ZEDQA pnow PROF|equip|0.125 ms/frame|2.84 calls/frame|ZeD_Panel prerender 0x278 d1
ZEDQA pnow PROF|equip|0.082 ms/frame|0.95 calls/frame|ISTextEntryBox prerender 132x20 d3
ZEDQA pnow PROF|equip|0.058 ms/frame|0.95 calls/frame|ZeD_TabFindField render 150x20 d2
ZEDQA pnow PROF|equip|0.037 ms/frame|0.95 calls/frame|ZeD_TabFindField prerender 150x20 d2
ZEDQA pnow PROF|equip|0.030 ms/frame|0.95 calls/frame|ZeD_Window render 636x315 d0
ZEDQA pnow PROF|equip|0.027 ms/frame|0.15 calls/frame|ZeD_Window update 636x315 d0
ZEDQA pnow PROF|equip|0.023 ms/frame|1.89 calls/frame|ISPanel render 276x315 d1
ZEDQA pnow CEN|equip|frames=240|LEAN draw calls per frame=825.1|ISUIElement draw calls per frame=37.7|TM calls per frame=232.4
ZEDQA pnow CEN|equip|LEAN|548.4|ZeD_Panel|drawRect 339.2, drawText 125.9, drawTextureScaledAspect 42.6, drawTextureScaled 34.7, drawRectBorder 6.0
ZEDQA pnow CEN|equip|LEAN|97.2|ZeD_BeltHUD|drawRect 42.6, drawTextureScaledAspect 15.9, drawTextureScaled 13.9, drawRectBorder 12.9, drawText 11.9
ZEDQA pnow CEN|equip|LEAN|95.2|ZeD_Window|drawRect 84.3, drawRectBorder 6.0, drawText 3.0, drawTextureScaledAspect 2.0
ZEDQA pnow CEN|equip|LEAN|64.5|ZeD_WindowOverlay|drawRect 62.5, drawRectBorder 2.0
ZEDQA pnow CEN|equip|LEAN|14.9|ZeD_TabFindField|drawRect 13.9, drawRectBorder 1.0
ZEDQA pnow CEN|equip|LEAN|5.0|ZeD_ErrorNotice|drawRect 3.0, drawRectBorder 1.0, drawTextureScaledAspect 1.0
ZEDQA pnow CEN|equip|UIE|23.8|ZeD_Panel|drawTextureScaledUniform 16.9, setStencilRect 6.9
ZEDQA pnow CEN|equip|UIE|5.0|ISButton|drawTexture 1.0, drawTextureScaledAspect 1.0, drawRect 1.0, drawRectBorder 1.0, drawText 1.0
ZEDQA pnow CEN|equip|UIE|4.0|ZeD_BeltHUD|setStencilRect 4.0
ZEDQA pnow CEN|equip|UIE|4.0|WaterMarkUI|drawTextRight 4.0
ZEDQA pnow CEN|equip|UIE|1.0|ISTextEntryBox|drawText 1.0
ZEDQA pnow CEN|equip|TM|124.3|MeasureStringX
ZEDQA pnow CEN|equip|TM|1.0|MeasureStringY
ZEDQA pnow CEN|equip|TM|107.1|getFontHeight
ZEDQA pnow END char=loot world=loot
ZEDQA pnow DONE
```

### 5. suite_perf.lua (`ZEDQA perf`) - PASS, 30 s

- go 10004 at 14:50:02

```text
[ZeD.QA] state #5 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
[ZeD.QA] run #5 ok=true
ZEDQA perf char loot avg=8.50ms/tick max=16ms
ZEDQA perf char equip avg=15.46ms/tick max=25ms
ZEDQA perf char health avg=11.72ms/tick max=20ms
ZEDQA perf char thermal avg=13.33ms/tick max=25ms
ZEDQA perf char identity avg=11.01ms/tick max=18ms
ZEDQA perf char journal avg=9.22ms/tick max=16ms
ZEDQA perf char skills avg=11.88ms/tick max=20ms
ZEDQA perf world craft avg=9.03ms/tick max=26ms
ZEDQA perf world build avg=12.75ms/tick max=22ms
ZEDQA perf world maps avg=10.38ms/tick max=21ms
ZEDQA perf world forage avg=8.70ms/tick max=16ms
ZEDQA perf world animals avg=8.52ms/tick max=16ms
ZEDQA perf world loot avg=8.56ms/tick max=18ms
ZEDQA perf world craft build: 3 elements, 0.03 ms per build
ZEDQA perf done
```

### 6. perf_micro.lua (`ZEDQA pmic`) - PASS, 41 s

- go 10005 at 14:50:35

```text
[ZeD.QA] state #6 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pmic start 20 tests, 400 calls x 120 frames
[ZeD.QA] run #6 ok=true
ZEDQA pmic MIC|rect wrapper|2.00 us per call
ZEDQA pmic MIC|rect java|0.50 us per call
ZEDQA pmic MIC|rect java cached|0.35 us per call
ZEDQA pmic MIC|text wrapper|7.38 us per call
ZEDQA pmic MIC|text java|0.73 us per call
ZEDQA pmic MIC|tex aspect wrapper|3.46 us per call
ZEDQA pmic MIC|tex aspect java|0.38 us per call
ZEDQA pmic MIC|measure TM|1.69 us per call
ZEDQA pmic MIC|text lean (ZeD classes)|3.10 us per call
ZEDQA pmic MIC|text lean, 16 letters|3.46 us per call
ZEDQA pmic MIC|rect lean (ZeD classes)|1.31 us per call
ZEDQA pmic MIC|Text.zoomOf|1.15 us per call
ZEDQA pmic MIC|Text.scriptSwap|1.52 us per call
ZEDQA pmic MIC|Text.width|6.92 us per call
ZEDQA pmic MIC|T.px|0.38 us per call
ZEDQA pmic MIC|ZeD.tr|2.17 us per call
ZEDQA pmic MIC|Safe.on|0.60 us per call
ZEDQA pmic MIC|Safe.guard of an empty function|0.98 us per call
ZEDQA pmic MIC|pcall of a new closure|0.48 us per call
ZEDQA pmic MIC|empty loop|0.08 us per call
ZEDQA pmic DONE
```

### 7. perf_fnprof_now.lua (`ZEDQA pfn`) - PASS, 42 s

- go 10006 at 14:51:19

```text
[ZeD.QA] state #7 speed=1 paused=false player=925,13040 grid=15 inCar=false vehicles=9 missing=get
[ZeD.QA] windows reset (R)
ZEDQA pfn start
[ZeD.QA] run #7 ok=true
ZEDQA pfn wrapped 1355 functions
ZEDQA pfn FPROF|pair_loot|frames=600
ZEDQA pfn FPROF|pair_loot|5.928 ms/frame|10.3 calls/frame|Safe.guard
ZEDQA pfn FPROF|pair_loot|2.433 ms/frame|1.2 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|pair_loot|0.917 ms/frame|0.6 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|pair_loot|0.663 ms/frame|1.2 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|pair_loot|0.520 ms/frame|1.2 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|pair_loot|0.462 ms/frame|1.2 calls/frame|Window._drawTop
ZEDQA pfn FPROF|pair_loot|0.438 ms/frame|4.2 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|pair_loot|0.317 ms/frame|292.2 calls/frame|T.px
ZEDQA pfn FPROF|pair_loot|0.305 ms/frame|1.2 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|pair_loot|0.305 ms/frame|1.2 calls/frame|CT.draw
ZEDQA pfn FPROF|pair_loot|0.297 ms/frame|8.5 calls/frame|TP.drawTab
ZEDQA pfn FPROF|pair_loot|0.288 ms/frame|125.8 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|pair_loot|0.217 ms/frame|1.2 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|pair_loot|0.213 ms/frame|8.5 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|pair_loot|0.212 ms/frame|4.2 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|pair_loot|0.207 ms/frame|1.2 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|pair_loot|0.190 ms/frame|6.0 calls/frame|Surface.fill
ZEDQA pfn FPROF|pair_loot|0.178 ms/frame|6.7 calls/frame|A.borderRounded
ZEDQA pfn FPROF|pair_loot|0.152 ms/frame|51.0 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|pair_loot|0.148 ms/frame|2.4 calls/frame|M.drawButton
ZEDQA pfn FPROF|pair_loot|0.147 ms/frame|3.6 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|pair_loot|0.132 ms/frame|50.2 calls/frame|Window.drawRect
ZEDQA pfn FPROF|pair_loot|0.127 ms/frame|26.6 calls/frame|Panel.drawText
ZEDQA pfn FPROF|pair_loot|0.112 ms/frame|9.7 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|pair_loot|0.108 ms/frame|1.2 calls/frame|CT.layout
ZEDQA pfn FPROF|pair_loot|0.103 ms/frame|1.7 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|pair_loot|0.098 ms/frame|1.2 calls/frame|A.drawCloseBox
ZEDQA pfn FPROF|pair_loot|0.097 ms/frame|1.2 calls/frame|M.drawBand
ZEDQA pfn FPROF|pair_loot|0.095 ms/frame|6.0 calls/frame|A.drawTextRight
ZEDQA pfn FPROF|pair_loot|0.093 ms/frame|17.2 calls/frame|Safe.on
ZEDQA pfn FPROF|pair_loot|0.090 ms/frame|38.1 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|pair_loot|0.087 ms/frame|24.2 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|pair_loot|0.083 ms/frame|0.6 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|pair_loot|0.082 ms/frame|19.6 calls/frame|ZeD.tr
ZEDQA pfn FPROF|pair_loot|0.080 ms/frame|31.5 calls/frame|Panel.addHitZone
ZEDQA pfn FPROF|pair_loot|0.073 ms/frame|10.3 calls/frame|Panel.drawRectBorder
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|5.4 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|0.6 calls/frame|M.drawCategoryRow
ZEDQA pfn FPROF|pair_loot|0.072 ms/frame|27.2 calls/frame|Panel.drawTextureScaled
ZEDQA pfn FPROF|pair_loot|0.068 ms/frame|2.4 calls/frame|TP.drawLitPanel
ZEDQA pfn FCALLS|pair_loot|292.2 calls/frame|0.317 ms/frame|T.px
ZEDQA pfn FCALLS|pair_loot|125.8 calls/frame|0.288 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|pair_loot|51.0 calls/frame|0.152 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|pair_loot|50.2 calls/frame|0.132 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|pair_loot|38.1 calls/frame|0.090 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|pair_loot|32.1 calls/frame|0.035 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|pair_loot|31.5 calls/frame|0.080 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|pair_loot|28.5 calls/frame|0.047 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|pair_loot|27.2 calls/frame|0.072 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|pair_loot|26.6 calls/frame|0.127 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|pair_loot|24.2 calls/frame|0.087 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|pair_loot|23.6 calls/frame|0.058 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|pair_loot|23.0 calls/frame|0.018 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|pair_loot|19.6 calls/frame|0.082 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|pair_loot|17.2 calls/frame|0.093 ms/frame|Safe.on
ZEDQA pfn FCALLS|pair_loot|16.3 calls/frame|0.027 ms/frame|T.line
ZEDQA pfn FCALLS|pair_loot|14.2 calls/frame|0.020 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|pair_loot|13.3 calls/frame|0.033 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|pair_loot|12.7 calls/frame|0.012 ms/frame|Scale.root
ZEDQA pfn FCALLS|pair_loot|12.2 calls/frame|0.020 ms/frame|Settings.lite
ZEDQA pfn FCALLS|pair_loot|11.5 calls/frame|0.027 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|pair_loot|10.9 calls/frame|0.017 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|pair_loot|10.3 calls/frame|5.928 ms/frame|Safe.guard
ZEDQA pfn FCALLS|pair_loot|10.3 calls/frame|0.073 ms/frame|Panel.drawRectBorder
ZEDQA pfn FCALLS|pair_loot|10.3 calls/frame|0.037 ms/frame|M.lite
ZEDQA pfn card opened true
ZEDQA pfn FPROF|card|frames=600
ZEDQA pfn FPROF|card|9.968 ms/frame|16.8 calls/frame|Safe.guard
ZEDQA pfn FPROF|card|3.935 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|card|2.153 ms/frame|1.0 calls/frame|ItemCard.renderBody
ZEDQA pfn FPROF|card|1.607 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|card|0.987 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|card|0.855 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|card|0.772 ms/frame|626.6 calls/frame|T.px
ZEDQA pfn FPROF|card|0.757 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|card|0.742 ms/frame|6.9 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|card|0.727 ms/frame|13.8 calls/frame|M.drawFactsRow
ZEDQA pfn FPROF|card|0.522 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|card|0.513 ms/frame|8.9 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|card|0.498 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|card|0.470 ms/frame|208.5 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|card|0.413 ms/frame|11.9 calls/frame|Surface.fill
ZEDQA pfn FPROF|card|0.413 ms/frame|13.8 calls/frame|TP.drawTab
ZEDQA pfn FPROF|card|0.350 ms/frame|14.8 calls/frame|A.borderRounded
ZEDQA pfn FPROF|card|0.347 ms/frame|117.0 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|card|0.340 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|card|0.323 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|card|0.317 ms/frame|1.0 calls/frame|M.drawCardBackBar
ZEDQA pfn FPROF|card|0.315 ms/frame|13.8 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|card|0.288 ms/frame|4.9 calls/frame|M.drawButton
ZEDQA pfn FPROF|card|0.272 ms/frame|5.9 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|card|0.250 ms/frame|55.6 calls/frame|ZeD.tr
ZEDQA pfn FPROF|card|0.248 ms/frame|1.0 calls/frame|M.drawCardFlagStrip
ZEDQA pfn FPROF|card|0.223 ms/frame|20.8 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|card|0.217 ms/frame|42.5 calls/frame|Panel.drawText
ZEDQA pfn FPROF|card|0.217 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|card|0.208 ms/frame|36.6 calls/frame|ItemCard.drawText
ZEDQA pfn FPROF|card|0.207 ms/frame|85.0 calls/frame|Window.drawRect
ZEDQA pfn FPROF|card|0.203 ms/frame|21.7 calls/frame|A.mouseIn
ZEDQA pfn FPROF|card|0.192 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|card|0.168 ms/frame|76.1 calls/frame|ItemCard.drawRect
ZEDQA pfn FPROF|card|0.165 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|card|0.157 ms/frame|2.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|card|0.143 ms/frame|19.8 calls/frame|A.truncateText
ZEDQA pfn FPROF|card|0.140 ms/frame|62.3 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|card|0.137 ms/frame|4.0 calls/frame|A.drawFlagChip
ZEDQA pfn FPROF|card|0.135 ms/frame|14.1 calls/frame|Window.windowBoxRect
ZEDQA pfn FCALLS|card|626.6 calls/frame|0.772 ms/frame|T.px
ZEDQA pfn FCALLS|card|208.5 calls/frame|0.470 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|card|117.0 calls/frame|0.347 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|card|85.0 calls/frame|0.207 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|card|76.1 calls/frame|0.168 ms/frame|ItemCard.drawRect
ZEDQA pfn FCALLS|card|62.3 calls/frame|0.140 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|card|55.6 calls/frame|0.250 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|card|52.4 calls/frame|0.050 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|card|51.4 calls/frame|0.102 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|card|44.5 calls/frame|0.133 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|card|42.5 calls/frame|0.217 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|card|40.5 calls/frame|0.107 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|card|39.5 calls/frame|0.085 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|card|38.7 calls/frame|0.045 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|card|36.6 calls/frame|0.208 ms/frame|ItemCard.drawText
ZEDQA pfn FCALLS|card|33.2 calls/frame|0.102 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|card|32.6 calls/frame|0.047 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|card|31.6 calls/frame|0.060 ms/frame|T.line
ZEDQA pfn FCALLS|card|25.7 calls/frame|0.062 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|card|24.2 calls/frame|0.122 ms/frame|Safe.on
ZEDQA pfn FCALLS|card|23.9 calls/frame|0.050 ms/frame|Settings.lite
ZEDQA pfn FCALLS|card|22.7 calls/frame|0.028 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|card|21.7 calls/frame|0.040 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|card|21.7 calls/frame|0.203 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|card|20.9 calls/frame|0.027 ms/frame|Scale.root
ZEDQA pfn FPROF|maps|frames=600
ZEDQA pfn FPROF|maps|11.760 ms/frame|17.0 calls/frame|Safe.guard
ZEDQA pfn FPROF|maps|4.110 ms/frame|2.0 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|maps|1.583 ms/frame|1.0 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|maps|0.925 ms/frame|2.0 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|maps|0.883 ms/frame|16.0 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|maps|0.848 ms/frame|379.0 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|maps|0.778 ms/frame|2.0 calls/frame|Window._drawTop
ZEDQA pfn FPROF|maps|0.758 ms/frame|7.0 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|maps|0.703 ms/frame|2.0 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|maps|0.630 ms/frame|562.0 calls/frame|T.px
ZEDQA pfn FPROF|maps|0.612 ms/frame|1.0 calls/frame|MapsSurvey.drawMap
ZEDQA pfn FPROF|maps|0.528 ms/frame|2.0 calls/frame|CT.draw
ZEDQA pfn FPROF|maps|0.515 ms/frame|14.0 calls/frame|TP.drawTab
ZEDQA pfn FPROF|maps|0.498 ms/frame|2.0 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|maps|0.443 ms/frame|20.0 calls/frame|A.borderRounded
ZEDQA pfn FPROF|maps|0.390 ms/frame|3.0 calls/frame|A.drawRadio
ZEDQA pfn FPROF|maps|0.388 ms/frame|14.0 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|maps|0.367 ms/frame|2.0 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|maps|0.347 ms/frame|11.0 calls/frame|Surface.fill
ZEDQA pfn FPROF|maps|0.313 ms/frame|2.0 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|maps|0.268 ms/frame|3.0 calls/frame|M.drawBand
ZEDQA pfn FPROF|maps|0.262 ms/frame|93.3 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|maps|0.245 ms/frame|49.0 calls/frame|Panel.drawText
ZEDQA pfn FPROF|maps|0.243 ms/frame|2.0 calls/frame|CT.layout
ZEDQA pfn FPROF|maps|0.237 ms/frame|6.0 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|maps|0.227 ms/frame|4.0 calls/frame|M.drawButton
ZEDQA pfn FPROF|maps|0.207 ms/frame|2.8 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|maps|0.203 ms/frame|17.0 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|maps|0.170 ms/frame|48.4 calls/frame|ZeD.tr
ZEDQA pfn FPROF|maps|0.168 ms/frame|84.0 calls/frame|Window.drawRect
ZEDQA pfn FPROF|maps|0.158 ms/frame|1.0 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|maps|0.157 ms/frame|47.0 calls/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FPROF|maps|0.155 ms/frame|3.0 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|maps|0.155 ms/frame|63.0 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|maps|0.152 ms/frame|2.0 calls/frame|IR.headFit
ZEDQA pfn FPROF|maps|0.138 ms/frame|14.0 calls/frame|TP.colorSet
ZEDQA pfn FPROF|maps|0.137 ms/frame|10.0 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|maps|0.135 ms/frame|20.0 calls/frame|A.mouseIn
ZEDQA pfn FPROF|maps|0.133 ms/frame|47.0 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|maps|0.132 ms/frame|2.0 calls/frame|A.drawCloseBox
ZEDQA pfn FCALLS|maps|562.0 calls/frame|0.630 ms/frame|T.px
ZEDQA pfn FCALLS|maps|379.0 calls/frame|0.848 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|maps|93.3 calls/frame|0.262 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|maps|84.0 calls/frame|0.168 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|maps|63.0 calls/frame|0.155 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|maps|53.0 calls/frame|0.030 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|maps|52.0 calls/frame|0.087 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|maps|49.0 calls/frame|0.245 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|maps|48.4 calls/frame|0.170 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|maps|47.0 calls/frame|0.133 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|maps|47.0 calls/frame|0.157 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|maps|45.0 calls/frame|0.113 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|maps|38.9 calls/frame|0.047 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|maps|33.4 calls/frame|0.083 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|maps|33.0 calls/frame|0.060 ms/frame|T.line
ZEDQA pfn FCALLS|maps|29.1 calls/frame|0.062 ms/frame|Settings.lite
ZEDQA pfn FCALLS|maps|26.0 calls/frame|0.107 ms/frame|M.lite
ZEDQA pfn FCALLS|maps|25.0 calls/frame|0.042 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|maps|24.4 calls/frame|0.122 ms/frame|Safe.on
ZEDQA pfn FCALLS|maps|24.1 calls/frame|0.027 ms/frame|Scale.root
ZEDQA pfn FCALLS|maps|24.0 calls/frame|0.037 ms/frame|Focus.cuesVisible
ZEDQA pfn FCALLS|maps|20.0 calls/frame|0.443 ms/frame|A.borderRounded
ZEDQA pfn FCALLS|maps|20.0 calls/frame|0.135 ms/frame|A.mouseIn
ZEDQA pfn FCALLS|maps|20.0 calls/frame|0.032 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|maps|18.0 calls/frame|0.027 ms/frame|ZeD.btnCase
ZEDQA pfn FPROF|craft|frames=600
ZEDQA pfn FPROF|craft|9.973 ms/frame|15.1 calls/frame|Safe.guard
ZEDQA pfn FPROF|craft|3.505 ms/frame|1.8 calls/frame|IR.renderItemList
ZEDQA pfn FPROF|craft|1.442 ms/frame|0.9 calls/frame|BeltHUD._prerender
ZEDQA pfn FPROF|craft|0.833 ms/frame|0.9 calls/frame|Craft.render
ZEDQA pfn FPROF|craft|0.818 ms/frame|1.8 calls/frame|Window._drawFrame
ZEDQA pfn FPROF|craft|0.720 ms/frame|1.8 calls/frame|Window._drawTop
ZEDQA pfn FPROF|craft|0.677 ms/frame|6.2 calls/frame|BeltHUD._drawBox
ZEDQA pfn FPROF|craft|0.643 ms/frame|1.8 calls/frame|Window._drawTitleBar
ZEDQA pfn FPROF|craft|0.570 ms/frame|477.8 calls/frame|T.px
ZEDQA pfn FPROF|craft|0.535 ms/frame|215.9 calls/frame|Panel.drawRect
ZEDQA pfn FPROF|craft|0.473 ms/frame|1.8 calls/frame|CT.draw
ZEDQA pfn FPROF|craft|0.458 ms/frame|1.8 calls/frame|Window._drawHelpLine
ZEDQA pfn FPROF|craft|0.448 ms/frame|0.9 calls/frame|Craft.renderBand
ZEDQA pfn FPROF|craft|0.418 ms/frame|12.4 calls/frame|TP.drawTab
ZEDQA pfn FPROF|craft|0.343 ms/frame|10.7 calls/frame|Surface.fill
ZEDQA pfn FPROF|craft|0.340 ms/frame|6.2 calls/frame|M.drawIconButton
ZEDQA pfn FPROF|craft|0.323 ms/frame|12.4 calls/frame|TP.drawIcon
ZEDQA pfn FPROF|craft|0.322 ms/frame|1.8 calls/frame|A.drawGrowBox
ZEDQA pfn FPROF|craft|0.302 ms/frame|10.7 calls/frame|A.borderRounded
ZEDQA pfn FPROF|craft|0.293 ms/frame|1.8 calls/frame|A.drawResizeRidges
ZEDQA pfn FPROF|craft|0.270 ms/frame|4.4 calls/frame|M.drawButton
ZEDQA pfn FPROF|craft|0.250 ms/frame|2.7 calls/frame|M.drawBand
ZEDQA pfn FPROF|craft|0.247 ms/frame|84.7 calls/frame|TM.MeasureStringX
ZEDQA pfn FPROF|craft|0.237 ms/frame|0.9 calls/frame|Craft.renderStaticHeader
ZEDQA pfn FPROF|craft|0.232 ms/frame|5.3 calls/frame|BeltHUD._drawButton
ZEDQA pfn FPROF|craft|0.228 ms/frame|45.3 calls/frame|Panel.drawText
ZEDQA pfn FPROF|craft|0.198 ms/frame|1.8 calls/frame|CT.layout
ZEDQA pfn FPROF|craft|0.185 ms/frame|14.2 calls/frame|A.drawPxIcon
ZEDQA pfn FPROF|craft|0.180 ms/frame|42.1 calls/frame|ZeD.tr
ZEDQA pfn FPROF|craft|0.163 ms/frame|0.9 calls/frame|Stations.drawSelect
ZEDQA pfn FPROF|craft|0.153 ms/frame|2.5 calls/frame|Window._watchBoxes
ZEDQA pfn FPROF|craft|0.140 ms/frame|3.6 calls/frame|A.surfaceFill
ZEDQA pfn FPROF|craft|0.138 ms/frame|77.3 calls/frame|Window.drawRect
ZEDQA pfn FPROF|craft|0.138 ms/frame|0.9 calls/frame|BeltHUD._drawStrap
ZEDQA pfn FPROF|craft|0.132 ms/frame|1.8 calls/frame|M.drawPopupMenu
ZEDQA pfn FPROF|craft|0.127 ms/frame|9.8 calls/frame|Panel.setStencilRect
ZEDQA pfn FPROF|craft|0.125 ms/frame|56.0 calls/frame|Overlay.drawRect
ZEDQA pfn FPROF|craft|0.120 ms/frame|22.4 calls/frame|Safe.on
ZEDQA pfn FPROF|craft|0.115 ms/frame|40.9 calls/frame|TM.getFontHeight
ZEDQA pfn FPROF|craft|0.110 ms/frame|3.6 calls/frame|A.drawTriangleDown
ZEDQA pfn FCALLS|craft|477.8 calls/frame|0.570 ms/frame|T.px
ZEDQA pfn FCALLS|craft|215.9 calls/frame|0.535 ms/frame|Panel.drawRect
ZEDQA pfn FCALLS|craft|84.7 calls/frame|0.247 ms/frame|TM.MeasureStringX
ZEDQA pfn FCALLS|craft|77.3 calls/frame|0.138 ms/frame|Window.drawRect
ZEDQA pfn FCALLS|craft|56.0 calls/frame|0.125 ms/frame|Overlay.drawRect
ZEDQA pfn FCALLS|craft|47.1 calls/frame|0.033 ms/frame|IR.modelGen
ZEDQA pfn FCALLS|craft|46.2 calls/frame|0.088 ms/frame|Panel.addHitZone
ZEDQA pfn FCALLS|craft|45.3 calls/frame|0.228 ms/frame|Panel.drawText
ZEDQA pfn FCALLS|craft|42.1 calls/frame|0.180 ms/frame|ZeD.tr
ZEDQA pfn FCALLS|craft|40.9 calls/frame|0.115 ms/frame|TM.getFontHeight
ZEDQA pfn FCALLS|craft|40.0 calls/frame|0.080 ms/frame|Panel.drawTextureScaled
ZEDQA pfn FCALLS|craft|35.5 calls/frame|0.087 ms/frame|Panel.drawTextureScaledAspect
ZEDQA pfn FCALLS|craft|34.3 calls/frame|0.053 ms/frame|Window.titleBarHeight
ZEDQA pfn FCALLS|craft|32.0 calls/frame|0.078 ms/frame|Safe.pieceOff
ZEDQA pfn FCALLS|craft|25.8 calls/frame|0.050 ms/frame|T.line
ZEDQA pfn FCALLS|craft|22.4 calls/frame|0.120 ms/frame|Safe.on
ZEDQA pfn FCALLS|craft|20.8 calls/frame|0.032 ms/frame|Scale.root
ZEDQA pfn FCALLS|craft|20.4 calls/frame|0.032 ms/frame|Focus.liveZone
ZEDQA pfn FCALLS|craft|19.5 calls/frame|0.017 ms/frame|ZeD.btnCase
ZEDQA pfn FCALLS|craft|18.8 calls/frame|0.043 ms/frame|Settings.lite
ZEDQA pfn FCALLS|craft|18.7 calls/frame|0.038 ms/frame|Text.measureEpoch
ZEDQA pfn FCALLS|craft|18.7 calls/frame|0.028 ms/frame|Surface.windowOf
ZEDQA pfn FCALLS|craft|16.0 calls/frame|0.068 ms/frame|M.lite
ZEDQA pfn FCALLS|craft|15.7 calls/frame|0.015 ms/frame|ZeD.windowsFor
ZEDQA pfn FCALLS|craft|15.1 calls/frame|9.973 ms/frame|Safe.guard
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
