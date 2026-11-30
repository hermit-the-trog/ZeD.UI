-- ZeDUI/tools/qa/gallery_v2_fish_rod.lua  (Nov 30 2026, QA; tag frd): before zedqa_fishing.lua in the fishing run: Jon on
-- the shore with a fishing rod in both hands, facing the water (east), so the tension meter's picture (zqa_fi_5_limit) has
-- him fishing, not standing on grass. The run's world is reset after. grep "ZEDQA frd".
local p = getPlayer()
local rod = nil
for _, ft in ipairs({ "Base.FishingRod", "Base.FishingRodTwineLure", "Base.FishingRod_Twine" }) do
    if not rod then
        local ok, it = pcall(function() return p:getInventory():AddItem(ft) end)
        if ok and it then rod = it end
    end
end
if rod then
    pcall(function() p:setPrimaryHandItem(rod); p:setSecondaryHandItem(rod) end)
    pcall(function() triggerEvent("OnEquipPrimary", p, rod) end)
end
pcall(function() p:setDir(IsoDirections.E) end)
print("ZEDQA frd rod " .. tostring(rod and rod:getFullType()) .. " at " .. math.floor(p:getX()) .. "," .. math.floor(p:getY()))
local k = 0
local function later()
    k = k + 1
    pcall(function() p:setDir(IsoDirections.E) end)
    if k < 60 then return end
    Events.OnTick.Remove(later); print("ZEDQA frd DONE")
end
Events.OnTick.Add(later)
