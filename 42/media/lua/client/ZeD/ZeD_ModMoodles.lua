-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ModMoodles.lua
-- ============================================================================
-- MODS THAT DRAW MOODLES WITH CODE OF THEIR OWN - client. (The two frameworks
-- are ZeD_MoodleFrameworks.lua's.) (Dec 10 2026, 1.2.)
--
-- A mod that puts its icons beside the game's moodle column by asking where
-- the column is (UIManager.getMoodleUI) lands right by itself while ZeD shows
-- the game's one column on the right. With the moodles on the left, in the
-- row or in columns it does not. So:
--
--   ICONS  Companion Dogs (3740052292) and The Psychopath Trait (3736555309):
--          their icons are ZeD's extra moodles (ZeD.Moodles.addExtra), after
--          the game's, in ZeD's place, with ZeD's note; their own elements,
--          found on the screen by class name, draw nothing meanwhile.
--   LOOK   Plain Moodles Redone (3772979228): draws the whole column itself
--          over the game's. Its plates, icons and level bars are ZeD's look
--          (ZeD.Moodles.setLook) and its own drawing waits, unless its own
--          "Draw the moodle stack with this mod" is off.
--   HIDE   CH Status HUD (3776182375), Modern Status (3451167732): its "hide moodles" choice, off unless
--          the player turns it on, hides ZeD's moodles too. So does
--          DayZ Health HUD's (3818297469).
--
-- Safe mode, or a mod that draws the moodles in whole: theirs show as without
-- ZeD. Nothing at all without one of the five. A mod's error is said once in
-- console.txt, and after three that mod's moodles are left to it.
-- ============================================================================

require "ZeD/ZeD_Moodles"
require "ZeD/ZeD_MoodleFrameworks"     -- (its game start first: with Moodles in Lua on too, Plain Moodles' look wins)

ZeD = ZeD or {}
ZeD.ModMoodles = ZeD.ModMoodles or {}
local S = ZeD.ModMoodles

local FAILS = 3
S.fails = {}       -- [what] = how often it failed
local function failed(what, err)
    S.fails[what] = (S.fails[what] or 0) + 1
    if S.fails[what] == 1 then print("[ZeD] Mod moodles: " .. what .. ": " .. tostring(err)) end
end
local function given(what) return (S.fails[what] or 0) >= FAILS end

-- ----------------------------------------------------------------------------
-- ICONS
-- ----------------------------------------------------------------------------
local entries = {}     -- [key] = its entry for ZeD's list, reused
local function entry(key)
    local e = entries[key]
    if not e then e = { key = key }; entries[key] = e end
    return e
end

local texOf = {}
local function tex(path)
    local t = texOf[path]
    if t == nil then t = getTexture(path) or false; texOf[path] = t end
    return t or nil
end

-- READ[class name](element, its player, the moodle size, out): the icons lit on it now, added to out
local READ = {}

-- Companion Dogs: its items, made each frame in its prerender, which still runs (draw = any now). Each is the game's
-- plate in a color with the dog's picture on it.
READ.ISCDMoodleStack = function(el, player, size, out)
    if not el.draw or type(el.items) ~= "table" then return end
    local CD, now = CompanionDogs, getTimestampMs()
    for _, it in ipairs(el.items) do
        local d = it.def
        local e = entry("CD:" .. tostring(el.playerNum) .. ":" .. tostring(d.id))
        local base = "media/textures/" .. tostring(d.fg or d.icon) .. "_"
        e.level, e.gbn = it.level or 1, 0
        e.tex = tex(base .. size .. ".png") or tex(base .. "48.png")
        e.noBg, e.noRing = not d.fg, not d.fg              -- (without fg the picture has its plate in it)
        e.tr, e.tg, e.tb = it.tr or d.tintR or 0.32, it.tg or d.tintG or 0.82, it.tb or d.tintB or 0.36
        -- (the words count days and hours; asked once a second)
        if e.breed ~= it.breed or not e.at or now < e.at or now - e.at >= 1000 then
            e.at, e.breed = now, it.breed
            local name = type(d.nameText) == "function" and d.nameText(player) or nil
            local desc = type(d.descText) == "function" and d.descText(player) or nil
            if type(name) ~= "string" or name == "" then name = getText(d.nameKey) end
            if type(desc) ~= "string" or desc == "" then desc = CD.speciesTextFromKey(it.breed, d.descKey) end
            e.name, e.desc = name, (string.gsub(desc, "%s*<[bB][rR]>%s*", " "))
        end
        out[#out + 1] = e
    end
end

local pk42           -- its own functions (the module its moodle asks too)
-- The Psychopath Trait: one icon while its frenzy runs, its picture by the streak (1, 10, 40, 70 kills)
READ.PK42FrenzyMoodleUI = function(el, player, size, out)
    if not PK42Options.isMoodleEnabled() then return end
    pk42 = pk42 or require "Utils/PK42SharedUtils"
    if not pk42.IsFrenzyActive(player) then return end
    local n = tonumber(pk42.GetStreak(player)) or 0
    if n < 1 then return end
    local level = (n >= 70 and 4) or (n >= 40 and 3) or (n >= 10 and 2) or 1
    local e = entry("PK42:" .. tostring(el.playerNum))
    e.level, e.gbn, e.tex = level, 1, el.tex[size] and el.tex[size][level] or nil
    e.name = getText("Moodles_pk42_adrenalinefrenzy_lvl" .. level)
    e.desc = getText("Moodles_pk42_adrenalinefrenzy_lvl" .. level .. "_desc")
    out[#out + 1] = e
end

--- True while ZeD shows this element's icons (it then draws nothing itself).
function S.inZeD(el)
    local M = ZeD.Moodles
    return not given(el.Type) and M.extrasShown(el.playerNum or 0) == true
end

local function quiet(el)
    if rawget(el, "_zedQuiet") then return end
    el._zedQuiet = true
    local orig = el.render
    el.render = function(self)
        if S.inZeD(self) then
            -- (no size, so it takes no pointer; its own drawing sizes it again)
            if self.width ~= 0 then self:setWidth(0); self:setHeight(0) end
            return
        end
        return orig(self)
    end
end

-- their elements, looked for on the screen every two seconds (a death makes new ones)
local els, nextFind = {}, 0
local function find()
    for i = #els, 1, -1 do els[i] = nil end
    local uis = UIManager.getUI()
    for i = 0, uis:size() - 1 do
        local el = uis:get(i):getTable()
        if type(el) == "table" and el.Type and READ[el.Type] and type(el.render) == "function" then
            els[#els + 1] = el
            quiet(el)
        end
    end
end

-- ZeD's extras source
function S.list(player, playerNum, size, out)
    local now = getTimestampMs()
    if now >= nextFind or nextFind - now > 2000 then
        nextFind = now + 2000
        find()
    end
    for _, el in ipairs(els) do
        if (el.playerNum or 0) == (playerNum or 0) and not given(el.Type) then
            local n = #out
            local ok, err = pcall(READ[el.Type], el, player, size, out)
            if not ok then
                for i = #out, n + 1, -1 do out[i] = nil end
                failed(el.Type, err)
            end
        end
    end
end

-- ----------------------------------------------------------------------------
-- LOOK: Plain Moodles Redone
-- ----------------------------------------------------------------------------
local PLAIN = "Plain Moodles Redone"

function S.plainOn()
    local P = PlainMoodlesLevels
    if given(PLAIN) or P.opt("ownStack", true) == false then return false end
    return P.canOwnRender(P.pickSet(ZeD.Moodles.size())) == true
end

-- one moodle as the mod's own stack draws it: plate, outline, icon, level bars
local function drawPlain(layer, m, x, y, size)
    local P = PlainMoodlesLevels
    local set = P.pickSet(size)
    local level, good = math.min(4, m.level), m.gbn == 1
    local white = P.opt("tint", true) ~= false and P.getUiTexture(set, "_Moodles_BGsolidWhite") or nil
    local plate = white or P.getUiTexture(set, "_Moodles_BGsolid")
    if not plate then return false end
    local r, g, b = 1, 1, 1
    if white then r, g, b = P.getPlateColour(m.gbn, level) end
    layer:drawTextureScaled(plate, x, y, size, size, 1, r, g, b)
    local ring, icon = P.getUiTexture(set, "_Moodles_BGoutline"), P.getUiTexture(set, m.art)
    if ring then layer:drawTextureScaled(ring, x, y, size, size, 1, 1, 1, 1) end
    if icon then layer:drawTextureScaled(icon, x, y, size, size, 1, 1, 1, 1) end
    if P.barsMode() ~= 1 then
        -- (beside the plate, its frame over the plate's; or on the plate)
        local strip, w, over = P.getBarsLayout(set, size, good, level)
        if strip then
            layer:drawTextureScaled(strip, x + size - over, y, w, size, 1, 1, 1, 1)
        else
            local bars = P.getBarsTexture(set, good, level)
            if bars then layer:drawTextureScaled(bars, x, y, size, size, 1, 1, 1, 1) end
        end
    end
    return true
end
function S.drawPlain(layer, m, x, y, size)
    if given(PLAIN) then return false end
    local ok, done = pcall(drawPlain, layer, m, x, y, size)
    if not ok then failed(PLAIN, done) end
    return ok and done
end

local function wrapPlain()
    local P = PlainMoodlesLevels
    if P._zedWrapped then return end
    local orig = P.render
    P.render = function()
        if ZeD.Moodles.lookShown(0) then
            -- (what its drawing does first: tells Moodle Effects Explained not to draw a column of its own)
            P.claimMoodleRenderer()
            return
        end
        return orig()
    end
    P._zedWrapped = true
end

-- ----------------------------------------------------------------------------
-- HIDE: CH Status HUD, DayZ Health HUD, Modern Status
-- ----------------------------------------------------------------------------
function S.hidden()
    local C = CHStatusHUD
    if type(C) == "table" and C.instance ~= nil and C.config and C.config.hideMoodles == true then return true end
    -- (Modern Status's Hide vanilla moodles, read in its own order of names; its table is asked for, not kept)
    local G = MSConfig
    if type(G) == "table" and type(G.getGlobalConfig) == "function" then
        local ok, c = pcall(G.getGlobalConfig, 0)
        if ok and type(c) == "table" then
            local v = c.hideOriginalMoodles
            if v == nil then v = c.hideVanillaMoodles end
            if v == nil then v = c.hideOriginalMoodle end
            if v == true then return true end
        end
    end
    -- (Only3D: its display, and so its hiding, only in the 3D view)
    local d = DayZHealthHUD and DayZHealthHUD.Config or nil
    return d ~= nil and d.ModEnabled == true and d.HideMoodles == true and not d.Only3D
end

-- ----------------------------------------------------------------------------
-- Set up at each game start: every mod's file has run by then
-- ----------------------------------------------------------------------------
function S.setup()
    local M = ZeD.Moodles
    S.fails, entries, els, nextFind = {}, {}, {}, 0
    if CompanionDogs ~= nil or PK42Options ~= nil then M.addExtra({ id = "ModMoodles", list = S.list }) end
    local P = PlainMoodlesLevels
    if type(P) == "table" and type(P.render) == "function" then
        wrapPlain()
        M.setLook({ id = "PlainMoodles", on = S.plainOn, draw = S.drawPlain })
    end
    if (type(CHStatusHUD) == "table" and type(CHStatusHUD.config) == "table")
        or (type(DayZHealthHUD) == "table" and type(DayZHealthHUD.Config) == "table")
        or (type(MSConfig) == "table" and type(MSConfig.getGlobalConfig) == "function") then M.setHider(S.hidden) end
end
if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function()
        local ok, err = pcall(S.setup)
        if not ok then failed("set up", err) end
    end)
end

return S
