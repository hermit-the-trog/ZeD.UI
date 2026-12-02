-- ZeDUI/tools/qa/tiyl_journal_sim.lua  (Dec 1 2026): This Is Your Life's Survivor Journal as a ZeD book, with no game
-- running. ModSupport/TIYL_Journal.lua (the data and the hook; the book file draws and is not loaded here) runs against
-- stubs: the mod's list, a fake character with a fake TIYL modData (journal, milestones, health log), the mod's classes
-- (TIYL.Origins, TIYL.Milestones, TIYL.SurvivorJournal with diary methods written as the mod's are), ZeD's safe mode and
-- In Memoriam's town lookup.
--   the year rule (a year under 1000 counts from 1993, anywhere in a line), the place (a hometown, a town, a zone's name,
--   never a zone's id, the wilderness, Unknown), the Life, Milestones, Health and Diary pages' data for the living and for
--   a preserved journal, the diary saved through the mod's own methods with ZeD's place and year, and the hook: the mod's
--   own window in safe mode (and with the Windows screen given back), ZeD's book otherwise, and the way in and out of
--   safe mode.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/tiyl_journal_sim.lua
-- It prints FAIL lines and a last line "tiyl_journal_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]tiyl_journal_sim%.lua$", "")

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
-- the words: ZeD's real English file; the mod's keys the data reads (its own English)
-- ---------------------------------------------------------------------------
local EN = {}
do
    local f = assert(io.open(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", "rb"))
    local text = f:read("*a")
    f:close()
    for line in string.gmatch(text, "[^\n]+") do
        local k, v = string.match(line, '^%s*"([%w_]+)":%s*"(.-)",?%s*$')
        if k then EN[k] = v end
    end
end
local MOD = {
    UI_TIYL_Common_Unknown = "Unknown", UI_TIYL_Common_UnknownSurvivor = "Unknown Survivor", UI_TIYL_Common_Undated = "Undated",
    UI_TIYL_Common_DaysHours = "%1 days, %2 hours", UI_TIYL_Common_Month1 = "January", UI_TIYL_Common_Month7 = "July",
    UI_TIYL_Field_Origin = "Origin", UI_TIYL_Field_Profession = "Profession", UI_TIYL_Field_RecordBegan = "Record began",
    UI_TIYL_Field_RecordEnded = "Record ended", UI_TIYL_Field_TimeSurvived = "Time survived",
    UI_TIYL_Field_ZombiesKilled = "Zombies killed", UI_TIYL_Field_CurrentWeight = "Current weight",
    UI_TIYL_Field_CurrentLocation = "Current location", UI_TIYL_Field_FinalWeight = "Final weight",
    UI_TIYL_Field_FinalLocation = "Final location", UI_TIYL_Milestone_CompletedOn = "COMPLETED  -  %1",
    UI_TIYL_Milestone_CategorySurvival = "SURVIVAL", UI_TIYL_Milestone_CategoryTheDead = "THE DEAD",
    UI_TIYL_Diary_EntryLabel = "%1  Entry #%2", UI_TIYL_Diary_TimeLocation = "%1  %2",
    UI_TIYL_Diary_StatusSaved = "Entry saved. New entry ready.", UI_TIYL_Diary_StatusNew = "New entry ready.",
    MapLabel_Muldraugh = "MULDRAUGH",
}
function getText(k, ...)
    local s = MOD[k] or EN[k] or k
    local args = { ... }
    for i = 1, #args do s = string.gsub(s, "%%" .. i, (string.gsub(tostring(args[i]), "%%", "%%%%"))) end
    return s
end

-- ---------------------------------------------------------------------------
-- the game: the mod's list, the clock, the mod's classes
-- ---------------------------------------------------------------------------
local MODS = { "\\ThisIsYourLife", "ZeD-UI" }
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local YEAR = 0   -- (QA's old save: the game's clock says year 0)
function getGameTime() return { getMonth = function() return 0 end, getDay = function() return 7 end, getYear = function() return YEAR end } end
local NOW = 1000
function getTimestampMs() NOW = NOW + 1; return NOW end
function isClient() return false end
Events = { OnGameStart = { Add = function() end } }

local SAFE, PIECE = false, false
local REG = {}
local LOGGED = {}
ZeD = {
    tr = function(k, ...) return getText(k, ...) end,
    logOnce = function(k, m) LOGGED[#LOGGED + 1] = tostring(k) .. ": " .. tostring(m) end,
    Safe = {
        on = function(name) if SAFE then return true end; if name == "windows" then return PIECE end; return false end,
        register = function(name, def) REG[name] = def end,
    },
    InMemoriam = { townAt = function(x, y) if x > 10000 and x < 11500 and y > 9000 and y < 10500 then return "MapLabel_Muldraugh" end end },
}

TIYL = {}
TIYL.Origins = { { id = "riverside", homeArea = { x1 = 5100, y1 = 5000, x2 = 7000, y2 = 6500 }, name = "Riverside" } }
function TIYL.Origins.getText(o, field) return o[field] end
TIYL.Milestones = {
    definitions = {
        { id = "d1", category = "SURVIVAL", titleKey = "T_d1", metric = "days", target = 1 },
        { id = "k10", category = "THE DEAD", titleKey = "T_k10", metric = "kills", target = 10 },
    },
}
local M = TIYL.Milestones
function M.title(d) return "Title " .. d.id end
function M.getDescription(d) return "Desc " .. d.id end
function M.getState(p) return p:getModData().TIYL.milestones end
function M.refreshMetrics(p) local s = M.getState(p); s.metrics.kills = p:getZombieKills(); return s end
function M.getProgress(p, d) return M.getState(p).metrics[d.metric] or 0 end
function M.formatProgress(d, v) return tostring(math.floor(v)) .. " / " .. tostring(d.target) end

-- the mod's journal class: its diary methods as the mod writes them (TIYLSurvivorJournal.lua), cut to what ZeD calls
local SJ = {}
SJ.__index = SJ
local ORIG_MADE = 0
function SJ.new(cls, pn, archive)
    ORIG_MADE = ORIG_MADE + 1
    local o = setmetatable({ playerIndex = pn, archive = archive, real = true, visible = false, removed = false }, cls)
    return o
end
function SJ:setVisible(v) self.visible = v end
function SJ:removeFromUIManager() self.removed = true end
local PLAYER
function getSpecificPlayer() return PLAYER end
local function rec() return PLAYER:getModData().TIYL.journal end
local function defaultTitle(e) return getText("UI_TIYL_Diary_EntryLabel", e.date or "Undated", tostring(e.number or 1)) end
function SJ:newDiaryEntry()
    self.diarySelected, self.diarySelectedId, self.diaryIsNew = nil, nil, true
    local n = #rec().entries + 1
    -- (the mod's draft: its raw year and its zone's id for a place)
    self.diaryDraft = { id = tostring(getTimestampMs()), number = n, date = "January 8, 0", time = "11:17",
        location = "785e7b85-adb6-4cae-a4ee-33999f71bcba", text = "" }
    self.diaryEditor:setText("")
    self.diaryTitleEditor:setText(defaultTitle(self.diaryDraft))
    self.diaryEditor:focus()
    self.diaryStatus = getText("UI_TIYL_Diary_StatusNew")
end
function SJ:saveDiaryEntry()
    local r = rec()
    local text, title = self.diaryEditor:getText() or "", self.diaryTitleEditor:getText() or ""
    if self.diaryIsNew then
        local e = self.diaryDraft or {}
        e.title = title
        if e.title == defaultTitle(e) then e.title = nil end
        e.text = text
        table.insert(r.entries, e)
        self.diarySelected, self.diaryIsNew, self.diaryDraft = #r.entries, false, nil
    elseif self.diarySelected and r.entries[self.diarySelected] then
        local e = r.entries[self.diarySelected]
        e.title, e.text = title, text
    end
    self:newDiaryEntry()
    self.diaryStatus = getText("UI_TIYL_Diary_StatusSaved")
end
function SJ:prepareDiary()
    local editable = PLAYER and not PLAYER:isDead()
    if self.diaryEditable ~= editable then
        self.diaryEditable = editable
        self.diaryEditor:setEditable(editable)
        self.diaryTitleEditor:setEditable(editable)
        self.diaryEditor.borderColor = { r = 0, g = 0, b = 0, a = 1 }
    end
    if self.diaryIsNew then return end
    if self.diarySelected and rec().entries[self.diarySelected] then return end
    self:newDiaryEntry()
end
TIYL.SurvivorJournal = SJ

-- the fake character
local function makePlayer(x, y, zoneName, outside)
    local md = { TIYL = {
        journal = { name = "Angel Cross", origin = "Unknown", profession = "Mechanic", started = "January 8, 0",
            timeline = { "January 8, 0 - Milestone: First Night.", "January 8, 0 - Began in Unknown." }, entries = {} },
        milestones = { metrics = {}, unlocked = { d1 = { date = "January 9, 0" } } },
        healthLog = { { date = "January 8, 0", time = "10:00", text = "First" }, { date = "January 9, 0", time = "11:00", text = "Second" } },
    } }
    local sq = { getZone = function() return zoneName and { getName = function() return zoneName end } or nil end,
        isOutside = function() return outside end }
    return {
        getModData = function() return md end,
        getX = function() return x end, getY = function() return y end,
        getCurrentSquare = function() return sq end,
        getHoursSurvived = function() return 540 end, getZombieKills = function() return 7 end,
        getNutrition = function() return { getWeight = function() return 87.24 end } end,
        getDescriptor = function() return { getForename = function() return "Angel" end, getSurname = function() return "Cross" end } end,
        getCharacterTraits = function() return { getKnownTraits = function() return { size = function() return 0 end } end } end,
        isDead = function() return false end,
    }
end

-- ---------------------------------------------------------------------------
-- load the file
-- ---------------------------------------------------------------------------
dofile(ROOT .. "42/media/lua/client/ZeD/ModSupport/TIYL_Journal.lua")
local J = ZeD.TIYLJournal
check("the file loads with the mod on", J ~= nil and J.install ~= nil)

section("the year rule")
check("year 0 counts from 1993", J.fixYear("January 8, 0") == "January 8, 1993", J.fixYear("January 8, 0"))
check("inside a line", J.fixYear("January 8, 0 - Began in X.") == "January 8, 1993 - Began in X.")
check("a real year stays", J.fixYear("July 9, 1993") == "July 9, 1993")
check("year 999 counts too", J.fixYear("May 1, 999") == "May 1, 2992")
check("no date: the same text", J.fixYear("22 / 30 days") == "22 / 30 days")
check("nil stays nil", J.fixYear(nil) == nil)
check("today from the clock, year 0", J.dateNow() == "January 8, 1993", J.dateNow())
YEAR = 1994
check("today from the clock, a real year", J.dateNow() == "January 8, 1994", J.dateNow())
YEAR = 0

section("the place")
local UUID = "785e7b85-adb6-4cae-a4ee-33999f71bcba"
check("a zone's id is an id", J.looksLikeId(UUID))
check("a word is not", not J.looksLikeId("Muldraugh"))
check("in a hometown: its name", J.place(6000, 5500, {}) == "Riverside")
check("near a town: the town", J.place(10600, 9800, { zoneName = UUID }) == "MULDRAUGH", J.place(10600, 9800, { zoneName = UUID }))
check("a zone with a name: the name", J.place(1, 1, { zoneName = "Farm" }) == "Farm")
check("a zone's id outdoors: the wilderness", J.place(1, 1, { zoneName = UUID, outside = true }) == EN.UI_ZeD_TIYLJ_Wilderness)
check("a zone's id indoors: Unknown", J.place(1, 1, { zoneName = UUID, outside = false }) == "Unknown")
check("a stored id shows Unknown", J.placeShown(UUID) == "Unknown")
check("a stored name shows itself", J.placeShown("Riverside") == "Riverside")
check("the wilderness has English words", EN.UI_ZeD_TIYLJ_Wilderness ~= nil and EN.UI_ZeD_TIYLJ_DeleteAsk ~= nil)

section("the pages' data, a living character")
PLAYER = makePlayer(1, 1, UUID, true)
local L = J.lifeOf(PLAYER, nil)
check("Life: the name", L.name == "Angel Cross")
check("Life: three fields", #L.rows == 3 and L.rows[2][2] == "Mechanic")
check("Life: record began, year fixed", L.rows[3][2] == "January 8, 1993", L.rows[3][2])
check("Life: time survived", L.record[1][2] == "22 days, 12 hours", L.record[1][2])
check("Life: kills", L.record[2][2] == "7")
check("Life: weight one decimal", L.record[3][2] == "87.2")
check("Life: place never an id", L.record[4][2] == EN.UI_ZeD_TIYLJ_Wilderness, L.record[4][2])
check("Life: timeline years fixed", L.timeline[1] == "January 8, 1993 - Milestone: First Night.", L.timeline[1])
check("Life: reading changes nothing", PLAYER:getModData().TIYL.journal.started == "January 8, 0")
local MS = J.milestonesOf(PLAYER, nil)
check("Milestones: one achieved, one in progress", #MS.achieved == 1 and #MS.inProgress == 1)
check("Milestones: completed date fixed", MS.achieved[1].detail == "COMPLETED  -  January 9, 1993", MS.achieved[1].detail)
check("Milestones: the mod's progress words", MS.inProgress[1].detail == "7 / 10", MS.inProgress[1].detail)
check("Milestones: category word and colour", MS.inProgress[1].tag == "THE DEAD" and MS.inProgress[1].color.r > 0.5)
check("Milestones: what it asks", MS.achieved[1].desc == "Desc d1")
local EV = J.healthEventsOf(PLAYER, nil)
check("Health: newest first", EV[1].text == "Second" and EV[2].text == "First")
check("Health: dates fixed", EV[1].when == "January 9, 1993  11:00", EV[1].when)

section("the diary, through the mod's own methods")
local TITLE, BODY = { t = "" }, { t = "" }
local function box(b) return { getText = function() return b.t end, setText = function(_, s) b.t = s end,
    setEditableZeD = function(_, on) b.editable = on end } end
local tb, bb = box(TITLE), box(BODY)
local st = J.diaryState(0, nil, function() return tb end, function() return bb end)
check("prepare runs the mod's method", J.run(st, "prepareDiary"))
J.fixDraft(st, PLAYER)
check("a draft is ready", st.diaryIsNew == true and st.diaryDraft ~= nil)
check("the draft's place is ZeD's", st.diaryDraft.location == EN.UI_ZeD_TIYLJ_Wilderness, st.diaryDraft.location)
check("the draft's year is fixed", st.diaryDraft.date == "January 8, 1993", st.diaryDraft.date)
check("the title box shows the fixed default", TITLE.t == "January 8, 1993  Entry #1", TITLE.t)
check("the box went editable", TITLE.editable == true and BODY.editable == true)
BODY.t = "Found a hammer."
check("save runs the mod's method", J.run(st, "saveDiaryEntry"))
J.fixDraft(st, PLAYER)
local entries = PLAYER:getModData().TIYL.journal.entries
check("the entry is in the mod's own list", #entries == 1 and entries[1].text == "Found a hammer.")
check("the entry keeps ZeD's place and year", entries[1].location == EN.UI_ZeD_TIYLJ_Wilderness and entries[1].date == "January 8, 1993")
check("the default title is not stored (the mod's rule)", entries[1].title == nil)
check("the mod's status", st.diaryStatus == "Entry saved. New entry ready.")
check("a new draft after the save, fixed", st.diaryDraft and st.diaryDraft.date == "January 8, 1993" and st.diaryDraft.number == 2)
table.insert(entries, { date = "January 9, 0", time = "08:00", location = UUID, number = 2, title = "  Mine  ", text = "x" })
local rows = J.diaryOf(entries)
check("Diary: newest first", rows[1].index == 2 and rows[2].index == 1)
check("Diary: a title trimmed", rows[1].title == "Mine", rows[1].title)
check("Diary: an untitled entry shows its default", rows[2].title == "January 8, 1993  Entry #1", rows[2].title)
check("Diary: a stored id shows Unknown", rows[1].line == "08:00  Unknown", rows[1].line)
check("a method the mod lacks is logged, not thrown", J.run(st, "noSuchMethod") == false and #LOGGED > 0)

section("a preserved journal")
local ARCH = { name = "Old Bob", origin = "Riverside", profession = "Fisherman", started = "July 1, 0", ended = "July 9, 0",
    hoursSurvived = 200, zombiesKilled = 3, weight = 70, finalLocation = UUID, traits = { "Strong" },
    timeline = { "July 1, 0 - Began in Riverside." }, entries = { { date = "July 2, 0", number = 1, text = "hi" } },
    milestones = { unlocked = { k10 = { date = "July 5, 0" } } }, healthLog = { { date = "July 3, 0", time = "09:00", text = "Hurt" } } }
local A = J.lifeOf(nil, ARCH)
check("Archive Life: final, four fields", A.final == true and #A.rows == 4)
check("Archive Life: ended year fixed", A.rows[4][2] == "July 9, 1993", A.rows[4][2])
check("Archive Life: final place never an id", A.record[4][2] == "Unknown")
check("Archive Life: traits", A.traits[1] == "Strong")
local AM = J.milestonesOf(nil, ARCH)
check("Archive Milestones: earned only", #AM.achieved == 1 and #AM.inProgress == 0 and AM.achieved[1].detail == "COMPLETED  -  July 5, 1993")
check("Archive Health: its own log", J.healthEventsOf(nil, ARCH)[1].text == "Hurt")
check("Archive Diary: its entries", J.diaryOf(ARCH.entries)[1].title == "July 2, 1993  Entry #1")

section("the hook: the mod's window in safe mode, ZeD's book otherwise")
check("no book file: the mod's own window", not J.active())
local OPENED, CLOSED, OPEN = {}, 0, nil
J.openBook = function(pn, archive) OPENED[#OPENED + 1] = archive or "live"; OPEN = archive or "live" end
J.isBookOpen = function(pn, archive) return OPEN ~= nil and OPEN == (archive or "live") end
J.closeBook = function() CLOSED = CLOSED + 1; OPEN = nil end
J.closeAll = J.closeBook
J.typing = function() return false end
check("install wraps the mod's new", J.install() and SJ._zedOrigNew ~= nil)
check("install is once", J.install() and SJ._zedOrigNew ~= SJ.new)
SAFE = true
local w = SJ:new(0)
check("safe mode: the mod's own window", w.real == true and ORIG_MADE == 1)
SAFE, PIECE = false, true
local w2 = SJ:new(0)
check("Windows screen given back: the mod's own window", w2.real == true and ORIG_MADE == 2)
PIECE = false
local p = SJ:new(0)
check("ZeD's look: a stand-in, no window of the mod's", J.isProxy(p) and ORIG_MADE == 2)
-- (the mod's toggle: initialise, addToUIManager, then shown = not getIsVisible())
p:initialise(); p:addToUIManager()
p:setVisible(not p:getIsVisible())
check("K opens ZeD's book", OPENED[1] == "live" and p:getIsVisible())
p:setVisible(not p:getIsVisible())
check("K again closes it", CLOSED == 1 and not p:getIsVisible())
J.typing = function() return true end
p:setVisible(true); p:setVisible(false)
check("K while typing leaves the book open", p:getIsVisible())
J.typing = function() return false end
p:removeFromUIManager()
check("the mod's new character closes it", not p:getIsVisible())
local ap = SJ:new(0, ARCH)
p:setVisible(true)
ap:setVisible(true)
check("a preserved journal opens the book on its archive", OPENED[#OPENED] == ARCH and ap:getIsVisible() and not p:getIsVisible())
check("safe mode's way in and out is registered on the Windows screen", REG["tiyl journal"] and REG["tiyl journal"].screen == "windows")
SJ.instance, SJ.archiveInstance = p, ap
J.handBack()
check("into safe mode: the stand-ins are dropped", SJ.instance == nil and SJ.archiveInstance == nil)
SJ.instance = w
J.takeOver()
check("out of safe mode: the mod's window is put away", SJ.instance == nil and w.removed == true)

section("without the mod")
MODS = { "ZeD-UI" }
ZeD.TIYLJournal = nil
dofile(ROOT .. "42/media/lua/client/ZeD/ModSupport/TIYL_Journal.lua")
check("nothing loads", ZeD.TIYLJournal == nil)

print("tiyl_journal_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
