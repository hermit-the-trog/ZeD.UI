-- ZeDUI/tools/qa/speed_hud_sim.lua  (Dec 22 2026, Build; the slow spots QA's hunt found in the HUD's files)
-- The answers the HUD keeps instead of working them out on every frame: that each is the same as before, that nothing
-- is worked out again while nothing changed, and that each thing it depends on does drop it. Loads the REAL files on
-- stubs of the game. With SIM_OLD=<folder of a copy from before> the old files are loaded beside the new ones and what
-- the two draw or return is compared.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_hud_sim.lua
-- It prints FAIL lines and a last line "speed_hud_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_hud_sim%.lua$", "")
local OLD = os.getenv("SIM_OLD")
if OLD and not OLD:match("[/\\]$") then OLD = OLD .. "/" end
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
local function JL(items) return { size = function() return #items end, get = function(_, i) return items[i + 1] end } end
local function J(methods)
    return setmetatable({}, { __index = function(_, k)
        local m = methods[k]
        if type(m) == "function" then return m end
        return function() return m end
    end })
end
local EN = {}
for line in (readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json") or ""):gmatch("[^\n]+") do
    local k, v = line:match('^%s*"([^"]+)"%s*:%s*"(.*)"%s*,?%s*$')
    if k then EN[k] = (v:gsub('\\"', '"'):gsub("\\n", "\n"):gsub("\\\\", "\\")) end
end
EN.UI_Cancel = "Cancel"

local C, SH = "42/media/lua/client/ZeD/", "42/media/lua/shared/ZeD/"
local KIT = { SH .. "Scale.lua", SH .. "Tokens.lua", SH .. "Tr.lua", SH .. "GameCompat.lua", C .. "ZeD_Refresh.lua", C .. "ZeD_Surface.lua",
              C .. "Atoms.lua", C .. "AtomExtensions.lua", C .. "Molecules.lua", C .. "SafeMode.lua", C .. "DrawTape.lua", C .. "Organisms.lua" }
if not io.open(ROOT .. C .. "DrawTape.lua", "rb") then table.remove(KIT, #KIT - 1) end   -- (1.2's file: the stable line has no tapes)

-- One game, with ZeD's files from `root` in it. W.n counts what the files ask of the game: W.n.measure (the text
-- manager), W.n.tr (ZeD.tr), W.n.player and so on; W.drawn is what was drawn, as lines of words.
local function world(root, files)
    local W = { n = { measure = 0, texture = 0, key = 0 }, ms = 1700000000000, drawn = {}, mouse = { x = -50, y = -50, down = false },
                players = {}, handlers = {}, writes = 0, lang = "EN", paused = false, speed = 1 }
    local n = W.n
    local TM = {
        MeasureStringX = function(_, _, s) n.measure = n.measure + 1; return #tostring(s) * 7 end,
        MeasureStringY = function() return 16 end, getFontHeight = function() return 16 end, getFontFromEnum = noop,
    }
    W.core = J({ getScreenWidth = 1920, getScreenHeight = 1080, getOptionFontSize = function() return W.fontOption or 2 end,
        getKey = function(_, k) n.key = n.key + 1; return W.keys and W.keys[k] or 0 end, getOptionActionProgressBarSize = 1,
        getOptionTemperatureDisplayCelsius = function() return W.celsius == true end, getOptionClock24Hour = function() return W.h24 ~= false end,
        getOptionLockCursorToWindow = false, getGameMode = "Sandbox",
        getGoodHighlitedColor = J({ getR = 0, getG = 1, getB = 0 }), getBadHighlitedColor = J({ getR = 1, getG = 0, getB = 0 }) })
    local function out(...)
        local t = { ... }
        for i = 1, select("#", ...) do
            local v = t[i]
            if type(v) == "number" then t[i] = string.format("%.3f", v) else t[i] = (type(v) == "table" or type(v) == "userdata") and "*" or tostring(v) end
        end
        W.drawn[#W.drawn + 1] = table.concat(t, " ")
    end
    local function panelClass(typeName)
        local P = { Type = typeName }
        P.__index = P
        function P:derive(name) local o = { Type = name }; setmetatable(o, self); self.__index = self; o.__index = o; return o end
        function P:new(x, y, w, h) local o = { x = x, y = y, width = w, height = h, _vis = false, javaObject = nil }; setmetatable(o, self); return o end
        function P:setVisible(v) self._vis = v end
        function P:isReallyVisible() return self._vis == true end
        P.isVisible, P.getIsVisible = P.isReallyVisible, P.isReallyVisible
        function P:isMouseOver() return false end
        function P:getMouseX() return W.mouse.x - (self.x or 0) end
        function P:getMouseY() return W.mouse.y - (self.y or 0) end
        function P:getX() return self.x or 0 end
        function P:getY() return self.y or 0 end
        P.getAbsoluteX, P.getAbsoluteY = P.getX, P.getY
        function P:getWidth() return self.width end
        function P:getHeight() return self.height end
        function P:setX(v) self.x = v end
        function P:setY(v) self.y = v end
        function P:setWidth(v) self.width = v end
        function P:setHeight(v) self.height = v end
        function P:removeFromUIManager() self._vis = false end
        function P:drawText(s, ...) out("text", s, ...) end
        function P:drawTextZoomed(s, ...) out("textz", s, ...) end
        function P:drawRect(...) out("rect", ...) end
        function P:drawRectBorder(...) out("border", ...) end
        function P:drawTextureScaled(t, ...) out("tex", tostring(t and t.name), ...) end
        function P:drawTextureScaledAspect(t, ...) out("texa", tostring(t and t.name), ...) end
        setmetatable(P, { __index = function(_, k)
            if type(k) ~= "string" then return nil end
            for _, v in ipairs({ "draw", "set", "get", "add", "remove", "clear", "bring", "back", "create", "suspend", "resume" }) do
                if k:sub(1, #v) == v and k:sub(#v + 1, #v + 1):match("%u") then return noop end
            end
            if k == "initialise" or k == "instantiate" or k == "update" or k == "render" or k == "prerender" then return noop end
            return nil
        end })
        return P
    end
    local env = {}
    W.env = env
    local str = {}
    for k, v in pairs(string) do str[k] = v end
    str.char = function(...) local t = { ... }; for i, c in ipairs(t) do if c > 255 then t[i] = 63 end end; return string.char(unpack(t)) end
    local base = {
        print = function(...) W.log = tostring((...)) end, require = noop, tostring = tostring, tonumber = tonumber, type = type, pairs = pairs, ipairs = ipairs,
        select = select, unpack = unpack, pcall = pcall, error = error, assert = assert, setmetatable = setmetatable,
        getmetatable = getmetatable, rawget = rawget, rawset = rawset, rawequal = rawequal, string = str, table = table, math = math,
        os = { time = os.time, date = os.date, clock = os.clock }, loadstring = loadstring, xpcall = xpcall,
        UIFont = setmetatable({}, { __index = function(t, k) local v = { name = k }; rawset(t, k, v); return v end }),
        getTimestampMs = function() return W.ms end, getTimestamp = function() return math.floor(W.ms / 1000) end,
        getCore = function() return W.core end, getTextManager = function() return TM end,
        getText = function(k, a) return EN[k] and (EN[k]:gsub("%%1", tostring(a))) or k end, getTextOrNull = function(k) return EN[k] end,
        getTexture = function(k) n.texture = n.texture + 1; return { name = k } end,
        Texture = { getSharedTexture = function(k) return { name = k } end },
        isServer = function() return false end, isClient = function() return W.client == true end,
        getDebug = function() return false end, isDebugEnabled = function() return false end, isIngameState = function() return true end,
        getPlayerScreenWidth = function() return 1920 end, getPlayerScreenHeight = function() return 1080 end,
        getPlayerScreenLeft = function() return 0 end, getPlayerScreenTop = function() return 0 end,
        getSpecificPlayer = function(i) return W.players[i] end, getPlayer = function() return W.players[0] end, getNumActivePlayers = function() return 1 end,
        Events = setmetatable({}, { __index = function(t, k)
            local list = {}
            W.handlers[k] = list
            local e = { Add = function(f) list[#list + 1] = f end, Remove = function(f) for i = #list, 1, -1 do if list[i] == f then table.remove(list, i) end end end }
            rawset(t, k, e); return e
        end }),
        UIManager = { getMillisSinceLastRender = function() return 16 end, getSpeedControls = function() return J({ getCurrentGameSpeed = function() return W.speed end }) end },
        Keyboard = setmetatable({}, { __index = function() return 0 end }), Joypad = setmetatable({}, { __index = function() return 0 end }),
        JoypadState = { players = {} }, KeybindId = setmetatable({}, { __index = function(_, k) return k end }),
        isKeyDown = function() return false end, isMouseButtonDown = function() return W.mouse.down end,
        getMouseX = function() return W.mouse.x end, getMouseY = function() return W.mouse.y end,
        getSoundManager = function() return J({}) end, getGameSpeed = function() return W.speed end, isGamePaused = function() return W.paused end, setGameSpeed = noop,
        Translator = { getLanguage = function() return J({ name = function() return W.lang end, toString = function() return W.lang end }) end },
        getFileReader = function() return nil end,
        getFileWriter = function() W.writes = W.writes + 1; return { write = function(_, s) W.wrote = (W.wrote or "") .. tostring(s) end, close = noop } end,
        Clipboard = { setClipboard = noop }, instanceof = function(o, k) return type(o) == "table" and o.is ~= nil and o.is[k] == true end,
        ZombRand = function() return 0 end, triggerEvent = noop, updateJoypadFocus = noop, setJoypadFocus = noop,
        isoToScreenX = function() return 960 end, isoToScreenY = function() return 500 end,
    }
    for _, c in ipairs({ "ISPanelJoypad", "ISPanel", "ISUIElement", "ISButton", "ISScrollBar", "ISToolTip", "ISRichTextPanel",
                         "ISCollapsableWindow", "ISTextEntryBox", "ZeD_SearchField" }) do base[c] = panelClass(c) end
    base._G = env
    setmetatable(env, { __index = base })
    W.base = base
    function W.load(path)
        local src = readFile(root .. path)
        local fn, err = loadstring(src or "error('not found')", "@" .. path)
        if fn then setfenv(fn, env) end
        local ok, e = pcall(fn or error, err)
        if not ok then check(root .. path .. " loads", false, e) end
    end
    for _, path in ipairs(KIT) do W.load(path) end
    local Z = env.ZeD
    W.Z = Z
    W.logs = {}
    Z.logOnce = function(k, e) W.logs[#W.logs + 1] = tostring(k) .. ": " .. tostring(e) end
    Z.Text._fontsSettled, Z.Text.fallback, Z.Text.checkRoleFonts = true, false, function() return false end
    Z.Scale.root = function() return 1 end
    Z.applyTheme("dark", "orange", "small")
    if Z.DrawTape then Z.DrawTape.off = true end
    Z.uiSound = noop
    for _, path in ipairs(files or {}) do W.load(path) end
    function W.fire(ev, ...) for _, f in ipairs(W.handlers[ev] or {}) do f(...) end end
    -- a frame's start: the clock on, the counters and the drawing list empty
    function W.frame(ms) W.ms = W.ms + (ms or 16); W.drawn = {}; for k in pairs(n) do n[k] = 0 end; W.fire("OnPreUIDraw") end
    return W
end
local function same(a, b)
    if #a ~= #b then return false, #a .. " and " .. #b .. " draws" end
    for i = 1, #a do if a[i] ~= b[i] then return false, i .. ": " .. a[i] .. " | " .. b[i] end end
    return true
end

-- ---------------------------------------------------------------------------------------------------------------
-- BALLOONS: a balloon of several lines leaves the kept measures alone
-- ---------------------------------------------------------------------------------------------------------------
local function balloonWorld(root)
    local W = world(root, { C .. "Balloon.lua" })
    local p = W.env.ISPanel:new(0, 0, 800, 600)
    local Z = W.Z
    local words = {}
    for i = 1, 60 do words[i] = "Tinned beans number " .. i end
    function W.draw(tip)
        W.frame()
        for i, w in ipairs(words) do p:drawText(Z.Atoms.truncateText(w, Z.T.fontF2, 100), 0, i * 16) end   -- (a window's list)
        if tip then Z.Balloon.draw(p, tip, { x = 100, y = 100, w = 20, h = 20 }, "above", { key = "k" }) end
        for i, w in ipairs(words) do p:drawText(Z.Atoms.truncateText(w, Z.T.fontF2, 90), 0, i * 16) end      -- (and one after it)
    end
    return W
end
do
    local W = balloonWorld(ROOT)
    local tip = { kind = "rich", title = "Tinned beans", lines = { "2.0 kg", "Not opened" } }
    W.draw(tip); W.draw(tip)
    W.draw(tip)
    check("BALLOON: a frame with a balloon up measures nothing again", W.n.measure == 0, W.n.measure)
    local drawn = W.drawn
    local e0 = W.Z.Text.measureEpoch()
    W.draw(tip)
    check("BALLOON: the kept measures stay", W.Z.Text.measureEpoch() == e0)
    check("BALLOON: the live tokens are back", W.Z.T.scale ~= nil and W.Z.Text._measureCache.T == W.Z.T and W.Z.Text._zoom.T == W.Z.T)
    W.Z.applyTheme("dark", "orange", "large")
    W.draw(tip)
    check("BALLOON: another text size does measure again", W.n.measure > 0)
    W.draw(tip); W.draw(tip)
    check("BALLOON: once", W.n.measure == 0, W.n.measure)
    -- (a body that throws: the palette and the stores are given back all the same)
    W.Z.Balloon.inLight(function() W.Z.TM:MeasureStringX(W.Z.T.fontF2, "x"); error("a mod's body") end)
    check("BALLOON: after a body that throws too", W.Z.Text._measureCache.T == W.Z.T and W.Z.T.surf2 ~= W.Z.Balloon.LIGHT.surf2)
    -- (the layouts live as long as the measures now, so what a layout holds has to be in its key)
    local Bn, set = W.Z.Balloon, "xbox"
    W.Z.PadGlyphs = { set = function() return set end, k = function() return 1 end, draw = function() return 10 end,
        width = function(roles, k, s) return s == "ps" and 40 or 20 end }
    local chord = { kind = "rich", title = "Reload", pads = { "LB", "A" } }
    check("BALLOON: a chord in the pad's own pictures", Bn.layout(chord).padSet == "xbox" and Bn.layout(chord) == Bn.layout(chord))
    set = "ps"
    check("BALLOON: another choice of pictures shows at once", Bn.layout(chord).padSet == "ps", Bn.layout(chord).padSet)
    set = nil
    check("BALLOON: and none, the pad's words", Bn.layout(chord).padSet == nil, Bn.layout(chord).padSet)
    local function reason(st) return { kind = "rich", title = "Saw", req = { rows = {}, conds = { { t = "Needs a saw", st = st } }, sig = "Needs a saw" } } end
    check("BALLOON: the same reason, bad and then not", Bn.layout(reason("bad")).conds[1].st == "bad" and Bn.layout(reason(nil)).conds[1].st == nil
        and Bn.layout(reason("bad")).conds[1].st == "bad")
    if OLD then
        local V = balloonWorld(OLD)
        V.draw(tip); V.draw(tip); V.draw(tip)
        check("BALLOON: drawn as before", same(drawn, V.drawn))
        print("  (a frame with a balloon and 120 shortened names: " .. V.n.measure .. " measures before, 0 now)")
    end
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE LITE CLOCK (c42-S1) AND THE WORN WATCH'S KIND (c42-S2)
-- ---------------------------------------------------------------------------------------------------------------
local function watchWorld(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "ZeD_Plate.lua", C .. "PhysPx.lua", C .. "WatchMini.lua" })
    W.load(C .. "ZeD_Panel.lua"); W.load(C .. "ZeD_Watch.lua")
    local G = { hour = 9, min = 5, sec = 0, day = 13, month = 6, year = 1993 }
    W.G = G
    W.base.getGameTime = function() return J({ getHour = function() return G.hour end, getMinutes = function() return G.min end,
        getTimeOfDay = function() return G.hour + G.min / 60 + (G.sec + 0.5) / 3600 end, getDay = function() return G.day end,
        getMonth = function() return G.month end, getYear = function() return G.year end }) end
    W.base.getClimateManager = function() return J({ getAirTemperatureForCharacter = function() return G.temp or 21 end, getTemperature = function() return G.temp or 21 end }) end
    W.base.UIManager.getClock = function() return J({ getX = 1700, getY = 10, getWidth = 200, getHeight = 80, isVisible = true }) end
    W.types = 0
    local item = { is = { AlarmClockClothing = true } }
    function item:getFullType() W.types = W.types + 1; return "Base.WristWatch_Left_DigitalBlack" end
    function item:isDigital() return true end
    function item:isAlarmSet() return W.armed == true end
    function item:getHour() return W.alarmHour or 6 end
    W.item = item
    W.players[0] = J({ getWornItems = function() return JL({ J({ getItem = item, getLocation = "base:leftwrist" }) }) end, getPlayerNum = 0 })
    W.el = W.env.ZeD_Watch:new(0)
    W.el._vis = true
    function W.plain()
        W.frame()
        local ok, e = pcall(W.el._plain, W.el, W.players[0], item, W.speed, W.armed == true, W.alarmHour or 6)
        if not ok then W.drawn[#W.drawn + 1] = "threw " .. tostring(e) end
        for _, h in ipairs(W.el._hit) do W.drawn[#W.drawn + 1] = "hit " .. h.id .. " " .. h.x .. " " .. h.y .. " " .. h.w .. " " .. h.h end
        W.drawn[#W.drawn + 1] = "size " .. W.el:getWidth() .. " " .. W.el:getHeight()
        return W.drawn
    end
    return W
end
do
    local W = watchWorld(ROOT)
    local V = OLD and watchWorld(OLD) or nil
    local trs = 0
    local tr0 = W.Z.tr
    W.Z.tr = function(...) trs = trs + 1; return tr0(...) end
    local first = W.plain()
    check("CLOCK: it draws", #first > 6 and not first[1]:find("^threw"), first[1])
    W.plain(); W.plain()
    trs = 0
    W.plain()
    -- (the big type's own draw, ZeD.Text.draw in Scale.lua, measures the word it draws)
    check("CLOCK: a still frame looks up no word and measures none itself", trs == 0 and W.n.measure <= 1, trs .. " words, " .. W.n.measure .. " measures")
    -- every thing the face says, changed one at a time: the new face against the old one
    local STEPS = {
        { "as it was", function() end },
        { "a second on", function(w) w.G.sec = 1 end },
        { "a minute on", function(w) w.G.min = 6 end },
        { "colder", function(w) w.G.temp = -12; w.G.min = 7 end },
        { "the alarm set", function(w) w.armed = true end },
        { "another alarm hour", function(w) w.alarmHour = 18 end },
        { "the 12-hour clock, afternoon", function(w) w.h24 = false; w.G.hour = 15 end },
        { "Celsius", function(w) w.celsius = true; w.G.min = 8 end },
        { "another day and month", function(w) w.G.day, w.G.month = 0, 11 end },
        { "folded", function(w) w.el._plainThin = true end },
        { "folded, a second on", function(w) w.G.sec = 2 end },
        { "unfolded", function(w) w.el._plainThin = false end },
        { "its alarm being set", function(w) w.el._setOpen = true end },
        { "set", function(w) w.el._setOpen = false end },
        { "another text size", function(w) w.Z.applyTheme("dark", "orange", "large") end },
        { "a light theme", function(w) w.Z.applyTheme("light", "blue", "small") end },
        { "the test language", function(w) w.Z._trState = w.Z._trState or {}; w.Z._trState.on = true; w.Z._trGen = (w.Z._trGen or 0) + 1 end },
        { "on a server", function(w) w.client = true end },
    }
    for _, s in ipairs(STEPS) do
        s[2](W); W.plain(); W.plain()
        local new = W.plain()
        if V then
            s[2](V); V.plain(); V.plain()
            check("CLOCK: " .. s[1] .. ", drawn as before", same(new, V.plain()))
        else
            check("CLOCK: " .. s[1] .. ", drawn", #new > 3 and not new[1]:find("^threw"), new[1])
        end
    end
    -- the kind of watch
    W.types = 0
    W.env.ZeD.Settings = nil
    local a, pl = W.Z.Watch.beltWatch(W.players[0])
    for _ = 1, 5 do W.Z.Watch.beltWatch(W.players[0]) end
    check("WATCH: its kind is asked at most once", W.types <= 1, W.types)
    check("WATCH: and is right", a == W.item and pl == "digital_black", pl)
    local item2 = { is = { AlarmClockClothing = true } }
    function item2:getFullType() W.types = W.types + 1; return "Base.WristWatch_Right_DigitalRed" end
    function item2:isDigital() return true end
    W.players[1] = J({ getWornItems = function() return JL({ J({ getItem = item2, getLocation = "base:rightwrist" }) }) end, getPlayerNum = 1 })
    W.types = 0
    for _ = 1, 5 do W.Z.Watch.beltWatch(W.players[0]); W.Z.Watch.beltWatch(W.players[1]) end
    check("WATCH: a second player's is asked once too, and does not put the first's out", W.types <= 1, W.types)
    check("WATCH: each its own", select(2, W.Z.Watch.beltWatch(W.players[0])) == "digital_black" and select(2, W.Z.Watch.beltWatch(W.players[1])) == "timez_red")
    W.Z.Watch.register { plate = "digital_gold", items = { "Base.WristWatch_Left_DigitalBlack" } }
    check("WATCH: an add-on's own registration counts at once", select(2, W.Z.Watch.beltWatch(W.players[0])) == "digital_gold")
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE ACTION BAR'S WORDS (c21-S1)
-- ---------------------------------------------------------------------------------------------------------------
do
    local function bar(root)
        local W = world(root)
        W.base.ISBaseTimedAction = { Type = "ISBaseTimedAction", perform = noop, stop = noop, update = noop, start = noop, forceStop = noop, begin = noop }
        W.load(C .. "ZeD_Panel.lua"); W.load(C .. "ZeD_ActionBar.lua")
        return W, W.Z.ActionBar
    end
    local W, AB = bar(ROOT)
    local V, BB; if OLD then V, BB = bar(OLD) end
    -- a game action, a mod's own, a mod's made from a game's, a type that says no verb
    local function actions(env, ABx)
        local baseA = { Type = "ISBaseTimedAction" }; baseA.__index = baseA
        local known; for k in pairs(ABx.LABELS) do if not known or k < known then known = k end end
        local game = setmetatable({ Type = known }, baseA); game.__index = game
        local mine = setmetatable({ Type = "ISPolishBootsAction" }, baseA); mine.__index = mine
        local from = setmetatable({ Type = "MyFancyThing" }, game); from.__index = from
        local bare = setmetatable({ Type = "Action" }, baseA); bare.__index = bare
        return { setmetatable({}, game), setmetatable({}, mine), setmetatable({}, from), setmetatable({}, bare), {} }
    end
    local L, M = actions(W.env, AB), V and actions(V.env, BB)
    local autos = 0
    local auto0 = AB.autoLabel
    AB.autoLabel = function(...) autos = autos + 1; return auto0(...) end
    for i, a in ipairs(L) do
        local w = AB.label(a)
        autos = 0
        check("BAR: action " .. i .. ", the same words again", AB.label(a) == w and type(w) == "string" and w ~= "", w)
        check("BAR: action " .. i .. ", not worked out again", i == 5 or autos == 0, autos)
        if V then check("BAR: action " .. i .. ", the words as before", w == BB.label(M[i]), w) end
    end
    -- the same type on another class (a mod loaded its file again, made from a game's action this time)
    local other = setmetatable({ Type = "ISPolishBootsAction" }, getmetatable(L[1])); other.__index = other
    check("BAR: the same name on another class is looked at anew", AB.label(setmetatable({}, other)) == AB.label(L[1]))
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE CONTAINER STRIPS' STAMP (c20-S1)
-- ---------------------------------------------------------------------------------------------------------------
do
    local W = world(ROOT, { C .. "StripDecorators.lua" })
    local X = W.Z.StripDecorators
    local runs = 0
    X.add("char", "t", function() runs = runs + 1 end)
    local win, inv = {}, {}
    X.run({}, win, "char", { inventory = inv }, 0, 0, 1, 1)
    check("STRIP: the decorator runs and nothing is kept on the window", runs == 1 and win._stripDecorated == nil)
    win._stripDecorated = {}
    X.run({}, win, "char", { inventory = inv }, 0, 0, 1, 1)
    check("STRIP: a check that asks gets its stamp", win._stripDecorated[inv] ~= nil and win._stripDecorated[inv].t == true)
end

-- ---------------------------------------------------------------------------------------------------------------
-- MESSAGES: the window's kept layout, the balloons' lines, the unread count, the notice's one walk
-- ---------------------------------------------------------------------------------------------------------------
local function msgWorld(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "Balloon.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Bubbles.lua",
        C .. "ZeD_Messages.lua", C .. "ZeD_MessagesWindow.lua", C .. "ZeD_ErrorBox.lua" })
    W.players[0] = J({ getPlayerNum = 0, isDead = false })
    local M = W.Z.Messages
    M.sources, M.toasts = {}, {}
    for i = 1, 25 do
        M.add("Farming Mod", "mods", { text = "The tomatoes in row " .. i .. " want water before the evening, and the seedlings behind the shed want it too.", at = "9:0" .. (i % 10) })
    end
    M.add("Other Mod", "mods", { text = "Hello." })
    M.toasts = {}
    W.M = M
    W.built = 0
    local cls = W.env.ZeD_MessagesWindow
    local b0 = cls.buildCards
    cls.buildCards = function(...) W.built = W.built + 1; return b0(...) end
    W.win = cls:new(0)
    W.win:createChildren()
    W.win.sel = "Farming Mod"
    -- the layout as words
    function W.lay()
        W.frame()
        W.built = 0
        local ok, e = pcall(W.win.layout, W.win)
        if not ok then return { "threw " .. tostring(e) } end
        local g, t = W.win._g, {}
        local function put(kind, o)
            local s = kind
            for _, k in ipairs({ "id", "x", "y", "w", "h", "text", "label" }) do s = s .. " " .. tostring(o[k]) end
            if o.lines then for _, l in ipairs(o.lines) do s = s .. "/" .. tostring(type(l) == "table" and (l.text or l[1]) or l) end end
            t[#t + 1] = s
        end
        for _, o in ipairs(g.cards) do put("card", o) end
        for _, o in ipairs(g.btns) do put("btn", o) end
        for _, o in ipairs(g.foot or {}) do put("foot", o) end
        t[#t + 1] = "at " .. W.win.x .. " " .. W.win.y .. " " .. W.win.width .. " " .. W.win.height .. " scroll " .. W.win.scroll .. " of " .. tostring(W.win._maxS)
        return t
    end
    return W
end
do
    local W = msgWorld(ROOT)
    local V = OLD and msgWorld(OLD) or nil
    local t = W.lay()
    check("MESSAGES: the window lays out", #t > 10 and not t[1]:find("^threw"), t[1])
    W.lay()
    check("MESSAGES: a still frame builds no card", W.built == 0, W.built)
    W.frame(260); W.lay()
    check("MESSAGES: a quarter of a second on, once", W.built > 0)
    local STEPS = {
        { "as it was", function() end },
        { "scrolled", function(w) w.win.scroll = 60 end },
        { "scrolled past the end", function(w) w.win.scroll = 99999 end },
        { "back to the top", function(w) w.win.scroll = 0 end },
        { "a new note", function(w) w.M.add("Farming Mod", "mods", { text = "Rain." }) end, true },
        { "a note put in straight, as a mod may", function(w) table.insert(w.M.sources["Farming Mod"].items, 1, { text = "In by hand.", read = true }) end, true },
        { "another source picked", function(w) w.win.sel = "Other Mod" end, true },
        { "and back", function(w) w.win.sel = "Farming Mod" end, true },
        { "Delete's question", function(w) w.win.asking = true end, true },
        { "answered", function(w) w.win.asking = nil end, true },
        { "another theme", function(w) w.Z.applyTheme("light", "blue", "small") end, true },
        { "another text size", function(w) w.Z.applyTheme("light", "blue", "large") end, true },
        { "the test language", function(w) w.Z._trState = w.Z._trState or {}; w.Z._trState.on = true; w.Z._trGen = (w.Z._trGen or 0) + 1 end, true },
        { "a press on a card", function(w) w.win:pressCard({ msg = w.M.sources["Farming Mod"].items[1], id = "x" }) end, true },
    }
    for _, s in ipairs(STEPS) do
        W.lay()
        pcall(s[2], W)
        local new = W.lay()
        if s[3] then check("MESSAGES: " .. s[1] .. ", laid out at once", W.built > 0) end
        if s[1]:find("^scrolled") or s[1]:find("^back to") then check("MESSAGES: " .. s[1] .. ", nothing built", W.built == 0, W.built) end
        -- (past the end the old one drew one frame out of place before it pulled the scroll back)
        if V then V.lay(); pcall(s[2], V); if s[1] == "scrolled past the end" then V.lay() end; check("MESSAGES: " .. s[1] .. ", as before", same(new, V.lay())) end
    end

    -- (the cards got shorter under a scroll at the end: they stand where a layout made anew puts them, on the first frame
    -- and on the kept ones after it)
    local N = msgWorld(ROOT)
    N.lay(); N.win.scroll = 99999; N.lay()
    local items = N.M.sources["Farming Mod"].items
    while #items > 12 do table.remove(items) end
    local cut, kept = N.lay(), nil
    check("MESSAGES: fewer notes under a scroll at the end, laid out at once", N.built > 0)
    kept = N.lay()
    check("MESSAGES: and kept", N.built == 0, N.built)
    N.win._keep = nil
    local anew = N.lay()
    check("MESSAGES: the cards in their places on the first frame", same(cut, anew))
    check("MESSAGES: and on the next", same(kept, anew))
    -- (Copied on a card's button ends by the clock, its card there or not)
    N.win.sel = "Farming Mod"; N.lay()
    pcall(N.win.pressCard, N.win, { copy = true, msg = items[1], id = 1 })
    check("MESSAGES: Copied is up", N.win._copied ~= nil)
    N.win.sel = "Other Mod"
    N.frame(60000); N.lay(); N.lay(); N.lay()
    check("MESSAGES: with its card gone the layout is kept again after it", N.win._copied == nil and N.built == 0, N.built)

    -- the unread count, with a hundred notes over the head
    local U = msgWorld(ROOT)
    U.M.sources["Over your head"] = { name = "Over your head", kind = "halo", items = {} }
    local walked = 0
    local kept1 = { __index = function(_, k) if k == "read" then walked = walked + 1; return true end end }
    for i = 1, 100 do U.M.sources["Over your head"].items[i] = setmetatable({ text = "+1" }, kept1) end
    U.M.sources["Bad Mod"] = { name = "Bad Mod", kind = "err", items = { { text = "oops", count = 3, texts = {} }, { text = "again", count = 2, texts = {}, read = true } } }
    local n, err = U.M.unread()
    check("UNREAD: the notes and the error, the notes over the head never", n == 27 and err == true, tostring(n) .. " " .. tostring(err))
    check("UNREAD: and those are not gone through", walked == 0, walked)
    -- the notice: one walk gives what its four gave
    local E = U.Z.ErrorBox
    E._note = U.env.ISPanel:new(0, 0, 1, 1)
    E._seen, E._mkOurs, E._mkOthers, E._mkBy = nil, nil, nil, nil
    local got
    local m0, w0 = E.markStep, E.wanted
    local wants
    E.markStep = function(now, tl) got = tl; return m0(now, tl) end
    E.wanted = function(now, tl) wants = w0(now, tl); return wants end
    E.frame()
    local ours, others = E.errorTotals()
    check("NOTICE: its one walk counts as the old ones", got ~= nil and got.n == E.arrivals() and got.un == (U.M.unread()) and got.ours == ours and got.others == others
        and got.by["Bad Mod"] == 5 and E.errorsBySource()["Bad Mod"] == 5)
    local first = got.by
    U.M.sources["Bad Mod"].items[1].count = 9
    U.frame(); E.frame()
    check("NOTICE: an error's count going up is seen on the next frame, its source in front", E._mk.phase == "up" and E._mk.count == 6 and E._mk.src[1] == "Bad Mod",
        tostring(E._mk.phase) .. " " .. tostring(E._mk.count))
    check("NOTICE: and it shows", wants == true)
    U.frame(); E.frame(); U.frame(); E.frame()
    check("NOTICE: two tables take turns", got.by == first or got.spare == first)

    -- the balloons' lines
    local function toasts(root)
        local w = msgWorld(root)
        w.wraps = 0
        local Bb = w.Z.Bubbles
        local l0 = Bb.noticeLines
        Bb.noticeLines = function(...) w.wraps = w.wraps + 1; return l0(...) end
        w.t = { head = "Errors", source = "Bad Mod", text = "3 errors", kind = "crit" }
        w.M.toasts = { w.t, { head = "Guide", source = "Guide", text = "Bare: a tip that stands alone.", kind = "info" } }
        w.Z.MessagesWindow.noticeAnchor = function() return 900, 1000, true end
        w.box = w.env.ZeD_MessagesToasts:new(0)
        w.box._vis = true
        function w.show()
            w.frame(); w.wraps = 0
            local ok, e = pcall(w.box.prerender, w.box)
            if ok and w.box.render then ok, e = pcall(w.box.render, w.box) end
            if not ok then w.drawn = { "threw " .. tostring(e) } end
            for _, it in ipairs(w.box._list or {}) do
                local s = "toast " .. tostring(it.tw)
                for _, l in ipairs(it.lines or {}) do s = s .. "/" .. tostring(type(l) == "table" and (l.text or l.s or l[1]) or l) end
                w.drawn[#w.drawn + 1] = s
            end
            return w.drawn
        end
        return w
    end
    local A, B = toasts(ROOT), OLD and toasts(OLD) or nil
    local d = A.show()
    check("TOASTS: two balloons draw", #(A.box._list or {}) == 2 and not d[1]:find("^threw"), d[1])
    A.show()
    check("TOASTS: their lines are wrapped once", A.wraps == 0, A.wraps)
    local T2 = {
        { "as they were", function() end, 0 },
        { "an error's count up", function(w) w.t.text = "4 errors" end, 1 },
        { "another head", function(w) w.t.head = "More errors" end, 1 },
        { "a long one", function(w) w.t.long = true end, 1 },
        { "bare", function(w) w.t.bare = true end, 1 },
        { "another language", function(w) w.Z._trGen = (w.Z._trGen or 0) + 1 end, 2 },
    }
    for _, s in ipairs(T2) do
        s[2](A)
        local new = A.show()
        check("TOASTS: " .. s[1] .. ", wrapped as often as wanted", A.wraps == s[3], A.wraps)
        if B then s[2](B); check("TOASTS: " .. s[1] .. ", as before", same(new, B.show())) end
    end
    A.M.toasts = {}
    A.show()
    local l1 = A.box._list
    A.show()
    check("TOASTS: with none, nothing is made", A.box._list == l1 and #l1 == 0)
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE BELT: the bag button's bag, a drag over the slots, the PvP marker (c22-S2)
-- ---------------------------------------------------------------------------------------------------------------
local function beltWorld(root)
    local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "Balloon.lua", C .. "ZeD_Panel.lua", C .. "ZeD_Belt.lua" })
    W.asks = {}
    local function count(k) W.asks[k] = (W.asks[k] or 0) + 1 end
    W.main = { name = "main" }
    W.worn, W.inv, W.md = {}, {}, {}
    function W.item(t)
        t.getCategory = function() count("category"); return t.bag and "Container" or "Item" end
        t.getInventory = function() return t.bag end
        t.getContainer = function() return t.at or W.main end
        t.getID = function() return t.id end
        t.getFullType = function() return t.ft end
        t.getName = function() return t.name end
        t.getTex = function() return { name = t.name } end
        t.getAttachmentType = function() count("attachment"); return t.att end
        t.isBroken = function() return t.broken == true end
        t.getScriptItem = function() count("hand"); return nil end
        t.IsWeapon = function() return t.weapon == true end
        t.getCondition = function() return t.cond or 10 end
        t.IsFood = function() return t.food == true end
        t.IsClothing = function() return false end
        return t
    end
    W.main.getItems = function() return JL(W.inv) end
    local p = {
        getInventory = function() return W.main end, getModData = function() return W.md end, getPlayerNum = function() return 0 end,
        getWornItems = function() local t = {}; for i, it in ipairs(W.worn) do t[i] = { getItem = function() return it end } end; return JL(t) end,
        getPrimaryHandItem = function() return W.pri end, getSecondaryHandItem = function() return W.sec end,
        isEquipped = function(_, it)
            count("equipped")
            for _, x in ipairs(W.worn) do if x == it then return true end end
            return it == W.pri or it == W.sec
        end,
    }
    W.p, W.players[0] = p, p
    for i = 1, 200 do W.inv[i] = W.item({ id = i, ft = "Base.Nails", name = "Nails" }) end
    W.B = W.Z.Belt
    function W.chosen() W.B._bagCache = {}; W.asks = {}; local e = W.B.bagChosen(p, 0); return tostring(e.id) .. " " .. tostring(e.name) .. " " .. tostring(e.ftype) .. " " .. tostring(e.inv and e.inv.name) .. " " .. tostring(e.tex and e.tex.name) end
    return W
end
do
    local W, V = beltWorld(ROOT), OLD and beltWorld(OLD) or nil
    local CASES = {
        { "nothing picked", function() end },
        { "a worn pack picked", function(w)
            w.pack = w.item({ id = 901, ft = "Base.Bag_ALICEpack", name = "ALICE Pack", bag = { name = "packInv" } })
            w.inv[#w.inv + 1] = w.pack; w.worn[1] = w.pack; w.md.ZeD_BeltBag = { id = 901, type = "Base.Bag_ALICEpack" } end },
        { "taken off", function(w) w.worn[1] = nil end },
        { "the same kind of bag on in its place", function(w)
            w.two = w.item({ id = 902, ft = "Base.Bag_ALICEpack", name = "Second Pack", bag = { name = "twoInv" } })
            w.inv[#w.inv + 1] = w.two; w.worn[1] = w.two end },
        { "that, and a third of the kind in the hands", function(w)
            w.three = w.item({ id = 903, ft = "Base.Bag_ALICEpack", name = "Third Pack", bag = { name = "threeInv" } })
            table.insert(w.inv, 1, w.three); w.pri, w.sec = w.three, w.three end },
        { "the picked one in the off hand", function(w) w.pri, w.sec = nil, w.pack end },
        { "a bag worn that is not in his inventory", function(w) w.sec, w.worn[1] = nil, w.pack; w.pack.at = { name = "elsewhere" }; for i = #w.inv, 1, -1 do if w.inv[i] == w.pack then table.remove(w.inv, i) end end end },
        { "the pick cleared", function(w) w.md.ZeD_BeltBag = nil end },
    }
    for _, c in ipairs(CASES) do
        c[2](W)
        local new = W.chosen()
        if c[1]:find("third") then check("BAG: " .. c[1] .. ": the whole list says which", (W.asks.category or 0) >= 200)
        else check("BAG: " .. c[1] .. ": the inventory is not gone through", (W.asks.category or 0) < 6 and (W.asks.equipped or 0) == 0, W.asks.category) end
        if V then c[2](V); local old = V.chosen(); check("BAG: " .. c[1] .. ": the same bag as before", new == old, new .. " | " .. old) end
    end

    -- a drag of a hundred things that fit nowhere, over five slots and two hands
    local function dragWorld(w)
        w.d = {}
        for i = 1, 100 do w.d[i] = w.inv[i]; w.d[i].food = true end
        w.base.ISMouseDrag = { dragging = w.d }
        w.made = 0
        w.base.ISInventoryPane = { getActualItems = function(d) w.made = w.made + 1; local t = {}; for i, x in ipairs(d) do t[i] = x end; return t end }
        local slots = {}
        for i = 1, 5 do slots[i] = { slotType = "S" .. i, def = { attachments = {} } } end
        local hb = { chr = w.p, availableSlot = slots, attachedItems = {} }
        function hb:canBeAttached(slot, it) w.fitAsk = (w.fitAsk or 0) + 1; return it.att == slot.slotType end
        w.B.hotbar = function() return hb end
        w.hud = setmetatable({ playerNum = 0 }, { __index = w.env.ZeD_BeltHUD })
        w.boxes = { { kind = "hand", which = "p" }, { kind = "hand", which = "s" } }
        for i = 1, 5 do w.boxes[#w.boxes + 1] = { kind = "slot", i = i, s = {} } end
        function w.states(items)
            w.asks = {}
            local t = {}
            for i, b in ipairs(w.boxes) do local st, it = w.hud:_dropState(b, items or w.items); t[i] = tostring(st) .. ":" .. tostring(it and it.id) end
            return table.concat(t, " ")
        end
    end
    dragWorld(W); if V then dragWorld(V) end
    -- (the belt's own reading of the drag is a local function: its kept list is B._drag, filled as it fills it)
    W.items = { unpack(W.d) }
    W.B._drag = { d = W.d, n = #W.d, at = W.ms, items = W.items }
    local s1 = W.states()
    local asked = (W.asks.attachment or 0) + (W.asks.hand or 0)
    check("DRAG: every item is asked its attachment once, not once a slot", W.asks.attachment == 100 and W.asks.hand <= 200, asked)
    W.frame(); local s2 = W.states()
    check("DRAG: the next frame asks nothing", (W.asks.attachment or 0) + (W.asks.hand or 0) == 0 and s2 == s1)
    if V then
        V.items = V.d
        check("DRAG: the same answers as before", s1 == V.states(), s1)
        print("  (a hundred things dragged over five slots and two hands: " .. ((V.asks.attachment or 0) + (V.asks.hand or 0)) .. " questions a frame before, " .. asked .. " four times a second now)")
    end
    W.items[7].att = "S3"
    W.frame(1100); local s3 = W.states()
    check("DRAG: a thing that fits is found, in its own slot", s3 == "no:nil no:nil no:nil no:nil fit:" .. W.items[7].id .. " no:nil no:nil", s3)
    W.boxes[5].s.item = W.items[7]
    check("DRAG: a slot that now holds it is asked anew", W.states() == "no:nil no:nil no:nil no:nil no:nil no:nil no:nil")
    W.items[7].att = nil; W.items[9].food = false
    W.B._drag = nil
    check("DRAG: a drop asks everything anew", W.hud:_dropAsk(W.boxes[1], W.items) == "fit" and W.hud:_dropAsk(W.boxes[5], W.items) == "no")

    -- the PvP marker's words
    local states = 0
    local pv = { on = true, left = 0, zone = false }
    W.base.isClient = function() return true end
    W.Z.ServerTab = { pvpState = function() states = states + 1; return pv end }
    local a = W.B.pvpWords(W.p)
    for _ = 1, 10 do W.frame(16); W.B.pvpWords(W.p) end
    check("PVP: ten frames ask once", states == 1 and a == EN.UI_ZeD_Srv_PvPOn, tostring(states) .. " " .. tostring(a))
    pv = { on = false, left = 7, zone = true }
    W.frame(250)
    check("PVP: a change shows within a quarter of a second", W.B.pvpWords(W.p) == EN.UI_ZeD_Srv_PvPOff .. " 7|z" and W.B._pvpOf[0] == pv)
    pv = nil
    W.frame(250)
    check("PVP: off with the server's safety system", W.B.pvpWords(W.p) == nil and W.B._pvpOf[0] == nil)
    W.frame(16); states = 0; W.B.pvpWords(W.p)
    check("PVP: and that is kept too", states == 0)
    W.B.pvpWords({ getPlayerNum = function() return 0 end })
    check("PVP: another character is asked at once", states == 1)
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE HINT STRIP'S FILE (c29-S1)
-- ---------------------------------------------------------------------------------------------------------------
do
    local function hints(root)
        local W = world(root)
        W.base.ISButtonPrompt = { openDoor = noop }
        W.load(C .. "ZeD_Panel.lua"); W.load(C .. "ZeD_HintStrip.lua")
        W.Z.Compat = W.Z.Compat or {}
        W.H = W.Z.HintStrip
        return W
    end
    local W = hints(ROOT)
    local H = W.H
    W.writes = 0
    for _ = 1, 40 do H.used(W.base.ISButtonPrompt.openDoor, "Open") end
    local n = W.writes
    check("HINT: a spent hint stops writing", n > 0 and n < 40 and H.uses.openDoor == n, n)
    for _ = 1, 40 do H.used("rightclick", "rightclick") end
    check("HINT: each hint counts for itself", W.writes == 2 * n, W.writes)
    if OLD then
        local V = hints(OLD)
        V.writes = 0
        for _ = 1, 40 do V.H.used(V.base.ISButtonPrompt.openDoor, "Open") end
        check("HINT: before, every press wrote", V.writes == 40, V.writes)
    end
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE TRADE'S LIST (c41-S1)
-- ---------------------------------------------------------------------------------------------------------------
do
    local function trade(root)
        local W = world(root)
        W.base.ItemType, W.base.ItemTag = { KEY_RING = "kr" }, { KEY_RING = "kr" }
        W.base.SandboxVars = {}
        W.base.getServerOptions = function() return J({ getInteger = 20, getOptionByName = J({ getValue = 20 }) }) end
        W.load(C .. "ZeD_Trade.lua")
        W.inv, W.worn, W.asked = {}, {}, 0
        function W.item(id, name, t)
            t = t or {}
            t.id = id
            function t:getID() return id end
            function t:isWorn() return false end
            function t:isFavorite() W.asked = W.asked + 1; return t.fav == true end
            function t:isHidden() return false end
            function t:getName() return name end
            function t:isItemType() return false end
            function t:hasTag() return false end
            return t
        end
        for i = 1, 60 do W.inv[i] = W.item(i, "Thing " .. (i % 7)) end
        W.p = { getIndex = function() return 0 end, getPlayerNum = function() return 0 end,
            getInventory = function() return { getItems = function() return JL(W.inv) end } end,
            getWornItems = function() local t = {}; for i, it in ipairs(W.worn) do t[i] = { getItem = function() return it end } end; return JL(t) end,
            getPrimaryHandItem = function() return W.pri end, getSecondaryHandItem = function() return nil end,
            isEquipped = function(_, it) if it == W.pri then return true end; for _, x in ipairs(W.worn) do if x == it then return true end end; return false end,
            isEquippedClothing = function() return false end }
        W.hot = { attachedItems = {} }
        W.base.getPlayerHotbar = function() return W.hot end
        local cls = W.Z.Trade.Session
        W.s = setmetatable({ player = W.p, your = {}, his = {}, open = true }, cls and { __index = cls } or getmetatable(W.Z.Trade._protoForSim or {}))
        function W.groups()
            local t = {}
            for _, g in ipairs(W.s.groups or {}) do t[#t + 1] = g.name .. "x" .. #g.items .. tostring(g.equipped) .. tostring(g.inHotbar and true) end
            table.sort(t)
            return table.concat(t, ",")
        end
        return W
    end
    local W = trade(ROOT)
    local V = OLD and trade(OLD) or nil
    check("TRADE: the session's own functions are reachable", W.s.regroup ~= nil and W.s.rebuild ~= nil)
    if W.s.regroup then
        W.s:regroup()
        local g0 = W.s.groups
        W.asked = 0
        for _ = 1, 3 do W.frame(250); W.s:regroup() end
        check("TRADE: three looks with nothing changed go through nothing", W.asked == 0 and W.s.groups == g0, W.asked)
        W.frame(300); W.s:regroup()
        check("TRADE: a second on, once", W.asked > 0)
        local STEPS = {
            { "an item more", function(w) w.inv[#w.inv + 1] = w.item(100, "Rope") end },
            { "one gone and one come", function(w) table.remove(w.inv, 1); w.inv[#w.inv + 1] = w.item(101, "Tape") end },
            { "one in the hand", function(w) w.pri = w.inv[3] end },
            { "one put on", function(w) w.worn[1] = w.inv[4] end },
            { "another worn in its place", function(w) w.worn[1] = w.inv[5] end },
            { "one on the hotbar", function(w) w.hot.attachedItems[2] = w.inv[6] end },
            { "one on the offer", function(w) w.s.your[1] = w.inv[7] end },
            { "another offered in its place", function(w) w.s.your[1] = w.inv[8] end },
            { "off the offer", function(w) w.s.your[1] = nil end },
        }
        for _, s in ipairs(STEPS) do
            W.frame(16); W.s:regroup()
            s[2](W)
            W.asked = 0
            W.frame(16); W.s:regroup()
            check("TRADE: " .. s[1] .. ": the list is made again at once", W.asked > 0)
            if V then s[2](V); V.s:rebuild(); check("TRADE: " .. s[1] .. ": as before", W.groups() == V.groups(), W.groups() .. " | " .. V.groups()) end
        end
        W.frame(16); W.s:regroup()
        W.inv[10].fav = true
        W.frame(1000); W.s:regroup()
        if V then V.inv[10].fav = true; V.s:rebuild(); check("TRADE: a favorite made with nothing else changed, within a second", W.groups() == V.groups()) end
    end
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE DASH'S CONTROLS (c27-S2)
-- ---------------------------------------------------------------------------------------------------------------
do
    local function dash(root)
        local W = world(root, { C .. "ZeD_PixelParts.lua", C .. "ZeD_Plate.lua", C .. "ZeD_Panel.lua" })
        W.Z.RadioOps = W.Z.RadioOps or {}
        W.load(C .. "DashPx.lua"); W.load(C .. "ZeD_RadioOps.lua"); W.load(C .. "ZeD_Dashboard.lua")
        W.d = setmetatable({ playerNum = 0, _driver = true, _s = 2, _hit = {}, _elements = {} }, { __index = W.env.ZeD_Dashboard })
        W.did = {}
        W.d._fire = function(_, id, sec) W.did[#W.did + 1] = id .. ":" .. tostring(sec) end
        W.d._release = function() W.did[#W.did + 1] = "release" end
        W.d._unregister = function() W.did[#W.did + 1] = "unregister" end
        function W.controls(st, pad)
            W.d._pad = pad
            W.d._hit, W.d._elements, W.did = {}, {}, {}
            for i, id in ipairs({ "ignition", "lights", "heat", "odoButton", "doors", "tune" }) do W.d:_control(id, i * 10, 5, 8, 6, st, id ~= "doors") end
            local t = {}
            for _, e in ipairs(W.d._elements) do
                e.onActivate(W.d, e)
                if e.onContextMenu then e.onContextMenu(W.d, e) end
                e.onCancel(W.d, e)
                t[#t + 1] = table.concat({ e.id, e.x, e.y, e.w, e.h, tostring(e.promptA), tostring(e.promptX), tostring(e.promptB), table.concat(W.did, "+") }, " ")
                W.did = {}
            end
            t[#t + 1] = #W.d._hit .. " hits"
            return t
        end
        return W
    end
    local W, V = dash(ROOT), OLD and dash(OLD) or nil
    local states = { { "the key out", {} }, { "the key in", { keysIn = true } }, { "running, the trip up", { keysIn = true, started = true, running = true, odoTrip = true } } }
    for _, s in ipairs(states) do
        for _, pad in ipairs({ false, true }) do
            local new = W.controls(s[2], pad)
            check("DASH: " .. s[1] .. ": its controls", #new == 6, #new)
            if V then check("DASH: " .. s[1] .. (pad and ", on a pad" or "") .. ": the presses do what they did", same(new, V.controls(s[2], pad))) end
        end
    end
    W.controls({}, true)
    local a = W.d._elements[1]
    W.controls({}, true)
    local b = W.d._elements[1]
    check("DASH: no function is made for a control's frame", a ~= b and a.onActivate == b.onActivate and a.onContextMenu == b.onContextMenu and a.onCancel == b.onCancel
        and b.onActivate == W.d._elements[2].onActivate)
end

-- ---------------------------------------------------------------------------------------------------------------
-- THE CHAT'S TABS (c25-S1)
-- ---------------------------------------------------------------------------------------------------------------
do
    local W = world(ROOT)
    local asks, inFac, admin = 0, false, false
    W.base.Faction = { getPlayerFaction = function() asks = asks + 1; return inFac and {} or nil end }
    W.base.SafeHouse = { hasSafehouse = function() return nil end }
    W.players[0] = J({ getRole = function() return J({ hasAdminPower = function() return admin end, hasCapability = function() return admin end }) end, getPlayerNum = 0, getUsername = "a" })
    W.load(C .. "ZeD_Panel.lua"); W.load(C .. "ZeD_Chat.lua")
    local Ch = W.Z.Chat
    local function ids(t) local s = {}; for i, x in ipairs(t) do s[i] = x.id end; return table.concat(s, ",") end
    local a = Ch.tabsShown()
    local n = asks
    for _ = 1, 30 do W.frame(16); Ch.tabsShown() end
    check("CHAT: half a second of frames asks the server's lists once", asks == n and n > 0, asks)
    check("CHAT: the same tabs as asked for a player", ids(a) == ids(Ch.tabsShown(W.players[0])), ids(a))
    inFac = true
    W.fire("SyncFaction")
    check("CHAT: a faction's change counts at once", ids(Ch.tabsShown()) ~= ids(a) and ids(Ch.tabsShown()) == ids(Ch.tabsShown(W.players[0])), ids(Ch.tabsShown()))
    inFac = false
    W.frame(1000)
    check("CHAT: anything else within a second", ids(Ch.tabsShown()) == ids(a))
    inFac = true
    W.players[0] = J({ getRole = function() return nil end, getPlayerNum = 0, getUsername = "b" })
    check("CHAT: another character is asked at once", ids(Ch.tabsShown()) ~= ids(a))
end

-- ---------------------------------------------------------------------------------------------------------------
-- WHILE PAUSED: what lies over the middle of the screen
-- ---------------------------------------------------------------------------------------------------------------
do
    local function paused(root)
        local W = world(root)
        W.load(C .. "ZeD_PausedNotice.lua")
        W.paused, W.taken = true, 0
        W.uis = {}
        W.base.UIManager.getUI = function() return JL(W.uis) end
        function W.ui(x, y, w, h, takes, vis)
            local u = { isVisible = function() return vis ~= false end, getAbsoluteX = function() return x end, getAbsoluteY = function() return y end,
                getWidth = function() return w end, getHeight = function() return h end,
                isConsumeMouseEvents = function() W.taken = W.taken + 1; if takes == "none" then error("no such") end; return takes end }
            W.uis[#W.uis + 1] = u
            return u
        end
        W.PN = W.Z.PausedNotice
        return W
    end
    local W, V = paused(ROOT), OLD and paused(OLD) or nil
    local function each(fn) fn(W); if V then fn(V) end end
    local STEPS = {
        { "a hundred pieces beside the middle", function(w) for i = 1, 100 do w.ui(i, 10, 20, 20, true) end end, false },
        { "a see-through one over it", function(w) w.ui(0, 0, 1920, 1080, false) end, false },
        { "a hidden window over it", function(w) w.ui(700, 300, 600, 500, true, false) end, false },
        { "a window over it", function(w) w.ui(700, 300, 600, 500, true) end, true },
    }
    for _, s in ipairs(STEPS) do
        each(s[2])
        each(function(w) w.taken = 0 end)
        check("PAUSED: " .. s[1], W.PN.wanted(nil) == s[3])
        check("PAUSED: " .. s[1] .. ": only the pieces over the middle are asked", W.taken <= 2, W.taken)
        if V then check("PAUSED: " .. s[1] .. ": as before", V.PN.wanted(nil) == s[3]) end
    end
    W.uis = {}; W.ui(700, 300, 600, 500, "none")
    check("PAUSED: a piece that can't be asked counts as a window, as before", W.PN.wanted(nil) == true)
end

-- ---------------------------------------------------------------------------------------------------------------
-- MOODLE FRAMEWORK'S NAMES, and the small ones (c39-S6, c39-S5, c23-S2)
-- ---------------------------------------------------------------------------------------------------------------
if io.open(ROOT .. C .. "ZeD_MoodleFrameworks.lua", "rb") then   -- (1.2's file)
    local W = world(ROOT)
    local sorts = 0
    W.base.table = setmetatable({ sort = function(...) sorts = sorts + 1; return table.sort(...) end }, { __index = table })
    local store = {}
    W.base.MF = { MoodlesStorage = { [0] = store } }
    local function moodle(name)
        store[name] = { name = name, addedToUIManager = true, width = 32, isVisible = function() return true end, getGoodBadNeutral = function() return 1 end,
            getLevel = function() return 1 end, getPicture = function() return {} end, getTitle = function() return name end, getDescription = function() return "" end }
    end
    for _, n in ipairs({ "Wet", "Bald", "Tired", "Mad" }) do moodle(n) end
    W.load(C .. "ZeD_MoodleFrameworks.lua")
    local F = W.Z.MoodleFrameworks
    local function list() local o = {}; F.list(nil, 0, 32, o); local t = {}; for i, e in ipairs(o) do t[i] = e.name end; return table.concat(t, ",") end
    check("MOODLES: by name", list() == "Bald,Mad,Tired,Wet", list())
    sorts = 0
    for _ = 1, 10 do list() end
    check("MOODLES: put in order once", sorts == 0, sorts)
    moodle("Cold")
    check("MOODLES: a new one in its place", list() == "Bald,Cold,Mad,Tired,Wet" and sorts == 1, list())
    store.Mad = nil
    check("MOODLES: one gone", list() == "Bald,Cold,Tired,Wet", list())
    store.Wet = nil; moodle("Angry")
    check("MOODLES: one gone and one come", list() == "Angry,Bald,Cold,Tired", list())

    -- (a split screen: each player's own store)
    local one = store
    store = {}
    W.base.MF.MoodlesStorage[1] = store
    for _, n in ipairs({ "Zen", "Bold" }) do moodle(n) end
    local function list1() local o = {}; F.list(nil, 1, 32, o); local t = {}; for i, e in ipairs(o) do t[i] = e.name end; return table.concat(t, ",") end
    check("MOODLES: a second player's own", list1() == "Bold,Zen" and list() == "Angry,Bald,Cold,Tired", list1())
    sorts = 0
    for _ = 1, 5 do list(); list1() end
    check("MOODLES: two players do not put each other's out", sorts == 0, sorts)
    store = one

    local X = world(ROOT, { C .. "ZeD_Panel.lua" })
    local function handlers() return #(X.handlers.OnTickEvenPaused or {}), #(X.handlers.OnTick or {}) end
    local p0, t0 = handlers()
    X.load(C .. "ZeD_SplitSpeed.lua")
    local p1, t1 = handlers()
    check("SPLIT: the strip runs once an update", p1 == p0 + 1 and t1 == t0, (p1 - p0) .. " " .. (t1 - t0))

    -- a wreck's seats: their places from the whole car, looked up once a car
    X.load(C .. "ZeD_SeatChooser.lua"); X.load(C .. "ZeD_SeatPopout.lua")
    local looks = 0
    local whole = J({ getFullName = "Base.CarNormal", getPassenger = J({ getPositionById = J({ getOffset = J({ get = function(_, i) return i + 0.5 end }) }) }) })
    X.base.getScriptManager = function() return J({ getVehicle = function(_, n) looks = looks + 1; return n == "Base.CarNormal" and whole or nil end }) end
    X.env.ZeD_SeatChooser.readSeats = function(self) self._seats = { { i = 0 }, { i = 1, ox = 9, oz = 9 } } end
    local function wreck() return J({ getScriptName = "Base.CarNormalSmashedFront" }) end
    local pop = setmetatable({ vehicle = wreck() }, { __index = X.env.ZeD_SeatPopout })
    for _ = 1, 5 do pop:readSeats() end
    check("SEATS: a wreck's whole car is looked up once", looks == 1, looks)
    check("SEATS: the seat with no place takes it from there, the other keeps its own", pop._seats[1].ox == 0.5 and pop._seats[1].oz == 2.5 and pop._seats[2].ox == 9 and pop._filledFrom == "Base.CarNormal")
    pop.vehicle = wreck(); pop:readSeats()
    check("SEATS: another car is looked up anew", looks == 2, looks)
end

print("speed_hud_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
