-- ZeDUI/tools/qa/fx_eraser.lua  (Dec 23 2026, QA; tag fx_eraser): the unfolded map's cross and Draw On The Map's eraser,
-- the mouse and the controller in turn. Punch 344 (from 341's map-1), the part nobody had pressed: A held with the eraser.
-- Done twice: on the world map unfolded from the Maps tab, and on a paper map (both are the same window).
--   Two lines are drawn with the mouse: one where the controller's cross stands, one where the pointer will be.
--   taken    the eraser is taken with the mouse and the pointer goes to the second line: no cross (341)
--   held     A held: the cross is there, the marks under it go, the ones at the pointer stay (guard: the press of A brings
--            the cross back by itself, so this one passes without 344 too)
--   nudged   the mouse moved while A is held: the cross stays and the eraser is still at work (344)
--   along    A still held, the left stick takes the cross along its line: the marks on the way go, the pointer's stay (344)
--   let go   the stick alone from there on: nothing more goes
--   mouse    the mouse alone: the cross goes, and the eraser rubs at the pointer and not where the cross stood (341)
-- Without 344 the mouse moved during the hold put the cross away, and with it the eraser for as long as A was down.
-- What stands in: the pointer and the left button (no script can move them), and the controller (fx_pad.lua; ZeD asks a held A
-- of the game's own button object, which gets a stand-in here). The input mode is held on the controller while it is used,
-- as the stand-in's buttons do not reach the detector.
-- The mod Draw On The Map on (fx_eraser_mods.txt); zedqa_prelude.lua, rt_kit.lua and fx_pad.lua first.
-- Pictures: zqa_fx_eraser_1_world.png and _2_paper.png, with A held and the cross halfway along its line.
if not (RT and QAPAD) then error("fx_eraser: rt_kit.lua and fx_pad.lua first") end
local Q = RT.make("fx_eraser")
Q.maxMs = 200000
local F, D, MT = RT.focus(), ZeD.Input.Detector, ZeD.MapsTab
local S = { p = RT.p, pn = RT.pn, undo = {}, dead = false, mx = 0, my = 0, down = false }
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
local function part(fn, arg)
    Q.step(2, function() H.backAll(); P = { ok = not S.dead } end)
    fn(arg)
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

-- ===================================================================== helpers
function H.draw() return ZeD.ModSupport and ZeD.ModSupport.DRAW_ON_MAP or nil end

-- the pointer and the left button, held by this script until put back
function H.mouse()
    local gx, gy, gd = getMouseX, getMouseY, isMouseButtonDown
    S.mx, S.my, S.down = gx(), gy(), false
    getMouseX = function() return S.mx end
    getMouseY = function() return S.my end
    isMouseButtonDown = function(b)
        if b == 0 then return S.down end
        return gd(b)
    end
    H.later("mouse", function() getMouseX, getMouseY, isMouseButtonDown = gx, gy, gd end)
end
-- the pointer to a place on the map (the map's own pixels)
function H.to(x, y) S.mx, S.my = math.floor(P.mp:getAbsoluteX() + x), math.floor(P.mp:getAbsoluteY() + y) end
function H.press(x, y) H.to(x, y); S.down = true; P.mp:onMouseDown(P.mp:getMouseX(), P.mp:getMouseY()) end
function H.move(x, y)
    local ox, oy = S.mx, S.my
    H.to(x, y)
    P.mp:onMouseMove(S.mx - ox, S.my - oy)
end
function H.letGo() S.down = false; P.mp:onMouseUp(P.mp:getMouseX(), P.mp:getMouseY()) end

-- A held, as ZeD asks the game for it (JoypadButton.A:isDown); the rest of the buttons as fx_pad.lua has them
function H.buttonA()
    local real = JoypadButton
    local realA = real.A
    JoypadButton = setmetatable({ A = { isDown = function(_, id)
        if id == 0 then return QAPAD.held[QAPAD.index.A] == true end
        return realA:isDown(id)
    end } }, { __index = real })
    H.later("buttonA", function() JoypadButton = real end)
end

-- one of the row's tools pressed with the mouse where it is drawn (two steps: down, up)
function H.tool(zone, tool)
    step(3, function()
        local z = nil
        for _, e in ipairs(P.win._mapExtZones or {}) do if e.id == zone and not z then z = e end end
        if not need(z ~= nil, P.kind .. " set-up: the map's " .. zone .. " button is drawn", #(P.win._mapExtZones or {}) .. " controls, too dark or no map " .. tostring(P.win._mapBlocked)) then return end
        local c = P.content
        local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
        S.mx, S.my, S.down = c:getAbsoluteX() + x, c:getAbsoluteY() + y, true
        P.zx, P.zy = x, y
        c:onMouseDown(x, y)
    end)
    step(3, function()
        S.down = false
        P.content:onMouseUp(P.zx, P.zy)
        local st = H.draw().state(P.win)
        if tool == nil then need(st.open == true, P.kind .. " set-up: the drawing tools' row is open")
        else need(st.tool == tool, P.kind .. " set-up: the tool in hand is " .. tool, tostring(st.tool)) end
    end)
end

-- how many of the player's marks lie on the map between x0 and x1, no more than 12 units over or under y (the map's pixels)
function H.marks(x0, x1, y, xs)
    local api, mapAPI, n = ZeD.MapNotes.panelAPI(P.mp), P.mp.mapAPI, 0
    local dy = ZeD.T.px(12)
    for i = 0, api:getSymbolCount() - 1 do
        local s = api:getSymbolByIndex(i)
        if s and s:isUserDefined() then
            local wx, wy = s:getWorldX(), s:getWorldY()
            local ux, uy = mapAPI:worldToUIX(wx, wy), mapAPI:worldToUIY(wx, wy)
            if ux >= x0 and ux <= x1 and math.abs(uy - y) <= dy then
                n = n + 1
                if xs then xs[#xs + 1] = ux end
            end
        end
    end
    return n
end
-- how near the cross a mark counts as under it: 5 units, and 6 px at least (the marks lie up to 9 px apart, the eraser reaches 14)
function H.near() return math.max(ZeD.T.px(5), 6) end
-- how many marks the first line had between x0 and x1 when it was drawn
function H.had(x0, x1)
    local n = 0
    for _, x in ipairs(P.xs) do if x >= x0 and x <= x1 then n = n + 1 end end
    return n
end
-- both lines' places on the screen, from where they lie on the ground (the map may have moved under them), and the marks on them
function H.place()
    local a, A, B = P.mp.mapAPI, P.wa, P.wb
    P.ax0, P.ax1, P.cy = a:worldToUIX(A[1], A[2]), a:worldToUIX(A[3], A[4]), a:worldToUIY(A[1], A[2])
    P.bx0, P.bx1, P.by = a:worldToUIX(B[1], B[2]), a:worldToUIX(B[3], B[4]), a:worldToUIY(B[1], B[2])
    P.bx = P.bx0 + (P.bx1 - P.bx0) * 0.4
end
function H.onLine(xs) return H.marks(P.ax0 - 4, P.ax1 + 4, P.cy, xs) end
function H.atPointer() return H.marks(P.bx0 - 4, P.bx1 + 4, P.by) end   -- (its last mark lies on the very end)
-- a place on the map with none of ZeD's controls over it (the map key, a list)
function H.bare(x, y)
    local cx, cy = x + P.mp:getX(), y + P.mp:getY()
    for _, z in ipairs(P.win._mapExtZones or {}) do
        if cx >= z.x - 4 and cx <= z.x + z.w + 4 and cy >= z.y - 4 and cy <= z.y + z.h + 4 then return false end
    end
    return true
end
function H.words()
    local pop = P.win and P.win._mapPopout
    local el = pop and F.getFocusedElement(pop)
    local st = H.draw().state(P.win)
    return "controller's marks " .. tostring(F.cuesVisible(S.pn)) .. ", on the map's cursor " .. tostring(el ~= nil and el.isCanvasCursor == true)
        .. ", the cross drawn " .. tostring(P.mp._gpCursorLive) .. " at " .. tostring(P.mp._gpCursorX and math.floor(P.mp._gpCursorX)) .. "," .. tostring(P.mp._gpCursorY)
        .. ", pointer at " .. (S.mx - P.mp:getAbsoluteX()) .. "," .. (S.my - P.mp:getAbsoluteY())
        .. ", tool " .. tostring(st.tool) .. ", rubbing " .. tostring(st.erasing)
end
function H.crossShown() return F.cuesVisible(S.pn) == true and P.mp._gpCursorLive == true end

Q.step(1, function()
    ZEDQA_HOME("fx_eraser")
    S.pairWas = RT.isOpen()
    S.snap = ZEDQA_LAYOUT_SNAP and ZEDQA_LAYOUT_SNAP() or nil
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    -- (QA's prelude keeps the controller's stops fresh all the time: here they wait for the mouse as a player's do)
    S.fresh = ZEDQA_FRESH_STOPS
    ZEDQA_FRESH_STOPS = nil
    RT.pairOpen()
end)
Q.waitFor(20, 300, function() return RT.ww() ~= nil and RT.isOpen() end, function(ok)
    S.dead = not (ok and H.draw() ~= nil)
    Q.check(ok, "set-up: both windows are open")
    Q.check(H.draw() ~= nil, "set-up: ZeD's support for Draw On The Map is there", "the mod's id is DRAW_ON_MAP, fx_eraser_mods.txt")
    if S.snap and ok then RT.cw():setPinned(true); RT.ww():setPinned(true) end
    if S.dead then return end
    S.pen, S.rubber, S.paper = RT.give("Base.RedPen"), RT.give("Base.Eraser"), RT.give("Base.MuldraughMap")
    S.dead = not Q.check(S.pen ~= nil and S.rubber ~= nil and S.paper ~= nil, "set-up: he has a pen, an eraser and a paper map", tostring(S.pen) .. ", " .. tostring(S.rubber) .. ", " .. tostring(S.paper))
end)

-- ===================================================================== one map, from its opening to its folding
local SPOTS = { { 0.24, 0.24 }, { 0.24, 0.76 }, { 0.76, 0.24 }, { 0.76, 0.76 }, { 0.30, 0.30 }, { 0.70, 0.30 } }
local function whole(kind)
    local world = kind == "world map"
    -- (from the mouse and keyboard, whatever was used last)
    step(2, function() D.setLockedMode("kbm") end)
    step(20, function() D.setLockedMode(nil) end)
    if world then
        waitFor(5, 300, function() return RT.worldTab("maps") end, function(ok) need(ok, "world map set-up: the Maps tab is up") end)
    end
    step(world and 40 or 5, function()
        local win = RT.ww()
        P.kind, P.win = kind, win
        H.later("map", function()
            if win._mapPopout then MT.closePopout(win, true) end
            if RT.ww() == win then RT.worldTab("loot") end
        end)
        if world then MT.openPopout(win) else ISInventoryPaneContextMenu.onCheckMap(S.paper, S.pn) end
    end)
    waitFor(5, 600, function()
        local mp = P.win._worldMapPanel
        return P.win._mapPopout ~= nil and mp ~= nil and mp:isReallyVisible() and (world or (P.win._mapPaperItem == S.paper and mp._paperViewSet == true))
    end, function(ok)
        need(ok, kind .. " set-up: it is unfolded", "window " .. tostring(P.win._mapPopout ~= nil) .. ", the paper " .. tostring(P.win._mapPaperItem) .. ", too dark or no map " .. tostring(P.win._mapBlocked))
    end)
    step(60, function()
        P.mp, P.content = P.win._worldMapPanel, P.win._mapPopout._contentPanel
        local api = P.mp and ZeD.MapNotes.panelAPI(P.mp)
        if not need(P.mp ~= nil and P.mp:isReallyVisible() and api ~= nil and not F.cuesVisible(S.pn), kind .. " set-up: the map is on the screen, and no controller is in use",
            "its marks " .. tostring(api ~= nil) .. ", controller in use " .. tostring(F.cuesVisible(S.pn))) then return end
        local base, win, mp = api:getSymbolCount(), P.win, P.mp
        H.later("marks", function()
            -- (new marks go to the end of the map's list: what lies after the ones it had is this script's)
            for _ = 1, 5000 do
                if api:getSymbolCount() <= base then break end
                api:removeSymbolByIndex(api:getSymbolCount() - 1)
            end
            H.draw().X.putDown(win)
            H.draw().state(win).open = false
        end)
        if H.draw().state(win).open then H.draw().state(win).open = false end
        H.mouse()
        -- (near enough to rub: the game's hit test passes over any mark under 10 px on the screen, and a line at the mod's own
        -- thickness, 2.5, has marks of 16 px at a sixth of their size. So that every screen has marks of the same size here, this paper map may
        -- go closer than zoom 18, as the world map may; it is thrown away when it is folded. At its own closest zoom on 1280 by 800, scale 3.3,
        -- the eraser rubs just as well: pressed once on 1.2.5, all 24 right)
        mp.mapAPI:setMaxZoom(24.0)
        local z = mp.mapAPI:getZoomF()
        for _ = 1, 40 do
            if mp.mapAPI:getWorldScale() >= 6 then break end
            z = z + 0.25
            mp.mapAPI:setZoom(z)
        end
        need(mp.mapAPI:getWorldScale() >= 6, kind .. " set-up: it is zoomed in far enough to rub", "scale " .. tostring(mp.mapAPI:getWorldScale()) .. " at zoom " .. tostring(mp.mapAPI:getZoomF()))
    end)
    step(10, function() end)
    H.tool("map:ext:draw", nil)
    step(12, function() end)   -- (the row under the toolbar takes some of the map's height)
    H.tool("map:ext:draw:line", "line")
    -- where the lines go: one from just left of the cross to the right, one round a place where nothing of ZeD's lies
    step(5, function()
        local mp, u = P.mp, ZeD.T.px
        local w, h = mp:getWidth(), mp:getHeight()
        P.w, P.cx, P.cy = w, mp._gpCursorX or math.floor(w / 2), mp._gpCursorY or math.floor(h / 2)
        P.ax0, P.ax1 = P.cx - u(16), math.floor(P.cx + w * 0.3)
        for _, k in ipairs(SPOTS) do
            local x, y = math.floor(w * k[1]), math.floor(h * k[2])
            if not P.bx and H.bare(x - u(40), y) and H.bare(x, y) and H.bare(x + u(60), y) then
                P.bx, P.by, P.bx0, P.bx1 = x, y, x - u(40), x + u(60)
            end
        end
        if not need(P.bx ~= nil and H.bare(P.ax0, P.cy) and H.bare(P.ax1, P.cy), kind .. " set-up: there is bare map for both lines", "the map is " .. w .. " by " .. h) then return end
        -- (marks somebody left there would be rubbed out: the map is moved on to where there are none)
        local n
        for _ = 1, 8 do
            n = H.marks(P.ax0 - u(40), P.ax1 + u(40), P.cy) + H.marks(P.bx0 - u(40), P.bx1 + u(40), P.by)
            if n == 0 then break end
            mp.mapAPI:centerOn(mp.mapAPI:getCenterWorldX() + 60, mp.mapAPI:getCenterWorldY() + 25)
        end
        if not need(n == 0, kind .. " set-up: no marks lie where the lines go", tostring(n)) then return end
        local m = mp.mapAPI
        P.wa = { m:uiToWorldX(P.ax0, P.cy), m:uiToWorldY(P.ax0, P.cy), m:uiToWorldX(P.ax1, P.cy), m:uiToWorldY(P.ax1, P.cy) }
        P.wb = { m:uiToWorldX(P.bx0, P.by), m:uiToWorldY(P.bx0, P.by), m:uiToWorldX(P.bx1, P.by), m:uiToWorldY(P.bx1, P.by) }
    end)
    for _, line in ipairs({ "a", "b" }) do
        step(6, function() H.press(P[line .. "x0"], line == "a" and P.cy or P.by) end)
        step(3, function() H.move(P[line .. "x1"], line == "a" and P.cy or P.by) end)
        step(3, function() H.letGo() end)
    end
    step(12, function()
        P.xs = {}
        H.place()
        local a, b = H.onLine(P.xs), H.atPointer()
        P.b = b
        need(a >= 15 and b >= 6 and H.had(P.cx - H.near(), P.cx + H.near()) >= 1, kind .. " set-up: a line lies where the cross will stand and one where the pointer will be", a .. " marks and " .. b)
    end)

    -- the controller comes: the cross on the first line
    step(4, function()
        local pop = P.win._mapPopout
        if not need(QAPAD.on(), kind .. " set-up: the stand-in controller took the place of controller 0") then return end
        H.later("standin", QAPAD.off)
        H.buttonA()
        D.setLockedMode("gamepad")
        H.later("mode", function() F.releaseFocus(S.pn); D.setLockedMode(nil) end)
        if F.getFocusedWindow(S.pn) ~= pop then F.claimFocus(pop) end
        F.dispatchJoypadDir(pop, "up")
    end)
    for _ = 1, 3 do
        step(10, function()
            local el = F.getFocusedElement(P.win._mapPopout)
            if not (el and el.isCanvasCursor) then F.dispatchJoypadDir(P.win._mapPopout, "down") end
        end)
    end
    waitFor(5, 120, function() return JoypadState.players[1] ~= nil and JoypadState.players[1].focus == P.win._mapPopout end, function(ok)
        if not ok then Q.say("note: the game's own press of A does not reach the unfolded map (" .. H.words() .. ")") end
        H.place()
        P.xs = {}
        H.onLine(P.xs)
        P.b = H.atPointer()
        if P.mp._gpCursorY and math.abs(P.mp._gpCursorY - P.cy) > 1 then MT.gpMoveCursor(P.win, 0, P.cy - P.mp._gpCursorY) end
    end)
    step(5, function()
        local mp = P.mp
        need(H.crossShown() and mp._gpCursorX and H.had(mp._gpCursorX - H.near(), mp._gpCursorX + H.near()) >= 1 and math.abs(mp._gpCursorY - P.cy) <= ZeD.T.px(3),
            kind .. " set-up: the controller's cross stands on the first line", H.words())
    end)

    -- the mouse again: the eraser taken, the pointer on the second line
    H.tool("map:ext:draw:erase", "erase")
    step(4, function() H.move(P.bx, P.by) end)
    step(10, function()
        local el = F.getFocusedElement(P.win._mapPopout)
        if not need(el and el.isCanvasCursor, kind .. " set-up: the controller is still on the map's cursor", H.words()) then return end
        Q.check(not H.crossShown() and P.mp._gpCursorLive ~= true, kind .. ", taken (341 map-1): the mouse moved puts the controller's cross away", H.words())
        P.x0 = P.mp._gpCursorX
        need(H.atPointer() == P.b and H.onLine() == #P.xs, kind .. " set-up: nothing is rubbed out before a button is held", H.words())
        QAPAD.down("A")
    end)
    step(25, function()
        local u, r = ZeD.T.px, H.near()
        local left, had, at = H.marks(P.x0 - r, P.x0 + r, P.cy), H.had(P.x0 - r, P.x0 + r), H.atPointer()
        Q.check(H.crossShown(), kind .. ", held (344): A held with the eraser after the mouse was moved shows the cross again", H.words())
        Q.check(had >= 1 and left == 0, kind .. ", held (344): the eraser rubs out the marks under the cross", had .. " marks lay under it, " .. left .. " left; " .. H.words())
        Q.check(at == P.b, kind .. ", held (344): the marks at the pointer stay", at .. " of " .. P.b .. " left")
        -- the mouse nudged while A is held, along its own line
        H.move(P.bx + u(30), P.by)
    end)
    step(12, function()
        Q.check(H.crossShown() and H.draw().state(P.win).erasing == true, kind .. ", nudged (344): the mouse moved while A is held leaves the cross and the eraser at work", H.words())
        QAPAD.axis(0, 0.7)
    end)
    waitFor(2, 400, function() return P.mp._gpCursorX >= P.x0 + P.w * 0.12 end, function(ok)
        QAPAD.axis(0, 0)
        P.x1 = P.mp._gpCursorX
        need(ok, kind .. " set-up: the left stick moves the cross along the line", H.words())
    end)
    step(6, function()
        local u = ZeD.T.px
        local had, left, at = H.had(P.x0 + u(20), P.x1 - u(4)), H.marks(P.x0 + u(20), P.x1 - u(4), P.cy), H.atPointer()
        Q.check(had >= 4 and left == 0 and at == P.b, kind .. ", along (344): with A still held the eraser rubs along the cross's way and not at the pointer",
            had .. " marks lay on the way, " .. left .. " left; at the pointer " .. at .. " of " .. P.b .. " left; " .. H.words())
        getCore():TakeFullScreenshot("zqa_fx_eraser_" .. (world and "1_world" or "2_paper") .. ".png")
    end)
    step(10, function() QAPAD.up() end)
    step(8, function()
        P.after = H.onLine()
        QAPAD.axis(0, 0.7)
    end)
    waitFor(2, 400, function() return P.mp._gpCursorX >= P.x1 + P.w * 0.08 end, function(ok)
        QAPAD.axis(0, 0)
        need(ok, kind .. " set-up: the left stick moves the cross on", H.words())
    end)
    step(6, function()
        P.x2 = P.mp._gpCursorX
        local u, now = ZeD.T.px, H.onLine()
        P.under = H.marks(P.x2 - H.near(), P.x2 + H.near(), P.cy)
        Q.check(now == P.after and H.had(P.x1 + u(25), P.x2) >= 2 and not H.draw().state(P.win).erasing, kind .. ", let go: with A up the cross passes over the marks and nothing more goes",
            P.after .. " marks on the line when A came up, " .. now .. " now; " .. H.words())
        need(P.under >= 1 and H.crossShown(), kind .. " set-up: the cross stands over marks that are left", P.under .. " marks; " .. H.words())
    end)

    -- the mouse alone
    step(4, function()
        D.setLockedMode(nil)
        H.place()
        H.move(P.bx0, P.by)
    end)
    step(10, function()
        Q.check(not H.crossShown() and P.mp._gpCursorLive ~= true, kind .. ", mouse (341 map-1): the mouse alone puts the cross away again", H.words())
        P.k = 0
        H.press(P.bx0, P.by)
    end)
    -- (a few pixels a frame, as a hand does)
    waitFor(1, 200, function()
        P.k = P.k + 1
        H.move(P.bx0 + (P.bx1 - P.bx0) * math.min(1, P.k / 20), P.by)
        return P.k >= 24
    end, function() H.letGo() end)
    step(4, function()
        local u = ZeD.T.px
        local at, under = H.marks(P.bx0 + u(4), P.bx1 - u(4), P.by), H.marks(P.x2 - H.near(), P.x2 + H.near(), P.cy)
        Q.check(at == 0 and under == P.under, kind .. ", mouse (341 map-1): the eraser held with the mouse rubs at the pointer and not where the cross stood",
            at .. " of " .. P.b .. " marks left at the pointer, " .. under .. " of " .. P.under .. " where the cross stood; " .. H.words())
        P.end1 = H.marks(P.ax1 - u(30), P.ax1 + 4, P.cy)
        H.move(P.ax1 - u(10), P.cy)
    end)
    step(12, function()
        local n = H.marks(P.ax1 - ZeD.T.px(30), P.ax1 + 4, P.cy)
        Q.check(P.end1 >= 1 and n == P.end1, kind .. ", mouse: with the button up the pointer rubs nothing out", n .. " of " .. P.end1 .. " marks left under it; " .. H.words())
    end)
end
part(whole, "world map")
part(whole, "paper map")

Q.mark()
Q.step(5, function()
    H.backAll()
    QAPAD.off()
    D.setLockedMode(nil)
    ZEDQA_FRESH_STOPS = S.fresh
    RT.takeBack()
end)
Q.step(20, function()
    local win = RT.ww()
    local st = win and H.draw() and H.draw().state(win) or {}
    Q.check(JoypadState.players[1] == nil and not (win and win._mapPopout) and st.tool == nil and not st.open, "put back: no controller, the map folded, the drawing tool down",
        "controller " .. tostring(JoypadState.players[1]) .. ", tool " .. tostring(st.tool))
    if S.snap and ZEDQA_LAYOUT_BACK then ZEDQA_LAYOUT_BACK(S.snap, "fx_eraser") end
    if not S.pairWas then RT.pairShut() end
end)
Q.start()
