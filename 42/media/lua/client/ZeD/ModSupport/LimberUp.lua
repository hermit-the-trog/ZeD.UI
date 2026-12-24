-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LimberUp.lua
-- ============================================================================
-- SUPPORT FOR RULE #18: LIMBER UP (mod id LimberUp, Workshop 3824857053, by G00SE). Client.
-- (Dec 10 2026, 1.1, Hermit: "All", a player's list of mods.)
--
-- The mod adds four stretches to the game's exercise list and a "Limber" moodle that climbs four steps as
-- stretches are finished (LimberUp.currentTier). It draws that moodle itself, an element of its own
-- (LimberUp.moodleInstance) that sits under the game's moodle column. In ZeD's bottom row the game's column is
-- moved out of sight, so the moodle went with it, off the top of the screen.
--
-- The stretches: ZeD's Health tab builds its exercise list from the game's own (HealthTab.refreshExercises),
-- so they can be picked there with nothing here.
--
-- The moodle: handed to ZeD (ZeD.Moodles.addExtra), as Lifestyle: Hobbies' are. ZeD draws it after the game's,
-- in its column, row or columns, with the mod's own picture, its step as the backing's depth, and ZeD's note
-- for the words. While ZeD shows it the mod's own element is hidden; when ZeD does not (safe mode, another
-- mod drawing the moodles) the mod's own is back. If reading the mod ever fails, the mod's own comes back too.
-- ZeD stores nothing.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "LimberUp"

-- Is the mod on in this game? getActivatedMods() is a Java list of mod ids.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        -- some ids come back with a leading backslash; gsub strips it
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.LimberUp = S

-- The mod's table, a global it makes; nil if it failed to load
local function LU() return type(LimberUp) == "table" and LimberUp or nil end

local said = {}
local function warnOnce(what, err)
    if said[what] then return end
    said[what] = true
    print("[ZeD] LimberUp: " .. what .. ": " .. tostring(err))
end

-- Set when reading the mod failed: the mod's own moodle is shown from then on
S.broken = false

-- The sizes the mod ships its picture in (media/ui/LimberUp/Mood_Limber_<size>.png)
local SIZES = { 32, 48, 64, 80, 96, 128 }
local texCache = {}
local function picture(size)
    local pick = SIZES[#SIZES]
    for _, s in ipairs(SIZES) do
        if s >= (tonumber(size) or 0) then pick = s; break end
    end
    local t = texCache[pick]
    if t == nil then
        t = getTexture and getTexture("media/ui/LimberUp/Mood_Limber_" .. pick .. ".png") or false
        texCache[pick] = t
    end
    return t or nil
end

-- How far through the stretch under way the player is, 0 to 1, or nil (as the mod's own bar reads it: the
-- fitness action's startMS and endMS on the game's clock)
local function stretchProgress(lu, player)
    local q = ISTimedActionQueue and ISTimedActionQueue.getTimedActionQueue(player)
    local a = q and q.queue and q.queue[1] or nil
    if not a or not (lu.isOurExercise and (lu.isOurExercise(a.exercise) or lu.isOurExercise(a.exeDataType))) then
        return nil
    end
    if not a.startMS or not a.endMS or a.endMS <= a.startMS then return nil end
    local now = getGameTime():getCalender():getTimeInMillis()
    return math.max(0, math.min(1, (now - a.startMS) / (a.endMS - a.startMS)))
end

-- The moodle's title: the mod's own word for it ("Limber"), else ZeD's
local function title()
    local t = getText("IGUI_LimberUp_Moodle")
    if not t or t == "" or t == "IGUI_LimberUp_Moodle" then t = ZeD.tr("UI_ZeD_LimberUp_Name") end
    return t
end

-- The note's lines: the step and the time left on it, or that a stretch is under way, then the stretch's
-- progress and whether strain is easing
local function words(lu, player, tier, busy)
    local lines = {}
    if tier > 0 then
        local secs = lu.tierSecondsLeft and tonumber(lu.tierSecondsLeft(player)) or 0
        local left = ZeD.hm(math.max(1, math.ceil(secs / 60)))
        if tier >= (lu.TIERS or 4) then
            lines[#lines + 1] = ZeD.tr("UI_ZeD_LimberUp_Top", left)
        else
            local name = lu.TIER_NAMES and lu.TIER_NAMES[tier] or tostring(tier)
            local pct = lu.tierPercent and math.floor((tonumber(lu.tierPercent(tier)) or 0) + 0.5) or 0
            lines[#lines + 1] = ZeD.tr("UI_ZeD_LimberUp_Step", name, pct, left)
        end
    else
        lines[#lines + 1] = ZeD.tr("UI_ZeD_LimberUp_Stretching")
    end
    if busy then
        local ok, pr = pcall(stretchProgress, lu, player)
        if ok and pr then lines[#lines + 1] = ZeD.tr("UI_ZeD_LimberUp_Progress", math.floor(pr * 100 + 0.5)) end
    end
    local strain = lu.totalStiffness and tonumber(lu.totalStiffness(player)) or 0
    if strain > 0.01 then lines[#lines + 1] = ZeD.tr("UI_ZeD_LimberUp_Easing") end
    return table.concat(lines, "\n")
end

-- ZeD's extras source: the Limber moodle while a step is earned or a stretch is under way (as the mod shows
-- it), for the player the mod keeps it for (the first). Its step is the level (1 to 4, a good moodle); a
-- stretch with no step yet shows at level 1, neutral.
function S.listMoodles(player, playerNum, size, out)
    if S.broken or (playerNum or 0) ~= 0 or not player then return end
    local lu = LU()
    if not (lu and lu.currentTier) then return end
    local ok, err = pcall(function()
        local tier = tonumber(lu.currentTier(player)) or 0
        local busy = lu.isStretching and lu.isStretching(player) and true or false
        if tier <= 0 and not busy then return end
        out[#out + 1] = { key = "LimberUp:Limber", level = math.max(1, math.min(4, tier)),
            gbn = (tier > 0) and 1 or 0, tex = picture(size), name = title(), desc = words(lu, player, tier, busy) }
    end)
    if not ok then
        S.broken = true
        warnOnce("moodle", err)
    end
end

-- True while ZeD shows it (the mod's own then hides)
function S.inZeD()
    if S.broken then return false end
    local M = ZeD.Moodles
    return M and M.extrasShown and M.extrasShown(0) == true or false
end

-- The mod's element draws nothing while ZeD shows the moodle (its class's render, wrapped once)
local function wrapRender()
    local lu = LU()
    local cls = lu and lu.Moodle
    if type(cls) ~= "table" or type(cls.render) ~= "function" or cls._zedWrapped then return end
    local orig = cls.render
    cls.render = function(self)
        if S.inZeD() then return end
        return orig(self)
    end
    cls._zedWrapped = true
end

-- ... and is hidden, so it takes no pointer where it last stood; shown again only if ZeD hid it
S._hid = false
function S.tick()
    local lu = LU()
    local el = lu and lu.moodleInstance
    if not el then return end
    if S.inZeD() then
        if el:isVisible() then el:setVisible(false); S._hid = true end
    elseif S._hid then
        S._hid = false
        if not el:isVisible() then el:setVisible(true) end
    end
end

local function setup()
    pcall(require, "LimberUp/Moodle")
    local ok, err = pcall(wrapRender)
    if not ok then warnOnce("render", err) end
end
setup()
if Events and Events.OnGameStart then Events.OnGameStart.Add(setup) end
if Events and Events.OnTick then
    Events.OnTick.Add(function()
        local ok, err = pcall(S.tick)
        if not ok then warnOnce("tick", err) end
    end)
end

pcall(require, "ZeD/ZeD_Moodles")
if ZeD.Moodles and ZeD.Moodles.addExtra then
    ZeD.Moodles.addExtra({ id = MOD_ID, list = S.listMoodles })
end

print("[ZeD] LimberUp: support loaded")
return S
