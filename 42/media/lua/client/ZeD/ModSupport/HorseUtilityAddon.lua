-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/HorseUtilityAddon.lua
-- ============================================================================
-- SUPPORT FOR HORSE UTILITY ADD-ON (mod id HorseUtilityAddon, Workshop
-- 3784003967; an add-on of Horse Mod). Client.
--
-- On a horse with a scabbard the mod puts one or two slots after the game's
-- hotbar: the long gun in the scabbard, drawn or put away by a click or the
-- hotbar key after the last slot's. ZeD's belt stands in for the hotbar, which
-- is parked off the screen, and the mod's slots ended up in the screen's top
-- left corner. Here they are boxes of the belt's (ZeD.Belt.addBox): a click,
-- or A on the controller, does what the mod's slot does; the mod's keys are
-- its own. The mod's panel goes off the screen with the hotbar.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "HorseUtilityAddon"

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
local ok, H = pcall(require, "HorseUtilityAddon/SaddleWeaponHotbar")
if not ok or type(H) ~= "table" or type(H.panels) ~= "table" then return end

-- the mod's slot i for player pn, as the belt's box, or nil (not on a horse, no such scabbard)
local function state(i, pn)
    local panel = H.panels[pn or 0]
    if not panel then return nil end
    panel.keepOnScreen = false   -- (the mod moves it beside the parked hotbar: not back onto the screen)
    local s = panel.horse and panel.slots and panel.slots[i]
    if not s then return nil end
    local words = getText(s.textKey)
    if s.weapon then words = words .. " | " .. s.weapon:getDisplayName() end
    return {
        item = s.weapon, tex = not s.weapon and getTexture("Item_HUA_SaddleWeaponHolder") or nil,
        badge = s.keyIndex and s.keyIndex <= 8 and tostring(s.keyIndex) or nil,
        key = "saddle", words = words, panel = panel, index = i,
    }
end

for i = 1, 2 do
    ZeD.Belt.addBox(MOD_ID .. i, {
        state = function(_, pn) return state(i, pn) end,
        hint = function(st) return st.words end,
        menu = function(_, st) st.panel:activateSlot(st.index) end,   -- (no menu of its own: the press itself)
    })
end

print("[ZeD] ModSupport: Horse Utility Add-on (its saddle slots on the belt)")
