-- ZeDUI/tools/qa/bbg_pack_sim.lua  (1.2, Dec 11 2026): a carried BBG pack stays zipped in ZeD's windows
-- (ModSupport/TacticalUtilityPack.lua through ContainerGates.lua), no game running. A stand-in for the mod's
-- BBGOpenSwap.lockedBagFor.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/bbg_pack_sim.lua
local ROOT = "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function ok(c, name, d)
    checks = checks + 1
    if not c then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and (" (" .. tostring(d) .. ")") or "") .. "\n") end
end
local realPrint, PRINTED = print, {}
print = function(...) PRINTED[#PRINTED + 1] = tostring((...)) end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local function item(hidden) return { isHidden = function() return hidden == true end } end
local function container(items, locked) return { locked = locked, getItems = function() return jlist(items) end } end
local function fresh(active, withMod)
    PRINTED = {}
    require = function() end
    getActivatedMods = function() return jlist(active) end
    getText = function(k) return k == "IGUI_BBG_SetDown" and "Set the bag down to unzip it" or k end
    Events = { OnPreUIDraw = { Add = function() end } }
    ZeD = {}
    BBGOpenSwap = nil
    if withMod then BBGOpenSwap = { lockedBagFor = function(c) if c.boom then error("boom") end return c.locked and {} or nil end } end
    assert(loadfile(ROOT .. "ContainerGates.lua"))()
    assert(loadfile(ROOT .. "ModSupport/TacticalUtilityPack.lua"))()
    return ZeD.ContainerGates
end

local pack = container({ item(), item(), item() }, true)
local bag = container({ item(), item() }, false)

local G = fresh({ "ZeD_UI" })
ok(G.count(pack) == 3 and G.get(pack) == nil, "no mod: the pack lists as any bag")

G = fresh({ "ZeD_UI", "TacticalUtilityPack" }, true)
ok(G.count(pack) == 0, "a carried pack lists nothing", G.count(pack))
ok(G.emptyText(pack) == "Set the bag down to unzip it", "its line is the mod's", G.emptyText(pack))
ok(G.refuses(pack) == true, "nothing goes in")
local g = G.get(pack)
ok(g and g.noMoves == true, "no moves on its band")
ok(G.count(bag) == 2 and G.get(bag) == nil and not G.refuses(bag), "another bag: as before")
pack.locked = false
ok(G.count(pack) == 3 and not G.refuses(pack), "set down (the mod says unlocked): as before")

-- the mod's error: no gate, said once
local broken = container({ item() }, true); broken.boom = true
ok(G.get(broken) == nil and G.get(broken) == nil, "an error: no gate")
local said = 0
for _, l in ipairs(PRINTED) do if l:find("ContainerGates: TacticalUtilityPack failed", 1, true) then said = said + 1 end end
ok(said == 1, "said once", said)

print = realPrint
print(string.format("bbg_pack_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
