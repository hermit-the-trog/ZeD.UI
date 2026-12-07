-- ZeDUI/tools/qa/yah_check.lua  (Dec 7 2026, QA; tag yah): ZeD's support for You Are Here: The 1993 Atlas
-- (Workshop 3833987918, mod id YouAreHere1993, 0.3.5; ModSupport/YouAreHere.lua and the pencil hook in MapsTab.lua,
-- punch 301). Run by al_run.ps1 (the mod copied into Zomboid/mods, a throwaway copy of the QA save, wt_drive.ps1
-- beside the game for the real mouse and keyboard). With -NoMod the same script checks the Maps tab is unchanged.
-- With the mod:
--   1. the mod runs (single player, Knox County, the whole map not known) and ZeD's pencil hook is on
--   2. the Maps tab (drawer): the pencil style, no Survey / Color / Paper choice, the key panel's one line of words and
--      no Show survey, street names from zoom 15; the same on the unfolded map
--   3. the sketch fills in only with paper and a pen or pencil: a test-moved glide to unexplored ground without them
--      (nothing drawn), then with them (drawn), counted in the mod's own ledger and read from the explored record
--   4. a printed map read (Rosewood): its area known on our pencil map
--   5. world map off in the sandbox (set for the run, put back): M with blank paper and a pencil draws the hand-drawn
--      map (the mod's timed action) and opens it in ZeD's paper map window on the character at zoom 18; M puts it away;
--      M opens it; Escape, the close box and the pad's B put it away, and M opens it again each time, no Lua error;
--      the inventory right-click Draw a Map (ZeD's menu) draws another
--   6. mouse (a real drag) and pad (ZeD's pad calls: no pad is bound on this machine) on both maps
--   7. frame times while panning the sketch at zooms 12, 15, 18 and 20 (both maps)
-- Puts back: the position, the inventory, the sandbox values, the windows. Shots zqa_yah_<what>.png.
-- Ends "ZEDQA yah DONE".
local p = getPlayer()
local pn = p:getPlayerNum()
local MT = ZeD.MapsTab
local Y = ZeD.ModSupport and ZeD.ModSupport.YouAreHere
local F = ZeD.Input and ZeD.Input.Focus
local Det = ZeD.Input and ZeD.Input.Detector
local REQ, ACK = "zedqa_wt_req.txt", "zedqa_wt_ack.txt"
local function say(s) print("ZEDQA yah " .. tostring(s)) end
local function shot(n) pcall(function() getCore():TakeFullScreenshot("zqa_yah_" .. n .. ".png") end) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local fails = 0
local function check(label, ok, detail)
    if not ok then fails = fails + 1 end
    say((ok and "PASS " or "FAIL ") .. label .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    return ok
end
local function ri(v) return math.floor((v or 0) + 0.5) end
local function f2(v) return v and string.format("%.2f", v) or "nil" end
local MOD = type(YouAreHere) == "table"
local D = MOD and YouAreHere.DrawnMap or nil
local R = MOD and YouAreHere.Record or nil

-- ---------------------------------------------------------------- the driver (wt_drive.ps1)
local seq = 0
local function write(name, s) local w = getFileWriter(name, true, false); w:write(s); w:close() end
local function readLine(name)
    local l
    pcall(function() local r = getFileReader(name, false); if r then l = r:readLine(); r:close() end end)
    return l
end
pcall(function() write(REQ, "0|none\n") end)
local function send(op) seq = seq + 1; write(REQ, tostring(seq) .. "|" .. op .. "\n") end
local function ack()
    local l = readLine(ACK)
    if not l then return nil end
    local s, rest = l:match("^(%d+)|(.*)$")
    if tonumber(s) ~= seq then return nil end
    return rest
end

-- ---------------------------------------------------------------- windows and maps
local function ww() local w = nil; pcall(function() w = ZeD_WorldWindow.getWindow(pn) end); return w end
local function pairOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(pn) end); return o end
local function goTab(win, tab)
    local strip = win and win._actionTabStrip
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab or (tab ~= "loot" and win._drawerOpen == false) then strip:onMouseDown(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
local function drawer() local w = ww(); return w and not w._mapPopout and w._worldMapPanel or nil end
local function big() local w = ww(); return w and w._mapPopout and w._worldMapPanel or nil end
local function centre(mp)
    local x, y, z = nil, nil, nil
    if not mp then return x, y, z end   -- (a pcall'd error still counts in the game's error count)
    pcall(function() x = mp.mapAPI:getCenterWorldX(); y = mp.mapAPI:getCenterWorldY(); z = mp.mapAPI:getZoomF() end)
    return x, y, z
end
local function near(a, b, tol) return a and b and math.abs(a - b) <= tol end
local function streets(mp) local b = nil; if not mp then return nil end; pcall(function() b = mp.mapAPI:getBoolean("ShowStreetNames") end); return b end
local function zoneIds(win)
    local ids = {}
    for _, z in ipairs(win and win._mapExtZones or {}) do if z.id then ids[z.id] = true end end
    return ids
end
local function onScreen(mp) local ok, v = pcall(function() return mp:isReallyVisible() end); return ok and v end

-- ---------------------------------------------------------------- the inventory
local kept = {}     -- what the run took out: { item, container }
local added = {}    -- what the run put in
local function walkInv(c, fn)
    local items = c:getItems()
    for i = items:size() - 1, 0, -1 do
        local it = items:get(i)
        fn(it, c)
        if instanceof(it, "InventoryContainer") then walkInv(it:getInventory(), fn) end
    end
end
local function isKit(it)
    local t = it:getType()
    if t == "HandDrawnMap" or t == "SheetPaper2" or t == "GraphPaper" then return true end
    local ok, w = pcall(function() return it:hasTag(ItemTag.WRITE) end)
    return ok and w
end
local function takeKit()
    local n = 0
    walkInv(p:getInventory(), function(it, c)
        if isKit(it) then
            pcall(function() p:removeFromHands(it) end)
            pcall(function() c:DoRemoveItem(it) end)
            local mine = false
            for _, a in ipairs(added) do if a == it then mine = true end end
            if not mine then kept[#kept + 1] = { it, c } end
            n = n + 1
        end
    end)
    return n
end
local function give(full)
    local it = nil
    pcall(function() it = p:getInventory():AddItem(full) end)
    if it then added[#added + 1] = it end
    return it
end
local function hasKit()
    local inv = p:getInventory()
    local tool = false; pcall(function() tool = inv:containsTagRecurse(ItemTag.WRITE) end)
    local paper = D and (D.carriesMap(inv) or D.findPaper(inv) ~= nil)
    return tool and paper, tool, paper
end
local function drawnMapItem() local m = nil; pcall(function() m = p:getInventory():getFirstTypeRecurse("HandDrawnMap") end); return m end

-- ---------------------------------------------------------------- the mod's record
local function ledger() local l = nil; pcall(function() l = ModData.get("YouAreHere") end); return l end
local function drawnCount() local l = ledger(); return l and l.count or nil end
local function known(x, y)
    if not R then return nil end
    local vis = WorldMapVisited.getInstance()
    return R.isKnown(R.read(vis, R.unitOf(x), R.unitOf(y)))
end
-- unexplored ground near here: a spot 100 to 320 squares out whose 7 x 7 units round it are all unknown
local function findBlank(x0, y0)
    local vis = WorldMapVisited.getInstance()
    for d = 100, 320, 20 do
        for k = 0, 15 do
            local a = k * math.pi / 8
            local x, y = math.floor(x0 + math.cos(a) * d), math.floor(y0 + math.sin(a) * d)
            local clean = true
            for ux = -3, 3 do for uy = -3, 3 do
                if clean and vis:isKnown(x + ux * 32, y + uy * 32, x + ux * 32 + 31, y + uy * 32 + 31) then clean = false end
            end end
            if clean then return x, y, d end
        end
    end
    return nil
end
-- a coarse picture of what is known (every 6th unit across Knox County), to find what a printed map added
local function knownGrid()
    local g, vis = {}, WorldMapVisited.getInstance()
    for ux = 0, 650, 6 do for uy = 0, 500, 6 do
        local x, y = ux * 32, uy * 32
        if vis:isKnown(x + 2, y + 2, x + 29, y + 29) then g[ux * 65536 + uy] = true end
    end end
    return g
end

-- ---------------------------------------------------------------- the glide (a test move: no Lua call makes the walk run)
local G = nil
local function glideTo(x, y, speed) G = { x = x, y = y, v = speed or 0.35 } end
local function glideTick()
    if not G then return end
    local px, py = p:getX(), p:getY()
    local dx, dy = G.x - px, G.y - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= G.v then
        pcall(function() p:setX(G.x); p:setY(G.y); p:setZ(0); p:setLastX(G.x); p:setLastY(G.y); p:setLastZ(0) end)
        G = nil
        return
    end
    local nx, ny = px + dx / d * G.v, py + dy / d * G.v
    pcall(function() p:setX(nx); p:setY(ny); p:setZ(0); p:setLastX(nx); p:setLastY(ny); p:setLastZ(0) end)
end

-- ---------------------------------------------------------------- frame times (OnRenderTick) while panning
local FT = nil   -- { mp, label, z, t0, last, ms = {}, frames, dx }
local function ftStart(mp, label, z)
    pcall(function() mp.mapAPI:setZoom(z) end)
    local cx, cy = centre(mp)
    FT = { mp = mp, label = label, z = z, ms = {}, cx = cx, cy = cy, n = 0, dx = 2.0 * 2 ^ (18 - z) }
end
local function ftReport()
    local f = FT; FT = nil
    if not f or #f.ms == 0 then say("NOTE frames " .. tostring(f and f.label) .. ": none measured"); return end
    local sum, worst, o33, o50 = 0, 0, 0, 0
    for _, v in ipairs(f.ms) do
        sum = sum + v
        if v > worst then worst = v end
        if v > 33 then o33 = o33 + 1 end
        if v > 50 then o50 = o50 + 1 end
    end
    local avg = sum / #f.ms
    say(string.format("FRAMES %s zoom %d: %d frames panning, average %.1f ms (%.0f FPS), worst %d ms, over 33 ms %d, over 50 ms %d",
        f.label, f.z, #f.ms, avg, 1000 / avg, worst, o33, o50))
    pcall(function() f.mp.mapAPI:centerOn(f.cx, f.cy) end)
end
local function onRender()
    if not FT then return end
    local now = getTimestampMs()
    if FT.last then FT.ms[#FT.ms + 1] = now - FT.last end
    FT.last = now
    FT.n = FT.n + 1
    -- across and back: the sketch redrawn at a new spot each frame
    local k = FT.n % 120
    local off = (k < 60 and k or (120 - k)) * FT.dx
    pcall(function() FT.mp.mapAPI:centerOn(FT.cx + off, FT.cy + off * 0.5) end)
end
Events.OnRenderTick.Add(onRender)

-- ---------------------------------------------------------------- the steps (a step returning "again" runs next tick too)
local Q = {}
local function step(n, fn) Q[#Q + 1] = { n = n, fn = fn } end
local S = { e0 = errs(), x0 = p:getX(), y0 = p:getY(), z0 = p:getZ(), mapVars = {} }
local function waitFor(name, cond, maxTicks, onTimeout)
    return function()
        S.w = (S.w or 0) + 1
        if cond() then
            say("NOTE " .. name .. ": " .. S.w .. " ticks" .. (S.mAt and (", " .. (getTimestampMs() - S.mAt) .. " ms after the key") or ""))
            S.w = nil; S.mAt = nil
            return
        end
        if S.w >= maxTicks then S.w = nil; if onTimeout then onTimeout() end; say("NOTE waited " .. maxTicks .. " ticks for " .. name); return end
        return "again"
    end
end
local function mpDrag(mp, label)
    -- a real drag across the middle of the map: its centre moves
    local ax, ay = mp:getAbsoluteX() + mp:getWidth() * 0.5, mp:getAbsoluteY() + mp:getHeight() * 0.5
    S.dragC = { centre(mp) }
    S.dragMp, S.dragLabel = mp, label
    send("drag " .. ri(ax) .. " " .. ri(ay) .. " " .. ri(ax - 300) .. " " .. ri(ay - 180) .. " 400")
end
local function mpDragCheck()
    local mp = S.dragMp
    local a = ack()
    if not a then return "again" end
    local x, y = centre(mp)
    local moved = S.dragC[1] and x and math.sqrt((x - S.dragC[1]) ^ 2 + (y - S.dragC[2]) ^ 2) or 0
    check(S.dragLabel .. ": a real mouse drag pans the map", moved > 3, string.format("moved %.0f squares, driver %s", moved, a))
end
local function padPan(win, mp, label)
    -- ZeD's pad: the canvas cursor focused, the stick's cursor pushed at the edge pans, a trigger zooms
    local x0, y0, z0 = centre(mp)
    pcall(function() Det.setLockedMode("gamepad") end)
    local target = win._mapPopout or win
    pcall(function() F.claimFocus(target) end)
    local ok = false
    pcall(function() ok = F.focusWhere(target, win._mapPopout and "popMapContent" or nil, function(e) return e.isCanvasCursor end) end)
    for _ = 1, 40 do pcall(MT.gpMoveCursor, win, 60, 0) end
    local x, y, z = centre(mp)
    local moved = x0 and x and math.abs(x - x0) or 0
    check(label .. ": the pad's cursor pushed at the edge pans the map", moved > 1, string.format("focus %s, moved %.0f squares", tostring(ok), moved))
    S.padZ = { mp, z, label }
    -- (zoom in, unless at 18: You Are Here caps its sketch there, YAH_Sketch.lua setMaxZoom(18); then zoom out)
    pcall(MT.gpZoom, win, (z and z >= 17.9) and 1 or -1)
end
-- (zoomAt eases in: read 20 ticks on)
local function padZoomCheck()
    local mp, z0, label = S.padZ[1], S.padZ[2], S.padZ[3]
    local _, _, z = centre(mp)
    check(label .. ": the pad's trigger zooms", z0 and z and math.abs(z - z0) > 0.1, f2(z0) .. " to " .. f2(z))
    pcall(function() Det.setLockedMode(nil) end)
end
local function keyM() S.mAt = getTimestampMs(); send("key M 80") end
local function ackWait(label)
    return function()
        S.w = (S.w or 0) + 1
        local a = ack()
        if a then S.w = nil; if a ~= "ok" then say("NOTE driver " .. label .. ": " .. a) end; return end
        if S.w > 300 then S.w = nil; say("NOTE driver " .. label .. ": no answer"); return end
        return "again"
    end
end

-- 1. who runs ---------------------------------------------------------------
step(30, function()
    say("NOTE the mod " .. (MOD and ("loaded, build " .. tostring(YouAreHere.BUILD)) or "not loaded"))
    if MOD then
        local run = false; pcall(function() run = YouAreHere.isRunning() end)
        check("1 the mod draws the map here (single player, Knox County, the whole map not known)", run == true,
            "AllowWorldMap " .. tostring(SandboxVars.Map and SandboxVars.Map.AllowWorldMap) .. ", MapAllKnown " .. tostring(SandboxVars.Map and SandboxVars.Map.MapAllKnown))
        check("1 ZeD's support loaded (ModSupport.YouAreHere)", Y ~= nil)
        check("1 ZeD's pencil hook on (MapsTab.pencilOn)", MT.pencilOn and MT.pencilOn() == true)
        say("NOTE the mod's ledger: " .. tostring(drawnCount()) .. " units drawn in this save")
        local kn, all = 0, 0; for _ in pairs(knownGrid()) do kn = kn + 1 end; all = 109 * 84
        say("NOTE known in this save: " .. kn .. " of " .. all .. " sampled units")
    else
        check("1 without the mod: no pencil hook", not (MT.pencilOn and MT.pencilOn()))
        check("1 without the mod: ZeD's support not loaded", Y == nil)
    end
    if not pairOpen() then pcall(ZeD_CharacterWindow.toggleBothPaired, pn) end
end)
step(20, function() check("2 the World window's Maps tab", goTab(ww(), "maps")) end)

-- 2. the Maps tab ----------------------------------------------------------
step(40, function()
    local w, mp = ww(), drawer()
    check("2 the drawer's map is there", mp ~= nil and onScreen(mp))
    if not mp then return end
    pcall(function() mp.mapAPI:centerOn(p:getX(), p:getY()); mp.mapAPI:setZoom(14) end)
    local st = mp.style
    if MOD then
        check("2 drawer: the pencil style", st == "pencil", st)
        check("2 drawer: no Survey / Color / Paper choice", #(w._mapStyleZones or {}) == 0 and not w._mapStyleMenuOpen, #(w._mapStyleZones or {}) .. " style zones")
    else
        check("2 without the mod: the drawer's style is Survey, Color or Paper", st == "survey" or st == "color" or st == "paper", st)
        local hp = MT.hasPaper and MT.hasPaper()
        check("2 without the mod: the Survey / Color / Paper choice is there", (not hp) or #(w._mapStyleZones or {}) > 0, #(w._mapStyleZones or {}) .. " style zones, paper picture " .. tostring(hp))
    end
end)
step(4, function()
    local mp = drawer(); if not mp then return end
    S.st14 = streets(mp)
    pcall(function() mp.mapAPI:setZoom(16) end)
end)
step(4, function()
    local mp = drawer(); if not mp then return end
    S.st16 = streets(mp)
    if MOD then
        check("2 drawer: no street names at zoom 14, names at 16 (from 15)", S.st14 == false and S.st16 == true, tostring(S.st14) .. " / " .. tostring(S.st16))
    else
        say("NOTE without the mod, street names at 14 / 16: " .. tostring(S.st14) .. " / " .. tostring(S.st16))
    end
    shot(MOD and "2_drawer_pencil" or "2_drawer_nomod")
    ww()._mapKeyOpen = true
end)
step(6, function()
    local w, mp = ww(), drawer()
    local ids = zoneIds(w)
    if MOD then
        check("2 drawer: the key panel shows", ids["map:key:panel"] == true)
        check("2 drawer: the key panel has no Show survey", not ids["map:key:survey"])
        local words = ZeD.tr("UI_ZeD_Map_KeyPencil")
        check("2 the key's one line of words is translated", words ~= nil and words ~= "UI_ZeD_Map_KeyPencil", words)
    else
        check("2 without the mod: the key panel shows", ids["map:key:panel"] == true)
    end
    shot(MOD and "2_drawer_key" or "2_drawer_key_nomod")
end)
if not MOD then
    -- without the mod: Paper shows Show survey in the key, and it takes the map back to Survey
    step(2, function()
        S.styleWas = drawer() and drawer().style
        if MT.hasPaper and MT.hasPaper() then pcall(MT.setStyle, ww(), "paper") end
    end)
    step(8, function()
        local w = ww()
        local mp = drawer()
        if mp and mp.style == "paper" then
            local ids = zoneIds(w)
            check("2 without the mod: Paper's key has Show survey", ids["map:key:survey"] == true)
            shot("2_drawer_paper_nomod")
            for _, z in ipairs(w._mapExtZones or {}) do if z.id == "map:key:survey" and z.activate then pcall(z.activate, w) end end
        else
            say("NOTE without the mod: no paper picture here, Paper not tried")
        end
    end)
    step(6, function()
        local mp = drawer()
        if S.styleWas and mp and mp.style ~= S.styleWas then pcall(MT.setStyle, ww(), S.styleWas) end
        check("2 without the mod: the style back as found", drawer() and drawer().style == S.styleWas, tostring(drawer() and drawer().style))
    end)
end
step(2, function() ww()._mapKeyOpen = false end)

-- 6/7 on the drawer: a real drag, the pad, then frame times
step(4, function() local mp = drawer(); if mp then mpDrag(mp, "6 drawer") end end)
step(2, mpDragCheck)
step(4, function() local mp = drawer(); if mp then padPan(ww(), mp, "6 drawer") end end)
step(20, function() if S.padZ then padZoomCheck() end end)
for _, z in ipairs({ 12, 15, 18 }) do
    step(4, function() local mp = drawer(); if mp then pcall(function() mp.mapAPI:centerOn(p:getX(), p:getY()) end); ftStart(mp, "drawer " .. (MOD and "pencil" or "nomod"), z) end end)
    step(150, function() ftReport() end)
end

-- 2 unfolded ----------------------------------------------------------------
step(4, function() pcall(MT.openPopout, ww()) end)
step(30, function()
    local w, mp = ww(), big()
    check("2 the unfolded map is there", mp ~= nil and onScreen(mp))
    if not mp then return end
    if MOD then
        check("2 unfolded: the pencil style", mp.style == "pencil", mp.style)
        check("2 unfolded: no Survey / Color / Paper choice", #(w._mapStyleZones or {}) == 0, #(w._mapStyleZones or {}) .. " style zones")
    else
        check("2 without the mod: unfolded, not pencil", mp.style ~= "pencil", mp.style)
    end
    pcall(function() mp.mapAPI:setZoom(14) end)
end)
step(4, function() local mp = big(); if not mp then return end; S.u14 = streets(mp); pcall(function() mp.mapAPI:setZoom(16) end) end)
step(4, function()
    local mp = big(); if not mp then return end
    S.u16 = streets(mp)
    if MOD then check("2 unfolded: street names from zoom 15 (14 / 16)", S.u14 == false and S.u16 == true, tostring(S.u14) .. " / " .. tostring(S.u16)) end
    ww()._mapKeyOpen = true
end)
step(6, function()
    local ids = zoneIds(ww())
    if MOD then check("2 unfolded: the key panel, no Show survey", ids["map:key:panel"] == true and not ids["map:key:survey"]) end
    shot(MOD and "2_unfolded_key" or "2_unfolded_key_nomod")
    ww()._mapKeyOpen = false
end)
step(4, function() local mp = big(); if mp then mpDrag(mp, "6 unfolded") end end)
step(2, mpDragCheck)
step(4, function() local mp = big(); if mp then padPan(ww(), mp, "6 unfolded") end end)
step(20, function() if S.padZ then padZoomCheck() end end)
for _, z in ipairs({ 12, 15, 18, 20 }) do
    step(4, function() local mp = big(); if mp then pcall(function() mp.mapAPI:centerOn(p:getX(), p:getY()) end); ftStart(mp, "unfolded " .. (MOD and "pencil" or "nomod"), z) end end)
    step(150, function() ftReport() end)
end
step(4, function() pcall(MT.closePopout, ww()) end)

if MOD then
    -- 3. the sketch fills in only with paper and a pencil ----------------------
    step(10, function()
        S.e3 = errs()
        local n = takeKit()
        say("NOTE took " .. n .. " pens, pencils, papers and drawn maps out of the inventory for the run")
        local x, y, d = findBlank(p:getX(), p:getY())
        if not x then
            -- the QA save knows all the ground round him (its earlier runs went everywhere): a stretch east of him is
            -- made unexplored again for the run (a throwaway save), out of the mod's reach so far, then he goes there
            local hx, hy = math.floor(p:getX()), math.floor(p:getY())
            local vis = WorldMapVisited.getInstance()
            pcall(function() vis:clearKnownInSquares(hx + 110, hy - 150, hx + 420, hy + 150) end)
            pcall(function() vis:clearVisitedInSquares(hx + 110, hy - 150, hx + 420, hy + 150) end)
            say("NOTE no unexplored ground within 320 squares in the QA save: the ground from 110 to 420 squares east made unexplored for the run")
            x, y, d = findBlank(p:getX(), p:getY())
            x, y, d = hx + 250, hy, 250
        end
        check("3 unexplored ground near the character", x ~= nil, x and (ri(d) .. " squares out") or nil)
        S.blank = x and { x, y } or nil
        S.c0 = drawnCount()
        if S.blank then glideTo(x, y) end
    end)
    step(1, function() if G then return "again" end end)
    step(120, function()
        local bx, by = S.blank and S.blank[1], S.blank and S.blank[2]
        local kit = hasKit()
        check("3 no kit: no pen, pencil or paper on him", not kit)
        local c1 = drawnCount()
        check("3 no kit: the ledger drew nothing on the way", c1 == S.c0, tostring(S.c0) .. " to " .. tostring(c1))
        check("3 no kit: the ground he stands on stays blank on the map", bx and known(p:getX(), p:getY()) == false, tostring(known(p:getX(), p:getY())))
        goTab(ww(), "maps")
        local mp = drawer()
        if mp then pcall(function() mp.mapAPI:centerOn(p:getX(), p:getY()); mp.mapAPI:setZoom(15) end) end
        S.c1 = c1
    end)
    step(20, function()
        shot("3_no_kit")
        give("Base.SheetPaper2"); give("Base.Pencil")
        local kit, tool, paper = hasKit()
        check("3 the kit given: a pencil and blank paper", kit, "tool " .. tostring(tool) .. ", paper " .. tostring(paper))
    end)
    step(90, function()
        local c2 = drawnCount()
        check("3 with the kit: the ledger drew where he stands (within the mod's 30-tick check)", c2 and S.c1 and c2 > S.c1, tostring(S.c1) .. " to " .. tostring(c2))
        check("3 with the kit: the ground he stands on is on the map", known(p:getX(), p:getY()) == true)
        S.c2 = c2
        -- on with the kit, 60 squares more
        glideTo(p:getX() + 60, p:getY() + 20)
    end)
    step(1, function() if G then return "again" end end)
    step(60, function()
        local c3 = drawnCount()
        check("3 with the kit, walking on: more drawn along the way", c3 and S.c2 and c3 > S.c2, tostring(S.c2) .. " to " .. tostring(c3))
        local mp = drawer()
        if mp then pcall(function() mp.mapAPI:centerOn(p:getX() - 30, p:getY()); mp.mapAPI:setZoom(15) end) end
    end)
    step(20, function()
        shot("3_with_kit")
        check("3 no Lua error while drawing", errs() == S.e3, errs() - S.e3)
    end)

    -- 4. a printed map read --------------------------------------------------
    step(4, function()
        S.e4 = errs()
        -- Rosewood's printed ground (the mod's log, 0.3.5: 7900,11140 to 8605,12140) made unexplored first, so what the
        -- read adds can be seen (a throwaway save)
        local vis = WorldMapVisited.getInstance()
        pcall(function() vis:clearKnownInSquares(7900, 11140, 8605, 12140) end)
        pcall(function() vis:clearVisitedInSquares(7900, 11140, 8605, 12140) end)
        S.g0 = knownGrid()
        local l = ledger()
        S.pr0 = 0; for _ in pairs(l and l.printed or {}) do S.pr0 = S.pr0 + 1 end
        S.rose = give("Base.RosewoodMap")
        check("4 a printed map (Rosewood) in the inventory", S.rose ~= nil)
        if S.rose then pcall(ISInventoryPaneContextMenu.onCheckMap, S.rose, pn) end
    end)
    step(1, waitFor("the printed map open", function() local w = ww(); return w and w._mapPaperItem == S.rose and big() ~= nil end, 600))
    step(40, function()
        local w = ww()
        check("4 the printed map opens in ZeD's paper map window", w and w._mapPaperItem == S.rose and big() ~= nil)
        shot("4_printed_open")
        pcall(MT.closePopout, w)
    end)
    step(20, function()
        local g1 = knownGrid()
        local newly, sx, sy = 0, 0, 0
        for k in pairs(g1) do if not S.g0[k] then newly = newly + 1; sx = sx + math.floor(k / 65536); sy = sy + (k % 65536) end end
        local l = ledger()
        local pr1 = 0; for _ in pairs(l and l.printed or {}) do pr1 = pr1 + 1 end
        check("4 reading it added its area to what is known", newly > 0, newly .. " sample units newly known")
        say("NOTE the mod noted printed areas: " .. S.pr0 .. " to " .. pr1)
        if newly > 0 then
            S.roseAt = { sx / newly * 32, sy / newly * 32 }
            goTab(ww(), "maps")
            local mp = drawer()
            if mp then pcall(function() mp.mapAPI:centerOn(S.roseAt[1], S.roseAt[2]); mp.mapAPI:setZoom(13.5) end) end
        end
    end)
    step(30, function()
        local mp = drawer()
        if mp then check("4 the printed area on our map, in pencil", mp.style == "pencil" and S.roseAt ~= nil, mp.style) end
        shot("4_printed_area_pencil")
        check("4 no Lua error reading the printed map", errs() == S.e4, errs() - S.e4)
    end)

    -- 5. world map off: the hand-drawn map -----------------------------------
    step(4, function()
        S.e5 = errs()
        S.mapVars.allow = SandboxVars.Map.AllowWorldMap
        S.mapVars.light = SandboxVars.Map.MapNeedsLight
        SandboxVars.Map.AllowWorldMap = false
        local dark = false; pcall(function() dark = p:tooDarkToRead() end)
        if dark and SandboxVars.Map.MapNeedsLight then SandboxVars.Map.MapNeedsLight = false; say("NOTE too dark to read here: MapNeedsLight off for the run") end
        check("5 world map off: the mod's own map is active", D and D.isActive() == true)
        check("5 no drawn map yet, blank paper and a pencil on him", drawnMapItem() == nil and hasKit())
        say("NOTE game speed " .. tostring(getGameSpeed()))
        pcall(MT.closePopout, ww())
        S.paper1 = D and D.findPaper(p:getInventory())
        keyM()
    end)
    step(1, ackWait("M (draw)"))
    step(10, function()
        local q = ISTimedActionQueue.queues and ISTimedActionQueue.queues[p]
        local a = q and q.queue and q.queue[1]
        check("5 M with blank paper and a pencil starts the mod's drawing", a and a.Type == "YAH_DrawMapAction", a and tostring(a.Type) or "no action")
        shot("5_drawing")
    end)
    step(1, waitFor("the drawn map open", function() local w = ww(); return drawnMapItem() ~= nil and w and w._mapPaperItem ~= nil and big() ~= nil end, 900))
    step(40, function()
        local w, mp = ww(), big()
        check("5 the paper became the Hand-Drawn Map", drawnMapItem() ~= nil)
        check("5 it opens in ZeD's paper map window", mp ~= nil and w._mapPaperItem == drawnMapItem())
        if not mp then return end
        local x, y, z = centre(mp)
        check("5 it is the mod's own map (Y.isOwnMap)", Y.isOwnMap(mp))
        check("5 on the character", near(x, p:getX(), 4) and near(y, p:getY(), 4), ri(x) .. "," .. ri(y) .. " / " .. ri(p:getX()) .. "," .. ri(p:getY()))
        check("5 at zoom 18", near(z, 18, 0.3), f2(z))
        check("5 the mod holds it (DrawnMap.window) with ZeD's close", D.window == mp and mp.wrap ~= nil and mp.wrap.close ~= nil)
        check("5 street names on at zoom 18", streets(mp) == true)
        shot("5_drawn_open")
        pcall(function() mp.mapAPI:setZoom(13) end)
    end)
    step(4, function() local mp = big(); if mp then check("5 street names off at zoom 13", streets(mp) == false, tostring(streets(mp))); pcall(function() mp.mapAPI:setZoom(18) end) end end)
    step(4, function() local mp = big(); if mp then mpDrag(mp, "6 hand-drawn") end end)
    step(2, mpDragCheck)
    step(4, function() local mp = big(); if mp then padPan(ww(), mp, "6 hand-drawn") end end)
    step(20, function() if S.padZ then padZoomCheck() end end)
    for _, z in ipairs({ 12, 15, 18, 20 }) do
        step(4, function() local mp = big(); if mp then pcall(function() mp.mapAPI:centerOn(p:getX(), p:getY()) end); ftStart(mp, "hand-drawn", z) end end)
        step(150, function() ftReport() end)
    end
    -- M puts it away, M opens it
    step(4, keyM)
    step(1, ackWait("M (put away)"))
    step(20, function()
        local w = ww()
        check("5 M again puts it away", not (w and w._mapPopout), tostring(w and w._mapPopout))
        check("5 the mod lets go of it", D.window == nil)
        keyM()
    end)
    step(1, ackWait("M (open)"))
    step(1, waitFor("the drawn map open (the game's Read Map action first)", function() return big() ~= nil and Y.isOwnMap(big()) end, 600))
    step(40, function()
        local mp = big()
        check("5 M again opens it", mp ~= nil and Y.isOwnMap(mp))
        local x, y, z = centre(mp)
        check("5 opened on the character at zoom 18 again", near(x, p:getX(), 4) and near(z, 18, 0.3), f2(z))
        send("key ESCAPE 80")
    end)
    step(1, ackWait("Escape"))
    step(20, function()
        local w = ww()
        check("5 Escape puts it away", not (w and w._mapPopout))
        check("5 Escape: the game's pause menu stays shut", not (MainScreen.instance and MainScreen.instance:isVisible()))
        check("5 Escape: the mod lets go", D.window == nil)
        keyM()
    end)
    step(1, ackWait("M (open after Escape)"))
    step(1, waitFor("the drawn map open (the game's Read Map action first)", function() return big() ~= nil and Y.isOwnMap(big()) end, 600))
    step(40, function()
        local w, mp = ww(), big()
        check("5 after Escape, M opens it again", mp ~= nil and Y.isOwnMap(mp))
        local pop = w and w._mapPopout
        local r = nil; pcall(function() r = pop:closeRect() end)
        if r then send("click " .. ri(pop:getAbsoluteX() + r.x + r.w / 2) .. " " .. ri(pop:getAbsoluteY() + r.y + r.h / 2))
        else say("NOTE no close box rect on the pop-out: closed through its close()"); pcall(function() pop:close() end); send("move 10 10") end
    end)
    step(1, ackWait("close box"))
    step(20, function()
        local w = ww()
        check("5 the close box puts it away", not (w and w._mapPopout))
        check("5 close box: the mod lets go", D.window == nil)
        keyM()
    end)
    step(1, ackWait("M (open after close box)"))
    step(1, waitFor("the drawn map open (the game's Read Map action first)", function() return big() ~= nil and Y.isOwnMap(big()) end, 600))
    step(40, function()
        local w, mp = ww(), big()
        check("5 after the close box, M opens it again", mp ~= nil and Y.isOwnMap(mp))
        -- the pad's B on the pop-out (ZeD's B fires on release)
        local pop = w and w._mapPopout
        pcall(function() Det.setLockedMode("gamepad") end)
        pcall(function() F.claimFocus(pop) end)
        pcall(function() F.dispatchJoypadDown(pop, Joypad.BButton) end)
        pcall(function() F.qaButton("B", false, pn) end)
    end)
    step(10, function()
        pcall(function() F.qaButton("B", nil, pn) end)
        pcall(function() Det.setLockedMode(nil) end)
        local w = ww()
        check("5 the pad's B puts it away", not (w and w._mapPopout))
        check("5 B: the mod lets go", D.window == nil)
        keyM()
    end)
    step(1, ackWait("M (open after B)"))
    step(1, waitFor("the drawn map open (the game's Read Map action first)", function() return big() ~= nil and Y.isOwnMap(big()) end, 600))
    step(40, function()
        check("5 after B, M opens it again", big() ~= nil and Y.isOwnMap(big()))
        shot("5_drawn_reopened")
        keyM()
    end)
    step(1, ackWait("M (put away, last)"))
    step(20, function()
        local w = ww()
        check("5 and M puts it away", not (w and w._mapPopout))
        check("5 no Lua error through M, Escape, the close box and B", errs() == S.e5, errs() - S.e5)
        -- the inventory right-click: the drawn map out of the way, fresh paper in
        local m = drawnMapItem()
        if m then pcall(function() m:getContainer():DoRemoveItem(m) end) end
        S.paper2 = give("Base.SheetPaper2")
        S.lists = {}
        local function grab(cls)
            if cls and cls.open and not cls._yahQa then
                local o = cls.open
                cls._yahQa = o
                cls.open = function(self, ...) S.lists[#S.lists + 1] = self; return o(self, ...) end
            end
        end
        grab(ZeD_ContextList); grab(ZeD_ContextMenu)
        S.ctx = nil
        pcall(function() S.ctx = ISInventoryPaneContextMenu.createMenu(pn, true, { S.paper2 }, getCore():getScreenWidth() / 2, getCore():getScreenHeight() / 2) end)
    end)
    step(10, function()
        local want = getText("ContextMenu_YouAreHere_DrawMap")
        local opt = nil
        for _, o in ipairs(S.ctx and S.ctx.options or {}) do if o.name == want then opt = o end end
        check("5 the paper's right-click menu has " .. want, opt ~= nil)
        local inst = S.lists[#S.lists]
        check("5 ZeD's own menu opened for it", inst ~= nil)
        shot("5_menu_draw")
        -- pick it in ZeD's menu (its list: the row selected and confirmed, as Enter does)
        local picked = false
        if inst and inst._levels and inst._levels[1] then
            local lv = inst._levels[1]
            for i, r in ipairs(lv.rows or {}) do
                if r.def and r.def.name == want then lv.sel = i; pcall(function() inst:confirm(1) end); picked = true end
            end
        end
        if not picked and opt then say("NOTE not found in ZeD's menu rows: the game's option called"); pcall(function() opt.onSelect(opt.target, opt.param1) end)
        elseif inst and inst.close then pcall(function() inst:close() end) end
        say("NOTE picked in ZeD's menu: " .. tostring(picked))
    end)
    step(1, waitFor("the menu's drawn map", function() return drawnMapItem() ~= nil end, 900))
    step(1, waitFor("the menu's map open", function() return big() ~= nil and Y.isOwnMap(big()) end, 600))
    step(40, function()
        check("5 Draw a Map from the menu draws the map", drawnMapItem() ~= nil)
        check("5 and it opens in ZeD's paper map window", big() ~= nil and Y.isOwnMap(big()))
        shot("5_menu_drawn")
        pcall(MT.closePopout, ww())
        if ZeD_ContextList and ZeD_ContextList._yahQa then ZeD_ContextList.open = ZeD_ContextList._yahQa; ZeD_ContextList._yahQa = nil end
        if ZeD_ContextMenu and ZeD_ContextMenu._yahQa then ZeD_ContextMenu.open = ZeD_ContextMenu._yahQa; ZeD_ContextMenu._yahQa = nil end
        check("5 no Lua error with the menu", errs() == S.e5, errs() - S.e5)
    end)
end

-- put back -----------------------------------------------------------------
step(10, function()
    G = nil; FT = nil
    pcall(MT.closePopout, ww())
    if S.mapVars.allow ~= nil then SandboxVars.Map.AllowWorldMap = S.mapVars.allow end
    if S.mapVars.light ~= nil then SandboxVars.Map.MapNeedsLight = S.mapVars.light end
    local inv = p:getInventory()
    for _, it in ipairs(added) do pcall(function() local c = it:getContainer(); if c then c:DoRemoveItem(it) end end) end
    local m = drawnMapItem(); while m do pcall(function() m:getContainer():DoRemoveItem(m) end); local n = drawnMapItem(); if n == m then break end; m = n end
    for _, k in ipairs(kept) do pcall(function() k[2]:AddItem(k[1]) end) end
    pcall(function() p:setX(S.x0); p:setY(S.y0); p:setZ(S.z0); p:setLastX(S.x0); p:setLastY(S.y0); p:setLastZ(S.z0) end)
    say("NOTE put back: " .. #kept .. " things, the position, the sandbox values")
end)
step(10, function()
    Events.OnRenderTick.Remove(onRender)
    check("no Lua error over the whole run", errs() == S.e0, errs() - S.e0)
    say("RESULT " .. (fails == 0 and "PASS" or ("FAIL " .. fails)))
    pcall(function() write(REQ, tostring(seq + 1) .. "|end\n") end)
    say("DONE")
end)

local qi, wait = 1, nil
local function tick()
    if G then glideTick() end
    local s = Q[qi]
    if not s then Events.OnTick.Remove(tick); return end
    wait = (wait or s.n) - 1
    if wait > 0 then return end
    local ok, r = pcall(s.fn)
    if not ok then say("ERR step " .. qi .. ": " .. tostring(r)) end
    if ok and r == "again" then wait = 1; return end
    wait = nil
    qi = qi + 1
end
Events.OnTick.Add(tick)
