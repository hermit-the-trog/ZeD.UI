-- ZeDUI/tools/qa/collections/look_maps.lua  (Dec 14 2026, Build; tag lok): the World window's Maps tab, each step of making
-- the map by itself and what it throws. Collection 10 (308 mods) sent ZeD to safe mode there.
--   py -3 whole_run.py 10 --mem 8 --look look_maps --wait
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails = 0
local function check(ok, what, got) if not ok then fails = fails + 1 end say((ok and "PASS " or "FAIL ") .. what .. " | " .. tostring(got)) end
local seen, faults = {}, 0
local f0 = ZeD.Safe.fault
ZeD.Safe.fault = function(key, msg)      -- (kept from safe mode while this looks)
    local k = tostring(key) .. " | " .. tostring(msg)
    faults = faults + 1
    if not seen[k] then seen[k] = true; say("FAULT " .. k) end
end
local function try(what, f, ...)
    local ok, err = pcall(f, ...)
    check(ok, what, ok and "fine" or err)
    return ok
end
local steps = {
    { 500, function() RT.pairOpen() end },
    { 2500, function()
        -- a map like the tab's, its steps one at a time
        local mp = ZeD_WorldMap:new(0, 0, 400, 300, getPlayer())
        mp.createChildren = function() end
        if not try("instantiate", function() mp:instantiate() end) then return end
        for _, k in ipairs({ "initDefaultMapData", "initDefaultStreetData", "initDefaultStyleV3", "initDefaultTextLayersV3", "overlayPaper" }) do
            if MapUtils[k] then try("MapUtils." .. k, MapUtils[k], mp) else say("no MapUtils." .. k) end
        end
        for _, st in ipairs({ "survey", "color", "paper" }) do try("applyStyle " .. st, function() mp:applyStyle(st) end) end
    end },
    { 2500, function() check(RT.worldTab("maps"), "the Maps tab opens", RT.ww()._activeTab) end },
    { 6000, function() getCore():TakeFullScreenshot("look_maps.png") end },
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
Events.OnTickEvenPaused.Add(tick)   -- (a mod of collection 10 pauses the game: OnTick alone stood still)
