-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ItemCondition_KingEJ.lua
-- ============================================================================
-- SUPPORT FOR ITEM CONDITION OVERLAY (mod id ItemCondition_KingEJ, Workshop
-- 3641048285). Client.
--
-- The mod draws a bar on the game's item pictures and on its hotbar: a
-- weapon's condition, what is left in a light or a filter, how full a bottle
-- is. ZeD's lists have that bar already (the condition and amount column). On
-- the belt, a thing that is not a weapon takes the mod's number on its strip
-- or ring (ZeD.Belt.addMeter); a weapon keeps ZeD's.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "ItemCondition_KingEJ"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ZeD_Belt"

local function meter(item)
    local I = ItemConditionOverlay   -- (the mod's, read when used: the load order does not matter)
    if type(I) ~= "table" or type(I.getItemRenderData) ~= "function" then return nil end
    local d = I.getItemRenderData(item, true)
    if type(d) ~= "table" or d.weaponCond or type(d.percent) ~= "number" then return nil end
    local f = math.max(0, math.min(1, d.percent / 100))
    if d.tintR then return f, "fluid" end
    return f, d.isBattery and "flat" or nil
end

ZeD.Belt.addMeter(MOD_ID, meter)

print("[ZeD] ModSupport: Item Condition Overlay (its numbers on the belt's strips and rings)")
