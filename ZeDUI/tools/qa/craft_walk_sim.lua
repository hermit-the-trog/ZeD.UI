-- ZeDUI/tools/qa/craft_walk_sim.lua  (Dec 24 2026, punch 356): a craft made after a walk to its bench. ZeD's own start
-- of a craft (CraftingTab.startCraft, CraftingCore.startPickedCraft) and of a coffee (Appliances.makeEspresso), cut from
-- the real files, no game running. The game is a stand-in with the rules read in its Java and Lua (42.23):
--   * a craft makes nothing when, at its end, one of its containers is more than 2.5 tiles from him
--     (BaseCraftingLogic.isContainersAccessible); its check at the start does not ask that
--   * the check wants him less than 3 tiles from the bench; ISEntityUI.WalkToEntity walks past 3 on a side only, and
--     luautils.walkAdj empties the queue unless told to keep it
--   * a move that does not fit ends the queue
--   * a bench behind a locked door has free tiles about it: that there is no way is found only as he walks
--     (ISWalkToTimedAction: its result is BehaviorResult.Failed, it stops, and the queue is emptied)
--   * past game speed 2 a walk is not valid: taken off without its stop, and the queue is emptied (ISTimedActionQueue.tick);
--     so is a move into a car's seat that is not beside him
-- Run from the repo root:  lua51 ZeDUI/tools/qa/craft_walk_sim.lua
-- It prints FAIL lines and a last line "craft_walk_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]craft_walk_sim%.lua$", "")
local checks, failed = 0, 0
local function is(got, want, name)
    checks = checks + 1
    if got ~= want then failed = failed + 1; print("FAIL " .. name .. " (" .. tostring(got) .. ")") end
end
local function read(f)
    local h = assert(io.open(ROOT .. "42/media/lua/client/ZeD/" .. f, "rb"))
    local s = h:read("*a"); h:close()
    return (s:gsub("\r\n", "\n"))
end
-- a function of a file, its opening line to its first "end" at the margin ("" when the file has none)
local function cut(src, open)
    local a = src:find(open, 1, true)
    return a and src:sub(a, select(2, src:find("\nend\n", a, true))) or ""
end

-- ---------------------------------------------------------------------------
-- the world: he stands at X, Y; the crates and the benches on their squares
-- ---------------------------------------------------------------------------
local LIST = { size = function(l) return #l end, get = function(l, i) return l[i + 1] end, add = function(l, v) l[#l + 1] = v end,
    contains = function(l, v) for _, x in ipairs(l) do if x == v then return true end end return false end,
    drop = function(l, v) for i, x in ipairs(l) do if x == v then table.remove(l, i); return end end end }
LIST.__index = LIST
local function list(...) return setmetatable({ ... }, LIST) end
ArrayList = { new = function() return list() end }
ResourceType = { Item = "item", Fluid = "fluid" }
CharacterTrait = {}
ZeD = { tr = function(k) return k end, CraftingTab = {} }
getText = function(k) return k end
getTimestampMs = function() return 0 end
instanceof = function() return true end

local X, Y, DARK, NOWAY, LOCKED, ROOM, SAID, QUEUE, INV
local SPEED = 1
getGameSpeed, setGameSpeed = function() return SPEED end, function(n) SPEED = n end
BehaviorResult = { Failed = "failed" }
local function square(x, y) return { x = x, y = y, getX = function() return x end, getY = function() return y end, haveElectricity = function() return true end } end
local function away(sq) return math.sqrt((sq.x + 0.5 - X) ^ 2 + (sq.y + 0.5 - Y) ^ 2) end
local function box(x, y, kind) return { items = list(), at = x and square(x, y or 0), getType = function() return kind or "crate" end, isVehicleSeat = function() return kind == "seat" end, isInCharacterInventory = function(c) return c == INV end,
    hasRoomFor = function(_, _, w) return w <= ROOM end } end
local function object(x, y, script) return { sq = square(x, y), script = script, getSquare = function(o) return o.sq end,
    getSprite = function() return { getName = function() return "appliances_cooking_01_61" end } end, getContainerCount = function() return 0 end } end
local ME = { getInventory = function() return INV end, getPlayerNum = function() return 0 end, getX = function() return X end, getY = function() return Y end,
    tooDarkToRead = function() return DARK end, hasTrait = function() return false end, isWearingAwkwardGloves = function() return false end,
    isTimedActionInstant = function() return false end }
local function thing(ty, c, o)
    local i = o or {}
    i.ty, i.c, i.uses, i.weight = ty, c, i.uses or 1, i.weight or 1
    i.getContainer = function() return i.c end
    i.getUnequippedWeight = function() return i.weight end
    i.getCurrentUses = function() return i.uses end
    i.getFullType = function() return ty end
    c.items:add(i)
    return i
end
local function count(c, ty) local n = 0; for _, i in ipairs(c.items) do if i.ty == ty then n = n + 1 end end return n end

-- a recipe: inputs { type, amount, keep, uses, or = a second type it takes, one = all of it of one type,
-- whole = an item is destroyed whole, scale = the uses one unit of it takes }; at: "bench" (a station's), "surface" or nil (by hand)
local function recipe(at, floor, ...)
    local ins = list()
    for _, d in ipairs({ ... }) do
        ins:add({ ty = d[1], n = d[2] or 1, keep = d.keep, getResourceType = function() return "item" end, isKeep = function(s) return s.keep or false end,
            isItemCount = function() return not d.uses end, getIntAmount = function(s) return s.n end, getRelativeScale = function() return d.scale or 1 end,
            isDestroy = function() return d.whole or false end,
            hasConsumeFromItem = function() return false end, hasCreateToItem = function() return false end,
            isExclusive = function() return d.one or false end, dontPutBack = function() return false end,
            canUseItem = function(s, i) return i.ty == s.ty or i.ty == d["or"] end })
    end
    return { at = at, floor = floor or false, getInputs = function() return ins end, isCanBeDoneFromFloor = function(r) return r.floor end,
        canBeDoneInDark = function() return false end, getName = function() return "Make" end, getTimedActionScript = function() end,
        isCanWalk = function() return false end, getTime = function() return 1 end }
end

-- the game's crafting logic
local LOGIC = {}
LOGIC.__index = LOGIC
HandcraftLogic = { new = function(_, bench, obj) return setmetatable({ bench = bench, obj = obj }, LOGIC) end }
function LOGIC:setContainers(cs) self.cs = cs end
function LOGIC:setRecipe(r) self.r = r end
function LOGIC:getRecipe() return self.r end
function LOGIC:isUsingRecipeAtHandBenefit() return false end
function LOGIC:isCharacterInRangeOfWorkbench() return self.obj ~= nil and away(self.obj.sq) < 3 end
function LOGIC:isContainersAccessible(cs) for _, c in ipairs(cs) do if c.at and away(c.at) > 2.5 then return false end end return true end
-- what one craft takes from the containers: the items and how many uses of each; nil when it lacks something
function LOGIC:fill()
    local out, took = list(), {}
    for _, s in ipairs(self.r:getInputs()) do
        -- (all of one type: the game tries the types one after another, in the order they lie)
        local tries, need = {}, s.n
        if s:isExclusive() then
            for _, c in ipairs(self.cs) do for _, i in ipairs(c.items) do if s:canUseItem(i) and not tries[i.ty] then tries[i.ty] = true; tries[#tries + 1] = i.ty end end end
        end
        for t = 1, math.max(1, #tries) do
            local mine = {}
            need = s.n
            for _, c in ipairs(self.cs) do
                for _, i in ipairs(c.items) do
                    if need > 0 and s:canUseItem(i) and (not tries[t] or i.ty == tries[t]) and not took[i] then
                        -- (CraftRecipeData.consumeInputFromItems: no item fills more than its uses)
                        local n = s:isItemCount() and 1 or i.uses
                        n = math.min(n / s:getRelativeScale(i.ty), n)
                        mine[#mine + 1] = { i, s.keep and 0 or s:isDestroy() and i.uses or math.min(need, n) }
                        need = need - n
                    end
                end
            end
            if need <= 0 then for _, m in ipairs(mine) do took[m[1]] = m[2]; out:add(m[1]) end; break end
        end
        if need > 0 then return nil end
    end
    return out, took
end
function LOGIC:canPerformCurrentRecipe()
    if DARK then self.data = nil; return false end
    self.data = self:fill()
    if self.r.at and not self:isCharacterInRangeOfWorkbench() then return false end
    if self.r.at == "bench" and not (self.obj and self.obj.script and self.bench) then return false end
    return self.data ~= nil
end
function LOGIC:areAllInputItemsSatisfied() return self.data ~= nil end
function LOGIC:pool()
    local l = list()
    for _, c in ipairs(self.cs) do for _, i in ipairs(c.items) do for _, s in ipairs(self.r:getInputs()) do
        if s:canUseItem(i) and not l:contains(i) then l:add(i) end
    end end end
    return l
end
function LOGIC:getMulticraftConsumedItems() return self:pool() end
function LOGIC:getPossibleCraftCount()
    local most = 100
    for _, s in ipairs(self.r:getInputs()) do
        local n = 0
        for _, i in ipairs(self:pool()) do if s:canUseItem(i) then n = n + (s:isItemCount() and 1 or i.uses) end end
        most = math.min(most, s.keep and (n >= s.n and 100 or 0) or math.floor(n / s.n))
    end
    return most
end
function LOGIC:getRecipeData()
    local items = self.data or list()
    local back = list()
    -- (the game's put-back list: every input of the craft not told to stay, used up or not)
    for _, i in ipairs(items) do back:add(i) end
    return { getAllInputItems = function() local c = list(); for _, i in ipairs(items) do c:add(i) end return c end, getAllPutBackInputItems = function() return back end }
end
function LOGIC:performCurrentRecipe()
    if not self:isContainersAccessible(self.cs) then return false end
    local _, took = self:fill()
    if not took then return false end
    for i, n in pairs(took) do
        i.uses = i.uses - n
        if i.uses <= 0 then i.c.items:drop(i); i.c = nil end
    end
    return true
end

-- his queue, the game's walks and moves
local ONTHEWAY   -- (runs as a craft's time passes)
local function wipe() for i = #QUEUE, 1, -1 do QUEUE[i] = nil end end
ISTimedActionQueue = { add = function(a) QUEUE[#QUEUE + 1] = a end, clear = wipe,
    getTimedActionQueue = function() return { queue = QUEUE, removeFromQueue = function(_, a) for i, v in ipairs(QUEUE) do if v == a then table.remove(QUEUE, i); return end end end, indexOf = function(_, a) for i, v in ipairs(QUEUE) do if v == a then return i end end return -1 end } end }
luautils = { walkAdj = function(_, sq, keep)
    if not keep then wipe() end
    if math.abs(sq.x + 0.5 - X) <= 1.6 and math.abs(sq.y + 0.5 - Y) <= 1.6 then return true end
    if NOWAY then return false end
    QUEUE[#QUEUE + 1] = { walk = sq, Type = "ISWalkToTimedAction", stop = wipe, isValid = function() return SPEED <= 2 end }
    return true
end }
ISEntityUI = { WalkToEntity = function(p, o)
    local sq = o:getSquare()
    if X < sq.x - 3 or X > sq.x + 3 or Y < sq.y - 3 or Y > sq.y + 3 then return luautils.walkAdj(p, sq, false) end
    return true
end }
ISInventoryPaneContextMenu = { transferIfNeeded = function(_, i) if i.c ~= INV then QUEUE[#QUEUE + 1] = { move = i, to = INV } end end }
ISCraftingUI = { ReturnItemToContainer = function(_, i, c) if c ~= INV then QUEUE[#QUEUE + 1] = { move = i, to = c, back = true } end end }
ISCraftingUI.ReturnItemsToOriginalContainer = function(p, l) for _, i in ipairs(l) do ISCraftingUI.ReturnItemToContainer(p, i, i.c) end end
HaloTextHelper = { addBadText = function(_, s) SAID[#SAID + 1] = s end }
ISBaseTimedAction = { new = function(class) return setmetatable({ craftStarted = false }, { __index = class }) end }
ISHandcraftAction = { Type = "ISHandcraftAction", perform = function() end, isValid = function() return true end,
    forceStop = function(a) a.stopped = true end, stop = function() wipe() end,   -- (the stop comes on the action's next turn)
    start = function(a)
        a.logic = HandcraftLogic.new(ME, a.craftBench, a.isoObject)
        a.logic:setContainers(a.containers); a.logic:setRecipe(a.craftRecipe)
        if a.manualInputs and not a.logic:canPerformCurrentRecipe() then a:forceStop(); return end
        a.craftStarted = true
    end }

-- ---------------------------------------------------------------------------
-- ZeD's code
-- ---------------------------------------------------------------------------
local CCS, CC = read("CraftingCore.lua"), { incrementCraftCount = function() end, craftBusy = function() return false end, trackCraftActions = function() end,
    craftSurface = function(_, e, b) return not b and e.table or nil end }
ZeD.CraftingCore = CC
local src = "local CC = ...\nlocal function hasAny(t) for _ in pairs(t) do return true end return false end\n" .. cut(CCS, "local function onFloor(")
for _, f in ipairs({ "moveCraftInputs", "returnCraftInputs", "isFar", "fetchBatch", "walkThere", "fetchAndWalk", "countOnDone", "sayRefused", "refusedWords", "outOfReach", "leaveFar",
        "checkedCraftStart", "prepCraftAction", "startPickedCraft", "cancelCraft" }) do src = src .. cut(CCS, "function CC." .. f .. "(") end
CC.guardRefuses = function() return false end
CC.startedByMod = function() return false end
assert(loadstring(src, "=core"))(CC)
local CTS, BOOK = read("CraftingTab.lua"), {}
assert(loadstring("local CC, _recipeByName = ...\nlocal craftSurface = CC.craftSurface\n" .. cut(CTS, "function ZeD.CraftingTab.startCheck(") .. cut(CTS, "local function startByMod(")
    .. cut(CTS, "function ZeD.CraftingTab.startCraft("), "=tab"))(CC, BOOK)
local BENCH
ZeD.Stations = { validate = function() return BENCH end, recipeSet = function() return { Make = true } end }

local function world(r, bench, o)
    o = o or {}
    X, Y, DARK, NOWAY, LOCKED, ROOM, SAID, QUEUE, INV, ONTHEWAY = 0.5, 0.5, false, false, false, 50, {}, {}, box(), nil
    SPEED = 1
    BENCH = bench and not o.table and { kind = "bench", obj = bench, comp = {} } or nil
    BOOK.Make = { name = "Make", recipe = r, allowBatch = true, stationInfo = r.at == "bench", needSurface = r.at == "surface", table = o.table and bench }
end
-- the queue run to its end: "made, run for nothing, fetched, put back"
local LISTS
local function run()
    local made, wasted, got, back = 0, 0, 0, 0
    LISTS = {}
    while #QUEUE > 0 do
        local q = QUEUE[1]
        if q.walk and not q:isValid() or q.back and q.to:isVehicleSeat() and away(q.to.at) > 2.5 then wipe(); break
        elseif q.walk and LOCKED then
            q.result = LOCKED
            q:stop(); q = nil
        elseif q.walk then X, Y = q.walk.x - 0.5, q.walk.y + 0.5
        elseif q.move then
            if not q.back and not INV:hasRoomFor(ME, (function() local w = q.move.weight; for _, i in ipairs(INV.items) do w = w + i.weight end return w end)()) then wipe(); break end
            if q.move.c then
                if q.back then back = back + 1 else got = got + 1 end
                q.move.c.items:drop(q.move); q.move.c = q.to; q.to.items:add(q.move)
            end
        elseif q.start then
            q:start()
            if q.stopped then q:stop(); q = nil
            else
                LISTS[#LISTS + 1] = q.containers   -- (what a server is given: the game sends the craft after its start)
                if ONTHEWAY then ONTHEWAY() end
                if q.logic:performCurrentRecipe() then made = made + 1 else wasted = wasted + 1 end
            end
        end
        if q then table.remove(QUEUE, 1) end
    end
    return made .. ", " .. wasted .. ", " .. got .. ", " .. back
end
local CRATES
local function press(qty, ...)
    CRATES = { ... }
    CC.craftContainers = function() return list(INV, unpack(CRATES)) end
    ZeD.CraftingTab.startCraft({ _playerObj = ME }, { selected = "Make", qty = qty or 1 })
end
local function craft(...) press(...); return run() end
local function said() return table.concat(SAID, "|") end

local SHELF = recipe("bench", false, { "Plank" }, { "Hammer", keep = true })
local FURNACE = object(6, 0, true)

print("-- a bench across the room")
world(SHELF, FURNACE)
local crate = box(1, 0)
local hammer = thing("Hammer", crate); thing("Plank", crate)
is(craft(1, crate), "1, 0, 2, 1", "all of it in the crate beside him: it comes along, the shelf is made, the hammer goes back")
is(hammer.c, crate, "  ... into its crate")
is(said(), "", "  ... and nothing to say")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", INV); thing("Plank", INV); thing("Nails", crate)
is(craft(1, crate), "1, 0, 0, 0", "all of it on him, a crate only stands there: made")
is(LISTS[1] and #LISTS[1], 1, "  ... and the server is not given the crate either")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 5 do thing("Plank", crate) end
is(craft(3, crate), "3, 0, 4, 1", "three at once: three made, three of the five planks and the hammer fetched")
is(count(crate, "Plank"), 2, "  ... the other two stay")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", INV); thing("Plank", INV); for _ = 1, 5 do thing("Plank", crate) end
is(craft(3, crate), "3, 0, 2, 0", "one plank on him: two fetched")
local JAR = recipe("bench", false, { "Glue", 2, uses = true }, { "Jar" }, { "Jar", 2 })
world(JAR, FURNACE)
crate = box(1, 0); thing("Glue", crate, { uses = 5 }); thing("Glue", crate, { uses = 5 }); thing("Glue", crate, { uses = 5 }); for _ = 1, 12 do thing("Jar", crate) end
is(craft(3, crate), "3, 0, 11, 1", "glue by its uses (two tubes for three), and two slots of one kind: each jar for one; the tube with some left goes back")
local FORGE = recipe("bench", false, { "Iron", 4, ["or"] = "Steel", one = true }, { "Tongs", keep = true })
world(FORGE, FURNACE)
crate = box(1, 0); local tongs = thing("Tongs", crate); for _ = 1, 5 do thing("Iron", crate) end; for _ = 1, 4 do thing("Steel", crate) end
local got = craft(2, crate)
is(got:sub(1, 4), "2, 0", "two bars, each of one metal, from five iron and four steel: both made")
is(tongs.c == crate and said(), "", "  ... the tongs go back, nothing to say")
world(FORGE, FURNACE)
crate = box(1, 0); tongs = thing("Tongs", crate); for _ = 1, 2 do thing("Steel", INV) end; for _ = 1, 8 do thing("Iron", crate) end
is(craft(2, crate):sub(1, 4) .. " " .. tostring(tongs.c == crate), "2, 0 true", "two steel on him and eight iron in the crate: both made of iron")
world(FORGE, FURNACE); ROOM = 12
crate = box(1, 0); tongs = thing("Tongs", crate); for _ = 1, 4 do thing("Iron", crate) end; for _ = 1, 3 do thing("Steel", crate, { weight = 2 }) end; for _ = 1, 4 do thing("Iron", crate) end
is(craft(2, crate) .. " " .. count(crate, "Steel") .. " " .. said(), "2, 0, 9, 1 3 ", "three steel between eight iron: both of iron, and the steel, too little for one, stays in the crate")
-- (small pieces: two uses' worth a unit in the game's list, one in its craft)
local PIECES = recipe("bench", false, { "Piece", 10, scale = 0.5 })
world(PIECES, FURNACE)
crate = box(1, 0); for _ = 1, 20 do thing("Piece", crate) end
is(craft(2, crate), "2, 0, 20, 0", "ten small pieces for each of two: all twenty come along")
local SCUTCH = recipe("bench", false, { "Hemp", 1, uses = true, whole = true })
world(SCUTCH, FURNACE)
crate = box(1, 0); for _ = 1, 4 do thing("Hemp", crate, { uses = 5 }) end
is(craft(4, crate):sub(1, 7), "4, 0, 4", "four bundles, each destroyed whole for one: all four come along")
local MELT = recipe("bench", false, { "Tongs", keep = true }, { "Pipe", ["or"] = "Tongs" })
world(MELT, FURNACE)
crate = box(1, 0); tongs = thing("Tongs", crate); for _ = 1, 4 do thing("Pipe", crate) end
is(craft(3, crate) .. " " .. tostring(tongs.c == crate), "3, 0, 4, 1 true", "his tongs are iron as well: three pipes come along for three, not two")
local floor = box(nil, nil, "floor")
world(SHELF, FURNACE)
hammer = thing("Hammer", floor); thing("Plank", floor)
is(craft(1, floor), "1, 0, 2, 0", "off the floor beside him: made")
is(hammer.c == INV, true, "  ... and the hammer stays on him, not on the floor at the bench")
world(SHELF, FURNACE)
local seat = box(1, 0, "seat"); crate = box(1, 0)
hammer = thing("Hammer", seat); for _ = 1, 3 do thing("Plank", crate) end
press(3, seat, crate); ONTHEWAY = function() DARK = true end
is(run() .. " " .. tostring(hammer.c == INV) .. " " .. count(crate, "Plank"), "1, 0, 4, 2 true 2", "a hammer off a car's seat, refused at the second of three: the planks left go back, the hammer stays on him")

print("-- the game sped up")
world(SHELF, FURNACE)
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
press(3, crate); SPEED = 4
is(run() .. " " .. tostring(hammer.c == crate) .. " " .. SPEED, "3, 0, 4, 1 true 2", "sped up while he fetches: down to 2 for the walk, all made, the hammer goes back")

print("-- Cancel on the card's band")
world(SHELF, FURNACE)
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
press(3, crate)
local mineToo = { _playerObj = ME, _craftQueued = {} }
for _, q in ipairs(QUEUE) do if q.start then mineToo._craftQueued[#mineToo._craftQueued + 1] = q end end
for _ = 1, 2 do local q = table.remove(QUEUE, 1); q.move.c.items:drop(q.move); q.move.c = INV; INV.items:add(q.move) end
is(CC.cancelCraft(mineToo), true, "two of four things fetched, then Cancel")
is(run():sub(1, 7) .. count(crate, "Plank") .. " " .. tostring(hammer.c == crate) .. " " .. X, "0, 0, 03 true 0.5", "  ... he fetches no more, stays where he is, and both go back into the crate")
world(SHELF, object(2, 0, true))
crate = box(1, 0); thing("Hammer", crate); thing("Plank", crate)
press(1, crate)
mineToo = { _playerObj = ME, _craftQueued = { QUEUE[3] } }
is(CC.cancelCraft(mineToo) and run(), "0, 0, 2, 2", "beside the bench as before: the moves run on, and both go back after")
world(SHELF, FURNACE)
local mine = {}
QUEUE[1] = mine
crate = box(1, 0); thing("Hammer", INV); thing("Plank", INV)
press(1, crate)
is(QUEUE[1] ~= mine, true, "what he was doing is given up for the walk, as with the game's own walk")

print("-- a bench within reach, as before")
world(SHELF, object(2, 0, true))
QUEUE[1] = mine
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
press(3, crate)
is(QUEUE[1] == mine, true, "no walk: what he was doing goes on")
table.remove(QUEUE, 1)
is(run(), "3, 0, 2, 1", "  ... one craft's things fetched, the others' used from the crate")
-- (3 on neither side, and past 3 tiles across: the game's walk stays where he is, and its check refuses the craft)
world(SHELF, object(3, 3, true)); X, Y = 0.7, 0.7
crate = box(1, 0); thing("Hammer", INV); thing("Plank", INV)
is(craft(1, crate), "1, 0, 0, 0", "a bench just past 3 tiles, cornerwise: he steps up to it and it is made")

print("-- made from the floor, at a table")
local FROMFLOOR = recipe("surface", true, { "Plank" }, { "Hammer", keep = true })
world(FROMFLOOR, FURNACE)
crate = box(1, 0); thing("Hammer", crate); thing("Plank", crate)
is(craft(1, crate), "1, 0, 2, 1", "past a walk its things come along too")
world(FROMFLOOR, object(2, 0, true))
crate = box(1, 0); thing("Hammer", crate); thing("Plank", crate)
is(craft(1, crate), "1, 0, 0, 0", "beside it they are used where they lie, as before")

print("-- no way there, too heavy, too dark")
world(SHELF, FURNACE); NOWAY = true
crate = box(1, 0); hammer = thing("Hammer", crate); local plank = thing("Plank", crate)
is(craft(1, crate), "0, 0, 2, 2", "no way there: nothing made, all of it goes back")
is(hammer.c == crate and plank.c == crate, true, "  ... into the crate")
is(said(), "UI_ZeD_Craft_NoWay", "  ... and he says so")
world(SHELF, FURNACE); ROOM = 10
crate = box(1, 0); thing("Hammer", INV); thing("Plank", crate, { weight = 20 })
is(craft(1, crate), "0, 0, 0, 0", "more than he can hold, and the bench across the room: not started")
is(said(), "IGUI_ToHeavy", "  ... and he says why")
world(SHELF, object(2, 0, true)); ROOM = 10
crate = box(1, 0); thing("Hammer", INV); thing("Plank", crate, { weight = 20 })
is(craft(1, crate), "1, 0, 0, 0", "beside the bench it is made from where it lies")
world(SHELF, FURNACE); ROOM = 10
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 5 do thing("Plank", crate, { weight = 3 }) end
is(craft(5, crate), "3, 0, 4, 1", "five heavy ones: as many as he can carry there")
is(hammer.c == crate and said(), "IGUI_ToHeavy", "  ... the hammer goes back, and he says why no more")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", INV); plank = thing("Plank", INV)
press(1, crate); INV.items:drop(plank)
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_CraftingWindow_Error_Inputs", "a plank gone on the way: not started, and said")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", INV); thing("Plank", INV)
press(1, crate); DARK = true
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_CraftingWindow_Error_TooDark", "the light goes out on the way: not started, and said")
world(SHELF, FURNACE)
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
press(3, crate); DARK = true
is(run() .. " " .. said(), "0, 0, 4, 4 IGUI_CraftingWindow_Error_TooDark", "  ... what he fetched goes back into the crate")
is(hammer.c == crate and count(crate, "Plank"), 3, "  ... all of it")
world(SHELF, FURNACE)
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
press(3, crate); ONTHEWAY = function() DARK = true end
is(run() .. " " .. said(), "1, 0, 4, 3 IGUI_CraftingWindow_Error_TooDark", "  ... after the first of three: that one is made, the rest goes back")
world(SHELF, FURNACE); NOWAY = true
floor = box(nil, nil, "floor"); hammer = thing("Hammer", floor); thing("Plank", floor)
is(craft(1, floor) .. " " .. tostring(hammer.c == floor), "0, 0, 2, 2 true", "no way there, seen at once: what lay on the floor is laid down again")

world(SHELF, FURNACE); LOCKED = BehaviorResult.Failed
crate = box(1, 0); hammer = thing("Hammer", crate); plank = thing("Plank", crate)
is(craft(1, crate), "0, 0, 2, 2", "a locked door on the way: nothing made, all of it goes back")
is(hammer.c == crate and plank.c == crate and said(), "UI_ZeD_Craft_NoWay", "  ... into the crate, and he says so")
world(SHELF, FURNACE); LOCKED = "his own key"
crate = box(1, 0); thing("Hammer", crate); thing("Plank", crate)
is(craft(1, crate) .. " " .. said(), "0, 0, 2, 0 ", "he turns away himself: it ends there, with no word, as the game's walk does")

print("-- in a bag on his back")
local function bag() local b = box(); b.isInCharacterInventory = function() return true end; return b end
world(SHELF, FURNACE); ROOM = 10
local worn = bag(); thing("Hammer", worn); thing("Plank", worn, { weight = 20 })
is(craft(1, worn), "1, 0, 0, 0", "the bench across the room: the bag goes with him, nothing is unpacked, too heavy to hold or not")
world(SHELF, FURNACE)
worn, crate = bag(), box(1, 0); thing("Hammer", worn); for _ = 1, 2 do thing("Plank", worn); thing("Plank", crate) end
is(craft(3, worn, crate), "3, 0, 1, 0", "  ... and a batch fetches only what the bag lacks")
world(SHELF, object(2, 0, true))
worn = bag(); thing("Hammer", worn); thing("Plank", worn)
is(craft(1, worn), "1, 0, 2, 1", "beside the bench it is unpacked, as the game does")
world(SHELF, object(2, 0, true)); ROOM = 10
worn = bag(); thing("Hammer", worn); thing("Plank", worn, { weight = 20 })
is(craft(1, worn), "1, 0, 0, 0", "  ... and made from the bag when it is too heavy to hold")

print("-- ingredients chosen on the card")
-- (the choice itself is cb_calls_craft_sim's: here each craft holds the plank it was given)
local function picked(qty, ...)
    CRATES = { ... }
    CC.craftContainers = function() return list(INV, unpack(CRATES)) end
    CC.pickedCraftAction = function(_, _, entry, bench, containers, used, surface)
        local l, a = HandcraftLogic.new(ME, bench and bench.comp, bench and bench.obj or surface), ISBaseTimedAction.new(ISHandcraftAction, ME)
        l:setContainers(containers); l:setRecipe(entry.recipe)
        l.fill = function(s)
            local out, had = list(), nil
            for _, c in ipairs(s.cs) do for _, i in ipairs(c.items) do
                if i.ty == "Hammer" then out:add(i) elseif i.ty == "Plank" and not used[i] and not had then had = i; out:add(i) end
            end end
            return had and out or nil
        end
        l:canPerformCurrentRecipe()
        if not l.data then return nil end
        for _, i in ipairs(l.data) do if i.ty == "Plank" then used[i] = true end end
        a.character, a.craftBench, a.isoObject, a.containers, a.craftRecipe = ME, bench and bench.comp, bench and bench.obj or surface, containers, entry.recipe
        a.manualInputs, a.items, a.stopOnWalk = {}, l.data, not entry.recipe.walk
        return a, l
    end
    local e = BOOK.Make
    CC.startPickedCraft({ _playerObj = ME }, { selected = "Make", _selEntry = e, picks = { Make = { "Plank" } }, qty = qty })
end
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
picked(2, crate)
is(run() .. " " .. said(), "2, 0, 3, 1 ", "two of chosen planks, the bench across the room: both made")
world(SHELF, FURNACE); ROOM = 10
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate, { weight = 11 }) end
picked(2, crate)
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_ToHeavy", "a chosen one he cannot carry there: not started, and he says why")
world(SHELF, FURNACE); ROOM = 10
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate, { weight = 4 }) end
picked(3, crate)
is(run() .. " " .. said(), "2, 0, 3, 1 IGUI_ToHeavy", "three chosen ones, two are all he can carry: two made, and he says why no more")
world(SHELF, object(2, 0, true)); ROOM = 10
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate, { weight = 4 }) end
picked(3, crate)
is(run() .. " " .. said(), "3, 0, 3, 1 ", "  ... beside the bench all three, the last from the crate")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", INV); plank = thing("Plank", INV)
picked(1, crate); INV.items:drop(plank)
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_CraftingWindow_Error_Inputs", "the chosen one gone: the game's refusal is said")
world(SHELF, FURNACE)
crate = box(1, 0); hammer = thing("Hammer", crate); plank = thing("Plank", crate)
picked(1, crate); DARK = true
is(run() .. " " .. said() .. " " .. tostring(hammer.c == crate and plank.c == crate), "0, 0, 2, 2 IGUI_CraftingWindow_Error_TooDark true", "too dark at the bench: the chosen one and the hammer go back")
-- (what a batch has on its way is counted once, not again for each of its crafts)
local asked = 0
world(SHELF, FURNACE); ROOM = 1000
crate = box(1, 0); thing("Hammer", crate)
for _ = 1, 40 do thing("Plank", crate).getUnequippedWeight = function() asked = asked + 1; return 1 end end
picked(40, crate)
is(run():sub(1, 5) .. " " .. tostring(asked <= 40 * 4), "40, 0 true", "forty of chosen planks: each is weighed a few times, not forty (" .. asked .. ")")
local SHEET = recipe(nil, false, { "Plank" }); SHEET.walk = true
world(SHEET)
crate = box(1, 0); thing("Plank", crate)
picked(1, crate); ONTHEWAY = function() X = 6.5 end
is(run(), "1, 0, 1, 0", "one he may walk away from while it runs: the crate he leaves does not undo it")

if CTS:find("local function startByMod(", 1, true) then   -- (1.2)
print("-- a mod's own start (ZeD_CraftExtras)")
world(SHELF, FURNACE)
crate = box(1, 0); thing("Hammer", crate); for _ = 1, 3 do thing("Plank", crate) end
CC.countContainers = function() return CC.craftContainers() end
ZeD.CraftExtras = { starts = function() return true end, containers = function() end, most = function(_, m) return m + 1 end,
    start = function(p, logic, n)   -- (as the game's own start walks for a table's recipe)
        ISEntityUI.WalkToEntity(p, logic.obj)
        local t = {}
        for i = 1, n do
            t[i] = ISBaseTimedAction.new(ISHandcraftAction, p)
            t[i].character, t[i].craftBench, t[i].isoObject, t[i].containers, t[i].craftRecipe = p, logic.bench, logic.obj, logic.cs, logic.r
        end
        return t
    end }
is(craft(4, crate) .. " " .. said(), "3, 0, 4, 1 IGUI_CraftingWindow_Error_Inputs", "past the game's count it is the mod's: its things come along, one that lacks its own is not run, and the hammer goes back")
world(SHELF, FURNACE); ROOM = 10
crate = box(1, 0); hammer = thing("Hammer", crate); for _ = 1, 4 do thing("Plank", crate, { weight = 4 }) end
is(craft(5, crate) .. " " .. said() .. " " .. tostring(hammer.c == crate), "2, 0, 3, 1 IGUI_ToHeavy true", "a mod's batch heavier than he can carry: two made, said once, and the hammer goes back")
ZeD.CraftExtras = nil
end

-- ---------------------------------------------------------------------------
print("-- the card's band while he fetches: one look through the queue a frame")
-- ---------------------------------------------------------------------------
do
    local q, looks, crafts = { queue = {} }, 0, {}
    for i = 1, 100 do q.queue[i] = { move = i } end
    for i = 1, 50 do crafts[i] = { getJobDelta = function() return 0.5 end }; q.queue[100 + i] = crafts[i] end
    function q:indexOf(a) for i, v in ipairs(self.queue) do looks = looks + 1; if v == a then return i end end return -1 end
    local was = ISTimedActionQueue.getTimedActionQueue
    ISTimedActionQueue.getTimedActionQueue = function() return q end
    assert(loadstring("local CC = ...\n" .. cut(CCS, "function CC.craftProgress(")))(CC)
    local win = { _playerObj = ME, _craftQueued = crafts, _craftQueuedRecipe = "Make" }
    q.current = q.queue[1]
    local name, pct, cur = CC.craftProgress(win)
    is(name == "Make" and pct == 0 and cur == nil and looks <= 200, true, "fifty crafts behind a hundred moves: waiting, " .. looks .. " looks")
    for _ = 1, 103 do table.remove(q.queue, 1) end
    q.current, looks = q.queue[1], 0
    name, pct, cur = CC.craftProgress(win)
    is(name == "Make" and pct == 0.5 and cur == crafts[4] and looks <= 200, true, "the fourth of them running: it is the one named, " .. looks .. " looks")
    q.current = crafts[2]
    is(select(3, CC.craftProgress(win)), nil, "one just finished, gone from the queue: not the one named")
    q.queue, q.current = {}, nil
    is(CC.craftProgress(win), nil, "none left: the band is gone")
    ISTimedActionQueue.getTimedActionQueue = was
end

-- ---------------------------------------------------------------------------
print("-- the station picked across the room is kept while he walks to it")
-- ---------------------------------------------------------------------------
do
    local st = read("Stations.lua")
    local bench, near = { getSquare = function() return { getZ = function() return 0 end } end, getObjectIndex = function() return 1 end }, 4
    local let = 0
    local ST = { gen = 0, reachFor = function() return 4.5 end, unbind = function() let = let + 1 end }
    local bind = { [0] = { obj = bench, kind = "stove" } }
    local f = assert(loadstring("local ST, _bind, partDist, call, isEntityKind = ...\n" .. cut(st, "local function craftWaits(") .. cut(st, "function ST.validate(")))
    f(ST, bind, function() return near end, function(o, m, ...) return o[m] and o[m](o, ...) end, function() return false end)
    local him = { getPlayerNum = function() return 0 end, getVehicle = function() end, isDead = function() return false end, getZ = function() return 0 end }
    QUEUE = { { walk = true }, { craftRecipe = {}, isoObject = bench } }
    ST.validate(him); near = 9
    is(ST.validate(him) ~= nil and let, 0, "the way round a wall takes him 9 tiles off, a craft of his waits at it: kept")
    QUEUE = { { craftRecipe = {}, isoObject = {} } }
    ST.validate(him)
    is(let, 1, "no craft waits at it: let go, as before")
    let, near = 0, 4
    him.getZ = function() return 1 end
    QUEUE = { { walk = true }, { craftRecipe = {}, isoObject = bench } }
    ST.validate(him)
    is(let, 0, "the way there goes over another floor: kept")
    QUEUE = {}
    ST.validate(him)
    is(let, 1, "  ... and with no craft waiting let go")
    -- the World window shut to watch him go
    local tick
    local w = assert(loadstring("local ST, _bind, getTimestampMs, getSpecificPlayer, ZeD_WorldWindow, keep = ...\nlocal _wdAt\n" .. cut(st, "local function craftWaits(") .. cut(st, "local function watchdog(") .. "\nkeep(watchdog)"))
    local ms, asked = 0, 0
    w({ unbind = function() let = let + 1 end, validate = function() asked = asked + 1 end }, bind, function() ms = ms + 300; return ms end, function() return him end,
        { isOpen = function() return false end }, function(fn) tick = fn end)
    let = 0
    QUEUE = { { walk = true }, { craftRecipe = {}, isoObject = bench } }
    tick()
    is(let .. " " .. asked, "0 1", "the World window shut while he walks there: the bench is kept, and asked for as with the window open")
    QUEUE = {}
    tick()
    is(let .. " " .. asked, "1 1", "  ... the craft made: let go")
end

-- ---------------------------------------------------------------------------
print("-- the espresso machine")
-- ---------------------------------------------------------------------------
ZeD.Settings = { appliancesOn = function() return true end }
Events = setmetatable({}, { __index = function() return { Add = function() end } end })
local COFFEE = recipe("bench", false, { "Coffee", 5, uses = true }, { "Mug" })
getScriptManager = function() return { getCraftRecipe = function(_, n) return n == "MakeCoffeeMug" and COFFEE or nil end } end
require = function() end
assert(loadfile(ROOT .. "42/media/lua/client/ZeD/Appliances.lua"))()
local function coffee(machine, ...)
    CRATES = { ... }
    CC.craftContainers = function() return list(INV, unpack(CRATES)) end
    local ok = ZeD.Appliances.makeEspresso(ME, machine)
    return tostring(ok) .. " " .. run() .. " " .. said()
end
local beside, across = object(1, 0), object(6, 0)
world(COFFEE)
thing("Coffee", INV, { uses = 10 }); thing("Mug", INV)
is(ZeD.Appliances.recipeFor(ME, beside, list(INV)) == COFFEE, true, "beside the machine with all of it: Make espresso is offered")
is(coffee(beside), "true 1, 0, 0, 0 ", "  ... and made")
world(COFFEE)
crate = box(1, 0); thing("Coffee", crate, { uses = 10 }); thing("Mug", crate)
is(coffee(across, crate), "true 1, 0, 2, 1 ", "from a crate, the machine across the room: made, the coffee left goes back")
world(COFFEE)
local ground = box(nil, nil, "floor")
local jar = thing("Coffee", ground, { uses = 10 }); thing("Mug", ground)
is(coffee(across, ground) .. tostring(jar.c == INV), "true 1, 0, 2, 0 true", "off the floor: made, and the jar stays on him, not on the floor at the machine")
world(COFFEE)
crate = box(1, 0); thing("Coffee", crate, { uses = 10 }); thing("Mug", crate)
CRATES, CC.craftContainers = { crate }, function() return list(INV, crate) end
ZeD.Appliances.makeEspresso(ME, across); DARK = true
is(run() .. " " .. said(), "0, 0, 2, 2 IGUI_CraftingWindow_Error_TooDark", "  ... too dark there: the coffee and the mug go back")
world(COFFEE)
crate = box(1, 0); thing("Coffee", INV, { uses = 10 }); thing("Mug", INV)
is(coffee(across, crate), "true 1, 0, 0, 0 ", "all of it on him, a crate only stands there: made")
world(COFFEE); NOWAY = true
crate = box(1, 0); thing("Coffee", crate, { uses = 10 }); thing("Mug", crate)
is(coffee(across, crate), "false 0, 0, 2, 2 UI_ZeD_Craft_NoWay", "no way there: all of it goes back, and he says so")
world(COFFEE); LOCKED = BehaviorResult.Failed
crate = box(1, 0); thing("Coffee", crate, { uses = 10 }); thing("Mug", crate)
is(coffee(across, crate), "true 0, 0, 2, 2 UI_ZeD_Craft_NoWay", "a locked door on the way: the same")
world(COFFEE)
thing("Coffee", INV, { uses = 3 }); thing("Mug", INV)
is(coffee(beside), "false 0, 0, 0, 0 UI_ZeD_Espresso_NeedThings", "too little coffee: refused")
world(COFFEE)
thing("Coffee", INV, { uses = 10 }); local mug = thing("Mug", INV)
CRATES, CC.craftContainers = {}, function() return list(INV) end
ZeD.Appliances.makeEspresso(ME, across); INV.items:drop(mug)
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_CraftingWindow_Error_Inputs", "the mug gone on the way: not started, and said")

world(COFFEE)
thing("Coffee", INV, { uses = 10 }); thing("Mug", INV)
CC.craftContainers = function() return list(INV) end
ZeD.Appliances.makeEspresso(ME, across); DARK = true
is(run() .. " " .. said(), "0, 0, 0, 0 IGUI_CraftingWindow_Error_TooDark", "the light goes out on the way: not started, and said")

-- ---------------------------------------------------------------------------
-- the list's answer at a bench across the room: an any-surface recipe is asked from the floor he stands on, or its row
-- is short and Craft gray where Craft would walk him there
-- ---------------------------------------------------------------------------
local f = loadstring(cut(read("CraftingTab.lua"), "local function listLogic(playerObj, bench)") .. " return listLogic")
local listLogic = f and f()
is(type(listLogic), "function", "the list's own logic is there")
if listLogic then
    X, Y = 0.5, 0.5
    local floor = object(0, 0)
    ME.getCurrentSquare = function() return { getFloor = function() return floor end } end
    LOGIC.setIsoObject = LOGIC.setIsoObject or function(l, o) l.obj = o end
    local near, far = { obj = object(2, 0) }, { obj = object(6, 0) }
    is(listLogic(ME, near).obj, near.obj, "a bench in reach: asked from the bench")
    is(listLogic(ME, far).obj, floor, "a bench across the room: asked from where he stands")
    is(listLogic(ME, far):isCharacterInRangeOfWorkbench(), true, "  ... so it is in the game's reach")
    is(listLogic(ME, nil).obj, nil, "no bench: no object, as before")
end

print(string.format("craft_walk_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
