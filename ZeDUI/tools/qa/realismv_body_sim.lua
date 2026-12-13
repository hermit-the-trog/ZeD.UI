-- ZeDUI/tools/qa/realismv_body_sim.lua  (1.2, Dec 12 2026, Build): RealismV's rolled body on ZeD's Character window
-- (ModSupport/RealismV.lua and the rows in ZeD_MainMenuLooks.lua), no game running.
--   OFF     without the mod nothing is hooked, no rows
--   SHOW    the window up: a body is rolled on the hidden screen; the game's clothes and layout are not run there; the
--           screen is hidden again, the figure's preview shape stays on
--   ROWS    under Skin Color: the mod's list with its button, then the facts; the facts are no stop for the pad
--   KEEP    the same body back on after a change, after Back and Next, with a new Strength; the skin color stays
--   GRAY    the gray is put back after a new hair color, the color list marks the one picked; gone with a young body
--   HEAVY   an Overweight or Obese body is put on a few times more, then no more
--   PAD     left and right between the list and the button, A on each
-- The window's stubs are hair_pics_sim.lua's own (its text up to its first section).
-- Run from the repo root:  lua51 ZeDUI/tools/qa/realismv_body_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]realismv_body_sim%.lua$", "")
local f = assert(io.open(ROOT .. "ZeDUI/tools/qa/hair_pics_sim.lua", "rb"))
local base = f:read("*a"):gsub("\r\n", "\n"); f:close()
local stop = base:find('section("POOL")', 1, true)
assert(stop, "hair_pics_sim.lua: its POOL section is gone")
local body = [==[
-- the figure: a HumanVisual with what the mod and ZeD touch
local hv = D.hv
hv.skin, hv.nat, hv.natB = 2, { 0.6, 0.5, 0.3 }, { 0.6, 0.5, 0.3 }
local function col(c) return { c = c, getRedFloat = function() return c[1] end, getGreenFloat = function() return c[2] end, getBlueFloat = function() return c[3] end } end
function hv:getSkinTextureIndex() return self.skin end
function hv:setSkinTextureIndex(i) self.skin = i end
function hv:getNaturalHairColor() return col(self.nat) end
function hv:getNaturalBeardColor() return col(self.natB) end
function hv:setHairColor(c) self.color = c.c end
function hv:setBeardColor(c) self.beardColor = c.c end
hv.color = hv.nat

-- the game's looks screen (class and instance) and the mod, as its hooks stand
local log = {}
local function n(what) local k = 0; for _, l in ipairs(log) do if l == what then k = k + 1 end end; return k end
CharacterCreationMain = {}
CharacterCreationMain.__index = CharacterCreationMain
function CharacterCreationMain:setVisible(on)
    self.vis = on
    if on then self:randomGenericOutfit(); self:checkAllClothingOptions(); self:onResolutionChange() end
end
function CharacterCreationMain:randomGenericOutfit() log[#log + 1] = "dress"; self:disableBtn() end
function CharacterCreationMain:checkAllClothingOptions() end
function CharacterCreationMain:onResolutionChange() log[#log + 1] = "layout" end
function CharacterCreationMain:disableBtn() end
setmetatable(V, CharacterCreationMain)
V.avatarPanel = { setSurvivorDesc = function() log[#log + 1] = "avatar" end }
V.onHairColorPicked = function(self, c) hv.nat = { c.r, c.g, c.b }; hv.color = hv.nat; self:disableBtn() end
local STR, NEXT, previewOn = 5, { tier = 2, tierName = "Lean", heightCm = 168, weight = 87.2, bf = 0.12, leanMass = 62, startAge = 34 }, nil
RSF = { CharCreationPreview = {} }
local C = RSF.CharCreationPreview
local function put(roll)
    hv.body = roll.tier
    log[#log + 1] = "body"
    if (roll.startAge or 0) >= 32 then hv.color = { hv.nat[1] + 0.1, hv.nat[2] + 0.1, hv.nat[3] + 0.1 } end
    if (roll.startAge or 0) >= 35 then hv.skin = 1 end
    previewOn = true
end
function C.previewModeOff() previewOn = false; return true end
function C.rollAndApply()
    if C.off then C.preRoll = nil; return end
    log[#log + 1] = "roll"
    local r = {}
    for k, v2 in pairs(NEXT) do r[k] = v2 end
    r.female, r.strLevel = D.female, STR
    C.preRoll = r
    put(r)
end
do  -- (RSF_CharCreationPreview.lua's hooks)
    local sv, db = CharacterCreationMain.setVisible, CharacterCreationMain.disableBtn
    function CharacterCreationMain:setVisible(on)
        sv(self, on)
        if on then
            local p = C.preRoll
            if p and p.female == D.female then
                if STR ~= p.strLevel then p.strLevel = STR; p.leanMass = 62 + (STR - 5) * 4 end
                put(p)
            else C.rollAndApply() end
            if not self._rsfBodyTypeCombo then
                self._rsfBodyTypeCombo = combo({ "Random", "Skinny", "Lean", "Normal", "Overweight", "Obese" }, {}, function(_, c)
                    C.bodyTypeFilter = (c.selected > 1) and c.selected - 1 or nil; C.rollAndApply() end, self)
            end
        else C.previewModeOff("creation hidden", true) end
    end
    function CharacterCreationMain:disableBtn()
        db(self)
        if C.preRoll and C.preRoll.female ~= D.female then C.rollAndApply() end
    end
end
local drew = 0
function ZeD_MMLooks:prerender() drew = drew + 1 end
ZeD.Molecules = setmetatable({ buttonW = function(s) return #s * 7 + 20 end }, { __index = function() return noop end })
MM.drawBtn = function(_, b, hot, focus) log[#log + 1] = "btn:" .. b.text .. (focus and ":focus" or "") end
local texts = {}
W.drawText = function(_, s, x, y) texts[s] = { x = x, y = y } end
local words = { UI_RSF_CC_BodyFat = "BF %1%%", UI_RSF_CC_Muscle = "Muscle %1 kg", UI_RSF_CC_Age = "Age %1", UI_RSF_CC_Body = "Body: %1",
                UI_RSF_BC_Shape_Lean = "Lean", UI_RSF_CC_Overweight = "Overweight", UI_characreation_bodytype = "Body Type", UI_RSF_CC_Reroll = "Re-roll Body" }
getText = function(k, a) local s = words[k] or k; return (s:gsub("%%1", tostring(a or "")):gsub("%%%%", "%%")) end
local function load() assert(loadfile(ROOT .. "42/media/lua/client/ZeD/ModSupport/RealismV.lua"))() end
local quiet = print
print = function(s) if not tostring(s):find("loaded") then quiet(s) end end

section("OFF")
load()
check("without the mod: nothing", (ZeD.ModSupport or {}).RealismV == nil and rowOf("facts") == nil)
getActivatedMods = function() return list({ "\\RealismV" }) end
load()
local S = ZeD.ModSupport.RealismV
check("with it on: loaded", S ~= nil)
check("no body rolled yet: no rows", rowOf("facts") == nil and rowOf("combobtn") == nil)

section("SHOW")
W:onShow()
check("a body is rolled", C.preRoll ~= nil and n("roll") == 1, n("roll"))
check("dressed once, by ZeD", n("dress") == 1, n("dress"))
check("the game's layout is not run", n("layout") == 0)
check("the screen is hidden again", V.vis == false)
check("the figure keeps its preview shape", previewOn == true)
check("the game's own functions are back", rawget(V, "randomGenericOutfit") == nil and rawget(V, "onResolutionChange") == nil)

section("ROWS")
local rows = W:rowsNow()
local at
for i, r in ipairs(rows) do if r.kind == "combobtn" then at = i end end
check("under Skin Color", at and rows[at - 1].key == "skin" and rows[at + 1].kind == "facts", at)
check("the words", at and rows[at].label == "Body Type" and rows[at + 1].label == "Body: Lean", at and rows[at + 1].label)
local cells = at and table.concat(rows[at + 1].cells, "|")
check("the facts", cells == "168 cm|87 kg|BF 12%|Muscle 62 kg|Age 34", cells)
frame()
check("the facts are drawn in a line", texts["168 cm"] and texts["Age 34"] and texts["168 cm"].y == texts["Age 34"].y and texts["Age 34"].x > texts["Muscle 62 kg"].x)
check("the button is drawn", n("btn:Re-roll Body") == 1)
W._specs, W._hits = {}, {}; texts = {}
W:drawRows(0, 0, 420, LIST_H, W:rowsNow(), nil, false)
check("a narrow list: on more lines", texts["Age 34"].y > texts["168 cm"].y)
frame()
local stops = 0
for _, b in ipairs(W._specs) do if b.rowRef and b.rowRef.kind == "facts" then stops = stops + 1 end end
check("the facts are no stop for the pad", stops == 0)
hitOf(":pair$").fn()
check("Re-roll Body rolls again", n("roll") == 2)
W:openCombo({ control = V._rsfBodyTypeCombo }, {})

section("KEEP")
local r0 = n("roll")
W:prerender()
local b0 = n("body")
W:prerender()
check("nothing changed: nothing put on", n("body") == b0)
V:disableBtn(); hv.body = nil
W:prerender()
check("after a change the same body is back on", hv.body == 2 and n("roll") == r0)
check("and the window draws", drew == 3, drew)
check("no new clothes for it", n("dress") == 1)
STR = 8
W:onShow()
check("Back and Next: the same body, with the new Strength", n("roll") == r0 and C.preRoll.leanMass == 74 and C.preRoll.heightCm == 168)
NEXT.startAge = 38
C.rollAndApply()
check("an older body: the skin color stays the player's", hv.skin == 2, hv.skin)
V:disableBtn(); W:prerender()
check("also when it is put back on", hv.skin == 2, hv.skin)
D.female = true
V:disableBtn(); W:prerender()
check("a new sex: a new roll", n("roll") == r0 + 2 and C.preRoll.female == true, n("roll"))
check("the skin color still the player's", hv.skin == 2)
D.female = false
V:disableBtn(); W:prerender()

section("GRAY")
V:onHairColorPicked({ r = 0.9, g = 0.8, b = 0.5 })
W:prerender()
check("the new color is grayed", math.abs(hv.color[1] - 1.0) < 1e-6, hv.color[1])
local hr = rowOf("swatch", "hair")
check("the list marks the color picked", hr and hr.cur == 3, hr and hr.cur)
NEXT.startAge = 26
C.rollAndApply()
check("a young body: no gray left", hv.color[1] == 0.9, hv.color[1])
NEXT.startAge = 34

section("HEAVY")
NEXT.tier, NEXT.tierName = 4, "Overweight"
V._rsfBodyTypeCombo.selected = 5
V._rsfBodyTypeCombo.onChange(V, V._rsfBodyTypeCombo)
check("the list's pick reaches the mod", C.bodyTypeFilter == 4 and C.preRoll.tier == 4)
b0 = n("body")
for _ = 1, 60 do W:prerender() end
check("put on six times more, then no more", n("body") - b0 == 6, n("body") - b0)
check("never rolled again for it", C.preRoll.tier == 4 and n("dress") == 2, n("dress"))
local nc = combo({ "Random", "a", "b", "c", "Overweight", "d" }, {}, noop, V)
V._rsfBodyTypeCombo = nc
S.apply()
check("a list made anew shows the type kept", nc.selected == 5)

section("PAD")
gamepad = true
frame()
local spec
for _, b in ipairs(W._specs) do if b.rowRef and b.rowRef.kind == "combobtn" then spec = b end end
W.focusId = spec.id
local opened, o0 = 0, ZeD_MMLooks.openCombo
W.openCombo = function() opened = opened + 1 end
W:activateRow(spec.rowRef)
check("A on the list opens it", opened == 1)
check("right: the button", W:nudge(spec.rowRef, 1) == true and W:clothCol(spec.rowRef) == "btn")
r0 = n("roll")
W:activateRow(spec.rowRef)
check("A on the button rolls", n("roll") == r0 + 1 and opened == 1)
log = {}
frame()
check("it wears the pad's mark", n("btn:Re-roll Body:focus") == 1)
W:nudge(spec.rowRef, -1)
check("left: the list again", W:clothCol(spec.rowRef) == "item")
gamepad = false

section("LEAVE")
previewOn = true
W:returnParts()
check("leaving the page ends the preview shape", previewOn == false)
C.off, C.preRoll = true, nil
W:onShow()
check("the mod's random body turned off: no rows", C.preRoll == nil and rowOf("facts") == nil and rowOf("combobtn") == nil)
C.preRoll = { isGUChild = true }
check("Growing Up's child: no rows", rowOf("facts") == nil)
C.preRoll = nil
local tw = setmetatable({ kind = "tiylLooks", field = anyNoop() }, ZeD_MMLooks)
local l0 = #log
pcall(tw.prerender, tw)
check("This Is Your Life's record is left alone", #log == l0)

print("realismv_body_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
]==]
arg[0] = (arg[0]:gsub("realismv_body_sim%.lua$", "hair_pics_sim.lua"))
local chunk, err = loadstring(base:sub(1, stop - 1) .. body, "@realismv_body_sim")
if not chunk then print("FAIL " .. tostring(err)); print("realismv_body_sim: 1 checks, 1 failed"); os.exit(1) end
chunk()
