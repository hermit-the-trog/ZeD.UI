-- ZeDUI/tools/qa/ready_after_start_sim.lua  (QA, Dec 10 2026): Show: Ready after Craft or Build is pressed, with no game
-- running. The real CraftingTab.lua and BuildingTab.lua render, frame by frame, on the real rows, scans and filter of
-- CraftingCore.lua; only the drawing is left out.
--   PRESS   pressing Craft or Build takes no other ready recipe out of the list, then or later
--   DROPPED a list dropped all the same (a station let go) fills again by itself
--   USED    what the craft used up leaves the list, and what a new item makes possible joins it, as the items change
--           (the fake HandcraftLogic is the game's: its rebuild clears a map it does not read, so it repeats an
--           answer it gave until it is handed the recipe again; BuildLogic forgets them)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/ready_after_start_sim.lua
-- It prints FAIL lines and a last line "ready_after_start_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]ready_after_start_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function list(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end }
end
local CLOCK = 100000
getTimestampMs = function() return CLOCK end
require = function() return nil end
Events = setmetatable({}, { __index = function(t, k)
    local e = { fns = {} }
    e.Add = function(fn) e.fns[#e.fns + 1] = fn end
    e.Remove = noop
    rawset(t, k, e)
    return e
end })
ArrayList = { new = function()
    local t = {}
    return { add = function(_, x) t[#t + 1] = x end, size = function() return #t end, get = function(_, i) return t[i + 1] end }
end }

-- ---------------------------------------------------------------------------
-- THE WORLD: each recipe takes one item of its own ("Base.<recipe>"); it can be made while that item is there
-- ---------------------------------------------------------------------------
local HAVE = {}
local CONT = {
    getItems = function()
        local t = {}
        for ft, n in pairs(HAVE) do for _ = 1, n do t[#t + 1] = { getFullType = function() return ft end } end end
        return list(t)
    end,
    getContentsWeight = function() local w = 0; for _, n in pairs(HAVE) do w = w + n end; return w end,
}
local function mkRecipe(prefix, i)
    local name = string.format("%s%03d", prefix, i)
    local r = {}
    function r:getName() return name end
    function r:getTranslationName() return name end
    function r:getCategory() return "cat" end
    function r:getRequiredSkillCount() return 0 end
    function r:isAllowBatchCraft() return false end
    function r:needToBeLearn() return false end
    function r:getIconTexture() return nil end
    function r:getTimedActionScript() return nil end
    function r:isCanWalk() return true end
    function r:getTime() return 10 end
    function r:getToolRight() return nil end
    function r:getToolLeft() return nil end
    function r:getToolBoth() return nil end
    return r
end
local CRAFT, BUILDR = {}, {}
for i = 1, 400 do CRAFT[i] = mkRecipe("R", i) end
for i = 1, 190 do BUILDR[i] = mkRecipe("B", i) end
ScriptManager = { instance = { getAllCraftRecipes = function() return list(CRAFT) end } }
CharacterTrait = {}
PerkFactory = { PerkList = list({}) }
local SQ = { getX = function() return 1 end, getY = function() return 1 end, getZ = function() return 0 end }
local player = {
    getPlayerNum = function() return 0 end, getCurrentSquare = function() return SQ end,
    getKnownRecipes = function() return list({}) end, getPerkLevel = function() return 0 end,
    getModData = function() return {} end, isRecipeKnown = function() return true end,
    isBuildCheat = function() return false end, hasTrait = function() return false end,
    isWearingAwkwardGloves = function() return false end,
    getInventory = function() return { getFirstTypeRecurse = function() return nil end } end,
}
getSpecificPlayer = function() return player end
local drag = nil
getCell = function() return { getDrag = function() return drag end, setDrag = function(_, d) drag = d end } end
ISBuildIsoEntity = { new = function(_, _, _, _, _, logic) return { buildPanelLogic = logic } end }

-- The game's two logics. keeps: HandcraftLogic, whose answers stay until the same recipe is handed to it again.
local function mkLogic(keeps, all)
    local cache, full, dirty = {}, {}, false
    local l = {}
    local function answer(r) return (HAVE["Base." .. r:getName()] or 0) > 0 end
    local function rebuild()
        if not dirty then return end
        dirty = false
        if not keeps then cache = {} end
        for _, r in ipairs(full) do cache[r] = answer(r) end
    end
    function l:setContainers() dirty = true; return true end
    function l:setIsoObject() end
    function l:setRecipes(rl)
        full = {}
        for i = 0, rl:size() - 1 do full[#full + 1] = rl:get(i) end
        dirty = true
    end
    function l:getAllBuildableRecipes() return list(all) end
    function l:setRecipe(r) self.recipe = r end
    function l:canPerformCurrentRecipe() return answer(self.recipe) end
    function l:isCharacterInRangeOfWorkbench() return true end
    function l:getPossibleCraftCount() return 1 end
    function l:getSelectedBuildObject() return {} end
    function l:getWallCoveringParams() return nil end
    function l:addEventListener() end
    function l:isCraftActionInProgress() return false end
    function l:getCachedRecipeInfo(r)
        rebuild()
        if cache[r] == nil then cache[r] = answer(r) end
        local a = cache[r]
        return { isValid = function() return true end, isCanPerform = function() return a end }
    end
    return l
end
HandcraftLogic = { new = function() return mkLogic(true, CRAFT) end }
BuildLogic = { new = function() return mkLogic(false, BUILDR) end }
local queue = { queue = {} }
function queue:indexOf(a) for i, v in ipairs(self.queue) do if v == a then return i end end return -1 end
ISTimedActionQueue = { add = function(a) queue.queue[#queue.queue + 1] = a end, getTimedActionQueue = function() return queue end }
ISHandcraftAction = {}
ISBaseTimedAction = { new = function() return {} end }

ZeD = { tr = function(k) return k end, upper = string.upper, textCase = string.lower }
local CC
CC = {
    prebakeInputs = function(r)
        local ft = "Base." .. r:getName()
        return { { name = ft, validTypes = { [ft] = true }, amount = 1 } }
    end,
    prebakeOutputs = function() return {} end, prebakeSkills = function() return {} end,
    resolveCategory = function() return "cat" end, getPerkType = function() return nil end,
    getInputName = function() return "?" end,
    craftContainers = function() local l = ArrayList.new(); l:add(CONT); return l end,
    countContainers = function() return CC.craftContainers() end,
    findHandSurface = function() return nil end, craftSurface = function() return nil end,
    moveCraftInputs = function() return {}, {} end, returnCraftInputs = noop, prepCraftAction = noop,
    fetchAndWalk = function() return {} end,
    incrementCraftCount = noop, getCraftCount = function() return 0 end,
    gatherDetail = function(_, _, win, prefix) win["_" .. prefix .. "Containers"] = win["_" .. prefix .. "Containers"] or CC.craftContainers(); return win["_" .. prefix .. "Containers"] end,
    gameInputCounts = function() return nil end, applyGameCounts = noop,
    closeCraft = function(state) state.selected = nil; state.filterDirty = true end,
    createState = function() return { show = "ready", sort = "craftable", search = "", pins = {}, filterDirty = true } end,
    -- (the frame's end, without the drawing: the list filtered again where it is marked so)
    render = function(_, win, _, _, _, _, state, config, data)
        if state.filterDirty then CC.refilter(data, state, config, win) end
    end,
}
ZeD.CraftingCore = CC
local cut = dofile(ROOT .. "ZeDUI/tools/qa/cc_cut.lua")
cut(ROOT, CC, { "function CC.due(", "function CC.buildTypeCache(", "function CC.countWithTypes(", "function CC.slotNeed(", "function CC.quickCraftCheck(",
    "function CC.backgroundIngredientScan(", "function CC.rowsBegin(", "function CC.refreshRow(", "function CC.perkLevelOf(",
    "function CC.rowsEnd(", "function CC.rowsRun(", "function CC.showMode(", "function CC.filterAndSort(", "function CC.stableSort(", "function CC.refilter(",
    "local function logicSig(", "local function sameContainers(", "function CC.logicScan(",
    "function CC.trackCraftActions(", "function CC.craftBusy(" })
local okC, errC = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/CraftingTab.lua")
check("CraftingTab.lua loads on the stubs", okC, errC)
local okB, errB = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/BuildingTab.lua")
check("BuildingTab.lua loads on the stubs", okB, errB)

local TABS = {
    { name = "Craft", p = "R", cache = "_craftCache", st = "_craftState", tab = ZeD.CraftingTab, start = "startCraft" },
    { name = "Build", p = "B", cache = "_buildCache", st = "_buildState", tab = ZeD.BuildingTab, start = "startBuild" },
}
local function nm(t, i) return string.format("%s%03d", t.p, i) end
local function shown(win, t)
    local s = {}
    for _, rd in ipairs(win[t.st].filteredCache or {}) do s[rd.entry.name] = true end
    return s
end
local function missing(win, t, names)
    local s, out = shown(win, t), {}
    for _, n in ipairs(names) do if not s[n] then out[#out + 1] = n end end
    return table.concat(out, " ")
end
-- ms of frames at 60 a second; each(win) is asked on every frame, and the longest run of ms it answered "" for is kept
local function run(win, t, ms, bad)
    local worst, since = 0, nil
    local t0 = CLOCK
    while CLOCK - t0 < ms do
        CLOCK = CLOCK + 16
        t.tab.render(nil, win, 0, 0, 100, 100)
        if bad then
            if bad() ~= "" then since = since or CLOCK; worst = math.max(worst, CLOCK - since + 16) else since = nil end
        end
    end
    return worst
end

for _, t in ipairs(TABS) do
    section(t.name)
    local READY = { nm(t, 2), nm(t, 60), nm(t, 121), nm(t, 180) }
    local OTHERS = { READY[1], READY[3], READY[4] }
    -- pressed at different points of the scans' clocks
    local lost, gone = "", 0
    for k = 0, 11 do
        HAVE = {}
        for _, n in ipairs(READY) do HAVE["Base." .. n] = 2 end
        drag, queue.queue = nil, {}
        CLOCK = CLOCK + 20000
        local win = { _playerObj = player }
        t.tab.render(nil, win, 0, 0, 100, 100)
        win[t.st].show = "ready"; win[t.st].filterDirty = true
        run(win, t, 5000 + k * 110)
        check("before the press all four are listed", missing(win, t, READY) == "", missing(win, t, READY))
        win[t.st].selected = READY[2]
        run(win, t, 200)
        t.tab[t.start](win, win[t.st])
        gone = math.max(gone, run(win, t, 4000, function() return missing(win, t, OTHERS) end))
        -- the craft cancelled
        drag, queue.queue = nil, {}
        run(win, t, 4000)
        if missing(win, t, READY) ~= "" then lost = lost .. " [" .. missing(win, t, READY) .. "]" end
    end
    check(t.name .. " PRESS the other ready recipes are still listed 8 s on", lost == "", lost)
    check(t.name .. " PRESS none of them leaves the list at all", gone == 0, gone .. " ms")

    local slow, still = 0, ""
    for k = 0, 11 do
        HAVE = {}
        for _, n in ipairs(READY) do HAVE["Base." .. n] = 2 end
        CLOCK = CLOCK + 20000
        local win = { _playerObj = player }
        t.tab.render(nil, win, 0, 0, 100, 100)
        win[t.st].show = "ready"; win[t.st].filterDirty = true
        run(win, t, 5000 + k * 110)
        win[t.cache] = nil; win[t.st].filterDirty = true
        slow = math.max(slow, run(win, t, 8000, function() return missing(win, t, READY) end))
        if missing(win, t, READY) ~= "" then still = still .. " [" .. missing(win, t, READY) .. "]" end
    end
    check(t.name .. " DROPPED a dropped list fills again by itself", still == "" and slow < 2500, slow .. " ms" .. still)

    HAVE = {}
    for _, n in ipairs(READY) do HAVE["Base." .. n] = 1 end
    CLOCK = CLOCK + 20000
    local win = { _playerObj = player }
    t.tab.render(nil, win, 0, 0, 100, 100)
    win[t.st].show = "ready"; win[t.st].filterDirty = true
    run(win, t, 5000)
    win[t.st].selected = READY[2]
    t.tab[t.start](win, win[t.st])
    run(win, t, 1500)
    HAVE["Base." .. READY[2]] = nil                 -- the craft is done and its item is used up
    drag, queue.queue = nil, {}
    CC.closeCraft(win[t.st])
    run(win, t, 3000)
    check(t.name .. " USED a recipe whose item is used up leaves the list", not shown(win, t)[READY[2]])
    check(t.name .. " USED the rest stay", missing(win, t, OTHERS) == "", missing(win, t, OTHERS))
    HAVE["Base." .. nm(t, 90)] = 3                  -- something new in reach
    run(win, t, 3000)
    check(t.name .. " USED what a new item makes possible joins it", shown(win, t)[nm(t, 90)] == true)
end

print("ready_after_start_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
