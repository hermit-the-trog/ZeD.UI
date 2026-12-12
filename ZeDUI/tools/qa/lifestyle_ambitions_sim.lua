-- ZeDUI/tools/qa/lifestyle_ambitions_sim.lua  (Dec 3 2026, Build; punch list 284 piece 3, Lifestyle: Hobbies)
-- The mod's Ambitions window as a page of ZeD's Journal. With no game running, the real
-- ModSupport/LifestyleHobbies_Ambitions.lua runs on a stub player whose modData.Ambitions is shaped as the mod's,
-- the sandbox's LSAmbt limits, and a stub drawing panel. It checks:
--   without the mod on the file does nothing; the order is the mod's (completed and active, completed, active, the
--   rest, passive, hidden), disabled ones left out; the button is the mod's icon (Activate with a slot open, shut
--   when the slots are full or it cools down, Deactivate when active, nothing for passive or hidden, a completed one
--   taken up again); a change is the mod's onConfirm (isActive flips, the cooldown with the half hour, an exclusive
--   one resets the others, multiplayer sends the data); the goals read as the mod writes them; the page registers
--   after ZeD's own with the wheel slice's word, only with ambitions on; the slice opens ZeD's page, the mod's
--   window where ZeD's is not in use; the page draws its sections, a hidden one as "Hidden Ambition", a pressed row
--   open with its words and goals, the band's count and verb, the question before a change (it alone holds the pad)
--   and the search.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/lifestyle_ambitions_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]lifestyle_ambitions_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end

local EN = {
    IGUI_LSAmbitions_Text_Hidden = "Hidden Ambition", IGUI_LSAmbitions_Text_Completed = "Completed",
    IGUI_LSAmbitions_Type_Active = "Active", IGUI_LSAmbitions_Type_Passive = "Passive",
    IGUI_LSAmbitions_Text_Type = "Type: ", IGUI_LSAmbitions_Text_Cat = "Group: ",
    IGUI_LSAmbitions_Text_Req = "Must have: ", IGUI_LSAmbitions_Text_ReqNot = "Can't have: ",
    IGUI_LSAmbitions_Text_RewardActive = "Active Effects", IGUI_LSAmbitions_Text_RewardPassive = "Passive Effects",
    IGUI_LSAmbitions_Text_InProgress = "in progress", IGUI_LSAmbitions_Text_Total = "total",
    IGUI_LSAmbitions_GoalMiddle = "out of", IGUI_LSAmbitions_Confirm_Activate = "Activate this ambition?",
    IGUI_LSAmbitions_Confirm_Deactivate = "Deactivate this ambition?",
    IGUI_LSAmbitions_Confirm_Warning = "Cannot change this decision for", IGUI_Gametime_hours = "hours",
    IGUI_LSAmbitions_Cat_Combat = "Combat", IGUI_LSAmbitions_Cat_Survival = "Survival", IGUI_LSAmbitions_Cat_Athletic = "Athletic",
    IGUI_LSAmbitions_RadialOption = "Ambitions", Tooltip_LSABTM_Hidden = "Continue playing to unlock.",
    IGUI_LSAmbitions_LSLumberjack = "Axes to Grind", IGUI_LSAmbitions_LSLumberjack_desc = "You've got beef with the forest.",
    IGUI_LSAmbitions_LSLumberjack_unit1 = "trees felled", IGUI_LSAmbitions_LSLumberjack_footer = "Must use tree chopping action",
    IGUI_LSAmbitions_LSLumberjack_give = "Faster chopping.", IGUI_LSAmbitions_LSLumberjack_givePassive = "Less fatigue.",
    IGUI_LSAmbitions_LSLumberjack_req = "Axe (4)",
    IGUI_LSAmbitions_LSTerminator = "Terminator", IGUI_LSAmbitions_LSExplorer = "Explorer", IGUI_LSAmbitions_LSLucky = "Lucky",
    IGUI_LSAmbitions_LSWanderer = "Wanderer", IGUI_LSAmbitions_LSSecret = "Secret", IGUI_LSAmbitions_LSSecret_tip = "Chop Chop.",
    IGUI_LSAmbitions_LSGone = "Gone", IGUI_LSAmbitions_LSCommando = "Commando",
    IGUI_LSAmbitions_LSCommando_goal1 = "Survive a night in the woods",
}
getText = function(k) return EN[k] or k end
local TRS = {
    UI_ZeD_Ambt_Activate = "Activate", UI_ZeD_Ambt_Deactivate = "Deactivate", UI_ZeD_Ambt_Full = "FULL",
    UI_ZeD_Ambt_NoMatch = "No ambition matches.", UI_ZeD_Ambt_HelpActivate = "HA", UI_ZeD_Ambt_HelpDeactivate = "HD",
}
ZeD = { tr = function(k, a) if k == "UI_ZeD_Ambt_Wait" then return "WAIT " .. tostring(a) end return TRS[k] or k end }
local defaults = {}
ZeD.trDefaults = function(t) for k, v in pairs(t) do defaults[k] = v end end

local supp = ROOT .. "42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Ambitions.lua"
local MODS = {}
getActivatedMods = function()
    return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end }
end
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
check("with the mod off the file does nothing", not ZeD.ModSupport)

-- the game's pieces the file reaches
local HANDLERS = { OnGameBoot = {}, OnGameStart = {} }
Events = {}
for name, list in pairs(HANDLERS) do Events[name] = { Add = function(fn) list[#list + 1] = fn end } end
local HM = "10:15"
getHourMinute = function() return HM end
local CLIENT = false
isClient = function() return CLIENT end
local SENT = {}
sendClientCommand = function(p, mod, cmd, args) SENT[#SENT + 1] = { mod = mod, cmd = cmd, args = args } end
local NOW = 5000
getTimestampMs = function() return NOW end
getTexture = function(path) return { path = path } end
local RESET = {}
local origMenu = 0
LSAmbtMng = {
    resetAmbt = function(p, name, forced) RESET[#RESET + 1] = name; local d = p:getModData().Ambitions[name]; d.isActive = false end,
    AmbitionsMenu = function() origMenu = origMenu + 1 end,
}
SandboxVars = { LSAmbt = { Toggle = true, MaxInProgress = 1, MaxTotal = 3, Cooldown = 36 } }

local function fresh()
    return {
        LSLumberjack = { name = "LSLumberjack", cat = "Survival", texture = "LSLumberjack", goal1 = 10, goal1progress = 3, reqHas = true },
        LSTerminator = { name = "LSTerminator", cat = "Combat", texture = "LSTerminator", goal1 = 5000, completed = true },
        LSExplorer = { name = "LSExplorer", cat = "Survival", texture = "LSExplorer", goal1 = 3 },
        LSLucky = { name = "LSLucky", cat = "Athletic", texture = "LSLucky", isPassive = true },
        LSWanderer = { name = "LSWanderer", cat = "Athletic", texture = "LSWanderer", isPassive = true, completed = true },
        LSSecret = { name = "LSSecret", cat = "Combat", texture = "LSSecret", isHidden = true },
        LSGone = { name = "LSGone", cat = "Combat", texture = "LSGone", disable = true },
        LSCommando = { name = "LSCommando", cat = "Combat", texture = "LSCommando", goal1 = "x", goal1progress = true,
            exclusive = { "LSExplorer", "LSSecret" } },
    }
end
local MD = { Ambitions = fresh() }
local P = { getModData = function() return MD end, getPlayerNum = function() return 0 end }
getPlayer = function() return P end
getSpecificPlayer = function() return P end

MODS = { "\\LifestyleHobbies" }
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(supp)
local A = ZeD.ModSupport and ZeD.ModSupport.LifestyleAmbitions
check("with the mod on the file loads", A ~= nil)
if not A then print("lifestyle_ambitions_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
check("ZeD's own words have English", defaults.UI_ZeD_Ambt_Activate == "Activate" and defaults.UI_ZeD_Ambt_Wait ~= nil)

-- ZeD's own words are in its English file too
do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb")); local en = f:read("*a"); f:close()
    for k, v in pairs(defaults) do
        local esc = v:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        check("UI.json has " .. k .. " as the code's English", en:find('"' .. k .. '": "' .. esc .. '"') ~= nil)
    end
end

-- ---------------------------------------------------------------------------
-- the order and the counts
-- ---------------------------------------------------------------------------
local function names(list) local o = {} for _, v in ipairs(list) do o[#o + 1] = v.name end return table.concat(o, ",") end
check("the mod's order, disabled left out", names(A.sorted(P)) == "LSTerminator,LSWanderer,LSCommando,LSExplorer,LSLumberjack,LSLucky,LSSecret",
    names(A.sorted(P)))
local act, inProg = A.counts(P)
check("nothing active", act == 0 and inProg == 0)
check("the count line", A.countText(P) == "0/1 in progress | 0/3 total", A.countText(P))

-- ---------------------------------------------------------------------------
-- the button, as the mod's icon
-- ---------------------------------------------------------------------------
local all = MD.Ambitions
local vb = A.verb(P, all.LSLumberjack)
check("an inactive one with a slot open: Activate", vb and vb.on == true and vb.internal == "Inactive" and vb.why == nil)
check("hidden: nothing to press", A.verb(P, all.LSSecret) == nil)
check("passive, not completed: nothing to press", A.verb(P, all.LSLucky) == nil)
vb = A.verb(P, all.LSWanderer)
check("passive and completed: Activate (taken up again)", vb and vb.on and vb.internal == "Completed")
vb = A.verb(P, all.LSTerminator)
check("completed: Activate", vb and vb.on and vb.internal == "Completed" and vb.why == nil)

check("Activate applies", A.apply(P, "LSLumberjack", "Inactive"))
check("it is active", all.LSLumberjack.isActive == true)
check("its cooldown, the sandbox's hours (10:15)", all.LSLumberjack.cd == 36, all.LSLumberjack.cd)
check("no send in single player", #SENT == 0)
vb = A.verb(P, all.LSLumberjack)
check("active and cooling down: Deactivate, shut (wait)", vb and vb.on == false and vb.internal == "Active" and vb.why == "wait")
vb = A.verb(P, all.LSExplorer)
check("one in progress of one: another is full", vb and vb.on and vb.why == "full")
vb = A.verb(P, all.LSTerminator)
check("a completed one still has room (total 1 of 3)", vb and vb.why == nil)
all.LSLumberjack.cd = 0
vb = A.verb(P, all.LSLumberjack)
check("cooled down: Deactivate", vb and vb.on == false and vb.why == nil)
check("the count line after one", A.countText(P) == "1/1 in progress | 1/3 total", A.countText(P))

HM = "10:45"
CLIENT = true
A.apply(P, "LSTerminator", "Completed")
check("past the half hour: one hour more", all.LSTerminator.cd == 37, all.LSTerminator.cd)
check("multiplayer sends the player's data", #SENT == 1 and SENT[1].mod == "LS" and SENT[1].cmd == "SavePlayerData" and SENT[1].args[1] == MD)
CLIENT = false
A.apply(P, "LSWanderer", "Completed")
vb = A.verb(P, all.LSCommando)
check("three taken up of three: full", vb and vb.why == "full")
A.apply(P, "LSWanderer", "Active")
check("Deactivate applies", all.LSWanderer.isActive == false)
all.LSExplorer.isActive = true
A.apply(P, "LSLumberjack", "Active")
A.apply(P, "LSCommando", "Inactive")
check("an exclusive one resets the ones it rules out, not a hidden one", #RESET == 1 and RESET[1] == "LSExplorer", table.concat(RESET, ","))
check("unknown name: nothing", A.apply(P, "LSNope", "Inactive") == false)

-- the goals as the mod writes them
local g = A.goals(all.LSLumberjack)
check("a number goal", #g == 1 and g[1].text == "3 out of 10 trees felled" and g[1].met == false, g[1] and g[1].text)
g = A.goals(all.LSCommando)
check("a words goal, met", #g == 1 and g[1].text == "Survive a night in the woods" and g[1].met == true)
g = A.goals(all.LSExplorer)
check("a number goal with no unit", #g == 1 and g[1].text == "0 out of 3", g[1] and g[1].text)

-- ---------------------------------------------------------------------------
-- registered with the Journal, and the wheel's slice
-- ---------------------------------------------------------------------------
local PAGES = {}
local OPENED = {}
local WIN_OK = true
ZeD.JournalTab = {
    addPage = function(id, def) PAGES[id] = def; return true end,
    openPage = function(pn, id) OPENED[#OPENED + 1] = id; return true end,
}
ZeD_CharacterWindow = { openTab = function(pn, tab) OPENED[#OPENED + 1] = tab; return WIN_OK end,
    cardOpen = function() return false end, drawerPanel = function() return { addChild = function() end } end }
ZeD.windowsFor = function(pn) return pn == 0 end
for _, fn in ipairs(HANDLERS.OnGameBoot) do fn() end
local def = PAGES[A.PAGE_ID]
check("the page registers", def ~= nil)
check("its tab is the wheel slice's word", def and def.key == "IGUI_LSAmbitions_RadialOption")
check("after ZeD's own (order 20, past Loadouts' 10)", def and def.order == 20)
check("shown with ambitions on", def and def.visible() == true)
SandboxVars.LSAmbt.Toggle = false
check("not shown with ambitions off", def and def.visible() == false)
check("ambitions off: the slice stays the mod's", A.open(0) == false)
SandboxVars.LSAmbt.Toggle = true

for _, fn in ipairs(HANDLERS.OnGameStart) do fn() end
LSAmbtMng.AmbitionsMenu()
check("the slice opens the Journal on the page", OPENED[1] == "journal" and OPENED[2] == A.PAGE_ID and origMenu == 0, table.concat(OPENED, ","))
WIN_OK = false
LSAmbtMng.AmbitionsMenu()
check("ZeD's window not taking it: the mod's own window", origMenu == 1)
WIN_OK = true
A.wrapOpener()
LSAmbtMng.AmbitionsMenu()
check("wrapped once", origMenu == 1)
P.getPlayerNum = function() return 2 end
LSAmbtMng.AmbitionsMenu()
check("a split-screen player on the game's windows: the mod's", origMenu == 2)
P.getPlayerNum = function() return 0 end

-- ---------------------------------------------------------------------------
-- the page drawn (stub panel and ZeD pieces)
-- ---------------------------------------------------------------------------
local TEXT = {}
local BANDS = {}
local PANEL = {
    getMouseX = function() return -100 end, getMouseY = function() return -100 end,
    drawRect = function() end, drawTextureScaledAspect = function() end,
    setStencilRect = function() end, clearStencilRect = function() end,
    drawText = function(self, s) TEXT[#TEXT + 1] = s end,
}
local function c() return { r = 1, g = 1, b = 1, a = 1 } end
ZeD.T = { px = function(n) return n end, fontF1 = "f1", fontF2 = "f2", text = c(), textDim = c(), textOnFocus = c(), accent = c(),
    positive = c(), warning = c(), hover = c(), selectionA = 0.3, hair = 1, buttonH = 20, sp = { scrollbarW = 8, sm = 4 } }
ZeD.TM = { getFontHeight = function() return 12 end, MeasureStringX = function(_, f, s) return #tostring(s) * 6 end }
ZeD.Atoms = {
    mouseIn = function() return false end, drawStatusDot = function() end, drawStatusHollow = function() end,
    tagW = function(s) return #s * 6 + 10 end, drawTag = function(_, x, y, s) TEXT[#TEXT + 1] = "TAG:" .. s end,
    truncateText = function(s) return s end, drawDividerH = function() end,
    wrapText = function(s) return { s } end,
}
ZeD.Molecules = {
    bandH = function() return 30 end,
    drawCategoryRow = function(_, x, y, w, label, n) TEXT[#TEXT + 1] = "SEC:" .. label .. "(" .. n .. ")" end,
    drawEmptyLine = function(_, x, y, w, s) TEXT[#TEXT + 1] = s; return 12 end,
    drawBand = function(_, x, y, w, spec)
        local b = { status = spec.status and spec.status.text, buttons = {} }
        local out = { buttons = {} }
        for i, bt in ipairs(spec.buttons or {}) do
            b.buttons[i] = { label = bt.label, disabled = bt.disabled, help = bt.help }
            out.buttons[i] = { x = 400, y = y + 5, w = 60, h = 20, id = bt.id }
        end
        BANDS[#BANDS + 1] = b
        return 30, out
    end,
    drawQuestionBand = function(_, x, y, w, q, verb)
        BANDS[#BANDS + 1] = { question = q, verb = verb }
        return 30, { x = 300, y = y + 5, w = 50, h = 20 }, { x = 400, y = y + 5, w = 60, h = 20 }
    end,
}
ZeD_ScrollbarState = { new = function() return { scrollPos = 0, setBarSize = function() end, setScrollPos = function(self, p) self.scrollPos = p end, draw = function() end } end }

MD.Ambitions = fresh()
all = MD.Ambitions
HM = "10:15"
local WIN = { playerNum = 0 }
local function frame()
    TEXT, BANDS = {}, {}
    def.render(PANEL, WIN, 0, 0, 480, 4000)
end
local function has(s) for _, t in ipairs(TEXT) do if t == s then return true end end return false end
local function hasPart(s) for _, t in ipairs(TEXT) do if tostring(t):find(s, 1, true) then return true end end return false end
local function zoneOf(id) for _, z in ipairs(WIN._lsaZones or {}) do if z.id == id then return z end end return nil end

frame()
check("the Active section first, empty", TEXT[1] == "SEC:Active(0)", TEXT[1])
check("the groups with their counts", has("SEC:Combat(3)") and has("SEC:Survival(2)") and has("SEC:Athletic(2)"))
check("a row's name", has("Axes to Grind") and has("Terminator"))
check("a hidden one reads Hidden Ambition, its name kept back", has("Hidden Ambition") and not has("Secret"))
check("a disabled one is not drawn", not has("Gone"))
check("the states at the right", has("TAG:Completed") and has("TAG:Passive"))
check("the band's count", BANDS[#BANDS].status == "0/1 in progress | 0/3 total", BANDS[#BANDS].status)
check("nothing open: no button in the band", #BANDS[#BANDS].buttons == 0)

zoneOf("row:LSSecret").fn()
check("a hidden one does not open", A.state(WIN).sel == nil)
zoneOf("row:LSLumberjack").fn()
frame()
check("pressed: it opens with its words", has("You've got beef with the forest."))
check("its type and group", has("Type: Active | Group: Survival"), TEXT[5])
check("its goal", has("3 out of 10 trees felled"))
check("its needs", has("Axe (4)") and has("Must have:"))
check("its effects", has("Faster chopping.") and has("Less fatigue."))
check("its footer", has("Must use tree chopping action"))
local band = BANDS[#BANDS]
check("the band's Activate, live", band.buttons[1] and band.buttons[1].label == "Activate" and not band.buttons[1].disabled and band.buttons[1].help == "HA")

zoneOf("verb").fn()
frame()
check("pressed: the question, in the mod's words", BANDS[#BANDS].question == "Activate this ambition?" and BANDS[#BANDS].verb == "Activate")
check("the hours over the band while it asks", has("Cannot change this decision for 36 hours"))
do   -- (QA, Dec 3 2026: at the open part's foot they were out of view) right under its type and group, above its words
    local iw, id = nil, nil
    for i, t in ipairs(TEXT) do
        if t == "Cannot change this decision for 36 hours" then iw = i end
        if t == "You've got beef with the forest." then id = i end
    end
    check("the hours at the top of its open part", iw and id and iw < id)
end
check("the question holds the page", def.modal(WIN) == true)
local f = def.focusables(WIN)
check("the pad: Cancel and the verb alone, Cancel first", #f == 2 and f[1].id == "lsa:ask:cancel" and f._focusIdx == 1)
check("nothing changed yet", not all.LSLumberjack.isActive)
check("a press elsewhere is held", def.onClick(WIN, 5, 5) == true and A.state(WIN).ask ~= nil)
check("the verb answers", def.onClick(WIN, 410, 4000 - 30 + 10) == true)
check("now active", all.LSLumberjack.isActive == true and all.LSLumberjack.cd == 36)
check("the question gone", A.state(WIN).ask == nil and def.modal(WIN) == false)
frame()
check("it moves to Active", has("SEC:Active(1)") and has("TAG:Active"))
band = BANDS[#BANDS]
check("now Deactivate, shut while it cools down, the wait on its help line",
    band.buttons[1] and band.buttons[1].label == "Deactivate" and band.buttons[1].disabled == true and band.buttons[1].help == "WAIT 36")
check("the wait in its open part", has("WAIT 36"))
-- (QA, Dec 3 2026) a shut button is still a pad stop, so the pad can land on it and read why; A does nothing
f = def.focusables(WIN)
local verbStop = nil
for _, e in ipairs(f) do if e.id == "lsa:verb" then verbStop = e end end
check("a shut verb is a pad stop", verbStop ~= nil)
if verbStop then verbStop.onActivate() end
check("A on a shut verb does nothing", A.state(WIN).ask == nil and all.LSLumberjack.isActive == true)
check("the band's count after", band.status == "1/1 in progress | 1/3 total")
check("a shut button has no press", zoneOf("verb") and zoneOf("verb").fn == nil)

zoneOf("row:LSExplorer").fn()
frame()
band = BANDS[#BANDS]
check("another, with no slot: shut, the reason on its help line", band.buttons[1] and band.buttons[1].disabled and band.buttons[1].help == "FULL")
zoneOf("row:LSExplorer").fn()
check("pressed again: it closes", A.state(WIN).sel == nil)

-- the cancel
all.LSLumberjack.cd = 0
zoneOf("row:LSLumberjack").fn()
frame()
zoneOf("verb").fn()
frame()
check("Deactivate's question", BANDS[#BANDS].question == "Deactivate this ambition?")
def.onClick(WIN, 310, 4000 - 30 + 10)
check("Cancel: nothing changed", all.LSLumberjack.isActive == true and A.state(WIN).ask == nil)

-- the search and folds
A.state(WIN).search = "term"
frame()
check("the search finds by name", has("Terminator") and not has("Axes to Grind") and has("SEC:Combat(1)"))
A.state(WIN).search = "zzz"
frame()
check("no match: the line", has("No ambition matches."))
A.state(WIN).search = ""
frame()
zoneOf("sec:Combat").fn()
frame()
check("a folded group hides its rows", has("SEC:Combat(3)") and not has("Terminator"))
local k1 = def.scrollKey(WIN)
zoneOf("sec:Combat").fn()
check("the pad's stops are built again when a fold changes", def.scrollKey(WIN) ~= k1)
frame()
f = def.focusables(WIN)
check("the pad's stops: sections, rows, the band's verb", #f > 8)

-- (QA, Dec 3 2026, 1280x800) a row opened low in a short view: the view moves to show its open part
do
    local s = A.state(WIN)
    s.sel, s.ask, s.search = nil, nil, ""
    s.fold = {}
    s.scroll:setScrollPos(0)
    local function short() TEXT, BANDS = {}, {}; def.render(PANEL, WIN, 0, 0, 480, 200) end
    short(); short()
    local z = zoneOf("row:LSLumberjack")
    check("the row is in the short view's list", z ~= nil)
    if z then z.fn() end
    short()   -- (drawn open; the reveal takes hold)
    check("opened low: the view moved down", s.scroll.scrollPos > 0, s.scroll.scrollPos)
    local pos = s.scroll.scrollPos
    short()
    check("and stays (no reveal again)", s.scroll.scrollPos == pos)
end

print("lifestyle_ambitions_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
