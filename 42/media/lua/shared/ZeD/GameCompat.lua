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

-- (42.23) what the game refuses to mods, by the name ZeD calls it by (a jar scan for disallowModCallers, Nov 30
-- 2026). With -debug each refusal is an error with a stack in the console, so on 42.23 these are not tried at
-- all; a refusal seen on any other version is remembered too (C.noteRefused), so it is tried once only.
C.REFUSED_4223 = {
    getSaveInfo = true, getLastPlayedDate = true, getTextureFromSaveDir = true, deleteSave = true,
    renameSavefile = true, setSavefilePlayer1 = true, showFolderInDesktop = true, checkSaveFolderExists = true,
    quitToDesktop = true, savePresetFile = true,
    initDefaultAnnotations = true, getFullSaveDirectoryTable = true,
    getSteamWorkshopStagedItems = true,   -- (builds a SteamWorkshopItem, whose constructor is refused: Dec 8 2026)
    -- (newSandboxOptions left the list Dec 9 2026: RC3 marks SandboxOptions' constructor AllowModCallers, and the
    -- preset getter it fell back to is refused there; an earlier 42.23 that refuses it is remembered on the first try.
    -- saveOptions left it Dec 23 2026 (punch 352): the released 42.23 writes options.ini for mods too, ConfigFile.write has
    -- no caller check; an earlier one that refuses it is remembered on the first try.
    -- serverSettingsLoad left it Dec 23 2026: the released 42.23 reads a server's files for mods, "serverModsRead")
}
C._refused = C._refused or {}

--- True when the game is known to refuse this call to mods (see C.REFUSED_4223).
function C.refuses(name)
    return C._refused[name] == true or (C.REFUSED_4223[name] == true and C.atLeast(42, 23))
end

--- Remembers that the game refused this call, when err is the refusal; returns whether it was.
function C.noteRefused(name, err)
    if C.isRefused(tostring(err)) then C._refused[name] = true; return true end
    return false
end

--- (42.23) The game refuses some save calls to any function in a mod file (LuaManager.disallowModCallers:
--- checkSaveFolderExists, getSaveInfo, getLastPlayedDate, getTextureFromSaveDir, deleteSave, renameSaveFile,
--- setSavefilePlayer1, showFolderInDesktop and others) with a SecurityException. True for that refusal.
function C.isRefused(err)
    return type(err) == "string" and err:find("is not available to mods", 1, true) ~= nil
end

--- True when the save folder "<mode><separator><name>" exists. 42.22 asks checkSaveFolderExists; where the
--- game refuses that to mods (42.23), the answer comes from the save list, which 42.23 also refuses to mods: the
--- game's own Load screen's list (ZeD.SaveAccess.keys).
function C.saveFolderExists(key)
    if not C.refuses("checkSaveFolderExists") then
        local ok, r = pcall(checkSaveFolderExists, key)
        if ok then return r == true end
        C.noteRefused("checkSaveFolderExists", r)
    end
    local want = string.lower(tostring(key):gsub("\\", "/"))
    local dirs = ZeD.SaveAccess and ZeD.SaveAccess.keys() or nil
    if type(dirs) ~= "table" then return false end
    for _, d in ipairs(dirs) do
        local s = string.lower(tostring(d):gsub("\\", "/"))
        if s == want or s:sub(-(#want + 1)) == "/" .. want then return true end
    end
    return false
end

--- Saves the game's options now, where the game lets a mod: 42.22 and the released 42.23 do; the 42.23 release
--- candidates refused it (ConfigFile.write called disallowModCallers), which is remembered on the first try. True when
--- it was written now.
function C.saveOptions()
    local core = getCore and getCore()
    if not core or C.refuses("saveOptions") then return false end
    local ok, err = pcall(function() core:saveOptions() end)
    if not ok and not C.noteRefused("saveOptions", err) then print("[ZeD] Compat.saveOptions: " .. tostring(err)) end
    return ok
end

--- The survival guide's "show at start-up" box, set and kept. Where saving options is refused to mods the
--- game's own handler for that box sets and saves it (SurvivalGuide:onClickShowSurvivalGuide, which also shows the
--- game's "Press F1" note when it is turned off, as it does without ZeD).
function C.setShowSurvivalGuide(on)
    if C.refuses("saveOptions") and SurvivalGuide and SurvivalGuide.onClickShowSurvivalGuide then
        -- (Dec 1 2026, QA rt_media) the game's tick box also pops its "Press F1" notice when the option goes off; ZeD's
        -- own box has no notice, and the notice left a prompt on top that took the next Escape from the guide book.
        -- Its dialog is held back for this one call only.
        local MD = ISModalDialog
        local keepNew = MD and MD.new
        if keepNew then
            MD.new = function()
                return { initialise = function() end, addToUIManager = function() end, instantiate = function() end }
            end
        end
        local ok, err = pcall(function() SurvivalGuide.onClickShowSurvivalGuide(nil, 1, on) end)
        if keepNew then MD.new = keepNew end
        if ok then return end
        print("[ZeD] Compat.setShowSurvivalGuide: " .. tostring(err))
    end
    local core = getCore()
    core:setOptionShowSurvivalGuide(on)
    C.saveOptions()
end

--- (42.23) True when each mod's files are its own: getModStorage is there, and a mod's getFileReader /
--- getFileWriter / listFilesInZomboidLuaDirectory go to Zomboid/mod_storage/<its id>/ (reading falls back to
--- the old file in Zomboid/Lua; writing never goes there). One mod then cannot read or empty another's files.
function C.perModStorage()
    return getModStorage ~= nil
end

-- ZeD's own files (punch 314). 42.23 logs a notice for each getFileReader / getFileWriter a mod calls ("use
-- getModStorage():writer(name) or appender(name) instead") and may refuse them later. Its ModStorage writes the
-- same folder the old calls already go to there (Zomboid/mod_storage/<mod id>), and its reader falls back to the
-- old file in Zomboid/Lua as theirs does, so settings carry over either way. Both answer the same writer (write,
-- writeln, close: LuaFileWriter) and reader (readLine, close: BufferedReader). 42.22 has no getModStorage: the old
-- calls. The storage is the calling mod's (the game reads it off the Lua stack), kept once found.
-- (Dec 17 2026, a player's Mods screen on 42.23.0: folders would not open, close or take a mod) The game finds
-- the calling mod by walking the Lua stack, and on the Mods screen it found the game's own MainScreen frame, not
-- ZeD's, so getFileWriter was refused ("only for mods") and nothing was written. The storage is therefore taken
-- once while this file loads, when ZeD's own loading frame is the one on the stack; its writer and reader never
-- look at the stack again. Asked again later only if that first ask found none.
local _ms = nil
local function modStorage()
    if _ms then return _ms end
    if getModStorage == nil then return nil end
    local ok, ms = pcall(getModStorage)
    if ok and ms then _ms = ms end
    return _ms
end
modStorage()

--- A reader for one of ZeD's files (nil when there is none), from the mod's storage where the game has one.
function C.fileReader(name)
    local ms = modStorage()
    if ms then
        local ok, r = pcall(function() return ms:reader(name) end)
        if ok then return r end
    end
    return getFileReader(name, false)
end

--- True when one of ZeD's files is there, whether or not it can be read now; nil where the game cannot say (42.22).
function C.fileThere(name)
    local ms = modStorage()
    if not ms then return nil end
    local ok, r = pcall(function() return ms:exists(name) end)
    if ok then return r == true end
    return nil
end

--- A writer for one of ZeD's files, emptied first (append: added to the end), in the mod's storage where the
--- game has one.
function C.fileWriter(name, append)
    local ms = modStorage()
    if ms then
        local ok, w = pcall(function() if append then return ms:appender(name) end return ms:writer(name) end)
        if ok and w then return w end
    end
    return getFileWriter(name, true, append and true or false)
end

--- A new SandboxOptions. 42.23 RC3 allows SandboxOptions.new to mods again (AllowModCallers). Earlier 42.23 refused it (its constructor loads the Apocalypse preset
--- through loadGameFile, which disallowModCallers guards); there the game's own preset getter makes it
--- (SandboxOptionsScreen:getSandboxPreset, which builds and loads a preset's options), Apocalypse's values in
--- it as the constructor's would be. nil when neither can.
function C.newSandboxOptions()
    if not C.refuses("newSandboxOptions") then
        local ok, o = pcall(function() return SandboxOptions.new() end)
        if ok and o then return o end
        C.noteRefused("newSandboxOptions", o)
    end
    if SandboxOptionsScreen and SandboxOptionsScreen.getSandboxPreset then
        local ok, p = pcall(function() return SandboxOptionsScreen.getSandboxPreset(nil, "Apocalypse") end)
        if ok and p and p.options then return p.options end
        if not ok then print("[ZeD] Compat.newSandboxOptions: " .. tostring(p)) end
    end
    return nil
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
