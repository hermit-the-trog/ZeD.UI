-- ZeDUI/tools/qa/collections/look_hud.lua  (Dec 22 2026, Build; tag lok; punch 326): how the HUD looks and what it costs
-- see-through. The fade's own path (ZeD_HudFade.lua's HF.run) holds the watch, the belt, the moodles, the action bar and
-- the hints at a set strength: a whole screenshot at 100, 80, 60 and 40, the windows shut, then both windows open at
-- 100 and 60; then the time of the belt, the watch and the moodles a drawn frame at 100 against 80.
--   py -3 whole_run.py 0 --look look_hud --nodebug --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local HF = ZeD.HudFade
local alpha0, live0 = HF.alpha, HF.live
local cap = 1
HF.alpha = function() return cap end
HF.live = function() return true end
local p = getPlayer()
local god = false
pcall(function() god = p:isGodMod() end)
local added, worn = {}, nil
local function give(t)
    local it = p:getInventory():AddItem(t)
    if it then added[#added + 1] = it else say("no item " .. t) end
    return it
end
local WANT = { HUNGER = 0.5, THIRST = 0.4, FATIGUE = 0.7, PANIC = 0.5, STRESS = 0.6, BOREDOM = 0.6, PAIN = 0.5 }
local was = {}
local function stats(back)
    local st = p:getStats()
    for k, f in pairs(WANT) do
        local cs = CharacterStat[k]
        if cs then
            if was[k] == nil then was[k] = st:get(cs) end
            local lo, hi = cs:getMinimumValue(), cs:getMaximumValue()
            pcall(function() st:set(cs, back and was[k] or (lo + (hi - lo) * f)) end)
        end
    end
end
local mode, frames, whole = false, 0, 0
local undo = {}
local function timeIt(el, name)
    if not el then say("not up: " .. name); return end
    local f = el.prerender
    el.prerender = function(self, ...)
        if not mode then return f(self, ...) end
        local t = getTimestampMs()
        f(self, ...)
        whole = whole + getTimestampMs() - t
        if name == "belt" then frames = frames + 1 end
    end
    undo[#undo + 1] = function() el.prerender = nil end
end
local function shot(name)
    local m = {}
    local L = ZeD.Moodles._layers and ZeD.Moodles._layers[0]
    for _, e in ipairs(L and L._list or {}) do m[#m + 1] = tostring(e.key) .. ":" .. tostring(e.level) end
    say(name .. " at " .. cap .. ", moodles " .. table.concat(m, " "))
    getCore():TakeFullScreenshot(name)
end
local function told(what)
    say(what .. "|belt, watch and moodles " .. string.format("%.3f", whole / math.max(1, frames)) .. " ms a drawn frame, " .. frames .. " frames")
end
local function go(c) cap, frames, whole, mode = c, 0, 0, true end
local function waitN(n) return function() return frames >= n end end
local steps = {
    { 500, function()
        pcall(function() p:setGodMod(false) end)
        for _, w in ipairs({ ZeD_CharacterWindow.getWindow(0), ZeD_WorldWindow.getWindow(0) }) do if w:isVisible() then w:close() end end
        local axe = give("Base.Axe"); if axe then p:setPrimaryHandItem(axe); p:setSecondaryHandItem(axe) end
        worn = give("Base.WristWatch_Left_DigitalBlack")
        if worn then local ok, e = pcall(function() p:setWornItem(worn:getBodyLocation(), worn) end); if not ok then say("watch: " .. tostring(e)) end end
        stats()
    end },
    { 2500, function() stats() end },
    { 2500, function() stats(); cap = 1; shot("look_hud_100.png") end },
    { 1500, function() stats(); cap = 0.8 end },
    { 1500, function() shot("look_hud_080.png") end },
    { 1500, function() stats(); cap = 0.6 end },
    { 1500, function() shot("look_hud_060.png") end },
    { 1500, function() stats(); cap = 0.4 end },
    { 1500, function() shot("look_hud_040.png") end },
    { 1500, function() stats(); cap = 0.6; RT.pairOpen() end },
    { 2500, function() shot("look_hud_060_windows.png") end },
    { 1500, function() cap = 1 end },
    { 1500, function() shot("look_hud_100_windows.png") end },
    { 1500, function()
        for _, w in ipairs({ ZeD_CharacterWindow.getWindow(0), ZeD_WorldWindow.getWindow(0) }) do if w:isVisible() then w:close() end end
        stats()
        timeIt(ZeD.Belt._huds[0], "belt")
        timeIt(ZeD.Watch.getInstance and ZeD.Watch.getInstance(), "watch")
        timeIt(ZeD.Moodles._layers and ZeD.Moodles._layers[0], "moodles")
    end },
    { 1500, function() go(1) end },
    { 300, function() told("at 100"); go(0.8) end, waitN(6000) },
    { 300, function() told("at 80"); go(1) end, waitN(6000) },
    { 300, function() told("at 100, again"); go(0.8) end, waitN(6000) },
    { 300, function() told("at 80, again"); mode = false end, waitN(6000) },
    { 300, function()
        for _, f in ipairs(undo) do f() end
        HF.alpha, HF.live = alpha0, live0
        stats(true)
        pcall(function() p:setGodMod(god) end)
        p:setPrimaryHandItem(nil); p:setSecondaryHandItem(nil)
        if worn then pcall(function() p:removeWornItem(worn) end) end
        for _, it in ipairs(added) do p:getInventory():Remove(it) end
        say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
    end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    local s = steps[i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] or (s[3] and not s[3]() and getTimestampMs() - at < 110000) then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
