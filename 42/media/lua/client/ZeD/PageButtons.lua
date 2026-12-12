-- ZeD-UI/42/media/lua/client/ZeD/PageButtons.lua
-- ============================================================================
-- THE GAME'S OWN CONTAINER BUTTONS, READ (client): a bridge for other mods.
--
-- ZeD hides the game's inventory and loot windows but the game still keeps
-- their container buttons (ISInventoryPage.backpacks), with every mod's
-- changes on them. Mods name a crate, give it a picture, lock it or add to
-- its right-click menu there. This file carries those onto ZeD's strips:
--
--   * A right-click on a strip button (X on the Character window's strip; a
--     row of the World window's Z menu, when a mod added to that menu) presses
--     the game's button for the same container, so its menu opens: the game's
--     own rows (the bag's menu, Rename on a crate) and every mod's.
--   * A picture, a name or a lock a mod put on the game's button shows on
--     ZeD's (a color: a small square of it). What a mod put there is told from the game's own by keeping what
--     the game asked for as each button is made (install, below).
--   * A container a mod takes off the loot page after the game made its
--     button is left off the World strip too (the floor stays).
--   * A container a mod put a button for shows as one more on ZeD's
--     (ExtraContainers.lua): a trailer's parts, a cart, a longer reach.
--   * The order a mod keeps the bags' buttons in is the Character strip's, and
--     a bag dragged on the strip is moved in the mod's.
--
-- Nothing is drawn here and no mod's code runs except on that press. The
-- rest is read when a window rebuilds its container list (twice a second).
--
--   ZeD.PageButtons.dress(side, playerObj, list)  the window's list, dressed
--   ZeD.PageButtons.bindStrip(strip, win, side)   the strip's right-click
--   ZeD.PageButtons.press(win, side, entry)       the press itself
--   ZeD.PageButtons.menuRow(win)                  the Z menu's row, or nil
--   ZeD.PageButtons.orderOf(side, playerObj, list)  the list's order as a mod keeps it, or nil
--   ZeD.PageButtons.keepOrder(side, win, idx)     a bag was moved on the strip: the mod keeps the new order
-- ============================================================================

require "ZeD/Tr"
require "ZeD/ExtraContainers"
require "ZeD/StripDecorators"

ZeD = ZeD or {}
ZeD.PageButtons = ZeD.PageButtons or { strikes = 0 }
local PB = ZeD.PageButtons

local MAX_STRIKES = 3   -- this many errors while reading and the reading stops (the press still works)

-- Names two mods keep on the container's object and draw only in the game's title bar.
-- over: wins over the name the game's own Rename gave, as in that mod.
local NAMES = {
    { mod = "EverythingHasAName", key = "renameEverything_name" },
    { mod = "SmarterStorage",     key = "SmarterStorage_Name", over = true },
}
local names = nil   -- the rows of NAMES whose mod is on, read once

local function namesOn()
    if names then return names end
    names = {}
    local on = {}
    local list = getActivatedMods and getActivatedMods()
    for i = 0, (list and list:size() or 0) - 1 do
        on[(tostring(list:get(i)):gsub("^\\", ""))] = true
    end
    for _, n in ipairs(NAMES) do if on[n.mod] then names[#names + 1] = n end end
    return names
end

local function pageOf(side, pn)
    if side == "char" then return getPlayerInventory and getPlayerInventory(pn) end
    return getPlayerLoot and getPlayerLoot(pn)
end

-- What the game asks for as each button is made, kept on the button; and the page's buttons of its last refresh,
-- those a mod then takes off the page too (a sealed machine's). Put in place on the first read, so it sits around
-- the mods' own changes to this function and sees the game's words before them. Once only (a Lua reload).
local function install()
    if not (ISInventoryPage and ISInventoryPage.addContainerButton) or ISInventoryPage._zedKeepsAsked then return end
    ISInventoryPage._zedKeepsAsked = true
    PB.watchTurns()
    local make = ISInventoryPage.addContainerButton
    ISInventoryPage.addContainerButton = function(self, container, texture, name, ...)
        if not self._zedMade or #self.backpacks == 0 then self._zedMade = {} end   -- (a refresh starts with none)
        local b = make(self, container, texture, name, ...)
        if type(b) == "table" then
            b._zedName, b._zedTex = name or "", texture or false
            b._zedByMod = not self._zedGame and container or nil
            self._zedMade[#self._zedMade + 1] = b
        end
        return b
    end
    -- the rename box gives the pad to the game's inventory page, whatever was pressed; ZeD hides that page, and
    -- with the pad on it the game shows it again
    local renamed = ISInventoryPage.onRenameContainerClick
    if renamed then
        ISInventoryPage.onRenameContainerClick = function(target, button, player, ...)
            local pn = player and player:getPlayerNum() or 0
            local had = PB.padOn(pn)
            renamed(target, button, player, ...)
            PB.padKept(pn, had)
        end
    end
end

-- A loot page left with no button at all (a seat he cannot reach the container of, a mod that took them all off):
-- the game's own code reads the last button there and errors every frame (refreshBackpacks, update). The floor's
-- button keeps one, emptied while he sits in a car.
local function keepOne(page)
    if page.onCharacter or #page.backpacks > 0 or not ISInventoryPage.GetFloorContainer then return end
    local floor = ISInventoryPage.GetFloorContainer(page.player)
    if not floor then return end
    local p = getSpecificPlayer(page.player)
    if p and p:getVehicle() then floor:removeItemsFromProcessItems(); floor:clear() end
    local was = page._zedGame
    page._zedGame = true
    page:addContainerButton(floor, ContainerButtonIcons and ContainerButtonIcons.floor, getTextOrNull("IGUI_ContainerTitle_floor") or "", nil)
    page._zedGame = was
end

-- Whose turn it is in a refresh of the game's buttons: the game's own (page._zedGame), or the mods', which add theirs
-- in the game's OnRefreshInventoryWindowContainers event or after it. The game starts that event from Lua, so its
-- triggerEvent is stood in for while a refresh runs. A mod that wraps this again (as BBG packs' does whenever the
-- function is not its own) only adds a layer around it; a refresh already inside this one just runs.
function PB.watchTurns()
    local refresh = ISInventoryPage.refreshBackpacks
    if not (refresh and triggerEvent) then return end
    ISInventoryPage.refreshBackpacks = function(self, ...)
        if self._zedIn then return refresh(self, ...) end
        local real = triggerEvent
        triggerEvent = function(name, ...)
            if name ~= "OnRefreshInventoryWindowContainers" then return real(name, ...) end
            local page, stage = ...
            page._zedGame = false
            real(name, ...)
            page._zedGame = stage ~= "end"
            if stage == "buttonsAdded" then pcall(keepOne, page) end
        end
        self._zedGame, self._zedIn = true, true
        local p = getSpecificPlayer(self.player)
        self._zedAt, self._zedCar = p and p:getCurrentSquare(), p and p:getVehicle()
        local ok, err = pcall(refresh, self, ...)
        triggerEvent = real
        self._zedIn = nil
        pcall(keepOne, self)
        self._zedGame = false
        if not ok then error(err, 0) end
    end
    ZeD.ExtraContainers.add("char", "PageButtons", function(p, list) return PB.added("char", p, list) end)
    ZeD.ExtraContainers.add("world", "PageButtons", function(p, list) return PB.added("world", p, list) end)
end

--- The containers mods put buttons for on the game's page (an ExtraContainers provider; those already listed are
--- skipped there). Only what the game's own button would open: not one a mod shut, nor one locked to him, nor any
--- left from before he moved. A list a mod makes up (everything in reach in one) is nobody's container: left out.
function PB.added(side, playerObj)
    local page = pageOf(side, playerObj:getPlayerNum())
    if not page or not page.backpacks then return nil end
    local world = side == "world"
    if world and (page._zedAt ~= playerObj:getCurrentSquare() or page._zedCar ~= playerObj:getVehicle()) then return nil end
    local out = {}
    for _, b in ipairs(page.backpacks) do
        local inv = b._zedByMod
        if inv and inv == b.inventory and b.onclick ~= nil then
            local o, bag = inv:getParent(), inv:getContainingItem()
            local ok
            if not world then
                ok = bag and inv:isInCharacterInventory(playerObj)
            else
                ok = (bag or (o and not instanceof(o, "IsoPlayer"))) and not inv:isInCharacterInventory(playerObj)
                    and not inv:isLockedToCharacter(playerObj)
            end
            if ok then
                if o and page.checkExplored then page:checkExplored(inv, playerObj) end   -- (as the game fills its own)
                out[#out + 1] = { container = inv, item = bag, name = b.name, texture = b.image }
            end
        end
    end
    return out
end

-- Who has player pn's pad, and the pad given back to it when a piece of the game's code put it on the game's own
-- inventory or loot page while that is hidden.
function PB.padOn(pn)
    if not (JoypadState and JoypadState.players and JoypadState.players[pn + 1] and getJoypadFocus) then return nil end
    return getJoypadFocus(pn)
end
function PB.padKept(pn, had)
    local now = PB.padOn(pn)
    if not now or now == had then return end
    if now ~= getPlayerInventory(pn) and now ~= getPlayerLoot(pn) then return end
    if not now:getIsVisible() then setJoypadFocus(pn, had) end
end


local function buttonFor(page, inv)
    for _, b in ipairs(page and page.backpacks or {}) do
        if b.inventory == inv then return b end
    end
    return nil
end

local function entryFor(list, inv)
    for _, e in ipairs(list) do if e.inventory == inv then return e end end
    return nil
end

-- the picture the game would give the button (ISInventoryPage:addContainerButton)
local function ownImage(page, b)
    if b._zedTex and instanceof(b._zedTex, "Texture") then return b._zedTex end
    return (ContainerButtonIcons and ContainerButtonIcons[b.inventory:getType()]) or page.conDefault
end

-- Shut by a mod the way the game shuts a locked crate: no click, a padlock picture on the button. A crate the game
-- itself shuts is the window's own to say (a key he carries opens it there).
local function shutByMod(b, e, playerObj)
    if b.onclick ~= nil or not b.textureOverride or e.locked or e.isFloor then return false end
    local o = e.isoObject
    if o and instanceof(o, "IsoThumpable") then
        if o:isLockedToCharacter(playerObj) then return false end
        -- (its key picked up a moment ago: the game's button still has the padlock of its last refresh)
        if o.isLockedByPadlock and o:isLockedByPadlock() or o.getLockedByCode and o:getLockedByCode() > 0 then return false end
    end
    return true
end

-- The color a mod painted the button (the game's own are black, gray and the tutorial's red), made bright enough to
-- see, or nil.
local function paint(page, b)
    local c = b.backgroundColor
    if not c or page.blinkContainer or not (c.r and c.g and c.b) or (c.a or 0) <= 0 then return nil end
    local top = math.max(c.r, c.g, c.b)
    if top - math.min(c.r, c.g, c.b) < 0.1 then return nil end
    local k = math.max(1, 0.8 / top)
    return { r = c.r * k, g = c.g * k, b = c.b * k, a = 1 }
end

-- ...as a small square in the top left corner of ZeD's button (on the strips from the first one found)
local function square(panel, entry, x, y)
    if entry.modColor then ZeD.Atoms.drawStatusDot(panel, x + ZeD.T.px(3), y + ZeD.T.px(3), entry.modColor, ZeD.T.px(6)) end
end
local squares = false
local function showSquares()
    if squares then return end
    squares = true
    ZeD.StripDecorators.add("char", "PageButtons", square)
    ZeD.StripDecorators.add("world", "PageButtons", square)
end

-- Containers a mod took off the game's loot page after the game made their buttons (an aircraft he may not open, a
-- train car's inner stores, a weapon stand's slots): left off ZeD's World strip as well. The floor stays, and so does
-- one the mod shut first (a sealed vending machine: shown locked, below).
local function takenOff(page, list)
    local made = page and page._zedMade
    if not made or #made == 0 or not page.backpacks then return end
    local on = {}
    for _, b in ipairs(page.backpacks) do if b.inventory then on[b.inventory] = true end end
    local off = nil
    for _, b in ipairs(made) do
        if b.inventory and b.onclick ~= nil and not on[b.inventory] then off = off or {}; off[b.inventory] = true end
    end
    if not off then return end
    for i = #list, 1, -1 do
        local e = list[i]
        if off[e.inventory] and not e.isFloor and not e.isMain then table.remove(list, i) end
    end
end

local function read(side, playerObj, list)
    if side == "world" then
        takenOff(pageOf(side, playerObj:getPlayerNum()), list)
        for _, n in ipairs(namesOn()) do
            for _, e in ipairs(list) do
                local o = e.sourceType == "object" and e.inventory:getParent()
                if o and o:hasModData() and (n.over or not e.inventory:getCustomName()) then
                    local s = o:getModData()[n.key]
                    if type(s) == "string" and s ~= "" then e.name = s end
                end
            end
        end
    end
    local page = pageOf(side, playerObj:getPlayerNum())
    for _, b in ipairs(page and page._zedMade or {}) do
        if b.inventory then
            local name = b.name ~= b._zedName and type(b.name) == "string" and b.name ~= "" and b.name
            local image = b.image and b.image ~= ownImage(page, b) and b.image
            local shut = side == "world" and b.onclick == nil
            local color = paint(page, b)
            local e = (name or image or shut or color) and entryFor(list, b.inventory)
            if e and not e.isMain then
                if name then e.name = name end
                if image then e.texture = image end
                if color then e.modColor = color; showSquares() end
                if shut and shutByMod(b, e, playerObj) then
                    e.locked, e.modLocked = true, true
                    e.isoObject = nil   -- (no padlock of the game's, so no lock card)
                end
            end
        end
    end
end

--- The window's container list with what mods put on the game's buttons. Always the same list; an error leaves it
--- as it is, and after a few the reading stops.
function PB.dress(side, playerObj, list)
    if PB.strikes >= MAX_STRIKES or not playerObj then return list end
    install()
    local ok, err = pcall(read, side, playerObj, list)
    if not ok then
        PB.strikes = PB.strikes + 1
        if ZeD.logOnce then ZeD.logOnce("PageButtons: reading the game's container buttons failed", err) end
    end
    return list
end

-- ---------------------------------------------------------------------------
-- The order (Reorder Containers, Better Containers: both call it applyBackpackOrder and keep it in the buttons' y)
-- ---------------------------------------------------------------------------
local function sorted(side, pn)
    local page = pageOf(side, pn)
    if not (page and page.applyBackpackOrder and page.backpacks) or PB.strikes >= MAX_STRIKES then return nil end
    return page
end

local function byY(a, b) if a.y ~= b.y then return a.y < b.y end return a.i < b.i end

--- The window's list in the order a mod keeps its buttons in, as places in the list (the main inventory first; one
--- with no button stays behind the one before it), or nil: no such mod.
function PB.orderOf(side, playerObj, list)
    local page = playerObj and sorted(side, playerObj:getPlayerNum())
    if not page then return nil end
    local y = {}
    for _, b in ipairs(page.backpacks) do if b.inventory then y[b.inventory] = b:getY() end end
    local rows, last = {}, -100000
    for i, e in ipairs(list) do
        last = e.isMain and -100000 or y[e.inventory] or last
        rows[i] = { i = i, y = last }
    end
    table.sort(rows, byY)
    for i, r in ipairs(rows) do rows[i] = r.i end
    return rows
end

--- The player moved the window's entry idx on the strip: the mod's buttons are put in that order and the mod's own
--- release of a drag run on the one moved, so what it keeps and tells a server is its own.
function PB.keepOrder(side, win, idx)
    local page = sorted(side, win.playerNum or 0)
    local list, order = win._containers, win._containerOrder
    local b = page and list and list[idx] and buttonFor(page, list[idx].inventory)
    if not (b and order and b.onMouseUp and page.buttonSize) then return end
    local y, step = {}, page.buttonSize
    for i, ci in ipairs(order) do if list[ci] then y[list[ci].inventory] = (i - 1) * step end end
    for i, o in ipairs(page.backpacks) do o:setY(y[o.inventory] or (#order + i) * step) end
    b.reorderStartY, b.draggingToReorder = b:getY() + step * 1000, true   -- (moved far enough to count)
    local ok, err = pcall(b.onMouseUp, b, 0, 0)
    b.draggingToReorder = false
    if not ok then
        PB.strikes = PB.strikes + 1
        if ZeD.logOnce then ZeD.logOnce("PageButtons: keeping the bags' order failed", err) end
    end
end

-- ---------------------------------------------------------------------------
-- The right-click
-- ---------------------------------------------------------------------------
local function can(entry)
    if not (entry and entry.inventory) then return false end
    return not (entry.isMain or entry.isFloor or entry.isNearby or entry.locked)
end

-- the game's button for this entry, with a right-click to press
local function pressable(side, pn, entry)
    if not can(entry) then return nil end
    local page = pageOf(side, pn)
    local b = buttonFor(page, entry.inventory)
    if b and b.onRightMouseDown and page.inventoryPane then return b, page end
    return nil
end

--- Presses the game's button for a strip entry with the right mouse button: the game's menu and the mods' rows
--- open (Overrides/ContextMenu.lua draws them). ax, ay: where the menu opens for a controller; nil, at the pointer.
--- Returns true when a button was pressed.
function PB.press(win, side, entry, ax, ay)
    if ZeD.PausedLook and ZeD.PausedLook.on() == true then return false end   -- (paused: no menu, as a row's)
    local pn = win.playerNum or 0
    local b, page = pressable(side, pn, entry)
    if not b then return false end
    local inv = entry.inventory
    -- (the game's handler asks a container in no bag for the square it stands on)
    if not (inv:getContainingItem() or inv:getParent()) then return false end
    if side == "world" then
        -- the mods' rows act on the container the game's window shows (as ZeD_WorldWindow.syncLootPage puts it)
        page.inventory, page.inventoryPane.inventory, page.inventoryPane.lastinventory = inv, inv, inv
        page.title = entry.name or page.title
    end
    -- some mods look for the button under the pointer
    for _, o in ipairs(page.backpacks) do o.mouseOver = (o == b) end
    local had = PB.padOn(pn)
    local ok, err = pcall(b.onRightMouseDown, b, 1, 1)
    PB.padKept(pn, had)   -- (an empty menu's close hands the pad to the page: a car's trunk, seat or glove box)
    for _, o in ipairs(page.backpacks) do o.mouseOver = false end
    if not ok and ZeD.logOnce then ZeD.logOnce("PageButtons: a container button's right-click failed", err) end
    local menu = getPlayerContextMenu and getPlayerContextMenu(pn)
    if menu and menu:getIsVisible() then
        if menu:isEmpty() then menu:setVisible(false)
        elseif ax then menu._zedAnchorMode, menu._zedAnchorX, menu._zedAnchorY = "cursor", ax, ay end
    end
    return true
end

-- the entry a strip's hit zone stands for: World numbers them, Character says "cnt:3"
local function entryAt(win, zone)
    local id = zone and zone.id
    if type(id) == "string" and id:sub(1, 4) == "cnt:" then id = tonumber(id:sub(5)) end
    return type(id) == "number" and win._containers and win._containers[id] or nil
end

--- Gives a window's container strip its right-click. side: "char" or "world".
function PB.bindStrip(strip, win, side)
    strip.onRightMouseDown = function(self) self._rmbDown = true; return true end
    strip.onRightMouseUpOutside = function(self) self._rmbDown = nil end
    strip.onRightMouseUp = function(self, x, y)
        local mine = self._rmbDown
        self._rmbDown = nil
        -- (a press that only cancelled a list's drag; punch 290)
        if ZeD_CharacterWindow and ZeD_CharacterWindow.rightReleaseEaten() then return true end
        if not mine or win._stripDrag then return true end
        PB.press(win, side, entryAt(win, self:hitZoneAt(x, y)))
        return true
    end
end

--- The controller on a Character strip button: X opens its menu. Its prompt: the word while there is a button to
--- press, false (no prompt) otherwise.
function PB.padPress(win, el)
    local strip = win and win._containerStrip
    local entry = win and win._containers and win._containers[el.containerIdx]
    if not strip then return end
    PB.press(win, "char", entry, strip:getAbsoluteX() + math.floor((el.w or 0) / 2),
             strip:getAbsoluteY() + (el.y or 0) + math.floor((el.h or 0) / 2))
end
function PB.padPrompt(win, el)
    local entry = win and win._containers and win._containers[el.containerIdx]
    if not pressable("char", win and win.playerNum or 0, entry) then return false end
    return ZeD.tr("UI_ZeD_Prompt_Menu")
end

-- Has a mod added to the container buttons' right-click? Its function is then in another file than the game's.
-- Asked when the Z menu opens, and once per function.
local askedFn, askedAnswer = nil, false
function PB.modMenu()
    local fn = ISInventoryPage and ISInventoryPage.onBackpackRightMouseDown
    if fn == askedFn then return askedAnswer end
    askedFn, askedAnswer = fn, false
    if type(fn) ~= "function" or not getFilenameOfClosure then return false end
    local ok, file = pcall(getFilenameOfClosure, fn)
    if ok and type(file) == "string" and file ~= "" then
        askedAnswer = file:gsub("\\", "/"):match("ISUI/ISInventoryPage%.lua$") == nil
    end
    return askedAnswer
end

--- The World window's Z menu row for the container on show ("Metal Shelves: Menu"), only when a mod added to that
--- menu: X on the World strip is Take all, so this is the controller's way to it. Nil otherwise.
function PB.menuRow(win)
    local pn = win and win.playerNum or 0
    if not (ZeD_WorldWindow and ZeD_WorldWindow.getWindow(pn) == win and PB.modMenu()) then return nil end
    local entry = (win._containers or {})[win._viewedContainer or win._activeContainer]
    if not pressable("world", pn, entry) then return nil end
    return {
        name = (entry.name or "") .. ": " .. ZeD.tr("UI_ZeD_Prompt_Menu"), category = "container",
        onFire = function()
            local D, strip = ZeD.Input and ZeD.Input.Detector, win._containerStrip
            local pad = D and D.getMode and D.getMode(pn) == "gamepad"
            if pad and strip then
                PB.press(win, "world", entry, strip:getAbsoluteX() + strip:getWidth(), strip:getAbsoluteY() + ZeD.T.px(60))
            else
                PB.press(win, "world", entry)
            end
        end,
    }
end
