-- ZeDUI/tools/qa/zedqa_maps_labels.lua (Dec 9 2026, QA, 1.0.25 on 42.23 RC3; tag mlab). After rt_kit.lua.
-- Build's 273ebb04c loads the map's own place labels through the game (ZeD_GameCall.lua) instead of ZeD calling
-- ISWorldMap.initDataAndStyle, which RC3 refused (reloadLuaFile). This opens the World window's Maps tab, checks no
-- Lua error came with it and takes a picture a moment later to look for the town and river names.
local Q = RT.make("mlab")
local S = {}
local function errCount() return (getLuaDebuggerErrorCount and getLuaDebuggerErrorCount()) or 0 end
local SIZE = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"

Q.step(10, function()
    S.wasOpen = RT.isOpen()
    S.tab0 = RT.ww() and RT.ww()._activeTab
    RT.pairOpen()
end)
Q.waitFor(5, 300, function() return RT.isOpen() and RT.ww() ~= nil end, function(ok)
    if not Q.check(ok, "maps: the World window opens") then return end
    S.err = errCount()
    Q.check(RT.worldTab("maps"), "maps: the Maps tab is on the World window's strip")
end)
Q.waitFor(5, 300, function() local w = RT.ww(); return w and w._activeTab == "maps" end, function(ok)
    Q.check(ok, "maps: the Maps tab is the active tab", RT.ww() and RT.ww()._activeTab)
end)
-- (the labels come a pass later, run by the game; the 4K capture shows the frame before)
Q.step(180, function()
    Q.check(errCount() == S.err, "maps: the Maps tab opened with no Lua error", "errors " .. tostring(S.err) .. " -> " .. tostring(errCount()))
    pcall(function() getCore():TakeFullScreenshot("mlab_" .. SIZE .. "_maps.png") end)
end)
Q.step(60, function()
    if S.tab0 and S.tab0 ~= "maps" then RT.worldTab(S.tab0) end
    if S.wasOpen == false then RT.pairShut() end
end)
Q.start()
