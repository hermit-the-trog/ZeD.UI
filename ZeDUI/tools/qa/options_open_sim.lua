-- ZeDUI/tools/qa/options_open_sim.lua  (Dec 23 2026, Build): what opening Options takes with many mods' settings on the
-- game's Mods page, with no game running. The real ZeD_MainMenuOptions.lua and ZeD_MainMenuOptionGroups.lua over
-- stand-in pages, and table.sort as the game has it: a quicksort on the first item, at its slowest on rows already in
-- order. The work is counted (Lua's own steps, and walks over the long page), not timed.
--   * a setting more is a fixed bit more work, however many there are
--   * the long page is not walked once for each of ZeD's own options
--   * the rows are the same: in their order on the page, each with its label, ZeD's own on ZeD setup, one page per mod
-- What it can't show: the time in the game, and what the game's own part of opening takes.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/options_open_sim.lua
-- It prints FAIL lines and a last line "options_open_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]options_open_sim%.lua$", "")
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function noop() end

-- the game's table.sort: the first item of a run is its pivot
local function quick(t, l, r, lt)
    if r <= l then return end
    local p = t[l]
    t[l], t[r] = t[r], p
    local s = l
    for v = l, r - 1 do
        local x = t[v]
        if lt(x, p) then t[v], t[s] = t[s], x; s = s + 1 end
    end
    t[s], t[r] = t[r], t[s]
    quick(t, l, s - 1, lt)
    return quick(t, s + 1, r, lt)
end
table.sort = function(t, lt) quick(t, 1, #t, lt or function(a, b) return a < b end) end

-- walks over a long list, counted (the files ask for the global)
local realIpairs, longWalks = ipairs, 0
ipairs = function(t) if #t > 300 then longWalks = longWalks + 1 end return realIpairs(t) end

require = noop
Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
getText = function(k) return tostring(k) end
getTextOrNull = function() return nil end
getKeyName = function(k) return "K" .. k end
isDebugEnabled = function() return false end
UIFont = { Small = 1, Medium = 2 }
Keyboard, JoypadState = {}, {}
GameKeyboard = { setDoLuaKeyPressed = noop }

-- ---------------------------------------------------------------------------
-- ONE OPTIONS SCREEN: the game's pages, then ZeD's own options and nMods mods with nOpts settings each
-- ---------------------------------------------------------------------------
local function world(nMods, nOpts)
    local E = {}
    E.__index = E
    function E:getChildren() return self.children end
    function E:getAbsoluteX() return self.ax end
    function E:getAbsoluteY() return self.ay end
    function E:getName() return self.name end
    local id = 0
    local function el(ty, x, y, w, h, t)
        id = id + 1
        t = t or {}
        t.Type, t.ax, t.ay, t.width, t.height, t.ID = ty, x, y, w, h, id
        return setmetatable(t, E)
    end
    local function add(p, c) p.children = p.children or {}; p.children[#p.children + 1] = c; return c end
    local go = { options = {}, changed = false }
    local list = {}
    local function page(name, n)
        local v = el("ISPanelJoypad", 0, 0, 1000, 1000)
        for i = 1, n do
            add(v, el("ISLabel", 20, i * 30, 200, 20, { name = name .. " " .. i }))
            local c = add(v, el("ISComboBox", 400, i * 30, 200, 20, { options = { "a", "b", "c" }, selected = 1 }))
            go.options[#go.options + 1] = { name = name .. i, control = c }
        end
        list[#list + 1] = { name = name, view = v }
        return v
    end
    page("UI_optionscreen_display", 40); page("UI_optionscreen_UI", 60); page("UI_optionscreen_audio", 20)
    page("UI_optionscreen_keybinding", 0); page("UI_optionscreen_accessibility", 20); page("UI_optionscreen_controller", 15)
    local mods = page("UI_mainscreen_mods", 0)
    MainOptions = { keyText = {}, keys = {}, getKeyPrefix = function() return "" end }
    PZAPI = { ModOptions = { Data = {}, Dict = {}, getOptions = function(self, k) return self.Dict[k] end } }
    local y = 0
    local function mod(mid, name, opts)
        local o = { modOptionsID = mid, name = name, data = {}, dict = {}, getOption = function(self, k) return self.dict[k] end }
        y = y + 40
        add(mods, el("ISLabel", 20, y, 300, 30, { name = name, font = UIFont.Medium }))
        for _, s in realIpairs(opts) do
            y = y + 30
            add(mods, el("ISLabel", 20, y, 200, 20, { name = s.id }))
            local op = { id = s.id, name = s.id, type = s.key and "keybind" or "combobox", zedNameKey = mid == "ZeD_UI" and s.id or nil, getValue = function() return 1 end }
            if s.key then
                local b = add(mods, el("ISButton", 400, y, 200, 20, { title = "K" }))
                op.element = { txt = el("ISLabel", 0, 0, 1, 1, { name = s.id }), btn = b, keyCode = 0, isModBind = true }
                MainOptions.keyText[#MainOptions.keyText + 1] = op.element
            else
                op.element = add(mods, el("ISComboBox", 400, y, 200, 20, { options = { "Off", "On", "x", "z", "w" }, selected = 1 }))
            end
            o.data[#o.data + 1] = op
            o.dict[s.id] = op
        end
        PZAPI.ModOptions.Data[#PZAPI.ModOptions.Data + 1] = o
        PZAPI.ModOptions.Dict[mid] = o
    end
    local function derive(base, name) local c = setmetatable({}, { __index = base }); c.__index = c; c.Type = name; return c end
    ISPanel = { derive = derive }
    ZeD_MMWindow = { derive = derive, new = function(cls, kind) return setmetatable({ kind = kind }, cls) end }
    ZeD_Window = { prerender = noop, render = noop }
    MainScreen = { onMenuItemMouseDownMainMenu = noop, instance = { inGame = false, mainOptions = { gameOptions = go, tabs = { viewList = list }, toUI = noop } } }
    ZeD = { tr = function(k) return k end, btnCase = function(s) return s end, textCase = function(s) return s end, _trGen = 1, logOnce = noop,
            T = { px = function(v) return v end }, Atoms = {}, Compat = {}, GameCall = {} }
    local MM = { U = {}, ctx = {}, ui = { plain = function(s) return s end }, now = function() return 100000 end, wheel = noop, addView = noop }
    ZeD.MainMenu = MM
    for _, f in realIpairs({ "ZeD_ModOrder.lua", "ZeD_MainMenuOptionGroups.lua", "ZeD_MainMenuOptions.lua" }) do assert(loadfile(CDIR .. f))() end
    local own, seen = {}, {}
    for _, g in realIpairs(MM.optionGroups.ZED_GROUPS) do
        for _, e in realIpairs(g[2] or {}) do
            if not seen[e[1]] then seen[e[1]] = true; own[#own + 1] = { id = e[1], key = e[1] == "nearbyLootKey" } end
        end
    end
    mod("ZeD_UI", "ZeD-GUI", own)
    for m = 1, nMods do
        local t = {}
        for i = 1, nOpts do t[i] = { id = "m" .. m .. "o" .. i } end
        mod("Mod" .. m, "Mod " .. m, t)
    end
    local w = ZeD_MMOptions:new(false)
    w.field = { setVisible = noop, isFocused = noop, unfocus = noop }
    w.find = { getInternalText = function() return "" end, setText = noop, isFocused = noop, unfocus = noop }
    return { w = w, MM = MM, own = own, mods = list[#list], rows = #mods.children }
end

--- The Lua steps fn takes, to the hundred.
local function steps(fn)
    local n = 0
    debug.sethook(function() n = n + 100 end, "", 100)
    local ok, err = pcall(fn)
    debug.sethook()
    return n, ok, err
end

-- ---------------------------------------------------------------------------
print("-- the work of one opening")
-- ---------------------------------------------------------------------------
local few, many = world(20, 10), nil
local a0, ok0, e0 = steps(function() few.w:onShow() end)
check("Options opens with 20 mods' settings", ok0, e0)
many = world(80, 10)
longWalks = 0
local a1, ok1, e1 = steps(function() many.w:onShow() end)
check("and with 80 mods'", ok1, e1)
local each = (a1 - a0) / (many.rows - few.rows)
print(string.format("   20 mods x 10: %d steps; 80 mods x 10: %d steps, %d for each setting or label more; the long lists walked %d times", a0, a1, each, longWalks))
check("a setting or a label more: under 500 steps", each < 500, math.floor(each))
check("the long page is not walked once for each of ZeD's options (" .. #many.own .. ")", longWalks < 20, longWalks)
-- (the rows alone, where the game's sort showed)
local r0 = steps(function() few.MM.optionRows(few.mods) end)
local r1 = steps(function() many.MM.optionRows(many.mods) end)
check("the Mods page's rows: four times the mods, no more than four times the work", r1 / r0 <= 4, string.format("%.1f times", r1 / r0))

-- ---------------------------------------------------------------------------
print("-- the rows are as they were")
-- ---------------------------------------------------------------------------
do
    local rows = many.MM.optionRows(many.mods)
    local bad, heads, opts, unnamed = 0, 0, 0, 0
    for i, r in realIpairs(rows) do
        if i > 1 and rows[i - 1].y > r.y then bad = bad + 1 end
        if r.kind == "header" then heads = heads + 1 else opts = opts + 1; if r.label == "" then unnamed = unnamed + 1 end end
    end
    check("top to bottom", bad == 0, bad)
    check("a heading for each mod and ZeD", heads == 81, heads)
    check("every setting, each with its label", opts == 800 + #many.own and unnamed == 0, opts .. " " .. unnamed)
    check("a mod's heading is over its own settings", rows[#rows].label == "m80o10" and rows[#rows - 10].kind == "header" and rows[#rows - 10].text == "Mod 80")
    -- (rows side by side: the left one first, whichever came first; the ones on one spot as they came)
    local E = { getAbsoluteX = function(s) return s.ax end, getAbsoluteY = function(s) return s.ay end }
    E.__index = E
    local function tick(x, y, n) return setmetatable({ Type = "ISTickBox", ax = x, ay = y, width = 20, height = 20, options = { n }, selected = {} }, E) end
    local kids = { tick(300, 101, "right"), tick(20, 100, "left"), tick(20, 40, "top"), tick(20, 160, "one"), tick(20, 160, "two") }
    local t = {}
    for i, r in realIpairs(many.MM.optionRows({ view = { getChildren = function() return kids end } })) do t[i] = r.label end
    check("side by side: left to right", table.concat(t, ",") == "top,left,right,one,two", table.concat(t, ","))
end
do
    local w = many.w
    local pages, subs = w:pages(), 0
    local setup = nil
    for _, p in realIpairs(pages) do
        if p.sub then
            subs = subs + 1
            if p.count ~= 10 or #w:rowsFor(p) ~= 10 then check("ten settings on " .. p.title, false, p.count) end
        end
        if p.setup then setup = w:rowsFor(p) end
    end
    check("a page for each mod, none for ZeD", subs == 80, subs)
    local gc = w:groupCache()
    local marked = 0
    for _, r in realIpairs(gc.rows.mods) do if r.zedOwn then marked = marked + 1 end end
    check("each of ZeD's options is marked as its own on the Mods page", marked == #many.own, marked .. " of " .. #many.own)
    local key, last, copies = nil, nil, 0
    for _, r in realIpairs(setup or {}) do
        if r.setupCopy then copies = copies + 1 end
        if r.labelKey == "nearbyLootKey" then key = r end
        if r.labelKey == "uiScale" then last = r end
    end
    check("ZeD setup has their copies", copies > 40, copies)
    check("the key option's row is found by its button", key ~= nil and key.control ~= nil and key.control.title == "K" and key.labelKey == "nearbyLootKey")
    check("and a drop-down's by itself", last ~= nil and last.control == PZAPI.ModOptions.Dict.ZeD_UI.dict.uiScale.element)
    check("nothing counts as changed", w:changedCount() == 0, w:changedCount())
end

print(string.format("options_open_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
