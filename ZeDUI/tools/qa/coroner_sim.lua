-- ZeDUI/tools/qa/coroner_sim.lua  (Dec 8 2026)
-- Support for The Coroner (ModSupport/TheCoroner.lua; punch 302, the director Dec 8: "The full job", then the mockup
-- and "Build it as shown"). Loads the real support file with the game, ZeD's parts and the mod's two windows faked,
-- and checks:
--   * the examination and the autopsy lay out inside the screen at 1024x576, 1280x720, 1920x1080 and 4K (the view, the side,
--     the timeline, the help band and the keycaps' band apart), with the mod's buttons hidden
--   * every stage and tab draws with the pointer and with the pad
--   * the pad: it lands on the first test not done, the stand-in pointer is on the marker, A down and up are the
--     mod's own mouse down and up there, a pull follows the stick, the D-pad walks the stops and moves a handle on
--     the timeline (the mod's gap kept), the stick moves it at its speed, A swaps the handle, B closes, X concludes
--     (not while the range is too wide), Y walks the tabs
--   * the autopsy's pad: the tool starts where the step starts, the stick moves it at the set speed and never out
--     of the view, A down and up are the mod's, B and Escape stop, X goes back to the start, A on the report finishes
--   * the close box and Escape close; safe mode gives the mod's own window back
--   * the mod's labels and colors: "Organs removed: %1 / %2" gives "Organs removed"; reds and greens as statuses
--   * the item card: the mod's lines in the card's voice (a facts row for "Label: value", words with a status square
--     otherwise), the card's player asked for; a corpse turning in a well while all of it is in view, hidden
--     otherwise, for another item, with the mod's option off, or in safe mode
--   * every UI_ZeD_TCA_ word the file uses has a default and an English line
-- Run: lua.exe ZeDUI/tools/qa/coroner_sim.lua (from the repo root)

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; print("FAIL " .. name) end end
local function near(a, b, eps) return a and b and math.abs(a - b) <= (eps or 0.001) end

-- ---------------------------------------------------------------------------
-- the game, faked
-- ---------------------------------------------------------------------------
local now = 100000
getTimestampMs = function() return now end
local modsOn = { "\\ZeD-UI", "\\thecoroner" }
getActivatedMods = function()
    return { size = function() return #modsOn end, get = function(_, i) return modsOn[i + 1] end }
end
require = function() end
local onStart = {}
Events = { OnGameStart = { Add = function(f) onStart[#onStart + 1] = f end } }
local SW, SH = 1920, 1080
getCore = function() return { getScreenWidth = function() return SW end, getScreenHeight = function() return SH end } end
getSoundManager = function() return { playUISound = function() end } end
Joypad = { AButton = 1, BButton = 2, XButton = 3, YButton = 4 }
Keyboard = { KEY_ESCAPE = 1 }
IsoDirections = { S = "S", SW = "SW", W = "W" }
local player = { getPlayerNum = function() return 0 end, name = "p0" }
getSpecificPlayer = function(pn) return pn == 0 and player or nil end
getItemNameFromFullType = function(t) return t end

local WORDS = {
    IGUI_TCA_ExamTitle = "External examination", IGUI_TCA_ExamClose = "Close", IGUI_TCA_ExamConclude = "Conclude",
    IGUI_TCA_ExamNotes = "Findings", IGUI_TCA_ExamWounds = "Wounds", IGUI_TCA_ExamGuide = "Cheat sheet",
    IGUI_TCA_ExamInstr = "Hold a marker to examine it.", IGUI_TCA_ExamRange = "Between %1 and %2 hours",
    IGUI_TCA_ExamNotDone = "Not examined", IGUI_TCA_ExamNeedThermo = "You need a thermometer.",
    IGUI_TCA_ExamTooWideTag = "(too wide)", IGUI_TCA_CauseUnknown = "Cause not given",
    IGUI_TCA_Cuts = "Cuts: %1", IGUI_TCA_Progress = "Progress: %1", IGUI_TCA_Accuracy = "Accuracy: %1",
    IGUI_TCA_OrgansDone = "Organs removed: %1 / %2", IGUI_TCA_OrgansDamaged = "Organs damaged: %1",
    IGUI_TCA_Tool = "Tool: %1", IGUI_TCA_Ribs = "Ribs cut: %1", IGUI_TCA_SkinOpened = "Skin pulled back: %1",
    IGUI_TCA_Tears = "Tears: %1", IGUI_TCA_Stop = "Stop", IGUI_TCA_Finish = "Finish",
    IGUI_TCA_ReportTitle = "Autopsy report", IGUI_TCA_ReportScore = "Score: %1", IGUI_TCA_Grade1 = "Excellent",
    IGUI_TCA_NoValue = "Nothing to fill",
    UI_ZeD_Prompt_Hold = "%1 (hold)",
}
local function fill(s, ...)
    local args = { ... }
    for i = 1, #args do s = s:gsub("%%" .. i, (tostring(args[i]):gsub("%%", "%%%%"))) end
    return s
end
local textArgs = {}
getText = function(key, ...) textArgs[key] = select("#", ...); local s = WORDS[key]; if not s then return key end; return fill(s, ...) end

-- a panel: what ISPanel gives the windows and the card
local drawn = {}
local function count(k) drawn[k] = (drawn[k] or 0) + 1 end
local Panel = {}
Panel.__index = Panel
function Panel:derive(name) local c = setmetatable({}, { __index = self }); c.__index = c; c.Type = name; return c end
function Panel:new(x, y, w, h)
    local o = setmetatable({}, self)
    o.x, o.y, o.width, o.height, o.visible, o.children = x, y, w, h, true, {}
    return o
end
function Panel:initialise() end
function Panel:instantiate() end
function Panel:createChildren() end
function Panel:prerender() count("panel.prerender") end
function Panel:render() count("panel.render") end
function Panel:setWidth(w) self.width = w end
function Panel:setHeight(h) self.height = h end
function Panel:getWidth() return self.width end
function Panel:getHeight() return self.height end
function Panel:setX(x) self.x = x end
function Panel:setY(y) self.y = y end
function Panel:getX() return self.x end
function Panel:getY() return self.y end
function Panel:getAbsoluteX() return self.x end
function Panel:getAbsoluteY() return self.y end
local MX, MY = -1, -1
function Panel:getMouseX() return MX end
function Panel:getMouseY() return MY end
function Panel:setVisible(v) self.visible = v and true or false end
function Panel:getIsVisible() return self.visible end
function Panel:addChild(c) c.parent = self; self.children[#self.children + 1] = c end
function Panel:setWantKeyEvents(v) self.wantKeys = v end
function Panel:drawRect() count("drawRect") end
local texts = {}
function Panel:drawText(s) count("drawText"); texts[#texts + 1] = s end
function Panel:drawTextRight() count("drawText") end
function Panel:drawTextCentre() count("drawText") end
function Panel:setStencilRect() end
function Panel:clearStencilRect() end
function Panel:onMouseWheel(d) self.wheel = (self.wheel or 0) + d; return true end
ISPanel = Panel

ISUI3DModel = Panel:derive("ISUI3DModel")
function ISUI3DModel:setState(s) self.state = s end
function ISUI3DModel:setDirection(d) self.dir = d end
function ISUI3DModel:setIsometric(v) self.iso = v end
function ISUI3DModel:setZoom(z) self.zoom = z end
function ISUI3DModel:setYOffset(y) self.yoff = y end
function ISUI3DModel:setSurvivorDesc(d) self.desc = d end

-- ---------------------------------------------------------------------------
-- ZeD, faked: its tokens in units (PX: ZeD's scale), its parts recording what they were given
-- ---------------------------------------------------------------------------
local PX = 1
local function col(r, g, b) return { r = r, g = g, b = b, a = 1 } end
local T = {
    px = function(n) return math.floor(n * PX + 0.5) end,
    fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", fontF4 = "F4", fontF5 = "F5",
    text = col(0.83, 0.83, 0.85), textDim = col(0.5, 0.5, 0.5), textHead = col(0.65, 0.65, 0.65),
    textSec = col(0.45, 0.45, 0.45), accent = col(0.83, 0.57, 0.16), accentBright = col(0.9, 0.65, 0.2),
    danger = col(0.77, 0.25, 0.25), warning = col(0.77, 0.56, 0.25), positive = col(0.29, 0.6, 0.35),
    base = col(0.1, 0.1, 0.12), surf1 = col(0.13, 0.13, 0.15), surf2 = col(0.16, 0.16, 0.18),
    surf3 = col(0.2, 0.2, 0.22), surf4 = col(0.25, 0.25, 0.27), borderS = col(0.3, 0.3, 0.3),
    border = col(0.2, 0.2, 0.2), hover = { r = 1, g = 1, b = 1, a = 0.1 }, hair = 1, borderW = 1,
    line = function(n) return n end,
}
local function setScale(s)
    PX = s
    T.titleBarH, T.closeBoxSz, T.tabH, T.buttonH = T.px(20), T.px(11), T.px(24), T.px(26)
    T.sp = { sm = T.px(6), tabPadX = T.px(8) }
end
setScale(1)
local FONT_H = { F1 = 14, F2 = 16, F3 = 18, F4 = 16, F5 = 13 }
local defaults = {}
local safeOn = false
local rows, dots, hollows, prompts, marks, promptFonts, shells, cut, promptHs = {}, {}, {}, {}, {}, {}, {}, {}, {}
ZeD = {
    T = T,
    TM = {
        getFontHeight = function(_, f) return math.floor((FONT_H[f] or 16) * PX + 0.5) end,
        MeasureStringX = function(_, f, s) return math.floor(#tostring(s) * 7 * PX + 0.5) end,
    },
    trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end,
    tr = function(k, ...) local s = defaults[k] or WORDS[k] or k; return fill(s, ...) end,
    Safe = { on = function(k) return safeOn and k == "windows" end },
    Focus = { mark = function(p, x, y, w, h, o) marks[#marks + 1] = { x = x, y = y, w = w, h = h } end, drawOverlay = function() end },
    Atoms = {
        surfaceFill = function() count("fill") end,
        frame = function() count("frame") end,
        drawDividerH = function() end,
        drawScrollThumb = function() end,
        wrapText = function(s, f, w)
            -- (words onto lines no wider than w, as the real one)
            local out, line = {}, ""
            for word in tostring(s):gmatch("%S+") do
                local try = (line == "") and word or (line .. " " .. word)
                if line ~= "" and ZeD.TM:MeasureStringX(f, try) > (w or 1e9) then out[#out + 1] = line; line = word else line = try end
            end
            if line ~= "" then out[#out + 1] = line end
            return out
        end,
        truncateText = function(s, f, w)
            if ZeD.TM:MeasureStringX(f, s) <= w then return s end
            cut[#cut + 1] = s
            return s:sub(1, 3) .. "..."
        end,
        drawStatusDot = function(p, x, y, c) dots[#dots + 1] = c end,
        drawStatusHollow = function(p, x, y, c) hollows[#hollows + 1] = c end,
        drawHoverShell = function(p, x, y, w, h) count("shell"); shells[#shells + 1] = { x = x, y = y, w = w, h = h, pw = p.width, ph = p.height } end,
        hoverBoxPlace = function(p, x, y) return x, y end,
        mouseIn = function() return false end,
        textCase = function(s) return s end,
        closeBoxRect = function(x, y, r) r = r or {}; r.x, r.y, r.w, r.h = x, y, T.closeBoxSz, T.closeBoxSz; return r end,
        inCloseBox = function(r, x, y) return r ~= nil and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end,
        drawCloseBox = function() count("closeBox") end,
    },
    Molecules = {
        drawWindowTitleBar = function() count("title") end,
        bandH = function() return T.buttonH + T.px(10) end,
        buttonW = function() return T.px(90) end,
        drawBand = function(p, x, y, w, spec)
            local out = { buttons = {} }
            local n = #spec.buttons
            for i, b in ipairs(spec.buttons) do
                out.buttons[i] = { x = w - (n - i + 1) * T.px(100), y = y + T.px(5), w = T.px(90), h = T.buttonH, id = b.id }
            end
            return T.buttonH + T.px(10), out
        end,
        drawTab = function() return T.px(90) end,
        drawPopupMenu = function() count("popup") end,
        drawButton = function() count("button") end,
        drawGlyphPrompts = function(p, x, y, h, list, font)
            if p.width then prompts[#prompts + 1] = list; promptFonts[#promptFonts + 1] = font or "F5"; promptHs[#promptHs + 1] = h end
            -- (as the real one: a picture about the band's height, a gap, the words, the gap after)
            for _, pr in ipairs(list) do x = x + h + T.px(3) + ZeD.TM:MeasureStringX(font or "F5", pr.label or "") + T.sp.sm * 2 end
            return x
        end,
        drawFactsRuleThin = function() return 1 end,
        drawFactsRow = function(p, x, y, w, label, value, cls, sub) rows[#rows + 1] = { label, value, cls, sub }; return 18 end,
    },
}
local sections = {}
ZeD.ItemCard = { addSection = function(id, def) sections[id] = def; return true end }

-- ---------------------------------------------------------------------------
-- the mod, faked: its two windows with the fields and methods the support file reads
-- ---------------------------------------------------------------------------
local calls = {}
local function rec(k, v) calls[#calls + 1] = { k = k, v = v } end
local function last(k) for i = #calls, 1, -1 do if calls[i].k == k then return calls[i].v end end end
local function nCalls(k) local n = 0; for _, c in ipairs(calls) do if c.k == k then n = n + 1 end end; return n end

TCA_UIDrag = { update = function() end }
TCA = {
    Exam = {
        posToHours = function(p) return p * 100 end, hoursToPos = function(h) return h / 100 end,
        formatHours = function(h) return tostring(h) end, TICKS = { 1, 10, 50 },
    },
    Wounds = { REGION_ORDER = { "head", "torso" }, getCauseResult = function() return nil end },
    Knowledge = { TIERS = { { lines = { 1 }, book = "Base.Book", level = 2 } }, hasTier = function() return true end },
    Autopsy = {
        countPreDamage = function() return 0 end, countRibs = function() return 0 end, RIBS = { 1, 2, 3 },
        isCrudeBlade = function() return false end, isDullBlade = function() return false end,
        getGradeIndex = function() return 1 end,
    },
    Organs = { LIST = { 1, 2 } },
}

TCA_ExamUI = Panel:derive("TCA_ExamUI")
local E = TCA_ExamUI
E.ORDER = { "temp", "jaw", "arm" }
E.ZONES = { temp = { radius = 9, x = 0, y = 250 }, jaw = { radius = 9, x = 0, y = 40 }, arm = { radius = 9, x = -70, y = 200 },
    head = { radius = 9, x = 0, y = 20 }, torso = { radius = 9, x = 0, y = 200 } }
E.VIEW = { x1 = -130, y1 = 0, x2 = 130, y2 = 510 }
E.WARN_MS, E.SCROLL_W, E.HANDLE_GAP, E.RIGOR_RESIST = 1500, 6, 0.05, 0.5
E.PULL = { jaw = 18, arm = 70 }
function E:initialise()
    self.k = 1
    self.mode, self.done, self.texts, self.values = "notes", {}, {}, {}
    self.minPos, self.maxPos, self.scroll = 0.2, 0.6, 0
    self.hasThermometer = true
    self.viewX, self.viewY, self.viewW, self.viewH = 20, 50, 300, 470
end
function E:createChildren()
    for _, k in ipairs({ "closeButton", "concludeButton", "guideButton", "woundsButton", "causeButton", "causeCombo" }) do
        self[k] = Panel:new(0, 0, 10, 10)
        self:addChild(self[k])
    end
    self.causeCombo.options = { { text = "Bitten" }, { text = "Shot" } }
    self.causeCombo.selected = 1
end
function E:setView(view)
    local fw, fh = view.x2 - view.x1, view.y2 - view.y1
    self.scale = math.min(self.viewW / fw, self.viewH / fh)
    self.offX = self.viewX + (self.viewW - fw * self.scale) / 2 - view.x1 * self.scale
    self.offY = self.viewY + (self.viewH - fh * self.scale) / 2 - view.y1 * self.scale
end
function E:toScreen(x, y) return self.offX + x * self.scale, self.offY + y * self.scale end
function E:getZoneIds()
    if self.mode == "wounds" then return { "head", "torso" } end
    if self.mode == "guide" then return {} end
    return E.ORDER
end
function E:getMarkerIds() return self:getZoneIds() end
function E:getZoneScreen(id) local z = E.ZONES[id]; return self:toScreen(z.x, z.y) end
function E:isPull(id) return E.PULL[id] ~= nil end
function E:zoneAt(x, y)
    for _, id in ipairs(self:getZoneIds()) do
        local zx, zy = self:getZoneScreen(id)
        local r = E.ZONES[id].radius * self.k
        if (x - zx) ^ 2 + (y - zy) ^ 2 <= r * r then return id end
    end
end
function E:getHoverZone() if self.press then return self.press.zone end; return self:zoneAt(self:getMouseX(), self:getMouseY()) end
function E:getZoneLabel(id) return id end
function E:getZoneHint() return "hint" end
function E:getObservationAge() return nil end
function E:hasFoundBite() return false end
function E:canConcludeCause() return self.canCause == true end
function E:isRangeTooWide() return self.maxPos - self.minPos > 0.5 end
function E:posToBarX(p) return self.barX1 + p * (self.barX2 - self.barX1) end
function E:setScroll(s) self.scroll = s end
function E:getScrollThumb() return nil end
function E:setMode(m) self.mode = m; rec("setMode", m) end
function E:onCloseClick() self.press = nil; self.finished = true end
function E:onConcludeClick() self.concluded = true end
function E:onCauseClick() self.causeGivenClick = true end
function E:onMouseDown(x, y)
    rec("exam.down", { x, y })
    local z = self:zoneAt(x, y)
    if z then self.press = { zone = z, x = x, y = y, pull = 0, progress = 0 } end
    return true
end
function E:onMouseUp(x, y) rec("exam.up", { x, y }); self.press = nil; return true end
function E:onMouseUpOutside() end
for _, n in ipairs({ "refreshTools", "updatePress", "updateDrag", "updateScrollDrag", "updateEdit", "updateConcludeButton",
    "updateCauseControls", "drawLivorPatch", "drawZones", "drawThermometer", "fillCircleScreen", "drawArc", "thickLineScreen" }) do
    E[n] = function() end
end
function E:prerender() rec("exam.origPrerender", true) end
function E:render() rec("exam.origRender", true) end
function E:getZoneColor() return "orig" end
function E:drawPress() end
function E:drawZoneTooltip() rec("exam.tooltip", true) end
function E:closeSilently() self.closed = true end
function E:getNotesContentTop() return -1 end
function E:getNotesContentH() return -1 end

TCA_AutopsyUI = Panel:derive("TCA_AutopsyUI")
local AU = TCA_AutopsyUI
AU.VIEW_Y_INCISION = { x1 = -100, y1 = 0, x2 = 100, y2 = 300 }
AU.REF_SCALE, AU.MSG_MS, AU.OPEN_Y1, AU.OPEN_Y2 = 1.5, 3000, 110, 220
function AU:initialise()
    self.stage, self.ribs, self.attachCut, self.messages, self.cuts = "incision", {}, {}, {}, 0
    self.viewX, self.viewY, self.viewW, self.viewH = 20, 50, 400, 440
end
function AU:createChildren() self.finishButton = Panel:new(0, 0, 10, 10); self:addChild(self.finishButton) end
AU.setView = E.setView
AU.toScreen = E.toScreen
function AU:getTitleText() return "Autopsy" end
function AU:getMissingToolText() return self.missing end
function AU:getInstructionText() return "Cut along the line" end
function AU:getProgress() return 0.5 end
function AU:getAccuracy() return 0.9 end
function AU:getTremorLabel() return "Steady" end
function AU:getTremorAmplitude() return 0 end
function AU:isBladeIncision() return false end
function AU:currentStartPoint() return self:toScreen(0, 40) end
function AU:isSideOpen() return false end
function AU:getEdgeScreenX(side) return (self:toScreen(side == "left" and -10 or 10, 0)) end
function AU:getRibScreen(i) return self:toScreen(i * 5, 100) end
function AU:getCurrentOrgan() return nil end
function AU:countAttachesLeft() return 0 end
function AU:isOscillating() return false end
function AU:isMouseInside() return false end
function AU:isToolShown() return true end
function AU:getHoverOrgan() return self.hoverOrgan end
function AU:getOrganTooltipLines() return { { text = "Heart", color = col(1, 1, 1) }, { text = "Damaged (1)", color = col(1, 0.45, 0.4) } } end
function AU:getReportLines() return { { label = "Cuts", value = "0" } }, 80 end
function AU:updateStage() rec("autopsy.updateStage", true) end
function AU:onFinishClick() self.cutting = false; self.finished = true end
function AU:onMouseDown(x, y) rec("autopsy.down", { x, y }); return true end
function AU:onMouseUp(x, y) rec("autopsy.up", { x, y }); return true end
function AU:onMouseUpOutside() end
for _, n in ipairs({ "drawBody", "drawLayers", "drawIncisions", "drawOpening", "drawRibs", "drawPlastron", "drawOrgans", "drawTool" }) do
    AU[n] = function() end
end
function AU:prerender() rec("autopsy.origPrerender", true) end
function AU:render() rec("autopsy.origRender", true) end
function AU:closeSilently() self.closed = true end

-- the tooltip's lines and the corpse preview
local TEXT, GOOD, BAD, INF = col(0.8, 0.8, 0.8), col(0.55, 0.9, 0.6), col(1, 0.45, 0.4), col(0.75, 0.6, 0.85)
local askedFor
TCA.ItemTooltip = {
    TEXT = TEXT, GOOD = GOOD, BAD = BAD, INFECTED = INF,
    getItemLines = function(item, tooltip)
        askedFor = tooltip and tooltip.getCharacter and tooltip:getCharacter()
        return item.lines
    end,
}
TCA.CorpsePreview = {
    DIRECTIONS = { "S", "SW", "W" }, TURN_MS = 900, ZOOM = -3, Y_OFFSET = 0,
    isHumanCorpse = function(item) return item.corpse == true end,
    buildDesc = function(item) return { of = item } end,
}
local previewOn = true
TCA_UIScale = { isCorpsePreviewEnabled = function() return previewOn end }

-- ---------------------------------------------------------------------------
-- the support file
-- ---------------------------------------------------------------------------
local SRC = slurp("42/media/lua/client/ZeD/ModSupport/TheCoroner.lua")
assert(loadstring(SRC))()
local C = ZeD.ModSupport.Coroner
ok(C ~= nil and C.Exam ~= nil and C.Autopsy ~= nil and C.Cards ~= nil, "0: the file loads with the mod on")
ok(TCA_ExamUI._zedCoroner and TCA_AutopsyUI._zedCoroner, "0: both windows wrapped at load")
ok(sections.thecoroner ~= nil and sections.thecoroner.draw ~= nil, "0: the card section registered")
for _, f in ipairs(onStart) do f() end
ok(true, "0: wrapping again at game start is harmless")
local X, Y, K = C.Exam, C.Autopsy, C.Cards

local function newExam()
    local ui = TCA_ExamUI:new(0, 0, 800, 600)
    ui.character = player
    ui:initialise()
    ui:createChildren()
    return ui
end
local function newAutopsy()
    local ui = TCA_AutopsyUI:new(0, 0, 800, 600)
    ui.character = player
    ui:initialise()
    ui:createChildren()
    return ui
end
local function frame(ui) ui:prerender(); ui:render() end

-- 1: the examination's layout at three screens
for _, sc in ipairs({ { 1024, 576, 1 }, { 1280, 720, 1 }, { 1920, 1080, 1 }, { 3840, 2160, 1.75 } }) do
    SW, SH = sc[1], sc[2]
    setScale(sc[3])
    local ui = newExam()
    local tag = " (" .. SW .. "x" .. SH .. ")"
    ok(ui._zed == true, "1: ZeD draws the examination" .. tag)
    ok(ui.x >= 0 and ui.y >= 0 and ui.x + ui.width <= SW and ui.y + ui.height <= SH, "1: the window is on the screen" .. tag)
    ok(ui.viewX > 0 and ui.viewY > T.titleBarH and ui.viewX + ui.viewW < ui.notesX, "1: the view under the title, left of the side" .. tag)
    ok(ui.notesX + ui.notesW <= ui.width, "1: the side inside the window" .. tag)
    ok(ui.rangeY >= ui.viewY + ui.viewH and ui.barY > ui.rangeY, "1: the timeline under the view" .. tag)
    local L = ui._zedL
    local ticksEnd = ui.barY + ui.barH + T.px(4) + T.px(2) + ZeD.TM:getFontHeight("F1")
    ok(ticksEnd <= ui.height - L.bandH - L.helpH, "1: the ticks' names above the help band" .. tag)
    ok(ui.barX1 > 0 and ui.barX2 < ui.width and ui.barX1 < ui.barX2, "1: the bar inside the window" .. tag)
    ok(near(ui.k, T.px(100) / 100), "1: the mod's scale is ZeD's" .. tag)
    ok(ui.scale and ui.scale > 0 and ui.offX > ui.viewX - 1, "1: the mod's camera set to the new view" .. tag)
    ok(not ui.closeButton.visible and not ui.causeCombo.visible and not ui.guideButton.visible, "1: the mod's buttons hidden" .. tag)
    ok(ui.wantKeys == true, "1: the window takes Escape" .. tag)
    local okDraw = true
    for _, mode in ipairs({ "notes", "wounds", "guide" }) do
        ui.mode = mode
        ui.canCause = (mode == "wounds")
        local good, err = pcall(frame, ui)
        if not good then okDraw = false; print(err) end
    end
    ok(okDraw, "1: every tab draws" .. tag)
    ok(nCalls("exam.origPrerender") == 0 and nCalls("exam.origRender") == 0, "1: the mod's own drawing not called" .. tag)
end
SW, SH = 1920, 1080
setScale(1)

-- 2: the close box, the keycaps' hits, Escape
local ui = newExam()
frame(ui); frame(ui)
local hasClose, hasConclude = false, false
for _, h in ipairs(ui._zedHits) do
    if h.kind == "btn" and h.id == "close" then hasClose = true end
    if h.kind == "btn" and h.id == "conclude" then hasConclude = true end
end
ok(hasClose and hasConclude, "2: Close and Conclude are keycaps the mouse can press")
local cb = ui._zedClose
ui:onMouseDown(cb.x + 1, cb.y + 1)
ui:onMouseUp(cb.x + 1, cb.y + 1)
ok(ui.finished == true, "2: the close box closes")
ui.finished = nil
ok(ui:isKeyConsumed(Keyboard.KEY_ESCAPE) == true, "2: Escape is the window's")
ui:onKeyPress(Keyboard.KEY_ESCAPE)
ok(ui.finished == true, "2: Escape closes")
ui.finished = nil
local nDown = nCalls("exam.down")
ui:onMouseDown(ui.viewX + 5, ui.viewY + 5)
ok(nCalls("exam.down") == nDown + 1, "2: a press in the view is the mod's")
ui:onMouseUp(ui.viewX + 5, ui.viewY + 5)
ui:drawZoneTooltip()
ok(nCalls("exam.tooltip") == 0, "2: no hover tooltip in ZeD")
ok(ui:getZoneColor("jaw", false) == T.accent and ui:getZoneColor("jaw", true) == T.accentBright, "2: markers in the accent, no pulse")
ui.hasThermometer = false
ok(ui:getZoneColor("temp", false) == T.danger, "2: the thermometer's marker in danger without one")
ui.hasThermometer = true
ok(ui:getNotesContentTop() == X.listTop(ui) and ui:getNotesContentH() == X.listH(ui), "2: the mod's list reads ZeD's list box")

-- 3: the pad on the examination
C.qaPad, C.qaHeld, C.qaStick = true, false, nil
ui = newExam()
frame(ui)
ok(ui._zedPad == true, "3: the pad drives")
ok(ui._zedFoc and ui._zedFoc.kind == "zone" and ui._zedFoc.id == "temp", "3: it lands on the first test not done")
local tx, ty = ui:getZoneScreen("temp")
ok(near(ui:getMouseX(), tx) and near(ui:getMouseY(), ty), "3: the stand-in pointer is on the marker")
ok(#prompts > 0, "3: the pad's prompts in the help band")
ui:onJoypadDown(Joypad.AButton)
local d = last("exam.down")
ok(d and near(d[1], tx) and near(d[2], ty) and ui.press and ui.press.zone == "temp", "3: A down is the mod's press on the marker")
C.qaHeld = true
local nUp = nCalls("exam.up")
frame(ui)
ok(nCalls("exam.up") == nUp, "3: held, no release")
C.qaHeld = false
frame(ui)
ok(nCalls("exam.up") == nUp + 1 and ui.press == nil, "3: A let go is the mod's release")
ui.done.temp = true
ui._zedFoc = nil
frame(ui)
ok(ui._zedFoc.id == "jaw", "3: next time it lands on the next test not done")
-- a pull: the jaw goes down with the stick
ui:onJoypadDown(Joypad.AButton)
C.qaHeld, C.qaStick = true, { 0, 1 }
frame(ui)
local jx, jy = ui:getZoneScreen("jaw")
ok(near(ui:getMouseY(), jy + 18 * ui.k * 1.1), "3: a pull follows the stick (the mod's full pull and a little)")
C.qaHeld, C.qaStick = false, nil
frame(ui)
-- the D-pad walks the stops
local before = ui._zedFoc.id
ui:onJoypadDirDown()
ok(ui._zedFoc ~= nil and not (ui._zedFoc.kind == "zone" and ui._zedFoc.id == before), "3: down moves to another stop")
for _ = 1, 10 do ui:onJoypadDirDown() end
ok(ui._zedFoc.kind == "bar" or ui._zedFoc.kind == "btn", "3: the stops below the body are reached")
-- the timeline
ui._zedFoc = { kind = "bar", id = "bar" }
ui._zedHandle = nil
ui.minPos, ui.maxPos = 0.2, 0.6
frame(ui)
ui:onJoypadDirRight()
ok(near(ui.minPos, 0.21), "3: right moves the low handle a step")
ui:onJoypadDown(Joypad.AButton)
ok(ui._zedHandle == "max", "3: A swaps to the other handle")
ui:onJoypadDirLeft()
ok(near(ui.maxPos, 0.59), "3: left moves the high handle a step")
ui.maxPos = ui.minPos + 0.05
ui:onJoypadDirLeft()
ok(near(ui.maxPos, ui.minPos + 0.05), "3: the handles keep the mod's gap (the high one)")
ui._zedHandle = "min"
ui.minPos = ui.maxPos - 0.05
ui:onJoypadDirRight()
ok(near(ui.minPos, ui.maxPos - 0.05), "3: the handles keep the mod's gap (the low one)")
ui._zedHandle = "max"
ui.minPos = 0.2
ui.maxPos = 0.6
C.qaStick = { 1, 0 }
ui._zedPadAt = now
now = now + 250
frame(ui)
ok(near(ui.maxPos, 0.6 + X.BAR_SPEED * 0.1), "3: the stick moves the handle at its speed (a frame counts at most 0.1 s)")
C.qaStick = nil
local L3 = ui._zedL
-- X, Y and B
ui.minPos, ui.maxPos = 0, 1
ui:onJoypadDown(Joypad.XButton)
ok(not ui.concluded, "3: X does not conclude while the range is too wide")
ui.minPos, ui.maxPos = 0.2, 0.4
ui:onJoypadDown(Joypad.XButton)
ok(ui.concluded == true, "3: X concludes")
ui:onJoypadDown(Joypad.YButton)
ok(ui.mode == "wounds", "3: Y to Wounds")
ui:onJoypadDown(Joypad.YButton)
ok(ui.mode == "guide", "3: Y to the cheat sheet")
ui:onJoypadDown(Joypad.YButton)
ok(ui.mode == "notes", "3: Y back to Findings")
ui:onJoypadDown(Joypad.BButton)
ok(ui.finished == true, "3: B closes")
-- the cause of death by the pad
ui.finished = nil
ui.mode, ui.canCause = "wounds", true
frame(ui); frame(ui)
ui._zedFoc = { kind = "combo", id = "combo" }
ui:onJoypadDirRight()
ok(ui.causeCombo.selected == 2, "3: right steps the cause")
ui:onJoypadDirRight()
ok(ui.causeCombo.selected == 1, "3: and wraps round")
ui._zedFoc = { kind = "btn", id = "cause" }
ui:onJoypadDown(Joypad.AButton)
ok(ui.causeGivenClick == true, "3: A on its Conclude gives it")
C.qaPad = nil
frame(ui)
ok(ui._zedPad == false, "3: the pointer drives again once the pad is gone")

-- 4: safe mode: the mod's own window
safeOn = true
ui = newExam()
ok(ui._zed == false, "4: safe mode leaves the examination to the mod")
local nOrig = nCalls("exam.origPrerender")
frame(ui)
ok(nCalls("exam.origPrerender") == nOrig + 1 and nCalls("exam.origRender") >= 1, "4: the mod draws it")
ok(ui:getNotesContentTop() == -1, "4: and keeps its own list")
safeOn = false

-- 5: the autopsy's layout and stages
for _, sc in ipairs({ { 1024, 576, 1 }, { 1280, 720, 1 }, { 1920, 1080, 1 }, { 3840, 2160, 1.75 } }) do
    SW, SH = sc[1], sc[2]
    setScale(sc[3])
    local au = newAutopsy()
    local tag = " (" .. SW .. "x" .. SH .. ")"
    ok(au._zed == true, "5: ZeD draws the autopsy" .. tag)
    ok(au.x >= 0 and au.y >= 0 and au.x + au.width <= SW and au.y + au.height <= SH, "5: the window is on the screen" .. tag)
    ok(au.viewX > 0 and au.viewX + au.viewW < au.width and au.viewY > T.titleBarH, "5: the view inside the window" .. tag)
    local L = au._zedL
    ok(au.infoY + L.factsH <= au.height - L.bandH - L.helpH, "5: the facts above the help band" .. tag)
    ok(near(au.g, au.scale / AU.REF_SCALE), "5: the mod's speed scale set" .. tag)
    local okDraw = true
    for _, st in ipairs({ "incision", "open", "ribs", "plastron", "organs", "done" }) do
        au.stage = st
        au.hoverOrgan = (st == "organs") and {} or nil
        local good, err = pcall(frame, au)
        if not good then okDraw = false; print(err) end
    end
    ok(okDraw, "5: every stage draws" .. tag)
    ok(not au.finishButton.visible, "5: the mod's button hidden" .. tag)
end
SW, SH = 1920, 1080
setScale(1)
ok(nCalls("autopsy.origPrerender") == 0 and nCalls("autopsy.updateStage") > 0, "5: the mod's rules run, its drawing does not")
dots = {}
local au = newAutopsy()
au.stage, au.hoverOrgan = "organs", {}
au.messages = { { text = "You nicked the organ", time = now } }
frame(au)
ok(#dots >= 1 and dots[#dots] == T.danger, "5: the organ card's red line gets a danger square")
au.missing = "You need a scalpel."
frame(au)
au.missing = nil

-- 6: the autopsy's pad
C.qaPad, C.qaHeld, C.qaStick = true, false, nil
au = newAutopsy()
frame(au)
local sx, sy = au:currentStartPoint()
ok(au._zedPad and near(au:getMouseX(), sx) and near(au:getMouseY(), sy), "6: the tool starts where the cut starts")
C.qaStick = { 1, 0 }
au._zedPadAt = now
now = now + 50
frame(au)
ok(near(au:getMouseX(), sx + Y.FULL_SPEED * au.g * 50), "6: a full push moves the tool at the set speed")
now = now + 100000
for _ = 1, 200 do au._zedPadAt = now - 100; frame(au) end
ok(au:getMouseX() <= au.viewX + au.viewW - 1, "6: the tool never leaves the view")
C.qaStick = nil
au:onJoypadDown(Joypad.AButton)
local ad = last("autopsy.down")
ok(ad and near(ad[1], au:getMouseX()), "6: A down is the mod's press where the tool is")
C.qaHeld = true; frame(au)
C.qaHeld = false
local nAU = nCalls("autopsy.up")
frame(au)
ok(nCalls("autopsy.up") == nAU + 1, "6: A let go is the mod's release")
au:onJoypadDown(Joypad.XButton)
ok(near(au:getMouseX(), sx) and near(au:getMouseY(), sy), "6: X takes the tool back to the start")
local bx = au:getMouseX()
au:onJoypadDirLeft()
ok(near(au:getMouseX(), bx - Y.NUDGE * au.g), "6: the D-pad nudges the tool")
au.stage = "ribs"
au:onJoypadDown(Joypad.XButton)
local rx, ry = au:getRibScreen(1)
ok(near(au:getMouseY(), ry), "6: X in the ribs goes to a rib not cut")
au:onJoypadDown(Joypad.BButton)
ok(au.finished == true, "6: B stops")
au.finished = nil
au.stage = "done"
au:onJoypadDown(Joypad.AButton)
ok(au.finished == true, "6: A on the report finishes")
au.finished = nil
au:onKeyPress(Keyboard.KEY_ESCAPE)
ok(au.finished == true, "6: Escape stops")
C.qaPad = nil
au.finished = nil
au.stage = "incision"
frame(au); frame(au)
local fh = nil
for _, h in ipairs(au._zedHits) do if h.id == "finish" then fh = h end end
ok(fh ~= nil, "6: Stop is a keycap the mouse can press")
au:onMouseDown(fh.x + 1, fh.y + 1); au:onMouseUp(fh.x + 1, fh.y + 1)
ok(au.finished == true, "6: pressing it stops")
au.finished, au.cutting = nil, true
local nAD = nCalls("autopsy.down")
au:onMouseDown(fh.x + 1, fh.y + 1)
ok(nCalls("autopsy.down") == nAD + 1, "6: while cutting every press is the mod's")
au.cutting = nil

-- 7: the mod's words and colors
ok(C.labelOf("IGUI_TCA_OrgansDone") == "Organs removed", "7: a label from a line with two values")
ok(C.labelOf("IGUI_TCA_Cuts") == "Cuts", "7: a label from 'Cuts: %1'")
ok(C.labelOf("IGUI_TCA_NoValue") == nil and C.labelOf("IGUI_TCA_Missing") == nil, "7: no label from a line without a value")
ok(C.colorStatus(BAD) == "bad" and C.colorStatus(GOOD) == "good" and C.colorStatus(TEXT) == nil, "7: the mod's colors as statuses")

-- 8: the item card
local drawer = Panel:new(0, 0, 400, 600)
local card = Panel:new(5, 7, 330, 400)
drawer:addChild(card)
card._headH, card.playerNum = 40, 0
function card:viewH() return self.height - self._headH - 30 end
local draw = sections.thecoroner.draw
ok(draw(card, { lines = nil }, 10, 60, 300, false) == 0, "8: nothing for an item the mod has no lines for")
rows, dots, hollows = {}, {}, {}
askedFor = nil
local organ = { lines = { { text = "Appearance: discolored and soft", color = TEXT }, { text = "Damaged (2)", color = BAD },
    { text = "Blackened, hardened tissue", color = INF } } }
local h = draw(card, organ, 10, 60, 300, false)
ok(h > 0, "8: an organ gets the section")
ok(askedFor == player, "8: the mod is asked about the card's player")
ok(rows[1] and rows[1][1] == "The Coroner" and rows[1][2] == "", "8: the section's heading")
ok(rows[2] and rows[2][1] == "Appearance" and rows[2][2] == "discolored and soft" and rows[2][3] == nil, "8: 'Label: value' is a facts row")
ok(#dots == 1 and dots[1] == T.danger, "8: a bad line gets a danger square")
ok(#hollows == 1 and hollows[1] == T.danger, "8: the infection gets a hollow danger square")
ok(card._zedTcaModel == nil, "8: no picture for an organ")
rows = {}
draw(card, { lines = { { text = "Active: 2.0 h left", color = GOOD } } }, 10, 60, 300, false)
ok(rows[2] and rows[2][1] == "Active" and rows[2][3] == "good", "8: a good facts row gets the good class")
ok(K.split("A label far too long to be a label: x") == nil and K.split("Damaged (2)") == nil, "8: long or plain lines stay words")
-- the corpse: the model sits on the card's holder, after the card (the card draws its body over its own children)
local corpse = { corpse = true }
card.item = corpse
local hc = draw(card, corpse, 10, 50, 300, false)
local m = card._zedTcaModel
ok(m ~= nil and m.parent == drawer and drawer.children[#drawer.children] == m, "8: a corpse gets its model, on the card's holder after the card")
ok(m and m.visible and m.desc and m.desc.of == corpse, "8: shown, dressed as the corpse")
ok(m and m.x > card.x + 10 and m.x + m.width < card.x + 310 and m.y > card.y + 50, "8: inside the well (the card's place in the holder added)")
ok(hc >= T.px(K.WELL_H), "8: the section makes room for the well")
ok(m and m.state == "idle" and m.iso == false and m.zoom == -3, "8: the mod's own pose and zoom")
local dir0 = m.dir
now = now + 1000
m._seen = now
m:prerender()
ok(m.dir ~= dir0 and m.visible, "8: it turns as the mod's preview turns")
m.wheel = nil
card.wheel = nil
m:onMouseWheel(1)
ok(card.wheel == 1, "8: the wheel over it scrolls the card")
now = now + 1000
m:prerender()
ok(not m.visible, "8: not drawn for a moment: hidden")
draw(card, corpse, 10, 50, 300, false)
ok(m.visible, "8: drawn again: shown")
card.visible = false
m:prerender()
ok(not m.visible, "8: the card hidden: hidden at once")
card.visible = true
draw(card, corpse, 10, 50, 300, false)
card.item = organ
m:prerender()
ok(not m.visible, "8: the card on another item: hidden at once")
card.item = corpse
draw(card, corpse, 10, 200, 300, false)
ok(not m.visible, "8: hidden while part of the well is out of view")
draw(card, corpse, 10, 50, 300, false)
card.item = organ
draw(card, organ, 10, 50, 300, false)
ok(not m.visible, "8: hidden for another item")
card.item = corpse
previewOn = false
local hOff = draw(card, corpse, 10, 50, 300, false)
ok(hOff == 0 and not m.visible, "8: the mod's option off: no picture")
previewOn = true
draw(card, corpse, 10, 50, 300, false)
safeOn = true
ok(draw(card, corpse, 10, 50, 300, false) == 0 and not m.visible, "8: safe mode: nothing")
safeOn = false
-- a short card (1280x800): the well fits its view, so scrolled to it the picture shows
local short = Panel:new(0, 0, 330, 220)
short._headH, short.playerNum, short.item = 40, 0, corpse
function short:viewH() return self.height - self._headH - 30 end
drawer:addChild(short)
local hs = draw(short, corpse, 10, 15, 300, false)   -- (scrolled to the well)
local ms = short._zedTcaModel
ok(ms and ms.visible and hs < T.px(K.WELL_H), "8: a short card's well fits its view and shows the picture")
ok(ms and ms ~= m, "8: each card its own picture")

-- 10: QA's five (Dec 8 2026)
-- 1 the mod's lines asked for with stand-ins for their values (asked with none, the game logs "Missing arguments")
for _, k in ipairs({ "IGUI_TCA_Cuts", "IGUI_TCA_OrgansDone", "IGUI_TCA_Progress" }) do
    ok((textArgs[k] or 0) >= 2, "10.1: " .. k .. " asked with stand-ins")
end
-- 2 the pad's prompts in the help line's face, not the footers' micro face
promptFonts = {}
C.qaPad = true
local ex = newExam(); frame(ex)
local au2 = newAutopsy(); frame(au2)
C.qaPad = nil
local allF2 = #promptFonts >= 2
for _, f in ipairs(promptFonts) do if f ~= T.fontF2 then allF2 = false end end
ok(allF2, "10.2: both help bands draw the prompts in the help line's face")
ok(C.promptsW({ { glyph = "A", label = "Press" }, { glyph = "B", label = "Stop" } }, T.px(22)) == (T.px(22) + T.px(3) + ZeD.TM:MeasureStringX("F2", "Press") + T.sp.sm * 2) + (T.px(22) + T.px(3) + ZeD.TM:MeasureStringX("F2", "Stop") + T.sp.sm * 2),
    "10.2: the room kept is drawGlyphPrompts' own measure")
-- 4 the organ card inside the window, the window's edge drawn under it
for _, where in ipairs({ { 0.98, 0.5 }, { 0.5, 0.99 }, { 0.02, 0.02 } }) do
    shells = {}
    local o = newAutopsy()
    o.stage, o.hoverOrgan = "organs", {}
    o.bladeX, o.bladeY = o.width * where[1], o.height * where[2]
    frame(o)
    local s = shells[#shells]
    ok(s and s.x >= 0 and s.y >= 0 and s.x + s.w <= o.width and s.y + s.h <= o.height,
        "10.4: the organ card stays in the window (tool at " .. where[1] .. ", " .. where[2] .. ")")
end
ok(SRC:find('A.frame(ui, 0, 0, ui.width, ui.height, T.borderS, nil, T.line and T.line(T.borderW or 1) or nil)\n    if s == "done"', 1, true) ~= nil,
    "10.4: the window's edge is drawn before the report and the cards")
-- 5 the facts: "Skin pulled back" whole at every screen
for _, sc in ipairs({ { 1024, 576, 1 }, { 1280, 720, 1 }, { 3840, 2160, 1.75 } }) do
    SW, SH = sc[1], sc[2]
    setScale(sc[3])
    cut, texts = {}, {}
    local o = newAutopsy()
    o.stage = "open"
    frame(o)
    local whole = false
    for _, t in ipairs(texts) do if t == "Skin pulled back" then whole = true end end
    local cutSkin = false
    for _, c in ipairs(cut) do if c == "Skin pulled back" then cutSkin = true end end
    ok(whole and not cutSkin, "10.5: 'Skin pulled back' whole (" .. SW .. "x" .. SH .. ")")
end
SW, SH = 1920, 1080
setScale(1)

-- 11: QA's round 2 (Dec 8 2026): with the pad's prompts in the help line's face the autopsy's words for a step were
-- cut; its band holds two lines now, so they show whole at every screen
C.qaPad = true
for _, sc in ipairs({ { 1024, 576, 1 }, { 1280, 720, 1 }, { 1920, 1080, 1 }, { 3840, 2160, 1.75 } }) do
    SW, SH = sc[1], sc[2]
    setScale(sc[3])
    local wholeAll = true
    for _, st in ipairs({ "incision", "open", "ribs", "plastron", "organs" }) do
        cut, texts = {}, {}
        local o = newAutopsy()
        o.stage = st
        frame(o)
        for _, c in ipairs(cut) do if c:find("Hold A", 1, true) then wholeAll = false; print("  cut: " .. c) end end
    end
    ok(wholeAll, "11: the autopsy's pad words for every step whole (" .. SW .. "x" .. SH .. ")")
    local o = newAutopsy()
    ok(o.x >= 0 and o.y >= 0 and o.y + o.height <= SH, "11: the taller band still fits the screen (" .. SW .. "x" .. SH .. ")")
end
C.qaPad = nil
SW, SH = 1920, 1080
setScale(1)

-- 12: QA's round 3 (Dec 8 2026)
-- 1 the pad's glyphs one line tall in the autopsy's two-line band, the exam's size, centred in it
C.qaPad = true
for _, sc in ipairs({ { 1280, 800, 1 }, { 3840, 2160, 1.75 } }) do
    SW, SH = sc[1], sc[2]
    setScale(sc[3])
    local h1 = C.promptH()
    promptHs = {}
    local e = newExam(); frame(e)
    local eh = promptHs[#promptHs]
    promptHs = {}
    local o = newAutopsy(); frame(o)
    local ah = promptHs[#promptHs]
    ok(eh == h1 and ah == h1, "12.1: the glyphs one line tall in both windows (" .. SW .. "x" .. SH .. ": exam "
        .. tostring(eh) .. ", autopsy " .. tostring(ah) .. ", line " .. h1 .. ")")
    ok(o._zedL.helpH > h1, "12.1: the autopsy's band still two lines tall (" .. SW .. "x" .. SH .. ")")
end
SW, SH = 1920, 1080
setScale(1)
-- 2 the cut's start on the pad: X lifts a held cut and jumps (no stroke for the mod's speed); A near the start catches it
AU.START_RADIUS = 14
C.qaHeld, C.qaStick = false, nil
local a3 = newAutopsy()
a3.incisionTool, a3.g = { getDisplayName = function() return "Scalpel" end }, 0.63
frame(a3)
local s3x, s3y = a3:currentStartPoint()
a3.cutting, a3._zedHoldA = true, true
a3._zedPX, a3._zedPY = s3x + 80, s3y + 60
local nUp = nCalls("autopsy.up")
a3:onJoypadDown(Joypad.XButton)
ok(nCalls("autopsy.up") == nUp + 1 and not a3._zedHoldA, "12.2: X while a cut is held lets it go first")
ok(near(a3:getMouseX(), s3x) and near(a3:getMouseY(), s3y), "12.2: then X takes the tool to the start")
ok(near(a3.lastMouseX, s3x) and near(a3.lastMouseY, s3y), "12.2: X is a jump, not a stroke the mod reads as speed")
a3.cutting = nil
local r3 = 14 * 0.63
a3._zedPX, a3._zedPY = s3x + r3 * 1.6, s3y
a3:onJoypadDown(Joypad.AButton)
local d3 = last("autopsy.down")
ok(d3 and near(d3[1], s3x) and near(a3.bladeX, s3x), "12.2: A within twice the start ring takes the blade to the start")
a3._zedHoldA = false
a3._zedPX, a3._zedPY = s3x + r3 * 2.5, s3y
a3:onJoypadDown(Joypad.AButton)
d3 = last("autopsy.down")
ok(d3 and near(d3[1], s3x + r3 * 2.5), "12.2: A farther off presses where the tool is")
a3._zedHoldA = false
a3.stage = "ribs"
a3._zedPX, a3._zedPY = s3x + 1, s3y
a3:onJoypadDown(Joypad.AButton)
d3 = last("autopsy.down")
ok(d3 and near(d3[1], s3x + 1), "12.2: the catch is the cut's only, not the ribs'")
a3._zedHoldA = false
-- 13: QA's round 4 (Dec 8 2026): on an attachment cut the stick holds the tool within the mod's step of the cut
AU.ATTACH_MAX_STEP = 8
local a4 = newAutopsy()
frame(a4)
a4.stage, a4.cutting, a4.attachActive, a4.g = "organs", true, 1, 0.63
a4.attachWork = { 0.2 }
a4.getAttachSegmentScreen = function() return 100, 100, 300, 100 end
local maxX = 100 + (0.2 + 8 * 0.63 * Y.AHEAD / 200) * 200
C.qaStick = { 1, 0 }
a4._zedPX, a4._zedPY = 140, 104
for _ = 1, 20 do a4._zedPadAt = now - 100; frame(a4) end
ok(near(a4._zedPX, maxX), "13: a full push stops three quarters of the mod's step past the cut (" .. a4._zedPX .. ")")
ok(near(a4._zedPY, 104), "13: only along the cut: the tool's offset from the line is kept")
a4.attachWork[1] = 0.5
for _ = 1, 3 do a4._zedPadAt = now - 100; frame(a4) end
ok(a4._zedPX > maxX + 50, "13: as the cut moves on, the tool follows it")
C.qaStick = { -1, 0 }
a4._zedPadAt = now - 100; frame(a4)
local back = a4._zedPX
ok(back < 100 + (0.5 + 8 * 0.63 * Y.AHEAD / 200) * 200, "13: back along the cut is free")
a4.cutting = false
C.qaStick = { 1, 0 }
for _ = 1, 20 do a4._zedPadAt = now - 100; frame(a4) end
ok(a4._zedPX > 300, "13: no cut held: the stick moves freely")
C.qaStick = nil
C.qaPad = nil

-- 9: every word of ZeD's has a default and an English line
local EN = slurp("42/media/lua/shared/Translate/EN/UI.json")
local used, missingDef, missingEn = {}, {}, {}
for k in SRC:gmatch('"(UI_ZeD_TCA_[%w_]+)"') do used[k] = true end
for k in pairs(used) do
    if not defaults[k] then missingDef[#missingDef + 1] = k end
    if not EN:find('"' .. k .. '"', 1, true) then missingEn[#missingEn + 1] = k end
end
ok(#missingDef == 0, "9: every word has a default (" .. table.concat(missingDef, ", ") .. ")")
ok(#missingEn == 0, "9: every word is in EN UI.json (" .. table.concat(missingEn, ", ") .. ")")
for k, v in pairs(defaults) do
    if k:find("^UI_ZeD_TCA_") then
        local line = EN:match('"' .. k .. '"%s*:%s*"([^"]*)"')
        if line and line ~= v then ok(false, "9: the default and EN agree for " .. k) end
    end
end

print(("coroner_sim: %d pass, %d fail"):format(pass, fail))
if fail > 0 then os.exit(1) end
