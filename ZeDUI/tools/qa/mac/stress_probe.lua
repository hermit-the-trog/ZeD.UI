-- ZeDUI/tools/qa/mac/stress_probe.lua  (Dec 7 2026, QA on the Mac laptop; tag sst)
-- For a measuring run in the crowded scene (stress_build.lua): the character is made invisible to zombies (ghost mode,
-- so no attack knocks it over mid-measurement; the zombies still walk and are drawn), then the scene is counted:
-- zombies, bodies and cars in the loaded cell, items on the floor round the character. grep "ZEDQA sst".
local function say(s) print("ZEDQA sst " .. tostring(s)) end
local p = getPlayer()
if not p then say("ERR no player"); say("DONE"); return end
p:setGodMod(true)
pcall(function() p:setGhostMode(true) end)
local cell = getCell()
local bodies, floor = 0, 0
local px, py = math.floor(p:getX()), math.floor(p:getY())
for y = py - 30, py + 30 do
    for x = px - 30, px + 30 do
        local sq = cell:getGridSquare(x, y, 0)
        if sq then
            pcall(function() bodies = bodies + sq:getDeadBodys():size() end)
            if math.abs(x - px) <= 1 and math.abs(y - py) <= 1 then
                pcall(function() floor = floor + sq:getWorldObjects():size() end)
            end
        end
    end
end
say(string.format("at %d,%d ghost %s: zombies %d, bodies %d (30 tiles), cars %d, floor items %d, inventory items %d",
    px, py, tostring(p:isGhostMode()), cell:getZombieList():size(), bodies, cell:getVehicles():size(), floor,
    p:getInventory():getItems():size()))
local n = 0
local function later() n = n + 1; if n < 60 then return end; Events.OnTick.Remove(later); say("DONE") end
Events.OnTick.Add(later)
