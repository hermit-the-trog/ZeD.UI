-- ZeDUI/tools/qa/zedqa_4223_saves.lua  (Nov 30 2026, QA; tag q4223s): MAIN MENU ONLY, pushed through the QA bridge.
-- ZeD's saves on 42.23, where the game refuses its save calls to mods and ZeD goes through the game's own hidden
-- Load screen (ZeD_SaveAccess.lua, Build c890a94d1). ONLY on two throwaway saves the run script makes,
-- Sandbox/ZeDQA_tmp_a and Sandbox/ZeDQA_tmp_b (copies of the gallery world), with latestSave.ini on ZeDQA_tmp_a:
--   1. the Continue card: name, mode, map, character, last played (no picture on 42.23: no vanilla path)
--   2. the Load list: every save with name, date and players
--   3. rename ZeDQA_tmp_b to ZeDQA_tmp_b2: the list shows the new name
--   4. the character: a new character (-1) and player 1 set on ZeDQA_tmp_a (playing them is not run: no load here)
--   5. delete ZeDQA_tmp_b2: gone from the list and the disk, ZeD's Load window still in front, no vanilla screen up
--   6. Show folder: not run (it opens a file browser window; SA.showFolder returns nothing)
-- Pictures: q4223s_continue, q4223s_load, q4223s_after_delete. The run script greps the console for "is not
-- available to mods" from ZeD files and removes ZeDQA_tmp_a after. grep "ZEDQA q4223s".
local TAG = "q4223s"
local MM = ZeD and ZeD.MainMenu
local SA = ZeD and ZeD.SaveAccess
local S = { pass = 0, fail = 0, i = 1, steps = {} }
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(n) local ok = pcall(function() getCore():TakeFullScreenshot(n .. ".png") end); say((ok and "shot " or "ERR shot ") .. n) end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
-- a Sandbox save's key, when its folder is there (42.23 refuses getFullSaveDirectoryTable's getSaveDirectory to a mod
-- frame, so the key is built and checked through ZeD.Compat.saveFolderExists)
local function keyOf(name)
    local k = "Sandbox" .. getFileSeparator() .. name
    local C = ZeD.Compat
    local there = false
    if C and C.saveFolderExists then there = C.saveFolderExists(k) == true
    else pcall(function() there = checkSaveFolderExists(k) == true end) end
    return there and k or nil
end
local function win() return MM and MM.root and MM.root.loadWin end
local function find(list, name) for _, s in ipairs(list or {}) do if s.saveName == name then return s end end return nil end

if not (MM and SA) then
    check(false, "ZeD's main menu and ZeD.SaveAccess are loaded")
    say("VERDICT FAIL 1"); say("DONE")
    return
end

-- 1. the Continue card
step(30, function()
    say("game " .. tostring(getCore().getVersion and getCore():getVersion()) .. ", view " .. tostring(MM.view))
    if MM.view ~= "main" then pcall(MM.showView, "main") end
    pcall(MM.refresh)
    local c = MM.continueInfo and MM.continueInfo()
    check(c ~= nil and type(c.title) == "string" and c.title:find("ZeDQA_tmp_a", 1, true) ~= nil, "continue: the card names the latest save", c and c.title)
    check(c ~= nil and type(c.where) == "string" and c.where ~= "" and not c.where:find("nil", 1, true), "continue: mode and map", c and c.where)
    check(c ~= nil and type(c.who) == "string" and c.who ~= "", "continue: the character", c and c.who)
    check(c ~= nil and type(c.played) == "string" and c.played ~= "", "continue: last played", c and c.played)
    say("continue: picture " .. tostring(c and c.thumb ~= nil) .. " (none expected on 42.23)")
end)
step(20, function() shot("q4223s_continue"); pcall(MM.showView, "load") end)

-- 2. the Load list
step(40, function()
    local w = win()
    check(w ~= nil and w:isVisible() and MM.view == "load", "load: ZeD's Load window is up", "view " .. tostring(MM.view))
    if not w then return end
    local okR, errR = pcall(function() w:readSaves() end)
    check(okR, "load: the list reads without an error", errR)
    -- (2d4d0f93d: the save folders as ZeD reads them on 42.23, off the game's own Load screen)
    local dirs = SA.keys and SA.keys() or nil
    local nd = (type(dirs) == "table") and #dirs or -1
    say("load: ZeD.SaveAccess.keys gives " .. nd .. " saves")
    local bare = {}
    for _, s in ipairs(w.saves or {}) do
        if s.saveName == "" or s.played == "" or type(s.info) ~= "table" or s.info.players == nil then bare[#bare + 1] = tostring(s.key) end
    end
    if nd >= 0 then check(#(w.saves or {}) == nd, "load: the list has every save on disk", #(w.saves or {}) .. " of " .. nd) end
    check(find(w.saves, "ZeDQA_tmp_a") ~= nil and find(w.saves, "ZeDQA_tmp_b") ~= nil, "load: the list has both throwaway saves", #(w.saves or {}) .. " saves listed")
    check(#bare == 0, "load: every save has its name, date and players", (#bare > 0) and table.concat(bare, ", ") or "")
    local a = find(w.saves, "ZeDQA_tmp_a")
    S.a = a
    check(a ~= nil and a.who ~= nil and a.who ~= "", "load: ZeDQA_tmp_a with its character", a and (tostring(a.who) .. ", " .. tostring(a.played)))
    shot("q4223s_load")
end)

-- 3. rename
step(10, function()
    local k = keyOf("ZeDQA_tmp_b")
    local info = k and SA.info(k)
    check(k ~= nil and type(info) == "table", "rename: ZeDQA_tmp_b is there to rename", tostring(k))
    if not (k and info) then return end
    local done = SA.rename(k, info, "ZeDQA_tmp_b2")
    check(done == true, "rename: ZeD.SaveAccess.rename says done")
end)
step(20, function()
    local w = win()
    if w then pcall(function() w:readSaves() end) end
    check(w ~= nil and find(w.saves, "ZeDQA_tmp_b2") ~= nil and find(w.saves, "ZeDQA_tmp_b") == nil, "rename: the list shows ZeDQA_tmp_b2, not ZeDQA_tmp_b")
    check(keyOf("ZeDQA_tmp_b2") ~= nil and keyOf("ZeDQA_tmp_b") == nil, "rename: the folder on disk has the new name")
end)

-- 4. the character
step(10, function()
    local k = keyOf("ZeDQA_tmp_a")
    local info = k and SA.info(k)
    if not (k and info) then check(false, "character: ZeDQA_tmp_a is there"); return end
    check(SA.setPlayer(k, info, -1) == true, "character: a new character set on ZeDQA_tmp_a (New character)")
    check(SA.setPlayer(k, info, 1) == true, "character: player 1 set back on ZeDQA_tmp_a (pick a player)")
    say("character: playing them is not run here (it would load the save)")
end)

-- 5. delete
step(10, function()
    local k = keyOf("ZeDQA_tmp_b2")
    if not k then check(false, "delete: ZeDQA_tmp_b2 is there to delete"); return end
    S.delKey = k
    check(SA.delete(k) == true, "delete: ZeD.SaveAccess.delete says done")
end)
step(30, function()
    local w = win()
    if w then pcall(function() w:readSaves() end) end
    check(w ~= nil and find(w.saves, "ZeDQA_tmp_b2") == nil, "delete: gone from the list")
    check(keyOf("ZeDQA_tmp_b2") == nil, "delete: gone from Zomboid/Saves")
    local m = MainScreen and MainScreen.instance
    local lsUp = m and m.loadScreen and m.loadScreen:isVisible()
    local soloUp = m and m.soloScreen and m.soloScreen:isVisible()
    check(MM.view == "load" and w ~= nil and w:isVisible() and not lsUp and not soloUp,
        "delete: ZeD's Load window still in front, no vanilla screen up", "view " .. tostring(MM.view) .. ", vanilla load " .. tostring(lsUp) .. ", solo " .. tostring(soloUp))
    shot("q4223s_after_delete")
end)

-- 6. show folder
step(10, function()
    -- (Build, Nov 30 2026: SA.showFolder returns nothing, and a file browser window opened on the desktop is not
    -- something to run unasked; not checked here)
    say("SKIP show folder: not run (it opens a file browser window on the desktop; SA.showFolder returns nothing to check)")
end)
step(20, function() pcall(MM.showView, "main") end)

-- the runner of the steps (the bridge's run line came before: DONE goes out on a later frame)
local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnFETick.Add(tick)
