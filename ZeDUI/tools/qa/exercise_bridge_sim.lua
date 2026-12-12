-- ZeDUI/tools/qa/exercise_bridge_sim.lua  (1.2, Dec 10 2026): other mods' exercises in ZeD's Health tab, checked
-- without the game running. The REAL HealthTab.lua and ZeD_Exercises.lua on Lua 5.1 stubs, with a small copy of the
-- game's fitness window (ISFitnessUI) and stand-in mods written here:
--   LIST    a mod's exercises follow the game's seven; one the mod keeps off the game's list (done at a machine)
--           is not offered; a removed game exercise goes; a window with no list, or one that fails, leaves them all
--   START   Start presses the game's window's OK: the mod's own gear rule runs (bags kept on), one action is queued
--   REFUSE  the mod's gear rule says no: nothing starts
--   BREAK   a mod's error in it: said once, and ZeD's own start runs, once
--   TAKEN   a mod's own window class (no list, no OK): its gear rule, then ZeD queues the exercise
--   NEED    equipment an exercise names in the game's list is still asked for
--   TIRED   the game's own tiredness threshold (a mod may raise it)
--   SEAT    player 2's exercise is player 2's
--   WINDOW  a mod that adds controls to the game's window: the pop-up's last row opens that window; none without one
-- What it can't show: the animation, and the real mods (see FEATURE_MAP for QA).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/exercise_bridge_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]exercise_bridge_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

-- the game, as stubs
require = function() end
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(f) rawset(t, "_" .. k, f) end, Remove = function() end }
    rawset(t, k, e)
    return e
end })
getText = function(k) return k end
ZeD = { T = { px = function(n) return n end, sp = {} }, Atoms = {}, logOnce = function() end }
ZeD.tr = function(k) return k end
instanceof = function(o, c) return o and o.cls == c end
getTimestampMs = function() return 1000 end
MoodleType = { ENDURANCE = "E", HEAVY_LOAD = "H", PAIN = "P" }
local printed = {}
local realPrint = print
print = function(s) printed[#printed + 1] = tostring(s); if tostring(s):find("^FAIL") then realPrint(s) end end

local CALLS = {}
local function saw(kind)
    local n = 0
    for _, c in ipairs(CALLS) do if c[1] == kind then n = n + 1 end end
    return n
end
ISWorldObjectContextMenu = { equip = function(p, cur, item) CALLS[#CALLS + 1] = { "equip", item } end }
ISInventoryPaneContextMenu = { unequipItem = function(item) if item then CALLS[#CALLS + 1] = { "unequip", item.name } end end }
ISUnequipAction = { new = function(_, p, item) return { off = item } end }
local QUEUES = {}
ISTimedActionQueue = {
    add = function(a) CALLS[#CALLS + 1] = { "bagoff" } end,
    addGetUpAndThen = function(p, a)
        CALLS[#CALLS + 1] = { "start", a.ex, a.mins, p.num }
        QUEUES[p] = { { Type = "ISFitnessAction" } }
    end,
    getTimedActionQueue = function(p) return { queue = QUEUES[p] or {} } end,
}
ISFitnessAction = { new = function(_, p, ex, mins) return { ex = ex, mins = mins } end }

-- the game's seven, and its window (cut down to what matters here)
local function gameList()
    local t = {}
    for _, id in ipairs({ "squats", "pushups", "situp", "burpees", "barbellcurl", "dumbbellpress", "bicepscurl" }) do
        t[id] = { type = id, name = id }
    end
    t.barbellcurl.item, t.barbellcurl.prop = "Base.BarBell", "twohands"
    FitnessExercises = { exercisesType = t }
    return t
end
local function gameWindow()
    local C = { enduranceLevelThreshold = 2 }
    function C:updateExercises()
        self.exercises:clear()
        for id, d in pairs(FitnessExercises.exercisesType) do self:addExerciseToList(id, d) end
    end
    function C:addExerciseToList(id, d) self.exercises:addOption(d.name, id, nil, true) end
    function C:equipItems()
        self.itemsToReequip.primary = self.player:getPrimaryHandItem()
        ISInventoryPaneContextMenu.unequipItem(self.player:getPrimaryHandItem(), self.player:getPlayerNum())
        for i = 0, self.player:getWornItems():size() - 1 do
            ISTimedActionQueue.add(ISUnequipAction:new(self.player, self.player:getWornItems():get(i):getItem(), 50))
        end
        return true
    end
    function C:onClick(button)
        if button.internal == "OK" then
            if not self:equipItems() then return end
            local a = ISFitnessAction:new(self.player, self.selectedExe, tonumber(self.exeTime:getInternalText()), self.exeData)
            a.fitnessUI = self
            ISTimedActionQueue.addGetUpAndThen(self.player, a)
        end
    end
    return C
end
local function player(num)
    local hand = { name = "Bat" }
    local bag = { name = "Bag", cls = "InventoryContainer" }
    local p = { num = num, has = {}, tired = 0 }
    function p:getPrimaryHandItem() return hand end
    function p:getSecondaryHandItem() return nil end
    function p:setSecondaryHandItem() end
    function p:isItemInBothHands() return false end
    function p:getPlayerNum() return num end
    function p:getWornItems() return { size = function() return 1 end, get = function() return { getItem = function() return bag end } end } end
    function p:getInventory() return { contains = function(_, i) return p.has[i] == true end } end
    function p:getFitness() return { init = function() end, setCurrentExercise = function() end } end
    function p:getMoodles() return { getMoodleLevel = function(_, t) return t == "E" and p.tired or 0 end } end
    function p:getVariableBoolean() return false end
    function p:isSittingOnFurniture() return false end
    function p:getVehicle() return nil end
    function p:isClimbing() return false end
    return p
end
local P0, P1 = player(0), player(1)
getSpecificPlayer = function(n) return n == 0 and P0 or (n == 1 and P1 or nil) end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "ZeD_Refresh.lua")
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "ZeD_Exercises.lua")
local X = ZeD.Exercises
gameList()
ISFitnessUI = gameWindow()
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(Z .. "HealthTab.lua")
local H = ZeD.HealthTab
local function ids() return table.concat(H.refreshExercises(), ",") end
local SEVEN = "squats,pushups,situp,burpees,barbellcurl,dumbbellpress,bicepscurl"

-- LIST
check("LIST the game alone: its seven", ids() == SEVEN, ids())
local t = gameList()
t.plank = { type = "plank", name = "Plank" }
t.bench = { type = "bench", name = "Bench" }
check("LIST a mod's two follow, by name", ids() == SEVEN .. ",bench,plank", ids())
local gameUpdate = ISFitnessUI.updateExercises
ISFitnessUI.updateExercises = function(self)      -- a mod whose bench starts at the bench
    self.exercises:clear()
    for id, d in pairs(FitnessExercises.exercisesType) do
        if id ~= "bench" then self:addExerciseToList(id, d) end
    end
end
check("LIST one kept off the game's list is not offered", ids() == SEVEN .. ",plank", ids())
check("LIST the pick of one not offered falls to the first", H.selectedExercise({ _healthExerciseSel = "bench" }) == "squats")
check("LIST a pick on the list stays", H.selectedExercise({ _healthExerciseSel = "plank" }) == "plank")
t.burpees = nil
check("LIST a game exercise a mod takes away goes", not ids():find("burpees", 1, true), ids())
t = gameList()
t.plank = { type = "plank", name = "Plank" }
t.station = { type = "station", name = "Station", ttfStationOnly = true }
ISFitnessUI.updateExercises = function(self) local x = self.noSuchWidget.y end
check("LIST a window that fails: all of them", ids() == SEVEN .. ",plank", ids())
ids()
local n = 0
for _, s in ipairs(printed) do if s:find("Exercises: the list", 1, true) then n = n + 1 end end
check("LIST the failure is said once", n == 1, n)
ISFitnessUI.updateExercises = function(self) self.exercises:clear() end
check("LIST an empty answer is no answer", ids() == SEVEN .. ",plank", ids())
ISFitnessUI.updateExercises = nil
check("LIST a window with no list: all of them", ids() == SEVEN .. ",plank", ids())
ISFitnessUI = nil
check("LIST no window at all: all of them", ids() == SEVEN .. ",plank", ids())

-- START
ISFitnessUI = gameWindow()
H._startExercise(P0, "plank", 30)
check("START the game's own window: one start, its minutes", saw("start") == 1 and CALLS[#CALLS][2] == "plank" and CALLS[#CALLS][3] == 30, saw("start"))
check("START the hand and the bag come off", saw("unequip") == 1 and saw("bagoff") == 1)
check("START ZeD still notes the gear to put back", H._reequip[0] and #H._reequip[0].list == 2)
CALLS, QUEUES = {}, {}
ISFitnessUI.equipItems = function(self) return true end      -- a mod that keeps the gear on
H._startExercise(P0, "squats", 10)
check("START a mod keeps the gear on: it stays on", saw("start") == 1 and saw("unequip") == 0 and saw("bagoff") == 0)

-- REFUSE
CALLS, QUEUES = {}, {}
ISFitnessUI.equipItems = function(self) return false end
H._startExercise(P0, "squats", 10)
check("REFUSE nothing starts", #CALLS == 0, #CALLS)

-- BREAK: before the start, and after it
CALLS, QUEUES = {}, {}
ISFitnessUI = gameWindow()
local okClick = ISFitnessUI.onClick
ISFitnessUI.onClick = function(self, b) local x = self.myTick.selected[1]; okClick(self, b) end
H._startExercise(P0, "squats", 10)
check("BREAK a mod's error first: ZeD's own start, once", saw("start") == 1 and saw("bagoff") == 1, saw("start"))
CALLS, QUEUES = {}, {}
ISFitnessUI.onClick = function(self, b) okClick(self, b); local x = self.myTick.selected[1] end
H._startExercise(P0, "squats", 10)
check("BREAK a mod's error after it started: not twice", saw("start") == 1, saw("start"))

-- TAKEN
CALLS, QUEUES = {}, {}
ISFitnessUI = { equipItems = function(self) CALLS[#CALLS + 1] = { "theirs", self.exeData.type }; return true end }
H._startExercise(P0, "squats", 20)
check("TAKEN the mod's gear rule, then one start", saw("theirs") == 1 and saw("start") == 1 and saw("unequip") == 0, saw("start"))
CALLS, QUEUES = {}, {}
ISFitnessUI = nil
H._startExercise(P0, "squats", 20)
check("TAKEN no window at all: ZeD's own start", saw("start") == 1 and saw("unequip") == 1)

-- NEED
CALLS, QUEUES = {}, {}
ISFitnessUI = gameWindow()
H._startExercise(P0, "barbellcurl", 10)
check("NEED no barbell: nothing starts", #CALLS == 0)
t.press = { type = "press", name = "Press", item = "Mod.Plate", prop = "twohands" }
check("NEED a mod's own item missing: its note", (H.exerciseInfo(P0, "press", true) or {}).warn[1] ~= nil)
P0.has["Mod.Plate"] = true
check("NEED carried: no note", #H.exerciseInfo(P0, "press", true).warn == 0)
H._startExercise(P0, "press", 10)
check("NEED carried: it starts", saw("start") == 1)

-- TIRED
QUEUES = {}
local win = { _playerObj = P0 }
P0.tired = 3
check("TIRED the game's threshold: no start at 3", H.canStart(win) == false)
ISFitnessUI.enduranceLevelThreshold = 4
check("TIRED a mod raised it to 4: 3 starts", H.canStart(win) == true)

-- SEAT
CALLS, QUEUES = {}, {}
H._startExercise(P1, "squats", 10)
check("SEAT player 2's start is player 2's", saw("start") == 1 and CALLS[#CALLS][4] == 1)

-- WINDOW
do
    local opened, focus = {}, nil
    local modOf = {}
    ZeD.StepAside = { ownerOfFn = function(fn) return modOf[fn] end }
    JoypadState = { players = {} }
    setJoypadFocus = function(pn, w) focus = { pn, w } end
    local rows
    ZeD.Molecules = { popupListH = function(n) return n * 20 end,
        drawSortMenuList = function(_, _, _, modes) rows = {}; for i, m in ipairs(modes) do rows[i] = m.id .. "=" .. m.label end; return 1, 1, {} end }
    local w = { _playerObj = P1, _healthMenuOpen = true, _healthBand = { box = { x = 0, y = 500, w = 100, h = 20 } }, playerNum = 1 }
    local PANEL = {}
    ISFitnessUI = gameWindow()
    ISFitnessUI.instance = {}
    function ISFitnessUI:initialise() end
    function ISFitnessUI:new(_, _, _, _, p)
        local o = setmetatable({ player = p }, { __index = self })
        function o:addToUIManager() opened[#opened + 1] = p end
        return o
    end
    H._renderMenu(PANEL, w)
    local plain = #rows
    check("WINDOW no such mod: the exercises alone", plain > 0 and not table.concat(rows, "|"):find("mod:window", 1, true))
    local theirs = function(self) end
    ISFitnessUI.initialise = theirs
    modOf[theirs] = { id = "AutoMod", name = "Auto Mod" }
    H._renderMenu(PANEL, w)
    check("WINDOW a mod's: one more row, last, with its name", #rows == plain + 1 and rows[#rows] == "mod:window=Auto Mod", rows[#rows])
    w._healthExerciseSel = "pushups"
    H.closeMenu(w, "mod:window")
    check("WINDOW picked: the game's window for that player", #opened == 1 and opened[1] == P1)
    check("WINDOW the picked exercise stays", w._healthExerciseSel == "pushups" and w._healthMenuOpen == false)
    check("WINDOW no controller: no focus taken", focus == nil)
    JoypadState.players[2] = {}
    H.closeMenu(w, "mod:window")
    check("WINDOW a controller goes to it", focus and focus[1] == 1)
    ISFitnessUI.new = function() error("a mod's error") end
    check("WINDOW a mod's error stays in", pcall(H.closeMenu, w, "mod:window"))
    ISFitnessUI.initialise = function() end
    w._healthMenuOpen = true
    H._renderMenu(PANEL, w)
    check("WINDOW gone again: the exercises alone", #rows == plain, #rows)
end

realPrint("exercise_bridge_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
