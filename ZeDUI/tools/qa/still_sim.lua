-- ZeDUI/tools/qa/still_sim.lua  (1.2, Dec 22 2026): DrawTape.lua's panels at rest (DT.still), no game running.
--   REST    drawn twice the same, a panel's calls are played for a while, the same calls in the same order, then it is
--           drawn for real again and compared; a longer rest each time it was the same
--   CHANGE  a change shows at the next look; one that goes on changing is drawn for real, as before
--   NOW     for real at once: the pointer on it, a press on the interface, a key, the controller while a window has it,
--           anything its caller names, its size, theme, see-through and accent
--   WORLD   not for a press on the world, a walking key or a mouse button told of as a key
--   SAFE    a call it does not know, a draw that failed, a panel hooked by someone, outside the redraw, split view
--   WINDOW  its surfaces' claims and its clips are made again; at most DT.LOOKS real draws a redraw
-- Run from the repo root:  lua51 ZeDUI/tools/qa/still_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]still_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
function require() end
local NOW, DOWN, PLAYERS = 100000, {}, 1
getTimestampMs = function() return NOW end
isMouseButtonDown = function(b) return DOWN[b] == true end
getNumActivePlayers = function() return PLAYERS end
local KEYNAMES = { [17] = "Forward", [30] = "Left", [42] = "Run", [57] = "Crouch" }
getCore = function() return { isKey = function(_, name, key) return KEYNAMES[key] == name end } end
Events = {}
local EV = {}
for _, n in ipairs({ "OnKeyPressed", "OnKeyStartPressed", "OnMouseDown", "OnRightMouseDown", "OnPreUIDraw", "OnPostUIDraw" }) do
    EV[n] = {}
    Events[n] = { Add = function(f) table.insert(EV[n], f) end }
end
local function fire(n, ...) for _, f in ipairs(EV[n]) do f(...) end end
ISUIElement = { setStencilRect = function(s, ...) return s.javaObject:setStencilRect(...) end,
    clearStencilRect = function(s) return s.javaObject:clearStencilRect() end }
ZeD = { T = { name = "dark" } }
assert(loadfile(ROOT .. "42/media/lua/client/ZeD/ZeD_Surface.lua"))()
assert(loadfile(ROOT .. "42/media/lua/client/ZeD/DrawTape.lua"))()
local DT = ZeD.DrawTape

local out = {}
local function java(name0, st)
    return setmetatable({ getAbsoluteX = function() return st.ax or 0 end, getAbsoluteY = function() return st.ay or 0 end,
        getXScroll = function() return 0 end, getYScroll = function() return 0 end }, { __index = function(_, name)
        return function(_, ...)
            local t = {}
            for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
            out[#out + 1] = name0 .. "." .. name .. " " .. table.concat(t, " ")
        end
    end })
end
local Panel = { drawText = function() end, drawTextRight = function() end }
Panel.__index = Panel
function Panel:isMouseOver() return self.over == true end
function Panel:getMouseX() return self.over == true and 5 or -1 end
function Panel:getMouseY() return self.over == true and 5 or -1 end
function Panel:getX() return self.x end
function Panel:getY() return self.y end
function Panel:getWidth() return self.w end
function Panel:getHeight() return self.h end
function Panel:getAbsoluteX() return (self.parent and self.parent:getAbsoluteX() or 0) + self.x end
function Panel:getAbsoluteY() return (self.parent and self.parent:getAbsoluteY() or 0) + self.y end
function Panel:drawRect(x, y, w, h, a, r, g, b) self.javaObject:DrawTextureScaledColor(nil, x, y, w, h, r, g, b, a) end
function Panel:setStencilRect(x, y, w, h) return ISUIElement.setStencilRect(self, x, y, w, h) end
function Panel:clearStencilRect() return ISUIElement.clearStencilRect(self) end
local function new(name, parent)
    local p = setmetatable({ x = 10, y = 20, w = 100, h = 200, name = name, parent = parent }, Panel)
    p.javaObject = java(name, p)
    p.own = p.javaObject
    return p
end

-- a redraw: every panel's draw asked for, between the two events
local function frame(ms, f)
    NOW = NOW + ms
    out = {}
    fire("OnPreUIDraw")
    f()
    fire("OnPostUIDraw")
    return table.concat(out, "\n")
end
local value, real = 1, 0
local function draw(p)
    real = real + 1
    local jo = p.javaObject
    jo:DrawTextureScaledColor(nil, 0, 0, 10, 10, .1, .2, .3, 1)
    jo:DrawText("F1", "Axe " .. value, 5, 6, .5, .6, .7, 1)
    jo:DrawText("F1", "Big", 5, 6, 1.75, .5, .6, .7, 1)
    jo:DrawTextureScaledAspect("icon", 8, 9, 16, 16, 1, 1, 1, .5)
    jo:DrawTextureScaled("plain", 1, 2, 3, 4, .8)
    jo:DrawSubTextureRGBA("sheet", 1, 2, 3, 4, 70, 6, 8, 9, .1, .2, .3, 1)
    jo:DrawTextureColor("tex", 7, 7, 1, 1, 1, 1)
    jo:DrawTexture("tex", 3, 4, 1)
    jo:DrawTextureScaledUniform("tex", 3, 4, 2, 1, 1, 1, 1)
    jo:DrawTextRight("F2", "9", 90, 4, 1, 1, 1, 1)
    jo:DrawTextCentre("F2", "mid", 50, 4, 1, 1, 1, 1)
    p:setStencilRect(0, 10, 50, 50)
    jo:DrawText("F1", "cut", 5, 40, .5, .6, .7, 1)
    p:clearStencilRect()
end
local A = new("A")
local function still(...) local t = { ... }; return function() DT.still(A, "x", draw, unpack(t, 1, 10)) end end

-- REST
local want = frame(16, function() draw(A) end)
real = 0
check("REST the first draw is real", frame(16, still()) == want and real == 1, real)
check("REST the second too, compared", frame(16, still()) == want and real == 2, real)
local seen = {}
for i = 1, 3 do seen[i] = frame(16, still()) == want end
check("REST then its calls are played, the same in the same order", seen[1] and seen[2] and seen[3] and real == 2, real)
check("REST its own Java object is back after each", A.javaObject == A.own)
local function rests()   -- how long it is played until the next real draw
    local r0, t = real, 0
    while real == r0 and t < 2000 do t = t + 5; frame(5, still()) end
    return t
end
rests()
local r2, r3, r4 = rests(), rests(), rests()
check("REST a longer rest when it was the same again", r2 >= 115 and r2 <= 165, r2)
check("REST ... 200 ms at most, and its own spread", r3 >= 195 and r3 <= 245 and r4 >= 195 and r4 <= 245, r3 .. " " .. r4)
frame(5, still(50))
frame(400, still(50)); frame(16, still(50))
check("REST most: no longer than its caller says", rests() <= 95)

-- CHANGE
frame(400, still()); frame(16, still()); frame(16, still())
value = 2
local late = 0
while not string.find(frame(5, still()), "Axe 2", 1, true) and late < 1000 do late = late + 5 end
check("CHANGE it shows at the next look", late <= 105, late)
real = 0
for i = 1, 40 do value = 10 + i; frame(16, still()) end
check("CHANGE one that goes on changing is drawn for real every time", real == 40, real)
value = 3
frame(300, still())
real = 0
for i = 1, 12 do frame(16, still()) end
check("CHANGE at rest again it is played again", real <= 4, real)

-- NOW
local function rested(...)       -- it rests, whatever came before
    DOWN = {}
    NOW = NOW + 400
    for i = 1, 3 do frame(16, still(...)) end
    real = 0
    frame(16, still(...))
    return real == 0
end
check("NOW (at rest)", rested())
A.over = true; frame(16, still()); check("NOW the pointer on it", real == 1); A.over = nil
check("NOW (at rest)", rested())
frame(16, still(nil, true)); check("NOW the pointer on it, as its caller says", real == 1)
check("NOW (at rest)", rested())
A.over = true; frame(16, still(nil, false)); check("NOW its caller says not, though the pointer is over the panel", real == 0); A.over = nil
check("NOW (at rest)", rested())
DOWN[0] = true; frame(16, still()); check("NOW a press on the interface", real == 1)
DOWN[0] = nil; frame(100, still()); check("NOW ... and a little after it", real == 2)
check("NOW (at rest)", rested())
DOWN[1] = true; frame(16, still()); check("NOW a right press on the interface", real == 1)
check("NOW (at rest)", rested())
fire("OnKeyStartPressed", 23); frame(16, still()); check("NOW a key going down", real == 1)
check("NOW (at rest)", rested())
fire("OnKeyPressed", 23); frame(16, still()); check("NOW a key let go", real == 1)
check("NOW (at rest)", rested())
ZeD.Input = { Detector = { padMs = NOW + 16 }, Focus = { getFocusedWindow = function() return nil end } }
frame(16, still()); check("NOW the controller plays the world: nothing", real == 0)
ZeD.Input.Focus.getFocusedWindow = function() return A end
ZeD.Input.Detector.padMs = NOW + 16
frame(16, still()); check("NOW the controller in a window", real == 1)
ZeD.Input.Detector.padMs = 0
frame(400, still()); for i = 1, 4 do frame(16, still()) end
real = 0; frame(16, still())
check("NOW its mark in the panel's window: for real in every redraw", real == 1)
ZeD.Input.Focus.cuesVisible = function() return false end
real = 0; frame(16, still()); frame(200, still()); for i = 1, 3 do frame(16, still()) end
real = 0; frame(16, still())
check("NOW the mouse in use again: at rest though the window keeps the controller", real == 0, real)
ZeD.Input.Focus.cuesVisible = nil
real = 0; frame(16, function() DT.still(A, "x", draw, nil, false) end)
check("NOW the mark comes back: all for real at once, also a part that shows none", real == 1, real)
frame(200, function() DT.still(A, "x", draw, nil, false) end); for i = 1, 3 do frame(16, function() DT.still(A, "x", draw, nil, false) end) end
real = 0; frame(16, function() DT.still(A, "x", draw, nil, false) end)
check("NOW ... and that part rests while the mark stays", real == 0, real)
ZeD.Input = nil
frame(16, still())
check("NOW (at rest)", rested(nil, nil, "a", 1))
frame(16, still(nil, nil, "a", 2)); check("NOW a value its caller names", real == 1)
check("NOW (at rest)", rested(nil, nil, "a", 1))
frame(16, still(nil, nil, false)); check("NOW false: for real now", real == 1)
for _, k in ipairs({ "w", "h" }) do
    check("NOW (at rest)", rested())
    A[k] = A[k] + 5; frame(16, still()); check("NOW its size (" .. k .. ")", real == 1)
end
check("NOW (at rest)", rested())
ZeD.T = { name = "light" }; frame(16, still()); check("NOW the theme", real == 1)
check("NOW (at rest)", rested())
NOW = NOW + 400; frame(16, still()); check("NOW not drawn for a while", real == 1)
check("NOW (at rest)", rested())
DT.wake(50); frame(16, still()); check("NOW a change its maker knows of", real == 1)

-- WORLD
check("WORLD (at rest)", rested())
DOWN[0] = true; fire("OnMouseDown", 1, 2); fire("OnKeyStartPressed", 10000)
frame(5, still()); check("WORLD a press on the world leaves it at rest", real == 0)
DOWN[0] = nil; fire("OnKeyPressed", 10000); frame(5, still()); check("WORLD ... and its end", real == 0)
DOWN[0] = true; frame(5, still()); check("WORLD the next press is the interface's again", real == 1)
check("WORLD (at rest)", rested())
DOWN[1] = true; fire("OnRightMouseDown", 1, 2); frame(5, still()); check("WORLD aiming with the right button", real == 0)
check("WORLD (at rest)", rested())
for k in pairs(KEYNAMES) do fire("OnKeyStartPressed", k); fire("OnKeyPressed", k) end
frame(5, still()); check("WORLD the walking keys", real == 0)

-- SAFE
check("SAFE (at rest)", rested())
real = 0
NOW = NOW + 16; out = {}; DT.still(A, "x", draw)
check("SAFE outside the redraw it is drawn for real", real == 1 and table.concat(out, "\n") ~= "")
check("SAFE (at rest)", rested())
PLAYERS = 2; frame(16, still()); check("SAFE split view: for real", real == 1); PLAYERS = 1
check("SAFE (at rest)", rested())
A.drawText = function() end; frame(16, still()); check("SAFE someone's own drawText on it: for real", real == 1); A.drawText = nil
local odd = function(p) real = real + 1; p.javaObject:DrawSomethingElse(1, 2) end
real = 0
for i = 1, 20 do frame(16, function() DT.still(A, "odd", odd) end) end
check("SAFE a call it does not know: always for real, and it goes through", real == 20 and out[1] == "A.DrawSomethingElse 1 2", real .. " " .. tostring(out[1]))
check("SAFE ... its name is kept", DT.stillBad == "DrawSomethingElse", DT.stillBad)
real = 0
frame(2100, function() DT.still(A, "odd", draw) end); frame(16, function() DT.still(A, "odd", draw) end); frame(16, function() DT.still(A, "odd", draw) end)
check("SAFE ... it is tried again after two seconds", real == 2, real)
local broken = function(p) p.javaObject:DrawTexture("t", 1, 1, 1); error("no") end
frame(16, function() pcall(DT.still, A, "bad", broken) end)
check("SAFE a draw that failed: its own Java object is back when the redraw ends", A.javaObject == A.own)
frame(16, function() pcall(DT.still, A, "bad", broken); real = 0; DT.still(A, "bad", draw); check("SAFE ... or at the next draw", real == 1) end)
local B = new("B")
real = 0
frame(16, function() DT.still(A, "outer", function(p) draw(p); DT.still(B, "inner", draw) end) end)
check("SAFE a panel drawn inside another's look is drawn for real", real == 2 and B.javaObject == B.own, real)
DT.off = true; check("SAFE the switch", not rested()); DT.off = false

-- parts' tapes and a whole list's inside a panel at rest: the calls are noted once
local C, parts = new("C"), 0
local function withParts(p)
    parts = parts + 1
    local s = DT.sheet(p, "s", 1, 2)
    local tp = DT.get(s, "row")
    if tp then DT.play(p, tp, 30) else
        DT.start(p, 30); p.javaObject:DrawText("F1", "row", 5, 34, 1, 1, 1, 1); DT.stop(s, "row")
    end
    if DT.wholeStart(p) then p.javaObject:DrawText("F1", "list", 5, 60, 1, 1, 1, 1); DT.wholeStop(s, "whole") end
end
local w1 = frame(16, function() withParts(C) end)
frame(400, function() DT.still(C, "c", withParts) end)
frame(16, function() DT.still(C, "c", withParts) end)
parts = 0
local w2 = frame(16, function() DT.still(C, "c", withParts) end)
check("SAFE with parts' tapes and a whole list inside: played, each call once", w1 == w2 and parts == 0, w2 .. " / " .. parts)
check("SAFE ... and the panel is whole", C.javaObject == C.own)

-- WINDOW
local W = new("W"); W.x, W.y, W.w, W.h, W.isZeDWindow = 0, 0, 500, 500, true
local P = new("P", W)
local nP = 0
local function band(p) nP = nP + 1; ZeD.Surface.fill(p, 0, 5, 40, 10, "surf2") end
ZeD.T.surf2, ZeD.T.surf1 = { r = 1, g = 1, b = 1, a = .6 }, { r = 0, g = 0, b = 0, a = .6 }
local function window(ms, f)
    return frame(ms, function() ZeD.Surface.beginFrame(W); f(); end)
end
local function claims()
    local c, t = W._srfCur, {}
    for i = 1, c.n * 4 do t[i] = c[i] end
    return c.n .. ": " .. table.concat(t, ",")
end
for i = 1, 4 do window(16, function() DT.still(P, "p", band) end) end
nP = 0
window(16, function() DT.still(P, "p", band) end)
check("WINDOW its claim is made again while it is played", nP == 0 and claims() == "1: 10,25,50,35", nP .. " " .. claims())
P.x = 60
window(16, function() DT.still(P, "p", band) end)
check("WINDOW moved in its window: for real, the claim follows", nP == 1 and claims() == "1: 60,25,100,35", nP .. " " .. claims())
for i = 1, 3 do window(16, function() DT.still(P, "p", band) end) end
nP = 0; W._seeA = .8; window(16, function() DT.still(P, "p", band) end); check("WINDOW its window's see-through", nP == 1)
for i = 1, 3 do window(16, function() DT.still(P, "p", band) end) end
nP = 0; W._accentKey = "blue"; window(16, function() DT.still(P, "p", band) end); check("WINDOW its window's accent", nP == 1)
check("WINDOW nothing listens to claims after", ZeD.Surface.onClaim == nil and ZeD.Surface.onClaimed == nil)

-- the body keeps its pieces (ZeD_Surface.lua's drawBody)
local function body() ZeD.Surface.drawBody(W, 0, 20, 500, 400, "surf1") end
local function round(c2) return window(16, function() body(); band(P); if c2 then ZeD.Surface.claim(P, 0, 100, 40, 10) end end) end
round(); round()
local b1 = round()
local g1 = W._srfGen
local b2 = round()
check("BODY the same pieces while the claims are the same", b1 == b2 and W._srfGen == g1, tostring(W._srfGen) .. " " .. tostring(g1))
round(true); local b3 = round(true); local b4 = round(true)
check("BODY other claims: cut anew on the next redraw", b3 ~= b1 and b3 == b4 and W._srfGen > g1)
round(); check("BODY back to the first pieces", round() == b1)
W.h = 480
local before = W._srfBody.h
window(16, function() ZeD.Surface.drawBody(W, 0, 20, 500, 380, "surf1"); band(P) end)
check("BODY another height of its own: cut anew", W._srfBody.h == 380 and before == 400)

-- LOOKS: at most DT.LOOKS looks a redraw, the others play on a little
local many, drawn = {}, 0
for i = 1, 12 do many[i] = new("M" .. i) end
local function all() for i = 1, 12 do DT.still(many[i], "m", function(p) drawn = drawn + 1; draw(p) end) end end
frame(400, all); frame(16, all)
local most, total, frames = 0, 0, 0
for i = 1, 120 do
    drawn = 0
    frame(16, all)
    if drawn > most then most = drawn end
    total, frames = total + drawn, frames + 1
end
check("LOOKS at most three real draws a redraw", most <= DT.LOOKS, most)
check("LOOKS about one a redraw for twelve panels at rest", total / frames < 1.3, total / frames)

print("still_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
