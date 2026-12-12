-- ZeDUI/tools/qa/tiyl_windows_sim.lua  (Dec 1 2026): This Is Your Life's two in-game windows in ZeD's style, with no game
-- running. ModSupport/TIYL_Survey.lua (the Riverside Survey as a ZeD form card) and ModSupport/TIYL_Milestone.lua (the
-- milestone note as ZeD's notice) run against stubs: the mod's list, a fake character on a fake square, the mod's classes
-- (TIYL.RiversideSurvey with its open and capture written as the mod's are, TIYL.MilestoneNotice and the mod's
-- updateNotice), ZeD's form card, Messages and safe mode.
--   the survey: ZeD's card while ZeD's look holds (the mod's window never made), the mod's own window in safe mode and
--   with the Windows screen given back, open as a toggle, the rows (the radios, the fields, the square, the status),
--   Capture point through the mod's own method (its line written with the card's words, its status words back), Close
--   last-but-one and Capture point at the right, Escape, and safe mode's way in and out;
--   the milestone: ZeD's notice (head, the name and progress, the mod's time, forced, a line kept) and never the mod's
--   panel, the mod's queue moving on after the mod's time, the mod's own note in safe mode, and safe mode's way in and out;
--   without the mod nothing loads.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/tiyl_windows_sim.lua
-- It prints FAIL lines and a last line "tiyl_windows_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]tiyl_windows_sim%.lua$", "")
local SURVEY = ROOT .. "42/media/lua/client/ZeD/ModSupport/TIYL_Survey.lua"
local MILESTONE = ROOT .. "42/media/lua/client/ZeD/ModSupport/TIYL_Milestone.lua"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

-- ---------------------------------------------------------------------------
-- the words: the mod's own English for the keys these files read
-- ---------------------------------------------------------------------------
local MOD = {
    UI_TIYL_Survey_Category = "Category", UI_TIYL_Survey_Subtype = "Subtype",
    UI_TIYL_Survey_SubtypeTooltip = "Examples: owned, rented, mechanic, nurse, roadside",
    UI_TIYL_Survey_StableId = "Stable ID", UI_TIYL_Survey_StableIdTooltip = "Unique developer ID, for example riverside_mechanic_01",
    UI_TIYL_Survey_Notes = "Notes", UI_TIYL_Survey_Capture = "CAPTURE POINT", UI_TIYL_Survey_Close = "CLOSE",
    UI_TIYL_Survey_StandOnSquare = "Stand on the exact square to classify.",
    UI_TIYL_Survey_NoSquare = "No player square is available.",
    UI_TIYL_Survey_EnterId = "Enter a stable ID before capturing.", UI_TIYL_Survey_Saved = "Saved %1 at %2, %3, %4",
    UI_TIYL_Survey_Square = "Square %1, %2, %3 | %4", UI_TIYL_Survey_Outside = "outside", UI_TIYL_Survey_Inside = "inside",
    UI_TIYL_Survey_RoomZone = "Room: %1 | Zone: %2 / %3", UI_TIYL_Survey_Title = "This Is Your Life - Riverside Survey",
    UI_TIYL_Milestone_Reached = "MILESTONE REACHED", UI_TIYL_Milestone_ProgressDays = "%1 / %2 days",
    T_d7 = "One Week", T_k10 = "Ten Down",
}
function getText(k, ...)
    local s = MOD[k] or k
    local args = { ... }
    for i = 1, #args do s = string.gsub(s, "%%" .. i, (string.gsub(tostring(args[i]), "%%", "%%%%"))) end
    return s
end

-- ---------------------------------------------------------------------------
-- the game
-- ---------------------------------------------------------------------------
local MODS = { "\\ThisIsYourLife", "ZeD-UI" }
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local NOW = 1000
function getTimestampMs() return NOW end
local TICKS = {}
Events = { OnGameStart = { Add = function() end }, OnTick = { Add = function(fn) TICKS[#TICKS + 1] = fn end } }
local function tick() for _, fn in ipairs(TICKS) do fn() end end

local SQUARE = {
    getX = function() return 6100 end, getY = function() return 5300 end, getZ = function() return 0 end,
    isOutside = function() return false end,
    getRoom = function() return { getRoomDef = function() return { getName = function() return "kitchen" end } end } end,
    getZone = function() return { getName = function() return "" end, getType = function() return "TownZone" end } end,
    getBuilding = function() return nil end, getRoomIDString = function() return "r1" end,
}
local PLAYER = { getCurrentSquare = function() return SQUARE end }
function getSpecificPlayer() return PLAYER end

local WRITTEN = {}
function getFileWriter(name, _a, _b)
    return { writeln = function(_, s) WRITTEN[#WRITTEN + 1] = { file = name, line = s } end, close = function() end }
end
local PRINTED = {}
local realPrint = print
print = function(s) if type(s) == "string" and s:find("^%[This Is Your Life%]") then PRINTED[#PRINTED + 1] = s else realPrint(s) end end

-- ---------------------------------------------------------------------------
-- ZeD: safe mode, the form card, Messages
-- ---------------------------------------------------------------------------
local SAFE, PIECE = false, false
local REG = {}
local LOGGED = {}
local CARDS = {}
local NOTICES = {}
local OPENED_MSG = {}
ZeD = {
    tr = function(k, ...) return getText(k, ...) end,
    btnCase = function(s) s = tostring(s); return s:sub(1, 1):upper() .. s:sub(2):lower() end,
    logOnce = function(k, m) LOGGED[#LOGGED + 1] = tostring(k) .. ": " .. tostring(m) end,
    Safe = {
        on = function(name) if SAFE then return true end; if name == "windows" then return PIECE end; return false end,
        register = function(name, def) REG[name] = def end,
    },
}
-- the form card: what TIYL_Survey.lua uses of it (open(spec), card:text(id), card:finish(), _done)
local Card = {}
Card.__index = Card
function Card:text(id) return self.typed[id] or "" end
function Card:finish()
    if self._done then return end
    self._done = true
    if self.spec.onFinish then self.spec.onFinish(self) end
end
ZeD.FormCard = { open = function(spec)
    local c = setmetatable({ spec = spec, typed = {} }, Card)
    CARDS[#CARDS + 1] = c
    return c
end }
ZeD.Messages = {
    notice = function(head, text, opts) NOTICES[#NOTICES + 1] = { head = head, text = text, opts = opts }; return { k = "notice" } end,
    open = function(name) OPENED_MSG[#OPENED_MSG + 1] = name end,
}

-- ---------------------------------------------------------------------------
-- the mod's classes, as its files write them (cut to what ZeD calls)
-- ---------------------------------------------------------------------------
TIYL = {}
local RS = {}
TIYL.RiversideSurvey = RS
local MOD_MADE = 0
local function clean(v) v = tostring(v or ""); v = v:gsub("[\t\r\n]", " "); return v end
function RS.open()
    -- (the mod's: a toggle, and a new ISCollapsableWindow when none is open)
    if RS.instance then RS.instance:close(); return end
    MOD_MADE = MOD_MADE + 1
    RS.instance = { real = true, closed = false, close = function(self) self.closed = true; RS.instance = nil end }
end
function RS:capture()
    local sq = getSpecificPlayer(0):getCurrentSquare()
    if not sq then self.status = getText("UI_TIYL_Survey_NoSquare"); return end
    local stableId = clean(self.idEntry:getText())
    if stableId == "" then self.status = getText("UI_TIYL_Survey_EnterId"); return end
    local category = self.category.options[self.category.selected] or "unknown"
    local fields = { stableId, category, clean(self.subtype:getText()), sq:getX(), sq:getY(), sq:getZ(), clean(self.notes:getText()) }
    local w = getFileWriter("TIYL_RiversideSurvey.tsv", true, true)
    w:writeln(table.concat(fields, "\t"))
    w:close()
    print(string.format("[This Is Your Life] Survey captured %s: { id = %q }", category, stableId))
    self.status = getText("UI_TIYL_Survey_Saved", stableId, tostring(sq:getX()), tostring(sq:getY()), tostring(sq:getZ()))
end

TIYL.Milestones = {}
local Ms = TIYL.Milestones
function Ms.title(d) return getText(d.titleKey) end
function Ms.formatProgress(d, v) return getText("UI_TIYL_Milestone_ProgressDays", tostring(math.floor(v)), tostring(d.target)) end
local MN = {}
MN.__index = MN
TIYL.MilestoneNotice = MN
local PANELS = {}
function MN.new(cls)
    local o = setmetatable({ real = true, added = false, removed = false }, cls)
    PANELS[#PANELS + 1] = o
    return o
end
function MN:initialise() end
function MN:addToUIManager() self.added = true end
function MN:setAlwaysOnTop() end
function MN:removeFromUIManager() self.removed = true end
-- the mod's updateNotice (a local of its file), as it is written: one note at a time from the queue
local function updateNotice()
    if Ms.notice or not Ms.noticeQueue or #Ms.noticeQueue == 0 then return end
    local notice = TIYL.MilestoneNotice:new()
    notice.definition = table.remove(Ms.noticeQueue, 1)
    notice:initialise()
    notice:addToUIManager()
    notice:setAlwaysOnTop(true)
    Ms.notice = notice
end
local D7 = { id = "survive_7_days", titleKey = "T_d7", metric = "days", target = 7 }
local K10 = { id = "kills_10", titleKey = "T_k10", metric = "kills", target = 10 }

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(SURVEY)
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(MILESTONE)
local S = ZeD.TIYLSurvey
local N = ZeD.TIYLMilestone

-- ===========================================================================
section("the survey: ZeD's card while ZeD's look holds")
check("the files loaded with the mod on", S ~= nil and N ~= nil)
check("the mod's open is wrapped once", RS._zedOrigOpen ~= nil and RS.open ~= RS._zedOrigOpen)
local origOpen = RS.open
S.setup()
check("a second setup wraps nothing again", RS.open == origOpen)
RS.open()
local card = CARDS[#CARDS]
check("the key's open shows ZeD's card", #CARDS == 1 and S.isOpen())
check("the mod's window is never made", MOD_MADE == 0 and RS.instance == nil)
check("the card's title is the mod's", card.spec.title == "This Is Your Life - Riverside Survey")
check("the card is player one's", card.spec.playerNum == 0)

section("the survey: the rows")
local rows = card.spec.rows(card)
check("the category heading is the mod's word", rows[1].k == "label" and rows[1].text == "Category")
local radios = 0
for _, r in ipairs(rows) do if r.k == "radio" then radios = radios + 1 end end
check("a radio for each of the mod's ten categories", radios == 10 and rows[2].text == "home" and rows[11].text == "fallback")
check("the first category is on at the start, as the mod's combo box", rows[2].on == true and rows[3].on == false)
rows[4].run(card)
rows = card.spec.rows(card)
check("a radio's press picks its category", card.tiylCat == 3 and rows[4].on == true and rows[2].on == false)
check("the card's rows are made once and kept", card.spec.rows(card) == rows)
local fields = {}
for _, r in ipairs(rows) do if r.k == "field" then fields[#fields + 1] = r end end
check("three fields: Subtype, Stable ID, Notes", #fields == 3 and fields[1].label == "Subtype" and fields[2].label == "Stable ID"
    and fields[3].label == "Notes")
check("the fields' help is the mod's tooltips", fields[1].help == MOD.UI_TIYL_Survey_SubtypeTooltip and fields[2].help == MOD.UI_TIYL_Survey_StableIdTooltip)
local n = #rows
check("where you stand, in the mod's words", rows[n - 2].text == "Square 6100, 5300, 0 | inside", rows[n - 2].text)
check("the room and the zone, a dash for an empty name", rows[n - 1].text == "Room: kitchen | Zone: - / TownZone", rows[n - 1].text)
check("the mod's first word before any capture", rows[n].text == MOD.UI_TIYL_Survey_StandOnSquare)

section("the survey: the band")
local band = card.spec.band(card)
check("Close, then Capture point at the right", #band.buttons == 2 and band.buttons[1].id == "close" and band.buttons[2].id == "capture")
check("Capture point is the main answer", band.buttons[2].variant == "primary" and band.buttons[1].variant == nil)
check("the buttons carry the mod's words", band.buttons[1].text == "Close" and band.buttons[2].text == "Capture point")

section("the survey: Capture point through the mod's own method")
band.buttons[2].run(card)
check("no stable ID: the mod's own refusal, nothing written", #WRITTEN == 0 and card.tiylStatus == MOD.UI_TIYL_Survey_EnterId)
check("its refusal shows in the card", card.spec.rows(card)[n].text == MOD.UI_TIYL_Survey_EnterId)
card.typed = { id = "riverside_mechanic_01", subtype = "mechanic", notes = "by the\tgarage" }
band.buttons[2].run(card)
check("one line written by the mod", #WRITTEN == 1 and WRITTEN[1].file == "TIYL_RiversideSurvey.tsv")
check("the line has the card's words and category", WRITTEN[1] and WRITTEN[1].line == "riverside_mechanic_01\troad\tmechanic\t6100\t5300\t0\tby the garage",
    WRITTEN[1] and WRITTEN[1].line)
check("the mod's console line", #PRINTED == 1)
check("the mod's status words come back", card.tiylStatus == "Saved riverside_mechanic_01 at 6100, 5300, 0", card.tiylStatus)
local saveCap = RS.capture
RS.capture = nil
check("a mod without capture: nothing breaks, logged", S.capture(card) == false and #LOGGED == 1)
RS.capture = saveCap

section("the survey: closing")
RS.open()
check("the mod's open again shuts the card (a toggle)", card._done == true and not S.isOpen() and S.card == nil)
RS.open()
local card2 = CARDS[#CARDS]
check("and opens a new one after", #CARDS == 2 and S.isOpen())
card2.spec.band(card2).buttons[1].run(card2)
check("Close shuts it", card2._done == true and S.card == nil)
RS.open()
local card3 = CARDS[#CARDS]
check("Escape shuts an open card", ZeD.EscapeTakers.tiylSurvey() == true and card3._done == true)
check("Escape with no card is left to the game", ZeD.EscapeTakers.tiylSurvey() == false)

section("the survey: the mod's own window in safe mode")
SAFE = true
RS.open()
check("safe mode: the mod's own window", MOD_MADE == 1 and RS.instance ~= nil and RS.instance.real == true and #CARDS == 3)
RS.open()
check("safe mode: the mod's toggle shuts its own window", RS.instance == nil)
SAFE, PIECE = false, true
RS.open()
check("the Windows screen given back: the mod's own window", MOD_MADE == 2 and #CARDS == 3)
local modWin = RS.instance
PIECE = false
check("safe mode's way in and out is registered on the Windows screen", REG["tiyl survey"] and REG["tiyl survey"].screen == "windows")
REG["tiyl survey"].enter()
check("out of safe mode: the mod's window is put away with its own close", RS.instance == nil and modWin.closed == true)
RS.open()
local card4 = CARDS[#CARDS]
REG["tiyl survey"].leave()
check("into safe mode: ZeD's card shuts", card4._done == true and S.card == nil)

-- ===========================================================================
section("the milestone: ZeD's notice while ZeD's look holds")
check("the mod's :new is wrapped once", MN._zedOrigNew ~= nil and MN.new ~= MN._zedOrigNew)
check("the tick is added once", #TICKS == 1)
N.setup()
check("a second setup adds no second tick", #TICKS == 1)
Ms.noticeQueue = { D7, K10 }
updateNotice()
check("the mod's parchment panel is never made", #PANELS == 0)
check("the mod keeps a stand-in as its note", N.isProxy(Ms.notice))
check("one ZeD notice", #NOTICES == 1)
local nt = NOTICES[1]
check("its head is the mod's Milestone reached", nt and nt.head == "MILESTONE REACHED")
check("its line: the name, then the progress at the target", nt and nt.text == "One Week (7 / 7 days)", nt and nt.text)
check("it stays the mod's time", nt and nt.opts.ms == 4750)
check("it shows whatever the pop-ups option says (it stands in for the mod's note)", nt and nt.opts.force == true)
check("one line per milestone", nt and nt.opts.key == "tiyl milestone survive_7_days")
check("a click does something", nt and type(nt.opts.run) == "function")
nt.opts.run()
check("no book: a click opens Messages on the line", OPENED_MSG[#OPENED_MSG] == "MILESTONE REACHED")
local BOOK = { page = 1, setPage = function(self, i) self.page = i end }
ZeD.TIYLJournal = { active = function() return true end, openBook = function() return BOOK end }
nt.opts.run()
check("ZeD's book: a click opens the journal on Milestones", BOOK.page == 2)
ZeD.TIYLJournal = nil

section("the milestone: the mod's queue at the mod's pace")
NOW = NOW + 1000
tick(); updateNotice()
check("while the notice shows, the next one waits", #NOTICES == 1 and #Ms.noticeQueue == 1)
NOW = NOW + 4000
tick(); updateNotice()
check("after the mod's time, the next one comes", #NOTICES == 2 and NOTICES[2].text == "Ten Down (10 / 10 days)")
check("the queue is empty", #Ms.noticeQueue == 0)

section("the milestone: the mod's own note in safe mode")
NOW = NOW + 5000
tick()
check("the stand-in goes when its time is up", Ms.notice == nil)
SAFE = true
Ms.noticeQueue = { D7 }
updateNotice()
check("safe mode: the mod's own panel", #PANELS == 1 and PANELS[1].added == true and Ms.notice == PANELS[1])
check("safe mode: no ZeD notice", #NOTICES == 2)
tick()
check("the tick leaves the mod's own panel alone", Ms.notice == PANELS[1])
SAFE = false
check("safe mode's way in and out is registered on the Windows screen", REG["tiyl milestone"] and REG["tiyl milestone"].screen == "windows")
REG["tiyl milestone"].enter()
check("out of safe mode: the mod's note is put away", Ms.notice == nil and PANELS[1].removed == true)
Ms.noticeQueue = { K10 }
updateNotice()
check("then ZeD's notice again", #NOTICES == 3 and N.isProxy(Ms.notice))
REG["tiyl milestone"].leave()
check("into safe mode: the stand-in is dropped", Ms.notice == nil)
ZeD.Messages = nil
SAFE = false
Ms.noticeQueue = { D7 }
updateNotice()
check("no Messages: the mod's own panel", #PANELS == 2)

section("the words: only the mod's own")
local function asciiOnly(path)
    local f = assert(io.open(path, "rb"))
    local t = f:read("*a")
    f:close()
    return not t:find("[\128-\255]")
end
check("TIYL_Survey.lua is ASCII", asciiOnly(SURVEY))
check("TIYL_Milestone.lua is ASCII", asciiOnly(MILESTONE))

section("without the mod")
MODS = { "ZeD-UI" }
ZeD.TIYLSurvey, ZeD.TIYLMilestone = nil, nil
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(SURVEY)
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
dofile(MILESTONE)
check("nothing loads", ZeD.TIYLSurvey == nil and ZeD.TIYLMilestone == nil)

print = realPrint
print("tiyl_windows_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
