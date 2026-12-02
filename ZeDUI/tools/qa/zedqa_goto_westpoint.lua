-- ZeDUI/tools/qa/zedqa_goto_westpoint.lua  (Dec 1 2026, QA; tag gowp): IN GAME, the character goes to the West Point
-- house's kitchen (12029,7084; the gallery's house at 12021-12033,7078-7090) and waits for the squares to load: a clean,
-- ordinary place for pictures (the director, Dec 1: the drag strip is for cars). Runs with or without ZeD-GUI.
-- grep "ZEDQA gowp".
local p = getPlayer()
local X, Y = 12029, 7084
pcall(function() p:teleportTo(X + 0.5, Y + 0.5, 0) end)
pcall(function() p:setX(X + 0.5); p:setY(Y + 0.5); p:setZ(0); p:setLastX(X + 0.5); p:setLastY(Y + 0.5); p:setLastZ(0) end)
local n = 0
local function tick()
    n = n + 1
    if n < 900 then return end
    Events.OnRenderTick.Remove(tick)
    local ok = math.abs(p:getX() - X - 0.5) < 3 and math.abs(p:getY() - Y - 0.5) < 3
    print("ZEDQA gowp " .. (ok and "PASS" or "FAIL") .. " the character is in the West Point kitchen | " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
    print("ZEDQA gowp VERDICT " .. (ok and "PASS 1" or "FAIL 1"))
    print("ZEDQA gowp DONE")
end
Events.OnRenderTick.Add(tick)
