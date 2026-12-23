-- ZeDUI/tools/qa/hud_perf_sim.lua  (Nov 7 2026, Build; the outside performance review, items 10 and 11): the
-- always-on HUD's moodles and watch, before and after the speed work, with no game running.
--   * Loads ZeD_Moodles.lua and ZeD_Watch.lua twice, each into its own sandbox on the same stubs: as they were at
--     BASE (git show, default 7f17686e: the last main before the work) and as they are in the checkout.
--   * Plays the same script into both, frame by frame, and compares everything they leave behind each frame:
--     the game's moodle column (x, y), ZeD's layer (x, y, size), M.rect, the moodle list, the notices and the note,
--     every texture and word drawn; the watch's size and spot, its click areas, the plate's state and LCD reading,
--     W.beltWatch and W.miniState, the parked clock and speed controls.
--   * Moodles, run A at 100 ms a frame: identical every frame. Run B at 16 ms a frame: the list is read at most
--     every 100 ms, so a level change shows at most 100 ms (plus one frame) later; outside that window identical,
--     and the notices come in the same order.
--   * Counts the game calls (getMoodleLevel, the highlight colours, getWornItems, isAlarmSet) and the Lua memory a
--     steady frame allocates (GC stopped), before and after.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hud_perf_sim.lua [base-rev]
-- It prints FAIL lines, the numbers, and a last line "hud_perf_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]hud_perf_sim%.lua$", "")
local BASE = (arg and arg[1]) or "7f17686e"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end

local function readFile(path)
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end
local function gitShow(path)
    local h = io.popen("git " .. (ROOT ~= "" and ('-C "' .. (ROOT:gsub("[/\\]+$", "")) .. '" ') or "") .. "show " .. BASE .. ":" .. path)
    if not h then return nil end
    local s = h:read("*a"); h:close()
    if s == "" then return nil end
    return s
end

-- a value as text: tables by sorted key, functions as "fn", stub objects by their __name
local function ser(v, depth)
    depth = depth or 0
    local tv = type(v)
    if tv == "function" then return "fn" end
    if tv ~= "table" then return tostring(v) end
    if v.__name then return "<" .. tostring(v.__name) .. ">" end
    if depth > 4 then return "{..}" end
    local keys = {}
    for k in pairs(v) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = tostring(k) .. "=" .. ser(v[k], depth + 1) end
    return "{" .. table.concat(parts, ",") .. "}"
end

local function newEvents()
    return setmetatable({}, { __index = function(t, k)
        local e = { fns = {} }
        e.Add = function(fn) e.fns[#e.fns + 1] = fn end
        e.Remove = noop
        rawset(t, k, e)
        return e
    end })
end
local function fire(env, name, ...)
    local e = rawget(env.Events, name)
    if e then for _, fn in ipairs(e.fns) do fn(...) end end
end

local function load(src, name, env)
    local fn, err = loadstring(src, "@" .. name)
    if not fn then return false, err end
    setfenv(fn, env)
    return pcall(fn)
end

-- a panel base for ZeD_Panel:derive / :new; draws go to world.log
local function panelBase(world)
    local B = {}
    B.__index = B
    function B:getX() return self.x end
    function B:getY() return self.y end
    function B:setX(v) self.x = v end
    function B:setY(v) self.y = v end
    function B:getWidth() return self.w end
    function B:getHeight() return self.h end
    function B:setWidth(v) self.w = v end
    function B:setHeight(v) self.h = v end
    function B:getMouseX() return world.MX - self.x end
    function B:getMouseY() return world.MY - self.y end
    function B:getAbsoluteX() return self.x end
    function B:getAbsoluteY() return self.y end
    function B:isMouseOver() return world.mouseOver == true end
    function B:initialise() end
    function B:addToUIManager() end
    function B:setVisible(v) self.visible = v end
    function B:getIsVisible() return self.visible ~= false end
    function B:setCapture() end
    -- (draws are logged where they land on the screen: the checkout draws the note from its note layer at the
    -- screen's corner, the BASE copy from the moodle layer itself; the same picture logs the same)
    function B:drawTexture(t, x, y, a, r, g, b) world.log[#world.log + 1] = "tex " .. ser({ t, self.x + x, self.y + y, a, r, g, b }) end
    function B:drawTextureScaled(t, x, y, w, h, a, r, g, b) world.log[#world.log + 1] = "texs " .. ser({ t, self.x + x, self.y + y, w, h, a, r, g, b }) end
    function B:drawText(s, x, y, r, g, b, a, f) world.log[#world.log + 1] = "chip text " .. ser({ s, self.x + x, self.y + y, r, g, b, a, f }) end
    function B:drawRectBorder(...) world.log[#world.log + 1] = "border " .. ser({ ... }) end
    function B:drawRect(...) world.log[#world.log + 1] = "rect " .. ser({ ... }) end   -- (the Simple watch's speed keys)
    return {
        derive = function(_, name) return setmetatable({}, { __index = B }) end,
        new = function(_, x, y, w, h) return setmetatable({ x = x, y = y, w = w, h = h, __name = "panel" }, B) end,   -- (drawn as <panel>)
    }
end

local function newT(tag)
    return {
        tag = tag, px = function(v) return v end, fontF1 = 1, fontF2 = 2, fontF4 = 4, fontF5 = 5, buttonH = 20, scale = 1,
        text = { r = 1, g = 1, b = 1, a = 1 }, textDim = { r = 0.6, g = 0.6, b = 0.6, a = 1 },
        positive = { r = 0, g = 1, b = 0, a = 1 }, danger = { r = 1, g = 0, b = 0, a = 1 },
        warning = { r = 1, g = 1, b = 0, a = 1 }, accent = { r = 1, g = 0.5, b = 0, a = 1 },
        borderS = { r = 0.3, g = 0.3, b = 0.3, a = 1 },
        surf1 = { r = 0.2, g = 0.2, b = 0.2, a = 1 }, hover = { r = 1, g = 1, b = 1, a = 0.2 }, base = { r = 0, g = 0, b = 0, a = 1 },
    }
end

-- ===========================================================================
-- THE MOODLES
-- ===========================================================================
local MOODLE_FILE = "42/media/lua/client/ZeD/ZeD_Moodles.lua"
local NAMES = { "ENDURANCE", "TIRED", "HUNGRY", "PANIC", "SICK", "BORED", "UNHAPPY", "BLEEDING", "WET", "HAS_A_COLD",
    "ANGRY", "STRESS", "THIRST", "INJURED", "PAIN", "HEAVY_LOAD", "DRUNK", "DEAD", "ZOMBIE", "HYPERTHERMIA",
    "HYPOTHERMIA", "WINDCHILL", "CANT_SPRINT", "UNCOMFORTABLE", "NOXIOUS_SMELL", "FOOD_EATEN" }
local GBN = { FOOD_EATEN = 1, TIRED = 2, HUNGRY = 2, PANIC = 2, WET = 2, THIRST = 2, STRESS = 2 }

local function moodleWorld(src, label)
    local world = { label = label, log = {}, MX = -100, MY = -100, clock = 0, place = 1, notices = true,
                    uiVisible = true, standIn = nil, LV = { [0] = {}, [1] = {} }, players = {},
                    good = { 0.2, 0.8, 0.3 }, bad = { 0.9, 0.1, 0.2 },
                    calls = { level = 0, gbn = 0, colour = 0, getMoodles = 0 } }
    local env = setmetatable({}, { __index = _G })
    world.env = env
    env.print = noop
    env.require = noop
    env.Events = newEvents()
    env.getTimestampMs = function() return world.clock end
    world.T = newT("A")
    local MT = {}
    local seed = 12345
    for _, n in ipairs(NAMES) do
        seed = (seed * 1103515245 + 12345) % 2147483648
        local h = seed - 1073741824          -- some negative, as Java's identity hashes can be
        MT[n] = { __name = n, hashCode = function() return h end }
    end
    env.MoodleType = MT
    local function colour(c)
        return { getR = function() return c[1] end, getG = function() return c[2] end, getB = function() return c[3] end }
    end
    local core = {
        getOptionMoodleSize = function() return 2 end,
        getOptionFontSizeReal = function() return 1 end,
        getGoodHighlitedColor = function() world.calls.colour = world.calls.colour + 1; return colour(world.good) end,
        getBadHighlitedColor = function() world.calls.colour = world.calls.colour + 1; return colour(world.bad) end,
    }
    env.getCore = function() return core end
    for pn = 0, 1 do
        local md = {
            getMoodleLevel = function(_, t) world.calls.level = world.calls.level + 1; return world.LV[pn][t.__name] or 0 end,
            getGoodBadNeutral = function(_, t) world.calls.gbn = world.calls.gbn + 1; return GBN[t.__name] or 0 end,
            getMoodleDisplayString = function(_, t) return t.__name .. " name" end,
            getMoodleDescriptionString = function(_, t) return t.__name .. " is described here" end,
        }
        world.players[pn] = { __name = "P" .. pn,
            getMoodles = function() world.calls.getMoodles = world.calls.getMoodles + 1; return md end,
            getPlayerNum = function() return pn end }
    end
    world.alive = { [0] = true, [1] = false }
    env.getSpecificPlayer = function(pn) return world.alive[pn] and world.players[pn] or nil end
    world.mui = {}
    for pn = 0, 1 do
        local m = { x = 1900, y = 120, w = 48, h = 400, vis = true }
        function m:getX() return self.x end
        function m:getY() return self.y end
        function m:setX(v) self.x = v end
        function m:setY(v) self.y = v end
        function m:getWidth() return self.w end
        function m:getHeight() return self.h end
        function m:isVisible() return self.vis end
        world.mui[pn] = m
    end
    env.UIManager = { getMoodleUI = function(pn) return world.mui[pn] end, getMillisSinceLastRender = function() return 16 end }
    env.getPlayerScreenTop = function(pn) return pn == 0 and 0 or 540 end
    env.getPlayerScreenLeft = function() return 0 end
    env.getPlayerScreenWidth = function() return 1920 end
    env.getPlayerScreenHeight = function() return 540 end
    env.ISUIHandler = { allUIVisible = true }
    env.getTexture = function(path) return { __name = path, getWidth = function() return 32 end } end
    env.ZeD_Panel = panelBase(world)
    local hud = { _drawn = true, getIsVisible = function() return world.belt == true end, getY = function() return 500 end }
    local watch = { _belt = false, getIsVisible = function() return world.watch == true end,
                    getHeight = function() return 100 end, getY = function() return 10 end }
    local function lg(s) world.log[#world.log + 1] = s end
    env.ZeD = {
        Safe = { on = function() return world.safe == true end, register = noop },
        Settings = { moodlePlaceOption = { getValue = function() return world.place end },
                     moodleNoticesOn = function() return world.notices end },
        Belt = { getHUD = function(pn) return pn == 0 and hud or nil end },
        Watch = { getInstance = function() return watch end },
        Bubbles = { TRAIL_LEN = 3, cloudBody = function(...) lg("chip cloud " .. ser({ ... })) end,
                    cloudShadow = function(...) lg("chip shadow " .. ser({ ... })) end,
                    drawTrail = function(...) lg("chip trail " .. ser({ ... })) end, syncColours = noop },
        Px = { k = function() return 1 end, canvas = function(o, x, y, k) return { x = o.x + x, y = o.y + y, k = k } end },
        Atoms = { wrapText = function(s) return { s } end,
                  drawStatusDot = function(p, x, y, c, s) lg("chip dot " .. ser({ p, p.x + x, p.y + y, c, s })) end },
        TM = { getFontHeight = function(_, f) return 10 + f end },
        Scale = { root = function() return 1 end },
    }
    setmetatable(env.ZeD, { __index = function(_, k) if k == "T" then return world.T end end })
    local ok, err = load(src, label .. "/ZeD_Moodles.lua", env)
    world.ok, world.err = ok, err
    return world
end

-- the script, by time (ms): the same for both copies
local MOODLE_EVENTS = {
    { 0, function(w) w.LV[0].HUNGRY = 1; w.LV[0].TIRED = 2; fire(w.env, "OnGameStart") end },
    { 500, function(w) w.alive[1] = true; w.LV[1].WET = 2; w.LV[1].PANIC = 4; fire(w.env, "OnCreatePlayer", 1) end },
    { 1000, function(w) w.LV[0].THIRST = 1 end },
    { 1500, function(w) w.LV[0].HUNGRY = 2 end },
    -- (the pointer on the layer, nothing over it there: the engine's isMouseOver says so)
    { 2000, function(w) local L = w.env.ZeD.Moodles.getLayer(0); w.MX, w.MY = L.x + 5, L.y + 48 + 10 + 5; w.mouseOver = true end },
    { 2500, function(w) w.MX, w.MY = -100, -100; w.mouseOver = false; w.LV[0].FOOD_EATEN = 2 end },
    { 3000, function(w) w.LV[0].FOOD_EATEN = 3; w.LV[1].PANIC = 3 end },
    { 3500, function(w) w.place = 2 end },
    { 4500, function(w) w.place = 3; w.belt = true end },
    -- the Options apply new highlight colours in play (no Lua reload, no new theme)
    { 4800, function(w) w.good = { 0.5, 0.5, 1.0 }; w.bad = { 0.3, 0.9, 0.6 } end },
    { 5200, function(w) w.LV[0].STRESS = 3; w.LV[0].TIRED = 0 end },
    -- a new theme (ZeD.T) with the highlight colours changed by the Options (a Lua reload in the game)
    { 6000, function(w) w.T = newT("B"); w.good = { 0.1, 0.9, 0.9 }; w.bad = { 0.8, 0.4, 0.0 } end },
    { 6500, function(w)
        local rev = {}
        for i = #NAMES, 1, -1 do rev[#rev + 1] = { NAMES[i], "Art_" .. NAMES[i] } end
        w.env.ZeD.Moodles.setStandIn({ id = "quarters", order = rev, drawing = function(pn) return pn == 0 end })
    end },
    { 7000, function(w) w.LV[0].BORED = 1 end },
    { 7500, function(w) w.env.ZeD.Moodles.setStandIn({ id = "whole", whole = true, drawing = function() return true end }) end },
    { 8500, function(w) w.env.ZeD.Moodles.setStandIn(nil); w.place = 1; w.watch = true; w.belt = false end },
    { 9000, function(w) w.notices = false; local L = w.env.ZeD.Moodles.getLayer(0); w.MX, w.MY = L.x + 5, L.y + 5; w.mouseOver = true end },
    { 9600, function(w) w.LV[0].THIRST = 0; w.LV[0].PAIN = 2 end },
    { 10000, function(w) w.MX, w.MY = -100, -100; w.mouseOver = false; w.notices = true; w.LV[0].DRUNK = 1; fire(w.env, "OnGameStart"); fire(w.env, "OnCreatePlayer", 1) end },
    { 10500, function(w) w.LV[0].DRUNK = 2; w.place = 2 end },
    { 11000, function(w) w.env.ISUIHandler.allUIVisible = false end },
    { 11500, function(w) w.env.ISUIHandler.allUIVisible = true; w.LV[1].WET = 0 end },
}
local MOODLE_END = 12500

-- one frame: OnPreUIDraw (placement), then each layer's prerender and its note layer's render (the checkout draws
-- the note there; the BASE copy has none); what it left, as text
local function moodleFrame(w, notices)
    w.log = {}
    fire(w.env, "OnPreUIDraw")
    local M = w.env.ZeD.Moodles
    for pn = 0, 1 do
        local L = M.getLayer(pn)
        if L then
            L:prerender()
            if L._note then L._note:render() end
        end
    end
    local out = {}
    -- (beta 10: the note for the moodle under the pointer is the balloon, after the hover pause, not the cloud; while
    -- the pointer is on the layer the note is left out of the comparison, the notices that show by themselves stay in)
    local hov = (w.MX or -1) >= 0
    for pn = 0, 1 do
        local L = M.getLayer(pn)
        if L then
            local list = {}
            for i, m in ipairs(L._list or {}) do list[i] = m.key .. ":" .. m.level .. ":" .. m.gbn .. ":" .. m.art .. ":" .. ser(m.type) end
            -- (the layer's height is left out at Right and Left: Nov 18 2026 it became the stack's height, not the game
            -- column's, on purpose, QA's release test; the stack's own height is in _rect, compared below)
            local lh = (L._mode == "bottom") and L.h or "-"
            out[#out + 1] = table.concat({ "P" .. pn, tostring(L._mode), tostring(L._show), ser({ L.x, L.y, L.w, lh }),
                ser(L._rect), ser(M.rect(pn)), "mui " .. w.mui[pn].x .. "," .. w.mui[pn].y, table.concat(list, ";") }, " | ")
            if notices then out[#out + 1] = "notices " .. ser(L._notices) .. " at " .. tostring(L._noticeAt) .. " chip " .. ser((not hov) and L._chip or nil) end
        end
    end
    for _, s in ipairs(w.log) do
        if (notices and not hov) or s:sub(1, 4) ~= "chip" then out[#out + 1] = s end
    end
    return table.concat(out, "\n")
end

-- a run: both copies, frame by frame; returns per-frame texts and the event times
local function moodleRun(srcBefore, srcAfter, step)
    local A, B = moodleWorld(srcBefore, "before"), moodleWorld(srcAfter, "after")
    local frames = {}
    local ei = 1
    local t = 0
    while t < MOODLE_END do
        local evAt = nil
        while MOODLE_EVENTS[ei] and MOODLE_EVENTS[ei][1] <= t do
            MOODLE_EVENTS[ei][2](A); MOODLE_EVENTS[ei][2](B)
            evAt = MOODLE_EVENTS[ei][1]
            ei = ei + 1
        end
        A.clock, B.clock = t, t
        local okA, fa = pcall(moodleFrame, A, step >= 100)
        local okB, fb = pcall(moodleFrame, B, step >= 100)
        if not okA or not okB then
            check("moodles: the frame at " .. t .. " ms runs", false, tostring(fa) .. " / " .. tostring(fb))
            break
        end
        -- (run B: the notices compared by order, below)
        local ha, hb
        if step < 100 then
            local La, Lb = A.env.ZeD.Moodles.getLayer(0), B.env.ZeD.Moodles.getLayer(0)
            ha = La and La._notices and La._notices[1]
            hb = Lb and Lb._notices and Lb._notices[1]
        end
        frames[#frames + 1] = { t = t, a = fa, b = fb, ev = evAt, ha = ha, hb = hb }
        t = t + step
    end
    return frames, A, B
end

section("Moodles: both copies load")
local srcMB, srcMA = gitShow(MOODLE_FILE), readFile(ROOT .. MOODLE_FILE)
check("moodles: the BASE copy (" .. BASE .. ") is readable through git", srcMB ~= nil)
check("moodles: the checkout's copy is readable", srcMA ~= nil)
if srcMB and srcMA then
    local probeA, probeB = moodleWorld(srcMB, "before"), moodleWorld(srcMA, "after")
    check("moodles: before loads on the stubs", probeA.ok, probeA.err)
    check("moodles: after loads on the stubs", probeB.ok, probeB.err)

    section("Moodles run A (100 ms a frame): identical every frame")
    local fr, A, B = moodleRun(srcMB, srcMA, 100)
    local diff, firstDiff = 0, nil
    for _, f in ipairs(fr) do
        if f.a ~= f.b then diff = diff + 1; firstDiff = firstDiff or f end
    end
    check("run A: " .. #fr .. " frames, every one the same (placement, rect, list, notices, note, every draw)", diff == 0,
        firstDiff and (firstDiff.t .. " ms:\nBEFORE\n" .. firstDiff.a .. "\nAFTER\n" .. firstDiff.b))
    -- the script really covered the ground
    local sawRow, sawChip, sawLeft, sawQuarters = false, false, false, false
    for _, f in ipairs(fr) do
        if f.a:find("tex ", 1, true) then sawRow = true end
        if f.a:find("chip cloud", 1, true) then sawChip = true end
        if f.a:find("P0 | left", 1, true) then sawLeft = true end
        if f.a:find("Art_", 1, true) then sawQuarters = true end
    end
    check("run A drew the bottom row, a note, the left column and a stand-in's order", sawRow and sawChip and sawLeft and sawQuarters,
        ser({ sawRow, sawChip, sawLeft, sawQuarters }))
    print(string.format("   run A game calls: getMoodleLevel %d -> %d, highlight colours %d -> %d",
        A.calls.level, B.calls.level, A.calls.colour, B.calls.colour))

    section("Moodles run B (16 ms a frame): the same once a change is 100 ms old")
    local frB, AB, BB = moodleRun(srcMB, srcMA, 16)
    local lastEv, bad, maxLag, pending = -1e9, 0, 0, nil
    local firstBad
    for _, f in ipairs(frB) do
        if f.ev then lastEv = f.ev; pending = f.ev end
        if f.a == f.b then
            if pending then maxLag = math.max(maxLag, f.t - pending); pending = nil end
        elseif f.t - lastEv > 116 then
            bad = bad + 1; firstBad = firstBad or f
        end
    end
    check("run B: " .. #frB .. " frames, the same at every frame 116 ms or more after a change", bad == 0,
        firstBad and (firstBad.t .. " ms:\nBEFORE\n" .. firstBad.a .. "\nAFTER\n" .. firstBad.b))
    check("run B: a change shows within 100 ms plus one frame (" .. maxLag .. " ms)", maxLag <= 116, maxLag)
    -- the notices shown, in order (each moodle's turn), the same
    local seqA, seqB = {}, {}
    for _, f in ipairs(frB) do
        if f.ha ~= seqA[#seqA] then seqA[#seqA + 1] = f.ha end
        if f.hb ~= seqB[#seqB] then seqB[#seqB + 1] = f.hb end
    end
    local function nn(s) local o = {} for i, v in ipairs(s) do o[i] = tostring(v) end return table.concat(o, ",") end
    check("run B: the notices come in the same order", nn(seqA) == nn(seqB), nn(seqA) .. " / " .. nn(seqB))
    local perA, perB = AB.calls.level / #frB, BB.calls.level / #frB
    print(string.format("   run B game calls over %d frames: getMoodleLevel %d -> %d (%.1f -> %.1f a frame), getMoodles %d -> %d, highlight colours %d -> %d",
        #frB, AB.calls.level, BB.calls.level, perA, perB, AB.calls.getMoodles, BB.calls.getMoodles, AB.calls.colour, BB.calls.colour))
    check("run B: getMoodleLevel at least 5x fewer", BB.calls.level * 5 <= AB.calls.level, BB.calls.level .. " vs " .. AB.calls.level)
    check("run B: the highlight colours read at most once per list read (2 a read)", BB.calls.colour <= BB.calls.getMoodles * 2,
        BB.calls.colour .. " for " .. BB.calls.getMoodles .. " list reads")
    -- the colours changed in play at 4800 ms: the row's new tint (bad 0.3,0.9,0.6 at level 2 -> g 0.7, b 0.55;
    -- the old one gave g 0.3, b 0.35) within 100 ms
    local tintAt, tintBefore
    for _, f in ipairs(frB) do
        local has = f.b:find("6=0.7,7=0.55", 1, true) ~= nil
        if f.t < 4800 and has then tintBefore = f.t end
        if f.t >= 4800 and not tintAt and has then tintAt = f.t end
    end
    check("run B: the new tint is not drawn before the colours change", tintBefore == nil, tintBefore)
    check("run B: colours applied in play show in the row within 100 ms plus one frame",
        tintAt ~= nil and tintAt - 4800 <= 116, tintAt and (tintAt - 4800) or "never")

    section("Moodles: a steady frame's Lua memory")
    local function steady(src, label)
        local w = moodleWorld(src, label)
        w.LV[0].HUNGRY, w.LV[0].TIRED, w.LV[0].WET, w.LV[0].PANIC, w.LV[0].FOOD_EATEN = 1, 2, 2, 3, 3
        fire(w.env, "OnGameStart")
        w.place = 3; w.belt = true
        for i = 1, 20 do w.clock = i * 16; moodleFrame(w, false) end
        -- (the frame's own text record is left out: only what the module allocates)
        local M = w.env.ZeD.Moodles
        local L = M.getLayer(0)
        collectgarbage("collect"); collectgarbage("stop")
        local k0 = collectgarbage("count")
        for i = 21, 220 do
            w.clock = i * 16; w.log = {}
            fire(w.env, "OnPreUIDraw"); L:prerender()
        end
        local k1 = collectgarbage("count")
        collectgarbage("restart")
        return (k1 - k0) * 1024 / 200
    end
    local ba, aa = steady(srcMB, "before"), steady(srcMA, "after")
    print(string.format("   bottom row, 5 moodles, 16 ms frames: %.0f -> %.0f bytes a frame (the stubs' own draw log included in both)", ba, aa))
    check("moodles: a steady frame allocates less", aa < ba, ba .. " -> " .. aa)
end

-- ===========================================================================
-- THE WATCH
-- ===========================================================================
local WATCH_FILE = "42/media/lua/client/ZeD/ZeD_Watch.lua"
-- the plate's own control list (ZeD_Plate.lua's PL.controls, cut out of the real file) for the BASE copy
local function realControls()
    local s = readFile(ROOT .. "42/media/lua/client/ZeD/ZeD_Plate.lua") or ""
    local body = s:match("(function PL%.controls%(des, st, out%).-\nend)")
    if not body then return nil end
    local PL = {}
    local fn = loadstring("local PL = ...\n" .. body:gsub("\r", ""))
    fn(PL)
    return PL.controls
end
local CONTROLS = realControls()

local function plateDes(w, h, ids, light)
    local hits = {}
    for i, id in ipairs(ids) do
        local e = { id = id, x = i * 3, y = i * 2 + 1, w = 5, h = 4 }
        if id == "setup" or id == "setdn" then e.needs = "setOpen" end
        if id == "dial" then e.kind = "look" end
        hits[#hits + 1] = e
    end
    return { w = w, h = h, hits = hits, light = light }
end
local PLATES = {
    speed_keys = plateDes(40, 20, { "speed0", "speed1", "speed2", "speed3" }),
    digital_black = plateDes(50, 60, { "dial", "speed", "start", "alarm", "set", "light", "setup", "setdn" }, "bulb"),
    classic_black = plateDes(52, 62, { "dial", "speed", "start", "alarm", "crown", "setup", "setdn" }),
    expensive = plateDes(54, 64, { "speed", "start", "crown", "setup", "setdn" }),
}

local function mkItem(ft, digital, hour)
    return { __name = ft, alarmClock = true, armed = false, hour = hour or 6,
             getFullType = function() return ft end, isDigital = function() return digital end }
end

local function watchWorld(src, label)
    local world = { label = label, log = {}, clock = 1000, MX = 0, MY = 0, worn = {}, speed = 1, hour = 9, min = 41,
                    h24 = true, placeOpt = 2, simple = false, client = false, scale = 1, safe = false, playerOn = true,
                    modData = {}, calls = { worn = 0, alarm = 0, hourGet = 0 } }
    local env = setmetatable({}, { __index = _G })
    world.env = env
    env.print = noop
    env.require = noop
    env.Events = newEvents()
    env.getTimestampMs = function() return world.clock end
    env.instanceof = function(o, cls) return type(o) == "table" and o.alarmClock == true and cls == "AlarmClockClothing" end
    local IMeta = {}
    function IMeta.isAlarmSet(self) world.calls.alarm = world.calls.alarm + 1; return self.armed end
    function IMeta.getHour(self) world.calls.hourGet = world.calls.hourGet + 1; return self.hour end
    function IMeta.setHour(self, h) self.hour = h end
    function IMeta.setMinute() end
    function IMeta.setAlarmSet(self, v) self.armed = v end
    world.IMeta = IMeta
    local player = { __name = "P0" }
    function player:getWornItems()
        world.calls.worn = world.calls.worn + 1
        local list = world.worn
        return { size = function() return #list end,
                 get = function(_, i) local e = list[i + 1]
                     return { getItem = function() return e.item end, getLocation = function() return e.loc end } end }
    end
    function player:getModData() return world.modData end
    world.player = player
    env.getSpecificPlayer = function(pn) return (pn == 0 and world.playerOn) and player or nil end
    env.isClient = function() return world.client end
    local gt = { getDay = function() return 6 end, getHour = function() return world.hour end, getMinutes = function() return world.min end,
                 getTimeOfDay = function() return world.hour + world.min / 60 end, getMonth = function() return 6 end,
                 getYear = function() return 1993 end, setMultiplier = noop }
    env.getGameTime = function() return gt end
    local season = { getDawn = function() return 6 end, getDusk = function() return 21 end }
    local climate = { getAirTemperatureForCharacter = function() return 21.3 end, getSeason = function() return season end }
    env.getClimateManager = function() return climate end
    local core = { getOptionClock24Hour = function() return world.h24 end, getOptionTemperatureDisplayCelsius = function() return true end,
                   getScreenWidth = function() return 1920 end, getScreenHeight = function() return 1080 end }
    env.getCore = function() return core end
    local clock = { x = 1800, y = 10, w = 100, vis = true }
    function clock:getX() return self.x end
    function clock:getY() return self.y end
    function clock:setY(v) self.y = v end
    function clock:getWidth() return self.w end
    function clock:isVisible() return self.vis end
    function clock:setVisible(v) self.vis = v end
    local sc = { y = 40, vis = true }
    function sc:getY() return self.y end
    function sc:setY(v) self.y = v end
    function sc:isVisible() return self.vis end
    function sc:setVisible(v) self.vis = v end
    function sc:getCurrentGameSpeed() return world.speed end
    function sc:ButtonClicked(b) world.log[#world.log + 1] = "button " .. b end
    function sc:SetCurrentGameSpeed(n) world.speed = n end
    world.clockObj, world.sc = clock, sc
    env.UIManager = { getClock = function() return clock end, getSpeedControls = function() return sc end }
    env.getPlayerScreenLeft = function() return 0 end
    env.getPlayerScreenWidth = function() return 1920 end
    env.getPlayerScreenTop = function() return 0 end
    env.ISUIHandler = { allUIVisible = true }
    env.isMouseButtonDown = function() return false end
    env.getMouseX = function() return world.MX end
    env.getMouseY = function() return world.MY end
    env.getText = function(k) return k end
    env.ZeD_Panel = panelBase(world)
    local function lg(s) world.log[#world.log + 1] = s end
    local T = newT("A")
    env.ZeD = {
        T = T,
        tr = function(k, ...) local s = k; for _, a in ipairs({ ... }) do s = s .. ":" .. tostring(a) end; return s end,
        trPlain = function(k, a) return k .. (a and (":" .. a) or "") end,
        trEnglish = function(k, a) return k .. (a and (":" .. a) or "") end,
        trDefaults = noop,
        Safe = { on = function() return world.safe end, register = noop },
        logOnce = function(k, e) lg("logOnce " .. tostring(k) .. " " .. tostring(e)) end,
        Scale = { root = function() return world.scale end },
        Px = { k = function(s) return math.max(1, math.floor(s + 0.5)) end,
               canvas = function(o, x, y, k) return { x = x, y = y, k = k } end, tex = function(p) return p end },
        PhysPx = { texdir = "t/", plates = PLATES },
        Plate = { draw = function(cv, des, st, ctx) lg("plate k" .. cv.k .. " " .. ser(st)); return true end, controls = CONTROLS },
        WatchMini = { has = function(p) return p ~= "expensive" end },
        Settings = { watchPlaceOption = { getValue = function() return world.placeOpt end },
                     watchSimple = function() return world.simple end },
        Belt = { watchScreen = function() return 900, 1000, 40, "left" end },
        TM = { getFontHeight = function(_, f) return 10 + f end, MeasureStringX = function(_, f, s) return #s * 6 end },
        Molecules = { buttonW = function(s) return #s * 7 + 10 end, drawButton = function(...) lg("button " .. ser({ ... })) end },
        Surface = { fill = function(...) lg("fill " .. ser({ ... })) end },
        Atoms = { wrapText = function(s) return { s } end, drawStatusDot = function(...) lg("dot " .. ser({ ... })) end,
                  drawPxIcon = function(...) lg("icon " .. ser({ ... })) end,
                  requestHint = function(_, key, text) lg("hint " .. tostring(key) .. " " .. tostring(text)) end },
    }
    local ok, err = load(src, label .. "/ZeD_Watch.lua", env)
    world.ok, world.err = ok, err
    return world
end

local function wear(w, ft, loc, digital, extra)
    local it = setmetatable(mkItem(ft, digital), { __index = w.IMeta })
    w.worn = { { item = it, loc = loc } }
    if extra then table.insert(w.worn, 1, { item = setmetatable(mkItem(extra[1], true), { __index = w.IMeta }), loc = extra[2] }) end
    return it
end

local WATCH_SCRIPT = {
    [0] = function(w) fire(w.env, "OnGameStart") end,
    [5] = function(w) w.speed = 2 end,
    [10] = function(w) wear(w, "Base.WristWatch_Left_DigitalBlack", "LeftWrist", true) end,
    [15] = function(w) w.env.ZeD.Watch.act("alarm") end,
    [20] = function(w) w.env.ZeD.Watch.act("light") end,
    [25] = function(w) w.env.ZeD.Watch.act("set") end,
    [27] = function(w) w.env.ZeD.Watch.act("setup") end,
    [30] = function(w) w.env.ZeD.Watch.act("set") end,
    [35] = function(w) w.hour = 22 end,
    [40] = function(w) w.placeOpt = 1 end,
    [45] = function(w) w.env.ZeD.Watch.togglePop(true) end,
    [50] = function(w) w.mouseOver = true end,
    [60] = function(w) w.mouseOver = false end,
    [70] = function(w) w.clock = w.clock + 7000 end,
    [75] = function(w) wear(w, "Base.WristWatch_Right_Expensive", "RightWrist", false) end,
    [80] = function(w) wear(w, "Base.WristWatch_Left_Weird", "Necklace", false) end,
    [85] = function(w) wear(w, "Base.WristWatch_Left_ClassicBlack", "LeftWrist", false, { "Base.WristWatch_Left_DigitalBlack", "Necklace" }) end,
    [90] = function(w) w.simple = true; w.placeOpt = 2 end,
    [95] = function(w) w.env.ZeD.Watch.act("set") end,
    [100] = function(w) w.placeOpt = 1; w.env.ZeD.Watch.togglePop(true) end,
    [105] = function(w) w.worn = {} end,
    [110] = function(w) w.simple = false end,
    [115] = function(w) w.client = true end,
    [120] = function(w) w.client = false; w.speed = 0 end,
    [125] = function(w) w.playerOn = false end,
    [128] = function(w) w.playerOn = true; wear(w, "Base.WristWatch_Right_DigitalBlack", "RightWrist", true) end,
    [130] = function(w) w.h24 = false; w.scale = 2; w.placeOpt = 2 end,
    [140] = function(w) w.safe = true end,
    [145] = function(w) w.safe = false end,
}
local WATCH_FRAMES = 160

-- one frame: OnPreUIDraw, the belt's layout (W.beltWatch), the watch, the small one (W.miniState), OnPostUIDraw;
-- then an update-phase lookup outside the draw
local function watchFrame(w)
    w.log = {}
    local env, W = w.env, w.env.ZeD.Watch
    fire(env, "OnTick")
    fire(env, "OnPreUIDraw")
    local p = env.getSpecificPlayer(0)
    local bi, bp, bw = W.beltWatch(p)
    local inst = W.getInstance()
    if inst then inst:prerender() end
    local mini = (p and bi) and ser(W.miniState(p, bi)) or "-"
    fire(env, "OnPostUIDraw")
    local hits = {}
    for i, hr in ipairs(inst and inst._hit or {}) do hits[i] = hr.id .. "@" .. hr.x .. "," .. hr.y .. "," .. hr.w .. "," .. hr.h end
    local out = {
        "belt " .. ser({ bi, bp, bw }) .. " mini " .. mini,
        inst and ser({ inst.x, inst.y, inst.w, inst.h, inst.visible, inst._belt, inst._popped, inst._setOpen, inst._item, inst._s, inst._litUntil }) or "-",
        "hits " .. table.concat(hits, ";"),
        "clock " .. w.clockObj.y .. " " .. tostring(w.clockObj.vis) .. " speed " .. w.sc.y .. " " .. tostring(w.sc.vis),
    }
    for _, s in ipairs(w.log) do out[#out + 1] = s end
    -- outside the draw (the update phase): a fresh lookup each time
    local oi = W.beltWatch(p)
    out[#out + 1] = "outside " .. ser(oi)
    return table.concat(out, "\n")
end

-- ===========================================================================
-- MOODLES: ANOTHER MOD'S EXTRA MOODLES (punch 284, Dec 3 2026: Lifestyle: Hobbies)
-- ===========================================================================
section("Moodles: another mod's extra moodles (M.addExtra)")
if srcMA then
    local w = moodleWorld(srcMA, "extras")
    check("extras: the checkout loads", w.ok, w.err)
    local env, M = w.env, w.env.ZeD.Moodles
    local lit = { { key = "LS:Zen", level = 2, gbn = 1, tex = { __name = "ZenPic" }, name = "Zen", desc = "Calm" },
                  { key = "LS:Gloomy", level = 3, gbn = 2, tex = { __name = "GloomyPic" }, name = "Gloomy", desc = "Grey" } }
    local asked = 0
    M.addExtra({ id = "LifestyleHobbies", list = function(p, pn, size, out)
        asked = asked + 1
        if pn ~= 0 then return end
        for _, e in ipairs(lit) do out[#out + 1] = e end
    end })
    w.LV[0].HUNGRY = 1; w.LV[0].TIRED = 2
    fire(env, "OnGameStart")
    local function frame(t)
        w.clock = t; w.log = {}
        fire(env, "OnPreUIDraw")
        local L = M.getLayer(0)
        L:prerender(); if L._note then L._note:render() end
        return L
    end
    local L = frame(0)
    local keys = {}
    for i, m in ipairs(L._list or {}) do keys[i] = m.key end
    check("extras: the list is the game's two, then the mod's two", table.concat(keys, ",") == "TIRED,HUNGRY,LS:Zen,LS:Gloomy"
        or table.concat(keys, ",") == "HUNGRY,TIRED,LS:Zen,LS:Gloomy", table.concat(keys, ","))
    check("extras: two of the game's", L._nGame == 2, L._nGame)
    check("extras: the stack holds four (right)", L._rect and L._rect.n == 4, L._rect and L._rect.n)
    local scaled, plain = {}, 0
    for _, s in ipairs(w.log) do
        if s:sub(1, 5) == "texs " then scaled[#scaled + 1] = s end
        if s:sub(1, 4) == "tex " and s:find("Moodles/48/Mood_", 1, true) then plain = plain + 1 end
    end
    check("extras: one column, the game's column draws its own and ZeD draws the mod's two", #scaled == 2 and plain == 0,
        #scaled .. " scaled, " .. plain .. " game icons")
    local size = L._size
    check("extras: the mod's first sits in the third slot", scaled[1] and scaled[1]:find("1=<ZenPic>,2=" .. L.x .. ",3=" .. (L.y + 2 * (size + 10)) .. ",4=" .. size .. ",5=" .. size .. ",", 1, true) ~= nil, scaled[1])
    check("extras: shown says so", M.extrasShown(0) == true)
    -- the balloon over the mod's moodle reads its own words
    w.MX, w.MY = L.x + 5, L.y + 3 * (size + 10) + 5; w.mouseOver = true
    local idx = L:_hoverIndex()
    check("extras: the pointer on the fourth slot is the mod's Gloomy", idx == 4 and L._list[idx].key == "LS:Gloomy", idx)
    local drewName = false
    env.ZeD.Balloon = { draw = function(on, c) if c.title == "Gloomy" and c.lines and c.lines[1] == "Grey" then drewName = true end end,
                        redrawHeld = function() return false end }
    env.ZeD.Atoms.hoverReady = function() return true end
    L:_drawNotes(L)
    check("extras: the balloon takes the mod's name and line", drewName)
    w.MX, w.MY, w.mouseOver = -100, -100, false
    -- the row (bottom): ZeD draws all four, the mod's two scaled
    w.place = 3
    frame(200); frame(400)
    local n = 0
    for _, s in ipairs(w.log) do if s:sub(1, 5) == "texs " then n = n + 1 end end
    check("extras: in the row the mod's two are drawn too", n == 2, n)
    -- the row too wide for the screen (QA, punch 284: 36 at 1280x800 ran off both edges): it wraps into rows
    for i = 3, 34 do lit[i] = { key = "LS:M" .. i, level = 1, gbn = 1, tex = { __name = "Pic" .. i }, name = "M" .. i, desc = "" } end
    L = frame(1000)
    L = frame(1200)
    local r = L._rect
    check("wrap: 36 in the row", r and r.n == 36, r and r.n)
    check("wrap: two rows of up to 32 at 1920 wide", r and r.rows == 2 and r.perRow == 32, r and ser(r))
    check("wrap: on the screen, both edges", r and r.x >= 0 and r.x + r.w <= 1920, r and (r.x .. "+" .. r.w))
    check("wrap: the stack is two rows tall and grows up from the row's place", r and r.h == 2 * size + 10
        and r.y == L:_rowY(size) - (size + 10), r and (r.y .. " " .. r.h))
    local x1, y1 = L:_slotXY(1)
    local x33, y33 = L:_slotXY(33)
    check("wrap: the first row is the bottom one", x1 == 0 and y1 == size + 10, x1 .. "," .. y1)
    check("wrap: the 33rd starts the row above, at the left", x33 == 0 and y33 == 0, x33 .. "," .. y33)
    w.MX, w.MY, w.mouseOver = L.x + 5, L.y + 5, true
    check("wrap: the pointer on the top row's first is the 33rd", L:_hoverIndex() == 33, L:_hoverIndex())
    w.MX, w.MY = L.x + 3 * (size + 10) + 5, L.y + (size + 10) + 5
    check("wrap: the pointer on the bottom row's fourth is the 4th", L:_hoverIndex() == 4, L:_hoverIndex())
    w.MX, w.MY = L.x + 5 * (size + 10) + 5, L.y + 5
    check("wrap: past the last on the top row, nothing", L:_hoverIndex() == nil, L:_hoverIndex())
    w.MX, w.MY, w.mouseOver = -100, -100, false
    for i = #lit, 3, -1 do lit[i] = nil end
    L = frame(1400); L = frame(1600)
    check("wrap: back to one row when they fit", L._rect and L._rect.rows == nil and L._rect.h == size, L._rect and ser(L._rect))
    -- a stand-in: the mod's are not asked for and not shown
    w.place = 1
    M.setStandIn({ id = "quarters", drawing = function(pn) return pn == 0 end })
    L = frame(600)
    local hasLS = false
    for _, m in ipairs(L._list or {}) do if m.key:sub(1, 3) == "LS:" then hasLS = true end end
    check("extras: under a stand-in none of the mod's", not hasLS)
    check("extras: under a stand-in not shown", M.extrasShown(0) == false)
    M.setStandIn(nil)
    w.safe = true
    check("extras: safe mode, not shown", M.extrasShown(0) == false)
    w.safe = false
    -- a source that throws costs nothing else
    M.addExtra({ id = "Broken", list = function() error("boom") end })
    env.ZeD.logOnce = function() end
    L = frame(800)
    check("extras: a broken source leaves the rest", L._list and #L._list == 4, L._list and #L._list)
end

section("The watch: both copies load")
local srcWB, srcWA = gitShow(WATCH_FILE), readFile(ROOT .. WATCH_FILE)
-- (Nov 19 2026, the director on beta 21's report: the plain watch's seconds onto the time's baseline, then its top
-- block laid out again: the time large on the left, the weekday and date over the temperature on the right. Both
-- were made on purpose and touch only ZeD_Watch:_plain, so the BASE copy takes the checkout's _plain (and W.lite,
-- which it calls) and the rest still compares draw for draw.)
local function plainOf(src)
    local a = src:find("function ZeD_Watch:_plain(", 1, true)
    if not a then return nil end
    local b = src:find("\nfunction ", a + 10, true)
    return a, (b or #src)
end
local noWatchSpliced = true   -- (the BASE copy took the checkout's no-watch branch: see below)
if srcWB and srcWA then
    local a1, b1 = plainOf(srcWB)
    local a2, b2 = plainOf(srcWA)
    -- (Simple watch, the director, Nov 22 2026: the face lost its time buttons; the shared speed key block just above
    -- _plain stays for the belt (Time buttons, Nov 22 2026). The BASE copy takes that block too.)
    local shared = srcWA:find("-- THE GAME'S SPEED KEYS, SHARED", 1, true)
    if shared and a2 and shared < a2 then a2 = shared end
    -- (a BASE without the pad on the watch: the pad is never on it)
    local padShim = "if not ZeD_Watch.padOn then function ZeD_Watch:padOn() return false end end\n"
    if a1 and a2 then
        srcWB = srcWB:sub(1, a1 - 1) .. "if not W.lite then function W.lite() return false end end\n" .. srcWA:sub(a2, b2) .. padShim .. srcWB:sub(b1 + 1)
        -- (Time buttons, the director, Nov 22 2026: "put the time controls in the same spot no matter what." No watch,
        -- the panel shows nothing: the tape deck and the Simple watch's no-watch keys went for the belt row's keys.
        -- The BASE copy takes the checkout's no-watch branch in prerender, so the rest still compares frame for frame.)
        local endMark = "\n        return\n    end\n"
        srcWB = srcWB:gsub("\r\n", "\n")   -- (git's copy has CRLF line ends: the marks are matched on LF)
        local srcWAn = srcWA:gsub("\r\n", "\n")
        local nb1 = srcWB:find("    if not item and W.simple() then", 1, true)
        local nb2 = nb1 and srcWB:find(endMark, nb1, true)
        local na1 = srcWAn:find("    if not item then\n        -- (Time buttons", 1, true)
        local na2 = na1 and srcWAn:find(endMark, na1, true)
        if nb1 and nb2 and na1 and na2 then
            srcWB = srcWB:sub(1, nb1 - 1) .. srcWAn:sub(na1, na2 + #endMark - 1) .. srcWB:sub(nb2 + #endMark)
        else
            noWatchSpliced = false
        end
        -- (and the month on the reading, which only the plain face writes)
        local was = "rd.date = tostring(day)"
        local at = srcWB:find(was, 1, true)
        if at then srcWB = srcWB:sub(1, at - 1) .. was .. "\n    local MON = { \"Jan\", \"Feb\", \"Mar\", \"Apr\", \"May\", \"Jun\", \"Jul\", \"Aug\", \"Sep\", \"Oct\", \"Nov\", \"Dec\" }\n    rd.mon = ZeD.tr(\"UI_ZeD_MainMenu_Month\" .. (MON[month] or \"Jan\"))\n    rd.dateMD = setOpen and tostring(day) or (tostring(month) .. \"-\" .. tostring(day))" .. srcWB:sub(at + #was) end
    end
end
check("watch: the BASE copy is readable through git", srcWB ~= nil)
check("watch: the BASE copy took the checkout's no-watch branch", noWatchSpliced)
check("watch: the checkout's copy is readable", srcWA ~= nil)
check("watch: ZeD_Plate.lua's PL.controls cut out", CONTROLS ~= nil)
if srcWB and srcWA and CONTROLS then
    local A, B = watchWorld(srcWB, "before"), watchWorld(srcWA, "after")
    check("watch: before loads on the stubs", A.ok, A.err)
    check("watch: after loads on the stubs", B.ok, B.err)

    section("The watch: identical every frame")
    local diff, first, sawPlain, sawBare, sawPop, sawBulb = 0, nil, false, false, false, false
    for f = 0, WATCH_FRAMES - 1 do
        local s = WATCH_SCRIPT[f]
        if s then s(A); s(B) end
        A.clock, B.clock = A.clock + 16, B.clock + 16
        -- a change between frames, read in the update phase before the next draw
        if f == 12 then wear(A, "Base.WristWatch_Right_DigitalBlack", "RightWrist", true); wear(B, "Base.WristWatch_Right_DigitalBlack", "RightWrist", true) end
        local okA, fa = pcall(watchFrame, A)
        local okB, fb = pcall(watchFrame, B)
        if not (okA and okB) then check("watch: frame " .. f .. " runs", false, tostring(fa) .. " / " .. tostring(fb)); break end
        if fa ~= fb then diff = diff + 1; first = first or { f = f, a = fa, b = fb } end
        if fa:find("fill ", 1, true) then sawPlain = true end
        -- (no watch: the panel at no size, no click areas: no tape deck, no keys. Time buttons, Nov 22 2026)
        local ia0 = A.env.ZeD.Watch.getInstance()
        if f > 105 and f < 128 and ia0 and ia0.w == 0 and #ia0._hit == 0 then sawBare = true end
        if fa:find("bulb=true", 1, true) then sawBulb = true end
        local ia = A.env.ZeD.Watch.getInstance()
        if ia and ia._belt and ia._popped and ia.w > 0 then sawPop = true end
    end
    check("watch: " .. WATCH_FRAMES .. " frames, every one the same (spot, click areas, plate state, LCD, belt, small watch, parking)",
        diff == 0, first and ("frame " .. first.f .. ":\nBEFORE\n" .. first.a .. "\nAFTER\n" .. first.b))
    check("watch: the script drew nothing with no watch, the bulb, the popped watch and the Simple watch", sawBare and sawBulb and sawPop and sawPlain,
        ser({ sawBare, sawBulb, sawPop, sawPlain }))
    print(string.format("   game calls over %d frames: getWornItems %d -> %d, isAlarmSet %d -> %d, getHour %d -> %d",
        WATCH_FRAMES, A.calls.worn, B.calls.worn, A.calls.alarm, B.calls.alarm, A.calls.hourGet, B.calls.hourGet))
    check("watch: getWornItems fewer", B.calls.worn < A.calls.worn, A.calls.worn .. " -> " .. B.calls.worn)
    check("watch: isAlarmSet and getHour as often as before", B.calls.alarm - A.calls.alarm <= 1 and B.calls.hourGet - A.calls.hourGet <= 1)   -- (once more as the alarm goes on: QA's hud1-1)

    section("The watch: a steady frame")
    local function steady(src, label, belt)
        local w = watchWorld(src, label)
        fire(w.env, "OnGameStart")
        wear(w, "Base.WristWatch_Left_DigitalBlack", "LeftWrist", true)
        if belt then w.placeOpt = 1 end
        for i = 1, 10 do w.clock = w.clock + 16; watchFrame(w) end
        local W = w.env.ZeD.Watch
        local inst = W.getInstance()
        local c0 = w.calls.worn
        local h1 = inst._hit[1]
        collectgarbage("collect"); collectgarbage("stop")
        local k0 = collectgarbage("count")
        for i = 1, 200 do
            w.clock = w.clock + 16; w.log = {}
            fire(w.env, "OnPreUIDraw")
            local p = w.player
            local bi = W.beltWatch(p)          -- the belt's layout
            inst:prerender()
            if bi then W.miniState(p, bi) end
            fire(w.env, "OnPostUIDraw")
        end
        local k1 = collectgarbage("count")
        collectgarbage("restart")
        return (k1 - k0) * 1024 / 200, (w.calls.worn - c0) / 200, h1 ~= nil and rawequal(h1, inst._hit[1])
    end
    local bb, bw, _ = steady(srcWB, "before", false)
    local ab, aw, reused = steady(srcWA, "after", false)
    print(string.format("   corner watch: %.0f -> %.0f bytes a frame, getWornItems %.1f -> %.1f a frame", bb, ab, bw, aw))
    check("watch (corner): the click areas are the same tables frame to frame", reused == true)
    check("watch (corner): one worn-items walk a frame", aw == 1, aw)
    check("watch (corner): a steady frame allocates less", ab < bb, bb .. " -> " .. ab)
    local bb2, bw2 = steady(srcWB, "before", true)
    local ab2, aw2 = steady(srcWA, "after", true)
    print(string.format("   belt watch (tucked): %.0f -> %.0f bytes a frame, getWornItems %.1f -> %.1f a frame", bb2, ab2, bw2, aw2))
    check("watch (belt): one worn-items walk a frame (was " .. bw2 .. ")", aw2 == 1, aw2)

    -- (Simple watch, the director, Nov 22 2026: "simple watch is just a very simple watch face"; "make the seconds the
    -- same text size as the hours and minutes." Then Time buttons, the director, Nov 22 2026: "put the time controls in
    -- the same spot no matter what." The face has no speed keys; they live at the belt row's right end. The shared
    -- W.drawSpeedKey, W.SPEED_*, W.speedLit and W.speedWords stay for the belt to draw with.)
    section("The Simple watch: the face alone, no time buttons")
    local SW = watchWorld(srcWA, "simple")
    fire(SW.env, "OnGameStart")
    SW.simple = true
    local swIt = wear(SW, "Base.WristWatch_Left_DigitalBlack", "LeftWrist", true)
    local SWW = SW.env.ZeD.Watch
    local si = SWW.getInstance()
    local swErr = {}
    local function sframe()
        SW.clock = SW.clock + 16
        local out = watchFrame(SW)
        if out:find("logOnce", 1, true) then swErr[#swErr + 1] = out end
        return out
    end
    local function hitOf(id) for _, h in ipairs(si._hit) do if h.id == id then return h end end return nil end
    local function noSpeedHits() for _, h in ipairs(si._hit) do if h.id:sub(1, 5) == "speed" then return false end end return true end
    local function faceOf(s)
        local fw, fh = s:match("fill {1=<panel>,2=0,3=0,4=(%d+),5=(%d+),6=surf2}")
        return tonumber(fw), tonumber(fh)
    end
    check("time buttons: the shared sizes stay the belt's (20 a key, 2 between), the watch's own row gap gone",
        SWW.SPEED_KEY == 20 and SWW.SPEED_GAP == 2 and SWW.SPEED_ROW_GAP == nil, ser({ SWW.SPEED_KEY, SWW.SPEED_GAP, SWW.SPEED_ROW_GAP }))
    check("time buttons: the shared exports stay (drawSpeedKey, speedLit, speedWords, SPEED_ICONS, SPEED_WORDS)",
        type(SWW.drawSpeedKey) == "function" and type(SWW.speedLit) == "function" and type(SWW.speedWords) == "function"
        and SWW.SPEED_ICONS and SWW.SPEED_ICONS[4] == "wait" and SWW.SPEED_WORDS and SWW.SPEED_WORDS[1] == "IGUI_BackButton_Play")
    check("time buttons: the lit rule (x5 lights the third key; past Wait lights Wait's)",
        SWW.speedLit(2, 2) and not SWW.speedLit(1, 2) and SWW.speedLit(4, 5) and not SWW.speedLit(3, 5))
    SW.speed = 2
    local s1 = sframe()
    local fw, fh = faceOf(s1)
    check("simple: the face is drawn", fw ~= nil, s1)
    check("simple: no speed keys on the watch (no click areas speed0 .. speed4)", noSpeedHits(), s1)
    check("simple: no key drawn (no box, no icon)", not s1:find("rect {", 1, true) and not s1:find("icon {", 1, true), s1)
    check("simple: the panel is the face alone", fh and si.h == fh and si.w == fw, ser({ si.w, si.h, fw, fh }))
    local noOld = true
    for _, id in ipairs({ "start", "speed", "alarm", "set" }) do if hitOf(id) then noOld = false end end
    check("simple: no Start, Speed, Alarm or Set button on the face", noOld and not s1:find("button {", 1, true), s1)
    check("simple: the alarm line and the face's fold stay", hitOf("alarmline") ~= nil and hitOf("fold") ~= nil)
    -- the seconds in the time's own type: one string HH:MM:SS in font 5 (the stub's big font), no small seconds
    check("simple: the time and its seconds one string in the big type", s1:find("chip text {1=9:41:%d%d,[^}]*8=5}") ~= nil, s1)
    -- the width holds the whole string with every digit an 8 (the stub measures 6 a character: 7 for "8:88:88")
    check("simple: the face is wide enough for the time with its seconds", fw and fw >= 2 * 8 + 7 * 6, fw)
    -- the belt's keys press through W.act("speedN") (B.speedKey): x5 is Fast Forward x 1, the fifth Wait
    SW.log = {}
    SWW.act("speed2")
    SWW.act("speed4")
    check("time buttons: the belt's presses (W.act speed2, speed4) set the game's speed", SW.log[1] == "button Fast Forward x 1" and SW.log[2] == "button Wait", ser(SW.log))
    check("time buttons: the pad's words for a speed key are the belt's", SWW.padLabel("speed1", 1) == "IGUI_BackButton_Play" and SWW.padLabel("speed0", 1) == "UI_optionscreen_binding_Pause" and SWW.padLabel("speed4", 1) == "IGUI_BackButton_FF3")
    -- folded: one thin line, nothing under it
    si:_act("fold")
    local s3 = sframe()
    local _, th = faceOf(s3)
    check("simple (folded): the thin line alone", th and si.h == th and noSpeedHits(), s3)
    si:_act("fold")
    -- the alarm's setting: its own keys in the face, no speed keys
    si:_act("alarmline")
    local s4 = sframe()
    local _, sh4 = faceOf(s4)
    check("simple (setting the alarm): - + and Done in the face, the panel the face alone",
        hitOf("setup") and hitOf("set") and noSpeedHits() and sh4 and si.h == sh4, s4)
    si:_act("set")
    -- on a server: the face with "Server time"
    SW.client = true
    local s5 = sframe()
    local _, sh5 = faceOf(s5)
    check("simple (server): the face alone with Server time", noSpeedHits() and sh5 and si.h == sh5 and s5:find("UI_ZeD_WatchPlain_ServerTime", 1, true), s5)
    SW.client = false
    -- no watch: nothing (the panel at no size, no click areas), Simple or not, server or not
    SW.worn = {}
    local s6 = sframe()
    check("simple (no watch): nothing drawn, no size, no click areas", not s6:find("fill ", 1, true) and si.w == 0 and si.h == 0 and #si._hit == 0, s6)
    SW.simple = false
    local s6b = sframe()
    check("no watch (not Simple): no tape deck, nothing drawn", not s6b:find("tex ", 1, true) and si.w == 0 and #si._hit == 0, s6b)
    SW.client = true
    local s7 = sframe()
    check("no watch (server): nothing drawn", not s7:find("fill ", 1, true) and si.w == 0 and #si._hit == 0, s7)
    SW.client, SW.simple = false, true
    -- the step aside (QA B8-3): a World window over the corner moves the face left of it
    wear(SW, "Base.WristWatch_Left_DigitalBlack", "LeftWrist", true)
    sframe()
    local x0, y0 = si.x, si.y
    local win = { x = x0 - 50, y = 0, w = 400, h = y0 + si.h + 40 }
    function win:getIsVisible() return true end
    function win:getX() return self.x end
    function win:getY() return self.y end
    function win:getWidth() return self.w end
    function win:getHeight() return self.h end
    SW.env.getPlayerScreenHeight = function() return 1080 end
    SW.env.ZeD_WorldWindow = { getWindow = function() return win end }
    sframe()
    check("simple: steps aside from an open window", si.x + si.w <= win.x and si.y == y0, ser({ si.x, si.w, win.x }))
    SW.env.ZeD_WorldWindow = nil
    check("simple: no frame logged an error", #swErr == 0, swErr[1])
    local _ = swIt
end

print("hud_perf_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
