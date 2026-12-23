# The read of today's fixes (QA, Dec 22 2026)

What Build changed on 1.2 today, from d9a51de3f to b6a6c61b0, was read again by readers who did not know Build's own
checks: all 930 changed places in the code, each with the whole function around it, and all 1,677 changed lines of the
translations. A second reader then tried to prove each finding in the code wrong. Only what stood is here. The three
commits after b6a6c61b0 (24087f424, d72ccdc2a, 563305a68) were read the same way on their own: part 8.

**The fixes hold.** No fault of grade A. Of the first list's 494 asked items (an id asked in two lots counts twice)
405 are done, 29 partly and 60 not; most of those 60 are items the list itself said need no change.

| | count | when |
|---|---|---|
| 1. New with the fixes | 13 | before the next send: players do not have these yet |
| 2. There before, beside the fixes (B, S1, S2) | 21 | the next 1.1.x and 1.2, in any order |
| 3. There before, small (C) | 19 | when a file is open anyway |
| 4. The words | 12 | one pass over the files |
| 5. The first list, id by id: partly and not done | 29 + 60 | read the notes; most need nothing |
| 6. Seen in the game by QA's own scripts | 1 | with part 2 |
| 7. Tools and leftovers | 11 | when convenient |
| 8. The three commits after b6a6c61b0 | 3 new (C), 1 older (B) | four small edits, one sitting |
| 9. The commits after those, the lists at rest among them | 3 B, 1 S2, 11 C on 1.2; 2 C on both lines | 1.2: before its release test |

Grades as in the first list: A loses something or takes the interface down, B a feature is broken or shows wrong
information, C small or rare, S1 a cost a player can feel, S2 waste worth removing. Lines are those of b6a6c61b0.

What to take first, and what goes together:
- **craft2-1, craft2-2, craft2-3** are one mend at one line (BuildingTab.lua:612): move only what the character does not
  have on him already, and only what fits (isInCharacterInventory, hasRoomFor).
- **maps2-1**: speed_maps_sim.lua:1000-1004 asks for the wrong behavior and has to change with it.
- **menus-1**: faults_menus_sim.lua:637 tests a cut-down copy of the text and has to change with it.
- **animals2-4 and cards-5** are one root: the cover "Paused: look only" does not stop the buttons under it.
- **craft1-1 and craft1-3 to craft1-7** are the controller on the recipe cards: one sitting. craft1-2 is the mouse on the
  scroll bars of the same pages.
- **lists-4 and lists-5** are one question: what a picked closed stack counts as.

## The stable line
Compared line by line with 1.2 (punch-nov30 at 68c92c53a): every fix line is there but those of features only 1.2 has,
and one part of c01-B2. WorldRoutes.lua:433-437 on the stable line still asks for a zone by its name
(`AP.getZoneSummary(name)`, `AT.navigate(win, "zone", name, nil)`): with two zones of one name, Check zone from the
right-click menu can open the other one. 1.2 has `AP.getSummaryOf(zone, pn)` and the zone's own key; the function is on
the stable line already.

## 1. New with the fixes (13)

### craft2-1 (B, new with the fix) Log stairs can no longer be built from the Build tab, and wooden stairs or a log wall stop halfway when the character already carries a fair load.
- From: asked as c03-B1; commit 420fbcb7c
- Where: 42/media/lua/client/ZeD/BuildingTab.lua:600-618, with the walk at 585-595 (startBuild, the cursor's own tryBuild and walkTo)
- Case:
  Log stairs, Carpentry 3. On him: hammer, saw and 12 ripped sheets, 5.7 carried in all. 12 logs (9.0 each) lie on three floor tiles beside him, and the card is ready because the craft list counts the floor. He clicks the next tile. Line 598 clears the queue, lines 610-617 queue 12 moves into the main inventory, and the new walkTo passes keepActions true, so the moves stay ahead of the build. The game's move asks for room before each item (ISInventoryTransferAction.lua:110): carried plus 9.0 must not pass 50. That 50 is fixed for a character; strength and traits do not change it. Four logs go in (41.7) and the fifth does not fit (five go in when he carries under 5). The engine then calls stop, stop resets the queue, and the other moves, the hammer and the build are gone with no word. A second click stops at its first move. Log stairs need 109.2, so they can never be built from the tab. Wooden stairs (13 planks, 8 nails, 39.4) stop when he carries more than 10.6, a log wall or log window frame (36.4) above 13.6, a log door frame (27.3) above 22.7.

  What I tried against it: BuildingTab.lua and CraftingCore.lua ask no weight question. The mod's wraps of the move and the queue (TradeMedic.lua:167-175, ZeD_PutBack.lua:255-283, ZeD_Popups.lua:343-353) skip nothing. ISInventoryTransferUtil gives the plain move for logs. The stairs' names end in Stairs and the log wall's tiles carry WallW and WallN, so both take the new walk. In the old version (old BuildingTab.lua:602-636) the game's walk to stairs and walls threw the moves away and the piece was built from the pile.

  I ran the mod's own lines of both versions over a stub world: the game and the old version build the log stairs in 5.2 s, the new one stops after 4 logs, and with the fix they are built in 5.2 s.
- Fix:
  One change for all three findings, in place of lines 609-617:

  ```lua
  local inv = playerObj:getInventory()
  -- (what he carries, a worn bag's things too, goes with him and is used from where it is, as the game does. More
  -- than he can hold together is used where it lies, as the game does too)
  local move, total = {}, 0
  for i = 0, items:size() - 1 do
      local it = items:get(i)
      local c = it and it:getContainer()
      if c and not c:isInCharacterInventory(playerObj) then
          move[#move + 1] = it
          total = total + it:getUnequippedWeight()
      end
  end
  if #move == 0 or not inv:hasRoomFor(playerObj, total) then return end
  for _, it in ipairs(move) do
      ISInventoryPaneContextMenu.transferIfNeeded(playerObj, it)
      all[#all + 1] = it
      if back:contains(it) then keep[#keep + 1] = it end
  end
  ```

  The return only leaves the pcall'd function: keep and all stay empty and tryBuild goes on as the game's. The reader's wording is right too and gave the same results in my run. This one asks hasRoomFor with a number, as the project does elsewhere (ContainerControls.lua:464, InventoryRenderer.lua:5113), so it rounds as the move's own test does.

  The case c03-B1 asked for still works: 2 planks and 2 nails in a crate 8 tiles away are fetched first and the wall is built. A pile too heavy to carry and out of reach of the place builds nothing, as in the game's own window. The comment at 573-580 should say both new rules.
- To see it: One run. Set p:setInvisible(false), p:setUnlimitedCarry(false) and build cheat off (under -debug an invisible character weighs nothing, so the fault hides). Carpentry 3; hammer, saw and 12 Base.RippedSheets on him; 12 Base.Log on three floor tiles beside him. Build tab, Log stairs, click beside him. After about 13 s he holds four or five logs, #ISTimedActionQueue.getTimedActionQueue(getPlayer()).queue is 0 and there are no stairs. With the fix no log is picked up and the stairs stand after about 5 s.

### craft2-3 (B, new with the fix) A wooden wall from the planks in the backpack he wears now takes about 20 seconds instead of 5, because every plank is first moved out of the bag.
- From: asked as c03-B1; commit 420fbcb7c
- Where: 42/media/lua/client/ZeD/BuildingTab.lua:612 (the cursor's tryBuild), with the walk at 585-595 that now keeps the moves
- Case:
  Line 612 asks only whether an item is in the main inventory, so a plank in the backpack he wears is moved out of it first. The game's move from a bag on him takes 120 x weight, with weight counted up to 3 (ISInventoryTransferAction.lua:789-816), so 360 for a plank. An action's clock runs 48 a second (60 / fps x 0.8 a frame), so that is 7.5 s a plank, half with Dextrous and double with All Thumbs.

  Wall frame, 2 planks and 2 nails in the worn bag, build time 200 plus 50 to take the hammer in hand: 250 in the game and in the old version (5 s), about 980 now (20 s). The wall put on that frame takes 2 planks more and costs the same again. Door frame, 4 planks: 5 s to 36 s.

  Nothing is gained by the moves. The bag goes along with him, the game's list of containers holds it, and the build takes from it (performCurrentRecipe only asks that each container is within 2.5 tiles of him). I looked for a guard, a setting or a faster path that skips the moves and found none.

  It is new for walls and stairs, where the old walk threw the moves away. For floors and furniture it has been there since Nov 25 2026 (a floor tile with 1 plank: 5 s to 13 s).
- Fix:
  The change given under craft2-1: isInCharacterInventory leaves out what he carries in any bag. In my run the frame from the bag is back to 5 s.

  Two things to know. A tool in the bag is then no longer moved out and put back for each piece: the game takes the hammer in hand itself and it stays there, as with its own window.

  Planks on the floor or in a crate at arm's length are still picked up first, about 3 s each (wall frame 5 s to 12 s, wooden stairs 5 s to 46 s when they fit). The game's window does not do that, and the old version did not for walls and stairs. That is outside this finding and optional. If it should go too, also move nothing when he builds from the tile he already stands on, since everything the card counted is then still in reach. For a wall the test is AdjacentFreeTileFinder.FindWall(sq, self.north, playerObj) == playerObj:getCurrentSquare().
- To see it: By the queue, with no waiting: 2 Base.Plank and 2 Base.Nails in a worn backpack, hammer in hand, Carpentry 2. Build tab, Wooden wall frame, click the next tile, and in the same tick print the Type of each entry in ISTimedActionQueue.getTimedActionQueue(getPlayer()).queue: four ISInventoryTransferAction stand before the walk and the ISBuildAction; with the fix there are none. By the clock, at normal speed and without instant actions: about 20 s from the click to the frame, about 5 s with the fix.

### glue-1 (B, new with the fix) After the last person made by hand in Last Ones Standing, your own character comes back on Looks in random clothes instead of the ones you chose.
- From: commit b1137d296
- Where: 42/media/lua/client/ZeD/ModSupport/LastOnesStanding1993.lua:138-142, tidy(), line 141. The clothes themselves go in ZeD_MainMenuLooks.lua:213-216, onShow().
- Case:
  Read through the whole chain, then run in Lua 5.1 outside the game: the mod's own round functions, the game's own dressing functions, ZeD's redirect, showView, handOver, onShow and play, and the whole support file, with stand-ins for the widgets and Java objects.

  Last Ones Standing on, 'Your spouse, with you', 'Make each one yourself' ticked (the default). On ZeD's Looks the player picks a fedora and a Hawaiian shirt and presses Play (titled Next). The mod keeps his character with those clothes on (LOS_ScenarioScreen.lua:313-324), and the spouse is made on the game's two screens. Her Next runs roundNext, then restorePlayer (327-350, 439-461): his character is back, still in the fedora and Hawaiian shirt, and the screen is left up.

  On the next menu draw tidy() finds the mod's line gone and calls c:setVisible(true) -> MM.redirect -> MM.showView('looks') -> onShow -> randomGenericOutfit, which starts with getWornItems():clear() (CharacterCreationMain.lua:1905). In the run he was dressed at random once: fedora, Hawaiian shirt and undershirt gone, trousers and socks changed. Play then made the world with him in those clothes. A second random seed gave the same loss.

  Nothing in the mod or in ZeD puts the clothes back. It is visible on Looks and can be picked again, so B and not A.

  New: in the tree of this morning (d9a51de3f) ZeD's Play never pressed the mod's step (the run there makes no spouse at all), so the player never reached this point.
- Fix:
  The reader's fix is right as given. In the run it left the chosen clothes on, the clothing lists showed them, and a later showing of Looks still dressed at random as the game does. In place of line 141:

          if c:isVisible() then
              -- (his own clothes stay on: only the figure and the clothing lists are made anew)
              local was = rawget(c, "randomGenericOutfit")
              c.randomGenericOutfit = function(s)
                  s.avatarPanel:setSurvivorDesc(m.desc)
                  if s:shouldShowAllOutfits() then s:initClothingDebug() else s:initClothing() end
                  s:disableBtn()
              end
              pcall(c.setVisible, c, true)
              c.randomGenericOutfit = was
          end

  Those three calls are the end of the game's own randomGenericOutfit, without the dressing. RealismV.lua:113-123 already uses the same put-in, put-back way. In the game's Lua rawget gives the class's function here, so it stays pinned on the screen afterwards: harmless, and run that way too.
- To see it: One run at the main menu: Last Ones Standing on, spouse start, 'Make each one yourself' ticked. Pick a hat and a jacket on Looks, press Next, make the spouse, press Next. Compare what your character wears on Looks with what you picked.

### maps2-1 (B, new with the fix) With search mode off, the Forage tab shows the search radius, the net figure, the condition and the modifiers from when the save was loaded or search mode was last left, not the ones now.
- From: asked as c07-S2; commit de3d2d86a
- Where: 42/media/lua/client/ZeD/ForagingTab.lua:207-208 (getRadius). render reads it at :1227-1231, and :1243-1245 (categories, modifiers, focus options) read the same stale manager fields. Drawn at :632, :650, :688 and :974-976.
- Case:
  The new code trusts mgr.radius, on the belief that the game works it out about ten times a second. That is only true while search mode is on.

  Why it stands still:
  - In the game's client/Foraging/ISSearchManager.lua, onToggleVisible (:93-100) takes the manager out of the UI list whenever it is hidden and gives it one last update. That happens at creation (:1234-1236) and each time search mode is left (:1446).
  - radius is written only at :1087 and modifiers only at :1001.
  - zombie.ui.UIManager updates only elements in its list, and bringToTop does not put one back (javap).
  - The only other caller of getOverlayRadius is the tooltip of the game's own search window (ISZoneDisplay.lua:495), which ZeD keeps hidden, and it does not write radius.
  - Nothing in ZeD updates the manager either. The Forage tab is always offered (ZeD_WorldWindow.lua:139-140), so it is normally read with search mode off.

  Traced by running the game's own ISSearchManager and the data part of ZeD's own render in Lua 5.1, with stand-ins for the Java side. Character: Foraging 5, no traits, healthy, in the open.
  1. Load at noon, open the tab, do not press Search. It shows 3.0 tiles, -95%, Poor, Darkness -95%. The truth is 6.5, 0%, Fair, no Darkness line.
  2. Press Search, then Stop searching at noon, then wait for night. It still shows 6.5, 0%, Fair. The truth is 3.0, -95%, Poor.
  3. Same start, then rain and tiredness at noon. It still shows 6.5, 0%, Fair. The truth is 3.0, -80%, Poor.
  The old file showed the true numbers in all three, because it asked getOverlayRadius every frame. So the fault came with de3d2d86a.

  One correction to the reader: the numbers kept from a load are most likely the near-dark ones, not the daytime ones. OnCreatePlayer comes before the first ClimateManager update, so daylight is still 0 when the manager does its one update. The tab is then wrong straight after a load, even at noon. The freeze is certain; the exact -95% after a load is read from the code and not seen in the game.
- Fix:
  Always ask the game, but on the 250 ms timer render already has.

  1. In getRadius, take out :204-208 (the comment, local r and the test) and keep only:
      return mgr:getOverlayRadius()  -- calls updateModifiers() internally

  2. In render, take the lines for _frameRadius, _frameNetMod and _frameCondition out of the per-frame part (:1227, :1228, :1231) and put them first inside the block that starts at :1237, before getZone:
      win._frameRadius    = getRadius(win)  -- first: it works out the modifiers the lines below read
      win._frameNetMod    = getNetModifier(win)
      win._frameCondition = getCondition(win._frameNetMod)
  All three must move together, or the net figure and the condition are one frame old each time the tab opens.

  3. Change the mod's own test too. ZeDUI/tools/qa/speed_maps_sim.lua:1000, :1002 and :1004 hold the wrong rule in place (getRadius must return the kept 6.5 without asking). They fail with this fix and should expect 7 each time, with worked at 1, 2 and 3.

  Tried on a copy: the tab shows the true numbers in every case above. The seven other tests I ran that load this file pass; only those three checks fail. The speed gain stays: about 4 workings a second with search mode off, against 60 before the change, and 12.5 with it on, of which 8.5 are the game's own.

  The reader's fix gives the same right numbers, but adds a second timer and three more kept fields, and it fails two of the same three checks. Only adding mgr.isSearchMode to the test at :208 would also be right, but brings the per-frame cost back whenever search mode is off.
- To see it: One run, no other mod needed. Load a save by day, stand outside in the open and do not press Search. Open the World window's Forage tab with More detail: expect about -95%, Poor and a Darkness line in daylight. Press Search and the numbers jump to the true ones. Press Stop searching, set the time to midnight, and they do not move.  From Lua, before pressing Search and after looking at the tab: local m = ISSearchManager.players[getPlayer()]; print(m.radius, m.modifiers.lightPenalty); print(m:getOverlayRadius(), m.modifiers.lightPenalty). The two lines differ. The second call refreshes the modifiers itself, so look at the tab first.  At Foraging 0 the big number is 3.0 either way, so look at the net figure and the condition, or use a character with Foraging 5.

### menus-1 (B, new with the fix) With a worn weapon in hand and a fresh one of the same kind in the bag, the pad's weapon chord (RB + B) no longer takes the fresh one: it says "In your hands" and does nothing.
- From: asked as c28-B4; commit b00c0fd39
- Where: 42/media/lua/client/ZeD/ZeD_DpadWheels.lua:1049 (H.weapons) with :1186-1192 (C.weaponsPick); reached from 42/media/lua/client/ZeD/ZeD_QuickChords.lua:346 (Q.run), default chord RB+B at :65
- Case:
  Traced, and run in Lua 5.1 with Q.run, Q.resolve, bestOf, H.weapons and C.weaponsPick cut from the files, and onEquipPrimary from the game's ISDPadWheels.lua.

  Case: four Base.SpearCrafted at 5 of 5 in the main inventory, hands empty. RB+B takes spear 1. It wears to 1 and he presses RB+B again.
  - H.weapons starts with k.item = spear 1, which is in hand. At spears 2 to 4 line 1049 asks 'not p:isEquipped(k.item)', which is false, so spear 1 stays the one entry for the kind.
  - C.weaponsPick skips it (e.item == held) and returns { off = "In your hands" }.
  - Q.run line 363 says those words and returns false. Nothing is queued.
  - The old line 997 took spear 2 (5 > 1), and the old code run the same way equips it.

  With a kitchen knife at 5 of 10 also carried, the new code takes the knife and the old one took the fresh spear. An axe at 3 of 13 in hand with a 13 of 13 one picked up later gives the same refusal.

  Looked for something that stops it and found nothing:
  - isEquipped is worn or in either hand (javap).
  - AddItem appends to the end of the list (javap), and the equip action does not reorder it, so the one in hand normally comes before a later spare.
  - Nothing between H.weapons and Q.run looks at the spares again.
  - Once the held weapon breaks its type or condition changes and the chord works, so this is only while the worn one still holds.

  The old code had it only when the better one came first in the bag; now it is always so. The comment at 1183-1185 still promises the best weapon not already in the main hand.

  Grade B, on the light side: pad only, and only with a better spare of the very kind in hand (a second spear on the back is enough). Way round: take the slice on the wheel twice.
- Fix:
  The reader's fix is not enough. H.weapons sorts each kind by the held one's share (0.2 here), so with the knife carried (0.5) the pick returns the knife before it looks at the spear's spare. I ran it and it takes the knife, the reader's own second case. It also returns a table without 'item', so the reader's game check would still print false after it.

  Let the list look past the one in hand instead (three small edits):

  -- but: the weapon to look past (the chord's pick: the one in the main hand), with those of its kind that are no better
  function H.weapons(p, but)
      ...
          if instanceof(it, "HandWeapon") and it:getCondition() > 0
              and not (but and it:getFullType() == but:getFullType() and it:getCondition() <= but:getCondition()) then

  and in C.weaponsPick: for _, e in ipairs(H.weapons(p, held)) do   (the rest of the loop as it is).

  The wheel calls H.weapons(p) without it, so its slice stays the one in hand (c28-B4 keeps its fix).

  Run on eleven bags:
  - The fresh spear is taken with or without the knife, and in either bag order.
  - With the best spear already in hand it still goes to the knife, or says In your hands, so it never swaps to a worse one or back and forth. That also fits test W3 in ZeDUI/tools/qa/vk1_pad.lua.

  ZeDUI/tools/qa/faults_menus_sim.lua:637 cuts the function by the text "function H.weapons(p)". Shorten that to "function H.weapons(p" in the same commit, or that test stops with not found.
- To see it: One run, console, no pad needed, no other weapon in the bag, on one line: local p = getPlayer(); local inv = p:getInventory(); local a = inv:AddItem("Base.SpearCrafted"); a:setCondition(1); p:setPrimaryHandItem(a); local b = inv:AddItem("Base.SpearCrafted"); local e = ZeD.DpadWheels.C.weaponsPick(p, 0); print(e.item == b, e.off). Now: false, In your hands. Before today and after the fix: true, nil. To test the knife case, add inv:AddItem("Base.KitchenKnife"):setCondition(5) before the pick: it must still print true.

### guide-1 (S2, new with the fix) Opening the Info tab with no working scissors goes over every carried thing once for each hair style, all in one frame.
- From: asked as c28-S2; commit fba34fd20
- Where: 42/media/lua/client/ZeD/ZeD_HairBeard.lua:369-374, invStandIn (containsTagEvalRecurse); asked by the game's client/XpSystem/ISUI/ISCharacterScreen.lua:425
- Case:
  Traced by hand, then counted in Lua 5.1 with the game's own hairMenu and beardMenu and its real style lists, old and new file side by side. A man with Fabian (level 3) and a full beard carries 200 things, half of them in a backpack, and no scissors. The Info tab shows for the first time: IdentityTab.lua:1728 > HB.layout (1331) > refresh (697) > buildRows > harvest > the game's hairMenu. That menu asks for unbroken scissors 25 times (27 for a woman with Long, 8 for Messy), and each ask walks all 201 things again: 5,025 hasTag calls for one and the same answer. The whole frame makes 10,477 calls into the game, against 7,262 with the old file (the woman 9,271 against 5,656), so by count this frame got heavier with today's change. Scissors at the bottom of the bag, or a broken pair in the pocket, cost the same. Nothing stops it: first(test) at 353-361 keeps the answers of the four names above this one, not of this one, and no setting or pcall changes that. The old file sent each ask to the game's own Java search, which calls Lua only for a thing that has the tag. Time, measured on the game's own Lua machine outside the game with stand-in items, so an estimate and not a game run: the 25 asks take about 1 to 1.6 ms at 200 things and 3.5 to 6 ms at 600, against 0.1 ms or less the old way. That is waste, not a hitch most players would feel, so S2 stands. Two corrections to the reader. First, it is not every opening of the tab: the rows outlive a tab switch, so with the game's own menus it comes at the first showing, after a change of hair, beard or which tools are carried, and after a cut or taking make-up off. Second, Spongie's Hairstyle Unlocker, Improved Hair Menu and NeatUI Hairstyler do not meet it (they ask once a read, through a name whose answer is kept). A mod with its own copy of the game's loop does, at every fourth read, about every 2 seconds: HTH Gangs, 3407321737, pzkHTHISCharacterScreen.lua:446 (read, not run).
- Fix:
  Keep the answer for the read, through the keeper the file already has. Line 352 becomes `local found, tagged = {}, {}` and lines 369-374 become:

          containsTagEvalRecurse = function(_, tag, test)
              local by = tagged[tag] or {}
              tagged[tag] = by
              local k = test or "any"
              by[k] = by[k] or function(it) return it:hasTag(tag) and (test == nil or test(it)) end
              return first(by[k]) ~= false
          end,

  Tried on the new file: the same rows as the old file in twelve cases (no scissors, good, broken, broken and good, razor, gel, spray, both sexes, 0 to 600 things), right answers in 14 mixes of carried things on the game's own Lua machine, and that frame down to 5,653 calls, below the old file's 7,262. The reader's longer form is right too and gives the same counts; either will do. Do not simply delete the lines: that sends the ask back to Java, which calls back into Lua for each pair of scissors, the very thing c28-S2 was there to end. containsTypeRecurse can stay as it is (the game's menu asks it at most once a read).
- To see it: One run without -debug, on a throwaway save, from a QA script. Set the hair with getPlayer():getHumanVisual():setHairModel("Fabian"), carry about 200 loose things in the pockets and a backpack, no scissors, and open the Character window on the Info tab. Then: local w = ZeD_CharacterWindow.getWindow(0); local st = ZeD.HairBeard.state(w); local t = getTimestampMs(); for i = 1, 50 do st.readAt, st.readKey = nil, nil; ZeD.HairBeard.layout(w, 400) end; print((getTimestampMs() - t) / 50). It prints the milliseconds of one full read (checked outside the game: clearing those two fields forces the same full read and makes no new controls). With the fix the number should be about 1 to 3 ms lower at 200 things.

### animals1-1 (C, new with the fix) Stepping from a butcher hook with a carcass to an empty hook and back leaves the carcass picture blank.
- From: asked as c15-B3; commit 1a3628199; also found as animals2-1
- Where: 42/media/lua/client/ZeD/ObjectCardHook.lua:390 (placeAvatar), with 506 (def.body on an empty hook), 373-379 (def.onClose) and 154 (def.keepShown); ObjectCards.lua:449-466 (OC.tick) and 477-486 (OC.browse)
- Case:
  I traced it by hand and ran the real old and new ObjectCards.lua and ObjectCardHook.lua on stand-ins of the game.

  Hook A at 10,9 holds a cow. Hook B at 12,9 is empty.
  1. Open A's card: table T0 with bridge B0. Line 390 sees B0.avatarDirty true, makes the figure and sets avatarDirty false. def.keepShown puts T0 into e._seen and e.list.
  2. Next: B has no animal, so line 506 calls def.onClose({ obj = nil }, card). That takes the figure off and sets card._hookAvatar to nil. B0 is not told.
  3. Previous: e.t is T0 again, with B0. The animal is the same, so def.refresh 278-282 does not mark B0. Line 390 reads false or (nil and ...), so nothing is made. The box stays an empty frame: still blank 5 seconds later in the run. The name, the parts and the Gather buttons are right.

  In the old file the same round trip lands on a fresh table with a new, dirty bridge, and the figure is made again. One round trip at 0.7 s a press was blank 0 times of 10 in the old file and 10 of 10 in the new one. The old file lost it only on two round trips inside one second.

  The figure comes back on a new open of the card, on a Gather of leather or head (both call resetCorpse; meat and blood do not), and after stepping to a hook with another carcass and back. Nothing else in the mod touches _hookAvatar or avatarDirty.
- Fix:
  The reader's fix is right. Three edits in ObjectCardHook.lua, so the card remembers which bridge its figure was made for:
  line 390: if br.avatarDirty or card._hookFor ~= br or (av and av._zedAnimal ~= a) then
  line 393: br.avatarDirty, card._hookFor = false, br
  line 377: card._hookAvatar, card._hookFor = nil, nil

  Run with these three edits: the figure is back after every round trip and is made once per return, not each frame. Two hooks with carcasses behave as before. A figure that cannot be made is still tried only once.
- To see it: Two butcher hooks two tiles apart, a dead animal on one of them, the World window open. Open that hook's card, press the next arrow, then the previous arrow. The picture box beside the parts is empty. In the console, ZeD_WorldWindow.getObjectCard(0)._hookAvatar is nil while ZeD_WorldWindow.getObjectCard(0).entry.t.d.animal is not.

### cards-1 (C, new with the fix) After a recipe is learned or a skill goes up with the Craft tab open, an item card's Used to make can go on saying Unknown, or leave the new recipe out, until another kind of item is opened.
- From: asked as c10-S2; commit 764c967b8
- Where: 42/media/lua/client/ZeD/RecipeIndex.lua:123-134 (memoFor) and 216-220 (RI.forCard), kept by 42/media/lua/client/ZeD/ItemCardOrganism.lua:1441-1454 (drawMakes). Brought by 764c967b8.
- Case:
  Traced, and shown by running the real RecipeIndex.lua with drawMakes' own cache lines in Lua 5.1. The Craft tab's refresh asks RI.visible at T0 and stamps the memo good to T0+500. At T0+100 Woodwork goes from 2 to 3 and a recipe is learned: RI.gen moves, the memo is not dropped (the LevelPerk handler at line 386 only raises _perkGen). At T0+300 the card's beat sees the new gen and calls RI.forCard, but memoFor returns the old memo because t < m.at (line 126). The old answers are stored under the new gen, so every later beat finds nothing changed. Output: Shelf=Unknown at +300, +1300 and on to +6300, and the learned recipe is missing from the list. It stays until another kind of item is opened or the next level or recipe comes. The old code asked RI.forCard every second and put itself right. It needs the Craft tab (or the Journal's recipes) open beside the card, and the change must fall in the half second after a refresh and before the card's beat: about one learning in eight.
- Fix:
  First line of RI.forCard: `local memo = player and _memo[player]; if memo then memo.at = 0 end`. With it memoFor asks RI.gen again and drops the memo when it moved. I ran it: the rows are right from +300 on. It runs only when the card has seen a change, so it costs nothing on the other beats.
- To see it: Debug console, all in one command: ask ZeD.RecipeIndex.forCard(getPlayer(), <Base.Plank's script item>), raise Woodwork to a level one of the listed recipes needs, then ask RI.gen (it moved) and forCard again: that row's `known` is still false. Half a second later it is true. With the fix it is true at once.

### glue-3 (C, new with the fix) With Neat Crafting on too, a right-click on a recipe in The Shortcut's bar opens the recipe but its row is no longer found in the list.
- From: commit b1137d296
- Where: 42/media/lua/client/ZeD/ModSupport/TheShortcut.lua:65-70, N.open() inside hook().
- Case:
  Run in Lua 5.1 outside the game with the real The Shortcut navigation file, ZeD's Stations.lua and TheShortcut.lua, Neat Crafting's opener, options, category, filter and list functions, and NeatUI's list view, over 900 made-up recipes.

  ZeD, NeatUI Framework, Neat Crafting and The Shortcut on. Right-click a slot holding recipe 700: ZeD's N.open calls ISEntityUI.OpenHandcraftWindow, which in play is Neat Crafting's own. It puts itself back at OnGameBoot (NC_ModOptions.lua:90-95), so this is so whichever of the two mods loads first. It sets category All, clears the search, sets the recipe and returns (overwrite_ISEntityUI.lua:270-290).

  Result now: the card is right, but the list shows 900 rows at scroll 0 with the recipe's row 33,555 px down a list 600 px high. With Neat Crafting's 'Can craft only' filter on, the row is not in the list at all.

  Before today (the tree of this morning (d9a51de3f), same run): the recipe's own category, 38 rows, scrolled so the row is in view, and the hiding filter turned off.

  ZeD's own Craft tab is not affected, and Neat Building scrolls to the recipe by itself (nb_buildingpanel.lua:547-551). The right recipe is still selected and few players run two crafting windows together, so C.
- Fix:
  The reader's fix is right. In N.open, after its first line:

              -- (Neat Crafting's own window is the one in play: the mod's own way finds the row in it)
              local neat = ISEntityUI._NC_new_OpenHandcraftWindow
              if kind == "craft" and neat and ISEntityUI.OpenHandcraftWindow == neat then return N._zedOpen(player, target, kind) end

  In the run this gave the same result as before today in both load orders, with the filter on, and with the window already up. With Neat Crafting's window switched off in its options it changed nothing: the slot opened what it opens now. Keep the test this narrow. 'The opener is not ZeD's own' would also catch mods that only wrap the opener and pass the call on, such as Intuitive Crafting, and bring back the fault fixed today. Build needs no change.
- To see it: One run with ZeD, NeatUI Framework, Neat Crafting and The Shortcut on: put a recipe from far down the list on a slot and right-click it. The card shows the recipe, and the list should stand on its row; now it stands at the top under All.

### menu1-1 (C, new with the fix) With a controller, moving down the Public server list takes the word Modded and the description from every server the hand passes before that server has answered.
- From: asked as c31-B5; commit ea925e37e
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:1177 (ZeD_MMJoin:joyDir); seen at :906 (drawRow) and :991 (drawDetails)
- Case:
  Steam on, controller, Join, RB to Public, rows that say Modded and hold a description. D-pad down to row 5: joyDir calls the game's onSelectInternetServer, which first sets that server's mods and description to "" and then asks Steam (MultiplayerUI.lua:717-727). The answers take two round trips: details (:1677-1706), then rules (:1717-1759). Both are written only to saved servers and to the server selected at that moment. Moving on to row 6 before they arrive drops them, so row 5 keeps no Modded and no description until it is picked again or a new list is read. Nothing puts the words back, and a server that never answers stays blank (:1708 only touches saved rows). I ran it on Lua 5.1 with the game's own functions and both versions of joyDir: 12 rows, 100 ms a round trip. At one row each 150 ms or 110 ms, all 10 rows passed lost the description. At 50 ms (a D-pad held over 3 seconds, JoyPadSetup.lua:904-914) all 10 lost both. At 300 ms none did. The old joyDir only moved the pick and lost none at any speed. The game's own list has the same loss, and so does a pointer pick (:224) left at once.
- Fix:
  A small helper after `s` (:56):
  local function askDetails(m, sv)
      local mods, desc = s(sv:getMods()), s(sv:getDescription())
      pcall(m.onSelectInternetServer, m, sv)
      if s(sv:getMods()) == "" then sv:setMods(mods) end
      if s(sv:getDescription()) == "" then sv:setDescription(desc) end
  end
  and at :1177: if m and b.rowRef.kind == "public" then pcall(askDetails, m, b.rowRef.server) end
  Using it at :224 and :792 too is optional. The inner pcall matters: the words come back even if the game's function throws. In the run no row lost anything, and the row stopped on still got its real mods and description, because the answer writes over the old words. The c31-B5 check in faults_menu_sim.lua cuts joyDir out alone, so it will need the helper, and getMods, getDescription and their setters on its stand-in servers.
- To see it: Steam on, a controller: Join, RB to Public, hold D-pad down over a page of rows that say Modded, then look at the rows passed.

### menu2-5 (C, new with the fix) The Workshop description count says characters but now counts bytes, so 5,000 Cyrillic letters read as "10,000 of 7,940 characters".
- From: asked as c42-B4; commit 02940959a
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuWorkshop.lua:795-799 (formBottom) and 368 (blocker); 42/media/lua/client/ZeD/ZeD_MainMenuDescEdit.lua:532-536 (buildStrip); the words in 42/media/lua/shared/Translate/EN/UI.json:863, 864, 3249 and the same three keys in the other 27 languages
- Case:
  A folder whose description is 5,000 Cyrillic letters: BB.bytes gives 10,000 (2 for each letter) and the room is about 7,940. The form reads "10,000 of 7,940 characters", the editor "10,000 of 7,940 characters: too long for Steam", and Upload is held with "The description is too long: 7940 characters at most". The writer counts 5,000 letters and nothing says why. The old code passed the plain length, "5,000 of 7,940 characters": a true count against the wrong limit, so the false word is new. The counting itself is right and should stay. All 28 languages use their own word for characters in these strings.
- Fix:
  Leave the counting, change the word in the three strings UI_ZeD_DescEdit_Count, UI_ZeD_DescEdit_CountOver and UI_ZeD_Workshop_DescriptionTooLong in all 28 UI.json files: English "%1 of %2 bytes", "%1 of %2 bytes: too long for Steam", "The description is too long: %1 bytes at most" (room allowing, add that a letter outside plain English counts as two or three). An English-only change leaves 27 languages wrong. The file heads that say characters go with it: ZeD_MainMenuDescEdit.lua:15-16 and ZeD_WorkshopText.lua:9. The QA scripts use the keys, not the words, so nothing there breaks.
- To see it: Main menu, Workshop, pick a folder, then in the console `ZeD.MainMenu.root.workshopWin:setDescription(string.rep(string.char(1071), 5000))`: the form says 10,000 of about 7,940 characters.

### menu2-7 (C, new with the fix) When a server drops or kicks a player while a window's box menu is open, the first click on Exit to the main menu or Quit does nothing.
- From: asked as N2; commit f56a66040
- Where: 42/media/lua/client/ZeD/ZeD_MainMenu.lua:1218 (underMenu) and 1236 (MM.pointer), with 42/media/lua/client/ZeD/ZeD_LeftScreen.lua:154-157 (ZeD_MMLeft:update) and 243-269 (LS.show)
- Case:
  On a server, a window box's menu is down when the server lets the player go. The game's disconnect state clears its list of interface elements and all Lua callbacks (javap: ServerDisconnectState.enter), so ZeD_WindowMenu:update, the only thing that closes the menu with its window, never runs again; LS.show does not close it, and ZeD.WindowMenu.current still says open. The disconnected screen's pointer asks underMenu first and gets true. Run with the real underMenu, hitAt, MM.pointer, mouse sampling and press handler: the first click on Exit is dropped and closes the unseen menu, the second works. If the button lies where the unseen menu's rows were, no click answers (4 of 4 dropped) until one lands elsewhere. The old code answers every click. Rare: it needs the kick while the menu is down. The controller is not affected, and at the main menu Lua starts afresh, so nothing stale is left there.
- Fix:
  Line 1218: `local open = (wm and wm._ctx and wm._ctx.open and wm:isReallyVisible()) and true or false` (the engine answers false for an element that is no longer in its list). Tried on a copy: every click answers in both cases. faults_menu_sim's stand-in for the menu (its line 152) needs `isReallyVisible = function() return true end` beside _ctx, or that sim stops with an error; with it, 181 checks pass.
- To see it: not showable in one run (it needs a server and a kick while a window box's menu is open)

### mods-2 (C, new with the fix) On 42.23, Undo picks on one conflict ends every other pick too, and the other mods still show Picked and say their picked copies run.
- From: asked as c36-B4; commit 6befd49a0
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:654-660 (undoPicks, commit 6befd49a0) and 627-638 (the picked card); ZeD_ModPicks.lua:181-188 (countIn); ZeD_ModScan.lua:343-366 (isPicked, counts); ZeD_MainMenuModsFiles.lua:104, 116 and 122; ZeD_MainMenuMods.lua:457 and 462
- Case:
  Run in the simulated menu with the real files, no file writer (42.23). pick=x.lua|ModA (against ModB), pick=y.lua|ModC (against ModD), off=z.lua|ModE, ZeD picks on. The player presses Undo picks on ModA's conflict.
  New: ZeD picks goes off, which is the only way to undo one pick on 42.23, but it ends everything ZeD picks holds. After the reload x.lua runs from ModB (right), y.lua from ModD, and the switched-off z.lua runs again from ModE. The note only says "Picks undone. Reload to put load order back in charge." and the band "1 mod turned off". The screen keeps saying the opposite: ModC and ModD are tagged Picked, their card says "1 file picked from ModC ... The picked copies sit in ZeD picks, which loads last", the Files tab names ModC's copy as the one that runs, ModE is tagged "1 file off" and its z.lua shows as off.
  Old: ZeD picks stayed on after Undo picks, so y.lua and z.lua stayed as the screen said, and only x's card was wrong.
  The reader did not name the switched-off files; they are the worse part, since a file the player turned off runs again.
  C because it takes two or more picks or switch-offs made before 42.23 and a press of Undo picks, and turning ZeD picks off is what c36-B4 asked for: the fault is what the screen says afterward.
- Fix:
  Count picks and switched-off files only while they are in force in the list on screen (P.inForce, given under mods-1), and say what went off:
  - ZeD_ModPicks.lua countIn, after its load line: if not P.inForce() then return 0, nil end
  - ZeD_ModScan.lua counts: local c, on = MS.res.counts, not ZeD.ModPicks or ZeD.ModPicks.inForce(); build again when not c or c.done ~= MS.res.done or c.on ~= on; keep on = on in the new table
  - ZeD_MainMenuMods.lua:462: local off = ZeD.ModPicks.inForce() and #ZeD.ModPicks.offFor(d.modId) or 0
  - ZeD_MainMenuModsFiles.lua:104: local pick = P.inForce() and P.pickOf(x.path) or nil; 116: if P.inForce() and P.offOf(f.path) == d.modId then ...; 122: return P.inForce() and #P.offFor(modId) or 0
  - undoPicks says the new line UI_ZeD_Mods_SayPicksOff (mods-1).
  The reader's three changes as written are not enough; I tried them. ModE stays tagged "1 file off" with z.lua shown as off. And MS.counts() is kept until the scan or dirtyCounts() changes it, which ZeD picks' own row, Undo changes and opening another list never do: with ZeD picks turned on again by its row, ModC's tag stayed "1 conflict" under a card that said picked, and in a save's list without ZeD picks the tag stayed Picked over a plain card. So ZeD picks' state has to be part of what counts() is kept by.
  In a server's list ZeD picks is never on, so on 42.23 picks no longer count there and Undo picks is not offered (today it drops the pick for all lists and turns nothing off). Games that can write copies are untouched: P.inForce() is always true there.
- To see it: Two file conflicts (ModA with ModB, ModC with ModD) with a pick line for each in Zomboid/Lua/ZeD_picks.txt, one off= line for a third mod, and ZeD picks on. Main menu, Mods, ModA, Conflicts, Undo picks, Accept. After the reload open Mods again: ZeD picks is off, but ModC still shows Picked with a card saying its picked copies load last, and the third mod still shows 1 file off.

## 2. There before, beside the fixes: B, S1 and S2 (21)

### animals2-4 (B) While the game is paused, an open object card's buttons still act under the cover that says "Paused: look only until the game plays".
- From: asked as c16-B1
- Where: 42/media/lua/client/ZeD/ObjectCards.lua:1967-1970 (ZeD_ObjectCard:_pointer) and 2032-2038 (ZeD_ObjectCard:pointerOver)
- Case:
  Ran the real _pointer, zoneAt, runZone and pointerOver with the real PL.on, and the World window's pointerOn true. At speed 1 a click runs the button once; at speed 0, with the cover on, it also runs it once. pointerOn is true there because the cover is the window's own child, and isPointOver looks only at top-level elements above the window (javap). The cover spans from the list's right edge to the tab strip (ZeD_PausedLook.lua:277-289), which is where the card lies (ZeD_WorldWindow.lua:4782-4790). It eats the press, but the card polls the raw button in render, which runs while paused. Turn off calls onActivateGenerator (ISWorldObjectContextMenu.lua:547), walkAdj clears the queue first (luautils.lua:119-122), and ISTimedActionQueue.add has no pause test, so what he was doing stops and the switch waits for play. No object card file asks for the pause before a press. The old _pointer had no test for a cover at all. It does not happen in multiplayer, where the speed reads 1 on a client.
- Fix:
  The reader's two lines are right (run: 0 times while paused, 1 again after). PL.on() is false during the first tour, so the tour's clicks still work.
  -- line 1969:
  if win and (not win:pointerOn() or (ZeD.PausedLook and ZeD.PausedLook.on() == true)) then inside = false; self._covered = true end
  -- line 2037:
  return (not win or win:pointerOn()) and not (ZeD.PausedLook and ZeD.PausedLook.on() == true)
  The card's own X goes quiet with it while paused, as every press under the cover should; B on the controller still closes the card, and the wheel still scrolls. ItemCard.lua:1520-1521 has the same hole and is best closed in the same change.
- To see it: Open a running generator's card, pause with the speed button, click Turn off under the gray cover, play again: the character walks up and turns it off.

### cards-3 (B) Pointing at a second copy of a book the character has read shows 0 pages read on the loot card.
- From: asked as c37-B4
- Where: 42/media/lua/client/ZeD/ZeD_LootCard.lua:157-160 (LC.facts, the Literature row; line 159). The same row is at line 158 in the tree of this morning (d9a51de3f).
- Case:
  Traced, and shown by running the real ZeD_LootCard.lua and ReadMarks.lua in Lua 5.1 with stand-ins for the game. Base.BookCarpentry1 has 220 pages. Read to the end, ISReadABook sets that copy's count and the character's (31-35). A second copy keeps its own 0 until a read of it is queued (450). Point at it: LC.facts prints "0 / 220". It goes the other way too: a copy an earlier character read shows "220 / 220" to a new character who has read nothing. The character is there to ask: ZeD_InvTip.lua:57-59 passes chr through LC.content to LC.facts, its only caller. The game's own tooltip (Literature.DoTooltip, javap offsets 407-451), the item card (ItemFactsPanel.lua:559-565) and the pins (since 6c7a9d03e) all ask the character. I grade it above the reader's C: second copies are common loot, the card shows on every hover, and Read marks in item lists is off for a new player (Settings.lua:501-512), so this wrong number is the only thing in the list that says whether the book has been read.
- Fix:
  The reader's fix is right. In the Literature branch: `local n = safe(item, "getNumberOfPages") or 0; local RM = ZeD.ReadMarks; local rd = chr and (RM and RM.pagesRead and RM.pagesRead(chr, item) or safe(chr, "getAlreadyReadPages", safe(item, "getFullType"))); if n > 0 then rows[#rows + 1] = { tr("UI_ZeD_Loot_Pages"), tostring(rd or safe(item, "getAlreadyReadPages") or 0) .. " / " .. n, nil, nil } end`. I ran it: 220 / 220 on the second copy, 0 / 220 for the new character. pagesRead works with the read marks off, and a 0 from it counts as an answer in Lua, so the copy's own count is used only when there is no character.
- To see it: Debug console: `getPlayer():setAlreadyReadPages("Base.BookCarpentry1", 220); getPlayer():getInventory():AddItem("Base.BookCarpentry1")`, then point at the book in the list: the loot card says 0 / 220. Hold Alt: the game's tooltip says 220.

### cards-5 (B) While the game is paused, an open item card's buttons still act under the cover that says "Paused: look only until the game plays".
- From: asked as c10-B3
- Where: 42/media/lua/client/ZeD/ItemCard.lua:1517-1524 (ZeD_ItemCard:_pointer, the `on` test) with 1489-1508 (pointerReaches); 42/media/lua/client/ZeD/ObjectCards.lua:1967-1970 (ZeD_ObjectCard:_pointer).
- Case:
  Traced, and nothing stops it. Speed 0, an apple's card open in the Character window's drawer (opened before the pause, or during it: the row's click goes through the list's veil and its release opens the card). PL.split lays the page glass over exactly that span, as a child of the window (ZeD_PausedLook.lua:263). The glass only eats events, and the card uses none: it reads the raw button at the end of each draw (ItemCard.lua:1900), paused or not. Press on Eat: the pointer is inside, pointerReaches asks win:pointerOn(), which is isMouseOver (Organisms.lua:1846). By javap, UIElement.isPointOver of a window with no parent walks only UIManager.getUI(), never the window's own children, so it says yes and _ptrOwn is true. Release: _dispatchHeaderVerb("EAT") tests only asleep and a nil container, then ISTimedActionQueue.add, which has no pause test. The eat starts when the game plays and the apple is gone. Marks change at once. Everything else under the glass holds back (FocusManager.lua:1683, 1694, 1703; HealthTab.lua:1061; EquipDoll.lua:1122; ZeD_Belt.lua:3245). I grepped every raw button poll in the mod: only these two cards run buttons under the glass. The object card's new window test has the same hole. One slip in the reader's text: the game's item menu stops at createMenu, line 34 of ISInventoryPaneContextMenu.lua; line 943 is another function.
- Fix:
  The reader's fix is right, at both places. ItemCard.lua:1520-1521: `local on = lx >= 0 and ly >= 0 and lx < self:getWidth() and ly < self:getHeight() and not (ZeD.PausedLook and ZeD.PausedLook.on() == true) and pointerReaches(win)`. ObjectCards.lua:1969: `if win and (not win:pointerOn() or (ZeD.PausedLook and ZeD.PausedLook.on() == true)) then inside = false; self._covered = true end`. What changes with it: the card's own X, fold headings and scroll bar also wait for play, which is the glass's own rule (it takes every press, the wheel still scrolls); the card still shuts by a click on its row or with B. A press begun while paused stays refused after play resumes. PL.on() is false while the first tour runs, so its card step works. All four hosts of the cards (EquipmentTab.lua:1864, ZeD_CharacterWindow.lua:5630, ZeD_WorldWindow.lua:4726 and 4746) lie under the glass, so no other card goes dead.
- To see it: Open an apple's card, pause with the speed button, click Eat on the dimmed card, then let the game run: the character eats it. One run. With the fix nothing is queued.

### craft1-1 (B) With a controller, a second ingredient's list keeps the first ingredient's stops, and A chooses the first one's item for the second.
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5766-5787 (scrollKey in content._tabStopsRefresh; the alternatives are in it only as their scroll, 5771) and 231-242; CraftingTab.lua:801 (only the count _altItemN); CraftingCore.lua:5680-5703 (the altPick and altItem stops)
- Case:
  Walked with the window's own refresh cut from the file and the real FocusManager, SpatialNav, CraftingCore and tab files, old and new, Craft and Build, list beside the card. Drill Plank, one plank and one screwdriver in reach: A on the first ingredient (list: Plank), Down, A on the second (list: Screwdriver). Count, first and last stop, _altGeo.off 0 and _altItemN 0 stay the same, so the controller keeps craft:altPick:Base.Plank while only Screwdriver is drawn. Up three times (first ingredient, Required, the picture), Left: the focus is on craft:altPick:Base.Plank, drawn nowhere, so no mark. A runs CC.togglePick for slot 2: the choice for ingredient 2 becomes Base.Plank, nothing can be made and Craft is gray. Correction to the reader's path: with one type in the list, Left straight from the second ingredient goes to the Loot list (worldMainInv); with five types each a row is level with it and Left, A does choose the first ingredient's type (slot 2 = Base.A5). Where the two lists differ in length it is right. Second case also confirmed (Craft): one hunting and one kitchen knife, A on Hunting Knife, then A on Kitchen Knife: the stops still hold the hunting knife's item row, Down skips the new kitchen knife row, Up lands on the undrawn hunting knife row and A there chooses the hunting knife again. No guard, clear or other key part stops it.
- Fix:
  The reader's lines, tried and right in both cases, Craft and Build, 480 and 220 units, 0 needless rebuilds in 120 still frames. CraftingCore.lua, CC.render, after `else state._listGeo = nil end` (4806-4808): `state._leftOf = state.altSlotName and (tostring(state.altSlotIdx) .. ":" .. tostring(CC.pickFor(state, state.selected, state.altSlotIdx))) or nil`. ZeD_WorldWindow.lua:5771, after the _altGeo.off part: `.. ":" .. tostring(stk._leftOf)`.
- To see it: Controller, Craft tab, one plank and one screwdriver and no other wood or knife in reach, Drill Plank: A on the first ingredient, Down, A, Up three times, Left (no mark shows), A: the second ingredient's row names the plank and Craft is gray.

### craft1-2 (B) The scroll bars on the Craft tab, the Build tab and the Journal's Recipes page do nothing when pressed or dragged.
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5034-5240 (CC.onClick has no test for a bar); bars set at 3057-3065, 3924-3932, 4238-4246 and drawn at 3248, 4004, 4558; only the wheel reaches them (5308-5312). ZeD_WorldWindow.lua:5200-5208 (the drawer calls onClick and always takes the press), ZeD_CharacterWindow.lua:954 (getActiveScroll is nil for Recipes)
- Case:
  Pressed through the tabs' own onClick with 541 recipes: the list's bar (x 466 to 480, beside the card 226 to 240), the card's bar and the alternatives' bar, each on the down arrow, on the track and with the thumb dragged 60 px. Craft, Build and the Journal's Recipes, 480 and 220 units, old and new: every press came back not taken and the scroll moved 0.0000. The rows' zones end where the bar begins, CC.onClick returns false, the drawer swallows the press, and a search of both windows and all tab files finds no hitY or handleMouseDown for state.scroll, altScroll or cardScroll. getWorldActiveScroll (ZeD_WorldWindow.lua:2373) is used only by the wheel and by tab changes. The wheel still works.
- Fix:
  The reader's lines, tried: all three bars answer arrow, track and thumb on Craft, Build and the Journal, and a press on an open Sort list over the bar only shuts the list. CC.onClick, after the `_optOpen` line (5084), so open lists keep their press: `local bars = { state.altSlotName and state.altScroll or (state._listGeo and state.scroll) or false, state._cardGeo and state.cardScroll or false }` then `for i = 1, 2 do local by = bars[i] and bars[i]:hitY(x, y); if by then bars[i]:handleMouseDown(by); state._barHeld = bars[i]; return true end end`. CC.render, after `state._cardGeo, state._optBox = nil, nil` (4704): `local hb = state._barHeld; if hb then if isMouseButtonDown(0) then hb:handleMouseMove(panel:getMouseY() - hb.y) else hb:handleMouseUp(); state._barHeld = nil end end`. Prefer this to ZeD.Molecules.scrollBar, which reads the mouse while it draws and would take presses meant for an open list. The station pages on the Craft tab draw the same bar and hand it only the wheel (StationAppliance.lua:1339 and 1367, StationGeneral.lua:337 and 358, StationMachine.lua:504 and 532; read, not walked): made as two small CC functions, the press and the hold can serve them too.
- To see it: Craft tab, Show: All: press the bar's down arrow, then drag its thumb: the list stays. The same on the Loot list moves it.

### craft1-3 (B) With a controller, B on an open recipe card leaves the focus on Show at the foot of the Craft tab, not on the recipe's row.
- From: commit b01467473
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5919-5929 (CC.padBack, 5927) and 5858-5864 (_gpReturnTo used once and cleared); ZeD_WorldWindow.lua:5841-5843 and 5875 (the named place counts only when the stops are put in)
- Case:
  Walked old and new, 480 and 220 units: Craft tab, A on R03's row (card open, focus on Craft), B: the card shuts and the focus is on craft:showMenu; the same from Required and from an ingredient; from the picture it lands on craft:sortMenu. The first refresh after B still sees the last draw's stops (same count, ends and key), so nothing is put in, while buildFocusables has already named the row's place and cleared _gpReturnTo. A frame later the card's stops are gone and the old number is clamped to the end of the set. QA's own game log of Nov 25 (logs_2026-11-25_18-52, DebugLog line 2189) shows the same: the card shut, the pad on craft:showMenu. Build is right, because it asks with focusByIdSoon.
- Fix:
  The reader's line works but has two side effects: B pressed while the focus is on another recipe's row would pull it off that row (today it stays), and on the half card above about 210 frames a second focusByIdSoon's 60 ticks end before the 0.28 s slide (Build has that today). Better, tried on Craft, Build and the Journal at 480 and 220 units, 60 and 250 frames a second: hand the stop over at 5874, `el.onCancel = function(w, e) return CC.padBack(state, e) end`, make it `CC.padBack(state, el)`, and in place of the _gpReturnTo line: `if not (el and el.craftKind == "recipeRow") then local Fo = ZeD.Input and ZeD.Input.Focus; if Fo and Fo.focusByIdSoon and state._focusWin then local p = state._pickPrefix or "craft"; Fo.focusByIdSoon(state._focusWin, p == "jrecipe" and "charTabContent" or "worldTabContent", p .. ":row:" .. tostring(name)) end end`. For high frame rates on the half card: FocusManager.lua:2823 add `till = getTimestampMs() + 1000` to the request, and 2885 `if done or (f.tries <= 0 and getTimestampMs() >= (f.till or 0)) then`. ZeDUI/tools/qa/cb_craft_fixes_sim.lua:372, 375 and 376 check the old field and the old line and must follow.
- To see it: Controller, Craft tab: A on a recipe's row, B: the mark is on Show at the foot, not on the recipe's row. Or cr_tab.lua case 9, the first C13 note.

### craft1-4 (B) With a controller, B or Back out of an ingredient's list beside the card lands on another recipe or on Category, not on the ingredient.
- From: asked as c05-B4
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5919-5923 (CC.padBack), 5713-5722 (the strip's Back stop), 5843-5856 (the way back is kept only for the half card); BuildingTab.lua:811-815
- Case:
  Walked old and new, Craft and Build, list beside the card (480 units), R07 open with three types in its list. B on the first, second or third type: the list closes and the focus is on R02's, R03's or R04's row, the stop with the same number. After A on Log and B the focus is on R03's row; A there opens R03 and the Log choice for R07 is gone. B or A on Back lands on the search box (craft:search), not on Category as the reader has it; on the Journal, A on Back lands on the first recipe's row. On the half card the new code is right. QA's game log (line 2192) shows it: B in the alternatives goes back to the card, the pad on craft:row:AddACigarette.
- Fix:
  The reader's lines land right but also pull the focus to the ingredient when B is pressed on another ingredient, Required, Craft or the search while the list is open (today it stays there). Better, tried on Craft, Build and the Journal, 480 and 220 units, with craft1-1's key and craft1-3's `el`: `local ALT_STOPS = { altPick = true, altItem = true, altBack = true, altOwned = true }`, and in CC.padBack(state, el) under `if state.altSlotName then`, before CC.exitAltMode(state): `if el and ALT_STOPS[el.craftKind] then state._padAltIdx = state.altSlotIdx end`. The strip's Back stop (5719-5721): `state._padAltIdx = state.altSlotIdx; CC.exitAltMode(state)`, not CC.padBack, which would shut the card if the list had already been left. BuildingTab.lua:812: `if state.altSlotName then return CC.padBack(state, e) end`.
- To see it: Controller, list beside the card: A on an ingredient with choices, move into its list, A on a type, B: the mark is on another recipe's row, not on the ingredient. Or cr_tab.lua case 9, the second C13 note.

### craft1-5 (B) With a controller, the Journal's recipe card keeps the stops of the recipe opened before it, so Open in Craft opens that other recipe.
- From: commit d2b29af91
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7309-7321 (the Recipes page's scrollKey: list scroll, card scroll and height, open lists; neither the recipe nor the list); CraftingCore.lua:5785-5794 (actOpen holds the old zone's rd), 5661-5679 (slotAlt holds the old inputDef)
- Case:
  Walked old and new with the Character window's own refresh, list beside the card (480 units): A on R03, Down, A on R04 of the same shape (two ingredients, the second with a choice, one output). The card shows R04. Right, Down, Down, Down to jrecipe:actOpen, A: Open in Craft opened R03. A on the ingredient's row lists the types of R03's saw (Saw, CrudeSaw3) while R04 is shown. Second case: two categories of 11 recipes each, the first shown and then the second: the stops stay R01 to R11 while R12 to R22 are drawn, and A on the first one opens R01, which is not in the list. In the game's scripts Saw Large Branch and Saw Log have cards of one shape, and Knapping and Masonry have 11 craft recipes each. Nothing else in the refresh marks the set as changed: extScrollKey is nil for the Journal and findKey is empty. A scroll or a fold in between puts it right. On the half card a second recipe cannot be reached with the controller (craft1-6), so only the category case shows there.
- Fix:
  The reader's line, tried: R04 opens, its own types are listed, the rows follow the category, 0 needless rebuilds in 120 still frames. ZeD_CharacterWindow.lua:7319, add `.. ":" .. tostring(stk._selEntry) .. ":" .. tostring(stk._leftOf) .. ":" .. tostring(stk._sections)`. _selEntry is stamped by the draw (CraftingCore.lua:4769) and is the recipe's own table, so it holds still; _leftOf is craft1-1's and only does no harm here.
- To see it: Controller, Character window, Journal, Recipes, list beside the card: A on Saw Large Branch, A on Saw Log, Right, Down to Open in Craft, A: the Craft tab opens on Saw Large Branch.

### craft1-6 (B) With a controller on the half card, a recipe opened in the Journal cannot be closed and the list is gone.
- From: commit 1905d5b65
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5871-5878 (B is given only for prefix craft; Build adds its own at BuildingTab.lua:806-825), 4822 (the Back key's zone cardBack has no stop in CC.buildFocusables), 2210-2214 (A on the open row leaves the card open)
- Case:
  Walked old and new. Half card (220 units), Journal, Recipes: A on R03: no rows drawn, the Back key drawn. The stops are the pages, the picture, Required, the ingredient, Creates, Open in Craft, Category, Sort and Show. A on each in turn: none shuts the card. B on each: no job there, so FocusManager.lua:1737 hands it to the running action, which stops, and the card stays. JournalTab.lua:1805-1819 (another page) and changing tabs do not clear the picked recipe, so the list comes back only by a category or search that leaves the recipe out, or by closing the window. Beside the list (480 units, what most screens get) the list stays usable, but B on the open card also stops the running action and leaves the card open, the fault C13 mended on Craft. Correction to the reader's setting: 1280x720 at UI scale 2.0 cannot be reached by a player, because the scale is capped (it draws at 0.75 and the full card fits); only QA's ZeD.Scale.override gets there. By the mod's own sums the Journal is the half card on 4:3 and 5:4 screens on Auto (1024x768, 1280x960, 1280x1024, 1600x1200) and at 1920x1080 with the game's font size at 33 px or more together with Large text.
- Fix:
  The reader's line (`if prefix ~= "build" and state.selected then`, with craft1-3's landing) shuts the card, but the recipe rows' stops are kept from frame to frame and would keep that B after the card is shut: B on a row then does nothing (already so on Craft today). Better, tried on Craft and the Journal at 480 and 220 units, one shared B put on while a card is open and taken off when none is, in place of 5871-5878: `if prefix ~= "build" then local b = state._cardB; if not b then b = function(w, e) return CC.padBack(state, e) end; state._cardB = b end; for _, el in ipairs(elements) do if not state.selected then if el.onCancel == b then el.onCancel, el.promptB = nil, nil end elseif not el.onCancel then el.onCancel, el.promptB = b, getText("UI_Close") end end end`. It needs craft1-3's padBack, which lands on charTabContent for the Journal: B shuts the card, all rows are back, the focus is on the recipe's row, and a second B goes to the running action as before.
- To see it: A 1280x1024 window (or 1280x720 with ZeD.Scale.override = 2.0), controller, Journal, Recipes: A on a recipe, then B, then A on every stop: the card stays and the list is gone. On any screen: start a long action, open a recipe in the Journal, B: the action stops and the card stays open.

### craft2-2 (B) The lean-to shelter, the forges, the blast furnace, the stone mill, the stone quern and the leather shelter cannot be built from the Build tab: their materials are carried first and never fit in the inventory.
- Where: 42/media/lua/client/ZeD/BuildingTab.lua:610-617 (the same loop in the cursor's tryBuild; old version 613-620)
- Case:
  The same loop, but there before today. These pieces are neither walls nor stairs: I read their tile definitions and none has a wall, window or door frame property. So the game's walk for them is walkAdjSquares with keepActions true (ISBuildIsoEntity.lua:29), and the moves added on Nov 25 2026 were kept in the old version too. The asked list gives the stable line the same code.

  Lean-to: 20 branches 40, 4 stones 4, 4 logs 36, 5 long sticks 10, 2 rags 0.2, so 90.2. With 4.5 carried, the branches and stones go in (48.5) and the first log does not fit. Everything stops after about 46 s with no shelter and no word, and a second click stops at once. The game's own window builds it from the pile in about 2 s.

  I added up the inputs of the build pieces from the game's scripts, tools left out: advanced forge 118, forge 78, stone mill 67, blast furnace 62, primitive forge 60, leather shelter 51.2, stone quern 51. None of them can ever fit in 50. The tarp shelter (48.2), the pottery wheel (47.2), the simple loom (46.4) and the log gate (45.5) fit only when he carries next to nothing. I found no guard or setting that lets them through; only the unlimited carry cheat does, or being invisible under -debug.
- Fix:
  The change given under craft2-1; nothing more is needed. In my run the lean-to and the stone quern are then built from the pile in about 2 s, as in the game's own window.
- To see it: One run, with the piece that takes the fewest things. Masonry 1, p:setInvisible(false), p:setUnlimitedCarry(false), build cheat off. Put Base.StoneWheel, two Base.StoneWheelSmall and one Base.Handle on two floor tiles beside him. Build tab, Stone quern, click the next tile. After about 6 s he holds the wheel and one small wheel (35 more than before), the queue is empty and there is no quern. With the fix nothing is picked up and the quern stands after about 2 s.

### hud1-1 (B) The alarm key on a watch with hands that was never set arms an alarm that can never ring, and the plain clock reads "Alarm -1:-1"
- From: asked as c42-B3; commit e1fbd2ee1
- Where: 42/media/lua/client/ZeD/ZeD_Watch.lua:456-459 (_alarmToggle), called from ZeD_Watch:_act at 983 (alarmtoggle) and 986 (alarm)
- Case:
  I ran the real ZeD_Watch.lua and PhysPx.lua, new and old, with stand-ins for the game's objects. Both ran in Lua 5.1, and the new ones also in the game's own Lua engine outside the game. Start: a Base.WristWatch_Left_ClassicBlack as the game makes it, hour -1, minute -1, not armed (AlarmClockClothing's constructor; randomizeAlarm returns at once for a type with Classic in its name). One press of the Alarm key gives armed true, hour -1, minute -1. The lamp and the ALM light come on, the kept reading is -1:-1, and -1:-1 armed is sent through syncAlarmClock. update() rings only when the hour and minute equal the game's clock, so over a whole day of minutes it never rang (my stand-in for update(), written from its bytecode). With Simple watch the clock says "Alarm -1:-1" (737, 792), and the face's setting says "AL -1" (289). The sleeping screen's clock also lights its alarm dot, because Overrides/Sleeping.lua:59 asks only isAlarmSet, so the player goes to bed told the alarm is on. ClassicGold does the same. ClassicBrown and ClassicMilitary have no alarm or set key on their faces, so there the controller wheel's Alarm slice (ZeD_DpadWheels.lua:1722) or the plain clock arms them. What I looked for to stop it and did not find: the toggle has no guard, no other code in the mod gives such a watch an hour, and the game offers Set Alarm only when isDigital() (ISInventoryPaneContextMenu.lua:914). What limits it: opening the setting first is right (AL OFF, then + gives 0:00 or - gives 23:00), and one + after the press heals it. Old code: the same bare toggle at old 924 and 927; there the text was "Alarm -1:00", so today only the wording of the fault changed.
- Fix:
  The reader's fix is right. In _alarmToggle:
      pcall(function()
          if not item:isAlarmSet() and item:getHour() < 0 then item:setHour(6); item:setMinute(0) end   -- (a watch with hands nobody has set is made at -1:-1, which never rings)
          item:setAlarmSet(not item:isAlarmSet())
      end)
      _alarmSync(item)
  I ran it on all four classic watches: armed at 6:00, 6:00 is what gets sent, it rings, off and on again keeps the hour, + goes to 7 and - to 5. A digital watch always has an hour, so it never takes that line. 6 is the hour the file already falls back to (463, 922, 942).
- To see it: Wear a new Base.WristWatch_Left_ClassicBlack, wait a frame, then: local it = ZeD.Watch._wornWatch(getPlayer()); print(it:getHour(), it:getMinute()); ZeD.Watch.act("alarm"); print(it:isAlarmSet(), it:getHour(), it:getMinute()). Now: -1 -1, then true -1 -1. After the fix: -1 -1, then true 6 0.

### lists-3 (B) After Reset this window (or Reset both windows) with bags side by side, the Character list's headings, folds and stack arrows do nothing and a row dragged by its name goes nowhere.
- Where: 42/media/lua/client/ZeD/Organisms.lua:1692-1695 (resetChar); the Character list's _onPrerender (ZeD_CharacterWindow.lua:7092-7224) has no guard like ZeD_WorldWindow.lua:5567-5570
- Case:
  Loot tab, Ctrl-click a worn bag (at scale 1 the bag's column is at x 0-219, main's at 252-471). Then Reset this window, Reset both windows (ZeD_WindowMenu.lua:326-329) or the Select wheel's Reset windows (ZeD_DpadWheels.lua:835-837). resetChar empties win._mcSelected, but content._colStates stays: only exitMultiContainer and rebuildColStates write it, and closeColumns does nothing once nothing is selected. The list is now 372 wide, shows main alone and draws from the panel (InventoryRenderer.lua:5151-5153), while every press asks the old columns (getColumnAtX, ZeD_CharacterWindow.lua:609-618). Replayed outside the game with the real reset, presses and drop (checked/lists/reset.lua): the heading at x 100 and at x 340 sorts nothing, only the gap at 220-251 works; a stack's arrow and a category left of 220 do nothing; a row dragged by its name to the crate counts as coming from the bag, so 0 moves are queued (InventoryRenderer.lua:5032-5033); a saw from the crate let go on the list's left part goes into the bag though main shows (4964-4971). It lasts until columns are opened and closed again.
- Fix:
  First line of resetChar: `if ZeD_CharacterWindow.closeColumns then ZeD_CharacterWindow.closeColumns(charWin) end`. It is what Go to saved position does (ZeD_WindowPlaces.lua:215). It must come before the reset empties _mcSelected; the width and place it sets are overwritten by the reset's own lines. It also puts _activeContainer back to main, which the reset leaves on a bag that was shown alone before the columns opened. Replayed: every press works again and the window ends at the same place and width.
- To see it: Loot tab, Ctrl-click a bag, window menu, Reset this window, then click a heading: nothing sorts. Or after the reset `local w = ZeD_CharacterWindow.getWindow(0); print(#w._mcSelected, w._mainContent._colStates and #w._mainContent._colStates)` prints 0 and 2 (should be 0 and nil).

### lists-4 (B) Take marked, Move marked and Drop marked move only one thing of each picked closed stack.
- Where: 42/media/lua/client/ZeD/InventoryRenderer.lua:752-764 (padMarkedAll), read by ContainerControls.lua:749-752 (the buttons at 984-998, 1113-1125, 1133-1145) and by the controller's X (InventoryRenderer.lua:1006-1018, 1118-1127)
- Case:
  World window, a crate with a closed stack of 20 nails, one of 12 screws and 6 single things. Pick all, or a double-click on empty space, marks one thing a row (zedSelectAll, ZeD_WorldWindow.lua:6358-6370, ZeD_CharacterWindow.lua:7580-7592), and a closed stack is one row: 8 picks. The help line widens closed stacks (InventoryPicked.gather) and says 38 of 38 picked; the button's help says Take the 8 marked. Pressed, padMarkedAll hands back those 8 as they are, the marks are cleared and moveItems queues 8 moves (ContainerControls.lua:253-299): 19 nails and 11 screws stay with nothing picked. One plain click on the nails' row and the button: one nail. Move marked, Drop marked and the grid do the same; the controller meets it with A on Pick all, then X (hold A on a row is fine, it marks the whole stack). A drag of the same rows takes all 38 (dragItems, InventoryRenderer.lua:4826-4845). Replayed outside the game with the real functions of both windows (checked/lists/marks.lua): 38 on the line, 8 sent.
- Fix:
  padMarkedAll gives back what the line counts: `if not cnt then return nil end`; `local set, n = ZeD.InventoryPicked.gather(cnt, cnt._colStates, cnt._playerObj)`; `if n == 0 then return nil end`; `local out = {}`; `for it in pairs(set) do out[#out + 1] = it end`; `return out`. Replayed: 38 on the line, 38 in the button's help, 38 sent, and one thing picked out of an open stack still goes alone. No cost a frame: the button row is built only on a change or its timer (ContainerControls.lua:1275-1284). One line goes with it, or the item card's More becomes the menu of the whole stack while the card's other buttons act on the one thing: ItemCard.lua:1213 `if all and IR.padMarkCount(w) > 1 then` in place of `#all > 1`. The menus over several picked rows hand over the same unwidened picks (padMarkedItems, InventoryRenderer.lua:789-796; right click, ZeD_CharacterWindow.lua:665-668, ZeD_WorldWindow.lua:2500-2503) and want the same cure.
- To see it: The steps above. Or with a crate on show `local c = ZeD_WorldWindow.getWindow(0)._mainContent; c:zedSelectAll(); local _, n = ZeD.InventoryPicked.gather(c, c._colStates, c._playerObj); print(n, #ZeD.InventoryRenderer.padMarkedAll(c))` prints 38 and 8 (should be the same number).

### lists-5 (B) The arrow between two columns sends only one thing of a picked closed stack.
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7646-7669 and ZeD_WorldWindow.lua:6423-6442 (the arrow's press); the test it fails is InventoryRenderer.lua:4894 (handleDrop)
- Case:
  Loot tab, bag beside main, a closed stack of 20 nails in main. A click on its row picks its first thing (ZeD_CharacterWindow.lua:7836-7837) and the release clears _dragSourceCol and _dragSourceInv (7940-7941). The arrow to the bag: items is that one thing (7654-7657), handleDrop widens closed stacks only while content._dragSourceInv is set, which it is not, the arrow's own zone gives the target (InventoryRenderer.lua:4915-4927) and one move is queued (5026-5049). One nail goes, 19 stay and the pick is gone, though the help line said 20 picked. Replayed outside the game with both windows' real press and the real handleDrop (checked/lists/marks.lua): 20 on the line, 1 sent; with everything in main picked, 38 on the line, 8 sent.
- Fix:
  In both windows, round the call: `self._dragSourceCol, self._dragSourceInv = srcCol, srcCs.inventory` before `handleDrop(self, items, srcCs.inventory)` and `self._dragSourceCol, self._dragSourceInv = nil, nil` after it. Both are needed: dragItems reads the column for its stacks and its open ones. Nothing else in handleDrop then behaves differently from a drag. Replayed: 20 and 38 sent, one thing out of an open stack still goes alone, nothing left set after it.
- To see it: Loot tab, Ctrl-click a worn bag, click a closed stack in the main column, press the arrow to the bag: one thing moves, the rest stay.

### lists-7 (B) With the controller and columns side by side, walking down a column leaves its view: that column never scrolls, and from the main column it is the bag's that runs.
- Where: 42/media/lua/client/ZeD/InventoryRenderer.lua:4597-4642 (renderMultiColumnContent, where a column's state is bound) and 3818-3841 (the scroll follow)
- Case:
  Controller, hold A on a worn bag in the strip (bag left, main right, main longer than its view). Down past the last row on show moves to the next row though it is out of view, and its onFocus sets content._gpFocusedRowItem (ZeD_CharacterWindow.lua:2012-2014; side columns 2183-2187, ZeD_WorldWindow.lua:1368-1372). On the next drawing the bag's column goes first, with main's row places of the last frame still on the panel. A long bag finds the row there and scrolls its own list, and the row counts as followed. A short bag skips the follow; then main looks in the bag's places, finds nothing, and 3840 counts the row as followed all the same. Main never scrolls and the mark leaves the view. Rows carry no scrollView, so nothing else brings them back. Replayed outside the game (checked/lists/cols.lua), bag 40 rows, main 60, 10 in view: down main the mark is out of view on 50 of 60 rows, the bag's list ends at its foot and main's stays at the top; down the bag 30 of 40. The World window's Loot columns use the same function.
- Fix:
  Two lines, both needed. In the loop before `renderItemList(self)` at 4642: `self._itemRenderYMap = cs.itemRenderYMap`. In the follow, move `self._lastPinnedRowItem = self._gpFocusedRowItem` inside `if focY then`, so a column that does not hold the row leaves it to the next. After the columns are drawn the panel still has the last column's places, so the other readers see what they did. Replayed together with the fixes of lists-1 and lists-6: the row stays in view down either column (one row short by 1 px, the follow's own rounding), and only the column walked scrolls.
- To see it: Controller, hold A on a worn bag in the strip, then Down in the main column past its last row on show: the mark goes out of sight. Or with two columns open and the controller's marks showing `local c = ZeD_CharacterWindow.getWindow(0)._mainContent; local m = c._colStates[#c._colStates]; c._gpFocusedRowItem = m.flatItems[#m.flatItems]`, and a frame later `print(m.scroll.scrollPos, c._colStates[1].scroll.scrollPos)`: main's is 0 (should be 1); the bag's is 1 when its list is longer than its view.

### lists-8 (B) With the controller in a side column, the mark jumps to the column's first row each time the thing it is on leaves.
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:2350-2360 (_refreshCharMCZones) and ZeD_WorldWindow.lua:6102-6113 (content._focusRefresh)
- Case:
  Controller, bag beside main, the mark on the bag's fifth row, X. When the thing has left, the column's stops are made again, the search for win._gpFocusedMCItem (the thing that left) finds nothing, preserveIdx stays 1, keepToggleIdx hands it back for a row (InventoryRenderer.lua:1320-1334), and the focus is on stop 1. In list view no row shows a mark at all, because a row is marked only when it is also content._gpFocusedRowItem, still the thing that left (3186-3190); in grid view the first cell shows it (2077, 2099). X again sends the column's first thing, which the player did not choose; Down goes to its second row. X on a closed stack does it as soon as its first thing has gone. The main lists keep the row that took its place (ZeD_CharacterWindow.lua:2589-2610, ZeD_WorldWindow.lua:6049-6079). Replayed outside the game with both windows' real refresh (checked/lists/col_leave.lua): fifth of ten leaves, focus on stop 1, list mark none, in the tree of this morning (d9a51de3f) and in the new one.
- Fix:
  At both places, in place of the search: `local at, found, rows = 1, false, 0`; `for _, z in ipairs(win._focusRing or {}) do if z.zone == zoneName then at = z.focusedElementIdx or 1; break end end`; `local preserveIdx = at`; `for i, el in ipairs(newEls) do if el.item then rows = i; if el.item == win._gpFocusedMCItem then preserveIdx, found = i, true end end end`; `if not found then preserveIdx = math.min(at, math.max(1, rows)) end`. Then keepToggleIdx, setRingZoneElements and setZoneFocusable as now, and after them: `local el, fz = newEls[preserveIdx], Focus.getFocusedZone(win)`; `if not found and el and el.item and fz and fz.zone == zoneName then win._gpFocusedMCItem, win._mainContent._gpFocusedRowItem = el.item, el.item end`. The reader's version lacks content._gpFocusedRowItem: replayed, the right row acts but list view shows no mark until the next press. It also tests _gpFocusedMCColIdx, which nothing clears when the focus goes to main's rows. Main's refresh runs before the columns' in both windows, so this write stands. Replayed: the mark goes to the row that took its place, to row 9 when the last of ten leaves, another column keeps its own place, and the view button keeps the focus.
- To see it: Controller, a worn bag opened beside main with hold A, the mark on its fifth row, X, wait until it has gone: no row shows the mark (in grid view the first cell does), and `print(ZeD.Input.Focus.getFocusedElement(ZeD_CharacterWindow.getWindow(0)).itemIndex)` prints 1 (should be 5).

### menu1-2 (B) A co-op host invites a friend, types a letter in Find, and the page says Deny for that friend, who is turned away the next time the host hosts.
- From: asked as c34-B2; commit 83e607aef
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuPlayers.lua:541-550 (the Invite button in MM.pages.invite.band); the loss runs through :402-407 (IV.find) and :376-383 (IV.fill)
- Case:
  Co-op host with Steam, invited.ini empty. Find "al", pick Alex, Invite: the game's clickInvite sets invited[Alex] = true and sends the invite, but writes no file (InviteFriends.lua:96-102). Type the next letters in Find: IV.find, IV.fill, the game's fillList, whose last line is loadInvitedFile. That empties `invited` and reads the file back (:52, :242-252), so Alex's row now says Deny although the server was just told to let him in. Invite Bob and go Back: the file is written with Bob only. The next time the host hosts, only the file's names are sent to the server, so Alex is refused until he is invited again. I ran it with the game's own fillList, clickInvite, loadInvitedFile and saveInvitedFile and the page's own button and Find. Old and new both gave: Alex Allow, then Deny after the letters, Deny at the next hosting, file [Bob]. Allow and Deny are right now (saved at the press, :537). The Invite button is the half of c34-B2 that was left. Nothing else saves in between: the only other save is on leaving the page (:574), and the game's own refresh returns while its screen is hidden (:236-240).
- Fix:
  Inside the existing pcall, right after `g:clickInvite()` (:547):
  if g.saveInvitedFile then g:saveInvitedFile() end
  That is one write for each press. The game's file table does not check who calls it (javap of zombie.Lua.GameFile), so it works from ZeD's code. In the run Alex stayed on Allow after the letters and at the next hosting. mp_leftovers_sim.lua only asks for at least one save, so it stays green. Its stand-in fillList never reads the file back, so a new check belongs beside c34-B2 in faults_menu_sim.lua.
- To see it: As a co-op host with Steam on and one friend: Escape, Invite, pick the friend, press Invite, then type a letter of the name in Find. The tag goes from Allow to Deny.

### menu2-9 (B) In the Lua console's scratchpad, a new script typed or pasted over a saved one with Ctrl+A still silently replaces the saved one when both start with the same line.
- From: asked as N6; commit 1e11fdae2
- Where: 42/media/lua/client/ZeD/ZeD_DebugConsole.lua:908-909 (W:startNaming), with 688 (W:_padKeys), 937 (W:nameDone) and 1586 (W:useSide)
- Case:
  In the scratchpad type `local p = getPlayer()` and `print(p:getX())`, Save snippet, Enter. nameDone (937) keeps the name in _snipName and the box still holds the script. Ctrl+A, then type or paste a second script with the same first line (`local p = getPlayer()` and `p:Say('hello')`). The game's box puts the new words in place of the selection in one assignment (javap: UITextBox2.putCharacter and pasteFromClipboard), so no frame sees an empty box and line 688 never drops _snipName. Save snippet: nameFrom gives the same first line, it equals _snipName, so 909 skips freeName, the old name is offered, and Enter makes S.saveSnippet (ZeD_ConsoleScratch.lua:224-239) put the new code in place of the first. Run with the real files on the project's own stage: 1 snippet left, the first script's code gone, the band only says Saved. The same when the snippet was clicked in the column and pasted over. Emptied first, or run first: 2 snippets, as Build meant. The old code gives 1 in every order. Nothing keeps a copy: the history holds runs only.
- Fix:
  Keep line 688 as it is (Build's sim looks for its text) and let the name go too when the words were replaced whole. In W:_padKeys, right after `local prev, pc = self._padPrev, self._padCur` (689):
  ```lua
      -- (so does one typed or pasted over whole, Ctrl+A first: the game puts the new words in at once, no empty box between)
      if prev and text ~= prev and (#text == 1 or (cursorOf(inp, text) == #text and text:sub(1, #prev) ~= prev
          and prev:sub(1, #text) ~= text)) then self._snipName = nil end
  ```
  Tried on a copy: every order above keeps 2 snippets, a snippet loaded and given one more line still saves over itself, and faults_menu_sim, console_scratch_sim, console_log_sim and debug_console_sim all pass. A false hit (the last word selected and typed over) only means "name 2" is offered. Not the reader's one-liner (always freeName): tried too, it offers "name 2" for every changed snippet and fails Build's own check "N6 a snippet opened, changed and saved is still that one". Asking before a replace in the name band would also do, but is more work.
- To see it: Lua console, scratchpad: type a two-line script that starts `local p = getPlayer()`, Save snippet, Enter. Ctrl+A, paste another script with the same first line, Save snippet, Enter. The list shows one snippet, holding the second script.

### mods-1 (B) On 42.23, after Undo picks in a save's list, or Undo picks followed by Discard changes, the mod's old copy still runs while its conflict card says the other mod's copy is used.
- From: asked as c36-B4
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:627-628 (drawConflictExtra: no pick kept, so the plain card) and 645-661 (undoPicks: drops the pick for every list, turns ZeD picks off only in the list on screen, 657); the plain card's words ZeD_MainMenuMods.lua:2516 and Copy details 2541; ZeD_ModPicks.lua:181-188 (countIn reads only the kept list), 294-295 (sync leaves at once without a writer); ZeD_ModScan.lua:232
- Case:
  Run in the simulated menu with the real old and new files and no file writer, as on 42.23 (javap on the game's jar: getModFileReader is there, getModFileWriter is not). ModA and ModB both ship media/lua/client/x.lua, pick=x.lua|ModA, ZeD picks holds the text "A old" and is on in the player's own list and in a save's mods.txt.
  1. Main menu, Mods, ModA, Conflicts, Undo picks, Accept. ZeD picks goes off in the own list only. ZeD_picks.txt, one file for all lists, now has only held=x.lua.
  2. The save's own list: ZeD picks is still on and last, so x.lua runs from ZeD picks ("A old"; the game's loadMod lets the last mod's path win). The card says "ModB loads later, so its copy is the one the game uses; ModA's copy never runs", the tag says 1 conflict, the Files tab and Copy details name ModB, and there is no Undo picks button left to end it.
  The same happens with the lists the other way round (the reader's case), after Undo picks then Undo changes or Discard changes, and after Undo picks in a server's list.
  I looked for something that stops it and found nothing: ZeD picks' mod.info has no versionMax, so 42.23 keeps it on, and undoPicks is the only code that turns it off.
  A wider way in, with no click on 42.23 at all (also run): a pick undone on an earlier game leaves held=x.lua with ZeD picks on. Its copy is now frozen. ModB updates, and ModB's older file runs while the card says ModB's own copy does.
  Old files: the same wrong card in every one of these, and in the list on screen too.
  Grade: B rather than the reader's C, as the parent c36-B4 was graded for the same few players. This is the part of c36-B4 that was not built: its fix also asked for words on the conflict card, in the Files tab and after Undo picks.
- Fix:
  The reader's held card is right, with two changes: leave out switched-off files (the held copy there is the empty one), and on 42.23 let Undo picks keep the pick, so the state no longer arises. One change covers mods-1 and mods-2.

  ZeD_ModPicks.lua, after canWrite (117):
  function P.inForce()   -- do picks count in the list on screen? On 42.23 only while ZeD picks is on there
      if P.canWrite() then return true end
      local m = ModSelector and ModSelector.instance and ModSelector.instance.model
      local h = m and m.mods and m.mods[P.HELPER]
      return h ~= nil and h.isActive == true
  end
  function P.heldIn(paths)
      if not picks then load() end
      local n = 0
      for _, path in ipairs(paths) do if held[path] and not offs[path] then n = n + 1 end end
      return n
  end

  undoPicks (Panes 645), first lines; the block at 654-660 then goes:
  if not P.canWrite() then
      local m = model()
      self._picksOffWith = nil
      m:forceActivateMods(m.mods[P.HELPER].modInfo, false, true)
      self:dirty()
      MM.clickSound()
      self:say(ZeD.tr("UI_ZeD_Mods_SayPicksOff"))
      return
  end
  The pick stays in ZeD_picks.txt on purpose: it is still true in every list that has ZeD picks on, and Undo changes or Discard changes then puts everything back.

  drawConflictExtra (Panes 628), for copies already held with no pick:
  if n == 0 then
      if P.canWrite() or not P.inForce() or P.heldIn(e.things) == 0 then return nil end
      -- the plain card's title and file line, then UI_ZeD_Mods_HeldWhy, then one button: Undo picks (self:undoPicks(e))
  end

  Words, in every language file:
  SayPicksOff: "ZeD picks is off in this list, so every file picked or switched off follows load order again. Reload to put it in place."
  HeldWhy: "ZeD picks still holds an older copy of this file and loads last, so that copy runs. Undo picks turns ZeD picks off in this list, and load order rules again."
  One sentence more in UI_ZeD_Mods_FilesGameNoWrite: "ZeD picks runs the copies it holds as they are, however old, until it is turned off in this list."

  Tried in the simulated menu together with the mods-2 lines, through every way above: cards, tags and Files tab matched what runs (15 wrong lines with today's files, none after), the held card showed and its button ended it, and a game that can write copies behaved as it does now. Not tried in the game.
- To see it: Needs a prepared helper. Two mods that ship the same media/lua/client/x.lua with different text; a hand-made x.lua that prints a line, put in ZeD_Picks/common/media/lua/client; the line pick=media/lua/client/x.lua|ModA in Zomboid/Lua/ZeD_picks.txt; ZeD picks on at the main menu and in a save. Main menu, Mods, ModA, Conflicts, Undo picks, Accept. Then open the save's own mod list: ZeD picks is still on, ModA's card says ModB's copy is the one used, and there is no Undo picks. Load the save: the printed line is in console.txt.

### lists-2 (S1) The World window still makes every row's controller stop again on every frame its list scrolls, for a mouse player too.
- From: asked as c24-S1; commit e729e660f
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5980-5999 (content._focusRefresh, from 5918), its builder 1705-1839; the columns 6095-6116; win._focusFresh 5905-5911
- Case:
  Mouse only, the World window at a crate with 300 different things, the wheel or the thumb. _rowGeoChanged (3425-3435) holds the scroll position, so every frame the list moves dirty is true and _buildWorldInvRowFocusables runs over all 300 rows, not only those in view: one table and eleven functions a row (six in the builder, five in padItemButtons, InventoryRenderer.lua:1042-1094), thrown away on the next frame. The stops are made for every player (the ring at 4382), and Focus.stopsMayWait is asked only for the tab's stops (6125-6132). A Loot column does the same (_worldMCColumnDirty has the scroll position, 1513-1517). The Character window got the gate in this lot (ZeD_CharacterWindow.lua:2432-2636, 7412-7487); the World window did not. Replayed outside the game with the real refresh and builder (checked/lists/world.lua): 60 scrolled frames, 60 builds, 18,060 stops, about 640 KB and 1 ms a frame in plain Lua 5.1, which is not the game's Lua. Not timed in the game. S1 at 300 rows and up, S2 under about 100.
- Fix:
  Let only the places wait. A row gone or come still builds at once, so the World window's own branches (the column's stand-in, the ground's button, another container, the remembered row) stay as they are. 1) Move 5926-6119 (the list and the columns) into a function of its own, content._listStopsRefresh(self, Focus, waits), as content._tabStopsRefresh is; _focusRefresh calls it with `Focus.stopsMayWait and Focus.stopsMayWait(win) or false`. 2) Line 5980 becomes `if ZeD_WorldWindow._rowGeoChanged(win, self) then win._invStopsStale = true end` and `if win._invStopsStale and not waits then dirty = true end`; the first line inside `if dirty then` is `win._invStopsStale = nil`. 3) Columns: while waits, no loop, `win._lastMCSnap = nil` and, with columns open, `win._sideStopsStale = true`; otherwise `win._sideStopsStale = nil` and the loop as now. 4) win._focusFresh calls the new function with waits false when either flag is set. The object card's block must neither wait nor run from _focusFresh: it can take the focus (_grabFocus, claimFocus, 6163-6197). Replayed: 0 builds in the same 60 frames, one build when a thing leaves meanwhile, and every stop's place right at the controller's first press. Copying the Character window's whole gate works too but needs its remembered-row step for the World's extra branches.
- To see it: Mouse only, ZEDQA_FRESH_STOPS off: `local F, n = ZeD.Input.Focus, 0; local o = F.setRingZoneElements; F.setRingZoneElements = function(w, z, e, ...) if z == "worldMainInv" then n = n + 1; ZEDN = n .. " builds, " .. #e .. " stops" end; return o(w, z, e, ...) end`, drag the World list's thumb for a few seconds, then `print(ZEDN)`: one build a moved frame, each of the whole list. The same count on "charMainInv" stays still.

### compat-1 (S2) On This Is Your Life's four hometown pages every word is measured, shortened and wrapped again on every frame, with any theme but solid Light.
- From: commit b6a6c61b0
- Where: 42/media/lua/client/ZeD/ModSupport/TIYL_Screen.lua:101-111, Z.inPlayer (called every frame at TIYL_Traits.lua:299, TIYL_Looks.lua:197, and through drawFoot at TIYL_Board.lua:356 and TIYL_Jobs.lua:283)
- Case:
  Dark theme, This Is Your Life on, a new character with a hometown, on the trait form. One frame: the measure store sits on the player's table S. Z.inLight (TIYL_Screen.lua:84-98) tells the store that Light table L stands in for S, so the page's words are measured and kept under L. TIYL_Traits.lua:299 then calls Z.inPlayer for the foot, which sets ZeD.T = S without telling the store. The foot's first button width (Molecules buttonW) finds MC.T (L) ~= ZeD.T (S) in Scale.lua mcOn, 933-941: the store is emptied and epoch goes up by 1, so the kept cuts and wraps in Atoms.lua start over too. At the end sm(L, S) finds the store already on S and does nothing. Next frame every word is measured again.

  RUN in Lua 5.1 outside the game, over the real Scale, Tokens, Atoms, Molecules, Balloon, TIYL_* files and the real Options and Looks windows, with the game's own trait list and words and ZeD's real letter widths. Dark theme, 1920x1080, frame 12, engine measures a frame: trait form 103, looks page 41, board with a hometown picked 33, a job's clipping 22 (plus 7 texts wrapped again), modded jobs' list 17, posters 11, board 10, plain newspaper 7. One store restart a frame on every page. The trait form and looks page give the same counts from 1280x800 to 4K. High contrast and Light at 80% See-through do the same (run on the trait form). Solid Light gives 0, because lightT() hands back the shared table and nothing is swapped. The looks page used made-up clothing names and stubbed game controls, so its count is approximate.

  What I tried in order to refute it: (1) fonts not settled at the menu, so nothing is kept anyway: no, a real game log shows ZeD's role fonts in place before the main menu state ends. (2) Another swap resetting the store every frame anyway: no, every other per-frame assignment of ZeD.T (Balloon, PlayerTheme) tells the store. (3) A foot that measures nothing: no, all four pages always have at least one button.

  Old tree: Z.inPlayer is the same there and Z.inLight told the store nothing, so it restarted twice a frame with the same number of measures. b6a6c61b0 says these pages 'keep the text's measures', but fixed only the outer half. One page got slightly worse with it: the plain newspaper restarted 0 times and measured 0 before, now 1 restart and 7 measures a frame.

  Size: not timed in the game. About a hundred measures a frame at most, on the character pages only, so waste and not something a player would feel. The pages are not main menu only: they also come up at the desk after a death (Overrides/Respawn.lua:35-37 and 72).
- Fix:
  The reader's fix is right. As Build would write it:

  function Z.inPlayer(fn, ...)
      local outer = _outer
      if outer == nil then return fn(...) end
      local L = ZeD.T
      local sm = ZeD.Balloon and ZeD.Balloon.sameMeasures
      _outer = nil
      if sm then sm(L, outer) end   -- (same faces and sizes: the kept measures stay, as in Z.inLight)
      ZeD.T = outer
      local ok, err = pcall(fn, ...)
      _outer = outer
      if sm then sm(outer, L) end
      ZeD.T = L
      if not ok then error(err) end
  end

  Checked in the same Lua 5.1 run: 0 engine measures and 0 restarts a frame once the page is up, on all four pages. Every draw call was identical with and without the fix in 165 of 165 combinations (11 page states, 5 theme and See-through settings, 3 screen sizes). It is safe because ZeD.buildColors writes only colors, border width and alphas, never faces or sizes. No page's draw applies a theme, and when I forced one mid-draw the page still ended up drawn correctly, so no extra guard is needed.
- To see it: Dark theme, This Is Your Life on, start a new character with a hometown and go to the trait form. Print ZeD.Text._measureCache.epoch twice, a second apart (QA script or Lua console). Today it rises by about one a frame; with the fix it stands still. Control: on solid Light it already stands still today.

## 3. There before, small: C (19)

### animals1-2 (C) With a controller, after the arrows step to another washer, dryer or dishwasher, closing the card lands in the item list and not on the gears button that opened it.
- From: asked as c15-B3; also found as animals2-5
- Where: 42/media/lua/client/ZeD/ObjectCards.lua:477-486 (OC.browse); ObjectCardLaundry.lua:360-368 and 839; ObjectCardDishwasher.lua:209-217 and 549
- Case:
  I ran it end to end with the real openObjectCard, closeObjectCard, dropObjectCard, focusSoon and focusWhere and the real laundry and dishwasher files.

  Washer at 10,9 and dryer at 11,9. A on the gears button opens the washer's card, and LD.open sets t.back = { win, zone worldCtl, id worldCtl:obj:ZeDLaundry } on that one table.
  - No step, then B: closeObjectCard first puts the pad on the item list, then def.onClose finds t.back and the pad goes to the gears.
  - Next, then B: e.t is a table made by def.nearby with no back, so def.onClose returns early and the pad stays on worldMainInv, row 1.
  - Next, previous, B: the same. The first look replaced the washer's own table in e.list too, so he comes back to a table without back.

  The dishwasher does the same, and the results are the same in the old and new files. GAMEPAD_SPEC focus rule 7 says that after a card closes the focus returns to the start.

  Two additions to the reader's text. With a tab open under the card the pad lands on the tab (worldTabContent), not on the item list. And keeping the shown tables, the fix the list asked for, would cure only there and back; closing on the other machine would still miss the gears.
- Fix:
  The reader's fix is right and covers both kinds. In OC.browse, lines 484-485 become:
  local from = e.t
  e.t = e.list[i]
  -- (the pad's way back to the button that opened the card goes along: t.back of the laundry and the dishwasher)
  if from ~= e.t and from.back then e.t.back, from.back = from.back, nil end
  e.t._refreshT = OC.REFRESH

  Run with it: the pad lands on the gears after no step, one step, and there and back, for the laundry and the dishwasher. No other card kind uses t.back.
- To see it: A washer with a shirt in it and a dryer beside it. With the controller, press A on the gears button under the washer's list, then the card's next arrow, then the previous arrow, then B. In the console: local w = ZeD_WorldWindow.getWindow(0); print(w._focusRing[w._focusIdx].zone). It says worldMainInv; it should say worldCtl, as it does with no arrow pressed.

### animals1-3 (C) Grab Eggs stops after the first box when he looks at the next hutch with the arrows and comes back.
- From: asked as c15-B3; also found as animals2-3
- Where: 42/media/lua/client/ZeD/ObjectCardHutch.lua:68 (no def.keepShown), 97-107 (grabEggs), 109-131 (chainEggs); ObjectCards.lua:449-466 and 477-486
- Case:
  I traced it and ran the real old and new files.

  Hutch A has 3, 2 and 4 eggs in three boxes and no hens on them. Hutch B stands 3 tiles away. Grab Eggs queues the game's action for box 1 only and keeps boxes 2 and 3 in t.eggChain on A's table. They have to wait there: the game's ISHutchGrabEgg turns invalid when its box is empty, and its stop clears the queue.

  Next at 1 second, previous at 2 seconds: e.t is a new table from def.nearby with no eggChain, so chainEggs returns at line 111 on every refresh. After 20 seconds the boxes hold 0, 2 and 4 eggs. With no arrow pressed they hold 0, 0 and 0. The arrows have no busy test (ObjectCards.lua:1397-1398 and 1408-1409), so they work during the grab. The button's help line promises the eggs from every free box.

  Old and new give the same result; line 68 is the only change in this file. The nest box objects last (IsoHutch keeps them in a map), so nothing else brings the list back. No egg is lost, and a second press of Grab Eggs takes the rest.
- Fix:
  The reader's one line is right. Under ObjectCardHutch.lua:68:
  def.keepShown = true     -- (its table holds the boxes still to empty: t.eggChain)

  Run with it: all three boxes are emptied after there and back, also when he comes back 5 seconds later. If he walked off during the first box, the rest is still dropped (line 115). The remaining boxes wait while the other hutch is on show and go on when he steps back.
- To see it: Two hutches three tiles apart, the doors of one open and no hen on its boxes. Put eggs in three of its boxes, for example with hutch:getNestBox(i):addEgg(instanceItem("Base.Egg")) for i 0 to 2. Open its card, press Grab Eggs, press the next arrow during the first box, then the previous arrow. Wait until he has stood idle for five seconds: two boxes still have eggs. ZeD_WorldWindow.getObjectCard(0).entry.t.eggChain is nil right after the previous arrow.

### animals2-2 (C) Dragging a machine's or walkie's face pop-out, the seat pop-out, the popped watch or the rolled-up side's strip while the zone page waits for its first corner still starts a zone rectangle on the ground.
- From: asked as N10
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:294 (overAnyWindow), used at 957 (updateZoneCreateMouse)
- Case:
  Ran the real updateZoneCreateMouse, AT._overZeD and AT._overWindow over elements carrying the flags their classes have. A press on a machine's face (ZeD_TwoWayFull) at 900,400 dragged to 1100,650 ends in phase confirm, so the zone question comes up. The popped watch and the rolled side's rod do the same. A ZeD_Window such as the chat stays idle. These classes are top-level panels with moveWithMouse false, no titleBarHeight and no pointerOn, and ISPanel and ISUIElement have none of these either. Line 957 reads the raw mouse button, so the pop-out taking the press does not stop it. The seat pop-out passes too, but for player 1 it closes on any press elsewhere, so only when it was opened after Create zone was pressed. The old test knew only the World and Character windows, so all of these started a rectangle there too. No zone is made without a yes.
- Fix:
  The reader's four pointerOn methods work and upset no other user of pointerOn, but they leave out the belt. An item pulled off a belt slot toward the bags (ZeD_Belt.lua:3112-3118) starts a rectangle the same way, and ZeD_BeltHUD has none of the three fields. One list in the same file covers all five (run: all stay idle, and a real corner still works):
  -- above overAnyWindow: ZeD's own pieces that are dragged with no title bar
  local DRAGGED = { ZeD_TwoWayFull = true, ZeD_SeatPopout = true, ZeD_Watch = true, ZeD_CurtainRod = true, ZeD_BeltHUD = true }
  -- line 294:
  if type(e) == "table" and (e.titleBarHeight or e.moveWithMouse or e.pointerOn or DRAGGED[e.Type or ""])
- To see it: Pop a generator's or a radio's face out beside a pen, World window on Animals, press Create zone, drag the pop-out by its face two or more tiles each way: on release the zone question comes up. The same with an item dragged from a belt slot onto the Character window's list.

### cards-2 (C) Put things back: a map read out of a bag that lies on the ground still goes back into that bag from any distance.
- From: asked as c38-B3
- Where: 42/media/lua/client/ZeD/ZeD_PutBack.lua:192-204 (PB.inReach; the lines are 196 and 197, not 201), asked by PB.queueBacks at 215 and reached from PB.release at 243-251.
- Case:
  Traced, and nothing stops it. Put things back on, a map in a bag on the floor, Read Map, walk 15 tiles with the paper up, stand still, fold it. The ground scan has put the bag in the shared floor container (ZeD_WorldWindow.lua:3129); AddItem sets the item's container (javap, offsets 131-133), and the scan's clear() (3053) only empties the list, so the bag still points at the floor container from 15 tiles away. PB.inReach: the type is not floor, isInCharacterInventory is false, then src:getSquare() goes to getOutermostContainer first, which climbs to the floor container. That one is ItemContainer.new("floor", nil, nil), with no vehicle part, source grid, parent or containing item, so the square is nil and line 197 says in reach. The bag's own world item, which does have a square, is never asked. ISInventoryTransferAction:isValid has no distance test in single player, so the map lands in the far bag. Nothing is lost and the setting is off for a new player, hence C. Crates, car parts and bodies give a square and are right since 86a97346f. The old code had no reach test at all, so this case was there before.
- Fix:
  The reader's fix is right. Replace line 196 with `local wi = src:getWorldItem(); local sq = (wi and wi:getSquare()) or src:getSquare()`. The rest stays: `top` is then the floor container, which has no vehicle part, so the 4 tile reach is used. Still not caught: a bag inside a bag on the ground, as the inner one has no world item. To cover that too, climb first: `local c, sq = src, nil; for _ = 1, 8 do local wi = c and c:getWorldItem(); if wi then sq = wi:getSquare() break end; local it = c and c:getContainingItem(); c = it and it:getContainer() end; sq = sq or src:getSquare()`.
- To see it: Stand by a bag on the ground so it is listed, walk 15 tiles off and ask `ZeD.PutBack.inReach(getPlayer(), bag:getInventory())`: true now, false with the fix. Or the whole case in one run: Put things back on, Read Map from the ground bag, walk 15 tiles, stand still, fold the paper: the map is in the far bag.

### cards-4 (C) The recipe preview still says Uses, and names a garment's fabric, in English in every language.
- From: asked as c10-B5
- Where: 42/media/lua/client/ZeD/ItemCard.lua:332-348 (FACT_LABELS, FACT_VALUES), read by ZeD.itemFacts at 349-357; the rows are made at 298 (formatDrainable) and 251 (formatClothing) and drawn by 42/media/lua/client/ZeD/ObjectCardPreview.lua:451.
- Case:
  Traced, and shown by running lines 114-357 of the real file with the game's and ZeD's German files. A full Base.Thread gives "Uses 20/20" (its UseDelta is 0.05, so the reader's 10/10 is a slip). A garment gives "Biss Verteidigung 5%", "Kratz Verteidigung 10%", then "Stoff Cotton", and Denim and Leather come out in English the same way. A word with no entry stays as written, and these four have none. Players meet it in the Craft tab by pressing a picked recipe's icon: 25 things the game's recipes make hold uses (thread, twine, wire, candles) and 27 have a fabric (scarf, hide coats). The game's scripts use only those three fabric words. Attributes_Type_Uses is in all 29 language folders, with no colon or placeholder, and the same table already uses its neighbor Attributes_Type_Quality. ZeD's three fabric keys are in every language file it ships. In the old version all these rows were English, so this is what 73642ec15 left over.
- Fix:
  The reader's fix is right. In FACT_LABELS add `Uses = "Attributes_Type_Uses",`; in FACT_VALUES add `Cotton = "UI_ZeD_Card_Cotton", Denim = "UI_ZeD_Card_FlagDenim", Leather = "UI_ZeD_Card_FlagLeather",`. I ran it in German: Nutzen 20/20, Baumwolle, Jeans, Leder. English does not change. The live item card's Fabric row shows the raw word too, on far more garments (ItemFactsPanel.lua:120), and the same table mends it: `local FV = ZeD.ItemCard and ZeD.ItemCard.FACT_VALUES; local k = FV and FV[tostring(fab)]`, then `value = k and ZeD.tr(k) or tostring(fab)`. No code compares these rows with the English words; the Leather and Denim tests elsewhere read the zones' flags.
- To see it: With the game in a second language, debug console: `for _, t in ipairs({ "Base.Thread", "Base.Scarf_White" }) do for _, f in ipairs((ZeD.itemFacts(instanceItem(t)))) do print(f.label, f.value) end end` prints Uses and Cotton in English.

### craft1-7 (C) With a controller, Up from the amount goes to the recipe list, not to the card over it, once a card has slid open.
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5770 (and CraftingTab.lua:806): the key has the card's scroll and height, not its left edge; CraftingCore.lua:4776-4784 (the slide)
- Case:
  Walked old and new, UI scale 1 and 2, short and long lists: Craft tab, nothing open, A on a recipe that can be made more than once and has no tool note. The stops go in on the first frame of the slide with Required at x 442, 37 wide; the card comes to rest at x 241, 239 wide, but count, ends and key stay the same, so the controller keeps x 442. Up from minus, plus or Max goes to the search box at the top of the tab (craft:search), not to the card right above; Up from Craft goes to the card rightly. The reader has it landing on a recipe row; with the search stop in place, as in the game, it is the search box, so no recipe is opened by the next A. In the new code a recipe with a tool note or a missing skill line is right, because its height changes during the slide; a second recipe opened after the first is right too. On Build and the Journal the stops are as stale, but I found no wrong move there.
- Fix:
  The reader's part, tried: Up goes to the card from minus, plus and Max, with 16 rebuilds during the slide and 0 in 120 still frames. ZeD_WorldWindow.lua:5770, add `.. ":" .. tostring(stk._cardGeo and stk._cardGeo.x)`, and the same at ZeD_CharacterWindow.lua:7317.
- To see it: Controller, Craft tab, no card open: A on a recipe without a tool that can be made more than once, Left to Max or to the minus, Up: the mark is on the search box.

### glue-2 (C) On a server, lines erased from a paper map with Draw On The Map are not sent when the button is let go over the chat window lying on the map.
- From: asked as c11-B2
- Where: 42/media/lua/client/ZeD/ModSupport/DRAW_ON_MAP.lua:316, X.drawMap(), together with release() at 290-300.
- Case:
  Run in Lua 5.1 outside the game with the real DRAW_ON_MAP.lua, MapNotes.sync, MapsTabExt hold functions and MapsTab mouse handlers, driven by a stand-in for the game's UIManager written from its bytecode. Screen 1920x1080, map window 1382x842 at 269,119 (its foot at y 961), an always-on-top window of the chat's size, 360x260, on the screen's foot at y 820, so over the map's lower edge.

  A drawn line of 61 dots, the eraser held along it and let go over the chat: 50 dots gone on this screen, sent to the server 0 times. Still 0 with the pointer back on the map, and 0 after leaving the map and coming back. The release goes to the window on top only. In the same frame drawMap sees the button up and clears s.erasing without a sync (line 316), so the later release() finds laid nil and sends nothing.

  For comparison, let go over the map: sent once. Let go off the map's window with nothing over it: sent once. A pen stroke let go over the chat: sent once, when the pointer is back on the map.

  On a server the erased lines therefore stay in the server's copy of the map and come back, unless another change on that map is sent afterwards. That last part is from reading, it needs a server to see. The windows that can do this are the always-on-top ones: chat (ZeD_Chat.lua:1544), Messages (ZeD_MessagesWindow.lua:1083, 1113), a station's pop-out (StationPopout.lua:316).

  There before: the tree of this morning (d9a51de3f) has no MapNotes.sync at all, so nothing was ever sent from a paper map.
- Fix:
  The reader's fix is right. In the run it sent exactly once in this case, not again when the pointer came back, and the other cases still sent once. Line 316 becomes:

      if not mp._gpCursorLive and not isMouseButtonDown(0) then
          s.erasing = nil
          if ZeD.MapNotes and ZeD.MapNotes.sync then ZeD.MapNotes.sync(mp) end   -- (let go over a window on top of the map: release() never hears of it)
          return
      end

  Do not fix it by leaving s.erasing set for release() to find: the next press anywhere else, such as dragging the chat, would go on erasing.
- To see it: Single player, with ZeD.MapNotes.sync wrapped in a print. Read a paper map and draw two lines near its middle (a print each). Open Messages, which comes up over the middle. Erase one line and let go over Messages: no print now, one with the fix. Erase the other and let go over the map: a print. That the lines come back needs a server and a rejoin.

### hud1-2 (C) The controller wheel's Alarm slice still says 6:00 for an alarm set to 6:30
- From: asked as c42-B3; commit e1fbd2ee1
- Where: 42/media/lua/client/ZeD/ZeD_DpadWheels.lua:1710 (H.watch)
- Case:
  I ran H.watch's own lines, cut from the file, next to the real watch file, in Lua 5.1 and in the game's own Lua engine. A digital watch with its alarm on at 6:30: the face's reading is "ALM 6:30", the wheel's Alarm slice reads "6:00 | On". At 14:00 both agree. A watch with hands nobody has set reads "-1:00 | Off". The text reaches the screen: addEntry (345) puts it after the slice's name, and the pointed slice's balloon draws it (ZeD_Wheel.lua:399). The way there is open for the first player: Character wheel, Use (C.use, 1220-1236), Watch. A digital watch comes with a random alarm whose minutes are 0 to 50 in tens, so most found watches show the wrong time there. It is the last place: a search for "%d:00" over the mod's Lua finds only this line. The same line was in the old file at 1653. It stays C because only a controller player pointing at that slice, three levels in, sees it, while the face is right and the alarm rings at its true time.
- Fix:
  The reader's fix is right, and its guard for hour -1 is needed even after hud1-1: that fix gives an hour only when the alarm is turned on, so without the guard an unset watch with hands would read "-1:-1 | Off".
      local alarm = safe(function() local h, w = item:getHour(), getText(item:isAlarmSet() and "UI_On" or "UI_Off"); return h < 0 and w or string.format("%d:%02d | %s", h, item:getMinute(), w) end)
  Run in both engines: "6:30 | On", "14:00 | On", and "Off" for the unset watch.
- To see it: With a digital watch on: local it = ZeD.Watch._wornWatch(getPlayer()); it:setHour(6); it:setMinute(30); it:setAlarmSet(true). Then open the Character wheel, Use, Watch, and point at Alarm. Now "6:00 | On"; after the fix "6:30 | On".

### hud1-3 (C) In split view the speed strip still climbs over any window laid on the screen's lower right corner
- From: asked as c39-S6; commit 145cdeed5
- Where: 42/media/lua/client/ZeD/ZeD_SplitSpeed.lua:186 (_tick)
- Case:
  The code does what the reader says, but no player can meet it today, which the reader left out. S.wanted() returns false at line 43 unless ZeD.splitWindows is true. That starts false (Atoms.lua:2068), and only an empty ZeD_splitview_on.txt in Zomboid/Lua turns it on (Atoms.lua:2071-2081, the director's own test). There is no option for it, and split view was moved out to a later add-on (punch list item 107). I ran the real file against the engine's list order, taken from UIManager's bytecode. Split view off with two local players: the strip is never made. Split view on with two local players: the strip is raised on every update, so a window clicked onto the lower right corner is back under it one update later, and a press there goes to the strip (onMouseDown, 151-156, returns true). Default windows end well above that corner, so a window has to be dragged there. The raise dates from when the strip was made; today's commit 145cdeed5 changed only which event runs it. This is the half of c39-S6 that was not done.
- Fix:
  The reader's change is right, but do it with the split view work, not as a job of its own. Lines 185-186:
      if inst:isVisible() ~= want then
          inst:setVisible(want)
          if want then inst:bringToTop() end
      end
  In the same run the clicked window then stays above the strip and the strip is no longer raised every update. A new strip is put last by addToUIManager, so its first showing needs no raise. The second player's dash and belt are centered on their half and do not reach the corner, so they do not need the constant raise either.
- To see it: Not showable in a player's game. Only with the test file ZeD_splitview_on.txt in Zomboid/Lua and two local players: drag the second player's World window onto the screen's lower right corner and click it; the strip's four keys come back on top of it.

### lists-1 (C) With a controller assigned to the player, a mouse click on a row in a left column still takes the right column's picks.
- From: asked as c09-B3; commit f31d2e031
- Where: 42/media/lua/client/ZeD/InventoryRenderer.lua:4472-4486 (renderMultiColumnContent); the same test at 5155-5157 (ZeD.InventoryRenderer.renderItemList)
- Case:
  Stands, for a player with a controller assigned who uses the mouse. A button pressed in the main menu (a Steam Deck does it by itself, the game's MainScreen.lua:1562-1565) puts a controller in JoypadState.players[1] at load (JoyPadSetup.lua:1202-1221). It stays there while the mouse is used; only the game's controller-disconnected window clears it (JoyPadSetup.lua:1137-1150). Loot tab, bag beside main: three rows are Ctrl-clicked in main (its table M), then a click on a row of the bag puts the panel on the bag's table B (ZeD_CharacterWindow.lua:7845-7849). On the next drawing pad is set, so the search for the held column (4473-4477) is skipped and 4484 makes main's table B. Main's three picks are gone and both columns share one table. Nothing between the click and the drawing puts it back. Replayed outside the game on the mod's own lines (checked/lists/cols.lua): with a controller assigned main keeps 0 of 3 picks, without one 3 of 3. the tree of this morning (d9a51de3f) lost them for everybody, so this is the part of c09-B3 that is left.
- Fix:
  At both places ask whether the controller is in use, not whether one is assigned: `local F = ZeD.Input and ZeD.Input.Focus` and `local pad = F and F.cuesVisible and F.cuesVisible(ZeD.playerNumOf(self)) or false`. The reader's mode test cures these steps but still loses the picks once after each change from controller to mouse. In a frame the game handles the click, then runs the tick that sets the mode, then draws, and ZeD notices a click on its own window only after the drawing (InputModeDetector.lua:391-403, 464-468; order read from GameWindow's Java). So the click's own drawing still says gamepad, and a drifting stick repeats it. The marks go off as soon as the mouse has moved, before the click, and are always on for players 2 to 4. Keep the exception itself: with the controller, main's rows write the panel's table. Replayed: 3 of 3 picks kept, and marking with the controller works as before.
- To see it: Press a controller button in the main menu, load, then the mouse only: Loot tab, Ctrl-click a worn bag, Ctrl-click three rows in main, click a row in the bag: main's three picks go out. Or after that click `local c = ZeD_CharacterWindow.getWindow(0)._mainContent; print(c._colStates[1].selectedItems == c._colStates[#c._colStates].selectedItems)` prints true (should be false).

### lists-6 (C) With the mouse, a list that is wheeled down springs back to its top each time the thing of its first row leaves it.
- Where: 42/media/lua/client/ZeD/InventoryRenderer.lua:3818-3841 (renderItemList, the scroll follow); fed by ZeD_WorldWindow.lua:1829-1833, 6040-6079 and ZeD_CharacterWindow.lua:2108-2112, 2514-2541
- Case:
  Mouse only, a crate of 60 rows at its top. The first build of the stops remembers the first row, t1, for every player, and the list counts it as followed. Double-click t1 and wheel down 600 px. When t1 has come over, the refresh finds it gone and puts the row that took its place, t2, into self._gpFocusedRowItem. On the next drawing t2 is not the row last followed, and its place is known although it is out of view (stamped before the cull, 3947), so the follow scrolls to it: the top. No mouse action writes the remembered row, so a mouse player has nothing to follow. Replayed outside the game with the World window's real refresh and the real follow (checked/lists/world.lua): 600 px, the first thing leaves, 0 px; a thing from the middle leaves the list where it is. With columns it is the left one that is sent up (0.50 to 0.00), because its follow reads main's places. A closed stack of heavy things does it once for each thing that goes.
- Fix:
  One more test in the condition at 3819-3821: `and ZeD.Input.Focus.cuesVisible(ZeD.playerNumOf(self))`. No new local (the function is near the limit), and not the file's cuesOn(), which asks player 1 only. The comment at 3808-3817 warns against the input mode, which a drifting stick flips; the marks do not flip with it. While the mouse is in use the row is then not counted as followed, so the controller's first press brings it into view. Replayed: the mouse's list stays (588 px, one row shorter), the controller's first press lands on a row in view, and 40 rows down none is out of view.
- To see it: World window, a crate with a list longer than its view, mouse only: double-click the first row and wheel down at once; when it has come over the list springs to its top. Or `print(ZeD_WorldWindow.getWindow(0)._mainContent._scroll.scrollPos)` before and after: it goes to 0.

### menu1-3 (C) One space typed in Find lists every setting of every page in the server settings and in Sandbox in game, while Options and Sandbox take it as an empty Find.
- From: asked as c34-S3; commit dc3fbc5c2
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:694 (ZeD_MMServer:drawEdit) and 42/media/lua/client/ZeD/ZeD_SandboxInGame.lua:592 (ZeD_MMSandboxIG:prerender)
- Case:
  Type one space in Find. Both places take the field's text as it is, so q = " ", which is not "", and findHits runs. A row's words are label, space, name, space, tooltip (Server :686, SandboxInGame :582), so a plain search for " " hits every setting of every page, and the page's own rows are replaced by that whole list. Nothing trims the text earlier: the field is a plain text box (newEntry, ZeD_MainMenuSaves.lua:113). Options (:1121) and the new-game Sandbox (:547) both turn only spaces into an empty Find. I ran findHits with 60 settings on 6 pages: one space listed all 60. The old code of both windows had the same line and no rule for spaces, and today's fix added the rule to the new-game Sandbox only.
- Fix:
  The same line after both reads of Find (Server after :694, SandboxInGame after :592):
  if not q:find("%S") then q = "" end   -- (only spaces: no Find, as in Options)
  Nothing else hangs on it: q goes only to findHits and to the q ~= "" flags in the same function.
- To see it: In a single-player save with Options, ZeD setup, Sandbox switched on: Escape, Sandbox options, type one space in Find. The list jumps from the page's rows to every setting. The server settings do the same: edit a settings file and type one space in Find.

### menu1-4 (C) With a controller, the footer under the question Delete this save says A deletes, while A in fact cancels.
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSaves.lua:951 (ZeD_MMLoad:getFooterPrompts); the hand is put on Cancel at :578; A is ZeD_MainMenu.lua:2659-2665 (ZeD_MMWindow:joyA)
- Case:
  Controller, Load game, X on a save: joyX, askDelete, setConfirm("delete") puts the hand on confirm:no, which is Cancel. The footer returns A Delete, B Cancel whatever the hand is on, and in gamepad mode that line is drawn in place of any help words. A runs the button the hand is on, so the question closes and nothing is deleted. I ran the real functions, old and new alike. X then A: footer "A Delete", result cancels. X, Right, A: footer "A Delete", result deletes, which is right. X, Left, A: Left from Cancel goes to the save's own row, because :926 holds only up and down. The footer still says "A Delete" and A plays the save. The other main menu windows I read that ask a question either say Choose there or name the answer the hand is on (ZeD_MainMenu.lua:2683). Load is the only one with a fixed word.
- Fix:
  Use the plain word, as the other windows do. The delete and rename lines then become one, so :951 and :952 turn into:
  if self.confirm then return { { glyph = "A", label = ZeD.tr("UI_ZeD_MainMenu_PromptSelect") }, { glyph = "B", label = getText("UI_Cancel") } } end
  This is better than the reader's first form (Cancel on confirm:no, else Delete), which would still say Delete after Left puts the hand on the save's row, where A plays it. No QA script reads this footer.
- To see it: A controller, Load game, X on a save: the footer says A Delete. Press A: the question closes and the save is still there.

### menu2-1 (C) In the Lua console's scratchpad, a second snippet still silently replaces the first one when their shared first line is longer than 40 characters and the 40th is a space.
- From: asked as N6; commit 1e11fdae2
- Where: 42/media/lua/client/ZeD/ZeD_ConsoleScratch.lua:86 (S.nameFrom), with 243-253 (S.freeName) and 224-239 (S.saveSnippet)
- Case:
  First line `local list = getPlayer():getInventory() -- all of it`: 52 characters, the 40th is a space. nameFrom cuts to 40 and leaves the space at the end; saveSnippet stores the name trimmed to 39. For a second script with that first line, freeName looks for the 40-character name with its space, S.find misses the stored one, and the same name is offered again; saveSnippet trims it, finds the first script and puts the second one's code in its place. Real files run (saved, run, second one typed, saved): 1 snippet left, only the second code. The old tree gives the same. A first line whose cut does not end in a space gives 2 snippets.
- Fix:
  Line 86: `if #t > S.NAME_MAX then t = trim(t:sub(1, S.NAME_MAX)) end` (trim is a local above it). Tried on a copy: 2 snippets, the second offered with " 2" at the end of its name; the console and menu sims pass.
- To see it: Lua console, scratchpad: save a script whose first line is `local list = getPlayer():getInventory() -- all of it`, run it (the box empties), save a different script with the same first line, taking the offered name both times: the list shows one snippet.

### menu2-2 (C) In the scratchpad, a script being typed is still lost when a snippet and then a kept run are clicked.
- From: asked as N12; commit 1e11fdae2
- Where: 42/media/lua/client/ZeD/ZeD_DebugConsole.lua:1590 (W:useSide, the kept run branch)
- Case:
  Type `my typed script`, click a snippet: 1584 keeps the typed words in pdraft and the box shows the snippet. Click a kept run: phi is still nil, so 1590 stores the box's text, which is now the snippet's own, over pdraft. Down past the newest run gives `print('snip')`; the typed script is in no variable and no file. Run with the real functions: pdraft goes from `my typed script` to `print('snip')` at the second click. The other orders (snippet then Down, run then snippet then Down, snippet then Up and Down) bring the script back on the new code. On the old code it was already lost at the snippet click, so the order is what is left of the old fault.
- Fix:
  The branch as the snippet branch does it:
  ```lua
          if c then
              -- (a snippet shown as it came is no script being typed: the script under it still waits for Down)
              local was = self:padText()
              if self.phi == nil and (was ~= self._snipText or blank(self.pdraft or "")) then self.pdraft = was end
              self:loadCode(c, it.i)
          end
  ```
  Tried on a copy: the typed script comes back after snippet then run, the other orders stay as they are, and all four console and menu sims pass.
- To see it: Scratchpad: type a line, click a snippet, click a kept run, press Down until past the newest: the snippet's text comes back, not the typed line.

### menu2-3 (C) One failed run in the scratchpad still makes two error rows and raises the error count by two.
- From: asked as c26-B3; commit 72247bb7e
- Where: 42/media/lua/client/ZeD/ZeD_ConsoleScratch.lua:300-305 (S.run) with 42/media/lua/client/ZeD/ZeD_ConsoleLog.lua:508-558 (L.addError) and 169-183 (L.placeOf)
- Case:
  Scratchpad, run `local t = nil; t.x = 1`. S.run adds the error row at once (Console, file "console", no line, key msg|console:nil). The game's Lua thread logs every Lua error, caught by pcall or not, to the console box and to the F11 list; a poll later that text comes in with a trace and gets a row of its own, because its key and place differ. Result with the real files and the text the game wrote for such a run in QA's log: two error rows and an error count of 2 in the title bar after one run, both rows x2 and a count of 4 after the second. The old code gives the same two rows and count. One correction: the second row does not read "console:1" as the reader wrote. placeOf takes the first frame a mod owns, and 42.23 gives a chunk made by loadstring the file and mod of the code that called it (javap: ChunkOrigin.ofCaller), so the top frame is `Lua((MOD:ZeD-GUI)).console(ZeD_ConsoleScratch.lua:1)` and the second row blames ZeD-GUI, ZeD_ConsoleScratch.lua:1, for the player's own script. (On 42.22.2 it read ZeD_ConsoleScratch.lua:300.) A script that does not compile is told once only.
- Fix:
  In L.addError let the game's telling join the run's row, only when that row exists. After line 512:
  ```lua
      -- (the game tells that run too, in its box and the F11 list, under a frame named "console": the run's row)
      if source ~= "run" and L.byKey[msg .. "|console:nil"] then
          local top = L.frames(text)[1]
          if top and top.fn == "console" then mod, file, line = CONSOLE, "console", nil end
      end
  ```
  Line 518: `local k = source == "f11" and "nF11" or (source == "run" and "nRun" or "nBox")`. Line 536: `local n = math.max(r.nF11 or 0, r.nBox or 0, r.nRun or 0)`. Test the frame's function name, not its file: the file differs between game versions. Tried on a copy: one row and count 1 after one failed run, x2 and count 2 after the second, with the frame as 42.22.2 and as 42.23 write it; faults_menu_sim, console_scratch_sim, console_log_sim and debug_console_sim pass. Not the reader's first idea (drop the run's own addError): it leaves only the row that blames ZeD-GUI, and it fails a check in faults_menu_sim (c26-B3) and one in console_scratch_sim.
- To see it: With -debug, Lua console, scratchpad: run `local t = nil; t.x = 1`, wait a second. Two error rows, one from Console and one from ZeD-GUI, and the title bar counts 2 errors.

### menu2-6 (C) In the Desktop window, while it scrolls (Large text or a short screen), the swatches of the game's painting and title video are still drawn without their dim, brighter than the desktop they stand for.
- From: asked as c31-B4; commit 1a7cbb03f
- Where: 42/media/lua/client/ZeD/ZeD_MainMenu.lua:620 and 629 (MM.drawGameArt; the clears just before them are 619, and 592 in drawTiles), with 42/media/lua/client/ZeD/ZeD_MainMenuDesktopPick.lua:112-118 (drawSwatch) and 176 (the body's clip, only when it scrolls)
- Case:
  Desktop window at Large text or on a 1280 x 720 screen, so its body scrolls and its clip is level 1. The painting's own clip raises the swatch's rect to 2 in the stencil; clearStencilRect goes back to level 1 without putting the rect back, and the test is "equal 1". The black rect of WALL_DIM (0.55) drawn next over the same rect is therefore cut away. drawSwatch puts the body's clip back only after drawGameArt has returned, so only the frame and the ring were cured. Run with the real functions over a model of the engine's bytecode: the swatch stands at 1.00 of the picture's light while the window scrolls, 0.45 while it does not, and the desktop itself at 0.45; the same for the title video, and the same on the old tree.
- Fix:
  Draw the dim inside a clip. At 619-620 swap the two lines, so the video's dim is drawn before `p:clearStencilRect()`. At 629:
  ```lua
      p:setStencilRect(tx, ty, tw, th)
      p:drawRect(tx, ty, tw, th, WALL_DIM, 0, 0, 0)
      p:clearStencilRect()
  ```
  Tried on a copy: 0.45 with and without the body's clip, for both pictures. With a clip round the dim at both places, no pixel outside the swatch is touched and the clip level is as it was. desk_menu_fixes_sim and faults_menu_sim pass.
- To see it: Main menu, Settings, Desktop...: look at the painting's swatch at Small text (no scroll bar), then at Large text (scroll bar): in the second it is clearly brighter than the desktop it stands for.

### menu2-8 (C) On the stable build, the Homepage button of the helper mod "ZeD-GUI: Picks" still opens the Unstable item's page.
- From: asked as c53-O1; commit 8e4974b65
- Where: ZeDUI/tools/release/stage_workshop.ps1:325-332 (the page address is stamped over $modInfos, filled at 199-205 from ZeD-UI's own version folders only) and 358-364 (the helper mod copied afterwards as it is); ZeDUI/tools/release/send_stable.py:33-39 checks only mods/ZeD-UI/42/mod.info
- Case:
  Stage the stable folder (item name ZeD-GUI, page id 3848838351). The stamp loop goes over 42/mod.info of ZeD-UI only. The helper mod ZeD_Picks is copied after it, and its 42/mod.info line 8 holds the Unstable page, id=3824968485. So the stable item goes up with ZeD picks pointing at Unstable; the live stable item's copy on this disk shows exactly that. In the Mods screen ZeD picks is listed (ZeD_MainMenuMods.lua:286-302) and its Homepage button opens info:getUrl() (2277-2281), so a stable player lands on the Unstable page. Today's fix cured only ZeD-UI's own Homepage, and the check before a send does not see the other one.
- Fix:
  After the copy loop inside the picks block (after line 363):
  ```powershell
          # (its Homepage opens the page of the item the folder is for, as ZeD-UI's own)
          $p = Join-Path $PicksStage '42/mod.info'
          $t = [regex]::Replace([IO.File]::ReadAllText($p), '(?m)^url=.*?(\r?)$', { param($mm) "url=https://steamcommunity.com/sharedfiles/filedetails/?id=$pageId" + $mm.Groups[1].Value })
          [IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($false))
  ```
  and the same "id=" check on mods/ZeD_Picks/42/mod.info in send_stable.py. The replace was tried on a copy of the helper's mod.info: the id changed to 3848838351 and every other line stayed the same.
- To see it: Without the game: stage with -ItemFolder ZeD-GUI and read Contents/mods/ZeD_Picks/42/mod.info, its url ends in 3824968485. In the game: Mods screen on the stable version, pick ZeD picks, Homepage.

### menus-2 (C) On the controller the help line under a list says "Take the 1 marked" however many things are marked, and "Turn on" over a stove that is already on.
- From: asked as c03-S3
- Where: 42/media/lua/client/ZeD/ContainerControls.lua:1767-1781 (the compare in CT.syncFocus) and :1790 (promptA = h.label); read for the help line at 42/media/lua/client/ZeD/Organisms.lua:1010
- Case:
  Traced, and run in Lua 5.1 with layRow, CT.syncFocus, Focus.setRingZoneElements and _promptsFor cut from the old and the new files.

  Case, World window on a crate, pad:
  - Nothing marked: Take is the word button Loot all (x 231, w 72 in the run).
  - Hold A on one row: the row is built again, Take is the tray icon (x 285, w 22), the stops are made anew and the help line reads (A) Take the 1 marked.
  - Hold A on a second and a third row: the mark count is in refresh's test (sigM, line 1276), so the row is built again with the hint Take the 3 marked. Key, x, y and w are still take, 285, the same y and 22, so line 1775 returns early and the stop keeps its old string.
  - Down into the band: the help line reads (A) Take the 1 marked, the button's own hint says 3, and A takes 3.

  The stove's power icon does the same. After A starts it the row says Turn off, the help line still says Turn on, and the next A turns it off.

  Looked for something that refreshes the words and found nothing:
  - The band's place comes only from the panel's height and the column's width (InventoryRenderer.lua:384), and marks change neither.
  - The kept drawing hands over the new list of buttons.
  - syncFocus is the only maker of these stops, and landing on one does not remake them.
  - _pv returns a plain string as it is.

  The words come right only when the buttons move (marks cleared, another container, a resize). The press is always right, since CT.press reads the live list. The old joined line held the same four parts, and the old code gives the same output in the run.
- Fix:
  The reader's fix is right. Tested: the words follow each mark and the stove, and the focus stays on its stop, because the ids and their order do not change. In both loops: local h, o = hits[i], (i - 1) * 5. In the test: ... or was[o + 4] ~= h.w or was[o + 5] ~= h.label then same = false; break end. In what is stored: was[o + 1], was[o + 2], was[o + 3], was[o + 4], was[o + 5] = h.key, h.x, h.y, h.w, h.label. A label only changes when the row is built again, so it adds one string compare per button per frame and no rebuild on every frame.
- To see it: One run, no pad needed, World window open on one ordinary container with two or more things. Console, line by line with a second between them (globals, since a local does not last from one console line to the next): QW = ZeD_WorldWindow.getWindow(0); QC = QW._mainContent; QC._selectedItems = QC._selectedItems or {}; QC._selectedItems[QC._inventory:getItems():get(0)] = true   then   QC._selectedItems[QC._inventory:getItems():get(1)] = true   then   for _, z in ipairs(QW._focusRing) do if z.zone == "worldCtl" then print(z.elements[1].promptA, QC._cc.moves[1].hint) end end. Now it prints Take the 1 marked beside Take the 2 marked; after the fix both say 2.

## 4. The words (12)

One reader went through all 1,677 changed lines of the translations; a second did not try to prove these wrong.

### words-1 (C, new with the fix) In Chinese, Japanese, Korean and Thai the tag on a petted animal says "Last petted", and no time follows.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{CH,CN,JP,KO,TH}/UI.json:399, UI_ZeD_Animals_Petted; shown by 42/media/lua/client/ZeD/AnimalsTab.lua:1412, drawNearRow
- Case:
  Game in Japanese, the player pets a cow and opens World, Animals. The green tag on its row under Nearby reads 最後になでた (last petted). CH says 上次撫摸, CN 上次抚摸, KO 마지막 쓰다듬기, TH ลูบล่าสุด. The reader waits for a time that never comes. The tag means: petted, petting does nothing more for now.
- Evidence:
  drawNearRow draws the label alone as a tag when AD.petted(animal) is true (AnimalsData.lua:256, a plain true or false). The five lines follow the pattern of UI_ZeD_Animals_LastMilked, a label that has a time beside it (AnimalsTab.lua:3133). The other 22 languages say "petted".
- Fix:
  CH 已撫摸, CN 已抚摸, JP 撫で済み, KO 쓰다듬음, TH ลูบแล้ว
- To see it: Game in one of the five languages, pet a farm animal, World window, Animals tab, the Nearby section: read the green tag on its row.

### words-2 (C, new with the fix) In 16 languages a mod's About page shows the same label twice, with two different values.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{AR,CA,ES,ES_CL,ES_MX,FR,IT,JP,KO,NO,PT,PTBR,RO,RU,TR,UA}/UI.json:4825 UI_ZeD_Mods_KvKind and :1886 UI_ZeD_Mods_KvType; shown by ZeD_MainMenuMods.lua:2369 and :2373
- Case:
  Game in Spanish, Mods screen, About of a mod with category=vehicle in its mod.info: "Tipo  vehicle" and a line below "Tipo  Vehículos". Until now the second label fell back to the English "Kind", so the two differed.
- Evidence:
  KvType and KvKind hold the same word in all 16: Tipo, Tipus, Type, 種類, 종류, Tip, Тип, Tür. They differ in CH, CN, CS, DA, DE, FI, HU, ID, NL, PL and TH. 404 mods on this disk have category= in mod.info, 287 of them vehicle. Mods_KvType is used at no other place.
- Fix:
  Change the older label Mods_KvType (its value is the mod's category) to each file's own word: AR, ES, ES_CL, ES_MX "Categoría"; CA, IT, PT, PTBR "Categoria"; FR "Catégorie"; RO "Categorie"; NO, TR "Kategori"; RU "Категория"; UA "Категорія"; JP "カテゴリー"; KO "분류". All fit the column, and Sort and Kind keep the same word.
- To see it: Game in Spanish, main menu, Mods, pick a vehicle mod whose mod.info has category=vehicle, About: two rows named Tipo.

### words-3 (C, new with the fix) In Turkish and Indonesian seven new lines each speak to the player informally, while the rest of the file is polite.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{TR,ID}/UI.json: Settings_MapFollow :2731, Settings_MapFollowTip :2732, Mark_Hint :3579, Power_HelpReach :4209, Settings_BarFillTip :4381, Mods_KindNeedOne :4823, Mods_KindNeedMany :4824
- Case:
  Turkish setup page: "Yürürken harita seni izler" (informal) stands among lines with "siz". Indonesian: "Peta mengikutimu saat berjalan" among lines with "Anda". In Turkish the About line "Framework'ler, 1 modun buna ihtiyaç duyuyor" also trips, because the file uses "modun" for "of the mod".
- Evidence:
  TR: 331 older lines have the polite endings, none the informal ones. ID: 551 older lines say "Anda"; the seven new ones have -mu (mengikutimu, bersamamu, Tandamu, tempatmu, aksenmu, modmu twice). No other language mixes the two.
- Fix:
  TR: "Yürürken harita sizi izler"; "Harita, siz yürüdükçe sizinle hareket eder. Sürüklemek yine de onu kaydırır ve oradan izlemeye devam eder."; "Tüm listelerde her %1 için kendi işaretiniz"; "Menzil: durduğunuz katta beslediği kareleri çerçeveler"; in BarFillTip only "Vurgu: vurgu renginiz."; "%1, 1 modunuz buna ihtiyaç duyuyor"; "%1, %2 modunuz buna ihtiyaç duyuyor". ID: "Peta mengikuti Anda saat berjalan"; "Peta bergerak bersama Anda saat berjalan. Menyeret tetap menggesernya, lalu peta mengikuti dari situ."; "Tanda Anda pada setiap %1, di semua daftar"; "Jangkauan: garisi tile yang diberi daya di lantai tempat Anda berdiri"; in BarFillTip only "Aksen: warna aksen Anda."; "%1, 1 mod Anda membutuhkannya"; "%1, %2 mod Anda membutuhkannya".
- To see it: Game in Turkish, Options, ZeD setup: read "Map follows you as you walk" and its help beside the help of any older setting.

### words-4 (C, new with the fix) The HUD see-through help says "moodles" in Catalan and Hungarian, a word the rest of those files does not use.
- From: commit 1d20c8cb1
- Where: 42/media/lua/shared/Translate/{CA,HU}/UI.json:4374, UI_ZeD_Settings_HudSeeTip
- Case:
  Catalan player, Options, ZeD setup, points at See-through (ZeD HUD): "el rellotge, el cinturó, els moodles i la resta del HUD". Every other line of the file calls them "estats d'ànim". Hungarian: "a moodle-okon" against "állapotikon".
- Evidence:
  On this branch "moodle" stands in this one line of each file; 13 other lines have "estats d'ànim" (CA) and 13 have "állapotikon" (HU). The line in the tree of this morning (d9a51de3f) had the right word: 1d20c8cb1 changed it.
- Fix:
  Put the earlier lines back. CA "Quant del joc es veu a través del rellotge, el cinturó, els estats d'ànim i la resta del HUD: 100 és sòlid, 40 en mostra més." HU "Mennyi látszik a játékból az órán, az övön, az állapotikonokon és a HUD többi részén át: 100 tömör, 40 mutatja a legtöbbet."
- To see it: Game in Catalan, Options, ZeD setup, point at See-through (ZeD HUD), then read the help of the moodle settings.

### words-5 (C, new with the fix) The generator's card in Romanian says "20 pătrate", which is wrong grammar: from 20 up it must be "20 de pătrate".
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/RO/UI.json:2490, UI_ZeD_Power_ReachTiles; shown by ObjectCardPower.lua:401
- Case:
  Game in Romanian, sandbox generator range at its default of 20, the generator's card: the Reach row reads "20 pătrate".
- Evidence:
  PW.reachRange() (ObjectCardPower.lua:322) gives the sandbox's GeneratorTileRange, 20 by default, so the wrong form is what nearly every Romanian player sees. The file's own way round it is "Noun: %1", as in UI_ZeD_Veh_Tiles "Pătrate: %1".
- Fix:
  "UI_ZeD_Power_ReachTiles": "Pătrate: %1"
- To see it: Game in Romanian, open a generator's card, read the Reach row.

### words-6 (C) On a weapon's card in Romanian the noise row gives "Dist: 7" as its value.
- From: commit 6ee56bb2e
- Where: 42/media/lua/client/ZeD/ItemFactsPanel.lua:419, M.wearRows; 42/media/lua/shared/Translate/RO/UI.json:408 and :409, UI_ZeD_Animals_TilesMany and TilesOne
- Case:
  Game in Romanian, the card of a weapon with a noise reach of 7 tiles: "Raza zgomotului   Dist: 7". "Dist" is short for the distance to an animal. The row should count tiles.
- Evidence:
  The row borrows the Animals tab's distance line, which is "Dist: %1" in Romanian and a plain count of tiles in every other language. Veh_TilesOne and Veh_Tiles give the same words in the other 26 languages (Czech even gets its proper singular) and "Pătrat: %1" / "Pătrate: %1" in Romanian.
- Fix:
  value = ZeD.tr(radius == 1 and "UI_ZeD_Veh_TilesOne" or "UI_ZeD_Veh_Tiles", radius)}
- To see it: Game in Romanian, open the card of any weapon, read the row "Raza zgomotului".

### words-7 (C, new with the fix) Two setup helps in Dutch and Danish call your character by another word than the rest of the file.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{NL,DA}/UI.json:3583 UI_ZeD_Settings_NewMarksTip and :4381 UI_ZeD_Settings_BarFillTip
- Case:
  Dutch: "dit personage" and "je personage", while every other line says "karakter". Danish: "denne figur aldrig har båret" and "din figurs hoved"; in this file "Figur" is the doll of the equipment tab.
- Evidence:
  NL: "karakter" in 53 older lines, "personage" in none. DA: "karakter" throughout, "figur" in 8 older lines, 6 of them about the doll and 2 (Cl_RespawnNeeds, Cl_RespawnOn) about the character. The Danish half is the stronger one; "personage" by itself is good Dutch.
- Fix:
  NL "dit karakter", "je karakter". DA "denne karakter", "din karakters hoved".
- To see it: Game in Danish, Options, ZeD setup, point at "Mark things never picked up" and at "Action bar fill".

### words-8 (C, new with the fix) The dash says "Nitro: Ready" with a masculine ending in Polish, Czech and Russian, though Nitro is neuter.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{PL,CS,RU}/UI.json:1517, UI_ZeD_Nitro_Ready; shown by ModSupport/NitroBooster.lua:71, S.cell
- Case:
  Nitro Booster mod on, the simple dash: "Nitro" and beside it "Gotowy" (PL), "Připraven" (CS), "Готов" (RU).
- Evidence:
  S.cell puts the fixed name "Nitro" beside this word. The same files have the neuter for the English word "Ready" in UI_ZeD_Trade_TagReady (:2932): Gotowe, Připraveno, Готово. The new Ukrainian line is right: "Готово".
- Fix:
  PL "Gotowe", CS "Připraveno", RU "Готово"
- To see it: Game in Polish with the Nitro Booster mod, sit at the wheel of a car that can fire it, the simple dash's Nitro readout.

### words-9 (C, new with the fix) In Ukrainian the safehouse row's help names a button that is not there: it says Вилучити, the button says Прибрати.
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/UA/UI.json:7293, UI_ZeD_Sfm_HelpRow; button at ZeD_ClaimCards.lua:372, X.memberRows
- Case:
  Server with Safehouse & Faction Manager, Ukrainian, the owner points at a member's row: "Оберіть для «Призначити VIP», «Змінити власника» і «Вилучити»." The row opens and its third button reads "Прибрати".
- Evidence:
  The button's text is the game's ContextMenu_Remove, "Прибрати" in UA. The older sister line UI_ZeD_Cl_HelpRow (:5957) already says «Прибрати».
- Fix:
  "Оберіть для «Призначити VIP», «Змінити власника» і «Прибрати»."
- To see it: not showable in one run

### words-10 (C, new with the fix) In Indonesian the note under a mod's name has its words the wrong way round: "3 days ago added".
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/ID/UI.json:4827, UI_ZeD_Mods_AddedAgo; shown by ZeD_MainMenuMods.lua:329, rowNote
- Case:
  Mods screen in Indonesian, sorted by newest added: "3 hari lalu ditambahkan". Sorted by last updated the same note reads the right way: "Diperbarui 3 hari lalu".
- Evidence:
  The line is "%1 ditambahkan"; its sister UI_ZeD_Mods_WsUpdatedAgo (:2145) puts the verb first. "Added %1" was put together with every time word in all 27 languages, and only this one is off.
- Fix:
  "Ditambahkan %1"
- To see it: Game in Indonesian, main menu, Mods, Sort until "Terbaru ditambahkan", read the dim line under a mod's name.

### words-11 (C, new with the fix) In the four Spanish files the note on a local mod lacks its article: "No es de Workshop".
- From: commit 09ad8aea8
- Where: 42/media/lua/shared/Translate/{AR,ES,ES_CL,ES_MX}/UI.json:4828, UI_ZeD_Mods_NotWorkshop; shown by ZeD_MainMenuMods.lua:334, rowNote
- Case:
  Mods screen in Spanish, sorted by last updated, a mod from the local folder: "No es de Workshop".
- Evidence:
  Each of the four files says "del Workshop" in nine other lines, and "de Workshop" only here.
- Fix:
  "No es del Workshop"
- To see it: Game in Spanish, main menu, Mods, Sort until "Última actualización", read the dim line under a mod from the local mods folder.

### words-12 (C) In 19 languages the help on a safehouse or faction member's row names its buttons by words the buttons do not carry.
- From: commit 7168c8353
- Where: 42/media/lua/shared/Translate/{AR,CA,CH,CN,CS,ES,FI,FR,HU,ID,JP,KO,NL,NO,PT,PTBR,RO,TH,TR}/UI.json:5957 UI_ZeD_Cl_HelpRow and :7293 UI_ZeD_Sfm_HelpRow; buttons at ZeD_ClaimCards.lua:367 and :372, X.memberRows
- Case:
  Spanish: the help says "Elige para Cambiar propietario y Quitar", the button says "Recoger". French: "Changer propriétaire", button "Modifier le propriétaire". Turkish: "Çıkar", button "Kaldır". Korean: 소유자 변경 and 제거, buttons 관리자 변경 and 없애기. The new Sfm line copies the older line's words.
- Evidence:
  The buttons take the game's IGUI_SafehouseUI_ChangeOwnership and ContextMenu_Remove; the help is a fixed line of ZeD. All 27 were compared with the game's files. In step: DA, DE, ES_CL, ES_MX, IT, PL, RU. UA is off only in the new line (words-9). The full table is in words.md.
- Fix:
  Let the lines take the buttons' own words, so they can not drift: "Pick for %1 and %2." and "Pick for %1, %2 and %3.", filled at ZeD_ClaimCards.lua:362 and GeneralMod.lua:175 with UI_ZeD_Sfm_MakeVip, X.word(X.plain("IGUI_SafehouseUI_ChangeOwnership")) and getText("ContextMenu_Remove"). That also settles words-9.
- To see it: not showable in one run

## 5. The first list, id by id: partly and not done

Done: 405 of 494 (an id asked in two lots counts twice). Where a note says the list asked for no change, nothing is owed.

### Partly
- N13 (menu1): The offered name is numbered past the player's presets, but saving under a name one of them already has still replaces it with no question (as the game does), and the note above SAFE_ANSWER in ZeD_MainMenuSandbox.lua:692-694 still says Save as preset loses nothing.
- c34-B2 (menu1): Allow and Deny are written at the press, but the change the Invite button makes to the same list is still undone by a letter in Find: see menu1-2.
- N6 (menu2): The plain case is right (box emptied, run or a kept run loaded: "name 2" is offered). The first snippet is still replaced when the second script is typed or pasted over it with Ctrl+A (menu2-9), and when the shared first line is over 40 characters with a space as the 40th (menu2-1).
- N12 (menu2): Snippet, then Down brings the typed script back. Snippet, then a click on a kept run still loses it (menu2-2).
- c26-B3 (menu2): The run's error is named as the console's and its words are cut right. The second row and the count of two stay (menu2-3).
- c31-B4 (menu2): The swatch's frame and ring are drawn whole now. The dim over the game's painting and title video is still cut away while the window scrolls (menu2-6).
- c34-S7 (menu2): Whether Steam names show is asked once a row now, not once a build, and me() still once a row. Small; the list called it not worth a change on its own.
- c42-B4 (menu2): All three places count bytes as Steam does, but the words beside the number still say characters (menu2-5).
- c53-O1 (menu2): ZeD-GUI's own link and the stop in send_stable.py are right. The helper mod ZeD-GUI: Picks still carries the Unstable link in a stable build (menu2-8).
- c36-B4 (mods): Undo picks now turns ZeD picks off, so its line is true for the list on screen. The Files tab and the conflict card still do not say that the held copies are old and that ZeD picks must be off for load order to rule, and ZeD picks stays on in every other list (mods-1, mods-2).
- c09-B3 (lists): A player with a controller assigned who uses the mouse still loses the last column's picks to a click in another column (lists-1).
- c15-B3 (animals1): The generator and the hook keep their tables, but the washer, dryer and dishwasher cards still lose the controller's way back after a step (animals1-2), the hutch still loses the boxes waiting to be emptied (animals1-3), and the hook's kept table leaves the carcass picture blank after an empty hook (animals1-1, new).
- N10 (animals2): The chat, Messages, the station window and the game's own windows are caught. The pop-outs with no frame (a machine's or walkie's face, the seat pop-out, the popped watch) and the rolled-up side's strip are not: animals2-2.
- c15-B3 (animals2): The generator's pour and the hook's bridge are kept. Left: the kept hook table loses the carcass picture (animals2-1, new), the hutch's egg chain is still dropped (animals2-3), and the laundry's and dishwasher's way back for the controller is still lost (animals2-5).
- c16-B1 (animals2): The list's code is in as written and covers menus, prompts and other windows. The pause cover is a child of the same window, so the test does not see it: animals2-4.
- c41-S3 (guide): openCount is asked once now; the kind column's width is still asked for each ticket row (ZeD_TicketCards.lua:637), which the list called optional.
- c50-S2 (maps1): Only the fishing line is cheaper now (drawn in runs, 8329a964a). The death screen, the asleep digits and the note box are as they were, which the list allows.
- c07-S2 (maps2): The zone is looked up once, four times a second, as asked; but the kept radius and modifiers are only right while search mode is on, since the game stops updating its search manager when search mode is off (maps2-1).
- c35-B5 (menus): ContextMenu_Remove_GroundItem is out of G.DANGER; ContextMenu_DropNamedItem and ContextMenu_Vehicle_Smashwindow stay, so rows such as Smash Watermelon, Smash Pumpkin and Smash Bone are still never remembered.
- c50-S2 (menus): Fishing.lua draws its line in runs now (another lot's file); PostDeath, Sleeping and TextScale are as they were. The list said none needed.
- c06-S2 (cards): The words and the row's id are kept now; the belt rows' zone tables are still made new on every frame. No cost a player feels, so no finding.
- c10-B3 (cards): Windows, prompts and menus over the card take the click now; the paused cover, which is a part of the card's own window, still lets its presses through (cards-5).
- c10-B5 (cards): The numbers, the two rows and most words are right; Uses, the fabric's name, Tree dmg and Contents are still English in every language (cards-4).
- c38-B3 (cards): Crates, car parts and bodies are right; a bag lying on the ground is never too far (cards-2).
- c49-B3 (compat): Each player's own levels are right now. Find, All | With a trait and the folds (S.find, S.only, S.closed, traitsAsSkills.lua:64-66) are still one for all players; the list left that part optional.
- p6-S1 (craft1): Nothing to do on the 1.2 line: CC.rowsRun, CC.rowsAhead and the test in CC.refreshRow are there. The stable line is not in the tree I read; a copy of origin/main from Dec 22 12:47 had neither name, so the carry was still to do then.
- c03-B1 (craft2): The asked case is right: a wall or stairs 8 tiles from the crate brings its materials and is counted. But a wall or stairs whose materials do not fit in the inventory no longer builds at all (craft2-1), and materials in a worn bag are now carried too, which makes each wall about four times as slow (craft2-3).
- c39-S6 (hud1): It runs once an update now, but ZeD_SplitSpeed.lua:186 still raises the strip on every update, where the list asked for a raise only as it is shown (hud1-3).
- c42-B3 (hud1): Every face the list named shows the minutes; the controller wheel's Watch > Alarm slice (ZeD_DpadWheels.lua:1710), which the list did not name, still writes the hour with :00 (hud1-2).

### Not done
- c34-S2 (menu1): C.refuses in GameCompat.lua:48-50 still answers by version for every name on the list, so on 42.23 the direct save calls are never tried.
- c35-S2 (menu1): World and Spawn Next still call ZeD.GameCall.call without MM.handOver; ZeD_MainMenuWorld.lua is unchanged and ZeD_MainMenuSpawn.lua changed only in back.
- c35-S5 (menu1): ZeD_MainMenuTraits.lua changed only in back, so its panes are still rebuilt on every frame.
- p5-S3 (menu1): rt_kbmap.lua still has the two Reset clicks in two steps of their own.
- c30-S5 (menu2): ZeD_MainMenuDesktop.lua is unchanged; the list said none needed.
- c33-S4 (menu2): ZeD_MainMenuNotes.lua is unchanged; the list said none needed.
- c33-S5 (menu2): G.stateKey is still asked on every groupCache call (ZeD_MainMenuOptions.lua:707); the list said none needed.
- c34-S2 (menu2): GameCompat.lua:48-50 still refuses the calls by version alone; only loadSpawnPointsFile left the list, 15 names stay on it.
- c35-S2 (menu2): World and Spawn still call the game's step with no handOver; the list found no way for a player to meet it.
- c32-S5 (mods): No commit names it and the code is unchanged: each row in sight still builds its tags every frame.
- c32-S7 (mods): The jump still gives up after 300 frames; only the look through all the mods now runs when the list was read again, not every frame.
- c33-S3 (mods): The Options tab still rebuilds its rows and counts every frame; only the changed and reordered tests are kept now (unsaved).
- c08-B3 (lists): InventoryFilter.lua is as it was: save(S) at :223 still writes the filter to every container shown beside a filtered one; it waits for the director's word.
- c09-S2 (lists): markCountOf still makes a table and a function on each call (InventoryRenderer.lua:741-748); no fix was advised.
- c24-S4 (lists): win.titleStats (ZeD_CharacterWindow.lua:7130), tabFocusOpts (:4127), stripFocus (:4384) and _stripBtnMidpoints (:4596) are still made every frame; no fix was advised on its own.
- c01-B3 (animals2): AnimalsDisorderCatalog.lua is unchanged: bully, weak, bony, growSlow, slowWalking, brave, idiot, feeble and blind still have no row and never show.
- c02-S3 (animals2): AnimalsTab.lua's file body has 170 of the 200 locals now (169 before). The list asked for no fix.
- c30-S6 (guide): Why Send is gray is still worked out for the foot and for each stop; the list says no fix is needed.
- c35-B4 (guide): Remove make-up is still done on the client only (ZeD_MakeUp.lua:211-216); nothing is sent to a server.
- c39-S7 (guide): The studio still sets the controller's activeWhilePaused as it opens (ZeD_Studio.lua:481) and never puts it back as it closes; the list found no harm in it.
- c41-S2 (guide): An open card's foot is still built each frame; the list says leave it.
- c51-S2 (guide): Each stored line still walks the whole ring; the list says no fix now.
- p6-S3 (guide): Nothing to do on this line; it reaches the stable line with 1.2.
- c07-S5 (maps1): The list asks for no change, and none was made.
- c13-S4 (maps1): The list asks for no change in this file alone, and none was made.
- c29-S3 (maps1): The list asks for no change, and none was made: bookSub still reads every page each frame.
- c37-S3 (maps1): The list asks for no change, and none was made: V.pages is never emptied.
- c07-B3 (maps2): No commit names it: FishingLog.lua:499 still keeps one pull record for all rods (the part reachable in plain split screen), and FurnitureTab.lua:310 and :757, FlyerMap.lua:77 and :96 and FishingWall.lua:339 are as before.
- c13-B4 (maps2): Open window and Close window are still offered only from a seat (MechanicsTab.lua:704-707), where every verb is refused, so they can never be pressed; it waits for the director's choice of two.
- c13-S3 (maps2): needsCompute still asks for the items in reach for every verb (MechanicsTab.lua:929); the list itself says no fix is needed.
- c29-S3 (maps2): bookSub still reads every page of every listed notebook each frame (ZeD_JournalReaders.lua:804); the list itself says no fix is needed.
- c51-S3 (maps2): HideWorldMap still ends in the game's function with no test that the game's map exists (Overrides/WorldMap.lua:142-152); the list calls it optional.
- c02-S6 (menus): popCloseDraw is the same as before (it only shows under 4 frames a second).
- c04-B4 (menus): englishCategory is the same as before; a look call on row order.
- c14-S4 (menus): cutName is the same as before; an optional tidy.
- c26-S3 (menus): _drawBalloon is the same as before; the list said none needed.
- c42-S4 (menus): ZeD_Wheel.lua is the same as before; the list said none needed.
- c52-S3 (menus): The font stand-in is the same as before; a tidy-up only.
- p6-S2 (menus): For the stable line only; this tree already has the work.
- p6-S3 (menus): For the stable line only; this tree already has the work.
- c29-B3 (cards): The infection odds page still has no test for First Aid 10 and the header line is unchanged; it waits for the director's call.
- c29-S4 (cards): A recipe index that fails to build still keeps nothing and is built again on every draw; no sign of it today, as the build does not fail on 42.23.
- c43-B4 (cards): The toggle still writes Loot over the tab the save restored; it waits for the director's call.
- c43-S3 (cards): The container light pass still makes its tables and closures on every frame; the list asked for no fix.
- c46-S3 (cards): LifestyleHobbies_Looks.lua is unchanged; the list asked for no fix.
- p4-B8 (cards): The five QA scripts are unchanged.
- p6-S3 (cards): Nothing to do on this line: the tab speed work is in it, and the stable line gets it with 1.2.
- c45-S4 (compat): None was needed. EvolvingTraitsWorld.lua:1310-1319 (drawCredit) still asks the mod's name and author and counts on every frame.
- c46-S5 (compat): Optional in the list. The booth's wrappers in LifestyleHobbies_DJ.lua:729-753 are still unguarded.
- c47-S6 (compat): None was needed. SkillRecoveryJournal.lua:285-302 and 388 still build the word rows twice a frame.
- c48-B7 (compat): The director's call. TIYL_JournalBook.lua:1181 sets speed 0 at opening and 1224 sets speed 1 at closing, so the speed from before is still lost; b6a6c61b0 only holds the speed keys and Start while the book is open.
- c29-S4 (craft1): F.recipeIndex in ZeD_HiddenFacts.lua still keeps nothing when a build fails. The list itself says no fix is needed now, the build succeeds on 42.23.
- c18-S1 (hud1): RadioTab.lua still builds the strip's items on every frame; the list itself said it is not worth a change.
- c18-S2 (hud1): PlainFace.lua and RtvFace.lua are unchanged; the list itself said it is not worth a change.
- c20-S4 (hud1): TwoWayFace.lua is unchanged; the list asked for no change.
- c22-S4 (hud1): The belt's small tables per frame are left; the list said it is not worth a change on its own.
- c37-S4 (hud1): ZeD_Plate.lua is unchanged; the list asked for no change.
- c39-S3 (hud1): pressSlideOut still writes the class's two functions on the mod's element; the list asked for no change.
- c31-S4 (glue): The list said no fix is needed; nothing was changed.
- c45-S5 (glue): The list called it optional. eraseAt (DRAW_ON_MAP.lua:155-168) is as it was: it still sends a removal for each hit until the server answers.

## 6. Seen in the game by QA's own scripts

### pad-1 (B) With a controller, Up in a scrolled Skills or Equipment tab jumps to the tab's heading and not to the row above
- From: QA's mended rt_windows (its walk now compares every stop it lands on with every stop the tab has). Seen twice
  today on 1.1.7's code at 4K; the same lines are in 1.2.
- Where: ZeD_CharacterWindow.lua, `_buildSkillsFocusables` (1925) and the Equipment tab's builder (the heading's stop at
  2904); Input/FocusManager.lua:2060-2100, the scroll rule these rows do not take part in.
- Case:
  Skills tab, all groups open, down to the training rows, then Up again and again. The hand goes Trapping, Tracking,
  Foraging, Fishing, First Aid, Welding, Tailoring, **the heading**, Mechanics, **the heading**, and so on. Above the top
  row in view stands a group's name, so the next row is out of sight, over the pinned heading. The heading stays at its
  place while the rows scroll, so it is the nearest stop upward each time. A pressed there folds the whole list.
  Equipment tab: from the first belt row to the heading, then to the worn things.
- Fix:
  Give the rows a scrollView, as FurnitureTab, ServerTab and the tickets do ("PAD SCROLL", FocusManager.lua:1846): keep the
  view of the last draw in the tab's render (`win._skillsView = { y = scrollY, h = scrollH, off = scrollOff, span = span }`)
  and in the builder

  ```lua
  local v = win._skillsView
  if v and Focus.scrollView then
      Focus.tagScroll(rows, Focus.scrollView("skills", v.y, v.h, v.off, v.span, function(n) win._skillsScroll:setScrollPos(n / v.span) end))
      -- the training rows the same; the heading and the Find field get none
  end
  ```

  Up from the top row in view then scrolls the list a step, and the heading is reached only at the list's top. The same
  for each tab whose heading is pinned over a list that scrolls (Equipment, and Health, Warmth and Info where they do).
- To see it: the release test's rt_windows, "D-pad up passes over no stop of charTabContent", for equip and skills.

## 7. Tools and leftovers
1. ZeD_ContextMenu.lua:906-928 still handles the zones ctxbump_l, ctxbump_r, ctxchev_l and ctxchev_r; nothing makes them any
   more (Molecules.lua:4308 says so).
2. ZeD_MainMenuOptionsSub.lua:28, the page "Advanced game sounds": on 42.23 the game's own flag is off, so no player
   reaches it but through a mod that turns the flag on. Keep it or take it out; it is not tested either way.
3. locals_guard.py passes an empty or a wrong folder ("0 locals, 0 failed", PASS). One line: fail when nothing was read.
4. Input/FocusManager.lua is at 192 of the 200 names a file may hold with -debug (closed blocks count there). Eight more
   and the game does not load it for anyone who starts with -debug. KCheck shows the count.
5. FEATURE_MAP.md on 1.2: none of its 131 added rows has a release check beside it, four rows name checks that are not
   there (743, 1054, 1088, 1452), and two cells name files the repo does not have (ctab_measure.py,
   PERF_MODE_292_GROUNDWORK.md).
6. main: the ledger check fails on row 1264 until QA's commit with the mended scripts is in (it comes with this file).
7. The runner now needs zedqa_lib.ps1 beside it, or in the tools folder it is pointed at. whole_run.py was checked with
   it. After any change to the runner: `pwsh ZeDUI/tools/qa/runner_test/run_tests.ps1` (no game, two minutes).
8. The release test on main fails rt_kbmap (5 checks) until the keyboard map's fix (p5-B1) is merged there. That is
   the test doing its job.
9. After the fixes for lists-2 and craft1-2, FEATURE_MAP's rows for the World window's list and the Craft tab's bars
   want a check each; QA writes them when the fixes are in.
10. outcam.py takes what is on the screen at the game's window. When the game is not the front window that is whatever lies
   over it, so a picture can show the desktop or another program. Ask GetForegroundWindow first and, when it is not the
   game's, take no picture and say so in the report.
11. The stable line's cmap_zoom_sim.lua is an old copy and does not run clean; with 1.2's copy laid over it all 114 checks
   pass on the stable line too. Carry the file. summercar_contract_sim and woundsov_sim stop on both lines only where the
   other mods' folders are not on the disk they look at.

## 8. The three commits after b6a6c61b0 (24087f424, d72ccdc2a, 563305a68)
Read whole by two readers (31 changed places, each with its function, what it calls and who calls it), then by two more
who tried to prove the findings wrong. **The kept drawings hold**: a draw that fails puts the panel back, click zones and
surfaces stand between two real draws, a press, the pointer, the pad and a new list each make the next draw a real one,
and at rest a look costs one compare a call. What a panel is not told of (a condition ring, a count, the watch face) is at
most 0.32 s late, on the belt up to 0.9 s with its older kept boxes. Four findings, all with fixes that were tried:

### click-1 (C, new with 24087f424, both lines) With the interface hidden, a click in the world works a window nobody sees
- Where: Organisms.lua:1880, `ZeD_Window:pointerOn` (the stable line: 1784). Asked from `update()`, which goes on for a
  hidden window: edges and corners 1547, close box 1921, window box 1935, pin 1951, the halves' pins WindowHalves.lua:260.
- Case:
  The game's Toggle UI key only calls setVisible(false) on each element; it stays in the list and its update() goes on.
  `isMouseOver()` was false for a window that is not visible; the new walk asks isVisible of the elements above and answers
  true at `el == me`. With Toggle UI on a key (it has none by default) and the Character window at 444 x 420: hidden, the
  left button held a tenth of a second or more over its bottom edge and moved, and it comes back 444 x 300. The corner,
  the close box, the pin and the window box answer too. The same for a pinned chat under the Escape menu on a server (its
  edges and corners).
- Fix: `if el == me then return me:isVisible() end   -- (hidden with the whole interface: still in the list)`
  Tried: all five do nothing again when hidden, all five still answer when shown, 23 of the sims pass as before.
- To see it: ISUIHandler.toggleUI(), the button held 200 ms at (w.x + 200, w.y + w.height - 3), 100 up, let go,
  ISUIHandler.toggleUI(), read w.height.

### click-2 (B, there before, both lines) In the first tour a thing dragged, or clicked with a slip of 4 pixels, lands on the ground
- Where: ZeD_Tutorial.lua:234 and 377, the tour's see-through layer over the whole screen. It shows in
  InventoryRenderer.lua:4810 (pointerOverUI), 4758 (stripDropTarget), 4958 and 4961 (handleDrop) and
  ZeD_WorldWindow.lua:6322 (tryStripDrop); the stable line's InventoryRenderer.lua 4521, 4469, 4655, 4658.
- Case:
  The step says "Click an item and its card opens". He presses a row and the mouse slips 4 pixels: a drag. Under the layer
  every isMouseOver() is false, pointerOverUI passes the layer over, gets no from both windows and answers "over nothing":
  the thing (a closed stack whole, a held weapon too) is queued to the floor. The tour has paused the game, so he drops it
  as the tour ends. A row let go on a crate, or a crate's row let go on his bag, goes to the floor too. This is a new
  player's first five minutes, and it is the fault 24087f424 mended for the boxes, edges and cards.
- Fix (smaller than asking each drop anew): the layer 1 x 1, as ZeD's other drawing layers are (ZeD_InvTip.lua:94,
  ZeD_SpecialTip.lua:439, ZeD_Moodles.lua:987, ZeD_ActionBar.lua:808).

  ```lua
  local layer = ISPanel:new(0, 0, 1, 1)      -- ZeD_Tutorial.lua:234
  -- and line 377 (R.layer:setWidth ... setHeight) goes
  ```

  Tried from press to release with the real files: every drop in the tour goes where it goes without it, 23 sims pass. The
  balloon places itself by the screen, nothing reads the layer's size, Next and Stop tour are an element of their own above
  it. By reading it also brings back the belt's pull (ZeD_Belt.lua:3181), the curtain's tab (WindowCurtain.lua:449) and the
  tab strips' hover in the tour (still-1). Look once at the balloon and its two buttons in the game.
  As a guard against another mod's layer: InventoryRenderer.lua:4810 asks the element's own rectangle, as pointerOn does.
- To see it: Show me around, Next to "Click an item", press a row, move 10 pixels, let go, Stop tour.

### still-1 (C, new with 563305a68) The words at a window's foot blink about five times a second under an open menu
- Where: DrawTape.lua:592, DT.still.
- Case:
  World window open, nothing picked, the box at the right end of its title bar clicked and the pointer taken straight down
  the menu. The menu is a panel over the whole screen, so `panel:isMouseOver()` is false for the tab strip under it and the
  strip plays its last drawing back. Its own hover reads the raw pointer and gives the tab's words to the foot line; those
  live one redraw and now come only on real ones: 14 of 180 redraws at 60 a second, before all 180. The same on the bags'
  strip under the Character window's menu, on any strip under the open right-click menu, under another window, and in the
  whole tour, where the hover wash also trails by up to 0.2 s.
- Fix, the pointer's own place, as InventoryRenderer.lua:3323 asks it:

  ```lua
  if over == nil then
      local mx, my = panel:getMouseX(), panel:getMouseY()
      over = (_padWin ~= nil and win == _padWin) or (mx >= 0 and my >= 0 and mx < panel:getWidth() and my < panel:getHeight())
  end
  ```

  still_sim.lua's stand-in panel then needs getMouseX and getMouseY (5 when self.over == true, else -1): all 80 pass.
- To see it: as in the case; with `ZeD.DrawTape.stillOff = true` the line stands still.

### still-2 (C, new with 563305a68) The Cooking tab goes away later than before, in a stocked kitchen about 0.4 s
- Where: ZeD_CharacterWindow.lua:5287, the tab strip's `_onPrerender`, with CookingTab.lua:1860-1914 (visStep, CK.visible).
- Case:
  Only the strip's draw asks CK.visible, a step of 2 ms each time, and at rest it draws every 0.23 s. Average ms before and
  after, one carrot: 300 things in reach, comes 501 and 553, goes 543 and 960; 1,000 things, comes 503 and 801, goes 553 and
  1,406; 3,000 things, comes 526 and 1,551, goes 633 and 2,247. (Costs worked out outside the game.) The same commit moved
  the bags' reading out of the draw for this reason (`_refreshBags`).
- Fix, just before DT.still:

  ```lua
  local shown = 0
  for _, t in ipairs(ZeD_CharacterWindow.TABS) do shown = shown * 2 + (ZeD_CharacterWindow.isTabVisible(t, win) and 1 or 0) end
  DT.still(self, "tabs", self._drawNow, nil, nil, true, win._activeTab, win._drawerMode, win._drawerOpen, win._drawerItem, win._tabScrollOffset, shown)
  ```

  Tried: the old times are back, and the Radio and add-on tabs come and go at once too.

Seen beside them, older (C): Balloon.lua:834, `B.redrawHeld` draws a held balloon without the bounds Atoms.lua:1626-1634
gave it, so a name on the belt jumps above its control when the pointer goes onto it, and is gone a frame later (from the
real files outside the game, not seen in it).

## 9. The commits after 563305a68: the lists at rest and the rest of the day (fe024bd3f to 67ad9a8d3 and 2998b1540)
**Take this part into 1.2 before its release test.** All fifteen findings of the first table came with fe024bd3f, 1.2's
commit "the lists at rest". The stable line does not have them and is tested as it stands.

The list commit was read whole by three readers with three different questions (the machine itself; what a player does;
what makes a thing be drawn anew), each running the real files outside the game. **The idea holds**: in 36,000 random
redraws with clicks, wheel, drags, keys and the controller the kept picture, the click zones and the claims were the same
as a list drawn for real each time. What does not hold is what leaned on a real draw in every redraw. Every fix below is in
one patch, `tried_fixes_lists.patch` (on 67ad9a8d3, 7 files, about 50 lines and one new sim), tried together: every sim
passes, `lists_at_rest_sim.lua` fails 7 of 7 without it and 0 of 7 with it. Not yet seen in the game.

| id | grade | what a player sees | where (InventoryRenderer.lua unless said) | fix, in the patch |
|---|---|---|---|---|
| press-1, shows-1 | B | **With Immersive Searching a picked container is no longer searched; with Loot Tracker a container looked into is no longer counted.** Told of a pick: 40 of 40 before, 2 to 7 of 40 now. Loot Tracker: 20 of 20 before, 0 now | ContainerGates.seen is called only in renderItemList (3709); it must hear of every redraw | `rested` tells it, for the one list and for each column |
| rows-1 | B, by its effect an A | **The wheel one crate too far and back, then a quick press on a row: the press takes the other crate's thing.** Up to 0.46 s after coming back. With notches 60 ms apart wrong in 90 of 100 | U.whole (3443): the picture is crate 1's, the click zones are still crate 2's | the zones and the rows' places are kept with the list and come back with it |
| shows-2 | B | Two bags side by side in the Character window: a repaired or renamed thing shows its old state 1 s on average, up to 2.4 s (22 rows) or 4.9 s (43 rows); 0.3 s before | U.begin (2042): the rows' turns are counted in real draws, and those are few now | the turns are multiplied by the time since the last draw, at most by 6 (4 is the gentler choice: at most 8 rows a draw) |
| shows-4 | S2 | Two or more containers side by side in the World window never come to rest: 26 real draws a second in place of 4.5 | DrawTape.lua:368 and 585: a claim stands second in the redraw that writes it and last in those that play it | a side's claims are compared in a list of their own |
| press-7 | C | After each move the thing stands in both lists for 0.1 s and the headings count wrong for up to 0.3 s | itemModel's two waits and its build (3149 to 3153) | `DrawTape.wake(60)` there |
| press-8 | C | Same type lights 1 to 4 s late where many containers are in reach (0.1 to 0.2 before) | ContainerControls.lua:923, 1 ms of work a real draw | a list whose job is under way is drawn for real |
| press-4 | C | Marks that other mods draw on rows fill in slower, a grid of 300 after 7 s in place of 2.6 | RowMarks.pump is called only in a real draw (3533) | `rested` calls it |
| press-2 | C | Aiming with the right button held over a list: the lit row lags and its card blinks | U.over (4879) sees the old tape | the pointer needs a real draw while the sheet is live |
| press-3 | C | Typing in the open Filter with the pointer off the list: narrowed 0.1 to 0.24 s late | InventoryFilter.lua:138; the game tells of no key while a text field has the keyboard | `wake()` at the end of `changed` |
| press-6 | C | With Multi-Slot, the reason a drop was refused blinks in place of standing 2.5 s | GridLayout.lua:884 | `wake(KEEP_MS)` where it is set |
| press-5 | C | A very quick click on a stack's arrow opens it up to 0.25 s late | a press and its release between two redraws is no press for DrawTape | `wake()` at the top of content.onMouseDown in both windows |
| shows-3 | C | A bar that changed under the pointer jumps back for a moment when the pointer leaves the row | U.taped (2059) | the row's old tape is thrown away while the pointer is on it |
| rows-2 | C | The rows Same type lit stay lit up to 0.3 s after the pointer left it | U.run (3423) | a tape written lit counts as old |
| rows-3 | C | A row that throws once while the side is played back brings a second error and a wrong row | DrawTape.lua:853 | the end of the redraw puts everything back |
| rows-4 | C | A crate on show again says for up to 0.3 s what its things were when it was last looked at | DT.sheet (DrawTape.lua:669) | rows not looked at for a second are dropped |

Beside them, no fault: the `_ccMarks` test in U.whole and the locals dRB, aSec, aIcon and DT._still are not used any more;
the comments at DrawTape.lua:15-18 and 28-33, RowMarks.lua:408-409 and GridLayout.lua:43 say what is no longer so.

### Two small ones on both lines, `tried_fixes_both.patch`
- **maps3-1 (C, there before)** A click on the close box or the pages of the map's key, or on an add-on's list that lies over
  the map, goes to the map under it. Where: MapsTab.lua:1050, `ZeD_WorldMap:onMouseDown` asks the style menu and an add-on's
  tool, never `Ext.onClick`; the map is the panel on top, so the tab's own onMouseDown never hears of the press. Fix: ask it
  right after the style menu.
- **car-1 (C, new with 46c115758 and 03136ff91)** On a slow PC a picture of a car's figure can stay away: a redraw loads
  for 4 ms from the figure's start (MechanicsTab.lua:1375, 1672), so where the figure itself takes longer than that before it
  comes to a late part, that part never loads. Fix: each redraw loads one at least.

### Read and right
46c115758, 0dc0c84d6, 3160633a6, 0ea8d2ec6, 03136ff91, and the two of the evening, 67ad9a8d3 and 2998b1540 (every hunk; the
stable line has the same mends but for the four that are 1.2's own). `ZeD.InventoryPicked.widen` and `CC.barPress` are right
as they go further than asked. New Game's reload can't go round in a circle: the game takes missing mods out of the
player's list itself as it loads it.

### Still open from the parts above, and not named in build_answer.md
- **pad-1 (B, both lines)**: Up in a scrolled Skills or Equipment tab goes to the pinned heading. rt_windows fails on it on
  purpose. It is the only B of the whole hunt still open.
- hud1-2 and menus-2 (C, both lines), among the 19 small ones.

### A process fault: the 1.2 line is on one disk
bridges-12 and the tags v1.2-unstable, v1.2.1, v1.2.2 and v1.2.3-unstable are on this PC only. What players of the
Unstable copy run today can't be built again if the disk goes. Push the branch and its tags to GitHub, or, if 1.2 is not to
be seen there yet, keep `git bundle create <second disk>\zed_1_2.bundle bridges-12 --tags` and make it anew with each send.
The choice is Hermit's; QA asks for it in its report.
