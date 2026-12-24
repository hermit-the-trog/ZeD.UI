-- ZeDUI/tools/qa/line_on_button_sim.lua  (Dec 24 2026, Build): the 14 places where a line lay on a button (punch list
-- 351, the director's pick), with no game running.
-- Loads the mod's real files whole (the tabs, the cards, the main menu's windows, the server cards and three mods'
-- windows) and lets each place draw on a panel that writes down every line, button, tab, frame, surface and clip.
-- Each place is drawn at small and large text, at six sizes of the interface and with High Contrast's lines, and holds:
--   * no line lies on or against (0 dots clear) the edge of a button, a tab or a box where the place was mended
--   * a tab's foot, the scroll bar's foot and two tabs side by side share one line and not two
--   * what is kept keeps its line: a folded month (2), a role's part shut (13), Fishing's other heads (5), the other
--     player's offer (6), the head over the animals (11) and one line over Foraging's finds (4)
--   * nothing else moved: rows as tall and as far apart as before, places 3 and 14 lower by 2 and 4 units and no more
--   * a press (and a controller's stop) lands where the thing is drawn, and a list scrolls to its last row's foot
-- One file for both lines. On the code before the change each place fails by its own name.
-- Run it from the repo's root:  lua ZeDUI/tools/qa/line_on_button_sim.lua
-- ZEDQA_PLACE="place 9" looks at the places with those words in their name only.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]line_on_button_sim%.lua$", "")
local CLIENT, SHARED = ROOT .. "42/media/lua/client/ZeD/", ROOT .. "42/media/lua/shared/ZeD/"
local say = print
local checks, failed = 0, 0
local function check(what, ok, got)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        say("FAIL " .. what .. (got ~= nil and ("  (" .. tostring(got) .. ")") or ""))
    end
end
local function noop() end

-- ---------------------------------------------------------------------------
-- THE GAME, as far as these files ask it while they load and draw
-- ---------------------------------------------------------------------------
next = nil   -- (the game's Lua has none)
do
    -- (the game's string.char takes wide characters, the test language's letters; Lua 5.1's does not)
    local char = string.char
    string.char = function(...)
        local a = { ... }
        for i, v in ipairs(a) do if v > 255 then a[i] = 63 end end
        return char(unpack(a))
    end
end
local names = setmetatable({}, { __index = function(_, k) return k end })
UIFont, Capability, Perks, Keyboard, ItemTag, IsoFlagType, CharacterStat, CharacterTrait, MoodleType = names, names, names, names, names, names, names, names, names
function getTimestampMs() return 1000000 end
function getTimestamp() return 1000 end
function triggerEvent() end
function isClient() return true end
function isServer() return false end
function isMultiplayer() return true end
function isMouseButtonDown() return false end
function isKeyDown() return false end
function getMouseX() return -1 end
getMouseY = getMouseX
function getText(k) return k end
getTextOrNull = noop
function getTexture() return nil end
function getDebug() return false end
function instanceof(o, c) return type(o) == "table" and o._class == c end
function getCore() return { getOptionFontSizeReal = function() return 1 end, getScreenWidth = function() return 3840 end, getScreenHeight = function() return 2160 end, getKey = function() return 0 end } end
function getSoundManager() return { playUISound = noop } end
function getGameTime() return { getWorldAgeHours = function() return 270 end, getStartYear = function() return 1993 end, getStartMonth = function() return 6 end, getStartDay = function() return 8 end,
    getYear = function() return 1993 end, getMonth = function() return 6 end, getDay = function() return 20 end } end
Texture = setmetatable({}, { __index = function() return noop end })
Translator = { getLanguage = function() return { name = function() return "EN" end } end, getAvailableLanguage = noop }
Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; rawset(t, k, e); return e end })
LuaEventManager = { AddEvent = noop }
JoypadState, Joypad = { players = {} }, names
ISPanel = {}
ISUIElement = ISPanel
ISPanel.__index = ISPanel
function ISPanel:derive(name) local o = { Type = name }; o.__index = o; return setmetatable(o, self) end
function ISPanel:new(x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h, vis = true }, self) end
for _, m in ipairs({ "initialise", "instantiate", "createChildren", "update", "prerender", "render", "addChild", "removeChild", "setStencilRect", "clearStencilRect", "setMultipleLine", "setMaxLines", "setMaxTextLength", "setPlaceholderText", "setClearButton", "setOnlyNumbers",
    "drawTexture", "drawTextureScaled", "drawTextureScaledAspect", "drawTextureScaledAspect2", "drawText", "drawTextCentre", "drawTextRight", "suspendStencil", "resumeStencil", "focus", "unfocus", "setVisibleX", "setAnchorBottom", "setAnchorRight", "bringToTop" }) do ISPanel[m] = noop end
function ISPanel:setVisible(v) self.vis = v end
function ISPanel:isVisible() return self.vis end
function ISPanel:getX() return self.x end
function ISPanel:getY() return self.y end
function ISPanel:getWidth() return self.width end
function ISPanel:getHeight() return self.height end
function ISPanel:setX(v) self.x = v end
function ISPanel:setY(v) self.y = v end
function ISPanel:setWidth(v) self.width = v end
function ISPanel:setHeight(v) self.height = v end
function ISPanel:getMouseX() return -1 end
function ISPanel:getMouseY() return -1 end
function ISPanel:getAbsoluteX() return 0 end
function ISPanel:getAbsoluteY() return 0 end
function ISPanel:getText() return self.text or "" end
function ISPanel:getInternalText() return self.text or "" end
function ISPanel:setText(s) self.text = s end
function ISPanel:isFocused() return false end
function ISPanel:isMouseOver() return false end
ISTextEntryBox = ISPanel:derive("ISTextEntryBox")
function ISTextEntryBox:new(text, x, y, w, h) local o = ISPanel.new(self, x, y, w, h); o.text = text or ""; o.javaObject = setmetatable({}, { __index = function() return noop end }); return o end

-- (any other class of the game: an empty one, made when a file asks for it)
setmetatable(_G, { __index = function(t, k)
    if type(k) == "string" and string.find(k, "^IS%u") then local c = ISPanel:derive(k); rawset(t, k, c); return c end
    return nil
end })
BodyPartType, IsoDirections, CharacterProfession = names, names, names
MainScreen = ISPanel:derive("MainScreen")
function getTextManager() return { getFontHeight = function() return 16 end, MeasureStringX = function(_, _, s) return #tostring(s) * 8 end, MeasureStringY = function() return 16 end } end
local TABS = {}
ZeD_CharacterWindow = { addTab = function(def) TABS.server = def end }
ZeD_WorldWindow = { addTab = function(def) TABS.admin = def end }

ZeD = {}
ZeD.logOnce = function(k, e) check("nothing goes wrong while it draws: " .. tostring(k), false, e) end
ZeD.Scale = { root = function() return ZEDQA_ROOT or 1 end }
-- widths and heights from the font's own size, a little wider than its real average
local function fontPx(f)
    local T = ZeD.T
    if T and (f == T.fontF2) then return 13 * T.scale end
    if T and (f == T.fontF4) then return 15 * T.scale end
    if T and (f == T.fontF5) then return 9 * T.scale end
    return 11 * ((T and T.scale) or 1)
end
ZeD.TM = {
    MeasureStringX = function(_, f, str) return math.ceil(#tostring(str) * fontPx(f) * 0.6) end,
    MeasureStringY = function(_, f) return math.ceil(fontPx(f) * 1.3) end,
    getFontHeight = function(_, f) return math.ceil(fontPx(f) * 1.3) end,
}
ZeD.Help = { set = noop, take = noop, text = noop }
local LOADED = { ["ZeD/ZeD_CharacterWindow"] = true, ["ZeD/ZeD_WorldWindow"] = true, ["ZeD/ZeD_Surface"] = true, ["ZeD/Scale"] = true }
print = noop   -- (the files say that they loaded)
function require(name)
    if LOADED[name] or string.sub(name, 1, 4) ~= "ZeD/" then return end
    LOADED[name] = true
    local short = string.sub(name, 5) .. ".lua"
    local fn = loadfile(CLIENT .. short) or assert(loadfile(SHARED .. short))
    local ok, e = pcall(fn)
    if not ok then check(name .. " loads", false, e) end
end
require "ZeD/Tokens"
require "ZeD/Tr"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
local A, M = ZeD.Atoms, ZeD.Molecules

-- a whole file of the mod, and the named local functions of it
local function whole(file, locals, env)
    local h = assert(io.open(CLIENT .. file, "rb"), file)
    local src = string.gsub(h:read("*a"), "\r\n", "\n")
    h:close()
    src = string.gsub(src, "\nreturn [^\n]*%s*$", "\n")
    local out = {}
    for i, n in ipairs(locals or {}) do out[i] = n .. " = " .. n end
    local fn = assert(loadstring(src .. "\nreturn { " .. table.concat(out, ", ") .. " }", "@" .. file))
    if env then setfenv(fn, setmetatable(env, { __index = _G })) end
    return fn()
end

-- ---------------------------------------------------------------------------
-- THE PANEL, and what is written down of a drawing: each level line (a divider, or a rect as thin as one), each button
-- and tab with the rect it is drawn at, each frame and each surface. A button's or tab's own edges are no lines.
-- ---------------------------------------------------------------------------
local lines, boxes, fills, frames, bars, clips, sides
local quiet, order = 0, 0
local function clear() lines, boxes, fills, frames, bars, clips, sides, quiet, order = {}, {}, {}, {}, {}, {}, {}, 0, 0 end
clear()
local function nextN() order = order + 1; return order end
local clipNow
local function put(list, it) it.n, it.clip = nextN(), clipNow; list[#list + 1] = it; return it end
local function newPanel(w, h)
    local p = ISPanel.new(ISPanel, 0, 0, w, h)
    p._specs, p._hits, p.scroll, p.dscroll, p.hits, p.ZEDQA = {}, {}, 0, 0, {}, true
    function p:drawRect(x, y, ww, hh, a)
        assert(type(x) == "number" and type(y) == "number" and type(ww) == "number" and type(hh) == "number", "drawRect args")
        if ww <= ZeD.T.line(2) and hh > ZeD.T.px(12) then sides[#sides + 1] = { x = x, y = y, w = ww, h = hh, a = a } end   -- (upright lines, a tab's own too)
        if quiet > 0 or (a or 1) <= 0 then return end
        if hh <= ZeD.T.line(2) and ww > ZeD.T.px(12) then put(lines, { x = x, y = y, w = ww, h = hh })
        elseif hh > ZeD.T.line(2) and ww > ZeD.T.line(2) then put(fills, { x = x, y = y, w = ww, h = hh }) end
    end
    function p:drawRectBorder(x, y, ww, hh) if quiet == 0 then put(frames, { x = x, y = y, w = ww, h = hh, t = 1 }) end end
    function p:setStencilRect(x, y, ww, hh) clipNow = { x = x, y = y, w = ww, h = hh }; clips[#clips + 1] = clipNow end
    function p:clearStencilRect() clipNow = nil end
    return p
end
ZeD.Surface = { fill = function(_, x, y, w, h, key) if quiet == 0 then put(fills, { x = x, y = y, w = w, h = h, key = key, surf = true }) end end, drawBody = noop, windowOf = noop, clip = noop, claim = noop, claimAt = noop }
ZeD.Focus = { mark = function(_, x, y, w, h) MARK = { x = x, y = y, w = w, h = h }; return false end }
-- the real function, its drawing written down as one thing
local function whole1(tbl, name, list, what)
    local real = tbl[name]
    if not real then return end
    tbl[name] = function(panel, x, y, ...)
        quiet = quiet + 1
        local a, b, c, d = real(panel, x, y, ...)
        quiet = quiet - 1
        if quiet == 0 then what(panel, x, y, { a, b, c, d }, ...) end
        return a, b, c, d
    end
end
whole1(M, "drawButton", boxes, function(_, x, y, r, w, h, text) put(boxes, { x = r[1], y = r[2], w = r[3], h = r[4], text = text }) end)
whole1(M, "drawIconButton", boxes, function(_, x, y, r, size) local sz = size or ZeD.T.buttonH; put(boxes, { x = x, y = y, w = sz, h = sz, text = "icon" }) end)
whole1(M, "drawTab", boxes, function(_, x, y, r, text, active) put(boxes, { x = x, y = y, w = r[1], h = ZeD.T.tabH, text = text, tab = true, open = active or false }) end)
whole1(A, "frame", frames, function(_, x, y, r, w, h, c, al, t) put(frames, { x = x, y = y, w = w, h = h, t = t or ZeD.T.hair }) end)
whole1(A, "drawTriangleDown", fills, noop)
whole1(A, "drawTriangleRight", fills, noop)
whole1(A, "drawStatusDot", fills, noop)

-- ---------------------------------------------------------------------------
-- THE JUDGING
-- ---------------------------------------------------------------------------
local PLACE, AT = "", ""   -- (the place's name, the size it is drawn at)
local function here(what, ok, got) check(PLACE .. ": " .. what .. AT, ok, got) end
local function over(a, b) return a.x < b.x + b.w - 2 and b.x < a.x + a.w - 2 end   -- (their sides: one stands over the other)
-- the dots free between a line and a box's top and foot; 0 or less: on it, or against it
local function gap(l, b)
    if l.y + l.h <= b.y then return b.y - l.y - l.h end
    if l.y >= b.y + b.h then return l.y - b.y - b.h end
    return -1
end
local function near(b, ls)
    local least, at
    for _, l in ipairs(ls or lines) do
        if over(l, b) then
            local g = gap(l, b)
            if not least or g < least then least, at = g, l end
        end
    end
    return least, at
end
-- no line on or against any of these boxes (skip: a line that is the box's own place to stand, the foot under a row of tabs)
local function clearAll(what, bs, ls)
    here(what .. ": there is something to look at", #bs > 0)
    local worst, name
    for _, b in ipairs(bs) do
        local g = near(b, ls)
        if g and (not worst or g < worst) then worst, name = g, b.text end
    end
    here(what .. ": no line on it or against it", worst == nil or worst > 0, tostring(name) .. " " .. tostring(worst))
    return worst
end
local function linesIn(y0, y1, ls) local out = {} for _, l in ipairs(ls or lines) do if l.y + l.h > y0 and l.y < y1 then out[#out + 1] = l end end return out end
local function byText(s) for _, b in ipairs(boxes) do if b.text == s then return b end end end
local function same(what, got, want) here(what, got == want, tostring(got) .. " for " .. tostring(want)) end

-- ---------------------------------------------------------------------------
-- THE FILES
-- ---------------------------------------------------------------------------
whole("RadioTab.lua")
local J = whole("JournalTab.lua", { "drawHeader", "renderJournal" })
local AN = whole("AnimalsTab.lua", { "drawSubmodeStrip", "drawZoneRosterHead" })
local FO = whole("ForagingTab.lua", { "drawFindsHeader", "drawDisclosure", "drawStatGrid", "drawSubHeader" })
-- what the tab hands drawFindsHeader for the line over it, from its own call
local FO_OPEN
do
    local h = assert(io.open(CLIENT .. "ForagingTab.lua", "rb"))
    local call = h:read("*a"):match("curY = curY %+ drawFindsHeader%(panel, x, curY, cw, ([^\r\n]*)%)\r?\n")
    h:close()
    FO_OPEN = assert(loadstring("local win = ... return " .. assert(call)))
end
local FI = whole("FishingTab.lua", { "drawItem" })
local function field() local e = ISTextEntryBox:new("", 0, 0, 10, 10); e._zed = true; return e end

local PLACES = {}
local function place(name, fn) PLACES[#PLACES + 1] = { name, fn } end

place("place 1, the Journal's page tabs", function(T, px)
    local panel = newPanel(px(420), px(700))
    local win = { _playerObj = {}, _journalSubTab = 1 }
    win._journalSearch = field()
    local h = J.drawHeader(panel, win, 0, 0, px(420))
    local tabs, hdr = {}, M.getTabHeaderH()
    for _, b in ipairs(boxes) do if b.tab then tabs[#tabs + 1] = b end end
    here("the pages are there", #tabs >= 4, #tabs)
    here("no line runs over the tabs", #linesIn(hdr - px(3), hdr + 1) == 0, #linesIn(hdr - px(3), hdr + 1))
    local foot = {}
    for _, l in ipairs(lines) do if l.y ~= hdr + T.tabH - T.hair then foot[#foot + 1] = l end end   -- (the line the tabs stand on)
    clearAll("the tabs' tops", tabs, foot)
    same("the head is as tall as before", h, hdr + T.tabH)
    for _, b in ipairs(tabs) do if b.y ~= hdr then here("a tab is where it was", false, b.y - hdr) end end
    for i, z in ipairs(win._journalTabZones) do here("a press lands on tab " .. i, z.x == tabs[i].x and z.y == tabs[i].y and z.w == tabs[i].w and z.h == T.tabH) end
    for _, b in ipairs(tabs) do if b.open then for _, l in ipairs(linesIn(b.y + T.tabH - T.hair, b.y + T.tabH)) do here("no line through the open tab's foot", not over(l, b)) end end end
end)

place("place 3, the Ranch and Butcher tabs", function(T, px)
    local y, w = px(40), px(420)
    local panel = newPanel(w, px(700))
    local win = { _playerObj = {} }
    A.drawDividerH(panel, 0, y - T.hair, w, true)   -- (the title's line)
    local h = AN.drawSubmodeStrip(panel, win, 0, y, w)
    here("two tabs", #boxes == 2, #boxes)
    clearAll("the tabs' tops", boxes, { lines[1] })
    for _, b in ipairs(boxes) do same("a tab stands 2 units lower and no more", b.y, y + px(2)) end
    same("the page under them does not move", h, T.tabH)
    for i, z in ipairs(win._animalsSubmodeZones) do here("a press lands on tab " .. i, z.x == boxes[i].x and z.y == boxes[i].y and z.w == boxes[i].w and z.h == boxes[i].h) end
    local page = y + h + px(4)
    for i = 2, #lines do
        same("the strip's line is the tabs' foot", lines[i].y, boxes[1].y + T.tabH - T.hair)
        here("the strip's line is clear of the page", lines[i].y + lines[i].h < page, page - lines[i].y - lines[i].h)
        for _, b in ipairs(boxes) do if b.open then here("no line through the open tab's foot", not over(lines[i], { x = b.x + 2, w = b.w - 4 })) end end
    end
end)

place("place 11, the ? key over the animals", function(T, px)
    local y, w = px(40), px(420)
    local panel = newPanel(w, px(700))
    local win = { _playerObj = {}, _animalsZoneState = { sortMode = "name", scrollY = 0 } }
    ZeD.WorldRoutes = { zoneHelp = noop }
    A.drawDividerH(panel, 0, y - T.hair, w, false)   -- (the last trough row's line)
    AN.drawZoneRosterHead(panel, win, 0, y, w, T.buttonH, 3, false)
    local q, sort
    for _, b in ipairs(boxes) do if b.text == "icon" then q = b else sort = b end end
    here("? and Sort are there", q and sort)
    here("? is as tall as Sort, side by side", q.h == sort.h and q.y == sort.y, tostring(q.h) .. " " .. tostring(sort.h) .. ", " .. tostring(q.y - sort.y))
    here("? stands 6 units before Sort", sort.x - q.x - q.w == px(6), sort.x - q.x - q.w)
    clearAll("? and Sort", boxes)
    local foot
    for _, l in ipairs(lines) do if l.y == y + T.buttonH - T.hair then foot = l end end
    here("the head keeps its line, as pictured", foot ~= nil and foot.w == w)
    local z = win._animalsZoneHelpZone
    here("a press lands on it", z and z.x == q.x and z.y == q.y and z.w == q.w and z.h == q.h)
end)

place("place 4, the line over Foraging's finds", function(T, px)
    local w, y = px(420), px(100)
    for _, state in ipairs({ "folded", "open", "open, no modifiers" }) do
        local open = state ~= "folded"
        clear()
        local panel = newPanel(w, px(700))
        local win = { _moreDetailOpen = open, _frameModifiers = state == "open" and { 1, 2, 3, 4 } or {} }
        local h = FO.drawDisclosure(panel, win, 0, y, w)
        local under = y + h
        if state == "open, no modifiers" then under = under + FO.drawSubHeader(panel, 0, under, w, "Modifiers", "0%")
        elseif open then
            under = under + FO.drawStatGrid(panel, 0, under, w, { { label = "a", value = "1" }, { label = "b", value = "2" }, { label = "c", value = "3" }, { label = "d", value = "4" } })
        end
        local hh = FO.drawFindsHeader(panel, 0, under, w, FO_OPEN(win))
        local at = under - T.line(2)
        -- what is seen where More detail (or its grid) meets the finds: which rows of dots a line still shows on
        local seen, first, last = 0, nil, nil
        for r = at, under + T.line(3) do
            local on = false
            for k = 1, order do
                for _, l in ipairs(lines) do if l.n == k and r >= l.y and r < l.y + l.h and l.w > w * 0.9 then on = true end end
                for _, f in ipairs(fills) do if f.n == k and r >= f.y and r < f.y + f.h then on = false end end
            end
            if on then seen = seen + 1; first = first or r; last = r end
        end
        local what = "More detail " .. state
        here(what .. ": one line there, as thick as a line is", seen == T.line(T.borderW) and last - first + 1 == seen, seen .. " dots")
        same(what .. ": the finds' head is as tall as before", hh, T.sortBarH)
        here(what .. ": the head keeps the line under it", #linesIn(under + hh - px(1), under + hh) > 0)
    end
end)

place("place 5, the Trophy wall key", function(T, px)
    local w, y = px(420), px(100)
    local function head(it)
        clear()
        local st = { hits = {} }
        FI.drawItem(newPanel(w, px(700)), {}, st, {}, it, 0, y, w, nil, nil)
        return st.hits
    end
    local hits = head({ k = "head", text = "Log", wall = true, count = 3, right = "2 of 3", h = px(20) })
    here("the key is there", #boxes == 1, #boxes)
    clearAll("the key", boxes)
    here("no line under the log's head", #lines == 0, #lines)
    here("the key stands in the head as before", boxes[1].h == T.buttonH - px(4) and boxes[1].y == y + math.floor((px(20) - boxes[1].h) / 2), boxes[1].y - y)
    here("a press lands on it", hits[1].x == boxes[1].x and hits[1].y == boxes[1].y and hits[1].w == boxes[1].w and hits[1].h == boxes[1].h)
    for _, n in ipairs({ "Bait", "This trip", "No bait" }) do
        head({ k = "head", text = n, right = "3", h = px(20) })
        here("the head " .. n .. " keeps its line", #lines == 1 and lines[1].y == y + px(20) - T.hair and lines[1].w == w, #lines)
    end
    head({ k = "fold", text = "More", right = "", open = false, h = px(20) })
    here("the head More keeps its line", #lines == 1, #lines)
end)

local function bar() return { scrollPos = 0, setBarSize = noop, setScrollPos = noop, draw = noop, handleMouseDown = noop } end

place("place 2, the X of a month's first entry", function(T, px)
    local w, y = px(420), 0
    ZeD.JournalTab.gatherData = function()
        return { totalKills = 0, fireKills = 0, carKills = 0, explosionKills = 0, weaponCats = {}, journalEntries = {
            { year = 1993, month = 6, day = 8, hour = 9, minute = 5, text = "One", survivalDay = 1 }, { year = 1993, month = 6, day = 9, hour = 9, minute = 5, text = "Two", survivalDay = 2 },
            { year = 1993, month = 7, day = 9, hour = 9, minute = 5, text = "Three", survivalDay = 30 } } }
    end
    ZeD.JournalReaders.intoShown = function() return false end
    ZeD.JournalTab._measureJournalContent = function() return px(100) end
    ZeD.CraftingCore.due = function() return true end
    local function draw(shut)
        clear()
        local win = { _playerObj = {}, _journalScroll = bar(), _journalGroupCollapsed = shut, _journalInput = field() }
        J.renderJournal(newPanel(w, px(700)), win, 0, y, w, px(700))
        return win
    end
    local win = draw({})
    local xs = {}
    for _, b in ipairs(boxes) do if b.text == "icon" then xs[#xs + 1] = b end end
    here("three entries, three X", #xs == 3, #xs)
    clearAll("every X", xs)
    here("two months", #win._journalGroupZones == 2)
    for i, g in ipairs(win._journalGroupZones) do
        here("open: no line under month " .. i, #linesIn(g.y + 1, g.y + px(15) + px(1)) == 0, #linesIn(g.y + 1, g.y + px(15) + px(1)))
    end
    -- (an entry's own X: in the middle of its date's row, which starts where the month ends)
    local headH = win._journalDeleteZones[1].y - (win._journalGroupZones[1].y + px(15))
    here("the first X stands under the month's row", xs[1].y >= win._journalGroupZones[1].y + px(15) and headH <= px(1), headH)
    for i, z in ipairs(win._journalDeleteZones) do here("a press lands on X " .. i, z.x == xs[i].x and z.y == xs[i].y and z.w == xs[i].w and z.h == xs[i].h) end
    local groups = {}
    for i, g in ipairs(win._journalGroupZones) do groups[i] = g.id end
    win = draw({ [groups[1]] = true, [groups[2]] = true })
    here("folded: no entry", #win._journalDeleteZones == 0)
    for i, g in ipairs(win._journalGroupZones) do
        here("folded: month " .. i .. " keeps its line", #linesIn(g.y + px(15) - T.hair, g.y + px(15)) == 1, #linesIn(g.y + px(15) - T.hair, g.y + px(15)))
    end
    win = draw({ [groups[1]] = true })
    here("one of each: the folded one has its line, the open one none",
        #linesIn(win._journalGroupZones[1].y + 1, win._journalGroupZones[1].y + px(15)) == 1 and #linesIn(win._journalGroupZones[2].y + T.hair, win._journalGroupZones[2].y + px(15) + 1) == 0)
end)

local OC = whole("ObjectCards.lua")
require "ZeD/ObjectCards"
local UI = ZeD.ObjectCards.ui
local TROUGH = whole("ObjectCardTrough.lua", { "pickWithAll" })
local FARM = whole("ObjectCardFarm.lua", { "def" })
local TRADE = whole("ObjectCardTrade.lua", { "groupRow", "offerRow" })
local COOK = whole("CookingTab.lua", { "renderDish" })
whole("StationGeneral.lua")
whole("StationMachine.lua")
local function card(w, h)
    local c = newPanel(w, h)
    c._zones = {}
    function c:zone(z) self._zones[#self._zones + 1] = z end
    function c:focusOf() return nil end
    return c
end
-- the rows of a card, one under the other: no line under or over any button, the buttons where they were, a press on each
local function rowsAsPictured(what, c, y0, rowH, perRow, bh, T, px)
    clearAll(what, boxes)
    here(what .. ": no line between the rows", #lines == 0, #lines)
    for i, b in ipairs(boxes) do
        local row = math.floor((i - 1) / perRow)
        if b.h ~= bh or b.y ~= y0 + row * rowH + math.floor((rowH - bh) / 2) then here(what .. ": button " .. i .. " is where it was", false, b.y - y0 - row * rowH) end
    end
    local hit = 0
    for _, z in ipairs(c._zones) do for _, b in ipairs(boxes) do if z.x == b.x and z.y == b.y and z.w == b.w and z.h == b.h then hit = hit + 1 end end end
    here(what .. ": a press lands on every button", hit == #boxes, hit .. " of " .. #boxes)
end

place("place 6, a card's rows with a button", function(T, px)
    local w, rowH, bh = px(420), math.max(px(26), T.buttonH), T.buttonH - px(4)
    local c, y = card(w, px(700)), px(50)
    for i = 1, 4 do y = y + UI.pick(c, 0, y, w, { name = "Thing " .. i, where = "Backpack", tag = "tag", gain = "+2", button = "Add", fid = "p" .. i, enabled = i ~= 3 }) end
    rowsAsPictured("campfire, plot, hook, trade", c, px(50), rowH, 1, bh, T, px)
    same("four rows are as tall as before", y, px(50) + 4 * rowH)

    clear(); c, y = card(w, px(700)), px(50)
    for i = 1, 3 do y = y + TROUGH.pickWithAll(c, 0, y, w, { name = "Thing " .. i, button = "Add", fid = "p" .. i }, "All", "a" .. i, "h", noop, true) end
    here("trough: two buttons a row", #boxes == 6, #boxes)
    rowsAsPictured("trough, Add and All", c, px(50), rowH, 2, bh, T, px)
    clear(); c = card(w, px(700))
    TROUGH.pickWithAll(c, 0, px(50), w, { name = "One", button = "Add", fid = "p" }, "All", "a", "h", noop, false)
    rowsAsPictured("trough, one of a kind", c, px(50), rowH, 1, bh, T, px)

    clear(); c, y = card(w, px(700)), px(50)
    local s = { isOffered = noop, addItem = noop, rebuild = noop, addGroup = noop, isBlocked = noop }
    local item = { getTex = noop, getName = function() return "Nails" end, getID = function() return 7 end }
    for i = 1, 3 do y = y + TRADE.groupRow(c, 0, y, w, s, { items = { item, item }, name = "g" .. i, label = "Nails" }, nil) end
    here("trade: two buttons a row", #boxes == 6, #boxes)
    rowsAsPictured("trade, Add and Add all", c, px(50), rowH, 2, bh, T, px)
    clear(); c, y = card(w, px(700)), px(50)
    y = y + TRADE.offerRow(c, 0, y, w, s, item, true)
    rowsAsPictured("trade, your offer", c, px(50), rowH, 1, bh, T, px)
    clear(); c = card(w, px(700))
    TRADE.offerRow(c, 0, px(50), w, s, item, false)
    here("trade, the other player's offer has no button and keeps its lines", #lines == 1 and #boxes == 0, #lines)

    -- the farm plot's pests
    clear(); c = card(w, px(700))
    ZeD.Disclose = { setting = function() return "less" end }
    local pests = {}
    for i = 1, 4 do pests[i] = { def = { label = "Pest" .. i, sprayName = "s" }, lvl = 1, spray = (i ~= 3) and {} or nil } end
    local plot = { d = { alive = true, skill = 10, name = "Carrots", pests = pests, water_src = {}, seeds = {}, water = 50, waterNeeded = 40, firstStage = true, phase = 1 }, pestsVisible = true, key = "k", treat = noop,
        obj = { getIsoObject = noop, updateFromIsoObject = noop } }
    c.entry = { list = { plot }, t = plot }
    FARM.def.body(c, 0, px(50), w, plot, {})
    here("farm plot: three Treat buttons", #boxes == 3, #boxes)
    local top, foot = boxes[1].y - px(2), boxes[3].y + boxes[3].h + px(2)
    clearAll("farm plot, Treat", boxes)
    here("farm plot: no line between the pests", #linesIn(top + px(3), foot + 1) == 0, #linesIn(top + px(3), foot + 1))
    here("farm plot: the pests' rows are as tall as before", boxes[2].y - boxes[1].y == math.max(px(24), T.buttonH) and boxes[3].y - boxes[2].y == 2 * math.max(px(24), T.buttonH), boxes[2].y - boxes[1].y)
    here("farm plot: the heads keep their lines", #lines >= 2, #lines)
end)

place("place 6, Cooking's Use ... instead", function(T, px)
    local w, h = px(420), px(500)
    getEvolvedRecipes = noop
    local recipe = { getMaxItems = function() return 6 end, isResultItem = function() return false end, isCookable = function() return false end }
    local pot = {}
    local function g(key, kind, n) return { key = key, ft = key, kind = kind, name = key, base = key, n = n, rank = 1 } end
    local list = { g("Carrot", "veg", 3), g("Potato", "veg", 2), g("Leek", "veg", 0), g("Beans", "veg", 0) }
    local byKey = {}
    for _, e in ipairs(list) do byKey[e.key] = e end
    local s = { dish = "stew", bases = { stew = { { ok = true, name = "Pot", item = pot, recipe = recipe } } }, baseIdx = 1, scanAt = 1, dishScroll = 0, zones = {}, byId = {}, qty = 1,
        plan = { { ft = "Leek", key = "Leek", name = "Leek" }, { ft = "Beans", key = "Beans", name = "Beans" }, { ft = "Carrot", key = "Carrot", name = "Carrot" } } }
    s.ingCache = { item = pot, recipe = recipe, at = 1, hasIng = true, list = list, byKey = byKey, byFt = byKey }
    ZeD.CookingTab.dishHunger = function() return 0 end
    COOK.renderDish(newPanel(w, h), {}, s, 0, 0, w, h, { getPerkLevel = function() return 5 end }, nil)
    here("two keys", #boxes == 2, #boxes)
    clearAll("the keys", boxes)
    here("only the heading has a line", #lines == 1, #lines)
    same("the rows are as far apart as before", boxes[2].y - boxes[1].y, px(24))
end)

place("place 6, a machine from another mod", function(T, px)
    local ST = ZeD.Stations
    ST.renderViewHeader, ST.focusedId, ST.followFocus, ST.drawDropdownFor = function() return px(40) end, noop, noop, noop
    ZeD.Refresh.due = function(_, _, _, force) return force and true or false end
    local w, h = px(420), px(900)
    local function g(t) return { type = t, name = t, items = { {}, {} } } end
    local d = { res = { { kind = "item", io = "in", res = {}, items = { g("Log"), g("Plank") }, n = 4, cap = 10 }, { kind = "fluid", io = "out", res = {}, n = 1, cap = 5 } }, bag = { g("Axe"), g("Saw") } }
    ZeD.StationGeneral.render(newPanel(w, h), { _playerObj = {} }, 0, 0, w, h, { zones = {}, scroll = bar() }, { _gd = d })
    here("two Take, two Add", #boxes == 4, #boxes)
    clearAll("Take and Add", boxes)
    here("no line on the page", #lines == 0, #lines)
    same("the rows are as far apart as before", boxes[2].y - boxes[1].y, boxes[4].y - boxes[3].y)
end)

place("place 10, the drying rack's Add", function(T, px)
    local ST = ZeD.Stations
    ST.renderViewHeader, ST.focusedId, ST.followFocus, ST.drawDropdownFor = function() return px(40) end, noop, noop, noop
    ZeD.Refresh.due = function(_, _, _, force) return force and true or false end
    local w, h = px(420), px(1200)
    local function g(t) return { type = t, name = t, items = { {}, {} } } end
    local d = { cap = 6, drying = {}, waiting = {}, outputs = { { item = {} } }, bag = { g("Tobacco"), g("Herb"), g("Hide"), g("Meat") } }
    local state = { zones = {}, scroll = bar() }
    ZeD.StationMachine.render(newPanel(w, h), { _playerObj = {} }, 0, 0, w, h, state, { _md = d })
    local adds = {}
    for _, b in ipairs(boxes) do if b.text == ZeD.tr("UI_ZeD_Machine_Add") then adds[#adds + 1] = b end end
    here("four Add", #adds == 4, #adds)
    clearAll("Add", adds)
    here("no line between the rows", #linesIn(adds[1].y - px(1), adds[4].y + adds[4].h + px(4)) == 0, #linesIn(adds[1].y - px(1), adds[4].y + adds[4].h + px(4)))
    for i = 2, 4 do same("row " .. i .. " is as far down as before", adds[i].y - adds[i - 1].y, adds[2].y - adds[1].y) end
    local n = 0
    for _, z in ipairs(state.zones) do if z.type == "mAdd" then n = n + 1; here("a press lands on Add " .. n, z.x == adds[n].x and z.y == adds[n].y and z.w == adds[n].w and z.h == adds[n].h) end end
end)

-- (two sums of rounded units may end one row of dots apart, before the change as after it)
local function about(a, b) return math.abs(a - b) <= 1 end

local MAPS = whole("MapsTab.lua", { "renderMapToolbar" })
place("place 7, the box for a map's note", function(T, px)
    local w, y = px(420), px(40)
    local win = { _playerObj = { hasTrait = function() return false end, getModData = function() return {} end, getInventory = function() return nil end }, _mapActiveTool = "text", _mapTextEntry = field() }
    ZeD.MapsTabExt.drawRows = function() return 0 end
    local panel = newPanel(w, px(700))
    local h = MAPS.renderMapToolbar(panel, win, 0, y, w)
    local te, strip = win._mapTextEntry, y + T.stripH
    same("the strip is as tall as before", h, T.stripH + px(24))
    local box = { x = te.x, y = te.y, w = te.width, h = te.height, text = "the note's box" }
    A.drawDividerH(panel, 0, y + h, w, true)   -- (the line between the tools and the map: _drawMapPane)
    here("no line over the box", #linesIn(strip - px(1), te.y + 1) == 0, #linesIn(strip - px(1), te.y + 1))
    clearAll("the box", { box })
    same("the box is 1 unit under the strip's top", te.y - strip, px(1))
    same("the box is as tall as before", te.height, px(24) - px(4))
    here("the box is 2 units or more clear of the map's line", y + h - te.y - te.height >= px(3) - 1, y + h - te.y - te.height)
    here("the strip has its shade", (function() for _, f in ipairs(fills) do if f.key == "surf2" and f.y == strip and f.h == px(24) and f.w == w then return true end end end)())
    win._mapActiveTool = nil
    same("the note put down: the strip is gone", MAPS.renderMapToolbar(panel, win, 0, y, w), T.stripH)
    here("and its box", te.vis == false)
end)

-- the main menu's windows: a window of the real class, drawn on the recording panel
whole("ZeD_MainMenuMods.lua")
whole("ZeD_MainMenuJoin.lua")
whole("ZeD_MainMenuDescEdit.lua")
whole("ZeD_MainMenuMail.lua")
whole("ZeD_MainMenuOptions.lua")
local MM = ZeD.MainMenu
local function window(class, w, h, more)
    local p = newPanel(w, h)
    p.kind = "k"
    for k, v in pairs(more or {}) do p[k] = v end
    return setmetatable(p, { __index = class })
end
-- a row of tabs over its line (top, t: the line's first row of dots and its thickness)
local function tabsOnLine(what, p, top, t, T, tabY)
    local tabs, bw = {}, T.line(T.borderW)
    for _, b in ipairs(boxes) do if b.tab then tabs[#tabs + 1] = b end end
    here(what .. ": tabs, one of them open", #tabs >= 2 and (function() for _, b in ipairs(tabs) do if b.open then return true end end end)(), #tabs)
    for i, b in ipairs(tabs) do
        -- the foot of a closed tab is bw thick and ends with the tab; the row's line starts in it: one line, not two
        local foot = b.y + b.h
        here(what .. (b.open and ": the open tab reaches the line" or ": a closed tab's foot is the line under the row"), top >= foot - bw and top + t <= foot + ((t > bw) and t or 0) and top < foot, top - foot)
        if tabY then same(what .. ": a tab's place", b.y, tabY) end
        local z = p._hits[i]
        here(what .. ": a press lands on tab " .. i, z and z.x == b.x and z.y == b.y and z.w == b.w and z.h == b.h)
    end
end

place("place 8, the tabs of Mods, Join, the description and Mail", function(T, px)
    local x, y, w, h = px(12), px(40), px(560), px(500)
    local bw = T.line(T.borderW)
    local function lineAt(yy) for _, l in ipairs(lines) do if l.y == yy and l.w == w then return l end end end
    -- Mods, with room and squeezed
    for _, need in ipairs({ 100, 100000 }) do
        clear()
        local p = window(ZeD_MMMods, px(1000), px(700), { filter = "enabled", tabList = function() return { { "all", "All 12", 12 }, { "enabled", "On 3", 3 }, { "favs", "Favorites 2", 2 } }, need end, hideIncBox = function() return 0 end, sortButton = function() return 0 end,
            findBar = noop, rows = function() return {} end, rowH = function() return px(42) end, listLine = false, foldersOn = false, kindView = false, _view = nil, find = field() })
        p:drawList(x, y, w, h)
        local what = (need > 1000) and "Mods, more tabs than room" or "Mods"
        local l = lineAt(y + px(30))
        here(what .. ": the row's line is where it was", l ~= nil)
        if l then tabsOnLine(what, p, l.y, l.h, T, y + px(30) - T.tabH + bw) end
        same(what .. ": the list starts where it did", p._list.y, y + px(30) + px(1) + px(34))
        if need > 1000 then here(what .. ": the clip keeps the tabs' foot", clips[1].y + clips[1].h >= y + px(30) + T.hair, clips[1].y + clips[1].h - y - px(30)) end
    end
    for _, tab in ipairs({ "saved", "public" }) do
        clear()
        local p = window(ZeD_MMJoin, px(1000), px(700), { tab = tab, find = field(), place = noop, publicRows = function() return {} end, savedRows = function() return {} end, drawColumnHeads = function(_, _, cy) return cy end, selectedRow = noop })
        p:drawList(x, y, w, h)
        local l = lineAt(y + px(30))
        here("Join, " .. tab .. ": the row's line is where it was", l ~= nil)
        if l then tabsOnLine("Join, " .. tab, p, l.y, l.h, T, y + px(30) - T.tabH + bw) end
        if tab == "saved" then same("Join: the list starts where it did", p._list.y, y + px(30) + px(1)) end
    end
    for _, view in ipairs({ "steam", "codes" }) do
        clear()
        local p = window(ZeD_MMDescEdit, px(1000), px(700), { view = view, blocks = {}, text = function() return "" end, pscroll = 0 })
        p:drawPreview(x, y, w, h)
        local f = frames[#frames]
        tabsOnLine("the description's preview, " .. view, p, f.y, f.t, T, y + px(6))
        here("the description's preview: its box is one line higher and ends where it did", f.y == y + px(6) + T.tabH - T.hair and f.y + f.h == y + h, y + h - f.y - f.h)
        here("the description's preview: the clip is inside its frame", clips[1].y == f.y + px(1) and about(clips[1].y + clips[1].h, f.y + f.h - px(1)))
    end
    do
        clear()
        ZeD.MailStore.boxes = function() return { 1 } end
        ZeD.MailStore.unread = function() return 2 end
        ZeD.MailStore.load = function() return { inbox = {}, outbox = {}, sent = {} } end
        local p = window(ZeD_MMMail, px(1000), px(700), { folder = "outbox", lscroll = 0, letters = function() return {} end })
        p:drawLeft({ user = "a", server = "b" }, x, y, w, h)
        local f
        for _, fr in ipairs(frames) do if fr.y > y + px(26) and fr.h > px(100) then f = fr end end
        here("Mail: the letters' box is there", f ~= nil)
        local ty = y + px(26) + px(8)
        tabsOnLine("Mail", p, f.y, f.t, T, ty)
        here("Mail: the box is one line higher and ends where it did", f.y == ty + T.tabH - T.hair and f.y + f.h == y + h, y + h - f.y - f.h)
        -- (forty letters, scrolled to the end: the last one ends at the box's foot, inside its frame)
        local many = {}
        for i = 1, 40 do many[i] = { from = "Lou", to = "Lou", subj = "Hello " .. i, t = 1, read = true } end
        p = window(ZeD_MMMail, px(1000), px(700), { folder = "outbox", lscroll = 1e6, letters = function() return many end })
        clear()
        p:drawLeft({ user = "a", server = "b" }, x, y, w, h)
        local z = p._specs[#p._specs]
        here("Mail: scrolled to the end, the last letter ends inside the frame's foot", about(z.y + z.h, y + h - px(1)), z.y + z.h - y - h)
    end
end)

whole1(A, "drawScrollArrow", bars, function(_, x, y, r, sz, dir) put(bars, { x = x, y = y, w = sz, h = sz, dir = dir }) end)
place("place 9, the scroll bar over the help band", function(T, px)
    local x, y, w, h = px(12), px(40), px(500), px(420)
    local rows = {}
    for i = 1, 40 do rows[i] = { kind = "combo", control = { options = {} }, label = "Row " .. i } end
    local function draw(more, scroll)
        clear()
        local p = window(ZeD_MMOptions, px(1000), px(700), { isChanged = noop, drawControl = noop, rowHeight = function() return px(32) end, helpLinesFor = function() return 3 end, scroll = scroll })
        for k, v in pairs(more) do p[k] = v end
        p:drawRows(x, y, w, h, rows, nil, false)
        return p
    end
    local own
    for _, case in ipairs({ { "Options, New game, Server settings", {}, true }, { "Sandbox in game, its own band", { helpBandH = function() return px(80) end, drawHelp = function(_, _, hy) own = hy end }, true }, { "Looks, no band", { noHelpBand = true }, false } }) do
        for _, scroll in ipairs({ 0, 1e6 }) do
            local p = draw(case[2], scroll)
            local down
            for _, b in ipairs(bars) do if b.dir == "down" then down = b end end
            here(case[1] .. ": the bar has its arrow", down ~= nil)
            local foot = down.y + down.h - px(1)   -- (the arrow's own bottom edge)
            if case[3] then
                local band
                for _, l in ipairs(lines) do if l.w == w and l.y > y + px(50) then band = l end end
                here(case[1] .. ": the band has its line", band ~= nil)
                same(case[1] .. ": the bar's foot is that line, one and not two", foot, band.y)
                if case[2].drawHelp then same(case[1] .. ": the band is where it was", own, y + h - px(80)) end
                same(case[1] .. ": the rows' clip ends at the line", clips[1].y + clips[1].h, band.y)
            else
                here(case[1] .. ": the bar's foot is the frame's, as before", about(foot, y + h - px(1)) and p._list.h == h - px(2), foot - y - h)
            end
            same(case[1] .. ": the clip starts under the frame, as before", clips[1].y, y + px(1))
            here(case[1] .. ": the clip, the list and the wheel read one height", p._list.y == clips[1].y and p._list.h == clips[1].h)
            if scroll > 0 then
                same(case[1] .. ": scrolled to the end, the last row ends at the foot", p._list.y - p.scroll + 40 * px(32), p._list.y + p._list.h)
                local z = p._specs[#p._specs]
                same(case[1] .. ": and the controller's way to it", z.ry + z.rh - p._list.h, p.scroll)
            end
        end
    end
end)

-- a server's cards: the player's card, the role's card, the Admin and Server tabs
whole("ZeD_TicketCards.lua")
local ROW_V = whole("ZeD_AdminCards.lua", { "ROW_V" }).ROW_V
whole("ZeD_ClaimCards.lua")
local STATS = whole("ZeD_StatsCards.lua", { "Y" })
local TC = ZeD.TicketCards
local D, F = TC._D, ZeD.AdminCards._F
local function cardWorld()
    ZeD.Admin.can = function() return true end
    ZeD.Admin.bump = noop
    D.fieldOf = function(win, key) win._f = win._f or {}; win._f[key] = win._f[key] or field(); return win._f[key] end
    D.setField, D.showField, D.fieldInner = noop, noop, noop
    D.fieldText = function() return "" end
end
-- a card's items laid out and drawn; each item keeps its place in it.y and it.h
local function drawCard(items, w)
    clear()
    local t = { hits = {}, prefix = "tk:" }
    local win = {}
    local p = newPanel(w, 10000)
    local h = D.layout(win, items, w, 10000)
    for _, it in ipairs(items) do D.drawCardItem(p, win, t, it, 0, it.y, w, nil, nil, 0, 10000, false) end
    return h, t
end
local function player(open, more)
    local st = { tk = nil }
    local v = { char = {}, display = "Lou", fore = "Lou", sur = "Reed", profName = "Nurse", survived = "3 days", kills = 12, weight = 80, role = "user", traits = {}, skills = {} }
    for i = 1, 5 do v.skills[i] = { id = "s" .. i, name = "Skill" .. i, lv = i, xp = 10, xpTo = 100, boost = "0%", mult = 1 } end
    local card = { kind = "pstats", user = "lou", open = open, which = "Surname", warnN = 1, page = 1, seed = "Reed" }
    for k, x in pairs(more or {}) do card[k] = x end
    ZeD.StatsCards.qaLists = { prof = { { id = "a", label = "Nurse" }, { id = "b", label = "Cook" } }, role = { { id = "a", label = "user" } } }
    return STATS.Y.statsItems({}, st, TC.qaState(st), card, v)
end
local function find(items, fn) for i, it in ipairs(items) do if fn(it) then return it, i end end end

place("place 12, the skills on a player's card", function(T, px)
    cardWorld()
    local w = px(520)
    local items = player(nil)
    drawCard(items, w)
    local bs, rows = {}, {}
    for _, b in ipairs(boxes) do if b.text == "+" or b.text == "-" then bs[#bs + 1] = b end end
    for _, it in ipairs(items) do if it.k == "sskill" then rows[#rows + 1] = it end end
    here("five skills, two keys each", #rows == 5 and #bs == 10, #bs)
    clearAll("Level Up and Down", bs)
    here("no line between the skills", #linesIn(rows[1].y, rows[5].y + rows[5].h) == 0, #linesIn(rows[1].y, rows[5].y + rows[5].h))
    for i = 2, 5 do same("skill " .. i .. " is as far down as before", rows[i].y - rows[i - 1].y, T.buttonH - px(4) + ZeD.TM:getFontHeight(T.fontF3) * #rows[1].lines + px(6)) end
end)

place("place 13, a role's first check box", function(T, px)
    cardWorld()
    local w = px(520)
    for _, open in ipairs({ true, false }) do
        local items = { { k = "arow", left = "Chat", leftMin = 300, right = "1 of 2", chev = true, open = open, c = { id = "g" } } }
        if open then for i = 1, 2 do items[#items + 1] = { k = "atick", text = "Power " .. i, sub = "Line", c = { id = "c" .. i } } end end
        items[#items + 1] = { k = "arow", left = "World", leftMin = 300, right = "0 of 2", chev = true, open = false, c = { id = "g2" } }
        local _, t = drawCard(items, w)
        local word = open and "open" or "shut"
        if open then
            local cb = T.checkboxSz or px(12)
            local bs = {}
            for i = 2, 3 do bs[#bs + 1] = { x = 0, y = items[i].y + px(1), w = cb, h = cb, text = "check " .. (i - 1) } end
            clearAll("the check boxes", bs)
            here("open: no line under its row", #linesIn(items[1].y, bs[1].y + 1) == 0, #linesIn(items[1].y, bs[1].y + 1))
        else
            here("shut: the row keeps its line", #linesIn(items[1].y, items[1].y + items[1].h) == 1, #linesIn(items[1].y, items[1].y + items[1].h))
        end
        here(word .. ": the next part, shut, has its line", #linesIn(items[#items].y + T.hair, items[#items].y + items[#items].h) == 1)
        same(word .. ": the row is as tall as before", items[1].h, ZeD.TM:getFontHeight(T.fontF2) + 2 * px(ROW_V))
        same(word .. ": the next row starts where it did", items[2].y, items[1].y + items[1].h)
        here(word .. ": a press lands on the row", t.hits[1].y == items[1].y and t.hits[1].h == items[1].h)
    end
end)

place("place 14, Change under an open box", function(T, px)
    cardWorld()
    local w = px(520)
    for _, part in ipairs({ { "name", "Surname" }, { "weight" }, { "role" }, { "prof" } }) do
        local what = part[1]
        local items = player(what, { which = part[2] })
        drawCard(items, w)
        local foot, at = find(items, function(it) return it.k == "insetEnd" end)
        local nxt = items[at + 1]
        local box
        for _, f in ipairs(frames) do if f.y + f.h == foot.y + foot.h then box = f end end
        here(what .. ": the open box's frame is there", box ~= nil)
        if nxt.k == "fact" and nxt.c then
            local change
            for _, b in ipairs(boxes) do if b.y == nxt.y and b.text == getText("IGUI_PlayerStats_Change") then change = b end end
            here(what .. ": Change is there", change ~= nil)
            same(what .. ": Change is 4 units under the box and no more", change.y - foot.y - foot.h, px(4))
            clearAll(what .. ": Change", { change })
        elseif nxt.k == "fact" then
            same(what .. ": a row with no Change under it has not moved", nxt.y, foot.y + foot.h)
        end
        -- (everything under it goes down by that much and by nothing else: the same rows with the box shut)
        local shut = player(nil)
        drawCard(shut, w)
        local s, sAt = find(shut, function(it) return it.k == "fact" and it.label == nxt.label end)
        if s then
            for i = at + 1, #items do
                local a, b = items[i], shut[sAt + i - at - 1]
                if a.y - nxt.y ~= b.y - s.y or a.h ~= b.h then here(what .. ": row " .. i .. " is as far under Change as before", false, (a.y - nxt.y) .. " for " .. (b.y - s.y)); break end
            end
        end
    end
    -- the check box under the amount, in Add XP
    local items = player("xp")
    drawCard(items, w)
    local tick, at = find(items, function(it) return it.k == "atick" end)
    local cb = T.checkboxSz or px(12)
    clearAll("XP multipliers", { { x = px(8), y = tick.y + px(1), w = cb, h = cb, text = "check" } })
    same("XP multipliers: 4 units under the amount and no more", tick.y - items[at - 1].y - items[at - 1].h, px(4))
end)

place("place 14, the Admin and Server tabs", function(T, px)
    cardWorld()
    local w = px(420)
    local ADM = whole("AdminTab.lua", { "measure", "drawItem", "PAD" })
    local SRV = whole("ServerTab.lua", { "measure", "drawItem", "BTN_GAP" })
    local function tick(i) return { k = "tk", t = "atick", win = {}, text = "Power " .. i, c = { id = "p" .. i } } end
    local L = { { k = "head", text = "You" }, tick(1), tick(2), { k = "head", text = "Message" }, { k = "tk", t = "afield", key = "m", rows = 2, hint = "Words", win = {}, c = { id = "f:m" } }, { k = "head", text = "Players" }, { k = "pick", text = "Lou", id = "l" } }
    ADM.measure(L, w)
    same("a check box is 4 units under its head", L[2].y - L[1].y - L[1].h, px(4))
    same("the next check box is right under it, as before", L[3].y, L[2].y + L[2].h)
    same("the message's box is 4 units under its head", L[5].y - L[4].y - L[4].h, px(4))
    same("a player's row has not moved from its head", L[7].y, L[6].y + L[6].h)
    clear()
    local p, st = newPanel(w, px(2000)), { hits = {}, tk = { hits = {}, listHits = {}, prefix = "adm:" } }
    for _, it in ipairs(L) do if it.k == "head" then ADM.drawItem(p, {}, st, it, 0, it.y, w, nil, nil) end end
    here("three heads, three lines", #lines == 3, #lines)
    local cb = T.checkboxSz or px(12)
    clearAll("the first check box and the message's box", { { x = px(10), y = L[2].y + px(1), w = cb, h = cb, text = "check" }, { x = px(10), y = L[5].y, w = w - px(20), h = L[5].h, text = "message" } })

    -- the Server tab: an invitation's box under See server options
    L = { { k = "head", text = "Server" }, { k = "btn", text = "See server options", id = "b" }, { k = "cl", t = "note", text = "Lou asks you to join", tone = "note", ctls = {}, c = { id = "n" } } }
    local ok, e = pcall(SRV.measure, L, w)
    here("the Server tab's list is measured", ok, e)
    if ok then same("an invitation is as far under See server options as a button is from a button", L[3].y - L[2].y - L[2].h, px(SRV.BTN_GAP)) end
end)

-- three mods' windows with ZeD's tabs, and the head over Transcribe
do
    local on = { "LifestyleHobbies", "thecoroner", "SkillRecoveryJournal" }
    getActivatedMods = function() return { size = function() return #on end, get = function(_, i) return on[i + 1] end } end
end
ZeD_Window = ZeD_Window or ISPanel:derive("ZeD_Window")
ZeD_Window.prerender = noop   -- (the frame of the window: not what is looked at here)
function getItemNameFromFullType(t) return t end
whole("ModSupport/LifestyleHobbies_Playlist.lua")
whole("ModSupport/LifestyleHobbies_Workbench.lua")
local CORONER = whole("ModSupport/TheCoroner.lua", { "X" })
whole("ModSupport/SkillRecoveryJournal.lua")
-- neighbors share one upright line, drawn at full ink, and each is pressed where it is drawn
local function sharedSides(what, hits, T)
    local tabs, bw = {}, T.line(T.borderW)
    for _, b in ipairs(boxes) do if b.tab then tabs[#tabs + 1] = b end end
    for i, b in ipairs(tabs) do
        local z = hits[i]
        here(what .. ": a press lands on tab " .. i, z.x == b.x and z.y == b.y and z.w == b.w and z.h == b.h)
        if i > 1 then
            local a = tabs[i - 1]
            here(what .. ": one upright line between tab " .. (i - 1) .. " and tab " .. i, b.x == a.x + a.w - bw, b.x - a.x - a.w)
            local ink
            for _, s in ipairs(sides) do if s.x == b.x and s.y == b.y and s.w == bw then ink = s.a end end
            here(what .. ": and it is not dim", ink == T.borderS.a, ink)
        end
    end
    return tabs
end
-- the line under Lifestyle's tabs: from the last tab's end to the window's pad
local function runsOn(what, p, tabs, T)
    local last, l = tabs[#tabs], nil
    for _, x in ipairs(lines) do if x.y == last.y + last.h - T.line(T.borderW) then l = x end end
    here(what .. ": the line under them runs on from the last tab", l and l.x == last.x + last.w and l.x + l.w == p.width - p._L.pad)
    for _, b in ipairs(tabs) do if b.open then here(what .. ": the open tab opens into the body", near({ x = b.x, y = b.y + b.h - 1, w = b.w, h = 1 }) ~= -1) end end
end

place("Lifestyle's playlist tabs", function(T, px)
    local pl = {}
    for i = 1, 4 do pl[i] = { name = "List " .. i, songs = {} } end
    for idx = 1, 4, 3 do
        clear()
        local p = setmetatable(newPanel(px(780), px(600)), { __index = ZeD_LSPlaylist })
        p.s = { idx = idx, pl = pl, orig = pl, style = "Disco" }
        p._placed, p.lists, p.drawList, p.checkFocus, p.focusedKey, p.titleBarHeight, p.footerHeight = true, function() return { styles = {}, songs = {}, pl = {} } end, noop, noop, noop, function() return px(24) end, function() return px(20) end
        p.buttons = function() return setmetatable({}, { __index = function() return { x = 0, y = px(500), w = px(60), h = T.buttonH, text = "x" } end }) end
        p._name = field(); p._name.javaObject = nil
        p:prerender()
        runsOn("open tab " .. idx, p, sharedSides("open tab " .. idx, p._hits, T), T)
    end
end)
place("Lifestyle's workbench tabs", function(T, px)
    for _, case in ipairs({ { "research", true, true }, { "production", true, true }, { "research", true, false }, { "production", false, true } }) do
        clear()
        local p = setmetatable(newPanel(px(780), px(600)), { __index = ZeD_LSWorkbench })
        local what = case[1] .. ((case[2] and case[3]) and "" or ", the other shut")
        p.s = { tab = case[1], gates = { research = case[2], production = case[3] }, cache = {}, picks = {} }
        ZeD.ModSupport.LifestyleWorkbench.view = function() return { left = {}, mid = {} } end
        ZeD.ModSupport.LifestyleWorkbench.pick = function() return {} end
        ZeD.ModSupport.LifestyleWorkbench.startState = function() return false, "why" end
        p._placed, p.drawList, p.drawInfo, p.checkFocus, p.focusedKey, p.titleBarHeight, p.footerHeight = true, noop, noop, noop, noop, function() return px(24) end, function() return px(20) end
        p:prerender()
        local tabs = {}
        for _, b in ipairs(boxes) do if b.tab then tabs[#tabs + 1] = b end end
        here(what .. ": two tabs", #tabs == 2, #tabs)
        if case[2] then sharedSides(what, p._hits, T) end
        runsOn(what, p, tabs, T)
    end
end)
place("The Coroner's tabs", function(T, px)
    local X = CORONER.X
    TCA_ExamUI = { SCROLL_W = 8 }
    X.tabs = function() return { { mode = "notes", text = "Notes", n = "0/3" }, { mode = "regions", text = "Wounds", n = "0/9" }, { mode = "guide", text = "Guide", n = "1/4" } } end
    X.drawContent = function() return 0 end
    local p = newPanel(px(700), px(600))
    p.notesX, p.notesY, p.notesW, p.notesH, p.causeH, p.mode, p.k = px(300), px(40), px(380), px(400), 0, "regions", 1
    p.setScroll, p.getScrollThumb = noop, noop
    local hits = {}
    X.drawSide(p, hits)
    local tabs = sharedSides("the tabs", hits, T)
    here("three tabs", #tabs == 3, #tabs)
    here("no line under them but their own", #lines == 0, #lines)
    local top
    for _, f in ipairs(frames) do if f.w == p.notesW then top = f end end
    here("the list's frame is where it was, clear of the tabs", top and top.y == p.notesY + T.tabH + px(6) - px(2), top and top.y)
end)
place("Transcribe under Skill Recovery Journal's head", function(T, px)
    local S = ZeD.ModSupport.SkillRecoveryJournal
    local X = S.X
    PerkFactory = { PerkList = { size = function() return 0 end } }
    local char = { getInventory = function() return { getFirstTypeRecurse = noop } end }
    local p = newPanel(px(420), px(400))
    X.drawHead(p, { _playerObj = char }, 0, px(10), px(420))
    here("no line under the head", #linesIn(px(10), px(10) + px(20) + px(2)) == 0, #linesIn(px(10), px(10) + px(20) + px(2)))
    here("the block's own foot has its line", #lines == 1, #lines)
end)

-- ---------------------------------------------------------------------------
-- EVERY PLACE, at every size
-- ---------------------------------------------------------------------------
local only = os.getenv("ZEDQA_PLACE")
for _, base in ipairs({ "dark", "hicon" }) do
    for _, size in ipairs({ "small", "large" }) do
        for _, root in ipairs({ 1, 1.15, 1.5, 1.75, 2, 2.3 }) do
            ZEDQA_ROOT = root
            ZeD.applyTheme(base, "orange", size)
            local T = ZeD.T
            AT = " (" .. size .. " text at " .. root .. ", lines " .. T.borderW .. " wide)"
            for _, p in ipairs(PLACES) do
                if not only or string.find(p[1], only, 1, true) then
                    PLACE = p[1]
                    clear()
                    local ok, e = xpcall(function() p[2](T, T.px) end, function(m) return debug.traceback(m, 2) end)
                    here("draws without an error", ok, e)
                end
            end
        end
    end
end
say("line_on_button_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
