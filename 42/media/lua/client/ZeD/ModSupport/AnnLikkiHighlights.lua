-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AnnLikkiHighlights.lua
-- ============================================================================
-- SUPPORT FOR AnnLikki's TWO HIGHLIGHT MODS (1.1, Dec 10 2026; a player's ask):
--   Highlight Dead Animals   (mod id HighlightDeadAnimals, Workshop 3794631052)
--     a red outline on dead animals nearby;
--   Highlight Interactibles  (mod id HighlightInteractibles, Workshop 3794630177)
--     colored arrows over logs, branches, stones, clay and ore nearby.
-- Client. One file for the two: they are built the same way, by the same hand.
--
-- Each mod is off when a game starts and has one way to turn it on: a small
-- icon that shows beside the game's Forage button (the left-edge column) while
-- the pointer is on that button, turned over by a mouse press on it. Each wraps
-- the column's ISEquippedItem.prerender to draw the icon and read the press;
-- its on and off, its toggle and its settings are local to its file, so
-- nothing outside can reach them (no global, mod data, sandbox or mod option,
-- event or key). ZeD hides the Forage button (Overrides/ScreenIcons.lua) and,
-- in single player, the whole column (Overrides/Belt.lua), so the icons never
-- showed and the highlights could never be turned on. Their drawing in the
-- world works as it is.
--
-- What ZeD does, through the mods' own code (nothing of theirs is copied or
-- changed): it shows each one's switch by ZeD's own search, where the game
-- had them by its Forage button,
--   * the World window's Foraging tab: a tick box under a Highlights head
--     (ZeD.ForagingTab.addSwitch), a click or the controller's A;
--   * the World wheel's Search ring (ZeD.DpadWheels.addSlice "search"), its
--     state as the slice's second line.
-- The switch works the mod's own icon. ZeD calls the column's prerender, with
-- the mods' wraps on it, on a stand-in column: a table with a stand-in Forage
-- button far off the screen. For the length of that one call the pointer the
-- mods read (getMouseX, getMouseY, isMouseButtonDown) is put on a spot ZeD
-- chooses, getTexture hands back the picture's path, and the hover text the
-- mods make is a stand-in that shows nothing. With the pointer on the stand-in
-- button each mod draws its icon onto the stand-in: the picture says on or
-- off, its place says where the icon is. With the pointer on the icon and the
-- button down the mod turns itself over, its own way (its first scan, its
-- outlines put away); a call with the pointer back on the button lets its
-- press go. A guard ZeD puts under the mods' wraps stops the call there: the
-- game's own prerender and ZeD's column hooks never see the stand-in.
-- Everything is put back before the call returns, error or not.
--
-- A mod whose icon the stand-in does not get (an update that changed it, its
-- game not started yet) has no switch: nothing is shown that might not work,
-- and a line goes to the log once. Off when a game starts, as the mods are.
-- ZeD stores nothing. Returns at once unless one of the two mods is on.
-- ============================================================================

local MODS = {
    { key = "deadAnimals", modId = "HighlightDeadAnimals", tex = "ach_icon", icon = "skull", order = 10,
      flag = "AnimalCorpseHighlight_loaded",
      label = "UI_ZeD_HL_DeadAnimals", wheel = "UI_ZeD_HL_WheelDeadAnimals", help = "UI_ZeD_HL_HelpDeadAnimals" },
    { key = "interactibles", modId = "HighlightInteractibles", tex = "pi_icon", icon = "r_pick_up", order = 20,
      flag = "PickupableIndicator_loaded",
      label = "UI_ZeD_HL_Interactibles", wheel = "UI_ZeD_HL_WheelInteractibles", help = "UI_ZeD_HL_HelpInteractibles" },
}

-- Which of the two are switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
local function modsOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    local any = false
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        for _, m in ipairs(MODS) do
            if m.modId == id then m.active = true; any = true end
        end
    end
    return any
end
if not modsOn() then return end

require "ISUI/ISEquippedItem"
require "ZeD/Overrides/Belt"     -- (its column hooks go on at OnGameBoot first: the guard goes over them)
require "ZeD/ForagingTab"
require "ZeD/ZeD_DpadWheels"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local HL = {}
ZeD.ModSupport.AnnLikkiHighlights = HL
HL.MODS = MODS

local function tr(k, ...) return ZeD.tr(k, ...) end
local function log(key, msg)
    if ZeD.logOnce then ZeD.logOnce("AnnLikki highlights " .. key, msg) else print("[ZeD] AnnLikki highlights: " .. tostring(msg)) end
end

-- ---------------------------------------------------------------------------
-- THE GUARD: under the mods' wraps (they wrap at OnGameStart, this goes on at
-- OnGameBoot, after ZeD's own column hooks), it ends a call made on the
-- stand-in, so nothing below the mods ever sees it. The real column passes.
-- ---------------------------------------------------------------------------
local function installGuard()
    local C = ISEquippedItem
    if not C or C._zedHLGuard or type(C.prerender) ~= "function" then return end
    C._zedHLGuard = true
    local inner = C.prerender
    C.prerender = function(self, ...)
        if type(self) == "table" and rawget(self, "_zedHLStandIn") then return end
        return inner(self, ...)
    end
end
HL.installGuard = installGuard

-- ---------------------------------------------------------------------------
-- THE STAND-IN COLUMN and its Forage button, far off the screen
-- ---------------------------------------------------------------------------
local AX, AY = -30000, -30000   -- the stand-in button's place on the screen
local BTN_W = 40
local BTN_H_DEFAULT = 32

local btn = { h = BTN_H_DEFAULT }
function btn:getHeight() return self.h end
function btn:getWidth() return BTN_W end
function btn:getAbsoluteX() return AX end
function btn:getAbsoluteY() return AY end
function btn:getX() return 0 end
function btn:getY() return 0 end

-- (_zedColKeep, getIsVisible, setVisible: should the stand-in ever pass ZeD's own column hook, Overrides/Belt.lua,
-- that hook leaves it be at once)
local standIn = { _zedHLStandIn = true, _zedColKeep = true, searchBtn = btn, rec = nil }
function standIn:getIsVisible() return false end
function standIn:setVisible() end
-- what a mod draws on the stand-in: its icon's picture (a path, getTexture's stand-in) and place
function standIn:drawTextureScaled(tex, x, y)
    local r = self.rec
    if r then r[#r + 1] = { tex = tex, x = x } end
end
HL.standIn = standIn

-- the real Forage button's height where there is one: the mods space their icons by it the first time they
-- draw, so the stand-in keeps the same, and the real column (when it shows: a server, -debug) keeps its look
local function buttonHeight()
    local h = nil
    pcall(function()
        local pd = getPlayerData and getPlayerData(0)
        local b = pd and pd.equipped and pd.equipped.searchBtn
        if b then h = b:getHeight() end
    end)
    if type(h) == "number" and h > 0 then return h end
    return BTN_H_DEFAULT
end

-- ---------------------------------------------------------------------------
-- THE HOVER TEXT'S STAND-IN: during a call it shows nothing. A mod keeps the
-- one it made, so outside a call it hands everything on to a real tooltip (made
-- the first time it is needed): on a column that shows, the mod's words show.
-- ---------------------------------------------------------------------------
local driving = false
local TipStub = {}
TipStub.__index = TipStub
function TipStub.new(cls) return setmetatable({}, TipStub) end
local function realTip(self)
    local r = rawget(self, "_real")
    if not r then
        local cls = ISToolTip
        if not cls or cls == TipStub then return nil end
        r = cls:new()
        r:initialise()
        rawset(self, "_real", r)
    end
    r.description = rawget(self, "description")
    return r
end
function TipStub:initialise() end   -- (the real one is made and set up in realTip)
for _, k in ipairs({ "addToUIManager", "setVisible", "render", "setX", "setY", "removeFromUIManager" }) do
    TipStub[k] = function(self, ...)
        if driving then return end
        local r = realTip(self)
        if r and r[k] then return r[k](r, ...) end
    end
end
function TipStub:getIsVisible()
    if driving then return false end
    local r = rawget(self, "_real")
    if r then return r:getIsVisible() end
    return false
end
HL.TipStub = TipStub

-- ---------------------------------------------------------------------------
-- ONE CALL on the stand-in, the pointer at (mx, my), the left button down or not.
-- Returns what the mods drew (a list of { tex, x }), or nil when the call could
-- not be made. The globals are put back before it returns, error or not.
-- ---------------------------------------------------------------------------
local SWAP = { "getMouseX", "getMouseY", "isMouseButtonDown", "getTexture", "ISToolTip" }
local saved = {}

local function drive(mx, my, down)
    local C = ISEquippedItem
    if driving or not (C and C._zedHLGuard and type(C.prerender) == "function") then return nil end
    btn.h = buttonHeight()
    local G = _G
    for _, k in ipairs(SWAP) do saved[k] = G[k] end
    G.getMouseX = function() return mx end
    G.getMouseY = function() return my end
    G.isMouseButtonDown = function(b) return down and b == 0 end
    G.getTexture = function(path) return path end
    G.ISToolTip = TipStub
    local rec = {}
    standIn.rec = rec
    driving = true
    local ok, err = pcall(C.prerender, standIn)
    driving = false
    standIn.rec = nil
    for _, k in ipairs(SWAP) do G[k] = saved[k]; saved[k] = nil end
    if not ok then
        log("call", "the column's prerender on the stand-in stopped: " .. tostring(err))
        return nil
    end
    return rec
end
HL.drive = drive

-- What the drawings say: per mod key, { on, x } (x: the icon's place right of the button's left edge).
local function parse(rec)
    local st = {}
    for _, r in ipairs(rec or {}) do
        local tex = r.tex
        if type(tex) == "string" then
            for _, m in ipairs(MODS) do
                if m.active then
                    if string.find(tex, m.tex .. "_on", 1, true) then st[m.key] = { on = true, x = r.x }
                    elseif string.find(tex, m.tex .. "_off", 1, true) then st[m.key] = { on = false, x = r.x } end
                end
            end
        end
    end
    return st
end

-- ---------------------------------------------------------------------------
-- READING AND TURNING: the state is read with the pointer on the stand-in button
-- (each mod draws its icon then, and nothing turns over), kept a second: only a
-- switch here (or the mod's own icon on a column that shows) changes it.
-- ---------------------------------------------------------------------------
local KEEP_MS = 1000
local cache = { st = {}, at = -1e9 }

local function now() return getTimestampMs and getTimestampMs() or 0 end

function HL.read(force)
    local t = now()
    if not force and t - cache.at < KEEP_MS then return cache.st end
    local rec = drive(AX + 1, AY + 1, false)
    cache.st = parse(rec)
    cache.at = t
    for _, m in ipairs(MODS) do
        -- (only once the mod's game start has run: it sets its flag there, and wraps the column then)
        if m.active and rec and not cache.st[m.key] and not m._told and _G[m.flag] then
            m._told = true
            log(m.key, m.modId .. " is on but drew no icon on the stand-in Forage button; its switch is left out")
        end
    end
    return cache.st
end

--- Can ZeD turn this one over (the mod is on and its icon answers)?
function HL.available(key)
    return HL.read()[key] ~= nil
end

--- Is it on?
function HL.isOn(key)
    local s = HL.read()[key]
    return s ~= nil and s.on == true
end

--- Turn it over with the mod's own icon. True when the mod's state changed.
function HL.toggle(key)
    local before = HL.read(true)[key]
    if not before then return false end
    local mx, my = AX + before.x + 1, AY + 1
    drive(mx, my, false)   -- (the pointer on the icon, the button up: the mod's press latch is let go)
    drive(mx, my, true)    -- the press: the mod turns itself over
    local after = HL.read(true)[key]   -- (the pointer back on the button: the press and the hover text go)
    local changed = after ~= nil and after.on ~= before.on
    if not changed then log("toggle " .. key, "the press on the mod's icon changed nothing") end
    return changed
end

-- ---------------------------------------------------------------------------
-- THE SWITCHES: the Foraging tab's Highlights rows and the World wheel's
-- Search ring
-- ---------------------------------------------------------------------------
local function register()
    installGuard()
    for _, m in ipairs(MODS) do
        if m.active then
            local key = m.key
            if ZeD.ForagingTab and ZeD.ForagingTab.addSwitch then
                ZeD.ForagingTab.addSwitch("zed.hl." .. key, {
                    order = m.order,
                    visible = function() return HL.available(key) end,
                    label = function() return tr(m.label) end,
                    on = function() return HL.isOn(key) end,
                    toggle = function() HL.toggle(key) end,
                    help = function() return tr(m.help) end,
                })
            end
            if ZeD.DpadWheels and ZeD.DpadWheels.addSlice then
                ZeD.DpadWheels.addSlice("search", "zed.hl." .. key, {
                    order = m.order,
                    visible = function() return HL.available(key) end,
                    entry = function()
                        return { name = tr(m.wheel), icon = m.icon, detail = tr(HL.isOn(key) and "UI_ZeD_HL_On" or "UI_ZeD_HL_Off"),
                                 run = function() HL.toggle(key) end }
                    end,
                })
            end
        end
    end
end
HL.register = register

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(register) end
-- (a game started: what the mods drew before it, nothing, is not kept)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() cache.at = -1e9 end) end
