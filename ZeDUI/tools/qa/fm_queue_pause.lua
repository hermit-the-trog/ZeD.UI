-- ZeDUI/tools/qa/fm_queue_pause.lua  (Dec 23 2026, QA; tag fm_queue_pause): IN PLAY. Punch 347 point 2, the pause screen's half (the
-- main menu's is in fm_queue.lua): Options with 48 more mods. Every mod's page is there in the mods' order, with its titles and
-- settings in the order the mod made them; Nearby loot key asks for a key, takes it, and Apply saves it; back in the game the key
-- switches Nearby loot between its two ways. Both lines. Start it with fm_queue_pause.txt, which says how.
-- The key in the game is told to the game's own OnKeyPressed event, as the keyboard does it; no real key goes down.
-- PUTS BACK: no key, Nearby loot's setting, the pause screen, the windows. ONE PICTURE: zqa_fm_queue_pause_1_options_<size>.
if not RT then error("fm_queue_pause: rt_kit.lua first") end
local Q = RT.make("fm_queue_pause")
Q.maxMs = 180000
local MM, St = ZeD.MainMenu, ZeD.Settings
local S = { ok = true }
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function waitFor(n, max, cond, fn)
    Q.waitFor(n, max, function() return not S.ok or cond() end, function(ok) if S.ok then fn(ok) end end)
end
local function need(ok, what, detail)
    if not ok then S.ok = false; Q.check(false, what, detail) end
    return ok
end
local function up() local m = MainScreen.instance; return m ~= nil and m.inGame and m:isVisible() and true or false end
local function esc() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end
local function key() return St.nearbyLootKeyOption:getValue() end
local function press(id)
    for _, s in ipairs(MM.pauseOpts._specs or {}) do if s.id == id and s.fn and not s.disabled then s.fn(); return true end end
    return false
end
-- the row of Nearby loot key, and its page
local function row()
    local w = MM.pauseOpts
    for i, p in ipairs(w:pages()) do
        if p.setup then
            for _, r in ipairs(w:rowsFor(p)) do if r.kind == "key" and r.entry and r.entry == St.nearbyLootKeyOption.element then return r, i end end
        end
    end
    return nil
end

Q.step(1, function()
    ZEDQA_HOME("fm_queue_pause")
    S.was, S.key0, S.list0 = RT.isOpen(), key(), St.nearbyLootList()
    RT.pairShut()
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
end)
Q.step(30, function()
    if need(MM.pauseOpts ~= nil and not up(), "set-up: the pause screen's Options is there and nothing is paused") then
        need(ZEDQA_MANY ~= nil, "set-up: the mod ZeDQA_ManyOptions is on (start it with -ModFolders fm_queue_mods.txt)")
    end
end)
step(1, esc)
waitFor(1, 300, up, function(ok) need(ok, "set-up: the pause screen is up") end)
step(20, function()
    local t = getTimestampMs()
    MM.openOptions()
    Q.say("NOTE Options with 48 more mods: " .. (getTimestampMs() - t) .. " ms in ZeD's own call to open it")
end)
waitFor(5, 400, function() return MM.pauseView == "options" and MM.pauseOpts:isVisible() end, function(ok) need(ok, "set-up: Options is up", "view " .. tostring(MM.pauseView)) end)
step(30, function()
    local r = ZEDQA_MANY.check(MM.pauseOpts)
    Q.check(ZEDQA_MANY.good(r), "punch 347 point 2, pause screen: each mod's page has its settings in the order the mod made them", ZEDQA_MANY.words(r))
    for i, p in ipairs(MM.pauseOpts:pages()) do if p.mod and p.mod.id == "ZeDQA_Many24" then MM.pauseOpts.pageIdx, MM.pauseOpts.scroll = i, 0 end end
end)
step(40, function() getCore():TakeFullScreenshot("zqa_fm_queue_pause_1_options_" .. SIZE .. ".png") end)
Q.waitMs(2000)
step(1, function()
    local r, at = row()
    S.new, S.name = ZEDQA_MANY.freeKey()
    if not need(r and S.new, "set-up: Nearby loot key has a row on ZeD setup, and there is a key that nothing uses", tostring(r ~= nil) .. ", " .. tostring(S.name)) then return end
    MM.pauseOpts.pageIdx, MM.pauseOpts.scroll = at, 0
    S.row = r
end)
step(20, function() MM.pauseOpts:activateRow(S.row) end)
step(20, function()
    if need(MM.pauseOpts.confirm == "key" and MM.pauseOpts.catcher ~= nil, "punch 347 point 2, pause screen: a press on Nearby loot key asks for a key", "question " .. tostring(MM.pauseOpts.confirm)) then
        MM.pauseOpts.catcher:onKeyRelease(S.new)
    end
end)
step(20, function()
    need(not MM.pauseOpts.confirm and press("apply"), "punch 347 point 2, pause screen: the key is taken and Apply can be pressed", "question " .. tostring(MM.pauseOpts.confirm))
end)
step(20, function()
    if MM.pauseOpts.confirm == "restart" then Q.say("NOTE the restart note came up with Apply: answered"); MM.pauseOpts:answerRestart() end
end)
step(20, esc)
waitFor(1, 300, function() return not up() end, function(ok) need(ok, "set-up: back in the game", "question " .. tostring(MM.pauseOpts.confirm)) end)
step(20, function()
    S.before = St.nearbyLootList()
    triggerEvent("OnKeyPressed", S.new)
end)
step(20, function()
    local set, now = key() == S.new, St.nearbyLootList()
    Q.check(set and now ~= S.before, "punch 347 point 2, pause screen: Nearby loot key is set, and in the game it switches Nearby loot",
        tostring(S.name) .. " is " .. tostring(S.new) .. ", the setting " .. tostring(key()) .. ", one list before " .. tostring(S.before) .. ", after " .. tostring(now))
end)

Q.mark()
Q.step(5, function()
    local w = MM.pauseOpts
    if w and w.confirm then w:setConfirm(false) end
    if up() then
        MainScreen.instance.mainOptions.gameOptions.changed = false
        ZeD.openPauseScreen()
    end
end)
Q.step(20, function()
    if up() then esc() end
    St.nearbyLootKeyOption:setValue(S.key0 or 0)
    if St.nearbyLootList() ~= S.list0 then St.setNearbyLoot(S.list0) end
    PZAPI.ModOptions:save()
end)
Q.step(30, function()
    if S.was then RT.pairOpen() else RT.pairShut() end
    Q.check(not up() and key() == (S.key0 or 0) and St.nearbyLootList() == S.list0, "put back: no pause, the key and Nearby loot as they were",
        "paused " .. tostring(up()) .. ", key " .. tostring(key()) .. ", one list " .. tostring(St.nearbyLootList()))
end)
Q.start()
