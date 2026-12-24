-- ZeDUI/tools/qa/mp_queue_map.lua  (Dec 23 2026, QA; tag mp_qmap): on the admin's client, punch 347, point 8: Draw On The Map's
-- eraser held and swept over a line of marks that everybody on the server can see. Needs that mod (DRAW_ON_MAP) on the server
-- and in this game: mp_queue_map.txt says how. After rt_kit.lua; nobody else needs to be on the server.
-- What was wrong: a shared mark stays on the map till the server has answered, and the eraser asked for it at every hit, up to
-- 81 times a frame. That used up the 300 map messages the game takes in a second, and the marks swept next were left. Now a
-- stroke asks once for each mark, and again only after a second.
-- What it does: the world map unfolded, about thirty marks close together drawn with the mod's Line and the mouse, all of them
-- shared with everyone as the map's own Share does; then the eraser with the button held goes once along the line, slowly enough
-- that the server's answers can come (the time they took to be shared is the measure).
-- What it checks: every mark is gone after that one pass, and the stroke asked about once a mark. A shared mark leaves the map
-- only on the server's word, so what is gone here is gone for everybody.
-- What stands in: the pointer and the left button (no script can move them); the presses go to the map's own handlers.
-- Pictures: zqa_mp_queue_map_1_shared.png and _2_gone.png.
-- What it puts back: any mark of its own that is left, the tool, the map folded, the tab and the windows. The pen and the eraser
-- the server gave him stay with him (a new world each run).
if not RT then error("mp_queue_map: rt_kit.lua first") end
if not isClient() then error("mp_queue_map: this one is for the test server") end
local Q = RT.make("mp_qmap")
Q.maySkip = {}
Q.maxMs = 170000
local MT, D = ZeD.MapsTab, ZeD.Input and ZeD.Input.Detector
local R, P, H = { ok = true }, { mx = 0, my = 0, down = false }, {}
local function now() return getTimestampMs() end
function H.down(w)
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = now() + 600000
end
function H.keep() local w = RT.ww(); H.down(w); H.down(w and w._mapPopout) end
do
    local step, waitFor = Q.step, Q.waitFor
    function Q.step(n, fn) step(n, function(ok) H.keep(); return fn(ok) end) end
    function Q.waitFor(n, max, cond, fn) waitFor(n, max, function() H.keep(); return cond() end, fn) end
end
-- (a set-up that fails leaves the rest out, but for the put back)
local function step(n, fn) Q.step(n, function() if R.ok then fn() end end) end
local function waitFor(n, max, cond, fn) Q.waitFor(n, max, function() return not R.ok or cond() end, function(ok) if R.ok then fn(ok) end end) end
local function need(ok, what, detail) R.ok = Q.check(ok, "set-up: " .. what, detail); return R.ok end

function H.draw() return ZeD.ModSupport and ZeD.ModSupport.DRAW_ON_MAP or nil end
function H.state() return H.draw().state(P.win) end
function H.api() return ZeD.MapNotes.panelAPI(P.mp) end
-- the pointer and the left button, held by this script until put back (fx_eraser.lua's)
function H.mouse()
    P.gx, P.gy, P.gd = getMouseX, getMouseY, isMouseButtonDown
    P.mx, P.my = P.gx(), P.gy()
    getMouseX = function() return P.mx end
    getMouseY = function() return P.my end
    isMouseButtonDown = function(b)
        if b == 0 then return P.down end
        return P.gd(b)
    end
end
function H.to(x, y) P.mx, P.my = math.floor(P.mp:getAbsoluteX() + x), math.floor(P.mp:getAbsoluteY() + y) end
function H.press(x, y) H.to(x, y); P.down = true; P.mp:onMouseDown(P.mp:getMouseX(), P.mp:getMouseY()) end
function H.move(x, y)
    local ox, oy = P.mx, P.my
    H.to(x, y)
    P.mp:onMouseMove(P.mx - ox, P.my - oy)
end
function H.letGo() P.down = false; P.mp:onMouseUp(P.mp:getMouseX(), P.mp:getMouseY()) end
-- one of the map's tools pressed with the mouse where it is drawn (two steps: down, up)
function H.tool(zone, tool)
    step(3, function()
        local z = nil
        for _, e in ipairs(P.win._mapExtZones or {}) do if e.id == zone and not z then z = e end end
        if not z then need(false, "the map's " .. zone .. " button is drawn", #(P.win._mapExtZones or {}) .. " controls, too dark or no map " .. tostring(P.win._mapBlocked)); return end
        local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
        P.zx, P.zy, P.down = x, y, true
        P.mx, P.my = P.content:getAbsoluteX() + x, P.content:getAbsoluteY() + y
        P.content:onMouseDown(x, y)
    end)
    step(3, function()
        if P.zx then P.down = false; P.content:onMouseUp(P.zx, P.zy) end
        local s = H.state()
        if tool == nil then if not s.open then need(false, "the drawing tools' row is open") end
        elseif s.tool ~= tool then need(false, "the tool in hand is " .. tool, tostring(s.tool)) end
    end)
end
-- the player's marks on the map between x0 and x1, no more than 12 units over or under y (the map's pixels): how many, and how
-- many of them are shared
function H.marks(x0, x1, y)
    local api, m, n, shared = H.api(), P.mp.mapAPI, 0, 0
    local dy = ZeD.T.px(12)
    for i = 0, api:getSymbolCount() - 1 do
        local s = api:getSymbolByIndex(i)
        if s and s:isUserDefined() then
            local wx, wy = s:getWorldX(), s:getWorldY()
            local ux, uy = m:worldToUIX(wx, wy), m:worldToUIY(wx, wy)
            if ux >= x0 and ux <= x1 and math.abs(uy - y) <= dy then
                n = n + 1
                if s:isShared() then shared = shared + 1 end
            end
        end
    end
    return n, shared
end
function H.line() return H.marks(P.x0 - 6, P.x1 + 6, P.y) end
-- no control of ZeD's over that place of the map (the map key, a list)
function H.bare(x, y)
    local cx, cy = x + P.mp:getX(), y + P.mp:getY()
    for _, z in ipairs(P.win._mapExtZones or {}) do
        if cx >= z.x - 4 and cx <= z.x + z.w + 4 and cy >= z.y - 4 and cy <= z.y + z.h + 4 then return false end
    end
    return true
end
function H.has(ft) return RT.p:getInventory():containsTypeRecurse(ft) end

step(5, function()
    if not need(H.draw() ~= nil, "ZeD's support for Draw On The Map is there", "mod on in this game: " .. tostring(getActivatedMods():contains("DRAW_ON_MAP"))
        .. "; without it the server and this game were started without the mod, see mp_queue_map.txt") then return end
    if D then D.setLockedMode("kbm") end
    R.pair = RT.isOpen()
    RT.pairOpen()
    -- (from the server: what a client puts in its own bag the server does not know of)
    for _, it in ipairs({ "RedPen", "Eraser" }) do
        if not H.has(it) then SendCommandToServer("/additem \"" .. RT.p:getUsername() .. "\" \"Base." .. it .. "\"") end
    end
end)
waitFor(10, 900, function() return H.has("RedPen") and H.has("Eraser") and RT.isOpen() and RT.worldTab("maps") end, function(ok)
    need(ok, "he has a pen and an eraser, and the Maps tab is up", "pen " .. tostring(H.has("RedPen")) .. ", eraser " .. tostring(H.has("Eraser")) .. ", windows " .. tostring(RT.isOpen()))
end)
step(40, function()
    P.win = RT.ww()
    MT.openPopout(P.win)
end)
waitFor(5, 700, function() local mp = P.win._worldMapPanel; return P.win._mapPopout ~= nil and mp ~= nil and mp:isReallyVisible() and mp._zedNotesBound ~= nil end, function(ok)
    need(ok, "the world map is unfolded", "too dark or no map " .. tostring(P.win._mapBlocked))
end)
step(60, function()
    P.mp, P.content = P.win._worldMapPanel, P.win._mapPopout._contentPanel
    local api = P.mp and H.api()
    if not need(api ~= nil, "the map takes marks") then return end
    P.base = api:getSymbolCount()
    H.state().open = false
    H.mouse()
    -- (near enough to rub: the game's hit test passes over any mark under 10 px on the screen, fx_eraser.lua)
    local m = P.mp.mapAPI
    m:setMaxZoom(24.0)
    local z = m:getZoomF()
    for _ = 1, 40 do
        if m:getWorldScale() >= 6 then break end
        z = z + 0.25
        m:setZoom(z)
    end
    need(m:getWorldScale() >= 6, "the map is near enough to rub", "scale " .. tostring(m:getWorldScale()))
end)
step(10, function() end)
H.tool("map:ext:draw", nil)
step(12, function() end)   -- (the row under the toolbar takes some of the map's height)
H.tool("map:ext:draw:line", "line")
-- about thirty marks' length, on a stretch of the map with no control over it and no marks on it
step(5, function()
    local mp, m = P.mp, P.mp.mapAPI
    local w, h = mp:getWidth(), mp:getHeight()
    local len = math.floor(math.min(w * 0.4, m:getWorldScale() * 40))
    for _, k in ipairs({ { 0.3, 0.6 }, { 0.3, 0.4 }, { 0.2, 0.5 }, { 0.45, 0.6 }, { 0.3, 0.75 } }) do
        local x, y = math.floor(w * k[1]), math.floor(h * k[2])
        if not P.x0 then
            local free = true
            for i = 0, 8 do if not H.bare(x + len * i / 8, y) then free = false end end
            if free then P.x0, P.x1, P.y = x, x + len, y end
        end
    end
    if not P.x0 then need(false, "there is bare map for the line", "the map is " .. w .. " by " .. h); return end
    local n
    for _ = 1, 8 do
        n = H.marks(P.x0 - 40, P.x1 + 40, P.y)
        if n == 0 then break end
        m:centerOn(m:getCenterWorldX() + 60, m:getCenterWorldY() + 25)
    end
    if n > 0 then need(false, "no marks lie where the line goes", tostring(n)) end
end)
step(6, function() H.press(P.x0, P.y) end)
step(3, function() H.move(P.x1, P.y) end)
step(3, function() H.letGo() end)
step(10, function()
    P.had = H.line()
    if not need(P.had >= 20 and H.api():getSymbolCount() == P.base + P.had, "a line of marks close together is drawn", P.had .. " marks on " .. (P.x1 - P.x0) .. " px, " .. P.base .. " on the map before") then return end
    -- each one shared with everyone, the way the map's own Share hands it over. It leaves this map and comes back from the server
    local api = H.api()
    P.t0 = now()
    for i = api:getSymbolCount() - 1, P.base, -1 do ZeD.MpLeftovers.shareApply(api:getSymbolByIndex(i), { mode = "all" }) end
end)
waitFor(1, 900, function() local n, shared = H.line(); return n == P.had and shared == P.had end, function(ok)
    local n, shared = H.line()
    P.trip = now() - P.t0
    need(ok, "all of them are shared with everyone, back from the server", shared .. " shared of " .. n .. ", " .. P.had .. " drawn, in " .. P.trip .. " ms")
end)
step(30, function() getCore():TakeFullScreenshot("zqa_mp_queue_map_1_shared.png") end)
Q.waitMs(1500)
H.tool("map:ext:draw:erase", "erase")
step(6, function() H.move(P.x0 - 20, P.y) end)
step(10, function()
    local n = H.line()
    if not need(n == P.had, "nothing is rubbed out before the button is held", n .. " of " .. P.had) then return end
    -- (the eraser reaches about 14 px each way: a mark stays in its reach for four of the server's answers)
    P.speed = math.max(0.05, math.min(0.2, 28 / (4 * math.max(P.trip, 1))))
    H.press(P.x0 - 20, P.y)
    P.t1 = now()
    -- the stroke's own list of what it has asked for, with a count of what is written into it
    local s, store = H.state(), {}
    P.counts = s.asked ~= nil
    P.asks = 0
    if P.counts then
        s.asked = setmetatable({}, { __index = function(_, k) return store[k] end, __newindex = function(_, k, v) store[k] = v; P.asks = P.asks + 1 end })
    end
end)
waitFor(1, 3000, function()
    local x = P.x0 - 20 + (now() - P.t1) * P.speed
    H.move(math.min(x, P.x1 + 20), P.y)
    return x >= P.x1 + 20
end, function(ok)
    P.took = now() - P.t1
    if not ok then need(false, "the eraser came to the end of the line") end
end)
-- (still held, at the end of the line: the last answers may be on their way)
waitFor(1, 300, function() return H.line() == 0 end, function()
    local left = H.line()
    local words = P.had .. " marks, " .. left .. " left after one pass of " .. P.took .. " ms over " .. (P.x1 - P.x0) .. " px; asked " .. (P.counts and (P.asks .. " times") or "(this build keeps no list of it)")
    Q.check(left == 0, "347 point 8: the eraser held and swept once over shared marks close together takes them all", words)
    Q.check(P.counts and P.asks >= P.had and P.asks <= P.had * 1.5 + 2, "347 point 8: it asks the server about once for each mark", words)
    P.left = left
end)
-- marks left: once more the way back, so the report says whether a second pass takes them
step(1, function() P.t2 = now() end)
waitFor(1, 3000, function()
    if P.left == 0 then return true end
    local x = P.x1 + 20 - (now() - P.t2) * P.speed
    H.move(math.max(x, P.x0 - 20), P.y)
    return x <= P.x0 - 20
end, function()
    if P.left > 0 then Q.say("note: the way back with the button still held left " .. H.line() .. " of the " .. P.left) end
    H.letGo()
end)
step(30, function() getCore():TakeFullScreenshot("zqa_mp_queue_map_2_gone.png") end)
Q.waitMs(1500)
step(1, function()
    Q.say("MANUAL look at zqa_mp_queue_map_1_shared.png and _2_gone.png: the red line on the unfolded map, then no mark of it left (its place: "
        .. math.floor(P.mp:getAbsoluteX() + P.x0) .. " to " .. math.floor(P.mp:getAbsoluteX() + P.x1) .. "," .. math.floor(P.mp:getAbsoluteY() + P.y) .. ")")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    if P.down and P.mp then H.letGo() end
    if P.base then
        local api = H.api()
        for i = api:getSymbolCount() - 1, P.base, -1 do
            local s = api:getSymbolByIndex(i)
            if s:isShared() then api:sendRemoveSymbol(s) else api:removeSymbolByIndex(i) end
        end
    end
end)
Q.waitFor(5, 600, function() return not P.base or H.api():getSymbolCount() <= P.base end, function(ok)
    Q.check(ok, "put back: the map has the marks it had", P.base and (H.api():getSymbolCount() .. " marks, " .. P.base .. " before") or "no mark was made")
    if P.gx then getMouseX, getMouseY, isMouseButtonDown = P.gx, P.gy, P.gd end
    if P.win then
        if H.draw() then H.draw().X.putDown(P.win); H.state().open = false end
        if P.win._mapPopout then MT.closePopout(P.win, true) end
        RT.worldTab("loot")
    end
    if D then D.setLockedMode(nil) end
end)
Q.step(20, function()
    Q.check(not (P.win and P.win._mapPopout), "put back: the map is folded")
    if R.pair == false then RT.pairShut() end
end)
Q.start()
