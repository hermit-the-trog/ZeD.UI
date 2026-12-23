-- ZeD-UI/42/media/lua/client/ZeD/Overrides/Prompts.lua
-- ============================================================================
-- VANILLA'S POP-UPS (override, client; ZeD_Prompt.lua and ZeD_Keyboard.lua
-- draw them)
--
-- Vanilla builds every question, note and text box through a handful of
-- classes; their :new is the entry point. Called on the class itself
-- (ISModalDialog:new(...)), each now returns a ZeD prompt that keeps vanilla's
-- contract (same fields, same answers to the same callbacks). A subclass that
-- builds through the parent (SomeDialog = ISModalDialog:derive, then
-- ISModalDialog.new(self, ...)) still gets vanilla's, untouched, and so does
-- everything when the ZeD prompt cannot be built. Each hook keeps the vanilla
-- :new once (_zedOrigNew, behind _zedPromptHooked), so a Lua reload never
-- wraps the wrapper.
--
--   ISModalDialog:new       question (Yes / No) or note (OK)
--   ISModalRichText:new     formatted text: a long note, or a question
--   ISTextBox:new           a field with OK / Cancel
--   ISAlarmClockDialog:new  Set Alarm (an alarm clock or watch in your bags)
--   ISBombTimerDialog:new   Set Timer (a pipe bomb or timed trap)
--   OnScreenKeyboard.Show   the controller keyboard
--
-- Escape answers No / Cancel (OK on a note) and Enter the main answer of the
-- prompt on top, before Escape can open the pause menu (vanilla's
-- ToggleEscapeMenu is re-registered behind this check).
-- ============================================================================

require "ISUI/ISModalDialog"
require "ISUI/ISModalRichText"
require "ISUI/ISCollapsableModalRichText"
require "ISUI/ISTextBox"
require "ISUI/ISAlarmClockDialog"
require "ISUI/ISBombTimerDialog"
require "ISUI/ISOnScreenKeyboard"
require "ZeD/ZeD_Prompt"
require "ZeD/ZeD_Keyboard"
require "ZeD/SafeMode"

-- (in safe mode every pop-up and the keyboard are vanilla's: SafeMode.lua)
local function ready()
    return ZeD and ZeD.T and ZeD.T.px and ZeD.Prompt and ZeD_Prompt ~= nil and not ZeD.Safe.on()
end

-- cls:new(...) -> the ZeD prompt when called on the class itself. The prompt keeps the name
-- of the other mod that opened it (ZeD.Messages.caller: nil for the game and ZeD), so its
-- note can be kept in Messages and its answer copied there (ZeD_Messages.lua). onlyKept:
-- a class built as a ZeD prompt only when its note is about to be kept (else vanilla's).
local hooked = {}   -- the classes ZeD wraps (rewrap checks them)
local function hookNew(cls, name, build, onlyKept)
    if type(cls) ~= "table" or cls._zedPromptHooked then return end
    cls._zedPromptHooked = true
    local orig = cls.new
    cls._zedOrigNew = orig
    hooked[#hooked + 1] = cls
    -- another mod may set cls.new after this (Neat Rocco's UI does, from its options): rewrap
    -- then wraps that one, so ZeD's prompt and Messages still come first
    -- (a mod that wraps the usual way holds ZeD's function, so calling its wrapper comes back here: each time round
    -- the one below answers, the game's own last. Without it the two called each other without end, and a question
    -- asked in safe mode froze the game: Hardship: Bonds. _zedOrigNew stays the game's own. Dec 22 2026)
    local under, depth = { orig }, 0
    cls._zedSetOrig = function(f)
        for i = #under, 1, -1 do
            if under[i] == f then for k = #under, i + 1, -1 do under[k] = nil end; return end
        end
        under[#under + 1] = f
    end
    local function callUnder(self, ...)
        local f = under[math.max(1, #under - depth)]
        depth = depth + 1
        local ok, o = pcall(f, self, ...)
        depth = depth - 1
        if not ok then error(o, 0) end
        return o
    end
    cls._zedPromptNew = function(self, ...)
        if self == cls and ready() then
            local src = nil
            if ZeD.Messages and ZeD.Messages.caller then
                local okS, s = pcall(ZeD.Messages.caller)
                if okS then src = s end
            end
            if onlyKept and not (src and onlyKept(src, ...)) then return callUnder(self, ...) end
            local ok, o = pcall(build, ...)
            if ok and o then o._zedSource = src; return o end
            if not ok then print("[ZeD] Prompts: " .. name .. " kept vanilla's: " .. tostring(o)) end
        end
        return callUnder(self, ...)
    end
    cls.new = cls._zedPromptNew
end

local function rewrap()
    for i = 1, #hooked do
        local cls = hooked[i]
        local cur = cls.new
        if cur ~= cls._zedPromptNew and type(cur) == "function" then
            cls._zedSetOrig(cur)
            cls.new = cls._zedPromptNew
        end
    end
end

-- Safe mode: vanilla's Show would reuse the ZeD keyboard left in
-- OnScreenKeyboard.instance, so put that one away and let vanilla build its own
local function dropZedKeyboard()
    local kb = OnScreenKeyboard.instance
    if not (kb and ZeD.Keyboard and kb == ZeD.Keyboard.instance) then return end
    pcall(function() if kb:isReallyVisible() then kb:hide() end end)
    OnScreenKeyboard.instance = nil
end

local function hookKeyboard()
    if not OnScreenKeyboard or OnScreenKeyboard._zedHooked then return end
    OnScreenKeyboard._zedHooked = true
    local origShow = OnScreenKeyboard.Show
    -- IsVisible / Hide / GetCurrentText are vanilla's: they ask OnScreenKeyboard.instance,
    -- which is the ZeD keyboard once it has been shown
    OnScreenKeyboard.Show = function(playerNum, textEntryBox, joypadData)
        if ZeD.Safe.on() then
            dropZedKeyboard()
            return origShow(playerNum, textEntryBox, joypadData)
        end
        if OnScreenKeyboard.IsVisible() then return OnScreenKeyboard.instance end
        if ready() and ZeD.Keyboard and ZeD.Keyboard.get then
            local ok, k = pcall(function()
                local kb = ZeD.Keyboard.get()
                OnScreenKeyboard.instance = kb
                local shown = kb:show(playerNum, textEntryBox, joypadData)
                -- (Nov 14 2026, punch list 215: the inventory's Filter field opened the keyboard and left the pad
                -- on the window, so no key could be typed and B never closed it. The keyboard takes the pad when
                -- it opens, as vanilla's does; its hide gives the pad back to what had it.)
                local jd = joypadData or (JoypadState and JoypadState.players and JoypadState.players[(playerNum or 0) + 1])
                if shown then shown._zedPrev = jd and jd.focus ~= shown and jd.focus or nil end
                if shown and jd and jd.focus ~= shown then
                    shown.prevFocus = jd.focus
                    jd.focus = shown
                    if updateJoypadFocus then updateJoypadFocus(jd) end
                end
                return shown
            end)
            if ok and k then return k end
            print("[ZeD] Prompts: keyboard kept vanilla's: " .. tostring(k))
            OnScreenKeyboard.instance = nil
        end
        return origShow(playerNum, textEntryBox, joypadData)
    end
end

-- Escape / Enter for the prompt on top
local function isEscape(key)
    if key == Keyboard.KEY_ESCAPE then return true end
    local ok, r = pcall(function() return getCore():isKey(KeybindId.MAIN_MENU, key) end)
    return ok and r or false
end

-- the handler that was current when ZeD stepped in (vanilla's, or another mod's
-- wrapper of it): ZeD's onKey passes every key on to it
local previousToggle = nil

local function onKey(key)
    -- safe mode: the keys are vanilla's pause menu toggle's alone, as before ZeD
    if ZeD.Safe.on() then
        if previousToggle then return previousToggle(key) end
        return
    end
    local P = ZeD and ZeD.Prompt
    local top = P and P.top and P.top()
    local ms = MainScreen and MainScreen.instance
    -- in game with the pause menu up, the keys stay the menu's
    local pauseUp = ms and ms.inGame and ms:isVisible()
    if top and not pauseUp then
        if isEscape(key) then top:answerCancel(); return end
        if key == Keyboard.KEY_RETURN or key == Keyboard.KEY_NUMPADENTER then
            if not (top.entry and top.entry:isFocused()) then top:pressPrimary(); return end
        end
    end
    -- (QA cb sweep, Nov 25 2026, B4) a cursor up (a build, Place item, paint) wins: the game's Escape drops the
    -- dragged thing before anything else (MainScreen.lua:1713-1716), so the takers are skipped and the key goes on
    -- to it. The recipe card, drawn in the last half second, took the first press and the cursor needed a second.
    local cell = getCell and getCell()
    local dragUp = cell ~= nil and cell:getDrag(0) ~= nil
    -- other ZeD surfaces that Escape puts away first (the seat chooser, the siren controller)
    if not pauseUp and not dragUp and isEscape(key) and ZeD.EscapeTakers then
        -- (one that fails is passed over, Dec 22 2026: an error in it kept Escape from the pause menu)
        for _, take in pairs(ZeD.EscapeTakers) do
            local ok, took = pcall(take)
            if ok and took then return end
            if not ok then ZeD.logOnce("Escape taker", took) end
        end
    end
    if not previousToggle then return end
    -- (Options with changes not applied asks before the pause screen shuts)
    local MM = ZeD.MainMenu
    if pauseUp and not dragUp and isEscape(key) and MM and MM.pauseHolds
        and MM.pauseHolds(function() ZeD.openPauseScreen() end) then return end   -- (by the key as it is then: Apply may have changed it)
    return previousToggle(key)
end

-- (Nov 15 2026, punch list 241, QA: ZeD setup from the controller wheel with Messages or the Survival Guide open only
-- closed that window: the wheel's way to the pause screen came through here and the Escape takers had it first.) The
-- pause screen itself, as the game opens it, with nothing of ZeD's in between: for a menu choice, not a key.
function ZeD.openPauseScreen()
    local key = getCore():getKey(KeybindId.MAIN_MENU)
    if key == 0 then key = Keyboard.KEY_ESCAPE end   -- (no key set for it: the game takes Escape then)
    if previousToggle then return previousToggle(key) end
    if ToggleEscapeMenu then return ToggleEscapeMenu(key) end
end

-- ZeD's handler becomes ToggleEscapeMenu itself, with the one that was current
-- behind it. A mod that loads later and wraps the global in the usual way
-- (remove it from the event, replace it, add the wrapper) then wraps ZeD's
-- handler and the chain stays single: the pause menu cannot toggle twice.
local function hookKeys()
    if _G._zedPromptKeys then return end
    if not (ToggleEscapeMenu and Events and Events.OnKeyPressed and Events.OnKeyPressed.Remove) then return end
    _G._zedPromptKeys = true
    previousToggle = ToggleEscapeMenu
    Events.OnKeyPressed.Remove(previousToggle)
    ToggleEscapeMenu = onKey
    Events.OnKeyPressed.Add(ToggleEscapeMenu)
end

-- (Dec 23 2026: a controller's Start never comes through onKey: the game's own pause button shuts the pause screen by
-- itself, so changes in Options and Sandbox options still went without a word.) It asks as Escape does.
local function hookStart()
    local C = JoypadControllerData
    if not (C and type(C.onPauseButtonPressed) == "function") or C._zedPauseHooked then return end
    C._zedPauseHooked = true
    local orig = C.onPauseButtonPressed
    C.onPauseButtonPressed = function(self)
        local MM = ZeD.MainMenu
        if MM and MM.pauseHolds and not ZeD.Safe.on() then
            -- (the controller may be gone by the time the question is answered with the mouse: Escape's way then)
            local go = function() if self.joypad then orig(self) else ZeD.openPauseScreen() end end
            if MM.pauseHolds(go, true) then
                -- (Dec 23 2026: Escape opens the pause screen for the keyboard, and a controller that was in a window of
                -- ZeD's stays there: its Start brought a question it could not answer. It comes to the pause screen, as
                -- the one that opened it does, unless another controller has it. QA's leave-3. Not when that Start was the
                -- answer and the pause screen is shut by now; and the answer it stands on stays the one it stands on)
                local jd, m = self.joypad, MainScreen and MainScreen.instance
                if jd and m and m:isVisible() and not (JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad()) then
                    local w = MM.window and MM.window(m)
                    local on = w and w.focusId
                    jd.inMainMenu = true
                    jd.focus = m
                    updateJoypadFocus(jd)
                    if w then w.focusId = on end
                end
                return
            end
        end
        return orig(self)
    end
end

-- VANILLA'S ABOUT MODS WARNING
-- ModSelector.showNagPanel: once per game run, the first time the Mods screen (or Load
-- Game's mods) opens, vanilla's ISModsNagPanel (a black 650x400 panel, Spiffo with his
-- stop sign) drew over ZeD's Mods window; ZeD's own MM.openMods asks for it as vanilla's
-- screen does. Now a ZeD note: vanilla's title as the heading, vanilla's words, one OK,
-- centred as vanilla's, vanilla's once-per-run flag kept, and the main menu's controller
-- holds it (and gets the menu back) as it held vanilla's. Safe mode, the welcome-message
-- debug option, or a prompt that cannot be built: vanilla's own panel.
local function hookNag()
    if not (ModSelector and type(ModSelector.showNagPanel) == "function") or ModSelector._zedNagHooked then return end
    ModSelector._zedNagHooked = true
    local orig = ModSelector.showNagPanel
    ModSelector.showNagPanel = function()
        if not ready() then return orig() end
        local core = getCore()
        if core:isModsPopupDone() then return end
        local offOk, off = pcall(function() return getDebug() and getDebugOptions():getBoolean("UI.DisableWelcomeMessage") end)
        if offOk and off then return end
        -- (No Welcome Window presses the game's OK as the panel draws: ZeD's note stays away for it too)
        local panel = ISModsNagPanel
        if panel and ZeD.StepAside and ZeD.StepAside.ownerOfFn(panel.render) then core:setModsPopupDone(true); return end
        local ok, err = pcall(function()
            local w, h = 650, 400
            local sw, sh = core:getScreenWidth(), core:getScreenHeight()
            local title = (ZeD.Atoms and ZeD.Atoms.textCase or tostring)(getText("UI_ModsNagPanel_Title"))
            local body = "<H1>" .. title .. "<BR>" .. getText("UI_ModsNagPanel_Text")
            -- through the hook above: a ZeD prompt (vanilla's class comes back without a kind)
            local o = ISModalRichText:new((sw - w) / 2, (sh - h) / 2, w, h, body, false, nil, nil, nil)
            if not (o and o.kind == "rich") then error("not a ZeD prompt") end
            o._zedModsNag = true
            o:initialise()
            o:addToUIManager()
            core:setModsPopupDone(true)
            local jd = JoypadState and JoypadState.getMainMenuJoypad and JoypadState.getMainMenuJoypad()
            if jd then
                o.prevFocus = jd.focus
                jd.focus = o
                updateJoypadFocus(jd)
            end
        end)
        if not ok then
            print("[ZeD] Prompts: About Mods kept vanilla's: " .. tostring(err))
            return orig()
        end
    end
end

local function apply()
    if not ZeD_Prompt then return end
    hookNag()
    local P = ZeD.Prompt
    hookNew(ISModalDialog, "question", P.question)
    hookNew(ISModalRichText, "rich text", P.rich)
    -- vanilla's collapsible rich-text note (Horse Mod's warning): a ZeD prompt only when it is
    -- another mod's note that Messages keeps; every other use stays vanilla's window
    if ISCollapsableModalRichText then
        hookNew(ISCollapsableModalRichText, "collapsible rich text", P.rich, function(src, x, y, w, h, text, yesno)
            return not yesno and ZeD.Messages.wouldKeep(src)
        end)
    end
    hookNew(ISTextBox, "text box", P.textBox)
    hookNew(ISAlarmClockDialog, "alarm", P.alarm)
    hookNew(ISBombTimerDialog, "timer", P.timer)
    hookKeyboard()
    hookKeys()
    hookStart()
    if not _G._zedPromptsAnnounced then
        _G._zedPromptsAnnounced = true
        print("[ZeD] Overrides/Prompts: vanilla's pop-ups and keyboard open as ZeD prompts")
    end
end

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(apply) end
apply()
-- (a cheap look each frame, in game and at the main menu)
if Events and Events.OnTick then Events.OnTick.Add(rewrap) end
if Events and Events.OnFETick then Events.OnFETick.Add(rewrap) end
