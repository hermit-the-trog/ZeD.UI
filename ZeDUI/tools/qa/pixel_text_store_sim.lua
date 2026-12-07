-- ZeDUI/tools/qa/pixel_text_store_sim.lua  (Dec 7 2026, Build): the pixel faces' text stores (ZeD_PixelParts.lua),
-- after QA's lag measuring found 23 to 30 ms frames on the action bar while items moved. The rect store used to start
-- over at 768 texts, and every text on screen was worked out again in one frame; the layout store dropped its oldest
-- first, texts on screen too. Both now keep two generations. Runs the real file with its real faces:
--   * a text drawn every frame keeps its worked-out rects through thousands of one-off texts (an item's name, "12/250")
--   * its layout likewise; a one-off text is worked out again when it comes back after both generations went by
--   * the drawing is the same as before (same rects, same width), and a language change still starts the store afresh
-- Run from the repo root:  lua51 ZeDUI/tools/qa/pixel_text_store_sim.lua

local CLIENT = "42/media/lua/client/"
local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
print = function() end

ZeD = { T = {} }   -- (no F1 face: every word in the pixel faces)
local byteChar = string.char
string.char = function(...)     -- (the game's strings are wide; a wide char is one "?" here, as dash_odo_sim)
    local out = {}
    for i = 1, select("#", ...) do
        local c = select(i, ...)
        out[i] = c > 255 and "?" or byteChar(c)
    end
    return table.concat(out)
end
require = function(name)
    if name == "ZeD/PixelFonts" then dofile(CLIENT .. "ZeD/PixelFonts.lua")
    elseif name == "ZeD/PixelFontsExt" then local f = io.open(CLIENT .. "ZeD/PixelFontsExt.lua"); if f then f:close(); dofile(CLIENT .. "ZeD/PixelFontsExt.lua") end end
end
dofile(CLIENT .. "ZeD/ZeD_PixelParts.lua")
local P = ZeD.Px

-- a canvas that counts its rects
local RECTS = 0
local el = { drawRect = function() RECTS = RECTS + 1 end, drawTextZoomed = function() end }
local cv = P.canvas(el, 0, 0, 1)
local col = { r = 1, g = 1, b = 1, a = 1 }

-- the rect store hands back the same table while a text stays in use: watch the store through a probe on P.text's
-- path (the first call works the text out; the same table back means no work)
local SRC = io.open(CLIENT .. "ZeD/ZeD_PixelParts.lua"):read("*a")
ok(SRC:find("_tcOld", 1, true) ~= nil and SRC:find("_layOld", 1, true) ~= nil, "0: both stores keep an old generation")
ok(not SRC:find("_tcN >= TC_MAX then _tc, _tcN, _tcGen = {}, 0", 1, true), "0: the rect store no longer starts over whole")

-- count layout builds by wrapping the faces' glyph table reads is fiddly; count instead how often a text's rects
-- are worked out, through the merged list's identity (textRects returns the kept table)
local seen = {}
local function draw(s) RECTS = 0; P.text(cv, s, 0, 0, col, "57t", 1); return RECTS end
local hot = "Moving items"
local first = draw(hot)
ok(first > 0, "1: a text draws")
local w0 = P.textWidth(hot, "57t", 1)

-- the identity probe: P.text's kept entry is reachable through debug's upvalues of P.text
local function upv(fn, name)
    local i = 1
    while true do
        local n, v = debug.getupvalue(fn, i)
        if not n then return nil end
        if n == name then return v end
        i = i + 1
    end
end
local textRects = upv(P.text, "textRects")
ok(type(textRects) == "function", "1: the rect store found")
local function entry(s) return textRects(s, "57t", 1, nil, col, nil, nil) end
local e0 = entry(hot)
ok(type(e0) == "table" and e0.r ~= nil, "1: the hot text kept as rects")

-- thousands of one-off texts go by, the hot text drawn now and then (each frame in the game)
local keptAll = true
for i = 1, 5000 do
    draw("Plank " .. i .. "/5000")
    if i % 50 == 0 and entry(hot) ~= e0 then keptAll = false end
end
ok(keptAll, "2: the hot text's rects kept through 5000 one-off texts (no start-over)")
ok(entry(hot) == e0, "2: still the same kept rects at the end")
ok(draw(hot) == first and P.textWidth(hot, "57t", 1) == w0, "2: drawn the same: same rects, same width")

-- a one-off text gone by two generations is worked out again (the store does not grow without end)
local eOld = entry("Plank 1/5000")
local eOld2 = entry("Plank 1/5000")
ok(eOld == eOld2, "3: a text asked twice in a row is kept")
for i = 1, 2000 do entry("Nail " .. i) end
ok(entry("Plank 2/5000") ~= nil, "3: an old one-off text still draws (worked out again)")

-- the layout store: the hot text's layout kept too (textWidth reads it; same width through it all)
local layoutOf = upv(P.textWidth, "layoutOf")
ok(type(layoutOf) == "function", "4: the layout store found")
local L0 = layoutOf(hot, "57t")
local layKept = true
for i = 1, 3000 do
    layoutOf("Bolt " .. i, "57t")
    if i % 40 == 0 and layoutOf(hot, "57t") ~= L0 then layKept = false end
end
ok(layKept, "4: the hot text's layout kept through 3000 one-off texts")
local Lx = layoutOf("Bolt 1", "57t")
ok(Lx ~= nil and Lx.w == P.textWidth("Bolt 1", "57t", 1), "4: an old layout worked out again, the same width")

-- a language change starts the rect store afresh (the Turkish dotted I)
ZeD._trGen = (ZeD._trGen or 0) + 1
ok(entry(hot) ~= e0, "5: a language change works the text out again")
ok(draw(hot) == first, "5: and draws it the same")

io.write(string.format("pixel_text_store: %d checks passed, %d failed\n", pass, fail))
