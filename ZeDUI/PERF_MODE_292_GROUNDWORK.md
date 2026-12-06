# Punch 292: performance mode, groundwork (Dec 5 2026)

Read-only survey for punch list item 292 (ZeDUI/PUNCH_LIST.md:5350). Nothing in the mod was changed and nothing was run.
All mod paths are under 42/media/lua/client/ZeD/. Line numbers are from main on Dec 5 2026.
Frame numbers are from QA's Nov 21 quiet run (qa/regression/2026-11-21_bx_perf_full_quiet.md, perf_now at 4K, RTX 4090 / i9-11900K).
Any number marked "est." is worked out from call counts and still has to be measured.

The director's goal, as the coordinator passed it on: save real frame time on slower computers and the Steam Deck, and for players who don't want the interface to slow their game.

## 1. The short answer

1. The biggest lever is one the game already has: the offscreen UI (`UIFBO`) and the UI drawing rate (`uiRenderFPS`).
   - With the offscreen UI on, the engine runs every Lua `prerender` and `render` only on UI frames. On the other frames it shows the last picture.
   - QA's own numbers already show this. In the Nov 21 run the windows' prerender ran 0.87 to 0.89 times per game frame on Card and Maps (the game ran 63 to 68 fps against uiRenderFPS=60), and exactly 1.00 on Equip (52 fps, below the cap).
   - So a UI rate of 30 cuts all interface drawing and reading, ZeD's and the game's, to 30 a second, whatever the game's frame rate.
   - On a machine at 40 fps that is about half the UI cost off the average frame. On the test PC it is 2 to 5 ms (est.). On a Deck-class CPU it is probably 5 to 12 ms (est.).
   - It needs no change to any drawing code.
2. Slowing ZeD's own game reads further (the "Refresh" idea) saves little now. The heavy reads already run every 250 to 1000 ms (section 3). What still costs is a short list of reads that run every frame and should be fixed for everyone, not only in a mode (section 4): about 0.5 to 2 ms on Equip, Card and Maps (est.).
3. Plainer drawing is worth real time on the drawer tabs. Lite against Full on Nov 20 (both before Build's speed fixes) came out 3 to 6 ms lower on Card, Maps, Craft, Health, Skills and Equip.
   - The single heaviest drawn thing that can go is the Equip doll's 3D figure.
   - Row stripes and washes are cheap (tens of microseconds). Dropping them is for the look, not for the frame rate.
4. Recommended plan (section 9): one ZeD setup choice, "Performance mode: Off / On / Strong".
   - On sets the game's UI rate to 30, doubles ZeD's read periods and turns on a few plain drawings.
   - Strong sets the UI rate to 20, quadruples the read periods and turns on the plain drawings.
   - Before the mode is built, Build fixes the every-frame reads for everyone and QA measures.

## 2. Where a frame goes now (Nov 21, 4K, Full, windows pinned)

| Scene | Frame avg ms | ZeD prerender ms a frame | Biggest elements (ms a frame) |
|---|---|---|---|
| HUD only | 9.1 | small | belt about 0.3 (Oct 29) |
| Loot pair | 12.5 | 4.55 | two item-list panels 651x650: 2.73; container strips 63x650: 0.80; window frames: 0.44 |
| Card | 14.6 | 7.67 | lists: 3.72; ZeD_ItemCard render: 1.53; strips: 0.94 |
| Maps | 15.5 | 7.33 | lists: 3.26; Maps panel: 0.96; ZeD_WorldMap render: 0.95; strips: 0.89 |
| Equip | 20.1 | 11.68 | Equip panel 840x650: 5.01; lists: 4.04; strips: 0.99 |

What these numbers say:
- The two item lists draw on every tab and cost 2.7 to 4 ms.
- The Equip panel alone costs 5 ms.
- The container strips cost about 1 ms on every scene. They make 2.7 to 4 prerender calls a frame, so at 4.00 calls a frame on Equip there are four strip panels.
- The census (CEN lines) counted 916 draw calls a frame on Equip.
- perf_micro (Nov 21): a raw Java rect costs 0.33 us and raw text 0.69 us. ZeD's text wrapper costs about 7 us. Closures and pcalls cost 0.27 us. Game-bridge calls and the text helpers are what cost.

## 3. Per-frame code paths: what reads the game, and how often

Legend:
- EVERY: runs every UI frame.
- Throttled: the period and where it is set.
- Live: must stay every frame.

### 3.1 Item lists (InventoryRenderer.lua): about half the open-window frame

| Path | Game reads | Rate |
|---|---|---|
| `itemModel` :2729 (key check) | `getItems():size()`, `getCapacityWeight()`, both hands, `getWornItems():size()` (pcall closure), `foldKey` x2 (string concat over the folds, :2458), `ContainerGates.get`, `ContainerGroups.sig` | EVERY, per column |
| `buildItemModel` :2555 (rows, sort, stacks) | `getItems` loop, per item `isHidden`, `isEquipped`, gate keep, category, `sortItems` :2543 (`table.sort` on keyed records) | Throttled: `MODEL_REFRESH_MS = 1000` and `MODEL_EVENT_MS = 500` (:2422-2423), plus at once on `dirtyModels` (OnContainerUpdate, a drop) |
| Row record `rowRec` :1382 (tex, name, belt slot, weight, cook state) | `getTex`, `shownName`, `getAttachedSlot`, `getUnequippedWeight` + `string.format` (`weightText` :1785), `cookStateNow` (8 food getters, :1428) | Throttled: `ROW_KEEP_MS = 250` (:1380), and dropped on every container event |
| `rowCondition` :2903, through `ItemMeter.ofStack` | about 7 pcalls an item, the whole stack walked | Throttled: `IM.KEEP_MS = 250` (ItemMeter.lua:70) |
| Per row, uncached | `ZeD.InvTip.want` (hovered row only, :2877), `IT.queued` (`queueMark` :1445: the action queue, read once a frame for each player), `MeasureStringX` of the name and suffix (:3521, :3528; ZeD.TM keeps widths), `truncateText` (memoised) | EVERY. The queue read is live (transfer bars) |
| Column headings :3201-3274 | 4 `ZeD.tr`, a measure each, a new `colDefs` table | EVERY (cheap, kept strings) |
| `ContainerGates.seen` :3073 and `shownNow` | a table write per container drawn | EVERY. Free with no gate registered; only ImmersiveSearching registers one (ModSupport/ImmersiveSearching.lua:326) |
| `liveCount` :2801 (rolled side) | counts the container | Throttled: at most every 250 ms |
| Drag fit check `_room` :4451-4491 | a rule check per dragged item | Throttled: 250 ms per drag and destination |

Verdict: the lists already cache what they read. What is left every frame is drawing: per row a stripe, states, icon, name, category or condition bar, weight; and per column the heading, band and strip. The reads left are the model key check (cheap) and the hovered row.

### 3.2 ContainerGates.lua and ContainerControls.lua

- `G.get` :72 runs every gate function in a pcall, from `itemModel` :2742, `ContainerControls` :949 and :1192, and the status, empty and refuse lines (InventoryRenderer :3690, :4039; ZeD_CharacterWindow :6871; ZeD_WorldWindow :5451). That is EVERY frame, several times per container, but it returns at once when no gate is registered (:74). With Immersive Searching on it is a pcall per call; cheap.
- `G.count` :96 caches on the gate's signature and the size.
- ContainerControls rebuilds its buttons on a signature. The safety beat is `CT.REFRESH_MS = 1000` and the event beat `CT.EVENT_MS = 250` (ContainerControls.lua:69-70). That was the Nov 20 audit's top item, already fixed.

### 3.3 The windows' container lists

- Character window: `buildContainers` and `remapCharContainers` every 500 ms (ZeD_CharacterWindow.lua:4087-4093), plus the equipped radios at the same time.
- World window: `buildWorldContainers` every `WREF.ms = 500`, sooner (`soonMs = 200`) on a new square, a turn or a container event. Radios and vehicles run on `sideMs = 1000` (ZeD_WorldWindow.lua:66, :3376-3390, :3491-3496).
- Focus ring refresh `content._focusRefresh` (ZeD_CharacterWindow.lua:7084): EVERY frame, with a dirty check. Live (controller).

### 3.4 Item card (ItemCard.lua, ItemCardOrganism.lua)

| Path | Reads | Rate |
|---|---|---|
| `_cardModel` (ItemCardOrganism :797) and `buildModel` :768 | dozens of pcalls: category, read marks, header verbs, top stats (`string.format` :608), facts | Throttled: `MODEL_MS = 250` (:713) or when the gen keys g1-g8 move |
| `gens` :755, `liveProbe` :717 | 3 to 8 pcalled getters (food 5 more, a container `getItems():size()`), `IC.genKey` (ItemCard :64) runs each add-on gen through `ZeD.API.call` | EVERY |
| `_effectiveContext` (ItemCard :1186) | `isEquipped`, `getContainer`, and for an item not in the main inventory `getInventory():containsRecursive(item)` (:1206): a walk of every bag | EVERY |
| `careVerbs` :1320, through `maintenanceVerbsForItem` :553 | `categoryOf` again, dirt and blood, sharpness, 1 to 3 new tables | EVERY. `verbAbility` is cached (`ABILITY_MS = 1000`, ItemCard :580) |
| `verbHelp("repair")` :1304-1308 on weapon cards | `firstFixerName`, then `firstFixer` (ItemCard :456): `getFixes` and `haveThisFixer` per fixer, each an inventory search | EVERY, not cached. The heaviest card read; it grows with the inventory |
| `renderClothingBody` :888, through `ItemDetail.buildConfigs` (:912) and `getClothingZones` (ItemCard :697) | per covered part: `getVisual`, `getHole` (pcall + closure), patch, blood, `gsub`, 3-4 tables. A jacket comes to about 30-45 pcalls and 40 tables | EVERY, not cached |
| `buildItemSoil` :970 | 2 pcalls, condition read twice (:923, :960), `string.format` :963 | EVERY |
| Zone rows `_drawZoneRow220` :187 and `_drawZoneRow480` :244 | `sideW()` :46 does 4 `tr` + 4 measures per row | EVERY |
| `drawMakes` :1392 | the makes list | Throttled: `MAKES_MS = 1000` (:1391). Row strings and closures are rebuilt EVERY frame (:1434) |
| `_pointer` (ItemCard :1423) | `getMouseX/Y`, `isMouseButtonDown(0)` polled (:1434, :1501) | Live. See the risk in 7.3 |

### 3.5 Hover tooltip and loot card (ZeD_InvTip.lua, ZeD_LootCard.lua, Balloon.lua)

- `IT.want` :45 runs EVERY frame for the hovered row: `blocked` :167 (visibility, window, context menu).
- The loot card's content is cached: `LC.KEEP_MS = 500` (ZeD_LootCard.lua:282).
- The balloon layout is cached by signature (Balloon.lua:253).
- `IT.queued` :262 reads the action queue once a frame per player. Live.
- With Alt held, the game's own `ISToolTipInv` is fed every frame (:195).

### 3.6 Equip tab (EquipmentTab.lua, EquipDoll.lua, ProtectionTab.lua): the costliest tab, 5 ms

Throttled already:
- `dueMs` (:180) runs `gatherData` (:1705), `ProtectionTab.gatherData` (:1842) and the doll Find gather (:1891), all at 250 ms.
- The doll's slot gather runs at 250 ms (EquipDoll.lua:667-679).

EVERY frame, not throttled:
- `_drawSlotRow` :1130, per visible row (10-25): `ItemMeter.of(item)` :1229 (uncached, 4-7 pcalls; only `ofStack` is cached), `getDisplayName` :1200, weight + `string.format` :1253, `wordsOf` + measure :1211.
- `_beltSlots`, through `ZeD.Belt.slots` (ZeD_Belt.lua:794), runs twice a frame (:1915, :2090). Each call makes new tables, reads `getKey` and `isEquipped` per slot.
- `_drawBeltRows` :1324-1415, per belt row: `B.provider` (:1385; ZeD_Belt.lua:484-497) loops every worn item and `getAttachmentsProvided`. About 6-9 rows x 15 worn items a frame: the heaviest unthrottled read in ZeD. Also 4-5 `tr`, 2 `getDisplayName`, `ItemMeter.of`.
- Defense block: `setPartColor` over 18 parts (:917-924), `_measureRightColumn` twice (:935, :1099).
- Card mode: `D.selection` re-gathers worn items every frame (EquipDoll.lua:354). `stillOn` (:1785, :156-166).
- Doll view: per box `getTex` pcall (:505), `condOf` 2 pcalls (:438, :510, :587), a label measure (:546).
- The 3D figure (ISUI3DModel, placed every frame at ZeD_CharacterWindow.lua:5689-5720, random idle animations at :5676) costs an engine character render every frame.

Waste: in Doll view `gatherData` still runs every 250 ms for List view's data.

Estimate (the subagent's count; still to be measured): about 300-400 pcalled reads and about 450-500 draws a frame in List view. Drawing is about 60%, reads 30-40%.

### 3.7 Maps (MapsTab.lua, MapsSurvey.lua, FlyerMap.lua, MapsTabExt.lua)

Every tick, cheap or throttled:
- `_mapPadTick` (:2544) returns early without a pad.
- MiniMap runs at 500 ms (Overrides/MiniMap.lua:20).
- Flyer visits run at 1 s (FlyerMap.lua:33).
- The side list runs at 100 ms (MapsTabExt.lua:377).
- The ink runs at 250 ms (MapsTab.lua:133).
- The blocked check runs at 500 ms (:1806).

EVERY frame, in `ZeD_WorldMap:render` :1278:
- `MapsSurvey.watch` (:1283) builds a string.
- `renderStashMaps` :1054: `getAlreadyReadMap()` and `getTexture` per stash.
- `FlyerMap.layout` (FlyerMap.lua:109): `ArrayList.new(read)` copied (:120), 2 `worldToUI` per place, new pin tables.
- `MapNotes.initDefaults` (:1092).
- Survey `M.drawMap` (MapsSurvey.lua:543):
  - palette parsing (:545-551)
  - `drawGrid` :327 (about 35 cells: `worldToUI` + measure)
  - `drawPlaces` :418 (about 340 places x 2 `worldToUI` before culling)
  - `drawShields` :456 (about 95 x 2)
  - `drawZone` bars :371 (hundreds of rects at 4K zoomed out)
  - diagonal bridges, one rect per pixel (:491-494)
  - the north arrow, one rect per row (:535-538)
- Toolbar :1578: new zone tables.

All of the Survey work can be kept per view (center, zoom, size) and rebuilt only on a pan or zoom.

Live: pan and zoom, the pad cursor, the tool preview, the flyer hover. The player marker is the engine's.

### 3.8 HUD (always on)

- Moodles: `preDraw` (ZeD_Moodles.lua:934, OnPreUIDraw :939). `_activeList` is throttled by `ACTIVE_MS = 100` (:353). The note balloon (:775, :894) runs `wrapText(desc)` and the moodle strings EVERY frame while it shows (:620-633).
- Belt `_prerender` (ZeD_Belt.lua:2490):
  - `B.slots` EVERY frame (:794)
  - `_layoutCached` (:1024), full relayout every 1000 ms (:1046)
  - ammo by `AMMO_MS = 250` (:80)
  - `bagChosen` 500 ms (:1242)
  - drop fit 250 ms (:1507)
  - per box `canBeActivated`, `isActivated`, `B.meter` EVERY frame (:2591)
  - `visibilityTick` OnTick (:3297) runs `wanted()` per HUD
- Action bar `prerender` (ZeD_ActionBar.lua:823): `AB.state` (:452) builds a new table and walks the queue EVERY frame. Live: the progress.
- Bubbles `pollAll` OnTick (ZeD_Bubbles.lua:921): `getSayLine` per player per tick.
- HUD fade `HF.tick` (ZeD_HudFade.lua:469, OnPreUIDraw :776): `holdWhy` x4 players, `passFlags` rebuilt 4 times. While faded, every draw call goes through a proxy (:598).
- Watch `prerender` (ZeD_Watch.lua:783):
  - `_reading` (:226) runs EVERY frame: 2-4 `string.format`, the climate read, a new month table (:257)
  - `_wornWatch` is memoised per draw (:306-346)
  - `_isDark` is kept per game hour (:214)
  - `W.miniState` (:426) runs EVERY frame

### 3.9 Vehicle dashboard (ZeD_Dashboard.lua)

- `prerender` :2252, through `_state` :312.
  - Live every frame: speed, rpm, engine, gear, lights.
  - The radio is read EVERY frame (`getPartById("Radio")` + `RO.read`, :345-347; ZeD_RadioOps.lua:186 builds a new 25-field table with presets). This was the Nov 20 audit's item 6 and it is still open.
  - Parts, fuel, battery, locks and heater are throttled by `SLOW_MS = 200` (:280).
  - Units by `UNITS_MS = 1000` (:402).
  - Night light samples by `LUX_SAMPLE_MS = 250` (:518).
- `getScriptName():lower()` runs EVERY frame (:2298).
- New `_hit` and `_elements` tables, and 3 closures per control, EVERY frame (:2343, :884, :899).

### 3.10 Other per-frame handlers (cheap, no change)

- `ZeD.MouseTick.sample` (OnPreUIDraw)
- `ContainerGates` frame count
- `ZeD_Popups` / `ZeD_SpecialTip` frame counts
- `ZeD_Surface.resetClips`
- `ZeD_Watch` memo clear
- `SafeMode.sync` (sets `ZeD._nowMs` once a tick, SafeMode.lua:155)
- Focus manager `OnRenderTick` watchers (Input/FocusManager.lua:3366-3435)
- `InputModeDetector.pollMouseButtons` (OnRenderTick, :391)

Mod-support ticks only run with their mod on.

## 4. The reads that would save the most if throttled

Ranked by the work they do per frame:

| # | Read | Where | Work a frame | Cached now? |
|---|---|---|---|---|
| 1 | Belt slot providers on the Equip tab | EquipmentTab.lua:1385, through ZeD_Belt.lua:484 | belt rows x worn items x `getAttachmentsProvided` (about 100-150 bridge calls) | No |
| 2 | Item meters on Equip rows | EquipmentTab.lua:1229, :1395 | 4-7 pcalls x 10-25 rows | No (`IM.ofStack` is; these call `IM.of`) |
| 3 | Fixer search on weapon cards | ItemCardOrganism.lua:1308, through ItemCard.lua:456 | `getFixes` + an inventory search per fixer | No |
| 4 | Survey marks and places | MapsSurvey.lua:418, :456, :327, :371 | about 800 `worldToUI` calls + hundreds of rects | No (could be kept per view) |
| 5 | Clothing zones and soil on clothing cards | ItemCardOrganism.lua:912, :970; ItemCard.lua:697 | 30-45 pcalls + 40 tables | No |
| 6 | `Belt.slots` twice on Equip, once on the belt | EquipmentTab.lua:1915, :2090; ZeD_Belt.lua:794 | new tables + `getKey`/`isEquipped` per slot | No |
| 7 | `containsRecursive` for a loot item's card | ItemCard.lua:1206 | a walk of every bag | No |
| 8 | Card mode's worn gather | EquipDoll.lua:354 | worn items loop | No |
| 9 | Dashboard radio | ZeD_Dashboard.lua:345-347 | about 50 bridge calls + a 25-field table | No |
| 10 | Flyer pins | FlyerMap.lua:109-136 | an ArrayList copy + 2 `worldToUI` per place | No |
| 11 | Watch reading | ZeD_Watch.lua:226, :426 | format, climate, a table | No (could be kept per game minute) |
| 12 | `itemModel`'s fold keys | InventoryRenderer.lua:2458, :2740 | 2 string builds per column | No (cheap) |

Already cached (leave as they are; the mode's multiplier stretches them):
- list rows: `ROW_KEEP_MS` 250
- list models: 1000/500
- meters: `IM.KEEP_MS` 250
- card model: `MODEL_MS` 250
- card makes: 1000
- card ability: 1000
- loot card: 500
- Equip, Health, Skills and Identity gathers: `dueMs` 250/500
- container lists: 500 / `WREF`
- container buttons: 1000/250
- object cards: `OC.REFRESH` 15/60 s
- FacePop: 250
- moodles: 100
- dash slow parts: 200
- belt ammo: 250
- Maps side list: 100

Items 1 to 11 should be fixed for every player, not only in the mode. They are plain waste: the data is already gathered at 250 ms beside them. Equip items 1, 2, 6 and 8 belong inside the existing 250 ms `gatherData`. Card items 3, 5 and 7 belong in the card model (`MODEL_MS`). Item 4 belongs in a per-view cache. Item 9 belongs in the `SLOW_MS` read.

## 5. Every option, ranked by real milliseconds saved with windows open

The test PC is the 4K, 4090/i9 machine. The slow machine is a Deck-class CPU, taken as 2 to 3 times slower per Lua call (est.; measure at 1280x800).

| Rank | Option | Saves a frame (test PC) | Saves a frame (slow machine, est.) | For whom |
|---|---|---|---|---|
| 1 | Game's UI drawn at a lower rate (offscreen UI on, `uiRenderFPS` 30 or 20) | (1 - UI rate / game fps) x all UI ms. Equip at 52 fps and UI 30: about 5 ms; Loot pair: about 2-3 ms | about 40-60% of all UI time: 5-12 ms | the mode |
| 2 | Plainer drawing (Lite-like look in the mode, the Equip 3D figure held still or hidden, Survey extras off at far zoom) | Lite vs Full Nov 20: 3-6 ms on drawer tabs (before the fixes; must be measured again) | 5-10 ms | the mode |
| 3 | ZeD's text wrapper made flat (about 7 us against 0.7 raw) | about a third of Equip's 916 draws are text (est.): about 1.5-2 ms on Equip, about 1 ms on Loot | 3-5 ms | everyone |
| 4 | The every-frame reads of section 4 moved into their existing beats | Equip 1-2 ms, card 0.3-1 ms, Survey maps 0.5-2 ms, car 0.1-0.3 ms | 2-5 ms | everyone |
| 5 | Container strips' cost (about 1 ms on every scene; 4 prerender calls a frame on Equip) | check whether a strip that is not shown still prerenders; up to 0.5 ms | about 1 ms | everyone |
| 6 | Slower ZeD reads, the "Refresh" multiplier on the beats in section 4 | 0.1-0.5 ms average; mostly smaller spikes when the 250 ms rebuilds land | 0.3-1 ms | the mode |
| 7 | Keeping per-row strings and closures (card makes rows, zone-row `sideW`, doll ids, dash controls) | 0.1-0.3 ms | 0.3-0.8 ms | everyone |
| 8 | Drawing less in a window that is not focused | under 0.2 ms. The engine cannot draw one window at a lower rate; only decorations could go | small | not worth it |
| 9 | Keeping drawn rows as pictures | not available per panel to Lua. The offscreen UI (rank 1) is the game's own drawn cache, for the whole UI | n/a | covered by 1 |
| 10 | Skipping hidden or covered panels | the engine already skips hidden elements; ZeD stops a rolled side's list and the content under a full drawer | n/a | done |

Notes:
- Rank 1 lowers the average, not the worst frame. The frames on which the UI does draw cost what they cost now, so p95 and the worst frame barely move. Ranks 3 and 4 lower every frame, so they are the base the mode stands on.
- Rank 1 does nothing while the game already runs below the UI rate. On a Deck at 35 fps a UI rate of 60 saves nothing; 30 saves little; 20 saves about 40%. The mode should pick a UI rate under the game's frame rate. Strong at 20 exists for that case.
- The game's own Options already hold both settings. ZeD's Options screen lists them under Rendering (ZeD_MainMenuOptionGroups.lua:101), and ZeD_ErrorBox.lua:96 already reads `getOptionUIFBO`. On the test PC `uiRenderFPS=60` and `frameRate=120` (Zomboid/options.ini), and the offscreen UI was on in QA's Nov 22 runs (qa/regression/2026-11-22_vk6*_4k.md).

## 6. The proposed design

### 6.1 The setting

- In ZeD setup, beside Style (Settings.lua:621, the same combo pattern as `lookStyle`).
- Name: "Performance mode". Choices: Off (default), On, Strong.
- Tip: "Draws the interface and reads the game less often, for a higher frame rate. Numbers and lists can trail the game by up to half a second."
- Works with Full and Lite.

| | Off | On | Strong |
|---|---|---|---|
| Game's UI rate (offscreen UI on) | the player's own | 30 a second | 20 a second |
| ZeD read periods (factor) | x1 | x2 (250 to 500 ms) | x4 (250 ms to 1 s) |
| Plain drawing | no | yes | yes |

The game's two values are remembered when the mode first changes them, and put back when it goes Off. A file such as `Lua/ZeD_perfmode_was.txt` holds them, so a crash doesn't strand the player at 20.

### 6.2 One shared helper: `ZeD.Refresh`

New file: 42/media/lua/client/ZeD/ZeD_Refresh.lua, loaded early (no requires beyond Settings).

- `ZeD.Refresh.factor()`: 1, 2 or 4 from the setting. It is read once per tick through `ZeD._nowMs` (SafeMode.lua:155), not a combo read per call.
- `ZeD.Refresh.ms(baseMs)`: returns `baseMs * factor()`. For sites that keep their own clock logic.
- `ZeD.Refresh.due(owner, key, baseMs, force)`: the `dueMs` body that now sits copied in four files (EquipmentTab.lua:180, HealthTab.lua:39, IdentityTab.lua:64, SkillsTab.lua:32), moved here with the period `ZeD.Refresh.ms(baseMs)`. The four local copies become `local dueMs = ZeD.Refresh.due`.
- `ZeD.Refresh.plain()`: true in On and Strong; the drawing sites ask it.
- `ZeD.Refresh.gen`: a number bumped when the setting changes, so kept data drops at once (the row cache already compares a gen, InventoryRenderer.lua:1386).

The sites it would gate, each a one-line change:

| Site | Now | Becomes |
|---|---|---|
| InventoryRenderer.lua:1386 row keep | `ROW_KEEP_MS` | `R.ms(ROW_KEEP_MS)` |
| InventoryRenderer.lua:2451 / :2770 list model beat | `MODEL_REFRESH_MS` | `R.ms(MODEL_REFRESH_MS)` (keep `MODEL_EVENT_MS` as is: events must show) |
| ItemMeter.lua:70 | `IM.KEEP_MS` | `R.ms(IM.KEEP_MS)` |
| ItemCardOrganism.lua:713 card model | `MODEL_MS` | `R.ms(MODEL_MS)` (the gen keys still force a rebuild) |
| ItemCardOrganism.lua:1391 makes; ItemCard.lua:580 ability | 1000 | `R.ms(...)` |
| ZeD_LootCard.lua:282 | `LC.KEEP_MS` | `R.ms(...)` |
| EquipmentTab / HealthTab / IdentityTab / SkillsTab `dueMs` | local copies | `ZeD.Refresh.due` |
| EquipDoll.lua:673-679 doll gather | 250 | `R.ms(250)` |
| ZeD_CharacterWindow.lua:4092 container list | 500 | `R.ms(500)` (the forced `_containerTimer = 30` path stays at once) |
| ZeD_WorldWindow.lua:66 `WREF.ms`, `sideMs` | 500, 1000 | `R.ms(...)` at use (keep `soonMs` for a new square) |
| ContainerControls.lua:69 `REFRESH_MS` | 1000 | `R.ms(...)` (`EVENT_MS` stays) |
| ObjectCards.lua:69 `OC.REFRESH`, FacePop.lua:52 | 15/60 s, 250 | scaled |
| ZeD_Moodles.lua:353 `ACTIVE_MS` | 100 | `R.ms(100)` (at most 400 ms, still before a notice matters) |
| ZeD_Belt.lua:80 `AMMO_MS`, :1242 bag | 250, 500 | scaled |
| ZeD_Dashboard.lua:280 `SLOW_MS` | 200 | scaled (speed, rpm, needles stay every frame) |
| MapsTab.lua:133 ink, MapsTabExt.lua:377 side list | 250, 100 | scaled |
| New, from section 4 | per frame | every fix in section 4 keys on `R.due` at the base 250 ms |

### 6.3 What must stay live

Never throttled by the mode:
- Hover. Rows' hover washes (InventoryRenderer.lua:2866), `Help.set`, `ZeD.InvTip.want`.
- Drag and drop. The drag icon, fit checks (already 250 ms per drag and destination, which is fine), drop targets (`_equipSlotZones`, EquipDoll.lua:1081), the belt drag release (ZeD_Belt.lua:2497).
- Clicks. Every polled press: the item card's `_pointer` (ItemCard.lua:1423, polls `isMouseButtonDown` in render), the Belt, the moodle click.
- Controller. The focus ring refresh (ZeD_CharacterWindow.lua:7084), focus marks, scroll-follow.
- Timed actions. `IT.queued` (the transfer bars), the action bar's progress (ZeD_ActionBar.lua:422), the card's progress band.
- Events. Anything a container event or a drop forces at once: `dirtyModels`, `MODEL_EVENT_MS`, `_containerTimer = 30`, the card's gen keys.
- Maps. Pan and zoom, the pad cursor, the flyer hover pins.
- Dashboard. Speed, rpm, needles, key turn, blink.

### 6.4 Plain drawing in the mode: cheap to do, and where

| What | Where it is drawn | Worth |
|---|---|---|
| Equip doll's 3D figure: held still (no random idle animations) or not drawn | ZeD_CharacterWindow.lua:5676, :5689-5720 | likely the biggest single drawn item on Equip (measure) |
| Survey extras at far zoom: per-pixel bridges, the per-row north arrow, shields, grid labels | MapsSurvey.lua:491-494, :535-538, :456, :327-352 | hundreds of rects at 4K |
| List row stripes | InventoryRenderer.lua:3451-3453; EquipmentTab.lua:1140, :1325; EquipDoll.lua:489, :565 | about 25 rects; tiny |
| Find and drag dim washes | EquipmentTab.lua:1162, :2036, :2057, :2092; EquipDoll.lua:490, :753, :801, :824 | tiny (keep hover) |
| Belt strap: tiled texture runs inside a stencil, a flat fill instead | ZeD_Belt.lua:1798, buckle :1841 | small, on the HUD in all play |
| Speech and action clouds: dozens of rects for the shadow, ink and trail, a plain box instead | ZeD_Bubbles.lua:449-488 | small |
| Fewer text draws a row: the list's category word when the condition bar shows, the Equip belt row's "from" line, the 3 status dots | InventoryRenderer.lua:3558-3583; EquipmentTab.lua:1389, :1246-1248 | about 7 us a text draw x rows (0.2-0.4 ms) |
| The card's zone rows: 480's flag column measures | ItemCardOrganism.lua:1095 | small |

Title stripes: the Nov 20 audit found the window frame and title bar sound (2026-11-20_speed_audit.md line 20), about 0.3-0.4 ms a window with the overlay. Not a target.

## 7. Risks

1. Frame pacing with a lower UI rate. The heavy frame comes every second or third frame. The average falls, the worst frame stays. With vsync at 60 a heavy frame can still miss its slot. QA reads p95 and the worst frame, not only the average.
2. Polled clicks at a low UI rate. A press and release that both fall between two UI frames are lost to code that polls `isMouseButtonDown` in render. At 20 a second that is a click shorter than 50 ms (rare, but a fast tap).
   - Sites: ItemCard.lua:1434 and :1501, and any `_pointer` or press watcher in render.
   - Fix: latch the presses on `OnRenderTick` (every game frame), as `InputModeDetector.pollMouseButtons` (:391) already does. `ZeD.MouseTick.sample` runs on OnPreUIDraw, which may itself fire only on UI frames: QA checks.
3. Code that counts ticks against frames. Punch 290's "held shut till the next tick" and "the right button up three ticks" (Overrides/ItemMenu.lua:204, :290; Overrides/ContextMenu.lua:206) mix ticks and drawn frames. With fewer drawn frames than ticks, a menu that "draws once" may not. Rerun drag_card_289_sim and QA's 290 check in the mode.
4. The pointer-following drag icon and hover washes move at 20-30 a second. They look steppy, not wrong.
5. Changing the player's game options. The mode writes `uiRenderFPS` and `UIFBO` to options.ini. It must put them back on Off, and say so in the tip. The error box's clip already handles the offscreen UI either way (ZeD_ErrorBox.lua:94-97).
6. Stale reads. A worn condition, fuel or a moodle can show up to 1 s late in Strong. Container events, drops and the card's gen keys still force a refresh at once, so nothing a click depends on is stale (the click paths read live: `canStart`, transfers, the item menu).

## 8. Measurement (QA; nothing run here)

Setup, as on Nov 21:
- Quiet PC, no agents busy.
- The ZeD-QA save restored to the Nov 20 09:08 copy (project notes, perf baseline).
- Both windows pinned (`zedqa_pin_windows.lua`; unpinned windows roll up and void the run).
- FPS readout on as always.
- Two sizes: `zedqa_run.ps1 -Mode fullscreen4k` and `-Mode windowed -Width 1280 -Height 800` (the Deck).

Tools (ZeDUI/tools/qa/):

| Run | Manifest / script | Gives |
|---|---|---|
| Scene frame times and UI ms | perf_full.txt (prelude, pin, perf_now.lua) and perf_lite.txt | FRAME avgMs/p95/worst; PROF ms a frame and calls a frame per element; CEN draw counts per scene (hud, pair_loot, card, maps, craft, health, skills, equip) |
| Tabs per tick | b9_perf.txt (suite_perf.lua) | ms a tick for each Character and World tab |
| Read against draw | perf_fnprof_now.lua (tag pfn) | the 40 costliest module functions per scene: the share in gathers (`gatherData`, `buildItemModel`, `B.provider`, `IM.of`, `MapsSurvey` draws) against draw helpers |
| Draw call cost | perf_micro.txt | raw rect and text against ZeD's wrapper (is the 7 us text path still 7 us?) |
| Car | perf_dashprof.lua (after gallery staging) | the dash's ms a frame, the radio read |
| Capped / uncapped | perf_bench_zed.lua (after gallery staging) | already switches `uiRenderFPS` in memory and puts it back (perf_bench_restore.lua) |

Runs:
1. Before (now, mode not built): perf_full, perf_lite, b9_perf, pfn, perf_micro at both sizes.
2. UI rate sweep (needs nothing built): perf_full with the offscreen UI on and `uiRenderFPS` at 60, 30, 20, set in options.ini before the run.
   - Check that PROF "calls/frame" falls to about UI rate / game fps. That confirms the engine skips Lua drawing.
   - Compare FRAME avg, p95 and worst per scene.
   - At 1280x800 this is the Deck number.
3. After Build's everyday fixes (section 4): perf_full, b9_perf and pfn again. CEN draw counts must be equal (reads only changed). Equip, card and maps UI ms should fall.
4. After the mode: perf_full and b9_perf with the mode On and Strong at both sizes. CEN counts drop only where plain drawing applies.
5. Behavior in the mode: drag_card_289_sim, the 290 cancel check, a hover pass and a quick-click pass on the item card and belt, a controller pass on the Equip tab.

Numbers to compare: FRAME avgMs, p95 and worst per scene; the PROF sum (sumPreRender) per scene; the Equip panel 840x650 line; the item-list 651x650 line; ZeD_ItemCard render; ZeD_WorldMap render; the strip 63x650 line; suite_perf's equip, maps, char loot and world loot.

Pass bar: average down; p95 not up; no lost clicks; behavior sims pass.

## 9. Recommended plan

Step 1, for everyone, no setting (Build, then QA run 3):
- Move the every-frame reads of section 4 into the beats that already exist beside them: Equip providers, meters, belt slots and card mode into the 250 ms gather; card fixer, zones, soil and the bag check into the card model; Survey marks and flyer pins kept per view; dash radio into `SLOW_MS`; the watch reading per game minute.
- Put `dueMs` in one place (`ZeD.Refresh.due`).
- If perf_micro still shows about 7 us a text draw, flatten that path next.
- Expected: 1-3 ms off Equip, card and Maps on the test PC; 2-6 ms on a slow machine (est.).

Step 2, the setting ("Performance mode: Off / On / Strong", ZeD setup beside Style):
- On: the game's offscreen UI on at 30 a second, ZeD's read periods x2, plain drawing.
- Strong: 20 a second, x4, plain drawing.
- Off puts the player's own UI values back.

Plain drawing means the Equip figure held still, no Survey extras at far zoom, no row stripes or dim washes, a flat belt strap, plain clouds and one fewer text a row.

Expected with windows open:

| | On | Strong |
|---|---|---|
| Test PC, average frame (est.) | about 3-6 ms lower | about 5-8 ms lower |
| Deck-class machine (est.) | about 5-10 ms lower | about 8-15 ms lower |

Most of the saving is the UI rate; plain drawing adds 1-3 ms. The worst frame falls only by step 1 and the plain drawing.

Risks: steppier hover and drag at 20-30 a second; quick clicks need the per-game-frame latch (risk 2) before the mode ships; tick-counting menu code checked (risk 3); the game's options written and restored.

Order: step 1, then QA's UI rate sweep (run 2), which shows on the Deck size whether the UI rate alone gives what the numbers above say. Then the setting. Lite and this mode stay separate: Lite is fewer, plainer buttons; this is frame rate.
