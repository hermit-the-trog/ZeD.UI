-- ZeDUI/tools/qa/gallery_scene_kit.lua  (Dec 10 2026, QA; tag skt): the moving gallery pictures of the tabs
-- (tab_scenes_20261210: 32 scenes). Loaded by gallery_scenes_keep.txt; the scenes are then driven by hand with
-- gallery_clicks_lib.ps1. ONLY on the throwaway copy Saves/Sandbox/ZeD-Shots-Clicks.
--   SC.go(x, y, z, dir)      Jon to a place, then a slow full 360 in every room and spot round it (SC.busy while it runs)
--   SC.put(x, y, z, {types}, ox, oy, oz)  things laid on a square (on a table: oz is found from its surface)
--   SC.win("char"|"world", x, y)          that window alone, its top left corner at x, y
--   SC.clear(x, y, z, r)     loose things and zombies near taken away
--   SC.wear({types})         Jon's clothes
SC = SC or {}
local function out(s) print("ZEDQA skt " .. tostring(s)) end
local DIRS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }

-- what the shoot holds: seen by the game (no see-through Jon), real needs of carrying, no test ghost
if not SC.holdOn then
    SC.holdOn = true
    SC.plain = true
    local function f()
        local q = getPlayer()
        if q and SC.plain then q:setGhostMode(false); q:setInvisible(false) end
    end
    Events.OnPreUIDraw.Add(f); Events.OnTick.Add(f)
end

function SC.seen(x, y, r)
    local cell = getCell()
    for z = 0, 2 do for xx = x - r, x + r do for yy = y - r, y + r do
        local q = cell:getGridSquare(xx, yy, z)
        if q then q:setIsSeen(0, true) end
    end end end
end

function SC.look(hx, hy, hz, dir, r)
    r = r or 26
    local cell = getCell()
    local spots, seenKey = {}, {}
    local function add(x, y, z)
        x, y = math.floor(x), math.floor(y)
        local k = x .. "," .. y .. "," .. z
        if seenKey[k] then return end
        local sq = cell:getGridSquare(x, y, z)
        if not sq or (z > 0 and not sq:getFloor()) or sq:isSolid() or sq:isSolidTrans() then return end
        seenKey[k] = true
        spots[#spots + 1] = { x = x + 0.5, y = y + 0.5, z = z }
    end
    local rooms, order = {}, {}
    for x = hx - r, hx + r do for y = hy - r, hy + r do for z = 0, 2 do
        local sq = cell:getGridSquare(x, y, z)
        local rm = sq and sq:getRoom()
        if rm and sq:isFree(false) then
            local k = tostring(rm)
            if not rooms[k] then rooms[k] = {}; order[#order + 1] = k end
            local l = rooms[k]; l[#l + 1] = { x = x, y = y, z = z }
        end
    end end end
    for _, k in ipairs(order) do local l = rooms[k]; local m = l[math.floor(#l / 2) + 1]; add(m.x, m.y, m.z) end
    for dx = -20, 20, 10 do for dy = -20, 20, 10 do add(hx + dx, hy + dy, 0) end end
    for dx = -16, 16, 8 do for dy = -16, 16, 8 do add(hx + dx, hy + dy, 1) end end
    spots[#spots + 1] = { x = hx + 0.5, y = hy + 0.5, z = hz, slow = true }
    out("look " .. hx .. "," .. hy .. ": " .. #order .. " rooms, " .. #spots .. " spots")
    SC.busy = true
    local k, st = 0, 0
    local tick
    tick = function()
        local pl = getPlayer()
        local s = spots[k]
        local per = (s and s.slow) and 14 or 7
        if not s or st >= per * 8 * ((s and s.slow) and 2 or 1) then
            k = k + 1; st = 0; s = spots[k]
            if not s then
                Events.OnTick.Remove(tick)
                pl:setDir(IsoDirections[dir or "SE"]); SC.busy = false
                out("look done"); return
            end
            pl:setX(s.x); pl:setY(s.y); pl:setZ(s.z); pl:setLastX(s.x); pl:setLastY(s.y); pl:setLastZ(s.z)
            SC.seen(math.floor(s.x), math.floor(s.y), 12)
            return
        end
        if st % per == 0 then pl:setDir(IsoDirections[DIRS[(math.floor(st / per) % 8) + 1]]) end
        st = st + 1
    end
    Events.OnTick.Add(tick)
end

-- to a place: stand there, give the ground two seconds to load, then look round
function SC.go(x, y, z, dir, r)
    SC.busy = true
    local p = getPlayer()
    pcall(function() ISTimedActionQueue.clear(p) end)
    pcall(function() if p:isSitOnGround() then p:setSitOnGround(false) end end)
    local function put() local q = getPlayer(); q:setX(x + 0.5); q:setY(y + 0.5); q:setZ(z); q:setLastX(x + 0.5); q:setLastY(y + 0.5); q:setLastZ(z) end
    put()
    local t = 0
    local f
    f = function()
        t = t + 1
        if t < 60 then put() end
        local sq = getCell():getGridSquare(x, y, z)
        if t < 150 or (not sq and t < 900) then return end
        Events.OnTick.Remove(f)
        out("there: square " .. tostring(sq ~= nil) .. " room " .. tostring(sq and sq:getRoom() and sq:getRoom():getName()))
        SC.look(x, y, z, dir, r)
    end
    Events.OnTick.Add(f)
end

-- Jon put back on his spot, facing a way
function SC.stand(x, y, z, dir)
    local q = getPlayer()
    q:setX(x); q:setY(y); q:setZ(z); q:setLastX(x); q:setLastY(y); q:setLastZ(z)
    if dir then q:setDir(IsoDirections[dir]) end
end

-- what is on a square, for choosing a spot: object sprites, its room, whether it is free
function SC.map(x0, y0, x1, y1, z)
    for y = y0, y1 do
        for x = x0, x1 do
            local sq = getCell():getGridSquare(x, y, z)
            if sq then
                local l = {}
                local o = sq:getObjects()
                for i = 0, o:size() - 1 do
                    local q = o:get(i)
                    local s = q:getSprite() and q:getSprite():getName()
                    if s and not s:find("floors", 1, true) and not s:find("blends", 1, true) and not s:find("newgrass", 1, true) and not s:find("d_generic", 1, true) and not s:find("d_plants", 1, true) then l[#l + 1] = s .. (q:getContainer() and ("[" .. q:getContainer():getType() .. "]") or "") end
                end
                if #l > 0 then out("sq " .. x .. "," .. y .. (sq:isFree(false) and " free " or " ") .. tostring(sq:getRoom() and sq:getRoom():getName()) .. ": " .. table.concat(l, " ")) end
            end
        end
    end
end

function SC.surface(sq)
    local h = 0
    local o = sq:getObjects()
    for i = 0, o:size() - 1 do
        local q = o:get(i)
        pcall(function()
            local s = q.getSurfaceOffset and q:getSurfaceOffset() or 0; if s > h then h = s end
        end)
    end
    return h / 96
end

function SC.put(x, y, z, list, ox, oy, oz)
    local sq = getCell():getGridSquare(x, y, z)
    if not sq then out("no square " .. x .. "," .. y); return end
    local n = #list
    for i, ft in ipairs(list) do
        local dx = ox or 0.5
        local dy = oy or 0.5
        if type(ft) == "table" then dx, dy = ft[2], ft[3] end
        local it = sq:AddWorldInventoryItem(type(ft) == "table" and ft[1] or ft, dx, dy, oz or SC.surface(sq))
        if not it then out("could not make " .. tostring(type(ft) == "table" and ft[1] or ft)) end
    end
    out("put " .. n .. " on " .. x .. "," .. y .. " at " .. tostring(oz or SC.surface(sq)))
end

function SC.clear(x, y, z, r)
    local n, m = 0, 0
    for xx = x - r, x + r do for yy = y - r, y + r do
        local sq = getCell():getGridSquare(xx, yy, z)
        if sq then
            local w = sq:getWorldObjects()
            for i = w:size() - 1, 0, -1 do local o = w:get(i); sq:transmitRemoveItemFromSquare(o); o:removeFromWorld(); o:removeFromSquare(); n = n + 1 end
        end
    end end
    local l = getCell():getZombieList()
    local gone = {}
    for i = 0, l:size() - 1 do local q = l:get(i); if math.abs(q:getX() - x) < 60 and math.abs(q:getY() - y) < 60 and not q:getModData().galStaged then gone[#gone + 1] = q end end
    for _, q in ipairs(gone) do q:removeFromWorld(); q:removeFromSquare(); m = m + 1 end
    out("cleared " .. n .. " loose things, " .. m .. " zombies")
end

-- one window alone at a place on the screen ("char", "world" or "none")
function SC.win(which, x, y)
    if ZeD.Halves then ZeD.Halves.COLLAPSE_MS = 600000 end
    local cw, ww = ZeD_CharacterWindow.getWindow(), ZeD_WorldWindow.getWindow()
    for k, w in pairs({ char = cw, world = ww }) do
        if w then
            local on = (k == which)
            if w:isVisible() ~= on then w:setVisible(on) end
            if on then
                if w.windowShaded then w:setWindowShaded(false) end
                w:setX(x); w:setY(y)
                out(k .. " " .. w:getX() .. "," .. w:getY() .. " " .. w:getWidth() .. "x" .. w:getHeight() .. " mode " .. tostring(w._drawerMode))
            end
        end
    end
end

function SC.wear(list)
    local p = getPlayer()
    for _, ft in ipairs(list) do
        local it = p:getInventory():AddItem(ft)
        if it and it.getBodyLocation then p:setWornItem(it:getBodyLocation(), it) end
    end
end

function SC.hour(h) getGameTime():setTimeOfDay(h) end
function SC.zoom(z)
    local c = getCore()
    local n = 0
    local f
    f = function()
        n = n + 1
        if n % 20 ~= 0 then return end
        local now = c:getZoom(0)
        if math.abs(now - z) < 0.06 or n > 400 then Events.OnTick.Remove(f); out("zoom " .. now); return end
        c:doZoomScroll(0, (now > z) and -1 or 1)
    end
    Events.OnTick.Add(f)
end
print("ZEDQA skt ready")
local function done() Events.OnTick.Remove(done); print("ZEDQA skt DONE") end
Events.OnTick.Add(done)

