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
    if OLD then
        local V = balloonWorld(OLD)
        V.draw(tip); V.draw(tip); V.draw(tip)
        check("BALLOON: drawn as before", same(drawn, V.drawn))
        print("  (a frame with a balloon and 120 shortened names: " .. V.n.measure .. " measures before, 0 now)")
    end
end

print("speed_hud_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
