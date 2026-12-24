-- ZeDUI/tools/qa/fx_rest.lua  (Dec 23 2026, QA; tag fx_rest): IN GAME, single player, 1.2.5 only, after zedqa_prelude.lua and
-- rt_kit.lua, with the four mods of fx_rest_mods.txt on. Punch 336 as the 1.2 line has it, "the lists at rest": a list nobody
-- touches is played back from its last draw, and what leaned on a real draw in every redraw went wrong. The ids are those of
-- section 9 of ZeDUI/qa/bughunt_20261222/read_of_fixes.md; until now only lists_at_rest_sim.lua had proved the mends.
--   rows-1   the wheel one crate too far and back, then a quick press on a row: it takes the thing that is seen (24 tries)
--   rows-4   a crate on show again after a second and more says what its things are now
--   press-1  Immersive Searching (3760450908) is told of each crate picked, by a click and by the wheel
--   shows-1  Loot Tracker (3823828778) counts a crate looked into for its second and a half
--   press-5  a click on a stack's arrow so quick that it falls between two redraws opens the stack at once
--   press-3  the open Filter narrows the list as soon as it has the words typed
--   shows-3  a thing that changed under the pointer does not go back to its old words when the pointer leaves it
--   shows-2  the bag beside the main inventory: a changed thing shows its new state within about half a second
--   shows-4  two crates side by side in the World window come to rest (real draws counted, a second)
--   press-7  a moved thing stands in one list, never in both or in none for longer than a blink
--   press-8  Same type lights at once with some thousands of things in reach
--   press-6  Multi-Slot (3841153250): the reason a drop was refused stands about 2.5 s without a gap
--   press-4  the marks another mod draws on rows (Has Been Read, 2544353492) are read on at the pace RowMarks sets itself
-- Run on 1.2.5 with those mends taken out again, twelve of the thirteen fail; rows-1 passes there too, so in the game it proves nothing yet:
-- its proof is still lists_at_rest_sim.lua's.
-- Left out: press-2 (the right button held to aim: the game itself asks for that button, a stand-in would aim nothing), rows-2
-- (rows lit by Same type for 0.3 s too long: a wash of color, not a word that can be read back), rows-3 (a row that throws: it
-- would have to be broken by hand, the sim has it), the count in a heading of press-7 (its words are not the list's own to read).
--
-- How it reads what is SEEN: while a list draws (InventoryRenderer.rested, asked by both windows in each redraw), the words it
-- hands to the game are noted with their places, played back or drawn anew; and how often it draws for real is counted there.
-- How it presses: right after a redraw and before the next, as the game hands on the mouse, with the pointer and the left button
-- stood in. Nothing here wakes the lists (fx_lists.lua does, on every step): they are at rest when a try begins.
-- It puts back: the hands, every thing and every crate, the picks, sorts, folds, columns and grid choices, the Filter, the New
-- marks' record, Multi-Slot's places of its crates, the input mode, the windows' places. A part whose set-up fails says so in one
-- failing check with its id, and the next part goes on.
if not RT then error("fx_rest: rt_kit.lua first") end
local Q = RT.make("fx_rest")
Q.maxMs = 480000             -- (past eight minutes it stops pressing and goes to the put-back; the runner's line: timeout=600)
Q.maySkip = {}
local S = { p = RT.p, pn = RT.pn, made = {}, grid = {}, crates = {}, small = {}, big = {}, watch = {}, overs = {}, ok = false, dead = false,
    part = "set-up", btn = false, shown = 0 }
local H, NIL = {}, {}
local F, D, IR = ZeD.Input.Focus, ZeD.Input.Detector, ZeD.InventoryRenderer

-- ===================================================================== steps: a part whose set-up failed is passed over
local function run(fn, ok)
    local good, err = pcall(fn, ok)
    if good then return end
    S.ok = false
    error(tostring(err))
end
local function step(n, fn) Q.step(n, function() if not S.dead then run(fn) end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() if S.dead then return true end; return cond() end, function(ok) if not S.dead then run(fn, ok) end end)
end
local function on(n, fn) step(n, function() if S.ok then fn() end end) end
local function onWait(n, max, cond, fn)
    waitFor(n, max, function() if not S.ok then return true end; return cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function part(n, name, fn)
    step(n, function()
        S.part, S.ok, S.play, S.q, S.look, S.btn, S.err = name, true, nil, nil, nil, false, nil
        H.away()
        fn()
    end)
end
-- real time at rest: nothing is pressed, nothing is drawn anew
local function rest(ms)
    local st = {}
    onWait(1, math.floor(ms / 3) + 900, function()
        st.t = st.t or getTimestampMs()
        return getTimestampMs() - st.t >= ms
    end, function() end)
end
-- the set-up of a part: a failing check when it is not there, and the part's other steps do nothing
function H.need(ok, what, detail)
    if ok then return true end
    S.ok = false
    Q.check(false, "set-up: " .. S.part .. ": " .. what, detail)
    return false
end
-- what H.play set going has run, and nothing in it or in what reads the redraws threw
local function played(what)
    onWait(1, 500, function() return S.play == nil end, function(ok)
        H.need(ok and S.err == nil, what .. ": the presses ran", S.err or "still running")
        S.err = nil
    end)
end

-- ===================================================================== the pointer and the button, stood in for the whole run
function H.point(x, y) S.px, S.py = x, y end
function H.pointOn(c, x, y) H.point(c:getAbsoluteX() + x, c:getAbsoluteY() + y) end
function H.under(w, x, y) return w ~= nil and x >= w:getX() and x < w:getX() + w:getWidth() and y >= w:getY() and y < w:getY() + w:getHeight() end
-- a place of the screen that lies on neither window
function H.away()
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    for _, at in ipairs({ { sw / 2, sh / 2 }, { sw / 2, 5 }, { 5, sh / 2 }, { sw - 5, sh / 2 }, { sw / 2, sh - 5 } }) do
        local x, y = math.floor(at[1]), math.floor(at[2])
        if not H.under(RT.cw(), x, y) and not H.under(RT.ww(), x, y) then H.point(x, y); return true end
    end
    H.point(5, 5)
    return false
end
function H.standIn()
    S.was = { getMouseX, getMouseY, isMouseButtonDown }
    S.px, S.py = 5, 5
    getMouseX = function() return S.px end
    getMouseY = function() return S.py end
    isMouseButtonDown = function(b)
        if b == 0 and S.btn then return true end
        return S.was[3](b)
    end
end
-- is the pointer over this panel: the stood-in one's answer (the real one lies wherever it was left)
function H.overStand(c)
    if not c then return end
    S.overs[#S.overs + 1] = c
    c.isMouseOver = function(self)
        local x, y = S.px - self:getAbsoluteX(), S.py - self:getAbsoluteY()
        return x >= 0 and y >= 0 and x < self:getWidth() and y < self:getHeight()
    end
end
function H.standOut()
    for _, c in ipairs(S.overs) do c.isMouseOver = nil end
    S.overs = {}
    if S.was then getMouseX, getMouseY, isMouseButtonDown = S.was[1], S.was[2], S.was[3]; S.was = nil end
end
-- asked once a frame: the controller's marks go out when the pointer moves; true when none shows
function H.marksOff()
    if not F.cuesVisible(S.pn) then return true end
    S.wob = (S.wob or 0) + 1
    H.point((S.wob % 2 == 0) and 5 or 205, 5)
    return false
end
-- the left button goes down and up on a panel, never as the second click of a pair
function H.down(c, x, y)
    H.pointOn(c, x, y)
    S.btn = true
    c._zedLastClick, c._emptyPress = nil, nil
    c:onMouseDown(x, y)
end
function H.up(c, x, y) S.btn = false; c:onMouseUp(x, y) end

-- ===================================================================== after each redraw: what was seen, then what is pressed next
-- S.q: a question put to each redraw until its answer is yes: { t = asked at, cond = f }; then done = the clock, n = redraws, ms
function H.ask(cond, t) S.q = { t = t or getTimestampMs(), n = 0, cond = cond, real = H.real() } end
function H.answered() return S.q ~= nil and S.q.done ~= nil end
-- seen in the third redraw at the latest or within 60 ms: what a mend gives; a list at rest is looked at every 60 to 240 ms
function H.atOnce(q) return q ~= nil and q.done ~= nil and (q.n <= 3 or q.ms <= 60) end
-- S.play: { { ms, f }, ... }, each f run after the first redraw at or past its ms, one a redraw
function H.play(list) S.play = { i = 1, list = list } end
function H.try(fn, now)
    local ok, err = pcall(fn, now)
    if not ok then S.err = S.err or tostring(err) end
    return ok, err
end
function H.after()
    local now = getTimestampMs()
    S.shown = S.shown + 1
    local q = S.q
    if q and not q.done then
        q.n = q.n + 1
        local ok, yes = H.try(q.cond, now)
        if ok and yes then q.done, q.ms, q.draws = now, now - q.t, H.real() - q.real end
    end
    if S.look then H.try(S.look, now) end
    local P = S.play
    if P then
        P.t0 = P.t0 or now
        local e = P.list[P.i]
        if e and now - P.t0 >= e[1] then P.i = P.i + 1; H.try(e[2], now) end
        if P.i > #P.list then S.play = nil end
    end
    S.last = now
end

-- ===================================================================== what a list draws, noted redraw by redraw
-- a stand-in for the panel's Java side while its list draws: each word is noted with its place, and every call goes on
function H.ghost(w, real)
    local function note(str, x, y)
        local n = w.n + 1
        w.n, w.s[n], w.x[n], w.y[n] = n, tostring(str), x, y
    end
    local G = {}
    for _, name in ipairs({ "DrawText", "DrawTextRight", "DrawTextCentre" }) do
        G[name] = function(_, font, str, x, y, ...)
            note(str, x, y)
            return real[name](real, font, str, x, y, ...)
        end
    end
    return setmetatable(G, { __index = function(t, name)
        local fn = function(_, ...) return real[name](real, ...) end
        t[name] = fn
        return fn
    end })
end
function H.watchList(c)
    S.watch[c] = { n = 0, s = {}, x = {}, y = {}, real = 0 }
end
function H.wrapRested()
    if S.restedWas then return end
    local was = IR.rested
    S.restedWas = was
    IR.rested = function(self, win, draw)
        local w = S.watch[self]
        local jo = self.javaObject
        if not w or jo == nil then return was(self, win, draw) end
        if w.of ~= draw then
            w.of = draw
            w.draw = function(p) w.real = w.real + 1; return w.of(p) end
        end
        if w.jo ~= jo then w.jo, w.g = jo, H.ghost(w, jo) end
        w.n = 0
        self.javaObject = w.g
        local ok, err = pcall(was, self, win, w.draw)
        self.javaObject = jo
        if not ok then error(tostring(err)) end
    end
end
function H.cc() local w = RT.cw(); return w and w._mainContent end
function H.wc() local w = RT.ww(); return w and w._mainContent end
-- the real draws of the list a part looks at (S.on: a function giving it) so far
function H.real()
    local w = S.on and S.watch[S.on()]
    return w and w.real or 0
end
-- was exactly this said in the list's last redraw?
function H.has(c, str)
    local w = S.watch[c]
    for i = 1, w and w.n or 0 do if w.s[i] == str then return true end end
    return false
end
-- how many of its words begin so
function H.count(c, pre)
    local w, n = S.watch[c], 0
    for i = 1, w and w.n or 0 do if string.sub(w.s[i], 1, #pre) == pre then n = n + 1 end end
    return n
end
-- the names of the test's things (a letter and two figures) in the last redraw
function H.seen(c)
    local w, out = S.watch[c], {}
    for i = 1, w and w.n or 0 do if string.match(w.s[i], "^%u%d%d") then out[#out + 1] = w.s[i] end end
    return out
end
-- the name that was drawn on the row at y, nil for none
function H.seenAt(c, y)
    local w, half = S.watch[c], ZeD.TM:getFontHeight(ZeD.T.fontF2) / 2
    for i = 1, w and w.n or 0 do
        if string.match(w.s[i], "^%u%d%d") and math.abs(w.y[i] + half - y) < ZeD.T.rowH / 2 then return w.s[i] end
    end
    return nil
end

-- ===================================================================== things and crates
function H.list(inv)
    local out, it = {}, inv:getItems()
    for i = 0, it:size() - 1 do out[#out + 1] = it:get(i) end
    return out
end
function H.size(inv) return inv:getItems():size() end
function H.inN(list, inv) local n = 0; for _, it in ipairs(list or {}) do if it:getContainer() == inv then n = n + 1 end end; return n end
function H.name(it) return it and tostring(it:getName()) or "nothing" end
function H.make(inv, ft)
    local it = inv:AddItem(ft)
    if not it then return nil end
    it:getModData().ZeDQA_spawned = true
    S.made[#S.made + 1] = it
    return it
end
function H.take(it)
    local wo = it:getWorldItem()
    local sq = wo and wo:getSquare()
    if sq then
        sq:transmitRemoveItemFromSquare(wo)
        wo:removeFromWorld()
        wo:removeFromSquare()
    end
    local c = it:getContainer()
    if c then c:Remove(it) end
end
function H.rename(it, name) it:setName(name); it:setCustomName(true) end
-- n single things in inv, each of another kind, named by a letter and two figures; a kind that dresses its name up is left out
function H.named(inv, letter, n)
    local out = {}
    for _, ft in ipairs(S.kinds) do
        if #out >= n then break end
        local it = H.make(inv, ft)
        if it then
            local name = string.format("%s%02d", letter, #out + 1)
            H.rename(it, name)
            if H.name(it) == name then out[#out + 1] = it else H.take(it) end
        end
    end
    return out
end
H.KINDS = { "Eraser", "Button", "Twigs", "Rope", "Spatula", "RollingPin", "SmallSheetMetal", "Spoon", "Toothbrush", "Comb", "Razor", "Tweezers",
    "CardDeck", "Dice", "Cube", "Yoyo", "ToyBear", "Bell", "Corkscrew", "TinOpener", "Mirror", "Locket", "KitchenTongs", "Whisk", "Doll",
    "Bricktoys", "Rubberducky", "CreditCard", "Camera", "Earbuds", "Remote", "Pillow", "Hinge", "Doorknob", "RubberBand", "Frame", "Whistle",
    "Harmonica", "Straw2", "HolePuncher", "Stapler", "Staples", "Yarn", "KnittingNeedles", "Clipboard", "Calculator", "BakingPan", "GridlePan",
    "MuffinTray", "Ladle", "ButterKnife", "Fork" }
H.STEMS = { "Aiming", "Blacksmith", "Butchering", "Carpentry", "Carving", "Cooking", "Electrician", "Farming", "FirstAid", "Fishing", "FlintKnapping",
    "Foraging", "Glassmaking", "Husbandry", "LongBlade", "Maintenance", "Masonry", "Mechanic", "MetalWelding", "Pottery", "Reloading", "Tailoring",
    "Tracking", "Trapping" }
function H.queueEmpty()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    return not q or not q.queue or #q.queue == 0
end
function H.asList(inv, grid)
    local md = S.p:getModData()
    local st = md.ZeD_GridViews or {}
    md.ZeD_GridViews = st
    local key = IR.containerKey(inv, S.p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (st[key] == nil) and NIL or st[key] end
    IR.setGridKey(key, grid == true, S.p)
end
-- for Immersive Searching: gone through already
function H.searched(inv)
    if type(ImmersiveSearching) == "table" and ImmersiveSearching.setSearched then pcall(ImmersiveSearching.setSearched, S.p, inv) end
end
function H.crateOn(sq)
    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    local k = { o = o, inv = o:getContainer(), sq = sq }
    S.crates[#S.crates + 1] = k
    if k.inv then k.inv:setExplored(true); H.searched(k.inv); H.asList(k.inv) end
    return k
end
function H.crateAway(k)
    if not (k and k.o) then return end
    local sq = k.o:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(k.o); sq:RemoveTileObject(k.o) end
    k.o = nil
end

-- ===================================================================== the windows: rows, picks, the strips
function H.zone(c, id)
    for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end
    return nil
end
function H.zoneStarts(c, pre)
    for _, z in ipairs(c and c._hitZones or {}) do
        if type(z.id) == "string" and string.sub(z.id, 1, #pre) == pre then return z end
    end
    return nil
end
-- a place on the row's own part (right of a closed stack's arrow), only where a press would land on it
function H.rowSpot(c, item)
    local z = H.zone(c, item)
    if not z then return nil, nil, "its row is not on screen" end
    local x, y = z.x + math.floor(z.w * 0.6), z.y + math.floor(z.h / 2)
    local hit = c:hitZoneAt(x, y)
    if not (hit and hit.id == item) then return nil, nil, "another zone lies there: " .. tostring(hit and hit.id) end
    return x, y, "on screen"
end
function H.picked(c)
    for it in pairs(c._selectedItems or {}) do return it end
    return nil
end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    w._updateDrawer(c)
end
function H.index(w, inv)
    for i, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return i end end
    return nil
end
-- a click on a button of the Character window's strip (ctrl: with Ctrl held, a column beside the others)
function H.charStrip(inv, ctrl)
    local cw = RT.cw()
    local st, i = cw._containerStrip, H.index(cw, inv)
    local z = i and H.zone(st, i == 1 and "main_toggle" or ("cnt:" .. i))
    if not z then return false end
    H.stripClick(st, z, ctrl, true)
    H.away()
    return true
end
-- (the World window's strip acts on the press, the Character window's on the release)
function H.stripClick(st, z, ctrl, up)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    local was = isCtrlKeyDown
    isCtrlKeyDown = function() return ctrl and true or false end
    local ok, err = pcall(function()
        H.down(st, x, y)
        if up then H.up(st, x, y) end
    end)
    isCtrlKeyDown = was
    if not ok then error(tostring(err)) end
end
function H.worldWords()
    local ww, c = RT.ww(), H.wc()
    local e = ww._containers and ww._containers[ww._activeContainer]
    return "it shows " .. tostring(e and e.name) .. ", names " .. table.concat(H.seen(c), " ") .. "; " .. #(ww._mcSelected or {}) .. " columns, "
        .. #(ww._containers or {}) .. " containers"
end
-- the World list shows this crate alone and has drawn its first thing
function H.worldShows(k)
    local c = H.wc()
    return k ~= nil and c._inventory == k.inv and #(RT.ww()._mcSelected or {}) == 0 and k.things[1] ~= nil and H.has(c, H.name(k.things[1]))
end
-- the crate shown by a real click on its button: the pointer goes there, the button is held 80 ms, the pointer goes away (or stays)
function H.clickCrate(what, getK, plain)
    on(1, function()
        local ww, k = RT.ww(), getK()
        local i = k and H.index(ww, k.inv)
        local st = ww._containerStrip
        local z = i and H.zone(st, i)
        if not H.need(z ~= nil, what .. ": its button is on the strip", H.worldWords()) then return end
        S.clickAt = nil
        H.play({ { 0, function() H.pointOn(st, z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)) end },
            { 40, function(now) S.clickAt = now; H.stripClick(st, z, false) end },
            { 120, function() S.btn = false end },
            { 140, function() H.away() end } })
    end)
    played(what)
    if plain then return end
    onWait(1, 400, function() return H.worldShows(getK()) end, function(ok) H.need(ok, what .. ": the World window shows it", H.worldWords()) end)
end
-- the containers in the wheel's order, and the test's crates beside one of them: { { k = crate, del = the notch to it }, ... }
function H.mine(inv)
    for _, k in ipairs(S.small) do if inv ~= nil and k.inv == inv then return k end end
    return nil
end
function H.beside(inv)
    local ww, o, at, out = RT.ww(), {}, nil, {}
    local cnts = ww._worldListFor or ww._containers or {}
    for _, ci in ipairs(ww._worldListOrder or {}) do o[#o + 1] = cnts[ci] and cnts[ci].inventory or false end
    for i, v in ipairs(o) do if v == inv then at = i end end
    for _, del in ipairs({ 1, -1 }) do
        local k = at and H.mine(o[at + del])
        if k then out[#out + 1] = { k = k, del = del } end
    end
    return out
end
-- the small crate with the most of them beside it
function H.middle()
    local best, most = nil, 0
    for _, k in ipairs(S.small) do
        local n = #H.beside(k.inv)
        if n > most then best, most = k, n end
    end
    return best
end
function H.padOff()
    for _, b in ipairs({ "A", "B", "X" }) do RT.pad(b, nil) end
    F.releaseFocus(S.pn)
    D.setLockedMode("kbm")
end
-- the window as tall as the screen lets it, so more rows are in view (the layout is put back at the end)
function H.tall(w)
    local h = getCore():getScreenHeight() - w:getY() - 60
    if h > w:getHeight() then w:setHeight(h) end
end
function H.average(list) local n = 0; for _, v in ipairs(list) do n = n + v end; return #list > 0 and n / #list or 0 end
function H.worst(list) local n = 0; for _, v in ipairs(list) do n = math.max(n, v) end; return n end
function H.ms(list) local t = {}; for i, v in ipairs(list) do t[i] = tostring(math.floor(v + 0.5)) end; return table.concat(t, " ") end

-- ===================================================================== set-up
Q.step(5, function()
    S.pairWas = RT.isOpen()
    if ZEDQA_HOME then ZEDQA_HOME("fx_rest") end
    RT.pairOpen()
    S.freshWas = ZEDQA_FRESH_STOPS
    S.instWas = S.p:isTimedActionInstantCheat()
    S.p:setTimedActionInstantCheat(true)
    S.hands = { S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem() }
    local md = S.p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.started = true
    H.standIn()
    H.padOff()
    ZEDQA_FRESH_STOPS = nil   -- (the prelude's stops made in every redraw: a player has none of that, and a list at rest neither)
    Events.OnPostUIDraw.Add(H.after)
end)
Q.waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and RT.isOpen() and cw._mainContent ~= nil and ww._mainContent ~= nil and cw._containerStrip ~= nil
        and ww._containerStrip ~= nil and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0 and S.p:getCurrentSquare() ~= nil
end, function(ok)
    if not (ok and S.started) then
        S.dead = true
        Q.check(false, "set-up: both windows are open and the character stands on the map", "open " .. tostring(RT.isOpen()))
        return
    end
    if not (IR.rested and ZeD.DrawTape and ZeD.DrawTape.still) then
        S.dead = true
        Q.check(false, "set-up: the 1.2 line, whose lists rest (InventoryRenderer.rested)", "this copy has none: run it on 1.2.5")
        return
    end
    local cw, ww = RT.cw(), RT.ww()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    S.tabC, S.tabW = cw._activeTab, ww._activeTab
    ZeD_CharacterWindow.closeColumns(cw)
    ZeD_WorldWindow.closeColumns(ww)
    S.worldWas = ww._mainContent._inventory
    RT.charTab("loot")
    if not RT.worldTab("loot") then ZeD_WorldWindow.openTab(S.pn, "loot") end
end)
step(20, function()
    local cw, ww, cc, wc = RT.cw(), RT.ww(), H.cc(), H.wc()
    if ZeD.NearbyLoot.on() then S.dead = true; Q.check(false, "set-up: the World window lists containers one by one (One list is off)"); return end
    S.mainInv = S.p:getInventory()
    S.mainOwn = H.list(S.mainInv)
    S.lists = { { c = cc, sort = cc._sortCol, asc = cc._sortAsc, open = cc._expandedStacks, shut = cc._collapsedGroups },
                { c = wc, sort = wc._sortCol, asc = wc._sortAsc, open = wc._expandedStacks, shut = wc._collapsedGroups } }
    S.modeC, S.modeW = cw._containerSortMode or "dist", ww._containerSortMode or "dist"
    local had = S.p:getModData().ZeDHad   -- (the New marks' record of what he has carried)
    if type(had) == "table" then
        S.hadWas = {}
        for k, v in pairs(had) do S.hadWas[k] = v end
    end
    local zms = S.p:getModData().ZMS_Places
    if type(zms) == "table" then
        S.zmsWas = {}
        for k in pairs(zms) do S.zmsWas[k] = true end
    end
    -- the plain kinds this game has
    S.kinds = {}
    for _, n in ipairs(H.KINDS) do if getScriptManager():FindItem("Base." .. n) then S.kinds[#S.kinds + 1] = "Base." .. n end end
    -- two school bags in the hands, one full and one with next to nothing in it
    S.bag, S.bag2 = H.make(S.mainInv, "Base.Bag_Schoolbag"), H.make(S.mainInv, "Base.Bag_Schoolbag")
    if not (S.bag and S.bag2 and #S.kinds >= 30) then S.dead = true; Q.check(false, "set-up: two school bags and 30 kinds of plain things", #S.kinds .. " kinds"); return end
    S.bagInv, S.bag2Inv = S.bag:getInventory(), S.bag2:getInventory()
    S.p:setPrimaryHandItem(S.bag2)
    S.p:setSecondaryHandItem(S.bag)
    H.searched(S.bagInv)
    H.searched(S.bag2Inv)
    -- the free squares around him: three for the small crates, the others for the big ones
    local x, y, z = math.floor(S.p:getX()), math.floor(S.p:getY()), math.floor(S.p:getZ())
    S.free = {}
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and q:isFree(false) then S.free[#S.free + 1] = q end
    end
    if #S.free < 3 then S.dead = true; Q.check(false, "set-up: three free squares beside him", #S.free .. " free"); return end
    for i, letter in ipairs({ "A", "B", "C" }) do
        local k = H.crateOn(S.free[i])
        if not k.inv then S.dead = true; Q.check(false, "set-up: the crates hold things"); return end
        k.things = H.named(k.inv, letter, 12)
        S.small[i] = k
        if #k.things < 12 then S.dead = true; Q.check(false, "set-up: twelve named things in each crate", #k.things .. " in crate " .. i); return end
    end
    S.bagThings = H.named(S.bagInv, "E", 30)
    if #S.bagThings < 26 then S.dead = true; Q.check(false, "set-up: 26 named things in the bag", #S.bagThings .. " made"); return end
    H.asList(S.mainInv)
    H.asList(S.bagInv)
    H.asList(S.bag2Inv)
    for _, c in ipairs({ cc, wc }) do
        c._sortCol, c._sortAsc, c._expandedStacks, c._collapsedGroups = "name", true, {}, {}
        for _, cs in ipairs(c._colStates or {}) do cs.sortCol, cs.sortAsc = "name", true end
        H.watchList(c)
        H.overStand(c)
    end
    H.overStand(cw._containerStrip)
    H.overStand(ww._containerStrip)
    H.wrapRested()
    cw._containerSortMode, cw._containerOrder, ww._containerSortMode = "dist", nil, "dist"
    cw._containerTimer, ww._containerTimer = 30, 30   -- (what is in reach is read on the next frame)
end)
waitFor(10, 900, function()
    for _, k in ipairs(S.small) do if not H.index(RT.ww(), k.inv) then return false end end
    return H.index(RT.cw(), S.bagInv) ~= nil and H.index(RT.cw(), S.bag2Inv) ~= nil
end, function(ok)
    if ok then return end
    S.dead = true
    Q.check(false, "set-up: the three crates and both bags have a button on their strips", #(RT.ww()._containers or {}) .. " in the World window, "
        .. #(RT.cw()._containers or {}) .. " in the Character window")
end)
waitFor(2, 120, H.marksOff, function(ok)
    H.away()
    if not ok then S.dead = true; Q.check(false, "set-up: the controller's marks are off") end
end)

-- ===================================================================== rows-1: the wheel one crate too far and back, then a quick press
part(4, "rows-1", function() S.tries, S.wrong, S.none, S.went, S.words = 0, 0, 0, 0, {} end)
H.clickCrate("the crate in the middle", function() S.mid = S.mid or H.middle(); return S.mid end)
H.TRIP = { 60, 100, 60 }     -- (between the notch away and the notch back)
for t = 1, 24 do
    -- the pointer rests on the strip, the list has stood still long enough to be played back whole
    on(1, function()
        H.clear(RT.ww())
        local st = RT.ww()._containerStrip
        H.pointOn(st, math.floor(st:getWidth() / 2), math.floor(st:getHeight() / 2))
    end)
    rest(620 + (t * 47) % 190)
    on(1, function()
        local ww, c, k = RT.ww(), H.wc(), S.mid
        local side = H.beside(k.inv)
        if not H.need(H.worldShows(k) and #side > 0, "the crate stands in the list, another of the test's beside it", H.worldWords()) then return end
        local b, st = side[t % #side + 1], ww._containerStrip
        local x, y, why = H.rowSpot(c, k.things[1 + (t * 3) % 8])
        if not H.need(x ~= nil, "a row to press", why) then return end
        local trip, wait = H.TRIP[t % 3 + 1], ((t - 1) % 8) * 65   -- (0 to 455 ms after the crate came back)
        H.play({
            { 0, function() st:onMouseWheel(b.del); S.over = c._inventory == b.k.inv end },
            { trip, function() st:onMouseWheel(-b.del); if S.over and c._inventory == k.inv then S.went = S.went + 1 end end },
            { trip + 1, function() H.pointOn(c, x, y) end },
            { trip + 1 + wait, function()
                local saw = H.seenAt(c, y) or "nothing"
                H.down(c, x, y)
                local took = H.name(H.picked(c))
                S.tries = S.tries + 1
                if saw == "nothing" then S.none = S.none + 1 end
                if saw ~= took then
                    S.wrong = S.wrong + 1
                    if #S.words < 6 then S.words[#S.words + 1] = wait .. " ms after: saw " .. saw .. ", took " .. took end
                end
            end },
            { trip + wait + 81, function() H.up(c, x, y) end },
            { trip + wait + 160, function() H.clear(ww) end },
        })
    end)
    played("try " .. t)
end
on(2, function()
    if not H.need(S.went == 24 and S.none == 0, "each try went to the other crate and back, with a name on the row pressed", S.went .. " went, " .. S.none .. " rows with no name") then return end
    -- before: the picture was this crate's and the click places the other's, for up to 0.46 s; with notches 60 ms apart 90 of 100 wrong
    Q.check(S.tries == 24 and S.wrong == 0, "rows-1 the wheel one crate too far and back: a quick press takes the thing that is seen",
        S.wrong .. " of " .. S.tries .. " took another" .. (#S.words > 0 and (": " .. table.concat(S.words, "; ")) or ""))
end)

-- ===================================================================== rows-4: on show again, not what its things were then
part(4, "rows-4", function() S.stale, S.staleMs, S.news, S.redraws = 0, 0, 0, 0; H.clear(RT.ww()) end)
for t = 1, 3 do
    H.clickCrate("the first crate", function() return S.small[1] end)
    rest(900)
    H.clickCrate("the second crate", function() return S.small[2] end)
    rest(1300)
    on(1, function()
        local k, c, old, new, from = S.small[1], H.wc(), {}, {}, nil
        for _, i in ipairs({ 3, 6, 9 }) do
            local it = k.things[i]
            old[#old + 1] = H.name(it)
            H.rename(it, string.sub(H.name(it), 1, 3) .. string.sub("xyz", t, t))
            new[#new + 1] = H.name(it)
        end
        S.new = new
        S.look = function(now)
            if c._inventory ~= k.inv then return end
            from = from or now
            S.redraws = S.redraws + 1
            for _, n in ipairs(old) do
                if H.has(c, n) then S.stale, S.staleMs = S.stale + 1, math.max(S.staleMs, now - from); return end
            end
        end
    end)
    H.clickCrate("the first crate again", function() return S.small[1] end)
    rest(500)
    on(1, function()
        S.look = nil
        for _, n in ipairs(S.new) do if H.has(H.wc(), n) then S.news = S.news + 1 end end
    end)
end
on(1, function()
    if not H.need(S.news == 9 and S.redraws > 10, "the nine new names are on show in the end", S.news .. " of 9, " .. S.redraws .. " redraws looked at") then return end
    -- before: rows kept from the last time it was on show were played for up to 0.3 s
    Q.check(S.stale == 0, "rows-4 a crate on show again after a second and more never shows the names its things had then",
        S.stale .. " redraws with an old name, the last " .. S.staleMs .. " ms after it came back")
end)

-- ===================================================================== press-1: Immersive Searching hears of each crate picked
function H.told()
    local L = ZeD.ModSupport.ImmersiveSearching.lastStart
    return S.goal ~= nil and S.actAt ~= nil and L.inv == S.goal.inv and L.how == "pick" and L.at >= S.actAt
end
part(4, "press-1", function()
    local Z = ZeD.ModSupport and ZeD.ModSupport.ImmersiveSearching
    S.heard, S.picks, S.missed = 0, 0, {}
    H.need(type(ImmersiveSearching) == "table" and type(ImmersiveSearching.Searched) == "table" and Z ~= nil and Z.lastStart ~= nil,
        "Immersive Searching is on and ZeD's file for it loaded", "the mod " .. type(ImmersiveSearching) .. ", ZeD's file " .. type(Z))
end)
H.clickCrate("the crate in the middle", function() return S.mid or S.small[1] end)
for i = 1, 8 do
    local wheel = i % 2 == 0
    -- the crate to be picked becomes one nobody went through; the list on show has nothing pressed for most of a second
    on(1, function()
        local now = H.mine(H.wc()._inventory)
        if not H.need(now ~= nil, "one of the test's crates is on show", H.worldWords()) then return end
        local side = H.beside(now.inv)
        S.goal, S.del = nil, nil
        if wheel then
            local b = side[(i / 2) % math.max(1, #side) + 1]
            if b then S.goal, S.del = b.k, b.del end
        else
            -- (one with another of the test's beside it, for the notch that comes next)
            for _, k in ipairs(S.small) do if k ~= now and #H.beside(k.inv) > 0 then S.goal = k end end
        end
        if not H.need(S.goal ~= nil, "a crate to pick", H.worldWords()) then return end
        S.actAt = nil
        ImmersiveSearching.Searched[S.goal.inv] = false
        local st = RT.ww()._containerStrip
        if wheel then H.pointOn(st, math.floor(st:getWidth() / 2), math.floor(st:getHeight() / 2)) end
    end)
    rest(1650 + (i * 53) % 210)   -- (past the second and a half in which ZeD does not ask for the same search twice)
    on(1, function()
        H.need(ImmersiveSearching.Searched[S.goal.inv] == false, "the crate to be picked is still one nobody went through", "Searched says " .. tostring(ImmersiveSearching.Searched[S.goal.inv]))
    end)
    if wheel then
        on(1, function()
            S.picks = S.picks + 1
            H.play({ { 0, function(now) S.actAt = now; RT.ww()._containerStrip:onMouseWheel(S.del) end }, { 40, function() H.away() end } })
        end)
        played("the notch")
    else
        on(1, function() S.picks = S.picks + 1 end)
        H.clickCrate("the pick", function() return S.goal end, true)
        on(1, function() S.actAt = S.clickAt end)
    end
    onWait(1, 100, H.told, function(ok)
        if ok then S.heard = S.heard + 1
        else S.missed[#S.missed + 1] = (wheel and "wheel " or "click ") .. i end
        S.onShow = H.wc()._inventory == S.goal.inv
    end)
    on(1, function() H.need(S.onShow, "the picked crate is on show", H.worldWords()) end)
    -- the search runs its course (one tick with QA's instant actions); one that never came is made good by hand
    onWait(2, 400, function() return ImmersiveSearching.Searched[S.goal.inv] == true and H.queueEmpty() end, function(ok)
        if not ok then ISTimedActionQueue.clear(S.p); H.searched(S.goal.inv) end
    end)
end
on(2, function()
    -- before: told only when the list happened to be drawn for real in the redraw before: 2 to 7 of 40
    Q.check(S.picks == 8 and S.heard == 8, "press-1 with Immersive Searching each crate picked from a list at rest starts its search, by a click and by the wheel",
        S.heard .. " of " .. S.picks .. " told" .. (#S.missed > 0 and (", not told: " .. table.concat(S.missed, ", ")) or ""))
end)
step(2, function() for _, k in ipairs(S.small) do H.searched(k.inv) end end)

-- ===================================================================== shows-1: Loot Tracker counts a crate looked into
part(4, "shows-1", function()
    S.counted, S.good, S.lt = {}, 0, nil
    local Z = ZeD.ModSupport and ZeD.ModSupport.LootTracker
    if not H.need(type(LootTracker) == "table" and type(LootTracker.markOpened) == "function" and type(LootTracker.shouldCount) == "function" and Z ~= nil and Z.misclickMs ~= nil,
        "Loot Tracker is on and ZeD's file for it loaded", "the mod " .. type(LootTracker) .. ", ZeD's file " .. type(Z)) then return end
    -- (it counts containers in buildings only: the test's crates on the open ground are let through, and none is written to its record)
    S.lt = { LootTracker.shouldCount, LootTracker.markOpened }
    LootTracker.shouldCount = function(inv, ...) if H.mine(inv) then return true end; return S.lt[1](inv, ...) end
    LootTracker.markOpened = function(inv, ...)
        if not H.mine(inv) then return S.lt[2](inv, ...) end
        S.counted[#S.counted + 1] = { inv = inv, t = getTimestampMs() }
        return true
    end
    S.after = Z.misclickMs()
    H.need(S.after <= 6000, "a second and a half before it counts, or not much more", S.after .. " ms")
    S.words = {}
end)
H.clickCrate("the third crate", function() return S.small[3] end)
rest(400)
for i = 1, 4 do
    local k = (i - 1) % 3 + 1
    H.clickCrate("crate " .. k, function() return S.small[k] end)
    onWait(1, 1200, function() return getTimestampMs() - S.clickAt >= S.after + 1300 end, function() end)
    on(1, function()
        local n, at = 0, nil
        for _, e in ipairs(S.counted) do
            if e.inv == S.small[k].inv and e.t >= S.clickAt then n, at = n + 1, at or (e.t - S.clickAt) end
        end
        if n == 1 and at >= S.after - 200 and at <= S.after + 900 then S.good = S.good + 1 end
        S.words[#S.words + 1] = n == 0 and "never" or (n .. " time after " .. at .. " ms")
    end)
end
on(1, function()
    -- before: it took the crate for one that had gone off the screen while its list rested: 0 of 20
    Q.check(S.good == 4, "shows-1 with Loot Tracker a crate left on show counts as looked into after " .. S.after .. " ms, once", S.good .. " of 4: " .. table.concat(S.words, "; "))
end)
step(1, function() H.lootBack() end)
function H.lootBack()
    if S.lt then LootTracker.shouldCount, LootTracker.markOpened = S.lt[1], S.lt[2]; S.lt = nil end
end

-- ===================================================================== press-5: a click on a stack's arrow between two redraws
function H.tally(what)
    onWait(1, 700, H.answered, function(ok)
        local q = S.q
        S.q = nil
        S.tries = S.tries + 1
        S.took[#S.took + 1] = ok and q.ms or 9999
        if not H.atOnce(q) then S.wrong = S.wrong + 1 end
        if not ok then S.words[#S.words + 1] = what .. " never" end
    end)
end
part(4, "press-5", function()
    S.tries, S.wrong, S.took, S.words = 0, 0, {}, {}
    S.on = H.wc
    local k = S.small[3]
    S.stack = {}
    for i = 1, 5 do
        local it = H.make(k.inv, "Base.Screws")
        if it then H.rename(it, "A00"); S.stack[i] = it end   -- (the first of the list by its name)
    end
    H.need(#S.stack == 5 and H.name(S.stack[1]) == "A00", "a stack of five in the third crate", #S.stack .. " made, named " .. H.name(S.stack[1]))
end)
H.clickCrate("the third crate", function() return S.small[3] end)
onWait(2, 300, function() return H.count(H.wc(), "A00") == 1 and H.zoneStarts(H.wc(), "stack:") ~= nil end, function(ok)
    H.need(ok, "the stack stands shut in the list", H.worldWords())
end)
for i = 1, 10 do
    on(1, function()
        local c = H.wc()
        local z = H.zoneStarts(c, "stack:")
        if not H.need(z ~= nil, "the stack's arrow", H.worldWords()) then return end
        S.ax, S.ay = z.x + math.min(math.floor(z.w / 2), ZeD.T.px(20)), z.y + math.floor(z.h / 2)
        H.pointOn(c, S.ax, S.ay)
    end)
    rest(640 + (i * 67) % 230)
    on(1, function()
        local c, open = H.wc(), i % 2 == 1
        H.play({ { 0, function(now)
            c._zedLastClick, c._emptyPress = nil, nil
            c:onMouseDown(S.ax, S.ay)
            c:onMouseUp(S.ax, S.ay)
            H.ask(function() local n = H.count(c, "A00"); if open then return n >= 5 end; return n == 1 end, now)
        end } })
    end)
    played("the click")
    H.tally("click " .. i)
end
on(1, function()
    -- before: a press and its release between two redraws woke nothing, the stack opened when the list was next looked at, up to 0.25 s late
    Q.check(S.tries == 10 and S.wrong == 0, "press-5 a very quick click on a stack's arrow opens and shuts it in the next redraws",
        S.wrong .. " of " .. S.tries .. " late; ms: " .. H.ms(S.took) .. (#S.words > 0 and ("; " .. table.concat(S.words, ", ")) or ""))
end)
step(1, function()
    for _, it in ipairs(S.stack or {}) do H.take(it) end
    if H.wc() then H.wc()._expandedStacks = {} end
    H.away()
end)

-- ===================================================================== press-3: the open Filter narrows as it is typed
part(4, "press-3", function() S.tries, S.wrong, S.took, S.words = 0, 0, {}, {}; S.on = H.wc end)
H.clickCrate("the second crate", function() return S.small[2] end)
rest(300)
function H.tapZone(c, z)
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    H.play({ { 0, function() H.pointOn(c, x, y) end }, { 40, function() H.down(c, x, y) end }, { 120, function() H.up(c, x, y) end }, { 140, function() H.away() end } })
end
on(1, function()
    local z = H.zoneStarts(H.wc(), "view:filter:")
    if H.need(z ~= nil, "the Filter's button in the heading") then H.tapZone(H.wc(), z) end
end)
played("the Filter's button")
onWait(2, 300, function() local f = H.wc()._zedFilter; return f ~= nil and f.open and f.field ~= nil and f.field.input ~= nil and f.field:isVisible() end,
    function(ok) S.filter = H.wc()._zedFilter; H.need(ok, "the Filter's bar with its field is open", tostring(S.filter and S.filter.open)) end)
for i, q in ipairs({ "b03", "", "b07", "", "b05", "", "b1", "" }) do
    rest(700 + (i * 71) % 230)
    -- the box's text set as a key sets it (the game tells ZeD of no key while a box has the keyboard); the field looks at it ten times a
    -- second. Counted from the redraw at which the Filter has the words
    on(1, function()
        local c = H.wc()
        S.q = nil
        S.look = function(now)
            if S.q or S.filter.q ~= q then return end
            H.ask(function()
                local n, other = 0, 0
                for _, s in ipairs(H.seen(c)) do
                    n = n + 1
                    if q ~= "" and not string.find(string.lower(s), q, 1, true) then other = other + 1 end
                end
                if q == "" then return n >= 5 end
                return n > 0 and other == 0
            end, S.last)
            if S.q.cond() then S.q.done, S.q.n, S.q.ms, S.q.draws = now, 1, now - S.q.t, 0 end   -- (narrowed in this very redraw)
        end
        S.filter.field.input:setText(q)
    end)
    H.tally(q == "" and "emptied" or q)
    on(1, function() S.look = nil end)
end
on(1, function()
    -- before: with the pointer off the list it was narrowed when next looked at, 0.1 to 0.24 s after the word was there
    Q.check(S.tries == 8 and S.wrong == 0, "press-3 the open Filter narrows the list in the next redraws once it has the words, the pointer elsewhere",
        S.wrong .. " of " .. S.tries .. " late; ms: " .. H.ms(S.took) .. (#S.words > 0 and ("; " .. table.concat(S.words, ", ")) or ""))
end)
step(1, function() H.filterShut() end)
function H.filterShut()
    local f = S.filter
    if f and f.open then ZeD.InvFilter.clear(f); ZeD.InvFilter.toggleOpen(f) end
end

-- ===================================================================== shows-3: what changed under the pointer stays changed when it leaves
part(8, "shows-3", function() S.tries, S.back, S.staleMs, S.on = 0, 0, 0, H.wc end)
H.clickCrate("the first crate", function() return S.small[1] end)
for i = 1, 8 do
    on(1, function()
        local c, it = H.wc(), S.small[1].things[1 + (i * 5) % 9]
        S.it = it
        local x, y, why = H.rowSpot(c, it)
        if H.need(x ~= nil, "a row to point at", H.name(it) .. ": " .. why) then H.pointOn(c, x, y) end
    end)
    -- (a short rest: the row's drawing from before the pointer came may be played for 0.25 to 0.68 s after it was made; on the row for
    -- longer there is none left to come back, and the fault would not show)
    rest(120 + (i * 31) % 90)
    on(1, function()
        local c, it = H.wc(), S.it
        S.oldName = H.name(it)
        H.rename(it, string.sub(S.oldName, 1, 3) .. string.sub("jklmnopq", i, i))
        H.ask(function() return H.has(c, H.name(it)) and not H.has(c, S.oldName) end)
    end)
    onWait(1, 200, H.answered, function(ok)
        if not H.need(ok, "the row under the pointer shows the new name", H.name(S.it) .. "; " .. H.worldWords()) then return end
        S.q = nil
        S.tries = S.tries + 1
        local c, old, from, hit = H.wc(), S.oldName, getTimestampMs(), false
        H.away()
        S.look = function(now)
            if not H.has(c, old) then return end
            if not hit then hit, S.back = true, S.back + 1 end
            S.staleMs = math.max(S.staleMs, now - from)
        end
    end)
    rest(620)
    on(1, function() S.look = nil end)
end
on(1, function()
    -- before: the row's drawing from before the pointer came was played again once it had left
    Q.check(S.tries == 8 and S.back == 0, "shows-3 a thing that changed under the pointer keeps its new words when the pointer leaves the row",
        S.back .. " of " .. S.tries .. " went back to the old words, for up to " .. S.staleMs .. " ms")
end)

-- ===================================================================== shows-2: the bag beside the main inventory, a thing changed
function H.colWords()
    local t = {}
    for _, cs in ipairs(H.cc()._colStates or {}) do
        t[#t + 1] = (cs.inventory == S.mainInv and "main") or (cs.inventory == S.bagInv and "bag") or "other"
    end
    return #t .. " columns: " .. table.concat(t, ", ") .. "; names " .. table.concat(H.seen(H.cc()), " ")
end
part(4, "shows-2", function() S.took, S.on = {}, H.cc; H.tall(RT.cw()) end)
on(10, function() H.need(H.charStrip(S.mainInv), "a click on the main inventory's button") end)
on(10, function() H.need(H.charStrip(S.bagInv, true), "a Ctrl-click on the bag's button") end)
onWait(20, 400, function()
    local cs = H.cc()._colStates
    return cs ~= nil and #cs == 2 and cs[1].inventory == S.bagInv and cs[2].inventory == S.mainInv and H.has(H.cc(), H.name(S.bagThings[1]))
end, function(ok)
    if not H.need(ok, "the bag and the main inventory side by side", H.colWords()) then return end
    for _, cs in ipairs(H.cc()._colStates) do cs.sortCol, cs.sortAsc = "name", true end
end)
rest(900)
on(1, function()
    -- the bag's things whose names are on show
    S.view = {}
    for _, it in ipairs(S.bagThings) do if H.has(H.cc(), H.name(it)) then S.view[#S.view + 1] = it end end
    H.need(#S.view >= 16, "sixteen of the bag's rows are in view", #S.view .. " are; the window is " .. RT.cw():getHeight() .. " px tall, a row " .. ZeD.T.rowH)
end)
for i = 1, 12 do
    rest(1100 + (i * 83) % 260)
    -- (no press: as a repair does when it ends, some seconds after the click that began it)
    on(1, function()
        local it = S.view[(i * 7) % #S.view + 1]
        H.rename(it, string.sub(H.name(it), 1, 3) .. string.sub("abcdefghijkl", i, i))
        local name = H.name(it)
        H.ask(function() return H.has(H.cc(), name) end)
    end)
    onWait(1, 700, H.answered, function(ok) S.took[#S.took + 1] = ok and S.q.ms or 9999; S.q = nil end)
end
on(1, function()
    local avg, most = H.average(S.took), H.worst(S.took)
    -- before: two rows were looked at again in each of about four real draws a second: 1 s on average, up to 2.4 s with 22 rows; now each
    -- row's turn comes about twice a second. ZeD's own code outside the game, 60 runs of these twelve: 0.35 to 0.45 s on average, 0.72 at
    -- most, one of the twelve up to 1.5 s; without the mend never under 1.04 s on average
    Q.check(#S.took == 12 and avg <= 850 and most <= 1900, "shows-2 a thing in a bag beside the main inventory shows its new state within about half a second",
        string.format("%.0f ms on average, %.0f at most, %d rows in view; ms: %s", avg, most, #S.view, H.ms(S.took)))
end)
step(2, function() if RT.cw() then ZeD_CharacterWindow.closeColumns(RT.cw()) end end)

-- ===================================================================== shows-4: two crates side by side come to rest
part(6, "shows-4", function() S.on = H.wc; H.clear(RT.ww()) end)
H.clickCrate("the first crate", function() return S.small[1] end)
rest(1500)
on(1, function() S.n0, S.t0 = H.real(), getTimestampMs() end)
rest(3000)
on(1, function()
    S.alone = (H.real() - S.n0) * 1000 / (getTimestampMs() - S.t0)
    -- (one crate alone rested before the mend too: about 4.5; if it does not, something else keeps the list awake here)
    if not H.need(S.alone > 0 and S.alone <= 10, "one crate alone comes to rest", string.format("%.1f real draws a second", S.alone)) then return end
    local ww = RT.ww()
    local i = H.index(ww, S.small[2].inv)
    local z = i and H.zone(ww._containerStrip, i)
    if not H.need(z ~= nil, "the second crate's button", H.worldWords()) then return end
    H.stripClick(ww._containerStrip, z, true)
    S.btn = false
    H.away()
end)
onWait(10, 400, function()
    local cs = H.wc()._colStates
    return cs ~= nil and #cs == 2 and H.has(H.wc(), H.name(S.small[1].things[1])) and H.has(H.wc(), H.name(S.small[2].things[1]))
end, function(ok) H.need(ok, "both crates side by side", H.worldWords()) end)
rest(1800)
on(1, function() S.n0, S.t0 = H.real(), getTimestampMs() end)
rest(3000)
on(1, function()
    local two = (H.real() - S.n0) * 1000 / (getTimestampMs() - S.t0)
    -- before: 26 a second
    Q.check(two > 0 and two <= 12, "shows-4 two crates side by side in the World window come to rest", string.format("%.1f real draws a second, one crate alone %.1f", two, S.alone))
end)
step(2, function() if RT.ww() then ZeD_WorldWindow.closeColumns(RT.ww()) end end)

-- ===================================================================== press-7: a moved thing is in one list
part(6, "press-7", function()
    S.tries, S.wrong, S.took, S.words, S.on = 0, 0, {}, {}, H.cc
    S.feather = H.make(S.small[2].inv, "Base.Paperclip")   -- (light: neither heading's weight changes, only the rows do)
    if not H.need(S.feather ~= nil, "a paperclip") then return end
    H.rename(S.feather, "A00")
    -- (the bag was filled past its limit, and the game's own transfer refuses a full one: the last things go until there is room)
    for i = #S.bagThings, 2, -1 do
        if S.bagInv:getCapacityWeight() < S.bagInv:getEffectiveCapacity(S.p) - 2 then break end
        H.take(S.bagThings[i]); S.bagThings[i] = nil
    end
    if not H.need(S.bagInv:hasRoomFor(S.p, S.feather), "room in the bag", string.format("%.1f of %.1f", S.bagInv:getCapacityWeight(), S.bagInv:getEffectiveCapacity(S.p))) then return end
    H.need(H.charStrip(S.bagInv), "a click on the bag's button")
end)
H.clickCrate("the second crate", function() return S.small[2] end)
onWait(5, 400, function()
    return H.cc()._inventory == S.bagInv and #(RT.cw()._mcSelected or {}) <= 1 and H.has(H.cc(), H.name(S.bagThings[1])) and H.has(H.wc(), "A00") and not H.has(H.cc(), "A00")
end, function(ok) H.need(ok, "the bag's list on the left, the crate's on the right with the paperclip in it", H.colWords() .. " | " .. H.worldWords()) end)
-- in the list of where it lies, and only there
function H.inPlace()
    local a, b = H.has(H.cc(), "A00"), H.has(H.wc(), "A00")
    if S.feather:getContainer() == S.bagInv then return a and not b end
    return b and not a
end
for i = 1, 10 do
    rest(1300 + (i * 59) % 230)
    if i <= 6 then
        -- as the end of an action does it, some seconds after the last press
        on(1, function()
            local from = S.feather:getContainer()
            local to = from == S.bagInv and S.small[2].inv or S.bagInv
            H.play({ { 0, function(now) from:Remove(S.feather); to:AddItem(S.feather); H.ask(H.inPlace, now) end } })
        end)
        played("the move")
    else
        -- the game's own transfer, taking its time
        on(1, function()
            local from = S.feather:getContainer()
            local to = from == S.bagInv and S.small[2].inv or S.bagInv
            S.p:setTimedActionInstantCheat(false)
            S.look = function()
                if S.feather:getContainer() ~= to then return end
                S.look = nil
                H.ask(H.inPlace, S.last)
                if H.inPlace() then S.q.done, S.q.n, S.q.ms, S.q.draws = getTimestampMs(), 1, getTimestampMs() - S.q.t, 0 end
            end
            ISTimedActionQueue.add(ISInventoryTransferUtil.newInventoryTransferAction(S.p, S.feather, from, to))
        end)
    end
    H.tally("move " .. i)
    on(1, function() S.look = nil; S.p:setTimedActionInstantCheat(true) end)
end
on(1, function()
    -- before: of two lists that change in one redraw the second waits for the next, and that next one was played back: in both or in
    -- none for about 0.1 s
    Q.check(S.tries == 10 and S.wrong == 0, "press-7 a moved thing stands in one list, not in both and not in none, from the next redraws on",
        S.wrong .. " of " .. S.tries .. " late; ms: " .. H.ms(S.took) .. (#S.words > 0 and ("; " .. table.concat(S.words, ", ")) or ""))
end)
step(2, function() if S.feather then H.take(S.feather) end; ISTimedActionQueue.clear(S.p); S.p:setTimedActionInstantCheat(true) end)

-- ===================================================================== press-8: Same type lights at once with thousands of things in reach
function H.sameOn()
    local cc = H.cc()._cc
    for _, m in ipairs(cc and cc.moves or {}) do if m.id == "same" then return m.enabled == true, m end end
    return nil
end
function H.stock(n)
    for _, k in ipairs(S.big) do k.inv:AddItems("Base.Nails", n) end
    S.nails = (S.nails or 0) + n * #S.big
end
-- a thing of a kind the crate across holds comes into the bag, or goes: the button is lit, or gray, when all in reach was looked through
function H.light(lit)
    if lit then S.alike = H.make(S.bag2Inv, S.small[1].things[1]:getFullType())
    elseif S.alike then H.take(S.alike); S.alike = nil end
    H.ask(function() return H.sameOn() == lit end)
end
part(6, "press-8", function()
    S.tries, S.wrong, S.words, S.on, S.enough = 0, 0, {}, H.cc, false
    if not H.need(H.make(S.bag2Inv, "Base.Paperclip") ~= nil and H.charStrip(S.bag2Inv), "a click on the second bag's button") then return end
    for i = 1, 4 do S.big[i] = H.crateOn(S.free[3 + i] or S.free[(i - 1) % #S.free + 1]) end
    RT.ww()._containerTimer = 30
end)
onWait(10, 900, function()
    for _, k in ipairs(S.big) do if not H.index(RT.ww(), k.inv) then return false end end
    return true
end, function(ok) H.need(ok, "four more crates in reach", H.worldWords()) end)
rest(300)
H.clickCrate("the first crate", function() return S.small[1] end)
onWait(10, 400, function() return H.cc()._inventory == S.bag2Inv and H.sameOn() == false end, function(ok)
    H.need(ok, "the second bag's list with Same type gray", "Same type " .. tostring(H.sameOn()) .. "; " .. H.colWords())
end)
-- how many things it takes until the search spans eight real draws and more on this PC
for r = 1, 6 do
    on(1, function() if not S.enough then H.stock(1000) end end)
    rest(1500)
    on(1, function() if not S.enough then H.light(true) end end)
    onWait(1, 1500, function() return S.enough or H.answered() end, function(ok)
        if S.enough or not H.need(ok, "Same type lights in the end", "gray after " .. (getTimestampMs() - S.q.t) .. " ms") then return end
        if S.q.draws >= 8 then S.enough = true end
        S.words[1] = S.q.draws .. " draws in " .. S.q.ms .. " ms with " .. S.nails .. " nails"
        H.light(false)
    end)
    onWait(1, 1500, function() return S.q == nil or H.answered() end, function() S.q = nil end)
end
on(1, function() H.need(S.enough, "things enough in reach for a search of eight draws", tostring(S.words[1])); S.words = {} end)
for i = 1, 8 do
    rest(1400 + (i * 61) % 230)
    on(1, function() H.light(i % 2 == 1) end)
    onWait(1, 1500, H.answered, function(ok)
        local q = S.q
        S.q = nil
        S.tries = S.tries + 1
        -- a slice of it a real draw: with a draw in every redraw no more than 40 ms each, even at 30 redraws a second
        if not (ok and q.ms <= 150 + q.draws * 40) then S.wrong = S.wrong + 1 end
        S.words[#S.words + 1] = ok and (q.ms .. " ms in " .. q.draws .. " draws") or "never"
    end)
end
on(1, function()
    -- before: the list rested while the search was under way, a slice of it came every 60 to 240 ms: 1 to 4 s
    Q.check(S.tries == 8 and S.wrong == 0, "press-8 Same type lights and goes gray at once with " .. tostring(S.nails) .. " nails in reach",
        S.wrong .. " of " .. S.tries .. " late: " .. table.concat(S.words, "; "))
end)
step(2, function()
    if S.alike then H.take(S.alike); S.alike = nil end
    for _, k in ipairs(S.big) do H.crateAway(k) end
    S.big = {}
    if RT.ww() then RT.ww()._containerTimer = 30 end
end)

-- ===================================================================== press-6: Multi-Slot, a refused drop's reason
function H.helpWatch()
    if S.takeWas then return end
    S.takeWas = ZeD.Help.take
    ZeD.Help.take = function(win)
        local t = S.takeWas(win)
        if win == RT.ww() then S.said = t end
        return t
    end
end
function H.helpBack() if S.takeWas then ZeD.Help.take = S.takeWas; S.takeWas = nil end end
-- the things of the crate that fill one square of the grid, with the middle of it
function H.squares(c, k)
    local list, least = {}, nil
    for _, it in ipairs(k.things) do
        local n, z1 = 0, nil
        for _, z in ipairs(c._hitZones or {}) do if z.id == it then n, z1 = n + 1, z1 or z end end
        if n == 1 and math.abs(z1.w - z1.h) <= 2 then
            list[#list + 1] = { it = it, w = z1.w, x = z1.x + math.floor(z1.w / 2), y = z1.y + math.floor(z1.h / 2) }
            least = math.min(least or z1.w, z1.w)
        end
    end
    local out = {}
    for _, e in ipairs(list) do if e.w <= least + 2 then out[#out + 1] = e end end
    return out
end
part(6, "press-6", function()
    S.good, S.words, S.on = 0, {}, H.wc
    if not H.need(ZeD.GridLayout ~= nil and ZeD.GridLayout.active() ~= nil, "Multi-Slot is on and draws ZeD's grids") then return end
    H.asList(S.small[3].inv, true)
    H.helpWatch()
end)
H.clickCrate("the third crate, as a grid", function() return S.small[3] end, true)
onWait(5, 400, function() return H.wc()._inventory == S.small[3].inv and ZeD.GridLayout.layoutOf(H.wc(), S.small[3].inv) ~= nil and #H.squares(H.wc(), S.small[3]) >= 2 end, function(ok)
    H.need(ok, "Multi-Slot's grid with two things of one square", "layout " .. tostring(ZeD.GridLayout.layoutOf(H.wc(), S.small[3].inv) ~= nil) .. ", " .. #H.squares(H.wc(), S.small[3]) .. " of one square")
end)
for i = 1, 3 do
    rest(500)
    on(1, function()
        local c = H.wc()
        local O, sq, n0 = ZeD.GridLayout._over, H.squares(c, S.small[3]), H.size(S.small[3].inv)
        local a, b = sq[i % #sq + 1], sq[(i + 1) % #sq + 1]
        S.r, S.n0 = { gap = 0, seen = 0 }, n0
        H.play({
            { 0, function() H.pointOn(c, a.x, a.y) end },
            { 60, function() H.down(c, a.x, a.y) end },
            { 110, function() H.pointOn(c, a.x + math.floor((b.x - a.x) / 2), a.y + math.floor((b.y - a.y) / 2)); c:onMouseMove(1, 1) end },
            { 160, function() H.pointOn(c, b.x, b.y); c:onMouseMove(1, 1) end },
            { 420, function(now)
                -- let go over the other thing: refused; the reason is what the help line says from now on
                S.r.no, S.r.why, S.r.t, S.r.last = O.ok == false, O.reason, now, now
                H.up(c, b.x, b.y)
            end },
            { 460, function(from)
                H.away()
                S.r.last = from
                S.look = function(at)
                    if S.said ~= S.r.why then return end
                    S.r.gap, S.r.last, S.r.seen = math.max(S.r.gap, at - S.r.last), at, S.r.seen + 1
                end
            end },
        })
    end)
    played("the drag")
    rest(3300)
    on(1, function()
        S.look = nil
        local r = S.r
        if not H.need(r.no and r.why ~= nil and H.size(S.small[3].inv) == S.n0, "the drop on another thing's square was refused with a reason",
            "refused " .. tostring(r.no) .. ", reason " .. tostring(r.why) .. ", " .. H.size(S.small[3].inv) .. " things of " .. S.n0) then return end
        local total = r.last - r.t
        if r.seen > 5 and total >= 2200 and total <= 3000 and r.gap <= 90 then S.good = S.good + 1 end
        S.words[#S.words + 1] = total .. " ms, longest gap " .. r.gap .. " ms, " .. r.seen .. " redraws"
        H.clear(RT.ww())
    end)
end
on(1, function()
    -- before: only a real draw says it, so with the pointer off the list it blinked: gaps of 60 to 240 ms
    Q.check(S.good == 3, "press-6 with Multi-Slot the reason a drop was refused stands about 2.5 s without a gap", S.good .. " of 3: " .. table.concat(S.words, "; "))
end)
step(1, function() H.helpBack() end)

-- ===================================================================== press-4: the marks of another mod, read on at their own pace
function H.provOff()
    local GL = ZeD.GridLayout
    if GL and GL.active() then S.prov = GL.active(); GL.unregister("ZeDMultiSlot") end
end
function H.provBack()
    local GL = ZeD.GridLayout
    if S.prov and GL.active() == nil then GL.register("ZeDMultiSlot", S.prov) end
    S.prov = nil
end
part(4, "press-4", function()
    S.gaps, S.past, S.fill, S.on = {}, {}, {}, H.wc
    local R = ZeD.RowMarks
    if not H.need(R ~= nil and R.on() == true and type(SkillBook) == "table", "a mod that marks the game's rows is on (Has Been Read)", "RowMarks " .. tostring(R and R.on())) then return end
    H.tall(RT.ww())
    H.provOff()   -- (ZeD's own grid: a book takes one square, more of them are in view)
    -- each of the three crates holds the skill books that mod marks: those he has not read and still learns from
    for _, k in ipairs(S.small) do
        for _, it in ipairs(H.list(k.inv)) do H.take(it) end
        k.things = {}
        for _, stem in ipairs(H.STEMS) do
            for v = 1, 5 do
                local ft = "Base.Book" .. stem .. v
                local it = getScriptManager():FindItem(ft) and H.make(k.inv, ft)
                local sk = it and SkillBook[it:getSkillTrained()]
                if it and not (sk and S.p:getPerkLevel(sk.perk) < it:getMaxLevelTrained() and S.p:getAlreadyReadPages(ft) == 0) then H.take(it); it = nil end
                if it then k.things[#k.things + 1] = it end
            end
        end
        H.asList(k.inv, true)
    end
    H.need(#S.small[1].things >= 60, "sixty unread skill books in each crate", #S.small[1].things .. " made")
end)
rest(400)
-- the books in view with no mark yet
function H.bare(c)
    local n, all, had = 0, 0, {}
    for _, z in ipairs(c._hitZones or {}) do
        if type(z.id) == "userdata" and instanceof(z.id, "InventoryItem") and not had[z.id] then
            had[z.id] = true
            all = all + 1
            if ZeD.RowMarks.of(z.id, c, nil) == nil then n = n + 1 end
        end
    end
    return n, all
end
for i = 1, 3 do
    on(1, function()
        local c, R, k = H.wc(), ZeD.RowMarks, S.small[i]
        local reads, at, took, bare, over = R._reads, nil, 0, 0, 0
        S.fillAt, S.view = nil, 0
        S.look = function(now)
            if c._inventory ~= k.inv or S.fillAt or not S.clickAt then return end
            local left, view = H.bare(c)
            local pause = math.max(60, took * 50)
            if at and now - at > pause then over = over + 1 end   -- (the redraws since the pause was over, the one that reads with them)
            if R._reads ~= reads then
                -- (a reading that gave books their marks, from 260 ms after the click on: until then the press itself has the list drawn for real)
                if at and left < bare and at > S.clickAt + 260 then
                    S.past[#S.past + 1], S.gaps[#S.gaps + 1] = over, math.max(0, now - at - pause)
                end
                reads, at, took, over = R._reads, now, R._took, 0
            end
            bare, S.view = left, view
            if bare == 0 and S.view > 0 and at then S.fillAt = now end
        end
    end)
    H.clickCrate("a crate of books", function() return S.small[i] end, true)
    onWait(1, 700, function() return S.fillAt ~= nil end, function(ok)
        S.look = nil
        S.fill[#S.fill + 1] = ok and (S.view .. " books in " .. (S.fillAt - S.clickAt) .. " ms") or (S.view .. " books, some never marked")
    end)
    rest(300)
end
on(1, function()
    if not H.need(#S.gaps >= 6, "six readings with the list at rest and marks still missing", #S.gaps .. "; " .. table.concat(S.fill, "; ")) then return end
    local late = H.average(S.past)
    -- before: read only in a real draw, so each reading waited for the next one beside the pause it gives itself (300 books: 7 s for 2.6).
    -- Counted in redraws, so that a slow PC does not fail it: the first one after the pause reads. RowMarks.lua and the lists' own code
    -- outside the game: 1.0 on average at 30, 60 and 144 redraws a second, without the mend 1.6 to 7 (47 runs of 48)
    Q.check(late <= 1.3, "press-4 the marks another mod draws on rows are read on without waiting for the list to be drawn",
        string.format("read in redraw %.1f after its own pause on average over %d readings, %.0f ms late; ms: %s; %s", late, #S.past, H.average(S.gaps),
            H.ms(S.gaps), table.concat(S.fill, "; ")))
end)

-- ===================================================================== the put-back: each step on its own, so an error in one leaves the rest to run
Q.mark()
Q.step(2, function()
    Events.OnPostUIDraw.Remove(H.after)
    S.play, S.q, S.look, S.btn = nil, nil, nil, false
    if S.restedWas then IR.rested = S.restedWas; S.restedWas = nil end
end)
Q.step(1, function() H.lootBack() end)
Q.step(1, function() H.helpBack() end)
Q.step(1, function() H.provBack() end)
Q.step(1, function() H.filterShut() end)
Q.step(2, function() H.standOut() end)
Q.step(1, function()
    if not S.started then return end
    H.padOff()
    D.setLockedMode((S.lockWas == "kbm" or S.lockWas == "gamepad") and S.lockWas or nil)
    ZEDQA_FRESH_STOPS = S.freshWas
end)
Q.step(20, function() if not RT.isOpen() then RT.pairOpen() end end)
Q.step(20, function()
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
        local c = w and w._mainContent
        if c and c._drag and (c._drag:isActive() or c._drag:isPending()) then c._drag:cancel(); c:setCapture(false) end
        if w then H.clear(w) end
    end
    if RT.cw() then ZeD_CharacterWindow.closeColumns(RT.cw()) end
    if RT.ww() then ZeD_WorldWindow.closeColumns(RT.ww()) end
end)
-- the hands before the bags go, the things, the crates
Q.step(2, function()
    if not S.started then return end
    ISTimedActionQueue.clear(S.p)
    S.p:setPrimaryHandItem(S.hands[1])
    S.p:setSecondaryHandItem(S.hands[2])
    S.p:setTimedActionInstantCheat(S.instWas)
end)
Q.step(2, function()
    local gone = S.made
    S.made = {}
    for _, it in ipairs(gone) do H.take(it) end
end)
Q.step(2, function() for _, k in ipairs(S.crates) do H.crateAway(k) end end)
-- the windows: their places, then what the layout does not hold
Q.step(2, function() if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_rest") end end)
Q.step(2, function()
    local md = S.p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then
            if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end
        end
        if type(md.ZMS_Places) == "table" and not (S.zmsWas and S.zmsWas[k]) then md.ZMS_Places[k] = nil end
    end
end)
Q.step(2, function()
    local cw, ww = RT.cw(), RT.ww()
    for _, l in ipairs(S.lists or {}) do
        if l.c == H.cc() or l.c == H.wc() then
            l.c._sortCol, l.c._sortAsc, l.c._expandedStacks, l.c._collapsedGroups = l.sort, l.asc, l.open or {}, l.shut or {}
        end
    end
    if cw and S.modeC then cw._containerSortMode, cw._containerOrder, cw._containerTimer = S.modeC, nil, 30 end
    if ww and S.modeW then ww._containerSortMode, ww._containerTimer = S.modeW, 30 end
end)
Q.step(4, function()
    if S.tabC and S.tabC ~= "loot" then RT.charTab(S.tabC) end
    if S.tabW and S.tabW ~= "loot" then RT.worldTab(S.tabW) end
    if S.worldWas and H.wc() and H.wc()._inventory ~= S.worldWas then ZeD_WorldWindow.selectContainer(S.worldWas, 60, S.pn) end
end)
Q.step(10, function()
    if ZeD.ItemMarks and S.mainOwn then S.p:getModData().ZeDHad = S.hadWas; ZeD.ItemMarks.rev = (ZeD.ItemMarks.rev or 0) + 1 end
    if S.started and S.pairWas == false then RT.pairShut() end
    if S.mainOwn then
        Q.check(H.inN(S.mainOwn, S.mainInv) == #S.mainOwn and H.size(S.mainInv) == #S.mainOwn, "put back: the character holds his own things and nothing of the test",
            H.inN(S.mainOwn, S.mainInv) .. " of his " .. #S.mainOwn .. ", " .. H.size(S.mainInv) .. " in all")
    end
end)
Q.start()
