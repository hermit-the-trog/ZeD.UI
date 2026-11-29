-- ZeDMem: the in-game half of heap_probe.py (QA memory tests, Nov 29 2026).
--
-- ZeDMem.mark(name, after)  prints "[ZEDMEM] name" for heap_probe.py's watch, then calls after() once the
--                           probe has measured (it writes the name to Zomboid/Lua/zedmem_ack.txt). Paused or not.
-- ZeDMem.census(top)        what ZeD's own Lua tables hold: every table reachable from a global whose name starts
--                           with ZeD (and ISWorldMap / MapUtils fields ZeD adds are left out), counted by the
--                           second-level path it hangs from (ZeD.MapsTab, ZeD_WorldWindow._windows ...): tables,
--                           entries, string bytes and Java objects (userdata). Prints the top lines as
--                           "[ZEDMEM-CENSUS] path tables entries strKB java".
--
-- Java objects a Lua table holds stay alive as long as the table does, so a path with many "java" is where ZeD
-- may keep textures, map APIs or items the game would otherwise free.

ZeDMem = ZeDMem or {}

local function readAck()
    local r = getFileReader("zedmem_ack.txt", false)
    if not r then return nil end
    local line = r:readLine()
    r:close()
    return line
end

function ZeDMem.mark(name, after)
    print("[ZEDMEM] " .. tostring(name))
    local ev = Events.OnTickEvenPaused or Events.OnTick
    local waited = 0
    local function tick()
        waited = waited + 1
        if readAck() == name or waited > 60 * 120 then   -- (two minutes at most: the probe may not be running)
            ev.Remove(tick)
            if waited > 60 * 120 then print("[ZEDMEM] no answer for " .. tostring(name)) end
            if after then after() end
        end
    end
    ev.Add(tick)
end

local function walk(t, seen, acc, depth)
    if seen[t] then return end
    seen[t] = true
    acc.tables = acc.tables + 1
    if depth > 40 then return end
    for k, v in pairs(t) do
        acc.entries = acc.entries + 1
        local tk, tv = type(k), type(v)
        if tk == "string" then acc.str = acc.str + #k end
        if tv == "string" then acc.str = acc.str + #v
        elseif tv == "table" then walk(v, seen, acc, depth + 1)
        elseif tv == "userdata" then acc.java = acc.java + 1 end
        if tk == "table" then walk(k, seen, acc, depth + 1)
        elseif tk == "userdata" then acc.java = acc.java + 1 end
    end
    local mt = getmetatable(t)
    if type(mt) == "table" then walk(mt, seen, acc, depth + 1) end
end

function ZeDMem.census(top)
    top = top or 30
    local seen, rows = {}, {}
    -- the game's own tables are seen first, so a ZeD table that points back at them doesn't count them
    for _, g in ipairs({ "ISUIElement", "ISPanel", "ISCollapsableWindow", "ISBaseObject", "ISWorldMap", "MapUtils" }) do
        if type(_G[g]) == "table" then seen[_G[g]] = true end
    end
    local roots = {}
    for name, v in pairs(_G) do
        if type(name) == "string" and type(v) == "table" and string.sub(name, 1, 3) == "ZeD" and name ~= "ZeDMem" then
            roots[#roots + 1] = name
        end
    end
    table.sort(roots)
    for _, name in ipairs(roots) do
        local root = _G[name]
        if not seen[root] then
            seen[root] = true
            local own = { path = name .. " (itself)", tables = 1, entries = 0, str = 0, java = 0 }
            for k, v in pairs(root) do
                own.entries = own.entries + 1
                if type(v) == "table" and not seen[v] then
                    local acc = { path = name .. "." .. tostring(k), tables = 0, entries = 0, str = 0, java = 0 }
                    walk(v, seen, acc, 1)
                    rows[#rows + 1] = acc
                elseif type(v) == "userdata" then own.java = own.java + 1
                elseif type(v) == "string" then own.str = own.str + #v end
            end
            rows[#rows + 1] = own
        end
    end
    table.sort(rows, function(a, b) return a.entries > b.entries end)
    local T = { tables = 0, entries = 0, str = 0, java = 0 }
    for _, r in ipairs(rows) do
        T.tables, T.entries, T.str, T.java = T.tables + r.tables, T.entries + r.entries, T.str + r.str, T.java + r.java
    end
    print(string.format("[ZEDMEM-CENSUS] ALL %d %d %d %d", T.tables, T.entries, math.floor(T.str / 1024), T.java))
    for i = 1, math.min(top, #rows) do
        local r = rows[i]
        print(string.format("[ZEDMEM-CENSUS] %s %d %d %d %d", r.path, r.tables, r.entries, math.floor(r.str / 1024), r.java))
    end
    return rows
end
