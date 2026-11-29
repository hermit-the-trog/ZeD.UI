-- ZeDUI/tools/qa/compat_top_b.lua  (Nov 28 2026, QA; tag ctb): the top-1,000 audit's downloaded "test first" mods in game
-- with ZeD on (Build's ask, Hermit's OK): KillCount (2553809727), Map Legend UI (2710167561), Bandits NPC (3268487204:
-- Bandits2), with More Traits (1299328280/ToadTraits) loaded too. Run after the prelude and rt_kit.lua (compat_top_b.txt).
--   KillCount    it adds a tab to the game's character info window (ISCharacterInfoWindow:createChildren); ZeD's
--                Character window has its own tabs: the game's window's tabs and ZeD's are logged, ZeD's Info pictured
--   Map Legend   it adds a legend button to the game's world map (ISWorldMap:createChildren): the map the M key's call
--                opens (ISWorldMap.ShowWorldMap) is checked for the legend button and pictured, then closed
--   Bandits      it draws on the game's character screen (ISCharacterScreen:render) and has its own panels: its
--                globals are logged, ZeD's Info tab pictured (where the game's character screen would be)
-- Pictures: Zomboid/Screenshots/zqa_ctb_*.png. Put back: the map closed, both windows on Loot. grep "ZEDQA ctb".
if not RT then
    print("ZEDQA ctb ERR the kit (rt_kit.lua) did not run first"); print("ZEDQA ctb VERDICT FAIL 1"); print("ZEDQA ctb DONE")
    return
end
local Q = RT.make("ctb")
local S = { p = RT.p, pn = RT.pn }
local H = {}
function H.shot(name)
    pcall(function() getCore():TakeFullScreenshot("zqa_ctb_" .. name .. ".png") end)
    Q.say("PICTURE Zomboid/Screenshots/zqa_ctb_" .. name .. ".png")
end
function H.active(id) local on = false; pcall(function() on = getActivatedMods():contains(id) end); return on end
function H.views(panel)
    local o = {}
    pcall(function() for _, v in ipairs(panel.viewList or {}) do o[#o + 1] = tostring(v.name) end end)
    return o
end

Q.step(2, function()
    RT.pairOpen()
    RT.charTab("loot")
    RT.worldTab("loot")
    local on = { KillCount = H.active("KillCount"), MapLegendUI = H.active("MapLegendUI"), Bandits2 = H.active("Bandits2"),
                 ToadTraits = H.active("1299328280/ToadTraits") or H.active("ToadTraits") }
    local list = {}
    for k, v in pairs(on) do list[#list + 1] = k .. " " .. tostring(v) end
    Q.check(on.KillCount and on.MapLegendUI and on.Bandits2, "KillCount, Map Legend UI and Bandits are loaded with ZeD", table.concat(list, ", "))
end)

-- ===================================================================== KillCount: the game's info window's tab
Q.step(20, function()
    local iw = nil
    pcall(function() iw = getPlayerInfoPanel(S.pn) end)
    local gv = H.views(iw and iw.panel)
    local zt = {}
    pcall(function() for _, t in ipairs(RT.tabs(RT.charStrip()) or {}) do zt[#zt + 1] = tostring(t.id or t.key or t.name or t) end end)
    -- (Nov 28 2026: "kill" alone matched Skills; KillCount's own tab name)
    -- (and "kills" alone matched "skills": the whole name only)
    local function isKc(n) n = string.lower(n); return n == "kills" or n == "killcount" or string.find(n, "killcount", 1, true) or string.find(n, "kill count", 1, true) end
    local kc = false
    for _, n in ipairs(gv) do if isKc(n) then kc = true end end
    Q.say("the game's character info window: " .. tostring(iw ~= nil) .. ", its tabs: " .. table.concat(gv, ", "))
    Q.say("ZeD's Character window tabs: " .. table.concat(zt, ", "))
    S.kcInGame = kc
    local kz = false
    for _, n in ipairs(zt) do if isKc(n) then kz = true end end
    Q.say("KillCount's tab: in the game's window " .. tostring(kc) .. ", in ZeD's window " .. tostring(kz))
    RT.charTab("info")
end)
Q.step(30, function() H.shot("info") end)

-- ===================================================================== Map Legend UI: the game's world map
-- (Nov 28 2026: ZeD routes ISWorldMap's Show, Hide and Toggle to its own map pop-out (Overrides/WorldMap), so the
-- game's map, where the legend lives, never opens; the M key's call is made through Toggle, twice: open, then shut)
Q.step(10, function()
    S.mapAsked = true
    Q.say("Map Legend UI's hook on the game's map (ISWorldMap.LegendToggle): " .. tostring(ISWorldMap and ISWorldMap.LegendToggle ~= nil))
    local ok, err = pcall(function() ISWorldMap.ToggleWorldMap(S.pn) end)
    if not ok then Q.say("ISWorldMap.ToggleWorldMap: " .. tostring(err)) end
end)
Q.waitFor(5, 300, function()
    local w = RT.ww()
    return (ISWorldMap_instance ~= nil and ISWorldMap_instance:isVisible()) or (w ~= nil and w._mapPopout ~= nil and w._mapPopout:isVisible())
end, function(ok)
    local game = ISWorldMap_instance ~= nil and ISWorldMap_instance:isVisible()
    local w = RT.ww()
    local zed = w ~= nil and w._mapPopout ~= nil and w._mapPopout:isVisible()
    local legend = false
    if game then
        pcall(function()
            for _, c in pairs(ISWorldMap_instance:getChildren() or {}) do if c.Type == "mapLegendButton" or c.Type == "mapLegendWindow" then legend = true end end
        end)
    end
    Q.say("the M key's map: the game's map " .. tostring(game) .. " (its legend button " .. tostring(legend) .. "), ZeD's map pop-out " .. tostring(zed))
    S.legend, S.zedMap = legend, zed
end)
Q.step(40, function() H.shot("map") end)
Q.step(10, function() pcall(function() ISWorldMap.ToggleWorldMap(S.pn) end) end)

-- ===================================================================== Bandits: its globals, ZeD's Info tab
Q.step(10, function()
    local g = {}
    for _, n in ipairs({ "BanditMap", "BanditEventMarker", "BanditTickBox", "BanditTestResults", "Bandit", "BanditCompatibility" }) do
        g[#g + 1] = n .. " " .. tostring(_G[n] ~= nil)
    end
    Q.say("Bandits' globals: " .. table.concat(g, ", "))
    Q.check(_G.BanditMap ~= nil, "Bandits' code is loaded (BanditMap)")
end)

-- ===================================================================== put back
Q.mark()
Q.step(5, function()
    local w = RT.ww()
    if (w and w._mapPopout and w._mapPopout:isVisible()) or (ISWorldMap_instance and ISWorldMap_instance:isVisible()) then
        pcall(function() ISWorldMap.ToggleWorldMap(S.pn) end)
    end
    RT.charTab("loot")
    RT.worldTab("loot")
end)
Q.step(5, function()
    local m = ISWorldMap_instance
    local w = RT.ww()
    Q.check(not (m and m:isVisible()) and not (w and w._mapPopout and w._mapPopout:isVisible()), "put back: the maps are closed")
end)
Q.start()
