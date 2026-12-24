-- ZeDUI/tools/qa/ow_pad.lua  (Dec 23 2026, QA; tag ow_pad): the rows of the punch list still waiting for "in a save, with the
-- stand-in controller", on foot (the car's two, 228f and 264, are ow_pad2.lua). grep "ZEDQA ow_pad".
--   228b   the right stick rolls the windows up; with a name box, the controller's keyboard, a question or the oven's pop-out up
--          it does not, and that thing keeps the controller
--   201    the World window, its bags and its list at every drawn frame while Y shuts and opens the pair, and brings it back
--   195    a shirt with the sewing things carried: Up from the card's top button goes to the foot's actions, Up again comes back
--   228q/r a bottle and pills: two taps of A neither drink nor take, a held A does
--   228h   a radio picked up with both windows open: the D-pad reaches the Radio tab and A opens it
--   228o   Place object picked in a chair's menu: does the next A do the move
--   297    the watch's keys on its item card, each reached with the D-pad and pressed with A
--   251    the full watch: the crown, the setting, the alarm, the speed, Start, and B out of it
--   353    B5: the controller in a paused game: on the watch, on the belt, on a name box with its keyboard, on a row of the Character
--          window; C1 and C9: the belt's bag button and its light then (B6 is 228o)
-- zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first.
-- Pictures to look at: zqa_ow_pad_foot.png (the mark on the foot's action), _keyboard.png, _oven.png (still up after the stick),
-- _radio.png (the Radio tab open), _card.png (the mark on a key of the watch on its card), _watch.png (the crown held, the
-- setting open).
--
-- What stands in. fx_pad.lua answers the game's questions about controller 0. ZeD asks two more of the game itself (is a
-- controller there, is A still down), so those get a stand-in here too, and the input mode is held on the controller. The game
-- never tells the character it has a controller (getJoypadBind stays -1), so the furniture cursor would follow the mouse:
-- in 228o the game's own controller call (DoTileBuildingJoyPad) is put in its place, on a tile beside him.
-- The first spot of a part is given to the controller by call (Focus.focusWhere); every move and press after it is a press.
if not (RT and QAPAD) then error("ow_pad: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("ow_pad")
Q.maxMs = 420000
Q.maySkip = {}
local F, D = RT.focus(), ZeD.Input.Detector
local S = { p = RT.p, pn = RT.pn, undo = {}, dead = false }
local P, H = { ok = true }, {}
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.back(name)
    for i = #S.undo, 1, -1 do
        local u = S.undo[i]
        if u.name == name then
            table.remove(S.undo, i)
            local ok, err = pcall(u.fn)
            if not ok then Q.check(false, "put back: " .. name, err) end
            return
        end
    end
end
function H.backAll() while #S.undo > 0 do H.back(S.undo[#S.undo].name) end end
local function part(fn)
    Q.step(2, function() QAPAD.up(); H.backAll(); P = { ok = not S.dead } end)
    fn()
end
-- (a step that throws leaves the rest of its part out)
local function run(fn, arg)
    local t = P
    t.ok, t.off = false, false
    fn(arg)
    t.ok = not t.off
end
local function step(n, fn) Q.step(n, function() if P.ok then run(fn) end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not P.ok or cond() end, function(ok) if P.ok then run(fn, ok) end end)
end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, what, detail)
    P.off = true
    return false
end
local function nothing() end
local function shot(n) step(20, function() getCore():TakeFullScreenshot("zqa_ow_pad_" .. n .. ".png") end); step(30, nothing) end
local function tap(name) QAPAD.tap(step, name) end
local function dir(d) QAPAD.tapDir(step, d) end
local function waitMs(ms)
    local t = nil
    waitFor(1, math.floor(ms / 3) + 900, function() t = t or getTimestampMs(); return getTimestampMs() - t >= ms end, nothing)
end

-- ===================================================================== the controller, on and off
function H.padOn()
    if not QAPAD.on() then return false end
    local g = { count = getControllerCount, there = isControllerConnected, button = JoypadButton, mouse = wasMouseActiveMoreRecentlyThanJoypad,
        paused = QAPAD.jd.activeWhilePaused, fresh = ZEDQA_FRESH_STOPS }
    S.g = g
    QAPAD.jd.activeWhilePaused = nil   -- (as it is for one who has just joined)
    ZEDQA_FRESH_STOPS = nil            -- (the controller's stops built as they are for a player)
    getControllerCount = function() return math.max(1, g.count() or 0) end
    isControllerConnected = function(i) if i == 0 then return true end; return g.there(i) end
    wasMouseActiveMoreRecentlyThanJoypad = function() return false end
    local names = { A = "A", B = "B", X = "X", Y = "Y", LeftBump = "LB", RightBump = "RB", Back = "Back", Start = "Start" }
    local dirs = { DPadUp = "up", DPadDown = "down", DPadLeft = "left", DPadRight = "right" }
    local t = {}
    for name, short in pairs(names) do
        local real = g.button[name]
        t[name] = { isDown = function(_, id) if id == 0 then return QAPAD.held[QAPAD.index[short] or -1] == true end; return real:isDown(id) end }
    end
    for name, d in pairs(dirs) do
        local real = g.button[name]
        t[name] = { isDown = function(_, id) if id == 0 then return QAPAD.dirs[d] == true end; return real:isDown(id) end }
    end
    JoypadButton = setmetatable(t, { __index = g.button })
    D.setLockedMode("gamepad")
    return true
end
function H.padOff()
    local g = S.g
    if not g then return end
    S.g = nil
    QAPAD.up()
    F.releaseFocus(S.pn)
    D.setLockedMode(nil)
    JoypadButton = g.button
    getControllerCount, isControllerConnected, wasMouseActiveMoreRecentlyThanJoypad = g.count, g.there, g.mouse
    ZEDQA_FRESH_STOPS = g.fresh
    QAPAD.jd.activeWhilePaused = g.paused
    QAPAD.off()
end

-- ===================================================================== where the controller is
function H.who(f)
    if f == nil then return "the game" end
    if f == RT.cw() then return "the Character window" end
    if f == RT.ww() then return "the World window" end
    return tostring(f.Type or "something else")
end
function H.el() local w = F.getFocusedWindow(S.pn); return w and F.getFocusedElement(w) or nil end
function H.zone() local w = F.getFocusedWindow(S.pn); local z = w and F.getFocusedZone(w); return z and z.zone or nil end
function H.idOf(e)
    if not e then return "nothing" end
    if type(e.id) == "string" or type(e.id) == "number" then return tostring(e.id) end
    return e.item and "a row" or "no name"
end
function H.where() return "the controller is with " .. H.who(QAPAD.jd.focus) .. ", on " .. H.idOf(H.el()) .. " in " .. tostring(H.zone()) end
function H.speed() local sc = UIManager.getSpeedControls(); return sc and sc:getCurrentGameSpeed() or -1 end
-- the game's pause menu
function H.menuUp() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isReallyVisible() and true or false end
function H.queue() local q = ISTimedActionQueue.getTimedActionQueue(S.p); return q and q.queue and #q.queue or 0 end
-- the first of these he carries none of, so it is a row of its own
function H.fresh(list)
    for _, ft in ipairs(list) do
        if S.p:getInventory():getCountTypeRecurse(ft) == 0 then
            local it = RT.give(ft)
            if it then return it end
        end
    end
    return nil
end

-- both windows open on Loot, pinned, the controller on the Character window
function H.pair(what)
    step(2, function() if getGameSpeed() == 0 then ZEDQA_SPEED(1) end; if not RT.isOpen() then RT.pairOpen() end end)
    waitFor(5, 300, function() return RT.cw() ~= nil and RT.ww() ~= nil and RT.ww()._mainContent ~= nil and RT.worldTab("loot") end, function(ok)
        if not need(ok, what .. " set-up: both windows are open, the World window on Loot") then return end
        for _, w in ipairs({ RT.cw(), RT.ww() }) do w:setPinned(true); F.showWin(w) end
        if QAPAD.jd.focus ~= RT.cw() then F.releaseFocus(S.pn) end   -- (ZeD still counts it as the window's while a watch or a box had it)
        F.claimFocus(RT.cw())
    end)
    waitFor(5, 120, function() return QAPAD.jd.focus == RT.cw() end, function(ok) need(ok, what .. " set-up: the Character window has the controller", H.where()) end)
end
function H.unpin()
    for _, w in ipairs({ RT.cw(), RT.ww() }) do ZeD.Halves.setPin(w, "inv", false); ZeD.Halves.setPin(w, "drawer", false) end
    H.later("pins", function() for _, w in ipairs({ RT.cw(), RT.ww() }) do if w then w:setPinned(true); F.showWin(w) end end end)
end
function H.rolled() return F.isRolled(RT.cw()) and F.isRolled(RT.ww()) end

-- an item's row, and its card opened with a tap of A
function H.onRow(it) return F.focusWhere(RT.cw(), "charMainInv", function(x) return x.item == it and not x.isCatHead end) ~= nil end
function H.cardShut()
    local w = RT.cw()
    local c = w and w._mainContent
    if not (c and w._drawerItem) then return end
    c._selectedItems, c._lastClickedItem = {}, nil
    w._updateDrawer(c)
end
function H.openCard(what, any)   -- any: whatever stop of the card it lands on
    waitFor(5, 400, function() return H.onRow(P.it) end, function(ok)
        H.later("card", H.cardShut)
        need(ok, what .. " set-up: the controller is on its row in the Character window", H.where())
    end)
    tap("A")
    waitFor(2, 200, function() local e = H.el(); return RT.cw()._drawerItem == P.it and H.zone() == "charItemCard" and e ~= nil and (any or e.isPrimary == true) end, function(ok)
        need(ok, what .. " set-up: a tap of A on the row opens its card" .. (any and "" or ", the controller on the card's main button"), H.where())
    end)
end

-- the D-pad walked from where it is to a place, a press at a time as a player would: at() and to() give the spots
-- ({ id, x, y, w, h }), fn(there, the presses made)
S.OPP = { up = "down", down = "up", left = "right", right = "left" }
function H.walk(at, to, fn)
    local st = { n = 0, left = 0, tried = {}, path = {}, miss = 0 }
    waitFor(2, 1200, function()
        if st.left > 0 then
            st.left = st.left - 1
            if st.left == 8 then QAPAD.up() end
            return false
        end
        local a, b = at(), to()
        -- (the path says where each press came out, so a walk that fails can be read)
        if st.last and not st.last.said then st.last.said = true; st.path[#st.path] = st.path[#st.path] .. ">" .. (a and tostring(a.id) or "?") end
        -- (the last press left the spots this walk is about, off a card into the list beside it: back the way it came, and not there again)
        if not a and b and st.last and not st.last.back then
            st.last.back = true
            st.last.t[st.last.d] = 9
            st.path[#st.path + 1] = "(back)"
            QAPAD.dir(S.OPP[st.last.d])
            st.left = 12
            return false
        end
        if not (a and b) then
            st.miss = st.miss + 1
            st.why = (a and "" or "the controller is on none of these spots") .. (b and "" or "the spot is not there")
            return st.miss > 60
        end
        if a.id == b.id then st.there = true; return true end
        local dx, dy = (b.x + b.w / 2) - (a.x + a.w / 2), (b.y + b.h / 2) - (a.y + a.h / 2)
        local h, v = dx > 0 and "right" or "left", dy > 0 and "down" or "up"
        local want = math.abs(dx) > math.abs(dy) and { h, v, S.OPP[v], S.OPP[h] } or { v, h, S.OPP[h], S.OPP[v] }
        local t = st.tried[a.id] or {}
        st.tried[a.id] = t
        local d = nil
        for i, x in ipairs(want) do if not d and (t[x] or 0) < (i == 1 and 3 or 1) then d = x end end
        if st.n >= 18 or not d then return true end
        t[d] = (t[d] or 0) + 1
        st.n = st.n + 1
        st.path[#st.path + 1] = d
        st.last = { d = d, t = t }
        QAPAD.dir(d)
        st.left = 12
        return false
    end, function() fn(st.there == true, "pressed " .. (#st.path > 0 and table.concat(st.path, " ") or "nothing") .. (st.why and (", " .. st.why) or "")) end)
end

-- Is there any way there with the D-pad? Every stop's four directions are tried and remembered until the wanted stop comes: for a walk that
-- the straight way did not finish (H.walk). fn is told: there or not, the shortest way found from where it began, how many presses it took
function H.search(at, to, fn)
    local st = { g = {}, n = 0, left = 0, miss = 0 }
    local DIRS = { "up", "right", "down", "left" }
    -- the way from one stop to the first one that good() takes, over the presses known: a list of presses, or nil
    local function way(from, good)
        local seen, line, i = { [from] = true }, { { id = from, by = {} } }, 1
        while line[i] do
            local c = line[i]
            i = i + 1
            if good(c.id) then return c.by, c.id end
            for _, d in ipairs(DIRS) do
                local nx = st.g[c.id] and st.g[c.id][d]
                if nx and nx ~= "out" and not seen[nx] then
                    seen[nx] = true
                    local by = {}
                    for _, x in ipairs(c.by) do by[#by + 1] = x end
                    by[#by + 1] = d
                    line[#line + 1] = { id = nx, by = by }
                end
            end
        end
        return nil
    end
    local function untried(id) for _, d in ipairs(DIRS) do if not (st.g[id] and st.g[id][d]) then return d end end return nil end
    waitFor(2, 3200, function()
        if st.left > 0 then
            st.left = st.left - 1
            if st.left == 8 then QAPAD.up() end
            return false
        end
        local a, b = at(), to()
        if st.last then
            st.g[st.last.id][st.last.d] = a and a.id or "out"
            local l = st.last
            st.last = nil
            if not a and b then QAPAD.dir(S.OPP[l.d]); st.left = 12; return false end   -- (off the card: back in, and not there again)
        end
        if not (a and b) then st.miss = st.miss + 1; return st.miss > 60 end
        st.from = st.from or a.id
        st.g[a.id] = st.g[a.id] or {}
        if a.id == b.id then st.there = true; return true end
        if st.n >= 90 then return true end
        local by = way(a.id, function(id) return untried(id) ~= nil end)
        if not by then return true end
        local d = by[1] or untried(a.id)
        st.n = st.n + 1
        st.last = { id = a.id, d = d }
        QAPAD.dir(d)
        st.left = 12
        return false
    end, function()
        local b = to()
        local by = st.there and b and way(st.from, function(id) return id == b.id end) or nil
        local k = 0
        for _ in pairs(st.g) do k = k + 1 end
        fn(st.there == true, "from " .. tostring(st.from) .. ": " .. (by and ((#by > 0) and table.concat(by, " ") or "nothing to press") or "no way") .. ", " .. st.n .. " presses tried over " .. k .. " stops")
    end)
end

Q.step(1, function()
    ZEDQA_HOME("ow_pad")
    S.pairWas = RT.isOpen()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    S.hand1, S.hand2 = S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    RT.pairOpen()
end)
Q.waitFor(20, 300, function() return RT.ww() ~= nil and RT.ww()._mainContent ~= nil and RT.worldTab("loot") end, function(ok)
    S.dead = not (ok and H.padOn())
    Q.check(not S.dead, "set-up: both windows are open and the stand-in controller took the place of controller 0", "windows " .. tostring(ok))
end)

-- ===================================================================== 228b: the right stick, with something over the windows and without
-- the stick held over whatever has the controller now: it stays, it keeps the controller, the windows stay down
function H.aimAt(what)
    waitMs(800)   -- (past the short while after the controller was given, in which ZeD lets the stick be)
    step(2, function()
        P.box = QAPAD.jd.focus
        if need(P.box ~= nil and P.box ~= RT.cw() and P.box ~= RT.ww(), "228b set-up: " .. what .. " has the controller", H.where()) then QAPAD.axis(2, 1) end
    end)
    step(40, function()
        local up, has = P.box:isReallyVisible(), QAPAD.jd.focus == P.box
        local roll = F.isRolled(RT.cw()) or F.isRolled(RT.ww())
        Q.check(up and has and not roll, "228b the right stick pushed while " .. what .. " is up: it stays, keeps the controller and the windows stay down",
            "still up " .. tostring(up) .. ", the controller is with " .. H.who(QAPAD.jd.focus) .. ", a window rolled up " .. tostring(roll))
        QAPAD.up()
    end)
    step(10, nothing)
end
part(function()
    H.pair("228b")
    step(2, H.unpin)
    waitMs(800)
    step(2, function() QAPAD.axis(2, 1) end)
    waitFor(2, 120, H.rolled, function(ok)
        S.canAim = ok
        QAPAD.up()
        Q.check(ok, "228b with nothing over them the right stick rolls both windows up (the stand-in can aim)", "Character " .. tostring(F.isRolled(RT.cw())) .. ", World " .. tostring(F.isRolled(RT.ww())))
        Q.check(QAPAD.jd.focus == nil, "228b and the game has the controller then", H.where())
        need(ok, "228b set-up: without that, the checks below show nothing (do them with a real controller)")
    end)
    step(10, function() for _, w in ipairs({ RT.cw(), RT.ww() }) do F.showWin(w) end; F.claimFocus(RT.cw()) end)
    waitFor(5, 200, function() return not F.isRolled(RT.cw()) and not F.isRolled(RT.ww()) end, function(ok) need(ok, "228b set-up: the windows are down again") end)

    -- a name box and the keyboard, by the item card's name
    step(2, function() P.it = H.fresh({ "Base.Spoon", "Base.Fork", "Base.Pencil" }); need(P.it ~= nil, "228b set-up: a small thing to name") end)
    H.openCard("228b", true)
    step(5, function() need(F.focusWhere(RT.cw(), "charItemCard", function(x) return x.id == "name_row" end) ~= nil, "228b set-up: the controller is on the card's name", H.where()) end)
    tap("A")
    waitFor(2, 120, function() local b = ZeD.Prompt.top(); return b ~= nil and QAPAD.jd.focus == b end, function(ok)
        if not need(ok, "228b set-up: A on the card's name opens the name box, with the controller", H.where()) then return end
        local b = ZeD.Prompt.top()
        H.later("namebox", function() if not b._dead then b:answerCancel() end end)
        need(b:focusId() == "field", "228b set-up: the controller is on the box's field", tostring(b:focusId()))
    end)
    H.aimAt("the name box")
    tap("A")
    waitFor(2, 120, function() return ZeD.Keyboard.isVisible() and QAPAD.jd.focus == ZeD.Keyboard.get() end, function(ok)
        H.later("keyboard", function() ZeD.Keyboard.hide() end)
        need(ok, "228b set-up: A on the field opens the controller's keyboard", H.where())
    end)
    H.aimAt("the controller's keyboard")
    shot("keyboard")
    tap("B")
    waitFor(2, 120, function() return not ZeD.Keyboard.isVisible() end, function(ok)
        Q.check(ok and QAPAD.jd.focus == ZeD.Prompt.top() and QAPAD.jd.focus ~= nil, "228b B puts the keyboard away and the name box has the controller again", H.where())
    end)
    tap("B")
    waitFor(2, 120, function() return ZeD.Prompt.top() == nil and QAPAD.jd.focus == RT.cw() end, function(ok)
        Q.check(ok, "228b B shuts the name box and the Character window has the controller again", H.where())
    end)

    -- a yes or no question
    step(5, function()
        local m = ISModalDialog:new(0, 0, 250, 150, "Is this a question?", true, nil, nil, S.pn)
        m:initialise()
        m:addToUIManager()
        m.prevFocus = QAPAD.jd.focus
        setJoypadFocus(S.pn, m)
        H.later("question", function() if not m._dead and m:isReallyVisible() then m:destroy() end end)
    end)
    H.aimAt("a question")
    tap("B")
    waitFor(2, 120, function() return QAPAD.jd.focus == RT.cw() end, function(ok) Q.check(ok, "228b B answers the question and the Character window has the controller again", H.where()) end)
end)

-- the oven's pop-out, from its button in the Craft tab
function H.sq(dx, dy) return getCell():getGridSquare(math.floor(S.p:getX()) + dx, math.floor(S.p:getY()) + dy, 0) end
S.NEAR = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }
function H.free()
    for _, o in ipairs(S.NEAR) do
        local sq = H.sq(o[1], o[2])
        if sq and sq:getFloor() and sq:isFree(false) and not sq:HasTree() and sq:getSpecialObjects():size() == 0 and sq:getWorldObjects():size() == 0
            and sq:getVehicleContainer() == nil then return sq end
    end
    return nil
end
function H.take(o)
    for i = 0, o:getContainerCount() - 1 do o:getContainerByIndex(i):removeAllItems() end
    local sq = o:getSquare()
    if not sq then return end
    sq:transmitRemoveItemFromSquare(o)
    if o:getObjectIndex() >= 0 then sq:RemoveTileObject(o) end
end
part(function()
    local function toButton() return F.focusWhere(RT.ww(), "worldTabContent", function(e) return e.id == "craft:a:popout" end) ~= nil end
    step(1, function() need(S.canAim, "228b set-up: the stand-in can aim (the oven)") end)
    H.pair("228b")
    step(2, function()
        local sq, spr = H.free(), getSprite("appliances_cooking_01_0")
        if not need(sq and spr, "228b set-up: a free square beside him and the oven's picture") then return end
        local o = IsoStove.new(getCell(), sq, spr)
        o:createContainersFromSpriteProperties()
        sq:AddSpecialObject(o)
        if o:getObjectIndex() < 0 then sq:AddTileObject(o) end
        H.later("oven", function()
            if ZeD.TwoWayFull.get(S.pn) then ZeD.TwoWayFull.close(S.pn) end
            ZeD.StationPopout.close(S.p)
            ZeD.Stations.unbind(S.p)
            H.take(o)
            RT.worldTab("loot")
        end)
        ZeD.Stations.open(S.p, o)
    end)
    waitFor(10, 600, function() if RT.ww()._activeTab ~= "craft" then return false end; F.claimFocus(RT.ww()); return toButton() end, function(ok)
        need(ok, "228b set-up: the oven is in the Craft tab, the controller on its pop-out button", H.where())
    end)
    step(2, H.unpin)
    tap("A")
    waitFor(2, 200, function() return F.foreignHolder(S.pn) ~= nil end, function(ok) need(ok, "228b set-up: A pops the oven out and it has the controller", H.where()) end)
    H.aimAt("the oven's pop-out")
    shot("oven")
end)

-- ===================================================================== 201: the World window at every drawn frame
-- the heights as each piece is drawn: the bags and the list draw before the layout of that frame, so a look after the frame
-- would miss a stretch. Every opening makes the window anew, so each new one is taken as it comes.
function H.record()
    local R = { on = true, opens = 0, frames = 0, tall = {}, up = true, put = {} }
    local function watch(o, kind, w)
        if not o or o._qaHeights then return end
        o._qaHeights = true
        local real = o.prerender
        o.prerender = function(self)
            -- (a drawer sets its own height at the start of its draw: it is measured after that, the others before)
            local out = kind == "drawer" and { real(self) } or nil
            if R.on and not w.windowShaded then
                local h = math.floor(self:getHeight() + 0.5)
                local t = R.tall[kind] or {}
                R.tall[kind] = t
                t[h] = (t[h] or 0) + 1
                if kind == "window" then R.frames = R.frames + 1 end
            end
            if out then return out[1] end
            return real(self)
        end
        R.put[#R.put + 1] = function() o.prerender, o._qaHeights = real, nil end
    end
    R.look = function()
        local w = RT.ww()
        local up = w ~= nil and RT.isOpen()
        if up and not R.up then R.opens = R.opens + 1 end
        R.up = up
        if not up then return end
        watch(w, "window", w)
        watch(w._containerStrip, "bags", w)
        watch(w._mainContent, "list", w)
        watch(w._drawerPanel, "drawer", w)
    end
    Events.OnPreUIDraw.Add(R.look)
    H.later("heights", function() R.on = false; Events.OnPreUIDraw.Remove(R.look); for _, fn in ipairs(R.put) do fn() end end)
    return R
end
-- settled: the heights as they stand now; the words, and whether any frame was taller
function H.heights(R)
    local w = RT.ww()
    local now = { window = w:getHeight(), bags = w._containerStrip:getHeight(), list = w._mainContent:getHeight(), drawer = w._drawerPanel and w._drawerPanel:getHeight() }
    local words, bad, short = {}, 0, 0
    for kind, h in pairs(now) do
        local seen = {}
        for v, n in pairs(R.tall[kind] or {}) do
            if v > h + 1 then bad = bad + n; seen[#seen + 1] = v .. " on " .. n .. " frames"
            elseif v < h - 1 then short = short + n; seen[#seen + 1] = v .. " on " .. n .. " frames" end
        end
        words[#words + 1] = kind .. " " .. math.floor(h + 0.5) .. (#seen > 0 and (" (also " .. table.concat(seen, ", ") .. ")") or "")
    end
    return bad, table.concat(words, ", ") .. ", " .. R.frames .. " frames drawn, " .. short .. " of them shorter"
end
part(function()
    H.pair("201")
    step(40, function() P.R = H.record(); P.miss = 0 end)
    for _ = 1, 10 do
        tap("Y")
        waitFor(1, 120, function() return not RT.isOpen() end, function(ok) if not ok then P.miss = P.miss + 1 end end)
        step(4, nothing)
        tap("Y")
        waitFor(1, 120, function() return RT.isOpen() and RT.ww() ~= nil end, function(ok) if not ok then P.miss = P.miss + 1 end end)
        step(8, nothing)
    end
    step(40, function()
        if not need(RT.isOpen() and P.miss == 0 and P.R.opens >= 10, "201 set-up: Y shuts and opens the pair ten times", P.miss .. " presses did nothing, " .. P.R.opens .. " openings seen") then return end
        local bad, words = H.heights(P.R)
        Q.check(bad == 0, "201 Y shut and opened the pair ten times: on no drawn frame is the World window, its bags, its list or its drawer taller than it ends up", words)
    end)
    -- the pair rolled up by the stick, brought back by Y
    step(2, function() if not S.canAim then P.off = true; Q.say("201 note: the roll-up half left out, the stand-in cannot aim"); return end; H.back("heights"); H.unpin(); P.R = H.record(); P.miss = 0 end)
    for _ = 1, 4 do
        step(2, function() QAPAD.axis(2, 1) end)
        waitFor(2, 240, H.rolled, function(ok) QAPAD.up(); if not ok then P.miss = P.miss + 1 end end)
        step(12, nothing)
        tap("Y")
        waitFor(1, 120, function() return not F.isRolled(RT.cw()) and not F.isRolled(RT.ww()) end, function(ok) if not ok then P.miss = P.miss + 1 end end)
        step(12, nothing)
    end
    step(40, function()
        if not need(P.miss == 0, "201 set-up: the stick rolls the pair up and Y brings it back, four times", P.miss .. " presses did nothing") then return end
        local bad, words = H.heights(P.R)
        Q.check(bad == 0, "201 the pair rolled up and brought back with Y four times: no taller frame either", words)
    end)
end)

-- ===================================================================== 195: Up to the actions at a card's foot, and back
part(function()
    H.pair("195")
    step(2, function()
        P.it = H.fresh({ "Base.Shirt_FormalWhite", "Base.Shirt_Denim", "Base.Shirt_Lumberjack", "Base.Tshirt_White" })
        for _, ft in ipairs({ "Base.Needle", "Base.Thread", "Base.RippedSheets" }) do if not RT.give(ft) then P.lacks = ft end end
        need(P.it ~= nil and P.lacks == nil, "195 set-up: a shirt, a needle, thread and ripped sheets", tostring(P.lacks))
    end)
    H.openCard("195")
    waitFor(10, 240, function()
        local z = F.getFocusedZone(RT.cw())
        for _, e in ipairs(z and z.elements or {}) do if e.isFooter then P.foot = e.id end end
        return P.foot ~= nil
    end, function(ok) P.top = H.idOf(H.el()); need(ok, "195 set-up: the shirt's card has an action at its foot (Pad, with the sewing things carried)", H.where()) end)
    dir("up")
    step(4, function()
        local e = H.el()
        Q.check(e ~= nil and e.isFooter == true, "195 Up from the card's top button goes to the actions at its foot", "from " .. P.top .. ": " .. H.where())
    end)
    shot("foot")
    dir("up")
    step(4, function()
        local e = H.el()
        Q.check(e ~= nil and e.isPrimary == true and H.idOf(e) == P.top, "195 Up again comes back to the top button", H.where())
    end)
end)

-- ===================================================================== 228q, 228r: two taps never use it, a held A does
for _, k in ipairs({
    { row = "228q", types = { "Base.WaterBottle", "Base.Canteen", "Base.PopBottle", "Base.CanteenMilitary" }, taps = "228q two taps of A on a bottle drink nothing", held = "228q A held on Drink drinks",
        ready = function(it) it:getFluidContainer():addFluid(FluidType.Water, 0.8) end, left = function(it) return it:getFluidContainer():getAmount() end },
    { row = "228r", types = { "Base.Pills", "Base.PillsBeta", "Base.PillsVitamins" }, taps = "228r two taps of A on pills take none", held = "228r A held on Take pills takes one",
        ready = nothing, left = function(it) return it:getCurrentUsesFloat() end },
}) do
    part(function()
        local function used() return H.queue() > 0 or P.left - k.left(P.it) > 0.0001 end
        local function words() return "left " .. tostring(P.left) .. ", now " .. tostring(k.left(P.it)) .. ", actions started " .. H.queue() end
        H.pair(k.row)
        step(2, function()
            local st = S.p:getStats()
            local was, h1, h2 = st:get(CharacterStat.THIRST), S.p:getPrimaryHandItem(), S.p:getSecondaryHandItem()
            H.later("body", function()
                ISTimedActionQueue.clear(S.p)
                st:set(CharacterStat.THIRST, was)
                S.p:setPrimaryHandItem(h1)
                S.p:setSecondaryHandItem(h2)
            end)
            ISTimedActionQueue.clear(S.p)
            st:set(CharacterStat.THIRST, 0.3)   -- (the game offers Drink to someone thirsty)
            P.it = H.fresh(k.types)
            if need(P.it ~= nil, k.row .. " set-up: the thing is given, and he had none") then k.ready(P.it); P.left = k.left(P.it) end
        end)
        H.openCard(k.row)   -- (the first tap)
        step(5, function()
            local e = H.el()
            need(e ~= nil and e.promptHold ~= nil, k.row .. " set-up: the card's main button is the one that uses it, and the strip says to hold it", "its word: " .. tostring(e and e.promptHold) .. ", " .. H.where())
        end)
        tap("A")            -- (the second)
        step(60, function() Q.check(not used(), k.taps, words()) end)
        step(2, function() ISTimedActionQueue.clear(S.p); P.left = k.left(P.it); QAPAD.down("A") end)
        waitFor(2, 240, used, function(ok) Q.check(ok, k.held, words()); QAPAD.up() end)
        step(10, nothing)
    end)
end

-- ===================================================================== 228h: a radio picked up with both windows open
part(function()
    local function tabs(id) local z = F.getFocusedZone(RT.cw()); for _, e in ipairs(z and z.zone == "charTabBar" and z.elements or {}) do if e.tabId == id then return e end end; return nil end
    H.pair("228h")
    step(5, function()
        local none = #(RT.cw()._radios or {}) == 0
        local el = F.focusWhere(RT.cw(), "charTabBar", function(e) return e.tabId ~= nil end)
        if not need(none and el ~= nil and tabs("radio") == nil, "228h set-up: no radio on him, no Radio tab, the controller on the first tab", H.where()) then return end
        local tabWas, h2 = RT.cw()._activeTab, S.p:getSecondaryHandItem()
        H.later("radio", function() S.p:setSecondaryHandItem(h2); if RT.cw() then RT.charTab(tabWas) end end)
        P.it = RT.give("Base.WalkieTalkie2")
        if need(P.it ~= nil, "228h set-up: a walkie talkie") then S.p:setSecondaryHandItem(P.it) end
    end)
    waitFor(5, 300, function() return #(RT.cw()._radios or {}) > 0 end, function(ok) need(ok, "228h set-up: the Character window has the radio in his hand") end)
    H.walk(function() local e = H.el(); return e and e.tabId and { id = e.tabId, x = 0, y = e.y, w = 0, h = e.h } or nil end,
        function() local e = tabs("radio"); return e and { id = e.tabId, x = 0, y = e.y, w = 0, h = e.h } or nil end,
        function(there, path) if not Q.check(there, "228h with both windows open a radio is picked up: the D-pad reaches the Radio tab", path .. ", " .. H.where()) then P.off = true end end)
    tap("A")
    waitFor(2, 200, function() return RT.cw()._activeTab == "radio" end, function(ok) Q.check(ok, "228h A opens it", "tab " .. tostring(RT.cw()._activeTab)) end)
    shot("radio")
end)

-- ===================================================================== 228o: a furniture move started from a menu, then A
function H.menu()
    local c = getPlayerContextMenu(S.pn)
    local m = c and c._zedMenu
    return m and m._ctx and m._ctx.open and m or nil
end
function H.cursor() local d = getCell():getDrag(S.pn); return d and d.Type == "ISMoveableCursor" and d or nil end
function H.moving()
    local q = ISTimedActionQueue.getTimedActionQueue(S.p)
    for _, a in ipairs(q and q.queue or {}) do if a.Type == "ISMoveablesAction" then return true end end
    return not S.p:getInventory():contains(P.it)
end
part(function()
    local function rows() local m = H.menu(); local lv = m and m._levels and m._levels[1]; return lv and lv.rows or {}, lv and lv.sel end
    local function spot(i) return i and { id = i, x = 0, y = i, w = 0, h = 0 } or nil end
    local function place()
        for i, r in ipairs((rows())) do if r.def and string.lower(tostring(r.def.name)) == string.lower(getText("IGUI_PlaceObject")) then return i end end
        return nil
    end
    H.pair("228o")
    step(2, function()
        local style = ZeD.Settings.contextStyleOption
        local was, mode = style:getValue(), ISMoveableCursor.mode[S.pn]
        style:setValue(2)   -- (the menu as a list: its rows are read here)
        P.sq = H.free()
        -- (a seat of one tile: a piece of a couch can not stand alone)
        local seats = {}
        for _, set in ipairs({ "furniture_seating_indoor_02_", "furniture_seating_outdoor_01_", "furniture_seating_indoor_01_" }) do for i = 0, 63 do seats[#seats + 1] = set .. i end end
        for _, spr in ipairs(seats) do
            local sp = not P.it and getSprite(spr) or nil
            local it = sp and sp:getSpriteGrid() == nil and instanceItem("Moveables.Moveable") or nil
            if it and it:ReadFromWorldSprite(spr) then P.it = S.p:getInventory():AddItem(it); RT.given[#RT.given + 1] = P.it end
        end
        local follow = function(drag, isRender, x, y, z)
            if drag.xJoypad == nil and P.sq then drag.xJoypad, drag.yJoypad = P.sq:getX(), P.sq:getY() end
            DoTileBuildingJoyPad(drag, isRender, x, y, z)
        end
        Events.OnDoTileBuilding_Keyboard.Remove(DoTileBuilding)
        Events.OnDoTileBuilding_Keyboard.Add(follow)
        H.later("move", function()
            ISTimedActionQueue.clear(S.p)
            getCell():setDrag(nil, S.pn)
            Events.OnDoTileBuilding_Keyboard.Remove(follow)
            Events.OnDoTileBuilding_Keyboard.Add(DoTileBuilding)
            local m = H.menu()
            if m then m:close() end
            style:setValue(was)
            ISMoveableCursor.mode[S.pn] = mode
            RT.worldTab("loot")
        end)
        need(P.sq ~= nil and P.it ~= nil, "228o set-up: a chair in his bag and a free tile beside him")
    end)
    H.openCard("228o", true)
    step(5, function() need(H.onRow(P.it), "228o set-up: the controller is on the chair's row again", H.where()) end)
    tap("A")
    waitFor(2, 200, function() return H.menu() ~= nil and #(rows()) > 0 end, function(ok) need(ok, "228o set-up: A on the row whose card is open brings its menu", H.where()) end)
    step(10, nothing)
    H.walk(function() local _, sel = rows(); return spot(sel) end, function() return spot(place()) end, function(there, path) need(there, "228o set-up: the D-pad is on the menu's row for placing it", path) end)
    tap("A")
    waitFor(2, 200, function() return H.cursor() ~= nil end, function(ok) need(ok, "228o set-up: A on that row starts the move (the furniture cursor is up)", H.where()) end)
    waitFor(20, 300, function() local d = H.cursor(); return d ~= nil and d.canCreate and d.canBeBuild end, function(ok)
        if need(ok, "228o set-up: the chair can stand on the tile beside him") then P.held = H.where() end
    end)
    tap("A")
    waitFor(2, 90, H.moving, function(ok)
        P.moved = ok
        Q.check(ok, "228o Place object picked in a menu with a ZeD window up: the next A does the move", "before the press " .. P.held .. "; after it " .. H.where() .. ", a menu open " .. tostring(H.menu() ~= nil) .. ", the cursor still up " .. tostring(H.cursor() ~= nil))
    end)
    -- if it did not: the way around it, for the note
    step(5, function()
        if P.moved then P.off = true; return end
        local m = H.menu()
        if m then m:close() end
        if not H.cursor() then Q.say("228o note: that press put the furniture cursor away too, so the move has to be picked again"); P.off = true end
    end)
    waitMs(800)
    step(2, function() QAPAD.axis(2, 1) end)
    step(40, function() QAPAD.up(); P.held = H.where() end)
    step(10, nothing)
    tap("A")
    waitFor(2, 90, H.moving, function(ok) Q.say("228o note: the right stick pushed first (then " .. P.held .. "), A " .. (ok and "does" or "still does not do") .. " the move") end)
end)

-- ===================================================================== 297: the watch's keys on its item card
function H.key(k) for _, r in ipairs(RT.cw()._itemCard and RT.cw()._itemCard._watchRects or {}) do if r.key == k then return r end end; return nil end
part(function()
    local function at() local e = H.zone() == "charItemCard" and H.el() or nil; return e and type(e.id) == "string" and e or nil end
    -- (a key scrolled out of the card is no stop: Up goes to the card's top buttons, Up again scrolls the card back, punch 195)
    local function toTop()
        local st = { n = 0, left = 0 }
        waitFor(2, 400, function()
            if st.left > 0 then
                st.left = st.left - 1
                if st.left == 8 then QAPAD.up() end
                return false
            end
            if not P.far or (RT.cw()._itemCard._scrollPixels or 0) <= 0 or st.n >= 8 then return true end
            st.n = st.n + 1
            QAPAD.dir("up")
            st.left = 12
            return false
        end, nothing)
    end
    local function press(k)
        waitFor(2, 10, function() local f = H.key(k); P.far = f == nil or not f.inView; return true end, nothing)
        toTop()
        -- (the keys' rects are the screen's, the stops' places the card's own)
        local function key()
            local f, d = H.key(k), RT.cw()._itemDrawerPanel
            return f and { id = f.id, x = f.x - d:getAbsoluteX(), y = f.y - d:getAbsoluteY(), w = f.w, h = f.h } or nil
        end
        H.walk(at, key, function(there, path) P.straight, P.straightBy = there, path end)
        H.search(at, key, function(there, path)
            if there and not P.straight then Q.say("NOTE 297 the straight way did not reach the watch's " .. k .. " key: " .. P.straightBy .. "; a way there is, " .. path) end
            path = P.straight and P.straightBy or (P.straightBy .. "; then every way tried, " .. path)
            need(there, "297 the D-pad reaches the watch's " .. k .. " key on its card", path .. ", " .. H.where() .. ", the card scrolled by " .. tostring(math.floor(RT.cw()._itemCard._scrollPixels or 0))
            .. ", the key " .. (H.key(k) and (H.key(k).inView and "in sight" or "out of sight") or "not drawn"))
        end)
        tap("A")
    end
    local function alarm() return "alarm " .. (P.it:isAlarmSet() and "on" or "off") .. " at " .. P.it:getHour() .. ", the setting open " .. tostring(P.card()._setOpen) end
    H.pair("297")
    step(2, function()
        P.it = H.fresh({ "Base.WristWatch_Left_ClassicBlack", "Base.WristWatch_Right_ClassicBlack" })
        if not need(P.it ~= nil, "297 set-up: a watch in his bag, and he had none like it") then return end
        P.it:setHour(6); P.it:setMinute(0); P.it:setAlarmSet(false)
        P.card = function() return RT.cw()._itemCard._watchCard or {} end
        H.later("speed", function() ZEDQA_SPEED(1) end)
    end)
    H.openCard("297")
    waitFor(5, 200, function() return H.key("set") ~= nil end, function(ok) need(ok, "297 set-up: the watch's face and keys are on its card") end)
    press("set")
    step(5, function() Q.check(P.card()._setOpen == true and H.key("setup") ~= nil, "297 A on the setting key opens the setting, with its two keys", alarm()) end)
    press("setup")
    tap("A")
    step(5, function() Q.check(P.it:isAlarmSet() and P.it:getHour() == 1, "297 A on the plus key twice: the alarm is on, at 1", alarm()) end)
    press("setdn")
    step(5, function() Q.check(P.it:isAlarmSet() and P.it:getHour() == 0, "297 A on the minus key: an hour back", alarm()) end)
    shot("card")
    press("set")
    step(5, function() Q.check(P.card()._setOpen == false, "297 A on the setting key again shuts the setting", alarm()) end)
    press("alarm")
    step(5, function() Q.check(not P.it:isAlarmSet(), "297 A on the alarm key turns the alarm off", alarm()) end)
    press("crown")
    step(5, function() Q.check(P.card()._setOpen == true, "297 A on the crown opens the setting", alarm()) end)
    tap("A")
    step(5, function() Q.check(P.card()._setOpen == false, "297 A on the crown again shuts it", alarm()) end)
    press("light")
    step(2, function() Q.check((P.card()._litUntil or 0) > getTimestampMs(), "297 A on the light key lights the face") end)
    press("speed")
    step(5, function() Q.check(H.speed() == 2, "297 A on the speed key: the game goes a step faster", "speed " .. H.speed()); ZEDQA_SPEED(1) end)
    press("start")
    step(5, function() Q.check(H.speed() == 0, "297 A on Start pauses the game", "speed " .. H.speed()); ZEDQA_SPEED(1) end)
end)

-- ===================================================================== 251: the full watch
part(function()
    local W = ZeD.Watch
    local function w() return W.getInstance() end
    local function press(k)
        H.walk(function() return w():_padHit() end, function() for _, h in ipairs(w()._hit or {}) do if h.id == k then return h end end; return nil end,
            function(there, path) need(there, "251 the D-pad reaches the full watch's " .. k .. " control", path .. ", it is on " .. tostring(w()._padId)) end)
        tap("A")
    end
    local function alarm() return "alarm " .. (P.it:isAlarmSet() and "on" or "off") .. " at " .. P.it:getHour() .. ", the watch shows " .. tostring(w()._st and w()._st.display and w()._st.display.almTime)
        .. ", held " .. tostring(w():padGrabbed()) .. ", the setting open " .. tostring(w()._setOpen) end
    H.pair("251")
    step(2, function()
        P.wore = {}
        local l = S.p:getWornItems()
        for i = 0, l:size() - 1 do
            local x = l:get(i)
            if instanceof(x:getItem(), "AlarmClockClothing") then P.wore[#P.wore + 1] = { it = x:getItem(), loc = x:getLocation() } end
        end
        local wore, look, spot = P.wore, ZeD.Settings.lookStyleOption, ZeD.Settings.watchPlaceOption
        local lookWas, spotWas = look:getValue(), spot:getValue()
        for _, x in ipairs(wore) do S.p:removeWornItem(x.it) end
        P.it = RT.give("Base.WristWatch_Left_ClassicBlack")
        local it = P.it
        H.later("watch", function()
            ZEDQA_SPEED(1)
            W.togglePop(false)
            if it then S.p:removeWornItem(it) end
            for _, x in ipairs(wore) do S.p:setWornItem(x.loc, x.it) end
            if look:getValue() ~= lookWas then look:setValue(lookWas) end
            if spot:getValue() ~= spotWas then spot:setValue(spotWas) end
        end)
        if not need(it ~= nil, "251 set-up: a watch with hands") then return end
        if lookWas ~= 1 then look:setValue(1) end   -- (Full, the watch on the belt: how the game starts)
        if spotWas ~= 1 then spot:setValue(1) end
        it:setHour(6); it:setMinute(0); it:setAlarmSet(true)
        S.p:setWornItem(it:getBodyLocation(), it)
        F.releaseFocus(S.pn)
    end)
    waitFor(5, 400, function() return w() ~= nil and w()._item == P.it and W.beltWatch(S.p) == P.it end, function(ok)
        if need(ok, "251 set-up: the watch on his wrist is the one on the belt") then P.took = W.padOpen(S.pn, nil) end   -- (what the wheel's Open the watch runs)
    end)
    waitFor(2, 200, function() return w():padOn() and w():_padHit() ~= nil end, function(ok)
        need(ok, "251 set-up: Open the watch (by its own call) brings the full watch up with the controller on it", "taken " .. tostring(P.took) .. ", " .. H.where())
    end)
    press("crown")
    step(4, function() Q.check(w():padGrabbed() and w()._setOpen == true, "251 A on the crown takes hold of it and opens the setting", alarm()) end)
    dir("up")
    step(4, function() Q.check(P.it:getHour() == 7, "251 the crown held, Up: the alarm an hour later (7)", alarm()) end)
    dir("down")
    dir("down")
    step(4, function() Q.check(P.it:getHour() == 5 and P.it:isAlarmSet(), "251 and Down twice: two hours back (5)", alarm()) end)
    shot("watch")
    tap("A")
    step(4, function() Q.check(not w():padGrabbed() and w()._setOpen ~= true and w():padOn(), "251 A lets the crown go, the setting shuts, the watch keeps the controller", alarm()) end)
    press("set")
    dir("right")
    step(4, function() Q.check(P.it:getHour() == 6, "251 the setting key held, Right: an hour later (6)", alarm()) end)
    tap("B")
    step(4, function() Q.check(not w():padGrabbed() and w()._setOpen ~= true and w():padOn(), "251 B lets the setting key go and does not leave the watch", alarm()) end)
    press("alarm")
    step(4, function() Q.check(not P.it:isAlarmSet(), "251 A on the alarm key turns the alarm off", alarm()) end)
    tap("A")
    step(4, function() Q.check(P.it:isAlarmSet(), "251 A again turns it on", alarm()) end)
    press("speed")
    dir("up")
    step(4, function() P.fast = H.speed() end)
    dir("up")
    step(4, function() P.faster = H.speed() end)
    dir("down")
    step(4, function() Q.check(P.fast == 2 and P.faster == 3 and H.speed() == 2, "251 the speed key held: Up twice is two steps faster, Down one slower", "speeds " .. tostring(P.fast) .. ", " .. tostring(P.faster) .. ", " .. H.speed()) end)
    tap("A")
    step(4, function() Q.check(not w():padGrabbed() and w():padOn(), "251 A lets the speed key go", alarm()); ZEDQA_SPEED(1) end)
    press("start")
    step(10, function() if not Q.check(H.speed() == 0, "251 A on Start pauses the game", "speed " .. H.speed()) then P.off = true end end)
    tap("A")
    step(10, function()
        P.stuck = H.speed() == 0
        Q.check(not P.stuck, "251 A on Start again runs the game again", "speed " .. H.speed() .. ", the game takes this controller's presses while paused: " .. tostring(QAPAD.jd.activeWhilePaused == true))
    end)
    step(2, function() if P.stuck then QAPAD.down("B") end end)
    step(5, function() QAPAD.up() end)
    step(10, function()
        if P.stuck then Q.say("251 note: with the game paused from the watch, B " .. (w():padOn() and "does not leave the watch either" or "leaves the watch")) end
        ZEDQA_SPEED(1)
    end)
    tap("B")
    waitFor(2, 120, function() return not w():padOn() end, function(ok)
        Q.check(ok and QAPAD.jd.focus == nil and w()._popped ~= true, "251 B leaves the watch: it goes back to the belt and the game has the controller", H.where() .. ", still up " .. tostring(w()._popped))
    end)
    -- (punch 353, B5: a pause begun on the watch has two more ways out, Start and B; not on a build where A already did nothing)
    step(2, function()
        if P.stuck then P.off = true; return end
        W.padOpen(S.pn, nil)
    end)
    waitFor(2, 200, function() return w():padOn() and w():_padHit() ~= nil end, function(ok) need(ok, "353 B5 set-up: the full watch has the controller again", H.where()) end)
    press("start")
    step(10, function() need(H.speed() == 0, "353 B5 set-up: the game is paused from the watch", "speed " .. H.speed()) end)
    tap("Start")
    step(10, function()
        Q.check(H.speed() > 0 and w():padOn() and not H.menuUp(), "353 B5 paused from the watch, the controller's Start runs the game again and the watch keeps the controller",
            "speed " .. H.speed() .. ", " .. H.where() .. ", the pause menu up " .. tostring(H.menuUp()))
        if H.speed() == 0 or not w():padOn() then P.off = true end
    end)
    tap("A")
    step(10, function() need(H.speed() == 0, "353 B5 set-up: the game is paused from the watch once more", "speed " .. H.speed()) end)
    tap("B")
    step(10, function()
        Q.check(H.speed() == 0 and not w():padOn() and QAPAD.jd.focus == nil and w()._popped ~= true, "353 B5 paused from the watch, B leaves it and the game stays paused",
            "speed " .. H.speed() .. ", " .. H.where() .. ", still up " .. tostring(w()._popped))
        ZEDQA_SPEED(1)
    end)
end)

-- ===================================================================== 353 B5: a window and a name box in a paused game
part(function()
    H.pair("353 B5")
    step(2, function()
        P.it = H.fresh({ "Base.Fork", "Base.Pencil", "Base.Pen", "Base.Comb" })
        if not need(P.it ~= nil, "353 B5 set-up: a small thing to name") then return end
        H.later("pause", function() if H.speed() == 0 then ZEDQA_SPEED(1) end end)
        H.cardShut()
    end)
    -- on the two windows A and X still do nothing in a pause (B, the bumpers and the D-pad worked there before the mend too)
    waitFor(5, 400, function() return H.onRow(P.it) end, function(ok) need(ok, "353 B5 set-up: the controller is on its row", H.where()); ZEDQA_SPEED(0) end)
    tap("A")
    waitMs(600)
    step(2, function() P.card = RT.cw()._drawerItem ~= nil end)
    tap("X")
    waitMs(600)
    step(2, function()
        local m = getPlayerContextMenu(S.pn)
        local menu = m ~= nil and m:isAnyVisible() and true or false
        Q.check(H.speed() == 0 and not P.card and not menu and H.queue() == 0 and QAPAD.jd.focus == RT.cw(), "353 B5 the game paused, A and X on a row of the Character window do nothing, as before the mend",
            "speed " .. H.speed() .. ", a card open " .. tostring(P.card) .. ", a menu open " .. tostring(menu) .. ", " .. H.queue() .. " things to do, " .. H.where())
        if menu then m:hideAndChildren() end
        H.cardShut()
        ZEDQA_SPEED(1)
    end)
    H.openCard("353 B5 the game runs again,", true)
    step(5, function() need(F.focusWhere(RT.cw(), "charItemCard", function(x) return x.id == "name_row" end) ~= nil, "353 B5 set-up: the controller is on the card's name", H.where()) end)
    tap("A")
    waitFor(2, 120, function() local b = ZeD.Prompt.top(); return b ~= nil and QAPAD.jd.focus == b end, function(ok)
        if not need(ok, "353 B5 set-up: A on the card's name opens the name box, with the controller", H.where()) then return end
        local b = ZeD.Prompt.top()
        H.later("namebox", function() if not b._dead then b:answerCancel() end end)
        H.later("keyboard", function() if ZeD.Keyboard.isVisible() then ZeD.Keyboard.hide() end end)
    end)
    -- (paused as the pause key does it; before the mend no button did anything on the box: 1.1.9 and 1.2.5 have that fault)
    step(2, function() ZEDQA_SPEED(0) end)
    step(10, function() need(H.speed() == 0 and ZeD.Prompt.top() ~= nil and QAPAD.jd.focus == ZeD.Prompt.top(), "353 B5 set-up: the game is paused with the name box up", "speed " .. H.speed() .. ", " .. H.where()) end)
    tap("A")
    step(20, function()
        P.keys = ZeD.Keyboard.isVisible()
        if not Q.check(P.keys and QAPAD.jd.focus == ZeD.Keyboard.get(), "353 B5 the game paused, A on the name box's field opens the controller's keyboard", H.where()) then P.off = true end
    end)
    -- (by the code no button reaches the keyboard in a pause: its name is the game's, ISOnScreenKeyboard, and the mend asks for ZeD's)
    tap("B")
    step(20, function()
        Q.check(not ZeD.Keyboard.isVisible() and ZeD.Prompt.top() ~= nil and QAPAD.jd.focus == ZeD.Prompt.top(), "353 B5 the game still paused, B puts that keyboard away and the name box has the controller", H.where())
    end)
end)

-- ===================================================================== 353 B5: the belt in a paused game
-- (before the mend A on the belt's Pause key stopped the game and no button of the controller did anything after it, not even that key: on
-- 1.1.9 and 1.2.5 the second check on the belt fails and the rest of the part is left out)
part(function()
    local B = ZeD.Belt
    local function hud() return B.getHUD(S.pn) end
    local function spot(b) return b and { id = b.kind .. tostring(b.n or b.i or b.which or ""), x = b.x, y = b.y, w = b.w, h = b.h } or nil end
    local function at() local h = hud(); return h ~= nil and QAPAD.jd.focus == h and spot(h:_gpBox()) or nil end
    local function says() local b = at(); return H.where() .. ", the belt's mark on " .. (b and b.id or "nothing") .. ", speed " .. H.speed() end
    local function go(kind, n, what)
        H.walk(at, function() for _, b in ipairs(hud()._boxes or {}) do if b.kind == kind and (n == nil or b.n == n) then return spot(b) end end; return nil end,
            function(there, path) need(there, "353 B5 set-up: the D-pad reaches the belt's " .. what, path .. "; " .. says()) end)
    end
    local function take()
        waitFor(5, 300, function() local h = hud(); return not RT.isOpen() and h ~= nil and h._drawn and h:wanted() end, function(ok)
            if need(ok, "353 B5 set-up: the windows are shut and the belt is on the screen") then B.focus(S.pn) end   -- (what the Character wheel's Belt runs)
        end)
        step(5, function() need(at() ~= nil, "353 B5 set-up: the belt (by its own call) has the controller", says()) end)
    end
    local function pause()
        go("speed", 0, "Pause key")
        tap("A")
        step(10, function() need(H.speed() == 0 and at() ~= nil, "353 B5 set-up: the game is paused from the belt", says()) end)
    end
    local function toLight()
        dir("up")
        step(4, function()
            local g = hud()._gp
            local e = g and g.inList and g.list[g.row]
            if need(e and e.kind == "light", "353 B5 set-up: Up on the belt lands on his light in the list over it", says()) then P.lamp, P.lit = e.item, e.item:isActivated() end
        end)
        tap("A")
    end

    step(2, function()
        RT.pairShut()
        F.releaseFocus(S.pn)
        local it = RT.give("Base.HandTorch")
        if not need(it ~= nil, "353 B5 set-up: a flashlight") then return end
        S.p:setSecondaryHandItem(it)   -- (in his hand: from the belt's list a light in a hand is switched at once)
        H.later("belt", function()
            if H.speed() == 0 then ZEDQA_SPEED(1) end
            F.releaseFocus(S.pn)
            if hud() then hud():_leavePad() end
            if it:isActivated() then it:setActivated(false) end
            S.p:setSecondaryHandItem(S.hand2)
        end)
    end)

    -- the light's row, first with the game running: so that the same presses are known to switch it
    take()
    toLight()
    step(10, function() need(P.lamp:isActivated() ~= P.lit, "353 B5 set-up: with the game running A there switches the light", tostring(P.lamp:getDisplayName()) .. " on " .. tostring(P.lamp:isActivated())) end)
    take()
    go("speed", 0, "Pause key")
    tap("A")
    step(10, function() if not Q.check(H.speed() == 0, "353 B5 A on the belt's Pause key pauses the game", says()) then P.off = true end end)
    tap("A")
    step(10, function()
        if not Q.check(H.speed() > 0, "353 B5 A on the Pause key again runs the game again", says() .. ", the game takes this controller's presses while paused: " .. tostring(QAPAD.jd.activeWhilePaused == true)) then P.off = true end
    end)
    step(10, function()
        Q.check(not QAPAD.jd.activeWhilePaused, "353 B5 with the game running again nothing is left on: the next pause of the game's own holds the controller as it always did", "taken while paused: " .. tostring(QAPAD.jd.activeWhilePaused))
    end)
    pause()
    tap("Start")
    step(10, function()
        Q.check(H.speed() > 0 and at() ~= nil and not H.menuUp(), "353 B5 paused from the belt, the controller's Start runs the game again and the belt keeps the controller", says() .. ", the pause menu up " .. tostring(H.menuUp()))
        if H.speed() == 0 or at() == nil then P.off = true end
    end)
    pause()
    tap("B")
    step(10, function()
        Q.check(H.speed() == 0 and QAPAD.jd.focus == nil and at() == nil, "353 B5 paused from the belt, B leaves it and the game stays paused", says())
        ZEDQA_SPEED(1)
    end)
    take()
    pause()
    toLight()
    step(10, function()
        Q.check(P.lamp:isActivated() == P.lit, "353 C9 the game paused, A on the light in the belt's list does not switch it before the game runs again", tostring(P.lamp:getDisplayName()) .. " on before " .. tostring(P.lit) .. ", after " .. tostring(P.lamp:isActivated()))
        ZEDQA_SPEED(1)
        F.releaseFocus(S.pn)
        hud():_leavePad()
    end)
    take()
    pause()
    go("bag", nil, "bag button")
    tap("A")
    step(10, function()
        local win = RT.isOpen() and QAPAD.jd.focus == RT.cw()
        Q.check(win or at() ~= nil, "353 C1 the game paused and the windows shut, A on the belt's bag button: the windows open with the controller, or the belt keeps the controller's mark (without either no button does anything after it)",
            says() .. ", the windows open " .. tostring(RT.isOpen()))
    end)
end)

-- ===================================================================== put back
Q.mark()
Q.step(2, function()
    QAPAD.up()
    H.backAll()
    H.cardShut()
    H.padOff()
    ISTimedActionQueue.clear(S.p)
    S.p:setPrimaryHandItem(S.hand1)
    S.p:setSecondaryHandItem(S.hand2)
    if getGameSpeed() ~= 1 then ZEDQA_SPEED(1) end
end)
Q.step(20, function()
    if not RT.isOpen() then RT.pairOpen() end
end)
Q.step(20, function()
    if ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "ow_pad") end
    if not S.pairWas then RT.pairShut() end
end)
Q.start()
