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
--
-- 42.23 RC3 (Dec 9 2026) refuses the calls when a mod's function is anywhere on
-- the stack, so the Load screen's functions can no longer be called from here
-- either. The game itself runs them now (ZeD_GameCall.lua), a moment later: the
-- list is read in the background and whoever shows saves is told when it is in
-- (SA.onRead); a change (delete, rename, player) calls back when done.
-- ============================================================================
require "ZeD/ZeD_GameCall"
require "OptionScreens/LoadGameScreen"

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
-- the game's list, read through its Load screen by the game itself: { [folder key] = its entry }, and its rows' keys
-- in the game's order. Kept until a newer read is in (a read takes a moment: ZeD_GameCall).
local cache, rows = nil, nil
local stale, pending = true, false
SA.gen = SA.gen or 0
SA._listeners = SA._listeners or {}

--- fn runs each time a read of the game's list comes in (the views that show saves draw them again).
function SA.onRead(fn)
    SA._listeners[#SA._listeners + 1] = fn
end

local function readIn(ls)
    pending, stale = false, false
    cache, rows = {}, {}
    for k, e in pairs(ls.listCache or {}) do cache[k] = e end
    for _, it in ipairs(ls.listbox and ls.listbox.items or {}) do rows[#rows + 1] = it.text end
    SA.gen = SA.gen + 1
    -- (a listener that reads again asks for nothing new: SA.forget is still while they run)
    SA._notifying = true
    local once = SA._once or {}
    SA._once = {}
    for _, fn in ipairs(SA._listeners) do
        local ok, err = pcall(fn)
        if not ok then print("[ZeD] SaveAccess: after a read: " .. tostring(err)) end
    end
    for _, fn in ipairs(once) do
        local ok, err = pcall(fn)
        if not ok then print("[ZeD] SaveAccess: after a read: " .. tostring(err)) end
    end
    SA._notifying = false
end

--- Asks the game to read its save list again (LoadGameScreen:setSaveGamesList, which reads each save's info and
--- last-played date), run by the game. Returns the list as it stands now; the new one follows (SA.onRead).
function SA.reread()
    local ls = loadScreen()
    if not ls then return cache or {} end
    if not pending then
        pending = true
        local ok = ZeD.GameCall.call(ls, LoadGameScreen.setSaveGamesList, nil, { done = function() readIn(ls) end })
        if not ok then pending = false end
    end
    return cache or {}
end

--- fn runs once the list has been read afresh (at once where the game lets ZeD read saves directly).
function SA.afterRead(fn)
    if not (ZeD.Compat and ZeD.Compat.refuses("getSaveInfo")) or not loadScreen() then return fn() end
    SA._once = SA._once or {}
    SA._once[#SA._once + 1] = fn
    stale = true
    SA.reread()
end

-- the list, asked for again when stale
local function list()
    if stale then return SA.reread() end
    return cache or {}
end

--- Every save folder's key ("<mode>/<name>"), in the game's order (getFullSaveDirectoryTable). 42.23 refuses
--- that to mods too (it calls getSaveDirectory): there the keys are the game's Load screen list's rows.
function SA.keys()
    local done, dirs, refused = direct("getFullSaveDirectoryTable", function() return getFullSaveDirectoryTable() end)
    if done then return type(dirs) == "table" and dirs or {} end
    if not refused then return {} end
    list()
    local out = {}
    for i, k in ipairs(rows or {}) do out[i] = k end
    return out
end

--- The list is read afresh at its next use (what was read stays until the new read is in).
function SA.forget()
    if SA._notifying then return end
    stale = true
    if SA.picturesStale then SA.picturesStale() end   -- (a save since: its picture is read again)
end

--- True when this game lets ZeD read saves now: directly (42.22), or through the game's Load screen, read once.
function SA.ready()
    if not (ZeD.Compat and ZeD.Compat.refuses("getSaveInfo")) then return true end
    if not loadScreen() then return false end
    if cache == nil then list() end
    return cache ~= nil
end

local function cached(key)
    local l = list()
    local e = l[key]
    if e then return e end
    for k, v in pairs(l) do if sameKey(k, key) then return v end end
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

--- The save's picture, or nil.
function SA.thumb(key, light)
    local done, t = direct("getTextureFromSaveDir", function() return getTextureFromSaveDir("thumb.png", key) end)
    if done then return t end
    -- (42.23) the same picture, read from its file (SA.ownPicture)
    return SA.ownPicture(key, light)
end

-- ---------------------------------------------------------------------------
-- THE SAVE'S PICTURE ON 42.23 (punch list 276). 42.23 refuses getTextureFromSaveDir to mods, but the game still writes
-- its own picture of each save at every save: thumb.png in the save's folder, 256 by 256, the world alone, no interface
-- (SavefileThumbnail). ZeD loads that file by its full path (getTexture; QA's probe, Dec 1 2026). The director, Dec 1:
-- the picture ignores the interface and is square, which the game's own is. (ZeD's own 4K capture at Escape, Nov 30,
-- is gone with it: no hidden interface, no 17.5 MB files in Screenshots.)
-- ---------------------------------------------------------------------------
local pics = {}   -- key -> texture, or false when there is none
local picStale = {}  -- (Dec 9 2026: its own name; it hid the list's stale flag) key -> true when its file may have been rewritten since the texture loaded (the game keeps
                  -- textures by path: the old picture stays until reloaded from its file)

local function picPath(key)
    -- getMyDocumentFolder is static on Core (not on getCore()'s instance): the game's own screens call
    -- Core.getMyDocumentFolder() (WorkshopSubmitScreen); the global form is the fallback
    local ok, doc = pcall(function() return Core.getMyDocumentFolder() end)
    if not ok or not doc then ok, doc = pcall(function() return getMyDocumentFolder() end) end
    if not ok or not doc then return nil end
    local sep = getFileSeparator()
    local rel = string.gsub(string.gsub(tostring(key), "/", sep), "\\", sep)
    return tostring(doc) .. sep .. "Saves" .. sep .. rel .. sep .. "thumb.png"
end
SA.picPath = picPath

-- (Dec 1 2026, QA) the game remembers every path it once failed to load (Texture.nullTextures, cleared only when the
-- texture packs change) and returns nothing for it for the rest of the session. So ZeD never asks for a picture that
-- is not there yet (a new save before its first save): the file is checked first (the game's fileExists).
local missingAt = {} -- key -> when its file was last looked for and not there

local function nowMs()
    local ok, t = pcall(getTimestampMs)   -- (no function made for it: a list row with no picture asks on every frame)
    return ok and t or nil
end

-- true when the picture's file is on disk; nil when the game cannot say (then the old way: just load it)
local function onDisk(p)
    if not (p and fileExists) then return nil end
    local ok, r = pcall(function() return fileExists(p) end)
    if not ok then return nil end
    return r == true
end

--- Every picture already loaded is read again from its file at its next use (the list is read afresh: SA.forget).
function SA.picturesStale()
    for k, t in pairs(pics) do
        if t then picStale[k] = true else pics[k] = nil end
    end
    missingAt = {}
end

-- (Dec 22 2026) each picture read again decodes its file on the spot, and a list opened after a save wants all its rows
-- read again at once: a list's row (light) waits its turn, one every 30 ms, with the picture it had until then.
local reloadedAt = nil
function SA.ownPicture(key, light)
    local t = pics[key]
    if t and picStale[key] then
        local at = nowMs()
        if light and at and reloadedAt and at >= reloadedAt and at - reloadedAt < 30 then return t end
        reloadedAt = at
        picStale[key] = nil
        local p = picPath(key)
        local ok = pcall(function() Texture.reload(p) end)
        if not ok then pcall(function() t:reloadFromFile(p) end) end
    end
    if t ~= nil then return t or nil end
    -- (a save with no file is looked for again at most every two seconds, not every frame the list draws)
    local now = nowMs()
    if missingAt[key] and now and now - missingAt[key] < 2000 then return nil end
    local p = picPath(key)
    if onDisk(p) == false then
        -- no file yet: nothing is asked of the game (no remembered failure), and nothing is kept, so the picture
        -- written at the save's first save loads when its file is there
        missingAt[key] = now
        return nil
    end
    missingAt[key] = nil
    local ok, tex = pcall(function() return p and getTexture(p) end)
    pics[key] = (ok and tex) or false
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

-- runs fn on the game's settings panel set to this save, by the game; its own state is put back after, and
-- done(ok, the panel's save info after) runs
local function withPanel(ls, key, info, fn, fields, done)
    local cp = ls.configPanel
    local keepInfo, keepFolder = cp.saveInfo, cp.saveFolder
    cp.saveInfo = { gameMode = info.gameMode, saveName = info.saveName, playerAlive = info.playerAlive, players = info.players or {} }
    cp.saveFolder = key
    local asked = ZeD.GameCall.call(cp, fn, nil, { fields = fields, done = function()
        local result = cp.saveInfo
        cp.saveInfo, cp.saveFolder = keepInfo, keepFolder
        if done then done(true, result) end
    end })
    if not asked then
        cp.saveInfo, cp.saveFolder = keepInfo, keepFolder
        if done then done(false) end
    end
end

--- Deletes the save (by the game directly, or by its Load screen's delete); done(ok) runs after.
function SA.delete(key, done)
    local okDirect, _, refused = direct("deleteSave", function() deleteSave(key) end)
    if okDirect or not refused then
        stale = true
        if done then done(okDirect) end
        return
    end
    -- (Dec 22 2026: a read asked for already runs before the delete and puts the game's list back on its first row,
    -- and the game deletes the row its list is on: the delete waits for that read)
    if pending then
        SA._once = SA._once or {}
        SA._once[#SA._once + 1] = function() SA.delete(key, done) end
        return
    end
    -- (and a delete still on its way leaves the list on its first row too: the next one waits for it)
    if SA._deleting then
        SA._deletes = SA._deletes or {}
        SA._deletes[#SA._deletes + 1] = function() SA.delete(key, done) end
        return
    end
    local ls = loadScreen()
    if not (ls and selectRow(ls, key)) then
        if done then done(false) end
        return
    end
    -- the Yes of the game's own delete question; it then shows its own screens as it would after a click,
    -- so what was showing is put back (ZeD's main menu stays the one in front)
    local m = MainScreen.instance
    local was = { ls = ls:isVisible(), solo = m.soloScreen and m.soloScreen:isVisible() }
    SA._deleting = true
    local asked = ZeD.GameCall.call(ls, LoadGameScreen.onDeleteModalClick, nil, { fields = { internal = "YES" }, done = function()
        SA._deleting = nil
        pcall(function()
            ls:setVisible(was.ls)
            if m.soloScreen then m.soloScreen:setVisible(was.solo) end
        end)
        stale = true
        if done then done(true) end
        local q = SA._deletes or {}
        SA._deletes = nil
        for _, fn in ipairs(q) do fn() end
    end })
    if not asked and SA._deleting then   -- (never asked: nothing will come back to say so)
        SA._deleting = nil
        if done then done(false) end
    end
end

--- Renames the save; done(ok) runs after.
function SA.rename(key, info, newName, done)
    local okDirect, r, refused = direct("renameSavefile", function() return renameSavefile(info.gameMode, info.saveName, newName) end)
    if okDirect or not refused then
        stale = true
        if done then done(okDirect and r == true) end
        return
    end
    local ls = loadScreen()
    if not (ls and ls.configPanel.renameSavefileEntry) then
        if done then done(false) end
        return
    end
    local entry = ls.configPanel.renameSavefileEntry
    local keepText = entry:getText()
    entry:setText(newName)
    withPanel(ls, key, info, ls.configPanel.onRenameSavefile, nil, function(ok, after)
        entry:setText(keepText)
        stale = true
        if done then done(ok and after and after.saveName == newName or false) end
    end)
end

--- Sets which character the save plays as (a player's sqlID, or -1 for a new character); done(ok) runs after.
function SA.setPlayer(key, info, sqlID, done)
    local okDirect, _, refused = direct("setSavefilePlayer1", function() setSavefilePlayer1(info.gameMode, info.saveName, sqlID) end)
    if okDirect or not refused then
        stale = true
        if done then done(okDirect) end
        return
    end
    local ls = loadScreen()
    if not ls then
        if done then done(false) end
        return
    end
    -- the game's player pick, with the pick as its box would hand it over (its own new-character
    -- button also presses Play, which ZeD does itself)
    local pick = { selected = 1, getOptionData = function() return { sqlID = sqlID } end }
    withPanel(ls, key, info, ls.configPanel.onPlayerSelected, pick, function(ok)
        stale = true
        if done then done(ok) end
    end)
end

--- Opens the save's folder on the desktop.
--- (42.23) The save's mod list opened by the game's own Choose mods (ConfigPanel.onChooseMods: getSaveInfo is
--- refused under ZeD's code), on this save's row; the pad's focus goes to the mod list. false when it cannot.
function SA.chooseMods(key, joypad)
    local ls = loadScreen()
    local cp = ls and ls.configPanel
    if pending and cp then   -- (as a delete: the read puts the list on its first row)
        SA._once = SA._once or {}
        SA._once[#SA._once + 1] = function() SA.chooseMods(key, joypad) end
        return true
    end
    if not (cp and cp.onChooseMods and selectRow(ls, key)) then return false end
    local keepJoy = ls.joyfocus
    ls.joyfocus = joypad
    return ZeD.GameCall.call(cp, cp.onChooseMods, nil, { done = function() ls.joyfocus = keepJoy end })
end

function SA.showFolder(key)
    local okDirect, _, refused = direct("showFolderInDesktop", function() showFolderInDesktop(getAbsoluteSaveFolderName(key)) end)
    if okDirect or not refused then return end
    if pending then
        SA._once = SA._once or {}
        SA._once[#SA._once + 1] = function() SA.showFolder(key) end
        return
    end
    local ls = loadScreen()
    if not (ls and selectRow(ls, key)) then return end
    ZeD.GameCall.call(ls.configPanel, ls.configPanel.onBrowseFiles)
end
