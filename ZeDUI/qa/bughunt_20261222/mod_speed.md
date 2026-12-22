# The mod: speed and stability

Look an id up here from ../CHECK_bughunt_20261222.md. Line numbers are 1.2.3 (1e0345559) unless a line says main (1.1.7, 5bde798e6). "The reader" is the first look; what stands here is the second look.

### c04-S1 The list menu works out its heading again every frame, with a 25-square scan
  CONFIRMED  grade S1  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextList.lua:413-416 inside prerender (387), :169-173 (open works the name out once and drops it); 42/media/lua/client/ZeD/ContextMenuRegistry.lua:1375-1464 (pickWorldObject), :1192-1200 (safeCall: two pcalls and a closure a call), :1511. The list is the default menu shape (Settings.lua:315).
- Case: no cache on either side, and the call is made even when self.headText then replaces its answer (416). A world right-click on a plain square (no character, no car, so passes 1 and 1a fall through): every frame pass 1b walks 25 squares, two list getters each (100 pcalls), and for each object getName, getObjectName, the game's getMoveableDisplayName (getSprite twice, getProperties, has) and getItem: 7 pcalls, 4 closures, a table and up to five gsub and lower strings an object. Indoors with about 75 objects that is about 600 pcalls, 350 closures and some 300 Java calls a frame for as long as the menu is open; beside a floor pile of 100 items about 1,300 pcalls a frame. The time was not measured; the count is from the code. Side effect confirmed: the heading is matched against what stands on those squares each frame, so it can change while the menu is open.
- Game check: one run. Drop 100 items on the floor, right-click the floor beside them, and with the menu open count calls for 2 s: `local R = ZeD.ContextMenu.Registry; local f, n = R.getTargetDisplay, 0; R.getTargetDisplay = function(...) n = n + 1; return f(...) end` then read n (one a frame). The frame-time readout with the menu open against shut gives the cost.
- Fix: in open() (169-173) keep the answer: `local ok, name, tex = pcall(R.getTargetDisplay, self._ctx.target, self._ctx.actions); self._headName, self._headTex = ok and name or nil, ok and tex or nil` (the trim test as now, on a copy); at 414 `local name, tex = self._headName, self._headTex`; work it out again in refreshTree (339), where target and actions change.

### c24-S1 The list's controller stops are rebuilt for the whole container on every scrolled frame, for mouse players too
  CONFIRMED  grade S1  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7154-7279 (content._focusRefresh, the charMainInv block; change check at 7204-7209), builder at 1958-2103. Stable line: 7187.
- Case: the check string holds `scrollPos` and the view's bottom, so each frame in which the list moved is dirty and `_buildInvRowFocusables` builds a stop for every row of the container (`_invRowItems` is the whole flat list, InventoryRenderer.lua:3444), not the visible rows. Per row: one table of about 18 fields, two strings (`"invrow:" .. tostring(i)`), six closures in the builder and four more in `padItemButtons` (InventoryRenderer.lua:1036-1073), so ten closures, not the reader's six. A 300-row container: 300 tables, 3,000 closures and 600 strings per scrolled frame, plus the snapshot copy, `markOffscreen` and `setRingZoneElements`. Nothing gates it on the controller: the tab's stops wait on `Focus.stopsMayWait` (7304-7310) and this block does not, so a mouse player dragging the thumb pays it every frame of the drag. The file's own note at 7011-7013 puts a like rebuild of 1,177 rows at about 6 ms a frame, which would make this about 1.5 ms at 300 rows and 5 ms at 1,000 (if that figure was taken with -debug the real cost is lower). Under about 100 rows it is S2. The standing part, a seven-piece string with `tostring` calls every frame moving or not, is S3 on its own.
- Game check: one run, mouse and keyboard, a container with 300 or more rows (300 different item types). In the console: `local F, n = ZeD.Input.Focus, 0; local o = F.setRingZoneElements; F.setRingZoneElements = function(w, z, e, ...) if z == "charMainInv" then n = n + 1; ZEDN = n .. " builds, " .. #e .. " stops" end; return o(w, z, e, ...) end`. Drag the thumb for a few seconds and print `ZEDN`: one build per moved frame, each of the whole list. Compare the worst frame on the FPS readout while dragging against the list at rest.
- Fix: gate the charMainInv block and `_refreshCharMCZones` as the tab's stops are: when `Focus.stopsMayWait(win)` is true set `win._invStopsStale = true`, clear `win._lastInvRowSnapshot` and `win._lastInvRowGeo`, and skip; rebuild in `win._focusFresh` (7141-7147) and on the first frame the wait ends. Check first that the two readers of the focused list element outside FocusManager still get fresh stops: Overrides/ContextMenu.lua:98-108 reads `Focus.getFocusedElement` on charMainInv, so it must go through the fresh call or be kept to the controller. Then compare the geometry as numbers kept on `win` (as `_charMCColumnDirty` does, 2270-2301) and drop the string.

### c31-S1 Join reads the saved servers from the game's database twice every frame
  CONFIRMED  grade S1 (worse than the reader wrote)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:546 (prerender, every frame) and :575 (getStatusLine, every frame the pointer rests on nothing with help of its own: ZeD.Help.take, ZeD_Surface.lua:262-271, called at Organisms.lua:1226).
- Case: the global getServerList is AccountDBHelper.getServerList with nothing kept: each call runs the servers query (join, group, order) and one accounts query per server, and makes every Server and Account anew. More than the reader saw: loadAccountsForServer makes `new Texture(name, stream, false)` for every account that has a picture (the 256 x 256 shot the game stores for an account once it has been played on: Core.TakeScreenshot, SavefileThumbnail.createForMP). That is a PNG decode, then TextureID's RenderThread.invokeOnRenderContext, which makes the main thread wait for the render thread, then glGenTextures and an upload of about 0.25 MB. Neither Texture nor TextureID has a finalizer or a cleaner, and nothing calls destroy on these. Count with the Join window up, per frame: 2 calls, so 2 x (1 + servers) queries, and per played account 2 PNG decodes, 2 blocking hand-offs to the render thread and 2 new textures. One played account at 60 frames a second is about 120 textures and 30 MB of video memory a second for as long as Join is open. The game calls it once per list refresh (MultiplayerUI.lua:892).
- Game check: one run, with a saved account that has been played on (it shows a round picture in the game's own list). Open Join and leave it: watch the frame readout and the game's memory climb. The cost of one call, any time at the menu: `local t = getTimestampMs(); for i = 1, 100 do getServerList() end; print(getTimestampMs() - t)`. Without a played account only the query cost shows.
- Fix: count what the game already built. In prerender: `local nSaved = 0; if m and m.accountList then for _, it in ipairs(m.accountList.items) do if it.item.type == "server" then nSaved = nSaved + 1 end end end; self._nSaved = nSaved`; getStatusLine reads `self._nSaved or 0`.

### c32-B2 Sort by Added, Updated or Kind sorts the whole library with the game's slow table.sort (over a million compares at 1,500 mods)
  CONFIRMED as a speed fault, the throw is REFUTED  grade S1  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_ModKinds.lua:185-201 (K.sort), called at ZeD_MainMenuMods.lua:256-257 inside rows(). ZeD_ModKinds.lua is not in main.
- Case: the reader's case does not throw. The game's quicksort (stdlib.lua:68-76) makes its second call as `return quicksort_comp(...)`; the game's compiler turns that into a tail call (LexState.retstat sets opcode 29) and KahluaThread reuses the frame for it (opcode 29: it sets localBase, nArguments and closure on the same frame, no pushNewCallFrame). On a list already in order the first call gets an empty range, so the depth stays at 2. What that case does cost is time: every part step compares the whole rest, n(n-1)/2 calls of K.sort's comparator. 1,500 mods with every date 0 (first run of 1.2, or Sort: Updated before Steam answers): 1,124,250 comparator calls per sort, and rows() sorts again every 500 ms (c32-S2). 10 dated mods among 1,500 still cost 140,000 to 260,000. Sort: Kind is worse on first use: while the kinds are read (4 ms a frame) K.gen changes each frame, so rows() sorts every frame, starting at 1.1 million calls (all "other") and falling as kinds come in (about 500,000 with a third read).
  A throw is still possible by another road: the left part is a real call (7 stack slots a level, the stack ends at 3,000, so about 400 levels). With a usual mix (gameplay 60 percent) the replay reached 148 levels at 1,500 mods and 254 at 2,500; with a map-heavy library (maps 40 percent) it passed 400 in 5 of 30 at 1,500. Not shown in the game.
- Game check: one run with a large library (1,000 mods or more). Delete Zomboid/Lua/ZeD_modsadded.txt, open Mods, pick Sort: Added and watch the frame readout: a long frame twice a second. Then Sort: Kind for the first time in the session: long frames until the headings settle. console.txt shows "Stack overflow" only if the deep case is met.
- Fix: in K.sort replace the table.sort call with `ZeD.ModOrder.sort(rows, function(a, b) return key[a] < key[b] end)` with `key[d] = k` (the merge sort keeps equal rows in order, so the place is not needed; about 16,000 calls at 1,500).

### c32-S1 A folder's box turning a big folder off runs the game's whole-library refresh once per mod
  CONFIRMED  grade S1  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsFolders.lua:536-569 (folderBox; the call at 567). main: 521. The same loop is in ZeD_MainMenuModsSeps.lua:746 (a separator's box), both lines.
- Case: one click, not per frame. Each forceActivateMods(d.modInfo, false, true) ends in refreshMods (ModSelectorModel.lua:427), and each mod it takes down with it runs another. refreshMods walks every installed mod (isAvailable, isModActive, getIncompatible, getRequire: four Java calls each) and then calls the game's hidden screen's updateView: filter, clear and addItem for every mod, the presets box, and checkMapConflicts (MapGroups.createGroups over the active mods). A folder of 200 mods on with 1,000 installed: 200 refreshes, about 800,000 Java calls, 200,000 addItem and 200 map group builds in one frame. Nothing lightens updateView (no hook in the mod). The turn-on path in the same function already runs as one batch.
- Game check: one run with a large library. A folder holding 100 or more mods, all on; click its box and read the frame readout for that frame.
- Fix: collect first, then one refresh:
  ```lua
  local off, q = {}, {}
  -- in the loop, in place of forceActivateMods: q[#q + 1] = d.modId
  while #q > 0 do
      local id = table.remove(q)
      local r = m.mods[id]
      if r and r.isActive and not off[id] then
          off[id] = true
          for dep in pairs((m.requirements[id] or {}).neededFor or {}) do q[#q + 1] = dep end
      end
  end
  for id in pairs(off) do m:setModActive(id, false); m.mods[id].isActive = false end
  m:refreshMods()
  ```

### c33-S2 The turn-off safety check walks every active mod each frame
  CONFIRMED  grade S1  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:969 (drawTurnOff, called from ZeD_MainMenuMods.lua:2199 in the About tab, every frame, with no visibility test); 42/media/lua/client/ZeD/ZeD_ModSafety.lua:98-113 (dependents), :119-128.
- Case: About is the default tab, so this runs every frame an active mod is picked on the Mods list (main list or a save's; only new game and server lists return early at 958). SF.assess is cached, dependents is not: for each active mod it makes a closure, a pcall and `modInfo:getRequire()` (in Java this runs ChooseGameInfo.resolveModIds over the list on every call: javap ChooseGameInfo$Mod.withCurrentIds), then jsize makes another closure, pcall and `size()`, then one `get(i)` per requirement. That is at least 2 closures, 2 pcalls and 2 Java calls per active mod per frame: about 600 of each with 300 mods on. It also recurses: for every mod found to need the picked one it walks the whole map again, so picking a library that 40 active mods need costs about 41 walks, roughly 24,000 Java calls, pcalls and closures per frame. This is the Mods window's resting state on a big collection, which is what 1.2 is built for. The count is from reading; the time is not measured.
- Game check: one run with a large mod list on: Mods, pick an active library mod that many others need (About tab), read the frame counter, then pick an inactive mod (drawTurnOff returns at 958) and compare.
- Fix: cache on self: `local key = d.modId .. "|" .. tostring(MS.res.done); local c = self._offC; if not (c and c.key == key) then c = { key = key, a = SF.forTurnOff(m, d) }; self._offC = c end; local a = c.a`, and add `self._offC = nil` to ZeD_MMMods:dirty() (ZeD_MainMenuMods.lua:324; sepTurn and the toggles already call it).

### c34-S3 Sandbox Find reads every setting on every page each frame
  CONFIRMED  grade S1  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSandbox.lua:457-503 (prerender; the loop at 482-496), helpText 49-55; the fixed twin is ZeD_MainMenuOptions.lua:1083-1099.
- Case: any letter in Find: each frame, for every non-header row of every page (the game has 189 sandbox option fields before lore, map and mod options, so 200 to 300 rows), one tostring, one concat, UI.plain on the tooltip, string.lower and find, plus new hit tables. That is some 1,000 string operations on tooltip-length text a frame, the same work the Options window measured as halving the frame rate before it kept its hits. Only spaces in Find: line 467 has no `%S` rule, and every row's text holds a space, so all rows list.
- Game check: one run: New game, custom sandbox, read the FPS readout with Find empty, then type one letter.
- Fix: keep `{ q, #pages, self._rows, rows }` and reuse while they match (clear in refreshDiff(true), a preset load and onShow); add `if not q:find("%S") then q = "" end` after 467.

### c36-S1 The turn-off grade walks every active mod on every draw
  CONFIRMED  grade S1 (only with a long list and a mod many others need)  lines: both
- Where: ZeD_ModSafety.lua:98-128, called at ZeD_MainMenuModsPanes.lua:969 from ZeD_MainMenuMods.lua:2199 on every draw of the About tab for a mod that is on (not for a new game or server list)
- Count: one pass over m.mods (every installed mod) for the mod itself and one more for each mod that needs it; a pass makes 2 pcalls, 2 closures and 2 Java calls for each active mod not yet found. 1,000 on and 30 dependents: about 31,000 rows, 62,000 pcalls a frame. 200 dependents: about 180,000 rows. A mod nobody needs: 1,000 rows, 2,000 pcalls a frame. SF.assess is cached; this walk is not.
- Game check: one run at the main menu with a long list: pick a framework mod that is on, About tab, watch the FPS readout; pick one that is off, compare.
- Fix: keep the answer: `local k = d.modId .. "|" .. tostring(MS.res.done)`; keep `SF._turn = { m = m, gen = g, v = {} }` and drop it whenever the active set changes (the screen's `self:dirty()`) and in SF.reset.

### p6-S1 Craft and Build tabs on stable: one slow frame a second with a big recipe list, and a hitch on first open
  CONFIRMED  grade S1  lines: stable only (fixed on 1.2)
- Where: main CraftingTab.lua:221-300 (gatherData: every ROWS_MS = 1000 ms the loop at :259 walks the whole source list in one frame) and BuildingTab.lua:242-256 the same; main CraftingCore.lua has CC.rowsBegin (:752) but no CC.rowsRun or CC.rowsAhead; main BuildingTab.lua:25 buildBuildCatalog makes the whole catalog on first open.
- Case: per refresh, for each recipe: RecipeIndex.visible, a pcall into the game for characterHasRequiredSkills, a pcall for isRecipeKnown, then CC.refreshRow. 3,576 recipes means about 7,000 calls into the game in one frame, once a second, while the tab is open; QA's figure for that is 41 ms (the commit title of 9f90a5b83 and PUNCH_LIST.md item 311, which says "One slow frame a second with 3,576 recipes was left; 9f90a5b83 on bridges-12 is the fix"). With the game's own recipes the same loop runs over fewer rows, so the cost is smaller there.
- Carry (this corrects the reader, who called the hand carry uncertain): main's CraftingTab.lua, BuildingTab.lua and CraftingCore.lua are each the same blob as the parent of 9f90a5b83 (git rev-parse of both), so 9f90a5b83 applies to main with no conflict. The CraftingCore.lua line of 00923f24f (`(rd._gen or -1) >= prevGen` in CC.refreshRow) then applies as written and is needed with it (a refresh dropped part way would otherwise lose the craftable answers). The Craft and Build part of defe55ef6 (the first list and the catalog made ahead) is a second, separate gain; between it and 9f90a5b83 the three files took 1.2-only work (859dbc1e9, 70a5dd1e6, 4b780a9ea), so that part is a hand carry.
- Game check: one run on 1.1.7 with a large recipe collection on (the 13 recipe mods of punch 311), World window on the Craft tab, frame readout on: one long frame each second. Not a wrong picture.
- Fix: cherry-pick 9f90a5b83 to main, add the one CraftingCore.lua line of 00923f24f, run craft_rows_perf_sim and ready_after_start_sim there. Leave defe55ef6's part for 1.2 unless the first-open stall is wanted on stable too.

### c01-S1 The Admin tab rebuilds its safehouse, faction and More tools rows every frame
  CONFIRMED  grade S2  lines: both
- Where: AdminTab.lua:168-214 (build), called every frame at :377 with no key (main :141, :349); measure at :391.
- Case: staff only, on a server, while the Admin tab's home list shows. Per frame: for each safehouse 2 closures and 2 pcalls (safe), one tr with an argument, one "h:"..i string and one row table; the same for each faction; 7 to 8 M.can (a closure and a pcall each) plus getText, tr and btnWords for the seven tools, and M.buttonW for each button in measure. With S safehouses and F factions that is 2S + 2F + about 10 pcalls and about 3(S + F) fresh objects a frame: about 30 pcalls on a small server (5 and 2), about 390 on a big one (150 and 40). The part above (homeItems) is already kept behind a key. Not a cost a player feels on most servers; garbage worth removing.
- Game check: not showable in one single-player run (the tab needs a server and a staff role); on a server count calls to SafeHouse.getTitle per frame with the tab open.
- Fix: keep the tail in st: key = safehouse count, faction count, tostring(st.house), tostring(st.faction), M.seq, M.qaCaps and a one-second stamp (math.floor(getTimestampMs() / 1000)); rebuild the safehouse, faction and tools rows only when the key changes, as AC.homeItems does.

### c01-S2 The selection band recounts milk and wool for every ticked animal every frame
  CONFIRMED  grade S2  lines: both
- Where: AnimalsQuick.lua:582-600 (selectionVerbs), called each frame from AnimalsTab.lua:3633 (main :3536) while a selection stands and no run goes.
- Case: per selected animal per frame: hasWool (canBeSheared, 1 pcall, plus the wool read when it shears) and hasMilk (canBeMilked, 1 pcall, plus the milk read): 2 to 4 pcalls each; plus a fresh table of two verb specs, the out table and its rows, and checkFeed's same-list walk. 10 ticked animals: about 30 pcalls a frame; "All milkable" on 100 cows: 300 to 400 a frame for as long as the selection stands. checkFeed and AQ.check already keep their answers for 500 ms; the counts beside them do not. S2, reaching S1 only on a very large herd.
- Game check: one run. Zone with 50 or more milkable animals, press All milkable, leave the band up; count AD.hasMilk calls per frame (a counter wrapped round it) or read the FPS readout with and without the selection.
- Fix: keep selectionVerbs' answer for AQ.CHECK_MS for the same player and the same list (the test checkFeed uses at 351-356, shared), and drop it in AQ.forgetChecks.

### c01-S3 The kept tool checks only grow and hold every animal ever checked
  CONFIRMED  grade S2  lines: both
- Where: AnimalsQuick.lua:413-431; filled from AnimalsTab.lua:1274 (every alert row, every verb, "goto" too) and AnimalsQuick.lua:592; emptied only at :493 (an act that passed its check) and AnimalsTab.lua:3707 (the feed picker).
- Case: a player who opens the tab on its alerts and never presses a verb keeps a row per alerted animal for the whole session. The key is the animal object itself, and IsoAnimal extends IsoPlayer, so each row keeps a whole character object alive after the animal has unloaded or died; touring several farms holds a few hundred. The poller lets go of its animals each minute; this table does not.
- Game check: one run, by Lua only: the table is a file local, so add a QA counter or read it in the sim (ZeDUI/tools/qa/animals_quick_sim.lua); in game, walk past two farms with the alerts open and count the keys.
- Fix: the reader's line, at the top of AQ.check: `local t = now(); if t - (_checksAt or 0) > 5000 then _checks = {}; _checksAt = t end` (declare `local _checksAt = 0` beside _checks).

### c02-S1 The ranch overview draws every row each frame, also the ones scrolled out of view
  CONFIRMED  grade S2  lines: both (main has no Nearby rows, the alert and zone card loops are the same)
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:1684-1690 (alert rows), :1705-1710 (Nearby rows), :1720-1727 (zone cards) in renderRanchOverview; rows at :1238 (drawAlertRow) and :1415 (drawZoneSummary, species tables built at :1449-1461).
- Case: no row tests itself against y .. y + h, and neither drawAlertRow nor drawZoneSummary returns early when outside; only the stencil hides them. With the page's own example (27 alert rows, 1961 px in a 650 px view) about two thirds of the rows are drawn for nothing: per alert row a portrait lookup, a texture draw, a getText and several text draws; per zone card two tables and a joined string a frame. Only while the Animals overview is open on a large ranch. Not timed, so S2 and not S1.
- Game check: one run. A zone with 20 or more animals in need (hungry and thirsty), Animals tab open on the overview; compare the frame time with the alerts section folded and unfolded (the readout QA uses).
- Fix: in the three loops keep the height sum and the rows[...] entry, and skip the draw call and the click zone when `curY + rowH <= y or curY >= y + h` (use ALERT_ROW_H and measureZoneCardH for the heights).

### c02-S2 The Butcher roster is filtered, weighed and sorted again every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:3418-3448 (renderButcherOverview), rows :3501-3517.
- Case: every frame, for every animal of the ranch: isBaby, isPregnant, the type and the weight (each a guarded engine call), a new table, then an insertion sort by weight. For 24 animals that is about 100 engine calls and 24 tables a frame plus up to 276 compares. The rows themselves are skipped when out of view (:3502), so the waste is the list build. Only while the Butcher sub-tab is open. Not timed.
- Game check: one run. Butcher sub-tab open with 20 or more animals; frame time against the Ranch sub-tab on the same zone.
- Fix: keep `eligible` on the butcher state for SORT_CACHE_MS, keyed on the poller's list (as sortedRoster does at :425), and rebuild only when the key or the time changes.

### c02-S4 A disabled context cell is stippled with 242 rects a frame
  CONFIRMED  grade S2  lines: both (AtomExtensions.lua is byte for byte the same on main)
- Where: 42/media/lua/client/ZeD/AtomExtensions.lua:705-716 (drawDisabledStipple), called at Molecules.lua:4161-4166 (drawContextCell) for every disabled cell, every frame. Callers of the cell: the context strip, and ZeD_Wheel.lua:327-332 (the wheel's slices, which also set isDisabled).
- Case: the cell is 22 units (Tokens.lua:538; the wheel's CELL is 22 at rest). Rows dy = 0..21: 22 rows; dots per row 11 (0..20 or 1..21 step 2): 242 drawRect calls per disabled cell per frame at any scale. Three disabled cells: 726 calls a frame while the strip or wheel is open. The count is right; the cost was not timed.
- Game check: one run. Open a context strip or wheel that shows disabled cells (an action the character cannot do) and compare the frame time with one that has none.
- Fix: one 22 by 22 unit stipple texture in media/textures/ZeD/lines drawn once with the tint, the rect loop kept as the fallback when the texture is missing.

### c03-S1 Four stores keyed by window are never emptied, so every closed prompt, menu and popout stays in memory
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/Atoms.lua:140, 158, 174 (`_cov`), 1446 and 1584-1585 (`_hoverSt`), 1475 and 1483-1484 (`_padHelp`); main 140, 1399, 1428.
- Case: every ZeD menu is a new object for each right-click (`Cls:new` at Overrides/ContextMenu.lua:614) and draws `ZeD.Focus.drawOverlay(self, self)` each frame (ZeD_ContextList.lua:553), which calls drawPendingHover (ZeD_FocusPaint.lua:338), whose lines 1584-1585 make `_hoverSt[win]` before any test. No line in the file sets any of the three stores' entries to nil (grep), and none is a weak table. So each menu, prompt and popout ever shown stays reachable for the session with everything it holds: its Java element, its action tree and the items and world objects its actions point at. No cost per frame; it is memory that only grows. Size per menu not measured.
- Game check: not showable in one run (the stores are file locals). By reading.
- Fix: keep the state on the window: `win._zedHoverSt`, `root._zedCov`, `win._zedPadHelp` in place of the three module tables.

### c03-S3 CT.syncFocus builds a signature string every frame for both windows, controller or not
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ContainerControls.lua:1509-1515; called every frame at ZeD_CharacterWindow.lua:6956 and ZeD_WorldWindow.lua:5667. main 1467-1473.
- Case: mouse and keyboard, both windows open, nothing changing. Each call makes a `parts` table, one string per button (three numbers turned to text) and one joined string before the `cc.focusSig == sig` test: about 2 tables and 20 to 40 strings a frame, to find nothing changed. No early return for mouse use (`win._focusRing` is there for every window). Small in time; it is steady garbage on every frame.
- Game check: not showable in one run (no visible effect; an allocation count would show it).
- Fix: the reader's, with the length kept: `if cc and cc.focusHits == hits and cc.focusN == #hits then return end` before the loop, and store both after. The table is new on every frame the band draws for real (pad in use, pointer on the band), so those frames still compare by string.

### c04-S2 The Cooking tab's once-a-second look can be heavy, worst when nothing goes in
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/CookingTab.lua:1705-1724 (CK.visible), :1659-1667 and :1685-1698 (takesSome, firstDish), :377 (ingredients); asked each frame by the tab strip (ZeD_CharacterWindow.lua:3707, 3807, 3904) and held to once a second by s.visAt.
- Case: the loop at 1715-1719 stops only at the first base that takes something; when nothing does, every base item of every dish is asked each second. javap: EvolvedRecipe.getItemsCanBeUse walks every type in the recipe's list for every container and checkItemCanBeUse calls ItemContainer.getItemsFromType, which makes a new list and walks that container, each time. Types per dish from the game's scripts: Stew 201, Salad 189, Sandwich 178, Beverage 45, Fruit Salad 34. A looted kitchen (ten bread slices, six bowls, ten mugs, no food in reach) is about 10 x 178 + 6 x (189 + 34) + 10 x 45 = about 3,600 type lookups for each container in reach, once a second, on any tab of the Character window. Two things lower it: a pot short of water and a base holding a fluid answer at once (the early returns at the top of getItemsCanBeUse), and with food in reach the loop stops early (only the bases of dishes that sort before the first match are asked). Not timed; the grade moves to S1 if QA's worst frame once a second shows it.
- Game check: one run, by timing. Spawn 10 Base.BreadSlices, 6 Base.Bowl and 10 mugs beside two or three full non-food containers, no food in reach, Character window open on any tab. Time 20 calls: `local w = <the window>; local t = getTimestampMs(); for i = 1, 20 do w._cook.visAt = nil; ZeD.CookingTab.visible(w) end; print((getTimestampMs() - t) / 20)`, without -debug.
- Fix: in CK.visible ask each kind of base once: key on recipe, full type and o.ok, and only for a base with no fluid container and no extra items (a bowl with water in it answers no where an empty bowl answers yes, and a started dish is its own case; those are still asked one by one). When the answer was no, look again after 3 s (`s.visAt = t + 2000` on that path).

### c04-S3 The Cooking tab draws and measures rows that are scrolled out of sight, and rebuilds its pop-up lists every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/CookingTab.lua:1125-1189 (rows: no test of cy against top and bodyH anywhere in 1113-1191), :1029-1037 and :1047-1051 (both pop-up lists built each frame), :1404-1408 (sortModes: three tables, two getText, two widths a frame), :1170-1171 (a new table a row for QA).
- Case: read through: each row, in view or not, costs one to three text measures, one or two truncations, up to five draws, the "x" count string, a zone table, an options table and a closure. Only while the Cooking tab is the one showing, and a full kitchen's stew has a few dozen rows, so the cost is small; the row skip is the part worth doing, the pop-up lists and sortModes are S3 on their own.
- Game check: not showable by eye; countable only with a timer around renderIngredients with 60 rows and the list scrolled.
- Fix: in the row loop keep `stamp(...)` and `cy = cy + rh` for every row (the controller's scroll-follow reads every row's place) and put the drawing between them inside `if cy + rh > top and cy < top + bodyH then ... end`. Build the Dish and base lists only when `s.popup == "dish"` or `"base"`.

### c05-S1 Lists of more than 4000 rows rebuild every row's controller stop on every refresh
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5338-5342, the makes at 5406 and 5429. main: 5049.
- Case: the limit is on a count that only grows. A list with more than 4000 row and section stops passes it inside one
  build, so the next build throws the cache away and makes every stop again: a table, an id string and two or three
  closures per row, each refresh, which is every frame while the controller is in use on the tab. Below 4000 rows it
  costs one full rebuild each time the running count passes 4000, which is harmless. Not measured; it needs a list of
  more than 4000 rows, so a very large collection on Show: All.
- Game check: one run only with a mod set that gives more than 4000 recipes; then the frame time on the Craft tab
  with the controller against the mouse.
- Fix: `or fc.made > math.max(4000, 2 * #zones)` in place of `or fc.made > 4000` (zones is the local declared just above,
  line 5333).

### c05-S2 An open card that "has everything but cannot start" scans the squares around the player every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:4108-4122, CC.craftSurface at 443-446, CC.findHandSurface at 450-454;
  the game's ISEntityUI.FindCraftSurface (client/Entity/ISEntityUI.lua:625-656). main: 3868.
- Case: an any-surface recipe open with every input in hand and no table in reach (the usual way to meet the "Needs a
  table or counter nearby" line). Each frame: FindCraftSurface(player, 2) walks radius 0, 1 and 2, 35 getGridSquare
  calls, canReachTo on up to 25 squares and canUseAsGenericCraftingSurface on every object but the floor. About 100 to
  200 calls into the game per frame for as long as the card is open; no throttle (CC.shortInputIdx beside it has one).
  Not a cost a player would feel on its own.
- Game check: not worth a run; a frame-time read of the Craft tab with such a card open against one closed would show
  a small step at most.
- Fix: keep the answer a second, as shortInputIdx does: `local now = getTimestampMs(); if not entry._surfAt or now -
  entry._surfAt >= 1000 then entry._surfAt, entry._surfHas = now, CC.craftSurface(playerObj, entry, bench) ~= nil end`
  and test `not entry._surfHas`.

### c05-S3 Chosen ingredients: the batch's most is worked out again each time the containers are regathered
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/CraftingTab.lua:366-421 (gatherDetail; the check is keyed on `chk.cont == containers`),
  CraftingCore.lua:3599-3608 (CC.pickedCraftCount), 3537 on (one picked action). main: CraftingTab.lua:377, 412.
- Case: a card open with a chosen ingredient and a batch. The containers table is a new one at every regather
  (CC.gatherDetail, 1500 ms) and at the start of every list scan (CC.logicScan writes win._craftContainers too), so
  the check is made again about every 1.2 to 1.5 s, and chk.pickSig starts empty each time: CC.pickedCraftCount then
  builds one picked action per craft the picks cover, up to chk.most, each a HandcraftLogic with setContainers,
  setRecipe, autoPopulateInputs and canPerformCurrentRecipe, all in that one frame. 20 crafts covered is 20 logics in
  a frame, again every second and a half with nothing changed. A long frame is likely with a big batch; not measured.
- Game check: one run. 40 of an ingredient in reach, a recipe with a batch, choose the ingredient's type on the card,
  leave the card open and watch the frame readout for a step every 1.5 s against the same card with no choice made.
- Fix: carry the picked count over a new check when nothing it depends on changed: before the new chk replaces the old
  one keep `old = win._craftStartChk`; after chk.most is known, when old.name, old.bench, old.ok and old.most are the
  new ones' and the type counts of the picked types in win._craftTypeCache are the same, copy old.pickSig and
  old.pickMost (put those counts into the signature CC.pickSig returns, so one compare covers both).

### c07-S1 The face pop-out's prompt check runs many times a frame for a controller player
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/FacePop.lua:372-398 (FP.padPrompt), wrap at :417-421, isMachine :248-254, call :57-64
- Case: the count is higher than the reader's. The game's loop (JoyPadSetup.lua:648-654, in updateJoypadFocus, run from the render tick for a pad with no window focused) calls `getBestButtonBindingAction` once per binding, and the enum has 28 bindings (javap of zombie.characters.CharacterJoypadButtonBinding), not seven. Each call runs `testInteractButtonAction` once or twice in getBestInteractButtonAction (ISButtonPrompt.lua:448-462) and once or twice again at its own end (:421-435). So 56 calls a frame facing N, S, E or W and 112 facing a diagonal, each followed by FP.padPrompt. With no machine and no game prompt (walking in the open) none returns early: each does FP.on() (a pcall), builds a two-entry table, and for every object on two squares runs three `instanceof`, three more in plateId's `pairs`, and `call(o, "isPropaneBBQ")` (a new closure and two pcalls). At two or three objects a square that is some 300 to 600 closures and 600 to 1,300 pcalls a frame, all for one answer. Not timed, and the game's own half of the same loop is heavy too, so graded S2; a timed run with a pad may raise it. (Appliances.lua:284-290 wraps the same function and adds a scan per call too; not this lot.)
- Game check: one run with a pad, walking in the open with no window focused. Lua: `local n, f = 0, ZeD.FacePop.padPrompt; ZeD.FacePop.padPrompt = function(...) n = n + 1; return f(...) end` (the wrap reads FP.padPrompt at call time), print n once a second: about 56 to 112 times the frame rate.
- Fix: in FP.padPrompt test `bp.aPrompt ~= nil` first, then a short memo of "nothing here": `local t = getTimestampMs(); if bp._zedNoSq == sq1 and bp._zedNoDir == dir and t < (bp._zedNoTill or 0) then return end`, and where the scan ends with nothing `bp._zedNoSq, bp._zedNoDir, bp._zedNoTill = sq1, dir, t + 100`. Replace `ipairs({ sq2 or false, sq1 or false })` with two calls of a local function.

### c07-S2 The Forage tab works the search radius out again every frame, and looks the zone up twice
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ForagingTab.lua:207-213 (getRadius), :147-162 (getZoneName, getZoneKey), called every frame from :1230-1237 (render)
- Case: `mgr:getOverlayRadius()` runs `updateModifiers` (game ISSearchManager.lua:995-1017): a new 11-field table and 11 forageSystem calls, among them the trait loop with `CharacterTrait.get(ResourceLocation.of(trait))` per trait definition (forageSystem.lua:1919-1930) and a walk of the worn items (:1791-1800). The game's manager does the same in its own update (`updateOverlay`, ISSearchManager.lua:1075-1087, from :1197-1200, before the search-mode test) and keeps `self.radius` and `self.modifiers`. One correction to the reader: that update is a UI update, about ten times a second, not once a frame, so the kept value can be a tenth of a second old; that does not matter for a number on a tab. `forageSystem.getDefinedZoneAt` (a `getZones` list each call, forageSystem.lua:1446-1456) is asked twice a frame. Only while the Forage tab shows.
- Game check: one run. Forage tab open; wrap `ISSearchManager.updateModifiers` with a counter and print it once a second: about the frame rate plus ten with the tab showing, about ten with another tab.
- Fix: `return mgr.radius or mgr:getOverlayRadius()` at :212; one zone lookup that returns key and name, on the 250 ms timer with the categories.

### c07-S4 The water scan costs a closure and a pcall per square, every half second while the World window is open
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/FishingLog.lua:207-209 (isWater), :214-239 (L.water); asked by L.visible :243-248 (the tab's `visible`, FishingTab.lua:1318, through ZeD_WorldWindow.lua:211-212) and by FT.snap (FishingTab.lua:149)
- Case: with no water within 10 tiles (anywhere inland) the `(not bd or d2 < bd)` shortcut never helps, so every 500 ms the scan asks all 317 squares of the circle, each through `safe(function() ... end, false)`: 317 closures and 317 pcalls in one frame, twice a second, for as long as the World window is open, also when the player has not moved. With no rod in hand this comes from the tab strip's `visible`; with one, from the tab's snap while it shows. `IsoGridSquare:getProperties()` does not return nil for a loaded square, so the per-square guard buys nothing. Not timed; it is a small burst on a fixed beat, the kind that shows as a lone long frame.
- Game check: one run, inland. Lua: `local L = ZeD.FishingLog; local t = getTimestampMs(); for i = 1, 200 do L._resetScan(); L.water(getPlayer()) end; print((getTimestampMs() - t) / 200)` gives the ms one scan costs.
- Fix: `local function isWater(sq) return sq ~= nil and sq:getProperties():has(IsoFlagType.water) end`, one pcall around the two loops, and keep the last answer while `px, py, pz` are the same as the last scan's.

### c08-S2 Every shaped cell's outline is worked out again on each model rebuild, about once a second per grid column
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/GridLayout.lua:629-632 (the layout is kept on `c.m == M`), :576-593 (a GL.geom per shaped cell), :282-357 (GL.geom). The model is a new table on every rebuild (InventoryRenderer.lua:2949-2951), which comes on any change of the container and on a time beat.
- Case: Multi-Slot (`shapes = true`), a bag of 100 things bigger than one square, standing still: each timed rebuild makes a new M, so attach calls provider.layout and shape() again and 100 GL.geom calls run (each 4 closures, 5 tables plus the mask and (2w-1)(2h-1) blocks with up to 5 F calls each), all thrown away at the next rebuild. Correction to the reader: the beat is every 3 s per column (MODEL_REFRESH_MS = 3000 since Dec 7, stretched by performance mode), not once a second. So it is 100 geoms every 3 s per open grid column on top of the model's own rebuild, in the same frame: it adds to the one long frame every 3 s, not to every frame. Not timed.
- Game check: one run with Multi-Slot and a full bag: wrap `ZeD.GridLayout.geom` with a counter and print it every few seconds while standing still; it climbs by the number of shaped cells every 3 s per column.
- Fix: a module table of geoms keyed by shape and size (`w * 32 + h` for blocks, the mask string for masks, with cell, gap and t in the key or the table dropped when they change). A geom is read-only after it is made, so cells can share one.

### c09-S3 A pick that loses more than 300 things in one look is never pruned
  CONFIRMED  grade S2  lines: both
- Where: InventoryPicked.lua:100-136 (prune), the cap at :122-123.
- Case: as written, and wider than written. `return nil` at 123 leaves before line 133 removes anything, so the
  next look asks the same questions and gives up again; the line keeps counting and weighing things that are
  gone until a click. Three things lower the bar the reader gave: (1) with columns the last column's list is
  added twice (111 adds holder._inventory, 112 adds it again as a column), so two columns make three lists and the
  cap falls at the 101st gone pick, three columns at the 76th; (2) in the World window's one Nearby list every
  pick fails the own-container test at 119-120 (its container is the real place, the shown one is the stand-in),
  so every pick is "asked" and any pick of more than 300 rows is never pruned at all, even when things leave one
  at a time; (3) a pick is a row, so a closed stack is one pick: it takes more than 300 picked rows (an open
  stack's rows count each). Still rare for a player, and while stuck each look runs up to 300 list searches.
- Game check: one run, by Lua. Give 310 nails, open their stack in the main list, click the first row and
  Shift-click the last (310 picked), then remove them at once (`getPlayer():getInventory():RemoveAll("Nails")`):
  the help line keeps "310 of N picked" and their weight until the next click. With 250 the picks drop away.
- Fix: do not give up, skip. Replace 122-123 with
  `if asked + #lists > ASK_MAX then here = true else asked = asked + #lists; for i = 1, #lists do if lists[i]:contains(it) then here = true; break end end end`
  (a pick not asked this look is kept and asked on a later one; `was` stays exact, so the lone-pick and the
  "nothing picked" rules at 132 and 134 stay right). In `add` list an inventory once (`if inv and not shown[inv]`),
  and for the Nearby stand-in ask its own `contains` uncounted (a set lookup, NearbyLoot.lua:80).

### c10-S1 ItemTipRows keeps one reading per player, so two open cards read the game's tooltip on every model build
  CONFIRMED  grade S2  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ItemTipRows.lua:671 (kept) and :702-726 (readRows).
- Case: `kept[pn]` holds one item per player. Each card rebuilds its model every 250 ms (ItemCardOrganism.lua:720, :811) and each build calls factsFor, then the tooltip source (ItemFactsPanel.lua:668). With R.routes true (a mod wraps ISToolTipInv.render, or the item's class has a Lua DoTooltip) and two cards of one player on different items (Character window and World window, or the Equip tab's), each ask finds the other card's item in kept, so each build runs R._read: about 8 hidden tooltip renders a second, against 1 a second per item when the keep works (BEAT_MS 1000). The slow-tooltip back-off (:720, up to 10 s) is thrown away the same way, so a mod whose tooltip takes 20 ms would cost about 160 ms a second in 20 ms steps. With a normal tooltip (well under 1 ms) nobody feels it, hence S2. Cost not measured.
- Game check: with a tooltip mod on (or `local o = ISToolTipInv.render; ISToolTipInv.render = function(s) return o(s) end`), open a card in each window on different items and print ZeD.ItemTipRows._reads twice, 10 s apart: about 80 more, against about 10 with one card.
- Fix: keep per player a small table keyed by item (three entries, the oldest dropped), each with its own at, due and rows.

### c11-S1 The Journal's log lays out and draws every entry every frame, in view or not, and the log has no cap
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/JournalTab.lua:926-952 (the measure pass, called each frame from :1073), :1268-1361
  (the draw loop), :569-587 (wrappedLines); ZeD_JournalReaders.lua:1126-1132 (entries added, no cap).
- Case: per entry of every open month, per frame, in view or not: wrappedLines twice (each builds a key from two
  tostring and two concats, one of them tostring of a Java font), truncText, drawText, hoverIn, one options table
  and two id strings for the delete button, three ZeD.tr, focusOf, one delete-zone table, drawBody per line and a
  divider. Only the tags are held to inPadReach (:1325-1330). Entries are added only by the player's own Save (no
  automatic entries: the one insert is J.addLogEntry), so the count is what the player writes: tens for most, where
  this is small; a few hundred for a diarist, where it is 2 tables, 6 strings and about 8 draw calls an entry a
  frame. Not timed. S2, not S1, because the list only grows by hand.
- Game check: one run, only as a timing: in Lua add 300 entries to the character's ZeD_Journal.entries, open
  Character > Journal > Log and read the frame time against the same page with 5 entries.
- Fix: in the draw loop, when the entry is outside inPadReach (reach.y = curY, reach.h = the entry's height), add
  `ZeD.JournalTab.entryH(headH, T.sp.rowGap, #lines, bodyH, T.px(2), T.sp.xs) + T.px(1) + T.sp.afterGroove` to curY
  and skip the rest of the body. In wrappedLines compare font and ZeD.T.scale as two kept values instead of building
  a string.

### c11-S2 On the dark Survey map every mark is recolored and put back each frame, about a dozen game calls a mark
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/MapNotes.lua:202-229, called each frame from MapsTab.lua:2082 (and unlighten from
  MapsTab.lua:1389 and OnPostUIDraw, MapNotes.lua:231). The same on main (MapNotes.lua:202-229, MapsTab.lua:1356).
- Case: Survey style on the Dark theme (both defaults) with the Maps tab drawing. For every symbol in the store,
  the map's own labels included: getSymbolByIndex and isUserDefined. For every mark of the player's: getRed,
  getGreen, getBlue in inkOf; for one in a game ink the same three again at :225, getAlpha and setRGBA at :226, then
  getAlpha and setRGBA in unlighten: 12 calls into the game a mark a frame. Ten marks: about 120 calls, nothing.
  With Draw On The Map (each stroke piece is its own symbol, ModSupport/DRAW_ON_MAP.lua:130) a sketch of 2,000
  pieces is some 24,000 calls a frame. Not timed.
- Game check: one run, as a timing: on the dark Survey map add 2,000 marks in Lua (ZeD.MapNotes.addSymbol in a
  loop) and read the frame time with the Maps tab open against Light or Color.
- Fix: have inkOf return r, g, b with the index so :225 does not ask again; keep the ink index per symbol while the
  store's symbol count is unchanged (drop the keep in M.setInk, M.addSymbol, M.addNote and M.remove), so a still map
  costs two setRGBA a mark. Time a large sketch before doing more.

### c12-S1 The world map kept "for the next unfold" is lost with the World window, so the Map key still builds a new map on every press
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:2031-2044 (the spare is read from the window), :2923-2925 (kept on the
  window), :2954-2961 (the window the map opened is closed right after); ZeD_WorldWindow.lua:4154-4199 and :4278 (toggle
  builds a new window with the field nil; main :4235); Overrides/WorldMap.lua:41-51.
- Case: World window closed, Map key. WorldMap.lua:42 opens a new window and marks `_mapOwnsWindow`; the unfolded window's
  first frame finds no spare and builds a ZeD_WorldMap (2045-2055). Map key again: closePopout keeps it at :2924, then
  :2959 closes the window, and the spare goes with it. Every press pair is a new map. The drawer's map is the same:
  new with each World window that opens on the Maps tab, and never kept. The keep only works for unfolds inside one
  World window. Graded S2, not S1: the cost (about 3 MB a map that does not come back) is the file's own figure from the
  Nov 29 runs and was not measured again; if it holds, 100 Map key presses in a session is about 300 MB.
- Game check: one run with the memory probe of the Nov 29 runs: 30 Map key open and close pairs with the World window
  closed against 30 with it left open; the first should climb by a map each time, the second stay flat.
- Fix: keep the spare on the module per player (`ZeD.MapsTab._spare[pn]`) at :2924 and read it at :2031; on reuse the
  lines 2035-2041 already set `_parentWin`; also set `spare.playerObj = win._playerObj` and drop the spare when that
  changed (a new character). If the pcall at :2034 fails after addChild, call `spare:detachFromParent()` in the failure
  branch at :2043: today a failed spare stays in the panel under the fresh map.

### c12-S3 The pens are looked for four times a second for as long as the Maps tab shows
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:141-167, called from _enforceInk (:225) by the toolbar every frame (:1710).
- Case: the cache holds 250 ms, so 4 refreshes a second while the Maps tab shows. Each: 5 pens, each a new closure, a
  pcall, ItemTag.get(ResourceLocation.of(...)) and containsTagRecurse, then containsTypeRecurse when the tag did not
  find it (the usual case for the pens not carried), then 2 searches for the eraser: up to 12 whole-inventory walks in
  one frame, so up to 48 a second, tool in hand or not. Each walk visits every item in every carried bag. It is a small
  burst every 250 ms that grows with what is carried: the kind of periodic bump the steady frame work looks for. The game
  looks only when the inventory changes (ISWorldMapSymbols.lua:1323, 1490; ISWorldMap.lua:1513, 1551). In split view the
  cache is keyed on one player (`_ink.who`), so two Maps tabs would refresh every frame.
- Game check: one run, uncapped, a character carrying several full bags, Maps tab open and still: look for a worst
  frame every 250 ms in the frame log, gone when another tab shows.
- Fix: resolve the five tags once (a file-level table filled at first use), and refresh once a second unless a tool is
  up or an action asks (fresh = true is already passed by every action).

### c13-S1 The trailer page reads every animal and both containers again each frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/MechTrailer.lua:186-203 (TR.prepare, called each frame at MechanicsTab.lua:2810), :143-166 (model), :601-618 (containerInfo, each frame through containerRow :625), :821 (portraitOf per row), :680 (animalsOf only for a count).
- Case: with an animal trailer's page showing, each frame builds the palette (four blended colors), one model per animal (about ten engine calls under pcall, three tables, up to four getText), a group per kind, then each row resolves its portrait again and each container row walks every item (two engine calls and a string.find per item). A trailer holds from two or three cows to a dozen or so hens, so this is on the order of 100 to 300 engine calls and 30 to 60 small tables a frame, on this one page only. Not timed; not a cost a player would feel, but plain waste next to the 250 ms parts cache.
- Game check: not showable in one run by eye; a timing of MT.render on a full trailer's page before and after would show it.
- Fix: in TR.prepare keep ms, colors and groups for 250 ms keyed on v:getId() (`if c and c.vid == vid and t - c.t < 250 then return end`), drop the cache when a trailer action is queued or ends, and keep containerInfo's answer on the same cache.

### c13-S2 The Vehicle tab rebuilds its lists and readings each frame beside the caches it already has
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/MechanicsTab.lua:2145 (groupedParts :1905-1960 each frame), :1516 and :1752 (overallCond :481-492, twice a frame on an inspected car), :2043 with :658 and :2388 with :2008 (ZeD.getFixes twice a frame with a card open), :2432 (installPicks each frame on the install card), :2394 (cardStats).
- Case: on an inspected car with 40 to 60 listed parts, each frame rebuilds the grouping (five tables, a row table per part, two closures, a sort in the worst-first order), walks every part twice for the overall condition (three engine calls a part, so 250 to 350 calls), and with a card open asks the fixes twice and rebuilds the pick list, all beside a parts cache of 250 ms and a needs cache of 300 ms. Only while the Vehicle tab is drawn. Not timed.
- Game check: not showable in one run by eye; time MT.render on an inspected car with a card open.
- Fix: store the overall condition and the grouped rows on s.partsCache when cachedParts rebuilds it (:466-478), with the grouping rebuilt also when s.sort changes; read both from there at :1516, :1752 and :2145. The card's parts (repairOnlyOff, the pick list) can move under the needs cache after that if a timing asks for it.

### c14-S1 A held scroll arrow repeats once per drawn frame, so its speed follows the frame rate
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:1333-1339 (ZeD.Molecules.scrollBar, 46 call sites); ZeD_MainMenu.lua:1265-1270
  (MM.scrollBar, its hit's drag, called each frame the button is down: ZeD_MainMenu.lua:1216). main: Molecules.lua:1332, ZeD_MainMenu.lua:1264.
- Case: hold a bar's down arrow. After 300 ms every call steps one row, and the bar is called once per drawn frame
  ("each frame", 1295). No time is kept between steps: 60 rows a second at 60 FPS, 30 at 30, 240 at 240 with the cap
  off. No cost; the speed is tied to the frame rate (as a bug it would be grade C).
- Game check: one run, two frame caps. On a list of 300 rows or more with a ZeD bar (the Vehicle tab's part list, a
  main menu list), hold the down arrow 2 seconds at a 30 FPS cap and again with the cap off; the rows passed differ by
  the FPS ratio.
- Fix: in both, `and now - sb._heldAt > BAR_REPEAT_MS and now - (sb._repAt or 0) >= 40 then sb._repAt = now; sb:setScrollPos(...)`
  (25 rows a second). Better: MM.scrollBar's drag calls one shared helper.

### c14-S3 The dishwasher card redraws its tiled wall and cabinets rect by rect every frame
  CONFIRMED  grade S2  lines: both (file identical in main)
- Where: 42/media/lua/client/ZeD/ObjectCardDishwasher.lua:386-406 (tileSide), 414-425 (tileWall), from drawCabinets 430 and drawFace 462.
- Case: needs the Dishes mod and the industrial dishwasher's card open. The wall is laid over the card's whole width,
  behind the face too. Face 168 x 262 art px (DishwasherPx.lua:171-172), tile 28: at a 466-unit card that is about
  17 columns x 10 rows in view, each tile 5 rects plus 0 to 2 specks: about 1,000 drawRect calls a frame, each through
  tileClip (4 min or max, P.color, P.rect) and the number stream, every frame, for a picture that never changes at a
  given width. About a third of them (168 of 466 art px) lie under the face. The home machines' cabinets are small.
  Cost not measured; only while that one card is open.
- Game check: one run with the Dishes mod: open an industrial dishwasher's card, count the card's drawRect calls in
  one frame (a wrapped drawRect), compare with a home dishwasher's card. No visible sign.
- Fix: build the wall once per (la, la + des.w + ra, H) as flat {x, y, w, h} lists per color (grout, face, hi, lo,
  speck), keep them on the module, draw with P.rects (ZeD_PixelParts.lua:189, it merges and keeps). Skip columns
  wholly under the face except the strip its legs show.

### c15-S1 A body control that throws on a mouse click runs again every frame (framework, outside this lot)
  CONFIRMED  grade S2  lines: both
- Where: ObjectCards.lua:1831-1837 (`_pointer`), 294-310 (OC.ownRun calls fn bare), 1772 (render calls `_pointer`
  every frame), 1943 (the pad's onActivate, also bare, once per press).
- Case: the mechanism holds as written. A throw in z.run leaves `_pointer` before `self._pressFid = nil` (1835) and
  `self._wasDown = down` (1837); on the next frame `self._wasDown and not down and self._pressFid` is true again,
  zoneAt finds the same zone, and the run fires again: once per drawn frame, each with a logged error, until the
  pointer leaves the zone. The divider in render is skipped on those frames. What I could not find is a run that
  throws today: the reader's example is real as a path (ObjectCardMedic.lua:309 and 351 to treat at 198 to
  HealthTab.lua:986, the game's ISHealthPanel.doBodyPartContextMenu with no pcall, where other mods add their own
  menu entries), but no throw was produced. So this is a guard worth adding, not a fault a player meets now: S2.
- Game check: one run, with a forced throw. Open any object card, then in the console:
  `local c = ZeD_WorldWindow.getObjectCard(0); local z0 = c.zone; c.zone = function(s, z) if z.body and z.run then z.run = function() error("qa") end end; z0(s, z) end`
  Click a body button and hold the pointer still. Look for: the error count climbing every frame, not once.
- Fix: at 1831-1836, clear first and protect:
  `local fid = self._pressFid; self._pressFid = nil; self._wasDown = down`
  `if z and z.fid == fid and z.run then`
  `    local ok, err = pcall(OC.ownRun, self.entry, self:player(), z.run, self, self:player())`
  `    if not ok then ZeD.logOnce("ObjectCards zone " .. tostring(fid), err) end`
  `end`
  and the same pcall at 1943.

### c15-S2 The farm card counts every crop's seeds four times a second on plowed land
  CONFIRMED  grade S2  lines: both
- Where: ObjectCardFarm.lua:283-318 (seedRows), 349 (called when the plot is plowed); OC.REFRESH = 15 sixtieths
  (ObjectCards.lua:70).
- Case: the count holds. The game's crop table is in farming_vegetableconf_vegetables.lua (32 crops, 28 seedTypes
  lists, 35 names in them) and farming_vegetableconf_herbs.lua (23 crops, 18 lists, 31 names): 55 crops, and about
  70 seed names once the commented-out lists and the crops with seedName alone are settled. Each is one
  `inv:getCountTypeEvalRecurse(name, goodSeed)`, a walk of the whole inventory with bags, so about 70 walks four
  times a second while a plowed furrow's card is up. What makes it lighter than the reader feared: the game's
  predicate compares the type in Java first and calls the Lua test only on a match (javap of
  ItemContainer$TypeEvalPredicate.test), so a walk costs string compares, not Lua calls. With 300 items carried
  that is about 21,000 compares per refresh: my estimate is under 1 ms each, a few ms with a very full pack. Not
  timed. Waste worth removing, not a cost a player would feel.
- Game check: not showable by eye. To time it: a plowed furrow, a pack of 1,000 items, and
  `local t0 = getTimestampMs(); for i = 1, 100 do <def.refresh(t, getPlayer())> end; print(getTimestampMs() - t0)`
  with t from `ZeD_WorldWindow.getObjectCard(0).entry`, run without -debug.
- Fix: smallest, keep the walks but make them once a second: at 349
  `local nowMs = getTimestampMs(); if not t._seeds or nowMs - (t._seedsAt or 0) >= 1000 then t._seeds, t._seedsAt = seedRows(player, d.skill), nowMs end`
  `d.seeds = d.plowed and t._seeds or {}` (and clear t._seeds after a Sow press so the count drops at once). The
  reader's one-pass form with getAllEvalRecurse makes one Lua call per item carried, which may cost as much as the
  70 Java walks; time it before choosing it.

### c16-S1 A card control whose handler throws is run again every frame while the pointer rests on it
  CONFIRMED  grade S2  lines: both
- Where: ObjectCards.lua:1831-1837; render 1771-1775 calls _pointer bare; OC.ownRun 294-310 has no pcall around fn.
- Case: the logic holds: a throw in z.run leaves 1835 and 1837 unrun, so the next frame is again "was down, now up, same
  zone" and runs it again until the pointer leaves. UI.button passes opts.run straight into the zone (480-481), so body
  buttons and the header's pop-out are open to it. No run that throws was found (the reader found none either), so this is
  a guard against a later fault or another mod's, not a fault a player meets today.
- Game check: only with a planted error: `ZeD.FacePop.toggle = function() error("qa") end`, click a card's pop-out
  button and leave the pointer on it: the error count climbs every frame.
- Fix: `local fid = self._pressFid; self._pressFid = nil; self._wasDown = down` before the run, then
  `local ok, err = pcall(OC.ownRun, self.entry, self:player(), z.run, self, self:player()); if not ok then ZeD.logOnce("ObjectCards zone " .. tostring(fid), err) end`.

### c16-S3 The craft preview builds a new item and reads the inventory again four times a second
  CONFIRMED  grade S2  lines: both
- Where: ObjectCardPreview.lua:307 (def.refresh, no cache), 159-294 (craftData), 237 (instanceItem), 215 and 263
  (getFirstTypeRecurse); OC.REFRESH = 15 sixtieths (ObjectCards.lua:70).
- Case: with a craft recipe's preview card open, OC.tick runs def.refresh every 250 ms, and the craft branch builds a new d
  each time: one instanceItem (a new item and its OnCreate), ZeD.itemFacts on it, and for a weapon, firearm or clothing
  output one recursive inventory search per valid type of each used-up input. The build branch beside it is kept per skill
  level (303-305). Four times a second, not every frame: waste, not a cost a player feels.
- Game check: open the preview of a recipe with a weapon output and count instanceItem calls for 10 s (wrap the global):
  about 40 where 1 would do.
- Fix: keep the made item and its facts on the target (`t._out`, keyed by types[1]) and build them again only when the
  type changes; leave the search for the carried item on the refresh.

### c16-S5 The trough card scans the whole inventory twice every 250 ms with a new closure and a pcall per item
  CONFIRMED  grade S2  lines: both
- Where: ObjectCardTrough.lua:201-205 and 214-219.
- Case: each refresh (every 250 ms, only while a trough card is open) walks every carried item once for feed, with a new
  closure and a pcall for each item (203), and a second time for fluid containers when the trough has a fluid container
  and no food (213, so the reader's "skip when hasFood" is already there). With 300 carried items that is 300 closures and
  300 pcalls four times a second: a small cost at each refresh, not every frame.
- Game check: not worth a run; a count of the predicate's calls with a full pack would show it.
- Fix: `local ok, v = pcall(o.isItemAllowedInContainer, o, cont, it)` (the form line 217 already uses), and one walk that
  fills both lists.

### c18-S4 The read-mark cache holds one player at a time
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ReadMarks.lua:229-237 (main 196-204); asked for every drawn row, of any kind of item, at InventoryRenderer.lua:1927, 2101 and 3859.
- Case: with one player nothing is wrong (one rebuild a second). With two local players (split screen) and "Read marks in item lists" on (it is off for a new player), player 1's windows ask with p1, then player 2's with p2: `_cacheP ~= p` empties the whole table at each change, at least twice a frame, so every drawn row of both players goes through R.compute every frame. A row that is not reading matter costs the pcall round R.compute and 4 pcall'd item calls (isRecordedMedia, IsMap, IsLiterature twice); a book costs more (mod data, the read tests, translated words and a few tables). With 80 to 120 rows on screen over four windows that is 400 to 600 pcalls a frame where the cache was meant to make it that many a second. Nothing keeps the path off but the setting and having one player.
- Game check: not showable in one run without a second local player (a second pad). With one: split screen, read marks on, both players' lists open, `local f, n = ZeD.ReadMarks.compute, 0; ZeD.ReadMarks.compute = function(p, i) n = n + 1; return f(p, i) end` (R.state calls it through the table, line 240): n climbs by the row count every frame instead of every second.
- Fix: one cache a player number, the player object kept to catch a new character:
  `local pn = p:getPlayerNum(); local c = _byPn[pn]`
  `if not c or now - c.at > CACHE_MS or now < c.at or c.gen ~= ZeD._trGen or c.p ~= p then c = { at = now, gen = ZeD._trGen, p = p, rows = {} }; _byPn[pn] = c end`
  then read and write `c.rows[item]`; R.clear becomes `_byPn = {}` (the QA tool zedqa_read_marks.lua calls it). This also carries S3's clock test.

### c19-S1 Settings.lua's main chunk is one local away from failing to load under -debug
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/Settings.lua, the main chunk (199 locals declared on 1.2, 198 on the stable line); ZeDUI/tools/qa/KCheck.java (never sets the debug flag).
- Case: checked in the game's own compiler, not taken from the reader. org.luaj.kahluafork.compiler.FuncState makes `actvar` (short[200]) and `actvarline` (int[200]). LexState.new_localvar checks the live count against 200 (`nactvar + n + 1`, "has more than 200 local variables"), then, only when zombie.core.Core.debug is set, writes `actvarline[index]` where the index is the local's running number in the function (registerlocalvar returns nlocvars, which never goes down). So with the flag on, the 201st local a function ever declares (parameters, loop variables and each for loop's three hidden ones included) throws ArrayIndexOutOfBoundsException: Index 200. The flag is set by `-debug` (MainScreenState.main, also by -imgui). Measured with hunt\run\k200\K200.java: Settings.lua's main chunk on 1.2 takes 1 more local with the flag on and fails at 2 (ArrayIndexOutOfBoundsException); with the flag off it takes 89 more (111 live) and fails at 90. On the stable line: 2 with the flag on, 90 with it off. The file loads today in both modes on both lines. KCheck.java calls LuaCompiler.loadis and never touches Core.debug, which nothing but the launch arguments sets, so it compiles as a player's game does and cannot see the -debug limit. This is the fault already written down as Q260 in the knowledge bank (InventoryRenderer.lua, the module left nil).
- Game check: none needed, K200 shows it without the game. In a run: add two `local` lines at the top of Settings.lua and start with -debug; the console shows the exception at LexState.new_localvar and ZeD's options are gone.
- Fix: in KCheck.java before the loop: `Class.forName("zombie.core.Core").getField("debug").setBoolean(null, true);` (the flag on is the stricter of the two: the live check still runs). In Settings.lua free room now: drop `cycleNext` as a local (dead, see below) and use `liveIdx` for `pickedIdx` (same body, 523-526 and 1423-1426), then move the loops at 361-396 and 533-646 into one-shot local functions. See the table below for the three other places near the limit.

### c19-S2 The oven view reads every item through about ten guarded Java calls on every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/StationAppliance.lua:1170 (`local rows = contents(st)` in SA.render, every frame), 470-511 (contents), 1174 (`read(st)`, seven guarded calls), 1183 and 1224 (the plain card run twice in Simple), 1405-1408 (focusKey reads again). Stable line: 1153, 1166.
- Case: with the Craft tab on an oven, or the oven's own window open, each frame makes one table per item and up to ten `call`s (a pcall by method name, Stations.lua:46-53) per cookable item, plus about 20 for the appliance. With 5 items that is about 70 guarded calls a frame, with 15 about 170. Not timed, and only while that view is on screen, so S2, not S1.
- Game check: one run would show it only on a timer: oven bound with 15 items, frame time with the tab open against closed.
- Fix: `if ZeD.Refresh.due(st, "_rowsAt", 250, st._rows == nil) then st._rows = contents(st) end; local rows = st._rows`, and set `st._rows = nil` where an action changes the oven.

### c19-S3 The machine and general views refresh by frame count, not by the clock
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/StationGeneral.lua:32, 120-128; 42/media/lua/client/ZeD/StationMachine.lua:36, 222-231. The same lines on the stable line.
- Case: `st._gdT = (st._gdT or REFRESH) + 1; if st._gdT >= REFRESH` with REFRESH = 20 frames: 3 gathers a second at 60 FPS, 7.2 at 144, 12 at 240, and performance mode does not stretch it. Each gather walks every bag's items (isEquipped and getFullType per item, acceptsItem per kind and input). ZeD_Refresh.lua:62-69 (R.due) is the project's own answer to this.
- Game check: not worth a run; the code is plain.
- Fix: `if ZeD.Refresh.due(st, "_gdAt", 330, st._gdDirty or not st._gd) then st._gdDirty = nil; st._gd = gather(st, player) end` with `dirty` setting `st._gdDirty = true`; the same with `_md` in StationMachine.

### c20-S1 The QA stamp in the strip decorators runs in players' games and only grows
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/StripDecorators.lua:57-65 (X.run), called per strip button per frame from
  ZeD_CharacterWindow.lua:4239, :4395 and ZeD_WorldWindow.lua:3731, :3888.
- Case: grep over 42 and ZeDUI/tools: `_stripDecorated` is written only here and read only by
  ZeDUI/tools/qa/zedqa_capacity.lua:163-169 and zedqa_immersive_searching.lua:95; nothing in 42 clears it. It only
  runs with a decorator registered: ModSupport/ContainerCapacityIndicator.lua:108, ImmersiveSearching.lua:360,
  AtmosphericLooting.lua:280 (each behind its own "is the mod on" return), and in 1.2 also PageButtons.lua:241 once a
  mod colors a container button. With one of those on, every container a strip ever showed stays keyed in the
  window's table (a strong hold on the ItemContainer and what it points to) for the life of the window, plus one
  small table each. No frame cost; a slow growth over a long looting session, not measured. Without those mods
  nothing is written (X.run returns at :52).
- Game check: one run with Container Capacity Indicator on: open and step through 20 containers, then
  `local n=0; for _ in pairs(ZeD_WorldWindow.getWindow(0)._stripDecorated) do n=n+1 end; print(n)` only ever climbs.
- Fix: stamp only when QA has asked: at :60-61 `local st = win._stripDecorated; if st then ... end` (do not create
  the table), and have zedqa_immersive_searching.lua set `w._stripDecorated = {}` before its wait, as
  zedqa_capacity.lua:163-164 already does.

### c20-S3 The thermal gather reads seven of the eight getters twice per body part
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ThermalTab.lua:246-261 (gatherData); main ThermalTab.lua:246-261 (the guard at :255).
- Case: the view loop stores under `view.id` ("skinTemp", "skinTemp_ui"); the detail loop tests
  `nodeData[row.getter]` ("getSkinCelcius"), a key the first loop never writes, so the guard is always true. Per
  body part: 14 calls in the first loop and 16 in the second where 16 would do. 17 parts: 510 Java calls per
  refresh against 272, every 15 frames while the Thermal tab draws (:302-305). About 16 wasted calls a frame on
  average: not felt, but the guard is dead and the fix is three lines.
- Game check: not showable in one run by eye; a count wrapper on one node getter shows two calls per refresh.
- Fix: run the detail loop first without the guard, then fill the view keys from it:
  `for _, view in ipairs(VIEWS) do nodeData[view.id] = nodeData[view.getter] or 0; nodeData[view.id .. "_ui"] = nodeData[view.getter .. "UI"] or 0 end`
  (every view getter is also a detail row: :44-50 against :57-70).

### c21-S1 The action bar builds a mod action's label from scratch every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ActionBar.lua:287-326 (AB.label), called from AB.state at 469 and 490, which ZeD_ActionBarLayer:prerender calls every frame at 855. The label code is the same in main (the only differences between the two lines in this file are the red-to-green fill).
- Case: a mod's action that is not in AB.LABELS, has no entry in AB.modLabelKeys and does not derive from a listed game action, for example Type "ISTakeDieselAction" made straight from ISBaseTimedAction. Each frame it runs: the class walk (one getmetatable, one rawget, break at ISBaseTimedAction), then AB.autoLabel (lines 252-264): seven gsubs, a gmatch into a new table, lower, the gerund's subs, two uppers and a join. About 20 string calls, one table and about a dozen short strings a frame, for as long as that action runs with the bar on. Nothing stops it: AB._actKeys (286) is filled only on the AB.LABELS branches (295-297, 317-319). One correction to the reader: it is once a frame, not twice. During the walk the walk's own type is in AB.LABELS (line 147), so only the next action's label takes the slow path. A cost a player would not feel, but steady garbage that is free to remove.
- Game check: count it, it cannot be seen. In the Lua console: `local a = setmetatable({ Type = "XTakeDieselAction" }, {}); local b = { Type = "ISReadABook" }; local t = getTimestampMs(); for i = 1, 100000 do ZeD.ActionBar.label(a) end; print(getTimestampMs() - t); t = getTimestampMs(); for i = 1, 100000 do ZeD.ActionBar.label(b) end; print(getTimestampMs() - t)`. The first number is the slow path, the second the cached one.
- Fix: cache the outcome per type after the modLabelKeys branch (so a mod's own words still win), and only for a string type (a nil key throws on write):
  ```lua
  AB._auto = AB._auto or {}
  -- after the modLabelKeys branch, in place of lines 312-325
  local c = nil
  if type(t) == "string" then c = AB._auto[t] end   -- (false is a kept answer: no "and/or" here)
  if c == nil then
      c = false
      local cls = getmetatable(action)
      for _ = 1, 4 do
          cls = cls and getmetatable(cls)
          local pt = type(cls) == "table" and rawget(cls, "Type") or nil
          if not pt or pt == "ISBaseTimedAction" then break end
          if AB.LABELS[pt] then c = { key = "UI_ZeD_Act_" .. tostring(pt) }; break end
      end
      if not c then
          local auto = AB.autoLabel(t)
          if auto ~= "WORKING" then c = { text = auto } end
      end
      if type(t) == "string" then AB._auto[t] = c end
  end
  if not c then return ZeD.tr("UI_ZeD_ActionBar_Working") end
  return c.key and ZeD.tr(c.key) or c.text
  ```
  and correct the comment at line 285.

### c22-S2 The PvP marker's words are worked out from scratch every frame on a server
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Belt.lua:1048 (before the dirty test at 1062), 2204-2214 (B.pvpWords); ServerTab.lua:107-124 (pvpState). main: ZeD_Belt.lua:1037, 2147; ServerTab.lua:107.
- Case: a client on a server with the safety system on, belt showing. Every frame per belt: pvpState makes 7 closures and 7 pcalls (getBoolean, getSafety, isEnabled, getToggle, getCooldown, the zone lookup, isToggleAllowed), one table, then a tr and a string join. With the safety system off it is one closure and one pcall. Single player returns at once. Nothing caches it; _drawPvp reads the table kept in B._pvpOf. Not felt (about 7 small Java calls a frame), but it is steady waste in the layout's key.
- Game check: one run on a hosted game: count calls to ZeD.ServerTab.pvpState over 60 frames with a wrapper; 60 with the belt up.
- Fix: in B.pvpWords keep the answer per player for 250 ms: `local c = B._pvpC and B._pvpC[pn]; if c and c.p == p and now - c.at < 250 then return c.w end`, then store { p = p, at = now, w = words } beside the B._pvpOf write.

### c22-S3 The zones card reads every zone and safehouse two or three times a frame while a zone is being added
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_AdminZones.lua:61-84 (Z.zones, Z.safes: a new list each call, no cache), 212-229 (P.addWhy), 334-360 (P.addBtn, addWhy at 357), 376-380 (tick), 524-528 (drawMap); the foot is built every frame at ZeD_TicketCards.lua:2489 (TC.renderCard), and K.padX calls P.addBtn again from D.dress (2655). main: the same.
- Case: an admin has Add a safe zone open on a server with 300 claims. Each frame: the foot's P.addBtn runs P.addWhy, which calls Z.titleTaken (Z.safes(): 300 tables, 1,800 Java calls), getPlayerFromUsername, and Z.overlapsSafe (Z.safes() again); tick calls Z.overlapsSafe once more; padX repeats addBtn on a pad. Three or more full reads a frame, about 900 tables and 5,400 Java calls. Only while a zone is being added, only for staff, and only heavy with many claims; non-PvP zones are few. drawMap reads both lists each frame the map draws with a zones card seen in the last 60 s.
- Game check: one run on a hosted game counts it (wrap ZeD.AdminZones._Z.safes with a counter while Add a safe zone is open: 3 or more a frame); the cost itself needs a server with hundreds of claims, not showable in one run.
- Fix: keep the two lists for READ_MS: `function Z.safes() if Z.qaSafes then return Z.qaSafes end; local now = getTimestampMs(); if Z._safes and now - Z._safesAt < READ_MS then return Z._safes end; ... Z._safes, Z._safesAt = out, now; return out end`, the same for Z.zones, and clear both after an add or a remove.

### c22-S5 The users list is read whole every second while a Users or Account card shows
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_AdminUsers.lua:57-68 (U.readOne: 12 safe() calls, each a closure and a pcall), 70-103 (U.read: the sort calls string.lower twice per comparison, then an 11-field signature per row), 106-117 (U.watch, from the cards' tick at 372 and 581), READ_MS = 1000 at line 40. main: the file is the same.
- Case: the list is every account in the server's whitelist table (ServerWorldDatabase's "SELECT ... FROM whitelist" has no filter), so on a public server it is everyone who ever registered, not who is on. With 2,000 accounts, once a second while a Users or Account card shows: 24,000 pcalls with closures, a sort of 2,000 rows (about 22,000 comparisons, 44,000 string.lower calls), 22,000 tostring calls and a join. Not measured; by count it is a hitch each second for the staff member with the card open, nothing for players. Small servers do not feel it. The card pages what it draws but reads all.
- Game check: not showable in one run (needs a server with a few thousand accounts; U.qaRows skips the read).
- Fix: in U.readOne one pcall around the whole row and `low = string.lower(user)` kept on the row; sort on a.low < b.low; and in U.watch read every 3,000 ms once #U.rows > 300.

### c23-S1 A notice's lines are cleaned, wrapped and measured again every frame while it shows
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Bubbles.lua:797-815 (B.noticeLines), :383-395 (B.wrap), :358-365 (B.textW);
  called at ZeD_MessagesWindow.lua:1226 inside ZeD_MessagesToasts:prerender; shared/ZeD/Scale.lua:590 (X.width, no store).
- Case: nothing keeps the result. For each toast on screen, each frame: a new two-entry table, B.clean on head and
  body (5 gsubs each), B.wrap (a new string and a pcall'd X.width for every word after the first on a line, one
  more per line), then one more X.width per line at :813, plus new `lines` and `items` tables. X.width runs
  X.faceFor (a scan for the script) and the game's MeasureStringX each time. A 25-word notice in 4 lines is about
  32 measures and about 30 new strings a frame, for the 6 s a notice lasts (ZeD_Messages.lua:32) or longer for the
  guide's bubble (up to 9 lines). Only while a notice is up, so waste, not a cost a player feels: S2, not S1.
- Game check: not showable by eye in one run. A count can show it: wrap ZeD.Text.width with a counter, call
  ZeD.Messages.notice with a 25-word text and read calls per frame.
- Fix: in ZeD_MessagesToasts:prerender keep it on the toast:
  `local key = tostring(t.head) .. "\1" .. body .. (ZeD.Text.fallback and "f" or "")`
  `if t._nlKey ~= key then t._nlKey = key; t._nl, t._nlW = Bb.noticeLines(t.head, body, t.long) end`
  `local lines, tw0 = t._nl, t._nlW` (the key drops the store when the words or the stand-in fonts change).

### c25-S1 The chat window rebuilds its tab list and tab words every frame it is drawn
  CONFIRMED  grade S2  lines: both
- Where: ZeD_Chat.lua:849-864 (prerender, every drawn frame the window is up and not rolled), :867-960 (`_drawBody`), :84-95 (`C.tabsShown`), :803-806 (the wrap key). Main: :871.
- Case: a pinned chat on a server draws for the whole session. Each drawn frame: one `C.tabsShown()` = 1 table, 3 closures, 3 pcalls and 3 calls into the game (the player's faction, safehouse and role; the first two walk the server's lists); for up to 5 tabs a `tr`, a `textCase` and two `MeasureStringX` each (:890-891, :900); new tables `words`, `_tabHits` and one rect per tab, `_sendRect`, `_inputRect`, `_linesRect` (about 10); and the wrap key built from 7 pieces with 3 `tostring` (:805). No cache anywhere on that path. Not a cost a player feels (S1 would overstate it), but steady garbage in a window that is always up, the kind the Dec 21 steady-frame pass took out of ZeD_Window.
- Game check: one run on a server with the chat pinned: wrap `ZeD.Chat.tabsShown` with a counter for 10 s; the count equals the frames drawn. No visible symptom.
- Fix: keep the tab list for a second (`if C._tabs and now - C._tabsAt < 1000 then return C._tabs end` in `C.tabsShown` when `p` is nil), keep each tab's cased word and width keyed on `ZeD.T` and the language, and fill `_tabHits` / the three rects in place instead of making new ones.

### c26-S1 The list menu works out its heading from the world again on every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextList.lua:414 (prerender), ContextMenuRegistry.lua:1375-1505
  (pickWorldObject), :1191-1199 (safeCall), :1511-1521 (getTargetDisplay). main: ContextList :414, the 25-square
  scan at ContextMenuRegistry.lua:1396.
- Case: the list look is the default. Right-click the ground or furniture (no character, no car on the square):
  the top level has a heading, so every frame runs pickWorldObject in full. Pass 1 and 1a: two or three safeCalls
  per clicked object. Pass 1b: every object and moving object on the 25 squares around the click goes through
  addObj: getName, getObjectName, getItem by safeCall (two pcalls and a new closure each), the game's
  getMoveableDisplayName in one more pcall and closure (sprite properties and Translator), a two-entry table, and
  a gsub plus lower per name; each square adds two safeCalls and a table. With about 3 objects a square that is
  about 75 objects, 600 to 700 pcalls, 350 closures, 100 tables and 300 short strings a frame, 40,000 pcalls a
  second at 60 fps, for as long as the menu is up; a floor with many dropped items within two squares multiplies
  it. No cache anywhere: the only callers in the mod are :170 and :414. When `headText` is set the answer is
  thrown away on the next line. An item menu's target is a table and costs three safeCalls a frame, which is
  nothing. Not timed, so S2 on the count; a timing on a cluttered floor may make it S1.
- Game check: one run. Right-click a floor square with items around, menu open, then in the console:
  `local R = ZeD.ContextMenu.Registry; local m = ZeD_ContextList._shown; local t = getTimestampMs();
  for i = 1, 1000 do R.getTargetDisplay(m._ctx.target, m._ctx.actions) end; print(getTimestampMs() - t)`.
  The number printed is the cost of one frame's call in microseconds. To show it runs each frame, wrap
  R.getTargetDisplay with a counter and read it after five seconds with the menu open.
- Fix: keep the answer, asked for only when missing:
  ```lua
  -- prerender, in place of :414
  if self._headName == nil then
      local n, t = ZeD.ContextMenu.Registry.getTargetDisplay(self._ctx.target, self._ctx.actions)
      self._headName, self._headTex = n or "", t
  end
  local name, tex = self._headName, self._headTex
  ```
  and `self._headName, self._headTex = nil, nil` at the top of open() and in refreshTree after the target is set
  (:339). That also covers a list that did not come through open().

### c27-S2 Every control gets two new tables and three new closures each frame, with the mouse as well as the pad
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Dashboard.lua:936-967 (_control, _element), 2410, 2428-2431. main: 911.
- Case: Counted: the 19 designs in DashPx.lua have 11 to 15 hits each (the Lite strip 5), plus the head unit's
  controls through `pending` (ZeD_Plate.lua:320-328). Per enabled control per frame: the hit table (939), the
  element table (956), three closures (961-963) and the "dash:" .. id string (957); the vol knob two more closures
  (976, 980). About 70 to 150 small objects a frame, 4,000 to 9,000 a second at 60 fps, for every driven second,
  mouse or pad. The handlers are called as fn(win, el) (Input/FocusManager.lua:1651, 1671, 1704), so shared
  functions reading the element work. Not a cost a player feels (short-lived garbage), but real waste on the HUD's
  most constant draw: S2.
- Game check: not showable in one run by eye; a count only (wrap ZeD_Dashboard._element with a counter for a second
  of driving).
- Fix: three functions at file level, `local function _elActivate(win, el) win:_fire(el.ctl, false) end`,
  `local function _elContext(win, el) if el.sec then win:_fire(el.ctl, true) end end`,
  `local function _elCancel(win) win:_release(); win:_unregister() end`, and in _element set `ctl = id, sec = secondary`
  with those three as the handlers. Leave the reader's optional "skip _element with no pad" out: _ring reads
  _elements every frame for the zone, and a pad picked up mid-drive would find none.

### c28-S2 The hair menu read still hands the scissors test to Java, once per style
  CONFIRMED  grade S2  lines: both
- Where: ZeD_HairBeard.lua:306-313 (forwarder), 314-340 (invStandIn: four names at 334-337), 370-396 (harvest). Game: client/XpSystem/ISUI/ISCharacterScreen.lua:422 (`containsTypeRecurse("Hairspray2")`) and 425 (`containsTagEvalRecurse(ItemTag.SCISSORS, predicateNotBroken)`). Stable line: the same four names (321-325).
- Case: a read of the hair menu with any ordinary cut on the list: line 425 runs once per ordinary style, the name is not in the stand-in, the forwarder hands it to the real ItemContainer, Java searches the inventory and bags and calls predicateNotBroken back in Lua for each item carrying the scissors tag. That is the Java to Lua call back the file's own notes say threw with the nine-mod set (lines 96-102, 300-305) and that the stand-in was written to avoid. The beard menu is covered (it uses containsEvalRecurse only, lines 497-515); the hair menu's commonest branch is not.
- Cost: one Java search per ordinary style per read; a read is every 30 frames on the stable line, and on 1.2 only when the read key changes or every fourth time (line 637-647). Small. The worth is finishing the stand-in, not speed.
- Game check: not showable in one run (the fault needs that mod set). The read above is the proof.
- Fix: add to the `inv` table at 333: `containsTagEvalRecurse = function(_, tag, test) for _, it in ipairs(all()) do if it:hasTag(tag) and (test == nil or test(it)) then return true end end return false end,` and `containsTypeRecurse = function(_, t) for _, it in ipairs(all()) do if it:getType() == t or it:getFullType() == t then return true end end return false end,`.

### c29-S1 The hint strip writes ZeD_hints.txt on every counted press for as long as "First hours" is on
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_HintStrip.lua:70-76 (H.used), :54-64 (saveUses); callers :393-399 (the onAPress, onXPress, onYPress, onBPress wraps), :413 (Interact key), :420 (right-click).
- Case: with the strip on First hours, H.used adds one and calls saveUses on every counted press, with no stop at USES = 3; H.taught at :209-216 does stop. Each write is a pairs walk, a sort and a whole-file open, write and close. Not per frame: one write per pad press of A, X, Y or B in the world while that button has a prompt, per Interact press on a door, window or car hint, and per right-click with a hint up, for as long as the mode stays on First hours. useKey falls back to the prompt's words when the game gave no function, so the file gains a line for each different prompt text and the counts never stop growing. The default mode is Always (Settings.lua:463), where nothing is written.
- Game check: one run on the keyboard. Set the strip to First hours, stand at a door, press the Interact key ten times; Zomboid/mod_storage/zed_ui/ZeD_hints.txt (42.23) shows a count of 10 on the door's line and its modified time moves at each press, though the hint left the strip after the third.
- Fix: in H.used, in place of :74: `local n = H.uses[k] or 0; if n >= USES then return end; H.uses[k] = n + 1`.

### c29-S2 Journal: the carried notebooks are rescanned every 30 asks, not every half second
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_JournalReaders.lua:198-226 (gather), :162-175 (scan); the asks at :675, :761, :895, :1052, :1065, :1271.
- Case: the rescan is every 30 asks, and the comment at :201-202 says so. On the Notebooks or Papers page there is one ask a frame (2 scans a second at 60 frames, 8 at 240 with the cap off). On the Journal page there are three asks a frame (J.intoShown :1271, J.drawLogInto :1065, logBook :1052), so a scan every 10 frames: 6 a second at 60, 24 a second at 240. Each scan walks every item in every bag (getModData, getCategory and instanceof on each, then a pcall pair and a sort for the reading matter). With a few hundred items that is a small regular bump, not a cost a player would name; with the cap off it is plain waste.
- Game check: one run would show it only with a timer around the Journal tab's draw and a full inventory (several hundred items), cap off; not worth a run of its own.
- Fix: time it: `local now = getTimestampMs(); if not force and s.carried and now - (s.scanAt or 0) < 500 then return s.carried end; s.scanAt = now` (s.frame can go).

### c30-S1 The pause window rebuilds its whole content every frame, the mod list included
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenu.lua:2651-2652 (prerender calls build), :2378 (MM.pauseInfo, :973), :2393 (MM.pauseMods, :917).
- Case: true as read: no keep anywhere, build runs once per drawn frame while the pause window shows. On the Mods page each frame makes one table per active mod and four Java calls per mod (list:get, getModInfoByID, getName, isAvailable): 300 mods is about 1,200 Java calls and 300 tables a frame. What weakens it: getModInfoByID is a hash lookup once a mod is known (ChooseGameInfo.getModDetails), the game is paused, and it only runs on the Mods page; the plain pause page costs about ten calls and three pcalls a frame. A cost that makes garbage on a still screen, not one a player would feel, hence S2.
- Game check: one run. Pause, open Mods, then in the console `local n=0; local f=ZeD.MainMenu.pauseMods; ZeD.MainMenu.pauseMods=function() n=n+1; return f() end; ZeD._pmN=function() return n end`; a second later ZeD._pmN() is about the frame rate.
- Fix: keep the list on the window: `if not self._modItems or self._modItemsN ~= MM.modCount() then self._modItems, self._modItemsN = MM.pauseMods(), MM.modCount() end; local items = self._modItems`, and clear self._modItems where the page opens (so a mod's error since the last look still shows).

### c30-S4 The description editor measures and writes the whole description several times a frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuDescEdit.lua:333 and :365 (heights), :418 (the picked block again), :476-477 (the preview: measure, then draw), :482-483 (codes view), :508 (#self:text()); BB.rich and runs at ZeD_WorkshopText.lua:217-270, BB.drawBlock :272.
- Case: nothing is kept. Each frame every block is split into words (one table per word in runs), each word measured (one Java call), once for the canvas height, once for the preview height and once more when it is on screen; then BB.write builds the whole text for the count. A description near the limit (about 1,300 words) is some 3,000 to 4,000 measures and as many small tables a frame. Felt as a slow editor on a long page, by the few who use it (the Mod Uploader's description editor at the main menu). No cost in play.
- Game check: one run at the main menu: Mod Uploader, open a description near 8,000 bytes in the editor and compare the frame rate readout with the editor open and closed.
- Fix: keep per block `b._h, b._hKey` keyed by text, kind, width and T.scale for the two height calls, and keep `self._text` cleared wherever blocks change (the same places that push undo).

### c31-S3 Workshop items: the rows are built twice a frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoinMore.lua:173 (prerender) and :277 (getStatusLine); the builder is :117-138.
- Case: both run every frame (the status line whenever nothing under the pointer has its own help). Each builds a table, a closure and a protected call with three engine reads per item. A modded server's list can be a few hundred items, so several hundred of each a frame while the window is up (only while a server's Workshop items install).
- Game check: not showable in one run without a server that asks for Workshop items.
- Fix: in prerender `self._rowCount = #rows`; getStatusLine uses `local n = self._rowCount or 0`.

### c32-S2 The list and its grouped view are built again twice a second while nothing changes
  CONFIRMED  grade S2 (S1 while a sort other than A to Z is on, see c32-B2)  lines: both (the kind view 1.2 only)
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:219 and 224 (ROWS_MS in the cache test); ZeD_MainMenuModsFolders.lua:127 (kindView) and 168 (folderView), both kept only while c.rows == rows. main: 179, 186 and Folders 125.
- Case: every 500 ms rows() returns a new table with nothing changed, so the grouped view is built again: for 1,500 mods a table and a "mrow:" string per mod, F.folderOf twice per mod, the counts, and the sort when one is on. dirty() (324) already drops the cache on every change the screen makes, and src, its length, Find, the tab, the sort and the kind count are in the key. On their own these rebuilds are a few thousand small steps twice a second; with K.sort they are the cost in c32-B2.
- Game check: one run, by Lua on the Mods screen: `local w = MM.root.modsWin; local a = w:rows()`, wait a second, `print(a == w:rows())` prints false with nothing touched.
- Fix: when the timed rebuild gives the same sequence keep the old table: after `out` is built, `if c and #c.out == #out then local same = true; for i = 1, #out do if c.out[i] ~= out[i] then same = false; break end end; if same then c.at = MM.now(); return c.out end end` (only when the key fields matched and only the time ran out).

### c32-S3 The Files tab does its per-file work for every file each frame, in sight or not
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsFiles.lua:273-295 (the loop), 300-382 (drawFileRow: 303-309 and 377-381 run for every file, the in-sight test is at 310). main: 158 and 289.
- Case: per file per frame, in sight or not: the "mfile:" string, fileState (F.isGameFile lowers and matches the path, P.offOf, fileRunsFrom), and a spec table with a new closure. A mod with 500 Lua files on its Files tab: 500 of each a frame, about 1,000 small tables and closures and 1,500 strings a frame for the garbage collector, for some 15 rows drawn. Only while that tab is open.
- Game check: one run. Pick a mod with several hundred Lua files, open its Files tab and compare the frame readout with the About tab.
- Fix: in the loop, when a row is more than one pane above or below the view and is not the focused or picked file, add only its height (rh is the same for every row) and skip drawFileRow.

### c32-S4 The Profiles page draws every line of its on and off lists each frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:2485-2494 (dotLine), 2507, 2511, 2516, 2520. main: 2353 and 2379.
- Case: on the Profiles page with "No mods" picked, diff.off is every mod that is on. dotLine wraps (a memo lookup) and calls drawText for each one, in sight or not; the stencil hides them but the Java draw call is still made. 600 mods on: 600 drawText a frame for about 25 lines seen. The load order list under it (2523 on) already draws only what is in sight.
- Game check: one run with a few hundred mods on. Profiles, pick "No mods", read the frame readout against a profile that changes nothing.
- Fix: in dotLine, when `cy > y + h or cy + MM.fontH(f2) + T.px(3) < y`, add one line's height and return without wrapping or drawing (names that wrap are rare; the height is then one line short while out of sight).

### c33-S1 The file picker works out the whole difference of the two copies every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:835-836, :881 (drawPickCompare, called from :747 each frame of the file picker); 42/media/lua/client/ZeD/ZeD_ModPicks.lua:213-253.
- Case: P.lines is cached, but each frame P.diffCount builds one bag over every line of one copy and walks the other, and P.excerpt builds two bags, two copies of them, two changed maps, two keep maps and two output lists: about 9 tables per frame, each up to the file's line count, so about 9 x 2,000 hash writes plus all of it as garbage for two 2,000-line files. Nothing caches it (no field on self or in P). Only while the file picker is open with a file chosen, at the main menu, so it is waste and frame spikes from garbage, not something met in play.
- Game check: showable in one run only with two mods on that ship the same Lua file (the ZeD picks page); open the picker on a long file and read the frame counter. Not measured here.
- Fix: keep `self._pickCmp = { path, loser, winner, fit, nDiff, ea, eb }`; recompute when path, e.loser, e.winner or fit differ; set it to nil in enterPicks, leavePicks and wherever P.reset or P.lines(..., true) is called.

### c34-S2 The installed 42.23 holds no "is not available to mods" refusal, yet ZeD treats 16 calls as refused by version
  CONFIRMED  grade S2  lines: both (cross-lot fact settled)
- Where: 42/media/lua/shared/ZeD/GameCompat.lua:36-50; ZeD_SaveAccess.lua:36-42, 107, 141; ZeD_GameCall.lua:46-48.
- Case: every class in the installed jar was unpacked and searched (23,708 classes, constant pools as bytes): "is not available to mods" 0, "not available to mods" 0, "to mods" 0, disallowModCallers 0, disallowedModFrame 0, AllowModCallers 0. The search works: "No calling mod found in stack" is found once (zombie/Lua/ModStorage). LuaManager still has getCallingModId, nearestModFrame and isModOnCallStack, but the only callers are ModStorage and getCallingModIdForLua. javap -c of LuaManager$GlobalObject shows getSaveInfo, getLastPlayedDate, getTextureFromSaveDir, deleteSave, renameSaveFile, setSavefilePlayer1, showFolderInDesktop, checkSaveFolderExists and getFullSaveDirectoryTable with no caller check at all; they now check the path (FileRoot.SAVES.resolve, which throws FileRoot$Refused: `"%s" is not a file or folder in %s`). So GameCompat.lua lines 36-50 describe the 42.23 release candidates, not the 42.23.0 players have: C.refuses still answers true for all 16 names by version alone, the direct calls are never tried, and every save read, delete, rename and player pick takes the Load screen and planted button route. C.isRefused's text can no longer appear.
- Game check: one run: from a mod file, each of the 16 names once under pcall, the result printed; expect none refused.
- Fix: drop `or (C.REFUSED_4223[name] == true and C.atLeast(42, 23))` from C.refuses (keep `_refused` and noteRefused, which learn a refusal on the first try), and let GC.needed follow `C.refuses("getSaveInfo")` instead of the version. Note for the builder: a path the new file root refuses throws a different text, which `direct` reports as not done and not refused.

### c34-S4 Load game's preview asks the game about every mod of the picked save each frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSaves.lua:855-868 (drawPreview).
- Case: each frame for the picked save: a pcall with a new closure, then per mod id list:get, getModInfoByID, isAvailable, getName, then table.concat. A save from a 300-mod collection: about 1,200 Java calls and a string of several thousand letters a frame while the Load window is open. Menu only.
- Game check: one run: Load game, FPS readout with a no-mod save picked against a save from a large collection.
- Fix: `if s.modsText == nil then ... s.modsText = modsText end` on the save row (readSaves builds new rows; chooseMods clears it with s.mapsAvailable).

### c34-S5 The button map page rebuilds everything each frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionsSub.lua:586-601 (drawPadFigure), 65-87 (findType, MM.padEditor), 159, 657, 100-120, 414-465.
- Case: each frame on the button map page: MM.padElements (three Java lists, a pcall per axis), measureLabel for every part up to three passes (wrapText, truncateText, textW, getText through gameLines), and MM.padEditor twice, each walking every options tab's children up to ten deep until the editor is found. A page few open.
- Game check: one run: Options, Controls, Button map, FPS readout against the Options front page.
- Fix: keep the editor per MainOptions instance; keep the labels until a binding, the glyph set, the scale or the language changes.

### c34-S6 The advanced sounds page reads the game's sound lists each frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionsSub.lua:765-789, 818, 844, 859-861.
- Case: each frame: every category (get, getTextOrNull) and every sound of the open category (get, getName, getTextOrNull, a row table), then a spec table and a closure per sound whether in view or not.
- Game check: one run: Options, the advanced sounds page, FPS readout on the largest category.
- Fix: read the categories once and the sounds per category, cleared in closeSub.

### c35-S4 Find in the server settings rebuilds every row's search text each frame
  CONFIRMED  grade S2  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:663-682` (`drawEdit`); the twin is `ZeD_MainMenuSandbox.lua:482-490`.
- Case: with text in Find, every frame, every row of every page (the server's INI options plus all sandbox options, some hundreds) gets two joins, `plainTip` (a `UI.plain` strip of the tooltip), `string.lower` and a find. `rowsFor` is cached per page; the search text is not. Menu only, and only while Find holds text.
- Game check: one run: open a server's settings, type a letter in Find, read the FPS readout against the same page with Find empty.
- Fix: keep the lowered text on the row the first time (`r._hay = r._hay or string.lower(...)`); the row tables already live in `self._rows`.

### c36-S2 The Messages window lays out every card on every draw
  CONFIRMED  grade S2  lines: both
- Where: ZeD_MessagesWindow.lua:317-406, 346-349, 424. Every card, line and button table is rebuilt per draw while the window is open, twice when the bar shows. "Over your head" holds up to 100 notes, so some 100 cards and several hundred small tables, doubled, per draw. Wraps are cached. Window open only.
- Fix: as the reader says: keep the layout while M.seq (bump() raises it on every add, read mark, count and answer), sel, scroll, asking and the ZeD.T table are the same; pressCard's own writes (it.read, it.done at the teleport, act and padRun branches) do not call bump(), so add that. If B1 is fixed by keys, this can wait.

### c37-S2 A read piece in the journal lays its words out and draws its whole page word by word every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PrintPage.lua:529-555 (P.words, nothing kept), :313-360 (P.draw); called each frame from ZeD_JournalReaders.lua:528 and :560 (renderPaperLook, called at :685 in the tab's draw).
- Case: a read piece's look open in the Journal. Each frame: P.draw paints every story word of the page with one drawTextZoomed and one MeasureStringX (:355-358) and wraps each small-print element again (:335, a table a line); P.words runs one gsub over the whole text, four pattern calls a line and, per headline, a scan of every page element with two gsub and a lower (:515-522), and makes a table a block. The game's pieces run to about 350 words (median about 50; Print_Text.json), so a full newspaper is about 700 Java calls for the thumbnail plus the text work, each frame, for a picture 220 px wide. P.page is cached (:277-309); these two are not.
- Game check: one run, as a timing only: Journal, Papers, open a read National Dispatch; compare the frame time with the look open and closed.
- Fix: keep P.words by `m.id` beside `cache` (:277): `local wcache = {}` and at :530 `local c = m and wcache[m.id]; if c then return c end`, store before the return (callers only read the blocks). For the thumbnail, keep each word's width on the line in `wrap` (`widths[#cur] = ww`) and add those in P.draw in place of MeasureStringX, or draw P.drawArt there if the words need not show at that size.

### c38-S1 Put things back: PB.incoming keeps every dragged or moved item for the whole session
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PutBack.lua:77-80 (added for any destination), 94-96 (removed only when the item is in the main inventory as a new run is made)
- Case: with the setting on, every drag or Move To marked _zedApart adds its item whatever the destination. An item dragged to a bag, crate or the floor is never in run.before, so its entry stays for the session and each new run walks the whole table with pairs. Not per frame (once per run made), so no felt cost; a table that only grows and holds Java items. Off when the setting is off (line 73).
- Game check: one run. Setting on, drag 50 items into a crate, then in the console count `for k in pairs(ZeD.PutBack.incoming)`: 50, and still 50 after any action.
- Fix: line 78 `if action.Type == "ISInventoryTransferAction" and action.item and action.destContainer == action.character:getInventory() then`.

### c38-S3 In-game sandbox: Find rebuilds every row's search text every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SandboxInGame.lua:587-603 (in prerender), tipText at 61-69
- Case: with any text in Find, every drawn frame goes through every option row of every page (a few hundred): three tostring, a join, tipText (two gsub, a line loop with two matches per line, table.concat, UI.plain), string.lower, find. About ten string passes and as many new strings per row per frame, nothing kept. Only in the pause menu's sandbox window, game paused, so a lower menu frame rate at worst, not felt in play.
- Game check: one run, frame readout on: open the in-game sandbox window, type one letter in Find, compare the frame time with Find empty.
- Fix: keep the haystack on the row (`r.hay = r.hay or string.lower(...)`), and keep the hit list until q changes (`if q ~= self._findQ then ... self._findRows = rows end`).

### c39-S1 ownerOfFn reads the whole mod list again on every call made without a list
  CONFIRMED  grade S2  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_StepAside.lua:190-203 (SA.ownerOfFn, `mods = mods or (readMods())` at :193), readMods at :141-160. The stable line has no ownerOfFn.
- Case: any call without a list, for any Lua function (the game's own too: fileOf gives a path, so the early return at :192 does not help), builds the whole list again: per mod on, getModInfoByID, getDir, getName, getId, each in a new closure under pcall, plus three string calls; then ownerOf walks the list. The per-file answers sit on the list that is then thrown away. Callers that ask each time: Overrides/ContextMenu.lua:408 (every right-click on a ZeD menu row, ZeD_ContextMenu.lua:938, and every Y on a row, :996), MechanicsTab.lua:187, Overrides/RadioWindow.lua:91 (only with True Music or HiFi on), StationAppliance.lua:222, BuildingTab.lua:647, ZeD_MainMenuOptionsSub.lua:1025, Overrides/Prompts.lua:215. One the reader did not list: ZeD_MainMenuModLooks.lua:42 asks once per control found on the character screen, again every second (READ_MS 1000 at :26). None is per frame, which is why this is S2 and not S1: about 4 Java calls and 4 closures per mod, per press (300 mods: about 1,200 calls and as many closures on one right-click). Cost in milliseconds not measured.
- Game check: one run with a big mod list: `local t = getTimestampMs(); for i = 1, 100 do ZeD.StepAside.ownerOfFn(ISContextMenu.onRightMouseUp) end; print(getTimestampMs() - t)` gives the cost of 100 asks.
- Fix: above ownerOfFn `local shared`; in it `if not mods then shared = shared or (readMods()); mods = shared end`; set `shared = nil` on OnGameStart and OnMainMenuEnter.

### c40-S1 Simple guide window lays out its whole list and topic on every drawn frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:1238 (prerender, `pcall(self.layout, self)` with no "nothing changed" check), layout 1070-1181, buildList 875-906 (called at 1100, again at 1104, 1107 and 1115 when their conditions hold), buildTopic 909-1068, twoWays 228-268 and zedWays 201-226
- Case: with the Simple guide open and nothing moving, every drawn frame (60 a second at the default) makes a new `g`, one row table for every section and shown topic (one to four times), and the whole topic again: `twoWays` (a pcall closure and Java list reads; on ZeD's keys page a loop over all of `keyBinding` with a pcall closure, `getCore():getKey` and `getTextOrNull` each), `paragraphs` (parseRich of the whole text), `wrapRuns` for every paragraph (a table a word, string joins and gsubs a line). The only thing kept is `W._rulesC`. With a Find text in, `matches` lowercases every topic's title and whole text on each buildList call: about 150 topics, one to four times a frame. Widths come from the cached ZeD.TM, so this is table and string churn, not text measuring. Not S1: the guide holds the game paused in single player (1750), so no game frame is lost; in multiplayer the world keeps running under it. Not measured (no run allowed).
- Game check: one run, with the frame readout on: open the Simple guide on a long topic (or ZeD's keys page) and compare the frame time with the guide closed; type a letter in Find and compare again. A Lua memory count before and after ten seconds shows the churn.
- Fix: after B1 is fixed by ids, keep the built topic on the window: `local key = tostring(self.sel) .. "|" .. cw .. "|" .. tostring(ZeD.T) .. "|" .. tostring(ZeD.Text.measureEpoch and ZeD.Text.measureEpoch()) .. "|" .. tostring(W.onPad(self.playerNum)) .. "|" .. spoilCount` and rebuild only when it changes; the same for the rows with (find, closed sections, list width, rowH), shifting y by the scroll. B2's fix alone removes the per-frame lowercasing.

### c40-S2 The book measures and wraps text while drawing, with the uncached text manager
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SurvivalGuideBook.lua:999-1100 (drawRulesPage: `textW` on every cell at 1050-1053, `wrapWords(wordsOf(...))` at 1024, 1033, 1065, 1083), 1754-1787 (drawIntroPage: four paragraphs wrapped at 1774, `textW` at 1783 and 1786), 1110-1137 (drawChecklist: seven items wrapped at 1116), 239-266 (drawLine: `run = run .. it.word` and `string.rep` for every line), called from drawPage 1789-1801 inside prerender 1835-1836 on every drawn frame. `textW` (119) goes to `realTM()` (111, Scale.lua:339), the game's own text manager with no cache. The file is the same on main.
- Case: the book open on a spread with a rules page: each frame measures rows x columns cells plus every word of the head, the notes and the last column (one Java `MeasureStringX` a word in `wrapWords`, 229), a few hundred calls for one table, to the same result as the frame before; the intro page measures every word of four paragraphs each frame; every flow page joins each of its lines' words into strings again in drawLine. The head of the file (21-23) says drawing only reads the layout, which holds for flow pages (their lines come from B.paginate), the copyright page (1442-1458, kept by measure epoch) and the house ad (1722-1739) only. Not S1: the book covers the screen and the game is paused under it in single player. Not measured.
- Game check: one run with the frame readout: open the book, turn to a topic with a rules table (or the introduction) and compare the frame time with a plain text spread.
- Fix: keep the result on the page table, as copyrightPage does: in drawRulesPage store `p._lay = { key = <u, w, measure epoch, spoiler shown>, ... column x, wrapped heads, wrapped last-column lines, note lines ... }` and only draw from it while the key holds; the same for the intro's lines and the checklist's rows (keyed on u and width); in `wrapWords` (or B.paginate) store each line's finished runs (string and x) so drawLine only draws.

### c41-S1 The trade regroups the whole main inventory four times a second
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Trade.lua:385-413 (Session:rebuild), :355-382 (addToGroup), :242-250 (TR.isHeld);
  ObjectCardTrade.lua:47-51 (def.refresh); ObjectCards.lua:70 (OC.REFRESH = 15) and :376-381.
- Case: while the trade card shows, def.refresh runs every 15 sixtieths, so four times a second (not every frame), and
  each run walks the whole main inventory. Per item that is not worn or held: 4 pcalls (addToGroup, and three inside
  isHeld, each with a new closure), about 10 calls into the game (isEquipped, isEquippedClothing, getID, isWorn,
  isFavorite, isHidden, the name, isItemType, hasTag) and isOffered's walk of up to 20. Then a table per group and a
  sort. With 200 loose items in the main inventory that is about 800 pcalls, 600 closures and 2,000 game calls in one
  frame, four times a second, all garbage. With the usual 20 to 60 items it is small. Only during a trade, so only in
  multiplayer. Nothing skips it: rebuild has no change test, and add and remove already call it themselves.
- Game check: one multiplayer run with a second player: 300 loose items in the main inventory, open a trade, watch the
  worst frames against the same scene with the card closed. Not measured here.
- Fix: in def.refresh, rebuild only on a change. Vanilla's own test is
  `getPlayerInventory(idx).inventoryPane.refreshContainerCount` (ISTradingUI.lua:103); ZeD only hides that page
  (setVisible(false), ZeD_CharacterWindow.lua:4514-4525), so the builder should first print the counter under ZeD to see
  it still moves. If it does not, key on what is cheap: items:size(), the worn list's size and the two hand items.

### c42-S1 The Lite clock rebuilds its whole layout every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Watch.lua:630-793 (ZeD_Watch:_plain), called every frame from prerender (869) while Lite is on and a watch is worn.
- Case: counted for the usual face (not folded, not setting): 3 tables (642 btns, 774 and 775 the two click areas), 2 closures (674 bigW, 689 place), about 15 short strings (the gsubs at 672 and 677, the day line built twice at 680 and 757, the temperature twice, the alarm line through ZeD.tr with an argument twice at 683 and 766) and 10 text measures (bigW three times; MeasureStringX at 679-681, 684, 758, 761, 767). _reading beside it is already kept on a key. Tens of microseconds and about 1,200 small objects a second at 60 frames: not felt in a frame, but steady garbage on the one HUD piece that is always up in Lite, and the plate watch was made allocation-free for that reason.
- Game check: one run: Lite on, a watch worn, standing still; the count of allocations is not visible on screen, only in a profile (not a picture check).
- Fix: as the reader says: keep the day line, the temperature text, the alarm line, the PM tail, their widths and the two click-area tables on self, rebuilt only when _reading refilled rd (have _reading return a second value, true, when it filled) or the tokens table changed; reuse one btns table; make bigW and place plain local functions that take self.

### c42-S2 Three closures and three type lookups a frame for the worn watch, one more for the small watch
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Watch.lua:123-131 (_defFor, line 124), called from prerender 847, from W.beltWatch 388 (itself called at 851 and from ZeD_Belt.lua:1044 in _layoutCached, main: 1033); W.miniState 449 (called at ZeD_Belt.lua:2713 each frame the small watch draws, and 2811 on hover).
- Case: a watch worn, belt mode: per frame three _defFor calls (847, 851 through beltWatch, the belt's layout through beltWatch), each one closure and one pcall, plus one closure in miniState: four closures and four pcalls a frame. An unknown watch adds one more closure per _defFor (126). Small (low S2, close to S3), but the fix is two lines and the file avoids closures on purpose elsewhere (_invoke).
- Game check: not a picture check.
- Fix: in _defFor: `if item == _dfItem then return _dfDef end` at the top and `_dfItem, _dfDef = item, def` before each return (two file locals; an item's full type does not change); at 449 `local ok24, v24 = pcall(_clock24)` (_clock24 is declared at 231, above).

### c42-S3 The description preview lays every block out twice a frame, and parse lower-cases the whole page once per block
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorkshopText.lua:217-241 (runs: one table per word), 244-269 (BB.rich), 272-393 (BB.drawBlock; 326 and 357 measure again inside the draw); callers each frame: ZeD_MainMenuDescEdit.lua:365 (bodyH of every block), 418 and 426 (the blocks drawn), 476-477 (the preview: every block measured, those in view drawn). Also each frame: `#self:text()` at 508 (BB.write of the whole page) and, in the codes view, 482.
- Case: the description editor open with a full page (about 1,300 words): every block is laid out at least twice a frame (365 and 476) and those in view three or four times, each layout one table and one MeasureStringX per word: some 3,000 to 5,000 tables and text measures a frame. Main menu, the editor screen only; a mod maker may see the menu's frame rate drop on a long page, no player in a game does. The parse part (string.lower of the whole page per block, line 174) runs only on open and on Back (73, 209), not per frame: that half is S3.
- Game check: one run with the FPS readout: main menu, Workshop, Edit description on a folder with a long page (the mod's own, about 7,900 characters); compare the readout with the editor open and closed.
- Fix: as the reader says: in BB.drawBlock, when p is nil, answer from the block: `local key = t .. "|" .. w; if b._hKey == key and b._hT == T then return b._h end` and store the three before each height return (or wrap: rename the body drawBlock0 and let BB.drawBlock do the keep for p == nil). Keep the editor's text and its count on a flag set where blocks change. In parse, `local low = string.lower(s)` once before the loop.

### c43-S1 drawWorldContainerStrip stands at 160 declared locals, 187 slots with its loops, of 200
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:3469-3961. main: 3437-3927.
- Case: QA's compile with the game's own Kahlua (hunt/run/k200/result_150.tsv) gives 187 declared locals for this
  function on both lines, the reader's number with the loop slots. It also answers his open question: with the debug
  flag on, 13 more declared locals break the load (ArrayIndexOutOfBounds, the Q260 failure); with it off the limit
  is locals in scope and 126 more fit. So no player without -debug is near it; a build or QA run with -debug is 13
  locals away. Nothing is wrong today.
- Game check: not showable (no fault yet).
- Fix: move the refresh block 3496-3658 into `local function refreshWorldContainers(win)` called from the strip.

### c43-S2 The reach check rebuilds the whole container list every frame of a drag over a rolled World window
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:4061-4068, reached each frame of a drag through
  Molecules.lua:1469 (drawGhost), InventoryRenderer.lua:4894-4925 (dragNoRoom), then WindowCurtain.lua:446-450 with
  6237, or InventoryRenderer.lua:4629. main: 4018, 6191, InventoryRenderer.lua:4345, 4592.
- Case: the chain holds as read; dragNoRoom's 250 ms keep (4939) comes after the lookup. One whole
  buildWorldContainers per frame (60 to 144 a second against the usual 2), but only while the dragged item is over the
  rolled side's tab with a container other than the Floor shown, or over the title bar of a rolled-up World window
  (which rolls down within about a tenth of a second under the pointer). Not timed.
- Game check: one run with a count: wrap ItemContainer-free, `local n = 0` around ZeD_WorldWindow.inReach, roll the
  World side under its rod, drag a row from the Character window and hold it over the rolled tab for two seconds: n
  rises by one a frame.
- Fix: keep the answer for 250 ms: `if win._reachInv == inv and getTimestampMs() - (win._reachAt or 0) < 250 then
  return win._reachOk end` at the top of inReach, and store the three fields before each return.

### c44-S1 Landings asked for "soon" do not run while paused, then replay oldest last
  CONFIRMED  grade S2  lines: both
- Where: Input/FocusManager.lua:2820-2847 (_focusSoonTick on Events.OnTick only), fed by :2781-2793 and _stepTab :1611
- Case: paused, mode "gamepad", pad on the Character window. LB tap: the paused tick settles it, _stepTab turns the tab
  and queues focusByIdSoon; no OnTick, so the landing waits and the mark does not follow the tab. Three taps queue
  three. On the first tick after the pause the loop (:2822, newest first) lands all three in one tick and the oldest
  lands last: the mark sits on the first tab stepped to while the third is open. Also A on a bag while paused
  (ZeD_CharacterWindow.lua:1565) never moves the focus into the list, and Focus.soonPending(w) stays true for the whole
  pause. No cost in speed; it is a small pad fault (grade C as a bug).
- Game check: one run: speed 0, `F.focusByIdSoon(w,"charTabBar",idA); F.focusByIdSoon(w,"charTabBar",idB)`, wait: focus
  does not move and F.soonPending(w) is true; speed 1: focus ends on idA.
- Fix: in the paused driver at :3376, `if ok and sp == 0 then _onTick(); _focusSoonTick() end`. That alone ends the
  backlog; leave the loop's order alone (a tab's own landing queued before _stepTab's relies on it today).

### c45-S1 The capacity bar keeps a record for every container ever shown, for the whole session
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/ContainerCapacityIndicator.lua:65 (S.last = {}), 103-105 (the only
  writes); host twin at 42/media/lua/client/ZeD/StripDecorators.lua:60-64 (win._stripDecorated[inv]).
- Case: with Container Capacity Indicator on, S.decorate runs for every strip button every frame and adds one record
  per ItemContainer that has a capacity. Nothing in v12/42 removes an entry (grep: the only other touches are
  ZeDUI/tools/qa/zedqa_capacity.lua:165, 186, 210). The key is the Java container, held strongly (the game's Lua has
  no weak keys, as AtmosphericLooting.lua:81 says), so each corpse, crate and car part ever shown stays in memory
  with its items until the game is quit. One small table and one pinned container each: it grows with the number of
  containers looked at, never with time alone. No throw, no wrong result. The same holds for win._stripDecorated,
  which every strip decorator feeds (this mod, Immersive Searching, Atmospheric Looting).
- Game check: one run, mod on. Loot view open, walk past ten or more containers or corpses, then in the Lua console:
  `local n=0 for _ in pairs(ZeD.ModSupport.ContainerCapacityIndicator.last) do n=n+1 end print(n)`. Walk away so they
  leave the strip and count again: the number never goes down.
- Fix: bound it as the sibling files do, in place (the QA script empties the same table in place):
  `local lastN = 0` above S.decorate, then at 103-104
  `if not rec then lastN = lastN + 1; if lastN > 256 then for k in pairs(S.last) do S.last[k] = nil end; lastN = 1 end; rec = {}; S.last[inv] = rec end`.
  Same count and reset for win._stripDecorated in StripDecorators.lua:60-64.

### c45-S2 Clear Skill Sheet's tag is worked out from scratch for every skill row on every frame
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/Clear_SkillSheet.lua:162-174 (X.tag), 72-79, 88-92, 99-125, 137-141;
  called from 42/media/lua/client/ZeD/SkillsTab.lua:747-756 (extrasTag) by drawRowTags at 785, from the row loop at
  1528 (inside `if vis`, so rows on screen only).
- Case: Clear Skill Sheet on, Skills tab open. For each row on screen, each frame: S.enabled (1 pcall), the boost
  (1 pcall, 1 new closure), hasTrait up to four times (1 pcall and 1 closure each: Fast Learner, Slow Learner,
  Pacifist, Crafty; one more for the parent when Crafty is held), the book (1 pcall, 1 closure). That is 7 pcalls
  and 6 new closures a row, each ending in a Java call; about 175 pcalls and 150 closures a frame with 25 rows.
  The reader's count is a little high on one point: a row with no boost and no book returns nil at line 166 before
  any string or table is made, so the format, the two gsubs, getTextOrNull and the answer table are paid only by
  the rows that show a tag. Nothing on the path keeps a result (no cache in X.tag, in extrasTag or in drawRowTags).
  A cost that is real but small: garbage, not a stall.
- Game check: one run, mod on, Skills tab open. In the Lua console wrap the tag with a counter:
  `local X=ZeD.ModSupport.Clear_SkillSheet.X; local f=X.tag; ZN=0; X.tag=function(...) ZN=ZN+1; return f(...) end`,
  wait ten seconds, `print(ZN)`: about rows on screen times frames drawn.
- Fix: keep the answer per perk for half a second in X.tag:
  `local tagC, tagChar = {}, nil` above it; at its top `if tagChar ~= char then tagC, tagChar = {}, char end;
  local now = getTimestampMs(); local c = tagC[perk]; if c and now - c.at < 500 then return c.tag or nil end`;
  before each return store `tagC[perk] = { at = now, tag = t or false }` (reuse c when it is there).

### c45-S3 Armor Makes Sense's rows are rebuilt every frame from the mod's data with no shape checks, and a throw there counts toward Safe mode
  CONFIRMED  grade S2  lines: both
The chain holds line by line; the trigger does not exist with the mod as it is today (2.0.4), and is narrower than
the entry says. No player can meet it now. Graded S2 because the fix is four lines and also ends a per-frame rebuild.
- Where: 42/media/lua/client/ZeD/ModSupport/ArmorMakesSense_Burden.lua:215-265 (B.rows), 479 (B.draw, each frame while
  the fold is open), 496 (B.h, only when the kept height does not fit the fold state); EquipmentTab.lua:83 and 94;
  ZeD_AddonAPI.lua:61-67; shared/ZeD/Tokens.lua:1512-1523; SafeMode.lua:75-81, 276-289, 301-309, 325-335, 339-356.
- Case, traced:
  1. What throws. Bare reads on list elements: pace.label (228), it.label / it.countText / it.value / it.tone
     (241-243), r.piece (253), r.label (255, 261). ipairs stops at nil, so nil never arrives. A string element does
     not throw (a string's index goes to the string table and gives nil; str() makes it ""). A table with other
     field names does not throw (blank rows). A list turned into a map gives no rows. Only a number or a boolean
     element throws: KahluaThread.tableget throws "attempted index ... of non-table" when the value is no table and
     has no __index, and writes the error and the Lua stack to console.txt before it throws (so one stack dump a
     frame, caught or not). CLASS[nil] is safe (KahluaTableImpl.rawget returns nil for a nil key).
  2. Today's mod. ArmorMakesSense_BurdenView.lua 208-215 builds paces as three tables; 400-423 builds items as
     tables; 513-521 channelOrder as tables; ArmorMakesSense_ArmorSet.lua 41, 61, 191-195 build worn, ready and
     missing as tables, and the mod's own match() (76, 83) reads piece.id bare, so a bad saved list breaks the mod's
     status() first, which ZeD's B.armor catches (172) and then shows no buttons. So with 2.0.4 nothing throws.
  3. If it did throw: EquipmentTab.extDraw (94) calls ZeD.API.call("equip section ams_burden draw", def.draw, ...);
     API.call's pcall fails (63) and it calls ZeD.logOnce("add-on equip section ams_burden draw", err) (65).
  4. logOnce with the same key: the print is once per key and message (1517-1522), but the count is every call:
     lines 1515-1516 call ZeD.Safe.fault(key, msg) before the seen check at 1518. So it counts every frame.
  5. What the watchdog counts (S.fault, 339-356): failing frames per place, the place being tostring(key) alone
     (the message is not part of it). A second call for the same place within 10 ms is dropped (352). stepStreak
     (301-309) starts the streak over after any pause longer than 250 ms, adds one hit, and answers true once the
     streak has 15 hits or more and has run 2,000 ms or more. Then S.trip(place, err) (353, 276-289): tripped for
     the session, every hook handed back, the note shown, the trip file written. There is also an overall streak
     that needs three different places (325-335, 354); not needed here.
  6. So: fold open on the Equip tab, a throw each frame, 2.0 seconds later the whole interface steps aside, as the
     entry says. It does not trip when the tab or the fold is shut within 2 seconds, or under 4 frames a second.
     The once-a-second logOnce at 317 ("ams burden build") can never trip: 1,000 ms is past the 250 ms pause.
  7. One correction to the entry's framing: this is the add-on point's stated rule, not a slip. ZeD_AddonAPI.lua
     45-47 says an add-on's error "is logged once (ZeD.logOnce, which also counts toward Safe mode)". The line the
     reader sets against it (ZeD_Dashboard.lua:2393, "never logOnce: a mod's data is no ZeD fault") is real, so the
     project has both habits. The wider change (a strike counter in API.call and TraitsTab.lua 70, 79, 90) is a
     design choice for the build session, not a bug fix.
  8. Speed half: B.rows makes about 15 to 25 small tables, their strings and up to three closures each frame, only
     while the Burden fold is open. Small.
- Game check: not showable with the real mod. Forced, in one run: Armor Makes Sense on, armor worn, Equip tab open,
  Burden fold open, then in the Lua console
  `local V=ArmorMakesSense.Core.BurdenView; local o=V.build; V.build=function(i) local v=o(i); v.items={1}; return v end`.
  Within about three seconds (one refresh, then two seconds of frames) the "stepped aside" note should come up
  naming "add-on equip section ams_burden draw", and console.txt fills with one stack a frame until then.
- Fix: build the rows where the mod is read, once a second and under pcall. In refresh(), after line 320:
  `local okR, rows = pcall(B.rows, s.v, s.armor, s.busy)`
  `if not okR and ZeD.logOnce then ZeD.logOnce("ams burden rows", rows) end`
  `s.rows = okR and rows or {}`
  then line 479 draws `s.rows or {}` and line 496 counts `#(s.rows or {})`. B.rows stays as it is for the sim.

### c46-S1 The playlist window rebuilds and sorts its song list every frame; with True Music that is the whole cassette table
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Playlist.lua:670, :336-339, :133-159, :187
- Case: every frame the window is up, prerender builds the song list again. With the mod's own styles that is one cached require and an empty or short table. With True Music and the TM style:
  `pairs(GlobalMusic)`, a tostring, a sub and a compare per entry, then a sort. 1,000 cassettes is about 3,000 calls and about 10,000 string compares per frame, a millisecond or
  more; only with packs that large would a player feel it (S1 then). One correction: string.lower per song runs only while Find has words (`f == "" or` stops it first).
- Game check: yes. Fill `GlobalMusic` with 2,000 "CassetteTest..." keys, open the playlists, pick TM, compare the frame time with Disco picked.
- Fix: keep `s.songsKept` with a key of `s.style .. ":" .. s.idx .. ":" .. (s.rev or 0) .. ":" .. s.find`, bump `s.rev` in PL.add, PL.remove, PL.clear and PL.reset, and have PL.left return the kept list while the key is the same.

### c46-S2 The Lifestyle folder keeps every picture it shows in memory and asks for a song every frame when none can play
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua:101-116, :163-181
- Case: (a) the pictures drawn are 0..49, 0..42, 0..39, 0..23: 157 files of 640x360, about 0.9 MB each once loaded, none of them ever let go. At B1's pace most of a theme is loaded in a minute.
  (b) with the game's music volume at 0, SoundManager.DoMusic returns at once (read in the jar: getOptionMusicVolume), so isPlayingMusic stays false and Home and Art build a list and call playMusic every frame.
  That call is cheap (it returns first thing), so (b) alone is S3; (a) is the reason to change it.
- Game check: (b) yes: music at 0, pointer on Home, `ZeD.ModSupport.LifestyleMenu.P.sound` changes every frame. (a) by watching the game's memory only.
- Fix: draw each theme's order once per session, cut to 24 (the mod's MAX_PHOTOS), and go round it; `if now >= (P.songAt or 0) then P.songAt = now + 1000 ... end` around the song retry.

### c47-S1 One-slot caches keyed on the last character empty themselves on every ask in split screen
  CONFIRMED  grade S2  lines: both (both files identical in main)
- Where: ModSupport/SkillRecoveryJournal.lua:85 and :92 (_cache, _cacheWho), :150-155 (_shown), :199-207 (_tr), :226-239
  (_total); ModSupport/MaskFilterIndicator.lua:116 and :159-161.
- Case: single player is fine (one character, every cache holds). Split screen, the mask: both belts draw every frame,
  ZeD_Belt.lua:1094 asks S.state(p1) then S.state(p2); `cache.p ~= p` is true on every ask, so read() runs twice a frame
  instead of twice a second. For a player in a mask that is the mod's listSpareFilters (mod MaskFilterIndicator.lua:97-109:
  every item of every container in reach) every frame; for one without, findWornMask over the worn items. The journal:
  only while both players have the Skills tab drawing; then `_cacheWho ~= char` wipes the table at each change of player,
  so each skill's four sums (under a pcall with a new closure) run once per player per frame instead of twice a second,
  and with no journal carried S.journal walks the bags once per player per frame. The reader's "several times a frame" is
  too much: inside one window's draw the asks are for one character and do hit the cache. A real cost in split screen
  only, not measured.
- Game check: not showable in one run (needs a second local player).
- Fix: key by player number: `local pn = char:getPlayerNum(); local c = _cache[pn]` (a table per player), and the same
  for _shown, _tr, _total; for the mask `cache[pn]` (or nothing, once B1's fix makes it first player only).

### c47-S2 Project Writing: the per-map store is a weak table, which Kahlua ignores, so it keeps every map panel
  CONFIRMED  grade S2  lines: 1.2 only
- Where: ModSupport/ProjectWriting.lua:43 (kept), :48 and :53 (standFor).
- Case: with Project Writing on, each paper map opened is a new map panel that is not shown again (MapsTabExt.lua:47 and
  :909 "a paper map's goes for good"; MapsTab.lua:2050 sets its _paperItem). standFor stores `kept[mp] = k` for it.
  The game's table class has no weak keys: se.krka.kahlua.j2se.KahluaTableImpl.setMetatable only stores the metatable
  (javap -c), and the project's own note says so (docs/reference/KAHLUA-JAVA-BACKEND.md:49; CookClock.lua:41 and
  ZeD_LootCard.lua:284 already work around it). So every such panel, its item and its stroke list stay for the session.
  Slow growth: one panel a map opened.
- Game check: not showable in a short run (kept is a local; nothing on screen changes).
- Fix: keep the record on the panel: in standFor `local k = mp._zedPW ... mp._zedPW = k`, and delete the `kept` table.
  The same `__mode = "k"` without a workaround is at ModSupport/TVRadio_ReInvented.lua:32, ModSupport/VehicleClaims.lua:40,
  RecipeIndex.lua:120 and :133, ZeD_RadioExtras.lua:52 and ZeD_Watch.lua:229 (other lots; not checked here).

### c47-S5 Loot Tracker: after the mod's map draw has failed, ZeD keeps calling it every frame
  CONFIRMED  grade S2  lines: both
- Where: ModSupport/LootTrackerB42.lua:91-107 (S.through), called each frame from drawMap (:196-198).
- Case: only the print is gated by S._errOnce (:102-105); the call at :99 is made again every frame after a failure, with
  no count. No failure is known today (the mod is on this PC and its wraps are as the file expects), so this bites only
  if the mod's map draw starts to throw on ZeD's map, for example after an update of the mod. If it does, each frame's
  failed call is also logged by the game with its stack (see the engine fact at the top), so the Maps tab would write to
  console.txt every frame. The neighbors stop after three (ProjectWriting.lua:41 and :59, FAILS = 3; S.drawMap returns once fails reaches it).
- Game check: not showable in one run with the mod as it is.
- Fix: `S._fails = (S._fails or 0) + 1` in the failure branch and `if (S._fails or 0) >= 3 then return nil end` at the
  top of S.through.

### c48-S1 TheCoroner: about 60 of the mod's methods are called every frame with no check that they exist
  CONFIRMED  grade S2  lines: both
- Where: TheCoroner.lua:1032-1049 (only X.layout is under pcall, at initialise), :1059-1075 (U:prerender and
  U:render call refreshTools, updatePress, updateDrag, updateScrollDrag, updateConcludeButton bare), :724-770
  (X.prerender: isRangeTooWide, and TCA_BodyRenderer.drawBody between setStencilRect and clearStencilRect at
  :741-745), :776-790 (X.render: drawLivorPatch, drawZones, drawPress), and the same shape in Y.wrap (:1731, :1757, :1764).
- Case: the missing guard is as described. I took every `ui:` and `self:` method name in the file (85) and looked
  for each in the mod's code on disk, still 1.0.11: all are defined there except 16 that are the game's own
  ISUIElement methods. So nothing throws today; the fault needs a mod update that renames one. Then the window
  would throw each frame with no way back to the mod's own (the fallback is decided once, at initialise).
- Game check: not showable in one run (needs a changed mod).
- Fix: in U:initialise, inside the same pcall as the layout, check a short list of the names the two draw paths
  need (`type(self[n]) == "function"`) and the tables TCA_BodyRenderer, TCA.Exam, TCA.Autopsy; a missing one sets
  self._zed = false, so the mod's own window shows. Optional second step: X.prerender and Y.prerender under pcall,
  on a throw clear the stencil, set _zed = false and log once.

### c48-S2 SPNCC's Looks rows run unguarded every frame from the Looks screen
  CONFIRMED  grade S2  lines: both
- Where: SPNCC.lua:1285-1336 (S.looksRows); caller ZeD_MainMenuLooks.lua:288 in v12 (main: :230), no pcall, from
  rowsNow, which the Looks screen calls each frame (:785).
- Case: the bare reads are there (:1292 muscleButton:isSelected, :1303 faceMenu:getSelectedOption, :1318-1320
  bodyDetailMenu.selectedOptions indexed). All exist in the mod's 42.19 (BodyDetailMenuPanel.lua:116, :348;
  ISButtonImage.lua:52; CharacterCustomisationPanel.lua:95, :105, :154, :169), so nothing throws today. A mod
  update that drops one would break ZeD's Looks page for a new character each frame, with the mod merely installed.
- Game check: not showable in one run (needs a changed mod).
- Fix: at the caller, `if spn then local n = #rows; local ok, err = pcall(spn.looksRows, v, rows, head); if not ok then for i = #rows, n + 1, -1 do rows[i] = nil end; ZeD.logOnce("spncc looks", err) end end`.

### c48-S3 TIYL journal book rebuilds each page's data every frame
  CONFIRMED  grade S2  lines: both
- Where: TIYL_JournalBook.lua:316 (drawLife -> J.lifeOf), :395 (drawMilestones -> J.milestonesOf), :564 and :568
  (feelingLines, injuryLines), :593 and :599 (prepareDiary, J.diaryOf); TIYL_Journal.lua:182-225, :231-262, :291 on.
- Case: each draw of the open page builds its data again: Life makes about 15 getText calls, the trait list and
  the whole timeline through fixedList; Milestones runs the mod's refreshMetrics and four pcalls for each
  definition; Diary formats every entry (two gsubs each). Only the Health figure's read is held to 500 ms
  (:515-518). The cost grows with a long life (timeline, diary). The game is paused under the book, so it is the
  book's own frame rate only. Not measured.
- Game check: one run would show it only with a frame timer on the open book and a long diary; nothing to see by eye.
- Fix: keep each page's table on the book with a 500 ms clock, as :515-518 does for Health, and drop it on a page
  change and after a diary save or delete.

### c48-S4 SPNCC tab: full option lists and three inventory scans every 30 frames, and layout every frame
  CONFIRMED  grade S2  lines: both
- Where: SPNCC.lua:139-169 (refresh: every 30 renders the mod's GetFacesForCharacter and
  GetBodyDetailsForCharacter, which build a new table per option with getTexture and getText, two sorts with
  tostring in the comparer, and up to three containsEvalRecurse scans of the whole inventory), :1005 (layout every
  frame), :132-137 (picksKey: table, sort, concat, from dirty, updatePreview and scrollKey each frame).
- Case: as described, only while the Appearance tab shows. It is a burst twice a second, the kind that shows as a
  long frame, not a steady cost. Not measured; small with the base mod, larger with add-on packs and a full pack.
- Game check: one run with the frame readout: Appearance tab open, a full inventory, watch for a long frame every
  half second. May be too small to see.
- Fix: build st.faces and st.dets once per open (and when st.unlocker or the sex changes); keep the 30-frame tick
  for the two tags and the razor only.

### c48-S5 TIYL jobs page: 25 list scans a frame
  CONFIRMED  grade S2  lines: both
- Where: TIYL_Jobs.lua:58-65 (findJob walks listboxProf.items with two Java calls per row), :259-264 (called for
  each of the 25 cells on every render of the newspaper page, plus a closure per cell).
- Case: 25 ids times the game's job list (about 25 rows, more with job mods), stopping early on a match: several
  hundred to over a thousand Java calls a frame. It is a character-creation page, never in play.
- Game check: not visible by eye; a frame timer on the newspaper page would show it.
- Fix: build `self._jobs = { [id] = item }` once when the page shows (where self.extra is read) and look up in it.

### c49-S1 This Is Your Life's trait form reads saved_builds.txt from disk every frame
  CONFIRMED  grade S2  lines: both
- Where: MS/TIYL_Traits.lua:440 (`#buildNames() == 0` in drawBand, from prerender 293), :59-64; the game's CharacterCreationProfession.lua:1511-1519; zombie.Lua.GameFile.lines() in the jar (File.exists, FileInputStream, BufferedReader, readLine; no kept result).
- Case: 1 file open and full read per frame, plus a table, a split per line and a sort, while the trait form shows with no question in the band. A small file from the system's cache, so not felt (S2, not S1), but it is disk work every frame on a menu page.
- Game check: one run with This Is Your Life on, at its trait form. Lua console: `local o = BCRC.readSaveFile; ZQ = 0; BCRC.readSaveFile = function() ZQ = ZQ + 1; return o() end`, then print ZQ a second later: it is about the frame rate.
- Fix: the reader's. `self.names = buildNames()` in onShow and at the end of saveBuild, removeBuild and loadBuild; line 440 reads `#(self.names or {}) == 0`, openBuilds (172) and loadBuild (160) read self.names.

### c49-S2 This Is Your Life's trait form builds every trait's row again each frame
  CONFIRMED  grade S2  lines: both
- Where: MS/TIYL_Traits.lua:297-335 (drawBoxes, from prerender 290), MS/TIYL_Screen.lua:317-336 (drawList), :252-258 (hoverHelp); ZD/ZeD_MainMenuSaves.lua:53 (plain: 4 gsubs).
- Case: per frame, for each trait with a cost (about 70): a row table and a closure, takenAt (a walk of the taken list), whyNot (isTraitEnabled, then isMutuallyExclusive per taken trait), 2 or 3 getDescription calls, 2 UI.plain (8 gsubs), then in drawList a spec table and an id string whether the row is in view or not. Roughly 560 gsubs, 400 or more Java calls and 200 tables a frame. A menu page, so no cost in play.
- Game check: one run, the same page: the FPS readout there against the page before it. No single call to count; a Lua counter on UI.plain would need a wrap of ZeD.MainMenu.ui.plain.
- Fix: the reader's. Keep the good, bad and chosen row lists on the page with a change counter bumped in toggle, clear, random, loadBuild and onShow; drawBoxes rebuilds only when the counter moved. hoverHelp: cut `self.kind .. ":"` off hot once, compare ids.

### c49-S4 Better Folders: a folder's name is asked of the mod for every row, every frame
  CONFIRMED  grade S2  lines: both
- Where: MS/VIF_DualRender_B42.lua:144-150 (G.label), 120-130, 78-98; ZD/ContainerGroups.lua:57-63, 77-85; the caller ZD/InventoryRenderer.lua:103-108 (catLabel; main 102), asked from :2371 (each category row drawn) and :3971 through :658 (each item row's category cell).
- Case: a key that is not a folder's stops at splitKey's prefix test (cheap). A folder's key costs about 12 calls a row a frame: 3 pcalls, a new closure (S.pane, line 81), a pattern match, tonumber, getSpecificPlayer twice, getPlayerNum, getInventory, the mod's getController. With 25 filed rows in view that is about 300 calls and 25 closures a frame for names that change only on a rename. Small beside the list's own drawing, so S2.
- Game check: one run with Better Folders on and a folder holding 20 things: a Lua counter around ZeD.ContainerGroups.label, read after a second.
- Fix: the reader's. `local names, namesGen = {}, -1` in the support file; G.label: `if namesGen ~= S.gen then names, namesGen = {}, S.gen end; local n = names[key]; if n == nil then ...read as now...; names[key] = n or false end; return n or nil`. Also empty it where S.pane makes a new pane (line 85).

### c49-S5 Traits As Skills tab: the details and the step boxes are built again each frame
  CONFIRMED  grade S2  lines: both
- Where: MS/traitsAsSkills.lua:652 (detailItems each frame from drawDetail), 496-522, 432-448 (it.steps), 964-972 (S.scrollKey).
- Case: true, with one correction: firstChange up and down walks at most 10 levels in all, not 20 (level + 1 to 10 and level - 1 to 0), so about 60 tables from changesAt, not 120. drawRow makes 11 tables per row in view (about 200 a frame). All short-lived garbage while this one tab is open. Note the tab's whole layout (224-271, a sort per category) is also built every frame, which is the larger share and not in the finding.
- Game check: not worth a run; no single number a player sees.
- Fix: step boxes only for the hovered row: drop it.steps in drawRow and work the ten boxes out at 808-814 from `sx + (L - 1) * (sw + sg)` (keep sx, sy, sw, sh, sg on the item). Keep detailItems on st keyed by r.id and a counter bumped each time refresh rebuilds rows (line 185).

### c50-S1 One throwing Escape taker, or a throwing prompt, takes Escape away from the pause menu
  CONFIRMED (as missing protection)  grade S2  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/Prompts.lua:155-157, :166-168
- Case: a throw in any taker leaves onKey before previousToggle(key), so that Escape press does nothing. I read all the takers registered in v12: each tests its window (nil, isReallyVisible) and closes it; none throws on its own today. A taker that throws would do so again on each press while its window stays up. A guard against a future fault, not a fault a player meets now.
- Game check: yes: `ZeD.EscapeTakers.qa = function() error("qa") end`, press Escape: no pause menu. Set it to nil after.
- Fix: `for _, take in pairs(ZeD.EscapeTakers) do local ok, took = pcall(take); if ok and took then return end; if not ok then ZeD.logOnce("Escape taker", took) end end`.

### c51-S1 Two failure lines have no pace: a standing error writes a log line every second or every command
  CONFIRMED  grade S2  lines: both
- Where: 42/media/lua/server/ZeD/ZeD_ServerAdmin.lua:1817-1823 (safeTick); 42/media/lua/server/ZeD/ZeD_ServerExtras.lua:388-391.
- Case: adminTick (line 1218-1234) sets T.at before the work, so a pass that throws every time throws once a second, and
  safeTick prints and calls Srv.action each time with no pace: 86,400 lines a day in the ZeD log file and console, and the
  server's own 400-line share of the ring is all "admin clock failed" after 400 s. The Extras listener writes one line for
  every vehicle.attachTrailer or startEngine command that throws; that listener is outside the general limit, so a client
  can send those as fast as it likes. No throw was found in either today (breakConstraint(boolean, boolean), shutOff,
  isStarting exist in 42.23), so this is a guard, not a live fault. Also: Srv.action in safeTick is outside the pcall, so if
  the thing failing is the admin table's own open(), the listener itself throws once a second.
- Game check: not showable in one run without breaking something on purpose.
- Fix: pace both as Lo.slip does, first line at once, on Srv so a reload keeps it:
  `if not ok and (not Srv.adminErrAt or getTimestamp() - Srv.adminErrAt >= 60) then Srv.adminErrAt = getTimestamp(); print(...); pcall(ZeD.Srv.action, "admin", Tk.SYS, "admin clock failed", nil, tostring(err)) end`
  and the same shape with Srv.exWatchErrAt in the Extras listener.

### p6-S2 First open of a long right-click menu is slower on stable
  CONFIRMED  grade S2  lines: stable only (fixed on 1.2)
- Where: main ContextMenuRegistry.lua:311-312 (`string.lower(pair[1])` for each of the 52 English group words, for every name not seen before) and :507-508 (every placeholder pattern tried on every such name).
- Case: a name is worked out once and then kept (nameKept, on both lines since 4e357134f), so this is only paid the first time a row's name is met: a first right-click with 1,200 new names makes up to 62,000 lowered strings on stable (52 for a name that matches no group word), none on 1.2. Same group, same icon on both lines (the whole-file diff shows only keywordsLow, the pattern's plain piece, 1.2's decorators and the car's given name).
- Carry: self-contained. The ef5b8e8ba hunks of this file (keywordsLow, patternForPlaceholderText's second result, the two loops) lean on nothing that is 1.2 only.
- Game check: not showable as a fault in one run; it is a few tens of ms on one first open of a very long menu.
- Fix: carry the ContextMenuRegistry.lua part of ef5b8e8ba to main, so both lines hold one form of Registry.categorize and resolveIconForName.

### c02-S3 AnimalsTab.lua's file body declares 169 of the 200 locals a function may have
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua, file level.
- Case: counted again: 169 names declared by `local` at column 0 in v12 (165 on main); the two file-level `if` blocks add none. The limit is 200 (knowledge bank Q260). 31 names of room; nothing wrong today.
- Game check: not showable in one run (nothing fails today).
- Fix: none now; before adding helpers, fold constant groups (row sizes, label maps) into one table.

### c02-S5 The automatic zone name loops with no end if the name has no number
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:579-583 (startZoneCreate), :839-845 (resetRename).
- Case: both loops end only when the numbered name is free. All 28 translation files in v12 carry UI_ZeD_Animals_ZoneAutoName with %1 (counted: 28 with, 0 without), so the loop ends today. It would hang only if the text came back without the number (a broken or overriding translation). A guard, not a live fault.
- Game check: not showable in one run (needs a broken translation).
- Fix: `while num < 1000 and DesignationZoneAnimal.getZoneByName(...) do` in the first, `if num >= 1000 then break end` in the second.

### c02-S6 A pop-out's close box is never drawn under 4 frames a second
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/AtomExtensions.lua:603-607 (popCloseDraw).
- Case: when every frame is more than 250 ms after the last, line 604 sets the count to 0 each frame, line 606 makes it 1, line 607 returns before the draw: the close box never shows, though its rect still answers a press. Only under 4 frames a second, so a stress run only.
- Game check: one run only in a hellscape stress save running under 4 frames a second with a pop-out open; otherwise not showable.
- Fix: once the count has reached 3 for this opening keep a flag (`panel._popCloseShown = true`) and reset count and flag only on a gap over 250 ms that is also more than two frames (or reset from the pop-out's own open call).

### c03-S2 A button spec without an id draws as focused and stops the band's controller stops from updating
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ContainerControls.lua:681-691 (addProviderSpecs), 1105 (layRow, `key = s.id`), 1234 (`focused = (fkey == r.key)`), 1511 (syncFocus); main 685, 1192, 1469.
- Case: a provider spec with no id. `fkey` is nil whenever the controller is not in the band, so nil == nil draws the button focused; syncFocus throws on `h.key .. "@"` every frame (caught by the pcall at ZeD_CharacterWindow.lua:6956, logged once) and the band's stops are never built. Nothing in the mod does this: both providers in the mod give ids (ImmersiveSearching.lua:334 "is:all", KADropnLoot.lua:169 and 173), as do the game-button and gate specs. Only an outside add-on that leaves the id out reaches it.
- Game check: one run, by Lua: `ZeD.ContainerControls.addProvider("t", function() return { { label = "X", enabled = true, run = function() end } } end)`; the X button shows the focus mark with the mouse, and the log has one "ContainerControls focus" line.
- Fix: in addProviderSpecs, `if spec.id == nil then spec.id = tostring(p.id) .. ":" .. i end` (with `for i, spec in ipairs(got)`); in drawStrip, `local focused = fkey ~= nil and fkey == r.key`.

### c03-S4 A balloon on screen builds its content signature (a table and a joined string) once or twice a frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/Balloon.lua:203-219 (sigOf), 257 (B.layout), 747 (B.draw when no key is passed).
- Case: true as written, once or twice a frame, only while a balloon is on screen: a table of 3 to 15 parts and a join. The reader's cache by content table is not safe as given: several callers change a content table in place (the layout would go stale).
- Game check: not showable in one run.
- Fix: none worth making. At most pass `opts.key` from the callers that have one, so B.draw skips its own sigOf.

### c03-S5 The hint layer joins four field names every frame for as long as its window is open
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/Atoms.lua:1668 (inside `layer.render`), 1689-1690; main 1621.
- Case: four joins a frame for each hint layer. There are two layers (ZeD_CharacterWindow.lua:6514, ZeD_WorldWindow.lua:5323), so 8 short strings a frame while both windows are open.
- Game check: not showable in one run.
- Fix: move the line above `layer.render = function(self)` (and add `local cf = field .. "C"`). One line, no risk; fold it in if Atoms.lua is open for S1.

### c03-S6 The character side's "shown" table is filled but never pruned
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ContainerGates.lua:174-179 (G.seen stamps both sides), 161-169 (only shownList prunes), one caller: ModSupport/LootTrackerB42.lua:129, the world side. The file is the same in main.
- Case: with Loot Tracker on (LootTrackerB42.lua:56 returns without it), `_shown.char` gets one key per container ever drawn on your side (the main inventory and each bag) and is never pruned. A handful of keys a session.
- Game check: not showable in one run.
- Fix: `function G.trackShown(side)` making only that side's table (`G._shown = G._shown or {}; G._shown[side or "world"] = G._shown[side or "world"] or {}`), and LootTrackerB42.lua:168 passing "world".

### c06-S2 The belt rows rebuild their words, measures and zone tables every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/EquipmentTab.lua:1352-1441 (_drawBeltRows), :2024 (a new beltZones list); 42/media/lua/client/ZeD/EquipDoll.lua D.draw (closures, belt zones). main: the same (zone tables made at 1403).
- Case: the work is there every frame the Equip tab draws: per belt slot one "belt:n" string, one or two ZeD.tr lookups, one buttonW measure, the joined second line (only for rows in view) and two new tables (:1437-1438), plus the list itself. The out-of-view test (:1367) does come after the string, the verb and the measure. Count: a character has about 2 to 6 belt slots, so roughly 10 small tables and 10 to 15 short strings a frame, and only while the Equip tab is open in the List view. No scan, no sort, no engine call beyond one text measure a slot. Not a cost a player feels; worth doing only if the builder is in the function anyway.
- Game check: not showable in one run as something seen (a count of garbage only).
- Fix: keep `fid` and the joined `sub` on the kept slot in `_beltSlots` (it already keeps `s.from`), and refill `win._equipBeltZones[n]` and its `btn` in place as the slot zones do.

### c06-S3 An add-on section costs several new strings a frame for log labels that are almost never used
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/EquipmentTab.lua:56, 62, 71, 83, 94, 103, 112, 116, 124, 131, 140; ZeD_AddonAPI.lua:58-64. main has the same ten call sites.
- Case: `ZeD.API.call(where, fn, ...)` reads `where` only after a failed pcall (`if ok then return a, b end` first), yet each caller builds `"equip section " .. def.id .. " draw"` before the call. With no section registered the loops do nothing. The only one in the tree is ArmorMakesSense_Burden.lua:559, so this is about ten two-part strings a frame per section, with that mod on and the Equip tab open. Too small to feel.
- Game check: not showable in one run.
- Fix: in addSection make the labels once (`def._lbl = { draw = "equip section " .. id .. " draw", ... }`) and pass `def._lbl.draw`.

### c06-S4 DrawTape's put-back of a stand-in sits after two early returns
  CONFIRMED  grade S3  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/DrawTape.lua:352 and 358 (the two early returns in DT.sheet) against 359-360 (the put-backs). The file is not in main.
- Case: the order is as the reader says, and REC and OUT do keep every call they pass on (`keep`, `wkeep`), so a panel left on a stand-in grows a list. But the way in is narrow: it needs a part to throw half way and then, on the very next call for that panel, `DT.off` (QA's switch, false for players) or a hook on that panel's drawText that was not there the frame before. Any `DT.start` or `DT.wholeStart` on any panel also puts it back (`if _panel then DT.cancel() end`, :235, :268-269), and HealthTab.lua:2553 puts its own panel back. No player path found that reaches it; the move costs nothing.
- Game check: not showable in one run.
- Fix: move lines 359-360 above line 352 (both are safe with a nil key: they only read `owner.javaObject`).

### c07-S3 One bad place in any mod's flyer table makes the visit check throw once a second for good
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/FlyerMap.lua:52-69 (placeRects), from checkVisits :74-90, from OnPlayerUpdate :91-93 with no pcall
- Case: a place row without `x2` or `y2` (or a row that is not a table) throws at `r.x2 + 1`; `_lastCheck` is set before the walk (:78) and `_rects` only after it (:67), so it throws again every second and no visit is ever marked. The 135 pieces of the game have all four numbers and no mod with a short row is known, so nothing triggers it today. Graded S3 for that reason; the guard is one line if the builder is in the file anyway.
- Game check: not showable in a plain run (the rectangle list is built once per definitions table, so a bad row has to be in `PrintMediaDefinitions.MiscDetails` before the game starts: a test mod file).
- Fix: `if type(r) == "table" and type(r.x1) == "number" and type(r.x2) == "number" and type(r.y1) == "number" and type(r.y2) == "number" then ... end` around the five writes.

### c07-S5 The fishing tab and the trophy wall build everything again each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/FishingTab.lua:911-930 (FT.render: FT.snap :143, FT.build, measure), :975; FishingWall.lua:390-392 (recordBand twice), :306-310 (Log.wall and Log.species inside it)
- Case: as the reader says: a new snapshot table, row list and band tables each frame, and the record band run twice a frame (measure, then draw). The bag walks and the water scan behind them are on half-second timers. Only while the Fishing tab or the wall shows. The reader asks for no change and that is right.
- Game check: not worth a run.
- Fix: none for 1.2.

### c08-S1 A provider's huge row or y number freezes the game inside shape(), where the pcall cannot help
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/GridLayout.lua:186-192 (whole: a floor and a lower bound, no upper), :486 (fixedRows), :498 and :505 (c.w, c.h, c.y), :369-375 (mark loops h * w), :538-542 (the empties loop to rows * cols - 1).
- Case: a provider answers `{ flat = true, fixed = true, rows = 1e9 }` with no `squares`: `for i = 0, last` runs cols * 1e9 times filling L.empties, inside the pcall at :654, which cannot end a loop. A cell with `h = 1e9` hangs in mark the same way. Only a faulty add-on can do it; Multi-Slot is the one provider (its source was not at hand to read; the comment at :533-535 says it sends `squares`, which caps the loop). Not a cost a player meets today.
- Game check: do not run it (it freezes the game). Reading :538-542 is enough.
- Fix: cap in shape(): `L.fixedRows = whole(res.rows, 1); if L.fixedRows and L.fixedRows > 512 then L.fixedRows = 512 end`, and `math.min(..., 512)` on a given y and 16 on c.w / c.h (parseMask's own cap).

### c08-S3 Health tab: three "measured once" caches build their key string every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/HealthTab.lua:2163-2164 (natKey), :2320-2322 (sig, two table.concat), :2358-2363 (sig table and concat), :2653-2657 and :2785-2789 (injuryRowLayout returns a new table, :227-240; condTags measured in the measure pass, the layout pass and the draw). main: :2126, :2273, :2311.
- Case: each frame the tab really draws, three key strings are built (3 tables, 4 concats, 1 ZeD.tr, 1 exerciseLabel) and, with N injury rows, 2N + 2 small tables and three condTags passes. On 1.2 the tab at rest plays its tape back (:2529), so this runs only while the pointer or pad is on it; on main it runs every frame the tab shows. A handful of small strings and tables per frame: garbage, not a felt cost.
- Game check: not showable in one run as a felt cost (a count of table.concat calls per frame would show 4).
- Fix: compare the fields one by one instead of a string (as InventoryFilter's layout does), or leave it.

### c08-S4 Identity tab works its whole layout out every frame it is open (no rest tape here)
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/IdentityTab.lua:1018-1063 (tallMetrics), called at :1067 (measureTallH, from measureZoneA :1676 / :1729), and at :1232 (through measureTallH) and :1233 in renderLicenseTall; :976-985 (labelNeed builds its key string per call). main: :983, :1032, :1197-1198, :1636.
- Case: narrow license, not Simple, photo not expanded: tallMetrics runs 3 times a frame, each about 10 MeasureStringX, 11 ZeD.tr and 2 freeW, refilling one shared table (no garbage from it). About 30 text measures a frame while the tab is open; the Identity tab has no rest tape. Small.
- Game check: not showable in one run as a felt cost.
- Fix: keep the answer on `data` keyed by width, scale, font and permit (as simpleRows does at :1332), or at least call tallMetrics once in renderLicenseTall and pass m.bodyH on.

### c09-S1 The list model's check builds strings and a closure every frame, in every column, even while the list is played back
  CONFIRMED  grade S3  lines: both
- Where: InventoryRenderer.lua:2563-2570 (foldKey), :2882-2897 (itemModel, called at 3431 ahead of listTaped at
  3548). main: foldKey 2509, itemModel 2807-2822.
- Case: true as written: once a frame per column, two fold strings (one growing string per folded category or
  open stack, none when nothing is folded or open), one joined string and one pcall closure for the player's own
  list. With ten stacks open that is roughly a dozen short strings a frame. No measured cost; next to a frame's
  row drawing it is noise. The proposed remedy (a number bumped wherever a fold or stack toggles) has more to get
  wrong than it saves: a toggle site missed means a stale list.
- Game check: not showable in one run (nothing a player sees).
- Fix: none advised. If touched at all, only the safe half: keep the worn setting and count as two fields
  instead of the joined string at 2895.

### c09-S2 The pad's footer prompts work the row out again every frame
  CONFIRMED  grade S3  lines: both
- Where: InventoryRenderer.lua:726-734 (markCountOf), :814-817, :830-846, :850-882, :1074-1078; asked from
  Organisms.lua:1010 by the footer each frame. main: 727, 809-867.
- Case: true as written, only in controller mode with the pad on an item row: per frame up to three markCountOf
  (a table and a closure each), padQuickWord twice (two to five pcall closures and a getText each), one more
  closure in padOwnBags. About twenty small allocations a frame, beside the footer's own prompt tables built the
  same frame (Organisms.lua:998-1031). Keeping the words on the stop at focus time would show stale words when
  the thing changes under the pad (a bottle emptied, a mark set), so the remedy costs more than the waste.
- Game check: not showable in one run.
- Fix: none advised.

### c09-S4 The cooking poll builds tables every tick with no card open
  CONFIRMED  grade S3  lines: both
- Where: ItemActionHooks.lua:307-317 (_cardedItems), :326-371 (_pollCooking), run from the tick wrapper at :378.
- Case: true as written: every tick, two empty tables and eight getWindow calls with no card open, five closures
  and a desc table more while a carded food is on the heat. 120 small tables a second at 60 ticks; not a cost a
  player meets.
- Game check: not showable in one run.
- Fix: optional, two lines: make `out` and `seen` file-level tables wiped at the start of each poll, or return
  early when no window has a `_drawerItem` and `_cookTracked` is empty.

### c10-S2 The care verbs re-derive the item's kind every frame though the model already holds it
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ItemCardOrganism.lua:1348-1358 (careVerbs), :553-580 (maintenanceVerbsForItem), :1396 (drawCareNeeds), called from renderBody :1620; sideW :46-55 called at :201 and :254. main: careVerbs call at :1612, :1388.
- Case: per frame per card shown: categoryOf (6 to 8 pcall getters), for a garment 2 more getters and up to 4 small tables; categoryOf again at :1396 when a verb is folded away; and per zone row 4 ZeD.tr, 4 MeasureStringX and a table (sideW). A jacket with 10 zone rows at 60 frames a second is about 2,400 text measures and 1,000 pcalls a second, a few milliseconds a second in all. Real, not felt. The "card gen" / "card section" strings (ItemCard.lua:68, :95) are only built when an add-on has registered one.
- Game check: not showable in one run by eye.
- Fix: if taken at all: `careVerbs(self, item, model.cat)` handed on to maintenanceVerbsForItem and drawCareNeeds, and sideW kept per font and ZeD._trGen.

### c11-S3 A Survey restyle that fails is tried again every frame, silently
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MapsSurvey.lua:246-250 (M.watch), :195 (the key set only at restyle's end);
  called each frame from MapsTab.lua:1395.
- Case: if M.restyle throws before :195, mp._zedSurveyKey stays unset and M.watch runs the whole restyle again
  under pcall every frame with no word in the log. The logic holds, but I found no way to make restyle throw in the
  base game: every layer lookup is nil-guarded (refill :136, :165, :174, :187), indexOfLayer's -1 is tested (:215),
  and the clear calls exist on every layer kind (the note at :126-129). It needs a map mod that replaces "forest"
  with a layer of another kind (no getTextureStops) or a lake layer that cannot be made. The pencil style never
  reaches it (style "pencil", :247).
- Game check: not showable in one run without such a mod (a test could stub M.lakes to throw and count calls).
- Fix: in M.watch: `local key = base .. (cb and ":cb" or ""); if mp._zedSurveyKey ~= key and mp._zedSurveyTried ~= key then mp._zedSurveyTried = key; local ok, err = pcall(M.restyle, mp); if not ok and ZeD.Safe and ZeD.Safe.fault then ZeD.Safe.fault("survey colours", err) end end`.
  Cheap, but not needed for a release.

### c12-S2 The extension plumbing does the same work several times a frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MapsTabExt.lua:82-87, :190-203; MapsTab.lua:1850, :1868, :1871; MapsTabKey.lua:41-66,
  :229 and :236; MapsSurvey.lua:633-665.
- Case: all three parts are as written, with one correction: bandButtons runs twice a frame in the usual game, not
  three times. The call at MapsTab.lua:1850 is the last term of an `or` and is skipped while a Paper style exists
  (hasPaper, :471), which it does on the game's own map. Counts while the Maps tab shows: 2 button(win) rounds; one
  2-slot table per hook call of an extension without `paper` (call() returns before onPaper when the hook is missing,
  so it is a few tens a frame, not ten per extension); with the key open on Survey, 2 runs of surveyBody, each 17 to 27
  small tables and as many ZeD.tr lookups. All of it is short-lived garbage of a few kilobytes a frame, only on this tab.
  Nothing a player would feel.
- Game check: not showable in one run (below what the frame readout resolves).
- Fix: only if the file is open anyway: E.onPaper as two plain tests (`local function paperWin(o) ... end; return paperWin(a) or paperWin(b)`).

### c12-S4 A stash map whose LootMaps.Init throws would throw on every frame and leave the map's clip on
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:1128-1138 (`f(self._boundsUI)` bare, bounds stored only after), called
  from renderStashMaps (:1156) between setStencilRect (:1409) and clearStencilRect (:1424).
- Case: as written, and nothing in ZeD catches it. But it is the game's own function line for line
  (ISWorldMap.lua:636-660) with the same stand-in, so a stash map whose Init throws here throws every frame on the game's
  map too: the map mod is already broken without ZeD. ZeD's own share is the clip left on, and the engine clears its
  stencil count at the start of every UI draw (UIManager.render writes UIElement.stencilLevel = 0), so the harm is that
  frame's later drawing, not a stuck screen. Needs a broken map mod and a character who has read that stash map.
- Game check: not showable in one run without a broken map mod. By Lua: `LootMaps.Init["X"] = function() error("qa") end`
  and a read stash named X would show it, but StashSystem's read list cannot be set from Lua simply.
- Fix: if wanted, three lines: `local ok = pcall(f, self._boundsUI)`, read the four bounds only when ok, store either way.

### c12-S5 A world map that cannot be built is tried again every second without end
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:2026, :2045-2067 (main :1988).
- Case: as written: after a failure the build is tried again each second while the tab shows, and each try runs
  ZeD_WorldMap:new, initialise and instantiate (UIWorldMap.new) before it can fail. The failed map is never added to the
  panel (addChild at :2053 comes after), so nothing of ZeD's holds it. It needs a lasting failure in the game's map
  calls, which no known mod causes, and the retry was itself a QA fix (B13). No case found where it runs in a normal game.
- Game check: not showable in one run.
- Fix: none needed now; if touched, double the wait after each failure up to 30 s.

### c13-S3 Every part card reads all items in reach every 700 ms, for verbs that do not use them
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MechanicsTab.lua:889 (needsCompute) and :553-561 (itemsFor); main: :858.
- Case: true as read: itemsFor is asked for every verb and `items` is used only by install and uninstall (:896, :917). But almost every part with an item type carries install or uninstall among its verbs (verbsFor :656 and :668), and those need the items anyway, so the walk would be saved only on the few cards with neither (the engine, a lightbar). The walk is already held for 700 ms, which is less than the game's own window does (it asks VehicleUtils.getItems for each tooltip).
- Game check: not showable in one run.
- Fix: none needed; if touched, `local items = (verb == "install" or verb == "uninstall") and itemsFor(s, chr) or nil` at :889.

### c13-S4 Feed search hands a Lua test to the game's inventory search, every 700 ms while an animal's card is open
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/MechTrailer.lua:263-268 (feedFoods), held for 700 ms by carried (:294-301, ITEMS_TTL_MS :57), asked from the animal's card at :1225.
- Case: the code is as read, and note Q275 (PZAPI-KNOWLEDGE-BANK.md:1942) does give the rule. Against it: the search is under a pcall that turns a failure into an empty feed list; the trap was seen once, with nine particular mods; the game's own animal menu makes the same call; six other ZeD files do too (AnimalsQuick.lua:199, FishingLog.lua:98, ObjectCardFluid.lua:126, ObjectCardPower.lua:527, ObjectCardTrough.lua:201 and :214). The card cannot stay open today at all (c13-B1). Not a fault a player meets; a rule to apply to all seven places at once or to none.
- Game check: not showable in one run (needs the mod set of Q275).
- Fix: none for this file alone; if the rule is applied, one shared Lua walk of the inventory used by all seven places.

### c14-S2 The one list's round box draws about 125 one-pixel rects with sine and cosine every frame
  CONFIRMED  grade S3  lines: both (file identical in main)
- Where: 42/media/lua/client/ZeD/NearbyLoot.lua:242-260 (N.drawRings), from ZeD_WorldWindow.lua:3716.
- Case: only while Nearby loot is One list and the strip draws. Per frame: one closure, s = stripH - 1 - 12 units;
  ring 1 is ceil(2 pi (s/2) / k) dots, ring 2 ceil(2 pi (s/3.4) / k): about 76 + 45 at a 24-unit s, the same at every
  scale. So about 122 drawRect and 244 sin or cos calls a frame. Real, but small beside a window that draws thousands
  of rects; nothing measured says a player feels it.
- Game check: one run with a counter: wrap the strip panel's drawRect for one frame with One list on and off; the
  difference is about 122. No visible sign.
- Fix: not worth a change by itself. If touched: keep the dots' offsets in a table keyed by s and k, replay with drawRect only.

### c14-S4 Three row kinds cut their names with an uncached binary search each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:3546-3554 (cutName), used at 3635, 3732, 3831; main 3536, 3625, 3722, 3821.
- Case: the code is as the reader says, but the cost is less: ZeD.TM keeps every measure (Scale.lua:910-940), so a
  name that fits is one table read, and a cut name is about 6 string joins and 6 kept measures per row per frame
  (each prefix also takes a place in the measure store, 3,000 strings in two generations). About 20 rows in view.
  Not a cost a player meets; it is the same logic twice (Atoms.lua:2291, truncateText).
- Game check: not showable in one run (no visible sign).
- Fix: optional tidy: the three calls become `A.truncateText(name, nameFont, math.max(0, room))` and cutName goes.
  The edges differ (truncateText gives "" at 0 room and "..." when only the dots fit), so look at a very narrow list after.

### c14-S5 Nearby loot makes a closure and a pcall per place per frame, and N.on() does the same several times a frame
  CONFIRMED  grade S3 (S2 in a 200-place scene)  lines: both (file identical in main)
- Where: 42/media/lua/client/ZeD/NearbyLoot.lua:189-196 (sizeSum, each frame from N.tick: ZeD_WorldWindow.lua:5654, and
  each containers read: N.entry 220), 34-41 (N.on).
- Case: One list on, 200 places in reach: 200 closures and 200 pcalls a frame for `inv:getItems():size()`. The pcall
  guards nothing: N.refresh calls `inv:getItems()` bare on the same places (NearbyLoot.lua:153-154). With the usual
  3 to 10 places it is nothing. N.on: while One list is off most of its per-frame callers stop at `containers[0] and`
  before calling it (ZeD_WorldWindow.lua:573, 3679), so its closure is made a few times a frame only while the mode is on.
- Game check: not showable in one run (garbage only).
- Fix: sizeSum: `sum = sum + inv:getItems():size()`. N.on: `local ok, v = pcall(o.getValue, o)`.

### c14-S6 Small tables made per frame that are safe to hoist
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:240 and 139-145 (Lite only, and only a button with a kind: Yes or No words),
  4086-4087, 4163-4165, 4197 (the context menu's cells, only while it is open); main 240, 4076-4077, 4154, 4187.
- Case: as written: a few small tables per frame on two paths that are rarely on screen. No player meets it.
- Game check: not showable in one run.
- Fix: optional: ink and paper as file-level constants (AtomExtensions.lua:837 already has CHEV_INK the same way).

### c15-S4 The laundry card's wall and floor are worked out again every frame
  CONFIRMED  grade S3  lines: both
- Where: ObjectCardLaundry.lua:518-521 (rng), 536-546 (wallSpecks), 591-617 (floorSide), 560-572 and 624-637 (drawn
  from drawFace at 736 on every frame).
- Case: true as read. Each frame the seeded stream is run again and each speck is three rng calls, P.rect, the clip
  stand-in's drawRect and the card's drawRect. The count depends on the wall showing either side of the face: a
  face 200 art px wide at zoom 2 in a body of 460 leaves 15 art px a side, about 58 specks a side; at the worst
  spot just under the next zoom step, about 47 art px a side, about 180 a side, 360 rects a frame. The floor is
  about 10 tiles a side at 9 clip calls and 18 rng calls each, most of them cut away. Roughly 1,000 to 3,000 small
  Lua calls a frame while a laundry card is open, steady, no spikes; my estimate is a few tenths of a ms. The face
  itself draws as many rects. Not worth a change on its own.
- Game check: not showable by eye.
- Fix: if wanted, keep the specks per (aw, H, seed) as a flat list and replay it with P.rects
  (ZeD_PixelParts.lua:189); rebuild when one of the three changes.

### c15-S5 A failed carcass figure leaves a child panel on the card
  CONFIRMED  grade S3  lines: both
- Where: ObjectCardHook.lua:384-416 (placeAvatar); on main the same block without line 410.
- Case: the mechanism holds: `card:addChild(p)` (398) is inside the pcall before the setters, `br.avatarDirty` is
  already false (391), so a throw after 398 leaves p a child of the card with `card._hookAvatar` nil, never removed
  until the card itself goes, and never retried. But nothing in the game makes it throw: all 10 animals with
  `hook = true` in the game's AnimalAvatarDefinition.lua carry butcherHookZoom, Xoffset and Yoffset, the game's own
  window makes the same calls, and the only `ZeD.animalFigure` (ModSupport/Horse.lua:31-34) cannot throw on a real
  animal. It needs another mod's animal with a half-filled definition.
- Game check: one run, forced: before opening a hook card with a carcass on it,
  `ZeD.animalFigure = function() error("qa") end`. Look for: the log line "carcass figure failed" and
  the card's children (counted with pairs over `ZeD_WorldWindow.getObjectCard(0):getChildren()`) one more than
  before, staying so. On the 1.2 line only (main has no animalFigure call).
- Fix: in the pcall's function move `card:addChild(p)` to just before `return p`; or in the else branch remove
  the half-made one (keep p in an outer local).

### c15-S6 Small per-frame work in the farm garden
  CONFIRMED (first half), second half REFUTED  grade S3  lines: both
- Where: ObjectCardFarm.lua:177-180 (gardenLabel), 620 (called per sown cell per frame), 563-568 (syncGarden).
- Case: first half true: every sown cell in the garden makes a closure and a pcall for Translator.getLanguage() on
  every frame, so 20 plots are 20 a frame. Small. Second half does not happen in practice: `e.list` is nil only
  until the card's first tick, since the scan at ObjectCards.lua:383-386 runs whenever `not e.list` and always
  leaves a table there (`ok and list or { t }`), so the `{ t }` fallback in syncGarden is at most the opening
  frame. With a real list the 250 ms stamp holds, and the list changing once a second only forces one sync then.
- Game check: not showable by eye.
- Fix: read the language once in drawGarden and pass it to gardenLabel(typeOfSeed, lang). Nothing for syncGarden.

### c16-S2 Two calls in the card's draw run without the guard the kind's other calls have; one sits inside the stencil
  CONFIRMED (the gap; no throw found)  grade S3  lines: CW.draw 1.2 only, def.openFocus both
- Where: ObjectCards.lua:1685 (CW.draw between setStencilRect 1673 and clearStencilRect 1687), 1606 (def.openFocus).
- Case: both calls are bare as said. I looked for a throw and found none: every row CW.draw reads is built with string
  fields (ZeD_CardWindows.lua:59 text, 150 label and value by tostring, buttons only with a string title at 116), a row
  with no match at 258 falls to UI.para with r.text, and all nine def.openFocus functions guard t.d (Farm 461, Fluid 510,
  Hook 364, Hutch 330, Lock 345, Medic 189, three that return a constant). So it is cheap insurance on the one draw call
  fed by another mod's window, nothing a player meets now.
- Game check: not showable in one run without a planted error (`ZeD.CardWindows.draw = function() error("qa") end`, then
  a generator card with a mod that adds to the generator window).
- Fix: `local okW, hW = pcall(CW.draw, self, pad, viewY + T.px(8) - off + bodyH, bw - pad * 2, T, UI); if okW then bodyH = bodyH + (hW or 0) else ZeD.logOnce("ObjectCards CardWindows", hW) end`;
  at 1606 `local okF, pick = pcall(def.openFocus, t)` and use pick only when okF.

### c16-S4 A refresh that throws before it sets t.d is tried again every frame
  CONFIRMED  grade S3  lines: both
- Where: ObjectCards.lua:377-381.
- Case: the logic holds: with t.d nil the test at 377 is true every frame, the pcall at 379 fails again, logOnce prints
  once. It only happens after a refresh that throws before it sets t.d (trough 227, preview 309), and none was found, so it
  is the cost of a fault that is itself the bug.
- Game check: not showable in one run without a planted error.
- Fix: `if not ok then t._refreshBad = true; ZeD.logOnce(...) else t._refreshBad = nil end` and test
  `t._refreshT >= OC.REFRESH or (not t.d and not t._refreshBad)`.

### c17-S1 The header says a tool writes this file; the tools can no longer make it, and three of them overwrite it with no guard
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/PhysPx.lua:3-4 (header); ZeDUI/tools/physpx/export_phys.py:87-128,
  export_336.py:18-30, export_fill.py:43-72, export_rtv.py:84-97, README.md:12. Tools read, not run. The tools
  folder is the same on main.
- Case: the facts hold, with one limit the reader put too softly. Every one of the four tools writes to
  `tools/physpx/out/mod/ZeD-UI` unless a folder is given (export_phys.py:128, export_336.py:30,
  export_fill.py:72, export_rtv.py:92), and platesame.py:25 and export_dishwasher.py:70 export to scratch
  folders. So nothing overwrites the mod's file by default. The hazard is only when the builder passes the mod
  root, which README.md:12 offers as the usage: export_rtv.py refuses that without `--into-mod` (:93-96), the
  other three have no check. Then export_phys.py:119-121 writes a PhysPx.lua with only tiles, items, radios,
  fallback and twoway (:106), no narrow, widths, rtv, laundry or offair, and rewrites PixelFonts.lua
  (dashpx/export_lua.py:160-170). Hand edits a full re-export would lose: the six `dateMD` fields
  (PhysPx.lua:714, 764, 813, 859, 906, 959) against `src = "date", n = 2` in d_watches.py:292, :447 and
  d_timez.py:107 (`dateMD` is in no tool; ZeD_Watch.lua:271 still sets rd.date, so the watches would show the
  day alone with no error), and every comment in the file (to_lua writes none; the header at :108-118 is a
  different text). A builder's hazard only: tools do not ship, no player meets anything, no cost per frame.
  Graded S3 for a player, though the guard is worth its six lines for the builder.
- Game check: not showable in one run (nothing is wrong in the shipped file).
- Fix: move export_rtv.py:88-96 into one function in export_phys.py (`refuse_mod_root(root)`) and call it from
  the `__main__` of export_phys.py, export_336.py, export_fill.py and export_rtv.py; change the header at
  PhysPx.lua:3-4 to say the file was generated once and is now kept by hand and by single-plate splices
  (export_laundry_narrow.py); fix README.md:12; carry `dateMD` (n 5, pitches 6, 7, 5) into d_watches.py and
  d_timez.py.

### c18-S1 The radios' tab strip is rebuilt and measured from nothing every frame
  CONFIRMED  grade S3  lines: both (the onScreen record is 1.2 only)
- Where: 42/media/lua/client/ZeD/RadioTab.lua:967 (render asks tabItems each frame; main 949), 473-501 (tabItems), 65-118 (SubTabs.fit), 925 (onScreen, 1.2 only).
- Case: true that nothing is kept between frames, but the count is small and one detail is wrong: _radioName's getter is a plain call (_safeGet, 337-345), not a pcall. With one radio on the tab, a frame costs 3 getDeviceName calls, 2 location words, about 8 small tables (seen, locSeen, short, list, one record and one word list a name, used, the onScreen record), 3 string joins and 2 text measures in fit (more passes only when the strip is too crowded to fit). Three radios: about three times that. Only while the Radio tab is open, and the face drawn under it costs many times more. The "leak" at 925 is one small record a dead character, keyed by the player object.
- Game check: not showable by eye. A counter shows the rate: `local f, n = ZeD.RadioTab.tabItems, 0; ZeD.RadioTab.tabItems = function(r) n = n + 1; return f(r) end`, Radio tab open for a second, n is the frame count.
- Fix: not worth a change on its own. If touched: keep the items on the window while `win._radios` is the same table and `ZeD._trGen` the same (`if win._radioItemsFor ~= radios or win._radioItemsGen ~= ZeD._trGen then ... end`); the shared `_tabItems` table must then become one table a window. Leave onScreen keyed by the player object: BetterVoip.lua:45 reads `R.onScreen[player]`, so the reader's change of key would break it; write the two fields into the kept record instead of a new table.

### c18-S2 A radio's state is read twice a frame on the plain card, and a TV that is on walks the whole channel list each read
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/PlainFace.lua:379-388 (ctxOf calls base.read), 871-872 (PF.height) and 881-882 (PF.draw), both reached in one renderTwoWay (RadioTab.lua:773 and 854); 849-851 (band measured, then drawn); RtvFace.lua:333-343 (scriptChannel), 466 (from R.air); main the same (PlainFace is byte for byte the same).
- Case: confirmed as read, with the reach narrowed. The plain card is drawn only with ZeD setup's Devices on Simple, for a modded set with no face, or where no face fits; the pictured faces read once a frame. On the plain card R.read runs twice a frame: about 22 pcall'd getters and 2 more a stored channel each time, with a fresh state table and channel list. A TV that is on and on a named channel adds scriptChannel from ctxOf (line 385): one pcall'd GetFrequency a channel in the game's list (RadioData.xml holds 18 entries), twice a frame. So about 60 to 120 pcalls a frame in the worst case, none of which throw; that is well under a tenth of a millisecond and nobody would feel it.
- Game check: not showable by eye. Counter: Devices on Simple, `local f, n = ZeD.Rtv.read, 0; ZeD.Rtv.read = function(d) n = n + 1; return f(d) end`, Radio tab on a radio for a second: n is twice the frame count.
- Fix: not worth a change on its own. If touched, the cheap half is in RtvFace: keep scriptChannel's answer in a small table by frequency, emptied on OnGameStart (helps the pictured TV faces too, line 561).

### c18-S3 Two wall-clock caches have no guard for the clock going back
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ReadMarks.lua:235 (main 202), RecipeIndex.lua:124 (and ensure, `t >= RI._checkAt`, 309); main the same.
- Case: getTimestampMs is `System.currentTimeMillis()` (javap, LuaManager$GlobalObject), so it is the wall clock and can step back. ReadMarks: _cacheAt = 1,000,000, the clock steps back 60 s to 940,000: `now - _cacheAt` is -60,000, never over 1,000, so each row's answer stays for 61 s (a book finished in that time still reads unread; rows not yet seen are still worked out). RecipeIndex: `t < m.at` stays true for the same time, so a recipe learned from a magazine is not seen as known in the skill cards until then. Nothing else ends it but a language change or another player (ReadMarks), OnGameStart or a change in the recipe count (RecipeIndex). A clock stepping back in the middle of play is rare (a large time sync, a hand change; daylight saving does not move this clock), and it heals by itself.
- Game check: one run, by Lua and without touching the PC clock: read marks on, a list with a book on screen, then `local r = getTimestampMs; getTimestampMs = function() return r() - 60000 end`; read the book to the end: its mark stays unread for a minute. Put the function back after.
- Fix: ReadMarks 235 add `or now < _cacheAt`. RecipeIndex 124: `if m and t < m.at and m.at - t <= GEN_MS then return m end`; 309: `if t >= RI._checkAt or RI._checkAt - t > CHECK_MS then`.

### c18-S5 RecipeIndex's "weak" memo is a strong one
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/RecipeIndex.lua:120 and 133 (main the same).
- Case: the game's Kahlua has no weak tables: no class of it holds the string "__mode" (KahluaTableImpl, KahluaThread and BaseLib searched in the jar), as docs/reference/KAHLUA-JAVA-BACKEND.md:49 says. So `_memo` holds a dead character's player object and its vis and known tables (at most one entry a recipe asked about) until RI.forget, which runs only from RI.reset (OnGameStart, 381) and when the recipe count changes (311). A new character after a death fires neither. One such record a death in a session: memory only, nothing a player meets.
- Game check: not showable in one run (a file-local table; memory only).
- Fix: drop the two metatables and forget on a new character: `if Events.OnCreatePlayer then Events.OnCreatePlayer.Add(function() RI.forget() end) end`. Do not take the reader's fix as written: keyed by player number alone, a new character whose RI.gen equals the dead one's (same count of known recipes, no level gained since) would be served the dead character's answers. If keyed by number, keep the player in the record and start over when it differs.

### c19-S4 The Skills tab builds the same strings again for every row on every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/SkillsTab.lua:137 (`tostring(ZeD.T.scale)` on every skillNameW call), 951 (`maxW .. "|" .. str` on every truncText call), 1151 and 1171 (a key and a translated title per open book row), 647 (stampStop). Stable line: 137, 917, 1117.
- Case: about 100 short strings a frame while the Skills tab is drawn (two or three skillNameW calls per skill, three truncText call sites). True, small, no player would feel it.
- Game check: not showable in one run.
- Fix: only the cheap half is worth it: in skillNameW compare the number (`local sig = ZeD.T.scale`), no tostring.

### c19-S5 The machine and general views make new tables, closures and id strings for every row each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/StationGeneral.lua:191-215 and 232 (`rows(d)` every frame), 307 (`tostring(r.e.res)` in the id); 42/media/lua/client/ZeD/StationMachine.lua:406-423 (slots), 466.
- Case: a table per row and an id string per button each frame from a snapshot that changes every 20 frames. A few dozen small tables a frame while a station view is open. Small beside S2 and S3.
- Game check: not showable in one run.
- Fix: build the row list once per snapshot (`d.rows = d.rows or rows(d)`) in SG.render; leave the rest.

### c20-S2 A rolled window side makes several tables, a string and a text measure every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/WindowCurtain.lua:97-109 (chipRect: label join, MeasureStringX, new rect), :148
  (new close rect), :162 with :59-79 (anyDragActive builds pairWindows' list even when the pointer is elsewhere),
  :440 (`win.titleStats = {}`), :458-469 (padElement: a new table and two closures; called each frame from the
  `onFrame` specs at ZeD_CharacterWindow.lua:7401 and ZeD_WorldWindow.lua:6252).
- Case: all as written, and only while a side is rolled: per rolled side per frame about five small tables, two
  closures, one string join and one text measure, plus chip()'s liveCount. No loop over items, nothing that grows.
  A player would not feel it; it is tidiness.
- Game check: not showable in one run (too small to see on the frame readout).
- Fix: not needed. If touched anyway: call `anyDragActive()` only inside `if over`, and keep the rect on the rod.

### c20-S4 A two-way face reads the whole radio afresh every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/TwoWayFace.lua:180-208 (TW.read), called at :417 (drawFace) from RadioTab.lua:854
  and TwoWayFull.lua:301 each frame; ZeD_RadioOps.lua:172-183 (presetList). In 1.2 line 199 also asks
  ZeD.RadioExtras.name each frame (main: O.chanName only).
- Case: as written: about 20 pcall'd reads, one state table and one small table and a tostring per stored preset,
  each frame a two-way face is on screen. Steady, bounded by the preset count (10 by default), no growth, and the
  file's header says the fresh read is on purpose. Nothing found that makes it a cost a player would feel.
- Game check: not showable in one run.
- Fix: none needed.

### c21-S2 The zone help's opening line is rebuilt every frame the Animals zone header draws
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/WorldRoutes.lua:445-456 (WR.zoneNoteLead), called at 42/media/lua/client/ZeD/AnimalsTab.lua:2610 (main: AnimalsTab.lua:2514), used only at 2614.
- Case: with the Animals zone view open and the pointer anywhere, each frame runs one getText, one plain find over the game's note (about 480 characters), one sub and four gsubs. The reader overstated one thing: the cut to the first <LINE> (448-449) comes before the gsubs, so they run over the first sentence only (about 85 characters), not the whole note. The same head already runs a getText, a formatted ZeD.tr and a text measure every frame (2590-2596), so this is of the same size as its neighbors: a few microseconds and six short strings. Real, not worth a change on its own.
- Game check: not showable by eye. To count: `local n, f = 0, ZeD.WorldRoutes.zoneNoteLead; ZeD.WorldRoutes.zoneNoteLead = function() n = n + 1; return f() end`, open a zone in the Animals tab, leave the pointer off the help button, print n after a few seconds: it rises by one a frame.
- Fix: only if AnimalsTab.lua is open anyway, drop line 2610 and write line 2614 as `if (hHover or hOn) and ZeD.Help and ZeD.Help.set then local lead = WR.zoneNoteLead and WR.zoneNoteLead(); if lead then ZeD.Help.set(panel, lead) end end`.

### c21-S4 The admin cards measure and rebuild their controls every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_AdminCards.lua:158-195 (F.ctlSize, F.flowLayout) and 42/media/lua/client/ZeD/ZeD_AdminTools.lua:76-93 and 131-139 (the slider's layout and draw); reached from D.layout (ZeD_TicketCards.lua:2092-2105), which the card's draw calls every frame at ZeD_TicketCards.lua:2504 (the item list is cached at 2499-2502, the layout is not).
- Case: an admin opens the climate card (ZeD_AdminTools.lua:591-622, 671, 682: about 17 sliders). Each frame each slider gets two new closures in layout (84-91) and one in draw (134), and one text measure for "-": about 50 small closures and 17 measures a frame, plus one measure per button, chip or tick of each flow. Only an admin with a card open pays it, and it is far below what a player could feel.
- Game check: not showable by eye; countable by wrapping ZeD.Molecules.buttonW with a counter while the climate card is open.
- Fix: none needed. If ZeD_AdminTools.lua is touched anyway, the two step buttons can keep their functions (`it.dn.run = it.dn.run or function() ... end`, the same for `it.up.run`: they read `it` live). The track's function at 134 must stay as it is: it closes over that frame's panel, tx, tw and span, which the reader's change did not say.

### c22-S4 The belt makes a few dozen small tables and closures every frame with nothing changing
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Belt.lua:810-823 (B.slots: a table per slot and the list, each frame from prerender 2586), 1091-1100 (_extrasNow: two tables and a string), 2680 (`local o = {}` per box), 306 (professionId's closure, each frame the buckle draws), 2473-2484 (_drawAmmo: two tables and its words, not taped). main: 799, 2615, 1994.
- Case: true as read, with one correction: the `fill` closure at 2036 is inside _drawBox, which the tape skips for a box at rest (_boxTaped, 2873-2886), so on 1.2 it runs about four times a second per box, not every frame (on main, which has no tape, it is every frame). What is left on 1.2 is about 20 to 30 small tables and one or two closures a frame for the whole belt. That is small against what the game's own UI makes each frame; no reading shows it as a long frame.
- Game check: not showable in one run as a felt cost; a count only.
- Fix: not worth a change on its own. If the belt is opened for B1 anyway: reuse one `o` table (clear its fields at the top of the loop) and keep the profession id per player.

### c23-S2 A failing plain car radio card prints a line every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CarRadio.lua:271-277 (ZeD_CarRadio:prerender).
- Case: the code is as read: a throw in prerenderPlain is caught and printed with print() on every frame, with no
  dedup and no word to safe mode. But it only matters if something throws there, and neither the reader nor I found
  a throw; so it is a latent log flood, not a cost today. Note for the builder: ZeD.logOnce (shared/ZeD/Tokens.lua:1512)
  also feeds ZeD.Safe.fault every failing frame, so after the change a plain radio card that fails every frame will
  trip safe mode, as the siren's plain card does (ZeD_SirenController.lua:176). That is the house way.
- Game check: not showable in one run (needs a fault in the plain card).
- Fix: line 275 `if not ok then ZeD.logOnce("car radio plain", err) end`.

### c23-S3 Two closures are made every frame for every local player to read the game's speed
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Bubbles.lua:562-570 (speedNow), from speedNote (:581), from B.notes, from the
  action bar layer's prerender (ZeD_ActionBar.lua:895), once a frame for each local player past the dead or asleep test.
- Case: two closures a frame per local player, always. True, and very small (two short-lived objects a frame).
- Game check: not showable in one run.
- Fix: `local ok, paused = pcall(isGamePaused); if ok and paused then return 0 end` then
  `local ok2, s = pcall(getGameSpeed); if not ok2 or type(s) ~= "number" then s = 1 end`.

### c24-S2 The item card's stops are rebuilt every frame for every player
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7321-7326, builder at 2350-2401; ItemCard.lua:1852 on. Stable line: 7306.
- Case: as read. With a card open each frame builds the card's stops (a table, an id string and two or three closures per button) and two more closures per stop at 2383 and 2389; with none open, an empty table and two Focus calls. That is roughly 10 to 20 stops, so about a hundred short-lived objects a frame with a card open and one with none: real but too small to feel or to show on a readout. It is not gated on the controller.
- Game check: not showable in one run as a cost (below what the readout resolves).
- Fix: only if S1's gate goes in: put this block behind the same `stopsMayWait` test. No change on its own.

### c24-S3 With a controller in use, each tab's stop list is built in full every frame before the change check
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:6998 (content._tabStopsRefresh), 7085-7086. Stable line: 6981.
- Case: the builder does run before the change check, every frame, but only while the controller is in use (7305). The builders are already trimmed for that: Skills and Equip share their callbacks and keep their id strings ("made once, not once a stop a frame", 2403-2404; `_skillRowIds`, 1847-1851), so the frame cost is one small table per stop, tens per frame, plus closures on Health (about 20 function literals in its builders). The reader's fix (a cheap key first) is not available as written: the change check is made from the built list (count, end ids, last stop's place) and the builders read rects the tab's draw stamps each frame, so a key would need a change counter per tab that does not exist. Risk of stale stops for a small gain.
- Game check: not showable in one run as a cost.
- Fix: none, except call `ZeD_CharacterWindow.extScrollKey(win)` once at 7085-7086 (`local ek = ...; if ek then scrollKey = ek ...`).

### c24-S4 Small steady garbage in the three draw paths that run every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:6860-6953, 4131, 4272-4273, 4310, 4343, 4350, 3806-3807, 3892-3893, 999-1018, 1043-1060, 5712. Stable line: 6843, 4124 and near.
- Case: spot-checked and as read: `win.titleStats = {}` (6860), `ZeD.Pins.skillNames` returns a new table each call (ZeD_Pins.lua:167-174), `stripFocus`, `listEntries`, `_stripBtnMidpoints`, `mcSelMap`, the tab key string, two option tables in the tab strip, a five-entry table at 5712. A few dozen small tables and strings a frame while the window is open; no single one matters.
- Game check: not showable in one run.
- Fix: none on its own. If the file is open for S1: keep `stripFocus`, `tabFocusOpts` and `titleStats` on `win` and refill them, and measure the sort label only when it draws.

### c25-S2 The claims model reads everything once a second for the whole session
  CONFIRMED  grade S3  lines: both
- Where: ZeD_Claims.lua:439-452 (`C.tick`), :359-376 (`C.refresh`), :155-167 (`C.readRules`, 16 closures and pcalls), :33. Main: :367.
- Case: true as read: on a server `C.refresh()` runs once a second whatever is on screen. But it is one call a second, not per frame: about 16 option reads, two list walks for the player's safehouse and faction, the wars list and one short string. Nothing a player could feel, and changes already come at once through the five events that set `C.dirty` (:1018-1022). Tying it to what is on screen adds a stamp and a second rate for no gain that shows.
- Game check: not showable in one run (no symptom).
- Fix: none needed. If touched at all: read the rules less often than the claims (they are the server options sent at connect), leave the rest.

### c25-S3 Small strings and tables made each frame while a claims or rules card shows
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ClaimCards.lua:1113-1115 (`X.tabKey`, called twice at :1148-1149 and twice at :1233-1234 on a miss, once each otherwise), :854-857 (`X.cardKey`, through TicketCards :2380), ZeD_CommunityCards.lua:410-423 with :669 (`P.dirty` for the status word), ZeD_Claims.lua:684 (`C.claimCheck`, called from ClaimCards :1107). Main: ClaimCards :1053, :1088, :1173, :799; Claims :604.
- Case: true as read, and only while the Server tab or the rules edit card is on screen: two to four 3-piece joins a frame, one 5-piece join, a clean of up to 30 rule texts, one "x,y,z" string. Each is tens of bytes. Not worth a change on its own.
- Game check: not showable in one run (no symptom).
- Fix: none needed; if the builder is in the file anyway, `local key = X.tabKey()` once at the top of `CC.notes` and `CC.blocks`.

### c26-S2 Inside a submenu the strip rebuilds its cell list, the Back cell and two translations each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextMenu.lua:408 with :201-219 (_currentItems), :438 (_parentChain),
  :458 (the balloon key). main: the same lines.
- Case: strip look only, and only inside a submenu: each frame one list of N + 1 entries, one Back cell with three
  closures and two ZeD.tr calls, one chain table and one key string; at the top level only the empty chain table
  and the string. With Back selected the key is a new string each frame (a new table's tostring), so Balloon.draw
  (:778-782) resets `since` and makes a new corridor table each frame; the balloon still draws (claim passes on
  equal priority), though a pointer resting on Back's balloon makes claim refuse it. All true, all tiny next to
  what the strip already makes a frame (a flags table a cell, the signature string in drawContextBalloon). The
  refresh at :408 does not even do its stated job: the drawn cells come from `trackItems`, which only
  _rebuildTrack renews.
- Game check: not showable in one run as a cost a player meets; by Lua, in a submenu, `m._ctx.items` is a new
  table on each frame (compare two reads a frame apart).
- Fix: if touched at all, drop line :408 (open, _push, _pop and refreshTree all go through _rebuildTrack) and
  build the Back cell once as an upvalue of the file. Not worth a build of its own.

### c26-S3 The list's balloon builds its whole signature string each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextList.lua:571 and :596 (_drawBalloon). main: :570 and :595.
- Case: while a row with a tooltip is pointed at and its balloon is up: per frame one tostring(def), one joined
  string that copies the whole body text, one "list:" string and one options table. A few hundred bytes a frame.
- Game check: not showable in one run.
- Fix: none needed. If the function is opened for another reason: compare `b.key`, `def`, `b.body` and `b.st`
  with the kept ones, keep the balloon key with the built content and reuse one options table as `_blA` is.

### c27-S1 Three closures and a lowercased string are still made every frame the dash draws
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Dashboard.lua:335 (_state), 2341, 2365-2366 (prerender). main: 335, 2287,
  2300-2301.
- Case: True as written: three closures and one lower() a frame for each dash that draws, only while driving. Three
  small objects a frame beside a plate draw of some hundreds of calls and the control tables of S2; no one would
  feel or measure it. BaseVehicle.getTransmissionNumberLetter and getScriptName both return String (javap), so the
  tostring calls add nothing and `_get` gives the same values.
- Game check: not showable in one run (no visible effect).
- Fix: only if the builder is in the function anyway: `st.gear = _get(vehicle, "getTransmissionNumberLetter", "D")`,
  `local scriptName = _get(vehicle, "getScriptName", "")`, `local okD, drv = pcall(vehicle.isDriver, vehicle, chr); self._driver = okD and drv == true`,
  and set self._scriptLow inside the else branch at 2379 (first frame: the branch always runs when _badgeKey is nil).

### c28-S1 The tab-opening tick stays on OnTick for good if the strip's click throws
  CONFIRMED  grade S3  lines: both
- Where: ZeD_DpadWheels.lua:900-917 (H.charTab's tick; the bare call at 908, the only Remove at 912). Stable line: 830.
- Case: the shape is as the reader says: a throw inside `strip:onMouseDown` leaves the tick on OnTick, and `tries >= 30` is never reached because the check sits after the throw. But I found no throw to feed it. I read the whole handler (ZeD_CharacterWindow.lua:5019-5131): plain field writes, setWidth and setX. For every tab but Loot, a throw after line 5105 would end on the next tick anyway through the first test at 905 (`_activeTab == id and _drawerOpen ~= false`). Only the Loot branch (5039-5061, which sets `_drawerOpen = false`) could repeat for good, and it would need `win._anchorRightEdge` nil or ZeD.Curtain.finishUnroll throwing.
- Game check: not showable in one run (no known throw). To see the shape only: wrap the strip's onMouseDown to throw, pick a tab on the wheel and watch the error count climb each tick.
- Fix: insurance only, one line, as H.worldTab does: `if z.id == "tab:" .. id then local ok, err = pcall(strip.onMouseDown, strip, z.x + 2, z.y + 2); if not ok then ZeD.logOnce("wheel tab", err) end; done = true; break end`. ZeD_CharacterWindow.lua:4598 has the same bare call but it is not on a tick.

### c28-S3 The error box walks every message four or five times each frame
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ErrorBox.lua:535-578 (E.frame on OnPreUIDraw), 412-427 (markStep), 173-186 (E.wanted), 297 (prerender), 84-100 (hideWanted, three calls a frame at 116, 212, 382).
- Case: the passes are there each frame, but the reader's two supports do not hold. (1) The list does not grow with a noisy mod: errors are one item per mod, counted on it (ZeD_Messages.lua:623-647, `src.items[1]`), the notes over the head stop at 100 (HALO_KEEP, line 390, 417) and the other kinds are capped (lines 150-359). So a frame is at most a few hundred item visits, two small tables and three or four closures. (2) There is a change count: `M.seq` "bumps on every change" (ZeD_Messages.lua:28, 36), raised on add, read-all and delete.
- Game check: not showable in one run (too small to see; a timer around E.frame would be the only way).
- Fix: none needed. If wanted: keep the answers of errorTotals, errorsBySource, arrivals and M.unread while `ZeD.Messages.seq` is the same, after making the four places in ZeD_MessagesWindow.lua that set `it.read = true` (653-690) raise it.

### c28-S4 Every showing of the hair figures leaves one stand-in survivor behind for the session
  CONFIRMED  grade S3  lines: both
- Where: ZeD_HairBeard.lua:834-837 (syncDesc), 903-913 (release sets st.av = nil), 925-931 (preUI releases a section not drawn). Stable line: 797, 871.
- Case: checked in the jar. SurvivorFactory.CreateSurvivor(SurvivorType, boolean) does `IsoGameCharacter.getSurvivorMap().put(desc.getID(), desc)`; the map is a static HashMap and the only clear I found is in IsoWorld.KillCell (leaving the world). So each time the Info tab stops drawing and draws again, one more stand-in (its visual and the list of worn items) stays until the player quits to the menu. A few kilobytes each; hundreds of openings in a session come to well under a megabyte.
- Game check: one run. Console, before and after opening and closing the Info tab ten times: `print(IsoGameCharacter.getSurvivorMap():size())` (if the class is not reachable from Lua, not showable).
- Fix: one line if wanted: keep one stand-in for the file: `HB._desc = HB._desc or SurvivorFactory.CreateSurvivor(); d = HB._desc; av.desc = d` in syncDesc (`av.descKey` is nil on a new `av`, so the look is copied again).

### c28-S5 The hair section's reads are counted in frames, so a faster game reads more often
  CONFIRMED  grade S3  lines: both
- Where: ZeD_HairBeard.lua:54 (REFRESH_FRAMES = 30), 638-641 (refresh counts calls), 645 (tools: one walk of the inventory), 659 (ZeD.MakeUp.rows: another). Stable line: 611.
- Case: true as read: refresh is called from HB.layout once per drawn frame of the Info tab, so the read comes every 30 frames whatever the frame rate: twice a second at 60, ten times at 300. But the size of each read does not change with the rate, and the share of frames that carry it is always one in 30, so a faster game gets no worse hitch, only more of the same small ones. On 1.2 the heavy part (the menus) is already kept by key.
- Game check: not showable in one run without a timer on refresh.
- Fix: if wanted, gate on the clock: `local now = getTimestampMs(); if not force and st.player == p and now - (st.readAt or 0) < 500 then st.tick = (st.tick or 0) + 1; return end; st.readAt = now; st.tick = 0` (line 701 sets `st.tick = REFRESH_FRAMES` to force a read: set `st.readAt = 0` there too).

### c28-S7 The server extras card builds the defaults five tables at a time, several times a frame
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ExtrasCards.lua:54 (P.dirty), 159-168 (P.saveBtn), 196-202 (foot and padX); shared/ZeD/ZeD_ExtrasProto.lua:67-74 (Ex.defaults, a new table of five each call), 110-117 (Ex.same).
- Case: as read: Ex.same calls Ex.defaults() only to walk its field names, and P.dirty is reached up to three times per build of the foot and the pad row. Fifteen tiny tables a build, on an admin-only card, only while it is open.
- Game check: not showable in one run (too small).
- Fix: if wanted, in ZeD_ExtrasProto.lua after Ex.defaults: `local SHAPE = Ex.defaults()` and `for group, fields in pairs(SHAPE) do` in Ex.same (read only there).

### c29-S3 Journal: every page of every notebook is read each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_JournalReaders.lua:721-742 (current), :782-788 (bookSub), its call in J.renderNotebooks (:936 area); 42/media/lua/client/ZeD/ZeD_WriteNoteAction.lua:65, :105-109.
- Case: each frame the Notebooks page shows, bookSub calls N.pagesWritten for every listed notebook: one seePage per page. The game's notebooks have 5 to 40 pages (PageToWrite in the item scripts), so three carried notebooks are at most 120 short Java calls a frame; with text in the search box the same pages are also lowercased until one matches. Only on that one page, and small. A cache would need clearing on every write and rescan, which is more to go wrong than the cost is worth.
- Game check: not worth one; it would need a timer and a dozen full notebooks.
- Fix: none needed. If wanted: keep the pages-written count on the notebook's entry when gather rescans and when a write action ends.

### c29-S4 Hidden facts: a recipe index that fails to build is rebuilt on every draw
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_HiddenFacts.lua:162-197 (F.recipeIndex); caller CraftingCore.lua:4310 through F.recipeSourceText (:199-205, only with Always).
- Case: the code is as the reader says: `if not ok then return {} end` and `if not okG then return idx end` keep nothing, so a build that throws would be redone at every ask. What keeps it off today: every call the build makes is in 42.23 (javap: ScriptManager.getAllItems and getAllCraftRecipes, Item.getLearnedRecipes, getDisplayName and getFullName, CraftRecipe.getMetaRecipe and getName), so the build succeeds on the first ask and F._recipeIdx is kept. It would bite only after a game change removes one of them.
- Game check: not showable in one run (the build does not fail on 42.23).
- Fix: not needed now. If wanted, one line each: on failure `F._recipeIdx = idx` as well (an empty or partial index kept), with the comment at :155 changed to match.

### c29-S5 In memoriam report: facts and obituary are rebuilt every frame and laid out twice
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_InMemoriamView.lua:86-101 (IM.drawFacts), :106-136 (drawObituary), :151-168 (IM.drawReport), :272 (the window's draw).
- Case: each frame the report window draws, IM.drawReport builds IM.facts(r), drawObituary builds IM.obituary(r), and IM.drawFacts lays the rows out on the null panel for the height and then again for real. IM.reportHeight (:141-146) is kept, so the comment's "once" is true of the scroll height only. A few dozen tr calls and small tables a frame, in a reading window that is up after a death or from the menu, with no play going on under it.
- Game check: not worth one.
- Fix: none needed; correct the comment at :138-139 (the reader's L9).

### c29-S6 Pad keyboard: the whole layout is rebuilt every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Keyboard.lua:346-412 (layout), :448 (the call in prerender), :470-477 (the caret loop).
- Case: layout runs every frame the pad keyboard is up: keyWidth twice for each key (a text measure and btnCase each) and a new rect table for each key. The code knows it (the comments at :493 and :560, "layout() makes new rect tables every frame"). Only while a player types on the pad keyboard.
- Game check: not worth one.
- Fix: none needed.

### c29-S7 HUD fade: with the fade Off the tick still walks four players each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_HudFade.lua:451-459 (passFlags), :469-506 (HF.tick), :223-236 (tracked), :188-202 (dashOf, watchOf).
- Case: with the fade Off (d = 0) the tick still runs readDelay (one pcall) and passFlags: for four players, tracked() (a pcall for the dash each, one for the watch) and a rawget compare for each piece. About six pcalls and under twenty table reads a frame: microseconds.
- Game check: not worth one.
- Fix: none needed.

### c30-S2 After an "hour", "frozen" or "perm" refusal the Outbox stops for the whole connection and the card does not say why
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Mail.lua:218-219; the tick at :289-292; M.stopped read nowhere (grep: set at :180, :219, :231 only).
- Case: the behavior is as the reader says, and it is the design: the comment says it waits for the next dial-in and the letter's own line says so too (UI_ZeD_Mail_WaitingHere, "Waiting in the Outbox for the next dial-in."). It is not stuck for good: the next letter written (M.write, :231-232) or the next join sends it. The hour cap is 60 letters in an hour from one player (ZeD_MailProto.lua:34), so almost nobody meets it; "frozen" is staff's own switch. What is truly missing is only the reason on the card. Not worth a change before 1.2; if wanted, the fix below.
- Game check: not showable in one run (60 letters in an hour, or staff freezing mail on a server).
- Fix: at :219 `if a.err == "hour" then M.retryAt = now() + 600000 else M.stopped = a.err end` (ten minutes), and one more part in P.dialWords when M.stopped is set.

### c30-S3 The hidden pause window still works about ten times a second during play
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenu.lua:2847-2855.
- Case: true only for part of a session. The game adds the in-game MainScreen to the UI manager hidden at OnGameStart (MainScreen.lua:1780-1782, :2167), so until the first pause the pause window's update runs about ten times a second: two short strings, ZeD_Window.update (which returns early in _watchBoxes once idle), blocked() and a hitAt that finds nothing (no _hits before the first draw). At the first Resume the game takes the whole MainScreen out of the UI manager (MainScreen.lua:1756, removeFromUIManager; ZeD's Resume goes the same way through fire("returnOption") at ZeD_MainMenu.lua:1080) and nothing of it updates until the next pause. So: a few microseconds ten times a second, and only before the first pause. No wrong click can come of it: the close box needs isMouseOver, which a hidden panel never gets.
- Game check: one run, before pressing Escape: wrap ZeD.MainMenu.pause.update with a counter and watch it climb while playing; pause and resume once and it stops.
- Fix: first line of ZeD_MMWindow:update: `if self.kind == "pause" and not self:isReallyVisible() then return end`. The reader's `self:isVisible()` does not work here: the window's own flag is still true before the first pause (it is only set in MM.afterPrerender, :3102, which has not run yet).

### c30-S5 The desktop's icon list is rebuilt every frame, up to three times on a small screen
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuDesktop.lua:55-69 (items), :106 (in cells), :174 (MM.iconBlock), :309 (the icon layer's prerender); callers ZeD_MainMenu.lua:291 and :2338.
- Case: true: seven tables, eight closures and five getText or tr calls per cells() call, once a frame at the desk and up to three times on a monitor that does not hold the 1080p menu. About twenty small allocations a frame at the main menu only. Too small to matter.
- Game check: not worth a run (a counter on MM._deskCells would show one to three calls a frame).
- Fix: none needed; if touched, build items() once and rebuild when the language changes.

### c30-S6 The Write card works out "why Send is gray" three times a frame over the whole letter
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MailCards.lua:260-271, called from foot (:310, every drawn frame through ZeD_TicketCards.lua:2489) and from padX (:317).
- Case: true, and on a controller it is more than three: D.dress calls K.padX for every stop of the card (ZeD_TicketCards.lua:2653-2655), so P.sendWhy runs once per stop each time the stops are built. Each call runs Tk.clean over the three fields, a byte loop of up to 2,000 steps for the text. Still well under a millisecond, on one card, while writing a letter.
- Game check: not worth a run.
- Fix: none needed; if touched, in padX build the button once per cardStops pass (keep it on t for the frame) so the stops share one answer.

### c31-S2 Join's details pane redoes its string work on the description and the mods list every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:855-859 (the name cut a letter at a time), :889-899 (two gsubs and a split on the description, two gsubs on the mods list), each frame from prerender.
- Case: as read. On a heavily modded server the mods string is some KB, so two new strings of that size a frame plus the wrap's lookup on a fresh key; the name loop runs only for a name wider than the pane. Well under a tenth of a millisecond on a menu screen.
- Game check: not showable in one run (too small to see on the readout).
- Fix: not worth a change by itself; if S1's edit is being made anyway, keep `lines` and the cut name on self keyed by the server, its description, its mods and the pane width.

### c31-S4 Looks: the rows, their colors and the clothing order are rebuilt every frame
  CONFIRMED  grade S3  lines: both (main: rowsNow at :213, drawn at :510)
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuLooks.lua:267-329 (rowsNow), :66-78 (hairColors), called each frame at :785.
- Case: as read: about 40 row tables with closures, a ColorInfo and a table per hair color, and a sort of about 20 clothing slots, every frame of the looks page. Small and the page is up briefly; the window draws from fresh rows by design.
- Game check: not showable in one run (too small).
- Fix: none needed. If touched: keep hairColors() from onShow and when the sex changes; keep the sorted slots until the count of v.clothingCombo changes.

### c32-S5 Each row in sight builds its chips from scratch every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:371-397 (rowChips), called at 1794. main: 273.
- Case: about 15 to 20 rows in sight, each frame: one table per row, P.offFor (a walk of the switched-off paths, a table and a sort; none on 42.23 unless left from before) and F.errorCount (a walk of the last game's error places, usually a handful, and a table). Small.
- Game check: not showable in one run (below what the readout shows).
- Fix: none needed.

### c32-S6 Tables keyed by the game's records keep entries for records that no longer exist
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:228-231 (_hay), 1646-1647 (_rowSpecs). main: 191-192, 1526.
- Case: reloadMods (run each time the Mods screen opens) wipes and refills the same sortedMods table with new records of the same count, so "same source" holds and the entries keyed by the old records stay: one spec per row that was in sight, one search string per mod that went through Find. A few hundred small entries per visit. _noteC is replaced whenever the sort or Steam's list changes, so it is bounded.
- Game check: not showable in one run.
- Fix: none needed; if touched, in onShow: `self._hay, self._rowSpecs, self._rowSpecsFor, self._noteC = nil, nil, nil, nil`.

### c32-S7 The jump from an error to its file gives up after a count of frames
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsFiles.lua:175-192 (resolveJump; the count at 191). main: 191.
- Case: the count is frames, so the give-up comes sooner at a high frame rate. It changes nothing a player sees: every way into the screen runs reloadMods in the same call as showView (ZeD_MainMenuMods.lua:2827-2828, ZeD_MainMenuSaves.lua:483 and 1103), so the mod is found on the first frame or is not installed at all.
- Game check: not showable in one run.
- Fix: none needed.

### c33-S3 A mod's Options tab rebuilds its rows and counts every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:58-78 (detailTabs, every frame a mod is picked), :314 (S.optionRows), :348 (RS.plan), :224 and :255 (S.sig twice per visible row); ZeD_ModSettings.lua:74-108, :181-197; shared/ZeD/ModOptionsOwners.lua:171-180.
- Case: true as read. Each frame: OW.forMod walks every ModOptions object three times (S.count, S.optionRows, S.offDefault through RS.plan), MS.forMod makes a new list, and on the Options tab S.optionRows makes one table, one getText and one key string per option. S.sandbox, R.find (once its scan is done) and the control map are already cached. For a mod with 100 options that is about 100 small tables and 100 getText per frame at the main menu: the ordinary cost of this project's draw-every-frame panes, and well under what c33-S2 costs on the same screen. The reader's fix (a cache keyed on the page mark plus a pick counter) adds stale-cache risk for little gain.
- Game check: not showable as a felt cost; a frame counter on a mod with a long options list would show it only against a build with the cache.
- Fix: none needed. If touched anyway, the safe part is to pass the sig computed at Panes 255 into watchOption instead of formatting it again.

### c33-S4 The notepad compares its whole page on every update, shown or not
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuNotes.lua:658-664 (text, dirty), :850-863 (update), :928-931 (prerender); ZeD_DeskNotes.lua:100-104 (N.clean: one gsub of "\r" and a length cut).
- Case: true as read: once a page has been loaded (self.doc set), update runs dirty() whether the notepad is shown or not, and prerender runs it again each shown frame and reads getText once more. Each call is one Java getText, one gsub over the page and one string compare. N.clean is a single gsub, not several as the finding says. For an ordinary note (hundreds of characters) this is nothing; only a page near the 20,000-character cap makes it a per-frame scan, and only at the main menu. No file is written unless the text changed.
- Game check: not showable as a felt cost.
- Fix: none needed. If touched: in update, `if MM.view ~= "notepad" and not self._touched then return end`, with `_touched` set in the field's onTextChange (Notes 649) and cleared after save, load and discard.

### c33-S5 G.stateKey is rebuilt on every groupCache call, several times a frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:395-413 (G.stateKey), :364-390 (G.groupRows); ZeD_MainMenuOptions.lua:710 (called before the two-second test at 712-713), reached from pages() through modPages (:683) and from rowsFor (:691-692).
- Case: true as read. In a normal frame groupCache runs about 4 or 5 times (prerender's pages() and rowsFor, buildStrip's pages()), each making one closure and one table and walking the roughly 45 entries of G.ZED_GROUPS; with an add-on's addRows, groupRows also builds a list and copies its rows each time. changedCount and snapshot call it once per page, but only on Back, Discard and at open. A few hundred table reads a frame: not worth a change by itself.
- Game check: not showable as a felt cost.
- Fix: none needed. If touched: keep the key with the frame, `if self._stAt ~= now then self._st, self._stAt = G.stateKey(), now end`.

### c34-S7 The pause window's Players and Invite pages redo their lookups each frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuPlayers.lua:250, 255, 260 (PL.steamShown twice and me() once a row, each a pcall), 290, 446-457, 469-476.
- Case: as written; lists of a dozen rows, a few dozen pcalls a frame while a pause page is open. Not worth a change on its own.
- Game check: not worth a run.
- Fix: steamShown and me() once a build, if the file is open anyway.

### c34-S8 Delete on 42.23 trusts the game's list's selected row a pass later (cross-lot)
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:269-275 (selectRow), 296-320 (SA.delete), 94-103 (SA.reread); game LoadGameScreen.lua:444-446, 753-761, ISScrollingListBox.lua:340-342.
- Case: the order hole is real: a re-read queued before the delete runs first in the next interface pass, its setSaveGamesList clears the list (selected back to 1), and onDeleteModalClick then deletes row 1. But a re-read is pending for one pass only, and each source was checked: opening the window, the desk showing, and the pass after a delete, rename or player pick. The listener skips its re-read under a question (547) and SA.forget is still while listeners run (134). A person would need to pick a row and answer the question inside that one pass. No reachable case found; it is moot once S2 puts the direct deleteSave(key) back.
- Game check: not showable in one run.
- Fix: in SA.delete, `if pending then SA._once[#SA._once + 1] = function() SA.delete(key, done) end; return end`, or nothing if S2 lands.

### c35-S2 World and Spawn Next do not use MM.handOver
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuWorld.lua:118-125`, `ZeD_MainMenuSpawn.lua:319-338`; the helper is `ZeD_MainMenu.lua:3012-3021`.
- Case: both hide the menu column and call `ZeD.GameCall.call` with no `done`, so nothing brings the column back if the game's step never hides its screen. I found no trigger a player can cause without a mod that wraps and refuses `WorldSelect` or `MapSpawnSelect` Next; the game's own steps start by hiding themselves. Reading only.
- Game check: not showable in one run (needs such a mod).
- Fix: `MM.handOver(w, w.onOptionMouseDown, { internal = "NEXT" })` in World; in Spawn `MM.handOver(v, MapSpawnSelect.clickNext)` on the non-respawn path.

### c35-S3 A disk check per file suffix every frame on the server file pages
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:1000-1016` (`drawFiles`), called each frame from 996, 1057 or 1060, and 1073.
- Case: one `serverFileExists` (a `File.exists`) per suffix per frame, about five a frame, only while the list, duplicate, rename or delete page shows. Menu only; too small to feel.
- Game check: not worth one.
- Fix: keep the answers per name for a second, cleared after a file action.

### c35-S5 The Traits panes are rebuilt every frame
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuTraits.lua:507-571` (`panes`), called from `prerender` at 612.
- Case: each frame a row table and a closure per occupation, trait, skill and chosen trait (about 150), plus a pcall or two per chosen trait and the hooks. Menu only.
- Game check: not worth one.
- Fix: build once, again when the occupation, the picks or the lists' sizes change.

### c35-S6 The Workshop form asks Java for the tag list and the text room every frame
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuWorkshop.lua:719` and `:776` with `descRoom` at 194-208.
- Case: each frame the allowed tags go from Java into a new Lua list, and `descRoom` makes three pcalls and has Java build the submit description to take its length. Workshop form only.
- Game check: not worth one.
- Fix: read the tags once in `onShow`; keep `descRoom` until the item or the description changes.

### c35-S7 The preview retry count is for the whole window, not per folder
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuWorkshop.lua:231-248` (`checkPreview`).
- Case: `_pvN` is on the window and only goes up. A folder with no preview picture uses one try per folder check; after 120 no folder gets a fresh spelling again until the Lua is reloaded, so a preview.png added after that stays "no picture". The alias is two characters longer each try (240 by the end), past the Windows path limit for an ordinary Workshop folder well before 120. No crash: a missed `getTexture` gives nil. Uploaders only.
- Game check: not showable in a short run (120 folder checks).
- Fix: `if self._pvFor0 ~= path then self._pvFor0, self._pvN = path, 0 end` at the top.

### c35-S8 The Terms text is split again every frame
  CONFIRMED  grade S3  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuTerms.lua:135` with `MM.termsParagraphs` at 38-50.
- Case: two `getText`, a pcall, two gsubs, a gmatch and a `UI.plain` per paragraph each frame the Terms window shows. A handful of short paragraphs; the wraps are memoized.
- Game check: not worth one.
- Fix: make the paragraphs in `onShow` and keep them on the window.

### c36-S3 The four toast elements allocate on every draw with nothing to show
  CONFIRMED  grade S3  lines: both
- Where: ZeD_MessagesWindow.lua:1198-1208 (four elements, 3 small tables each per draw), ZeD_Messages.lua:871. True and tiny.

### c36-S4 Files tab asks the game's version for every row on every draw
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ModFiles.lua:80-98. Only for files that are not on the game's list, only on the Files tab: one pcall and one pattern match a row. A one-line cache is enough.

### c36-S5 The Files scan's word lists stay in memory through the game
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ModFiles.lua:433 (OnGameStart only pauses), 435 (forget), ZeD_MainMenuMods.lua:180. The word lists of the mods whose Files tab was opened stay until the Mods screen opens again. Loading a save whose mod list differs resets Lua and frees them (MainScreen.lua:1219-1223); otherwise they stay. Fix: `Events.OnGameStart.Add(F.forget)` in place of F.pause (forget closes the open file too).

### c36-S7 ZeD_picks.txt is written straight over itself
  CONFIRMED  grade S3  lines: both
- Where: ZeD_ModPicks.lua:81-95. True as written; but on 42.23 save() is only reached from Undo picks (the other callers are behind canWrite), so there is almost nothing left to lose. A pcall round the writes is enough.

### c37-S1 Title bar pins: a whole-inventory search per item pin on every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Pins.lua:240-297 (P.stats), :98-104 (itemOf), :83; asked each frame from ZeD_CharacterWindow.lua:6864-6866 (content._onPrerender, :6822) or :1053-1054 (titleLoadFallback).
- Case: it does run each frame while the Character window is up, but the reader missed the cap: `P.MAX = 3` (ZeD_Pins.lua:25). At most three pins: per item pin one Java walk of the bags (getItemWithIDRecursiv, which also makes a HashSet), getDisplayName, two pcalls, two tostring and one joined key; per skill pin one five-field table (SkillsTab.lua:274-297); one `out` list. About 30 to 40 Java calls and ten small tables a frame at the cap. The split view key clash (two players, the same skill pinned, the entry rebuilt each frame through ZeD.tr) is real but split view is off.
- Game check: not showable in one run as a felt cost; a timing of P.stats with three item pins and a full inventory would settle it.
- Fix: not needed on its own. If the file is open anyway: add the player number to the key at :279 (`e.k .. tostring(e.id) .. ":" .. tostring(p:getPlayerNum())`).

### c37-S3 The game's page trees are kept for every piece and zoom ever opened
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PrintPage.lua:382-442 (vBuild), `V.pages` :369, :397 and :440; no removal in the file.
- Case: each piece opened in the reader at each zoom builds one tree of the game's atoms and keeps it under the one clip for the session, hidden (:392). The key is the piece and the scale to four places (:393); the reader has six zoom steps (ZeD_Reader.lua:47), so at most six trees a piece read in full, a few tens of atoms each. Bounded and slow.
- Game check: not showable in one run.
- Fix: none needed. If wanted: when `m.id` changes in vBuild, drop the other piece's keys from `V.pages` and from the clip.

### c37-S4 Small tables and strings made every frame in the pixel and plate drawing
  CONFIRMED  grade S3  lines: both
- Where: ZeD_Plate.lua:796-805 (PL.controls, one table a control a call; nine callers, none pass `out`), ZeD_Panel.lua:145-154, ZeD_Moodles.lua:490 and :553, ZeD_PadGlyphs.lua:260-271, ZeD_PixelParts.lua:353 and :482-492, as the reader lists them.
- Case: each is a few short-lived tables or one joined string a frame for a part on screen. Read and true; none is a cost a player would feel.
- Game check: not showable in one run.
- Fix: none needed. PL.controls is the one to take if any: keep the list on `des` and refill `enabled` only.

### c38-S2 Put things back: three more tables that are never swept
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PutBack.lua:87-89 and 120-122 (PB.carried), 55 and 92 (runs), 226-229 (the add wrapper)
- Case: (a) holds: a moves-only run (a game Grab) puts each item in PB.carried when the next run is made, and the entry only leaves when a main action on that same item is queued. Stale entries are ignored by the 30 s test at 123, so no wrong result, only a small table per grabbed item. (b) holds but is one run per character, replaced at the next run: nothing to fix. (c) is mostly not a leak: byMain is swept for the character on every resetQueue (244-247), which the game calls from every stopped action (shared/TimedActions/ISBaseTimedAction.lua:64), so a refused add's entry goes at the next stop.
- Game check: not worth a run.
- Fix: none needed; if S1 is touched, drop PB.carried entries older than PB.CARRY_MS in the same place (line 94).

### c38-S5 In-game sandbox: a failed defaults read is tried again on every row
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SandboxInGame.lua:233; shared/ZeD/GameCompat.lua:173-185
- Case: holds by reading: a nil from ZeD.Compat.newSandboxOptions is not remembered, so each number row would ask again on each refreshDiff (every 400 ms), and the fallback prints a line each time it throws. It does not bite on the current game: the project's note at GameCompat.lua:42-43 says SandboxOptions.new() is allowed to mods since 42.23 RC3, so the first call fills self.scratch (I did not recheck that in the jar).
- Game check: not showable in one run on 42.23.
- Fix: `if self.scratch == nil then self.scratch = ZeD.Compat.newSandboxOptions() or false end`.

### c38-S6 Save access: every list refresh marks every loaded save picture for a reload, and 42.23 rows ask for their picture every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:133-137, 223-228, 230-253; ZeD_MainMenuSaves.lua:725-733
- Case: both halves hold but are small. SA.forget marks every loaded picture stale, and each is read again from its file at its next draw (Texture.reload decodes the 256 by 256 png on the spot): once per Load opening or menu return, for the rows on show only, not per frame; reads that come from the list listener do not mark (SA._notifying). On 42.23 a row with s.thumb nil calls SA.thumb each frame: two table reads when the picture is loaded; for a save with no picture one pcall and one closure (nowMs) per row per frame, with the file looked for at most every two seconds.
- Game check: not worth a run (a frame readout while opening Load with 20 saves would show the one-time reload).
- Fix: none needed. If wanted, take the clock without a closure: `local ok, t = pcall(getTimestampMs)`.

### c38-S7 Radio extras: the "kept" table is probably not weak
  CONFIRMED  grade S3  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_RadioExtras.lua:52, 58-61
- Case: the game's table class (se.krka.kahlua.j2se.KahluaTableImpl, from the jar) is a plain map with a metatable field and no weak handling, and the project's own note says __mode is ignored (docs/reference/KAHLUA-JAVA-BACKEND.md:49). So kept holds one small entry per radio's device data opened in the session, and only when another mod overrides RWMGeneral.setInfoLines (line 56). The key is the device data, not a panel.
- Game check: not showable in one run without such a mod.
- Fix: keep the entry on the device data's owner instead, or leave it; correct the comment so nobody trusts the weak table.

### c38-S8 Small per-frame work in the reader and the prompt
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Reader.lua:216-220 and 930-933 (title and stats rebuilt), 322, 1029-1030 (setFont each frame with no test, unlike 1041); ZeD_Prompt.lua:1095 (layout each frame), 796-801 and 809 (parse, join and wrap each frame), 756-757 (two tables per entry per frame)
- Case: all as described, each a handful of small strings or tables per frame, only while a reader or a prompt is open.
- Game check: not worth a run.
- Fix: line 1029-1030 `if self.nbTitle.font ~= ef then self.nbTitle.font = ef; self.nbTitle:setFont(ef) end`; the rest can stay.

### c39-S3 The slide-out press leaves the class's pointer functions pinned on the mod's element
  CONFIRMED  grade S3  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_SideButtons.lua:212 and :219 (pressSlideOut).
- Case: Kahlua's rawget does fall through (KahluaTableImpl.rawget: key not in the table and a metatable set -> metatable.rawget(key)), so `was` holds ISUIElement's getMouseX and getMouseY and :219 writes them on the mod's element as its own fields. Same functions as before, so nothing a player can meet today.
- Game check: not showable in one run (no visible effect).
- Fix: none needed; to be exact, `e.getMouseX, e.getMouseY = nil, nil` at :219 when the element had none of its own (`local ownX = e.getMouseX ~= ISUIElement.getMouseX` before :213).

### c39-S4 The dashboard guard passes one argument and one result
  CONFIRMED  grade S3  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_StepAside.lua:642-656 (guardDash; the wrapper `function(self, a)` at :649). Not on the stable line.
- Case: true as read, one argument and one result. The game's three take at most one (ISVehicleDashboard.lua:180, :231, :403) and every caller in the game passes one. Among the mods on this PC that replace setVehicle, all take (vehicle) or (self, vehicle, ...) and none is called with more. No case found where anything is lost.
- Game check: not showable in one run.
- Fix: `c[method] = function(self, ...)` and `return was(self, ...)` on the pass-through line; `pcall(was, self, ...)` on the guarded one.

### c39-S5 A wreck's seat places are looked up again every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SeatPopout.lua:204-224 (readSeats), wholeCarScript at :192-203, called every frame from prerender at :664.
- Case: a smashed or burnt car, pop-out open: each frame the seats are rebuilt (ZeD_SeatChooser.readSeats), every seat has no place again, and wholeCarScript runs again (two gsubs, the script manager, one or two closures under pcall) with the fill loop. Small beside the seat read itself, which already asks the car about every seat each frame, and only while this pop-out is up over a wreck.
- Game check: not worth a run; a profile would not show it.
- Fix: keep it per car: `if self._wholeFor ~= self.vehicle then self._wholeFor, self._whole = self.vehicle, wholeCarScript(self.vehicle) or false end; local s = self._whole or nil`.

### c39-S6 The split-view speed strip ticks twice and raises itself every tick
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SplitSpeed.lua:175-196 (_tick on OnTick and on OnTickEvenPaused, bringToTop at :186).
- Case: the engine fires OnTickEvenPaused at the top of every update (IngameState.updateInternal, before the pause test) and OnTick as well while the game runs, so _tick runs twice an update. With one player S.wanted() is false at its first line (:43) and there is no strip, so the cost is two short calls. In split view it also calls bringToTop twice an update, which keeps the small strip over any window laid on that corner.
- Game check: not showable in one run as a cost; in split view a window dragged over the strip's corner stays under it.
- Fix: drop the OnTick line (OnTickEvenPaused alone covers both) and call bringToTop only when the strip has just been shown (`if inst:isVisible() ~= want then inst:setVisible(want); if want then inst:bringToTop() end end`).

### c39-S7 The studio leaves the controller live while paused
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Studio.lua:479 (open sets jd.activeWhilePaused = true), :493-495 (close never puts it back).
- Case: true as read. The game leaves the same flag on after its own world map (JoyPadSetup.lua:564-565, ISWorldMap.lua:1483) and its Survival Guide (SurvivalGuide.lua:259), so a player who has opened the map once is already in this state; the only effect is that pad presses reach the focused window while paused (JoyPadSetup.lua:335, :453). No harm found.
- Game check: not showable in one run as a fault.
- Fix: `ST._padWas = jd.activeWhilePaused` before :479 and `jd.activeWhilePaused = ST._padWas` in close, if tidiness is wanted.

### c40-S3 TabFill.focusables makes two closures and a table per zone on each call, and the Character window calls it every frame with a controller
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_TabFill.lua:329-350 (F.focusables; 344-345 the two closures), called from ZeD_CharacterWindow.lua:3113 (Health) and 3263 (Thermal) by way of `_buildPanelFocusables` in `content._tabStopsRefresh` (6970-6998), which runs each frame at 7304-7307 while `win._focusRing` is set and `Focus.stopsMayWait(win)` is false (a controller in use). Also RadioTab.lua:1150 and ZeD_JournalReaders.lua:1246. The function is the same on main.
- Case: a controller on, the Health tab open: each frame, for each zone in view, one table, `function() end` when the zone has no onFocus and `function() fn() end` around its fn. A few dozen small objects a frame, beside the element tables the rest of `_buildPanelFocusables` makes anyway; with the mouse the stops wait (7305-7309) and none of this runs. Real but too small to feel.
- Game check: not showable in one run in any way a player would see (a Lua memory count with a controller on the Health tab would show a small rise).
- Fix: only the safe half: `local function noop() end` at file level and `onFocus = z.onFocus or noop`. Do not pass `z.fn` itself as onActivate as the reader suggests: FocusManager calls `el.onActivate(w, el)` (Input/FocusManager.lua:1610, 1651) while a click calls `z.fn()` with nothing (ZeD_TabFill.lua:317), so the wrapper is what keeps the two alike. The real saving (not rebuilding the list when no zone changed) is the Character window's.

### c41-S2 An open card rebuilds its foot and rewraps a hidden field every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_TicketCards.lua:2489-2493 (renderCard), :1875-1990 (foot builders), :2045-2079
  (bandSpec, drawFoot), :593-602 (drawField's words)
- Case: true as read: D.footOf sits outside the `t.itemsKey ~= key` cache at :2499, so each frame of an open card
  makes the buttons (a table and one or two closures each, five at most on a staff card), their band specs and rects,
  and about a dozen tr calls; the Ask card adds a clock read. A field that is cut by the view or covered wraps its text
  again each frame. That is a few dozen small calls a frame for one open card, far below what a player could feel, and
  the reader says the same.
- Game check: not worth a run; it would not show in a frame-time capture.
- Fix: none now. Leave it unless a capture with a ticket card open points here.

### c41-S3 Two small per-row and per-frame costs in the queue
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_TicketCards.lua:349-358 (D.kindColW, called per row at :628), :977-981
  (TC.openCount), :173-179 (D.cap: a closure and a pcall); ZeD_Tickets.lua:618-624 (C.fallbackOpen);
  AdminTab.lua:421 and :561, ZeD_AdminCards.lua:622 (two calls in a row) and :739.
- Case: true as read. kindColW builds its key (three tostring, two joins, a font height) for each ticket row in view,
  10 to 20 a frame, to find the cache still good. openCount with the server part is a field read; without it, for
  staff, it is one pcall and a count of the game's ticket list each time the Admin tab's label is asked. Both are tiny.
- Game check: not worth a run.
- Fix: optional tidy only: read D.kindColW() once in TC.beginList and reuse it for the rows; `local n = TC.openCount()`
  at ZeD_AdminCards.lua:622.

### c42-S4 Every wheel opening asks the game for 31 phrases per slice
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Wheel.lua:175-187 (says), 191-196 (W.picture), asked once per slice at 318-321; new slice tables at each fill: Overrides/Wheels.lua:137-144.
- Case: true as read: TEXT_ICONS has 31 rows, two of them held back by the picture's name, so a slice that matches none asks getTextOrNull 29 times with a lower and a gsub each; an eight-slice wheel is about 230 lookups on its first drawn frame. It is once per open (the answer is kept on the slice, and the D-pad wheels skip it, ZeD_DpadWheels.lua:351), each lookup is a map read: a fraction of a millisecond on a frame where a wheel appears. Not worth a change on its own.
- Game check: not showable (nothing a player or a readout would show).
- Fix: none needed; if touched, the reader's table of the 31 phrases filled once and emptied when ZeD._trGen changes.

### c43-S3 The container light pass builds tables and closures every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:7116-7196, called at 6881. main: 7060, 6826.
- Case: two tables, the `add` closure and one pcall closure for each lit object each frame. The lit objects are the
  shown containers and the hovered one, a handful at most, not every container in reach. Lighting again each frame is
  deliberate (comment at 7167). An early exit would undo that; only the tables and closures are waste, and small.
- Game check: not showable as a felt cost.
- Fix: none needed; if touched, keep `want` and `gone` on the module and lift the two pcall bodies out.

### c43-S4 Strings built every frame only to see that nothing changed
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5970-5973 (every frame, every player, from 5673); 5716 and
  5760-5786 (only when Focus.stopsMayWait is false, so a pad in use, 6119-6121). main: 5924.
- Case: as read. The main list's key is seven tostring calls and one join a frame. On Craft and Build with a pad the
  stop list is walked each frame (CraftingCore.lua:5308, each row's element kept in state._focusCache, so boxes are
  updated, not rebuilt) and then the key is made. The reader's change for Craft (test the key first) cannot be done
  as written: the dirty test at 5719 needs the new list. Not timed; no sign of a felt cost.
- Game check: not showable as a felt cost.
- Fix: none needed; the seven parts could be compared as fields.

### c43-S5 New tables and repeated reads every frame in the list header and the two strips
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5630-5637, 5686, 3493, 3768-3769, 3835, 3856, 2260-2261.
  main: 5585, 5641, 3461, 3803, 2247.
- Case: each is there and runs each frame; each is one small table or one string. Together a few hundred bytes a frame.
- Game check: not showable.
- Fix: none needed on its own; reuse the tables if these functions are opened for another reason.

### c43-S6 Every read of the container list empties and refills the shared floor container
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:3074-3372; callers 3517 (the 500 ms read), 4064 (inReach),
  4230 (open), 7279 (_padYFaced, once per Y press).
- Case: true as a note: each call empties and refills the shared floor container and explores furniture. Its only
  cost is the one in S2.
- Game check: not showable.
- Fix: a line in the function's header; S2's fix covers the caller that matters.

### c45-S4 Evolving Traits World's own tab lays out its whole list again on every frame
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/EvolvingTraitsWorld.lua:1399 (S.render calls hostLayout each frame),
  1286-1307, 841-846 (SRC.counts), 852-895 (SRC.layout), 826-832 (visible), 1310-1320 (drawCredit), 1200.
- Case: true as read: the mod is read twice a second (789) but L is made new each frame, visible() runs three times
  a frame (1296, 856, 1319), each group filters the list again (876-878), and drawCredit asks getModInfoByID and the
  author through a new closure each frame (1314-1316). But the size is well under the reader's guess: ENTRIES has
  26 rows (line 286 on), not about 100, and there are six groups. That is about 35 item tables, three lists of up
  to 26, six group lists and a handful more: some 55 small tables a frame, only while the Traits tab of this mod
  is open. No player would feel it, and the cache the reader proposes needs five keys kept in step (the read's
  time, Find, the switch, the folds, the width), which is more risk than the saving is worth.
- Game check: not worth a run. (To see it: wrap ZeD.ModSupport.EvolvingTraitsWorld.refresh with a counter; it is
  asked five or more times a frame.)
- Fix: none needed. The cheap part, if wanted: read the mod's name and author once into two locals (they cannot
  change in a session) and pass hostLayout's counts to drawCredit, which removes one of the three passes.

### c45-S5 In multiplayer the drawing eraser sends the same removal many times
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/DRAW_ON_MAP.lua:155-168 (eraseAt), 172-203 (eraseSweep), 311-317
  (X.drawMap, each frame while held). main has the same eraseAt and eraseSweep (its differences are the paper map
  lines only).
- Case: on a server, eraser held over a shared mark the player may change. eraseAt sends the removal (163) and the
  mark stays until the server answers, so each later hit test that lands on it sends again: up to 81 tests a frame
  (1 plus 5 steps of 16), for as many frames as the answer takes. Checked what the reader left open: each send is
  one small packet (a byte and the mark's id, WorldMapClient.sendRemoveSymbol), and the server drops a repeat at
  once (WorldMapServer.receiveRemoveSymbol: the id is no longer in symbolById, return). So no desync and no wrong
  removal, only a short burst of tiny packets. The mod's own eraser (WorldMapSymbolTool_FreeHandEraser.lua:122-131)
  never sends at all: it removes by index, shared or not; ZeD's is the more careful of the two. Rare as well: dots
  drawn with the pencil are private unless shared one by one.
- Game check: not showable in one run (needs a server and a shared mark).
- Fix: optional, three lines: keep the marks already asked for on the held state (`s.asked = s.asked or {}`; skip
  when `s.asked[sym]`, set it after the send; `s.asked = nil` in release at line 297).

### c46-S3 The mirror section builds its whole layout on every frame it is shown
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Looks.lua:813-822, :745-806; the call each frame is IdentityTab.lua's section height loop
- Case: true, mlay runs every frame the Identity page shows while the character stands at a mirror. But the rows themselves are kept (LK.mirrorRows, :538), the worn lookups are one Java call each
  over at most 12 make-up kinds, and the page is up for seconds at a time with the character standing still. A few hundred small tables per frame at the worst (hair fold open).
- Game check: not worth one.
- Fix: none needed; if it is touched anyway, key it as LK.beautyHeight does.

### c46-S5 ZeD's code inside the DJ deck's update, prerender and render runs unprotected
  CONFIRMED as described, no fault today  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua:729-749
- Case: the three wrappers are unprotected, true. Every value they read was checked against the 0.4.1.1 deck and is there with the right type: LS_DJBooth.speed is a number from initialise on (:360) and is set to 0
  on close (:694, :705); buttons.arrows, vynils, switch, sB, bBR, bBL, images sSI5 to sSI7 and switchLight a to f keep their names and order (the Dec 21 change to this file is 3 lines). No throw found.
- Game check: not showable (needs a changed mod).
- Fix: optional: `local ok, e = pcall(DJ.tick, self); if not ok then ZeD.logOnce("lifestyle dj", e) end`, the same for drawPlate and draw.

### c46-S6 The Ambitions page sorts the ambition list four to five times a frame to count it
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Ambitions.lua:136-145, called at :158 (only with an ambition open), :577, :650, :800, and A.sorted at :291
- Case: true: four or five sorts of about twenty entries per frame while the page is up. Roughly 80 compares a sort, so some 400 closure calls a frame: well under a millisecond.
- Game check: not worth one.
- Fix: in A.counts loop `for _, v in pairs(A.all(p) or {}) do if type(v) == "table" and v.name and not v.disable and v.isActive then ... end end`; three lines, worth taking if the file is open.

### c47-S3 Players On Map: the player list is rebuilt and sorted every frame while the map draws
  CONFIRMED  grade S3  lines: both
- Where: ModSupport/POM.lua:61-100 (players), from X.drawMap (:127) each frame the map draws.
- Case: as read: no clock check, a pcall of pom_getPlayers (not on a client), a pcall of pom_getPlayer per player (a new
  table and a faction lookup), a new row and a sort, each frame, only while the Maps tab's map draws. In single player
  that is one player. The mod's own draw on the game's map does more per player per frame (mod 2879960936
  client/PlayersOnMap.lua:24-60: pom_getPlayer up to three times a player), so ZeD is lighter than the mod alone.
- Game check: not worth one.
- Fix: none needed; if touched, keep `out` for 100 to 250 ms.

### c47-S4 Minimal Hotbar and Minimal Sidebar read the mod's options every frame per belt
  CONFIRMED  grade S3  lines: MinimalSidebar both (identical in main); MinimalHotbar 1.2 only
- Where: ModSupport/MinimalHotbar.lua:52 (near calls value("hoverPad", 2) outside the half-second read at :58-66);
  ModSupport/MinimalSidebar.lua:134 and :139 (S.enabled and S.speed, each options() plus two more pcalls: six a frame a belt).
- Case: true each frame while the belt draws with the mod on; each call is a table lookup under pcall, a few
  microseconds in all. Nothing a player would feel.
- Game check: not worth one.
- Fix: optional: add `reach = REACH[value("hoverPad", 2)] or 60` to MinimalHotbar's `opt` and read it in near; give
  MinimalSidebar the same half-second read.

### c47-S6 Small work done each frame that could be done on change
  CONFIRMED  grade S3  lines: SkillRecoveryJournal, Workbench and OneEyedTrait both; LocationHeader and NitroBooster 1.2 only
- Where: ModSupport/SkillRecoveryJournal.lua:270-286 and :373 (wordRows twice a frame); ModSupport/LocationHeader.lua:62-66
  through MapsTabExt.lua:709 and :754; ModSupport/LifestyleHobbies_Workbench.lua:1196 and :1295 (WB.startState);
  ModSupport/OneEyedTrait.lua:179-185; ModSupport/NitroBooster.lua:58-67.
- Case: each runs per frame as said and each is small (a handful of tables and text lookups; OneEyedTrait on the main
  menu only; the workbench window is open rarely). Location Header's own cost per call could not be read (mod not here).
- Game check: not worth one.
- Fix: none needed. If Location Header is touched, keep X.place's answer for 250 ms.

### c48-S6 ThisIsYourLife: `Z.ready()` rescans the active mod list on every call
  CONFIRMED  grade S3  lines: both
- Where: ThisIsYourLife.lua:64 (Z.ready calls modOn(), a walk of getActivatedMods with tostring and gsub per mod),
  used each frame at :359 (drawDesc) and on presses at :160, :287, :298, :334, :372.
- Case: the file returns at :52-55 when the mod is off, so past that line modOn() can only say yes. One list walk
  a frame on the town list, at the main menu only. Harmless, and a one-word cut.
- Game check: not showable.
- Fix: drop `modOn() and` from Z.ready.

### c48-S7 SPNCC.openTab's tick can throw forever
  CONFIRMED  grade S3  lines: both
- Where: SPNCC.lua:1193-1210 (tick: strip:onMouseDown at :1201, the remove and the 60-try limit at :1204-1205).
- Case: the shape is as described: a throw from the press leaves the tick on OnPreUIDraw for the session, since
  the try limit is tested after it. I found no way for the tab strip's press to throw today, so it is latent.
- Game check: not showable in one run.
- Fix: `local ok = pcall(strip.onMouseDown, strip, z.x + 2, z.y + 2); done = true`.

### c48-S8 TIYL stand-ins cover exactly today's calls
  CONFIRMED  grade S3  lines: both
- Where: TIYL_Journal.lua:400-412 (J.install: `SJ.new = function(cls, playerIndex, archive)`), :371-394 (J.Proxy);
  TIYL_Milestone.lua:119-131 (N.Proxy).
- Case: the stand-ins answer exactly what the mod's 0.2.0 calls on them (its TIYLSurvivorJournal.lua:1897, :1919,
  :2141: new(playerIndex, archive), initialise, addToUIManager, setVisible, getIsVisible, bringToTop,
  removeFromUIManager: all covered). Nothing fails today; only a mod update could add a call.
- Game check: not showable in one run.
- Fix: optional: pass `...` through in SJ.new, and give each Proxy's metatable a fallback that returns a no-op
  function for an unknown name.

### c49-S3 Weak tables do nothing in Kahlua: TV and Radio ReInvented's stand-ins are kept all session
  CONFIRMED  grade S3  lines: 1.2 only
- Where: MS/TVRadio_ReInvented.lua:32, 39-43; MS/VehicleClaims.lua:40, 56-58. Neither file is in main.
- Case: true that __mode does nothing: se.krka.kahlua.j2se.KahluaTableImpl.setMetatable only stores the table (javap), no weak map. stands[dd] keeps one small table (the set's object, its device data, a clip that is shared by the class) per TV shown on a ZeD set since Lua loaded; a chunk loaded again gives a new entry. A handful a session, each holding two game objects. readAt is keyed by the game's dash, one per player: no growth, only the comment is wrong.
- Game check: not showable in one run in any way a player would see. Countable from Lua only by adding a counter.
- Fix: TVRadio_ReInvented: `local stand; ... if not stand or stand.deviceData ~= dd then stand = setmetatable({ device = dev, deviceData = dd }, { __index = C }) end` and drop the table. VehicleClaims: drop the __mode and fix the comment.

### c50-S2 Work redone every frame in the override draws (each only while its screen is up; the death screen already keeps its result)
  CONFIRMED in part  grade S3  lines: both
- Where: PostDeath.lua:435, :501; Sleeping.lua:73-85; Fishing.lua:83-130; TextScale.lua:328-340
- Case: the reader's "no cache in any of the four" is wrong for the death screen: ZeD.Atoms.wrapText (Atoms.lua:2211-2239) keeps its result by font, width and text, so recordRows only builds small row tables each frame. What does repeat each frame: eight small tables a digit for three or four digits (asleep); one string.format, one texture lookup and a few hundred drawRects (fishing, the line out, the picture is 360 wide; those draws are the picture and cannot be cached as tables); one split and one measure a word (an empty, unfocused multi-line note box). None runs in ordinary play, and each is a small part of a frame. Not worth a change on its own.
- Game check: not worth a run.
- Fix: none needed; if a builder is there anyway, move Sleeping's offsets to one file-level table.

### c51-S2 Every stored log line scans the whole ring
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/server/ZeD/ZeD_ServerAdmin.lua:149-164.
- Case: true as read: every stored line walks up to 2000 rows. It runs once per log line, never per frame. The most lines
  the commands allow are about 2 a second per player (the container report, TOOK_MS 500), and vehicle lines are held to 30 a
  minute per player, so even 30 busy players are near 60 walks a second. Not timed. Not worth a change unless a server
  timing shows it; the B2 fix does not change this cost.
- Game check: not showable in one run.
- Fix: none now. If ever: a count per account kept beside the ring, and the walk only once the count is at the share.

### c51-S3 HideWorldMap can fall through to the game's function with no game map made
  CONFIRMED  grade S3  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/WorldMap.lua:141 and :148 (main: :127 and :133).
- Case: true as read: with ZeD's map not unfolded and the game's map never made, Hide reaches the game's function, which
  calls ISWorldMap_instance:close() on nil (ISWorldMap.lua:1574-1579). The game's own three callers test the instance first
  (ISWorldMap.lua:1588, 1616, 1724). The two installed mods that call Hide (Click to Walk, Project Writing) do it from
  inside the game's own map, where the instance exists. The game alone throws the same way if Hide comes before any Show,
  so ZeD only widens when that can happen. No caller found.
- Game check: debug console in a fresh session, map never opened: `ISWorldMap.HideWorldMap(0)` gives one error.
- Fix: `if not ISWorldMap_instance then return end` before the last `return _origHide(playerNum)` (line 148). Optional.

### c52-S1 X.fitEntry formats a color key string every frame for every ZeD text box
  CONFIRMED  grade S3  lines: both
- Where: Scale.lua:429, called from client/ZeD/Overrides/TextScale.lua:360. One string.format and one or two joins a frame for each zedEntry box on screen (one to three). Real, too small to feel. The comment is wrong rather than the speed. The reader's compare is right if anyone is there anyway.

### c52-S2 mcFrame makes a new closure for pcall on every UI frame
  CONFIRMED  grade S3  lines: both
- Where: Scale.lua:926-929. One closure, one pcall and two Java calls a frame. Not worth its own change.

### c52-S3 The zoomed font stand-in builds a new function on every method lookup
  CONFIRMED  grade S3  lines: both
- Where: Scale.lua:1016-1029. The wrapper is only made for a method other than getLineHeight; the game's Lua asks nothing else of a role font's stand-in. A rawset is a tidy-up.

### p6-S3 The tab speed work is on 1.2 only
  CONFIRMED  grade S3  lines: stable only (fixed on 1.2)
- Where: main Atoms.lua, ZeD_TabFill.lua, ThermalTab.lua, EquipmentTab.lua, ZeD_HairBeard.lua, IdentityTab.lua, shared Tr.lua against bridges-12 c38a720ce, f02ea4e19, b49c55139, f002e6adf, 5a53b62e7.
- Case: the five commits are on bridges-12 only and none is a fix (each says "the same picture, draw for draw"). One slip in the reader's entry: all five are dated Dec 10, not "Dec 17 to 21". Main's 397c7464c Headphones fix is intact in v12's F.row.
- Game check: not showable as a fault.
- Fix: none for stable; they arrive with 1.2.

