-- ZeDUI/tools/qa/zedqa_closebox.lua  (Dec 1 2026, QA; tag cbx): IN GAME WITH ZeD (and This Is Your Life, for its
-- journal book), on the throwaway save Saves/Sandbox/ZeD-Shots-TiylZed (tiyl_book_run.ps1 -Check zedqa_closebox.lua
-- -CheckTag cbx). Build 63f45cbb1: a System 7 close box on every surface that pops out as its own thing
-- (AtomExtensions popClose*). For each surface: the box is drawn on it (its rect kept on the panel), inside the panel
-- and at its top-left; a press and a release on the box close it; a press on it and a release off it do not; B (where
-- the surface takes the pad) and Escape still close it. The radio's face also: a saved dragged place is where it opens.
-- Surfaces: the car radio up close, the siren controller, the seat pop-out (a police car on the drag strip, removed
-- after); a radio's face popped out (Base.RadioRed in hand, taken back after); the Survival Guide book; the This Is
-- Your Life journal book. Pictures cbx_<size>_NN_<what>.png. grep "ZEDQA cbx".
local TAG = "cbx"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SW = getCore():getScreenWidth()
local SZ = (SW >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("cbx_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local p = getPlayer()
local pn = 0
local function vis(o) local v = false; pcall(function() v = o ~= nil and o:isReallyVisible() end); return v end
local function pauseUp() local up = false; pcall(function() up = MainScreen.instance and MainScreen.instance:isVisible() end); return up end
local function escape() pcall(function() ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end) end
local function unpause() if pauseUp() then escape() end end

-- the close box checks for one surface. open(): brings it up; get(): the panel; pad: true when B is tried
local function surface(name, open, get, pad)
    step(5, function() S.cur = name; pcall(open) end)
    -- (Dec 2 2026: the box is drawn from the surface's third drawn frame on (AtomExtensions popCloseDraw, _popCloseN);
    -- the first picture is taken then, the moment a player first sees the box, and a second one a second later)
    waitFor(240, function() local w = get(); return vis(w) and w._popClose ~= nil and (w._popCloseN or 0) >= 3 end, function(to)
        local w = get()
        S.skip = not check(not to, name .. ": it opens and draws its close box", tostring(w and w.Type) .. ", drawn frames " .. tostring(w and w._popCloseN))
        if S.skip then return end
        local r = w._popClose
        local inside = r.x >= 0 and r.y >= 0 and r.x + r.w <= w:getWidth() and r.y + r.h <= w:getHeight()
        check(inside, name .. ": the box is inside the panel", string.format("box %d,%d %dx%d on a %dx%d panel", r.x, r.y, r.w, r.h, w:getWidth(), w:getHeight()))
        -- (a book's panel is the whole screen, the book in its middle: there the box is in the upper-left quarter, at the
        -- book's own corner, which the pictures show)
        local full = w:getWidth() >= getCore():getScreenWidth() * 0.9
        local fx, fy = full and 0.5 or 0.25, full and 0.5 or 0.25
        check(r.x <= w:getWidth() * fx and r.y <= w:getHeight() * fy, name .. ": at the top-left" .. (full and " (of the book on its full-screen panel)" or ""), string.format("%d,%d", r.x, r.y))
        say(name .. " on screen at " .. string.format("%d,%d", w:getAbsoluteX() + r.x, w:getAbsoluteY() + r.y))
        shot(name:gsub("[^%w]+", "_"):lower())
    end)
    step(60, function()
        if S.skip then return end
        shot(name:gsub("[^%w]+", "_"):lower() .. "_later")
    end)
    -- a press on the box and a release off it: nothing
    step(5, function()
        if S.skip then return end
        local w = get(); local r = w._popClose
        w:onMouseDown(r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2))
        if w.onMouseUpOutside then w:onMouseUpOutside(-40, -40) else w:onMouseUp(-40, -40) end
    end)
    step(10, function()
        if S.skip then return end
        check(vis(get()), name .. ": a press on the box let go off it does not close")
    end)
    -- a press and a release on the box: closes
    step(5, function()
        if S.skip then return end
        local w = get(); local r = w._popClose
        local cx, cy = r.x + math.floor(r.w / 2), r.y + math.floor(r.h / 2)
        w:onMouseDown(cx, cy)
        w:onMouseUp(cx, cy)
    end)
    step(15, function()
        if S.skip then return end
        check(not vis(get()) and not pauseUp(), name .. ": a press and a release on the box close it")
        unpause()
    end)
    -- B (the surface's own pad handler)
    if pad then
        step(5, function() if not S.skip then pcall(open) end end)
        step(30, function()
            if S.skip then return end
            local w = get()
            if not vis(w) then check(false, name .. ": opens again for B"); return end
            S.jd = JoypadState.players[pn + 1] or { player = pn, id = 0 }
            pcall(function() w:onJoypadDown(Joypad.BButton, S.jd) end)
        end)
        step(15, function()
            if S.skip then return end
            check(not vis(get()), name .. ": B still closes it")
            unpause()
        end)
    end
    -- Escape (the game's key handler, ZeD's in front)
    step(5, function() if not S.skip then pcall(open) end end)
    step(30, function()
        if S.skip then return end
        if not vis(get()) then check(false, name .. ": opens again for Escape"); return end
        escape()
    end)
    step(20, function()
        if S.skip then return end
        local pu = pauseUp()
        check(not vis(get()) and not pu, name .. ": Escape still closes it, no pause menu", "open " .. tostring(vis(get())) .. ", pause " .. tostring(pu))
        if pu then escape() end
        pcall(function() local w = get(); if vis(w) then w:close() end end)
    end)
end

-- ---------------------------------------------------------------------------
step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is the throwaway copy", tostring(w))
    check(ZeD.Atoms and ZeD.Atoms.popCloseDraw ~= nil, "the close box atom is there (AtomExtensions popClose*)")
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    pcall(function() S.styleWas = ZeD.Settings.lookStyleOption:getValue() end)
    pcall(function() ZeD.Settings.lookStyleOption:setValue(1) end)   -- (Full: the cabin pop-out, the books)
end)

-- THE CAR ----------------------------------------------------------------------
step(5, function()
    if not (ZEDQA_CAR_WAIT and ZEDQA_CAR_PREP and ZEDQA_CAR_ENTER) then S.carWhy = "the prelude's car helpers are not loaded"; return end
    ZEDQA_CAR_WAIT("Base.CarLightsPolice", TAG, function(v)
        S.v = v
        S.key = ZEDQA_CAR_PREP(v)
        local ok, why = ZEDQA_CAR_ENTER(v, 0)
        if not ok then S.carWhy = why end
        S.carReady = true
    end, function(why) S.carWhy = why or "no ready car" end, 6000)
end)
waitFor(3600, function() return S.carReady or S.carWhy ~= nil end, function()
    S.inCar = S.v ~= nil and p:getVehicle() == S.v
    check(S.inCar, "a police car beside the character, the character in the driver's seat", tostring(S.carWhy))
    pcall(function() S.radioPart = S.v:getPartById("Radio") end)
end)
surface("the car radio up close",
    function() if S.inCar then ISVehicleMenu.onSignalDevice(p, S.radioPart) end end,
    function() local r = nil; pcall(function() r = ZeD.CarRadio.get(pn) end); return r end, true)
surface("the siren controller",
    function() if S.inCar then ISTimedActionQueue.add(ISLightbarUITimedAction:new(p)) end end,
    function() local r = nil; pcall(function() r = ZeD.Siren.get(pn) end); return r end, true)
surface("the seat pop-out",
    function() if S.inCar then ISVehicleMenu.onShowSeatUI(p, S.v) end end,
    function() local r = nil; pcall(function() r = ZeD.Seats.getPopout(pn) end); return r end, false)
step(20, function()
    if S.v and ZEDQA_CAR_AWAY then pcall(ZEDQA_CAR_AWAY, S.v, S.key) end
end)
waitFor(600, function() return p:getVehicle() == nil end, function(to)
    check(not to, "out of the car, the car taken away")
end)

-- A RADIO'S FACE POPPED OUT ------------------------------------------------------
step(10, function()
    pcall(function() S.radio = p:getInventory():AddItem("Base.RadioRed") end)
    pcall(function() S.posWas = p:getModData().ZeD_TwoWayFull; p:getModData().ZeD_TwoWayFull = nil end)
end)
surface("the radio's face popped out",
    function() ZeD.TwoWayFull.open(p, S.radio, nil) end,
    function() local v = nil; pcall(function() v = ZeD.TwoWayFull.views[pn] end); return v end, true)
-- a saved dragged place: where it opens, the box with it
step(5, function()
    pcall(function() p:getModData().ZeD_TwoWayFull = { x = 200, y = 150 } end)
    pcall(function() ZeD.TwoWayFull.open(p, S.radio, nil) end)
end)
step(30, function()
    local v = ZeD.TwoWayFull.views[pn]
    local sc = (ZeD.T and ZeD.T.scale) or 1
    local ex, ey = math.floor(200 * sc + 0.5), math.floor(150 * sc + 0.5)
    check(vis(v) and math.abs(v:getX() - ex) <= 1 and math.abs(v:getY() - ey) <= 1, "the radio's face opens at its saved dragged place (the panel's top-left, the box on it)",
        v and string.format("at %d,%d, saved %d,%d", v:getX(), v:getY(), ex, ey))
    local r = v and v._popClose
    say("saved place: box at " .. tostring(r and (v:getX() + r.x) .. "," .. (v:getY() + r.y)) .. ", the face " .. tostring(ZeD.Atoms.popCloseLid()) .. " px lower (the lid)")
    shot("radio_face_saved_place")
    pcall(function() ZeD.TwoWayFull.close(pn) end)
    pcall(function() p:getModData().ZeD_TwoWayFull = S.posWas end)
    if S.radio then pcall(function() p:getInventory():Remove(S.radio) end) end
end)

-- THE BOOKS ------------------------------------------------------------------------
surface("the Survival Guide book",
    function() ZeD.GuideBook.open(pn) end,
    function() return ZeD.GuideBook.books and ZeD.GuideBook.books[pn] end, true)
surface("the This Is Your Life journal",
    function() ZeD.TIYLJournal.openBook(pn) end,
    function() local J = ZeD.TIYLJournal; return J and J.books and J.books[pn] end, true)

step(10, function()
    pcall(function() ZeD.Settings.lookStyleOption:setValue(S.styleWas or 1) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    unpause()
end)

local frames, fin, waited = 0, 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            local to = not (okc and done)
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn, to)
            if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
