-- ZeDUI/tools/qa/ow_pad2.lua  (Dec 23 2026, QA; tag ow_pad2): punch rows 228f and 264, in a car with the stand-in controller.
-- grep "ZEDQA ow_pad2".
-- One police car on the drag strip, him in the driver's seat. Four things open over the car: the radio up close, the siren
-- controller (228f), the seat pop-out and the seat picker (264). Each is opened three times, with the controller on the dash,
-- on the Character window and with the game; B shuts it. The controller must be back where it was, and a press of the D-pad
-- must move the mark there again.
-- The radio from the dash is opened by A on the dash's radio, as a player does. The rest are opened by what the vehicle wheel's
-- rows and the seat key run (ISVehicleMenu.onSignalDevice, onLightbar, onShowSeatUI); every B and every D-pad press is a press.
-- The seat picker (the window) only comes up for a car whose seats cannot be drawn as a cabin: ZeD.Seats.popToggle says so here.
-- zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first; what else stands in for the controller is told in ow_pad.lua.
-- Picture to look at: zqa_ow_pad2_dash.png (the radio shut, the controller's mark on the dash again).
if not (RT and QAPAD) then error("ow_pad2: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("ow_pad2")
Q.maxMs = 300000
Q.maySkip = {}
local F, D = RT.focus(), ZeD.Input.Detector
local S = { p = RT.p, pn = RT.pn, undo = {}, dead = false }
local P, H = { ok = true }, {}
function H.later(name, fn) S.undo[#S.undo + 1] = { name = name, fn = fn } end
function H.backAll()
    while #S.undo > 0 do
        local u = table.remove(S.undo)
        local ok, err = pcall(u.fn)
        if not ok then Q.check(false, "put back: " .. u.name, err) end
    end
end
local function part(fn, a, b)
    Q.step(2, function() QAPAD.up(); H.backAll(); P = { ok = not S.dead } end)
    fn(a, b)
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
local function tap(name) QAPAD.tap(step, name) end

-- ===================================================================== the controller, on and off (as ow_pad.lua)
function H.padOn()
    if not QAPAD.on() then return false end
    local g = { count = getControllerCount, there = isControllerConnected, button = JoypadButton, mouse = wasMouseActiveMoreRecentlyThanJoypad,
        paused = QAPAD.jd.activeWhilePaused, fresh = ZEDQA_FRESH_STOPS }
    S.g = g
    QAPAD.jd.activeWhilePaused = nil
    ZEDQA_FRESH_STOPS = nil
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

-- ===================================================================== the car, and where the controller is
function H.dash() return ZeD.Dashboard.getInstance(S.pn) end
function H.inCar() return S.v ~= nil and S.p:getVehicle() == S.v end
function H.up(w) return w ~= nil and w:isReallyVisible() end
function H.who(f)
    if f == nil then return "the game" end
    if f == H.dash() then return "the dash" end
    if f == RT.cw() then return "the Character window" end
    return tostring(f.Type or "something else")
end
-- the stop the mark is on, in words that change when it moves
function H.spot()
    local w = F.getFocusedWindow(S.pn)
    local e = w and F.getFocusedElement(w)
    if not e then return "nothing" end
    return (type(e.id) == "string" and e.id or "a stop") .. " at " .. math.floor(e.x or 0) .. "," .. math.floor(e.y or 0)
end

Q.step(1, function()
    ZEDQA_HOME("ow_pad2")
    S.pairWas = RT.isOpen()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    ZEDQA_CAR_WAIT("Base.CarLightsPolice", "ow_pad2", function(v)
        S.v = v
        S.key = ZEDQA_CAR_PREP(v)
        local ok, why = ZEDQA_CAR_ENTER(v, 0)
        if not ok then S.why = why end
        S.ready = true
    end, function(why) S.why = why or "no ready car"; S.ready = true end, 6000)
end)
Q.waitFor(5, 3600, function() return S.ready end, function() end)
Q.waitFor(10, 300, function() return not H.inCar() or H.up(H.dash()) end, function()
    if H.inCar() then
        local part = S.v:getPartById("Radio")
        if part and part:getInventoryItem() and part:getDeviceData() then S.radio = part end
    end
    local pad = H.inCar() and H.up(H.dash()) and H.padOn()
    S.dead = not pad
    Q.check(pad, "set-up: him in the driver's seat of a police car, ZeD's dash up, the stand-in controller in the place of controller 0", "in the car " .. tostring(H.inCar()) .. ", " .. tostring(S.why))
end)

-- ===================================================================== opened from three places, shut with B
S.THINGS = {
    { row = "228f", name = "the car radio", get = function() return ZeD.CarRadio.get(S.pn) end, open = function() ISVehicleMenu.onSignalDevice(S.p, S.radio) end,
        ready = function() return need(S.radio ~= nil, "228f set-up: the car has a radio") end, stop = "dash:radio" },
    { row = "228f", name = "the siren controller", get = function() return ZeD.Siren.get(S.pn) end, open = function() ISVehicleMenu.onLightbar(S.p) end },
    { row = "264", name = "the seat pop-out", get = function() return ZeD.Seats.getPopout(S.pn) end, open = function() ISVehicleMenu.onShowSeatUI(S.p, S.v) end },
    { row = "264", name = "the seat picker", get = function() return ZeD.Seats.get(S.pn) end, open = function() ISVehicleMenu.onShowSeatUI(S.p, S.v) end,
        ready = function()
            local was = ZeD.Seats.popToggle
            ZeD.Seats.popToggle = function() return false end
            H.later("seat picker", function() ZeD.Seats.popToggle = was end)
        end },
}
S.PLACES = {
    { name = "the dash", win = function() return H.dash() end, take = function() if RT.isOpen() then RT.pairShut() end; ZeD.Dashboard.takePad(S.p) end },
    { name = "the Character window", win = function() return RT.cw() end, take = function() RT.pairOpen() end, again = function() if RT.cw() then F.claimFocus(RT.cw()) end end },
    { name = "the game", win = function() return nil end, take = function() if RT.isOpen() then RT.pairShut() end; F.releaseFocus(S.pn) end },
}
local function round(t, from)
    local what = t.row .. " " .. t.name .. " opened from " .. from.name
    step(5, function()
        if not need(H.inCar(), what .. " set-up: he is still in the car") then return end
        H.later("shut", function() local w = t.get(); if H.up(w) then w:close() end end)
        if t.ready then t.ready() end
        from.take()
    end)
    waitFor(10, 240, function()
        if from.again then from.again() end
        return QAPAD.jd.focus == from.win() and (from.win() ~= nil or from.name == "the game") and (from.name == "the game" or H.spot() ~= "nothing")
    end, function(ok) need(ok, what .. " set-up: " .. from.name .. " has the controller", "it is with " .. H.who(QAPAD.jd.focus)) end)
    step(10, function()
        if t.stop and from.name == "the dash" and F.focusWhere(H.dash(), "dashControls", function(e) return e.id == t.stop end) then P.press = true
        else t.open() end
    end)
    step(5, function() if P.press then QAPAD.down("A") end end)
    step(5, function() QAPAD.up() end)
    waitFor(5, 240, function() local w = t.get(); return H.up(w) and QAPAD.jd.focus == w end, function(ok)
        need(ok, what .. " set-up: it comes up and takes the controller", "up " .. tostring(H.up(t.get())) .. ", the controller is with " .. H.who(QAPAD.jd.focus) .. (P.press and ", opened with A" or ""))
    end)
    step(20, function() end)
    tap("B")
    waitFor(2, 120, function() return not H.up(t.get()) end, function(ok) need(ok, what .. ": B shuts it", "the controller is with " .. H.who(QAPAD.jd.focus)) end)
    step(15, function()
        local now = QAPAD.jd.focus
        P.spot = H.spot()
        if not Q.check(now == from.win() and F.getFocusedWindow(S.pn) == from.win(), what .. ", shut with B: " .. from.name .. " has the controller again", "it is with " .. H.who(now) .. (P.press and ", opened with A on the dash" or "")) then P.off = true end
        if from.name == "the game" then P.off = true end   -- (no mark to move there)
    end)
    if t.stop and from.name == "the dash" then
        step(5, function() getCore():TakeFullScreenshot("zqa_ow_pad2_dash.png") end)
        step(40, function() end)
    end
    for _, d in ipairs({ "right", "down", "left" }) do
        step(2, function() if H.spot() == P.spot then QAPAD.dir(d) end end)
        step(4, function() QAPAD.up() end)
        step(8, function() end)
    end
    step(2, function() Q.check(H.spot() ~= P.spot, what .. ", shut with B: the D-pad moves the mark on " .. from.name .. " again", "from " .. P.spot .. " to " .. H.spot()) end)
end
for _, t in ipairs(S.THINGS) do for _, from in ipairs(S.PLACES) do part(round, t, from) end end

-- ===================================================================== put back
Q.mark()
Q.step(2, function()
    QAPAD.up()
    H.backAll()
    H.padOff()
    ISTimedActionQueue.clear(S.p)
    if S.v then ZEDQA_CAR_AWAY(S.v, S.key) end
    if getGameSpeed() ~= 1 then ZEDQA_SPEED(1) end
    if not RT.isOpen() then RT.pairOpen() end
end)
Q.step(30, function()
    if ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "ow_pad2") end
    if not S.pairWas then RT.pairShut() end
end)
Q.start()
