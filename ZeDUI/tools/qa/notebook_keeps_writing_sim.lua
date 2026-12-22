-- ZeDUI/tools/qa/notebook_keeps_writing_sim.lua (Dec 22 2026, QA's bug hunt c38-B1 and c38-B2): what a player types
-- in a notebook is not lost. The real ZeD_Reader.lua with the engine stood in for: the item keeps its pages in a map
-- by number as the game's Literature does, the write action syncs and then closes its window (ISWriteSomething:stop),
-- and the screen is a list of windows, the last on top.
--   LOCK    Lock then Done, Lock then Back, Lock then unlock
--   CANCEL  Back, Escape and the close box without Lock: vanilla's Cancel, the notebook as it was
--   CUT     a step, a death: what was typed stays and is sent to the server
--   PAPER   a paper, a pin or a label opened while writing: a window of its own over the notebook
--   PAGES   a page reached past skipped ones is saved and read back
-- Run from the repo root: lua5.1 <this> [another ZeD_Reader.lua to test instead]
local SRC = arg and arg[1] or "42/media/lua/client/ZeD/ZeD_Reader.lua"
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
function getText(k) return k end
function getTextOrNull() return nil end
function instanceof() return false end
function isAdmin() return false end
function isClient() return true end
function ZombRand() return 77 end
function getMouseX() return -1 end
function getMouseY() return -1 end
Keyboard = { KEY_ESCAPE = 1 }
Joypad = { AButton = 1, BButton = 2, XButton = 3, YButton = 4, LBumper = 5, RBumper = 6, Back = 7 }
JoypadState = { players = {} }
ItemTag = { LOCK_ON_WRITE = "lockonwrite" }
ZeD_CharacterWindow, ZeD_WorldWindow = nil, nil

-- the screen: a list, the last on top
local SCREEN = {}
local function off(w) for i = #SCREEN, 1, -1 do if SCREEN[i] == w then table.remove(SCREEN, i) end end end
local function shown(w) for _, v in ipairs(SCREEN) do if v == w then return w.vis end end return false end
UIManager = { getUI = function() return { size = function() return #SCREEN end, get = function(_, i) return SCREEN[i + 1] end } end }
local Win = {}
Win.__index = Win
function Win:derive() local c = setmetatable({}, { __index = self }); c.__index = c; return c end
function Win.new(cls) local o = setmetatable({ x = 0, y = 0, width = 1180, height = 980, vis = false }, cls); o.javaObject = o; return o end
function Win:initialise() end
function Win:instantiate() self:createChildren() end
function Win:createChildren() end
function Win:addChild() end
function Win:setWantKeyEvents() end
function Win:setVisible(v) self.vis = v end
function Win:getIsVisible() return self.vis end
function Win:addToUIManager() off(self); SCREEN[#SCREEN + 1] = self end
function Win:removeFromUIManager() off(self) end
function Win:bringToTop() off(self); SCREEN[#SCREEN + 1] = self end
function Win:update() end
function Win:getMouseX() return -1 end
function Win:getMouseY() return -1 end
function Win:drawText() end
function Win:drawRect() end
ZeD_Window = Win
ISTextEntryBox = { new = function(_, s)
    local b = { text = s, edit = true, vis = true }
    -- (the engine's box cuts its text to its limit: UITextBox2.update, which SetText runs too)
    local function cut() if b.max and #b.text > b.max then b.text = b.text:sub(1, b.max) end end
    b.javaObject = setmetatable({ setMaxTextLength = function(_, v) b.max = v; cut() end }, autoMT)
    function b:initialise() end
    function b:instantiate() end
    function b:setHasFrame() end
    function b:setMultipleLine() end
    function b:setVisible(v) self.vis = v end
    function b:setText(t) self.text = t; cut() end
    function b:getText() return self.text end
    function b:focus() end
    function b:unfocus() end
    return b
end }

ZeD = setmetatable({}, { __index = function() return auto() end })
ZeD.tr = function(k) return k end
ZeD.uiSound = function() end
ZeD.TM = { getFontHeight = function() return 16 end, MeasureStringX = function(_, _, s) return #tostring(s) * 8 end }
ZeD.T = setmetatable({ px = function(v) return v end, buttonH = 24, text = { r = 1, g = 1, b = 1, a = 1 } }, { __index = function() return auto() end })
ZeD.Molecules = setmetatable({
    drawBand = function(_, _, y, w, spec) local r = {}; for i = 1, #spec.buttons do r[i] = { x = w - 90 * i, y = y + 5, w = 80, h = 24 } end; return 0, { buttons = r } end,
    buttonW = function() return 80 end, bandH = function() return 34 end,
}, { __index = function() return function() return 0, 0, 80, 24 end end })
ZeD.Print = { media = function(it) return it and it.media end, ofId = function(id) return { id = id } end, page = function() return nil end,
              words = function() return {} end, places = function() return {} end, vanillaHide = function() end, title = function(m) return m.id end }
assert(loadfile(SRC))()
local R = ZeD.Reader

-- the engine's literature item: its pages in a map by number
local function book(o)
    o = o or {}
    local b = { pages = { [1] = "" }, name = "Notebook", by = o.by, tag = o.tag, n = 10 }
    function b:getPageToWrite() return self.n end
    function b:getCustomPages() local c = 0; for _ in pairs(self.pages) do c = c + 1 end; return { size = function() return c end } end
    function b:seePage(i) return self.pages[i] end
    function b:addPage(i, t) self.pages[i] = t end
    function b:getName() return self.name end
    function b:setName(s) self.name = s end
    function b:setCustomName(v) self.custom = v end
    function b:getLockedBy() return self.by end
    function b:setLockedBy(v) self.by = v end
    function b:hasTag(t) return self.tag == t end
    -- what the server and a save get: the pages in a row, with no numbers
    function b:row() local out, k = {}, 0; for i = 1, 20 do if self.pages[i] ~= nil then k = k + 1; out[k] = self.pages[i] end end; return out end
    return b
end
local function player(pn)
    local p = { dead = false }
    function p:getPlayerNum() return pn end
    function p:getUsername() return "me" .. pn end
    function p:isDead() return self.dead end
    function p:getInventory() return nil end
    return p
end

-- the queue and the write action: its stop syncs the item, then closes its window (ISWriteSomething:stop)
local QUEUE, SERVER = {}, {}
function syncItemFields(_, item) SERVER[item] = { row = item:row(), name = item.name, by = item.by } end
ISTimedActionQueue = {}
function ISTimedActionQueue.hasAction(a) return QUEUE[a.chr] == a end
function ISTimedActionQueue.clear(chr)
    local a = QUEUE[chr]
    QUEUE[chr] = nil
    if a then syncItemFields(chr, a.item); a.modal:destroy() end
end
local function write(p, item, editable)
    local a = { chr = p, item = item }
    a.modal = R.openNotebook(p, item, a, editable ~= false)
    a.modal:addToUIManager()
    QUEUE[p] = a
    return a.modal
end
local function typed(r, s) assert(r.nbEntry.edit); r.nbEntry:setText(s) end
local function escape()
    for i = #SCREEN, 1, -1 do
        local w = SCREEN[i]
        if w.vis and w.isKeyConsumed and w:isKeyConsumed(1) then w:onKeyPress(1); return w end
    end
end
local function click(r, id)
    r._hits = {}
    r:drawNoteStrip({ x = 0, y = 900, w = 1180, h = 34 })
    for _, h in ipairs(r._hits) do if h.id == id then h.fn(); return true end end
    return false
end
local p0, p1 = player(0), player(1)

section("LOCK")
local b = book(); local r = write(p0, b); typed(r, "Meet at the river"); r.nbTitle:setText("Diary")
r:turnPage(1); typed(r, "Page two")
r:toggleLock()
check("the band keeps Done once locked", click(r, "done"))
if QUEUE[p0] then r:done() end
check("Lock then Done: both pages saved", b.pages[1] == "Meet at the river" and b.pages[2] == "Page two", b.pages[1])
check("Lock then Done: the name saved", b.name == "Diary" and b.custom == true, b.name)
check("Lock then Done: locked by me, closed, the action over", b.by == "me0" and not shown(r) and QUEUE[p0] == nil)
check("Lock then Done: the server has it", SERVER[b].row[2] == "Page two" and SERVER[b].name == "Diary" and SERVER[b].by == "me0", SERVER[b].row[2])

b = book(); r = write(p0, b); typed(r, "Pad words"); r:onJoypadNotebook(Joypad.Back); r:onJoypadNotebook(Joypad.YButton)
check("the pad, Select then Y: saved", b.pages[1] == "Pad words", b.pages[1])

b = book(); r = write(p0, b); typed(r, "Meet at the river"); click(r, "lock"); click(r, "back")
check("Lock then Back: the page the lock was put on is saved", b.pages[1] == "Meet at the river" and b.by == "me0", b.pages[1])
check("Lock then Back: the server has it", SERVER[b].row[1] == "Meet at the river")

b = book(); r = write(p0, b); typed(r, "First"); r:toggleLock(); r:toggleLock(); typed(r, "First, then more"); r:endWriting()
check("Lock, Unlock, more typed, Back: as it was locked, not locked", b.pages[1] == "First" and b.by == nil, b.pages[1])

b = book({ by = "me0" }); b.pages[1] = "Old"; r = write(p0, b); click(r, "done")
if QUEUE[p0] then r:done() end
check("a notebook I locked before, opened and closed: as it was", b.pages[1] == "Old" and b.by == "me0" and b.custom == nil)

b = book({ tag = "lockonwrite" }); r = write(p0, b); typed(r, "John Doe"); r:toggleLock(); r:endWriting()
check("a card written once, Lock then Back: written, and locked for good", b.pages[1] == "John Doe" and b.by == "77", b.pages[1])

b = book({ by = "someone" }); b.pages[1] = "Theirs"; r = write(p0, b)
r.nbEntry:setText("mine now"); r:toggleLock()
check("someone else's lock: no Done", not click(r, "done"))
r:done()
check("someone else's lock: nothing written", b.pages[1] == "Theirs" and b.by == "someone", b.pages[1])
b = book(); b.pages[1] = "Mine"; r = write(p0, b, false); r.nbEntry:setText("x"); ISTimedActionQueue.clear(p0)
check("reading without a pencil: nothing written", b.pages[1] == "Mine", b.pages[1])

section("CANCEL")
b = book(); b.pages[1] = "Old"; r = write(p0, b); typed(r, "Changed"); click(r, "back")
check("Back: the notebook as it was", b.pages[1] == "Old" and not shown(r) and QUEUE[p0] == nil, b.pages[1])
r = write(p0, b); typed(r, "Changed"); escape()
check("Escape: the notebook as it was", b.pages[1] == "Old" and not shown(r), b.pages[1])
r = write(p0, b); typed(r, "Changed"); r:closeAction()
check("the close box: the notebook as it was", b.pages[1] == "Old" and not shown(r), b.pages[1])
r = write(p0, b); typed(r, "Changed"); click(r, "done")
check("Done: saved", b.pages[1] == "Changed" and SERVER[b].row[1] == "Changed")

section("CUT")
b = book(); r = write(p0, b); typed(r, "Half a page"); r.nbTitle:setText("Log")
ISTimedActionQueue.clear(p0)   -- (a step, the dark, a hit: the game stops the action)
check("a step: what was typed stays", b.pages[1] == "Half a page" and b.name == "Log" and not shown(r), b.pages[1])
check("a step: the server gets it (the action's own sync came before)", SERVER[b].row[1] == "Half a page", SERVER[b].row[1])
check("a step: no lock put on", b.by == nil)
b = book(); r = write(p0, b); typed(r, "Lost action"); QUEUE[p0] = nil; r:update()
check("the action gone from the queue: kept", b.pages[1] == "Lost action" and not shown(r), b.pages[1])
b = book(); r = write(p0, b); typed(r, "Last words"); p0.dead = true; r:update()
check("death: the last words stay", b.pages[1] == "Last words" and not shown(r) and SERVER[b].row[1] == "Last words", b.pages[1])
p0 = player(0)

section("PAPER")
local flyer = { media = { id = "sunstarmotel" } }
local opens = { { "Open full", function() return R.openPrint(p0, flyer) end },
                { "a pin on the map", function() return R.openPrintId(p0, "sunstarmotel") end },
                { "a tape's label", function() return R.openLabel(p0, "A label") end } }
for _, o in ipairs(opens) do
    b = book(); r = write(p0, b); typed(r, "Half a page of notes")
    local ok = o[2]()
    local top = SCREEN[#SCREEN]
    check(o[1] .. ": the notebook is still being written in", r.mode == "notebook" and shown(r) and QUEUE[p0] ~= nil, r.mode)
    check(o[1] .. ": the paper shows, over the notebook", ok and top ~= r and top.vis and top.mode ~= "notebook")
    if ok and top ~= r then
        escape()
        check(o[1] .. ": Escape puts the paper away, the notebook stays", not shown(top) and shown(r) and r.nbEntry:getText() == "Half a page of notes")
    end
    if r.mode == "notebook" then r:done() else ISTimedActionQueue.clear(p0) end
    check(o[1] .. ": then Done saves", b.pages[1] == "Half a page of notes", b.pages[1])
    for i = #SCREEN, 1, -1 do SCREEN[i]:setVisible(false); SCREEN[i]:removeFromUIManager() end
end
b = book(); r = write(p0, b); typed(r, "Copying"); R.openPrint(p0, flyer)
local paper = SCREEN[#SCREEN]
ISTimedActionQueue.clear(p0)
check("a step with the paper up: the writing stays, the paper too", b.pages[1] == "Copying" and shown(paper) and paper ~= r, b.pages[1])
R.openPrintId(p0, "other")
check("the paper still up takes the next one: one paper on screen", #SCREEN == 1 and SCREEN[1].media and SCREEN[1].media.id == "other", #SCREEN)
SCREEN[1]:close()
R.openPrint(p0, flyer)
check("no notebook: the reader itself", SCREEN[1] == R.get(0) and #SCREEN == 1)
R.get(0):close()

-- the Character window pressed: both come back over it, the paper still over the notebook
local cw = Win.new(Win); cw:setVisible(true); cw:addToUIManager()
ZeD_CharacterWindow = { getInstance = function() return cw end }
b = book(); r = write(p0, b); typed(r, "x"); R.openPrint(p0, flyer); paper = SCREEN[#SCREEN]
cw:bringToTop()
for _, w in ipairs({ SCREEN[1], SCREEN[2] }) do w:update() end
check("a press on the Character window: it goes under, the paper on top", SCREEN[1] == cw and SCREEN[2] == r and SCREEN[3] == paper and paper ~= r)
paper:close(); if r.mode == "notebook" then r:done() end
ZeD_CharacterWindow = nil; off(cw)

-- another player's reader
local b1 = book()
b = book(); r = write(p0, b); typed(r, "Player one"); local r1 = write(p1, b1); typed(r1, "Player two")
R.openPrint(p1, flyer)
check("player 2's paper leaves player 1's notebook alone", r.mode == "notebook" and shown(r) and r1.mode == "notebook")
for _, w in ipairs({ r, r1 }) do if w.mode == "notebook" then w:done() end end
check("each player's notebook gets its own words", b.pages[1] == "Player one" and b1.pages[1] == "Player two", b1.pages[1])

section("PAGES")
b = book(); r = write(p0, b); r:goPage(5); typed(r, "Page five"); r:done()
check("the pages skipped are blank, not missing", b.pages[5] == "Page five" and #b:row() == 5 and b:row()[5] == "Page five", #b:row())
b = book(); b.pages[5] = "Page five"; r = write(p0, b); r:goPage(5)
check("a page past skipped ones is read back", r.nbEntry:getText() == "Page five", r.nbEntry:getText())
r:done()
check("and not written over", b.pages[5] == "Page five", b.pages[5])
-- a page longer than the box takes (a mod's journal), only looked at: the draw sets the box's limit, which cuts it
local long = string.rep("a mod's own long page ", 100)
b = book(); b.pages[1], b.pages[2] = long, long
r = write(p0, b); r.nbEntry.javaObject:setMaxTextLength(1200); r:turnPage(1); r:turnPage(-1); ISTimedActionQueue.clear(p0)
check("a long page looked at, then a step: whole", b.pages[1] == long and b.pages[2] == long, #b.pages[1])
r = write(p0, b); r.nbEntry.javaObject:setMaxTextLength(1200); r:turnPage(1); typed(r, "Mine now"); r:done()
check("a long page looked at, another written, Done: whole", b.pages[1] == long and b.pages[2] == "Mine now", #b.pages[1])
b = book(); b.pages[1] = "Old"; r = write(p0, b); r:erasePage(); typed(r, "Old"); r:done()
check("a page erased and the same words typed again: there", b.pages[1] == "Old", b.pages[1])
b = book(); b.pages[1] = "Old"; r = write(p0, b); r:erasePage(); r:done()
check("a page erased, then Done: blank", b.pages[1] == "", b.pages[1])
-- the next write action starts before the first one's window saw its action go
b = book(); r = write(p0, b); typed(r, "First book"); QUEUE[p0] = nil
local bn = book(); r = write(p0, bn)
check("another notebook opened over one still up: the first keeps its words", b.pages[1] == "First book", b.pages[1])
check("and the new one is open on its own page", r.mode == "notebook" and shown(r) and r.item == bn and r.nbEntry:getText() == "", r.mode)
r:done()

print(string.format("notebook_keeps_writing_sim: %d checks, %d failed", n, bad))
os.exit(bad == 0 and 0 or 1)
