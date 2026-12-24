-- ZeDUI/tools/qa/lifestyle_sim.lua  (Dec 3 2026, Build; punch list 283, Lifestyle: Hobbies)
-- QA's side by side (f49a4ec85) found the mod's actions reading WORKING on ZeD's action bar. With no game running,
-- AB.label (cut out of the real ZeD_ActionBar.lua) and the real ModSupport/LifestyleHobbies.lua run on stub actions
-- built the way the game derives timed actions. It checks:
--   every action the mod derives in its TimedActions folder that shows a bar has words, none WORKING; the ones named
--   by ZeD's words point at a key ZeD has in English; the easel's two jobs read apart; without the mod on, the file
--   does nothing.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_sim.lua [path to the mod's TimedActions folder]
-- (that folder is <the mod>/common/media/lua/shared/TimedActions; with it the mod's real note is tried too)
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
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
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
-- the mod's three pop-up makers (each counted when the mod's own is made), its two managers, a clock, sounds, its name
local made = {}
LSNote = { new = function(self, x, y, w, h, args) local o = { mod = "note", args = args }; made[#made + 1] = o; return o end }
LSWarn = { new = function(self, c, mw, mh, title, text) local o = { mod = "warn" }; made[#made + 1] = o; return o end }
LSAmbtNote = { new = function(self, x, y, w, h, p, ambt, unlock) local o = { mod = "ambt" }; made[#made + 1] = o; return o end }
LSNoteMng, LSAmbtMng = {}, {}
local NOW = 1000
getTimestampMs = function() return NOW end
local SOUNDS = {}
getSoundManager = function() return { playUISound = function(_, s) SOUNDS[#SOUNDS + 1] = s end } end
getModInfoByID = function(id) if id == "LifestyleHobbies" then return { getName = function() return "Lifestyle: Hobbies" end } end end
ZeD.logOnce = function(k, e) print("LOG " .. tostring(k) .. ": " .. tostring(e)) end
MODS = { "\\LifestyleHobbies" }
ZeD.ItemCard ={ addSection = function(id, def) ZeD.ItemCard._sec = ZeD.ItemCard._sec or {}; ZeD.ItemCard._sec[id] = def end }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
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
-- (Dec 22 2026: from 0.4.1.1 the mod sizes and scales its own note when the game's letters are tall (LSUIScale). ZeD's type on
-- top of that made giant letters, so then the font and the size are the mod's; the note still goes under the corner watch,
-- once the mod's initialise has given it its size and place)
LSUIScale = { active = function() return true end }
local function scaled(modY)
    local o = { x = 880, y = 160, width = 300, height = 50, font = "the mod's", initialise = function(s) s.y = modY end,
        getX = function(s) return s.x end, getY = function(s) return s.y end, getWidth = function(s) return s.width end, setY = function(s, v) s.y = v end }
    LS.fitNote(o, 880, 110, 300, 50, { nil, long })
    return o
end
watch._belt = false
local note4 = scaled(120)
check("the note: with the mod's own scaling on, its font and size stay", note4.font == "the mod's" and note4.width == 300 and note4.height == 50,
    tostring(note4.font) .. " " .. note4.width .. "x" .. note4.height)
note4:initialise()
check("the note: under the corner watch again after the mod has scaled it", note4.y == 160, note4.y)
watch._belt = true
local note5 = scaled(120)
note5:initialise()
check("the note: with no watch in the corner it stays where the mod put it", note5.y == 120, note5.y)
LSUIScale = nil

-- the main menu: the parts added again over the desk once; the bubbles hidden there (they live in the Lifestyle
-- folder, piece 5), the disco ball shown once the folder has thrown it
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
local BALL = false
ZeD.ModSupport.LifestyleMenu = { ballOut = function() return BALL end }
LS.menuFrame()
check("the menu: every part added again over the desk", #order == #LS.MENU_PARTS * 2 and order[2] == "+bubble_music"
    and order[#order] == "+LSMenuScreenshot2", table.concat(order, " "))
LS.menuFrame()
check("the menu: only once for a desk", #order == #LS.MENU_PARTS * 2, #order)
check("the menu: the bubbles hide on the desk", not m.bubble_art.vis and not m.bubble_music.vis and not m.bubble_disco.vis)
BALL = true
LS.menuFrame()
check("the menu: the disco ball shows once thrown", m.bubble_disco.vis and not m.bubble_home.vis)
ZeD.MainMenu.view = "mods"
LS.menuFrame()
check("the menu: the ball stays while a desk window is open", m.bubble_disco.vis and not m.bubble_art.vis)
root.vis = false
LS.menuFrame()
check("the menu: no ball while the desk is put away", not m.bubble_disco.vis)
root.vis = true; BALL = false
m.inGame = true; m.bubble_art.vis = true; ZeD.MainMenu.view = "mods"
LS.menuFrame()
check("the menu: in a game the mod's own rule stands", m.bubble_art.vis)
local SET0 = ZeD.Settings
ZeD.Settings = { lite = function() return true end }
m.inGame = false; ZeD.MainMenu.view = "main"
LS.menuFrame()
check("the menu: in Lite the bubbles show on the desk's main view", m.bubble_art.vis and m.bubble_music.vis)
ZeD.MainMenu.view = "mods"
LS.menuFrame()
check("the menu: in Lite they hide while a desk window is open", not m.bubble_art.vis)
ZeD.Settings = SET0
ZeD.ModSupport.LifestyleMenu = nil

-- the mod's pop-ups in ZeD's Messages (punch 284, piece 2): a stand-in for each while ZeD catches, ZeD's notice posted
local posted, KEEP = {}, true
ZeD.Messages = { sources = {}, wouldKeep = function(name) return KEEP and name == "Lifestyle: Hobbies" end,
    notice = function(head, text, opts)
        local it = { k = "notice", head = head, text = opts.rich or text, rich = opts.rich ~= nil, acts = opts.acts,
            key = opts.key, pn = opts.pn, balloon = text, force = opts.force, pic = opts.pic }
        posted[#posted + 1] = it
        local s = ZeD.Messages.sources[head] or { items = {} }
        ZeD.Messages.sources[head] = s
        table.insert(s.items, 1, it)
        return it
    end }
getTexture = function(path) if path == "missing.png" then return nil end return { path = path } end
check("pop-ups: the three makers are wrapped", LSNote._zedCatch and LSWarn._zedCatch and LSAmbtNote._zedCatch)
local pl = { getPlayerNum = function() return 0 end }
-- a skill's level: no ?, no X
local n1 = LSNote:new(1500, 100, 300, 50, { pl, " <CENTRE> Your <RGB:1,1,1>Music<LINE>went up", false, "media/ui/x.png", 10, false, false, false })
check("pop-ups: while ZeD catches, the note is a stand-in", LS.isStand(n1) and #made == 0, #made)
n1:initialise(); n1:addToUIManager(); LSNoteMng.NotePanel = n1
local p1 = posted[1] or {}
check("pop-ups: the note is ZeD's notice under the mod's name, always shown", p1.head == "Lifestyle: Hobbies" and p1.force == true)
check("pop-ups: the line keeps the mod's words", p1.text == " <CENTRE> Your <RGB:1,1,1>Music<LINE>went up", p1.text)
check("pop-ups: the balloon has them plain", p1.balloon == "Your Music went up", p1.balloon)
check("pop-ups: a level has no buttons and no key", p1.acts == nil and p1.key == nil and p1.pn == 0)
check("pop-ups: the mod's sound", SOUNDS[#SOUNDS] == "UI_Note_Appear")
check("pop-ups: the note's picture is on its line", p1.pic and p1.pic.path == "media/ui/x.png", p1.pic and p1.pic.path)
LS.popupTick()
check("pop-ups: the stand-in keeps the mod's place for the note's time", LSNoteMng.NotePanel == n1)
NOW = NOW + 10001
LS.popupTick()
check("pop-ups: then lets go, so the mod's queue moves on", LSNoteMng.NotePanel == nil)
-- a tutorial: a ?, an X, once a session
local n2 = LSNote:new(1500, 100, 300, 50, { pl, "Dance tutorial", "noteDance", false, 4, "noteDance", "<H1> How <LINE> Step one", true })
n2:initialise()
local p2 = posted[2] or {}
check("pop-ups: a note with no picture has none on its line", p2.pic == nil)
check("pop-ups: noSpam, once a session as the mod's note", LSNoteMng.noteDance == true)
check("pop-ups: a kind of note is one line (its queue type)", p2.key == "ls note noteDance", p2.key)
check("pop-ups: the ? and the X are the line's buttons, in the mod's words", p2.acts and #p2.acts == 2
    and p2.acts[1].label == "Tooltip_Note_Info" and p2.acts[2].label == "Tooltip_Note_ClosePerm" and p2.acts[2].primary)
check("pop-ups: More Info... shows until pressed and keeps the line open", p2.acts and p2.acts[1].shown(p2) and p2.acts[1].keep)
if p2.acts then p2.acts[1].run(p2) end
check("pop-ups: More Info... adds the tutorial under the note's words", p2.text and p2.text:find("Dance tutorial", 1, true) == 1
    and p2.text:find("Step one", 1, true) and not p2.acts[1].shown(p2), p2.text)
local ex
LSNoteMng.newExclude = function(n) ex = n end
if p2.acts then p2.acts[2].run(p2) end
check("pop-ups: Don't show this again sets it aside, as the mod's X", ex == "noteDance")
-- the warning and the ambition note
local wn = LSWarn:new(pl, 100, 86, "Failed", "The gadget broke", "UI_Fail")
wn:initialise(); wn:addToUIManager()
local p3 = posted[3] or {}
check("pop-ups: the warning is a notice with its title", LS.isStand(wn) and p3.text == "<H1> Failed <LINE> The gadget broke"
    and p3.balloon == "Failed: The gadget broke", p3.balloon)
check("pop-ups: the warning's own sound", SOUNDS[#SOUNDS] == "UI_Fail")
local an = LSAmbtNote:new(1, 1, 360, 68, pl, { name = "Brushmaster", texture = "x" }, true)
an:initialise(); LSAmbtMng.NotePanel = an
local p4 = posted[4] or {}
check("pop-ups: the ambition note, its name then unlocked", p4.balloon
    == "IGUI_LSAmbitions_Brushmaster: IGUI_LSAmbitions_Text_Ambition IGUI_LSAmbitions_Text_Unlocked", p4.balloon)
check("pop-ups: the ambition's picture is on its line", p4.pic and p4.pic.path == "media/ui/Ambitions/x.png", p4.pic and p4.pic.path)
check("pop-ups: the warning has no picture", p3.pic == nil)
check("pop-ups: a picture not found is none", LS.picture("missing.png") == nil and LS.picture(false) == nil)
an:destroy(false)
check("pop-ups: the mod putting it away frees its place", LSAmbtMng.NotePanel == nil)
-- the cap
for i = 1, 45 do LSNote:new(0, 0, 300, 50, { pl, "n" .. i, false, false, 5 }):initialise() end
local kept = #ZeD.Messages.sources["Lifestyle: Hobbies"].items
check("pop-ups: the mod's lines stop at the cap", kept == LS.LINES_MAX, kept)
-- not catching: the mod's own
KEEP = false
local n3 = LSNote:new(1500, 100, 300, 50, { pl, "own", false, false, 5 })
check("pop-ups: not catching, the mod's own note", not LS.isStand(n3) and made[#made] == n3)
local w2 = LSWarn:new(pl, 0, 0, "t", "x")
check("pop-ups: not catching, the mod's own warning", not LS.isStand(w2) and made[#made] == w2)
KEEP = true
ZeD.Messages = nil
check("pop-ups: without Messages, the mod's own", not LS.catching())

-- the mod's real note and its real scaling (client/ISUI beside the folder given), over stand-ins for the game's elements:
-- once with the game's letters as they are and once tall, as at 4K
local function realNotes(dir)
    local kept = { UIFont = UIFont, getCore = getCore, getTextManager = getTextManager, LSNote = LSNote, LSUIScale = LSUIScale, split = LSUtil.splitLiteral }
    local H
    local El = {}
    function El:derive(t) local o = { Type = t }; setmetatable(o, self); self.__index = self; return o end
    function El:new(x, y, w, h) local o = { x = x, y = y, width = w, height = h, kids = {} }; setmetatable(o, self); self.__index = self; return o end
    for _, k in ipairs({ "X", "Y", "Width", "Height" }) do
        local f = k:lower()
        El["get" .. k] = function(s) return s[f] end
        El["set" .. k] = function(s, v) s[f] = v end
    end
    function El:addChild(c) self.kids[#self.kids + 1] = c end
    function El:getChildren() return self.kids end
    for _, k in ipairs({ "initialise", "instantiate", "insertNewLineOfButtons", "setScrollHeight" }) do El[k] = function() end end
    for _, n in ipairs({ "ISUIElement", "ISPanel", "ISButton", "ISImage", "ISRichTextPanel", "ISScrollingListBox", "ISTextEntryBox", "ISComboBox", "ISLabel", "ISPanelJoypad" }) do
        _G[n] = El:derive(n)
        package.preload["ISUI/" .. n] = function() return true end
    end
    package.preload["ISUI/NoteMng"] = function() return true end
    package.preload["ISUI/LSUIScale"] = function() return true end
    -- (the game's own rule, as far as the note needs it: words go on to the next line where the width ends)
    function ISRichTextPanel:paginate()
        local wide, tm = self.width - self.marginLeft - self.marginRight, getTextManager()
        self.lines, self.widest = 0, 0
        for line in (self.text .. "<LINE>"):gmatch("(.-)<LINE>") do
            local cur = ""
            for word in line:gmatch("%S+") do
                local try = cur == "" and word or (cur .. " " .. word)
                if cur ~= "" and tm:MeasureStringX(self.defaultFont, try) > wide then self.lines = self.lines + 1; try = word end
                cur = try
                self.widest = math.max(self.widest, tm:MeasureStringX(self.defaultFont, cur))
            end
            self.lines = self.lines + 1
        end
        if self.autosetheight then self.height = self.marginTop + self.lines * H[self.defaultFont] + self.marginBottom end
    end
    UIFont = { Small = "Small", Medium = "Medium", Large = "Large", NewSmall = "NewSmall" }
    getCore = function() return { getScreenWidth = function() return 3840 end, getScreenHeight = function() return 2160 end } end
    getTextManager = function() return { getFontHeight = function(_, f) return H[f] end, MeasureStringX = function(_, f, t) return math.ceil(#t * H[f] * 0.45) end,
        MeasureStringY = function(_, f, t) local n = 1; for _ in t:gmatch("<LINE>") do n = n + 1 end; return n * H[f] end } end
    LSUtil.splitLiteral = function(t) local r = {}; for l in (t .. "<LINE>"):gmatch("(.-)<LINE>") do r[#r + 1] = l end; return r end
    watch._belt = false
    local args = { pl, "Your Music skill went up<LINE>" .. string.rep("word ", 30), false, "media/ui/x.png", 10, false, false, false }
    for _, way in ipairs({ { "letters as they are", false, { Small = 16, Medium = 23, Large = 26, NewSmall = 16, F5 = 20 } },
                           { "tall letters", true, { Small = 31, Medium = 45, Large = 52, NewSmall = 31, F5 = 30 } } }) do
        H = way[3]
        LSUIScale, LSNote = nil, nil      -- (the mod keeps each font's zoom once worked out: both files anew)
        dofile(dir .. "LSUIScale.lua")
        dofile(dir .. "LSNote.lua")
        local at = "the mod's real note, " .. way[1] .. ": "
        check(at .. "its scaling is " .. (way[2] and "on" or "off"), LSUIScale.active() == way[2])
        local o = LSNote:new(1000, 110, 300, 50, args)
        LS.fitNote(o, 1000, 110, 300, 50, args)
        o:initialise()
        local hd = o.Header
        local z = hd.lsZ or 1
        local want, got = way[2] and 16 * o.lsS or H.F5, H[hd.defaultFont] * z
        check(at .. "its letters are drawn at the size meant", math.abs(got - want) <= 1, got .. " px, wanted " .. want)
        check(at .. "every line is as wide as its box or less", hd.widest * z <= hd.width + 1, hd.widest * z .. " in " .. hd.width)
        check(at .. "the words end inside the note", hd.y + hd.height <= o.height + 3, hd.y + hd.height .. " in " .. o.height)
        check(at .. "it starts under the corner watch", o.y >= 160, o.y)
    end
    watch._belt = true
    UIFont, getCore, getTextManager, LSNote, LSUIScale, LSUtil.splitLiteral = kept.UIFont, kept.getCore, kept.getTextManager, kept.LSNote, kept.LSUIScale, kept.split
end
if MOD_TA then
    local dir = MOD_TA .. "/../../client/ISUI/"
    local f = io.open(dir .. "LSUIScale.lua", "rb")
    check("the mod's note and its scaling are there", f ~= nil, dir)
    if f then f:close(); realNotes(dir) end
end

-- every action the mod itself derives (its TimedActions folder, when given) that shows a bar has words
local UNRELEASED = { ["LS_TA.readMusicSheet"] = true, LSS3Action = true, LSS3Social = true }   -- (features the mod has switched off or not released)
if MOD_TA then
    local p = io.popen('dir /b "' .. MOD_TA:gsub("/", "\\") .. '\\*.lua" 2>nul') or io.popen('ls "' .. MOD_TA .. '"')
    local n = 0
    for name in p:lines() do
        local s = read(MOD_TA .. "/" .. name)
        local t = s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_%.]+)")
        t = select(2, s:match("([%w_]+)%s*=%s*ISBaseTimedAction:derive%(%s*[\"']([%w_%.]+)")) or t
        local nobar = s:find("useProgressBar%s*=%s*false") ~= nil
        if t and not nobar then
            n = n + 1
            local has = LS.SAME_AS[t] or LS.WORDS[t] or t == "LSCanvasAction" or UNRELEASED[t]
            check(t .. " (the mod's, with a bar) has words", has)
        end
    end
    p:close()
    check("the mod's actions were found", n > 20, n)
end

print("lifestyle_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
