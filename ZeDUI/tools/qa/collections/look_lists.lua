-- ZeDUI/tools/qa/collections/look_lists.lua  (Dec 14 2026, Build; tag lok; Dec 22: more scenes): where the two item lists'
-- drawing time goes, section by section. look_lists.patch.json puts the marks (ZEDPM) into the run's own copy of
-- InventoryRenderer.lua; the repo's is never touched. The clock is in whole ms: some hundred drawn frames a scene even it out.
--   py -3 whole_run.py 0 --look look_lists --nodebug --high --wait
-- Scenes: nothing happening; a list of 120 with the pointer resting on a thing; the pointer drawn down it; 40 things put
-- back one after another. For each: both panels' whole drawing, then every section of each (ms a drawn frame, times a frame).
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now, flr = getTimestampMs, math.floor
local p = getPlayer()
local P = { on = false, last = 0, acc = {}, n = {}, who = "?" }
function ZEDPM(name)
    if not P.on then return end
    local t = now()
    if name then name = P.who .. " " .. name; P.acc[name] = (P.acc[name] or 0) + t - P.last; P.n[name] = (P.n[name] or 0) + 1 end
    P.last = t
end
local whole, frames = {}, {}
local held = {}
local function wrap(panel, who)
    if not panel or panel._lokP then return end
    local f = panel._onPrerender
    if not f then return end
    panel._lokP = f
    held[#held + 1] = panel
    whole[who], frames[who] = 0, 0
    panel._onPrerender = function(self)
        P.who = who
        local t = now()
        f(self)
        whole[who] = whole[who] + now() - t; frames[who] = frames[who] + 1
    end
end
local function start() P.on, P.acc, P.n = true, {}, {}; for k in pairs(whole) do whole[k], frames[k] = 0, 0 end end
local function report(scene)
    P.on = false
    for k, v in pairs(whole) do
        say(scene .. " | " .. k .. " | whole | " .. string.format("%.3f", v / math.max(1, frames[k])) .. " ms a drawn frame, " .. frames[k] .. " frames")
    end
    local ks = {}
    for k in pairs(P.acc) do ks[#ks + 1] = k end
    table.sort(ks)
    for _, k in ipairs(ks) do
        local who = k:sub(1, 1) == "c" and "char" or "world"
        say(scene .. " | " .. k .. " | " .. string.format("%.3f ms | %.1f a frame", P.acc[k] / math.max(1, frames[who]), P.n[k] / math.max(1, frames[who])))
    end
end
-- the script's own pointer (look_drops.lua's)
local point, sweep, realX, realY, realOver = nil, nil, getMouseX, getMouseY, ISUIElement.isMouseOver
local function pointer(x, y)
    sweep = nil
    if not x then
        if point then getMouseX, getMouseY, ISUIElement.isMouseOver = realX, realY, realOver; point = nil end
        return
    end
    if not point then
        getMouseX = function() return point[1] end
        getMouseY = function() return point[2] end
        ISUIElement.isMouseOver = function(self) return self.javaObject ~= nil and self:isPointOver(point[1], point[2]) == true end
    end
    point = { flr(x), flr(y) }
end
local THINGS = { "Base.Nails", "Base.Plank", "Base.TinnedBeans", "Base.Bandage", "Base.Screwdriver", "Base.Hammer", "Base.Book", "Base.Battery",
    "Base.Pen", "Base.Socks_Ankle", "Base.Apple", "Base.Lighter", "Base.RippedSheets", "Base.Wire", "Base.DuctTape", "Base.Axe", "Base.Pistol",
    "Base.Saucepan", "Base.Tshirt_DefaultTEXTURE", "Base.Bullets9mm", "Base.WaterBottle", "Base.Needle", "Base.Crowbar", "Base.Magazine",
    "Base.Notebook", "Base.Pop", "Base.Crisps", "Base.Belt2", "Base.Shoes_Black", "Base.Hat_BaseballCap", "Base.Garbagebag", "Base.Matches",
    "Base.Candle", "Base.Soap2", "Base.Towel", "Base.KitchenKnife", "Base.Spoon", "Base.Pan", "Base.Rope", "Base.Doll" }
local objs, bag = {}, {}
local function crate(x, y, n)
    local sq, o = getCell():getGridSquare(flr(x), flr(y), 0), nil
    pcall(function()
        o = IsoObject.new(getCell(), sq, "carpentry_01_16")
        o:createContainersFromSpriteProperties()
        sq:AddTileObject(o)
        o:getContainer():setExplored(true)
    end)
    objs[#objs + 1] = o
    for i = 1, n do pcall(function() o:getContainer():AddItem(THINGS[(i - 1) % #THINGS + 1]) end) end
    return o:getContainer()
end
local function busy()
    local q = nil
    pcall(function() q = ISTimedActionQueue.getTimedActionQueue(p) end)
    return q ~= nil and q.queue ~= nil and #q.queue > 0
end
local list = function() return RT.ww() and RT.ww()._mainContent end
local big, small
local SEC = 12000
local steps = {
    { 500, function() RT.pairOpen() end },
    { 3000, function()
        wrap(RT.cw()._contentPanel, "char"); wrap(RT.ww()._contentPanel, "world")
        local a, b = RT.cw()._contentPanel, RT.ww()._contentPanel
        say("rows char " .. tostring(a._flatItems and #a._flatItems) .. ", world " .. tostring(b._flatItems and #b._flatItems))
        start()
    end },
    { SEC, function() report("rest"); big = crate(p:getX() + 1, p:getY(), 120); small = crate(p:getX() - 1, p:getY(), 0); pcall(ZeD_WorldWindow.selectContainer, big, 200, 0) end },
    { 3000, function() start() end },
    { SEC, function()
        report("120 at rest")
        local c = list(); pointer(c:getAbsoluteX() + c:getWidth() * 0.4, c:getAbsoluteY() + c:getHeight() * 0.5)
    end },
    { 1500, function() start() end },
    { SEC, function()
        report("120, pointer resting")
        local c = list()
        sweep = { t0 = now(), ms = 6000, y0 = c:getAbsoluteY() + c:getHeight() * 0.2, y1 = c:getAbsoluteY() + c:getHeight() * 0.9 }
        start()
    end },
    { SEC, function()
        report("120, pointer drawn"); pointer(nil)
        for i = 1, 40 do pcall(function() bag[#bag + 1] = p:getInventory():AddItem(THINGS[i]) end) end
        pcall(ZeD_WorldWindow.selectContainer, small, 200, 0)
    end },
    { 2000, function()
        for _, it in ipairs(bag) do pcall(function() ISTimedActionQueue.add(ISInventoryTransferAction:new(p, it, p:getInventory(), small)) end) end
        start()
    end },
    { 40000, function() report("40 put back") end, function() return not busy() end },
    { 1000, function()
        for _, q in ipairs(held) do q._onPrerender = q._lokP; q._lokP = nil end
        for _, it in ipairs(bag) do pcall(function() it:getContainer():Remove(it) end) end
        for _, o in ipairs(objs) do pcall(function() o:getSquare():transmitRemoveItemFromSquare(o) end) end
        say("VERDICT PASS")
    end },
}
local at, i, tick = now(), 1, nil
tick = function()
    if sweep and point then
        local f = ((now() - sweep.t0) % sweep.ms) / sweep.ms
        f = f < 0.5 and f * 2 or 2 - f * 2
        point[2] = flr(sweep.y0 + (sweep.y1 - sweep.y0) * f)
    end
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    local d = now() - at
    if s[3] then if d < 1000 or (not s[3]() and d < s[1]) then return end elseif d < s[1] then return end
    i = i + 1; at = now()
    local ok, e = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(e)) end
end
Events.OnTickEvenPaused.Add(tick)
say("start")
