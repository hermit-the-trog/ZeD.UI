-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Exercises.lua
-- ============================================================================
-- OTHER MODS' EXERCISES - client logic for the Health tab, nothing drawn.
-- (Dec 10 2026, 1.2: one general way for every mod that adds exercises or
-- changes the game's fitness window.)
--
-- The exercises themselves are the game's table (FitnessExercises), which the
-- Health tab already reads. What a mod changes in the game's fitness window
-- (ISFitnessUI) was lost, as ZeD never opens it. So ZeD asks that window,
-- through a small stand-in for one, and the mod's own code answers:
--   ZeD.Exercises.offered(player)  the ids the window would list, { [id] = true },
--       or nil when it cannot be asked. Fitness & Workout Overhaul leaves its
--       treadmill and bench out of the list: they start at the machine.
--   ZeD.Exercises.start(player, id, minutes, data)  presses the window's OK:
--       the gear comes off or stays on as the mod says (Exercise With Gear
--       Again, Fitness & Workout Overhaul's Keep bags on), then the exercise.
--       "done"      all of it was the window's (or it said no)
--       "equipped"  the gear is done, the exercise is still to queue
--       nil         it could not be asked: ZeD's own start, as before
--   ZeD.Exercises.windowMod()  the mod that puts its own controls on the window
--       (Easy Exercise's and Auto All's AUTO box, TwisTonFire Exercises' whole
--       window), or nil: its name is the last row of the exercise pop-up, and
--   ZeD.Exercises.openWindow(player)  that row opens the game's window itself.
-- The window's class is looked up each time, as a mod may replace it. A mod's
-- error never reaches ZeD: said once in console.txt, then ZeD's own way.
-- ============================================================================

ZeD = ZeD or {}
ZeD.Exercises = ZeD.Exercises or {}
local X = ZeD.Exercises

local said = {}
local function warnOnce(what, err)
    if said[what] then return end
    said[what] = true
    print("[ZeD] Exercises: " .. what .. ": " .. tostring(err))
end

local function nothing() end

local function class() return type(ISFitnessUI) == "table" and ISFitnessUI or nil end

-- a stand-in for the game's fitness window: its fields, its class's functions, nothing on screen
local function standIn(cls, player, id, minutes, data)
    local w = {
        player = player, selectedExe = id, exeData = data, itemsToReequip = {},
        ok = { internal = "OK", enable = true }, cancel = {}, close = {},
        exeTime = { getInternalText = function() return tostring(minutes or 10) end },
        removeFromUIManager = nothing, setVisible = nothing,
    }
    if player and player.getFitness then w.fitness = player:getFitness() end
    return setmetatable(w, { __index = cls })
end

--- The ids the game's fitness window would list for this player, or nil.
function X.offered(player)
    local cls = class()
    if not (player and cls and type(cls.updateExercises) == "function") then return nil end
    local ids, n = {}, 0
    local w = standIn(cls, player)
    w.exercises = {
        clear = nothing,
        addOption = function(_, _, id)
            if id ~= nil and not ids[id] then ids[id] = true; n = n + 1 end
        end,
    }
    local ok, err = pcall(cls.updateExercises, w)
    if not ok then warnOnce("the list", err); return nil end
    if n == 0 then return nil end
    return ids
end

-- is a fitness session queued for this player
local function queued(player)
    local q = ISTimedActionQueue and ISTimedActionQueue.getTimedActionQueue(player)
    for _, a in ipairs(q and q.queue or {}) do
        -- (sitting, he gets up first, and the session is queued after)
        if a.Type == "ISFitnessAction" or a.Type == "ISWaitWhileGettingUp" then return true end
    end
    return false
end

--- Start an exercise as the game's fitness window would.
function X.start(player, id, minutes, data)
    local cls = class()
    if not (player and data and cls) then return nil end
    local w = standIn(cls, player, id, minutes, data)
    if type(cls.onClick) == "function" then
        local ok, err = pcall(cls.onClick, w, w.ok)
        if ok or queued(player) then return "done" end
        warnOnce("the start", err)
        return nil
    end
    if type(cls.equipItems) == "function" then
        local ok, had = pcall(cls.equipItems, w)
        if ok then return had == false and "done" or "equipped" end
        warnOnce("the gear", had)
    end
    return nil
end

--- The mod that puts its own controls on the game's fitness window, or nil (asked while the pop-up is open).
X.ROW = "mod:window"   -- its row's id in the pop-up
function X.windowMod()
    local cls = class()
    local fn = cls and cls.initialise
    if fn ~= X._winFn then
        X._winFn = fn
        local ok, m = pcall(function() return ZeD.StepAside and ZeD.StepAside.ownerOfFn(fn) end)
        X._winMod = ok and m or nil
    end
    return X._winMod
end

--- Open the game's own fitness window, as its Fitness button does.
function X.openWindow(player)
    local cls = class()
    if not (player and cls) then return end
    local ok, err = pcall(function()
        local pn = player:getPlayerNum()
        local old = cls.instance and cls.instance[pn + 1]
        if old then old:removeFromUIManager() end
        local w = cls:new(0, 0, 600, 350, player)
        w:initialise()
        w:addToUIManager()
        if JoypadState.players[pn + 1] then setJoypadFocus(pn, w) end
    end)
    if not ok then warnOnce("the window", err) end
end

return X
