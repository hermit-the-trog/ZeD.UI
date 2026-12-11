-- ZeDUI/tools/qa/page_buttons_sim.lua  (Dec 10 2026)
-- The bridge for mods on the game's container buttons (PageButtons.lua; 1.2, "Built for the biggest collections!").
-- The real PageButtons.lua runs on a small copy of how the game makes its container buttons, with small stand-in
-- mods written here for each way a real one does it:
--   1  nothing on: the list is left alone, no mod asked anything
--   2  a name or picture put in by a wrap of addContainerButton, or set on the button after the refresh, shows
--   3  a button shut the game's way by a mod locks ZeD's; the game's own locked crate stays the window's to say
--   4  names kept on the object (two mods), only while the mod is on, and which wins over the game's Rename
--   5  errors leave the list as it is, and after three the reading stops
--   6  a right-click presses the game's button: the mod finds its button under the pointer and the page on the crate
--   7  what is never pressed: the floor, the main inventory, the round box, a locked one, a missing button, paused
--   8  a mod's error on the press; an empty menu is put away; the controller's menu opens on the strip
--   9  the strip's handlers: press and release on the same button, a cancelled drag, a bag being dragged
--  10  the Character strip's X and its prompt; the World window's Z menu row, only when a mod added to the menu
--  13  a container a mod put a button for (in the game's event or after the refresh) is one more on ZeD's strip, and
--      which are not: the game's own, a shut or locked one, a made-up list, one from before he moved
--  14  a color a mod paints a button; the order a mod keeps the bags in
--  11  the windows' own code calls all of it, and a container a mod locks does not stay on show
-- Run: lua.exe ZeDUI/tools/qa/page_buttons_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end
local SRC = slurp("42/media/lua/client/ZeD/PageButtons.lua")

-- the game, faked -----------------------------------------------------------------------------------------------
local modsOn = {}
getActivatedMods = function()
    return { size = function() return #modsOn end, get = function(_, i) return modsOn[i + 1] end }
end
require = function() end
instanceof = function(o, cls) return type(o) == "table" and o.cls == cls end
local function tex(n) return { cls = "Texture", n = n } end
ContainerButtonIcons = { crate = tex("crate"), fridge = tex("fridge"), SeatFrontLeft = tex("seat") }
local function inv(ty, t)
    t = t or {}
    return { ty = ty, getType = function(s) return s.ty end,
             getContainingItem = function() return t.item end, getParent = function() return t.parent end,
             getCustomName = function() return t.custom end }
end
local function obj(md, cls, shut)
    return { cls = cls or "IsoObject", md = md, hasModData = function(s) return s.md ~= nil end,
             getModData = function(s) return s.md end, isLockedToCharacter = function() return shut == true end }
end
local menu
getPlayerContextMenu = function() return menu end
local function newMenu()
    menu = { rows = {}, vis = false, getIsVisible = function(s) return s.vis end, setVisible = function(s, v) s.vis = v end,
             isEmpty = function(s) return #s.rows == 0 end }
end
local pages, po
po = { getPlayerNum = function() return 0 end }
getPlayerInventory = function() return pages.char end
getPlayerLoot = function() return pages.world end
getFilenameOfClosure = function(f) return f == ISInventoryPage.vanillaRMD and "E:\\game\\media\\lua\\client\\ISUI\\ISInventoryPage.lua"
    or "C:/steam/workshop/1/mods/M/media/lua/client/M.lua" end

-- the game's page: makes a button a container, as ISInventoryPage:addContainerButton (reusing the buttons of the last
-- refresh, so a stale mark on one must not carry to another container)
local function newPage()
    local p = { backpacks = {}, pool = {}, conDefault = tex("box"), inventoryPane = {} }
    return setmetatable(p, { __index = ISInventoryPage })
end
local function newGame()
    ISInventoryPage = {}
    function ISInventoryPage:addContainerButton(c, t, name, tip)
        local b = table.remove(self.pool, 1) or {}
        b.page, b.inventory, b.name, b.tooltip, b.textureOverride = self, c, name, tip, nil
        b.image = instanceof(t, "Texture") and t or ContainerButtonIcons[c:getType()] or self.conDefault
        b.onclick, b.onRightMouseDown = function() end, ISInventoryPage.onBackpackRightMouseDown
        self.backpacks[#self.backpacks + 1] = b
        return b
    end
    function ISInventoryPage:onBackpackRightMouseDown() menu.vis = true; menu.rows = {}
        if self.inventory:getParent() then menu.rows[1] = "Rename" end end
    ISInventoryPage.vanillaRMD = ISInventoryPage.onBackpackRightMouseDown
    function ISInventoryPage:refreshBackpacks()
        for i, b in ipairs(self.backpacks) do table.insert(self.pool, i, b) end
        self.backpacks = {}
        for _, a in ipairs(self.asks) do self:addContainerButton(a[1], a[2], a[3], a[3]) end
    end
    pages = { char = newPage(), world = newPage() }
    pages.char.asks, pages.world.asks = {}, {}
    newMenu()
end
local logged, paused, eaten, worldWin, mode = {}, false, false, nil, "kbm"
local function load()
    ZeD = { tr = function(k) return (k:gsub("UI_ZeD_Prompt_", "")) end, logOnce = function(k) logged[#logged + 1] = k end,
            T = { px = function(n) return n end }, PausedLook = { on = function() return paused end },
            Input = { Detector = { getMode = function() return mode end } } }
    assert(loadstring(SRC))()
    logged = {}
    return ZeD.PageButtons
end
ZeD_CharacterWindow = { rightReleaseEaten = function() local e = eaten; eaten = false; return e end }
ZeD_WorldWindow = { getWindow = function() return worldWin end }
local function refresh(side) pages[side]:refreshBackpacks() end

-- the scene: a crate, a fridge, a bag on the ground, the floor
local crateO, fridgeO
local crate, fridge, bag, floor
local function scene()
    crateO, fridgeO = obj(), obj()
    crate, fridge = inv("crate", { parent = crateO }), inv("fridge", { parent = fridgeO })
    bag, floor = inv("bag", { item = {} }), inv("floor")
    pages.world.asks = { { crate, nil, "Crate" }, { fridge, nil, "Fridge" }, { bag, tex("bagitem"), "School Bag" },
                         { floor, tex("floor"), "Floor" } }
end
local function list()
    return { { inventory = crate, name = "Crate", texture = "t1", sourceType = "object", isoObject = crateO },
             { inventory = fridge, name = "Fridge", texture = "t2", sourceType = "object", isoObject = fridgeO },
             { inventory = bag, name = "School Bag", texture = "t3", sourceType = "ground_container" },
             { inventory = floor, name = "Floor", texture = "t4", isFloor = true } }
end
local PB
-- one read: the first puts the bridge in place, then the game refreshes its buttons, then the read that counts
local function dressed()
    PB.dress("world", po, list()); refresh("world")
    return PB.dress("world", po, list())
end

-- 1. nothing on
newGame(); scene(); PB = load()
local l = dressed()
ok(l[1].name == "Crate" and l[1].texture == "t1" and not l[1].locked and l[1].isoObject == crateO, "1: the crate is the window's own")
ok(l[2].texture == "t2" and l[3].texture == "t3" and l[4].name == "Floor", "1: so are the rest")
local same = list()
ok(PB.dress("world", po, same) == same, "1: the same list comes back")
local make = ISInventoryPage.addContainerButton
PB.dress("world", po, list())
ok(ISInventoryPage.addContainerButton == make, "1: the wrap goes on once")
load().dress("world", po, list())
ok(ISInventoryPage.addContainerButton == make, "1: and not again on a Lua reload")
ok(#logged == 0, "1: no error")

-- 2. names and pictures
newGame(); scene()
do  -- stand-in: changes what it hands on (a truck's parts), and the picture after (an aircraft's seats)
    local old = ISInventoryPage.addContainerButton
    function ISInventoryPage:addContainerButton(c, t, name, tip)
        if c == fridge then name, tip, t = "Fridge (Circuit off)", "Fridge (Circuit off)", ContainerButtonIcons.crate end
        local b = old(self, c, t, name, tip)
        if c == bag then b.image = "seat picture" end
        return b
    end
    -- stand-in: paints the buttons after the refresh (a container customizer)
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        for _, b in ipairs(self.backpacks) do if b.inventory == crate then b.name, b.tooltip, b.image = "Nails", "Nails", "nail box" end end
    end
end
PB = load(); l = dressed()
ok(l[1].name == "Nails" and l[1].texture == "nail box", "2: set on the button after the refresh")
ok(l[2].name == "Fridge (Circuit off)" and l[2].texture.n == "crate", "2: handed on changed")
ok(l[3].texture == "seat picture" and l[3].name == "School Bag", "2: the picture alone")
ok(l[4].name == "Floor" and l[4].texture == "t4", "2: the floor, untouched, stays")
-- the reused buttons: another place, the crate gone
pages.world.asks = { { fridge, nil, "Fridge" }, { floor, tex("floor"), "Floor" } }
refresh("world"); l = PB.dress("world", po, list())
ok(l[1].name == "Crate" and l[4].name == "Floor" and l[4].texture == "t4", "2: a reused button leaves no mark of the last one")
-- Character side: the main inventory keeps its own, a bag takes its picture
local main, worn = inv("none"), inv("bag", { item = {} })
pages.char.asks = { { main, tex("pocket"), "Inventory" }, { worn, tex("bagitem"), "Duffel" } }
refresh("char"); pages.char.backpacks[1].name = "X"; pages.char.backpacks[2].image = "painted"
pages.char.backpacks[2].onclick, pages.char.backpacks[2].textureOverride = nil, "lock"
l = PB.dress("char", po, { { inventory = main, name = "Inventory", isMain = true }, { inventory = worn, name = "Duffel", texture = "t" } })
ok(l[1].name == "Inventory" and l[2].texture == "painted" and not l[2].locked, "2: the Character strip: the bag's picture only")

-- 3. a mod's lock
newGame(); scene()
do
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        for _, b in ipairs(self.backpacks) do
            if b.inventory == fridge then b.onclick, b.textureOverride = nil, "lock.png" end
            if b.inventory == bag then b.onclick = nil end   -- (no padlock: some other use of the button)
        end
    end
end
PB = load(); l = dressed()
ok(l[2].locked == true and l[2].modLocked == true and l[2].isoObject == nil, "3: shut by the mod: locked, with no lock card")
ok(not l[1].locked and not l[3].locked and not l[4].locked, "3: the others are open")
do  -- stand-in: shuts it, then takes the button off the page (a sealed vending machine)
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        for i = #self.backpacks, 1, -1 do
            if self.backpacks[i].inventory == fridge then table.insert(self.pool, table.remove(self.backpacks, i)) end
        end
    end
end
refresh("world"); refresh("world"); l = PB.dress("world", po, list())
ok(#pages.world.backpacks == 3 and l[2].modLocked == true and not l[1].locked, "3: shut and taken off the page: locked too")
ok(#pages.world._zedMade == 4, "3: the list of buttons starts again at each refresh")
fridgeO.cls, fridgeO.isLockedToCharacter = "IsoThumpable", function() return true end
l = PB.dress("world", po, list())
ok(not l[2].modLocked and l[2].isoObject == fridgeO, "3: the game's own locked crate is the window's to say")
local al = list(); al[2].locked = true
l = PB.dress("world", po, al)
ok(l[2].locked and not l[2].modLocked and l[2].isoObject == fridgeO, "3: one the window lists as locked keeps its lock card")

-- 4. names kept on the object
newGame(); scene(); crateO.md = { SmarterStorage_Name = "Ammo", renameEverything_name = "Old" }; fridgeO.md = { renameEverything_name = "Cold" }
modsOn = {}; PB = load(); l = dressed()
ok(l[1].name == "Crate" and l[2].name == "Fridge", "4: neither mod on: not read")
modsOn = { "\\SmarterStorage", "EverythingHasAName" }; PB = load(); l = dressed()
ok(l[1].name == "Ammo" and l[2].name == "Cold", "4: both on")
crate.getCustomName, fridge.getCustomName = function() return "Renamed" end, function() return "Renamed" end
l = list(); l[1].name, l[2].name = "Renamed", "Renamed"; PB.dress("world", po, l)
ok(l[1].name == "Ammo" and l[2].name == "Renamed", "4: the game's Rename wins over one, not over the other")
crateO.md = { SmarterStorage_Name = "" }
l = list(); PB.dress("world", po, l)
ok(l[1].name == "Crate", "4: an empty name is no name")
modsOn = {}

-- 5. errors
newGame(); scene(); PB = load(); dressed()
crate.getType = function() error("boom") end
for _ = 1, 5 do l = PB.dress("world", po, list()) end
ok(#l == 4 and l[1].name == "Crate", "5: the list is whole")
ok(PB.strikes == 3, "5: the reading stops after three")
ok(PB.dress("world", nil, l) == l, "5: no player, no read")

-- 6. the press
newGame(); scene()
local found, pageInv, title
do  -- stand-in: the game's menu, then its own row on the button under the pointer (a storage customizer)
    local old = ISInventoryPage.onBackpackRightMouseDown
    function ISInventoryPage:onBackpackRightMouseDown(x, y)
        old(self, x, y)
        found = {}
        for _, b in ipairs(self.page.backpacks) do if b.mouseOver then found[#found + 1] = b.inventory end end
        pageInv, title = self.page.inventory, self.page.title
        menu.rows[#menu.rows + 1] = "Customize"
    end
end
PB = load(); l = dressed()
local win = { playerNum = 0, _containers = l, _activeContainer = 2 }
ok(PB.press(win, "world", l[2]) == true, "6: pressed")
ok(#found == 1 and found[1] == fridge, "6: the mod finds the fridge's button under the pointer, and no other")
ok(pageInv == fridge and pages.world.inventoryPane.inventory == fridge and title == "Fridge", "6: the game's page is on the fridge")
ok(menu.vis and #menu.rows == 2 and menu.rows[2] == "Customize", "6: the game's row and the mod's")
ok(menu._zedAnchorX == nil, "6: by mouse the menu opens at the pointer")
local anyOver = false
for _, b in ipairs(pages.world.backpacks) do anyOver = anyOver or b.mouseOver end
ok(not anyOver, "6: no button is left under the pointer")

-- 7. never pressed
local n0 = 0
local function pressedAny(e, w) found = nil; local r = PB.press(w or win, "world", e); return r or found ~= nil end
ok(not pressedAny(l[4]), "7: the floor")
ok(not pressedAny({ inventory = crate, isMain = true }), "7: the main inventory")
ok(not pressedAny({ inventory = crate, isNearby = true }), "7: the round box")
ok(not pressedAny({ inventory = crate, locked = true }), "7: a locked one")
ok(not pressedAny({ inventory = inv("crate", { parent = obj() }) }), "7: one the game has no button for")
ok(not pressedAny(nil), "7: no entry")
local loose = inv("crate"); pages.world.asks[#pages.world.asks + 1] = { loose, nil, "?" }; refresh("world")
ok(not pressedAny({ inventory = loose }), "7: a container in no bag and on no object (the game's handler would throw)")
paused = true; ok(not pressedAny(l[1]), "7: paused"); paused = false
ok(pressedAny(l[1]), "7: and the crate still is")

-- 8. errors, the empty menu, the controller's place
for _, b in ipairs(pages.world.backpacks) do if b.inventory == crate then b.onRightMouseDown = function() error("boom") end end end
ok(pcall(PB.press, win, "world", l[1]) and logged[#logged] ~= nil, "8: a mod's error stops nothing and is logged")
newMenu()
for _, b in ipairs(pages.world.backpacks) do if b.inventory == crate then b.onRightMouseDown = function() menu.vis = true end end end
PB.press(win, "world", l[1])
ok(menu.vis == false, "8: a menu with nothing on it is put away")
PB.press(win, "world", l[2], 300, 200)
ok(menu.vis and menu._zedAnchorMode == "cursor" and menu._zedAnchorX == 300 and menu._zedAnchorY == 200, "8: the controller's menu opens on the strip")
menu = nil; getPlayerContextMenu = function() return nil end
for _, b in ipairs(pages.world.backpacks) do b.onRightMouseDown = function() end end
ok(pcall(PB.press, win, "world", l[1]), "8: no menu at all (a dead player)")
newMenu(); getPlayerContextMenu = function() return menu end

-- 9. the strip
local hit
for _, b in ipairs(pages.world.backpacks) do b.onRightMouseDown = function(s) hit = s.inventory end end
local zone
local strip = { hitZoneAt = function() return zone end, getAbsoluteX = function() return 100 end, getAbsoluteY = function() return 50 end,
                getWidth = function() return 36 end }
win._containerStrip = strip
PB.bindStrip(strip, win, "world")
local function click() hit = nil; strip:onRightMouseDown(1, 1); return strip:onRightMouseUp(1, 1) end
zone = { id = 1 }; ok(click() == true and hit == crate, "9: a World button")
zone = { id = 4 }; click(); ok(hit == nil, "9: the floor: nothing")
zone = { id = "wt_sort" }; click(); ok(hit == nil, "9: the sort row: nothing")
zone = nil; ok(click() == true and hit == nil, "9: between buttons: nothing, and the world menu stays shut")
zone = { id = 1 }; hit = nil; strip:onRightMouseUp(1, 1); ok(hit == nil, "9: a release that was not pressed here")
strip:onRightMouseDown(1, 1); strip:onRightMouseUpOutside(1, 1); hit = nil; strip:onRightMouseUp(1, 1); ok(hit == nil, "9: nor one let go outside")
eaten = true; click(); ok(hit == nil, "9: a press that cancelled a drag"); click(); ok(hit == crate, "9: the next one counts")
win._stripDrag = {}; click(); ok(hit == nil, "9: a button being dragged"); win._stripDrag = nil
local cwin = { playerNum = 0, _containers = { { inventory = main, isMain = true }, { inventory = worn, name = "Duffel" } } }
local cstrip = { hitZoneAt = strip.hitZoneAt, getAbsoluteX = strip.getAbsoluteX, getAbsoluteY = strip.getAbsoluteY }
cwin._containerStrip = cstrip
pages.char.asks = { { main, tex("pocket"), "Inventory" }, { worn, tex("bagitem"), "Duffel" } }; refresh("char")
for _, b in ipairs(pages.char.backpacks) do b.onRightMouseDown = function(s) hit = s.inventory; menu.vis = true; menu.rows = { "Drop" } end end
PB.bindStrip(cstrip, cwin, "char")
zone = { id = "cnt:2" }; hit = nil; cstrip:onRightMouseDown(1, 1); cstrip:onRightMouseUp(1, 1); ok(hit == worn, "9: a Character button")
zone = { id = "main_toggle" }; hit = nil; cstrip:onRightMouseDown(1, 1); cstrip:onRightMouseUp(1, 1); ok(hit == nil, "9: the main inventory: nothing")
ok(pages.char.inventory == nil, "9: the Character page is not moved")

-- 10. the controller
local el = { containerIdx = 2, y = 80, w = 36, h = 36 }
hit = nil; newMenu(); PB.padPress(cwin, el)
ok(hit == worn and menu._zedAnchorX == 118 and menu._zedAnchorY == 148, "10: X on a bag's button, the menu on it")
ok(PB.padPrompt(cwin, el) == "Menu", "10: its prompt")
ok(PB.padPrompt(cwin, { containerIdx = 1 }) == false and PB.padPrompt(cwin, { containerIdx = 9 }) == false, "10: no prompt where nothing opens")
worldWin = win
ISInventoryPage.onBackpackRightMouseDown = ISInventoryPage.vanillaRMD
ok(PB.menuRow(win) == nil, "10: no mod added to the menu: no row")
ISInventoryPage.onBackpackRightMouseDown = function() end
local row = PB.menuRow(win)
ok(row and row.name == "Fridge: Menu", "10: a mod did: the container's name and Menu")
hit = nil; row.onFire(); ok(hit == fridge, "10: it opens that container's menu")
for _, b in ipairs(pages.world.backpacks) do b.onRightMouseDown = function(s) menu.vis = true; menu.rows = { "x" } end end
newMenu(); mode = "gamepad"; row.onFire(); ok(menu._zedAnchorX == 136, "10: beside the strip by controller"); mode = "kbm"
win._activeContainer = 4; ok(PB.menuRow(win) == nil, "10: not for the floor"); win._activeContainer = 2
win._viewedContainer = 1; ok((PB.menuRow(win) or {}).name == "Crate: Menu", "10: the one viewed from another tab"); win._viewedContainer = nil
ok(PB.menuRow(cwin) == nil, "10: not on the Character window (X does it there)")
getFilenameOfClosure = nil; ISInventoryPage.onBackpackRightMouseDown = function() end
ok(PB.menuRow(win) == nil, "10: a build that cannot say where a function is from: no row")

-- 11. the windows call it
local W, C, M = slurp("42/media/lua/client/ZeD/ZeD_WorldWindow.lua"), slurp("42/media/lua/client/ZeD/ZeD_CharacterWindow.lua"), slurp("42/media/lua/client/ZeD/ZeD_WindowMenu.lua")
local function has(s, t) return s:find(t, 1, true) ~= nil end
ok(has(W, 'ZeD.PageButtons.dress("world", playerObj, ZeD.ExtraContainers.merge("world", playerObj, containers))'), "11: World list")
ok(has(C, 'ZeD.PageButtons.dress("char", playerObj, ZeD.ExtraContainers.merge("char", playerObj, containers))'), "11: Character list")
ok(has(W, 'ZeD.PageButtons.bindStrip(containerStrip, win, "world")') and has(C, 'ZeD.PageButtons.bindStrip(containerStrip, win, "char")'), "11: both strips")
ok(has(C, "onContextMenu = ZeD.PageButtons.padPress, promptX = ZeD.PageButtons.padPrompt"), "11: the Character strip's X")
ok(has(M, "pcall(ZeD.PageButtons.menuRow, win)"), "11: the Z menu")
ok(has(W, "if c.inventory == oldActive.inventory and not c.locked then") and has(W, "if c.modLocked then return true end"), "11: a container a mod locked does not stay on show or open")
ok(has(C, 'require "ZeD/PageButtons"') and has(W, 'require "ZeD/PageButtons"'), "11: both windows load it")

-- 12. the pad is not left on the game's hidden page; a key picked up a moment ago
newGame(); scene()
local focus, renamedWith = "zed", nil
JoypadState = { players = { {} } }
getJoypadFocus = function() return focus end
setJoypadFocus = function(_, f) focus = f end
for _, p in pairs(pages) do p.getIsVisible = function(q) return q.shown == true end end
function ISInventoryPage:onBackpackRightMouseDown() focus = pages.world end   -- (an empty menu's closeAll)
function ISInventoryPage.onRenameContainerClick(_, button) renamedWith = button; focus = pages.char end
PB = load(); l = dressed()
win = { playerNum = 0, _containers = l }
PB.press(win, "world", l[1])
ok(focus == "zed", "12: a right-click with no menu: the pad is back")
pages.world.shown = true; focus = "zed"; PB.press(win, "world", l[1])
ok(focus == pages.world, "12: the game's page on screen keeps it"); pages.world.shown = nil
focus = "zed"; ISInventoryPage.onRenameContainerClick(nil, "OK", po, crate)
ok(focus == "zed" and renamedWith == "OK", "12: the rename box: the game's own work done, the pad back")
JoypadState.players = {}
focus = "zed"; PB.press(win, "world", l[1])
ok(focus == pages.world, "12: no pad on this player: left as the game has it")
newGame(); scene()
do
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        for _, b in ipairs(self.backpacks) do
            if b.inventory == fridge then b.onclick, b.textureOverride = nil, "lock.png" end
        end
    end
end
fridgeO.cls = "IsoThumpable"
local pad, code = true, 0
fridgeO.isLockedByPadlock, fridgeO.getLockedByCode = function() return pad end, function() return code end
PB = load(); l = dressed()
ok(not l[2].modLocked and l[2].isoObject == fridgeO, "12: a padlocked crate whose key he has just picked up opens")
pad, code = false, 123; l = PB.dress("world", po, list())
ok(not l[2].modLocked, "12: so does one with a code")
code = 0; l = PB.dress("world", po, list())
ok(l[2].modLocked == true, "12: with no lock of the game's on it, a mod shut it")

-- 13. containers mods put buttons for
JoypadState = nil
do
    newGame(); scene()
    ISInventoryPage.checkExplored = function(_, c) c.looked = true end
    local trailer, cart, late, shutOne, lockedOne, all = inv("trailer", { parent = obj() }), inv("cart", { item = { getName = function() return "Cart" end, getTex = function() return "cart pic" end, getContainer = function() return nil end } }),
        inv("shelf", { parent = obj() }), inv("safe", { parent = obj() }), inv("locker", { parent = obj() }), inv("everything")
    local pouch = inv("pouch", { item = { getName = function() return "Pouch" end, getTex = function() return "pouch pic" end, getContainer = function() return nil end } })
    pouch.carried = true
    for _, c in ipairs({ trailer, cart, late, shutOne, lockedOne, all, pouch, crate, fridge, bag, floor }) do
        c.isInCharacterInventory = function(x) return x.carried == true end
        c.isLockedToCharacter = function(x) return x == lockedOne end
    end
    local sq, car = {}, nil
    po.getCurrentSquare = function() return sq end
    po.getVehicle = function() return car end
    getSpecificPlayer = function() return po end
    local handlers, modOn = {}, true
    triggerEvent = function(name, ...) for _, h in ipairs(handlers) do h(...) end end
    local realTrigger = triggerEvent
    -- the game's refresh, as it starts its event
    function ISInventoryPage:refreshBackpacks()
        for i, b in ipairs(self.backpacks) do table.insert(self.pool, i, b) end
        self.backpacks = {}
        triggerEvent("OnRefreshInventoryWindowContainers", self, "begin")
        for i, a in ipairs(self.asks) do
            if i == #self.asks then triggerEvent("OnRefreshInventoryWindowContainers", self, "beforeFloor") end
            self:addContainerButton(a[1], a[2], a[3], a[3])
        end
        triggerEvent("OnRefreshInventoryWindowContainers", self, "buttonsAdded")
        if self.breaks then error("the game broke") end
        triggerEvent("OnRefreshInventoryWindowContainers", self, "end")
    end
    -- stand-ins: parts of a trailer before the floor, a cart after it, a reach that adds after the whole refresh,
    -- one that shuts its button, one that lists everything in one, a pouch in a worn bag
    handlers[1] = function(page, stage)
        if not modOn then return end
        if page == pages.world and stage == "beforeFloor" then page:addContainerButton(trailer, tex("trailer pic"), "Trailer", "Trailer") end
        if page == pages.world and stage == "buttonsAdded" then
            page:addContainerButton(cart, nil, "Shopping Cart", "x")
            page:addContainerButton(shutOne, nil, "Safe", "x").onclick = nil
            page:addContainerButton(lockedOne, nil, "Locker", "x")
            page:addContainerButton(all, nil, "Everything", "x")
            page:addContainerButton(crate, nil, "Crate again", "x")
        end
        if page == pages.char and stage == "buttonsAdded" then
            page:addContainerButton(pouch, nil, "Pouch", "x"); page:addContainerButton(cart, nil, "Cart", "x")
        end
    end
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        if modOn and self == pages.world then self:addContainerButton(late, nil, "Far Shelf", "x") end
    end
    PB = load()
    assert(loadstring(slurp("42/media/lua/client/ZeD/ExtraContainers.lua")))()
    local function build(side, base)
        local function once() return PB.dress(side, po, ZeD.ExtraContainers.merge(side, po, base())) end
        once(); refresh(side); return once()
    end
    local function has(l, c) for _, e in ipairs(l) do if e.inventory == c then return e end end end
    local l = build("world", list)
    ok(has(l, trailer) and has(l, trailer).name == "Trailer" and has(l, trailer).texture.n == "trailer pic", "13: one added in the event, its name and picture")
    ok(has(l, cart) and has(l, cart).name == "Shopping Cart", "13: one in an item")
    ok(has(l, late) ~= nil, "13: one added after the refresh")
    ok(#l == 7, "13: and nothing else (" .. #l .. ")")
    ok(not has(l, shutOne) and not has(l, lockedOne) and not has(l, all), "13: not a shut one, a locked one or a made-up list")
    ok(l[#l].isFloor, "13: the floor stays last")
    ok(trailer.looked and not cart.looked, "13: looked through, as the game does its own")
    ok(triggerEvent == realTrigger, "13: the game's own function is back")
    sq = {}
    l = PB.dress("world", po, ZeD.ExtraContainers.merge("world", po, list()))
    ok(#l == 4, "13: not once he has moved")
    refresh("world"); l = PB.dress("world", po, ZeD.ExtraContainers.merge("world", po, list()))
    ok(#l == 7, "13: until the game looks again")
    car = {}; l = PB.dress("world", po, ZeD.ExtraContainers.merge("world", po, list())); ok(#l == 4, "13: nor once he is in a car"); car = nil
    pages.char.asks = { { inv("none"), tex("pocket"), "Inventory" } }
    l = build("char", function() return { { inventory = pages.char.asks[1][1], isMain = true } } end)
    ok(#l == 2 and has(l, pouch), "13: the Character strip: only what he carries")
    pages.world.breaks = true
    ok(pcall(refresh, "world") == false and triggerEvent == realTrigger, "13: an error in the game's refresh is the game's, and puts things back")
    pages.world.breaks = nil
    modOn = false
    refresh("world"); l = PB.dress("world", po, ZeD.ExtraContainers.merge("world", po, list()))
    ok(#l == 4, "13: no mod: the window's own list")
    triggerEvent = nil
end

-- 14. the color a mod paints a button (Smarter Storage's way): a small square on ZeD's; the game's own black and gray
--     none. And the order a mod keeps the bags in (Reorder Containers' way): read, and a move on ZeD's strip kept by it
do
    newGame(); scene()
    local old = ISInventoryPage.addContainerButton
    function ISInventoryPage:addContainerButton(c, ...)
        local b = old(self, c, ...)
        b.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
        if c == crate then b.backgroundColor = { r = 0.4, g = 0, b = 0, a = 1 } end
        if c == fridge then b.backgroundColor = { r = 0.7, g = 0.7, b = 0.7, a = 1 } end
        return b
    end
    PB = load()
    assert(loadstring(slurp("42/media/lua/client/ZeD/StripDecorators.lua")))()
    local dots = {}
    ZeD.Atoms = { drawStatusDot = function(_, x, y, c) dots[#dots + 1] = c end }
    local l = dressed()
    for _, e in ipairs(l) do ZeD.StripDecorators.run({}, {}, "world", e, 0, 0, 30, 30) end
    ok(#dots == 1 and dots[1].r == 0.8 and dots[1].g == 0, "14: one square, the crate's, bright enough to see")
    pages.world.blinkContainer = true
    ok(dressed()[1].modColor == nil, "14: not the tutorial's own blink")

    -- bags: the main inventory, three bags; saved = the mod's order, kept by name
    local main, b1, b2, b3 = inv("none"), inv("b1"), inv("b2"), inv("b3")
    local saved, sent = {}, 0
    local function chars()
        return { { inventory = main, isMain = true }, { inventory = b1, name = "1" }, { inventory = b2, name = "2" }, { inventory = b3, name = "3" } }
    end
    pages.char.buttonSize = 32
    pages.char.asks = { { main, nil, "" }, { b1, nil, "" }, { b2, nil, "" }, { b3, nil, "" } }
    local mk = ISInventoryPage.addContainerButton
    function ISInventoryPage:addContainerButton(c, ...)
        local b = mk(self, c, ...)
        local page = self
        b.y = (#self.backpacks - 1) * 32
        b.getY, b.setY = function(s) return s.y end, function(s, v) s.y = v end
        b.onMouseUp = function(s)
            if not s.draggingToReorder or math.abs(s.y - s.reorderStartY) <= 32 then return end
            s.draggingToReorder = false
            sent = sent + 1
            for _, o in ipairs(page.backpacks) do saved[o.inventory] = o:getY() end
            page:refreshBackpacks()
        end
        return b
    end
    local list4 = chars()
    local win = { playerNum = 0, _containers = list4, _containerOrder = { 1, 4, 2, 3 } }
    refresh("char")
    ok(PB.orderOf("char", po, list4) == nil, "14: no mod keeps an order: none")
    PB.keepOrder("char", win, 4)
    ok(sent == 0, "14: and nothing is moved")
    function ISInventoryPage:applyBackpackOrder() for _, b in ipairs(self.backpacks) do if saved[b.inventory] then b:setY(saved[b.inventory]) end end end
    local re = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks() re(self); self:applyBackpackOrder() end
    local function order() return table.concat(PB.orderOf("char", po, list4), " ") end
    ok(order() == "1 2 3 4", "14: the mod's order, as it finds it")
    PB.keepOrder("char", win, 4)
    ok(sent == 1 and order() == "1 4 2 3", "14: a bag moved on the strip moves in the mod's (" .. order() .. ")")
    refresh("char")
    ok(order() == "1 4 2 3", "14: and stays")
    saved[main] = 500
    refresh("char")
    ok(order() == "1 4 2 3", "14: the main inventory stays first")
    list4[5] = { inventory = inv("pouch") }
    ok(order() == "1 4 2 3 5" or order() == "1 4 5 2 3", "14: one the mod has no button for keeps its place")
    pages.char.backpacks[2].onMouseUp = function() error("boom") end
    list4[5] = nil
    win._containerOrder = { 1, 2, 3, 4 }
    PB.keepOrder("char", win, 2); PB.keepOrder("char", win, 2); PB.keepOrder("char", win, 2)
    ok(PB.orderOf("char", po, list4) == nil, "14: three errors and the order is the window's own again")
    local cw = slurp("42/media/lua/client/ZeD/ZeD_CharacterWindow.lua")
    local _, n = cw:gsub("ZeD%.PageButtons%.keepOrder%(", "")
    ok(n == 2 and cw:find('ZeD.PageButtons.orderOf("char"', 1, true), "14: the Character window calls them (mouse and controller)")
end

print(("page_buttons_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
