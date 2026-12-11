-- ZeD-UI/42/media/lua/client/ZeD/Overrides/RadioWindow.lua
-- ============================================================================
-- RADIO WINDOW OVERRIDE (client)
-- Suppress vanilla ISRadioWindow's auto-open behavior. ZeD-UI's RadioTab
-- renders the radio chassis inline in the Character/World Window
-- drawer; the legacy floating ISRadioWindow popup is redundant and breaks
-- the "complete UI, not a skin" project rule by stealing focus and covering
-- the ZeD chrome whenever a radio is equipped.
--
-- Vanilla registers ISRadioWindow.onEquip on OnEquipPrimary + OnEquipSecondary
-- in RadioCom/ISRadioWindow.lua:412-413. We unregister both handlers at boot
-- once vanilla has finished loading.
--
-- EVERY OTHER WAY IN — every route opens ZeD's existing radio card: every
-- caller of ISRadioWindow.activate goes through the wrapper below to
-- ZeD.WorldRoutes.radio:
--   * left-click on a TV or radio within 1.5 tiles (ISObjectClickHandler.doClick)
--   * right-click Device Options on a TV, house radio, placed radio or carried
--     radio (ISRadioAndTvMenu.openTvPanel / openRadioPanel, from the world menu
--     and the inventory menu), ISWorldObjectContextMenu.activateRadio
--   * the controller's Interact prompt (ISButtonPrompt:openDeviceOptions)
--   * the vehicle part menu (ISVehiclePartMenu.onDeviceOptions) and a car's
--     device parts other than its radio (ISVehicleMenu.onSignalDevice, after
--     Overrides/CarRadio.lua passes them on)
-- A radio item goes to the Character window's Radio tab, the car's radio from
-- a front seat comes up close, anything else goes to the World window's Radio
-- tab, each on that device. The game's window opens only when ZeD can't show it.
-- The dedicated TV and house radio faces are still to be drawn; until then
-- those devices use the radio card too.
--
-- The activate wrapper keeps the vanilla function once (_zedRoute), so a Lua
-- reload never wraps the wrapper. While ZeD's safe mode is on, vanilla's
-- handler is put back (the popup opens on equip again), every route opens the
-- game's window, and both are taken off once more when safe mode goes off.
-- ============================================================================

require "ZeD/SafeMode"
require "ZeD/WorldRoutes"

ZeD = ZeD or {}
-- kept on the module so a reload of this file still knows whether vanilla's handler is off
ZeD.RadioWindowHook = ZeD.RadioWindowHook or { removed = false }
local RW = ZeD.RadioWindowHook

local function suppressVanillaRadioAutoOpen()
    if RW.removed then return end
    if ISRadioWindow == nil or ISRadioWindow.onEquip == nil then return end
    -- Events.OnEquipPrimary / .OnEquipSecondary are PZ event tables that
    -- expose a .Remove(handler) method. Calling it with the same function
    -- reference vanilla used to subscribe unregisters that listener.
    if Events and Events.OnEquipPrimary and Events.OnEquipPrimary.Remove then
        Events.OnEquipPrimary.Remove(ISRadioWindow.onEquip)
    end
    if Events and Events.OnEquipSecondary and Events.OnEquipSecondary.Remove then
        Events.OnEquipSecondary.Remove(ISRadioWindow.onEquip)
    end
    RW.removed = true
end

-- safe mode: vanilla's handler goes back on, once
local function restoreVanillaRadioAutoOpen()
    if not RW.removed then return end
    RW.removed = false
    if ISRadioWindow == nil or ISRadioWindow.onEquip == nil then return end
    if Events and Events.OnEquipPrimary and Events.OnEquipPrimary.Add then
        Events.OnEquipPrimary.Add(ISRadioWindow.onEquip)
    end
    if Events and Events.OnEquipSecondary and Events.OnEquipSecondary.Add then
        Events.OnEquipSecondary.Add(ISRadioWindow.onEquip)
    end
end

-- Defer to OnGameBoot so vanilla's ISRadioWindow.lua has already executed
-- its top-level Events.OnEquipPrimary.Add(...) calls before we remove them.
Events.OnGameBoot.Add(function()
    if ZeD.Safe.on() then return end
    suppressVanillaRadioAutoOpen()
end)

ZeD.Safe.register("radio window", { leave = restoreVanillaRadioAutoOpen, enter = suppressVanillaRadioAutoOpen })

-- Has this device a window of a mod's own? Multi-VHS TVs (Workshop 3776747895), and the music players of True Music
-- (3397198968) and True Moozic (3632610172): boomboxes, walkmans, record and CD players, the hi-fi. Those two ask that
-- what is under ZeD's wrapper is a mod's: else their own is on top of it, and has already passed the device on.
local function modsOwn(under, player, dev)
    if TunaMV and type(TunaMV.isMultiVHS) == "function" and TunaMV.isMultiVHS(dev) == true then return true end
    -- (3D Working TVs & Radios, 3821610732: a set in the room plays videos and channels from the game's window, where
    -- the mod's guide, playlists and buttons are; a radio in hand or in a car keeps ZeD's)
    if ViewpointTV_Client and instanceof(dev, "IsoWaveSignal") then return true end
    local TC, HI = TCMusic, HiFiDevices
    if not (TC or HI) or player ~= getPlayer() or not ZeD.StepAside.ownerOfFn(under) then return false end
    local function listed(ty, ...)
        for _, t in ipairs({ ... }) do if t[ty] then return true end end
        return false
    end
    local hifi, floor = HI or {}, TC and TC.WorldMusicPlayer or {}
    if instanceof(dev, "Radio") then
        local cds = CustomCDMusic and CustomCDMusic.CustomDevices or {}
        return listed(dev:getFullType(), hifi, cds, TC and TC.ItemMusicPlayer or {}, TC and TC.WalkmanPlayer or {})
    end
    if instanceof(dev, "VehiclePart") then
        local it = dev:getInventoryItem()
        return it ~= nil and listed(it:getFullType(), hifi)
    end
    if not instanceof(dev, "IsoWaveSignal") then return false end
    local sp, sq = dev:getSprite(), dev:getSquare()
    if sp and listed(tostring(sp:getName()), floor) then return true end
    -- (put down as an item: the player itself lies on the device's square)
    local here = dev:getModData().RadioItemID and sq and sq:getWorldObjects()
    for i = 0, here and here:size() - 1 or -1 do
        local it = here:get(i):getItem()
        if it and instanceof(it, "Radio") and listed(it:getFullType(), hifi, floor) then return true end
    end
    return false
end

-- Every route into the game's radio window (see the header). Asked at call time: safe mode needs nothing put back.
local function hookActivate()
    if ISRadioWindow == nil or ISRadioWindow.activate == nil or ISRadioWindow._zedRoute then return end
    local vanilla = ISRadioWindow.activate
    ISRadioWindow._zedRoute = vanilla
    ISRadioWindow.activate = function(player, device, ...)
        if ZeD.Safe.on() then return vanilla(player, device, ...) end   -- safe mode: the game's window
        -- (a set with a mod's own window: where the mod loads before ZeD, the way to it is under this wrapper)
        local okM, theirs = pcall(modsOwn, vanilla, player, device)
        if okM and theirs then return vanilla(player, device, ...) end
        local ok, handled = pcall(ZeD.WorldRoutes.radio, player, device)
        if ok and handled then return nil end
        if not ok then print("[ZeD] RadioWindow: the device kept the game's window: " .. tostring(handled)) end
        return vanilla(player, device, ...)
    end
end

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(hookActivate) end
hookActivate()

-- In place of vanilla's auto-open — when the player equips a radio, if the
-- ZeD Character Window is open, refresh its radio list so the Radio tab shows
-- at once. It doesn't switch to the tab or open the window.
local function onEquipRadioAutoSwitch(player, item)
    if ZeD.Safe.on() then return end
    -- only a player on this machine: their own Character window (split view gives each local player one);
    -- anyone else (another player online, a zombie) is not ours to refresh
    if player == nil or not instanceof(player, "IsoPlayer") then return end
    if getSpecificPlayer(player:getPlayerNum()) ~= player then return end
    if item == nil or not instanceof(item, "Radio") then return end
    -- Refresh the radio list immediately so the predicate that gates the tab
    -- visibility sees the new radio without waiting for the 30-frame timer.
    local charWin = ZeD_CharacterWindow and ZeD_CharacterWindow.getInstance
                    and ZeD_CharacterWindow.getInstance(player:getPlayerNum()) or nil
    if charWin == nil then return end
    if not charWin:isVisible() then return end
    if ZeD.RadioTab and ZeD.RadioTab.buildEquippedRadios then
        charWin._radios = ZeD.RadioTab.buildEquippedRadios(player)
    end
    -- (Deliberately nothing more: equipping a radio does not touch the tab; the player opens
    -- the Radio tab when they want it. An earlier version also made Radio the active tab and
    -- picked the first radio, but never opened the drawer, so from Loot or an item card the
    -- tab lit with no card. The list refresh above still shows the tab at once.)
end

Events.OnEquipPrimary.Add(onEquipRadioAutoSwitch)
Events.OnEquipSecondary.Add(onEquipRadioAutoSwitch)
