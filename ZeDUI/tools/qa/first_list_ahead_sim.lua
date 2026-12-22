-- ZeDUI/tools/qa/first_list_ahead_sim.lua  (Dec 21 2026, Build; the hitch hunt): the Craft tab's first list and the
-- Build tab's catalog made ahead, with no game running. A tab's first opening made both whole in one frame (41 to
-- 92 ms, 2026-12-21_hitch_hunt.md); now they are made a little a tick before the tab is asked for.
--   ROWS     the real CC.rowsAhead and CC.rowsRun: a list made ahead in slices is the list made whole, the tab's
--            first frame gathers no row, a half-made one is finished there, one made for another bench is dropped,
--            and what changed since it was made shows after the refresh that follows
--   DRIVER   the real tick that asks the tabs: after the wait, in order, as far as the first with work to do; not in
--            safe mode, not without a character; one that throws is not asked again
--   TABS     the real CraftingTab.lua and BuildingTab.lua: the Build catalog made ahead is the catalog made whole,
--            begun ahead it is finished by the tab; a window's Craft list is made before the tab opens and the tab's
--            first frame writes no row; at a bench, and for a window whose tab is open, nothing is made
-- Run from the repo root:  lua51 ZeDUI/tools/qa/first_list_ahead_sim.lua
-- It prints FAIL lines and a last line "first_list_ahead_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]first_list_ahead_sim%.lua$", "")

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
-- the clock: a row or a catalog entry written costs a quarter of a millisecond
local CLOCK, COST = 100000, 0.25
getTimestampMs = function() return math.floor(CLOCK) end
require = function() return nil end
Events = setmetatable({}, { __index = function(t, k)
    local e = { fns = {} }
    e.Add = function(fn) e.fns[#e.fns + 1] = fn end
    e.Remove = noop
    rawset(t, k, e)
    return e
end })
local function fire(name) for _, fn in ipairs(Events[name].fns) do fn() end end
ArrayList = { new = function()
    local t = {}
    return { add = function(_, x) t[#t + 1] = x end, size = function() return #t end, get = function(_, i) return t[i + 1] end }
end }

-- ---------------------------------------------------------------------------
-- the world the tabs read (as ready_after_start_sim.lua's)
-- ---------------------------------------------------------------------------
local function mkRecipe(prefix, i)
    local name = string.format("%s%03d", prefix, (i * 7) % 1000)      -- (not in name order)
    local r = {}
    function r:getName() return name end
    function r:getTranslationName() return name end
    function r:getCategory() return "cat" .. (i % 5) end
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
local THE_PLAYER = player
getSpecificPlayer = function() return THE_PLAYER end
getCell = function() return { getDrag = function() return nil end, setDrag = noop } end
local function mkLogic(all)
    local l = {}
    function l:setContainers() return true end
    function l:setIsoObject() end
    function l:setRecipes() end
    function l:getAllBuildableRecipes() return list(all) end
    function l:setRecipe(r) self.recipe = r end
    function l:canPerformCurrentRecipe() return false end
    function l:isCharacterInRangeOfWorkbench() return true end
    function l:getPossibleCraftCount() return 0 end
    function l:addEventListener() end
    function l:isCraftActionInProgress() return false end
    function l:getCachedRecipeInfo() return { isValid = function() return true end, isCanPerform = function() return false end } end
    return l
end
local BUILD_LOGICS = 0
HandcraftLogic = { new = function() return mkLogic(CRAFT) end }
BuildLogic = { new = function() BUILD_LOGICS = BUILD_LOGICS + 1; return mkLogic(BUILDR) end }
ISTimedActionQueue = { add = noop, getTimedActionQueue = function() return { queue = {}, indexOf = function() return -1 end } end }
ISHandcraftAction = {}
ISBaseTimedAction = { new = function() return {} end }

local SAFE, BENCH = false, nil
ZeD = { tr = function(k) return k end, upper = string.upper, textCase = string.lower,
        Safe = { on = function() return SAFE end },
        Stations = { gen = 1, recipeStation = function() return nil end, current = function() return BENCH end,
                     recipeSet = function() return {} end, validate = noop } }
local ROWS_WRITTEN = 0
local CC
CC = {
    prebakeInputs = function() CLOCK = CLOCK + COST; return {} end,
    prebakeOutputs = function() return {} end, prebakeSkills = function() return {} end,
    resolveCategory = function(r) return r:getCategory() end, getPerkType = function() return nil end,
    getInputName = function() return "?" end,
    craftContainers = function() return ArrayList.new() end,
    countContainers = function() return ArrayList.new() end,
    findHandSurface = function() return nil end, craftSurface = function() return nil end,
    gatherDetail = function() return ArrayList.new() end,
    gameInputCounts = function() return nil end, applyGameCounts = noop,
    closeCraft = function(state) state.selected = nil; state.filterDirty = true end,
    exitAltMode = noop,
    createState = function() return { show = "all", sort = "craftable", search = "", pins = {}, filterDirty = true } end,
    render = noop, logicScan = function() return false end, backgroundIngredientScan = noop,
    trackCraftActions = noop, craftBusy = function() return false end,
}
ZeD.CraftingCore = CC
local cut = dofile(ROOT .. "ZeDUI/tools/qa/cc_cut.lua")
cut(ROOT, CC, { "function CC.due(", "function CC.rowsBegin(", "function CC.refreshRow(", "function CC.perkLevelOf(",
    "function CC.rowsEnd(", "function CC.rowsRun(", "function CC.rowsAhead(", "function CC.aheadAdd(",
    "local function aheadTick(", "if Events and Events.OnGameStart and Events.OnTick then" })
do  -- every row written is counted, and costs its quarter millisecond
    local real = CC.refreshRow
    CC.refreshRow = function(...) ROWS_WRITTEN = ROWS_WRITTEN + 1; CLOCK = CLOCK + COST; return real(...) end
end
local function written(fn) local b = ROWS_WRITTEN; fn(); return ROWS_WRITTEN - b end

-- ---------------------------------------------------------------------------
section("ROWS: a list made ahead is the list made whole")
-- ---------------------------------------------------------------------------
local EVERY = 1000
local SRC, STATUS, HIDDEN = {}, {}, {}
for i = 1, 1000 do SRC[i] = { name = "E" .. i } end
local function row(p, entry, playerObj, a, b)
    if HIDDEN[entry.name] then return nil end
    local rd = CC.refreshRow(p.pool, entry, p.gen, p.prevGen, STATUS[entry.name] or "missing", true, true, 0)
    rd.bench = a
    return rd
end
local function names(data)
    local t = {}
    for i, rd in ipairs(data.recipes) do t[i] = rd.entry.name .. ":" .. tostring(rd.status) .. ":" .. tostring(rd.bench) end
    return table.concat(t, " ")
end
local function whole(a) return names(CC.rowsRun({}, "t", EVERY, nil, SRC, row, player, a, nil)) end
-- frames of the tab at 60 a second; the rows it holds at the end
local function frames(win, prev, ms, a)
    local t0 = CLOCK
    while CLOCK - t0 < ms do
        CLOCK = math.floor(CLOCK) + 16
        prev = CC.rowsRun(win, "t", EVERY, prev, SRC, row, player, a, nil)
    end
    return prev
end
HIDDEN.E7, HIDDEN.E500 = true, true
STATUS.E3 = "locked"
do
    local win = {}
    local ticks, worst, done = 0, 0, false
    while not done and ticks < 5000 do
        CLOCK = math.floor(CLOCK) + 16
        local n = written(function() done = CC.rowsAhead(win, "t", SRC, row, player, nil, nil) end)
        ticks = ticks + 1
        if n > worst then worst = n end
    end
    check("made in slices: many ticks, a few rows a tick", done and ticks > 30 and worst <= 16, ticks .. " ticks, " .. worst .. " rows at most")
    check("  ... each within its 2 ms and the rows it takes to see the clock", worst * COST <= 4, worst * COST .. " ms")
    check("made once: asked again it writes nothing", written(function() done = CC.rowsAhead(win, "t", SRC, row, player, nil, nil) end) == 0 and done)
    CLOCK = CLOCK + 60000                       -- the tab opens a minute on
    local data
    local n = written(function() data = CC.rowsRun(win, "t", EVERY, nil, SRC, row, player, nil, nil) end)
    check("the tab's first frame writes no row", n == 0, n)
    check("  ... and holds the list made whole", names(data) == whole(nil))
    check("  ... 998 rows, a name index, the ahead list taken", #data.recipes == 998 and data.byName and data.byName.E3 ~= nil and win._tRowAhead == nil)
    check("  ... the rows are the window's own from here (its pool)", win._tRowPool ~= nil and win._tRowPool[SRC[1]] == data.recipes[1])
    -- what changed in that minute
    STATUS.E3, STATUS.E9 = nil, "locked"
    HIDDEN.E7, HIDDEN.E8 = nil, true
    local same = data
    CLOCK = math.floor(CLOCK) + 16
    n = written(function() data = CC.rowsRun(win, "t", EVERY, data, SRC, row, player, nil, nil) end)
    check("an old list: the rows are gathered again from the next frame", n > 0 and n < 200, n)
    data = frames(win, data, 3000, nil)
    check("  ... and what changed since it was made shows", names(data) == whole(nil) and data == same)
    data = frames(win, data, 5000, nil)
    check("  ... the refreshes go on as before", names(data) == whole(nil))
end
do  -- a list just made (a short one, made in 100 ms): no second gather until a refresh after it was started
    local win = {}
    local SHORT = {}
    for i = 1, 60 do SHORT[i] = SRC[i] end
    while not CC.rowsAhead(win, "t", SHORT, row, player, nil, nil) do CLOCK = math.floor(CLOCK) + 16 end
    local started = win._tRowAhead.at
    local data
    CLOCK = math.floor(CLOCK) + 16
    local n = written(function() data = CC.rowsRun(win, "t", EVERY, nil, SHORT, row, player, nil, nil) end)
    local quiet, fr = 0, 0
    while getTimestampMs() + 16 < started + EVERY do
        CLOCK = math.floor(CLOCK) + 16
        quiet = quiet + written(function() data = CC.rowsRun(win, "t", EVERY, data, SHORT, row, player, nil, nil) end)
        fr = fr + 1
    end
    check("a list just made is not gathered again before a refresh after its start", n == 0 and quiet == 0 and fr > 30, n .. ", " .. quiet .. ", " .. fr .. " frames")
    CLOCK = started + EVERY + 16
    n = written(function() data = CC.rowsRun(win, "t", EVERY, data, SHORT, row, player, nil, nil) end)
    check("  ... and is then", n > 0, n)
end
do  -- half made when the tab opens
    local win = {}
    for _ = 1, 20 do CLOCK = math.floor(CLOCK) + 16; CC.rowsAhead(win, "t", SRC, row, player, nil, nil) end
    local had = win._tRowAhead.i - 1
    local data
    local n = written(function() data = CC.rowsRun(win, "t", EVERY, nil, SRC, row, player, nil, nil) end)
    check("half made: the tab's first frame finishes it", had > 100 and had < 900 and n > 0 and n <= 1000 - had, had .. " made, " .. n .. " written")
    check("  ... into the list made whole", names(data) == whole(nil))
end
do  -- made for the hand, the tab opens at a bench
    local win = {}
    while not CC.rowsAhead(win, "t", SRC, row, player, nil, nil) do CLOCK = math.floor(CLOCK) + 16 end
    local ahead = win._tRowAhead.data
    local data
    local n = written(function() data = CC.rowsRun(win, "t", EVERY, nil, SRC, row, player, "bench", nil) end)
    check("made for another bench: dropped, the tab makes its own whole", n == 998 and data ~= ahead and win._tRowAhead == nil, n)
    check("  ... the bench's list", names(data) == whole("bench"))
    data = frames(win, data, 3000, "bench")
    check("  ... and stays it", names(data) == whole("bench"))
    -- another character, another source
    local w2 = {}
    while not CC.rowsAhead(w2, "t", SRC, row, player, nil, nil) do CLOCK = math.floor(CLOCK) + 16 end
    n = written(function() data = CC.rowsRun(w2, "t", EVERY, nil, SRC, row, { "another" }, nil, nil) end)
    check("made for another character: dropped", n == 998, n)
    local w3 = {}
    local first = {}
    CC.rowsAhead(w3, "t", SRC, row, player, nil, nil)
    first = w3._tRowAhead
    local other = { SRC[1], SRC[2] }
    CC.rowsAhead(w3, "t", other, row, player, nil, nil)
    check("asked ahead for another source: started over for it", w3._tRowAhead ~= first and w3._tRowAhead.source == other)
end
do  -- a tab with a list is never handed one made ahead
    local win = {}
    local data = CC.rowsRun(win, "t", EVERY, nil, SRC, row, player, nil, nil)
    win._tRowAhead = { source = SRC, playerObj = player, data = { recipes = {} }, out = {}, i = 1, n = 0, at = 0, levels = {}, pool = {}, gen = 99 }
    CLOCK = CLOCK + 5000
    local again = CC.rowsRun(win, "t", EVERY, data, SRC, row, player, nil, nil)
    check("a tab that has its list keeps it", again == data and win._tRowAhead == nil)
end

-- ---------------------------------------------------------------------------
section("DRIVER: the tick that asks the tabs")
-- ---------------------------------------------------------------------------
local WIN = nil
ZeD_WorldWindow = { getWindow = function(pn) return pn == 0 and WIN or nil end }
local asked = {}
local work = { a = 0, b = 0, c = 0 }
local seenWin, seenPlayer
CC.aheadAdd(function(p, w) asked[#asked + 1] = "a"; seenPlayer, seenWin = p, w; if work.a > 0 then work.a = work.a - 1; return false end; return true end)
CC.aheadAdd(function() asked[#asked + 1] = "b"; error("a tab that throws") end)
CC.aheadAdd(function() asked[#asked + 1] = "c"; if work.c > 0 then work.c = work.c - 1; return false end; return true end)
local function tick() asked = {}; CLOCK = math.floor(CLOCK) + 16; fire("OnTick"); return table.concat(asked) end
check("before the game starts nothing ticks", #Events.OnTick.fns == 0)
fire("OnGameStart")
fire("OnGameStart")
check("the game's start adds one tick", #Events.OnTick.fns == 1, #Events.OnTick.fns)
check("nothing is asked in the first 3 s", tick() == "" )
CLOCK = CLOCK + 2900
check("  ... nor just short of them", tick() == "")
CLOCK = CLOCK + 200
work.a = 2
check("then the first with work is asked, and no further", tick() == "a" and tick() == "a")
check("  ... with the character and no window while it is shut", seenPlayer == player and seenWin == nil)
check("its work done, the next are asked; one that throws", tick() == "abc")
check("  ... is not asked again", tick() == "ac" and tick() == "ac")
work.c = 1
check("a later one's work", tick() == "ac" and tick() == "ac")
WIN = { "the window" }
tick()
check("the open World window is handed over", seenWin == WIN)
WIN = nil
SAFE = true
check("safe mode: none asked", tick() == "")
SAFE = false
THE_PLAYER = nil
check("no character: none asked", tick() == "")
THE_PLAYER = player
check("and asked again after", tick() == "ac")

-- ---------------------------------------------------------------------------
section("TABS: the real Craft and Build tabs")
-- ---------------------------------------------------------------------------
local function loadTabs()
    local okC, errC = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/CraftingTab.lua")
    local okB, errB = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/BuildingTab.lua")
    check("CraftingTab.lua and BuildingTab.lua load on the stubs", okC and okB, tostring(errC) .. " " .. tostring(errB))
    return ZeD.CraftingTab, ZeD.BuildingTab
end
local function catalog(data)
    local t = {}
    for i, e in ipairs(data.flatRecipes or {}) do t[i] = e.name .. "/" .. tostring(e.category) end
    local c = {}
    for i, e in ipairs(data.categories or {}) do c[i] = e.id .. "=" .. e.count end
    return table.concat(t, " ") .. " | " .. table.concat(c, " ")
end
local function rowsOf(data)
    local t = {}
    for i, rd in ipairs(data.recipes or {}) do t[i] = rd.entry.name .. ":" .. tostring(rd.status) end
    return table.concat(t, " ")
end
-- the tabs made whole, as before: no ahead list to add to
local add = CC.aheadAdd
CC.aheadAdd = nil
local WholeCraft, WholeBuild = loadTabs()
CC.aheadAdd = add
local wantBuild = catalog(WholeBuild.gatherData(player, { _playerObj = player }))
check("(the catalog made whole: 190 build recipes)", string.find(wantBuild, "all=190", 1, true) ~= nil)

-- Build: the catalog made ahead, no window open
do
    local Craft, Build = loadTabs()
    fire("OnGameStart")                        -- (the Craft catalog, as in the game; the driver is running)
    WIN = nil
    local ticks, worstMs = 0, 0
    local logics = BUILD_LOGICS
    repeat
        CLOCK = math.floor(CLOCK) + 16
        local c0 = CLOCK
        fire("OnTick")
        worstMs = math.max(worstMs, CLOCK - c0)
        ticks = ticks + 1
    until CLOCK - c0 == 0 or ticks > 500
    check("Build: the catalog is made over many ticks, about 2 ms of each", ticks > 10 and worstMs <= 3, ticks .. " ticks, " .. worstMs .. " ms at most")
    check("  ... the game asked for its build recipes once", BUILD_LOGICS == logics + 1, BUILD_LOGICS - logics)
    local c0 = CLOCK
    local data = Build.gatherData(player, { _playerObj = player })
    check("  ... the tab's first list reads it: no entry written then", CLOCK - c0 <= 190 * COST and catalog(data) == wantBuild)
    check("  ... and it is the catalog made whole", catalog(data) == wantBuild)

    -- Craft: a window opens; its list is made before the tab is asked for
    local wantCraft
    do
        local w = { _playerObj = player }
        wantCraft = rowsOf(WholeCraft.gatherData(player, w))
        check("(the Craft list made whole: 400 rows)", #w._craftCache.recipes == 400)
    end
    WIN = { _playerObj = player }
    local t2, worst = 0, 0
    repeat
        CLOCK = math.floor(CLOCK) + 16
        local n = written(function() fire("OnTick") end)
        worst = math.max(worst, n)
        t2 = t2 + 1
    until n == 0 or t2 > 500
    check("Craft: a window's list is made over many ticks, a few rows of each", t2 > 10 and worst <= 16, t2 .. " ticks, " .. worst .. " rows at most")
    check("  ... and waits for the tab", WIN._craftRowAhead ~= nil and WIN._craftCache == nil)
    check("  ... nothing more is written while it waits", written(function() for _ = 1, 50 do CLOCK = CLOCK + 16; fire("OnTick") end end) == 0)
    local n = written(function() Craft.render(nil, WIN, 0, 0, 100, 100) end)
    check("  ... the tab's first frame writes no row", n == 0, n)
    check("  ... and holds the list made whole", rowsOf(WIN._craftCache) == wantCraft)
    n = written(function() for _ = 1, 50 do CLOCK = CLOCK + 16; fire("OnTick") end end)
    check("  ... with the tab's list there, nothing is made ahead", n == 0 and WIN._craftRowAhead == nil, n)
    local win0 = { _playerObj = player }
    n = written(function() WholeCraft.render(nil, win0, 0, 0, 100, 100) end)
    check("(without it the first frame writes all 400)", n == 400, n)

    -- at a bench when the window opens: left to the tab
    BENCH = { kind = "bench", key = "bench@1" }
    WIN = { _playerObj = player }
    n = written(function() for _ = 1, 50 do CLOCK = CLOCK + 16; fire("OnTick") end end)
    check("a window opened at a bench: no list made ahead", n == 0 and WIN._craftRowAhead == nil and WIN._craftAheadOff == true, n)
    BENCH = nil
    n = written(function() for _ = 1, 50 do CLOCK = CLOCK + 16; fire("OnTick") end end)
    check("  ... nor after walking away (the tab makes its own)", n == 0, n)
    WIN = nil
end

-- Build: begun ahead, the tab opens before it is made
do
    local _, Build = loadTabs()
    WIN = nil
    local c0 = CLOCK
    CLOCK = math.floor(CLOCK) + 16
    fire("OnTick"); fire("OnTick")
    local begun = CLOCK - math.floor(c0) - 16
    local c1 = CLOCK
    local data = Build.gatherData(player, { _playerObj = player })
    -- (the entries not yet written, then the 190 rows)
    local want = (190 * COST - begun) + 190 * COST
    check("Build: begun ahead, the tab's first list finishes the catalog", begun > 0 and math.abs((CLOCK - c1) - want) < 1, begun .. " ms ahead, " .. (CLOCK - c1) .. " ms then for " .. want)
    check("  ... into the catalog made whole", catalog(data) == wantBuild)
    local c2 = CLOCK
    for _ = 1, 20 do fire("OnTick") end
    check("  ... and the ticks have no more to do", CLOCK == c2)
end

print(string.format("first_list_ahead_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
