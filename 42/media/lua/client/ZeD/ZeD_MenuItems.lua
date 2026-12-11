-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MenuItems.lua
-- ============================================================================
-- WHAT OTHER MODS ADD TO THE GAME'S MAIN MENU. Client.
--
-- ZeD's desk covers the game's main menu (its menu column is kept off the
-- screen: Overrides/MainMenu.lua), so a button a mod adds there could not be
-- reached. Each gets a row at the foot of the desk's Settings menu, in the
-- mod's own words; picking it presses the mod's own button. With no list of
-- mods, what is looked for on the game's MainScreen:
--   a label    in the menu column, that is not one of the game's own items.
--   a button   in the column or on the screen itself, its click from a mod's
--              file (ZeD.StepAside.ownerOfFn).
--   a panel    on the screen itself, a mod's, showing but under the desk. Its
--              row has the mod's name; picking it brings the panel in front
--              of the desk (the row gets a check mark), again puts it away.
--   the game's Mods screen, when a mod works on it (a sort button, tags): a
--              row with the game's word and the mod's name opens the game's
--              own in place of ZeD's, until it is closed.
-- In a game the labels a mod adds to the pause menu are buttons on ZeD's
-- pause window, and its buttons too while a controller is in use (with the
-- mouse they show beside the window already).
--
-- A mod's window over the desk takes the click (MI.over): the desk under it
-- does not answer as well.
--
-- Read when a menu that shows them is open, at most twice a second; nothing
-- runs otherwise. Anything that fails is left out, and logged once: ZeD's own
-- rows stay as they are whatever a mod does.
-- ============================================================================

require "OptionScreens/MainScreen"
require "ZeD/SafeMode"
require "ZeD/ZeD_StepAside"
require "ZeD/ZeD_GameCall"
require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuNotes"

ZeD = ZeD or {}
ZeD.MenuItems = ZeD.MenuItems or {}
local MI = ZeD.MenuItems
local MM = ZeD.MainMenu
if not MM then return end

local KEEP_MS = 500      -- how long one reading holds
local MOST = 8           -- the most rows in the desk's menu
local MOST_PAUSE = 4     -- and on the pause window
local COVER = 0.7        -- a panel this much of the screen both ways would hide the desk: left alone

local function set(list)
    local t = {}
    for _, k in ipairs(list) do t[k] = true end
    return t
end
-- the game's own menu items (label.internal), and its parts on the main screen (its fields)
local GAME_ITEMS = set { "APOCALYPSE", "TUTORIAL", "LATESTSAVE", "LOAD", "SOLO", "MULTIPLAYER", "COOP", "OPTIONS", "MODS",
                         "WORKSHOP", "CREDITS", "RETURN", "SCOREBOARD", "INVITE", "EXIT", "QUIT_TO_DESKTOP", "DEBUG",
                         "ADMINPANEL", "USERPANEL" }
local GAME_PARTS = { "bottomPanel", "scoreboard", "inviteFriends", "charCreationMain", "charCreationProfession", "sandOptions",
                     "onlineCoopScreen", "soloScreen", "creditsScreen", "loadScreen", "worldSelect", "mapSpawnSelect",
                     "modSelect", "bootstrapConnectPopup", "connectToServer", "serverConnectPopup", "multiplayer",
                     "workshopSubmit", "serverWorkshopItem", "serverSettingsScreen", "mainOptions", "threeD",
                     "demoMessagePanel", "resetLua", "reportBug", "modListDetail", "termsOfService", "versionBtn",
                     "seedLabel", "infoModList", "animPopup", "tutorialButton", "parent",
                     "pzoptMenuOption" }   -- (the last: ModSupport/PZ_Optimization.lua's)
local ZED_PARTS = { "root", "pause", "pauseOpts", "pauseSandbox", "igDrop" }

local function once(key, err)
    if ZeD.logOnce then ZeD.logOnce("MenuItems: " .. key, err) else print("[ZeD] MenuItems: " .. key .. ": " .. tostring(err)) end
end
local function ms() return MainScreen and MainScreen.instance end
local function words(s)
    if type(s) ~= "string" then return nil end
    s = s:gsub("<[^>]*>", " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    if s == "" then return nil end
    return s
end
local function shown(e)
    local ok, v = pcall(function() return e:isVisible() end)
    return ok and v == true
end

-- whose function this is: nil for the game's and ZeD's (ownerOf: and for a mod ZeD supports by name)
local modList
local function anyOwner(fn)
    if type(fn) ~= "function" then return nil end
    modList = modList or ZeD.StepAside.mods()
    return ZeD.StepAside.ownerOfFn(fn, modList)
end
local function ownerOf(fn)
    local m = anyOwner(fn)
    if m and ZeD.StepAside.SUPPORTED[m.id] then return nil end
    return m
end

-- whose panel: the mod whose file its class was written in (kept on the panel)
local PANEL_FNS = { "prerender", "render", "createChildren", "initialise", "onMouseDown", "new" }
local function panelOwner(e)
    local m = e._zedMenuOwner
    if m == nil then
        m = false
        for _, k in ipairs(PANEL_FNS) do
            local o = ownerOf(e[k])
            if o then m = o; break end
        end
        e._zedMenuOwner = m
    end
    return m or nil
end

local function isPart(m, e)
    for _, k in ipairs(GAME_PARTS) do if m[k] == e then return true end end
    for _, k in ipairs(ZED_PARTS) do if MM[k] == e then return true end end
    return (DebugScenarios and DebugScenarios.instance == e) or false
end
local function isLabel(e) return type(e.name) == "string" and e.title == nil and type(e.onMouseDown) == "function" and e.onMouseDown ~= ISLabel.onMouseDown end
local function isButton(e) return e.title ~= nil and type(e.onclick) == "function" and type(e.forceClick) == "function" end
local function fills(e)
    return (e.width or 0) >= getCore():getScreenWidth() * COVER and (e.height or 0) >= getCore():getScreenHeight() * COVER
end

-- ---------------------------------------------------------------------------
-- pressing
-- ---------------------------------------------------------------------------
MI.broken = MI.broken or {}   -- [the mod's thing] = true: its press failed, its row is gone for the session

--- Press the mod's own label or button as the game's pointer would.
function MI.press(e, kind)
    MM.ctx.open = nil
    if MM.pause and MM.pause.ctx then MM.pause.ctx.press = nil end
    MI._at = nil
    local ok, err
    if kind == "button" then
        ok, err = pcall(e.forceClick, e)
    elseif ZeD.GameCall.needed() and not anyOwner(e.onMouseDown) then
        -- (42.23: a mod's label that uses the game's own handler: run by the game, so its save calls are the game's)
        ok, err = pcall(ZeD.GameCall.call, e, e.onMouseDown, { 0, 0 })
    else
        ok, err = pcall(e.onMouseDown, e, 0, 0)
    end
    if not ok then
        MI.broken[e] = true
        once("press " .. tostring(words(e.name) or words(e.title)), err)
    end
    return ok
end

--- The buttons mods put on one of the game's hidden screens, for a ZeD screen that stands in for it:
--- { { text, fn }, ... }; a picture's words are its hover text. skip = the game's own, { [button] = true }.
function MI.buttonsOn(screen, skip)
    local out = {}
    for _, e in ipairs(screen and screen.childrenInOrder or {}) do
        if not skip[e] and isButton(e) and not MI.broken[e] and shown(e) and ownerOf(e.onclick) then
            local text = words(e.title) or words(e.tooltip)
            if text then out[#out + 1] = { text = ZeD.btnCase(text), fn = function() MI.press(e, "button") end } end
        end
    end
    return out
end

-- the panels brought in front of the desk ([panel] = true)
MI.front = MI.front or {}

--- A mod's panel (all of that mod's, when it has more than one): in front of the desk, or put away.
function MI.toggle(list)
    MM.ctx.open = nil
    MI._at = nil
    local m = ms()
    if not m then return end
    local up = false
    for _, e in ipairs(list) do if MI.front[e] and shown(e) then up = true end end
    for _, e in ipairs(list) do
        local ok, err = pcall(function()
            if up then e:setVisible(false); return end
            m:removeChild(e)
            m:addChild(e)   -- added last: above the desk
            e:setVisible(true)
            MI.front[e] = true
            -- (one folded to its button at the screen's edge, Mod Update and Alert System's, opens)
            if e.collapsed == true and type(e.onClickCollapse) == "function" then e:onClickCollapse() end
        end)
        if not ok then MI.broken[e] = true; once("panel", err) end
    end
end

-- ---------------------------------------------------------------------------
-- the game's own Mods screen
-- ---------------------------------------------------------------------------
-- (what only runs with the screen and shows nothing on it does not count; the list of mods itself,
-- ModSelector.Model, is ZeD's Mods screen's as well)
local MODS_SKIP = set { "showNagPanel", "onAccept", "acceptChanges", "reloadMods", "setExistingSavefile", "setServerSettingsMods" }
local function modsClasses()
    local S, I = ModSelector, ModInfoPanel
    local t = {}
    local function add(c) if type(c) == "table" then t[#t + 1] = c end end
    if type(S) == "table" then
        add(S); add(S.ModListPanel); add(S.ModListBox); add(S.ModLoadOrderPanel); add(S.ModOrderListBox); add(S.MapOrderUI); add(S.MapOrderListBox)
    end
    if type(I) == "table" then add(I); add(I.Desc); add(I.Param); add(I.InteractionParam); add(I.Thumbnail); add(I.Title) end
    add(ModListPresets)
    return t
end

--- The mods that work on the game's Mods screen, by name (looked for once).
function MI.modsMods()
    if MI._mods then return MI._mods end
    local out, seen = {}, {}
    for _, c in ipairs(modsClasses()) do
        for name, fn in pairs(c) do
            if type(fn) == "function" and not MODS_SKIP[name] then
                local m = ownerOf(fn)
                if m and not seen[m.id] then seen[m.id] = true; out[#out + 1] = words(m.name) or m.id end
            end
        end
    end
    table.sort(out)
    MI._mods = out
    return out
end

--- Open the game's own Mods screen over the desk (ZeD's desk steps aside as for any of the game's screens, and
--- comes back with the menu when it is closed).
function MI.openMods()
    local m, inst = ms(), ModSelector and ModSelector.instance
    if not (m and inst) or m.inGame or MM.respawn or (m.delay or 0) > 0 then return end
    if MM.leaveGuard and MM.leaveGuard(MI.openMods, "gameMods") then return end
    local ok, err = pcall(function()
        inst.model.isNewGame = false
        inst.model.loadGameFolder = nil
        inst.model.isServerSettingsMods = false
        MM.toVanilla()
        MI._gameMods = true
        inst.returnToUI = m
        local jd = JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad()
        inst:setVisible(true, jd)
        inst.model:reloadMods()
        ModSelector.showNagPanel()
    end)
    if not ok then
        -- back to the desk
        MI._gameMods = nil
        MI._mods = {}
        once("the game's Mods screen", err)
        pcall(function() inst:setVisible(false) end)
        pcall(function() m.bottomPanel:setVisible(true) end)
    end
end

-- (its parts show it again as each is shut, with the game's menu still away: the game's screen each time, not ZeD's)
if MM.redirectPass ~= MI.pass or not MI.pass then
    MI._pass0 = MM.redirectPass
end
function MI.pass(screen)
    if MI._gameMods then
        local m = ms()
        if not m or m.bottomPanel:isVisible() then MI._gameMods = nil
        elseif screen == m.modSelect then return true end
    end
    local p = MI._pass0
    return p ~= nil and p(screen) or false
end
MM.redirectPass = MI.pass

-- ---------------------------------------------------------------------------
-- reading
-- ---------------------------------------------------------------------------
-- one of the mod's things as a row, or nil. column: it sits in the game's menu column
local function rowOf(m, e, column)
    if type(e) ~= "table" or MI.broken[e] or not shown(e) or isPart(m, e) then return nil end
    if column and isLabel(e) then
        if e.internal and GAME_ITEMS[e.internal] then return nil end
        local t = words(e.name)
        return t and { text = ZeD.btnCase(t), kind = "label", fn = function() MI.press(e, "label") end } or nil
    end
    if isButton(e) then
        local o = ownerOf(e.onclick)
        if not o then return nil end
        local t = words(e.title) or words(e.tooltip)
        return { text = t and ZeD.btnCase(t) or o.name, kind = "button", fn = function() MI.press(e, "button") end }
    end
    return nil
end

local function read()
    local m = ms()
    local rows = {}
    if not (m and m.bottomPanel) then return rows end
    local have = {}
    local function add(r)
        if not r or not r.text or have[r.text] then return end
        have[r.text] = true
        rows[#rows + 1] = r
    end
    local function each(parent, column)
        local list = parent.childrenInOrder
        if type(list) ~= "table" then
            list = {}
            for _, e in pairs(parent:getChildren() or {}) do list[#list + 1] = e end
        end
        for _, e in ipairs(list) do
            local ok, r = pcall(rowOf, m, e, column)
            if ok then add(r) elseif type(e) == "table" then MI.broken[e] = true; once("read", r) end
        end
        return list
    end
    each(m.bottomPanel, true)
    local list = each(m, false)
    if m.inGame then return rows end
    -- the panels under the desk, a row a mod
    local by, order = {}, {}
    local under = true
    for _, e in ipairs(list) do
        if e == MM.root then under = false end
        if type(e) == "table" and not MI.broken[e] and (MI.front[e] or (under and shown(e))) and not isPart(m, e)
                and not isLabel(e) and not isButton(e) and (e.width or 0) > 20 and (e.height or 0) > 20 and not fills(e) then
            local ok, o = pcall(panelOwner, e)
            if ok and o then
                if not by[o.id] then by[o.id] = { o = o, list = {} }; order[#order + 1] = o.id end
                table.insert(by[o.id].list, e)
            end
        end
    end
    for _, id in ipairs(order) do
        local g = by[id]
        local up = false
        for _, e in ipairs(g.list) do if MI.front[e] and shown(e) then up = true end end
        add({ text = words(g.o.name) or id, kind = "panel", check = up or nil, fn = function() MI.toggle(g.list) end })
    end
    -- the game's Mods screen
    local names = MI.modsMods()
    if #names > 0 then
        local t = names[1]
        if names[2] then t = t .. ", " .. names[2] end
        if names[3] then t = t .. ", ..." end
        add({ text = ZeD.btnCase(getText("UI_mainscreen_mods")) .. ": " .. t, kind = "mods", fn = MI.openMods })
    end
    return rows
end

--- What mods add to the menu that is up (the main menu's, or the pause menu's): { text, kind, fn, check } each.
function MI.rows()
    if ZeD.Safe.on() or MM.respawn then return {} end
    local now = getTimestampMs()
    local m = ms()
    if MI._rows and MI._at and MI._for == m and now >= MI._at and now - MI._at < KEEP_MS then return MI._rows end
    local ok, r = pcall(read)
    if not ok then once("reading the menu", r); r = {} end
    MI._rows, MI._at, MI._for = r, now, m
    return r
end

-- the desk: the rows at the foot of the Settings menu
if MM.menuItems ~= MI.menuItems or not MI.menuItems then MI._base = MM.menuItems end
function MI.menuItems(key)
    local t = MI._base(key)
    local m = ms()
    if key ~= "settings" or type(t) ~= "table" or not m or m.inGame then return t end
    local rows = MI.rows()
    if #rows == 0 then return t end
    t[#t + 1] = "-"
    for i, r in ipairs(rows) do
        if i > MOST then break end
        t[#t + 1] = r
    end
    return t
end
MM.menuItems = MI.menuItems

--- The pause window's extra buttons ({ id, text, fn } each): list is the window's own, whose words are not said twice.
function MM.modPauseItems(list)
    local m = ms()
    if not (m and m.inGame) then return {} end
    local said = {}
    for _, r in ipairs(list or {}) do if type(r[2]) == "string" then said[r[2]:lower()] = true end end
    local out = {}
    local pad = MM.gamepad()
    for i, r in ipairs(MI.rows()) do
        if #out < MOST_PAUSE and (r.kind == "label" or (r.kind == "button" and pad)) and not said[r.text:lower()] then
            out[#out + 1] = { "mod:" .. i, r.text, r.fn }
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- a mod's window in front of the desk
-- ---------------------------------------------------------------------------
--- Is the pointer over a mod's window in front of the desk (the main menu only)? The desk's own pointer asks
--- before it answers a press (ZeD_MainMenu.lua). A window the size of the screen never counts.
function MI.over()
    local m = ms()
    if not m or m.inGame or MM.respawn or not MM.root then return false end
    local mx, my = getMouseX(), getMouseY()
    -- on the main screen, added after the desk
    local list = m.childrenInOrder
    if type(list) == "table" then
        for i = #list, 1, -1 do
            local e = list[i]
            if e == MM.root then break end
            if type(e) == "table" and shown(e) and not isPart(m, e) and not fills(e) and panelOwner(e) and e:isMouseOver() then return true end
        end
    end
    -- windows of their own, above the main screen
    local uis = UIManager.getUI()
    for i = uis:size() - 1, 0, -1 do
        local ui = uis:get(i)
        if ui == m.javaObject then break end
        if ui:isVisible() and ui:isPointOver(mx, my) then
            local e = ui:getTable()
            if type(e) == "table" and not fills(e) and panelOwner(e) then return true end
        end
    end
    return false
end
function MM.modOver()
    if MI._overOff then return false end
    local ok, r = pcall(MI.over)
    if not ok then MI._overOff = true; once("windows over the desk", r); return false end
    return r == true
end
