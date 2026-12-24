-- ZeDUI/tools/qa/mainmenu_vanilla_sim.lua  (Nov 7 2026, Build): VANILLA_WINDOWS_20261107.md section A and D1 with no game running.
-- The game's own screens are loaded from its install (ServerWorkshopItemScreen, BootstrapConnectPopup, ServerConnectPopup, WorldSelect,
-- ISTermsOfServiceUI, MultiplayerUI), on Lua 5.1 stubs of the game's UI classes, and driven the way the game drives them (its events, its calls).
-- ZeD's side is the real files: Tokens, Tr, Atoms, Molecules, ZeD_MainMenu (the views, MM.redirect / MM.mirror, the menus), Saves,
-- Join, Options, PadGlyphs and the four new files (JoinMore, World, Terms, OptionsSub). Each flow checks which view the desk shows,
-- what the ZeD window draws (inside the window, the band's buttons and their grayed states), the controller's stops, and that every
-- answer reached the game's own function. Safe mode is checked on each: the game's screen shows and ZeD stays out.
-- It proves the routing and the sums. What it cannot prove is what the engine does: real fonts, the Steam overlay, the download
-- itself, the controller's hardware.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mainmenu_vanilla_sim.lua
-- It prints FAIL lines and a last line "mainmenu_vanilla_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mainmenu_vanilla_sim%.lua$", "")
local GAME = "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/lua/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

do
    local f = io.open(GAME .. "client/OptionScreens/ServerWorkshopItemScreen.lua", "rb")
    if not f then print("mainmenu_vanilla_sim: the game's install is not at " .. GAME .. "; skipped"); os.exit(0) end
    f:close()
end

-- ============================================================================
-- THE GAME'S GLOBALS
-- ============================================================================
local nowMs = 1000000
function getTimestampMs() return nowMs end
function getTimestamp() return math.floor(nowMs / 1000) end
STEAM = true
function getSteamModeActive() return STEAM end
function isClient() return false end
function isServer() return false end
function isMouseButtonDown() return false end
function getMouseX() return 0 end
function getMouseY() return 0 end
function getDebug() return false end
function isDemo() return false end
function isIngameState() return false end
function isSteamOverlayEnabled() return true end
CALLS = {}
local function rec(name, ...) CALLS[#CALLS + 1] = { name = name, a = { ... } } end
local function called(name)
    for i = #CALLS, 1, -1 do if CALLS[i].name == name then return CALLS[i] end end
    return nil
end
function connectToServerStateCallback(s) rec("connectToServerStateCallback", s) end
function forceDisconnect() rec("forceDisconnect") end
function triggerEvent(name, ...) rec("triggerEvent", name, ...) end
function steamRequestServerDetails(h, p) rec("steamRequestServerDetails", h, p); return true end
function getHostByName(h) return h end
function isValidSteamID() return false end
function activateSteamOverlayToWebPage(u) rec("overlay", u) end
function openUrl(u) rec("openUrl", u) end
function backToSinglePlayer() rec("backToSinglePlayer") end
function round(n, d) local m = 10 ^ (d or 0); return math.floor(n * m + 0.5) / m end
function getTexture(path) return { path = path, getWidth = function() return 64 end, getHeight = function() return 64 end, isReady = function() return true end } end
function getSoundManager() return { playUISound = function() end, StopMusic = function() rec("StopMusic") end } end
function updateJoypadFocus() end
function setJoypadFocus() end
function getServerList() return SERVERS or {} end
function instanceof(o, name) return type(o) == "table" and o._instanceof == name end
local CORE = { tos = 0, screenW = 1280, screenH = 800 }
function getCore()
    return {
        getScreenWidth = function() return CORE.screenW end, getScreenHeight = function() return CORE.screenH end,
        getOptionFontSizeReal = function() return 1 end, getOptionControllerButtonStyleString = function() return "XBOX" end,
        getTermsOfServiceVersion = function() return CORE.tos end,
        setTermsOfServiceVersion = function(_, v) CORE.tos = v; rec("setTermsOfServiceVersion", v) end,
        saveOptions = function() rec("saveOptions") end, quitToDesktop = function() rec("quitToDesktop") end,
    }
end
UIManager = { setShowPausedMessage = function() end, getSpeedControls = function() return nil end, isModalVisible = function() return false end,
              getMillisSinceLastRender = function() return 16 end }
GameWindow = { doRenderEvent = function() end }
Keyboard = { KEY_ESCAPE = 1, KEY_RETURN = 28, KEY_UP = 200, KEY_DOWN = 208, KEY_DELETE = 211, KEY_SPACE = 57 }
Joypad = { AButton = 0, BButton = 1, XButton = 2, YButton = 3, LBumper = 4, RBumper = 5 }
PAD = nil
JoypadState = { players = {}, getMainMenuJoypad = function() return PAD end }
Translator = { getLanguage = function() return { name = function() return "EN" end } end, getAvailableLanguage = function() return nil end }
UIFont = setmetatable({}, { __index = function(_, k) return k end })
LuaEventManager = { AddEvent = function() end }
local EVENTS = setmetatable({}, { __index = function(t, k)
    local e = { list = {} }
    e.Add = function(fn) e.list[#e.list + 1] = fn end
    e.Remove = function(fn) for i = #e.list, 1, -1 do if e.list[i] == fn then table.remove(e.list, i) end end end
    rawset(t, k, e)
    return e
end })
Events = EVENTS
local function fire(name, ...) for _, fn in ipairs(Events[name].list) do fn(...) end end

-- the game's words: ZeD's file, then the game's own (as they will draw)
local TEXT = {}
local function readJson(path, into, keep)
    local f = io.open(path, "rb")
    if not f then return end
    local s = f:read("*a")
    f:close()
    for k, v in s:gmatch('"([%w_]+)": "(.-)",?%s*\r?\n') do if not (keep and into[k]) then into[k] = v end end
end
readJson(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", TEXT)
for _, n in ipairs({ "UI.json", "IG_UI.json", "ContextMenu.json", "GameSound.json" }) do readJson(GAME .. "shared/Translate/EN/" .. n, TEXT, true) end
function getText(k, ...)
    local s = TEXT[k] or k
    local a = { ... }
    for i = 1, 4 do if a[i] ~= nil then s = string.gsub(s, "%%" .. i, (string.gsub(tostring(a[i]), "%%", "%%%%"))) end end
    return s
end
function getTextOrNull(k, ...) if TEXT[k] then return getText(k, ...) end; return nil end
function getTextManager()
    return { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s or "") * 7 end,
             getFontFromEnum = function() return { getLineHeight = function() return 14 end } end, CentreStringYOffset = function() return 0 end }
end

-- a Java list
string.trim = string.trim or function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
-- a Java list
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

-- ============================================================================
-- THE GAME'S UI CLASSES (enough for its screens to build and run)
-- ============================================================================
DRAWN = {}
local function newClass(name, parent)
    local c = {}
    c.__index = c
    c.Type = name
    if parent then setmetatable(c, parent) end
    return c
end
ISBaseObject = newClass("ISBaseObject")
function ISBaseObject:derive(name) local c = newClass(name, self); return c end
function ISBaseObject:new() local o = {}; setmetatable(o, self); self.__index = self; return o end
ISUIElement = ISBaseObject:derive("ISUIElement")
function ISUIElement:new(x, y, w, h)
    local o = { x = x or 0, y = y or 0, width = w or 0, height = h or 0, visible = true, children = {}, joypadButtonsY = {}, joypadButtons = {},
                joypadIndexY = 0, joypadIndex = 0, backgroundColor = { r = 0, g = 0, b = 0, a = 0 }, borderColor = { r = 1, g = 1, b = 1, a = 1 },
                backgroundColorMouseOver = { r = 0, g = 0, b = 0, a = 0 }, anchorLeft = true, anchorTop = true, enable = true }
    setmetatable(o, self)
    self.__index = self
    return o
end
local E = ISUIElement
function E:initialise() end
function E:instantiate()
    if self._inst then return end
    self._inst = true
    self.javaObject = { setMaxLines = function() end, setMaxTextLength = function() end, setCentreVertically = function() end, setRenderClippedChildren = function() end }
    if self.createChildren then self:createChildren() end
end
function E:addChild(c) c.parent = self; self.children[#self.children + 1] = c; if not c._inst then c:instantiate() end; return c end
function E:removeChild(c) for i = #self.children, 1, -1 do if self.children[i] == c then table.remove(self.children, i) end end end
function E:getChildren() return self.children end
function E:clearChildren() self.children = {} end
UIMANAGER = {}
function E:addToUIManager() self:instantiate(); UIMANAGER[self] = true end
function E:removeFromUIManager() UIMANAGER[self] = nil end
function E:setVisible(v) self.visible = v and true or false end
function E:isVisible() return self.visible end
function E:getIsVisible() return self.visible end
function E:isReallyVisible() return self.visible end
function E:getX() return self.x end
function E:getY() return self.y end
function E:setX(v) self.x = v end
function E:setY(v) self.y = v end
function E:getWidth() return self.width end
function E:getHeight() return self.height end
function E:setWidth(v) self.width = v end
function E:setHeight(v) self.height = v end
function E:getRight() return self.x + self.width end
function E:getBottom() return self.y + self.height end
function E:getAbsoluteX() return self.x + (self.parent and self.parent:getAbsoluteX() or 0) end
function E:getAbsoluteY() return self.y + (self.parent and self.parent:getAbsoluteY() or 0) end
function E:getMouseX() return 0 end
function E:getMouseY() return 0 end
function E:isMouseOver() return false end
for _, n in ipairs({ "setAnchorLeft", "setAnchorRight", "setAnchorTop", "setAnchorBottom", "setAnchorsTBLR", "setAlwaysOnTop", "bringToTop",
                     "insertNewLineOfButtons", "setISButtonForA", "setISButtonForB", "clearJoypadButton", "setTooltip", "setValid", "setOnlyText",
                     "setMaxTextLength", "setJoypadFocused", "restoreJoypadFocus", "clearJoypadFocus", "setScrollChildren", "addScrollBars",
                     "setScrollHeight", "setMargins", "paginate", "setFont", "setOnMouseDownFunction", "setOnMouseDoubleClick",
                     "drawRectBorder", "drawTexture", "drawTextureScaled", "drawTextureScaledAspect", "drawTextCentre", "drawProgressBar",
                     "setStencilRect", "clearStencilRect", "enableCancelColor", "enableAcceptColor", "setColor", "setCentreVertically",
                     "autoGenerateJoypadButtonsLists", "setWantMouseEvents", "doLayout", "unfocus" }) do
    E[n] = E[n] or function() end
end
function E:prerender() end
function E:createChildren() end
function E:render() end
function E:update() end
function E:onGainJoypadFocus(jd) self.joyfocus = jd end
function E:onLoseJoypadFocus() self.joyfocus = nil end
function E:noBackground() return self end
function E:setEnable(v) self.enable = v and true or false end
function E:isEnabled() return self.enable end
function E:setTitle(t) self.title = t end
function E:getTitle() return self.title end
function E:setName(n) self.name = n end
function E:getName() return self.name end
function E:drawRect(x, y, w, h, a, r, g, b) DRAWN[#DRAWN + 1] = { p = self, kind = "rect", x = x, y = y, w = w, h = h, a = a } end
function E:drawText(text, x, y) DRAWN[#DRAWN + 1] = { p = self, kind = "text", text = tostring(text), x = x, y = y } end
function E:derive(name) local c = newClass(name, self); return c end
ISPanel = E:derive("ISPanel")
ISPanelJoypad = ISPanel:derive("ISPanelJoypad")
function ISPanelJoypad:onJoypadDown() end
ISLabel = ISPanel:derive("ISLabel")
function ISLabel:new(x, y, h, name, r, g, b, a, font, left)
    local o = ISPanel.new(self, x, y, #tostring(name or "") * 7, h)
    o.name = name
    o.font = font
    return o
end
ISButton = ISPanel:derive("ISButton")
function ISButton:new(x, y, w, h, title, target, onclick)
    local o = ISPanel.new(self, x, y, w, h)
    o.title, o.target, o.onclick = title, target, onclick
    return o
end
function ISButton:setWidthToTitle() end
function ISButton:forceClick() if self.onclick then self.onclick(self.target, self) end end
ISTextEntryBox = ISPanel:derive("ISTextEntryBox")
function ISTextEntryBox:new(text, x, y, w, h) local o = ISPanel.new(self, x, y, w, h); o.text = text or ""; return o end
function ISTextEntryBox:setText(s) self.text = s end
-- (a masked box gives its mask from getText, as the game's UITextBox2 does: the real words only from getInternalText)
function ISTextEntryBox:getText() if self.masked then return string.rep("*", #(self.text or "")) end; return self.text end
function ISTextEntryBox:getInternalText() return self.text end
function ISTextEntryBox:setMasked(m) self.masked = m end
function ISTextEntryBox:focus() self.hasFocus = true end
function ISTextEntryBox:unfocus() self.hasFocus = false end
function ISTextEntryBox:isFocused() return self.hasFocus == true end
ISTickBox = ISPanel:derive("ISTickBox")
function ISTickBox:new(x, y, w, h, name) local o = ISPanel.new(self, x, y, w, h); o.options = {}; o.selected = {}; return o end
function ISTickBox:addOption(name, data) self.options[#self.options + 1] = name; return #self.options end
ISScrollingListBox = ISPanel:derive("ISScrollingListBox")
function ISScrollingListBox:new(x, y, w, h) local o = ISPanel.new(self, x, y, w, h); o.items = {}; o.selected = 1; return o end
function ISScrollingListBox:clear() self.items = {}; self.selected = 1 end
function ISScrollingListBox:addItem(text, item) self.items[#self.items + 1] = { text = text, item = item, index = #self.items + 1, height = 20 }; return self.items[#self.items] end
function ISScrollingListBox:sort() table.sort(self.items, function(a, b) return tostring(a.text) < tostring(b.text) end) end
ISSliderPanel = ISPanel:derive("ISSliderPanel")
function ISSliderPanel:new(x, y, w, h) local o = ISPanel.new(self, x, y, w, h); o.cv = 0; return o end
function ISSliderPanel:setValues() end
function ISSliderPanel:setCurrentValue(v) self.cv = v end
function ISSliderPanel:getCurrentValue() return self.cv end
ISRichTextPanel = ISPanel:derive("ISRichTextPanel")
function ISRichTextPanel:new(x, y, w, h) local o = ISPanel.new(self, x, y, w, h); o.text = ""; return o end
ISComboBox = ISPanel:derive("ISComboBox")
function ISComboBox:new(x, y, w, h, target, onChange) local o = ISPanel.new(self, x, y, w, h); o.options = {}; o.selected = 0; o.target = target; o.onChange = onChange; return o end
function ISComboBox:clear() self.options = {}; self.selected = 0 end
function ISComboBox:addOptionWithData(t, d) self.options[#self.options + 1] = { text = t, data = d }; if self.selected == 0 then self.selected = 1 end end
function ISComboBox:addOption(t) self:addOptionWithData(t, nil) end
function ISComboBox:getOptionText(i) local o = self.options[i]; return o and o.text end
function ISComboBox:getOptionData(i) local o = self.options[i]; return o and o.data end

-- the classes ZeD's files name from the game, as plain stand-ins
ModSelector = { instance = nil }
NewGameScreen = { clickPlay = function() rec("NewGameScreen.clickPlay") end }
MainOptions = { loadKeys = function() end }
function MainOptions.onGameSounds(self) rec("vanilla onGameSounds") end
MainScreen = { onMenuItemMouseDownMainMenu = function() end, resetLuaIfNeeded = function() end }
ISTermsOfServiceUI = nil   -- (the game's file defines it)
ConnectToServer = {}
CoopOptionsScreen = { instance = nil }
MapSpawnSelect = { instance = nil }
LoadGameScreen = { instance = nil }
WorldGenParams = { INSTANCE = setmetatable({}, { __index = function(_, k) return function(_, ...) rec("WorldGenParams." .. k, ...) end end }) }
WorldGenUtils = { INSTANCE = { generateSeed = function() return "seed1993" end } }
IgnoredMap = nil
MAPINFO = {}
function getMapInfo(dir) return MAPINFO[dir] end
GROUPS = {}
MapGroups = { new = function()
    return { createGroups = function() end, getNumberOfGroups = function() return #GROUPS end,
             getMapDirectoriesInGroup = function(_, i) return jlist(GROUPS[i + 1] or {}) end,
             setWorld = function(_, i) rec("MapGroups.setWorld", i) end }
end }
function getWorld() return { getGameMode = function() return "Sandbox" end } end
GameMode = GameMode or { MULTIPLAYER = "Multiplayer", SANDBOX = "Sandbox", SURVIVAL = "Survival", APOCALYPSE = "Apocalypse", BUILDER = "Builder", TUTORIAL = "Tutorial", CHALLENGE = "Challenge", LAST_STAND = "LastStand" }   -- (42.22 vanilla compares getGameMode() to GameMode enum values)

-- ============================================================================
-- THE FILES
-- ============================================================================
local LOADED = {}
local STUBBED = { ["ZeD/Organisms"] = true, ["ZeD/MenuNote"] = true, ["ZeD/ZeD_MouseTick"] = true, ["ZeD/SafeMode"] = true }
local GAME_FILES = { ["OptionScreens/ServerWorkshopItemScreen"] = true, ["OptionScreens/BootstrapConnectPopup"] = true,
                     ["OptionScreens/ServerConnectPopup"] = true, ["OptionScreens/WorldSelect"] = true, ["ISUI/ISTermsOfServiceUI"] = true }
function require(name)
    if LOADED[name] then return end
    LOADED[name] = true
    if GAME_FILES[name] then
        ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
        local fn = assert(loadfile(GAME .. "client/" .. name .. ".lua"))
        fn()
        return
    end
    if STUBBED[name] or not string.find(name, "^ZeD/") then return end
    local short = string.sub(name, 5)
    local path = ROOT .. "42/media/lua/client/ZeD/" .. short .. ".lua"
    local f = io.open(path, "rb")
    if f then f:close() else path = ROOT .. "42/media/lua/shared/ZeD/" .. short .. ".lua" end
    ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
    local fn, err = loadfile(path)
    if not fn then error(err) end
    fn()
end

ZeD = {}
ZeD.logOnce = function(k, e) print("FAIL logged: " .. tostring(k) .. ": " .. tostring(e)); failed = failed + 1 end
local function fontPx(font)
    local T = ZeD.T
    if font == T.fontF1 then return 11 end
    if font == T.fontF2 then return 13 end
    if font == T.fontF3 then return 11 end
    if font == T.fontF4 then return 15 end
    return 11
end
ZeD.TM = {
    MeasureStringX = function(_, font, s) return math.ceil(#tostring(s) * fontPx(font) * ZeD.T.root * 0.60) end,
    MeasureStringY = function(_, font, s) return math.ceil(fontPx(font) * ZeD.T.root * 1.3) end,
    getFontHeight = function(_, font) return math.ceil(fontPx(font) * ZeD.T.root * 1.3) end,
}
ZeD.Scale = { root = function() return ZEDQA_ROOT or 1 end }
ZeD.Help = { set = function(_, s) ZeD.Help.last = s end }
SAFE = false
ZeD.Safe = { on = function() return SAFE end, register = function() end }
ZeD.Surface = { fill = function(p, x, y, w, h) p:drawRect(x, y, w, h, 1, 0, 0, 0) end }
ZeD.Focus = { mark = function() ZEDQA_MARKS = (ZEDQA_MARKS or 0) + 1; return true end }
ZeD.MouseTick = { down = function() return false end }
ZeD.Font = { sdf = { head = { face = 64 } } }
ZeD.Text = {
    draw = function(p, face, s, x, y) p:drawText(s, x, y) end,
    width = function(face, s, z) return #tostring(s) * 32 * z end,
    height = function(face, z) return 64 * z end,
    fitEntry = function() end, entryFont = function() return "Small" end,
    measureEpoch = function() return 1 end, wordsEpoch = function() return 1 end,   -- (as shared/ZeD/Scale.lua)
}
ZeD.btnCase = function(s) return s end

-- ZeD's window frame (Organisms.lua) as a stand-in: the frame draws nothing here
ZeD_Window = ISPanel:derive("ZeD_Window")
function ZeD_Window:new(x, y, w, h, title) local o = ISPanel.new(self, x, y, w, h); o.title = title; return o end
function ZeD_Window:createChildren() end
function ZeD_Window:prerender() end
function ZeD_Window:render() end
function ZeD_Window:update() end
function ZeD_Window:footerHeight() return ZeD.T.px(22) end

require "ZeD/Tokens"
do
    local char = string.char
    string.char = function(...)
        local a = { ... }
        for i, v in ipairs(a) do if v > 255 then a[i] = 63 end end
        return char(unpack(a))
    end
end
require "ZeD/Tr"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
ZeD.btnCase = ZeD.btnCase or function(s) return s end
ZeD.applyTheme("dark", "orange", "small")
ZeD.Atoms.drawPxIcon = function(p, id, x, y, box) p:drawRect(x, y, box, box, 1, 1, 1, 1) end

-- the game's files ZeD's views stand in for (loaded before ZeD's, as the game does)
require "OptionScreens/ServerWorkshopItemScreen"
require "OptionScreens/BootstrapConnectPopup"
require "OptionScreens/ServerConnectPopup"
require "OptionScreens/WorldSelect"
require "ISUI/ISTermsOfServiceUI"
check("the game's files load", ServerWorkshopItemScreen and BootstrapConnectPopup and ServerConnectPopup and WorldSelect and ISTermsOfServiceUI)
local vanillaTermsHandler = ISTermsOfServiceUI.OnGameStateEnter

require "ZeD/ZeD_MainMenu"
require "ZeD/ZeD_MainMenuSaves"
require "ZeD/ZeD_MainMenuJoin"
require "ZeD/ZeD_MainMenuOptions"
-- the four files this pass added (before them none of this was ZeD's: each missing one is a failure, and the run stops)
for _, n in ipairs({ "ZeD/ZeD_MainMenuJoinMore", "ZeD/ZeD_MainMenuWorld", "ZeD/ZeD_MainMenuTerms", "ZeD/ZeD_MainMenuOptionsSub" }) do
    local ok, err = pcall(require, n)
    check("loads " .. n, ok, err)
end
if failed > 0 then print("mainmenu_vanilla_sim: " .. checks .. " checks, " .. failed .. " failed"); os.exit(1) end
local MM = ZeD.MainMenu
check("ZeD's files load", MM and MM.views and ZeD_MMOptions)
-- the monitor: Deck size unless a pass says otherwise
local LAY = { sw = 1280, sh = 800, tx = 160, ty = 40, tw = 960, th = 720, ox = 0, oy = 0, s = 2 }
MM.layout = function() return LAY end

-- ============================================================================
-- THE MAIN SCREEN, AS THE GAME BUILDS IT
-- ============================================================================
local function stubScreen(name)
    local s = ISPanel:new(0, 0, 1280, 800)
    s.Type = name
    s.setVisible = function(self, v, jd) self.visible = v and true or false; rec(name .. ".setVisible", v) end
    return s
end
local m = {}
MainScreen.instance = m
m.inGame, m.delay = false, 0
m.bottomPanel = ISPanel:new(0, 0, 100, 100)
m.onClickTermsOfService = function() rec("vanilla onClickTermsOfService") end
m.onTermsOfServiceOK = function() rec("onTermsOfServiceOK") end
-- the connecting screen (ConnectToServer, a stand-in): shown while it follows a connection
local cts = stubScreen("ConnectToServer")
cts.connect = function(self, prev, serverName, user, pwd, ip, localIP, port, srvPwd, relay, doHash, auth)
    rec("ConnectToServer.connect", user, pwd, ip, port, srvPwd, relay)
    prev:setVisible(false)
    self:setVisible(true)
end
cts.connectLabel = { name = "" }
cts.backBtn = ISButton:new(0, 0, 10, 10, "ABORT")
ConnectToServer.instance = cts
m.connectToServer = cts
local coop = stubScreen("CoopOptionsScreen")
CoopOptionsScreen.instance = coop
m.onlineCoopScreen = coop
m.soloScreen = stubScreen("NewGameScreen")
m.sandOptions = stubScreen("SandboxOptionsScreen")
MapSpawnSelect.instance = stubScreen("MapSpawnSelect")
MapSpawnSelect.instance.hasChoices = function() return true end
MapSpawnSelect.instance.fillList = function() rec("MapSpawnSelect.fillList") end
m.mapSpawnSelect = MapSpawnSelect.instance
local function build(cls)
    local s = cls:new(0, 0, 1280, 800)
    s:initialise()
    s:setVisible(false)
    if s.create then s:create() end
    return s
end
m.serverWorkshopItem = build(ServerWorkshopItemScreen)
m.bootstrapConnectPopup = build(BootstrapConnectPopup)
m.serverConnectPopup = build(ServerConnectPopup)
m.worldSelect = build(WorldSelect)

-- the desk (MM.attach's main-menu half, without the desk's own drawing): each view's window, then vanilla's
-- screens redirected or mirrored exactly as MM.attach does it
local W = {}
local function attach()
    MM.root = { isVisible = function() return true end, win = { confirm = false } }   -- (win: the main window, no Y of its own)
    for _, v in ipairs(MM.views) do
        local w = v.make()
        w:initialise()
        w:instantiate()
        MM.root[v.field] = w
        W[v.view] = w
    end
    MM.view = "main"
    for _, v in ipairs(MM.views) do
        if v.screen then if v.mirror then MM.mirror(m[v.screen], v.view, v.mirror) else MM.redirect(m[v.screen], v.view) end end
    end
    MM.redirect(m.soloScreen, "newgame")
end
attach()
do   -- (MM.attach must hand each view's mirror field to MM.mirror: the Workshop items' keep rides on it)
    local f = io.open(ROOT .. "42/media/lua/client/ZeD/ZeD_MainMenu.lua", "rb")
    local src = f:read("*a")
    f:close()
    check("MM.attach passes the view's mirror field on", src:find("MM.mirror(m[v.screen], v.view, v.mirror)", 1, true) ~= nil)
end
check("A1 the Workshop items view is registered on the game's screen", W.wsitems ~= nil and m.serverWorkshopItem._zedRedirect == true)
check("A2 the invite view is registered", W.bootstrap ~= nil and m.bootstrapConnectPopup._zedRedirect == true)
check("A2 the connect-to view is registered", W.srvform ~= nil and m.serverConnectPopup._zedRedirect == true)
check("A3 the world select view is registered", W.world ~= nil and m.worldSelect._zedRedirect == true)
check("A4 the terms view is registered", W.terms ~= nil)

-- ============================================================================
-- DRAWING A WINDOW: everything it drew inside it, the band, the controller's stops
-- ============================================================================
local function draw(w, label)
    DRAWN = {}
    w:prerender()
    w:render()
    local out = 0
    for _, d in ipairs(DRAWN) do
        if d.p == w and d.kind == "text" then
            if d.x < 0 or d.y < 0 or d.x >= w.width or d.y >= w.height then out = out + 1; if out == 1 then print("  (" .. label .. ": '" .. d.text .. "' at " .. d.x .. "," .. d.y .. " in " .. w.width .. "x" .. w.height .. ")") end end
        end
    end
    check(label .. ": every word inside the window", out == 0, out)
    -- every stop unique, every band button whole
    local seen, dup = {}, nil
    for _, s in ipairs(w._specs or {}) do if seen[s.id] then dup = s.id end; seen[s.id] = true end
    check(label .. ": the controller's stops are unique", dup == nil, dup)
    return DRAWN
end
local function texts(list)
    local t = {}
    for _, d in ipairs(list or DRAWN) do if d.kind == "text" then t[#t + 1] = d.text end end
    return table.concat(t, "\n")
end
local function band(w, id)
    for _, s in ipairs(w._specs or {}) do if s.band and s.id == id then return s end end
    return nil
end
local function stop(w, id)
    for _, s in ipairs(w._specs or {}) do if s.id == id then return s end end
    return nil
end
local function pressBand(w, id)
    local b = band(w, id)
    if not b then return false end
    if b.disabled then return false end
    b.fn()
    return true
end

-- ============================================================================
-- A1: THE SERVER'S WORKSHOP ITEMS
-- ============================================================================
local ws = m.serverWorkshopItem
local function details(id, title, size, state)
    return { getIDString = function() return id end, getTitle = function() return title end, getFileSize = function() return size end,
             getState = function() return state end }
end
local function wsRun(fromCoop)
    CALLS = {}
    MM.view = "main"
    ws:setVisible(false)
    if fromCoop then coop:setVisible(true); cts:setVisible(false) else cts:setVisible(true) end
    if not fromCoop then check("A1 joining shows Connecting", MM.view == "connect", MM.view) end
    fire("OnServerWorkshopItems", "Required", jlist({ "2503622437", "2804531012" }))
    check("A1 the game's Required lands on the Workshop items view", MM.view == "wsitems", MM.view)
    check("A1 the game's screen stays shown, off the screen", ws:isVisible() and ws:getX() <= -10000, ws:getX())
    W.wsitems:onShow()
end
wsRun(false)
local wi = W.wsitems
draw(wi, "A1 waiting for details")
check("A1 each mod by its Workshop ID until Steam has its details", texts():find("2503622437", 1, true) ~= nil)
check("A1 Install grayed until the details come", band(wi, "install") and band(wi, "install").disabled == true)
check("A1 Disconnect in the band", band(wi, "disconnect") ~= nil and band(wi, "disconnect").text == ZeD.btnCase(getText("UI_btn_disconnect")))
fire("OnServerWorkshopItems", "Details", jlist({ details("2503622437", "Skill Recovery Journal", 3 * 1024 * 1024, "NotSubscribed"),
                                                 details("2804531012", "Draw On The Map", 1024 * 1024, "Downloading") }))
fire("OnServerWorkshopItems", "Progress", "2804531012", 512 * 1024, 1024 * 1024)
local rows = MM.wsItemRows(ws)
check("A1 the rows read the game's list", #rows == 2 and rows[1].title == "Skill Recovery Journal" and rows[2].frac == 0.5, rows[2] and rows[2].frac)
draw(wi, "A1 details in")
local tx = texts()
check("A1 the mods' names and states drawn", tx:find("Skill Recovery Journal", 1, true) and tx:find(getText("UI_WorkshopServerItemState_NotSubscribed"), 1, true))
check("A1 a download's progress drawn", tx:find(ZeD.tr("UI_ZeD_WsItems_Progress", 0.5, 1), 1, true) ~= nil)
check("A1 Install live once the details came", band(wi, "install") and not band(wi, "install").disabled)
-- the controller: it lands on Install (vanilla's A); up walks the mods, down comes back to the band; A on a mod does nothing
check("A1 pad: lands on Install once it is live", wi.focusId == "install", wi.focusId)
wi:joyDir("up")
check("A1 pad: up reaches a mod", wi.focusId == "ws:2503622437" or wi.focusId == "ws:2804531012", wi.focusId)
local before = #CALLS
wi:joyA()
check("A1 pad: A on a mod does nothing", #CALLS == before)
for _ = 1, 4 do wi:joyDir("down") end
check("A1 pad: down reaches the band", wi.focusId == "install" or wi.focusId == "disconnect", wi.focusId)
check("A1 footer prompts name Install and Disconnect", (function()
    MM.forceGamepad = true
    local p = wi:getFooterPrompts()
    MM.forceGamepad = false
    return p and #p == 2
end)())
pressBand(wi, "install")
check("A1 Install runs the game's own (its callback)", called("connectToServerStateCallback") and called("connectToServerStateCallback").a[1] == "install")
check("A1 Install grays once pressed", ws.installButton.enable == false)
-- success: the connection goes on, and the Connecting view follows it again
fire("OnServerWorkshopItems", "Success")
check("A1 success: the Connecting view again (the game showed nothing)", MM.view == "connect" and cts:isVisible(), MM.view)
check("A1 success: the game's screen back where it was", ws:getX() > -10000)
-- Disconnect: the game's own, back to the screen it came from
wsRun(false)
wi:disconnect()
check("A1 Disconnect runs the game's own", called("connectToServerStateCallback") and called("connectToServerStateCallback").a[1] == "disconnect")
check("A1 Disconnect lands on the screen it came from", MM.view == "connect", MM.view)
-- from Host a Game: success keeps the view, contacting the server
wsRun(true)
fire("OnServerWorkshopItems", "Success")
check("A1 from Host, success keeps the view", MM.view == "wsitems" and wi.done == true, MM.view)
draw(wi, "A1 contacting")
check("A1 contacting: the status words, Install gone", texts():find(getText("UI_servers_Connecting"), 1, true) ~= nil and band(wi, "install") == nil)
-- an error from Steam: its words with a red square, Install grayed
wsRun(false)
fire("OnServerWorkshopItems", "Details", jlist({ details("2503622437", "Skill Recovery Journal", 1024, "NotSubscribed") }))
fire("OnServerWorkshopItems", "Error", "2503622437", "DownloadItemFalse")
local note, isErr = MM.wsItemsNote(ws)
check("A1 an error shows the game's words", isErr and note == getText("UI_ServerWorkshopItemError_DownloadItemFalse"), note)
draw(wi, "A1 error")
check("A1 an error grays Install", band(wi, "install").disabled == true)
-- at 4K
LAY = { sw = 3840, sh = 2160, tx = 480, ty = 120, tw = 2880, th = 2160, ox = 0, oy = 0, s = 6 }
ZEDQA_ROOT = 1.75
ZeD.applyTheme("dark", "orange", "small")
draw(wi, "A1 4K")
ZEDQA_ROOT = 1
ZeD.applyTheme("dark", "orange", "small")
LAY = { sw = 1280, sh = 800, tx = 160, ty = 40, tw = 960, th = 720, ox = 0, oy = 0, s = 2 }
wi:disconnect()

-- ============================================================================
-- A2: THE INVITE, AND CONNECT TO
-- ============================================================================
local bp, sp = m.bootstrapConnectPopup, m.serverConnectPopup
CALLS = {}
MM.view = "main"
bp:connect("10.0.0.5", "16261", "")
check("A2 a Steam invite lands on the invite view", MM.view == "bootstrap" and bp:getX() <= -10000, MM.view)
draw(W.bootstrap, "A2 invite asking")
-- (LJ35, Nov 27 2026: no address on the invite, as vanilla's shows none; it was "the address and the game's words")
check("A2 no address, and the game's words", not texts():find("10.0.0.5 : 16261", 1, true) and texts():find(getText("UI_servers_Connecting"), 1, true))
check("A2 Cancel while it asks", band(W.bootstrap, "back") and band(W.bootstrap, "back").text == ZeD.btnCase(getText("UI_Cancel")))
-- Steam fails to answer: Back
bp:OnSteamServerFailedToRespond2("10.0.0.5", 16261)
draw(W.bootstrap, "A2 invite failed")
check("A2 failed: the game's reason and Back", texts():find(getText("UI_servers_ServerFailedToRespond"), 1, true) and band(W.bootstrap, "back").text == ZeD.btnCase(getText("UI_btn_back")))
pressBand(W.bootstrap, "back")
check("A2 Back: the menu again", MM.view == "main" and m.bottomPanel:isVisible())
-- Steam answers, a dedicated server: the connect-to form
bp:connect("10.0.0.5", "16261", "hunter2")
SERVERS = { { getIp = function() return "10.0.0.5" end, getPort = function() return "16261" end, getServerPassword = function() return "" end,
              getUserName = function() return "Aretha" end, getPwd = function() return "pw" end, getUseSteamRelay = function() return true end } }
bp:OnSteamServerResponded2("10.0.0.5", 16261, { isHosted = function() return false end })
check("A2 the server answered: the connect-to view", MM.view == "srvform" and sp:getX() <= -10000, MM.view)
local sf = W.srvform
check("A2 the form starts with the game's fields", sf.fUser:getText() == "Aretha" and sf.fSrvPwd:getInternalText() == "hunter2" and sf.relay == true,
      sf.fUser:getText() .. "/" .. sf.fSrvPwd:getInternalText())
draw(sf, "A2 connect to")
check("A2 Connect live with an account", band(sf, "connect") and not band(sf, "connect").disabled)
check("A2 Cancel in the band", band(sf, "cancel") ~= nil)
check("A2 the fields are controller stops", stop(sf, "field:1") and stop(sf, "field:2") and stop(sf, "field:3") and stop(sf, "relay"))
check("A2 pad: lands on Connect", sf.focusId == "connect", sf.focusId)
sf.fUser:setText("  ")
draw(sf, "A2 no account")
check("A2 no account: Connect grayed with the game's reason", band(sf, "connect").disabled and texts():find(getText("UI_servers_err_username"), 1, true))
sf.fUser:setText("Kate")
sf.fPwd:setText("secret")
sf.relay = false
draw(sf, "A2 account typed")
check("A2 the masked fields hold their real words", sf.fPwd:getText() ~= "secret" and sf.fPwd:getInternalText() == "secret")
pressBand(sf, "connect")
local cc = called("ConnectToServer.connect")
check("A2 Connect runs the game's own with ZeD's fields", cc and cc.a[1] == "Kate" and cc.a[2] == "secret" and cc.a[3] == "10.0.0.5" and cc.a[5] == "hunter2" and cc.a[6] == false,
      cc and table.concat({ tostring(cc.a[1]), tostring(cc.a[2]), tostring(cc.a[5]), tostring(cc.a[6]) }, ","))
check("A2 Connect: the Connecting view", MM.view == "connect", MM.view)
cts:setVisible(false)
-- the non-Steam command line: the form at once, and Cancel
STEAM = false
MM.view = "main"
bp:connect("10.0.0.6", "16262", nil)
check("A2 a +connect launch without Steam: the connect-to view", MM.view == "srvform", MM.view)
pressBand(sf, "cancel")
check("A2 Cancel: the menu again", MM.view == "main" and m.bottomPanel:isVisible(), MM.view)
STEAM = true

-- ============================================================================
-- A3: WORLD SELECT
-- ============================================================================
GROUPS = { { "Muldraugh, KY", "Riverside, KY" }, { "Raven Creek" }, { "Fort Rock", "Fort Rock Ext" } }
MAPINFO = { ["Muldraugh, KY"] = { title = "Muldraugh, KY", description = "The Knox Country." }, ["Riverside, KY"] = { title = "Riverside, KY" },
            ["Raven Creek"] = { title = "Raven Creek", description = "A city by the river." }, ["Fort Rock"] = { title = "Fort Rock" }, ["Fort Rock Ext"] = { title = "Fort Rock (more)" } }
local wsel = m.worldSelect
CALLS = {}
MM.view = "newgame"
check("A3 vanilla says there is a choice", wsel:hasChoices())
wsel:fillList()
wsel.previousScreen = "NewGameScreen"
wsel:setVisible(true)
check("A3 New Game's world step lands on the monitor", MM.view == "world" and not wsel:isVisible(), MM.view)
local ww = W.world
ww:onShow()
local cards = ww:cards()
check("A3 a card per map group", #cards == 3 and cards[2].name == "Raven Creek" and #cards[1].maps == 2, #cards)
draw(ww, "A3 worlds")
check("A3 the cards and the chosen world's maps drawn", texts():find("Raven Creek", 1, true) and texts():find("The Knox Country.", 1, true))
check("A3 Back and Next in the band", band(ww, "back") and band(ww, "next") and not band(ww, "next").disabled)
ww.focusId = "world:1"
ww:joyDir("down")
check("A3 pad: down picks the next world", ww.sel == 2 and wsel.listbox.selected == 2, ww.sel)
pressBand(ww, "next")
local sw = called("MapGroups.setWorld")
check("A3 Next runs the game's own with the chosen world", sw and sw.a[1] == 1, sw and sw.a[1])
check("A3 Next goes on to map / spawn", called("MapSpawnSelect.setVisible") ~= nil)
-- Back: New Game on the monitor
MM.view = "world"
wsel.previousScreen = "NewGameScreen"
ww:back()
check("A3 Back: New Game on the monitor", MM.view == "newgame", MM.view)
-- Y on a step with no Y of its own stays there (the main window's Y is Legal; it used to fire on every view)
MM.view, MM.ctx.open = "world", nil
MM.joyDown(m, Joypad.YButton)
check("A3 Y on the world step does not leave it for the terms", MM.view == "world", MM.view)
MM.view = "main"
MM.joyDown(m, Joypad.YButton)
check("A4 Y on the main window opens the terms", MM.view == "terms", MM.view)
MM.view = "world"
-- at 4K
LAY = { sw = 3840, sh = 2160, tx = 480, ty = 120, tw = 2880, th = 2160, ox = 0, oy = 0, s = 6 }
draw(ww, "A3 4K")
LAY = { sw = 1280, sh = 800, tx = 160, ty = 40, tw = 960, th = 720, ox = 0, oy = 0, s = 2 }

-- ============================================================================
-- A4: TERMS OF SERVICE
-- ============================================================================
CALLS = {}
MM.view = "main"
MM.act.tos()
check("A4 the ZeD menu's Terms of service: the ZeD window", MM.view == "terms" and called("vanilla onClickTermsOfService") == nil, MM.view)
local tw = W.terms
tw:onShow()
draw(tw, "A4 terms")
check("A4 the game's words drawn", texts():find("Greetings doomed survivor", 1, true) ~= nil)
check("A4 Accept, the two pages and Quit in the band", band(tw, "accept") and band(tw, "terms") and band(tw, "privacy") and band(tw, "quit"))
check("A4 Accept is the main button, last", (function() local last; for _, s in ipairs(tw._specs) do if s.band then last = s end end; return last and last.id == "accept" and last.variant == "primary" end)())
pressBand(tw, "terms")
check("A4 View terms: the game's own (the Steam overlay)", called("overlay") ~= nil)
pressBand(tw, "accept")
check("A4 Accept: the game's own (its version, the options saved)", called("setTermsOfServiceVersion") and called("saveOptions") and called("onTermsOfServiceOK"))
check("A4 Accept: back to the menu", MM.view == "main", MM.view)
-- B on the monitor: back without an answer
MM.act.tos(); tw:joyB()
check("A4 B leaves the terms", MM.view == "main")
-- the first run: the game's start-up state
CORE.tos = 0
CALLS = {}
local state = { _instanceof = "TermsOfServiceState", fromLua0 = function(_, s) rec("state." .. s) end }
local handlers = Events.OnGameStateEnter.list
local vanillaStill = false
for _, fn in ipairs(handlers) do if fn == vanillaTermsHandler then vanillaStill = true end end
check("A4 the game's own start-up handler is swapped for ZeD's", not vanillaStill and #handlers >= 1)
fire("OnGameStateEnter", state)
local bw = MM.termsBootWin
check("A4 first run: ZeD's window, on its own", bw ~= nil and ISTermsOfServiceUI.instance == bw and UIMANAGER[bw] == true)
check("A4 first run: the game's window never shows", (function() for el in pairs(UIMANAGER) do if el ~= bw and el.Type == "ISTermsOfServiceUI" then return false end end; return true end)())
draw(bw, "A4 first run")
check("A4 first run: no Back", band(bw, "back") == nil and band(bw, "accept") ~= nil)
check("A4 first run: the pad lands on View terms, never on Accept", bw.focusId == "terms", bw.focusId)
CALLS = {}
bw:onJoypadDown(Joypad.AButton)
check("A4 first run: A there opens the terms, accepts nothing", called("overlay") ~= nil and called("setTermsOfServiceVersion") == nil and UIMANAGER[bw] == true)
bw.focusId = "accept"   -- (the player moves to Accept)
bw:onJoypadDown(Joypad.AButton)
check("A4 first run: A accepts, the state goes on", called("state.exit") ~= nil and called("setTermsOfServiceVersion") ~= nil and UIMANAGER[bw] == nil)
-- accepted already: nothing shows
CALLS = {}
MM.termsBootWin = nil
fire("OnGameStateEnter", state)
check("A4 accepted before: straight on, no window", called("state.exit") ~= nil and MM.termsBootWin == nil)
-- safe mode: the game's own window
CORE.tos = 0
SAFE = true
CALLS = {}
fire("OnGameStateEnter", state)
check("A4 safe mode: the game's own window", MM.termsBootWin == nil and ISTermsOfServiceUI.instance and ISTermsOfServiceUI.instance.Type == "ISTermsOfServiceUI")
SAFE = false

-- ============================================================================
-- D1: THE TUTORIAL, LABELED AS THE GAME'S OWN
-- ============================================================================
local file = MM.menuItems("file")
local found = false
for _, it in ipairs(file) do if type(it) == "table" and it.text == ZeD.tr("UI_ZeD_MainMenu_TutorialVanilla") and it.fn == MM.act.tutorial then found = true end end
check("D1 File menu: the Tutorial as the game's own, without mods", found)
-- (QA's visual noise audit 49, Nov 20 2026: the label is now "Tutorial (no mods)")
check("D1 the label says it runs without mods", ZeD.tr("UI_ZeD_MainMenu_TutorialVanilla"):find("no mods", 1, true) ~= nil)

-- ============================================================================
-- A5 + A6: THE OPTIONS SUB-PAGES
-- ============================================================================
-- the controller's parts and the game's bindings (a stand-in for the Java enums)
local PRESSED = {}
local function enum(name, kind)
    local e = { name = name, kind = kind }
    setmetatable(e, { __tostring = function() return name end })
    e.getNameTranslationKey = function() return "UI_Joypad_" .. name end
    e.isDown = function(_, c) return PRESSED[name] == true end
    e.getValue = function() return PRESSED[name] and 1 or -1 end
    e.getValueX = function() return PRESSED[name .. "X"] or 0 end
    e.getValueY = function() return 0 end
    return e
end
local BTN = {}
for _, n in ipairs({ "A", "B", "X", "Y", "LeftStick", "RightStick", "LeftBump", "RightBump", "Back", "Start", "Guide", "DPadLeft", "DPadRight", "DPadUp", "DPadDown" }) do BTN[#BTN + 1] = enum(n, "b"); BTN[n] = BTN[#BTN] end
JoypadButton = { getButtons = function() local t = {}; for i = 1, 15 do t[i] = BTN[i] end; return t end, Guide = BTN.Guide, A = BTN.A, Y = BTN.Y }
local AX1 = { enum("LeftTrigger", "a1"), enum("RightTrigger", "a1"), enum("LeftStickX", "a1"), enum("LeftStickY", "a1"), enum("RightStickX", "a1"), enum("RightStickY", "a1") }
JoypadAxis1d = { getAxes = function() return AX1 end }
local AX2 = { enum("LeftStick", "a2"), enum("RightStick", "a2") }
JoypadAxis2d = { getAxes = function() return AX2 end }
local BOUND = {}   -- binding name -> set of element tables
local function binding(name)
    local b = { name = name }
    b.getNameTranslationKey = function() return "UI_Bind_" .. name end
    b.containsBinding = function(_, el) return BOUND[name] and BOUND[name][el] == true end
    b.addBinding = function(_, el) BOUND[name] = BOUND[name] or {}; BOUND[name][el] = true; rec("addBinding", name, tostring(el)) end
    b.removeBinding = function(_, el) if BOUND[name] then BOUND[name][el] = nil end; rec("removeBinding", name, tostring(el)) end
    b.isAxisMaxThresholdInfinity = function() return true end
    b.getAxisMinThreshold = function() return 0.5 end
    return b
end
local BINDS = { binding("Interact"), binding("Run"), binding("Aim") }
BOUND.Interact = { [BTN.A] = true }
BOUND.Aim = { [AX1[1]] = true }
CharacterJoypadButtonBinding = {
    allBindings = function() return BINDS end,
    findBindings = function(el) local t = {}; for _, b in ipairs(BINDS) do if BOUND[b.name] and BOUND[b.name][el] then t[#t + 1] = b end end; return t end,
}
local MOVE = { name = "Movement", getNameTranslationKey = function() return "UI_Bind_Movement" end }
MOVE.getBinding = function() return MOVE.on end
MOVE.setBinding = function(_, el) MOVE.on = el; rec("setBinding2d", tostring(el)) end
MOVE.removeBinding = function(_, el) MOVE.on = nil; rec("removeBinding2d", tostring(el)) end
MOVE.on = AX2[1]
CharacterJoypadAxis2dBinding = {
    allBindings = function() return { MOVE } end,
    findBindings = function(el) if MOVE.on == el then return { MOVE } end; return {} end,
}
TEXT.UI_Joypad_A, TEXT.UI_Bind_Interact, TEXT.UI_Bind_Aim, TEXT.UI_Bind_Run, TEXT.UI_Bind_Movement = "A button", "Interact", "Aim", "Run", "Movement"
-- vanilla's controller page: its bindings editor (the hand-off after an edit) and its test panel's pick
local testPanel = { selectedController = nil }
local combo = ISComboBox:new(0, 0, 100, 20, testPanel, function(self, c)
    rec("onControllerSelected", c.selected)
    local d = c:getOptionData(c.selected)
    self.selectedController = (d and d >= 0) and d or nil
    JoypadState.controllerTest = self.selectedController ~= nil
end)
combo:addOptionWithData("<None>", -1)
combo:addOptionWithData("Xbox Controller", 0)
testPanel.combo = combo
local tab = { controllerTestPanel = testPanel }
local editor = ISPanel:new(0, 0, 10, 10)
editor.Type = "ISControllerBindingsEditorPanel"
editor.gameOptionControllerTab = tab
editor.onJoypadButtonBindingEdited = function() rec("editorEdited") end
local page = ISPanel:new(0, 0, 10, 10)
page:addChild(editor)
local mainOptions = { tabs = { viewList = { { name = "CONTROLLER", view = page } } }, gameOptions = { changed = false } }
setmetatable(mainOptions, { __index = MainOptions })
m.mainOptions = mainOptions
-- the game's sounds
local SOUNDS = {}
local function snd(name) local s = { v = 1 }; s.getName = function() return name end; s.getUserVolume = function() return s.v end; s.setUserVolume = function(_, v) s.v = v; rec("setUserVolume", name, v) end; SOUNDS[name] = s; return s end
GameSounds = {
    getCategories = function() return jlist({ "Item", "Zombie" }) end,
    getSoundsInCategory = function(c) if c == "Item" then return jlist({ snd("Rip"), snd("Unzip") }) end; return jlist({ snd("ZombieGroan") }) end,
    saveINI = function() rec("saveINI") end, previewSound = function(n) rec("previewSound", n) end, stopPreview = function() rec("stopPreview") end,
    isPreviewPlaying = function() return true end, fix3DListenerPosition = function() end,
}

local ow = ZeD_MMOptions:new(false)
ow:initialise()
ow:instantiate()
ow.anyChanged = function() return mainOptions.gameOptions.changed end
MM.root.optsWin = ow
ow:setVisible(true)
CALLS = {}
ow:openVanillaController()
check("A5 the controller page's editor and test open as a ZeD page", ow.sub == "pad" and not MM._vanillaOptions)
local els = MM.padElements()
check("A5 every button but Guide, the triggers and both sticks", #els == 18, #els)
draw(ow, "A5 button map")
-- (the drawn pad, Nov 12 2026: a label beside each part, ZeD's words for it and under them the game's actions)
check("A5 each part and what it does", texts():find(ZeD.tr("UI_ZeD_PadFig_RoleA"), 1, true) and texts():find(ZeD.tr("UI_ZeD_PadFig_Game", "Interact"), 1, true))
local elLT
for _, e in ipairs(els) do if e.name == "LeftTrigger" then elLT = e end end
check("A5 a trigger's action with its threshold, as the game writes it", elLT and MM.padBound(elLT)[1] and MM.padBound(elLT)[1].text == "Aim > 0.50")
check("A5 a label leaves the threshold to the pull-down", texts():find(ZeD.tr("UI_ZeD_PadFig_Game", "Aim"), 1, true) ~= nil)
check("A5 the controller lands on the first label (the left trigger)", ow.focusId == "lab:LT", ow.focusId)
check("A5 an unbound part says nothing", texts():find(ZeD.tr("UI_ZeD_PadFig_GameNothing"), 1, true) ~= nil)
check("A5 the test pick is a controller stop", stop(ow, "padtest") ~= nil)
-- live: the menu's own pad lights the drawing
PAD = { id = 0 }
PRESSED.A = true
DRAWN = {}
draw(ow, "A5 A held")
check("A5 a held button lights on the drawing", ow._padFig and ow._padFig.st.b.A == true and ow._padFig.lit.A == true)
PRESSED.A = nil
-- pick the test controller: the game's own pick, which holds the pad for the test
ow:openTestPick(combo, { x = 0, y = 0, w = 10, h = 10 })
check("A5 the test pick lists the game's controllers", MM.popup and #MM.popup.items == 2)
MM.popup.items[2].fn()
check("A5 picking runs the game's own (the test starts)", called("onControllerSelected") and testPanel.selectedController == 0 and JoypadState.controllerTest == true)
PRESSED.A, PRESSED.Y = true, true
draw(ow, "A5 A and Y")
check("A5 A and Y held end the test, as the game's", JoypadState.controllerTest == false)
PRESSED.A, PRESSED.Y = nil, nil
-- edit: Run onto B through the pull-down
local elB
for _, e in ipairs(els) do if e.name == "B" then elB = e end end
ow:openPadActions(elB, { x = 0, y = 0, w = 10, h = 10 })
local runItem
for _, it in ipairs(MM.popup.items) do if type(it) == "table" and it.text == "Run" then runItem = it end end
check("A5 the actions pull-down, nothing ticked on B", runItem and runItem.check == false)
runItem.fn()
check("A5 a pick adds the action on the game's binding", called("addBinding") and called("addBinding").a[1] == "Run" and called("addBinding").a[2] == "B")
check("A5 an edit hands off to the game's editor (preset, Apply)", called("editorEdited") ~= nil)
ow:openPadActions(elB, { x = 0, y = 0, w = 10, h = 10 })
for _, it in ipairs(MM.popup.items) do if type(it) == "table" and it.text == "Run" then runItem = it end end
check("A5 a bound action shows ticked", runItem.check == true)
runItem.fn()
check("A5 picking it again takes it off", called("removeBinding") and called("removeBinding").a[1] == "Run")
-- a stick: its movement binding
local elLS
for _, e in ipairs(els) do if e.kind == "axis2d" and e.name == "LeftStick" then elLS = e end end
ow:openPadActions(elLS, { x = 0, y = 0, w = 10, h = 10 })
local move
for _, it in ipairs(MM.popup.items) do if type(it) == "table" and it.text == "Movement" then move = it end end
check("A5 a stick lists Movement ticked", move and move.check == true)
check("A5 the pull-down starts with the element's name (a title row, never picked)", MM.popup.items[1].header == true and MM.popup.items[1].disabled == true)
-- the pad: down walks the list, the band at the foot; B back to the Options page
ow.focusId = nil
ow:joyDir("down")
local f1 = ow.focusId
ow:joyDir("down")
check("A5 pad: down walks the parts", f1 ~= nil and ow.focusId ~= f1, tostring(f1) .. " " .. tostring(ow.focusId))
JoypadState.controllerTest = true   -- (a test left running)
ow:joyB()
check("A5 Back ends a test left running: the pad is not left dead", JoypadState.controllerTest == nil)
check("A5 B: back to the Options page", ow.sub == nil)
-- 4K
LAY = { sw = 3840, sh = 2160, tx = 480, ty = 120, tw = 2880, th = 2160, ox = 0, oy = 0, s = 6 }
ow:openSub("pad")
draw(ow, "A5 4K")
ow:closeSub()
LAY = { sw = 1280, sh = 800, tx = 160, ty = 40, tw = 960, th = 720, ox = 0, oy = 0, s = 2 }

-- A6: the game's Advanced button (its handler) opens the page while ZeD's Options show
CALLS = {}
MainOptions.onGameSounds(mainOptions)
check("A6 Advanced opens ZeD's page, not the game's screen", ow.sub == "sounds" and called("vanilla onGameSounds") == nil)
draw(ow, "A6 sounds")
check("A6 the categories and the sounds drawn", texts():find("Item", 1, true) and texts():find("Rip", 1, true) and texts():find("100%", 1, true))
check("A6 pad: the controller lands on the first sound", ow.focusId == "snd:Rip", ow.focusId)
ow:joyDir("right")
check("A6 pad: right turns it up a step", math.abs(SOUNDS.Rip.v - 1.05) < 1e-6, SOUNDS.Rip.v)
for _ = 1, 30 do ow:joyDir("right") end
check("A6 the volume stops at 200 percent", math.abs(SOUNDS.Rip.v - 2) < 1e-6, SOUNDS.Rip.v)
ow:joyA()
check("A6 A plays the sound", called("previewSound") and called("previewSound").a[1] == "Rip")
ow:joyBumper(1)
check("A6 RB: the next category", ow.sndCat == 2 and called("stopPreview") ~= nil)
ow:keyEscape()
check("A6 leaving saves the volumes as the game's Close did", ow.sub == nil and called("saveINI") ~= nil)
-- a mod that wrote the game's sound screen anew (1.2): its screen, the desk out of the way, and back with nothing lost
do
    local modCC = function() end
    ISGameSounds = { createChildren = modCC }
    ZeD.StepAside = { ownerOfFn = function(fn) return fn == modCC and { id = "TTF", name = "TTF" } or nil end }
    local bp, jf = m.bottomPanel, nil
    local was = MainOptions._zedSoundsOrig
    MainOptions._zedSoundsOrig = function(o) rec("vanilla onGameSounds"); jf = o.joyfocus end
    PAD = { id = 0 }
    CALLS = {}
    MainOptions.onGameSounds(mainOptions)
    check("A6 a mod's sound screen opens, not ZeD's page", called("vanilla onGameSounds") ~= nil and ow.sub == nil)
    check("A6 the desk steps aside for it", bp:isVisible() == false)
    check("A6 the controller goes to it, and the game's screen is left without", jf == PAD and mainOptions.joyfocus == nil)
    local shows = 0
    local toUI = mainOptions.toUI
    mainOptions.toUI = function() shows = shows + 1 end
    ow.snap = { kept = "1" }
    MM.showView("options")
    check("A6 its Close: ZeD's Options again, the changes not applied yet kept", bp:isVisible() and shows == 0 and ow.snap.kept == "1")
    MM.showView("options")
    check("A6 the next opening starts over as ever", shows == 1)
    MainOptions._zedSoundsOrig = function() error("mod") end
    MainOptions.onGameSounds(mainOptions)
    check("A6 a mod's screen that fails: ZeD's page, the desk there", ow.sub == "sounds" and bp:isVisible())
    ow:closeSub()
    -- in game: ZeD's windows out of the way, the pad back on the pause screen after
    MainOptions._zedSoundsOrig = was
    local po, pv = MM.pauseOpts, MM.pauseView
    m.inGame, MM.pauseOpts, MM.pauseView = true, ow, "options"
    MainOptions.onGameSounds(mainOptions)
    check("A6 in game: ZeD's pause windows step aside", MM.pauseView == "vanilla" and ow.sub == nil)
    PAD.focus = nil
    MM.openOptions()
    check("A6 in game: Close comes back to ZeD's Options, the controller with it", MM.pauseView == "options" and PAD.focus == m)
    m.inGame, MM.pauseOpts, MM.pauseView = false, po, pv
    -- the game's own screen, or another mod's hand elsewhere: ZeD's page as ever
    ISGameSounds = { createChildren = function() end }
    MainOptions.onGameSounds(mainOptions)
    check("A6 the game's own sound screen: ZeD's page", ow.sub == "sounds")
    ow:closeSub()
    mainOptions.toUI, PAD, ISGameSounds, ZeD.StepAside = toUI, nil, nil, nil
end
-- safe mode, or ZeD's Options not up: the game's own screen
SAFE = true
CALLS = {}
MainOptions.onGameSounds(mainOptions)
check("A6 safe mode: the game's own screen", called("vanilla onGameSounds") ~= nil and ow.sub == nil)
SAFE = false
ow:setVisible(false)
CALLS = {}
MainOptions.onGameSounds(mainOptions)
check("A6 ZeD's Options not up: the game's own screen", called("vanilla onGameSounds") ~= nil)

-- ============================================================================
-- A7: THE CONTROLLER'S FIRST MARK (QA's F7, Dec 24 2026): a window opened by the controller, or the controller taken up with
-- it open, is drawn once and its first control has the hand
-- ============================================================================
local JOIN = {}
do
    MM.forceGamepad = true
    ww:onShow()
    ww.sel, ww.focusId = 2, nil
    draw(ww, "A7 worlds, the hand on nothing")
    check("A7 World: the hand on the picked world on the first frame", ww.focusId == "world:2", ww.focusId)
    ow:setVisible(true)
    ow.sub, ow.focusId = nil, nil
    draw(ow, "A7 Options, the hand on nothing")
    local live = stop(ow, ow.focusId or "")
    check("A7 Options: a control in sight is marked on the first frame", live ~= nil and not live.disabled and ow:specRect(live) ~= nil, ow.focusId)
    ow:setVisible(false)
    -- Credits: A is always Play / Pause, so the hand taken up there goes to that button, never to Back
    require "ZeD/ZeD_MainMenuCredits"
    local cw = ZeD_MMCredits:new()
    cw:initialise(); cw:instantiate()
    cw:onShow()
    cw.focusId = nil
    draw(cw, "A7 Credits, the hand on nothing")
    check("A7 Credits: the hand on Pause", cw.focusId == "play" and band(cw, "play") ~= nil, cw.focusId)

    -- JOIN, over the game's lists
    local function server(name, port, accounts)
        local accs = {}
        for i, u in ipairs(accounts or {}) do
            accs[i] = { getUserName = function() return u end, isSavePwd = function() return true end, getPlayerFirstAndLastName = function() end, getTimePlayed = function() end, getLastLogon = function() end,
                        getUseSteamRelay = function() return false end }
        end
        return setmetatable({ getName = function() return name end, getIp = function() return "10.0.0.1" end, getPort = function() return port end, getAccounts = function() return jlist(accs) end, accs = accs,
                              getDisplayAddress = function() return "10.0.0.1:" .. port end, getDescription = function() return "" end, getMods = function() return "" end, isOpen = function() return true end,
                              isPasswordProtected = function() return false end, isResponded = function() return true end }, { __index = function() return function() return nil end end })
    end
    local jw, saved = W.join, {}
    local open = server("The Louisville Commune", 16270)
    local mpui = { internetList = { items = { { item = open } } }, accountList = { items = {} }, getServerFeatured = function() return nil end, onSelectInternetServer = function(s, sv) s.selectedInternetServer = sv end }
    function mpui:refreshList()
        self.accountList.items = {}
        for _, sv in ipairs(saved) do
            self.accountList.items[#self.accountList.items + 1] = { item = { type = "server", server = sv } }
            for _, a in ipairs(sv.accs) do self.accountList.items[#self.accountList.items + 1] = { item = { type = "account", server = sv, account = a } } end
        end
        self.accountList.items[#self.accountList.items + 1] = { item = { type = "new_server" } }
    end
    m.multiplayer = mpui
    getMaxUsernameLength, getMinUsernameLength = getMaxUsernameLength or function() return 32 end, getMinUsernameLength or function() return 3 end
    detectBadWords, profanityFilterCheck = detectBadWords or function() return false end, profanityFilterCheck or function() return false end
    function deleteServerToAccountList(sv) for i = #saved, 1, -1 do if saved[i] == sv then table.remove(saved, i) end end end
    function addServerToAccountList(sv) saved[#saved + 1] = sv end
    MultiplayerUI = MultiplayerUI or {}
    local core = getCore
    getCore = function() local c = core(); c.getOptionStreamerMode = function() return false end; return c end
    JOIN = { w = jw, mpui = mpui, saved = saved, server = server, open = open }
    local function frame(label) draw(jw, label or "A7 Join"); return jw.focusId end
    saved[1], saved[2] = server("Knox Neighbors", 16261, { "jan" }), server("Rosewood Nights", 16262)
    mpui:refreshList()
    jw.tab = "saved"
    jw:onShow()
    jw.sel = nil
    check("A7 Join: the first saved server has the hand", frame() == "row:1", jw.focusId)
    -- a question put away goes back to the button that asked
    jw:joyDir("down"); frame(); jw:joyDir("down"); frame()
    check("A7 Join: down to the second server", jw.focusId == "row:3" and jw:selectedRow().server == saved[2], jw.focusId)
    jw.focusId = "del"
    pressBand(jw, "del"); frame()
    check("A7 Join, Remove: the hand on Cancel", jw.focusId == "confirm:no", jw.focusId)
    jw:joyB(); frame()
    check("A7 Join, Remove, B: back on Remove", jw.focusId == "del" and stop(jw, "del") ~= nil, jw.focusId)
    pressBand(jw, "del"); frame()
    stop(jw, "confirm:no").fn(); frame()
    check("A7 Join, Remove, Cancel: back on Remove", jw.focusId == "del", jw.focusId)
    pressBand(jw, "del"); frame()
    stop(jw, "confirm:yes").fn(); frame()
    check("A7 Join, removed: the hand on a row that is there", #saved == 1 and jw.focusId == "row:1", jw.focusId)
    -- a form opened and left
    jw.focusId = "edit"
    jw:selectedRow(); stop(jw, "edit").fn(); frame()
    check("A7 Join, Edit: the hand on the form's first field", jw.focusId == "field:name", jw.focusId)
    jw:joyB(); frame()
    check("A7 Join, the form left by B: the hand on the server's row", jw.page == "list" and jw.focusId == "row:1", jw.focusId)
    -- the controller taken up under a question the mouse opened
    MM.forceGamepad = false
    jw.focusId = nil
    jw:setConfirm("delServer"); frame()
    MM.forceGamepad = true
    jw.focusId = nil                       -- (MM.joyFocus)
    check("A7 Join, the controller taken up under Remove: Cancel", frame() == "confirm:no", jw.focusId)
    jw:setConfirm(false)
    -- Save this server on Public: its button is not on Saved
    jw:setTab("public"); frame()
    check("A7 Join, Public: the first server has the hand", jw.focusId == "row:1", jw.focusId)
    jw.focusId = "fav"
    pressBand(jw, "fav"); frame()
    -- (QA's F13) the details at the right: the public pick on Public, nothing on Saved with no server saved
    do
        local function detail()      -- (the server's name is the pane's heading; its address and port stand under it)
            local t = texts()
            return t:find(open:getName(), 1, true) ~= nil, t:find("16270", 1, true) ~= nil
        end
        local keep = { saved[1], saved[2] }
        open.getDisplayIp, open.getDisplayPort = function() return "10.0.0.1" end, function() return 16270 end
        saved[1], saved[2] = nil, nil
        mpui:refreshList()
        jw.tab, jw.sel = "public", nil
        frame()
        local n, p = detail()
        check("F13 Join, Public: the picked server's details", mpui.selectedInternetServer == open and n and p)
        jw:setTab("saved"); frame()
        n, p = detail()
        check("F13 Join, Saved with no server saved: no server's details", not n and not p and #jw._rows == 1 and jw._rows[1].kind == "newServer", texts())
        stop(jw, "addSrv").fn(); frame()
        n, p = detail()
        check("F13 Join, a new server's form: none either", jw.page == "server" and not n and not p)
        jw:joyB()
        for i, sv in ipairs(keep) do saved[i] = sv end
        mpui:refreshList()
        jw.sel = nil; frame()
        check("F13 Join, Saved: the picked server's details as before", select(2, texts():gsub(saved[1]:getName(), "")) == 2, texts())
        jw.sel = "s:10.0.0.1:16270"; jw.focusId = nil; frame()
    end
    check("A7 Join, Save this server: the hand on its row in Saved", jw.tab == "saved" and #saved == 2 and jw:selectedRow().server == open and stop(jw, jw.focusId) and stop(jw, jw.focusId).rowRef.server == open, jw.focusId)
    MM.forceGamepad = nil
end

-- ============================================================================
-- A8: HOST, a question open over its lists (QA's F10, Dec 24 2026): the server's settings picked under Delete world were the
-- world it deleted
-- ============================================================================
do
    CoopConnection = { servername = "servertest" }
    checkServerName = checkServerName or function() return nil end
    getCurrentUserProfileName = getCurrentUserProfileName or function() return "Jan" end
    getAbsoluteSaveFolderName = getAbsoluteSaveFolderName or function(p) return "/Saves/" .. tostring(p) end
    isValidUserName = isValidUserName or function() return true end
    require "ZeD/ZeD_MainMenuHost"
    local hw = ZeD_MMHost:new()
    hw:initialise(); hw:instantiate()
    hw.zedOffNote = function() return nil end          -- (its read of the server's files is not this test's)
    local function combo(...) local c = ISComboBox:new(0, 0, 10, 10); for _, t in ipairs({ ... }) do c:addOption(t) end; return c end
    coop.uiStatus, coop.serverStatus = "idle", ""
    coop.settingsComboBox, coop.memoryComboBox = combo("servertest", "nightly"), combo("2 GB", "4 GB")
    coop.softResetButton, coop.deleteWorldButton, coop.deletePlayerButton, coop.abortButton = { enable = true }, { enable = true }, { enable = true }, { enable = true }
    coop.accountNameEntry = { getText = function() return "jan" end }
    coop.getServerSaveFolder = function(c) return c.settingsComboBox:getOptionText(c.settingsComboBox.selected) end
    local function click(id) for _, h in ipairs(hw._hits) do if h.id == id then h.fn(); return true end end return false end
    MM.forceGamepad = true
    hw:onShow()
    draw(hw, "A8 Host")
    check("A7 Host: opened by the controller, the hand on the server's settings", hw.focusId == "settings", hw.focusId)
    MM.ctx.open = nil
    check("A8 Host: the settings' list opens", click("host:settings") and MM.ctx.open == "host", MM.ctx.open)
    MM.ctx.open = nil
    hw.focusId = "delWorld"
    stop(hw, "delWorld").fn()
    draw(hw, "A8 Host, Delete world")
    check("A8 Host: Delete world asks, the hand on Cancel", hw.confirm == "deleteWorld" and hw.focusId == "confirm:no", hw.focusId)
    click("host:settings")
    check("A8 Host, Delete world open: a click on the settings opens nothing", MM.ctx.open == nil, MM.ctx.open)
    stop(hw, "settings").fn(); click("host:memory")
    check("A8 Host, Delete world open: nor the controller, nor the memory", MM.ctx.open == nil, MM.ctx.open)
    hw:joyB(); draw(hw, "A8 Host, after")
    check("A8 Host: shut, back on Delete world, the lists open again", hw.focusId == "delWorld" and click("host:settings") and MM.ctx.open == "host", hw.focusId)
    MM.ctx.open, MM.forceGamepad = nil, nil
end

-- ============================================================================
-- A9: JOIN WITH MORE SERVERS THAN ITS LIST SHOWS (QA's F7, its second read, Dec 24 2026). A server just saved stood out of sight, the
-- controller's hand went past the list to Streamer mode, and the next A turned that on. The lists here are kept by the game's own
-- MultiplayerUI.lua, over a stand-in for its database that answers as the real one does (AccountDBHelper): every read makes
-- the servers and their accounts anew, the server last played on comes first and those with no account last, and a server
-- just added is not told its number.
-- ============================================================================
do
    local GLOBALS, mpWas, layWas = {}, m.multiplayer, LAY      -- (put back at the end)
    for k, v in pairs(_G) do GLOBALS[k] = v end
    assert(loadfile(GAME .. "client/OptionScreens/MultiplayerUI.lua"))()
    local jw = W.join
    local DB, ids, clock = {}, 0, 0                 -- the saved servers' rows
    local STREAMER, toggles = false, 0
    local core = getCore
    getCore = function()
        local c = core()
        c.getOptionStreamerMode = function() return STREAMER end
        c.setOptionStreamerMode = function(_, v) STREAMER = v end
        c.setAccountUsed, c.setNoSave = function() end, function() end
        return c
    end
    local function class(fields)
        local c = {}
        c.__index = c
        c.new = function()
            local o = { accs = {} }
            for k, v in pairs(fields) do o[k] = v end
            return setmetatable(o, c)
        end
        for k, v in pairs(fields) do
            c[(type(v) == "boolean" and "is" or "get") .. k] = function(o) return o[k] end
            c["set" .. k] = function(o, x) o[k] = x end
        end
        return c
    end
    Server = class({ ID = 0, Name = "My Server", Ip = "127.0.0.1", Port = 16262, ServerPassword = "", Description = "", Mods = "", Ping = "-1", Version = "", MapName = "Default",
                     Players = "0", MaxPlayers = "16", LastWipe = 0, LocalIP = "", Open = true, Public = true, Responded = false, PasswordProtected = false, Featured = false })
    function Server:getAccounts() return jlist(self.accs) end
    function Server:getDisplayIp() return STREAMER and "xxx.xxx.xxx.xxx" or self.Ip end
    function Server:getDisplayPort() return STREAMER and "xxxxx" or tostring(self.Port) end
    function Server:getDisplayAddress() return self:getDisplayIp() .. ":" .. self:getDisplayPort() end
    function Server:getServerLoadingScreen() end
    Account = class({ ID = 0, UserName = "", Pwd = "", AuthType = 1, SavePwd = false, TimePlayed = 0 })
    Account.getUseSteamRelay, Account.setUseSteamRelay = function(a) return a.relay == true end, function(a, v) a.relay = v end
    function Account:encryptPwd(p) self.Pwd = p end
    function Account:getPlayerFirstAndLastName() end
    function Account:setLastLogonNow() clock = clock + 1; self.last = clock end
    function Account:getLastLogon() return self.last and ("day " .. self.last) or nil end
    local SF, AF = { "Name", "Ip", "Port", "ServerPassword", "Description" }, { "UserName", "Pwd", "AuthType", "SavePwd", "relay", "last" }
    local function copy(from, to, fields) for _, k in ipairs(fields) do to[k] = from[k] end; return to end
    local function byId(list, id) for i, r in ipairs(list) do if r.ID == id then return r, i end end end
    local function newId() ids = ids + 1; return ids end
    local function lastOn(r) local t = 0; for _, a in ipairs(r.accs) do t = math.max(t, a.last or 0) end; return t end
    function getServerList()
        local out = {}
        for i, r in ipairs(DB) do
            local sv = copy(r, Server.new(), SF)
            sv.ID, sv.at = r.ID, lastOn(r)
            for n, a in ipairs(r.accs) do sv.accs[n] = copy(a, Account.new(), AF); sv.accs[n].ID = a.ID end
            out[i] = sv
        end
        table.sort(out, function(a, b) if a.at ~= b.at then return a.at > b.at end; return a.ID < b.ID end)
        return out
    end
    function addServerToAccountList(sv) DB[#DB + 1] = copy(sv, { ID = newId(), accs = {} }, SF) end
    function updateServerToAccountList(sv) local r = byId(DB, sv.ID); if r then copy(sv, r, SF) end end
    function deleteServerToAccountList(sv) local _, i = byId(DB, sv.ID); if i then table.remove(DB, i) end end
    function addAccountToAccountList(sv, a) local r = byId(DB, sv.ID); if r then r.accs[#r.accs + 1] = copy(a, { ID = newId() }, AF) end end
    function updateAccountToAccountList(a) for _, r in ipairs(DB) do local x = byId(r.accs, a.ID); if x then copy(a, x, AF) end end end
    function deleteAccountToAccountList(a) for _, r in ipairs(DB) do local _, i = byId(r.accs, a.ID); if i then table.remove(r.accs, i) end end end
    -- the public list: read on a thread (its count of updates tells the game), sorted and filtered by the game's Java
    local PUBLIC, LISTED, updates, pings = {}, {}, 0, 0
    function isPublicServerListAllowed() return true end
    function isSteamServerBrowserEnabled() return false end
    function getPublicServersListUpdates() return updates end
    function getPublicServersList() return LISTED end
    function getServerPingUpdates() return pings end
    function requestPublicServersList() LISTED = {} end
    function steamRequestInternetServersCount() return 0 end
    function splitString(s) return { [0] = s } end
    steamRequestInternetServersList, steamReleaseInternetServersRequest, stopSendSecretKey = function() end, function() end, function() end
    function sortBrowserList(list, kind, down, filter)
        local out = {}
        for _, sv in ipairs(list) do if string.find(string.lower(sv.Name), string.lower(filter.name or ""), 1, true) then out[#out + 1] = sv end end
        local function v(sv) if kind == "name" then return sv.Name end; return tonumber(kind == "ping" and sv.Ping or sv.Players) end
        table.sort(out, function(a, b) local x, y = v(a), v(b); if x == y then return a.Port < b.Port end; if down then return x > y end; return x < y end)
        return out
    end
    local function loaded() LISTED, updates = PUBLIC, updates + 1 end
    for i = 1, 60 do
        local sv = Server.new()
        sv.Name, sv.Ip, sv.Port, sv.Players = "Public " .. i, "10.1.0." .. i, 20000 + i, tostring(i > 16 and 0 or 17 - i)
        PUBLIC[i] = sv
    end
    -- the game's screen
    MultiplayerUI.startRefreshTime = nil
    local function tickBox() return { selected = { true } } end
    ISButton.setImage = ISButton.setImage or function() end
    local mpui = setmetatable({ created = true, accountList = ISScrollingListBox:new(0, 0, 10, 10), internetList = ISScrollingListBox:new(0, 0, 10, 10), serverList = {}, serverKeys = {},
                                duplicateSteamServers = {}, publicServers = {}, publicServersUpdates = 0, listChanged = false, filterUpdateTimer = 10, sortListUpdateTicks = 100, sortType = "player",
                                sortDown = true, pingSortTime = 0, pingUpdates = 0, filter = ISTextEntryBox:new("", 0, 0, 10, 10), rightPanelFavouritesButton = ISButton:new(0, 0, 10, 10, ""),
                                serverDescription = ISRichTextPanel:new(0, 0, 10, 10), filterVersion = tickBox(), filterEmptyServer = tickBox(), filterFullServer = tickBox(),
                                filterPwdProtected = tickBox(), filterWhitelistServer = tickBox(), filterModdedServer = tickBox() }, MultiplayerUI)
    mpui.showIPAddressesTickBox = { isSelected = function() return STREAMER end, setSelected = function(_, _, v) STREAMER = v; toggles = toggles + 1 end }
    m.multiplayer = mpui

    -- a frame, a press of the controller; the screen as the game has it at a size, with a text size
    local function fr() DRAWN = {}; jw:prerender(); jw:render() end
    local function press(b) MM.joyDown(m, Joypad[b or "AButton"]); fr() end
    local function dir(d) MM.joyDir(m, d); fr() end
    local function screen(w, h, size)
        CORE.screenW, CORE.screenH, ZEDQA_ROOT = w, h, h > 1000 and 2 or 1
        ZeD.applyTheme("dark", "orange", size)
        local room = MM.roomLayout()
        LAY = MM.roomHolds(room) and room or (MM.leanLayout() or room)
    end
    local function account(name) local a = Account.new(); a.UserName, a.SavePwd = name, true; a:setLastLogonNow(); return a end
    -- n saved servers, Saved 1 the last one played on; every one with an account but the last
    local function seed(n)
        DB, ids, clock = {}, 0, 0
        for i = 1, n do
            local sv = Server.new()
            sv.Name, sv.Ip, sv.Port = "Saved " .. i, "10.0.0." .. i, 16260 + i
            addServerToAccountList(sv)
        end
        for i = n - 1, 1, -1 do addAccountToAccountList(DB[i], account("jan" .. i)) end
    end
    local function open(n, pad)
        MM.forceGamepad = pad
        seed(n)
        jw.page, jw.form, jw.tab, jw.sel, jw._showPick, jw._handWaits, jw._keptServer, jw._keptAccount = "list", nil, "saved", nil, nil, nil, nil, nil
        MM.view = "main"; MM.showView("join"); fr()
    end
    local function rowOf(kind, name) for i, r in ipairs(jw._rows) do if r.kind == kind and r.server and r.server.Name == name then return r, i end end end
    -- to a row as he goes there: the D-pad's last press, or the wheel and a click
    local function goTo(r)
        for i, x in ipairs(jw._rows) do
            if x.key == r.key then
                if MM.forceGamepad then
                    jw.focusId = "row:" .. (i > 1 and i - 1 or i + 1)
                    dir(i > 1 and "down" or "up")
                else
                    local y = 0
                    for k = 1, i - 1 do y = y + ZeD.T.px(jw._rows[k].h) end
                    jw.scroll = y; fr(); jw:pick(jw._rows[i]); fr()
                end
            end
        end
    end
    -- the picked row whole in sight; with the controller, the hand on it
    local function held()
        local L = jw._list
        for _, s in ipairs(jw._specs) do
            if s.rowRef and s.rowRef.key == jw.sel then
                local top = L.y + s.ry - jw.scroll
                return top >= L.y and top + s.rh <= L.y + L.h and (not MM.forceGamepad or jw.focusId == s.id)
            end
        end
        return false
    end
    -- the game's list, sorted and filtered again when its own wait is over (updateListSort: up to 100 frames)
    local function resort() mpui.listChanged, mpui.filterUpdateTimer = true, 0; fr(); fr() end
    local function where() local r = jw:selectedRow(); return jw.tab .. ", picked " .. tostring(r and (r.kind .. " " .. tostring(r.server and r.server.Name) .. " " .. tostring(r.account and r.account.UserName))) .. ", hand " .. tostring(jw.focusId) .. ", scroll " .. jw.scroll end
    -- the picked row is the one it should be and in sight, and the next A leaves Streamer mode alone
    local function land(what, kind, name, user)
        local r = jw:selectedRow()
        local right = r and r.kind == kind and (not name or r.server.Name == name) and (not user or r.account.UserName == user)
        local ok, at = right and held(), where()
        if MM.forceGamepad then
            toggles = 0
            MM.joyDown(m, Joypad.AButton)
            ok = ok and toggles == 0
            cts:setVisible(false)
            if jw.page ~= "list" then jw:closeForm() end
            MM.view = "join"; fr()
        end
        check("A9 " .. what, ok, at)
    end
    -- a button of the band, and Yes to the question it asks (a move from Cancel, where the hand is)
    local function use(id) if MM.forceGamepad then jw.focusId = id; press() else stop(jw, id).fn(); fr() end end
    local function yes() if MM.forceGamepad then dir("right"); press() else stop(jw, "confirm:yes").fn(); fr() end end

    for _, sz in ipairs({ { 1280, 800, "small" }, { 1280, 800, "large" }, { 3840, 2160, "small" }, { 3840, 2160, "large" } }) do
        screen(sz[1], sz[2], sz[3])
        for _, n in ipairs({ 6, 40 }) do
            for _, pad in ipairs({ true, false }) do
                local at = sz[1] .. " by " .. sz[2] .. ", " .. sz[3] .. ", " .. n .. " servers, " .. (pad and "the controller" or "the mouse") .. ": "
                open(n, pad)
                if pad then draw(jw, "A9 Join " .. at) end
                if pad then land(at .. "opened, the first server", "server", "Saved 1") end
                -- Save this server, far down the public list
                jw:setTab("public"); loaded(); fr()
                goTo(jw._rows[31]); use("fav")
                land(at .. "saved from Public, its row in Saved", "server", "Public 31")
                -- Add server and its form
                goTo(jw._rows[#jw._rows]); if pad then press() end
                jw.fName:setText("From the form"); jw.fAddr:setText("10.9.9.9"); jw.fPort:setText("16270"); fr()
                use("save")
                land(at .. "added by the form, its row", "server", "From the form")
                -- the game's own Add new account row under a server far down, and its form (the server then comes first)
                goTo((rowOf("newAccount", "Public 31"))); if pad and jw.page == "list" then press() end
                jw.fUser:setText("rosa"); jw.fPwd:setText("pw"); fr()
                use("save")
                land(at .. "an account added, its row", "account", "Public 31", "rosa")
                -- an account deleted, far down
                goTo((rowOf("account", "Saved " .. (n - 1)))); use("del"); yes()
                land(at .. "an account deleted, its server's row", "server", "Saved " .. (n - 1))
                -- a server removed, far down
                local r, i = rowOf("server", "Saved " .. (n - 2))
                goTo(r); use("del")
                repeat i = i + 1 until jw._rows[i].kind == "server"
                local after = jw._rows[i].server.Name
                yes()
                land(at .. "a server removed, the one now in its place", "server", after)
                check("A9 " .. at .. "... and only that one", not rowOf("server", "Saved " .. (n - 2)) and rowOf("server", "Saved " .. (n - 3)) ~= nil and #DB == n + 1, #DB)
                -- Forget, far down the public list
                jw:setTab("public"); fr()
                goTo((rowOf("public", "Public 31"))); use("fav"); yes()
                land(at .. "Forget on Public, still its row", "public", "Public 31")
                check("A9 " .. at .. "... and it is forgotten", mpui:getServerFeatured(PUBLIC[31]) == nil and #DB == n)
                -- Connect on a public server saved with two accounts
                addServerToAccountList(PUBLIC[31]); addAccountToAccountList(DB[#DB], account("ache")); addAccountToAccountList(DB[#DB], account("bob"))
                for _, r in ipairs(DB) do for _, a in ipairs(r.accs) do if r.Name ~= "Public 31" then clock = clock + 1; a.last = clock end end end   -- (so it stands far down)
                mpui:refreshList(); fr()
                goTo((rowOf("public", "Public 31"))); use("connect")
                land(at .. "Connect, two accounts: the first one's row in Saved", "account", "Public 31", "ache")
                -- Join left with a server far down picked, and opened again
                if pad then
                    goTo((rowOf("server", "From the form")))
                    MM.showView("main"); MM.showView("join"); fr()
                    land(at .. "opened again, the last pick", "server", "From the form")
                end
            end
        end
    end

    -- what could go wrong around it, at one size
    screen(1280, 800, "small")
    for _, pad in ipairs({ true, false }) do
        local at = pad and "the controller, " or "the mouse, "
        -- two saved servers on one address: Remove takes the one it names
        open(40, pad)
        local twin = Server.new()
        copy(DB[20], twin, SF); twin.Name = "The twin"
        addServerToAccountList(twin); mpui:refreshList(); fr()
        goTo((rowOf("server", "The twin"))); use("del")
        for _, h in ipairs(jw._hits) do if h.id == "join:tab:public" then h.fn(); break end end   -- (a click on the other tab while it asks)
        check("A9 " .. at .. "a click on Public under Remove's question does nothing", jw.tab == "saved" and jw.confirm ~= nil, jw.tab)
        yes()
        check("A9 " .. at .. "two servers on one address, the second removed: that one goes, the first keeps its account",
              not rowOf("server", "The twin") and rowOf("server", "Saved 20") ~= nil and rowOf("account", "Saved 20") ~= nil, #DB)
        land(at .. "... and a row in sight is picked", "server")
        -- streamer mode on
        STREAMER = true
        jw:setTab("public"); loaded(); fr()
        goTo(jw._rows[45]); use("fav")
        land(at .. "Streamer mode on, saved from Public", "server", "Public 45")
        check("A9 " .. at .. "... and Streamer mode still on", STREAMER)
        STREAMER = false
        -- a server with a password, saved from Public: its question first
        PUBLIC[50].PasswordProtected = true
        jw:setTab("public"); fr()
        goTo(jw._rows[50]); use("fav")
        check("A9 " .. at .. "a server with a password asks for it first", jw.confirm == "srvpwd" and jw.tab == "public", jw.confirm)
        jw.field:setText("pw"); fr(); use("confirm:yes")
        land(at .. "... and saved then, its row in Saved", "server", "Public 50")
        PUBLIC[50].PasswordProtected = false
        PUBLIC[50].ServerPassword = ""
        -- the public list read anew as Join opens again: empty first, then its rows, the pick far down
        jw:setTab("public"); fr()
        goTo(jw._rows[31])
        MM.showView("main"); nowMs = nowMs + 120000; MM.showView("join"); fr()
        check("A9 " .. at .. "the public list being read: no rows", #jw._rows == 0, #jw._rows)
        fr(); loaded(); fr()
        if pad then land(at .. "its rows in: the last pick", "public", "Public 31") end
        -- the game sorts it again under him, right after Forget
        jw:setTab("saved"); jw:setTab("public"); fr()
        goTo((rowOf("public", "Public 45"))); use("fav"); jw:setConfirm(false); fr()
        use("fav"); yes()
        PUBLIC[45].Ping, mpui.sortType = "5", "ping"; resort()
        check("A9 " .. at .. "(sorted by the game, the row moved)", select(2, rowOf("public", "Public 45")) == 1, select(2, rowOf("public", "Public 45")))
        if pad then land(at .. "sorted under him after Forget: the hand goes with its row", "public", "Public 45") end
        PUBLIC[45].Ping, mpui.sortType = "-1", "player"; resort()
        -- the pick typed out of sight in Find
        goTo((rowOf("public", "Public 31")))
        jw.find:setText("Public 5"); jw:findChanged(); resort()
        check("A9 " .. at .. "Find: the pick out of the list, the first one left picked", not rowOf("public", "Public 31") and jw:selectedRow() == jw._rows[1] and #jw._rows == 11, where())
        if pad then land(at .. "... the hand on it", "public", "Public 5") end
        jw.find:setText(""); jw:findChanged(); resort()
        -- a new account that connects at once, and back again
        goTo((rowOf("public", "Public 40"))); use("connect")
        jw.fUser:setText("rosa"); jw.fPwd:setText("pw"); fr()
        use("save")
        check("A9 " .. at .. "a new account's Connect goes to the game", MM.view == "connect", MM.view)
        cts:setVisible(false); MM.showView("join"); fr(); fr()
        land(at .. "back from a connection: a row in sight", "public")
    end

    for k in pairs(_G) do if GLOBALS[k] == nil then _G[k] = nil end end
    for k, v in pairs(GLOBALS) do _G[k] = v end
    m.multiplayer, LAY = mpWas, layWas
    MM.view, MM.forceGamepad = "main", nil
    CORE.screenW, CORE.screenH = 1280, 800
    ZeD.applyTheme("dark", "orange", "small")
end

-- ============================================================================
-- A10: HOST OUTSIDE STEAM, a question open over the account's name (QA's F10, its second read, Dec 24 2026). Delete player
-- deletes the player named in that field as Yes is pressed, so under a question the field can't be clicked, reached or
-- typed in. The pad keyboard is ZeD's own (ZeD_Keyboard.lua); its keys come to whichever field has the caret, as the game's.
-- ============================================================================
do
    local steam, padFocus = STEAM, updateJoypadFocus
    STEAM = false
    ISTextEntryBox.setMultipleLine = ISTextEntryBox.setMultipleLine or function() end      -- (how MM.entryUnder knows a field)
    ISTextEntryBox.isMasked, ISTextEntryBox.isMultipleLine = function(e) return e.masked == true end, function() return false end
    queueCharEvent = function(ch) local e = MM.root.hostWin.account; if e:isFocused() then e:setText(e:getText() .. ch); e.onTextChange() end end
    queueKeyEvent = function() end
    updateJoypadFocus = function(jd) if jd.focus and jd.focus.onGainJoypadFocus then jd.focus:onGainJoypadFocus(jd) end end
    require "ZeD/ZeD_Keyboard"
    local KB = ZeD.Keyboard
    ZeD_Keyboard.layout = function() end                    -- (its picture is not this test's)
    OnScreenKeyboard = { Show = function(pn, e, jd)         -- (as Overrides/Prompts.lua)
        local kb = KB.get()
        kb.prevFocus = jd.focus
        kb:show(pn, e, jd)
        jd.focus = kb; updateJoypadFocus(jd)
        return kb
    end }
    local hw = ZeD_MMHost:new()
    hw:initialise(); hw:instantiate()
    hw.zedOffNote = function() return nil end
    MM.root.hostWin, MM.view = hw, "host"
    local name, done = "jan", nil
    coop.uiStatus, coop.accountNameEntry = "idle", { getText = function() return name end, setText = function(_, t) name = t end }
    coop.onSoftResetStep2 = function(_, b) if b.internal == "YES" then done = "reset" end end
    coop.onDeleteWorldStep2 = function(_, b) if b.internal == "YES" then done = "world" end end
    coop.onDeletePlayerStep2 = function(c, b) if b.internal == "YES" then done = "player " .. c.accountNameEntry:getText() end end
    coop.softResetButton, coop.deleteWorldButton, coop.deletePlayerButton = { enable = true }, { enable = true }, { enable = true }
    local field = hw.account
    field.javaObject.onTextChange = function() field.onTextChange() end
    local function frame() DRAWN = {}; hw:prerender(); hw:render(); return hw.focusId end
    -- a press of the mouse in the middle of the field: the desk's glass lets it through to a field that MM.entryUnder
    -- names, and the game's text box takes the caret itself; then ZeD's own box there answers
    local function mouse()
        local x, y = field:getAbsoluteX() + field.width / 2, field:getAbsoluteY() + field.height / 2
        if MM.entryUnder(x, y) == field then field:focus() end
        for i = #hw._hits, 1, -1 do
            local h = hw._hits[i]
            if x >= h.x and x < h.x + h.w and y >= h.y and y < h.y + h.h then if h.fn and not h.disabled then h.fn() end; break end
        end
        return field:isFocused()
    end
    local pad = { id = 0, player = 0 }
    for _, q in ipairs({ { "reset", "reset", "reset", "Soft reset" }, { "delWorld", "deleteWorld", "world", "Delete world" }, { "delPlayer", "deletePlayer", "player jan", "Delete player" } }) do
        local at = "A10 Host, " .. q[4] .. ": "
        for _, by in ipairs({ "the controller", "the mouse" }) do
            PAD, pad.focus = by == "the controller" and pad or nil, m
            name, done = "jan", nil
            hw:onShow()
            draw(hw, at .. by)
            check(at .. by .. ", before it the field takes the caret", mouse())     -- (and it is still there as the question opens)
            hw.focusId = by == "the controller" and q[1] or nil
            stop(hw, q[1]).fn()
            draw(hw, at .. by .. ", asked")
            check(at .. by .. ", asked: the caret is out of the account", hw.confirm == q[2] and not field:isFocused(), hw.confirm)
            check(at .. by .. ", asked: a click in the account gives it no caret", not mouse())
            check(at .. by .. ", asked: no stop on the account", stop(hw, "account") == nil)
            if PAD then
                check(at .. "the hand on Cancel", hw.focusId == "confirm:no", hw.focusId)
                local out = nil
                for _, d in ipairs({ "up", "left", "up", "right", "down", "right", "up", "left", "left" }) do
                    MM.joyDir(m, d); frame()
                    if not string.find(tostring(hw.focusId), "^confirm:") then out = out or (d .. " to " .. tostring(hw.focusId)) end
                end
                MM.deskAt, MM.deskBack = nil, nil
                check(at .. "the D-pad stays with its answers", out == nil, out)
            end
            queueCharEvent("x")
            check(at .. by .. ", asked: nothing typed reaches the name", name == "jan", name)
            -- B, or Escape
            if PAD then MM.joyDown(m, Joypad.BButton) else hw:keyEscape() end
            frame()
            check(at .. by .. ", put away: nothing done, the hand back on its button", not hw.confirm and done == nil and (not PAD or hw.focusId == q[1]), hw.focusId)
            check(at .. by .. ", put away: the account takes a click and a stop again", stop(hw, "account") ~= nil and mouse())
            queueCharEvent("e")
            check(at .. by .. ", put away: and the keys", name == "jane", name)
            field:unfocus()
            -- Yes acts on what it asked
            name = "jan"; field:setText("jan")
            stop(hw, q[1]).fn(); frame(); mouse(); queueCharEvent("x")
            stop(hw, "confirm:yes").fn(); frame()
            check(at .. by .. ", Yes: what it asked about", done == q[3], done)
            field:unfocus()
        end
        -- the pad keyboard up on the account, and the mouse opens the question
        PAD, pad.focus = pad, m
        name, done = "jan", nil
        hw:onShow(); frame()
        hw.focusId = "account"; MM.joyDown(m, Joypad.AButton); frame()
        check(at .. "(the pad keyboard is up on the account)", KB.isVisible() and pad.focus == KB.instance and field:isFocused())
        KB.instance:typeChar("e")
        check(at .. "(and types into it)", name == "jane", name)
        stop(hw, q[1]).fn(); frame()
        check(at .. "asked with the keyboard up: it goes, and the caret with it", not KB.isVisible() and not field:isFocused())
        if KB.instance.textEntryBox then KB.instance:typeChar("x") end
        check(at .. "... nothing more is typed", name == "jane", name)
        check(at .. "... the controller back on the question, on Cancel", pad.focus == m and hw.focusId == "confirm:no", hw.focusId)
        MM.joyDown(m, Joypad.BButton); frame()
        check(at .. "... B: the hand back on the account", hw.focusId == "account" and stop(hw, "account") ~= nil, hw.focusId)
        MM.joyDown(m, Joypad.AButton); frame()
        check(at .. "... and A opens the keyboard on it again", KB.isVisible() and KB.instance.textEntryBox == field)
        KB.instance:accept(); frame()
    end
    -- a list of the server's settings open as the question comes
    PAD = nil
    hw:onShow(); frame()
    for _, h in ipairs(hw._hits) do if h.id == "host:settings" then h.fn() end end
    check("A10 Host: the settings' list open", MM.ctx.open == "host", MM.ctx.open)
    stop(hw, "delPlayer").fn(); frame()
    check("A10 Host: Delete player shuts it, and the account takes no click", MM.ctx.open == nil and not mouse(), MM.ctx.open)
    hw:setConfirm(false)
    MM.root.hostWin, MM.view, MM.popup = nil, "main", nil
    STEAM, updateJoypadFocus, OnScreenKeyboard, queueCharEvent, queueKeyEvent = steam, padFocus, nil, nil, nil
end

-- ============================================================================
-- A11: IN MEMORIAM, the controller's hand with nobody remembered, after the last one is deleted, and far down a long list (QA's
-- F7, its second read, Dec 24 2026). The reports are the real file's, kept in memory.
-- ============================================================================
do
    require "ZeD/ZeD_InMemoriam"
    require "ZeD/ZeD_MainMenuMemoriam"
    local IM, FILE = ZeD.InMemoriam, nil
    IM.io = {
        reader = function()
            if not FILE then return nil end
            local at = 0
            local lines = {}
            for l in string.gmatch(FILE, "([^\n]*)\n") do lines[#lines + 1] = l end
            return { readLine = function() at = at + 1; return lines[at] end, close = function() end }
        end,
        writer = function() return { write = function(_, t) FILE = t end, close = function() end } end,
    }
    local mw = ZeD_MMMemoriam:new()
    mw:initialise(); mw:instantiate()
    MM.root.memoriamWin = mw
    local function frame() DRAWN = {}; mw:prerender(); mw:render(); return mw.focusId end
    local function dead(n)
        FILE = nil; IM.reset()
        for i = n, 1, -1 do IM.add({ id = "r" .. i, name = "Survivor " .. i, prof = "Nurse", kills = i }) end
        mw.sel, mw.scroll = nil, 0
        MM.view = "main"; MM.showView("memoriam"); frame()
    end
    -- the picked row whole in sight; with the controller, the hand on it
    local function held(id)
        local L, st = mw._list, stop(mw, "row:" .. tostring(mw.sel))
        return mw.sel == id and st ~= nil and st.y >= L.y and st.y + st.h <= L.y + L.h and (not MM.gamepad() or mw.focusId == st.id)
    end
    local function where() return "picked " .. tostring(mw.sel) .. ", hand " .. tostring(mw.focusId) .. ", scroll " .. mw.scroll end
    -- to report i: the D-pad's last press, or the wheel and a click
    local function goTo(i)
        if MM.gamepad() then mw.focusId = "row:r" .. (i - 1); MM.joyDir(m, "down"); frame(); return end
        mw.scroll = (i - 1) * stop(mw, "row:r1").h; frame()
        for _, h in ipairs(mw._hits) do if h.id == "memoriam:row:r" .. i then h.fn() end end
        frame()
    end
    local function delete()
        if not MM.gamepad() then stop(mw, "delete").fn(); frame(); stop(mw, "confirm:yes").fn(); frame(); return end
        mw.focusId = "delete"; MM.joyDown(m, Joypad.AButton); frame()
        MM.joyDir(m, "right"); frame(); MM.joyDown(m, Joypad.AButton); frame()
    end
    MM.forceGamepad = true
    dead(0)
    draw(mw, "A11 In Memoriam, nobody")
    check("A11 In Memoriam, nobody remembered: Find has the hand", mw.focusId == "find" and stop(mw, "find") ~= nil, mw.focusId)
    for _, d in ipairs({ "left", "right", "down", "up" }) do
        dead(0)
        MM.joyDir(m, d)
        if not MM.deskAt then check("A11 In Memoriam, nobody remembered, " .. d .. ": a control is marked", stop(mw, frame() or "") ~= nil, mw.focusId) end
        MM.deskAt, MM.deskBack = nil, nil
    end
    MM.joyFocus(m)
    check("A11 In Memoriam, nobody remembered, the controller taken up again: Find", frame() == "find", mw.focusId)
    dead(1)
    check("A11 In Memoriam, one report: the hand on it", held("r1"), where())
    delete()
    check("A11 In Memoriam, the last one deleted: Find has the hand", IM.count() == 0 and mw.focusId == "find", mw.focusId)
    -- its report read, and closed
    dead(3)
    MM.joyDown(m, Joypad.AButton); frame()
    check("A11 In Memoriam, a report open: the hand on Close", mw.open == "r1" and mw.focusId == "close" and stop(mw, "close") ~= nil, mw.focusId)
    MM.joyDown(m, Joypad.BButton); frame()
    check("A11 In Memoriam, B: back on its row", mw.open == nil and held("r1"), where())
    -- a long list
    for _, pad in ipairs({ true, false }) do
        MM.forceGamepad = pad
        local at = "A11 In Memoriam, forty reports, " .. (pad and "the controller" or "the mouse") .. ": "
        dead(40)
        goTo(30); delete()
        check(at .. "one deleted far down, the next one in sight and picked", IM.count() == 39 and IM.get("r30") == nil and held("r31"), where())
        goTo(40); delete()
        check(at .. "the last in the list deleted, the one before it", IM.count() == 38 and IM.get("r40") == nil and held("r39"), where())
        -- words typed in Find under the question: the report asked about goes, and the first one left is picked
        goTo(20); stop(mw, "delete").fn(); frame()
        mw.find:setText("Survivor 3"); mw.find.onTextChange(); frame()
        stop(mw, "confirm:yes").fn(); frame()
        check(at .. "deleted with other words in Find", IM.count() == 37 and IM.get("r20") == nil and held("r3"), where())
    end
    MM.root.memoriamWin, MM.view, MM.forceGamepad = nil, "main", nil
end

-- ============================================================================
-- IN GAME: a hidden window never takes a press (the game runs update() on hidden
-- children too, and the in-game Options and Sandbox windows share MM.ctx)
-- ============================================================================
do
    m.inGame = true
    local hidden = ZeD_MMOptions:new(true)
    local shown = ZeD_MMOptions:new(true)
    hidden:setVisible(false)
    shown:setVisible(true)
    local fired = 0
    shown._hits = { { id = "apply", x = 0, y = 0, w = 200, h = 200, fn = function() fired = fired + 1 end } }
    hidden._hits = {}
    local mdown = false
    local oldDown, oldMX, oldMY = ZeD.MouseTick.down, getMouseX, getMouseY
    ZeD.MouseTick.down = function() return mdown end
    getMouseX = function() return 50 end
    getMouseY = function() return 50 end
    MM.ctx.open, MM.ctx.press, MM.ctx.wasDown, MM.ctx.hot = nil, nil, false, nil
    local function tick() hidden:update(); shown:update() end   -- (the hidden one first, as the game orders them)
    tick()
    mdown = true; tick()
    mdown = false; tick()
    check("in game: a press on the shown window fires though a hidden one updates first", fired == 1, fired)
    -- the other order too: the shown window first
    mdown = true; shown:update(); hidden:update()
    mdown = false; shown:update(); hidden:update()
    check("in game: a hidden window updating after leaves the press alone", fired == 2, fired)
    ZeD.MouseTick.down, getMouseX, getMouseY = oldDown, oldMX, oldMY
    m.inGame = false
end

-- ============================================================================
-- SAFE MODE: no desk, every screen the game's own
-- ============================================================================
MM.root = nil
MM.view = "main"
cts:setVisible(true)
fire("OnServerWorkshopItems", "Required", jlist({ "1" }))
check("safe mode: the game's Workshop items screen shows where the game puts it", ws:isVisible() and ws:getX() > -10000 and MM.view == "main")
ws:onButtonDisconnect()
bp:connect("10.0.0.5", "16261", "")
check("safe mode: the game's invite screen shows", bp:isVisible() and bp:getX() > -10000)
bp:onBackButton()
wsel:setVisible(true)
check("safe mode: the game's world select shows", wsel:isVisible() and MM.view == "main")

-- ============================================================================
-- the corkboard's heading (Nov 14 2026): "BETA 13A" is wider than the paper, so a hotfix shows its beta's number
-- ============================================================================
ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
if not (ZeD.PixelFonts and ZeD.PixelFonts["57"]) then dofile(ROOT .. "42/media/lua/client/ZeD/PixelFonts.lua") end
local realVer = MM.zedVersion
local function headRuns(v)
    MM.zedVersion = function() return v end
    MM._note = nil
    MM.drawNote({ drawRect = function() end }, { s = 1, ox = 0, oy = 0 }, false)
    local n, minX, maxX = 0, 999, -1
    for _, r in ipairs(MM._note or {}) do
        if r.y >= 17 and r.y < 24 then n = n + 1; minX = math.min(minX, r.x); maxX = math.max(maxX, r.x + r.w) end
    end
    return n, maxX - minX
end
local nA, wA = headRuns("0.3.0-beta13a")
local n13, w13 = headRuns("0.3.0-beta13")
check("note: a hotfix's heading too wide for the paper falls back to its beta's number", nA > 0 and nA == n13 and wA == w13, nA .. " runs " .. wA .. " px vs " .. n13 .. " " .. w13)
check("note: BETA 13 fits the paper (40 px)", n13 > 0 and w13 <= 40, w13)
local nR = headRuns("1.0.0")
check("note: a release reads V1.0", nR > 0)
MM.zedVersion = realVer
MM._note = nil

print("mainmenu_vanilla_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
