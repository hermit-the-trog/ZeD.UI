-- ZeDUI/tools/qa/traits_b_sim.lua  (Dec 6 2026, Build; option B of the occupation and traits screen: Ache's pick,
-- Dec 5; Hermit: "build it"). The real ZeD_MainMenuTraits.lua, loaded whole over stubs of the engine and the UI,
-- with a Lumberjack picked. It checks:
--   CARD    the card reads the description: the lines the game added (the boosts "+2 Axe", the free trait's name)
--           come out of the text; a line ending in ":" is a heading; a line starting with a number puts it in the
--           number column; <br> breaks a line; the boosts show under the game's "Major Skills", zeros left out
--   SUBJ    the card shows the row under the pointer (an occupation, a trait to take, a chosen trait), else the
--           chosen occupation; a new subject scrolls it to the top; an occupation looked at but not chosen lists
--           the traits it gives
--   PANES   Positive (n) and Negative (n) as headings that stay put; the chosen traits grouped Free, Positive,
--           Negative; the occupation's free trait marked "from Lumberjack"; a free trait gives nothing back
--   DRAW    a whole frame draws with no error at 1x and 1.75x, the card last; the skills pane draws level, name,
--           XP boost and bar; nothing is drawn wider than the window
--   PAD     the grid: down past a list's end to the pane under it, up from a bottom pane to where the controller
--           was in the list over it, left / right in the same row, skipping an empty pane, down past a bottom
--           pane to the band, up from the band back; A's word only where A does something
--   STATUS  overspent, the footer line says why Next waits
--   QA      (Dec 6 2026, QA's three) the card keeps the last trait while the pointer or the pad is in the card's frame,
--           and goes back to the chosen occupation off it; Random and a build scroll the chosen occupation into sight;
--           "from <occupation>" goes under the name when the two don't fit on one line, the row taller
-- Run from the repo root:  lua51 ZeDUI/tools/qa/traits_b_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]traits_b_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

-- ------------------------------------------------------------------ the engine
local SCALE = 1
local function px(n) return math.floor(n * SCALE + 0.5) end
local function noop() end
require = function() end
Perks = { Fitness = "Fitness", Strength = "Strength", Axe = "Axe", Maintenance = "Maintenance", Carving = "Carving" }
PerkFactory = { getPerkName = function(p) return tostring(p) end }
local function jmap(t) return { _map = t } end
function transformIntoKahluaTable(m)
    local out = {}
    for k, v in pairs(m._map) do out[k] = { intValue = function() return v end } end
    return out
end
local function jlist(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end,
             contains = function(_, x) for _, y in ipairs(t) do if y == x then return true end end return false end }
end
local TRAITS = {}
local function trait(id, label, cost, free, desc, boosts)
    local t = { id = id }
    function t:getType() return id end
    function t:getLabel() return label end
    function t:getCost() return cost end
    function t:isFree() return free end
    function t:getDescription() return desc end
    function t:getTexture() return { tex = id } end
    function t:getRightLabel() return nil end
    function t:getXpBoosts() return boosts and jmap(boosts) or nil end
    TRAITS[id] = t
    return t
end
CharacterTraitDefinition = { getCharacterTraitDefinition = function(id) return TRAITS[id] end }
local axpert = trait("Axeman", "Ax-pert", 0, true, "Better at chopping trees.", nil)
local lowW = trait("LowWeight", "Low Weight", 0, true, "Light.", nil)
local dex = trait("Dextrous", "Dextrous", 2, false, "Transfers items faster.", nil)
local fast = trait("FastLearner", "Fast Learner", 6, false, "Learns faster.\n+1 Carving", { Carving = 1 })
local weak = trait("WeakStomach", "Weak Stomach", -2, false, "Sick more easily.", nil)
local slow = trait("SlowReader", "Slow Reader", -2, false, "Reads slowly.", nil)

local function occupation(id, name, cost, desc, boosts, granted)
    local o = {}
    function o:getType() return { getName = function() return "base:" .. id end } end
    function o:getUIName() return name end
    function o:getCost() return cost end
    function o:getTexture() return { tex = id } end
    function o:getXpBoosts() return jmap(boosts) end
    function o:getGrantedTraits() return jlist(granted) end
    -- vanilla's SetProfessionDescription: the text, then "+N Perk" by name, then the free traits' names
    local s = desc
    local names = {}
    for k, v in pairs(boosts) do names[#names + 1] = { k, v } end
    table.sort(names, function(a, b) return a[1] < b[1] end)
    for _, kv in ipairs(names) do s = s .. "\n" .. ((kv[2] > 0) and "+" or "") .. kv[2] .. " " .. kv[1] end
    for _, g in ipairs(granted) do s = s .. "\n" .. TRAITS[g]:getLabel() end
    function o:getDescription() return s end
    return o
end
local lumber = occupation("Lumberjack", "Lumberjack", 0,
    "Slightly faster movement through forests.<br>Less muscle strain from chopping trees.\nForaging Bonuses:\n+1.25 vision radius\n33% less affected by weather\nKnows the woods well.",
    { Axe = 2, Maintenance = 1, Strength = 1, Carving = 0 }, { "Axeman" })
local nurse = occupation("Nurse", "Nurse", 2, "Starts with medical know-how.", { Axe = 0 }, { "LowWeight" })

local function list(items) return { items = items, selected = 1 } end
local PTS = 0
local P = {
    listboxProf = list({ { text = "Lumberjack", item = lumber }, { text = "Nurse", item = nurse } }),
    listboxTrait = list({ { item = dex }, { item = fast } }),
    listboxBadTrait = list({ { item = weak }, { item = slow } }),
    listboxTraitSelected = list({ { item = axpert }, { item = lowW }, { item = dex }, { item = weak } }),
    listboxXpBoost = list({ { text = "Axe", item = { perk = "Axe", level = 2 } }, { text = "Fitness", item = { perk = "Fitness", level = 5 } },
                            { text = "Maintenance", item = { perk = "Maintenance", level = 1 } } }),
    profession = lumber,
    savedBuilds = { options = {}, selected = 0 },
}
local gave = {}
function P:PointToSpend() return PTS end
function P:negativeTraitOffset() return 0 end
function P:removeTrait(i) gave[#gave + 1] = i end
function P:checkXPBoost() end
function P:addTrait() end
function P:onSelectProf() end
MainScreen = { instance = { charCreationProfession = P } }
CharacterCreationProfession = {}
getSandboxOptions = function() return { getOptionByName = function() return { getValue = function() return 1 end } end } end
getText = function(k, a) return (k == "UI_characreation_cost") and "Cost" or ((k == "UI_characreation_MajorSkills") and "Major Skills"
    or ((k == "IGUI_GameStats_Free") and "Free" or ((k == "UI_charactercreation_needpoints") and "NEEDPOINTS" or k))) end
Texture = { getSharedTexture = function(path) if path:find("lumberjack", 1, true) then return { tex = "buckle" } end return nil end }
local MOUSE = { x = -100, y = -100 }
getMouseX = function() return MOUSE.x end
getMouseY = function() return MOUSE.y end
Keyboard = { KEY_RETURN = 28, KEY_UP = 200, KEY_DOWN = 208 }

-- ------------------------------------------------------------------ the UI
local drawn = {}   -- every text drawn this frame: { s, x, y }
local heads = {}   -- every heading: { text, count, y }
local GP = false
local T = { px = px, sp = { scrollbarW = 10 }, titleBarH = 22, fontF1 = "F1", fontF2 = "F2", fontF3 = "F3" }
local function col() return { r = 1, g = 1, b = 1, a = 1 } end
for _, k in ipairs({ "text", "textDim", "textHead", "textOnFocus", "border", "borderS", "positive", "danger", "accent", "hover" }) do T[k] = col() end
local EN = {}
do
    local f = io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb"); local s = f:read("*a"); f:close()
    for k, v in s:gmatch('"(UI_ZeD_[%w_]+)":%s*"([^"]*)"') do EN[k] = v end
end
ZeD = { T = T, Atoms = {}, Molecules = {}, Help = { set = noop }, Surface = { fill = noop } }
function ZeD.tr(k, a, b)
    local s = EN[k] or k
    if a ~= nil then s = s:gsub("%%1", tostring(a)) end
    if b ~= nil then s = s:gsub("%%2", tostring(b)) end
    return s
end
ZeD.btnCase = function(s) return s end
local function tw(font, s) return #tostring(s) * ((font == "F3") and 7 or 8) * SCALE end
function ZeD.Atoms.wrapText(s, font, w)
    local out, cur = {}, ""
    for word in tostring(s):gmatch("%S+") do
        local try = (cur == "") and word or (cur .. " " .. word)
        if cur ~= "" and tw(font, try) > w then out[#out + 1] = cur; cur = word else cur = try end
    end
    if cur ~= "" then out[#out + 1] = cur end
    return out
end
function ZeD.Atoms.truncateText(s, font, w)
    s = tostring(s)
    while #s > 0 and tw(font, s) > w do s = s:sub(1, -2) end
    return s
end
ZeD.Atoms.drawStatusDot = noop
ZeD.Atoms.fillBarCompactH = function() return px(8) end
local bars = {}
ZeD.Atoms.drawSegFill = function(p, x, y, w, h, n, v) bars[#bars + 1] = { x = x, w = w, v = v }; return false end
ZeD.Atoms.frame = noop
function ZeD.Molecules.drawSectionHeader(p, x, y, w, text, count) heads[#heads + 1] = { text = text, count = count, y = y } end
ZeD.Molecules.drawEmptyLine = function(p, x, y, w, s) drawn[#drawn + 1] = { s = s, x = x, y = y } end
ZeD.Input = { Focus = { scrollView = function() return nil end, padScroll = function() return false end } }
ZeD_Window = { prerender = noop, render = noop, createChildren = noop }
ZeD_MMWindow = { derive = function(self, name) local c = {}; c.__index = c; return setmetatable(c, { __index = self }) end,
                 joyDir = function(self, dir) self._winDir = dir end, joyA = noop,
                 new = function(cls) return setmetatable({}, cls) end }
local U = { STACK_PAD = 8 }
local W, H = 1200, 800
local UI = {
    plain = function(s) return (tostring(s or ""):gsub("<[^>]*>", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")) end,
    placeOnTube = function() return W, H end, insetBox = noop, stripSpecs = noop, drawStripAndButtons = noop,
    newEntry = function() return { setVisible = noop } end, styleEntry = noop }
local MM = { U = U, ui = UI, bandH = function() return px(40) end, gamepad = function() return GP end,
             textW = function(f, s) return tw(f, s) end, fontH = function(f) return ((f == "F3") and 14 or 18) * SCALE end,
             rowLook = function(p, x, y, w, h, sel, hot, focus) return focus and true or false end,
             scrollBar = noop, hoverSound = noop, clickSound = noop, wheel = function() return false end,
             addView = function(...) end, now = function() return 0 end }
ZeD.MainMenu = MM

-- ------------------------------------------------------------------ load the real file
local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenuTraits.lua", "rb"); local src = f:read("*a"):gsub("\r\n", "\n"); f:close()
local chunk, err = loadstring(src, "@ZeD_MainMenuTraits.lua")
check("the file loads", chunk ~= nil, err)
if not chunk then print("traits_b_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
chunk()

local widest = 0
local function newWin()
    local w = setmetatable({ scroll = { 0, 0, 0, 0, 0, 0 }, jcol = 1, jidx = 1, jlast = {}, confirm = false,
        field = { getText = function() return "" end, isFocused = function() return false end } }, { __index = function(t, k)
        local v = ZeD_MMTraits[k]
        if v ~= nil then return v end
        if type(k) == "string" and (k:find("^draw") or k:find("Stencil")) then return noop end
        return nil
    end })
    w.getAbsoluteX = function() return 0 end
    w.getAbsoluteY = function() return 0 end
    w.footerHeight = function() return px(20) end
    w.drawText = function(self, s, x, y) drawn[#drawn + 1] = { s = s, x = x, y = y }; widest = math.max(widest, x + tw("F2", s)) end
    return w
end
local function frame(win)
    drawn, heads, bars = {}, {}, {}
    win:prerender()
end
local function saw(s) for _, d in ipairs(drawn) do if d.s == s then return d end end return nil end
local function headSaw(s) for _, h in ipairs(heads) do if h.text == s then return h end end return nil end

-- ------------------------------------------------------------------ CARD
local win = newWin()
local ok, e = pcall(frame, win)
check("DRAW: a whole frame draws at 1x", ok, e)
local card = win._cols[4]
check("CARD: the top row is the card's head", card[1] and card[1].kind == "intro", card[1] and card[1].kind)
local intro = card[1] or { lines = {} }
local il = table.concat(intro.lines, "|")
check("CARD: <br> breaks the first fact's line", il:find("forests.|Less muscle", 1, true) ~= nil, il)
check("CARD: the first lines wrap beside the picture", intro.lines[1] == "Slightly faster movement through" and #intro.lines >= 3, il)
check("CARD: the cost in the game's word", intro.cost == "Cost 0", intro.cost)
check("CARD: the buckle as the picture", intro.buckle == true and intro.pic and intro.pic.tex == "buckle")
local function rowsOf(kind) local t = {} for _, r in ipairs(card) do if r.kind == kind then t[#t + 1] = r end end return t end
local function headsOf() local t = {} for _, r in ipairs(card) do if r.head then t[#t + 1] = r.head end end return t end
local hs = headsOf()
check("CARD: a line ending in a colon is a heading", hs[1] == "Foraging Bonuses", hs[1])
check("CARD: the boosts under the game's Major Skills", hs[2] == "Major Skills", hs[2])
local texts = rowsOf("text")
check("CARD: a number goes to the number column", texts[1] and texts[1].v == "+1.25" and texts[1].lines[1] == "vision radius", texts[1] and texts[1].v)
check("CARD: a percent counts as a number", texts[2] and texts[2].v == "33%" and texts[2].lines[1] == "less affected by weather", texts[2] and texts[2].v)
check("CARD: a line with no number keeps no column", texts[3] and texts[3].v == nil and texts[3].lines[1] == "Knows the woods well.", texts[3] and texts[3].lines[1])
check("CARD: the numbers share one column", texts[1] and texts[2] and texts[1].vw == texts[2].vw and texts[1].vw == tw("F3", "+1.25"))
local all = {}
for _, r in ipairs(card) do for _, l in ipairs(r.lines or {}) do all[#all + 1] = l end end
local joined = table.concat(all, "|")
check("CARD: the game's boost lines are out of the text", not joined:find("+2 Axe", 1, true) and not joined:find("+1 Maintenance", 1, true), joined)
check("CARD: a zero boost line is out too", not joined:find("0 Carving", 1, true), joined)
check("CARD: the free trait's name is out of the text", not joined:find("Ax-pert", 1, true), joined)
local flow = rowsOf("flow")[1]
local fl = {}
for _, it in ipairs(flow and flow.items or {}) do fl[#fl + 1] = it.n .. " " .. it.name end
check("CARD: the boosts in a row, by name, no zeros", table.concat(fl, ",") == "+2 Axe,+1 Maintenance,+1 Strength", table.concat(fl, ","))
check("CARD: the chosen occupation lists no free traits on the card", #hs == 2, #hs)
check("DRAW: the card draws the name and cost", saw("Lumberjack") ~= nil and saw("Cost 0") ~= nil)
check("DRAW: the card draws a boost", saw("+2") ~= nil and saw("Axe") ~= nil)
check("DRAW: the card draws the number column", saw("+1.25") ~= nil and saw("33%") ~= nil)

-- ------------------------------------------------------------------ PANES
check("PANES: Positive (n) stays over its list", win._heads[2].head == "Positive" and win._heads[2].count == 2)
check("PANES: Negative (n) stays over its list", win._heads[3].head == "Negative" and win._heads[3].count == 2)
check("DRAW: the fixed headings are drawn", headSaw("Positive") and headSaw("Positive").count == 2 and headSaw("Negative") ~= nil)
check("PANES: Starting skills over the skills", win._heads[5].head == "Starting skills" and #win._cols[5] == 3)
local c6 = win._cols[6]
local order = {}
for _, r in ipairs(c6) do order[#order + 1] = r.head or r.trait:getLabel() end
check("PANES: the chosen traits grouped Free, Positive, Negative", table.concat(order, ",") == "Free,Ax-pert,Low Weight,Positive,Dextrous,Negative,Weak Stomach", table.concat(order, ","))
check("PANES: the occupation's free trait names it", c6[2].from == "Lumberjack" and c6[3].from == nil)
check("DRAW: the note reads from Lumberjack", saw("from Lumberjack") ~= nil)
check("PANES: a free trait gives nothing back", c6[2].fn == nil and c6[3].fn == nil)
c6[7].fn()
check("PANES: a chosen trait gives back its own place in the list", gave[1] == 4, gave[1])
check("DRAW: the skills pane draws its bars", #bars == 3 and bars[2].v == 5, #bars)
check("DRAW: the skills pane draws the XP boost, none for Fitness", saw("+100%") ~= nil and saw("+75%") ~= nil)
check("DRAW: nothing wider than the window", widest <= W, widest)

-- ------------------------------------------------------------------ SUBJ
local bx = win._colBox
-- the pointer on the Nurse row (the second occupation)
MOUSE.x, MOUSE.y = bx[1].x + 20, bx[1].y + px(60) + 10
win.scroll[4] = 30
frame(win)
check("SUBJ: the card shows the occupation under the pointer", win._cols[4][1].name == "Nurse", win._cols[4][1].name)
check("SUBJ: a new subject starts at the top", win.scroll[4] == 0, win.scroll[4])
local nh = {}
for _, r in ipairs(win._cols[4]) do if r.head then nh[#nh + 1] = r.head end end
check("SUBJ: an occupation looked at lists the traits it gives", nh[#nh] == "Free" and win._cols[4][#win._cols[4]].lines[1] == "Low Weight", nh[#nh])
check("SUBJ: zero boosts give no Major Skills", nh[1] == "Free", nh[1])
-- the pointer on a trait to take
MOUSE.x, MOUSE.y = bx[2].x + 20, bx[2].y + px(30) + 5
frame(win)
local c = win._cols[4][1]
check("SUBJ: the card shows the trait under the pointer", c.name == "Fast Learner" and c.cost == "Cost -6", c.name .. " " .. tostring(c.cost))
check("SUBJ: a trait's boost line comes out of its text", c.lines[1] == "Learns faster." and c.lines[2] == nil, c.lines[2])
check("SUBJ: a trait's boost under Major Skills", win._cols[4][2] and win._cols[4][2].head == "Major Skills")
-- a mod's longer hover text on the list's row (More Description For Traits)
P.listboxTrait.items[2].tooltip = "Learns faster.\n+1 Carving\nReads in half the time."
frame(win)
c = win._cols[4][1]
check("SUBJ: a mod's longer text for a trait", c.lines[1] == "Learns faster." and c.lines[2] == "Reads in half the time.", c.lines[2])
P.listboxTrait.items[2].tooltip = nil
P.listboxProf.items[1].tooltip = "A mod's words for it."
MOUSE.x, MOUSE.y = -100, -100
frame(win)
check("SUBJ: a mod's longer text for an occupation", win._cols[4][1].lines[1] == "A mod's words for it.", win._cols[4][1].lines[1])
P.listboxProf.items[1].tooltip = nil
frame(win)
-- the pointer on the occupation's free trait
MOUSE.x, MOUSE.y = bx[6].x + 20, bx[6].y + px(26) + 5
frame(win)
c = win._cols[4][1]
check("SUBJ: a free trait's card says Free and where it comes from", c.name == "Ax-pert" and c.cost == "Free" and c.lines[#c.lines] == "From the occupation.", tostring(c.name) .. " " .. tostring(c.cost))
-- QA: from the trait into the card: the card keeps the trait, and where it was scrolled
MOUSE.x, MOUSE.y = bx[2].x + 20, bx[2].y + px(30) + 5
frame(win)
win.scroll[4] = 12
MOUSE.x, MOUSE.y = bx[4].x + 20, bx[4].y + 20
frame(win)
check("QA: into the card, the card keeps the trait", win._cols[4][1].name == "Fast Learner", win._cols[4][1].name)
check("QA: and stays where it was scrolled", win.scroll[4] == 12 or win.scroll[4] == math.max(0, (win._colTotal[4] or 0) - bx[4].h), win.scroll[4])
-- across the skills pane on the way: still the trait
MOUSE.x, MOUSE.y = bx[5].x + 20, bx[5].y + px(26) + 5
frame(win)
check("QA: over a skill, the card keeps the trait", win._cols[4][1].name == "Fast Learner", win._cols[4][1].name)
-- in the gap between the lists and the card (QA's recheck: the way down crosses it): still the trait
MOUSE.x, MOUSE.y = bx[2].x + 20, math.floor((bx[2].y + bx[2].h + bx[4].y) / 2)
frame(win)
check("QA: in the gap over the card, the card keeps the trait", win._cols[4][1].name == "Fast Learner", win._cols[4][1].name)
-- off the panes: the chosen occupation
MOUSE.x, MOUSE.y = -100, -100
frame(win)
check("QA: off the panes, the chosen occupation", win._cols[4][1].name == "Lumberjack", win._cols[4][1].name)
MOUSE.x, MOUSE.y = bx[4].x + 20, bx[4].y + 20
frame(win)
check("SUBJ: into the card from nowhere, the chosen occupation", win._cols[4][1].name == "Lumberjack")
MOUSE.x, MOUSE.y = -100, -100

-- ------------------------------------------------------------------ DRAW at 1.75x
SCALE = 1.75
W, H = 2100, 1400
widest = 0
local win2 = newWin()
ok, e = pcall(frame, win2)
check("DRAW: a whole frame draws at 1.75x", ok, e)
check("DRAW: nothing wider than the window at 1.75x", widest <= W, widest)
SCALE, W, H = 1, 1200, 800

-- ------------------------------------------------------------------ PAD
GP = true
MOUSE.x, MOUSE.y = -100, -100
local pw = newWin()
frame(pw)
pw:setJoy(1, 2)                     -- Nurse, the last occupation
pw:joyDir("down")
check("PAD: down past a list's end to the card under it", pw.focusId == "c4:1", pw.focusId)
pw:joyDir("right")
check("PAD: right along the bottom row, to the skills", pw.focusId == "c5:1", pw.focusId)
pw:joyDir("up")
check("PAD: up from a bottom pane to the list over it", pw.jcol == 2, pw.focusId)
pw:setJoy(2, 2)
pw:joyDir("down")
check("PAD: down from the positive list to the skills", pw.focusId == "c5:1", pw.focusId)
pw:joyDir("up")
check("PAD: up again lands where it was in the list", pw.focusId == "c2:2", pw.focusId)
pw:setJoy(6, 4)
pw:joyDir("down")
check("PAD: down past a bottom pane's end to the band", pw.focusId == "next", pw.focusId)
pw:joyDir("up")
check("PAD: up from the band back to the pane", pw.focusId == "c6:4", pw.focusId)
pw:setJoy(1, 1)
pw:joyDir("right"); pw:joyDir("right")
check("PAD: left / right walk the top row", pw.focusId == "c3:1", pw.focusId)
pw:joyDir("right")
check("PAD: right at the last list stays put", pw.focusId == "c3:1", pw.focusId)
frame(pw)
check("PAD: the card shows the trait the controller is on", pw._cols[4][1].name == "Weak Stomach", pw._cols[4][1].name)
local pr = pw:getFooterPrompts()
check("PAD: A takes a trait", pr[1].glyph == "A" and pr[1].label == "ContextMenu_Take", pr[1].label)
pw:setJoy(5, 1)
pr = pw:getFooterPrompts()
check("PAD: no A on a skill", pr[1].glyph ~= "A", pr[1].glyph)
pw:setJoy(6, 1)
pr = pw:getFooterPrompts()
check("PAD: no A on the occupation's free trait", pr[1].glyph ~= "A", pr[1].glyph)
pw:setJoy(6, 3)
pr = pw:getFooterPrompts()
check("PAD: A gives back a chosen trait", pr[1].glyph == "A" and pr[1].label == EN.UI_ZeD_Traits_PromptGiveBack, pr[1].label)
pw:setJoy(4, 1)
pr = pw:getFooterPrompts()
check("PAD: no A on the card", pr[1].glyph ~= "A", pr[1].glyph)
-- an empty pane is skipped: no chosen traits at all
local keep = P.listboxTraitSelected.items
P.listboxTraitSelected.items = {}
frame(pw)
check("PANES: no chosen traits, the empty line", pw._cols[6][1].kind == "empty")
pw:setJoy(5, 1)
pw:joyDir("right")
check("PAD: right past an empty pane stays put", pw.focusId == "c5:1", pw.focusId)
pw:setJoy(3, 2)
pw:joyDir("down")
check("PAD: down from the negative list over an empty pane to the band", pw.focusId == "next", pw.focusId)
P.listboxTraitSelected.items = keep

-- QA: the pad from a trait down to the skills and left into the card keeps the trait
pw:setJoy(2, 2)
frame(pw)
pw:joyDir("down"); frame(pw)
pw:joyDir("left"); frame(pw)
check("QA: the pad into the card keeps the trait", pw.focusId == "c4:1" and pw._cols[4][1].name == "Fast Learner", pw.focusId .. " " .. tostring(pw._cols[4][1].name))
pw:setJoy(1, 1); frame(pw)
check("QA: the pad back on an occupation shows it", pw._cols[4][1].name == "Lumberjack", pw._cols[4][1].name)
GP = false

-- QA: LB / RB scroll a card that runs over, from a list; the prompt only then
H, GP = 420, true
local bw = newWin()
frame(bw)
bw:setJoy(1, 1); frame(bw)
local over = (bw._colTotal[4] or 0) > bw._colBox[4].h
check("QA: (the sim's short window makes the occupation's card run over)", over, tostring(bw._colTotal[4]) .. " / " .. tostring(bw._colBox[4].h))
local hasRB = false
for _, q in ipairs(bw:getFooterPrompts()) do if q.glyph == "RB" then hasRB = true end end
check("QA: RB Scroll in the footer when the card runs over", hasRB)
bw:joyBumper(1); frame(bw)
check("QA: RB scrolls the card, the pad still on the occupation", bw.scroll[4] > 0 and bw.focusId == "c1:1" and bw._cols[4][1].name == "Lumberjack", bw.scroll[4])
bw:joyBumper(-1); bw:joyBumper(-1); frame(bw)
check("QA: LB back to the top, no further", bw.scroll[4] == 0, bw.scroll[4])
H = 800
frame(bw)
hasRB = false
for _, q in ipairs(bw:getFooterPrompts()) do if q.glyph == "RB" then hasRB = true end end
check("QA: no RB when the card fits", not hasRB)
GP = false

-- QA: Random and a build bring the chosen occupation into sight
local keepProf = P.listboxProf.items
local many = {}
for i = 1, 14 do many[i] = { text = "Job " .. i, item = (i % 2 == 0) and nurse or lumber } end
P.listboxProf.items = many
P.listboxProf.selected = 13
function P:randomizeTraits() end
CharacterCreationProfession.loadBuild = function() end
local rw = newWin()
frame(rw)
check("QA: the list starts at the top", rw.scroll[1] == 0, rw.scroll[1])
rw:random()
frame(rw)
local b1 = rw._colBox[1]
local top = 12 * px(60)
check("QA: Random scrolls the chosen occupation into sight", rw.scroll[1] > 0 and top >= rw.scroll[1] and top + px(60) <= rw.scroll[1] + b1.h, rw.scroll[1])
check("QA: and the pad comes back to it", rw.jlast[1] == 13, rw.jlast[1])
rw.scroll[1] = 0
P.listboxProf.selected = 14
rw:loadBuild(1)
frame(rw)
check("QA: a build scrolls its occupation into sight", 13 * px(60) + px(60) <= rw.scroll[1] + b1.h and rw.scroll[1] > 0, rw.scroll[1])
rw.scroll[1] = 0
frame(rw)
check("QA: only once: the wheel's scroll is the player's after", rw.scroll[1] == 0, rw.scroll[1])
P.listboxProf.items, P.listboxProf.selected = keepProf, 1

-- QA: a long occupation name: "from <it>" under the trait's name, the row taller
local fitness = occupation("Fitness", "Fitness Instructor Extraordinaire", 0, "Fit.", { Axe = 0 }, { "Axeman" })
P.profession = fitness
local lw = newWin()
frame(lw)
local fr = lw._cols[6][2]
check("QA: a long from-line goes under the name", fr.from and fr.twoLine == true and fr.h > px(30), tostring(fr.twoLine) .. " " .. tostring(fr.h))
local fd, nd = saw("from Fitness Instructor Extraordinaire"), saw("Ax-pert")
check("QA: the whole from-line drawn under the name", fd ~= nil and nd ~= nil and fd.y > nd.y and fd.x == nd.x, fd and fd.s)
P.profession = lumber
local sw = newWin()
frame(sw)
check("QA: a short one stays on the line", sw._cols[6][2].twoLine == nil and sw._cols[6][2].h == px(30))

-- ------------------------------------------------------------------ the controller's first mark (QA's F7, Dec 24 2026)
do
    local clicks, was = 0, MM.hoverSound
    MM.hoverSound = function() clicks = clicks + 1 end
    GP = true
    local nw = newWin()
    nw.jidx = 2                       -- (onShow: the chosen occupation's place)
    frame(nw)
    check("F7: opened by the controller, the hand is on the chosen occupation", nw.focusId == "c1:2" and clicks == 0, tostring(nw.focusId) .. ", " .. clicks .. " clicks")
    nw:joyDir("up")
    check("F7: and the first press moves it", nw.focusId == "c1:1" and clicks == 1, tostring(nw.focusId) .. ", " .. clicks .. " clicks")
    nw:setJoy(3, 1); clicks = 0
    nw.focusId = nil                  -- (MM.joyFocus: the controller taken up again)
    frame(nw)
    check("F7: the controller taken up later, the hand where it was", nw.focusId == "c3:1" and clicks == 0, nw.focusId)
    nw.focusId, nw.confirm = nil, "reset"
    frame(nw)
    check("F7: not with a question open (that one goes to its answers)", nw.focusId == nil, nw.focusId)
    GP = false
    nw = newWin()
    frame(nw)
    check("F7: nothing with the mouse alone", nw.focusId == nil, nw.focusId)
    MM.hoverSound = was
end

-- ------------------------------------------------------------------ a pane gone empty under the hand (QA's F7, its second read)
-- (the last chosen trait given back, or the last one taken from a list: the hand goes to Next. The controller taken up
-- again then, MM.joyFocus, found nothing in that pane, and no press did anything. Dec 24 2026)
do
    local clicks, was = 0, MM.hoverSound
    MM.hoverSound = function() clicks = clicks + 1 end
    GP = true
    local LISTS = { [2] = P.listboxTrait, [3] = P.listboxBadTrait, [6] = P.listboxTraitSelected }
    -- the control the hand is on: a row its pane has now, or a button of the band
    local function marked(w)
        local c, i = string.match(w.focusId or "", "^c(%d+):(%d+)$")
        if not c then return w.focusId ~= nil end
        return w:stops(tonumber(c))[tonumber(i)] ~= nil and w.jcol == tonumber(c) and w.jidx == tonumber(i)
    end
    for _, c in ipairs({ 2, 3, 6 }) do
        local at = "F7: pane " .. c .. " gone empty: "
        local keep = LISTS[c].items
        local nw = newWin()
        local function emptied()
            LISTS[c].items = keep; nw.focusId = nil; frame(nw)
            nw:setJoy(1, 2); nw:setJoy(c, 1); frame(nw)
            LISTS[c].items = {}; frame(nw)
        end
        emptied()
        check(at .. "the hand goes to Next", #nw:stops(c) == 0 and nw.focusId == "next", nw.focusId)
        nw:joyDir("up")
        check(at .. "Up goes back to the panes", (nw.focusId or ""):find("^c%d:") ~= nil and marked(nw), nw.focusId)
        emptied()
        nw.focusId, clicks = nil, 0       -- (MM.joyFocus)
        frame(nw)
        check(at .. "the controller taken up again, the hand on the occupation he was on", nw.focusId == "c1:2" and marked(nw) and clicks == 0, tostring(nw.focusId) .. ", " .. clicks .. " clicks")
        for _, d in ipairs({ "up", "down", "left", "right" }) do
            emptied()
            nw.focusId = nil
            nw:joyDir(d)                  -- (a press before the next frame)
            check(at .. d .. " marks a control", marked(nw) and nw.focusId ~= nil, nw.focusId)
            frame(nw); nw:joyDir(d); frame(nw)
            check(at .. d .. " again, still one", marked(nw), nw.focusId)
        end
        LISTS[c].items = keep
    end
    MM.hoverSound = was
end

-- ------------------------------------------------------------------ STATUS
PTS = -3
check("STATUS: overspent, the footer says why Next waits", pw:getStatusLine() == "NEEDPOINTS", pw:getStatusLine())
PTS = 0
check("STATUS: else the points", pw:getStatusLine() == ZeD.tr("UI_ZeD_Traits_PointsMany", 0), pw:getStatusLine())

print("traits_b_sim: " .. checks .. " checks, " .. failed .. " failed")
