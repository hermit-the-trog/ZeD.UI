-- ZeDUI/tools/qa/fx_queue.lua  (Dec 23 2026, QA; tag fx_queue): punch 346's points 1 to 7, 347's points 3, 6 and 7, and the older
-- press "44 and 72d", in a save, for the pair after 1.1.9 and 1.2.5 (the list: ZeDUI/qa/next_pair_20261223/to_press.md).
--   346.1  a closed stack picked whole, by the mouse and by the controller's held A, then Ctrl-clicked: let go whole, Take marked moves none
--   346.2  World window: Ctrl-click on the container on show, alone and beside a second one: one column for it, the window no wider
--   346.3  a campfire's card open, Ctrl-click on a second crate: its column opens beside the list and stays
--   346.4  the Character window's left edge dragged out past the widest, on Loot and with a tab open: the right edge stays
--   346.5  both windows made low and dragged to the screen's foot, closed, opened: there again
--   346.6  Grid view, Save position and Go to saved position three times from the window's own menu: the World window does not creep
--   346.7  two rows picked in each of two lists, the D-pad, the mouse again, one of the right rows dragged: both go
--   44, 72d  the controller's marks in a side column and in the main list stay apart, X moves them all, a tap of A clears every
--          list's marks, in both windows
--   347.3  Smash Watermelon on one of two: the next menu opens on it, with the mouse and with the controller
--   347.6  a belt box's name stays while the pointer goes onto it: the outermost boxes and one between. Where its middle lies over
--          another box, that box's name comes at once and no frame is without one (353 A13: it fails on 1.1.9 and 1.2.5; fx_read.lua
--          points at every such name)
--   347.7  the red radio's station marches over the whole of its glass
-- The mouse and the Ctrl key are real ones: this script prints "ZEDQA MOUSE ..." and "ZEDQA KEYDOWN ...", and key_post.ps1, started
-- beside it, posts them to this game's window. Without it one check fails and says so, and the parts with a mouse are skipped.
-- zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first. Puts back what it changes.
if not (RT and QAPAD) then error("fx_queue: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_queue")
Q.maxMs = 1080000
local P, IR, F, Det = QAPAD, ZeD.InventoryRenderer, ZeD.Input.Focus, ZeD.Input.Detector
local CW, WW, WP = ZeD_CharacterWindow, ZeD_WorldWindow, ZeD.WindowPlaces
local p, pn, core = RT.p, RT.pn, getCore()
local NIL = {}
local S = { ok = false, held = {}, grid = {}, crates = {}, mx = 0, my = 0 }
local H = {}
local function say(s) Q.say(s) end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
-- the part cannot go on without this: a FAIL, and the rest of the part is left
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, tostring(S.name) .. ", set-up: " .. what, detail) end
    return ok and true or false
end
local function rest(ms)
    step(1, function() S.restAt = getTimestampMs() end)
    waitFor(1, math.floor(ms / 3) + 900, function() return getTimestampMs() - S.restAt >= ms end, function() end)
end
local function near(a, b, by) return math.abs(a - b) <= (by or 1) end
-- S.each reads a window once it is drawn. This queue's steps run before the draw, and a window's width is cut to its widest inside its
-- own draw (ZeD.Halves.capWidth): read in a step, a drag past the widest showed a width no one ever sees
function H.drawn()
    if not S.each then return end
    local ok, err = pcall(S.each)
    if not ok then S.each, S.eachErr = nil, tostring(err) end
end
local function n0(v) return string.format("%d", math.floor((v or 0) + 0.5)) end

-- ===================================================================== the posted mouse and the held Ctrl
local BTN = { L = 0, R = 1 }
function H.post(what) print("ZEDQA MOUSE " .. what .. string.format(" %d %d", S.mx, S.my)) end
function H.pointer() return "the pointer at " .. n0(getMouseX()) .. "," .. n0(getMouseY()) .. ", posted " .. n0(S.mx) .. "," .. n0(S.my) end
function H.there()
    return near(getMouseX(), S.mx, 2) and near(getMouseY(), S.my, 2)
end
-- at() gives a place in screen px (or nil, nil and why there is none)
function H.go(what, at)
    step(1, function()
        local x, y, why = at()
        if not need(x ~= nil and y ~= nil, what .. ": there is a place to point at", why) then return end
        S.mx, S.my = math.floor(x + 0.5), math.floor(y + 0.5)
        H.post("MOVE")
    end)
    waitFor(1, 400, H.there, function(ok) need(ok, what .. ": the posted pointer is there", H.pointer()) end)
end
function H.down(b)
    step(3, function() S.held[b] = true; H.post("DOWN " .. b) end)
    waitFor(1, 400, function() return isMouseButtonDown(BTN[b]) end, function(ok) need(ok, "the posted button " .. b .. " goes down", H.pointer()) end)
end
function H.up(b)
    step(3, function() S.held[b] = nil; H.post("UP " .. b) end)
    waitFor(1, 400, function() return not isMouseButtonDown(BTN[b]) end,
        function(ok) need(ok, "the posted button " .. b .. " comes up", H.pointer()) end)
    step(8, function() end)
end
function H.click(what, at, b)
    H.go(what, at)
    step(4, function()
        for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do   -- (never the second half of a double-click)
            local c = w and w._mainContent
            if c then c._zedLastClick, c._emptyPress = nil, nil end
        end
    end)
    H.down(b or "L")
    H.up(b or "L")
end
function H.ctrl(on)
    if on then
        step(1, function() S.ctrlHeld = true; print("ZEDQA KEYDOWN 29") end)
        waitFor(1, 300, function() return isCtrlKeyDown() end, function(ok)
            if ok then return end
            say("NOTE the posted Ctrl did not stay down: isCtrlKeyDown is stood in for")
            S.ctrlWas = isCtrlKeyDown
            isCtrlKeyDown = function() return true end
        end)
    else step(2, function() H.ctrlUp() end); step(20, function() end) end
end
function H.ctrlUp()
    if S.ctrlWas then isCtrlKeyDown, S.ctrlWas = S.ctrlWas, nil end
    if S.ctrlHeld then S.ctrlHeld = nil; print("ZEDQA KEYUP 29") end
end

-- ===================================================================== the stand-in controller on a window
function H.padOn(getW)
    step(1, function()
        if not need(P.on(), "the stand-in controller is on (none is plugged in)") then return end
        S.padIsOn = true
        Det.setLockedMode("gamepad")
        F.claimFocus(getW())
        P.jd.focus = getW()
    end)
    step(25, function()
        local w = getW()
        need(P.jd.focus == w and F.getFocusedWindow(pn) == w and Det.getMode(pn) == "gamepad", "the window has the controller",
            "mode " .. tostring(Det.getMode(pn)) .. ", with " .. tostring(P.jd.focus and P.jd.focus.Type))
    end)
end
function H.padOff()
    P.up()
    for _, b in ipairs({ "A", "B", "X" }) do RT.pad(b, nil) end
    if not S.padIsOn then return end
    S.padIsOn = nil
    F.releaseFocus(pn)
    P.off()
    Det.setLockedMode("kbm")
end
-- a button held for ms, or tapped: the game's own road to the window, and ZeD's reading of the button beside it
function H.button(name, ms)
    step(1, function() RT.pad(name, true); P.down(name) end)
    if ms then rest(ms) else step(4, function() end) end
    step(1, function() P.up(); RT.pad(name, false) end)
    step(5, function() RT.pad(name, nil) end)
    step(12, function() end)
end
function H.focus(getW, zone, it, what)
    waitFor(2, 200, function() return F.focusWhere(getW(), zone, function(e) return e.item == it() end) ~= nil end, function(ok)
        local i = it()
        need(ok, "the controller goes to " .. what, zone .. ", " .. tostring(i and i:getName()) .. ": " .. H.whyNot(getW()._mainContent, i))
    end)
    step(8, function() end)
end

-- ===================================================================== things, crates, lists
function H.put(inv, ft, name)
    local it = inv:AddItem(ft)
    if not it then return nil end
    if name then it:setName(name); it:setCustomName(true) end
    RT.given[#RT.given + 1] = it
    return it
end
function H.asList(inv, grid)
    local md = p:getModData()
    md.ZeD_GridViews = md.ZeD_GridViews or {}
    local key = IR.containerKey(inv, p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (md.ZeD_GridViews[key] == nil) and NIL or md.ZeD_GridViews[key] end
    IR.setGridKey(key, grid == true, p)
end
function H.crateOn(sq)
    local o = IsoObject.new(getCell(), sq, "carpentry_01_16")
    o:createContainersFromSpriteProperties()
    sq:AddTileObject(o)
    local k = { o = o, inv = o:getContainer(), sq = sq }
    S.crates[#S.crates + 1] = k
    if k.inv then k.inv:setExplored(true); H.asList(k.inv) end
    return k
end
function H.objAway(o)
    local sq = o and o:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(o); sq:RemoveTileObject(o) end
end
function H.reread() local cw, ww = RT.cw(), RT.ww(); if cw then cw._containerTimer = 30 end; if ww then ww._containerTimer = 30 end end
function H.cnt(k) local w = (k == "c") and RT.cw() or RT.ww(); return w and w._mainContent end
function H.index(w, inv) for i, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return i end end return nil end
function H.zone(c, id) for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end return nil end
function H.mid(c, z) return c:getAbsoluteX() + z.x + math.floor(z.w / 2), c:getAbsoluteY() + z.y + math.floor(z.h / 2) end
-- why a thing has no row, or that it has one: ZeD's lists stack by kind, so a second hammer, whatever its name, is behind the first one's
-- closed stack, with no row and no stop for the controller
function H.whyNot(c, it)
    if not (c and it) then return "nothing to look for" end
    if H.zone(c, it) then return "its row is on screen" end
    local all = { c._stacks or NIL }
    for _, cs in ipairs(c._colStates or {}) do all[#all + 1] = cs.stacks or NIL end
    for _, stacks in ipairs(all) do
        for rep, st in pairs(stacks) do
            if rep ~= it and (st.count or 1) > 1 and rep:getFullType() == it:getFullType() and rep:getContainer() == it:getContainer() then
                return "it is behind the closed stack " .. tostring(rep:getName()) .. " (" .. n0(st.count) .. "), its row is not on screen"
            end
        end
    end
    return "its row is not on screen"
end
-- a place on a row's own part (right of a closed stack's arrow), only where a press would land on it
function H.rowAt(c, it)
    local z = c and it and H.zone(c, it)
    if not z then return nil, nil, H.whyNot(c, it) end
    local x, y = z.x + math.floor(z.w * 0.6), z.y + math.floor(z.h / 2)
    local hit = c:hitZoneAt(x, y)
    if not (hit and hit.id == it) then return nil, nil, "another zone lies there: " .. tostring(hit and hit.id) end
    return c:getAbsoluteX() + x, c:getAbsoluteY() + y
end
function H.scrollOf(c, it)
    for _, cs in ipairs(c._colStates or {}) do if cs.inventory == it:getContainer() then return cs.scroll end end
    return c._scroll
end
-- the row in view: the list is gone through a tenth at a time
function H.bring(k, it, what)
    step(1, function() S.tries = 0 end)
    waitFor(2, 600, function()
        local c, i = H.cnt(k), it()
        if not (c and i) then return false end
        if H.rowAt(c, i) then return true end
        S.tries = S.tries + 1
        local s = H.scrollOf(c, i)
        if s and S.tries % 12 == 0 then s:setScrollPos(((S.tries / 12) % 11) / 10) end
        return false
    end, function(ok) local c, i = H.cnt(k), it(); need(ok, what .. " is in view", tostring(i and i:getName()) .. ", " .. tostring(c and i and select(3, H.rowAt(c, i)))) end)
end
function H.clickRow(k, it, what, b)
    H.bring(k, it, what)
    H.click(what, function() return H.rowAt(H.cnt(k), it()) end, b)
end
function H.sel(k, inv)
    local c = H.cnt(k)
    for _, cs in ipairs(c._colStates or {}) do if cs.inventory == inv then return cs.selectedItems or {} end end
    return c._selectedItems or {}
end
function H.picks(k, inv)
    local n = {}
    for it in pairs(H.sel(k, inv)) do n[#n + 1] = it:getName() end
    table.sort(n)
    return table.concat(n, ", ")
end
function H.names(...)
    local n = {}
    for _, it in ipairs({ ... }) do n[#n + 1] = it:getName() end
    table.sort(n)
    return table.concat(n, ", ")
end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    if w._updateDrawer then w._updateDrawer(c) end
end
-- a button of the World window's strip, its place on the screen; scrolled to if it is out of sight
function H.stripBring(inv, what)
    step(1, function() H.reread(); S.tries = 0 end)
    waitFor(3, 600, function()
        local w = RT.ww()
        local i = H.index(w, inv())
        if i and H.zone(w._containerStrip, i) then return true end
        S.tries = S.tries + 1
        if S.tries % 12 == 0 then w._stripScrollOffset = ((S.tries / 12) % 12) * ZeD.T.px(40) end
        return false
    end, function(ok) need(ok, what .. ": its button is on the strip", #(RT.ww()._containers or {}) .. " containers") end)
end
function H.stripClick(inv, what)
    H.stripBring(inv, what)
    H.click(what, function()
        local w = RT.ww()
        local z = H.zone(w._containerStrip, H.index(w, inv()))
        if not z then return nil, nil, "its button is gone" end
        return H.mid(w._containerStrip, z)
    end)
end
function H.show(k, what)
    step(1, function() H.reread() end)
    waitFor(3, 600, function() return H.index(RT.ww(), k().inv) ~= nil end, function(ok)
        if need(ok, what .. ": the crate is in reach") then WW.selectContainer(k().inv, 60, pn) end
    end)
    waitFor(3, 600, function() local w = RT.ww(); return w._mainContent._inventory == k().inv and #(w._mcSelected or {}) == 0 end, function(ok)
        need(ok, what .. ": the World window shows the crate alone")
    end)
    step(20, function() end)
end
function H.idle()
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    return not q or not q.queue or #q.queue == 0
end
-- the button at a list's foot: its place in the row of buttons, and what it says
function H.foot(k, key)
    for i, h in ipairs(H.cnt(k)._cc and H.cnt(k)._cc.hits or {}) do if h.key == key then return i, h end end
    return nil
end
function H.footWords(k)
    local t = {}
    for _, h in ipairs(H.cnt(k)._cc and H.cnt(k)._cc.hits or {}) do t[#t + 1] = tostring(h.key) .. "=" .. tostring(h.spec and h.spec.label or h.label) end
    return table.concat(t, ", ")
end
function H.shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_queue_" .. name .. ".png") end)
    step(45, function() end)
end
function H.menu() local v = getPlayerContextMenu(pn); return v and v._zedMenu or nil end
function H.menuAway()
    local m, W = H.menu(), ZeD.WindowMenu and ZeD.WindowMenu.current
    if m and m._ctx and m._ctx.open then m:close() end
    if W and W._ctx and W._ctx.open then W:close() end
end
-- what is left of the watermelons, in his things, the crates and on the ground beside him
function H.sweep()
    local kinds = { "Base.WatermelonSmashed", "Base.Watermelon", "Base.WatermelonSliced" }
    local invs = { p:getInventory() }
    for _, k in ipairs(S.crates) do if k.o then invs[#invs + 1] = k.inv end end
    for _, inv in ipairs(invs) do
        local items = inv:getItems()
        for i = items:size() - 1, 0, -1 do
            local it = items:get(i)
            local ft = it:getFullType()
            if (ft == kinds[1] or ft == kinds[2] or ft == kinds[3]) and not S.melonWas[it] then inv:Remove(it) end
        end
    end
    local x, y, z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for dx = -2, 2 do for dy = -2, 2 do
        local sq = getCell():getGridSquare(x + dx, y + dy, z)
        local wos = sq and sq:getWorldObjects()
        for i = (wos and wos:size() or 0) - 1, 0, -1 do
            local wo = wos:get(i)
            local it = wo:getItem()
            local ft = it and it:getFullType()
            if ft == kinds[1] or ft == kinds[2] or ft == kinds[3] then sq:transmitRemoveItemFromSquare(wo) end
        end
    end end
end

-- ===================================================================== a part of the test, from a clean start
function H.tidy()
    S.each = nil
    for b in pairs({ R = 1, L = 1 }) do if S.held[b] then S.held[b] = nil; H.post("UP " .. b) end end
    H.ctrlUp()
    H.padOff()
    H.menuAway()
    if S.textWas then ZeD.Px.text, S.textWas = S.textWas, nil end
    if S.chanWas then ZeD.RadioOps.chanName, S.chanWas = S.chanWas, nil end
    if S.placesWas then WP.places, WP.FILE = S.placesWas.p, S.placesWas.f; S.placesWas = nil end
    ISTimedActionQueue.clear(p)
    if not S.started then return end
    RT.pairOpen()
    WW.closeObjectCard(pn)
    for _, w in ipairs({ RT.cw(), RT.ww() }) do H.clear(w) end
    CW.closeColumns(RT.cw())
    WW.closeColumns(RT.ww())
    RT.charTab("loot")
    RT.worldTab("loot")
    p:setClothingItem_Back(S.backWas)
    p:setPrimaryHandItem(S.handP)
    p:setSecondaryHandItem(S.handS)
    RT.takeBack()
    H.sweep()
    ZEDQA_LAYOUT_DEFAULT(nil)
    H.reread()
end
function H.part(name, mouse)
    Q.step(3, function()
        H.tidy()
        S.ok, S.name = not S.dead, name
        if S.ok and mouse and not S.mouse then S.ok = false; Q.skip(name, "no posted mouse: key_post.ps1 does not run beside this game") end
        if S.ok then say("part: " .. name) end
    end)
    Q.step(60, function() end)
end

-- ===================================================================== set-up
Q.step(5, function()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    ZEDQA_HOME("fx_queue")
    Events.OnPostUIDraw.Add(H.drawn)
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.inst = p:isTimedActionInstantCheat()
    S.backWas, S.handP, S.handS = p:getClothingItem_Back(), p:getPrimaryHandItem(), p:getSecondaryHandItem()
    S.melonWas = {}
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if string.find(it:getFullType(), "Base.Watermelon", 1, true) == 1 then S.melonWas[it] = true end
    end
    local md = p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.name = "the test"
    S.ok = true
end)
waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and cw._mainContent ~= nil and ww._mainContent ~= nil and ww._containerStrip ~= nil
        and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0
end, function(ok)
    if not need(ok, "both windows are open") then S.dead = true; return end
    S.snap = ZEDQA_LAYOUT_SNAP()
    Det.setLockedMode("kbm")
    p:setTimedActionInstantCheat(true)
    S.near = ZeD.NearbyLoot.on()
    if S.near then ZeD.Settings.setNearbyLoot(false) end
    S.started = true
    H.asList(p:getInventory())
    local x, y, z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    S.free = {}
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and q:isFree(false) then S.free[#S.free + 1] = q end
    end
    if not need(#S.free >= 4, "four free squares beside him", #S.free .. " free") then S.dead = true; return end
    S.A, S.B = H.crateOn(S.free[1]), H.crateOn(S.free[2])
    if not need(S.A.inv ~= nil and S.B.inv ~= nil, "two crates that hold things") then S.dead = true end
    H.reread()
    say("screen " .. core:getScreenWidth() .. "x" .. core:getScreenHeight() .. ", scale " .. tostring(ZeD.T.scale) .. ", One list was " .. tostring(S.near))
end)
-- is the posted mouse there at all? (ten seconds: key_post.ps1 looks for the game's window every few of them)
step(20, function()
    S.mx, S.my = math.floor(core:getScreenWidth() / 2), math.floor(core:getScreenHeight() / 3)
    H.post("MOVE")
end)
Q.waitFor(1, 900, function() return S.dead or H.there() end, function(ok)
    S.mouse = ok and not S.dead
    if not S.dead then
        check(S.mouse, "the posted mouse reaches this game (key_post.ps1 is not beside the game: start it with pwsh -File key_post.ps1 -Minutes 25)", H.pointer())
    end
end)

-- ===================================================================== 346.1: a closed stack picked whole, then Ctrl-clicked
function H.stack()
    local c = H.cnt("w")
    for rep, st in pairs(c._stacks or {}) do
        for _, it in ipairs(S.pens) do if rep == it and st.count and st.count > 1 then return rep, st end end
    end
    return nil
end
function H.openHead()
    for _, h in ipairs(H.cnt("w")._openHeads or {}) do if h.key == S.stackKey then return h end end
    return nil
end
function H.pens(inv) local n = 0; for _, it in ipairs(S.pens) do if it:getContainer() == inv then n = n + 1 end end return n end
function H.pensPicked() local n, t = 0, H.sel("w", S.A.inv); for _, it in ipairs(S.pens) do if t[it] then n = n + 1 end end return n end
function H.headAt()
    local z = H.zone(H.cnt("w"), "stack:" .. tostring(S.stackKey))
    if not z then return nil, nil, "no zone for the stack" end
    return H.mid(H.cnt("w"), z)
end
function H.whole(way)
    H.part("punch 346 point 1, picked whole by the " .. way, true)
    step(1, function()
        S.pens = {}
        for i = 1, 4 do S.pens[i] = H.put(S.A.inv, "Base.Pencil") end
        S.one, S.two = H.put(S.A.inv, "Base.Hammer", "QA one"), H.put(S.A.inv, "Base.Screwdriver", "QA two")
        need(#S.pens == 4 and S.one and S.two, "things in the crate")
    end)
    H.show(function() return S.A end, "the first crate")
    waitFor(2, 300, function() return H.stack() ~= nil end, function(ok)
        local _, st = H.stack()
        if need(ok and st.count == 4, "four pencils make one closed stack", tostring(st and st.count)) then S.stackKey = st.key end
    end)
    H.bring("w", function() return (H.stack()) end, "the stack")
    if way == "mouse" then
        H.click("the stack's arrow", H.headAt)
        waitFor(2, 200, function() return H.openHead() ~= nil end, function(ok) need(ok, "a click on its arrow opens the stack") end)
        H.click("the open stack's heading", H.headAt, "R")
        waitFor(2, 200, function() return H.menu() ~= nil and H.menu()._ctx.open end, function(ok) need(ok, "a right-click on its heading brings the menu") end)
        step(15, function() H.menuAway() end)
        step(15, function() end)
        H.click("the open stack's heading", H.headAt)
        waitFor(2, 200, function() return H.openHead() == nil and H.stack() ~= nil end, function(ok) need(ok, "a click on its heading shuts the stack") end)
    else
        H.padOn(RT.ww)
        H.focus(RT.ww, "worldMainInv", function() return (H.stack()) end, "the closed stack")
        H.button("A", 700)
        step(2, function() need(H.pensPicked() == 4, "hold A picks the closed stack whole", H.pensPicked() .. " of 4") ; H.padOff() end)
        step(20, function() end)
    end
    step(10, function() need(H.pensPicked() == 4 and H.stack() ~= nil, "the stack is closed and all four are picked", H.pensPicked() .. " of 4 picked") end)
    H.ctrl(true)
    H.clickRow("w", function() return (H.stack()) end, "the closed stack, with Ctrl")
    step(10, function()
        check(H.pensPicked() == 0, S.name .. ": a Ctrl-click lets the closed stack go whole", H.pensPicked() .. " of 4 still picked; picked: " .. H.picks("w", S.A.inv))
    end)
    H.clickRow("w", function() return S.one end, "another row, with Ctrl")
    H.ctrl(false)
    waitFor(5, 200, function() local _, h = H.foot("w", "take"); return h ~= nil and h.spec and h.spec.label == ZeD.tr("UI_ZeD_Controls_TakeMarked") end, function(ok)
        need(ok and H.sel("w", S.A.inv)[S.one] == true, "one other row is picked and the button says Take marked", H.footWords("w") .. "; picked: " .. H.picks("w", S.A.inv))
    end)
    if way == "mouse" then H.shot("1_stack_let_go") end
    H.click("Take marked", function()
        local i = H.foot("w", "take")
        local z = i and H.zone(H.cnt("w"), "cc:" .. i)
        if not z then return nil, nil, "no such button" end
        return H.mid(H.cnt("w"), z)
    end)
    waitFor(5, 600, function() return S.one:getContainer() ~= S.A.inv end, function(ok) need(ok, "Take marked takes the other row") end)
    step(90, function()
        check(H.pens(S.A.inv) == 4 and S.two:getContainer() == S.A.inv, S.name .. ": Take marked moves the row that is picked and none of the stack",
            H.pens(S.A.inv) .. " of 4 pencils still in the crate")
    end)
end
H.whole("mouse")
H.whole("controller")

-- ===================================================================== 346.2: Ctrl-click on the container on show
H.part("punch 346 point 2", true)
step(1, function() H.put(S.A.inv, "Base.Hammer", "QA one"); H.put(S.B.inv, "Base.Saw", "QA two") end)
H.show(function() return S.A end, "the first crate")
step(20, function() S.w0 = RT.ww():getWidth() end)
H.ctrl(true)
H.stripClick(function() return S.A.inv end, "the container on show")
waitFor(5, 200, function() return #RT.ww()._mcSelected == 1 end, function(ok) need(ok, "a Ctrl-click picks the container on show") end)
step(90, function()
    local w, c = RT.ww(), H.cnt("w")
    check(WW._colCount(w) == 1 and #(c._selectedContainers or {}) == 1 and near(w:getWidth(), S.w0), "punch 346 point 2: Ctrl-click on the container on show, alone: one column, the window as wide",
        WW._colCount(w) .. " counted, " .. #(c._selectedContainers or {}) .. " shown, " .. n0(S.w0) .. " to " .. n0(w:getWidth()))
end)
H.stripClick(function() return S.B.inv end, "a second container")
waitFor(5, 200, function() return #(H.cnt("w")._selectedContainers or {}) == 2 end, function(ok) need(ok, "a Ctrl-click opens the second beside it") end)
step(90, function() S.w2 = RT.ww():getWidth() end)
H.stripClick(function() return S.A.inv end, "the container on show, beside the second")
step(90, function()
    local w, c = RT.ww(), H.cnt("w")
    check(WW._colCount(w) == 2 and #(c._selectedContainers or {}) == 2 and near(w:getWidth(), S.w2), "punch 346 point 2: ... and with a second one open: two columns, the window as wide",
        WW._colCount(w) .. " counted, " .. #(c._selectedContainers or {}) .. " shown, " .. n0(S.w2) .. " to " .. n0(w:getWidth()))
end)
H.stripClick(function() return S.A.inv end, "the container on show, once more")
step(90, function()
    local w, c = RT.ww(), H.cnt("w")
    check(WW._colCount(w) == 2 and #(c._selectedContainers or {}) == 2 and near(w:getWidth(), S.w2), "punch 346 point 2: ... and picked again: still two, still as wide",
        WW._colCount(w) .. " counted, " .. #(c._selectedContainers or {}) .. " shown, " .. n0(S.w2) .. " to " .. n0(w:getWidth()))
end)
H.ctrl(false)
H.shot("2_container_on_show")

-- ===================================================================== 346.3: a second crate over an object's card
H.part("punch 346 point 3", true)
step(1, function()
    H.put(S.A.inv, "Base.Hammer", "QA one"); H.put(S.B.inv, "Base.Saw", "QA two")
    SCampfireSystem.instance:addCampfire(S.free[3])
    S.fireSq = S.free[3]
end)
H.show(function() return S.A end, "the first crate")
waitFor(20, 300, function() return CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq) ~= nil end, function(ok)
    if not need(ok, "a campfire beside him") then return end
    local lo = CCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
    ISCampingMenu.onDisplayInfo(nil, p, lo:getIsoObject(), lo)
end)
waitFor(5, 300, function() local w = RT.ww(); return w._drawerObject ~= nil and w._drawerMode == "object" end, function(ok)
    need(ok, "the campfire's Info opens its card in the World window", tostring(RT.ww()._drawerMode))
end)
step(60, function()
    local w = RT.ww()
    need(w._drawerObject ~= nil and w._mainContent._inventory ~= S.B.inv and #w._mcSelected == 0, "its card stands, one list beside it")
    S.w0 = w:getWidth()
end)
H.shot("3_card_open")
H.ctrl(true)
H.stripClick(function() return S.B.inv end, "the second crate")
H.ctrl(false)
rest(2000)
step(1, function()
    local w, c, there = RT.ww(), H.cnt("w"), false
    for _, cs in ipairs(c._colStates or {}) do if cs.inventory == S.B.inv then there = true end end
    check(#w._mcSelected == 1 and #(c._selectedContainers or {}) == 2 and there, "punch 346 point 3: an object's card open, a second crate Ctrl-clicked: its column is beside the list two seconds later",
        #w._mcSelected .. " picked, " .. #(c._selectedContainers or {}) .. " shown, the card " .. (w._drawerObject and "still there" or "gone") .. ", " .. n0(S.w0) .. " to " .. n0(w:getWidth()))
end)
H.shot("4_second_crate")

-- ===================================================================== 346.4: the Character window's left edge past the widest
for _, tab in ipairs({ "loot", "health" }) do
    H.part("punch 346 point 4, " .. (tab == "loot" and "Loot" or "with a tab open"), true)
    step(1, function() need(RT.charTab(tab) or tab == "loot", "the tab opens", tostring(RT.cw()._activeTab)) end)
    step(90, function()
        local w = RT.cw()
        w:setX(math.floor(core:getScreenWidth() * 0.7) - w:getWidth())
        w:bringToTop()
    end)
    H.go("the left edge", function() local w = RT.cw(); return w:getAbsoluteX() + 2, w:getAbsoluteY() + math.floor(w:getHeight() / 2) end)
    waitFor(1, 300, function() return RT.cw()._rzLit == "w" end, function(ok) need(ok, "the left edge shows its handle", tostring(RT.cw()._rzLit)) end)
    step(1, function()
        local w = RT.cw()
        S.right, S.w0, S.x0, S.off, S.widest = w:getX() + w:getWidth(), w:getWidth(), w:getX(), 0, 0
        S.asked, S.drawn, S.eachErr = 0, 0, nil
        S.each = function()
            local v = RT.cw()
            S.off = math.max(S.off, math.abs(v:getX() + v:getWidth() - S.right))
            S.widest = math.max(S.widest, v:getWidth())
            if v._resizing then S.asked, S.drawn = math.max(S.asked, S.right - getMouseX()), S.drawn + 1 end
        end
    end)
    H.down("L")
    waitFor(1, 100, function() return RT.cw()._resizing == true end, function(ok) need(ok and RT.cw()._resizeMode == "w", "the edge is held", tostring(RT.cw()._resizeMode)) end)
    for _, f in ipairs({ 0.8, 0.5, 0.25, 0 }) do
        H.go("the edge drawn out", function() return math.floor(S.x0 * f) + 2, S.my end)
        waitFor(1, 25, function() return false end, function() end)
    end
    H.up("L")
    step(60, function()
        local w = RT.cw()
        S.each = nil
        local after = w:getX() + w:getWidth()
        need(S.drawn > 20 and S.asked > S.widest + 20, "the edge was drawn out past the widest the window goes",
            n0(S.w0) .. " to " .. n0(S.widest) .. " as drawn, " .. n0(S.asked) .. " asked for, " .. S.drawn .. " drawn frames read" .. (S.eachErr and (", then " .. S.eachErr) or ""))
        check(S.off <= 1 and near(after, S.right), S.name .. ": the left edge past the widest, the right edge stays, during the drag and after",
            "at " .. n0(S.right) .. ", off by " .. n0(S.off) .. " at most, after " .. n0(after) .. "; wide " .. n0(S.w0) .. " to " .. n0(w:getWidth())
            .. ", " .. n0(S.widest) .. " at most, " .. n0(S.asked) .. " asked for, " .. S.drawn .. " drawn frames of the drag read")
    end)
end
H.shot("5_left_edge")

-- ===================================================================== 346.5: a low window at the screen's foot
for _, k in ipairs({ "c", "w" }) do
    local function win() if k == "c" then return RT.cw() end return RT.ww() end
    H.part("punch 346 point 5, the " .. (k == "c" and "Character" or "World") .. " window", true)
    step(1, function() win():bringToTop(); S.h0 = win():getHeight() end)
    H.go("the lower edge", function() local w = win(); return w:getAbsoluteX() + math.floor(w:getWidth() / 2), w:getAbsoluteY() + w:getHeight() - 2 end)
    H.down("L")
    waitFor(1, 100, function() return win()._resizing == true end, function(ok) need(ok and win()._resizeMode == "s", "the lower edge is held", tostring(win()._resizeMode)) end)
    H.go("the lower edge drawn up", function() local w = win(); return S.mx, w:getAbsoluteY() + math.floor(S.h0 * 0.55) end)
    H.up("L")
    step(20, function() need(win():getHeight() < S.h0 - 40 and not win()._resizing, "the window is low", n0(S.h0) .. " to " .. n0(win():getHeight())) end)
    H.go("the title bar", function()
        -- (a place on it that is none of its boxes: the window's own, the pins)
        local w = win()
        local boxes = { w:windowBoxRect() or false, w:pinRect() or false, w._halves and ZeD.Halves.pinRect(w, "left") or false }
        for _, f in ipairs({ 0.35, 0.65, 0.2, 0.8, 0.5 }) do
            local x, free = math.floor(w:getWidth() * f), true
            for _, b in ipairs(boxes) do if b and x >= b.x - 6 and x < b.x + b.w + 6 then free = false end end
            if free then return w:getAbsoluteX() + x, w:getAbsoluteY() + math.floor(w:titleBarHeight() / 2) end
        end
        return nil, nil, "a box everywhere"
    end)
    step(30, function() win()._lastTitleClick = nil end)
    H.down("L")
    waitFor(1, 100, function() return win().moving == true end, function(ok) need(ok, "the title bar is held") end)
    for _, f in ipairs({ 0.5, 1 }) do
        H.go("the window dragged down", function()
            local w = win()
            local foot = core:getScreenHeight() - w:getHeight() + math.floor(w:titleBarHeight() / 2) - 1
            return S.mx, S.my + math.floor((foot - S.my) * f)
        end)
        step(5, function() end)
    end
    H.up("L")
    step(40, function()
        local w = win()
        S.x, S.y, S.w0, S.h = w:getX(), w:getY(), w:getWidth(), w:getHeight()
        need(near(S.y + S.h, core:getScreenHeight(), 12), "the low window stands at the screen's foot", n0(S.y + S.h) .. " of " .. core:getScreenHeight())
    end)
    if k == "c" then H.shot("6_low_window") end
    step(1, function() RT.pairShut() end)
    step(50, function() need(win() == nil, "the windows close"); RT.pairOpen() end)
    waitFor(90, 300, function() return win() ~= nil end, function(ok)
        if not need(ok, "the windows open") then return end
        local w = win()
        check(near(w:getY(), S.y) and near(w:getHeight(), S.h), S.name .. ": low and at the screen's foot, closed and opened: there again",
            "top " .. n0(S.y) .. " to " .. n0(w:getY()) .. ", high " .. n0(S.h) .. " to " .. n0(w:getHeight()))
        if not (near(w:getX(), S.x) and near(w:getWidth(), S.w0)) then
            say("NOTE it came back at " .. n0(w:getX()) .. ", " .. n0(w:getWidth()) .. " wide; it was at " .. n0(S.x) .. ", " .. n0(S.w0) .. " wide")
        end
    end)
end

-- ===================================================================== 346.6: Go to saved position in Grid view
function H.winMenu(row, what)
    H.click("the window's box", function()
        local w = RT.ww()
        local b = w:windowBoxRect()
        return w:getAbsoluteX() + b.x + math.floor(b.w / 2), w:getAbsoluteY() + b.y + math.floor(b.h / 2)
    end)
    waitFor(8, 200, function() local m = ZeD.WindowMenu.current; return m ~= nil and m._ctx.open end, function(ok) need(ok, "the window's menu opens") end)
    H.click(what, function()
        local m = ZeD.WindowMenu.current
        for ri, r in ipairs(m and m._levels[1].rows or {}) do
            if r.def and r.def.name == ZeD.tr(row) then
                local z = H.zone(m, "row:1:" .. ri)
                if z then return H.mid(m, z) end
            end
        end
        return nil, nil, "the menu has no such row"
    end)
    waitFor(5, 200, function() local m = ZeD.WindowMenu.current; return not (m and m._ctx.open) end, function(ok) need(ok, what .. ": the menu goes") end)
end
H.part("punch 346 point 6", true)
step(1, function()
    for i = 1, 6 do H.put(S.A.inv, "Base.Hammer", "QA thing " .. i) end
    H.asList(S.A.inv, true)
    S.placesWas = { p = WP.places, f = WP.FILE }   -- (a file and a list of its own: his saved places are not read or written)
    WP.places, WP.FILE = {}, "ZeD_window_places_qa.txt"
end)
H.show(function() return S.A end, "the first crate")
step(60, function() need(IR.isGridKey(IR.containerKey(S.A.inv, p), p), "the crate is in Grid view") end)
H.winMenu("UI_ZeD_WinMenu_SavePos", "Save position")
step(30, function()
    local w = RT.ww()
    need(WP.has(w), "a place is saved")
    S.x, S.w0, S.trail = w:getX(), w:getWidth(), n0(w:getX()) .. " (" .. n0(w:getWidth()) .. " wide)"
    S.crept = false
end)
for i = 1, 3 do
    H.winMenu("UI_ZeD_WinMenu_GoSaved", "Go to saved position")
    step(60, function()
        local w = RT.ww()
        S.trail = S.trail .. ", " .. n0(w:getX()) .. " (" .. n0(w:getWidth()) .. ")"
        if not (near(w:getX(), S.x) and near(w:getWidth(), S.w0)) then S.crept = true end
    end)
end
step(60, function()
    need(IR.isGridKey(IR.containerKey(S.A.inv, p), p), "still in Grid view")
    check(not S.crept and near(RT.ww():getX(), S.x), "punch 346 point 6: Grid view, Go to saved position three times: the World window stays in its place, as wide", S.trail)
end)
H.shot("7_saved_grid")

-- ===================================================================== two lists side by side, in either window
local SIDE = {
    c = { win = RT.cw, zone1 = "charMC1", zone2 = "charMainInv", word = "UI_ZeD_Controls_MoveMarked", what = "the Character window",
        left = function() return S.bagInv end, right = function() return p:getInventory() end, dest = function() return S.A.inv end },
    w = { win = RT.ww, zone1 = "worldMC1", zone2 = "worldMainInv", word = "UI_ZeD_Controls_TakeMarked", what = "the World window",
        left = function() return S.B.inv end, right = function() return S.A.inv end, dest = function() return p:getInventory() end },
}
-- three kinds of thing a container has none of: each has a row of its own there (H.whyNot). He has a Claw Hammer of his own: a hammer
-- named "QA right 1" went behind it, and four parts in the Character window stopped there (Dec 24 2026)
function H.freeKinds(inv)
    local has, out, items = {}, {}, inv:getItems()
    for i = 0, items:size() - 1 do has[items:get(i):getFullType()] = true end
    for _, t in ipairs({ "Hammer", "Screwdriver", "Saw", "Spatula", "Ladle", "Whisk", "Strainer", "Corkscrew", "CheeseGrater", "PizzaCutter", "TinOpener" }) do
        if #out < 3 and not has["Base." .. t] then out[#out + 1] = "Base." .. t end
    end
    return out
end
function H.two(k)
    local D = SIDE[k]
    step(1, function()
        if k == "c" then
            S.bag = RT.give("Base.Bag_Schoolbag")
            if not need(S.bag ~= nil, "a school bag") then return end
            p:setClothingItem_Back(S.bag)
            S.bagInv = S.bag:getItemContainer()
            H.asList(S.bagInv)
        end
        S.L, S.R = {}, {}
        local l, r = H.freeKinds(D.left()), H.freeKinds(D.right())
        if not need(#l == 3 and #r == 3, "three kinds of thing each list has none of yet", #l .. " and " .. #r) then return end
        for i = 1, 3 do
            S.L[i], S.R[i] = H.put(D.left(), l[i], "QA left " .. i), H.put(D.right(), r[i], "QA right " .. i)
        end
        need(#S.L == 3 and #S.R == 3, "three things in each")
    end)
    H.show(function() return S.A end, "the first crate")
    waitFor(5, 300, function() H.reread(); return H.index(D.win(), D.left()) ~= nil end, function(ok)
        if not need(ok, "the second list's container is on the strip") then return end
        if k == "c" then CW.toggleColumn(D.left(), pn) else WW.toggleColumn(D.left(), pn) end
    end)
    waitFor(40, 300, function() return #(H.cnt(k)._colStates or {}) == 2 end, function(ok) need(ok, "two lists side by side", #(H.cnt(k)._colStates or {}) .. " lists") end)
end
function H.both(k) local D = SIDE[k]; return "left: " .. H.picks(k, D.left()) .. " | right: " .. H.picks(k, D.right()) end
function H.are(k, l, r) local D = SIDE[k]; return H.picks(k, D.left()) == l and H.picks(k, D.right()) == r end

-- 346.7: picked by mouse, the D-pad pressed, the mouse moved, one of the right rows dragged
H.part("punch 346 point 7, dragged", true)
H.two("c")
H.ctrl(true)
for _, t in ipairs({ { "L", 1 }, { "L", 2 }, { "R", 1 }, { "R", 2 } }) do
    H.clickRow("c", function() return S[t[1]][t[2]] end, "a row, with Ctrl")
end
H.ctrl(false)
step(10, function() need(H.are("c", H.names(S.L[1], S.L[2]), H.names(S.R[1], S.R[2])), "two rows picked in each list", H.both("c")) end)
H.padOn(RT.cw)
step(1, function() S.at = F.getFocusedElement(RT.cw()) end)
P.tapDir(step, "down")
step(10, function()
    local at = F.getFocusedElement(RT.cw())
    -- (told by the thing it stands on: the stops are made anew, so the element itself is never the same one)
    if at and not (S.at and at.id == S.at.id and at.item == S.at.item) then
        check(H.are("c", H.names(S.L[1], S.L[2]), H.names(S.R[1], S.R[2])), "punch 346 point 7: the D-pad pressed: each list keeps its two picks", H.both("c"))
    else
        Q.skip("punch 346 point 7: the D-pad pressed", "the D-pad's Down moved the controller nowhere: " .. H.both("c"))
    end
    Det.setLockedMode("kbm")
end)
H.shot("8_two_lists_picked")
H.bring("c", function() return S.R[1] end, "a right row")
H.go("a right row", function() return H.rowAt(H.cnt("c"), S.R[1]) end)
step(20, function()
    check(H.are("c", H.names(S.L[1], S.L[2]), H.names(S.R[1], S.R[2])), "punch 346 point 7: the mouse moved: each list still has them", H.both("c"))
    H.cnt("c")._zedLastClick = nil
end)
H.down("L")
H.go("the row dragged", function() return S.mx, S.my + ZeD.T.px(30) end)
H.go("the row dragged over the World window's list", function()
    local c = H.cnt("w")
    return c:getAbsoluteX() + math.floor(c:getWidth() / 2), c:getAbsoluteY() + math.floor(c:getHeight() / 2)
end)
step(5, function() need(H.cnt("c")._drag:isActive(), "the row is being dragged") end)
H.up("L")
waitFor(5, 600, function() return S.R[1]:getContainer() == S.A.inv and S.R[2]:getContainer() == S.A.inv end, function(ok)
    check(ok, "punch 346 point 7: one of the right rows dragged to the crate: both go", H.names(S.R[1]) .. " " .. tostring(S.R[1]:getContainer() == S.A.inv) .. ", "
        .. H.names(S.R[2]) .. " " .. tostring(S.R[2]:getContainer() == S.A.inv))
end)
step(60, function()
    check(S.L[1]:getContainer() == S.bagInv and S.L[2]:getContainer() == S.bagInv and S.R[3]:getContainer() == p:getInventory(), "punch 346 point 7: ... and nothing else goes", H.both("c"))
end)

-- 44, 72d and the second half of 346.7: the controller's marks
for _, k in ipairs({ "c", "w" }) do
    local D = SIDE[k]
    local function mark(list, i) H.focus(D.win, list == "L" and D.zone1 or D.zone2, function() return S[list][i] end, "row " .. i .. " of the " .. (list == "L" and "left" or "right") .. " list"); H.button("A", 700) end
    H.part("punch 44, " .. D.what, false)
    H.two(k)
    H.padOn(D.win)
    mark("L", 1)
    step(1, function() check(H.are(k, H.names(S.L[1]), ""), S.name .. ": hold A on a row of the side column marks it there and nowhere else", H.both(k)) end)
    -- (H.focus puts the controller on a row at once: that a player gets from one list to the other is asked with a press)
    P.tapDir(step, "right")
    step(8, function()
        local w = D.win()
        local z, el = F.getFocusedZone(w), F.getFocusedElement(w)
        local inv = el and ((el.item and el.item:getContainer()) or el.catInv or el.stackInv)
        check(inv ~= nil and inv == D.right(), S.name .. ": Right from that row goes to the main list",
            "from " .. S.L[1]:getName() .. " to " .. tostring(el and ((el.item and el.item:getName()) or el.id)) .. " in " .. tostring(z and z.zone))
    end)
    mark("R", 1)
    step(1, function() check(H.are(k, H.names(S.L[1]), H.names(S.R[1])), S.name .. ": hold A on a row of the main list: one mark in each", H.both(k)) end)
    mark("R", 2)
    step(1, function()
        local w = D.win()
        local el = F.getFocusedElement(w)
        local says = el and type(el.promptX) == "function" and el.promptX(w, el) or nil
        check(H.are(k, H.names(S.L[1]), H.names(S.R[1], S.R[2])) and IR.padMarkCount(w) == 3, S.name .. ": ... and a second one there: the side column's mark stays", H.both(k))
        check(says == ZeD.tr(D.word), "punch 346 point 7, " .. D.what .. ": the foot's X reads " .. ZeD.tr(D.word), tostring(says) .. "; the buttons: " .. H.footWords(k))
    end)
    H.shot(k == "c" and "9_marks_character" or "10_marks_world")
    H.button("X")
    waitFor(5, 600, function() return S.L[1]:getContainer() == D.dest() and S.R[1]:getContainer() == D.dest() and S.R[2]:getContainer() == D.dest() end, function(ok)
        check(ok, "punch 346 point 7, " .. D.what .. ": X moves the marked rows of both lists", "left 1 " .. tostring(S.L[1]:getContainer() == D.dest()) .. ", right 1 "
            .. tostring(S.R[1]:getContainer() == D.dest()) .. ", right 2 " .. tostring(S.R[2]:getContainer() == D.dest()))
    end)
    step(60, function() check(S.L[2]:getContainer() == D.left() and S.R[3]:getContainer() == D.right() and IR.padMarkCount(D.win()) == 0, S.name .. ": ... and no other, and the marks are gone", H.both(k)) end)
    -- a tap of A: every list's marks go, the row alone is picked in its own list
    for _, way in ipairs({ { "L", "R", "the side column" }, { "R", "L", "the main list" } }) do
        H.part("punch 72d, " .. D.what .. ", A on a row of " .. way[3], false)
        H.two(k)
        H.padOn(D.win)
        mark("L", 1)
        mark("R", 1)
        step(1, function() need(H.are(k, H.names(S.L[1]), H.names(S.R[1])), "a mark in each list", H.both(k)) end)
        H.focus(D.win, way[1] == "L" and D.zone1 or D.zone2, function() return S[way[1]][2] end, "another row of " .. way[3])
        H.button("A")
        step(15, function()
            local w = D.win()
            local it = S[way[1]][2]
            check(H.are(k, way[1] == "L" and H.names(it) or "", way[1] == "R" and H.names(it) or "") and w._drawerItem == it and not H.cnt(k)._padMarks,
                S.name .. ": every list's marks go, and that row alone is picked, its card open", H.both(k) .. "; the card shows " .. tostring(w._drawerItem and w._drawerItem:getName()))
        end)
    end
end

-- ===================================================================== 347.3: Smash Watermelon remembered
local TABLES = { "furniture_tables_high_01_16", "furniture_tables_high_01_0", "furniture_tables_high_01_8", "furniture_tables_high_01_24",
    "furniture_tables_high_01_32", "furniture_tables_high_01_40", "furniture_tables_low_01_0", "furniture_tables_low_01_8" }
Q.step(1, function()
    if S.dead then return end
    local st, G = p:getStats(), ZeD.MenuGuess
    S.hunger, S.thirst = st:get(CharacterStat.HUNGER), st:get(CharacterStat.THIRST)
    S.guess, S.style = ZeD.Settings.menuGuessOption:getValue(), ZeD.Settings.contextStyleOption:getValue()
    S.G = { moves = G._moves[pn], picks = G._picks[pn] }
    ZeD.Settings.menuGuessOption:setValue(2)
    ZeD.Settings.contextStyleOption:setValue(2)
end)
function H.melonsLeft()
    local out = {}
    for _, it in ipairs(S.melons) do if it:getContainer() == p:getInventory() then out[#out + 1] = it end end
    return out
end
-- the row the melons have in the list: the thing it stands for
function H.melonRow()
    local left = H.melonsLeft()
    for _, it in ipairs(left) do if H.zone(H.cnt("c"), it) then return it end end
    return left[1]
end
function H.isSmash(def)
    local o = def and def.vanillaRef
    if type(o) ~= "table" or o.onSelect ~= ISInventoryPaneContextMenu.OnNewCraft then return false end
    local ok, name = pcall(function() return o.param1:getName() end)
    return ok and string.find(tostring(name), "SmashWatermelon", 1, true) ~= nil
end
-- the rows behind a row: the list's own, or the game's while they have not been shown yet (the list makes them then)
function H.behind(def)
    if not def then return {} end
    if def.children and #def.children > 0 then return def.children end
    local out = {}
    if def.subOption and def._vanillaMenu then
        pcall(function()
            for _, o in ipairs(def._vanillaMenu:getSubMenu(def.subOption).options) do out[#out + 1] = { vanillaRef = o } end
        end)
    end
    return out
end
-- the row of the first level that smashes a watermelon or has it behind it (then the place there too), and that row
function H.smashAt(m)
    for ri, r in ipairs(m and m._levels[1].rows or {}) do
        if H.isSmash(r.def) then return ri, nil, r.def end
        for ci, kid in ipairs(H.behind(r.def)) do if H.isSmash(kid) then return ri, ci, r.def end end
    end
    return nil
end
function H.openOn(m) local lv = m and m._levels[1]; local r = lv and lv.sel and lv.rows[lv.sel]; return r and r.def end
function H.menuWords(m)
    local d = H.openOn(m)
    return "opens on " .. tostring(d and d.name) .. ", rule " .. tostring(m and m._zedGuessRule) .. ", " .. #(m and m._levels[1].rows or {}) .. " rows"
end
function H.kept()
    local t = ZeD.MenuGuess._picks[pn]
    local names = t and t.map["Base.Watermelon"]
    return names and table.concat(names, " > ") or "nothing"
end
function H.melon(way)
    local pad = way == "controller"
    H.part("punch 347 point 3, the " .. way, not pad)
    step(1, function()
        local st, G = p:getStats(), ZeD.MenuGuess
        st:set(CharacterStat.HUNGER, 0); st:set(CharacterStat.THIRST, 0)
        G._moves[pn], G._picks[pn] = nil, nil
        for _, name in ipairs(TABLES) do
            if not S.table then
                local o = IsoObject.new(getCell(), S.free[4], name)
                S.free[4]:AddTileObject(o)
                local ok, takes = pcall(function() return p:canUseAsGenericCraftingSurface(o) end)
                if ok and takes then S.table = o else H.objAway(o) end
            end
        end
        if not S.table then say("NOTE no table the game takes as a surface: the row can be chosen, the melon may stay whole") end
        S.hammer = RT.give("Base.Hammer")
        if pad then S.knife = RT.give("Base.KitchenKnife") end   -- (a knife too: Slice Watermelon is there as well, and the rows sit behind one)
        S.melons = { H.put(p:getInventory(), "Base.Watermelon"), H.put(p:getInventory(), "Base.Watermelon") }
        need(S.hammer and #S.melons == 2, "a hammer and two watermelons")
        S.first = nil
    end)
    step(60, function() end)
    if pad then H.padOn(RT.cw) end   -- (without it no press reached the game: the menu opened, and nothing had the controller)
    local function row() return H.melonRow() end
    local function open(second)
        if pad then
            H.focus(RT.cw, "charMainInv", row, "the watermelon")
            step(5, function()
                local w = RT.cw()
                local el = F.getFocusedElement(w)
                if need(el and el.onItemMenu, "the row has the game's menu") then el.onItemMenu(w, el) end
            end)
        else H.clickRow("c", row, second and "the other watermelon" or "the watermelon", "R") end
        waitFor(10, 300, function() local m = H.menu(); return m ~= nil and m._ctx.open and m._levels ~= nil and H.smashAt(m) ~= nil end, function(ok)
            need(ok, "its menu opens and has Smash Watermelon", H.menuWords(H.menu()))
        end)
    end
    open(false)
    step(5, function()
        local m = H.menu()
        S.ri, S.ci, S.def = H.smashAt(m)
        say("NOTE the first menu " .. H.menuWords(m) .. "; Smash Watermelon is " .. (S.ci and ("behind " .. tostring(S.def.name)) or "a row of its own"))
    end)
    if pad then
        step(5, function() need(P.jd.focus == H.menu(), "the menu has the controller", "it is with " .. tostring(P.jd.focus and P.jd.focus.Type)) end)
        for i = 1, 25 do
            step(2, function() local lv = H.menu()._levels[1]; if lv.sel ~= S.ri then P.dir("down") end end)
            step(3, function() P.up() end)
            step(4, function() end)
        end
        step(5, function() need(H.menu()._levels[1].sel == S.ri, "the D-pad goes to that row", H.menuWords(H.menu())) end)
        P.tap(step, "A")
        step(10, function() if S.ci then need(H.menu() ~= nil and #H.menu()._levels == 2, "A opens the rows behind it") end end)
        for i = 1, 12 do
            step(2, function() local m = S.ci and H.menu(); local lv = m and m._levels[2]; local r = lv and lv.rows[lv.sel or 1]; if r and not H.isSmash(r.def) then P.dir("down") end end)
            step(3, function() P.up() end)
            step(4, function() end)
        end
        step(5, function()
            if not S.ci then return end
            local m = H.menu()
            local lv = m and m._levels[2]
            local r = lv and lv.rows[lv.sel or 1]
            if need(r ~= nil and H.isSmash(r.def), "the D-pad goes to Smash Watermelon behind it", "on " .. tostring(r and r.def and r.def.name) .. ", " .. #(lv and lv.rows or {}) .. " rows") then P.down("A") end
        end)
        step(5, function() P.up() end)
        step(8, function() end)
    else
        H.go("its row", function() local z = H.zone(H.menu(), "row:1:" .. S.ri); if not z then return nil, nil, "no zone" end return H.mid(H.menu(), z) end)
        waitFor(20, 200, function() return not S.ci or #(H.menu() and H.menu()._levels or {}) >= 2 end, function(ok) need(ok, "the rows behind it open as the pointer rests there") end)
        H.go("Smash Watermelon", function()
            local m, id = H.menu(), "row:1:" .. S.ri
            if S.ci then for ri, r in ipairs(m._levels[2].rows) do if H.isSmash(r.def) then id = "row:2:" .. ri end end end
            local z = H.zone(m, id)
            if not z then return nil, nil, "no zone " .. id end
            return H.mid(m, z)
        end)
        H.down("L")
        H.up("L")
    end
    waitFor(5, 200, function() return H.kept() ~= "nothing" end, function(ok)
        check(ok, S.name .. ": Smash Watermelon is kept as the last pick on a watermelon", "kept: " .. H.kept())
        S.ok = ok
    end)
    waitFor(20, 900, function() return #H.melonsLeft() == 1 and H.idle() end, function(ok)
        if not ok then say("NOTE the watermelon was not smashed (" .. #H.melonsLeft() .. " left): the menu is asked again on one of them") end
        p:getStats():set(CharacterStat.HUNGER, 0)
        if pad then P.jd.focus = RT.cw() end
    end)
    step(40, function() need(#H.melonsLeft() >= 1, "a watermelon is left") end)
    open(true)
    step(15, function()
        local m = H.menu()
        local ri = H.smashAt(m)
        check(m._zedGuessRule == "repeat" and m._levels[1].sel == ri, S.name .. ": the other watermelon's menu opens on it", H.menuWords(m) .. "; kept: " .. H.kept())
    end)
    H.shot(pad and "12_melon_controller" or "11_melon_mouse")
end
H.melon("mouse")
H.melon("controller")

-- ===================================================================== 347.6: a belt box's name
function H.hud() return ZeD.Belt.getHUD(pn) end
function H.boxId(b) return tostring(b.kind) .. tostring(b.i or b.which or b.n or "") end
-- is this the key box b asks for its name by? (a gun in the main hand asks for its count, the watch for the part pointed at)
function H.asksBy(b, key)
    key = tostring(key)
    return key == H.boxId(b) or (b.kind == "hand" and b.which == "p" and key == "ammo") or (b.kind == "watch" and string.sub(key, 1, 5) == "watch")
        or (b.kind == "extra" and key == "x" .. tostring(b.id))
end
H.part("punch 347 point 6, the belt", true)
step(1, function() RT.pairShut() end)
waitFor(30, 300, function() local h = H.hud(); return h ~= nil and h._drawn and #(h._boxes or {}) > 0 end, function(ok)
    if not need(ok, "the belt is on the screen") then return end
    -- the outermost boxes that have a name, and one between
    local t, W = {}, { bag = true, hand = true, slot = true, speed = true, chat = true }
    for _, b in ipairs(H.hud()._boxes) do if W[b.kind] then t[#t + 1] = b end end
    table.sort(t, function(a, b) return a.x < b.x end)
    if not need(#t >= 3, "three boxes with a name", #t .. " boxes") then return end
    S.boxes = { t[1], t[#t], t[math.floor((#t + 1) / 2)] }
    say("NOTE " .. #t .. " boxes with a name, the belt at " .. n0(H.hud():getAbsoluteX()) .. ", " .. n0(H.hud():getWidth()) .. " wide")
end)
for i, where in ipairs({ "the leftmost", "the rightmost", "one in the middle" }) do
    step(1, function() S.b = S.boxes[i] end)
    H.go("away from the belt", function() return core:getScreenWidth() / 2, core:getScreenHeight() / 3 end)
    rest(700)
    H.go("a box of the belt", function() local h = H.hud(); return h:getAbsoluteX() + S.b.x + S.b.w / 2, h:getAbsoluteY() + S.b.y + S.b.h / 2 end)
    waitFor(1, 400, function() local s = ZeD.Balloon._slot; return ZeD.Balloon.up() and s.owner == H.hud() and s.box ~= nil end, function(ok)
        need(ok, "its name comes", S.b.kind)
    end)
    step(20, function()
        local s = ZeD.Balloon._slot
        S.key, S.words = s.key, tostring(s.content and s.content.title)
        S.box = { x = s.box.x, y = s.box.y, w = s.box.w, h = s.box.h }
        local h = H.hud()
        local cx, cy = S.box.x + S.box.w / 2 - h:getAbsoluteX(), S.box.y + S.box.h / 2 - h:getAbsoluteY()
        local over = h:boxAt(cx, cy)
        S.onto = (over and H.boxId(over) ~= H.boxId(S.b)) and over or nil
        S.over = S.onto and ("over the box " .. H.boxId(S.onto)) or "over no other box"
        S.n, S.lost, S.moved, S.other, S.drawnAt, S.still = 0, 0, 0, nil, nil, 0
    end)
    if i == 2 then H.shot("13_belt_name") end
    H.go("the name", function() return S.box.x + S.box.w / 2, S.box.y + S.box.h / 2 end)
    step(1, function() S.t0 = getTimestampMs() end)
    waitFor(1, 900, function()
        local s = ZeD.Balloon._slot
        S.n = S.n + 1
        -- (s.t is when a name last drew: the same time in two looks running is a frame with none)
        if s.t == S.drawnAt then S.still = S.still + 1 else S.still, S.drawnAt = 0, s.t end
        if s.key ~= S.key then S.other = tostring(s.content and s.content.title) end
        if S.onto then
            -- (its name lies over another box, and the pointer with it: that box's name, at once. A box without words leaves the first)
            local late = getTimestampMs() - S.t0 > 100
            if s.key == nil or S.still >= 2 then S.lost = S.lost + 1
            elseif late and S.onto.kind ~= "notice" and S.onto.kind ~= "extra" and not H.asksBy(S.onto, s.key) then S.moved = S.moved + 1 end
        elseif not ZeD.Balloon.up() or s.key ~= S.key then S.lost = S.lost + 1
        elseif not (near(s.box.x, S.box.x) and near(s.box.y, S.box.y)) then S.moved = S.moved + 1 end
        return getTimestampMs() - S.t0 > 1500
    end, function()
        if S.onto then
            check(S.lost == 0 and S.moved == 0, "punch 347 point 6, 353 A13: " .. where .. " box of the belt, the pointer on its name where it lies over another box: no frame without a name, and at once it is that box's",
                H.boxId(S.b) .. ", \"" .. S.words .. "\" " .. S.over .. "; of " .. S.n .. " frames " .. S.lost .. " with no name, " .. S.moved .. " with another box's after the first 100 ms" .. (S.other and (", then \"" .. S.other .. "\"") or ""))
            return
        end
        check(S.lost == 0 and S.moved == 0, "punch 347 point 6: " .. where .. " box of the belt, the pointer on its name: the name stays put for 1.5 seconds",
            S.b.kind .. ", \"" .. S.words .. "\" " .. S.over .. "; gone in " .. S.lost .. " of " .. S.n .. " frames, moved in " .. S.moved .. (S.other and (", then \"" .. S.other .. "\"") or ""))
    end)
    if i == 2 then H.shot("14_belt_on_the_name") end
end

-- ===================================================================== 347.7: the red radio's glass
H.part("punch 347 point 7, the red radio", false)
step(1, function()
    S.radio = RT.give("Base.RadioRed")
    local dd = S.radio and S.radio:getDeviceData()
    if not need(dd ~= nil, "a red radio") then return end
    dd:setHasBattery(true); dd:setPower(1); dd:setIsTurnedOn(true); dd:setChannel(93200)
    p:setPrimaryHandItem(S.radio)
    S.station = tostring(getZomboidRadio():getChannelName(93200))
end)
step(60, function() need(RT.charTab("radio"), "the Radio tab opens", tostring(RT.cw()._activeTab)) end)
rest(2500)
-- a station whose name fits this glass stands still, as it should: then the same station has a longer name for this part
step(1, function()
    S.whole = 0
    S.textWas = ZeD.Px.text
    ZeD.Px.text = function(cv, v, ...)
        if string.upper(tostring(v)) == string.upper(S.station) then S.whole = S.whole + 1 end
        return S.textWas(cv, v, ...)
    end
end)
rest(700)
step(1, function()
    ZeD.Px.text, S.textWas = S.textWas, nil
    if S.whole == 0 then return end
    say("NOTE " .. S.station .. " fits this glass whole: a longer name stands in for it")
    S.station = "LBMW - Kentucky Radio, the voice of Knox County and Louisville"
    S.chanWas = ZeD.RadioOps.chanName
    ZeD.RadioOps.chanName = function(hz) if hz == 93200 then return S.station end return S.chanWas(hz) end
end)
rest(1500)
step(1, function()
    -- what the glass writes, letter by letter, as ZeD's own pixel writer is given it
    local loop = string.upper(S.station .. "   ")
    S.loop, S.pieces, S.order, S.last = loop .. loop, {}, {}, nil
    S.textWas = ZeD.Px.text
    ZeD.Px.text = function(cv, v, ...)
        local u = string.upper(tostring(v))
        if #u >= 4 then
            local at = string.find(S.loop, u, 1, true)
            if at and u ~= S.last then
                S.last = u
                S.order[#S.order + 1] = u
                S.pieces[at <= #loop and at or at - #loop] = u
            end
        end
        return S.textWas(cv, v, ...)
    end
end)
step(1, function() S.t0 = getTimestampMs() end)
waitFor(1, 9000, function() return getTimestampMs() - S.t0 > (#S.station + 5) * 320 end, function() end)
step(1, function()
    ZeD.Px.text, S.textWas = S.textWas, nil
    local n, least, most, short, long = 0, nil, 0, nil, nil
    for _, u in pairs(S.pieces) do
        n = n + 1
        local w = ZeD.Px.textWidth(u, "35", 1)
        if not least or w < least then least, short = w, u end
        if w > most then most, long = w, u end
    end
    if not need(n > 0, "the glass writes the station's name", S.station) then return end
    -- the glass's own width: the narrowest a red radio's plate has that holds the longest piece
    local glass = nil
    for id, des in pairs(ZeD.PhysPx.plates) do
        if string.find(tostring(id), "radio_red", 1, true) == 1 then
            for _, part in ipairs(des.parts or {}) do for _, f in ipairs(part.fields or {}) do
                if f.t == "text" and f.src == "line" and f.w and f.w >= most and (not glass or f.w < glass) then glass = f.w end
            end end
        end
    end
    local words = S.station .. ": " .. n .. " pieces, " .. tostring(least) .. " to " .. tostring(most) .. " dots on a glass of " .. tostring(glass) .. ", \"" .. tostring(short) .. "\" and \"" .. tostring(long) .. "\""
    -- (12 dots: a piece is counted at 4 dots a letter, and its spaces, commas and i's are narrower. Counted at 6, the old fault, a third stays empty)
    check(glass ~= nil and most <= glass and least >= glass - 12, "punch 347 point 7: every piece of the station's name fills the glass to within three letters, and none is wider", words)
    check(n >= #S.station + 2, "punch 347 point 7: it goes round, from each of its letters in turn", n .. " of " .. (#S.station + 3) .. " in " .. (#S.station + 5) .. " letters' time")
end)
for i = 1, 3 do
    step(5, function() core:TakeFullScreenshot("zqa_fx_queue_" .. (14 + i) .. "_red_radio_" .. i .. ".png") end)
    rest(1000)
end
step(40, function() end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    Events.OnPostUIDraw.Remove(H.drawn)
    H.tidy()
    print("ZEDQA MOUSE FREE")
end)
Q.step(30, function()
    if S.G then
        local G, st = ZeD.MenuGuess, p:getStats()
        G._moves[pn], G._picks[pn] = S.G.moves, S.G.picks
        ZeD.Settings.menuGuessOption:setValue(S.guess)
        ZeD.Settings.contextStyleOption:setValue(S.style)
        st:set(CharacterStat.HUNGER, S.hunger); st:set(CharacterStat.THIRST, S.thirst)
    end
    if S.table then H.objAway(S.table); S.table = nil end
    local lo = S.fireSq and SCampfireSystem.instance:getLuaObjectOnSquare(S.fireSq)
    if lo then SCampfireSystem.instance:removeCampfire(lo) end
    for _, k in ipairs(S.crates) do if k.o then H.objAway(k.o); k.o = nil end end
    local md = p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.near then ZeD.Settings.setNearbyLoot(true) end
    if S.inst ~= nil then p:setTimedActionInstantCheat(S.inst) end
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
end)
Q.step(40, function()
    H.reread()
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_queue") end
end)
Q.step(40, function()
    check(JoypadState.players[1] == nil and not H.menu() and #(RT.cw() and RT.cw()._mcSelected or {}) == 0 and p:getClothingItem_Back() == S.backWas,
        "put back: no controller, no menu, no columns, his own bag", "controller " .. tostring(JoypadState.players[1] ~= nil))
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
