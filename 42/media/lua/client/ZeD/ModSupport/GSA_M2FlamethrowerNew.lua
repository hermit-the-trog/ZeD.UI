-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/GSA_M2FlamethrowerNew.lua
-- ============================================================================
-- SUPPORT FOR GSA : M2 FLAMETHROWER (mod id GSA_M2FlamethrowerNew, Workshop 3843627113). Client. Dec 14 2026, 1.2.
-- Breathing the fumes of its chemistry barrel without a mask irritates the lungs for some hours. The mod writes that
-- over the list of hurt parts on the game's Health page ("Strong lung irritation (2h 05min)") and paints a pair of
-- lungs on the chest of the game's figure. ZeD shows its own Health tab, so the game's whole page came back as a
-- second Health tab just for that line. Here the line is the upper torso's on ZeD's tab, in the mod's own words and
-- color, with the time left (ZeD.HealthTab.addExtras, partLines); the second tab goes (ZeD.StepAside.SUPPORTED).
-- Asked of the mod's record on the character each time the tab reads the body; nothing is kept or changed.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- Test: ZeDUI/tools/qa/v12_whole_sim.lua (LUNGS)
-- ============================================================================

local MOD_ID = "GSA_M2FlamethrowerNew"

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

require "ZeD/HealthTab"

-- the mod's three colors, mildest first
local COLORS = { { r = 0.12, g = 0.72, b = 0.16, a = 1 }, { r = 1, g = 0.48, b = 0.04, a = 1 }, { r = 1, g = 0.08, b = 0.06, a = 1 } }

ZeD.HealthTab.addExtras("GSA_M2FlamethrowerNew", { partLines = function(char, bp)
    if bp:getType() ~= BodyPartType.Torso_Upper or not (GSA_M2Chemistry and GSA_M2Chemistry.hours) then return nil end
    if char:isDead() or char:isGodMod() or char:isInvincible() then return nil end      -- (as the mod does)
    local d = char:getModData()
    local left = (d.GSA_M2ChemicalCoughUntil or 0) - GSA_M2Chemistry.hours()
    if left <= 0 then return nil end
    local n = math.max(1, math.min(3, d.GSA_M2ChemicalSeverity or 1))
    local min = math.max(1, math.ceil(left * 60))
    return { { text = getText("IGUI_GSA_Chem_Lungs" .. n) .. " (" .. string.format("%dh %02dmin", math.floor(min / 60), min % 60) .. ")",
        color = COLORS[n], severity = n == 3 and "danger" or "warning" } }
end })

print("[ZeD] ModSupport: GSA : M2 Flamethrower (lung irritation on the Health tab's upper torso)")
