-- ZeDUI/tools/qa/fx_pad.lua  (Dec 23 2026, QA): a stand-in controller, for fx_start.lua, fx_five.lua, fx_leave.lua and
-- mp_sbxpad.lua. One that is plugged in is left out while it is on (no script can press its buttons).
--  It only defines QAPAD; run it before them, after rt_kit.lua. grep "ZEDQA fxp".
-- The game asks a controller's buttons once a frame (JoypadControllerData:update) and presses by itself what went down. The
-- stand-in answers those questions for controller 0 alone, so a press takes the game's own road from there: onPressButton,
-- onPauseButtonPressed, the window that has the controller. What it can't show: the driver below that, and the game's own walking.
--   QAPAD.on() / QAPAD.off()          controller 0 is there and is player 1's / gone, everything as it was
--   QAPAD.down("Start") / QAPAD.up()  a button held / every button, direction and trigger let go
--   QAPAD.dir("left")                 the D-pad held that way
--   QAPAD.axis(5, 1)                  an axis (0 and 1 the left stick, 4 and 5 the triggers)
if not RT then error("fx_pad: rt_kit.lua first") end
local P = { held = {}, dirs = {}, ax = {}, index = {}, n = 0 }
QAPAD = P
local NAMES = { A = Joypad.AButton, B = Joypad.BButton, X = Joypad.XButton, Y = Joypad.YButton, Start = Joypad.Start, Back = Joypad.Back,
    LB = Joypad.LBumper, RB = Joypad.RBumper }
for i = 0, 14 do
    local ok, b = pcall(JoypadButton.fromIndex, i)
    if ok and b ~= nil then
        P.n = i + 1
        for name, want in pairs(NAMES) do if want == b then P.index[name] = i end end
    end
end

function P.on()
    if P.was then return true end
    local c, jd = JoypadState.controllers[0], JoypadState.joypads[1]
    if not (c and jd) or c.joypad or JoypadState.players[1] or P.index.Start == nil then return false end   -- (someone plays with one already: not this one's place)
    P.was = { count = getButtonCount, isDown = JoypadButton.isButtonDown, up = isJoypadUp, down = isJoypadDown, left = isJoypadLeft, right = isJoypadRight,
        axis = getControllerAxisValue, connected = c.connected, pressed = c.pressed, wasPressed = c.wasPressed, player = jd.player, active = jd.isActive, menu = jd.inMainMenu }
    local W = P.was
    getButtonCount = function(id) if id == 0 then return P.n end; return W.count(id) end
    JoypadButton.isButtonDown = function(id, i) if id == 0 then return P.held[i] == true end; return W.isDown(id, i) end
    isJoypadUp = function(id) if id == 0 then return P.dirs.up == true end; return W.up(id) end
    isJoypadDown = function(id) if id == 0 then return P.dirs.down == true end; return W.down(id) end
    isJoypadLeft = function(id) if id == 0 then return P.dirs.left == true end; return W.left(id) end
    isJoypadRight = function(id) if id == 0 then return P.dirs.right == true end; return W.right(id) end
    getControllerAxisValue = function(id, a) if id == 0 then return P.ax[a] or 0 end; return W.axis(id, a) end
    c.pressed, c.wasPressed = {}, {}
    for i = 0, P.n - 1 do c.pressed[i] = false end
    P.up()
    c:setJoypad(jd)
    jd.player = 0
    jd:setActive(true)
    JoypadState.players[1] = jd
    c.connected = true
    P.c, P.jd = c, jd
    return true
end

function P.off()
    local W = P.was
    if not W then return end
    P.was = nil
    P.up()
    P.c.connected = W.connected
    P.jd.focus, P.jd.lastfocus = nil, nil
    P.jd:clearController()
    P.jd.player, P.jd.inMainMenu = W.player, W.menu
    P.jd:setActive(W.active)
    JoypadState.players[1] = nil
    P.c.pressed, P.c.wasPressed = W.pressed, W.wasPressed
    getButtonCount, JoypadButton.isButtonDown = W.count, W.isDown
    isJoypadUp, isJoypadDown, isJoypadLeft, isJoypadRight = W.up, W.down, W.left, W.right
    getControllerAxisValue = W.axis
end

function P.down(name) P.held[P.index[name] or -1] = true end
function P.dir(d) P.dirs[d] = true end
function P.axis(a, v) P.ax[a] = v end
function P.up() P.held, P.dirs, P.ax = {}, {}, {} end

-- the presses as steps of a script's queue: held a few frames, let go, a few frames of quiet
function P.tap(step, name)
    step(2, function() P.down(name) end)
    step(5, function() P.up() end)
    step(8, function() end)
end
function P.tapDir(step, d)
    step(2, function() P.dir(d) end)
    step(4, function() P.up() end)
    step(8, function() end)
end
local function done()
    Events.OnPreUIDraw.Remove(done)
    print("ZEDQA fxp ready: " .. P.n .. " buttons, Start is " .. tostring(P.index.Start) .. ", A is " .. tostring(P.index.A))
    print("ZEDQA fxp DONE")
end
Events.OnPreUIDraw.Add(done)
