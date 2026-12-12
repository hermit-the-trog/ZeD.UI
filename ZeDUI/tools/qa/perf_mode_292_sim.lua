-- ZeDUI/tools/qa/perf_mode_292_sim.lua  (Dec 5 2026, Build): performance mode (punch 292) with no game running.
-- Loads the real ZeD_Refresh.lua and cuts Settings.lua's game-settings keeper and InputModeDetector.lua's tap
-- latch out of their files, against Lua 5.1 stubs:
--   CLOCK   R.due keeps its beat at Off (41 runs in 10 s at 250 ms), half as often On, a quarter Strong, at any FPS;
--           the level is read once a tick; R.gen goes up when it changes; R.plain is On and Strong only
--   KEEP    On keeps the player's own interface rate and offscreen UI in the file and sets 30 (Strong 20), never
--           faster than the player's own; Off puts both back and empties the file; a crash with the mode on is
--           undone at the next start with Off; a rate the player changed while the mode was on is left alone
--   LATCH   a tap that went down and up between two drawn frames reads as a press once (a click on release lands);
--           a held press reads once; an old press is not taken by a card shown again after a while
-- Run from the repo root:  lua51 ZeDUI/tools/qa/perf_mode_292_sim.lua
-- It prints FAIL lines and a last line "perf_mode_292_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]perf_mode_292_sim%.lua$", "")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end

local function readFile(rel)
    local f = io.open(ROOT .. rel, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
local function cut(src, a, b)
    local i = src:find(a, 1, true)
    if not i then return nil end
    local j, k = src:find(b, i + #a, true)
    if not j then return nil end
    return src:sub(i, k)
end

-- ===========================================================================
section("CLOCK: ZeD_Refresh.lua")
-- ===========================================================================
local CLOCK = 1e12   -- (past 2^31, as the game's clock is)
function getTimestampMs() return math.floor(CLOCK) end
local LEVEL = 1
ZeD = { Settings = { perfLevel = function() return LEVEL end } }
local okR, errR = pcall(dofile, ROOT .. "42/media/lua/client/ZeD/ZeD_Refresh.lua")
check("ZeD_Refresh.lua loads", okR, errR)
local R = ZeD.Refresh or {}
check("R.due, R.ms, R.factor, R.plain", R.due and R.ms and R.factor and R.plain)

local function runs(level, fps, secs)
    LEVEL = level
    ZeD._nowMs = nil   -- (no tick stamp: the level is read each call)
    local owner, n = {}, 0
    for _ = 1, math.floor(fps * secs) do
        CLOCK = CLOCK + 1000 / fps
        if R.due(owner, "_at", 250) then n = n + 1 end
    end
    return n
end
if R.due then
    for _, fps in ipairs({ 20, 30, 60, 144, 240 }) do
        local off, on, strong = runs(1, fps, 10), runs(2, fps, 10), runs(3, fps, 10)
        check("Off at " .. fps .. " FPS: 40 or 41 runs in 10 s", off >= 40 and off <= 41, off)
        check("On at " .. fps .. " FPS: 20 or 21 runs in 10 s", on >= 20 and on <= 21, on)
        check("Strong at " .. fps .. " FPS: 10 or 11 runs in 10 s", strong >= 10 and strong <= 11, strong)
    end
    -- forced: at once, whatever the level
    LEVEL = 3
    local o = {}
    R.due(o, "_at", 250)
    check("forced runs at once in Strong", R.due(o, "_at", 250, true) == true)
end
if R.factor then
    LEVEL, ZeD._nowMs = 1, nil
    check("factor Off 1", R.factor() == 1)
    check("plain Off false", R.plain() == false)
    LEVEL = 2
    check("factor On 2", R.factor() == 2, R.factor())
    check("ms(250) On 500", R.ms(250) == 500)
    check("plain On true", R.plain() == true)
    LEVEL = 3
    check("factor Strong 4", R.factor() == 4)
    -- read once a tick: the stamp holds the level until the next tick
    ZeD._nowMs = 5
    local g0 = R.gen
    R.factor()
    LEVEL = 1
    check("once a tick: the same tick keeps Strong", R.factor() == 4)
    ZeD._nowMs = 6
    check("the next tick reads Off", R.factor() == 1)
    check("gen goes up when the level changes", R.gen > g0, tostring(g0) .. " -> " .. tostring(R.gen))
    -- a broken setting reads Off
    ZeD.Settings.perfLevel = function() error("boom") end
    ZeD._nowMs = 7
    check("a setting that throws reads Off", R.factor() == 1)
    ZeD.Settings = nil
    ZeD._nowMs = 8
    check("no setting reads Off", R.factor() == 1)
end
local refreshSrc = readFile("42/media/lua/client/ZeD/ZeD_Refresh.lua") or ""
check("no modulo on the clock in ZeD_Refresh.lua", not cut(refreshSrc, "function R.due(", "    return true\nend"):find("%", 1, true))
for _, f in ipairs({ "EquipmentTab", "HealthTab", "IdentityTab", "SkillsTab" }) do
    local s = readFile("42/media/lua/client/ZeD/" .. f .. ".lua") or ""
    check(f .. " takes the shared clock", s:find("local dueMs = ZeD.Refresh.due", 1, true) ~= nil
        and s:find("local function dueMs(", 1, true) == nil)
end

-- ===========================================================================
section("KEEP: Settings.lua's game-settings keeper")
-- ===========================================================================
local setSrc = readFile("42/media/lua/client/ZeD/Settings.lua") or ""
local keeper = cut(setSrc, 'local PERF_FILE = "ZeD_perfmode_was.txt"', "    if changed then pcall(function() core:saveOptions() end) end\nend")
check("the keeper cut from Settings.lua", keeper ~= nil)
check("the setting is in ZeD setup's Look group", (readFile("42/media/lua/client/ZeD/ZeD_MainMenuOptionGroups.lua") or "")
    :find('{ "lookStyle", "radio" }, { "perfMode", "radio" }', 1, true) ~= nil)
check("Apply sets it, and again on the next tick", setSrc:find("perfMode.onChangeApply = function", 1, true) ~= nil
    and setSrc:find("Events.OnFETick.Add(perfNextTick)", 1, true) ~= nil)
check("the menu and a game's start put the stored pick in force", setSrc:find("Events.OnMainMenuEnter.Add(function() pcall(ZeD.Settings.perfApply", 1, true) ~= nil
    and setSrc:find("Events.OnGameStart.Add(function() pcall(ZeD.Settings.perfApply", 1, true) ~= nil)

if keeper then
    local FILE, CORE
    local function fresh(fbo, fps, file)
        FILE = file
        CORE = { fbo = fbo, fps = fps, saves = 0 }
        CORE.getOptionUIFBO = function(self) return self.fbo end
        CORE.getOptionUIRenderFPS = function(self) return self.fps end
        CORE.setOptionUIFBO = function(self, v) self.fbo = v end
        CORE.setOptionUIRenderFPS = function(self, v) self.fps = v end
        CORE.saveOptions = function(self) self.saves = self.saves + 1 end
    end
    local env = setmetatable({
        ZeD = { Settings = {} },
        getCore = function() return CORE end,
        getFileReader = function(name)
            if FILE == nil then return nil end
            local done = false
            return { readLine = function() if done then return nil end; done = true; return FILE end, close = function() end }
        end,
        getFileWriter = function(name)
            local buf = {}
            return { write = function(_, s) buf[#buf + 1] = s end, close = function() FILE = table.concat(buf) end }
        end,
    }, { __index = _G })
    local fn, err = loadstring(keeper, "=perfKeeper")
    check("the keeper compiles", fn ~= nil, err)
    if fn then
        do local e = env; local z = rawget(e, "ZeD"); if type(z) ~= "table" then z = {}; rawset(e, "ZeD", z) end; local c = rawget(z, "Compat"); if c == nil then c = {}; rawset(z, "Compat", c) end; if rawget(c, "fileReader") == nil then rawset(c, "fileReader", function(n) return e.getFileReader(n, false) end) end; if rawget(c, "fileWriter") == nil then rawset(c, "fileWriter", function(n, a) return e.getFileWriter(n, true, a and true or false) end) end end   -- (punch 314: ZeD.Compat's file helpers, over this side's stubs)
        setfenv(fn, env)
        fn()
        local apply = env.ZeD.Settings.perfApply
        check("perfApply defined", type(apply) == "function")
        if apply then
            -- On from the player's own 60 with the offscreen UI off
            fresh(false, 60, nil)
            apply(2)
            check("On: offscreen UI on", CORE.fbo == true)
            check("On: 30 a second", CORE.fps == 30, CORE.fps)
            check("On: the player's own kept", FILE == "0 60 30", FILE)
            check("On: the game's options saved", CORE.saves == 1, CORE.saves)
            apply(2)
            check("On again: nothing changes, nothing saved", CORE.saves == 1 and CORE.fps == 30)
            apply(3)
            check("Strong: 20 a second", CORE.fps == 20)
            check("Strong: the player's own still kept", FILE == "0 60 20", FILE)
            apply(1)
            check("Off: the player's own rate back", CORE.fps == 60, CORE.fps)
            check("Off: the offscreen UI back off", CORE.fbo == false)
            check("Off: the file emptied", FILE == "", FILE)
            apply(1)
            check("Off again: nothing changes", CORE.fps == 60 and CORE.fbo == false)
            -- never faster than the player's own
            fresh(true, 20, nil)
            apply(2)
            check("On with the player's own 20: stays 20", CORE.fps == 20, CORE.fps)
            apply(1)
            check("and Off leaves 20", CORE.fps == 20 and CORE.fbo == true)
            -- a crash with the mode on: the next start with Off puts the player's own back
            fresh(true, 30, "1 120 30")
            apply(1)
            check("after a crash: Off puts 120 back", CORE.fps == 120, CORE.fps)
            check("after a crash: the offscreen UI stays on (it was on)", CORE.fbo == true)
            -- a rate the player changed while the mode was on is theirs
            fresh(true, 15, "1 60 30")
            apply(1)
            check("Off leaves a rate the player picked meanwhile", CORE.fps == 15, CORE.fps)
            -- a bad file is ignored
            fresh(true, 60, "garbage")
            apply(2)
            check("a bad file: the player's own read again", FILE == "1 60 30", FILE)
        end
    end
end

-- ===========================================================================
section("LATCH: InputModeDetector's left press")
-- ===========================================================================
local detSrc = readFile("42/media/lua/client/ZeD/Input/InputModeDetector.lua") or ""
local latch = cut(detSrc, "function Detector.leftDown(owner, key)", "    return down or latched\nend")
check("leftDown cut", latch ~= nil)
check("the press is counted with the game frame's mouse poll",
    detSrc:find("if b == 0 then _leftPressN = _leftPressN + 1 end", 1, true) ~= nil
    and detSrc:find("Events.OnRenderTick.Add(pollMouseButtons)", 1, true) ~= nil)
local cardSrc = readFile("42/media/lua/client/ZeD/ItemCard.lua") or ""
check("the card's back bar and verbs read the latch", cardSrc:find('local downAbs = leftDown(self, "_tapSeenA")', 1, true) ~= nil
    and cardSrc:find('local down = leftDown(self, "_tapSeenB")', 1, true) ~= nil)
if latch then
    local DOWN = false
    local env = setmetatable({ isMouseButtonDown = function() return DOWN end }, { __index = _G })
    local wrap = "local _leftPressN = 0\nlocal Detector = {}\n" .. latch ..
        "\nreturn Detector, function() _leftPressN = _leftPressN + 1 end"
    local fn, err = loadstring(wrap, "=leftDown")
    check("leftDown compiles", fn ~= nil, err)
    if fn then
        do local e = env; local z = rawget(e, "ZeD"); if type(z) ~= "table" then z = {}; rawset(e, "ZeD", z) end; local c = rawget(z, "Compat"); if c == nil then c = {}; rawset(z, "Compat", c) end; if rawget(c, "fileReader") == nil then rawset(c, "fileReader", function(n) return e.getFileReader(n, false) end) end; if rawget(c, "fileWriter") == nil then rawset(c, "fileWriter", function(n, a) return e.getFileWriter(n, true, a and true or false) end) end end   -- (punch 314: ZeD.Compat's file helpers, over this side's stubs)
        setfenv(fn, env)
        local D, press = fn()
        -- the card's click on release, drawn every 50 ms (20 a second), the game frame every 16 ms
        local function frames(script)
            local owner, was, clicks = {}, false, 0
            for f = 1, #script do
                CLOCK = CLOCK + 50
                local ev = script[f]
                if ev == "tap" then press() end         -- down and up between two drawn frames
                if ev == "down" then press(); DOWN = true end
                if ev == "up" then DOWN = false end
                local d = D.leftDown(owner, "_k")
                if was and not d then clicks = clicks + 1 end
                was = d
            end
            return clicks
        end
        check("a tap between frames is one click", frames({ "-", "-", "tap", "-", "-" }) == 1)
        check("a held press is one click", frames({ "-", "down", "-", "-", "up", "-" }) == 1)
        check("two taps far apart are two clicks", frames({ "-", "tap", "-", "-", "tap", "-", "-" }) == 2)
        check("no press, no click", frames({ "-", "-", "-", "-" }) == 0)
        -- an old press: the owner asked long ago, a press since, then it asks again
        local owner = {}
        D.leftDown(owner, "_k")
        CLOCK = CLOCK + 5000
        press()
        CLOCK = CLOCK + 16
        check("an old press is not taken by a card shown again", D.leftDown(owner, "_k") == false)
        check("a new owner takes no press it never saw", D.leftDown({}, "_k") == false)
    end
end

-- ===========================================================================
section("PLAIN: what On and Strong draw plainly")
-- ===========================================================================
local cw = readFile("42/media/lua/client/ZeD/ZeD_CharacterWindow.lua") or ""
check("the Equip figure holds still", cw:find('local still = win._activeTab == "identity" or (ZeD.Refresh and ZeD.Refresh.plain()) or false', 1, true) ~= nil)
local belt = readFile("42/media/lua/client/ZeD/ZeD_Belt.lua") or ""
check("the belt strap plain", belt:find('if strapTexture("mid") and not (ZeD.Refresh and ZeD.Refresh.plain()) then', 1, true) ~= nil)
local bub = readFile("42/media/lua/client/ZeD/ZeD_Bubbles.lua") or ""
check("the clouds without shadows", bub:find("if not plain() then B.cloudShadow(cv, x, y, w, h, a) end", 1, true) ~= nil
    and bub:find("if not noShadow then rectsA(cv, TL.sh, sh, a, ox, oy) end", 1, true) ~= nil)

-- ===========================================================================
section("WORDS: 28 languages")
-- ===========================================================================
local LANGS = { "AR", "CA", "CH", "CN", "CS", "DA", "DE", "EN", "ES", "ES_CL", "ES_MX", "FI", "FR", "HU", "ID", "IT",
    "JP", "KO", "NL", "NO", "PL", "PT", "PTBR", "RO", "RU", "TH", "TR", "UA" }
for _, l in ipairs(LANGS) do
    local s = readFile("42/media/lua/shared/Translate/" .. l .. "/UI.json") or ""
    check(l .. ": the three words", s:find('"UI_ZeD_Settings_PerfMode":', 1, true) and s:find('"UI_ZeD_Settings_PerfModeTip":', 1, true)
        and s:find('"UI_ZeD_Settings_PerfLighter":', 1, true) and s:find('"UI_ZeD_Settings_PerfLightest":', 1, true))
end

print(string.format("perf_mode_292_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
