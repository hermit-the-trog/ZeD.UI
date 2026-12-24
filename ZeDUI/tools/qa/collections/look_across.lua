-- ZeDUI/tools/qa/collections/look_across.lua  (Dec 24 2026, Build; tag lok): punch 356, K3, in the game. A craft at a
-- bench across the room, a crate beside him where he stands. The bench is opened as its right-click opens it, and Craft and
-- + are pressed where they stand, with the pointer on them. The game makes nothing when a container the craft was given
-- is more than 2.5 tiles off at its end.
--   the spinning wheel: its recipes need that very bench, and Craft is live from across the room
--   the log gone from him on the way there: refused at the block with a word, and the axe goes back in the crate
--   the World window shut as he sets off, and the game sped up while he fetches: made all the same
--   Cancel once he has the first thing: he stops, and all of it goes back in the crate
--   the chopping block: its recipes want any surface; past 3 tiles the game's own answer is no, and Craft was gray (a
--   press on it started the craft all the same)
-- It times the work too, in every build alike: the Craft tab's asking of the game (each scan's pass, the slowest frame
-- of it), the press on Craft, the start of each craft.
-- Pictures look_across_<name>.png.
--   py -3 whole_run.py 0 --look look_across --nodebug --wait 15 --gamecam [--ref <commit>]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local steps, i, at, asked, fails, S = {}, 1, getTimestampMs(), 0, 0, {}
local p = getPlayer()
local inv = p:getInventory()
local function step(ms, fn, till) steps[#steps + 1] = { ms, fn, till } end
local function check(ok, name, d) if not ok then fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "")) end
local function shot(name) step(300, function() getCore():TakeFullScreenshot("look_across_" .. name .. ".png") end); step(2500, function() end) end
local function sqAt(dx, dy) return getCell():getGridSquare(S.x + dx, S.y + dy, S.z) end
local function around(t)      -- on him and on the ground round him (what a full bag drops)
    local n = inv:getCountTypeRecurse(t)
    for dx = -8, 8 do for dy = -8, 8 do
        local s = sqAt(dx, dy); local l = s and s:getWorldObjects()
        for k = 0, (l and l:size() or 0) - 1 do local it = l:get(k):getItem(); if it and it:getFullType() == t then n = n + 1 end end
    end end
    return n
end
local function clear()
    for _, t in ipairs({ "Base.Log", "Base.Firewood", "Base.Splinters", "Base.Axe", "Base.WoolRaw", "Base.Yarn" }) do
        for _, c in ipairs({ inv, S.box }) do local l = c:getAllTypeRecurse(t); for k = 0, l:size() - 1 do p:removeFromHands(l:get(k)); l:get(k):getContainer():Remove(l:get(k)) end end
    end
end
local function bench(sq, sprite)
    local o = IsoObject.new(getCell(), sq, sprite)
    GameEntityFactory.CreateIsoObjectEntity(o, SpriteConfigManager.getObjectInfoFromSprite(sprite):getScript():getParent(), true)
    sq:AddSpecialObject(o); sq:RecalcProperties()
    return o
end
local function zone(kind)
    local w = RT.ww()
    for _, z in ipairs(w._craftState.zones or {}) do if z.type == kind then return z end end
end
local function press(kind)      -- a click where the button stands
    local z, d = zone(kind), RT.ww()._drawerPanel
    if not z then return false end
    local x, y = z.x + math.floor(z.w / 2), z.y + math.floor(z.h / 2)
    local ox, oy = getMouseX, getMouseY
    getMouseX = function() return d:getAbsoluteX() + x end
    getMouseY = function() return d:getAbsoluteY() + y end
    local ok, e = pcall(function() d:onMouseDown(x, y); d:onMouseUp(x, y) end)
    getMouseX, getMouseY = ox, oy
    if not ok then say("press: " .. tostring(e)) end
    return ok
end
-- what is timed: a function of CraftingCore's, by the game's own clock
local T = {}
local function timed(name)
    local CC = ZeD.CraftingCore
    local f, t = CC[name], { n = 0, sum = 0, max = 0 }
    T[name] = t
    CC[name] = function(...)
        local from = getTimestampMs()
        local a, b, c = f(...)
        local ms = getTimestampMs() - from
        t.n, t.sum, t.max = t.n + 1, t.sum + ms, math.max(t.max, ms)
        return a, b, c
    end
end
local function told(name, what) local t = T[name]; say("TIME " .. what .. ": " .. t.n .. " calls, " .. t.sum .. " ms together, the longest " .. t.max .. " ms"); t.n, t.sum, t.max = 0, 0, 0 end
step(100, function() timed("logicScan"); timed("checkedCraftStart") end)
-- the way there: a straight line of free squares, the two benches at its end
step(300, function()
    S.x, S.y, S.z = math.floor(p:getX()), math.floor(p:getY()), math.floor(p:getZ())
    for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
        local free = true
        for k = 1, 7 do local s = sqAt(d[1] * k, d[2] * k); if not (s and s:isFree(false) and not s:HasTree()) then free = false end end
        local b, c = sqAt(-d[1], -d[2]), sqAt(d[1] * 6 + d[2] * 3, d[2] * 6 + d[1] * 3)
        if not (b and b:isFree(false) and c and c:isFree(false)) then free = false end
        if free then S.d = d; break end
    end
    check(S.d ~= nil, "a free way of seven squares")
    local bs = sqAt(-S.d[1], -S.d[2])
    local box = IsoThumpable.new(getCell(), bs, "carpentry_01_16", false, {})
    box:setIsContainer(true); box:setIsThumpable(true); bs:AddSpecialObject(box); S.box = box:getContainer(); S.box:setExplored(true)
    S.wheel = bench(sqAt(S.d[1] * 6, S.d[2] * 6), "crafted_04_37")
    S.block = bench(sqAt(S.d[1] * 6 + S.d[2] * 3, S.d[2] * 6 + S.d[1] * 3), "crafted_02_85")
end)
step(1500, function() RT.pairOpen() end)
step(1200, function() check(RT.worldTab("craft"), "the Craft tab") end)
step(1500, function() end)
local function case(name, which, recipe, out, each, qty, put, o)
    o = o or {}
    local lose = o.lose
    local file = name:gsub("[ ,]+", "_")
    step(300, function()
        ISTimedActionQueue.clear(p); ZeD.Stations.unbind(p); clear()
        p:setX(S.x + 0.5); p:setY(S.y + 0.5); p:setLastX(S.x + 0.5); p:setLastY(S.y + 0.5)
        put()
    end)
    -- (a step aside and back: the game lists the crates beside him anew when he comes to another square)
    step(300, function() p:setX(S.x + S.d[1] + 0.5); p:setY(S.y + S.d[2] + 0.5) end)
    step(1500, function() p:setX(S.x + 0.5); p:setY(S.y + 0.5) end)
    step(1500, function() ISEntityUI.OpenWindow(p, S[which]) end)
    step(2500, function()
        local st = ZeD.Stations.current(p)
        check(st and st.kind == "bench" and st.obj == S[which], name .. ": the bench is open", st and st.name)
        ZeD.CraftingCore.openCraft(RT.ww()._craftState, recipe)
    end)
    step(2500, function() for _ = 2, qty do press("action_inc") end end)
    step(1500, function()
        local w = RT.ww(); local l, has = ZeD.CraftingCore.craftContainers(p), false
        for k = 0, l:size() - 1 do if l:get(k) == S.box then has = true end end
        check(has, name .. ": the craft is given the crate", l:size() .. " containers")
        local rd = w._craftCache and w._craftCache.byName and w._craftCache.byName[recipe] or {}
        local live = rd.status == "craftable" and rd.canStart ~= false and rd.learned ~= false and not rd.busy
        say(name .. ": Craft is " .. (live and "live" or "gray") .. " (" .. tostring(rd.status) .. ", can start " .. tostring(rd.canStart) .. "), amount " .. tostring(w._craftState.qty) .. " of at most " .. tostring(w._craftState._maxQty))
        check(live, name .. ": Craft is live")
        S.base, S.from, S.walked, S.quiet = around(out), math.floor(p:getX()) .. "," .. math.floor(p:getY()), false, 0
    end)
    shot(file .. "_before")
    step(300, function()
        local from = getTimestampMs()
        check(press("action_build"), name .. ": Craft pressed")
        say("TIME " .. name .. ": the press took " .. getTimestampMs() - from .. " ms")
    end)
    if o.shut then step(700, function() ZeD_WorldWindow.close(0); check(not ZeD_WorldWindow.isOpen(0), name .. ": the World window is shut") end) end
    if o.speed then step(50, function() setGameSpeed(o.speed); check(getGameSpeed() == o.speed, name .. ": the game at speed " .. o.speed) end) end
    if o.cancel then
        step(50, function()
            if inv:getCountTypeRecurse("Base.Log") + inv:getCountTypeRecurse("Base.Axe") == 0 then return false end
            check(ZeD.CraftingCore.cancelCraft(RT.ww(), p), name .. ": Cancel")
            return true
        end, 9000)
    end
    if lose then      -- (taken from him as soon as he has it)
        step(50, function()
            local it = inv:getFirstTypeRecurse(lose)
            if it then p:removeFromHands(it); it:getContainer():Remove(it); return true end
        end, 9000)
    end
    step(3000, function() end)
    step(500, function()      -- until he has stood idle for four seconds
        if math.floor(p:getX()) .. "," .. math.floor(p:getY()) ~= S.from then S.walked = true end
        S.quiet = ISTimedActionQueue.isPlayerDoingAction(p) and 0 or S.quiet + 1
        return S.quiet >= 8
    end, 180000)
    step(300, function()
        local made = around(out) - S.base
        say(name .. ": the game's speed is " .. getGameSpeed()); setGameSpeed(1)
        if o.cancel then
            local a, l = S.box:getCountTypeRecurse("Base.Axe"), S.box:getCountTypeRecurse("Base.Log")
            check(made == 0 and a == 1 and l == 1 and not S.walked, name .. ": nothing made, all of it in the crate, he stayed", made .. " made, axes " .. a .. " and logs " .. l .. " in the crate, " .. (S.walked and "he walked" or "he stayed"))
            return
        end
        if lose then check(made == 0 and S.box:getCountTypeRecurse("Base.Axe") == 1, name .. ": nothing made, the axe in the crate", made .. " made, axes in the crate " .. S.box:getCountTypeRecurse("Base.Axe") .. ", on him " .. inv:getCountTypeRecurse("Base.Axe")); return end
        check(made >= each * qty, name .. ": made", made .. " of " .. each * qty .. ", " .. (S.walked and "he walked there" or "he did not walk") .. ", in the crate now " .. S.box:getItems():size())
    end)
    shot(file .. "_after")
end
local function wool(c, n) for _ = 1, n do c:AddItem("Base.WoolRaw") end end
case("wheel, from the crate", "wheel", "SpinYarnFromWool", "Base.Yarn", 1, 1, function() wool(S.box, 1) end)
case("wheel, on him", "wheel", "SpinYarnFromWool", "Base.Yarn", 1, 1, function() wool(inv, 1) end)
case("wheel, two from the crate", "wheel", "SpinYarnFromWool", "Base.Yarn", 1, 2, function() wool(S.box, 2) end)
case("block, from the crate", "block", "ChopLog", "Base.Firewood", 6, 1, function() S.box:AddItem("Base.Log"); S.box:AddItem("Base.Axe") end)
case("block, the log lost on the way", "block", "ChopLog", "Base.Firewood", 6, 1, function() S.box:AddItem("Base.Log"); S.box:AddItem("Base.Axe") end, { lose = "Base.Log" })
case("wheel, the window shut", "wheel", "SpinYarnFromWool", "Base.Yarn", 1, 1, function() wool(S.box, 1) end, { shut = true })
case("wheel, sped up", "wheel", "SpinYarnFromWool", "Base.Yarn", 1, 2, function() wool(S.box, 2) end, { speed = 3 })
case("block, cancelled", "block", "ChopLog", "Base.Firewood", 6, 1, function() S.box:AddItem("Base.Log"); S.box:AddItem("Base.Axe") end, { cancel = true })
-- the tab opened anew on the bench across the room and with none, the game asked about every recipe again each time
for _, far in ipairs({ true, false }) do
    step(300, function()
        ISTimedActionQueue.clear(p); ZeD.Stations.unbind(p); clear()
        p:setX(S.x + 0.5); p:setY(S.y + 0.5); p:setLastX(S.x + 0.5); p:setLastY(S.y + 0.5)
        for _ = 1, 20 do S.box:AddItem("Base.Log") end
    end)
    step(1500, function() if far then ISEntityUI.OpenWindow(p, S.wheel) else ZeD.Stations.unbind(p) end end)
    step(3000, function() T.logicScan.n, T.logicScan.sum, T.logicScan.max = 0, 0, 0 end)
    for _ = 1, 10 do step(1200, function() local w = RT.ww(); w._craftLogic, w._craftLogicAt = nil, nil end) end
    step(1500, function() told("logicScan", "the Craft tab asking the game, " .. (far and "a bench across the room" or "no bench") .. ", ten times anew") end)
end
step(100, function() told("checkedCraftStart", "the start of a craft") end)
step(500, function() say("VERDICT " .. (fails == 0 and "PASS" or "FAIL")) end)
local tick
tick = function()
    local s, now = steps[i], getTimestampMs()
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if s[3] then
        if now - asked < s[1] then return end
        asked = now
        local ok, done = pcall(s[2])
        if ok and not done and now - at < s[3] then return end
        if not ok then fails = fails + 1; say("FAIL step " .. i .. ": " .. tostring(done)) end
        i = i + 1; at = now
        return
    end
    if now - at < s[1] then return end
    i = i + 1; at = now
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start, " .. #steps .. " steps")
