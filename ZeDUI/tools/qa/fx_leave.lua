-- ZeDUI/tools/qa/fx_leave.lua  (Dec 23 2026, QA; tag fx_leave): what reading 1.1.9 and 1.2.5 turned up, pressed in the game.
--   leave-1  a quick action set on the D-pad wheel after Options was left with Escape, Start, Discard or Apply is kept
--   leave-2  Escape at "restart the game to apply" goes on to the game when Apply was the answer to leaving
--   leave-3  the pause screen brought up by the keyboard with a window holding the controller: Start's question can be answered with it
--   ctl-1    an oven filled while its tab stays open: Down from its last control reads the list
-- zedqa_prelude.lua, rt_kit.lua, fx_pad.lua first. Puts back what it changes.
if not (RT and QAPAD) then error("fx_leave: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_leave")
Q.maxMs = 240000
local MM, P, F, Qc, ST = ZeD.MainMenu, QAPAD, RT.focus(), ZeD.QuickChords, ZeD.Stations
local S = { ok = true }
local C = "RB+R3"
local function part(what) Q.step(5, function() S.ok = S.dead ~= true end) end
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function opts() return MainScreen.instance.mainOptions end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function storm() return getCore():getOptionDisableLightningDuringStorms() == true end
local function words()
    local w, f = MM.pauseOpts, P.jd and P.jd.focus
    return "pause " .. tostring(up()) .. ", view " .. tostring(MM.pauseView) .. ", question " .. tostring(w and w.confirm) .. ", on " .. tostring(w and w.focusId)
        .. ", the controller is with " .. tostring(f and (f == MainScreen.instance and "the pause screen" or f.Type)) .. ", chords held " .. tostring(Qc.held())
end
local function find(name)
    for _, g in ipairs(opts().gameOptions.options) do if g.name == name then return g end end
    return nil
end
local function setOption(name, v)
    local g = find(name)
    if not g then return false end
    if g.control.selected ~= nil and type(v) == "number" then g.control.selected = v else g.control:setSelected(1, v) end
    opts().gameOptions.changed = true
    return true
end
local function pause(what, pad)
    if pad then P.tap(step, "Start") else step(5, esc) end
    waitFor(1, 200, up, function(ok) need(ok, what .. ": the pause screen is up", words()) end)
    step(20, function() end)
end
local function options(what, pad)
    pause(what, pad)
    step(1, function() MM.openOptions() end)
    waitFor(5, 200, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, what .. ": Options is up", words()) end)
    step(30, function() end)
end
local function away(what)
    waitFor(5, 150, function() return not up() end, function(ok) need(ok, what .. ": back in the game", words()) end)
    step(30, function() end)
end

Q.step(1, function()
    ZEDQA_HOME("fx_leave")
    S.was, S.st = RT.isOpen(), storm()
    S.path, S.words = Qc.get(C)
    S.def = Qc.isDefault(C)
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(30, function()
    if not (MM.pauseOpts and not up() and not Qc.held() and P.on()) then S.dead, S.ok = true, false; Q.check(false, "set-up: the pause windows, no hold and the stand-in controller", words()) end
end)

-- ===================================================================== leave-1: a quick action set after Options
-- the wheel's own call (D.assign), then the next pause, then what the chord is
local function chord(what)
    step(5, function() Qc.set(C, "character:3", { "Character", "Eat" }); S.held = Qc.held() end)
    pause(what)
    step(5, esc)
    away(what)
    step(1, function()
        local now = Qc.get(C)
        Q.check(now == "character:3" and not S.held, "leave-1 " .. what .. ": a quick action set on the wheel is kept", "after the next pause it is " .. tostring(now) .. ", held when it was set: " .. tostring(S.held))
        Qc.release()
        if S.def then Qc.reset(C) else Qc.set(C, S.path, S.words) end
    end)
end
part()
options("(guard) Back and Resume")
step(5, function() MM.pauseOpts:back() end)
step(20, esc)
away("Back and Resume")
chord("(guard) left with Back and Resume")
part()
options("Escape")
step(5, esc)
away("Escape")
chord("left with Escape, nothing changed")
part()
options("Start", true)
P.tap(step, "Start")
away("Start")
chord("left with Start, nothing changed")
part()
options("Discard")
step(1, function() setOption("disableLightningDuringStorms", not storm()) end)
step(5, esc)
step(10, function() if need(MM.pauseOpts.confirm == "back", "Discard: Escape asks", words()) then MM.pauseOpts:discard(); if up() and MM.pauseOpts.confirm then MM.pauseOpts:setConfirm(false) end end end)
step(20, function() if up() then esc() end end)
away("Discard")
chord("left with Escape and Discard")

-- ===================================================================== leave-2: the restart note
part()
options("the restart note", true)
step(1, function()
    local g = find("maxVehicleTextureSize")
    S.tex = getCore():getOptionMaxVehicleTextureSize()
    if need(g ~= nil, "the restart note: Max vehicle texture size is there") then setOption("maxVehicleTextureSize", S.tex == 1 and 2 or 1) end
end)
P.tap(step, "Start")
step(5, function() need(MM.pauseOpts.confirm == "back" and MM.pauseOpts.focusId == "confirm:apply", "the restart note: Start asks", words()) end)
P.tap(step, "A")
waitFor(2, 150, function() return MM.pauseOpts.confirm == "restart" end, function(ok) need(ok, "the restart note: it comes", words()) end)
step(5, function() getCore():TakeFullScreenshot("zqa_fx_leave_1_restart.png") end)
step(40, esc)
step(40, function()
    Q.check(not up(), "leave-2 Escape at the restart note goes on to the game", words() .. ", counted as changed: " .. tostring(MM.pauseOpts:changedCount()))
    if up() then
        MM.pauseOpts:setConfirm(false)
        opts().gameOptions.changed = false
        opts():toUI()
        MM.pauseOpts:snapshot()
        esc()
    end
end)
away("the restart note")
step(1, function() getCore():setOptionMaxVehicleTextureSize(S.tex); getCore():saveOptions(); opts():toUI(); opts().gameOptions.changed = false; Qc.release() end)

-- ===================================================================== leave-3: Start with the controller on a window behind
part()
step(5, function() RT.pairOpen() end)
step(60, function()
    ZeD.Input.Detector.setLockedMode("gamepad")
    F.claimFocus(RT.cw())
    P.jd.focus = RT.cw()
end)
step(10, function() need(P.jd.focus == RT.cw(), "a window behind: the Character window has the controller", words()) end)
options("a window behind")
step(1, function() S.now = storm(); setOption("disableLightningDuringStorms", not S.now) end)
P.tap(step, "Start")
step(10, function() need(up() and MM.pauseOpts.confirm == "back", "a window behind: Start asks", words()) end)
P.tapDir(step, "left")
P.tap(step, "A")
step(30, function()
    Q.check(not up() and storm() == S.now, "leave-3 Start's question is answered with the controller that asked it", words())
    if up() then
        MM.pauseOpts:setConfirm(false)
        opts():toUI()
        opts().gameOptions.changed = false
        MM.pauseOpts:snapshot()
        esc()
    end
end)
away("a window behind")
step(1, function() ZeD.Input.Detector.setLockedMode(nil); Qc.release() end)

-- ===================================================================== ctl-1: an oven filled with its tab open
part()
local function craft() return RT.ww()._craftState end
local function on() local e = F.getFocusedElement(RT.ww()); return e and e.id or nil end
local function first() F.focusWhere(RT.ww(), "worldTabContent", function() return true end) end
local function view() return RT.ww()._ovenView end
local function press(n)
    for _ = 1, n do step(4, function() RT.padDir("down", RT.ww()) end) end
end
step(2, function()
    local sq, spr
    local p = getPlayer()
    for _, o in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
        local t = getCell():getGridSquare(math.floor(p:getX()) + o[1], math.floor(p:getY()) + o[2], 0)
        if t and t:getFloor() and t:isFree(false) and not t:HasTree() and t:getSpecialObjects():size() == 0 then sq = t; break end
    end
    spr = getSprite("appliances_cooking_01_0")
    if not need(sq and spr, "the oven: a square and its picture") then return end
    local o = IsoStove.new(getCell(), sq, spr)
    o:createContainersFromSpriteProperties()
    sq:AddSpecialObject(o)
    S.oven, S.sq = o, sq
    RT.pairOpen()
    ST.open(p, o)
end)
waitFor(10, 600, function() return RT.ww()._activeTab == "craft" and craft() and view() ~= nil end, function(ok) need(ok, "the oven: it is in the Craft tab") end)
step(20, function()
    if not need(view().span <= 0.5, "the oven: empty, nothing to scroll", tostring(view().span)) then return end
    ZeD.Input.Detector.setLockedMode("gamepad")
    F.claimFocus(RT.ww())
    P.jd.focus = RT.ww()
    first()
end)
press(12)
step(5, function() S.last = on() end)
step(1, function() for _ = 1, 60 do S.oven:getContainer():AddItem("Base.Spoon") end end)
waitFor(5, 300, function() return view().span > 0.5 end, function(ok) need(ok, "the oven: 60 spoons later its list scrolls", tostring(view().span)) end)
step(30, function() S.pos = craft().scroll.scrollPos; first() end)
press(14)
step(10, function()
    Q.check(craft().scroll.scrollPos > S.pos + 0.01, "ctl-1 an oven filled with its tab open: Down reads the list", "the list was at " .. tostring(S.pos) .. " and is at " .. tostring(craft().scroll.scrollPos) .. ", on " .. tostring(on()))
    RT.worldTab("loot")
end)
step(30, function() ST.open(getPlayer(), S.oven) end)
waitFor(10, 600, function() return RT.ww()._activeTab == "craft" and view().span > 0.5 end, function(ok) need(ok, "the oven again: full, in the Craft tab") end)
step(30, function() craft().scroll:setScrollPos(0); first() end)
press(20)
step(10, function() Q.check(craft().scroll.scrollPos > 0.01, "ctl-1 (guard) the tab opened again: Down reads the list", "the list is at " .. tostring(craft().scroll.scrollPos) .. ", on " .. tostring(on())) end)

Q.mark()
Q.step(5, function()
    P.up()
    if up() then
        if MM.pauseOpts.confirm then MM.pauseOpts:setConfirm(false) end
        opts():toUI()
        opts().gameOptions.changed = false
        MM.pauseOpts:snapshot()
        esc()
    end
    if S.oven then
        ST.unbind(getPlayer())
        S.oven:getContainer():removeAllItems()
        S.sq:transmitRemoveItemFromSquare(S.oven)
        RT.worldTab("loot")
    end
end)
Q.step(20, function()
    P.off()
    ZeD.Input.Detector.setLockedMode(nil)
    if S.tex then getCore():setOptionMaxVehicleTextureSize(S.tex) end
    getCore():setOptionDisableLightningDuringStorms(S.st)
    getCore():saveOptions()
    opts():toUI()
    opts().gameOptions.changed = false
    Qc.release()
    if S.def then Qc.reset(C) else Qc.set(C, S.path, S.words) end
    Q.check(not up() and storm() == S.st and JoypadState.players[1] == nil and Qc.get(C) == S.path, "put back: no pause, the settings, the quick action and no controller", words())
    if S.was then RT.pairOpen() else RT.pairShut() end
end)
Q.start()
