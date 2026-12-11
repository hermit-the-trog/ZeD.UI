-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuModLooks.lua
-- ============================================================================
-- OTHER MODS' OWN CONTROLS IN CHARACTER CREATION (client; Dec 11 2026, 1.2)
-- ZeD's looks page lists the game's creation controls as its own rows; the
-- game's screen stays out of sight. A mod that adds a button, a choice list or
-- a tick box to that screen's body panel (VSGirlBodyAdultsToys' bust size
-- buttons) was lost. Here the panel's controls whose handler is in a mod's
-- file (ZeD.StepAside.ownerOfFn) and that are showing on the game's screen
-- become rows of the looks page, after the body rows: a button a row each, the
-- label beside it on the game's screen (the same height on the panel) on the
-- first. A control already one of ZeD's rows, or one the game's screen names
-- (its own, even with a mod's handler), is not listed. The rows run
-- the mod's own handler, as a click on the game's screen does.
-- Read again every READ_MS, not every frame. A mod that adds its controls only
-- when the game's own screen is shown (in its setVisible) is not reached: ZeD
-- never shows that screen.
-- Test: ZeDUI/tools/qa/creation_mod_controls_sim.lua
-- ============================================================================

require "ZeD/ZeD_StepAside"

ZeD = ZeD or {}
ZeD.ModLooks = ZeD.ModLooks or {}
local ML = ZeD.ModLooks

local READ_MS = 1000
local DEPTH = 3
local KINDS = { ISButton = "button", ISComboBox = "combo", ISTickBox = "tick" }
-- panels of the creation screen a ZeD support file already lists its own way (ModSupport/SPNCC.lua)
ML.LEAVE_OUT = { "characterCustomisationPanel" }

local kept = { at = nil, v = nil, list = {} }

local function handlerOf(el, kind)
    if kind == "button" then return el.onclick end
    if kind == "combo" then return el.onChange end
    return el.changeOptionMethod
end

local function isMod(fn)
    if type(fn) ~= "function" then return false end
    local ok, m = pcall(ZeD.StepAside.ownerOfFn, fn)
    return ok and m ~= nil
end

local function showing(el)
    local ok, v = pcall(el.isVisible, el)
    return ok and v == true
end

-- the words of the label on the panel at this height, or ""
local function labelAt(panel, y)
    for _, ch in ipairs(panel.childrenInOrder or {}) do
        if ch.Type == "ISLabel" and showing(ch) and math.abs((ch:getY() or 0) - y) <= 2 then
            return (tostring(ch.name or ""):gsub(":%s*$", ""))
        end
    end
    return ""
end

local function walk(panel, el, rowY, depth, out, skip)
    for _, ch in ipairs(el.childrenInOrder or {}) do
        if showing(ch) and not skip[ch] then
            local y = rowY or ch:getY()
            local kind = KINDS[ch.Type]
            if kind then
                if isMod(handlerOf(ch, kind)) then out[#out + 1] = { kind = kind, control = ch, y = y } end
            elseif depth < DEPTH then
                walk(panel, ch, y, depth + 1, out, skip)
            end
        end
    end
end

local function scan(v)
    local panel = v.characterPanel
    local out = {}
    if not panel then return out end
    local skip = {}
    for _, k in ipairs(ML.LEAVE_OUT) do if v[k] then skip[v[k]] = true end end
    -- the game's own named controls (v.skinColorButton...) are never a mod's, even with their handler wrapped
    for _, c in pairs(v) do if type(c) == "table" and KINDS[c.Type] then skip[c] = true end end
    walk(panel, panel, nil, 1, out, skip)
    local lastY = nil
    for _, e in ipairs(out) do
        e.label = (e.y ~= lastY) and labelAt(panel, e.y) or ""
        lastY = e.y
    end
    return out
end

--- Add the mods' controls to the looks rows, after index at (the body rows); none already in rows.
function ML.insert(v, rows, at)
    if not v then return end
    local now = getTimestampMs()
    if kept.v ~= v or not kept.at or now - kept.at >= READ_MS or now < kept.at then
        local ok, list = pcall(scan, v)
        kept.v, kept.at, kept.list = v, now, ok and list or {}
        if not ok and not kept.said then kept.said = true; print("[ZeD] ModLooks: " .. tostring(list)) end
    end
    if #kept.list == 0 then return end
    local used = {}
    for _, r in ipairs(rows) do if r.control then used[r.control] = true end end
    local n = at
    for _, e in ipairs(kept.list) do
        if not used[e.control] and showing(e.control) then
            n = n + 1
            table.insert(rows, n, { kind = e.kind, label = e.label, control = e.control })
        end
    end
end
