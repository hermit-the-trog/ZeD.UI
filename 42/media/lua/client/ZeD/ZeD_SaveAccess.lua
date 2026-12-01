-- ZeD-UI/42/media/lua/client/ZeD/ZeD_SaveAccess.lua
-- ============================================================================
-- SAVES, THROUGH THE GAME'S OWN LOAD SCREEN WHERE THE GAME ASKS FOR IT. Client.
--
-- 42.23 refuses a set of save calls to functions in mod files (getSaveInfo,
-- getLastPlayedDate, getTextureFromSaveDir, deleteSave, renameSaveFile,
-- setSavefilePlayer1, showFolderInDesktop and more): LuaManager
-- .disallowModCallers throws "... is not available to mods" when the nearest
-- Lua function on the stack comes from a mod. The game's own Load screen
-- (LoadGameScreen, built hidden behind the main menu at boot) still makes
-- them. So each call here is tried directly first, as on 42.22; when the game
-- refuses it, the same work goes through that screen's own functions, the ones
-- its buttons run: its save list (setSaveGamesList), its settings panel's
-- player pick, rename and folder (ConfigPanel), and its delete (the Yes of its
-- delete question). The director's call, Nov 30 2026 (and a question to The
-- Indie Stone on whether this is how they want a UI mod to do it).
--
-- What has no such function stays empty on 42.23: the save's picture
-- (getTextureFromSaveDir, which only the game's info panel's drawing asks).
-- ============================================================================
ZeD = ZeD or {}
ZeD.SaveAccess = ZeD.SaveAccess or {}
local SA = ZeD.SaveAccess

-- the call made directly, as on 42.22: done (true when it ran), its result, and refused (true when the game
-- refuses it to mods). A call the game is known to refuse is not tried (each try logs an error with -debug).
local function direct(name, fn)
    local C = ZeD.Compat
    if C and C.refuses(name) then return false, nil, true end
    local ok, r = pcall(fn)
    if ok then return true, r, false end
    return false, nil, (C and C.noteRefused(name, r)) or false
end

-- the game's Load screen, hidden behind the main menu (nil in game, or before the menu is built)
local function loadScreen()
    local m = MainScreen and MainScreen.instance
    local ls = m and m.loadScreen
    if ls and ls.listbox and ls.configPanel then return ls end
    return nil
end

local function sameKey(a, b)
    return string.lower(tostring(a):gsub("\\", "/")) == string.lower(tostring(b):gsub("\\", "/"))
end

-- ---------------------------------------------------------------------------
-- READING
-- ---------------------------------------------------------------------------
-- the game's list, read through its Load screen: { [folder key] = its entry }, refreshed by SA.reread
local cache = nil

--- Rebuilds the game's own save list (LoadGameScreen:setSaveGamesList, which reads each save's info and
--- last-played date) and keeps its entries. Only needed where the direct calls are refused.
function SA.reread()
    -- (the game builds its Load screen with the main menu: asked before that, nothing is kept, so the next ask
    -- tries again)
    local ls = loadScreen()
    if not ls then cache = nil; return {} end
    cache = {}
    local ok, err = pcall(function() ls:setSaveGamesList() end)
    if not ok then print("[ZeD] SaveAccess: the game's save list could not be read: " .. tostring(err)) end
    for k, e in pairs(ls.listCache or {}) do cache[k] = e end
    return cache
end

--- Every save folder's key ("<mode>/<name>"), in the game's order (getFullSaveDirectoryTable). 42.23 refuses
--- that to mods too (it calls getSaveDirectory): there the keys are the game's Load screen list's rows.
function SA.keys()
    local done, dirs, refused = direct("getFullSaveDirectoryTable", function() return getFullSaveDirectoryTable() end)
    if done then return type(dirs) == "table" and dirs or {} end
    if not refused then return {} end
    SA.reread()
    local out = {}
    local ls = loadScreen()
    for _, it in ipairs(ls and ls.listbox.items or {}) do out[#out + 1] = it.text end
    return out
end

--- Forgets the list read through the game's Load screen (the next refused read rebuilds it).
function SA.forget() cache = nil end

--- True when this game lets ZeD read saves now: directly (42.22), or through the game's Load screen, built.
function SA.ready()
    if not (ZeD.Compat and ZeD.Compat.refuses("getSaveInfo")) then return true end
    return loadScreen() ~= nil
end

local function cached(key)
    local list = cache or SA.reread()
    local e = list[key]
    if e then return e end
    for k, v in pairs(list) do if sameKey(k, key) then return v end end
    return nil
end

--- The save's info table, as getSaveInfo gives it (gameMode, saveName, mapName, activeMods, playerAlive,
--- players, worldVersion), or nil.
function SA.info(key)
    local done, info, refused = direct("getSaveInfo", function() return getSaveInfo(key) end)
    if done then return type(info) == "table" and info or nil end
    if not refused then return nil end
    return cached(key)
end

--- When the save was last played (getLastPlayedDate's value), or nil.
function SA.lastPlayed(key)
    local done, played, refused = direct("getLastPlayedDate", function() return getLastPlayedDate(key) end)
    if done then return played end
    if not refused then return nil end
    local e = cached(key)
    return e and e.lastPlayed or nil
end

--- The save's picture, or nil (42.23 has no game function a mod can ask for it through).
function SA.thumb(key, light)
    local done, t = direct("getTextureFromSaveDir", function() return getTextureFromSaveDir("thumb.png", key) end)
    if done then return t end
    -- (42.23) ZeD's own picture of the save (SA.capture), loaded once per save; light (a list row's small picture):
    -- only one already loaded, as a 4K picture's first load stalls a frame (QA's probe: about 215 ms)
    return SA.ownPicture(key, light)
end

-- ---------------------------------------------------------------------------
-- ZeD'S OWN SAVE PICTURES (punch list 276, the director, Nov 30 2026: "I don't care about the picture they take. We
-- take our own." and "it'll pretty much take it at the same time the vanilla game does"). Where the game refuses its
-- save picture to mods (42.23), ZeD takes one: as the pause screen opens in a game of one's own, the interface hidden
-- for the shot (as the game's own hide-UI key does), into Zomboid/Screenshots under a name made from the save, so each
-- save has one picture and the next replaces it (Core.TakeFullScreenshot writes the name given; QA's probe). The Load
-- list and the Continue card read it back from there (getTexture with the absolute path loads it; QA's probe).
-- ---------------------------------------------------------------------------
local pics = {}   -- key -> texture, or false when there is none
local stale = {}  -- key -> true when a new picture was taken since its texture loaded (the game keeps textures by
                  -- path: the same name again would show the old one until reloaded from its file)

-- the picture's file name for a save key ("<mode>/<world>")
local function picName(key)
    return "ZeD_save_" .. string.gsub(tostring(key), "[^%w%-%.]", "_") .. ".png"
end
SA.picName = picName

local function picPath(key)
    -- getMyDocumentFolder is static on Core (not on getCore()'s instance): the game's own screens call
    -- Core.getMyDocumentFolder() (WorkshopSubmitScreen); the global form is the fallback
    local ok, doc = pcall(function() return Core.getMyDocumentFolder() end)
    if not ok or not doc then ok, doc = pcall(function() return getMyDocumentFolder() end) end
    if not ok or not doc then return nil end
    return tostring(doc) .. getFileSeparator() .. "Screenshots" .. getFileSeparator() .. picName(key)
end

-- (Dec 1 2026, QA) the game remembers every path it once failed to load (Texture.nullTextures, cleared only when the
-- texture packs change) and returns nothing for it for the rest of the session. So ZeD never asks for a picture that
-- is not there yet (a new save at the menu, before its first picture) and never reads one still being written:
-- the file is checked first (the game's fileExists), and a just-taken picture is left alone for a few seconds.
local takenAt = {}   -- key -> getTimestampMs() of the last capture
local missingAt = {} -- key -> when its file was last looked for and not there
local SETTLE_MS = 3000

local function nowMs()
    local ok, t = pcall(function() return getTimestampMs() end)
    return ok and t or nil
end

-- true when the picture's file is on disk; nil when the game cannot say (then the old way: just load it)
local function onDisk(p)
    if not (p and fileExists) then return nil end
    local ok, r = pcall(function() return fileExists(p) end)
    if not ok then return nil end
    return r == true
end

-- true while a picture taken moments ago may still be being written
local function settling(key)
    local at, now = takenAt[key], nowMs()
    if not (at and now) then return false end
    if now - at < SETTLE_MS then return true end
    takenAt[key] = nil
    return false
end

function SA.ownPicture(key, light)
    local t = pics[key]
    if t and stale[key] and not settling(key) then
        stale[key] = nil
        local p = picPath(key)
        pcall(function() t:reloadFromFile(p) end)
    end
    if t ~= nil and not (t == false and stale[key]) then return t or nil end
    if light then return nil end
    if settling(key) then return nil end
    -- (a save with no file is looked for again at most every two seconds, not every frame the list draws)
    local now = nowMs()
    if missingAt[key] and now and now - missingAt[key] < 2000 then return nil end
    local p = picPath(key)
    if onDisk(p) == false then
        -- no file yet: nothing is asked of the game (no remembered failure), and no false is kept, so a picture
        -- taken later in this session loads when its file is there
        missingAt[key] = now
        return nil
    end
    missingAt[key] = nil
    local ok, tex = pcall(function() return p and getTexture(p) end)
    pics[key] = (ok and tex) or false
    if pics[key] then stale[key] = nil end
    return pics[key] or nil
end

--- The save being played, as the Load list keys it ("<mode>/<world>"), or nil (none, or a server's game).
function SA.currentKey()
    if isClient and isClient() then return nil end
    local ok, key = pcall(function()
        local w = getWorld()
        return tostring(w:getGameMode()) .. getFileSeparator() .. tostring(w:getWorld())
    end)
    return ok and key or nil
end

--- Takes ZeD's picture of the game being played, then runs andThen (the pause screen). Only where the game refuses its
--- own save picture to mods (42.23) and in a game of one's own; elsewhere andThen runs at once. The interface is hidden
--- two frames before the shot and shown two frames after it, so the picture is the world alone.
function SA.capture(andThen)
    local key = SA.currentKey()
    if not (key and ZeD.Compat and ZeD.Compat.refuses("getTextureFromSaveDir") and UIManager and UIManager.setVisibleAllUI) then
        return andThen()
    end
    if SA._capturing then return end   -- (a second Escape while the shot is being taken: the first opens the pause)
    SA._capturing = true
    local n = 0
    local function step()
        n = n + 1
        if n == 1 then
            pcall(function() UIManager.setVisibleAllUI(false) end)
        elseif n == 3 then
            pcall(function() getCore():TakeFullScreenshot(picName(key)) end)
            stale[key] = true   -- (the next read loads the new picture)
            takenAt[key] = nowMs()   -- (once its file is written)
            missingAt[key] = nil
        elseif n >= 5 then
            Events.OnRenderTick.Remove(step)
            pcall(function() UIManager.setVisibleAllUI(true) end)
            SA._capturing = false
            andThen()
        end
    end
    Events.OnRenderTick.Add(step)   -- (every frame drawn, the game paused too: never a pause screen held back)
end

-- ---------------------------------------------------------------------------
-- CHANGING
-- ---------------------------------------------------------------------------
-- the game's list row for a save, selected (the delete and folder functions act on the selected row)
local function selectRow(ls, key)
    local lb = ls.listbox
    for i, it in ipairs(lb.items or {}) do
        if sameKey(it.text, key) then lb.selected = i; return it end
    end
    return nil
end

-- runs fn with the game's settings panel set to this save; its own state is put back after
local function withPanel(ls, key, info, fn)
    local cp = ls.configPanel
    local keepInfo, keepFolder = cp.saveInfo, cp.saveFolder
    cp.saveInfo = { gameMode = info.gameMode, saveName = info.saveName, playerAlive = info.playerAlive, players = info.players or {} }
    cp.saveFolder = key
    local ok, err = pcall(fn, cp)
    if not ok then print("[ZeD] SaveAccess: the game's Load screen refused: " .. tostring(err)) end
    local result = cp.saveInfo
    cp.saveInfo, cp.saveFolder = keepInfo, keepFolder
    return ok, result
end

--- Deletes the save. True when it was done (by the game directly, or by its Load screen's delete).
function SA.delete(key)
    local done, _, refused = direct("deleteSave", function() deleteSave(key) end)
    if done then return true end
    if not refused then return false end
    local ls = loadScreen()
    if not ls then return false end
    SA.reread()
    if not selectRow(ls, key) then return false end
    -- the Yes of the game's own delete question; it then shows its own screens as it would after a click,
    -- so what was showing is put back (ZeD's main menu stays the one in front)
    local m = MainScreen.instance
    local was = { ls = ls:isVisible(), solo = m.soloScreen and m.soloScreen:isVisible(),
                  load = m.loadOption and m.loadOption:isVisible(), latest = m.latestSaveOption and m.latestSaveOption:isVisible() }
    local okD, errD = pcall(function() LoadGameScreen.onDeleteModalClick(ls, { internal = "YES" }) end)
    pcall(function()
        ls:setVisible(was.ls)
        if m.soloScreen then m.soloScreen:setVisible(was.solo) end
    end)
    if not okD then print("[ZeD] SaveAccess: delete through the game's Load screen: " .. tostring(errD)) end
    cache = nil
    return okD
end

--- Renames the save. True when it was done.
function SA.rename(key, info, newName)
    local done, r, refused = direct("renameSavefile", function() return renameSavefile(info.gameMode, info.saveName, newName) end)
    if done then return r == true end
    if not refused then return false end
    local ls = loadScreen()
    if not (ls and ls.configPanel.renameSavefileEntry) then return false end
    local entry = ls.configPanel.renameSavefileEntry
    local keepText = entry:getText()
    entry:setText(newName)
    local ok, after = withPanel(ls, key, info, function(cp) cp:onRenameSavefile() end)
    entry:setText(keepText)
    cache = nil
    return ok and after and after.saveName == newName or false
end

--- Sets which character the save plays as (a player's sqlID, or -1 for a new character). True when done.
function SA.setPlayer(key, info, sqlID)
    local done, _, refused = direct("setSavefilePlayer1", function() setSavefilePlayer1(info.gameMode, info.saveName, sqlID) end)
    if done then return true end
    if not refused then return false end
    local ls = loadScreen()
    if not ls then return false end
    -- the game's player pick, with the pick as its box would hand it over (its own new-character
    -- button also presses Play, which ZeD does itself)
    local pick = { selected = 1, getOptionData = function() return { sqlID = sqlID } end }
    local okP = withPanel(ls, key, info, function(cp) cp:onPlayerSelected(pick) end)
    cache = nil
    return okP
end

--- Opens the save's folder on the desktop.
function SA.showFolder(key)
    local done, _, refused = direct("showFolderInDesktop", function() showFolderInDesktop(getAbsoluteSaveFolderName(key)) end)
    if done or not refused then return end
    local ls = loadScreen()
    if not ls then return end
    SA.reread()
    if not selectRow(ls, key) then return end
    pcall(function() ls.configPanel:onBrowseFiles() end)
end
