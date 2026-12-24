-- ZeDUI/tools/qa/fx_gaps_tabs.lua  (Dec 23 2026, QA; tag fx_gaps_tabs): punch 351 (lines too close to buttons), its points 3, 4 and the
-- in-game half of 6, and punch 352's point 3, in a save, single player (the list: ZeDUI/qa/next_pair_20261223/to_press.md).
--   351.4  three and four containers side by side, in the World window (crates) and in the Character window (bags): the arrows between
--          them. One thing goes round every ordered pair of lists, by a click and then by a drag onto the arrow, and each button of
--          each strip is used once each way: it comes to the right container and nothing else moves
--   351.3  Journal: a month folded and opened, Delete on its first line (lines this script wrote), Cancel and Delete at its question,
--          each page tab. Animals: Butcher and Ranch, a pen's page, Sort three times, the ?, Rename with Reset, Cancel and Save
--   352.3  Animal Care 9: a lamb born of a ewe with traits: its page lists the ones the game acts on and never Strong
--   353 B12  the Lite look: an on/off row is two radio buttons with their words, and On's circle stands clear of the word Off, read as
--          they are drawn: on a range's card (every screen) and on the car radio's (the small one, with 351.6). It fails on 1.1.9 and 1.2.5
--   351.6  on a screen of up to 900 lines, with Large text: a long item card, a question with three answers, the car radio on the plain
--          face: every button is whole on the screen, over no other one, and does its work. No prompt of ZeD's has three answers: the
--          question that has them in a save is the pause screen's Options at Back with a change not applied. Its Apply is only seen to
--          be asked for here (a stand-in takes the call): really applying sets the screen mode again
-- It reads the screen's size and does what fits: what does not fit, or is about the other size, is a SKIP that says so.
-- The mouse and the Ctrl key are real ones: this script prints "ZEDQA MOUSE ..." and "ZEDQA KEYDOWN ...", and key_post.ps1, started
-- beside it, posts them to this game's window. Without it one check fails and says so, and the parts with a mouse are skipped.
-- zedqa_prelude.lua, zedqa_farm_spot.lua (he starts on its open field) and rt_kit.lua first: fx_gaps_tabs.txt has them in order.
-- Pictures zqa_fx_gaps_tabs_<screen>_<what>.png. Puts back what it changes; the car part leaves him on the drag strip.
if not RT then error("fx_gaps_tabs: rt_kit.lua first") end
local Q = RT.make("fx_gaps_tabs")
Q.maxMs = 1140000
local IR, Det = ZeD.InventoryRenderer, ZeD.Input.Detector
local CW, WW = ZeD_CharacterWindow, ZeD_WorldWindow
local AT, AP, AD, MM, RO = ZeD.AnimalsTab, ZeD.AnimalsAlertPoller, ZeD.AnimalsData, ZeD.MainMenu, ZeD.RadioOps
local p, pn, core = RT.p, RT.pn, getCore()
local SW, SH = core:getScreenWidth(), core:getScreenHeight()
local SMALL = SH <= 900
local NIL = {}
local S = { ok = false, held = {}, grid = {}, crates = {}, undo = {}, mx = 0, my = 0 }
local H = {}
local function say(s) Q.say(s) end
local function check(ok, what, detail) return Q.check(ok, what, detail) end
-- S.ok: the part goes on; S.off: these steps are for a thing that is not here (H.when, H.always)
local function on() return S.ok and not S.off end
-- the part cannot go on without this: a FAIL, and the rest of the part is left
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, tostring(S.name) .. ", set-up: " .. what, detail) end
    return ok and true or false
end
-- (an error in a step ends its part too: what comes after leans on it)
local function run(fn, a)
    if not on() then return end
    local ok, err = pcall(fn, a)
    if not ok then need(false, "a step ran without an error", tostring(err)) end
end
local function step(n, fn) Q.step(n, function() run(fn) end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not on() or cond() end, function(ok) run(fn, ok) end)
end
local function rest(ms)
    step(1, function() S.restAt = getTimestampMs() end)
    waitFor(1, math.floor(ms / 3) + 900, function() return getTimestampMs() - S.restAt >= ms end, function() end)
end
-- the steps from here to H.always() only when cond() holds as they are reached
function H.when(cond) step(1, function() S.off = not cond() end) end
function H.always() Q.step(1, function() S.off = nil end) end
local function near(a, b, by) return math.abs(a - b) <= (by or 1) end
local function n0(v) return string.format("%d", math.floor((v or 0) + 0.5)) end
local function low(s) return string.lower(tostring(s)) end

-- what a part changed, put back in the other order when it ends, however it ends
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then check(false, "put back without an error: " .. name, tostring(err)) end
            return
        end
    end
end
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end

-- ===================================================================== the posted mouse and the held Ctrl
local BTN = { L = 0, R = 1 }
function H.post(what) print("ZEDQA MOUSE " .. what .. string.format(" %d %d", S.mx, S.my)) end
function H.pointer() return "the pointer at " .. n0(getMouseX()) .. "," .. n0(getMouseY()) .. ", posted " .. n0(S.mx) .. "," .. n0(S.my) end
function H.there() return near(getMouseX(), S.mx, 2) and near(getMouseY(), S.my, 2) end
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
    waitFor(1, 400, function() return not isMouseButtonDown(BTN[b]) end, function(ok) need(ok, "the posted button " .. b .. " comes up", H.pointer()) end)
    step(8, function() end)
end
function H.noDouble()   -- (never the second half of a double-click)
    for _, w in ipairs({ RT.cw() or false, RT.ww() or false }) do
        local c = w and w._mainContent
        if c then c._zedLastClick, c._emptyPress = nil, nil end
    end
end
function H.click(what, at, b)
    H.go(what, at)
    step(4, H.noDouble)
    H.down(b or "L")
    H.up(b or "L")
end
-- a click on a window that reads the mouse only ten times a second (the pause screen's)
function H.slow(what, at)
    H.go(what, at)
    rest(300)
    H.down("L")
    rest(300)
    H.up("L")
    rest(300)
end
function H.ctrl(yes)
    if yes then
        step(1, function() S.ctrlHeld = true; print("ZEDQA KEYDOWN 29") end)
        waitFor(1, 300, function() return isCtrlKeyDown() end, function(ok)
            if ok then return end
            say("NOTE the posted Ctrl did not stay down: isCtrlKeyDown is stood in for")
            S.ctrlWas = isCtrlKeyDown
            isCtrlKeyDown = function() return true end
        end)
    else
        step(2, function() H.ctrlUp() end)
        step(12, function() end)
    end
end
function H.ctrlUp()
    if S.ctrlWas then isCtrlKeyDown, S.ctrlWas = S.ctrlWas, nil end
    if S.ctrlHeld then S.ctrlHeld = nil; print("ZEDQA KEYUP 29") end
end

-- ===================================================================== places on the screen
function H.mid(c, z) return c:getAbsoluteX() + z.x + math.floor(z.w / 2), c:getAbsoluteY() + z.y + math.floor(z.h / 2) end
function H.midAbs(r) return r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2) end
function H.drawer(k) local w = (k == "c") and RT.cw() or RT.ww(); return w and w._drawerPanel end
-- the middle of a box a drawer drew (getZ gives it, in the drawer's own px), for H.go
function H.at(k, getZ)
    return function()
        local z, d = getZ(), H.drawer(k)
        if not (z and d) then return nil, nil, "it is not drawn" end
        return H.mid(d, z)
    end
end
function H.box(name, c, z) return { n = name, x = (c and c:getAbsoluteX() or 0) + z.x, y = (c and c:getAbsoluteY() or 0) + z.y, w = z.w, h = z.h } end
function H.rect(r) return n0(r.x) .. "," .. n0(r.y) .. " " .. n0(r.w) .. "x" .. n0(r.h) end
-- every box whole on the screen, inside the thing that holds it (screen px, may be nil), and over no other one
function H.whole(list, inside)
    local bad, words = {}, {}
    for i, r in ipairs(list) do
        words[i] = r.n .. " " .. H.rect(r)
        if r.w < 2 or r.h < 2 then bad[#bad + 1] = r.n .. " has no size, " .. H.rect(r) end
        if r.x < 0 or r.y < 0 or r.x + r.w > SW or r.y + r.h > SH then bad[#bad + 1] = r.n .. " is off the screen, " .. H.rect(r) end
        if inside and (r.x < inside.x - 1 or r.y < inside.y - 1 or r.x + r.w > inside.x + inside.w + 1 or r.y + r.h > inside.y + inside.h + 1) then
            bad[#bad + 1] = r.n .. " is not inside " .. H.rect(inside) .. ", " .. H.rect(r)
        end
        for j = 1, i - 1 do
            local o = list[j]
            if r.x + 1 < o.x + o.w and o.x + 1 < r.x + r.w and r.y + 1 < o.y + o.h and o.y + 1 < r.y + r.h then bad[#bad + 1] = r.n .. " lies over " .. o.n end
        end
    end
    return #list > 0 and #bad == 0, (#bad > 0) and table.concat(bad, "; ") or (#list .. " on " .. SW .. "x" .. SH .. ": " .. table.concat(words, ", "))
end
function H.size() return SW .. "x" .. SH end
function H.shot(name)
    step(30, function() core:TakeFullScreenshot("zqa_fx_gaps_tabs_" .. H.size() .. "_" .. name .. ".png") end)
    step(45, function() end)
end
function H.menu() local v = getPlayerContextMenu(pn); return v and v._zedMenu or nil end
function H.menuUp() local m = H.menu(); return m ~= nil and m._ctx ~= nil and m._ctx.open == true end
function H.menuAway() if H.menuUp() then H.menu():close() end end

-- ===================================================================== things, crates, lists
function H.put(inv, ft, name)
    local it = inv:AddItem(ft)
    if not it then return nil end
    if name then it:setName(name); it:setCustomName(true) end
    RT.given[#RT.given + 1] = it
    return it
end
function H.asList(inv)
    local md = p:getModData()
    md.ZeD_GridViews = md.ZeD_GridViews or {}
    local key = IR.containerKey(inv, p)
    if not key then return end
    if S.grid[key] == nil then S.grid[key] = (md.ZeD_GridViews[key] == nil) and NIL or md.ZeD_GridViews[key] end
    IR.setGridKey(key, false, p)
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
function H.cratesAway()
    for _, k in ipairs(S.crates) do
        local sq = k.o and k.o:getSquare()
        if sq then sq:transmitRemoveItemFromSquare(k.o); sq:RemoveTileObject(k.o) end
        k.o = nil
    end
end
function H.reread() local cw, ww = RT.cw(), RT.ww(); if cw then cw._containerTimer = 30 end; if ww then ww._containerTimer = 30 end end
function H.cnt(k) local w = (k == "c") and RT.cw() or RT.ww(); return w and w._mainContent end
function H.index(w, inv) for i, c in ipairs(w and w._containers or {}) do if c.inventory == inv then return i end end return nil end
function H.zone(c, id) for _, z in ipairs(c and c._hitZones or {}) do if z.id == id then return z end end return nil end
-- a place on a row's own part, only where a press would land on it
function H.rowAt(c, it)
    local z = c and it and H.zone(c, it)
    if not z then return nil, nil, "its row is not on screen" end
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
function H.clickRow(k, it, what)
    H.bring(k, it, what)
    H.click(what, function() return H.rowAt(H.cnt(k), it()) end)
end
function H.clear(w)
    local c = w and w._mainContent
    if not c then return end
    for _, cs in ipairs(c._colStates or {}) do cs.selectedItems, cs.lastClickedItem = {}, nil end
    c._selectedItems, c._lastClickedItem, c._padMarks, c._deferredSelect = {}, nil, nil, nil
    if w._updateDrawer then w._updateDrawer(c) end
end
function H.idle()
    local q = ISTimedActionQueue.getTimedActionQueue(p)
    return not q or not q.queue or #q.queue == 0
end
-- a thing taken from wherever it is and put into inv
function H.putIn(it, inv)
    ISTimedActionQueue.clear(p)
    local wi = it:getWorldItem()
    local sq = wi and wi:getSquare()
    if sq then sq:transmitRemoveItemFromSquare(wi) end
    if wi then it:setWorldItem(nil) end
    local c = it:getContainer()
    if c then c:Remove(it) end
    inv:AddItem(it)
    H.reread()
end

-- ===================================================================== a part of the test, from a clean start
function H.tidy()
    for b in pairs(BTN) do if S.held[b] then S.held[b] = nil; H.post("UP " .. b) end end
    H.ctrlUp()
    H.menuAway()
    H.backAll()
    if S.sizeWas then RT.pairShut(); ZeD.applyTheme(nil, nil, S.sizeWas); S.sizeWas = nil end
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
    ZEDQA_LAYOUT_DEFAULT(nil)
    H.reread()
end
-- small: the part is about the small screen; mouseless: it needs no mouse
function H.part(name, small, mouseless)
    Q.step(3, function()
        S.off = nil
        H.tidy()
        S.ok, S.name = not S.dead, name
        if S.ok and small and not SMALL then
            S.ok = false
            Q.skip(name, "this screen is " .. H.size() .. ", the point is about 1280x800: the windowed run has it")
        elseif S.ok and not (S.mouse or mouseless) then
            S.ok = false
            Q.skip(name, "no posted mouse: key_post.ps1 does not run beside this game")
        end
        if S.ok then say("part: " .. name) end
    end)
    Q.step(60, function() end)
end
-- Large text, set with the windows shut, as ZeD setup's row does it
function H.large()
    step(5, function()
        if ZeD.currentSize ~= "large" then
            S.sizeWas = ZeD.currentSize
            RT.pairShut()
            ZeD.applyTheme(nil, nil, "large")
        end
    end)
    step(40, function() RT.pairOpen() end)
    rest(1200)
    step(1, function()
        if need(ZeD.currentSize == "large", "the text is Large", tostring(ZeD.currentSize)) then say("Large text, scale " .. tostring(ZeD.T.scale) .. ", it was " .. tostring(S.sizeWas or "Large already")) end
    end)
end

-- ===================================================================== set-up
Q.step(5, function()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    S.pairWas = RT.isOpen()
    RT.pairOpen()
    S.inst = p:isTimedActionInstantCheat()
    S.backWas, S.handP, S.handS = p:getClothingItem_Back(), p:getPrimaryHandItem(), p:getSecondaryHandItem()
    local md = p:getModData().ZeD_Gamepad
    S.lockWas = md and md.inputModeLock or nil
    S.name = "the test"
    S.ok = true
end)
waitFor(40, 900, function()
    local cw, ww = RT.cw(), RT.ww()
    return cw ~= nil and ww ~= nil and cw._mainContent ~= nil and ww._mainContent ~= nil and #(cw._containers or {}) > 0 and #(ww._containers or {}) > 0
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
    local free = {}
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if q and q:isFree(false) then free[#free + 1] = q end
    end
    if not need(#free >= 6, "six free squares beside him (zedqa_farm_spot.lua goes before this script)", #free .. " free at " .. x .. "," .. y) then S.dead = true; return end
    for i = 1, 4 do H.crateOn(free[i]) end
    for i = 1, 4 do if not need(S.crates[i].inv ~= nil, "four crates that hold things", "crate " .. i) then S.dead = true end end
    H.reread()
    say("screen " .. H.size() .. ", text " .. tostring(ZeD.currentSize) .. ", scale " .. tostring(ZeD.T.scale) .. ", he stands at " .. x .. "," .. y)
end)
-- is the posted mouse there at all? (ten seconds: key_post.ps1 looks for the game's window every few of them)
step(20, function()
    S.mx, S.my = math.floor(SW / 2), math.floor(SH / 3)
    H.post("MOVE")
end)
Q.waitFor(1, 900, function() return S.dead or H.there() end, function(ok)
    S.mouse = ok and not S.dead
    if not S.dead then
        check(S.mouse, "the posted mouse reaches this game (key_post.ps1 is not beside the game: start it with pwsh -File key_post.ps1 -Minutes 30)", H.pointer())
    end
end)

-- ===================================================================== 351.4: the arrows between lists side by side
-- every ordered pair of lists once; the list a move goes to is reached by its button on another strip each time
local TOUR = { [3] = { 1, 2, 3, 1, 3, 2, 1 }, [4] = { 1, 2, 1, 3, 1, 4, 2, 3, 2, 4, 3, 4, 1 } }
local WINDOW = { w = "the World window", c = "the Character window" }
local BAGS = { "Base.Bag_Schoolbag", "Base.Bag_DuffelBag", "Base.Bag_Satchel" }
local L = {}
function L.cols(k) return H.cnt(k) and H.cnt(k)._colStates or {} end
function L.whereIs(k, it)
    local c = it:getContainer()
    for i, cs in ipairs(L.cols(k)) do if cs.inventory == c then return "list " .. i end end
    return c and ("a container of kind " .. tostring(c:getType())) or "no container"
end
-- the strips between the lists, left to right, each with its buttons by the list they send to
function L.strips(k)
    local cs, out, stray = L.cols(k), {}, 0
    for s = 1, #cs - 1 do out[s] = { l = cs[s].renderX + cs[s].renderW, r = cs[s + 1].renderX, to = {} } end
    for _, z in ipairs(H.cnt(k)._hitZones or {}) do
        local i = type(z.id) == "string" and tonumber(string.match(z.id, "^xfer:(%d+)$") or "")
        if i then
            local mine = nil
            for _, st in ipairs(out) do if z.x + z.w / 2 >= st.l and z.x + z.w / 2 <= st.r then mine = st end end
            if mine then mine.to[i] = z else stray = stray + 1 end
        end
    end
    return out, stray
end
function L.arrowAt(k, to, strip)
    local st = L.strips(k)[strip]
    local z = st and st.to[to]
    if not z then return nil, nil, "strip " .. strip .. " has no button for list " .. to end
    return H.mid(H.cnt(k), z)
end
-- a kind of thing none of these containers holds, so it is never one row with another thing
function L.freshKind(invs, not1)
    for _, ft in ipairs({ "Base.Whisk", "Base.TinOpener", "Base.Fork", "Base.Spoon", "Base.Screwdriver", "Base.Hammer", "Base.Saw" }) do
        local had = ft == not1
        for _, inv in ipairs(invs) do if inv:getItemCount(ft) > 0 then had = true end end
        if not had then return ft end
    end
    return nil
end
function L.others()   -- the things that stay: is each still where it was put?
    for i, s in ipairs(S.stay) do if s.it:getContainer() ~= s.inv then return false, s.it:getName() .. " left its list" end end
    return true, #S.stay .. " others stayed"
end
function L.open(k, n)
    step(1, function()
        S.invs, S.stay, S.it = {}, {}, nil
        if k == "w" then
            for i = 1, n do S.invs[i] = S.crates[i].inv end
        else
            S.invs[1] = p:getInventory()
            for i = 1, n - 1 do
                local b = RT.give(BAGS[i])
                if not need(b ~= nil, "a bag", BAGS[i]) then return end
                if i == 1 then p:setClothingItem_Back(b) elseif i == 2 then p:setPrimaryHandItem(b) else p:setSecondaryHandItem(b) end
                S.invs[i + 1] = b:getItemContainer()
                H.asList(S.invs[i + 1])
            end
        end
        local kind = L.freshKind(S.invs)
        if not need(kind ~= nil, "a kind of thing none of the containers holds") then return end
        for i, inv in ipairs(S.invs) do
            local it = H.put(inv, kind, "QA stays " .. i)
            if not need(it ~= nil, "a thing in each container", kind) then return end
            S.stay[i] = { it = it, inv = inv }
        end
        H.reread()
    end)
    if k == "w" then
        waitFor(3, 600, function() return H.index(RT.ww(), S.invs[1]) ~= nil end, function(ok)
            if need(ok, "the first crate is in reach", #(RT.ww()._containers or {}) .. " containers") then WW.selectContainer(S.invs[1], 60, pn) end
        end)
        waitFor(3, 600, function() return H.cnt("w")._inventory == S.invs[1] and #(RT.ww()._mcSelected or {}) == 0 end, function(ok)
            need(ok, "the World window shows the first crate alone")
        end)
    end
    for i = 2, n do
        waitFor(5, 400, function() H.reread(); return H.index((k == "c") and RT.cw() or RT.ww(), S.invs[i]) ~= nil end, function(ok)
            if not need(ok, "container " .. i .. " is on the window's strip") then return end
            if k == "c" then CW.toggleColumn(S.invs[i], pn) else WW.toggleColumn(S.invs[i], pn) end
        end)
        step(20, function() end)
    end
    waitFor(40, 400, function() return #L.cols(k) == n end, function(ok)
        if ok then return end
        local got = #L.cols(k)
        local w = (k == "c") and RT.cw() or RT.ww()
        local words = got .. " fit, the window is " .. n0(w:getWidth()) .. " wide at " .. n0(w:getX()) .. " on " .. H.size()
        if n == 3 and SW >= 1920 then need(false, "three lists stand side by side on a screen this wide", words); return end
        S.ok = false
        Q.skip(S.name, "this many lists do not stand side by side here: " .. words)
    end)
    step(40, function()   -- (as many a moment later: a list that finds no room steps aside on the next frames)
        if #L.cols(k) ~= n then S.ok = false; Q.skip(S.name, "the lists did not stay side by side: " .. #L.cols(k) .. " left on " .. H.size()); return end
        local kind = L.freshKind(S.invs, S.stay[1].it:getFullType())
        if not need(kind ~= nil, "a second kind of thing none of the containers holds") then return end
        S.it = H.put(L.cols(k)[1].inventory, kind, "QA goes round")
        need(S.it ~= nil, "a thing to send round", kind)
        H.reread()
    end)
end
function L.look(k, n)
    step(20, function()
        local strips, stray = L.strips(k)
        local c, from = H.cnt(k), H.cnt(k)._activeCol or n
        local bad, words = {}, {}
        if stray > 0 then bad[#bad + 1] = stray .. " buttons stand on no strip" end
        for s, st in ipairs(strips) do
            words[s] = "strip " .. s .. " " .. n0(st.r - st.l) .. " wide"
            local last = nil
            for i = 1, n do
                local z = st.to[i]
                if i == from then
                    if z then bad[#bad + 1] = "strip " .. s .. " has a button to the list the thing is in" end
                elseif not z then bad[#bad + 1] = "strip " .. s .. " has no button to list " .. i
                else
                    local lft, rgt = z.x - st.l, st.r - (z.x + z.w)
                    if lft < 2 or rgt < 2 then bad[#bad + 1] = "strip " .. s .. ", button " .. i .. ": " .. n0(lft) .. " and " .. n0(rgt) .. " px beside it" end
                    if z.y < 0 or z.y + z.h > c:getHeight() then bad[#bad + 1] = "strip " .. s .. ", button " .. i .. " runs out of the list" end
                    if last and z.y < last then bad[#bad + 1] = "strip " .. s .. ", button " .. i .. " lies over the one above it" end
                    last = z.y + z.h
                    if i == 1 or not words.gap then words.gap = "a button " .. n0(z.w) .. "x" .. n0(z.h) .. ", " .. n0(lft) .. " and " .. n0(rgt) .. " px beside it" end
                end
            end
        end
        check(#bad == 0, "351.4 " .. n .. " lists in " .. WINDOW[k] .. ": each strip has a button to every other list, whole and clear of the strip's lines",
            table.concat(words, ", ") .. ", " .. tostring(words.gap) .. ((#bad > 0) and ("; " .. table.concat(bad, "; ")) or ""))
    end)
    H.shot("arrows_" .. ((k == "w") and "world" or "character") .. "_" .. n)
end
function L.move(k, n, way, from, to, strip)
    local what = "351.4 " .. WINDOW[k] .. ", " .. n .. " lists, by a " .. way .. " on strip " .. strip .. ": from list " .. from .. " to list " .. to
    step(1, function()
        H.clear((k == "c") and RT.cw() or RT.ww())
        if #L.cols(k) ~= n then need(false, "the lists still stand side by side", #L.cols(k) .. " of " .. n) end
    end)
    if way == "click" then
        H.ctrl(true)
        H.clickRow(k, function() return S.it end, "its row, with Ctrl")
        H.ctrl(false)
        H.click("the arrow to list " .. to, function() return L.arrowAt(k, to, strip) end)
    else
        H.bring(k, function() return S.it end, "its row")
        H.go("its row", function() return H.rowAt(H.cnt(k), S.it) end)
        step(4, H.noDouble)
        H.down("L")
        H.go("the row dragged", function() return S.mx, S.my + ZeD.T.px(30) end)
        H.go("the row dragged onto the arrow to list " .. to, function() return L.arrowAt(k, to, strip) end)
        step(4, function() need(H.cnt(k)._drag:isActive(), "the row is being dragged") end)
        H.up("L")
    end
    waitFor(1, 240, function() return #L.cols(k) == n and S.it:getContainer() == L.cols(k)[to].inventory and H.idle() end, function(ok)
        if #L.cols(k) ~= n then need(false, "the lists still stand side by side", #L.cols(k) .. " of " .. n); return end
        local stayed, words = L.others()
        local where = L.whereIs(k, S.it)
        check(ok and stayed, what, "it is in " .. where .. ", " .. words)
        for _, s in ipairs(S.stay) do if s.it:getContainer() ~= s.inv then H.putIn(s.it, s.inv) end end
        if S.it:getContainer() ~= L.cols(k)[to].inventory then H.putIn(S.it, L.cols(k)[to].inventory) end
    end)
end
for _, k in ipairs({ "w", "c" }) do
    for n = 3, 4 do
        H.part("351.4 " .. n .. " containers side by side in " .. WINDOW[k])
        L.open(k, n)
        L.look(k, n)
        for _, way in ipairs({ "click", "drag" }) do
            local t, used = TOUR[n], {}
            for j = 1, #t - 1 do
                used[t[j + 1]] = (used[t[j + 1]] or 0) + 1
                L.move(k, n, way, t[j], t[j + 1], used[t[j + 1]])
            end
        end
    end
end

-- ===================================================================== 351.3: the Journal
local J = {}
function J.log() local md = p:getModData(); return md.ZeD_Journal and md.ZeD_Journal.entries or {} end
function J.fresh() local w = RT.cw(); if w then w._journalCache, w._journalGroupCache = nil, nil end end
function J.words() local t = {}; for i, e in ipairs(J.log()) do t[i] = tostring(e.text) end; return table.concat(t, " | ") end
function J.head() for _, z in ipairs(RT.cw()._journalGroupZones or {}) do if z.id == J.key then return z end end return nil end
function J.cross(idx) for _, z in ipairs(RT.cw()._journalDeleteZones or {}) do if z.entryIdx == idx then return z end end return nil end
-- a box of the log scrolled whole into the log's view, and still there three frames on
function J.bring(getZ, what)
    step(1, function() S.tries, S.still = 0, 0 end)
    waitFor(3, 900, function()
        local w = RT.cw()
        local z, v = getZ(), w._journalView
        if z and v and z.y >= v.y and z.y + z.h <= v.y + v.h then S.still = S.still + 1; return S.still >= 3 end
        S.still, S.tries = 0, S.tries + 1
        if S.tries % 10 == 0 then w._journalScroll:setScrollPos(((S.tries / 10) % 21) / 20) end
        return false
    end, function(ok) need(ok, what .. " is in the log's view", #(RT.cw()._journalGroupZones or {}) .. " months, " .. #(RT.cw()._journalDeleteZones or {}) .. " crosses drawn") end)
end
function J.press(getZ, what) J.bring(getZ, what); H.click(what, H.at("c", getZ)) end
H.part("351.3 the Journal")
step(1, function()
    local w, md, gt = RT.cw(), p:getModData(), getGameTime()
    J.had = md.ZeD_Journal ~= nil
    md.ZeD_Journal = md.ZeD_Journal or { entries = {} }
    md.ZeD_Journal.entries = md.ZeD_Journal.entries or {}
    local es = md.ZeD_Journal.entries
    J.old = {}
    for i, e in ipairs(es) do J.old[i] = e end
    J.page, J.folds = w._journalSubTab or 1, w._journalGroupCollapsed
    H.later("journal", function()
        local cw = RT.cw()
        for i = #es, 1, -1 do table.remove(es, i) end
        for i, e in ipairs(J.old) do es[i] = e end
        if not J.had then md.ZeD_Journal = nil end
        if cw then
            cw._journalAsk, cw._journalAskRects = nil, nil
            ZeD.JournalTab.setPage(cw, J.page)
            cw._journalGroupCollapsed = J.folds or {}
        end
        J.fresh()
    end)
    for i = #es, 1, -1 do table.remove(es, i) end
    w._journalGroupCollapsed = {}
    for _, t in ipairs({ "QA line three", "QA line two", "QA line one" }) do ZeD.JournalReaders.addLogEntry(w, t, nil, nil) end
    local m, y = gt:getMonth(), gt:getYear()
    es[#es + 1] = { month = (m + 11) % 12, year = (m == 0) and (y - 1) or y, day = 3, hour = 9, minute = 5, survivalDay = 1, text = "QA last month" }
    J.fresh()
    RT.charTab("journal")
    ZeD.JournalTab.setPage(w, 1)
end)
waitFor(20, 400, function() local w = RT.cw(); return w._activeTab == "journal" and w._drawerOpen ~= false and #(w._journalTabZones or {}) > 0 and #(w._journalGroupZones or {}) == 2 end, function(ok)
    need(ok, "the Journal is open on the log with two months", "tab " .. tostring(RT.cw()._activeTab) .. ", " .. #(RT.cw()._journalGroupZones or {}) .. " months, the log: " .. J.words())
end)
step(1, function() J.key = RT.cw()._journalGroupZones[1].id end)
J.press(J.head, "the first month's head")
step(10, function()
    check(RT.cw()._journalGroupCollapsed[J.key] == true and J.cross(1) == nil, "351.3 Journal: a click on a month's head folds it, its lines are gone", "month " .. tostring(J.key) .. ", " .. #(RT.cw()._journalDeleteZones or {}) .. " crosses drawn")
end)
J.press(J.head, "the folded month's head")
J.bring(function() return J.cross(1) end, "the open month's first line")
step(1, function()
    check(not RT.cw()._journalGroupCollapsed[J.key], "351.3 Journal: a click opens the month again, its first line has its cross", #(RT.cw()._journalDeleteZones or {}) .. " crosses drawn")
end)
H.shot("journal_month")
J.press(function() return J.cross(1) end, "Delete on the first line")
waitFor(2, 200, function() local w = RT.cw(); return w._journalAsk ~= nil and w._journalAskRects ~= nil end, function(ok)
    local w, r = RT.cw(), RT.cw()._journalAskRects
    if not check(ok and w._journalAsk.entry == J.log()[1], "351.3 Journal: Delete on a month's first line asks, about that line", tostring(w._journalAsk and w._journalAsk.entry and w._journalAsk.entry.text)) then S.ok = false; return end
    local d = H.drawer("c")
    local good, words = H.whole({ H.box("Cancel", d, r.cancel), H.box("Delete", d, r.verb) }, H.box("the band", d, r.band))
    check(good, "351.3 Journal: the question's two buttons are whole, inside their band and on the screen", words)
end)
H.shot("journal_question")
H.click("Cancel at the question", H.at("c", function() return RT.cw()._journalAskRects and RT.cw()._journalAskRects.cancel end))
step(10, function() check(RT.cw()._journalAsk == nil and #J.log() == 4 and J.log()[1].text == "QA line one", "351.3 Journal: Cancel keeps the line", J.words()) end)
J.press(function() return J.cross(1) end, "Delete on the first line again")
waitFor(2, 200, function() return RT.cw()._journalAskRects ~= nil end, function(ok) need(ok, "it asks again") end)
H.click("Delete at the question", H.at("c", function() return RT.cw()._journalAskRects and RT.cw()._journalAskRects.verb end))
step(10, function() check(RT.cw()._journalAsk == nil and J.words() == "QA line two | QA line three | QA last month", "351.3 Journal: Delete takes that line and no other", J.words()) end)
-- the page tabs, the second first, so that each click goes somewhere
step(1, function()
    J.tabs = {}
    local d = H.drawer("c")
    for i, z in ipairs(RT.cw()._journalTabZones or {}) do J.tabs[i] = H.box("tab " .. i, d, z) end
    local good, words = H.whole(J.tabs, { x = d:getAbsoluteX(), y = d:getAbsoluteY(), w = d:getWidth(), h = d:getHeight() })
    check(good and #J.tabs >= 4, "351.3 Journal: the page tabs are whole and beside one another", words)
end)
for _, i in ipairs({ 2, 3, 4, 5, 6, 7, 8, 1 }) do
    H.when(function() return (RT.cw()._journalTabZones or {})[i] ~= nil end)
    step(1, function() J.want = RT.cw()._journalTabZones[i].page end)
    H.click("page tab " .. i, H.at("c", function() return RT.cw()._journalTabZones[i] end))
    waitFor(2, 200, function() return RT.cw()._journalSubTab == J.want end, function(ok) check(ok, "351.3 Journal: page tab " .. i .. " opens its page", "page " .. tostring(RT.cw()._journalSubTab) .. " of " .. tostring(J.want)) end)
    step(10, function() end)
    if i == 2 then H.shot("journal_page_2") end
    H.always()
end

-- ===================================================================== 351.3: the Animals tab
local PEN, PEN2 = "QA gaps pen", "QA gaps pen renamed"
local B = { list = {} }
function B.view() return AT.getState(RT.ww()) end
function B.words() local s = B.view(); return "on " .. tostring(RT.ww()._activeTab) .. ", " .. tostring(s.submode) .. ", " .. tostring(s.view) .. ", " .. #(RT.ww()._animalsZoneCardZones or {}) .. " pens and " .. #(RT.ww()._animalsRosterZones or {}) .. " rows drawn" end
function B.animal(kind, dx, dy, name)
    local a = addAnimal(getCell(), math.floor(p:getX()) + dx, math.floor(p:getY()) + dy, 0, kind, AnimalDefinitions.getDef(kind):getBreeds():get(0))
    if not a then return nil end
    a:setCustomName(name)
    a:getBehavior():setBlockMovement(true)
    B.list[#B.list + 1] = a
    return a
end
function B.gone()
    for _, a in ipairs(B.list) do if a:isExistInTheWorld() then a:removeFromWorld(); a:removeFromSquare() end end
    B.list = {}
    AP.refreshCache(pn)
end
function B.tab()
    step(5, function() if not RT.worldTab("animals") then WW.openTab(pn, "animals") end; AP.refreshCache(pn); B.t = getTimestampMs() end)
    waitFor(10, 1200, function()
        if getTimestampMs() - B.t > 1000 then B.t = getTimestampMs(); AP.refreshCache(pn) end
        return RT.ww()._activeTab == "animals" and #(RT.ww()._animalsSubmodeZones or {}) >= 2
    end, function(ok) need(ok, "the Animals tab is open", B.words()) end)
end
function B.sub(id) for _, z in ipairs(RT.ww()._animalsSubmodeZones or {}) do if z.id == id then return z end end return nil end
function B.card()
    local clip = RT.ww()._animalsOvClip
    for _, z in ipairs(RT.ww()._animalsZoneCardZones or {}) do
        local sum = AP.getZoneSummary(z.zoneName, pn)
        if sum and sum.name == PEN and (not clip or (z.y + z.h / 2 > clip.y and z.y + z.h / 2 < clip.y + clip.h)) then return z end
    end
    return nil
end
function B.rows()
    local r, t = {}, {}
    for i, z in ipairs(RT.ww()._animalsRosterZones or {}) do r[i] = z end
    table.sort(r, function(a, b) return a.y < b.y end)
    for i, z in ipairs(r) do t[i] = tostring(z.animal:getCustomName()) end
    return table.concat(t, ", ")
end
-- the rows drawn are the first ones of this order (a low window may show two of the three)
function B.like(order) local s = B.rows(); return #(RT.ww()._animalsRosterZones or {}) >= 2 and string.sub(order .. ", ", 1, #s + 2) == s .. ", " end
-- (his three are in it: an animal of the farm may walk in too)
function B.three(name)
    local n = 0
    for _, a in ipairs(AP.getAnimalsInZone(name, pn) or {}) do
        for _, m in ipairs(B.list) do if a == m then n = n + 1 end end
    end
    return n >= 3 and #(RT.ww()._animalsRosterZones or {}) >= 2
end
-- one of the head's two buttons, only where the page takes a press
function B.head(z)
    local c = RT.ww()._animalsRosterScroll
    if z and c and z.y >= c.top and z.y + z.h <= c.top + c.h then return z end
    return nil
end
function B.sort(want, mode, order)
    H.click("Sort", H.at("w", function() return B.head(RT.ww()._animalsSortZone) end))
    waitFor(10, 300, function() return B.view().view == "zone" and AT.getZoneViewState(RT.ww()).sortMode == mode and (not order or B.like(order)) and B.three(PEN) end, function(ok)
        check(ok, "351.3 Animals: Sort, " .. want, "sorted by " .. tostring(AT.getZoneViewState(RT.ww()).sortMode) .. ": " .. B.rows())
    end)
end
H.part("351.3 the Animals tab")
step(1, function()
    local z = ZEDQA_FARM and ZEDQA_FARM.zone
    local x, y = math.floor(p:getX()), math.floor(p:getY())
    if not z then say("NOTE the farm spot found no open field: a pen of 9 by 9 where he stands"); z = { x - 4, y - 4, x + 4, y + 4 } end
    local s = B.view()
    B.was = { submode = s.submode }
    H.later("animals", function()
        if AT.getState(RT.ww()).view ~= "overview" then AT.navigate(RT.ww(), "overview") end
        AT.switchSubmode(RT.ww(), B.was.submode)
        if B.sortWas then AT.getZoneViewState(RT.ww()).sortMode = B.sortWas; B.sortWas = nil end
        B.gone()
        if B.pen then DesignationZoneAnimal.removeZone(B.pen, true); B.pen = nil end
        AP.refreshCache(pn)
    end)
    DesignationZoneAnimal.new(PEN, z[1], z[2], 0, z[3] + 1, z[4] + 1, true)
    B.pen = DesignationZoneAnimal.getZoneByName(PEN)
    if not need(B.pen ~= nil, "a pen", "the game made none") then return end
    local a, b, c = B.animal("ewe", 3, 3, "QA A ewe"), B.animal("hen", 3, -3, "QA B hen"), B.animal("ewe", -3, 3, "QA C ewe")
    need(a and b and c, "two ewes and a hen in it")
end)
B.tab()
step(5, function()
    AT.navigate(RT.ww(), "overview")
    AT.switchSubmode(RT.ww(), "ranch")
end)
step(20, function()
    local d = H.drawer("w")
    local z1, z2 = B.sub("ranch"), B.sub("butcher")
    if not need(z1 and z2, "Ranch and Butcher are drawn", B.words()) then return end
    local good, words = H.whole({ H.box("Ranch", d, z1), H.box("Butcher", d, z2) })
    check(good, "351.3 Animals: Ranch and Butcher are whole, side by side", words)
end)
for _, id in ipairs({ "butcher", "ranch" }) do
    H.click(id, H.at("w", function() return B.sub(id) end))
    waitFor(2, 200, function() return B.view().submode == id end, function(ok) check(ok, "351.3 Animals: a click on " .. ((id == "ranch") and "Ranch" or "Butcher") .. " opens it", B.words()) end)
    step(15, function() end)
    if id == "butcher" then H.shot("animals_butcher") end
end
waitFor(5, 1500, function()
    if getTimestampMs() - B.t > 1000 then B.t = getTimestampMs(); AP.refreshCache(pn) end
    return B.view().view == "overview" and AP.getZoneSummary(PEN, pn) ~= nil
end, function(ok) need(ok, "the tab knows the pen", B.words()) end)
step(30, function() if not B.card() then say("NOTE the pen's card is not in the list's view (other pens stand over it): its page is opened by the tab's own call") end end)
H.when(function() return B.card() ~= nil end)
H.click("the pen's card", H.at("w", B.card))
H.always()
step(20, function() if B.view().view == "overview" then AT.navigate(RT.ww(), "zone", PEN) end end)
waitFor(5, 1200, function()
    if getTimestampMs() - B.t > 1000 then B.t = getTimestampMs(); AP.refreshCache(pn) end
    return B.view().view == "zone" and B.view().zoneName == PEN and B.three(PEN) and B.head(RT.ww()._animalsSortZone) ~= nil
end, function(ok)
    if not need(ok, "the pen's page lists the three animals, Sort is drawn", B.words() .. ": " .. B.rows()) then return end
    local zs = AT.getZoneViewState(RT.ww())
    B.sortWas = zs.sortMode
    zs.sortMode, zs.scrollY = "name", 0
end)
step(30, function()
    local w, d = RT.ww(), H.drawer("w")
    local t = {}
    -- (a band with no room for its four buttons leaves Rename out by design: the pen's name renames it then. Only where they really do not fit)
    local rename, says, last, picks = w._animalsZoneRenameBtn, "Rename", w._animalsZoneRemoveBtn, w._animalsBulkBtns or {}
    if not rename and last and picks[1] then
        local T, used = ZeD.T, last.w
        for _, b in ipairs(picks) do used = used + b.w end
        local wide = last.x + last.w - picks[1].x + 2 * T.px(8)   -- (the band, from its first pick to Remove with a margin each end)
        used = used + ZeD.Molecules.buttonW(getText("ContextMenu_RenameBag")) + 5 * T.px(4)   -- (its closest: 4 units at each end and between)
        if used > wide - 2 then
            rename, says = w._animalsZoneNameZone, "the pen's name (no room for Rename)"
            say("NOTE the pen's band is " .. n0(wide) .. " wide, with Rename it would take " .. n0(used) .. ": the pen's name stands in for it, as the tab means it")
        end
    end
    for _, z in ipairs({ { "Back", w._animalsBreadcrumbZone }, { says, rename }, { "?", w._animalsZoneHelpZone }, { "Sort", w._animalsSortZone }, { "Remove", w._animalsZoneRemoveBtn } }) do
        if z[2] then t[#t + 1] = H.box(z[1], d, z[2]) end
    end
    local good, words = H.whole(t, { x = d:getAbsoluteX(), y = d:getAbsoluteY(), w = d:getWidth(), h = d:getHeight() })
    check(good and #t == 5, "351.3 Animals: the pen's page has Back, Rename, Remove, the ? and Sort, each whole", words)
    check(B.like("QA A ewe, QA B hen, QA C ewe"), "351.3 Animals: the pen's animals by name", B.rows())
end)
H.shot("animals_pen")
B.sort("by species: the two ewes side by side", "species", "QA A ewe, QA C ewe, QA B hen")
B.sort("by alerts: all three still there", "alerts", nil)
B.sort("by name again", "name", "QA A ewe, QA B hen, QA C ewe")
-- the ?
step(1, function() need(ZeD.Prompt.top() == nil, "no prompt is up before the ?") end)
H.click("the ?", H.at("w", function() return B.head(RT.ww()._animalsZoneHelpZone) end))
waitFor(5, 200, function() local o = ZeD.Prompt.top(); return o ~= nil and o._g ~= nil and #(o._g.buttons or {}) > 0 end, function(ok)
    local o = ZeD.Prompt.top()
    if not check(ok, "351.3 Animals: the ? opens the game's note on zones", o and "it is up" or "nothing came") then S.ok = false; return end
    B.note = o
    H.later("note", function() if B.note and B.note:isReallyVisible() then B.note:close() end; B.note = nil end)
    local t = {}
    for i, b in ipairs(o._g.buttons) do t[i] = H.box(tostring(b.id), o, b) end
    local good, words = H.whole(t, { x = o:getAbsoluteX(), y = o:getAbsoluteY(), w = o:getWidth(), h = o:getHeight() })
    check(good, "351.3 Animals: the note's button is whole, inside the note and on the screen", words)
end)
H.shot("animals_note")
H.click("OK at the note", function() local o = B.note; if not (o and o._g and o._g.buttons[1]) then return nil, nil, "it has no button" end return H.mid(o, o._g.buttons[1]) end)
waitFor(5, 200, function() return ZeD.Prompt.top() == nil end, function(ok) check(ok, "351.3 Animals: its OK puts the note away", tostring(ZeD.Prompt.top() ~= nil and "it is still up" or "gone")) end)
step(5, function() H.back("note") end)
-- Rename: Reset, Cancel, then a new name and Save
function B.rename(what)
    H.click(what, H.at("w", function() return RT.ww()._animalsZoneRenameBtn or RT.ww()._animalsZoneNameZone end))
    waitFor(3, 200, function() local w = RT.ww(); return w._animalsRenaming == true and w._animalsRenameEntry ~= nil and w._animalsRenameEntry:isVisible() and w._animalsRenameSaveBtn ~= nil end, function(ok)
        need(ok, "Rename opens the name's box with its buttons", "renaming " .. tostring(RT.ww()._animalsRenaming))
    end)
    step(10, function() end)
end
function B.box() return RT.ww()._animalsRenameEntry end
B.rename("Rename")
step(1, function()
    local w, d = RT.ww(), H.drawer("w")
    local good, words = H.whole({ H.box("Reset", d, w._animalsRenameResetBtn), H.box("Cancel", d, w._animalsRenameCancelBtn), H.box("Save", d, w._animalsRenameSaveBtn),
        { n = "the box", x = B.box():getAbsoluteX(), y = B.box():getAbsoluteY(), w = B.box():getWidth(), h = B.box():getHeight() } }, { x = d:getAbsoluteX(), y = d:getAbsoluteY(), w = d:getWidth(), h = d:getHeight() })
    check(good and B.box():getText() == PEN, "351.3 Animals: Rename shows the pen's name in a box, with Reset, Cancel and Save, each whole", "\"" .. tostring(B.box():getText()) .. "\", " .. words)
end)
H.shot("animals_rename")
H.click("Reset", H.at("w", function() return RT.ww()._animalsRenameResetBtn end))
step(5, function() check(B.box():getText() ~= PEN and #B.box():getText() > 0 and RT.ww()._animalsRenaming == true, "351.3 Animals: Reset offers the game's kind of name in the box", "\"" .. tostring(B.box():getText()) .. "\"") end)
H.click("Cancel", H.at("w", function() return RT.ww()._animalsRenameCancelBtn end))
step(5, function() check(not RT.ww()._animalsRenaming and B.pen:getName() == PEN, "351.3 Animals: Cancel keeps the pen's name", tostring(B.pen:getName())) end)
step(10, function() end)
B.rename("Rename again")
step(1, function() B.box():setText(PEN2) end)
H.click("Save", H.at("w", function() return RT.ww()._animalsRenameSaveBtn end))
step(1, function() B.t = getTimestampMs() end)
waitFor(10, 400, function()
    if getTimestampMs() - B.t > 1000 then B.t = getTimestampMs(); AP.refreshCache(pn) end
    local sum = AP.getZoneSummary(PEN2, pn)
    return B.pen:getName() == PEN2 and sum ~= nil and sum.name == PEN2 and B.three(PEN2)
end, function(ok)
    check(ok and not RT.ww()._animalsRenaming and B.view().view == "zone", "351.3 Animals: Save gives the pen the new name, its page stays with its three animals",
        "the game has it as \"" .. tostring(B.pen:getName()) .. "\", " .. B.words())
end)
H.shot("animals_renamed")
H.click("Back", H.at("w", function() return RT.ww()._animalsBreadcrumbZone end))
waitFor(3, 200, function() return B.view().view == "overview" end, function(ok) check(ok, "351.3 Animals: Back goes to the list of pens", B.words()) end)

-- ===================================================================== 352.3: an animal born with traits
-- the names as the game's AnimalGenomeDefinitions.lua writes them, and which of them its animals' own code reads (42.23)
local WORKS = { "fertile", "sterile", "noeggs", "nomilk", "nowool", "dieatbirth", "poorfertility", "poormilk", "poorwool", "smalleggs", "dwarf", "poorlife",
    "skinny", "gluttonous", "highthirst", "highstress", "fidget", "craven" }
local IDLE = { "bully", "weak", "bony", "growslow", "slowwalking", "brave", "idiot", "feeble", "blind", "strong" }
local GIVEN = { "strong", "gluttonous", "blind", "craven", "weak", "poorLife", "bony", "skinny", "idiot", "fidget", "feeble", "poorWool", "brave", "highStress", "bully", "poorFertility",
    "growSlow", "highThirst", "slowWalking", "fertile" }
local G = {}
for _, k in ipairs(WORKS) do G[k] = "works" end
for _, k in ipairs(IDLE) do G[k] = "idle" end
local T3 = {}
function T3.genes(a)   -- both halves of each gene carry the same name: the game's rule for a trait that shows
    local list = a:getFullGenomeList()
    for i = 0, list:size() - 1 do
        local name = GIVEN[(i % #GIVEN) + 1]
        list:get(i):getAllele1():setGeneticDisorder(name)
        list:get(i):getAllele2():setGeneticDisorder(name)
    end
    AnimalGene.checkGeneticDisorder(a)
    return list:size()
end
function T3.carried(a)
    local l, t, has = a:getGeneticDisorder(), {}, {}
    for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)); has[low(l:get(i))] = true end
    return has, table.concat(t, ", ")
end
function T3.count(has, kind) local n = 0; for k in pairs(has) do if G[k] == kind then n = n + 1 end end return n end
function T3.said(word) for _, st in ipairs(T3.stops) do if st.words[low(word)] then return true end end return false end
H.part("352.3 an animal born with traits", false, true)
step(1, function()
    T3.perk = p:getPerkLevel(Perks.Husbandry)
    B.was = { submode = B.view().submode }
    H.later("traits", function()
        if T3.dp then T3.dp.drawText = T3.own; T3.dp = nil end
        if T3.tape ~= nil and ZeD.DrawTape then ZeD.DrawTape.off = T3.tape or nil; T3.tape = nil end
        AT.navigate(RT.ww(), "overview")
        AT.switchSubmode(RT.ww(), B.was.submode)
        p:setPerkLevelDebug(Perks.Husbandry, T3.perk)
        B.gone()
    end)
    p:setPerkLevelDebug(Perks.Husbandry, 9)
    T3.mother = B.animal("ewe", 3, 3, "QA mother")
    if not need(T3.mother ~= nil, "a ewe") then return end
    T3.n = T3.genes(T3.mother)
    T3.born = true
    local ok, got = pcall(function() return T3.mother:addBaby() end)
    T3.lamb = ok and got or nil
    if not T3.lamb then
        say("NOTE no lamb came of the game's own birth (" .. tostring(got) .. "): one put down with the genes set stands in for it")
        T3.born = false
        T3.lamb = B.animal("lamb", -3, 3, "QA lamb") or B.animal("ewe", -3, 3, "QA lamb")
        if not need(T3.lamb ~= nil, "a young animal") then return end
        T3.genes(T3.lamb)
    else
        B.list[#B.list + 1] = T3.lamb
        T3.lamb:setCustomName("QA lamb")
        T3.lamb:getBehavior():setBlockMovement(true)
    end
    local has, words = T3.carried(T3.lamb)
    if not has.strong or T3.count(has, "works") < 2 then
        say("NOTE the lamb came with these alone: " .. words .. ". The genes are set on it by hand")
        T3.born = false
        T3.genes(T3.lamb)
    end
    has, words = T3.carried(T3.lamb)
    T3.has = has
    say((T3.born and "a lamb born of the ewe" or "a lamb with its genes set") .. ", " .. T3.n .. " genes, carries: " .. words)
    need(has.strong and T3.count(has, "works") >= 2 and T3.count(has, "idle") >= 2, "the lamb carries Strong, others the game does nothing with, and some it acts on", words)
end)
step(20, function()
    need(p:getPerkLevel(Perks.Husbandry) == 9, "Animal Care is at 9", tostring(p:getPerkLevel(Perks.Husbandry)))
end)
B.tab()
step(5, function()
    if ZeD.DrawTape then T3.tape, ZeD.DrawTape.off = ZeD.DrawTape.off or false, true end   -- (QA's switch: every word drawn for real, none played back)
    AT.showAnimal(RT.ww(), T3.lamb)
end)
waitFor(20, 400, function() local s = B.view(); return s.view == "animal" and s.animalRef == T3.lamb and RT.ww()._animalsDetailScroll ~= nil end, function(ok)
    if not need(ok, "the lamb's page is open", B.words()) then return end
    local dp = H.drawer("w")
    local base = dp.drawText
    T3.dp, T3.own, T3.stops, T3.at, T3.view = dp, rawget(dp, "drawText"), {}, 1, RT.ww()._animalsDetailScroll
    for i = 1, 8 do T3.stops[i] = { words = {}, n = 0 } end
    -- (the page draws all its words at every scroll and cuts them off at its edge: only those inside its view count, so a word that
    -- never comes into view is no pass, and the picture is taken where the most of them show)
    dp.drawText = function(self, s, x, y, ...)
        local v = T3.view
        if v and y and y >= v.top and y < v.top + v.h then T3.stops[T3.at].words[low(s)] = true end
        return base(self, s, x, y, ...)
    end
end)
for i = 1, 8 do   -- the page gone through from its top to its foot
    step(1, function()
        local sc = RT.ww()._animalsDetailScroll
        T3.at, T3.view = i, sc or T3.view
        RT.ww()._animalsDetailState.scrollY = math.floor((sc and sc.maxScroll or 0) * (i - 1) / 7)
        T3.stops[i].y = RT.ww()._animalsDetailState.scrollY
    end)
    rest(350)
end
step(1, function()
    local shown, words, bad, undrawn = {}, {}, {}, {}
    for _, d in ipairs(AD.getVisibleDisorders(T3.lamb, p)) do
        shown[low(d.key)] = true
        words[#words + 1] = tostring(d.label)
        if G[low(d.key)] ~= "works" then bad[#bad + 1] = tostring(d.label) end
        if not T3.said(d.label) then undrawn[#undrawn + 1] = tostring(d.label) end
        for _, st in ipairs(T3.stops) do if st.words[low(d.label)] then st.n = st.n + 1 end end
    end
    local missing = {}
    for k in pairs(T3.has) do
        if G[k] == "works" and not shown[k] then
            -- (A10 of qa_read.md: the egg, milk and wool traits are left out for an animal that has none, and a lamb gives no wool yet. fx_read.lua has that point)
            if string.find(k, "egg", 1, true) or string.find(k, "milk", 1, true) or string.find(k, "wool", 1, true) then say("NOTE it carries " .. k .. ", which its page leaves out")
            else missing[#missing + 1] = k end
        end
    end
    local list = table.concat(words, ", ")
    check(#words > 0 and #bad == 0, "352.3 the lamb's page lists only traits the game acts on", "listed: " .. list .. ((#bad > 0) and ("; the game does nothing with: " .. table.concat(bad, ", ")) or ""))
    check(#missing == 0, "352.3 each trait it carries that the game acts on is listed", (#missing > 0) and ("not listed: " .. table.concat(missing, ", ")) or (T3.count(T3.has, "works") .. " carried, " .. #words .. " listed"))
    check(#undrawn == 0, "352.3 those words come into view on the page", (#undrawn > 0) and ("never in view: " .. table.concat(undrawn, ", ")) or list)
    local strong = getTextOrNull("UI_ZeD_Animals_Dis_Strong_Label") or "Strong"
    check(not T3.said("Strong") and not T3.said(strong), "352.3 the word Strong is not on the lamb's page, though it carries the trait", "looked for \"" .. strong .. "\"")
    local best = 1
    for i, st in ipairs(T3.stops) do if st.n > T3.stops[best].n then best = i end end
    RT.ww()._animalsDetailState.scrollY = T3.stops[best].y or 0
end)
H.shot("lamb_traits")

-- ===================================================================== 353 B12: Off and On in the Lite look
-- (Lite is only stood in for while a card is read; nothing is written to the player's settings)
local LITE = {}
function LITE.on()
    local D = ZeD.DrawTape
    LITE.was = { lite = ZeD.Settings.lite, simple = ZeD.Settings.devicesSimple, tape = D and (D.off or false) }
    H.later("lite", LITE.off)
    ZeD.Settings.lite = function() return true end
    ZeD.Settings.devicesSimple = function() return true end
    if D then D.off = true end   -- (QA's switch: every word drawn for real, none played back)
end
function LITE.off()
    LITE.unlook()
    ZeD.Settings.lite, ZeD.Settings.devicesSimple = LITE.was.lite, LITE.was.simple
    if ZeD.DrawTape then ZeD.DrawTape.off = LITE.was.tape or nil end
end
-- each circle as it is drawn, and the first word its panel draws after it
function LITE.look()
    LITE.radio, LITE.seen, LITE.texts = ZeD.Atoms.drawRadio, {}, {}
    ZeD.Atoms.drawRadio = function(e, x, y, ...)
        LITE.seen[#LITE.seen + 1] = { e = e, x = x, y = y }
        if LITE.texts[e] == nil then
            local base = e.drawText
            LITE.texts[e] = rawget(e, "drawText") or NIL
            e.drawText = function(self, words, tx, ty, r, g, b, a, font, ...)
                local c = LITE.seen[#LITE.seen]
                if c and c.e == self and not c.words then c.words, c.wx, c.font = tostring(words), tx, font end
                return base(self, words, tx, ty, r, g, b, a, font, ...)
            end
        end
        return LITE.radio(e, x, y, ...)
    end
end
function LITE.unlook()
    if not LITE.radio then return end
    ZeD.Atoms.drawRadio, LITE.radio = LITE.radio, nil
    for e, own in pairs(LITE.texts) do if own == NIL then e.drawText = nil else e.drawText = own end end
end
-- the rows read: from the end of Off to On's circle, and from the end of On to the card's edge
function LITE.rows()
    local off, on, t, had = ZeD.tr("UI_Off"), ZeD.tr("UI_On"), {}, {}
    for i = 1, #LITE.seen - 1 do
        local a, b = LITE.seen[i], LITE.seen[i + 1]
        if a.e == b.e and a.y == b.y and a.words == off and b.words == on and not had[a.y] then
            had[a.y] = true
            t[#t + 1] = { gap = b.x - (a.wx + ZeD.TM:MeasureStringX(a.font, off)), left = a.x, right = a.e:getWidth() - (b.wx + ZeD.TM:MeasureStringX(b.font, on)) }
        end
    end
    return t
end
function LITE.read(what, pic)
    step(1, function() LITE.on() end)
    step(20, function() end)
    step(1, function() LITE.look() end)
    waitFor(1, 200, function() return #LITE.rows() > 0 end, function()
        local t, bad, words = LITE.rows(), 0, {}
        LITE.unlook()
        for i, r in ipairs(t) do
            if r.gap < ZeD.T.px(8) or r.left < 0 or r.right < 0 then bad = bad + 1 end
            words[i] = n0(r.gap) .. " dots from Off to the circle of On, " .. n0(r.left) .. " left of the row, " .. n0(r.right) .. " right of it"
        end
        check(#t > 0 and bad == 0, "353 B12 " .. what .. " in the Lite look: Off stands 8 units or more clear of the circle of On, both inside the card (look at zqa_fx_gaps_tabs_" .. H.size() .. "_" .. pic .. ")",
            #t .. " on/off rows drawn, 8 units are " .. n0(ZeD.T.px(8)) .. " dots" .. ((#t > 0) and (": " .. table.concat(words, "; ")) or ""))
    end)
    H.shot(pic)
    step(1, function() H.back("lite") end)
    step(20, function() end)
end
H.part("353 B12 a range's card in the Lite look", false, true)
step(1, function()
    local x, y, z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    local sq, spr = nil, getSprite("appliances_cooking_01_0")
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }) do
        local q = getCell():getGridSquare(x + d[1], y + d[2], z)
        if not sq and q and q:isFree(false) then sq = q end
    end
    if not need(sq ~= nil and spr ~= nil, "a free square beside him and the range's picture", "square " .. tostring(sq) .. ", picture " .. tostring(spr)) then return end
    local o = IsoStove.new(getCell(), sq, spr)
    o:createContainersFromSpriteProperties()
    sq:AddSpecialObject(o)
    if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
    LITE.range = o
    H.later("range", function()
        ZeD.Stations.unbind(p)
        sq:transmitRemoveItemFromSquare(o)
        if o:getObjectIndex() >= 0 then sq:RemoveTileObject(o) end
        LITE.range = nil
        RT.worldTab("loot")
    end)
    ZeD.Stations.open(p, o)
end)
waitFor(10, 600, function() local st = ZeD.Stations.current(p); return RT.ww()._activeTab == "craft" and st ~= nil and st.obj == LITE.range end, function(ok)
    need(ok, "the range is open in the Craft tab", "tab " .. tostring(RT.ww()._activeTab))
end)
rest(800)
LITE.read("a range's card", "lite_range")

-- ===================================================================== 351.6: a long item card, Large text, the small screen
local C = {}
function C.card() local w = RT.cw(); return w and w._itemCard end
function C.up() local w, c = RT.cw(), C.card(); return w ~= nil and w._drawerItem == C.it and c ~= nil and c.item == C.it and c:isVisible() and c._backBarRects ~= nil end
function C.still()   -- its card is up and has stood still for some frames
    if not C.up() then C.geo = nil; return false end
    local c = C.card()
    local k = H.rect({ x = c:getAbsoluteX(), y = c:getAbsoluteY(), w = c:getWidth(), h = c:getHeight() })
    if C.geo and C.geo.k == k then C.geo.n = C.geo.n + 1 else C.geo = { k = k, n = 0 } end
    return C.geo.n >= 10
end
function C.view() local c = C.card(); return c:getHeight() - (c._headH or 0) - (c._verbStripResvH or 0) end
-- a box of the card in screen px, by what it is: "back", "head:<verb>", "mark:<n>", "care:<key>"
function C.boxOf(id)
    local c = C.card()
    if not c then return nil end
    if id == "back" then local r = c._backBarRects and c._backBarRects.back; return r and H.box("the card's X", c, r) or nil end
    local verb, mark, care = string.match(id, "^head:(.+)$"), tonumber(string.match(id, "^mark:(%d)$") or ""), string.match(id, "^care:(.+)$")
    if verb then
        for i, v in ipairs(c._lastHeaderVerbs or {}) do
            local r = c._backBarRects and c._backBarRects.verbs and c._backBarRects.verbs[i]
            if v.id == verb and r and (r.w or 0) > 0 then return H.box(tostring(v.label), c, r) end
        end
    elseif mark then
        local r = c.toggleRects and c.toggleRects[mark]
        return r and H.box("mark " .. mark, nil, r) or nil
    elseif care then
        for i, d in ipairs(c._verbDefs or {}) do
            local r = c.verbRects and c.verbRects[i]
            if d.key == care and r then return H.box(care, nil, r) end
        end
    end
    return nil
end
function C.all()
    local c, t = C.card(), { C.boxOf("back") }
    for _, v in ipairs(c._lastHeaderVerbs or {}) do t[#t + 1] = C.boxOf("head:" .. tostring(v.id)) end
    for i = 1, 3 do t[#t + 1] = C.boxOf("mark:" .. i) end
    for _, d in ipairs(c._verbDefs or {}) do t[#t + 1] = C.boxOf("care:" .. tostring(d.key)) end
    return t
end
function C.press(what, id) H.click(what, function() local r = C.boxOf(id); if not r then return nil, nil, "it is not on the card" end return H.midAbs(r) end) end
function C.open()
    H.clickRow("c", function() return C.it end, "the jacket's row")
    step(1, function() C.geo = nil end)
    waitFor(2, 400, C.still, function(ok) need(ok, "a click on the jacket's row opens its card") end)
end
-- a box in the card's scrolling part, brought whole into it
function C.bring(getR, what)
    step(1, function() S.tries, S.still = 0, 0 end)
    waitFor(3, 900, function()
        local c, r = C.card(), getR()
        local top = c:getAbsoluteY() + c._headH
        if r and r.y >= top and r.y + r.h <= top + C.view() then S.still = S.still + 1; return S.still >= 3 end
        S.still, S.tries = 0, S.tries + 1
        if S.tries % 10 == 0 and c._sb then c._sb:setScrollPos(((S.tries / 10) % 21) / 20) end
        return false
    end, function(ok) need(ok, what .. " comes into the card's view") end)
end
H.part("351.6 a long item card", true)
H.large()
step(1, function()
    C.it = H.put(p:getInventory(), "Base.Jacket_Leather", "QA long card")
    if not need(C.it ~= nil, "a leather jacket") then return end
    C.part = C.it:getCoveredParts():get(0)
    C.it:getVisual():setHole(C.part)
    C.it:setDirtiness(60)
    for _, t in ipairs({ "Base.Needle", "Base.Thread", "Base.LeatherStrips", "Base.LeatherStrips", "Base.LeatherStrips" }) do RT.give(t) end
    need(C.it:getVisual():getHole(C.part) > 0, "a hole in it")
    C.worn, C.folds = {}, {}
    local wi = p:getWornItems()
    for i = 0, wi:size() - 1 do C.worn[#C.worn + 1] = { loc = wi:get(i):getLocation(), it = wi:get(i):getItem() } end
    H.later("worn", function()
        if p:isEquippedClothing(C.it) then p:removeWornItem(C.it) end
        for _, o in ipairs(C.worn) do if p:getWornItem(o.loc) ~= o.it then p:setWornItem(o.loc, o.it) end end
        triggerEvent("OnClothingUpdated", p)
        for key, was in pairs(C.folds) do
            if was == NIL then p:getModData()["ZeD_fold_" .. key] = nil else p:getModData()["ZeD_fold_" .. key] = was end
        end
        local w = RT.cw()
        if w and w._drawerItem == C.it then w._itemCard.onBackClick() end
    end)
end)
C.open()
step(10, function()
    local c, t = C.card(), C.all()
    local frame = { x = c:getAbsoluteX(), y = c:getAbsoluteY(), w = c:getWidth(), h = c:getHeight() }
    local good, words = H.whole(t, frame)
    check(good and #t >= 5, "351.6 a long item card: its X, its verbs, its marks and its care buttons are whole on the screen, none over another", words)
    say("the card is " .. H.rect(frame) .. ", what it holds is " .. n0(c._contentH) .. " high in a view of " .. n0(C.view()))
    if (c._contentH or 0) <= C.view() then say("NOTE the card fits without scrolling: it is not a long one here") end
    if c._sb and c._sb.visible then
        check(c:getAbsoluteX() + c._sb.x + c._sb.width <= SW and c._sb.x + c._sb.width <= c:getWidth() + 1, "351.6 a long item card: its scroll bar is on the screen", "at " .. n0(c:getAbsoluteX() + c._sb.x) .. ", " .. n0(c._sb.width) .. " wide")
    end
end)
H.shot("card_top")
step(1, function() local c = C.card(); if c._sb then c._sb:setScrollPos(1) end end)
H.shot("card_foot")
for i, mark in ipairs({ "fav", "nocraft", "dispose" }) do
    H.when(function() return C.boxOf("mark:" .. i) ~= nil end)
    step(1, function() C.had = ZeD.ItemCard.readMarks(C.it, pn)[mark] end)
    C.press("the card's mark " .. i, "mark:" .. i)
    waitFor(2, 200, function() return ZeD.ItemCard.readMarks(C.it, pn)[mark] ~= C.had end, function(ok) check(ok, "351.6 a long item card: mark " .. i .. " (" .. mark .. ") answers a click", "it was " .. tostring(C.had) .. ", it is " .. tostring(ZeD.ItemCard.readMarks(C.it, pn)[mark])) end)
    H.always()
end
-- a fold of the card's body, shut and opened again
step(5, function() C.fold = C.card()._foldHitRects and C.card()._foldHitRects[1] and C.card()._foldHitRects[1].key
    if C.fold then
        local was = p:getModData()["ZeD_fold_" .. C.fold]
        C.folds[C.fold] = (was == nil) and NIL or was
    else Q.skip("351.6 a fold of the item card", "this card draws none at this width") end
end)
for t = 1, 2 do
    H.when(function() return C.fold ~= nil end)
    local function rect() for _, r in ipairs(C.card()._foldHitRects or {}) do if r.key == C.fold then return r end end return nil end
    C.bring(rect, "the fold's head")
    step(1, function() C.had = C.card()._foldStates[C.fold] and true or false end)
    H.click("the fold's head", function() local r = rect(); if not r then return nil, nil, "it is not drawn" end return H.midAbs(r) end)
    waitFor(2, 200, function() return (C.card()._foldStates[C.fold] and true or false) ~= C.had end, function(ok) check(ok, "351.6 a long item card: a fold's head answers click " .. t, tostring(C.fold) .. ", it was " .. tostring(C.had)) end)
    step(15, function() end)
    H.always()
end
-- the folded row of what he can't do yet
H.when(function() return C.card()._moreRowRect ~= nil end)
C.bring(function() return C.card()._moreRowRect end, "the row of what he can't do yet")
step(1, function() C.had = C.card()._contentH end)
H.click("the row of what he can't do yet", function() local r = C.card()._moreRowRect; if not r then return nil, nil, "it is not drawn" end return H.midAbs(r) end)
waitFor(5, 200, function() return C.card()._contentH ~= C.had end, function(ok) check(ok, "351.6 a long item card: the row of what he can't do yet opens or folds", "the card's body was " .. n0(C.had) .. ", it is " .. n0(C.card()._contentH)) end)
H.shot("card_cant_do")
C.bring(function() return C.card()._moreRowRect end, "that row again")
H.click("that row again", function() local r = C.card()._moreRowRect; if not r then return nil, nil, "it is not drawn" end return H.midAbs(r) end)
step(15, function() end)
H.always()
C.press("More", "head:MORE")
waitFor(5, 200, H.menuUp, function(ok) if check(ok, "351.6 a long item card: More opens the whole menu", ok and "it is up" or "nothing came") then RT.menuOnScreen(Q, H.menu(), "the card's More") end end)
H.shot("card_more")
step(5, H.menuAway)
step(15, function() end)
C.press("Repair at the card's foot", "care:repair_all")
waitFor(5, 400, function() return C.it:getVisual():getHole(C.part) == 0 and H.idle() end, function(ok) check(ok, "351.6 a long item card: Repair in the band at its foot mends the hole", "the hole is " .. tostring(C.it:getVisual():getHole(C.part))) end)
step(20, function() end)
C.press("the card's X", "back")
waitFor(5, 300, function() return RT.cw()._drawerItem == nil end, function(ok) check(ok, "351.6 a long item card: its X puts it away", tostring(RT.cw()._drawerItem)) end)
step(30, function() H.clear(RT.cw()) end)
C.open()
C.press("Wear", "head:EQUIP")
waitFor(5, 400, function() return p:isEquippedClothing(C.it) and H.idle() end, function(ok) check(ok, "351.6 a long item card: Wear puts the jacket on", "worn " .. tostring(p:isEquippedClothing(C.it))) end)

-- ===================================================================== 351.6: a question with three answers
local O = {}
function O.up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
function O.words() local w = MM.pauseOpts; return "pause screen " .. tostring(O.up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", " .. tostring(w and w:changedCount()) .. " changed" end
function O.row(name)
    local w = MM.pauseOpts
    for _, pg in ipairs(w:pages()) do
        if not pg.heading then for _, r in ipairs(w:rowsFor(pg)) do if r.opt and r.opt.name == name then return r end end end
    end
    return nil
end
function O.storm() return core:getOptionDisableLightningDuringStorms() == true end
function O.hit(id) local w = MM.pauseOpts; for _, h in ipairs(w._hits or {}) do if h.id == w.kind .. ":" .. id then return h end end return nil end
function O.press(what, id) H.slow(what, function() local h = O.hit(id); if not h then return nil, nil, id .. " is not drawn" end return H.midAbs(h) end) end
function O.boxes(ids) local t = {}; for _, id in ipairs(ids) do local h = O.hit(id); if h then t[#t + 1] = H.box(id, nil, h) end end return t end
function O.frame() local w = MM.pauseOpts; return { x = w:getAbsoluteX(), y = w:getAbsoluteY(), w = w:getWidth(), h = w:getHeight() } end
function O.ask()
    O.press("Back", "back")
    waitFor(5, 200, function() return MM.pauseOpts.confirm == "back" and O.hit("confirm:no") ~= nil end, function(ok) need(ok, "Back with a change not applied asks", O.words()) end)
end
H.part("351.6 a question with three answers", true)
H.large()
step(1, function()
    RT.pairShut()
    if not need(MM and MM.pauseOpts and not O.up(), "the pause screen's Options window is there", tostring(MM and MM.pauseView)) then return end
    O.was = O.storm()
    H.later("pause", function()
        local w, o = MM.pauseOpts, MainScreen.instance.mainOptions
        w.apply = nil   -- (the stand-in off: the window's own again)
        if not O.up() then return end
        if w.confirm then w:setConfirm(false) end
        o:toUI()
        o.gameOptions.changed = false
        w:snapshot()
        ZeD.openPauseScreen()
    end)
    ToggleEscapeMenu(Keyboard.KEY_ESCAPE)
end)
waitFor(5, 200, O.up, function(ok) need(ok, "the pause screen is up", O.words()) end)
step(20, function() MM.openOptions() end)
waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() and O.hit("back") ~= nil end, function(ok) need(ok, "Options is up", O.words()) end)
step(30, function()
    local r = O.row("disableLightningDuringStorms")
    if need(r ~= nil, "its row about lightning is there") then MM.pauseOpts:activateRow(r) end
end)
step(20, function()
    if not need(MM.pauseOpts:changedCount() == 1, "one change that is not applied", O.words()) then return end
    local good, words = H.whole(O.boxes({ "back", "discard", "apply" }), O.frame())
    check(good, "351.6 Options from the pause screen: Back, Discard changes and Apply are whole on the screen", words)
end)
O.ask()
step(10, function()
    local t = O.boxes({ "confirm:no", "confirm:yes", "confirm:apply" })
    local good, words = H.whole(t, O.frame())
    check(good and #t == 3, "351.6 a question with three answers: all three are whole on the screen, inside the window, none over another", words)
end)
H.shot("question_three_answers")
O.press("Keep editing", "confirm:no")
step(5, function() check(not MM.pauseOpts.confirm and MM.pauseView == "options" and MM.pauseOpts:changedCount() == 1, "351.6 a question with three answers: Keep editing goes back to the window with the change", O.words()) end)
O.ask()
step(1, function() O.applied = nil; MM.pauseOpts.apply = function(_, closeAfter) O.applied = closeAfter and "and close" or "and stay" end end)
O.press("Apply", "confirm:apply")
step(5, function()
    MM.pauseOpts.apply = nil
    check(O.applied == "and close", "351.6 a question with three answers: Apply asks for the change to be applied and the window to close (the applying itself is not run)", tostring(O.applied))
    need(MM.pauseOpts.confirm == "back", "the question is still up behind the stand-in", O.words())
end)
O.press("Discard changes", "confirm:yes")
waitFor(5, 200, function() return MM.pauseView == "pause" end, function(ok) check(ok and O.up() and not MM.pauseOpts.confirm and O.storm() == O.was, "351.6 a question with three answers: Discard changes drops the change and goes to the pause screen", O.words()) end)
Q.step(5, function() S.off = nil; H.back("pause") end)
Q.waitFor(5, 200, function() return not O.up() end, function(ok) if not ok then check(false, "back in the game after the pause screen", O.words()) end end)
Q.step(20, function() if getGameSpeed() == 0 then ZEDQA_SPEED(1) end end)

-- ===================================================================== 351.6: the car radio on the plain face (last: he leaves the field)
local R = {}
function R.part() return R.v and R.v:getPartById("Radio") end
function R.prop() return ZeD.CarRadio.get(pn) end
function R.ready() local o = R.prop(); return o ~= nil and o:isReallyVisible() and o._plain == true and #(o._hits or {}) > 0 end
function R.hit(id) for _, h in ipairs(R.prop() and R.prop()._hits or {}) do if h.id == id then return h end end return nil end
function R.read()
    local st = RO.read(R.part())
    local f = {}
    for i, q in ipairs(st.presets) do f[i] = q.freq end
    return { switchOn = st.switchOn, volume = st.volume, channel = st.channel, muted = st.muted, micMuted = st.micMuted, scanning = st.scanning,
        hasMedia = st.hasMedia, playing = st.playing, flash = st.flash, presets = f, kind = st.kind, list = R.prop():openList() ~= nil }
end
function R.words(a)
    return "on " .. tostring(a.switchOn) .. ", volume " .. string.format("%.1f", a.volume) .. ", channel " .. tostring(a.channel) .. ", muted " .. tostring(a.muted) .. ", mic off " .. tostring(a.micMuted) .. ", scanning "
        .. tostring(a.scanning) .. ", disc " .. tostring(a.hasMedia) .. ", playing " .. tostring(a.playing) .. ", " .. #a.presets .. " stored, list " .. tostring(a.list) .. ", says " .. tostring(a.flash)
end
-- did this press do its work? nil: the script does not know the button
function R.did(id, half, b, a)
    if id == "power" then return a.switchOn ~= b.switchOn end
    if id == "vol" then return (a.volume - b.volume) * half > 0.05 end
    if id == "tune" then return a.channel - b.channel == half * RO.STEP end
    if id == "channel" or id == "seek" then return a.channel ~= b.channel end
    if id == "mute" then return a.muted ~= b.muted end
    if id == "mic" then return a.micMuted ~= b.micMuted end
    if id == "scan" then return a.scanning ~= b.scanning end
    if id == "media" then return a.list or a.hasMedia ~= b.hasMedia end
    if id == "play" then return a.playing ~= b.playing end
    if id == "mem" then return #a.presets > #b.presets or (a.flash ~= nil and a.flash ~= b.flash) end
    local n = tonumber(string.match(id, "^p(%d)$") or "")
    if n then return b.presets[n] ~= nil and b.channel ~= b.presets[n] and a.channel == b.presets[n] end
    return nil
end
-- the set as this button's press can be seen: on, at half volume, between stations, a disc in it for Play
function R.prepare(id)
    local part, st = R.part(), RO.read(R.part())
    local m = R.prop():openList()
    if m then m:close() end
    if st.scanning then RO.stopScan(part) end
    if not st.switchOn then part:getDeviceData():setIsTurnedOn(true) end
    if id == "vol" or id == "mute" then RO.run("SetVolume", p, part, 0.5) end
    if id == "mem" then RO.setChannel(p, part, 89600)
    elseif id ~= "power" and id ~= "media" and id ~= "play" then RO.setChannel(p, part, 89000) end
    if id == "media" and not st.hasMedia then RT.give("Base.Disc_Retail") end   -- (one to choose from)
    if id == "play" and not st.hasMedia then RO.insert(p, part, RT.give("Base.Disc_Retail")) end
end
H.part("351.6 the car radio on the plain face", true)
H.large()
step(1, function()
    RT.pairShut()
    H.cratesAway()
    R.simple = ZeD.Settings.devicesSimple
    ZeD.Settings.devicesSimple = function() return true end
    H.later("car", function()
        ZeD.CarRadio.closeFor(pn)
        ZeD.Settings.devicesSimple = R.simple
        if R.v then ZEDQA_CAR_AWAY(R.v, R.key); R.v = nil end
    end)
    ZEDQA_HOME("fx_gaps_tabs")
end)
rest(6000)   -- (the drag strip's squares load)
step(1, function() ZEDQA_CAR_WAIT("Base.PickUpTruck", "fx_gaps_tabs", function(v) R.v = v end, function(why) R.why = why end, 8000) end)
waitFor(5, 6000, function() return R.v ~= nil or R.why ~= nil end, function() need(R.v ~= nil, "a pickup on the drag strip", tostring(R.why)) end)
step(5, function() R.key = ZEDQA_CAR_PREP(R.v); need(R.part() ~= nil, "it has a place for a radio") end)
step(10, function() local ok, why = ZEDQA_CAR_ENTER(R.v, 0); need(ok, "he sits at its wheel", tostring(why)) end)
step(60, function() end)
for _, set in ipairs({ { ft = "Base.RadioRed", what = "the red radio" }, { ft = "Base.HamRadio1", what = "the ham set" } }) do
    step(1, function()
        local part = R.part()
        part:setInventoryItem(instanceItem(set.ft))
        Vehicles.InstallComplete.Radio(R.v, part)
        local dd = part:getDeviceData()
        if not need(dd ~= nil, set.what .. " is fitted") then return end
        dd:setIsTurnedOn(true)
        -- two stations stored on the ham set (Mem has room), six on the other
        local l = dd:getDevicePresets():getPresets()
        l:clear()
        for i = 1, dd:getIsTwoWay() and 2 or 6 do RO.setChannel(p, part, 90000 + 1400 * i); RO.store(p, part, i) end
    end)
    step(20, function() ISVehicleMenu.onSignalDevice(p, R.part()) end)
    waitFor(5, 300, R.ready, function(ok)
        local o = R.prop()
        need(ok, set.what .. " opens on the plain face", "shown " .. tostring(o and o:isReallyVisible()) .. ", plain " .. tostring(o and o._plain) .. ", " .. #(o and o._hits or {}) .. " buttons")
    end)
    step(20, function()
        local o = R.prop()
        local t, ids = {}, {}
        for _, h in ipairs(o._hits) do
            t[#t + 1] = H.box(h.id, o, h)
            if h.knob then ids[#ids + 1] = { h.id, -1 } end
            ids[#ids + 1] = { h.id, 1 }
        end
        if o._popClose then t[#t + 1] = H.box("the close box", o, o._popClose) end
        R.ids = ids
        local card = { x = o:getAbsoluteX(), y = o:getAbsoluteY(), w = o:getWidth(), h = o:getHeight() }
        local good, words = H.whole(t, card)
        check(good and o._popClose ~= nil, "351.6 " .. set.what .. " on the plain face: every button is whole on the screen, inside the card, none over another", words)
        check(card.x >= 0 and card.y >= 0 and card.x + card.w <= SW and card.y + card.h <= SH, "351.6 " .. set.what .. " on the plain face: the card itself is on the screen", H.rect(card) .. ", " .. #ids .. " presses to try")
    end)
    H.shot("radio_" .. ((set.ft == "Base.RadioRed") and "red" or "ham"))
    LITE.read(set.what, "lite_radio_" .. ((set.ft == "Base.RadioRed") and "red" or "ham"))
    for i = 1, 26 do
        H.when(function() return R.ids ~= nil and R.ids[i] ~= nil end)
        step(1, function()
            local id = R.ids[i][1]
            R.id, R.half = id, R.ids[i][2]
            R.name = "351.6 " .. set.what .. ": " .. id .. (R.hit(id) and R.hit(id).knob and ((R.half < 0) and ", its left half" or ", its right half") or "")
            R.prepare(id)
        end)
        waitFor(12, 200, function() return R.id ~= "play" or RO.read(R.part()).hasMedia end, function(ok)
            if not ok then Q.skip(R.name, "no disc went into it"); S.off = true; return end
            R.b = R.read()
            if R.did(R.id, R.half, R.b, R.b) == nil then Q.skip(R.name, "a button this script does not know"); S.off = true
            elseif (R.id == "seek" or R.id == "scan") and not RO.nextStation(R.part():getDeviceData(), (R.id == "scan") and 1 or R.half) then Q.skip(R.name, "this save has no station on its band"); S.off = true
            elseif string.match(R.id, "^p%d$") and not R.b.presets[tonumber(string.sub(R.id, 2))] then Q.skip(R.name, "nothing is stored on it"); S.off = true end
        end)
        H.click(set.what .. "'s button", function()
            local h, o = R.hit(R.id), R.prop()
            if not h then return nil, nil, R.id .. " is not on the card" end
            return o:getAbsoluteX() + h.x + math.floor(h.w * (h.knob and (0.5 + 0.25 * R.half) or 0.5)), o:getAbsoluteY() + h.y + math.floor(h.h / 2)
        end)
        waitFor(1, 150, function() R.a = R.read(); return R.did(R.id, R.half, R.b, R.a) == true end, function(ok) check(ok, R.name .. " does its work", R.words(R.b) .. "; then " .. R.words(R.a)) end)
        H.always()
    end
    step(5, function() R.prepare("power") end)
    H.click("the radio's close box", function() local o = R.prop(); if not (o and o._popClose) then return nil, nil, "it has none" end return H.mid(o, o._popClose) end)
    waitFor(3, 200, function() return not (R.prop() and R.prop():isReallyVisible()) end, function(ok) check(ok, "351.6 " .. set.what .. " on the plain face: its close box puts it away", ok and "gone" or "it is still up"); if not ok then ZeD.CarRadio.closeFor(pn) end end)
    step(20, function() end)
end

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    S.off = nil
    H.tidy()
    print("ZEDQA MOUSE FREE")
end)
Q.step(30, function()
    H.cratesAway()
    local md = p:getModData()
    for k, v in pairs(S.grid) do
        if md.ZeD_GridViews then if v == NIL then md.ZeD_GridViews[k] = nil else md.ZeD_GridViews[k] = v end end
    end
    if S.near then ZeD.Settings.setNearbyLoot(true) end
    if S.inst ~= nil then p:setTimedActionInstantCheat(S.inst) end
    Det.setLockedMode(nil)
    if S.lockWas == "kbm" or S.lockWas == "gamepad" then Det.setLockedMode(S.lockWas) end
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(40, function()
    H.reread()
    if S.snap then ZEDQA_LAYOUT_BACK(S.snap, "fx_gaps_tabs") end
end)
Q.step(40, function()
    local left = {}
    if DesignationZoneAnimal.getZoneByName(PEN) or DesignationZoneAnimal.getZoneByName(PEN2) then left[#left + 1] = "the pen" end
    if #B.list > 0 then left[#left + 1] = "animals" end
    if #S.undo > 0 then left[#left + 1] = #S.undo .. " changes" end
    if #(RT.cw() and RT.cw()._mcSelected or {}) > 0 then left[#left + 1] = "columns" end
    if p:getClothingItem_Back() ~= S.backWas then left[#left + 1] = "a bag on his back" end
    if J.old and #J.log() ~= #J.old then left[#left + 1] = "lines in the Journal" end
    if p:getVehicle() then left[#left + 1] = "he sits in a car" end
    if T3.perk and p:getPerkLevel(Perks.Husbandry) ~= T3.perk then left[#left + 1] = "his Animal Care" end
    check(#left == 0, "put back: the pen, the animals, the lists, the Journal, his bag, the skill and the car", (#left > 0) and ("left behind: " .. table.concat(left, ", ")) or ("text " .. tostring(ZeD.currentSize)))
    if S.pairWas then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
