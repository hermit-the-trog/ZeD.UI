-- ZeDUI/tools/qa/tiyl_screens_sim.lua  (Dec 1 2026, Build): This Is Your Life's new-character pages in ZeD's parts,
-- with no game running. It loads the real ModSupport/ThisIsYourLife.lua (the wiring) and the four pages
-- (TIYL_Screen, TIYL_Board, TIYL_Jobs, TIYL_Traits, TIYL_Looks) over stubs of ZeD's main menu, the game and the mod,
-- and shows:
--   * the mod off: nothing loads (no ZeD.TIYL, no views, ZeD's own Spawn, Looks and showView untouched);
--   * the town list's Next on the mod's town opens the board; another town drops a pick;
--   * a postcard, a story and the Spawn Selector's note each go through the mod's own Flow function and the game's
--     Next (the respawn screen's own Next after a death); a missing town keeps the town list;
--   * which page shows is the mod's rule: the jobs and the trait form with Custom profession on, the ID record with
--     Custom appearance on, ZeD's Traits and Looks otherwise; the job is noted for the looks as the mod notes it;
--   * QA's bug (Dec 1): Back from the looks goes to ZeD's trait form (or ZeD's Traits), never the game's BACK the mod
--     hooks, and no page of the mod's (its trait form left alwaysOnTop) stays up as any view shows;
--   * the jobs' Back (to Sandbox, or to the board), a job taken (the mod's trait form put away at once), the form's
--     Continue (waits while points are overspent), a story or Quick Start letting the mod's own screens run;
--   * safe mode (no desk): every hook steps aside;
--   * the board's own rules: twelve cards round the map, eleven with one picked; the posters with a story first;
--     Back one step at a time; the trait form's free trait kept, a clashing trait refused.
-- What it can't show is the drawing, the map, the 3D figure and the pad's feel: the in-game list in the commit.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/tiyl_screens_sim.lua
-- It prints FAIL lines and a last line "tiyl_screens_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]tiyl_screens_sim%.lua$", "")
local SUP = ROOT .. "42/media/lua/client/ZeD/ModSupport/"

local say = print   -- (the sim's own lines; the support's log lines are kept quiet below unless SIM_VERBOSE is set)
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        say("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

-- ---------------------------------------------------------------------------
-- THE GAME
-- ---------------------------------------------------------------------------
local ACTIVE = {}
getActivatedMods = function() return jlist(ACTIVE) end
getText = function(k, a) return a and (k .. ":" .. tostring(a)) or k end
getTextOrNull = getText
require = function() return nil end
isClient = function() return false end
getTimestampMs = function() return 5000 end
getMouseX, getMouseY = function() return -1 end, function() return -1 end
isMouseButtonDown = function() return false end
ZombRand = function(n) return 0 end
print = function(s) if os.getenv("SIM_VERBOSE") then say(s) end end
local CORE = { getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end, setSelectedMap = noop }
getCore = function() return CORE end
setSpawnRegion = noop
Keyboard = { KEY_RETURN = 28, KEY_ESCAPE = 1 }
UIFont = { Handwritten = "hw" }

-- the UI classes, as far as the pages use them at load and in their actions
ISPanel = {}
ISPanel.__index = ISPanel
function ISPanel:derive(name) local c = {}; c.__index = c; c.Type = name; setmetatable(c, { __index = self }); return c end
function ISPanel:new(x, y, w, h)
    local o = { x = x, y = y, width = w, height = h, children = {} }
    setmetatable(o, self)
    self.__index = self
    return o
end
function ISPanel.createChildren() end
function ISPanel.update() end
function ISPanel:addChild(c) self.children[#self.children + 1] = c; c.parent = self end
function ISPanel:removeChild(c)
    for i, e in ipairs(self.children) do if e == c then table.remove(self.children, i); break end end
    c.parent = nil
end
function ISPanel:initialise() end
function ISPanel:instantiate() end
function ISPanel:getAbsoluteX() return 0 end
function ISPanel:getAbsoluteY() return 0 end
function ISPanel:setX(v) self.x = v end
function ISPanel:setY(v) self.y = v end
function ISPanel:setWidth(v) self.width = v end
function ISPanel:setHeight(v) self.height = v end
function ISPanel:setVisible(v) self.visible = v end
function ISPanel:isVisible() return self.visible end

-- ---------------------------------------------------------------------------
-- ZED'S MAIN MENU (what the wiring and the pages call)
-- ---------------------------------------------------------------------------
local LOG = {}
local function said(s) for _, l in ipairs(LOG) do if l == s then return true end end return false end
local MM
local function freshZeD()
    LOG = {}
    ZeD = { T = { px = function(n) return n end, titleBarH = 24, buttonH = 22, sp = { scrollbarW = 12 } },
            tr = function(k, a) return a and (k .. ":" .. tostring(a)) or k end, btnCase = function(s) return s end }
    MM = { views = {}, ctx = {}, root = {} }
    ZeD.MainMenu = MM
    MM.showView = function(v) MM.view = v; LOG[#LOG + 1] = "show " .. tostring(v) end
    MM.toVanilla = function() LOG[#LOG + 1] = "toVanilla" end
    MM.clickSound, MM.hoverSound = noop, noop
    MM.bandH = function() return 34 end
    MM.helpFor = function() return nil end
    MM.addView = function(view, field, make) MM.views[#MM.views + 1] = { view = view, field = field, make = make } end
    MM.hasView = function(view)
        for _, v in ipairs(MM.views) do if v.view == view then return MM.root ~= nil end end
        return false
    end
    MM.popRoom = function() return "monitor" end
    MM.wheel = function() return "base" end
    MM.activeWindow = function() return MM._active end
    MM.ui = {}
    ZeD_Window = { footerHeight = function() return 22 end }
    ZeD_MMWindow = {}
    -- ZeD's town list and Looks window, their own functions recorded
    ZeD_MMSpawn = {}
    ZeD_MMSpawn.__index = ZeD_MMSpawn
    ZeD_MMSpawn.next = function(self) LOG[#LOG + 1] = "spawn next" end
    ZeD_MMSpawn.randomPickable = function() return true end
    ZeD_MMSpawn.drawDesc = noop
    ZeD_MMSpawn.items = function(self) return self._items end
    ZeD_MMSpawn.nameProblem = function() return nil end
    ZeD_MMSpawn.syncToVanilla = noop
    ZeD_MMSpawnMap = ISPanel:derive("ZeD_MMSpawnMap")
    MapSpawnSelectImage = { new = function(self) return setmetatable({}, self) end }
    ZeD_MMLooks = ISPanel:derive("ZeD_MMLooks")
    ZeD_MMLooks.back = function() LOG[#LOG + 1] = "looks base back" end
    ZeD_MMLooks.syncNames = noop
    ZeD_MMLooks.new = function(self) return setmetatable({}, self) end
end

-- ---------------------------------------------------------------------------
-- THE MOD (TIYL), as far as the wiring reads it
-- ---------------------------------------------------------------------------
local REGION = { name = "This Is Your Life" }
local SELECTOR = { name = "Spawn Selector" }
local SET = {}
local function freshMod()
    SET = { prof = true, look = true, quick = false }
    TIYL = { REGION_NAME = "This Is Your Life", SPAWN_SELECTOR_REGION_NAME = "Spawn Selector",
             Origins = {}, PosterStories = { forFlyer = function(f) if f == "BakeSale.png" then return { id = "bakesale" } end; if f == "WizardsKeep.png" then return { id = "wizardskeep" } end; return nil end } }
    for i = 1, 12 do TIYL.Origins[i] = { id = "o" .. i, name = "Town " .. i } end
    TIYL.Settings = { customProfessionEnabled = function() return SET.prof end, customAppearanceEnabled = function() return SET.look end,
                      quickStartEnabled = function() return SET.quick end }
    TIYL.TraitSelect = {}
    TIYL.Flow = {
        completeOrigin = function(id) LOG[#LOG + 1] = "completeOrigin " .. id; TIYL.PendingOriginId = id; TIYL.PendingPosterStoryId = nil end,
        completePosterStory = function(id) LOG[#LOG + 1] = "completePosterStory " .. id; TIYL.PendingPosterStoryId = id; TIYL.PendingOriginId = nil end,
        completeSpawnSelector = function() LOG[#LOG + 1] = "completeSpawnSelector"; TIYL.PendingSpawnSelector = true end,
        abandon = function() LOG[#LOG + 1] = "abandon"; TIYL.PendingOriginId = nil; TIYL.PendingSpawnSelector = nil; TIYL.PendingPosterStoryId = nil; TIYL.ProfessionChosen = nil end,
        -- (the mod's confirmProfession notes the job, then puts up ITS trait form, alwaysOnTop)
        confirmProfession = function(def)
            LOG[#LOG + 1] = "confirmProfession " .. def.id
            TIYL.ProfessionChosen = def.id
            TIYL.TraitSelect.instance = { setVisible = function(s, v) s.shown = v end, removeFromUIManager = function(s) s.removed = true end }
        end,
        confirmTraits = function() LOG[#LOG + 1] = "confirmTraits" end,
    }
end
local function job(id) return { id = id, getType = function() return { getName = function() return id end } end, getLabel = function() return id end } end

-- the game's screens: the spawn list (with the mod's town and the Spawn Selector's), the occupation screen
local SPAWN
local function freshGame()
    SPAWN = { listbox = { selected = 1, items = { { item = { name = "Muldraugh", region = { name = "Muldraugh, KY" } } },
                                                   { item = { name = "TIYL", region = REGION } },
                                                   { item = { name = "Selector", region = SELECTOR } } } } }
    SPAWN.clickNext = function(self) LOG[#LOG + 1] = "respawn clickNext " .. tostring(self.listbox.selected) end
    MapSpawnSelect = { instance = SPAWN, clickNext = function(v) LOG[#LOG + 1] = "clickNext " .. tostring(v.listbox.selected) end }
    local p = { previousScreen = "SandboxOptionsScreen", profession = job("chef"), points = 0 }
    p.PointToSpend = function(self) return self.points end
    p.onOptionMouseDown = function(self, b) LOG[#LOG + 1] = "prof " .. b.internal end
    MainScreen = { instance = { charCreationProfession = p, charCreationMain = {} } }
end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local function load(name) dofile(SUP .. name) end
local function loadAll()
    load("ThisIsYourLife.lua"); load("TIYL_Screen.lua"); load("TIYL_Board.lua")
    load("TIYL_Jobs.lua"); load("TIYL_Traits.lua"); load("TIYL_Looks.lua")
end
local function views() local t = {}; for _, v in ipairs(MM.views) do t[v.view] = true end; return t end

-- ===========================================================================
say("-- the mod off: nothing loads")
freshZeD(); freshMod(); freshGame()
ACTIVE = { "ZeD_UI" }
local baseShow, baseNext, baseBack = MM.showView, ZeD_MMSpawn.next, ZeD_MMLooks.back
loadAll()
check("mod off: no ZeD.TIYL", ZeD.TIYL == nil)
check("mod off: no views", #MM.views == 0, #MM.views)
check("mod off: ZeD's own showView, Spawn Next and Looks Back untouched", MM.showView == baseShow and ZeD_MMSpawn.next == baseNext and ZeD_MMLooks.back == baseBack)

-- ===========================================================================
say("-- the mod on: the four pages, the town list")
freshZeD(); freshMod(); freshGame()
ACTIVE = { "\\ThisIsYourLife", "ZeD_UI" }   -- (an id with the game's leading backslash)
loadAll()
local Z = ZeD.TIYL
local V = views()
check("the four pages are views", V.tiyl and V.tiylJobs and V.tiylTraits and V.tiylLooks)
local town = setmetatable({ sel = 2, _items = { SPAWN.listbox.items[1].item, SPAWN.listbox.items[2].item } }, ZeD_MMSpawn)
ZeD_MMSpawn.next(town)
check("the mod's town: the board", MM.view == "tiyl", MM.view)
check("the mod's town: not ZeD's own Next", not said("spawn next"))
LOG = {}
TIYL.PendingOriginId = "o1"
town.sel = 1
ZeD_MMSpawn.next(town)
check("another town: the pick dropped, ZeD's Next", said("abandon") and said("spawn next") and TIYL.PendingOriginId == nil)

-- ===========================================================================
say("-- picks on the board go through the mod's Flow")
LOG = {}
SPAWN.listbox.selected = 1
check("a postcard picked", Z.pick("origin", "o3") == true)
check("its Flow: completeOrigin", said("completeOrigin o3") and TIYL.PendingOriginId == "o3")
check("the game's Next with the mod's town", said("toVanilla") and said("clickNext 2"), table.concat(LOG, ", "))
check("the mod's region chosen", SPAWN.selectedRegion == REGION)
LOG = {}
check("a story picked", Z.pick("story", "bakesale") == true and said("completePosterStory bakesale") and said("clickNext 2"))
LOG = {}
TIYL.PendingPosterStoryId = nil
check("the note picked", Z.pick("note") == true and said("completeSpawnSelector") and said("clickNext 3"), table.concat(LOG, ", "))
LOG = {}
MM.respawn = {}
Z.pick("origin", "o4")
check("after a death: the respawn screen's own Next", said("respawn clickNext 2") and not said("clickNext 2"))
MM.respawn = nil
LOG = {}
local items = SPAWN.listbox.items
SPAWN.listbox.items = { items[1] }
check("the mod's town missing: no pick, the town list", Z.pick("origin", "o5") == false and MM.view == "spawn" and not said("completeOrigin o5"))
SPAWN.listbox.items = items
LOG = {}
Z.leaveBoard()
check("the board's Back: pick dropped, the town list", said("abandon") and MM.view == "spawn")

-- ===========================================================================
say("-- which page shows: the mod's rule")
TIYL.Flow.abandon()
TIYL.PendingOriginId = "o1"
MM.showView("traits")
check("Custom profession on: the jobs", MM.view == "tiylJobs", MM.view)
TIYL.ProfessionChosen = "chef"
MM.showView("traits")
check("a job already taken: the trait form", MM.view == "tiylTraits", MM.view)
SET.prof = false
MM.showView("traits")
check("Custom profession off: ZeD's Traits", MM.view == "traits", MM.view)
SET.prof = true
TIYL.ProfessionChosen = nil
MM.showView("looks")
check("Custom appearance on: the ID record, the job noted as the mod notes it", MM.view == "tiylLooks" and TIYL.ProfessionChosen == "chef", tostring(MM.view) .. " " .. tostring(TIYL.ProfessionChosen))
SET.look = false
MM.showView("looks")
check("Custom appearance off: ZeD's Looks", MM.view == "looks", MM.view)
SET.look = true
TIYL.PendingOriginId = nil
MM.showView("traits")
check("no hometown picked: ZeD's own Traits", MM.view == "traits")
-- the sandbox screen's ticked box counts before the saved setting
MainScreen.instance.sandOptions = { controls = { ["ThisIsYourLife.EnableCustomProfession"] = { selected = { false } } } }
TIYL.PendingOriginId = "o1"
MM.showView("traits")
check("the Sandbox screen's box (off) wins over the saved setting", MM.view == "traits", MM.view)
MainScreen.instance.sandOptions = nil

-- ===========================================================================
say("-- QA's bug: Back from the looks, and no mod page left over the desk")
TIYL.PendingOriginId = "o1"
TIYL.ProfessionChosen = "chef"
local left = { setVisible = function(s, v) s.shown = v end, removeFromUIManager = function(s) s.removed = true end }
TIYL.TraitSelect.instance = left
LOG = {}
ZeD_MMLooks.back(setmetatable({}, ZeD_MMLooks))
check("Back from the looks: ZeD's trait form", MM.view == "tiylTraits", MM.view)
check("Back from the looks: never the game's BACK (the mod hooks it)", not said("looks base back"))
check("the mod's own trait form put away", TIYL.TraitSelect.instance == nil and left.removed == true and left.shown == false)
SET.prof = false
ZeD_MMLooks.back(setmetatable({}, ZeD_MMLooks))
check("Custom profession off: ZeD's Traits, the job forgotten as the mod does", MM.view == "traits" and TIYL.ProfessionChosen == nil, MM.view)
SET.prof = true
TIYL.Flow.abandon()
LOG = {}
ZeD_MMLooks.back(setmetatable({}, ZeD_MMLooks))
check("no hometown: ZeD's own Looks Back", said("looks base back"))

-- ===========================================================================
say("-- the jobs and the form")
TIYL.PendingOriginId = "o1"
LOG = {}
Z.confirmJob(job("doctor"))
check("a job taken: the mod's confirmProfession", said("confirmProfession doctor") and TIYL.ProfessionChosen == "doctor")
check("a job taken: the mod's trait form put straight away, ZeD's up", TIYL.TraitSelect.instance == nil and MM.view == "tiylTraits")
LOG = {}
Z.jobsBack()
check("the jobs' Back after Sandbox: the game's BACK (to ZeD's Sandbox)", said("toVanilla") and said("prof BACK") and TIYL.ProfessionChosen == nil and TIYL.PendingOriginId == "o1")
MainScreen.instance.charCreationProfession.previousScreen = "MapSpawnSelect"
LOG = {}
Z.jobsBack()
check("the jobs' Back with no Sandbox: the board, the pick dropped", MM.view == "tiyl" and TIYL.PendingOriginId == nil and not said("prof BACK"))
LOG = {}
MainScreen.instance.charCreationProfession.points = -2
Z.traitsContinue()
check("points overspent: the form waits", not said("confirmTraits"))
MainScreen.instance.charCreationProfession.points = 1
Z.traitsContinue()
check("points left: the mod's confirmTraits (the game's NEXT)", said("toVanilla") and said("confirmTraits"))
Z.traitsBack()
check("the form's Back: the jobs", MM.view == "tiylJobs")

-- ===========================================================================
say("-- the mod's own screens that run unseen")
local m = MainScreen.instance
TIYL.PendingPosterStoryId = "bakesale"
check("a story: the mod's occupation and looks run", MM.redirectPass(m.charCreationProfession) == true and MM.redirectPass(m.charCreationMain) == true)
TIYL.PendingPosterStoryId = nil
TIYL.PendingOriginId = "o2"
SET.quick = true
check("Quick Start: the mod's own run", MM.redirectPass(m.charCreationProfession) == true)
SET.quick = false
LOG = {}
check("a hometown: ZeD's page, the pick handed over again", MM.redirectPass(m.charCreationProfession) == false and said("completeOrigin o2"))
check("another screen: ZeD's", MM.redirectPass({}) == false)

-- ===========================================================================
say("-- a full-screen page's pop-ups and wheel")
MM._active = { tiylFull = true, wheel = function() return "page" end }
local top, bot, l, r = MM.popRoom()
check("a pop-up's room: the whole screen", top == 8 and bot == 1072 and l == 8 and r == 1912, tostring(top) .. " " .. tostring(r))
check("the wheel: the page's", MM.wheel(1) == "page")
MM._active = {}
check("another window: the monitor's room and ZeD's wheel", MM.popRoom() == "monitor" and MM.wheel(1) == "base")

-- ===========================================================================
say("-- safe mode: no desk, every hook steps aside")
MM.root = nil
TIYL.PendingOriginId = "o1"
left = { setVisible = noop, removeFromUIManager = noop }
TIYL.TraitSelect.instance = left
MM.showView("traits")
check("safe mode: no remap", MM.view == "traits")
check("safe mode: the mod's page left to the mod", TIYL.TraitSelect.instance == left)
LOG = {}
ZeD_MMLooks.back(setmetatable({}, ZeD_MMLooks))
check("safe mode: ZeD's Looks Back is the plain one", said("looks base back"))
MM.root = {}
TIYL.TraitSelect.instance = nil

-- ===========================================================================
say("-- the board's own rules")
local B = ZeD_TIYLBoard:new()
B.width, B.height = 1920, 1080
check("twelve cards round the map", #B:cardLayout() == 12, #B:cardLayout())
B.sel = TIYL.Origins[3]
local cards = B:cardLayout()
local has = false
for _, c in ipairs(cards) do if c.origin == B.sel then has = true end end
check("one picked: eleven cards, not the picked one", #cards == 11 and not has, #cards)
check("the picked card's back on the left", B:reverseLayout().x < B:mapLayout().x)
local pl = B:posterList()
check("the posters with a story first, by the story", pl[1].story and pl[1].story.id == "bakesale" and pl[2].story.id == "wizardskeep" and pl[3].story == nil)
-- Back: one step at a time
B.posters = true
B:back()
check("Back in the carousel: the board", B.posters == false and B.sel ~= nil)
B:back()
check("Back with a card picked: the card put back", B.sel == nil)
LOG = {}
B:back()
check("Back on the board: the town list", MM.view == "spawn" and said("abandon"))

-- ===========================================================================
say("-- the trait form's rules")
local function trait(id, cost, free) return { id = id, getCost = function() return cost end, isFree = function() return free end,
    getLabel = function() return id end, isMutuallyExclusive = function(_, o) return (id == "Fast" and o.id == "Slow") or (id == "Slow" and o.id == "Fast") end } end
local FREE, SLOW, FAST = trait("Cook", 0, true), trait("Slow", -2, false), trait("Fast", 2, false)
local p = MainScreen.instance.charCreationProfession
p.listboxTraitSelected = { items = { { item = FREE }, { item = SLOW } } }
p.isTraitEnabled = function() return true end
p.addTrait = function(self, t) LOG[#LOG + 1] = "add " .. t.id end
p.removeTrait = function(self, i) LOG[#LOG + 1] = "remove " .. i end
p.checkXPBoost = noop
local TF = ZeD_TIYLTraits:new()
LOG = {}
TF:toggle(FREE)
check("the job's free trait stays", not said("remove 1"))
TF:toggle(FAST)
check("a trait that clashes with a taken one is refused", not said("add Fast"))
TF:toggle(SLOW)
check("a taken trait given back", said("remove 2"))
p.listboxTraitSelected = { items = { { item = FREE } } }
TF:toggle(FAST)
check("a free-to-take trait taken", said("add Fast"))

-- ===========================================================================
say("-- the controller's first mark (QA's F7, Dec 24 2026)")
do
    local pad = true
    MM.gamepad = function() return pad end
    MM.ui.landHand = function(w) w.focusId = "first" end      -- (the menu's own, ZeD_MainMenuSaves: menu_pad_fields_sim runs the real one)
    for _, c in ipairs({ { "the board", ZeD_TIYLBoard }, { "the jobs", ZeD_TIYLJobs }, { "the trait form", ZeD_TIYLTraits } }) do
        local w = c[2]:new()
        w._specs = {}
        w.focusId = nil
        w:endFrame()
        check(c[1] .. ": the hand on nothing gets a place", w.focusId == "first", w.focusId)
        w.focusId = "mine"
        w:endFrame()
        check(c[1] .. ": a hand of its own stays", w.focusId == "mine", w.focusId)
        pad, w.focusId = false, nil
        w:endFrame()
        check(c[1] .. ": nothing with the mouse alone", w.focusId == nil, w.focusId)
        pad = true
    end
end

say("tiyl_screens_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
