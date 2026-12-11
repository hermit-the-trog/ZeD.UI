-- ZeDUI/tools/qa/page_buttons_off_sim.lua  (Dec 11 2026, 1.2)
-- A container a mod takes off the game's loot page after the game made its button (Aviation Core and FTZ Flying: an
-- aircraft he may not open; Railroader: a train car's inner stores; Viewpoint RV Van; EFZF Weapon Stand's slots) is
-- left off ZeD's World strip too (PageButtons.lua, takenOff). The real PageButtons.lua runs on page_buttons_sim.lua's
-- copy of the game's buttons:
--   A  nothing taken off: the list is as it was
--   B  a mod takes the crate off at the end of the refresh: the crate is gone from ZeD's list, the rest stay
--   C  a mod takes the floor off: the floor stays
--   D  the next refresh decides: what is back on the page is back on ZeD's list
--   E  the Character strip is left as it is
--   F  one the mod shut before it took it off (a sealed vending machine) stays, locked (page_buttons_sim 3)
-- Run: lua.exe ZeDUI/tools/qa/page_buttons_off_sim.lua (from the repo root)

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


local function has(l, i) for _, e in ipairs(l) do if e.inventory == i then return true end end return false end

-- A
newGame(); scene(); PB = load()
local l = dressed()
ok(#l == 4, "A: nothing taken off, the list is whole")

-- B: a stand-in mod takes buttons off at the end of the refresh, as Aviation Core does in buttonsAdded
local drop = {}
newGame(); scene()
do
    local oldR = ISInventoryPage.refreshBackpacks
    function ISInventoryPage:refreshBackpacks()
        oldR(self)
        for i = #self.backpacks, 1, -1 do
            local b = self.backpacks[i]
            if drop[b.inventory] then
                if drop[b.inventory] == "shut" then b.onclick, b.textureOverride = nil, "lock.png" end
                table.insert(self.pool, table.remove(self.backpacks, i))
            end
        end
    end
end
PB = load()
drop[crate] = true
l = dressed()
ok(not has(l, crate), "B: the crate a mod took off is off ZeD's list")
ok(has(l, fridge) and has(l, bag) and has(l, floor) and #l == 3, "B: the rest stay")
ok(#logged == 0, "B: no error")

-- C
drop = { [floor] = true }
refresh("world"); l = PB.dress("world", po, list())
ok(has(l, floor), "C: the floor stays")
ok(has(l, crate), "C: and the crate is back (no longer taken off)")

-- D
drop = { [fridge] = true }
refresh("world"); l = PB.dress("world", po, list())
ok(not has(l, fridge) and has(l, crate), "D: the fridge off, the crate back")
drop = {}
refresh("world"); l = PB.dress("world", po, list())
ok(#l == 4, "D: nothing off: all back")

-- E
local main, worn = inv("none"), inv("bag", { item = {} })
pages.char.asks = { { main, tex("pocket"), "Inventory" }, { worn, tex("bagitem"), "Duffel" } }
drop = { [worn] = true }
refresh("char")
l = PB.dress("char", po, { { inventory = main, name = "Inventory", isMain = true }, { inventory = worn, name = "Duffel", texture = "t" } })
ok(#l == 2, "E: the Character strip is left as it is")

-- F
drop = { [fridge] = "shut" }
refresh("world"); l = PB.dress("world", po, list())
ok(has(l, fridge) and #l == 4, "F: shut, then taken off: it stays")

print("page_buttons_off_sim: " .. (pass + fail) .. " checks, " .. fail .. " failed")
os.exit(fail == 0 and 0 or 1)
