-- ZeDUI/tools/qa/see_through_themes_sim.lua  (Dec 22 2026, Build; punch 325)
-- (Hermit, Dec 22 2026: "Add the ability to change the opacity on light and high contrast.") Each base theme keeps its
-- own See-through. The real Tokens.lua, PlayerTheme.lua, Settings.lua, ZeD_MainMenuOptionGroups.lua,
-- ZeD_MainMenuOptions.lua and ZeD_WindowMenu.lua run on Lua 5.1 over the game's ModOptions as it works (a value per
-- option, a control per option on the Mods page, ModOptions.ini as lines of text), with the wheel, the chat and TIYL's
-- Light table cut from their files. A "launch" is all of it loaded afresh. It checks:
--   FRESH    a new player: Dark at 90, Light and High contrast solid, on each theme
--   OLD      a save from before with Dark at 70: Light and High contrast solid, Dark at 70 when it comes back
--   KEPT     a pick made in Light stays through Dark and back, and through a save and a new launch
--   MENU     the window menu's row reads and sets the theme in use's pick; nothing on it is off
--   WHEEL    the Select wheel's the same
--   SPLIT    two players on two themes: each one's menu and wheel work their own theme's pick, and one player's pick
--            changes nothing the other draws
--   SETUP    ZeD setup's one row shows and sets the pick of the theme in use, live; no row for the others there; it is
--            never dimmed; a theme switch alone does not mark it changed; Apply keeps every pick, the theme and
--            See-through changed together; Discard brings every one back; Defaults puts all three on their own start;
--            Back asks about a change there with another mod's settings in the list too (it counted none, and dropped it)
--   MODS     the game's own Mods page has a row each, and each says its theme
--   CHAT     the idle dim: always in Dark, in Light and High contrast only under 100
--   TIYL     the art pages' Light table is solid whatever Light's See-through is
--   READ     words on a window stay 4.5 : 1 or more over the middle of the world's range at every step, every theme,
--            and at 60 Light and High contrast are no worse than Dark over their hardest world
-- What it can't show: the windows on screen.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/see_through_themes_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]see_through_themes_sim%.lua$", "")
local CDIR = ROOT .. "42/media/lua/client/ZeD/"
local SDIR = ROOT .. "42/media/lua/shared/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        io.write("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "") .. "\n")
    end
end
local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return "" end
    local s = f:read("*a"); f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
local function cutFn(src, open)
    local a = src:find(open, 1, true)
    local e = a and src:find("\nend\n", a, true)
    return e and src:sub(a, e + 4) or nil
end

-- ---------------------------------------------------------------------------
-- THE GAME, reduced to what these files use
-- ---------------------------------------------------------------------------
local dummy
dummy = setmetatable({}, {
    __index = function(_, k) if type(k) == "number" then return nil end return dummy end,
    __call = function() return dummy end,
    __concat = function(a, b) return tostring(a == dummy and "" or a) .. tostring(b == dummy and "" or b) end,
})
local INI = {}          -- ModOptions.ini, line by line
local handlers, players, mainOptions

local function newModOptions()
    local MO = { Data = {}, Dict = {} }
    function MO:create(id, name)
        local o = { modOptionsID = id, name = name, data = {}, dict = {} }
        function o:getOption(oid) return self.dict[oid] end
        function o:addComboBox(oid, nm, tip)
            local opt = { type = "combobox", id = oid, name = nm, tooltip = tip, values = {}, selected = 1 }
            function opt:addItem(text, sel) self.values[#self.values + 1] = getText(text); if sel then self.selected = #self.values end end
            function opt:getValue() return self.selected end
            function opt:setValue(v) self.selected = v; if self.element then self.element.selected = v end end
            function opt:setEnabled(b) if self.element then self.element.disabled = not b end end
            self.data[#self.data + 1] = opt; self.dict[oid] = opt
            return opt
        end
        function o:addKeyBind(oid, nm, key)
            local opt = { type = "keybind", id = oid, name = nm, key = key }
            function opt:getValue() return self.key end
            function opt:setValue(v) self.key = v end
            self.data[#self.data + 1] = opt; self.dict[oid] = opt
            return opt
        end
        self.Data[#self.Data + 1] = o; self.Dict[id] = o
        -- (the kinds of option this file does not look at)
        return setmetatable(o, { __index = function(_, k)
            if type(k) == "string" and k:sub(1, 3) == "add" then return function() return dummy end end
            return nil
        end })
    end
    function MO:getOptions(id) return self.Dict[id] end
    function MO:save()
        INI = {}
        for _, o in ipairs(self.Data) do
            for _, opt in ipairs(o.data) do INI[#INI + 1] = opt.type .. "|" .. o.modOptionsID .. "|" .. opt.id .. "|" .. tostring(opt.selected) end
        end
    end
    function MO:load()
        for _, l in ipairs(INI) do
            local m, id, v = l:match("^combobox|([^|]+)|([^|]+)|(.*)$")
            local o = m and self.Dict[m]
            if o and o.dict[id] and tonumber(v) then o.dict[id].selected = tonumber(v) end
        end
    end
    return MO
end

local function derive(base, name)
    local c = {}
    for k, v in pairs(base) do if type(v) == "function" then c[k] = v end end
    setmetatable(c, { __index = base })
    c.__index = c
    c.Type = name
    return c
end
local function loadZeD(dir, name)
    local f, err = loadfile(dir .. name)
    if not f then io.write("see_through_themes_sim: " .. tostring(err) .. "\n"); os.exit(1) end
    local ok, e = pcall(f)
    if not ok then io.write("see_through_themes_sim: " .. name .. ": " .. tostring(e) .. "\n"); os.exit(1) end
end

local WHEEL
-- one launch of the game: every file afresh, ModOptions.ini read, the theme put on
local function launch()
    setmetatable(_G, nil)
    handlers, players = {}, {}
    require = function() end
    getText = function(k) return k end
    getTextOrNull = function(k) return k end
    isDebugEnabled = function() return false end
    triggerEvent = function() end
    getSpecificPlayer = function(pn) return players[pn] end
    JoypadState = {}
    Keyboard = { KEY_RETURN = 28, KEY_ESCAPE = 1 }
    GameKeyboard = { setDoLuaKeyPressed = function() end }
    MainOptions = { keyText = {}, keys = {}, loadKeys = function() end }
    Events = setmetatable({}, { __index = function(t, k)
        local e = { Add = function(fn) handlers[k] = handlers[k] or {}; table.insert(handlers[k], fn) end, Remove = function() end }
        rawset(t, k, e)
        return e
    end })
    PZAPI = { ModOptions = newModOptions() }
    ISPanel = { derive = derive }
    ZeD_MMWindow = { derive = derive, joyDir = function() end, joyA = function() end }
    function ZeD_MMWindow.new(cls, kind) local o = setmetatable({}, cls); o.kind = kind; return o end
    ZeD_Window = { render = function() end, prerender = function() end, clearPaletteCache = function() end }
    ZeD_MMOptions, ZeD_CharacterWindow, ZeD_WorldWindow = nil, nil, nil
    ZeD = {
        Scale = { root = function() return 1 end, refresh = function() end },
        Text  = { checkRoleFonts = function() return false end, noFonts = true },
        Font  = { sdf = { sec = { font = 1 }, body = { font = 2 }, stat = { font = 3 }, head = { font = 4 }, title = { font = 5 } } },
        Compat = { fileReader = function() return nil end, fileWriter = function() return nil end },
        tr = function(k, ...) local a = { ... }; return k .. (#a > 0 and (":" .. table.concat(a, ",")) or "") end,
        btnCase = function(s) return s end, textCase = function(s) return s end,
    }
    setmetatable(_G, { __index = function() return dummy end })
    loadZeD(SDIR, "Tokens.lua")
    loadZeD(CDIR, "PlayerTheme.lua")
    loadZeD(CDIR, "Settings.lua")
    ZeD.QuickChords = { defaultName = function() return nil end }
    ZeD.Atoms = { wrapText = function(t) return { t } end, truncateText = function(t) return t end }
    local MM = { U = { STACK_PAD = 8 }, ctx = {}, now = function() return 0 end, wheel = function() end, clickSound = function() end,
                 hoverSound = function() end, fontH = function() return 10 end, textW = function(_, s) return #tostring(s) * 5 end,
                 bandH = function() return 30 end, addView = function() end, showView = function() end }
    MM.ui = { drawStripAndButtons = function() end, plain = function(s) return s end }
    ZeD.MainMenu = MM
    loadZeD(CDIR, "ZeD_MainMenuOptionGroups.lua")
    loadZeD(CDIR, "ZeD_MainMenuOptions.lua")
    loadZeD(CDIR, "ZeD_WindowMenu.lua")
    -- the wheel's See-through, cut
    local src = readFile(CDIR .. "ZeD_DpadWheels.lua")
    local f, err = loadstring("local Z = {}\nlocal function tr(k, ...) return ZeD.tr(k, ...) end\n"
        .. "local function inUse(on) return on and 'in use' or nil end\n" .. (cutFn(src, "local function keysOf(pn)") or "error('keysOf')\n")
        .. "local SEE_ICON = 'seethrough'\n" .. (cutFn(src, "function Z.seeThroughWheel(p, pn)") or "error('wheel')\n") .. "return Z", "=wheel cut")
    if not f then io.write("see_through_themes_sim: " .. tostring(err) .. "\n"); os.exit(1) end
    WHEEL = f()
    setmetatable(_G, nil)
    PZAPI.ModOptions:load()
    ZeD.Settings.applyThemeNow()
end

local BASES = { "dark", "light", "hicon" }
local function near(a, b) return a ~= nil and math.abs(a - b) < 1e-6 end
local function alphaIs(T, a) return near(T.surf1.a, a) and near(T.base.a, a) and near(T.surf4.a, a) and near(T.surfaceAlpha, a) end
local function onScreen(a) return near(ZeD.surfaceAlpha, a) and alphaIs(ZeD.T, a) end
local function says() return tostring(ZeD.currentBase) .. " at " .. tostring(ZeD.surfaceAlpha) end
-- a theme picked as the window menu does it
local function theme(b) ZeD.applyTheme(b); ZeD.Settings.syncToModOptions() end
local function menuRow(pn)
    for _, it in ipairs(ZeD.WindowMenu.build({ playerNum = pn or 0, noResetControl = true })) do
        if it.name == "UI_ZeD_Settings_SeeThrough" then return it end
    end
end
local function menuShows(pn)
    local n, at = 0, nil
    for i, c in ipairs((menuRow(pn) or { children = {} }).children) do if c.checked() then n = n + 1; at = i end end
    return (n == 1) and at or nil
end
local function wheelShows(pn)
    local n, at, off = 0, nil, false
    for i, e in ipairs(WHEEL.seeThroughWheel(nil, pn)) do
        if e.detail == "in use" then n = n + 1; at = i end
        if e.off then off = true end
    end
    return (n == 1 and not off) and at or nil
end

-- ---------------------------------------------------------------------------
-- FRESH
-- ---------------------------------------------------------------------------
INI = {}
launch()
local START = { dark = { 0.9, 2 }, light = { 1, 1 }, hicon = { 1, 1 } }
check("FRESH: Dark at 90 on the first launch", ZeD.currentBase == "dark" and onScreen(0.9), says())
for _, b in ipairs(BASES) do
    theme(b)
    check("FRESH: " .. b .. " starts at " .. START[b][1] * 100, ZeD.currentBase == b and onScreen(START[b][1]), says())
    check("FRESH: " .. b .. ": the menu and the wheel show it", menuShows() == START[b][2] and wheelShows(0) == START[b][2],
        tostring(menuShows()) .. " " .. tostring(wheelShows(0)))
    check("FRESH: " .. b .. ": Settings.seeThrough() is its number", ZeD.Settings.seeThrough() == START[b][1] * 100, ZeD.Settings.seeThrough())
end

-- ---------------------------------------------------------------------------
-- OLD: a ModOptions.ini from before, Dark at 70, on each theme
-- ---------------------------------------------------------------------------
for i, b in ipairs(BASES) do
    INI = { "combobox|ZeD_UI|baseTheme|" .. i, "combobox|ZeD_UI|seeThrough|4" }
    launch()
    check("OLD: Dark's 70 saved, on " .. b, ZeD.currentBase == b and onScreen(b == "dark" and 0.7 or 1), says())
    theme("light"); check("OLD: from " .. b .. " to Light: solid", onScreen(1), says())
    theme("hicon"); check("OLD: then High contrast: solid", onScreen(1), says())
    theme("dark");  check("OLD: then Dark: 70 again", onScreen(0.7), says())
end
INI = { "combobox|ZeD_UI|seeThrough|99", "combobox|ZeD_UI|seeThroughLight|0" }
launch()
check("OLD: a broken value falls to the theme's start", onScreen(0.9) and near(ZeD.surfacePicks.light, 1) and menuShows() == 2, says())

-- ---------------------------------------------------------------------------
-- MENU, WHEEL and KEPT
-- ---------------------------------------------------------------------------
INI = {}
launch()
theme("light")
local row = menuRow()
check("MENU: the row is there in Light, five steps, not off", row and #row.children == 5 and row.disabled == nil and row.state == nil)
row.children[3].onFire()
check("MENU: 80 picked in Light shows at once", onScreen(0.8) and menuShows() == 3 and wheelShows(0) == 3, says())
theme("dark")
check("KEPT: Dark is still at 90", onScreen(0.9) and menuShows() == 2, says())
theme("light")
check("KEPT: back in Light: 80", onScreen(0.8) and menuShows() == 3, says())
theme("hicon")
check("KEPT: High contrast was not touched", onScreen(1) and menuShows() == 1, says())
local slices = WHEEL.seeThroughWheel(nil, 0)
check("WHEEL: five steps, none off", #slices == 5 and wheelShows(0) == 1)
slices[5].run()
check("WHEEL: 60 picked in High contrast shows at once", onScreen(0.6) and menuShows() == 5 and wheelShows(0) == 5, says())
PZAPI.ModOptions:save()
launch()
check("KEPT: a new launch: High contrast at 60", ZeD.currentBase == "hicon" and onScreen(0.6), says())
theme("light"); check("KEPT: a new launch: Light at 80", onScreen(0.8), says())
theme("dark");  check("KEPT: a new launch: Dark at 90", onScreen(0.9), says())
local wsrc = readFile(CDIR .. "ZeD_DpadWheels.lua")
check("WHEEL: the top slice's line is the pick of its player's theme, never off",
    wsrc:find("S.seeThrough and S.seeThrough(curBase) or 90), sub = Z.seeThroughWheel },", 1, true) ~= nil)

-- ---------------------------------------------------------------------------
-- SPLIT
-- ---------------------------------------------------------------------------
INI = { "combobox|ZeD_UI|seeThrough|4" }
launch()
ZeD.splitWindows = true
local md = {}
players[1] = { getModData = function() return md end }
ZeD.Theme.set(1, "light", "red")
check("SPLIT: player 1 Dark at 70, player 2 Light solid", onScreen(0.7) and alphaIs(ZeD.Tfor(1), 1), says() .. ", " .. tostring(ZeD.Tfor(1).surfaceAlpha))
check("SPLIT: each menu shows its own theme's", menuShows(0) == 4 and menuShows(1) == 1, tostring(menuShows(0)) .. " " .. tostring(menuShows(1)))
check("SPLIT: each wheel too", wheelShows(0) == 4 and wheelShows(1) == 1, tostring(wheelShows(0)) .. " " .. tostring(wheelShows(1)))
menuRow(1).children[3].onFire()
check("SPLIT: player 2 picks 80 on the menu: Light at 80, player 1 still Dark at 70", alphaIs(ZeD.Tfor(1), 0.8) and onScreen(0.7)
    and ZeD.Tfor(1).baseKey == "light" and ZeD.currentBase == "dark", says() .. ", " .. tostring(ZeD.Tfor(1).surfaceAlpha))
WHEEL.seeThroughWheel(nil, 1)[2].run()
check("SPLIT: and 90 on the wheel", alphaIs(ZeD.Tfor(1), 0.9) and onScreen(0.7) and wheelShows(1) == 2 and wheelShows(0) == 4)
menuRow(0).children[5].onFire()
check("SPLIT: player 1 picks 60: player 2 stays at 90", onScreen(0.6) and alphaIs(ZeD.Tfor(1), 0.9))
theme("light")
check("SPLIT: both on Light: the same pick", onScreen(0.9) and alphaIs(ZeD.Tfor(1), 0.9), says())
ZeD.splitWindows = false

-- ---------------------------------------------------------------------------
-- SETUP: Options open, a control per option as the game's Mods page makes them
-- ---------------------------------------------------------------------------
local gameOptions = { changed = false, options = {} }
local modRows
local function buildScreen()
    modRows = {}
    gameOptions.options = {}
    for _, o in ipairs(PZAPI.ModOptions.Data) do
        for _, opt in ipairs(o.data) do
            local el = { options = opt.values, selected = opt.selected, ID = opt.id }
            function el:getOptionText(i) return self.options[i] end
            -- (MainOptions: any change raises the flag and runs the option's onChange with the item)
            el.onChange = function() gameOptions.changed = true; if opt.onChange then opt:onChange(el.selected) end end
            opt.element = el
            modRows[#modRows + 1] = { kind = "combo", control = el, label = opt.name }
        end
    end
end
mainOptions = { gameOptions = gameOptions }
function mainOptions:toUI() for _, o in ipairs(PZAPI.ModOptions.Data) do for _, opt in ipairs(o.data) do if opt.element then opt.element.selected = opt.selected end end end end
function mainOptions:apply()
    for _, o in ipairs(PZAPI.ModOptions.Data) do
        for _, opt in ipairs(o.data) do
            local box = opt.element
            if opt.onChangeApply and opt.selected ~= box.selected then opt:onChangeApply(box.selected) end
            opt.selected = box.selected
        end
    end
    gameOptions.changed = false
    PZAPI.ModOptions:save()
end
function gameOptions:restoreOriginalValues() end
local function openOptions()
    MainScreen = { onMenuItemMouseDownMainMenu = function() end, instance = { inGame = false, mainOptions = mainOptions } }
    buildScreen()
    local w = ZeD_MMOptions:new(false)
    w.kind = "options"
    w.field = { setVisible = function() end, isFocused = function() return false end, unfocus = function() end }
    w.find = { getInternalText = function() return "" end, setText = function() end, isFocused = function() return false end, unfocus = function() end }
    w.isVisible = function() return true end
    -- (the pages: the Mods page as the game fills it; the groups built from it are the real ones)
    local G = ZeD.MainMenu.optionGroups
    local built = nil
    local function rows() built = built or G.build({ { raw = "UI_mainscreen_mods" } }, function() return modRows end); return built end
    w.pages = function() return { { raw = "zed", setup = true }, { raw = "mods" } } end
    w.rowsFor = function(_, p) return p.setup and rows().zed or modRows end
    w._groupCache = nil
    w.zedHiddenOpts = function() return rows().zedHidden or {} end
    w:snapshot()
    return w
end
local function seeRows(w)
    local t = {}
    for _, r in ipairs(w:zedSetupRows()) do if r.labelKey == "UI_ZeD_Settings_SeeThrough" or tostring(r.label):find("SeeThrough", 1, true) then t[#t + 1] = r end end
    return t
end
local function rowById(w, id) for _, r in ipairs(w:zedSetupRows()) do if r.control and r.control.ID == id then return r end end end
local function pick(r, i) r.control.selected = i; if r.control.onChange then r.control.onChange() end end

INI = { "combobox|ZeD_UI|seeThrough|4" }
launch()
local w = openOptions()
local sr = seeRows(w)
-- (two rows by that name since punch 326: the windows', in Look, then the HUD's own, in HUD)
check("SETUP: one See-through row for the windows, a slider of five, under its plain name", #sr == 2 and sr[1].zedStyle == "scale" and #sr[1].control.options == 5
    and sr[1].labelKey == "UI_ZeD_Settings_SeeThrough" and sr[1].control:getOptionText(1) == "100", #sr)
check("SETUP: and the HUD's, a slider of seven, under the same plain name, with its own help", #sr == 2 and sr[2].zedStyle == "scale"
    and #sr[2].control.options == 7 and sr[2].labelKey == "UI_ZeD_Settings_SeeThrough" and sr[2].control:getOptionText(7) == "40"
    and sr[2].zedTipKey == "UI_ZeD_Settings_HudSeeTip" and sr[2].zedDefault == 1 and sr[2].control.selected == 1)
local see, th = sr[1], rowById(w, "baseTheme")
check("SETUP: Dark's 70 shows", see.control.selected == 4, see.control.selected)
pick(th, 2)
check("SETUP: Light picked, not applied: the row shows Light's 100", see.control.selected == 1 and ZeD.currentBase == "light" and onScreen(1), see.control.selected)
check("SETUP: a theme switch alone marks the theme changed, not See-through", w:isChanged(th) and not w:isChanged(see))
check("SETUP: a step on the row in Light", w:nudge(see, 1) ~= false and see.control.selected == 2 and onScreen(0.9), says())
check("SETUP: now it is marked", w:isChanged(see) == true)
pick(th, 3)
check("SETUP: High contrast: its own 100, still marked (Light's waits for Apply)", see.control.selected == 1 and onScreen(1) and w:isChanged(see) == true)
pick(see, 3)
pick(th, 2)
check("SETUP: back on Light: 90", see.control.selected == 2 and onScreen(0.9))
local opts = PZAPI.ModOptions:getOptions("ZeD_UI").dict
check("SETUP: nothing is stored before Apply", opts.seeThrough.selected == 4 and opts.seeThroughLight.selected == 1 and opts.seeThroughHicon.selected == 1)
-- what Back and Discard ask about: each changed setting once, ZeD's options on the one Mods page or on ZeD setup only
-- (another mod with settings: every mod a page of its own, ZeD left out of them)
check("SETUP: the count with one Mods page: the theme and two picks", w:changedCount() == 3, w:changedCount())
local onePage = w.pages
w.pages = function() return { { raw = "zed", setup = true }, { raw = "mods", heading = true }, { raw = "mod:1:Other", sub = true } } end
local rowsWas = w.rowsFor
w.rowsFor = function(s, p) if p.setup then return rowsWas(s, p) end return {} end
check("SETUP: with a page per mod they count too, so Back asks", w:changedCount() == 2, w:changedCount())
pick(th, 1); pick(see, 4); pick(th, 2)
check("SETUP: See-through and the theme there", w:changedCount() == 2 and w:isChanged(see) == true, w:changedCount())
w.pages, w.rowsFor = onePage, rowsWas
-- Discard
ZeD_MMOptions.discard(w)
ZeD.Settings.reapplyFromOptions()   -- (Settings.lua wraps the discard with it when the menu starts)
check("SETUP: Discard: Dark at 70, every pick as it was", ZeD.currentBase == "dark" and onScreen(0.7) and see.control.selected == 4
    and opts.seeThroughLight.element.selected == 1 and opts.seeThroughHicon.element.selected == 1 and near(ZeD.surfacePicks.light, 1) and near(ZeD.surfacePicks.hicon, 1), says())
check("SETUP: and not marked", not w:isChanged(see))
-- the theme and See-through together, then Apply
pick(th, 2); pick(see, 3); pick(th, 1); pick(see, 5); pick(th, 2)
mainOptions:apply()
check("SETUP: Apply with the theme and both picks changed: Light at 80", ZeD.currentBase == "light" and onScreen(0.8), says())
launch()
check("SETUP: the next launch: Light at 80", ZeD.currentBase == "light" and onScreen(0.8), says())
theme("dark"); check("SETUP: and Dark at 60", onScreen(0.6), says())
-- Defaults
theme("light")
w = openOptions()
see, th = seeRows(w)[1], rowById(w, "baseTheme")
check("SETUP: the help line's default is the theme in use's (Light 100)", see.zedDefault == nil and see.control.zedDefaultNow() == 1)
check("SETUP: Defaults has something to do", w:zedOffDefault() == true)
w:zedDefaults()
opts = PZAPI.ModOptions:getOptions("ZeD_UI").dict
check("SETUP: Defaults: Dark at 90, Light and High contrast at 100", ZeD.currentBase == "dark" and onScreen(0.9) and opts.seeThrough.element.selected == 2
    and opts.seeThroughLight.element.selected == 1 and opts.seeThroughHicon.element.selected == 1, says())
check("SETUP: then nothing is off its default", w:zedOffDefault() == false)
check("SETUP: the default there is 90", see.control.zedDefaultNow() == 2)
-- only another theme's pick off its start: the button still works
pick(th, 2); pick(see, 4); pick(th, 1)
check("SETUP: only Light's pick off: Defaults still sees it, on Dark", see.control.selected == 2 and w:zedOffDefault() == true)
-- never dimmed
local mo = readFile(CDIR .. "ZeD_MainMenuOptions.lua")
local nf = loadstring((cutFn(mo, "local function needsOff(r)") or "") .. "return needsOff")
check("SETUP: the row is never dimmed", nf ~= nil and nf()(see) == false and see.zedNeeds == nil)

-- ---------------------------------------------------------------------------
-- MODS: the game's own page
-- ---------------------------------------------------------------------------
local names = {}
for _, r in ipairs(modRows) do
    if tostring(r.label):find("SeeThrough", 1, true) then
        names[#names + 1] = r.label
        check("MODS: " .. r.label .. " keeps the name that says its theme", r.labelKey == nil, r.labelKey)
    end
end
check("MODS: a row each, named by theme, then the HUD's", #names == 4 and names[4] == "UI_ZeD_Settings_SeeThrough (UI_ZeD_Options_ZedHud)" and names[1] == "UI_ZeD_Settings_SeeThrough (UI_ZeD_Settings_Dark)"
    and names[2] == "UI_ZeD_Settings_SeeThrough (UI_ZeD_Settings_Light)" and names[3] == "UI_ZeD_Settings_SeeThrough (UI_ZeD_Settings_HighContrast)", table.concat(names, ", "))

-- ---------------------------------------------------------------------------
-- CHAT and TIYL
-- ---------------------------------------------------------------------------
do
    local ch = readFile(CDIR .. "ZeD_Chat.lua")
    local a, b = ch:find("local function dims(T)", 1, true), nil
    b = a and ch:find("function ZeD_ChatWindow:_surfaceAlpha(T)", a, true)
    local f = b and loadstring("local DIM_A = 0.35\nZeD_ChatWindow = {}\n" .. ch:sub(a, b - 1) .. cutFn(ch, "function ZeD_ChatWindow:_surfaceAlpha(T)") .. "return dims")
    check("CHAT: the rule is there", f ~= nil)
    if f then
        ZeD_Window._surfaceAlpha = function(_, T) return T.surf1.a end
        local dims = f()
        local function alpha() return ZeD_ChatWindow._surfaceAlpha({ _dim = dims(ZeD.T) }, ZeD.T) end
        for _, base in ipairs(BASES) do
            theme(base)
            ZeD.Settings.setSeeThrough(1)
            check("CHAT: " .. base .. " at 100, idle: " .. (base == "dark" and "dims" or "stays solid"), near(alpha(), base == "dark" and 0.35 or 1), alpha())
            ZeD.Settings.setSeeThrough(3)
            check("CHAT: " .. base .. " at 80, idle: dims", near(alpha(), 0.35), alpha())
        end
        check("CHAT: the idle flag follows the same rule", (cutFn(ch, "function ZeD_ChatWindow:prerender()") or ""):find("self._dim = dims(T) and self:_idle()", 1, true) ~= nil)
    end
    local ti = readFile(CDIR .. "ModSupport/TIYL_Screen.lua")
    local fn = cutFn(ti, "function Z.lightT()")
    local g = fn and loadstring("local Z, _light = {}, nil\n" .. fn .. "return Z")
    check("TIYL: the Light table is there", g ~= nil)
    if g then
        local Z = g()
        for _, base in ipairs(BASES) do
            theme(base)
            for i = 1, 5, 2 do
                ZeD.Settings.setSeeThrough(i)
                local L = Z.lightT()
                check("TIYL: " .. base .. " at step " .. i .. ": Light and solid", L.baseKey == "light" and near(L.surf1.a or 1, 1), tostring(L.baseKey) .. " " .. tostring(L.surf1.a))
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- READ
-- ---------------------------------------------------------------------------
do
    local function worst(b, a, worlds)
        local m = 99
        for ak in pairs(ZeD.AccentColors) do
            local T = {}
            ZeD.buildColors(T, b, ak, "standard", a)
            for _, sn in ipairs({ "base", "surf1", "surf2", "surf3" }) do
                local s = T[sn]
                for _, wd in ipairs(worlds) do
                    local bg = { r = s.r * a + wd * (1 - a), g = s.g * a + wd * (1 - a), b = s.b * a + wd * (1 - a) }
                    for _, k in ipairs({ "text", "textHead", "textSec", "accentText", "positiveText", "dangerText" }) do
                        m = math.min(m, ZeD.contrast(T[k], bg))
                    end
                end
            end
        end
        return m
    end
    for _, b in ipairs(BASES) do
        for _, a in ipairs({ 1, 0.9, 0.8, 0.7, 0.6 }) do
            local r = worst(b, a, { 0.35, 0.6 })
            check("READ: " .. b .. " at " .. a * 100 .. ": 4.5 or more", r >= 4.5, string.format("%.2f", r))
        end
    end
    local d = worst("dark", 0.6, { 0, 1 })
    check("READ: at 60, Light and High contrast over their hardest world are no worse than Dark", worst("light", 0.6, { 0, 1 }) >= d and worst("hicon", 0.6, { 0, 1 }) >= d)
end


-- ---------------------------------------------------------------- the setup file (QA's hunt of Dec 22 2026, c19-B4)
do
    launch()
    local FILE = nil
    ZeD.Compat.fileWriter = function() local o = {}; FILE = o; return { write = function(_, s) o[#o + 1] = s end, close = function() end } end
    ZeD.Compat.fileReader = function()
        if not FILE then return nil end
        local at, l = 0, {}
        for s in table.concat(FILE):gmatch("([^\n]*)\n") do l[#l + 1] = s end
        return { readLine = function() at = at + 1; return l[at] end, close = function() end }
    end
    local S = ZeD.Settings
    local key, see = S.nearbyLootKeyOption, S.hudSeeOption
    check("SETUP: the Nearby loot key is a key option", key ~= nil and key.type == "keybind", key and key.type)
    if key then
        key:setValue(37); see:setValue(4)
        check("SETUP: saved", S.saveSetup() == true)
        key:setValue(0); see:setValue(1)
        check("SETUP: loaded, the key is back", (S.loadSetup() or 0) > 1 and key:getValue() == 37, key:getValue())
        check("SETUP: and the lists", see:getValue() == 4, see:getValue())
        for _, bad in ipairs({ "nearbyLootKey=abc", "nearbyLootKey=-1", "nearbyLootKey=256", "nearbyLootKey=3.5", "nearbyLootKey=" }) do
            FILE = { bad .. "\n" }
            S.loadSetup()
            check("SETUP: no key takes " .. bad, key:getValue() == 37, key:getValue())
        end
    end
end

io.write("see_through_themes_sim: " .. checks .. " checks, " .. failed .. " failed\n")
if failed > 0 then os.exit(1) end
