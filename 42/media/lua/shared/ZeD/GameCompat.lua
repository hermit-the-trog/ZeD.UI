-- ZeD-UI/42/media/lua/shared/ZeD/GameCompat.lua
-- ============================================================================
-- GAME VERSION DIFFERENCES, in one place. Shared; small checks that let one
-- ZeD build run on the stable game (42.22) and the Pre-Release (42.23) alike.
-- Each check asks the game whether a call exists before making it, so nothing
-- here depends on reading the version number.
-- ============================================================================
ZeD = ZeD or {}
ZeD.Compat = ZeD.Compat or {}
local C = ZeD.Compat

--- True when the running game is at least major.minor (42.23: atLeast(42, 23)). Read once; false when the
--- game cannot say, so a newer rule never switches on by mistake on an older game.
function C.atLeast(major, minor)
    if C._ver == nil then
        C._ver = false
        pcall(function()
            local v = getCore():getGameVersion()
            C._ver = { v:getMajor(), v:getMinor() }
        end)
    end
    if not C._ver then return false end
    local ma, mi = C._ver[1], C._ver[2]
    return ma > major or (ma == major and mi >= minor)
end

--- True when a walkie-talkie or radio on the belt (the hotbar) works without being in the hands: 42.23 and later
--- (vanilla's ISRadioAndTvMenu and ISRadioWindow test getEquipWornOrHotbarParent). Older games want it in hand.
function C.beltRadios()
    return C.atLeast(42, 23)
end

--- (42.23) The game refuses some save calls to any function in a mod file (LuaManager.disallowModCallers:
--- checkSaveFolderExists, getSaveInfo, getLastPlayedDate, getTextureFromSaveDir, deleteSave, renameSaveFile,
--- setSavefilePlayer1, showFolderInDesktop and others) with a SecurityException. True for that refusal.
function C.isRefused(err)
    return type(err) == "string" and err:find("is not available to mods", 1, true) ~= nil
end

--- True when the save folder "<mode><separator><name>" exists. 42.22 asks checkSaveFolderExists; where the
--- game refuses that to mods, the answer comes from the save list (getFullSaveDirectoryTable), which it allows.
function C.saveFolderExists(key)
    local ok, r = pcall(checkSaveFolderExists, key)
    if ok then return r == true end
    local want = string.lower(tostring(key):gsub("\\", "/"))
    local okD, dirs = pcall(getFullSaveDirectoryTable)
    if not (okD and type(dirs) == "table") then return false end
    for _, d in ipairs(dirs) do
        local s = string.lower(tostring(d):gsub("\\", "/"))
        if s == want or s:sub(-(#want + 1)) == "/" .. want then return true end
    end
    return false
end

--- Saves the game's options now where the game lets a mod (42.22). 42.23 refuses Core.saveOptions to mods
--- (ConfigFile.write calls disallowModCallers); there the option is already set on Core, and the game writes
--- options.ini itself when it quits, so it is kept all the same. True when it was written now.
function C.saveOptions()
    local core = getCore and getCore()
    if not core then return false end
    local ok, err = pcall(function() core:saveOptions() end)
    if not ok and not C.isRefused(tostring(err)) then print("[ZeD] Compat.saveOptions: " .. tostring(err)) end
    return ok
end

--- True when the game's videos should play. 42.22 has a Video Effects option
--- (Core.getOptionDoVideoEffects); 42.23 removed it and always plays them, so
--- with the option gone the answer is yes.
function C.videoEffectsOn()
    local core = getCore and getCore()
    if not core or not core.getOptionDoVideoEffects then return true end
    local ok, on = pcall(function() return core:getOptionDoVideoEffects() end)
    if not ok then return true end
    return on and true or false
end
