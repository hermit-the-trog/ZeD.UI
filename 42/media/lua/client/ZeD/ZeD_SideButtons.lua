-- ZeD-UI/42/media/lua/client/ZeD/ZeD_SideButtons.lua
-- ============================================================================
-- WHAT OTHER MODS HANG ON THE GAME'S SIDE PANEL. Client.
--
-- The game's side panel is the column of buttons at the left edge of the
-- screen (ISEquippedItem). Some mods add a second button that slides out
-- beside one of the game's while the pointer is on it (a cooking window
-- beside crafting, a trap list beside zones). ZeD hides the game's buttons,
-- and in single player the whole column (Overrides/ScreenIcons.lua,
-- Overrides/Belt.lua), so those never came out. ZeD's belt stands where the
-- column did, so each gets a box on the belt, after the strap
-- (ZeD.Belt.addBox): the mod's own picture, its name as the hint, and a press
-- (a click, or the controller's A) presses the mod's own button.
--
-- A button a mod puts in the column itself moves to the belt too: it has a box
-- and leaves the column (a player's ask, Dec 17 2026: Farming Zone's button
-- stood alone at the screen's edge). Safe mode shows it in the column again.
--
-- What is looked for, on the first player's column, with no list of mods:
--   a slide-out   a small hidden panel kept on the column, its mouse handler
--                 from a mod's file (ZeD.StepAside.ownerOfFn). It is a row of
--                 places one button wide, the first of them the game's own
--                 button: the others are the mod's, a box each.
--   a button      one that is not the game's, loose or in the column.
--   a mini-map    a mod's own in place of the game's (TwisTonFire): the game
--                 opens it from the map button's slide-out, which ZeD hides.
-- Looked for a second and ten seconds into the game, and from then on every
-- few seconds, only while some mod works on the column.
-- ============================================================================

require "ISUI/ISEquippedItem"
require "ZeD/SafeMode"
require "ZeD/ZeD_StepAside"
require "ZeD/ZeD_Belt"

ZeD = ZeD or {}
ZeD.SideButtons = ZeD.SideButtons or {}
local SB = ZeD.SideButtons

local LOOK_MS = 5000   -- how often the column is read again
local MOST = 8         -- the most boxes
local ICON = "more"    -- a box whose picture cannot be told

-- the column's fields that are the game's
local GAMES = {}
for _, k in ipairs({ "mainHand", "offHand", "invBtn", "healthBtn", "craftingBtn", "buildBtn", "movableBtn", "searchBtn",
                     "zoneBtn", "mapBtn", "debugBtn", "arfBtn", "clientBtn", "adminBtn", "safetyBtn", "radialIcon",
                     "warManagerBtn", "movableTooltip", "movablePopup", "inventory", "loot", "infopanel", "toolTip", "toolRender",
                     "parent", "javaObject", "chr", "safety" }) do GAMES[k] = true end
-- the game's buttons ZeD hides (a mod's press may show one again)
local HIDDEN = { "invBtn", "healthBtn", "craftingBtn", "buildBtn", "movableBtn", "searchBtn", "zoneBtn", "mapBtn" }

local function once(key, err)
    if ZeD.logOnce then ZeD.logOnce("SideButtons: " .. key, err) else print("[ZeD] SideButtons: " .. key .. ": " .. tostring(err)) end
end

-- the mods that are on (they do not change in a game), with whose file is whose kept on the list
local modList
local function ownerOf(fn)
    modList = modList or ZeD.StepAside.mods()
    return ZeD.StepAside.ownerOfFn(fn, modList)
end

local function isUI(v) return type(v) == "table" and type(v.setVisible) == "function" and type(v.getIsVisible) == "function" end
local function isTex(v)
    if v == nil or type(v) == "table" or type(v) == "string" or type(v) == "number" or type(v) == "boolean" or type(v) == "function" then return false end
    local ok, r = pcall(instanceof, v, "Texture")
    return ok and r == true
end
local function words(s) return type(s) == "string" and s ~= "" and s or nil end

-- ---------------------------------------------------------------------------
-- a thing's picture and words
-- ---------------------------------------------------------------------------
-- place i (from 0) of a slide-out: what its own lists say of it, when it keeps any (one entry a place)
local function fromLists(e, i, n)
    local tex, name
    for _, v in pairs(e) do
        if type(v) == "table" and not isUI(v) and #v >= n then
            local x = v[i + 1]
            if type(x) == "string" then name = name or words(x)
            elseif isTex(x) then tex = tex or x
            elseif type(x) == "table" and not isUI(x) then
                name = name or words(x.label) or words(x.name) or words(x.title)
                for _, k in ipairs({ "icon", "texture", "tex", "image" }) do
                    if not tex and isTex(x[k]) then tex = x[k] end
                end
            end
        end
    end
    return tex, name
end

-- a picture the slide-out keeps that is not one of the column's own (its "off" one first)
local function ownPicture(e, panel)
    local games = {}
    for _, v in pairs(panel) do if isTex(v) then games[#games + 1] = v end end
    local best
    for k, v in pairs(e) do
        if type(k) == "string" and isTex(v) then
            local mine = true
            for _, g in ipairs(games) do if g == v then mine = false; break end end
            if mine then
                local rank = (string.find(string.lower(k), "off", 1, true) and "0" or "1") .. k
                if not best or rank < best.rank then best = { rank = rank, tex = v } end
            end
        end
    end
    return best and best.tex
end

-- a button's words: its line in the column's hover list, its tooltip, its title
local function buttonWords(panel, b)
    for _, v in ipairs(panel._zedOverAll or panel.mouseOverList or {}) do
        if v.object == b and words(v.displayString) then return v.displayString end
    end
    return words(b.tooltip) or words(b.title)
end

-- ---------------------------------------------------------------------------
-- reading the column
-- ---------------------------------------------------------------------------
--- Is any mod at work on the game's column?
function SB.anyMod()
    for _, fn in pairs(ISEquippedItem) do
        if type(fn) == "function" and ownerOf(fn) then return true end
    end
    return false
end

local taken = {}   -- slide-outs met while hidden, by field: shown later (their window is open), they keep their box

-- a mod's mini-map in place of the game's (both functions its own; the game then has none)
local function ownMiniMap()
    local M = ISMiniMap
    return type(M) == "table" and ownerOf(M.InitPlayer) ~= nil and ownerOf(M.ToggleMiniMap) ~= nil
        and getPlayerMiniMap(0) == nil
end
local function pressMiniMap() ISMiniMap.ToggleMiniMap(0) end

--- What mods have on this column: { [key] = { key, e, button, cell, x, y, tex, name, inColumn } }, and the keys in order.
function SB.read(panel)
    local out, order = {}, {}
    if not panel or not panel.invBtn then return out, order end
    local cw, ch = panel.invBtn:getWidth(), panel.invBtn:getHeight()
    local seen = {}
    local function put(t)
        if #order >= MOST then return end
        out[t.key] = t
        order[#order + 1] = t.key
    end
    local function button(key, b, inColumn)
        if seen[b] then return end
        seen[b] = true
        local m = ownerOf(b.onclick)
        local img = b.image
        put({ key = key, e = b, button = true, inColumn = inColumn, tex = isTex(img) and img or nil,
              name = buttonWords(panel, b) or (m and m.name) })
    end
    local function slideOut(key, e)
        if seen[e] then return end
        local m = ownerOf(e.onMouseUp) or ownerOf(e.onMouseDown)
        if not m then return end
        if not e:getIsVisible() then taken[key] = true elseif not taken[key] then return end
        local w, h = e:getWidth(), e:getHeight()
        if cw <= 0 or h > ch * 2.5 or w > cw * 9 then return end   -- (a window kept there, not a slide-out)
        seen[e] = true
        local n = math.max(1, math.floor(w / cw + 0.02))
        for i = (n > 1) and 1 or 0, n - 1 do
            local tex, name = fromLists(e, i, n)
            put({ key = key .. i, e = e, x = math.floor((i + 0.5) * cw), y = math.floor(math.min(h, ch) / 2),
                  tex = tex or ownPicture(e, panel), name = name or m.name })
        end
    end
    local keys = {}
    for k, v in pairs(panel) do
        if type(k) == "string" and not GAMES[k] and isUI(v) then keys[#keys + 1] = k end
    end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local e = panel[k]
        local inColumn = e.parent == panel
        if type(e.onclick) == "function" then button(k, e, inColumn)
        elseif not inColumn then slideOut(k, e) end
    end
    -- the column's own children that no field keeps
    local games = {}
    for k in pairs(GAMES) do if type(panel[k]) == "table" then games[panel[k]] = true end end
    local n = 0
    for _, c in pairs(panel.children or {}) do
        if isUI(c) and type(c.onclick) == "function" and not games[c] and not seen[c] then
            n = n + 1
            button("child" .. n, c, true)
        end
    end
    if ownMiniMap() then put({ key = "miniMap", call = pressMiniMap, glyph = "minimap", name = getText("IGUI_ToggleMinimap") }) end
    return out, order
end

-- ---------------------------------------------------------------------------
-- pressing one
-- ---------------------------------------------------------------------------
local function pressButton(b)
    if b.enable == false then return end
    local a = b.onClickArgs or {}
    b.onclick(b.target, b, a[1], a[2], a[3], a[4])
end

-- a slide-out reads the pointer's place, given or its own: for the press it is on the mod's place
local function pressSlideOut(t)
    local e = t.e
    local was = { rawget(e, "getMouseX"), rawget(e, "getMouseY") }
    e.getMouseX = function() return t.x end
    e.getMouseY = function() return t.y end
    local ok, err = true, nil
    for _, m in ipairs({ "onMouseDown", "onMouseUp" }) do
        if ok and type(e[m]) == "function" then ok, err = pcall(e[m], e, t.x, t.y) end
    end
    e.getMouseX, e.getMouseY = was[1], was[2]
    if not ok then error(err) end
end

function SB.press(t)
    local pd = getPlayerData(0)
    local panel = pd and pd.equipped
    local vis = {}
    for _, k in ipairs(HIDDEN) do
        local b = panel and panel[k]
        if b then vis[b] = b:getIsVisible() end
    end
    local ok, err = pcall(t.call or (t.button and pressButton) or pressSlideOut, t.button and t.e or t)
    for b, v in pairs(vis) do if b:getIsVisible() ~= v then pcall(b.setVisible, b, v) end end
    if not ok then once("a mod's button, " .. tostring(t.name), err) end
end

-- ---------------------------------------------------------------------------
-- the boxes on the belt
-- ---------------------------------------------------------------------------
local now, lookedAt, lookedPanel = {}, nil, nil
local added = {}

local function look(panel)
    local t = getTimestampMs()
    if panel == lookedPanel and lookedAt and t >= lookedAt and t - lookedAt < LOOK_MS then return end
    lookedPanel, lookedAt = panel, t
    local ok, out, order = pcall(SB.read, panel)
    if not ok then now = {}; once("reading the side panel", out); return end
    now = out
    for _, key in ipairs(order) do SB.add(key) end
end

-- a box's state, every frame the belt draws
local function state(key, pn)
    if pn ~= 0 or not SB.on or tostring(getCore():getGameMode()) == "Tutorial" then return nil end
    local pd = getPlayerData(0)
    local panel = pd and pd.equipped
    if not panel then return nil end
    look(panel)
    local t = now[key]
    if not t then return nil end
    if t.inColumn then
        -- (Dec 17 2026, a player's ask, Farming Zone's button alone at the screen's edge) a button the mod puts in the
        -- column has its box on the belt with the game's own, and leaves the column: hidden here and put on the
        -- column's list of what ZeD hid, so safe mode and the belt's switch show it again (Overrides/ScreenIcons.lua).
        -- One the mod hides itself (the Tutorial, its own switch) has no box.
        local b = t.e
        if b:getIsVisible() then
            b:setVisible(false)
            b._zedBoxed = true
            -- (made here when the belt draws before a new column's first frame: ScreenIcons then adds to it. QA's hunt
            -- c39-S2, Dec 22 2026)
            local list = panel._zedHiddenBtns
            if not list then list = {}; panel._zedHiddenBtns = list end
            local has = false
            for _, x in ipairs(list) do if x == b then has = true; break end end
            if not has then list[#list + 1] = b end
        elseif not b._zedBoxed then
            return nil
        end
    end
    t.icon = not t.tex and (t.glyph or ICON) or nil
    return t
end

function SB.add(key)
    if added[key] then return end
    added[key] = true
    ZeD.Belt.addBox("side:" .. key, {
        state = function(p, pn) return state(key, pn) end,
        hint = function(t) return t.name end,
        menu = function(pn, t) SB.press(t); return nil end,
    })
end

--- Looks whether any mod works on the column, and at what is on it.
function SB.check()
    local pd = getPlayerData(0)
    local panel = pd and pd.equipped
    if not SB.on and not SB.anyMod() then
        -- (a mod's hook may sit under another's, out of sight: its button tells)
        local _, order = SB.read(panel)
        if #order == 0 then return false end
    end
    if not SB.on and Events.EveryOneMinute then
        -- (a button a mod puts on later, with no box yet to ask for it)
        Events.EveryOneMinute.Add(function() pcall(SB.check) end)
    end
    SB.on = true
    if panel then look(panel) end
    return true
end

local n = 0
local function early()
    n = n + 1
    if n ~= 60 and n ~= 600 then return end
    local ok, err = pcall(SB.check)
    if not ok then once("looking", err) end
    if n >= 600 then Events.OnTick.Remove(early) end
end
if Events and Events.OnGameStart then
    Events.OnGameStart.Add(function()
        n = 0
        now, lookedAt, lookedPanel, taken, modList = {}, nil, nil, {}, nil
        Events.OnTick.Remove(early)
        Events.OnTick.Add(early)
    end)
end

return SB
