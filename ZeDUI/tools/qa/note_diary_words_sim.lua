-- ZeDUI/tools/qa/note_diary_words_sim.lua (Dec 22 2026): what a player types in the Notebooks quick note while a line
-- is being written, and in This Is Your Life's diary before Save, is not lost. The real ZeD_JournalReaders.lua and
-- ZeD_WriteNoteAction.lua, then the real TIYL_Journal.lua and TIYL_JournalBook.lua, with the engine stood in for. The
-- mod's diary methods are stubs that do what its TIYLSurvivorJournal.lua does (Workshop 3773911887; none of it runs).
--   LOG     the Journal page's box saved into a notebook: the same, and the ticks for the next entry
--   NOTE    the line sent leaves the note, what was typed before, after or instead of it stays; the pad's Cancel
--   DIARY   Close, the close box, Escape, B and the mod's key; New entry; another row; both kinds of entry
--   DROPS   Save and Delete let the kept words go; a new character, a preserved journal, the dead get none
-- Run from the repo root: lua5.1 <this> [ZeD_JournalReaders.lua [TIYL_JournalBook.lua]] (other files to test instead)
local Z = "42/media/lua/client/ZeD/"
local SRC_NOTE = arg and arg[1] or Z .. "ZeD_JournalReaders.lua"
local SRC_BOOK = arg and arg[2] or Z .. "ModSupport/TIYL_JournalBook.lua"
local n, bad = 0, 0
local function check(name, c, got)
    n = n + 1
    if c then print("ok   " .. name) else bad = bad + 1; print("FAIL " .. name .. (got ~= nil and ("   got " .. tostring(got)) or "")) end
end
local function section(s) print("-- " .. s) end

-- any global or field nobody set takes any call and any index
local autoMT = {}
local function auto() return setmetatable({}, autoMT) end
autoMT.__index = function() return auto() end
autoMT.__call = function() return auto() end
autoMT.__concat = function() return "" end
for _, m in ipairs({ "__add", "__sub", "__mul", "__div", "__unm" }) do autoMT[m] = function() return 0 end end
setmetatable(_G, { __index = function(t, k) if k == "arg" then return nil end; local s = auto(); rawset(t, k, s); return s end })
function require() return true end
function getText(k, ...)
    local s = k
    for _, a in ipairs({ ... }) do s = s .. "|" .. tostring(a) end
    return s
end
function isClient() return false end
function isAdmin() return false end
function instanceof() return false end
local NOW = 1000
function getTimestampMs() NOW = NOW + 1; return NOW end
Keyboard = { KEY_ESCAPE = 1, KEY_LEFT = 2, KEY_RIGHT = 3, KEY_PRIOR = 4, KEY_NEXT = 5, KEY_HOME = 6 }
Joypad = { AButton = 1, BButton = 2, XButton = 3, YButton = 4, LBumper = 5, RBumper = 6 }
JoypadState = { players = {} }
Events = setmetatable({}, { __index = function() return { Add = function() end } end })
ItemTag = {}

ZeD = setmetatable({}, { __index = function() return auto() end })
ZeD.tr = getText
ZeD.uiSound = function() end
ZeD.btnCase = function(s) return s end
ZeD.logOnce = function(k, m) print("FAIL logged " .. tostring(k) .. ": " .. tostring(m)); bad = bad + 1 end
ZeD.paperTone = function(c) return c end
ZeD.upper = string.upper
ZeD.padStart = function() return false end
ZeD.TM = { getFontHeight = function() return 16 end, MeasureStringX = function(_, _, s) return #tostring(s) * 8 end }
ZeD.T = setmetatable({ px = function(v) return v end, root = 1, buttonH = 24, fontPx = false,
    positive = { r = 0, g = 1, b = 0 }, warning = { r = 1, g = 1, b = 0 } }, { __index = function() return auto() end })
ZeD.Text, ZeD.Safe, ZeD.InMemoriam = false, false, false
ZeD.TIYLJournal, ZeD.EscapeTakers, ZeD.JournalReaders, ZeD.Notes = {}, {}, {}, {}

-- the engine's text box, and ZeD's box around it
local function newBox()
    local b = { text = "", edit = true, vis = true, foc = false, javaObject = auto() }
    function b:getText() return self.text end
    function b:getInternalText() return self.text end
    function b:setText(t) self.text = t or "" end
    function b:setEditable(v) self.edit = v end
    function b:isEditable() return self.edit end
    function b:isFocused() return self.foc end
    function b:focus() self.foc = true end
    function b:unfocus() self.foc = false end
    function b:setFont() end
    function b:addScrollBars() end
    return b
end
ZeD_TextEntry = { new = function()
    local e = { x = 0, y = 0, width = 10, height = 10, vis = true, _entry = newBox() }
    function e:initialise() end
    function e:instantiate() end
    function e:getText() return self._entry:getText() end
    function e:setText(t) self._entry:setText(t) end
    function e:clear() self._entry:setText("") end
    function e:focus() self._entry:focus() end
    function e:setVisible(v) self.vis = v end
    function e:getIsVisible() return self.vis end
    function e:setX(v) self.x = v end
    function e:setY(v) self.y = v end
    function e:setWidth(v) self.width = v end
    function e:setHeight(v) self.height = v end
    return e
end }

-- ---------------------------------------------------------------------------
section("NOTE")
-- ---------------------------------------------------------------------------
ISBaseTimedAction = { stop = function() end, perform = function() end }
function ISBaseTimedAction:derive() local c = setmetatable({}, { __index = self }); c.__index = c; return c end
function ISBaseTimedAction.new(cls, chr) return setmetatable({ character = chr }, cls) end
local QUEUE = {}
ISTimedActionQueue = { add = function(a) QUEUE[#QUEUE + 1] = a end,
    hasAction = function(a) for _, v in ipairs(QUEUE) do if v == a then return true end end return false end }
luautils = { haveToBeTransfered = function() return false end }
assert(loadfile(Z .. "ZeD_WriteNoteAction.lua"))()
ZeD.Notes.hasWritingTool = function() return true end
assert(loadfile(SRC_NOTE))()
local JR = ZeD.JournalReaders

local writer = { tooDarkToRead = function() return false end, getUsername = function() return "me" end, playSound = function() end }
local function noteWin()
    local b = { pages = {} }
    function b:getID() return 7 end
    function b:getName() return "Notebook" end
    function b:getType() return "Notebook" end
    function b:getPageToWrite() return 10 end
    function b:seePage(i) return self.pages[i] end
    function b:addPage(i, t) self.pages[i] = t end
    function b:getLockedBy() return nil end
    function b:hasTag() return false end
    QUEUE = {}
    local win = { _playerObj = writer, _jrNote = ZeD_TextEntry:new() }
    win._jr = { frame = 0, scanAt = 0, nbPage = {}, scroll = auto(), carried = { papers = {}, books = { b }, reads = {} } }
    return win, b, win._jrNote._entry
end
local function ends() local a = table.remove(QUEUE, 1); if a then a:perform() end end

local win, bk, box = noteWin()
box.text = "Found water "
JR.writeNote(win)
check("a write is on its way", #QUEUE == 1, #QUEUE)
ends()
check("nothing more typed: written, the note empty", bk.pages[1] == "Found water" and box.text == "", box.text)

win, bk, box = noteWin()
box.text = "Found water"; JR.writeNote(win); box.text = "Found water Need food"; ends()
check("the next line typed after it stays", bk.pages[1] == "Found water" and box.text == "Need food", box.text)
JR.writeNote(win); ends()
check("and goes under it, once", bk.pages[1] == "Found water\nNeed food" and box.text == "", bk.pages[1])

win, bk, box = noteWin()
box.text = "Found water"; JR.writeNote(win); box.text = "Need foodFound water"; ends()
check("typed in front of it: stays", box.text == "Need food", box.text)

win, bk, box = noteWin()
box.text = "Found water"; JR.writeNote(win); box.text = "Need food"; ends()
check("the line taken out and another typed: stays whole", box.text == "Need food", box.text)

win, bk, box = noteWin()
box.text = "100% (sure)."; JR.writeNote(win); box.text = "100% (sure).next"; ends()
check("signs are plain letters", box.text == "next", box.text)

win, bk, box = noteWin()
box.text = "Found water"; JR.writeNote(win); QUEUE = {}
check("the write cut short: the line stays to send again", box.text == "Found water" and bk.pages[1] == nil, box.text)

win, bk, box = noteWin()
box.text = "Found water"; JR.writeNote(win)
ZeD.Keyboard = { instance = { textEntryBox = box, _orig = box.text } }
box.text = "Found waterNeed"; ends()
check("the pad's keyboard open: its Cancel does not bring the line back", ZeD.Keyboard.instance._orig == "" and box.text == "Need",
    ZeD.Keyboard.instance._orig)
ZeD.Keyboard = nil

section("LOG")
-- the Journal page's Save with a notebook picked (Into)
local logged
JR.addLogEntry = function(_, t, _, tags) logged = { text = t, tags = tags } end
local function logWin(words, picks)
    local w = noteWin()
    w._jr.logInto = 7
    w._journalInput, w._journalPicks = ZeD_TextEntry:new(), picks
    w._journalInput:setText(words)
    return w, w._journalInput
end
local lw, lb = logWin(" Water at\nthe school ", { water = true })
check("Into: a write is on its way", JR.saveLog(lw, lb:getText(), { "water" }) == true and #QUEUE == 1, #QUEUE)
ends()
check("Into: nothing more typed: logged, the box and its tick empty", logged.text == "Water at the school" and lb:getText() == ""
    and not lw._journalPicks.water, lb:getText())
lw, lb = logWin("Water", { water = true })
JR.saveLog(lw, lb:getText(), { "water" })
lb:setText("Water\nTwo lines\nof food"); lw._journalPicks.food = true
ends()
check("Into: the next entry typed meanwhile stays, its lines too", lb:getText() == "Two lines\nof food" and logged.text == "Water", lb:getText())
check("Into: the next entry's tick stays, the sent one's goes", lw._journalPicks.food == true and lw._journalPicks.water == nil)
lw._journalInput = nil
JR.saveLog(lw, "No box", nil)
check("Into: no box, no ticks: no error", pcall(ends) and logged.text == "No box")

-- ---------------------------------------------------------------------------
section("DIARY")
-- ---------------------------------------------------------------------------
local Panel = {}
Panel.__index = Panel
function Panel:derive() local c = setmetatable({}, { __index = self }); c.__index = c; return c end
function Panel.new(cls) return setmetatable({ x = 0, y = 0, width = 10, height = 10, vis = false }, cls) end
function Panel:initialise() end
function Panel:instantiate() self:createChildren() end
function Panel:isReallyVisible() return self.vis end
function Panel:setVisible(v) self.vis = v end
for _, k in ipairs({ "createChildren", "addChild", "setWantKeyEvents", "addToUIManager", "removeFromUIManager", "bringToTop", "setAlwaysOnTop",
    "setX", "setY", "setWidth", "setHeight", "drawRect", "drawRectBorder", "drawText", "drawTextZoomed", "drawSubTexture", "render", "update" }) do
    Panel[k] = function() end
end
ISPanelJoypad = Panel
function getActivatedMods() return { size = function() return 1 end, get = function() return "\\ThisIsYourLife" end } end
function getPlayerScreenWidth() return 1920 end
function getPlayerScreenHeight() return 1080 end
function getPlayerScreenLeft() return 0 end
function getPlayerScreenTop() return 0 end
function getTexture() return nil end
function updateJoypadFocus() end
function setGameSpeed() end
GameKeyboard = { eatKeyPress = function() end }
UIManager = { isShowPausedMessage = function() return true end, setShowPausedMessage = function() end }
ISUI3DModel = { new = function() local m = auto(); rawset(m, "x", 0); rawset(m, "y", 0); rawset(m, "width", 0); rawset(m, "height", 0); return m end }
local STATUS
ZeD.Atoms = setmetatable({ truncateText = function(s) return s end, popCloseDraw = function() end,
    popCloseDown = function(_, x) return x == -5 end, popCloseUp = function(_, x) return x == -5, false end },
    { __index = function() return function() end end })
ZeD.Molecules = setmetatable({ bandH = function() return 34 end, drawBand = function(_, x, y, w, spec)
    STATUS = spec.status
    local r = { lead = {}, buttons = {} }
    for i, b in ipairs(spec.lead) do r.lead[i] = { id = b.id, x = x + 100 * i, y = y, w = 80, h = 24 } end
    for i, b in ipairs(spec.buttons) do r.buttons[i] = { id = b.id, x = x + 400 + 100 * i, y = y, w = 80, h = 24 } end
    return 0, r
end }, { __index = function() return function() return 0 end end })

local PLAYER, DAY = nil, 8
function getSpecificPlayer(pn) return pn == 0 and PLAYER or nil end
local function person()
    local p = { dead = false, md = { TIYL = { journal = { entries = {} } } } }
    function p:getModData() return self.md end
    function p:isDead() return self.dead end
    function p:getCurrentSquare() return nil end
    function p:getX() return 0 end
    function p:getY() return 0 end
    return p
end
-- the mod's own diary, as TIYLSurvivorJournal.lua has it
local SJ = {}
SJ.__index = SJ
TIYL = { SurvivorJournal = SJ, Origins = {} }
local function list() return PLAYER.md.TIYL.journal.entries end
local function label(e) return getText("UI_TIYL_Diary_EntryLabel", e.date, tostring(e.number)) end
local function titled(e) return (e.title and e.title ~= "") and e.title or label(e) end
function SJ.new() return auto() end
function SJ:selectDiaryEntry(i, id)
    local from = self.archive and self.archive.entries or list()
    if id and not self.archive then for k, e in ipairs(from) do if e.id == id then i = k end end end
    local e = from[i]
    if not e then return end
    self.diarySelected, self.diaryIsNew = i, false
    if not self.archive then self.diarySelectedId = e.id; self.diaryStatus = nil end
    self.diaryEditor:setText(e.text or ""); self.diaryTitleEditor:setText(titled(e))
end
function SJ:newDiaryEntry()
    self.diarySelected, self.diarySelectedId, self.diaryIsNew = nil, nil, true
    local top = 0
    for _, e in ipairs(list()) do top = math.max(top, e.number) end
    self.diaryDraft = { id = tostring(getTimestampMs()), number = top + 1, date = "July " .. DAY .. ", 1993", time = "10:00", location = "x", text = "" }
    self.diaryEditor:setText(""); self.diaryTitleEditor:setText(label(self.diaryDraft))
    self.diaryStatus = "NEW"
end
function SJ:saveDiaryEntry()
    if PLAYER:isDead() then self.diaryStatus = "READONLY"; return end
    local text, title = self.diaryEditor:getText(), self.diaryTitleEditor:getText()
    local e = self.diaryIsNew and self.diaryDraft or list()[self.diarySelected]
    e.title, e.text = title, text
    if e.title == label(e) then e.title = nil end
    if self.diaryIsNew then table.insert(list(), e) end
    self:newDiaryEntry()
    self.diaryStatus = "SAVED"
end
function SJ:deleteDiaryEntry()
    if self.archive or self.diaryIsNew or not self.diarySelected then return end
    table.remove(list(), self.diarySelected)
    self.diarySelected, self.diarySelectedId, self.diaryDraft, self.diaryIsNew = nil, nil, nil, true
    self.diaryEditor:setText(""); self.diaryTitleEditor:setText("")
    self.diaryStatus = "DELETED"
end
function SJ:prepareDiary()
    local on = not PLAYER:isDead()
    if self.diaryEditable ~= on then self.diaryEditable = on; self.diaryEditor:setEditable(on); self.diaryTitleEditor:setEditable(on) end
    if self.diaryIsNew then return end
    if self.diarySelected and list()[self.diarySelected] then return end
    if #list() > 0 then self:selectDiaryEntry(#list()) else self:newDiaryEntry() end
end

local _print = print
print = function() end
assert(loadfile(Z .. "ModSupport/TIYL_Journal.lua"))()
assert(loadfile(SRC_BOOK))()
print = _print
local J = ZeD.TIYLJournal

local function open(archive) local b = J.openBook(0, archive); b.page = 4; b:prerender(); return b end
local function text(b) return b.bodyBox:getText() end
local function title(b) return b.titleBox:getText() end
local function button(b, id)   -- (a real press: the mouse down and up on the strip's button)
    b:prerender()
    for _, s in ipairs(b.stops) do
        if s.btn == id then b:onMouseDown(s.x + 1, s.y + 1); b:onMouseUp(s.x + 1, s.y + 1); b:prerender(); return end
    end
    local s = {}; for _, v in ipairs(b.stops) do s[#s+1] = v.id end; error("no button " .. id .. " in " .. table.concat(s, ","))
end
local function row(b, i)
    b:prerender()
    local r = b._rowRects[i]
    b:onMouseDown(r.x + 1, r.y + 1); b:prerender()
end
local function fresh(entries)
    PLAYER = person()
    for i = 1, entries or 0 do list()[i] = { id = "e" .. i, number = i, date = "July " .. i .. ", 1993", time = "09:00", location = "x", text = "Entry " .. i } end
    return open()
end

local ways = {
    { "Close", function(b) button(b, "close") end },
    { "the close box", function(b) b:onMouseDown(-5, 0); b:onMouseUp(-5, 0) end },
    { "Escape", function(b) b:onKeyPress(Keyboard.KEY_ESCAPE) end },
    { "Escape by the key hook", function() ZeD.EscapeTakers.tiylJournal() end },
    { "B", function(b) b:onJoypadDown(Joypad.BButton, {}) end },
    { "the mod's own key", function() setmetatable({ playerIndex = 0 }, J.Proxy):setVisible(false) end },
}
for _, w in ipairs(ways) do
    local b = fresh(2)
    button(b, "new")
    b.bodyBox:setText("Rain all day"); b.titleBox:setText("Rain")
    w[2](b)
    check(w[1] .. " closes it", not b:isReallyVisible())
    b = open()
    check(w[1] .. ": the new entry is there on return", text(b) == "Rain all day" and title(b) == "Rain", text(b))
    J.closeBook(0)
end

local b = fresh(0)
b.bodyBox:setText("Rain all day")
J.closeBook(0)
DAY = 12
b = open()
check("on return the strip says it is not saved", STATUS and STATUS.text == "UI_ZeD_Cm_NotSaved" and STATUS.color == ZeD.T.warning, STATUS and STATUS.text)
button(b, "save")
check("it is saved with the day it was begun and no title of its own", #list() == 1 and list()[1].text == "Rain all day"
    and list()[1].date == "July 8, 1993" and list()[1].title == nil and list()[1].number == 1, list()[1] and list()[1].date)
check("the strip has the mod's own word", STATUS.text == "SAVED" and STATUS.color == ZeD.T.positive, STATUS.text)
check("the next entry is blank, of today", text(b) == "" and title(b):find("July 12", 1, true) ~= nil, title(b))
DAY = 8

b = fresh(2)
button(b, "new"); b.bodyBox:setText("Rain all day"); button(b, "new")
check("New entry with one unsaved: its words stay", text(b) == "Rain all day", text(b))
check("New entry: nothing went into the mod's record", #list() == 2, #list())
row(b, 2)
check("another row picked: that entry shows", text(b) == "Entry 1", text(b))
button(b, "new")
check("New entry again: the words are back", text(b) == "Rain all day", text(b))

b = fresh(3)
row(b, 2); b.bodyBox:setText("Entry 2, and more"); row(b, 3)
check("a saved entry changed, another picked: the other as saved", text(b) == "Entry 1", text(b))
row(b, 2)
check("back on it: the change is there, the title its own", text(b) == "Entry 2, and more" and title(b) == label(list()[2]), text(b))
row(b, 2)
check("the same row picked again: still there", text(b) == "Entry 2, and more", text(b))
b:onJoypadDown(Joypad.BButton, {})
b = open()
check("B and back: on that entry with its change", text(b) == "Entry 2, and more" and list()[2].text == "Entry 2", text(b))
button(b, "save")
check("saved into that entry, no other", list()[2].text == "Entry 2, and more" and #list() == 3 and list()[3].text == "Entry 3", list()[2].text)
b:onKeyPress(Keyboard.KEY_ESCAPE)
b = open()
check("nothing unsaved: the newest entry, as the mod opens it", text(b) == "Entry 3" and STATUS == nil, text(b))

b = fresh(2)
button(b, "new"); b.bodyBox:setText("Draft"); row(b, 1); b.bodyBox:setText("Entry 2!")
button(b, "save")
check("an entry saved with a new one waiting: the new one comes back", text(b) == "Draft" and list()[2].text == "Entry 2!" and #list() == 2, text(b))
check("and the mod's word for the save stays", STATUS.text == "SAVED", STATUS.text)
J.closeBook(0); b = open()
check("closed on it and back: the new one", text(b) == "Draft", text(b))
b:setPage(1); b:prerender(); b:setPage(4); b:prerender()
check("another tab and back: the words stay", text(b) == "Draft", text(b))

b = fresh(3)
row(b, 1); b.bodyBox:setText("Entry 3!"); row(b, 2); b.bodyBox:setText("Entry 2!")
button(b, "save"); J.closeBook(0); b = open()
check("one of two changed entries saved: the book opens on the other", text(b) == "Entry 3!" and list()[2].text == "Entry 2!", text(b))
check("and says so", STATUS and STATUS.text == "UI_ZeD_Cm_NotSaved")
-- pad: a pick, then B, in one frame (no draw between)
b = fresh(2)
button(b, "new"); b.bodyBox:setText("Draft")
b:diaryDo("select", 1); b:onJoypadDown(Joypad.BButton, {}); b = open()
check("a pick and B in one frame: the draft is there", text(b) == "Draft" and #list() == 2, text(b))
b:diaryDo("save"); b:onKeyPress(Keyboard.KEY_ESCAPE); b = open()
check("Save and Escape in one frame: saved once, nothing comes back", #list() == 3 and list()[3].text == "Draft" and STATUS == nil, #list())
button(b, "new")
check("and a new entry is blank", text(b) == "", text(b))
-- split screen: the second player's book keeps its own words
do
    local one, two = PLAYER, person()
    local gsp = getSpecificPlayer
    b.bodyBox:setText("One's words"); J.closeBook(0)
    getSpecificPlayer = function(pn) return pn == 1 and two or pn == 0 and one or nil end
    PLAYER = two
    local b2 = J.openBook(1); b2.page = 4; b2:prerender()
    check("the second player sees none of the first's words", text(b2) == "", text(b2))
    b2.bodyBox:setText("Two's words"); J.closeBook(1)
    PLAYER = one; b = open()
    check("the first has his own back", text(b) == "One's words", text(b))
    J.closeBook(0)
    getSpecificPlayer = gsp
end

section("DROPS")
b = fresh(2)
button(b, "new"); b.bodyBox:setText("Draft"); button(b, "save"); J.closeBook(0); b = open()
check("a saved entry leaves nothing kept", text(b) == "Draft" and #list() == 3, text(b))
button(b, "new")
check("New entry after it: blank", text(b) == "", text(b))
b = fresh(2)
row(b, 1); b.bodyBox:setText("Gone"); button(b, "ask"); button(b, "delete")
check("a deleted entry's words go with it, a blank new one ready", text(b) == "" and #list() == 1 and STATUS.text == "DELETED", text(b))
b = fresh(2)
button(b, "new"); b.bodyBox:setText("Draft"); b.bodyBox:setText(""); J.closeBook(0); b = open()
check("words taken out by hand are not kept", text(b) == "Entry 2", text(b))

b = fresh(1)
button(b, "new"); b.bodyBox:setText("Draft")
local arch = { entries = { { id = "a", number = 1, date = "July 1, 1993", time = "09:00", location = "x", text = "Old life" } } }
b = open(arch)
check("a preserved journal opened over it shows its own words", text(b) == "Old life", text(b))
J.closeBook(0); b = open()
check("and the living one has its draft back", text(b) == "Draft", text(b))
J.closeBook(0)
PLAYER.dead = true; b = open()
check("the dead: the entries as saved", text(b) == "Entry 1", text(b))
J.closeBook(0)
b = fresh(0)
check("a new character gets none of it", text(b) == "", text(b))
J.closeBook(0)

print("note_diary_words_sim: " .. n .. " checks, " .. bad .. " failed")
if bad > 0 then os.exit(1) end
