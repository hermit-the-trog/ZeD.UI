-- ZeD-UI/42/media/lua/client/ZeD/NearbyLoot.lua
-- ============================================================================
-- NEARBY LOOT AS ONE LIST (the director, Dec 8 2026: "come up with a way to do our own proximity inventory ... as a
-- setting built into our mod, and you can choose between columned containers or proximity inventory"). Client.
--
-- ZeD setup, Windows: "Nearby loot", Columns (the default: today's World window, a column per container picked) or
-- One list. With One list:
--   * a round box tops the World window's container strip (row 1, where the Floor was; the Floor moves down into the
--     list of containers). It is picked on its own: the window opens on it, and it comes back to it when the
--     container the player picked goes out of reach. A turn never leaves it.
--   * it shows everything in reach as one list, grouped and sorted as any list; the Category column reads From and
--     says where each thing is (a stack from two places: "2 places").
--   * taking from it (a drag, double-click, pad X, the card's Grab, Take all) walks to each place in turn, nearest
--     first, the game's own walk and transfer for each (CT.grabItems), one place after the other (ZeD_NearbyNext).
--   * a drop onto it goes into the container the player faces, else the first one in reach, else the floor.
--   * columns are off (the setting is one or the other); pressing a container's box still shows it alone.
-- Lite leaves it off: the game has no such list ("If vanilla does it, so does Lite").
--
-- THE STAND-IN. The list code reads one container (getItems, its weight, its type). The round box's entry holds a
-- stand-in that answers those from the real containers in reach: N.proxy. Things are never put into it (AddItem
-- would take them out of their own container): it keeps a Lua list of them, and every move goes by each thing's own
-- container (item:getContainer()). The entry sits at win._containers[0]: ipairs and # never see index 0, so the
-- 64 places in the World window that walk the containers (and the mods' support files) never meet it; only the
-- lookups by the shown index find it.
-- ============================================================================
require "TimedActions/ISBaseTimedAction"
ZeD = ZeD or {}
ZeD.NearbyLoot = ZeD.NearbyLoot or {}
local N = ZeD.NearbyLoot

N.IDX = 0   -- the round box's index in win._containers (see above)

--- True while ZeD setup's Nearby loot is One list (its second item), and not in Lite.
function N.on()
    local S = ZeD.Settings
    if S and S.lite and S.lite() then return false end
    local o = S and S.nearbyLootOption
    if not o then return false end
    local ok, v = pcall(o.getValue, o)   -- (no closure: asked several times a frame, c14-S5, Dec 22 2026)
    return ok and v == 2
end

-- ----------------------------------------------------------------------------
-- THE STAND-IN CONTAINER
-- ----------------------------------------------------------------------------
-- the stand-in's item list: what the list code asks of a container's getItems() (size, get from 0)
local View = {}
View.__index = View
function View:size() return #self.l end
function View:get(i) return self.l[i + 1] end
function View:isEmpty() return #self.l == 0 end
function View:contains(item) return self.set[item] == true end

local P = {}
N._P = P
local NOTHING = function() return nil end
local _warned = {}
-- (a method the stand-in does not have answers nil, said once in the console for QA: a crash in the list would be
-- worse than a missing answer)
P.__index = function(t, k)
    local f = rawget(P, k)
    if f ~= nil then return f end
    if type(k) ~= "string" or k:sub(1, 1) == "_" then return nil end   -- (its own fields: nil until set)
    if type(k) == "string" and not _warned[k] then
        _warned[k] = true
        print("[ZeD] Nearby loot: the one list's stand-in has no " .. k .. "(); it answers nil")
    end
    return NOTHING
end

function N.isProxy(inv) return type(inv) == "table" and getmetatable(inv) == P end

function P:getItems() return self._view end
function P:getCapacityWeight() return self._w end
function P:getContentsWeight() return self._w end
function P:getMaxWeight() return self._cap end
function P:getEffectiveCapacity() return self._cap end
function P:getType() return "zednearby" end
function P:isEmpty() return #self._view.l == 0 end
function P:contains(item) return self._view.set[item] == true end
function P:containsRecursive(item) return self._view.set[item] == true end
function P:isExplored() return true end
function P:setExplored() end
function P:isItemAllowed() return false end
function P:hasRoomFor() return false end
function P:isInCharacterInventory() return false end
function P:getCountType() return 0 end
-- (it is no object's, no bag's, no car's: the questions that would find one answer nil without a console line)
function P:getParent() return nil end
function P:getContainingItem() return nil end
function P:getVehiclePart() return nil end
function P:getOutermostContainer() return nil end
function P:getSourceGrid() return nil end
function P:getCharacter() return nil end
--- Nothing wanted anywhere in reach (the band's Take all greys on it).
function P:isEmptyOrUnwanted(playerObj)
    for _, inv in ipairs(self._srcs) do
        local ok, none = pcall(function() return inv:isEmptyOrUnwanted(playerObj) end)
        if ok and not none then return false end
    end
    return true
end

-- the square of a container's entry (the World window's list keeps it), else its object's, else its car's
local function squareOf(e)
    if e.sq then return e.sq end
    local ok, sq = pcall(function()
        local inv = e.inventory
        local vp = inv.getVehiclePart and inv:getVehiclePart()
        if vp then return vp:getVehicle():getSquare() end
        local par = inv:getParent()
        return par and par.getSquare and par:getSquare() or nil
    end)
    return ok and sq or nil
end

--- The window's stand-in, filled from its container list: every container in reach that is not locked, nearest
--- first (the Floor at distance 0: nothing to walk to). Kept on the window, the same table every time, so the
--- list's model cache (keyed by the container) keeps working. Called after each read of the containers.
-- the unlocked places in reach, nearest first (the floor at 0)
local function byDistance(a, b) if a.d ~= b.d then return a.d < b.d end return a.i < b.i end
local function ordered(win)
    local po = win._playerObj
    local px, py = po and po:getX() or 0, po and po:getY() or 0
    local ents = {}
    for _, e in ipairs(win._containers or {}) do
        if e.inventory and not e.locked then
            local d = 0
            if not e.isFloor then
                local sq = squareOf(e)
                d = sq and ((sq:getX() + 0.5 - px) ^ 2 + (sq:getY() + 0.5 - py) ^ 2) or 99
            end
            ents[#ents + 1] = { e = e, d = d, i = #ents }
        end
    end
    -- (the merge sort: the containers come nearly in order, and the game's quicksort, which pivots on the first, takes
    -- such a list item by item, 200 places about 20,000 compares in one frame, once a second. Dec 22 2026)
    local sort = ZeD.ModOrder and ZeD.ModOrder.sort or table.sort
    sort(ents, byDistance)
    return ents
end

function N.refresh(win)
    local p = win._zedNearby
    if not p then
        p = setmetatable({ _view = setmetatable({ l = {}, set = {} }, View), _srcs = {}, _name = {}, _w = 0, _cap = 0, _sum = -1, _at = 0 }, P)
        win._zedNearby = p
    end
    local po = win._playerObj
    local ents = ordered(win)
    local l, set, srcs, name = {}, {}, {}, {}
    local w, cap = 0, 0
    for _, r in ipairs(ents) do
        local inv = r.e.inventory
        srcs[#srcs + 1] = inv
        name[inv] = r.e.name
        local items = inv:getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            if it and not set[it] then set[it] = true; l[#l + 1] = it end
        end
        local okW, cw = pcall(function() return inv:getCapacityWeight() end)
        w = w + (okW and cw or 0)
        if not r.e.isFloor then
            local okC, cc = pcall(function() return inv:getEffectiveCapacity(po) end)
            cap = cap + (okC and cc or 0)
        end
    end
    local inSet = {}   -- (the places as a set, for tick's check: a place's name may be nil)
    for _, inv in ipairs(srcs) do inSet[inv] = true end
    p._view.l, p._view.set, p._srcs, p._name, p._w, p._cap, p._in = l, set, srcs, name, w, cap, inSet
    return p
end

--- Each frame the one list draws: its things refilled when a place in reach gained or lost one (the sizes' sum, read
--- each frame, about one call per place) or a place came into reach or left it. A thing moved between two places in
--- reach stays in the list (its From cell reads where it is now). Things taken leave the list at once.
--- (punch 305, QA's hellscape Dec 8 2026: the list was refilled once a second as well, about 3,000 things through
--- 200 places, and its worst frames doubled, 162 ms against 87. Now the beat only puts the places in nearest-first
--- order again for the next take, as the player walks; the things are refilled only when something changed.)
N.BEAT_MS = 1000
local function sameSources(win, p)
    local n = 0
    for _, e in ipairs(win._containers or {}) do
        if e.inventory and not e.locked then
            if not (p._in and p._in[e.inventory]) then return false end
            n = n + 1
        end
    end
    return n == #p._srcs
end
local function sizeSum(p)
    local sum = 0
    for _, inv in ipairs(p._srcs) do
        sum = sum + inv:getItems():size()   -- (as N.refresh reads it: no pcall, no closure per place per frame, c14-S5)
    end
    return sum
end
function N.tick(win)
    local p = win and win._zedNearby
    if not p then return end
    local sum = sizeSum(p)
    local now = getTimestampMs()
    if sum ~= p._sum or not p._at or not sameSources(win, p) then
        N.refresh(win)
        -- (the sum over the places just taken: a place that came into reach counts from now, not a refill late)
        p._sum, p._at = sizeSum(p), now
    elseif now - p._at > N.BEAT_MS or now < p._at then
        local srcs = {}
        for _, r in ipairs(ordered(win)) do srcs[#srcs + 1] = r.e.inventory end
        p._srcs, p._at = srcs, now
    end
end

--- The round box's entry: what the strip, the heading and the title read from win._containers[0].
function N.entry(win)
    -- (punch 305 round 3, QA Dec 9 2026: this ran on every read of the containers, about twice a second, and refilled
    -- every time; the list's model is keyed on the things' table, so each read was a full rebuild of the one list, a
    -- 100 to 200 ms frame in the hellscape. Now a read refills only when tick sees a change: a place gained or lost
    -- a thing, or a place came into reach or left it.)
    local p = win._zedNearby
    if p then N.tick(win)
    else
        p = N.refresh(win)
        p._sum, p._at = sizeSum(p), getTimestampMs()
    end
    local e = win._zedNearbyEntry or { isNearby = true }
    win._zedNearbyEntry = e
    e.inventory = p
    local n = #p._srcs
    e.name = ZeD.tr(n == 1 and "UI_ZeD_Nearby_HeadOne" or "UI_ZeD_Nearby_HeadMany", n)
    -- (the heading's shorter name, where "Nearby: 192 places" would be cut short on a small screen: QA, punch list 305)
    e.short = n > 1 and ZeD.tr("UI_ZeD_Nearby_Places", n) or nil
    e.texture = N.texture()
    return e
end

--- The round box has no picture file: the strip draws its rings (N.drawRings).
function N.texture() return nil end

--- The round box's rings in a cell (x, y, w, h) of a panel, in color c: a dot in two rings, the "all around you"
--- the director saw in the mockup. Square dots one screen pixel per scale step (the tabs' own pixel, ZeD.TabPx.k),
--- so the rings are as crisp as the pixel pictures beside them at any scale.
-- where a ring pair's dots sit from the middle, kept per size (s) and dot (k): 244 sines and cosines a frame while the
-- strip draws (c14-S2, Dec 22 2026). A few sizes a session, one a text size.
local _rings = {}
local function ringDots(s, k)
    local byK = _rings[s]
    if not byK then byK = {}; _rings[s] = byK end
    local d = byK[k]
    if d then return d end
    d = {}
    for i = 1, 2 do
        local r = (i == 1) and s / 2 or s / 3.4
        -- (a circle of square dots, close enough to touch: the game draws no circle of its own)
        local steps = math.max(12, math.ceil(2 * math.pi * r / k))
        for j = 0, steps - 1 do
            local ang = j / steps * math.pi * 2
            d[#d + 1] = math.cos(ang) * r
            d[#d + 1] = math.sin(ang) * r
        end
    end
    byK[k] = d
    return d
end
function N.drawRings(panel, x, y, w, h, c)
    local T = ZeD.T
    local k = (ZeD.TabPx and ZeD.TabPx.k and ZeD.TabPx.k()) or 1
    local s = math.min(w, h) - T.px(12)
    if s < 8 * k then s = math.min(w, h) - 2 * k end
    local cx, cy = x + math.floor(w / 2), y + math.floor(h / 2)
    local dots = ringDots(s, k)
    for i = 1, #dots, 2 do
        panel:drawRect(math.floor(cx + dots[i] - k / 2), math.floor(cy + dots[i + 1] - k / 2), k, k, 1, c.r, c.g, c.b)
    end
    local d = math.max(2 * k, math.floor(s / 7))
    panel:drawRect(cx - math.floor(d / 2), cy - math.floor(d / 2), d, d, 1, c.r, c.g, c.b)
end

-- ----------------------------------------------------------------------------
-- WHERE EACH THING IS (the From column)
-- ----------------------------------------------------------------------------
--- The From words for a row: the place the thing is in, or for a stack from several places "2 places".
function N.fromLabel(p, item, stack)
    if not N.isProxy(p) then return nil end
    local items = stack and stack.items
    if items and #items > 1 then
        local seen, n, first = {}, 0, nil
        for _, it in ipairs(items) do
            local c = it:getContainer()
            if c and not seen[c] then seen[c] = true; n = n + 1; first = first or c end
        end
        if n > 1 then return ZeD.tr("UI_ZeD_Nearby_Places", n) end
        return p._name[first] or ""
    end
    local c = item and item:getContainer()
    return c and p._name[c] or ""
end

-- ----------------------------------------------------------------------------
-- TAKING FROM SEVERAL PLACES
-- ----------------------------------------------------------------------------
-- ZeD_NearbyNext: queued after one place's moves, it runs the next place's when the queue reaches it, so each walk is
-- worked out from where the player stands then (a walk worked out up front would start from where he stood before
-- the first). Client only, no complete(), as ZeD_CookWait.
ZeD_NearbyNext = ZeD_NearbyNext or ISBaseTimedAction:derive("ZeD_NearbyNext")
function ZeD_NearbyNext:new(character, fn)
    local o = ISBaseTimedAction.new(self, character)
    o.fn = fn
    o.maxTime = -1   -- (no set length: update() ends it at once)
    o.useProgressBar = false
    o.stopOnWalk, o.stopOnRun = false, false
    return o
end
function ZeD_NearbyNext:isValid() return true end
function ZeD_NearbyNext:isValidStart() return true end
function ZeD_NearbyNext:start() end
function ZeD_NearbyNext:stop() ISBaseTimedAction.stop(self) end
function ZeD_NearbyNext:perform() ISBaseTimedAction.perform(self) end
function ZeD_NearbyNext:update()
    local fn = self.fn
    self.fn = nil
    if fn then
        local ok, err = pcall(fn)
        if not ok then print("[ZeD] Nearby loot: the next place's take failed: " .. tostring(err)) end
    end
    self:forceComplete()
end

--- The things grouped by the container each is in, in the stand-in's order (nearest first); things gone since
--- the row was built are left out. Each group: { inv = container, items = { ... } }.
function N.groups(items, p)
    local by, out = {}, {}
    for _, it in ipairs(items or {}) do
        local c = it and it:getContainer()
        if c then
            local g = by[c]
            if not g then g = { inv = c, items = {} }; by[c] = g; out[#out + 1] = g end
            g.items[#g.items + 1] = it
        end
    end
    if p and p._srcs then
        local rank = {}
        for i, inv in ipairs(p._srcs) do rank[inv] = i end
        table.sort(out, function(a, b) return (rank[a.inv] or 999) < (rank[b.inv] or 999) end)
    end
    return out
end

--- True when the things are in more than one container.
function N.spread(items)
    local first = nil
    for _, it in ipairs(items or {}) do
        local c = it and it:getContainer()
        if c then
            if first == nil then first = c elseif c ~= first then return true end
        end
    end
    return false
end

-- the stand-in of player pn's World window (nil: none)
local function proxyOf(playerObj)
    local w = playerObj and ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerObj:getPlayerNum())
    return w and w._zedNearby or nil
end

--- Takes things that may lie in several places into dest: each place in turn, nearest first, by the band's grab
--- (CT.grabItems: the walk there, a heavy thing alone into the hands, the game's transfers). The first place's moves
--- are queued now, each next one when the queue reaches it. True when something was queued.
function N.take(playerObj, items, dest)
    local CT = ZeD.ContainerControls
    if not (playerObj and CT and items and #items > 0) then return false end
    local groups = N.groups(items, proxyOf(playerObj))
    if #groups == 0 then return false end
    local function step(i)
        local g = groups[i]
        if not g then return end
        -- (things gone from it since: taken by someone else, moved by the player)
        local live = {}
        for _, it in ipairs(g.items) do if it:getContainer() == g.inv then live[#live + 1] = it end end
        if #live > 0 then CT.grabItems(playerObj, live, dest) end
        if groups[i + 1] then ISTimedActionQueue.add(ZeD_NearbyNext:new(playerObj, function() step(i + 1) end)) end
    end
    step(1)
    return true
end

--- Take all from the one list: everything wanted in every place (not the unwanted; a heavy thing is left, as Take
--- all leaves it beside other things), each place in turn.
function N.takeAll(playerObj, p, dest)
    if not (playerObj and N.isProxy(p)) then return false end
    local items = {}
    for _, inv in ipairs(p._srcs) do
        local it = inv:getItems()
        for i = 0, it:size() - 1 do
            local item = it:get(i)
            if item and not item:isHidden() and not item:isUnwanted(playerObj)
               and not (isForceDropHeavyItem and isForceDropHeavyItem(item)) then
                items[#items + 1] = item
            end
        end
    end
    if #items == 0 then return false end
    local ok = N.take(playerObj, items, dest or playerObj:getInventory())
    if ok and ZeD.SmartAttach then ZeD.SmartAttach.after(playerObj, items) end
    return ok
end

--- Where a drop onto the one list goes: the container the player faces, else the first one in reach that is not
--- locked, else the floor (the World window's own pick, _pickShown, as a list that shows one container).
function N.dropDest(playerObj)
    local w = playerObj and ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerObj:getPlayerNum())
    local list = w and w._containers
    if not list or #list == 0 then return nil end
    local i = ZeD_WorldWindow._pickShown(w, playerObj, true)
    if not i then
        for k, c in ipairs(list) do if not c.isFloor and not c.locked then i = k; break end end
    end
    i = i or #list
    return list[i] and list[i].inventory or nil
end
