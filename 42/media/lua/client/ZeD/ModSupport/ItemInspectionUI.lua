-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ItemInspectionUI.lua
-- ============================================================================
-- SUPPORT FOR INSPECT ITEMS FRAMEWORK (mod id ItemInspectionUI, Workshop 3617732907).
-- Client.
--
-- The mod opens a window that looks an item over. Its Inspect row on the
-- right-click menu comes into ZeD's item menu through the game's menu event
-- and works as it is. Its O key did not: it opens the item picked in the
-- game's inventory or loot window (their inventoryPane.selected), which ZeD
-- keeps parked out of sight, so O found nothing, or an item picked there long
-- ago.
--   * This file takes the mod's key handler (InspectUI_Context.onKeyPressed,
--     which the mod keeps on its table) off the game's key event and puts its
--     own on: O opens the mod's window (InspectUI_VanillaPlus.open) on the
--     item under the pointer in ZeD's lists and grids, or the row the
--     controller is on (both are what ZeD's item card is asked for:
--     ZeD.InvTip._want), else the item card open in the Character window.
--   * With nothing of ZeD's to read (no item there, or ZeD's windows off in
--     safe mode) the mod's own handler runs, as before.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "ItemInspectionUI"

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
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

require "ZeD/ZeD_InvTip"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = { orig = nil }
ZeD.ModSupport.ItemInspectionUI = S

--- The item O is for under ZeD, or nil: the row or cell under the pointer (or the controller's) in the last frame,
--- else the item card open in the Character window. pn: whose (nil: the first player).
function S.itemFor(pn)
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return nil end
    local IT = ZeD.InvTip
    local w = IT and IT._want
    if w and w.item and type(w.frame) == "number" and (IT._frame or 0) - w.frame <= 1 then return w.item end
    local CW = ZeD_CharacterWindow
    local win = CW and CW.getWindow and CW.getWindow(pn or 0)
    if win and win._drawerItem then return win._drawerItem end
    return nil
end

--- The key: O on ZeD's item, else the mod's own handler.
function S.onKey(key)
    if Keyboard and key == Keyboard.KEY_O and InspectUI_VanillaPlus and type(InspectUI_VanillaPlus.open) == "function" then
        local ok, item = pcall(S.itemFor, 0)
        if ok and item then
            local okO, err = pcall(InspectUI_VanillaPlus.open, item)
            if not okO then print("[ZeD] ItemInspectionUI: the mod's window failed: " .. tostring(err)) end
            return
        end
    end
    if S.orig then return S.orig(key) end
end

-- Swaps the mod's handler for this one, once the mod's table holds it (its files can load after ours).
local function swap()
    local C = InspectUI_Context
    local h = type(C) == "table" and C.onKeyPressed or nil
    if type(h) ~= "function" or h == S.onKey or not (Events and Events.OnKeyPressed) then return end
    S.orig = h
    Events.OnKeyPressed.Remove(h)
    Events.OnKeyPressed.Remove(S.onKey)
    Events.OnKeyPressed.Add(S.onKey)
end
S._swap = swap

swap()
if Events and Events.OnGameBoot then Events.OnGameBoot.Add(swap) end
if Events and Events.OnGameStart then Events.OnGameStart.Add(swap) end
