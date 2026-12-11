-- ZeDUI/tools/qa/list_refresh_sim.lua  (Dec 10 2026, Build; 1.2, the biggest collections)
-- What other mods do as the game lists a container, for ZeD's lists (ListRefresh.lua), on a stand-in of the game's
-- list (the order of calls of its refreshContainer) and small stand-in mods:
--   NONE    no mod: nothing is run; InventoryRenderer asks before it lists
--   WORK    a mod's work before and after the game's, on the real container, with the window it is in; the game's own
--           part sees nothing and leaves the container's marker alone
--   BEAT    once a container until its count changes or ten seconds pass; not Nearby loot's one list
--   ERROR   a mod that throws: said once, the next runs on a new list, six and it stops
-- Run from the repo root:  lua51 ZeDUI/tools/qa/list_refresh_sim.lua
-- It prints FAIL lines and a last line "list_refresh_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]list_refresh_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- The game
function require() end
local NOW = 100000
getTimestampMs = function() return NOW end
local INV, LOOT = { onCharacter = true }, { onCharacter = false }
getPlayerInventory = function() return INV end
getPlayerLoot = function() return LOOT end
getPlayerHotbar = function() return nil end
local PL = { getPlayerNum = function() return 0 end }
local LISTED, PANES, DIRTY = 0, 0, 0
local function box(mine, ...)
    local l = { ... }
    return { l = l, isInCharacterInventory = function() return mine end, setDrawDirty = function() DIRTY = DIRTY + 1 end,
        getItems = function() return { size = function() return #l end, get = function(_, i) return l[i + 1] end } end }
end
ISInventoryPane = {}
ISInventoryPane.__index = ISInventoryPane
function ISInventoryPane:new(x, y, w, h, inv)
    PANES = PANES + 1
    return setmetatable({ inventory = inv }, ISInventoryPane)
end
function ISInventoryPane:saveSelection(t) return t end
function ISInventoryPane:restoreSelection() end
function ISInventoryPane:updateScrollbars() end
function ISInventoryPane:isMouseOver() return true end
function ISInventoryPane:updateWorldObjectHighlight() end
function ISInventoryPane:onMouseMove() error("the pointer is not on it") end
local function game(self)
    self.itemslist = {}
    if self.parent.onCharacter then self.hotbar = self.hotbar or getPlayerHotbar(self.player) end
    local kept = self:saveSelection({})
    self.collapseAll:setVisible(false)
    local items = self.inventory:getItems()
    for i = 0, items:size() - 1 do LISTED = LISTED + 1; self.itemslist[#self.itemslist + 1] = items:get(i) end
    self:restoreSelection(kept)
    self:updateScrollbars()
    self.inventory:setDrawDirty(false)
    if self:isMouseOver() then self:onMouseMove(0, 0) end
    self:updateWorldObjectHighlight()
end

local LOGS, L, RAN = {}, nil, {}
local function start(mod)
    ISInventoryPane.refreshContainer = game
    LOGS, RAN, LISTED, PANES, DIRTY = {}, {}, 0, 0, 0
    ZeD = { logOnce = function(k) LOGS[#LOGS + 1] = k end,
        NearbyLoot = { isProxy = function(i) return i.proxy == true end },
        StepAside = { ownerOfFn = function(fn) if fn ~= game then return { id = "SomeMod" } end end } }
    loadfile(CDIR .. "RowMarks.lua")()
    local f = loadfile(CDIR .. "ListRefresh.lua")
    L = f and f() or { on = function() end, run = function() end }
    if mod then mod() end
end

-- NONE
start()
local crate = box(false, { name = "a" }, { name = "b" })
L.run(crate, PL)
check("NONE nothing on, nothing run", L.on() == false and PANES == 0 and LISTED == 0)
local f = io.open(CDIR .. "InventoryRenderer.lua", "rb")
local src = f:read("*a"); f:close()
local at = src:find("local function buildItemModel", 1, true)
local ask = src:find("ZeD.ListRefresh.run(inv, playerObj)", 1, true)
check("NONE the list asks before it reads the things", at and ask and ask > at and ask < src:find("local items = inv and inv:getItems()", at, true))

-- WORK
local function mod()
    local orig = ISInventoryPane.refreshContainer
    function ISInventoryPane:refreshContainer()
        for i = 0, self.inventory:getItems():size() - 1 do self.inventory:getItems():get(i).cat = "Mine" end
        orig(self)
        RAN[#RAN + 1] = { inv = self.inventory, page = self.inventoryPage, n = self.inventory:getItems():size() }
    end
end
start(mod)
L.run(crate, PL)
check("WORK the mod's work before the game's", crate.l[1].cat == "Mine" and crate.l[2].cat == "Mine")
check("WORK and after it, on the real container", RAN[1] and RAN[1].inv == crate and RAN[1].n == 2)
check("WORK in the loot window", RAN[1] and RAN[1].page == LOOT)
check("WORK the game's own part sees nothing", LISTED == 0 and DIRTY == 0)
local bag = box(true, { name = "c" })
L.run(bag, PL)
check("WORK a bag is in the inventory window", RAN[2] and RAN[2].inv == bag and RAN[2].page == INV)
check("WORK one stand-in", PANES == 1, PANES)

-- BEAT
L.run(crate, PL)
check("BEAT once", #RAN == 2, #RAN)
crate.l[3] = { name = "d" }
L.run(crate, PL)
check("BEAT again with a thing more", #RAN == 3 and crate.l[3].cat == "Mine")
NOW = NOW + 11000
L.run(crate, PL)
check("BEAT again after ten seconds", #RAN == 4, #RAN)
L.run({ proxy = true }, PL)
L.run(nil, PL)
check("BEAT not the one list, not nothing", #RAN == 4)
for i = 1, 200 do L.run(box(false), PL) end
check("BEAT many containers", #RAN == 204, #RAN)

-- ERROR
start(function() local n = 0; function ISInventoryPane:refreshContainer() n = n + 1; RAN[n] = true; error("boom") end end)
for i = 1, 10 do L.run(box(false), PL) end
check("ERROR six and it stops", #RAN == 6 and L.on() == false, #RAN)
check("ERROR a new stand-in each time, every one logged under one name", PANES == 6 and #LOGS == 6 and LOGS[1] == LOGS[6])

print(string.format("list_refresh_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
