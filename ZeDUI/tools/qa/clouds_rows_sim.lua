-- ZeDUI/tools/qa/clouds_rows_sim.lua  (Dec 7 2026, Build): the thought cloud's shape (ZeD_Bubbles.lua cloudLists), now
-- worked out a row at a time, after QA's second lag measuring found the action bar's render at 21 to 27 ms in single
-- frames while items moved (each new item name gives the cloud a new width, and the old way walked every cell).
--   * every size the game uses, and many it doesn't (w 1..200, h 1..60, the moodle notes' radii too): the same runs, in
--     the same order, as the old cell-by-cell way (kept here as it was)
--   * the work is a few dozen steps a cloud now, not w x h: counted through the shape test
--   * the store of sizes starts again past its cap and still hands back the right shape
-- Run from the repo root:  lua51 ZeDUI/tools/qa/clouds_rows_sim.lua

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
print = function() end

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local SRC = slurp("42/media/lua/client/ZeD/ZeD_Bubbles.lua")

-- the new code, cut from the file: addCell's neighbours are not needed (runs are written whole)
local a = assert(SRC:find("B._clouds = B._clouds or {}", 1, true))
local b = assert(SRC:find("B._cloudLists = cloudLists", a, true))
local CALLS = 0
local chunk = "local B = ...\n" .. SRC:sub(a, b + #"B._cloudLists = cloudLists")
local B = {}
assert(loadstring(chunk))(B)
local newLists = B._cloudLists
ok(type(newLists) == "function", "0: the new cloudLists cut from the file")

-- the old way, as it was before Dec 7 (cell by cell, runs merged by addCell)
local function addCell(list, x, y)
    local n = #list
    if n > 0 and list[n - 2] == y and list[n - 3] + list[n - 1] == x then list[n - 1] = list[n - 1] + 1; return end
    list[n + 1], list[n + 2], list[n + 3], list[n + 4] = x, y, 1, 1
end
local function oldLists(w, h, r)
    local Rr = r or 10.5
    local m = {}
    for Y = 0, h - 1 do
        local row = {}
        for X = 0, w - 1 do
            local cx, cy = X + 0.5, Y + 0.5
            local dx = cx - math.min(math.max(cx, Rr), w - Rr)
            local dy = cy - math.min(math.max(cy, Rr), h - Rr)
            row[X] = dx * dx + dy * dy <= Rr * Rr
        end
        m[Y] = row
    end
    local c = { all = {}, ink = {}, fill = {} }
    for Y = 0, h - 1 do
        local row = m[Y]
        for X = 0, w - 1 do
            if row[X] then
                addCell(c.all, X, Y)
                local edge = X == 0 or X == w - 1 or Y == 0 or Y == h - 1
                    or not (row[X - 1] and row[X + 1] and m[Y - 1][X] and m[Y + 1][X])
                if edge then addCell(c.ink, X, Y) else addCell(c.fill, X, Y) end
            end
        end
    end
    return c
end

local function same(p, q)
    if #p ~= #q then return false end
    for i = 1, #p do if p[i] ~= q[i] then return false end end
    return true
end

-- 1. every size: the same runs in the same order
local radii = { 10.5, 6, 8.5, 12, 3.5 }
local tried, bad, firstBad = 0, 0, nil
for _, r in ipairs(radii) do
    for w = 1, 200, (r == 10.5) and 1 or 3 do
        for h = 1, 60, (r == 10.5) and 1 or 2 do
            B._clouds, B._cloudsN = {}, 0
            local n, o = newLists(w, h, r ~= 10.5 and r or nil), oldLists(w, h, r)
            tried = tried + 1
            if not (same(n.all, o.all) and same(n.ink, o.ink) and same(n.fill, o.fill)) then
                bad = bad + 1
                firstBad = firstBad or (w .. "x" .. h .. " r" .. r)
            end
        end
    end
end
ok(bad == 0, "1: the same runs as the old way at every size (" .. tried .. " sizes; first different: " .. tostring(firstBad) .. ")")
ok(tried > 15000, "1: thousands of sizes tried")

-- the action bar's own: 36 tall, any width from 60 to 200
local okBar = true
for w = 60, 200 do
    B._clouds, B._cloudsN = {}, 0
    local n, o = newLists(w, 36), oldLists(w, 36)
    if not (same(n.ink, o.ink) and same(n.fill, o.fill)) then okBar = false end
end
ok(okBar, "1: the action bar's cloud (36 tall) the same at every width 60 to 200")

-- 2. the work: count the shape tests for a 150 x 36 cloud (the old way made 5400)
local cnt = 0
local chunk2 = chunk:gsub("local function cloudIn%(X, Y, w, h, Rr%)\n", "local function cloudIn(X, Y, w, h, Rr)\n    CNT()\n")
local B2 = {}
CNT = function() cnt = cnt + 1 end
assert(loadstring(chunk2))(B2)
B2._cloudLists(150, 36)
ok(cnt > 0 and cnt < 600, "2: a 150 x 36 cloud takes " .. cnt .. " shape tests (the old way: 5400 cells)")

-- 3. the store: kept, and starts again past its cap with the right shape after
B._clouds, B._cloudsN = {}, 0
local c1 = newLists(120, 36)
ok(newLists(120, 36) == c1, "3: a size seen again is handed back kept")
for w = 1, 300 do newLists(w, 20) end
local c2 = newLists(120, 36)
ok(same(c2.ink, oldLists(120, 36).ink) and B._cloudsN <= 256, "3: past the cap the store starts again, the shape still right")

io.write(string.format("clouds_rows: %d checks passed, %d failed\n", pass, fail))
