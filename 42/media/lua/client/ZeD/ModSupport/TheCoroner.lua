-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TheCoroner.lua
-- ============================================================================
-- THE CORONER'S WINDOWS AS ZeD WINDOWS (punch 302, the full job; the director, Dec 8 2026: "The full job", then
-- the mockup ZeDUI/mockups/zed_coroner_v1.html and "Build it as shown"). Client.
--
-- The Coroner: Autopsy (Workshop 3838129476, mod id thecoroner, by Amenophis; read from its 1.0.11 code) opens two
-- windows of its own from its timed actions: the external examination (TCA_ExamUI: a body to test, findings, a
-- timeline to set the time of death on) and the autopsy (TCA_AutopsyUI: a cutting game on the opened body). Both are
-- plain ISPanels in the game's look, mouse only, with no close box.
--
-- How ZeD takes them over (the DJ booth's way, LifestyleHobbies_DJ.lua): the mod's panel is still the one doing the
-- work. Its timed actions open it, watch its `finished` and read its `collectResult`, untouched. ZeD wraps the
-- class's methods:
--   initialise     after the mod's own, the window is laid out in ZeD's units, and the fields the mod's own rules
--                  read are set to it (the body view, the notes, the timeline's bar), so its hit tests, its 3D body
--                  and its markers work on the new layout.
--   createChildren the mod's buttons and its cause list stay, hidden; ZeD's keycaps call their handlers.
--   prerender / render   ZeD draws the frame and the words with its own parts; the body view, its layers and the
--                  drawn tools are the mod's own drawing.
--   the mouse      the close box, the tabs, the cause list and the keycaps are ZeD's; the rest goes to the mod.
--   the pad        a stand-in pointer: while the pad drives, the panel's getMouseX / getMouseY read it, so every
--                  rule (a hold, a pull, the cut's speed, the shaking hand) is the mod's own.
-- Decided as each window opens: safe mode (windows) gives the mod's own window back on the next one.
-- ============================================================================

local MOD_ID = "thecoroner"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local C = ZeD.ModSupport.Coroner or {}
ZeD.ModSupport.Coroner = C

-- the pad's stand-in pointer, away from everything while the pad is on a keycap or the timeline
local OFF = -10000

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function px(n) return (ZeD.T and ZeD.T.px) and ZeD.T.px(n) or n end
local function fh(f) return ZeD.TM and ZeD.TM:getFontHeight(f) or 16 end
local function tw(f, s) return ZeD.TM and ZeD.TM:MeasureStringX(f, s) or 0 end
local function nowMs() return getTimestampMs and getTimestampMs() or 0 end
local function uiSound(name) pcall(function() getSoundManager():playUISound(name) end) end
local function clamp(v, lo, hi) if v < lo then return lo end if v > hi then return hi end return v end

--- Is ZeD looking after The Coroner's windows? (Safe mode for windows hands them back to the mod.)
function C.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return ZeD.T ~= nil and ZeD.Molecules ~= nil and ZeD.Atoms ~= nil
end

-- ---------------------------------------------------------------------------
-- THE PAD
-- ---------------------------------------------------------------------------
local function playerNumOf(ui)
    local chr = ui.character
    local ok, pn = pcall(function() return chr:getPlayerNum() end)
    if ok and type(pn) == "number" and pn >= 0 then return pn end
    return 0
end
C.playerNumOf = playerNumOf

local function padOf(pn)
    return JoypadState and JoypadState.players and JoypadState.players[pn + 1] or nil
end

--- Does the window hold its player's pad? (QA's stand-in counts: C.qaPad)
function C.hasPad(ui)
    if C.qaPad == true then return true end
    local jd = padOf(playerNumOf(ui))
    return jd ~= nil and jd.focus == ui
end

--- The pad's id, for its held buttons and its sticks (nil without one).
local function padId(ui)
    local jd = padOf(playerNumOf(ui))
    return jd and jd.id or nil
end

--- Is A held down? (QA's stand-in: C.qaHeld)
function C.aHeld(ui)
    if C.qaPad == true then return C.qaHeld == true end
    local id = padId(ui)
    if not (id and JoypadButton and JoypadButton.A) then return false end
    local ok, r = pcall(function() return JoypadButton.A:isDown(id) end)
    return ok and r == true
end

--- The left stick, -1 to 1 each way (down and right positive), with its dead middle taken out.
-- (QA's stand-in: C.qaStick = { x, y })
C.DEAD = 0.18
function C.stick(ui)
    local x, y = 0, 0
    if C.qaPad == true then
        local s = C.qaStick
        if s then x, y = s[1] or 0, s[2] or 0 end
    else
        local id = padId(ui)
        if id then
            local ok, ax, ay = pcall(function() return getJoypadMovementAxisX(id), getJoypadMovementAxisY(id) end)
            if ok then x, y = ax or 0, ay or 0 end
        end
    end
    local m = math.sqrt(x * x + y * y)
    if m < C.DEAD then return 0, 0 end
    -- (what is past the dead middle, spread back over 0 to 1)
    local k = math.min(1, (m - C.DEAD) / (1 - C.DEAD)) / m
    return x * k, y * k
end

--- The pad goes to the window when a pad player's window comes up.
function C.takePad(ui)
    if ui._zedPadInit then return end
    ui._zedPadInit = true
    local pn = playerNumOf(ui)
    if padOf(pn) and setJoypadFocus then setJoypadFocus(pn, ui) end
end

--- The pad goes back to the character when the window goes.
function C.releasePad(ui)
    local pn = playerNumOf(ui)
    local jd = padOf(pn)
    if jd and jd.focus == ui and setJoypadFocus then setJoypadFocus(pn, nil) end
end

-- the nearest stop in a direction: first the ones in line with it, the closest; else centre to centre with straight
-- lines preferred (the DJ booth's walk)
local function nearest(stops, cur, dx, dy)
    if not cur then return nil end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore, line, lineAlong, lineAcross = nil, nil, nil, nil, nil
    for i, h in ipairs(stops or {}) do
        if h ~= cur then
            local hx, hy = h.x + h.w / 2, h.y + h.h / 2
            local along = (hx - cx) * dx + (hy - cy) * dy
            local across = math.abs((hx - cx) * dy) + math.abs((hy - cy) * dx)
            if along > 2 then
                local ov
                if dx ~= 0 then ov = math.min(cur.y + cur.h, h.y + h.h) - math.max(cur.y, h.y)
                else ov = math.min(cur.x + cur.w, h.x + h.w) - math.max(cur.x, h.x) end
                if ov > 0 and (not lineAlong or along < lineAlong or (along == lineAlong and across < lineAcross)) then
                    line, lineAlong, lineAcross = i, along, across
                end
                local score = along + across * 2.5
                if not bestScore or score < bestScore then best, bestScore = i, score end
            end
        end
    end
    return line or best
end
C.nearest = nearest

local _fo = {}
local function focusOpts(ui) _fo.win, _fo.pad, _fo.focused = ui, true, true; return _fo end

--- The pad's prompts' words: the help line's own face (the footers' micro face could not be read at 1280x800: QA,
--- Dec 8 2026).
function C.promptFont() return ZeD.T.fontF2 end

--- One line of the help band: the height the pad's prompts are drawn at in every band, the exam's and the autopsy's
--- two-line one alike, so their glyphs stay the same size (QA, Dec 8 2026: they grew blocky in the taller band).
function C.promptH() return math.max(px(22), fh(ZeD.T.fontF2) + px(6)) end

-- (a panel that draws nothing: drawGlyphPrompts run on it only measures, the ZeD_Wheel way)
local NOP = { drawRectBorder = function() end, drawText = function() end, drawRect = function() end,
    drawTextureScaled = function() end, drawTextureScaledAspect = function() end, drawRectBorderStatic = function() end }

--- The room the pad's prompts take in a band h tall (drawGlyphPrompts itself, measuring: its pictures of the pad's
--- buttons, the words, the gaps).
function C.promptsW(list, h)
    local M = ZeD.Molecules
    local ok, right = pcall(M.drawGlyphPrompts, NOP, 0, 0, h, list, C.promptFont())
    if ok and type(right) == "number" then return right end
    -- (a fallback: a box and the words each)
    local T = ZeD.T
    local f = C.promptFont()
    local w = 0
    for _, p in ipairs(list or {}) do
        w = w + math.max(h - px(4), tw(f, tostring(p.glyph or "")) + px(4)) + px(3) + tw(f, tostring(p.label or "")) + T.sp.sm * 2
    end
    return w
end

-- ---------------------------------------------------------------------------
-- ZeD'S OWN WORDS (the rest are the mod's)
-- ---------------------------------------------------------------------------
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_TCA_TestsDone = "%1 of %2 tests done",
        UI_ZeD_TCA_RegionsLeft = "%1 regions not inspected yet.",
        UI_ZeD_TCA_RegionsLeftOne = "%1 region not inspected yet.",
        UI_ZeD_TCA_TimeOfDeath = "Time of death",
        UI_ZeD_TCA_CauseOfDeath = "Cause of death",
        UI_ZeD_TCA_PadHold = "hold A until the ring fills",
        UI_ZeD_TCA_PadPullDown = "hold A and push the stick down",
        UI_ZeD_TCA_PadPullUp = "hold A and push the stick up",
        UI_ZeD_TCA_PadBar = "Left and right move the handle; A switches to the other handle",
        UI_ZeD_TCA_PadBarDone = "Your estimate is given",
        UI_ZeD_TCA_Examine = "Examine",
        UI_ZeD_TCA_Tabs = "Tabs",
        UI_ZeD_TCA_Move = "Move",
        UI_ZeD_TCA_OtherHandle = "Other handle",
        UI_ZeD_TCA_Kept = "Progress is kept: stop any time and come back.",
        UI_ZeD_TCA_Tool = "Tool",
        UI_ZeD_TCA_Hand = "Hand",
        UI_ZeD_TCA_Steer = "Steer",
        UI_ZeD_TCA_Press = "Press",
        UI_ZeD_TCA_StepIncision = "Incision",
        UI_ZeD_TCA_StepOpen = "Open the chest",
        UI_ZeD_TCA_StepRibs = "Ribs",
        UI_ZeD_TCA_StepPlate = "Chest plate",
        UI_ZeD_TCA_StepOrgans = "Organs",
        UI_ZeD_TCA_PadIncision = "Hold A on the dot, steer with the left stick",
        UI_ZeD_TCA_PadOpen = "Hold A on the edge, push the stick outward",
        UI_ZeD_TCA_PadRibsSaw = "Hold A on a marker, move the stick up and down",
        UI_ZeD_TCA_PadRibsHold = "Hold A on a marker and keep the stick still",
        UI_ZeD_TCA_PadPlate = "Hold A on the plate, pull the stick away",
        UI_ZeD_TCA_PadAttach = "Hold A on the marker, follow the dots with the stick",
        UI_ZeD_TCA_PadExtract = "Hold A on the organ, pull the stick away",
        UI_ZeD_TCA_Section = "The Coroner",
        UI_ZeD_TCA_ToStart = "Go to the start",
    })
end

-- ===========================================================================
-- THE EXAMINATION (TCA_ExamUI)
-- ===========================================================================
local X = {}
C.Exam = X

X.VIEW_W, X.VIEW_H = 300, 470     -- (the mockup's body view, design units; the mod's 300 by its window's room)
X.PAD = 10
X.SIDE_MIN, X.SIDE_MAX = 300, 520
X.BAR_IN = 40                     -- (the timeline's ends, in from the window's edges)
X.THUMB_W, X.THUMB_H = 10, 18
X.BAR_STEP = 0.01                 -- (a D-pad press moves a handle this much of the bar)
X.BAR_SPEED = 0.35                -- (the stick at full tilt: this much of the bar a second)

local function ExamUI() return TCA_ExamUI end

--- The tests the Findings tab counts: the mod's seven, less any it can't do on this body.
function X.findingIds(ui)
    local out = {}
    for _, id in ipairs(ExamUI().ORDER) do
        if not (ui.noMarker and ui.noMarker[id]) and not (ui.hiddenZones and ui.hiddenZones[id]) then out[#out + 1] = id end
    end
    return out
end

--- The regions the Wounds tab counts: the mod's seventeen, less missing limbs.
function X.regionIds(ui)
    local out = {}
    local W = TCA and TCA.Wounds
    for _, id in ipairs((W and W.REGION_ORDER) or {}) do
        if not (ui.hiddenZones and ui.hiddenZones[id]) then out[#out + 1] = id end
    end
    return out
end

local function countDone(ui, ids)
    local n = 0
    for _, id in ipairs(ids) do if ui.done and ui.done[id] then n = n + 1 end end
    return n
end
X.countDone = countDone

--- The cheat sheet's chapters known, and how many there are.
function X.guideCount(ui)
    local K = TCA and TCA.Knowledge
    if not (K and K.TIERS) then return 0, 0 end
    local n = 0
    for _, tier in ipairs(K.TIERS) do
        local ok, known = pcall(K.hasTier, ui.character, tier)
        if ok and known then n = n + 1 end
    end
    return n, #K.TIERS
end

--- The three tabs: mode, words, count.
function X.tabs(ui)
    local f = X.findingIds(ui)
    local r = X.regionIds(ui)
    local g, gn = X.guideCount(ui)
    return {
        { mode = "notes", text = getText("IGUI_TCA_ExamNotes"), n = countDone(ui, f) .. "/" .. #f },
        { mode = "wounds", text = getText("IGUI_TCA_ExamWounds"), n = countDone(ui, r) .. "/" .. #r },
        { mode = "guide", text = getText("IGUI_TCA_ExamGuide"), n = g .. "/" .. gn },
    }
end

-- ---------------------------------------------------------------------------
-- LAYOUT: in ZeD's units, sized to the screen (a small screen gets a smaller body view, never a window past its
-- edges); the mod's own fields set to it
-- ---------------------------------------------------------------------------
function X.layout(ui)
    local T, M = ZeD.T, ZeD.Molecules
    local core = getCore()
    local sw, sh = core:getScreenWidth(), core:getScreenHeight()
    local pad = px(X.PAD)
    local tb = T.titleBarH
    local f1, f2 = T.fontF1, T.fontF2
    -- the mod's radii and holds read k (its own scale); its words are drawn by ZeD, in ZeD's faces
    ui.k = px(100) / 100
    ui.fontSmall, ui.fontMedium = f2, T.fontF3
    ui.smallH, ui.mediumH = fh(f2), fh(T.fontF3)
    ui.titleH = ui.mediumH
    -- under the body: the timeline (its line, the track, the ticks' names), the help band, the keycaps' band
    local tlH = fh(f2) + px(10) + px(8) + px(6) + fh(f1) + px(4)
    local helpH = C.promptH()
    local bandH = M.bandH()
    local fixedH = tb + pad + 2 + pad + tlH + helpH + bandH
    local viewH = clamp(math.floor(sh * 0.94) - fixedH, px(260), px(X.VIEW_H))
    local viewW = math.floor(viewH * X.VIEW_W / X.VIEW_H)
    local sideW = clamp(math.floor(sw * 0.96) - (pad + viewW + 2 + pad + pad), px(X.SIDE_MIN), px(X.SIDE_MAX))
    local W = pad + viewW + 2 + pad + sideW + pad
    local H = fixedH + viewH
    ui._zedL = { pad = pad, tb = tb, tlH = tlH, helpH = helpH, bandH = bandH, sideW = sideW }
    -- the body view (inside its 1u frame)
    ui.viewX, ui.viewY, ui.viewW, ui.viewH = pad + 1, tb + pad + 1, viewW, viewH
    -- the side: tabs over the list (the mod's notes box)
    ui.notesX, ui.notesY, ui.notesW, ui.notesH = pad + viewW + 2 + pad, tb + pad, sideW, viewH + 2
    -- the cause of death: its heading, its list and keycap, and a gap
    ui.comboH = T.buttonH
    ui.causeH = fh(f1) + px(4) + T.buttonH + px(10)
    -- the timeline: its line, then the track
    ui.rangeY = tb + pad + viewH + 2 + pad
    ui.barH = px(8)
    ui.barY = ui.rangeY + fh(f2) + px(10)
    ui.barX1, ui.barX2 = px(X.BAR_IN), W - px(X.BAR_IN)
    ui.buttonH = T.buttonH
    ui:setWidth(W)
    ui:setHeight(H)
    ui:setX(math.floor((sw - W) / 2))
    ui:setY(math.floor((sh - H) / 2))
    ui:setView(ExamUI().VIEW)
    -- ZeD draws the window's surfaces
    ui.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    ui.borderColor = { r = 0, g = 0, b = 0, a = 0 }
end

--- The list's top (under the tabs) and its height (above the cause of death on the Wounds tab).
function X.listTop(ui) return ui.notesY + ZeD.T.tabH + px(6) end
function X.listH(ui)
    local h = ui.notesY + ui.notesH - X.listTop(ui) - px(4)
    if ui.mode == "wounds" then h = h - ui.causeH end
    return h
end

-- the mod's children ZeD's keycaps stand in for: hidden while ZeD draws the window
local KIDS = { "closeButton", "concludeButton", "guideButton", "woundsButton", "causeButton", "causeCombo", "editButton" }
function X.hideKids(ui)
    for _, k in ipairs(KIDS) do
        local c = ui[k]
        if c and c.setVisible and (not c.getIsVisible or c:getIsVisible()) then c:setVisible(false) end
    end
end

-- ---------------------------------------------------------------------------
-- THE CAUSE OF DEATH: the mod's list, picked by ZeD's pop-up (the game's menu) or by left and right on the pad
-- ---------------------------------------------------------------------------
function X.causeCount(ui)
    local cb = ui.causeCombo
    return (cb and cb.options) and #cb.options or 0
end
function X.causeText(ui)
    local cb = ui.causeCombo
    if not cb then return "" end
    local o = cb.options and cb.options[cb.selected or 1]
    if type(o) == "table" then return tostring(o.text or "") end
    return tostring(o or "")
end
function X.stepCause(ui, d)
    local n = X.causeCount(ui)
    if n == 0 then return end
    local cb = ui.causeCombo
    local s = (cb.selected or 1) + d
    if s > n then s = 1 elseif s < 1 then s = n end
    cb.selected = s
    uiSound("UISelectListItem")
end
function X.pickCause(ui, i) if ui.causeCombo then ui.causeCombo.selected = i end end
function X.openCauseMenu(ui, r)
    local pn = playerNumOf(ui)
    if not (ISContextMenu and ISContextMenu.get) then X.stepCause(ui, 1); return end
    local menu = ISContextMenu.get(pn, ui:getAbsoluteX() + r.x, ui:getAbsoluteY() + r.y + r.h)
    local cb = ui.causeCombo
    for i, o in ipairs((cb and cb.options) or {}) do
        local t = type(o) == "table" and o.text or o
        menu:addOption(tostring(t), ui, X.pickCause, i)
    end
end

-- ---------------------------------------------------------------------------
-- WHAT THE HELP BAND SAYS
-- ---------------------------------------------------------------------------
--- The pad's words for a test: a hold, or a pull down (the jaw) or up (an arm or a leg).
function X.padHint(ui, id)
    if ui:isPull(id) then
        if id == "jaw" then return tr("UI_ZeD_TCA_PadPullDown") end
        return tr("UI_ZeD_TCA_PadPullUp")
    end
    return tr("UI_ZeD_TCA_PadHold")
end

--- The help band's line: a name (in the accent; nil for none), the words, their color.
function X.help(ui)
    local T = ZeD.T
    local zone = ui:getHoverZone()
    local pad = C.hasPad(ui)
    if zone == "temp" and not ui.hasThermometer then return nil, getText("IGUI_TCA_ExamNeedThermo"), T.danger end
    if zone then
        local name = ui:getZoneLabel(zone)
        if not ui.press and ui.done[zone] and ui.texts[zone] then
            local t = ui.texts[zone]
            local age = ui:getObservationAge(zone)
            if age then t = t .. " " .. getText("IGUI_TCA_ExamObservedAgo", TCA.Exam.formatHours(age)) end
            return name, t, T.text
        end
        return name, pad and X.padHint(ui, zone) or ui:getZoneHint(zone), T.text
    end
    if nowMs() - (ui.warnTime or 0) < ExamUI().WARN_MS then return nil, getText("IGUI_TCA_ExamNeedThermo"), T.danger end
    local f = pad and X.focused(ui)
    if f and f.kind == "bar" then
        return tr("UI_ZeD_TCA_TimeOfDeath"), ui.result and tr("UI_ZeD_TCA_PadBarDone") or tr("UI_ZeD_TCA_PadBar"), T.text
    end
    return nil, getText("IGUI_TCA_ExamInstr"), T.textDim
end

--- The pad's prompts at the right of the help band, for what it is on.
function X.prompts(ui)
    local f = X.focused(ui)
    local out = {}
    if f then
        if f.kind == "zone" then out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Hold", tr("UI_ZeD_TCA_Examine")) }
        elseif f.kind == "bar" and not ui.result then
            out[#out + 1] = { glyph = "<>", label = tr("UI_ZeD_TCA_Move") }
            out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_TCA_OtherHandle") }
        elseif f.kind == "combo" then out[#out + 1] = { glyph = "<>", label = tr("UI_ZeD_TCA_CauseOfDeath") }
        elseif f.kind == "btn" then out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_TCA_Press") } end
    end
    out[#out + 1] = { glyph = "Y", label = tr("UI_ZeD_TCA_Tabs") }
    out[#out + 1] = { glyph = "B", label = getText("IGUI_TCA_ExamClose") }
    return out
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
--- The findings, wounds or cheat sheet, in ZeD's words (the mod's text): returns the height drawn.
function X.drawContent(ui, x, y, maxW)
    local T, A = ZeD.T, ZeD.Atoms
    local f1, f2 = T.fontF1, T.fontF2
    local h1, h2 = fh(f1), fh(f2)
    local startY = y
    local function lines(text, lx, ly, w, c, f)
        for _, s in ipairs(A.wrapText(text, f or f2, w) or {}) do
            ui:drawText(s, lx, ly, c.r, c.g, c.b, c.a or 1, f or f2)
            ly = ly + ((f == f1) and h1 or h2)
        end
        return ly
    end
    if ui.mode == "guide" then
        local K = TCA and TCA.Knowledge
        for t, tier in ipairs((K and K.TIERS) or {}) do
            local okK, known = pcall(K.hasTier, ui.character, tier)
            known = okK and known
            local title = getText("IGUI_TCA_ExamGuideTier" .. tostring(t))
            y = lines(title, x, y, maxW, known and T.textHead or T.textDim, f1) + px(4)
            if known then
                for _, index in ipairs(tier.lines or {}) do
                    y = lines(getText("IGUI_TCA_ExamGuide" .. tostring(index)), x + px(8), y, maxW - px(8), T.text) + px(4)
                end
            else
                local book = getItemNameFromFullType and getItemNameFromFullType(tier.book) or tostring(tier.book)
                y = lines(getText("IGUI_TCA_ExamGuideLocked", book, tier.level), x + px(8), y, maxW - px(8), T.textDim) + px(4)
            end
            y = y + px(6)
        end
        return y - startY
    end
    local hover = ui:getHoverZone()
    local wounds = ui.mode == "wounds"
    if wounds and ui:hasFoundBite() then
        local key = "IGUI_TCA_WoundBiteWarningSafe"
        if TCA_OrganFood and TCA_OrganFood.canInfect and TCA_OrganFood.canInfect() then key = "IGUI_TCA_WoundBiteWarning" end
        y = lines(getText(key), x, y, maxW, T.danger) + px(8)
    end
    local left = 0
    for _, id in ipairs(ui:getZoneIds()) do
        local text = ui.texts[id]
        if wounds and not text then
            left = left + 1
        else
            local rowY = y
            local name = ui:getZoneLabel(id)
            ui:drawText(name, x, y, T.textHead.r, T.textHead.g, T.textHead.b, T.textHead.a or 1, f1)
            y = y + h1 + px(2)
            local c = T.text
            if not text then text = getText("IGUI_TCA_ExamNotDone"); c = T.textDim end
            y = lines(text, x + px(8), y, maxW - px(8), c)
            local age = ui:getObservationAge(id)
            if age then y = lines(getText("IGUI_TCA_ExamObservedAgo", TCA.Exam.formatHours(age)), x + px(8), y, maxW - px(8), T.textDim, f1) end
            -- the row of the test the pointer or the pad is on: the library's hover wash
            if hover == id then
                local hv = T.hover
                ui:drawRect(x - px(4), rowY - px(2), maxW + px(8), y - rowY + px(4), hv.a or 0.2, hv.r, hv.g, hv.b)
            end
            y = y + px(8)
        end
    end
    if wounds and left > 0 then y = lines(tr(left == 1 and "UI_ZeD_TCA_RegionsLeftOne" or "UI_ZeD_TCA_RegionsLeft", left), x, y, maxW, T.textDim) + px(4) end
    if TCA_Client and TCA_Client.isDebug and TCA_Client.isDebug() and ui.drawDebug then y = y + ui:drawDebug(x, y, maxW) end
    return y - startY
end

--- The side: the tabs, the list (scrolled by the mod's own scroll), the cause of death on the Wounds tab.
function X.drawSide(ui, hits)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local x0, y0, w = ui.notesX, ui.notesY, ui.notesW
    local pad = C.hasPad(ui)
    -- the tabs
    local tx = x0
    for _, t in ipairs(X.tabs(ui)) do
        local label = t.text .. " " .. t.n
        local cased = A.textCase and A.textCase(label) or label
        local hot = not pad and A.mouseIn(ui, tx, y0, math.floor(tw(T.fontF2, cased) + T.sp.tabPadX * 2), T.tabH)   -- (as drawTab makes it)
        local tabW = M.drawTab(ui, tx, y0, label, ui.mode == t.mode, hot, false)
        hits[#hits + 1] = { x = tx, y = y0, w = tabW, h = T.tabH, kind = "tab", mode = t.mode }
        tx = tx + tabW - T.line(T.borderW)   -- (neighbors share one upright line: the director's pick, Dec 24 2026)
    end
    -- (no line of its own under them: the list's frame is right there)
    -- the list, in a frame
    local top, lh = X.listTop(ui), X.listH(ui)
    A.surfaceFill(ui, x0, top - px(2), w, lh + px(4), "base")
    A.frame(ui, x0, top - px(2), w, lh + px(4), T.borderS)
    local maxW = w - px(16) - ExamUI().SCROLL_W * ui.k - px(6)
    ui:setScroll(ui.scroll or 0)
    ui:setStencilRect(x0 + 1, top, w - 2, lh)
    ui.contentH = X.drawContent(ui, x0 + px(8), top + px(4) - ui.scroll, maxW) + px(8)
    ui:clearStencilRect()
    ui:setScroll(ui.scroll or 0)
    local thumb = ui:getScrollThumb()
    if thumb then
        A.drawScrollThumb(ui, thumb.x, thumb.y, thumb.w, thumb.h, ui.scrollDrag and "dragging" or nil)
    end
    -- the cause of death
    if ui.mode == "wounds" then X.drawCause(ui, hits) end
end

function X.drawCause(ui, hits)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local x = ui.notesX
    local w = ui.notesW
    local y = ui.notesY + ui.notesH - ui.causeH + px(6)
    local f1 = T.fontF1
    ui:drawText(tr("UI_ZeD_TCA_CauseOfDeath"), x, y, T.textHead.r, T.textHead.g, T.textHead.b, T.textHead.a or 1, f1)
    y = y + fh(f1) + px(4)
    if ui:canConcludeCause() then
        local label = getText("IGUI_TCA_ExamConclude")
        local bw = M.buttonW(label)
        local cw = w - bw - px(8)
        local f = C.hasPad(ui) and X.focused(ui)
        local onCombo = f and f.kind == "combo"
        local onBtn = f and f.kind == "btn" and f.id == "cause"
        if onCombo then ZeD.Focus.mark(ui, x - px(2), y - px(2), cw + px(4), T.buttonH + px(4), focusOpts(ui)) end
        M.drawPopupMenu(ui, x, y, cw, T.buttonH, X.causeText(ui), not C.hasPad(ui) and A.mouseIn(ui, x, y, cw, T.buttonH), false, false)
        hits[#hits + 1] = { x = x, y = y, w = cw, h = T.buttonH, kind = "combo" }
        local bx = x + cw + px(8)
        M.drawButton(ui, bx, y, bw, T.buttonH, label, "primary", false, nil,
            { hover = not C.hasPad(ui) and A.mouseIn(ui, bx, y, bw, T.buttonH), focus = onBtn and focusOpts(ui) or nil })
        hits[#hits + 1] = { x = bx, y = y, w = bw, h = T.buttonH, kind = "btn", id = "cause" }
        return
    end
    -- given or not to be given: the mod's line
    local W = TCA.Wounds
    local result = W.getCauseResult(ui.body, ui.observerKey)
    local text, c
    if result then
        local right = result.ok
        text = getText("IGUI_TCA_CauseGiven", getText("IGUI_TCA_Cause_" .. result.cause), getText(right and "IGUI_TCA_ExamGivenRight" or "IGUI_TCA_ExamGivenWrong"))
        c = right and T.positive or T.danger
    elseif ui.causeGiven then
        text, c = getText("IGUI_TCA_CauseGivenPending", getText("IGUI_TCA_Cause_" .. ui.causeGiven)), T.text
    else
        text, c = getText("IGUI_TCA_CauseUnknown"), T.textDim
    end
    for _, s in ipairs(A.wrapText(text, T.fontF2, w) or {}) do
        ui:drawText(s, x, y, c.r, c.g, c.b, c.a or 1, T.fontF2)
        y = y + fh(T.fontF2)
    end
end

--- The timeline: its line ("Time of death", then the range or the estimate given), ZeD's track with two handles,
--- the mod's ticks.
function X.drawTimeline(ui)
    local T, A = ZeD.T, ZeD.Atoms
    local E = TCA.Exam
    local f1, f2 = T.fontF1, T.fontF2
    local lo, hi = E.posToHours(ui.minPos), E.posToHours(ui.maxPos)
    local text = getText("IGUI_TCA_ExamRange", E.formatHours(lo), E.formatHours(hi))
    local c = T.text
    if ui.result then
        local right = ui.result.ok
        text = getText("IGUI_TCA_ExamGiven", E.formatHours(ui.result.minHours), E.formatHours(ui.result.maxHours),
            getText(right and "IGUI_TCA_ExamGivenRight" or "IGUI_TCA_ExamGivenWrong"))
        c = right and T.positive or T.danger
    elseif ui:isRangeTooWide() then
        text = text .. " " .. getText("IGUI_TCA_ExamTooWideTag")
        c = T.danger
    end
    local x1, x2 = ui.barX1, ui.barX2
    local head = tr("UI_ZeD_TCA_TimeOfDeath")
    local hy = ui.rangeY + math.floor((fh(f2) - fh(f1)) / 2)
    ui:drawText(head, x1, hy, T.textHead.r, T.textHead.g, T.textHead.b, T.textHead.a or 1, f1)
    local lx = x1 + tw(f1, head) + px(12)
    ui:drawText(A.truncateText(text, f2, x2 - lx), lx, ui.rangeY, c.r, c.g, c.b, c.a or 1, f2)
    -- the track: the well, the range in the accent (grey once given), the frame
    local by, bh = ui.barY, ui.barH
    local b = T.base
    ui:drawRect(x1, by, x2 - x1, bh, 1, b.r, b.g, b.b)
    local sx1, sx2 = ui:posToBarX(ui.minPos), ui:posToBarX(ui.maxPos)
    local fc = ui.result and T.textDim or T.accent
    ui:drawRect(sx1, by + 1, math.max(1, sx2 - sx1), bh - 2, 1, fc.r, fc.g, fc.b)
    A.frame(ui, x1, by, x2 - x1, bh, T.borderS)
    -- the ticks and their names, kept inside the window
    local ty = by + bh + px(4)
    local dc = T.textDim
    for _, hours in ipairs(E.TICKS or {}) do
        local tx = math.floor(ui:posToBarX(E.hoursToPos(hours)))
        ui:drawRect(tx, by + bh, math.max(1, T.hair or 1), px(4), dc.a or 1, dc.r, dc.g, dc.b)
        local s = E.formatHours(hours)
        local sw = tw(f1, s)
        local nx = clamp(tx - math.floor(sw / 2), px(4), ui.width - px(4) - sw)
        ui:drawText(s, nx, ty + px(2), dc.r, dc.g, dc.b, dc.a or 1, f1)
    end
    -- the handles: flat boxes in a 1u frame (the slider's thumb), the one the pad moves in the accent
    local th, tW = px(X.THUMB_H), px(X.THUMB_W)
    local f = C.hasPad(ui) and X.focused(ui)
    local onBar = f and f.kind == "bar"
    for _, which in ipairs({ "min", "max" }) do
        local hx = (which == "min") and sx1 or sx2
        local lit = (ui.dragHandle == which) or (onBar and (ui._zedHandle or "min") == which and not ui.result)
        local tc = lit and T.accentBright or T.surf4
        if ui.result then tc = T.surf3 end
        local hx0 = math.floor(hx - tW / 2)
        local hy0 = by + math.floor((bh - th) / 2)
        ui:drawRect(hx0, hy0, tW, th, 1, tc.r, tc.g, tc.b)
        A.frame(ui, hx0, hy0, tW, th, T.borderS)
    end
    if onBar then
        ZeD.Focus.mark(ui, x1 - px(4), by - px(8), x2 - x1 + px(8), bh + px(16), focusOpts(ui))
    end
end

--- The help band: the test's name in the accent, then its words; the pad's prompts at the right.
function X.drawHelp(ui, y, h)
    local name, text, c = X.help(ui)
    C.drawHelpBand(ui, y, h, C.hasPad(ui) and X.prompts(ui) or nil, name, text, c)
end

--- A help band across the window at y, h tall: a name in the accent (or none), words in c, the pad's prompts at the
--- right (nil without the pad).
function C.drawHelpBand(ui, y, h, list, name, text, c)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local w = ui.width
    A.surfaceFill(ui, 0, y, w, h, "surf2")
    A.drawDividerH(ui, 0, y, w, true)
    local x = px(10)
    local maxX = w - px(10)
    if list then
        -- (the prompts at the right: the room they need is kept; the words take what is left. They are drawn one
        -- line tall, centred, in a taller band too: the glyphs grow with the height they are given)
        local h1 = math.min(h, C.promptH())
        local px0 = math.max(x, maxX - C.promptsW(list, h1))
        M.drawGlyphPrompts(ui, px0, y + math.floor((h - h1) / 2), h1, list, C.promptFont())
        maxX = px0 - px(10)
    end
    c = c or T.text
    local f2 = T.fontF2
    local ty = y + math.floor((h - fh(f2)) / 2)
    if name and name ~= "" then
        local f3 = T.fontF3
        local ac = T.accentBright or T.accent
        local s = A.truncateText(name, f3, maxX - x)
        ui:drawText(s, x, y + math.floor((h - fh(f3)) / 2), ac.r, ac.g, ac.b, ac.a or 1, f3)
        x = x + tw(f3, s) + px(10)
    end
    if text and maxX > x then
        -- the words on one line, or wrapped onto as many as the band holds (the autopsy's band holds two), the last
        -- cut with "..." only when even those are not enough
        local lh = fh(f2)
        local room = math.max(1, math.floor((h - px(4)) / lh))
        local list = (room > 1) and A.wrapText(text, f2, maxX - x) or nil
        if list and #list > 1 then
            local n = math.min(room, #list)
            local top = y + math.floor((h - n * lh) / 2)
            for i = 1, n do
                local s = list[i]
                if i == n and #list > n then
                    -- (the rest joined onto the last line, then cut)
                    local rest = {}
                    for j = n, #list do rest[#rest + 1] = list[j] end
                    s = table.concat(rest, " ")
                end
                ui:drawText(A.truncateText(s, f2, maxX - x), x, top + (i - 1) * lh, c.r, c.g, c.b, c.a or 1, f2)
            end
        else
            ui:drawText(A.truncateText(text, f2, maxX - x), x, ty, c.r, c.g, c.b, c.a or 1, f2)
        end
    end
end

--- The window: ZeD's surface, title bar and close box, the body view's well, the side, the timeline, the help band,
--- the keycaps' band. (prerender: the mod's 3D body, a child, draws over the well after it.)
function X.prerender(ui)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local L = ui._zedL
    local w, h = ui.width, ui.height
    local hits = ui._zedHitsNext or {}
    for i = #hits, 1, -1 do hits[i] = nil end
    X.hideKids(ui)
    A.surfaceFill(ui, 0, 0, w, h, "surf1")
    M.drawWindowTitleBar(ui, 0, 0, w, getText("IGUI_TCA_ExamTitle"))
    -- the close box, where every ZeD window has it
    local cbx, cby = T.sp.sm, math.floor((T.titleBarH - T.closeBoxSz) / 2)
    ui._zedClose = A.closeBoxRect(cbx, cby, ui._zedClose)
    local overClose = A.inCloseBox(ui._zedClose, ui:getMouseX(), ui:getMouseY()) and not C.hasPad(ui)
    A.drawCloseBox(ui, cbx, cby, T.closeBoxSz, overClose)
    -- the body view's well and frame (the mod's own body drawing when it has no 3D model)
    local b = T.base
    ui:drawRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH, 1, b.r, b.g, b.b)
    A.frame(ui, ui.viewX - 1, ui.viewY - 1, ui.viewW + 2, ui.viewH + 2, T.borderS)
    if not ui.model and TCA_BodyRenderer then
        ui:setStencilRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH)
        TCA_BodyRenderer.drawBody(ui, false)
        ui:clearStencilRect()
    end
    X.drawSide(ui, hits)
    X.drawTimeline(ui)
    X.drawHelp(ui, h - L.bandH - L.helpH, L.helpH)
    -- the keycaps: Close, Conclude (the default; dim while the range is too wide or once given)
    local f = C.hasPad(ui) and X.focused(ui)
    local finds = X.findingIds(ui)
    local canConclude = not ui.result and not ui:isRangeTooWide()
    local spec = ui._zedBand or { buttons = { {}, {} } }
    ui._zedBand = spec
    local bc, bk = spec.buttons[1], spec.buttons[2]
    bc.label, bc.id, bc.variant, bc.disabled = getText("IGUI_TCA_ExamClose"), "close", "default", false
    bc.focus = (f and f.kind == "btn" and f.id == "close") and focusOpts(ui) or nil
    bk.label, bk.id, bk.variant, bk.disabled = getText("IGUI_TCA_ExamConclude"), "conclude", "primary", not canConclude
    bk.focus = (f and f.kind == "btn" and f.id == "conclude") and focusOpts(ui) or nil
    if C.hasPad(ui) then bc.hover, bk.hover = false, false else bc.hover, bk.hover = nil, nil end
    spec.status = spec.status or {}
    spec.status.text = tr("UI_ZeD_TCA_TestsDone", countDone(ui, finds), #finds)
    spec.status.color = (countDone(ui, finds) >= #finds and #finds > 0) and T.positive or nil
    local _, out = M.drawBand(ui, 0, h - L.bandH, w, spec)
    for i, r in ipairs(out.buttons or {}) do
        hits[#hits + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, kind = "btn", id = r.id or (i == 1 and "close" or "conclude") }
    end
    -- (the hits drawn this frame are the ones the mouse and the pad read)
    ui._zedHitsNext = ui._zedHits
    ui._zedHits = hits
end

--- Over the children: the mod's markers (in ZeD's colors), its press and its blanching patch, in the view; the
--- view's frame; the pad's mark and the window's frame.
function X.render(ui)
    local T, A = ZeD.T, ZeD.Atoms
    ui:setStencilRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH)
    ui:drawLivorPatch()
    ui:drawZones()
    ui:drawPress()
    if ui.drawEditLabels then ui:drawEditLabels() end
    ui:clearStencilRect()
    A.frame(ui, ui.viewX - 1, ui.viewY - 1, ui.viewW + 2, ui.viewH + 2, T.borderS)
    local f = C.hasPad(ui) and X.focused(ui)
    if f and f.kind == "zone" and not ui.press then
        ZeD.Focus.mark(ui, f.x, f.y, f.w, f.h, focusOpts(ui))
    end
    A.frame(ui, 0, 0, ui.width, ui.height, T.borderS, nil, T.line and T.line(T.borderW or 1) or nil)
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(ui, ui) end
end

--- A marker's colors: the accent while it waits (no pulsing), grey once done, the danger color with no thermometer.
function X.zoneColor(ui, id, hovered)
    local T = ZeD.T
    if id == "temp" and not ui.hasThermometer then return T.danger, 0.6 end
    if ui.done[id] then
        local d = T.textDim
        return d, hovered and 1 or 0.7
    end
    if hovered then return T.accentBright or T.accent, 1 end
    return T.accent, 1
end

--- The press: the mod's own (the thermometer, the pulled chin or hand), its ring filling in the accent.
function X.drawPress(ui)
    local press = ui.press
    if not press then return end
    local T = ZeD.T
    local E = ExamUI()
    local ac = T.accentBright or T.accent
    local k = ui.k
    if ui:isPull(press.zone) then
        local zx, zy = ui:getZoneScreen(press.zone)
        local resist = 1 - E.RIGOR_RESIST * (ui.values[press.zone] or 0)
        local moved = press.pull * resist
        local py = zy + moved
        if press.zone == "arm" then py = zy - moved end
        local mx, my = ui:getMouseX(), ui:getMouseY()
        local tension = 0
        if press.pull > 0.5 then tension = clamp((press.pull - moved) / press.pull, 0, 1) end
        ui:thickLineScreen(zx, py, mx, my, 2 * k, T.warning, 0.3 + 0.6 * tension)
        ui:fillCircleScreen(zx, py, 6 * k, T.text, 0.9)
        ui:drawArc(zx, py, 10 * k, 2 * k, press.progress, press.reached and ac or T.text, 0.9)
        return
    end
    if press.zone == "temp" then ui:drawThermometer(press.x, press.y)
    else ui:fillCircleScreen(press.x, press.y, 5 * k, T.text, 0.5) end
    ui:drawArc(press.x, press.y, 12 * k, 3 * k, press.progress, ac, 0.9)
end

-- ---------------------------------------------------------------------------
-- THE PAD'S STOPS: the markers on the body, the timeline, the cause of death, the keycaps
-- ---------------------------------------------------------------------------
function X.stops(ui)
    local out = {}
    local E = ExamUI()
    for _, id in ipairs(ui:getMarkerIds()) do
        local zone = E.ZONES[id]
        local zx, zy = ui:getZoneScreen(id)
        local r = math.max(px(8), (zone and zone.radius or 9) * ui.k)
        out[#out + 1] = { kind = "zone", id = id, x = zx - r, y = zy - r, w = r * 2, h = r * 2 }
    end
    out[#out + 1] = { kind = "bar", id = "bar", x = ui.barX1, y = ui.barY - px(6), w = ui.barX2 - ui.barX1, h = ui.barH + px(12) }
    for _, hit in ipairs(ui._zedHits or {}) do
        if hit.kind == "combo" or hit.kind == "btn" then
            out[#out + 1] = { kind = hit.kind, id = hit.id or hit.kind, x = hit.x, y = hit.y, w = hit.w, h = hit.h }
        end
    end
    return out
end

--- The stop the pad is on (looked up by its kind and id, as the stops move with the tab and the layout).
function X.focused(ui)
    local key = ui._zedFoc
    if not key then return nil end
    for _, st in ipairs(X.stops(ui)) do
        if st.kind == key.kind and st.id == key.id then return st end
    end
    return nil
end

--- Where the pad lands: the first test not yet done, else the first marker, else the timeline.
function X.land(ui)
    local first
    for _, st in ipairs(X.stops(ui)) do
        if st.kind == "zone" then
            first = first or st
            if not ui.done[st.id] then ui._zedFoc = { kind = st.kind, id = st.id }; return end
        end
    end
    if first then ui._zedFoc = { kind = first.kind, id = first.id }; return end
    ui._zedFoc = { kind = "bar", id = "bar" }
end

function X.move(ui, dx, dy)
    if ui.press then return end
    local st = X.stops(ui)
    local cur = X.focused(ui)
    if not cur then X.land(ui); return end
    if cur.kind == "bar" and dx ~= 0 then X.nudge(ui, dx); return end
    if cur.kind == "combo" and dx ~= 0 then X.stepCause(ui, dx); return end
    local n = nearest(st, cur, dx, dy)
    if n then
        ui._zedFoc = { kind = st[n].kind, id = st[n].id }
        uiSound("UISelectListItem")
    end
end

--- A handle moved by the pad: a D-pad press a step, the stick each frame. The mod's own limits (a gap between the
--- handles, the bar's ends).
function X.setHandle(ui, which, pos)
    local gap = ExamUI().HANDLE_GAP
    if which == "min" then ui.minPos = clamp(math.min(pos, ui.maxPos - gap), 0, 1)
    else ui.maxPos = clamp(math.max(pos, ui.minPos + gap), 0, 1) end
end
function X.nudge(ui, d)
    if ui.result then return end
    local which = ui._zedHandle or "min"
    local cur = (which == "min") and ui.minPos or ui.maxPos
    X.setHandle(ui, which, cur + d * X.BAR_STEP)
end

--- The pad each frame: the stand-in pointer on the marker (pulled by the stick while A holds a pull), A let go ends
--- the press, the stick moves a handle on the timeline.
function X.padTick(ui)
    C.takePad(ui)
    if not C.hasPad(ui) then ui._zedPad = false; return end
    ui._zedPad = true
    if not X.focused(ui) then X.land(ui) end
    local f = X.focused(ui)
    local now = nowMs()
    local dt = math.min(100, now - (ui._zedPadAt or now))
    ui._zedPadAt = now
    if f and f.kind == "zone" then
        local cx, cy = f.x + f.w / 2, f.y + f.h / 2
        if ui.press and ui:isPull(ui.press.zone) then
            -- a pull goes as far as the stick is pushed (a little past the mod's own full pull)
            local _, sy = C.stick(ui)
            cy = cy + sy * ExamUI().PULL[ui.press.zone] * ui.k * 1.1
        end
        ui._zedPX, ui._zedPY = cx, cy
    else
        ui._zedPX, ui._zedPY = OFF, OFF
    end
    if ui._zedHoldA and not C.aHeld(ui) then
        ui._zedHoldA = false
        ui:onMouseUp(ui._zedPX, ui._zedPY)
    end
    if f and f.kind == "bar" and not ui.result then
        local sx = C.stick(ui)
        if sx ~= 0 then
            local which = ui._zedHandle or "min"
            local cur = (which == "min") and ui.minPos or ui.maxPos
            X.setHandle(ui, which, cur + sx * X.BAR_SPEED * dt / 1000)
        end
    end
end

function X.joypadDown(ui, button)
    local f = X.focused(ui)
    if button == Joypad.AButton then
        if not f then X.land(ui); return end
        if f.kind == "zone" then
            ui._zedHoldA = true
            ui._zedPX, ui._zedPY = f.x + f.w / 2, f.y + f.h / 2
            ui:onMouseDown(ui._zedPX, ui._zedPY)
        elseif f.kind == "bar" then
            if not ui.result then
                ui._zedHandle = (ui._zedHandle == "max") and "min" or "max"
                uiSound("UISelectListItem")
            end
        elseif f.kind == "combo" then X.stepCause(ui, 1)
        elseif f.kind == "btn" then X.act(ui, f.id) end
    elseif button == Joypad.BButton then X.act(ui, "close")
    elseif button == Joypad.XButton then X.act(ui, "conclude")
    elseif button == Joypad.YButton then
        local nextMode = { notes = "wounds", wounds = "guide", guide = "notes" }
        X.setMode(ui, nextMode[ui.mode] or "notes")
    end
end

--- A keycap: the mod's own handler.
function X.act(ui, id)
    if id == "close" then uiSound("UIActivateButton"); ui:onCloseClick()
    elseif id == "conclude" then
        if ui.result or ui:isRangeTooWide() then return end
        uiSound("UIActivateButton"); ui:onConcludeClick()
    elseif id == "cause" then uiSound("UIActivateButton"); ui:onCauseClick() end
end

--- A tab: the mod's own mode (its Findings, Wounds and Cheat sheet); the pad lands again in the new one.
function X.setMode(ui, mode)
    if ui.mode == mode then return end
    ui:setMode(mode)
    uiSound("UISelectListItem")
    if C.hasPad(ui) then
        local f = X.focused(ui)
        if not f or f.kind == "zone" then ui._zedFoc = nil; X.land(ui) end
    end
end

-- ---------------------------------------------------------------------------
-- THE MOUSE: ZeD's own parts first (the close box, the tabs, the cause list, the keycaps), the rest the mod's
-- ---------------------------------------------------------------------------
local function hitAt(ui, x, y)
    local hits = ui._zedHits or {}
    for i = #hits, 1, -1 do
        local h = hits[i]
        if x >= h.x and x < h.x + h.w and y >= h.y and y < h.y + h.h then return h end
    end
    return nil
end
C.hitAt = hitAt

function X.mouseDown(ui, x, y)
    ui._zedDown = nil
    if ZeD.Atoms.inCloseBox(ui._zedClose, x, y) then ui._zedDown = { kind = "close" }; return true end
    local h = hitAt(ui, x, y)
    if h then
        if h.kind == "tab" then X.setMode(ui, h.mode); return true end
        if h.kind == "combo" then X.openCauseMenu(ui, h); return true end
        ui._zedDown = h
        return true
    end
    return nil
end

function X.mouseUp(ui, x, y)
    local down = ui._zedDown
    ui._zedDown = nil
    if not down then return nil end
    if down.kind == "close" then
        if ZeD.Atoms.inCloseBox(ui._zedClose, x, y) then X.act(ui, "close") end
        return true
    end
    local h = hitAt(ui, x, y)
    if h and h.kind == down.kind and h.id == down.id then X.act(ui, h.id) end
    return true
end

-- ===========================================================================
-- HOOKING THE MOD'S CLASSES
-- ===========================================================================
local function origOf(cls, base, name) return rawget(cls, name) or (base and base[name]) end

--- Escape closes the window, as every ZeD window (the mod's own had nothing).
local function wantEscape(ui)
    pcall(function() ui:setWantKeyEvents(true) end)
end

-- The mod's functions the two windows' drawing calls on every frame. One renamed in an update of the mod would have
-- thrown on every frame with no way back (Dec 22 2026): a missing one is found when the window is made, and the mod's
-- own window shows instead.
X.NEEDS = { "getHoverZone", "getZoneLabel", "getObservationAge", "getZoneHint", "isPull", "hasFoundBite", "getZoneIds",
    "setScroll", "getScrollThumb", "canConcludeCause", "isRangeTooWide", "posToBarX", "drawLivorPatch", "drawZones",
    "drawPress", "getZoneScreen", "thickLineScreen", "fillCircleScreen", "drawArc", "drawThermometer", "getMarkerIds",
    "refreshTools", "updatePress", "updateDrag", "updateScrollDrag", "updateConcludeButton" }

--- Throws the first of the names in list that ui has no function for, or the first table missing.
function C.need(ui, list, tables)
    for _, n in ipairs(list) do
        if type(ui[n]) ~= "function" then error("the mod has no " .. n .. " now", 0) end
    end
    for n, t in pairs(tables) do
        if type(t) ~= "table" then error("the mod has no " .. n .. " now", 0) end
    end
end

function X.wrap()
    local U = TCA_ExamUI
    if not U or U._zedCoroner then return end
    U._zedCoroner = true
    local base = ISPanel
    local o = {}
    for _, n in ipairs({ "initialise", "createChildren", "prerender", "render", "onMouseDown", "onMouseUp",
        "onMouseUpOutside", "getNotesContentTop", "getNotesContentH", "getZoneColor", "drawPress",
        "updateCauseControls", "setMode", "closeSilently", "getMouseX", "getMouseY", "drawZoneTooltip" }) do
        o[n] = origOf(U, base, n)
    end
    X._orig = o

    function U:initialise(...)
        local r = o.initialise(self, ...)
        self._zed = C.inZeD()
        if self._zed then
            local ok, err = pcall(function()
                C.need(self, X.NEEDS, { ["TCA.Exam"] = TCA and TCA.Exam or false, ["TCA.Wounds"] = TCA and TCA.Wounds or false })
                X.layout(self)
            end)
            if not ok then self._zed = false; print("[ZeD] The Coroner: the examination's layout failed: " .. tostring(err)) end
        end
        return r
    end
    function U:createChildren(...)
        local r = o.createChildren(self, ...)
        if self._zed then X.hideKids(self); wantEscape(self) end
        return r
    end
    function U:prerender(...)
        if not self._zed then return o.prerender(self, ...) end
        -- the mod's own updates, in its order (ISPanel's background is ZeD's)
        if TCA_UIDrag then TCA_UIDrag.update(self) end
        X.padTick(self)
        self:refreshTools()
        self:updatePress()
        self:updateDrag()
        self:updateScrollDrag()
        if self.updateEdit then self:updateEdit() end
        self:updateConcludeButton()
        X.prerender(self)
    end
    function U:render(...)
        if not self._zed then return o.render(self, ...) end
        X.render(self)
    end
    function U:onMouseDown(x, y, ...)
        if self._zed then
            local r = X.mouseDown(self, x, y)
            if r ~= nil then return r end
        end
        return o.onMouseDown(self, x, y, ...)
    end
    function U:onMouseUp(x, y, ...)
        if self._zed then
            local r = X.mouseUp(self, x, y)
            if r ~= nil then return r end
        end
        return o.onMouseUp(self, x, y, ...)
    end
    function U:onMouseUpOutside(x, y, ...)
        if self._zed then self._zedDown = nil end
        return o.onMouseUpOutside(self, x, y, ...)
    end
    function U:getNotesContentTop(...)
        if not self._zed then return o.getNotesContentTop(self, ...) end
        return X.listTop(self)
    end
    function U:getNotesContentH(...)
        if not self._zed then return o.getNotesContentH(self, ...) end
        return X.listH(self)
    end
    function U:getZoneColor(id, hovered, ...)
        if not self._zed then return o.getZoneColor(self, id, hovered, ...) end
        return X.zoneColor(self, id, hovered)
    end
    function U:drawPress(...)
        if not self._zed then return o.drawPress(self, ...) end
        return X.drawPress(self)
    end
    function U:drawZoneTooltip(...)
        -- (ZeD has no tooltips: a finished test's words are in the help band)
        if not self._zed then return o.drawZoneTooltip(self, ...) end
    end
    function U:updateCauseControls(...)
        local r = o.updateCauseControls(self, ...)
        if self._zed then X.hideKids(self) end
        return r
    end
    function U:setMode(mode, ...)
        local r = o.setMode(self, mode, ...)
        if self._zed then X.hideKids(self) end
        return r
    end
    function U:getMouseX(...)
        if self._zedPad then return self._zedPX or OFF end
        return o.getMouseX(self, ...)
    end
    function U:getMouseY(...)
        if self._zedPad then return self._zedPY or OFF end
        return o.getMouseY(self, ...)
    end
    function U:closeSilently(...)
        C.releasePad(self)
        return o.closeSilently(self, ...)
    end
    function U:isKeyConsumed(key) return self._zed and key == Keyboard.KEY_ESCAPE end
    function U:onKeyPress(key)
        if self._zed and key == Keyboard.KEY_ESCAPE then
            X.act(self, "close")
            if GameKeyboard and GameKeyboard.eatKeyPress then GameKeyboard.eatKeyPress(key) end
        end
    end
    function U:onJoypadDown(button, jd)
        if not self._zed then return end
        X.joypadDown(self, button)
    end
    function U:onJoypadDirUp() if self._zed then X.move(self, 0, -1) end end
    function U:onJoypadDirDown() if self._zed then X.move(self, 0, 1) end end
    function U:onJoypadDirLeft() if self._zed then X.move(self, -1, 0) end end
    function U:onJoypadDirRight() if self._zed then X.move(self, 1, 0) end end
    function U:onGainJoypadFocus(jd) self.joyfocus = jd end
    function U:onLoseJoypadFocus(jd) self.joyfocus = nil end
end

-- ===========================================================================
-- THE AUTOPSY (TCA_AutopsyUI)
-- ===========================================================================
local Y = {}
C.Autopsy = Y

Y.W = 580                         -- (the mockup's window, design units)
Y.VIEW_W, Y.VIEW_H = 400, 440
Y.PAD = 10
Y.STEPS = { { "incision", "UI_ZeD_TCA_StepIncision" }, { "open", "UI_ZeD_TCA_StepOpen" }, { "ribs", "UI_ZeD_TCA_StepRibs" },
    { "plastron", "UI_ZeD_TCA_StepPlate" }, { "organs", "UI_ZeD_TCA_StepOrgans" } }
-- the pad's tool: the stick at full tilt moves it this fast (the mod's reference pixels a millisecond; the mod's
-- clean-cut limit is 1.0, so a full push slips as a fast mouse does), a light push slower (the push squared)
Y.FULL_SPEED = 1.5
Y.NUDGE = 4                       -- (a D-pad press moves the tool this many of the mod's reference pixels)

local function AutopsyUI() return TCA_AutopsyUI end

--- A label from one of the mod's "Name: %1" lines (its own words in every language): the words before its first
--- value, the colon and space taken off ("Organs removed: %1 / %2" gives "Organs removed"). nil when it has none.
--- (The line is asked for with stand-ins for its values and cut at the first: asked with none, the game logs
--- "Missing arguments" for each key: QA, Dec 8 2026.)
local MARK1, MARK2 = "{ZeD1}", "{ZeD2}"
local _labels = {}
local function labelOf(key)
    local s = _labels[key]
    if s ~= nil then return s or nil end
    local t = tostring(getText(key, MARK1, MARK2) or "")
    local at = t:find(MARK1, 1, true)
    s = at and (t:sub(1, at - 1):gsub("[%s:]+$", "")) or ""
    if s == "" or t == key then s = false end
    _labels[key] = s
    return s or nil
end
C.labelOf = labelOf

--- One of the mod's line colors as a status: "bad" (its reds), "good" (its greens) or nil.
function C.colorStatus(c)
    if type(c) ~= "table" then return nil end
    local r, g, b = c.r or c[1] or 0, c.g or c[2] or 0, c.b or c[3] or 0
    if r > 0.8 and g < 0.6 and b < 0.6 then return "bad" end
    if g > 0.75 and r < 0.7 and b < 0.75 then return "good" end
    return nil
end

-- ---------------------------------------------------------------------------
-- LAYOUT
-- ---------------------------------------------------------------------------
function Y.factsH()
    local T = ZeD.T
    return (fh(T.fontF2) + px(4)) * 3 + px(8)
end

function Y.layout(ui)
    local T, M = ZeD.T, ZeD.Molecules
    local core = getCore()
    local sw, sh = core:getScreenWidth(), core:getScreenHeight()
    local pad = px(Y.PAD)
    local tb = T.titleBarH
    local f2 = T.fontF2
    ui.k = px(100) / 100
    ui.fontSmall, ui.fontMedium = f2, T.fontF3
    ui.smallH, ui.mediumH = fh(f2), fh(T.fontF3)
    local stepsH = math.max(px(22), fh(T.fontF1) + px(8))
    local factsH = Y.factsH()
    -- (two lines tall: the pad's words for a step and its prompts did not fit one line: QA, Dec 8 2026)
    local helpH = math.max(px(22), fh(f2) * 2 + px(8))
    local bandH = M.bandH()
    local fixedH = tb + stepsH + pad + 2 + pad + factsH + helpH + bandH
    local viewH = clamp(math.floor(sh * 0.94) - fixedH, px(260), px(Y.VIEW_H))
    local viewW = math.floor(viewH * Y.VIEW_W / Y.VIEW_H)
    local W = math.max(viewW + 2 + pad * 2, math.min(px(Y.W), math.floor(sw * 0.96)))
    local H = fixedH + viewH
    ui._zedL = { pad = pad, tb = tb, stepsH = stepsH, factsH = factsH, helpH = helpH, bandH = bandH }
    ui.viewX = math.floor((W - viewW) / 2)
    ui.viewY = tb + stepsH + pad + 1
    ui.viewW, ui.viewH = viewW, viewH
    ui.infoY = ui.viewY + viewH + 1 + pad
    ui.buttonH = T.buttonH
    ui.buttonY = H - bandH + px(5)
    ui:setWidth(W)
    ui:setHeight(H)
    ui:setX(math.floor((sw - W) / 2))
    ui:setY(math.floor((sh - H) / 2))
    ui:setView(AutopsyUI().VIEW_Y_INCISION)
    ui.g = ui.scale / AutopsyUI().REF_SCALE
    ui.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    ui.borderColor = { r = 0, g = 0, b = 0, a = 0 }
end

-- ---------------------------------------------------------------------------
-- WHAT IT SHOWS
-- ---------------------------------------------------------------------------
--- The facts: { label, value, color } rows for the stage, in the mod's words.
function Y.facts(ui)
    local T = ZeD.T
    local A = TCA.Autopsy
    local out = {}
    local function add(label, value, c) if label then out[#out + 1] = { label, tostring(value), c or T.text } end end
    local stage = ui.stage
    local cutsC = (ui.cuts or 0) > 0 and T.danger or T.text
    if stage == "incision" then
        add(labelOf("IGUI_TCA_Progress"), math.floor(ui:getProgress() * 100) .. "%")
        add(labelOf("IGUI_TCA_Cuts"), ui.cuts or 0, cutsC)
        add(labelOf("IGUI_TCA_Accuracy"), math.floor(ui:getAccuracy() * 100) .. "%")
    elseif stage == "open" then
        add(labelOf("IGUI_TCA_SkinOpened"), math.floor(((ui.openL or 0) + (ui.openR or 0)) / 2 * 100) .. "%")
        add(labelOf("IGUI_TCA_Tears"), ui.tears or 0, (ui.tears or 0) > 0 and T.danger or T.text)
        add(labelOf("IGUI_TCA_Cuts"), ui.cuts or 0, cutsC)
    elseif stage == "organs" or stage == "done" then
        local nicked = A.countPreDamage(ui.preDamage or {})
        local dmg = (ui.organDamage or 0) + nicked
        add(labelOf("IGUI_TCA_OrgansDone"), (ui.organsDone or 0) .. " / " .. #TCA.Organs.LIST)
        add(labelOf("IGUI_TCA_OrgansDamaged"), dmg, dmg > 0 and T.danger or T.text)
        add(labelOf("IGUI_TCA_Cuts"), ui.cuts or 0, cutsC)
    else
        add(labelOf("IGUI_TCA_Ribs"), A.countRibs(ui.ribs) .. " / " .. #A.RIBS)
        add(labelOf("IGUI_TCA_Cuts"), ui.cuts or 0, cutsC)
    end
    add(tr("UI_ZeD_TCA_Hand"), ui:getTremorLabel(ui:getTremorAmplitude()))
    -- the tool, in the warning color when it is a poor one (the mod's notes after its name)
    local toolLabel = labelOf("IGUI_TCA_Tool") or tr("UI_ZeD_TCA_Tool")
    if stage == "incision" and ui.incisionTool then
        local notes = {}
        if ui:isBladeIncision() then notes[#notes + 1] = getText("IGUI_TCA_BladeImprecise") end
        if A.isCrudeBlade(ui.incisionTool) then notes[#notes + 1] = getText("IGUI_TCA_BladeCrude")
        elseif A.isDullBlade(ui.incisionTool) then notes[#notes + 1] = getText("IGUI_TCA_BladeDull") end
        local name = ui.incisionTool:getDisplayName()
        if #notes > 0 then add(toolLabel, name .. " (" .. table.concat(notes, ", ") .. ")", T.warning)
        else add(toolLabel, name) end
    elseif (stage == "ribs" or stage == "plastron") and ui.ribTool then
        add(toolLabel, ui.ribTool:getDisplayName())
    elseif stage == "open" and ui.forcepsTool and ui.forcepsTool.getDisplayName then
        add(toolLabel, ui.forcepsTool:getDisplayName())
    end
    return out
end

--- The pad's words for the stage (the mod's own instruction is for the mouse).
function Y.padHint(ui)
    local s = ui.stage
    if s == "incision" then return tr("UI_ZeD_TCA_PadIncision") end
    if s == "open" then return tr("UI_ZeD_TCA_PadOpen") end
    if s == "ribs" then
        if ui.ribMode == "saw" and not ui:isOscillating() then return tr("UI_ZeD_TCA_PadRibsSaw") end
        return tr("UI_ZeD_TCA_PadRibsHold")
    end
    if s == "plastron" then return tr("UI_ZeD_TCA_PadPlate") end
    if s == "organs" then
        if ui:countAttachesLeft() > 0 then return tr("UI_ZeD_TCA_PadAttach") end
        return tr("UI_ZeD_TCA_PadExtract")
    end
    return nil
end

function Y.prompts(ui)
    local out = {}
    if ui.stage ~= "done" then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Hold", tr("UI_ZeD_TCA_Press")) }
        out[#out + 1] = { glyph = "X", label = tr("UI_ZeD_TCA_ToStart") }
        out[#out + 1] = { glyph = "B", label = getText("IGUI_TCA_Stop") }
    else
        out[#out + 1] = { glyph = "A", label = getText("IGUI_TCA_Finish") }
    end
    return out
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
--- The strip of steps under the title bar: done (the positive square), the one under way (the accent), to come.
function Y.drawSteps(ui, y, h)
    local T, A = ZeD.T, ZeD.Atoms
    local w = ui.width
    A.surfaceFill(ui, 0, y, w, h, "surf2")
    A.drawDividerH(ui, 0, y + h - 1, w, true)
    local cur = #Y.STEPS + 1
    for i, s in ipairs(Y.STEPS) do if s[1] == ui.stage then cur = i end end
    local f1 = T.fontF1
    local sq = px(6)
    local gap = px(14)
    local total = 0
    for i, s in ipairs(Y.STEPS) do total = total + sq + px(5) + tw(f1, tr(s[2])) + (i > 1 and gap or 0) end
    local x = math.max(px(10), math.floor((w - total) / 2))
    local ty = y + math.floor((h - fh(f1)) / 2)
    local sy = y + math.floor((h - sq) / 2)
    for i, s in ipairs(Y.STEPS) do
        local word = tr(s[2])
        local c, tc
        if i < cur then c, tc = T.positive, T.textDim
        elseif i == cur then c, tc = T.accent, T.text
        else c, tc = nil, T.textDim end
        if c then A.drawStatusDot(ui, x, sy, c, sq)
        elseif A.drawStatusHollow then A.drawStatusHollow(ui, x, sy, T.textDim, sq)
        else A.frame(ui, x, sy, sq, sq, T.textDim) end
        ui:drawText(word, x + sq + px(5), ty, tc.r, tc.g, tc.b, tc.a or 1, f1)
        x = x + sq + px(5) + tw(f1, word) + gap
    end
end

--- The facts as a small table, two to a row: the label dim, the value after it.
function Y.drawFacts(ui, y)
    local T = ZeD.T
    local f1, f2 = T.fontF1, T.fontF2
    local rows = Y.facts(ui)
    local x0 = ui.viewX
    local colW = math.floor(ui.viewW / 2)
    local rowH = fh(f2) + px(4)
    -- each column's labels measured on their own, and given what its values leave (a shared half-column cap cut
    -- "Skin pulled back" short: QA, Dec 8 2026)
    local labW, valW = { 0, 0 }, { 0, 0 }
    for i, r in ipairs(rows) do
        local c = ((i - 1) - math.floor((i - 1) / 2) * 2) + 1
        labW[c] = math.max(labW[c], tw(f1, r[1]))
        if not (i == #rows and c == 1) then valW[c] = math.max(valW[c], tw(f2, r[2])) end
    end
    for c = 1, 2 do
        labW[c] = math.min(labW[c], math.max(math.floor(colW * 0.4), colW - px(16) - valW[c]))
    end
    for i, r in ipairs(rows) do
        local col = ((i - 1) - math.floor((i - 1) / 2) * 2)
        local row = math.floor((i - 1) / 2)
        -- (the tool, the longest line, has the whole last row to itself)
        local full = (i == #rows and col == 0)
        local x = x0 + col * colW
        local ry = y + row * rowH
        local d = T.textDim
        local lw = labW[col + 1]
        ui:drawText(ZeD.Atoms.truncateText(r[1], f1, lw), x, ry + math.floor((fh(f2) - fh(f1)) / 2), d.r, d.g, d.b, d.a or 1, f1)
        local vx = x + lw + px(8)
        local room = (full and (x0 + ui.viewW) or (x + colW - px(8))) - vx
        local c = r[3]
        ui:drawText(ZeD.Atoms.truncateText(r[2], f2, room), vx, ry, c.r, c.g, c.b, c.a or 1, f2)
    end
end

--- Mistakes: the mod's own list, shown as a note in ZeD's danger color at the top of the view while it lasts (no
--- fading, no flash over the window).
function Y.drawMessages(ui)
    local T, A = ZeD.T, ZeD.Atoms
    local msgs = ui.messages
    if not msgs or #msgs == 0 then return end
    local now = nowMs()
    local keep = {}
    for _, m in ipairs(msgs) do if now - m.time < AutopsyUI().MSG_MS then keep[#keep + 1] = m end end
    ui.messages = keep
    local f2 = T.fontF2
    local lineH = fh(f2) + px(8)
    local y = ui.viewY + px(8)
    local dc = T.danger
    for i = #keep, 1, -1 do
        local text = A.truncateText(keep[i].text, f2, ui.viewW - px(24))
        local w = tw(f2, text) + px(16)
        local x = ui.viewX + math.floor((ui.viewW - w) / 2)
        local s2 = T.surf2
        ui:drawRect(x, y, w, lineH - px(2), 1, s2.r, s2.g, s2.b)
        A.frame(ui, x, y, w, lineH - px(2), dc)
        ui:drawText(text, x + px(8), y + px(3), dc.r, dc.g, dc.b, dc.a or 1, f2)
        y = y + lineH
    end
end

--- The report: a ZeD card in the middle of the view, the mod's lines, score and grade.
function Y.drawReport(ui)
    local T, A = ZeD.T, ZeD.Atoms
    local lines, score = ui:getReportLines()
    local grade = TCA.Autopsy.getGradeIndex(score)
    local gc = (grade <= 2 and T.positive) or (grade == 3 and T.warning) or T.danger
    local f1, f2, f3 = T.fontF1, T.fontF2, T.fontF3
    local pad = px(12)
    local w = px(300)
    for _, l in ipairs(lines) do w = math.max(w, tw(f2, l.label) + tw(f2, l.value) + pad * 3) end
    w = math.min(w, ui.viewW - px(16))
    local rowH = fh(f2) + px(2)
    local h = pad + fh(f3) + px(8) + #lines * rowH + px(10) + fh(f3) + px(2) + fh(f2) + pad
    local x = ui.viewX + math.floor((ui.viewW - w) / 2)
    local y = ui.viewY + math.floor((ui.viewH - h) / 2)
    A.drawHoverShell(ui, x, y, w, h)
    local th = T.textHead
    local title = getText("IGUI_TCA_ReportTitle")
    ui:drawText(title, x + pad, y + pad, th.r, th.g, th.b, th.a or 1, f3)
    local ty = y + pad + fh(f3) + px(8)
    local d, tc = T.textDim, T.text
    for _, l in ipairs(lines) do
        ui:drawText(l.label, x + pad, ty, d.r, d.g, d.b, d.a or 1, f2)
        ui:drawTextRight(l.value, x + w - pad, ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
        ty = ty + rowH
    end
    ty = ty + px(10)
    ui:drawText(getText("IGUI_TCA_ReportScore", score), x + pad, ty, gc.r, gc.g, gc.b, gc.a or 1, f3)
    ty = ty + fh(f3) + px(2)
    ui:drawText(getText("IGUI_TCA_Grade" .. grade), x + pad, ty, gc.r, gc.g, gc.b, gc.a or 1, f2)
end

--- Where a card w by h goes by the point (ax, ay): below and right of it, else left of or above it, and always
--- inside the window (it ran past the right edge: QA, Dec 8 2026).
function Y.placeCard(ui, ax, ay, w, h)
    local m = px(4)
    local x, y = ax + px(12), ay + px(18)
    if x + w > ui.width - m then x = ax - px(12) - w end
    if y + h > ui.height - m then y = ay - px(8) - h end
    x = clamp(x, m, math.max(m, ui.width - m - w))
    y = clamp(y, m, math.max(m, ui.height - m - h))
    return x, y
end

--- An organ under the tool: the mod's lines in a ZeD hover card by the tool (the help band names the step).
function Y.drawOrganCard(ui)
    if ui.stage ~= "organs" or ui.cutting or ui:getMissingToolText() then return end
    local organ = ui:getHoverOrgan()
    if not organ then return end
    local T, A = ZeD.T, ZeD.Atoms
    local lines = ui:getOrganTooltipLines(organ)
    local f2 = T.fontF2
    local lh = fh(f2)
    local w = 0
    for _, l in ipairs(lines) do w = math.max(w, tw(f2, l.text)) end
    w = w + px(16) + px(12)
    local h = #lines * lh + px(10)
    local ax, ay = ui:getMouseX(), ui:getMouseY()
    if ui:isToolShown() and ui.bladeX and ui.bladeY then ax, ay = ui.bladeX, ui.bladeY end
    local x, y = Y.placeCard(ui, ax, ay, w, h)
    A.drawHoverShell(ui, x, y, w, h)
    local sq = px(7)
    for i, l in ipairs(lines) do
        -- (the first line, the organ's name, in the heading's color; a red or green line of the mod's gets the
        -- status square before its words, as everywhere in ZeD)
        local c = (i == 1) and T.textHead or T.text
        local ly = y + px(5) + (i - 1) * lh
        local st = i > 1 and C.colorStatus(l.color) or nil
        if st then A.drawStatusDot(ui, x + px(8), ly + math.floor((lh - sq) / 2), st == "bad" and T.danger or T.positive, sq) end
        ui:drawText(l.text, x + px(8) + (st and (sq + px(5)) or 0), ly, c.r, c.g, c.b, c.a or 1, f2)
    end
end

function Y.prerender(ui)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local L = ui._zedL
    local w, h = ui.width, ui.height
    local hits = ui._zedHitsNext or {}
    for i = #hits, 1, -1 do hits[i] = nil end
    if ui.finishButton and ui.finishButton.setVisible and (not ui.finishButton.getIsVisible or ui.finishButton:getIsVisible()) then
        ui.finishButton:setVisible(false)
    end
    for _, k in ipairs({ "debugPrevButton", "debugNextButton" }) do
        local b = ui[k]
        if b and b.setVisible and (not b.getIsVisible or b:getIsVisible()) then b:setVisible(false) end
    end
    A.surfaceFill(ui, 0, 0, w, h, "surf1")
    M.drawWindowTitleBar(ui, 0, 0, w, ui:getTitleText())
    local cbx, cby = T.sp.sm, math.floor((T.titleBarH - T.closeBoxSz) / 2)
    ui._zedClose = A.closeBoxRect(cbx, cby, ui._zedClose)
    local overClose = not C.hasPad(ui) and A.inCloseBox(ui._zedClose, ui:getMouseX(), ui:getMouseY())
    A.drawCloseBox(ui, cbx, cby, T.closeBoxSz, overClose)
    Y.drawSteps(ui, L.tb, L.stepsH)
    -- the view's well, then the mod's body drawing under its 3D model (its shapes)
    local b = T.base
    ui:drawRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH, 1, b.r, b.g, b.b)
    ui:setStencilRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH)
    ui:drawBody()
    ui:clearStencilRect()
    Y.drawFacts(ui, ui.infoY)
    -- the help band: the instruction, or what is missing in the danger color; the pad's words and prompts
    local warn = ui:getMissingToolText()
    local text, c = ui:getInstructionText(), T.text
    if warn then text, c = warn, T.danger end
    local pad = C.hasPad(ui)
    if pad and not warn then text = Y.padHint(ui) or text end
    C.drawHelpBand(ui, h - L.bandH - L.helpH, L.helpH, pad and Y.prompts(ui) or nil, nil, text, c)
    -- the keycap: Stop, or Finish (the default) once done; the line that the work is kept
    local spec = ui._zedBand or { buttons = { {} }, status = {} }
    ui._zedBand = spec
    local done = ui.stage == "done"
    local bk = spec.buttons[1]
    bk.label = getText(done and "IGUI_TCA_Finish" or "IGUI_TCA_Stop")
    bk.id, bk.variant, bk.disabled = "finish", done and "primary" or "default", false
    bk.hover = pad and false or nil
    spec.status.text = tr("UI_ZeD_TCA_Kept")
    local _, out = M.drawBand(ui, 0, h - L.bandH, w, spec)
    local r = out.buttons and out.buttons[1]
    if r then hits[#hits + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, kind = "btn", id = "finish" } end
    ui._zedHitsNext = ui._zedHits
    ui._zedHits = hits
end

--- Over the children: the mod's view (its layers, cuts, ribs, plate, organs and its drawn tool), then ZeD's notes,
--- report and organ card, the view's and the window's frames.
function Y.render(ui)
    local T, A = ZeD.T, ZeD.Atoms
    ui:setStencilRect(ui.viewX, ui.viewY, ui.viewW, ui.viewH)
    ui:drawLayers()
    local s = ui.stage
    if s == "incision" then ui:drawIncisions(1)
    elseif s == "open" then ui:drawIncisions(1); ui:drawOpening()
    elseif s == "ribs" then ui:drawRibs()
    elseif s == "plastron" then ui:drawPlastron()
    elseif s == "organs" then ui:drawOrgans() end
    ui:clearStencilRect()
    A.frame(ui, ui.viewX - 1, ui.viewY - 1, ui.viewW + 2, ui.viewH + 2, T.borderS)
    if ui:isMouseInside() or ui.cutting then ui:drawTool() end
    -- (the window's edge before the cards, so a card near it covers it)
    A.frame(ui, 0, 0, ui.width, ui.height, T.borderS, nil, T.line and T.line(T.borderW or 1) or nil)
    if s == "done" and not ui.organFly then Y.drawReport(ui) end
    Y.drawMessages(ui)
    Y.drawOrganCard(ui)
    if ZeD.Focus and ZeD.Focus.drawOverlay then ZeD.Focus.drawOverlay(ui, ui) end
end

-- ---------------------------------------------------------------------------
-- THE PAD: the left stick moves the tool, A is the mouse button, X takes the tool to where the step starts
-- ---------------------------------------------------------------------------
--- Where the step starts: the cut's point, the nearer edge to pull, the next rib, the plate, the attachment.
function Y.startPoint(ui)
    local s = ui.stage
    local px0, py0 = ui._zedPX or 0, ui._zedPY or 0
    if s == "incision" and not ui.complete then return ui:currentStartPoint() end
    if s == "open" then
        local A = AutopsyUI()
        local _, my = ui:toScreen(0, ((A.OPEN_Y1 or 110) + (A.OPEN_Y2 or 220)) / 2)
        local best, bestD
        for _, side in ipairs({ "left", "right" }) do
            if not ui:isSideOpen(side) then
                local ex = ui:getEdgeScreenX(side)
                local d = math.abs(ex - px0)
                if not bestD or d < bestD then best, bestD = ex, d end
            end
        end
        if best then return best, my end
    end
    if s == "ribs" then
        local best, bx, by
        for i = 1, #TCA.Autopsy.RIBS do
            if not ui.ribs[i] then
                local sx, sy = ui:getRibScreen(i)
                local d = (sx - px0) * (sx - px0) + (sy - py0) * (sy - py0)
                if not best or d < best then best, bx, by = d, sx, sy end
            end
        end
        if bx then return bx, by end
    end
    if s == "organs" then
        local organ = ui:getCurrentOrgan()
        if organ and ui:countAttachesLeft() > 0 then
            for i = 1, #organ.attaches do
                if not ui.attachCut[i] then return ui:getAttachStartScreen(i) end
            end
        end
    end
    -- the plate and a freed organ: the chest's middle
    return ui:toScreen(0, 150)
end

function Y.padTick(ui)
    C.takePad(ui)
    if not C.hasPad(ui) then ui._zedPad = false; return end
    local now = nowMs()
    local dt = math.min(100, now - (ui._zedPadAt or now))
    ui._zedPadAt = now
    if not ui._zedPad or not ui._zedPX then
        ui._zedPX, ui._zedPY = Y.startPoint(ui)
    end
    ui._zedPad = true
    local sx, sy = C.stick(ui)
    local m = math.sqrt(sx * sx + sy * sy)
    if m > 0 then
        -- (the push squared: a light push is slow and steady, a full one past the clean-cut speed)
        local v = Y.FULL_SPEED * m * m * ui.g * dt
        ui._zedPX = ui._zedPX + sx / m * v
        ui._zedPY = ui._zedPY + sy / m * v
        Y.holdAtCut(ui)
    end
    ui._zedPX = clamp(ui._zedPX, ui.viewX, ui.viewX + ui.viewW - 1)
    ui._zedPY = clamp(ui._zedPY, ui.viewY, ui.viewY + ui.viewH - 1)
    if ui._zedHoldA and not C.aHeld(ui) then
        ui._zedHoldA = false
        ui:onMouseUp(ui._zedPX, ui._zedPY)
    end
end

--- (QA round 4, Dec 8 2026) An organ's attachment is cut only while the blade stays within the mod's step
--- (TCA_AutopsyUI.ATTACH_MAX_STEP x g) of where the cut has reached; a blade pushed further on stops the cut with no
--- word until it comes back. The mouse feels the cut lag and slows; the stick does not, so during an attachment cut
--- the stand-in pointer is held to three quarters of that step ahead of the cut (the tremor keeps the rest). Only
--- along the cut: the stick still steers off the line, and the mod's warning and nick still answer that.
Y.AHEAD = 0.75
function Y.holdAtCut(ui)
    local i = ui.stage == "organs" and ui.cutting and ui.attachActive
    if not (i and ui.attachWork and ui.getAttachSegmentScreen) then return end
    local A = AutopsyUI()
    local ax, ay, bx, by = ui:getAttachSegmentScreen(i)
    local vx, vy = bx - ax, by - ay
    local len = math.sqrt(vx * vx + vy * vy)
    if len <= 0 then return end
    local t = ((ui._zedPX - ax) * vx + (ui._zedPY - ay) * vy) / (len * len)
    local maxT = (ui.attachWork[i] or 0) + (A.ATTACH_MAX_STEP or 8) * ui.g * Y.AHEAD / len
    if t > maxT then
        ui._zedPX = ui._zedPX - (t - maxT) * vx
        ui._zedPY = ui._zedPY - (t - maxT) * vy
    end
end

--- Put the stand-in pointer at (x, y) as a jump, not a stroke: the mod reads the pointer's last spot to measure the
--- hand's speed, and a jump read as a stroke shakes the blade harder for a frame (its tremor grows with speed).
function Y.jumpTo(ui, x, y)
    ui._zedPX, ui._zedPY = x, y
    ui.lastMouseX, ui.lastMouseY = x, y
end

--- The cut's start ring is small (14 at the mod's scale: about 9 px on a 1280x800 screen) and the blade shakes. A
--- pad's A within twice that of the start takes the blade to it first, so a steady thumb starts the cut; a mouse
--- keeps the mod's own ring. (QA, Dec 8 2026: once, at 1280x800, the second leg of the cut never started.)
Y.START_CATCH = 2
function Y.catchStart(ui)
    if ui.stage ~= "incision" or ui.complete or ui.cutting or not ui.incisionTool then return end
    local AU = AutopsyUI()
    local sx, sy = ui:currentStartPoint()
    local r = (AU and AU.START_RADIUS or 14) * (ui.g or 1) * Y.START_CATCH
    local dx, dy = (ui._zedPX or 0) - sx, (ui._zedPY or 0) - sy
    if dx * dx + dy * dy > r * r then return end
    Y.jumpTo(ui, sx, sy)
    ui.bladeX, ui.bladeY = sx, sy
end

function Y.joypadDown(ui, button)
    if button == Joypad.AButton then
        if ui.stage == "done" then Y.act(ui, "finish"); return end
        ui._zedHoldA = true
        Y.catchStart(ui)
        ui:onMouseDown(ui._zedPX or 0, ui._zedPY or 0)
    elseif button == Joypad.BButton then Y.act(ui, "finish")
    elseif button == Joypad.XButton then
        -- (a cut still held is lifted first, the way a mouse lets go, then the tool goes to the start)
        if ui.cutting or ui._zedHoldA then
            ui._zedHoldA = false
            ui:onMouseUp(ui._zedPX or 0, ui._zedPY or 0)
        end
        Y.jumpTo(ui, Y.startPoint(ui))
    end
end

function Y.nudge(ui, dx, dy)
    if not ui._zedPad then return end
    local d = Y.NUDGE * ui.g
    ui._zedPX = clamp((ui._zedPX or 0) + dx * d, ui.viewX, ui.viewX + ui.viewW - 1)
    ui._zedPY = clamp((ui._zedPY or 0) + dy * d, ui.viewY, ui.viewY + ui.viewH - 1)
end

function Y.act(ui, id)
    if id == "finish" then uiSound("UIActivateButton"); ui:onFinishClick() end
end

-- ---------------------------------------------------------------------------
-- THE MOUSE
-- ---------------------------------------------------------------------------
function Y.mouseDown(ui, x, y)
    ui._zedDown = nil
    if ui.cutting then return nil end
    if ZeD.Atoms.inCloseBox(ui._zedClose, x, y) then ui._zedDown = { kind = "close" }; return true end
    local h = hitAt(ui, x, y)
    if h then ui._zedDown = h; return true end
    return nil
end

function Y.mouseUp(ui, x, y)
    local down = ui._zedDown
    ui._zedDown = nil
    if not down then return nil end
    if down.kind == "close" then
        if ZeD.Atoms.inCloseBox(ui._zedClose, x, y) then Y.act(ui, "finish") end
        return true
    end
    local h = hitAt(ui, x, y)
    if h and h.id == down.id then Y.act(ui, h.id) end
    return true
end

-- (as X.NEEDS; the pad's own are not in it, they are asked for with a pad only)
Y.NEEDS = { "getProgress", "getAccuracy", "getTremorLabel", "getTremorAmplitude", "isBladeIncision", "isOscillating",
    "countAttachesLeft", "getMissingToolText", "getHoverOrgan", "getOrganTooltipLines", "isToolShown", "getTitleText",
    "getReportLines", "drawBody", "getInstructionText", "drawLayers", "drawIncisions", "drawOpening", "drawRibs",
    "drawPlastron", "drawOrgans", "isMouseInside", "drawTool", "updateStage" }

function Y.wrap()
    local U = TCA_AutopsyUI
    if not U or U._zedCoroner then return end
    U._zedCoroner = true
    local base = ISPanel
    local o = {}
    for _, n in ipairs({ "initialise", "createChildren", "prerender", "render", "onMouseDown", "onMouseUp",
        "onMouseUpOutside", "closeSilently", "getMouseX", "getMouseY" }) do
        o[n] = origOf(U, base, n)
    end
    Y._orig = o

    function U:initialise(...)
        local r = o.initialise(self, ...)
        self._zed = C.inZeD()
        if self._zed then
            local ok, err = pcall(function()
                C.need(self, Y.NEEDS, { ["TCA.Autopsy"] = TCA and TCA.Autopsy or false, ["TCA.Organs"] = TCA and TCA.Organs or false })
                Y.layout(self)
            end)
            if not ok then self._zed = false; print("[ZeD] The Coroner: the autopsy's layout failed: " .. tostring(err)) end
        end
        return r
    end
    function U:createChildren(...)
        local r = o.createChildren(self, ...)
        if self._zed then wantEscape(self) end
        return r
    end
    function U:prerender(...)
        if not self._zed then return o.prerender(self, ...) end
        if TCA_UIDrag then TCA_UIDrag.update(self) end
        Y.padTick(self)
        self:updateStage()
        Y.prerender(self)
    end
    function U:render(...)
        if not self._zed then return o.render(self, ...) end
        Y.render(self)
    end
    function U:onMouseDown(x, y, ...)
        if self._zed then
            local r = Y.mouseDown(self, x, y)
            if r ~= nil then return r end
        end
        return o.onMouseDown(self, x, y, ...)
    end
    function U:onMouseUp(x, y, ...)
        if self._zed then
            local r = Y.mouseUp(self, x, y)
            if r ~= nil then return r end
        end
        return o.onMouseUp(self, x, y, ...)
    end
    function U:onMouseUpOutside(x, y, ...)
        if self._zed then self._zedDown = nil end
        return o.onMouseUpOutside(self, x, y, ...)
    end
    function U:getMouseX(...)
        if self._zedPad then return self._zedPX or OFF end
        return o.getMouseX(self, ...)
    end
    function U:getMouseY(...)
        if self._zedPad then return self._zedPY or OFF end
        return o.getMouseY(self, ...)
    end
    function U:closeSilently(...)
        C.releasePad(self)
        return o.closeSilently(self, ...)
    end
    function U:isKeyConsumed(key) return self._zed and key == Keyboard.KEY_ESCAPE end
    function U:onKeyPress(key)
        if self._zed and key == Keyboard.KEY_ESCAPE then
            Y.act(self, "finish")
            if GameKeyboard and GameKeyboard.eatKeyPress then GameKeyboard.eatKeyPress(key) end
        end
    end
    function U:onJoypadDown(button, jd)
        if not self._zed then return end
        Y.joypadDown(self, button)
    end
    function U:onJoypadDirUp() if self._zed then Y.nudge(self, 0, -1) end end
    function U:onJoypadDirDown() if self._zed then Y.nudge(self, 0, 1) end end
    function U:onJoypadDirLeft() if self._zed then Y.nudge(self, -1, 0) end end
    function U:onJoypadDirRight() if self._zed then Y.nudge(self, 1, 0) end end
    function U:onGainJoypadFocus(jd) self.joyfocus = jd end
    function U:onLoseJoypadFocus(jd) self.joyfocus = nil end
end

-- ---------------------------------------------------------------------------
-- THE ITEM CARDS
-- The Coroner writes its item lines (an organ's look, damage, disease and infection; a spent bullet's caliber; the
-- beta blockers' time left; human flesh in a dish) on the game's hover tooltip, and puts a turning 3D picture of a
-- carried corpse beside it. ZeD has no hover tooltip, so both go on ZeD's item card, in a section of its own: the
-- mod's own lines (TCA.ItemTooltip.getItemLines) in the card's voice, and the corpse in a well in the card, turning
-- as the mod turns it (TCA.CorpsePreview's directions and pace; its option "Corpse preview in tooltips" still
-- decides). The status is a square before the words, as everywhere in ZeD (bad: danger; good: positive; the
-- infection: a hollow danger square).
-- ---------------------------------------------------------------------------
C.Cards = C.Cards or {}
local K = C.Cards
K.WELL_H = 220          -- the corpse's well, in ZeD units (the mockup's 230 less its margins)
K.MODEL_W = 120         -- the model's own rect inside it (a standing body is about twice as tall as it is wide)
K.HIDE_MS = 150         -- a picture not drawn for this long hides itself (a card closed or covered)

local function sameColor(a, b)
    return a and b and math.abs((a.r or 0) - (b.r or 0)) < 0.01 and math.abs((a.g or 0) - (b.g or 0)) < 0.01
        and math.abs((a.b or 0) - (b.b or 0)) < 0.01
end

--- A mod line's status: "bad", "good", "infected" or nil (plain).
function K.statusOf(line)
    local TT = TCA and TCA.ItemTooltip
    if not (TT and line and line.color) then return nil end
    if sameColor(line.color, TT.BAD) then return "bad" end
    if sameColor(line.color, TT.GOOD) then return "good" end
    if sameColor(line.color, TT.INFECTED) then return "infected" end
    return nil
end

--- "Label: value" (a short label) splits into a facts row; anything else stays one line of words.
function K.split(text)
    local s = tostring(text or "")
    local a, b = s:find(": ", 1, true)
    if a and a > 1 and a <= 24 and b < #s then return s:sub(1, a - 1), s:sub(b + 1) end
    return nil
end

--- The mod's lines for an item, or nil.
function K.lines(card, item)
    local TT = TCA and TCA.ItemTooltip
    if not (TT and TT.getItemLines and item) then return nil end
    local pn = card and card.playerNum or 0
    local chr = getSpecificPlayer and getSpecificPlayer(pn) or nil
    -- (getItemLines asks a tooltip for its character; a stand-in gives it the card's)
    local ok, lines = pcall(TT.getItemLines, item, { getCharacter = function() return chr end })
    if ok and type(lines) == "table" and #lines > 0 then return lines end
    return nil
end

--- Is this item a corpse the mod would show, with its preview option on?
function K.isCorpse(item)
    local P = TCA and TCA.CorpsePreview
    if not (P and P.isHumanCorpse) then return false end
    local ok, yes = pcall(P.isHumanCorpse, item)
    if not (ok and yes) then return false end
    if TCA_UIScale and TCA_UIScale.isCorpsePreviewEnabled then
        local ok2, on = pcall(TCA_UIScale.isCorpsePreviewEnabled)
        if ok2 and not on then return false end
    end
    return true
end

-- the turning model, one per card. It sits on the card's holder (the drawer), added after the card, so it draws
-- after all of the card: the card draws its body in render(), after its own children, so a child model was drawn
-- over by the card's surfaces and came out nearly black (QA, Dec 8 2026; ZeD's identity portrait sits on its window
-- for the same reason). A window over the card still covers it. It goes away by itself when the card stops drawing it.
local function hideModel(card)
    local m = card and card._zedTcaModel
    if m and m:getIsVisible() then m:setVisible(false) end
end
K.hideModel = hideModel

local function modelFor(card)
    if card._zedTcaModel then return card._zedTcaModel end
    if not ISUI3DModel then pcall(require, "ISUI/ISUI3DModel") end
    if not ISUI3DModel then return nil end
    local P = TCA.CorpsePreview
    local m = ISUI3DModel:new(0, 0, px(K.MODEL_W), px(K.WELL_H))
    m:initialise()
    m:instantiate()
    m:setState("idle")
    m:setDirection(IsoDirections.S)
    m:setIsometric(false)
    m:setZoom(P.ZOOM or -3)
    m:setYOffset(P.Y_OFFSET or 0)
    m.turn, m.lastTurn, m._seen, m._card = 1, 0, 0, card
    -- it turns as the mod's own preview turns; hidden at once when the card is hidden or shows another item, and
    -- when it has not been drawn for a moment (scrolled away, the drawer closed)
    local basePre = m.prerender
    function m:prerender()
        local now = nowMs()
        local cd = self._card
        if now - (self._seen or 0) > K.HIDE_MS or not cd:getIsVisible() or cd.item ~= self._item then
            self:setVisible(false)
            return
        end
        local dirs = P.DIRECTIONS or { IsoDirections.S }
        if now - (self.lastTurn or 0) >= (P.TURN_MS or 900) then
            self.lastTurn = now
            self.turn = ((self.turn or 1) % #dirs) + 1
            self:setDirection(dirs[self.turn])
        end
        if basePre then basePre(self) end
    end
    -- the picture is only a picture: the wheel scrolls the card, a press does nothing (no dragging it round)
    function m:onMouseWheel(del)
        local cd = self._card
        if cd and cd.onMouseWheel then return cd:onMouseWheel(del) end
        return false
    end
    function m:onMouseDown() return true end
    function m:onMouseUp() return true end
    function m:onMouseMove() return false end
    function m:onRightMouseDown() return true end
    local host = card.parent or card
    host:addChild(m)
    m._host = host
    m:setVisible(false)
    card._zedTcaModel = m
    return m
end

--- Show the item's corpse in the well at card-local (x, y, w, h); only while all of the well is in the card's view.
function K.showCorpse(card, item, x, y, w, h, viewTop, viewBottom)
    local m = modelFor(card)
    if not m then return end
    if y < viewTop or y + h > viewBottom then hideModel(card) return end
    if m._item ~= item then
        local ok, desc = pcall(TCA.CorpsePreview.buildDesc, item)
        if not (ok and desc) then hideModel(card) return end
        m:setSurvivorDesc(desc)
        m._item = item
        m.turn, m.lastTurn = 1, nowMs()
        m:setDirection(IsoDirections.S)
    end
    -- (in the holder's place: the card's own place in it added)
    local dx, dy = 0, 0
    if m._host ~= card then dx, dy = card:getX(), card:getY() end
    local mw, mh = math.min(px(K.MODEL_W), w - px(2)), h - px(2)
    m:setX(dx + x + math.floor((w - mw) / 2))
    m:setY(dy + y + px(1))
    if m:getWidth() ~= mw then m:setWidth(mw) end
    if m:getHeight() ~= mh then m:setHeight(mh) end
    m._seen = nowMs()
    if not m:getIsVisible() then m:setVisible(true) end
end

--- One line of the mod's words: a status square, then the words, wrapped. Returns its height.
local function drawWords(card, x, y, w, text, status)
    local T, A = ZeD.T, ZeD.Atoms
    local f, lh = T.fontF2, fh(T.fontF2)
    local sq = px(7)
    local lead = status and (sq + px(5)) or 0
    local list = A.wrapText(text, f, w - lead) or { text }
    local n = #list
    if status == "infected" then A.drawStatusHollow(card, x, y + math.floor((lh - sq) / 2), T.danger, sq)
    elseif status == "bad" then A.drawStatusDot(card, x, y + math.floor((lh - sq) / 2), T.danger, sq)
    elseif status == "good" then A.drawStatusDot(card, x, y + math.floor((lh - sq) / 2), T.positive, sq) end
    local c = T.text
    for i = 1, n do
        card:drawText(list[i], x + lead, y + (i - 1) * lh, c.r, c.g, c.b, c.a or 1, f)
    end
    return n * lh + px(2)
end

-- What the section shows, kept on the card half a second and dropped with its item (Dec 22 2026: every open card, of
-- any item, asked the mod for its lines and whether it is a corpse on each frame)
K.READ_MS = 500
local function read(card, item)
    local now, k = nowMs(), card._zedTcaRead
    if k and k.item == item and now >= k.at and now - k.at < K.READ_MS then return k end
    if not k then k = {}; card._zedTcaRead = k end
    k.item, k.at = item, now
    k.lines, k.corpse = K.lines(card, item), K.isCorpse(item)
    return k
end

--- The section: the heading, the mod's lines, the corpse. Returns its height (0: not for this item).
function K.draw(card, item, x, y, w, compact)
    if not C.inZeD() then hideModel(card) return 0 end
    local k = read(card, item)
    local lines, corpse = k.lines, k.corpse
    if not corpse then hideModel(card) end
    if not lines and not corpse then return 0 end
    local M, T, A = ZeD.Molecules, ZeD.T, ZeD.Atoms
    local cy = y + px(4)
    cy = cy + M.drawFactsRuleThin(card, x, cy, w) + px(2)
    cy = cy + M.drawFactsRow(card, x, cy, w, tr("UI_ZeD_TCA_Section"), "", nil, false)
    for _, l in ipairs(lines or {}) do
        local st = K.statusOf(l)
        local label, value = K.split(l.text)
        if label then
            local cls = (st == "bad" or st == "infected") and "bad" or (st == "good" and "good") or nil
            cy = cy + M.drawFactsRow(card, x, cy, w, label, value, cls, true)
        else
            cy = cy + drawWords(card, x + px(14), cy, w - px(14), l.text, st)
        end
    end
    if corpse then
        local top = card._headH or 0
        local bottom = top + ((card.viewH and card:viewH()) or card:getHeight())
        -- the well no taller than the card's view, so scrolled down all of it shows (at 1280x800 a full one never
        -- fitted, and the picture never showed: QA, Dec 8 2026); filled solid, not the see-through surface
        local wh = math.min(px(K.WELL_H), math.max(px(120), bottom - top - px(8)))
        cy = cy + px(4)
        local b = T.base
        card:drawRect(x, cy, w, wh, 1, b.r, b.g, b.b)
        A.frame(card, x, cy, w, wh, T.border)
        K.showCorpse(card, item, x, cy, w, wh, top, bottom)
        cy = cy + wh + px(4)
    end
    return cy - y
end

function K.hook()
    if K.hooked then return end
    pcall(require, "ZeD/ItemCard")
    if not (ZeD.ItemCard and ZeD.ItemCard.addSection) then return end
    K.hooked = ZeD.ItemCard.addSection("thecoroner", { order = 30, draw = K.draw }) and true or false
end

function C.wrap()
    pcall(X.wrap)
    if C.Autopsy and C.Autopsy.wrap then pcall(C.Autopsy.wrap) end
    if C.Cards and C.Cards.hook then pcall(C.Cards.hook) end
end

C.wrap()
if Events and Events.OnGameStart then Events.OnGameStart.Add(C.wrap) end

return C
