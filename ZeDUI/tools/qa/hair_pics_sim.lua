-- ZeDUI/tools/qa/hair_pics_sim.lua  (Dec 11 2026, 1.2 suggestion 15): the Character view's hair and beard pictures and
-- its More hair color, with no game running. The real ZeD_MainMenuOptions.lua and ZeD_MainMenuLooks.lua run on Lua 5.1
-- stubs of the library, vanilla's character creation and ZeD_HairBeard's figure pieces (HB.AVM). It checks:
--   POOL     the figures are made once, as the view first shows, as window children
--   ROWS     Hair Type and Beard Type carry pictures (no beard for a woman); the row grows by the line
--   LINE     nine pictures, the one in use in the middle (at the ends the line stops at the first or last style)
--   FIGURES  each picture's figure wears its style over the character's look (a hair picture the beard in use, a beard
--            picture the hair in use, face on); one already wearing a look keeps it; six new looks a frame; the shared
--            look read every 15 frames, a new one re-dresses them
--   PICK     a click puts the style on through the box's own handler (once); the wheel over a line steps it
--   HIDE     an open drop list or the palette hides only the ones it covers (a list not placed yet, all); a picture cut by the list's
--            edge gets its part, one out of view none
--   MORE     a color on the game's list is its swatch, one off it the More well's; the well opens ZeD's palette and its
--            pick goes to the game's own hair color handler; the controller reaches it right of the last swatch
-- What it can't show is how the figures look and sit: the main menu run, in the game.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hair_pics_sim.lua
-- It prints FAIL lines and a last line "hair_pics_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]hair_pics_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local function noop() end
local COLOR = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
local mouse = { x = -1, y = -1 }
local function anyNoop() return setmetatable({}, { __index = function() return noop end }) end
local function list(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
getActivatedMods = function() return list({}) end
getText = function(k) return k end
getMouseX, getMouseY = function() return mouse.x end, function() return mouse.y end
isClient, isServer = function() return false end, function() return false end
isDebugEnabled = function() return false end
isAdmin = function() return false end
getModInfoByID = function() return nil end
getSoundManager = function() return { playUISound = noop } end
ISPanel = {}
ISUI3DModel = anyNoop()
IsoDirections = { S = "S", SE = "SE" }
ColorInfo = { new = function()
    local c = {}
    function c:set(r, g, b) self.r, self.g, self.b = r, g, b end
    function c:getR() return self.r end
    function c:getG() return self.g end
    function c:getB() return self.b end
    return c
end }
require = function() return nil end

local T = setmetatable({ px = function(n) return n end, sp = { scrollbarW = 12 }, buttonH = 24, checkboxSz = 14, disabledAlpha = 0.5,
    titleBarH = 24 }, { __index = function() return COLOR end })
ZeD = {
    T = T,
    tr = function(k) return k end,
    textCase = function(s) return s end,
    btnCase = function(s) return s end,
    Atoms = setmetatable({ truncateText = function(s) return s end, wrapText = function(s) return { s } end },
        { __index = function() return noop end }),
    Molecules = anyNoop(),
    Surface = { fill = noop },
    Safe = {},
}

local clicks = 0
local gamepad = false
local MM = setmetatable({
    ctx = {}, U = {}, views = {},
    ui = setmetatable({ plain = function(s) return s end }, { __index = function() return noop end }),
    optionGroups = setmetatable({ text = function(s) return s end }, { __index = function() return noop end }),
    gamepad = function() return gamepad end,
    fontH = function() return 16 end,
    textW = function(_, s) return #tostring(s) * 7 end,
    clickSound = function() clicks = clicks + 1 end,
    hoverSound = noop,
    rowLook = function() return false end,
}, { __index = function() return noop end })
ZeD.MainMenu = MM

local function derive(base, name)
    local c = {}
    c.__index = c
    c.Type = name
    c.derive = derive
    return setmetatable(c, { __index = base })
end
ISPanel.derive = derive
ZeD_Window = derive(nil, "ZeD_Window")
ZeD_MMWindow = derive(ZeD_Window, "ZeD_MMWindow")

-- ZeD_HairBeard's figure pieces
local made, baseReads, syncs = 0, 0, 0
local base = "look1"
ZeD.HairBeard = { AVM = {
    make = function()
        made = made + 1
        local m = { n = made, vis = false, dressed = 0 }
        function m:setSurvivorDesc(d)
            local hv = d:getHumanVisual()
            self.hair, self.beard = hv:getHairModel(), hv:getBeardModel()
            self.dressed = self.dressed + 1
        end
        function m:setDirection(dir) self.dir = dir end
        return m
    end,
    fit = function(m, w, ox, oy) m.x, m.y, m.w, m.h, m.ct, m.cb = ox + w.x, oy + w.y, w.w, w.h, w.ct or 0, w.cb or 0 end,
    sync = function(av, p, key)
        if av.descKey == key and av.desc then return end
        syncs = syncs + 1
        av.desc = av.desc or newDesc and newDesc() or nil
        av.descKey = key
    end,
    shown = function(m, on) m.vis = on end,
    baseKey = function() baseReads = baseReads + 1; return base end,
    dirHair = "SE", dirBeard = "S", minH = 6,
} }

-- a HumanVisual and a SurvivorDesc
local function newHV()
    local hv = { hair = "", beard = "", color = { 0.2, 0.1, 0.05 } }
    function hv:getHairModel() return self.hair end
    function hv:getBeardModel() return self.beard end
    function hv:setHairModel(s) self.hair = s end
    function hv:setBeardModel(s) self.beard = s end
    function hv:getHairColor()
        local c = self.color
        return { getRedFloat = function() return c[1] end, getGreenFloat = function() return c[2] end, getBlueFloat = function() return c[3] end }
    end
    return hv
end
local COMMON = { { 0.2, 0.1, 0.05 }, { 0.6, 0.5, 0.3 }, { 0.9, 0.8, 0.5 } }
function newDesc()
    local d = { female = false, hv = newHV() }
    function d:isFemale() return self.female end
    function d:getHumanVisual() return self.hv end
    function d:getCommonHairColor()
        local t = {}
        for _, c in ipairs(COMMON) do
            t[#t + 1] = { getRedFloat = function() return c[1] end, getGreenFloat = function() return c[2] end, getBlueFloat = function() return c[3] end }
        end
        return list(t)
    end
    return d
end

-- vanilla's character creation: its boxes keep the styles as their data, their handlers put them on the character
local handled = {}
local function combo(names, data, onChange, target)
    local c = { options = {}, selected = 1, onChange = onChange, target = target }
    for i, n in ipairs(names) do c.options[i] = { text = n, data = data[i] } end
    function c:getOptionText(i) return self.options[i] and self.options[i].text end
    function c:getOptionData(i) return self.options[i] and self.options[i].data end
    return c
end
local D = newDesc()
local V = {}
local HAIR = { "Bald", "Buzz Cut", "Crew Cut", "Fabian", "Grungey", "Grungey Behind Ears", "Grungey Parted", "Long Center Parting",
               "Messy", "Mullet", "Picard", "Short" }
local HAIRD = { "", "Fresh", "CrewCut", "Fabian", "Grungey", "GrungeyBehindEars", "GrungeyParted", "CentrePartingLong", "Messy",
                "Mullet", "Picard", "Short" }
local BEARD = { "None", "Chops", "Mustache", "Goatee", "Honest Abe", "Full", "Long", "Scruffy", "Chin", "Pointy Chin" }
local BEARDD = { "", "Chops", "Moustache", "Goatee", "BeardOnly", "Full", "Long", "LongScruffy", "Chin", "PointyChin" }
V.hairTypeCombo = combo(HAIR, HAIRD, function(t, c) handled[#handled + 1] = { "hair", t, c.selected }; D.hv:setHairModel(c:getOptionData(c.selected)) end, V)
V.beardTypeCombo = combo(BEARD, BEARDD, function(t, c) handled[#handled + 1] = { "beard", t, c.selected }; D.hv:setBeardModel(c:getOptionData(c.selected)) end, V)
V.genderCombo = combo({ "Male" }, { "m" }, noop, V)
V.voiceTypeCombo = combo({ "A" }, { "a" }, noop, V)
V.skinColors = {}
V.colorPickerSkin = {}
V.chestHairTickBox, V.hairStubbleTickBox, V.beardStubbleTickBox = { options = {} }, { options = {} }, { options = {} }
V.voicePitchSlider, V.voiceDemoButton = {}, {}
V.clothingCombo = {}
local hairPicked = {}
function V:onHairColorPicked(c, up) hairPicked[#hairPicked + 1] = { r = c.r, g = c.g, b = c.b, up = up } end
MainScreen = { instance = { charCreationMain = V, desc = D }, onMenuItemMouseDownMainMenu = noop }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuOptions.lua")
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuLooks.lua")

local W = setmetatable({ kind = "looks", width = 1000, height = 800, scroll = 0, _specs = {}, _hits = {}, noHelpBand = true, kids = {} }, ZeD_MMLooks)
W.getAbsoluteX, W.getAbsoluteY = function() return 0 end, function() return 0 end
W.pctx = function() return MM.ctx end
W.field = anyNoop()
W.fore = setmetatable({ x = 0, y = 0, width = 10, height = 10 }, { __index = function() return noop end })
W.sur = setmetatable({ x = 0, y = 0, width = 10, height = 10 }, { __index = function() return noop end })
W._shown = {}
-- (the rows these checks don't read draw nothing)
W.drawControl = function(self, r, ...)
    if r.kind == "slider" or r.kind == "button" or r.kind == "tick" then return end
    return ZeD_MMLooks.drawControl(self, r, ...)
end
W.addChild = function(self, m) self.kids[#self.kids + 1] = m end
for _, m in ipairs({ "setStencilRect", "clearStencilRect", "drawRect", "drawText", "drawRectBorder" }) do W[m] = noop end

local LIST_H = 1400
local function frame(h)
    W._specs, W._hits, W._picWants, W._picStrips = {}, {}, {}, {}
    W:drawRows(0, 0, 700, h or LIST_H, W:rowsNow(), nil, false)
    W:placePics()
end
local function shown()
    local out = {}
    for _, m in ipairs(W._picPool or {}) do if m.vis then out[#out + 1] = m end end
    return out
end
local function shownBy(kind)
    local out = {}
    for _, m in ipairs(shown()) do if m._use and (m._use.beard and "beard" or "hair") == kind then out[#out + 1] = m end end
    return out
end
local function hitOf(pat)
    for _, h in ipairs(W._hits) do if string.find(h.id, pat) then return h end end
    return nil
end
local function rowOf(kind, pics)
    for _, r in ipairs(W:rowsNow()) do if r.kind == kind and (pics == nil or r.pics == pics or r.key == pics) then return r end end
    return nil
end

-- ---------------------------------------------------------------------------
section("POOL")
pcall(W.onShow, W)
check("the figures are made as the view shows", W._picPool and #W._picPool == 18 and made == 18, made)
check("as window children", #W.kids == 18, #W.kids)
pcall(W.onShow, W)
check("once", made == 18 and #W.kids == 18)

-- ---------------------------------------------------------------------------
section("ROWS")
local hr, br = rowOf("combo", "hair"), rowOf("combo", "beard")
check("Hair Type carries pictures", hr and hr.control == V.hairTypeCombo)
check("Beard Type carries pictures", br and br.control == V.beardTypeCombo)
check("the row grows by the line", hr and W:rowHeight(hr, 600) == 32 + 68 + 4 + 16 + 8, hr and W:rowHeight(hr, 600))
D.female = true
check("a woman: no beard row", rowOf("combo", "beard") == nil)
-- (This Is Your Life's record, TIYL_Looks.lua, is another kind of window: it makes no figures, so its rows have no line)
local tiyl = setmetatable({ kind = "tiylLooks", field = anyNoop() }, ZeD_MMLooks)
pcall(tiyl.onShow, tiyl)
local tiylPics = false
for _, r in ipairs(tiyl:rowsNow()) do if r.pics then tiylPics = true end end
check("This Is Your Life's record: no figures, no pictures", tiyl._picPool == nil and not tiylPics and made == 18)
D.female = false

-- ---------------------------------------------------------------------------
section("LINE")
frame()
check("nine pictures a line, two lines", #W._picWants == 18, #W._picWants)
local function wantStyles(beard)
    local t = {}
    for _, w in ipairs(W._picWants) do if (w.beard and true or false) == beard then t[#t + 1] = w.style end end
    return t
end
local hs = wantStyles(false)
check("at the start: the first nine styles", hs[1] == "" and hs[9] == "Messy", hs[1] .. "/" .. tostring(hs[9]))
V.hairTypeCombo.selected = 7
frame()
hs = wantStyles(false)
check("the one in use in the middle", hs[5] == "GrungeyParted" and hs[1] == "CrewCut", tostring(hs[1]))
V.hairTypeCombo.selected = 12
frame()
hs = wantStyles(false)
check("at the end: the last nine", hs[9] == "Short" and hs[1] == "Fabian", tostring(hs[9]))
W._specs, W._hits, W._picWants, W._picStrips = {}, {}, {}, {}
W:drawRows(0, 0, 450, LIST_H, W:rowsNow(), nil, false)
local narrow = #wantStyles(false)
check("a narrow list: fewer, an odd number", narrow % 2 == 1 and narrow < 9, narrow)

-- ---------------------------------------------------------------------------
section("FIGURES")
V.hairTypeCombo.selected = 5
D.hv.hair, D.hv.beard = "Grungey", "Goatee"
for _, m in ipairs(W._picPool) do m._look, m.vis, m.dressed = nil, false, 0 end
frame()
check("six new looks a frame", #shown() == 6, #shown())
frame()
frame()
check("then all eighteen", #shown() == 18, #shown())
local okHair, okBeard = true, true
for _, m in ipairs(shownBy("hair")) do if m.hair ~= m._use.style or m.beard ~= "Goatee" or m.dir ~= "SE" then okHair = false end end
for _, m in ipairs(shownBy("beard")) do if m.beard ~= m._use.style or m.hair ~= "Grungey" or m.dir ~= "S" then okBeard = false end end
check("a hair picture: its style, the beard in use", okHair)
check("a beard picture: its beard, the hair in use, face on", okBeard)
local dressedBefore = 0
for _, m in ipairs(W._picPool) do dressedBefore = dressedBefore + m.dressed end
frame()
local dressedAfter = 0
for _, m in ipairs(W._picPool) do dressedAfter = dressedAfter + m.dressed end
check("a figure wearing its look keeps it", dressedAfter == dressedBefore, dressedAfter - dressedBefore)
V.hairTypeCombo.selected = 6
frame()
dressedBefore = dressedAfter
dressedAfter = 0
for _, m in ipairs(W._picPool) do dressedAfter = dressedAfter + m.dressed end
check("one step on: only the new style is dressed", dressedAfter - dressedBefore == 1, dressedAfter - dressedBefore)
local r0 = baseReads
for _ = 1, 30 do frame() end
check("the shared look read every 15 frames", baseReads - r0 == 2, baseReads - r0)
base = "look2"
for _ = 1, 15 do frame() end
local fresh = 0
for _, m in ipairs(shown()) do if string.find(m._look, "^look2") then fresh = fresh + 1 end end
check("a new shared look re-dresses them", fresh == 18 and syncs >= 2, fresh)
local tops = {}
for _, m in ipairs(shownBy("hair")) do tops[m.y] = true end
local nTops = 0
for _ in pairs(tops) do nTops = nTops + 1 end
check("a line's figures sit on one line", nTops == 1)

-- ---------------------------------------------------------------------------
section("PICK")
frame()
local h = hitOf(":pic3$")
local nh = #handled
h.fn()
check("a click puts the style on through the box's handler", V.hairTypeCombo.selected == 3 and #handled == nh + 1 and handled[#handled][2] == V and handled[#handled][3] == 3)
check("the game's character wears it", D.hv.hair == "CrewCut")
frame()
hitOf(":pic3$").fn()
check("the one in use again: nothing", #handled == nh + 1)
local strip = W._picStrips[1]
mouse.x, mouse.y = strip.x + 5, strip.y + 5
W:wheel(1)
check("the wheel down: the next style", V.hairTypeCombo.selected == 4, V.hairTypeCombo.selected)
W:wheel(-1)
check("the wheel up: back", V.hairTypeCombo.selected == 3)
mouse.x, mouse.y = -1, -1
W._list = { x = 0, y = 0, w = 700, h = 300 }
mouse.x, mouse.y = 10, 10
local took = W:wheel(1)
check("off the lines: the list scrolls", took == true and V.hairTypeCombo.selected == 3)
mouse.x, mouse.y = -1, -1
W.scroll = 0

-- ---------------------------------------------------------------------------
section("HIDE")
frame()
local first = shownBy("beard")[1]
-- (QA, Dec 11: with the Sex list open every picture went blank) only those under the open list hide
MM.ctx.open, MM.ctx.openSeq = "combo", 7
frame()
check("a list opened, not placed yet: none shows", #shown() == 0)
MM.ctx.dropAt = { key = "combo", seq = 7, x = first.x, y = first.y, w = 1, h = 1 }
frame()
check("the open list hides the one it covers, only", #shown() == 17 and not first.vis, #shown())
MM.ctx.openSeq = 8
frame()
check("another list, where the last one was: none until it is placed", #shown() == 0)
MM.ctx.open, MM.ctx.dropAt = nil, nil
frame()
check("closed: back", #shown() == 18, #shown())
do
    local mf = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenu.lua", "rb")
    local ms = mf and mf:read("*a") or ""
    if mf then mf:close() end
    check("the drop list says where it is, and each pop-up opened counts", ms:find("at.key, at.seq, at.x, at.y, at.w, at.h = key, MM.ctx.openSeq", 1, true) ~= nil
        and ms:find("MM.ctx.openSeq = (MM.ctx.openSeq or 0) + 1", 1, true) ~= nil)
end
W._palette = { row = {} }
W._paletteRect = { x = first.x, y = first.y, w = 1, h = 1 }
frame()
check("the palette hides the one it covers, only", #shown() == 17 and not first.vis, #shown())
W._palette, W._paletteRect = nil, nil
frame()
local hairTop = W._picStrips[1].y
W.scroll = 0
frame(hairTop + 30)
local cut
for _, w in ipairs(W._picWants) do if not w.beard then cut = w; break end end
check("a picture cut by the list's edge: its part", cut and cut.cb > 0 and cut.ct == 0, cut and cut.cb)
frame(hairTop - 20)
check("out of view: no figure", #W._picWants == 0 and #shown() == 0, #W._picWants)
frame()

-- ---------------------------------------------------------------------------
section("MORE")
D.hv.color = { 0.6, 0.5, 0.3 }
local sr = rowOf("swatch", "hair")
check("a color on the list: its swatch", sr.cur == 2, sr.cur)
D.hv.color = { 0.9, 0.1, 0.6 }
sr = rowOf("swatch", "hair")
check("a color off it: the More well's", sr.cur == 4 and math.abs(sr.more.r - 0.9) < 1e-6, sr.cur)
frame()
local mh = hitOf(":sw4$")
check("the More well is a click target", mh ~= nil)
mh.fn()
check("it opens ZeD's palette", W._palette ~= nil and W._palette.row.onColor ~= nil)
W:pickColor({ r = 0.1, g = 0.2, b = 0.9 })
local hp = hairPicked[#hairPicked]
check("the pick goes to the game's hair color handler", hp and hp.r == 0.1 and hp.b == 0.9 and hp.up == true and W._palette == nil)
gamepad = true
sr = rowOf("swatch", "hair")
W._swMem = { hair = 3 }
check("right from the last swatch", W:swatchDir(sr, "right") and W:swatchAt(sr) == 4, W:swatchAt(sr))
check("right again: it stays", W:swatchDir(sr, "right") and W:swatchAt(sr) == 4)
check("down leaves the row", W:swatchDir(sr, "down") == false)
frame()
W:activateRow(rowOf("swatch", "hair"))
check("A on it opens the palette", W._palette ~= nil)
W._palette = nil
check("left: back to the last swatch", W:swatchDir(sr, "left") and W:swatchAt(sr) == 3)
gamepad = false
local skin = { kind = "swatch", colors = { COLOR }, key = "skin", pick = noop }
check("a row without the well: as it was", W:swatchAt(skin) == 1 and W:swatchDir(skin, "right") and W:swatchAt(skin) == 1)

-- ---------------------------------------------------------------------------
section("HB")
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_HairBeard.lua", "rb")
local src = f and f:read("*a") or ""
if f then f:close() end
check("ZeD_HairBeard hands its figure pieces over", src:find("HB.AVM = { make = makeModel, fit = fitFigure, sync = syncDesc, shown = setShown, baseKey = baseKeyOf,", 1, true) ~= nil)

print("hair_pics_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
