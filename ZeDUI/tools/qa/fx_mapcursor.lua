-- ZeDUI/tools/qa/fx_mapcursor.lua  (Dec 22 2026, QA): the unfolded map with the mouse alone, then with the controller (map-1).
--   mouse       no controller's cross stands in the middle of the map, and a mark in hand is shown at the pointer
--   controller  a press brings the cross back, and it is the map's cursor again; the mouse moved puts it away
-- On 1.1.8 and 1.2.4 the first two fail: the cross stood in the middle of the unfolded map from the start, a mark in hand
-- was shown there and not at the pointer, and Draw On The Map's eraser rubbed there (fx_mods.lua has that part).
-- One picture: a skull in hand, the pointer at the upper left of the map. No mark is laid. Needs zedqa_prelude.lua and
-- rt_kit.lua first.
if not RT then error("fx_mapcursor: rt_kit.lua first") end
local Q = RT.make("fx_mapcursor")
Q.maxMs = 90000
local pn = RT.pn or 0
local F, MT = ZeD.Input.Focus, ZeD.MapsTab
local S = { ok = true }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function words()
    local pop = S.win and S.win._mapPopout
    local el = pop and F.getFocusedElement(pop)
    return "controller in use " .. tostring(F.cuesVisible(pn)) .. ", on the map's cursor " .. tostring(el ~= nil and el.isCanvasCursor == true)
        .. ", the cross drawn " .. tostring(S.mp and S.mp._gpCursorLive)
end

Q.step(1, function() ZEDQA_HOME("fx_mapcursor"); S.was = RT.isOpen(); if not RT.isOpen() then RT.pairOpen() end end)
Q.waitFor(10, 300, function() return RT.worldTab("maps") end, function(ok) S.ok = ok and true or false; Q.check(ok, "set-up: the Maps tab is up", tostring(ok)) end)
step(40, function()
    S.win = RT.ww()
    RT.give("Base.Pen")   -- (a mark needs one)
    MT.openPopout(S.win)
end)
step(60, function()
    S.mp = S.win._worldMapPanel
    need(S.win._mapPopout ~= nil and S.mp ~= nil and S.mp:isReallyVisible() and not F.cuesVisible(pn), "set-up: the map is unfolded, and no controller is in use", words())
end)
step(4, function() Q.check(S.mp._gpCursorLive ~= true, "map-1 with the mouse alone no controller's cross stands on the unfolded map", words()) end)
step(1, function()
    local mp = S.mp
    -- (the pointer cannot be moved: stood in for on the map alone)
    mp.getMouseX = function() return math.floor(mp:getWidth() * 0.25) end
    mp.getMouseY = function() return math.floor(mp:getHeight() * 0.3) end
    S.tool, S.pointer = S.win._mapActiveTool, true
    S.win._mapActiveTool = "skull"
end)
step(20, function() getCore():TakeFullScreenshot("zqa_fx_mapcursor_1_mouse.png") end)
step(30, function()
    local x, y = ZeD.MapsTabExt.pointer(S.mp)
    need(S.win._mapActiveTool == "skull", "set-up: the skull is still in hand", tostring(S.win._mapActiveTool))
    Q.check(math.abs(x - S.mp:getMouseX()) < 1 and math.abs(y - S.mp:getMouseY()) < 1, "map-1 a tool in hand works at the pointer", "the tool at " .. tostring(x) .. "," .. tostring(y)
        .. ", the pointer at " .. tostring(S.mp:getMouseX()) .. "," .. tostring(S.mp:getMouseY()) .. "; " .. words())
end)
-- the controller: a step off the map's cursor and back shows it
step(4, function() local pop = S.win._mapPopout; F.dispatchJoypadDir(pop, "up") end)
step(10, function() local pop = S.win._mapPopout; F.dispatchJoypadDir(pop, "down") end)
step(4, function()
    local pop = S.win._mapPopout
    local el = F.getFocusedElement(pop)
    if not (el and el.isCanvasCursor) then F.dispatchJoypadDir(pop, "down") end
end)
step(4, function()
    local el = F.getFocusedElement(S.win._mapPopout)
    if not need(el and el.isCanvasCursor and F.cuesVisible(pn), "set-up: the controller is on the map's cursor", words()) then return end
    Q.check(S.mp._gpCursorLive == true, "map-1 (guard) with the controller on the map its cross is the cursor", words())
end)

Q.mark()
Q.step(5, function()
    if S.pointer then S.mp.getMouseX, S.mp.getMouseY = nil, nil; S.win._mapActiveTool = S.tool end
    if S.win and S.win._mapPopout then MT.closePopout(S.win, true) end
    RT.takeBack()
end)
Q.step(20, function()
    Q.check(not (S.win and S.win._mapPopout), "put back: the map is folded", "")
    if not S.was then RT.pairShut() end
end)
Q.start()
