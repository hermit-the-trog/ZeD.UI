-- ZeDUI/tools/qa/perf292_probe.lua  (Dec 6 2026, QA; tag p292): what a punch 292 measuring run is running on: the
-- performance mode ZeD read (ZeD.Settings.perfLevel, nil before the mode existed), the game's own interface rate and
-- offscreen setting, and the mod version. grep "ZEDQA p292". Ends "ZEDQA p292 DONE".
local function say(s) print("ZEDQA p292 " .. tostring(s)) end
local core = getCore()
local okR, fps = pcall(function() return core:getOptionUIRenderFPS() end)
local okF, fbo = pcall(function() return core:getOptionUIFBO() end)
local lvl = ZeD and ZeD.Settings and ZeD.Settings.perfLevel and ZeD.Settings.perfLevel() or "none"
local ver = "?"
pcall(function() ver = getModInfoByID("ZeD_UI"):getModVersion() end)
local dir = "?"
pcall(function() dir = getModInfoByID("ZeD_UI"):getDir() end)
say("perfLevel " .. tostring(lvl) .. " uiRenderFPS " .. tostring(okR and fps) .. " offscreen " .. tostring(okF and fbo)
    .. " version " .. tostring(ver) .. " dir " .. tostring(dir))
-- (the runner counts a DONE only from a later tick than the run)
local n = 0
local function later() n = n + 1; if n < 5 then return end; Events.OnTick.Remove(later); say("DONE") end
Events.OnTick.Add(later)
