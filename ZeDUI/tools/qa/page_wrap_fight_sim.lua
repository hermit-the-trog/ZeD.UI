-- ZeDUI/tools/qa/page_wrap_fight_sim.lua  (Dec 11 2026)
-- QA, 1.2 with BBG packs (Tactical Utility Pack): in a car the game's hidden loot page was left with no button and
-- errored every frame ("getBottom of non-table" in ISInventoryPage refreshBackpacks and update). The real
-- PageButtons.lua runs here on a small copy of the game's page and a stand-in for BBG's guard, which wraps
-- refreshBackpacks again whenever the function there is not its own (so it and ZeD's wrap sit around each other):
--   1  the wraps settle: one more layer, then none, however many times the guard looks
--   2  a refresh runs the game's code once and the mods' event once, through both wraps
--   3  in a seat with no container he can reach, the page keeps a button (the floor, emptied): no error in the
--      refresh or in the page's update, in the car and after he gets out
--   4  a refresh started inside a refresh runs the game's code, not a second turn of ZeD's watch
--   5  a page with buttons is left as the game made it
-- Run: lua.exe ZeDUI/tools/qa/page_wrap_fight_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- the game, faked -----------------------------------------------------------------------------------------------
getActivatedMods = function() return { size = function() return 0 end } end
require = function() end
instanceof = function() return false end
getTextOrNull = function(k) return k == "IGUI_ContainerTitle_floor" and "Floor" or nil end
ContainerButtonIcons = { floor = "floor pic" }
local function container(ty)
    local c = { ty = ty, items = {} }
    c.getType = function(s) return s.ty end
    c.clear = function(s) s.items = {} end
    c.removeItemsFromProcessItems = function() end
    return c
end
local floorC, seat, crate = container("floor"), container("seat"), container("crate")
local car, reachSeat = nil, false
local po = { getPlayerNum = function() return 0 end, getCurrentSquare = function() return "sq" end,
             getVehicle = function() return car end }
getSpecificPlayer = function() return po end
local handlers = {}
triggerEvent = function(name, ...) for _, h in ipairs(handlers) do h(...) end end
local realTrigger = triggerEvent

local gameRuns, errors = 0, {}
ISInventoryPage = {}
ISInventoryPage.GetFloorContainer = function() return floorC end
function ISInventoryPage:addContainerButton(c, tex, name)
    local b = { inventory = c, image = tex, name = name, onclick = function() end }
    b.getBottom = function() return 10 end
    self.backpacks[#self.backpacks + 1] = b
    return b
end
-- as the game's: the buttons of a car's seats he can reach, else the crate and the floor; then the last one's bottom
function ISInventoryPage:refreshBackpacks()
    gameRuns = gameRuns + 1
    self.backpacks = {}
    triggerEvent("OnRefreshInventoryWindowContainers", self, "begin")
    if car then
        if reachSeat then self:addContainerButton(seat, nil, "Seat") end
    else
        self:addContainerButton(crate, nil, "Crate")
        triggerEvent("OnRefreshInventoryWindowContainers", self, "beforeFloor")
        self:addContainerButton(floorC, "floor pic", "Floor")
    end
    triggerEvent("OnRefreshInventoryWindowContainers", self, "buttonsAdded")
    local h = self.backpacks[#self.backpacks]:getBottom()
    triggerEvent("OnRefreshInventoryWindowContainers", self, "end")
    return h
end
function ISInventoryPage:update()
    return self.backpacks[#self.backpacks]:getBottom()
end
local page = setmetatable({ player = 0, onCharacter = false, backpacks = {}, inventoryPane = {} }, { __index = ISInventoryPage })
getPlayerInventory = function() return nil end
getPlayerLoot = function() return page end

-- BBG's guard, as its BBG_BagGuard.lua: prunes the buttons of zipped packs in the event and after the refresh, and
-- every half second wraps refreshBackpacks again when it is not its own
local wrapper, wraps, events = nil, 0, 0
local function prune(p) for i = #p.backpacks, 1, -1 do if p.backpacks[i].inventory.zipped then table.remove(p.backpacks, i) end end end
handlers[1] = function(p, stage) events = events + 1; if stage == "buttonsAdded" or stage == "end" then prune(p) end end
local function guard()
    if ISInventoryPage.refreshBackpacks ~= wrapper then
        local orig = ISInventoryPage.refreshBackpacks
        wrapper = function(self, ...) local r = orig(self, ...); prune(self); return r end
        ISInventoryPage.refreshBackpacks = wrapper
        wraps = wraps + 1
    end
end

ZeD = { T = { px = function(n) return n end }, logOnce = function(k, e) errors[#errors + 1] = tostring(e) end }
assert(loadstring(slurp("42/media/lua/client/ZeD/ExtraContainers.lua")))()
assert(loadstring(slurp("42/media/lua/client/ZeD/PageButtons.lua")))()
local PB = ZeD.PageButtons
local function frame(f) local okd, err = pcall(f); if not okd then errors[#errors + 1] = tostring(err) end end
local function refresh() frame(function() page:refreshBackpacks() end) end

-- 1. the guard wraps at load, ZeD's goes on at its first read, the guard looks again and again
guard()
PB.dress("world", po, {})
for _ = 1, 20 do guard() end
ok(wraps == 2, "1: the guard wrapped once more, then never (" .. wraps .. ")")

-- 2. one refresh: the game's code once, the event's four stages once
gameRuns, events = 0, 0
refresh()
ok(gameRuns == 1 and events == 4, "2: the game's refresh once, its event once (" .. gameRuns .. ", " .. events .. ")")
ok(#page.backpacks == 2 and #errors == 0, "2: the crate and the floor, no error")
ok(triggerEvent == realTrigger, "2: the game's triggerEvent is back")

-- 3. in a seat with no container he can reach; then out of the car
floorC.items = { "a can he left on the road" }
car = {}
errors = {}
refresh()
for _ = 1, 30 do frame(function() page:update() end) end
ok(#errors == 0, "3: no error in the car (" .. (errors[1] or "") .. ")")
ok(#page.backpacks == 1 and page.backpacks[1].inventory == floorC and page.backpacks[1].name == "Floor", "3: the page keeps the floor's button")
ok(#floorC.items == 0, "3: emptied: nothing from the road while he sits in the car")
ok(page.backpacks[1] ~= nil and page.backpacks[1]._zedByMod == nil, "3: the game's own, not one a mod added")
reachSeat = true
refresh()
ok(#page.backpacks == 1 and page.backpacks[1].inventory == seat, "3: a seat he can reach: its button only")
car, reachSeat = nil, false
refresh()
for _ = 1, 30 do frame(function() page:update() end) end
ok(#errors == 0 and #page.backpacks == 2, "3: out of the car, as before")
ok(triggerEvent == realTrigger, "3: the game's triggerEvent is back")

-- 4. a mod that starts a refresh from inside one
gameRuns = 0
handlers[2] = function(p, stage) if stage == "begin" and not p.again then p.again = true; p:refreshBackpacks() end end
refresh()
handlers[2] = nil
ok(gameRuns == 2 and #errors == 0 and triggerEvent == realTrigger, "4: the inner refresh runs, things put back (" .. gameRuns .. ")")
ok(page._zedIn == nil and page._zedGame == false, "4: the watch ends with the outer refresh")

-- 5. a pack zipped on the crate is pruned; a page with buttons is left as the game made it
crate.zipped = true
refresh()
ok(#page.backpacks == 1 and page.backpacks[1].inventory == floorC, "5: the guard's prune is its own (the floor stays)")
crate.zipped = nil
refresh()
ok(#page.backpacks == 2 and page.backpacks[1].inventory == crate, "5: the game's buttons, untouched")

print(("page_wrap_fight_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
