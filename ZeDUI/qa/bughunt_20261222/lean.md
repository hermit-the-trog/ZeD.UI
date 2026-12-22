# Dead code and lean changes

For each lot: what the reader proposed, then what the second look said of it. Where they disagree, the second look is right.

## c01

Proposed

- c01-L1 AnimalsData.lua:26-27, 253-261, 442-446, 722-747: never used anywhere in the mod or the tools:
  AD.PERK_NAME, AD.PERK_LABEL, AD.getDaysSurvived, AD.getBabies, AD.ACTION_ICONS, AD.BUILD_ICONS,
  AD.ZONE_ICON_ON, AD.ZONE_ICON_OFF. Delete.
- c01-L2 AnimalsData.lua:37-77 (VISIBILITY): 24 of the 34 rows are never asked for; only weight_rough,
  health_num, production_state, last_milked, pregnancy_yn, pregnancy_bar, mating_calendar, acceptance_num,
  disorder_severe and disorder_all are. Rows such as male_warning = 5 and trough_levels = 7 say a gate the tab
  does not apply (it shows both to everyone). Delete the unused rows, or apply the gates if they were meant.
- c01-L3 AnimalsAlertPoller.lua:71-81 and AnimalsData.lua:223-240 walk the same `cell:getAnimals()` list two
  ways: the poller with an iterator because "the list is a LinkedList, slow by index", AD.nearby with
  `list:get(i)` once a second. Use the iterator in both (one small shared helper).
- c01-L4 AnimalsAlertPoller.lua:34 (AP.CACHE) and :420-424 (AP.stop) are never used. :235 "Unnamed Zone" is
  English in code; use a text key.
- c01-L5 AnimalsAlertPoller.lua:263-269: the comment says the roof count is "the count its own zone window
  shows", but that window shows `getRoofAreasConnected()` (game ISDesignationAnimalZoneUI.lua:334) and the code
  reads `getRoofAreas()` over the zone's own W x H. The ratio is sound for one zone; correct the comment (or use
  the connected count and the connected area, as animals and troughs already are the connected ones).
- c01-L6 AnimalsData.lua:173: `getText("IGUI_AnimalType_" .. atype) or atype` never falls back (getText gives
  the key back, not nil), so a mod's animal with no such text shows the raw key. Use getTextOrNull.
- c01-L7 AnimalsData.lua:104, 125: getHunger and getThirst make a closure on every call (every roster row,
  every frame); `pcall(stats.get, stats, CharacterStat.HUNGER)` does the same without one.
- c01-L8 AdminTab.lua:174, 190 ask the role directly (`cap(p, ...)`) while the More tools rows at :207 ask
  ZeD.Admin.can, which also honors the QA capability set; one way for all three keeps QA runs true to the
  list. :372 `local L = {}` is thrown away on the home screen (minor).
- c01-L9 AnimalsStressInference.lua:7 still says "PZ 42.16"; the `player` argument of SI.inferSources is unused.

Second look

c01-L1: dead. AD.PERK_NAME, AD.PERK_LABEL, AD.getDaysSurvived, AD.getBabies, AD.ACTION_ICONS, AD.BUILD_ICONS, AD.ZONE_ICON_ON, AD.ZONE_ICON_OFF have no use anywhere in v12\42 or v12\ZeDUI\tools (only their own definitions at AnimalsData.lua:26-27, 253-261, 442-446, 722-747).
c01-L2: dead in part, count wrong. VISIBILITY has 28 rows, not 34; 10 are asked for (the ten the reader names) and 18 never are. No canSee call uses a computed key.
c01-L4: dead. AP.CACHE (AnimalsAlertPoller.lua:34) and AP.stop (:420-424) have no use in v12\42 or the tools.
c01-L9: the `player` argument of SI.inferSources is unused in the body; callers still pass it (AnimalsTab.lua:2955, tools/qa/vx_world.lua:997, 1041, 1070), so drop it only from the signature, or leave it.

## c02

Proposed

- c02-L1 AtomExtensions.lua: dead atoms, no caller in the mod, the tools or the add-ons: recessedPanel (:80), raisedPanel
  (:101), drawAccentRing (:128, and it would pass a nil alpha for a colour with no a), drawPillButton and _pillOn
  (:645-656; the Nov 20 complexity audit already said delete), drawContextPointerUp (:779), drawBumper (:801, two
  tables a call). drawGroove (:447) is called by nothing in the mod (only a QA gallery tool wraps it). About 120 lines.
- c02-L2 Appliances.lua:269-283 guardWindowCheck: game 42.23 has the same test itself (ISEntityUI.lua:338,
  `_entity == nil or _entity:getSprite() == nil`); 42.22 did not. The wrap is dead weight on 42.23 and wraps a game
  function for every player whatever the appliance switch says. Remove it once 42.22 is no longer supported.
- c02-L3 AnimalsTab.lua: `getText("IGUI_AnimalType_" .. atype) or atype` is written ten times (1262, 1362, 1457, 1501,
  1554, 1849, 1888, 1924, 2777, 3375) and its fallback can never run (getText returns the key, not nil). One helper
  with getTextOrNull, as ObjectCardHutch.lua:204 and MechTrailer.lua:139 already do with txt(key, fallback).
- c02-L4 AnimalsTab.lua: the species line, the three Food / Water / Roof bars and the male warnings are written twice,
  1448-1505 (drawZoneSummary) and 1840-1892 (drawZoneInfoBand), and have started to differ (gaps of 4 and 6 units,
  focus ink in one only). One helper; the species string could be built once per poller refresh, not per frame.
- c02-L5 AnimalsTab.lua: "end the zone edit" exists three times (navigateBack 302-306, cancelRename 799-803,
  AT._endZoneEdit 234-243) and onClick 4107-4142 repeats AT.zoneAct's cases without its guards (a click on the zone's
  name while the Remove question is up starts a rename with both flags on; the question comes back after Save).
  Route the mouse through AT.zoneAct(win, id, false) and keep one ending.
- c02-L6 AnimalsTab.lua:196 and :269: state.prevView is written on every navigate and read nowhere ("for back-button
  navigation"); navigateBack works from view and submode. Delete it (or use it for c02-B6).
- c02-L7 AnimalsTab.lua:2130-2135, :1335, :3503-3504 (zoneClipHas, inView, the butcher's my test): ZeD.Atoms.mouseIn
  already bounds hover by the stencil in force (ZeD_Surface clip), so these second tests repeat it. Low value; only
  worth taking out with L5.

Second look

c02-L1: dead. recessedPanel, raisedPanel, drawAccentRing, drawPillButton (and its _pillOn), drawContextPointerUp and drawBumper appear only at their own definitions in v12\42 and v12\ZeDUI\tools; no hit in the add-on folders (ZeD-Casualties, ZeD-Loadouts, ZeD-QuickLoot) either. drawGroove: no caller in the mod; still wrapped by the QA tool ZeDUI/tools/qa/gallery_journal_kills.lua:153-165 (it saves and restores the function, and would wrap a nil if the atom were deleted) and named in a comment at shared/ZeD/Tokens.lua:1311.
c02-L6: state.prevView is dead in the mod (written at AnimalsTab.lua:196 and :269, read nowhere in v12\42), but four QA tools save and restore it (ZeDUI/tools/qa/bx_farm.lua:582 and :1626, oca_tab.lua:799 and :1563, rp_pics.lua:668, gallery_v3_zed.lua:487); deleting it is harmless to them (they would copy nil).
c02-L2: not dead, redundant on 42.23: the game's ISEntityUI.lua:338 now has the same nil-sprite test; the wrap at Appliances.lua:270-281 still runs on every call.
c02-L3: the `or atype` fallback can never run (getText returns the key, never nil): confirmed.

## c03

Proposed

- c03-L1 Atoms.lua:221, 234, 734, 774, 1219, 1380: `drawHeading`, `drawStat`, `drawGradientBar`, `drawBarSegs`, the `drawStatusRing` alias and `hoverBoxPlace` have no caller in the mod (only QA sims that stub them or check they are gone). Delete.
- c03-L2 Atoms.lua:1289-1344: the `ZeD_Tooltip` class is never made anywhere (it is only named in the TextScale class list and QA tools). Delete it and its name in Overrides/TextScale.lua:268.
- c03-L3 Atoms.lua:1551-1559: `requestBalloon` and the `r.kind == "content"` branch have no caller in the mod; 63 `ZeD.Atoms.HINT_MS`, 1473 `_padReady` and 1528 `_autoRequest` are exported and never read. Delete.
- c03-L4 Atoms.lua:2080-2082: the comment about the least room a player's part needs sits 60 lines above the line it describes (`ZeD.SPLIT_MIN_W, ZeD.SPLIT_MIN_H` at 2143), with the fixing code between. Move it down.
- c03-L5 Balloon.lua:47, 123, 691: `B.CHECK`, `B.CROSS`, `B._charEnd` and `B._dismissed` are exported and read nowhere. Drop the exports.
- c03-L6 BuildingTab.lua:628: `for i = math.max(1, before), #after` looks again at the last action that was already queued; it should start at `before + 1` (goes away with the change in B1).
- c03-L7 BuildingTab.lua:337: `local containers = CC.gatherDetail(...)` is never read; 65-66: `element` and `recipe` are the same object kept under two names on every entry; 737: a new closure for CC.logicScan each frame (make it once per window).
- c03-L8 ContainerControls.lua:919 and 925: `not inv:isEmptyOrUnwanted(playerObj)` is asked twice in a row in buildWorld; keep it in a local.
- c03-L9 ContainerControls.lua:1407: `CT.drawHint` is an empty function still called through a pcall every frame (InventoryRenderer.lua:389 and 4106). Remove the call and the stub. 738-742: `LITE_DROP` is empty, so liteTrim walks the list and trims nothing.
- c03-L10 ContainerControls.lua:82-83 and ContainerGates.lua (G.frame): two OnPreUIDraw frame counters doing the same job; one shared counter would do (B6 could use it too).
- c03-L11 ContainerControls.lua:1149: `cc.hits, cc.arrows, cc.strips = {}, {}, {}` three new tables every frame for each list, thrown away when the band is on its tape; make them only on the frames the band is drawn for real.

Second look

Checked with a whole-word grep over `v12\42` and `v12\ZeDUI\tools` (and the sibling add-on repos under mods\, which name none of them).
c03-L1 drawHeading, drawStat, drawGradientBar, drawBarSegs, drawStatusRing, hoverBoxPlace: dead. Only their definitions (Atoms.lua:221, 234, 734, 774, 1219, 1380). Tools name three without calling them: tools/qa/tab_fill_sim.lua:361 (checks drawGradientBar is gone from the Thermal file), tools/physpx/test_cards.py:18 (stubs drawStatusRing), tools/qa/coroner_sim.lua:181 (stubs hoverBoxPlace).
c03-L2 ZeD_Tooltip: dead (no `ZeD_Tooltip:new` anywhere). Named in lists that test `type(c) == "table"` first: Overrides/TextScale.lua:268, tools/qa/perf_census.lua:161, tools/qa/zedqa_cov_input.lua:99, tools/qa/rt_strain.lua:63; a comment in tools/qa/pad_tips_sim.lua:52. Take the name out of those lists with it.
c03-L3 requestBalloon and the `r.kind == "content"` branch (Atoms.lua:1551-1559): dead; tools/qa/fast_loot_sim.lua:90 only stubs it. ZeD.Atoms.HINT_MS (63), `_padReady` (1473), `_autoRequest` (1528): dead exports (CT.HINT_MS at ContainerControls.lua:1080 is another field).
c03-L5 B.CHECK, B.CROSS, B._charEnd, B._dismissed (Balloon.lua:47, 123, 691): dead exports; the locals CHECK and CROSS are still used at Balloon.lua:531.
c03-L7 `local containers` (BuildingTab.lua:337): never read, dead (keep the call, drop the local).
c03-L9 CT.drawHint: an empty stub still called at InventoryRenderer.lua:390 (ccHint, used at 4106); remove the call and the stub together. LITE_DROP is empty and liteTrim trims nothing, but tools/qa/loot_kiss_sim.lua:142 checks for the text `local LITE_DROP = {}` and CT._liteTrim is "the test sim's way in" (ContainerControls.lua:746): still used by that sim, change the sim with it.

## c04

Proposed

- c04-L1 ContextMenuRegistry.lua:1202-1283 and 1325-1351: Registry.getMetaFor and its five formatters (fluid, food, weapon, clothing, literature) have no caller in the mod; the target card they fed is gone (ZeD_ContextMenu.lua:465 "card removed"). The only call is a QA check that it answers (ZeDUI/tools/qa/rt_menus.lua:344). About 110 lines to remove with that check. safeCall and firstInventoryItem stay (getTargetDisplay uses them).
- c04-L2 ContextMenuRegistry.lua:1117-1142: Registry.isPinned and Registry.togglePin have no caller (rt_menus.lua:480 says FEATURE_MAP already lists togglePin as dead). No control sets a pin, yet getPinsModData writes an empty ZeD_PinnedContextIds table into each player's mod data on the first menu, and ZeD_ContextMenu.lua:67 asks getPinnedIds() with no player, so in split screen every strip reads player 1's pins. Either drop the pins (applyPins keeps its grouping) or pass the menu's player at line 67.
- c04-L3 The lazy fill of a submenu is written three times and has drifted: Registry.childrenOf (ContextMenuRegistry.lua:1015-1029), ZeD_ContextList.lua:262-275 and ZeD_ContextMenu.lua:658-677. Only the registry's runs bugDown (the Debug rows' bug icon). Have the two menus call Registry.childrenOf.
- c04-L4 ContextMenuRegistry.lua:321-322 (1.2 line only): since the Dec 21 name cache, Registry.DEBUG_LOG_UNKNOWN_CATEGORIES prints nothing for a name seen before the flag was flipped (the kept group returns first), against the comment at 121-123. The icon flag was given a way through (line 543); the group flag was not. Either mirror it (keep unknowns apart from real ACTION) or say in the comment to call resetTranslatedCaches() first.
- c04-L5 ContextMenuRegistry.lua:1518: for a world target the second return is `getTexture` or else `getSprite`. IsoObject has no getTexture and the caller only draws a thing with getWidth, which an IsoSprite lacks (javap), so a world heading never has a picture and the sprite is fetched for nothing each call. Return nil there, or the sprite's texture by name as objectIconOf does (739-740) if a picture is wanted.
- c04-L6 ContextMenuRegistry.lua:940: the option's own onSelect runs in a pcall whose error is dropped, and both menus pcall def.onFire again. When a mod's handler throws, the click does nothing and no line is logged anywhere. Keep the pcall, print the error once (ZeD.logOnce with the option's name); it turns a "ZeD broke mod X" report into one with the cause in it.
- c04-L7 CookingTab.lua unused leftovers: `local CC` at 1008 and 1521, `local C` at 1211, CAT.order (built and sorted at 168 and 187, never read), d.recipes (170, never read), s.loaded (198), and `if result then` at 178 is always true (fullType returns a string).
- c04-L8 ContextMenuRegistry.lua:1475-1479: the same two-line comment written twice. makeActionDef's fourth argument, target (800), is only handed down to itself and never read.

Second look

c04-L1: dead in the mod. Registry.getMetaFor has no caller in v12/42 (Molecules.lua:4377 is a comment); the five formatters are called only from it. The one call is QA's check at ZeDUI/tools/qa/rt_menus.lua:344, which goes with it.
c04-L2: dead. Registry.isPinned and Registry.togglePin have no caller in v12/42 or ZeDUI/tools (every other isPinned and togglePin found belongs to CraftingCore, WindowHalves, ZeD_Pins or MapsTab). getPinnedIds is still used at ZeD_ContextMenu.lua:67, with no player, as the reader says.
c04-L7: dead. CAT.order is only written and sorted (CookingTab.lua:168, 187), d.recipes only written (170), s.loaded only set (198); no reader in v12/42 or the tools. `local CC` at 1008 and 1521 and `local C` at 1211 are not used in their functions. `if result then` at 178 is always true (fullType always answers a string).
c04-L8: dead. makeActionDef's fourth argument (ContextMenuRegistry.lua:800) is only passed on to itself (957, 1023, 1098); the inner functions use their own `_target`.

## c05

Proposed

- c05-L1 42/media/lua/client/ZeD/CraftingCore.lua:1366-1368: output types read getFullType only, which the game's script Item does not have (its class file carries getFullName, not getFullType), so every outputDefs[i].validTypes is empty; ObjectCardPreview.lua:163-166 already works around it. Use getFullName as the inputs do, then drop the workaround.
- c05-L2 42/media/lua/client/ZeD/CraftingCore.lua:809-820: CC.carryStatus has no caller anywhere in the tree (grep); the comment keeps it "for a caller with two lists". Remove it.
- c05-L3 42/media/lua/client/ZeD/CraftingCore.lua:1100, 1112: CC.togglePin writes win[dirtyKey] ("filterDirty" from 4986, 5115, 5397), a field on the window nothing reads; the callers set state.filterDirty themselves. Drop the argument and the two writes.
- c05-L4 42/media/lua/client/ZeD/CraftingCore.lua:1716: the default count key is "ZeD_CraftCount"; every other place uses "ZeD_CraftCounts". It only applies when a config has no countKey (the Journal, which does not count), but a future caller would read an empty table.
- c05-L5 42/media/lua/client/ZeD/CraftingCore.lua:2894 and 2923: CC.getTopFrequent is called twice with the same arguments in one section rebuild; keep the first list.
- c05-L6 42/media/lua/client/ZeD/CraftingCore.lua:1844, 3758 and CraftingTab.lua:370: comments still say "every CONTAINER_INTERVAL (90) calls" and "every 90 frames"; the timer is CONTAINER_MS = 1500 ms (line 51).
- c05-L7 42/media/lua/client/ZeD/CraftingCore.lua:5722-5723: the comment says the strip is walked "in the card's order"; it is walked by center alignment (see c05-B1).
- c05-L8 42/media/lua/client/ZeD/CraftingCore.lua:4028-4035: CC.shortSkillText (a pcall, a closure and a string build) runs every frame for an open recipe short of a skill; the answer changes only with the recipe or a level, so it can sit on rd.
- c05-L9 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5765 (and ZeD_CharacterWindow.lua:7044), noted while tracing c05-B1, not in this lot: the scroll key reads lg.y and lg.h from state._listGeo, which holds viewY, viewH and totalH (CraftingCore.lua:2994), so those two parts of the key are always 0.

Second look

c05-L2: dead in the mod (no caller of CC.carryStatus in v12/42); still named at ZeDUI/tools/qa/craft_rows_perf_sim.lua:141
(the sim cuts the function out of the file by name; take the name off that list with the function) and stubbed at
ZeDUI/tools/qa/alt_tab_gaps_sim.lua:348.
c05-L3: dead (win.filterDirty is written at CraftingCore.lua:1100 and 1112 and read nowhere in v12/42 or v12/ZeDUI/tools;
the three callers at 4987, 5116 and 5397 set state.filterDirty themselves).
c05-L1 (not a dead-code claim, checked in passing): the game's zombie.scripting.objects.Item has getFullName and no
getFullType (javap), as the reader says.

## c06

Proposed

- c06-L1 EquipDoll.lua:876, 878, 1186-1205, and the `av = {...}` triples at 121-146: leftovers of the leader lines. `_equipDollLines` is always an empty table, so the loop at 1191-1204 can never run; `_equipDollDot` and `av` are read nowhere else. Each frame still makes the empty table and sets and clears a stencil on the overlay layer. Change: drop them; renderLines becomes `if win._equipDollClip then D.drawHint(layer, win, win._equipDollHintCand) end`.
- c06-L2 EquipDoll.lua:1214 (D.drawHint): the `st` and `clip` parameters are unused ("kept for callers") and the one caller is line 1206. Drop them.
- c06-L3 EquipDoll.lua:1044-1049 (D.dpad): the "toward its band" branch looks for small-slot stops, which exist only while the bands show, and line 1043 has already returned in that case. Dead branch (medium confidence); remove.
- c06-L4 EquipDoll.lua:289-294 and 1070-1076 against EquipmentTab.lua:279-289: the same "where is this worn" and location clean-up written twice. Export one (D.wearLoc) and use it in ZeD.EquipmentTab.fits.
- c06-L5 EquipmentTab.lua:1000-1014, 925-937, 1894-1898, 2141: `_drawDefenseDashboard`'s `bodyOnly == false` branch has no caller (its own comment says so). The measure adds a header height that render subtracts again, and draw is called with `drawY - headerH` to undo it. Drop the parameter and the header height from all three.
- c06-L6 EquipmentTab.lua:1286-1287 against 1305-1307 (_beltSlots): the comment says a folded group shows only the filled slots; the code returns every slot and never reads `expanded`. Fix the comment and drop the parameter (callers at 1948 and 2123).
- c06-L7 EquipmentTab.lua:1939: dead guard. When the doll view is on, lines 1922-1927 have already gathered whenever `_equipDollData` is nil, and this second gather leaves out the bands argument that line 1925 passes. Remove.
- c06-L8 EquipmentTab.lua:1544-1568 (_handleAction): reached only from the first-frame stand-in zones in ZeD_CharacterWindow.lua:2430-2438, 2591-2620 and 5983-6001; the card's own buttons do the real work, a doll slot's selection never resolves there (it is looked up in the list's groups), and the stand-in zones are never cleared once made. A candidate to remove together with those stand-ins (low confidence: the window file's reader should confirm).
- c06-L9 EquipmentTab.lua:1200: the both-hands words are fetched and trimmed with two gsub calls every frame the row shows. Keep the trimmed words per language (the wordsEpoch pattern the doll uses).
- c06-L10 EquipDoll.lua:886: Events.OnClothingUpdated.Add has no reload guard, so a debug reload of the file adds a second handler (DrawTape.lua:399 guards its own with DT._hooked). Add the same guard.
- c06-L11 ExtraContainers.lua:96-97: a provider that throws is skipped with no word in the log, every rebuild. The World window's floor fills print theirs. Log it once per provider id (ZeD.logOnce), so an add-on's author can see why a container is missing.
- c06-L12 ZeD_CharacterWindow.lua:4994-4995: `win._equipBodyFigure` and `win._equipCardH` are set and read nowhere (Equip tab fields kept in the window file). Remove.

Second look

c06-L1: dead in the mod (`_equipDollLines` is always `{}` at EquipDoll.lua:876, so the loop at 1191-1204 never runs; `_equipDollDot` is read only inside that loop; no code reads a slot's `av`). Two QA scripts still read `_equipDollLines` with an `or {}` fallback: ZeDUI/tools/qa/zedqa_doll.lua:53 and zedqa_doll_v4.lua:243. They keep working after the removal and report 0 lines.
c06-L2: the `st` and `clip` parameters of D.drawHint are unused; one caller (EquipDoll.lua:1206).
c06-L3: only half dead. The search inside the branch at EquipDoll.lua:1044-1049 can find nothing (small-slot stops exist only while the bands show, and :1043 has returned by then), but the branch's `return false` is what makes Left from the left column and Right from the right column leave the doll. Removing the whole branch would let those presses fall to "across the figure" and move the focus the wrong way. Keep `if (def.side == "L" and dir == "left") or (def.side == "R" and dir == "right") then return false end`.
c06-L5: dead (`_drawDefenseDashboard` has one caller, EquipmentTab.lua:2141, and it passes true).
c06-L6: the `expanded` parameter of `_beltSlots` is never read; callers at 1948 and 2123.
c06-L7: dead (D.gather always returns a table, and :1922-1927 has gathered whenever the doll view is on and the data is nil).
c06-L8: still used at 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:2614 and :5998, and by QA at ZeDUI/tools/qa/mp_verify.lua:40 (and named in ZeDUI/tools/qa/FEATURE_MAP.md:165). Not dead; removal needs the window file's reader and a change to that QA script.
c06-L12: dead (`win._equipBodyFigure` and `win._equipCardH` are set at ZeD_CharacterWindow.lua:4994-4995 and read nowhere in v12/42 or v12/ZeDUI/tools).

## c07

Proposed

- c07-L1 42/media/lua/client/ZeD/ForagingTab.lua:1187-1197: a hand-written cut-to-fit loop that measures the name one character shorter at a time, every frame, for each long name. Use `ZeD.Atoms.truncateText(find.name, T.fontF2, nameMaxW)` (cached), as FishingTab.lua:556 and FishingWall.lua:223 do.
- c07-L2 42/media/lua/client/ZeD/ForagingTab.lua:24 and :1426, :1452: `ZeD.ForagingTab = {}` (not `or {}`) and a module-local `_origSpotIcon` as the keep-once guard. The comment "a reload never wraps the wrapper" does not hold for a reload of this file: the local is nil again and the table (with `_switches` another file filled, and `_findQueues`) is thrown away. Keep the flag on the game's table as the other files in this lot do (`ISSearchManager._zedForageSpot`), and use `ZeD.ForagingTab = ZeD.ForagingTab or {}`.
- c07-L3 42/media/lua/client/ZeD/ForagingTab.lua:147-162: getZoneName and getZoneKey are the same lookup twice. One function, two results (see S2).
- c07-L4 42/media/lua/client/ZeD/ForagingTab.lua:754 and :884-889: the comment says the focus matchers are at module level so "nothing allocated per frame", but the disclosure head makes a new function, a `{ focus = {} }` and a zone table every frame. Add `local function _isDisclosureEl(el) return el.isDisclosure end` beside the other two, or drop the comment.
- c07-L5 42/media/lua/client/ZeD/ForagingTab.lua:1142: `maxH` is passed (line 1326) and never read. Drop the parameter.
- c07-L6 42/media/lua/client/ZeD/FishingTab.lua:469-473: `mmss` is never called. Delete. 42/media/lua/client/ZeD/FishingWall.lua:37: `nowMs` is never called. Delete.
- c07-L7 42/media/lua/client/ZeD/FishingLog.lua:545: `L.castAt` is written at every cast and read nowhere in the mod. Delete the line.
- c07-L8 42/media/lua/client/ZeD/FlyerMap.lua:84: the stored far edges are x2 + 1 and y2 + 1, so the test should be `<` on those two, not `<=` (a character standing exactly on the next tile's edge counts as inside; harmless, one character each).

Second look

c07-L6 `mmss` (FishingTab.lua:469): dead (the definition is the only hit in `v12\42` and `v12\ZeDUI\tools`).
c07-L6 `nowMs` (FishingWall.lua:37): dead (the definition is the only hit in that file; it is a file local).
c07-L7 `L.castAt` (FishingLog.lua:545): read nowhere in the mod, but still used at ZeDUI/tools/qa/fishing_tab_sim.lua:366 (`ok(L.castAt == clockMs, ...)`) and named in ZeDUI/tools/qa/FEATURE_MAP.md:812. Deleting the line means dropping that check and editing that row.
c07-L5 `maxH` (ForagingTab.lua:1142): dead parameter (never read inside drawFindsRows).

## c08

Proposed

- c08-L1 HealthTab.lua:32: `ZeD.HealthTab = {}` wipes the module, so the guards further down that read as if it survives do nothing: `ZeD.HealthTab.extras or {}` (:514), `_reequip or {}` (:1760), `_reequipHooked` (:1866). On a Lua reload OnPlayerUpdate and OnGameStart (:1538, no guard) get a second handler. Use `ZeD.HealthTab = ZeD.HealthTab or {}` as IdentityTab.lua:31 does, or drop the three guards.
- c08-L2 The same "which part is under x, y" test three times: HealthTab.lua:1019-1031 (pressAt), :1063-1078 (takeDrop) and ZeD_CharacterWindow.lua:3044-3063 (_healthTreatAt). One `ZeD.HealthTab.partAt(win, x, y)` for all three.
- c08-L3 Identity tab header leftovers: IdentityTab.lua:1707-1708 (`tabHeaderH = 0`, `_identityFigureZone = nil` every frame), :1779-1783 (`_identityGridScrollZone` built each frame, read only by a fallback that cannot run since IdentityTab.focusables always exists), :1954 (`el.isDisclosure`); with them ZeD_CharacterWindow.lua:3284-3302 (_buildIdentityDisclosureFocusable always returns {}), :3311-3336 (_buildIdentityGridScrollFocusable) and the click branch at :6201. Remove together (three QA scripts under ZeDUI/tools/qa still name these fields: gallery_v1_c3_a.lua, zedqa_cohesion_walk.lua, zedqa_hairbeard.lua).
- c08-L4 HealthTab.lua dead branches: :1719-1720 (`it.kind == "name"`: layoutExerciseInfo no longer makes one), :1459 and :1488 (the `key` kind of label, "none left today"), :1894 (`fitness:setCurrentExercise` right before ISFitnessAction:new, which sets it itself).
- c08-L5 GridTint.lua:113-115 and :161-162 describe the Nov 25 look (the shown button keeps its tint and gains a one-hairline frame); the code at :165-175 draws the tabs' lit panel and no tint (Nov 26). Bring the two comments in line with the code.
- c08-L6 IdentityTab.lua:2025-2027 repeats photoActivate (:1975-1979); call it.
- c08-L7 GridLayout.lua:1078 and :1082 build `"cat:" .. hd.cat` twice per heading per frame, against the file's own rule at :79 ("no tables made per frame") and decorate's ("must not make tables or strings"). Store `hd.key` when the layout is made (:559).
- c08-L8 Goes with B2: IdentityTab.lua:273-277 and the keys UI_ZeD_Identity_BodyHairLight / Normal / Heavy / VeryHeavy / Level in 42/media/lua/shared/Translate/*/UI.json can never show.

Second look

c08-L3: dead in the mod (`_identityFigureZone` is only ever set to nil at IdentityTab.lua:1708 and ZeD_CharacterWindow.lua:4981, so _buildIdentityDisclosureFocusable returns {} and the click branch at ZeD_CharacterWindow.lua:6201 cannot run; IdentityTab.focusables exists at IdentityTab.lua:1989, so the grid-scroll fallback at ZeD_CharacterWindow.lua:3346 cannot run). Still read by QA tools: `_identityGridScrollZone` at ZeDUI/tools/qa/zedqa_hairbeard.lua:157, :170, :186, :200, :748, :986 (and "identity:__disclosure" at :711), and gallery_v1_c3_a.lua / gallery_v1_c3_common.lua name the fields; those scripts need a new source for the view rect if the zone goes.
c08-L4: dead. No `kind = "name"` item is made (HealthTab.lua:1691-1707 make lines, bar, warn only); every EXERCISE_LABELS entry has vkey (:1460-1468), so `ZeD.tr(d.key)` at :1488 is not reached; ISFitnessAction:new sets the exercise itself (game shared/TimedActions/ISFitnessAction.lua:221), so :1894 repeats it.
c08-L8: dead in the game as it is (only -1 and 0 are ever set, see B2); a mod calling setBodyHairIndex with 1 or more would reach them. The five keys are used only at IdentityTab.lua:273-277.
c08-L1 (not a dead claim, checked in passing): true, `ZeD.HealthTab = {}` at :32 makes the `or {}` at :514, :1760 and the `_reequipHooked` test at :1866 always take the new-table side.

## c09

Proposed

- c09-L1 InventoryRenderer.lua:138-192 (getCondPct, makeSorter), :207-233 (buildContainers), :972-976 (padUseWord),
  :4560-4566 (collectSelectedItems) and their exports at 4981, 4985, 5032: called nowhere in 42/ (sortItems
  replaced makeSorter; CraftingCore has its own buildContainers). Remove them and trim the header's export list
  (lines 6-10). QA's inv_model_sort_sim.lua carries its own copy of makeSorter, so no sim needs it.
- c09-L2 InventoryRenderer.lua:2512, 2521, 2528-2533, 2538: `_modelGen`, softDirty and modelGen() are read by
  nothing in the mod (ContainerControls.lua:1040 reads hardGen only), yet softDirty is still hooked to
  OnContainerUpdate and the comments at 2524-2532 say the container buttons follow it. Remove the three and the
  hook, fix the comments; cc_beat_sim.lua:49 cuts this block by its first line and inv_model_sort_sim.lua:599-608
  checks modelGen, so both sims change with it.
- c09-L3 InventoryRenderer.lua:3271, 3283, 3289: dRB, aSec and aIcon are made every frame in renderItemList and
  never called: three closures a frame per column and three locals in the function the comments call near its
  limit. Remove. Same for the unused `mx`, `my` at 4155-4156 (renderXferStrip) and 4246-4247 (renderContainerBar).
- c09-L4 InventoryRenderer.lua:1106-1107 (headToggle): a debug print left on ("[ZeD.Input] Focus: stack header
  ...") writes a console line on every A press on an open stack's header. Remove.
- c09-L5 The same logic twice: (a) where a drop lands, handleDrop 4733-4818 and dragNoRoom 4900-4929; they have
  drifted (the "No room" chip does not know the transfer strip's buttons, 4747-4760, nor the game's own panes,
  4763-4780). One function that returns the container under the pointer would serve both. (b) cooking progress,
  ItemActionHooks.lua:321-352 and InventoryRenderer.lua:1456-1471 (same heat test, same two formulas). (c) the belt
  slot and the picture: drawGridCell asks `pcall(function() return item:getAttachedSlot() end)` at 2112 and
  `item:getTex()` at 2071 (drawShapeCell 1887) where keptSlot and keptTex (1422-1439) already keep both; the
  comment at 1877 says no closure is made there.
- c09-L6 ItemActionHooks.lua:153 and 373-388: the tick handler is added, then removed and added again wrapped.
  Declare the three polls first and add one handler. Lines 155-157: OnGameStart clears only `_lastActive`, not
  `_readActiveItem`, `_readScanTick`, `_cookTracked` nor the manager's `_active`; ItemActionManager.lua:105-110
  (clear) was written for this and is called by nothing. Call it there and clear the three tables, or drop clear.
- c09-L7 ItemActionManager.lua:30-63 and 92-100: the observer half (registerObserver, unregisterObserver, the
  callback loop in notify) has no user, as its own comment at 38 says. Remove, or leave as is if an add-on is
  meant to use it.
- c09-L8 InventoryPicked.lua:168: `manyKey` is never read and `oneKey` only keys the cache, since the resting
  words were dropped (193-195). Both windows still pass the two keys (ZeD_CharacterWindow.lua:6916, 6948,
  ZeD_WorldWindow.lua:5605, 5647). Drop the two parameters and `c.oneKey`.
- c09-L9 InventoryRenderer.lua:2735-2737: the comment says the food ageing runs "about every second per visible
  column"; the beat is 3 s since Dec 7 (MODEL_REFRESH_MS, 2509). Reword.

Second look

c09-L1 getCondPct: dead (its only caller is makeSorter, InventoryRenderer.lua:166, 172)
c09-L1 makeSorter: dead in the mod (only its export at InventoryRenderer.lua:4981). In tools: ZeDUI/tools/qa/FEATURE_MAP.md:297 names it as the sort feature's function (the row needs a new name), compat_r6_sim.lua:213 sets a global stub nothing reads, inv_model_sort_sim.lua:32 has its own copy
c09-L1 buildContainers (InventoryRenderer.lua:207, export 5032): still used at 42/media/lua/client/ZeD/TestInventory.lua:16, 78, 125 (the F6 test window; its header says Workshop staging leaves the file out). Not dead in the repo: remove it only together with those lines, or keep it
c09-L1 padUseWord: dead (definition at InventoryRenderer.lua:972 only)
c09-L1 collectSelectedItems: dead (definition 4560 and export 4985 only; FEATURE_MAP.md:301 is the one mention in tools)
c09-L2 _modelGen, modelGen, softDirty: nothing in 42/ reads the number; softDirty is still hooked (2538) and only counts. Tools read them: inv_model_sort_sim.lua:399, 599, 608 and cc_beat_sim.lua:49, 54 (both sims change with a removal, as the reader said)
c09-L3 dRB, aSec, aIcon: dead (defined at InventoryRenderer.lua:3271, 3283, 3289; no call between 3255 and 4136). mx, my at 4155-4156 and 4246-4247: never read
c09-L6 ItemActionManager.clear: dead (ItemActionManager.lua:105; no caller in 42/ or tools)
c09-L7 registerObserver, unregisterObserver: dead (no caller in 42/ or tools; FEATURE_MAP.md:62 says the same)
c09-L8 manyKey: never read (InventoryPicked.lua:168). ZeDUI/tools/qa/footer_picked_sim.lua:124, 401, 411, 414, 416 pass it by position, so the sim changes with the signature, beside the four callers in the two windows

## c10

Proposed

- c10-L1 42/media/lua/client/ZeD/ItemCard.lua:146-162, 327-385, 1283-1422, 1669-1678, 1269-1272, 1833-1838: the old non-drawer layout (getStatusAlerts, getNutritionForItem, getIngredientsForItem, _getPrimaryBar, _calcHeadH, _calcBodyH, calcHeight and the non-drawer branches of prerender and _toggleFold). All three constructors pass "drawer" (EquipmentTab.lua:1831, ZeD_CharacterWindow.lua:5372, ZeD_WorldWindow.lua:4727) and nothing calls calcHeight. About 250 lines to delete.
- c10-L2 42/media/lua/client/ZeD/ItemCard.lua:967-986 and 42/media/lua/client/ZeD/ItemCardOrganism.lua:1547, 1556-1562, 1572: the inline rename leftovers. _renameInput is never made and _renaming is never set true; _commitRename has no caller. Keep a one-line _cancelRename or drop both.
- c10-L3 42/media/lua/client/ZeD/ItemCard.lua:2253-2269: ZeD.ItemDetail.dispatchZoneAction is dead. Its only caller (ZeD_CharacterWindow.lua:6005) loops over win._equipDockZones, which nothing ever sets. ZeD.ItemDetail.getZones and findMaterials (2244, 2248) have no callers either.
- c10-L4 42/media/lua/client/ZeD/ItemCardOrganism.lua:772: gens() always returns `false` as its fifth value; g5 is stored and compared in buildModel and _cardModel for nothing.
- c10-L5 42/media/lua/client/ZeD/ItemCard.lua:126 (getItemCategory) and 42/media/lua/client/ZeD/ItemCardOrganism.lua:346 (categoryOf): the same function twice ("keep the two in step"). ZeD.ItemCard.categoryOf is exported; ItemCard.lua can call it at run time. With L1 and B5 done the ItemCard.lua copy has no user left.
- c10-L6 42/media/lua/client/ZeD/ItemCard.lua:10 and 42/media/lua/client/ZeD/ItemFactsPanel.lua:4: the headers say fold state persists per key (not for facts_defense, B4) and "Five item-type Facts panels" (there are seven).
- c10-L7 42/media/lua/client/ZeD/ItemCardOrganism.lua:197, 252: barH is worked out and never used in both zone row drawers; scrollOff and contentClipBot are passed to renderClothingBody and renderGenericBody (896, 1226) and never read.
- c10-L8 Outside my lot, seen while checking B1: 42/media/lua/client/ZeD/ModSupport/MaskFilterIndicator.lua:128 uses getUsedDelta on a mask; that one is right (Clothing has it in 42.23), no change.

Second look

c10-L1: dead. getStatusAlerts, getNutritionForItem, getIngredientsForItem, _getPrimaryBar, _calcHeadH and _calcBodyH are reached only from calcHeight (ItemCard.lua:1833, no caller in v12/42 or v12/ZeDUI/tools) and from the two not-drawer branches (:1270, :1673-1674). Every constructor passes "drawer" (EquipmentTab.lua:1831, ZeD_CharacterWindow.lua:5372, ZeD_WorldWindow.lua:4727, and the four QA tools that make a card) and the default is "drawer" (:839). One care: the branch at :1665 is `self.mode == "drawer" and self.parent`, so a drawer card with no parent would still take the old sums in prerender; the QA tools make such cards but never draw them. Delete the else branch with the functions, not the functions alone.
c10-L2: dead. _renameInput is never assigned, _renaming is only ever set false (ItemCard.lua:981), _commitRename has no caller (named only in tools/qa/FEATURE_MAP.md:361). _cancelRename is still used at ItemCard.lua:950 (setItem).
c10-L3: dispatchZoneAction dead: its one caller (ZeD_CharacterWindow.lua:6005-6009) loops over win._equipDockZones, which nothing sets. ZeD.ItemDetail.findMaterials dead (no caller). ZeD.ItemDetail.getZones still used at v12/ZeDUI/tools/qa/eq_tab.lua:2140 (a QA tool): keep it or change the tool.
c10-L4: true: gens() returns a literal false as its fifth value (ItemCardOrganism.lua:772); g5 is carried and compared for nothing.
c10-L5: getItemCategory (ItemCard.lua:126) is still used at ItemCard.lua:305, :313, :325 and :1333; it has no user left only after L1 and B5's larger fix.
c10-L7: true: barH at ItemCardOrganism.lua:197 and :252 is never read; scrollOff and contentClipBot are never read inside renderClothingBody (:896) or renderGenericBody (:1226).

## c11

Proposed

- c11-L1 JournalTab.lua:959-978: ZeD.JournalTab._measureRecipeContent has no caller in the mod or the tools (its own
  comment: "expandedMap unused, kept for signature compat"); RCELL_SZ / RCELL_GAP (:110-111) serve only it. Remove.
- c11-L2 JournalTab.lua:631, :751: _jRecipeByName is filled and never read, while renderRecipes (:1633-1638) walks
  data.recipes every frame to find the open recipe. Drop the map, or keep a by-name map of rows and use it there.
- c11-L3 JournalTab.lua:901, :903: `rd.ingredients = rd.ingredients` and `rd.skills = rd.skills` do nothing (see B4).
- c11-L4 JournalTab.lua:2141-2143: pageMenuOpen always returns false; ZeD_CharacterWindow.lua:3561 still branches on
  it. Remove both (subpage_tabs_sim.lua:361 checks the false).
- c11-L5 JournalTab.lua:682: the duplicate check comes after the three prebakes, the tooltip and the icon reads, and
  after the category was made. Move `if byName[recipe:getName()] then return end` to the top of addRecipe.
- c11-L6 JournalTab.lua:800-809: the fold's rows (KillCount's view, or KillFold.ownView with its sorts and 12 row
  tables) are built every 250 ms while the kills fold is shut; only the total is used then. Build them when
  win._killsExpanded.
- c11-L7 MapsSurvey.lua:448, :469, :489, :534: `local api = mp.mapAPI` is unused in drawTowns, drawPlaces, drawShields
  and drawBridges since the spots keep (punch 292).
- c11-L8 MapsSurvey.lua:384: `wx + GRID_SQ <= b[3] + GRID_SQ` is always true inside that loop (it reads as meant to
  drop the letter of a cell past the east edge). The rows have no such test: 15900 is not a multiple of 1200, so the
  last row's number is centered 300 squares south of the map. Either drop the test or make both loops skip a label
  whose middle lies outside the bounds.
- c11-L9 MapsSurvey.lua:605-623 and :633-665: each frame drawMap parses the ink, paper and zone hex strings again
  (nine sub + tonumber), and makes the ink, paper, steps, drawn and names tables and three closures;
  MapsTabKey.lua:113 calls keySymbols / keyColors (20 to 26 row tables, key strings, ZeD.tr) on every frame the key is
  open. Keep the parsed palette and the key rows per palette key and language.

Second look

c11-L1: dead. ZeD.JournalTab._measureRecipeContent is named only at JournalTab.lua:959 in all of v12/42 and
  v12/ZeDUI/tools; RCELL_SZ and RCELL_GAP (:110-111) are read only inside it (:975, :977).
c11-L2: dead. _jRecipeByName is declared at JournalTab.lua:631 and written at :751, read nowhere.
c11-L3: true. JournalTab.lua:901 and :903 assign a field to itself.
c11-L4: a stub still used at 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:3561 (the branch can never run:
  pageMenuOpen returns false, JournalTab.lua:2141-2143) and checked at ZeDUI/tools/qa/subpage_tabs_sim.lua:361.
  Removing it means removing both of those lines too.
c11-L7: dead locals. `local api = mp.mapAPI` at MapsSurvey.lua:448, :469, :489 and :534 is the only use of `api` in
  drawTowns, drawPlaces, drawShields and drawBridges.

## c12

Proposed

- c12-L1 MapsTab.lua:2809-2810: `pop.minimumWidth = T.px(600)` / `minimumHeight = T.px(400)` never hold. ZeD_Window:_drawFrame (Organisms.lua:930-931) sets both back to T.minWinW / T.minWinH on every frame, so the unfolded map can be dragged down to the common minimum. Drop the two lines, or let a window name its own minimum.
- c12-L2 MapsTab.lua:2785: the "stale entry" branch in takeEscape cannot run (`_openPops[win]` and `win._mapPopout` are set and cleared together, 2879-2880 and 2910-2911) and it removes from the table it is walking. Remove it.
- c12-L3 MapsTab.lua:1859-1860 and 1619-1620: renderMapBand and _styleChoice both reset `_mapStyleZones`, `_mapStyleMenuZone` and `_mapStyleMenuGeo`; keep one.
- c12-L4 MapsTab.lua:459, :649: PAPER_MAX_ZOOM ("past this the illustration is only enlarged") is applied only when the style is switched; the wheel and the triggers then zoom Paper on to 24. Cap it in onMouseWheel / gpZoom too, or drop the constant.
- c12-L5 MapsTab.lua:366: "this file keeps no more file-level locals" reads as if the 200 limit were reached; the file has about 113 file-level names (MapsTabExt 36, MapsTabKey 9). Reword or remove so nobody works around a limit that is not near.
- c12-L6 MapsTabKey.lua:182: the key's section heads are drawn with string.upper; the rest of the Maps tab uses A.textCase (MapsTabExt.lua:259) and the project rule is sentence case. Check with the director before changing: it may be the printed-sheet look he asked for.
- c12-L7 MapsTabExt.lua:417-419 deletePic() returns a constant, and drawSideScroll (576) takes contentH twice over and an unused maxOff; MapsTabExt.lua:366 logs a row's error by building a throwing stand-in for call(): a small `logOnce(id, name, err)` would say it plainly.

Second look

c12-L1 (MapsTab.lua:2809-2810, the unfolded window's own minimum): dead. Organisms.lua:931-932 sets both back on every
  frame; no other reader between.
c12-L2 (MapsTab.lua:2785, the stale entry branch): dead. `_openPops[win]` and `win._mapPopout` are only written together
  (MapsTab.lua:2879-2880 and :2910-2911; no other writer in 42/, the QA sims stub both functions).
c12-L7 (MapsTabExt.lua:576, drawSideScroll's maxOff): dead parameter, passed at :654 and never read. deletePic() is still
  used at MapsTabExt.lua:543 (a constant, not dead).
c12-B3's side claim (ZeD_CharacterWindow.lua:4963, `_mapActiveColor = 1`): dead. MapsTab is only driven with the World
  window (ZeD_WorldWindow.lua:5211 and the unfolded window); nothing reads the field on the Character window.
c12-L4 (PAPER_MAX_ZOOM): still used at MapsTab.lua:649, and only there, as the reader says.

## c13

Proposed

- c13-L1 MechanicsTab.lua:1719-1751: drawSummary's part branch is dead. Its one caller passes nil for hl (2265), so the block never runs; s.partById (473-476) is built only for it. Take both out.
- c13-L2 MechanicsTab.lua:1653-1658 miniBar is never called; MINI_BAR_W and LIST_BAR_W (64-65) are never read; MT._h (2879-2883) hands over miniBar, dotLine and cased, which MechTrailer.lua never takes. MechTrailer.lua:1267 s.bodyRect is written and never read.
- c13-L3 MechanicsTab.lua:10-11: the header says the figures are baked by bake_mech_figs.py. MechFigs.lua is now written by pixel_mech_figs.py (its own header, and the cores and parts tables only that tool writes). bake_mech_figs.py still writes straight over MechFigs.lua without those tables; fix the header and retire or guard the old tool.
- c13-L4 MechanicsTab.lua:1970 against :713-714: stepBefore splits requireUninstalled on ";" while tableNeeds and the game (Vehicles.lua:939) read it as one part id. A modded part with two ids there would get a "Take off first" key the game does not ask for. Read it one way in both.
- c13-L5 MechanicsTab.lua:563-576 and MechTrailer.lua:221-229: two locOf functions that have drifted (the trailer's knows "in hand" but not the floor, a vehicle part or a named container). txt, cased, help, statusColor and _secOpts are also written in both files; MechTrailer could take them from MT._h.
- c13-L6 MechanicsTab.lua:3220-3230: the OnMechanicActionDone handler is an unnamed function added at file load, so a hot reload adds a second one. The reach tick just above (297-300) shows the guard to copy.
- c13-L7 MechanicsTab.lua:1116-1120 (vehNote): a console line for every refused press, kept on purpose for the M3 hunt. It is a debug print in the shipped path; consider putting it behind the QA flag now that hunt is done.

Second look

c13-L1: the part branch of drawSummary (MechanicsTab.lua:1719-1751) is dead: its one caller passes nil for hl (:2265). But s.partById is still used at ZeDUI/tools/qa/mt_tab.lua:2438 (a QA script reads `s.partById.TireRearLeft`), so keep :473-476 or change that script with it.
c13-L2: miniBar (MechanicsTab.lua:1653) dead, its only other mention is the hand-over at :2882; MINI_BAR_W (:64) and LIST_BAR_W (:65) dead, never read; MT._h's miniBar, dotLine and cased are taken by nobody (no `.miniBar`, `.dotLine` or `.cased` read anywhere in 42; dotLine and cased themselves are used inside MechanicsTab.lua); s.bodyRect (MechTrailer.lua:1267) dead, written and never read.

## c14

Proposed

- c14-L1 Molecules.lua, functions with no caller left in 42/media/lua (grep for `.name` and `:name` over the mod and the three add-ons Loadouts, QuickLoot and Casualties): drawListRow 554-599, ZeD_TextInput 688-796, drawStatChip 1012-1040, drawDataRow 2418-2432, drawActionStrip 2447-2472, drawCardVerbStrip 2765-2796, drawProtZonePair 3130-3181, drawSortStrip 3322-3407 (with _sortRadio, RADIO_GAP, CHOICE_GAP), drawCraftActionStrip and craftActionStripH 4009-4061, drawContextFloatingLabel 4317-4372, drawContextTargetCard 4380-4450, drawStatusChip 4528-4555, drawDrawerInternalHeader 4588-4673 (with its two glyph helpers). About 750 lines of code, near 1,000 with their comment blocks. Several were already named in ZeDUI/qa/audits/2026-11-20_complexity_audit.md:111-125. Before deleting: tools/qa/fix_shared_misc_sim.lua:146 reads drawCardVerbStrip's source text, and Overrides/TextScale.lua:267 and two QA tools list "ZeD_TextInput" by name.
- c14-L2 Molecules.lua:2482-2503 updateActionStrip has one caller, ItemCard.lua:1513, which passes `self.toggleRects`; that table is set to {} at ItemCard.lua:846 and never filled (its filler, drawActionStrip, is never called), so the call does nothing every update. Remove the call, the three fields and the function.
- c14-L3 Molecules.lua:2370-2400 drawWindowTitleBar's stat cluster and opts.rightReserve are never used: its callers pass a title only (ModSupport/TheCoroner.lua:732, 1504) or nothing (WindowCurtain.lua:133). The comment at 2317 ("Used by ZeD_Window and ISInventoryPage") and at 2362 ("leave room for stat cluster": the cut does not) are out of date.
- c14-L4 The scroll bar's press, hold and repeat logic is written twice: Molecules.lua:1328-1349 and ZeD_MainMenu.lua:1249-1285 (same constant, same repeat fault, c14-S1). One should call the other.
- c14-L5 Molecules.lua:1637-1647, 1743-1753, 1775-1785: the dropdown works out how many rows fit in three places with the same ten lines; one helper, and the fix for c14-B2 lands next to it.
- c14-L6 Comments that say the opposite of the code: Molecules.lua:909 "applies ZeD token colors on each frame" (set once, c14-B3); Molecules.lua:4948 "a fresh table" (ZeD.Atoms.wrapText now hands back its kept table, Atoms.lua:2211-2240; nothing here changes it, but the comment invites it); ObjectCardDishwasher.lua:5-6 says the card covers the two home dishwashers, while the file also draws the industrial one (412-430; DishwasherPx.lua:629).
- c14-L7 ObjectCardDishwasher.lua:283-286 and ObjectCardLaundry.lua:519-522 hold the same four-line number stream (the laundry copy says "as the dishwasher's"); it belongs once in ZeD.Px.

Second look

c14-L1: dead, all 13, in v12\42, v12\ZeDUI\tools and the add-ons ZeD-Casualties, ZeD-Loadouts, ZeD-QuickLoot (whole-word
  grep; no `Molecules[...]` access by built name anywhere). The only hits are the ones the reader listed
  (tools/qa/fix_shared_misc_sim.lua:146 reads drawCardVerbStrip's text; Overrides/TextScale.lua:267, tools/qa/perf_census.lua:161
  and tools/qa/zedqa_cov_input.lua:98 list "ZeD_TextInput" by name; tools/qa/subpage_tabs_sim.lua:243, 303 check that
  drawDrawerInternalHeader is NOT in two files) and two local functions that share the name drawListRow
  (ModSupport/SPNCC.lua:702, Loadouts ZeD_JournalLists.lua:375), which are not this one. drawActionStrip is dead;
  updateActionStrip is not (next line).
c14-L2: still used at 42/media/lua/client/ZeD/ItemCard.lua:1513. The claim is wrong: toggleRects is filled every render at
  ItemCardOrganism.lua:857-859 (stampGamepadFields, called at 1675) with the item card's three mark chips (favorite,
  no recipes, unwanted), and updateActionStrip is the code that takes a mouse click on them (click on release,
  Molecules.lua:2482-2503). The pad reads the same table (ItemCard.lua:1961). Do not remove the call, the fields or the
  function. Same in main (ItemCard.lua:1513, ItemCardOrganism.lua:850).
c14-L3: the stat cluster is still used, by the add-on ZeD-Casualties: mods/ZeD-Casualties/42/media/lua/client/ZeDCU/Window.lua:252
  `M.drawWindowTitleBar(self, wx, wy, ww, title, _statList)` (patient name and the clock). Keep it. Only
  opts.rightReserve has no caller (v12\42, tools, the three add-ons); the two comments named are out of date as the reader says.

## c15

Proposed

- c15-L1 ObjectCardFarm.lua:262: `plant:updateFromIsoObject()` repeats what `getLuaObjectOnSquare` did one line earlier (the game's CGlobalObjectSystem.lua:89 calls it), with a new closure and pcall every frame in `def.valid`. Drop the line.
- c15-L2 ObjectCardFarm.lua:526-554: `if locked then return 0 end` (529) makes the later `not locked` tests (531, 545), `fullW` and the two `if locked` blocks (538, 551-554) dead. Remove them.
- c15-L3 ObjectCardFarm.lua:737: `UI.hex("#FA8C00")` is a hard-coded orange parsed each frame, where `waterMark` uses `T.warning` for the same state. Use the token.
- c15-L4 ObjectCardFluid.lua:181-215, ObjectCardLaundry.lua:167-211, ObjectCardPower.lua:442-478: `gameQueue`, `inQueue`, `chainBusy` and `track` are written three times with small differences (where the chain is kept). One shared helper in ObjectCards.lua would also be the natural home for the fix in c15-B3.
- c15-L5 ObjectCardHutch.lua:471: `local HW = UI.HW` is never used in `def.body`.
- c15-L6 ObjectCardLock.lua:476, 485, 491-494: six hex colors are parsed (and tables made) every frame, while the rest of the padlock's colors are hoisted at 378-384; line 511 builds a three-entry table per wheel per frame. Hoist them.
- c15-L7 ObjectCardLock.lua:334 and ObjectCardLaundry.lua:336: `def.icon` calls `OC.spriteIcon` (three protected calls and a texture lookup) every frame; the other kinds keep the texture in `t.d` at refresh.
- c15-L8 ObjectCardPower.lua:839-841: on the Simple card the engine switch has no run when it can't start, while the face's switch says why over his head (754). The block's own header (line 53) says the controls are "the same fid, the same run". Give the plain switch the same `sayWhy` fallback or change the comment.
- c15-L9 ObjectCardLaundry.lua:166, 374-381: `LD._chain` and `LD._run` entries stay when the card closes or the area unloads mid-run (bounded by machines used; cleared only on the next look).
- c15-L10 ObjectCardFluid.lua:140-151: `REASONS` is keyed by translated text and built once, so it is stale after a language change in the same session (tags fall back to plain).
- c15-L11 ObjectCardMedic.lua:53, 68-75: `MC.current` holds one check, so with two local doctors `MC.tick` only watches the newer; `def.onClose` covers the usual paths (ObjectCards.lua:991), so this is only the backstop being single.
- c15-L12 ObjectCardLaundry.lua:832-838: `LD.open` goes straight to `openObjectCard` and skips the vehicle test `OC.open` makes (ObjectCards.lua:170); from a seat the card opens and closes on its first tick.

Second look

c15-L2: dead. ObjectCardFarm.lua:529 returns when `locked`, so the `not locked` tests (531, 545), `fullW` (537), line
538 and the block at 551-554 can never run. `lockTag` (500) is then used nowhere else in the file (its only uses
are 538, 552, 553) and goes with them.
c15-L5: dead. ObjectCardHutch.lua:471 `local HW = UI.HW` is the only "HW" in the file.

## c16

Proposed

- c16-L1 Organisms.lua:149-155, 160-165, 169-179, 185-229, 1927-1940, 1403, 1964-1965: ZeD_Window's own single pin and
  roll-up (pinRect's non-halves branch, setPinned's body, pairWindows, the body of _autoCollapse, the pin watch, the
  "pin" act) cannot run: only the Character and World windows set autoCollapse (ZeD_CharacterWindow.lua:4672,
  ZeD_WorldWindow.lua:4190) and both attach halves without condition (7408, 6260), which take every one of these
  branches first. About 80 lines; remove, or say in one comment that it is the fallback for a window without halves.
- c16-L2 Organisms.lua:316: `self.resizing` is never set anywhere (the flag is `self._resizing`, line 117). The help line
  only stays up during a resize because `_rzLit` is set too. Use `self._resizing`.
- c16-L3 Organisms.lua:87 `clearStentil`, 1484 and 1496 `_resizeYOnly`, 1486 and 1498 `_growBoxWasDown`: written, never
  read (grep over the mod and its tools). Remove.
- c16-L4 Organisms.lua:1258-1264: both branches of `if under` make the same fill; only the line is skipped. One fill,
  then `if not under then` the line.
- c16-L5 ObjectCardTrack.lua:17 `DOT`, 20 `col`, 87 `d.speciesKnown`: unused. `txt` and `col` are written again in
  ObjectCardTrack.lua:19-20, ObjectCardTrough.lua:28-29, ObjectCardTrade.lua:96 and ObjectCards.lua:420: one OC.txt
  and OC.col would do.
- c16-L6 ObjectCards.lua:1792-1794: update() only calls ISPanel.update; the override can go. 1882 and 1886:
  `OC.UPKEEP_MS = 0` makes the throttle test never true; drop the constant, `_upkeepAt` and the test, keep the comment.
- c16-L7 ObjectCardPreview.lua:153-155 and 291-293: the same three lines build d.skill in buildData and craftData; do it
  once in def.refresh. Lines 384-386: a new `_buildFace` table every frame the build preview draws; write it only when
  the face or recipe changes.
- c16-L8 ObjectCards.lua:371 with ZeD_WorldWindow.lua:110: every card close prints its reason to the console log, the
  leash one with a formatted line of distances and the player's coordinates. QA reads OC.closeWhy; the print on the
  shipped path could be kept for the QA bridge only.

Second look

c16-L1: partly wrong. Still used by the chat window (ZeD_Chat.lua:570 derives ZeD_Window, 717 its own pinRect, 729
  onPinChange, no halves): the pin watch Organisms.lua:1927-1937, the "pin" act 1403 and 1964-1965, and setPinned's body
  160-165. Dead in the mod: pinRect's own branch 149-155 and _autoCollapse's body 185-229 with pairWindows 169-179
  (autoCollapse is set only at ZeD_CharacterWindow.lua:4672 and ZeD_WorldWindow.lua:4190, both with halves attached at
  7408 and 6260); the sims ZeDUI/tools/qa/dual_pin_sim.lua:256 and health_dot_sim.lua:307 set autoCollapse on their own
  windows, so check them before removing.
c16-L2 (self.resizing): dead; read only at Organisms.lua:316, set nowhere in the mod, and ISPanel does not set it.
c16-L3 clearStentil: dead (ZeD_Window derives ISPanel, only the game's ISCollapsableWindow reads that name).
c16-L3 _resizeYOnly, _growBoxWasDown: dead (written at Organisms.lua:1484-1498, read nowhere).
c16-L5 DOT and col in ObjectCardTrack.lua:17, 20: dead. d.speciesKnown: still used at ZeDUI/tools/qa/zedqa_cov_objcards.lua:739-740.
c16-L6 OC.UPKEEP_MS: never true in the mod, but still read at ZeDUI/tools/qa/oc_leash_sim.lua:304 (the sim parses the
  line from the source); _upkeepAt is also set there at 303. Change the sim with it.

## c17

Proposed

- c17-L1 PhysPx.lua:2561, 2604, 2686, 2731, 7124, 7169, 7214, 7324, 7371, 7418 with ObjectCardLaundry.lua:402-420:
  the laundry water meter is exported as `src = "water"` and ObjectCardLaundry rewrites these ten parts to
  `waterMeter` at run time, once, behind a latch. Write `waterMeter` in the data (and in d_laundry.py) and
  delete markMeters. Its comment is stale as well: it says the drum is a `bars` part told apart by
  `#part.bars[1] == 4`, but the drum is sprites now (`waterBare`, `waterLoad`, `water` with `when = 1..5`), so
  every laundry `bars` part is the meter. If PhysPx.lua is loaded again in a session (a debug reload) the latch
  stays set and the meters light without power.
- c17-L2 PhysPx.lua:7469: the eight `tiles` rows that map appliances_cooking_01_36-39 and 44-47 to
  `grill_propane` are never used. The only reader, StationAppliance.lua:134-136, drops a plate that is not an
  oven, fryer or microwave; the grill takes `fallback.propane` (ObjectCardFire.lua:852, FacePop.lua:194).
  Remove the rows or say in the lookups note that they are for reference.
- c17-L3 PhysPx.lua:666-669: the siren plate's `groups` has no reader. ZeD_SirenController.lua works from its
  own `GROUPS` (:41) and the `lights:N` / `siren:N` ids.
- c17-L4 PhysPx.lua:7534-7550 (`offair.screens`) and the `name` of each row in 7523-7532: no reader. RtvFace
  builds the picture names itself (:690-694) and uses only `id` and `number` (:317).
- c17-L5 PhysPx.lua: `title` on all 194 plates is read by nothing, as the note at 17-19 says. Harmless; drop it
  from the export if the file is ever trimmed.
- c17-L6 PhysPx.lua: three keys on the display parts are read by nothing: `font` on the 38 `cells` fields
  (ZeD_Plate.lua:440-451 always uses "57"), `kind` on all 114 `radioDisplay` parts, and every `style` other
  than "char" and "lcd" (ZeD_Plate.lua:412 is the only read; amber, dial, drum, lcd_amber, lcd_cyan, lcd_light,
  lcd_yg, lcdgrey, led and vfd change nothing).
- c17-L7 PhysPx.lua:7476: `twoway.narrow` repeats three rows of `narrow` (7478), same values. TwoWayFace.lua:146
  and :154 could read `narrow`.
- c17-L8 PhysPx.lua:5932-5939 (radio_red@154): the eight keys are 14 px wide on a 13.5 px pitch, so four pairs
  share a 1 px column (x = 26, 53, 80, 107). PL.at gives that column to the right-hand key and the hover washes
  overlap by a pixel. Not checked against the art; cosmetic.
- c17-L9 PhysPx.lua:7453-7459: the note says the ordinary radios key "the same way from 180" (panel width, face
  20 px narrower). That holds for 154 to 257 only; their 336, 392, 450 and 562 faces are as wide as the key
  (RtvFace.lua:236-237 says so). One more clause would make it right.
- c17-L10 42/media/textures/ZeD/physpx/offair (PhysPx.lua:7555 `offair.sets`): one set of 15 pictures per TV
  face, 225 files, 14.9 MB of the folder's 21 MB; the 45 snow frames alone are 9.05 MB (up to 480 KB each).
  Snow is noise: one small set drawn scaled, or one tiling noise picture, would take about 9 MB off the
  download. A size note, not a fault.
- c17-L11 Seen while checking, outside this lot, for the owners of those files: RtvFace.lua:558 `ps.freqF` and
  StationAppliance.lua:411 `mwPowerIdx`, :413 `timerF60` are set each frame and no plate part reads them;
  ZeD_Plate.lua:369-406 and :417-418 (the bulb zone canvas) cannot run with the shipped data, since no part
  carries `bulbDay` / `bulbNight` zone lists (only tool data at d_watches.py:116 does); SirenPlate.lua and
  RadioPlates.lua define `ZeD.SirenPlate` / `ZeD.RadioPlates`, which no other Lua file names.

Second look

(grep over all of v12/42 and v12/ZeDUI/tools)
c17-L2 (the eight grill_propane rows in `tiles`): dead. The only reader is StationAppliance.lua:134, and :135
  drops any plate that is not oven_*, fryer or a microwave; the grill takes fallback.propane.
c17-L3 (siren plate `groups`): dead. No `.groups` read in ZeD_SirenController.lua or ZeD_Plate.lua; the
  controller uses its own GROUPS (ZeD_SirenController.lua:41).
c17-L4 (`offair.screens`, each channel's `name`): dead. RtvFace.lua:315-317 reads id and number only; no
  `.screens` read anywhere in 42.
c17-L5 (`title` on the plates): dead in the game Lua (no reader in the 19 files that name PhysPx). The tools
  write it (export_phys.py:80).
c17-L6 (`font` on `cells` fields, `kind` on radioDisplay parts, styles other than char and lcd): dead.
  ZeD_Plate.lua:440-451 never reads f.font; the `kind` read at ZeD_Plate.lua:253 is the dashboards' head unit
  (DashPx.lua `headunit`), not a radioDisplay part; the only style read for these parts is :412.
c17-L11 `freqF`, `mwPowerIdx`, `timerF60`: dead in the game (set at RtvFace.lua:558 and
  StationAppliance.lua:411, :413; no part in PhysPx.lua or any other data file names them; the tools' designs
  still do, d_micro.py:117, :125 and d_rtv.py:612, so a re-bake could bring the parts back).
c17-L11 the bulb zone canvas (ZeD_Plate.lua:369-406, 417-418): dead with the shipped data. `bulbDay` and
  `bulbNight` appear only as sprite `src` names (PhysPx.lua:700-701, 750-751, 892-893, 945-946), never as keys
  on a radioDisplay part.
c17-L11 `ZeD.SirenPlate`, `ZeD.RadioPlates`: dead. Named only in their own files (SirenPlate.lua,
  RadioPlates.lua), in the tools that bake them (ZeDUI/tools/plates) and in a QA script that counts reads.

## c18

Proposed

- c18-L1 42/media/lua/client/ZeD/ProtectionTab.lua:91-110, 283-288, 229-232: gatherData still builds data nobody reads: uncoveredParts and totalParts, the PART_ABBREV table that only feeds them, each garment's name, tex and avgBiteDef with the sort on them, and each zone's name, biteDef, scratchDef and bulletDef. Only totalGarments, partDefense, partStats, avgBiteDef, grade, bestPart, worstPart and isFemale are used (EquipmentTab.lua). It runs every 250 ms, so it is waste, not a frame cost.
- c18-L2 42/media/lua/client/ZeD/ProtectionTab.lua:117 and 147: tierColor and protectionColorForDef are near copies that drifted (one reads T.warningText, the other T.warning); one function with the token as it should be.
- c18-L3 42/media/lua/client/ZeD/ReadMarks.lua:247, 291, 294, 297, 322: R.clear, R.UP_W / R.UP_H, R.k, R.DOT_W and R.drawDot (the old names) are used by no other file.
- c18-L4 42/media/lua/client/ZeD/RadioTab.lua:865 and 872: tw.view is set twice in renderTwoWay with the same values (a table a frame for nothing); keep the first, it is read by the fill between them.
- c18-L5 42/media/lua/client/ZeD/RadioTab.lua:772, 860-863: the TW.footer branches are dead: no driver (TwoWay, Rtv, PlainFace) defines footer (TwoWayFace.lua:497-499 says so).
- c18-L6 42/media/lua/client/ZeD/QABridge.lua:13-14 and 21: the header says "Safe to leave in Workshop builds" while line 21 says "this file is never staged". The second is true (stage_workshop.ps1 leaves it out); fix the header. The file also replaces the global pcall (line 37) when its watch file is present, one more reason the staging rule must stay.
- c18-L7 42/media/lua/client/ZeD/PlainFace.lua:472-486: _wrapC keeps one wrapped-lines record per device key and is never emptied (a few strings a set seen; small). Empty it on OnGameStart with the other per-save caches.

Second look

c18-L1: not read by the mod (no hit in 42 outside ProtectionTab.lua for uncoveredParts, PART_ABBREV or the garments' name, tex and sort), but uncoveredParts is still used at ZeDUI/tools/qa/g4_character_tabs_sim.lua:107 and ZeDUI/tools/qa/protection_layers_sim.lua:93 and 112; those two sims need a change with it. ProtectionTab's totalParts: dead (the totalParts hits elsewhere are HealthTab's own).
c18-L3: R.clear still used at ZeDUI/tools/qa/zedqa_read_marks.lua:77, 107, 202, 225 (keep it). R.UP_W, R.UP_H, R.k, R.DOT_W, R.drawDot: dead (no hit in 42 or ZeDUI/tools outside ReadMarks.lua; inside it only the local k() is called).
c18-L5: dead. No file in 42 or ZeDUI/tools defines a face driver's footer (the only writes are PlainFace.lua:923 `footer = nil` and the note at TwoWayFace.lua:497-499), so RadioTab.lua:772 and 860-863 never run.

## c19

Proposed

- c19-L1 42/media/lua/client/ZeD/Settings.lua:1708-1716: `cycleNext` has no caller in the mod (its own comment says so; grep agrees). Remove it, or keep it as `function ZeD.Settings.cycleNext` with no local; either frees a local (S1).
- c19-L2 42/media/lua/client/ZeD/Settings.lua:1423-1426: `pickedIdx` is the same function as `liveIdx` (523-526). Use `liveIdx` in both places; frees a local.
- c19-L3 42/media/lua/client/ZeD/Settings.lua:1537-1545 and 1552-1557: `md.ZeD_Gamepad.glyphDisplay` and `.inputModeLock` are written to the character's saved data and read nowhere (the comment at 1535 says so; `ZeD_Gamepad` appears in no other file). Drop the writes; `glyphDisplay.onChange` then has nothing left and goes whole.
- c19-L4 42/media/lua/client/ZeD/Settings.lua:682-700 (`carryStyle`, beta 20), 1288-1325 (`repairVanillaAccess`, beta 6) and 1347-1381 (the WAS_ON block): one-time repairs for the betas that still run for every player on every start and each leave a marker file in Zomboid/Lua. With 1.x out for weeks, they can go.
- c19-L5 42/media/lua/client/ZeD/SkillsTab.lua:8-9: the header says "A click on a row pins that skill to the title bar"; the code and ZeD_CharacterWindow.lua:6211 say a plain click does not pin, the row's right-click menu does. Fix the comment.
- c19-L6 42/media/lua/client/ZeD/StationAppliance.lua:402: `plateState(st, pid, r, p)` never uses `pid` (three callers pass it). And 221: `local SA = ZeD.StepAside` inside modOK hides the module's own `SA`; name it `Step`.
- c19-L7 42/media/lua/client/ZeD/StationGeneral.lua:144-165 and 42/media/lua/client/ZeD/StationMachine.lua:265-291: add, take, start and stop are near copies in the two files and have already drifted (B2). One set in Stations.lua, used by both, would stop that.
- c19-L8 42/media/lua/client/ZeD/ServerTab.lua:239 and 425: `S.openNext` is one flag for the whole module, not per window; with two players' windows the other one can take it. Keep it on the window (`win._openNext`).
- c19-L9 42/media/lua/client/ZeD/Settings.lua:303-307: the key handler makes a closure and a pcall for every key pressed in the game to read one number; read `nearbyKey.key` (or cache the value on change) first and return when it is 0.
- c19-L10 42/media/lua/client/ZeD/SkillsTab.lua:735-736 (drawLane): a lane segment that comes back from an extra with a share and no color throws in the draw (the pcall covers only the extra's own call), and the tab goes blank. `local c = sg.color or T.accent`.

Second look

c19-L1 (`cycleNext`, Settings.lua:1709-1717): dead. No caller in v12\42 or v12\ZeDUI\tools; only its own definition and two notes in FEATURE_MAP.md.
c19-L3 (`md.ZeD_Gamepad.glyphDisplay`, Settings.lua:1543): dead, written and read nowhere.
c19-L3 (`md.ZeD_Gamepad.inputModeLock`, Settings.lua:1556): not read by the mod, but still used at ZeDUI/tools/qa/bd_tab.lua:856 and about 50 more QA scripts (a fallback read of the lock). Dropping the write needs those reads dropped or left to fall through to nil.
c19-L6 (`pid` in plateState, StationAppliance.lua:402): dead, the parameter is not used in the body.

## c20

Proposed

- c20-L1 42/media/lua/client/ZeD/WatchPlates.lua:1-806: generated data that no ZeD Lua reads (its own header says
  so; the only reader is the QA tool ZeDUI/tools/qa/zedqa_hot2.lua). It loads in every player's game. Add it to
  `$DevOnlyLua` in ZeDUI/tools/release/stage_workshop.ps1:136 or remove it.
- c20-L2 Stations.lua:157-159: `KIND_LABEL` / `ST.KIND_LABEL` are used nowhere since the band stopped showing the
  kind (comment at :726-728). Remove, with the three `UI_ZeD_Station_Kind*` keys if nothing else uses them.
- c20-L3 ThermalTab.lua:431 `win._thermalGridScrollZone = nil` is the only writer of that field, so
  `_buildThermalGridScrollFocusable` (ZeD_CharacterWindow.lua:3205) always returns an empty list. Remove both.
- c20-L4 TwoWayFace.lua:497-499: `TW.footer` is never set, so RadioTab.lua:772 and :860-862 are a dead branch;
  the `brand` fields in `TW.INFO` (:57-68) are drawn by nothing (the comment says so).
- c20-L5 WatchMini.lua:36-38, :99-105, :186: `bulbInk`, `_zones` and `zink` serve a negative display that "no
  plate sets at present"; `fit()` (:81-83) only returns `M.zoom(), 0, 0`. `hand()` (:134-149) makes a new `seen`
  table twice a frame for an analogue watch; the texels change once a game minute.
- c20-L6 TestInventory.lua:8-9: the header says "there is no debug check"; line 467 has one
  (`isDebugEnabled()`). Fix the comment. (The file is left out of the Workshop build; closing the window by its
  own close box leaves `_testWin` set, so the next F6 does nothing. Dev only.)
- c20-L7 WindowCurtain.lua:277: `((win._halves and ZeD.Halves) and ZeD.Halves.titleShift(win) or 0)` can never
  take the first arm; the function returned at :270 when `win._halves` is set.
- c20-L8 TabFind.lua:604-612 with Molecules.lua:840 and :871: the Find field draws its own clear box, and the
  search field it derives from also turns on the game's own clear button in the text box (`setClearButton(true)`).
  Not checked on screen: if both show, drop one. Also the base prerender sets the input's width and the derived
  one sets it again every frame while text is typed.
- c20-L9 TwoWayFull.lua:293 and :361-379: the pop-out panel covers the close box row above the face and the
  strip's room under it, and `onMouseDown` returns true everywhere. With the mouse and no control hovered no
  strip is drawn, so a world click just under (or beside the close box above) the face is taken and starts a drag
  of the face. Kept on purpose so the face does not jump; return false there if world clicks should pass.
- c20-L10 ThermalTab.lua:374 and :443 make a new rect table every frame (`_thermalBodyRect`, `_thermalFigureZone`),
  and :441 a new `{ focus = ... }`; refill kept tables as the band and menu already do.

Second look

c20-L1: dead. No Lua under 42 reads `ZeD.WatchPlates` (only WatchPlates.lua itself); the one reader is
  ZeDUI/tools/qa/zedqa_hot2.lua:6. Not in `$DevOnlyLua` (ZeDUI/tools/release/stage_workshop.ps1:136), so it ships.
c20-L2: dead. `KIND_LABEL` / `ST.KIND_LABEL` appear only at Stations.lua:157-159; the three `UI_ZeD_Station_Kind*`
  keys are named nowhere else in the Lua (the translation files only).
c20-L3: dead in effect. `_thermalGridScrollZone` is only ever set to nil (ThermalTab.lua:431), so
  `_buildThermalGridScrollFocusable` (ZeD_CharacterWindow.lua:3205) always returns {}; it is still called at
  ZeD_CharacterWindow.lua:3265, so remove the call with it.
c20-L4: dead. Nothing assigns `TW.footer` (no `.footer =` anywhere in 42 or the tools), so RadioTab.lua:772 and
  :860-862 never run; no code reads a `brand` field of `TW.INFO` (the `.brand` readers are the dashboard's own).
c20-L5: dead. No plate sets `bulbInk` (the name appears only at WatchMini.lua:37 and :186), so `_zones` is always
  nil and `zink` always returns its first argument; `fit()` (:81-83) only returns `M.zoom(), 0, 0`.
c20-L7: dead arm. WindowCurtain.lua:270 returns when `win._halves` is set, so the `ZeD.Halves.titleShift(win)` arm
  at :277 cannot be taken.

## c21

Proposed

- c21-L1 ZeD_ActionBar.lua:638-642 and 761-766: the sweeping "no end" bar is never drawn in the game. Every no-end state has an icon (AB.state lines 469 and 493, AB.iconOf always returns a table) and returns at 624-627 or 755; an add-on's job line has no icon but is sent to the thought bubble (line 914) and returns at 755. Only the QA sims reach these lines (action_bar_ryg_sim.lua:143, test_actionbar.py:242). Remove with those two sim cases, or leave a one-line note that they are sim-only.
- c21-L2 ZeD_ActionBar.lua:613 (AB.sizeVerbose) and 716 (AB.drawVerbose): not called by the game; AB.sizeVerbose repeats AB.verboseWidth (line 660). Their only callers are QA tools (rt_hud.lua:683, test_actionbar.py:222-227). Point the tools at verboseWidth and drawVerboseBody and drop both.
- c21-L3 ZeD_ActionBar.lua:468 and 482: `job.walkFor` is written and cleared and read nowhere (mod and tools grepped). Remove both lines.
- c21-L4 ZeD_Admin.lua:41: `WATCH_IDLE_MS` is declared and never read (its own comment says so). Remove the line.
- c21-L5 ZeD_AdminCards.lua:1526-1528: the label's text is set from `getText("IGUI_RolesList_Edit")` and overwritten two lines later. Build it with the final text.
- c21-L6 ZeD_ActionBar.lua:285: the comment "built once per type, not every frame" is wrong for types outside AB.LABELS (see c21-S1). Fix with S1.
- c21-L7 WindowHalves.lua:692 and Organisms.lua:169: the same `pairWindows()` twice. Export one (for example ZeD.Halves.pairWindows) and use it in both.
- c21-L8 ZeD_AdminCards.lua:875 (M.myRoleName) and 1488 (M.allCaps): model functions that live in the cards file; they belong in ZeD_Admin.lua beside M.role. Move only if that file is touched anyway.
- c21-L9 ZeD_Admin.lua:400-403 (M.kick) and 472-476 (gameBanUser): they always send `-r "<reason>"`, while the file's own rArg (line 573) exists because the game refuses a line with an empty quoted reason. Not reachable today (the cards hold the button until a reason is typed, P.reasonGate), but one helper for all four would close it: move rArg above M.kick and use it there.

Second look

c21-L1 (ZeD_ActionBar.lua:638-642 and 761-766, the sweeping no-end bar): dead in the game. Every no-end state carries an icon (AB.state 469-470 and 493; AB.iconOf always returns a table, line 102; an end state is a copy of the last one, 526-527) and leaves at 624-627 or 755; an add-on's job state has no icon but always goes to the thought bubble (914) and leaves at 755 on phase "job". Still used by QA tools only: ZeDUI/tools/qa/action_bar_ryg_sim.lua:143 and ZeDUI/tools/qa/test_actionbar.py:242 (states with noend and no icon).
c21-L2 (AB.sizeVerbose line 613, AB.drawVerbose line 716): dead in the game. AB.sizeVerbose is called only by AB.drawVerbose (717), and AB.drawVerbose by nothing in 42/. Still used by QA tools: ZeDUI/tools/qa/rt_hud.lua:683, ZeDUI/tools/qa/test_actionbar.py:222 and 227 (and named in FEATURE_MAP.md:486).
c21-L3 (job.walkFor, ZeD_ActionBar.lua:468 and 482): dead. Written and cleared, read nowhere in 42/ or ZeDUI/tools (the walkFor in ZeD_Reader.lua:1169 is another, local function).
c21-L4 (WATCH_IDLE_MS, ZeD_Admin.lua:41): dead. Declared, read nowhere.
c21-L5 (ZeD_AdminCards.lua:1526): dead write. The getText value is replaced at 1528 before anything reads it.

## c22

Proposed

- c22-L1 42/media/lua/client/ZeD/ZeD_Belt.lua:125 and :319: `_call` and `call` are the same helper written twice; keep one, declared at the top.
- c22-L2 42/media/lua/client/ZeD/ZeD_Belt.lua:1463: the comment says the layout rebuilds the box tables every frame; it has been cached since `_layoutCached` (it is still the reason sameBox exists, see B1).
- c22-L3 42/media/lua/client/ZeD/ZeD_Belt.lua:2153: `side:match("^[\1-\127\194-\244][\128-\191]*")` is a UTF-8 byte pattern, but the game's Lua strings are whole characters, so a non-Latin first letter never matches and the whole word is kept. No visible effect today (every shipped side mark is one or two letters); `side:sub(1, 1)` does what was meant.
- c22-L4 42/media/lua/client/ZeD/ZeD_BodyFigure.lua:1093-1147 and 1242-1268: the figure is never a child panel (five creators, all draw with drawAt: EquipmentTab:888, HealthTab:871, ThermalTab:642, ObjectCardMedic:253, ModSupport/TIYL_JournalBook:484), so render, getDrawParams, hitTest, the three mouse handlers and the onPartHover/onPartClick fields are never reached. About 90 lines to drop.
- c22-L5 42/media/lua/client/ZeD/ZeD_BodyFigure.lua:35: `_canvasFor(fig)` returns two constants whatever it is given; use CANVAS_W and CANVAS_H.
- c22-L6 42/media/lua/client/ZeD/ZeD_BodyFigure.lua:1176 (and 1140): `ZeD.colorBlend(...)` makes a table every frame for the ruler's tint, while drawChart (987-993) works the same tint out with no table; use that sum in drawAt too. Line 924 also joins a key string every frame; two booleans compared would do.
- c22-L7 42/media/lua/client/ZeD/ZeD_AdminZones.lua: the map pick and the card open the World window with a hard-coded player 0 (`openTab(0, ...)`); fine while admin cards are the first player's only, worth a note beside it.
- c22-L8 42/media/lua/client/ZeD/ZeD_Belt.lua:3390 (_drawPadList): the list's header is drawn even with nothing in the list; harmless, but Up with an empty list already leaves the belt (3259), so the empty case can return early.

Second look

c22-L4: dead. ZeD_BodyFigure's render (1131), getDrawParams (1093), hitTest (1111), onMouseMove (1242), onMouseMoveOutside (1253), onMouseDown (1263) and the onPartHover / onPartClick fields (887-888) have no caller in v12/42 or v12/ZeDUI/tools: the five creators (EquipmentTab.lua:888, HealthTab.lua:871, ThermalTab.lua:642, ObjectCardMedic.lua:253, ModSupport/TIYL_JournalBook.lua:484) only call initialise() and drawAt, never instantiate, addChild or addToUIManager; getDrawParams and hitTest are used only by each other, render and onMouseMove. hitTestAt, getPartRects and selectedPart are still used and stay. The tools' tests (physpx/test_body.py, test_chart.py, test_wounds.py) only stub ISPanel's render and mouse handlers for derive and call drawAt and hitTestAt.

## c23

Proposed

- c23-L1 ZeD_Bubbles.lua:955 and ZeD_ActionBar.lua:892: B.poll runs from both the OnTick hook and the action bar's
  prerender (which also runs while paused). One is enough; if the prerender call is kept for paused frames, say so
  there, else drop it (the tick's copy also skips dead and asleep players, the prerender's comes after that test).
- c23-L2 ZeD_Bubbles.lua:759 and :857-858: the notes and the notice balloons always draw their shadows, while the
  speech balloon and the clouds leave them out in performance mode (:499, :508, the comment at :477). Wrap the two
  shadow draws in `if not plain()` so the over-head pieces match.
- c23-L3 ZeD_CarRadio.lua:340 and :629-630: dead branches. "vol" and "tune" are kind "turn" on all six plates
  (PhysPx.lua radio_* hits), so labelA returns at :337 and onJoypadDown takes the knob branch at :621 before these
  lines can run. Remove them.
- c23-L4 ZeD_CarRadio.lua:26-27, :38-39 and :834: the header and the comment still describe the controller as it
  was before punch list 228k ("up / down on a knob turns it", "left / right turn a stepper"). The code is "A grabs,
  then the D-pad turns" (dirPad, :646). Reword the three comments.
- c23-L5 ZeD_CarRadio.lua:92: UI_ZeD_RadioPrompt_Move ("Move / turn") is never read (the strip uses
  UI_ZeD_Map_PadMove, :321). Drop the default and the key from shared/Translate/*/UI.json.

Second look

c23-L3 (ZeD_CarRadio.lua:340): dead. labelA is only called from drawPadStrip, after _hits is built (:304) and
  focusId is made valid (:305); "vol" and "tune" are kind "turn" on all six car plates (PhysPx.lua:431-640), so
  isKnobFocused returns at :337 first.
c23-L3 (ZeD_CarRadio.lua:629-630): not fully dead: still used at ZeD_CarRadio.lua:627-631 for the one frame between
  R.toggle (focusId = "vol", _hits = {} from :124) and the first prerender, when focused() is nil and isKnobFocused
  is false. Without the two lines an A press in that frame would run press("vol"). Keep them or guard on empty _hits.
c23-L5 (UI_ZeD_RadioPrompt_Move): dead. Only the default at ZeD_CarRadio.lua:92 and the Translate/*/UI.json rows;
  no read in v12\42 or v12\ZeDUI\tools, and no key is built from "UI_ZeD_RadioPrompt_" by joining strings except
  LABEL_A's own entries.

## c24

Proposed

- c24-L1 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:2034: a debug `print("[ZeD.Input] Focus: stack row ...")` runs on every controller press on a stack row and writes to console.txt (the column twin at 2185-2188 has none). Remove it.
- c24-L2 :4579-4614: `ZeD_CharacterWindow.openTab` is defined here and again in Overrides/CharacterInfo.lua:61, which loads later and is the one in use (the comment here says so). Delete this copy.
- c24-L3 :1203 and :4494: `togglePinSkill` is declared and assigned and never called (three hits in the whole mod, two of them these, one a comment). Delete it, or wire it if the skill row's menu was meant to use it.
- c24-L4 :4785: `mcColumnEls` is built at open and never used. :7094: `alwaysRebuild` is always false. :3764-3765: `font` and `fontH` in drawTabStrip are computed every frame and never used. Remove all four.
- c24-L5 State written at open and read nowhere: `_mcPrevTab`, `_mcPrevDrawerMode`, `_mcPrevDrawerOpen` (4739-4741), `_journalSubTabZones` (4936), the `_map*` tool fields (4962-4968; the readers are in the World window and MapsTab on their own windows), `_identityTimer` (4974), `_identityScrollOff` (4977; IdentityTab.lua:1807 writes it too, nothing reads it), `_equipBodyFigure` (4994), `_equipCardH` (4995), `_tabUnder` (5151 and 23 other writes across the mod, no read), `_preDrawerW` (1416, 5078, 5101, 5463, 6415 and others, no read), `_containerSortByWT` (1544, 6653). Remove.
- c24-L6 :4626-4640 and :4697-4711: the close steps are written twice and are the same today; `toggle`'s close branch can call `win:close()`.
- c24-L7 The "snap the width and keep the right edge" block (`setWidth(snapW)`, `setX(_anchorRightEdge - snapW)`, `_lastSetX`) is repeated about ten times (712-719, 864-866, 1390-1399, 1407-1413, 5052-5061, 5091-5097, 6557-6578, 6675-6695). One local helper would carry it; the tab strip's click (5040-5105) and `_switchTabForNav` (1380-1420) are near copies of each other.
- c24-L8 :1958-2103 and :2124-2264: the main list's and the columns' row stop builders are near copies (the print in L1 is one place they have drifted). :5858-5867 and :5902-5911: the drawer's column drag code is written twice.
- c24-L9 :8182-8210: `if Events.OnResolutionChange then` is not closed until 8210, so `_refitChars` and its two event registrations sit inside it. It works because the event exists; close the `if` after 8183.
- c24-L10 Comments at 880, 897, 1089-1090, 1443 and 8069-8070 say the file or a function is near Kahlua's 200-local limit. Measured: the main chunk has 134, the largest function 126 (see below). The comments steer new code into `ZeD_CharacterWindow.*` fields for no reason; correct them with the numbers.
- c24-L11 :6587-6594: changing the strip's sort mode rebuilds `_containerOrder` as 1..n, so going weight, type and back to manual drops a hand-made order. Unverified whether PageButtons puts the kept order back afterwards; if not, keep the manual order aside while a sort is on.

Second look

c24-L2 (openTab at 4579-4614): dead in the shipped game, but not safe to delete as is. Overrides/CharacterInfo.lua:61 redefines it and requires this file (line 27), yet that file returns at line 30 (`if not ISCharacterInfoWindow then return end`) before its own definition; this copy is what AdminTab.lua:79, ServerTab.lua:238, WorldRoutes.lua:261, ContainerControls.lua:1366 and ZeD_ClaimCards.lua:1675 and 1703 would call then. Delete it only with the override's definition moved above that return.
c24-L3 (togglePinSkill, 1203 and 4494): dead. No call in 42 or the tools; `skillRowMenu` goes to `ZeD.Pins.skillMenu`. ZeDUI/tools/qa/FEATURE_MAP.md:220 still names it and wants its row edited with the removal.
c24-L4 (mcColumnEls at 4785): dead, one hit in the whole mod and tools. (alwaysRebuild at 7094): always false; ZeD_WorldWindow.lua:5874 has its own local of the same name and ZeDUI/tools/qa/animals_quick_sim.lua:1933 matches that World line as text, so leave the World one alone. (font and fontH at 3764-3765): dead inside drawTabStrip, no other use between 3749 and 3957.
c24-L5: dead, no read in 42 or the tools: `_mcPrevTab`, `_mcPrevDrawerMode`, `_mcPrevDrawerOpen` (4739-4741), `_journalSubTabZones` (4936), `_identityTimer` (4974), `_equipBodyFigure` (4994), `_equipCardH` (4995), `_preDrawerW` (ZeDUI/tools/qa/bxr_craft.lua:461 writes it, nothing reads it), `_containerSortByWT`, and the seven `_map*` fields on this window (4962-4968; their readers are MapsTab.lua and ZeD_WorldWindow.lua on the World window).
c24-L5 `_identityScrollOff`: still used at ZeDUI/tools/qa/gallery_v1_c3_a.lua:317 and ZeDUI/tools/qa/zedqa_cohesion_walk.lua:1041 (QA scripts read it off the window; IdentityTab.lua:1807 writes it). Keep it or change those two scripts with it.
c24-L5 `_tabUnder`: no read in 42, but still used at ZeDUI/tools/qa/loot_drawer_fallback_sim.lua:17-18 (the sim checks the fallback clears it) and in archived QA scripts. Removing the writes means editing that sim.

## c25

Proposed

- c25-L1 ZeD_Chat.lua:142, :160, :583: `_dirty` is set on the window and read nowhere in the mod. Remove.
- c25-L2 ZeD_Chat.lua:620: `self._slowNote = true` is read nowhere (the status line reads `C.slowLeft()`). Remove.
- c25-L3 ZeD_Chat.lua:1076: `function ZeD_ChatWindow:render() ZeD_Window.render(self) end` only calls its parent. Remove.
- c25-L4 ZeD_ClaimCards.lua:1060: `if C.fac or (C.qaHold and C.fac) then` is `if C.fac then`.
- c25-L5 ZeD_CommunityCards.lua:746: `ZeD.Safe.register("community", ...)` runs only inside `P.classes()`, on the first join screen. It works because the handler is only about that window, but every other piece registers at load; a line of comment or a move to file level would say so.
- c25-L6 ZeD_CommunityCards.lua:1106-1126: `P.showNote` adds a panel that nothing removes. Harmless on the disconnect screen today; keep a reference and remove the last one first so a second call cannot stack two.
- c25-L7 ZeD_ConsoleCommands.lua:3-20: the header says the list is the registry of 42.22.2 and that sending is "unproven in game until QA's multiplayer run". The game is 42.23 now; say which build the list was last checked against and whether that run has happened.
- c25-L8 ZeD_ConsoleCommands.lua:38: `CC.DISABLED` is used nowhere in the mod (the three commands are simply not in the list). Keep as a note in the comment or remove the table.
- c25-L9 ZeD_ConsoleCommands.lua:281-301: `CC.shown` and `CC.total` each run `CC.visible` over all 73 commands, back to back, once a second (ConsolePages.lua:254 and :268). `CC.visible` asks `CC.server()` and `isCoopHost()` through a pcall per command; read both once per walk.
- c25-L10 ZeD_ConsoleComplete.lua:261-262: `prev` is the same character as `sep` three lines up; the test can use `sep`.
- c25-L11 ZeD_ConsoleComplete.lua:185-192: a block comment (`--[[ ... ]]`) is read as a line comment, so its later lines count as code and get suggestions; and a name right after `..` with no space (`"a"..getP`) gets none (:274). Both small; a line in the header would do if left.
- c25-L12 ZeD_Chat.lua:3 and :361: two em dashes in comments are the lot's only non-ASCII characters (comments only, so no effect in game).

Second look

c25-L1 (`_dirty` on the chat window): dead. Set at ZeD_Chat.lua:142, :160, :583 and read nowhere in 42/ or ZeDUI/tools (two QA scripts, gallery_v1_mp_shot.lua and mp_surfaces_shots.lua, also only set it; they keep working if the mod's three lines go).
c25-L2 (`_slowNote`): dead. Set at ZeD_Chat.lua:620, read nowhere in 42/ or ZeDUI/tools.
c25-L8 (`CC.DISABLED`): dead. Only its own line, ZeD_ConsoleCommands.lua:38; no other "DISABLED" in 42/ or the tools names it.
c25-L3 (`ZeD_ChatWindow:render` at :1076): not a dead-code claim; it only calls its parent, which the class inherits anyway, so removing it changes nothing.

## c26

Proposed

- c26-L1 ZeD_ContextMenu.lua:79-85, 308-312, 329, 340, 346-350, 358-368, 371, 382-386, 395, 461-465, 101 and
  822-827: left from the removed label and target card. The label-x and strip-width animations, `cache.labelX`,
  `labelY`, `cardY`, `cardX/W/H`, `assemblyLeft/Right`, `balloonX/Y/W/H`, `_ctx.parentDef` (a `_currentParent()`
  walk every frame) and `_hoveredId` are written each frame and read by nothing (grep over v12 and the QA tools:
  only `stripW`, `firstVisible` and `trackOriginX` are read outside). The two dead animations also restart the
  one clock the live slide uses (`_animStartMs`, :311 and :363). Change: delete them.
- c26-L2 The lazy fill of a submenu is written three times: ZeD_ContextList.lua:262-276 (childrenOf),
  ZeD_ContextMenu.lua:658-678 (confirm) and ContextMenuRegistry.lua:1015-1030 (Registry.childrenOf). They have
  drifted: only the registry's copy calls `bugDown(def)`, so a Debug submenu filled on drill-in misses its bug
  icons in both menus. Change: both menus call `Registry.childrenOf(def, self._ctx.target)`.
- c26-L3 ZeD_ConsolePages.lua:843-847, 852, 866, 872, 879, 926, 944, 959, 963, 969, 973: `if self._drawCmds`,
  `self._cmdStatus`, `self._cmdMouseDown` and the other eight guards test functions this same file defines, so
  they are always true and the "Coming" branch at :845-847 can never run (left from when Commands was a later
  file). Change: call them directly and drop the branch.
- c26-L4 ZeD_CraftOptions.lua:192 and :204 against :60: a failed press is counted under `z.id` ("source:row") and
  a failed pick under `row.id`, but the test that leaves a mod's choices off reads `fails[s.id]`. So only read
  errors ever switch a source off, against the header's "after FAILS of them its choices are left off". Also
  `fails` is never emptied for a new game, where its twin ZeD_CraftExtras.lua:350-351 empties its own. Change:
  count all three under the source id (`spec.src` is on hand through the zone's row), and reset on OnGameStart.
- c26-L5 ZeD_ConsoleLog.lua:536: `r.tLast` is set and read nowhere. :849 and :898 say the export goes to
  Zomboid/Lua; on 42.23 L.fileWriter writes to the mod's own storage folder (:57-61). Change: drop the field,
  fix the two comments.
- c26-L6 ZeD_ControllerMap.lua:11 says "A or B, Escape or the close box close it"; :232 closes on B only, on
  purpose ("A has no job here"). Change: fix the header line.

Second look

c26-L1: mostly dead, one part still used. The label and strip-width animations, `cache.labelX`, `labelY`, `cardY`,
`cardX/W/H`, `assemblyLeft/Right`, `_ctx.parentDef` (with `_currentParent`) and `_hoveredId` are read by nothing
in `v12\42` or the tools (tools/qa/strip_page_sim.lua:72-73 and :217-218 only seed the animation fields).
`cache.balloonX/Y/W/H` are still used: tools/qa/bx_context.lua:333-339, dn_footer_head.lua:549-552,
kiss_deck.lua:716-717, kiss_loot.lua:1379. Keep those four (ZeD_ContextMenu.lua:461-464).
c26-L3: dead. `_drawCmds`, `_cmdStatus` and `_cmdMouseDown` are defined in the same file
(ZeD_ConsolePages.lua:613, :641, :660), so the guards are always true and the "Coming" branch at :845-847 cannot run.
c26-L5: dead. `r.tLast` is written at ZeD_ConsoleLog.lua:536 and read nowhere in `v12\42` or the tools.
c26-L4 (not a dead code claim, checked in passing): holds as written. ZeD_CraftOptions.lua:192 counts under
`z.id`, :204 under `row.id`, and :60 reads only `fails[s.id]`, so those two counts are never read.

## c27

Proposed

- c27-L1 42/media/lua/client/ZeD/ZeD_Dashboard.lua:1595-1609, 1692-1711, 1804-2301, 994-999, 1644-1654 and the `plain` branches at 2334-2336 and 2413-2418: the simple strip never runs in a player's game. ZeD.Settings.dashSimple() returns false for everyone (Settings.lua:842-846, "the plain strip is retired"), so D.simple() is always false; only the QA sims switch it on (dash_extras_sim, dash_odo_sim, vskdash_sim, zedqa_dash_form). About 650 lines. Keep _plainPlan, _hitEnabled, _pubState and D.applyPublished (the plate uses them). Remove the strip with its sim cases, or say at its head that it is kept on purpose. ZeD_SeatPopout.lua:112 and ZeD_SirenController.lua:219 read the same dead switch.
- c27-L2 42/media/lua/client/ZeD/ZeD_Dashboard.lua: a passenger never has a dash (D.show 2693-2699, prerender 2344), so the passenger code cannot run: the header line 27 ("Passengers see the dash read-only"), _odoAsk 1211-1225 with its call at 1200 and constants at 1061 (the DP.ASK command is never sent), the asking marks in D.odoFig 1312-1316, the `else` at 2357 (VSKDash V.figures), the Passenger word at 2269-2272 and 2434-2440, the `not self._driver` guards at 937 and 995, and the comment at 2728. D.odoFig's write of the figures (1309-1311) is still live and should stay.
- c27-L3 42/media/lua/client/ZeD/ZeD_DeskNotes.lua:276-288: N.sticky and N.saveSticky have no caller in the mod since Pasties (only desk_notes_sim.lua); the header lists ZeD_desk_sticky.txt twice (lines 9 and 12), once as live. Remove both functions and the first header line, or mark them as kept for the sim.
- c27-L4 42/media/lua/client/ZeD/ZeD_DebugConsole.lua:2663-2664, 2692: DC.frame is added to OnPreUIDraw for every player and does a pcall of isDebugEnabled each frame before it returns. Debug mode is fixed for a launch: test it once and add the handler only then (or keep the answer).
- c27-L5 42/media/lua/client/ZeD/ZeD_Dashboard.lua:689, 1697: ACT.mode (an empty function) and CLIMATE_IDS.mode have no control behind them; no plate in DashPx.lua has a "mode" hit.
- c27-L6 42/media/lua/client/ZeD/ZeD_Dashboard.lua (whole file): the main chunk declares about 150 locals (141 at top level, plus the loop and the do block). The limit is 200; removing the strip (L1) would take about 30 off.

Second look

c27-L1: dead in a player's game (ZeD.Settings.dashSimple returns false, Settings.lua:842-846; D.simple at
ZeD_Dashboard.lua:1609 has one reader, 2334, and _plain one caller, 2414). Still used by the QA tools, which swap
the setting in: ZeDUI/tools/qa/dash_extras_sim.lua:124, dash_odo_sim.lua:153, vskdash_sim.lua:130; also read at
ZeD_SeatPopout.lua:112 and ZeD_SirenController.lua:219 (always false there).
c27-L2: dead in the game: prerender returns for anyone but the driver at ZeD_Dashboard.lua:2344, before _trip and
_odometer, so _odoAsk (called only at 1200) always leaves at 1212 and Pr.ASK is never sent from 1224; the
`not self._driver` branches at 2357 and 2434 cannot run. Only a comment in ZeDUI/tools/qa/extras_sim.lua:1517 names it.
c27-L3: dead in the mod (N.sticky and N.saveSticky have no caller under 42); still used at
ZeDUI/tools/qa/desk_notes_sim.lua:64, 135-146, 189, 202.
c27-L5: dead (no hit, head unit control or _fire call with the id "mode" anywhere in 42 or ZeDUI/tools; only
ACT.mode at ZeD_Dashboard.lua:689 and the CLIMATE_IDS entry at 1697).

## c28

Proposed

- c28-L1 42/media/lua/client/ZeD/ZeD_HairBeard.lua:1427-1454 with 1120-1125 and 1391: drawHeads only ever makes "len" rows (1413, 1417), so the "color" swatch, the name text, the "Grows back" words (`UI_ZeD_Hair_GrowsBack`, used nowhere else), the local `tc` and the helper `colOf` are never reached. Change: delete them; the loop keeps the label, the bar and its word.
- c28-L2 42/media/lua/client/ZeD/ZeD_FocusPaint.lua:289 and 366-369: `FP.paint = FP.mark` ("a second name kept so either name works") and `FP.handWidth` have no caller anywhere in the mod (grep: 0 uses of Focus.paint, 0 of handWidth). Change: delete both.
- c28-L3 42/media/lua/client/ZeD/ZeD_GuideBubble.lua:107: `if isServer and isServer() then return end` in a client file never fires (isServer() is false on a client in multiplayer), so the bubble does run on servers while the header says it does not. Change: delete the line, or write `isClient()` if staying off servers was meant, and make the header say which.
- c28-L4 42/media/lua/client/ZeD/ZeD_DpadWheels.lua:1583: `ISContextMenu.get = origGet` after the loop repeats the put-back each pass of the loop already makes. Change: delete it (or keep only this one and drop the one inside, if no pass can leave early).
- c28-L5 42/media/lua/client/ZeD/ZeD_HairBeard.lua:485 and 430: `local st = win._hb` in buildRows and hairRow's `cur` parameter are never read. Change: delete them (buildRows then needs no `win`).

Second look

c28-L1: dead. rowsDef gets only "len" rows (ZeD_HairBeard.lua:1413, 1417), so 1431-1433, 1437-1447 and 1452-1454 are never reached; colOf (1120) has its one caller at 1438; `tc` (1391) is read only at 1446; UI_ZeD_Hair_GrowsBack is read only at 1432 (it stays in the 30-odd language files).
c28-L2: half right. `FP.paint` (ZeD_FocusPaint.lua:289): dead in code (no caller in 42 or ZeDUI/tools; docs/specs/COHESION_SPEC.md:118 still names `ZeD.Focus.paint` as the one function, so fix the spec with it). `FP.handWidth` (367): still used at ZeDUI/tools/qa/rt_pad.lua:681 (the release test's "the hand stays on the screen" check, also FEATURE_MAP.md:936). Do not delete it.
c28-L3: dead. ZeD_GuideBubble.lua:107 is in a client file; isServer() is false there in single player and on a client.
c28-L4: not a dead code claim (a repeated put-back); not checked further.
c28-L5: dead. `cur` in hairRow (ZeD_HairBeard.lua:430) and `st` in buildRows (485) are not read in their functions.

## c29

Proposed

- c29-L1 ZeD_Keyboard.lua:216-226 (cancel), :596-617 (askClose), :620-629 (onCloseAnswer), :429 (KEY_HELP.cancel): no caller since punch list 235 made B "Back" (pressKey :314 and onJoypadDown :663 call accept). So an opener's onCancel never fires (KB.edit :748, TabFind.lua:753). The header at :7-11 ("B cancels ... Cancel puts the field back as it was") and TabFind.lua:740 say the opposite of the code. Remove the dead functions and the onCancel plumbing, or wire a cancel back in; fix both comments.
- c29-L2 ZeD_Keyboard.lua:631-639 (getFooterPrompts) and the keyHelp / o.help fields: footerHeight() is 0 for this window, so they look like leftovers (not checked whether Help is drawn elsewhere). Remove if unused.
- c29-L3 ZeD_HintStrip.lua:236 derives from ZeD_Panel with no `require "ZeD/ZeD_Panel"`; it loads only because InventoryRenderer.lua, earlier in the alphabet, requires it. Add the require.
- c29-L4 ZeD_HintStrip.lua:103-105 (keyDoes) tests for openDoor, closeDoor, openWindow, closeWindow, climbInWindow, climbFence and climbOverWall; 42.23's getBestInteractButtonAction does not put those functions on the interact prompt (doors and windows give nil there), so those arms never match. Trim to what the game sets, or note why they stay.
- c29-L5 ZeD_HintStrip.lua keyboard strip reads only bp.aPrompt; the game puts the interact prompt on whichever button is bound to CharacterJoypadButtonBinding.Interact, so a remapped pad binding empties the keyboard strip. Read the prompt of the bound button (edge case, low).
- c29-L6 ZeD_HiddenFacts.lua:444-473: the Rules.* wraps have no once-guard (W.open has F._openHooked), so a file reload in debug stacks the added pages twice. Add the same guard.
- c29-L7 ZeD_InMemoriam.lua:709-714: the comment says "the second goes" but the code drops the first of two adjacent rules. Fix the comment.
- c29-L8 ZeD_KeyboardMap.lua:270-281 (KM.resetAll) repeats the loop of currentLines (:211-222) with defaultKey in place of getKey; one helper taking the key function would do. Goes away if B1's change drops the file writing.
- c29-L9 ZeD_InMemoriamView.lua:138-139: the comment says the facts are laid out once; the code does it twice a frame (see S5).

Second look

c29-L1: askClose and onCloseAnswer are dead (no caller in v12\42 or v12\ZeDUI\tools); KEY_HELP.cancel is dead (no key has the id "cancel"; the only key defined at ZeD_Keyboard.lua:81 is "back"). ZeD_Keyboard:cancel is still used at ZeDUI/tools/qa/zedqa_prompts.lua:117 (not in a pcall), ZeDUI/tools/qa/hfr_prompts.lua:81 and :97, ZeDUI/tools/qa/gallery_b19_b.lua:397, ZeDUI/tools/qa/gallery_v1_c2_house.lua:129 and ZeDUI/tools/qa/archive/zedqa_testlang.lua:237 and :545: no caller in the mod itself, so an opener's onCancel (ZeD_Keyboard.lua:748, TabFind.lua:753) never fires in play, but removing cancel breaks those scripts unless they move to accept or hide.
c29-L2: ZeD_Keyboard:getFooterPrompts is dead (its only way in is ZeD_Window's footer at Organisms.lua:1230, gated by footerHeight() > 0, and ZeD_Keyboard.lua:110 answers 0; no tool calls it on the keyboard). keyHelp and o.help are still used at ZeD_Keyboard.lua:499 into Molecules.drawButton, which also feeds the hover hint (Molecules.lua:405), so those stay.
c29-L4: partly wrong. openDoor, closeDoor, openWindow and closeWindow are put on no prompt by 42.23 (no setter in the game's Lua), so those four arms are dead. climbInWindow, climbFence and climbOverWall are still set by the game (ISButtonPrompt.lua:813-884, setButtonBindingPrompt on the ClimbThrough button) and reach the strip's aFn test when that binding sits on A, so those three stay.

## c30

Proposed

- c30-L1 42/media/lua/client/ZeD/ZeD_MailStore.lua:342: `d.retN` is counted and never read or saved. Drop it.
- c30-L2 42/media/lua/client/ZeD/ZeD_MainMenuDescEdit.lua:333: `self.edit.font and T.fontF2 or T.fontF2`, both arms the same. Use T.fontF2 (or self.edit.font if that was meant: then the height is measured in a face the field does not draw in).
- c30-L3 42/media/lua/client/ZeD/ZeD_MainMenu.lua:1972-1973: the "shout" arm can never run; `kind` is always "para" (:1777).
- c30-L4 42/media/lua/client/ZeD/ZeD_MainMenu.lua:893 and :2063: `MM.readyChecks = MM.readyChecks or {}` twice. One is enough.
- c30-L5 42/media/lua/client/ZeD/ZeD_MainMenu.lua:1655: the comment says hidden panels get no update; they do (see c30-S3). Fix the comment so the next reader is not misled.
- c30-L6 42/media/lua/client/ZeD/ZeD_Mail.lua: M.why and M.lastNote are set and read by no card (only the sims). Either show them (c30-S2) or drop them.
- c30-L7 42/media/lua/client/ZeD/ZeD_LootCard.lua:78-82: the rotten, fresh, stale test is written three times (here, ItemFactsPanel.lua:290, ZeD_DpadWheels.lua:973) with three different "never goes off" limits (1000000000, 1000000000, 1e6). One helper.
- c30-L8 42/media/lua/client/ZeD/ZeD_MainMenuDescEdit.lua:504-505: the leave question's Keep ends with finish(true) without the over-the-limit test that grays "Use this description" (:517). Not checked what the Workshop window does with a text over the limit.

Second look

c30-L1 (d.retN, ZeD_MailStore.lua:342): dead. Written there, read nowhere in v12/42 or v12/ZeDUI/tools.
c30-L3 ("shout" arm, ZeD_MainMenu.lua:1972-1973): dead. `kind` is only ever "para" (:1777); no other "shout" in the file.
c30-L6 (ZeD.Mail's M.why and M.lastNote): not read by any shipped file, but still used by QA tools: M.why at ZeDUI/tools/qa/mail_sim.lua:312 and :547, zedqa_b8_mp_bob_mail.lua:70, zedqa_b8_mp_bob_mail_offline.lua:67; M.lastNote at ZeDUI/tools/qa/zedqa_b8_mp_bob_mail_offline.lua:72. Keep both unless those checks change. M.stopped is read nowhere at all.

## c31

Proposed

- c31-L1 ZeD_MainMenuDocs.lua:25-36 and ZeD_MainMenuMail.lua:41-51: `when()` is written twice. Mail already shares its copy (`MM.mailWhen`, :52); Docs can use that. The comment says "Nov 7, 9:42 PM" but the fallback prints a 24-hour "21:42".
- c31-L2 Copies of small helpers: `clockStep` in Host:30, Join:47 and JoinMore:53; `formLabel` in Join:911 and JoinMore:58; `comboText` in Host:38 and Looks:54; `s()` in Host:37, Join:56 and JoinMore:51. One copy each on MM.ui would do.
- c31-L3 The MM.wheel wrappers in Join:1271, JoinMore:593 and Looks:1105 take `MM.wheel` as it is; Docs:260, Mail:588, Memoriam and DesktopPick keep the base once (`MM._docsWheelBase`) "so a Lua reload never wraps the wrapper". Use the same guard in all, or in none.
- c31-L4 ZeD_MainMenuDocs.lua:237 the controller prompt says A = Open, but the first A on a row only picks it (:192); the second opens. Either let the pick follow the D-pad (with the joyDir of B3) or word the prompt Select.
- c31-L5 ZeD_MainMenuJoinMore.lua:468-480 (ZeD_MMSrvForm:edit) and ZeD_MainMenuLooks.lua:1011-1017 open the game's on-screen keyboard by hand; the fields of Join, Host and Memoriam go through UI.fieldStop and those of Docs and Mail through MM.editField (punch list 252). One way for all fields.
- c31-L6 ZeD_MainMenuModLooks.lua:61 `walk(panel, el, ...)` never uses `panel`; drop the parameter.
- c31-L7 ZeD_MainMenuMail.lua:575 `function ZeD_MMMail:keyOther(key) return false end` does what having no keyOther does (MM.keyRelease returns false); it can go.

Second look

None of L1 to L7 says code is dead or never called. Two near ones, checked:
c31-L6: true, `panel` is never read in walk (ZeD_MainMenuModLooks.lua:61-74; only passed on to itself at :70).
c31-L7: still called at ZeD_MainMenu.lua:3340 (MM.keyRelease), but true that removing it changes nothing: the next line returns false.

## c32

Proposed

- c32-L1 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:102, 586: orderSectionHook is an empty method nothing replaces (its own comment says so), called once per place in every view build. Remove both.
- c32-L2 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:283: orderStates is "kept for older callers"; no caller anywhere under v12 (only a comment at ZeD_MainMenuMods.lua:1248). Remove.
- c32-L3 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:60 sets self.find.onTextChange to the same function ZeD_MainMenuMods.lua:129 already set.
- c32-L4 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:1103, 1139, 1189: bare extra(old), extra(name), extra(pname) calls whose result is not used and that create nothing.
- c32-L5 The tag's width and drawing are written three times: ZeD_MainMenuMods.lua:1492-1503 (through ZeD.Atoms.tagW), ZeD_MainMenuModsFiles.lua:39-48 and ZeD_MainMenuModsOrder.lua:49-52 (worked out by hand). One helper would keep them from drifting.
- c32-L6 42/media/lua/client/ZeD/ZeD_MainMenuModsFiles.lua:406-409: the comment for drawFileCard sits above copyText.
- c32-L7 Two ways to color a folder live side by side: labels (ZeD_modfolders.txt, the swatches in the folder's pane, ZeD_MainMenuModsFolders.lua:1059-1063) and colors (ZeD_folder_colors.txt, the Color menu, 704-768). For the build to decide whether both stay.
- c32-L8 activeSet, jlist, model and firstFrom are each defined again in two or three of these files (ZeD_MainMenuMods.lua:657 and ZeD_MainMenuModsFolders.lua:55; ZeD_MainMenuModsOrder.lua:623 and ZeD_MainMenuModsFolders.lua:45).

Second look

c32-L1 (orderSectionHook): not dead by the letter, still called at 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:586; the body at :102 is empty and nothing in v12/42 or v12/ZeDUI/tools replaces it, so the call does nothing.
c32-L2 (orderStates): dead. Defined at 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:283; the only other hit in v12/42 and v12/ZeDUI/tools is a comment at ZeD_MainMenuMods.lua:1248.

## c33

Proposed

- c33-L1 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:161-211: the palette (the color table, paletteColor, drawPalette, pickColor) is a second copy of ZeD_MainMenuOptions.lua:2074-2178 and has drifted (no `at`, no pad cursor). Share the Options one; this also closes c33-B2.
- c33-L2 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:939-946: dead. `MM.openWelcome` always exists (ZeD_MainMenuWelcome.lua:430), so firstRun returns at 938. With it go `win.firstRun` (ZeD_MainMenuOptions.lua:694-698, 791) and the string UI_ZeD_Options_FirstRunNote. The comment at 914-918 still describes the old behavior.
- c33-L3 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:143, 659-667: `G.SETUP_GAME` is empty for good, so the `grows` block, buildSetup's `byName` argument, copyRow's `why` and `setupCopy` (written at 423, read nowhere) are dead. The header (lines 14-15) and the note at 887 still say ZeD setup holds copies of game settings.
- c33-L4 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:12, 116-118: the notes say a moot setting is "greyed, inert, the reason under it", but line 696 hides such rows (`used[r] = true`), so the moot drawing in ZeD_MainMenuOptions.lua (456, 477, 1882-1952) never runs for them. Fix the notes or drop the drawing.
- c33-L5 42/media/lua/client/ZeD/ZeD_MainMenuModsSeps.lua:1131-1138: the name field's band layout (the first-button loop and UI.styleEntry) repeats ZeD_MainMenuMods.lua:1421-1428; one helper would serve both.
- c33-L6 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:72: the note says `__audioButton` is "the library's Reload"; lines 679-689 show it is the Advanced button, or Reload in debug (the last one found wins, the other lands under Other).

Second look

c33-L2: dead. MM.openWelcome is defined at file level in 42/media/lua/client/ZeD/ZeD_MainMenuWelcome.lua:430 with no early return above it, so 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:939-946 cannot run; `firstRun` on the window is set nowhere else in v12/42 or v12/ZeDUI/tools, so ZeD_MainMenuOptions.lua:694-698 and :791 and the string UI_ZeD_Options_FirstRunNote (EN and 20-odd language files) go with it.
c33-L3: partly. G.SETUP_GAME is empty and read only at ZeD_MainMenuOptionGroups.lua:660, so the grows block (659-667), buildSetup's byName argument and copyRow's `why` (read at ZeD_MainMenuOptions.lua:466, never set) are dead. `setupCopy` is not dead: still used at ZeDUI/tools/qa/addon_options_sim.lua:248 and :291, ZeDUI/tools/qa/mu_opt.lua:1899 and ZeDUI/tools/qa/rt_system.lua:500 and :514; keep it. ZeDUI/tools/qa/FEATURE_MAP.md:1058 still has a row for G.SETUP_GAME.

## c34

Proposed

- c34-L1 ZeD_MainMenuOptions.lua:2034-2037 (openCombo): the note says the off steps come last, but the retired 0.5x sits second (329); `min(c.selected, live)` puts the controller a row low when an off step is before the pick. Count the live rows up to c.selected.
- c34-L2 ZeD_MainMenuOptionsSub.lua:171-175: `base` keeps "render", "joyA" and "joyY", which this file never wraps or calls. Drop the three names.
- c34-L3 ZeD_MainMenuOptions.lua:1006-1016 (openVanillaController) and MM._vanillaOptions (1011, 2629-2631, 2660, ZeD_MainMenu.lua:219): a fallback that ZeD_MainMenuOptionsSub.lua:209 always replaces, since that file always loads. Dead in what ships.
- c34-L4 ZeD_MainMenuOptionsSub.lua:211-219, 1027-1040: `_handed` is cleared only when the mod's sound screen comes back through Options. If such a screen leaves another way, the next plain open of Options skips toUI and the snapshot once. Clear it in O:finish too. Not checked against a real mod.
- c34-L5 ZeD_MainMenuOptionsSub.lua:830-840: the sounds page's category list has no scroll: rows past the box are neither drawn nor clickable (LB and RB still reach them). How many fit was not measured; past that count a category is lost to the mouse.
- c34-L6 ZeD_MainMenuSaves.lua:799: `local okT, t = true, ZeD.SaveAccess.thumb(s.key)` is what is left of a pcall; `s.thumb = ZeD.SaveAccess.thumb(s.key) or false` says the same.
- c34-L7 ZeD_MainMenuSandbox.lua:611 (deletePreset): deleteSandboxPreset is called bare; an error there leaves the question open. A pcall with a printed error, then the same close.
- c34-L8 ZeD_MainMenuSaves.lua:956-971: Return and Delete act on the list while the More menu is open over it (MM.keyRelease only gives Escape to an open menu). Return false while MM.ctx.open is set.

Second look

c34-L2: dead. base.render, base.joyA and base.joyY are never read (ZeD_MainMenuOptionsSub.lua uses base.prerender, joyDir, joyB, joyX, joyBumper, getFooterPrompts, keyEscape, keyOther, wheel, onShow, finish, getStatusLine, close only; `_zedBase_` appears nowhere else in v12/42 or ZeDUI/tools).
c34-L3: the body at ZeD_MainMenuOptions.lua:1008-1016 is dead (always replaced by ZeD_MainMenuOptionsSub.lua:209, same class, file always loaded), and line 1011 is the only place that sets MM._vanillaOptions, so the flag is never true. The name openVanillaController is still used at ZeD_MainMenuOptions.lua:1708 and 2206 and by ZeDUI/tools/qa (rt_menus.lua:654, mainmenu_vanilla_sim.lua:854, zedqa_pad_figure.lua:77, gallery and showcase scripts); the flag is still read at ZeD_MainMenu.lua:219, ZeD_MainMenuOptions.lua:2629 and 2660, cleared at Overrides/MainMenu.lua:168, and touched by tools/qa/lark_followups_sim.lua:38 and mainmenu_vanilla_sim.lua:855.

## c35

Proposed

- c35-L1 `ZeD_MainMenuWorkshop.lua:939-942`: `keyOther` returns false on both branches; the focus test does nothing.
- c35-L2 `ZeD_MainMenuTraits.lua:310`: the comment says an empty line is a nil capture that ends a gmatch loop. In the game's Lua gmatch gives "" for an empty capture (KRun). The find-based split is fine; the comment is wrong.
- c35-L3 `ZeD_MainMenuServer.lua:214` uses `ZeD.Compat.refuses` with no guard; line 216 guards `ZeD.Compat and`. One or the other.
- c35-L4 `ZeD_MainMenuServer.lua:130`: `MM.serverNewAfterReload` is exported and used only by the handler two lines below it.
- c35-L5 `ZeD_MainMenuWorld.lua:32`: `KV_LABEL_W` is never used in this file.
- c35-L6 `ZeD_MakeUp.lua:30, 40, 139`: `MU.CATS`, `MU.catName` and `MU.relevant` have no caller in the mod (`relevant` only in a QA sim).
- c35-L7 `ZeD_MenuGuess.lua:77`: `G.resetWords` has no caller; the cache goes with the Lua reset a language change makes anyway.
- c35-L8 `ZeD_MapLayers.lua:149`: `local said` inside `X.groundMenu` shadows the file's `said` table (line 41). Rename one.
- c35-L9 `ZeD_MenuGuess.lua:198`: tired opens the menu on Read. Reading does nothing for tiredness; if bored was meant, the moodle is `MoodleType.BORED` (it exists in 42.23). A question for the director, not a code fault.
- c35-L10 `ZeD_MainMenuSpawn.lua:616-628`: `edit()` opens the on-screen keyboard itself while the Server window uses `UI.fieldStop` for the same job.
- c35-L11 `ZeD_MainMenuWorld.lua:234-237`: a world name too wide is cut a byte at a time (`big:sub(1, #big - 1)`), measured each step, every frame; a name in a non-Latin script can be cut mid-letter. `ZeD.Atoms.truncateText` is used two lines down for the same job on the other fonts.

Second look

c35-L1: true as read, `ZeD_MainMenuWorkshop.lua:939-942` returns false on both branches (not a dead function; `keyOther` is the window's hook).
c35-L4: `MM.serverNewAfterReload` still used at `ZeDUI/tools/qa/server_new_reload_sim.lua:12` and `:68` (a QA sim reads the export); in the mod itself only line 130 and the handler at 132.
c35-L5: dead. `KV_LABEL_W` at `ZeD_MainMenuWorld.lua:32` is never read in that file (the Join, Mods and Saves files have their own local of the same name).
c35-L6: `MU.CATS` dead (only `ZeD_MakeUp.lua:30`); `MU.catName` dead (only line 40; the other `catName`s are other files' own); `MU.relevant` still used at `ZeDUI/tools/qa/everyday_leftovers_sim.lua:360` and `:362`, not in the mod.
c35-L7: dead. `G.resetWords` has only its definition at `ZeD_MenuGuess.lua:77`.

## c36

Proposed

- c36-L1 ZeD_ModScan.lua:53, :421-427: WS_POLL_MS and the open == false path of MS.wsPoll are leftovers. The only caller is ZeD_MainMenuMods.lua:1303 with true, and the comment "every 30 s otherwise" goes against the header's rule. Also :397 "if not ws then return end" can never be true (MS.ws is always set). Remove both.
- c36-L2 ZeD_ModReset.lua:28-30 against :424-427: the header says the copy of ModOptions.ini is read back before the options change; the code writes the copy and ignores the result. Check it or fix the header.
- c36-L3 ZeD_ModFolders.lua:135: exists = lines ~= nil is never read. Remove.
- c36-L4 ZeD_Messages.lua:123: tostring(id) == "ZeD_UI" does not strip a leading backslash as ZeD_ModReset.lua:257 and the ModSupport helpers do. Harmless today (ids come without one); use the shared helper so ZeD's own prompts can never be caught as another mod's.
- c36-L5 ZeD_ModPicks.lua:334-341: P.activeCount counts a path with a pick and a switch-off twice while its comment and P.changedCount count paths. Only used as > 0; fix the comment or count paths.
- c36-L6 ZeD_ModFiles.lua:206: baseName returns both of gsub's values. Its one caller (:259) takes one; wrap in parentheses.
- c36-L7 Same logic twice: the hex name coding in ZeD_ModOrder.lua:107-120 (encName, decName) and ZeD_ModFolders.lua:41-55 (F.encode, F.decodeV2); the "first /media/ whose front is a mod's folder" loop in ZeD_ModFiles.lua:154-160, ZeD_ModReset.lua:145-153 and ZeD_ModScan.lua:173-179 (the third is the one without the nil guard, c36-B9). One helper each.

Second look

None among Bugs or Stability and speed.

## c37

Proposed

- c37-L1 ZeD_Plate.lua:83-86, :232, :235-242: clockStep, blinkOn and marquee are written a second time in ZeD_RadioOps.lua:42, :734-744 (blinkOn's default differs, 250 against 500). Plate's own headDisplay already calls `RO.marquee` (:299); `PL.marquee` (:242) has no caller. Change: use RadioOps' three (or move them to one shared place) and delete Plate's copies.
- c37-L2 ZeD_Plate.lua:796: `PL.controls(des, st, out)` documents an `out` list that none of the nine callers pass, and it appends without clearing, so it could not be reused as written. Change: drop the argument, or make it the cache from c37-S4.
- c37-L3 ZeD_PrintPage.lua:242: `P.wrap = wrap` has no caller outside the file. Change: delete the export.
- c37-L4 ZeD_Popups.lua:104: `e.movedAtOpen = nil` on a table made two lines up does nothing. Change: delete the line.
- c37-L5 ZeD_Pins.lua (toggle and the mod data writes): pins live in the player's mod data with no `transmitModData`, while ItemMarks.lua:71 (Dec 11) does transmit. Not checked which is right in multiplayer; whoever reads ItemMarks should settle it one way for both.
- c37-L6 ZeD_Popups.lua:343-352: only `ISTimedActionQueue.add` is wrapped; an action queued with `addAfter` (game: ISTimedActionQueue.lua:203) does not shut a list, and an action the game refuses (asleep, dragging a corpse, :158-168) still does. Small; a note in the header would do.

Second look

c37-L1: the export `PL.marquee` (ZeD_Plate.lua:242) is dead: no use in v12/42 or v12/ZeDUI/tools (preview.py:54 only names it in a docstring). The local `marquee` it points at is still used at ZeD_Plate.lua:436 and :442, so delete the export, or swap those two calls to `RO.marquee` before deleting the function.
c37-L2: confirmed: the nine callers (ObjectCardDishwasher.lua:466, ObjectCardFire.lua:818, ObjectCardLaundry.lua:486, ObjectCardPower.lua:747, PlainFace.lua:342, RtvFace.lua:733, StationAppliance.lua:1089, TwoWayFace.lua:425, ZeD_SirenController.lua:191) pass two arguments.
c37-L3: the export `P.wrap` (ZeD_PrintPage.lua:242) is dead; the local `wrap` is still used at :251, :252, :261, :269 and :335.
c37-L4: confirmed: ZeD_Popups.lua:104 sets nil on a table made at :102.

## c38

Proposed

- c38-L1 42/media/lua/client/ZeD/ZeD_RadioOps.lua:948-955: O.drawDisplay has no caller in the mod or its tools, which leaves drawFM (766-842), drawHam (845-888), triangle, bars, charsFit, dtext and O.dtext (692-724), fonts, blinkOn, COL, GLOWS and O.DISPLAY_KIND dead: about 230 lines to delete (O.displayReading, O.marquee, elapsed and clockStep are in use).
- c38-L2 42/media/lua/client/ZeD/ZeD_QuickWheel.lua:288-312, 315-327, 228-248, 282-285, 27, 35-36: Q.openGroup, Q.addGroups, treat, centre, MAX_ITEMS, BACK_TEX and the require of ISUI/ISDPadWheels have no callers left (the header says the file adds nothing to the wheel now); the _zedSub test in ZeD_Wheel.lua:233 is their last reader. Delete them.
- c38-L3 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:174, 230: the light argument is passed through and never read; ZeD_MainMenuSaves.lua:723-728 still passes true and describes a "4K picture, only once the preview has loaded it" rule that no longer exists. Drop the argument and the comment.
- c38-L4 42/media/lua/client/ZeD/ZeD_PutBack.lua:108: floor = (src:getType() == "floor") is stored on every moved item and never read.
- c38-L5 42/media/lua/client/ZeD/ZeD_PutBack.lua:100, 135, 236: trace() arguments are joined (tostring, getFullType) on every queued and completed action even with PB.debug off; test PB.debug before building the string.
- c38-L6 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:312, 384: the result of ZeD.GameCall.call is not looked at; when it is false (the game's function is gone in a later build) delete's done never runs and the Load list waits on nothing. Call done(false) there, as withPanel does on line 289-292.
- c38-L7 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:367-379: the "Opens the save's folder on the desktop" comment sits above SA.chooseMods; SA.showFolder below has none. Also withPanel leaves the game's hidden panel showing the other save's name and players after a player pick (setSavefile runs inside the game's function); harmless while ZeD's Load stands in front.
- c38-L8 42/media/lua/client/ZeD/ZeD_Reader.lua:1062: ZeD.BB_count is a mod-wide name defined in the reader and used only there; make it a local.
- c38-L9 42/media/lua/client/ZeD/ZeD_RadioExtras.lua:120: RX.picture builds "picture " .. p.id on each call (each frame while a set with a registered picture is open); keep the key on p.
- c38-L10 42/media/lua/client/ZeD/ZeD_QuickChords.lua:381: " \226\128\186 " relies on decimal escapes turning into the bytes of one arrow character (also ZeD_MainMenuOptions.lua:448 and 587). Not verified in game; if the arrow shows as three odd characters this is why.

Second look

c38-L1: dead. O.drawDisplay (ZeD_RadioOps.lua:948) has no caller in v12/42 or v12/ZeDUI/tools; with it drawFM, drawHam, triangle, bars, charsFit, dtext and O.dtext, fonts, blinkOn, COL, GLOWS and O.DISPLAY_KIND have no other reader (the Python tools keep their own table of kinds).
c38-L2: partly. Q.addGroups and treat are dead (no caller anywhere). Q.openGroup, and through it centre, MAX_ITEMS, BACK_TEX and the ISDPadWheels require, are still used at ZeDUI/tools/qa/zedqa_overnight_game.lua:64-73 and ZeDUI/tools/qa/zedqa_overnight_verify.lua:90; no caller in the mod itself.
c38-L3: dead. The light argument (ZeD_SaveAccess.lua:174, 178, 230) is passed and never read.
c38-L4: dead. floor (ZeD_PutBack.lua:108) is written and never read.

## c39

Proposed

- c39-L1 42/media/lua/client/ZeD/ZeD_SeatPopout.lua:48: the default for UI_ZeD_Seat_FreeSit is never used by any Lua file (only FreeSlide and Free are). Remove the default and the key from the translation files, or use it.
- c39-L2 42/media/lua/client/ZeD/ZeD_SeatChooser.lua:11-12: the header says the window is centered again every frame; the layout keeps a place the player moved it to. Fix the comment.
- c39-L3 42/media/lua/client/ZeD/ZeD_SmartAttach.lua:249: the OnBreak.HandleHandler wrapper stores a leftover entry per player even while smart attach is off; it is cleared only inside replaceBroken (:223) after the on check. Skip the store when the feature is off, or clear before the check.
- c39-L4 42/media/lua/client/ZeD/ZeD_StatsCards.lua:414: `string.lower(r.label)` throws on a row without a label; `tostring(r.label or "")` costs nothing.
- c39-L5 42/media/lua/client/ZeD/ZeD_Studio.lua:360-373: the pad strip's words are translated once and kept for the session, and the room's size is taken once at open (:58-59); both are fine while the game is paused, so no change unless the room is ever kept open across a resize.
- c39-L6 42/media/lua/client/ZeD/ZeD_SideButtons.lua:254: state() runs for every box every frame and builds `tostring(getCore():getGameMode())` each time; read the mode once in look() (it already runs on a timer) and keep it.
- c39-L7 42/media/lua/shared/ZeD/ZeD_SpecialTipHook.lua:37 (outside this lot, read for ZeD_SpecialTip.lua): fromFile takes any file whose path ends in Farming/CFarmingSystem.lua or FeedingTrough/CFeedingTroughSystem.lua as the game's own. A mod that replaces that file under the same path would have its handler swapped for ZeD's copy of the game's facts. Check the owner with StepAside.ownerOfFn as well.

Second look

c39-L1: dead. UI_ZeD_Seat_FreeSit is only in its default (42/media/lua/client/ZeD/ZeD_SeatPopout.lua:48) and the translation files; no Lua or tool reads it or builds the key from parts (grep over v12/42 and v12/ZeDUI/tools). Same on the stable line.

## c40

Proposed

- c40-L1 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:1205, 1220 unused locals in drawClip: `core` (a `getCore()` call per frame) and `bg`.
- c40-L2 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:893 `elseif #shown > 0 or q == "" then` is always true there (the branch above took `q ~= ""`); it is a plain `else`.
- c40-L3 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:500-507 `W._rulesListRaw` has no caller in the mod or in ZeDUI/tools; it is a copy of `W.rulesList` without the cache. `W.entryText` (1701) is read only by an archived QA script (ZeDUI/tools/qa/archive/zedqa_guide_device.lua).
- c40-L4 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:1664-1672 the two `loot = "SurvivalGuide_backpacks_title"` rows of `W.tabTopics` can never be picked: `openTab` (1674-1678) answers only when `_drawerMode == "tab"`, and both windows set `_drawerMode = nil` whenever the tab is Loot (ZeD_CharacterWindow.lua:1383-1386, 5044-5047; ZeD_WorldWindow.lua:2642-2644). F1 with only the inventory showing opens the contents, as the note at 1772 says it should, so the rows are dead data; drop them.
- c40-L5 42/media/lua/client/ZeD/ZeD_SurvivalGuideBook.lua:241-262 in drawLine `extraN` is always 0, so `k` is always 1 and `gaps` only feeds that sum: leftovers of the dropped justification. `string.rep(" ", k)` is `" "`.
- c40-L6 42/media/lua/client/ZeD/ZeD_SurvivalGuideBook.lua:21-23 the head says drawing only reads the layout; four page kinds lay themselves out while drawing (c40-S2). Fix the code or the sentence.
- c40-L7 42/media/lua/client/ZeD/ZeD_TabPx.lua:14 and 213-214 say "the 14 tabs' color icons" and that the add-ons' and the server's tabs have no color art; ZeD_TabColorArt.lua has 22 sets, among them admin, server, cooking, fishing, appearance and traits.
- c40-L8 42/media/lua/client/ZeD/ZeD_TabPx.lua:116-126 the doc block for `TP.drawTab` sits above `TP.drawLitPanel`, far from the function it describes.
- c40-L9 42/media/lua/client/ZeD/ZeD_TabFill.lua:101 `F.headH` and 42/media/lua/client/ZeD/ZeD_TabPx.lua:97 `TP._tones` have no reader in the mod or in ZeDUI/tools.

Second look

c40-L3 `W._rulesListRaw` (ZeD_SurvivalGuide.lua:500): dead (its definition is the only hit in v12/42 and v12/ZeDUI/tools). `W.entryText` (1701): still used at ZeDUI/tools/qa/archive/zedqa_guide_device.lua:46 and 73 (an archived QA script only; no reader in the mod).
c40-L4 the two `loot = "SurvivalGuide_backpacks_title"` rows of `W.tabTopics` (1667, 1671): dead data. `openTab` (1674-1678) needs `_drawerMode == "tab"`, and every place that sets it to "tab" does so with a tab other than Loot (ZeD_CharacterWindow.lua:470, 687-688, 1379-1419, 5039-5104; ZeD_WorldWindow.lua:2636-2689, 3009-3010, 5364-5421, 5498-5499), while choosing Loot sets it to nil. `W.tabTopics` has no reader outside the guide file.
c40-L5 `extraN`, `gaps` and `k` in drawLine (ZeD_SurvivalGuideBook.lua:241-262): dead as said (`extraN` is set to 0 at 243 and never changed, so `k` is always 1).
c40-L9 `F.headH` (ZeD_TabFill.lua:101): dead (no `.headH(` call anywhere; the `L.headH` fields in the Lifestyle files are their own). `TP._tones` (ZeD_TabPx.lua:97): dead (the assignment is the only hit).

## c41

Proposed

- c41-L1 42/media/lua/client/ZeD/ZeD_TicketCards.lua:54-57: the TODO "settle it in play" is still open, so every real
  date on every card carries the word UTC on an untested reading of the game's clock. One line printed in game settles
  it; then DATE_SAYS_UTC and the two extra phrase keys (WhenUtc, GoesWithUtc) can go or stay for good.
- c41-L2 42/media/lua/client/ZeD/ZeD_Tutorial.lua:308 and :402-415: giveKeysThePad sets jd.activeWhilePaused = true and
  close() never puts it back, where ZeD_WheelGesture.lua:140-163 and ZeD_PausedLook.lua:225-228 remember and restore
  it. Keep the value found at start and restore it in close().
- c41-L3 42/media/lua/client/ZeD/ZeD_Tutorial.lua:378-379 and :412: "the speed it had comes back" is not so for a
  paused game: started from a window's menu while paused (TU.restart), the tour ends by setting speed 1. If that is
  wanted for the automatic start only, keep 0 as 0 for TU.restart.
- c41-L4 42/media/lua/client/ZeD/ZeD_Tutorial.lua:114 (TU._ensureCard, "the test sim's way in") and
  ZeD_Trade.lua:51 (TR.Session): nothing in 42/ or ZeDUI/tools reads either. Drop them, or name the test that should.
- c41-L5 42/media/lua/client/ZeD/ZeD_Trade.lua:7-9 header: says the World window is "one, for one player" (:69-70);
  see c41-B6 before split view goes on.

Second look

c41-L4 TU._ensureCard (ZeD_Tutorial.lua:114): dead. Nothing in v12/42 or v12/ZeDUI/tools reads it (the one other hit,
ZeDUI/tools/qa/rt_tour.lua:295, is a comment); the local ensureCard itself is used by the Card step at :136.
c41-L4 TR.Session (ZeD_Trade.lua:51): dead. No reader in v12/42 or v12/ZeDUI/tools; the local Session is used throughout.

## c42

Proposed

- c42-L1 ZeD_Watch.lua:586-621: W.SPEED_KEY, W.SPEED_GAP, W.SPEED_ICONS, W.speedLit, W.speedRowW and W.drawSpeedKey have no caller in the mod (one QA sim, hud_perf_sim.lua:872, only checks that the two numbers are 20 and 2). The comment at 589-591 says they are "kept for the belt row's right end ... to draw with", but the belt draws with its own B.SPEED_* and _drawButton (ZeD_Belt.lua:1142-1143, 2914). Remove them and that check. W.SPEED_WORDS and W.speedWords (594, 623) serve only W.padLabel's "speedN" branch (1238-1240), which only a QA sim reaches (no watch control has such an id); point that branch at B.SPEED_WORDS or drop it with the sim's check.
- c42-L2 ZeD_Watch.lua:584, 864-868, 691: W.lite has no caller and is the same function as W.simple (Settings.watchSimple returns Settings.lite(), Settings.lua:831-833). Since Lite also turns the belt watch off (W.beltMode, 377), `self._belt` is always false inside the Simple branch: the pop timer at 864-868 and the _placePopped call at 691 can never run. Remove both and W.lite.
- c42-L3 ZeD_Watch.lua:903: `tostring(def and def.id)`: a registration has no `id` (plate, items, design, texdir), so the log key is always "watch plate nil". Use def.plate, as line 1000 does.
- c42-L4 ZeD_WindowMenu.lua:45, 53-61, 114-149: three near-copies of ZeD_ContextList that have drifted. ICON is 14 here and 16 there (ZeD_ContextList.lua:39), so the check mark sits one unit left of the icon column's middle; the local rowsOf lacks the list's blank-name rule (ContextList.lua:95-96); and the list now has its own live check (`def.check`, ContextList.lua:69-76, 482-485) beside this file's `def.checked` overlay. At least read ICON from one place.
- c42-L5 ZeD_WorkshopText.lua:50-52: BB.NAME is filled and never read (no use in the mod or the tools). Remove.

Second look

c42-L1: dead in the mod (no caller in v12\42 for W.SPEED_KEY, W.SPEED_GAP, W.SPEED_ICONS, W.speedLit, W.speedRowW, W.drawSpeedKey; W.SPEED_WORDS and W.speedWords only from W.padLabel at ZeD_Watch.lua:1240), but the tools lean on them more than the reader said: ZeDUI/tools/qa/hud_perf_sim.lua:871-877 (three checks: the sizes, "the shared exports stay", the lit rule) and ZeDUI/tools/qa/rt_lite.lua:273-301 (wraps W.drawSpeedKey) and 325, 518 (H.simpleWatch tests that W.drawSpeedKey exists to know the Simple watch is loaded). Removing them means changing those checks in the same commit.
c42-L2: W.lite is dead in the mod (only its own line, ZeD_Watch.lua:584), still used at ZeDUI/tools/qa/rt_lite.lua:493, 494, 728 and named at hud_perf_sim.lua:731, 750. The belt branch inside the Simple watch (864-868 and the _placePopped call at 691) is dead as claimed: W.simple() is Settings.lite() (Settings.lua:831-833) and W.beltMode() is false in Lite (377), so W.beltWatch is nil and self._belt false there.
c42-L5: dead (BB.NAME is filled at ZeD_WorkshopText.lua:50-52 and read nowhere in v12\42 or v12\ZeDUI\tools).

## c43

Proposed

- c43-L1 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:1836: a debug print is left on in the shipped pad path ("[ZeD.Input] Focus: stack row ..."); remove it or put it behind the debug flag.
- c43-L2 :5598, 5621, 5642, 5678-5685: `_titleCount` is only ever set to nil, so the branch at 5678-5685 and `_titleStatsT` are dead; remove them.
- c43-L3 :592-645 and 670-722: the floor button's stop and a list button's stop are the same code twice; one builder with the entry as its argument. `local isFloor` at 601 and 679 is never used.
- c43-L4 :2630-2700 and 5364-5431: the tab switch is written twice (the comment admits "kept parallel"); the click should call _switchWorldTabForNav. The column selection with its duplicate check is written four times (2821-2837, 4957-4965, 5003-5013, 5579-5592); one helper.
- c43-L5 :7417-7419: `ZeD_WorldWindow._tabLeft` is an empty function called from six places; remove it and the calls. :2697-2698 calls _clearGpFocusState twice in a row.
- c43-L6 `_gpFocusedAnimalSubmode`, `_gpFocusedMCColIdx`, `_lastPinnedMCItem` (1542, 1560-1561, 4310-4311) and `_containerSortByWT` (528) are written and cleared and never read anywhere in v12; `_extPending`, `_craftContainers`, `_buildContainers`, `_foragingStance`, `_foragingCrouch`, `_foragingAim` appear once in all of v12; remove them.
- c43-L7 :1316-1317: the fallback after `ZeD.CraftingTab.buildFocusables` cannot run (CraftingTab.lua:724 always defines it); remove it.
- c43-L8 :3799, 4247, 6983, 7481: comments still say "every 30 frames"; the refresh goes by the clock now (WREF.ms, 500). :4918-4919 says the width round-trips without drift, which B1 shows it does not until fixed.
- c43-L9 :7462-7468: the `end` of `if Events.OnResolutionChange then` sits after the registrations below it; it works, the indentation misleads. :6591, 6649, 6666, 6824 call ZeD_CharacterWindow.notePress, undoPress, forgetPress and eatRightRelease bare, while 6651 and 6728 guard the same module; pick one way.

Second look

c43-B3 (`_containerOrder` on the World window, `_gpReorderWorldContainer`): dead in effect; the only reader is PageButtons.lua:343, reached from the Character window alone.
c43-L2 (`_titleCount`, the branch at 5682-5684, `_titleStatsT`): dead; `_titleCount` is only ever set to nil (5598, 5621, 5642).
c43-L3 (`local isFloor` at 601 and 679): dead; not read in either function.
c43-L5 (`ZeD_WorldWindow._tabLeft`): an empty function, but still used at ZeDUI/tools/qa/mt_calls_sim.lua:264-272 (the M7 check reads its source and calls it, and fails with "no _tabLeft" if it goes); its comment at 7412-7415 says it is kept on purpose.
c43-L6: `_gpFocusedAnimalSubmode`, `_lastPinnedMCItem`, `_containerSortByWT`, `_extPending`, `_foragingStance`, `_foragingCrouch`, `_foragingAim`: dead (written or cleared, never read). `_gpFocusedMCColIdx`: dead, but also written at InventoryRenderer.lua:1095 and 1167 and ZeD_CharacterWindow.lua:2165, 2256, 3669, 4747; those go with it. `_craftContainers` and `_buildContainers`: still used at CraftingCore.lua:718 (write), 5053 and 5526 (read), by the built key `"_" .. prefix .. "Containers"`; only the two `= nil` lines at 4268 and 4272 do nothing.
c43-L7 (the fallback at 1316-1317): dead; CraftingTab.lua:724 always defines buildFocusables.

## c44

Proposed

- c44-L1 Input/FocusManager.lua:232-244, 1382-1549, 3476-3505: the F9 debug overlay (about 200 lines, marked
  "TODO: strip once the spatial nav settles") wraps ZeD_Window.render for every window, and its own pick
  (_refreshDebugPicks) is an older copy of the dispatch rules: no same-panel pass, no title-bar rule, no wraps, no
  landOn, so what it paints is no longer where a press goes. Focus.previewMove gives the true answer. Remove it, or
  paint from previewMove.
- c44-L2 Input/FocusManager.lua:3413-3438 and the call at :2618: Focus.lagClose, "timing only, no fix yet" from
  Nov 16, still prints a [ZeD.LagClose] line on every Y hide and adds an OnRenderTick handler. Remove once punch
  list 217 is closed.
- c44-L3 Input/FocusManager.lua:2433, 2083, 2033, 1789, 2220, 1010, 1017, 1030: a console line is built and
  printed for every D-pad move, list step, pad scroll and knob press (about 8 a second while the D-pad is held).
  The knob's "not held" line says it is "for the next playtest". Keep the claim / release / Y lines, drop the per-move ones.
- c44-L4 Input/ActionMap.lua: only fromGamepadButton is called (one caller). getBinding, getHoldConfig, rebuild,
  _gpNameToButtonInt (:205-208, never read), layout_mode, the four strip_* actions and window_control's hold
  fields have no reader; the file says so itself, and most of its 310 lines describe them. The comment at :174 names
  shared/JoyPad/JoyPadSetup.lua; the file is client/ISUI/Gamepad/JoyPadSetup.lua.
- c44-L5 Input/FocusManager.lua:561-583: Focus.held repeats Focus.modalUp's body (join window, ZeD_Prompt on a
  pad) line for line after its foreignHolder test; call `Focus.modalUp()` there.
- c44-L6 The pick loop `tier < bestTier or (tier == bestTier and c < bestCost)` is written three times:
  Input/SpatialNav.lua:66-79 (N.pick), Input/FocusManager.lua:1332-1345 (_pickBestWithFallback) and :1717-1727
  (_windowThatWay). The last can call N.pick as it is; the first two could share one loop with a filter.
- c44-L7 Input/FocusManager.lua:681 Focus.isLocked always returns false; its one caller is Organisms.lua:1054 (a
  dead branch). Remove both.
- c44-L8 Input/FocusManager.lua:1989-2438 (_handleSpatialNav) declares about 149 named locals (123 in `local`
  statements, 26 loop variables); with the 14 loops' hidden slots that is about 191. It is the function in this
  lot nearest the 200 limit: new rules belong in helpers on Focus, as _lootAllWrap and _bandWrap already are.
  The notes at :1896, :2550, :2662 and :3417 say the file itself is near the limit, but its top level has 97.
- c44-L9 Input/FocusManager.lua:1283: _applyFlatLanding's oldFlatIdx parameter is never read. :3506: the load line
  still says "S113 FLAT FREE-NAV ... cone-nav", the picker has not been a cone for some time.
- c44-L10 Input/BumperChord.lua:59 requires ZeD/Tokens and reads no token (its own header says so). :296-298 says
  saving lbLast / rbLast last keeps early returns from spoiling the edges, but the three gates above return before
  it, so the levels go stale while the chord is off (harmless: a stale level can only make or miss a release in IDLE).

Second look

c44-L4: dead. Action.getBinding, Action.getHoldConfig and Action.rebuild have no caller in v12/42 or ZeDUI/tools
  (only fromGamepadButton is called, FocusManager.lua:2706; the tools stub that one name); _gpNameToButtonInt is
  written at ActionMap.lua:207 and never read.
c44-L7: Focus.isLocked (FocusManager.lua:681) is still used at 42/media/lua/client/ZeD/Organisms.lua:1054, its only
  caller; it always returns false, so that branch (the "Locked" prompt) is dead too.
c44-L9: dead. _applyFlatLanding's oldFlatIdx (FocusManager.lua:1283) is never read; both callers pass it (:2084, :2437).
c44-L10: dead. BumperChord.lua:59 requires ZeD/Tokens and reads no token.
c44-L2 (not a dead claim, a caution): Focus.lagClose is still called (FocusManager.lua:2618) and
  ZeDUI/tools/qa/pad_b19_sim.lua:318 checks that its two strings are in the file; removing it needs that check removed.
Outside this lot, seen while checking B6: ZeD_CookAdd (CookingTab.lua:633-666) has the same shape but the file already
  routes around it on a server; no other client class in v12 defines `complete`.

## c45

Proposed

- c45-L1 all 43 files (for example Clear_SkillSheet.lua:44-54): each carries its own copy of the mod-on check, in
  three spellings (modOn(), modOn(set), modsOn / packOn). 109 of the 121 files in ModSupport do. One helper in
  shared/ZeD (it loads before any client file), say ZeD.modOn(id), would take about a thousand lines out.
- c45-L2 BetterWalkieTalkies.lua:52-56: when the mod's options module gives no table, opts stays nil and the
  require (in pcall) is tried again on every meter ask, which is every belt item on every frame. Remember the miss.
- c45-L3 BLTAnnotations.lua:62: S.hiddenBefore is set before the pcall that fills it, so a first try that fails is
  never tried again and the "hidden on the game's map before" note is lost for the session. Set it after.
- c45-L4 AutoHideHotbar.lua:130-131: keep() notes the new state before the call and ignores the call's result, so
  a keepShown that failed is never sent again; it also always passes player 0 where attach (144) passes the
  belt's own player number.
- c45-L5 CommonSense.lua:78: `P.instance:update()` is bare at file load; a throw in the mod's update stops the file
  before the OnGameStart line (81) is reached. Wrap it in pcall.
- c45-L6 ItemConditionRestored.lua:8: the header names ItemCondition.Util:Measure; the code (72, 78) calls
  ItemCondition.UI:Measure. Both exist in the mod (UI wraps Util in its own pcall); the comment is the stale one.

Second look

No entry claims dead code. Nearest: c45-S1 says S.last is read only by a QA script: true, still used at
ZeDUI/tools/qa/zedqa_capacity.lua:165, 186, 210 (and win._stripDecorated at zedqa_capacity.lua:163-169 and
zedqa_immersive_searching.lua:95), nowhere in v12/42.

## c46

Proposed

- c46-L1 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJBoothPx.lua:6-8: the generated plate data has no
  mod check, so every player's game builds `ZeD.ModSupport.LifestyleDJPx` (about 160 small tables) with Lifestyle
  off. It is the one file in the lot that is not inert. Change: have make_dj_booth_v2.py write the same
  `if not modOn() then return end` head the other ten files have (LifestyleHobbies_DJ.lua requires it after its
  own check, so nothing else changes).
- c46-L2 42/media/lua/client/ZeD/ModSupport/KillCount.lua:42: prints "[ZeD] KillCount support: the mod is off,
  nothing changes" into every player's console.txt when KillCount is not installed. The other support files
  return without a word. Change: drop the print.
- c46-L3 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua:342-380 (L.NOTE_STAGES, L.noteSize): a copy of
  the width stages that `LSNote:new` now runs itself in 0.4.1.1 (LSNote.lua:195-224). After B2's change the copy
  is needed only when the mod's scaling is off; if the mod's own sizing is judged good enough there too, the copy
  and the font swap can go and only the watch rule stays.
- c46-L4 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua:92, :103, :121, :137: the comments name the
  mod's functions these copy (getMusicPiece, checkForRepeats, getNewDigitPos, enableImgMenu, disableImgMenu). None
  of them exist in 0.4.1.1 (it has getNext, getSong, startShow, stopShow). The copied counts and songs (:62-71)
  still match the mod's table today. Change: update the comments with B1; `"LSMenuScreenshot2"` in
  LifestyleHobbies.lua:637 is gone from the mod too (harmless, the loop skips a missing part).
- c46-L5 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua:615-620, :626: L.popupTick builds a two-entry
  table on every game tick and is added to OnTick bare (L.moodleTick at :327 is added under pcall). Change: check
  the two owners in turn without the table, and add it as `function() pcall(L.popupTick) end`.
- c46-L6 `local function modOn()` is written out in each of the ten guarded files of this lot, and in 103 files
  under client/ZeD in all (grep `^local function modOn()`). One shared `ZeD.modOn(id)` (in shared/ZeD, loaded
  first) would remove about 900 lines. Worth doing only if the build session wants it; the copies are identical.
- c46-L7 (outside the lot, seen while checking a caller) 42/media/lua/client/ZeD/JournalTab.lua:804: if
  `KC.view` (KillCount.lua:185) ever throws, the journal prints the error on every data refresh instead of once.
  Change: `ZeD.logOnce("KillCount view", v)`.

Second look

- c46-L3 (NOTE_STAGES and the noteSize copy): still used at LifestyleHobbies.lua:368 and :397. The copy also still fits the mod when its scaling is off (1080p), so it must stay; with the B2 fix it is only skipped while the mod scales.
- c46-L4 (`LSMenuScreenshot2`): dead, the mod has made only LSMenuScreenshotFrame and LSMenuScreenshot since 0.4.1.1 (MainScreenHook.lua:407, :412). Harmless: L.menuFrame skips a missing part (`if e and e.javaObject`).
- c46-L1 and c46-L2 claim no dead code.

## c47

Proposed

- c47-L1 The modOn() function (about 9 lines) is copied into 103 ModSupport files, 32 of them in this lot (for example RealismV.lua:41-49). One shared helper, `ZeD.modOn(id)` in a shared file loaded first, would remove about 900 lines. Only if build wants the churn; the copies have not drifted in this lot.
- c47-L2 LifestyleHobbies_Workbench.lua and LifestyleHobbies_Playlist.lua each carry their own trim, focKey, nearest, insetBox, drawRow and sameHit (Workbench :94, :833, :878, :959, :972, :1359; Playlist :99, :470, :520, :578, :592, :912). Same purpose in both; worth sharing if either is touched again.
- c47-L3 LimberUp.lua and NutritionReborn.lua share the same scaffold (broken flag, inZeD, wrapRender, tick); MinimalHotbar.lua:48-55 (near) and MinimalSidebar.lua:115-128 (busy plus pointerNear) are the same test written twice.
- c47-L4 LifestyleHobbies_Workbench.lua:392 `if found then break end` sits inside the inner loop right after the break, so it can never run and the outer loop is never left early. It is copied from the mod (LSResearchMenu.lua:421 has the same slip), so the sums match the mod's; delete the line or leave a note that it mirrors the mod.
- c47-L5 RealismV.lua:115 and :140 use rawget(v, k) to remember "the instance's own field, or none". In Kahlua rawget falls through to the class, so `was[i]` and `own` are the class's functions, never nil. Harmless (the instance ends up holding the class function, and `own or CharacterCreationMain.disableBtn` picks the same thing), but the code does not do what it reads as.
- c47-L6 Wraps with no once-only mark, so a Lua reload (debug only) stacks them: MuzzleSmoke.lua:127-140, ProximityInventory.lua:33-37, OneEyedTrait.lua:178, RealismV.lua:178-205, RealisticDrivingOverhaul.lua:143-144. ResponsiveUI.lua:158 has a mark (S._followHidden) but on a table made new at each load, so it guards nothing. Players never reload Lua mid-game; leave unless cheap.
- c47-L7 LootTrackerB42.lua:164 `tickN % 5` on a counter that only grows. Safe for more than a year of play at 60 a second; the project habit is a counter that starts over (`tickN = tickN + 1; if tickN < 5 then return end; tickN = 0`).

Second look

c47-L4: dead. LifestyleHobbies_Workbench.lua:392 `if found then break end` follows the `break` inside the `if j[n] == k`
block at :387-391, so `found` is never true when it is reached; the outer loop over groups is never left early. It
mirrors the mod (LSResearchMenu.lua:421), so the sums match the mod's.

## c48

Proposed

- c48-L1 SPNCC.lua:352: `st.tileBase = nil` is written and never read. Remove.
- c48-L2 SPNCC.lua:972: `local T = ZeD.T` unused in that block. SPNCC.lua:260: `newDesc(player)` never uses `player`.
- c48-L3 `local function modOn()` is copied into 107 ModSupport files (three times across the TIYL files alone). One `ZeD.modOn(id)` would do, with the answer kept per id.
- c48-L4 TheCoroner.lua:138 `nearest(stops, cur, dx, dy)` is the same walk as in LifestyleHobbies_DJ.lua:461, LifestyleHobbies_Playlist.lua:520 and LifestyleHobbies_Workbench.lua:878 (TwoWayFace.lua:483 has it too). One shared copy.
- c48-L5 TheCoroner.lua:1136-1152 and :1798-1812: the key and pad handlers are set on the mod's class without keeping what was there, and do nothing when `_zed` is false. The mod has none of them in 1.0.11, so nothing is lost today; keep and call the originals so a mod update that adds its own still works in safe mode.
- c48-L6 TIYL_JournalBook.lua:705 uses `string.upper(word)` while the file's own `upper()` (:86, ZeD.upper) exists for this.
- c48-L7 TIYL_Board.lua:318 `storyOf(f.file)` (a pcall and a closure) per flyer per frame; set it once in `chooseFlyers`.

Second look

c48-L1: dead. `st.tileBase` is written once (SPNCC.lua:352) and read nowhere in v12/42 or v12/ZeDUI/tools.
c48-L2: dead. `local T = ZeD.T` at SPNCC.lua:972 is not used in its block; newDesc's `player` (SPNCC.lua:260) is not used (callers at :348 and :363 pass it).

## c49

Proposed

- c49-L1 traitsAsSkills.lua:301-303: `rowH()` is never called (layout works the height out itself at 259); `els = {}` in
  state (115) is never read. Remove both.
- c49-L2 twistdwimc.lua:66: a failing flush prints on every call (each game minute, and each frame from the mod's
  OnPreUIDraw while it waits for a map). Print it once (a local flag).
- c49-L3 TIYL_Voice.lua:31-38: toBubble returns true even when B.say failed (the pcall's answer is dropped), and the
  engine's own line is then wiped, so the line shows nowhere. `return (pcall(B.say, pn, text))`.
- c49-L4 YouAreHere.lua:129-132: a pcall of centerOn / setZoom every frame "until the map's world has loaded". A Java
  exception under pcall is still printed (PZAPI-KNOWLEDGE-BANK.md Q227), so each waiting frame may add a stack trace to
  console.txt. Not checked in the game (how many frames it lasts is unknown); if more than a handful, test readiness first.
- c49-L5 The ten-line `modOn()` is pasted into 14 of these 21 files (107 files in ModSupport), in two spellings
  (ToolPriority.lua:11-18 and ZoneCrafting.lua:17-24 compare inline). No shared helper exists. One `ZeD.modOn(id)` in
  shared/ZeD/Tokens.lua would do; low priority, it works as it is.

Second look

c49-L1 rowH (MS/traitsAsSkills.lua:301-303): dead, no caller in v12/42 or v12/ZeDUI/tools.
c49-L1 st.els (MS/traitsAsSkills.lua:115): dead, never read (the QA tools read win._tas.sel and call S.buildFocusables, ZeDUI/tools/qa/zedqa_traits.lua:29-32, zedqa_etw.lua:35; neither reads els).

## c50

Proposed

- c50-L1 TrailerAnimals.lua:67-76 and the header at :10-12: the game's own ISVehicleMenu.onRemoveAnimalFromTrailer in 42.23 already passes the animal (game Vehicles/ISUI/ISVehicleMenu.lua:858-864 is the same four lines), so this override fixes nothing on 42.23 and replaces the function without calling the original (a mod's wrapper loaded before ZeD is lost). Drop it and the header's first bullet (I could not read 42.22's file; if 42.22 still needs it, say so there). The held-carcass fix (:79-85) is still needed: the game's branch still never sets `added`.
- c50-L2 PlaceItemPad.lua:24: `print("[ZeD] PlaceItemPad: A sets build")` runs on every A press with the Place Item cursor on a controller, in a player's game. Remove it.
- c50-L3 A Lua reload still doubles a few things the headers say it cannot: ContextMenu.lua:339 `origPutItems` is taken outside the `V` stash (the reload wraps the wrapper; header :30-31); Belt.lua:134 `swapped` is a file local (the key handlers are added a second time; header :27); unguarded adds at file load at PostDeath.lua:184 (the death handler, which keeps the In Memoriam report, would run twice) and :622, RadioWindow.lua:75 and :162-163, Belt.lua:350. Keep each flag or function on its class or on ZeD. Debug reloads only.
- c50-L4 TextScale.lua:273-276: the comment explains leanInstall's `own == ISUIElement[m]` test by saying the game's Lua "keeps a copy of an inherited method on the class table itself". It does not; rawget goes on to the parent class (DrawTape.lua:355). The test is right either way; fix the comment so the next reader does not build on it.
- c50-L5 Tooltip.lua:211-213: ISToolTip:prerender paints a solid rect that render's drawBox (:185-189, alpha 1, same area) then covers completely; nothing draws between the two. Remove the three lines.
- c50-L6 ForagePins.lua:105 and :126-131: the comment says safe mode puts the game's arrow back "grey". dress only resets the picture and the size; a marker ZeD made (:159, white at alpha 0.40) keeps that color until the game makes a new one, so in safe mode an old pointer is a faint white arrow. Either remake the marker on the switch or correct the comment.

Second look

None in this lot says code is never called. (c50-L1 says an override is no longer needed on 42.23; not checked here.)

## c51

Proposed

- c51-L1 42/media/lua/server/ZeD/ZeD_ServerCore.lua:116-125 and :228-233: a command's own limit is kept under the command name alone, not module and name. Every name is unique today, so nothing is wrong; key it by `module .. "." .. name` so two modules can never share a clock by accident.
- c51-L2 42/media/lua/server/ZeD/ZeD_ServerTickets.lua:205 and :231: `placeName` is a stub that always returns nil and carries a TODO, so `rec.place.name` is always nil. Drop the function and the field until there is a source for town names.
- c51-L3 42/media/lua/server/ZeD/ZeD_ServerAdmin.lua:1816: the comment says a Lua error "costs one second"; it also costs a log line a second (see S1). Fix the comment with the pace.

Second look

c51-L2: not dead. placeName is still called at 42/media/lua/server/ZeD/ZeD_ServerTickets.lua:231 (defined :205); it is a stub
that always returns nil, so rec.place.name is always nil and Tk.whereText / Tk.whereFull (shared/ZeD/ZeD_TicketProto.lua:196,
:203) always fall to the coordinates. Removing it is safe; nothing else writes place.name.

## c52

Proposed

- c52-L1 Tokens.lua: tokens that nothing in v12's Lua reads (word search over every file, built names checked; the add-ons Quick Loot, Casualties, Loadouts and Dishes do not read them either). Base themes: chromeHi, chromeSh (:85-86, :1053), modalOverlayA (:91), dangerHoverMul (:96), scrollThumbA, scrollThumbHoverA, scrollThumbDragA (:98-100, :1066), tempColdBadge..tempHotBadge (:127-131, :1137-1141). Text sizes: contentPad, contextRowH, modalW, modalH (:435-440, :1277-1282). Spacing: xxl, statGap, sectionIndent, badgeGap, gridCellGap, gridCellPad, resizeHotZone, contextPadH, contextPadV, contextSafeM, textLineGap, headGap, pillBtnPadV (:487-528; three already say "deprecated: nothing reads it"). Ctx: shadowStep, pointerTriOuter, pointerTriInner, balloonMarginV, settleDelayMs (:557-569, with its CTX_NOT_PX entry at :1315). Gp: focusRing*, focusFillA, prompt*, layout*, strip* and chordWindowMs (:599-612, :623, :647-649; the file says "no reader yet" and "this can go"). Radio: pt.chassisBg, btnBg, btnBorder, btnText, brandBarBg, silkScreen and lcd.fgDim, segOn, segOff, chipOff (:680-717). Derived: accentDim, infoText, textOnDanger, soiledWetText, soiledBloodText, soiledDirtText (:793-794, :852-902), T.textCat (:1127), T.rect (:1249-1252). Change: delete them, or keep only the ones meant as the add-on surface and say so in one line.
- c52-L2 Tokens.lua:1362-1366: the OnZeDThemeChanged trigger can never fire (no file adds or registers the event; the comment says so). Remove the block.
- c52-L3 Tokens.lua:379-384: F.rsv1..rsv4 ("Nothing reads these entries"). Remove; the slot notes can live beside ZeD.Font.sdf at :396-400.
- c52-L4 Scale.lua:274-278 S.snapRect has no caller (its twin T.rect has none either); Scale.lua:190-195 repeats S.screenSize and S.autoScale by hand: `local _, h = S.screenSize(); return S.autoScale(h)`.
- c52-L5 Scale.lua:281-287 and :1178-1184: two OnTick handlers that depend on the order they were added (`S._tick == 0` in the second is set by the first); one handler would do. Both, and S.compute every 30 ticks, also run on a dedicated server where nothing reads the scale: wrap the Events block in `if not X.noFonts` (move the X.noFonts line above :281).
- c52-L6 "Reload-safe" headers that do not hold for the whole file: Scale.lua:28 (its six anonymous handlers at :283, :290, :958, :959, :1179, :1190 are added again on a second load), ContextIcons.lua:16 and ContextPxIcons.lua (`ZeD.ContextIcons = {`, `ZeD.ContextPxIcons = {`, `ZeD.PxIconMark = {` at ContextPxIcons.lua:455 are assigned anew, dropping marks added through Atoms.lua:441). Debug reloads only. Change: reword the header to say what is kept, or guard the handler adds with a flag on S.
- c52-L7 ContextIcons.lua: two keys written twice with the same value: "Fish" (:89 and :297) and "Wash Clothing" (:206 and :306). Drop the second of each.
- c52-L8 ContextPxIcons.lua:53, :103, :106, :272, :368, :432, :433: the names inbox-out, text-box-dots, trash-can-check, build-alt, address-card, shield and shield-minus are used by no row of ContextIcons and by no other file. Remove, or mark as kept for add-ons.
- c52-L9 GameCompat.lua:4: the header still calls 42.22 "the stable game" and 42.23 "the Pre-Release"; 42.23 is the stable build now.
- c52-L10 AddonOptions.lua:109 (addRows) accepts `owner = ""` and :132 (joinPreset) does not check that `presets` is a table; client/ZeD/Settings.lua:1407 then indexes it (`j.presets[i]`), so an add-on passing a number throws inside joinPreset. A `type(spec.presets) == "table" or spec.presets == nil` test with the existing logOnce line covers it.

Second look

None among Bugs or Stability and speed.

## c53

Proposed

- c53-L1 42/media/lua/shared/ZeD/Tr.lua:540-564: the comment says this block holds "the English for every key in
  Translate/EN/UI.json" and to "keep the two in step". It holds 15 of 7,295 keys (25 other files register their own with
  trDefault). Six of the 15 are used nowhere in the Lua: UI_ZeD_ModName, UI_ZeD_ModDesc, UI_ZeD_Status_Danger,
  UI_ZeD_Status_Warning, UI_ZeD_Status_Info, UI_ZeD_NoResults (grep over 42/media/lua, no built-up key either). Change: reword
  the comment to "the oldest shared keys", drop the six here and in the 28 UI.json files.
- c53-L2 the "one line" check is written five times and has drifted: Adm.line (ZeD_AdminProto.lua:171), Cm.line
  (ZeD_CommunityProto.lua:62), Ml.line (ZeD_MailProto.lua:46), Ml.subject (ZeD_MailProto.lua:62), Tk.name
  (ZeD_TicketProto.lua:168). All are Tk.clean, then "\n" to " ", then a length test; Adm.line and Ml.line are the same function
  (1..max), Cm.line and Ml.subject allow empty. Change: one Tk.line(s, max, emptyOk) in ZeD_TicketProto.lua, the others call it.
- c53-L3 DP.okVeh (ZeD_DashProto.lua:55) and Ex.okVeh (ZeD_ExtrasProto.lua:139) are the same test; the first one's comment
  says so. Change: keep one (DashProto can point at Ex.okVeh at call time, or both at a Tk helper).
- c53-L4 ZeD_LogProto.lua:513-515 (Lg.findCodes): "claim" and "release" sit in both CODE_KEY and Lg.CLAIM, so a Find such as
  "claimed" lists the same code twice and uses two of the 16 slots (CODES_MAX). Harmless today (the server's readCodes makes a
  set, ZeD_ServerLog.lua:698-708). Change: skip a code already in out.
- c53-L5 ZeD_LogProto.lua:482 (Lg.enWords): a missing argument prints the word "nil", where the client's ZeD.tr prints
  nothing (Tr.lua:411). No line reaches it today (every c.w call passes its arguments; kick, ban and game ban always carry
  a reason, ZeD_ServerAdmin.lua:1363-1365, 1542, 1587, 1682). Change: give "" for a nil argument so the two readers agree.
- c53-L6 ZeD_AdminProto.lua:172 (Adm.line) and ZeD_LogProto.lua:427 (Lg.whoWords) use ZeD.Tk with no
  require "ZeD/ZeD_TicketProto" at the top, unlike the Claim, Community and Mail protocols. It works because both run only
  after every shared file has loaded. Change: add the require to both, so a later file-scope use cannot break on load order.
- c53-L7 ZeD_ClaimProto.lua:60-67 (Cl.houseKey): SafeHouse.getOnlineID is in 42.23 (checked in projectzomboid.jar), so the
  x,y branch and the "not confirmed on 42.21" note are only for older games. Not checked for 42.22. Change: if 42.22 has it,
  drop the branch and the note.

Second look

c53-O2 (32 rsv font files): dead. Shipped on both items, loaded by nothing.
c53-O3 (42/fonts/EN/fonts.txt, copy_icons.ps1, outline_icons.py): dead, repository only. msg_note.png in the same folder is still used at client/ZeD/ZeD_ErrorBox.lua:290 and client/ZeD/ZeD_MessagesWindow.lua:1119.
c53-L1 UI_ZeD_ModDesc, UI_ZeD_Status_Danger, UI_ZeD_Status_Warning, UI_ZeD_Status_Info, UI_ZeD_NoResults: dead. No use in 42/media/lua or ZeDUI/tools outside Tr.lua:546-562 and the 28 UI.json files, and no key is built up from parts ("UI_ZeD_" .. x is used only for month names in two QA tools). Same on main.
c53-L1 UI_ZeD_ModName: dead in the mod, but the string is still used at ZeDUI/tools/qa/mod_pages_sim.lua:123 and :130 as a made-up page name in a fixture (the sim's own stand-in translator, "T:" in front). The mod's real options page is named with a plain string (client/ZeD/Settings.lua:144, PZAPI.ModOptions:create("ZeD_UI", "ZeD-GUI")). Dropping the key does not break the sim, since it never looks the key up in UI.json; change the fixture's string only for tidiness.
c53-L1 the comment at Tr.lua:541-542 ("the English for every key in Translate/EN/UI.json"): wrong as the reader says, the block holds 15 keys.
c53-L7 the x,y branch of Cl.houseKey (shared/ZeD/ZeD_ClaimProto.lua:65-66): dead on 42.23 (zombie.iso.areas.SafeHouse has public int getOnlineID()). Not checkable here for 42.22: only the 42.23 jar is on this PC. It stays reachable on paper while versionMin is 42.17.0 (see c53-O4), so drop it together with that floor, not before.
c53-L5 (Lg.enWords printing "nil"): not a dead-code claim; the function is live (server/ZeD/ZeD_ServerLog.lua:666). The reader's "no line reaches the nil case today" was not rechecked.
c53-L2, L3, L4, L6: not dead-code claims, not checked.

## p1

Proposed

- p1-L1 ZeDUI/tools/release/make_preview.py:109 writes `preview.png` over the current cover by default;
  RELEASE_CHECKLIST.md:31 says never to run it, and stage_workshop.ps1:257 tells you to ("missing (run
  make_preview.py)"). Delete it and fix the message. make_desc.py and make_page_mockup.py build from
  `workshop_description_draft.bbcode` and the newest `tester_description_*` (the October page); check with the
  director's picture work and delete if unused. make_desc.py:186 draws a middle dot and capitals into a plate.
- p1-L2 stage_workshop.ps1:222-223: this refusal can never fire, since every type in `$WorkshopRefused` is already
  removed by `$ToolExts` at line 152; for the same reason the `*pyramid.zip` exception does nothing, and a map
  pyramid placed in the mod later would be dropped without a refusal. Remove the check, or take `.zip` out of
  `$ToolExts` so the check and its exception mean something.
- p1-L3 stage_workshop.ps1:54-70, 232-253, 361-383: `-Description`, `-ChangeNote`, `-Title` and the workshop.txt
  writing serve the game's own Upload, replaced by SteamCMD. Lines 252-253 warn on every current run ("no
  -Description", "no -ChangeNote"), which buries the uncommitted-changes warning. Line 417 names `Workshop/ZeD-UI`
  whatever folder was staged. Remove the unused switches or at least the two standing warnings.
- p1-L4 Four writers of the same item file: release_1_0.py:424-432, make_vdf.py:24-33, stage_luaconsole93.py:62-71,
  set_preview_gif.ps1:89-97. Two of them turn a double quote into a single one without a word where `vdf()` stops.
  Keep `vdf()` and have stage_luaconsole93.py use it (its default `--note`, line 38, is still the 1.0.1 note).
- p1-L5 ZeDUI/tools/release/preview_desk_backup_20261103.png is a backup picture in the tools folder.
  42/fonts/EN/fonts.txt (85 lines, differs from 42/media/fonts/EN/fonts.txt) sits outside `media/`, is tracked and
  is never shipped (stage_workshop.ps1:155-157).
- p1-L6 Comments that say the opposite of the code: v12 send_unstable.py:4 "visibility Unlisted stated" (line 36
  sends Public); send_stable.py:11-13 on main still describes the "Build 42.23 RC" swap that line 50 removed, and
  names `release_1_0/zed_page.bbcode`, a file `verify` stopped reading on Dec 6; retitle_stable.py:2-3 (see B6).
- p1-L7 set_preview_gif.ps1:45, 47: the examples use `-SteamUser hermit`. Check that this is not the real Steam
  login; if the file stays, write `<account>`.
- p1-L8 send_unstable.py:17: no arguments gives a Python traceback (`sys.argv[1]`); send_stable.py:24 has the guard.

Second look

Checked with a grep over `v12/42` and `v12/ZeDUI/tools`.
- p1-L1 make_preview.py: dead (no caller; named only in the message at stage_workshop.ps1:257). make_desc.py and
  make_page_mockup.py: no caller (they name each other in comments only); hand tools for the October page.
- p1-L2 stage_workshop.ps1:222-223: dead. All eight types in `$WorkshopRefused` (141) are in `$ToolExts` (126-132)
  and are taken out at line 152 before `$copy` is filled, so `$bad` is always empty and the `*pyramid.zip` exception
  can never matter.
- p1-L3 `-Title`: dead (no caller). `-Description` and `-ChangeNote`: still used at
  ZeDUI/tools/qa/batch_b6_stage.ps1:43, batch_b6_stage2.ps1:13, batch_stage_true.ps1:13 and
  batch_stage_true_b6a.ps1:13 (beta 6 scripts, themselves history); remove those four with the switches or keep
  the switches.
- p1-L5 42/fonts/EN/fonts.txt: dead (left out by stage_workshop.ps1:155-157; no tool or Lua names the path).
- p1-B10's tools: make_vdf.py, set_preview_gif.ps1 and retitle.py have no caller (set_preview_gif.ps1 is named in
  the message at release_1_0.py:148). release_1_0.py itself is still used: send_stable.py:21, send_unstable.py:14,
  send_page.py:13, send_page_stable.py:12, retitle.py:14 and retitle_stable.py:11 import it, so only its 1.0
  commands can be retired, not the file.

## p2

Proposed

- p2-L1 ZeDUI/tools/qa (folder) and main/DEVELOPING.md:60-125: there is no one command for a release. DEVELOPING.md lists the release test at two sizes plus the menu and mods runners; RELEASE_TEST.md adds three more setups; the static checks are named nowhere; the order lives in docs and memory. Change: one release.ps1 that runs the precheck of S1, then the release test at each listed setup, stops at the first non-zero and prints one table.
- p2-L2 ZeDUI/tools/qa/release_test_large.txt, release_test_hicon_large.txt, release_test_light_lite.txt: three hand copies of release_test.txt that have already drifted (none has rt_strain.lua, release_test.txt:20). Their zedqa_cfg_*.lua are three copies of 23 lines. Change: one manifest and a `-Setup large|hicon_large|light_lite` switch that prepends one cfg script taking the setup as a word.
- p2-L3 ZeDUI/tools/qa/*.ps1: the lock, the game start and the bump are written again in each side runner: 54 files write "busy", about 26 start the game exe themselves, `Bump` is re-done in mp_client2.ps1:23 and zedqa_menu_mods_run.ps1:40-44. Change: the shared helper of B7.
- p2-L4 Dead by name and date (not read in full; last commits Nov 5 to Dec 7, each named for one beta, one hotfix or one day's queue): 71 batch_*.ps1 (about 45 named by nothing else), 16 b3a_/b9_/b9a_/b10_/b11_*.ps1, final_1018_20261204.ps1, final_1019_20261204.ps1, final_1024_20261207.ps1, night_stable_20261202.ps1, night_stable_20261205.ps1, qa_4222_20261203.ps1, after_rewrite_run.ps1, beta21_report_run.ps1, hotfix_report_run.ps1, beast_report_run.ps1, zedqa_4223_copy_run.ps1, zedqa_276_oneproc.ps1, zedqa_278_memoriam.ps1, zedqa_280_bar_run.ps1, zedqa_308_*.ps1, p295_hand_run.ps1, perf292_*.ps1. Also 33 files with no extension (b8n*_*, b8_console*, diag1 to diag7: 1.8 MB of old run reports and console cuts; b8n2_regression is a Nov 7 report), main_run_retired_20261118.txt, and zedqa_prelude2.lua (named only by four b8 and b9 manifests). A cleanup to archive/ would move about 110 runners, about 620 manifests that no ps1, py, md or json names (gallery 75, compat 56, bN 31, mp 31, plN 22 and more) and about 117 scripts that no manifest or runner names: roughly 880 of the folder's 2,439 files. archive/ (197 files) and retired/ (1) show the habit exists; it stopped in mid November.
- p2-L5 ~/Zomboid/mods/ZeDQAShim/42/media/lua/client/ZeDQAShim/QABridge.lua (outside the repo, 182 lines): a hand copy of the bridge for runs with ZeD off, not under version control and already behind: no state line, and no 42.23 ZeD.GameCall path (its line 138 calls MainScreen.onMenuItemMouseDownMainMenu directly, the call the real bridge had to stop making on 42.23). whole_run.py:122 and :180 depend on it. Change: keep it in the repo beside shim/.../QARole.lua and build it from QABridge.lua.
- p2-L6 ZeDUI/tools/qa/collections/whole_run.py:45, 157, 166-178: lives only on bridges-12 but takes the runner, the kit and v12_smoke.lua from the main checkout by absolute path (v12_smoke.lua exists only in main), and patches the runner by text replace with asserts. It works only with both checkouts present and in step. Change: take everything from REPO.
- p2-L7 ZeDUI/tools/release/send_unstable.py: lacks send_stable.py's check that the staged copy's version matches; the two senders are near copies. Change: share the check.
- p2-L8 42/media/lua/client/ZeD/Input/FocusManager.lua:2813: `if ZEDQA_FRESH_STOPS then return false end` is a test switch read from a bare global in the shipped path; any mod that sets that global turns the waiting stops off. Speed only, no wrong result. Change: read it only when the bridge is installed (`ZeD.QABridge._installed`).
- p2-L9 Words that no longer match the code: ZeDUI/tools/qa/zedqa_prelude.lua:6-7 says a paused game reads WARN, and the runner now stops the run for it (zedqa_run.ps1:851). ZeDUI/tools/qa/zedqa_run.ps1:679 says "(5 minutes)" under a loop that waits 10. ZeDUI/tools/qa/README.md still says "never fullscreen" and 42.20.2. ZeDUI/tools/qa/mp_server.ps1:123 assigns to `$args`, an automatic variable.
- p2-L10 ZeDUI/tools/qa/rt_coverage.ps1:102: the phrase match that proves a row also matches a phrase inside a comment of the rt script, so a commented-out check still proves its row. Of about 1,088 rows about 350 are proven by a phrase; the rest pass on the words "elsewhere" (339), "not here" (246), "not yet" (17), "by hand" (10) or a sim's name (56), none of which the gate can test. Worth one line in the gate's output ("350 proven in game, 56 by sim, the rest by word").

Second look

p2-L4 (old runners and manifests): not checked, outside this pass. p2-B11's "26 side runners" claim is wrong, see there.

## p3

Proposed

Helpers written more than once that belong in rt_kit.lua:

- p3-L1 Read and write a Zomboid/Lua file: ZeDUI/tools/qa/rt_hud.lua:842-856 (S.readFile, S.writeFile), ZeDUI/tools/qa/rt_system.lua:144-163 (H.readLines, H.writeLines) and 100-141 (the ini readers and writer). One `RT.readFile(name)` that returns nil for an absent file and one `RT.writeFile(name, text)`.
- p3-L2 A rectangle on screen: ZeDUI/tools/qa/rt_hud.lua:81 (S.onScreen), ZeDUI/tools/qa/rt_system.lua:89-97 (H.onScreen), ZeDUI/tools/qa/rt_cards.lua:178-189 (H.menuOnScreen), and the kit's own test inside RT.bounds (rt_kit.lua:203). One `RT.onScreen(x, y, w, h)` and the menu measure of B3.
- p3-L3 The context menu: ZeDUI/tools/qa/rt_hud.lua:181-191 (S.ctx, S.menu, S.closeMenu) and 2112-2115, ZeDUI/tools/qa/rt_cards.lua:172-176 (H.ctxMenu). One `RT.menu()` and one `RT.closeMenu()`.
- p3-L4 Options: ZeDUI/tools/qa/rt_hud.lua:68-69 (S.opt, S.setOpt), ZeDUI/tools/qa/rt_system.lua:190 (H.val) and its option getters, and the inline `pcall(function() o:setValue(v) end)` all through rt_cards. One `RT.get(o)` and `RT.set(o, v)`, plus a `RT.keep(o)` that records a value and restores it in the kit's own take-back, which would remove most of B11's lines.
- p3-L5 Pause and speed: ZeDUI/tools/qa/rt_hud.lua:1110-1119 (S.pause) and 89, ZeDUI/tools/qa/rt_cards.lua:436, ZeDUI/tools/qa/rt_system.lua:1817 and 2073 (`if getGameSpeed() <= 0 then setGameSpeed(1)`). One `RT.pause(on)` and one `RT.speed(n)` that keep what they found.
- p3-L6 The game's Lua error count: ZeDUI/tools/qa/rt_system.lua:72-76 (H.errs); rt_hud and rt_cards do not read it. If `Q.start` read it at a script's start and end and failed on new errors, all 13 scripts would have the check and the FAIL would name the script.
- p3-L7 Stop the action queue: ZeDUI/tools/qa/rt_cards.lua:74 (H.stopActions) and the inline `S.p:StopAllActionQueue()` in rt_hud (88, 2506 and more).
- p3-L8 Move and face the character: ZeDUI/tools/qa/rt_hud.lua:67 (S.moveTo) with its S.moveFar and S.face. One `RT.moveTo(x, y, z)`.
- p3-L9 A press on a tab strip zone: ZeDUI/tools/qa/rt_cards.lua:2053-2062 (H.stripZone, H.press) beside the kit's RT.goTab. RT.goTab answers true when the zone exists even if the press did nothing: have it answer whether the active tab changed.
- p3-L10 Is a pad joined: ZeDUI/tools/qa/rt_cards.lua:2140 uses `JoypadState.players[S.pn + 1]`, ZeDUI/tools/qa/rt_system.lua:1208 uses `JoypadState.players[1]` and reads it once when the file loads. One `RT.padJoined()`, read when the step runs.
- p3-L11 The guard for a missing kit: ZeDUI/tools/qa/rt_cards.lua:34-39 prints ERR, ZeDUI/tools/qa/rt_system.lua:55-60 prints FAIL, rt_hud.lua has none (it throws at line 61 on `RT.make`). One wording for all.
- p3-L12 Both windows open: ZeDUI/tools/qa/rt_system.lua:164-169 (H.bothOpen) beside the kit's RT.isOpen, RT.pairOpen and RT.pairShut.
- p3-L13 Sweep things off the ground: ZeDUI/tools/qa/rt_hud.lua:1397-1422 and 1523-1530, ZeDUI/tools/qa/rt_cards.lua:2468-2481. Goes into RT.takeBack (B6).

Other lean points:

- p3-L14 ZeDUI/tools/qa/rt_cards.lua:1823-1877 and 1921-2042: about 180 lines of diagnostics with no check (S3). Delete.
- p3-L15 ZeDUI/tools/qa/rt_kit.lua:125-142: RT.pad, RT.padDir and RT.padDown return only whether the call did not throw, never what the handler answered, so a script cannot tell "the press was taken" from "nothing happened". Return the handler's own answer as a second value.
- p3-L16 ZeDUI/tools/qa/rt_hud.lua:62 and ZeDUI/tools/qa/rt_system.lua:62: the comments say the runner gives 900 s and 1200 s; release_test.txt gives both 1800 s.
- p3-L17 ZeDUI/tools/qa/rt_system.lua:573 and 810: two statements on one line (`end    local LITE_ROWS = ...` and `end    if QC then ...`), easy to miss when reading.
- p3-L18 ZeDUI/tools/qa/rt_hud.lua:1730 and 1775: `opt.onSelect(opt.target)` calls a menu row without its params, so a row that needed them would be called wrongly by the test, not as the game calls it. Call it the way ZeD_ContextList does.
- p3-L19 ZeDUI/tools/qa/rt_hud.lua:1469 and ZeDUI/tools/qa/rt_cards.lua:1726: skips that can never run on this save are printed on every run. Remove them, or list them in FEATURE_MAP as checked by hand.
- p3-L20 ZeDUI/tools/qa/rt_cards.lua:1962-2019: `Q.skip("NOTE rack Cancel comparison", ...)` uses the skip counter for a diagnostic note. It goes with L14.

Second look

None of the Lean and clean entries claims dead or never-called code (L14 and L20 are diagnostics that do run; that is S3 above).

## p4

Proposed

- p4-L1 File read and write for ZeD's own files is written four times: rt_pad.lua:1173-1187 (`S.readFile/S.writeFile`), rt_hud.lua:840-856, rt_lite.lua:62-92 (`readIni/writeIni`), rt_system. One `RT.readFile/RT.writeFile` in the kit, going through `ZeD.Compat.fileReader/fileWriter` so it reads what the mod reads on 42.23.
- p4-L2 Pad mode on and off (hold the lock, release buttons, put the lock back): rt_inventory.lua:1042-1060 and 1948, rt_windows.lua:1185-1186 and 1449-1462, rt_pad.lua:124-126 and 1504-1510. One `RT.padMode(on)` that remembers the found lock.
- p4-L3 Tap and hold: `H.queuePress` (rt_inventory.lua:1072-1081), `yDown/yTap` (rt_windows.lua:105-116), the A press in rt_cards.lua:266-277. One `RT.tap/RT.hold` (see p4-S1).
- p4-L4 Zone lookup and a click at its middle: `H.zone/H.click` (rt_inventory), `X.zoneBy/X.clickZone/X.clickAt` (rt_windows.lua:137-142), `H.hit/H.click` (rt_media). One `RT.zone(panel, id)` and `RT.click(panel, x, y)` that returns whether the handler ran clean.
- p4-L5 Fake pointer: `H.withGlobals` (rt_inventory), `X.withMouse` (rt_windows), rt_pad.lua:753-768. One `RT.withMouse(x, y, fn)`.
- p4-L6 Small copies: error count (`errCount`, rt_windows.lua:40-44 and rt_media.lua:737), table copy (`X.copy`, `S.copy`), list holds (`H.has`, `X.has`), drawer settled waits (`settled` in rt_windows, `H.settled` in rt_media), wheels shut (`X.wheelsShut`, `S.closeWheels`), pause and speed (`H.pause`, rt_windows.lua:1157-1173), action queue empty (`H.queueEmpty`, rt_pad.lua:1364-1365), remove a thing from the world (`H.removeItem`, rt_pad.lua:1413-1421), Escape and the pause menu (`H.escape/H.pauseMenuUp` in rt_media, rt_hud.lua:1963).
- p4-L7 rt_media.lua:49 `Q.maxMs = 780000` with the comment "the runner gives this script 900 s": the manifest gives 1800.
- p4-L8 rt_media.lua:1748 puts back `S.recWas`, which nothing sets: a dead line.
- p4-L9 rt_inventory.lua:208-221, 299-302, rt_windows.lua:84-95, rt_pad.lua:1454 restore a method with `rawget(obj, name)`; in Kahlua that reads through to the class, so the class method is left as an own field of the object. Harmless here; `obj[name] = nil` when the object had none of its own is the clean put-back.
- p4-L10 Put-back checks ("the bag holds all its own things again" rt_inventory.lua:1993, "both windows are where and as big as they were" rt_windows.lua:1526, rt_pad.lua:529, 1515-1522) are counted as passes of the mod. Print them under their own word so the pass count is the mod's.
- p4-L11 rt_kit.lua:82 prints `VERDICT PASS 0` for a script whose every check was skipped; the runner catches it ("checks nothing") but the kit could say it itself.

Second look

p4-L8: dead. `S.recWas` is read at ZeDUI/tools/qa/rt_media.lua:1748 and set nowhere in v12/42 or v12/ZeDUI/tools
(S is rt_media's own local table, line 54).

## p5

Proposed

- p5-L1 rt_coverage.ps1:35: only client/ZeD and shared/ZeD are scanned. The 11 server files
  (42/media/lua/server/ZeD/ZeD_Server*.lua, server/Items/ZeD_WatchLoot.lua) need no row; only ZeD_ServerDash is
  named anywhere in the ledger. Add the server folder to the scan.
- p5-L2 rt_coverage.ps1:132-140: the entry-function rule passes when any one name of four or more letters appears
  as a word anywhere in all the mod's text, comments included; 110 rows name no function at all. Search the owning
  file only, and for a definition (`function X.name` or `X.name =`).
- p5-L3 rt_coverage.ps1:127-130: a file named anywhere in an entry cell counts as owned, so ownership is per file,
  not per feature: a new feature added to an old file needs no row. Say so in the ledger's header, which claims
  more ("a feature added without a row").
- p5-L4 rt_kit.lua:26: RT.p is taken once at load; fine for one run, stale after a death. Read it through a function.
- p5-L5 rt_addon.lua:467: the second drag start `S.mdArm = S.mdStart()` is not checked; if it fails, :469-486 are
  skipped without a line. Add a Q.check on it.
- p5-L6 rt_kbmap.lua:343: the "Options key list" check is a skip when MainOptions.keyText has no entry; open the
  Options screen once in setup so it always runs.
- p5-L7 rt_tour.lua:141-153: in the release test only the "does not start by itself" branch runs, chosen by the
  mod's own TU.wanted(); the first-launch start is tested only by tour_run.ps1. Name tour_run.ps1 in the ledger row.
- p5-L8 rt_addon.lua (ItemMeter.of, LootCard.content, FishingLog.record, Options.addGroup, Watch.register): model
  calls only; "catches are logged" calls FL.record itself (:728). Fine as hook tests; the ledger rows should not
  read as if the drawn surface were checked.
- p5-L9 rt_coverage.ps1 prints nothing about skips or about rows per kind; one summary line would make drift visible
  (see B2).

Second look

None of the reader's Lean entries claims dead code in the mod. The two dead checks (rt_lite.lua:516-524 first
branch, rt_addon.lua:920) are under B7.

## p6

Proposed

### p6-L1 MapsTabExt.lua's note on the right-click order is out of date on 1.2
v12 client/ZeD/MapsTabExt.lua:48-51 still says an admin's menu "may already be open" when groundMenu runs. Since 2b766f873 the extensions go first and the admin menu is added onto theirs (MapsTab.lua:967-975, `onto`). Reword the four lines to the new order.

### p6-L2 Mod fixes made on 1.2 that touch files stable has (the director's call, not a fault)
Each one ends an error or a wrong screen with one given mod on, in a file that exists on main, and each is small. They were made as 1.2 mod support, so they are in 1.2's scope and I do not count them as missed carries, but a stable player with that mod still meets the fault: 9694ada02 (Overrides/Stations.lua, 2 lines: Functional Gutters errors after the Build tab opens), d6e10075f (ZeD_Chat.lua, 13 lines: Ping Items! Friends' lines never show in ZeD's chat), ddeb54d8e (Overrides/Garment.lua: Interactive Tailoring's window lost when it loads first), 280c7c14d (Overrides/Prompts.lua, 3 lines: No Welcome Window), d5c93599f (MapsTab.lua: map labels fail to load with Companion Dogs), 6b0f10f35 (ReadMarks.lua: Working Knowledge's read ticks), e416d7d0c (MechanicsTab.lua, ItemCard.lua, Atoms.lua: Vehicle Repair Overhaul's hidden repairs still listed), c7c6fb73c (MechanicsTab.lua: All In One Tool's lent wrench not given back). If any of these mods is on the stable page's supported list, carry its commit.

### p6-L3 Recipe card by controller on stable (not my lot, passed on)
On main the recipe card's stops have an empty onFocus (CraftingCore.lua:5205 and :5223) and no CC.cardFollow, so a stop below the card's view is not scrolled to by the controller. 1.2 added the follow (859dbc1e9) and then fixed it (fcf3a9cae, 75ba61afa). I did not confirm what a pad player sees on stable; the reviewer of CraftingCore.lua should say.

Second look

None in p6.

