-- ZeDUI/tools/qa/v12_whole_sim.lua  (Dec 13 2026, Build): ZeD with the interface mods a whole collection carries, no game
-- running. ZeD's real code (cut from its files, or whole ModSupport files) over stubs; each mod is a stand-in written
-- here in the shape of its published code, which is never run.
--   HOTBAR  Clean HotBar and Comfy Grid wrap the belt's empty hotbar at boot: parked while the belt is on, theirs and
--           the game's bar both drawn and placed after safe mode, and parked again
--   MENU    Neat Building loaded before ZeD puts its world menu back over ZeD's at boot: ZeD's on top, the mod's called
--           once, nothing goes round; loaded after ZeD: left alone
--   ICONS   Icons Inventory's welcome window waits while ZeD has the windows, shows in safe mode
--   RINGS   Clean HotBar's wear rings only on a hand slot that shows
--   COMMA   the equipment panels' key: ZeD's Equipment tab while docked, the mod's when popped out and in safe mode
--   AEGIS   Aegis Admin Panel's buttons start clear of the Character window; a dragged or saved place stays
--   SHORT   The Shortcut's bar starts above the belt; a dragged place stays; its slots open ZeD's Craft and Build tabs
--           on the recipe; its key waits while ZeD's Options are up
--   LUNGS   GSA : M2 Flamethrower's lung irritation is a line of the upper torso on the Health tab
--   LUMBER  Advanced Lumberjack's bonuses, this level's and the next one's, on the skill's card
--   HIDE    Modern Status's Hide vanilla moodles hides ZeD's too
--   ASK     ZeD's Mods screen turns a mod off without Mod Manager's own question
-- Run from the repo root:  lua51 ZeDUI/tools/qa/v12_whole_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]v12_whole_sim%.lua$", "")
local Z = ROOT .. "42/media/lua/client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, d)
    checks = checks + 1
    if not ok then failed = failed + 1; io.write("FAIL " .. name .. (d ~= nil and " (" .. tostring(d) .. ")" or "") .. "\n") end
end
print = function() end
local function read(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"):gsub("\r\n", "\n"); f:close(); return s end
local function cut(src, from, to)
    local a = assert(src:find(from, 1, true), from)
    local b = assert(src:find(to, a, true), to)
    return src:sub(a, b - 1)
end
local function has(p) local f = io.open(Z .. p, "rb"); if f then f:close() end; return f ~= nil end   -- (the 1.1 line has fewer of them)
local function events()
    Events = setmetatable({}, { __index = function(t, k)
        local e = { fns = {} }
        e.Add = function(f) e.fns[#e.fns + 1] = f end
        e.fire = function(...) for _, f in ipairs(e.fns) do f(...) end end
        rawset(t, k, e); return e
    end })
end
local SAFE = {}
local MODS = {}
function getActivatedMods() return { size = function() return #MODS end, get = function(_, i) return MODS[i + 1] end } end
local function zed() ZeD = { Safe = { _originals = {}, on = function(n) return SAFE.all or (n and SAFE[n]) or false end }, ModSupport = {} } end

-- HOTBAR ---------------------------------------------------------------------
do
    zed()
    local drawn, placed
    ISHotbar = { render = function() drawn[#drawn + 1] = "game" end, prerender = function() end,
                 setSizeAndPosition = function(s) placed[#placed + 1] = "game"; s.x = 500 end }
    local hb = setmetatable({ setX = function(s, v) s.x = v end, setY = function(s, v) s.y = v end }, { __index = function(_, k) return ISHotbar[k] end })
    local src = cut(read(Z .. "Overrides/Belt.lua"), "-- The bar's own methods as they were", "local function apply()")
    getNumActivePlayers = function() return 1 end
    getPlayerHotbar = function() return hb end
    local park, unpark = assert(loadstring(src .. "\nreturn parkHotbar, unparkHotbar"))()
    drawn, placed = {}, {}
    park(); hb:render()
    check("HOTBAR parked: nothing drawn, off screen", #drawn == 0 and hb.x == -10000, hb.x)
    unpark(); hb:render()
    check("HOTBAR no mod: the game's bar back", table.concat(drawn, ",") == "game" and hb.x == 500 and hb.keepOnScreen == nil)
    park()
    -- at boot: Clean HotBar's reorder wraps all it finds, its bar drawn inside; Comfy Grid's size wrap on top
    local r, s = ISHotbar.render, ISHotbar.setSizeAndPosition
    ISHotbar.render = function(self) r(self); drawn[#drawn + 1] = "ghost" end
    ISHotbar.setSizeAndPosition = function(self) self.metrics = true; return s(self) end
    park()
    drawn, placed = {}, {}
    hb:render(); hb:setSizeAndPosition()
    check("HOTBAR wrapped: parked again", #drawn == 0 and #placed == 0 and hb.x == -10000)
    for i = 1, 3 do
        unpark(); drawn, placed = {}, {}
        hb:setSizeAndPosition(); hb:render()
        check("HOTBAR safe mode, round " .. i .. ": the mod's wrapper and the bar under it", table.concat(drawn, ",") == "game,ghost" and hb.x == 500 and hb.metrics, table.concat(drawn, ",") .. " " .. tostring(hb.x))
        park(); drawn = {}; hb:render()
        check("HOTBAR parked, round " .. i, #drawn == 0 and hb.x == -10000)
    end
end

-- MENU -----------------------------------------------------------------------
do
    local src = read(Z .. "Overrides/ContextMenu.lua")
    local body = cut(src, "local worldUnder, worldDepth = { V.worldCreateMenu }", "-- ---------------------------------------------------------------------------\n-- INVENTORY RMB PATH")
    local pre = "local V = ...\nlocal function _isGamepadActive() return false end\nlocal function _dragCancelEats() return false end\nlocal function _playerScreenAnchor() end\n"
    getMouseX, getMouseY = function() return 7 end, function() return 8 end
    local calls
    local function run(before)
        events(); zed(); calls = {}
        local function game() calls[#calls + 1] = "game"; return {} end
        ISWorldObjectContextMenu = { createMenu = game }
        local W = ISWorldObjectContextMenu
        local function neat()
            W._NB_old_createMenu = W._NB_old_createMenu or W.createMenu
            return function(...) calls[#calls + 1] = "neat"; return W._NB_old_createMenu(...) end
        end
        local wrapper
        if before then wrapper = neat() end
        assert(loadstring(pre .. body))({ worldCreateMenu = W.createMenu })
        if not before then wrapper = neat() end
        W.createMenu = wrapper        -- (its options applied, at boot)
        Events.OnGameStart.fire()
        return W, wrapper
    end
    for _, before in ipairs({ true, false }) do
        local W, wrapper = run(before)
        local name = before and "MENU Neat before ZeD" or "MENU Neat after ZeD"
        local m = W.createMenu(0, { 1 }, 1, 2, false)
        check(name .. ": ZeD's anchor is on the menu", m and m._zedAnchorX == 7)
        check(name .. ": each called once", table.concat(calls, ",") == "neat,game", table.concat(calls, ","))
        if before then
            W.createMenu = W._NB_old_createMenu       -- (switched off in its options, mid-game)
            Events.EveryOneMinute.fire(); calls = {}
            m = W.createMenu(0, { 1 }, 1, 2, false)
            check(name .. ": its switch off in game: ZeD's still on", m._zedAnchorX == 7 and table.concat(calls, ",") == "game")
        else check(name .. ": left alone", W.createMenu == wrapper) end
    end
end

local function support(file, mods, req, ready)      -- ready(): puts in what the file uses, after the reset
    events(); zed(); MODS = mods
    if ready then ready() end
    require = function(n) return req and req[n] or true end
    ZeD_CharacterWindow = { opened = {}, openTab = function(pn, t, tog) local o = ZeD_CharacterWindow.opened; o[#o + 1] = t .. tostring(tog) end }
    assert(loadstring(read(Z .. "ModSupport/" .. file)))()
end

-- ICONS ----------------------------------------------------------------------
if has("ModSupport/IconsInventory.lua") then
    local shown = 0
    local O = { showIfShould = function() shown = shown + 1 end }
    support("IconsInventory.lua", { "\\IconsInventory" }, { ["IconsInventory/Onboarding"] = O })
    Events.OnGameBoot.fire(); Events.OnGameBoot.fire()
    O.showIfShould(1); check("ICONS the welcome waits while ZeD has the windows", shown == 0)
    SAFE.windows = true; O.showIfShould(1); SAFE.windows = nil
    check("ICONS and shows in safe mode, once", shown == 1, shown)
    support("IconsInventory.lua", {}, {})
    check("ICONS without the mod: nothing", #Events.OnGameBoot.fns == 0)
end

-- RINGS ----------------------------------------------------------------------
if has("ModSupport/CleanHotBar.lua") then
    local n
    CEEquippedItemState = { renderItemState = function() n = n + 1 end, renderStateIcon = function() n = n + 1 end }
    CEWeaponState = { renderWeaponState = function() n = n + 1 end }
    support("CleanHotBar.lua", { "CleanHotBar" })
    Events.OnGameBoot.fire()
    local function slot(v) return { getIsVisible = function() return v end } end
    local function all(p, primary)
        n = 0
        CEEquippedItemState.renderItemState(p, {}, 0, 0, 1, 1, primary); CEEquippedItemState.renderStateIcon(p, {}, 0, 0, 1, 1, primary)
        CEWeaponState.renderWeaponState(p, {}, 0, 0, 1, 1, primary)
        return n
    end
    check("RINGS none on hidden slots", all({ mainHand = slot(false), offHand = slot(false) }, true) == 0)
    check("RINGS on slots that show", all({ mainHand = slot(true), offHand = slot(false) }, true) == 3)
    check("RINGS each hand by its own slot", all({ mainHand = slot(true), offHand = slot(false) }, false) == 0)
end

-- COMMA ----------------------------------------------------------------------
if has("ModSupport/EquipmentPanels.lua") then
    local page = {}
    getPlayerInventory = function() return page end
    getSpecificPlayer = function() return {} end
    getCore = function() return { getKey = function(_, k) return (k == "equipment_toggle_window" or k == "neq_toggle_equipment") and 51 or 0 end } end
    local function press(k) ZeD_CharacterWindow.opened = {}; Events.OnKeyPressed.fire(k); return table.concat(ZeD_CharacterWindow.opened, ",") end
    for _, id in ipairs({ "EQUIPMENT_UI", "EQUIPMENT_UI_B42", "EquipmentUI_B42" }) do
        support("EquipmentPanels.lua", { id })
        local sp = { isDocked = true }
        page.notlocSidePanelManager = { sidePanelData = { { keybind = "equipment_toggle_window", sidePanel = sp } } }
        check("COMMA " .. id .. " docked: ZeD's Equipment tab", press(51) == "equiptrue", press(51))
        check("COMMA " .. id .. ": no other key", press(52) == "")
        sp.isDocked = false
        check("COMMA " .. id .. " popped out: the mod's", press(51) == "")
        sp.isDocked = true; SAFE.windows = true
        check("COMMA " .. id .. " safe mode: the mod's", press(51) == ""); SAFE.windows = nil
    end
    page = { neqEquipmentPanel = { docked = true } }
    support("EquipmentPanels.lua", { "NeatUI_Equipment" })
    check("COMMA NeatUI Equipment docked", press(51) == "equiptrue")
    page.neqEquipmentPanel.docked = false
    check("COMMA NeatUI Equipment detached: the mod's", press(51) == "")
    page = {}
    check("COMMA no panel yet: nothing", press(51) == "")
    support("EquipmentPanels.lua", { "CleanUI" })
    check("COMMA without those mods: no handler", #Events.OnKeyPressed.fns == 0)
end

-- AEGIS ----------------------------------------------------------------------
if has("ModSupport/AP.lua") then
    getCore = function() return { getScreenWidth = function() return 3840 end, getScreenHeight = function() return 2160 end } end
    local pref = {}
    Aegis = { getPref = function(k) return pref[k] end }
    local function dock() return { x = 1720, y = 16, setX = function(s, v) s.x = v end, setY = function(s, v) s.y = v end, getWidth = function() return 56 end } end
    AegisHudDock = {}
    support("AP.lua", { "AP" })
    Events.OnTick.fire()
    AegisHudDock.instance = dock(); Events.OnTick.fire()
    check("AEGIS its buttons start at the right edge", AegisHudDock.instance.x == 3776 and AegisHudDock.instance.y == 972)
    AegisHudDock.instance.x = 400; Events.OnTick.fire()
    check("AEGIS a drag stays", AegisHudDock.instance.x == 400)
    pref = { hudDockX = "90", hudDockY = "80" }
    AegisHudDock.instance = dock(); AegisHudDock.instance.x = 90; Events.OnTick.fire()
    check("AEGIS the player's saved place stays", AegisHudDock.instance.x == 90)
    pref = {}; SAFE.windows = true
    AegisHudDock.instance = dock(); Events.OnTick.fire()
    check("AEGIS safe mode: the mod's place", AegisHudDock.instance.x == 1720); SAFE.windows = nil
end

-- SHORT ----------------------------------------------------------------------
if has("ModSupport/TheShortcut.lua") then
    getCore = function() return { getScreenWidth = function() return 3840 end, getScreenHeight = function() return 2160 end } end
    local function bar(x, y, w, h)
        return { x = x, y = y, setX = function(s, v) s.x = v end, getX = function(s) return s.x end, getY = function(s) return s.y end, setY = function(s, v) s.y = math.max(0, v) end,   -- (the game lets no panel above the screen)
            getWidth = function() return w or 312 end, getHeight = function() return h or 80 end, controlWidget = { n = 0, updatePosition = function(s) s.n = s.n + 1 end } }
    end
    support("TheShortcut.lua", { "TheShortcut" })
    local belt, T0 = ZeD.Belt, ZeD.T
    local hud = { _drawn = false, getIsVisible = function() return true end, getY = function() return 2040 end }
    ZeD.Belt = { getHUD = function() return hud end }
    ZeD.T = { px = function(n) return n end }
    Shortcut = { panel = bar(1764, 1980) }
    Events.OnTick.fire()
    check("SHORT waits for the belt", Shortcut.panel.y == 1980)
    hud._drawn = true; Events.OnTick.fire()
    check("SHORT its bar starts above the belt", Shortcut.panel.y == 1948 and Shortcut.panel.controlWidget.n == 1)
    Shortcut.panel.y = 500; Events.OnTick.fire()
    check("SHORT a drag stays", Shortcut.panel.y == 500)
    Shortcut.panel = bar(90, 1980); Events.OnTick.fire()
    check("SHORT the player's saved place stays", Shortcut.panel.y == 1980)
    SAFE.belt = true; Shortcut.panel = bar(1764, 1980); Events.OnTick.fire()
    check("SHORT safe mode: the mod's place", Shortcut.panel.y == 1980); SAFE.belt = nil
    -- (Dec 23 2026, QA's rest-1) the moodles at the bottom, before and during play, in one row and two
    local mood, saved, m0 = "bottom", { x = 1, y = 1 }, ZeD.Moodles
    local rect = nil
    ZeD.Moodles = { place = function() return mood end, size = function() return 64 end, rect = function() return rect end }
    Shortcut = { panel = bar(1764, 1980), setPanelPosition = function(x, y) saved = { x = x, y = y } end }
    Events.OnGameStart.fire(); Events.OnGameStart.fire(); Events.OnTick.fire()
    check("SHORT above the moodles at the bottom", Shortcut.panel.y == 1948 - 64 - 12, Shortcut.panel.y)
    rect = { place = "bottom", rows = 2, perRow = 20 }; Events.OnTick.fire()
    check("SHORT ... and above two rows of them", Shortcut.panel.y == 1948 - 128 - 10 - 12, Shortcut.panel.y)
    rect, mood = nil, "right"; Events.OnTick.fire()
    check("SHORT the moodles moved to the side in play: down on the belt", Shortcut.panel.y == 1948, Shortcut.panel.y)
    mood = "bottom"; Events.OnTick.fire()
    check("SHORT ... and up again", Shortcut.panel.y == 1872, Shortcut.panel.y)
    -- the mod keeps its place at a death and at its settings: not one ZeD gave it
    Shortcut.setPanelPosition(1764, 1872)
    check("SHORT a place ZeD gave it is not kept", saved.x == nil and saved.y == nil, saved.y)
    Shortcut.panel = bar(1764, 1948); Events.OnTick.fire()
    check("SHORT one 1.2.4 left kept above the belt goes up too", Shortcut.panel.y == 1872, Shortcut.panel.y)
    Shortcut.panel.moving = true; Shortcut.panel.x, Shortcut.panel.y = 1500, 900; Events.OnTick.fire()
    Shortcut.setPanelPosition(1500, 900); Shortcut.panel.moving = false; Events.OnTick.fire()
    check("SHORT a drag stays and is kept", Shortcut.panel.y == 900 and saved.x == 1500 and saved.y == 900, Shortcut.panel.y)
    mood = "right"; Events.OnTick.fire()
    check("SHORT ... whatever the moodles do", Shortcut.panel.y == 900, Shortcut.panel.y)
    -- two of the mod's settings changed while the game is paused (no tick between), and what 1.2.4 left kept of a bar
    -- that was made bigger after
    mood, saved = "right", { x = 1, y = 1 }
    Shortcut.panel = bar(1764, 1980); Events.OnTick.fire()
    Shortcut.setPanelPosition(1764, 1948); Shortcut.panel = bar(1734, 1980, 372)
    Shortcut.setPanelPosition(1734, 1980)
    check("SHORT two settings changed while paused: the mod's first place is not kept", saved.x == nil and saved.y == nil, saved.y)
    Shortcut.panel = bar(1704, 1980, 432); Events.OnTick.fire()
    check("SHORT ... and it goes above the belt after", Shortcut.panel.x == 1704 and Shortcut.panel.y == 1948, Shortcut.panel.y)
    Shortcut.panel = bar(1764, 1948, 312, 144); Events.OnTick.fire()
    check("SHORT kept by 1.2.4, two rows since: above the belt", Shortcut.panel.y == 1884, Shortcut.panel.y)
    Shortcut.panel = bar(1764, 1948, 492); mood = "bottom"; Events.OnTick.fire()
    check("SHORT kept by 1.2.4, eight columns since: in the middle and above the moodles", Shortcut.panel.x == 1674 and Shortcut.panel.y == 1872, Shortcut.panel.x .. " " .. Shortcut.panel.y)
    Shortcut.panel = bar(1764, 2160 - 2000 - 100, 312, 2000); Events.OnTick.fire(); Events.OnTick.fire()
    Shortcut.setPanelPosition(1764, 0)
    check("SHORT too tall for the room: at the top, and still not the player's place", Shortcut.panel.y == 0 and saved.y == nil, Shortcut.panel.y .. " " .. tostring(saved.y))
    ZeD.Moodles = m0
    -- its slots: the mod asks for a tab with no recipe, then looks for the recipe in the game's window
    local asked, plain = {}, 0
    local e0, r0, mm0 = ISEntityUI, require, ZeD.MainMenu
    ISEntityUI = { OpenHandcraftWindow = function(p, o, q, s, r) asked[#asked + 1] = "craft " .. tostring(r and r.name) end,
        OpenBuildWindow = function(p, o, q, s, r) asked[#asked + 1] = "build " .. tostring(r and r.name) end }
    TS_MenuNavigation = { open = function(p, t, k) plain = plain + 1; return false end }
    local seen, KB = false, nil
    KB = { optionsVisible = function() return seen end }
    require = function(p) if p == "TheShortcut/Shortcut_KeyBinding" then return KB end end
    Events.OnGameStart.fire(); Events.OnGameStart.fire()
    check("SHORT a recipe's slot: the Craft tab on it", TS_MenuNavigation.open({}, { name = "Spear" }, "craft") == true and asked[1] == "craft Spear" and plain == 0)
    check("SHORT a building's slot: the Build tab on it", TS_MenuNavigation.open({}, { name = "Crate" }, "build") == true and asked[2] == "build Crate")
    SAFE.all = true
    check("SHORT safe mode: the mod's own way, once", TS_MenuNavigation.open({}, { name = "Spear" }, "craft") == false and plain == 1 and #asked == 2)
    SAFE.all = nil
    check("SHORT no options up: its key works", KB.optionsVisible() == false)
    local up = false
    ZeD.MainMenu = { pauseOpts = { isReallyVisible = function() return up end } }
    check("SHORT ZeD's Options shut: its key works", KB.optionsVisible() == false)
    up = true
    check("SHORT ZeD's Options up: its key waits", KB.optionsVisible() == true)
    up, seen = false, true
    check("SHORT the game's own Options up: as before", KB.optionsVisible() == true)
    ISEntityUI, require, ZeD.MainMenu, TS_MenuNavigation = e0, r0, mm0, nil
    ZeD.Belt, ZeD.T, Shortcut = belt, T0, nil
end

-- LUNGS ----------------------------------------------------------------------
if has("ModSupport/GSA_M2FlamethrowerNew.lua") then
    local W0 = getText
    getText = function(k) return k end
    support("GSA_M2FlamethrowerNew.lua", { "GSA_M2FlamethrowerNew" }, nil, function()
        assert(loadstring(read(ROOT .. "42/media/lua/shared/ZeD/Tr.lua"):match("function ZeD%.hm%(.-\nend\n")))()
        ZeD.HealthTab = { ex = {}, addExtras = function(id, d) ZeD.HealthTab.ex[id] = d end }
    end)
    BodyPartType = { Torso_Upper = 6, Hand_L = 0 }
    local now, d, god = 100, {}, false
    local char = { isDead = function() return false end, isGodMod = function() return god end, isInvincible = function() return false end, getModData = function() return d end }
    local function lines(t) return ZeD.HealthTab.ex.GSA_M2FlamethrowerNew.partLines(char, { getType = function() return t end }) end
    check("LUNGS the mod did not load: nothing", lines(6) == nil)
    GSA_M2Chemistry = { hours = function() return now end }
    check("LUNGS well: nothing", lines(6) == nil)
    d = { GSA_M2ChemicalCoughUntil = 102.0625, GSA_M2ChemicalSeverity = 2 }
    local l = lines(6)
    check("LUNGS its words and the time left", l and #l == 1 and l[1].text == "IGUI_GSA_Chem_Lungs2 (2:04)" and l[1].severity == "warning", l and l[1].text)
    check("LUNGS only on the chest", lines(0) == nil)
    d.GSA_M2ChemicalSeverity = 9; l = lines(6)
    check("LUNGS the worst", l[1].text:find("Lungs3", 1, true) and l[1].severity == "danger" and l[1].color.g == 0.08)
    god = true; check("LUNGS god mode: nothing, as the mod", lines(6) == nil)
    now, god = 103, false; check("LUNGS over: nothing", lines(6) == nil)
    GSA_M2Chemistry, BodyPartType, getText = nil, nil, W0
end

-- LUMBER ---------------------------------------------------------------------
if has("ModSupport/AdvancedLumberjack.lua") then
    local W0 = getText
    getText = function(k, n)
        if k == "IGUI_AL_BonusLevel" then return "Level " .. tostring(n) end
        return k .. " a <LINE> b"
    end
    support("AdvancedLumberjack.lua", { "AdvancedLumberjack" }, nil, function()
        ZeD.SkillsTab = { ex = {}, addExtras = function(id, d) ZeD.SkillsTab.ex[id] = d end }
        ZeD.SkillTipLines = {}
        local src = cut(read(Z .. "ZeD_SkillTipLines.lua"), "function L.split(message)", "-- the game's own lines for this skill")
        assert(loadstring("local L = ...\n" .. src))(ZeD.SkillTipLines)
    end)
    Perks = { Lumberjack = "Lumberjack", Chainsaw = "Chainsaw" }
    local function words(t, level)
        local o = {}
        for _, x in ipairs(ZeD.SkillsTab.ex.AdvancedLumberjack.cardLines({}, { getType = function() return t end }, { level = level }) or {}) do o[#o + 1] = x.text end
        return table.concat(o, "|")
    end
    check("LUMBER another skill: nothing", words("Axe", 3) == "")
    check("LUMBER this level and the next", words("Lumberjack", 3) == "Level 3|IGUI_AL_BonusLevel3 a|b|Level 4|IGUI_AL_BonusLevel4 a|b", words("Lumberjack", 3))
    check("LUMBER none yet: the first", words("Lumberjack", 0) == "Level 1|IGUI_AL_BonusLevel1 a|b")
    check("LUMBER all ten: the last", words("Chainsaw", 10) == "Level 10|IGUI_AL_ChainBonusLevel10 a|b")
    ALChainsawExtensions = { chainsawLevelTextPrefix = "Other" }
    check("LUMBER the chainsaw's words from its extension", words("Chainsaw", 10) == "Level 10|Other10 a|b")
    ALChainsawExtensions, Perks, getText = nil, nil, W0
end

-- HIDE -----------------------------------------------------------------------
if has("ZeD_ModMoodles.lua") then
    local S = {}
    assert(loadstring("local S = ...\n" .. cut(read(Z .. "ZeD_ModMoodles.lua"), "function S.hidden()", "-- ----------------------------------------------------------------------------\n-- Set up at each")))(S)
    check("HIDE no such mod: shown", S.hidden() == false)
    local cfg = {}
    MSConfig = { getGlobalConfig = function() return cfg end }
    check("HIDE Modern Status, off by default: shown", S.hidden() == false)
    cfg.hideOriginalMoodles = true; check("HIDE its switch on: hidden", S.hidden() == true)
    cfg = { hideOriginalMoodles = false, hideVanillaMoodles = true }; check("HIDE the mod's own order of names", S.hidden() == false)
    MSConfig.getGlobalConfig = function() error("x") end; check("HIDE an error of the mod's: shown", S.hidden() == false)
    MSConfig = nil
end

-- ASK ------------------------------------------------------------------------
check("ASK one mod off", read(Z .. "ZeD_MainMenuMods.lua"):find("m:forceActivateMods(d.modInfo, turnOn, not turnOn or nil)", 1, true))
for _, f in ipairs({ "ZeD_MainMenuModsFolders.lua", "ZeD_MainMenuModsSeps.lua" }) do
    check("ASK " .. f, read(Z .. f):find("m:forceActivateMods(d.modInfo, false, true)", 1, true) and not read(Z .. f):find("forceActivateMods(d.modInfo, false)", 1, true))
end

io.write("v12_whole_sim: " .. checks .. " checks, " .. failed .. " failed\n")
os.exit(failed > 0 and 1 or 0)
