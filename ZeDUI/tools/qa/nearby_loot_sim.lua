-- ZeDUI/tools/qa/nearby_loot_sim.lua  (Dec 8 2026)
-- Nearby loot as One list (NearbyLoot.lua; the director, Dec 8: "you can choose between columned containers or
-- proximity inventory"). Loads the real NearbyLoot.lua with the game faked, and checks:
--   * the setting: off by default (Columns), on for One list, always off in Lite
--   * the stand-in: every unlocked container in reach, nearest first (the Floor first, at distance 0), its things
--     in one list with size/get from 0, the summed weight; never index 0 for ipairs; the same table every refresh
--   * the From words: a place's name, "2 places" for a stack from two, the one name for a stack from one place
--   * taking: grouped by place, nearest first; the first place now, each next one when the queue reaches it; a thing
--     gone from its place since is left out; Take all leaves the unwanted, the hidden and a heavy thing
--   * a drop onto it goes into the faced container, else the first unlocked one, else the floor
--   * tick: refills when a place gains or loses a thing, else once a second
-- Run: lua.exe ZeDUI/tools/qa/nearby_loot_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end

-- the game, faked
local now = 1000
getTimestampMs = function() return now end
require = function() end
local words = { UI_ZeD_Nearby_HeadOne = "Nearby: 1 place", UI_ZeD_Nearby_HeadMany = "Nearby: %1 places",
                UI_ZeD_Nearby_Places = "%1 places" }
ZeD = {
    tr = function(k, a) return ((words[k] or k):gsub("%%1", tostring(a))) end,
    T = { px = function(n) return n end },
}
local lite, value = false, 1
ZeD.Settings = { lite = function() return lite end, nearbyLootOption = { getValue = function() return value end } }

local queue = {}
ISTimedActionQueue = { add = function(a) queue[#queue + 1] = a end }
ISBaseTimedAction = { derive = function(self, name) local c = { Type = name }; c.__index = c; return setmetatable(c, { __index = self }) end,
                      new = function(cls, ch) return setmetatable({ character = ch }, cls) end,
                      stop = function() end, perform = function() end }
function ISBaseTimedAction:forceComplete() self.done = true end
isForceDropHeavyItem = function(it) return it.heavy == true end

-- containers and things
local function container(name, typ, x, y, list)
    local c = { name = name, typ = typ, list = list or {}, w = 0, cap = 50 }
    c.getItems = function(self)
        return { size = function() return #self.list end, get = function(_, i) return self.list[i + 1] end }
    end
    c.getType = function(self) return self.typ end
    c.getCapacityWeight = function(self) local w = 0; for _, it in ipairs(self.list) do w = w + (it.wt or 1) end; return w end
    c.getEffectiveCapacity = function(self) return self.cap end
    c.isEmptyOrUnwanted = function(self) for _, it in ipairs(self.list) do if not it.unwanted then return false end end; return true end
    c.sq = { getX = function() return x end, getY = function() return y end }
    return c
end
local function item(name, c, extra)
    local it = extra or {}
    it.name = name; it.c = c
    it.getContainer = function(self) return self.c end
    it.isHidden = function(self) return self.hidden == true end
    it.isUnwanted = function(self) return self.unwanted == true end
    c.list[#c.list + 1] = it
    return it
end

local po = { getX = function() return 10.5 end, getY = function() return 10.5 end, getPlayerNum = function() return 0 end }
po.getInventory = function() return po._inv end
po._inv = container("Inventory", "none", 0, 0)

local floor = container("Floor", "floor", 0, 0)
local crateFar = container("Crate", "crate", 14, 10)     -- 3.5 away
local crateNear = container("Counter", "counter", 11, 10) -- 0.7 away
local locked = container("Safe", "safe", 10, 11)
local win = { _playerObj = po, _containers = {
    { name = "Crate", inventory = crateFar, sq = crateFar.sq },
    { name = "Counter", inventory = crateNear, sq = crateNear.sq },
    { name = "Safe", inventory = locked, sq = locked.sq, locked = true },
    { name = "Floor", inventory = floor, isFloor = true },
} }

local beans1 = item("Beans", crateFar)
local beans2 = item("Beans", crateNear)
local saw = item("Saw", crateNear)
local rock = item("Rock", floor)
item("Gold", locked)

assert(loadstring(slurp("42/media/lua/client/ZeD/NearbyLoot.lua")))()
local N = ZeD.NearbyLoot
local grabs = {}
ZeD.ContainerControls = { grabItems = function(p, items, dest) grabs[#grabs + 1] = { items = items, dest = dest }; return true end }
ZeD_WorldWindow = { getWindow = function() return win end,
                    _pickShown = function(w, p, faceOnly) return w._faced end }

-- 1. the setting
ok(N.on() == false, "1 Columns is off")
value = 2
ok(N.on() == true, "1 One list is on")
lite = true
ok(N.on() == false, "1 Lite leaves it off")
lite = false
ZeD.Settings.nearbyLootOption = nil
ok(N.on() == false, "1 no option: off")
ZeD.Settings.nearbyLootOption = { getValue = function() return value end }

-- 2. the stand-in
local e = N.entry(win)
win._containers[0] = e
local p = e.inventory
ok(N.isProxy(p), "2 entry holds the stand-in")
ok(e.isNearby == true and e.name == "Nearby: 3 places", "2 heading counts 3 places (not the locked one): " .. tostring(e.name))
ok(p:getItems():size() == 4, "2 four things in reach (not the safe's gold)")
ok(p:getItems():get(0) == rock, "2 the floor's first (distance 0)")
ok(p:getItems():get(1) == beans2 and p:getItems():get(2) == saw, "2 then the near counter's")
ok(p:getItems():get(3) == beans1, "2 then the far crate's")
ok(p:getItems():get(4) == nil, "2 nothing past the end")
ok(p:getCapacityWeight() == 4, "2 summed weight")
ok(p:getEffectiveCapacity() == 100, "2 summed capacity, floor left out")
ok(p:getType() == "zednearby", "2 its type")
ok(p:contains(saw) and not p:contains({}), "2 contains")
ok(p:hasRoomFor() == false and p:isItemAllowed() == false, "2 takes nothing in")
ok(p:getParent() == nil and p:getContainingItem() == nil and p:getVehiclePart() == nil, "2 no object, bag or car")
ok(p:isEmptyOrUnwanted(po) == false, "2 something wanted")
local n0 = 0; for _ in ipairs(win._containers) do n0 = n0 + 1 end
ok(n0 == 4, "2 ipairs never meets index 0")
ok(#win._containers == 4, "2 # never counts index 0")
local again = N.entry(win)
ok(again.inventory == p and again == e, "2 the same stand-in and entry each read")
ok(p.someUnknownCall(p) == nil, "2 an unknown call answers nil")

-- 3. the From words
ok(N.fromLabel(p, saw) == "Counter", "3 one thing: its place")
ok(N.fromLabel(p, beans1, { items = { beans1, beans2 } }) == "2 places", "3 a stack from two: 2 places")
local beans3 = item("Beans", crateFar)
ok(N.fromLabel(p, beans1, { items = { beans1, beans3 } }) == "Crate", "3 a stack from one place: its name")
ok(N.fromLabel(crateFar, saw) == nil, "3 not the stand-in: nil")
table.remove(crateFar.list)   -- (beans3 away again)

-- 4. taking from several places
ok(N.spread({ beans1, beans2 }) == true and N.spread({ beans2, saw }) == false, "4 spread")
local g = N.groups({ beans1, saw, beans2, rock }, p)
ok(#g == 3 and g[1].inv == floor and g[2].inv == crateNear and g[3].inv == crateFar, "4 groups nearest first")
ok(#g[2].items == 2, "4 the counter's two together")
queue, grabs = {}, {}
local dest = po._inv
ok(N.take(po, { beans1, beans2 }, dest) == true, "4 take queued")
ok(#grabs == 1 and grabs[1].items[1] == beans2 and grabs[1].dest == dest, "4 the near place first, now")
ok(#queue == 1 and queue[1].Type == "ZeD_NearbyNext", "4 the next place waits in the queue")
-- the far crate's beans taken by someone else before the queue reaches it
beans1.c = nil
queue[1]:update()
ok(queue[1].done == true, "4 the wait ends itself")
ok(#grabs == 1, "4 a thing gone since is left out")
beans1.c = crateFar
queue, grabs = {}, {}
N.take(po, { beans1, beans2 }, dest)
queue[1]:update()
ok(#grabs == 2 and grabs[2].items[1] == beans1, "4 the far place when the queue reaches it")
ok(#queue == 1, "4 no wait after the last place")
ok(N.take(po, {}, dest) == false, "4 nothing: false")

-- Take all
local junk = item("Junk", crateNear, { unwanted = true })
local ghost = item("Ghost", crateNear, { hidden = true })
local anvil = item("Anvil", crateFar, { heavy = true })
N.refresh(win)
queue, grabs = {}, {}
local attached = nil
ZeD.SmartAttach = { after = function(_, its) attached = its end }
ok(N.takeAll(po, p, dest) == true, "4 Take all queued")
local seen = {}
for _, gr in ipairs(grabs) do for _, it in ipairs(gr.items) do seen[it] = true end end
while #queue > 0 do local a = table.remove(queue, 1); a:update(); for _, gr in ipairs(grabs) do for _, it in ipairs(gr.items) do seen[it] = true end end end
ok(seen[rock] and seen[beans2] and seen[saw] and seen[beans1], "4 Take all takes everything wanted")
ok(not seen[junk] and not seen[ghost] and not seen[anvil], "4 not the unwanted, hidden or heavy")
ok(attached ~= nil and #attached == 4, "4 smart attach told once")
ok(N.takeAll(po, crateFar, dest) == false, "4 Take all on a real container: not the stand-in's")

-- 5. drops onto it
win._faced = 1
ok(N.dropDest(po) == crateFar, "5 into the faced container")
win._faced = nil
ok(N.dropDest(po) == crateFar, "5 else the first unlocked one")
win._containers[1].locked, win._containers[2].locked = true, true
ok(N.dropDest(po) == floor, "5 else the floor")
win._containers[1].locked, win._containers[2].locked = nil, nil

-- 6. tick
N.refresh(win)
p._sum, p._at = nil, nil
N.tick(win)
local size0 = p:getItems():size()
local apple = item("Apple", crateNear)
N.tick(win)
ok(p:getItems():size() == size0 + 1, "6 a thing put in shows at once")
table.remove(crateNear.list)
N.tick(win)
ok(p:getItems():size() == size0, "6 a thing taken leaves at once")
-- a thing moved between two places: the sum stays, nothing refills, not even on the beat (QA's hellscape, Dec 8)
local moved = table.remove(crateNear.list, 1); moved.c = crateFar; crateFar.list[#crateFar.list + 1] = moved
local before = p._view.l
N.tick(win)
ok(p._view.l == before, "6 same sum: no refill")
now = now + 1500
local srcsBefore = p._srcs
N.tick(win)
ok(p._view.l == before, "6 the beat keeps the things: no refill")
ok(p._srcs ~= srcsBefore and #p._srcs == #srcsBefore, "6 the beat puts the places in order again")
ok(N.fromLabel(p, moved) == "Crate", "6 the moved thing's From reads where it is now")
-- a place leaving reach refills, though the sum may stay
win._containers[2].locked = true
N.tick(win)
ok(p._view.l ~= before and #p._srcs == #srcsBefore - 1, "6 a place leaving reach refills")
win._containers[2].locked = nil
N.tick(win)
ok(#p._srcs == #srcsBefore, "6 a place coming into reach refills")
local steady = p._view.l
N.tick(win); N.tick(win)
ok(p._view.l == steady, "6 nothing changed: no refill frame to frame")
-- (round 3, QA Dec 9: each read of the containers called entry, which refilled every time: a full rebuild twice a second)
N.entry(win); N.entry(win)
ok(win._zedNearbyEntry.inventory == p, "7 a read keeps the same stand-in")
ok(p._view.l == steady, "7 entry does not refill when nothing changed")
win._containers[2].locked = true
N.entry(win)
ok(p._view.l ~= steady and #p._srcs == #srcsBefore - 1, "7 a read after a place left reach refills")
ok(win._zedNearbyEntry.name ~= nil and win._zedNearbyEntry.inventory == p, "7 the entry still names the places")
win._containers[2].locked = nil

print(string.format("nearby_loot_sim: %d pass, %d fail", pass, fail))
if fail > 0 then os.exit(1) end
