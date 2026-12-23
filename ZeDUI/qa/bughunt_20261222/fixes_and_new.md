# The third pass: fixes tried out, and new faults

The fixes were tried on copies of 1.2.3 and 1.1.7 in plain Lua with stand-ins, one at a time, not in the game. Where this file and another differ, this one is right. "As written" is the fix in mod_bugs_serious.md or mod_speed.md. Items marked done were fixed on Dec 22 before this file reached you; they are here for the record.

## Fixes

### c02-B1: right as written (done)

Proven by script. AnimalsTab.lua:729-740 is the same text on both lines.
- javap: DesignationZoneAnimal in the 42.23 jar has no fence method. Its 7-argument constructor and IsoGridSquare.flagForHotSave are there, and the game's own ISAddDesignationAnimalZoneUI no longer fences. No other file or tool names the method.
- I ran the real cancelZoneCreate and confirmZoneCreate in a harness (run/third/fix_1/t_c02.lua).
  - Before: it throws, the drawing stays active, the world menu stays off, there is no hot save and no refresh, and two presses make two zones.
  - After: one zone, the drawing is over, the world menu is back, the hot save flag lands on the right square and there is one refresh.
- Moving cancelZoneCreate up is safe. The coordinates are already in locals and cancel does not clear zc.z, which the hot save line reads afterwards.
- 'Move' means the old call at the end of the function goes. The guard form for 42.22 also compiles and passes.
- Both callers (:4085 mouse, :659 pad) need nothing else.

The code:

```lua
    local zone = DesignationZoneAnimal.new(zc.name, startX, startY, zc.z, endX, endY, true)
    cancelZoneCreate(win)

    -- Flag for hotsave (matches vanilla)
    local sq = getSquare(startX, startY, zc.z)
    if sq then sq:flagForHotSave() end

    -- Refresh alert poller to pick up the new zone
    AP().refreshCache(WPN(win))
end
```

### c13-B1: right as written (done)

Proven by script (MechTrailer.lua:1268 on 1.2.3, :1267 on main).
- I ran the real MechTrailer.lua with the real drawScrollbar, stamp, focusFor, Molecules.scrollBar and drawBand over stand-ins (run/third/fix_1/t_c13.lua).
  - Before: every frame throws 'attempt to compare nil with number' at the bar.
  - After: renderAnimal returns true and one bar draws.
  - A press low on the track scrolls the card to its end. The pad's follow brings a stop above the view back in.
  - The Open lid band draws and stamps its footer stop.
- This is the only call left with the old argument order. The three calls in MechanicsTab.lua are already right, and no other file uses MT._h. The bar key 'mech:animal' is new.
- The code after the bar ran clean in the harness, so there is no second fault behind it there. How the card looks in the game is not proven.

### c15-B1: right with a change (done)

ObjectCardFluid.lua is identical on both lines. The written fix compiles and stops the wrong container being emptied. I ran the real card, its real row functions and the frame's yes test (run/third/fix_1/t_c15.lua).
- Before: ask about the bottle, press From on the gas can, then Yes empties the gas can. After: nothing is emptied. A fresh wrapper of the same bottle still empties the bottle.
- The written fix breaks one case. A world container whose object the game rebuilt while the question was up (the case repin exists for) has a new fluid container. sameContainer(c, asked) is then false and Yes does nothing, with no message. Today that case works.
- The corrected form also accepts the pinned side when the pinned side was asked about. Every case in the harness is right with it, on both lines.
- The project's fluid and card sims give the same results before and after.

The code:

```lua
Above the empty verb in def.refresh:
    -- (the container the question names: Yes empties that one or nothing. A world container found again on its square
    -- (repin) is a new object, so that side is known by being the pinned one)
    local asked, askedPin = t.from, t.pinned ~= nil and t.from == t.pinned

The verb's run:
        run = function(p, tt)
            local c = tt.from
            if not c or chainBusy(tt, p) then return end
            if not (sameContainer(c, asked) or (askedPin and c == tt.pinned)) then return end
            local fc = c:getFluidContainer()
            if not fc:canPlayerEmpty() then return end
            track(tt, p, function()   -- (the rest as it is)

In drawRows:
                run = (r.canFrom) and function() card._confirm = nil; setSides(t, rr.c, t.into) end or nil })
                run = (r.canInto) and function() card._confirm = nil; setSides(t, t.from, rr.c) end or nil })
```

### c16-B1: right as written

Proven by script and bytecode.
- UIElement.isPointOver on a top-level element walks UIManager's list from the top and answers false when any visible element above holds the point. It honours maxDrawHeight. So pointerOn covers windows, prompts and ZeD's menus, and a rolled-up game window does not block. The game's own menu is parked at -100000 while ZeD's shows, so it never blocks the card.
- worldWin is declared at ObjectCards.lua:1014, before every use. ZeD_Window:pointerOn exists on main too (Organisms.lua:1797).
- I ran the real _pointer, updateHover, pointerOver and cardTakesKey (run/third/fix_1/t_c16.lua).
  - Before: a click on a window over the card runs Turn off, lights the hover and takes keys.
  - After: none of the three. A plain click still works. A press on a menu that is gone at release runs nothing. A scroll bar drag that passes under another window keeps going.
- Side effect: while the first-launch tour is up, its full-screen layer makes pointerOn false, so card clicks do nothing. The window's own close box already behaves that way.
- pointerOver() has no variable called 'inside', so its lines are written out below. The inside test comes first, so the list is only walked while the pointer is on the card.

The code:

```lua
In _pointer, after the 'local inside = ...' line:
    if inside then
        local win = worldWin(self.playerNum)
        if win and not win:pointerOn() then inside = false end
    end

In pointerOver(), the last line becomes:
    if not (mx >= 0 and my >= 0 and mx < self:getWidth() and my < self:getHeight()) then return false end
    local win = worldWin(self.playerNum)
    return not win or win:pointerOn()
```

### c10-B3: right with a change

_pointer is the same text on both lines. The written fix compiles and stops the two traces given (a window over Eat, the second click on More). I ran the real _pointer, leftDown, Detector.leftDown and updateActionStrip through 13 cases (run/third/fix_1/t_c10.lua). The written fix goes wrong in three ways:
1. It makes a new fault. Atoms.covered measures a window by getHeight, but a collapsed ISCollapsableWindow keeps its full height and only sets maxDrawHeight (ISCollapsableWindow.lua:243-244). The unseen body of a rolled-up game window would make the card dead to clicks. Today that click works.
2. It misses the drag cause. A button held from elsewhere and let go over Eat, a mark, a fold or a dock still runs it. Setting '_foldWasDown = down and overAFold' only makes folds behave like the other controls, which accept a press that began anywhere.
3. The tap latch survives the block. A one-frame tap on a menu opened about 80 ms before still opens a second menu.
The corrected form asks the window's own picking (pointerOn, as c16-B1 does) and takes only presses that began on the card. It passes all of those cases on both lines. One made-up case still fails with either form: a box that closes itself on the press-down. I did not find one in the files I read. The two leftDown lines keep their text because perf_mode_292_sim checks for it. The project's related sims give the same results before and after.

The code:

```lua
At the top of _pointer, after the item check:
    -- A press is the card's only when it began on the card with nothing over it: a window, a prompt or a menu standing
    -- there takes it (the engine's own picking, as the window's close box asks), and so does the list a drag began in.
    local win  = ZeD.Atoms.windowOf(self)
    local held = leftDown(self, "_tapSeen")
    local lx, ly = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local on = lx >= 0 and ly >= 0 and lx < self:getWidth() and ly < self:getHeight()
        and not (win and win.pointerOn and not win:pointerOn())
    if held and self._ptrDown == false then self._ptrOwn = on end
    if not held then self._ptrDown = false elseif self._ptrDown == false then self._ptrDown = true end
    if not on or (held and not self._ptrOwn) then
        self._backWasDown, self._nameWasDown, self._cancelWasDown, self._headerVerbWasDown = false, false, false, false
        self.toggleWasDown, self.verbWasDown, self._moreWasDown, self._foldWasDown = false, false, false, false
        self._zoneDockWasDown, self._makeWasDown, self._watchWasDown, self._markWasDown = false, false, false, nil
        self.toggleHover, self.verbHover = nil, nil
        -- (a tap on what stood over the card is not read later as one on the card)
        self._tapSeenA, self._tapSeenB = nil, nil
        if not on then self._tapSeen = nil end
        local sb = self._sb
        if sb and sb.visible then
            if sb.dragging then sb:handleMouseMove(ly - sb.y)
            else sb.upHover, sb.downHover, sb.thumbHover = false, false, false end
        end
        return
    end

Before the fold loop:
    local overFold, overDock = false, false
In the fold loop, right after its inRect is worked out:
            if inRect then overFold = true end
In the dock loop, the same place:
            if inRect then overDock = true end
The two lines after the loops:
    self._foldWasDown = down and overFold
    self._zoneDockWasDown = down and overDock
```

### c50-B4: right with a change

I ran the whole real Prompts.lua, the real world menu block of ContextMenu.lua and Neat Building's own patch file (run/third/fix_1/t_c50.lua). Results on main are the same as on 1.2.3. The code fixed is the same on both lines, though ContextMenu.lua's line numbers differ. The written fix ends the loop for the prompts, but:
1. It misses a second call. ContextMenu.lua:231 (safe mode on) also calls origWorldCreateMenu. Guarding only the call at :236 leaves every right-click looping in safe mode with Neat Building and SaucedCarts.
2. On re-entry it jumps to the game's own function and drops the mod in between. With Neat Building and SaucedCarts, right-clicking while placing a build opens a menu that Neat Building means to stop. With Neat Rocco and Hardship: Bonds, Rocco's wrapper is lost in safe mode and for subclasses.
3. ZeD's own work after the menu (the drag cancel test, the anchor) runs twice per click.
Also proven: SafeMode's note goes through _zedOrigNew, which rewrap repoints at the mod's wrapper. So with Hardship: Bonds the note at a safe mode trip loops too. The corrected form leaves _zedOrigNew as the game's own function, as SafeMode's comment says it is.
The corrected form keeps the functions ZeD stepped over and goes one lower each time round. Both mods still run, an error still passes through and leaves nothing stuck, and a wrapper set again 50 times still runs once. The project's prompt, menu and safe mode sims give the same results before and after.

The code:

```lua
Prompts.lua, in hookNew, the _zedSetOrig line becomes:
    -- (a mod that wraps the usual way holds ZeD's function, so calling its wrapper comes back here: each time round
    -- the one below answers, the game's own last. Without it the two called each other without end.)
    local under, depth = { orig }, 0
    cls._zedSetOrig = function(f)
        for i = #under, 1, -1 do
            if under[i] == f then for k = #under, i + 1, -1 do under[k] = nil end; return end
        end
        under[#under + 1] = f
    end
    local function callUnder(self, ...)
        local f = under[math.max(1, #under - depth)]
        depth = depth + 1
        local ok, o = pcall(f, self, ...)
        depth = depth - 1
        if not ok then error(o, 0) end
        return o
    end
Both 'return orig(self, ...)' in _zedPromptNew become 'return callUnder(self, ...)'.

ContextMenu.lua, 'local origWorldCreateMenu = V.worldCreateMenu' becomes:
-- (the ones under ZeD's, the first at the bottom: a mod that wraps the usual way holds ZeD's function, so its wrapper
-- comes back here, and each time round the one below answers)
local worldUnder, worldDepth = { V.worldCreateMenu }, 0
local function origWorldCreateMenu(player, worldobjects, x, y, test)
    local f = worldUnder[math.max(1, #worldUnder - worldDepth)]
    worldDepth = worldDepth + 1
    local ok, menu = pcall(f, player, worldobjects, x, y, test)
    worldDepth = worldDepth - 1
    if not ok then error(menu, 0) end
    return menu
end
The first line of createMenu:
    if worldDepth > 0 or ZeD.Safe.on() then return origWorldCreateMenu(player, worldobjects, x, y, test) end
In backOnTop, 'origWorldCreateMenu = W.createMenu' becomes:
        local f = W.createMenu
        for i = #worldUnder, 1, -1 do
            if worldUnder[i] == f then for k = #worldUnder, i + 1, -1 do worldUnder[k] = nil end; f = nil; break end
        end
        if f then worldUnder[#worldUnder + 1] = f end
```

### c38-B1: right as written (done)

Two lines in ZeD_Reader.lua: 889 becomes `if not self.readOnly then` and 1093 becomes `local canDone = not self.readOnly`. The file is byte for byte the same on both lines; it compiles under Lua 5.1. I ran the real ZeD_Reader.lua in a stand-in. Before: type abc, Lock, Done leaves page 1 nil and the notebook locked. After: page 1 = abc and the lock is kept, also for a lock-on-write item. Reopening your own locked notebook and pressing Done changes nothing. A notebook locked by someone else is still not written, because readOnly covers it. Java's Literature.addPage and setLockedBy have no lock test, and endWriting clears the action, whose stop calls syncItemFields after the pages are written, so the order is right. Leave the two setEditable lines as they are. Back after Lock still throws the text away, as the game's own Cancel does. So the game check must press Done (now shown), not Back; the step written in the entry ("click Back") would still give an empty page after the fix. All 34 repo sims that touch the changed files gave the same result with and without all of my fixes together on 1.2. On main, 27 of them were compared, also the same.

### c38-B2: right with a change (done)

The guard is right and stops the loss. In the stand-in, the unfixed openPrint returned true and turned the reader to print mode while a notebook was being written. With the guard, openPrint and openPrintId both return false, the reader stays in notebook mode, Done writes abc, and both open normally once the notebook is closed. What it leaves: neither player-facing caller acts on the false (ZeD_JournalReaders.lua:516-518 ignores it, MapsTab.lua:1066 and 2565 ignore FlyerMap's answer). Open full therefore stays lit and does nothing while a notebook is open, also one opened only to read. Grey the button in that case. The map pin can stay as it is (a silent click). Compiles and runs; same code on main.

The code:

```lua
ZeD_Reader.lua, directly above `local function show(win)`:
```lua
--- a notebook is open in this player's reader (its page is not a print's to take)
function R.notebookUp(playerObj)
    local win = playerObj and R.windows[playerObj:getPlayerNum()]
    return win ~= nil and win.mode == "notebook" and win:getIsVisible() or false
end
```
R.openPrint, before `win:setPrint(item)`, and R.openPrintId, before `win:setPrintMedia(P.ofId(id))`:
```lua
    if win.mode == "notebook" and win:getIsVisible() then return false end
```
ZeD_JournalReaders.lua:518, the paper's Open full:
```lua
            end, "default", { cancel = back, disabled = ZeD.Reader.notebookUp(p) })
```
```

### c29-B1 (with p5-B1): right with a change

Use p5's way (GameFile.KEYS_B42), not c29's saveKeys. As written, p5's fix breaks the keyboard map: it has modsOf (line 81) read through readLines(), but readLines is a local declared at line 177, so modsOf calls a nil global. I ran it: "attempt to call global 'readLines' (a nil value)". modsOf is called from the window's draw for every action that has a key, so the map would throw each frame. The fix is to move gameKeys and readLines above modsOf. With that, the stand-in shows: before, the game's file keeps Shout=key:16 and a restart gives 16; after, the game's file has key:35 with the other lines kept, a restart gives 35, a Shift+ set in the game's Options shows on the map, and Reset writes the game's file. The 42.22 path (no GameFile) still works. From the jar: GameFile.lines() returns a List (empty when the file is missing), writer() returns the same LuaFileWriter, exists() is there, the class is UsedFromLua and exposed, and neither lines() nor writer() has a caller check. Why not saveKeys: it first calls reinitKeyMaps, which empties every binding, then puts back only what is in MainOptions.keyText. Any binding missing from that list is dead for the session, and an error half way leaves the player's key file cut short. The QA side is wider than rt_kbmap.lua. kbmap_set.lua:26 and kbmap_check.lua (readAll) also read keysB42.ini by getFileReader, which prefers the old copy in mod_storage. With that copy present, the restart check would fail after a correct fix. bx_menu.lua and mu_opt.lua read, compare and put back the same wrong copy.

The code:

```lua
ZeD_KeyboardMap.lua. Delete the old readLines at 177-187 and put this above `local _modsAt, _mods = -1, {}` (line 80):
```lua
-- (the game's own key file: 42.23 gives a mod its own copy of any file it opens by name, which the game never
-- reads, so its GameFile is used; 42.22 has none and the name is enough)
local function gameKeys() return (GameFile and GameFile.KEYS_B42) or nil end
local function readLines()
    local gf = gameKeys()
    if gf then
        local lines = {}
        pcall(function() local L = gf:lines(); for i = 0, L:size() - 1 do lines[#lines + 1] = L:get(i) end end)
        return (#lines > 0) and lines or nil
    end
    local ok, r = pcall(function() return ZeD.Compat.fileReader(KM.FILE) end)
    if not (ok and r) then return nil end
    local lines = {}
    pcall(function()
        local l = r:readLine()
        while l do lines[#lines + 1] = l; l = r:readLine() end
    end)
    pcall(function() r:close() end)
    return (#lines > 0) and lines or nil
end
```
In modsOf, everything from `local ok, r = pcall(...)` to the end of its `if ok and r then ... end` becomes:
```lua
        for _, l in ipairs(readLines() or {}) do
            local n, rest = l:match("^([^=]+)=(.*)$")
            if n then
                local p = ""
                if rest:find("ctrl:true", 1, true) then p = p .. "Ctrl+" end
                if rest:find("shift:true", 1, true) then p = p .. "Shift+" end
                if rest:find("alt:true", 1, true) then p = p .. "Alt+" end
                if p ~= "" then _mods[n] = p end
            end
        end
```
In writeLines, the first line becomes:
```lua
    local gf = gameKeys()
    local ok, w = pcall(function() if gf then return gf:writer() end return ZeD.Compat.fileWriter(KM.FILE) end)
```
KM.setKey and KM.resetAll need no change.

QA scripts: every read or write of keysB42.ini (rt_kbmap.lua H.readLines and H.writeLines, kbmap_set.lua lines(), kbmap_check.lua readAll, bx_menu.lua and mu_opt.lua K.readLines and K.writeLines for that name) goes through the game's file:
```lua
-- read
local gf = GameFile and GameFile.KEYS_B42
if gf then
    if not gf:exists() then return nil end
    local t, L = {}, gf:lines()
    for i = 0, L:size() - 1 do t[#t + 1] = L:get(i) end
    return t
end
-- write
local w = (GameFile and GameFile.KEYS_B42) and GameFile.KEYS_B42:writer() or getFileWriter(FILE, true, false)
```
Add to rt_kbmap: after setKey, `pcall(MainOptions.loadKeys)` and then `getCore():getKey(S.name) == S.new`.
```

### c40-B1: right as written (done)

All seven lines applied exactly as written; it compiles and the file is the same on main. I ran the real ZeD_SurvivalGuide.lua (its own layout, prerender, hitAt and mouse handlers; buildTopic stood in) with a drawn frame between press and release. Before: Next does nothing, no pressed look, no hover, and the start-up box does not change. After: Next moves t1 to t2 with the pressed look and hover, the start-up box toggles, a press on Next released on Previous does nothing, and section and topic rows show their hover and help. The ids are safe keys: foot ids are unique, section rows are "s:<id>", and the spoiler bar carries ti (line 991). The controller path calls pressFoot with the live table and is not touched. The spoiler bar's hover line was compiled but not checked in the run.

### c40-X1: right with a change (done)

As written it compiles and works for a normal click: Mark all read, pop-ups, a note's second button, Delete with its answer, and Copy all answered in the stand-in where the original did nothing. One flaw: the card key is a position ("b:1"). New notes go in at the top of the list (ZeD_Messages.lua:201, 416) and the newest error place moves to the front (616). A note that lands between press and release puts its own button under the pointer with the same key. I ran that case: the written fix pressed the new note's button ("press NEW 1"), which the player never saw. For an invite or a teleport note that is a wrong action, though rare. A position key would also put "Copied" on the wrong card when a new error arrives. Comparing what the button stands for (its line or its error place, plus its number on the card) fixes both. In the same run the slid-in note was not pressed, and Copied stayed on its own card after a new error on top. The code is the same on main and ran there too.

The code:

```lua
ZeD_MessagesWindow.lua, above `function ZeD_MessagesWindow:buildCards`:
```lua
-- (layout makes every button anew each frame: two are the same when they stand for the same thing. A card's button
-- is its line, or its error's place, and its number on the card; the band's has an id)
local function sameBtn(a, b)
    return a ~= nil and b ~= nil and a.id == b.id and a.of == b.of and a.n == b.n and a.idx == b.idx
end
```
In buildCards' `place`, as its first lines (before `local ch = ...`, so a longer word is measured):
```lua
            for bi, b in ipairs(cbtns) do
                b.of, b.n = b.place or it, bi
                if sameBtn(self._copied, b) then b.label = btnLabel(tr("UI_ZeD_Msg_Copied")) end
            end
```
Line 758 stays as it is (`self._down = h.btn or h.foot`). Lines 767-768:
```lua
    if h and h.btn and sameBtn(h.btn, down) then self:pressCard(h.btn) end
    if h and h.foot and sameBtn(h.foot, down) then self:pressFoot(h.foot) end
```
Draw: 530 `local hov = (not joy) and self._hover and sameBtn(self._hover.btn, b)`; 536 `sameBtn(self._down, b)` in place of `self._down == b`; 562 `local hov = (not joy) and self._hover and sameBtn(self._hover.foot, b)`; 576 `e.hover, e.pressed = hov and true or false, sameBtn(self._down, b)`.
Line 636 (pressCard, copy) becomes `self._copied = b`. In choose, add `self._copied = nil` to the `if self.sel ~= name then ... end` line.
No b.key anywhere.
```

### c34-S1: right with a change

The first form (`return false`) stops the delete: I ran keyOther with the Delete key then Return, 1 delete before and 0 after, focus on Cancel. Two things to change. (1) Returning false hands the key on to the game's MainScreen:onKeyRelease, which presses Play on its own Load screen if that is showing. MM.redirect keeps that screen hidden, so no harm was found, but it is safer to take the Return here. (2) ZeD_MainMenuMemoriam.lua:337-340 has the same block word for word: Delete then Return removes a memorial, and it still did so with only the Load fix applied. c31-B9 was refuted only because it copied the Load window's rule, and its own verdict says to change both together. The QA script zedqa_278_memoriam_menu.lua:108 presses Return as the yes and must call w:delete() instead. The second form in the entry (Return follows the focus) also stops the slip, but a second Return after the cancel starts the save, so the first form is better. Both files are the same on main, both compile, and the repo sims that touch them are unchanged. A player on keys alone then confirms Delete with the mouse, as in Options and Sandbox; Escape still cancels.

The code:

```lua
In ZeD_MainMenuSaves.lua (966-969) and in ZeD_MainMenuMemoriam.lua (337-340), the block `if self.confirm == "delete" then ... end` becomes:
```lua
    if self.confirm == "delete" then return key == Keyboard.KEY_RETURN end   -- (Delete is only ever the band's button)
```
Comment at ZeD_MainMenuSaves.lua:955: `-- Return plays (or renames), and does nothing under the Delete question; the arrow keys walk the list`.
ZeDUI/tools/qa/zedqa_278_memoriam_menu.lua:108: `w:keyOther(Keyboard.KEY_RETURN)` becomes a check that Return leaves the report there, then `w:delete()`.
```

### c32-B1: right with a change

Compiles on both trees and fixes the save case. Harness with the game's own correctAndSaveModOrder: a save holding X B A, after Discard, goes to A B X before the fix and stays X B A after it.

As written it breaks Undo changes on the player's own list. An order-only change asks nothing when the player leaves by the menu bar. On reopening, the already moved order is captured as the opening order, so Undo writes it straight back. Harness, own list A B X, moved, left, reopened, Undo: today gives A B X, the written fix gives B A X, the corrected one gives A B X.

The player's own list must keep getActivatedMods(). Every caller sets the list flags before the first prerender (traced by reading). Small limit left: the game's correctAndSaveModOrder still moves a required mod ahead of the mod that needs it.

The code:

```lua
ZeD_MainMenuMods.lua, both trees.

onShow, first line:
    self._order0 = nil

prerender, first line:
    if not self._order0 and model() then self._order0 = jlist(model():getActiveMods():getMods()) end

openedOrder, in place of `for _, id in ipairs(jlist(getActivatedMods())) do`:
    -- (the player's own list: the order the menu runs; a save's, a new game's or a server's: the order it opened with)
    local other = m.loadGameFolder or m.isNewGame or m.isServerSettingsMods
    for _, id in ipairs((other and self._order0) or jlist(getActivatedMods())) do
```

### c34-B1: right as written

Applied and compiled on both trees. Harness running the real discard(): a mod key pressed to 37 with shift stays 37 before the fix; after it the key is 0, shift is cleared and the button title is redrawn. A keybind with no element and a non-keybind option are skipped safely.

keyLabel is declared above discard, so it is in scope. Put the loop inside `if o then`, before `o:toUI()`. discardStay takes its snapshot after discard, so the changed mark is right too.

The project's sims give the same results as before on both trees.

The code:

```lua
Exact form tested, in discard just before `pcall(function() o:toUI() end)`:
        for _, md in pairs((PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.Data) or {}) do
            for _, opt in ipairs(md.data or {}) do
                local el = opt.type == "keybind" and opt.element
                if type(el) == "table" then
                    el.keyCode = tonumber(opt.key) or 0
                    el.shift, el.ctrl, el.alt = opt.shift, opt.ctrl, nil
                    if el.btn then el.btn:setTitle(keyLabel(el)) end
                end
            end
        end
```

### c34-B2: right as written

Works on both trees. Harness with the game's own toggleAllowDeny, loadInvitedFile and saveInvitedFile: deny B, then type three letters. Before, B is allowed again; after, B stays denied and the file is right. It cannot wipe the file on opening, because the game loads `invited` when it makes the screen.

Two costs. It writes invited.ini on every letter typed (3 writes in the run). A failed write would also stop fillList, since both sit in one pcall.

Saving at the Allow / Deny press instead gave the same result with one write and leaves IV.fill alone.

Either form fails one existing check, mp_leftovers_sim.lua:766 (`G.saved == 1`, now more than 1). That check must become `G.saved >= 1`.

The code:

```lua
Optional, simpler and tested: leave IV.fill as it is and change the allow button's fn (ZeD_MainMenuPlayers.lua, about line 530):
    fn = function() if e then MM.clickSound(); pcall(g.toggleAllowDeny, g, e.index); if g.saveInvitedFile then pcall(g.saveInvitedFile, g) end end end

With either form, in ZeDUI/tools/qa/mp_leftovers_sim.lua:766 change `G.saved == 1` to `G.saved >= 1`.
```

### c35-B2: right with a change

The idea is right, but there is a scope trap. The fix writes `local okF = pcall(...)` inside the `if not okL ...` block, then asks for a return before line 234 when neither read worked. Outside that block okF is an unset global, so the page would never open after a fallback that worked. Declare okF before the block.

Harness with the game's own fillProfessionList and a lookup that throws on a String:
- Direct read works: 0 occupations before, 2 after.
- Direct read refused, game's page reads: 0 before, 2 after.
- Both fail: before, an empty page opens; after, the page stays shut.

addProfessionToList is cleared from the page afterwards. A missing file returns nil without an error, so a new file still opens empty.

That the installed game does not refuse the direct read comes from reading the bytecode, not from a game run.

The code:

```lua
ZeD_MainMenuServer.lua openPoints, both trees. Replace the two lines at 213-214 with:
    local okL, r = pcall(function() return pg.settings:loadSpawnPointsFile(pg.region.file) end)
    if not okL then ZeD.Compat.noteRefused("loadSpawnPointsFile", r) end
    local okF = false

In the fallback block replace `pcall(function() pg:fillProfessionList() end)` with:
        pg.addProfessionToList = function(self2, id, pts) addProf(self2, id, pts, false) end
        okF = pcall(function() pg:fillProfessionList() end)
        pg.addProfessionToList = nil

Just after that block's `end`, before `local ids = {}`:
    if not okL and not okF then return end   -- (a file that could not be read is never saved over)

`loadSpawnPointsFile = true` in GameCompat.lua's REFUSED_4223 then has no reader and can go.
```

### c09-B2: right with a change

Right idea, compiles on both trees. Harness with two containers under one key: click and pad on the right column both took the left one before and take the right one after.

Two faults as written:
- `if inv then src = inv` trusts whatever container the pad's stop holds. In the harness a stop holding a container that is no longer a column took from that container, also when only one list was left. Today the key test prevents that.
- The mouse line calls content:getMouseX() bare, so the project's view_toggle_sim.lua stops with an error.

The corrected form uses inv only when it is one of the columns, and passes all 91 checks of that sim.

self._inventory in drawColumnFoot is the column's own container, bound per column. On 1.2 the draw tapes are kept per container, so a replayed foot carries the right one.

The code:

```lua
InventoryRenderer.lua, both trees.

onViewZone:
    if view == "lootall" then
        local _, cs = nil, nil
        if content and content.getMouseX then _, cs = ZeD.InventoryRenderer.getColumnAtX(content, content:getMouseX()) end
        ZeD.InventoryRenderer.lootAllOf(content, key, cs and cs.inventory)
    end

lootAllOf:
function ZeD.InventoryRenderer.lootAllOf(content, key, inv)
    local po = content and content._playerObj
    local src = content and content._inventory
    local cols = content and content._colStates
    if (inv or key) and cols and #cols > 1 then
        src = nil
        for _, cs in ipairs(cols) do
            if inv and cs.inventory == inv then src = inv; break end
        end
        for _, cs in ipairs((not src and key) and cols or {}) do
            if cs.inventory and containerKey(cs.inventory, po) == key then src = cs.inventory; break end
        end
    end
    (the rest as it is)

toggleElements: add `inv = r.inv,` after `key = r.key,` in the element, and call `lootAllOf(cnt, e.key, e.inv)`.

drawColumnFoot's rect: add `inv = self._inventory`.
```

### c42-B2: right as written

Applied exactly as written to both trees (the file is the same) and run in Lua 5.1. The six inputs, plus a cell holding " | ", all lost or changed text before and come back exactly the same after.

A normal page (h1, text, list, table with a header row, hr, img, url, quote, olist, H2) still becomes blocks and keeps all its words. A second trip changes nothing. A nested list and a code block are also fine.

writeBlock is declared above BB.parse, so it is in scope. The hr and unclosed-tag branches are not touched.

One leftover, the same before and after: `[url=A][/url]` with no words comes back with the address as its words.

### c11-B2: right as written

Applied and compiled on both trees. Harness: M.sync calls syncItemFields once for a paper map, and does nothing, without an error, for the world map, nil, or an item without the method.

Three calls in MapsTab.lua cover all five writes: one in the press handler's `if done`, one in Delete, one in Change color. A grep found no other caller of the MapNotes write functions. In the jar the call sends only on a client for an item a local player owns, so single player is unaffected. That the server keeps the marks after a relog is not proven here (it needs a server).

On 1.2, DRAW_ON_MAP must sync once when a stroke or erase ends, never per dot. A paper too big for the send buffer is logged and not sent; the send catches the error.

If the pen is put away in mid-stroke, those dots wait for the next sync. draw_on_map_sim.lua needs a `sync` stub in its fake MapNotes, or it stops with an error.

The code:

```lua
Exact placement tested.

MapNotes.lua: M.sync as written in the finding.

MapsTab.lua:
- Press handler: `if done then N.sync(mp); mp.playerObj:playSoundLocal(...) end`
- Delete: `N.sync(self2)` as the first line inside `if N.contains(api, sym) and N.remove(sym, api) then`
- Change color: `N.sync(self2)` right after `N.setInk(...)`

ModSupport/DRAW_ON_MAP.lua (1.2 only), in release():
    local s = st(win)
    local laid = s.stroke ~= nil or s.erasing
    ... (as it is)
    s.stroke, s.erasing, s.prevX, s.prevY = nil, nil, nil, nil
    if laid then ZeD.MapNotes.sync(mp) end

ZeDUI/tools/qa/draw_on_map_sim.lua: add `sync = function() end` to its MapNotes stub.
```

### c51-B1: right with a change

The written fix compiles and does save the friends' letters (0 of 3 kept before, 3 of 3 after). But it throws away an ordinary friend's letters while the box still has room. With FROM_MAX 10, 30 letters from one friend into an empty box leaves 10; today all 30 are kept, and the sender was told each one arrived.

It also breaks the project's own mail_sim.lua check "never more than INBOX_MAX waiting" (a box of 50 from one sender becomes 10).

The corrected form acts only when the box is full and drops the oldest letter of whoever holds the most. In the harness 3 of 3 friends' letters are kept against one spammer and against four, and all 30 from one friend are kept. With 60 different senders the oldest still goes first. The character count stays right where I checked it (the one-spammer case), and mail_sim passes 116 of 116 on both trees. It needs no new constant.

Neither form covers the server-wide CHARS_MAX limit, which still drops the oldest letter anywhere.

The code:

```lua
server/ZeD/ZeD_ServerMail.lua deliver, in place of the INBOX_MAX line; no change to ZeD_MailProto.lua:
    -- (full: the oldest letter of whoever has the most waiting goes, so one sender cannot push the others' out)
    while b.n >= ML.INBOX_MAX do
        local cnt, worst = {}, nil
        for i = 1, b.n do
            local f = low(b[i].from)
            cnt[f] = (cnt[f] or 0) + 1
            if not worst or cnt[f] > cnt[worst] then worst = f end
        end
        local at = 1
        for i = 1, b.n do if low(b[i].from) == worst then at = i; break end end
        dropAt(md, k, b, at)
        b = boxOf(md, k, true)
    end
```

### c04-S1: right as written

Applied and compiled on both trees. Harness using the file's own lines: opening the menu and drawing 60 frames made 61 lookups before and 1 after, with the same name and icon. After refreshTree the heading follows the new target. A target with no name, or a lookup that throws, still gives no heading. A menu that names itself (headText) still wins and makes no lookup.

The context menu sims give the same results as before. target and actions change only when the menu is made and in refreshTree, so nothing else can leave the stored name old.

The code:

```lua
Exact form tested (ZeD_ContextList.lua).

open():
    self._headName, self._headTex = nil, nil
    if headOn and not self.headText then
        local ok, name, tex = pcall(ZeD.ContextMenu.Registry.getTargetDisplay, self._ctx.target, self._ctx.actions)
        self._headName, self._headTex = ok and name or nil, ok and tex or nil
        name = ok and name and tostring(name):gsub("^%s+", ""):gsub("%s+$", "") or ""
        if name == "" then headOn = false end
    end

refreshTree(), after `self._ctx.actions, self._ctx.target = tree, target`:
    if not self.noHead and not self.headText then
        local ok, name, tex = pcall(R.getTargetDisplay, target, tree)
        self._headName, self._headTex = ok and name or nil, ok and tex or nil
    end

prerender():
    local name, tex = self._headName, self._headTex
```

### c31-S1: right as written

Applied and compiled on both trees. Harness, 60 frames with the status line shown: 120 getServerList calls before, 0 after, with the same count and the same words. With no multiplayer screen the count is 0 and nothing throws.

The game's refreshList adds exactly one "server" row per entry of getServerList, so the counts match. ZeD calls refreshList on opening Join and after adding, editing or deleting a server or account, so the count does not go old.

The texture and memory cost described in the finding was not measured here.

The code:

```lua
Exact form tested (ZeD_MainMenuJoin.lua).

prerender:
    local nSaved = 0
    if m and m.accountList then for _, it in ipairs(m.accountList.items) do if it.item.type == "server" then nSaved = nSaved + 1 end end end
    self._nSaved = nSaved

getStatusLine: `local n = self._nSaved or 0`, and drop its `local m = mp()`.
```

### c33-S2: right with a change

The cache works: 60 frames made 60 walks before and 1 after, on both trees. But the key does not say which list is open, and neither onShow nor the handler for a mod installed while the window is up calls dirty().

Harness: with the same mod shown again after another list was opened and no dirty() between, the written fix still showed the first list's dependents. Today's code shows the right ones.

The game's refreshMods makes a new `incompatibles` table each time the list is reloaded or refreshed, so testing that table as well clears the cache in both cases. With it the harness shows the right list. The mods sims give the same results as before on both trees.

The code:

```lua
ZeD_MainMenuModsPanes.lua drawTurnOff, in place of `local a = SF.forTurnOff(m, d)`:
    -- (kept until the mod, the scan or the list changes: m.incompatibles is a new table at every reload or refresh)
    local key = d.modId .. "|" .. tostring(MS.res.done)
    local c = self._offC
    if not (c and c.key == key and c.inc == m.incompatibles) then
        c = { key = key, inc = m.incompatibles, a = SF.forTurnOff(m, d) }
        self._offC = c
    end
    local a = c.a

Keep the written line too: `self._offC = nil` in ZeD_MMMods:dirty().
```

### c05-B1: right as written (1.2 only)

All three edits applied as written to 1.2, and they compile. I ran the second look's walk sim against the patched CraftingCore.lua itself: all 15 card sizes with the mod rows pass, Down and Up. With today's code all 15 fail. Its wider sweep, which uses its own copy of the same code, passes 756 of 756.

x, contentW and scrollOff are all set above the line that stamps them. The card's geometry is cleared and stamped again at every draw, so the new key changes on the frame whose build reads the scrolled places. Landing still scrolls to the real place.

No other code reads the changed boxes. The press test uses only cg.y and cg.h, which do not change.

craft_card_stops_sim.lua must be updated: 2 of its 8 checks fail because they expect the old places. main has neither cardStopsInView nor cardFollow, so there is nothing to fix there. Not run in the game.

The code:

```lua
The code is right as written.

In ZeDUI/tools/qa/craft_card_stops_sim.lua give the state `_cardGeo = { y = 100, h = 200, x = 10, w = 200 }` and change the two old checks:
    ok(els[3].y == 300 and els[3].h == 1 and els[4].y > els[3].y and els[5].y > els[4].y and els[5].y < 301, "stops below the view stand just under it, in order")
    ok(els[6].y == 98 and els[6].h == 1, "a stop above the view stands just over it")
```

## New faults

### N1 (A, both) The fire card no longer protects recipe clippings and recipe magazines: All fuel burns clippings, and Light goes to them as if they were plain paper

- Where: 42/media/lua/client/ZeD/ObjectCardFire.lua:223 (keptTinder), same line in main; used by plainFuel 235-246, plainFuelItems 250-263, tinderRank 291-297, firstSafeLight 353-358, addFuelAll 517-521
- Case: keptTinder is meant to protect 'anything that teaches a recipe' and asks call(item, "getTeachedRecipes"). In 42.23 no class in the game jar has that method. Literature has getLearnedRecipes(), which the mod already uses in ItemFactsPanel.lua:551 and ReadMarks.lua:116. OC.call returns nil for a missing method, so the test never fires and nothing is logged. The other tests do not catch these items: their category is RecipeResource (not SkillBook) and getSkillTrained is empty.

Case 1, All fuel: a player has a recipe clipping (Base.RecipeClipping, a random recipe set by ItemCodeOnCreate.onCreateRecipeClipping) in a bag or a crate in reach, opens a campfire, fireplace or wood stove card and presses Add all on the All fuel row. The game lists RecipeClipping in campingFuelType and campingLightFireType (camping_fuel.lua:79 and 155). onCreateRecipeClipping calls setName but not setCustomName, so the isCustomName test does not stop it either. plainFuel returns true, the clipping is queued with the planks and paper, and it is burned along with its recipe. All fuel does not take recipe magazines, because plainFuel refuses literature the game does not name.

Case 2, Light: tinderRank gives a clipping 0 (best tinder) and a recipe magazine such as CookingMag1 2 instead of 3. The card's Light verb jumps to the first row that is not kept, so with a lighter in hand it can land on the clipping or the recipe magazine, and the next press burns it. The card should say it needs tinder when only kept reading is left.

Proof: javap of the installed jar, plus the mod's own keptTinder and plainFuel run in plain Lua with stub items. With the 42.23 method name, CookingMag1 is kept=false and RecipeClipping is kept=false, plain=true. With the old name both are kept=true and RecipeClipping is plain=false. Not run in the game.
- Fix: On line 223 ask for the current name first: local rec = call(item, "getLearnedRecipes") or call(item, "getTeachedRecipes"). Add a check that a RecipeClipping and a recipe magazine come back kept, and that All fuel leaves the clipping.
- Second look: I could not disprove it. A byte scan of every class in projectzomboid.jar finds no getTeachedRecipes, and no game Lua defines or calls it. Literature has getLearnedRecipes() instead, and the game's own ISReadABook.lua:330 calls it and then isEmpty() on the result.

OC.call (ObjectCards.lua:76-84) returns nil for a missing method, so line 223 never protects anything and logs nothing. No other test in keptTinder or plainFuel catches these items. In literature.txt both are DisplayCategory RecipeResource and ItemType literature, with only magazine or newspaperread tags and no SkillTrained. ItemCodeOnCreate.onCreateRecipeClipping calls setLearnedRecipes, setName and a modData write, never setCustomName, so isCustomName is false.

Upstream does not block it either. ISCampingMenu.isValidFuel and isValidTinder accept all Literature and refuse only favorite or equipped items. camping_fuel.lua:79 and 155 name RecipeClipping.

I loaded the real ObjectCardFire.lua from both lines in Lua 5.1 with stub items and the game's camping_fuel.lua. As shipped, RecipeClipping is kept=false, plain=true, rank 0, and CookingMag1 is kept=false, plain=false, rank 2. Light picks the clipping, or the magazine when it is the only tinder. With the method name corrected, both are kept, both rank 3, and Light picks nothing. v12 and main gave the same results.

Limits on the claim:
- The All fuel row shows only when more than one plain kind is in reach, and it is enabled only when the whole lot fits.
- Light only jumps to the row; burning the item takes a second press.
- All fuel does not take recipe magazines; those are at risk only through Light, when no better tinder is in reach.
- A clipping's own Add and Add all rows also treat it as plain fuel.
- Not run in the game.

Grade A rests on the player losing an item the card promises to keep. The lost item is a common, small one.
- On the fix: The proposed fix works: on line 223 of both lines, ask getLearnedRecipes first. The old name can simply be dropped, since nothing in 42.23 has it.

The existing check hides this bug. ZeDUI/tools/qa/oc_fire_sim.lua:55 gives its stub items getTeachedRecipes, so its 'recipe magazine, the clipping and the map are kept' check passes against a method the game does not have. Rename that stub to getLearnedRecipes in the same change; without the rename, a fix that uses only the new name would fail the check. Add a plainFuel or All fuel case for the clipping.

ZeDUI/tools/qa/cr_tab.lua:1244 also asks for the dead name. It is a test tool only.

### N2 (A, both) A click in the pause window's own menu also presses the pause button under it, Save and quit included

- Where: ZeD_MainMenu.lua:2854 (ZeD_MMWindow:update runs MM.pointer on the raw mouse) with 1202 (MM.pointer) and 208-227 (blocked()); same in the in-game Options and Sandbox windows, ZeD_MainMenuOptions.lua:2461-2466. main: ZeD_MainMenu.lua:2840, 1198, 208; ZeD_MainMenuOptions.lua:2413
- Case: Trace, by reading. The player presses Escape. ZeD's pause window has the window box in its title bar (only noResetControl is changed, not noWindowBox), so a click on it pulls down the window menu (ZeD_WindowMenu: a full-screen, always-on-top list placed under the box, right-aligned to it, over the pause window). The menu's row acts on release (ZeD_ContextList.lua:711-725). The same press and release are also read by the pause window: MM.pointer polls ZeD.MouseTick.down() and getMouseX/Y and hit-tests its buttons by geometry only. The one guard, blocked(), looks for modal panels (UIElement.isModalVisible needs isCapture, which the menu never sets), a few of the game's dialogs, and MM.modOver, whose MI.over returns false at once in game (ZeD_MenuItems.lua, 'm.inGame'). Nothing asks whether the menu lies on top. ctx.press and the release id are both the button beneath, so h.fn() runs. Sizes at Small text (title bar 26, head 37, pad 12, button 34, gap 8, menu row 24, separator 9), y from the window's top: Resume 75-109, Options 117-151, Mods 159-193, band buttons 210-236. Menu rows: Show me around 72-96, Theme 105-129, Accent 129-153, Text size 153-177, See-through 177-201, Style 201-225, Reset this window 234-258, Save position 258-282. The menu is at least 200 wide and ends 10 from the window's right edge; Save and quit ends 8 from it. So a click on Accent also opens Options, a click on Text size also opens the Mods page, and a click on the lower part of Style also fires Save and quit, which calls the game's EXIT (getCore():quit()) with no question. With one more pause row up (Sandbox in single player, Players or Invite online) the band sits 42 lower, and Save position and the foot of Reset this window lie over Save and quit. The controller is not affected. In the in-game Options and Sandbox windows the missing test is the same; which of their controls lie under the menu was not measured. No game run was made; the row positions are arithmetic from the constants.
- Fix: In game, let MM.pointer stand aside when something lies over the window. In ZeD_MMWindow:update and ZeD_MMOptions:update (and the in-game Sandbox window, if it does not inherit that update), when no pull-down of its own is open and self:pointerOn() is false, call it with no panels (MM.pointer(ctx, {})), so hot and press clear and wasDown stays right. pointerOn() is the engine's own picking in game and the frame's boxes already use it. The smallest version: in blocked(), return true while ZeD.WindowMenu.current is open and MainScreen.instance.inGame; for that version also hold the pointer until the button is up, because the menu closes on the release before the pause window's next update.
- Second look: I looked for a guard and found none. In game the pause window's update always ends in MM.pointer(self.ctx, {self}) (ZeD_MainMenu.lua:2854, main 2840). blocked() (208-225) checks isModalVisible, which needs isReallyVisible and isCapture (bytecode), and neither ZeD_ContextList, ZeD_WindowMenu nor ZeD_Panel sets capture. MI.over returns false when m.inGame (ZeD_MenuItems.lua:391). hitAt is geometry only. isMouseButtonDown reads the raw button state, so the menu taking the click does not hide it. The window box is on (only noResetControl is set, for the main kind), openWindowMenu has no pause check, and the menu goes in as an always-on-top element above MainScreen, which is not always on top.

I ran the real ZeD_MMWindow layout and MM.pointer on Lua 5.1 stubs (run/third/verify_press/sim2.lua) at Small text with three pause rows. The menu's row positions were laid by hand from its constants. Hit boxes: Options y 117-151, Mods 159-193, Save and quit x 238-352, y 210-236. The menu's right edge is 350 and its first row starts at y 24. A click at the Accent row fires pause:options. Text size fires pause:mods from y 159 down. Style from y 210 down fires pause:saveQuit. The lower part of Theme also opens Options, and the upper part of See-through opens Mods; the claim does not list those two. Save and quit runs the game's EXIT, getCore():quit(), with no question. Only isQuitCooldown can stop it.

A press on the window box dragged to a row and released there does not fire, because the press began on no button. The in-game Options and Sandbox windows go through the same MM.pointer call with the same gap (ZeD_MainMenuOptions.lua:2466; Sandbox calls ZeD_MMOptions.update). Which of their controls lie under the menu was not measured. Both lines have it. No game run was made.
- On the fix: Neither version of the proposed fix is enough on its own for quick clicks. update() runs every 100 ms and MouseTick.down() keeps a fast press as 'down' for one later update. If press and release both fall between two updates on a row that closes the menu, the menu is already gone, so pointerOn() is true, the kept press lands on the button beneath and the next update fires it. So hold the pointer while ZeD.WindowMenu.current is open and also for about 200 ms after it closes (stamp the time in ZeD_WindowMenu:close), clearing ctx.hot, press and dragHit and setting ctx.wasDown = down. Do it where the in-game windows call MM.pointer, not in blocked(), because blocked() also gates ZeD_Window.update and so the window box itself.

### N3 (A, both) Server settings: leaving by the menu bar, a desktop icon, Continue or Quit throws away every unsaved edit with no question

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:1207-1211 (only its own Back asks; the class has no askLeave), 477 (anyChanged); ZeD_MainMenu.lua:2946-2952 (leaveGuard), 2965-2969 (showView), 1013, 1024, 1069. main: ZeD_MainMenuServer.lua:1192-1196, 470; ZeD_MainMenu.lua:2932-2937, 2951-2955, 1020, 1058
- Case: Host, Manage settings, pick a server, Edit, go through the mods step, change some options, maps or spawn regions, then File > Load Game (or a desktop icon). MM.act.load calls MM.showView("load"), showView asks MM.leaveGuard, and leaveGuard returns false for any window without an askLeave. ZeD_MMServer has none (a grep of both lines finds it only on Mods, Workshop and the description editor), so the view changes at once and nothing is saved. The way back is Host > Manage settings: CoopOptionsScreen:onEditSettings (352-359) runs ServerSettingsScreen:aboutToShow (4006-4019), which hides the edit page and shows the list. Edit then reads the files again (Page1:onButtonEdit 2055-2061, settings:loadFiles) and fills the controls from them. Every edit is gone. The window's own Back asks "Discard changes" for the same edits, and the note above leaveGuard (ZeD_MainMenu.lua:2938-2944) says every way off a view asks the question the window's own Back asks. The spawn points page has the same gap. Proved by reading the mod's and the game's Lua; not run in the game.
- Fix: Add ZeD_MMServer:askLeave(go, view), as Workshop's (ZeD_MainMenuWorkshop.lua:378): when mode is "edit" (or "points", reached from an edit) and anyChanged(), call setConfirm("discard"), then keep self._leaveGo = go and return true. In the discard answer, after pe:onButtonCancel(), run MM.leaveRun(go) when a move was held back. setConfirm must clear _leaveGo first, as Mods and Workshop do. Let the move to the mod chooser (self._choosing) through.
- Second look: Read, not run in the game. MM.act.load and the desktop icons go through MM.showView. Continue and Quit call MM.leaveGuard directly (ZeD_MainMenu.lua:1013, 1069). leaveGuard (2946-2952) returns false when the active window has no askLeave. For the view "srvset" that window is ZeD_MMServer, which derives from ZeD_MMSandbox and then ZeD_MMOptions; a grep finds no askLeave on any of them, on either line. No view-left handler saves the edits.

The only way back is Host > Manage settings. That runs the game's CoopOptionsScreen:onEditSettings, then ServerSettingsScreen:aboutToShow, which hides the edit page. Edit then calls settings:loadFiles() (Page1:onButtonEdit) and fills the page again from the files. No other code shows "srvset", so the values left in the hidden page cannot be reached. A new server that was never saved is lost whole. The window's own Back does ask (1207-1211). Same on main. This gap is not in the draft report.
- On the fix: The fix is right in shape, with these cautions:
1. Test the mode ("edit" or "points"), not only anyChanged(). nDiff and dirty stay set from the last edit after it is discarded, so the list page would ask for nothing.
2. In the discard answer, read self._leaveGo into a local before setConfirm(false), because setConfirm will clear it.
3. In "points" mode the band's Discard runs act("back"), which there only means pageSpawnPoints:onButtonCancel (back to the edit page). With a move held back it must also cancel the edit page.
4. For the mod chooser, set self._choosing before the byGame call. It is now set from byGame's return value, which is only early enough while GameCall runs the function on a later frame. main has no _choosing and no such button, so it needs nothing there.

### N4 (B, both) The map mark's Sharing card and the admin's Edit item card ignore the mouse: no choice, no Accept, no Save

- Where: ZeD_FormCard.lua:409 and 413-421 (the press kept as a table), with 208 and 110-148 (rows and band rebuilt each drawn frame); users ZeD_MpLeftovers.lua:227 (Sharing) and 375 (Edit item). main: the same lines, both files are byte-identical
- Case: onMouseDown keeps self._down = self:hitAt(x, y), whose .row or .btn is the table drawn that frame. onMouseUp acts only when d.row == h.row or d.btn == h.btn, by table identity. Every drawn frame, prerender calls layout(), which calls spec.rows(self) and spec.band(self) again. In ZeD_MpLeftovers these build new tables each time (L.shareRows about 176-198, L.editRows about 349-363, and the band functions return a new { buttons = ... }). A normal click has at least one drawn frame between press and release, so the tables never match and nothing runs. Player's action: online, click Sharing on a map mark. No tick or radio answers (Hide author, Private, Everyone, Other, Faction, Safehouse, the names), and neither Cancel nor Accept does, so sharing cannot be set with the mouse. An admin's Edit item card: Save, Cancel and the color swatch do nothing, so typed edits cannot be saved. What still works: the text fields, the close box, Escape and the controller. Both cards take the place of the game's own panels, so there is no other way in by mouse. ModSupport/TIYL_Survey.lua uses the same form card but keeps its rows and band on the card, so it is fine. The QA simulations press through pressRow and pressButton, so they would not see this. Proven by reading only.
- Fix: Compare ids, not tables. In ZeD_FormCard:onMouseUp use: if d and h and ((d.row and h.row and d.row.id == h.row.id) or (d.btn and h.btn and d.btn.id == h.btn.id)), and act on the live h. Every pressable row and every band button in the current users has an id. Add a QA case that sends onMouseDown, draws a frame, then sends onMouseUp.
- Second look: Proven by a script on the real ZeD_FormCard.lua and ZeD_MpLeftovers.lua. I extended the project's own mp_leftovers_sim with onMouseDown, some drawn frames, then onMouseUp (run/third/verify_press/sim.lua). With 1 or 3 frames between press and release, the Safehouse tick stays unchanged, Accept does not close the card and Cancel does not close it. With 0 frames between, all of them work.

Cause: prerender calls layout(), which stores fresh tables from spec.rows and spec.band every frame. onMouseUp compares d.row == h.row and d.btn == h.btn by table identity. L.shareRows, L.editRows and both band functions build new tables on every call. The Edit item card was read, not clicked in the script, but its path is the same.

Nothing else handles the press. Text fields are child elements and take their own clicks. The close box, Escape and the pad go by other paths. A press and release inside one drawn frame would work, so an extremely fast click can get through, but a normal click does not. TIYL_Survey keeps its rows and band on the card and is not affected. The existing sim presses through pressRow and pressButton, so it cannot see this. FEATURE_MAP lists both cards as needing the multiplayer kit. Both files are identical on the two lines.
- On the fix: The fix is right: compare ids and act on the live h. Add nil guards so two missing ids never match: h.row.id ~= nil and d.row.id == h.row.id, and the same for btn. All pressable rows and band buttons in the three users have ids. The sim case (onMouseDown, draw one frame, onMouseUp) fails today and is a good regression check.

### N5 (B, both) Options: leaving by the menu bar, a desktop icon, Continue or Quit drops the changes not applied yet with no question, and a changed key still shows as if it were set

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua:802-815 (only Back asks; no askLeave), 736-759 (onShow), 762-770 (snapshot), 943-952 (assignKey); ZeD_MainMenu.lua:2946-2952, 2969. main: the same lines in ZeD_MainMenuOptions.lua; ZeD_MainMenu.lua:2932-2937, 2955
- Case: Main menu, Options, change several settings, then File > Load Game or a desktop icon before Apply. ZeD_MMOptions has no askLeave, so MM.leaveGuard lets the move through. When Options opens again, onShow runs the game's toUI (every control goes back to the saved value) and takes a new snapshot, so the changes are gone and nothing said so. Back asks about the same changes. A key is worse: assignKey writes the new key on the MainOptions.keyText row, and the game's toUI (MainOptions.lua:3276-3283) only rewrites that row's button from its keyCode. The reopened page therefore shows the new key, the new snapshot counts it as unchanged, and it was never applied or saved. Leaving with "Keep these display settings?" up also skips ZeD_MMOptions:finish (787-798), whose note says leaving answers No. Quick chords are the one part whose drop on leaving is a stated decision (749-750). Proved by reading; not run in the game. Not proven: which previewed live values stay on.
- Fix: Add ZeD_MMOptions:askLeave(go, view): with "monitor" up, answer it No first. If changedCount() > 0, setConfirm("back"), keep _leaveGo and return true. Otherwise return false. Discard runs discard() and Apply runs apply(true); finish() then ends with MM.leaveRun(go) when a move was held back, in place of MM.showView("main").
- Second look: Read, not run in the game. ZeD_MMOptions has no askLeave, so the move goes through. On the next open, onShow runs MainOptions:toUI, which stores the current values, refills the controls and sets gameOptions.changed = false (GameOption.lua, GameOptions:toUI). Then a new snapshot is taken.

The key case holds and is worse than claimed. assignKey writes keyCode on the MainOptions.keyText row. The game's toUI only redraws the button from that keyCode, and the snapshot takes it as unchanged. Back then sees no change and runs only loadKeys, which leaves the row alone. MainOptions.saveKeys (3668) writes every keyText row, so the next Apply of any other setting saves and turns on the key the player had dropped.

One part of the claim is wrong: not every control goes back to the saved value. Settings the game previews live (sound, music, jump scare and engine volume, precipitation speed, view cone opacity) are read from the live value, and storeCurrentValues makes the preview the new original. They stay on, show as unchanged, and Discard can no longer put them back. Same on main.
- On the fix: Sandbox, Server, Looks, the in-game Sandbox and TIYL's Looks all derive from ZeD_MMOptions, so a plain ZeD_MMOptions:askLeave would be inherited by them. It would open a "back" question they do not have. Start it with the existing optionsWin(self) test (ZeD_MainMenuOptions.lua:1029; the function must come after that local), or set askLeave = false on the derived windows. In finish(), read _leaveGo before setConfirm(false) clears it. Test it with the restart and "Keep these display settings?" answers, since Apply can end in either.

### N6 (B, both) Console scratchpad: saving a second snippet with the same first line replaces the first one, silently

- Where: 42/media/lua/client/ZeD/ZeD_ConsoleScratch.lua:224-240 (saveSnippet), 88-97 (nameFrom); ZeD_DebugConsole.lua:887-902 (startNaming offers the first line), 905-925 (nameDone). main: the same lines (both files are identical)
- Case: In the Lua console's scratchpad, write a script that starts with "local p = getPlayer()", Save snippet, Enter. Later write a different script with the same first line, Save snippet, Enter. The name offered is always the box's first line, S.find finds the old snippet, its code is replaced and the file is written whole. The band says "Saved". The first script is gone from the list and the file. A rename to a name in use is refused, but a save is not. Shown with a small run of the mod's own file under Lua 5.1 on both lines (hunt/run/third/sweep_data/snip.lua): after two saves the list holds 1 snippet and the first script's code is no longer in the file. Only people who use the Lua console meet it.
- Fix: In nameDone, for a save whose name S.find already has with different code, ask "Replace <name>?" in the band (Cancel first). Or make the offered name free by adding " 2", " 3" in startNaming, and ask only when the player types a used name.
- Second look: I ran the finder's script again under Lua 5.1 on both lines. After two saves with the same first line the list holds one snippet, and the first script's code is no longer in the file. startNaming (ZeD_DebugConsole.lua:894-895) always offers S.nameFrom(padText()). nameDone's save branch calls S.saveSnippet with no check, and S.find then replaces the code. The band says "Saved". ZeD_ConsoleScratch.lua and ZeD_DebugConsole.lua are the same on both lines.

Replacing by name is written down as intended for a save (the note above saveSnippet), which suits saving an edited snippet again. Nothing covers two different scripts that only share a first line. Only people who use the Lua console meet it.
- On the fix: The cheaper fix is enough for the accident: in startNaming, when the first line is already a snippet's name with different code, offer "name 2", "name 3" and so on, cutting the base so the whole stays within NAME_MAX. The cost is that saving an edited snippet again then needs the old name typed. A "Replace?" question in the band keeps both uses easy.

### N7 (B, both) In-game mail: Back or B on a half-written letter drops it with no question, though the desk's Mail asks

- Where: 42/media/lua/client/ZeD/ZeD_MailCards.lua:287-321 (mlwrite has no cancel and no check), 90-98 (openWrite empties the fields); ZeD_TicketCards.lua:2589-2592 (the back button), 2622-2632 (D.cancel). main: the same lines (identical files)
- Case: On a server with mail, Server tab, Write a letter, type a long letter (up to 2,000 characters), then press B on the controller or click the card's back button. D.cancel finds no cancel on the mlwrite kind and calls TC.back, and the back button calls TC.back directly. The card goes. The only ways back to it are Write a letter and Reply, and both run openWrite, which sets To, Subject and the letter to the new seeds, so the words are gone. The desk's Mail asks "Throw this letter away?" for the same thing (ZeD_MainMenuMail.lua:248-257). The Rules and news card has the same gap for an admin: it knows it is not saved (P.dirty, ZeD_CommunityCards.lua:410), Back leaves without asking, and openEdit loads the server's text again (400-406). Proved by reading; not run in the game.
- Fix: Give the card kinds an optional leave(win, st, t, card) that TC.back's two player routes (the back button and D.cancel) ask first. For mlwrite: when the fields differ from card.seed, set t.confirm = "discard" and show the foot's question with Keep writing first and a red Discard. For cmedit: the same on P.dirty. A cheaper way for mail: keep the unsent words in t and seed openWrite with them.
- Second look: Read, not run in the game. TC.kinds.mlwrite (ZeD_MailCards.lua:287-321) has no cancel and no back handler. D.cancel therefore falls to TC.back, and the card's back button calls TC.back directly (ZeD_TicketCards.lua:2589-2592). The text boxes do keep the words after that. But both ways back to the card, Write a letter and Reply, go through MC.openWrite, which sets all three fields to the new seeds first (90-93). The words cannot be reached again. The desk's cancelCompose compares the words and asks "discard" (ZeD_MainMenuMail.lua).

The Rules and news card has the same gap. Its cancel only handles the delete question. P.dirty drives the "not saved" line in the foot. CM.openEdit runs P.load, which sets every box to the server's text and empties the post field. The files are the same on both lines.
- On the fix: The cheaper way fits this code well: in openWrite, when called with no To, Subject or letter (Write a letter), leave the fields as they are if they hold unsent words, and do not pass a seed that would overwrite them. P.send already empties the fields after a real send. Reply still replaces them, so it needs a question or a kept draft of its own. For cmedit a leave question is the right fix, since P.load must run on open. It should also count words in cm:post, which P.dirty does not look at.

### N8 (C, both) A click on a window lying over a rolled-up half unrolls the window underneath

- Where: WindowHalves.lua:862-928 (H.frameRest) and about 770-850 (H.update), geometry in H.hit at 668-681; same on main (file identical)
- Case: H.frameRest runs each drawn frame and reads isMouseButtonDown(0) and getMouseX/Y against the bar's rectangle, with no win:pointerOn() test (H.watch, at 254, for the pins, does have one). With the Character or World window unpinned and a half rolled up, put another window (Messages, the chat, a pop-out) over its title bar or rod. A click, or a rest of the pointer, on the covering window at that spot sets st.rolled = false and the hidden window unrolls behind it. Nothing is lost. Proven by reading only.
- Fix: In H.frameRest and H.update, count the pointer as on the bar only when win:pointerOn() is true (for a rolled inventory side, the rod's own isMouseOver()).
- Second look: H.frameRest (WindowHalves.lua:862-928) and H.update (769-846) take the pointer from getMouseX/Y and test it with H.hit, which is rectangle math only. Neither calls win:pointerOn(). H.watch at 254 does, for the pins. frameRest is called from the frame-drawing code for every drawn window with halves (Organisms.lua:1409), and _autoCollapse checks only autoCollapse and visibility.

The guards in frameRest are a controller, an item drag, _outSince, aiming, the right button, a half rolled by hand and the pin. None of them concerns a window on top. A press and release within 4 px, or a rest of 120 ms, on the covered bar sets st.rolled = false.

The default setup reaches this: the inventory side starts unpinned and rolls up by itself (1039). It only opens the covered window behind. The file is identical on both lines. By reading only.
- On the fix: The fix is right. win:pointerOn() is isMouseOver, which in the 42.23 bytecode returns false when any visible interface element above covers the point. The rod is an element of its own, so for a rolled inventory side ask win._rod:isMouseOver(), as the claim says. Leave dragOver alone, since an item held over a rolled half is a separate path.

### N9 (C, both) Six scroll bars answer a press on a window that covers them

- Where: Molecules.lua:1305-1345 (ZeD.Molecules.scrollBar skips its cover test when win is nil), called with nil at MapsTabExt.lua:577, ZeD_ConsolePages.lua:197 and 480, ZeD_DebugConsole.lua:1518, 1731 and 1933. main: Molecules.lua:1301; MapsTabExt.lua:575; the console files are identical
- Case: The shared scroll bar polls the raw button and tests what is on top only through the window it is given. These six calls give none: the map's side list, and the Lua console's help, commands, side, filters and log lists. With another window over the bar, a press on that window at the bar's place pages or drags the covered list. Harm is a list scrolled out of sight. The console is always on top, so there it needs another always-on-top window or menu over it. Proven by reading only.
- Fix: Pass the window in all six calls (win in MapsTabExt and ZeD_ConsolePages, self in ZeD_DebugConsole) in place of nil.
- Second look: In ZeD.Molecules.scrollBar the only cover test is 'if inside and win and win.pointerOn and not win:pointerOn()', which is skipped when win is nil. A fresh press inside the rectangle then starts the arrow, track or thumb. A grep finds exactly six calls passing nil: MapsTabExt.lua:577, ZeD_ConsolePages.lua:197 and 480, ZeD_DebugConsole.lua:1518, 1731 and 1933. Every other call passes a window. I found no check before those calls.

The console is always on top, but so are the chat, Messages, the keyboard map and ZeD's menus, so it can be covered too. The effect is only a list scrolled out of place. Both lines have it. By reading only.
- On the fix: For the console, passing self is right: ZeD_DebugConsoleWindow derives from ZeD_Window, so it has pointerOn. For the map, do not pass win. The nil there is deliberate (comment at MapsTabExt.lua:573-575): the side list can also draw in the map's pop-out, a different window, and win:pointerOn() would then be false and kill the bar there. Pass the window that is drawing instead: win._mapPopout when the target is the pop-out's panel, else win. The bar's state is then kept on that window under the key map:side, which is fine.

### N10 (C, both) Drawing an animal zone starts when the player drags any window other than Character or World

- Where: AnimalsTab.lua:901, with AT._overZeD at 252-256. main: the same lines
- Case: While the zone page waits for the first corner, the tab polls isMouseButtonDown(0) and starts a rectangle at the tile under the pointer unless AT._overZeD says a ZeD window is there. That test knows only the World and Character windows. A press on the chat, Messages, a pop-out or one of the game's own windows, dragged far enough, draws a zone rectangle on the ground behind it, and on release the page goes on to its confirm question if the size is allowed. A small one resets by itself, and the player can cancel, so no zone is made without a yes. Proven by reading only.
- Fix: In AT._overZeD, also return true when any visible interface element is under the pointer (walk UIManager.getUI() with isVisible and isPointOver, skipping full-screen layers), not only the two windows.
- Second look: updateZoneCreateMouse (AnimalsTab.lua:878-936) runs on each drawn frame of the zone page. In the idle phase a new press starts a rectangle unless AT._overZeD(pn) is true. AT._overZeD (252-256) checks only that player's World and Character windows, by rectangle. There is no test for the chat, Messages, pop-outs, menus or the game's own windows.

Holding and moving updates the far corner. On release a size of 2 to 40 tiles each way (535-536) goes to the confirm phase, and anything smaller resets. No zone is made without Create, so the harm is a stray rectangle and a question to cancel. Both lines have the same code at the same lines. By reading only.
- On the fix: The idea is right. Walking UIManager.getUI() has to skip full-screen see-through layers, or no corner could ever be placed. ZeD_MenuItems.lua:403-409 already does such a walk with a 'fills' test and can be the model. Keep the present two-window test as it is and add the walk after it.

### N11 (C, both) Looks: Save outfit writes over a saved outfit with no question, and offers the loaded outfit's own name

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuLooks.lua:831-838 (saveOutfit), 863-880 (setConfirm offers savedBuilds' picked name), 155 (Return in the field saves). main: ZeD_MainMenuLooks.lua:555-562, 587 on, 113
- Case: New game, Looks, Outfits, load outfit A, change the clothes and hair, Outfits > Save outfit. The field opens holding "A", selected, because setConfirm takes savedBuilds.options[selected] first. Press Return, or A on the controller (the hand lands on Save). saveOutfit calls saveBuildValidate, which checks only for bad characters (CharacterCreationMain.lua:365-368), then the game's saveBuildStep2 replaces A in the saved outfits file. The old outfit is gone with no question and no spare. Typing any other outfit's name does the same. Traits, the twin page, was fixed for exactly this (ZeD_MainMenuTraits.lua:231-246, NG51: "a name a build already has asks first"). The game's own screen also overwrites with no question, but it offers the character's name, never the loaded outfit's (370-377). Proved by reading; not run in the game.
- Fix: As Traits: in saveOutfit(replace), if the name is in CharacterCreationMain.readSavedOutfitFile() and replace is not set, keep it in self._replaceName and setConfirm("replace"). Add replace = "confirm:no" to SAFE_ANSWER and a band with Cancel and a red Replace that names the outfit.
- Second look: Read, not run in the game. setConfirm("save") offers savedBuilds' picked name. saveOutfit only runs saveBuildValidate (bad characters). The game's saveBuildStep2 then sets builds[savename] and writes the whole file, so the old outfit is gone with no question and no spare. Same on main. Traits asks for the same case (ZeD_MainMenuTraits.lua:233-246).

Graded down from B because the contrast with the game is weaker than claimed. Loading an outfit also restores its saved forename and surname (CharacterCreationMain:loadOutfit), and the game offers forename plus surname. For an outfit saved under the offered name, the game therefore offers that same name and overwrites it too. The combo starts with nothing picked (selected = 0), so an outfit the player did not load is never offered.
- On the fix: CharacterCreationMain has no presetExists (only the occupation page has it), so test CharacterCreationMain.readSavedOutfitFile()[name], or look through savedBuilds.options. ZeD_TIYLLooks (ModSupport/TIYL_Looks.lua:200-227) inherits saveOutfit but draws its own band, so it needs a "replace" branch too. Without one, the question would be open with no buttons for it. TIYL_Traits.lua:430 has the model.

### N12 (C, both) Console scratchpad: clicking a snippet throws away the script being typed

- Where: 42/media/lua/client/ZeD/ZeD_DebugConsole.lua:1557-1569 (useSide), 878-884 (loadCode). main: the same lines (identical file)
- Case: Type a script in the scratchpad without running it, then click a snippet in the column (or press A on it). useSide calls loadCode(s.code, nil), which sets the box's text. The typed script is kept nowhere: the history only holds runs, and self.pdraft is not set. The next branch, for a kept run, does save it ("self.pdraft = self.phi == nil and self:padText() or self.pdraft"), and Down brings it back from there. For a snippet, Up then stores the snippet's own text as the draft (padHistory, 817), so there is no way back. Proved by reading; not run in the game.
- Fix: In the "snip" branch, when self.phi is nil and the box is not blank and not a saved snippet's own code, put the typed text where Up can reach it (S.addHistory(self:padText()) before loadCode).
- Second look: Read, not run in the game. useSide's "snip" branch (ZeD_DebugConsole.lua:1562-1564) calls loadCode(s.code, nil), and _padSet puts the snippet in the box. pdraft is not set, and only S.run adds to the history. With phi nil, Down returns false, and Up stores the snippet's own text as the draft (815-818). The typed words are therefore in no variable or file. The branch for a kept run right below does save the draft. The two lines share the same file.
- On the fix: S.addHistory would write a script that never ran into the kept runs, whose file head says "the last runs". That works but changes what the list means. The other way is to keep the text in memory: in the "snip" branch set pdraft as the "hist" branch does, and let Down with phi nil bring pdraft back while the box still holds the loaded snippet.

### N13 (C, both) Sandbox: Save as preset writes over a preset of the same name with no question

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuSandbox.lua:563-600 (savePreset), 624-640 (SAFE_ANSWER and the offered name). main: 561-598, 627 on
- Case: New game, Sandbox, pick your own preset "Mine", change settings, Save as preset. The field offers "Mine", and Return saves over it. With a built-in preset picked, typing "Mine" replaces it too. No question, no spare. The note above SAFE_ANSWER says "Save as preset loses nothing and lands on Save", which is not so for a name in use. The game's own dialog overwrites the same way (SandboxOptions.lua:970-976, 1020-1045), so this is no worse than the game; the Traits page asks for the same case. Proved by reading; not run in the game.
- Fix: The same "replace" question as Traits when a userDefined preset has that name (s.presets holds them), landing on Cancel.
- Second look: Read, not run in the game. setConfirm("save") offers the picked user preset's own name. savePreset checks only SandboxOptions.isValidPresetName, then the preset file is written. In the jar, savePresetFile checks the name and calls writeTextFile with nothing that tests for an existing file. There is no question on the way. Same on main.

The game behaves the same: its dialog offers the picked user preset's name, or "New", and overwrites. So this is no worse than the game, and saving over the preset you picked is often what is wanted. The case that can surprise: with a built-in preset picked, ZeD always offers the same default name (UI_ZeD_Sandbox_NewPresetName), so accepting it twice replaces the first preset. The note that Save as preset "loses nothing" is wrong for a name in use.
- On the fix: Check s.presets for an entry with p.userDefined and that name; a built-in of the same name must not ask. Server and the in-game Sandbox derive from this window, so check that they do not reach savePreset, or that their bands know the new "replace" question. A smaller fix for the surprising case is to number the default name past the ones in use, as Traits does.


### N14 (C, both, new with punch 328) Options: a move answered with Apply is made again by the next visit's Back

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua:785-801 (finish), 863-876 (apply), 896-902 (answerRestart), 1038-1040 (setConfirm). Came in with 5a313d984 on main and 820771a3a on bridges-12. Not in 1.1.7 or 1.2.3.
- Case: At the main menu change a setting, pick Mods from the menu bar and answer Apply. Mods opens, as it should. Open Options again, change nothing and press Back: Mods opens once more, not the main window. When the first move was Quit, Back asks about quitting.
- Why: apply(true) shuts the question and then puts the held move back on the window (line 869; line 900 after the restart note). finish() reads it, but its own setConfirm(false) returns at once because the question is already shut, so the move is never cleared. onShow does not clear it either.
- Fix: in finish(), right after the line `if go and mo() and mo().resetLua then go = nil end`:

```lua
    self._leaveGo = nil   -- (used up: setConfirm below does nothing when Apply has shut the question already)
```

- In the game (d9a51de3f, main menu, a setting changed, Mods picked from the bar, Apply): Options opened again and Back brought up Mods. With the fix Back goes to the main window: 12 checks, all pass. The script is ZeDUI/tools/qa/mu_optback.lua (tag optb).
- sims/menu_leave_sim.lua beside this file is your check with three more lines for the next visit: 74 checks, 3 failed on today's code, 0 failed with the fix. Copy it over ZeDUI/tools/qa with the fix.
- Looked at and right: after "Keep these screen settings?" the held move is dropped and the main window comes. The game starts its Lua again there (MainOptions.lua:3373), so a move made first would be lost anyway.

### N15 (B, both, and in 1.1.7) A tab scrolled out of the strip's sight can't be opened by its key, by the wheel or by a button

- Where: 42/media/lua/client/ZeD/Overrides/CharacterInfo.lua:61-123 (openTab), ZeD_WorldWindow.lua:7362-7413 (openTab), ZeD_DpadWheels.lua:887-911 (the wheels' charTab), ModSupport/SPNCC.lua:1187-1212 (openTab). The strips: ZeD_CharacterWindow.lua:3725-3748 and 3938, ZeD_WorldWindow.lua:2140-2160 and 2307. Line numbers are 1.2's; the code is the same on main and in 1.1.7.
- Case: A strip scrolls when its window is short, or when it holds more tabs than fit. At the default size about nine fit. The Character window has seven, and Radio, Cooking, Server and any page a mod adds come on top; the World window has seven, and Vehicle, Fishing, Admin and the rest come on top. Then the game's own Skills, Health, Info and Protection keys, the wheel on the controller, the HUD's Health button and every "Open" button in ZeD do nothing for a tab that is out of sight. Seen in the game at 4K with both windows dragged to their shortest (five tabs in sight): the Skills key, the wheel's Skills and openTab for Animals all did nothing.
- Why: each of these presses the tab through its spot on the strip, and the strip gives a spot only to tabs in sight. After 20 frames it stops trying. openTab has already answered true, so the game's own page does not come either.
- It is also behind the failed Skills and Radio lines in your noon release test (00_rt_nodebug_watch: rt_win, rt_inv, rt_cards, rt_hud, rt_media, rt_tour). The frame catcher gave the Character window four extra pages, so Skills was out of sight. e0d1be875 stops the catcher doing that, so those lines will pass again without this fault being fixed.
- Fix, tried in the game: tell the strip which tab is wanted, and it scrolls there on its next draw. Five files, the same words on both lines (on bridges-12 from dec6085dd on, the lines around the wheels' one and SPNCC.lua's one have changed; tried_fixes_1.2.patch has them in the right places):

```diff
ZeD_CharacterWindow.lua
@@ -3725,5 +3725,6 @@
 local function tabStripFollow(win, viewH, scrollOff, maxScroll, focusedId)
-    local tgt = focusedId or win._activeTab
+    -- (_tabWant: a tab a key, a wheel or a button asked for while it was scrolled out of the strip, where it has no spot to press)
+    local tgt = win._tabWant or focusedId or win._activeTab
     local isPad = focusedId ~= nil
-    if tgt == win._tabFollowId and isPad == win._tabFollowPad then return scrollOff end
+    if not win._tabWant and tgt == win._tabFollowId and isPad == win._tabFollowPad then return scrollOff end
     win._tabFollowId, win._tabFollowPad = tgt, isPad
ZeD_WorldWindow.lua
@@ -2140,5 +2140,6 @@
 local function worldTabStripFollow(win, viewH, scrollOff, maxScroll, focusedId)
-    local tgt = focusedId or win._activeTab
+    -- (_tabWant: a tab a key, a wheel or a button asked for while it was scrolled out of the strip, where it has no spot to press)
+    local tgt = win._tabWant or focusedId or win._activeTab
     local isPad = focusedId ~= nil
-    if tgt == win._tabFollowId and isPad == win._tabFollowPad then return scrollOff end
+    if not win._tabWant and tgt == win._tabFollowId and isPad == win._tabFollowPad then return scrollOff end
     win._tabFollowId, win._tabFollowPad = tgt, isPad
@@ -7393,3 +7394,3 @@
                 if z.id == "tab:" .. tabId then
-                    wantClick = false
+                    wantClick, win._tabWant = false, nil
                     strip:onMouseDown(z.x + 2, z.y + 2)
@@ -7402,2 +7403,3 @@
     if not attempt() then
+        win._tabWant = tabId   -- (out of the strip's sight: it scrolls there on its next draw)
         local tries = 0
@@ -7405,3 +7407,3 @@
             tries = tries + 1
-            if attempt() or tries >= 20 then Events.OnTick.Remove(tick) end
+            if attempt() or tries >= 20 then win._tabWant = nil; Events.OnTick.Remove(tick) end
         end
Overrides/CharacterInfo.lua
@@ -101,3 +101,3 @@
             if z.id == "tab:" .. tabId then
-                pending = false
+                pending, win._tabWant = false, nil
                 strip:onMouseDown(z.x + 2, z.y + 2)
@@ -112,2 +112,3 @@
         local ev = Events.OnRenderTick or Events.OnTick
+        win._tabWant = tabId   -- (out of the strip's sight: it scrolls there on its next draw)
         local tries = 0
@@ -115,3 +116,3 @@
             tries = tries + 1
-            if attempt() or tries >= 20 then ev.Remove(tick) end
+            if attempt() or tries >= 20 then win._tabWant = nil; ev.Remove(tick) end
         end
ZeD_DpadWheels.lua
@@ -903,4 +903,6 @@
             end
+            if not done then win._tabWant = id end   -- (out of the strip's sight: it scrolls there on its next draw)
         end
         if done or tries >= 30 then
+            if win then win._tabWant = nil end
             Events.OnTick.Remove(tick)
ModSupport/SPNCC.lua
@@ -1202,4 +1202,6 @@
             end
+            if not done then win._tabWant = TAB_ID end   -- (out of the strip's sight: it scrolls there on its next draw)
         end
         if done or tries >= 60 then
+            if win then win._tabWant = nil end
             Events.OnPreUIDraw.Remove(tick)
```

- Tried: in the game with the fix, the Skills key, the wheel and the World window's openTab all open their tab in the shortest window; a tab that is not there (Radio with no radio) still opens nothing and leaves nothing waiting. The key also folds the open Skills tab when it has been wheeled out of sight. With both windows at their shortest (five tabs in sight): on today's code 5 checks pass and 3 fail, with the fix 10 pass and 0 fail (two more were added for the fold and for a tab that is not there).
- Your 45 sims that read these files give the same results with the fix as without it.
- The check: ZeDUI/tools/qa/ig_tabkey.lua (tag tbk). On today's code three of its lines fail and one more for the fold; with the fix all pass.

### N16 (B, both, and in 1.1.7) New server settings are lost, and every mod goes off, when ZeD is not among the mods picked for the server

- Where: 42/media/lua/client/ZeD/ZeD_MainMenuServer.lua:85-94 (modsNext) and 101-129 (newAfterReload).
- Case: Host, Manage settings, New, a name, Next. A new server starts with no mods. Press Next again, or pick mods without ZeD. The game loads its Lua again with only the server's mods, so ZeD goes away too: the game's own Manage server settings screen comes up, its list is empty and the new settings are gone. Anyone with ZeD and one more mod on meets it.
- Seen in the game on d9a51de3f: after Next, ZeD and Lifestyle are both off and the list has 0 servers. Back, and Back again, end at the game's own main menu with both still off. They come back when a save is loaded, or by New game and its Back.
- It is the other half of punch 315, which makes the new settings again after that reload but can only do so when ZeD is loaded after it. The game does the same without ZeD. ZeD stands in for this screen, so it can hold it together.
- With the fix, in the game: one reload, then ZeD's editor on the new settings under the name given, the server's own list of mods empty as picked, and Cancel comes back to ZeD's list with both mods on again. No server file is written before Save.
- Fix, tried in the game: ZeD stays on through that one reload, and the mods picked are kept beside it. The same lines fit both branches and 1.1.7.

```diff
@@ -82,12 +82,29 @@
     for i = 1, #a do if a[i] ~= b[i] then return false end end
     return true
 end
+-- PICKED: the mods picked for new settings and, in its other list, the settings' name, kept through that reload
+-- (one of the game's own lists, ActiveMods.getById makes it; it outlives the reload and is never written to disk).
+local PICKED = "ZeD_newServer"
 local function modsNext(cw)
     local ids = {}
     for _, it in ipairs(cw.listbox.items) do ids[#ids + 1] = it.item.modID end
-    if not onlyZeDDiffers(ids) then byGame(cw, cw.onButtonNext); return end
     local orig = ActiveMods.requiresResetLua
     local keep = function() return false end
+    if not onlyZeDDiffers(ids) then
+        local name, mgr = cw.settings:getName(), getServerSettingsManager()
+        if not mgr:isValidNewName(name) then byGame(cw, cw.onButtonNext); return end   -- saved: the game reopens it
+        -- (QA, Dec 22 2026: new settings with ZeD not among the mods picked, or with none picked. The reload put ZeD
+        -- away as well, so the game's own empty list came up and the new settings were gone.) ZeD stays on through
+        -- the reload; the server's own list of mods stays as picked.
+        local am = ActiveMods.getById(PICKED)
+        am:clear()
+        for _, id in ipairs(ids) do am:getMods():add(id) end
+        am:getMapOrder():add(name)
+        keep = function(list)
+            if not list:isModActive(ZED_ID) then list:setModActive(ZED_ID, true) end
+            return orig(list)
+        end
+    end
     ActiveMods.requiresResetLua = keep
     local ran = byGame(cw, cw.onButtonNext, function() if ActiveMods.requiresResetLua == keep then ActiveMods.requiresResetLua = orig end end)
     if not ran then ActiveMods.requiresResetLua = orig end
@@ -109,11 +126,12 @@
     if S.pageEdit:getIsVisible() then return false end
     local mgr = getServerSettingsManager and getServerSettingsManager()
     if not (mgr and mgr:isValidNewName(name)) then return false end   -- saved: the game reopened it
-    local am = ActiveMods.getById("serversettings")
-    local list = am and am:getMods()
+    local am = ActiveMods.getById(PICKED)
+    local list, whose = am:getMods(), am:getMapOrder()
+    if whose:size() ~= 1 or whose:get(0) ~= name then return false end
     local mods = {}
-    for i = 0, (list and list:size() or 0) - 1 do mods[#mods + 1] = list:get(i) end
-    if #mods == 0 then return false end
+    for i = 0, list:size() - 1 do mods[#mods + 1] = list:get(i) end
+    am:clear()
     if S.pageStart then S.pageStart:setVisible(false) end
     S.pageNew:aboutToShow()
     S.pageNew.entry:setText(name)
```

- sims/server_new_reload_sim.lua beside this file runs the real modsNext and newAfterReload through the whole way: 35 checks, 18 failed on today's code (9 for the fault itself, the rest because the picks are kept in another place now), 0 failed with the fix on 1.2, on main and on 1.1.7. Copy it over ZeDUI/tools/qa with the fix. gamecall_sim, menu_leave_sim, newgame_menu_fixes_sim and start_mods_sim give the same results with it.
- Saved settings are left to the game, as in punch 315: Edit on a server without ZeD still opens in the game's own editor, and nothing is lost there.
- The in-game check: ZeDUI/tools/qa/mu_newserver.lua (tag nsv), then mu_newserver2.lua (tag nsw) after the reload.

### N17 (A, both, and in 1.1.7) New game can start a world without the player's mods

- Where: 42/media/lua/client/ZeD/ZeD_MainMenu.lua:1028-1036 (MM.act.newGame). The way there: ZeD_MainMenuServer.lua, askLeave, which lets an editor with nothing changed go.
- Case: Host, Manage settings, and open a server (or a new one) whose mods are not the ones on at the menu. The game loads its Lua again with the server's mods, as it does without ZeD. Look around, change nothing, then pick New game from the menu bar or an icon. The game itself has only Cancel and Save there, and both bring the player's mods back. ZeD's menu bar goes past them, so the server's mods stay loaded.
- Why it matters: the game starts a new world with whatever is loaded, and only writes the player's list into the save's mods.txt (GameLoadingState.enter; it never compares the two). So the first sitting of that world runs without the player's mods, and the parts of the map made in it never get what a map mod would have put there. Nothing says so. Rare, but it can't be put right afterwards.
- Continue, Load and Tutorial compare the lists themselves and are right.
- In the game (24c751a91, 42.23.0, ZeD and Lifestyle on, a throwaway save): New, a name, Next with no mods picked, then New game from the menu bar. New game opened with ZeD alone loaded, the world started, and inside it ZeD was the only mod; its mods.txt lists both. With the fix the game loads its Lua again, New game opens with both mods loaded, and both are on in the world.
- Fix, tried in the game: the game's own reload for a new game's mods (the one its mod picker uses). It comes back to New game by itself.

```diff
@@ -1030,7 +1030,20 @@ MM.act = {
         local m = ms()
         if not m or m.delay > 0 then return end
         clickSound()
-        pcall(function() ActiveMods.getById("currentGame"):copyFrom(ActiveMods.getById("default")) end)
+        local other = false
+        pcall(function()
+            local cur = ActiveMods.getById("currentGame")
+            cur:copyFrom(ActiveMods.getById("default"))
+            other = ActiveMods.requiresResetLua(cur)
+        end)
+        -- (QA, Dec 22 2026: Server settings left by the menu bar or an icon, with nothing changed, keeps the server's
+        -- mods loaded. The game starts a new world with whatever is loaded and only writes the player's list into the
+        -- save, so that world began without the player's mods.) The game's own reload for a new game's mods: it comes
+        -- back to this window.
+        if other then
+            if not MM.leaveGuard(MM.act.newGame, "newgame") then getCore():DelayResetLua("currentGame", "NewGameMods") end
+            return
+        end
         MM.showView("newgame")
     end,
     load      = function()
```

- sims/new_game_mods_sim.lua beside this file: 7 checks, 2 failed on today's code, 0 failed with the fix on 1.2, on main and on 1.1.7. With edits not saved it still asks first. The in-game check: ZeDUI/tools/qa/mu_newserver.lua (tag nsv), then mu_srvleave.lua (svl) and, after the second reload, mu_srvleave2.lua (svm).

### N18 (A, both, and in 1.1.7) The settings of every mod that is off are lost when ZeD saves one of its own

- Where: the fault is the game's (42.23, client/PZAPI/ModOptions.lua:286-288; older builds were not looked at). Its save puts the lines of mods that are off back with write(line), and GameFile.lines() gives lines without their line breaks. ZeD calls that save at every change to one of its own settings: Settings.lua:91-94 and all that goes through it, EquipDoll.lua:282, ZeD_StepAside.lua:597, ZeD_MainMenu.lua (MM's own saves), ZeD_ModSettings.lua:143 and 173.
- Case: turn a mod off, or play a save that does not have it. Change one ZeD setting (the theme, the Equip tab's list or doll, the light map). Now the settings of every mod that is off stand in one long line of Zomboid/Lua/ModOptions.ini. Turn the mod on again: all of its settings are back at their defaults.
- Apply in the game's Options does the same without ZeD. But ZeD saves at each such click, so with ZeD on it is close to certain, and to the player it is ZeD that lost them.
- Seen for real: the ModOptions.ini on this PC has another mod's ten settings and two of ZeD's own run together in line 67. The two are Restock and Loadouts: 1.2's settings, saved over by 1.1.7. So a player who goes back to stable loses those as well.
- In the game (24c751a91, main menu, a copy of that file with three more settings of a mod that is off): one save of ZeD's put the three into the long line too. With the fix the start took the long line apart (12 settings) and after ZeD's save all 13 had lines of their own.
- Fix, tried in the game: one new file, 42/media/lua/client/ZeD/ZeD_OptionLines.lua, and one line in Settings.lua that asks for it first (both in the two patches). It goes around the game's own save, so Apply in Options is right too: each of those lines gets its line break first. And as it loads it takes a file apart where they had already run together, so settings lost this way come back if that mod has not been on since. A setting with a line of its own keeps that one. Nothing is written when nothing had run together, and a later game that writes the breaks itself gets none twice.
- sims/option_lines_sim.lua beside this file runs the game's own ModOptions.lua: 17 checks, 12 failed on today's code, 0 failed with the fix. The require line adds no local to Settings.lua's main chunk, so the 200 limit is not touched.
- If you want it smaller: the save half is the one that matters. The other half gives players back what they have lost so far.
