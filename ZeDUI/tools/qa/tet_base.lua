-- ZeDUI/tools/qa/tet_base.lua  (Nov 29 2026, QA; tag tetb): Inventory Tetris with ZeD OFF (ZeDQAShim runs the bridge),
-- the baseline for tet_check.lua. It counts the Lua errors the game has logged, waits 20 s in play, counts again, and
-- opens the game's inventory for a picture (Zomboid/Screenshots/zqa_tetb_<item>.png). grep "ZEDQA tetb".
local function say(s) print("ZEDQA tetb " .. tostring(s)) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local item = "3775513231"
pcall(function() if getActivatedMods():contains("EQUIPMENT_UI") then item = "3397561666" end end)
local zed = false
pcall(function() zed = getActivatedMods():contains("ZeD_UI") end)
say("NOTE item " .. item .. ", ZeD on: " .. tostring(zed))
local S = { t0 = getTimestampMs(), e0 = errs(), st = 0 }
say("NOTE Lua errors at the start " .. S.e0)
local function tick()
    local dt = getTimestampMs() - S.t0
    if S.st == 0 and dt > 2000 then
        S.st = 1
        pcall(function() local ip = getPlayerInventory(0); ip:setVisible(true); ip.isCollapsed = false end)
        pcall(function() local lp = getPlayerLoot(0); lp:setVisible(true); lp.isCollapsed = false end)
    elseif S.st == 1 and dt > 6000 then
        S.st = 2
        pcall(function() getCore():TakeFullScreenshot("zqa_tetb_" .. item .. ".png") end)
        say("NOTE picture Zomboid/Screenshots/zqa_tetb_" .. item .. ".png")
    elseif S.st == 2 and dt > 22000 then
        S.st = 3
        local n = errs() - S.e0
        say("NOTE new Lua errors in 20 s of play with ZeD off: " .. n)
        say((n == 0) and "PASS Tetris runs with no Lua error, ZeD off" or ("FAIL Tetris logs Lua errors with ZeD off | " .. n .. " in 20 s"))
        say("DONE")
        Events.OnTick.Remove(tick)
    end
end
Events.OnTick.Add(tick)
