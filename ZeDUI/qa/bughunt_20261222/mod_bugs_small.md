# The mod: small bugs (grade C)

Look an id up here from ../CHECK_bughunt_20261222.md. Line numbers are 1.2.3 (1e0345559) unless a line says main (1.1.7, 5bde798e6). "The reader" is the first look; what stands here is the second look.

### c01-B3 Nine of the game's 28 genetic disorders have no catalog row and never show
  CONFIRMED  grade C  lines: both
- Where: AnimalsDisorderCatalog.lua:21-46; dropped at AnimalsData.lua:497-498 (main :461).
- Case: the game lists 28 names (AnimalGenomeDefinitions.lua:60-88: 26 bad, 2 good); the catalog has 19. Missing: bully, weak, bony, growSlow, slowWalking, brave, idiot, feeble, blind. A hen with "blind" on both alleles has it in getGeneticDisorder(); lookup gives nil and the row is skipped, so at Animal Care 10 the Genetics section does not draw at all for her (drawGeneticsSection returns 0 on an empty list), while "sterile" would show. The game itself shows disorders only to the debug cheat, so this is a gap in ZeD's own extra, not wrong data.
- Game check: one run. Animal Care 10; on a spawned animal set both alleles of one gene to "blind" (`allele:setGeneticDisorder("blind")` on both, then `AnimalGene.checkGeneticDisorder(animal)`), open its page: no Genetics section. Repeat with "sterile": it shows.
- Fix: add the nine rows with new text keys (label and desc each); as the floor, in getVisibleDisorders show an unknown key under its own name when canSeeAll.

### c01-B4 Split screen: one run slot and one zone cache serve every local player
  CONFIRMED  grade C  lines: both
- Where: AnimalsQuick.lua:619 (one AQ.run), 853 (halt of whatever run stands), 777-781 (halt clears r.player's queue); AnimalsTab.lua:3627 (`if Q.run then`, no player test; main :3531), 3772 (Stop); AnimalsData.lua:206-210 (no pn passed to getZoneNameOf).
- Case: split screen, player 1 milking five cows. Player 2 presses Milk on their own selection: AQ.start passes AQ.can, then halt(AQ.run, "replaced") runs ISTimedActionQueue.clear on player 1 and ends their run after n of 5. While either run goes, both players' bands show its count and a Stop that stops it. getZoneName reads player 1's cache for everyone, then falls back to the animal's own getDZone, so that half is mostly harmless. Nothing guards it.
- Game check: not showable in one run without a second local player (split screen with a controller).
- Fix: in AQ.start, before the halt: `if AQ.run and AQ.run.player ~= player then return false, nil end` (the band then greys or says nothing; a "busy" line needs a new text key); in drawZoneBand use `if Q.run and Q.run.player == player then`; give AD.getZoneName a pn and pass it from AnimalsTab.lua:1374 and 4433.

### c02-B2 Butcher yields are keyed by animal names the game does not use
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:154-174 (YIELD_FACTORS, DEFAULT_YIELD), :463-466 (getYieldInfo), shown at :3382-3390 (drawButcherRow) and summed at :3302.
- Case: AD.getAnimalType (AnimalsData.lua:160-164) returns IsoAnimal.getAnimalType(), the key of AnimalDefinitions.animals. The game's keys (grep of the game's Lua): boar buck bull chick cockerel cow cowcalf doe ewe fawn gobblers hen lamb mouse... piglet rabbuck rabdoe rabkitten raccoonboar raccoonkit raccoonsow ram rat... sow turkeyhen turkeypoult. The table's pig, sheep, chicken, rooster, turkey, rabbit, deer, stag and raccoon are not among them. A cockerel beside a hen: hen gets 0.55 and Feathers, cockerel falls to the default 0.40 and Bone. Same for gobblers, rabdoe, rabbuck, buck, raccoonsow, raccoonboar. Nothing guards it. The numbers are the mod's own estimates and nothing acts on them, so grade C, not B.
- Game check: one run. Butcher sub-tab with a hen and a cockerel of like weight in a zone: the two rows show different meat shares and products. Or by Lua, print the roster rows' yield for both.
- Fix: rename the keys: rooster to cockerel, turkey to gobblers, stag to buck, rabbit to rabdoe and rabbuck, raccoon to raccoonsow and raccoonboar; drop pig, sheep, chicken, deer.

### c02-B3 The stress sources line starts with three stray characters, not an arrow
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:2961-2963 (drawVitalsSection); main :2865.
- Case: `"\226\134\146 " .. table.concat(sources, ", ")` goes straight to panel:drawText. Kahlua turns each decimal escape into one character (codes 226, 134, 146), not into U+2192 (knowledge bank Q135, measured in game for "\194\183"). The text draw override (Overrides/TextScale.lua:94-104) passes the string on unchanged, and the only table that maps this string to a picture (ZeD_PadGlyphs.lua:254-256 ALIAS) is read by G.roles for prompt text, never by drawText. So the line starts with an a-circumflex (plus whatever the font does with two control codes) and not an arrow. By reading only; what exactly is drawn was not seen.
- Game check: one run. Open the page of an animal with stress over 10 and one inferred source (a hungry or thirsty animal), Husbandry any level; look at the dim line under the Stress row; take a picture.
- Fix: drop the escape and draw ZeD.Atoms.drawTriangleRight before the text, or start the line with plain text.

### c02-B4 A "Breeding" head with nothing under it at Husbandry 3 and 4
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:3058-3065 and :3119 (drawBreedingSection), caller :3239-3240; the same shape in drawProductionSection :2993-2998 and :3044.
- Case: Husbandry 3 or 4, an adult that is not pregnant. canSee("pregnancy_yn") passes (gate 3, AnimalsData.lua:55, 81-86), the head is drawn at 3065, then: not pregnant, mating_calendar needs 7, acceptance_num needs 5, needsMother is false for an adult (AnimalsData.lua:457). hasContent stays false, the function returns 0, the caller does not advance. A bare "Breeding" head is left at the foot of the page, not counted in the page's height. Nothing stops it. Production: only if isLaying is true while eggs per day, milk and wool are all 0 (not checked whether the game gives that), so that half is unproven.
- Game check: one run. Set Husbandry to 3, open any adult, non-pregnant animal's page: a "Breeding" head with nothing under it.
- Fix: in drawBreedingSection work out the rows first (pregnant, season row allowed and present, trust allowed, orphan) and `return 0` before detailHead when none; same test order in drawProductionSection.

### c02-B6 Back from an animal that has no zone goes through a zone page that has no zone
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:285-287 (navigateBack), reached after :4437-4439 (AT.showAnimal with no zone), also :3194 and :3202.
- Case: showAnimal on an animal with no zone sets zoneName nil, view "overview", then "animal". Back runs navigateBack: view becomes "zone" with zoneName nil. Next frame (render :4032-4054) draws the Back bar and the zone band for a nil zone, renderRanchZone finds no summary (:2722-2726) and calls navigateBack again, which lands on the overview. So the end state is right; the fault is one frame of a zone page for no zone, plus a ring rebuild. No throw found (highlightZone and the band take a nil name). Hard to see by eye.
- Game check: one run by Lua only: after AT.showAnimal(win, wildAnimal) press Back and print AT.getState(win).view on the same tick: "zone" with zoneName nil. By eye it is a single frame.
- Fix: line 286 `state.view = state.zoneName and "zone" or "overview"`.

### c02-B7 Controller: a Save that is refused (name taken) is handled as a save
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:3843-3846 (AT.zoneAct), :784-785 (commitRename), :3812-3820 (zoneReturn).
- Case: zones "Zone 1" and "Zone 2". Pad: X on Zone 2's card on the overview > Rename (zoneMenu passes from = "animals:zonecard:Zone 2"), type "Zone 1", A on Save. commitRename returns at 785 with the box open and _animalsRenaming still true. zoneAct does not look and runs zoneReturn: from is a zone card, so navigateBack: the page drops to the overview, the box is hidden, the typed name is gone, nothing says why. Started from the band's Rename, the return stop is cleared and the focus target is a Rename button that is not drawn while the rename is still open. The mouse path (:4122-4124) calls commitRename alone and is fine. Nothing is renamed wrongly, so grade C.
- Game check: one run by Lua, on a save with two zones: `AT.zoneAct(win, "rename", true, "animals:zonecard:Zone 2")` from Zone 2's page, set the box text to "Zone 1", `AT.zoneAct(win, "save", true)`, then print AT.getState(win).view: "overview", name unchanged.
- Fix: in zoneAct after commitRename: `if id == "save" and win._animalsRenaming then return true end` (stay on Save, box open).

### c02-B8 Cancel and Back hide the rename box without taking the keyboard from it (controller)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:799-803 (cancelRename), :301-306 (navigateBack tail); focus taken at :772 and again by the game's on-screen keyboard when it closes (ISOnScreenKeyboard.lua:459-464, hide() calls textEntryBox:focus()).
- Case: pad: Rename, then B or Cancel. cancelRename only calls setVisible(false). javap: UITextBox2 has no setVisible of its own and update() never drops doingTextEntry for a hidden box, so the hidden box keeps the keyboard (matches knowledge bank Q237). Keys do nothing until a left click (UIManager unfocuses on every left press) or until the Animals tab goes (the tick watcher at :4473-4480 calls _endZoneEdit, which does unfocus). A mouse click on Cancel is safe. So it bites a pad player who then reaches for the keyboard, or player 1's keyboard in split view after player 2 cancels.
- Game check: one run by Lua on a zone page: `AT.zoneAct(win, "rename", false)`, `AT.zoneAct(win, "cancel", false)`, then print(win._animalsRenameEntry:isFocused()): true, and keyboard keys are dead until a click.
- Fix: in cancelRename add `entry:unfocus()` after setVisible(false); in navigateBack replace lines 302-306 with `AT._endZoneEdit(win)`.

### c03-B2 The "Worn and held" line piles up click zones in the band's kept list; after a scroll, a click where the line was opens the Equipment tab
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ContainerControls.lua:1342-1371 (CT.drawWornLine appends to `cc.hits`), InventoryRenderer.lua:3223-3251 (bandTaped: `cc.hits = tp.hits` at 3238, `tp.hits = cc.hits` at 3250), 3737 (addZones), 4079 (drawWornLine), DrawTape.lua:247-259 (tape life). main has no DrawTape.lua and no bandTaped.
- Case: Worn and held set to the Equipment tab only (not the default, Settings.lua:326-337), something worn, pointer resting on the main inventory list with the line in view. Frame order holds as the reader wrote: CT.layout makes a new `cc.hits`, bandTaped swaps in the tape's own table, addZones registers every entry, drawWornLine appends one more to the tape's table. It grows by one a frame. Nothing stops it within a tape's life.
- Two corrections that shrink it. The tape does not live 3 seconds: `life = DT.LIFE_MS + (_made * 37) % DT.SPREAD_MS`, 250 to 340 ms (2 or 4 times that with the performance setting On or Strong). So the list holds about 15 to 20 stale entries at 60 frames a second, not a few hundred, and a stale click zone outlives a scroll by a third of a second at most. And with a short list that does not scroll, the stale zones sit exactly on the line, so the click still does the right thing. The wrong click needs: that setting, a list long enough to scroll, the line scrolled through, and a click on a row where the line was within about 0.3 s. Then onMouseDown (ZeD_CharacterWindow.lua:7433-7444) takes the first zone, a "cc:" one, and CT.press opens the Equipment tab. The other real cost: while the pointer rests there CT.syncFocus sees a new length each frame and rebuilds the band's stops (a table and a closure per entry) every frame.
- Game check: one run. Set Worn and held to Equipment tab only, wear a shirt, pointer on the inventory list with the line showing. By Lua each frame: `#content._cc.hits` (content = the Character window's inventory list panel) climbs by one a frame and falls back about three times a second. The wrong click is hard to hit by hand (0.3 s).
- Fix: in CT.drawWornLine, before the append, drop the line's old entry so the table never holds two: `for i = #cc.hits, 1, -1 do if cc.hits[i].key == "wornline" then table.remove(cc.hits, i) end end`. (Or the reader's `cc.wornHit` slot.)

### c03-B4 getTool never finds a tool, so the tool a build recipe names is never set on the cursor
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/BuildingTab.lua:347-363 (getTool), 570-572; main 317 and 540-542.
- Case: `InputScript.getPossibleInputItems()` is `List<zombie.scripting.objects.Item>` (javap). Item, GameEntityScript and BaseScriptObject have no getFullType (Item has getFullName), so `item.getFullType` is nil for every entry and getTool returns nil for every recipe: `equipBothHandItem`, `firstItem` and `secondItem` are always nil. What a player meets is small: the game's cursor still equips a hammer by itself when a tool slot takes one (`noNeedHammer`), and the tool shown in the hands during the build comes from the logic, not from these fields (`action:setOverrideHandModels(self.buildPanelLogic:getModelHandOne(), ...)`, ISBuildIsoEntity.lua:872). The only difference from the game's panel: a tool that is not a hammer (a saw, a torch) is not left equipped in the hand.
- The trap the reader names is real: the game's getTool (ISBuildPanel.lua:223-243) returns a full type string and looks only in the inventory; tryBuild reads `firstItem` and `secondItem` as type names. Passing an item object, or a type whose item is still in a crate, throws inside tryBuild (`groundItems[self.firstItem][1]` on nil) after startCraftAction. Also the game's own `equipBothHandItem` path calls `:getContainer()` on that string (ISBuildingObject.lua:237-238), so that field is better left nil.
- Game check: one run. Start a build whose recipe names a right-hand tool that is not a hammer; `getCell():getDrag(0).firstItem` is nil (the game's own build window gives a type string).
- Fix: delete getTool and lines 570-572 (nothing changes for the player, the dead code goes). Only if the tool in hand is wanted: copy the game's getTool for firstItem and secondItem alone.

### c03-B6 A held balloon is skipped on alternate frames when frames are shorter than 4 ms
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Balloon.lua:801-805 (B.redrawHeld), S.t stamped in B.draw at 783-788.
- Case: pointer moved from a control onto its balloon (B.held), so only redrawHeld draws it. Frames 3 ms apart (about 300 a second): drawn at t = 0, next frame `now() - S.t` is 3, under 4, returns true without drawing; next frame 6 or 7, draws. Every other frame has no balloon. Nothing else redraws it. At 250 frames a second or fewer it cannot happen.
- Game check: not showable in a normal run (needs frames under 4 ms with a balloon held; a still or a film will not catch it). A sim can: call B.draw, step the clock 3 ms, call B.redrawHeld and count the draws.
- Fix: stamp a frame number, not a time. A counter stepped on OnPreUIDraw (ContainerGates already keeps `G.frame`): `S.f = frame` in B.draw, and in redrawHeld `if S.f == frame then return true end`.

### c04-B1 The ingredient list is kept across a change of dish when the pot is the same
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/CookingTab.lua:373 (the cache test in ingredients), :465 (what the cache keeps), :957-964 (loadSaved, no clear), :1464-1466 (the pick of a saved dish).
- Case: the reader's case as written does not show it, and one of the reader's two paths is wrong. (1) Line 1518-1520 is safe: s.bases only changes inside scan(), and scan() clears the cache at line 305 in the same frame. (2) The test at 373 also holds c.hasIng, and loading a saved dish makes the plan non-empty, so with an empty plan before the pick the cache misses and is rebuilt. The fault needs one ingredient already planned. Traced: one Bowl in reach, Fruit Salad chosen, an apple planned (hasIng true, cache made for the FruitSalad recipe, 34 item types). The player opens Dish and picks a saved "Salad: Lettuce" (also made in Base.Bowl). loadSaved sets s.dish and s.plan and leaves s.ingCache. Next frame curBase gives the Salad entry for the same bowl: c.item == b.item, c.at == s.scanAt, hasIng true both times, so the Fruit Salad rows are returned. The left column shows Fruit Salad's rows, the lettuce is not in byKey so its planned row gets the red dot and Make is gray (row() at 1241-1242), until the next scan, 1 second at most. A press on a stale row in that second puts an ingredient in the plan that the new dish may not take; after the scan it reads as not in reach, nothing worse. Other pairs that share a base: Soup and Stew (Base.Pot), Pie and Sweet pie (Base.PiePrep).
- Game check: showable, but it lasts under a second, so by a Lua probe and not by eye. Spawn Base.Bowl, a lettuce and an apple. Cooking tab: Salad, add the lettuce, Save. Pick Fruit Salad in Dish, add the apple. Pick the saved Salad and in the same tick read `ZeD.CookingTab._test.ingredients(win._cook, chr)`: the rows are still the Fruit Salad list (no lettuce row).
- Fix: line 465 add `recipe = r` to the table; line 373 add `and c.recipe == b.recipe` to the test. (Or one line in loadSaved: `s.ingCache = nil`.)

### c04-B3 The object card never tells the cook clock a food left the heat
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/CookClock.lua:84-88 (the start-over needs a call with hot false), :104 (the rate is only replaced when three slopes agree); 42/media/lua/client/ZeD/ObjectCards.lua:748-754 and :758 (minutesLeft is called on the hot side only; main: 749 and 756); 42/media/lua/client/ZeD/StationAppliance.lua:500 and :504 call it in both states.
- Case: traced with the file's own numbers. A food in a range at 100, object card showing, appliance window shut: rate 1.27 measured. At game minute 20 the range is switched off, set to 300 and switched on at minute 24. `on` is false in between, so cookRows never calls the clock. At 24: dt = 4, not over STALE (10), hot true, so the sample is appended; the 6 minute window now holds the gap, the slope is about 0.7, it does not agree with 1.27, agree goes to 0 and e.rate stays 1.27. The slopes go 0.7, 0.8, 0.9, then no slope for two minutes (span under 5), then 1.88 three times; e.rate becomes 1.88 at minute 31. For those 7 game minutes (about 17 real seconds at the default day length) the card divides by 1.27: about 19 minutes shown where 12 to 13 are left. The header's promise (percent until a new rate is measured) is not kept. When the heat is the same after the switch the old rate is right and nothing wrong shows, so this is a small, rare slip. A gap over 10 game minutes starts over by itself.
- Game check: one run, some waiting. Steak in a range at 100, hover for the object card until it shows minutes (about 8 game minutes), switch off, set 300, switch on within 10 game minutes. Then `ZeD.CookClock.sample(food, food:getCookingTime(), true)` answers the old rate (about 1.27) where nil is promised; the card's minutes read about half as long again as the truth.
- Fix: in ObjectCards make both calls like StationAppliance's (minutesLeft already answers nil when not hot): move line 751 out of `if hot` to after the if/else, and at 758 write `left = CC and CC.minutesLeft(it, ct, toCook, hot) or nil`. In CookClock line 86 add `e.shown = nil`.

### c04-B4 Group words match inside other words
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ContextMenuRegistry.lua:336-342 (v12; main has the same plain find without the name cache), :252-258 (englishCategory), :263-300 (exactCategories does not rescue: it files each known label through englishCategory), :1149-1183 (applyPins orders the top rows by group).
- Case: `Registry.categorize("Treat Problem")`: not a kept name, not in the exact table as another group, no localized word, then the English list in order; "eat" is first and `string.find("treat problem", "eat", 1, true)` is 2, so USE. The game's labels checked in Translate/EN/ContextMenu.json: "Treat Problem", "Create %1", "Turn AC/Heater on" and "off" (eat), "Turn Headlights on" and "off" (light), "Reread" (read, harmless). Such a row is drawn with Eat and Drink at the top of the menu. Nothing stops it; the file's header (line 42) names substring matching as the design, so this is a look call on row order, nothing breaks.
- Game check: one Lua line, no setup: `print(ZeD.ContextMenu.Registry.categorize("Treat Problem"), ZeD.ContextMenu.Registry.categorize("Turn Headlights on"))` prints USE USE.
- Fix: in the English pass only (336-342 and englishCategory 255), take a match only at a word start: `local at = string.find(lower, pair[1], 1, true); if at and (at == 1 or not string.find(string.sub(lower, at - 1, at - 1), "%a")) then ...`. Leave the localized pass as it is. QA looks at the grouping after.

### c05-B2 A right-click on the band or header can pin a recipe row that is scrolled out of view
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5109-5124 (CC.onRightClick), against the hidden test in CC.onClick at
  4959-4966; row zones stamped for every row at 3135-3151; ZeD_WorldWindow.lua:5238-5250 hands every right-click on.
  main: CraftingCore.lua:4821-4836, the same.
- Case: Craft tab, a list longer than its view, scrolled to the top. Rows go on under the band at 24 px each with
  x from the list's left and w = contentW - 18. A right-click on the Sort box (band, x from 8 px, inside a row's x) is
  inside the hidden row under it: CC.togglePin pins it, writes the game's favourite flag and saves the pins. No guard:
  no _listGeo test, no test for an open list (a right-click on an open Category list's row pins the row under it too).
- Game check: one run. Craft tab, Show: All, right-click the Sort box. A Pinned group appears (or loses a row) and
  the list re-sorts.
- Fix: in CC.onRightClick, `if anyOpen(state) then return false end` first, and skip a recipeRow when
  `lg and (y < lg.viewY or y >= lg.viewY + lg.viewH)` with `local lg = state._listGeo`, as onClick does.

### c05-B5 Controller cannot reach alternatives below the fold
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:3387 and 3444 (zones only for rows in view), 5533-5556 (their stops,
  onFocus empty). altScroll is read at 3783, set to 0 at 2229 and moved by the wheel at 5165, nowhere else in the tree;
  no stop of the Craft tab carries a scrollView, so the controller's own scroll (FocusManager's pad scroll) never applies.
  main: 3154, 3211, 5237-5239.
- Case: a slot with more alternatives than the list pane holds. The controller walks down to the row cut by the foot
  and the next Down leaves the list for the band; the rows under it never get a zone, so never a stop. Rare in play:
  owned types come first, and the search narrows the list.
- Game check: one run. A short window, a recipe with a slot of 30 or more item types, controller on the alternatives,
  hold Down.
- Fix: have renderAltList stamp `state._altGeo = { y = y, h = h, total = totalH, off = scrollOff }`, give the altPick
  and altItem stops an onFocus that scrolls altScroll so the landed row and one row beyond it are in view (CC.cardFollow's
  sum with _altGeo and a margin of one row: the next row then has a zone), and key the window's rebuild on _altGeo.off
  in place of altScroll.scrollPos (the same early-key fault as B1).

### c05-B6 Journal recipe card: the "How to learn" block is counted shorter than it is drawn
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:4082 (learnH), the draw at 4279-4319, the sum at 4127. main: 3834, 4054.
- Case: Journal, a recipe not learned that a magazine teaches (entry.needLearn), one skill. Counted: 24 + 24 + 8 = 56.
  Drawn: head 20 + skill 24 + hint 24 + 4 = 72. The two section heads are counted 24 and drawn 20, which gives 8 back
  (4 when the Outputs head is hidden), so the card's total is 8 to 12 short. Where the card is taller than its view the
  last row's foot is cut by that much and cannot be scrolled to; where it fits with room to spare nothing shows.
- Game check: one run, fiddly: the Journal's Recipes page, an unlearned magazine recipe with many inputs, the
  Character window short enough that the card scrolls; scroll to the end and look at the last row.
- Fix: `learnH = T.px(20) + #(rd.skills or {}) * ROW_H + (entry.needLearn and ROW_H or 0) + T.px(4)`. Not the reader's
  `catHdrH`: that local is declared at 4273, after this line; at 4082 it would read as a nil global and throw in the draw.

### c06-B3 The Equip tab's scroll-follow fights the wheel and counts every stop as one row high
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/EquipmentTab.lua:1990-2005 (render). main: 1950-1965, the same code.
- Case: part 1 traced. With `win._gpFocusedEquipSlot = "BOT"` (the pad's focus on the Shoes row) and the tab scrolling, a wheel turn moves scrollPos. On the next frame the map still holds last frame's y, so both tests fail and the row is stamped at its new place; on the frame after, `logicalY < oldOff` (or the lower test) is true and `setScrollPos` brings the row back. So the view can only move as far as the focused row stays in it. There is no "focus changed" gate (Health has one at HealthTab.lua:2705, Skills at SkillsTab.lua:1371) and no check of the input mode. The field is cleared only by a tab switch (ZeD_CharacterWindow.lua:3655), a card opening or closing and the back button.
- Who meets it: a player who used the controller on the tab and then turns the mouse wheel or drags the scrollbar. I looked for a way a mouse-only player gets a row focus (the return from a card sets it at ZeD_CharacterWindow.lua:2804) and found the stops are not built while the mouse is in use (Focus.stopsMayWait, FocusManager.lua:2809; ZeD_CharacterWindow.lua:7304-7310), and the first seed is the heading's stop, which the follow skips. So the reader's "mouse-only is not touched" holds. That keeps it at C.
- Part 2 holds too: the follow adds T.rowH for every stop (:2001-2002) while a belt row is `_beltRowH()` high (two lines, :1311-1314) and the doll's boxes stamp only a y (EquipDoll.lua:768, 817, 830, 855). A focused belt row at the lower edge is brought in one list row high. Cosmetic.
- Game check: one run with a controller, or by Lua: wear shoes, size the window so the Equip list scrolls, `ZeD.EquipmentTab.setFocus(win, "BOT")`, then turn the wheel up until the Shoes row should leave the view: the list jumps back so the row stays.
- Fix: `local foc = win._gpFocusedEquipSlot; if needsScroll and foc and foc ~= "__disclosure" and foc ~= win._lastPinnedEquipFoc then` and set `win._lastPinnedEquipFoc = foc` only once `focAbsY` was found (the map is a frame late); clear it in `_clearGpFocusState`. For part 2 stamp a height beside the y (`win._equipSlotHMap[fid] = rowH`) and use `(hMap[foc] or T.rowH)`.

### c06-S1 A press in the pinned heading can land on a row scrolled under it
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:6014-6076 (drawer.onMouseDown, the Equip branch: column dividers, group zones, belt zones, pressSlot, emptyAt); 42/media/lua/client/ZeD/EquipmentTab.lua:1594-1603 (slotZoneAt), :405-413 (emptyAt). main: the same routing; `_equipRowClip` exists there too (EquipmentTab.lua:1977-1978).
- Case: no test of y against the view in any of those loops, and rows scrolled out keep their zones (:2096-2106 stamp every row; the belt rows at :1437). With the list scrolled by a row or more, something always lies under the pinned heading. The heading's own zone ends at `headEnd` (:2184; TabFind.drawHead returns the field's or the count's left edge less 8u), TabFind.onClick takes only the clear box (TabFind.lua:769-783), EquipDoll.onClick only the two toggle squares. So a press on the "3 of 35" count, in the 8u gaps beside the field and the toggle, or in the strip above and below the field and the toggle falls through to: a column divider under the heading (starts a column drag), a group heading (folds it), a belt button (arms its verb), or a row (its card after 300 ms, a take off on a double press). A wrong result, not a speed matter, so graded as a bug: small target, harmless outcome.
- Game check: one run. Equip tab, List view, window short enough to scroll; scroll down two rows; click in the gap between the Find field and the List button (or just above the field). Look for: a group folding or, after a third of a second, a card for a row that is hidden under the heading.
- Fix: in the Equip branch of drawer.onMouseDown, before "List mode: column divider drag start": `local rc = win._equipRowClip; local inView = not rc or (y >= rc.y0 and y < rc.y1)`, then put `inView and` on the divider, group and belt blocks and wrap pressSlot and emptyAt in `if inView then ... end`. The disclosure test (the heading itself) stays outside the guard.

### c07-B1 Multiplayer: "bait used" on a fishing trip never counts
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/FishingLog.lua:525-537 (L.install, the PickupFish.start wrap, `info.used` at :533); counted at :461 (L.tripAdd); shown at FishingTab.lua:234-237
- Case: on a multiplayer client (a hosted game's host too) the game's `FishingRod:consumeLure` starts with `if isClient() then return end` (game shared/Fishing/FishingRod.lua:359-360). So right after `pickOrig(self)` the rod still has `fishing_Lure`, `info.used` is false, and `tr.baits` never gets a count. The server uses the bait up later (Bobber:destroy on the server, Bobber.lua:257-259, then removeLure sends `fishing / consumeLure`, FishingRod.lua:351-356) and the client clears the hook in client/ServerCommands.lua:46-55, after the wrap has returned. Nothing else in the mod writes `tr.baits`. Result: the trip's bait line (UI_ZeD_Fish_TripBait) never shows on a server. Nothing wrong is shown, a line is missing. Single player is right.
- Game check: not showable in one single-player run. In a hosted game: Fishing level 0, a worm on the hook, land fish until the hook is empty, open the Fishing tab: the trip block has no bait line (single player shows "1 of Worm").
- Fix: on a client leave `used` alone in the wrap and count from the server's word: in the wrap `if isClient() then L._pendBait = { p = p, bait = info.bait } end`; add `Events.OnServerCommand.Add(function(m, c, a) if m == "fishing" and c == "consumeLure" and L._pendBait then local pb = L._pendBait; L._pendBait = nil; if a and a.playerOnlineId == pb.p:getOnlineID() and pb.bait then local tr = L.tripTouch(L.data(pb.p), L.clock().wa); tr.baits[pb.bait] = (tr.baits[pb.bait] or 0) + 1 end end end)` (clear `_pendBait` at the next cast).

### c07-B2 The held-mouse pull on Reel in / Let out line fires on any held button passing over it
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/FishingTab.lua:991-999 (FT.drawBand); the override it feeds at FishingLog.lua:558-567 (isReel / isReleaseLine wraps)
- Case: the test is only "left or right button down, and the pointer inside the Reel in or Let out line rect". No record of where the press began, which button, or whether another window is on top (the tab's render runs whatever covers it). The game reads the mouse the same way while fishing (FishingRod.lua:211-231: left held reels, right held lets out), and the mouse pointer stays visible for a mouse player (the game hides it only for a pad, FishingStates.lua:103-105). Traced: line in the water, state "wait", the band shows Reel in. Hold the right button (the game's let out) with the pointer on Reel in: each frame `Log.pull("reel", 250)`, so `isReleaseLine` answers false and `isReel` true, and the line comes in. Same in a fight with the left button held and the pointer over Let out line: the line goes out. A press that starts on the button with the left button still works as meant.
- Game check: one run. Rod with bait at water, World window on the Fishing tab, cast. With the line out hold the right mouse button with the pointer on the tab's Reel in key: the line reels in (the game alone lets it out). Or in a fight hold left in the world and slide onto Let out line: tension drops, line goes out.
- Fix: remember the press: in FT.press for "reel" / "release" set `st.mouseHold = id`; in drawBand replace the block with `if st.mouseHold then local on = false; if isMouseButtonDown(0) then for _, r in ipairs(st.band) do if r.b.id == st.mouseHold and mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h then on = true end end end; if on then Log.pull(st.mouseHold, 250) else st.mouseHold = nil end end`. No `isMouseButtonDown(1)`.

### c07-B3 Split view (the opt-in test switch): four places in this lot still work for the first player only
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/FurnitureTab.lua:310-318 (watch, `local pn = 0`) and :757-764 (FT.render, `local pn = 0`); FlyerMap.lua:73-93 (one `_lastCheck`, `p:getPlayerNum() == 0`); FishingLog.lua:470-482 (one `_pullRec`) with :558-567; FishingWall.lua:339 (`win._playerObj or getPlayer()`)
- Case: the reading is right in all four places, but reach is nil today: `ZeD.splitWindows` is false (Atoms.lua:2066) and only an empty `ZeD_splitview_on.txt` in Zomboid/Lua turns it on (Atoms.lua:2071-2078; same gate in main at Atoms.lua:2019-2030). With it on: a second player's Furniture tab render sets `FT.state.active` and starts player 1's cursor, watch() sees player 1's tab not showing and ends it, and so on each tick. The flyer map is drawn only on ZeD's map, which the other players only have with split view on, so the `== 0` test costs nothing before then. One part is reachable without split view, though very rare: the pull record is one for all rods, so in plain split screen while player 1 holds the tab's Reel in or Let out line, player 2's rod (pad, the game's own windows) gets the same answer from the wrapped isReel / isReleaseLine.
- Game check: not showable in a normal run (needs the test file and a second local player on a pad).
- Fix: as the reader wrote, as a to-do on the split view plan and not a 1.2 fix: furniture tab `visible = function(win) return (win.playerNum or 0) == 0 end`; FlyerMap `_lastCheck` per player number and no `== 0`; `_pullRec` keyed by player number, the wraps reading `self.player:getPlayerNum()`; FishingWall `getSpecificPlayer(win.playerNum or 0)`. The pull record alone is worth doing now (three lines).

### c07-B4 Recent finds stay for the next character
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ForagingTab.lua:439 (`_findQueues = {}`), :1254 (read by player number), :1481-1485 (filled); cleared only by dropFind :1429-1435 and dropTaken :1438-1449
- Case: the queue is keyed by player number and nothing empties it for a new character (the only four uses are the lines above; no OnCreatePlayer or OnPlayerDeath in the file). On death the game's `ISSearchManager.destroyUI` runs `manager:reset()` (ISSearchManager.lua:1402-1410, :234-243), whose removeIcon (:312-319) fires no `onUpdateIcon`, so dropFind is never called. The new character in the same session is player number 0 again and the Forage tab lists the dead one's finds with the stored distance and bearing (drawn from `find.dist` / `find.bearing` at :1177, never worked out again). The rows go only when the zone refills, 20 newer finds push them out, or (ground piles) the items are gone. Lua is loaded again on a return to the main menu, so only death and a new character in one session shows it.
- Game check: one run. Search mode, spot one find (a row shows under Recent finds), kill the character, make a new one, open the Forage tab: the row is still there.
- Fix: `Events.OnCreatePlayer.Add(function(pn) ZeD.ForagingTab._findQueues[pn] = nil end)` (the game's event passes the player number first, as ISSearchManager.createUI reads it).

### c07-B5 The face pop-out's controller prompt is tied to A, the game's follows the Interact binding
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/FacePop.lua:372-398 (FP.padPrompt; `bp.aPrompt ~= nil` at :375, `bp:setAPrompt` at :392)
- Case: the game puts every interact prompt on the Interact binding's button (`setButtonBindingPrompt(CharacterJoypadButtonBinding.Interact, ...)`, ISButtonPrompt.lua:1171-1195) and the binding can be moved (`setBinding(JoypadButton)` on the enum, the game's bindings editor CharacterJoypadBindingUIRow.lua). ZeD's own Appliances.lua:255 already uses the binding form; FacePop alone names A. With Interact on X: facing a stove the game's Turn on sits on X, `aPrompt` is still nil, so ZeD puts the stove's name on A as well, and A opens the face while every other interact is on X. Default bindings are right, so few players meet it.
- Game check: one run with a pad. Lua: `CharacterJoypadButtonBinding.Interact:setBinding(JoypadButton.X)`, face a light switch (prompt on X), then a generator or washer: its name shows on A. Put the binding back after.
- Fix: `bp:setButtonBindingPrompt(CharacterJoypadButtonBinding.Interact, label, P0.zedFacePop, o)` at :392. The builder should check ZeD_HintStrip still finds `zedFacePop` when it lands on another button's func.

### c08-B3 A filter cleared in one place comes back: it is written on to every container shown beside a filtered one, and Clear only wipes the ones on screen
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/InventoryFilter.lua:198-226 (sync; the `save(S)` at :223), :128-136 (save writes only S.keys[1..nKeys]), :176-180 (clear). Caller InventoryRenderer.lua:1553-1562 (keys = every column in side by side view; one key in single view). main: the same file, caller :1557.
- Case: traced with a plain store: sync {a, b}; setQuery "nail" (a, b saved); sync {b, c}: b's filter is taken and written to c; sync {c, d}: c's is taken and written to d; clear (c and d wiped); sync {b}: S.q is "nail" again, the bar opens, and a and b still hold it. So the spread and the return after Clear happen as the reader says. What may make it "not a bug": the file's header (:15-19) and sync's own comment (:194-197) say the filter is written to every container the window is narrowing and that a filtered crate opens filtered again, so the write at :223 is the documented design; the fault is its side effect (a container never filtered by the player carries the filter on). Single view does not spread (a lone key with nothing saved empties). The data growth is one short string per carried container, small. The director should say whether a container merely shown beside a filtered one should keep the filter before the builder changes it.
- Game check: one run, no world needed: `local IF = ZeD.InvFilter; local S = IF.of({}); S.store = {}; IF.sync(S, {"a","b"}, 2); IF.setQuery(S, "nail"); IF.sync(S, {"b","c"}, 2); IF.sync(S, {"c","d"}, 2); IF.clear(S); IF.sync(S, {"b"}, 1); print(S.q, S.store.a, S.store.b)` prints nail three times. In play: World window side by side, filter two crates, walk along a row of crates so one stays in view each time, Clear at the end, walk back.
- Fix: drop the `save(S)` at :223 (it only does work in the `saved` branch; every edit and Clear already saves through changed()). A filtered crate still opens filtered; the ones beside it keep no copy.

### c08-B4 Pad place mode: after the layout is remade the ghost keeps its old yes or no
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/GridLayout.lua:1111-1118 (GL.draw: `S.L = L`, padAsk only when `S.geo and S.geo.cell ~= L.cell`), padAsk :889-900 (the only place that clamps S.x / S.y and calls canPlace), padRelease :967-992 (drops on S.ok as it stands).
- Case: X held on a cell, ghost green on a free square. A move queued earlier finishes and lands a thing on that square: the model rebuilds, attach makes a new L, draw swaps S.L but S.ok stays true from the old layout until the next D-pad press or A. Letting go calls provider.drop on the taken square. Nothing in draw, followPad or padRelease asks again. The layout is remade on a change and on the model's time beat, which is 3 s now (InventoryRenderer.lua:2509 MODEL_REFRESH_MS = 3000), not once a second as the reader and the comment at :1112 say; with nothing changed the old answer is still right, so the stale case needs the container to change while X is held. Rare; pad and provider only.
- Game check: not showable in one run without Multi-Slot and a timed move; a stub provider whose canPlace reads a flag shows it: start place mode, flip the flag, call `ZeD.GridLayout.dirty(inv)`, wait a frame: `ZeD.GridLayout._pad[0].ok` keeps its old value.
- Fix: `if S.L ~= L then S.L = L; padAsk(S) end` (padAsk is already called from draw in the size case, and unregister ends place mode, so _prov is there).

### c09-B3 Side-by-side columns: a click in any column but the last hands that column's picks table to the last column
  CONFIRMED  grade C  lines: both
- Where: InventoryRenderer.lua:4333-4336 (main 4051-4052); ZeD_CharacterWindow.lua:7680-7684 and 7772,
  ZeD_WorldWindow.lua:6601-6604 and 6695.
- Case: bag column (1) and main (2, last), each with its own table B and M. Ctrl-click three rows in main: M has
  three. Click a row in the bag: sel is B, B is cleared and gets the row, then `self._selectedItems = sel` (7682).
  Next frame `lastCs.selectedItems = self._selectedItems` makes main's table B; M and its three picks are dropped.
  The other way round (three in the bag, then a click in main) the panel's table is M, the last column's own, and
  the bag keeps its three. After that the two columns share B: a plain click in either clears both (7671 clears in
  place). Nothing between the click and the save-back puts the panel's table back (every writer of
  `_selectedItems` checked). No wrong move comes of it: handleDrop skips a row whose container is not the drag's
  source (4863-4866), so the shared table only miscounts the drag chip and the "No room" weight.
  The sharing is also what opens the card today: updateDrawer reads only the panel's table
  (ZeD_CharacterWindow.lua:6376) and runs on the release, frames after the press, so a fix must leave the panel
  pointing at the clicked column's table.
- Game check: one run. Bag beside main. Ctrl-click three rows in main, then click one row in the bag: main's three
  marks go out. Repeat mirrored: the bag's three stay. By Lua after the click:
  `c._colStates[1].selectedItems == c._colStates[2].selectedItems` is true.
- Fix: keep the panel's pointer, stop replacing the last column's table. In the save-back:
  `local held, heldLast; for i = 1, #colStates - 1 do if colStates[i].selectedItems == self._selectedItems then held, heldLast = self._selectedItems, self._lastClickedItem; break end end`
  `if not held then lastCs.selectedItems, lastCs.lastClickedItem = self._selectedItems, self._lastClickedItem end`
  and after the columns have drawn: `if held then self._selectedItems, self._lastClickedItem = held, heldLast end`.
  The card then reads what it reads now. This needs B4's change in gather with it (the panel's table is then
  another column's on purpose). A card retest on a left column's row belongs with it.

### c10-B4 The Defense facts fold on a clothing card needs two clicks and is forgotten on the next item
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ItemCard.lua:1230-1249 (_loadFoldStates), :1251-1258 (_toggleFold), 42/media/lua/client/ZeD/ItemCardOrganism.lua:1184-1186. main: same functions, ItemCardOrganism.lua:1176.
- Case: card 220 wide (compact), any garment: DefenseFacts has hasDisclosure true (ItemFactsPanel.lua:105), so the "facts_defense" header draws. _loadFoldStates builds a table with four keys, none of them facts_defense, so the state is nil and draws open (`~= false`). First click: `not nil` is true, still open. Second click folds. setItem (:945) reloads the table, so the next garment is open again and the saved ZeD_fold_facts_defense is never read. No other writer of that key (grep: only Overrides/Garment.lua:80-82 writes the two zone keys).
- Game check: open a shirt's card, click the Defense facts header once (nothing), again (folds); click another garment: open again.
- Fix: add `facts_defense = foldDefault("facts_defense", true),` to the table in _loadFoldStates.

### c10-B6 ItemTipRows: the "already swapped" branch of slotsOn turns the recorder into endless recursion
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ItemTipRows.lua:229-237 (slotsOn), with drawSlot :249-256. The file is not on main.
- Case: the branch is wrong as written: `s.orig = s.idx[s.name]` runs before the test, so when the recorder is already in the class table the slot is marked lost with orig pointing at itself, and it stays installed. The next call of that method by anything other than the probe runs `s.orig(o, ...)`, which is itself, until the stack runs out, on every UIElement and ObjectTooltip draw. What I could not make happen with ZeD and the game alone: R._read is not re-entered (ZeD's own tooltip render, Overrides/Tooltip.lua:308-339, asks for no facts), slotsOff always runs (the pcall at :377), and Kahlua's pcall catches Throwable (javap, KahluaThread.pcall), so the reader's "a Java Error passes through pcall" trigger does not hold. It needs another mod that calls back into a card's facts from its tooltip code, or that saves one of these methods during a reading and puts it back later.
- Game check: not showable in one run with ZeD alone. Forced: wrap ISToolTipInv.render once so it calls `ZeD.ItemTipRows._read(item, player)` from inside a reading, then open any card (the interface then errors on every draw; throwaway session only).
- Fix: `local cur = s.idx[s.name]; if cur == s.fn then s.lost = true else s.orig = cur; s.idx[s.name] = s.fn end`. A guard at the top of R._read (`if A then return false, nil, nil end`) closes the re-entry case too.

### c10-B7 A facts factory that throws takes the card down every frame
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ItemFactsPanel.lua:657-670 (M.factsFor, the bare call at :661). main: ItemFactsPanel.lua:588.
- Case: buildModel (ItemCardOrganism.lua:788) calls factsFor from the card's render with no pcall on the way (render :1791-1800, renderBody, _cardModel). M.register (:783) is a documented add-on entry (docs/ADDON_API.md:208) and puts the add-on's factory into the same list. One that throws on some item throws inside render every frame that card shows. Sources (:746) and food views (:202) are in pcall; factories are not. No shipped file registers a factory (grep over v12/42), so today it needs an add-on.
- Game check: `ZeD.ItemFactsPanel.register("x", function() error("boom") end, 1)`, then open any item's card: the card stops drawing and the error count climbs each frame.
- Fix: `local ok, p = pcall(entry.factory, item, playerNum); if not ok then if ZeD.logOnce then ZeD.logOnce("facts " .. tostring(entry.key), p) end; p = nil end; panel = p`.

### c10-B8 Split screen: a pot or bottle's wear rows use player 1's Maintenance
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ItemFactsPanel.lua:493 and :535 (M.LiquidFacts), with :407 and :414-440 (wearRows).
- Case: factsFor passes (item, playerNum), LiquidFacts declares (item) only and calls `M.CombatFacts(item)`, so CombatFacts :407 reads getSpecificPlayer(0). Player 2's card of a saucepan with water shows "wear per hit: 1 in (chance + player 1's maintenance bonus)". On main CombatFacts takes no player and has no wear rows (main ItemFactsPanel.lua:299), so the fault is new on 1.2.
- Game check: not showable in one run (needs a second local player whose Maintenance differs from player 1's).
- Fix: `function M.LiquidFacts(item, playerNum)` and `M.CombatFacts(item, playerNum)` at :535.

### c10-B9 The one-press "remove patch" fallback queues the action without bringing the needle or garment over
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ItemCard.lua:929-936 (_onZonePress, the fallback under :905-911) and :2261-2267 (dispatchZoneAction, which has no live caller). main: ItemCard.lua:935 and :2266.
- Case: reached only when ZeD.Garment.tailorMenu is missing or throws (:905-910). The needle comes from getFirstTagRecurse (may be in a bag) and ISRemovePatch is queued bare. ISRemovePatch:isValid (single player branch) needs `getInventory():contains(clothing)` and `contains(needle)`, the main inventory only; vanilla removePatch (ISInventoryPaneContextMenu.lua:1602) transfers both first. So with the needle or the garment in a bag the press does nothing.
- Game check: forced only: `ZeD.Garment.tailorMenu = nil`, a patched shirt worn, the needle in the backpack, press the patched part's dock: nothing happens.
- Fix: `ISInventoryPaneContextMenu.removePatch(player, item, part, needle)` at :935 (and at :2266 if dispatchZoneAction stays).

### c11-B3 The Survey map prints Knox County's towns, lakes, grid and zone edge on any world
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MapsSurvey.lua:605-623 (drawMap), :200-223 (lakes, from restyle :194),
  MapsSurveyData.lua:11 (bounds 0, 0, 19800, 15900). MapsSurvey.lua and MapsSurveyData.lua are the same files on main.
- Case: a world whose map list has no "Muldraugh, KY". drawMap's only tests are the style and the paper item
  (:606); drawZone, drawGrid, drawTowns and the rest take ZeD.MapsSurveyData as it is, and M.lakes lays the 59 lake
  pictures at Kentucky's squares. A grep of v12/42 for "Muldraugh" finds the world test only in ZeD_InMemoriam.lua:402-403
  (for the town name), none in MapsSurvey.lua or MapsTab.lua. Every world the base game offers holds Muldraugh, KY
  (the six challenges set world = "Muldraugh, KY"; only the tutorial does not), so this needs a stand-alone map mod.
  A map mod that adds ground beside Knox County gets the zone band along Knox County's old edge, between the two.
- Game check: not showable in one run of the base game (needs a stand-alone Build 42 map mod).
- Fix: in M.drawMap and M.lakes, return early from the data parts when
  `not string.find(tostring(getWorld():getMap()), "Muldraugh, KY", 1, true)` (asked once per map panel and kept on
  mp); the colors, the scale bar and the north arrow stay.

### c11-B4 Journal > Recipes rows are reused by position, and nothing re-sorts when the character learns something
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/JournalTab.lua:852-907 (rows by position, `recipes[idx]`), :907 (the trim);
  RecipeIndex.lua:110-158 (visible changes when the known count, a perk level or See Not Known Recipes changes);
  CraftingCore.lua:2207-2211 and :4595 (the list is filtered again only on filterDirty).
- Case 1 (stale list, default sandbox): Show: Known, page open, the character finishes a recipe magazine. Within
  500 ms gatherRecipeData sets rd.learned = true on that row, but nothing sets state.filterDirty (its only setters
  on this path are the search box, a page change, the band's picks and a card closing), so the recipe stays off the
  list until one of those happens. Under Show: All it keeps its "locked" place in the craftable sort.
- Case 2 (shifted rows): See Not Known Recipes off, same action. The visible set grows by one at alphabetical place
  k, so row tables k..n now hold entries one place earlier in the alphabet and the last entry gets a new table that
  the kept filtered list does not hold: the new recipe shows, possibly in the wrong status group, and the last
  recipe of the alphabet is missing until the next filter change. A row that was once the open card keeps that
  card's ingredients and missingCount under its new recipe until it is opened.
  One detail of the reader's does not hold: the read-only list has one section ("All Recipes",
  CraftingCore.lua:2940-2955), so there are no category heads for rows to sit under; the Category select filters
  correctly after the next refilter.
- Game check: one run. Default sandbox, Journal > Recipes, Show: Known; in Lua teach the character a recipe that
  must be learned (`getPlayer():learnRecipe(name)`); it does not join the list until Show or Sort is changed.
- Fix: smallest: in gatherRecipeData, when `rd.entry ~= entry` clear `rd.ingredients, rd.skills, rd.missingCount`,
  and when the row count or any row's entry, learned or hasSkill changed in this refresh set
  `getJRecipeState(win).filterDirty = true` (getJRecipeState is declared after gatherRecipeData: set
  `win._jrecipeState.filterDirty` when the state exists). Keying the rows by entry (CC.rowsBegin / CC.refreshRow) is
  the cleaner form and gives B1 its carry.

### c11-B6 The kill rows can add up to less than the total, though the header says they always add up
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/KillTracker.lua:27-30 (the claim), :362-405 (the weapon test, the car test, the
  "not ours" end); KillFold.lua:40-66 (ownView shows the rows with no make-up line; on main the Journal's rows do the same).
- Case: the total is getZombieKills plus fire (:220-225). A death the game has counted that passes neither test
  ends at :405, which tallies nothing, and nothing later brings the rows back to the count (the rebuild runs once,
  kd.v). The reader's two examples are weak: a car hit sets the zombie's target to the driver before the damage
  (IsoZombie.onHitByVehicleDriver calls setTarget(attackedBy), run from onHitByVehicle before
  onHitByVehicleApplyDamage), and a weapon kill's OnZombieDead comes inside the same Hit (Kill calls onKilled at
  once), far inside 20 s. The case that does look real is the car test's state: onHitByVehicleApplyDamage adds the
  kill and calls Kill in the same call as the impact, so OnZombieDead arrives while the zombie's action state is
  still the one it had before the hit (walktoward, lunge, idle) or one of 42.23's own car states
  (media/actiongroups/zombie has vehicleCollision, vehicleCollision-onground and others beside onground); the test at
  :385 asks for exactly "onground". A standing zombie killed outright by the impact (damage is up to 10 at speed,
  calculateDamageFromVehicleImpact) would then raise the total and no row. The sims only feed a stand-in zombie
  with state "onground" (ZeDUI/tools/qa/kills_sim.lua:274, 305, 469); no tool checks a real car kill.
  Not checked: what getActionStateName returns at that moment in the running game. If the one-run check below shows
  car impact kills falling through, this is grade B (the Vehicle row under-counts as a rule), and the fix belongs in
  the car test, not only in the view.
- Game check: one run. Note `ZeD.KillTracker.total(p)` and the sum of `ZeD.KillTracker.data(p)`'s fire, vehicle,
  explosion and weapon rows; drive into five standing zombies at speed; compare again. Rows short of the total, with
  vehicle unchanged, shows it.
- Fix: first the check above. If car kills fall through: at :385 accept a death whose attacker is a local player in
  a car (`local a = zombie:getAttackedBy(); local v = a and a:getVehicle()` with `v:getDriver()` local) instead of
  the state name. In any case, at read time (KillFold.ownView and main's rows) show
  `math.max(0, total - fire - vehicle - explosion - sum of weapon rows)` inside Other, storing nothing, so the rows
  always add up as the header says.

### c12-B2 On a controller the side list never scrolls to the row that has the focus
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MapsTabExt.lua:877-902 (every row a stop, no onFocus), :646-648 (the only place the
  scroll is set besides the wheel at :816 and the scrollbar at :577). No other writer of `_mapSideScroll` in 42/ and
  nothing in Input/FocusManager.lua scrolls for an element (its only per-element call is el.onFocus, lines 1133 and 1784,
  which these stops do not set).
- Case: controller, the same 30 row list. D-pad down from row 8 to row 9: the focus moves (the zone exists), ZeD.Focus.mark
  draws at cy past the list's foot inside the stencil, so nothing shows; `win._mapSideScroll` stays 0. A activates the
  unseen row, X asks to delete it. Graded C because it needs a controller, one of three mods and more rows than fit; for
  a controller player on a busy server it is a plain B.
- Game check: one run with the QA extension from B1 and a pad: step down past the last row in view, the mark is gone;
  `print(ZeD_WorldWindow.getWindow(0)._mapSideScroll)` stays 0.
- Fix: in E.drawSide after measureSide and before the clamp at :647, when focId changed since the last frame and names a
  row, bring that row into the pane:
  ```lua
  if focId ~= win._mapSideFocAt then
      win._mapSideFocAt = focId
      local top = 0
      for _, s in ipairs(secs) do
          top = top + T.px(SECTION_H)
          if s.rows and #s.rows > 0 then
              for _, r in ipairs(s.rows) do
                  if focId == "map:side:" .. tostring(s.key) .. ":" .. tostring(r.key) then
                      local sc = win._mapSideScroll or 0
                      if top < sc then sc = top elseif top + r._h > sc + listH then sc = top + r._h - listH end
                      win._mapSideScroll = sc
                  end
                  top = top + r._h
              end
          else top = top + (s._emptyH or 0) end
      end
  end
  ```
  (Only on a change of focus, so the wheel is not fought.)

### c12-B3 With a pen and a pencil the first mark is still made in pencil (the MP33 fix does not take)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:4281 (`win._mapActiveColor = 1`, in toggle, which builds the window
  new on every open; main :4238), read at 42/media/lua/client/ZeD/MapsTab.lua:195-196 and :205.
- Case: a character with Base.Pen and Base.Pencil opens the World window, Maps, picks the house mark, clicks the map.
  _enforceInk (224-233) runs _inkColor: c = 1, ink.pen[1] is true, returns 1. The mark is in the pencil's ink and the
  pencil swatch shows as in use. The game's order loop (197-199) never runs while a pencil is carried. The only writers
  of the field are that start value, MapsTab.lua:198 and :275. QA's own MP33 step sets the field to nil by hand first
  (ZeDUI/tools/qa/mz_tab.lua:2749), which is why the check passes. The game does start on the pen
  (ISWorldMapSymbols.lua:1116-1122 order, :1345-1348 first enabled).
- Game check: one run. Add Base.Pen and Base.Pencil, open World > Maps, look at the ink swatches before picking one:
  the pencil is marked; `print(ZeD_WorldWindow.getWindow(0)._mapActiveColor)` gives 1 (2 is the pen). Place a mark: pencil gray.
- Fix: `win._mapActiveColor = nil` at ZeD_WorldWindow.lua:4281. _inkColor and _inkShown take nil, and _enforceInk
  then sets it to the pen on the first frame. (ZeD_CharacterWindow.lua:4963 is a leftover: see Dead code claims.)

### c12-B5 An extension's hold on the mouse outlives a release the map never heard (Draw On The Map keeps drawing)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:1075-1082 (the missed release branch clears dragging and dragMoved, not
  `_extCapture`), :1033-1035 (onMouseMove asks Ext.mouseMove first, no button test);
  42/media/lua/client/ZeD/MapsTabExt.lua:830-831 (the capture is served with no button test, unlike the slider at :826).
- Case: Draw On The Map's Draw tool armed. Press on the map: MapsTab.lua:1015-1016 sets `_extCapture` and a stroke
  (DRAW_ON_MAP.lua:269-274). Drag onto another window that lies over the World window and let go there. The game stops
  handing out a release at the first window that takes it (UIManager.updateMouseButtons, bytecode 232-370: the loop
  ends once consumed), so the World window and its map hear neither onMouseUp nor onMouseUpOutside. The next move
  outside the map runs the :1076 branch: dragging false, capture kept. Pointer back over the map: onMouseMove,
  E.mouseMove, X.mouseMove, drawTo (DRAW_ON_MAP.lua:283-287) with no button held; ink follows the pointer until the
  next press and release. Rare (it needs the release to land on a window above), and the marks it leaves are saved.
- Game check: needs the Draw On The Map mod. With Draw armed, in the Lua console:
  `local mp = ZeD_WorldWindow.getWindow(0)._worldMapPanel; mp:onMouseDown(100, 100); mp:onMouseMoveOutside(0, 0); print(mp.dragging, mp._extCapture ~= nil)`
  with no button held prints `false true`; then move the pointer over the map: a line is drawn.
- Fix: in E.mouseMove, before the call at :831: `if not isMouseButtonDown(0) then E.mouseUp(mp, win); return true end`,
  and in the :1076 branch add `if self._parentWin then Ext.mouseUp(self, self._parentWin) end`. E.mouseMove is only
  reached from the mouse (the controller goes through padTick), so the test is safe.

### c12-B6 Split view: the map's menus belong to the first player
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:867 (`ISContextMenu.get(0, absX, absY)`; main :854), :972
  (`local pn = mp.playerNum or 0`; main :958). ZeD_WorldMap:new (393-405) does not set playerNum; the only writers are
  MapsTab.lua:827 (the game's Sharing panel fallback) and ModSupport/LootTrackerB42.lua:96.
- Case: split view on (Atoms.lua:2066-2079: off unless the file ZeD_splitview_on.txt is in Zomboid/Lua, so no player
  meets it today: hence C). The second player, X on their own mark: gpContextMenuAtCursor (2586-2602) opens the first
  player's menu object (ISContextMenu.lua:1166-1196: context.player = 0, the pointer forced on). In debug or as admin, X
  on empty ground: pn = 0 at :972, the menu is player 0's and Teleport here runs getSpecificPlayer(0):teleportTo (995-1000):
  the first player is moved. The comment at :971 says the opposite. adminPn (940) already falls back to the map's player.
  This becomes a B the day split view ships.
- Game check: not showable in one run without a second local player and the split view file. The cause shows in one
  line: `print(ZeD_WorldWindow.getWindow(0)._worldMapPanel.playerNum)` gives nil.
- Fix: in ZeD_WorldMap:new `o.playerNum = playerObj and playerObj:getPlayerNum() or 0`; at :867 use
  `ISContextMenu.get(mp.playerNum or 0, absX, absY)`. :972 is then right as written. (LootTrackerB42.lua:94 keeps working:
  it only fills a nil.)

### c12-B7 An empty note box previews nothing but places a note
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:1316 and :1363 (main :1301, :1348) against :779-783 and :1190.
- Case: note tool up, the box emptied. getText() is "", which is true in Lua, so previewText is "" and _previewMark
  skips it (:1190): nothing at the pointer. Click: `if t and t ~= "" then noteText = t end` leaves the default, and a
  note reading "Note" (UI.json:1810) is written. Nothing between the two.
- Game check: one run. Pencil in the inventory, World > Maps, pick the note tool, clear the box, move over the map (no
  preview), click: a "Note" appears.
- Fix: one helper used in all three places:
  `local function _noteWords(win) local t = win._mapTextEntry and win._mapTextEntry:getText(); if t and t ~= "" then return t end; return ZeD.tr("UI_ZeD_Map_NoteDefault") end`

### c13-B2 Split screen: one player's World window ends the other player's look at a car
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MechanicsTab.lua:321-328 (MT.refresh), :212-221 (MT.endLooks); INSP and PIN are file-level (:80, :84); the owner is stored at :3151. main: :312-315 and :207.
- Case: the code is as the reader says: refresh and endLooks measure and end every look against the window's own player, not e.chr. But the reader's case (player 2 has a ZeD World window) needs split view on, and that is off for every player: ZeD.windowsFor (Atoms.lua:2149-2152) answers false for players 2 to 4 unless ZeD.splitWindows, which only the test file ZeD_splitview_on.txt in Zomboid/Lua sets (Atoms.lua:2066-2079), and ZeD_WorldWindow.open returns at once for them (ZeD_WorldWindow.lua:6897). With split view off a smaller version remains: player 2's Inspect still writes INSP at :3151 before the window test fails and the game's own window opens (Overrides/VehicleMechanics.lua:27-33), so player 1's World window, more than six tiles away, ends that entry at its next side scan and switches the car's mechanic flag and physics off under player 2's open game window; within six tiles player 1's tab shows that car as inspected without a look. Small today; it becomes the reader's full case the day split view ships.
- Game check: not showable in one run (needs a second local player on a pad, and the split view test file for the full case).
- Fix: in MT.refresh and MT.endLooks act only on entries with `e.chr == nil or e.chr == chr` (MT.reachCheck already watches each look's own walk-away), and in MT.openFromAction move the `INSP[vid] = ...` and setMechOpen lines below the `if not win then return false end` test so a player with the game's own window leaves no entry. Give PIN an owner with the split view work.

### c13-B3 The towing key on a car's summary is clipped by a rect left over from a trailer page (or by none)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MechTrailer.lua:673-677 (TR.drawTowRow); s.bodyClip is written only at MechanicsTab.lua:2137 and :2262, both under `if trailer` (an animal trailer). main: MechTrailer.lua:673, MechanicsTab.lua:2089 and :2214.
- Case: traced case 2. A pickup tows a livestock trailer. The player inspects the trailer, and on its page clicks a part's row: each frame renderList sets s.bodyClip to the list column's rect (:2137) and renderCardBody runs in place of renderDiagram, so :2262 does not. The player clicks the pickup's tab (MT.vehicleTabFn :1305 clears s.card, not s.bodyClip). On the pickup's page nothing sets s.bodyClip, so drawTowRow stamps the key in the right pane with the trailer's list rect as its clip. MT.onClick (:2944) needs `hit(z.clip, x, y)`, which is false for any point in the right pane, so the press falls through and does nothing; A.mouseIn with the same clip never lights the key. It stays so until an animal trailer's page is drawn again with no card open. Case 1 (no animal trailer page drawn yet in this window: clip nil) only means the key is not clipped when the summary scrolls. The trailer's own tab still switches, so the player has a way round.
- Game check: one run, a few steps. Spawn a pickup and Base.Trailer_Livestock, hitch them (the game's Attach), inspect the trailer, on its page click any part row so its card opens, click the pickup's tab, then click the triangle on the Towing row: nothing happens and it does not light under the pointer.
- Fix: MechTrailer.lua:673 `local clip = s.rightClip` (renderDiagram sets it every frame at MechanicsTab.lua:2252, before all three callers of the row), and add `pane = "right"` to the stamp's opts at :677 so the pad's scroll-follow moves the right column, not the list.

### c13-B4 Open window and Close window can never be pressed
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/MechanicsTab.lua:665-667 (verbsFor), :1023-1029 (needsCompute), :1126 (runVerb); main: :650, :987, :1090.
- Case: openWindow and closeWindow are added only while `chr:getVehicle()` is set (:665). needsCompute has no branch for them and then sets ok = false for anyone seated (:1024-1029), so pressVerb turns the press down at :2106-2107 ("needs"), and runVerb would refuse it again at :1126. Out of the car the verb is not in the list. So the button shows only grayed, with "Must exit vehicle.", and can never run. The graying from a seat is the director's call (M6, the comment at :1019-1022 names Open window); what is left over is a verb nobody can press. The game's own menu has the same dead end (ISVehicleMechanics.lua:212 returns for a seated player unless debug or admin, :278 asks for a seat).
- Game check: one run. Inspect a car, get in, open the Vehicle tab, click a door window's row: the card shows Open window grayed with "Must exit vehicle."; get out and the verb is gone from the card.
- Fix: the director's choice of two. Lean: take out :664-667 and the two verbs' rows in VERB_LABEL, VERB_HINT, VERB_HELP, PRIMARY_ORDER (:584-606) and runVerb (:1146-1147). Or let these two verbs alone pass the seated test in needsCompute and runVerb when `part:getVehicle() == chr:getVehicle()`.

### c14-B2 A press on the dropdown's own box while its list is scrolled picks a hidden choice
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:1722-1738 (ZeD_Dropdown:onMouseDown), 1761-1771 (onMouseMove); main 1721-1724, 1755-1758.
- Case: Foraging tab's category select (ForagingTab.lua:771, the only user). The list is open and scrolled: the wheel
  reaches the child's onMouseWheel first (UIElement.onMouseWheel walks the children before its own table: javap), and
  the pad path moves scrollOffset too (ZeD_WorldWindow.lua:854-900). Press at y = 10 on the closed box: listY = 26,
  rowH = 30, visIdx = floor(-16 / 30) + 1 = 0, idx = 0 + scrollOffset. At scrollOffset 2 options[2] is selected and
  onChange writes it to the search window's focus (ForagingTab.lua:409-414). ZeD.Popups does not get there first: the
  box is inside the popup's own rect (Molecules.lua:1707, rect 0, 0, width, listY + listH). The list overflows only
  when the rows do not fit under the header: 15 choices at Foraging 7 or more (14 game categories not hidden, plus
  "all"), 4 at level 0. So it needs a high Foraging level or a short window.
- Game check: one run, no overflow needed. On the Foraging tab:
  `local d = win._forageDropdown; d.isOpen = true; d.scrollOffset = 2; d:onMouseDown(5, 5); print(d.selectedId)`
  prints the second choice's id; it should print the id it had.
- Fix: in onMouseDown `if visIdx >= 1 and idx <= #self.options then`; in onMouseMove
  `if visIdx < 1 or self.hoveredIndex > #self.options then self.hoveredIndex = -1 end`.

### c14-B3 The text entry's outline keeps the color of the theme it was made in
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:941 (ZeD_TextEntry:createChildren), prerender 953-968; main 937.
- Case: the journal's write box is made once with the window (ZeD_CharacterWindow.lua:5165). The player picks Light
  from the window menu (ZeD_WindowMenu.lua:164 -> ZeD.applyTheme, Tokens.lua:1157: a new ZeD.T, no window rebuilt).
  The inner ISTextEntryBox keeps borderColor r = 0.22 (dark's #383838); Light's is 0.46 (#767676). The game draws the
  outline from that table every frame (ISUI/ISTextEntryBox.lua:197-199; with alpha 1 it uses only r, as a gray).
  Nothing else writes it: grep for `_entry.borderColor` finds nothing, JournalTab.lua:1203-1211 only places the box.
  ZeD_SearchField does not have the fault (its inner border is alpha 0 and it draws its own from T each frame, 880-881).
  Also the notebooks' note box (ZeD_JournalReaders.lua:709) and the ticket cards' text box (ZeD_TicketCards.lua:472).
- Game check: one run. Journal tab on Dark, then window menu, Theme, Light: the write box's outline stays near
  black while the Find field beside it turns mid gray. A cosmetic slip.
- Fix: in ZeD_TextEntry:prerender, inside `if self._entry then`: `ZeD.colorSync(self._entry.borderColor, ZeD.T.borderS)`.

### c14-B4 A stat label wider than the fixed 80-unit column can be drawn over by its value
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:2865-2876, 2880-2896 (drawCardStatRow), from drawTopStatsList 2928-2929; main 2856.
- Case: the fault in the sum is certain: with fixedLabelW the wrap test uses the 80-unit column, so a label L px wide
  and a value V px wide overlap whenever w - L < V <= w - 86 - dot. The item card cannot reach it: its only two rows
  are Kind and Weight (ItemCardOrganism.lua:603-608), 8 letters at most in every shipped language. The vehicle part
  card can (MechanicsTab.lua:2400, labels from the game's translations, cardStats 1797-1848): by letter count at
  6.6 px a letter (F1, 11 px mono) Ukrainian "Fuel" is 16 letters, about 106 px, Romanian IGUI_char_Weight 18, Finnish
  IGUI_invpanel_Remaining 15, Russian EC_Locked 13. Ukrainian, the gas tank row "32.5 / 45" (about 52 px) on a part card
  with an inner width between about 138 and 158 px (the right pane's least width is 160 units, MechanicsTab.lua:2716):
  the value starts under the label's last letters. No English label passes 80 units. Widths not measured in game.
- Game check: one run with a Lua draw, in any panel's render: `ZeD.Molecules.drawCardStatRow(panel, 20, 20, ZeD.T.px(150),
  "A label of twenty ch", "12345678", nil, nil, ZeD.T.px(80), true)`: the value is drawn over the label's end. In play
  it needs Ukrainian (or Romanian, Finnish) and a narrow Vehicle tab.
- Fix: `local lblColW = math.max(fixedLabelW or 0, lblWMeasured)` (2866). Callers without fixedLabelW are unchanged.

### c15-B2 A padlock coming off selects the container in the first player's window, whoever opened it
  CONFIRMED  grade C  lines: both
- Where: ObjectCardLock.lua:177-181; ZeD_WorldWindow.lua:6988-6989 (`_worldWins[pn or 0]`); main's
  ZeD_WorldWindow.lua:6933 has the same third argument.
- Case: nothing stops it. Split screen, the second player (number 1) dials the code on a locked crate and removes the
  padlock. At the next refresh `t.d.codeLocked and not d.codeLocked` holds and `selectContainer(c, 120)` runs with no
  player number, so `win = _worldWins[0]`, the first player's window. First player in reach: their
  `_activeContainer` jumps to the crate and their inventory drawer opens (7001-7013). Not in reach: their
  `_containerTimer` is forced to 30 every 20 ticks for 120 ticks. The second player's Loot pane never gets the
  crate. Split screen only, so C. The reader's side note also holds (the test is "was code locked, now is not", so
  on a server another player's removal selects it for whoever has the card open); harmless, not graded.
- Game check: not showable in one run with one player (needs a second local player on a pad).
- Fix: `ZeD_WorldWindow.selectContainer(c, 120, player:getPlayerNum())` at line 180.

### c15-B3 Stepping to another object and back drops what the card knew about the first one
  CONFIRMED  grade C  lines: both
- Where: ObjectCards.lua:383-389 (the scan puts fresh tables in e.list; the first list is fresh too, it never holds
  the table the card opened on), 400-408 (OC.browse: `e.t = e.list[i]`); ObjectCardHook.lua:153-166 (nearby gives
  no bridge), 267-273 (refresh makes a new one, doingAction false), 288 (d.busy); ObjectCardPower.lua:560-570
  (nearby calls resolve: a new table), 451-460 (chain on t.queued), 602 (d.busy); ObjectCardLaundry.lua:360-361, 836.
- Case: nothing stops it; the arrows are live while an action runs (ObjectCards.lua:1252-1267 have no busy test).
  Two generators within 6 tiles, off, two gas cans carried. Add fuel on the first: t.queued holds the walk and the
  pours, d.busy true, verbs greyed. Click next, then previous: e.t is a new table from def.nearby with no `queued`,
  chainBusy returns false at its first line, every verb is lit while ISAddFuel still runs. Press Turn on: the game's
  walk (luautils.walkAdj, luautils.lua:120) clears the queue and the pour stops. Hook: same with two hooks within
  5 tiles; the new table gets a new bridge (h:setLuaHook replaces the old), the running action still reports to the
  old one, the busy band and its progress vanish, and a Gather press walks with keepActions false, which clears the
  queue. Needs two of a kind in reach and a round trip on the arrows mid-action, and nothing is lost but the action,
  so C. Laundry's t.back is lost the same way (a pad return stop only).
- Game check: one run. Two generators 2 tiles apart, two filled gas cans. Open the card on one, Add fuel, during
  the pour click the next arrow then the previous arrow. Look for: verbs lit during the pour;
  `ZeD_WorldWindow.getObjectCard(0).entry.t.queued` is nil while
  `ISTimedActionQueue.getTimedActionQueue(getPlayer()).queue[1]` is still the pour.
- Fix: in the scan at ObjectCards.lua:387-389 keep the tables the card has shown, by key:
  `e.seen = e.seen or {}; e.seen[t.key] = t`
  `for i, o in ipairs(e.list) do`
  `    local kept = e.seen[o.key]`
  `    if kept and kept ~= o and (not def.valid or def.valid(kept)) then e.list[i] = kept end`
  `    if e.list[i].key == t.key then e.idx = i end`
  `end`
  Only shown tables are kept (the current one each scan), so the farm garden's other plots stay fresh.

### c15-B4 A rotation slider dragged to its right end jumps back to the left end
  CONFIRMED  grade C  lines: both
- Where: ObjectCardPlacement.lua:207-210 (drag), 91-98 (setAxis), 28 (wrap360), 164 (the thumb's place), 202 (the
  zone runs 6 units past the track's end). On main: lines 198, 83-88, 153.
- Case: nothing stops it. Drag a Rotation slider to or past the track's right end: fr clamps to 1,
  `math.floor(1 * 360 + 0.5)` is 360, setAxis stores `wrap360(360)` = 0, the readout says 0 and the thumb is drawn at
  `wrap360(0) / 360` = 0, the far left, with the pointer at the far right. Any fr from 0.9987 up does it, and the
  zone reaches past the track, so an ordinary drag to the end hits it. The item's turn is the same (360 = 0), so
  the slip is the thumb and the readout only.
- Game check: one run. Drop an item with a 3D model, right-click, Extended placement, drag Rotation X fully right.
  Look for: the thumb jumps to the left end and the readout shows 0.
- Fix: line 209, `isMove and lo + fr * (hi - lo) or math.min(359, math.floor(fr * 360 + 0.5))`.

### c16-B2 With a scrolling card, the right 6 units of the header's last button and of the foot's main button scroll the body instead of pressing
  CONFIRMED  grade C  lines: both
- Where: ObjectCards.lua:1806-1808; scroll placed at 1665 (x = w - sbw, y = viewY, height = viewH); header's right edge
  1220 (w - px(8)); band edge Molecules.lua:4823 (8); shared/ZeD/Tokens.lua:497 scrollbarW = 14.
- Case: card 320 wide at scale 1, body scrolling: scroll.x = 306, the band's right button ends at 312. A press at x 308 in
  the foot band: 1806 is true at any height, handleMouseDown(my - scroll.y) gets a y past the bar and pages down
  (Molecules.lua:1259-1262), _sbDrag is set and _pressFid stays nil, so the button does not press. In the header (pop-out
  or Next, when shown) the y is negative and reads as the up arrow (1240). The dead strip is 6 of the button's width.
  ZeD_ScrollbarState:hitY (Molecules.lua:1229) already tests all four sides; the card does not use it.
- Game check: open a card whose body scrolls (a full trough or fire card in a short window); click the last 6 units of
  the right-hand foot button: the body jumps a page and the button does nothing.
- Fix: `if self.scroll.visible and self.scroll:hitY(mx, my) then self.scroll:handleMouseDown(my - self.scroll.y)`.

### c16-B3 A quick tap on an object card's button is missed when the interface draws 20 or 30 times a second
  CONFIRMED  grade C  lines: both
- Where: ObjectCards.lua:1797; the latch is Input/InputModeDetector.lua:411-419 (present on main too), counted from
  Events.OnRenderTick (464); ItemCard.lua:1437-1441, 1454, 1521 use it.
- Case: interface at 20 draws a second (50 ms apart): a tap that goes down and up inside one gap (a touchpad tap, a fast
  click under 50 ms) is never seen down by 1797, so 1805 never arms and 1834 never runs. Taps longer than one gap are
  always seen, so it is intermittent. Nothing else catches the press (onMouseDown at 1841 only eats it).
- Game check: hard to show by hand; set the interface to 20 draws a second and tap a card button with a touchpad, or post
  a press and release 20 ms apart from a script, and see the verb not run.
- Fix: the reader's line holds: `local D = ZeD.Input and ZeD.Input.Detector; local down = (D and D.leftDown) and D.leftDown(self, "_tapSeen") or isMouseButtonDown(0)`.
  It stays the first line of _pointer so it is asked every drawn frame (the latch only counts presses from the last 200 ms).

### c16-B4 Trough card: pressing Add or Take several times before the first transfer ends moves one item
  CONFIRMED (the result; the reader's cause is wrong)  grade C  lines: both
- Where: ObjectCardTrough.lua:107-121 (moveItems), 139-142 (moveOne), rows at 315 and 338.
- Case: three quick presses on Add do put in one item, but not as written. moveItems calls luautils.walkAdj(p, square)
  with no third argument, and the game's walkAdj then clears the queue first (shared/luautils.lua:120-122,
  ISTimedActionQueue.clear stops the running action). So each press cancels the transfer the press before queued and
  queues items[1] again: one transfer of the same item, started over at each press. No idle actions pile up (that half of
  the entry is refuted), and had they, the game ends such a transfer at once (ISInventoryTransferAction.lua:259-269,
  time 0), not after its full time.
- Game check: stand at a trough carrying 3 of one feed; press Add three times inside half a second; one item goes in, and
  the action bar starts over at each press.
- Fix: the reader's fix alone does nothing (the next press clears the queue). In moveOne pick the first item that no
  ISInventoryTransferAction in the player's queue carries (its item and its queueList items), and when one is found queued
  call `luautils.walkAdj(p, sq, true)` so the press adds to the queue.

### c16-B5 UI.section takes some words on its right side for a count
  CONFIRMED  grade C  lines: both
- Where: ObjectCards.lua:509-510; word callers ObjectCardPreview.lua:441 (d.baseName, a carried item's display name,
  257 and 267), ObjectCardFarm.lua:683, 786, 828, ObjectCardTrough.lua:323, ObjectCardHook.lua:500, 577.
- Case: javap of se.krka.kahlua.vm.KahluaUtil.tonumber(String, int): Double.parseDouble first, and on failure the lower-cased
  string ending in "nan" gives NaN, ending in "inf" gives infinity. So a weapon or clothing item named "Conan", "Banan" or
  "12" (a mod's name, a translation, or the player's own rename) as d.baseName makes n non-nil, count is set, the words
  are skipped at 512 and Molecules.lua:1875 draws the count in brackets instead. No shipped English word at these callers
  ends that way, so it is rare.
- Game check: rename a carried bat to Conan (or 12), open the craft preview of a recipe that changes it (the spiked bat);
  the Changes head shows a bracketed count and not the name. The console line `print(tonumber("Conan"))` shows the cause.
- Fix: `local n = (type(right) == "number" and right) or (type(right) == "string" and string.match(right, "^%d+$") and tonumber(right)) or nil`.

### c17-B1 The small-print line on the black radio, the red radio and the CD player is cut to two thirds of its glass, so short texts march that would fit
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Plate.lua:432-438 (radioReadout, the `text` field); data at
  42/media/lua/client/ZeD/PhysPx.lua:2094 (radio_black, w 56), 2148 (radio_red, w 70), 2244 (cd_player, w 43) and
  17 width variants (20 fields in all, counted by grep). ZeD_Plate.lua, ZeD_PixelParts.lua, PixelFonts.lua and
  PhysPx.lua are byte for byte the same on main.
- Case: nothing stops it. A black radio (Base.RadioBlack) tuned to 101.2, KnoxTalk Radio (the game's
  RadioData.xml:2979): RtvFace.lua:526 gives line = "KNOXTALK RADIO", 14 characters. ZeD_Plate.lua:435 makes
  n = floor(57 / 6) = 9, marquee() at :237 sees 14 > 9 and marches a 9-character window. In the "35" face the
  whole name is 55 px wide (K4 N5 O4 X4 T4 A4 L4 K4 space 3 R4 A4 D4 I4 O4, less 1) and the field is 56 px, so
  it would fit standing still. Same on the CD player in German: "KEINE DISC" (Translate/DE/UI.json:2508) is
  39 px in a 43 px field, but n = 7, so it marches. A small, cosmetic slip; the preview tool divides by 6 too
  (ZeDUI/tools/physpx/preview.py:111), so the approved previews looked the same.
- One thing the reader got wrong, and it changes the fix: the "35" face is not 4 px per character. M and W are
  5 wide and N is 4 wide (PixelFonts.lua:22, 23, 32), so 6 px is that face's widest pitch and the division by 6
  is the only count that can never run past the field. The reader's fix (divide by 4) lets a window with M, W
  or N in it run past `w`: "LBMW - KENTUCK" is 58 px in the 56 px field.
- Game check: one run. Spawn Base.RadioBlack, put a battery in, turn it on, tune to 101.2 and open its face: the
  name marches with about a third of the glass empty to its right. Or German, Base.CDplayer on with no disc.
- Fix: measure instead of counting, in ZeD_Plate.lua:434-437:
  `local face = f.font or "57"`
  `if f.w and P.textWidth(v, face, 1) > f.w then`
  `    local n = math.max(1, math.floor((f.w + 1) / ((face == "35" or face == "35t") and 4 or 6)))`
  `    if f.marquee then v = marquee(v, n, now) else v = v:sub(1, n) end`
  `    while #v > 1 and P.textWidth(v, face, 1) > f.w do v = v:sub(1, #v - 1) end`
  `end`
  and the same rule in preview.py radio_display so platesame.py still passes. No change to PhysPx.lua.

### c17-B2 The hand-built radio's display asks for the small face in its cells, the template draws 5 x 7 cells, and the lower row runs to the bottom edge of the glass
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/PhysPx.lua:2203-2204 (radio_handbuilt; glass x 18, y 11, w 132, h 18) and its
  six width variants; drawn by ZeD_Plate.lua:440-451, which never reads a `cells` field's `font` (:445 paints a
  5 x 7 ghost cell, :449 draws in "57").
- Case: as drawn, nothing stops it. The rows sit at glass y 3-9 and 11-17, plate rows 14-20 and 22-28. Read from
  radio_handbuilt.png: the glass is plate rows 11-28 and row 29 is the bezel, so the lower row of letters ends
  on the last row of glass (3 px clear above the top row, 1 px between the rows, none below). A hand-built
  radio (Base.RadioMakeShift) turned on shows "FM 101.2 MHZ" on top and the station name below, resting on the
  bezel. Whether it is unwanted is a design call: the data's pitch of 6 says 5-wide cells were meant, so the
  stray part is the `font = "35"` key, not the template, and preview.py draws the same.
- Game check: one run. Spawn Base.RadioMakeShift, battery in, turn it on, tune to a station, open its face and
  look at the lower row of the display against the bottom edge of the glass.
- Fix: in the data, move the two rows up to y = 2 and y = 10 (2 px above, 1 between, 1 below) on the 14 lines
  (PhysPx.lua:2203-2204, 6324-6325, 6365-6366, 6406-6407, 6447-6448, 6488-6489, 6529-6530) and in
  d_rtv_make.py:72-73 / d_rtv.py:588-589; or leave it and only drop the unread `font` key from the `cells`
  fields. Ask design before either.

### c19-B3 The appliance's own window grows past the screen when the oven holds many items
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/StationPopout.lua:107-136 (prerender: bodyH from `self._bodyH`, no cap, `setY(floor((sh - h) / 2))`), StationAppliance.lua:1198 (totalH) and 1314 (`return totalH`), 470-511 (one row per item).
- Case: 1080 px screen, scale 1, faces on. zoomFor lets the plate take up to 0.48 of the height (518 px). totalH = 8 + 518 + 6 + line + 10 + 20 + 30 per item + 10, about 590 + 30n. With title bar and help line near 60 px the window passes 1080 at n = 15: prerender sets the height to it and y goes negative. There is no clamp in ZeD_Window.prerender (Organisms.lua, it only draws the frame), no scrollbar in this window and the wheel only turns knobs (StationPopout.lua:199). It still closes with Escape, B and "Bring it back". Rare: it needs 15 or more items in one oven.
- Game check: one run. Put 20 light items in an oven's container, bind the Craft tab to it, set Devices to Simple or leave faces on and open the oven in its own window; the title bar is above the screen's top.
- Fix: in prerender, after bodyH is chosen: `bodyH = math.min(bodyH, getCore():getScreenHeight() - tbH - self:footerHeight() - T.px(16))`. SA.render already scrolls inside the height it is given (the scroll's bar draws; a wheel hand-off to `state.scroll` when no knob is under the pointer would finish it).

### c19-B4 A loaded setup drops the Nearby loot key that Save setup wrote
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Settings.lua:1767-1772 (loadSetup takes "combobox" and "tickbox" only), 1740-1741 (saveSetup writes every option with a plain value), 273 (the one key bind). Stable line: Settings.lua:273 and 1726-1745, the same two branches.
- Case: the player sets the Nearby loot key to K (37) and presses Save setup: the file gets `nearbyLootKey=37` (the game's keybind option has type "keybind" and getValue returns the key: PZAPI/ModOptions.lua:182-192). On another machine, Load a setup: the line matches, `o.type` is "keybind", neither branch sets `val`, the line is skipped. The key stays at what that machine had (0 on a fresh one). Nothing is damaged; one setting does not travel.
- Game check: one run, at the main menu, by Lua: `local o = ZeD.Settings.nearbyLootKeyOption; o:setValue(37); ZeD.Settings.saveSetup(); o:setValue(0); ZeD.Settings.loadSetup(); print(o:getValue())` prints 0, should print 37.
- Fix: a third branch: `elseif o and o.type == "keybind" then local k = tonumber(v); if k and k == math.floor(k) and k >= 0 and k <= 255 then val = k end`.

### c20-B1 Thermal grid is measured at one width and drawn at another, so its column count can differ
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ThermalTab.lua:345 (measure at `w - pad * 2`), :424-425 (draw at
  `contentW - pad * 2`), :363 (`contentW = w - scrollW` when it scrolls), :710-727 (gridCols), :793, :905-921.
  main: ThermalTab.lua:345, :420-421, :701-709, :867 (same fault, gridCols there has no kept answers).
- Case: the mismatch is real, but it is much narrower than the finding says. Two things the reader got wrong:
  1. With ZeD's own fonts it can never happen. The tab is only ever drawn at the half card or the full card
     (ZeD_CharacterWindow.lua:5832 passes `targetW`, and getTargetDrawerW :509-540 returns `half` or `full`, "never a
     width in between"), so "the drawer passes through that width while it slides open" is wrong. At the full card
     the flip needs `width("36.6°C", F3) + width("Forear", F2)` between 153 and 160 design units; ZeD's fonts scale
     with the root, and the sum is about 78 units (Small) or 92 of 176 (Large) at every scale. At the half card
     both widths give 1 column.
  2. It happens only on the stand-in font path (Tokens.lua:1204-1208, Scale.lua:517-568: the Dyslexic font option,
     or Chinese, Japanese, Korean, Thai), where text is the game's Small / Medium / Large at native size and no longer
     follows ZeD's scale. Worked from the game's own .fnt files (xadvance sums, not run in the game):
     - English, Dyslexic font on, game font size 38px, ZeD scale fixed at 1.0, text Small, Celsius: F2 and F3 both
       fall to the game's Small (line 38). "36.6°C" = 82 px, "Forear" = 75 px. Measure: listW 464, colW 227,
       room 227-4-41-6-92-6 = 78 >= 75, 2 columns, 9 rows. Draw: listW 450, colW 220, room 71 < 75, 1 column, 17 rows.
     - Thai, 38px, fixed 1.0, Celsius: room 84 against 77 with "Forear" 79: 2 measured, 1 drawn.
     - Japanese / Korean / Chinese, 38px, Auto scale on an 864-high screen (root 1.04): room 87 against 80 with
       "Forear" 83: 2 measured, 1 drawn.
     - English Dyslexic, 33px, Auto on a 720 to 800 high screen (root 0.8625), inventory side folded so the full
       card shows: room 65 against 59 with "Forear" 65: 2 measured, 1 drawn.
     The default settings (Auto scale at 1080p and up) do not land in the band for any of these font sets; Fahrenheit
     moves or removes it. Margins are 2 to 5 px, so the game's own measure (kerning) could move a case by a setting.
  Result when it lands: the content height counts 9 rows (9 x (rowH + 6)), 17 are drawn, so the last 8 cells draw
  over the picked region's block and past the scroll range. Nothing guards it: `scrollW` is passed to
  _measureGridContent and never read; `rh` is never read in _renderCardGrid.
- Game check: one run, settings made before the start: Options > Accessibility > Dyslexic font on, Font size 38px,
  Celsius, ZeD scale 1.0 (fixed), ZeD text Small. Open Character > Thermal with the figure open and scroll to the
  foot: the region grid is one column that runs through the block under it. Probe without looking:
  `local T=ZeD.T; local a=T.px(480)-2*T.px(8); print(ZeD.ThermalTab.gridCols(a), ZeD.ThermalTab.gridCols(a-T.sp.scrollbarW))`
  prints `2 1` when the setup is in the band. Not showable with ZeD's own fonts.
- Fix: one column count per frame from the narrow width, handed to both:
  `local nCols = ZeD.ThermalTab.gridCols(w - pad * 2 - scrollW, win._thermalCelsiusNow)` at :345, then
  `_measureGridContent(data, nCols)` (replace its `gridCols(listW, celsius)` at :921 with the argument) and
  `_renderCardGrid(panel, win, data, x + pad, gridY, contentW - pad * 2, nCols)` (replace :793). Drop the unused
  `scrollW` and `rh` parameters. Carry to main (same lines).

### c20-B2 With a controller the station list cannot scroll: an eighth station in reach cannot be picked
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Stations.lua:594 (DD_MAX_VIS = 9), :609-623 (dropdownLayout shows 9 rows from
  the scroll), :837-842 (dropdownWheel, the only mover of `stDropdownScroll`), :845-863 (dropdownFocusables builds
  stops from `_stLayout`, the shown rows only).
- Case: looked for a pad route and found none. Every other writer of `stDropdownScroll` sets 0 (CraftingCore.lua:5015,
  :5457, CraftingTab.lua:617; Stations.lua:789, :820, :832, :856, :931, :947). The stops carry no `scrollView`, so the
  focus manager's pad scroll (Input/FocusManager.lua:2024-2037) does not apply; they carry no `_menuRows`, so
  _menuNav (:1741) does not apply; `ST.followFocus` (:957) is for the view under the list, not the list. The callers
  hand the stops back as they are (CraftingCore.lua:5313-5315, StationMachine.lua:553, StationAppliance.lua:1376,
  StationGeneral.lua:377). ST.scan (:201-252) has no cap on the list. Trace: 8 stations within 4 tiles (say six
  drying racks, a forge and a kiln). Rows = Hand, header, 8 stations = 10; scroll 0 shows rows 1 to 9, the eighth
  station (the farthest: the list is nearest first) is row 10. D-pad Down from row 9 finds no stop below; nothing
  moves the scroll; the row cannot be focused or picked by pad. The mouse wheel reaches it.
  Why C and not B: it needs 8 or more stations in reach and a pad, and stepping toward the station brings it up
  the nearest-first list.
- Game check: one run. Stand where 8 or more stations are within 4 tiles (debug: place eight drying racks around
  one square), open Craft, open the station select with the pad, press Down to the last row and once more. Look for
  the list staying put with the farthest station never shown. Probe:
  `#ZeD.Stations.nearby(getSpecificPlayer(0), true)` gives the count; the open list's `state._stLayout` never has an
  entry with `idx` 10.
- Fix: in `ST.dropdownFocusables`, give each stop
  `onDpadDir = function(w, el, dir) ... end` that, when `el` is the last stop of `out` and dir is "down" and
  `(state.stDropdownScroll or 0) < ST.dropdownMaxScroll(state._stRows or {})`, adds 1 to `state.stDropdownScroll`
  and returns true; the same for the first stop with "up" and scroll > 0 (minus 1); else returns false. The row ids
  are stable (`ST.rowFocusId`), so the focus stays on its station and the next press moves on.

### c20-B3 A pop-out face closed in the middle of a drag keeps the mouse capture
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/TwoWayFull.lua:103-106 (close: `_drag = nil`, no `setCapture(false)`), :377-378
  (press off the controls: `_drag` set, `setCapture(true)`), :394-397 (the only release), :543-565 (F.open reuses
  the view for the same character and adds it back to the UI manager).
- Case: the engine side the reader could not read holds. javap of zombie.ui.UIManager: `isOverElement` returns 1
  for any visible element whose `isCapture()` is true, whatever the pointer's place, and `updateMouseButtons`
  then calls `onConsumeMouseButtonDown` on it and stops the loop when it returns true. `UIElement.capture` is
  written by `setCapture` alone; `setVisible(false)` and removal from the UI manager leave it set. Trace: press and
  hold on a blank part of the face (drag starts, capture on), press Escape with the button down (onKeyPress :448-450
  calls close; the reach check at :277 or a driver's refresh at :278 do the same if the player walks away mid-drag).
  Let go: the panel is out of the UI list, so no onMouseUp. Pop the same face out again: the same panel, capture
  still true, always on top so it is asked first. Until the next left click, every right click anywhere on the
  screen is taken (onRightMouseDown :422-426 returns true, so no world context menu), and that next left click
  anywhere is taken too and starts a zero-length drag (:377-379); its release clears the capture (:396-397) and all
  is normal again. Needs a close in the middle of a drag, and heals after one click: rare and small.
- Game check: one run. Radio tab with a walkie carried, pop the face out, hold the left button on the face's blank
  part, press Escape while holding, let go, pop it out again, right click the ground: no menu. Probe after the
  Escape: `ZeD.TwoWayFull.views[0].javaObject:isCapture()` prints true.
- Fix: in `ZeD_TwoWayFull:close()`, first line: `self:setCapture(false)`.

### c22-B3 A new safe zone passes ZeD's size test where the game's own window refuses it
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_AdminZones.lua:101-108 (Z.norm), 212-229 (P.addWhy, line 220), 348 (the send). main: the file is the same.
- Case: an admin adds a safe zone with corners (100,100) and (100,103). Z.norm: size = 2*0 + 2*3 = 6, w = 1, h = 4. Line 220 refuses only size <= 1, so Add zone is live and sends sendSafezoneClaim(owner, 100, 100, 1, 4, title). The game's own window at the same corners has zonewidth 0, size 0 and a gray Add (ISAddSafeZoneUI.lua:98-102, 41: `self.size > 1`). A 2 by 2 square (corners one tile apart both ways): ZeD size 4, the game's 1, refused there. The server takes the claim: SafezoneClaimPacket.isConsistent tests the capability, the square, the max size, an existing claim and an overlap, no smallest size; processServer calls SafeHouse.addSafeHouse. So the zone is really made and "added" is true; the fault is only that ZeD lets through what the game's window does not. (The game's zone editor refuses x1 == x2 or y1 == y2 but takes 2 by 2, MultiplayerZoneEditorMode_Safehouse.lua:841.)
- Game check: any game, in Lua: `print(ZeD.AdminZones._Z.norm({ x1 = 100, y1 = 100, x2 = 100, y2 = 103 }).size)` prints 6, where the game's sum is 0. On a hosted game: Admin, Zone editor, Add a safe zone, Corner here, three steps north, Other corner here, name and owner filled: Add zone is live.
- Fix: in P.addWhy, replace line 220 with `if (kind == "safe" and (n.x2 - n.x1) * (n.y2 - n.y1) <= 1) or (kind ~= "safe" and n.size <= 1) then return tr("UI_ZeD_Adm_ZoneTooSmall") end`.

### c23-B2 A speech balloon whose "half" is read late stays up for as long again (MAX_MS is not a maximum)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Bubbles.lua:931-938 (B.watch), :939-949 (B.current), :951-959 (pollAll),
  :964 (the only reset, OnGameStart); ZeD_ActionBar.lua:851 (returns before B.current when dead or asleep), :892-893.
- Case: the arithmetic holds and nothing caps it. The clock is getTimestampMs (real time, :885). Checked in the
  game's Java: GameWindow.logic calls GameStateMachine.update only when GameTime.isGamePaused() is false and fires
  only OnTickEvenPaused otherwise, so OnTick (pollAll, B.watch) does not run while paused; ChatElement.updateChatLines
  advances its clock by 1.25 x GameTime multiplier, so the engine's line stands still in a pause too.
  Pause: a line with an engine half D = 2 s, paused 1 s in for 10 s. On resume isSpeaking turns false at real
  t = 12 s, half = 12 s, the balloon holds to 18 s and is gone at 24 s; the engine's line would be gone at 14 s.
  Pause longer than 20 s with a balloon up: B.current (drawn while paused) sets half = 20 s, so it lives 40 s.
  Sleep or death: only when the player falls asleep or dies before half was set (inside the line's first half,
  or its first 800 ms); a line whose half was already set is dropped on the first draw after (t >= 2 * half).
  Then on waking after 60 s real time half = 60 s and the old line shows at full alpha for 30 s more and fades to
  120 s. So the pause case is the common one and is a balloon that lingers; the sleep and respawn cases are rare.
  The reader's case 2 detail "a bedtime thought goes through B.say" is only true by way of B.poll reading
  getSayLine (no file calls B.say but B.poll).
- Game check: one run. `getPlayer():Say("Testing one two three four")`, pause within a second, wait 10 s, unpause:
  the balloon stays about 10 s longer than the same line said without a pause. For the cap: stay paused 45 s, the
  balloon fades between 30 and 40 s.
- Fix: both lines `sp.half = math.min(t, B.MAX_MS / 2)` (:937 and :943), and in pollAll an else that drops the
  speech of a dead or asleep player: `else B._sp[pn] = nil end`. (This caps the linger at 20 s in all; a pause of
  10 s still adds up to 6 s. To end that too, B.watch could push sp.ms forward by any gap of more than 1 s between
  two ticks.)

### c23-B3 Plant card: with the farming cheat on, four of the game's own rows are shown as a mod's
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_CardWindows.lua:83-84 (FARM_OWN), :166-173 (KINDS.plant.frame); the game's
  client/Farming/ISUI/ISFarmingInfo.lua:81-121 and :185-201.
- Case: with ISFarmingMenu.cheat on the game's render draws label and value pairs on one line for
  Farming_Fertilized, Farming_Health, "hoursElapsed" (debug too) and Farming_Tooltip_PestInfo. The card's
  drawText / drawTextRight stand-ins turn each into a row ("Fertilized : " becomes "Fertilized" through unColon),
  and `own` holds only FARM_OWN plus the two growing-phase labels, so the four pass the filter at :174 and are
  listed under the mod's name. It needs both a mod that owns ISFarmingInfo.render (owners(K), only = "render") and
  the farming cheat, which only the admin power window sets (ISAdminPowerUI.lua:118, :460). Debug or admin only.
- Game check: not showable in one run without a mod that replaces or wraps ISFarmingInfo.render; with one, debug
  on, admin powers: farming cheat on, open a sown plant's card and read the rows under the mod's name.
- Fix: in the cheat branch (:168) also `own[getText("Farming_Fertilized")] = true`,
  `own[getText("Farming_Health")] = true`, `own["hoursElapsed"] = true`, `own[getText("Farming_Tooltip_PestInfo")] = true`.

### c24-B3 Dragging a bag to a new place in the strip is undone half a second later when the strip is sorted by weight or type
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:6649-6655 (containerStrip.onMouseUp), sort at 4170-4176 and 4087-4105. Stable line: 6639.
- Case: three bags on the strip, the sort button pressed once (`_containerSortMode = "wt"`). Drag the lightest bag to the top: `table.remove`/`table.insert` move it in `win._containerOrder` and 6653 sets `win._containerSortByWT = false`, a field nothing reads (grep over 42 and the tools: written at 1544, 6653 and ZeD_WorldWindow.lua:528, read nowhere). The order table is the same object and the mode is unchanged, so no sort that frame; at the next list refresh (500 ms clock, 4139-4143, `_containerTimer == 0`) 4173-4175 sorts `order` by weight again and the bag is back where it was. The press starts a drag in any sort mode (6598-6615) and the pad's path sets `"dist"` first (1545), so only the mouse is affected. `PageButtons.keepOrder` does not touch the sort mode. Nothing is lost; the drag just does not hold.
- Game check: one run. Three bags of clearly different weight, click the strip's sort button to weight, drag the bottom bag to the top and watch for half a second: it jumps back. `ZeD_CharacterWindow.getWindow(0)._containerSortMode` still reads "wt".
- Fix: at 6653 write `win._containerSortMode = "dist"` in place of the dead flag (and drop `_containerSortByWT` at 1544 and ZeD_WorldWindow.lua:528).

### c24-B5 The Y button hook swallows every Y prompt action, not only the game's inventory
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:4550-4556 (ISButtonPrompt.onYPress replacement). Stable line: 4539-4543.
- Case: with ZeD's windows on, the replacement returns without calling anything. The game's `onYPress` runs `self.yFunc` (ISButtonPrompt.lua:1153-1157), and `setButtonBindingPrompt` puts a prompt's function on whichever button its binding names (1171-1195). On the game's two shipped layouts (gamepadBinding.lua:155-175) only Inventory is on Y, and the other `setYPrompt` calls pass no function (ISButtonPrompt.lua:33, 39, 365, 891), so nothing is lost by default. A player who makes their own layout in the game's controller options (GameOptionControllerTab.lua:338-351, ISControllerBindingsEditorPanel) and puts Interact, Climb through, Smash window or Cancel on Y loses the Lua-run actions of that prompt (enter or leave a vehicle, light and stove switches, device options, climb, smash, stop action, drop corpse) while FocusManager still opens ZeD's windows from the same press. Rare: needs a custom layout.
- Game check: one run, no pad needed: `local bp = getButtonPrompts(0); bp:setYPrompt("t", function() print("Y ran") end); bp:onYPress()` prints nothing with ZeD's windows on, and prints "Y ran" in safe mode. As a player: a custom layout with Interact on Y, stand at a car door, press Y: no entry.
- Fix: inside the same windows-on test: `local f = self.yFunc; if f == ISButtonPrompt.cmdShowInventory or f == ISButtonPrompt.cmdShowLoot then return end; return _vanillaOnYPress(self)`. This only stops the swallowing; FocusManager reading the raw Y button whatever the layout says is a separate matter outside this lot.

### c25-B2 `ZeD_ChatWindow:_watchBoxes` is defined twice, so the chat's own pin help never shows
  CONFIRMED  grade C  lines: both
- Where: ZeD_Chat.lua:725-728 (first definition, with the chat's own pin words) and :1098-1105 (second, replaces it at load). Base: Organisms.lua:1927-1931. Main: :722 and :1095.
- Case: both are `function ZeD_ChatWindow:_watchBoxes()` at file level, so the table field holds the later one. Pointer on the chat's pin box: the base sets `_updHelp = tr("UI_ZeD_Win_HelpPin"/"HelpUnpin")` (Organisms.lua:1931) and the override that swapped in `UI_ZeD_Chat_HelpPin/HelpUnpin` no longer exists. The help line (Organisms.lua:1221-1224) shows the base window's words about rolling up to the title bar, which a pinned chat does not do (its own comment at :715-716 says so). The two Chat keys are used nowhere else (grep over 42/).
- Game check: one run on a server: open the chat with the mouse, rest the pointer on the pin box, read the help line. It reads the window's "rolls up to its title bar" words, not "Pin the chat: it stays open ...".
- Fix: delete :725-728; in the one at :1098 replace the last line with `ZeD_Window._watchBoxes(self); if self._pinHover then self._updHelp = tr(self.pinned and "UI_ZeD_Chat_HelpUnpin" or "UI_ZeD_Chat_HelpPin") end`, and add `self._pinHover, self._pinWasDown = false, false` in the ghost branch.

### c25-B3 A join screen that fails to draw closes and the question is never asked again
  CONFIRMED  grade C  lines: both
- Where: ZeD_CommunityCards.lua:811-818 (prerender), :922-940 (finish), :746-753 (the safe mode handler that does ask), SafeMode.lua:361-380 (guard), :299-309 and :76-77 (a trip needs 2 s of failing frames), ZeD_Community.lua:156-161 and :213-219 (asked once per connection), server ZeD_ServerCommunity.lua:17 and :424-425 (the gate). Community files are byte-identical on main.
- Case: needs `_body` to throw once (no trigger known; the reader said so). Then `S.guard` logs one fault and returns false, `finish()` runs at once, so there is never a second fault and safe mode never trips; its leave handler (the only caller of `P.safeAsk` besides `M.joinScreen`) never runs. `M.askAt` is already nil and `M.joined` true until the next OnGameStart, so nothing puts the question up again, while the server keeps refusing every ZeD command but m_agree, m_get and a_hi. Traced, nothing stops it. Graded C because it rests on another fault happening first.
- Game check: one run on a server whose rules ask at joining, from Lua while the join screen is up: `ZeD.CommunityCards.joinWin._body = function() error("x") end`. Look: the screen closes, no yes/no box follows, and ZeD's server commands (a ticket, a claim) are refused until a rejoin.
- Fix: at :817 `if not ZeD.Safe.guard(self, self._body, "join screen") then self:finish(); local ok, err = pcall(P.safeAsk); if not ok then ZeD.logOnce("community: the plain question", err) end end`.

### c25-B5 A slash command sent from chat does not hold the Enter key back from the game
  CONFIRMED  grade C  lines: both
- Where: ZeD_Chat.lua:536-540 (returns after `SendCommandToServer`) against :561-563 (`doKeyPress(false)`, `C._keysBackIn = 20`), :612-626 (submit unfocuses), :1534-1541 (the toggle wrap). Main: :535 and :558-560.
- Case: checked in the game's Java. `Core.updateKeyboardAux` hands key 28 to the box's `onKeyEnter` and does not eat it (it eats Escape only). `GameKeyboard.update` fires OnKeyPressed on the key's release unless a text box is taking text, the key was eaten, or `doLuaKeyPressed` is off. So: Enter down in the chat line with "/help" typed -> `submit` -> `C.send` returns at :540 with keys still on -> `submit` unfocuses the line. Enter released -> OnKeyPressed(28) -> ZeD's wrap -> if `getCore():isKey(KeybindId.TOGGLE_CHAT, 28)` the line is not focused, so `C.open(true)` puts the caret back in it. A plain chat line holds keys off for 20 ticks and does not. With the game's default keys nothing shows: TOGGLE_CHAT is T (shared/keyBinding.lua:320-321), and Enter sits on ALT_TOGGLE_CHAT, which neither the game's 42.23 handler (ISChat.lua:766-770) nor ZeD's reads. It needs a player who put Toggle chat (or its second key) on Enter. The game's own chat holds keys off on this path too (ISChat.lua:545-546).
- Game check: one run on a server with Toggle chat bound to Enter: type "/help", Enter: the caret is back in the line. Type "hi", Enter: it is not.
- Fix: before the `return true` at :540 add `pcall(doKeyPress, false); C._keysBackIn = 20`.

### c25-B6 The ban appeal line is written to this computer's file as the server sent it
  CONFIRMED  grade C  lines: both
- Where: ZeD_Community.lua:150-154 (`M.setView` -> `M.keep(v.appeal)`), :98-112 (keep), :74-78 (write `key .. "|" .. appeal`), :60-72 (read back, split at the first "|", one entry per line), :114-119 and ZeD_LeftScreen.lua:60 (shown on a ban screen once off the server). Identical on main.
- Case: the client writes the appeal as it arrived. ZeD's own server cleans it (server ZeD_ServerCommunity.lua:288, `Cm.line`), so it takes a server running changed code: an m_view whose appeal is "x", a line break, then "1.2.3.4:16261|words". The file gets two lines; `M.kept("1.2.3.4:16261")` then returns "words", shown under the ban text of that other server. Words on a screen only, nothing run. Nothing on the client stops it.
- Game check: not showable in one run against a stock server. From Lua while on any server: call `ZeD.Community.setView` with a table whose `appeal` holds a line break and a second "ip:port|words" line, then open Zomboid/Lua/ZeD_appeal.txt: two lines.
- Fix: first line of `M.keep`: `appeal = Cm.line(appeal, Cm.L.APPEAL_MAX) or ""` (Cm.line answers nil for a non-string or an over-long one, hence the `or`).

### c25-B7 The console sends a line with no leading slash to the server as a command and says "Sent"
  CONFIRMED  grade C  lines: both
- Where: ZeD_ConsoleCommands.lua:165-168 (`CC.find`, slash optional), :339-342 (`CC.asks`), :346-359 (`CC.send`), ZeD_ConsolePages.lua:309-331. Identical on main.
- Case: the missing fact the reader left open, from javap of `GameServer.receiveReceiveCommand`: the server always drops the first character (`substring(1)`) before it looks the command up, slash or not. Type "kick bob" in the console's line (the dedicated server's own console takes commands with no slash, so staff will): `CC.asks` matches kickuser and asks "cannot be undone"; on yes `SendCommandToServer("kick bob")` goes, the page says "Sent" in green, and the server looks up "ick bob" and answers "Unknown command kick bob" in chat. Nobody is kicked. "say hi" goes through `ZeD.Chat.send` as the chat words "say hi". Small and confusing, not harmful; a line with one stray first character before a real command name would run that command, which the game's own chat cannot do because it sends only lines that start with "/".
- Game check: one run on a server as staff: console, commands page, type "players" (no slash), Send. Look: green "Sent", and chat answers "Unknown command players".
- Fix: in `CC.send` after the blank test: `text = string.gsub(text, "^%s+", ""); if string.sub(text, 1, 1) ~= "/" then if CC.find(text) then text = "/" .. text else return false end end` (false shows the page's "Not sent" words).

### c26-B1 The list menu loses its lit row when the mouse wheel turns over it
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextList.lua:759 (onMouseWheel), :368-375 (move), :454-475 and :526
  (prerender), :719 (onMouseUp). main: the same code, onMouseWheel at :751.
- Case: list look (the default, Settings.lua:315), opened with the mouse, pointer resting on row 2 of 5, so
  `_nav == "mouse"`, `lv.sel == 2`. One wheel notch: move(1) sets `lv.sel = 3` and leaves `_nav`. Next frame, row 2
  has `isSel` false so no wash (the wash is inside `if isSel`); row 3 has `isSel` true but `over` false and
  `nav == "mouse"`, so `pointed` is false, no wash, no balloon, and `hl` stays nil so Registry.highlight(self, nil)
  drops the game's outline. Nothing is lit until the mouse moves a pixel (update :692-697 puts sel back under the
  pointer). Nothing stops it: no other handler takes the wheel first, the panel covers the screen. A click without
  moving acts on row 2 (onMouseUp takes the row under the pointer); Enter without moving fires row 3, a row that
  was never lit. With a submenu open and the pointer on its parent, the wheel steps the submenu's hidden selection
  the same way. The one case that hides it: `_guessHold` (a best-guess row the clamp moved off the pointer) forces
  `over` on level 1, so there the wheel-picked row does light.
- Game check: one run. Right-click an item in the inventory (list look, mouse), rest the pointer on a row, turn the
  wheel one notch, do not move the mouse: no row is lit. By Lua with a list open: `m:onMouseWheel(1)` then
  `m._nav` is still "mouse" and `m._levels[1].sel` is not the row under the pointer; a screenshot shows no wash.
- Fix: `function ZeD_ContextList:onMouseWheel(del) self._nav = "key"; self:move(del > 0 and 1 or -1); return true end`
  (the reader's change; the next mouse move hands the selection back to the pointer as after an arrow key).

### c26-B2 The strip shows empty cells after a group jump (LB, RB, Tab, the paper bumpers) on a long menu
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ContextMenu.lua:589-605 (nextGroup), :610-645 (prevGroup), :283
  (firstVisible), Molecules.lua:4225-4259 (only track cells 1..3N are drawn). main: the same lines.
- Case: strip look, a submenu of 11 rows that share a group (N = 12 with Back, maxVisible 10, slot 4). _push puts
  selected 2, pos 14. LB once: target 1 (Back), delta -1, pos 13, fine. LB again: curCat "NAV", start == selected,
  pI = 12, first walks back to 2, target 2, delta 1, wrap = 1 - 12 = -11, pos = 13 - 11 = 2. firstVisible = 2 - 4 =
  -2, targetOriginX = +3 cells: track cell 1 is drawn in slot 3 and slots 0 to 2 have no cell, so the housing's ink
  shows there. _layout's clamp (:299-304) only shortens the slide, it does not move the target. The blank cells
  grow in over the 180 ms slide and stay until the settle (animMs + 20 ms, then the next update tick, about
  100 ms) puts pos at 14. Nothing folds pos first as _stepPos (:514-527) and page (:567-579) do. The same on a
  top-level strip when the last group starts at cell 2, 3 or 4 and LB is pressed on cell 1. RB: one press cannot
  leave the copies from a settled pos in any likely menu; two or three inside 200 ms can (each press puts the
  settle off), as the reader says.
- Game check: one run, but the fault lasts about 0.2 to 0.3 s, so it needs frames or a Lua read. Strip look, open
  a submenu with 10 or more rows of one group (a long Move to list), press LB twice (or Shift+Tab twice). By Lua
  right after the second press: `m:prevGroup()` then, after one frame, `m._ctx.pos == 2` and
  `m._ctx.firstVisible == -2` (any value under 1 is the fault). A film at 60 fps shows three ink cells at the left.
- Fix: fold pos into the middle copy after each group jump, the slide in flight with it:
  ```lua
  function ZeD_ContextMenu:_foldPos()
      local N, pos = #self._ctx.items, self._ctx.pos
      local np = (((pos - 1) % N + N) % N) + N + 1
      if np == pos then return end
      local px = (np - pos) * (ZeD.T.ctx.cellW + ZeD.T.ctx.gap)
      self._ctx.pos = np
      self._currentOriginX = (self._currentOriginX or 0) - px
      self._animFromOriginX = (self._animFromOriginX or 0) - px
      self._animToOriginX = (self._animToOriginX or 0) - px
  end
  ```
  called in nextGroup after `pos = pos + step` and in prevGroup after `pos = pos + wrap`.

### c26-B3 A scratchpad run that fails is logged as the game's error, and most likely twice
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ConsoleScratch.lua:286-290 (S.run), ZeD_ConsoleLog.lua:167-181 (placeOf),
  :507-552 (addError). Same file in main.
- Case: the first half is certain from the game's Java. KahluaThread.pcall(int) hands back, for a Kahlua error, the
  bare errorMessage and, for any other throwable, `getMessage() .. " " .. class name` (the concat recipe is
  "\1 \1"); luaMainloop rethrows the same exception, so no "console:N:" is ever put in front. Run
  `local t = nil; t.x = 1` from the scratchpad: err is "attempted index: x of non-table: null
  java.lang.RuntimeException". messageOf returns it whole, L.frames finds no frame, the "console...:N:" match
  fails, placeOf returns GAME, "", nil. The run's row is from Game, file "", key "msg|:nil", with the class name
  on the end of its words. `error("boom")` gives "boom", the same row from Game.
  The second half: luaMainloop's catch (bytecode 4534-4549) calls ExceptionLogger.logException and
  doStacktraceProper for every error in a Lua frame, pcall or not and with no -debug test in front; the second adds
  the trace to the F11 list. So the box and the F11 list tell the same error with its console frame, addError
  makes a second row (place "console:2", key "msg|console:2"; byKey and byPlace both miss the run's row, which has
  no place). One failed run: two error rows, the count up by two, the first row from Game. QA's own script only
  passes its check "a run that fails is an error row from Console" because lastError reads the newest row, the
  box's; that check is the sign the second row does arrive. The reader's x2 for a compile error I could not
  support: a compile error is thrown inside the loadstring call that pcall runs directly, it never passes
  luaMainloop's catch, so the game should not log it and the run's row (Console, console:1) stands alone.
- Game check: one run with -debug. Console window, scratchpad, run `local t = nil; t.x = 1`, wait a second, then
  `local L = ZeD.ConsoleLog; for i = L.first, L.last do local r = L.rows[i]; if r and r.kind == "error" then
  print(r.mod, r.file, r.line, r.msg) end end`. Expect two rows: "#game" with no file, and "#console" console 2.
- Fix: smallest, if the game check shows the box's row every time: drop the `L.addError(tostring(err or "?"),
  "run")` on the failed branch of S.run (keep the compile branch) and let the box and F11 row be the one telling.
  If the run's row must stay (it is there at once, the box's a poll later), then the reader's change: in addError
  a "run" error with no frame takes `CONSOLE, "console"`, and a later box or F11 error from file "console" with
  the same message takes over that row instead of adding one. Either way cut a trailing
  " java.lang.RuntimeException" from the run's message.

### c26-B4 A print whose words hold "Exception" becomes an error row and a print row
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ConsoleLog.lua:115 (startsError), :706-746 (boxLine). Same file in main.
- Case: `print("MyMod: no Exception this time")` in a -debug game with the console log reading the box. Bare copy
  first: startsError is true on the bare word, openBlock. The prefixed copy "LOG  : Lua f:N> ..." is no error
  piece and does not go on with an error, so closeBlock makes an error row (Game, no file, the print's words),
  then the copy itself starts with LOG, fails startsError, finds no twin (the bare copy never went through
  twinOf) and is added as a print row. Prefixed copy first gives the same two rows. From the scratchpad the
  prefixed copy is skipped by `expected`, the bare copy still makes the error row. Nothing guards it. Real mods do
  this: printing a pcall message prints "... java.lang.RuntimeException" (see B3).
- Game check: one run with -debug. Console window open, type `print("zed no Exception here")` in the game's
  console. Expect a print row and an error row from Game with the same words, and the error count up by one.
- Fix: the reader's narrowing at :115: `if not s:find("^LOG") and (s:find("%.[%w_%$]*Exception") or
  s:find("Exception thrown") or s:find("Exception:")) then return true end`. The game's own lines still match
  (they start with ERROR, a tab and "java." or "se.krka", or carry a dotted class). A printed pcall message with
  "java.lang.RuntimeException" in it still reads as an error and a print; to end that too, a one-line block whose
  LOG twin arrives within TWIN_MS should be dropped as a print.

### c27-B2 The dash does not come back when the interface is shown again from inside the car
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Dashboard.lua:2319-2323 (prerender), 2683-2691 (D.show);
  ZeD_WindowMenu.lua:383-399 (WM.showHud), 406-414 (the wrap). main: Dashboard 2266-2268, WindowMenu 373.
- Case: The reader's open question is settled: the engine does draw a panel shown while the interface is hidden.
  UIManager.render (javap) loops every element and calls render with no test of visibleAllUi (that flag is only read
  for the moodles, the speed controls and the paused text), so a dash made visible by D.show gets its prerender, hits
  2319 and hides itself at 2322. After that it has no prerender, and the only callers of D.show are OnEnterVehicle,
  OnSwitchVehicleSeat, OnGameStart and safe mode's enter (2804, 2823, 2826, 2827). ISUIHandler.setVisibleAllUI(true)
  shows only panels it hid itself, by name (ISUIHandler.lua:17-25); the dash was already hidden both times, so it is
  in no list; WM.showHud covers belt, watch and moodles only.
  Two ways in, not one: (1) controller: World wheel > View > Hide interface on foot, get in, the same slice again
  (ZeD_DpadWheels.lua:1414, 1870 calls toggleUI anywhere). (2) keyboard: Toggle UI away from any car, get in, Escape,
  Resume: the game's pause calls setVisibleAllUI(true) (MainScreen.lua:1726) and ZeD's wrap then sets allUIVisible
  true (WindowMenu 412), so the whole interface is back except the dash. It stays away until a seat change or out
  and in. Rare (hiding the interface, then driving), so C.
- Game check: one run. On foot: `ISUIHandler.toggleUI()`. Get into the driver's seat. `ISUIHandler.toggleUI()` again.
  The belt and moodles are back, no dashboard: `print(ZeD.Dashboard.getInstance(0):isVisible())` prints false while
  `getPlayer():getVehicle():isDriver(getPlayer())` is true. The game's own dash is not shown either.
- Fix: at the end of WM.showHud: `local D = ZeD.Dashboard; if D and D.show then for pn = 0, 3 do local p = getSpecificPlayer(pn); if p and p:getVehicle() then pcall(D.show, p) end end end`
  (D.show already tests safe mode, the local player and the driver's seat).

### c27-B3 The dash's climate buttons turn the heater on in a car with no key in and the engine off; the heater key refuses the same
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Dashboard.lua:677-688 (ACT.heat, def, ac, fanup, fan), 618-628 (_sendHeater),
  1716-1724 (_hitEnabled), 2587-2600 (_fire), 2742-2750 (heaterAllowed, used only at 2759). main: 580-584, 627-638;
  main has no heaterAllowed, its D.heater tests `v:isEngineRunning() or v:isKeysInIgnition()` inline at 2681.
- Case: Parked car, engine off, no key in the lock, heater off. Click the plate's heat control: every climate hit in
  DashPx.lua carries only `needs = "hasHeater"`, _hitEnabled (1718) answers true, _fire tests only the driver and the
  game speed, ACT.heat calls `_sendHeater(chr, v, true, 8)` and the server sets active = true with no test of its own
  (VehicleCommands.lua:59-67). The heater key in the same seat says "needs key" and sends nothing (2759-2762), and
  the game's window grays Turn on (ISVehicleACUI.lua:60-67). No guard found anywhere on the plate's path. Effect on
  the world is small: the heater heats and draws the battery only with the engine running (Vehicles.lua:596, 615),
  and the game itself lets a heater stay on after the key comes out. So: two ways to one switch disagree, and a
  mod's own rule (Autotsar Trailers, through updateButtons) is skipped by the plate.
- Game check: one run. Sit at the wheel with no key in and the engine off, click the heat button on the plate:
  `getPlayer():getVehicle():getPartById("Heater"):getModData().active` is true. Turn it off, press the heater key:
  the "needs key" words over the head and active stays false.
- Fix: move `local function heaterAllowed` above `_sendHeater` (it is declared at 2742, after its new user; a later
  local is nil there) and start _sendHeater's send with
  `if on and not wasOn and not heaterAllowed(v, chr) then if HaloTextHelper and HaloTextHelper.addBadText then pcall(HaloTextHelper.addBadText, chr, getText("UI_Vehicle_HeaterNeedKey")) end; return end`.
  On main use the inline engine-or-key test in the same place.

### c27-B4 A notes index that cannot be opened once is read as "no notes", and the next save writes the index without them
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_DeskNotes.lua:66-68 and 81-84 (readLines), 143-160 (N.list), 163-167
  (writeIndex), 178-184 (freeId), 213-222 (N.create), 313-341 (N.pasties), 355-365 (N.newPastie);
  42/media/lua/shared/ZeD/GameCompat.lua:149-156 (C.fileReader).
- Case: The logic holds. The game's ModStorage.reader (javap) returns null both when the file does not exist and when
  opening it throws an IOException (it logs and returns null), and C.fileReader passes that on; a throw in the middle
  of a read also ends as nil (81-84). N.list then caches an empty list for the session (146, 159). The first
  N.create takes freeId() = 1, writes ZeD_desk_note_1.txt over the old note 1's words (218) and writes an index of
  one note (222); each later new note overwrites the next id. For Pasties the read-nil branch writes an empty list at
  once (340) and N.newPastie empties the slot's file (364). An empty pasties desk is not at risk (writePasties leaves
  a file with one line break, which reads as a list, not nil). What I could not find is a way a player meets it: the
  open has to fail at the one first read of a session (an exclusive lock or a disk error), and with a lock still
  held the write would fail too. Lost notes if it happens, so worth the guard, but no known trigger: C.
- Game check: not showable in one run by play. By Lua only (a stand-in for the failed open), at the main menu with
  two saved notes: `local N = ZeD.DeskNotes; local r = N.io.reader; N.reset(); N.io.reader = function() return nil end; N.list(); N.io.reader = r; N.create("x", "y"); N.reset(); print(N.count(), N.read(1))`
  prints `1 y`: the old note 1 is gone from the list and its words are overwritten.
- Fix: smaller than adopting orphan files: tell "absent" from "unreadable" and refuse to write over the second. In
  N.list, when readLines gives nil, ask the storage whether the file is there
  (`local ms = getModStorage and getModStorage(); local there = ms and ms:exists(N.INDEX_FILE)`, in a pcall); if it
  is, set `N._unread = true` and return an empty list without caching it (the next call reads again). N.create,
  N.save, N.rename and N.delete return `nil, "write"` while N._unread is set (the notepad already shows "write
  failed" for that). The same flag for the pasties file before line 340 and in N.newPastie. The reader's adopt-the-
  orphans change also works and covers a deleted index, at more lines.

### c27-B5 N.freshName can answer a name longer than NAME_MAX; after a restart it is cut and two notes can share a name
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_DeskNotes.lua:196-202 (N.freshName), 216 (N.create), 135 and 153 (the cut on
  read); ZeD_MainMenuNotes.lua:731 (save), 773-776 and 796 (a new page's rename).
- Case: New page in the notepad, Rename to a 32 character name X (free, so 775 passes; the page is not in the list
  yet). Before saving, rename another note to X in Documents (allowed: N.taken sees no X). Save: N.create(X) ->
  cleanName keeps 32 -> N.taken(X) true -> N.freshName(X) returns X .. " 1", 34 characters, with no cut (201). It is
  stored and written to the index at 34. Next launch: N.list -> cleanName cuts to 32 and trims (135) -> X. Two notes
  named X; N.taken is not asked on read. Same with 31 characters (33 cut to 32, the trailing space trimmed). A
  recovered draft whose name another note took meanwhile goes the same way (707, 731). Words are safe (notes go by
  id); the fault is two equal names, and a name over NAME_MAX for one session.
- Game check: one run by Lua at the main menu:
  `local N = ZeD.DeskNotes; local x = string.rep("a", 32); N.create(x, "1"); local n = N.create(x, "2"); print(#n.name); N.reset(); for _, m in ipairs(N.list()) do print(m.id, #m.name) end`
  prints 34, then two notes of 32 with the same name.
- Fix: in N.freshName, after the "Untitled" fallback:
  `if #word > N.NAME_MAX - 3 then word = string.gsub(string.sub(word, 1, N.NAME_MAX - 3), "%s+$", "") end`
  (assigned to the local, so gsub's count is dropped; " 25" is the longest tail with MAX 24).

### c28-B1 The pad's PvP switch cannot be reached in split screen
  CONFIRMED  grade C  lines: both
- Where: ZeD_DpadWheels.lua:1345-1350 (serverSlice), 1363 (its use), 1956-1964 (H.safety), 336-341 (addEntry), 59-60 and 150 (the game's TogglePVP slice filtered out of modSelect). Stable line: 1269.
- Case: split screen, two players, no server. Player.canToggleSafety() answers true (the game's client/Player/Player.lua:30-36, getNumActivePlayers() > 1), so H.safety returns { detail, run } from its `not isClient()` branch. serverSlice then sets `e.off` to "On a server only." because `not isClient()` is tested first, and addEntry adds an off slice with no command (line 340). The game's own PvP slice is on its Select wheel, which ZeD replaces for this player and filters (COMMANDS.TogglePVP). Nothing stops it.
- What narrows it (why C, not B): only players who have ZeD's wheels lose the slice. By default that is player one alone (ZeD.windowsFor, Atoms.lua:2149-2152); players two to four keep the game's Select wheel with its PvP slice, and co-op PvP is one switch for all (IsoPlayer.setCoopPVP). The keyboard's safety key also still works (ISEquippedItem.onKeyPressed calls Player.toggleSafety). So the switch is lost on player one's pad only, or on every pad with split view on.
- Game check: one run, no second pad needed. In the console: `local o = getNumActivePlayers; getNumActivePlayers = function() return 2 end; local r = ZeD.DpadWheels.B.social(getPlayer(), 0); getNumActivePlayers = o; print(r[7].name, r[7].off, r[7].run ~= nil)`. Wrong now: off is "On a server only." while run is there. (Entries 1-4 are the emote groups, 5 Shout, 6 Chat, 7 Safety.)
- Fix: do not use the reader's line as written: H.players returns a run off a server too (line 1978-1985 has no isClient test), so "no run means server only" would turn the Players slice on in single player. Mark the one helper instead: in H.safety's `not isClient()` branch add `here = true` to the returned table, and in serverSlice write `if not isClient() and not (h and h.here and h.run) then e.off = tr("UI_ZeD_Wheel_ServerOnly")`.

### c28-B2 The Tabs ring drops every tab past the eleventh, without a word
  CONFIRMED  grade C  lines: both
- Where: ZeD_DpadWheels.lua:43 (MAX_INNER = 11), 361-375 (showLevel, the cut at 368), 1110-1127 (C.tabs). Stable line: 291.
- Case: C.tabs gives one entry for every tab in ZeD_CharacterWindow.TABS that has no wheelHide answering true, off tabs included. Single player: 8 base tabs (ZeD_CharacterWindow.lua:968-981) + Cooking = 9. With Evolving Traits World, the traits as skills mod and SPNCC on (each calls ZeD_CharacterWindow.addTab; all three files are on the stable line too) that is 12; on a server the Server tab makes it one more; on 1.2 every other mod's character page adds one (ZeD_ModPages.lua:167-212). showLevel stops at 11 with no word, so the tabs last in the list are not on the ring. Mod tabs are put in with `after`, so the ones pushed off the end can be ZeD's own (Radio, Cooking). Nothing else trims or pages the list (MAX_INNER is read only at line 368).
- Why C: it needs three or more tab-adding mods on at once, and the tab is still one press away on the window's own rail. With whole collections on 1.2 it gets more likely.
- Game check: one run. Console: `for i = 1, 4 do ZeD_CharacterWindow.addTab({ id = "t" .. i, label = function() return "T" .. i end, group = 2, iconName = "craft-tab-white", render = function() end }) end; print(#ZeD.DpadWheels.C.tabs(getPlayer(), 0))` prints 13; D-pad left, Tabs: the ring shows 11 and Back.
- Fix: in showLevel, when an inner level has more than MAX_INNER entries, leave the off ones out first; if it is still over, put a "More" slice as the eleventh whose sub is the rest: `{ name = tr(...More), sub = function() return rest end }`.

### c28-B3 "Done: hair is now ..." shows after a cut that did not happen
  CONFIRMED  grade C  lines: both
- Where: ZeD_HairBeard.lua:748-767 (watchBusy), 722-741 (HB.run), 743-746 (HB.stop), 1889 and 1948 (the Stop button). Stable line: 708-727, the same code.
- Case: scissors in the bag, Identity tab, pick a cut, press the button: HB.run queues ISCutHair and sets st.busy. Press Stop while it runs: ISTimedActionQueue.clear empties the queue. Next frame watchBusy sees `queueHas(p)` false with `b.seen` true, clears st.busy and writes st.done = "Done: hair is now <the hair as it still is>" in the green tone (line 1787). The game's ISCutHair:stop changes nothing (shared/TimedActions/ISCutHair.lua:25-31); the change is made in `complete`. No test of whether anything changed sits between. The same line shows when the action is knocked off by a hit or a move, and "Done: <spot> is on" shows 400 ms after a make-up row whose item is gone (ZeD_MakeUp.lua:185 returns without queuing).
- Why C: the style named is the true one, only the word "Done" is false. The reader's server case (the old style named after a real cut) would make it B there, but I could not check it without a server.
- Game check: one run. Give scissors (`getPlayer():getInventory():AddItem("Base.Scissors")`), open the Character window's Info tab, pick a shorter cut, press Cut, press Stop at once. Look for the green "Done: hair is now ..." line with the hair unchanged.
- Fix: in HB.run, `local hv = p:getHumanVisual()` and add `was = (r.part == "beard") and hv:getBeardModel() or hv:getHairModel(), wear = r.mk and r.mk.wear` to st.busy. In watchBusy after `st.busy = nil`: for hair and beard, when the model read now equals `b.was`, skip the Done line (still clear `win._identityCache` and call refresh); for make-up, write the line only when an item of full type `b.wear` is worn.

### c28-B4 Which weapon stands for its kind on the wheel depends on the bag order
  CONFIRMED  grade C  lines: both
- Where: ZeD_DpadWheels.lua:1003 (H.weapons). Stable line: 925.
- Case: two axes in the main inventory. Axe A in hand, condition 3, earlier in the list; axe B, condition 10, later. Pass 1: k.item = A. Pass 2: `p:isEquipped(B)` false, `10 > 3` true, so k.item = B: the slice shows B with no "In your hands" words and a press equips B. With the two the other way round in the bag, pass 2 has `p:isEquipped(A)` true and the slice is A. The test for the held one is made only on the item at hand, never on the one already kept, so the answer follows the bag's order. No sort or second pass corrects it (the sort at 1010 orders kinds, not the pick within a kind).
- Game check: one run. Console: `local p = getPlayer(); local inv = p:getInventory(); local a = inv:AddItem("Base.Axe"); a:setCondition(3); p:setPrimaryHandItem(a); local b = inv:AddItem("Base.Axe"); for _, e in ipairs(ZeD.DpadWheels.H.weapons(p)) do print(e.name, e.detail, e.item == a) end`. Wrong now: the axe line prints false and no "In your hands".
- Fix: the reader's line holds: `if p:isEquipped(it) or (not p:isEquipped(k.item) and it:getCondition() > k.item:getCondition()) then k.item = it end`.

### c29-B2 The hint strip's hook removes the corner prompts of windows that supply their own
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_HintStrip.lua:380 (H.replacing), :386-390 (the ISButtonPrompt.prerender wrap), :183-192 (showing).
- Case: the game's prerender (ISButtonPrompt.lua:11) keeps drawing when the focused window has overrideBPrompt, then fills A, B, X, Y, LB, RB from the window's get...Prompt functions (:27-43). The wrap returns before that whenever the strip is not Off, safe mode is off and the player is on a pad, and the strip itself shows nothing while any window has the pad (showing, getFocusForPlayer ~= nil). Nothing in the mod reads overrideBPrompt (grep: none). Windows of the game that have both the flag and the prompt functions: ISRadioWindow (and its RWM panels) and ISSearchWindow. ZeD routes both away in normal play (Overrides/RadioWindow.lua:119-131, Overrides/Wheels.lua:243-251), so the case a player meets is narrow: a radio or TV the mod hands to the game's window on purpose (RadioWindow.lua:85-110 modsOwn: Multi-VHS TVs, 3D Working TVs and Radios, True Music), or the fallback when ZeD's route answers false (WorldRoutes.lua:275-299). There the game's radio window comes up on a pad with no "Hotkey: ..." and Close prompts. The reader's list also names ISBaseEntityWindow, ISBuildWindow and ISHandcraftWindow: those set the flag but have no isValidPrompt, so the game would only draw the stale world prompts under them; hiding those is no loss.
- Game check: needs a pad (or the pad stand-in the QA scripts use) and a radio in hand; one run. With the strip on Always: `ISRadioWindow._zedRoute(getPlayer(), getPlayer():getPrimaryHandItem())` (the kept game function) opens the game's radio window with the pad's focus; the bottom corners show no prompts. Set the strip to Off and open it again: the prompts are there. With one of the three mods on, the same shows at a set in a room without the Lua call.
- Fix: in the wrap, before the H.replacing test: `local f = self.player ~= nil and getFocusForPlayer(self.player); if f and f.overrideBPrompt and f.isValidPrompt then return _pre(self, ...) end`. (With isValidPrompt in the test the entity windows stay as they are today.)

### c29-B3 Hidden facts: a character with First Aid 10 can never open the infection odds page
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_HiddenFacts.lua:37-41 (F.KINDS.medical), :76-86 (readToTheEnd), :89-100 (F.has), :131-146 (the ISReadABook.perform wrap); header :19-20.
- Case: the page opens by md.ZeD_Finds.medical (set only in the perform wrap) or by the character's read pages for one of the five volumes. The game stops an outgrown book: ISReadABook.lua:50-59, `getMaxLevelTrained() < perkLevel + 1` sets the character's pages for it to 0 and calls forceStop, so perform never runs; the context menu also blocks it (ISInventoryPaneContextMenu.lua:1068). Volume V is LvlSkillTrained 9, NumLevelsTrained 2 (literature.txt), so its top level is 10 and 10 < 11: at First Aid 10 all five volumes are outgrown. A character who reaches First Aid 10 without having finished a volume while it still counted (or who starts there by a mod or admin) can not open the page under Find first. Rare, and the setup's "Always" opens it, so not stuck for good: grade C. A character who finished any volume earlier keeps the page (the mark is in mod data). The header's "volume I can be read by any character" is wrong from First Aid 2 up (volume I tops out at level 2), but those characters can read the volume for their level.
- Game check: one run, a throwaway character, hidden facts on Find first. `local p = getPlayer(); for i = 1, 10 do p:LevelPerk(Perks.Doctor) end; p:getInventory():AddItem("Base.BookFirstAid5")`. Read is refused on the book; `ZeD.Finds.has("medical", p)` stays false and the guide's Zombie Attacks topic keeps the "find first" row.
- Fix: in F.has, after the readToTheEnd line: `if kind == "medical" then local ok, lv = pcall(function() return p:getPerkLevel(Perks.Doctor) end); if ok and lv >= 10 then return true end end`. Correct the header line. (Whether a First Aid 10 character should get the page without a book is the director's call; the code change is the three lines.)

### c29-B4 In memoriam: a reports file that fails to read once is replaced by the next death
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_InMemoriam.lua:191-208 (readLines), :227-239 (IM.list), :255-263 (IM.add), :210-224 (writeAll), :505-513 (IM.record).
- Case: readLines answers nil both for "no file" and for a read that failed, and IM.list turns either into `_list = {}`, kept for the whole Lua session. IM.add then puts the new report first and writeAll rewrites the whole file, so the older reports go. What makes a read of an existing file fail: ModStorage.reader catches the IOException and answers null (javap, exception table 15-40 -> 41), which on Windows is another program holding the file without sharing it (a backup or virus scan) at the moment of the first IM.list; or a readLine that throws part way (readLines :204-207 drops everything read so far). I found no flag, no existence test and no second read anywhere on the path. The trigger is outside the game and I could not make a case from a player's own action, hence C; when it does happen the loss is every earlier report (up to 100).
- Game check: not showable in one run as a player would meet it. The mechanism shows with the sim hook the file documents (:28): `local IM = ZeD.InMemoriam; local r0 = IM.io.reader; IM.io.reader = function() return nil end; IM.reset(); print(IM.count()); IM.io.reader = r0` prints 0 with reports on file; a death (or IM.add) before the next IM.reset would then write only the new one. Do this only on a copy of ZeD_InMemoriam.txt.
- Fix: remember that the first read found nothing and read once more before the first write. In IM.list set `IM._blank = (readLines(...) == nil)` (keep the lines in a local first); at the top of IM.add: `if IM._blank then _list = nil; IM._blank = nil end` before `local list = IM.list()`. One extra file probe per death at most.

### c29-B5 The log's wait mark is cleared by a late refusal of an older read
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Log.lua:44-56 (Lm.ask); the caller 42/media/lua/client/ZeD/ZeD_LogCards.lua:449-456 (P.refused), :472-487 (tick); 42/media/lua/client/ZeD/ZeD_Tickets.lua:80-92 (C.requestOn), :841-858 (expire, REPLY_MS).
- Case: the callback closes over cb only, not the qid. Read 1 goes out and is never answered (the comment at ZeD_LogCards.lua:44 says the server's general limit drops reads past 2 a second). Ten seconds on (LIVE_MS = 10000) or on a filter change, read 2 goes out and its page arrives: Lm.waiting = nil, the page shows. Then read 1's timeout fires in expire with { ok = false, err = "fail" }: the stale callback sets Lm.waiting = nil again, bumps, and P.refused clears card.sentKey and flashes the "fail" error on a card whose page is current, then the read is asked once more. If read 2 is still on its way the wait mark goes early. After Lm.close a late refusal still bumps Lm.seq; the card's own guard (st.card ~= card) stops the rest. Needs a multiplayer server with the server part and a dropped or slow read: rare, and the result is a stray error flash and one extra read.
- Game check: not showable in one run (needs a dedicated server with the server part and a read that goes unanswered).
- Fix: as the reader wrote: `local mine = Lm.qid` after the increment at :47, and in the callback `if a.ok == false and mine == Lm.qid then ... end`.

### c29-B6 Health part lines: the game's debug stiffness lines are taken for a mod's lines
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_HealthPartLines.lua:70-77 (write), :38-48 (gamesOwn). The file is not on main.
- Case: with ISHealthPanel.cheat on (ISHealthPanel.lua:5: only with getDebug()) the game's own function draws "- (Debug - HAS NO EFFECT ON THE PLAYER!)12.3/100" (:716), "- (Debug) 12.3/100" (:724) and the DebugInvisibleStiffness line with a number after it (:728). write strips the "- ", gamesOwn finds no exact match and no " (" inside the text, so each is kept as a mod's line. The five-space test at :72 covers the cheat's other numbers but not these three. Only in debug mode, only with another mod's doDrawItem in place, only on a stiff body part: a player never meets it.
- Game check: one run but it needs -debug and a mod that replaces ISHealthBodyPartListBox.doDrawItem (Viewpoint Clean UI or The Only Cure), then a stiff part (exercise fatigue): the Health tab's detail for that part shows a "(Debug ..." line. Not worth a run of its own.
- Fix: in write, after the gsub: `if s:sub(1, 6) == "(Debug" or s:find("/100", 1, true) and s:find(getText("IGUI_health_DebugInvisibleStiffness"), 1, true) then return end`; or leave it.

### c30-B1 A letter waiting in the Outbox shows "nil" as its header
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MailCards.lua:162 (P.who at :59); Outbox letters made without `from` at ZeD_MailStore.lua:313 and loaded without it at :217; drawn at ZeD_TicketCards.lua:2236 (D.drawMsg draws it.who as it comes).
- Case: nothing stops it. A letter stays in the Outbox whenever M.drain returns early or stops (ZeD_Mail.lua:199: the dial-in refused or not done yet, another letter on its way; :219 after an "hour" or "frozen" answer). The Mail card lists it (:132-134), the row opens mlread with folder "outbox", and line 162 calls P.who(m) for both folders: m.returned is nil, m.from is nil, so tostring(nil) gives the text "nil" as the message block's name line. The To fact above it is right; only the name line is wrong.
- Game check: not showable in a single-player run (the Mail block needs a server that keeps mail). Fewest steps on a hosted game: write two letters back to back and open the second from the Outbox list while the first is on its way, or write one while the dial-in is refused. Without a server: in ZeDUI/tools/qa/mail_cards_sim.lua queue a letter with the dial-in off, build mlread's items for folder "outbox" and read the msg item's who: it is "nil".
- Fix: line 162: `B.msg(items, (card.folder == "outbox") and (M.user() or "") or P.who(m), m.text or "", "plain")`.

### c30-B2 "Fresh" tag on food that never goes off (cans, chips, anything without DaysFresh)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_LootCard.lua:79 (same line on main). Siblings with the same test: ItemFactsPanel.lua:290, ZeD_DpadWheels.lua:974.
- Case: nothing stops it. Java: Food.isFresh() is `isFertilized() or age < offAge`; InventoryItem's constructor sets offAge and offAgeMax to 1000000000 and scripting Item copies DaysFresh (default 1000000000) into it, so a food with no DaysFresh is "fresh" for good. Food.getName() adds the Fresh word only when offAge < 1000000000. Base.Crisps has no DaysFresh in media/scripts/generated/items/food.txt, so LC.facts gives it the green Fresh tag. The Stale arm on the next line already has the guard. It is common (every tin, crisps, any food that never goes off), but the tag misleads nobody about what to eat, hence C and not B.
- Game check: one run, no clicks: `ZeD.LootCard.facts(instanceItem("Base.Crisps")).tags[1][1]` returns the game's "Fresh". By eye: spawn Base.Crisps, hover it, the loot card shows a green Fresh tag while the game's own name for it has none.
- Fix: line 79: `elseif safe(item, "isFresh") and (safe(item, "getOffAge") or 0) < 1000000000 then`. Same guard at the two sibling lines.

### c30-B3 Controller: Back from a letter does not return to that letter's row
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MailCards.lua:103 (the id kept), :127 and :134 (the rows' ids); TC.back at ZeD_TicketCards.lua:1433-1458; stops get "tk:" .. c.id at ZeD_TicketCards.lua:2679.
- Case: nothing stops it. A letter's id is the server's own running number (ZeD_ServerMail.lua:380, md.nextId for the whole server); a row's id is its place in the list. Inbox with letters numbered 7, 5 and 2 at rows 1, 2 and 3: opening row 3 keeps from = "tk:ml:inbox:2", and Back runs D.focusId with that, which matches row 2, the wrong letter. Opening row 2 keeps "tk:ml:inbox:5": no row has it, Focus.focusSoon tries 60 ticks and drops it (FocusManager.lua:2786, :2820), and the controller is left wherever the rebuilt stops put it (the first row carries land), not on row 2. Returned letters all keep "tk:ml:inbox:0" and Outbox letters "tk:ml:outbox:c...", which never match. Breaks the pad rule that Back returns to where it came from.
- Game check: needs a server with mail and a controller, so not in a single-player run. On a hosted game with three letters in the Inbox: pad on the third row, A, B: the focus mark is not on the third row. Sim: in mail_cards_sim.lua compare the pushed card's from with the row's stop id.
- Fix: `function MC.openLetter(win, st, folder, m, i)` with `from = "tk:ml:" .. folder .. ":" .. tostring(i)`, and pass i from the two rows' run functions (:127, :134).

### c30-B4 The same letter can be reported more than once (the server stops at five)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MailCards.lua:243 (the only use of `reported` in v12/42 and ZeDUI/tools, by grep); P.reportWhy at :213-219.
- Case: the mark is written and never read, so the Report button stays live after a report and a second press files a second ticket for the same letter. The reader's "again and again" is too strong: the server caps it. t_new is limited to one a minute per player (ZeD_TicketProto.lua:50 NEW_MS = 60000, ZeD_ServerTickets.lua:470) and refuses past five open tickets per player (:487, OPEN_PER_PLAYER = 5). So at most five duplicate reports, a minute apart, and they use up the player's own five tickets. Small.
- Game check: needs a server with ZeD's server part; not in a single-player run. Report a letter, wait a minute, the Report button is still live and files another.
- Fix: in P.reportWhy, after the first test: `if m.reported then return tr("UI_ZeD_Mail_Reported", "") end` (or a word of its own); to outlast a reload the mark would also need a field in MS.save and MS.load. Or delete line 243 if repeats are fine.

### c30-S7 A failed read of the mailbox index is taken as "no mailboxes"
  CONFIRMED  grade C (the loss would be grade A where met; the trigger is rare)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MailStore.lua:144 (`readLines(MS.INDEX) or {}`), :185-200 (MS.box makes number 1 and saves it), readLines :60-77; Java ModStorage.reader returns null both for a missing file and for an IOException on open.
- Case: nothing in the code stops it. If the index cannot be opened once, or is missing or cut short while the letter files are still there (a crash during writeIndex, a partial restore, a cleanup that removed one file), MS.boxes() gives a short or empty list and keeps it for the session. The next M.box() finds no mailbox, takes the lowest free number (1), and MS.save writes ZeD_mail_1.txt as an empty mailbox over another server's letters; writeIndex also drops the other mailboxes from the index. I could not find a way a player meets the failed open in normal use (Java opens files shared for reading), so the missing or short index is the likelier road, and still rare.
- Game check: not showable in a plain run. By hand on a throwaway profile: with letters in Zomboid/Lua/ZeD_mail_1.txt, delete ZeD_mail_boxes.txt, join a server with mail: ZeD_mail_1.txt is written over with only the header. In mail_sim.lua: swap MS.io.reader to return nil for the index, MS.reset(), call MS.box, read the file back.
- Fix: in MS.box, do not hand out a number whose file already holds something: `while used[n] or #(readLines(MS.fileOf(n)) or {}) > 1 do n = n + 1 end` (line 195). The reader's fix (tell "no file" from "read failed") does not cover the missing or short index.

### c31-B4 Desktop picker: a stencil inside the body's stencil when the window scrolls
  CONFIRMED  grade C (only when the picker scrolls; the picture differs from the reader's)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuDesktopPick.lua:172 and :192 (the body's stencil, only when `scrolls`), :112-115 (drawSwatch: the desktop, then its frame); 42/media/lua/client/ZeD/ZeD_MainMenuDesktops.lua:290-299 (tiled sets and clears its own); ZeD_MainMenu.lua:579-594 (drawTiles) and :609-631 (MM.drawGameArt, the video). Main: Desktops.lua:226-232, DesktopPick the same lines.
- Case: the nesting is real whenever the window is shorter than its content (a short tube, Large text; DK44). What it draws was read from the engine, not seen: in 42.23 UIElement.setStencilRect tests "equal to the current level", raises the level and increments inside the rect, and clearStencilRect lowers the level without putting the rect back. So the inner clip is the swatch cut to the body (nothing spills on the title bar: that part of the reader's entry is refuted by the bytecode), but after each swatch its rect is one level too high for the body's clip, so what is drawn over it next is cut away: the swatch's own frame (A.frame at :115, which lies inside the rect), and for the game's two pictures the dim (drawRect after the video or the tiles). Pattern, art, tiled flat and the two game swatches are hit; plain flats and pictures are not.
- Game check: one run. Options: font size Large (or a 1280 x 720 window) so the Desktop window scrolls, then Settings, Desktop... Look for swatches with no frame line and an undimmed painting swatch, and scroll a row half out at the top to check the title bar.
- Fix: in drawSwatch after the DT.drawChip / MM.drawGameArt lines: `if self._body then self:clearStencilRect(); self:setStencilRect(0, self._body.y, self.width, self._body.h) end` (the level goes to 0, the stencil is wiped, the body's clip is set fresh; _body is only set when the window scrolls, so set it before the loop as now).

### c31-B5 Join: moving the selection with the D-pad never asks for the server's details
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:1059-1072 (joyDir sets self.sel only); :195 (pick, the pointer's and A's path, calls onSelectInternetServer); :697-700 (only the first row is asked for when nothing is picked).
- Case: Steam on, controller, Public tab. The first row is picked by :699 and gets its details. D-pad down: sel is row 2, drawDetails (:844-848) shows row 2's server, but nobody called steamRequestServerDetails for it, and the answers are only written to m.selectedInternetServer (MultiplayerUI.lua:1695-1703, :1743-1759), which is still row 1. A Steam list entry carries name, players, ping, map, version, password and whitelist from its tags (GameServer.steamGetInternetServerDetails) but an empty description, no real mods list and no last wipe; those stay blank for every row reached by D-pad. A on a public row picks (which asks) and connects in the same press. Saved rows are not hit (refreshList asks for each saved server, MultiplayerUI.lua:907-909).
- Game check: one run with Steam and a controller. Join, RB to Public, D-pad down a few rows: the details pane keeps name and numbers but shows no description and no mods; click the same row with the pointer and they appear.
- Fix: in joyDir, where sel changes: `if self.sel ~= b.rowRef.key and b.rowRef.server then local m = mp(); if m then pcall(function() m:onSelectInternetServer(b.rowRef.server) end) end end` before `self.sel = b.rowRef.key`.

### c31-B6 Join: editing a saved account sets its sign-in kind to password
  CONFIRMED  grade C (rare)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:508 (`acc:setAuthType(1)` in the branch for an existing account). The game keeps the stored kind: ISMPEditAccount.lua:140-141 and :237.
- Case: no guard; the line runs on every edit. In 42.23 the game's form offers one kind only (ISMPEditAccount.lua:32), so every account it makes is kind 1 and the line changes nothing. It only bites an account whose row in the saved-servers database holds another kind (the authType column: kept from an older build, or set by another mod), which the game would leave alone and ZeD turns to 1 on a name or password edit.
- Game check: one run, with a saved account: `local a = getServerList()[1]:getAccounts():get(0); a:setAuthType(2); updateAccountToAccountList(a); MainScreen.instance.multiplayer:refreshList()`, edit that account in ZeD's Join and save, then `print(getServerList()[1]:getAccounts():get(0):getAuthType())` prints 1 (the game's own form leaves 2).
- Fix: delete line 508. Line 517 (a new account) stays.

### c31-B7 Join: after a save, the second of two servers on one address is not the one picked
  CONFIRMED in part  grade C (rare)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:493 (saveServerForm) and :526 (saveAccountForm) build the key without the "#n" that savedRows adds at :148-151. Refuted for :268 and :273: m:getServerFeatured (MultiplayerUI.lua:710-715) returns the first saved server on that address, and the first keeps the plain key, so those two are right.
- Case: two saved servers on 127.0.0.1:16261 (the database has no rule against it), A then B. Edit B, save: sel = "s:127.0.0.1:16261", which is A's key; A is shown as picked and the details pane shows A. For an account under B: sel = "a:127.0.0.1:16261:user" matches no row (or A's account of the same name), and drawList falls back to the first row (:697-700).
- Game check: one run. Add server "A" and "B", both 127.0.0.1 port 16261. Pick the second, Edit, change its name, Save. Wrong: the first one is picked.
- Fix: after m:refreshList() in both: `self.sel = nil; for _, r in ipairs(self:savedRows()) do if r.server == sv and r.kind == "server" then self.sel = r.key end end` (the list is rebuilt from the database, so match by `r.server:getID() == sv:getID()`; for the account form match kind "account", the server's id and the user name).

### c31-B10 Connect: the button reads Back while the game's still reads Abort
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:1244 (the band button's word) and :1263 (the B prompt), both by `c.connecting`. ConnectToServer.lua:364 sets connecting false at state "Connected" and :276 in OnConnected, neither renames the button; only :238-239 and :339-341 change both together.
- Case: the server accepts the connection; state "Connected" arrives while the world still loads. The game's button still reads Abort; ZeD's reads Back and the status square stops blinking. The press is the same either way (onBackButton, :197-201, leaves the server because isClient() is true). A word only.
- Game check: one run with a Lua line: connect to any address so the Connecting window is up, then `MainScreen.instance.connectToServer:OnConnectionStateChanged("Connected")`: ZeD's button says Back while `MainScreen.instance.connectToServer.backBtn:getTitle()` is still the Abort word. Seen for real only with a server to join.
- Fix: `local abortWord = getText("UI_coopscreen_btn_abort"); local aborting = c.backBtn:getTitle() == abortWord`, then use `aborting and abortWord or getText("UI_btn_back")` at :1244 and the same test at :1263.

### c32-B5 A folder's pane cannot be scrolled with a controller
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsFolders.lua:1029-1107 (drawFolderDetail). main: from 983.
- Case: the pane's only pad stops are its verbs, the label swatches and the Take out buttons, and those buttons are made only while in sight (1085-1090). The "in this folder" lines are plain drawing. No stop gets a scrollView (no padI0, no MM.panePad, unlike 2086, 2388, 2583), so ZeD_MainMenu.lua:2594 never scrolls this pane and there is no stick scroll in the menu. A folder of 40 mods: Down from the swatches leaves the pane; the rest of the list, the not installed ids below it and their Take out buttons cannot be reached by pad. Graded C because the same mods are the rows under the folder in the list on the left.
- Game check: one run with a pad. A folder of 40 or more mods, pick its row, go right into the pane, press Down: the pane does not move.
- Fix: `local padI0 = #self._specs + 1` at the top, and after line 1106: `MM.panePad(self, padI0, MM.paneView("mods:detail", vy, vh, self.dscroll, contentH, function(n) self.dscroll = n end), D, function(s) return s.paneStop or s.clipTop ~= nil end)`.

### c32-B6 X and Y on the file picker page run the load order's move
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:2672-2683 (joyX, joyY); move at ZeD_MainMenuModsOrder.lua:404-411. main: 2540-2549.
- Case: the test is page ~= "list", which takes in "picks". On the picks page move() swaps two entries of the self.order left by the last Load order visit and orderSelectAt sets focusId to "orow:N", a row this page does not have. Nothing is written (orderMoved is false off the order pages, and enterOrder builds the order again), so the player meets a lost focus mark. It cannot happen on 42.23: enterPicks is reached only through canPick, which needs P.canWrite(), and getModFileWriter is not in 42.23's GlobalObject (javap). Only on an older game (mod.info allows 42.17 and up), with a pad.
- Game check: not showable in one run on 42.23.
- Fix: in joyX and joyY: `if self.page == "order" or self.page == "maps" then if not self.pick then self:move(1) end return end` and `if self.page ~= "list" then return end`.

### c32-B7 A pasted preset can keep a blank mod id (not checked in the game)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:1166-1194 (pastePreset). main: from 1045.
- Case: the game's share text ends in a line break (ModSelectorModel.lua:374). UITextBox2.pasteFromClipboard puts the clipboard text into the one-line field unchanged (javap: no replace), and getText returns it. addSharedPreset splits on ";" (luautils.split) and keeps the last piece, the line break, as an id. presetIds (912-921) keeps it (a string that is not empty and not digits), so the pasted profile reads "1 not installed" with a blank line under it. It clears when the Mods screen is opened again: the saved file breaks at that id and the reader drops the stray line. ZeD's own copy (1158) ends in ";" with no line break, so only text copied from the game's own screen or from a post does it. Read, not run: the one point not seen live is the field keeping the break.
- Game check: one run. Lua: `Clipboard.setClipboard("T1:ModTemplate;\n")`, then Profiles, More, Paste, Ctrl+V, Add. The new profile shows one mod not installed.
- Fix: after reading txt: `txt = txt and (txt:gsub("%s+$", ""))`.

### c33-B4 An add-on's hidden row is hidden or shown depending on what was built earlier in the visit
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:457-492 (addonRows: showIf test at 465 runs before the marks at 472-479), :582-589 (Lite branch never calls addonRows), :598-604 (the addRows path), :811 (splitMods keeps a row unless r.zedOwn); row cache dropped only at ZeD_MainMenuOptions.lua:737, 856, 869.
- Case: ZeD-GUI: Loadouts on (owner "ZeDLoadouts", addRows of "loadouts" and "restock" with showIf = "loadouts"), Loadouts switch Off, Style Full. Options opens: G.build runs buildSetup; for "restock" addonRows returns at 465 without touching the Mods-page row, so r.zedOwn stays nil. modPages then runs splitMods over the same row objects: the "loadouts" row is skipped (zedOwn), "restock" is kept, count 1, so a "Loadouts" page appears under Mods holding Restock alone. Turn Loadouts On on ZeD setup: stateKey changes, the groups rebuild over the cached rows, Restock is marked zedOwn. Turn it Off again: addonRows skips it, the mark stays, and Restock is now on neither page until Apply, Discard or the next open. In Lite at the Vanilla preset neither row is marked, so both show under Mods; after a Full build in the same visit they do not. The result depends on history, which is the fault. Nothing guards it: the marks are set only inside the branch that builds the copy. Small: one add-on, one row, and the value itself is never wrong.
- Game check: one run with ZeD-GUI: Loadouts on. Options, look for a "Loadouts" page under Mods with Restock on it while Loadouts is Off; switch Loadouts On then Off on ZeD setup and look again (gone). Not showable without that add-on.
- Fix: in addonRows, move the marking above the showIf test: find the Mods-page row for `opt.element` first and set zedOwn, zedOwner, labelKey, zedTipKey, zedTip; then `if e.showIf and liveOf(...) ~= 2 then` skip only the copy. For Lite, call the same marking for rows with `e._owner` inside the loop at 585-589 if the director wants them off the Mods page there too (the note at 586 says the add-on's option is not ZeD's to hide, so ask before hiding).

### c33-B5 The picked mod can sit inside a collapsed separator when the load order page opens (and after Undo)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:137-139 (enterOrder: oSel = 1, focusId = "orow:1"); 42/media/lua/client/ZeD/ZeD_MainMenuModsSeps.lua:288-292 (a closed section's rows are not built), :651-655 (the only fix-up, inside sepOpenClose).
- Case: every mod filed under separators, no pinned-first mod (O.layout puts zone 1 first, ZeD_ModOrder.lua:727, so order[1] is a zone 2 mod only then), the first separator collapsed and kept. Open Load order: oSel = 1 names a mod with no row; the pane shows it, no row is lit, the pad's focus "orow:1" matches no stop, and Move up/down or the menu key act on a mod the list does not show. Seps has no enterOrder wrapper (grep). The Undo half is weaker than the reader says: orderSnap keeps sepSel (Order 295) and orderUndo restores it (316), so Undo only returns to this state when the page was entered in it.
- Game check: one run. Load order, New separator, move every mod under it (or just the first ones so nothing is above it), collapse it, keep the order, leave and open Load order again. Look for a mod's pane with no picked row. Lua: `w.oSel == 1 and w:orderView().byPlace[1] == nil`.
- Fix: a small helper `sepPickShown()` in Seps: `local x = self.order[self.oSel or 1]; local sp = x and (self.oZone[x] or 2) == 2 and self:sepGet(self.oSec[x] or 0); if sp and not sp.open and not self.oSepSel then self:sepSelect(sp.uid) end`; call it from an enterOrder wrapper (after the base) and at the end of orderUndo.

### c33-B6 An add-on group placed `after` a group that Lite leaves out is dropped in Lite, with no log line
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:540-559 (emitAddons), :582-589 (Lite branch, no emitAddons), :648 (the only emitAddons(grp[1]), in the else branch), :651.
- Case: an add-on calls ZeD.Options.addGroup { after = "UI_ZeD_Options_ZedChords", ... }. Style Lite: the Chords group takes the branch at 582 (G.LITE_HIDES) and emitAddons("UI_ZeD_Options_ZedChords") is never called; known[want] is true so the fallback to the default place (544-548) does not fire, and emitAddons(nil) only places groups whose want is nil. The group is on ZeD setup in Full and nowhere in Lite, with no log line. Same for after = "UI_ZeD_Options_ZedAdditions" at the Vanilla preset. No add-on on this PC does it (ZeD-Casualties' addGroup passes no such after; Loadouts uses addRows), so nobody meets it today.
- Game check: showable in one run only with a Lua call: Style Lite, then `ZeD.Options.addGroup { owner = "ZeD_UI", title = "Test", after = "UI_ZeD_Options_ZedChords", rows = { { "uiSounds" } } }` and open Options: no "Test" heading on ZeD setup; switch Style to Full and it appears. Otherwise not showable.
- Fix: add `if #addons > 0 then emitAddons(grp[1]) end` at the end of the Lite branch (after the loop at 585-589).

### c33-B7 Find never offers the twelve chord rows
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua:595 (chord rows, no zedOwn), :901 (`if p.setup then keep = r.zedOwn == true`); main: 595 and 840.
- Case: Style Full, Options, type "chord" (or a chord's action) in Find. On the setup page findRows keeps only rows with zedOwn == true; the twelve chord rows are plain tables without it, so none is offered, though their help text (ZeD_MainMenuOptions.lua:441-448) is in the haystack and, on 1.2, the section title is too (:897-902). Nothing else adds them (the hayOf closure at Options 1092 has no chord case). Whether leaving them out was meant is not written anywhere; the note at 884-886 ("a section's name finds all its options") says the opposite for 1.2. zedOwn is read only at OptionGroups 811 and 901, so marking the chord rows changes nothing else.
- Game check: one run. Options (Full), Find "chord": no row from Quick action chords is listed.
- Fix: at 595, `{ kind = "chord", chord = c, label = "", zedOwn = true }`.

### c34-B4 Rename trusts an answer about the new name from an earlier rename
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSaves.lua:415-427 (renameValid), 429-438, 440-458; Java LuaManager$GlobalObject.renameSaveFile.
- Case: Sandbox saves Alpha and Base2. Rename Alpha to Base: the last check kept is "Sandbox/Base", free. Pick Base2, Rename, drop the selection, Backspace once: the text is "Base", equal to `_renameChecked`, so the kept answer (free) is used and Rename lights up. Pressing it closes the field (446) and asks the game, whose rename is `Files.move` with no replace option inside a catch of IOException: it returns false, nothing is renamed or lost, and the page says nothing. Letter by letter typing always passes another text first, so it takes one edit step (a paste, one Backspace, a one-letter name). Reverse case (a freed name stays refused) the same way.
- Game check: one run with two throwaway saves, the steps above; look for a lit Rename that does nothing.
- Fix: `self._renameChecked = nil` in startRename and in the callbacks after rename and delete.

### c34-B5 Two mods' key bindings with the same label share one "changed" record
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua:393-398 (rowKey), 762-770, 772-776, 721-733; game MainOptions.lua:2960 (the label's name is the translated option name), ISLabel.lua:10.
- Case: two mods each with a key binding labelled "Toggle", keys G and H. snapshot writes both under "key:Toggle"; the second wins. isChanged on the first row compares G with H: a changed mark on that row and its page for good, and Back asks about 1 change whenever the game's changed flag is up. The same name match is used by discard at 836: a mod bind whose label equals a game binding's id (Map, Pause, Crouch) would take that game key on Discard. Needs such a pair of mods.
- Game check: not showable in one run without a test mod that adds two key bindings with the same label and different keys.
- Fix: `if r.kind == "key" then local e = r.entry; return "key:" .. (e.isModBind and tostring(e) or tostring(e.txt and e.txt:getName())) end`, and skip isModBind entries in the loop at 833.

### c35-B4 Remove make-up is done on the client only
  CONFIRMED  grade C  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MakeUp.lua:197-202` (the Remove row's `run`).
- Case: on a server, Remove calls `pl:removeWornItem(it)` and `pl:getInventory():Remove(it)` and nothing else. `IsoGameCharacter.removeWornItem` only calls `setWornItem` (javap: no network call). The game's Apply (`ISApplyMakeUp:complete`, lines 44-52) sends `sendRemoveItemFromContainer` and `sendClothing`. It is the game's own gap: `ISMakeUpUI:onRemoveMakeUp` (ISMakeUpUI.lua:114-120) does exactly the same two calls. I could not prove from reading what the server then does with its copy; that it keeps it is the likely result.
- Game check: not showable in one run (needs a server and a rejoin, or a second player looking).
- Fix: on a client, `sendRemoveItemFromContainer(pl:getInventory(), it)` before the Remove and `sendClothing(pl, loc, nil)` after (take `loc = it:getBodyLocation()` first). Test on a server before it ships.

### c35-B5 The danger list marks every row that starts with "Remove ", "Smash " or "Drop " and misses named rows in languages that put the name first
  CONFIRMED  grade C  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MenuGuess.lua:59-75` (`words`), `:80-90` (`nameIs`), `:94-100` (`G.DANGER`).
- Case: English. `getText("ContextMenu_Remove_GroundItem", MARK, MARK)` is "Remove ZeDGuessArg", so the key's prefix is "Remove ". `nameIs("Remove Battery", G.DANGER)` is true at line 86. `G.isDanger` then keeps the row from being landed on (115, 119, 135, 314) and from being remembered (287-289). Same for every row starting "Drop " or "Smash ". The game's English text has about 40 "Remove ..." rows. In German the two keys read "%1 fallen lassen" and "%1 entfernen": prefix "", skipped by the `~= ""` test, so they match nothing. The game's Lua uses neither `ContextMenu_DropNamedItem` nor `ContextMenu_Remove_GroundItem` (grep), so the keys only cost.
- Game check: one run. Right-click a flashlight with a battery, pick Remove Battery, put the battery back, right-click the flashlight again: the menu does not open on Remove Battery; `ZeD.MenuGuess._picks[0].map` has no entry for it.
- Fix: take `ContextMenu_DropNamedItem`, `ContextMenu_Remove_GroundItem` and `ContextMenu_Vehicle_Smashwindow` out of `G.DANGER`.

### c36-B7 Pad guest open of Messages reads the layout before the picked source is laid out
  CONFIRMED  grade C  lines: both
- Where: ZeD_MessagesWindow.lua:1028-1029 (openGuest); layout runs only in prerender (424); choose (177) does not lay out
- Case: a second controller presses A on its "plugged in" note, the window never opened before: `win._g` is nil, cardButtons() is {}, the zone stays "list", so one more A is needed to reach the note's buttons. Opened earlier on a source without buttons: the same. Opened earlier on one with buttons: it works by luck.
- Game check: needs a second controller; by script: `local jd=JoypadState.players[1] or {}`, `ZeD.Messages.pad(...)` then `ZeD.MessagesWindow.openGuest(jd, name)` on a fresh session and read `W.get(0).zone` ("list").
- Fix: before the test: `pcall(win.layout, win)`.

### c36-B8 Conflict scan lists mod folders by a lowercased path
  CONFIRMED  grade C (Linux and Steam Deck only)  lines: both
- Where: ZeD_ModScan.lua:174, 184-187 (dir from the lowercased path), 200
- Case: checked in the jar: listFilesInModDirectory(id, dir) joins getCommonDir and getVersionDir with dir as given and lists it with java.io.File; no case handling. For "media/lua/client/ISUI/X.lua" the scan asks for "media/lua/client/isui", which on a case-sensitive disk is not there, so `holders` never gets the path and a clash in any folder with a capital is not listed. The top folders client, server and shared still work. On Windows nothing is wrong.
- Game check: not showable on this PC.
- Fix: key by the lowered folder, keep the true one: `local rdir = shown[rel]:match("^(.*)/[^/]+$")`, `dirList[#dirList + 1] = { rdir, dir }`, list with the first, build `rel` with the second. (Two mods whose folders differ only in case would still miss one; rare.)

### c37-B4 A pinned book shows the copy's own page count, not what the character has read
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Pins.lua:217 (itemLine, "book"), called at :270; a book is any Literature with pages (:180).
- Case: the character reads Carpentry Vol. 1 (220 pages) to the end on copy A: ISReadABook:update sets the item's count and the character's count for the type (ISReadABook.lua:31-35). A second copy B has `alreadyReadPages` 0 (Literature's own field) until a read action is made for it (getDuration :450 copies the character's count onto the item). Pinned, copy B shows "0 of 220" in the accent color, while the game's list marks it read (ISInventoryPane.lua:2617 asks the character by type). The other way round, a copy another player finished shows as done to a character who never read it. The item's count also goes back to 0 on a re-read of a finished book (ISReadABook.lua:349-350).
- Game check: one run. Read a skill book to the end (or `getPlayer():setAlreadyReadPages("Base.BookCarpentry1", 220)`), then `getPlayer():getInventory():AddItem("Base.BookCarpentry1")`, right-click the new copy, Pin to title bar: the title bar says 0 of 220.
- Fix: pass the player: `local function itemLine(k, it, T, p)`, `local r = (p and p:getAlreadyReadPages(it:getFullType())) or it:getAlreadyReadPages() or 0`, and `pcall(itemLine, e.k, it, T, p)` at :270.

### c37-B5 Split view: players 3 and 4 get no pause glass and no "paused" line
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PausedLook.lua:205-209 (SLOTS2, PL.frame); ZeD.windowsFor at Atoms.lua:2149-2152 gives windows to indexes 1 to 3; PL.padHold :219 loops all four.
- Case: split view on (ZeD.splitWindows, only set by the test file ZeD_splitview_on.txt, Atoms.lua:2066-2078) and three or four local players, each part at least 960 x 600 design units. Pause: PL.frame places glass for index 0 (SLOTS) and index 1 (SLOTS2) only; the windows of indexes 2 and 3 get no glass and no "paused" line. Nothing else covers them.
- Game check: not showable in one run (needs the test file, three controllers and a screen large enough for three parts).
- Fix: build the pairs in a loop for n = 1, 3 with keys `"_glassP" .. (n + 1)`, `"_wglassP" .. (n + 1)` and their kids keys, each `get = function() return charWin(n) end` and `worldWin(n)`; or say at :204 that only two players are covered.

### c37-B6 Chrome badge at scale 2 or more takes the wrong shading rows (latent)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PixelParts.lua:796 and :865; CHROME_ROWS :726; rows are indexed by the glyph's own row, `rowTones[r[2] + 1]`, at :777 and :856.
- Case: latent. Face "57" at scale 2 asks `CHROME_ROWS[14]`, gets nil, falls to the 5-row tones: rows 1 to 5 take { 8, 7, 6, 6, 5 } in place of { 8, 8, 7, 6, 6 } and rows 6 and 7 take tone 6 in place of 5 and 4. The 3 x 5 faces are right at any scale only by the fallback. Every "chrome" caller is in DashPx.lua (:104, :221, :975, :1059, :1079, :1161, :1182) and all are scale 1, and P.fit only steps a scale down, so no player sees it today.
- Game check: not showable in one run (no design asks for it).
- Fix: `CHROME_ROWS[P.fontHeight(font)] or CHROME_ROWS[5]` at both lines.

### c38-B3 Put things back: a thing goes back into a container the player has walked away from
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PutBack.lua:176-187 (queueBacks), 210-218 (PB.release), header 17-20 and the comment at 208-209
- Case: the game's check has no reach test in single player. ISInventoryTransferAction:isValid (client/TimedActions/ISInventoryTransferAction.lua:11-127) only tests the containers through getContainers when isTransferIntoVehicleSeatFromOutside is set (18-31, set at 859); otherwise item, isExistYet, room and allowed-item tests. ISTransferAction.lua has no distance test either. So a move back queued from anywhere lands. Longest case: Read map on a map lying in a crate (the run is held, _zedBackLater), walk off with the paper up, fold it: PB.release queues main to crate and the map goes into the crate from where the player stands. The header's "out of reach: it stays on you" is not true in single player. Nothing is lost, the thing lands where it came from, hence C. What a server does with such a move was not checked.
- Game check: one run, Put things back on. Put a map in a crate, Read map from the crate, walk 15 tiles with the paper up, fold it: the map is in the far crate. Or directly: `ISTimedActionQueue.add(ISInventoryTransferAction:new(p, item, p:getInventory(), farContainer))` from across the room succeeds.
- Fix: in queueBacks skip a move back when src is not carried (`not src:isInCharacterInventory(chr)`) and its square (`src:getSourceGrid()`, or the vehicle's square for a part) is more than about 4 tiles from the player; correct the header sentence.

### c38-B4 Put things back: something the player grabbed mid-run can be filed into the wrong container
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_PutBack.lua:156-160 (fresh), 77-80 (only _zedApart moves are noted as incoming), 87-89
- Case: Put things back on. Player picks Grab on two items (ZeD's own menu adds the game's unmarked Grab: ContainerControls.lua:1602-1604), and while those transfers wait, right-clicks food in a fridge and eats it all. The eat run is made at that tick with run.before = the inventory now (the two grabbed items are not in it yet). Queue: grab A, grab B, food in, eat. At the eat's end the food has no container (gone = 1), and A and B are in main, not in before, not in run.moved, not in PB.incoming (Grab is not _zedApart): fresh = {A, B}, two or fewer, so both are queued into the fridge. They are noted in PB.carried at line 88 but the fresh test does not look there. Needs a game Grab still pending when a use-up action is queued from a container, and the setting is off for a new player, hence C; the items are in a container in reach, not lost.
- Game check: one run, Put things back on. Two items on a shelf, a food in the fridge. Grab both by the context menu's Grab, and before they land right-click the fridge food, Eat all. After eating, the two grabbed items walk into the fridge.
- Fix: in the fresh loop also require `not PB.carried[item]`, and in PB.noted remember any ISInventoryTransferAction into the main inventory that is not part of a run with a main action as incoming (not only _zedApart ones).

### c38-B5 Prompt: a long question or rich yes/no text pushes the answers off the screen
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Prompt.lua:792-817 (bodyH from the wrapped lines, no cap), 962-963 (h and the answer band from bodyH), 987-991 (only the position is clamped)
- Case: question, note and rich yes/no kinds wrap the text to at most 400 px wide and set bodyH = lines times line height. With about 45 or more lines at 1080p, h is taller than the screen; ny is clamped to the top margin, so the answer band (g.foot at tbH + bodyH) is below the screen edge. Only the plain rich kind (830-838) has a height cap and scroll. The game's own questions are short; this needs another mod's wall of text. The keys still answer.
- Game check: one run. `local m=ISModalDialog:new(0,0,300,100,string.rep("word ",700),true,nil,nil) m:initialise() m:addToUIManager()`: the Yes and No buttons are off the bottom.
- Fix: cap msgH at `sh - tbH - footH - helpH - 2*margin - padT - padB`; when the text is taller, lay it out through the scrolling branch at 818-838 (same cap, same bar) and keep the yes/no answers.

### c38-S4 Save access: the row to delete is picked now and used a moment later
  CONFIRMED  grade C in play (the result is grade A when it fires)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SaveAccess.lua:269-275 (selectRow sets lb.selected now), 303-319 (delete), 370-377 (chooseMods), 379-385 (showFolder), 94-103 (reread, pending); ZeD_GameCall.lua:81-94; the game's LoadGameScreen.lua:444-464 and 753-773, ISScrollingListBox.lua:340-345
- Case, traced: on 42.23 SA.delete picks the row at once and hands the game's onDeleteModalClick to a button that the engine runs at the next interface tick. From the jar: UIManager.update moves toAdd to the end of the list at its start, Lua update functions run only on a tick (100 ms apart, UIManager.doTick, tested in UIElement.update), and updateUIElements walks the list first to last, so queued calls run in the order they were asked. onDeleteModalClick deletes `listbox.items[listbox.selected]` as it stands then. Two things can change the selection between the pick and the delete, both only when queued ahead of it: (1) a list read still waiting (pending true): setSaveGamesList runs listbox:clear(), which sets selected = 1, and refills the list in getFullSaveDirectoryTable's order (newest changed first, from the jar: sorted by lastModified, reversed). The delete then removes row 1: the most recently played save, not the one confirmed. (2) an earlier delete still waiting: the game sets selected = 1 after it, so the second delete also takes row 1 of what is left. A read asked after the pick runs after the delete and does no harm. Nothing else touches the selection: the game's Load screen is hidden (MM.redirect), so its key handler returns, and ZeD's read listeners never call selectRow.
- What has to happen in play: a read is only pending from the moment it is asked until the next tick, 100 ms at most, and it is asked by Load opening (onShow, readSaves), the menu coming back (MM.refresh), a rename, player pick or delete finishing (afterRead), or the rename field's name check. The delete needs Delete then a confirm (two presses: the Delete key then Return, or two clicks) inside that 100 ms; case (2) needs Return, Delete, Return inside one tick. A hand cannot; a script, a macro or a long stall right as Load opens can. The same holds for Choose mods (the newest save's mod list opens and can be saved over) and the folder button.
- Game check: not showable by hand. By one console line at the main menu on 42.23, with two throwaway saves, B the older: `ZeD.SaveAccess.forget() ZeD.SaveAccess.keys() ZeD.SaveAccess.delete("Sandbox/B", print)`: the newer save goes and B stays. The same three calls could be added to ZeDUI/tools/qa/gamecall_sim.lua beside line 332 to show it with no game (not tried).
- Fix: in SA.delete after the direct try: `if SA._deleting then if done then done(false) end return end` and `if pending then SA._once = SA._once or {}; SA._once[#SA._once + 1] = function() SA.delete(key, done) end; return end`; set `SA._deleting = true` before GameCall.call and false first thing in its done. In chooseMods and showFolder the same `if pending` line.

### c39-S2 A mod's column button hidden by the belt can miss the list that shows it again
  CONFIRMED  grade C  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_SideButtons.lua:266-275 (state: hides the mod's button, adds it to the list only `if list`), Overrides/ScreenIcons.lua:43 (hideButtons makes a new list from the game's eight) and :72-77 (showButtons). ZeD_SideButtons.lua is not on the stable line.
- Case: the reader's trigger (safe mode twice) is not the real one; in a game's first life the column is made before the belt (belt at OnGameStart, ZeD_Belt.lua:3482-3485) and draws first, so the list is there. The order flips when the column is made anew while the belt stays: after a death and a new character (ISPlayerData.lua:203-204 destroys and re-creates the player's windows; the belt is kept, ZeD_Belt.lua:3437-3438) or after a change of the sidebar size option (ISEquippedItem.lua:1073-1088). The new column is later in the UI list (UIManager draws in list order; neither is always on top). On its first frame the belt draws first: state() finds the mod's button showing on the new panel, hides it, and `panel._zedHiddenBtns` is nil, so it is not kept. Then the column's prerender runs hideButtons, which sets the list to the game's buttons only. Later, safe mode or the belt's switch calls showButtons: the game's buttons come back, the mod's stays hidden, and its box left with the belt. It needs a mod that puts its button on each new column at once (in initialise, new or OnCreatePlayer); one that adds it in a later frame is listed as it should be.
- Game check: one run, with a mod that puts a button in the left column (Farming Zone is the one the code names): die, make a new character, turn the belt off in ZeD's setup (or trip safe mode), and look at the column: the mod's button is missing.
- Fix: in state() `local list = panel._zedHiddenBtns; if not list then list = {}; panel._zedHiddenBtns = list end` and drop the `if list then`; in hideButtons start from what is there: `local shown = panel._zedHiddenBtns or {}`.

### c39-S8 An inventory answer is filed under the last player asked
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_StatsCards.lua:889-897 (SC.askInv), :902-930 (SC.onItems files under SC.invAsked), read at :1132-1133.
- Case: true as read, and narrow. Asks are sent only on an admin's own press (open, refresh, take, remove), never on a timer, and the card shows a list only for the last user asked (:1133). So it takes opening player A's things and then player B's before A's answer is back: A's list is filed under B and shows on B's card until B's answer lands a moment later. It stays wrong only if B's answer never comes. Multiplayer and admin only. The game's own window has the same limit.
- Game check: not showable in one run (needs a server, two players and two answers in flight).
- Fix: none required. If wanted: in onItems drop an answer when a newer ask is still waiting (keep a count of asks sent and answers seen, and file only when they match).

### c40-B2 Simple guide window: Find also searches the hidden markup, so short words list nearly every topic
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:870-873 (`matches`), the text set at 424-427 (`entryText`, 277-297) and 442 (`W.fillTokens`)
- Case: Find "line": `q = "line"`, `matches` runs `string.lower(t.text):find("line", 1, true)`; `t.text` is the game's raw description, which still holds `<LINE>` (the EN SurvivalGuide.json has it 156 times on 109 lines, plus 15 `<IMAGECENTRE:media/ui/...>`), so the lowercased text holds "<line>" and nearly every game topic is listed. The tags are only taken out later, in `paragraphs` (392-407), for drawing. "ui", "media", "png" and "image" hit the picture tags; "key" and "pad" hit the `\1key:...\1` and `\1pad:...\1` markers (fillTokens 461-470, and the game topics' key stand-ins filled at 291-296). Nothing strips the text before the search; no guard.
- Game check: one run. `ZeD.Guide.openWindow(0)`, type `line` in Find: the list shows almost every topic, most with no "line" in what is read. Type `fishing line` for contrast.
- Fix: in `readTopics`, once per topic: `t.search = string.lower(t.title .. "\n" .. (t.text:gsub("<[^>]*>", " "):gsub(MARK .. "[^" .. MARK .. "]*" .. MARK, " ")))` (both places, 426 and 442), and `matches` becomes `return q == "" or t.search:find(q, 1, true) ~= nil`. This also ends the two `string.lower` calls a topic on every frame (S1).

### c41-B3 The tour's roll-up hold skips the World window when the Character window is gone
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Tutorial.lua:337-339 (TU.draw); ZeD_CharacterWindow.lua:4626-4639 (toggle sets
  _charWins[pn] = nil), :7983-7986 (paused: the inventory key toggles the Character window alone); Organisms.lua:182-230
  and WindowHalves.lua:807-810 (the roll-up read of _outSince).
- Case: the tour is on the World or Menu step; the tour holds the game at speed 0, so the inventory key (which the
  tour's own words name) closes the Character window alone and leaves the World window up. charWin(0) is now nil,
  `{ nil, worldWin }` has nothing at index 1, ipairs ends at once, and the World window's _outSince is no longer pushed
  ahead. Unpinned, mouse play, pointer off the window: it rolls up after COLLAPSE_MS (2000) while the balloon still
  points at it. Nothing reopens the Character window on those steps (prepare is ensureWorld, run once). Not on a
  controller (the pad holds every roll-up) and not when pinned.
- Game check: one run. Mouse, World window unpinned, start "Show me around", press Next to the World step, press the
  inventory key once (Character window closes), keep the pointer off the World window for 3 s: it rolls up mid-step.
- Fix: as the reader wrote: `local function hold(w) if w and w.isReallyVisible and w:isReallyVisible() then
  w._outSince = getTimestampMs() + 500 end end` above TU.draw, then `hold(charWin(R.pn)); hold(worldWin(R.pn))`.

### c41-B4 One game call that throws leaves the calls queued behind it waiting
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Tickets.lua:107-116 (pump), :144-159 (onViewTickets), :861-873 (tick)
- Case: call A is in flight (busy), B and C wait in fifo. A's ViewTickets reply clears busy and calls pump; B's run
  throws; pump sets busy = nil and returns. C stays in fifo: tick pumps only `if busy and ...`, so C waits for the next
  gameCall or the next ViewTickets, which may never come in that session. The logic holds. What I could not find is a
  throw in 42.23: the runs are getTickets, addTicket, viewedTicket, removeTicket with checked values (the one soft spot
  is :565, where me can be nil if getPlayer() is nil when the ack lands). So a real stuck call needs a game change or
  that rare nil.
- Game check: not showable in one run by play. It can be forced on a server as staff: make removeTicket throw once
  (`local r = removeTicket; removeTicket = function() removeTicket = r; error("x") end`) and queue three calls in one
  Lua chunk (ZeD.Tickets' gameRemove, gameRemove, gameView or the like): the third never runs until another call is made.
- Fix: `if not ok then busy = nil; ZeD.logOnce("tickets: game call", err); return pump() end` (pump is a local
  function, so it can call itself).

### c41-B5 A player named ALL or MORE cannot be picked in the queue's player filter
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_TicketCards.lua:1197-1199 (D.popupModes), :1241 and :1246 (D.popupPick), :1272
  (the "MORE" row)
- Case: a ticket's author is named exactly ALL. The Who list holds { id = "ALL", label = any player } and
  { id = "ALL", label = "ALL" }. Picking the second: popupPick turns id "ALL" into nil and D.setQ(t, "who", nil) clears
  the filter. A player named MORE: popupPick returns at `id == "MORE"` and nothing is set. Case matters (All or more are
  fine); "ME" and "NOBODY" belong to the other list and do not collide here. No guard anywhere strips these names.
- Game check: not showable in one run without an account of that name (a server, a player named ALL files a ticket,
  staff opens the queue's player filter and picks ALL: the filter stays on any player).
- Fix: author rows get `{ id = "u:" .. a, label = a }`; in popupPick, for key "who", strip the first two characters
  before D.setQ, and make D.popupActive return `q.who and ("u:" .. q.who) or "ALL"` so the chosen row still shows.

### c41-B6 The trade looks at the first player's World window whoever is trading (split view only)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Trade.lua:76 (canOpen), :138-140 (finish), :428 (update), :463 (reshow): four
  calls of ZeD_WorldWindow.getWindow() / getObjectCard() / closeObjectCard() with no player number, which answer for
  player 0 (ZeD_WorldWindow.lua:4036, :6945, :6977), while ObjectCards.lua:173 opens with player:getPlayerNum().
- Case: latent. It needs ZeD.splitWindows = true (Atoms.lua:2066 ships false; only the test file
  ZeD_splitview_on.txt turns it on), a second local player and a multiplayer trade. Then for player 2 (number 1): the
  card opens on their window, but update's canOpen looks at player 1's window; when player 1 opens it,
  win._playerObj ~= player and the trade is canceled; a released trade is canceled at once because getObjectCard()
  reads player 1's drawer; finish does not close player 2's card (the card's valid() does that a frame later). With
  split view off I traced the second player's path and it is safe: canOpen false or openObjectCard false
  (ZeD.windowsFor), finish, vanilla's window.
- Game check: not showable in one run (split view test file, two local players and a second client).
- Fix: pass self.index (canOpen: `idx(player)`) to the four calls and to closeObjectCard at :140. One for the split
  view list, not for a 1.1.x.

### c42-B5 In split view the window box's menu draws in the first player's theme
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WindowMenu.lua:64-84 (ZeD_WindowMenu:open, its own copy of the list's open with no adopt); the list's line: ZeD_ContextList.lua:230; made for the window's player at ZeD_WindowMenu.lua:372.
- Case: split view, player 2 with a theme of their own pulls down a window's menu. The menu is its own top-level element (addToUIManager at 80), not a child of the adopted window, so it draws outside the window's switch, in the shared table that OnPreUIDraw put back (PlayerTheme.lua, "How adopt works"). Searched every Theme.adopt call: none reaches a ZeD_WindowMenu, and new / initialise do not adopt. Colors only; split view only.
- Game check: not showable in one run without a second controller (split view, player 2 on Light while player 1 is on Dark, open player 2's window menu).
- Fix: `if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(self) end` before `self:addToUIManager()` at line 80.

### c42-B6 The pointed slice on the game's wheels follows the pointer only about ten times a second
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Wheel.lua:462-471 (W.update, the only writer of menu._zedPoint for the game's wheels), run from Overrides/Wheels.lua:204-207 (R:update); the picks: Wheels.lua:168-175 (press) and 179-190 (release).
- Case: update() of a UI element runs on the engine's 100 ms step (the project's own note, ZeD_WheelGesture.lua:19-20; UIManager.update holds a 100 constant). The lit cell and its caption can trail the pointer or the stick by up to 100 ms (six frames at 60). The reader's "fires a slice other than the one lit" is true but the slice fired is the one under the pointer at the press (onMouseDown works it out fresh from x, y; the release reads the stick fresh), so no wrong action is taken: it is the highlight that is late. Cosmetic.
- Game check: one run, best on film: hold the emote wheel open and sweep the mouse round the ring quickly; the lit cell and caption step behind the pointer, changing at most every sixth frame.
- Fix: as the reader says: `W.update(self)` at the top of R:prerender for a `_zed` wheel (inside its pcall), and R:update left empty. Per frame that is one square root and one slice lookup; on a pad also the closure in W.sliceFromJoypad (294), which can become two plain pcalls.

### c42-B7 Saved window places are not kept per player in split view
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WindowPlaces.lua:43-60 (P.keyOf), 127-131 (pairClass), 228-238 (P.goTo); ZeD_Window:pairKey at Organisms.lua:1811-1817 (main: 1737).
- Case: split view with ZeD's windows for player 2: pairKey answers "char" for player 2's Character window too, keyOf returns it unchanged, so player 2's Save position overwrites the first player's "char" line, and Go to saved position on either window uses the other's place (applyState then clamps it onto its own part of the screen, ZeD.screenOf). The file's header means one place per window for the whole computer; it did not think of two players. No wrong data beyond the place itself. The same holds for the other windows' ids (class, label).
- Game check: not showable in one run without a second controller.
- Fix: in keyOf, for the pair and the rest alike, when `ZeD.splitWindows == true` and the window's player is above 0 return `k .. ".p" .. pn` (the id pattern already allows a dot); in pairClass and at goPair's `k == "world"` compare the part before the dot (`k = k:gsub("%.p%d$", "")`).

### c43-B3 Hold X and D-pad on a container button does nothing, except throw away the chosen sort
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:488-539, bound at 727-730; the strip's order is 319-345.
- Case: `_containerOrder` is written on the World window at 498 and read nowhere for it: the one reader,
  PageButtons.lua:343 (keepOrder), is called only from ZeD_CharacterWindow.lua:1557 and 6654. FocusManager.lua:1799-1808
  does send the D-pad to the binding while X is held. Hold X on a container button with the strip sorted by weight,
  press D-pad down: no button moves, the focus stays, and 529 sets the sort back to "dist". The World strip has no
  mouse reorder either, so this is a leftover of the Character strip's.
- Game check: one run, with a pad: sort the World strip by weight, hold X on a button, D-pad down: the sort word goes
  back to the distance one and nothing moves.
- Fix: remove the binding at 723-733, the function at 488-539 and the comment at 347-351.

### c43-B4 The tab and drawer the save keeps are wiped on every fresh open (check the intent)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:4209 (restore), then 4254, 4258, 4261 set `_drawerOpen = false`,
  `_drawerMode = nil`, `_activeTab = "loot"`. main: 4166, then 4211, 4215, 4218.
- Case: the code fact holds. The saved activeTab, drawerMode and drawerOpen (2892-2894) are put back at 3004-3013 and
  overwritten 45 lines later; no later reader of ZeD_WinState.world exists (grep). The Character window sets its
  defaults first (4714, 5146-5151) and restores after (5154), so it does reopen its tab. Which way the World window
  should go is the director's call; I found no note either way.
- Game check: one run. Open the Maps tab in the World window and the Skills tab in the Character window, close both,
  open both: World is on Loot, Character on Skills.
- Fix: if the tab should come back, move the restore call below 4316 and let a saved tab that is not in WORLD_TABS or
  not visible fall back to "loot". If Loot is wanted, drop the three fields from worldStateOf for a fresh open and
  correct the comment at 3009.

### c43-B5 The two hook guards cannot hold after this file is loaded again (development only)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:47 (`ZeD_WorldWindow = {}`), 7200-7208, 7234-7241. main: 46,
  7144, 7178.
- Case: a second load makes a new table, so both flags are nil and both functions are wrapped again; the first
  wrapper then reads `ZeD_WorldWindow._hlOrig` from the new table, which is itself: endless recursion on the next
  highlight. A game session never loads the file twice (a new save resets all Lua, ISInventoryPage with it), so only a
  developer's reload of this file meets it.
- Game check: not in a player's run. In debug, reload the file from the Lua file list, then open a container.
- Fix: line 47 `ZeD_WorldWindow = ZeD_WorldWindow or {}` (the `x = x or {}` lines at 218-219, 3066 then hold too).

### c43-B6 The main list's pad stops are checked by count, first and last item only
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5949-5957. main: 5903-5910.
- Case: the stops rebuild on a new count, first row, last row, geometry key (5970-5973) or container. The sort column
  is in none of them. Each stop keeps its item and the y it had when built (1790-1799). A re-sort that keeps both ends
  (common inside categories) leaves the right items at old places: the pad's Down follows the old order until a scroll
  or a change rebuilds. No wrong item is acted on (the stop carries the item, not the row number).
- Game check: one run, pad and mouse: a container with four rows, sort by another column with the mouse so that only
  the middle two swap, then D-pad down from the first row: the mark skips to the third row.
- Fix: compare every row, as _worldMCColumnDirty does (1570-1601); the copy at 5986-5989 is already made.

### c44-B3 Down past the last worn item in the Equip tab (and Craft's "this very item" rows) jumps to Transfer all in the list's footer
  CONFIRMED  grade C  lines: both
- Where: Input/FocusManager.lua:1897-1930 (Focus._lootAllWrap), called at :2199-2202 and :2404-2407
- Case: Character window, Equip tab open beside the list, pad on the lowest worn slot (ZeD_CharacterWindow.lua:2738,
  zone charTabContent, `item = z.item`; its onDpadDir returns false for Down, so the picker runs). Nothing under it in
  its zone. :1903 passes (fe.item set, zone not a band), no "lootall" stop in that zone, so the loop at :1918-1929
  returns the first charCtl stop with ccKey "xfer": focus jumps to Transfer all in the list's footer. It is wider than
  the reader wrote: the call at :2404 also runs when Down did find a stop in another zone (tl.zoneIdx ~= fl.zoneIdx
  skips the early return at :1912), so any Down from an item-carrying stop outside a list that leaves its zone is
  sent to Transfer all. Same for Craft's "this very item" rows (CraftingCore.lua:5551). Nothing is moved unless he
  then presses A on the lit button, so it is a wrong landing, not a wrong action.
- Game check: one run. Equip tab open, something worn; `local F=ZeD.Input.Focus; local w=ZeD_CharacterWindow.getWindow(0)`;
  put focus on the lowest charTabContent stop that has el.item (F.flatElements(w) lists them, F.focusWhere(w,
  "charTabContent", function(e) return e.id==id end)); `local r=F.previewMove(w,"down"); print(r.zone,r.id,r.pass)`
  prints charCtl, charCtl:xfer, wrap.
- Fix: in Focus._lootAllWrap after :1903: `local zn = tostring(fz.zone); if not (zn:find("MainInv$") or zn:find("MC%d+$")) then return nil end`.

### c44-B4 A hold that is still down when its window loses the pad fires later, on a window that no longer has it
  CONFIRMED  grade C  lines: both
- Where: Input/FocusManager.lua:626-641 (releaseFocus clears s.win and s.dDir only), :456-505 (unregisterWindow, the
  same), :3005-3009 (_holdTicks returns before the A, X and bumper resolvers), :3062-3065, :3114-3117, :3143
- Case: A goes down on a stop (aHeld, aWin = w). Before A comes up the right stick passes the aim threshold:
  :3265-3269 rolls the windows up and releaseFocus runs; aHeld and aWin stay. Next tick A is up: :3063 takes
  targetW = s.aWin and _handleConfirm fires the stop's onActivate on the rolled-up window (_handleConfirm has no test
  that w still holds the pad). Second way, also traced: A held, X tapped, a menu takes the pad; _holdTicks returns at
  :3005 every tick while it is up, A comes up unseen, and on the first tick after the menu closes the kept aHeld
  settles as a tap on whatever is focused then. Both need two inputs inside one press, so it is rare.
- Game check: one run with the QA hook: on a row, `F.dispatchJoypadDown(w, Joypad.AButton, {player=0}); F.qaButton("A", true); F.tick();
  F.releaseFocus(0); F.qaButton("A", false); F.tick()` and the row's onActivate still runs (its card opens).
- Fix: in releaseFocus and in unregisterWindow's release branches clear the holds (aHeld/aUsed/aWin, xHeld/xUsed/xWin/xEl
  with the xDrag cancel, bHeld) as _dropHolds does, and in the :3005 early return do the same before returning.

### c44-B5 A landing redirected to a zone's entry stop announces the other stop
  CONFIRMED  grade C  lines: both
- Where: Input/FocusManager.lua:1291-1303 (_applyFlatLanding), :2414-2431 (the preview and the way back)
- Case: Left or Right into the band from another zone picks the nearest band button; :1294-1296 moves the focus to the
  entry stop (Take all / Transfer all, ContainerControls.lua:1545-1546) but :1300 fires onFocus, and so w._landId, for
  the picked stop, and :2428 records toId from the picked stop. The opposite press then fails the test at :2071-2072
  (toId is not the focused stop's id) and walks the band (walkLR) instead of going back. previewMove reports the
  picked id too, not where the focus lands. No band stop has an onFocus (ContainerControls.lua:1521-1527), so that is
  all a player meets today. Down into the band is not affected (the wrap picks the entry stop itself).
- Game check: one run: from a stop beside the band press Left or Right so that it lands in the band on the entry stop while the pick was another button (the console line "spatial left -> flat[...]" names the pick); then `F.previewMove(w, <the opposite>).pass` is not "back".
- Fix: at :1300 `local newEl = newZone.elements[newZone.focusedElementIdx]`; at :2415-2417 and :2425-2426 read the
  target after the entry rule (if tz.entryElementIdx and the zone changed, use that element).

### c46-B1 The Lifestyle folder's slideshow counts frames, so it runs about six times too fast at 60 fps and faster with the cap off
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Menu.lua:73, :159-172, :184-191, :417
- Case: Lifestyle folder open on the main menu, pointer on Music. prerender calls LM.sync, then LM.tick, once per drawn
  frame; the picture changes when P.delay passes 30, so every 32 frames: 0.53 s at 60 fps, 0.11 s at 300 fps. The mod counts the same
  30 in MainScreen:update (NEW client/OptionScreens/MainScreenHook.lua:378-383), which runs every 100 ms: 3.2 s.
  Tried to stop it: the game's "UI at a lower rate" option does not slow the menu (MainScreenState.renderFrame sets
  UIManager.useUiFbo to false around UIManager.render), and UIManager.update's doTick is indeed 100 ms (both read in the jar).
  A new picture is also drawn before it has loaded, so it blinks. Starting with no rest on the cell is by design here (a folder, not a bubble).
- Game check: yes, one run. Main menu, Lifestyle folder, pointer still on Music, count pictures for 10 s: about 19 at 60 fps, should be 3.
  Lua: read ZeD.ModSupport.LifestyleMenu.P.n twice a second.
- Fix: in LM.start put `nextAt = getTimestampMs() + 3000` in P; in LM.tick replace the counter:
  `local now = getTimestampMs(); if P.want and P.want:isReady() then P.tex, P.want = P.want, nil end; if now >= P.nextAt then P.nextAt = now + 3000; (pick d as now) P.n, P.want = d, LM.tex(P.k, d) end`.

### c46-B3 Safe mode turned on with the DJ booth up puts the mod's deck back at 860 by 320 even when the mod made it larger
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_DJ.lua:736-738
- Case: font size 26 px, booth up. LSUIScale.attach (NEW DJSoundboardOverlay.lua:564) makes the deck 860x320 times 1.22 = 1047x390 and lays the children out for that
  (Close at about y 348). ZeD sizes the panel for its plate. Windows safe mode goes on with the booth up: :736 sets 860x320, so Close and the right turntable lie outside
  the panel and take no clicks (they still draw). At 1080p the mod does not scale and 860x320 is right. B on a controller still closes it, and walking off ends it.
- Game check: yes. As above, open the booth, `ZeD.Safe` on for windows, compare `deck.width` with `deck.lsW * deck.lsS`, click Close.
- Fix: `local k = self.lsS or 1; local mw, mh = math.floor(860 * k + 0.5), math.floor(DJ.DECK_H * k + 0.5)` and use mw, mh in both lines.

### c47-B6 Summer Car: the engine window is placed against the whole screen, not the player's part of it
  CONFIRMED  grade C  lines: both
- Where: ModSupport/MaskaradsSummerCar.lua:390-415 (S.place: sw at :399, sh at :406), freeSide :333-350.
- Case: two players side by side on a 1920 wide window, player one's part is 0..960. Their World window at x 20, 560
  wide; the engine window overlaps it, so S.place runs freeSide(20, 560, 1920, 420, 500, ...): R = 1920 - 10 - 590 = 1320,
  width = min(500, 1320) = 500, x = 590, right edge 1090: 130 px on player two's part. With the player's own bounds (960)
  neither side has 420 free and it would fall to the margin branch inside the part. Nothing in S.place or freeSide knows
  the player's part, though pn is at hand. The mod itself also uses the whole screen (mod 3790160840
  MSC_EngineComponentsWindow.lua:516-518, :2268-2270), so ZeD is no worse than the mod alone. Rare (split screen plus this mod).
- Game check: not showable in one run (needs a second local player).
- Fix: in S.place take the bounds from the player's part:
  `local sx, sw = getPlayerScreenLeft(pn), getPlayerScreenWidth(pn)` and pass `sx + sw` where sw goes now (the left margin
  then needs sx too: freeSide's L is `ax - GAP - MARGIN - sx`, xl is `sx + MARGIN`); the same with
  getPlayerScreenTop/Height for :406. Low priority.

### c48-B4 SPNCC: a Shave row stays on "Shaving" when the action is cancelled
  CONFIRMED  grade C  lines: both
- Where: SPNCC.lua:245-255 (shave sets st.shaving), :1020-1022 (the only clear: the mod's flag no longer true),
  :982 (no stop while shaving), drawGroom :763-808 (no button while busy), S.onClick :1118-1125 (the button is
  found through st.els, which leaves the row out).
- Case: stubble grown, a razor carried, press Shave, then walk before the action ends. The mod clears the flag
  only in IS_ShaveStubble:complete(); a cancelled action never gets there. st.shaving stays "beard": the row reads
  Shaving, has no button and no pad stop until another part is shaved or the window is reopened.
- Game check: one run. Appearance tab with stubble grown (the mod's data: stubbleBeard = true) and a razor, press
  Shave, press a move key at once: the row stays on Shaving with no button.
- Fix: beside the clear at :1020, also clear when the player's action queue is empty (it is filled in the same
  call as the press, so no delay is needed):
  `local q = ISTimedActionQueue.getTimedActionQueue(win._playerObj); if st.shaving and q and #q.queue == 0 then st.shaving = nil end`
  (isPlayerDoingAction reads the Java action list, which is empty for a moment between queued actions; the Lua
  queue is the safer read).

### c48-B5 SPNCC: a picture tile's hover never clears
  CONFIRMED  grade C  lines: both
- Where: SPNCC.lua:296-297 (tile onMouseMove / onMouseMoveOutside), :965 and :973 (buildZones makes st.tiles and
  each tile table new on every render), :436 (onWindowFrame gives each figure the new table every frame), :425 and
  :846 (camera and caption read st.hover).
- Case: point at a face tile in the picture view. onMouseMove stores the tile table of an earlier frame. One
  render and one window frame later every figure's _tile is a new table, so when the pointer leaves,
  `st.hover == self._tile` is false for every figure and nothing clears. The big figure stays on that option's
  close-up and the caption keeps its name (the pad's focused option is ignored) until the pointer crosses the big
  figure (:300), another tile, or a fold is pressed (:1085). Found no other clear (grep st.hover).
- Game check: one run. Appearance tab, picture view, point at a face tile, move the pointer onto the item list:
  the big figure stays zoomed on the face and the caption keeps the name.
- Fix: compare by name, not by table (the option tables are also rebuilt every 30 frames by refresh, so comparing
  .opt would still miss now and then):
  `m.onMouseMoveOutside = function(self) local h, t = st.hover, self._tile; if h and t and h.kind == t.kind and h.opt.name == t.opt.name then st.hover = nil end end`

### c48-B6 TIYL journal book: the Life page's figure keeps the outfit from the first time the book was opened
  CONFIRMED  grade C  lines: both
- Where: TIYL_JournalBook.lua:357-369 (placeFigure, `if m._chr ~= player then m:setCharacter(player) ...` at :362),
  :1049 (openBook's reset leaves _chr alone); the only uses of _chr are at :362.
- Case: the game's AnimatedModel.setCharacter clears its item visuals and copies the character's at that moment
  (javap: ItemVisuals.clear, then IsoGameCharacter.getItemVisuals into its own list), which is why the game's info
  screen calls it again on each clothing change (ISCharacterScreen.lua:663-667). The book is kept for the session
  and the player object is the same, so the copy is taken once. Open the journal, close it, take off the shirt,
  open it: the Life page's figure still wears the shirt. It lasts until a new character.
- Game check: one run. Open the journal on Life, close, take off or put on a visible piece of clothing, open again.
- Fix: in J.openBook's reset block (:1048-1050) add `if bk.figure then bk.figure._chr = nil end`.

### c48-B7 TIYL journal book: closing always sets the game to normal speed
  CONFIRMED  grade C  lines: both
- Where: TIYL_JournalBook.lua:1063 (`pcall(setGameSpeed, 0)`), :1105 (`pcall(setGameSpeed, 1)`).
- Case: pause the game, open the journal with the mod's key, close it: the game runs at normal speed. The same
  for a game at fast forward: it comes back at 1. The game's own guide does exactly this
  (media/lua/client/SurvivalGuide/SurvivalGuide.lua:107, `setGameSpeed(visible and 0 or 1)`) and so does ZeD's guide
  book (ZeD_SurvivalGuide.lua:1750, :1821), so it is a habit shared with the game, the director's call.
- Game check: one run. Pause, open the journal, close it, read getGameSpeed(): 1.
- Fix: if wanted, keep the speed at open (`bk._speed = getGameSpeed()`, only when no other book is open) and put
  it back at close (`pcall(setGameSpeed, bk._speed or 1)`), as ZeD_Studio.lua:474 and :492 do. Else leave as is.

### c49-B1 Traits As Skills tab: the All | With a trait radio buttons stay clickable where they were after they scroll away
  CONFIRMED  grade C  lines: both
- Where: MS/traitsAsSkills.lua:339 and 352 (drawCredit makes st.only), :790-797 (S.render clears zones, hover, stepHover, not st.only; draws the credit row only while in view), :884-889 (S.onClick tests st.only first). The click comes from ZD/ZeD_CharacterWindow.lua:5952-5960 (drawer.onMouseDown to extClick) with no area test, in the same panel coordinates the boxes were stored in.
- Case: the list scrolls (maxOff 300 px say). Wheel notch 1: off 15, the credit row draws at sy - 7, st.only boxes span sy - 7 to sy + 11. Notch 2: off 30, the row is out (it needs off <= 26), st.only keeps the old boxes. A click on the right part of the list's top 11 px hits a radio box: S.only flips and the list jumps to the top, the row under the pointer is not picked. A press on the bar's track or a pad jump from off 0 leaves the full 18 px box at sy + 8. Nothing stops it: no flag, no clip test, and the scroll bar tests come before but cover only the bar.
- Game check: one run, Traits As Skills on. Character window, Traits tab, wheel down two or three notches, click the far right of the first row showing. The All / With a trait choice flips and the list goes back to the top.
- Fix: as the reader wrote. `st.onlyLive = false` beside line 790, `st.onlyLive = true` at the top of drawCredit, and in S.onClick `if st.onlyLive then for _, o in ipairs(st.only or {}) do ... end end`. Keep st.only for S.buildFocusables (934-937).

### c49-B3 Traits As Skills in split screen: players 2 to 4 see player 1's levels, and Find, the radio pair and the folds are shared
  CONFIRMED  grade C  lines: both
- Where: MS/traitsAsSkills.lua:125 (readRow), :64-66, :867, :987-990. The mod: 3784847437 .../client/TAS/TASClientState.lua:8-19.
- Case: split screen, off a server. Player 2's window calls readRow(p2, def); TAS.ClientState.get(def.id) takes no player and answers TASSpectrumSystem.getLevelInfo(getSpecificPlayer(0), id), so level, XP and (for the weight ladder, r.weight at 133) the weight are player 1's, beside player 2's own traits from owns(p, t). S.find, S.only and S.closed are one per game, not per window, and the Find field's onFilter writes S.find. Nothing stops it. Grade C because it needs split screen with this mod; for that player it is plainly wrong numbers.
- Game check: not showable in one run without a second pad (needs a second local player). By reading alone it is certain: the mod's function has no player argument.
- Fix: in readRow, `local s; if not isClient() and TASSpectrumSystem and TASSpectrumSystem.getLevelInfo then local ok, v = pcall(TASSpectrumSystem.getLevelInfo, p, def.id); s = ok and v or nil else local ok, v = pcall(TAS.ClientState.get, def.id); s = ok and v or nil end`. Find, the radio pair and the folds into state(win) only if split screen is to be right.

### c49-B4 Wounds Overhaul: one failed refresh ends Examine for the session while the parts stay held back
  CONFIRMED  grade C  lines: both
- Where: MS/WoundsOverhaul.lua:127, 131, 142-147 (broken set for good), 158-159 (S.examine gives up on a nil view), 198-202 (S.holds still answers from needsExamFirst), 215-217 (S.openPart returns false on a held part with no view).
- Case: the logic holds: one throw from the mod's refresh and Examine is gone until Lua is loaded again, while the part stays held back. The hosts' pcalls (ZD/HealthTab.lua:533, 552, 980) do not help: they are after the flag. What I could not find is a throw: the mod's refresh in 0.7.0 (3775026731 .../client/Wounds_BodyView.lua:2207-2420) reads clean on the stand-in as far as I traced (bps = {} keeps it off the drawing branch; its unguarded reads are entry.severity, Wounds.state, Wounds.compat.limbGone, Wounds.data). The one-strike rule is on purpose (comment at 123-124, one stack trace only), so this is a hardening, not a live bug.
- Game check: one run, Wounds Overhaul on, a part the mod holds back. Lua console: `local V = WoundsBodyView; local o = V.refresh; V.refresh = function(...) V.refresh = o; error("qa") end`. Open the Health tab once, then right-click the held part: the menu is the gray line with no Examine, and stays so though the mod's refresh works again.
- Fix: the reader's. `local brokenUntil = 0`; in model `if not now and t < brokenUntil then return nil end` in place of the `broken` test (after t is read), and on a failure `brokenUntil = t + 5000`. S.examine passes now = true, so the player's own click always tries.

### c50-B1 Found ground items, stashes and tracks lose their own pointer placement (the rawget trap)
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/ForagePins.lua:176-184 (loop), :151 (the base's kept original)
- Case: KahluaTableImpl.rawget (javap, offsets 92-122) returns metatable.rawget(key) when the table lacks the key. The classes come from ISBaseIcon:derive, so their metatable is ISBaseIcon itself. Line 151 has just put _zedOrigSetWorldMarkerPosition on ISBaseIcon, so line 178's rawget(cls, ...) answers with the base's original on the very first load, `or own` is never reached, and line 179's orig is ISBaseIcon's. `own` (line 175) is right (each class has its own field) but only used as the test. What each really runs after ZeD: ISWorldItemIcon -> ISBaseIcon's original + dress; ISWorldItemIconTrack -> the same; ISStashIcon -> the same.
  Values: a found item at 10234.80, 8934.20 (game: setHomeOnOffsetX/Y from 0.80, 0.20): the game's sideways offset is that of 0.6 of a tile right of the tile's top corner, ZeD's is 0 (0.5, 0.5) less half the picture's height. So the pointer sits up to about half a tile off, only while the find is on screen (WorldMarkers adds homeOnOffset to the target's screen point) and only between first sight and "spotted" (then ZeD's pointer is an empty picture).
  Correction to the reader: a stash never shows a pointer at all. updateWorldMarker (game ISBaseIcon.lua:612-616) asks for iconClass forageIcon or worldObject, and ISStashIcon sets stashObject. So two classes are affected in play: ground items and tracks.
- Game check: yes. In Lua: `print(ISWorldItemIcon._zedOrigSetWorldMarkerPosition == ISBaseIcon._zedOrigSetWorldMarkerPosition)` prints true today, false after the fix. By eye: drop an item at a tile's edge, search mode, look at where the hand points before the item is spotted.
- Fix: keep `own` in a table instead of asking rawget: `local kept = ISBaseIcon._zedSubPos or {}; ISBaseIcon._zedSubPos = kept; kept[name] = kept[name] or own; local orig = kept[name]`.

### c50-B3 When ZeD's menu cannot be made, the game's menu that shows in its place has no submenus
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/ContextMenu.lua:524-529 (prerender's submenu branch), :648-651 (render's)
- Case: a build that fails (say the translation throws at :578-585): the top menu gets _zedFailed and draws through origPrerender/origRender. The player clicks a row with a submenu: the game's displaySubMenu (ISContextMenu.lua:774-801) hides the top menu (hideSelf), sets the submenu's place and setVisible(true). getNew (:1214) has set submenu.parent to the owning menu, a table with .options, so ZeD's prerender moves it to -100000, -100000 and returns, and ZeD's render returns. The top menu is gone and nothing takes its place. `_zedFailed` is tested only after that branch and only on the menu itself. Only reached when ZeD's own menu could not be made, which is why C.
- Game check: yes. `local R = ZeD.ContextMenu.Registry; R._keep = R.buildActionsFromVanilla; R.buildActionsFromVanilla = function() error("qa") end`, right-click an item with a submenu, click that row: the menu vanishes. Put R._keep back.
- Fix: one local helper, used first in both functions: `local function rootFailed(m) while type(m.parent) == "table" and m.parent.options do m = m.parent end return m._zedFailed end`, then at the top of each submenu branch `if rootFailed(self) then return origPrerender(self) end` (origRender in render).

### c50-B5 With Neat Building loaded before ZeD, the trade's hold on the world right-click is dropped for the whole game
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/TradeMedic.lua:157-166 with ContextMenu.lua:274-281
- Case: Neat Building before ZeD. ZeD's files leave the slot as TradeMedic's wrapper over zedWorldCreateMenu, _zedTradeHeld = true. At OnGameBoot nb_modoptions.lua:116-117 calls the toggle callbacks, and disablecontextmenuwhendrag.lua sets createMenu to its wrapper of the game's, or to the game's own: either way both of ZeD's are out. TradeMedic's own OnGameBoot apply stops at the flag. At OnGameStart backOnTop puts back zedWorldCreateMenu alone. Then, on a server with a trade waiting behind a shut World window, a world right-click runs the game's createMenu, which returns nothing while a trading window counts as open (ISWorldObjectContextMenu.lua:168-173), and nobody calls bringBack: the player's right-click does nothing, without saying why. The other ways back still work: a transfer (:167-175), any event from the other player (TR.onEvent), opening the World window.
- Game check: not showable in one run as play (a server, two players, Neat Building first). The hook itself can be: with Neat Building first, replace ZeD.Trade.get with one that counts its calls, right-click the world, the count stays 0.
- Fix: in ContextMenu.lua's world wrapper, before :236: `local TR, p = ZeD.Trade, getSpecificPlayer(player); if TR and TR.bringBack and p and not test then TR.bringBack(p) end`, and drop the createMenu half of hookHeld.

### c50-B7 A station whose script names its own open function gets ZeD's general view instead
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/Stations.lua:77-81 and :91-105. main has no modsOwnWindow at all, so there a custom window class is passed over too.
- Case: the game's OpenWindow asks GetCustomOpenWindowFunc first (ISEntityUI.lua:463-468) and only then the window class. ZeD's hook asks only GetWindowClass. A mod's CraftBench whose style has LuaOpenWindow and no LuaWindowClass: modsOwnWindow is false, ST.classify gives "bench" (Stations.lua:97-98), ST.open opens ZeD's tab and returns, and the mod's function never runs.
- How often: today, never found. LuaOpenWindow is in no script of any mod in the two Workshop folders on this PC (all media/scripts folders searched; the same search finds LuaWindowClass), and in no script of the game (only a comment in xui/defaultskin/x_entity.txt:20). A gap for a future mod; build it only if someone is in the file.
- Game check: yes, without a mod: `local g = ISEntityUI.GetCustomOpenWindowFunc; ISEntityUI.GetCustomOpenWindowFunc = function() return function() print("qa custom") end end`, open a workbench: ZeD's tab opens and nothing prints; after the fix it prints. Put g back.
- Fix: at the top of modsOwnWindow: `local f = ISEntityUI.GetCustomOpenWindowFunc and ISEntityUI.GetCustomOpenWindowFunc(entity); if f and f ~= ISEntityUI.OpenWindow then return true end`.

### c51-B3 World map retry ticks never stop if the call inside them throws
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/WorldMap.lua:74-77 and :87-99. main has the same two ticks (line 75 identical).
- Case: the mechanism is as written: in the first tick `attempt()` is called inside the `if` test, so a throw skips both the
  `tries >= 15` test and the Remove; in the second, centerOn, setZoom and flash run before the Remove. Neither has a pcall,
  and the game keeps a listener that throws. What I could not find is anything that throws in normal play: openPopout
  (MapsTab.lua:2794-2900) and the strip's press are ZeD's own and read safely on a window that has just opened, and the
  game's own callers pass numbers. The one real road is another mod's call with a center that is not a number: the game's
  own ShowWorldMap (ISWorldMap.lua:1529-1531) fails once on that; under ZeD it fails every tick until the game is closed.
  So a latent fault, graded C.
- Game check: yes, one run with the debug console: `ISWorldMap.ShowWorldMap(0, {}, {})`. The unfolded map opens and the
  error count climbs every tick (centerOn has no overload for a table).
- Fix: first tick: `local ok, done = pcall(attempt); if not ok or done or tries >= 15 then Events.OnTick.Remove(tick) end`.
  Second tick: move `Events.OnTick.Remove(tick)` to the first line inside `if mp and mp.mapAPI then`.

### c51-B4 A tow of the car with id 0 is never logged
  CONFIRMED  grade C  lines: both
- Where: 42/media/lua/server/ZeD/ZeD_ServerLog.lua:399 (Lo.onCommand); Tk.whole at shared/ZeD/ZeD_TicketProto.lua:97-99.
  main has the same line 399.
- Case: javap of VehicleIDMap (42.23): the free list starts as 0..255 and allocateID takes from the top, so ids go out 255,
  254, ... and 0 is the 256th car the server has loaded at once (then 511 down to 256). On a server with 256 or more cars
  loaded, one car has id 0. A player tows it: the game's command carries vehicleA = 0 (or vehicleB = 0), `Tk.whole(0)` is
  false (n >= 1), Lo.onCommand returns and no tow line is ever written for that car. The claim watch on the same command
  (ZeD_ServerExtras.lua:354) takes 0 through Ex.vehId. One car in 256 or more, and tows only.
- Game check: not showable in a normal run. On a server's Lua: `ZeD.Srv.L.onCommand("vehicle", "attachTrailer", p,
  { vehicleA = 0, vehicleB = 5 })` leaves `#ZeD.Srv.L.tows` at 0 with both cars beside the player.
- Fix: in Lo.onCommand, a test that takes 0 (ZeD_ServerLog.lua does not require the extras' file, so a local one):
  `local function vehNum(n) return type(n) == "number" and n == math.floor(n) and n >= 0 and n <= 32767 end`, used in
  place of Tk.whole on both ids.

### c52-B1 The text manager stand-in measures a nil string as the word "nil"; the game returns 0
  CONFIRMED  grade C  lines: both
- Where: Scale.lua:962-963 (MeasureStringX), 992-994 (MeasureStringY)
- Case: jar, zombie.ui.TextManager: MeasureStringX(font, null) returns 0; MeasureStringY(font, null) returns 0. ZeD's turn nil into "nil" first. ISButton:new(x, y, w, h) with no title (ISButton.lua:493): the game keeps w when w >= 10; under ZeD a button narrower than the word "nil" + 10 (about 30 px at the small font, more at big fonts) comes out that wide, and originalWidth with it. ISLabel:new with a nil name and right-aligned (line 175-177) starts a word further left.
- How often: seven places in the 1,640 Workshop items on this disk make an ISButton with no title at all (CleanHotBar, Project Cook, Gael Gun Store, Bladesmith, Escape from Kentucky twice, Tuna MultiVHS). The Gun Store's are 38 px or more, so they do not move; CleanHotBar's starts at width 0 and is sized by its own code. No case found where a player sees it today. The game's own Lua passes no literal nil.
- Game check: one line in the console: `print(getTextManager():MeasureStringX(UIFont.Small, nil), ZeD.Text.realTM():MeasureStringX(UIFont.Small, nil))` gives a width and 0; `print(ISButton:new(0,0,16,16).width)` gives about 30, 16 without ZeD.
- Fix: first line of both: `if str == nil then return 0 end`. (Keep tostring for numbers.)

### c52-B2 Mod options owner lookup takes the first "/mods/" in a path, so an install under a folder named "mods" gives every mod one owner
  CONFIRMED  grade C (rare folder layout)  lines: both
- Where: ModOptionsOwners.lua:40-44, 48-62, 67-82. The same rootOf is in client/ZeD/ZeD_Messages.lua:99-118 and should get the same fix.
- Case: game library at D:/mods/Steam/...: norm gives "/d:/mods/steam/steamapps/...", find("/mods/[^/]+/") matches "/mods/steam/", and p:sub(1, b) is "/d:/mods/steam/" for every mod. readRoots keeps one key, the last mod's id, and caller() gives that id for every options page, so the Mods screen lists all options under the last mod and none under the others (forMod: owner is not nil, so the id == modId fallback does not help). In Messages every root equals zedRoot or the last mod's, so other mods' notes are taken for ZeD's own and are never kept, or get one wrong name. A usual install has one "/mods/" in the path and is right.
- Game check: not showable in one run here (needs the library under a folder called mods).
- Fix: keep each mod's whole folder as the key and match by prefix, as ZeD_StepAside.lua's ownerOf already does (the longest folder that holds the file). Best: call `ZeD.StepAside`'s logic from one shared helper; smallest: in rootOf take the last "/mods/<name>/" in the path: `return p:match("^(.*/mods/[^/]+/)")`. (It goes wrong only for a mod with a folder called mods inside its own media/lua; none found on this disk. The prefix match has no such hole.)

### c52-B3 A dedicated server gets a global PZAPI table it never has in the plain game
  CONFIRMED  grade C (no mod found that breaks)  lines: both
- Where: ModOptionsOwners.lua:148-156. Shared files run on a dedicated server; the game makes PZAPI only in client/PZAPI/ModOptions.lua:1. The line has no server test, so a server gets an empty PZAPI. A shared or server file with `if PZAPI then PZAPI.ModOptions:create(...)` would throw there with ZeD only. ISReadABook.lua:254 (shared) uses PZAPI.UI but in a client-only step.
- Game check: not showable without a dedicated server.
- Fix: `if not (isServer and isServer()) then pcall(function() ... end) end`.

### c53-O1 The stable build's mod.info links to the Unstable item's page
  CONFIRMED  grade C  lines: both
- Where: 42/mod.info:7 on v12 and on main (the same line: url=https://steamcommunity.com/sharedfiles/filedetails/?id=3824968485).
  3824968485 is the Unstable item (ZeDUI/tools/release/send_unstable.py:1, make_vdf.py:24, release_1_0.py:48 BETA_ID);
  the stable item is 3848838351 (send_stable.py:23, retitle_stable.py:14).
- Case: nothing stops it. stage_workshop.ps1:325-337 stamps only modversion=; send_stable.py:33-37 checks only
  modversion=; the one url stamp ever written is release_1_0.py:347-354, a one-time 1.0 step. Stronger than the reader
  had: the stable build Steam downloaded to this PC,
  E:\Project Zomboid\steamapps\workshop\content\108600\3848838351\mods\ZeD-UI\42\mod.info, reads modversion=1.1.5 and
  url=...?id=3824968485, so a live stable went up with it. (The staged 1.1.7 the reader cites is no longer on disk:
  Zomboid\Workshop\ZeD-GUI now holds only preview.png and workshop.txt.) The helper mod beside it,
  3848838351\mods\ZeD_Picks\42\mod.info:8, carries the same Unstable url.
  A player on stable: main menu, Mods, picks ZeD-GUI. ZeD's own screen reads info:getUrl()
  (client/ZeD/ZeD_MainMenuMods.lua:2067, main :1941) and shows the Homepage button (line 2071); Homepage, Yes opens the
  Unstable page. The "Open in Steam" and "Change notes" buttons on the same row use getWorkshopID and go to the right
  item. The game's own panel does the same with the url (OptionScreens/ModSelector/ModInfoPanelParam.lua:27-34).
  Grade C, not B: the page it lands on is real and public, and the row's other Steam button is right. One thing lifts
  it a little: the wrong page offers a Subscribe to a second item with the same mod id.
- Game check: no run needed, the downloaded file shows it. In a run with the stable item subscribed (Steam on):
  main menu, Mods, ZeD-GUI, Homepage, Yes; or in the console getModInfoByID("ZeD_UI"):getUrl() and read the id.
- Fix: in stage_workshop.ps1, inside the stamping loop at 325-337, also replace ^url=.* with the page of the item the
  folder is for (ZeD-GUI gives 3848838351, anything else 3824968485; the script already knows the folder), not gated
  on -Version; and in send_stable.py after line 37 stop when the staged mod.info lacks "id=" + ZED_ID. That covers
  ZeD_Picks too, since the loop runs over every staged mod.info. The one-line stopgap is url=...?id=3848838351 on main only.

### c53-O2 Thirty-two font files ship that nothing loads (2.0 MB), two faces with no license line
  CONFIRMED  grade C  lines: both
- Where: 42/media/fonts/rsv1..rsv4 (.fnt and _0.png) and the same eight names in EN/2x, EN/3x, EN/4x: 32 files,
  2,016,174 bytes (counted in v12; main has the same 32; both Steam downloads, 3848838351 and 3824968485, hold
  32 files and 2,016,174 bytes each, so they do ship).
- Case: nothing loads them. No fonts.txt under 42/media/fonts names rsv (grep, all seven folders). The game opens a
  font file only by a name read from fonts.txt: javap -c of zombie.ui.TextManager shows "media/fonts/EN/fonts.txt",
  "1x".."4x" and "sdf" as its only path strings, and FontsFile reads fnt= and img= from that list. No Lua in 42 or
  ZeDUI/tools opens a .fnt (grep "\.fnt", "AngelCodeFont", "rsv[1-4]": comments only, plus the token rows at
  shared/ZeD/Tokens.lua:381-384, which name font slots Cred1, Cred2, MainMenu1, MainMenu2 and say the old faces are
  "off the list"). rsv1/rsv2 are face="Chicago" (baked from ChicagoFLF.ttf, generate_fonts.py:81), rsv3/rsv4
  face="Lekton" (Lekton-Bold.ttf, :82). The shipped media/LICENSE.txt names Fira and Noto Sans SC only (lines 109-118),
  so the license remark is right as far as the text goes; it ends with the files.
  Grade C: no wrong behavior, 2.0 MB of download per player on each item.
- Game check: not showable in one run (nothing to see); the proof is the grep.
- Fix: delete the 32 files; in 42/media/fonts/generate_fonts.py take rsv1..rsv4 out of the size table (67-70), the
  face table (101-104), UPPERCASE_ONLY (330) and the docstring (20-23), and drop _CHIC and _LEKT (81-82) once nothing
  uses them, or the next bake writes them back. Leave Tokens.lua's F.rsv1..rsv4 rows alone: those are slots, not files.

### c53-O3 Stale tool files inside 42 (not shipped: the stage script leaves them out)
  CONFIRMED  grade C  lines: both
- Where: 42/fonts/EN/fonts.txt; 42/media/textures/ZeD/icons/copy_icons.ps1; 42/media/textures/ZeD/icons/outline_icons.py
  (all three are on main too).
- Case: repository only, as the reader says. Neither Steam download has them (each item's 42/ holds icon.png, media,
  mod.info, poster.png; each icons folder holds msg_note.png alone), by stage_workshop.ps1:126-131 (.ps1, .py) and
  :155-156 (outside media/). 42/fonts/EN/fonts.txt names plex500, jbMono500 and twelve more, none in the mod, and the
  game reads media/fonts/EN/fonts.txt only (TextManager string above). Nothing in 42 or ZeDUI/tools names copy_icons,
  outline_icons or 42/fonts (grep). copy_icons.ps1 does not name msg_note.
  No player meets any of it. One caution for the builder: keep the icons folder and msg_note.png, which is live
  (client/ZeD/ZeD_ErrorBox.lua:290, client/ZeD/ZeD_MessagesWindow.lua:1119).
- Game check: not showable in one run.
- Fix: delete the three files and the then empty 42/fonts folder. Nothing else.
- The reader's side note holds: client/ZeD/ContextMenuRegistry.lua:369 and client/ZeD/ZeD_Wheel.lua:65 still ask for
  media/textures/ZeD/icons/<name>.png, and with msg_note.png the only picture there the lookup misses for every name
  (each miss is cached as false, so it costs one getTexture per name). The comments at ContextMenuRegistry.lua:361-362
  and shared/ZeD/ContextPxIcons.lua:8-9 promise a picture that is no longer there. Not graded here: outside this lot.

### p6-B3 The 62 new lines of 1.2 have no translation in any of the 27 languages
  CONFIRMED  grade C  lines: 1.2 only
- Where: v12 42/media/lua/shared/Translate/<27 languages>/UI.json.
- Case: my own script over the fixed copy: v12 EN holds 7,295 keys, each of the 27 other languages lacks the same 62 (one set), none of the 62 is on main's EN, and all 62 are named in v12's Lua (so every one can show). A missing key falls to the English default (shared/ZeD/Tr.lua:457-459), so a French player reads these 62 lines in English; nothing breaks. The list matches the reader's (Mods_Sort*, Mods_Kind*, Mark_*, Settings_BarFill*, Settings_MapFollow*, Settings_NewMarks*, Power_Reach*, Names_*, Animals_SecNearby and Petted, Card_Noise and Wear lines, Sfm_* 11, Nitro_*, Desktop_MenuMod*, Journal_KillNotNoted).
- Game check: one run on 1.2 with the game's language set to French: open the Mods screen and read the sort choice (Mods_Sort*), or Settings and look for the bar fill setting: English words among French ones.
- Fix: one translation pass over the 62 keys before 1.2 becomes stable (TRANSLATING.md's route).

