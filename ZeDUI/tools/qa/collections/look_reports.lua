-- ZeDUI/tools/qa/collections/look_reports.lua  (Dec 17 2026, Build; tag lok): the Workshop reports of Dec 16 and 17.
--   1. Wess Admin Tools (3748041053) and Route Finder '93 (3794687247) add rows to the game's map's right-click:
--      on ZeD's map they show too, and an admin (debug) gets ZeD's own admin rows after them, not the game's.
--   2. Farming Zone (3838784593) puts a button in the game's side column: it has a box on the belt and leaves the column.
--   3. The Mods screen's folders are written (ZeD_ModFolders through ZeD.Compat's storage).
--   py -3 whole_run.py 0 --mods 3748041053,3794687247,3838784593 --look look_reports --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local seen, faults = {}, 0
local f0 = ZeD.Safe.fault
ZeD.Safe.fault = function(key, msg)
    local k = tostring(key) .. " | " .. tostring(msg)
    faults = faults + 1
    if not seen[k] then seen[k] = true; say("FAULT " .. k) end
end

local function menuNames()
    local m = getPlayerContextMenu(0)
    local out = {}
    if m and m:getIsVisible() and m.options then
        for _, o in ipairs(m.options) do out[#out + 1] = tostring(o.name) end
    end
    return out
end
local function has(list, s) for _, v in ipairs(list) do if v == s then return true end end return false end
local function hideMenu() local m = getPlayerContextMenu(0); if m then m:setVisible(false) end end

local mp, rx, ry
local steps = {
    { 500, function() RT.pairOpen() end },
    { 2500, function() check(RT.worldTab("maps"), "the Maps tab opens", RT.ww()._activeTab) end },
    { 2500, function()
        mp = RT.ww()._worldMapPanel
        check(mp ~= nil, "the map is there", mp)
        rx, ry = math.floor(mp:getWidth() / 2 + 120), math.floor(mp:getHeight() / 2 + 90)
        hideMenu()
        mp:onRightMouseDown(rx, ry)
        local names = menuNames()
        say("menu (admin " .. tostring(ZeD.MapsTab.isMapAdmin()) .. "): " .. table.concat(names, " / "))
        check(has(names, getText("IGUI_Tuna_GPS_RouteHere")), "Route Finder's Route here is on ZeD's map", #names)
        local wess = WessAdminTools and WessAdminTools.T and WessAdminTools.T("IGUI_WAT_TeleportHere")
        check(wess ~= nil and has(names, wess), "Wess Admin Tools' Teleport here is on ZeD's map", wess)
        check(not has(names, "Show Cell Grid") and not has(names, "Isometric"), "the game's own admin rows stay off", #names)
        if ZeD.MapsTab.isMapAdmin() then
            check(has(names, ZeD.tr("UI_ZeD_Map_CellGrid")), "ZeD's admin rows follow the mods'", ZeD.tr("UI_ZeD_Map_CellGrid"))
        end
    end },
    { 1500, function() getCore():TakeFullScreenshot("look_reports_menu.png") end },
    { 1500, function()
        -- Route here, as the player picks it
        local m = getPlayerContextMenu(0)
        local want = getText("IGUI_Tuna_GPS_RouteHere")
        local done = false
        for _, o in ipairs(m and m.options or {}) do
            if o.name == want and o.onSelect then
                o.onSelect(o.target, o.param1, o.param2, o.param3, o.param4)
                done = true
            end
        end
        hideMenu()
        check(done, "Route here picked", done)
    end },
    { 3000, function()
        check(TunaGPS and TunaGPS.hasRoute and TunaGPS.hasRoute(), "a route is set", TunaGPS and TunaGPS.status)
        getCore():TakeFullScreenshot("look_reports_route.png")
    end },
    { 1500, function()
        -- the Farming Zone button: a box on the belt, not in the column
        local pd = getPlayerData(0)
        local b = pd and pd.equipped and pd.equipped.farmingZoneBtn
        check(b ~= nil, "Farming Zone's button is made", b)
        check(ZeD.SideButtons.on == true, "ZeD reads the side column", ZeD.SideButtons.on)
        check(b and not b:getIsVisible() and b._zedBoxed == true, "it left the column for its box", b and b:getIsVisible())
        RT.ww():close()
    end },
    { 2500, function() getCore():TakeFullScreenshot("look_reports_belt.png") end },
    { 1000, function()
        -- the Mods screen's folders file, written through ZeD's storage and read back
        local F = ZeD.ModFolders
        local lines = F.readLines() or { "version=2", "next=1" }
        local okW = F.writeLines(lines)
        local back = F.readLines()
        check(okW == true and back ~= nil and #back == #lines, "the folders file is written and read back", tostring(okW) .. " " .. tostring(back and #back))
        local w = ZeD.Compat.fileWriter("zedqa_storage_probe.txt")
        check(w ~= nil, "ZeD's storage gives a writer", w)
        if w then w:write("ok\n"); w:close() end
    end },
    { 1500, function() check(faults == 0, "no faults", faults) end },
}
local i, at = 1, getTimestampMs() + steps[1][1]
local function tick()
    if getTimestampMs() < at then return end
    local ok, err = pcall(steps[i][2])
    if not ok then check(false, "step " .. i, err) end
    i = i + 1
    if steps[i] then at = getTimestampMs() + steps[i][1]; return end
    Events.OnTickEvenPaused.Remove(tick)
    ZeD.Safe.fault = f0
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
    say("DONE")
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
