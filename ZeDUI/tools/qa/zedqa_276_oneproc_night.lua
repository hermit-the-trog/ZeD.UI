-- ZeDUI/tools/qa/zedqa_276_oneproc_night.lua  (Dec 1 2026, QA; tag q276n): IN GAME, the second play of the throwaway save
-- in the same process (zedqa_276_oneproc.ps1 sends it until it runs): the clock goes to midnight so the next thumb.png
-- looks clearly different from the first, then after about 10 seconds the game's own Exit saves and goes to the menu.
-- Only on Saves/Sandbox/ZeD-Shots-Thumb (a copy, deleted after). grep "ZEDQA q276n".
local function say(s) print("ZEDQA q276n " .. tostring(s)) end
if not (getPlayer and getPlayer() ~= nil) then return end   -- (sent until it runs: at the menu it waits for the game)
if ZEDQA_TH_NIGHT then return end
local okW, world = pcall(function() return getWorld():getWorld() end)
if not (okW and world == "ZeD-Shots-Thumb") then say("not the throwaway save (" .. tostring(world) .. "): nothing done"); return end
ZEDQA_TH_NIGHT = true
local okT, h0 = pcall(function() return getGameTime():getTimeOfDay() end)
pcall(function() getGameTime():setTimeOfDay(0.5) end)
say("the clock from " .. tostring(h0) .. " to " .. tostring(getGameTime():getTimeOfDay()))
local n = 0
local function tick()
    n = n + 1
    if n == 600 then
        Events.OnRenderTick.Remove(tick)
        say("the game's own Exit")
        pcall(function() MainScreen.onMenuItemMouseDownMainMenu({ internal = "EXIT" }, 0, 0) end)
    end
end
Events.OnRenderTick.Add(tick)
