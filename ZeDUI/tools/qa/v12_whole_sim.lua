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
--   SHORT   The Shortcut's bar starts above the belt; a dragged place stays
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
    local body = cut(src, "local origWorldCreateMenu = V.worldCreateMenu", "-- ---------------------------------------------------------------------------\n-- INVENTORY RMB PATH")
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

local function support(file, mods, req)
    events(); zed(); MODS = mods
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
    local function bar(x, y)
        return { x = x, y = y, getX = function(s) return s.x end, getY = function(s) return s.y end, setY = function(s, v) s.y = v end,
            getWidth = function() return 312 end, getHeight = function() return 80 end, controlWidget = { n = 0, updatePosition = function(s) s.n = s.n + 1 end } }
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
    ZeD.Belt, ZeD.T, Shortcut = belt, T0, nil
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
