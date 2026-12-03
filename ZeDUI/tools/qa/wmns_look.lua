-- ZeDUI/tools/qa/wmns_look.lua  (Dec 2 2026, QA; tag wmns): IN GAME, WorldMap Name Symbols (Workshop 3342110208,
-- mod id WorldMapNameSymbols) with the game alone (ZeDQAShim's bridge, ZeD off) or with ZeD. ONLY ON A THROWAWAY SAVE
-- (Saves/Sandbox/ZeD-Shots-WmVan or ZeD-Shots-WmZed, copies of ZeD-QA; wmns_run.ps1 deletes them).
-- The mod names the places on the world map. 10 seconds after the game starts (real time) it opens the game's map
-- (ISWorldMap.ShowWorldMap(0)), takes the map object that makes (ISWorldMap_instance), closes it and writes its names
-- into the map's symbols. Its pen and eraser right-click rows (Add Symbols, Save Symbols, Remove Mod Symbols) do the same.
-- ZeD sends ShowWorldMap to its own map, so the QA sweep (Nov 29) expected the start-up to stop. This run shows:
--   1. what happens on screen when the mod starts (ZeD's map unfolding by itself?) and whether it errors
--   2. how many names the mod wrote (its ModData record) and how many symbols the map holds
--   3. the map open on the character at two zooms (the game's map alone; ZeD's map with ZeD)
--   4. the pen's right-click rows, then each row's action run once (errors caught and printed)
-- Pictures wmns<v|z>_NN_<what>.png. grep "ZEDQA wmns".
local TAG = "wmns"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("wmns%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
-- a step's fn may return "wait" to run again next frame (frames = the pause before its first run)
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local pn = 0
local T0 = getTimestampMs()

local function zedWin() return Z and ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn) or nil end
local function zedMapUp() local w = zedWin(); return w ~= nil and w._mapPopout ~= nil end
-- the symbols store the open map reads: the game's map object, or ZeD's map widget
local function symAPI()
    local api = nil
    pcall(function()
        if ISWorldMap_instance then api = ISWorldMap_instance.javaObject:getAPIv3():getSymbolsAPIv2() end
    end)
    if not api then
        pcall(function()
            local w = zedWin()
            local mp = w and w._worldMapPanel
            if mp and mp.mapAPI then api = mp.mapAPI:getSymbolsAPIv2() end
        end)
    end
    return api
end
local function countSymbols(label)
    local api = symAPI()
    if not api then say(label .. ": no map symbols store to read"); return nil end
    local all, mods = 0, 0
    pcall(function()
        all = api:getSymbolCount()
        for i = 0, all - 1 do
            local sym = api:getSymbolByIndex(i)
            -- (the mod marks its own symbols with alpha 0.95: its Remove_Mod_Symbols2)
            if math.floor(sym:getAlpha() * 100 + 0.5) / 100 == 0.95 then mods = mods + 1 end
        end
    end)
    say(label .. ": " .. all .. " symbols on the map, " .. mods .. " of them the mod's (alpha 0.95)")
    return mods
end
local function modDataCount()
    local n = 0
    pcall(function()
        local d = ModData.get("WorldMapNameSymbols").Player["SinglePlayer"].Data
        for _ in pairs(d) do n = n + 1 end
    end)
    return n
end
local function closeMap()
    pcall(function() ISWorldMap.HideWorldMap(pn) end)
    pcall(function() if ISWorldMap_instance and ISWorldMap_instance:isVisible() then ISWorldMap_instance:close() end end)
end
local function menuRows(ctx)
    local names = {}
    pcall(function()
        local zm = getPlayerContextMenu(pn)._zedMenu
        if zm and zm._levels and zm._levels[1] then
            for _, r in ipairs(zm._levels[1].rows or {}) do if r.def and r.def.name then names[#names + 1] = tostring(r.def.name) end end
        elseif ctx then
            for _, o in ipairs(ctx.options or {}) do names[#names + 1] = tostring(o.name) end
        end
    end)
    return names
end

step(20, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-WmVan" or w == "ZeD-Shots-WmZed")
    check(S.ok, "the game is a throwaway copy with the mod", tostring(w) .. ", ZeD " .. tostring(Z))
    check(WorldMapNameSymbols ~= nil and WorldMapNameSymbols.GameStart ~= nil, "WorldMap Name Symbols is loaded")
    pcall(function() p:setGodMod(true) end)
    pcall(function() getGameTime():setTimeOfDay(11.0) end)
    if getGameSpeed() <= 0 then pcall(setGameSpeed, 1) end
    say("at the start of this script: the game's map object " .. tostring(ISWorldMap_instance ~= nil)
        .. ", ZeD's map unfolded " .. tostring(zedMapUp()) .. ", the mod's names recorded " .. modDataCount())
end)
-- 1. the mod's own start-up, 10 s after the game started: wait 25 s from here (a script that starts late has missed
-- the moment; the record above says so), watching for ZeD's map unfolding by itself
step(1, function()
    if not S.ok then return end
    if zedMapUp() and not S.sawPop then
        S.sawPop = true
        say("ZeD's map unfolded by itself " .. math.floor((getTimestampMs() - T0) / 1000) .. " s into this script")
        shot("map_unfolded_at_start")
    end
    if ISWorldMap_instance and not S.sawGame then
        S.sawGame = true
        say("the game's map object made " .. math.floor((getTimestampMs() - T0) / 1000) .. " s into this script")
    end
    if getTimestampMs() - T0 < 25000 then return "wait" end
end)
step(10, function()
    if not S.ok then return end
    S.rec = modDataCount()
    say("after the start-up: the game's map object " .. tostring(ISWorldMap_instance ~= nil) .. ", ZeD's map unfolded "
        .. tostring(zedMapUp()) .. ", the mod's names recorded " .. S.rec)
    -- (the mod keeps no ModData record unless its WriteRealTime option is on: the count is a note, not a check)
    if Z then check(not S.sawPop and not zedMapUp(), "ZeD's map never unfolded by itself") end
    check((countSymbols("after the start-up") or 0) > 0, "the mod wrote its place names into the map's store")
    if zedMapUp() then shot("after_start") end
    closeMap()
end)
-- 2 and 3. the map on the character: the game alone, two zooms; with ZeD, each of ZeD's map looks (Build, Dec 2:
-- Survey and Color show the names, Paper hides them with the map's own labels)
if not Z then
    local zooms = { 15.0, 17.5 }
    for zi, zm in ipairs(zooms) do
        step(30, function()
            if not S.ok then return end
            pcall(function() ISWorldMap.ShowWorldMap(pn, p:getX(), p:getY(), zm) end)
        end)
        step(90, function()
            if not S.ok then return end
            local mods = countSymbols("map open at zoom " .. zm)
            if zi == 1 then check((mods or 0) > 0, "the open map holds the mod's names", tostring(mods)) end
            shot("map_zoom_" .. tostring(math.floor(zm * 10)))
        end)
        step(10, function() closeMap() end)
    end
else
    step(30, function()
        if not S.ok then return end
        pcall(function() ISWorldMap.ShowWorldMap(pn) end)
    end)
    step(60, function()
        if not S.ok then return end
        local gameUp = false
        pcall(function() gameUp = ISWorldMap_instance ~= nil and ISWorldMap_instance:isVisible() end)
        check(zedMapUp() and not gameUp, "the Map call afterwards opens ZeD's map, not the game's", "ZeD's " .. tostring(zedMapUp()) .. ", game's " .. tostring(gameUp))
    end)
    -- each look on the character (Paper at its own zoom, 15, where its picture reads), then the game's Ohio River
    -- labels (worldmap-annotations.lua, layer text-water-nofade: 10487,6458 and 12310,4839), which Paper shows too
    -- since 63dd63b26 (ZeD.MapsTab.paperKeep, the director's call Dec 2)
    local views = {
        { st = "survey", zoom = 17.5, name = "map_survey" },
        { st = "color", zoom = 17.5, name = "map_color" },
        { st = "paper", zoom = 15.0, name = "map_paper" },
        { st = "paper", x = 10487, y = 6458, zoom = 14.0, name = "paper_ohio_river_west" },
        { st = "paper", x = 12310, y = 4839, zoom = 14.0, name = "paper_ohio_river_north" },
        { st = "survey", x = 10487, y = 6458, zoom = 14.0, name = "survey_ohio_river_west" },
    }
    for _, v in ipairs(views) do
        step(10, function()
            if not S.ok then return end
            pcall(function() ZeD.MapsTab.setStyle(zedWin(), v.st) end)
        end)
        step(60, function()
            if not S.ok then return end
            pcall(function()
                local mp = zedWin()._worldMapPanel
                mp.mapAPI:centerOn(v.x or p:getX(), v.y or p:getY())
                mp.mapAPI:setZoom(v.zoom)
            end)
        end)
        step(60, function()
            if not S.ok then return end
            local style = "?"
            pcall(function() style = tostring(zedWin()._worldMapPanel.style) end)
            local mods = countSymbols("ZeD's map, " .. style .. " (" .. v.name .. ")")
            check((mods or 0) > 0, "the store holds the mod's names while ZeD's map shows " .. v.name, tostring(mods))
            shot(v.name)
        end)
    end
    step(10, function() closeMap() end)
end
-- 4. the pen's and the eraser's right-click rows, then each action once
step(30, function()
    if not S.ok then return end
    pcall(function() S.pen = p:getInventory():AddItem("Base.Pen"); S.eraser = p:getInventory():AddItem("Base.Eraser") end)
    local ok, err = pcall(function()
        S.ctx = ISInventoryPaneContextMenu.createMenu(pn, true, { S.pen }, getCore():getScreenWidth() / 2, getCore():getScreenHeight() / 2)
    end)
    check(ok, "the pen's right-click menu is asked for", tostring(err or ""))
end)
step(45, function()
    if not S.ok then return end
    local rows = menuRows(S.ctx)
    local s = table.concat(rows, " | ")
    say("pen right-click: " .. #rows .. " rows: " .. s)
    check(s:find(getText("ContextMenu_Add_Symbols"), 1, true) ~= nil, "the pen's menu has the mod's Add Symbols row")
    shot("pen_right_click")
end)
step(10, function()
    pcall(function() local zm = getPlayerContextMenu(pn)._zedMenu; if zm then zm:close() end end)
    pcall(function() getPlayerContextMenu(pn):setVisible(false) end)
end)
local actions = {
    { "Add Symbols", function() WorldMapNameSymbols.GameStart() end },
    { "Save Symbols", function() WorldMapNameSymbols.Save_Symbols() end },
    { "Remove Mod Symbols", function() WorldMapNameSymbols.Remove_Mod_Symbols() end },
    { "Add Symbols again", function() WorldMapNameSymbols.GameStart() end },
}
for _, a in ipairs(actions) do
    step(60, function()
        if not S.ok then return end
        local before = modDataCount()
        local ok, err = pcall(a[2])
        check(ok, "the mod's " .. a[1] .. " runs without an error", tostring(err or ""))
        say(a[1] .. ": names recorded " .. before .. " -> " .. modDataCount() .. ", ZeD's map unfolded " .. tostring(zedMapUp()))
        countSymbols("after " .. a[1])
        if Z then check(not zedMapUp(), "ZeD's map stays folded after " .. a[1]) end
        if zedMapUp() then shot("unfolded_by_" .. a[1]:gsub(" ", "_")); closeMap() end
    end)
end
step(30, function()
    closeMap()
    pcall(function() if S.pen then p:getInventory():Remove(S.pen) end; if S.eraser then p:getInventory():Remove(S.eraser) end end)
    say("pen and eraser taken away")
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        local ok, r = pcall(st.fn)
        if not ok then check(false, "step " .. S.i .. " ran without an error", r) end
        if ok and r == "wait" then return end
        frames = 0
        S.i = S.i + 1
    end
end
Events.OnRenderTick.Add(tick)
say("start (" .. #S.steps .. " steps)")
