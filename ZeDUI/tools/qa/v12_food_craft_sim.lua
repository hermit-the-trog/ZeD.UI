-- ZeDUI/tools/qa/v12_food_craft_sim.lua  (Dec 12 2026, Build; 1.2: Anthro Traits and Legend Craft Evolved under ZeD)
--   VIEW     ItemFactsPanel.addFoodView / foodItem (cut from the real file): the first view that answers wins, a view
--            that fails or answers nil is passed over, none leaves the food itself; NutritionFacts and the hover card
--            read the view
--   ANTHRO   ModSupport/AnthroTraits.lua: the copy of the food with the mod's sums on it, kept about a second, made
--            again when the food changes or for another player; no sums for this food, no copy
--   GUARD    CraftingCore.addStartGuard / usedUp / guardRefuses (cut): only what the craft uses up is handed over, a
--            guard's words are said and the craft refused, a guard that fails refuses nothing; the Craft tab asks
--            before it moves or queues anything, on both its starts
--   LEGEND   ModSupport/LegendCraftEvolvedB42.lua: an upgraded weapon used up refuses with the mod's words
-- Run from the repo root:  lua51 ZeDUI/tools/qa/v12_food_craft_sim.lua
-- It prints FAIL lines and a last line "v12_food_craft_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]v12_food_craft_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = src and string.find(src, from, 1, true)
    if not a then return nil end
    local b = string.find(src, to, a, true)
    if not b then return nil end
    return string.sub(src, a, b + #to - 1) .. "\n"
end
local function has(src, s) return src ~= nil and string.find(src, s, 1, true) ~= nil end
local function modList(ids)
    return function() return { size = function() return #ids end, get = function(_, i) return ids[i + 1] end } end
end
local realPrint = print
local function quiet(f) local n = 0; print = function() n = n + 1 end; local ok, e = pcall(f); print = realPrint; return n, ok, e end

-- ---------------------------------------------------------------------------
realPrint("-- VIEW: what a food gives this player")
local IFP = readFile(Z .. "ItemFactsPanel.lua") or ""
local LC = readFile(Z .. "ZeD_LootCard.lua") or ""
local vsrc = "local M = ...\n" .. (cut(IFP, "M.foodViews = M.foodViews or {}", "\n    return item\nend\n") or "")
local vfn, ve = loadstring(vsrc, "view")
check("VIEW: found and loads", vfn ~= nil, ve)
local M = {}
if vfn then
    vfn(M)
    local FOOD = { n = "food" }
    check("VIEW: no views, the food itself", M.foodItem(FOOD, 0) == FOOD)
    M.addFoodView("bad", function() error("boom") end)
    M.addFoodView("none", function() return nil end)
    local COPY = { n = "copy" }
    M.addFoodView("mod", function(it, pn) if it == FOOD and pn == 2 then return COPY end end)
    check("VIEW: a failing or empty view passed over, the answer wins", M.foodItem(FOOD, 2) == COPY)
    check("VIEW: not answered, the food itself", M.foodItem(FOOD, 0) == FOOD)
    local g = M.gen
    M.addFoodView("mod", function() return nil end)
    check("VIEW: registered again, replaced; cards build again", #M.foodViews == 3 and M.gen == g + 1)
end
local nf = cut(IFP, "function M.NutritionFacts(item, playerNum)", "local hunger") or ""
check("VIEW: the card's nutrition reads the view first", has(nf, "item = M.foodItem(item, playerNum)"))
check("VIEW: the hover card's hunger and thirst read it", has(LC, "FP.foodItem(item, chr:getPlayerNum())")
    and has(LC, 'local h, t = safe(fi, "getHungerChange"), safe(fi, "getThirstChange")'))

-- ---------------------------------------------------------------------------
realPrint("-- ANTHRO: the copy with the mod's sums")
local AT = readFile(Z .. "ModSupport/AnthroTraits.lua") or ""
local views, now = {}, 1000
ZeD = { ItemFactsPanel = { addFoodView = function(id, fn) views[id] = fn end } }
getTimestampMs = function() return now end
local PLAYER, PLAYER2 = { n = "p1" }, { n = "p2" }
getSpecificPlayer = function(pn) return pn == 0 and PLAYER or (pn == 1 and PLAYER2 or nil) end
instanceof = function(o, c) return type(o) == "table" and o.cls == c end
local made = 0
instanceItem = function(ft) made = made + 1; return { cls = "Food", ft = ft, copyFoodFrom = function(self, src) self.hunger = src.hunger end } end
local sumsFor = {}
local ATFU = {
    getAdditionalFoodStats = function(player, food) local s = sumsFor[food]; if s then return { add = s }, nil end; return nil end,
    getFoodStats = function(food) return { add = function(_, extra) return { setToItem = function(_, it) it.hunger = food.hunger + extra.add end } end } end,
}
require = function(name) if name == "AnthroTraitsFoodUtilities" then return ATFU end end
local function food(h) local f = { cls = "Food", hunger = h }
    f.getFullType = function() return "Base.Steak" end
    f.getHungerChange = function() return f.hunger end
    f.isCooked = function() return false end; f.isBurnt = function() return false end; f.isRotten = function() return false end
    return f end
getActivatedMods = modList({ "Nope" })
local af = loadstring(AT, "anthro")
check("ANTHRO: loads", af ~= nil)
if af then
    af()
    check("ANTHRO: off, no view", next(views) == nil)
    getActivatedMods = modList({ "AnthroTraits" })
    af()
    local view = views.AnthroTraits
    check("ANTHRO: on, a view", type(view) == "function")
    if view then
        local STEAK = food(-0.2)
        sumsFor[STEAK] = -0.1
        local c1 = view(STEAK, 0)
        check("ANTHRO: the copy carries the mod's sum", c1 and c1 ~= STEAK and math.abs(c1.hunger - (-0.3)) < 1e-9 and made == 1)
        now = now + 500
        check("ANTHRO: kept within a second", view(STEAK, 0) == c1 and made == 1)
        now = now + 600
        local c2 = view(STEAK, 0)
        check("ANTHRO: made again after a second", c2 ~= c1 and made == 2)
        STEAK.hunger = -0.1
        local c3 = view(STEAK, 0)
        check("ANTHRO: a bite makes it again", c3 ~= c2 and made == 3 and math.abs(c3.hunger - (-0.2)) < 1e-9)
        check("ANTHRO: another player, another copy", view(STEAK, 1) ~= c3 and made == 4)
        local APPLE = food(-0.1)
        check("ANTHRO: no sums for the food, no copy", view(APPLE, 0) == nil and made == 4)
        check("ANTHRO: not a food, nothing", view({ cls = "HandWeapon" }, 0) == nil)
    end
end

-- ---------------------------------------------------------------------------
realPrint("-- GUARD: a mod refuses a craft")
local CCsrc = readFile(Z .. "CraftingCore.lua") or ""
local CT = readFile(Z .. "CraftingTab.lua") or ""
local gsrc = "local CC = ...\n" .. (cut(CCsrc, "CC.startGuards = CC.startGuards or {}", "\n    return false\nend\n") or "")
local gfn, ge = loadstring(gsrc, "guard")
check("GUARD: found and loads", gfn ~= nil, ge)
local CC = {}
if gfn then
    gfn(CC)
    local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end,
        contains = function(_, x) for _, v in ipairs(t) do if v == x then return true end end return false end } end
    local AXE, SAW, PLANK = { n = "axe" }, { n = "saw" }, { n = "plank" }
    local logic = { getRecipeData = function() return { getAllInputItems = function() return jlist({ AXE, SAW, PLANK }) end,
        getAllPutBackInputItems = function() return jlist({ SAW }) end } end }
    local used = CC.usedUp(logic)
    check("GUARD: used up is the inputs less the kept", #used == 2 and used[1] == AXE and used[2] == PLANK)
    local said
    local P = { Say = function(_, w) said = w end }
    check("GUARD: no guards, nothing refused", CC.guardRefuses(P, logic) == false)
    local seen
    CC.addStartGuard("x", function(p, l, u) seen = u; return nil end)
    check("GUARD: a guard that lets it pass", CC.guardRefuses(P, logic) == false and seen and #seen == 2)
    CC.addStartGuard("y", function() error("boom") end)
    local n = quiet(function() check("GUARD: a guard that fails refuses nothing", CC.guardRefuses(P, logic) == false) end)
    check("GUARD: and says so", n == 1)
    CC.addStartGuard("y", function() return "Not my upgrade!" end)
    check("GUARD: a guard's words refuse it", CC.guardRefuses(P, logic) == true and said == "Not my upgrade!")
    check("GUARD: one per id", #CC.startGuards == 2)
end
local sbm = cut(CT, "local function startByMod(", "\nend\n") or ""
local a1, b1 = string.find(sbm, "CC.guardRefuses(playerObj, logic)", 1, true), string.find(sbm, "CC.moveCraftInputs", 1, true)
check("GUARD: the mod's start asks before it moves", a1 ~= nil and b1 ~= nil and a1 < b1)
local sc = cut(CT, "function ZeD.CraftingTab.startCraft(win, state)", "local queued = {}") or ""
local a2, b2 = string.find(sc, "CC.guardRefuses(playerObj, checkLogic)", 1, true), string.find(sc, "back, moved = CC.moveCraftInputs", 1, true)
check("GUARD: ZeD's start asks before it moves", a2 ~= nil and b2 ~= nil and a2 < b2)

-- ---------------------------------------------------------------------------
realPrint("-- LEGEND: an upgraded weapon is kept")
local LCE = readFile(Z .. "ModSupport/LegendCraftEvolvedB42.lua") or ""
local guards = {}
ZeD = { CraftingCore = { addStartGuard = function(id, fn) guards[id] = fn end } }
require = function() end
getText = function(k) return "[" .. k .. "]" end
getActivatedMods = modList({ "LegendCraftEvolvedB42" })
local lf = loadstring(LCE, "legend")
check("LEGEND: loads", lf ~= nil)
if lf then
    lf()
    local g = guards.LegendCraftEvolvedB42
    check("LEGEND: the guard registered", type(g) == "function")
    if g then
        local PLAIN, UP = { up = false }, { up = true }
        LCUtils = nil
        check("LEGEND: the mod's test missing, nothing refused", g({}, {}, { UP }) == nil)
        LCUtils = { checkLCStatus = function(it) if it.bad then error("x") end return it.up end }
        check("LEGEND: plain things pass", g({}, {}, { PLAIN }) == nil)
        check("LEGEND: an upgraded weapon used up refuses", g({}, {}, { PLAIN, UP }) == "[ContextMenu_SaveUpgrade]")
        check("LEGEND: the test failing on one thing refuses nothing", g({}, {}, { { bad = true } }) == nil)
    end
end

realPrint("v12_food_craft_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
