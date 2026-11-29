-- ZeDUI/tools/qa/mem_marks.lua  (Nov 29 2026, QA; tag mem): the in-game half of Build's memory tests
-- (feat/heap-probe: heap_probe.py watch + zedmem_census.lua's ZeDMem). The chain puts zedmem_census.lua in front of
-- this file, so ZeDMem is there. At each mark the game waits while heap_probe.py runs two full GCs and saves the heap
-- and the class histogram. Marks, in order (the main menu's "menu" mark is mem_menu.lua's, a launch of its own):
--   ingame_60s        a minute standing after the load
--   worldwin_open     the Character and World windows open (ZeD off: the game's inventory and loot pages)
--   maps_tab          the World window's Maps tab drawn 10 s (ZeD off: the game's world map open 10 s)
--   popout_1 .. _5    after each of five cycles: the map pop-out opened and closed (ZeD off: the game's world map
--                     closed and opened)
--   map_popout_x5     after the five cycles
--   all_tabs_walked   every World tab shown 3 s, back to Loot (ZeD off: nothing to walk, the same wait)
--   charwin_all_tabs  every Character tab shown 3 s (ZeD off: every tab of the game's character info window)
--   play_10min        the windows shut, ten minutes standing in game
-- With ZeD on, ZeDMem.census runs at maps_tab and at play_10min (its "[ZEDMEM-CENSUS]" lines). The game is kept
-- unpaused (a paused game holds off the mods' own ticks). grep "ZEDQA mem".
local tag = "mem"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local ZEDON = (ZeD ~= nil and ZeD_CharacterWindow ~= nil and ZeD_WorldWindow ~= nil)
local PN = 0
local S = { t = 0, wait = nil, i = 0, busy = false, popN = 0 }
local function now() local t = 0; pcall(function() t = getTimestampMs() end); return t end
local function act(what, fn)
    local ok, err = pcall(fn)
    say("NOTE " .. what .. (ok and "" or (" (did not run: " .. tostring(err) .. ")")))
end
if not ZeDMem then
    say("ERR ZeDMem is not loaded (zedmem_census.lua goes in front of this file)")
    say("VERDICT FAIL 1"); say("DONE")
    return
end
say("NOTE ZeD " .. (ZEDON and "on" or "off"))

local function cw() local w = nil; pcall(function() w = ZeD_CharacterWindow.getWindow(PN) end); return w end
local function ww() local w = nil; pcall(function() w = ZeD_WorldWindow.getWindow(PN) end); return w end
local function pairOpen() local o = false; pcall(function() o = ZeD_CharacterWindow.isOpen(PN) end); return o end
local function tabs(strip)
    local out = {}
    for _, z in ipairs(strip and strip._hitZones or {}) do
        local id = type(z.id) == "string" and z.id:match("^tab:(.+)$")
        if id then out[#out + 1] = id end
    end
    return out
end
local function goTab(win, strip, tab)
    for _, z in ipairs(strip and strip._hitZones or {}) do
        if z.id == "tab:" .. tab then
            if win._activeTab ~= tab or (tab ~= "loot" and win._drawerOpen == false) then strip:onMouseDown(z.x + 2, z.y + 2) end
            return true
        end
    end
    return false
end
local function census(at)
    if not ZEDON then return end
    say("NOTE census at " .. at)
    act("ZeDMem.census at " .. at, function() ZeDMem.census(40) end)
end
local function vanillaMapOpen() local o = false; pcall(function() o = ISWorldMap_instance ~= nil and ISWorldMap_instance:isVisible() end); return o end

-- the plan: each entry is { seconds to wait first, what to do } or { mark = name }
local P = {}
local function add(sec, fn) P[#P + 1] = { sec = sec, fn = fn } end
local function mark(name, after) P[#P + 1] = { mark = name, after = after } end

add(60, function() end)
mark("ingame_60s")
add(1, function()
    if ZEDON then act("the Character and World windows opened", function() if not pairOpen() then ZeD_CharacterWindow.toggleBothPaired(PN) end end)
    else act("the game's inventory and loot pages shown", function()
        local inv, loot = getPlayerInventory(PN), getPlayerLoot(PN)
        if inv then inv:setVisible(true) end
        if loot then loot:setVisible(true) end
    end) end
end)
add(5, function() end)
mark("worldwin_open")
add(1, function()
    if ZEDON then act("the World window's Maps tab", function() if not goTab(ww(), ww()._actionTabStrip, "maps") then error("no Maps tab on the strip") end end)
    else act("the game's world map opened", function() ISWorldMap.ShowWorldMap(PN) end) end
end)
add(10, function()
    if ZEDON then local w = ww(); say("NOTE World tab now " .. tostring(w and w._activeTab))
    else say("NOTE the game's world map open: " .. tostring(vanillaMapOpen())) end
end)
mark("maps_tab", function() census("maps_tab") end)
for k = 1, 5 do
    add(1, function()
        if ZEDON then act("pop-out " .. k .. " opened", function() ZeD.MapsTab.openPopout(ww()) end)
        else act("the game's world map " .. k .. " closed", function() if ISWorldMap_instance then ISWorldMap_instance:close() end end) end
    end)
    add(3, function()
        if ZEDON then act("pop-out " .. k .. " closed (was open: " .. tostring(ww() and ww()._mapPopout ~= nil) .. ")", function() ZeD.MapsTab.closePopout(ww(), true) end)
        else act("the game's world map " .. k .. " opened", function() ISWorldMap.ShowWorldMap(PN) end) end
    end)
    add(2, function() end)
    -- (Build, Nov 29: a mark after each cycle, so a step per pop-out shows: each open builds a new ZeD_WorldMap)
    mark("popout_" .. k)
end
add(1, function()
    if not ZEDON then act("the game's world map closed", function() if ISWorldMap_instance then ISWorldMap_instance:close() end end) end
end)
mark("map_popout_x5")
-- every World tab, then every Character tab (the lists are read when the walk starts)
local walk = { w = nil, c = nil }
add(1, function()
    if ZEDON then
        walk.w = tabs(ww() and ww()._actionTabStrip)
        say("NOTE World tabs: " .. table.concat(walk.w, " "))
    end
end)
for k = 1, 16 do
    add(3, function()
        local id = walk.w and walk.w[k]
        if id then act("World tab " .. id, function() goTab(ww(), ww()._actionTabStrip, id) end) end
    end)
end
add(3, function() if ZEDON then act("World tab back to loot", function() goTab(ww(), ww()._actionTabStrip, "loot") end) end end)
mark("all_tabs_walked")
add(1, function()
    if ZEDON then
        walk.c = tabs(cw() and cw()._tabStripPanel)
        say("NOTE Character tabs: " .. table.concat(walk.c, " "))
    else
        act("the game's character info window shown", function()
            local info = getPlayerInfoPanel(PN)
            info:setVisible(true)
            walk.c = {}
            for _, v in ipairs(info.panel.viewList or {}) do walk.c[#walk.c + 1] = v.name end
            say("NOTE character info tabs: " .. table.concat(walk.c, " | "))
        end)
    end
end)
for k = 1, 16 do
    add(3, function()
        local id = walk.c and walk.c[k]
        if not id then return end
        if ZEDON then act("Character tab " .. id, function() goTab(cw(), cw()._tabStripPanel, id) end)
        else act("character info tab " .. id, function() getPlayerInfoPanel(PN).panel:activateView(id) end) end
    end)
end
mark("charwin_all_tabs")
add(1, function()
    if ZEDON then
        act("Character tab back to loot", function() goTab(cw(), cw()._tabStripPanel, "loot") end)
        act("the windows shut", function() if pairOpen() then ZeD_CharacterWindow.toggleBothPaired(PN) end end)
    else
        act("the game's windows hidden", function()
            getPlayerInfoPanel(PN):setVisible(false)
            local inv, loot = getPlayerInventory(PN), getPlayerLoot(PN)
            if inv then inv:setVisible(false) end
            if loot then loot:setVisible(false) end
        end)
    end
end)
add(600, function() end)
mark("play_10min", function() census("play_10min") end)

local function onTick()
    S.t = S.t + 1
    -- (as sw_base.lua: a paused game is put back to speed 1, so play goes on and the mods' ticks run)
    if S.t % 60 == 2 then
        local paused = false
        pcall(function() paused = isGamePaused() end)
        if paused and not S.busy then
            S.unpaused = (S.unpaused or 0) + 1
            pcall(function() local sc = UIManager.getSpeedControls(); if sc then sc:SetCurrentGameSpeed(1) end end)
            if S.unpaused <= 3 then say("NOTE the game was paused at tick " .. S.t .. ": speed put to 1") end
        end
    end
    if S.busy then return end
    if S.i == 0 then S.i = 1; S.at = now() end
    local e = P[S.i]
    if not e then
        Events.OnTickEvenPaused.Remove(onTick)
        S.busy = true
        ZeDMem.mark("end", function()
            say("NOTE every mark reached")
            say("VERDICT PASS " .. #P); say("DONE")
        end)
        return
    end
    if e.mark then
        S.busy = true
        say("NOTE mark " .. e.mark .. " at " .. math.floor((now() - S.t0) / 1000) .. " s")
        ZeDMem.mark(e.mark, function()
            if e.after then e.after() end
            S.busy = false; S.i = S.i + 1; S.at = now()
        end)
        return
    end
    if now() - S.at >= e.sec * 1000 then
        local ok, err = pcall(e.fn)
        if not ok then say("NOTE step " .. S.i .. " did not run: " .. tostring(err)) end
        S.i = S.i + 1; S.at = now()
    end
end
S.t0 = now()
say("start")
Events.OnTickEvenPaused.Add(onTick)
