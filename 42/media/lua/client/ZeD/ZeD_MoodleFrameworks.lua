-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MoodleFrameworks.lua
-- ============================================================================
-- THE TWO MOODLE FRAMEWORKS - client. Moodle Framework (Workshop 3396446795)
-- and Moodles in Lua (3395171770), and so every mod built on them.
-- (Dec 10 2026, 1.2: one general way in place of a support file a mod.)
--
-- Moodle Framework: a mod's own moodles, each a small element the framework
-- puts under the game's column at its old spot (the right edge, 120 down),
-- wherever ZeD has the moodles. Now they are ZeD's extra moodles
-- (ZeD.Moodles.addExtra): after the game's, in ZeD's column, row or columns,
-- for each player of a split screen, with ZeD's note (the framework's title and
-- line), fading with the HUD. The pictures stay theirs: the mod's picture, its
-- own plate when it set one, the framework's plate and outline options, its
-- chevrons, its wiggle. While ZeD shows them the framework's elements draw
-- nothing and wait off the screen; in safe mode, or under a mod that draws the
-- moodles itself, they go back to their old spot by themselves.
--
-- Moodles in Lua: other pictures for the game's moodles. It hides the game's
-- column and draws a column of its own at the old spot, so ZeD's moodles and
-- its moodles both showed. Now its pictures are ZeD's look (ZeD.Moodles.setLook):
-- ZeD draws the moodles in its own places, the plate and icon asked of the mod's
-- own functions (so its packs and its two options count), and its own column
-- draws nothing. Where a pack says the column should move (moodleOffsetX / Y,
-- moodlesDistance), ZeD's place wins.
--
-- Nothing is read until a game starts, and nothing at all without one of the
-- two. Another mod's error never reaches ZeD: a moodle that fails three times is
-- left to its own mod, said once in console.txt.
-- ============================================================================

require "ZeD/ZeD_Moodles"

ZeD = ZeD or {}
ZeD.MoodleFrameworks = ZeD.MoodleFrameworks or {}
local F = ZeD.MoodleFrameworks

local said = {}
local function warnOnce(what, err)
    if said[what] then return end
    said[what] = true
    print("[ZeD] Moodle frameworks: " .. what .. ": " .. tostring(err))
end

-- ----------------------------------------------------------------------------
-- MOODLE FRAMEWORK
-- ----------------------------------------------------------------------------
local FAILS = 3
F.failed = {}      -- [element] = how often reading it failed; at FAILS it is left to its own mod
local entries = {} -- [element] = its entry for ZeD's list, reused

-- an option of the framework's (MF.hasBorder() and the like): true when it has no such option
local function option(name)
    local fn = MF[name]
    if type(fn) ~= "function" then return true end
    return fn() ~= false
end

-- one framework moodle's entry, or nil while it is not lit
local function entryOf(el, size)
    if el.disable or not el.addedToUIManager or not el:isVisible() then return nil end
    local gbn, level = el:getGoodBadNeutral(), el:getLevel()
    if not gbn or gbn == 0 or not level or level < 1 then return nil end
    if level > 4 then level = 4 end
    -- (the size option changed: the framework only sees it in its own drawing)
    if el.width ~= size then el:setWidth(size); el:updateTextures(size) end
    local e = entries[el]
    if not e then e = { key = "MF:" .. tostring(el.name) }; entries[el] = e end
    e.level, e.gbn = level, gbn
    e.tex = el:getPicture(gbn, level)
    e.name, e.desc = el:getTitle(gbn, level) or "", el:getDescription(gbn, level) or ""
    e.noBg, e.noRing = not option("hasBackground"), not option("hasBorder")
    local own = el.bkg and el.bkg[gbn] and el.bkg[gbn][level] or nil
    e.bg = (not e.noBg) and own or nil
    e.bgPlain = not option("hasBGColor")
    local n = el.chevronCount or 0
    if n > 0 then
        local c = e.chev or {}
        c.n = n
        if el.chevronIsUp then c.tex, c.border = el.chevronUp, el.chevronUpBorder
        else c.tex, c.border = el.chevronDown, el.chevronDownBorder end
        e.chev = c
    else
        e.chev = nil
    end
    -- (the framework sets 1 when a moodle changes or its mod asks for a wiggle, and wears it down as it draws)
    if (el.MoodleOscilationLevel or 0) > 0 then el.MoodleOscilationLevel = 0; e.shake = true end
    return e
end

-- ZeD's extras source: the framework's lit moodles for this player, by name as the framework stacks them
local named = {}   -- [player] = { store = the store the names are of, n, known = which they are, 1.. = the names in order }
local function byName(a, b) return tostring(a) < tostring(b) end
function F.list(player, playerNum, size, out)
    local store = type(MF) == "table" and type(MF.MoodlesStorage) == "table" and MF.MoodlesStorage[playerNum or 0] or nil
    if type(store) ~= "table" then return end
    -- (the names are put in order again only when one came or went: read ten times a second, Dec 22 2026. One list a
    -- player: a split screen's players each have a store of their own)
    local names = named[playerNum or 0]
    if not names then names = { known = {}, n = 0 }; named[playerNum or 0] = names end
    local n, same = 0, names.store == store
    for name in pairs(store) do n = n + 1; if not names.known[name] then same = false end end
    if not same or names.n ~= n then
        names = { store = store, known = {}, n = 0 }
        named[playerNum or 0] = names
        n = 0
        for name in pairs(store) do n = n + 1; names[n] = name; names.known[name] = true end
        table.sort(names, byName)
        names.n = n
    end
    for i = 1, n do
        local el = store[names[i]]
        if type(el) == "table" and (F.failed[el] or 0) < FAILS then
            local ok, e = pcall(entryOf, el, size)
            if not ok then
                F.failed[el] = (F.failed[el] or 0) + 1
                warnOnce("Moodle Framework " .. tostring(names[i]), e)
            elseif e then
                out[#out + 1] = e
            end
        end
    end
end

--- True while ZeD shows this framework moodle (its own element then draws nothing).
function F.inZeD(el)
    if (F.failed[el] or 0) >= FAILS then return false end
    local M = ZeD.Moodles
    return M ~= nil and M.extrasShown ~= nil and M.extrasShown(el.playerNum or 0) == true
end

local AWAY = -10000
-- the framework's render, wrapped on its class (once a class: a mod may bring the framework's file again)
local function wrapFramework()
    local cls = type(MF) == "table" and MF.ISMoodle or nil
    if type(cls) ~= "table" or type(cls.render) ~= "function" then return false end
    if cls._zedWrapped then return true end
    local orig = cls.render
    cls.render = function(self)
        if F.inZeD(self) then
            -- (off the screen, so it takes no pointer over ZeD's moodles; its own render puts it back)
            if self:getX() > AWAY / 2 then self:setX(AWAY) end
            return
        end
        return orig(self)
    end
    cls._zedWrapped = true
    return true
end

-- ----------------------------------------------------------------------------
-- MOODLES IN LUA
-- ----------------------------------------------------------------------------
F.lookFails = 0

-- the mod's handle while it would draw the moodles: started, shown, its render its own (another mod, Plain Moodles
-- Redone, quiets it by putting an empty render on the handle). (Compared with the class's: the game's rawget goes on to
-- the class, so it answered for every handle and the look never came on. QA's hunt c37-B1, Dec 22 2026)
local function handle()
    local h = ISMoodlesInLuaHandle
    if type(h) ~= "table" or type(ISMoodlesInLua) ~= "table" then return nil end
    if type(h.getBorderTexturePath) ~= "function" or type(h.getIconTexturePath) ~= "function"
        or type(h.getTexture) ~= "function" then return nil end
    if h.active ~= true or h.render ~= ISMoodlesInLua.render or not h:isVisible() then return nil end
    return h
end

function F.lookOn(playerNum)
    return F.lookFails < FAILS and handle() ~= nil
end

local pics = {}    -- [moodle key] = { level, gbn, the mod's two options, plate, icon }
local function readPics(h, m, c)
    c.plate = h:getTexture(h:getBorderTexturePath(m.gbn, m.level))
    c.icon = c.plate and h:getTexture(h:getIconTexturePath(m.type:getTranslationName())) or nil
end

--- The pictures for one of the game's moodles (ZeD.Moodles.setLook's pictures).
function F.pictures(m, size)
    local h = ISMoodlesInLuaHandle
    local c = pics[m.key]
    if not c then c = {}; pics[m.key] = c end
    local bs, is = h.currentMoodleBorderSet, h.currentMoodleIconSet
    if not c.read or c.level ~= m.level or c.gbn ~= m.gbn or c.bs ~= bs or c.is ~= is then
        c.read, c.level, c.gbn, c.bs, c.is, c.plate, c.icon = true, m.level, m.gbn, bs, is, nil, nil
        local ok, err = pcall(readPics, h, m, c)
        if not ok then
            F.lookFails = F.lookFails + 1
            warnOnce("Moodles in Lua", err)
        end
    end
    -- (no picture of the mod's, or no icon: the game's own)
    if not c.plate or not c.icon then return nil end
    local o = h.options or {}
    local k = size / 128
    return c.plate, c.icon, math.floor((o.iconOffsetX or 0) * k), math.floor((o.iconOffsetY or 0) * k), o.moodleAlpha or 1
end

--- True while ZeD draws the moodles in the mod's pictures (its own column then draws nothing).
function F.lookInZeD()
    local M = ZeD.Moodles
    return M ~= nil and M.lookShown ~= nil and M.lookShown(0) == true
end

local function wrapLook()
    local cls = ISMoodlesInLua
    if type(cls) ~= "table" or type(cls.render) ~= "function" then return false end
    if cls._zedWrapped then return true end
    local orig = cls.render
    cls.render = function(self)
        if F.lookInZeD() then return end
        return orig(self)
    end
    cls._zedWrapped = true
    return true
end

-- ----------------------------------------------------------------------------
-- Set up at each game start: every mod's file has run by then
-- ----------------------------------------------------------------------------
function F.setup()
    local M = ZeD.Moodles
    if not (M and M.addExtra and M.setLook) then return end
    F.failed, F.lookFails, entries, pics = {}, 0, {}, {}
    local ok, on = pcall(wrapFramework)
    if not ok then warnOnce("Moodle Framework", on)
    elseif on then
        M.addExtra({ id = "MoodleFramework", list = F.list })
        print("[ZeD] Moodle frameworks: Moodle Framework's moodles are in ZeD's")
    end
    ok, on = pcall(wrapLook)
    if not ok then warnOnce("Moodles in Lua", on)
    elseif on then
        M.setLook({ id = "MoodlesInLua", on = F.lookOn, pictures = F.pictures })
        print("[ZeD] Moodle frameworks: ZeD draws the moodles in Moodles in Lua's pictures")
    end
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(F.setup) end

return F
