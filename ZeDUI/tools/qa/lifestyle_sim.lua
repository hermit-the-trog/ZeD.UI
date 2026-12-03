-- ZeDUI/tools/qa/lifestyle_sim.lua  (Dec 3 2026, Build; punch list 283, Lifestyle: Hobbies)
-- QA's side by side (f49a4ec85) found the mod's actions reading WORKING on ZeD's action bar. With no game running,
-- AB.label (cut out of the real ZeD_ActionBar.lua) and the real ModSupport/LifestyleHobbies.lua run on stub actions
-- built the way the game derives timed actions. It checks:
--   every action the mod derives in its TimedActions folder that shows a bar has words, none WORKING; the ones named
--   by ZeD's words point at a key ZeD has in English; the easel's two jobs read apart; without the mod on, the file
--   does nothing.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_sim.lua [path to the mod's TimedActions folder]
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local MOD_TA = arg and arg[1]
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p)
    local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s
end

getText = function(k) return k end
ZeD = { tr = function(k) return "TR:" .. k end, upper = function(s) return string.upper(s) end, trDefault = function() end }
ZeD.ActionBar = {}
local AB = ZeD.ActionBar

local src = read(ROOT .. "42/media/lua/client/ZeD/ZeD_ActionBar.lua")
local la = src:find("\nAB.LABELS = {", 1, true)
local lb = src:find("\n}\n", la, true)
local sa = src:find("\nlocal SMALL = ", 1, true)
local sb = src:find("\nfunction AB.label(action)", sa, true)
local nb = src:find("\nend\n", sb + 1, true)
check("the pieces are found", la and lb and sa and sb and nb)
if not (la and lb and sa and sb and nb) then print("lifestyle_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
assert(loadstring("local AB = ...\n" .. src:sub(la + 1, lb + 2) .. src:sub(sa + 1, nb + 4)))(AB)

local Base = { Type = "ISBaseTimedAction" }
Base.__index = Base
function Base:derive(t) local o = {}; setmetatable(o, self); self.__index = self; o.Type = t; return o end
function Base.new(cls, extra)
    local o = {}; setmetatable(o, cls); cls.__index = cls
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
end

-- the support file: first with the mod off (nothing registered), then on
local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
dofile(supp)
check("with the mod off the file registers nothing", next(AB.modLabelKeys or {}) == nil and not ZeD.ModSupport)
-- the mod's moodle manager, as far as the support file reaches it: newType makes one element per moodle
LSMoodleManager = { newType = function(player, name)
    local el = { vis = true, drew = 0, name = name }
    function el:isVisible() return self.vis end
    function el:setVisible(v) self.vis = v end
    function el:render() self.drew = self.drew + 1 end
    function el:update() if not self.vis then self.vis = true end end
    return el
end }
MODS = { "\\LifestyleHobbies" }
ZeD.ItemCard = { addSection = function(id, def) ZeD.ItemCard._sec = ZeD.ItemCard._sec or {}; ZeD.ItemCard._sec[id] = def end }
dofile(supp)
local LS = ZeD.ModSupport and ZeD.ModSupport.Lifestyle
check("with the mod on the file loads", LS ~= nil)

-- the keys ZeD's words point at are real (English UI.json)
local ui = read(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
for t, v in pairs(LS.SAME_AS) do
    check(t .. ": ZeD has words for " .. v, ui:find('"UI_ZeD_Act_' .. v .. '"', 1, true) ~= nil)
    local cls = Base:derive(t)
    check(t .. " reads ZeD's words", AB.label(Base.new(cls)) == "TR:UI_ZeD_Act_" .. v, AB.label(Base.new(cls)))
end
for t, w in pairs(LS.WORDS) do
    local cls = Base:derive(t)
    check(t .. " reads " .. w, AB.label(Base.new(cls)) == w, AB.label(Base.new(cls)))
end
local Canvas = Base:derive("LSCanvasAction")
check("the easel: a new canvas", AB.label(Base.new(Canvas, { newEasel = true })) == "SETTING UP THE EASEL")
check("the easel: the painting taken", AB.label(Base.new(Canvas, { savePainting = true })) == "TAKING THE PAINTING")
check("a mod action from the base class alone still reads its fallback", AB.label(Base.new(Base:derive("ZZFrobnicate"))) ~= "PRACTICING")

-- the Skills tab: a skill switched off in the sandbox is hidden, the rest stay
local function perk(id) return { getType = function() return id end } end
SandboxVars = { Text = { DividerArt = true, DividerHygiene = false, DividerMeditationNew = true, DividerMusicNew = true } }
check("Art stays (its switch on)", not LS.skillOff(perk("Art")))
check("Cleaning is hidden (its switch off)", LS.skillOff(perk("Cleaning")))
check("Dancing is hidden (its switch missing, the mod's rule)", LS.skillOff(perk("Dancing")))
check("a game skill stays", not LS.skillOff(perk("Woodwork")))
check("the hide hook is registered", ZeD.SkillsTab and ZeD.SkillsTab.hideHooks and ZeD.SkillsTab.hideHooks[1] == LS.skillOff)

-- the item card: a gadget's stats
instanceof = function(o, c) return type(o) == "table" and o._class == c end
LSInventionDefs = { Items = { Harvester = true, PowerAxe = true } }
LSInv = { getImprovNum = function(d, t) return 3, 1 end }
LSUtil = { inventionIsFull = function(inv) return inv.full == true end }
local function item(t, md) return { _class = "InventoryItem", getType = function() return t end, getModData = function() return md end,
    getTreeDamage = function() return 40 end } end
check("a plain item has no gadget rows", LS.inventionRows(item("Axe", {})) == nil)
check("a gadget type without the mod's data has none", LS.inventionRows(item("Harvester", {})) == nil)
local rows = LS.inventionRows(item("Harvester", { movableData = { improvementData = {}, inventionData = { sensors = { 5, 12 }, fuelUses = 3, fuelContainer = { 12 } } } }))
local got = {}
for _, r in ipairs(rows or {}) do got[r[1]] = r[2] end
check("the harvester: improvements", got["IGUI_Inventions_Stats_Imp"] == "3 (1)" or got["Improvements (special)"] == "3 (1)", got["Improvements (special)"])
check("the harvester: range", got["Range"] == "5", got["Range"])
check("the harvester: harvest max", got["Harvest Max"] == "12", got["Harvest Max"])
check("the harvester: fuel a quarter", got["Fuel"] == "25%", got["Fuel"])
local axe = LS.inventionRows(item("PowerAxe", { movableData = { inventionData = { fuelUses = 1, full = true } } }))
local ga = {}
for _, r in ipairs(axe or {}) do ga[r[1]] = r[2] end
check("the power axe: tree damage from the item", ga["Tree Dmg"] == "40 / 250", ga["Tree Dmg"])
check("the power axe: a full tank", ga["Fuel"] == "100%", ga["Fuel"])
check("the card section is registered", ZeD.ItemCard and ZeD.ItemCard._sec and ZeD.ItemCard._sec.lifestyle_gadget ~= nil)

-- moodles: the mod's in ZeD's column (punch 284, piece 1)
check("moodle level: under 0.15 is off", LS.moodleLevel(0.1) == 0)
check("moodle level: 0.15 / 0.3 / 0.5 / 0.7 are 1 to 4", LS.moodleLevel(0.15) == 1 and LS.moodleLevel(0.3) == 2
    and LS.moodleLevel(0.5) == 3 and LS.moodleLevel(0.7) == 4 and LS.moodleLevel(0.95) == 4)
local f, t, d = LS.moodleArt("HygieneBad", 4, { Tiers = 3, Icon = 0 })
check("moodle art: three tiers at level 4, the third picture and the L4 words", f == "HygieneBad3.png" and t == "Moodles_HygieneBad_L4" and d == "Moodles_HygieneBad_L4_desc", f .. " " .. t)
f, t = LS.moodleArt("MusicGood", 4, { Tiers = 1, Icon = 0 })
check("moodle art: one tier, its one extra picture from level 2", f == "MusicGood1.png" and t == "Moodles_MusicGood_L2", f .. " " .. t)
f, t = LS.moodleArt("HygieneGood", 3, { Tiers = 0, Icon = 1 })
check("moodle art: Icon 1, one picture and the level's words", f == "HygieneGood.png" and t == "Moodles_HygieneGood_L3", f .. " " .. t)
f, t = LS.moodleArt("Zen", 4, { Tiers = 1, Icon = 3 })
check("moodle art: Icon 3, one picture and one text", f == "Zen.png" and t == "Moodles_Zen_L1", f .. " " .. t)
f, t = LS.moodleArt("Mind", 3, { Tiers = 2, Icon = 2 })
check("moodle art: Icon 2, the level's picture and one text", f == "Mind2.png" and t == "Moodles_Mind_L1", f .. " " .. t)
getTexture = function(p) if p:find("/48/", 1, true) then return { path = p } end return nil end
package.loaded["Properties/MoodleProperties"] = { { name = "HygieneGood", Tiers = 0, Icon = 1 }, { name = "Gloomy" }, { name = "WasTaughtSkill" }, { name = "Zen" } }
local md = { LSMoodles = {
    HygieneGood = { Value = 0.55, Level = 0, Tiers = 0, Icon = 1, Alignment = "Good" },
    Gloomy = { Value = 0.1, Level = 2, Tiers = 0, Icon = 0, Alignment = "Bad" },
    WasTaughtSkill = { Value = 0.2, Level = 0, Tiers = 1, Icon = 3, Alignment = "Good" },
    Zen = { Value = 0.8, Level = 0, Tiers = 1, Icon = 3, Alignment = "Good" },
}, WasTaughtLast = "Carpentry" }
local pl = { getModData = function() return md end }
local out = {}
LS.listMoodles(pl, 0, 48, out)
local ks = {}
for i, e in ipairs(out) do ks[i] = e.key end
check("moodle list: the lit ones, in the mod's order", table.concat(ks, ",") == "LS:HygieneGood,LS:WasTaughtSkill,LS:Zen", table.concat(ks, ","))
check("moodle list: a level, good or bad, its picture at the slot's size", out[1].level == 3 and out[1].gbn == 1
    and out[1].tex and out[1].tex.path == "media/ui/moodles/48/HygieneGood.png", out[1].tex and out[1].tex.path)
check("moodle list: the words", out[1].name == "Moodles_HygieneGood_L3" and out[1].desc == "Moodles_HygieneGood_L3_desc", out[1].name)
check("moodle list: who taught the skill", out[2].name == "Moodles_WasTaughtSkill_L1 (IGUI_perks_Carpentry)", out[2].name)
check("moodle list: the level written back, as the mod's own drawing does", md.LSMoodles.HygieneGood.Level == 3
    and md.LSMoodles.Gloomy.Level == 0 and md.LSMoodles.Zen.Level == 4)
local out2 = {}
LS.listMoodles(pl, 1, 48, out2)
check("moodle list: none for a second player (the mod keeps them for the first)", #out2 == 0)
md.LSMoodles.Gloomy.Value = 0.35
out = {}; LS.listMoodles(pl, 0, 48, out)
check("moodle list: a bad one is bad", out[2] and out[2].key == "LS:Gloomy" and out[2].gbn == 2)
-- hiding the mod's own while ZeD shows them
local el = LSMoodleManager.newType(pl, "Zen")
check("moodle hide: the mod's elements are kept", LS._moodleEls.Zen == el)
ZeD.Moodles = { extrasShown = function() return true end }
el:render(); el:update()
check("moodle hide: in ZeD, the mod's element neither draws nor shows", el.drew == 0 and not el.vis)
LS.moodleTick()
check("moodle hide: the tick keeps it hidden", not el.vis)
ZeD.Moodles = { extrasShown = function() return false end }
LS.moodleTick()
check("moodle hide: ZeD not showing them, the mod's shows again", el.vis)
el:render()
check("moodle hide: and draws", el.drew == 1)
ZeD.Moodles = nil

-- the note: sized by the mod's steps in the type it is given (here 1 px a letter with the game's type, 1.6 with ZeD's)
local function mx(k) return function(_, s) return math.floor(#s * k) end end
local function my(_, s) local n = 1; for _ in s:gmatch("<LINE>") do n = n + 1 end; return n * 20 end
local long = string.rep("a", 400)
local w1, h1, a1 = LS.noteSize("game", long, 300, 50, true, mx(1), my)
local w2, h2, a2 = LS.noteSize("zed", long, 300, 50, true, mx(1.6), my)
check("the note: the game's type takes the second step", w1 == 370 and a1 == 70, w1)
check("the note: a wider type takes a wider step", w2 > w1 and w2 <= 700 and a2 == w2 - 300, w2)
local w3 = LS.noteSize("zed", "short", 300, 50, true, mx(1.6), my)
check("the note: short words keep the note's own width", w3 == 300, w3)
local _, h4 = LS.noteSize("zed", "a<LINE>b<LINE>c", 300, 50, false, mx(1), my)
check("the note: three lines grow it to their height", h4 == 70, h4)
-- fitNote: ZeD's F5 type, the x moved by the widening, under the corner watch when they overlap
ZeD.T = { fontF5 = "F5", px = function(n) return n end }
getTextManager = function() return { MeasureStringX = function(_, f, s) return #s end, MeasureStringY = function() return 20 end } end
local watch = { _belt = false, getIsVisible = function() return true end, getHeight = function() return 150 end,
    getWidth = function() return 200 end, getAbsoluteX = function() return 1080 end, getAbsoluteY = function() return 0 end }
ZeD.Watch = { getInstance = function() return watch end }
local note = { x = 880, y = 110, width = 300, height = 50 }
LS.fitNote(note, 880, 110, 300, 50, { nil, long })
check("the note: drawn in ZeD's F5 type", note.font == "F5")
check("the note: moved left by what it grew", note.x == 880 - (note.width - 300), note.x)
check("the note: starts under the watch it would touch", note.y == 160, note.y)
watch.getAbsoluteX = function() return 1300 end
local note2 = { x = 880, y = 110 }
LS.fitNote(note2, 880, 110, 300, 50, { nil, "short" })
check("the note: stays where it is clear of the watch", note2.y == 110, note2.y)
watch._belt = true; watch.getAbsoluteX = function() return 1080 end
local note3 = { x = 880, y = 110 }
LS.fitNote(note3, 880, 110, 300, 50, { nil, "short" })
check("the note: a watch on the belt is not in the corner", note3.y == 110, note3.y)

-- the main menu: the bubbles added again over the desk once, and shown only on the desk's main view
local order = {}
local function el(name) local e = { javaObject = {}, vis = true, name = name }
    function e:isVisible() return self.vis end; function e:setVisible(v) self.vis = v end; return e end
local m = { inGame = false }
for _, k in ipairs(LS.MENU_PARTS) do m[k] = el(k) end
function m:removeChild(e) order[#order + 1] = "-" .. e.name end
function m:addChild(e) order[#order + 1] = "+" .. e.name end
local root = el("desk")
MainScreen = { instance = m }
ZeD.MainMenu = { root = root, view = "main", isUp = function() return true end }
LS.menuFrame()
check("the menu: every part added again over the desk", #order == #LS.MENU_PARTS * 2 and order[2] == "+bubble_music"
    and order[#order] == "+LSMenuScreenshot2", table.concat(order, " "))
LS.menuFrame()
check("the menu: only once for a desk", #order == #LS.MENU_PARTS * 2, #order)
check("the menu: the bubbles show on the desk's main view", m.bubble_art.vis)
ZeD.MainMenu.view = "mods"
LS.menuFrame()
check("the menu: the bubbles hide while a desk window is open", not m.bubble_art.vis and not m.bubble_disco.vis)
ZeD.MainMenu.view = "main"
LS.menuFrame()
check("the menu: back on the main view they show again", m.bubble_art.vis)
m.inGame = true; ZeD.MainMenu.view = "mods"
LS.menuFrame()
check("the menu: in a game the mod's own rule stands", m.bubble_art.vis)

-- every action the mod itself derives (its TimedActions folder, when given) that shows a bar has words
if MOD_TA then
    local p = io.popen('dir /b "' .. MOD_TA:gsub("/", "\\") .. '\\*.lua" 2>nul') or io.popen('ls "' .. MOD_TA .. '"')
    local n = 0
    for name in p:lines() do
        local s = read(MOD_TA .. "/" .. name)
        local t = s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_]+)")
        t = select(2, s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_]+)")) or t
        local nobar = s:find("useProgressBar%s*=%s*false") ~= nil
        if t and not nobar then
            n = n + 1
            local has = LS.SAME_AS[t] or LS.WORDS[t] or t == "LSCanvasAction"
            check(t .. " (the mod's, with a bar) has words", has)
        end
    end
    p:close()
    check("the mod's actions were found", n > 20, n)
end

print("lifestyle_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
