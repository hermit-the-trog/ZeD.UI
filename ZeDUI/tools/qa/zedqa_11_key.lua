-- ZeDUI/tools/qa/zedqa_11_key.lua  (Dec 10 2026, QA; tag k11): 1.1 recheck, ZeD alone (zedqa_11_run.ps1 -Recheck).
-- The Nearby loot key set to K the way ZeD setup does it: the game's key entry on the row takes K (what the key
-- capture sets) and ZeD setup's Apply writes it (vanilla apply, then PZAPI.ModOptions:save); ModOptions.ini reads
-- K. The next run (zedqa_11_mods2.lua) checks it is still K after the game starts again. grep "ZEDQA k11".
local Q = RT.make("k11")
local S = {}
local MM = ZeD and ZeD.MainMenu
local SZ = (getCore():getScreenWidth() >= 3000) and "4k" or "deck"
local function shot(n) pcall(function() getCore():TakeFullScreenshot("k11_" .. SZ .. "_" .. n .. ".png") end); Q.say("shot k11_" .. SZ .. "_" .. n) end
local function menuUp() local up = false; pcall(function() up = MainScreen.instance ~= nil and MainScreen.instance:isVisible() end); return up end
local function toggleMenu() pcall(function() ToggleEscapeMenu(getCore():getKey(KeybindId.MAIN_MENU)) end) end
local function iniLine()
    local f = getFileReader("ModOptions.ini", false)
    local line = nil
    if f then
        local l = f:readLine()
        while l do if l:find("nearbyLootKey", 1, true) then line = l end; l = f:readLine() end
        f:close()
    end
    return line
end
Q.step(10, function()
    S.o = ZeD.Settings.nearbyLootKeyOption
    Q.say("as found: key " .. tostring(S.o and S.o:getValue()) .. ", ModOptions.ini " .. tostring(iniLine()))
    if not menuUp() then toggleMenu() end
end)
Q.waitFor(10, 400, function() return menuUp() and MM.pauseOpts ~= nil end, function(ok) if ok then pcall(MM.openOptions) end end)
Q.waitFor(5, 300, function() return MM.pauseOpts ~= nil and MM.pauseOpts:isVisible() end, function(ok)
    S.ok = Q.check(ok, "ZeD setup opens from the pause menu")
    if not ok then return end
    local w = MM.pauseOpts
    for i, pg in ipairs(w:pages()) do if pg.setup then w.pageIdx = i end end
    pcall(function() w.find:setText("nearby") end)
end)
Q.step(20, function()
    if not S.ok then return end
    local el = S.o and S.o.element
    Q.check(el ~= nil and el.keyCode ~= nil, "the Nearby loot key row has the game's key entry", tostring(el and el.keyCode))
    if el then el.keyCode = Keyboard.KEY_K end
end)
Q.step(20, function()
    if not S.ok then return end
    shot("setup_k_before_apply")
    pcall(function() MM.pauseOpts:apply(false) end)
end)
Q.step(40, function()
    local line = iniLine()
    Q.check(S.o:getValue() == Keyboard.KEY_K, "Apply: the Nearby loot key is K", tostring(S.o:getValue()))
    Q.check(line == "keybind|ZeD_UI|nearbyLootKey|" .. Keyboard.KEY_K, "Apply: ModOptions.ini has the key as K", tostring(line))
    shot("setup_k_applied")
    local w = MM.pauseOpts
    pcall(function() w.find:setText("") end)
    pcall(function() w:back() end)
end)
Q.step(10, function() if menuUp() then toggleMenu() end end)
Q.waitFor(5, 300, function() return not menuUp() end, function() end)
Q.step(5, function()
    S.halo = nil
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
end)
Q.step(30, function()
    Q.check(ZeD.Settings.nearbyLootList(), "K after Apply flips Nearby loot to One list")
    triggerEvent("OnKeyPressed", Keyboard.KEY_K)
end)
Q.step(30, function() Q.check(not ZeD.Settings.nearbyLootList(), "K again: back to Columns") end)
Q.start()
