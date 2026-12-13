-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AP.lua
-- ============================================================================
-- SUPPORT FOR AEGIS - ADMIN PANEL (mod id AP, Workshop 3766508989). Client.
--
-- The mod's two round buttons (its admin panel and player panel) stand in a
-- small dock left of the middle of the screen's top edge, always in front. That
-- is where ZeD's Character window opens, so they covered its filter button. They
-- start at the right edge instead, below the World window. Once the player has
-- dragged the dock, the mod keeps that place and this leaves it alone.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "AP"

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

-- The dock is made on a tick once the game knows the player's rights, and again after a death.
local seen = nil
local function place()
    local d = AegisHudDock and AegisHudDock.instance
    if not d or d == seen then return end
    if ZeD.Safe and ZeD.Safe.on("windows") then return end
    seen = d
    if not (Aegis and Aegis.getPref) then return end
    if tonumber(Aegis.getPref("hudDockX")) and tonumber(Aegis.getPref("hudDockY")) then return end
    local c = getCore()
    d:setX(c:getScreenWidth() - d:getWidth() - 8)
    d:setY(math.floor(c:getScreenHeight() * 0.45))
end
Events.OnTick.Add(function()
    local ok, e = pcall(place)
    if not ok then seen = AegisHudDock and AegisHudDock.instance; print("[ZeD] Aegis: its buttons stay where the mod puts them: " .. tostring(e)) end
end)

print("[ZeD] ModSupport: Aegis Admin Panel (its buttons start clear of ZeD's windows)")
