-- ZeDUI/tools/qa/fill_value_fit_sim.lua  (Dec 11 2026, QA in game): the Radio tab's Power block on a walkie, the US
-- Army Walkie Talkie's half card, drew "Headphones" over "Not plugged in". The cause: a tab fill row gives its words
-- the room the value, the bar and the word leave, at least 40 px; a word wider than that stays whole (the wrap never
-- breaks a word), and the value was drawn at the right edge whatever the words took.
-- This runs the real ZeD_TabFill.lua on stand-ins (7 px a letter, 1x) and draws the radio's Power rows as
-- RadioTab._radioFillRead builds them, in English and in the longest translations from the real UI.json files, on a
-- walkie's half card (194 px) and on a full card:
--   FIT    the value starts after the label's first line (a gap between), cut with "..." where it does not fit
--   KEEP   a row with room keeps its value whole, at the right edge
--   WORD   the press word (Plug in, Remove) is always drawn whole
-- Run from the repo root:  lua51 ZeDUI/tools/qa/fill_value_fit_sim.lua
-- It prints FAIL lines and a last line "fill_value_fit_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]fill_value_fit_sim%.lua$", "")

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
-- a key's words from a language's UI.json (these keys hold no escaped quotes)
local function word(lang, key)
    local s = readFile("42/media/lua/shared/Translate/" .. lang .. "/UI.json") or ""
    return s:match('"' .. key .. '"%s*:%s*"(.-)"')
end

-- ---------------------------------------------------------------------------
-- stand-ins: tokens at 1x, 7 px a letter (a UTF-8 letter counts once), a panel that keeps where it drew
-- ---------------------------------------------------------------------------
local function letters(s)
    local n = 0
    for i = 1, #s do local b = s:byte(i); if b < 0x80 or b >= 0xC0 then n = n + 1 end end
    return n
end
local function width(s) return letters(tostring(s or "")) * 7 end
require = function() return nil end
getTimestampMs = function() return 100000 end
local col = function() return { r = 1, g = 1, b = 1, a = 1 } end
local FH = { F1 = 14, F2 = 19, F3 = 16 }
ZeD = {
    T = setmetatable({ px = function(n) return n end, fontF1 = "F1", fontF2 = "F2", fontF3 = "F3", selectionA = 0.3 },
                     { __index = function(t, k) local c = col(); rawset(t, k, c); return c end }),
    TM = { getFontHeight = function(_, f) return FH[f] or 19 end, MeasureStringX = function(_, f, s) return width(s) end },
    tr = function(k) return k end,
    Help = { set = noop },
    Focus = { mark = function() return false end },
    Input = { Focus = { isFocused = function() return false end } },
}
ZeD.Atoms = {
    FILL_SEGS = 10,
    fillBarMinW = function() return 40 end, rowBarW = function() return 60 end, fillBarCompactH = function() return 8 end,
    fillSegsLit = function() return 5 end,
    drawSegFill = function(p, x, y, w) p.bars[#p.bars + 1] = { x = x, w = w }; return false end,
    drawStatusDot = noop, drawStatusHollow = noop,
    mouseIn = function() return false end,
    wrapText = function(text, font, w)
        local out, line = {}, ""
        for wd in tostring(text):gmatch("%S+") do
            local try = (line == "") and wd or (line .. " " .. wd)
            if width(try) > w and line ~= "" then out[#out + 1] = line; line = wd else line = try end
        end
        if line ~= "" or #out == 0 then out[#out + 1] = line end
        return out
    end,
    truncateText = function(s, font, w)
        s = tostring(s)
        if w <= 0 then return "" end
        if width(s) <= w then return s end
        local out = s
        while #out > 0 and width(out .. "...") > w do
            local i = #out
            while i > 1 and out:byte(i) >= 0x80 and out:byte(i) < 0xC0 do i = i - 1 end
            out = out:sub(1, i - 1)
        end
        return (out ~= "") and (out .. "...") or ""
    end,
}
ZeD.Molecules = { drawCategoryRow = function() return 20 end }
local function panel()
    local p = { texts = {}, bars = {} }
    function p:drawRect() end
    function p:drawText(s, x, y, r, g, b, a, f) self.texts[#self.texts + 1] = { s = s, x = x, f = f } end
    return p
end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local okLoad, errLoad = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/ZeD_TabFill.lua")
check("ZeD_TabFill.lua loads", okLoad, errLoad)
local F = ZeD.TabFill

-- one row drawn: its label's first line, its value and its word as drawn
local function drawRow(r, w, dotCol)
    local p = panel()
    F.row(p, {}, "radio", r, 0, 0, w, { dotCol = dotCol })
    local label, value, wordT
    for _, t in ipairs(p.texts) do
        if t.f == "F2" and not label then label = t
        elseif t.f == "F1" and r.word and t.s == r.word then wordT = t
        elseif t.f == "F1" then value = t end
    end
    return label, value, wordT, p
end

if okLoad then
    local langs = { "EN", "RU", "NL", "DE", "PT", "ID", "FI", "CN" }
    for _, lang in ipairs(langs) do
        local head = word(lang, "UI_ZeD_Plain_Headphones")
        local out = word(lang, "UI_ZeD_Plain_PhonesOut")
        local plug = word(lang, "UI_ZeD_Plain_PlugIn")
        local remove = word(lang, "UI_ZeD_Plain_Remove")
        check(lang .. ": the words are in UI.json", head and out and plug and remove, lang)
        if head and out and plug and remove then
            -- the rows as RadioTab._radioFillRead makes them on a two-way face (act): Headphones, Battery
            local rows = {
                { id = "fill:radio:phones", label = head, value = out, word = plug, read = true },
                { id = "fill:radio:batt", label = "Battery", value = "100%", bar = 1, word = remove, read = true },
                { id = "fill:radio:range", label = "Frequency range", value = "136.0-174.0 MHz", read = true },
            }
            for _, r in ipairs(rows) do
                for _, dotCol in ipairs({ false, true }) do
                    -- the walkie's half card: 220 units less the scrollbar (10) and the fill's 8 either side
                    local w = 194
                    local label, value, wordT, p = drawRow(r, w, dotCol)
                    local tag = lang .. " " .. r.id .. (dotCol and " (dot column)" or "") .. ": "
                    check(tag .. "the label is drawn", label ~= nil)
                    if label then
                        local labelEnd = label.x + width(label.s)
                        if value then
                            check(tag .. "the value starts after the label, not over it", value.x >= labelEnd + 6,
                                string.format("label '%s' ends at %d, value '%s' at %d", label.s, labelEnd, value.s, value.x))
                            check(tag .. "the value is whole or cut with ...", value.s == r.value or value.s:sub(-3) == "...", value.s)
                        end
                        local bar = p.bars[1]
                        if bar then check(tag .. "the bar starts after the label", bar.x >= labelEnd, bar.x .. " < " .. labelEnd) end
                    end
                    if r.word then
                        check(tag .. "the word is drawn whole", wordT ~= nil and wordT.x + width(wordT.s) <= w - 6, wordT and wordT.x)
                    end
                    -- a full card: room for all of it, the value whole at its place
                    local _, wide = drawRow(r, 460, dotCol)
                    check(tag .. "on a full card the value is whole", wide and wide.s == r.value, wide and wide.s)
                end
            end
        end
    end
    -- the cause, said plainly: English's Headphones row on the half card
    local _, v = drawRow({ id = "p", label = "Headphones", value = "Not plugged in", word = "Plug in" }, 194, false)
    check("EN Headphones on the half card: Not plugged in gives way with ...", v and v.s:sub(-3) == "..." and v.x >= 6 + 70 + 6,
        v and (v.s .. " at " .. v.x))
end

print(string.format("fill_value_fit_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
