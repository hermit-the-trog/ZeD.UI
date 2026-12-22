-- ZeDUI/tools/qa/form_card_click_sim.lua  (Dec 22 2026, Build; punch list 328, the sweep after click_across_frames_sim)
-- The form card asks its spec for the rows and the band again on every drawn frame, and the map's Sharing card and the
-- admin's Edit item card (ZeD_MpLeftovers.lua) make new tables each time: the row or button kept at the press was never
-- the one under the release, so the mouse did nothing on either. Loads the REAL files on stubs of the game (the English
-- texts, ZeD_Window and the drawing library included) and works both cards by onMouseDown, several prerenders and
-- updates, onMouseUp.
--   SHARE   each radio, each check, a player's box, Accept, Cancel; docked in the map's drawer and on its own
--   EDIT    a field takes the keyboard, the color swatch opens the picker, Save writes, Cancel does not
--   SHIFT   a player who comes or goes between the press and the release, a row that goes gray, the wheel: nothing the
--           press was not on
--   OFF     let go on another row, outside the card, over a window above it; closed while held
--   PAD     a player who comes or goes leaves the controller on the stop it was on, in view; A acts on that one
--   ESCAPE  the key hook's taker cancels player one's card and no other's; the color picker goes with its card
--   KEPT    a spec that keeps its tables (the survey's), and rows with no id, work as they did
-- Run from the repo root:  lua51 ZeDUI/tools/qa/form_card_click_sim.lua
-- (SIM_FORM=<file> loads another copy of ZeD_FormCard.lua: the one before the fix fails.)
-- It prints FAIL lines and a last line "form_card_click_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]form_card_click_sim%.lua$", "")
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
check("ZeD's English reads", EN.UI_ZeD_Map_ShareHelp ~= nil)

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
local core = J({ getScreenWidth = 1920, getScreenHeight = 1080, getOptionFontSize = 2, getOptionDoVideoEffects = false, getKey = 59,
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
    function P:isMouseOver()
        return mouse.x >= self.x and mouse.x < self.x + self.width and mouse.y >= self.y and mouse.y < self.y + self.height
    end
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
    getFileReader = noop, getFileWriter = noop,
    ZombRand = function() return 0 end, triggerEvent = noop, updateJoypadFocus = noop, setJoypadFocus = noop,
}
for _, n in ipairs({ "ISPanelJoypad", "ISPanel", "ISUIElement", "ISButton", "ISScrollBar", "ISToolTip", "ISRichTextPanel",
                     "ISCollapsableWindow", "ISTextEntryBox", "ZeD_SearchField" }) do base[n] = panelClass(n) end
base._G = env
setmetatable(env, { __index = base })

local C, SH = "42/media/lua/client/ZeD/", "42/media/lua/shared/ZeD/"
-- what the cards ask of the game: the text fields, the color picker, the item editor's own field list and save
for _, n in ipairs({ "ISPanelJoypad", "ISPanel", "ISCollapsableWindow" }) do
    base[n].addChild = function(self, k) k.parent = self; k._vis = true end
    base[n].addToUIManager = function(self) self._vis = true end
end
base.isClient = function() return true end
local Entry = base.ISTextEntryBox
function Entry:new(text, x, y, w, h)
    local o = { text = text, x = x, y = y, width = w, height = h, _vis = true, javaObject = {} }
    setmetatable(o, self); self.__index = self
    return o
end
function Entry:getInternalText() return self.text end
function Entry:focus() self.on = true end
function Entry:unfocus() self.on = false end
function Entry:isFocused() return self.on == true end
local pickers = 0
base.ColorInfo = { new = function() return { set = noop } end }
base.ISColorPickerHSB = panelClass("ISColorPickerHSB")
base.ISColorPickerHSB.addToUIManager = function() pickers = pickers + 1 end
local gone = 0
base.ISColorPickerHSB.removeSelf = function() gone = gone + 1 end
base.ISColorPickerHSB.titleBarHeight = function() return 16 end
base.ISItemEditPanel = { new = function(self, _, _, _, _, admin, item) return setmetatable({ admin = admin, item = item }, { __index = self }) end }
function base.ISItemEditPanel:initElements()
    self.elems = {
        { text = "Name", type = 2, funcGet = "getName", funcSet = "setName", editable = true },
        { text = "Weight", type = 1, funcGet = "getWeight", funcSet = "setWeight", editable = true },
        { text = "Color", type = 3, funcGet = "getColor", funcSet = "setColor", editable = true },
        { text = "Type", type = 2, funcGet = "getFullType", editable = false },
    }
end
function base.ISItemEditPanel:saveAll()
    for _, e in ipairs(self.usedElems) do
        if e.editable then self.item[e.funcSet](self.item, e.type == 3 and e.control.backgroundColor or e.control:getInternalText()) end
    end
end

for _, path in ipairs({ SH .. "Scale.lua", SH .. "Tokens.lua", SH .. "Tr.lua", SH .. "GameCompat.lua", C .. "ZeD_Surface.lua",
                        C .. "Atoms.lua", C .. "AtomExtensions.lua", C .. "Molecules.lua", C .. "SafeMode.lua", C .. "DrawTape.lua",
                        C .. "Organisms.lua", C .. "ZeD_FormCard.lua", C .. "ZeD_MpLeftovers.lua" }) do
    local file = ROOT .. path
    if path:find("FormCard") then file = os.getenv("SIM_FORM") or file end
    local src = readFile(file)
    if src or not path:find("DrawTape") then   -- (the tapes are 1.2's: a line without them has none)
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
if Z.DrawTape then Z.DrawTape.off = true end
Z.uiSound = noop
Z.Focus = Z.Focus or { mark = function() return false end }   -- (Settings.lua's own: how the mark looks)
local L, FC = Z.MpLeftovers, Z.FormCard

-- ---------------------------------------------------------------- the hand
local card
local function frame()
    clock.ms = clock.ms + 16
    said, fills = {}, {}
    card._zedOverlay = card._zedOverlay or card
    card:prerender(); card:render()
end
local function frames(n) for i = 1, n or 6 do if i % 3 == 1 then card:update() end; if not card._done then frame() end end end
local function at(id)
    for _, h in ipairs(card._hits or {}) do
        if (h.row and h.row.id == id) or (h.btn and h.btn.id == id) then return h end
    end
end
local function point(id)
    local h = at(id)
    check("there is a " .. id .. " to press", h ~= nil)
    if h then mouse.x, mouse.y = card.x + h.x + math.floor(h.w / 2), card.y + h.y + math.floor(h.h / 2) end
end
local function away() mouse.x, mouse.y = -50, -50 end
local function down() mouse.down = true; card:onMouseDown(card:getMouseX(), card:getMouseY()) end
local function up() mouse.down = false; card:onMouseUp(card:getMouseX(), card:getMouseY()) end
-- a click as a hand makes it: the press, six drawn frames, the release
local function click(id) point(id); frames(3); down(); frames(6); up(); frames(1) end
local function row(id) for _, r in ipairs(card._rows or {}) do if r.id == id then return r end end return {} end

-- ---------------------------------------------------------------- SHARE
local list = { { user = "ann" }, { user = "bob" }, { user = "cat" } }
Z.PausePlayers = { list = list }
base.getPlayer = function() return { getUsername = function() return "me" end } end
local function mark()
    return { canClientModify = function() return true end, isPrivate = function() return true end,
        getVisibleToPlayerCount = function() return 0 end, setSharing = function(self, t) self.set = t or "private" end }
end
local sym
local function share(mp, pad) sym = mark(); L.openSharing(mp, sym, pad); card = L.shareCard; frames(2) end
share(nil)
check("SHARE: the card is up, no error in the draw", card ~= nil and card:isVisible() and #logs == 0, logs[1])
local r1, b1 = row("all"), card._band.buttons[2]
frames(1)
check("SHARE: its rows and its band are new tables each frame", row("all") ~= r1 and card._band.buttons[2] ~= b1)
click("all")
check("SHARE: a click on Everyone picks it", row("all").on == true and not row("private").on)
click("p:bob")
check("SHARE: a gray player takes no click", row("p:bob").on == false)
click("other")
check("SHARE: a click on Others picks it", row("other").on == true)
click("faction"); click("safehouse"); click("p:bob"); click("p:cat"); click("p:cat")
check("SHARE: the boxes: Faction, Safehouse, Bob; Cat twice is off", row("faction").on and row("safehouse").on and row("p:bob").on and not row("p:cat").on
    and not row("p:ann").on)
click("done")
check("SHARE: Accept hands the choice to the mark and closes", card._done == true and type(sym.set) == "table" and sym.set.faction == true
    and sym.set.safehouse == true and table.concat(sym.set.players, ",") == "bob", type(sym.set))
share(nil); click("all"); click("cancel")
check("SHARE: Cancel closes, the mark as it was", card._done == true and sym.set == nil)
-- in the map's drawer
local drawer = base.ISPanel:new(0, 0, 900, 700); drawer:setVisible(true)
local map = base.ISPanel:new(100, 60, 700, 600); map:setVisible(true); map.parent = drawer
share(map)
check("SHARE: docked at the map's right edge", card.dockedIn == drawer and card.x + card.width == 800)
click("all"); click("done")
check("SHARE: docked, a click picks and Accept answers", card._done == true and type(sym.set) == "table" and sym.set.everyone == true)

-- ---------------------------------------------------------------- SHIFT
share(nil); click("other")
point("p:bob"); down(); frames(2)
table.insert(list, 1, { user = "al" }); frames(3)
local under = card:hitAt(card:getMouseX(), card:getMouseY())
check("SHIFT: a player came: another's box is under the pointer", under and under.row and under.row.id == "p:ann", under and under.row and under.row.id)
up(); frames(1)
check("SHIFT: the release turns on neither", not row("p:ann").on and not row("p:bob").on)
click("p:bob")
check("SHIFT: a click of its own turns on Bob", row("p:bob").on and not row("p:ann").on)
point("p:cat"); down(); frames(2); table.remove(list); frames(3); up(); frames(1)
check("SHIFT: the player pressed on left: nothing, and no error", card._done ~= true and not row("p:ann").on and #logs == 0)
-- Bob is still there under a moved place: let go over him where he is now
point("p:bob"); down(); frames(2); table.remove(list, 1); frames(2); point("p:bob"); up(); frames(1)
check("SHIFT: let go over the same player where he is now: his box", row("p:bob").on == false)
-- the row goes gray while it is held
point("p:ann"); down(); frames(2); card:pressRow(row("all")); frames(2); up(); frames(1)
check("SHIFT: the row went gray while held: nothing", not row("p:ann").on)

-- ---------------------------------------------------------------- OFF
point("private"); down(); frames(2); point("other"); frames(1); up(); frames(1)
check("OFF: pressed on Private, let go on Others: neither", row("all").on == true)
point("cancel"); down(); frames(2); point("done"); up()
check("OFF: pressed on Cancel, let go on Accept: neither", card._done ~= true and sym.set == nil)
point("done"); down(); frames(2); away(); mouse.down = false; card:onMouseUpOutside(0, 0); point("done"); up()
check("OFF: let go outside the card: over", card._done ~= true)
-- let go over a window above this one: the game tells the card nothing, its update sees the button is up
point("done"); down(); frames(4); away(); frames(3); mouse.down = false; frames(3)
check("OFF: let go over a window above: the press is over", card._down == nil)
point("done"); up()
check("OFF: and a later release there does nothing", card._done ~= true and sym.set == nil)
point("done"); down(); frames(2); card:cancel()
check("OFF: closed with the button held: the press is over", card._down == nil and sym.set == nil)
mouse.down = false; away()

-- ---------------------------------------------------------------- PAD
list = { { user = "ann" }, { user = "bob" }, { user = "cat" } }; Z.PausePlayers.list = list
base.Joypad = { AButton = 1, BButton = 2 }
share(nil); card:pressRow(row("other"))
FC.qaJoy = { player = 0 }; frames(2)
local function on() local f = card:focused(); return f and ((f.row and f.row.id) or (f.btn and f.btn.id)) end
local n = 0
while on() ~= "p:bob" and n < 20 do card:onJoypadDirDown(); n = n + 1 end
check("PAD: Down reaches Bob", on() == "p:bob", on())
table.insert(list, 1, { user = "al" }); frames(3)
check("PAD: a player came: still on Bob", on() == "p:bob", on())
card:onJoypadDown(1); frames(1)
check("PAD: A turns on Bob", row("p:bob").on and not row("p:ann").on)
card:onJoypadDirDown()
check("PAD: Down goes on from there", on() == "p:cat", on())
card:onJoypadDirDown()
check("PAD: and to the band", on() == "cancel", on())
table.remove(list, 1); frames(3)
check("PAD: a player left: on Cancel still, not Accept", on() == "cancel", on())
card:onJoypadDirRight()
check("PAD: Right to Accept", on() == "done", on())
while on() ~= "p:cat" do card:onJoypadDirUp() end
table.remove(list); frames(2)
check("PAD: the player it was on left: on the stop in its place", on() == "cancel", on())
-- a long list in a short card: many come in above him, and he is still in view
for i = 1, 6 do list[#list + 1] = { user = "p" .. i } end
card:cancel()
share(nil); card:pressRow(row("other")); frames(2)
n = 0
while on() ~= "p:bob" and n < 20 do card:onJoypadDirDown(); n = n + 1 end
for i = 1, 40 do table.insert(list, 1, { user = "new" .. i }) end
frames(3)
local r, v = row("p:bob"), card._view
check("PAD: forty came in above him: on Bob, and in view", on() == "p:bob" and card._maxScroll > 0 and r._y >= card._scroll and r._y + r._h <= card._scroll + v.h,
    tostring(on()) .. " " .. r._y .. " at " .. card._scroll)
-- and the wheel with a hand's press held: the row it was on is gone from under the pointer
FC.qaJoy = nil; frames(1); card._scroll = 0; frames(1)
point("private"); down(); frames(2); card:onMouseWheel(1); card:onMouseWheel(1); frames(2); up(); frames(1)
check("SHIFT: scrolled on with a row held: nothing", row("other").on == true and next(sym.set or {}) == nil)
card:cancel()

-- ---------------------------------------------------------------- EDIT
local function axe()
    return { name = "Axe", weight = 3, getName = function(s) return s.name end, setName = function(s, t) s.name = t end,
        getWeight = function(s) return s.weight end, setWeight = function(s, t) s.weight = tonumber(t) end,
        getColor = function() return { getRedFloat = function() return 0.5 end, getGreenFloat = function() return 0.5 end, getBlueFloat = function() return 0.5 end, getAlphaFloat = function() return 1 end } end,
        setColor = function(s) s.tinted = true end, getFullType = function() return "Base.Axe" end, getTex = noop, getDisplayName = function() return "Axe" end,
        getPlayer = noop }
end
local realOpen = FC.open
FC.open = function(spec) card = realOpen(spec); return card end
local it = axe()
check("EDIT: the card opens", L.openItemEditor({ getPlayerNum = function() return 0 end }, it) == true)
frames(2)
click("f1")
check("EDIT: a click on the name's field takes the keyboard", card._fields.f1:isFocused())
card._fields.f1.text = "Lucky axe"
click("f3")
check("EDIT: a click on the swatch opens the color picker", pickers == 1, pickers)
click("save")
check("EDIT: Save writes the name alone and closes", card._done == true and it.name == "Lucky axe" and it.weight == 3 and not it.tinted, it.name)
it = axe()
L.openItemEditor({ getPlayerNum = function() return 0 end }, it); frames(2)
card._fields.f1.text = "Lucky axe"
click("cancel")
check("EDIT: Cancel writes nothing and closes", card._done == true and it.name == "Axe")

-- ---------------------------------------------------------------- ESCAPE
local take = Z.EscapeTakers and Z.EscapeTakers.formCard or function() end
it = axe(); L.openItemEditor({ getPlayerNum = function() return 0 end }, it); frames(2)
card._fields.f1.text = "Lucky axe"
click("f3"); gone = 0
check("ESCAPE: the Edit item card is cancelled, its picker gone, nothing written", take() == true and card._done == true and gone == 1 and it.name == "Axe", gone)
check("ESCAPE: with no card left the key is the game's", not take())
share(nil); click("all")
check("ESCAPE: the Sharing card is cancelled, the mark as it was", take() == true and card._done == true and sym.set == nil)
share(map); drawer:setVisible(false); card.isReallyVisible = function() return drawer:isVisible() end
check("ESCAPE: not a card whose window is off the screen", not take() and card._done ~= true)
drawer:setVisible(true); card:cancel()
L.openItemEditor({ getPlayerNum = function() return 1 end }, axe()); frames(2)
check("ESCAPE: not another player's card", not take() and card._done ~= true)
card:cancel()

-- ---------------------------------------------------------------- KEPT
local hit = {}
local kept = { { k = "radio", id = "x", text = "X", run = function() hit[#hit + 1] = "x" end }, { k = "check", text = "no id", run = function() hit[#hit + 1] = "noid" end },
    { k = "check", text = "no id", run = function() hit[#hit + 1] = "noid2" end } }
local band = { buttons = { { id = "x", text = "Same id as the row", run = function() hit[#hit + 1] = "btn" end } } }
card = realOpen({ title = "T", rows = function() return kept end, band = function() return band end })
frames(2)
local function pressHit(a, b)
    local h, h2 = card._hits[a], card._hits[b]
    mouse.x, mouse.y = card.x + h.x + 5, card.y + h.y + 5; down(); frames(4)
    mouse.x, mouse.y = card.x + h2.x + 5, card.y + h2.y + 5; up(); frames(1)
end
pressHit(1, 1); pressHit(2, 2); pressHit(3, 3); pressHit(4, 4)
check("KEPT: kept tables answer, with an id or none", table.concat(hit, ",") == "x,noid,noid2,btn", table.concat(hit, ","))
hit = {}
pressHit(2, 3); pressHit(1, 4); pressHit(4, 1)
check("KEPT: two rows with no id are two; a row and a button of one id are two", #hit == 0, table.concat(hit, ","))

for _, l in ipairs(logs) do print("logged once: " .. l) end
check("no draw failed", #logs == 0, logs[1])
print(string.format("form_card_click_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
