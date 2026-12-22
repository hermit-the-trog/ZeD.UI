-- ZeDUI/tools/qa/click_across_frames_sim.lua  (Dec 22 2026, Build; the bug hunt's c40-B1, c40-X1 and c36-B1)
-- A click with a hand is a press, some drawn frames, then the release. The guide's window (its Simple look) and Messages
-- lay their buttons out afresh on every drawn frame and compared the tables, so the button pressed was never the one
-- under the release: nothing on either band, nor on any card, answered the mouse, and no hover, pressed look or help
-- showed. Loads the REAL files on stubs of the game (the English texts, ZeD_Window and the drawing library included)
-- and works both windows by onMouseDown, several prerenders and updates, onMouseUp.
--   GUIDE     Previous, Next, the startup box; pressed on one and released on another; closed while held; the hover and
--             the help line on the band, the rows, a section; the spoiler bar
--   MESSAGES  Mark all read, the pop-ups box, Delete with its question, a mod's own buttons, a notice's Open, a
--             controller's choice, Copy all, a place's Copy, a kept error's Copy; Copied shows and goes
--   PAD       a message that arrives leaves a controller on the button it was on
--   SHIFT     a message, or an error, that arrives between the press and the release never makes the release act on
--             another card; the same for the wheel, a source that goes, the oldest kept error dropped
--   HELP      what the help line says for each kind of button; nothing under another window
-- Run from the repo root:  lua51 ZeDUI/tools/qa/click_across_frames_sim.lua
-- (SIM_MESSAGES=<file> and SIM_GUIDE=<file> load other copies of the two windows: the ones before the fix fail.)
-- It prints FAIL lines and a last line "click_across_frames_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]click_across_frames_sim%.lua$", "")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function noop() end
local function readFile(path)
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end

local EN = {}
for line in (readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""):gmatch("[^\n]+") do
    local k, v = line:match('^%s*"([^"]+)"%s*:%s*"(.*)"%s*,?%s*$')
    if k then EN[k] = (v:gsub('\\"', '"'):gsub("\\n", "\n"):gsub("\\\\", "\\")) end
end
check("ZeD's English reads", EN.UI_ZeD_Msg_Copied ~= nil)
EN.UI_Cancel = "Cancel"
EN.IGUI_Tutorial_ShowGuide = "Show at start"
EN.UI_Scoreboard_Teleport = "Teleport"

-- the game's guide: two sections of two topics (treat_water has the spoiler table)
local function JL(items) return { size = function() return #items end, get = function(_, i) return items[i + 1] end } end
local ENTRIES = {}
for _, e in ipairs({ { "one", true }, { "treat_water" }, { "two", true }, { "four" } }) do
    local stem = e[1]
    local title, desc = "SurvivalGuide_" .. stem .. "_title", "SurvivalGuide_" .. stem .. "_description"
    EN[title], EN[desc] = "Topic " .. stem, "Words of " .. stem .. "."
    local t = setmetatable({}, { __tostring = function() return stem end })
    t.getTitle = function() return title end
    t.getSubCategory = function() return (not e[2]) and "sub" or nil end
    t.getDescription = function() return desc end
    t.getKeys, t.getJoypadKeys = function() return JL({}) end, function() return JL({}) end
    t.getVideo, t.getThumbnail = noop, noop
    ENTRIES[#ENTRIES + 1] = t
end

-- ---------------------------------------------------------------- stubs
local clock, mouse = { ms = 1700000000000 }, { x = -50, y = -50, down = false }
local function J(methods)
    return setmetatable({}, { __index = function(_, k)
        local m = methods[k]
        if type(m) == "function" then return m end
        return function() return m end
    end })
end
local TM = {
    MeasureStringX = function(_, _, s) return #tostring(s) * 7 end, MeasureStringY = function() return 16 end,
    getFontHeight = function() return 16 end, getFontFromEnum = noop,
}
local showGuide = true
local core = J({ getScreenWidth = 1920, getScreenHeight = 1080, getOptionFontSize = 2, getOptionDoVideoEffects = false, getKey = 59,
    getOptionShowSurvivalGuide = function() return showGuide end,
    getGoodHighlitedColor = J({ getR = 0, getG = 1, getB = 0 }), getBadHighlitedColor = J({ getR = 1, getG = 0, getB = 0 }) })
local said = {}          -- the words drawn since the last frame began
local fills = {}         -- and the filled rects
local function panelClass(typeName)
    local P = { Type = typeName }
    P.__index = P
    function P:derive(name) local o = { Type = name }; setmetatable(o, self); self.__index = self; o.__index = o; return o end
    function P:new(x, y, w, h) local o = { x = x, y = y, width = w, height = h, _vis = false }; setmetatable(o, self); return o end
    function P:setVisible(v) self._vis = v end
    function P:isReallyVisible() return self._vis == true end
    function P:isVisible() return self._vis == true end
    function P:getIsVisible() return self._vis == true end
    function P:isMouseOver() return false end
    function P:getMouseX() return mouse.x - (self.x or 0) end
    function P:getMouseY() return mouse.y - (self.y or 0) end
    function P:getAbsoluteX() return self.x or 0 end
    function P:getAbsoluteY() return self.y or 0 end
    function P:getX() return self.x or 0 end
    function P:getY() return self.y or 0 end
    function P:getWidth() return self.width end
    function P:getHeight() return self.height end
    function P:setX(v) self.x = v end
    function P:setY(v) self.y = v end
    function P:setWidth(v) self.width = v end
    function P:setHeight(v) self.height = v end
    function P:removeFromUIManager() self._vis = false end
    function P:drawText(s) said[#said + 1] = tostring(s) end
    function P:drawRect(x, y, w, h, a, r, g, b) fills[#fills + 1] = { x = x, y = y, w = w, h = h, a = a, r = r, g = g, b = b } end
    -- (an engine method by its verb; a field of the window's own that is not set reads nil)
    setmetatable(P, { __index = function(_, k)
        if type(k) ~= "string" then return nil end
        for _, v in ipairs({ "draw", "set", "get", "add", "remove", "clear", "bring", "create", "suspend", "resume" }) do
            if k:sub(1, #v) == v and k:sub(#v + 1, #v + 1):match("%u") then return noop end
        end
        if k == "initialise" or k == "instantiate" or k == "update" or k == "render" or k == "prerender" then return noop end
        return nil
    end })
    return P
end
local clip = nil
local function has(s, x) return s ~= nil and s:find(x, 1, true) ~= nil end
local env = {}
local str = {}
for k, v in pairs(string) do str[k] = v end
str.char = function(...) local t = { ... }; for i, c in ipairs(t) do if c > 255 then t[i] = 63 end end; return string.char(unpack(t)) end
local base = {
    print = print, require = noop, tostring = tostring, tonumber = tonumber, type = type, pairs = pairs, ipairs = ipairs,
    select = select, unpack = unpack, pcall = pcall, error = error, assert = assert, setmetatable = setmetatable,
    getmetatable = getmetatable, rawget = rawget, rawset = rawset, rawequal = rawequal, string = str, table = table, math = math,
    os = { time = os.time, date = os.date, clock = os.clock }, loadstring = loadstring, xpcall = xpcall,
    UIFont = setmetatable({}, { __index = function(t, k) local v = { name = k }; rawset(t, k, v); return v end }),
    getTimestampMs = function() return clock.ms end, getTimestamp = function() return math.floor(clock.ms / 1000) end,
    getCore = function() return core end, getTextManager = function() return TM end,
    getText = function(k) return EN[k] or k end, getTextOrNull = function(k) return EN[k] end,
    getTexture = noop, isServer = function() return false end, isClient = function() return false end,
    getDebug = function() return false end, isDebugEnabled = function() return false end,
    getPlayerScreenWidth = function() return 1920 end, getPlayerScreenHeight = function() return 1080 end,
    getPlayerScreenLeft = function() return 0 end, getPlayerScreenTop = function() return 0 end,
    getSpecificPlayer = noop, getPlayer = noop,
    Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; rawset(t, k, e); return e end }),
    UIManager = { getMillisSinceLastRender = function() return 16 end },
    Keyboard = setmetatable({}, { __index = function() return 0 end }), Joypad = setmetatable({}, { __index = function() return 0 end }),
    JoypadState = { players = {} }, KeybindId = setmetatable({}, { __index = function(_, k) return k end }),
    isKeyDown = function() return false end, isMouseButtonDown = function() return mouse.down end,
    getMouseX = function() return mouse.x end, getMouseY = function() return mouse.y end,
    getSoundManager = function() return J({}) end, getGameSpeed = function() return 1 end, setGameSpeed = noop,
    Translator = { getLanguage = function() return J({ name = "EN", toString = "EN" }) end },
    getFileReader = noop, getFileWriter = noop, SurvivalGuideEntry = { getAll = function() return JL(ENTRIES) end },
    Clipboard = { setClipboard = function(s) clip = s end },
    ZombRand = function() return 0 end, triggerEvent = noop, updateJoypadFocus = noop, setJoypadFocus = noop,
}
for _, n in ipairs({ "ISPanelJoypad", "ISPanel", "ISUIElement", "ISButton", "ISScrollBar", "ISToolTip", "ISRichTextPanel",
                     "ISCollapsableWindow", "ISTextEntryBox", "ZeD_SearchField" }) do base[n] = panelClass(n) end
base._G = env
setmetatable(env, { __index = base })

local C, SH = "42/media/lua/client/ZeD/", "42/media/lua/shared/ZeD/"
for _, path in ipairs({ SH .. "Scale.lua", SH .. "Tokens.lua", SH .. "Tr.lua", SH .. "GameCompat.lua", C .. "ZeD_Surface.lua",
                        C .. "Atoms.lua", C .. "AtomExtensions.lua", C .. "Molecules.lua", C .. "SafeMode.lua", C .. "DrawTape.lua", C .. "Organisms.lua", C .. "ZeD_Messages.lua",
                        C .. "ZeD_MessagesWindow.lua", C .. "ZeD_SurvivalGuide.lua" }) do
    local file = ROOT .. path
    if path:find("MessagesWindow") then file = os.getenv("SIM_MESSAGES") or file end
    if path:find("SurvivalGuide") then file = os.getenv("SIM_GUIDE") or file end
    local src = readFile(file)
    if src or not path:find("DrawTape") then   -- (the tapes are 1.2's: the stable line has none)
        local fn, err = loadstring(src or "error('not found')", "@" .. path)
        if fn then setfenv(fn, env) end
        local ok, e = pcall(fn or error, err)
        check(path .. " loads", ok, e)
    end
end
local Z = env.ZeD
local logs = {}
Z.logOnce = function(k, e) logs[#logs + 1] = tostring(k) .. ": " .. tostring(e) end
Z.Text._fontsSettled, Z.Text.fallback, Z.Text.checkRoleFonts = true, false, function() return false end
Z.Scale.root = function() return 1 end
Z.applyTheme("dark", "orange", "small")
if Z.DrawTape then Z.DrawTape.off = true end   -- (a strip played back draws no words again: here each frame draws its own)
Z.uiSound = noop
Z.Compat.setShowSurvivalGuide = function(v) showGuide = v end
local tr = Z.tr

-- what each push button and the checkbox were drawn with, this frame
local drawn, boxHover = {}, nil
local realButton, realBox = Z.Molecules.drawButton, Z.Atoms.drawCheckbox
Z.Molecules.drawButton = function(p, x, y, w, h, text, variant, pressed, colors, opts)
    drawn[#drawn + 1] = { x = x, y = y, w = w, h = h, text = text, pressed = pressed, hover = opts and opts.hover }
    return realButton(p, x, y, w, h, text, variant, pressed, colors, opts)
end
Z.Atoms.drawCheckbox = function(p, x, y, on, hover, ...) boxHover = hover and true or false; return realBox(p, x, y, on, hover, ...) end

-- ---------------------------------------------------------------- the hand
local win
-- (a drawn frame: the window, then its overlay, which draws the help line)
local function frame()
    clock.ms = clock.ms + 16
    said, fills, drawn, boxHover = {}, {}, {}, nil
    win._zedOverlay = win._zedOverlay or win   -- (no child elements here: it draws on the window itself)
    win:prerender(); win:render(); env.ZeD_Window._drawTop(win)
end
local function frames(n) for i = 1, n or 6 do if i % 3 == 1 then win:update() end; frame() end end
local function point(b)   -- (a button that is not there, as before the fix: the pointer off the window)
    if not b then mouse.x, mouse.y = -50, -50; return end
    mouse.x, mouse.y = win.x + b.x + math.floor(b.w / 2), win.y + b.y + math.floor(b.h / 2)
end
local function away() mouse.x, mouse.y = -50, -50 end
local function down() mouse.down = true; win:onMouseDown(win:getMouseX(), win:getMouseY()) end
local function up() mouse.down = false; win:onMouseUp(win:getMouseX(), win:getMouseY()) end
-- a click as a hand makes it: the press, six drawn frames, the release
local function click(b) point(b); frames(3); down(); frames(6); up(); frames(1) end
local function says(s) for _, t in ipairs(said) do if t == s then return true end end return false end
local function drawnAt(b) if not b then return {} end for _, d in ipairs(drawn) do if d.x == b.x and d.y == b.y then return d end end return {} end
local function foot(id) for _, b in ipairs(win._g.foot) do if b.id == id then return b end end end

-- ---------------------------------------------------------------- GUIDE
win = Z.Guide.openWindow(0)
frames(2)
check("GUIDE: no error in the draw", #logs == 0, logs[1])
local first = win.sel
click(foot("next"))
check("GUIDE: a click on Next turns the topic", win.sel ~= first, win.sel)
click(foot("prev"))
check("GUIDE: a click on Previous turns it back", win.sel == first, win.sel)
click(foot("startup"))
check("GUIDE: a click on the startup box switches it", showGuide == false)
point(foot("next")); frames(3)
check("GUIDE: Next lights under the pointer", drawnAt(foot("next")).hover == true and not drawnAt(foot("prev")).hover)
check("GUIDE: and the help line says what it does", says(EN.UI_ZeD_Guide_HelpNext))
down(); frames(2)
check("GUIDE: held, it is drawn pressed, and it alone", drawnAt(foot("next")).pressed == true and drawnAt(foot("prev")).pressed ~= true)
point(foot("prev")); frames(2); up(); frames(1)
check("GUIDE: pressed on Next, let go on Previous: nothing", win.sel == first and win._down == nil, win.sel)
point(foot("next")); down(); frames(2); away(); win:onMouseUpOutside(0, 0); mouse.down = false; point(foot("next")); up()
check("GUIDE: let go outside the window: over", win.sel == first)
point(foot("startup")); frames(3)
check("GUIDE: the startup box lights and has its help", boxHover == true and says(EN.UI_ZeD_Guide_HelpStartup))
local topicRow, sectionRow
for _, r in ipairs(win._g.rows) do
    if r.topic and r.id ~= win.sel and not topicRow then topicRow = r end
    if r.section and not sectionRow then sectionRow = r end
end
local function washed(r) for _, f in ipairs(fills) do if f.x == r.x and f.y == r.y and f.w == r.w and f.a == Z.T.hover.a then return true end end return false end
point(topicRow); frames(3)
check("GUIDE: a topic's row lights, with its help", washed(topicRow) and says(tr("UI_ZeD_Guide_HelpTopic", topicRow.topic.title)))
point(sectionRow); frames(3)
check("GUIDE: a section's row lights, with its help", washed(sectionRow) and says(tr("UI_ZeD_Guide_HelpFoldSection", sectionRow.section.title)))
-- the spoiler bar: a wash over its own fill, a press shows the numbers
Z.Guide.Rules.SurvivalGuide_treat_water_title = function()
    return { title = "World", cols = { "a", "b" }, rows = { { "x", "y" } }, notes = {}, spoiler = true }
end
Z.Guide._rulesC = {}
for _, t in ipairs(win.flat) do if t.titleKey == "SurvivalGuide_treat_water_title" then win:choose(t.id) end end
away(); frames(3)
local bar = win._g.spoilBars and win._g.spoilBars[1]
check("GUIDE: the spoiler bar is there", bar ~= nil)
if bar then
    local s3 = Z.T.surf3
    point(bar); frames(3)
    local under, over = false, false
    for _, f in ipairs(fills) do
        if f.x == bar.x and f.y == bar.y and f.w == bar.w then
            if f.r == s3.r and f.a == (s3.a or 1) then under = true elseif f.a == Z.T.hover.a then over = under end
        end
    end
    check("GUIDE: the bar keeps its fill and lights over it", under and over)
    down(); up(); frames(1)
    check("GUIDE: a press on it shows the numbers", not win._g.spoilBars)
end
-- let go over a window above this one: the game tells the guide nothing, its update sees the button is up
win:choose(first); frames(1)
point(foot("next")); down(); frames(3); away(); frames(3); mouse.down = false; win:update(); frame()
check("GUIDE: let go over a window above: not left pressed", win._down == nil and drawnAt(foot("next")).pressed ~= true)
point(foot("next")); up(); frames(1)
check("GUIDE: and a later release there does nothing", win.sel == first, win.sel)
point(foot("next")); down(); win:close()
check("GUIDE: closed with the button held: the press is over", win._down == nil)
mouse.down = false

-- ---------------------------------------------------------------- MESSAGES
local MS = Z.Messages
local ran, pressed = {}, {}
MS.add("Mod A", "mods", { k = "note", text = "The first note.", buttons = { { title = "No" }, { title = "Yes" } },
    prompt = { press = function(_, b) pressed[#pressed + 1] = b.title end } })
win = Z.MessagesWindow.open(0, "Mod A")
away(); frames(2)
check("MESSAGES: no error in the draw", #logs == 0 and win:isReallyVisible(), logs[1])
local function btn(n) return win._g.btns[n] end
check("MESSAGES: the note's two buttons", #win._g.btns == 2, #win._g.btns)
point(btn(2)); frames(3)
check("HELP: the mod's button lights and says whose it is", drawnAt(btn(2)).hover == true and not drawnAt(btn(1)).hover
    and says(tr("UI_ZeD_Msg_HelpCardButton", btn(2).label)))
down(); frames(2)
check("MESSAGES: held, drawn pressed, and it alone", drawnAt(btn(2)).pressed == true and drawnAt(btn(1)).pressed ~= true)
point(btn(1)); frames(2); up()
check("MESSAGES: pressed on Yes, let go on No: neither", #pressed == 0)

-- a message that comes between the press and the release: its card takes the place under the pointer
local second = MS.add("Mod A", "mods", { k = "note", text = "The first note.", buttons = { { title = "No" }, { title = "Yes" } },
    prompt = { press = function() pressed[#pressed + 1] = "the new note's" end } })
second.buttons = {}
frames(1)
second.buttons = { { title = "No" }, { title = "Yes" } }
table.remove(MS.sources["Mod A"].items, 1)
away(); frames(3)
point(btn(2)); frames(3); down(); frames(2)
table.insert(MS.sources["Mod A"].items, 1, second)
frames(3)
check("SHIFT: the new note's Yes is under the pointer", win:hitAt(win:getMouseX(), win:getMouseY()).btn.card.it == second)
check("SHIFT: it is not drawn pressed", drawnAt(btn(2)).pressed ~= true)
up(); frames(1)
check("SHIFT: the release answers neither note", #pressed == 0 and not second.done, pressed[1])
click(btn(2))
check("SHIFT: a click of its own answers the new note once", #pressed == 1 and pressed[1] == "the new note's" and second.done == true, pressed[1])
click(btn(2))
check("MESSAGES: a click on Yes runs the first note's own Yes", #pressed == 2 and pressed[2] == "Yes", pressed[2])

-- the band
check("MESSAGES: the pop-ups box is off", MS.popupsFor("Mod A") == false)
click(foot("popups"))
check("MESSAGES: a click on it switches it", MS.popupsFor("Mod A") == true)
MS.add("Mod B", "mods", { k = "notice", text = "Something." })
away(); frames(2)
check("MESSAGES: some unread", MS.unread() > 0, MS.unread())
point(foot("allread")); frames(3)
check("HELP: Mark all read", drawnAt(foot("allread")).hover == true and says(EN.UI_ZeD_Msg_HelpAllRead))
click(foot("allread"))
check("MESSAGES: a click on Mark all read", MS.unread() == 0, MS.unread())
point(foot("clear")); frames(3)
check("HELP: Delete", says(EN.UI_ZeD_Msg_HelpClear))
click(foot("clear"))
check("MESSAGES: Delete asks first", win.asking == true and MS.sources["Mod A"] ~= nil)
click(foot("askno"))
check("MESSAGES: Cancel keeps them", not win.asking and MS.sources["Mod A"] ~= nil)
click(foot("clear")); click(foot("askyes"))
check("MESSAGES: Delete, then Delete", MS.sources["Mod A"] == nil and MS.sources["Mod B"] ~= nil)
-- the source goes away under a held Delete: the release must not ask about the next one
MS.add("Mod C", "mods", { k = "notice", text = "Something." })
win:choose("Mod C"); away(); frames(2)
point(foot("clear")); down(); frames(2); MS.clear("Mod C"); frames(2); up(); frames(1)
check("SHIFT: a source gone while Delete is held: nothing", not win.asking and win.sel == "Mod B")

-- the source goes away while Delete asks: the question goes with it, never on to the next source
MS.add("Mod C", "mods", { k = "notice", text = "Something." })
win:choose("Mod C"); away(); frames(2)
click(foot("clear"))
check("SHIFT: Delete asks about Mod C", win.asking == true and win.sel == "Mod C")
MS.clear("Mod C"); frames(2)
check("SHIFT: gone while asked: no question about Mod B", not win.asking and foot("askyes") == nil and MS.sources["Mod B"] ~= nil)
-- let go over a window above this one
point(foot("allread")); down(); frames(3); away(); frames(3); mouse.down = false; win:update(); frame()
check("MESSAGES: let go over a window above: not left pressed", win._down == nil and drawnAt(foot("allread")).pressed ~= true)

-- a controller on a card's button: a note that comes in above does not take its place under A
pressed = {}
local function padNote(n) return MS.add("Mod P", "mods", { k = "note", text = "A note.", buttons = { { title = "Yes" } },
    prompt = { press = function() pressed[#pressed + 1] = n end } }) end
padNote("old"); win:choose("Mod P"); away(); frames(2)
env.ZeD.MessagesWindow.qaJoy = true; win:update()
win.zone = "cards"; win:grabCards(true); frames(1)
padNote("new"); frames(2)
check("PAD: the focus stays on the note it was on", win:padButton() ~= nil and win:padButton().card.it.prompt ~= nil and win.cardFocus == 2, win.cardFocus)
win:pressCard(win:padButton())
check("PAD: A answers that note", #pressed == 1 and pressed[1] == "old", pressed[1])
env.ZeD.MessagesWindow.qaJoy = nil; win.zone = "list"; win:grabCards(false); win:update()

-- another mod's own buttons, a notice of ZeD's, the game's choices
local act = { label = "More info", keep = true, run = function() ran[#ran + 1] = "act" end }
MS.notice("Mod D", "Hello.", { acts = { { label = "Hidden", shown = function() return false end, run = noop }, act } })
win:choose("Mod D"); away(); frames(2)
click(btn(1))
check("MESSAGES: another mod's button on its line", ran[1] == "act", ran[1])
MS.notice("Guide", "Read me.", { run = function() ran[#ran + 1] = "open" end })
win:choose("Guide"); away(); frames(2)
point(btn(1)); frames(3)
check("HELP: a notice of ZeD's own is not called the mod's", drawnAt(btn(1)).hover == true and not says(tr("UI_ZeD_Msg_HelpCardButton", btn(1).label)))
click(btn(1))
check("MESSAGES: a notice's Open", ran[2] == "open", ran[2])
local pads = MS.pad("c1", "Controller plugged in", "Which?", { { label = "Take over", run = function() ran[#ran + 1] = "pad"; return true end }, { label = "Join", run = noop } })
win:choose(tr("UI_ZeD_Pad_Source")); away(); frames(2)
click(btn(1))
check("MESSAGES: a controller's choice", ran[3] == "pad" and pads.done == true, ran[3])
win = Z.MessagesWindow.open(0)

-- errors: one that names its place, and ones that name none
MS.reportHeader = function() return "head" end
local ERRS = {}
env.getLuaDebuggerErrorCount = function() return #ERRS end
env.getLuaDebuggerErrors = function() return JL(ERRS) end
local function throw(s) ERRS[#ERRS + 1] = s; MS.readErrors() end
throw("java.lang.RuntimeException: attempted index\nLua((MOD:Broken)).go(One.lua:12)")
throw("java.lang.RuntimeException: attempted index\nLua((MOD:Broken)).go(Two.lua:34)")
win:choose("Broken"); away(); frames(2)
local function copyOf(file) for _, b in ipairs(win._g.btns) do if b.place and b.copy and b.place.file == file then return b end end end
local function show(b) if b.y + b.h > win._g.cardsArea.y + win._g.cardsArea.h then win.scroll = win.scroll + b.y + b.h - win._g.cardsArea.y - win._g.cardsArea.h + 10; frames(1) end end
click(btn(1))
check("MESSAGES: Copy all copies the report", has(clip, "Broken: 2 errors"), clip)
check("MESSAGES: and says Copied, the button as wide as it was", drawnAt(btn(1)).text == btn(1).label and btn(1).label == "Copied"
    and btn(1).w == Z.Molecules.buttonW(EN.UI_ZeD_Msg_CopyAll), btn(1).label)
check("HELP: a Copy", says(EN.UI_ZeD_Msg_HelpCopy))
clock.ms = clock.ms + 1600; frames(1)
check("MESSAGES: then its own words again", btn(1).label == EN.UI_ZeD_Msg_CopyAll, btn(1).label)
show(copyOf("One.lua"))
click(copyOf("One.lua"))
check("MESSAGES: a place's Copy copies that place", has(clip, "One.lua, line 12") and not has(clip, "Two.lua, line"), clip)
check("MESSAGES: that one alone says Copied", copyOf("One.lua").label == "Copied" and copyOf("Two.lua").label ~= "Copied")
-- a language whose Copied is much the longer word: the button has the room for it
Z.tr = function(k, ...) return k == "UI_ZeD_Msg_Copied" and "Skopiowano it" or tr(k, ...) end
frames(1)
check("MESSAGES: Copied fits in its button", copyOf("One.lua").label == "Skopiowano it"
    and copyOf("One.lua").w >= Z.TM:MeasureStringX(Z.T.fontF3, "Skopiowano it") + 12, copyOf("One.lua").label .. " " .. copyOf("One.lua").w)
Z.tr = tr; frames(1)
-- the same place throws again: its card goes to the top while the button is held
clip = nil; win.scroll = 0; clock.ms = clock.ms + 1600; away(); frames(2)
show(copyOf("One.lua"))
point(copyOf("One.lua")); down(); frames(2)
throw("java.lang.RuntimeException: attempted index\nLua((MOD:Broken)).go(Three.lua:56)")
frames(3); up(); frames(1)
check("SHIFT: an error from a new place while Copy is held: no other place is copied", clip == nil or has(clip, "One.lua, line 12"), clip)
-- the wheel while a Copy is held
clip = nil; win.scroll = 0; away(); frames(2)
point(copyOf("Three.lua")); show(copyOf("Three.lua")); point(copyOf("Three.lua")); down(); frames(1)
local gap = copyOf("Two.lua").y - copyOf("Three.lua").y
win.scroll = win.scroll + gap; frames(2)
up(); frames(1)
check("SHIFT: scrolled a card on with Copy held: the next card's Copy does nothing", clip == nil, clip)

-- kept errors that name no file: the same words each time, and past twelve the oldest is dropped
for i = 1, 12 do throw("java.lang.Exception: the same words") end
win:choose(tr("UI_ZeD_Msg_TheGame")); away(); frames(2)
check("MESSAGES: the kept errors, a Copy each", #win._g.btns == 13, #win._g.btns)
point(btn(2)); frames(3)
local lit = 0
for _, d in ipairs(drawn) do if d.hover then lit = lit + 1 end end
check("HELP: with the same words on every card, one Copy lights", lit == 1, lit)
down(); frames(2); throw("java.lang.Exception: the same words"); frames(2)
clip = nil; up(); frames(1)
check("SHIFT: a newer error over it, the oldest dropped: the release copies nothing", clip == nil, clip)
frames(2); click(btn(2))
check("MESSAGES: a kept error's Copy", has(clip, "the same words") and btn(2).label == "Copied")
lit = 0
for _, b in ipairs(win._g.btns) do if b.label == "Copied" then lit = lit + 1 end end
check("MESSAGES: one of them says Copied", lit == 1, lit)

-- under another window nothing lights
local covered = Z.Atoms.covered
Z.Atoms.covered = function() return true end
frames(3)
check("HELP: under another window nothing lights", not drawnAt(btn(2)).hover and not says(EN.UI_ZeD_Msg_HelpCopy))
Z.Atoms.covered = covered
frames(3)
check("HELP: and in the open it does", drawnAt(btn(2)).hover == true)
point(btn(2)); down(); win:close()
check("MESSAGES: closed with a button held: the press is over", win._down == nil)

for _, l in ipairs(logs) do print("logged once: " .. l) end
check("no draw failed", #logs == 0, logs[1])
print(string.format("click_across_frames_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
