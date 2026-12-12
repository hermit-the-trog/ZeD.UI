-- ZeDUI/tools/qa/oc_track_half_sim.lua  (Nov 26 2026, Build; the director: the tracks card as a half card)
-- The real ObjectCardTrack.lua on stubs: def.half is set, and at the half card's body width every fact (label,
-- value, the dim "Tracking N") ends inside the card, the long ones cut (QA TK2: they clipped at the card edge).
-- On the full card the facts still sit beside the picture.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/oc_track_half_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]oc_track_half_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local CW = 7   -- every character 7 px wide in every font
local function measure(_, s) return #tostring(s) * CW end
local registered = nil
ZeD = {
    T = { px = function(n) return math.floor(n * 1.75 + 0.5) end, fontF1 = 1, fontF2 = 2, fontF5 = 5,
          accent = { r = 1, g = 0.6, b = 0.2 }, text = { r = 1, g = 1, b = 1 }, textDim = { r = 0.6, g = 0.6, b = 0.6 },
          surf2 = {}, border = {}, borderS = {}, positive = {} },
    TM = { MeasureStringX = measure, getFontHeight = function() return 14 end },
    tr = function(k, a) return (k == "UI_ZeD_Track_TrackingLevel") and ("Tracking level " .. tostring(a)) or "N" end,
    Atoms = {
        frame = function() end, drawStatusDot = function() end,
        truncateText = function(text, font, maxW)
            text = tostring(text)
            if #text * CW <= maxW then return text end
            local n = math.floor(maxW / CW) - 3
            if n < 1 then return "" end
            return string.sub(text, 1, n) .. "..."
        end,
    },
    ObjectCards = {
        ui = { fill = function() end, disc = function() end, run = function() end },
        call = function() return nil end, DOT = "|", cap = function(s) return s end,
        register = function(d) registered = d end,
    },
}
require = function() end
getText = function(k) return "Label:" end
getTextOrNull = function() return nil end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local ok, err = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/ObjectCardTrack.lua")
check("ObjectCardTrack.lua loads on the stubs", ok, err)
local def = registered
check("the track card is a half card (def.half)", def and def.half == true)

local function draw(w)
    local texts = {}
    local card = { drawText = function(_, s, x) texts[#texts + 1] = { s = s, x = x } end,
                   drawTextureScaledAspect = function() end, drawTextureScaledAspect2 = function() end }
    local t = { d = { level = 2, type = "Footsteps of a very long animal name here", species = "Medium-sized animal tracks of a deer",
                      fresh = "A few hours old, still clearly visible", dir = "NE" } }
    local h = def.body(card, 0, 0, w, t, {})
    return texts, h
end

local half = ZeD.T.px(200)
local texts, h = draw(half)
local over = nil
for _, e in ipairs(texts) do
    if e.s ~= "N" and e.x + #e.s * CW > half then over = e.s .. " at " .. e.x end
end
check("half card: every fact ends inside the card", over == nil, over)
local cut = false
for _, e in ipairs(texts) do if string.find(e.s, "...", 1, true) then cut = true end end
check("half card: a long value is cut with ...", cut)
check("half card: the body has height", h and h > 0, h)

local full = ZeD.T.px(480)
texts = draw(full)
local firstFactX = nil
for _, e in ipairs(texts) do if e.s == "Label" then firstFactX = e.x; break end end
check("full card: the facts sit beside the picture", firstFactX and firstFactX >= ZeD.T.px(140), firstFactX)

-- ---------------------------------------------------------------------------
-- 312 (QA, Dec 10 2026): a print on the ground shows its drawn part alone, on the game's gray ground, in the box and
-- the header; a dropping keeps its own picture on the card's
-- ---------------------------------------------------------------------------
local function tex(n, w2, h2) return { name = n, getWidth = function() return w2 end, getHeight = function() return h2 end } end
getTexture = function(n) return tex("tile", 128, 256) end
instanceof = function(o, c) return o._cls == c or (c == "InventoryItem" and o._cls == "Food") end
ZeD.ObjectCards.call = function(o, m, ...) if o and o[m] then return o[m](o, ...) end return nil end
ZeD.ObjectCards.spriteIcon = function() return tex("print", 10, 14) end
ZeD.paperTone = function(c) return c end
registered = nil
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
ok, err = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/ObjectCardTrack.lua")
def = registered or def
local at = {}
local ground = { _cls = "IsoAnimalTrack", getAnimalTracks = function() return at end, getSquare = function() return "sq" end,
    getSprite = function() return { getName = function() return "tracks_01_0" end } end }
local dung = { _cls = "Food", getAnimalTracks = function() return at end, getTex = function() return tex("dung", 32, 32) end,
    isInPlayerInventory = function() return true end }
local function pics(track)
    local t = def.resolve({}, track)
    local drew, rects = nil, 0
    local card = { drawText = function() end, drawRect = function() rects = rects + 1 end,
        drawTextureScaledAspect2 = function(_, tx, x, y, w, h) drew = { n = tx.name, w = w, h = h, x = x } end }
    t.d = { level = 2, type = "a", species = "b", fresh = "c" }
    def.body(card, 0, 0, half, t, {})
    return t, drew, rects
end
local t, drew, rects = pics(ground)
check("a print: its drawn part, not the whole tile", drew and drew.n == "print", drew and drew.n)
check("a print: on the gray ground, the header's too", rects == 1 and t.iconBack ~= nil, rects)
check("a print: no more than 8 units a pixel", drew and drew.w <= 10 * ZeD.T.px(8) and drew.h <= 14 * ZeD.T.px(8), drew and drew.w)
check("a print: larger than at 4 units a pixel (Dec 11: specks)", drew and drew.h > 14 * ZeD.T.px(4), drew and drew.h)
t, drew, rects = pics(dung)
check("a dropping: its own picture, no ground", drew and drew.n == "dung" and rects == 0 and t.iconBack == nil, rects)

-- 312: the foot strip's height is whole, so no row goes unpainted between it and the band under it
do
    local f = io.open(ROOT .. "42/media/lua/client/ZeD/ObjectCards.lua", "rb")
    local src = string.gsub(f:read("*a"), "\r\n", "\n")
    f:close()
    local a = string.find(src, "local function footStripH(", 1, true)
    local b = a and string.find(src, "\nend\n", a, true)
    local fn = a and loadstring(string.sub(src, a, b + 4) .. "return footStripH")
    ZeD.TM.getFontHeight = function() return 23.4 end
    local n = fn and fn()({ "one", "two" })
    check("the foot strip's height is whole, and holds its lines", n and n == math.floor(n) and n >= 2 * 23.4, n)
end

print("oc_track_half_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
