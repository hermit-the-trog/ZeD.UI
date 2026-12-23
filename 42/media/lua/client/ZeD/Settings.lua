-- ZeD-UI/42/media/lua/client/ZeD/Settings.lua
-- ============================================================================
-- MOD OPTIONS — client; every ZeD option is registered and applied here.
-- Registration happens at FILE LOAD TIME so options appear in the MODS tab
-- of the Options screen from the main menu (before any game starts).
-- Theme application happens at OnGameStart when the game world exists.
-- One thing to know before touching it: a combo is saved by its item's
-- POSITION, so a list only ever grows at the end (first section below).
--
-- The PZAPI.ModOptions calls used here (vanilla PZAPI/ModOptions.lua):
--   PZAPI.ModOptions:create(id, displayName) returns an options object
--   opts:addComboBox(id, name, tooltip) returns a combo box option
--   option:addItem(displayName, isSelected) — colon call, two args
--   option:getValue() returns integer index (1-based)
-- ============================================================================

require "PZAPI/ModOptions"
require "ZeD/Tokens"
require "ZeD/Tr"
require "ZeD/ZeD_OptionLines"   -- (first: this file reads ModOptions.ini below, and that one mends it)

ZeD = ZeD or {}

-- ---------------------------------------------------------------------------
-- INDEX <-> KEY MAPPING
-- A combo is saved in ModOptions.ini as its item's position, so a list only ever
-- grows at the END: an item inserted or moved earlier would change what every
-- player's saved choice means.
-- ---------------------------------------------------------------------------
-- (every label below is a translation key: ZeD.tr turns it into the player's language where the
-- item is added; the order of the items is what a saved choice means, so it never changes)
local baseKeys   = {"dark", "light", "hicon"}
local baseLabels = {"UI_ZeD_Settings_Dark", "UI_ZeD_Settings_Light", "UI_ZeD_Settings_HighContrast"}

local accentKeys   = {"red", "orange", "yellow", "green", "blue", "teal", "purple", "pink", "mono"}
local accentLabels = {"ContextMenu_Red", "ContextMenu_Orange", "ContextMenu_Yellow", "ContextMenu_Green", "ContextMenu_Blue",
                      "UI_ZeD_Accent_Teal", "ContextMenu_Purple", "ContextMenu_Pink", "IGUI_None"}

local sizeKeys   = {"small", "large"}
local sizeLabels = {"UI_optionscreen_Small", "UI_optionscreen_Large"}

-- UI scale: Auto fits the screen (1x at 1080p, 2x at 4K,
-- nudged by the engine font-size option); the fixed steps override it.
local scaleKeys   = {"auto", 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0}
-- (no "%" in labels: ModOptions runs every label through getText, which chokes on it; the steps are
-- numbers, not words, so only Auto is a key)
local scaleLabels = {"UI_ZeD_Settings_ScaleAuto", "0.5x", "0.75x", "1x", "1.25x", "1.5x", "1.75x", "2x"}

-- Gamepad glyph display — which set of button pictures ZeD draws
-- (ZeD_PadGlyphs.lua). "Auto" follows the game's
-- controller button style (the game switches it to PlayStation by itself on
-- a PlayStation pad); an explicit set forces that one; "Keyboard/mouse" and
-- "Off" draw the buttons as lettered boxes instead of pictures.
-- (Deck sits mid-list, against the grow-at-the-end rule: that was safe only
-- because nothing had shipped reading this option yet, so a stored index
-- that moved changed nothing a player saw. Never move an item again.)
local glyphKeys   = {"auto", "xbox", "ps", "deck", "nintendo", "kbm", "off"}
local glyphLabels = {"UI_ZeD_Settings_Auto", "UI_optionscreen_ControllerButtonStyle1", "UI_optionscreen_ControllerButtonStyle2", "UI_optionscreen_ControllerButtonStyle3", "Nintendo", "UI_ZeD_Settings_KeyboardMouse", "UI_Off"}   -- (Nintendo: a name, as is)

-- Input-mode lock — overrides InputModeDetector's auto detection.
-- "Auto" lets the detector decide from live input; "KBM" and "Gamepad" lock
-- the mode regardless of what's happening with sticks/keys.
local inputLockKeys   = {"auto", "kbm", "gamepad"}
local inputLockLabels = {"UI_ZeD_Settings_Auto", "UI_ZeD_Settings_KeyboardMouse", "UI_ZeD_Settings_Gamepad"}

-- The lists below are filled through this, not with a loop each: with -debug the game's compiler takes 200 locals for a
-- whole file, a loop's five included even after it ends, and on Dec 22 2026 this file went over and did not load
-- (tools/qa/debug_locals_sim.lua counts them).
local function each(list, fn) for i, v in ipairs(list) do fn(i, v) end end

local function keyToIndex(keys, key)
    for i, k in ipairs(keys) do
        if k == key then return i end
    end
    return 1
end

-- The two window-accent combos carry one more item after the colours: "Same as
-- Accent color", which means no override of their own. It is last, so saved
-- indices keep their meaning. Its key is nil.
local accentFollowIdx = #accentKeys + 1
local function windowAccentIndex(key)
    for i, k in ipairs(accentKeys) do
        if k == key then return i end
    end
    return accentFollowIdx
end

-- ModOptions.ini written now: vanilla re-reads it every time it builds the
-- options screen, so a change made in game that is not saved is lost at the
-- main menu and for the next character.
local function saveModOptions()
    if PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.save then
        pcall(PZAPI.ModOptions.save, PZAPI.ModOptions)
    end
end

-- Shared with the window box menu, the controller's wheels and ZeD setup
ZeD.Settings = ZeD.Settings or {}
ZeD.Settings.baseKeys      = baseKeys
ZeD.Settings.accentKeys    = accentKeys
ZeD.Settings.sizeKeys      = sizeKeys
ZeD.Settings.glyphKeys     = glyphKeys
ZeD.Settings.inputLockKeys = inputLockKeys
-- (the labels too, for the controller's ZeD wheel on Select: ZeD_DpadWheels.lua)
ZeD.Settings.baseLabels    = baseLabels
ZeD.Settings.accentLabels  = accentLabels
ZeD.Settings.sizeLabels    = sizeLabels
ZeD.Settings.scaleKeys     = scaleKeys
ZeD.Settings.scaleLabels   = scaleLabels
ZeD.Settings.save          = function() saveModOptions() end

-- Forward-declare combo box locals so syncToModOptions() can capture them
-- (Lua locals are only visible after their declaration line)
local baseTheme, accentColor, textSize
-- gamepad options: glyphDisplay chooses button-prompt artwork;
-- inputModeLock overrides the InputModeDetector auto-detection.
local glyphDisplay, inputModeLock

-- The character's own copy of the theme in its modData. It follows the mod
-- options and is never read back over them: the options are the one source for
-- the base theme, the accent and the text size.
local function copyThemeToCharacter()
    local player = getSpecificPlayer(0)
    if not player then return end
    local md = player:getModData()
    md.ZeD_Theme = md.ZeD_Theme or {}
    md.ZeD_Theme.base   = ZeD.currentBase
    md.ZeD_Theme.accent = ZeD.currentAccent
    md.ZeD_Theme.size   = ZeD.currentSize
    -- (the first player follows the options: a pick of their own from a time as player 2 to 4 is not theirs now,
    -- PlayerTheme.lua)
    md.ZeD_Theme.own    = nil
end

--- Sync current theme state back to ModOptions combo boxes (the window box
--- menu and the Select wheel call it after they change the theme)
function ZeD.Settings.syncToModOptions()
    if not baseTheme then return end
    baseTheme:setValue(keyToIndex(baseKeys, ZeD.currentBase))
    accentColor:setValue(keyToIndex(accentKeys, ZeD.currentAccent))
    textSize:setValue(keyToIndex(sizeKeys, ZeD.currentSize))
    copyThemeToCharacter()
    saveModOptions()
end

-- ---------------------------------------------------------------------------
-- REGISTER AT FILE LOAD TIME (so MODS tab shows our options)
-- ---------------------------------------------------------------------------
local opts = PZAPI.ModOptions:create("ZeD_UI", "ZeD-GUI")

-- ----- BASE THEME -----
baseTheme = opts:addComboBox("baseTheme", ZeD.tr("UI_ZeD_Settings_BaseTheme"),
    ZeD.tr("UI_ZeD_Settings_BaseThemeTip"))
each(baseLabels, function(i, label)
    baseTheme:addItem(ZeD.tr(label), baseKeys[i] == "dark")  -- default: dark
end)

-- ----- ACCENT COLOR -----
accentColor = opts:addComboBox("accentColor", ZeD.tr("UI_ZeD_Settings_AccentColor"),
    ZeD.tr("UI_ZeD_Settings_AccentColorTip"))
each(accentLabels, function(i, label)
    accentColor:addItem(ZeD.tr(label), accentKeys[i] == ZeD.DEFAULT_ACCENT)  -- default: PZ Teal
end)

-- ----- TEXT SIZE -----
textSize = opts:addComboBox("textSize", ZeD.tr("UI_ZeD_Settings_TextSize"),
    ZeD.tr("UI_ZeD_Settings_TextSizeTip"))
-- Default: Large on a screen under 1080 tall (the Deck, 720p), Small above. Only a default: a saved pick wins. (KISS #12)
local defaultSizeKey = "small"
do
    local okH, _, screenH = pcall(function() return ZeD.Scale.screenSize() end)
    if okH and type(screenH) == "number" and screenH < ZeD.Scale.BASE_H then defaultSizeKey = "large" end
end
each(sizeLabels, function(i, label)
    textSize:addItem(ZeD.tr(label), sizeKeys[i] == defaultSizeKey)  -- default: by screen height (KISS #12)
end)
ZeD.Settings.defaultSizeKey = defaultSizeKey

-- ----- STATUS COLORS -----
-- Good, warning and bad everywhere (condition and health bars, their readings, checks and crosses): each theme's
-- green, yellow and red, or a blue, yellow and orange set that stays apart for every kind of color blindness
-- (ZeD.StatusColors in Tokens.lua; punch list 144). Applied with the theme (applyFromOptions, below).
local statusKeys = { "standard", "cb" }
local statusColors = opts:addComboBox("statusColors", ZeD.tr("UI_ZeD_Settings_StatusColors"), ZeD.tr("UI_ZeD_Settings_StatusColorsTip"))
statusColors:addItem(ZeD.tr("UI_ZeD_Settings_StatusStandard"), true)   -- default
statusColors:addItem(ZeD.tr("UI_ZeD_Settings_StatusColorBlind"), false)
ZeD.Settings.statusColorsOption = statusColors
ZeD.Settings.statusKeys = statusKeys

-- ----- UI SCALE -----
local uiScale = opts:addComboBox("uiScale", ZeD.tr("UI_ZeD_Settings_UiScale"),
    ZeD.tr("UI_ZeD_Settings_UiScaleTip"))
each(scaleLabels, function(i, label)
    uiScale:addItem((i == 1) and ZeD.tr(label) or label, i == 1)  -- default: Auto (the other steps are numbers)
end)
--- The UI scale applied (also ZeD.Settings.applyScale). idx: the item just picked (vanilla hands the new
--- index to onChange; the stored value is only updated at Apply). Without it, the stored value is used.
local function applyScale(idx)
    local v = scaleKeys[tonumber(idx) or uiScale:getValue() or 1]
    if ZeD.Scale then
        ZeD.Scale.userScale = (type(v) == "number") and v or nil
        ZeD.Scale.refresh()   -- the Scale tick hook re-applies the theme and reopens the windows
        -- (beast W36) OnTick stops while paused, so the re-theme runs now; the windows still reopen on resume
        if ZeD.Scale.applyRootNow then pcall(ZeD.Scale.applyRootNow) end
    end
end
-- (onChange and onChangeApply both get the option, then the new index)
uiScale.onChange = function(_, sel) applyScale(sel) end
uiScale.onChangeApply = function(_, sel) applyScale(sel) end
ZeD.Settings.applyScale = applyScale
ZeD.Settings.uiScaleOption = uiScale   -- the QA scripts (ZeDUI/tools/qa) and the controller's wheel drive it like the options screen
--- The UI scale cap (the rules: ZeD.Scale.fitCap in shared/ZeD/Scale.lua): true when item i of
--- control c is UI scale's fixed step above what fits this screen. ZeD setup's slider, the Mods page's
--- drop-down and the controller's wheel dim such a step and take no pick of it. c: the option or its element.
function ZeD.Settings.scaleStepOff(c, i)
    if c == nil or not (c == uiScale or c == uiScale.element) then return false end
    local v = scaleKeys[tonumber(i) or 0]
    local Sc = ZeD.Scale
    if Sc and Sc.stepRetired and Sc.stepRetired(v) then return true end   -- 0.5x, not offered in the beta
    return (Sc and Sc.stepTooBig and Sc.stepTooBig(v)) or false
end
--- True when item i is a retired step (0.5x): the controller's wheel leaves it out; the slider dims it.
function ZeD.Settings.scaleStepRetired(i)
    local Sc = ZeD.Scale
    return (Sc and Sc.stepRetired and Sc.stepRetired(scaleKeys[tonumber(i) or 0])) or false
end
--- The help line's words while some steps are off: "2x and up: too big for this screen." (nil when none are)
function ZeD.Settings.scaleTooBigHelp()
    for i = 2, #scaleKeys do
        if ZeD.Scale and ZeD.Scale.stepTooBig and ZeD.Scale.stepTooBig(scaleKeys[i]) then
            return ZeD.tr("UI_ZeD_Settings_ScaleTooBigFrom", scaleLabels[i])
        end
    end
    return nil
end

-- ----- MOODLES -----
-- Where vanilla's moodles sit — an option because each placement suits a
-- different player; they are drawn as vanilla draws them in all
-- three (ZeD_Moodles.lua reads this option every frame, so a change applies
-- at once). A display preference: lives in the mod options, not in the save.
local moodleLabels = {"UI_ZeD_Settings_MoodlesRight", "UI_ZeD_Settings_MoodlesLeft", "UI_ZeD_Settings_MoodlesBottom"}
local moodlePlace = opts:addComboBox("moodlePlace", ZeD.tr("UI_ZeD_Settings_Moodles"),
    ZeD.tr("UI_ZeD_Settings_MoodlesTip"))
each(moodleLabels, function(i, label)
    moodlePlace:addItem(ZeD.tr(label), i == 1)  -- default: right, under the watch
end)
ZeD.Settings.moodlePlaceOption = moodlePlace
ZeD.Settings.moodleLabels = moodleLabels

-- ----- EQUIPPED VIEW -----
-- The Equip tab's two views; the toggle in its Equipped heading sets this
-- too, so the choice is remembered across saves (EquipDoll.lua reads it).
local equipView = opts:addComboBox("equipView", ZeD.tr("UI_ZeD_Settings_EquipView"),
    ZeD.tr("UI_ZeD_Settings_EquipViewTip"))
equipView:addItem(ZeD.tr("UI_ZeD_Settings_ViewList"), true)  -- default: the list
equipView:addItem(ZeD.tr("UI_ZeD_Settings_ViewDoll"), false)
ZeD.Settings.equipViewOption = equipView

-- ----- THE OTHER VIEW CHOICES: all lists or all grids for the most used
-- menus -----
-- The inventory's view for every container that hasn't one of its own (each
-- column's view button still sets one container; InventoryRenderer).
local invView = opts:addComboBox("inventoryView", ZeD.tr("UI_ZeD_Settings_Inventory"),
    ZeD.tr("UI_ZeD_Settings_InventoryTip"))
invView:addItem(ZeD.tr("UI_ZeD_Settings_ViewList"), true)   -- default: the list
invView:addItem(ZeD.tr("UI_ZeD_Settings_ViewGrid"), false)
ZeD.Settings.inventoryViewOption = invView
-- Nearby loot in the World window: a column per container picked (the default, as before), or One list, everything in
-- reach together under a round box at the top of the container strip (NearbyLoot.lua; the director, Dec 8 2026).
local nearbyLoot = opts:addComboBox("nearbyLoot", ZeD.tr("UI_ZeD_Settings_NearbyLoot"), ZeD.tr("UI_ZeD_Settings_NearbyLootTip"))
nearbyLoot:addItem(ZeD.tr("UI_ZeD_Settings_NearbyCols"), true)   -- default: columns
nearbyLoot:addItem(ZeD.tr("UI_ZeD_Settings_NearbyList"), false)
ZeD.Settings.nearbyLootOption = nearbyLoot
-- (1.1, the director, Dec 10 2026: "finish up nearby loot, make a toggle switch for it, and a keybind") A key that
-- flips Nearby loot between Columns and One list, set on ZeD setup under it (no key at first: the player picks one,
-- so it takes no other mod's key), and the same switch in the Character and World windows' menu (ZeD_WindowMenu).
local nearbyKey = opts:addKeyBind("nearbyLootKey", ZeD.tr("UI_ZeD_Settings_NearbyLootKey"), 0, ZeD.tr("UI_ZeD_Settings_NearbyLootKeyTip"))
ZeD.Settings.nearbyLootKeyOption = nearbyKey
--- Nearby loot to One list (true) or Columns (false); the World windows follow at once (ZeD_WorldWindow.nearbyChanged).
function ZeD.Settings.setNearbyLoot(oneList)
    local o = ZeD.Settings.nearbyLootOption
    if not o then return end
    o:setValue(oneList and 2 or 1)
    saveModOptions()
    if ZeD_WorldWindow and ZeD_WorldWindow.nearbyChanged then pcall(ZeD_WorldWindow.nearbyChanged, oneList) end
end
--- True while Nearby loot is One list (the setting itself; Lite aside).
function ZeD.Settings.nearbyLootList()
    local o = ZeD.Settings.nearbyLootOption
    local ok, v = pcall(function() return o and o:getValue() end)
    return ok and v == 2
end
--- The key's press: the other of the two (Proximity Inventory's key as well: ModSupport/ProximityInventory.lua).
function ZeD.Settings.flipNearbyLoot()
    local S = ZeD.Settings
    if S.lite and S.lite() then return end   -- (Lite has no one list)
    local pl = getSpecificPlayer and getSpecificPlayer(0)
    if not pl then return end
    local on = not S.nearbyLootList()
    S.setNearbyLoot(on)
    -- (said over his head, as the game says a switch it flips; the World window, if open, shows it too)
    if HaloTextHelper and HaloTextHelper.addText then
        pcall(HaloTextHelper.addText, pl, ZeD.tr("UI_ZeD_Settings_NearbyLoot") .. ": " .. ZeD.tr(on and "UI_ZeD_Settings_NearbyList" or "UI_ZeD_Settings_NearbyCols"))
    end
end
if Events and Events.OnKeyPressed then
    Events.OnKeyPressed.Add(function(key)
        local ok, k = pcall(function() return nearbyKey:getValue() end)
        k = ok and tonumber(k) or 0
        if k ~= 0 and key == k then ZeD.Settings.flipNearbyLoot() end
    end)
end
-- The right-click menu: the strip of icons, or a list of words (ZeD_ContextList).
local ctxStyle = opts:addComboBox("contextStyle", ZeD.tr("UI_ZeD_Settings_ContextMenu"),
    ZeD.tr("UI_ZeD_Settings_ContextMenuTip"))
-- The order is unchanged (a saved 1 is still the strip, 2 the list); only the default moved to
-- the word list for new players, and the strip stays a choice in ZeD setup (KISS #7).
ctxStyle:addItem(ZeD.tr("UI_ZeD_Settings_ContextStrip"), false)
ctxStyle:addItem(ZeD.tr("UI_ZeD_Settings_ViewList"), true)   -- default: the list (KISS #7)
ZeD.Settings.contextStyleOption = ctxStyle
-- The right-click menu on an item opens on its best guess (ZeD_MenuGuess.lua): Eat when hungry, the container just
-- moved into, the last pick on that kind of item, its main use. Item 1 Off, item 2 On (an on/off row); On is the
-- default, Lite too (it changes no look). (smart menu, the director, Nov 24 2026)
local menuGuess = opts:addComboBox("menuGuess", ZeD.tr("UI_ZeD_Settings_MenuGuess"), ZeD.tr("UI_ZeD_Settings_MenuGuessTip"))
menuGuess:addItem(getText("UI_Off"), false)
menuGuess:addItem(getText("UI_On"), true)   -- default
ZeD.Settings.menuGuessOption = menuGuess
-- What you wear and hold: in their own group at the top of the inventory list (the default), or only on the
-- Equipment tab, with one line at the list's end that opens the tab (InventoryRenderer, ContainerControls; KISS #11).
local wornList = opts:addComboBox("wornInList", ZeD.tr("UI_ZeD_Settings_WornList"),
    ZeD.tr("UI_ZeD_Settings_WornListTip"))
wornList:addItem(ZeD.tr("UI_ZeD_Settings_WornListTop"), true)   -- default: a group at the top of the list
wornList:addItem(ZeD.tr("UI_ZeD_Settings_WornListTab"), false)
ZeD.Settings.wornListOption = wornList
--- True when worn and held things are listed in the inventory list (the choice's first item, the default; true too
--- before the option exists). (KISS #11)
function ZeD.Settings.wornInList()
    local o = ZeD.Settings.wornListOption
    local ok, v = pcall(function() return o and o:getValue() end)
    return not (ok and v == 2)
end
-- The watch you wear: a small one on the belt, outside the hand of its wrist
-- (WatchMini.lua; its face pops the full watch up), or the full watch in the
-- top right corner as before. No watch worn: the tape deck keys stay in the corner.
local watchPlace = opts:addComboBox("watchPlace", ZeD.tr("UI_ZeD_Settings_Watch"),
    ZeD.tr("UI_ZeD_Settings_WatchTip"))
watchPlace:addItem(ZeD.tr("UI_ZeD_Settings_WatchBelt"), true)   -- default
watchPlace:addItem(ZeD.tr("UI_ZeD_Settings_WatchCorner"), false)
ZeD.Settings.watchPlaceOption = watchPlace

-- ----- ACTION BAR -----
-- The bar over the character's head while an action runs (ZeD_ActionBar.lua reads this
-- every frame, so a change applies at once). Detailed is the default (its
-- translation key still reads "Verbose", the row's old name).
local actionBar = opts:addComboBox("actionBar", ZeD.tr("UI_ZeD_Settings_ActionBar"),
    ZeD.tr("UI_ZeD_Settings_ActionBarTip"))
actionBar:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarVerbose"), true)   -- default
actionBar:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.actionBarOption = actionBar

-- ----- CHARACTER WINDOW ACCENT -----
-- Default: the same as the Accent color above (the last item, so saved indices keep their meaning).
local charAccent = opts:addComboBox("charAccent", ZeD.tr("UI_ZeD_Settings_CharAccent"),
    ZeD.tr("UI_ZeD_Settings_CharAccentTip"))
each(accentLabels, function(i, label)
    charAccent:addItem(ZeD.tr(label), false)
end)
charAccent:addItem(ZeD.tr("UI_ZeD_Settings_SameAsAccent"), true)

-- ----- WORLD WINDOW ACCENT -----
local worldAccent = opts:addComboBox("worldAccent", ZeD.tr("UI_ZeD_Settings_WorldAccent"),
    ZeD.tr("UI_ZeD_Settings_WorldAccentTip"))
each(accentLabels, function(i, label)
    worldAccent:addItem(ZeD.tr(label), false)
end)
worldAccent:addItem(ZeD.tr("UI_ZeD_Settings_SameAsAccent"), true)

-- ----- GLYPH DISPLAY -----
-- Sets which button-prompt artwork is used in footer prompt strips.
-- Auto follows the connected controller; explicit choices override.
-- ZeD_PadGlyphs reads the picked set every draw (glyphKey, below).
glyphDisplay = opts:addComboBox("glyphDisplay", ZeD.tr("UI_ZeD_Settings_Glyphs"),
    ZeD.tr("UI_ZeD_Settings_GlyphsTip"))
each(glyphLabels, function(i, label)
    glyphDisplay:addItem(ZeD.tr(label), glyphKeys[i] == "auto")  -- default: auto
end)
--- glyphKey(): the picked set's key, live while the options screen is open (ZeD_PadGlyphs reads it every draw)
ZeD.Settings.glyphOption = glyphDisplay
ZeD.Settings.glyphKey = function()
    local el = glyphDisplay.element
    return glyphKeys[(el and el.selected) or glyphDisplay:getValue() or 1] or "auto"
end

-- ----- INPUT MODE LOCK -----
-- Overrides InputModeDetector's auto-detection. Useful when the detector
-- is misbehaving on a weird controller or when the player wants to pin
-- the UI to one mode. Wired directly to ZeD.Input.Detector.setLockedMode.
inputModeLock = opts:addComboBox("inputModeLock", ZeD.tr("UI_ZeD_Settings_InputLock"),
    ZeD.tr("UI_ZeD_Settings_InputLockTip"))
each(inputLockLabels, function(i, label)
    inputModeLock:addItem(ZeD.tr(label), inputLockKeys[i] == "auto")  -- default: auto
end)

-- ----- SAFE MODE: if ZeD ever fails to open, a bad day is a setting flip
-- rather than a hotfix -----
-- On hands the game back to its own interface (SafeMode.lua reads this at most
-- every half second, so a change applies at once); ZeD also steps aside by itself
-- for a session when it hits an error that keeps repeating.
local safeMode = opts:addComboBox("safeMode", ZeD.tr("UI_ZeD_Settings_SafeMode"),
    ZeD.tr("UI_ZeD_Settings_SafeModeTip"))
safeMode:addItem(getText("UI_Off"), true)   -- default
safeMode:addItem(ZeD.tr("UI_ZeD_Settings_SafeModeOn"), false)
ZeD.Settings.safeModeOption = safeMode

-- ----- TEST LANGUAGE -----
-- For checking layouts: ZeD.tr (shared/ZeD/Tr.lua) returns every ZeD phrase about 40%
-- longer, accented and in brackets, so clipped or overlapping text shows without a real
-- translation. Tr.lua reads this at most every half second. It went in at the end of the
-- list, where every new option goes: a combo is saved as its item's position.
local testLanguage = opts:addComboBox("testLanguage", ZeD.tr("UI_ZeD_Settings_TestLanguage"),
    "UI_ZeD_Settings_TestLanguageTip")   -- the key: the options screen reads it through getText (its text has a % sign, which a second getText of the translated words would choke on)
testLanguage:addItem(getText("UI_Off"), true)   -- default
testLanguage:addItem(getText("UI_On"), false)
ZeD.Settings.testLanguageOption = testLanguage

-- ----- PUT THINGS BACK (ZeD_PutBack.lua) -----
-- After an action, what it took out of a bag, a container in reach or off the floor
-- goes back there, and the hands as they were, by the game's own moves. Off for a
-- new player.
local putBack = opts:addComboBox("putBack", ZeD.tr("UI_ZeD_Settings_PutBack"), ZeD.tr("UI_ZeD_Settings_PutBackTip"))
putBack:addItem(getText("UI_Off"), true)   -- default
putBack:addItem(getText("UI_On"), false)
ZeD.Settings.putBackOption = putBack
ZeD.Settings.putBackOn = function() return (putBack:getValue() or 1) == 2 end

-- ----- MESSAGES (ZeD_Messages.lua) -----
-- Another mod's note (one OK) is kept in the Messages window instead of covering the game,
-- and a toast says it came. Both off for a new player: every addition starts
-- off (the Vanilla preset below).
-- (item 1 Off, item 2 On: ZeD setup's on/off switch and the saved values read them so)
local msgCatch = opts:addComboBox("messagesCatch", ZeD.tr("UI_ZeD_Settings_MsgCatch"), ZeD.tr("UI_ZeD_Settings_MsgCatchTip"))
msgCatch:addItem(getText("UI_Off"), true)   -- default
msgCatch:addItem(getText("UI_On"), false)
ZeD.Settings.messagesCatchOption = msgCatch
ZeD.Settings.messagesCatchOn = function() return (msgCatch:getValue() or 1) == 2 end
local msgToast = opts:addComboBox("messagesToast", ZeD.tr("UI_ZeD_Settings_MsgToast"), ZeD.tr("UI_ZeD_Settings_MsgToastTip"))
msgToast:addItem(getText("UI_Off"), true)   -- default
msgToast:addItem(getText("UI_On"), false)
ZeD.Settings.messagesToastOption = msgToast
ZeD.Settings.messagesToastOn = function() return (msgToast:getValue() or 1) == 2 end
-- the game's overhead notes ("Too heavy", "Can't reach") in ZeD's bubble and the Messages log
-- (ZeD_HaloText.lua). An addition like the others: off for a vanilla run, on in Vanilla Plus and Access.
local haloBubble = opts:addComboBox("haloBubble", ZeD.tr("UI_ZeD_Settings_HaloBubble"), ZeD.tr("UI_ZeD_Settings_HaloBubbleTip"))
haloBubble:addItem(getText("UI_Off"), true)   -- default
haloBubble:addItem(getText("UI_On"), false)
ZeD.Settings.haloBubbleOption = haloBubble
ZeD.Settings.haloBubbleOn = function() return (haloBubble:getValue() or 1) == 2 end
-- the hint strip: what you can do with what is in front of you, your key or button and the game's own words
-- (ZeD_HintStrip.lua). Always (the default), First hours, or Off. Not one of
-- the presets' additions: the presets leave it as it is.
local hintStrip = opts:addComboBox("hintStrip", ZeD.tr("UI_ZeD_Settings_HintStrip"), ZeD.tr("UI_ZeD_Settings_HintStripTip"))
hintStrip:addItem(ZeD.tr("UI_ZeD_Settings_HintAlways"), true)   -- default
hintStrip:addItem(ZeD.tr("UI_ZeD_Settings_HintFirst"), false)
hintStrip:addItem(getText("UI_Off"), false)
ZeD.Settings.hintStripOption = hintStrip
--- "always" | "first" | "off"
ZeD.Settings.hintStripMode = function() return ({ "always", "first", "off" })[hintStrip:getValue() or 1] or "always" end

-- ----- SANDBOX OPTIONS IN GAME (ZeD_SandboxInGame.lua) -----
-- A "Sandbox options" line in the pause window: this save's sandbox settings, changed
-- without starting over. Off for a new player. Single player only.
local sandboxIG = opts:addComboBox("sandboxInGame", ZeD.tr("UI_ZeD_Settings_SandboxIG"), ZeD.tr("UI_ZeD_Settings_SandboxIGTip"))
sandboxIG:addItem(getText("UI_Off"), true)   -- default
sandboxIG:addItem(getText("UI_On"), false)
ZeD.Settings.sandboxInGameOption = sandboxIG
ZeD.Settings.sandboxInGameOn = function() return (sandboxIG:getValue() or 1) == 2 end

-- ----- DIM READ ITEMS -----
-- In the item lists, books, magazines, maps and tapes already read are faded so the unread ones stand out
-- (ReadMarks.lua reads this every frame). Off for a new player: a dimmed row can look unavailable.
local dimRead = opts:addComboBox("dimRead", ZeD.tr("UI_ZeD_Settings_DimRead"), ZeD.tr("UI_ZeD_Settings_DimReadTip"))
dimRead:addItem(getText("UI_Off"), true)   -- default
dimRead:addItem(getText("UI_On"), false)
ZeD.Settings.dimReadOption = dimRead
ZeD.Settings.dimReadOn = function() return (dimRead:getValue() or 1) == 2 end

-- ----- NEW ON THINGS NEVER PICKED UP (ItemMarks.lua; 1.2, the extras list's #4) -----
-- A New tag in the item lists on every kind of thing this character has never carried. Off for a new player; not
-- one of the presets' additions (the presets leave it as it is): a whole new character's loot would all read New.
local newMarks = opts:addComboBox("newMarks", ZeD.tr("UI_ZeD_Settings_NewMarks"), ZeD.tr("UI_ZeD_Settings_NewMarksTip"))
newMarks:addItem(getText("UI_Off"), true)   -- default
newMarks:addItem(getText("UI_On"), false)
ZeD.Settings.newMarksOption = newMarks
ZeD.Settings.newMarksOn = function() return (newMarks:getValue() or 1) == 2 end

-- ----- WHAT VANILLA DOES NOT DO: each thing the vanilla game does not do
-- is a switch. Each off for a new player (every addition starts off, the
-- Vanilla preset below); off puts that part back as it was. Read every frame by
-- ZeD_Belt, ReadMarks / InventoryRenderer, ZeD_Dashboard and ZeD_Moodles, so a change applies at once.
local function onSwitch(id, nameKey, tipKey)
    local o = opts:addComboBox(id, ZeD.tr(nameKey), ZeD.tr(tipKey))
    o:addItem(getText("UI_Off"), true)   -- default
    o:addItem(getText("UI_On"), false)   -- (item 1 Off, item 2 On: ZeD setup's on/off switch and the saved values read them so)
    return o
end
local ammoBox = onSwitch("ammoBox", "UI_ZeD_Settings_AmmoBox", "UI_ZeD_Settings_AmmoBoxTip")
ZeD.Settings.ammoBoxOption = ammoBox
ZeD.Settings.ammoBoxOn = function() return (ammoBox:getValue() or 1) == 2 end
local readMarks = onSwitch("readMarks", "UI_ZeD_Settings_ReadMarks", "UI_ZeD_Settings_ReadMarksTip")
ZeD.Settings.readMarksOption = readMarks
ZeD.Settings.readMarksOn = function() return (readMarks:getValue() or 1) == 2 end
local readNext = onSwitch("readNext", "UI_ZeD_Settings_ReadNext", "UI_ZeD_Settings_ReadNextTip")
ZeD.Settings.readNextOption = readNext
ZeD.Settings.readNextOn = function() return (readNext:getValue() or 1) == 2 end
local dashLamps = onSwitch("dashLamps", "UI_ZeD_Settings_DashLamps", "UI_ZeD_Settings_DashLampsTip")
ZeD.Settings.dashLampsOption = dashLamps
ZeD.Settings.dashLampsOn = function() return (dashLamps:getValue() or 1) == 2 end
local moodleNotices = onSwitch("moodleNotices", "UI_ZeD_Settings_MoodleNotices", "UI_ZeD_Settings_MoodleNoticesTip")
ZeD.Settings.moodleNoticesOption = moodleNotices
ZeD.Settings.moodleNoticesOn = function() return (moodleNotices:getValue() or 1) == 2 end

-- ----- THE WINDOWS: SEE-THROUGH, SOLID WHILE IN USE, CONTROLLER HIGHLIGHT.
-- Also in every window's window box menu (ZeD_WindowMenu.lua) and on the
-- Select wheel. -----
-- The pick the player has made, live while the options screen is open (vanilla keeps it on
-- the control until Apply), else the stored one
local function liveIdx(opt)
    local el = opt.element
    return (el and el.selected) or opt:getValue()
end
-- See-through: one alpha for every window surface, 100 to 60 in steps of 10 (the items are
-- numbers: ModOptions runs every label through getText, which chokes on a percent sign).
-- Applied with the theme (applyFromOptions, below).
-- One option per base theme (the director, Dec 22 2026: "Add the ability to change the opacity on light and high
-- contrast"): each theme keeps its own pick. Dark's is the option as it always was, 90 to start; Light's and High
-- Contrast's start at 100, solid, so nobody's windows change until they pick. Every See-through row (ZeD setup, a
-- window's menu, the Select wheel) works the one of the theme in use, so on ZeD setup the three are one row
-- (ZeD_MainMenuOptionGroups' G.MERGED.seeThrough). Each option's name says its theme, for the game's own Mods page,
-- which lists every option.
local seeKeys = { 100, 90, 80, 70, 60 }
local seeOpts = {}   -- base theme key -> its option
each({ "seeThrough", "seeThroughLight", "seeThroughHicon" }, function(i, id)   -- (in baseKeys' order)
    local o = opts:addComboBox(id, ZeD.tr("UI_ZeD_Settings_SeeThrough") .. " (" .. ZeD.tr(baseLabels[i]) .. ")",
        ZeD.tr("UI_ZeD_Settings_SeeThroughTip"))
    for _, v in ipairs(seeKeys) do o:addItem(tostring(v), v == ((i == 1) and 90 or 100)) end   -- default: 90, 100, 100
    o.zedPlainLabel = true   -- (on the Mods page the row keeps this name, theme and all)
    seeOpts[baseKeys[i]] = o
end)
ZeD.Settings.seeThroughOptions = seeOpts
ZeD.Settings.seeThroughOption = seeOpts.dark
ZeD.Settings.seeThroughKeys = seeKeys
-- base: a base theme's key, that theme's pick (default: the theme in use, the first player's)
ZeD.Settings.seeThroughIndex = function(base)
    local o = seeOpts[base or ZeD.currentBase] or seeOpts.dark
    local i = liveIdx(o)
    return (seeKeys[i or 0] and i) or ((o == seeOpts.dark) and 2 or 1)
end
ZeD.Settings.seeThrough = function(base) return seeKeys[ZeD.Settings.seeThroughIndex(base)] end
-- Solid while in use: a window goes solid while the pointer is over it or the controller is in
-- it (ZeD_Window reads this every frame). Off for a new player.
local solidInUse = opts:addComboBox("solidInUse", ZeD.tr("UI_ZeD_Settings_SolidInUse"), ZeD.tr("UI_ZeD_Settings_SolidInUseTip"))
solidInUse:addItem(getText("UI_Off"), true)   -- default
solidInUse:addItem(getText("UI_On"), false)
ZeD.Settings.solidInUseOption = solidInUse
-- (QA's visual noise audit, ZeD setup, Nov 20 2026: "Make it the rule: a window in use is solid." The option stays
-- saved and settable, so nothing that writes it breaks, but a window in use is always solid now and the row is gone.)
ZeD.Settings.solidInUse = function() return true end
-- Blink the low-health pixel: the Character window's health pixel blinks at 20% health and under
-- (ZeD_Window.pixelLit reads this every frame, so a pick holds at once). Off holds it solid red,
-- for anyone who finds a blink hard to bear. On for a new player.
local healthBlink = opts:addComboBox("healthBlink", ZeD.tr("UI_ZeD_Settings_HealthBlink"),
    "UI_ZeD_Settings_HealthBlinkTip")   -- the key: its text has a % sign (see Test language)
healthBlink:addItem(getText("UI_Off"), false)
healthBlink:addItem(getText("UI_On"), true)   -- default
ZeD.Settings.healthBlinkOption = healthBlink
-- (QA's visual noise audit, ZeD setup, Nov 20 2026: "A setting for one pixel. Pick solid red and be done." The pixel
-- holds solid red at low health whatever the saved option says; the option stays saved, its row is gone.)
ZeD.Settings.healthBlink = function() return false end
-- Item-colored tiles (the director, Nov 16 2026): each grid tile in the inventory takes a soft tint of its item's
-- main color in place of the plain fill (InventoryRenderer's gridTint reads this every frame). Off for a new player.
local gridTint = opts:addComboBox("gridTint", ZeD.tr("UI_ZeD_Settings_GridTint"), ZeD.tr("UI_ZeD_Settings_GridTintTip"))
gridTint:addItem(getText("UI_Off"), true)   -- default
gridTint:addItem(getText("UI_On"), false)
ZeD.Settings.gridTintOption = gridTint
-- (QA's visual noise audit, ZeD setup, Nov 20 2026: "let Full turn it on and Lite off." The tiles follow Style: tinted
-- in Full, plain in Lite. The option stays saved, its row is gone. ZeD.Settings.lite is defined further down and read
-- when this runs, as things draw.)
ZeD.Settings.gridTint = function()
    local lite = ZeD.Settings.lite
    return not (lite and lite())
end
-- Controller highlight: how the element the controller is on is marked (ZeD.Focus draws it and
-- reads ZeD.Settings.focusStyle() every frame). The pointing hand for a new player.
local focusKeys   = { "hand", "corners", "wash", "ants" }
local focusLabels = { "UI_ZeD_Settings_FocusHand", "UI_ZeD_Settings_FocusCorners", "UI_ZeD_Settings_FocusWash", "UI_ZeD_Settings_FocusAnts" }
local focusStyle = opts:addComboBox("focusStyle", ZeD.tr("UI_ZeD_Settings_FocusStyle"), ZeD.tr("UI_ZeD_Settings_FocusStyleTip"))
each(focusLabels, function(i, label) focusStyle:addItem(ZeD.tr(label), i == 1) end)   -- default: the hand
ZeD.Settings.focusStyleOption = focusStyle
ZeD.Settings.focusStyleKeys   = focusKeys
ZeD.Settings.focusStyleLabels = focusLabels
--- "hand", "corners", "wash" or "ants" (the hand when the option cannot be read)
ZeD.Settings.focusStyle = function()
    local ok, i = pcall(liveIdx, focusStyle)
    return (ok and focusKeys[tonumber(i) or 1]) or "hand"
end
-- How the controller's wheels are worked (ZeD_WheelGesture.lua reads these
-- as a wheel opens, the dead zone every frame). Wheel open: Tap, the wheel stays up; Hold, up while the direction is
-- held. Wheel commit: Flick-release, letting the stick go takes; Stick click, R3 takes. Wheel toggle mode: the stick
-- or the D-pad moves the highlight, A takes; it overrides the other two. The dead zone is the stick's magnitude for
-- a slice to highlight; release is 60% of it. The items are numbers, like See-through's.
local wheelZones = { 0.20, 0.25, 0.30, 0.35, 0.40, 0.45, 0.50, 0.55, 0.60 }
local wheelOpen = opts:addComboBox("wheelOpen", ZeD.tr("UI_ZeD_Settings_WheelOpen"), ZeD.tr("UI_ZeD_Settings_WheelOpenTip"))
wheelOpen:addItem(ZeD.tr("UI_ZeD_Settings_WheelTap"), true)   -- default
wheelOpen:addItem(ZeD.tr("UI_ZeD_Settings_WheelHold"), false)
local wheelCommit = opts:addComboBox("wheelCommit", ZeD.tr("UI_ZeD_Settings_WheelCommit"), ZeD.tr("UI_ZeD_Settings_WheelCommitTip"))
wheelCommit:addItem(ZeD.tr("UI_ZeD_Settings_WheelFlick"), true)   -- default
wheelCommit:addItem(ZeD.tr("UI_ZeD_Settings_WheelClick"), false)
local wheelToggle = opts:addComboBox("wheelToggle", ZeD.tr("UI_ZeD_Settings_WheelToggle"), ZeD.tr("UI_ZeD_Settings_WheelToggleTip"))
wheelToggle:addItem(getText("UI_Off"), true)   -- default
wheelToggle:addItem(getText("UI_On"), false)
local wheelDeadZone = opts:addComboBox("wheelDeadZone", ZeD.tr("UI_ZeD_Settings_WheelDeadZone"), ZeD.tr("UI_ZeD_Settings_WheelDeadZoneTip"))
each(wheelZones, function(_, v) wheelDeadZone:addItem(string.format("%.2f", v), v == 0.35) end)   -- default: 0.35
ZeD.Settings.wheelOpenOption = wheelOpen
ZeD.Settings.wheelCommitOption = wheelCommit
ZeD.Settings.wheelToggleOption = wheelToggle
ZeD.Settings.wheelDeadZoneOption = wheelDeadZone
ZeD.Settings.wheelOpen = function() return ((liveIdx(wheelOpen) or 1) == 2) and "hold" or "tap" end
ZeD.Settings.wheelCommit = function() return ((liveIdx(wheelCommit) or 1) == 2) and "click" or "flick" end
ZeD.Settings.wheelToggle = function() return (liveIdx(wheelToggle) or 1) == 2 end
ZeD.Settings.wheelDeadZone = function() return wheelZones[liveIdx(wheelDeadZone) or 4] or 0.35 end
-- Hidden actions: the actions that cannot be taken right now, folded
-- under a hint row that opens, all shown greyed, or hidden. On ZeD setup only, never asked in
-- a pop-up: interruptions in this game can quickly get you killed.
local hiddenKeys   = { "folded", "all", "hide" }
local hiddenLabels = { "UI_ZeD_Settings_HiddenFolded", "UI_ZeD_Settings_HiddenAll", "UI_ZeD_Settings_HiddenHide" }
local hiddenActions = opts:addComboBox("hiddenActions", ZeD.tr("UI_ZeD_Settings_HiddenActions"), ZeD.tr("UI_ZeD_Settings_HiddenActionsTip"))
each(hiddenLabels, function(i, label) hiddenActions:addItem(ZeD.tr(label), i == 1) end)   -- default: folded
ZeD.Settings.hiddenActionsOption = hiddenActions
ZeD.Settings.hiddenActionsKeys   = hiddenKeys
--- "folded", "all" or "hide" ("folded" when the option cannot be read)
ZeD.Settings.hiddenActions = function()
    local ok, i = pcall(liveIdx, hiddenActions)
    return (ok and hiddenKeys[tonumber(i) or 1]) or "folded"
end

-- (1.0, Nov 23 2026) Loadouts and outfits, and Restock, are the add-on ZeD-GUI: Loadouts now: it makes the two
-- options under its own owner (ZeDLoadouts) and carries a player's saved "loadouts" and "restock" from ZeD_UI's
-- lines with ZeD.Settings.savedValue, below.

-- ----- THE ADDITIONS' PRESET -----
-- Vanilla (a new player's start), Vanilla Plus, Vanilla Access, or Custom: what the switches for the things
-- vanilla does not do are set to (the table in setUpAdditions, below). Never the look.
local additionsPreset = opts:addComboBox("additionsPreset", ZeD.tr("UI_ZeD_Settings_Preset"), ZeD.tr("UI_ZeD_Settings_PresetTip"))
additionsPreset:addItem(ZeD.tr("UI_ZeD_Settings_PresetVanilla"), true)   -- default
additionsPreset:addItem(ZeD.tr("UI_ZeD_Settings_PresetPlus"), false)
additionsPreset:addItem(ZeD.tr("UI_ZeD_Settings_PresetAccessible"), false)
additionsPreset:addItem(getText("Sandbox_Custom"), false)   -- (the game's own "Custom")
ZeD.Settings.additionsPresetOption = additionsPreset

-- ----- ZED SCREENS: players asked to turn one screen off (the belt) and keep the rest, so the mod steps
-- aside piece by piece instead of shipping as separate modules -----
-- One switch per ZeD screen that can hand itself back, under Safe mode in ZeD setup and read the same way:
-- On gives that one screen back to the game's own (what safe mode does for all of them, SafeMode.lua), Off
-- (the default) keeps it ZeD's. Not additions: the presets leave them alone. (Combos are saved by position,
-- so these stay after every older option.)
ZeD.Settings.screenOptions = {}
each({
    { "screenWindows",   "windows",   "UI_ZeD_Settings_ScreenWindows" },
    { "screenBelt",      "belt",      "UI_ZeD_Settings_ScreenBelt" },
    { "screenWatch",     "watch",     "UI_ZeD_Settings_ScreenWatch" },
    { "screenDashboard", "dashboard", "UI_ZeD_Settings_ScreenDashboard" },
    { "screenMoodles",   "moodles",   "UI_ZeD_Settings_ScreenMoodles" },
    { "screenWheels",    "wheels",    "UI_ZeD_Settings_ScreenWheels" },
    { "screenCharInfo",  "charinfo",  "UI_ZeD_Settings_ScreenCharInfo" },
    { "screenConsole",   "console",   "UI_ZeD_Settings_ScreenConsole" },   -- (debug mode only: the Lua console)
    -- (the game's red error box: ZeD hides it and stands its own notice there; On brings the game's box back,
    -- ZeD_ErrorBox.lua) (Error box, the director, Nov 22 2026)
    { "screenErrorBox",  "errorbox",  "UI_ZeD_Settings_ScreenErrorBox" },
}, function(_, sc)
    local o = opts:addComboBox(sc[1], ZeD.tr(sc[3]), ZeD.tr(sc[3] .. "Tip"))
    o:addItem(getText("UI_Off"), true)   -- default: ZeD's
    o:addItem(getText("UI_On"), false)   -- the game's own
    ZeD.Settings.screenOptions[sc[2]] = o
    if ZeD.Safe and ZeD.Safe.setPieceOption then ZeD.Safe.setPieceOption(sc[2], o) end
end)

-- ----- LITE OR FULL (beta 21, the director, Nov 18 2026) -----
-- One switch in place of the eight Immersive-or-Simple ones (action bar, belt, devices, watch, dash, guide, mods
-- screen, identity card). The director: "If vanilla does it, so does Lite... Everything you can do in vanilla with
-- very little extra." Lite: every one of those in its plain form, plain buttons (one bolder line, filled, Yes in the
-- player's good color and No in the bad one from the game's Accessibility options), the watch a plain clock in the
-- corner, one dashboard for every car, and the extras the game itself does not have put away. Full is the default.
-- The eight old switches stay in ModOptions.ini (a save from before keeps reading) but no longer show; each helper
-- below now answers from this one.
local lookStyle = opts:addComboBox("lookStyle", ZeD.tr("UI_ZeD_Settings_LookStyle"), ZeD.tr("UI_ZeD_Settings_LookStyleTip"))
lookStyle:addItem(ZeD.tr("UI_ZeD_Settings_Full"), true)   -- default
lookStyle:addItem(ZeD.tr("UI_ZeD_Settings_Lite"), false)
ZeD.Settings.lookStyleOption = lookStyle
-- (QA's bug hunt ST-1, Nov 20 2026: an upgrade from beta 20 ignored the eight Simple switches. A player who had all
-- eight on, the whole plain look, starts in Lite, once (Lua/ZeD_style_carry.txt remembers); one who had some on
-- starts in Full, as the change note says.)
local CARRY_FILE = "ZeD_style_carry.txt"
function ZeD.Settings.carryStyle()
    local ok, r = pcall(function() return ZeD.Compat.fileReader(CARRY_FILE) end)
    if ok and r then pcall(function() r:close() end); return false end
    local all = true
    for _, id in ipairs({ "actionBar", "beltStyle", "devicesStyle", "watchStyle", "dashStyle", "guideStyle", "modsStyle", "identityStyle" }) do
        local o = opts.dict and opts.dict[id]
        local okv, v = pcall(function() return o and o:getValue() end)
        if not (okv and v == 2) then all = false; break end
    end
    local wok, w = pcall(function() return ZeD.Compat.fileWriter(CARRY_FILE) end)
    if wok and w then pcall(function() w:write("1"); w:close() end) end
    if all and lookStyle:getValue() ~= 2 then
        lookStyle:setValue(2)
        if PZAPI and PZAPI.ModOptions and PZAPI.ModOptions.save then pcall(PZAPI.ModOptions.save, PZAPI.ModOptions) end
        return true
    end
    return false
end
if Events and Events.OnMainMenuEnter then Events.OnMainMenuEnter.Add(function() pcall(ZeD.Settings.carryStyle) end) end

--- True in Lite (read as things draw, so a change applies at once).
function ZeD.Settings.lite()
    local ok, v = pcall(lookStyle.getValue, lookStyle)
    return ok and v == 2
end

-- ----- PERFORMANCE MODE (punch 292, the director, Dec 5 2026) -----
-- "Figure out the best way to save real FPS for slower computers or people that just don't want the UI to slow
-- down their gameplay." Off (the default), Lighter or Lightest (the director, Dec 7 2026: "Strong" read as using more; no word
-- calls anybody's computer slow). Lighter: ZeD's windows read the game half as often
-- (ZeD_Refresh.lua), draw plainly, and the game draws its interface at most 30 times a second (its own UI frame
-- rate, Options > Display > UI, with the offscreen interface on). Strong: Lightest: a quarter as often, at most 20 times
-- a second. Off puts the player's own two game settings back. While the mode is on they are kept in
-- Lua/ZeD_perfmode_was.txt ("fbo fps set"), so a crash with the mode on never leaves the game at 20.
local perfMode = opts:addComboBox("perfMode", ZeD.tr("UI_ZeD_Settings_PerfMode"), ZeD.tr("UI_ZeD_Settings_PerfModeTip"))
perfMode:addItem(getText("UI_Off"), true)   -- default
perfMode:addItem(ZeD.tr("UI_ZeD_Settings_PerfLighter"), false)
perfMode:addItem(ZeD.tr("UI_ZeD_Settings_PerfLightest"), false)
ZeD.Settings.perfModeOption = perfMode
--- 1 (Off), 2 (Lighter) or 3 (Lightest), the stored pick (ZeD.Refresh reads it once a tick).
function ZeD.Settings.perfLevel()
    local ok, v = pcall(perfMode.getValue, perfMode)
    if ok and (v == 2 or v == 3) then return v end
    return 1
end

local PERF_FILE = "ZeD_perfmode_was.txt"
local PERF_FPS = { [2] = 30, [3] = 20 }
-- the player's own values, kept while the mode is on: { fbo = 0 or 1, fps = n, set = the rate ZeD set }, or nil
local function perfWas()
    local ok, r = pcall(ZeD.Compat.fileReader, PERF_FILE)
    if not (ok and r) then return nil end
    local okL, line = pcall(function() return r:readLine() end)
    pcall(function() r:close() end)
    if not (okL and type(line) == "string") then return nil end
    local fbo, fps, set = line:match("^(%d) (%d+) (%d+)")
    if not fbo then return nil end
    return { fbo = tonumber(fbo), fps = tonumber(fps), set = tonumber(set) }
end
local function perfKeep(text)
    local ok, w = pcall(ZeD.Compat.fileWriter, PERF_FILE)
    if ok and w then pcall(function() w:write(text); w:close() end) end
end
--- Sets the game's interface rate for the level (1, 2 or 3), or puts the player's own back for Off. Safe to call
--- again: it changes and saves only what differs.
function ZeD.Settings.perfApply(level)
    local core = getCore and getCore()
    if not core then return end
    local okF, fbo = pcall(function() return core:getOptionUIFBO() end)
    local okR, fps = pcall(function() return core:getOptionUIRenderFPS() end)
    if not (okF and okR and type(fps) == "number") then return end
    local was = perfWas()
    local changed = false
    if level == 2 or level == 3 then
        local own = was and was.fps or fps
        local want = math.min(own, PERF_FPS[level])   -- (never faster than the player's own rate)
        if not was then
            perfKeep((fbo and "1" or "0") .. " " .. tostring(fps) .. " " .. tostring(want))
        elseif was.set ~= want then
            perfKeep(tostring(was.fbo) .. " " .. tostring(was.fps) .. " " .. tostring(want))
        end
        if not fbo then pcall(function() core:setOptionUIFBO(true) end); changed = true end
        if fps ~= want then pcall(function() core:setOptionUIRenderFPS(want) end); changed = true end
    elseif was then
        -- Off: the player's own back (the rate only while it is still the one ZeD set)
        if fps == was.set and was.fps ~= fps then pcall(function() core:setOptionUIRenderFPS(was.fps) end); changed = true end
        if was.fbo == 0 and fbo then pcall(function() core:setOptionUIFBO(false) end); changed = true end
        perfKeep("")
    end
    if changed then pcall(function() core:saveOptions() end) end
end
-- At Apply, and once more on the next tick: the game's own options page may apply its interface rate after ZeD's.
local function perfNextTick()
    if Events.OnTickEvenPaused then Events.OnTickEvenPaused.Remove(perfNextTick) end
    if Events.OnFETick then Events.OnFETick.Remove(perfNextTick) end
    ZeD.Settings.perfApply(ZeD.Settings.perfLevel())
end
perfMode.onChangeApply = function(_, sel)
    ZeD.Settings.perfApply(tonumber(sel) or ZeD.Settings.perfLevel())
    if Events.OnTickEvenPaused then Events.OnTickEvenPaused.Remove(perfNextTick); Events.OnTickEvenPaused.Add(perfNextTick) end
    if Events.OnFETick then Events.OnFETick.Remove(perfNextTick); Events.OnFETick.Add(perfNextTick) end
end
-- (the stored pick, at the menu and at a game's start: Off after a crash with the mode on puts the player's own back)
if Events and Events.OnMainMenuEnter then Events.OnMainMenuEnter.Add(function() pcall(ZeD.Settings.perfApply, ZeD.Settings.perfLevel()) end) end
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() pcall(ZeD.Settings.perfApply, ZeD.Settings.perfLevel()) end) end

-- ----- THE MAP, ALWAYS LIGHT (beta 21, the director, Nov 19 2026) -----
-- "a toggle for seeing, in dark mode, seeing the map in light mode. Similar to how you can be in dark mode in
-- Outlook, but still read the message in light mode." Follows the theme (the default) or Always light: the Survey map
-- takes its Light colors whatever the theme, but in High contrast, which keeps its own (MapsSurvey.lua M.key).
local mapLight = opts:addComboBox("mapLight", ZeD.tr("UI_ZeD_Settings_MapLight"), ZeD.tr("UI_ZeD_Settings_MapLightTip"))
mapLight:addItem(ZeD.tr("UI_ZeD_Settings_MapFollows"), true)   -- default
mapLight:addItem(ZeD.tr("UI_ZeD_Settings_MapAlwaysLight"), false)
ZeD.Settings.mapLightOption = mapLight
--- True while the map is always light (read as it draws).
function ZeD.Settings.mapLight()
    local ok, v = pcall(mapLight.getValue, mapLight)
    return ok and v == 2
end

-- ----- THE BELT'S FORM: a full and a simple version, as for the action bar -----
-- Immersive: the leather strap and the profession buckle. Simple: the same slots and hands with no strap or buckle.
-- ZeD_Belt.lua reads it as it lays out, so a change applies at once. Immersive is the default.
local beltStyle = opts:addComboBox("beltStyle", ZeD.tr("UI_ZeD_Settings_Belt"), ZeD.tr("UI_ZeD_Settings_BeltTip"))
beltStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
beltStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.beltStyleOption = beltStyle

-- ----- THE DEVICES' FORM -----
-- Immersive: each device drawn as its face (radios, TVs, two-way sets, ovens, microwaves, the fryer, the grill, generators,
-- washers and dryers). Simple: the same controls and readings as a plain ZeD card. Immersive is the default; Vanilla Plus
-- keeps Immersive, Vanilla Access picks Simple (the additions presets below).
local devicesStyle = opts:addComboBox("devicesStyle", ZeD.tr("UI_ZeD_Settings_Devices"), ZeD.tr("UI_ZeD_Settings_DevicesTip"))
devicesStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
devicesStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.devicesStyleOption = devicesStyle
--- True while the devices are drawn as simple cards (read as they draw, so a change applies at once).
--- watchSimple, dashSimple, guideSimple, modsSimple and identitySimple below answer the same for theirs.
function ZeD.Settings.devicesSimple()
    return ZeD.Settings.lite()   -- (Lite or Full, beta 21)
end

-- ----- THE WATCH'S FORM -----
-- Immersive: the watch you wear, drawn as itself (and the tape deck keys with none). Simple: a plain clock box with the
-- same readings and buttons. (Lite has no watch on the belt: ZeD_Watch.lua W.beltMode.)
local watchStyle = opts:addComboBox("watchStyle", ZeD.tr("UI_ZeD_Settings_WatchStyle"), ZeD.tr("UI_ZeD_Settings_WatchStyleTip"))
watchStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
watchStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.watchStyleOption = watchStyle
function ZeD.Settings.watchSimple()
    return ZeD.Settings.lite()   -- (Lite or Full, beta 21)
end

-- ----- THE DASHBOARD'S FORM -----
-- Immersive: each car's own pixel dash (and the taxi meter, the siren controller). Simple: a plain strip with the same
-- readings, lamps and switches.
local dashStyle = opts:addComboBox("dashStyle", ZeD.tr("UI_ZeD_Settings_Dash"), ZeD.tr("UI_ZeD_Settings_DashTip"))
dashStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
dashStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.dashStyleOption = dashStyle
function ZeD.Settings.dashSimple()
    -- (beta 21: Lite's dash is not the plain strip but one pixel dash for every car, the black Dash Elite:
    -- ZeD_Dashboard.lua D.LITE_DESIGN; the plain strip is retired with the Dashboard row)
    return false
end

-- ----- THE SURVIVAL GUIDE'S FORM -----
-- Immersive: the guide as a printed book, Survive the Apocalypse (ZeD_SurvivalGuideBook.lua). Simple: a ZeD window with the
-- same topics, clips and numbers (ZeD_SurvivalGuide.lua).
local guideStyle = opts:addComboBox("guideStyle", ZeD.tr("UI_ZeD_Settings_Guide"), ZeD.tr("UI_ZeD_Settings_GuideTip"))
guideStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
guideStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.guideStyleOption = guideStyle
function ZeD.Settings.guideSimple()
    return ZeD.Settings.lite()   -- (Lite or Full, beta 21)
end

-- ----- THE MODS SCREEN'S FORM: a Simple view for newcomers, asked for on the Workshop -----
-- Detailed: the mods with their IDs, tags, folders, profiles and the load order. Simple: one line a mod (the box, the
-- name, one mark when something is wrong), the tabs All, On, Off and Problems, and the info pane's About only.
local modsStyle = opts:addComboBox("modsStyle", ZeD.tr("UI_ZeD_Settings_Mods"), ZeD.tr("UI_ZeD_Settings_ModsTip"))
modsStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarVerbose"), true)   -- default
modsStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.modsStyleOption = modsStyle
function ZeD.Settings.modsSimple()
    return ZeD.Settings.lite()   -- (Lite or Full, beta 21)
end

-- ----- THE IDENTITY CARD'S FORM: everything is either Immersive or Simple -----
-- Immersive: the Kentucky license. Simple: ZeD components, the same facts on the theme's surface.
local identityStyle = opts:addComboBox("identityStyle", ZeD.tr("UI_ZeD_Settings_Identity"), ZeD.tr("UI_ZeD_Settings_IdentityTip"))
identityStyle:addItem(ZeD.tr("UI_ZeD_Settings_Immersive"), true)   -- default
identityStyle:addItem(ZeD.tr("UI_ZeD_Settings_ActionBarSimple"), false)
ZeD.Settings.identityStyleOption = identityStyle
function ZeD.Settings.identitySimple()
    return ZeD.Settings.lite()   -- (Lite or Full, beta 21)
end

-- ----- THE HIDDEN FACTS: Vanilla Plus gates them; only Vanilla Access opens them from the start -----
-- Find first: the guide's TV schedule opens once the character has read TV Monthly, the infection odds once they have
-- read a First Aid book (ZeD_HiddenFacts.lua). Always: both open from the start, and the crafting card's How to learn
-- names the magazine. An addition: Find first in Vanilla and Vanilla Plus, Always in Vanilla Access.
local hiddenFacts = opts:addComboBox("hiddenFacts", ZeD.tr("UI_ZeD_Settings_HiddenFacts"), ZeD.tr("UI_ZeD_Settings_HiddenFactsTip"))
hiddenFacts:addItem(ZeD.tr("UI_ZeD_Settings_FindFirst"), true)   -- default
hiddenFacts:addItem(ZeD.tr("UI_ZeD_Hidden_Always"), false)
ZeD.Settings.hiddenFactsOption = hiddenFacts
function ZeD.Settings.hiddenFactsAlways()
    local ok, v = pcall(hiddenFacts.getValue, hiddenFacts)
    return ok and v == 2
end

-- ----- RECIPES SKILLS TEACH -----
-- The skill card also lists the recipes the game teaches by itself when a skill reaches a level (RecipeIndex.lua).
-- The game never says which; so an addition, off for Vanilla and Vanilla Plus, on for Vanilla Access, Custom the
-- player's pick. Read as the card draws, so a change applies at once.
local autoLearn = onSwitch("autoLearn", "UI_ZeD_Settings_AutoLearn", "UI_ZeD_Settings_AutoLearnTip")
ZeD.Settings.autoLearnOption = autoLearn
ZeD.Settings.autoLearnOn = function() return (autoLearn:getValue() or 1) == 2 end

-- ----- RUN BUTTON ALSO SNEAKS (a controller, with Run on a button) -----
-- A hold of the game's Run button (RT in the Original layout, or wherever a player's own layout puts it, never a
-- stick click or a bumper) standing still crouches or stands; crouched and moving, it stands up and the game's run
-- carries on; a tap stays the game's. Where Run is a full push of the stick (the Default layout) it does nothing
-- (Input/RunSneak.lua reads this every frame, so a change applies at once). Off for a new player. A way of working
-- the pad, like the wheels' options, not an addition: the presets leave it.
local runSneak = opts:addComboBox("runSneak", ZeD.tr("UI_ZeD_Settings_RunSneak"), ZeD.tr("UI_ZeD_Settings_RunSneakTip"))
runSneak:addItem(getText("UI_Off"), true)   -- default
runSneak:addItem(getText("UI_On"), false)   -- (item 1 Off, item 2 On: ZeD setup's checkbox reads them so)
ZeD.Settings.runSneakOption = runSneak
ZeD.Settings.runSneakOn = function() return (liveIdx(runSneak) or 1) == 2 end

-- ----- UI SOUNDS (Nov 14 2026, punch list 211) -----
-- How loud ZeD's own clicks play: Full (the default, as before), Quiet or Off. ZeD.uiSound (shared/ZeD/Tokens.lua)
-- reads this on every click, the live pick while the options screen is open, so a pick is heard at once. The game's
-- own sounds and volume settings are left alone. Not an addition: the presets leave it.
local uiSoundKeys = { 1, 0.4, 0 }
local uiSounds = opts:addComboBox("uiSounds", ZeD.tr("UI_ZeD_Settings_UiSounds"), ZeD.tr("UI_ZeD_Settings_UiSoundsTip"))
uiSounds:addItem(ZeD.tr("UI_ZeD_Settings_UiSoundsFull"), true)   -- default
uiSounds:addItem(ZeD.tr("UI_ZeD_Settings_UiSoundsQuiet"), false)
uiSounds:addItem(getText("UI_Off"), false)
ZeD.Settings.uiSoundsOption = uiSounds
ZeD.Settings.uiSoundVolume = function() return uiSoundKeys[liveIdx(uiSounds) or 1] or 1 end

-- ----- ADDITIONAL APPLIANCE SUPPORT (Nov 15 2026, appliances) -----
-- Makes more of the game's appliances work, the espresso machine first (Appliances.lua reads it each time a menu or
-- the A prompt is built, so a change applies at once). An addition, shown in ZeD setup's Additions group, and off in every
-- preset, Vanilla Plus included: a player gets it only by switching it on. Off, ZeD adds nothing to any appliance.
local appliances = onSwitch("appliances", "UI_ZeD_Settings_Appliances", "UI_ZeD_Settings_AppliancesTip")
ZeD.Settings.appliancesOption = appliances
ZeD.Settings.appliancesOn = function() return (appliances:getValue() or 1) == 2 end

-- ----- ATTACH LOOTED TOOLS AND WEAPONS (smart attach, the director, Nov 24 2026) -----
-- A plain take of something that hangs on the belt or back puts it on an empty slot, and a weapon that breaks in the
-- hands is swapped for the most worn spare (ZeD_SmartAttach.lua reads it each time, so a change applies at once).
-- An addition: on in the Access preset, off in Vanilla and Plus (and so in Lite).
local smartAttach = onSwitch("smartAttach", "UI_ZeD_Settings_SmartAttach", "UI_ZeD_Settings_SmartAttachTip")
ZeD.Settings.smartAttachOption = smartAttach
ZeD.Settings.smartAttachOn = function() return (smartAttach:getValue() or 1) == 2 end

-- ----- THE MAP FOLLOWS YOU (1.2 extras item 9, Hermit, Dec 11 2026: what Auto Center Map does) -----
-- While the character walks, ZeD's open map moves with him; a drag still moves it, and it follows from there
-- (MapsTab.lua's map reads it each frame it draws). Off for a new player. Not an addition: the presets leave it.
-- Item 1 Off, item 2 On. (Fields only: this file's main chunk is close to Kahlua's 200 locals.)
ZeD.Settings.mapFollowOption = onSwitch("mapFollow", "UI_ZeD_Settings_MapFollow", "UI_ZeD_Settings_MapFollowTip")
ZeD.Settings.mapFollowOn = function() return (ZeD.Settings.mapFollowOption:getValue() or 1) == 2 end

-- ----- THE HUD FADES WHEN LEFT ALONE (punch 285, the director, Dec 3 2026) -----
-- Left alone this long, the watch, the belt, the moodles, the hints, the action bar and the dashboard fade away
-- (ZeD_HudFade.lua reads this once a frame, the live pick while the options screen is open, so a change applies at
-- once). Not an addition: the presets and Lite leave it, 10 seconds for everyone. Saved by position: never reorder
-- the items. (Fields only: this file's main chunk is close to Kahlua's 200 locals.)
ZeD.Settings.hudFadeOption = opts:addComboBox("hudFade", ZeD.tr("UI_ZeD_Settings_HudFade"), ZeD.tr("UI_ZeD_Settings_HudFadeTip"))
ZeD.Settings.hudFadeOption:addItem(getText("UI_Off"), false)
ZeD.Settings.hudFadeOption:addItem(ZeD.tr("UI_ZeD_Settings_HudFade10"), true)   -- default
ZeD.Settings.hudFadeOption:addItem(ZeD.tr("UI_ZeD_Settings_HudFade30"), false)
ZeD.Settings.hudFadeOption:addItem(ZeD.tr("UI_ZeD_Settings_HudFade60"), false)
ZeD.Settings.hudFadeLabels = { "UI_Off", "UI_ZeD_Settings_HudFade10", "UI_ZeD_Settings_HudFade30", "UI_ZeD_Settings_HudFade60" }
--- How long the HUD waits before it fades, in seconds; 0 is Off.
ZeD.Settings.hudFadeSeconds = function()
    local i = liveIdx(ZeD.Settings.hudFadeOption) or 2
    if i == 1 then return 0 elseif i == 3 then return 30 elseif i == 4 then return 60 end
    return 10
end
-- See-through for the HUD (punch 326, Hermit, Dec 22 2026: "adding opacity to the HUD elements, toolbar, Moodles, all
-- of that stuff"): everything that fades is drawn this strong, 100 to 40 in steps of 10, one pick for every theme;
-- ZeD_HudFade.lua reads it once a frame, as it does the wait. The windows' See-through is a pick of its own. Not an
-- addition: the presets and Lite leave it, 100 for everyone. Saved by position: never reorder the items. (The items
-- are numbers, as the windows' are; the name says HUD for the game's own Mods page, and ZeD setup's row, in the HUD
-- group, is plain See-through.)
ZeD.Settings.hudSeeKeys = { 100, 90, 80, 70, 60, 50, 40 }
ZeD.Settings.hudSeeOption = opts:addComboBox("hudSee",
    ZeD.tr("UI_ZeD_Settings_SeeThrough") .. " (" .. ZeD.tr("UI_ZeD_Options_ZedHud") .. ")", ZeD.tr("UI_ZeD_Settings_HudSeeTip"))
each(ZeD.Settings.hudSeeKeys, function(i, v) ZeD.Settings.hudSeeOption:addItem(tostring(v), i == 1) end)   -- default: 100
ZeD.Settings.hudSeeOption.zedPlainLabel = true
--- How strong the HUD is drawn: 100 is solid, down to 40.
ZeD.Settings.hudSee = function() return ZeD.Settings.hudSeeKeys[liveIdx(ZeD.Settings.hudSeeOption) or 1] or 100 end

-- ----- THE ACTION BAR'S FILL (1.2 extras #8, what RYG Progress Indicator adds; Hermit, Dec 11 2026) -----
-- The accent (the default, as before) or Red to green: red, then yellow, then green as the job goes (ZeD_ActionBar.lua
-- reads it as it draws, the live pick while ZeD setup is open). Not an addition: the presets and Lite leave it. Saved
-- by position: never reorder the items. (Fields only: this file's main chunk is close to Kahlua's 200 locals.)
ZeD.Settings.barFillOption = opts:addComboBox("barFill", ZeD.tr("UI_ZeD_Settings_BarFill"), ZeD.tr("UI_ZeD_Settings_BarFillTip"))
ZeD.Settings.barFillOption:addItem(ZeD.tr("UI_ZeD_Settings_BarFillAccent"), true)   -- default
ZeD.Settings.barFillOption:addItem(ZeD.tr("UI_ZeD_Settings_BarFillRyg"), false)
--- True while the action bar fills red to green.
ZeD.Settings.barFillRyg = function() return (liveIdx(ZeD.Settings.barFillOption) or 1) == 2 end

-- ----- THE LIST'S COLUMNS (punch 298, the director, Dec 6 2026) -----
-- "Pick the column choices. That way, someone could show condition ... instead of category, or if they don't wanna
-- see the weight, they only wanna see the item and the condition ... just check boxes in that menu." Which of
-- Category, Status (the condition) and Weight the inventory and loot lists show beside the name, all three by
-- default. A ticked column still folds away when the list is too narrow, as it always has (Status first, then
-- Category; InventoryRenderer's fitColumns). Set from ZeD setup (Windows, one row of check boxes), the window
-- menu's List columns and the Z wheel's. Saved by position: never reorder the items. (Fields only: this file's
-- main chunk is close to Kahlua's 200 locals.)
ZeD.Settings.listColKeys = { "cat", "cond", "wt" }
ZeD.Settings.listColLabels = { "UI_ZeD_Inv_ColCat", "UI_ZeD_Inv_ColCond", "UI_ZeD_Inv_ColWt" }
ZeD.Settings.listColOptions = {}
for i, id in ipairs({ "listColCat", "listColCond", "listColWt" }) do
    local o = opts:addComboBox(id, ZeD.tr(ZeD.Settings.listColLabels[i]), ZeD.tr("UI_ZeD_Settings_ListColsTip"))
    o:addItem(getText("UI_Off"), false)
    o:addItem(getText("UI_On"), true)   -- default: shown
    ZeD.Settings.listColOptions[ZeD.Settings.listColKeys[i]] = o
end
--- Whether the lists show column key ("cat", "cond" or "wt"): the live pick while ZeD setup is open.
ZeD.Settings.listCol = function(key)
    local o = ZeD.Settings.listColOptions[key]
    if not o then return true end
    return (liveIdx(o) or 2) == 2
end
--- The window menu and the Z wheel set one as ZeD setup does, and save at once (no Apply there).
ZeD.Settings.setListCol = function(key, on)
    local o = ZeD.Settings.listColOptions[key]
    if not o then return end
    o:setValue(on and 2 or 1)
    saveModOptions()
end

-- ----- THE KEYS OF THE OPTION NAMES -----
-- ModOptions keeps each name as the text the option was made with, which is read once, here at
-- file load, so the test language could never stretch it. Each option also keeps the key of its
-- name (zedNameKey), and ZeD's own Options window (ZeD_MainMenuOptionGroups / ZeD_MainMenuOptions)
-- draws that row's name through ZeD.tr every frame instead. (The items inside a combo are
-- still read once.)
do
    local nameKeys = {
        baseTheme = "UI_ZeD_Settings_BaseTheme", accentColor = "UI_ZeD_Settings_AccentColor",
        textSize = "UI_ZeD_Settings_TextSize", uiScale = "UI_ZeD_Settings_UiScale",
        statusColors = "UI_ZeD_Settings_StatusColors",
        moodlePlace = "UI_ZeD_Settings_Moodles", equipView = "UI_ZeD_Settings_EquipView",
        inventoryView = "UI_ZeD_Settings_Inventory", contextStyle = "UI_ZeD_Settings_ContextMenu",
        menuGuess = "UI_ZeD_Settings_MenuGuess", nearbyLoot = "UI_ZeD_Settings_NearbyLoot", nearbyLootKey = "UI_ZeD_Settings_NearbyLootKey",
        wornInList = "UI_ZeD_Settings_WornList",
        listColCat = "UI_ZeD_Inv_ColCat", listColCond = "UI_ZeD_Inv_ColCond", listColWt = "UI_ZeD_Inv_ColWt",
        watchPlace = "UI_ZeD_Settings_Watch", actionBar = "UI_ZeD_Settings_ActionBar",
        charAccent = "UI_ZeD_Settings_CharAccent", worldAccent = "UI_ZeD_Settings_WorldAccent",
        glyphDisplay = "UI_ZeD_Settings_Glyphs", inputModeLock = "UI_ZeD_Settings_InputLock",
        safeMode = "UI_ZeD_Settings_SafeMode", testLanguage = "UI_ZeD_Settings_TestLanguage",
        putBack = "UI_ZeD_Settings_PutBack", seeThrough = "UI_ZeD_Settings_SeeThrough",
        seeThroughLight = "UI_ZeD_Settings_SeeThrough", seeThroughHicon = "UI_ZeD_Settings_SeeThrough",   -- (Dec 22 2026)
        solidInUse = "UI_ZeD_Settings_SolidInUse", healthBlink = "UI_ZeD_Settings_HealthBlink", gridTint = "UI_ZeD_Settings_GridTint", focusStyle = "UI_ZeD_Settings_FocusStyle",
        hiddenActions = "UI_ZeD_Settings_HiddenActions",
        messagesCatch = "UI_ZeD_Settings_MsgCatch", messagesToast = "UI_ZeD_Settings_MsgToast", haloBubble = "UI_ZeD_Settings_HaloBubble", hintStrip = "UI_ZeD_Settings_HintStrip",
        sandboxInGame = "UI_ZeD_Settings_SandboxIG", dimRead = "UI_ZeD_Settings_DimRead", newMarks = "UI_ZeD_Settings_NewMarks",
        ammoBox = "UI_ZeD_Settings_AmmoBox", readMarks = "UI_ZeD_Settings_ReadMarks", readNext = "UI_ZeD_Settings_ReadNext",
        dashLamps = "UI_ZeD_Settings_DashLamps", moodleNotices = "UI_ZeD_Settings_MoodleNotices",
        additionsPreset = "UI_ZeD_Settings_Preset",
        screenWindows = "UI_ZeD_Settings_ScreenWindows", screenBelt = "UI_ZeD_Settings_ScreenBelt",
        screenWatch = "UI_ZeD_Settings_ScreenWatch", screenDashboard = "UI_ZeD_Settings_ScreenDashboard",
        screenMoodles = "UI_ZeD_Settings_ScreenMoodles", screenWheels = "UI_ZeD_Settings_ScreenWheels",
        screenCharInfo = "UI_ZeD_Settings_ScreenCharInfo", screenConsole = "UI_ZeD_Settings_ScreenConsole",
        screenErrorBox = "UI_ZeD_Settings_ScreenErrorBox", beltStyle = "UI_ZeD_Settings_Belt",
        devicesStyle = "UI_ZeD_Settings_Devices", watchStyle = "UI_ZeD_Settings_WatchStyle", dashStyle = "UI_ZeD_Settings_Dash",
        guideStyle = "UI_ZeD_Settings_Guide", modsStyle = "UI_ZeD_Settings_Mods", identityStyle = "UI_ZeD_Settings_Identity",
        hiddenFacts = "UI_ZeD_Settings_HiddenFacts",
        wheelOpen = "UI_ZeD_Settings_WheelOpen", wheelCommit = "UI_ZeD_Settings_WheelCommit",
        wheelToggle = "UI_ZeD_Settings_WheelToggle", wheelDeadZone = "UI_ZeD_Settings_WheelDeadZone",
        autoLearn = "UI_ZeD_Settings_AutoLearn", runSneak = "UI_ZeD_Settings_RunSneak",
        uiSounds = "UI_ZeD_Settings_UiSounds",
        appliances = "UI_ZeD_Settings_Appliances",
        smartAttach = "UI_ZeD_Settings_SmartAttach",   -- (smart attach, the director, Nov 24 2026)
        mapFollow = "UI_ZeD_Settings_MapFollow",   -- (the map follows you, 1.2 extras item 9)
        hudFade = "UI_ZeD_Settings_HudFade",   -- (the HUD fades when left alone, the director, Dec 3 2026)
        hudSee = "UI_ZeD_Settings_SeeThrough",   -- (the HUD see-through, punch 326)
        barFill = "UI_ZeD_Settings_BarFill",   -- (the action bar red to green, 1.2 extras #8)
        -- (QA B10-1) Style and Map had no entry, so they had no default: Defaults skipped them and the help
        -- band showed no "Default:" for them
        lookStyle = "UI_ZeD_Settings_LookStyle", mapLight = "UI_ZeD_Settings_MapLight",
        perfMode = "UI_ZeD_Settings_PerfMode",   -- (performance mode, punch 292)
    }
    -- an option whose help is not its name key plus "Tip": the three list columns are named by the
    -- column headers, so they share List columns' help (QA 1.0.23 release test: the Tip keys had no text)
    local tipKeys = {
        listColCat = "UI_ZeD_Settings_ListColsTip", listColCond = "UI_ZeD_Settings_ListColsTip",
        listColWt = "UI_ZeD_Settings_ListColsTip",
        hudSee = "UI_ZeD_Settings_HudSeeTip",   -- (named as the windows' See-through is, its help its own)
    }
    for id, key in pairs(nameKeys) do
        local o = opts.dict and opts.dict[id]
        if o then
            o.zedNameKey = key
            o.zedTipKey = tipKeys[id]
            -- the item each option starts on (its addItem marked true above): still the default here,
            -- since ModOptions.ini is read later, when vanilla builds its options screen. ZeD setup's
            -- Defaults button and the help band's "Default:" read it
            o.zedDefault = o.selected
        end
    end
end

-- ----- THE ADDITIONS: THREE PRESETS AND CUSTOM. Every added feature can be
-- turned off, and every one starts off for a vanilla run. -----
-- The rules: picking a preset sets every addition at once; changing any addition by hand makes the preset read
-- Custom; Custom keeps the hand picks, so picking it again goes back to them; existing players keep what they have
-- saved (the preset reads the one their values match, else Custom). So the preset is never stored on its own
-- word: wherever it is read or applied it is set to what the additions' values make.
--   * ZeD setup (ZeD_MainMenuOptions) and the game's Mods page: a preset picked sets the addition controls live,
--     as a click on each would (pending until Apply, like every option); ZeD setup calls
--     ZeD.Settings.syncAdditionsPreset() every frame, and each addition's own onChange calls it too, so the preset
--     control shows the preset the live values make, or Custom.
--   * Apply (either screen): vanilla calls opts:apply() once every pick is stored, before ModOptions.ini is
--     written; the preset is set from the values there and, reading Custom, the set is kept in CUSTOM_FILE.
--   * The main menu and a game start: ZeD.Settings.reconcileAdditions() does the same with the stored values.
local function setUpAdditions()
    local OFF, ON = 1, 2
    local CUSTOM = 4
    local CUSTOM_FILE = "ZeD_custom_additions.txt"   -- (Zomboid/Lua: <option id>=<item>, a line each)
    -- every addition a preset sets, by option id; an add-on's option joins with ZeD.Options.joinPreset (below), its
    -- key "<owner>.<id>" (an option ZeD makes for an add-on, owner ZeD_UI, keeps its plain id)
    local IDS = { "ammoBox", "readMarks", "readNext", "dimRead", "dashLamps", "moodleNotices",
                  "messagesCatch", "messagesToast", "putBack", "sandboxInGame", "devicesStyle", "watchStyle", "dashStyle",
                  "guideStyle", "modsStyle", "identityStyle", "haloBubble", "hiddenFacts", "autoLearn", "appliances",
                  "smartAttach" }   -- (smart attach, the director, Nov 24 2026)
    -- THE PRESETS, by the preset's item: the item each addition is set to. An id a preset leaves out is left as
    -- it is and does not count when the values are matched to a preset. A new addition of ZeD's joins by putting
    -- its id in IDS and a row in each preset, as the Full-or-simple rows did (Immersive for Vanilla Plus, Simple
    -- for Vanilla Access); an add-on's by ZeD.Options.joinPreset.
    local PRESETS = {
        -- 1 Vanilla: every addition off
        { ammoBox = OFF, readMarks = OFF, readNext = OFF, dimRead = OFF, dashLamps = OFF, moodleNotices = OFF,
          messagesCatch = OFF, messagesToast = OFF, putBack = OFF, sandboxInGame = OFF, haloBubble = OFF,
          hiddenFacts = 1, autoLearn = OFF, appliances = OFF, smartAttach = OFF },
        -- 2 Vanilla Plus: every addition on (Additional appliance support stays off: Nov 15 2026, appliances)
        { ammoBox = ON, readMarks = ON, readNext = ON, dimRead = ON, dashLamps = ON, moodleNotices = ON,
          messagesCatch = ON, messagesToast = ON, putBack = ON, sandboxInGame = ON,
          devicesStyle = 1, watchStyle = 1, dashStyle = 1, guideStyle = 1, modsStyle = 1, identityStyle = 1, haloBubble = ON,
          hiddenFacts = 1, autoLearn = OFF, appliances = OFF, smartAttach = OFF },
        -- 3 Vanilla Access: every addition on (Additional appliance support off, as in every preset)
        { ammoBox = ON, readMarks = ON, readNext = ON, dimRead = ON, dashLamps = ON, moodleNotices = ON,
          messagesCatch = ON, messagesToast = ON, putBack = ON, sandboxInGame = ON,
          devicesStyle = 2, watchStyle = 2, dashStyle = 2, guideStyle = 2, modsStyle = 2, identityStyle = 2, haloBubble = ON,
          hiddenFacts = 2, autoLearn = ON, appliances = OFF, smartAttach = ON },   -- (smart attach: Access only)
    }
    ZeD.Settings.ADDITION_IDS = IDS
    ZeD.Settings.ADDITION_PRESETS = PRESETS

    -- an addition's option by its key: ZeD's own by id, an add-on's by "<owner>.<id>" (ZeD.Options.joinPreset)
    local function opt(id)
        local own, oid = string.match(id, "^([%w_]+)%.([%w_]+)$")
        if own then
            local zo = PZAPI and PZAPI.ModOptions and PZAPI.ModOptions:getOptions(own)
            return zo and zo.dict and zo.dict[oid] or nil
        end
        return opts.dict and opts.dict[id]
    end
    local function live(id) local o = opt(id); return o and liveIdx(o) end      -- the pick on the screen
    local function stored(id) local o = opt(id); return o and o:getValue() end  -- the value applied
    -- the preset the values make (read(id): an addition's item), else Custom
    -- (QA's complexity audit, Nov 20 2026: the retired style rows still counted, so a beta 20 player with one Simple
    -- pick read Custom with no row to put right. They are hidden now and leave the comparison.)
    local HIDDEN = { devicesStyle = true, watchStyle = true, dashStyle = true, guideStyle = true, modsStyle = true, identityStyle = true }
    local function presetOf(read)
        for i, set in ipairs(PRESETS) do
            local same = true
            for id, v in pairs(set) do
                if not HIDDEN[id] and read(id) ~= v then same = false; break end
            end
            if same then return i end
        end
        return CUSTOM
    end
    --- (QA B3-2, the director: "Keep and show them") true while the APPLIED additions are not the Vanilla preset.
    --- A player who reached Lite with extras on (the beta 20 carry, an early beta 21 Lite pick, a setup file) keeps
    --- them, and ZeD setup shows the Additions group in Lite until they are back on Vanilla.
    function ZeD.Settings.additionsOffVanilla()
        return presetOf(stored) ~= 1
    end

    -- the Custom set: kept in the file at Apply; held for the screen while a preset is tried over it
    local held = nil
    local function saveCustom(read)
        local ok, w = pcall(function() return ZeD.Compat.fileWriter(CUSTOM_FILE) end)
        if not (ok and w) then return end
        -- (a failed write must not stop Apply, and the writer closes either way. No temp-file swap: the game's
        -- Lua has no rename. Losing this file costs only the Custom memory: the values live in ModOptions.ini.)
        pcall(function()
            w:write("ZeD-UI: the additions' Custom set (ZeD setup, Preset); <option id>=<item>\n")
            for _, id in ipairs(IDS) do
                local v = read(id)
                if v then w:write(id .. "=" .. tostring(v) .. "\n") end
            end
        end)
        pcall(function() w:close() end)
    end
    -- nil when there is no file or it cannot be read (Custom then keeps the values as they are)
    local function loadCustom()
        local ok, r = pcall(function() return ZeD.Compat.fileReader(CUSTOM_FILE) end)
        if not (ok and r) then return nil end
        local out = {}
        local ok2 = pcall(function()
            local l = r:readLine()
            while l do
                local id, v = l:match("^([%w_%.]+)=(%d+)")   -- (an add-on's key is "<owner>.<id>")
                if id then out[id] = tonumber(v) end
                l = r:readLine()
            end
        end)
        pcall(function() r:close() end)
        return ok2 and out or nil
    end

    -- a control changed as a click on it would: the options screen counts the change, the option's onChange runs
    -- (no screen built yet: the option itself)
    local function setLive(o, i)
        local el = o.element
        if not el then o:setValue(i); return end
        if el.disabled or el.selected == i then return end
        el.selected = i
        if el.onChange then el.onChange(el.target, el) end
    end

    local busy = false   -- (a preset being set: the additions' onChange leave the preset alone)
    --- The preset control set to the preset the live picks make, or Custom (ZeD setup calls it every
    --- frame, each addition's onChange too).
    function ZeD.Settings.syncAdditionsPreset()
        if busy then return end
        local el = additionsPreset.element
        if not el then return end
        local want = presetOf(live)
        if el.selected ~= want then el.selected = want end
    end
    for _, id in ipairs(IDS) do
        local o = opt(id)
        if o then o.onChange = function() ZeD.Settings.syncAdditionsPreset() end end
    end

    -- a preset picked: every addition it names set live; Custom: the held hand picks, else the saved set
    additionsPreset.onChange = function(_, sel)
        sel = tonumber(sel)
        if presetOf(live) == CUSTOM then
            held = {}
            for _, id in ipairs(IDS) do held[id] = live(id) end
        end
        local set = PRESETS[sel]
        if sel == CUSTOM then set = held or loadCustom() end
        if set then
            busy = true
            for _, id in ipairs(IDS) do
                local o, v = opt(id), set[id]
                if o and v and o.values and o.values[v] then pcall(setLive, o, v) end
            end
            busy = false
        end
        ZeD.Settings.syncAdditionsPreset()
    end
    -- (beta 21) Lite picked: the additions are set to the Vanilla preset, as a pick of Vanilla would ("If vanilla does
    -- it, so does Lite"; the Custom set is held and kept as a pick of a preset keeps it). Back to Full, the Additions
    -- group shows again and any preset can be picked there.
    function ZeD.Settings.pickAdditionsPreset(i)
        local el = additionsPreset.element
        if el then el.selected = i end
        additionsPreset.onChange(nil, i)
    end
    -- (QA's complexity audit BUG 1, Nov 20 2026: Lite picked on the Select wheel set the option only, so the additions
    -- stayed as they were. Every way to pick Lite now puts the Vanilla preset onto the options themselves.)
    function ZeD.Settings.liteAdditions()
        for id, v in pairs(PRESETS[1] or {}) do
            local o = opt(id)   -- (an add-on's joined option too)
            if o and o.setValue then pcall(o.setValue, o, v) end
        end
        if additionsPreset.setValue then pcall(additionsPreset.setValue, additionsPreset, 1) end
        pcall(ZeD.Settings.pickAdditionsPreset, 1)
    end
    -- (beast W35) on the options screens a Lite pick changes the controls only, until Apply: liteAdditions wrote the
    -- stored values at once, so Discard could not bring the additions back. The Select wheel, which saves at once,
    -- still calls liteAdditions itself (ZeD_DpadWheels.lua Z.actionBarWheel).
    -- (QA B6-4) Lite picked keeps the additions' picks as they were (liteFrom); Full picked again puts them back, so
    -- an Apply pressed later for anything else does not save every addition Off. Only while they still read Vanilla:
    -- a pick made in between is the player's and stays.
    local liteFrom = nil
    lookStyle.onChange = function(_, sel)
        sel = tonumber(sel)
        if sel == 2 then
            if not liteFrom then
                liteFrom = {}
                for _, id in ipairs(IDS) do liteFrom[id] = live(id) end
            end
            pcall(ZeD.Settings.pickAdditionsPreset, 1)
        elseif sel == 1 and liteFrom then
            local back = liteFrom
            liteFrom = nil
            if presetOf(live) ~= 1 then return end   -- (changed since Lite: left as the player set them)
            busy = true
            for _, id in ipairs(IDS) do
                local o, v = opt(id), back[id]
                -- (only a control on the screen: with no screen, setLive would write the stored value)
                if o and o.element and v and o.values and o.values[v] then pcall(setLive, o, v) end
            end
            busy = false
            ZeD.Settings.syncAdditionsPreset()
        end
    end

    -- Apply, on ZeD setup or the game's Mods page (MainOptions:apply calls each mod's options:apply())
    opts.apply = function(self)
        held = nil
        liteFrom = nil   -- (applied: Full picked later starts from the stored picks) (QA B6-4)
        local want = presetOf(stored)
        if additionsPreset:getValue() ~= want then additionsPreset:setValue(want) end
        if want == CUSTOM then saveCustom(stored) end
    end

    -- A one-time repair: beta 6 added the Identity row with no preset line for it, so a player on Vanilla Access
    -- who ran beta 6 was moved to Custom with the Immersive card. Those values, Vanilla Access in every row but that one,
    -- go back to the preset. The file says it was done, so a later pick of Immersive stays; a new player gets the file too.
    local REPAIR_FILE = "ZeD_presetRepair.txt"
    -- the additions beta 6 had (IDS as it stood then): the repair compares these and nothing newer
    local REPAIR_IDS = { "ammoBox", "readMarks", "readNext", "dimRead", "dashLamps", "moodleNotices",
                         "messagesCatch", "messagesToast", "putBack", "sandboxInGame", "loadouts", "restock", "devicesStyle",
                         "watchStyle", "dashStyle", "guideStyle", "modsStyle", "identityStyle", "haloBubble" }
    local savedHas = {}   -- (the ids ModOptions.ini has a line for, read at file load below)
    local repairSeen = false
    local function repairVanillaAccess()
        if repairSeen then return end
        repairSeen = true
        local okR, r = pcall(function() return ZeD.Compat.fileReader(REPAIR_FILE) end)
        if okR and r then pcall(function() r:close() end); return end
        local okW, w = pcall(function() return ZeD.Compat.fileWriter(REPAIR_FILE) end)
        if not (okW and w) then return end      -- no mark, no repair: it must never run twice
        local wrote = pcall(function() w:write("beta 6 Identity row repaired\n"); w:close() end)
        if not wrote then return end
        if additionsPreset:getValue() ~= CUSTOM then return end
        local set = PRESETS[3]
        -- (only the rows beta 6 had are compared: an addition newer than beta 6, Hidden facts or any later one, has no
        -- saved line for that player and sits at its default, which must not stop the repair. Those newer rows the save
        -- has no line for are set to Vanilla Access with the Identity row.)
        for _, id in ipairs(REPAIR_IDS) do
            local v = set[id]
            local want = (id == "identityStyle") and 1 or v
            if v ~= nil and stored(id) ~= want then return end
        end
        local o = opt("identityStyle")
        if o then o:setValue(set.identityStyle) end
        local old = {}
        for _, id in ipairs(REPAIR_IDS) do old[id] = true end
        for id, v in pairs(set) do
            local on = opt(id)
            if on and not old[id] and not savedHas[id] then on:setValue(v) end
        end
    end

    --- The stored values read (the main menu, a game start): the preset set to what they make, and saved.
    function ZeD.Settings.reconcileAdditions()
        held = nil
        pcall(repairVanillaAccess)
        local want = presetOf(stored)
        if additionsPreset:getValue() == want then return end
        additionsPreset:setValue(want)
        if want == CUSTOM then saveCustom(stored) end
        saveModOptions()
    end
    -- the options window's discard: the hand picks held for Custom go with the rest
    function ZeD.Settings.forgetHeldCustom() held = nil; liteFrom = nil end
    -- (QA B10-1) Defaults sets Style back to Full along with every addition: the picks Lite kept must not come back
    function ZeD.Settings.forgetLiteFrom() liteFrom = nil end   -- (and the picks Lite kept) (QA B6-4)

    -- A player who had ZeD before the additions' switches has ZeD's lines in ModOptions.ini. An addition that
    -- was on for them with no line of its own (a switch newer than their last save)
    -- starts on, as they had it: existing players keep their saved settings. Read here, at file load, before the game reads the
    -- file into the options (a saved line still wins) and after the defaults above were noted. (An add-on's option
    -- joined with ZeD.Options.joinPreset's wasOn gets the same, in ZeD.Settings.joinAddition below.)
    local WAS_ON = { "ammoBox", "readMarks", "readNext", "dashLamps", "moodleNotices", "messagesCatch", "messagesToast" }
    local iniHad, iniVal = false, {}   -- (every owner's saved lines, by "<owner>.<id>": joinAddition and savedValue)
    local ok, r = pcall(function() return ZeD.Compat.fileReader("ModOptions.ini") end)
    if ok and r then
        local had, has, val = false, {}, {}
        pcall(function()
            local l = r:readLine()
            while l do
                local id, v = l:match("|ZeD_UI|([%w_]+)|(%d*)")
                if id then had = true; has[id] = true; val[id] = tonumber(v) end
                local own, oid, ov = l:match("|([%w_]+)|([%w_]+)|(%d*)")
                if own then iniVal[own .. "." .. oid] = tonumber(ov) or false end
                l = r:readLine()
            end
        end)
        pcall(function() r:close() end)
        iniHad = had
        savedHas = has
        if had then
            for _, id in ipairs(WAS_ON) do
                local o = opt(id)
                if o and not has[id] then o:setValue(ON) end
            end
            -- (the Full or simple rows joined the presets after the first players had saves. A player on Vanilla
            -- Access, preset item 3, from before them gets them Simple, as the preset asks, instead of the preset
            -- reading Custom. The Identity row joined in beta 6, and Hidden facts after beta 7.)
            if val.additionsPreset == 3 then
                -- (Recipes skills teach joined the presets after the rest: item 2 is On)
                -- (Attach looted tools and weapons joined on Nov 24 2026: an Access player gets it On, smart attach)
                for _, id in ipairs({ "devicesStyle", "watchStyle", "dashStyle", "identityStyle", "hiddenFacts", "autoLearn", "smartAttach" }) do
                    local o = opt(id)
                    if o and not has[id] then o:setValue(2) end
                end
            end
        end
    end

    --- (1.0 add-on API) A value saved in ModOptions.ini as the game started, by its owner and option id: the item
    --- number, false for a line with no number, nil when there is no line. (An add-on whose option moved from ZeD's
    --- owner to its own carries the player's value with savedValue("ZeD_UI", id).)
    function ZeD.Settings.savedValue(owner, id)
        return iniVal[tostring(owner) .. "." .. tostring(id)]
    end

    --- (1.0 add-on API) An option joins the additions (ZeD.Options.joinPreset; shared/ZeD/AddonOptions.lua has the
    --- fields): its key in IDS, its item in each preset, a change to it re-reads the preset, and wasOn for a player
    --- who had ZeD's options saved with no line for it.
    function ZeD.Settings.joinAddition(j)
        if type(j) ~= "table" then return false end
        local key = (j.owner == "ZeD_UI") and j.id or (tostring(j.owner) .. "." .. tostring(j.id))
        local o = opt(key)
        if not o then
            if ZeD.Options and ZeD.Options.logOnce then
                ZeD.Options.logOnce("join:" .. key, "joinPreset: no option " .. key .. " (make it before joining): left out")
            end
            return false
        end
        local have = false
        for _, k in ipairs(IDS) do if k == key then have = true end end
        if not have then IDS[#IDS + 1] = key end
        for i = 1, #PRESETS do PRESETS[i][key] = j.presets and j.presets[i] or nil end
        o.onChange = function() ZeD.Settings.syncAdditionsPreset() end
        -- start on for a player who had ZeD before this option (their file has ZeD's lines, none for it)
        if j.wasOn and iniHad and iniVal[tostring(j.owner) .. "." .. tostring(j.id)] == nil then o:setValue(j.wasOn) end
        return true
    end
    -- the options that joined before this file loaded (an add-on's file loading first)
    for _, j in ipairs(ZeD.Options and ZeD.Options.presetJoins or {}) do ZeD.Settings.joinAddition(j) end
end
setUpAdditions()

-- ----- APPLY FUNCTION -----
-- The index the player has picked in a combo. While the options screen is open
-- vanilla keeps the pick on the control and stores it in the option only at
-- Apply, so the option's own value is stale until then; the control is read
-- first, the option after.
local function pickedIdx(opt)
    local el = opt.element
    return (el and el.selected) or opt:getValue()
end

-- Reads the three theme combos and converts the indices to our key strings.
-- `changed` / `sel`: the combo that just changed and the new index vanilla hands
-- to onChange; the other two are read as picked. With no arguments (game start,
-- main menu) the stored values are used.
local function applyFromOptions(changed, sel)
    local baseIdx, accentIdx, sizeIdx
    if changed then
        baseIdx   = (changed == baseTheme   and tonumber(sel)) or pickedIdx(baseTheme)
        accentIdx = (changed == accentColor and tonumber(sel)) or pickedIdx(accentColor)
        sizeIdx   = (changed == textSize    and tonumber(sel)) or pickedIdx(textSize)
    else
        baseIdx, accentIdx, sizeIdx = baseTheme:getValue(), accentColor:getValue(), textSize:getValue()
    end

    local base   = baseKeys[baseIdx or 1]     or "dark"
    local accent = (accentIdx and accentKeys[accentIdx]) or ZeD.DEFAULT_ACCENT
    local size   = sizeKeys[sizeIdx or 1]     or "small"

    -- the see-through values go in with the theme: applyTheme sets the surfaces' alpha from its theme's pick,
    -- before the text colours are solved against them (the windows' own palettes follow)
    for i, k in ipairs(baseKeys) do
        local o = seeOpts[k]
        local si = (changed == o and tonumber(sel)) or (changed and pickedIdx(o)) or o:getValue()
        local see = (seeKeys[si or 0] or ((i == 1) and 90 or 100)) / 100   -- (a value that names no step: the default)
        if see ~= ZeD.surfacePicks[k] and ZeD_Window and ZeD_Window.clearPaletteCache then ZeD_Window.clearPaletteCache() end
        ZeD.surfacePicks[k] = see
    end
    -- the status colors too: the windows' own palettes solve their status text shades from them
    local stIdx = (changed == statusColors and tonumber(sel)) or (changed and pickedIdx(statusColors)) or statusColors:getValue()
    local status = statusKeys[stIdx or 1] or "standard"
    if status ~= ZeD.currentStatus and ZeD_Window and ZeD_Window.clearPaletteCache then ZeD_Window.clearPaletteCache() end
    ZeD.currentStatus = status

    ZeD.applyTheme(base, accent, size)
end
-- ----- ON CHANGE -----
-- Fires when the player changes a value in the MODS tab (the new index comes
-- with it, so the change shows at once). onChangeApply fires at Apply, so a
-- value is also committed where there was no live preview.
local function onThemeChange(opt, sel) applyFromOptions(opt, sel) end
local function onThemeApply(opt, sel)
    applyFromOptions(opt, sel)
    copyThemeToCharacter()
end
baseTheme.onChange   = onThemeChange
accentColor.onChange = onThemeChange
textSize.onChange    = onThemeChange
baseTheme.onChangeApply   = onThemeApply
accentColor.onChangeApply = onThemeApply
textSize.onChangeApply    = onThemeApply
each(baseKeys, function(_, k) seeOpts[k].onChange, seeOpts[k].onChangeApply = onThemeChange, onThemeApply end)
statusColors.onChange      = onThemeChange
statusColors.onChangeApply = onThemeApply

--- The window box's menu and the Select wheel set these as ZeD setup does, and save at once
--- (no Apply there): see-through re-applies the theme with the new alpha. base: the base theme whose pick it is
--- (default: the one in use; the menu and the wheel pass their player's own)
function ZeD.Settings.setSeeThrough(i, base)
    i = tonumber(i)
    if not (i and seeKeys[i]) then return end
    local o = seeOpts[base or ZeD.currentBase] or seeOpts.dark
    o:setValue(i)
    applyFromOptions()
    saveModOptions()
end
function ZeD.Settings.setSolidInUse(on)
    solidInUse:setValue(on and 2 or 1)
    saveModOptions()
end
function ZeD.Settings.setHealthBlink(on)
    healthBlink:setValue(on and 2 or 1)
    saveModOptions()
end
function ZeD.Settings.setGridTint(on)
    gridTint:setValue(on and 2 or 1)
    saveModOptions()
end
function ZeD.Settings.setFocusStyle(key)
    for i, k in ipairs(focusKeys) do
        if k == key then focusStyle:setValue(i); saveModOptions(); return end
    end
end

-- Per-window accent: apply to the live window if it exists, and to the one the
-- next open restores. The saved window state carries its own accent which the
-- next open prefers, so the pick is written there too (Options wins over it).
local function setWindowAccent(getWin, pendingField, stateKey, idx)
    local key = accentKeys[tonumber(idx) or accentFollowIdx]   -- nil: follows Accent color
    local win = getWin and getWin()
    if win then win._accentKey = key end
    ZeD[pendingField] = key
    local player = getSpecificPlayer(0)
    if player then
        local md = player:getModData()
        local st = md.ZeD_WinState and md.ZeD_WinState[stateKey]
        if st then st.accentKey = key end
    end
end
local function onCharAccent(_, sel)
    setWindowAccent(ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow, "_pendingCharAccent", "char", sel)
end
local function onWorldAccent(_, sel)
    setWindowAccent(ZeD_WorldWindow and ZeD_WorldWindow.getWindow, "_pendingWorldAccent", "world", sel)
end
charAccent.onChange  = onCharAccent
charAccent.onChangeApply  = onCharAccent
worldAccent.onChange = onWorldAccent
worldAccent.onChangeApply = onWorldAccent

-- Glyph display: a copy of the pick kept on the character. Nothing reads the
-- copy back; ZeD_PadGlyphs reads the option itself (glyphKey, above).
glyphDisplay.onChange = function(_, sel)
    local key = glyphKeys[tonumber(sel) or glyphDisplay:getValue() or 1] or "auto"
    local player = getSpecificPlayer(0)
    if player then
        local md = player:getModData()
        md.ZeD_Gamepad = md.ZeD_Gamepad or {}
        md.ZeD_Gamepad.glyphDisplay = key
    end
end

-- Input mode lock: wire directly to the detector. "auto" clears the lock;
-- "kbm" / "gamepad" pin the mode. The detector's setLockedMode handles the
-- nil-vs-string semantics internally.
inputModeLock.onChange = function(_, sel)
    local key = inputLockKeys[tonumber(sel) or inputModeLock:getValue() or 1] or "auto"
    local player = getSpecificPlayer(0)
    if player then
        local md = player:getModData()
        md.ZeD_Gamepad = md.ZeD_Gamepad or {}
        md.ZeD_Gamepad.inputModeLock = key
    end
    if ZeD.Input and ZeD.Input.Detector and ZeD.Input.Detector.setLockedMode then
        if key == "auto" then
            ZeD.Input.Detector.setLockedMode(nil)
        else
            ZeD.Input.Detector.setLockedMode(key)
        end
    end
end

--- Sync a single window's accent to ModOptions + modData (the window box menu
--- and the windows' own accent pick-up call it).
--- A window with no accent key of its own follows the Accent color option.
function ZeD.Settings.syncWindowAccent(win)
    if not win then return end
    local key = win._accentKey
    -- Player 2 to 4's Character and World windows (split view): their accent goes on their own character only;
    -- the options page is the first player's
    local pn = (type(win.playerNum) == "number") and win.playerNum or 0
    if pn > 0 then
        local cw = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(pn)
        local ww = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn)
        if win ~= cw and win ~= ww then return end
        local p = getSpecificPlayer(pn)
        if p then
            local md = p:getModData()
            md.ZeD_Theme = md.ZeD_Theme or {}
            if win == cw then md.ZeD_Theme.charAccent = key else md.ZeD_Theme.worldAccent = key end
        end
        return
    end
    -- Determine which window this is and sync the correct ModOption
    local charWin = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow()
    local worldWin = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow()
    if win == charWin and charAccent then
        charAccent:setValue(windowAccentIndex(key))
        ZeD._pendingCharAccent = key
    elseif win == worldWin and worldAccent then
        worldAccent:setValue(windowAccentIndex(key))
        ZeD._pendingWorldAccent = key
    else
        return
    end
    -- Also persist to player modData (a copy that follows the options)
    local player = getSpecificPlayer(0)
    if player then
        local md = player:getModData()
        md.ZeD_Theme = md.ZeD_Theme or {}
        if win == charWin then md.ZeD_Theme.charAccent = key end
        if win == worldWin then md.ZeD_Theme.worldAccent = key end
    end
    saveModOptions()
end

-- The input mode lock from its stored value: "auto" leaves the detector alone
-- when it has no lock to clear (game start), `clear` also lifts a lock (discard).
local function applyInputLock(clear)
    if not (inputModeLock and ZeD.Input and ZeD.Input.Detector and ZeD.Input.Detector.setLockedMode) then return end
    local key = inputLockKeys[inputModeLock:getValue() or 1] or "auto"
    if key ~= "auto" then
        ZeD.Input.Detector.setLockedMode(key)
    elseif clear then
        ZeD.Input.Detector.setLockedMode(nil)
    end
end

-- The per-window accents the next open of each window starts from (nil: follow Accent color).
-- Each window also remembers its own accent in the character's saved window state, and
-- the next open prefers that over the pending value: with a character loaded, the saved
-- one is brought to the option's pick too, so a pick made at the main menu is not
-- overridden by the accent the window was last closed with.
local function applyWindowAccentsFromOptions()
    if charAccent then
        ZeD._pendingCharAccent = accentKeys[charAccent:getValue() or accentFollowIdx]
    end
    if worldAccent then
        ZeD._pendingWorldAccent = accentKeys[worldAccent:getValue() or accentFollowIdx]
    end
    local player = getSpecificPlayer(0)
    local ws = player and player:getModData().ZeD_WinState
    if ws then
        if ws.char then ws.char.accentKey = ZeD._pendingCharAccent end
        if ws.world then ws.world.accentKey = ZeD._pendingWorldAccent end
    end
end

-- Everything from the stored option values. The options window's discard runs this
-- (see hookOptionsDiscard below): the controls are back at the stored picks, but the
-- live preview of the discarded ones (theme, scale) would otherwise stay on screen.
function ZeD.Settings.reapplyFromOptions()
    applyScale()
    applyFromOptions()
    applyWindowAccentsFromOptions()
    local charWin = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow()
    local worldWin = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow()
    if charWin then charWin._accentKey = ZeD._pendingCharAccent end
    if worldWin then worldWin._accentKey = ZeD._pendingWorldAccent end
    applyInputLock(true)
    ZeD.Settings.forgetHeldCustom()   -- (the additions' hand picks held for Custom go with the discard)
end

-- The options window's DISCARD (and the footer's discard-and-stay, which goes through
-- it) puts the controls back but does not call the handlers above, so it is wrapped
-- once to re-apply the stored values afterwards. The window's file loads in its own
-- order, so the wrap is made when the menu or a game starts, not at file load.
local discardHooked = false
local function hookOptionsDiscard()
    if discardHooked or not (ZeD_MMOptions and ZeD_MMOptions.discard) then return end
    discardHooked = true
    local plainDiscard = ZeD_MMOptions.discard
    ZeD_MMOptions.discard = function(self, ...)
        local r = plainDiscard(self, ...)
        pcall(ZeD.Settings.reapplyFromOptions)
        return r
    end
end

-- ---------------------------------------------------------------------------
-- APPLY SAVED SETTINGS WHEN GAME STARTS
-- ModOptions:load() runs before OnGameStart, so combo boxes already have
-- the player's saved values by the time this fires. The mod options are the
-- one source for the theme, the accents and the gamepad choices: what the
-- player picks there applies to every character, and a copy kept in a
-- character's own data never overrides it.
-- ---------------------------------------------------------------------------
Events.OnGameStart.Add(function()
    hookOptionsDiscard()
    applyScale()   -- display preference: lives in the mod options, not in the save
    applyFromOptions()
    applyWindowAccentsFromOptions()   -- read by restoreCharState / restoreWorldState
    applyInputLock(false)
    ZeD.Settings.reconcileAdditions()   -- the additions' preset set to what the saved values make
end)

-- The main menu draws ZeD windows before any save loads: apply
-- the mod options there too. Vanilla's own OnMainMenuEnter handler builds the
-- options screen first, which loads the saved mod options.
Events.OnMainMenuEnter.Add(function()
    hookOptionsDiscard()
    applyScale()
    applyFromOptions()
    ZeD.Settings.reconcileAdditions()
end)

-- ---------------------------------------------------------------------------
-- CYCLING HELPER
-- The next entry of a list, wrapping at the end. The F-key shortcuts that
-- used it are gone: theme, accent and size cycle through the window box menu
-- and the controller's wheels instead. Nothing in ZeD calls it now; it stays
-- on ZeD.Settings for anything outside that still might.
-- ---------------------------------------------------------------------------

local function cycleNext(list, current)
    for i, v in ipairs(list) do
        if v == current then
            return list[(i % #list) + 1]
        end
    end
    return list[1]
end
ZeD.Settings.cycleNext = cycleNext

-- ---------------------------------------------------------------------------
-- (beta 21) THE FIRST-LAUNCH SETUP AND A SETUP CARRIED BETWEEN MACHINES
-- The director, Nov 18 2026: "Pick their own experience including settings with preview on first launch ... can be
-- skipped and they get the setup we default to", and "there should be a choice to load a previous setup". A setup
-- is every ZeD option's value, one "<option id>=<item>" line each, in Zomboid/Lua/ZeD_setup.txt: Save setup writes
-- it, Load a setup reads it (from this machine or copied from another). ZeD_MainMenuWelcome.lua is the window.
-- ---------------------------------------------------------------------------
ZeD.Settings.opts = opts
ZeD.Settings.SETUP_FILE = "ZeD_setup.txt"
--- The theme, accent, text size, see-through and status colors put on screen from the options as they stand.
function ZeD.Settings.applyThemeNow() applyFromOptions() end
--- ModOptions.ini written now.
ZeD.Settings.saveNow = saveModOptions

--- Every ZeD option's value to the setup file. True when it wrote.
function ZeD.Settings.saveSetup(file)
    local ok, w = pcall(function() return ZeD.Compat.fileWriter(file or ZeD.Settings.SETUP_FILE) end)
    if not (ok and w) then return false end
    local wrote = pcall(function()
        w:write("ZeD-GUI setup; <option id>=<item>\n")
        for _, o in ipairs(opts.data or {}) do   -- (PZAPI.ModOptions: the options in order, by id in .dict)
            local id = o.id
            local v = (o.type ~= "multipletickbox" and o.getValue) and o:getValue() or nil
            if id and v ~= nil and type(v) ~= "table" then w:write(tostring(id) .. "=" .. tostring(v) .. "\n") end
        end
    end)
    pcall(function() w:close() end)
    return wrote
end

--- True while a setup file is there to load.
function ZeD.Settings.hasSetup(file)
    local ok, r = pcall(function() return ZeD.Compat.fileReader(file or ZeD.Settings.SETUP_FILE) end)
    if ok and r then pcall(function() r:close() end); return true end
    return false
end

--- The setup file's values onto the options, the theme on screen and ModOptions.ini saved. The count it set, or nil.
function ZeD.Settings.loadSetup(file)
    local ok, r = pcall(function() return ZeD.Compat.fileReader(file or ZeD.Settings.SETUP_FILE) end)
    if not (ok and r) then return nil end
    local n = 0
    pcall(function()
        local l = r:readLine()
        while l do
            local id, v = l:match("^([%w_]+)=(.+)$")
            local o = id and opts.dict and opts.dict[id]
            -- (QA's bug hunt P2, Nov 20 2026: a hand-edited or broken file put any value onto any option, 99 for the
            -- UI scale and "abc" for a list, and saved it to ModOptions.ini. Only a value the option can hold is
            -- taken: a list takes a whole number from 1 to its length, a tick box true or false, a key 0 to 255. The
            -- rest is skipped.)
            local val
            if o and o.type == "combobox" then
                local i = tonumber(v)
                if i and i == math.floor(i) and i >= 1 and i <= #(o.values or {}) then val = i end
            elseif o and o.type == "tickbox" then
                if v == "true" then val = true elseif v == "false" then val = false end
            elseif o and o.type == "keybind" then   -- (the Nearby loot key, saved and then never read: QA's hunt c19-B4)
                local k = tonumber(v)
                if k and k == math.floor(k) and k >= 0 and k <= 255 then val = k end
            end
            if val ~= nil and o.setValue then
                if pcall(function() o:setValue(val) end) then n = n + 1 end
            end
            l = r:readLine()
        end
    end)
    pcall(function() r:close() end)
    applyFromOptions()
    saveModOptions()
    return n
end
