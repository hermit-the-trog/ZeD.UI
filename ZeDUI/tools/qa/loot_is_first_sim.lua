-- ZeDUI/tools/qa/loot_is_first_sim.lua  (1.2, Dec 12 2026, Build): Loot Is First's order in ZeD's lists
-- (ModSupport/aLootIsFirst.lua, InventoryRenderer.lua's setRank), no game running. The sort is the file's own text.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/loot_is_first_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]loot_is_first_sim%.lua$", "")
local DIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, d)
    checks = checks + 1
    if not ok then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local PRINTED = 0
print = function() PRINTED = PRINTED + 1 end
function require() end
local ACTIVE = {}
function getActivatedMods() return { size = function() return #ACTIVE end, get = function(_, i) return ACTIVE[i + 1] end } end
local f = assert(io.open(DIR .. "InventoryRenderer.lua", "rb")); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local a = assert(src:find("local function keyedNameTie", 1, true))
local b = assert(src:find("local function buildItemModel", a, true))
ZeD = { InventoryRenderer = {}, ItemMeter = { sortKey = function(it) return it.cond end } }
local sortItems = assert(loadstring("local fixedCat = function(it) return it.cat end\n" .. src:sub(a, b - 1) .. "\nreturn sortItems"))()
local function item(nm, o)
    o = o or {}
    return { nm = nm, cat = o.cat or "Junk", cond = o.cond or 1, getName = function() return nm end, getUnequippedWeight = function() return o.wt or 1 end,
        IsInventoryContainer = function() return o.bag or false end, isFavorite = function() return o.fav or false end,
        getAttachedSlot = function() return o.belt and 2 or -1 end }
end
local function order(col, asc)
    local l = { item("Axe", { belt = true, cat = "Tool" }), item("Bat", { fav = true, cat = "Tool" }), item("Cooler", { bag = true }), item("Duffel", { bag = true, fav = true }),
        item("Zippo"), item("Egg", { cat = "Food" }), item("Fork", { wt = 5 }) }
    sortItems(l, col, asc)
    local n = {}
    for i, it in ipairs(l) do n[i] = it.nm:sub(1, 1) end
    return table.concat(n)
end
local function load() assert(loadfile(DIR .. "ModSupport/aLootIsFirst.lua"))() end
load()
check("mod off: A to Z", order("name", true) == "ABCDEFZ", order("name", true))
ACTIVE = { "\\aLootIsFirst" }
LootIsFirstSorter = { options = { extendedSorting = true } }
load()
check("by name: loot, bags, favorite bags, favorites, the belt", order("name", true) == "EFZCDBA", order("name", true))
check("Z to A: the same groups", order("name", false) == "ZFECDBA", order("name", false))
check("by category: the same groups, the categories within", order("cat", true) == "EFZCDBA", order("cat", true))
check("by weight: ZeD's own order", order("wt", true) == "ABCDEZF", order("wt", true))
check("by condition: ZeD's own order", order("cond", true) == "ABCDEFZ")
LootIsFirstSorter.options.extendedSorting = false
check("its extended sorting off: only the belt goes last", order("name", true) == "BCDEFZA", order("name", true))
LootIsFirstSorter = nil
check("its files not there: the same", order("name", true) == "BCDEFZA")
ZeD.InventoryRenderer.setRank("x", function() error("broken") end)
PRINTED = 0
check("a broken one: ZeD's own order", order("name", true) == "ABCDEFZ" and order("name", true) == "ABCDEFZ")
check("and said once", PRINTED == 1, PRINTED)
io.write("loot_is_first_sim: " .. checks .. " checks, " .. failed .. " failed\n")
os.exit(failed == 0 and 0 or 1)
