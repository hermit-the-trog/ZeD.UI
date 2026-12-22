# The mod: serious bugs (grades A and B)

Look an id up here from ../CHECK_bughunt_20261222.md. Line numbers are 1.2.3 (1e0345559) unless a line says main (1.1.7, 5bde798e6). "The reader" is the first look; what stands here is the second look.

### c02-B1 Create zone throws on game 42.23: the game removed createSurroundingFence
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:729-730 (confirmZoneCreate, 718-740); callers :4085 (onClick, mouse) and :659 (gpConfirm, pad). main: same lines 729-730, callers :3988 and :659.
- Case: javap -p on zombie.iso.areas.DesignationZoneAnimal and its parent DesignationZone in the installed jar (dated Dec 14) lists no createSurroundingFence. A search of every class in the jar finds the name 0 times (control string flagForHotSave: found). The 42.22 jar kept at D:\pz_vanilla_42.22 has it. The game's own ISAddDesignationAnimalZoneUI.lua:149 makes the zone and no longer calls the fence (42.22 called it on the next line). No other file in v12\42 or the tools defines or shims the name.
  Trace: Animals tab > Create zone > drag a valid rectangle > Create. Line 729 makes the zone (the Java constructor adds it to both zone lists under a random id, no name check). Line 730 calls a nil method and throws. Lines 733-739 never run: no hot save flag, no poller refresh, no cancelZoneCreate. So zc.active stays true with phase "confirm", ISWorldObjectContextMenu.disableWorldMenu stays true (world right-click off), the zones stay shown, and the tab still asks "Create?". Each further press makes one more zone with the same name on the same squares.
  The pcall question: the mouse path has none (ZeD_WorldWindow.lua:5218-5219, drawer.onMouseDown calls AnimalsTab.onClick straight), so the game's error box counts one error per press. The pad path is inside a pcall (Input/FocusManager.lua:352-363 _fireCb wraps onActivate; ZeD_WorldWindow.lua:1013-1014), so there the throw is only printed ("[ZeD.Input] Focus: element.onActivate failed"), but the same stuck state and duplicate zones follow, because the pcall is outside confirmZoneCreate. A single throw does not trip safe mode (it needs a 2 second streak). The way out is Cancel on the question then Cancel, or closing the window or tab (AT.endZoneDraw).
  The reader's note that the pad path "calls straight in" is wrong about the pcall; the rest holds.
- Game check: one run. Quickest by Lua on a save that has a zone (makes nothing): `local zs = DesignationZoneAnimal.getAllZones(); print(zs:get(0).createSurroundingFence)` prints nil. By hand: Animals tab > Create zone > drag 3 by 3 or more > Create; look for the error count going up, the band still on "Create?", and after a second press two zones of the same name in the list once cancelled.
- Fix: delete line 730 (the 42.23 game does not fence either); if 42.22 must still load, `if zone.createSurroundingFence then zone:createSurroundingFence() end`. Also move `cancelZoneCreate(win)` up to right after line 729 so a later failure cannot leave the drawing open.

### c09-B2 A column's Take all takes from another column when two containers share a key
  CONFIRMED  grade A  lines: both
- Where: InventoryRenderer.lua:418-436 (containerKey), :631 (onViewZone), :638-652 (lootAllOf), :1287-1293 (the
  pad's stop), :2322-2328 (the foot button). main: 427, 633-641.
- Case: a world container's key is "obj:x,y,z:type" (432). Two crates stacked on one square are two objects with
  type "crate" on the same square; two bodies of one sex on a square both have type "inventorymale" or
  "inventoryfemale" (IsoDeadBody.setContainer in the jar sets exactly those). The World window lists every one as
  its own container (ZeD_WorldWindow.lua:3187-3222 bodies, 3226-3287 objects) and columns are picked by index, so
  both can stand side by side. Both foot buttons get the zone id "view:lootall:obj:10,20,0:crate"; the click hands
  only that string on (ZeD_WorldWindow.lua:6477-6478), and lootAllOf takes `the first cs whose key matches` (644-646).
  Take all under the right column empties the left one; with the left one empty, lootAllFrom returns false and
  nothing happens. Nothing guards it: the button's lit state is per container (ContainerControls.lua:836-860), so
  it shows lit over the full crate. Graded A by the brief's wording (the wrong container emptied); the harm is
  mild, the things land in the player's own bag and nothing is lost.
- Game check: one run. Two stacked crates (or two bodies of one sex on one square, e.g. kill two zombies in a
  doorway), things in both, open both as columns, click Take all at the foot of the right one: the left one's
  things come over. By Lua first: `local R, c = ZeD.InventoryRenderer, ZeD_WorldWindow.getWindow(0)._mainContent;
  print(R.containerKey(c._colStates[1].inventory, getPlayer()) == R.containerKey(c._colStates[2].inventory, getPlayer()))` prints true.
- Fix: name the column, not only the key. `function ZeD.InventoryRenderer.lootAllOf(content, key, inv)` with
  `if inv then src = inv elseif key and cols and #cols > 1 then ... end`. Mouse (631):
  `local _, cs = ZeD.InventoryRenderer.getColumnAtX(content, content:getMouseX()); ZeD.InventoryRenderer.lootAllOf(content, key, cs and cs.inventory)`.
  Pad: stamp `inv = self._inventory` on the rect at 2328, copy it onto the stop in toggleElements and pass `e.inv`
  at 1291. Leave the key itself alone (the saved List or Grid choice is stored under it).

### c10-B3 The card's click poll ignores what is drawn over it: a click on a menu or window above the card also presses the card control underneath
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ItemCard.lua:1443-1646 (ZeD_ItemCard:_pointer), called from render at :1799. The function is the same text on main.
- Case: every press in _pointer is the raw button (Detector.leftDown, Input/InputModeDetector.lua:411, is isMouseButtonDown(0) plus a tap latch; javap: GlobalObject.isMouseButtonDown is Mouse.isButtonDown with no interface check) tested against raw getMouseX/Y. I found no cover test in _pointer, in Molecules.updateActionStrip (Molecules.lua:2483-2485, the Favorite / No craft / Unwanted marks) or in _dispatchHeaderVerb. ZeD.Atoms.covered is used only for hover (Atoms.lua:200) and it counts windows only (Atoms.lua:171). Two traces:
  (b, the plain one) Character window with a food's card up (primary verb Eat); the World window, or any game window, dragged over that button. A click there: the frame the button is down sets `_headerVerbWasDown` (:1508), the release frame calls `_dispatchHeaderVerb` (:1503-1506), and the food is eaten. The same holds for Drop, Unequip, the card's X, the marks, the care verbs (a Repair spends a fixer) and the zone docks.
  (a) More with the mouse: Overrides/ContextMenu.lua:322-326 anchors the menu at the pointer and ZeD_ContextMenu.lua:1112-1123 puts the guessed cell under it, so the menu lies over the back bar. A click on a cell without moving runs the cell (ZeD_ContextMenu.lua:891-917) and also releases on the More rect below: a second menu opens. Cells beside it lie over the primary verb and the X. In list style the rows lie over the name row (rename prompt) and the marks.
  Also true as the reader says: `self._foldWasDown = down` (:1588) and `self._zoneDockWasDown = down` (:1601) accept a press that began anywhere.
- Game check: one run shows it. (1) Take an apple, open its card in the Character window, drag the World window so it lies over the card's Eat button, click that spot once in the World window: the character eats. (2) Click More, then click again without moving the mouse: the chosen row runs and a new menu opens.
- Fix: at the top of _pointer (after the item check) work out `blocked`: `ZeD.Atoms.covered(self)`, or this player's menu up (`local c = getPlayerContextMenu(self.playerNum or 0); c and c:isAnyVisible()`, the test ZeD_InvTip.lua:175-180 already uses). When blocked: set every *WasDown flag false (back, name, cancel, headerVerb, verb, mark, more, fold, zoneDock, make, watch, toggleWasDown), skip updateActionStrip and return after the scrollbar part. And arm folds and docks only on a press inside one: `_foldWasDown = down and overAFold`, `_zoneDockWasDown = down and overADock`.

### c11-B2 Marks made on a paper map are never sent to the server (multiplayer)
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/MapsTab.lua:774 (a paper map's own symbols api), :791, :793, :800, :876, :887 (the
  five writes); MapNotes.lua:268-300, :323-361; PaperMap.lua:140-145 (the item bound, mp.mapObj set). On main:
  MapsTab.lua:782, 784, 789, 863, 874, same MapNotes and PaperMap.
- Case: on a server, Read Map on a town map (Overrides/PaperMap.lua sends it to ZeD's window unless safe mode is on;
  nothing sends a client to the game's window), pick the star tool and click. MapsTab.lua:800 calls
  N.addSymbol(..., api) with the paper's api; MapNotes.addSymbol does addTexture, setRGBA, setAnchor, setScale and
  returns. The game's tool does the same four calls and then `self.mapUI.mapObj:syncItemFields()`
  (ISWorldMapSymbols.lua:80-84, called at :150). In the jar, InventoryItem.syncItemFields sends SyncItemFieldsPacket
  when GameClient.client and the item is in a local player's inventory; that packet's write calls MapItem.saveData
  and its parse does clearUserAnnotations then MapItem.loadData. WorldMapSymbolsV2.addTexture sends nothing itself,
  and sendModifySymbol / sendRemoveSymbol go to WorldMapClient (the shared world map), not the item. A grep of all
  of v12/42 finds syncItemFields only at Overrides/ItemMenu.lua:126 and ZeD_WriteNoteAction.lua:153, neither on this
  path. So the mark, the note, the recolor, the reword and the erase stay in this client's copy of the item; the
  server's copy never gets them, and any later sync of that item from the server replaces the client's marks with
  the server's (clearUserAnnotations).
  Not checked live: that the server's copy is the one the player gets back after a relog (it is the saved one on a
  42 server). Single player is not affected (syncItemFields does nothing there).
  Same gap, 1.2 only: ModSupport/DRAW_ON_MAP.lua:119-130 lays strokes on a paper map's api with no sync either.
- Game check: not showable in one run (needs a server: mark a paper map in ZeD's window, relog or hand the map to a
  second player, the mark is gone; the same steps in the game's own map window keep it).
- Fix: in MapNotes.lua add
  `function M.sync(mp) local it = mp and mp._paperItem; if it then pcall(function() it:syncItemFields() end) end end`
  and call `N.sync(mp)` after each of the five writes in MapsTab.lua when the write succeeded (and after a stroke in
  DRAW_ON_MAP.lua on 1.2).

### c13-B1 An animal's card in a trailer throws every frame and trips safe mode after two seconds
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/MechTrailer.lua:1268 (TR.renderAnimal) against 42/media/lua/client/ZeD/MechanicsTab.lua:1706-1709 (drawScrollbar, handed over at :2880). main: MechTrailer.lua:1267 against MechanicsTab.lua:1659, the same text.
- Case: the call passes six values, `(panel, x + w - scrollW, top, bodyH, total, s.cardScroll)`, to `drawScrollbar(panel, win, key, x, top, h, total, scrollY, set)`. So h is s.cardScroll (0) and total is nil, and line 1707 `if total <= h` compares nil with a number. Checked in the jar: KahluaThread's compare finds no __le for nil and calls KahluaUtil.fail ("__le not defined for operand"), so it throws; nil against nil would throw as well. Nothing before line 1268 returns early once the animal is found, and there is no pcall inside MT.render (:2911 calls TR.renderAnimal directly; the wrapper at :2921 is a plain call). The only catch is the World window's `pcall(renderer, ...)` at ZeD_WorldWindow.lua:5126, which hands every failing frame to ZeD.logOnce (:5144). logOnce calls ZeD.Safe.fault before its own once-only test (shared/ZeD/Tokens.lua:1512-1516), and S.fault trips after 15 failing frames over 2000 ms with no gap above 250 ms (SafeMode.lua:76-80, 301-309, 339-355). No option keeps the watchdog off. Player's path: stand by a livestock trailer or horsebox with an animal in it, open the Vehicle tab (no inspection needed: the animals are drawn before `if inspected`), click an animal's row (MechTrailer.lua:874 to TR.openAnimal :958). The card's body draws, the scroll bar, the pad's scroll-follow and the Open lid band never do, and about two seconds later ZeD steps aside for the session with "world tab vehicle" and writes ZeD_safe_trip.txt.
- Game check: one run. Spawn Base.Trailer_Livestock (or Base.Trailer_Horsebox), put any animal in it (the game's Add animal to trailer), open the World window's Vehicle tab on the trailer and click the animal's row. Look for the console line "[ZeD] world tab vehicle: ... __le not defined for operand" at once and the safe mode note about two seconds later; `ZeD.Safe.on()` then answers true.
- Fix: MechTrailer.lua:1268 becomes `hp.drawScrollbar(panel, win, "mech:animal", x + w - scrollW, top, bodyH, total, s.cardScroll, function(n) s.cardScroll = n end)`. The lines after it (1269-1284: the pad's scroll-follow, the Open lid band) have never run with the new helper, so the card wants one look in game after the fix.

### c15-B1 Empty's question can empty a different container than the one it named
  CONFIRMED  grade A  lines: both
- Where: ObjectCardFluid.lua:252 (key = "fluid"), 315-319 (setSides), 450-461 (the Empty verb), 769-774 (the rows'
  From / Into); ObjectCards.lua:1056 (the question keeps the verb's run and the key), 1591 (the key test each frame),
  1736-1750 (Yes), 1796-1837 (`_pointer`), 1935 (only the pad is held to the band's two buttons).
- Case: nothing stops it. Carrying a water bottle A (on the left) and a gas can B with gas. Press Empty: the band
  asks "Empty Water Bottle? ...". The body is still drawn under the question (ObjectCards.lua:1679) and B's row has
  canFrom true (not the left side, amount over 0, card not busy: ObjectCardFluid.lua:363, 383), so its From button
  is a live zone and `_pointer` hit-tests every zone. Click it: setSides puts B in t.from and touches nothing of the
  question. At Yes, `tNow.key == cf.key` is "fluid" == "fluid", def.valid passes (only the pinned container is
  looked at), and the run reads `tt.from`, now B, and queues `ISFluidContainerMenu.emptyFluidContainer(p, fcOfB)`
  (the game's ISFluidContainerMenu.lua:50: transfer if needed, then ISFluidEmptyAction). The gas is gone while the
  band named the bottle. The run does not ask canPlayerEmpty of B either. The pad cannot do it (1935), mouse only.
- Game check: one run. Spawn a water bottle with water and a gas can with gas, open the fluid card on the bottle,
  press Empty, with the mouse click From on the gas can's row (the band still names the bottle), click the band's
  Empty. Look for: the can at 0 (`item:getFluidContainer():getAmount()`), the bottle still full.
- Fix: in ObjectCardFluid.lua at the verb, hold what was asked and compare by the fluid container (repin swaps the
  wrapper, so not `==` on the wrapper): `local asked = t.from` above the verb, and in run
  `if not c or not sameContainer(c, asked) or not fc:canPlayerEmpty() or chainBusy(tt, p) then return end`
  (fc read before the test). Also `card._confirm = nil` in the two row runs at 771 and 774, as the farm garden does
  (ObjectCardFarm.lua:644). The reader's root fix (drop body zones in `_pointer` while a question is up) is sound but
  wider: check it leaves the header's close and the browse arrows live.

### c16-B1 A click on anything drawn over an object card also presses the card's control under the pointer
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ObjectCards.lua:1796-1838 (_pointer, called bare from render 1772), 1083-1098 (updateHover),
  1853-1857 (pointerOver), 1861-1874 (keys).
- Case: nothing stops it. _pointer reads isMouseButtonDown(0) and getMouseX/Y, tests only the card's own rectangle (1804),
  arms on that (1805-1811) and runs the zone on release (1834). No pointerOn, no ZeD.Atoms.covered, no menu flag anywhere in
  the file (grep for Menu, modal, covered, isMouseOver, pointerOn: nothing). The window's own boxes do test it
  (Organisms.lua:1899, 1913, 1929). Traced: generator card open, a right-click menu from the inventory list beside it (or the
  Character window dragged across) lies over the card's verb; the click on the menu item or on the window lands there and
  the card also arms and runs the verb under the same spot (Turn off, Take, the back key, the trade's Accept deal).
  Graded A as a wrong action taken; it needs something drawn over the card, which a menu does in normal play.
- Game check: open a generator card; drag the Character window so an inventory row lies over the card's first verb (or
  right-click so a menu falls over it); click there once. Look for the generator switching (or the card closing when the
  spot is over the back key) besides what the click did on top.
- Fix: in _pointer before 1805 and in pointerOver():
  `local win = worldWin(self.playerNum); if win and not win:pointerOn() then inside = false end`
  (pointerOn is UIElement.isMouseOver, the engine's own picking, so menus and prompts count too). For a press already
  armed, a release with inside false runs nothing, as now.

### c32-B1 Discard changes rewrites the load order of a save, a server or a new game with the main menu's order
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:795-804 (openedOrder), 807-819 (discard), 1372 (the Discard changes button, shown in every context through back() at 876). main: ZeD_MainMenuMods.lua:678-687 and 690-702, the same text.
- Case: getActivatedMods() is ZomboidFileSystem.getModIDs() (javap), the list the menu is running, whatever list the screen is showing. For a save the model's list is ActiveMods "currentGame" (ModSelectorModel.lua:226-234). Menu runs A, B. The save's mods.txt holds X, B, A. Load, More, Mods on that save, turn B off, Back, Discard changes: applyOnSet puts B back (list X, A, B), then openedOrder gives A, B (the menu's order) then X, saveOrder writes that into "currentGame", accept runs acceptChanges and manipulateSavefile(folder, "WriteModsDotTxt") (ModSelectorModel.lua:249-252). The save now loads A, B, X. Nothing guards it: the Undo changes button is hidden outside the player's own list (1474-1476) but Discard is not, and no copy of the opening order is kept. A server's list goes the same way through serverSettingsFinishFunc. No harm when the save's mods are all off at the menu, or when the common mods are in the same order with the save's extras last.
- Game check: one run. Menu list with two mods on, A before B. A save whose mods.txt lists B before A (edit the file, or set it once on that save's Load order page and Accept). Load, More, Mods, turn any mod off, Back, Discard changes. Read the save's mods.txt: A is before B.
- Fix: keep the order the visit started with. The screen is entered from several places (MM.openMods, ZeD_MainMenuSaves.lua:483 and 1103, ZeD_MenuItems.lua:235, the game's own Choose mods through ZeD.SaveAccess), all of which set the list before the first frame, so take it in the window: in onShow `self._order0 = nil`; at the top of prerender `if not self._order0 and model() then self._order0 = jlist(model():getActiveMods():getMods()) end`; in openedOrder walk `self._order0 or jlist(getActivatedMods())` in place of getActivatedMods() (the second loop stays).

### c34-B2 The Invite page's Find undoes an Allow or Deny just made (co-op host)
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuPlayers.lua:375-382 (IV.fill), 401-406 (IV.find, on every letter), 530 (toggle), 564-566 (the only save, on leaving); game InviteFriends.lua:16-53, 207-222, 242-252.
- Case: co-op host, invited.ini holds friend B. Invite page, pick B, Deny: toggleAllowDeny clears invited[B] and sends "invite-remove"; no file is written. Type one letter in Find: IV.find, IV.fill, the game's fillList, whose last line is loadInvitedFile: `self.invited = {}`, then each line of the file is set again and "invite-add" is sent for it. B may join again; leaving the page then writes B back. The other way: Allow A (not in the file) then type in Find: invited[A] is dropped with no "invite-remove", so the server lets A in while the page says Deny and the file never gets A. Nothing guards it: IV.fill is a bare pcall around fillList; the game's own refreshList saves first (58), its filter does not (336-338).
- Game check: one run, but as a co-op host with Steam on and one friend (not a -nosteam run): Host, Escape, Invite, pick a friend, Allow, type a letter of their name in Find: the tag falls back to Deny.
- Fix: in IV.fill before `g:fillList()`: `if g.isCoopHost and type(g.invited) == "table" and g.saveInvitedFile then g:saveInvitedFile() end`.

### c34-S1 Return answers Delete to "delete this save?"
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSaves.lua:956-971 (keyOther), 363-384 (askDelete, delete), 577 (the hand lands on Cancel), 610-615 (Cancel first, Delete second); reached by Overrides/MainMenu.lua:293-297 and ZeD_MainMenu.lua:3331-3342; ZeD_SaveAccess.lua:296-320.
- Case: Load game, a save is always picked (the latest by default). Delete key (on release): askDelete, the question opens, focusId "confirm:no". Return (on release): line 967 calls self:delete() whatever the focus is; delete goes straight to SA.delete (the game's deleteSave, or the Yes of its question): deleteRecursively, no bin, no second question. The only Return guard is `_enterAt` (957), which covers Return after a text field. Options (2576) and Sandbox (770) ignore Return under any question; the controller's A acts on the focused answer, which starts on Cancel (ZeD_MainMenu.lua:2621), so only the keyboard's Return skips the default. The game's own screen has no Delete key and its Return always plays (LoadGameScreen.lua:943-952). No recorded decision for Return = Delete was found; the comment at 955 says "Return plays (or renames); Delete asks".
- Game check: one run on a throwaway save: Load game, pick it, press Delete, press Return: the row and the folder are gone.
- Fix: lines 966-969 become `if self.confirm == "delete" then return false end` (as Options and Sandbox), or Return follows the focus: `if key == Keyboard.KEY_RETURN then if self.focusId == "confirm:yes" then self:delete() else self:setConfirm(false) end; return true end`.

### c36-B2 Messages: an error after an answered question makes the error reader throw every frame, until ZeD steps aside and the game freezes
  CONFIRMED  grade A (safe mode trips; the reader missed this)  lines: both
- Where: ZeD_Messages.lua:623-633 (fileError), 153-162 (source keeps the kind it was made with), 197-204 (M.add puts the item first), 670-698 (readErrors), 854-866 (frame)
- Case, errors first, then a note or an answered question: the mod "X" throws once: `sources["X"] = { kind = "err", items = { errCard } }`. X then asks a yes/no question and the player answers it: `M.answered` (480-486) adds `{ k = "ask" }`, so items = { ask, errCard }, kind still "err". (This route needs no setting: `answered` only tests _zedSource and getPlayer. A plain OK note takes it too when "keep other mods' notes" is on, 455 catchNote; that one is off by default, Settings.lua:441.) X throws again: 627 takes items[1] = the ask, 633 does `nil + 1` and throws.
  It is far worse than the reader says ("dropped, logged once"): the throw feeds itself.
  1. The throw is after `errSeen = n` and before `pending = nil` (exception branch and tail of readErrors). `pending` is a file-level local, so X's error text stays in it.
  2. The game counts an error even when pcall catches it (KahluaThread in the jar: arithmetic on nil calls doStacktraceProper, whose flushErrorMessage adds an entry and does errorCount + 1; the catch block at the end of luaMainloop then calls debugException and doStacktraceProper, one entry each). So ZeD's own throw adds three entries and moves the counter.
  3. Next frame `moved` is true (858), readErrors runs again: the first new entry is joined to `pending`, the next holds "Exception", so fileError(pending .. s) runs with X's name still first in the text: the same throw, three more entries. This repeats every drawn frame.
  4. frame() passes each failure to ZeD.logOnce (861, 866), and logOnce calls ZeD.Safe.fault on every call, before its own once-only test (Tokens.lua:1512-1516). One place failing for 2 seconds over 15 frames trips the watchdog (client/ZeD/SafeMode.lua:77-80, stepStreak, S.fault): safe mode, the whole interface goes back to the game for the session, with a note naming "messages: reading the errors".
  5. frame() has no safe mode test, so it goes on after the trip: a stack dump to console.txt every frame, `pending` longer each frame, and no error of any mod filed any more. It ends only when X's entry in Messages is deleted or the game is left.
  Limit: it needs an error whose entries start with the separator line (index of a non-table and the like), as those carry the mod's name into fileError; an exception entry with no mod name is filed under the game.
- Case, note first, then errors: kind is "mods", so 627 gives false, 628 makes a new card for every error (count 1 each) and a new toast each; a mod that throws every tick adds cards without limit (KEEP_ERRORS caps texts in one card, nothing caps cards), and the open window lays every one out per draw. M.reportAll (820) and savePlaces (592) skip the source, so Copy bug report says no errors for that mod; M.report (781) gives only the newest.
- Nothing stops it: the names match (both are the mod's display name; the error line's "MOD:" name and mi:getName()); no other code changes `src.kind` (grep).
- Game check: one run, by script, with a save loaded: `local M=ZeD.Messages; M.sources["QA X"]={name="QA X",kind="err",at=1,items={{k="ask",text="q",read=true},{k="err",count=1,firsts={},texts={"t"},read=true}}}`, then raise an error whose frame says MOD:QA X; simpler with the QA mod ZeDQAShim: let it throw once, answer a yes/no ISModalDialog it opens, let it throw again, index a nil the second time: within about 2 seconds ZeD steps aside (safe mode note), and console.txt fills with "__add not defined for operands" stacks.
- Fix: in fileError, find the error card by its mark and clear pending before filing:
  ```lua
  local function errItem(src) for _, it in ipairs(src and src.items or {}) do if it.k == "err" then return it end end end
  -- 627: local item = errItem(M.sources[name])
  -- readErrors: local p = pending; pending = nil; fileError(p and (p .. "\n" .. s) or s)   (and the same swap at the other two calls)
  ```
  Use errItem in savePlaces (592), report (781), reportOne (789), reportAll (820 and its loop), and in the window's row count (ZeD_MessagesWindow.lua:461). In M.add, when an error card joins a "mods" source or the other way round, leave the kind as it is; the dot and heading are cosmetic. Clearing pending first matters on its own: it is what breaks the loop if fileError ever throws for another reason (then the frame after files ZeD's own throw as one error and stops).

### c38-B1 Notebook: Done throws the writing away once the notebook is locked
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Reader.lua:888-903 (done), 869-878 (toggleLock), 835-837 (isLockedByMe), 1093-1105 (canDone hides the button), 544 (pad help still says Y Done), 757 (pad Y calls done), 906-912 (endWriting saves nothing)
- Case: open a notebook with a pencil, type "abc" on page 1, press Lock. toggleLock sets the lock on the item at once, so isLockedByMe() is true from then on. With the mouse the band now has no Done (canDone is false), only Back and Unlock; Back runs endWriting, which writes nothing. With a pad the help line still shows Y Done and Y runs done(), whose whole save block is skipped by "not self:isLockedByMe()", then closes. Either way item:addPage is never called: page 1 stays as it was and the notebook is locked. I looked for a save elsewhere and found none: toggleLock, endWriting, destroy, the update at 728 and the game's ISWriteSomething:stop (syncItemFields only) do not write pages. The game's own window does save in this order: ISUIWriteJournal.lua:193-203 locks, then OK (213-220) calls ISInventoryPaneContextMenu.onWriteSomethingClick (2700-2707), which adds every page and the name with no lock test. A notebook that was already locked when opened is not harmed by the skip (nothing could be typed).
- Game check: one run. Spawn Base.Notebook and Base.Pencil, right-click the notebook, Write, type a word, click Lock (Done vanishes), click Back. Open it again: the page is empty and it is locked. Pad: same, pressing Y at the "Y Done" prompt.
- Fix: save whenever the window can be written. Line 889 `if not self.readOnly then` and line 1093 `local canDone = not self.readOnly`. Leave the two setEditable lines (1034, 1045) as they are.

### c38-B2 Opening a paper or a flyer pin while writing in a notebook takes the notebook's window
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Reader.lua:1156-1162 (R.openPrint), 1233-1239 (R.openPrintId), 108-129 (setPrint, setPrintMedia set mode "print"), 1226 (the guard R.openLabel has and these two lack); callers ZeD_JournalReaders.lua:516-518 (Open full) and FlyerMap.lua:282-286 (a map pin)
- Case: one reader window per player (window(), 1129-1139). Player writes in a notebook, then clicks Open full on a read paper in the Journal tab (the notebook window is centered and not modal, so the Character window stays clickable; a natural thing to do when copying from a flyer). openPrint takes the same window and setPrint flips mode to "print" with no save. From then on prerender takes the print path, so drawNotePage no longer runs and nothing hides nbEntry and nbTitle (only 908 and 916 do): both fields stay drawn over the paper. update's line 728 only watches the action while mode is "notebook", so the write action keeps running; when the player steps, ISWriteSomething:stop calls modal:destroy(), which closes the reader. self.pages is never written to the item. The third caller, Overrides/PrintMedia.lua:26, cannot fire meanwhile (its read action waits behind the write action in the queue).
- Game check: one run. Start writing in a notebook, type a word, then in the debug console: `local p=getPlayer() local its=p:getInventory():getItems() for i=0,its:size()-1 do local it=its:get(i) if it:getModData().printMedia then ZeD.Reader.openPrint(p,it) break end end` with a flyer carried (or click Open full in Journal, Papers). Look for the paper with the notebook's text over it; take a step; open the notebook again: the word is gone.
- Fix: the same guard as openLabel in both functions, before setPrint / setPrintMedia: `if win.mode == "notebook" and win:getIsVisible() then return false end`. (displayPrintMedia then falls back to the game's window, which is right.)

### c42-B2 A trip through the description editor drops parts of a Workshop page
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorkshopText.lua:156-206 (BB.parse: 165 the tag match, 191-196 the table), 93-125 (writeBlock: 102, 105-110, 117-122), 143-153 (addText: 148-149). Handed back by ZeD_MainMenuDescEdit.lua:187 and 193 (finish(true) from "Use this description" at 517 and Keep at 505) into ZeD_MainMenuWorkshop.lua:479-482 (it:setDescription).
- Case: ran the file itself outside the game (LuaJIT, the same pattern rules) with BB.write(BB.parse(s)); all six come out as the reader said:
  1. `[quote=Author]words[/quote]` -> `[quote]words[/quote]` (the author is lost; the same for `[table noborder=1 equalcells=1]`).
  2. `[TABLE][TR][TD]a[/TD][TD]b[/TD][/TR][/TABLE]` -> `[table]\n[/table]` (every cell lost).
  3. `[table][tr][td]a\nb[/td][td]c[/td][/tr][/table]` -> two rows, `[th]a[/th]` then `[td]b[/td][td]c[/td]`.
  4. a table with no header row -> its first row written as `[th]`.
  5. `[url=https://x.y]line one\nline two[/url]` -> `[url=https://x.y]line one[/url]` (line two lost).
  6. `[table]stray[tr][td]a[/td][/tr]tail[/table]` -> "stray" and "tail" lost. One more of the same kind: a cell holding " | " comes back as two cells.
  Nothing catches it: "Use this description" is live whenever the text fits (517, off only when over the count), so opening the editor and pressing it with no edit at all rewrites the page; changed() (208-209) compares against the already rewritten text, so no question is asked. Words are lost in 1, 2, 5 and 6; 3 and 4 change the look only. Grade A for the lost words (the page is then saved to workshop.txt and sent); it takes a page with those codes, so it is narrow.
- Game check: one run, no upload: at the main menu open the Lua console and print `ZeD.BB.write(ZeD.BB.parse("[quote=Author]words[/quote]"))` and `ZeD.BB.write(ZeD.BB.parse("[TABLE][TR][TD]a[/TD][/TR][/TABLE]"))`; they print `[quote]words[/quote]` and an empty table. Or put those codes in a Workshop folder's description, open Edit description, press Use this description and read the form's text.
- Fix: keep the file's own rule in one place, tried in memory on the six inputs and on a normal page (h1, text, list, table with a header row, hr, img, code, `[H2]` all still become blocks; each of the six comes back unchanged as a text block, and a second trip changes nothing). In BB.parse, just before `pos = cb + 1` at the end of the closed-tag branch (line ~202):
  ```lua
  local raw, blk = s:sub(a, cb), blocks[#blocks]
  if (string.lower(writeBlock(blk)):gsub("%s+", "")) ~= (string.lower(raw):gsub("%s+", "")) then
      blocks[#blocks] = { kind = "text", text = raw }   -- (it would not write back the same: kept as it was typed)
  end
  ```
  and in addText (148) make a link block only when the words hold no line break: `if addr and not words:find("[", 1, true) and not words:find("\n", 1, true) then`.

### c49-B2 A throw in the Traits tab from another mod's data counts toward safe mode's watchdog: two seconds of it sends all of ZeD home
  CONFIRMED  grade A  lines: both
- Where: MS/traitsAsSkills.lua:756 (S.render) under ZD/ZeD_CharacterWindow.lua:5832-5839 (main: 5825), which calls ZeD.logOnce("tab traits", err) on every failing frame; 42/media/lua/shared/ZeD/Tokens.lua:1512-1516 (fault before the dedup); ZD/SafeMode.lua:339-355. MS/TraitsTab.lua:70, 79, 90 the same for another mod's rows.
- Case: the path is as the reader says and nothing stops it: the window does not stop calling a tab that threw, and logOnce counts every call. Unguarded reads of the mod in the draw: 176 and 181 (TAS.ClientState, Spectrum().registry), 526-534 (fmtEntry), 537-543 (actionLists), 561-567 (progressText). The details follow the hovered row as well as the picked one (638), so resting the pointer on a bad row for two seconds is enough. What keeps it from happening today: with Traits As Skills as it is on disk nothing throws (TASXPActions.lua entries are numbers or lists of numbers, perks are Perks objects). So it is a real path with no trigger in the mod's current version; it needs a mod update or a third mod's ladder (Spectrum.register checks only id and bands, 3784847437 .../shared/TAS/TASSpectrum.lua:24-33).
- Game check: one run, Traits As Skills on. Open the Traits tab, then in the Lua console: `for id, a in pairs(TAS.XP.actions) do a.good = { { action = "x", min = {}, max = {} } } end`. Click a ladder that earns XP and wait two seconds: the "stepped aside" note shows, console.txt has "[ZeD] Safe mode: ZeD-GUI stepped aside (tab traits)".
- Fix: the reader's. In traitsAsSkills.lua wrap the two readers of the mod in pcall with a file-local once-only print (V.note's pattern, MS/VSKDash.lua:95-100): the body of refresh, and `local okD, items = pcall(detailItems, p, r); if not okD then note(items); r = nil end` before the "pick a row" branch in drawDetail. In TraitsTab.lua swap the three ZeD.logOnce calls for the same kind of note.

### c50-B4 Going "back on top" of a wrapper that wraps ZeD's own makes an endless call loop (two places)
  CONFIRMED  grade A (needs one of the mods named)  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/Prompts.lua:57, :70, :75-84 (every OnTick and OnFETick); 42/media/lua/client/ZeD/Overrides/ContextMenu.lua:236, :274-281 (OnGameStart, EveryOneMinute)
- Shown: hunt/run/c50/loop_min.lua cuts the mod's own lines out of the two files (nothing retyped) and runs them in lua51 with stand-ins around them; output in loop_min.out, the same for v12 and main:
  - a mod that wraps what is in the slot: the class itself with ZeD on is fine (ZeD's prompt); ISModalDialog.new(subclass, ...) and safe mode never end.
  - a mod that wraps the game's own function it kept at file load (Neat Rocco): no loop.
  - world menu, Neat Building before ZeD and a third mod wrapping on OnGameStart after ZeD: right-click works until the next game minute, then never ends.
- The reader knew of no such mod. There are real ones on this PC:
  - Hardship: Bonds (Workshop 3811765322, HB_CompatEHR.lua:108-116, installed on OnGameStart, no condition): `local original = ISModalDialog.new; ISModalDialog.new = function(self, ...) ... return original(self, ...) end`. ZeD's next tick makes the loop.
  - SaucedCarts (3651954650, TransferRestrictions.lua:803-821, called from its OnGameStart) and SandboxControl (3825312974, BuildPalette.lua:2236-2253, OnGameStart) wrap createMenu the same way. They loop only when Neat Building (3536052310) loads before ZeD and they load after ZeD; without Neat Building before it, ContextMenu.lua never registers backOnTop.
- Case 1 (freeze): ZeD with Hardship: Bonds, ZeD's safe mode on, in game: any question the game asks with ISModalDialog:new (Sleep on a bed, ISWorldObjectContextMenu.lua:953; Quit to desktop, MainScreen.lua:1459; killing an animal). ready() is false, so ZeD -> Bonds' wrapper -> ZeD ... Both are tail calls, and the game's Kahlua reuses the frame for one (KahluaThread, opcode 30 at 3231-3474: sets closure and localBase on the same frame, no pushNewCallFrame), so there is no stack overflow to stop it: the game hangs. With safe mode off the same happens for a mod's dialog that derives from ISModalDialog and calls ISModalDialog.new(self, ...), and whenever ZeD's prompt fails to build. (The game's one such subclass, the monitor question, is not reached with ZeD's own Options up: ZeD_MainMenuOptions.lua:2648-2650 asks in its window.) So safe mode, the way out of trouble, is where it bites.
- Case 2 (error): Neat Building, ZeD, SaucedCarts in that order: from the first game minute every world right-click ends in "Stack overflow" (Coroutine limits: 1000 frames, 3000 stack slots) and no menu opens.
- Game check: yes. With ZeD alone, in game: `local o = ISModalDialog.new; ISModalDialog.new = function(self, ...) QA_N = (QA_N or 0) + 1; if QA_N > 500 then error("loop") end; return o(self, ...) end`, wait a tick, then `ISModalDialog.new(ISModalDialog:derive("QA"), 0, 0, 10, 10, "t", false)`: "loop" is raised. (Keep the counter, or the game hangs.)
- Fix: guard the fall-through. In hookNew: `local first, busy = orig, false; local function under(self, ...) if busy then return first(self, ...) end; busy = true; local ok, o = pcall(orig, self, ...); busy = false; if not ok then error(o, 0) end; return o end`, and both `return orig(self, ...)` become `return under(self, ...)`. In the world menu the same around :236, with V.worldCreateMenu as `first`. (Checked on the prompts in run/c50/rewrap_loop.lua, case 5: ZeD, the mod's wrapper once, ZeD, the game's.) If another mod is legitimately opened from inside `orig` it only gets the game's dialog, which is acceptable.

### c51-B1 One player can push every waiting letter out of another player's mailbox
  CONFIRMED  grade A  lines: both
- Where: 42/media/lua/server/ZeD/ZeD_ServerMail.lua:193-203 (deliver), reached from p_send at :353-396; limits in
  42/media/lua/shared/ZeD/ZeD_MailProto.lua:30-34. Same file on main.
- Case: Bob is offline with 3 letters waiting from friends. Mallory (a plain account, the stock client is enough) sends Bob
  50 letters. Each passes p_send: the only limits are 2 s between accepted letters (Srv.left, SEND_MS), 60 an hour (hourRoom)
  and the general 10 commands in 5 s. At letter 48 the box is at 50, and from then `while b.n >= ML.INBOX_MAX do dropAt(md, k,
  b, 1)` drops index 1, the friends' letters first. After about 100 s all three are gone; their senders were answered ok and
  their clients hold them as sent. Looked for a stop and found none: deliver has no test of the sender, the mute list is only
  set by the recipient's own client at dial-in, and the gates only shut out banned or unagreed accounts. An online recipient
  is safe (each letter comes down at once and p_got empties the box), so it needs the recipient offline.
- Game check: not showable in one run (two accounts, one of them offline). On a server's Lua it can be shown by calling the
  registered handler 51 times for one sender and reading Srv.Mail.md.boxes.
- Fix: a sender's share of one box, in deliver before the INBOX_MAX loop (FROM_MAX new in Ml.L; 5 or 10 is a design call):
  ```lua
  local from, mine, first = low(m.from), 0, nil
  for i = 1, b.n do
      if low(b[i].from) == from then mine = mine + 1; first = first or i end
  end
  if first and mine >= ML.FROM_MAX then dropAt(md, k, b, first); b = boxOf(md, k, true) end
  ```

### c01-B1 Animals inside a hutch drop out of the zone count, the totals and the alerts
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsAlertPoller.lua:71-81 and 102-121 (discoverPlayerAnimals), 219 (summary.count), 292-318 (computeTotals), 157-209 (computeAlerts). The file is the same in main.
- Case: six hens in zone "Coop" with an open hutch. At night each walks in: BaseAnimalBehavior calls IsoHutch.addAnimalInside, then IsoAnimal.removeFromWorld and removeFromSquare. removeFromWorld takes the hen out of the cell's objectList (IsoCell.getAnimals is built from that list) and calls dZone.removeAnimal (getAnimalsConnected reads that set). No class but IsoHutch, the behavior and the network packets touches animalInside, and DesignationZoneAnimal never reads it. On the next game minute refreshCache finds the hens in neither list: the zone row reads 0, Totals drop by six, eggs per day reads 0 and no hungry or thirsty alert can rise for them. The game's own window adds hutch:getAnimalInside():size() (ISDesignationAnimalZoneUI.lua:282-287) and lists them (:368-374). Nothing in the mod adds them back: the only other reads of getAnimalInside are the hutch row's own line (AnimalsTab.lua:2057) and the hutch card. I found no guard.
- Game check: one run. Pen with a hutch (door open) and hens in an animal zone. Either set the clock to night and wait until they are in, or by Lua for each hen: `hutch:addAnimalInside(hen); hen:removeFromWorld(); hen:removeFromSquare()`. Then `ZeD.AnimalsAlertPoller.refreshCache()` and compare `ZeD.AnimalsAlertPoller.getSummaryOf(zone).count` with `zone:getAnimalsConnected():size() + hutch:getAnimalInside():size()`; on screen, the Animals tab's zone row against the game's zone window.
- Fix: in discoverPlayerAnimals, inside the streamed-zone loop after the getAnimalsConnected block:
  ```lua
  local okH, hs = pcall(zone.getHutchsConnected, zone)
  if okH and hs then
      for j = 0, hs:size() - 1 do
          local okI, it2 = pcall(function() return hs:get(j):getAnimalInside():values():iterator() end)
          while okI and it2 and it2:hasNext() do put(zone, it2:next()) end
      end
  end
  ```
  and, with it, refuse Feed for a hen inside: in AnimalsQuick.lua AQ.canFeed (395) add `if ocall(animal, "getHutch") then return false, ZeD.tr("UI_ZeD_Animals_OutOfReach") end`. This is needed because feedGate (179-182) and pointsKnown (446) take an animal that is out of the world and in no vehicle as held in the hands, so it would be fed from anywhere. The reader's guard is safe: IsoAnimal.hutch is set only by addAnimalInside and addAnimalInNestBox and is cleared by addAnimalOutside, releaseAnimal and removeAnimal, so getHutch() is non-nil only while inside. Milk, Shear and Walk to already refuse (getSquare is nil).

### c01-B2 Two zones with the same name share one page: the second zone's row opens the first zone
  CONFIRMED  grade B  lines: both
- Where: AnimalsAlertPoller.lua:343-352 (first name wins in zoneSummaries and zoneOf), 370-372, 387-390; AnimalsTab.lua:204-215 (getZoneByName, first match), 1519 (the row stores summary.name), 4256 (the press navigates by name), 2637, 2722, 3617, 3706, 3758 (the page reads by name), 748, 778, 813, 836 (rename and remove by name). Main: same code at 1449, 2541, 3521, 3662.
- Case: the overview draws one row per zone object (getSummaryOf, :1721) but every row opens the page by name. RandomizedRanchBase.checkRanchStory makes a DesignationZoneAnimal named "Ranch" for every Ranch zone of the map as it streams in; only when the spawn roll succeeds does randomizeRanch rename it ("Ranch %1 %2" with a random number), so every empty map pen stays plain "Ranch". A farm with two separate pens gives two streamed "Ranch" zones. The player puts three cows in the second: its row reads 3, a press opens the first pen's page with 0 animals, and the three cows cannot be reached from the tab. Rename and Remove zone on that page act on the first zone (the one the page and its ground highlight show, not the one pressed).
- Corrections to the reader: the game's add-zone window does refuse a taken name (ISAddDesignationAnimalZoneUI.lua:33, 121); the sources of a shared name are the map's ranches and the game's own rename (ISDesignationZonePanel.lua:220, no check). Pens that touch are one herd to the game and the map gives them one name on purpose, so for those the shared page shows the right animals; the fault bites on pens that do not touch.
- Game check: one run. `local p=getPlayer(); local x,y=math.floor(p:getX()),math.floor(p:getY()); local z1=DesignationZoneAnimal.new("Twin",x+2,y+2,0,x+6,y+6,true); local z2=DesignationZoneAnimal.new("Twin",x+12,y+2,0,x+16,y+6,true)`, put one animal in the second, `ZeD.AnimalsAlertPoller.refreshCache()`. `getSummaryOf(z2).count` is 1 while `#getAnimalsInZone("Twin")` is 0; on screen two "Twin" rows (0 and 1) and the row that reads 1 opens an empty page.
- Fix: as the reader says. In refreshCache: `local key = summary.name or "?"; if CACHE.zoneSummaries[key] then key = key .. " #" .. tostring(zone:getId()) end; summary.key = key`, store under key; the row stores `zoneName = summary.key`; getZoneByName returns `summary.zone` from the poller for that key (falling back to the name walk), and the page titles itself with summary.name.

### c02-B5 Split view: the zone drawing is shown and picked for player 1 only
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/AnimalsTab.lua:893-894 (pickSquare), :946 and :953 (updateZoneCreateMouse, called every frame at :1003); main same lines.
- Case: the rest of the function uses WPN(win) (player at :884, _overZeD at :901), but the two highlights go to addAreaHighlightForPlayer(0, ...) and the pick to screenToIsoX/Y(0, ...). javap: the highlight is kept per player index and drawn only in that player's view (FBORenderAreaHighlights.addHighlightForPlayer, Drawer.playerIndex). So a second player drawing a zone by pad sees neither the cursor tile nor the rectangle in their own view (player 1 sees them instead), and since the idle branch reads isMouseButtonDown(0) for any window, a mouse press by player 1 on the world drops player 2's first corner through player 1's camera. The game's own screen passes self.playerNum and skips the mouse for players other than 0 (ISAddDesignationAnimalZoneUI.lua:270, 298-304). Grade B for split view only; single player is not touched.
- Game check: not showable in one run without a second controller player (split view): player 2 > Animals > Create zone > A, move with the D-pad, and look for the rectangle in player 2's view.
- Fix: pass WPN(win) to the two highlight calls and the two screenToIso calls, and wrap the mouse branches in `if WPN(win) == 0 then`.

### c03-B1 A wall or stairs build throws away the materials the Build tab just queued to fetch
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/BuildingTab.lua:605-636 (the tryBuild override in startBuild); main the same at 572-606. Game: server/BuildingObjects/ISBuildingObject.lua:181-289 (tryBuild, walkTo called at 213), ISBuildIsoEntity.lua:9-31 (walkTo) and 874-879 (its tryBuild), shared/luautils.lua:118-121, 212-215, 398-404, client/TimedActions/ISTimedActionQueue.lua:46-58 and 236-243.
- What the game itself does: nothing is ever moved. ISBuildingObject.tryBuild makes the build action, calls `self:walkTo`, equips a hammer, queues the build; the materials are used where they lie by `buildPanelLogic:performCurrentRecipe()` in ISBuildIsoEntity:create (line 558) from the logic's containers, which ISBuildPanel:update reads again as the player moves. So in the plain game a wall placed out of reach of its crate also runs for nothing. For a wall-like piece the game's walk is `luautils.walkAdjWall(playerObj, square, self.north)` and for stairs `luautils.walkAdj(playerObj, square, false, excludeTiles)`: neither passes keepActions, so both start with `ISTimedActionQueue.clear(playerObj)`, which is `character:StopAllActionQueue()` then `queue:clearQueue()` (cancel every action not started, `table.wipe(self.queue)`). Only the floor and furniture walk keeps the queue (`walkAdjSquares(playerObj, excludeTiles, true, true)`). The game can clear there because it has queued nothing before the walk; the mod has.
- Case: planks and nails in a crate, Build tab, a wooden wall (isWallLike is set by the cursor's render, ISBuildIsoEntity.lua:90), click a tile 8 tiles from the crate. The override queues a walk to the crate and one transfer per item (transferIfNeeded, the first one begins at once), reads `before` (say 7), then ISBuildIsoEntity.tryBuild runs: walkAdjWall stops the running transfer and wipes the queue, then queues the walk and the build. Queue is now walk, build. The character walks off without the materials, the logic's containers are read again at the wall (refreshContainers), the crate is out of reach, the build runs its whole time and "consume failed". I found no guard: `q.queue` is the same table after the wipe, nothing re-queues the transfers. Second effect, traced: the loop `for i = math.max(1, before), #after` is `for i = 7, 2`, never runs, `built` stays false, countOnDone is never put on the build action, and `CC.returnCraftInputs(playerObj, all)` queues put-backs for things that never moved (harmless: setAllowMissingItems(true), time 0, ISInventoryTransferAction.lua:521). The lost count needs no distance: any wall or stairs built from a worn bag or a crate at arm's length with 3 or more moved inputs (4 or more when a hammer equip is queued) is built but not counted in ZeD_BuildCounts.
- One slip in the reader's change: `local act = ISBuildIsoEntity.tryBuild(...)` gives nil, ISBuildIsoEntity:tryBuild has no return (lines 874-879). Find the action by type.
- Game check: one run. Crate with 2 planks and 4 nails, nothing on you, Build tab, wooden wall frame, place it 8 tiles away. Look for: the character does not go to the crate first, hammers, no wall. Same again with the cross (not wall-like): it fetches first and the cross is built. By Lua right after the click: no ISInventoryTransferAction in `ISTimedActionQueue.getTimedActionQueue(getPlayer()).queue`. For the count: materials in a worn backpack, wall on the next tile, it is built and `getPlayer():getModData().ZeD_BuildCounts` (or where CC.incrementCraftCount keeps it) does not move.
- Fix: give the cursor its own walk that keeps the queue, and clear once before the transfers so the game's clearing still happens:
  ```lua
  buildEntity.walkTo = function(self, x, y, z)
      local sq = getCell():getGridSquare(x, y, z)
      local ex = self:getOccupiedTiles(sq)
      if luautils.stringEnds(self.objectInfo:getScript():getName(), "Stairs") then
          sq = self.north and getCell():getGridSquare(x + 2, y, z) or getCell():getGridSquare(x, y + 2, z)
          return luautils.walkAdj(playerObj, sq, true, ex)
      end
      if self.isWallLike then return luautils.walkAdjWall(playerObj, sq, self.north, true) end
      return luautils.walkAdjSquares(playerObj, ex, true, true)
  end
  ```
  In the tryBuild override, first line: `if self.isWallLike or luautils.stringEnds(self.objectInfo:getScript():getName(), "Stairs") then ISTimedActionQueue.clear(playerObj) end`. Replace the counted loop with a scan of the whole queue: `for i = 1, #after do if after[i].Type == "ISBuildAction" then built = true; CC.countOnDone(...) end end` (countOnDone already skips one it has marked).

### c04-B2 The chosen base is kept as a place in a list that is sorted again every second
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/CookingTab.lua:308-313 (curBase reads list[s.baseIdx]), :296-302 (scan sorts each dish's bases: carried first, ready first, then name), :1463 (the pick stores a number), :810 (Make takes curBase).
- Case: nothing found that ties the number to the item: scan() (267-306) never touches s.baseIdx, and 311 only puts it back to 1 when it is past the end. Traced: Stew, a Bucket of water and a Cooking Pot of water both on the counter, nothing carried. The list is Bucket (1), Cooking Pot (2) by name. The player picks the Cooking Pot in "In:" (s.baseIdx = 2), then picks that pot up. At the next scan (1 s) the pot is carried and sorts first; s.baseIdx is still 2, so the box now reads the Bucket and Make cooks in the bucket. The same shift happens when a third base that sorts earlier comes into reach as the player steps, or one before the pick leaves reach. The plan is kept, so only the box's words show the change. It needs a pick other than the first base, which is why B and not A.
- Game check: one run. Spawn a Base.Bucket and a Base.Pot, both with water, on the floor; open the Cooking tab on Stew; pick the second base in "In:"; note `win._cook.bases[win._cook.dish][win._cook.baseIdx].item`; pick that item up; wait 1 s and read the same expression: another item, and the box's words have changed.
- Fix: keep the item beside the number. At 1463 and at the end of loadSaved: `local l = s.bases and s.bases[s.dish]; s.baseItem = l and l[s.baseIdx] and l[s.baseIdx].item or nil`; at 1469 and 1519 `s.baseItem = nil`. At the end of scan(), before line 305: `local l = s.dish and bases[s.dish]; if l and s.baseItem then local at = nil; for i, o in ipairs(l) do if o.item == s.baseItem then at = i; break end end; s.baseIdx = at or 1; if not at then s.baseItem = nil end end`.

### c05-B1 Recipe card: controller Down and Up skip card rows that are out of view (the known fault, confirmed and widened)
  CONFIRMED  grade B  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5725-5740 (CC.cardStopsInView), 4453-4463 (CC.cardFollow), 4152-4154
  (_cardGeo stamped by the draw); 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:5716-5719 and 5765-5787 (build every frame,
  put in only when _tabSnapDirty or the scroll key says so), 5769 (the key's card part is cardScroll.scrollPos);
  the same key at 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7047 (the Journal's recipe card). main has no
  cardStopsInView and no cardFollow (only the wheel moves its card), so the fault is 1.2's alone.
- Which of the three causes are real: all three, and 1 and 2 must both be fixed. Sim, Down from the icon and Up from Craft
  over a card with 0 to 40 ingredient rows and the four Zone Crafting rows, scale 1, 1.5 and 2.25:
  - as shipped: 15 of 15 fail. "req slot1 .. slot6 Craft" and, on a short card, "req out head Craft".
  - cause 1 fixed alone (fresh stops after a scroll): 15 of 15 fail. Down "head enable drop says Craft" (Output location
    skipped), Up from Craft "head out .." (Show status, Drop, Output location, Enable skipped).
  - cause 2 fixed alone: 15 of 15 fail (the stale set still sends the next Down to Craft).
  - both fixed (the code below): 16 of 16 pass, and 756 of 756 in a sweep over 6 scales, 7 view heights, 3 label widths
    and 0 to 40 rows.
- Cause 1, the stale set: real, and it is the Dec 17 report to the letter. Nothing stops it. The order in a frame is fixed:
  content is added before drawer (ZeD_WorldWindow.lua:4612, 4678), so the refresh (content's prerender, or the drawer's
  own call at 5034 before it draws) always reads the zones and _cardGeo of the draw before. Case, view y 100 to 300, rows
  24 high: the focus is on the Zone Crafting head at the view's foot, Enable, Output location, Drop and Show status are
  below and stand at y 299, h 1. Down takes Enable (first in the list among equals). Its wrapped onFocus runs
  CC.cardFollow with the real box (y 300, h 24) and sets scrollPos at once. Next frame's refresh: the key's
  cardScroll.scrollPos part has changed, so the stops are put in, but they were built from the zones drawn before the
  scroll, where Enable is still below the view: Enable, Output location, Drop and Show status all at y 299, h 1. Then the
  tab draws with the new scroll. The frame after, the stops built are right, but the key is the same and the last stop
  (Craft, in the band) has not moved, so _tabSnapDirty is false and they are thrown away; the card's stops are new
  tables at every build (the recipe rows are kept tables updated in place, CraftingCore.lua:5357-5360, which is why the
  list does not show it), so the set in the ring never mends. Down from Enable: the three rows have the same center,
  SpatialNav gives nil (Input/SpatialNav.lua:43, along <= 0.5), Craft is the only stop that way. Checked that nothing
  re-keys it meanwhile: CraftingTab.focusKey and CO.key do not change, _sections is rebuilt only on a changed answer
  (CC.logicScan returns changed, not a timer). It holds until the mouse moves, a section folds or the list re-filters.
- Cause 2, picked by column: real. With fresh stops, Enable in view at the foot (x = left, full width), the three below
  at y 299: all gap 0 and lined up; Drop and Show status have cost 0 (same center as Enable), Output location (the box
  at the right, ZeD_CraftOptions.lua:129) has cross 64 px * 0.05 = 3.2, so Drop wins and Output location is skipped.
  Up: two heads above the view (Inputs, Outputs) tie and the first in the list wins, the far one.
- Cause 3, a stop cut by the edge: real, wider than the reader put it. A focused cut stop needs cause 1's stale set (the
  landed stop keeps its box from before the scroll) or a mouse wheel turn. But a cut stop as a target needs neither: at
  scroll 0 the row cut by the view's foot keeps its real box, which reaches down past Craft's top, so Up from Craft takes
  it (gap 0) and skips every row under it (sim, fresh stops: Up from Craft lands on Output location, never Drop or Show
  status). Craft is where the card jump puts the focus, so Up from Craft is the usual way in.
- The reader's change: (c) is right. (a) as written (the i-th at bottom - 1 + i) fails Up from Craft in the sim, 15 of 15
  (it lands on the cut row, and with more than 5 px of stops below on the 5th, the band's top being bottom + px(5)).
  (b) is not needed. (d) yes: the sim in the repo passes because it builds the stops once and never installs them.
- Game check: one run, no mod needed (Zone Crafting shows it best). Controller, Craft tab, a recipe whose card is taller
  than its view (a short window, or one with Zone Crafting's rows). From the Inputs head press Down and read
  ZeD.Input.Focus.getFocusedElement(win).id after each press. Wanted: every slot row, Outputs, the mod's head, Enable,
  Output location, Drop, Show status, then craft:actBuild; then Up the same list backwards. Now: the Down after the
  first landing on a stop that was out of view goes to craft:actBuild.
- Fix (three places, all small):
  1. CraftingCore.lua renderCraftCard, the line `cg.y, cg.h, cg.total = y, availH, totalH - actionH`: add
     `cg.x, cg.w, cg.off = x, contentW, scrollOff`.
  2. ZeD_WorldWindow.lua:5769 and ZeD_CharacterWindow.lua:7047: in place of
     `tostring(stk.cardScroll and stk.cardScroll.scrollPos or 0)` write
     `tostring(stk._cardGeo and stk._cardGeo.off) .. ":" .. tostring(stk._cardGeo and stk._cardGeo.total)`.
     Stamped by the draw that made the zones (as _bandSel and _bandSingle already are, for the same reason), so the key
     changes on the frame whose build reads the scrolled zones. total covers a fold that moves the rows with no scroll.
  3. CC.cardStopsInView, the body after `local top, bottom = cg.y, cg.y + cg.h`:
     ```lua
     local above, below = {}, {}
     for _, e in ipairs(elements) do
         -- not wholly in view: out of it, or cut by an edge
         if CARD_STOPS[e.craftKind] and type(e.y) == "number" and (e.y < top or e.y + (e.h or 0) > bottom) then
             local list = (e.y < top) and above or below
             list[#list + 1] = e
         end
     end
     -- each group in the card's order, one column, inside a 2 px line just outside the edge: the gap alone
     -- decides, the nearest row is the first taken from the view, the far one the first taken from outside
     local function stand(list, y0)
         for i, e in ipairs(list) do
             local real = { x = e.x, y = e.y, w = e.w, h = e.h }
             local onFocus = e.onFocus
             if onFocus then e.onFocus = function(w, _) return onFocus(w, real) end end
             e.x, e.w = cg.x or e.x, cg.w or e.w
             e.y, e.h = y0 + (i - 1) / #list, 1
         end
     end
     stand(above, top - 2)
     stand(below, bottom)
     ```
     ZeDUI/tools/qa/craft_card_stops_sim.lua has to follow (its second check expects three stops at y 299), and should
     walk the card through the install rule as the sim named above does. One thing left as it is today: a focused stop
     the mouse wheel has moved out of view sends its first Down to Craft; Up from there comes back and scrolls to it.

### c05-B3 Half card (stacked view): the mouse wheel scrolls the hidden list, never the recipe card
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:5161-5168 (CC.onMouseWheel), the stacked view at 4660-4663; callers
  pass panelX 0 (CraftingTab.lua:720, BuildingTab.lua:844). The Craft tab is the half card (220u) wherever the window
  is held in (ZeD_WorldWindow.lua:2357-2361, tabCardW). main: CraftingCore.lua:4870-4879, 4393-4394.
- Case: half card, a recipe open. The card takes the whole 220u, the list is not drawn. midX = px(240), every x on the
  card is below it, so each turn of the wheel goes to state.scroll (the list that is not on screen). Nothing stops it.
- Game check: one run at a size where the Craft tab is the half card (1280x720, UI scale 2.0, the inventory open). Open
  a recipe whose card is taller than its view, turn the wheel over it: the card stays; press Back: the list has moved.
- Fix: in CC.render after `if stacked then ... end` add `state._stacked = stacked`; in CC.onMouseWheel:
  `if state.splitFrac > 0 and ((state._stacked and not state.altSlotName) or (not state._stacked and x >= midX)) then`
  for the card's branch.

### c05-B4 Half card (stacked view): choosing an alternative opens a list that is never drawn
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/CraftingCore.lua:4662-4674 (the only call of CC.renderAltList, under `if listW > 0`),
  5050-5057 (a press on a slot enters the alternatives). main: 4393-4402.
- Case: half card, a recipe with a slot that has alternatives, press the slot. state.altSlotName is set, the
  alternatives strip (Back, the slot's name, owned only) is drawn over the card and the search filters them, but
  listW is 0 so the list itself is never drawn. The alternatives cannot be chosen on the half card. The strip's Back
  leaves, so it is not stuck.
- Game check: one run, the same size as B3. Open a recipe with a slot of several item types, press the slot.
- Fix: one line after `if stacked then listW, cardW = 0, w end`:
  `if stacked and state.altSlotName then listW, cardW = w, 0 end` (the list takes the card's place; the strip's Back
  returns to the card). With B3's fix as written the wheel then scrolls the alternatives.

### c06-B1 A thing worn at a body location ZeD does not list is missing from the equipment pages (the inventory list still shows it)
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/EquipmentTab.lua:802-803 (gatherData, `local mapping = LOCATION_TO_SLOT[locStr]` / `if mapping then`, no else); 42/media/lua/client/ZeD/EquipDoll.lua:315-320 (D.gather, `if id then table.insert(...) end`, no else). main: EquipmentTab.lua:795-796, EquipDoll.lua:319-320.
- Case: nothing stops it. Both tables are file locals; no other file adds to them (grep over v12/42: only TabFind reads D.SLOTS and D.SMALL). A worn item at a location not in the tables (WornItem.getLocation() gives an ItemBodyLocation, tostring "mod:name", cut to "name") gets no row, no doll box and no card, in both views and at every width.
- One part of the reader's text is wrong and lowers the reach: the main inventory list does not hide worn things by default. Settings.lua:326-336: `wornInList` defaults to "a group at the top of the list" (`wornInList()` is true unless the second choice is picked), so InventoryRenderer.lua:2718-2728 keeps the worn item in the list's worn group. With the default the thing is still listed in the inventory and can be taken off there; it is only missing from the Equip tab (list, doll, Find, the "fits" pick lists). Only a player who chose "only on the Equipment tab" has it in no ZeD list at all. Still B: the tab that shows what is worn leaves a worn thing out.
- Game check: one run, no mod needed, because vanilla's LEGS5 is a real location that neither table lists (BodyLocations.lua:62, "Unused"). In the debug console: `local p = getPlayer(); local it = p:getInventory():AddItem("Base.Hat_BaseballCap"); p:setWornItem(ItemBodyLocation.LEGS5, it)` (WornItems.setItem does not check the item's own location). Open the Equip tab: the cap is worn (it shows in the inventory list's worn group) but has no row in the List view and no box in the Doll view. Set Worn things to "Equipment tab only" and it is in no ZeD list.
- Fix: as the reader says. List: after `if mapping then ... end` add an else for `not item:isHidden()` that files the item as one more layer row of the torso group's last slot (type "OTH#n"). Doll: `local id = (bands and LOC_TO_BIG[ls] or LOC_FOLD[ls]) or ((not item:isHidden()) and "torso" or nil)`. The isHidden test matters (SPNCC and others wear hidden helper items).

### c06-B2 A double-click on a hand's row unhooks a belt weapon from its belt slot and leaves it in the hand
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/EquipmentTab.lua:374-384 (takeOff), called from :1699 (dragRelease, any slot zone, the hands included) and :397 (beltRowClick). main: the same lines (374-383).
- Case: the player draws a weapon from a belt slot (the slot's key, the usual way a weapon gets in the hand). The item keeps `getAttachedSlot() > -1` while held (game ISHotbar.lua:597 `self:isInHotbar(primary)`; ZeD_Belt.lua shows the row as In hand). A double-click on the Main hand row or the doll's Main box reaches takeOff, whose first test is the attached slot, so it calls `ZeD.Belt.detach` = `hb:removeItem(item, true)` (ZeD_Belt.lua:852-854). The game queues ISDetachItemHotbar, whose perform (game ISDetachItemHotbar.lua:30-35) only clears the slot (`removeAttachedItem`, `setAttachedSlot(-1)`); nothing unequips. Result: the weapon is still in the hand and its belt slot is empty. The same double-click on a weapon never on the belt empties the hand (`unequipItem`). The game's own unequip would have put it back on the belt (ISUnequipAction, `fromHotbar`). Nothing guards it: no hand test anywhere in takeOff or its two callers.
- Graded B, not C: belt weapons are the common case for the hand rows, so the double-click "takes it off" (comment at :1693) plainly does the wrong thing for most held weapons.
- Game check: one run. Give a belt and a weapon, attach the weapon to a belt slot, press the slot's key to draw it. Open the Equip tab, double-click the Main hand row (inside 300 ms). Look for: the weapon still in the Main hand row, the belt row now reads Empty. `ZeD.EquipmentTab.lastTakeOff` holds the item.
- Fix: smallest, leaves the belt row's own double-click as it is: in dragRelease pass the hand, `ZeD.EquipmentTab.takeOff(win, zone.item, (ZeD.EquipmentTab.handOf(zone.type)))`; in takeOff `function ZeD.EquipmentTab.takeOff(win, item, fromHand)` and `if not fromHand and (attached slot > -1) and ZeD.Belt ... detach ... elseif unequipItem`.

### c08-B1 A drag flicked off an add-on's grid and let go within a quarter second is treated as a drop on that grid
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/GridLayout.lua:797 (mouseOver returns on `not GV.mouseIn` with no clear), :803 (the only clear: off the grid inside the same column and the same L), :823-825 (overFresh, FRESH_MS 250 at :692), :842-857 (takeDrop asks overFresh only). Callers: InventoryRenderer.lua:4731 (handleDrop, before the column / curtain / other window / floor lookup; main :4433), ZeD_WorldWindow.lua:6337 (main :6291). GV.mouseIn is mouseInCol (InventoryRenderer.lua:3621, :4022): false as soon as the pointer is outside this column.
- Case: a provider is registered (Multi-Slot). Drag a thing from a grid bag; the last frame over its grid stamps O.at = now, O.ok = true, O.inv = the bag. The pointer crosses into the list column beside it (no flat provider grid there, so nothing stamps or clears) or out of the window, and the button is let go 120 ms later. ZeD_CharacterWindow.lua:7722 / :7845 call handleDrop, which calls takeDrop: overFresh() is true (120 < 250), provider.drop(items, bag ctx, old x, old y, bag) runs, and `srcInv == L.ctx.inv` returns true, so handleDrop returns before it looks at where the pointer is. The thing stays in the bag. With a red ghost last (O.ok false) the drop is swallowed and the reason shows. From another container, drop is called for a container the things do not go to, then ZeD moves them to the real target. Nothing found that stops it: no pointer test in takeDrop, no clear on leaving the column, the release paths call handleDrop wherever the pointer is. Only with a provider on; nothing is lost, the move just does not happen.
- Game check: one run, no add-on needed: `ZeD.GridLayout.register("qa", { layout = function(ctx) return { flat = true } end, canPlace = function() return true end, drop = function(items, ctx, x, y) print("QA drop", x, y) end })`, put a bag in grid view, drag a thing off its grid across the column edge and let go at once. "QA drop" prints and the thing stays put; the same drag held half a second moves it. (Or print `getTimestampMs() - ZeD.GridLayout._over.at` while dragging: it keeps counting from the last frame on the grid instead of being cleared.)
- Fix: in mouseOver, `if not GV.mouseIn then if O.panel == panel and O.inv == L.ctx.inv then O.at = 0 end return end`, and use the same `O.inv == L.ctx.inv` test in the off-grid clear at :803 (O.L == L misses when the layout was remade between the two frames). The reader's fix holds: draw runs once per column with the same panel, so comparing the container keeps a fresh stamp from the column the pointer moved to.

### c08-B2 Identity card: Body hair reads "None" for every character, chest hair or not
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/IdentityTab.lua:270-278 (getBodyHairName), read at :491, shown at :537 (small.body), :946, :1350. main: IdentityTab.lua:270-278, :456.
- Case: game Lua CharacterCreationMain.lua:1953 `setBodyHairIndex(selected and 0 or -1)`, :1798 ticks the box on `== 0`. javap of zombie.core.skinnedmodel.visual.HumanVisual (42.23): the field starts at -1 (iconst_m1, putfield bodyHair), the skin texture picks the hairy one on `bodyHair >= 0` (getfield bodyHair, iflt to the plain string), load reads one byte. A scan of the jar finds setBodyHairIndex only in HumanVisual and FakeClientManager, so the game only ever holds -1 or 0. A man made with Chest hair ticked has index 0; :272 `idx <= 0` answers "None". Nothing stops it.
- Game check: one run: `getPlayer():getHumanVisual():setBodyHairIndex(0)` (or make a man with Chest hair ticked), open the Identity tab: Body hair reads None while the model shows chest hair.
- Fix: `if not idx or idx < 0 then return getText("IGUI_None") end` then one word for 0 and up (the game's `getText("UI_Yes")` exists in UI.json; or a ZeD key). The 1 to 4 words can only show if another mod sets a higher index.

### c09-B1 Side-by-side columns: a click on a sort heading of the rightmost column is undone on the next frame
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/InventoryRenderer.lua:4330-4339 (the save-back at the top of
  renderMultiColumnContent; main 4048-4055). The click: ZeD_CharacterWindow.lua:7521-7532, ZeD_WorldWindow.lua:6453-6463.
- Case: Character window, a bag open beside the main inventory (two columns, main is the last). Click Weight over
  the main column: getColumnAtX returns the last column, the click writes `hdrCs.sortCol = "wt"` and scrolls to 0.
  Next frame, line 4337 runs first: `lastCs.sortCol = self._sortCol`, and the panel's `_sortCol` is still "name"
  (bound from that same column at 4457 the frame before). The column draws by Name again. I looked for anything
  that copies the column's sort to the panel in between and found none: the only writers of `_sortCol` are the
  windows' setup (6793 / 4637), the click's no-column branch (7534-7538), the pad's L3 without a column (573) and
  the bind itself. The reader's note about the pad holds: the last column's pad rows belong to the main zone and
  carry no colIdx (ZeD_CharacterWindow.lua:2107-2110), so L3 writes the panel's field and survives; that is the
  one use the save-back still serves. Every other column sorts by click because only the last one is saved back.
- Game check: one run. Wear a bag, open it beside the main inventory, click Weight (or Category) over the right
  column: the list jumps to the top, the order and the heading mark stay. The same click over the left column
  sorts. By Lua: `local c = ZeD_CharacterWindow.getWindow(0)._mainContent; local cs = c._colStates[#c._colStates];
  cs.sortCol = "wt"`, then a frame later `cs.sortCol` reads "name" again.
- Fix: in the save-back replace 4337-4338 with
  `if self._sortCol ~= self._mcSortCol or self._sortAsc ~= self._mcSortAsc then lastCs.sortCol, lastCs.sortAsc = self._sortCol, self._sortAsc end`
  and after each column's renderItemList (the N <= 1 path and the loop) set
  `self._mcSortCol, self._mcSortAsc = self._sortCol, self._sortAsc`. The pad's L3 on the last column keeps working.

### c09-B4 The picked line counts a closed stack as one thing when the pick is not in the last column
  CONFIRMED  grade B  lines: both
- Where: InventoryPicked.lua:78-95 (gather), :54-72 (addList); same file on main.
- Case: the windows call the line right after the columns draw (ZeD_CharacterWindow.lua:6913-6917), so the panel
  is bound to the last column: its `_stacks`, `_expandedStacks` and `_inventory` are the last column's. Click a
  closed stack of six apples in the bag column: by B3 the last column's table is now the bag's table B, so
  `own` is B and is expanded with main's stacks; `stacks[apple]` is nil and the row counts once (67-68). The bag
  column's turn in the loop is skipped by `seen[sel]` (88). The line reads "1 of N picked" with one apple's weight;
  the same stack clicked in main reads 6 and the stack's weight. The pad reaches it too: a column row's onFocus
  with the card open writes the row into `cnt._selectedItems`, the last column's table
  (ZeD_CharacterWindow.lua:2166-2171). The count and the weight shown before a move are what the line is for, so B.
- Game check: one run. Bag beside main, a closed stack of six in the bag, click it: the help line says 1 picked and
  one's weight. Move the stack to main and click it there: 6 and the full weight.
- Fix: in gather walk the columns first, each with its own stacks, and the panel's own table last (it is skipped
  when a column already had it); in addList, when `stacks[it]` is nil, try the other shown columns' `stacks`
  before counting the row as one (the pad's case).

### c10-B1 A lighter, battery or thread card never shows how much is left (getUsedDelta is not on drainables in 42.23)
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ItemFactsPanel.lua:620-636 (M.UsesFacts, the read at :623); same getter at 42/media/lua/client/ZeD/ItemCardOrganism.lua:739 (liveProbe). main: ItemFactsPanel.lua:550, ItemCardOrganism.lua:731.
- Case: javap shows DrainableComboItem and InventoryItem have getCurrentUsesFloat, getUseDelta and setUsedDelta but no getUsedDelta (only Clothing has it). safeGet (Atoms.lua:18) does `local fn = item[m]; if not fn then return nil end`, so UsesFacts returns nil at :624 for every plain drainable. A lighter is not a fluid, book, food, weapon, garment or bag, so no earlier factory takes it; topStatsForItem (ItemCardOrganism.lua:592) gives Kind and Weight only. Result: no "Remaining" row anywhere on the card. In liveProbe the nil only means the model no longer rebuilds on a drain (it still rebuilds every 250 ms). ItemMeter.lua:59 reads getCurrentUsesFloat first, which is why the list bar is right.
- Game check: spawn Base.Lighter (or Base.Battery, Base.Thread), click its row, read the card: Kind and Weight, no Remaining row. After the fix: "Remaining 100%".
- Fix: ItemFactsPanel.lua:623 `local used = safeGet(item, "getCurrentUsesFloat") or safeGet(item, "getUsedDelta")`; the same getter at ItemCardOrganism.lua:739.

### c10-B2 Wash on a garment that is in a bag, a crate or on the floor walks to the water and then does nothing
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ItemCard.lua:561-568 (VERB_DISPATCH.wash); offered at ItemCardOrganism.lua:563-565 with no look at where the garment is. main: ItemCard.lua:562-569.
- Case: dirty shirt in the backpack, sink one tile away. workOutAbility "wash" (ItemCard.lua:631) only asks waterInReach, so Wash is live. The press calls vanilla onWashClothing (ISWorldObjectContextMenu.lua:1781), which walks and queues ISWashClothing with no transfer. ISWashClothing:isValid (ISWashClothing.lua:10) returns false when `not isClient() and self.item:getContainer() ~= self.character:getInventory()`. The character walks to the sink and the wash is dropped, with no word. Worn garments are fine (their container is the main inventory). A multiplayer client passes this client check; what the server then does was not traced.
- Game check: single player. Put a shirt in a worn backpack, `item:setDirtyness(60)`, stand by a sink with water, open the shirt's card, press Wash. Look for: walks to the sink, no wash bar, shirt still dirty.
- Fix: in VERB_DISPATCH.wash before onWashClothing: `ISInventoryPaneContextMenu.transferIfNeeded(player, card.item)` (vanilla, ISInventoryPaneContextMenu.lua:1914).

### c10-B5 The recipe preview's fact rows come from the old card: English only, hunger and thirst off by one, unhappiness shown as "Boredom"
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ItemCard.lua:164-325 (formatWeapon .. ZeD.itemFacts), used only by 42/media/lua/client/ZeD/ObjectCardPreview.lua:243 and drawn at :437 through UI.pairWide with `tostring(f.label)`. The block is the same text on main.
- Case: (1) labels and several values are bare English literals ("Damage", "Hunger", "Bite def.", "Better hot", "Cooked") and go to the screen untranslated (:437); the changes list at :283 reuses them. (2) `math.floor(h*100)` (:230, :231, :262, :263, :273, :276): a food with HungerChange -15 holds -0.15f, which reaches Lua as -0.15000000596; times 100 floors to -16. -10 shows -11, -5 shows -6, -20 shows -21; -25 and -50 are exact. (3) :232 `safeGet(item,"getUnhappyChange") or safeGet(item,"getBoredomChange")`: both getters exist on Food (javap) and 0 is true in Lua, so the row named "Boredom" always shows unhappiness and boredom never shows; :264 shows the fluid's unhappiness under "Boredom" too. The live item card does not use these functions.
- Game check: Craft tab, pick a recipe that makes a food with HungerChange -15 or -10 (or run `ZeD.itemFacts(instanceItem("Base.Apple"))` and read the Hunger value against the item's -15). In a second language the labels stay English.
- Fix: smallest: add 0.5 inside the six floors (`math.floor(h*100+0.5)`), read getUnhappyChange and getBoredomChange as two rows, and pass the labels through ZeD.tr keys. Cleaner: build the preview rows from ZeD.ItemFactsPanel.factsFor(item, pn) and delete formatWeapon .. getBarsForItem.

### c11-B1 Journal > Recipes: the "can make" answer is wiped twice a second, and the first 15 rows sort out of place
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/JournalTab.lua:838-840 (the 500 ms gate), :882-897 (status written with no carry),
  :1627-1629 (the scan, every 5 s); CraftingCore.lua:59-70 (CC.due: true on the first call), :598-631 (the scan, 15
  rows), :3108-3112 ("unlocked" draws as "miss"), :1722-1726 with :83 (the craftable sort's ranks), :2123 (filterDirty
  starts true), :1557-1563 (the Journal's Sort list offers Craftable, and it is the default).
- Case: character knows a recipe and carries everything for it. Frame 1: gatherRecipeData writes "unlocked" on its
  row; the scan (due at once) writes "craftable" or "missing" on rows 1 to 15; CC.render sorts (filterDirty true). At
  most 500 ms later gatherRecipeData runs again and line 897 sets every known row back to "unlocked", which the row
  draws as the gold "miss" dot. The scan returns to those 15 rows only after a whole round (rows / 15 x 5 s), so a
  craftable recipe is green for under half a second per round and gold the rest of the time. On the first sort, the
  known rows among the first 15 that lack an ingredient hold "missing" (rank 2) while every other known row holds
  "unlocked" (rank 1), so they sort under all other known recipes and stay there until the next filter change.
  Nothing stops it: the Journal's rows never carry fromLogic, nothing in the Journal path calls CC.refreshRow, and
  only the open card's row is rewritten each frame (gatherDetail, CraftingCore.lua:1919-1920). The same code is on
  main (gatherRecipeData is line for line the same; the scan call is main JournalTab.lua:1621, the dot main
  CraftingCore.lua:2879).
- Game check: one run. Give the character the things for a recipe it knows, open Character > Journal > Recipes and
  wait 2 s. In Lua: count the rows of the window's `_jrecipeRecipes` whose status is "craftable" or "missing": 0 on
  most frames, at most 15 for half a second after each scan. On screen: that recipe's dot is gold here and green on
  the Craft tab.
- Fix: in gatherRecipeData keep the scan's answer: before `rd.status = status`, add
  `if status == "unlocked" and rd.entry == entry and (rd.status == "craftable" or rd.status == "missing") then status = rd.status end`
  (place it before `rd.entry = entry`). The first-sort slip then goes too once the scan has been round; or drop the
  scan call at :1627-1629 if the book is only meant to say known or not.

### c12-B1 Side list rows that are scrolled out of sight still take clicks, over the toolbar and the band
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/MapsTabExt.lua:552-571 (drawSection draws every row, no test against the list's rect),
  :486 and :532 (drawRow: the row's zone at y = cy + oy, always added), :789-804 (E.onClick: first zone hit wins, returns
  true), asked first at 42/media/lua/client/ZeD/MapsTab.lua:2109, before the unfold button (2111), the style zones and
  Light map (2120), the fold arrow (2135), the tools (2144) and the inks (2155). Main: MapsTabExt.lua:560, MapsTab.lua:2071.
- Case: drawer, Players On Map on, 12 others on the server (POM.lua:154-169: one 34u row each, activate = centerOn).
  The list is drawn on the map at y = 0, h = the map's height, zones shifted by oy = mp:getY() (MapsTabExt.lua:780). About
  8 rows fit; row 9 starts at cy = the map's height, so its zone starts at the band's top and covers the band's right
  min(236u, 60 percent of the map). The band's own extension buttons are earlier in the zone list and win; the Light map
  switch and the Survey / Color / Paper choice are only tested after Ext.onClick. A click on Light map lands in row 9's
  zone: the map centers on that player, the click sound plays, the switch does not move. Scrolled down by 40u or more the
  rows above do the same to the toolbar's right part (inks, unfold). With Share Annotations a row's act is onCheck (a note
  set shown or hidden) and the ":x" zone opens the delete question for a row not on screen. Docked in the unfolded map
  the same (MapsTab.lua:2019, zones in the panel's own coordinates). Nothing stops it: the stencil at :649 only clips
  drawing, and neither _mapBlocked nor the style list guard applies.
- One part of the finding is wrong: hidden rows do not set the help line or the delete hint. A.mouseIn answers false
  when the pointer is outside the clip in force (Atoms.lua:201-206), and the list's clip is tracked
  (ZeD_Surface.lua:100-104 wraps ISUIElement.setStencilRect, which drawSide calls at MapsTabExt.lua:649).
- Game check: one run, no mod needed. In the Lua console:
  `ZeD.MapsTab.addExtension("qa_side", { side = function(w) local rows = {} for i = 1, 30 do rows[i] = { key = "r" .. i, title = "Row " .. i, activate = function() print("qa row " .. i) end } end return { key = "qa", title = "QA", rows = rows } end })`
  Open World > Maps in the drawer (the list button on). Click the Light map switch in the band: "qa row N" prints and
  the switch stays. Wheel the list down, click the unfold button: a row prints and the map does not unfold.
- Fix: keep the zones (the controller's stops are built from them, see B2) and test the list's rect in E.onClick:
  `if inRect(z, x, y) and not (z.row and not inRect(win._mapSideZone, x, y)) then`. The ":x" zones carry row too, so they
  are covered. Do not drop the zones of rows out of sight unless B2's scroll is driven from the rows and not the zones.

### c14-B1 The mouse wheel on the older scroll bars moves 5% of the list per notch, whatever its length
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/Molecules.lua:1290-1292 (ZeD_ScrollbarState:handleMouseWheel); main Molecules.lua:1287-1289.
  17 callers hand the wheel straight to it (the reader named 7): CraftingCore.lua:5163/5165/5167, ForagingTab.lua:1407,
  ItemCard.lua:1809, ObjectCards.lua:1848, RadioTab.lua:1099, StationAppliance.lua:1367, StationGeneral.lua:370,
  StationMachine.lua:546, ZeD_CharacterWindow.lua:5946/7933/7938, ZeD_CommunityCards.lua:891, ZeD_TicketCards.lua:499,
  TestInventory.lua:456.
- Case: Crafting tab, the recipe list. CC.onMouseWheel (CraftingCore.lua:5133, live: CraftingTab.lua:720,
  BuildingTab.lua:844, JournalTab.lua:1655) ends in `state.scroll:handleMouseWheel(del)`. The list's offset is
  `scrollPos * (totalH - h)` (CraftingCore.lua:3024), so one notch is 0.05 x (totalH - h). The 395-row list the code's
  own comment names (Molecules.lua:1211), 24 units a row, 15 rows in view: 0.05 x 380 rows = 19 rows a notch, 4 rows
  never shown. A list 40 px over its view: 2 px a notch, 20 notches to reach its end. Nothing clamps or rescales it:
  setScrollPos only clamps to 0..1. The arrows were fixed for exactly this (lineStep, 1215-1219); the wheel was not.
- Game check: one run. Crafting tab, category All, no search. Note the top row, turn the wheel one notch, count the
  rows moved against the rows in view. Or in Lua on the crafting state: `local s = state.scroll; local a = s.scrollPos;
  s:handleMouseWheel(1); print((s.scrollPos - a) * (state._sectionsTotalH - s.height) / ZeD.T.px(24))` prints rows per notch.
- Fix: `function ZeD_ScrollbarState:handleMouseWheel(del) self:setScrollPos(self.scrollPos + del * 3 * self:lineStep()) end`
  (lineStep already answers 0.05 when the range is unknown). Three rows a notch, as the px lists do.

### c18-B2 A radio name with a period in it loses everything before the period
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/RadioTab.lua:417-421 (_radioName), read by tabItems 476, 482, 488 (the strip's label and the help line); main the same lines.
- Case: the reader rated this low and did not know of a game name with a period. There are three, all in the base game. A set's device name is its item's translated name: Item.InstanceItem calls `DeviceData.setDeviceName(this.displayName)` and displayName is `Translator.getItemNameFromFullType(fullType)`; that call hands back the bare full type ("Module.Type") only for an item with no name, which is what the cut was written for. ItemName.json: "Base.WalkieTalkie3": "Premium Tech. Walkie Talkie", "Base.ManPackRadio": "US ARMY COMM. Manpack Radio", "Base.HamRadio2": "US ARMY COMM. Ham Radio". By hand: `("Premium Tech. Walkie Talkie"):match("^[^%.]+%.(.+)$")` is " Walkie Talkie" (with the space in front), and the two army sets give " Manpack Radio" and " Ham Radio". Nothing guards it: _safeGet is a plain call, there is no test for a space or a module id. So the tab reads "Walkie Talkie" for the Premium Tech. walkie and "Ham Radio" for the army ham set, on the strip and in the help line, with the maker gone, and the label starts with a space. With an army ham set beside a makeshift one the two tabs read "Ham Radio" and "Makeshift Ham Radio". Vanilla's own radio window shows the whole name (ISRadioWindow.lua:230).
- Game check: one run. `local p = getPlayer(); local it = p:getInventory():AddItem("Base.WalkieTalkie3"); p:setPrimaryHandItem(it); print(it:getDeviceData():getDeviceName())` prints "Premium Tech. Walkie Talkie". Open the Character window's Radio tab: the radio's tab on the strip reads "Walkie Talkie". The same with "Base.HamRadio2" or "Base.ManPackRadio" placed in reach, in the World window.
- Fix: cut only a bare full type, which never holds a space: replace line 420 with
  `if not n:find(" ", 1, true) then return n:match("^[^%.]+%.(.+)$") or n end` then `return n`.

### c19-B1 A click on the station header presses buttons that are scrolled out of view under it
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/StationGeneral.lua:355-365 (SG.onClick) with 263-271 and 292 (zones stamped at their scrolled place); 42/media/lua/client/ZeD/StationMachine.lua:531-541 (SM.onClick); 42/media/lua/client/ZeD/StationAppliance.lua:1340-1356 (SA.onClick); the header test is Stations.lua:923-936.
- Case: a general station or a drying rack whose list is taller than the tab, scrolled down by 40 px or more. The Take button of a row scrolled out now has its y above viewY, inside the station band (Stations.lua:725-757, drawn between the select row and the list). The player clicks the state word at the right end of the band. CraftingTab.onClick (CraftingTab.lua:692-696) hands the raw x, y to SG.onClick; ST.viewHeaderClick returns false (the click is not on the select); the loop at 358 finds the hidden gTake zone under the pointer and runs SG.take: the walk and one ISItemSlotRemoveAction per item are queued. Nothing tests the click against viewY or viewY + viewH, and the stencil only clips the drawing. Same in SM (mInRemove, mOutTake, mAdd, mStart). On ovens and microwaves the gap is only a few pixels: they have no band (Stations.lua:729) and the select fills the header row, so SA is touched in name only. Graded B, not A: the action is a plain take, add, start or stop that the player can undo, but it is an action the player did not ask for.
- Game check: one run. Bind the Craft tab to a drying rack (or a mod's general station) with enough kinds in the bags that the list scrolls, wheel down to the end, click the state word at the right end of the band under the select. Look for the character walking to the rack and taking or adding an item. Without a click: after the scroll, any entry of the tab state's `zones` with `type ~= "stationDropdown"` and `y + h` above the list's top proves it.
- Fix: in render keep the list's rect (`state._viewY, state._viewH = viewY, viewH`), and in the three onClick loops return true before the zones when `y < state._viewY or y >= state._viewY + state._viewH` (after ST.viewHeaderClick; in SA let the popout and popin zones through first only if they are inside the view too).

### c22-B1 The pad's place on the belt is a box number, and nothing moves it when the row is laid out again
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Belt.lua:3183-3187 (_gpBox reads self._boxes[g.idx]), 1040-1087 (_layoutCached, a new self._boxes at 1072 with g.idx untouched), 1354-1359 (the ammo box goes in after the main hand, before the slots), 3348-3363 (onJoypadDown's A and X fallback). main: the same code at ZeD_Belt.lua:1029, 1345, 3066, 3216, 3225.
- Case: "Ammo on the belt" on (Settings.lua:504, off for a new player; or B.ammoMod from ModSupport/CommonSense), no watch, a pistol on slot 1, a flashlight in the off hand. Boxes are bag 1, off hand 2, main hand 3, slot 1 at 4; the pad lands on idx 4 (_firstSlotIdx). A calls B.activate(pn, 1) and the pad stays on the belt. When the gun reaches the main hand, _ammoState gives a state at once (the gun changed), L.ammo ~= ammo, _layout runs and puts { kind = "ammo" } at index 4; slot 1 is now 5. g.idx is still 4. The draw loop draws no mark for an ammo box (2709-2711). The next A reaches line 3352: b.kind is not "slot", b.which is nil, so `b.which == "p" and ... or p:getSecondaryHandItem()` picks the off hand's item and unequipItem puts the flashlight away. X opens the off hand item's menu. From slot 2 (idx 5) the index names slot 1 after the draw, so a second A draws or toggles slot 1's item, not the gun. With a watch on the right wrist the index lands on the watch and A opens the full watch. Nothing stops it: idx is written only at 3194, 3236, 3245, 3252 and 3380, and _padStep skips ammo only while stepping.
- One correction to the reader: for a two-handed gun the second A unequips the gun through ISUnequipAction, which puts a hotbar item back on its slot (game ISUnequipAction.lua:66, 100), so that one case ends as the player meant. The wrong results are the off hand item put away, another slot's item drawn, the watch opened, or a press that does nothing with no mark on screen.
- Past the end: a box that goes (another mod's, the notice, chat) can leave idx past the last box; _gpBox() is nil, A, X and Y do nothing; a direction or B still gets out.
- Game check: one run, single player, no pad needed. Ammo on the belt on, a pistol on slot 1. In Lua: `local h = ZeD.Belt._huds[0]; h._gp = { idx = h:_firstSlotIdx(), inList = false, row = 1, list = {} }; ZeD.Belt.activate(0, 1)`; after the draw finishes `print(h._gp.idx, h._boxes[h._gp.idx].kind)` prints the same index and "ammo" (it was "slot").
- Fix: in _layoutCached's dirty branch keep `local was = self._gp and self._boxes and self._boxes[self._gp.idx]` before self:_layout, and after it set g.idx to the first box where `sameBox(was, b) and was.n == b.n`; if none, clamp to #self._boxes and step off an "ammo" box. sameBox is a local declared at line 1464, below _layoutCached (1040): move it above, or the call finds nil. And change the two fallbacks (3351, 3359) from `else` to `elseif b.kind == "hand" then`.

### c23-B1 Car radio: the controller's focus mark on a key is drawn above the key, by the height of the close-box lid
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CarRadio.lua:299 (ZeD_CarRadio:prerender); the lid at :223 and :281-283;
  ZeD_Plate.lua:859 (PL.markKey); ZeD_FocusPaint.lua:276-286 (FP.mark); AtomExtensions.lua:593 (popCloseLid).
- Case: nothing stops it. The plate is drawn on a canvas whose top is `lid` (:283 `P.canvas(self, 0, lid, s)`), the
  click areas add lid (:292), the hover wash and the knob rings go through that canvas (right), but the one focus call
  passes the plate's top as 0: `PL.markKey(self, c, 0, 0, s, OWN_FOCUS)`. markKey gives FP.mark panel pixels
  (0 + c.y * s), FP.mark paints the under part there and stores the same rect for the overlay pass (:310), so the
  wash and the hand, corners or ants are all lid px too high. lid = T.closeBoxSz + T.px(3) = 16 units of the root
  scale (13 + 3), never 0. Real values, Premium plate (PhysPx.lua:434-444), root 1, dash multiple 1: MUTE is
  x 338-383, y 110-127 on the plate, so its key is at panel y 126-143, and the mark is drawn at y 110-127: one key
  height up (a key is 17 plate px, the lid 16), mostly over EJECT's rect (x 356-386, y 89-106 on the plate, panel
  y 105-122). The same ratio holds at root 2 with multiple 2. OWN_FOCUS = { focused = true } so the mark shows
  whenever the pad's cues show. Only with a controller, only on the drawn face (not Devices: Simple, which has its
  own correct path at :776-800). All other markKey callers pass the plate's own top (TwoWayFace.lua:432,
  RtvFace.lua:744, ObjectCardPower.lua:762, StationAppliance.lua:1104); the dashboard passes 0, 0 with no lid.
- Game check: one run. Controller on, Devices not Simple, sit in a car with a radio, open the car radio pop-out
  (`ZeD.CarRadio.toggle(getPlayer())`), D-pad from the volume knob to a preset or MUTE. Look: the focus mark sits
  about one key height above the key (over the slot and EJECT row); the knob's ring is in place. One screenshot.
- Fix: line 299 `PL.markKey(self, c, 0, lid, s, OWN_FOCUS)`.

### c24-B1 A scroll bar press let go outside the list leaves the bar dragging
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7827-7868 (content.onMouseUpOutside), press at 7447-7464, release at 7694-7700, move at 7785. Stable line: 7803, 7674-7678, 7761.
- Case: the list's bar sits on the list's right edge (InventoryRenderer.lua:3537) and the bag strip is the next panel to the right (6488). Press the thumb (Molecules.lua:1254 sets `dragging = true`; no `setCapture`), drift a few pixels right onto the strip and let go. The game calls `onMouseUp` only on the panel under the pointer or one holding capture, and `onMouseUpOutside` on the others (UIElement.onMouseUp, javap: the inside-or-isCapture test, else onMouseUpOutside). `content.onMouseUpOutside` handles the box, the divider and the item drag and never calls `handleMouseUp`, so `self._scroll.dragging` stays true. Back over the list, `content.onMouseMove` (7785) calls `handleMouseMove`, which scrolls whenever `dragging` is set with no button test (Molecules.lua:1281-1288): the list follows the pointer with no button held until the next click in the list. An arrow press let go outside stays drawn pressed the same way. I looked for another release and found none: no `isMouseButtonDown` test on this bar in the window or in InventoryRenderer.lua, no global mouse-up hook, ZeD_Panel has no mouse code. The World window has the same gap (ZeD_WorldWindow.lua:6704, 6755; outside this lot).
- Game check: one run. A bag with enough rows to scroll (60 different items). Press the list's thumb, slide right onto the bag strip, let go, move back over the list and up and down: the list scrolls with no button down. By Lua without the mouse: `local c = ZeD_CharacterWindow.getWindow(0)._mainContent; c._scroll:handleMouseDown(c._scroll:getThumbY() + 1); c:onMouseUpOutside(0, 0); print(c._scroll.dragging)` prints true (should be false).
- Fix: at the top of `content.onMouseUpOutside`, before the `_box` branch: `if self._activeScroll then self._activeScroll:handleMouseUp(); self._activeScroll = nil end; self._scroll:handleMouseUp()`. Better with it: `self:setCapture(true)` on both bar presses (7453, 7461) and `self:setCapture(false)` in `onMouseUp` when a bar was held, so the thumb also keeps following off the list.

### c24-B2 With several containers side by side, only the last column's scroll thumb can be dragged
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_CharacterWindow.lua:7785 (content.onMouseMove), press at 7449-7456. Stable line: 7761, 7437.
- Case: Loot tab, Ctrl-click a second bag so two columns show (N = 2). `renderMultiColumnContent` binds `self._scroll = cs.scroll` for each column in turn (InventoryRenderer.lua:4456) and nothing puts it back, so after a frame `self._scroll` is the last column's bar. A press on column 1's thumb runs `cs.scroll:handleMouseDown(sy)` and `self._activeScroll = cs.scroll` (7453-7454): column 1's bar is `dragging`. Every move goes to `self._scroll:handleMouseMove` (7785), the last column's bar, which is not dragging. Column 1's `scrollPos` never changes: the thumb lights and does not move. `_activeScroll` is read only at the release (7696-7698). No other place feeds a column's bar (grep of `handleMouseMove` over the mod: 5892 and 5923 are the drawer's). Arrows and track presses work because they act on the press. With one column `self._scroll` is that column's bar, so the single list is fine.
- Game check: one run. Two bags each with enough rows to scroll, Loot tab, Ctrl-click the second bag on the strip. Drag the left column's thumb: it turns to the accent color and stays put; the right column's thumb drags.
- Fix: at 7785: `local sb = self._activeScroll or self._scroll; sb:handleMouseMove(my - sb.y)` (TestInventory.lua:334-335 already has this form). Same line in ZeD_WorldWindow.lua:6755.

### c25-B1 A controller cannot send a typed chat line
  CONFIRMED  grade B  lines: both
- Where: ZeD_Chat.lua:1287-1295 (A on the input zone), :604 and :1153-1154 (the only two callers of `submit`), ZeD_Keyboard.lua:201-211 (`accept`), :289-295 (`enter`), :579-587 (RT), :663 (B). Main: ZeD_Chat.lua:1284-1292, same keyboard.
- Case: pad player on a server opens the chat, Down to the line to type, A. `OnScreenKeyboard.Show` is ZeD's wrap (Overrides/Prompts.lua:101-123) and returns ZeD's keyboard; the chat keeps only `ok` and sets no `onAccept`. Type "hi", press RT (or the Enter key, or B): a one-line field goes to `accept()`, which fires `onTextChange`, hides, and runs `onAccept` (nil here). No Return is queued (the only `KEY_RETURN` in ZeD_Keyboard.lua is :291, the several-lines branch). The game's own keyboard does queue it after accept (ISOnScreenKeyboard.lua:425-433), which is what sends in the game's chat. Back in the window the zone is still "input": A opens the keyboard again, Left/Right do nothing there (`_padStep` :1331-1379 has no stop for Send), B closes the chat, X rolls it. "hi" stays in the line unsent. Nothing found that stops it. (Only when ZeD's keyboard fails to open does the game's own take over and send.)
- Game check: one run, on a server with a pad: open chat, Down to the line, A, type "hi", RT. Look: the line still holds "hi" and no line arrives. Without a pad in hand, from Lua on a server with a pad plugged: `local w = ZeD.Chat.open(false, 0); w.zone = "input"; w:onJoypadDown(Joypad.AButton, JoypadState.players[1]); OnScreenKeyboard.instance:typeChar("h")`, a tick later `OnScreenKeyboard.instance:enter()`; then `w.input:getText()` is still "h".
- Fix: at :1290 keep the keyboard and give it an accept: `local ok, osk = pcall(OnScreenKeyboard.Show, self.playerNum, self.input, jd); if not ok then self.input:focus() elseif osk and osk.textEntryBox == self.input then local win = self; osk.onAccept = function() if ((win.input:getText() or ""):gsub("%s", "")) ~= "" then win:submit() end end end`. Note B on ZeD's keyboard is also `accept` (:663), so this sends on B too; if B must only close, set a flag in `enter()` and in the RT branch (:586) and send only when it is set.

### c27-B1 The heater can be on at temperature 0, where the game neither heats nor cools, and the dash still shows heat
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Dashboard.lua:2756-2760 (D.heater), 314 and 317 (_slowRead: heaterTemp, fan),
  500 (heatOn), 681-683 (ACT.tempup, tempdn, temp). main: 2678-2682, 632.
- Case: (a) A car whose heater was never set has no temperature in the heater's modData; the game writes 0 there
  (server/Vehicles/Vehicles.lua:589-591, ISVehicleACUI.lua:146-147, 175) and nothing else in the game's Lua ever sets
  it but the toggleHeater command. Key in, press the heater key: Overrides/Heater.lua:28 -> D.heater -> st.heaterOn
  false, heaterAllowed true -> `_sendHeater(character, v, true, st.heaterTemp)` with heaterTemp 0 -> server sets
  active = true, temperature = 0 (VehicleCommands.lua:59-67). Vehicles.lua:596 heats only for `temperature > 0` and
  cools only for `< 0`, so the cabin stays where it is. The dash reads heaterOn true, ac false -> heatOn true (500)
  and fan = 1 (317, mag 0 falls to 1). Nothing stops it: no floor in D.heater (ACT.heat and ACT.ac floor at 8, 677
  and 680). A click on the plate's heat button then turns it off (it reads as on), so the way out is temp up or fan up.
  (b) Heat on at 8, one press of Cooler (tempdn, or X / right click on temp): 8 - 8 = 0 with on = true, same dead
  state; a second press gives -8 (A/C). The game's own window allows 0 too, but shows the knob at 0; (a) is the
  first press in every fresh car, which is why B and not C.
- Game check: one run. Spawn or find a car never heated, sit at the wheel, key in, press the heater key (or
  `ISVehicleMenu.onToggleHeater(getPlayer())`). Then
  `local m = getPlayer():getVehicle():getPartById("Heater"):getModData(); print(m.active, m.temperature)` prints
  `true 0` and the plate's heat light is on. With the engine warm (a few fast-forwarded minutes),
  `getPartById("PassengerCompartment"):getModData().temperature` does not rise.
- Fix: in D.heater send `(st.heaterTemp ~= 0) and st.heaterTemp or 8` when turning on. For the steps, one helper
  above ACT.tempup: `local function _tempStep(st, d) local t = st.heaterTemp + d; if t == 0 and st.heaterOn then t = t + d end; return t end`
  and use it in ACT.tempup (8) and ACT.tempdn (-8). The sim's "temperature kept" check (15) still holds.

### c28-S6 A draw handler another mod adds late is cut by the error box's clip
  CONFIRMED  grade B  lines: both
- Where: ZeD_ErrorBox.lua:115-122 (postDraw sets a stencil rect that is never cleared), 127-142 (lastInLine, called at game start and on the first tick only).
- Case: the reader had no mod for it; there is one on this PC. Better Building Plus (Workshop 3812970899, 42/media/lua/client/BetterBuildingPlus/PlacementPreview.lua:963) calls `Events.OnPostUIDraw.Add(onPostUIDraw)` each time a placement begins and removes it at 980; its handler draws the lines by the pointer with `getRenderer():renderRect` and `getTextManager():DrawString` (670-692, 791-808). Added mid-game, it runs after ZeD's `_post`, which has just set the stencil (UIElement.setStencilRect turns the stencil test on through IndieGL, the same state that hides the game's box), so those lines are cut away while ZeD hides the error box, which is the default in game. MaskaradsSummerCar's rope overlay (MSC_AnimalTowClient.lua:170) adds late the same way. Nothing in ZeD moves `_post` again after the first tick.
- Read, not run: I did not see it on screen.
- Game check: one run, no other mod. In game, console: `Events.OnPostUIDraw.Add(function() getTextManager():DrawString(UIFont.Large, 300, 300, "late handler", 1, 1, 1, 1) end)`. Wrong now: no words at 300, 300. Then `ZeD.ErrorBox.off = true`: the words show.
- Fix: move it again from the frame hook, outside the event's own run: in E.frame, `if now - (E._lastMove or 0) >= 250 then E._lastMove = now; E.lastInLine() end`. Every frame is also fine (one Remove and one Add) if a quarter second of a cut handler is too long.

### c29-B1 The keyboard map saves keys to ZeD's own copy of keysB42.ini on 42.23, not the game's file
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_KeyboardMap.lua:27 (KM.FILE), :81-105 (modsOf), :177-194 (readLines, writeLines), :244-267 (KM.setKey), :270-284 (KM.resetAll); 42/media/lua/shared/ZeD/GameCompat.lua:138-167 (modStorage, C.fileReader, C.fileWriter).
- Case: on 42.23 C.fileWriter("keysB42.ini") calls ModStorage.writer, and javap of zombie.Lua.ModStorage shows writer -> open -> file() = new File(root, name) with root = ZomboidFileSystem.getModStorageDir(mod id), so the lines go to Zomboid/mod_storage/zed_ui/keysB42.ini. The game loads and saves its keys through GameFile.KEYS_B42 (MainOptions.lua:3491 loadKeys, :3671 saveKeys), and GameFile.file() = new File(LuaManager.getLuaCacheDir(), fileName), which is Zomboid/Lua/keysB42.ini. Nothing in the mod calls MainOptions.saveKeys (grep of v12/42: none). So: player clicks the Shout box and presses H; KM.setKey calls getCore():addKeyBinding (works now), writes ZeD's own copy, puts H into MainOptions.keyText; the game's file still says Shout=key:16; after a restart loadKeys reads the game's file and Shout is Q again. Only a press of Apply in the game's Options in the same session saves it (saveKeys writes from keyText). Second effect: ModStorage.reader (existingFile) takes the mod's own copy first once it exists, so modsOf and the base lines of the next setKey come from a copy the game never updates: a Shift+ or Ctrl+ set in the game's Options later does not show on the map. On this PC both files exist: Zomboid/Lua/keysB42.ini has 96 lines, Zomboid/mod_storage/zed_ui/keysB42.ini has 95 (no "Nearby loot key" line), which is the stale copy at work. I looked for a guard and found none: no version test around writeLines, no second writer. Graded B, not A: the new key is not kept, but nothing of the player's is overwritten and the game's file stays whole.
- Game check: one run, no restart needed. Copy both files aside. In game on 42.23: `ZeD.KeyboardMap.setKey("Shout", Keyboard.KEY_H)`. From outside the game read both files: Zomboid/Lua/keysB42.ini still has `Shout=key:16`, Zomboid/mod_storage/zed_ui/keysB42.ini has `Shout=key:35`. Set it back with `ZeD.KeyboardMap.setKey("Shout", 16)` and put both files back.
- Fix: in KM.setKey and KM.resetAll, after syncOptions, save through the game: `if MainOptions and MainOptions.saveKeys and MainOptions.keyText and #MainOptions.keyText > 0 then pcall(MainOptions.saveKeys) else writeLines(lines) end`. GameFile.writer has no mod-caller guard (javap -v: only UsedFromLua), so the game's own saveKeys can run under a ZeD frame. For modsOf read v.shift, v.ctrl, v.alt from MainOptions.keyText instead of the file. Then have rt_kbmap check Zomboid/Lua/keysB42.ini from outside the game. Correct the comment at :27 and the header at :10-12.

### c31-B1 Join: the game's own upkeep of the public server list never runs
  CONFIRMED  grade B (without Steam; C with Steam)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuJoin.lua:543 (prerender: updateListSort is the only upkeep call), :200-206 (back). The game's screen is kept hidden by MM.redirect (ZeD_MainMenu.lua:2921-2936: setVisible(true) becomes orig(self, false)), so MultiplayerUI:prerender (MultiplayerUI.lua:1177-1180) never runs. No call to updatePublicServers, updatePingSort, updateVisiblePingToServer or savePublicServerPings anywhere in v12/42 or the tools.
- Case: the public list is fetched on a worker thread (PublicServerUtil.requestServerList starts a "PublicServerList" thread; getServerList hands back the copy kept on disk until it lands). MultiplayerUI:requestServerList (:957-985) reads the list once, at the call. Without Steam, first visit, no kept copy: the list is empty at that moment, the function returns at :974-976, and only updatePublicServers (:995) would pick the fetched list up. ZeD never calls it, so Public reads "No servers" until the player presses Refresh (the wait is 0 then, because startRefreshTime was never set; the second call reads what arrived). With a kept copy the tab shows last session's list and counts, one fetch behind for good. With Steam the Steam servers still arrive (events, analyzeServerData, listChanged, updateListSort), so only the master list's fresh copy is missed: smaller than the reader wrote ("never merged in" holds only with no kept copy). Also true: a list sorted by ping never re-sorts as pings land (updatePingSort), and the ping file is not written on Back (:1544 in the game). The "rows in sight are not pinged first" part is minor: the whole list is queued for pings when read (PublicServerPinger.requestListPings).
- Game check: one run, started -nosteam. Open Join, Public: empty (or last session's list). Wait 5 seconds, press Refresh: it fills. With ZeD off (safe mode) the game's own screen fills by itself. Or by Lua on the Public tab: `local m = MainScreen.instance.multiplayer; print(#m.internetList.items); m:updatePublicServers(); print(#m.internetList.items)` (the second number is larger).
- Fix: Join.lua:543 becomes `if m and m.created then pcall(function() m:updatePublicServers(); m:updateListSort(); m:updatePingSort() end) end`; in back() before MM.showView add `pcall(savePublicServerPings)`. (updateVisiblePings cannot be reused: it returns unless the game's list is really visible. Optional: `if not getSteamModeActive() and m.publicServers[r.server] then updateVisiblePingToServer(r.server) end` for the rows drawn.)

### c31-B2 Documents: the Return that confirms a rename also opens the note
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuDocs.lua:60 (onCommandEntered, no _enterAt), :103-106 (rename closes the question and lets the field go), :244-247 (keyOther opens on Return when no question is up). MM.keyRelease (ZeD_MainMenu.lua:3331-3342) hands every released key to keyOther.
- Case: Documents, pick a note, Rename, type "abc", Return. The press reaches the field: rename(), N.rename is true, setConfirm(false) hides and unfocuses the field. The release of the same key then reaches MainScreen:onKeyRelease (Overrides/MainMenu.lua:293-296), MM.keyRelease, keyOther with confirm false: open() and the note opens in CletusWorks. Nothing guards it: Docs is the only window with a field and a Return action that has no `_enterAt` (14 other windows have it; ZeD_MainMenuSaves.lua:219-222 says why, :957 is the guard). A refused name keeps the question up, so only a good rename does it. Not run: it rests on the release reaching the menu once the field lets go, which the project's own comment and guards state.
- Game check: one run. Have one note (or `ZeD.DeskNotes.create("a", "x")`), open Documents, Rename, type a new name, press Return. Wrong: CletusWorks opens with the note. Right: Documents stays, the row shows the new name.
- Fix: line 60 `self.renameEntry.onCommandEntered = function() self._enterAt = MM.now(); self:rename() end`; first line of keyOther `if key == Keyboard.KEY_RETURN and self._enterAt and MM.now() - self._enterAt < 400 then return true end`.

### c31-B3 Documents and Mail: the list does not follow the controller
  CONFIRMED  grade B (controller, a list longer than the box)  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuDocs.lua:191-192 (row stops with listId "docs" and clip; no joyDir in the file; self.scroll moves only in wheel :254 and the clamp :159), 42/media/lua/client/ZeD/ZeD_MainMenuMail.lua:407-408 (listId "letters"; no joyDir; lscroll moves only in wheel :582, the scroll bar :413 and the resets). Base: ZeD_MainMenu.lua:2527-2546 (specRect lets a row out of sight count when the move starts in the same list), :2566-2619 (joyDir sets focusId, never scrolls a listId list); MM.joyDir (:3288-3320) adds no follow.
- Case: Documents with 24 notes (the cap, 720 units of rows) in a list that shows about 14. D-pad down from the last row in sight: the next row's rect is right under it, so it wins; focusId is now a row drawn outside the stencil. No mark anywhere, and A picks, then opens, a note the player cannot see. Documents has no scroll bar, so the pad cannot bring it back; Mail has one but it is no pad stop. Memoriam (:294-316) and Join (:1059-1072) show the follow the base expects.
- Game check: one run with a controller. `for i = 1, 24 do ZeD.DeskNotes.create("n" .. i, "x") end`, open Documents, hold D-pad down. Wrong: the mark leaves the list at the bottom edge and the list does not move.
- Fix: in both files add a joyDir: `ZeD_MMWindow.joyDir(self, dir)`, then for the spec whose id is focusId and listId is the list's: `local L = self._list; local top = sp.y + self.scroll - L.y; if top < self.scroll then self.scroll = top elseif top + sp.h > self.scroll + L.h then self.scroll = top + sp.h - L.h end` (lscroll in Mail).

### c32-B3 Right-click on a mod with Sort by kind on and no folders opens the menu for a different mod
  CONFIRMED  grade B  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsFolders.lua:1159-1190 (rightClick; the fallback at 1183-1189). Drawn through kindView (122-147) from ZeD_MainMenuMods.lua:1622.
- Case: no folders, Full view, Sort: Kind. foldersOn() is false (F.any() false), so the list is drawn with a 30 px heading per kind over 42 px rows, but rightClick takes rows[floor(yy / 42) + 1] from the plain list. One heading above: the lower 30 px of each row give the next mod. Two headings: every click gives the mod one or two rows down. modFolderMenu then sets self.sel to that mod (the pane changes to it) and New folder... takes that mod. kindsOn() needs "no folders", so this fallback always meets the headings. In main there are no headings, so the fallback is right there.
- Game check: one run. No folders (empty ZeD_modfolders.txt), Sort: Kind, right-click a mod below the second heading. The pane shows a different mod, and New folder... files that one.
- Fix: `if self:foldersOn() or self:kindsOn() then` for the branch at 1167, and inside it, before e.sid is used, `if e.k == "kind" then return false end` (a heading has no d: e.d.modId would throw).

### c32-B4 A Workshop download finishing while the screen is up wipes the record of unsaved changes
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:2844-2850. main: 2712-2718.
- Case: reloadMods (ModSelectorModel.lua:56-86) wipes favs and reads them from the file, wipes mods, and makes each record again with defaultActive = isModActive(id) (the list as it is now, unsaved toggles included) and defaultFav from the file. Turn mod A off and star mod B, then a Workshop download ends (ZomboidFileSystem.update fires OnModsModified): A is still off but now counts as the starting state, B's star is gone. changed() (711-717) is false, so Back accepts with no question and reloads without A, and Undo changes and Discard changes have nothing to put back. No wrapper keeps the old values (grep: reloadMods is called plain in all five places). The screen's own Workshop tab makes a download during a visit likely.
- Game check: one run, by Lua: on the Mods screen turn one mod off and star another, then `triggerEvent("OnModsModified")`. The star is gone and `MM.root.modsWin:changed()` is false; Back leaves without asking.
- Fix: in the handler keep and put back the baseline:
  ```lua
  local md, keep = inst.model, {}
  for id, d in pairs(md.mods) do keep[id] = { d.defaultActive, d.defaultFav, md.favs[id] } end
  md:reloadMods()
  for id, k in pairs(keep) do local d = md.mods[id]; if d then d.defaultActive, d.defaultFav = k[1], k[2]; md.favs[id] = k[3] end end
  md:refreshMods()
  MM.root.modsWin:dirty()
  ```

### c33-B1 Right-click on a mod row opens the separator's menu when a separator (or a dimmed row) is picked
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsSeps.lua:1230-1250 (rightClick wrapper), :1220-1227 (orderMenu wrapper); base 42/media/lua/client/ZeD/ZeD_MainMenuModsOrder.lua:1406-1417.
- Case: load order page with one separator "Maps" (uid 1). Click the separator: clickSep sets oSepSel = 1 (Seps 509). Right-click a mod row at place 4: the Seps wrapper finds e.k == "row", breaks and calls the base; the base sets oSel = 4, focusId = "orow:4" and calls self:orderMenu(anchor) (Order 1413-1415), which is the Seps wrapper: `if self.oSepSel then return self:sepMenu(self.oSepSel, anchor) end` (1222). The menu at the pointer is headed "Maps" with Collapse, Turn off, Rename, Delete, Move up/down; Delete there deletes the separator. The same with a dimmed row picked (oHeldSel, 1223: its one-item Turn on menu). I looked for anything that clears the two picks on this path: only clickOrderRow (Seps 521), orderSelectAt (Order 337), the joyDir wrapper (Seps 1369), enterOrder/leaveOrder and sepDelete do; none is on the right-click path, and nothing in draw syncs them to focusId. Not grade A: the menu's first line names the separator, so the player can see what it acts on.
- Game check: one run. Mods, Load order, New separator, click the separator's heading, then right-click any mod row. Look for the separator's menu (its name on top, Rename, Delete) instead of the mod's (Load first, Load after...). Lua: `w.oSepSel` stays non-nil after the right-click while `w.focusId` is "orow:N".
- Fix: in the Seps rightClick wrapper, replace the bare `break` on a "row" entry with `self.oSepSel, self.oHeldSel = nil, nil; break` (the press is inside the list and on a mod row there).

### c33-B2 A controller cannot pick a color in the Mods window's palette
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsPanes.lua:156-159 (openPalette), :183-211 (drawPalette); 42/media/lua/client/ZeD/ZeD_MainMenuMods.lua:2604-2657 (joyDir), :2659-2662 (joyA), :2664 (joyB). Options' working path: ZeD_MainMenuOptions.lua:2074-2122, :2204.
- Case: a mod on with a ModOptions color picker; Mods window, that mod, Options tab, controller. The row is a stop (Panes 284-287, fn = ZeD_MMOptions.activateRow(self, r)); A runs Options 2204 `self:openPalette(...)` with the Mods window as self, so Panes 157 sets `_palette = { row, anchor }` with no `at`. D-pad: ZeD_MMMods:joyDir has no `_palette` branch, so left/right go to ZeD_MMOptions.nudge on the row under the palette and up/down move the pane's focus. A: ZeD_MMMods:joyA goes to ZeD_MMWindow.joyA, which runs the focused stop's fn again (the palette opens again, a click sound). drawPalette frames only the current color and the pointer's swatch (`MM.ctx.hot`), so there is no pad cursor. Only B (2664) answers. Nothing else in the Mods files reads `_palette` (grep: Mods 169, 2664, 2734, Folders 1316, Panes). Narrow: the same option can be set with a pad in the Options window (the tab's own "Open in Options" button), which is why this is B and no higher.
- Game check: one run, but it needs an active mod that has a color option (PZAPI ModOptions addColorPicker); none of ZeD's own qualifies (ZeD_UI's tab shows a note). With one on: pad, Mods, the mod, Options tab, A on the color row, then D-pad and A: no cursor moves and no color is set. Without such a mod: not showable.
- Fix: `ZeD_MMMods.openPalette = ZeD_MMOptions.openPalette` (it sets at/near); in ZeD_MMMods:joyDir first line `if self._palette then ZeD_MMOptions.paletteDir(self, dir); return end`; in ZeD_MMMods:joyA first line `if self._palette then <pick the swatch at self._palette.at through self:pickColor> ; return end`; in drawPalette frame swatch `p.at` when MM.gamepad(). PALETTE and paletteColor are locals of each file, so either export them from Options or share the whole palette (the reader's L1).

### c33-B3 A mod moved under an off separator is said to be off, and shown as a dimmed row, when the save kept it on
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuModsSeps.lua:832-842 (sepLanded), :732-757 (sepTurn); callers :866-868 (move), :884-886 (orderMoveTo), :916-918 (sepMoveModTo).
- Case: a save's own mod list (model.loadGameFolder set), load order page, a separator whose box is off (sp.on == false; sepBox sets that even when every mod under it was kept on). Move a mod that adds items, or one not loaded in this session (grade "careful" or "unchecked": ZeD_ModSafety.lua:76-86, so most mods in a save's list), under it with Move to separator. sepLanded 839 calls sepTurn({ id }, false); sepTurn 743-746 grades it not "safe", puts its name in keptOn and does not turn it off. sepLanded drops all four returns, says UI_ZeD_Seps_SayLandedOff ("... turned off") and returns true; the caller runs heldSelect(id) (918), so oHeldSel = id and focusId = "ohld:<id>" though no dimmed row exists (the mod is still on and drawn as a normal row), the pane shows the dimmed-row pane with Turn on, and the "moved under" line is skipped (`if not off`). Wrong information on a save's list, where on/off matters most. sepBox (787-806) reads keptOn correctly; sepLanded is the only caller that does not. In the main list the grade is never asked (745 tests m.loadGameFolder), so it cannot happen there.
- Game check: one run, with a save that has two or more mods. Load, the save, its mods, Load order, New separator, turn its box off, then Move to separator... on a mod that adds items. Look for "turned off" in the band while the mod's row stays lit and `getActiveMods` still holds it. Lua: after the move, `w.oHeldSel` equals the mod id and `model.mods[id].isActive` is true.
- Fix: in sepLanded, `local _, keptOn, _, after = self:sepTurn({ id }, false); if after[id] then self:say(ZeD.tr("UI_ZeD_Folders_SayKeptOn", O.nameOf(model(), self._infoAll, id))); return false end` before the "landed off" line.

### c34-B1 Discard does not put back a mod's key binding, and the next Apply saves it
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua:825-846 (discard), 849-858 (discardStay), 943-952 (assignKey); game MainOptions.lua:2957-2991, PZAPI/ModOptions.lua:276-280.
- Case: ZeD's own Nearby loot key (Settings.lua:273, a PZAPI keybind, default no key). Options, ZeD's page, click the key, press K: assignKey sets e.keyCode = 37 on the keyText entry (isModBind). Footer Discard, Discard changes: discard restores GameOptions (830) and copies keys only where `k.value == e.txt:getName()` (836); MainOptions.keys comes from keyBinding and the key file, so a mod's bind never matches and e.keyCode stays 37. discardStay then takes a new snapshot (857), so the changed mark goes and the row still reads K. At the next Apply of anything, PZAPI.ModOptions:save does `option.key = option.element.keyCode` and writes 37. Nothing else in v12 puts a mod bind back (isModBind is read only at 304 and 976; Settings.lua:1667 wraps discard only to re-apply ZeD's stored values). The header line 31 promise holds for the game's keys only.
- Game check: one run, ZeD alone. Options, ZeD's page, Nearby loot key, press K, Discard, Discard changes: the row still shows K. Then tick any box and Apply: `PZAPI.ModOptions:getOptions(<ZeD's id>):getOption("nearbyLootKey"):getValue()` is 37 and the mod options file holds it.
- Fix: in discard after the loop at 833-842: for each `opt` of type "keybind" in `PZAPI.ModOptions.Data[*].data` whose `opt.element` is a table: `el.keyCode = tonumber(opt.key) or 0; el.shift, el.ctrl, el.alt = opt.shift, opt.ctrl, nil; if el.btn then el.btn:setTitle(keyLabel(el)) end`.

### c35-B1 Back on Traits while joining a server shows New Game and stays connected
  CONFIRMED  grade B  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuTraits.lua:185-193` (`ZeD_MMTraits:back`, the test is line 190). Same line in `main\`.
- Case: a server with one spawn region (or none). Game `ConnectToServer.lua:287-296`: `MapSpawnSelect:hasChoices()` is false (`#regions > 1`, MapSpawnSelect.lua:452-455), `WorldSelect:hasChoices()` is false on a client, so line 295 sets `charCreationProfession.previousScreen = nil` and shows the screen. `MM.redirect` (ZeD_MainMenu.lua:2921-2936) turns that into the Traits view with no multiplayer test. Back: `p.previousScreen` is nil and `MM.respawn` is nil, so `MM.showView("newgame")` runs and returns. The game's own Back (CharacterCreationProfession.lua:575-578) would have called `backToSinglePlayer()` and `ResetLua("default", "exitJoinServer")`. A grep of all of `v12\42` finds no `exitJoinServer`, `backToSinglePlayer` or `GameMode.MULTIPLAYER`. Nothing stops it. The usual join (several regions) is fine: previousScreen is "MapSpawnSelect".
- Game check: one run, hosting. Host a server whose Spawn Regions list holds one region and whose mods include ZeD, with no saved player there. When Traits shows, press Back. Wrong: the New Game window, still connected (`print(isClient())` prints true).
- Fix: in `back`, before the nil test: `if not MM.respawn and isClient() then MM.toVanilla(); p:onOptionMouseDown({ internal = "BACK" }, 0, 0); return end`.

### c35-B2 Edit spawn points opens empty on 42.23 for a region that has a file; filling it in again and saving loses the points that were there
  CONFIRMED in part  grade B  lines: both
- Where: `42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:204-237` (`openPoints`), the Save guard at `:1089-1101` (`pointsProblem`), `:1213` and `:1281`. Same code in `main\` (213-219, 1074, 1198, 1260).
- What is read: nothing. Line 214 skips the direct read because `ZeD.Compat.refuses("loadSpawnPointsFile")` is true on any 42.23 by version (GameCompat.lua:39, 48-50; `GameVersion.getMajor/getMinor` exist). `r` is the made-up refusal text, so line 216 takes the fallback. Line 219 runs the game's `Page7:fillProfessionList` (ServerSettingsScreen.lua:3750-3758) in a pcall. On the installed jar the file read inside it works (`SpawnRegions.loadPointsFile` has no mod check), the list is cleared, then `addProfessionToList` (3760-3761) calls `CharacterProfessionDefinition.getCharacterProfessionDefinition("unemployed")`. The jar has one signature, taking a `CharacterProfession`; `LuaJavaInvoker.prepareCall` fails a String with "expected argument of type CharacterProfession, got String" and `call` throws (no String converter in the jar). It throws on the first occupation, the pcall swallows it, zero rows, `t = {}`. On a build that does refuse, the read inside throws instead: same result. So the fallback can never fill the list.
- What is shown: the page with no occupations and no points, the reason line "needs Unemployed" and Save grayed.
- What Save writes: NOT the empty list. That part of the finding is wrong. `pointsProblem` returns a reason whenever no row is "unemployed" (1093-1098); the strip's Save is disabled on it (1281), and `act` only calls the game's Accept when it is nil (1213; Enter at 1344 goes through `act` too). With the list empty nothing is written. Once the player does what the reason line asks (adds Unemployed and one point) Save runs `Page7:onButtonAccept` (3872-3877), which writes only the rows on screen with `saveSpawnPointsFile`: the file's earlier occupations and points are gone. So the loss needs the player to re-enter data on a page that wrongly told them the file was empty.
- Game check: one run. Host, manage settings, edit a settings file, Spawn Regions, Add a region with file `<settings name>_spawnpoints.lua` (the game makes that file with one Unemployed point), press Edit spawn points. Wrong: no occupations listed. Lua: `local p = ServerSettingsScreen.instance.pageSpawnPoints; print(#p.profListBox.items)` prints 0 while `p.settings:loadSpawnPointsFile(p.region.file)` holds `unemployed`.
- Fix: at line 214 always try the direct read (`okL, r = pcall(...)`, then `ZeD.Compat.noteRefused("loadSpawnPointsFile", r)` on failure). In the fallback give the page ZeD's add for the length of the call: `pg.addProfessionToList = function(self2, id, pts) addProf(self2, id, pts, false) end; local okF = pcall(function() pg:fillProfessionList() end); pg.addProfessionToList = nil`. When neither read worked, do not open the page (return before line 234) so a file that could not be read can never be saved over.

### c36-B1 Messages window: a mouse click on any card button or band button does nothing
  CONFIRMED  grade B  lines: both
- Agree with hunt/verified/c40.md X1 (read there, code re-read here: 321, 424, 758, 766-768, 804): layout makes new button tables every drawn frame, so the table kept at the press is never the one hit at the release. Case, game check and fix as written there.

### c36-B3 Mods screen Auto order no longer matches the game's own Auto sort
  CONFIRMED  grade B  lines: both
- Where: ZeD_ModOrder.lua:398 (indexOf), 400-428 (O.ruleOrder); used by O.layout with auto on (591, 723, 724) and ZeD_MainMenuMods.lua:1026, 2535
- Case: the game's 42.23 ModLoadOrderPanel.lua:237-252 puts a mod not yet placed in front of the first placed mod it must load before; ZeD's 417-418 appends. Real mods on this disk: Vehicle Repair Overhaul (2757712197) says loadModBefore=\ProjectSummerCar. By id, ProjectSummerCar sorts before the V, so it is placed first; at the V mod `added["ProjectSummerCar"]` is already true, temp = { V }, and V goes to the end: Auto gives ProjectSummerCar, V. The game gives V, ProjectSummerCar. O.place at 736 only applies the player's own rules, and the game's correctAndSaveModOrder only repairs `require`, so the wrong order is what is saved and loaded. (31 mod.info files on this disk use loadModBefore.)
- One half of the reader's text is wrong: a mod that names itself is still placed. `added[id]` is then true and indexOf answers #auto when it is missing, so the mod lands one place above the last (temp[1] is itself). A small misplacement, and gone with the same fix.
- Game check: one run at the main menu with Vehicle Repair Overhaul and Project Summer Car on: Mods, Load order, Auto: V sits under ProjectSummerCar and is flagged; the game's own Auto puts it above. By script: `local I={aaa={installed=true,after={},req={},before={}},zzz={installed=true,after={},req={},before={"aaa"}}}; print(table.concat(ZeD.ModOrder.ruleOrder(I,{"aaa","zzz"}),","))` prints aaa,zzz; should be zzz,aaa.
- Fix: copy the game's three changes: `x ~= id` in the three loops; indexOf returns -1 when missing; in the else branch
  ```lua
  local index = #auto + 1
  for _, b in ipairs(e.before) do local at = indexOf(auto, b); if at ~= -1 and at < index then index = at end end
  for j = 1, #temp do table.insert(auto, index + j - 1, temp[j]) end
  ```

### c36-B4 On 42.23 the helper's held file copies are frozen and still load over the mods' newer files
  CONFIRMED  grade B (few players: only those who picked or switched off files before 42.23)  lines: both
- Where: ZeD_ModPicks.lua:114 (canWrite), 290-321 (P.sync returns 0), 366-377 (refreshLoaded), ZeD_MainMenuModsPanes.lua:640-650 (undoPicks)
- Case: checked in the jar: LuaManager$GlobalObject has getModFileReader but no getModFileWriter in 42.23, so canWrite() is false and sync leaves at its first line. The held copies are plain files in ZeD_Picks/common; Steam does not touch files it did not ship, and the game still loads the last mod's copy of a path. So after an update of mod A the old text of A's file runs beside A's new files. The Files tab says such files "stay as they were", nothing says they are old or that turning ZeD picks off ends it.
  Worse in one place: the conflict card still offers Undo picks with no canWrite test (640). It drops the pick from the list, sync writes nothing, and the screen says "Picks undone. Reload to put load order back in charge.", which is false: the held copy still runs.
- Reading a mod's file works on 42.23 (getModFileReader reads the version and common folders), so the reader's compare is possible.
- Game check: not showable in one run without a prepared helper (put a Lua file by hand in ZeD_Picks/common/media/lua/client and a "pick=" line in Zomboid/Lua/ZeD_picks.txt, then Undo picks at the menu: the hand-made copy still runs after the reload).
- Fix: smallest: when `not P.canWrite() and P.holdsAny()`, say in the Files tab, the conflict card and after Undo picks that ZeD picks must be turned off for load order to rule again, and have undoPicks turn the helper off (`m:forceActivateMods(h.modInfo, false)`) in that case. Fuller: at the menu compare each held copy with runCopy and turn the helper off when one differs.

### c36-B6 "Drawn on by" tabs: rawget on a game class falls through to its parent
  CONFIRMED  grade B  lines: 1.2 only
- Where: ZeD_ModPages.lua:144 (drawersOf), 251 (over)
- Case: Kahlua's rawget falls to the metatable when the key is missing (KahluaTableImpl.rawget: not containsKey, then metatable.rawget). ISHealthBodyPartListBox has only doDrawItem of its own, ISSkillProgressBar only render and updateTooltip. The reader found no mod that wraps a parent function; there is one on this disk: Better Safehouse (Workshop 3634569678, BetterSafehouse_B42.lua:2413 in its 42.19 folder) replaces ISScrollingListBox.prerender at OnGameStart for its owner search. Then `rawget(ISHealthBodyPartListBox, "prerender")` is that function, ownerOfFn names Better Safehouse (not in LEFT_OUT or SUPPORTED; ZeD does not wrap that function over it), and the Character window gets a second Health tab, "Health (Better Safehouse)", which shows the game's health page with nothing new.
- over(): harmless as the reader says.
- Game check: one run: turn Better Safehouse on with ZeD, load a save, open the Character window: a "Health (Better Safehouse)" tab, and the log line "Mod pages: the game's health page is a tab: drawn on by ...". By script without the mod it cannot be faked simply (the owner comes from the function's file).
- Fix: in look(): `local fn = rawget(t, k); local mt = getmetatable(t); local up = mt and mt[k]; if fn == up then fn = nil end` and pass fn on (for the view, a plain table over its class, the same line works).

### c37-B1 Moodles in Lua support never turns on: the handle test uses rawget, which answers with the class's render
  CONFIRMED  grade B  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_MoodleFrameworks.lua:152 (handle), used by F.lookOn :156-158; the look is read at ZeD_Moodles.lua:198-201 (M.look) and :204-208 (M.lookShown). The file is not in main.
- Case: Moodles in Lua 42.20 (Workshop 3395171770, MoodlesIn.lua): `ISMoodlesInLua = ISUIElement:derive(...)` :1, `setmetatable(o, self)` in :new :5, `function ISMoodlesInLua:render()` :311, `ISMoodlesInLuaHandle = ISMoodlesInLua:new()` :464. The handle has no render of its own, its metatable is the class, the class holds render, so `rawget(h, "render")` answers the class's function. The test at :152 is true for every handle, handle() returns nil, F.lookOn is false, M.look is nil, the layer's `_look` stays nil, M.lookShown is false, F.lookInZeD is false and the wrap at :198 lets the mod's column draw. The player has the mod's column and ZeD's moodles in the game's pictures, both. Nothing stops it: no pcall, no other path sets the look.
- Game check: one run. ZeD 1.2 and Moodles in Lua on, start a game, get a moodle (run until winded). Two sets show. In the console: `print(rawget(ISMoodlesInLuaHandle, "render") ~= nil, ZeD.MoodleFrameworks.lookOn(0))` prints `true false`; it should print `false true`.
- Fix: line 152, `h.render ~= ISMoodlesInLua.render` in place of `rawget(h, "render") ~= nil` (both sides read the class's function, wrapped or not; Plain Moodles Redone's empty render on the handle differs). Note for the builder: with this fixed, F.pictures and the layer's `_drawLook` run in the real game for the first time (the sims use real Lua, where rawget is own only), so the look needs one QA pass with the mod on.

### c37-B2 The Mods screen's Sandbox tab misreads every mod that writes several fields on one line
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_ModSettings.lua:285-286 (parse); shown at ZeD_MainMenuModsPanes.lua:493-550 (drawSandboxTab). Both files hold the same code in main.
- Case: More Traits (Workshop 1299328280, 42/media/sandbox-options.txt) line 5 is `type = integer, min = 1, max = 999, default = 4,` and line 6 `page = MoreTraits, translation = MoreTraits_PreparedMedicalBandageAmount,`. The pattern takes one key and gives the rest of the line to the value: fields.type is "integer, min = 1, max = 999, default = 4", there is no fields.default, fields.min or fields.translation, and fields.page is "MoreTraits, translation = MoreTraits_PreparedMedicalBandageAmount". At :301-311 the type is never "boolean" or "enum", so every boolean option draws as an empty value in place of a check box, every number shows blank and has no range, and each option has its own "page", so the "where they are chosen" line (:507-508) lists one long garbage page per option. On this PC about one in three sandbox-options.txt files (104 of the first 300 found) has such a line. Nothing upstream splits the line first.
- Game check: one run, no game needed. Main menu, Mods, pick More Traits, Sandbox tab: no check boxes, blank values, and a first line of repeated "MoreTraits, translation = ..." pages.
- Fix: replace :285-286 with `for k, v in line:gmatch("([%w_]+)%s*=%s*([^,]+)") do cur.fields[k] = unq(v) end` (unq trims and takes quotes off; a quoted value holding a comma is cut, which the old pattern did not handle either).

### c39-B1 A mod's controller button on the seat picker always fails, and three presses turn the mod's keys off too
  CONFIRMED  grade B  lines: 1.2 only
- Where: 42/media/lua/client/ZeD/ZeD_SeatChooser.lua:640-652 (isMods at :642, one `strikes` count for every name), :653-673 (S.modPress, the stand-in at :657-663), called from :698 (onJoypadDown, any button that is not A, X or B) and :678 (onKeyRelease). The seat pop-out shares both (ZeD_SeatPopout.lua:230-231). The stable line's ZeD_SeatChooser.lua has no modPress at all.
- Case: More Car Features on. ISVehicleSeatUI.onJoypadDown is then the mod's (MoreCarFeatures_VehicleUI.lua:3152-3168), so ownerOfFn names it and isMods is true. Y on the picker: pcall(mod fn, st, Y) -> the mod calls the game's ISVehicleSeatUI.onJoypadDown (ISVehicleSeatUI.lua:484-485) -> ISPanelJoypad.onJoypadDown (ISPanelJoypad.lua:310-311) -> getVisibleChildren (:367-368) reads `self.joypadButtonsY[joypadIndexY]`. The stand-in is `setmetatable({}, { __index = ISVehicleSeatUI })`; joypadButtonsY is only ever set on an instance (ISPanelJoypad.lua:209, :889), never on a class, so this indexes nil and throws before the mod's trunk lines. strikes goes to 1, the press does nothing. Same for LB, RB, Back and any other button. After the third such press `strikes >= STRIKES` makes isMods false for "onKeyRelease" too, so the mod's Alt + number window winding and its trunk number stop until the Lua is loaded again (strikes is never reset). I looked for a guard and found none: nothing in ZeD sets those fields on the stand-in or on the class, and no ZeD file treats this mod another way (the only mention of it is the comment at :637). Not checked: whether the D-pad also arrives as onJoypadDown (not needed, Y alone does it).
- Game check: one run, with More Car Features on. Stand by a car, open the seat picker, then in the console `for i = 1, 3 do for _, w in pairs(ZeD.Seats.windows) do w:onJoypadDown(Joypad.YButton) end end`. Look for the line "[ZeD] SeatChooser onJoypadDown: ..." in the console (printed on the first strike), the trunk never used, and afterwards Alt + 1 in the picker no longer winds the window. Without the mod the root shows with `print(pcall(ISVehicleSeatUI.onJoypadDown, setmetatable({}, { __index = ISVehicleSeatUI }), Joypad.YButton))` (false and an index error).
- Fix: where the stand-in is made (:657) add `st.joypadButtonsY, st.joypadButtons, st.joypadIndexY, st.joypadIndex = {}, {}, 1, 1` (the game's press then finds no child and ends in ISUIElement.onJoypadDown, which does nothing without a parent: ISUIElement.lua:697-701). And count strikes per name: `strikes[name] = (strikes[name] or 0) + 1`, tested as `(strikes[name] or 0) >= STRIKES` in isMods.

### c39-B2 A speed key restarts the game behind the studio
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Studio.lua:421 (isKeyConsumed), pause at :473-474, speed put back only at :492. The file is the same on the stable line.
- Case: single player, studio open (game speed 0, the paper covers the whole screen: new at :57-59, prerender :266-269). The player presses and lets go of a fast-forward key. Java, GameKeyboard.update: on the release it calls UIManager.onKeyRelease(key), which walks the visible elements that want keys and stops only when onConsumeKeyRelease (Lua onKeyRelease, then isKeyConsumed) says true; the studio says false for every key but Escape, so the engine fires Events.OnKeyPressed. SpeedControlsHandler.onKeyPressed (ISUI/SpeedControlsHandler.lua:4-41) passes its checks (not a client, in game, main menu not showing) and calls setGameSpeed(2..4) with the multiplier 5, 20 or 40. The Pause key does the same through the else branch at :21 (`setGameSpeed(1)`). Nothing in the studio pauses again (no setGameSpeed in prerender or update; the only calls are :474 and :492) and no ZeD file touches SpeedControlsHandler. The world then runs, up to the fastest speed, behind an opaque room, and a zombie can reach the character unseen. Graded B and not A because it takes the player's own press of a speed key; the builder may want it first all the same.
- Game check: one run. `ZeD.Studio.open(getPlayer())`, press the game's Fast forward key once, then `print(getGameSpeed(), ZeD.Studio.isOpen())` gives 2 and true, and the clock moves on while the studio is still up.
- Fix: `function ZeD_StudioRoom:isKeyConsumed(key) return true end` (Escape still closes in onKeyPress at :422-424, which eats the press). The same one-line rule in ZeD_SurvivalGuideBook.lua:1951 (outside this lot, not checked here) wants the same look.

### c40-B1 Simple guide window: mouse clicks on Previous, Next and the startup box do nothing; no hover anywhere
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_SurvivalGuide.lua:1514 (onMouseDown keeps `h.foot`), 1528 (onMouseUp `h.foot == down`), 1571 (update sets `_hover`), 1257, 1373, 1415, 1422, 1423 (the draw compares tables); cause at 1074 and 1154-1166 (layout makes a new `g` and new foot tables), 882 (buildList `g.rows = {}`), 1180 (`self._g = g`), 1238 (prerender calls layout on every drawn frame). The file is the same on main.
- Case: traced with the real code. Frame N, UIManager.update: the left button went down over Next, `onMouseDown` runs `hitAt`, which reads `self._g` (the table the frame before made, call it G1) and returns `{ foot = G1.foot[3] }`; 1514 stores `self._down = G1.foot[3]`. Frame N, UIManager.render: `prerender` (1238) calls `layout`, which starts `local g = {}` (1074), builds `right = { { id = "prev" ... }, { id = "next" ... } }` (1157) and ends `self._g = g` (1180): G2. The draw then asks `self._down == b` (1423) with b = G2.foot[3]: false, so no pressed look. Frame N+5 (a 90 ms click at 60 frames a second), UIManager.update: `onMouseUp` takes `down = G1.foot[3]`, `hitAt` returns `{ foot = G6.foot[3] }`, and 1528 compares two different tables: false, `pressFoot` is never called, `self.sel` stays. The same for the startup box (foot[1]) and Previous. Hover: `update` (1571) stores a hit made from the old `g`; the next prerender builds a new `g` before it draws, so 1257, 1373, 1415 and 1422 are always false, and since 1415 and 1422 end `or false` (not nil) `drawBand` does not fall back to its own `A.mouseIn` (Molecules.lua:4782, 4856): no hover and no help line on the band, the rows or the spoiler bar.
  What I looked for to stop it and did not find: no `__eq` (plain tables, no metatable); `ZeD.Molecules.drawBand` (Molecules.lua:4817-4922) only draws and returns rects; `ZeD_Window.update` and its mouse handlers (Organisms.lua:1566-1656, 1950-1979) handle only the boxes, the drag and the resize, and the guide's own onMouseDown/onMouseUp replace them anyway; nothing in 42/ patches `ZeD_GuideWindow.onMouseUp`, `hitAt` or `layout`. The game: the UI is drawn off screen and redrawn at `uiRenderFPS`, default 60, range 10 to 120 (zombie.core.Core, options `uiRenderOffscreen` true and `uiRenderFPS` 10/120/60; `StartFrameUI` sets `uiRenderThisFrame`, and `UIManager.render` returns early without it). Pausing sets the time multiplier to 1, not 0 (SpeedControls.SetCurrentGameSpeed), so the UI keeps redrawing while the guide holds the game paused. Down and up are found in different updates (`Mouse.isButtonPressed` / `isButtonReleased` in UIManager.updateMouseButtons). So a click only gets through when no UI redraw falls between its down and its up: under about 17 ms at the default, which a hand does not do (a touchpad tap may).
  What still works, as the reader said: list rows and the spoiler bar act on the press itself (1513, 1515-1518); the controller; Escape and F1. QA passes because the scripts call `pressFoot` and `pressRow` themselves (ZeDUI/tools/qa/rt_inventory.lua:1690, archive/zedqa_guide82.lua:178), never down then up a frame apart.
  Who meets it: the Simple look of the guide (ZeD setup's Survival guide: Simple) and every player whose game is in Chinese, Japanese, Korean or Thai, who always get the window (W.useBook, 1707-1714). The book compares ids and is fine (ZeD_SurvivalGuideBook.lua:1864, 1941).
- Game check: one run shows it. `local w = ZeD.Guide.openWindow(0)`, then click Next with the real mouse: the topic does not change and the button never lights; RB on a controller does change it. By script, across two frames: tick 1 `local b = w._g.foot[3]; S0 = w.sel; w:onMouseDown(b.x + 2, b.y + 2)`; a tick later (after one drawn frame) `w:onMouseUp(b.x + 2, b.y + 2)`; `w.sel == S0` shows the click was thrown away. Calling both in the same tick does step the topic, so a check must wait a frame between them.
- Fix: keep ids, not tables.
  1514: `if h and h.foot then self._down = h.foot.id end`
  1528: `if down and h and h.foot and h.foot.id == down then self:pressFoot(h.foot) end`
  1257: `local hover = (not joy) and self._hover and self._hover.row and self._hover.row.id == r.id`
  1373: `local hot = self._hover and self._hover.spoil and self._hover.spoil.ti == sbar.ti`
  1415: `check.hover = (not joy) and self._hover and self._hover.foot and self._hover.foot.id == cf.id or false`
  1422: the same with `b.id`; 1423: `e.pressed = self._down == b.id`

### c40-X1 Messages window: a mouse click on any button does nothing (Mark all read, Copy, Delete, Open in Mods)
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_MessagesWindow.lua:758 (onMouseDown keeps `h.btn or h.foot`), 767-768 (onMouseUp `h.btn == down`, `h.foot == down`), 804 (`_hover`), 530, 536, 562, 576 (the draw); cause at 321 (layout `local g = { rows = {}, cards = {}, btns = {}, foot = {} }`), 180 and 225-266 (buildCards makes new button tables, once or twice a layout), 376-397 (new foot tables), 405 (`self._g = g`), 424 (prerender calls layout every drawn frame). The file is the same on main.
- Case: the same trace as B1. Press on Mark all read: `self._down = G1.foot[n]` (758); the frame is drawn, layout makes G2; release: `hitAt` gives `{ foot = G6.foot[n] }`, 768 is false, `pressFoot` never runs. The same at 767 for every card button (`g.btns` is rebuilt in buildCards). So by mouse nothing in the Messages window answers except picking a source in the list (757, on the press), the scrollbar, the wheel and the close box: Copy all and Copy on an error, Open in Mods, a ticket's, ban note's, invite's or notice's Open, Teleport, another mod's own buttons on its note (and a note's own Ok, MS.press at 693), the pop-ups checkbox, Delete with its Cancel and Delete answer (the question band's rects are `g.foot` too, 377-380), and Mark all read. Hover and the pressed look never show either (530, 536, 562, 576). Nothing stops it: same search as B1; `drawQuestionBand` and `drawBand` only draw. The controller works (onJoypadDown calls pressFoot and pressCard with the live tables, 913). QA passes because its scripts call `win:pressFoot` and `win:pressCard` directly (ZeDUI/tools/qa/rt_system.lua:1639, 1774-1796, zedqa_messages.lua:134).
  A side effect of the same habit: `b.label = btnLabel(tr("UI_ZeD_Msg_Copied"))` (636) is written on a table that is thrown away at the next frame, so "Copied" never shows, even with the controller.
- Game check: one run shows it. With any error or note in Messages (the Messages checks in ZeDUI/tools/qa/rt_system.lua make some), `ZeD.MessagesWindow.open(0)`, click Mark all read or Copy all with the real mouse: the count in the title stays and the clipboard is unchanged; the controller's A on the same button works. By script: `local w = ZeD.MessagesWindow.get(0); local b = w._g.foot[#w._g.foot]; w:onMouseDown(b.x + 2, b.y + 2)`, a drawn frame later `w:onMouseUp(b.x + 2, b.y + 2)`, then `ZeD.Messages.count()` is unchanged.
- Fix: give each button a key that survives a layout and compare keys. In buildCards' `place`: `for _, b in ipairs(cbtns) do g.btns[#g.btns + 1] = b; b.key = "b:" .. #g.btns end`; in layout after 397: `for _, b in ipairs(g.foot) do b.key = "f:" .. b.id end`. 758: `if h and (h.btn or h.foot) then self._down = (h.btn or h.foot).key end`. 767-768: `if down and h and h.btn and h.btn.key == down then self:pressCard(h.btn) end` and `if down and h and h.foot and h.foot.key == down then self:pressFoot(h.foot) end`. Draw: 530 `self._hover.btn and self._hover.btn.key == b.key`, 536 `self._down == b.key`, 562 `self._hover.foot and self._hover.foot.key == b.key`, 576 `self._down == b.key`. For "Copied": keep `self._copiedKey = b.key` in pressCard and show the word in buildCards while it matches (clear it when the source changes).

### c41-B1 Dying with a trade open leaves the game's trade guard on for the next character
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Trade.lua:418-421 (Session:update), :130-141 (finish), :145-152 (release),
  :62-67 (TR.get); ObjectCardTrade.lua:43-45 (onClose cancels only under _closingCard); ZeD_CharacterWindow.lua:8055-8063
  (death closes the World window with ZeD_WorldWindow.close, not closeObjectCard); game ISTradingUI.lua:6-8,
  ISWorldObjectContextMenu.lua:169-173, ISInventoryTransferAction.lua:44-48.
- Case: multiplayer, player index 0 has a ZeD trade open (stand-in visible in ISTradingUI.windows[1], TR.sessions[1].open
  = true) and dies. OnPlayerDeath closes the World window; that path never sets _closingCard, so def.onClose does not
  cancel. Every tick after that, Session:update returns at `if player:isDead() then return end` (self.player is the dead
  object, dead for good), so canOpen, release and reshow are never reached. The new character is a new object in the
  same slot: TR.get(new) is nil (s.player ~= player), so bringBack, TR.onEvent and the event router find nothing, and the
  router hands the other player's WindowWasClosed to vanilla's UpdateState, which only sets a message on the stand-in.
  ISTradingUI.GetUIForPlayer(new):isVisible() stays true: the world right-click menu shows only "Can't use ... while
  trading" and ISInventoryTransferAction:isValid returns false for every transfer (isClient). Nothing stops it: I found
  no OnPlayerDeath handler, no Safe "leave" (only when safe mode trips) and no other caller of cancel or endAll. It ends
  only when a new trade overwrites the slot, safe mode trips, or the player leaves the server. Vanilla has the same
  early return but its window stays on screen with Cancel; ZeD's card is gone.
- Game check: needs multiplayer and normally a second player (trade, die, respawn, right-click the ground, try to drop
  an item). One client may be able to stage it on a hosted game: `local p = getPlayer(); ZeD.Trade.open(p, p, false)`,
  die, respawn, then `ISTradingUI.windows[1]:isVisible()` and `ZeD.Trade.sessions[1].open` both true and the world menu
  blocked (staging not tried; in single player the session releases on its first tick because getPlayerByOnlineID is nil).
- Fix: in Session:update, `if player:isDead() then self:cancel(); return end`. finish runs before the send inside
  cancel, and tick already pcalls update, so a throw from tradingUISendUpdateState with a dead player cannot leave the
  slot held; a pcall around that one send in Session:cancel keeps the log clean.

### c41-B2 The shipped list of the game's Lua files is for 42.22; the game is 42.23
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_VanillaLua.lua:11 (build = "42.22", count = 1395); ZeD_ModFiles.lua:80-103
  (sameBuild, isGameFile); ZeD_MainMenuModsFiles.lua:115 and :309 ("game" is not switchable), :339, :424, :481 (the words);
  ZeD_ModPicks.lua:307-308.
- Case: I listed the installed game's media/lua (1398 .lua files) against the list (1395) and got the reader's diff
  exactly: 7 in the game and not in the list, 4 in the list and gone; no line starts client/player/. console.txt reads
  version=42.23.0, so sameBuild() is false ("42.23" ~= "42.22"). A mod file media/lua/client/ISUI/MyModPanel.lua:
  rel = client/isui/mymodpanel.lua is not in gameSet, the build differs, dir client/isui is in gameDirs, so isGameFile
  is true, fileState is "game", the row cannot be switched off and the tab says the game has a file of the same name in
  the same place, which is false. That holds for every mod file in a folder the game also has (ISUI, TimedActions and
  so on). The hole is real too but rare: a mod's client/Player/Player.lua passes as not the game's on 42.23, so its
  switch writes the do-nothing copy over a path the game ships. The working copy at mods/ZeD-UI still says 42.22.
- Game check: one run, main menu. Lua: `ZeD.ModFiles.sameBuild()` gives false and
  `ZeD.ModFiles.isGameFile("media/lua/client/ISUI/zz_not_a_game_file.lua")` gives true (should be false). Or open Mods,
  a mod with a file under client/ISUI or client/TimedActions, Files tab: the row carries the game tag and no switch.
- Fix: `python -I ZeDUI/tools/mods/vanilla_lua_index.py "<game folder>" 42.23`, ship the new ZeD_VanillaLua.lua on both
  lines, and add the build and file-list compare to the release test (ZeDUI/tools/qa/mods_files_sim.lua:167 already
  asks sameBuild in its sim; the release test needs it against the real game).

### c42-B1 The worn watch's alarm keys never tell the server
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Watch.lua:909-932 (ZeD_Watch:_act: "alarmtoggle" 924, "alarm" 925-928, "setup" 930, "setdn" 931), 430-441 (_alarmStep), 1133-1143 (_padTurn), 461-467 (W.act), 1046-1053 (onMouseDown), 1183 (onJoypadDown). The only sync calls in the mod: ZeD_Watch.lua:954 (the item card) and ZeD_Prompt.lua:547.
- Case: nothing stops it. Checked in the game's Java (javap AlarmClockClothing): setAlarmSet, setHour and setMinute only write fields (setAlarmSet also stops the ring locally); the packet SyncPlayerAlarmClock leaves only from syncAlarmClock_Player, and only when GameClient.client is true; the server changes its copy only in SyncPlayerAlarmClockPacket.processServer. The server's own update() is what rings (it adds the world sound and sends the ring to clients, update() offsets 80-87 and 157-193). So on a server: a found watch armed for 6:00 is "turned off" with the worn watch's ALARM key; the client's copy says off, the server's still says on; at 6:00 the server rings it, zombies hear it, and the ring is sent back to the client. The other way: an alarm armed on the wrist is unknown to the server (no world sound, and the server's copy is what is saved). No guard for a server in _act but for the speed keys (_setSpeed). The call is safe in single player (it does nothing when not a client; the game's own box calls it with no test, ISAlarmClockDialog.lua:98).
- Game check: not showable in a single-player run. On a hosted game (one PC is enough): wear a digital watch, arm it with the worn watch's ALARM key, leave and join again: the alarm is expected to be off again (the server never had it). Not run.
- Fix: one helper and five calls, then the card's own step can go:
  `local function _alarmSync(item) pcall(function() item:syncAlarmClock() end) end` above _alarmStep; call it at each of _alarmStep's three ends (after the pcall at 435, 439 and 440) and after the two setAlarmSet pcalls in _act (924 and 928). That covers the mouse, the pad, the belt's small watch and the card; then drop CARD_SYNC and line 954 (left in, it only sends twice).

### c42-B3 The watch shows the alarm at H:00 whatever its minutes
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_Watch.lua:288 (`rd.almTime = string.format("%d:00", alarmHour)`), the key at 244-249 (holds the hour only), 683 and 766 (the Lite clock reads rd.almTime), 863, 883, 981 (callers read getHour only). getMinute is called nowhere in ZeD_Watch.lua; ZeD_Prompt.lua:343 and 544-546 read and write the minute. PhysPx.lua:723, 773, 820, 866 draw almTime.
- Case: a digital watch, Set Alarm from the item's menu (ZeD's own prompt, minutes allowed), 6:30, on. The game rings at 6:30 (AlarmClockClothing.update compares alarmHour and alarmMinutes). The worn face reads "ALM 6:00", the Lite clock "Alarm 6:00", the item card's face the same. Nothing in between: _reading gets the hour as a number and formats ":00". One press of the watch's + or - then writes minute 0 (_alarmStep 435, 440) with no sign. Low B: the time shown is wrong by up to 50 minutes, the alarm itself still rings when set.
- Game check: one run. Wear Base.WristWatch_Left_DigitalBlack, then in the console: `local it = ZeD.Watch._wornWatch(getPlayer()); it:setHour(6); it:setMinute(30); it:setAlarmSet(true)`. The face reads ALM 6:00; right-click the watch, Set Alarm shows 6 and 30.
- Fix: _callOr is declared after _reading (296-303), so move `_invoke` and `_callOr` above line 233 first (a later local is nil there). Then in _reading: `local alarmMin = armed and (_callOr(item, "getMinute", 0) or 0) or 0`, add `and key[10] == alarmMin` to the test at 245-246 and `key[10] = alarmMin` at 250, and line 288 becomes `string.format("%d:%02d", alarmHour, alarmMin)`. Lines 683 and 766 follow (they read rd.almTime). The set mode can keep whole hours.

### c42-B4 The description count is in characters; Steam's limit is in bytes
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorkshopText.lua:32 (BB.LIMIT = 8000); the counts: ZeD_MainMenuWorkshop.lua:356 (blocker: `#self.desc > room`, this is the one that should stop the send), 776-780 (the form's count and its green or red mark), ZeD_MainMenuDescEdit.lua:508-512 (the editor's count, and "Use this description" off when over).
- Case: `#s` in the game's Lua is the count of 16-bit characters. A page of 5,000 Cyrillic letters: #desc = 5,000, room about 7,940, the mark is green, blocker() returns nil, the send goes; in UTF-8 it is 10,000 bytes. Steam's limit is in bytes by the project's own reference (Steamworks k_cchPublishedDocumentDescriptionMax, "the maximum size in bytes"; the release tools were moved to bytes on Dec 4 for it), and the code's own note at Workshop.lua:190-193 says Steam refuses the whole update past it (answer 8). No byte count exists in the three files. Not tried against Steam here: the byte rule rests on that reference, the count in characters is certain.
- Game check: the count, one run, no upload: main menu, Workshop, a folder picked, console: `local w = ZeD.MainMenu.root.workshopWin; w:setDescription(string.rep(string.char(233), 5000))` (the name of the menu table as the file has it, MM.root.workshopWin): the form shows 5,000 of about 7,940 with a green mark and no "too long" line, for a 10,000-byte text. Steam's refusal itself needs a real send: not to be shown.
- Fix: the reader's BB.bytes is right for the game's 16-bit characters (1 under 128, 2 under 2048 and for each surrogate half, else 3). Use it at Workshop.lua:356 and 776 and DescEdit.lua:508, kept per text (`if self._bytesOf ~= s then self._bytesOf, self._bytes = s, BB.bytes(s) end`) so the form does not walk 8,000 characters every frame; descRoom's `extra` can stay in characters (the game's added lines are plain ASCII).

### c43-B1 The saved width creeps one pixel on every open at some scales (1080p with Large text among them)
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:2954, 2968, 2981 (`w = T.px(wU)`, one rounding), set at 2987;
  the frame's test at 4915-4921 (three roundings); 4243 (`win._baseInvW = invW` runs after the restore at 4209, so the
  first frame always measures the restored width against the fresh-open width and stores `invW / T.scale`, a whole
  number of px). main: 2939, 2953, 2966, 4200, 4871-4875.
- Case: the fault is real, but the reader's list of where it shows is partly wrong. He left out ZeD.Scale.fitInvW
  (Scale.lua:111) and the 1 px allowance at 2881, which swallow the drift wherever the window opens at the fitting
  width. The drift per open is T.px(72) - 2 x T.px(36). Worked pairs (screen, text size, scale: px36 / px72):
  - 1920x1080, Small, 1.0: 36 / 72. 444, 444, 444. No drift.
  - 1920x1080, Large, 1.15: 41 / 83 (+1). Does not drift for an untouched window: the room is min(960, 1920 - 966)
    = 954, under 41 + 428 + 41 + 552 = 1062, so it opens at the fitting 278 units (41 + 320 + 41 = 402), the restore
    gives T.px(350) = 402, and 2881 saves 444 again. 402 on every open. The reader's 511, 512 never happen here. It
    drifts only for a window the player dragged narrower than 278 units: dragged to 250 units it goes 370, 371, 372 ...
    and stops at 402.
  - 1920x1080, Small, the game's font option at 16px, 0.85: 31 / 61 (-1). Drifts untouched: open 1 is 31 + 316 + 31 =
    378, saved w 444; open 2 T.px(444) = 377 against 378 expected, so `_baseInvW` = (377 - 62) / 0.85 = 370.59, saved
    442.59; open 3 T.px(442.59) = 376. One px narrower on every open, down to 231 px (the 200-unit floor) at open 148.
  - 2560x1080, Large, 1.15: no fitting (room 1274 over 1062). Drifts untouched: 510, 511, 512 ... to the half-screen
    cap 1280 at open 771. The same at 2560x1440 with a fixed UI scale of 1.0 and Large text.
  - 2560x1440, Small 1.3333 (48 / 96) and Large 1.5333 (55 / 110); 3840x2160, Small 2.0 and Large 2.3 (83 / 166);
    1280x720 and 1280x800, 0.75; fixed 1.25, 1.5, 1.75 with Small: no drift.
  - 2560x1600, Small, 1.4815: 53 / 107 (+1). Untouched steady at 561 (fitting). Dragged narrower than the fitting width:
    +1 per open up to it. 2560x1600, Large, 1.7037 (61 / 123): untouched steady at 756 (T.px(444) = 61 + 634 + 61),
    +1 per open after any resize by the player.
  - 3840x2160, fixed 1.75, Large, 2.0125: 72 / 145 (+1). Drifts untouched: 893, 894, 895 ...
  - 1600x900, Large, 0.9583: 35 / 69 (-1). Untouched steady (fitting); dragged under the fitting width: -1 per open.
  The window is built anew on every open (toggle), and the close saves at once (4129), so each press of the key is
  one step. Nothing between the restore and the first frame sets the width again (4827-4921 read; ZeD_Window has no
  setWidth of its own; the grid hug returns the width as it is for a list).
- The Character window's twin: the same fault, ZeD_CharacterWindow.lua:408, 423, 442 (`T.px(wU)`), kept at 458,
  tested at 5594-5600 (main 407, 422, 441, 5581). Its defaults come before its restore (4716, restore at 5154), which
  changes nothing in the sums: the same scales drift by the same px in the script. Its right edge is kept, so it grows
  or shrinks on the left (x 584, 583, 582 ...).
- Game check: one run. At 1920x1080 set the game's font size to 16px (or `ZeD.Scale.override = 0.85;
  ZeD.Scale.refresh()` and wait for the windows to come back). Open and close the World window ten times, a second
  apart, and print `getPlayer():getModData().ZeD_WinState.world.w` and the window's width after each: 444, 442.59,
  441.41 ... and 378, 377, 376 ... The Character window the same, by `.char.w`.
- Fix: as the reader wrote, at the three places: `w = T.px(CONTAINER_STRIP_W) + T.px(wU - CONTAINER_STRIP_W -
  ACTION_TAB_STRIP_W) + T.px(ACTION_TAB_STRIP_W)`. In the script that leaves no World case moving (0 of 1,225). For the
  Character window the same change alone is not enough: its x is rounded apart from its width, and it then walks 1 px
  sideways per open (363 of 1,225 cases). There also set `x = keptEdge - w` right after keptEdge (417): 0 of 1,225 move.

### c43-B2 Bodies and car boxes are never opened up by ZeD's own scan, so a fresh corpse can show only its clothes
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WorldWindow.lua:3186-3223 (bodies), 3108-3144 (seated), 3303-3344 (car parts on
  foot); the only explore step in all of v12 is 3289-3296 (furniture). main: 3161 on, one explore step at 3263.
- Case: checked in the game's classes. IsoDeadBody's constructor sets the body's container explored only for a
  player or a reanimated player (javap -c, offsets 747-801), so a zombie's body starts unexplored; IsoZombie has no
  call to ItemPickerJava; ItemPickerJava.fillContainer has the inventorymale / inventoryfemale and outfit branch. So
  the rolled loot arrives at the first explore. The game's page explores every body and car part it lists
  (ISInventoryPage.lua:1511, called at 1589, 1613, 1725, 1759, 1772). With ZeD its pages are hidden by setVisible(false)
  (ZeD_CharacterWindow.lua:4521-4522): update still runs and refreshes on a new facing or square (498-507), but the
  refresh after OnContainerUpdate sits in prerender (694-697), which a hidden page never runs. ZeD calls no
  refreshBackpacks itself. Trace: kill a zombie beside you and stand still; the body forms after the last turn; ZeD lists
  it within half a second (7472) with what it wore only; the rolled items (and on a client the server's) come after the
  next turn to another of the eight directions or the next square. A step away from the body takes it out of the
  game's 3x3 and it stays unexplored.
- Game check: one run. Stand still, spawn a zombie on the next square and kill it without turning. When the World
  window lists the body, read `sq:getStaticMovingObjects():get(0):getContainer():isExplored()`: false with ZeD's
  windows, true at once with the game's own page on show (safe mode). Turn once: it becomes true and rolled items may
  appear (many zombies roll nothing, so the flag is the proof).
- Fix: the reader's helper: `function ZeD_WorldWindow._explore(c, po) if c and not c:isExplored() then if isClient()
  then c:requestServerItemsForContainer() else ItemPicker.fillContainer(c, po) end; c:setExplored(true) end end`,
  called for the body's container at 3211, for each part's container in the seated and on-foot branches, and in place
  of 3289-3296.

### c44-B2 While the game is paused the input mode never updates, so A, X, Y and the bumpers can be dead for the whole pause
  CONFIRMED  grade B  lines: both
- Where: Input/InputModeDetector.lua:461 (`Events.OnTick.Add(onTick)`, its only driver), read by
  Input/FocusManager.lua:3190 on the paused frames (:3373-3378); ZeD_PausedLook.lua:217-232 lets the presses through
- Case: single player, pad bound to player 1, the pair open with the Character window holding the pad. He clicks
  something with the mouse while playing: next OnTick the mode is "kbm" (the window keeps the pad, :3470-3473 only
  hides the marks). He pauses (clock or key). From here OnTick never fires, so the detector never runs again and the
  mode stays "kbm" for the whole pause. He picks up the pad: the D-pad and B act (they do not wait for the tick), but
  LB arms bHeld in dispatchJoypadDown and the paused _onTick, later in the same OnRenderTick, reads "kbm" and
  _dropHolds clears it; the same for A, X and Y on every paused frame. Tabs do not turn, Y does not hide or open the
  pair, A does nothing on the tab strip and the bags, until play resumes. Narrower than the reader says in one way:
  it needs the mode to be "kbm" (or "unknown") on the last tick before the pause, so a player who only uses the pad
  never meets it; a player who mixes touch or mouse with the pad (the Deck) does. The reader's "other way round" is
  right too: a click or key made during a pause is only counted on the first tick after it (the flags are set from
  OnRenderTick and OnKeyPressed, cleared only in onTick), so the mode turns to "kbm" at the moment of unpausing; its
  "B1 then eats the next press" is not (see B1).
- Game check: one run shows the frozen mode, no pad needed: without the QA mode lock, `ZeD.Input.Detector.setLockedMode("gamepad")`,
  wait a tick, `setLockedMode(nil)`; set speed 0; click the mouse; `ZeD.Input.Detector.getMode()` still says
  "gamepad" seconds later and the console's "[ZeD.Input] mode: gamepad -> kbm" line only appears on the first tick
  after speed 1. The dead buttons themselves need a real pad (mode "kbm", pause, press LB on the Character window).
- Fix: InputModeDetector.lua:461 -> `(Events.OnTickEvenPaused or Events.OnTick).Add(onTick)`. OnTickEvenPaused fires
  from logic() every frame, paused or not, so the detector runs before the game hands the press over and before
  FocusManager's paused tick. (Adding the detector to OnRenderTick instead would not do: FocusManager's paused
  handler is added first and would still drop the first press of each switch.)

### c44-B6 A quick note is never written on a server or a hosted game: ZeD_WriteNoteAction lives in client/ only
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ZeD_WriteNoteAction.lua:160 (`function ZeD_WriteNoteAction:complete() return true end`), class at :112
- Case: checked in the jar. LuaTimedActionNew's constructor sets useCustomRemoteTimedActionSync only when the class
  has no `complete`; this class has one, so on a client start() calls ActionManager.createNetTimedAction and waits for
  the server. The server runs shared and server Lua only (GameServer: LoadDirBase("client", true) is checksum only,
  RunLua skipped), so NetTimedAction.parse finds no class ZeD_WriteNoteAction (getLuaClassDerivedFrom returns null,
  action = null) and NetTimedActionPacket.processServer answers Reject; the client's update() sees isRejected and
  calls forceStop. Player on any server or hosted game: quick note in the Journal tab or the log box's "Into"
  (ZeD_JournalReaders.lua:776, :1179): the book opens, closes at once, nothing is written, onDone never runs. The
  project already met this exact fault and wrote it down at CookingTab.lua:668-675 (ZeD_CookAdd: "the server does not
  know it and the add stops at once"; the cure there is "client only, no complete(), like ZeDOpenCardAction").
  Single player is fine.
- Game check: not in a single player run; one Host game run shows it (no second player): write a quick note, the page stays blank.
- Fix: delete line 160. With no `complete` the action runs on the client as ZeDOpenCardAction does; perform already
  writes the page and calls syncItemFields, the way the game's own write window does (addPage on the client, then
  ISWriteSomething:stop's syncItemFields).

### c46-B2 With large text, the Lifestyle note ZeD re-sizes is scaled a second time by the mod and moves back up toward the watch
  CONFIRMED, and worse than written  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua:392-403 (fitNote; :399 `o.font = font`), :405-414
- Case: 1440p or 4K with the game's font size on automatic (or the 26, 33 or 38 px size at any resolution). ZeD's own Medium face is then 28, 41 or 55 px high
  (media/fonts/EN/2x, 3x, 4x/stat.fnt, tallest letter), 28 / 23 = 1.22, so the mod's LSUIScale.active() (NEW client/ISUI/LSUIScale.lua:51) is true.
  At 1080p it stays off (14 px) and nothing is wrong. ZeD gives the note T.fontF5, which is the distance-field face in UIFont.Cred2 (Tokens.lua:395-401,
  baked at 64 px, drawn small only because Overrides/TextScale.lua zooms ISUIElement:drawText). LSNote:initialise now calls LSUIScale.prep(self.Header)
  (LSNote.lua:72), which swaps the text panel's drawText for one that calls ISUIElement.drawTextZoomed (LSUIScale.lua:224-227). ZeD does not
  wrap drawTextZoomed (grep: no override), and LSUIScale.tz gives z = 1, then z = the factor, for a font it does not know. So the letters draw at
  64 px x 1.22 to 2.39 = 78 to 153 px, while the line places were measured at ZeD's real size (18 px at 4K): lines on top of each other, cut off by the note's edge. The note cannot be read.
  The reader's part is true too: attach (LSNote.lua:117) then grows the note by the factor and moves it up by half the growth, back over the watch.
  The note's ? window (LSNote.lua:34-39) gets the same font through zoomRich, so the tutorial text is as large.
  It only shows when the mod's own note shows: Messages option off, any safe mode on (ZeD_Messages.lua:54-58), or "Lifestyle" allowed to pop up in Messages.
- Game check: yes, one run. 4K or font size 26 px, Lifestyle on, `ZeD.Messages.setPopups(ZeD.ModSupport.Lifestyle.modName(), true)`, then
  `LSNoteMng.addToQueue(getCore():getScreenWidth()-400, 200, 300, 50, {getPlayer(), "Your Music skill is now level 3", "test", nil, 20, false, "Some help text"})`.
  Look at the size of the letters, then click ?. Put setPopups back to false.
- Fix: at the top of L.fitNote, when the mod scales its own note leave its font and size alone and only keep the watch rule after its attach:
  `if LSUIScale and LSUIScale.active and LSUIScale.active() then local init = o.initialise; o.initialise = function(s, ...) init(s, ...); local t = watchBottomOver(s:getX(), s:getWidth()); if t and s:getY() < t then s:setY(t) end end; return end`.

### c47-B1 Mask Filter Indicator: in split screen the second player's mask box opens a menu that acts on player one
  CONFIRMED  grade B  lines: both
- Where: ModSupport/MaskFilterIndicator.lua:156-164 (S.state takes only p), :186-197 (S.menu); ZeD_Belt.lua:1094 (state asked
  for every belt), :1125 (menu), :3329-3334 (pad), :3071 and :3097 (mouse); mod 3832759095
  MaskFilterIndicatorHUD.lua:25-56. main has the same file byte for byte and the same belt lines (main ZeD_Belt.lua:1083, :1114).
- Case: split screen, player two (number 1) wears a gas mask. ZeD_Belt.lua:3434-3447 makes a belt per local player; player
  two's belt calls S.state(p2, 1), which ignores the 1 and returns a state, so the box shows. A on it runs
  S.menu(1, st, x, y, true) -> H.onRightMouseUp({ mask = p2's mask, cfg }, 0, 0). The mod's handler uses
  getSpecificPlayer(0) and ISContextMenu.get(0, getMouseX(), getMouseY()): player one's menu opens at the mouse, and each
  entry is addOption(label, player one, MaskFilterIndicator.unequipMask / toggleActivated / performSwap). S.menu then returns
  getPlayerContextMenu(1), a different menu that was never filled or shown; the belt puts player two's pad on it
  (ISContextMenu:onJoypadDown does nothing on a hidden menu, B gives the belt back). Result: player two gets no menu;
  a stray menu sits at the mouse, and picking "Take off mask" there runs unequipMask(player one), which takes off player
  one's own mask if they wear one (nothing happens if they do not). The same from a mouse click on player two's box.
  Nothing stops it: no player check in S.state, S.menu or the mod. Graded B (a box whose menu does not work for its
  player); the wrong-mask part needs someone to pick from the stray menu.
- Game check: not showable in one run as play (needs a second local player). By Lua with the mod on and a mask worn:
  `local S = ZeD.ModSupport.MaskFilterIndicator; print(S.state(getSpecificPlayer(0), 1))` prints a table today and must
  print nil after the fix.
- Fix: follow the mod (first player only):
  `function S.state(p, playerNum) if not p then return nil end; if (playerNum or p:getPlayerNum() or 0) ~= 0 then return nil end ...`
  (the dash's `S.state(chr)` then goes by chr:getPlayerNum()).

### c48-B1 SPNCC first look: the game is paused, so ZeD's paused glass covers the tab and Save cannot be pressed
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/ModSupport/SPNCC.lua:1221-1232 (wrapper; pause at :1229, pause() at :207-214);
  42/media/lua/client/ZeD/ZeD_PausedLook.lua:42-47 (PL.on), :61-69 (PL.blocks), :141-156 (the glass eats presses),
  :278-296 (frameFor, glass put back on top when the child count changes).
- Case: single player, a save from before the mod was added. 200 updates after the player is made the mod calls
  OpenCharacterCustomisationWindow(player, true) (its FaceManager/PlayerJoin.lua:59). ZeD's wrapper sets S.first,
  calls SpeedControls:SetCurrentGameSpeed(0) and opens the Appearance tab. The game's getGameSpeed() is
  SpeedControls.getCurrentGameSpeed() (javap of LuaManager.GlobalObject), so PL.on() is true on the next frame:
  the page glass covers the drawer (PL.rect is the whole body left of the item list), eats left, right and double
  presses, and is re-added above the tab's 3D tiles. PL.blocks returns true for the pad's A (the tab's stops are
  not in FREE_ZONES). Nothing exempts this tab: no mention of SPNCC or .first in ZeD_PausedLook.lua or
  FocusManager.lua; the only exemptions are the tour (:44) and the studio camera button. Save cannot be pressed
  until the player un-pauses by hand (then it works, S.first stays true). Multiplayer has no pause, so not there.
  QA's zedqa_spncc.lua presses Save with e.onActivate (:131), which goes around the glass and PL.blocks, so it passes.
- Game check: one run. Single player with the mod on, then in Lua
  `require("CharacterCustomisation/FaceManager_Shared").OpenCharacterCustomisationWindow(getPlayer(), true)`.
  Look for the veil and the paused line over the Appearance tab; click Save with the mouse: nothing happens and
  getGameSpeed() stays 0.
- Fix: smallest, in PL.on() after the tour line:
  `local sp = ZeD.ModSupport and ZeD.ModSupport.SPNCC; if sp and sp.first == true then return false end`.
  That frees every tab while the first look is up (as the tour does). Narrower, if other tabs should stay held:
  add `and w._activeTab == "appearance"` and test it in PL.frameFor (skip the page glass) and PL.blocks only.
  Add one real click on Save to the QA script.

### c48-B2 SPNCC: the mod's window is swallowed when ZeD's Character window cannot open
  CONFIRMED  grade B  lines: both
- Where: SPNCC.lua:1221-1232 (wrapper), :1188-1191 (S.openTab); ZeD_CharacterWindow.lua toggle (:4621 on; the
  windowsFor return and `if ZeD.Safe.on("windows") then return end` at :4643; main has the same line at :4630);
  SafeMode.lua:138-151 (on() with no name is false while only one screen is given back).
- Case: ZeD setup, Windows screen given back to the game. The game's info screen shows the mod's Change button;
  pressing it runs the mod's customisationMenu, which calls the wrapper with (player, false). Safe.on() is false,
  the data exists, so the wrapper does not call the original: S.openTab(0) calls toggle(0), which returns at the
  Safe.on("windows") line; the tick finds no window for 60 frames and removes itself; the wrapper returns nil and
  the mod's caller returns at `if not self.CharCustomWindow then return end`. Nothing opens. The first look goes
  the same way: paused for a frame, watchFirst un-pauses, the mod's window never shows, hasCustomised stays false.
  A split-screen player without ZeD windows (windowsFor false) pressing Change gets the same.
- Game check: one run. ZeD setup: Windows to the game's own. Open the game's Character info, press the mod's
  Change button: nothing opens. Or the Lua call from B1: no window of either kind.
- Fix: widen the wrapper's first test:
  `local pn = player and player:getPlayerNum()`
  `if not player or (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows")) or not ZeD.windowsFor(pn) or not player:getModData().SPNCharCustom then return orig(player, hideCancelButton) end`
  (on("windows") is also true in full safe mode).

### c48-B3 SPNCC in multiplayer: after Save the tab goes back to the old picks, and the next Save undoes the first
  CONFIRMED  grade B  lines: both
- Where: SPNCC.lua:216-238 (save: sendClientCommand at :233, picks cleared at :235), :163-168 (refresh, the only
  re-reads), :123-130 (readPicks).
- Case: on a server, pick face B over face A and press Save. The client sends "SetCustomisation" and clears
  st.face and st.savedKey. On the next frame refresh reads player:getModData().SPNCharCustom, which is still the
  old table (the mod's server answers with "SetPlayerModData" a round trip later, its CustomisationManager.lua and
  client ServerCommands.lua:11-16), so st.face = A and savedKey = key(A). Nothing reads again: both re-reads are
  guarded by `if not st.face` and `if not st.savedKey`. The tab shows A as picked and saved, and the big figure
  (built from st picks) shows A while the character wears B. Tick one detail and Save: the data sent carries face
  A, which undoes the first save. Reopening the window cures it (the state lives on the window).
- Game check: not showable in a single-player run; needs a hosted or dedicated server (one player is enough).
- Fix: in save(), keep the picks on a client:
  `if isClient() then st.savedKey = picksKey(st); st.previewKey = nil else st.face, st.savedKey, st.previewKey = nil, nil, nil end`

### c50-B2 Hiding the left column drops two things the game draws from it: the Place Item key help and the Display FPS text
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/client/ZeD/Overrides/Belt.lua:113-127, called at :303
- Case: single player, no -debug, no other mod's button on the column. The column's children are all in COLUMN_OWN (game ISEquippedItem.initialise :725-985: safety, client, admin, war only if isClient(); debug and arf only under getDebug()/forceEnable, which is false), so at frame 30 columnForeignVisible is false and setVisible(false) runs. Java UIElement.render returns at its first test when isVisible() is false, before it calls the Lua "prerender" and "render". The only caller of drawPrompt in the game's Lua is ISEquippedItem.lua:285-288 (end of prerender); the only drawer of ISEquippedItem.text is :405-406 and its only maker renderFPS (:411, :414-423), both in render. Grep of v12 for drawPrompt, isPlace3DCursor, Place3DItem_, renderFPS, ISEquippedItem.text: Belt.lua only. Nothing shows the column again while the cursor is up.
  So: Place Item by mouse: the lines "Rotate (key)" and, on a table with more than one surface, "Surface (key)" never draw. Display FPS key: ISFPS.start goes true, the text block (FPS, CPU and GPU times) never draws.
  Not affected: multiplayer, -debug, the Tutorial, safe mode, a mod that adds a button to the column (_zedColKeep), a controller (drawPrompt returns for a pad).
- Game check: yes, but only without -debug (whole_run.py --nodebug). Load a save, wait 2 seconds, right-click an item, Place item: no key lines at the bottom right. Press the Display FPS key: no text at the top left. Same two steps with ZeD's safe mode on show both.
- Fix: in an element that stays up (the belt's HUD, drawn in screen coordinates): `local c = getCell():getDrag(pn); if c and c.isPlace3DCursor then c:drawPrompt(pn, el) end`, and for player 1 `ISEquippedItem.renderFPS(el); if ISEquippedItem.text then el:drawText(ISEquippedItem.text, 0, 0, 1, 1, 1, 1, UIFont.Medium) end`, both only while the column has _zedColHidden. (drawPrompt gives screen coordinates, so subtract the element's own x and y if it is not at 0, 0.)

### c51-B2 The log ring loses a busy account's newest lines while its older ones stay
  CONFIRMED  grade B  lines: both
- Where: 42/media/lua/server/ZeD/ZeD_ServerAdmin.lua:148-170 (ringSlot), written by Srv.actionStore :173-183. Same on main.
- Case: ring full (2000), account A holds 400 lines in slots 1 to 400, the pointer at 2000. A's next line: mine >= 400, so
  line 166 returns A's own oldest, slot 1, and the pointer does not move. The very next line from any other account advances
  the pointer to slot 1 and overwrites it. A's line lived for one line while A's lines in slots 2 to 400 stay. My own copy of
  the rule (2000 slots, share 400, 20 other accounts, 16,000 lines): with A writing 20 percent of the lines, 239 of A's 3,321
  lines were overwritten within 200 lines of being written, the soonest after 1; at 25 percent 240 of 4,101; at 10 percent
  none (A never reaches the share). It needs a ring that wraps while one account sits at its share, so a busy server and one
  account writing a fifth or more of the log (a staff member spawning or teleporting a lot, a player stripping owned cars at
  30 lines a minute). The container share (line 165, 100 lines) goes the same way. The ZeD log file keeps every line; only
  the Log view loses them. Nothing found that stops it.
- Game check: not in a single-player run. On a server's Lua: 400 lines by "A", 1600 by twenty other names, one more by "A"
  with a marker in its detail, one by another name (all through ZeD.Srv.action("admin", who, "t", nil, text)); then look for
  the marker in ZeD.Srv.A.md.log: it is gone and A's lines 2 to 400 are there.
- Fix: the reader's, in place of line 167 (in my copy it brought the early losses to 0 at every share tried):
  ```lua
  for _ = 1, AL.LOG_MAX do
      log.at = (log.at >= AL.LOG_MAX) and 1 or (log.at + 1)
      local l = log[log.at]
      if not l or (log.s or 0) - (l.s or 0) >= AL.LOG_MAX / 2 then break end
  end
  ```

### p6-B2 Draw On The Map: its tools do not come up on a paper map on stable, so the mod's Drawing Paper cannot be drawn on
  CONFIRMED  grade B  lines: stable only (fixed on 1.2)
- Where: main 42/media/lua/client/ZeD/ModSupport/DRAW_ON_MAP.lua:201 (`local X = { order = 20 }`), :116-117 (addDot writes to ZeD.MapNotes.api(), the world map's store); the gate is main MapsTabExt.lua:90 (`if not d.paper and E.onPaper(...) then return nil end`).
- Case: the mod's Drawing Paper is a real map item (Workshop 2804531012, scripts/papermap_item.txt: `item SheetPaperMap`, ItemType map, `Map = PaperMap`). Read Map opens it in ZeD's paper window (PaperMap.lua, byte for byte the same on both lines). There every hook of an extension without `paper = true` returns nil at MapsTabExt.lua:90, so X.button and X.row never draw: no Draw button, no Draw, Line, Erase row. ZeD's own symbol and note tools still write on the paper, so the reader's "no use with ZeD on" is a little strong; the mod's freehand drawing on its own paper is what is lost. Nothing found that stops it.
- Carry: main's DRAW_ON_MAP.lua is the same blob as the parent of c6c04805e, and the whole-file diff main to v12 is only that commit, so the 1.2 file copies over as it is. What it stands on is on main: the `paper` flag (MapsTabExt.lua:50, :90; MapsTabKey.lua:33 and YouAreHere.lua:106 already use it) and MapNotes.panelAPI (MapNotes.lua:107). Both parts are needed together: `paper = true` alone would put the strokes in the world map's store.
- Game check: one run on a 1.1.7 build with Draw On The Map on. `getPlayer():getInventory():AddItem("DrawOnTheMap.SheetPaperMap")`, Read Map on it, look at the map window's toolbar: no pencil (Draw) button after the inks. Same steps on 1.2: the button is there and a stroke stays on the paper.
- Fix: copy v12's ModSupport/DRAW_ON_MAP.lua to main (cherry-pick c6c04805e's one mod file).

