# ZeD-UI regression - 2026-12-07 16:18 - fullscreen4k (3840x2160 fullscreen)

| | |
|---|---|
| Started | 2026-12-07 16:18:14 |
| Finished | 2026-12-07 16:24:51 (6 min 37 s) |
| Mode | fullscreen4k (3840x2160 fullscreen) |
| Display | fontSize=3 fullScreen=false height=2160 width=3840 |
| Game build | 42.23.0-RC2 a394c913e1 |
| Mod version | 1.0.24 |
| Save | Saves/Sandbox/ZeD-QA |
| Manifest | %USERPROFILE%\Zomboid\mods\ZeD-UI\ZeDUI\tools\qa\hui2.txt (3 scripts) |
| Result | **3/3 pass**, 0 warn, 0 fail, 0 timeout |
| Go numbers | 42560 to 42564 |

Screenshots are in `%USERPROFILE%/Zomboid/Screenshots` (the next run overwrites them). PASS: reached DONE with no ERR line and no Lua error. WARN: DONE with ERR lines of its own, or the script ran twice. FAIL: ok=false, a Java exception in the script's window (with -debug the game logs one even for an error a script catches) or the game lost. TIMEOUT: no DONE in time (the run stops there). Not run: after a timeout, a paused game or a lost game. "(expect ...)" prints are shown, not checked.

## Run notes

- ZeD settings: UI scale 1.75x (4K), additions Vanilla Plus (all on, Restock Casual) (the director's ModOptions.ini kept aside)
- font size: fontSize=3 for the run (was fontSize=3)
- pzrestorewin.ps1 (before a fullscreen run): no backup
- started ProjectZomboid64.exe -debug -nosteam (fullscreen, the director's options.ini)
- loaded; clicked the screen centre (1920,1080) to pass 'click to start'
- the bridge armed in game on Saves/Sandbox/ZeD-QA
- quit: quit to the main menu, then to the desktop (go 42563, 42564)
- font size: the director's line put back (fontSize=3)
- ZeD settings: the director's ModOptions.ini put back
- mod_storage\zed_ui put back as found (3 written by the run removed, 1 restored)

## Results

| # | Script | Tag | Status | Seconds | Screenshots | Notes |
|---:|---|---|---|---:|---|---|
| 1 | zedqa_prelude.lua | pre | PASS | 2 |  |  |
| 2 | hell_kit.lua | hkit | PASS | 1 |  |  |
| 3 | hui2_measure.lua | hui2 | PASS | 279 |  |  |

## Scripts

### 1. zedqa_prelude.lua (`ZEDQA pre`) - PASS, 2 s

- go 42560 at 16:19:37

```text
[ZeD.QA] state #1 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] FPS readout on
[ZeD.QA] windows reset (R)
ZEDQA pre the Lua console was open: closed
ZEDQA pre start
[ZeD.QA] run #1 ok=true
[ZeD.QA] FPS readout: font heights Small 33, Medium 28, Code 22; screen 3840x2160
ZEDQA pre char true world true speed 1 ticks 60 frames 61
ZEDQA pre search overlay: enabled false, override false, manager false
ZEDQA layout pre default
ZEDQA pre layout char 1134,0 777x735 rolled false pinned true/true
ZEDQA pre layout world 1929,0 777x735 rolled false pinned true/true
ZEDQA pre ZeD version=1.0.24 dir=%USERPROFILE%\Zomboid\mods\ZeD-UI
ZEDQA pre tabs: Character loot | World loot
ZEDQA pre DONE
```

### 2. hell_kit.lua (`ZEDQA hkit`) - PASS, 1 s

- go 42561 at 16:19:42

```text
[ZeD.QA] state #2 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hkit items 50 of 54, car kinds 22 of 24
[ZeD.QA] run #2 ok=true
ZEDQA hkit ready: HELL.run(step, tag) for steps 1 to 3
ZEDQA hkit VERDICT PASS 1
ZEDQA hkit DONE
```

### 3. hui2_measure.lua (`ZEDQA hui2`) - PASS, 279 s

- go 42562 at 16:19:46

```text
[ZeD.QA] state #3 speed=1 paused=false player=925,13040 grid=19 inCar=false vehicles=32 missing=get
[ZeD.QA] windows reset (R)
ZEDQA hui2 WRAP|ISInventoryPage.update|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 WRAP|ISInventoryPage.prerender|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 WRAP|ISInventoryPage.render|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 WRAP|ISInventoryPage.refreshBackpacks|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 WRAP|ISInventoryPage.updateContainerHighlight|ZeD-UI:client/ZeD/ZeD_WorldWindow.lua
ZEDQA hui2 WRAP|ISInventoryPane.update|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPane.prerender|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPane.render|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPane.refreshContainer|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPane.updateTooltip|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPane.updateWorldObjectHighlight|game:client/ISUI/ISInventoryPane.lua
ZEDQA hui2 WRAP|ISInventoryPage.dirtyUI|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 WRAP|ISInventoryPage.OnContainerUpdate|game:client/ISUI/ISInventoryPage.lua
ZEDQA hui2 MODS|ZeD_UI,ZeDLoadouts,Dishes
ZEDQA hui2 measuring starts; screen 3840x2160
[ZeD.QA] run #3 ok=true
ZEDQA hui2 staged step 1 (heavy) at 4 s, live zombies 100
ZEDQA hui2 staged step 2 (heavier) at 9.9 s, live zombies 250
ZEDQA hui2 shot hell_4k_hui_world.png
ZEDQA hui2 SPIKE|zed|shut|t=2163|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=7|other=29|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|shut|t=2198|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=3|other=32|top=UI:WaterMarkUI:render=2ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2243|ms=45|ticks=1|uiUpdate=0|zedList=-|measured=4|other=41|top=UI:ZeD_BeltHUD:prerender=3ms/1,UI:ZeD_MoodleNote:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|shut|t=2290|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=4|other=43|top=UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2340|ms=50|ticks=1|uiUpdate=0|zedList=-|measured=4|other=46|top=UI:ZeD_BeltHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2384|ms=44|ticks=1|uiUpdate=0|zedList=-|measured=6|other=38|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,SUB:ZeD_BeltHUD:_drawStrap=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2433|ms=49|ticks=1|uiUpdate=1|zedList=-|measured=4|other=45|top=UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPane.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ISEquippedItem:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2481|ms=48|ticks=1|uiUpdate=0|zedList=-|measured=4|other=44|top=UI:WaterMarkUI:render=2ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|shut|t=2520|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=3|other=36|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2566|ms=46|ticks=1|uiUpdate=1|zedList=-|measured=3|other=43|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBuckle=2ms/1,ISInventoryPage.update=1ms/2
ZEDQA hui2 SPIKE|zed|shut|t=2608|ms=42|ticks=1|uiUpdate=0|zedList=-|measured=3|other=39|top=SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=2681|ms=42|ticks=1|uiUpdate=1|zedList=-|measured=4|other=38|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=6826|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=7|other=32|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_MoodleNote:render=2ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|shut|t=7014|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=1|other=38|top=SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=7056|ms=42|ticks=1|uiUpdate=1|zedList=-|measured=5|other=37|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:WaterMarkUI:render=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,SUB:ZeD.HintStrip.prompts=1ms/1,UI:ZeD_HintStripHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=8738|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=2|other=37|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=8774|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=4|other=32|top=SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=12974|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=5|other=33|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:WaterMarkUI:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=13009|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=1|other=34|top=ISInventoryPage.update=1ms/2,UI:ZeD_ErrorMarker:update=0ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=13044|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=1|other=34|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=13366|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=4|other=33|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:ISContextMenu:update=1ms/1,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=13709|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=5|other=30|top=ISInventoryPage.update=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=13745|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=2|other=34|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
    LOG  : Lua          f:1946> ZEDQA hui2 SPIKE|zed|shut|t=13916|ms=38|ticks=1|uiUpdate=1|zedList=-|measured=3|other=35|top=UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7,SUB:ZeD_BeltHUD:_drawButton=1ms/6
    OG  : Lua          f:1950> ZEDQA hui2 SPIKE|zed|shut|t=14063|ms=58|ticks=1|uiUpdate=1|zedList=-|measured=8|other=50|top=UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawButton=1ms/6,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|shut|t=14519|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=14601|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=3|other=32|top=UI:ISEquippedItem:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=14837|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=1|other=34|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=15836|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=2|other=35|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=15953|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=9|other=28|top=UI:ZeD_HintStripHUD:prerender=3ms/1,SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_ErrorNotice:prerender=2ms/1,ISInventoryPage.update=1ms/2,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|shut|t=15996|ms=43|ticks=1|uiUpdate=0|zedList=-|measured=3|other=40|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16030|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16069|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=6|other=33|top=UI:ZeD_BeltHUD:prerender=4ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ISEquippedItem:render=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16109|ms=40|ticks=1|uiUpdate=0|zedList=-|measured=1|other=39|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16188|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=6|other=41|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,ISInventoryPage.update=1ms/2,UI:ISButtonPrompt:prerender=1ms/1,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16226|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=2|other=36|top=SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16261|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=2|other=33|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=16638|ms=38|ticks=1|uiUpdate=1|zedList=-|measured=7|other=31|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,ISInventoryPage.update=2ms/2,UI:ZeD_ActionBarLayer:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=17324|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=6|other=30|top=ISInventoryPage.updateContainerHighlight=2ms/2,ISInventoryPage.update=2ms/2,UI:WaterMarkUI:render=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:ZeD_BeltHUD:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|shut|t=17493|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=4|other=34|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=18028|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=4|other=37|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=18164|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=5|other=30|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ISEquippedItem:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|shut|t=18381|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=2|other=35|top=SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|shut|t=20029|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=6|other=28|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SCENE|zed|shut|secs=20|frames=832|avgMs=24.1|p50=23|p95=34|p99=44|worst=58|over33=44|over50=1
ZEDQA hui2 LONGEST|zed|shut|47,48,49,50,58
ZEDQA hui2 BEAT|zed|shut|spikes=44|withUIUpdate=21 (frames with one: 22%)|beat100=0.08|beat500=0.11|beat1000=0.13|gaps=35,45,47,50,44,49,48,39,46,42,73,4145,188,42,1682
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_BeltHUD:prerender|ms/s=54.25|calls/s=41.5|ms/call=1.31
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_drawBox|ms/s=23.49|calls/s=290.4|ms/call=0.08
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_HintStripHUD:prerender|ms/s=12.47|calls/s=41.5|ms/call=0.30
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD.HintStrip.prompts|ms/s=10.77|calls/s=41.5|ms/call=0.26
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_drawButton|ms/s=9.17|calls/s=248.9|ms/call=0.04
ZEDQA hui2 PIECE|zed|shut|UI:WaterMarkUI:render|ms/s=6.78|calls/s=41.5|ms/call=0.16
ZEDQA hui2 PIECE|zed|shut|ISInventoryPage.update|ms/s=4.84|calls/s=18.0|ms/call=0.27
ZEDQA hui2 PIECE|zed|shut|UI:ISEquippedItem:prerender|ms/s=3.99|calls/s=41.5|ms/call=0.10
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_ErrorNotice:prerender|ms/s=3.34|calls/s=41.5|ms/call=0.08
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_drawStrap|ms/s=3.14|calls/s=41.5|ms/call=0.08
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_Watch:prerender|ms/s=2.94|calls/s=41.5|ms/call=0.07
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_ActionBarLayer:prerender|ms/s=2.49|calls/s=41.5|ms/call=0.06
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_layoutCached|ms/s=2.44|calls/s=41.5|ms/call=0.06
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_MoodleNote:render|ms/s=2.29|calls/s=41.5|ms/call=0.06
ZEDQA hui2 PIECE|zed|shut|UI:ZeD_MoodleLayer:prerender|ms/s=1.84|calls/s=41.5|ms/call=0.04
ZEDQA hui2 PIECE|zed|shut|UI:ISEquippedItem:render|ms/s=1.75|calls/s=41.5|ms/call=0.04
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD.Belt.slots|ms/s=1.65|calls/s=41.5|ms/call=0.04
ZEDQA hui2 PIECE|zed|shut|UI:ISHotbar:update|ms/s=1.05|calls/s=9.0|ms/call=0.12
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_drawBuckle|ms/s=1.00|calls/s=41.5|ms/call=0.02
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD_BeltHUD:_tooltip|ms/s=0.25|calls/s=41.5|ms/call=0.01
ZEDQA hui2 PIECE|zed|shut|SUB:ZeD.HintStrip.teach|ms/s=0.15|calls/s=41.5|ms/call=0.00
ZEDQA hui2 CALLER|zed|shut|ISInventoryPage.updateContainerHighlight|x17|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|zed|shut|ISInventoryPage.updateContainerHighlight|360 in 20 s
ZEDQA hui2 SPIKE|zed|stand|t=166|ms=52|ticks=1|uiUpdate=0|zedList=-|measured=3|other=49|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=207|ms=41|ticks=1|uiUpdate=1|zedList=-|measured=4|other=37|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=241|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:WaterMarkUI:render=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=306|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=3|other=33|top=ISInventoryPage.update=1ms/2,UI:ZeD_Window:update=1ms/5,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=495|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=1|other=33|top=UI:ZeD_Window:prerender=1ms/2,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=648|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=6|other=29|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,ISInventoryPage.update=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=697|ms=49|ticks=1|uiUpdate=0|zedList=-|measured=2|other=47|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=731|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=5|other=29|top=UI:ZeD_Window:prerender=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_HintStripHUD:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|stand|t=765|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=3|other=31|top=UI:MainScreen:update=1ms/1,UI:ISEquippedItem:render=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=864|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=5|other=36|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=899|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=6|other=29|top=UI:ZeD_Window:prerender=3ms/2,UI:ISBackButtonWheel:update=2ms/1,ISInventoryPage.update=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=936|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=2|other=35|top=UI:WaterMarkUI:render=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1034|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=2|other=36|top=UI:ZeD_HintStripHUD:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1069|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=7|other=28|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1111|ms=42|ticks=1|uiUpdate=1|zedList=-|measured=1|other=41|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1149|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=2|other=36|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1199|ms=50|ticks=1|uiUpdate=0|zedList=-|measured=2|other=48|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=1239|ms=40|ticks=1|uiUpdate=1|zedList=-|measured=2|other=38|top=UI:ZeD_HintStripHUD:update=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1277|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=7|other=31|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_Window:prerender=3ms/2,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1314|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=4|other=33|top=UI:ISEquippedItem:prerender=2ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1368|ms=54|ticks=1|uiUpdate=1|zedList=-|measured=5|other=49|top=UI:ZeD_Window:prerender=2ms/2,ISInventoryPage.update=1ms/2,UI:WaterMarkUI:render=1ms/1,UI:ZeD_Window:update=1ms/5
ZEDQA hui2 SPIKE|zed|stand|t=1407|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=1|other=38|top=UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1725|ms=45|ticks=1|uiUpdate=1|zedList=-|measured=5|other=40|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1882|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=2|other=34|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=1922|ms=40|ticks=1|uiUpdate=1|zedList=-|measured=8|other=32|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,ISInventoryPage.update=2ms/2,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=1960|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=1|other=37|top=SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2142|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=9|other=25|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,ISInventoryPage.update=2ms/2,UI:ZeD_Window:prerender=2ms/2,UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2243|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=2|other=37|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2280|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=5|other=32|top=ISInventoryPage.update=2ms/2,UI:ZeD_MoodleNote:render=1ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=2347|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=6|other=30|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=2382|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=5|other=30|top=ISInventoryPage.update=1ms/2,UI:ZeD_Window:update=1ms/5,UI:ZeD_ActionBarLayer:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2629|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=2|other=32|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|stand|t=2760|ms=46|ticks=1|uiUpdate=1|zedList=-|measured=3|other=43|top=UI:ISBackButtonWheel:update=1ms/1,UI:WaterMarkUI:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2794|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=5|other=29|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2862|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=4|other=31|top=UI:ZeD_Window:update=2ms/5,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|stand|t=2899|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=4|other=33|top=UI:ZeD_Window:prerender=3ms/2,SUB:ZeD_BeltHUD:_drawBuckle=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=2968|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=4|other=35|top=ISInventoryPage.update=1ms/2,UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3204|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=8|other=26|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=3278|ms=45|ticks=1|uiUpdate=0|zedList=-|measured=4|other=41|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:prerender=2ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3326|ms=48|ticks=1|uiUpdate=1|zedList=-|measured=3|other=45|top=ISInventoryPage.update=1ms/2,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3455|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=5|other=31|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_Watch:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBuckle=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=3560|ms=42|ticks=1|uiUpdate=1|zedList=-|measured=2|other=40|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=3595|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=3|other=32|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3632|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=6|other=31|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|stand|t=3668|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=5|other=31|top=UI:ZeD_Window:update=2ms/5,UI:ZeD_Window:prerender=2ms/2,UI:ISEquippedItem:render=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=3796|ms=41|ticks=1|uiUpdate=1|zedList=-|measured=4|other=37|top=ISInventoryPage.update=1ms/2,UI:ZeD_Window:update=1ms/5,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3845|ms=49|ticks=1|uiUpdate=0|zedList=-|measured=6|other=43|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_Window:prerender=2ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3917|ms=40|ticks=1|uiUpdate=1|zedList=-|measured=3|other=37|top=UI:ZeD_MessagesToasts:prerender=2ms/4,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=3953|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=4|other=32|top=UI:ZeD_MoodleNote:render=2ms/1,UI:ZeD_Watch:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=3995|ms=42|ticks=1|uiUpdate=0|zedList=-|measured=1|other=41|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4030|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=5|other=30|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:update=2ms/5,SUB:ZeD_BeltHUD:_layoutCached=2ms/1,UI:ZeD_MoodleNote:render=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4071|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=5|other=36|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4135|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=6|other=28|top=UI:ZeD_Window:update=2ms/5,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4299|ms=44|ticks=1|uiUpdate=0|zedList=-|measured=5|other=39|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4334|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=2|other=33|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=4377|ms=43|ticks=1|uiUpdate=1|zedList=-|measured=5|other=38|top=ISInventoryPage.update=2ms/2,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|stand|t=4413|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=2|other=34|top=UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4731|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=7|other=30|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_Window:update=2ms/5,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4801|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=2|other=35|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|stand|t=4838|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=3|other=34|top=UI:ZeD_Window:prerender=2ms/2,ISInventoryPage.updateContainerHighlight=1ms/2,ISInventoryPage.update=1ms/2
ZEDQA hui2 SCENE|zed|stand|secs=30|frames=786|avgMs=38.2|p50=36|p95=55|p99=80|worst=104|over33=535|over50=54
ZEDQA hui2 LONGEST|zed|stand|86,90,93,94,104
ZEDQA hui2 BEAT|zed|stand|spikes=535|withUIUpdate=225 (frames with one: 32%)|beat100=0.03|beat500=0.04|beat1000=0.01|gaps=41,34,65,189,153,49,34,34,99,35,37,98,35,42,38
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_BeltHUD:prerender|ms/s=32.58|calls/s=26.1|ms/call=1.25
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_HintStripHUD:prerender|ms/s=16.32|calls/s=26.1|ms/call=0.62
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_Window:prerender|ms/s=16.32|calls/s=52.3|ms/call=0.31
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD.HintStrip.prompts|ms/s=15.86|calls/s=26.1|ms/call=0.61
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_drawBox|ms/s=12.53|calls/s=182.9|ms/call=0.07
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_drawButton|ms/s=5.02|calls/s=156.8|ms/call=0.03
ZEDQA hui2 PIECE|zed|stand|ISInventoryPage.update|ms/s=4.95|calls/s=17.0|ms/call=0.29
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_Window:update|ms/s=4.62|calls/s=42.4|ms/call=0.11
ZEDQA hui2 PIECE|zed|stand|UI:WaterMarkUI:render|ms/s=4.09|calls/s=26.1|ms/call=0.16
ZEDQA hui2 PIECE|zed|stand|UI:ISEquippedItem:prerender|ms/s=3.23|calls/s=26.1|ms/call=0.12
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_drawStrap|ms/s=2.16|calls/s=26.1|ms/call=0.08
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_layoutCached|ms/s=1.76|calls/s=26.1|ms/call=0.07
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_ErrorNotice:prerender|ms/s=1.73|calls/s=26.1|ms/call=0.07
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_Watch:prerender|ms/s=1.70|calls/s=26.1|ms/call=0.06
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_MoodleNote:render|ms/s=1.63|calls/s=26.1|ms/call=0.06
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD.Belt.slots|ms/s=1.56|calls/s=26.1|ms/call=0.06
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_ActionBarLayer:prerender|ms/s=1.40|calls/s=26.1|ms/call=0.05
ZEDQA hui2 PIECE|zed|stand|UI:ZeD_MoodleLayer:prerender|ms/s=0.96|calls/s=26.1|ms/call=0.04
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_drawBuckle|ms/s=0.40|calls/s=26.1|ms/call=0.02
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD_BeltHUD:_tooltip|ms/s=0.23|calls/s=26.1|ms/call=0.01
ZEDQA hui2 PIECE|zed|stand|SUB:ZeD.HintStrip.teach|ms/s=0.03|calls/s=26.1|ms/call=0.00
ZEDQA hui2 CALLER|zed|stand|ISInventoryPage.updateContainerHighlight|x23|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|zed|stand|ISInventoryPage.updateContainerHighlight|510 in 30 s
ZEDQA hui2 shot hell_4k_hui_zed_stand.png
ZEDQA hui2 NOTE no full crate in reach for the move scene
ZEDQA hui2 SPIKE|zed|move|t=72|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=6|other=29|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=111|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=6|other=33|top=UI:ZeD_Window:prerender=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_MoodleNote:render=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=158|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=3|other=44|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_Window:prerender=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=197|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=1|other=38|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=266|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=8|other=29|top=UI:ZeD_Window:update=2ms/5,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,UI:ZeD_ActionBarLayer:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=304|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=6|other=32|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=345|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=6|other=35|top=UI:ZeD_MessagesToasts:prerender=2ms/4,UI:ZeD_Window:prerender=2ms/2,UI:ZeD_HintStripHUD:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=388|ms=43|ticks=1|uiUpdate=1|zedList=-|measured=5|other=38|top=UI:ZeD_Window:prerender=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.updateContainerHighlight=1ms/2,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=422|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=5|other=29|top=UI:ZeD_MessagesToasts:prerender=2ms/4,UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=457|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=2|other=33|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=493|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=5|other=31|top=UI:ZeD_Window:update=2ms/5,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=531|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=6|other=32|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|move|t=610|ms=49|ticks=1|uiUpdate=1|zedList=-|measured=4|other=45|top=ISInventoryPage.update=1ms/2,UI:ZeD_Window:update=1ms/5,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=646|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=4|other=32|top=UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=698|ms=52|ticks=1|uiUpdate=0|zedList=-|measured=3|other=49|top=UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=745|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=8|other=39|top=UI:ZeD_Window:update=2ms/5,SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,UI:WaterMarkUI:render=2ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|move|t=781|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=1|other=35|top=UI:ISEquippedItem:render=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=815|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=896|ms=81|ticks=1|uiUpdate=1|zedList=-|measured=4|other=77|top=ISInventoryPage.update=2ms/2,UI:ZeD_Window:prerender=2ms/2,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=937|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=2|other=39|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=984|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=9|other=38|top=UI:ZeD_BeltHUD:prerender=5ms/1,SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawBox=3ms/7,SUB:ZeD_BeltHUD:_drawBuckle=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1114|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=3|other=32|top=UI:ZeD_Window:prerender=2ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1150|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=3|other=33|top=UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1210|ms=60|ticks=1|uiUpdate=1|zedList=-|measured=6|other=54|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1246|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=3|other=33|top=SUB:ZeD.HintStrip.prompts=1ms/1,UI:ZeD_HintStripHUD:prerender=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_MoodleLayer:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1280|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:ISEquippedItem:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1412|ms=40|ticks=1|uiUpdate=0|zedList=-|measured=8|other=32|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1451|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=4|other=35|top=UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPane.update=1ms/2,UI:ZeD_Window:prerender=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=1486|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=3|other=32|top=UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorNotice:render=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1520|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=1|other=33|top=UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=1556|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=4|other=32|top=UI:ZeD_Window:update=2ms/5,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1594|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=3|other=35|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=1648|ms=54|ticks=1|uiUpdate=0|zedList=-|measured=5|other=49|top=SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,UI:WaterMarkUI:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1684|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=3|other=33|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.Belt.slots=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=1737|ms=53|ticks=1|uiUpdate=0|zedList=-|measured=1|other=52|top=UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=1773|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=2|other=34|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=1810|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=4|other=33|top=UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ISBackButtonWheel:update=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1846|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=6|other=30|top=UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD.HintStrip.prompts=3ms/1,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=1920|ms=74|ticks=1|uiUpdate=0|zedList=-|measured=1|other=73|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=1976|ms=56|ticks=1|uiUpdate=1|zedList=-|measured=7|other=49|top=ISInventoryPage.update=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ISEquippedItem:render=1ms/1,UI:ZeD_Window:prerender=1ms/2,UI:ZeD_Watch:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=2013|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=3|other=34|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBuckle=1ms/1,UI:ZeD_Window:prerender=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=2049|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=6|other=30|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:ZeD_BeltHUD:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|move|t=2089|ms=40|ticks=1|uiUpdate=1|zedList=-|measured=3|other=37|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:WaterMarkUI:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2123|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=1|other=33|top=UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=2193|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=5|other=32|top=UI:ZeD_Window:update=2ms/5,UI:ZeD_HintStripHUD:prerender=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=2241|ms=48|ticks=1|uiUpdate=0|zedList=-|measured=3|other=45|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.Belt.slots=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=2279|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=6|other=32|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_Window:prerender=2ms/2,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2374|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=3|other=32|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=2482|ms=42|ticks=1|uiUpdate=0|zedList=-|measured=11|other=31|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_Window:prerender=2ms/2,UI:ZeD_ActionBarLayer:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2516|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=2|other=32|top=UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2552|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=3|other=33|top=UI:ZeD_Window:update=1ms/5,SUB:ZeD_BeltHUD:_drawStrap=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=2592|ms=40|ticks=1|uiUpdate=0|zedList=-|measured=2|other=38|top=UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2671|ms=47|ticks=1|uiUpdate=1|zedList=-|measured=5|other=42|top=UI:ZeD_BeltHUD:prerender=3ms/1,ISInventoryPage.update=2ms/2,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=2709|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=8|other=30|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ZeD_Window:prerender=2ms/2,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|move|t=2776|ms=67|ticks=1|uiUpdate=0|zedList=-|measured=5|other=62|top=UI:ZeD_MoodleNote:render=2ms/1,UI:ZeD_Watch:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2819|ms=43|ticks=1|uiUpdate=1|zedList=-|measured=1|other=42|top=UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorMarker:update=0ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=2889|ms=70|ticks=1|uiUpdate=0|zedList=-|measured=3|other=67|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.Belt.slots=1ms/1,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SPIKE|zed|move|t=2938|ms=49|ticks=1|uiUpdate=1|zedList=-|measured=7|other=42|top=UI:ZeD_HintStripHUD:prerender=3ms/1,SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|move|t=2975|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=2|other=35|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|move|t=3161|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=7|other=29|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:WaterMarkUI:render=2ms/1,ISInventoryPage.update=1ms/2,UI:ZeD_Window:prerender=1ms/2
ZEDQA hui2 SCENE|zed|move|secs=40|frames=1078|avgMs=37.1|p50=34|p95=56|p99=79|worst=112|over33=588|over50=84
ZEDQA hui2 LONGEST|zed|move|87,87,87,97,112
ZEDQA hui2 BEAT|zed|move|spikes=588|withUIUpdate=248 (frames with one: 31%)|beat100=0.03|beat500=0.06|beat1000=0.01|gaps=39,47,39,69,38,41,43,34,35,36,38,79,36,52,47
ZEDQA hui2 PIECE|zed|move|UI:ZeD_BeltHUD:prerender|ms/s=34.67|calls/s=26.9|ms/call=1.29
ZEDQA hui2 PIECE|zed|move|UI:ZeD_Window:prerender|ms/s=17.58|calls/s=53.8|ms/call=0.33
ZEDQA hui2 PIECE|zed|move|UI:ZeD_HintStripHUD:prerender|ms/s=16.76|calls/s=26.9|ms/call=0.62
ZEDQA hui2 PIECE|zed|move|SUB:ZeD.HintStrip.prompts|ms/s=15.78|calls/s=26.9|ms/call=0.59
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_drawBox|ms/s=13.29|calls/s=188.5|ms/call=0.07
ZEDQA hui2 PIECE|zed|move|ISInventoryPage.update|ms/s=5.49|calls/s=16.9|ms/call=0.33
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_drawButton|ms/s=5.24|calls/s=161.5|ms/call=0.03
ZEDQA hui2 PIECE|zed|move|UI:ZeD_Window:update|ms/s=4.82|calls/s=42.2|ms/call=0.11
ZEDQA hui2 PIECE|zed|move|UI:WaterMarkUI:render|ms/s=4.32|calls/s=26.9|ms/call=0.16
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_drawStrap|ms/s=3.32|calls/s=26.9|ms/call=0.12
ZEDQA hui2 PIECE|zed|move|UI:ISEquippedItem:prerender|ms/s=3.17|calls/s=26.9|ms/call=0.12
ZEDQA hui2 PIECE|zed|move|UI:ZeD_Watch:prerender|ms/s=2.50|calls/s=26.9|ms/call=0.09
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_layoutCached|ms/s=1.97|calls/s=26.9|ms/call=0.07
ZEDQA hui2 PIECE|zed|move|SUB:ZeD.Belt.slots|ms/s=1.62|calls/s=26.9|ms/call=0.06
ZEDQA hui2 PIECE|zed|move|UI:ZeD_ErrorNotice:prerender|ms/s=1.55|calls/s=26.9|ms/call=0.06
ZEDQA hui2 PIECE|zed|move|UI:ZeD_ActionBarLayer:prerender|ms/s=1.52|calls/s=26.9|ms/call=0.06
ZEDQA hui2 PIECE|zed|move|UI:ISEquippedItem:render|ms/s=1.20|calls/s=26.9|ms/call=0.04
ZEDQA hui2 PIECE|zed|move|UI:ZeD_MoodleLayer:prerender|ms/s=1.15|calls/s=26.9|ms/call=0.04
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_drawBuckle|ms/s=0.52|calls/s=26.9|ms/call=0.02
ZEDQA hui2 PIECE|zed|move|SUB:ZeD_BeltHUD:_tooltip|ms/s=0.12|calls/s=26.9|ms/call=0.00
ZEDQA hui2 PIECE|zed|move|SUB:ZeD.HintStrip.teach|ms/s=0.07|calls/s=26.9|ms/call=0.00
ZEDQA hui2 CALLER|zed|move|ISInventoryPage.updateContainerHighlight|x30|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|zed|move|ISInventoryPage.updateContainerHighlight|678 in 40 s
ZEDQA hui2 NOTE move: 0 batches of up to 12 things moved
ZEDQA hui2 SPIKE|zed|turn1|t=3965|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=3|other=36|top=ISInventoryPage.update=1ms/2,UI:ZeD_Window:update=1ms/3,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=5164|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=1|other=34|top=UI:ZeD_BeltHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=5199|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=4|other=31|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=5651|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=2|other=32|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=5693|ms=42|ticks=1|uiUpdate=1|zedList=-|measured=6|other=36|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ISHotbar:update=1ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=5731|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=2|other=36|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_ActionBarLayer:prerender=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=6758|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=9|other=27|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,SUB:ZeD_BeltHUD:_drawStrap=2ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_MoodleLayer:prerender=2ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=6896|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=3|other=31|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_MoodleNote:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|turn1|t=7152|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=5|other=32|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:WaterMarkUI:render=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|turn1|t=7196|ms=44|ticks=1|uiUpdate=0|zedList=-|measured=5|other=39|top=SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ZeD_HintStripHUD:render=2ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=8255|ms=38|ticks=1|uiUpdate=1|zedList=-|measured=8|other=30|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD.HintStrip.prompts=3ms/1,UI:ZeD_HintStripHUD:prerender=3ms/1,UI:ISHotbar:update=2ms/1,SUB:ZeD_BeltHUD:_layoutCached=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|turn1|t=8686|ms=39|ticks=1|uiUpdate=1|zedList=-|measured=9|other=30|top=UI:ZeD_BeltHUD:prerender=4ms/1,SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawStrap=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|turn1|t=8734|ms=48|ticks=1|uiUpdate=0|zedList=-|measured=2|other=46|top=SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_ErrorNotice:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=8802|ms=38|ticks=1|uiUpdate=1|zedList=-|measured=5|other=33|top=UI:WaterMarkUI:render=2ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_ErrorNotice:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|turn1|t=8836|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=4|other=30|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawStrap=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=8909|ms=40|ticks=1|uiUpdate=1|zedList=-|measured=11|other=29|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,ISInventoryPage.update=2ms/2,SUB:ZeD_BeltHUD:_drawButton=2ms/6,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.updateContainerHighlight=1ms/2
ZEDQA hui2 SPIKE|zed|turn1|t=8947|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=3|other=35|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,SUB:ZeD_BeltHUD:_tooltip=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=8986|ms=39|ticks=1|uiUpdate=0|zedList=-|measured=5|other=34|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:WaterMarkUI:render=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=9021|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=5|other=30|top=UI:ZeD_BeltHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_drawButton=2ms/6,ISInventoryPage.updateContainerHighlight=1ms/2,ISInventoryPage.update=1ms/2
ZEDQA hui2 SPIKE|zed|turn1|t=9255|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=3|other=33|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawStrap=2ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|turn1|t=9296|ms=41|ticks=1|uiUpdate=0|zedList=-|measured=4|other=37|top=UI:ZeD_BeltHUD:prerender=2ms/1,UI:ZeD_MoodleNote:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:WaterMarkUI:render=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=10355|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=2|other=32|top=ISInventoryPage.update=1ms/2,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=10389|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=7|other=27|top=SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_HintStripHUD:prerender=4ms/1,UI:ISEquippedItem:prerender=1ms/1,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=10620|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=7|other=30|top=SUB:ZeD.HintStrip.prompts=5ms/1,UI:ZeD_HintStripHUD:prerender=5ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_layoutCached=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7
ZEDQA hui2 SPIKE|zed|turn1|t=11091|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=2|other=34|top=UI:ISEquippedItem:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=11251|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=8|other=26|top=UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_Window:update=1ms/3
ZEDQA hui2 SPIKE|zed|turn1|t=12870|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=2|other=33|top=SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD.HintStrip.prompts=0ms/1
ZEDQA hui2 SPIKE|zed|turn1|t=12907|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=5|other=32|top=SUB:ZeD.HintStrip.prompts=2ms/1,UI:ZeD_HintStripHUD:prerender=2ms/1,UI:WaterMarkUI:render=1ms/1,SUB:ZeD_BeltHUD:_drawBox=1ms/7,UI:ZeD_BeltHUD:prerender=1ms/1,UI:ZeD_Watch:prerender=1ms/1
ZEDQA hui2 SCENE|zed|turn1|secs=15|frames=600|avgMs=25.0|p50=24|p95=33|p99=39|worst=48|over33=28|over50=0
ZEDQA hui2 LONGEST|zed|turn1|40,41,42,44,48
ZEDQA hui2 BEAT|zed|turn1|spikes=28|withUIUpdate=12 (frames with one: 22%)|beat100=0.09|beat500=0.26|beat1000=0.24|gaps=1199,35,452,42,38,1027,138,256,44,1059,431,48,68,34,73
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_BeltHUD:prerender|ms/s=52.89|calls/s=39.9|ms/call=1.32
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_drawBox|ms/s=21.56|calls/s=279.4|ms/call=0.08
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_HintStripHUD:prerender|ms/s=19.89|calls/s=39.9|ms/call=0.50
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD.HintStrip.prompts|ms/s=17.96|calls/s=39.9|ms/call=0.45
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_drawButton|ms/s=8.45|calls/s=239.5|ms/call=0.04
ZEDQA hui2 PIECE|zed|turn1|UI:WaterMarkUI:render|ms/s=6.79|calls/s=39.9|ms/call=0.17
ZEDQA hui2 PIECE|zed|turn1|ISInventoryPage.update|ms/s=6.25|calls/s=17.7|ms/call=0.35
ZEDQA hui2 PIECE|zed|turn1|UI:ISEquippedItem:prerender|ms/s=5.99|calls/s=39.9|ms/call=0.15
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_drawStrap|ms/s=4.52|calls/s=39.9|ms/call=0.11
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_Watch:prerender|ms/s=3.53|calls/s=39.9|ms/call=0.09
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_ErrorNotice:prerender|ms/s=3.26|calls/s=39.9|ms/call=0.08
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_layoutCached|ms/s=2.73|calls/s=39.9|ms/call=0.07
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_ActionBarLayer:prerender|ms/s=2.20|calls/s=39.9|ms/call=0.06
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_MoodleNote:render|ms/s=1.93|calls/s=39.9|ms/call=0.05
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_MoodleLayer:prerender|ms/s=1.86|calls/s=39.9|ms/call=0.05
ZEDQA hui2 PIECE|zed|turn1|UI:ZeD_Window:update|ms/s=1.66|calls/s=26.5|ms/call=0.06
ZEDQA hui2 PIECE|zed|turn1|UI:ISEquippedItem:render|ms/s=1.46|calls/s=39.9|ms/call=0.04
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD.Belt.slots|ms/s=1.40|calls/s=39.9|ms/call=0.04
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_drawBuckle|ms/s=0.93|calls/s=39.9|ms/call=0.02
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD_BeltHUD:_tooltip|ms/s=0.27|calls/s=39.9|ms/call=0.01
ZEDQA hui2 PIECE|zed|turn1|SUB:ZeD.HintStrip.teach|ms/s=0.07|calls/s=39.9|ms/call=0.00
ZEDQA hui2 CALLER|zed|turn1|ISInventoryPage.updateContainerHighlight|x13|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|zed|turn1|ISInventoryPage.updateContainerHighlight|268 in 15 s
ZEDQA hui2 SPIKE|game|turn2|t=89|ms=37|ticks=1|uiUpdate=0|zedList=-|measured=0|other=37|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=123|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=1|other=33|top=ISInventoryPage.update=1ms/2,UI:ZeD_ErrorMarker:update=0ms/1,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=157|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=1|other=33|top=UI:ZeD_MessagesToasts:prerender=1ms/4,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=592|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=0|other=34|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=1343|ms=34|ticks=1|uiUpdate=1|zedList=-|measured=1|other=33|top=ISInventoryPane.update=1ms/2,UI:ZeD_HintStripHUD:update=0ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=2375|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=0|other=34|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=3408|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=0|other=38|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=3462|ms=54|ticks=1|uiUpdate=0|zedList=-|measured=0|other=54|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=3528|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=0|other=36|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=3564|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=1|other=35|top=UI:ZeD_HintStripHUD:prerender=1ms/1,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_MessagesToasts:render=0ms/4
ZEDQA hui2 SPIKE|game|turn2|t=9968|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=1|other=34|top=UI:ZeD_MessagesToasts:prerender=1ms/4,SUB:ZeD.HintStrip.prompts=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=10004|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=0|other=36|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=12970|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=0|other=34|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn2|t=13808|ms=58|ticks=1|uiUpdate=1|zedList=-|measured=1|other=57|top=ISInventoryPage.updateContainerHighlight=1ms/2,ISInventoryPage.update=1ms/2,UI:ZeD_HintStripHUD:update=0ms/1
ZEDQA hui2 SCENE|game|turn2|secs=15|frames=599|avgMs=25.1|p50=24|p95=31|p99=36|worst=58|over33=14|over50=2
ZEDQA hui2 LONGEST|game|turn2|36,37,38,54,58
ZEDQA hui2 BEAT|game|turn2|spikes=14|withUIUpdate=3 (frames with one: 22%)|beat100=0.16|beat500=0.37|beat1000=0.14|gaps=34,34,435,751,1032,1033,54,66,36,6404,36,2966,838
ZEDQA hui2 PIECE|game|turn2|UI:WaterMarkUI:render|ms/s=8.04|calls/s=39.8|ms/call=0.20
ZEDQA hui2 PIECE|game|turn2|ISInventoryPage.update|ms/s=4.79|calls/s=17.7|ms/call=0.27
ZEDQA hui2 PIECE|game|turn2|UI:ISEquippedItem:prerender|ms/s=3.92|calls/s=39.8|ms/call=0.10
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_HintStripHUD:prerender|ms/s=1.93|calls/s=39.8|ms/call=0.05
ZEDQA hui2 PIECE|game|turn2|UI:ISEquippedItem:render|ms/s=1.79|calls/s=39.8|ms/call=0.05
ZEDQA hui2 PIECE|game|turn2|ISInventoryPane.update|ms/s=1.33|calls/s=17.7|ms/call=0.08
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_Window:update|ms/s=1.13|calls/s=26.5|ms/call=0.04
ZEDQA hui2 PIECE|game|turn2|UI:WaterMarkUI:prerender|ms/s=1.00|calls/s=39.8|ms/call=0.03
ZEDQA hui2 PIECE|game|turn2|UI:ISHotbar:update|ms/s=0.86|calls/s=8.8|ms/call=0.10
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_MessagesToasts:prerender|ms/s=0.80|calls/s=159.3|ms/call=0.01
ZEDQA hui2 PIECE|game|turn2|ISInventoryPage.updateContainerHighlight|ms/s=0.73|calls/s=17.7|ms/call=0.04
ZEDQA hui2 PIECE|game|turn2|SUB:ZeD.HintStrip.prompts|ms/s=0.33|calls/s=39.8|ms/call=0.01
ZEDQA hui2 PIECE|game|turn2|UI:MainScreen:update|ms/s=0.20|calls/s=8.8|ms/call=0.02
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_MessagesToasts:render|ms/s=0.13|calls/s=159.3|ms/call=0.00
ZEDQA hui2 PIECE|game|turn2|UI:ISButtonPrompt:prerender|ms/s=0.13|calls/s=39.8|ms/call=0.00
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_MessagesToasts:update|ms/s=0.13|calls/s=35.4|ms/call=0.00
ZEDQA hui2 PIECE|game|turn2|UI:ISButtonPrompt:render|ms/s=0.13|calls/s=39.8|ms/call=0.00
ZEDQA hui2 PIECE|game|turn2|UI:ZeD_HintStripHUD:render|ms/s=0.13|calls/s=39.8|ms/call=0.00
ZEDQA hui2 PIECE|game|turn2|SUB:ZeD.HintStrip.teach|ms/s=0.00|calls/s=39.8|ms/call=0.00
ZEDQA hui2 CALLER|game|turn2|ISInventoryPage.updateContainerHighlight|x13|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|game|turn2|ISInventoryPage.updateContainerHighlight|266 in 15 s
ZEDQA hui2 SPIKE|zed|turn3|t=499|ms=38|ticks=1|uiUpdate=0|zedList=-|measured=3|other=35|top=UI:ZeD_BeltHUD:prerender=2ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,UI:ISEquippedItem:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn3|t=775|ms=38|ticks=1|uiUpdate=1|zedList=-|measured=7|other=31|top=UI:ZeD_HintStripHUD:prerender=4ms/1,SUB:ZeD.HintStrip.prompts=4ms/1,UI:ZeD_BeltHUD:prerender=2ms/1,ISInventoryPage.update=1ms/2
ZEDQA hui2 SPIKE|zed|turn3|t=2881|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=4|other=32|top=UI:ZeD_BeltHUD:prerender=4ms/1,SUB:ZeD_BeltHUD:_layoutCached=2ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7
ZEDQA hui2 SPIKE|zed|turn3|t=10587|ms=36|ticks=1|uiUpdate=1|zedList=-|measured=3|other=33|top=UI:ZeD_BeltHUD:prerender=3ms/1,SUB:ZeD_BeltHUD:_drawBox=2ms/7,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SPIKE|zed|turn3|t=13577|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=2|other=33|top=ISInventoryPage.update=1ms/2,SUB:ZeD_BeltHUD:_drawButton=1ms/6,UI:ZeD_BeltHUD:prerender=1ms/1
ZEDQA hui2 SPIKE|zed|turn3|t=14817|ms=40|ticks=1|uiUpdate=0|zedList=-|measured=4|other=36|top=UI:ZeD_BeltHUD:prerender=3ms/1,UI:ISEquippedItem:prerender=1ms/1,SUB:ZeD_BeltHUD:_drawButton=1ms/6
ZEDQA hui2 SCENE|zed|turn3|secs=15|frames=658|avgMs=22.8|p50=22|p95=29|p99=33|worst=40|over33=6|over50=0
ZEDQA hui2 LONGEST|zed|turn3|36,36,38,38,40
ZEDQA hui2 BEAT|zed|turn3|spikes=6|withUIUpdate=4 (frames with one: 21%)|beat100=0.65|beat500=0.10|beat1000=0.64|gaps=276,2106,7706,2990,1240
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_BeltHUD:prerender|ms/s=58.98|calls/s=43.8|ms/call=1.35
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_drawBox|ms/s=25.07|calls/s=306.3|ms/call=0.08
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_HintStripHUD:prerender|ms/s=18.02|calls/s=43.8|ms/call=0.41
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD.HintStrip.prompts|ms/s=16.69|calls/s=43.8|ms/call=0.38
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_drawButton|ms/s=8.45|calls/s=262.5|ms/call=0.03
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_drawStrap|ms/s=6.25|calls/s=43.8|ms/call=0.14
ZEDQA hui2 PIECE|zed|turn3|UI:WaterMarkUI:render|ms/s=5.65|calls/s=43.8|ms/call=0.13
ZEDQA hui2 PIECE|zed|turn3|UI:ISEquippedItem:prerender|ms/s=4.85|calls/s=43.8|ms/call=0.11
ZEDQA hui2 PIECE|zed|turn3|ISInventoryPage.update|ms/s=4.52|calls/s=18.0|ms/call=0.25
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_ErrorNotice:prerender|ms/s=3.32|calls/s=43.8|ms/call=0.08
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_ActionBarLayer:prerender|ms/s=2.99|calls/s=43.8|ms/call=0.07
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_Watch:prerender|ms/s=2.99|calls/s=43.8|ms/call=0.07
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_layoutCached|ms/s=2.53|calls/s=43.8|ms/call=0.06
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_MoodleNote:render|ms/s=2.19|calls/s=43.8|ms/call=0.05
ZEDQA hui2 PIECE|zed|turn3|UI:ZeD_MoodleLayer:prerender|ms/s=1.53|calls/s=43.8|ms/call=0.03
ZEDQA hui2 PIECE|zed|turn3|UI:WaterMarkUI:prerender|ms/s=1.46|calls/s=43.8|ms/call=0.03
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD.Belt.slots|ms/s=1.46|calls/s=43.8|ms/call=0.03
ZEDQA hui2 PIECE|zed|turn3|ISInventoryPane.update|ms/s=1.20|calls/s=18.0|ms/call=0.07
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_drawBuckle|ms/s=0.47|calls/s=43.8|ms/call=0.01
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD_BeltHUD:_tooltip|ms/s=0.20|calls/s=43.8|ms/call=0.00
ZEDQA hui2 PIECE|zed|turn3|SUB:ZeD.HintStrip.teach|ms/s=0.00|calls/s=43.8|ms/call=0.00
ZEDQA hui2 CALLER|zed|turn3|ISInventoryPage.updateContainerHighlight|x13|game:client/ISUI/ISInventoryPage.lua:490
ZEDQA hui2 CALLS|zed|turn3|ISInventoryPage.updateContainerHighlight|270 in 15 s
ZEDQA hui2 SPIKE|game|turn4|t=2998|ms=37|ticks=1|uiUpdate=1|zedList=-|measured=0|other=37|top=UI:ZeD_HintStripHUD:update=0ms/1,UI:ZeD_ActionBarLayer:update=0ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|game|turn4|t=12200|ms=34|ticks=1|uiUpdate=0|zedList=-|measured=0|other=34|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn4|t=12266|ms=36|ticks=1|uiUpdate=0|zedList=-|measured=0|other=36|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SPIKE|game|turn4|t=12301|ms=35|ticks=1|uiUpdate=1|zedList=-|measured=2|other=33|top=ISInventoryPage.update=2ms/2,UI:ZeD_HintStripHUD:update=0ms/1,UI:ZeD_ErrorMarker:update=0ms/1
ZEDQA hui2 SPIKE|game|turn4|t=14360|ms=35|ticks=1|uiUpdate=0|zedList=-|measured=0|other=35|top=SUB:ZeD.HintStrip.prompts=0ms/1,SUB:ZeD.HintStrip.teach=0ms/1,UI:ZeD_HintStripHUD:prerender=0ms/1
ZEDQA hui2 SCENE|game|turn4|secs=15|frames=616|avgMs=24.4|p50=24|p95=30|p99=33|worst=37|over33=5|over50=0
ZEDQA hui2 LONGEST|game|turn4|34,35,35,36,37
ZEDQA hui2 BEAT|game|turn4|spikes=5|withUIUpdate=2 (frames with one: 22%)|beat100=0.44|beat500=0.43|beat1000=0.73|gaps=9202,66,35,2059
ZEDQA hui2 PIECE|game|turn4|UI:WaterMarkUI:render|ms/s=5.99|calls/s=41.0|ms/call=0.15
ZEDQA hui2 PIECE|game|turn4|ISInventoryPage.update|ms/s=5.19|calls/s=17.7|ms/call=0.29
... (198 more lines; see console.txt)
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
