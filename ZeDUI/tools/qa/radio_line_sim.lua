-- ZeDUI/tools/qa/radio_line_sim.lua  (Dec 23 2026): the line of words on a radio's or a CD player's glass (a station, a
-- disc, "NO DISC"), no game running. The real PixelFonts.lua, PixelFontsExt.lua, ZeD_PixelParts.lua, ZeD_Plate.lua and
-- PhysPx.lua; every machine plate with such a line, in both faces and at every width.
--   FITS    words that fit the glass stand still and are drawn whole ("KNOXTALK RADIO" on the black radio is 55 of its
--           56 pixels; it marched, nine letters at a time)
--   MARCH   longer words march, all of them seen in turn, and use the glass (it was two thirds of it in the small print)
--   JUST    words a little too wide for the glass march too, to their last letter (counted by a letter's usual width they
--           were short enough: "UNKNOWN FREQUENCY" stood still on the red radio without its Y)
--   INSIDE  nothing is ever drawn past the glass, the widest letters (M and W) too
-- Run from the repo root:  lua51 ZeDUI/tools/qa/radio_line_sim.lua
-- It prints FAIL lines and a last line "radio_line_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]radio_line_sim%.lua$", "")
local C = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- the game's strings hold 16-bit letters: a code past 255 is one letter there (none of them is in these words)
local char0 = string.char
string.char = function(...)
    for i = 1, select("#", ...) do if select(i, ...) > 255 then return "\1" .. table.concat({ ... }, ",") end end
    return char0(...)
end
require = function() end
Texture = { getSharedTexture = function(path) return { path = path } end }
getTimestampMs = function() return 0 end
getText = function(k) return k end
ZeD = { tr = function(k) return k end, trDefaults = function() end, upper = string.upper }
for _, f in ipairs({ "PixelFonts", "PixelFontsExt", "ZeD_PixelParts", "ZeD_Plate", "PhysPx" }) do dofile(C .. f .. ".lua") end
local P, PL, PX = ZeD.Px, ZeD.Plate, ZeD.PhysPx

-- the words P.text is given, and the columns the plate paints
local said
local text0 = P.text
P.text = function(cv, s, ...) said = s; return text0(cv, s, ...) end
local lo, hi
local el = { drawRect = function(_, x, _, w) lo = math.min(lo, x); hi = math.max(hi, x + w) end, drawTextureScaled = function() end }
local function draw(part, src, words, now)
    said, lo, hi = nil, 1e9, -1e9
    PL.drawParts(P.canvas(el, 0, 0, 1), { part }, { display = { [src] = words } }, { now = now })
    return said, lo, hi
end

local lines = {}
for pid, des in pairs(PX.plates) do
    for _, p in ipairs(des.parts or {}) do
        for _, f in ipairs((p.t == "radioDisplay" and p.fields) or {}) do
            if f.t == "text" and f.w and f.marquee then lines[#lines + 1] = { pid = pid, p = { t = p.t, x = p.x, y = p.y, w = p.w, h = p.h, color = p.color, fields = { f } }, f = f } end
        end
    end
end
table.sort(lines, function(a, b) return a.pid < b.pid end)
local small = 0
for _, L in ipairs(lines) do if L.f.font == "35" then small = small + 1 end end
check("the plates' lines are found, the small print's too", #lines > 40 and small >= 20, #lines .. " lines, " .. small .. " small")

local function width(s, L) return P.textWidth(s, L.f.font or "57", 1) end
-- the longest start of a text that fits a glass
local function upTo(s, L)
    local n = #s
    while n > 0 and (width(s:sub(1, n), L) > L.f.w or s:sub(n, n) == " ") do n = n - 1 end
    return s:sub(1, n)
end
local LONG = "KNOXTALK RADIO ON THE HOUR EVERY HOUR"
local ALL = LONG .. " " .. LONG
for _, L in ipairs(lines) do
    local x0, x1 = L.p.x + L.f.x, L.p.x + L.f.x + L.f.w
    local where = L.pid .. "'s " .. L.f.src
    -- FITS
    local fit = upTo(ALL, L)
    local still, whole = true, true
    for t = 0, 60000, 320 do
        local s = draw(L.p, L.f.src, fit, t)
        whole = whole and s == fit; still = still and s == (L.s0 or s); L.s0 = s
    end
    check("FITS " .. where .. ": words that fit stand still, whole", still and whole, fit .. " / " .. tostring(L.s0))
    -- MARCH
    local seen, least, moved, first = {}, 1e9, false, nil
    for t = 0, 320 * (#ALL + 3), 320 do
        local s, a, b = draw(L.p, L.f.src, ALL, t)
        first = first or s; moved = moved or s ~= first
        for w in s:gmatch("%u+") do seen[w] = true end
        if s:sub(1, 1) ~= " " and s:sub(-1) ~= " " then least = math.min(least, b - a) end
        if a < x0 or b > x1 then L.out = s end
    end
    check("MARCH " .. where .. ": longer words march", moved)
    -- (the count is by a letter's usual width: a line with narrow ones, an I or a blank, ends a little sooner)
    check("MARCH " .. where .. ": they use the glass", least >= L.f.w * 0.78, least .. " of " .. L.f.w)
    if L.f.w >= 60 then check("MARCH " .. where .. ": every word comes by", seen.KNOXTALK and seen.HOUR and seen.EVERY, first) end
    -- JUST (stations of the game's, and the longest start that fits with a letter or two more)
    local stuck = nil
    for _, s in ipairs({ "UNKNOWN FREQUENCY", "MAMMOTH WAVES FM", "NNR RADIO", "WBLN NEWS", fit .. "Q", fit .. "WQ" }) do
        if width(s, L) > L.f.w then
            local a, last = draw(L.p, L.f.src, s, 0), false
            local moves = false
            for t = 0, 320 * (#s + 3), 320 do
                local got = draw(L.p, L.f.src, s, t)
                moves = moves or got ~= a
                last = last or got:find(s:sub(-2), 1, true) ~= nil
            end
            if not (moves and last) then stuck = stuck or (s .. " as " .. a) end
        end
    end
    check("JUST " .. where .. ": words a little too wide march to their last letter", stuck == nil, stuck)
    -- INSIDE
    for _, s in ipairs({ "WWWWMMMMWWWWMMMMWWWWMMMMWWWWMMMMWWWWMMMMWWWWMMMMWWWWMMMM", "LBMW - KENTUCKY MOTOR WORKS ON THE WARM MOWN MEADOWS OF MAMMOTH" }) do
        for t = 0, 320 * (#s + 3), 320 do
            local got, a, b = draw(L.p, L.f.src, s, t)
            if a < x0 or b > x1 then L.out = got end
        end
    end
    check("INSIDE " .. where .. ": nothing past the glass", L.out == nil, L.out)
end

-- the case QA read (c17-B1)
for _, L in ipairs(lines) do
    if L.pid == "radio_black" then
        local s = draw(L.p, L.f.src, "KNOXTALK RADIO", 3200)
        check("FITS the black radio shows KNOXTALK RADIO whole, standing still", s == "KNOXTALK RADIO", s)
    elseif L.pid == "cd_player" then
        local s = draw(L.p, L.f.src, "KEINE DISC", 3200)
        check("FITS the CD player shows the German no disc whole, standing still", s == "KEINE DISC", s)
    end
end

print("radio_line_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
