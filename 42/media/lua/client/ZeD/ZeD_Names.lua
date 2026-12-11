-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Names.lua
-- ============================================================================
-- NAMES FOR CONTAINERS AND CARS (client). A label only: nothing in play reads
-- it, and naming a thing changes nothing about it.
--
--   * A container (a crate, a shelf, any furniture that holds things) is named
--     the game's own way: ItemContainer.setCustomName, which keeps the name in
--     the object's mod data, saves it with the world and sends it to the server.
--     ZeD already shows that name (the World window's strip, title and header,
--     Take all's list). The game asks for it behind the right-click of its own
--     container button, which a mouse reaches through the strip
--     (PageButtons.lua); here the World window's box menu gets the row too, so a
--     controller has a way. The game's rule stands: not in someone else's
--     safehouse.
--   * A car has no name in the game. ZeD keeps one on the car's mod data
--     (ZeD_DashProto's NAME_KEY), saved with the car. Asked for from the car's
--     right-click and the controller's Vehicle wheel. On a server the client
--     writes its own copy and asks the server (DP.NAME), which writes its copy and
--     sends the car to every client near it: every player sees the same name.
--     Who may name a car there: whoever holds its key or finds the key in the
--     ignition (DP.mayName), and staff. Single player names any car.
--   * Everything Has a Name (EverythingHasAName) keeps a car's name on its glove
--     box; that name shows while ZeD's is not set.
--
--   ZeD.Names.car(v)              the car's name, or nil
--   ZeD.Names.mayNameCar(p, v)    may p name this car now
--   ZeD.Names.nameCar(p, v)       the name box for the car
--   ZeD.Names.menuRow(win)        the World window menu's row for the container on show, or nil
-- Cost: nothing runs per frame here. car() is two table reads, asked where a car's name is drawn.
-- ============================================================================

require "ISUI/ISTextBox"
require "ZeD/Tr"
require "ZeD/SafeMode"
require "ZeD/ZeD_DashProto"
require "ZeD/ZeD_ServerLink"

ZeD = ZeD or {}
ZeD.Names = ZeD.Names or {}
local N = ZeD.Names
local DP = ZeD.DashProto

local function tr(k, ...) return ZeD.tr(k, ...) end

local ehan = nil   -- Everything Has a Name is on (read once)
local function ehanOn()
    if ehan ~= nil then return ehan end
    ehan = false
    local list = getActivatedMods and getActivatedMods()
    for i = 0, (list and list:size() or 0) - 1 do
        if (tostring(list:get(i)):gsub("^\\", "")) == "EverythingHasAName" then ehan = true end
    end
    return ehan
end

--- The car's name, or nil: ZeD's, else the one Everything Has a Name keeps on the glove box.
function N.car(v)
    if not (v and v.hasModData) then return nil end
    if v:hasModData() then
        local s = v:getModData()[DP.NAME_KEY]
        if type(s) == "string" and s ~= "" then return s end
    end
    if ehanOn() then
        local part = v:getPartById("GloveBox")
        local s = part and part:hasModData() and part:getModData().renameEverything_vehicleName
        if type(s) == "string" and s ~= "" then return s end
    end
    return nil
end

--- May p name this car now: in it or within DP.NAME_REACH tiles; single player: any car. On a server: the key on him or in the ignition, or staff (the
--- server asks again).
function N.mayNameCar(p, v)
    if not (p and v) then return false end
    local dx, dy = p:getX() - v:getX(), p:getY() - v:getY()
    if p:getVehicle() ~= v and dx * dx + dy * dy > DP.NAME_REACH * DP.NAME_REACH then return false end
    if not (isClient and isClient()) then return true end
    local S = ZeD.ServerPart
    if (S and S.staff) or (isAdmin and isAdmin()) then return true end
    return DP.mayName(p, v)
end

--- Writes the name (nil: none) on this game's copy of the car and, on a server, asks the server to keep it for everyone.
function N.setCar(p, v, name)
    v:getModData()[DP.NAME_KEY] = name
    if isClient and isClient() then
        local S = ZeD.ServerPart
        if S and S.send then S.send(DP.MOD, DP.NAME, { veh = v:getId(), name = name or "" }, p) end
    end
end

local function onCarNamed(_, button, p, v)
    if button.internal ~= "OK" then return end
    local entry = button.parent and button.parent.entry
    local text = ((entry and entry:getText()) or ""):match("^%s*(.-)%s*$")
    if #text > DP.NAME_MAX then
        HaloTextHelper.addBadText(p, getText("IGUI_PlayerText_ItemNameTooLong", DP.NAME_MAX))
        return
    end
    N.setCar(p, v, DP.cleanName(text))   -- (an empty name takes it away)
end

--- The name box for the car (the game's text box, which ZeD shows as its own prompt). The controller takes it.
function N.nameCar(p, v)
    if not N.mayNameCar(p, v) then return end
    local pn = p:getPlayerNum()
    local box = ISTextBox:new(0, 0, 280, 180, tr("UI_ZeD_Names_NameCar"), N.car(v) or "", nil, onCarNamed, pn, p, v)
    box:initialise()
    box:addToUIManager()
    local IM = ZeD.ItemMenu
    if IM and IM.givePad then IM.givePad(box, pn) end
end

-- the car on the right-clicked squares, if any
local function carIn(worldobjects)
    for _, o in ipairs(worldobjects or {}) do
        local sq = o and o.getSquare and o:getSquare()
        local car = sq and sq:getVehicleContainer()
        if car then return car end
    end
    return nil
end

local function onFillWorld(pn, context, worldobjects, test)
    if test or ZeD.Safe.on() then return end
    local p = getSpecificPlayer(pn)
    local v = carIn(worldobjects)
    if not (p and v and context) or not N.mayNameCar(p, v) then return end
    context:addOption(tr("UI_ZeD_Names_NameCar"), p, N.nameCar, v)
end

--- The Vehicle wheel's slice (ZeD_DpadWheels' vehicle wheel): { name, icon, detail, run }, or nil.
function N.wheelEntry(p)
    local v = p and (p:getVehicle() or (ISVehicleMenu and ISVehicleMenu.getVehicleToInteractWith(p)))
    if not (v and N.mayNameCar(p, v)) then return nil end
    return { name = tr("UI_ZeD_Names_NameCar"), icon = "pencil", detail = N.car(v),
             run = function(pl) N.nameCar(pl, v) end }
end

-- ---------------------------------------------------------------------------
-- The container on show in the World window
-- ---------------------------------------------------------------------------
-- the game's own test (ISInventoryPage:onBackpackRightMouseDown): a container of an object on the ground, not a car's,
-- not in someone else's safehouse
local function nameable(entry, p)
    if not (entry and entry.inventory and entry.sourceType == "object") or entry.locked then return false end
    local inv = entry.inventory
    local o = inv:getParent()
    if not o or instanceof(o, "BaseVehicle") or inv:getContainingItem() then return false end
    local sq = o:getSquare()
    if not sq then return false end
    if SafeHouse and SafeHouse.isSafehouseAllowInteract and not SafeHouse.isSafehouseAllowInteract(sq, p) then return false end
    return true
end

--- The World window menu's row for the container on show ("Name this container"), or nil.
function N.menuRow(win)
    if ZeD.Safe.on() then return nil end
    local pn = win and win.playerNum or 0
    if not (ZeD_WorldWindow and ZeD_WorldWindow.getWindow(pn) == win) then return nil end
    local entry = (win._containers or {})[win._viewedContainer or win._activeContainer]
    local p = getSpecificPlayer(pn)
    if not (p and ISInventoryPage and ISInventoryPage.onRenameContainer and nameable(entry, p)) then return nil end
    local inv = entry.inventory
    return { name = tr("UI_ZeD_Names_NameContainer"), category = "container",
             onFire = function() ISInventoryPage.onRenameContainer(inv, pn) end }
end

if not _G._zedNamesHooked then
    _G._zedNamesHooked = true
    Events.OnFillWorldObjectContextMenu.Add(function(...) ZeD.Names._fill(...) end)
end
N._fill = onFillWorld
