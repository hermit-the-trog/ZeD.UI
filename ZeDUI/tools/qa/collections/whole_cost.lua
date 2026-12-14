-- ZeDUI/tools/qa/collections/whole_cost.lua  (Dec 14 2026, Build; tag wco): what the frame goes to OUTSIDE ZeD's own functions
-- (perf_fnprof_now.lua has those), with a whole collection on: both windows shut, then open. 600 frames each:
--   SECT     the frame, and the part from OnPreUIDraw to OnPostUIDraw (all of the interface's drawing)
--   EL       every interface element on screen or hidden (the game's, ZeD's, the mods'): update, prerender, render, own time
--   FN       the game's own window classes' functions, whoever calls them (a mod's hook is inside): ms and calls a frame
--   EV       how many times a frame the window events fire
-- Timers cost time: read the numbers as shares. grep "ZEDQA wco". Ends "ZEDQA wco DONE".
local function say(s) print("ZEDQA wco " .. tostring(s)) end
local W = { on = false, frames = 0, acc = {}, n = {}, undo = {} }
local now = getTimestampMs
local function timed(t, k, key)
    local f = t[k]
    if type(f) ~= "function" then return end
    local had = rawget(t, k)
    local function done(t0, ...)
        W.acc[key] = (W.acc[key] or 0) + (now() - t0)
        W.n[key] = (W.n[key] or 0) + 1
        return ...
    end
    t[k] = function(...)
        if not W.on then return f(...) end
        return done(now(), f(...))
    end
    W.undo[#W.undo + 1] = { t, k, had }
end
local function nameOf(t)
    for _, k in ipairs({ "Type", "name", "title", "_zedName" }) do
        if type(t[k]) == "string" and t[k] ~= "" and t[k] ~= "ISUIElement" and t[k] ~= "ISPanel" then return t[k] end
    end
    return tostring(t.Type or "?")
end
local seen
local function walk(t, path, depth)
    if type(t) ~= "table" or seen[t] or depth > 6 then return end
    seen[t] = true
    local nm = path .. "/" .. nameOf(t)
    for _, k in ipairs({ "update", "prerender", "render" }) do timed(t, k, "EL|" .. nm .. "|" .. k) end
    if type(t.children) == "table" then for _, c in pairs(t.children) do walk(c, nm, depth + 1) end end
end
local function elements()
    seen = {}
    local l, n = UIManager.getUI(), 0
    for i = 0, l:size() - 1 do
        local ok, t = pcall(function() return l:get(i):getTable() end)
        if ok and t then n = n + 1; walk(t, "", 0) end
    end
    say("top elements " .. l:size() .. ", with a table " .. n)
end
local function undo()
    for i = #W.undo, 1, -1 do local u = W.undo[i]; u[1][u[2]] = u[3] end
    W.undo = {}
end
local CLASSES = { "ISInventoryPage", "ISInventoryPane", "ISInventoryPaneContextMenu", "ISWorldObjectContextMenu", "ISContextMenu", "ISToolTipInv",
    "ISToolTip", "ISHotbar", "ISEquippedItem", "ISCharacterInfoWindow", "ISHealthPanel", "ISCharacterScreen", "ISInventoryTransferAction" }
local function classes()
    for _, c in ipairs(CLASSES) do
        local t = _G[c]
        if type(t) == "table" then
            local ks = {}
            for k, v in pairs(t) do if type(v) == "function" and type(k) == "string" then ks[#ks + 1] = k end end
            for _, k in ipairs(ks) do timed(t, k, "FN|" .. c .. "." .. k) end
        end
    end
end
local EV = {}
local evs = { "OnRefreshInventoryWindowContainers", "OnContainerUpdate", "OnClothingUpdated", "OnTick", "OnPlayerUpdate", "OnFillInventoryObjectContextMenu" }
for _, e in ipairs(evs) do
    if Events[e] then Events[e].Add(function() if W.on then EV[e] = (EV[e] or 0) + 1 end end) end
end
local ui0, last
local function pre() ui0 = now() end
local function post()
    if W.on and ui0 then W.acc["SECT|interface drawing"] = (W.acc["SECT|interface drawing"] or 0) + (now() - ui0) end
end
Events.OnPreUIDraw.Add(pre)
Events.OnPostUIDraw.Add(post)
local function report(what)
    local f = math.max(1, W.frames)
    local rows = {}
    for k, v in pairs(W.acc) do rows[#rows + 1] = { k, v / f, (W.n[k] or f) / f } end
    table.sort(rows, function(a, b) return a[2] > b[2] end)
    say(what .. " frames " .. W.frames)
    local shown = 0
    for _, r in ipairs(rows) do
        if shown < 45 and r[2] >= 0.01 then shown = shown + 1; say(string.format("%s|%.3f ms/frame|%.2f calls/frame|%s", what, r[2], r[3], r[1])) end
    end
    table.sort(rows, function(a, b) return a[3] > b[3] end)
    for i = 1, math.min(12, #rows) do local r = rows[i]; say(string.format("%s|CALLS|%.2f calls/frame|%.3f ms/frame|%s", what, r[3], r[2], r[1])) end
    for k, v in pairs(EV) do say(string.format("%s|EV|%.3f a frame|%s", what, v / f, k)) end
    W.acc, W.n, W.frames, EV = {}, {}, 0, {}
end
local function windows(open)
    if ZeD_CharacterWindow then
        if ZeD_CharacterWindow.isOpen(0) ~= open then ZeD_CharacterWindow.toggleBothPaired(0) end
        return
    end
    for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do
        w:setVisible(open)
        if open then w.isCollapsed = false; w.pin = true; w:clearMaxDrawHeight() end
    end
end
-- plain frames first (no timers on), then the same with the timers
local steps = {}
local function state(what, open)
    steps[#steps + 1] = { 2, function() windows(open) end }
    steps[#steps + 1] = { 120, function() W.plain0, W.plainN = now(), 0 end }
    steps[#steps + 1] = { 400, function()
        say(string.format("%s|PLAIN|%.2f ms a frame", what, (now() - W.plain0) / math.max(1, W.plainN)))
        classes(); elements()
    end }
    steps[#steps + 1] = { 30, function() W.on = true; last = now() end }
    steps[#steps + 1] = { 600, function()
        W.on = false
        W.acc["SECT|the whole frame"] = now() - last
        report(what); undo()
    end }
end
state("shut", false)
state("open", true)
local i, wait, tick = 1, nil, nil
tick = function()
    if W.on then W.frames = W.frames + 1 end
    if W.plainN then W.plainN = W.plainN + 1 end
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick); Events.OnPreUIDraw.Remove(pre); Events.OnPostUIDraw.Remove(post)
        say("DONE")
        return
    end
    wait = (wait or s[1]) - 1
    if wait > 0 then return end
    i, wait = i + 1, nil
    local ok, e = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(e)); W.on = false; undo() end
end
getCore():setFramerate(1)
if getGameSpeed() <= 0 then setGameSpeed(1) end
Events.OnRenderTick.Add(tick)
