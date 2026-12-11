-- ZeD-UI/42/media/lua/client/ZeD/Overrides/ItemMenu.lua
-- ============================================================================
-- MENU ADDITIONS (override, client) — things that had only one way in
--   * Move to (an item's menu): the World window's open container, your main
--     inventory, the bags you wear or hold, key rings, the floor. Vanilla shows
--     its own only to controller players and aims it at its hidden loot page;
--     ZeD's replaces it for everyone, so stashing is not drag-only.
--   * Rename (an item's menu): any item, as the card's name row does. Vanilla
--     names only bags, keys and evolved dishes; those keep vanilla's option.
--   * Loot all / Transfer all (an item's menu, controller): vanilla's pair
--     reads the hidden pages; ZeD's use the windows' containers.
--   * Take all (a container's world menu): empty a container you can see
--     without opening the World window first.
-- The moves go through ZeD.ContainerControls (ZeD's floor, corpse items,
-- vanilla's walk-to-container). Nothing is wrapped here — the options ride
-- the OnFill* menu events, hooked once behind a global flag so a Lua reload
-- never adds them twice.
-- ============================================================================

require "ISUI/ISInventoryPaneContextMenu"
require "ISUI/ISTextBox"
require "ZeD/ContainerControls"
require "ZeD/SafeMode"

-- In safe mode (SafeMode.lua) both menu fillers step aside: vanilla's own
-- Move To / Loot all / Transfer all stay, aimed at its own pages, which are back.

local CT = ZeD.ContainerControls
local RENAME_MAX = 28   -- vanilla's MAXIMUM_RENAME_LENGTH

local function txt(key, fallback) return getTextOrNull(key) or fallback end

-- The World window's open container, if it is a real one (not the floor). pn: the menu's player (their own window)
local function worldActive(pn)
    local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn)
    if not (win and win:isVisible() and win._containers and win._activeContainer) then return nil end
    local e = win._containers[win._activeContainer]
    if not (e and e.inventory and not e.isFloor and not e.locked) then return nil end
    return e.inventory, e.name
end

local function floorInv(pn)
    local f = ZeD_WorldWindow and ZeD_WorldWindow.getFloorContainer and ZeD_WorldWindow.getFloorContainer(pn)
    return f or (ISInventoryPage and ISInventoryPage.GetFloorContainer and ISInventoryPage.GetFloorContainer(pn))
end

-- true when every item already sits in inv
local function allIn(items, inv)
    for _, it in ipairs(items) do if it:getContainer() ~= inv then return false end end
    return true
end

local function onMove(items, dest, pn)
    local playerObj = getSpecificPlayer(pn)
    if not playerObj then return end
    if dest:getType() ~= "floor" and not luautils.walkToContainer(dest, pn) then return end
    -- Like vanilla's onMoveItemsTo, a favourite moves when the player asks for it by
    -- name. Which destinations are offered for a favourite is decided in addMoveTo.
    -- A held or worn item comes off inside the move, just before its transfer: a gate or rule that refuses the
    -- destination leaves it in the hand (L1-1). The floor's drop takes things off by itself (vanilla's dropItem).
    CT.moveItems(playerObj, items, dest, true)
end

local function addMoveTo(context, playerObj, pn, items)
    local dests = {}
    local anyFav = false
    for _, it in ipairs(items) do if it:isFavorite() then anyFav = true; break end end
    local function add(name, inv)
        -- vanilla's canMoveTo rule: a favourite is not offered a place outside your own inventory
        if not inv then return end
        if anyFav and not inv:isInCharacterInventory(playerObj) then return end
        if not allIn(items, inv) then dests[#dests + 1] = { name = name, inv = inv } end
    end
    local wInv, wName = worldActive(pn)
    add(wName or txt("ContextMenu_MoveToContainer", "Container"), wInv)
    add(txt("ContextMenu_MoveToInventory", "Inventory"), playerObj:getInventory())
    local seen = {}
    local function bag(item)
        if item and not seen[item] and ISInventoryPaneContextMenu.canMoveTo(items, item, pn) then
            seen[item] = true
            add(item:getName(), item:getInventory())
        end
    end
    local worn = playerObj:getWornItems()
    for i = 0, worn:size() - 1 do bag(worn:get(i):getItem()) end
    bag(playerObj:getPrimaryHandItem())
    bag(playerObj:getSecondaryHandItem())
    local inv = playerObj:getInventory():getItems()
    for i = 0, inv:size() - 1 do
        local it = inv:get(i)
        if it:isItemType(ItemType.KEY_RING) or it:hasTag(ItemTag.KEY_RING) then bag(it) end
    end
    add(txt("ContextMenu_Floor", "Floor"), floorInv(pn))
    if #dests == 0 then return end
    local option = context:addOption(txt("ContextMenu_Move_To", "Move To"))
    local sub = context:getNew(context)
    context:addSubMenu(option, sub)
    for _, d in ipairs(dests) do
        local o = sub:addOption(d.name, items, onMove, d.inv, pn)
        if d.inv:getType() ~= "floor" and not ISInventoryPaneContextMenu.hasRoomForAny(playerObj, d.inv, items) then
            o.notAvailable = true
        end
    end
end

-- Rename: vanilla's prompt and length rule, for anything vanilla does not name
local function vanillaNames(item)
    if instanceof(item, "InventoryContainer") or instanceof(item, "Key") then return true end
    if item:isItemType(ItemType.KEY_RING) or item:hasTag(ItemTag.KEY_RING) then return true end
    if instanceof(item, "Food") and item:haveExtraItems() and item:getExtraItems():size() >= 3 then return true end
    return false
end

local function onRenameClick(_, button, playerObj, item)
    if button.internal ~= "OK" then return end
    local entry = button.parent and button.parent.entry
    local text = entry and entry:getText() or ""
    text = text:match("^%s*(.-)%s*$")
    if text == "" then return end
    if text:len() > RENAME_MAX then
        HaloTextHelper.addBadText(playerObj, getText("IGUI_PlayerText_ItemNameTooLong", RENAME_MAX))
        return
    end
    item:setName(text)
    item:setCustomName(true)
    pcall(function() item:syncItemFields() end)
end

-- One rename prompt at a time, and a prompt opened from an item card goes (as
-- Cancel) when that card shuts, shows another item, or its drawer or window
-- folds. Without this, a prompt from a double click stayed on screen through
-- every later tab, both windows and a layout reset, and a second click
-- stacked a second one.
local live = nil   -- { box, item, card, misses }

local function boxOpen(box)
    if not box or box._dead then return false end
    local ok, vis = pcall(box.isVisible, box)
    return ok and vis and true or false
end

local function cancelBox(box)
    -- (punch list 234: a box not yet showing still goes; one left behind stayed up, out of the pad's reach)
    if not box or box._dead then return end
    if box.answerCancel then pcall(box.answerCancel, box) else pcall(box.close, box) end
end

local function closeRename()
    local l = live
    live = nil
    if l then cancelBox(l.box) end
end

-- the card still shows this item, on screen (its drawer and window open)
local function cardHolds(card, item)
    if not card or card.item ~= item then return false end
    local ok, vis = pcall(card.isReallyVisible, card)
    return ok and vis and true or false
end

-- (each tick; two misses in a row, as the Equip tab's card is hidden and shown
-- again within one frame's draw)
local function watchRename()
    local l = live
    if not l then return end
    if not boxOpen(l.box) then live = nil; return end
    if not l.card then return end
    if cardHolds(l.card, l.item) then l.misses = 0; return end
    l.misses = l.misses + 1
    if l.misses >= 2 then closeRename() end
end

-- A name box opened from a menu or a wheel takes the controller (the car's and the container's names too, ZeD_Names.lua)
local function givePad(box, pn)
    local jd = JoypadState.players[pn + 1]
    if not jd then return end
    -- (Nov 14 2026, punch list 231: live, the box never had the pad: the menu that ran this option closes after
    -- it and hands the pad on before the box shows. The box takes it now, again for its first few ticks if
    -- something took it, and gives it back to the window that had it when it closes.)
    local back = getJoypadFocus and getJoypadFocus(pn) or nil
    if back and back.vanillaMenu ~= nil then back = nil end   -- (the closing menu itself: no)
    local F = ZeD.Input and ZeD.Input.Focus
    box.prevFocus = back or (F and F.getFocusedWindow and F.getFocusedWindow(pn)) or nil
    setJoypadFocus(pn, box)
    local ticks = 0
    local function hold()
        ticks = ticks + 1
        if ticks > 5 or not boxOpen(box) then Events.OnTick.Remove(hold); return end
        if getJoypadFocus(pn) ~= box and not (OnScreenKeyboard and OnScreenKeyboard.IsVisible and OnScreenKeyboard.IsVisible()) then
            setJoypadFocus(pn, box)
        end
    end
    Events.OnTick.Add(hold)
end

local function onRename(item, pn, card)
    -- (Nov 14 2026, punch list 234: Rename ran twice for one choice and left two boxes. A box already up for this
    -- item is the one: it comes to the front and takes the pad, and no second one opens.)
    local l = live
    if l and l.item == item and l.box and not l.box._dead then
        pcall(function() l.box:setVisible(true); l.box:bringToTop() end)
        if JoypadState.players[pn + 1] then setJoypadFocus(pn, l.box) end
        return
    end
    closeRename()
    local box = ISTextBox:new(0, 0, 280, 180, ZeD.tr("UI_ZeD_ItemMenu_NameThis"), item:getName(), nil, onRenameClick, pn, getSpecificPlayer(pn), item)
    box:initialise()
    box:addToUIManager()
    givePad(box, pn)
    live = { box = box, item = item, card = card, misses = 0 }
end

local function onFillInventory(pn, context, rawItems)
    if ZeD.Safe.on() then return end
    local playerObj = getSpecificPlayer(pn)
    if not (playerObj and context and rawItems) then return end
    local items = ISInventoryPane.getActualItems(rawItems)
    if #items == 0 then return end
    -- vanilla's controller-only Move To / Loot all / Transfer all aim at its hidden pages
    context:removeOptionByName(txt("ContextMenu_Move_To", "Move To"))
    local hadLoot = context:getOptionFromName(txt("IGUI_invpage_Loot_all", "Loot all")) ~= nil
    local hadXfer = context:getOptionFromName(txt("IGUI_invpage_Transfer_all", "Transfer all")) ~= nil
    if hadLoot then context:removeOptionByName(txt("IGUI_invpage_Loot_all", "Loot all")) end
    if hadXfer then context:removeOptionByName(txt("IGUI_invpage_Transfer_all", "Transfer all")) end

    addMoveTo(context, playerObj, pn, items)

    local src = items[1]:getContainer()
    if hadLoot and src then
        context:addOption(txt("IGUI_invpage_Loot_all", "Loot all"), playerObj, CT.takeAll, src, CT.takeDest(playerObj))   -- (the bag on show)
    end
    local wInv = worldActive(pn)
    if hadXfer and src and (wInv or floorInv(pn)) then
        context:addOption(txt("IGUI_invpage_Transfer_all", "Transfer all"), playerObj, CT.transferAll, src, wInv or floorInv(pn))
    end

    if #items == 1 and not vanillaNames(items[1]) then
        context:addOption(getText("ContextMenu_RenameBag"), items[1], onRename, pn)
    end
end

-- Take all on a container's world menu
local function containerTitle(c)
    -- a container renamed the game's way goes by its own name (ISInventoryPage) (L1-7)
    local custom = c.getCustomName and c:getCustomName()
    if custom then return custom end
    return getTextOrNull("IGUI_ContainerTitle_" .. tostring(c:getType())) or tostring(c:getType())
end

-- The game's own lock rule for a container on the ground (ISInventoryPage's refreshBackpacks, the same one the
-- World window uses): only a built object (IsoThumpable) locked to this character is shut; a padlock opens for
-- whoever carries its key. A combination lock stays shut (isLockedToCharacter). (L1-2)
local function lockedTo(obj, playerObj)
    local ok, r = pcall(function()
        if not instanceof(obj, "IsoThumpable") then return false end
        if obj:isLockedByPadlock() and playerObj:getInventory():haveThisKeyId(obj:getKeyId()) then return false end
        return obj:isLockedToCharacter(playerObj)
    end)
    return ok and r or false
end

local function onFillWorld(pn, context, worldobjects, test)
    if test or ZeD.Safe.on() then return end
    local playerObj = getSpecificPlayer(pn)
    if not (playerObj and context and worldobjects) or playerObj:getVehicle() then return end
    local found, seen = {}, {}
    for _, obj in ipairs(worldobjects) do
        if obj and not seen[obj] and obj.getContainerCount and not lockedTo(obj, playerObj) then
            seen[obj] = true
            for i = 0, obj:getContainerCount() - 1 do
                local c = obj:getContainerByIndex(i)
                if c and c:isExplored() and not c:isEmptyOrUnwanted(playerObj) then found[#found + 1] = c end
            end
        end
    end
    if #found == 0 then return end
    local label = getText("IGUI_invpage_Loot_all")
    if #found == 1 then
        context:addOption(label, playerObj, CT.takeAll, found[1], playerObj:getInventory())
        return
    end
    local option = context:addOption(label)
    local sub = context:getNew(context)
    context:addSubMenu(option, sub)
    for _, c in ipairs(found) do
        sub:addOption(containerTitle(c), playerObj, CT.takeAll, c, playerObj:getInventory())
    end
end

if not _G._zedItemMenuHooked then
    _G._zedItemMenuHooked = true
    Events.OnFillInventoryObjectContextMenu.Add(onFillInventory)
    Events.OnFillWorldObjectContextMenu.Add(onFillWorld)
    Events.OnTick.Add(function() if ZeD.ItemMenu and ZeD.ItemMenu._watch then ZeD.ItemMenu._watch() end end)
end

-- the card's name row asks through the same prompt with a controller
-- (rename(item, pn, card): the card ties the prompt to it)
ZeD.ItemMenu = ZeD.ItemMenu or {}
ZeD.ItemMenu.rename = onRename
ZeD.ItemMenu.closeRename = closeRename
ZeD.ItemMenu.givePad = givePad
ZeD.ItemMenu.RENAME_MAX = RENAME_MAX
ZeD.ItemMenu._watch = watchRename
