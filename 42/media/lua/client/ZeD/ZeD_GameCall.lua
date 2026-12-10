-- ZeD-UI/42/media/lua/client/ZeD/ZeD_GameCall.lua
-- ============================================================================
-- THE GAME'S OWN MENU FUNCTIONS, RUN BY THE GAME (Dec 9 2026). Client.
--
-- 42.23 RC3 refuses the save calls (getSaveDirectory, getSaveInfo, createWorld,
-- checkSaveFolderExists, manipulateSavefile, deleteSave and more, 22 in all) when
-- ANY function from a mod file is anywhere on the Lua stack below the call
-- (LuaManager.disallowedModFrame walks the whole stack; RC2 looked only at the
-- nearest function). So the game's own Continue, Load, New game, spawn pick and
-- character finish all fail when ZeD's code started them, even though the game's
-- own code makes the call.
--
-- The way round: the game itself starts the function, with no Lua under it. Each
-- interface element's update is called by the engine straight from Java
-- (UIElement.update, about 10 times a second, hidden or not). A plain game button
-- is put in the interface list with its update set to the game's own
-- ISButton.forceClick, its onclick to the game's function and its target and
-- arguments to what ZeD would have passed: the engine runs forceClick, forceClick
-- runs the function, and the stack holds only the game's own code. A child of the
-- button, updated right after it in the same pass, takes the button away again and
-- calls back, so each call runs once. The button's click sound is turned off (an
-- empty name, which the game's sound call skips).
--
--   GC.call(target, fn, args, opts)
--       runs fn(target, button, args[1] .. args[4]) by the game. opts.fields go onto the
--       button (it is the second argument: internal = "NEXT" for an onOptionMouseDown,
--       "YES" for a question's answer). opts.done() runs after. Before 42.23 the call
--       is made at once, the same way.
-- ============================================================================
require "ISUI/ISUIElement"
require "ISUI/ISButton"

ZeD = ZeD or {}
ZeD.GameCall = ZeD.GameCall or {}
local GC = ZeD.GameCall
-- (QA, Dec 9 2026 on RC3: Continue or Play that reloads the game's Lua leaves this button in the list one more
-- pass, and finish then runs in the old Lua, whose globals are gone ("tried to call nil"). What finish needs is held
-- here, and finish only switches the button off when ZeD is not this file's any more.)
local pcall, print, tostring = pcall, print, tostring
local function idle() end

-- the game's own click, kept before anything can wrap it
GC._force = GC._force or (ISButton and ISButton.forceClick)

--- True where the game refuses its save calls to anything a mod started (42.23 and later).
function GC.needed()
    return ZeD.Compat and ZeD.Compat.atLeast and ZeD.Compat.atLeast(42, 23) or false
end

local function finish(b, done, s)
    if s then s.update = idle end
    if b._zedGcDone then return end
    b._zedGcDone = true
    -- (QA, Dec 9 2026 on RC3: rawset here failed in the game ("tried to call nil"), so the button stayed and pressed
    -- again every pass. Nothing here can fail before the button is dead: switched off first (forceClick returns on a
    -- disabled button), its update put back to the class's by a plain assignment, then taken off the list.)
    b.enable = false
    b.update = idle
    -- (only reads here: a missing global reads as nil, and the debug game prints even a caught error's stack)
    local z = ZeD
    local gone = (z == nil) or (z.GameCall ~= GC)
    if gone then return end   -- (the game reloaded its Lua: the old list and the old screens went with it)
    pcall(function() b:removeFromUIManager() end)
    if done then
        local ok, err = pcall(done)
        if not ok then print("[ZeD] GameCall: after the game's call: " .. tostring(err)) end
    end
end

function GC.call(target, fn, args, opts)
    if type(fn) ~= "function" then return false end
    args, opts = args or {}, opts or {}
    if not (GC.needed() and GC._force and ISButton and ISUIElement) then
        local b = {}
        for k, v in pairs(opts.fields or {}) do b[k] = v end
        local ok, err = pcall(fn, target, b, args[1], args[2], args[3], args[4])
        if not ok then print("[ZeD] GameCall: " .. tostring(err)) end
        if opts.done then pcall(opts.done) end
        return ok
    end
    local b = ISButton:new(-100, -100, 0, 0, "", target, fn)
    b:initialise()
    b:instantiate()
    b.sounds = { activate = "" }
    b.onClickArgs = { args[1], args[2], args[3], args[4] }
    for k, v in pairs(opts.fields or {}) do b[k] = v end
    b.update = GC._force
    local s = ISUIElement:new(0, 0, 0, 0)
    s:initialise()
    s:instantiate()
    s.update = function(self) finish(b, opts.done, self) end
    b:addChild(s)
    b:addToUIManager()
    return true
end

--- The game's own main menu item handler (MainScreen.onMenuItemMouseDownMainMenu as the game made it, kept by
--- ZeD_MainMenuOptions.lua before ZeD stands in front of it), run by the game: Continue, Load and the rest reach
--- the save calls.
function GC.item(item)
    local fn = MainScreen and MainScreen._zedItemOrig
    if type(fn) ~= "function" then return false end
    return GC.call(item, fn)
end

print("[ZeD] GameCall: loaded")
