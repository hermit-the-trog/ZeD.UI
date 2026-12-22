-- ZeDUI/tools/qa/collections/look_first.lua  (Dec 22 2026, Build; tag lok): the first openings. A thing opened for the first time
-- after the game loads can take a long frame that never comes back (the map 290 ms, the Vehicle tab 190 in a release test on a
-- busy PC). Here each is opened, put away and opened again, and for each the longest frame of the second after it is written:
--   FIRST <what> | first <ms> (the frames of 12 ms and over) | again <ms> (...)
-- The catcher names what is in each frame of 12 ms and over ("at AT first <what>"):
--   py -3 whole_run.py 0 --look look_first --watch --nodebug --high            (--watch named: ZeD's own functions too)
--   py -3 whole_run.py 0 --look look_first --watch --nodebug --high --game     the game's own windows, those it has
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local now, flr = getTimestampMs, math.floor
local p = getPlayer()
local zed = ZeD_CharacterWindow ~= nil and RT ~= nil
if ZEDQA_FW then ZEDQA_FW.long = 12 end
local steps, res, order = {}, {}, {}
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local cur, last = nil, nil
local function frame()
    local t = now()
    if last and cur then
        local d = t - last
        if d > cur.worst then cur.worst = d end
        if d >= 12 then cur.list[#cur.list + 1] = tostring(d) end
    end
    last = t
end
local function begin(what, round)
    say("AT " .. (round == 1 and "first " or "again ") .. what)
    cur = { worst = 0, list = {} }
    if not res[what] then res[what] = {}; order[#order + 1] = what end
    res[what][round] = cur
end
local function over() cur = nil; say("AT between") end
-- open: does it; shut: puts it away. Each has a second of its own.
local round = 1
local function try(what, open, shut)
    local r = round
    step(350, function()
        begin(what, r)
        local t0 = now()
        local ok, e = pcall(open)
        if not ok then say("could not open " .. what .. ": " .. tostring(e)) end
        res[what][r].call = now() - t0
    end)
    step(1000, function() over(); if shut then pcall(shut) end end)
end
local HOME = { p:getX(), p:getY() }
local MAINKEY = KeybindId and KeybindId.MAIN_MENU and getCore():getKey(KeybindId.MAIN_MENU) or getCore():getKey("Main Menu")
local car = nil
local function objectsHere()
    local sq, l = getCell():getGridSquare(flr(HOME[1]) + 1, flr(HOME[2]), 0), {}
    if sq then local o = sq:getObjects(); for i = 0, o:size() - 1 do l[#l + 1] = o:get(i) end end
    return l
end
local function menuAway() getPlayerContextMenu(0):hideAndChildren() end
local function rounds()
    for r = 1, 2 do
        round = r
        if zed then
            try("the two windows", function() RT.pairOpen() end)
            local got = { char = {}, world = {} }
            for _, side in ipairs({ "char", "world" }) do
                for slot = 1, 16 do
                    -- (the tabs are known only once the windows are up: each slot looks when its turn comes)
                    local rr = r
                    step(120, function()
                        local id = RT.tabs(side == "char" and RT.charStrip() or RT.worldStrip())[slot]
                        got[side][slot] = id
                        if not id or id == "loot" then return end
                        begin(side .. " tab " .. id, rr)
                        local t0 = now()
                        if side == "char" then RT.charTab(id) else RT.worldTab(id) end
                        res[side .. " tab " .. id][rr].call = now() - t0
                    end)
                    step(700, function() if got[side][slot] then over() end end)
                end
                step(200, function() pcall(RT.charTab, "loot"); pcall(RT.worldTab, "loot") end)
            end
            try("the map unfolded", function() RT.worldTab("maps"); ZeD.MapsTab.openPopout(RT.ww()) end, function() ZeD.MapsTab.closePopout(RT.ww(), true); RT.worldTab("loot") end)
            try("an item's card", function()
                local w = RT.cw(); local c = w._mainContent
                local it = p:getInventory():getItems():get(0)
                RT.charTab("loot"); c._selectedItems = { [it] = true }; w._updateDrawer(c)
            end, function() local w = RT.cw(); w._mainContent._selectedItems = {}; w._updateDrawer(w._mainContent) end)
            try("the guide", function() ZeD.Guide.open(0) end, function() ZeD.GuideBook.close(0) end)
        else
            try("the inventory and the loot page", function()
                for _, w in ipairs({ getPlayerInventory(0), getPlayerLoot(0) }) do w:setVisible(true); w.isCollapsed = false; w.pin = true; w:clearMaxDrawHeight() end
            end)
            for _, v in ipairs({ { "Skills", "charview" }, { "Health", "healthView" }, { "Info", "charScreen" }, { "Protection", "protection" }, { "Temperature", "clothingView" } }) do
                try("character page " .. v[1], function() local i = getPlayerInfoPanel(0); i:setVisible(true); i:addToUIManager(); i.panel:activateView(xpSystemText and ({ Skills = xpSystemText.skills,
                    Health = xpSystemText.health, Info = xpSystemText.info, Protection = xpSystemText.protection, Temperature = xpSystemText.clothingIns })[v[1]] or v[1]) end)
            end
            step(200, function() pcall(function() getPlayerInfoPanel(0):setVisible(false) end) end)
            try("the crafting window", function() ISEntityUI.OpenHandcraftWindow(p, nil) end, function() ISEntityUI.OpenHandcraftWindow(p, nil) end)
            try("the building window", function() ISEntityUI.OpenBuildWindow(p, nil) end, function() ISEntityUI.OpenBuildWindow(p, nil) end)
        end
        try("the map key", function() ISWorldMap.ToggleWorldMap(0) end, function() ISWorldMap.ToggleWorldMap(0) end)
        try("a right-click on the ground", function() ISWorldObjectContextMenu.createMenu(0, objectsHere(), 900, 600) end, menuAway)
        try("a right-click on a thing", function() ISInventoryPaneContextMenu.createMenu(0, true, { p:getInventory():getItems():get(0) }, 900, 600) end, menuAway)
        try("the wheel beside the car", function() if car then ISVehicleMenu.showRadialMenuOutside(p) end end, function() local m = getPlayerRadialMenu(0); if m:isReallyVisible() then m:undisplay() end end)
        try("the pause menu", function() ToggleEscapeMenu(MAINKEY) end, function() ToggleEscapeMenu(MAINKEY) end)
        step(700, function() pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(1) end) end)
        if zed then try("the two windows shut", function() RT.pairShut() end) end
        step(800, function() end)
    end
end
rounds()
step(500, function()
    for _, w in ipairs(order) do
        local a, b = res[w][1], res[w][2]
        local function one(x) return x and string.format("%d ms, the call %d (%s)", x.worst, x.call or 0, table.concat(x.list, " ")) or "none" end
        say("FIRST " .. w .. " | first " .. one(a) .. " | again " .. one(b))
    end
    say("errors at the end: " .. tostring(getLuaDebuggerErrorCount and getLuaDebuggerErrorCount() or "?"))
end)
local a = getActivatedMods()
say("mods on: " .. a:size() .. ", ZeD-GUI " .. (zed and "on" or "off"))
pcall(function() p:setGodMod(true); p:setInvisible(true); p:setGhostMode(true) end)
pcall(function() UIManager.getDebugConsole():setVisible(false) end)
pcall(function() UIManager.getSpeedControls():SetCurrentGameSpeed(1) end)
pcall(function()
    local sq = getCell():getGridSquare(flr(HOME[1]) + 3, flr(HOME[2]) + 1, 0)
    if sq then car = addVehicleDebug("Base.CarNormal", IsoDirections.S, nil, sq); car:repair() end
end)
say("a car beside the character: " .. tostring(car ~= nil))
local i, at, tick = 1, now() + 4000, nil
tick = function()
    frame()
    local s = steps[i]
    if not s then
        Events.OnRenderTick.Remove(tick)
        pcall(function() if car then car:permanentlyRemove() end end)
        say("DONE")
        return
    end
    local t = now()
    if t - at < s[1] then return end
    i, at = i + 1, t
    local ok, e = pcall(s[2])
    if not ok then say("step " .. (i - 1) .. " failed: " .. tostring(e)) end
end
Events.OnRenderTick.Add(tick)
