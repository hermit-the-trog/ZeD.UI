-- ZeDUI/tools/qa/welcome_tip_fit_sim.lua  (Dec 11 2026, QA in game): the "Welcome to ZeD-GUI" window's Style tip ran
-- under the preview box and was cut ("...with its extras. L"). The cause: the tip was wrapped to the whole left side
-- (the window less the preview) but drawn from the choices' column, 120 units in, so each line ran 120 units too far.
-- This runs the real ZeD_MainMenuWelcome.lua's prerender (and the real Balloon.lua's wrap) on stand-ins of the main
-- menu, with the real words from UI.json, at 4K with Small text (root 2, the desk's monitor 1920 x 1440), at
-- 1280 x 800 (root 1, the desk leaning in: 960 x 720) and at 1280 x 800 with Large text (1.15):
--   FIT    every tip line ends before the preview box, a gap short of it
--   WHOLE  the tip's words are all drawn, none cut with "..." (the lines joined are the tip)
--   ROOM   the rows below the tip and the window's band do not meet: the Accent row ends above the band
-- in English, in the longest translations (Indonesian, Dutch, Italian) and in Chinese and Japanese, whose runs with
-- no spaces break between letters.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/welcome_tip_fit_sim.lua
-- It prints FAIL lines and a last line "welcome_tip_fit_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]welcome_tip_fit_sim%.lua$", "")
local CDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end
local function readFile(rel)
    local f = io.open(ROOT .. rel, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

-- ---------------------------------------------------------------------------
-- STAND-INS: a text manager (F2 and F3 7 px a letter at 1x, a Chinese or Japanese letter 13, times the scale)
-- ---------------------------------------------------------------------------
local K = 1                         -- the scale (root times text size)
local function width(f, s)
    s = tostring(s or "")
    local n, i = 0, 1
    while i <= #s do
        local b = s:byte(i)
        if b >= 0xE0 then n = n + 13; i = i + 3
        elseif b >= 0xC0 then n = n + 7; i = i + 2
        else n = n + 7; i = i + 1 end
    end
    return math.floor(n * K + 0.5)
end
local FH = { F1 = 14, F2 = 16, F3 = 14 }
local function fontH(f) return math.floor((FH[f] or 16) * K + 0.5) end

local WORDS = {}
require = noop
getText = function(k) return k end
Keyboard = { KEY_RETURN = 28 }
local col = { r = 1, g = 1, b = 1, a = 1 }
ZeD = {}
ZeD.T = setmetatable({ fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", disabledAlpha = 0.4, selectionA = 0.3 },
    { __index = function(t, k) return col end })
ZeD.T.px = function(v) return math.floor(v * K + 0.5) end
ZeD.TM = { MeasureStringX = function(_, f, s) return width(f, s) end, getFontHeight = function(_, f) return fontH(f) end }
ZeD.tr = function(k, ...) return WORDS[k] or k end
ZeD.Atoms = {
    radioSize = function() return ZeD.T.px(12) end,
    drawRadio = noop, frame = noop,
    truncateText = function(s) return s end,
    -- the game's wrap: at spaces only, a word wider than the room stays whole
    wrapText = function(text, font, w)
        local out, line = {}, ""
        for wd in tostring(text):gmatch("%S+") do
            local try = (line == "") and wd or (line .. " " .. wd)
            if width(font, try) > w and line ~= "" then out[#out + 1] = line; line = wd else line = try end
        end
        if line ~= "" then out[#out + 1] = line end
        return out
    end,
}
ZeD.Focus = { mark = function() return false end }
ZeD.Surface = { fill = noop }
ZeD.Molecules = { drawButton = noop }
ZeD.AccentColors = {}
local function opt(v) return { getValue = function() return v end, setValue = noop } end
ZeD.Settings = { opts = { data = {}, dict = { lookStyle = opt(1), baseTheme = opt(1), textSize = opt(1), moodlePlace = opt(1),
                                              accentColor = opt(1) } },
                 baseKeys = { "dark", "light", "hicon" }, sizeKeys = { "small", "large" },
                 accentKeys = { "a", "b", "c", "d", "e", "f", "g", "h" }, SETUP_FILE = "ZeD_setup.txt" }

local LAYOUT
local BAND = {}
local MM = { U = { BAR_H = 24, STACK_PAD = 12 }, ctx = {}, now = function() return 0 end }
MM.layout = function() return LAYOUT end
MM.fontH = fontH
MM.textW = width
MM.bandH = function() return ZeD.T.px(40) end
MM.gamepad = function() return false end
MM.rowLook = function() return false end
MM.focusOpts = function() return {} end
MM.addView = noop
MM.ui = { insetBox = function(p, x, y, w, h) p._box = { x = x, y = y, w = w, h = h } end,
          stripSpecs = function(p, y) BAND.y = y end, drawStripAndButtons = noop }
ZeD.MainMenu = MM

local function derive(base, name)
    local c = {}
    setmetatable(c, { __index = base })
    c.__index = c
    c.Type = name
    return c
end
ZeD_MMWindow = { derive = derive }
function ZeD_MMWindow.new(cls, kind) local o = setmetatable({}, cls); o.kind = kind; return o end
ZeD_Window = { prerender = noop, render = noop }

for _, name in ipairs({ "Balloon.lua", "ZeD_MainMenuWelcome.lua" }) do
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local f, err = loadfile(CDIR .. name)
    if not f then print("welcome_tip_fit_sim: " .. tostring(err)); os.exit(1) end
    local ok, e = pcall(f)
    if not ok then print("welcome_tip_fit_sim: " .. name .. ": " .. tostring(e)); os.exit(1) end
end

-- the window, drawn: what it wrote and where
local function drawWelcome()
    local w = ZeD_MMWelcome:new()
    w.x, w.y, w.width, w.height = 0, 0, 0, 0
    function w:setX(v) self.x = v end
    function w:setY(v) self.y = v end
    function w:setWidth(v) self.width = v end
    function w:setHeight(v) self.height = v end
    function w:getAbsoluteX() return self.x end
    function w:getAbsoluteY() return self.y end
    function w:footerHeight() return 0 end
    w.texts = {}
    function w:drawText(s, x, y, r, g, b, a, f) self.texts[#self.texts + 1] = { s = s, x = x, y = y, f = f } end
    w.drawRect = noop
    w:prerender()
    return w
end

local function loadWords(lang)
    WORDS = {}
    local s = readFile("42/media/lua/shared/Translate/" .. lang .. "/UI.json") or ""
    for k, v in s:gmatch('"(UI_[%w_]+)"%s*:%s*"(.-)"%s*[,}\r\n]') do WORDS[k] = v end
    return WORDS["UI_ZeD_Settings_LookStyleTip"]
end

local SCREENS = {
    { name = "4K Small", k = 2, L = { tx = 960, ty = 360, tw = 1920, th = 1440 } },
    { name = "1280x800 Small", k = 1, L = { tx = 0, ty = 40, tw = 960, th = 720 } },
    { name = "1280x800 Large", k = 1.15, L = { tx = 0, ty = 40, tw = 960, th = 720 } },
}
for _, lang in ipairs({ "EN", "ID", "NL", "IT", "CN", "JP" }) do
    for _, sc in ipairs(SCREENS) do
        K, LAYOUT = sc.k, sc.L
        ZeD.T.buttonH, ZeD.T.titleBarH = ZeD.T.px(24), ZeD.T.px(26)
        local tip = loadWords(lang)
        local tag = lang .. " " .. sc.name .. ": "
        check(tag .. "the tip is in UI.json", tip ~= nil)
        if tip then
            BAND.y = nil
            local w = drawWelcome()
            local box = w._box
            check(tag .. "the preview is drawn", box ~= nil)
            -- the tip's lines: drawn in F3 from the choices' column (the words of the tip, no other F3 line there)
            local pad, labelW = ZeD.T.px(12), ZeD.T.px(120)
            local lines, last = {}, nil
            for _, t in ipairs(w.texts) do
                if t.f == "F3" and t.x == pad + labelW then lines[#lines + 1] = t; last = t end
            end
            check(tag .. "the tip is drawn", #lines > 0, #lines)
            if box then
                for i, t in ipairs(lines) do
                    local right = t.x + width("F3", t.s)
                    check(tag .. "tip line " .. i .. " ends before the preview", right <= box.x - ZeD.T.px(8),
                        string.format("'%s' ends at %d, the preview at %d", t.s, right, box.x))
                    check(tag .. "tip line " .. i .. " is not cut", t.s:sub(-3) ~= "..." or tip:find("...", 1, true), t.s)
                end
            end
            local joined, spaced = "", tip:gsub("%s+", "")
            for _, t in ipairs(lines) do joined = joined .. t.s:gsub("%s+", "") end
            check(tag .. "every word of the tip is drawn", joined == spaced, joined)
            -- the Accent row (its label, F2) ends above the band
            local accent
            for _, t in ipairs(w.texts) do if t.s == (WORDS["UI_ZeD_Settings_AccentColor"] or "UI_ZeD_Settings_AccentColor") then accent = t end end
            check(tag .. "the Accent row ends above the band", accent and BAND.y and accent.y + fontH("F2") <= BAND.y,
                tostring(accent and accent.y) .. " / " .. tostring(BAND.y))
            if last then
                check(tag .. "the tip ends above the band", BAND.y and last.y + fontH("F3") <= BAND.y)
            end
        end
    end
end

print(string.format("welcome_tip_fit_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
