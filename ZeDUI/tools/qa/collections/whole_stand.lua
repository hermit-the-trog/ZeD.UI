-- ZeDUI/tools/qa/collections/whole_stand.lua  (Dec 13 2026, Build; tag wst): a whole collection on (whole_run.py), with ZeD-GUI
-- or with the game's own windows: which mods are on, the errors while loading, the Java memory in use, and frames standing
-- still with the inventory and loot windows shut and then open. The same measures both ways. Needs nothing of ZeD's.
-- grep "ZEDQA wst".
local function say(s) print("ZEDQA wst " .. tostring(s)) end
local zed = ZeD_CharacterWindow ~= nil
local M = { n = 0, sum = 0, worst = 0, over = 0 }
local function reset() M = { n = 0, sum = 0, worst = 0, over = 0 } end
local function frame()
    local t = getTimestampMs()
    if M.last then
        local d = t - M.last
        M.n, M.sum = M.n + 1, M.sum + d
        if d > M.worst then M.worst = d end
        if d > 50 then M.over = M.over + 1 end
    end
    M.last = t
end
local function report(what)
    say(string.format("FRAMES %s: %d fps, worst %d ms, %d over 50 ms in %d s", what, math.floor(M.n * 1000 / math.max(1, M.sum)), M.worst, M.over, math.floor(M.sum / 1000)))
end
local function mem(what)
    pcall(collectgarbage, "collect")      -- (what is kept, not what waits to be thrown away)
    local ok, used, free, total = pcall(collectgarbage, "count")
    say("MEMORY " .. what .. ": " .. (ok and (tostring(used) .. " used, " .. tostring(free) .. " free, " .. tostring(total) .. " total (KB)") or "not told"))
end
local function windows(open)
    if zed then
        if ZeD_CharacterWindow.isOpen(0) ~= open then ZeD_CharacterWindow.toggleBothPaired(0) end
        return
    end
    for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do
        w:setVisible(open)
        if open then w.isCollapsed = false; w.pin = true; w:clearMaxDrawHeight() end
    end
end
local steps = {
    { 0, function()
        local a, l = getActivatedMods(), {}
        for i = 0, a:size() - 1 do l[#l + 1] = tostring(a:get(i)) end
        say("mods on: " .. #l)
        for i = 1, #l, 40 do say("ON " .. table.concat(l, " ", i, math.min(#l, i + 39))) end
        say("errors while loading: " .. tostring(getLuaDebuggerErrorCount()))
        pcall(function() local p = getPlayer(); p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
        getCore():setFramerate(1)
        pcall(function() UIManager.getDebugConsole():setVisible(false) end)      -- (debug mode's console, up in some runs and not in others)
        pcall(function() if ZeD.DebugConsole.isOpen() then ZeD.DebugConsole.close() end end)
        windows(false)
    end },
    { 8000, function() mem("windows shut"); reset() end },
    { 10000, function() report("windows shut"); windows(true) end },
    { 5000, reset },
    { 10000, function()
        report("windows open"); mem("windows open")
        getCore():TakeFullScreenshot("whole_" .. (zed and "zed" or "game") .. ".png")
    end },
    { 4000, function() say("errors at the end: " .. tostring(getLuaDebuggerErrorCount())) end },
}
local at, i, tick = getTimestampMs(), 1, nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        say("DONE")
        return
    end
    if getTimestampMs() - at < s[1] then return end
    i, at = i + 1, getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(e)) end
    M.last = nil
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnRenderTick.Add(tick)
-- every fault ZeD counts toward safe mode, once each, as a line the report keeps (a list's own errors can fill the
-- console until the game starts a new one: the Maps tab's fault with 308 mods was lost that way)
if ZeD and ZeD.Safe and ZeD.Safe.fault and not ZeD.Safe._qaWrapped then
    ZeD.Safe._qaWrapped = true
    local f0, seen, n = ZeD.Safe.fault, {}, 0
    ZeD.Safe.fault = function(key, msg, ...)
        local k = tostring(key) .. " | " .. tostring(msg)
        if not seen[k] and n < 40 then seen[k] = true; n = n + 1; print("ZEDQA wst FAULT " .. k) end
        return f0(key, msg, ...)
    end
end
