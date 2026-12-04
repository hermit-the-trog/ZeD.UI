-- ZeDUI/tools/qa/prompts_note_room_sim.lua  (Dec 4 2026, Build, punch 284 piece 7): the room a window's own note has
-- on a pad's help line. The Lifestyle workbench and playlists windows put the reason A does nothing (a shut tab, a row
-- Start is off for, the TM style) in front of their prompts, cut to the room the prompts leave it. The help line drops
-- whole prompts from the left when the line runs long, so a note cut a few pixels too long vanishes: the first guess
-- took every button picture as 14 units wide, and the real pictures (ZeD_PadGlyphs) are 13 art pixels times a whole
-- multiple, wider than 14 units on the handheld's 0.75 and at 1.725 and 3.5.
-- This runs the real Organisms.lua measuring (measurePrompts, ZeD.footerNoteRoom) and its help line (drawPrompts)
-- with the real ZeD_PadGlyphs.lua, at the scales a player can pick, with the Xbox, PlayStation, Deck and Nintendo
-- pictures, and checks:
--   FITS   a note cut to footerNoteRoom's room is drawn, with every prompt after it, never dropped
--   FULL   the note uses the room: one letter more would not fit
--   TEETH  the old 14-unit guess left a note too long somewhere (so this test would have caught it)
-- What it can't show: the real fonts (a stand-in face, the same in the measure and the drawing).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/prompts_note_room_sim.lua

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local function cut(src, head)
    local a = assert(src:find(head, 1, true), head)
    local _, b = src:find("\nend\n", a, true)
    return src:sub(a, b)
end

-- ---- the game and ZeD, as far as the line needs them
STYLE = "XBOX"
function getCore() return { getOptionControllerButtonStyleString = function() return STYLE end } end
JoypadState = { players = {} }
ZeD = {}
ZeD.Settings = { glyphKey = function() return "auto" end }
require = function() end
assert(loadfile("42/media/lua/client/ZeD/PixelFonts.lua"))()
assert(loadfile("42/media/lua/client/ZeD/ZeD_PadGlyphs.lua"))()
local G = ZeD.PadGlyphs
G.draw = function() end   -- (the pictures' pixels are pad_figure_sim's; here only their width matters)

local SC = 1
local function px(n) return math.floor(n * SC + 0.5) end
local CHAR = 7   -- the stand-in face: 7 px a letter at 1x
ZeD.T = setmetatable({ fontF2 = "f2", fontF5 = "f5", fontF2H = 12, fontF5H = 10,
    borderS = { r = 1, g = 1, b = 1, a = 1 }, text = { r = 1, g = 1, b = 1, a = 1 }, textDim = { r = 1, g = 1, b = 1, a = 1 } },
    { __index = function(_, k) if k == "px" then return px end end })
ZeD.TM = { MeasureStringX = function(_, _, s) return #tostring(s) * math.max(1, math.floor(CHAR * SC + 0.5)) end,
           getFontHeight = function() return 12 end }

-- ---- the real measuring and help line, cut from Organisms.lua
local org = slurp("42/media/lua/client/ZeD/Organisms.lua")
local chunk = "local _pw, _pr, _pg = {}, {}, {}\n"
    .. cut(org, "local function measurePrompts(prompts, pn)")
    .. cut(org, "function ZeD.footerNoteRoom(win, prompts)")
    .. cut(org, "local function drawPrompts(p, prompts, x, y, h, maxX, pn)")
    .. "return drawPrompts\n"
local drawPrompts = assert(loadstring(chunk))()
check("footerNoteRoom is ZeD's", type(ZeD.footerNoteRoom) == "function")

-- a panel that writes down what it draws
local function recorder()
    local p = { texts = {} }
    function p:drawText(s) self.texts[#self.texts + 1] = s end
    function p:drawRectBorder() end
    return p
end
-- the workbench's cut: the longest run of letters that fits the room (truncateText's job, in the stand-in face)
local function fit(room, letter)
    local n = math.floor(room / math.max(1, math.floor(CHAR * SC + 0.5)))
    return string.rep(letter or "e", math.max(0, n))
end
-- the line as Organisms draws it for a window with no grow box: x0 = px(10), maxX = w - px(10)
local function line(win, prompts)
    local p = recorder()
    drawPrompts(p, prompts, px(10), 0, px(20), win.width - px(10), win.playerNum)
    return p.texts
end
local function has(list, s) for _, v in ipairs(list) do if v == s then return true end end return false end

local SETS = { XBOX = "xbox", PS4 = "ps", STEAMDECK = "deck" }
local PROMPTSETS = {
    { { glyph = "B", label = "Cancel" } },
    { { glyph = "A", label = "Choose" }, { glyph = "B", label = "Cancel" } },
    { { glyph = "A", label = "Press" }, { glyph = "X", label = "Listen" }, { glyph = "B", label = "Cancel" } },
}
local oldShort = false
for _, sc in ipairs({ 0.5, 0.74, 0.75, 1, 1.25, 1.5, 1.725, 1.75, 2, 2.5, 3, 3.5 }) do
    SC = sc
    for style, _ in pairs(SETS) do
        STYLE = style
        for wi, base in ipairs({ 300, 690, 920 }) do
            local win = { width = math.floor(base * sc + 0.5), playerNum = 0, resizable = false }
            for pi, set in ipairs(PROMPTSETS) do
                local tag = string.format("%.3gx %s w%d p%d", sc, style, win.width, pi)
                local prompts = {}
                for i, pr in ipairs(set) do prompts[i] = pr end
                local room = ZeD.footerNoteRoom(win, prompts)
                if room >= px(40) then
                    local note = fit(room)
                    local withNote = { note }
                    for _, pr in ipairs(prompts) do withNote[#withNote + 1] = pr end
                    local drawn = line(win, withNote)
                    local all = has(drawn, note)
                    for _, pr in ipairs(prompts) do all = all and has(drawn, pr.label) end
                    check("FITS " .. tag .. ": the note cut to the room is drawn, with every prompt", all)
                    -- one letter more and the line drops it (the room is all the room there is)
                    local more = { note .. "eeee" }
                    for _, pr in ipairs(prompts) do more[#more + 1] = pr end
                    check("FULL " .. tag .. ": four letters more would not fit", not has(line(win, more), note .. "eeee"))
                    -- the first guess: 14 units a picture
                    local old = win.width - px(20)
                    for _, pr in ipairs(prompts) do old = old - (px(14) + px(4) + ZeD.TM:MeasureStringX("f2", pr.label) + px(8)) end
                    if old >= px(40) and old > room then
                        local guess = { fit(old, "o") }
                        for _, pr in ipairs(prompts) do guess[#guess + 1] = pr end
                        if not has(line(win, guess), guess[1]) then oldShort = true end
                    end
                end
            end
        end
    end
end
check("TEETH the old 14-unit guess cut a note too long at some size (the note was dropped)", oldShort)

print("prompts_note_room_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
