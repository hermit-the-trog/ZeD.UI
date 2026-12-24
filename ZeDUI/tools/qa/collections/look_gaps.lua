-- ZeDUI/tools/qa/collections/look_gaps.lua  (Dec 23 2026, Build; tag lok): punch 351. Opens every tab of both windows, item cards
-- of each kind, the pause screen, Sandbox options and Options, at both text sizes, for gap_watch.lua (--gaps) to measure
-- the lines beside the buttons. ZEDQA_LOOK_ARG "pics": a full picture of each place too.
--   py -3 whole_run.py 0 --look look_gaps --gaps --wait 15 [--arg pics --gamecam] [--ref <commit>]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local fails, S, steps = 0, { given = {} }, {}
local p, MM, PICS = getPlayer(), ZeD.MainMenu, ZEDQA_LOOK_ARG == "pics"
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function insert(list) for i = #list, 1, -1 do table.insert(steps, S.i, list[i]) end end
local function shot(name) if PICS then return { { 100, function() getCore():TakeFullScreenshot("look_gaps_" .. name .. ".png") end }, { 2500, function() end } } end return {} end
local THINGS = { "Base.Apple", "Base.BaseballBat", "Base.Pistol", "Base.Book", "Base.Jacket_Black", "Base.RadioBlack", "Base.WaterBottle",
    "Base.WristWatch_Right_DigitalBlack", "Base.Bandage", "Base.HandTorch", "Base.Bag_Schoolbag", "Base.Hat_BaseballCap", "Base.CannedCorn",
    "Base.HuntingRifle", "Base.Bullets9mm", "Base.Plank", "Base.KeyRing", "Base.CDplayer", "Base.Saw", "Base.Magazine_Popular" }
step(300, function() RT.pairOpen() end)
step(2500, function() ZeD_Window.resetLayout() end)
step(500, function()
    say("scale " .. ZeD.T.scale .. ", " .. ZeD.currentBase .. ", " .. ZeD.currentSize .. ", screen " .. getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight())
    S.size = ZeD.currentSize
    for _, t in ipairs(THINGS) do
        local it = nil
        pcall(function() it = p:getInventory():AddItem(t) end)
        if it then S.given[#S.given + 1] = it else say("not made: " .. t) end
    end
end)
for _, size in ipairs({ "small", "large" }) do
    step(300, function() RT.pairShut(); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size) end)
    step(600, function() RT.pairOpen() end)
    step(1500, function()
        local add = {}
        for _, id in ipairs(RT.tabs(RT.charStrip())) do
            add[#add + 1] = { 100, function() RT.charTab(id) end }
            add[#add + 1] = { 1900, function() end }
            for _, x in ipairs(shot(size .. "_char_" .. id)) do add[#add + 1] = x end
        end
        for _, id in ipairs(RT.tabs(RT.worldStrip())) do
            add[#add + 1] = { 100, function() RT.worldTab(id) end }
            add[#add + 1] = { 1900, function() end }
            for _, x in ipairs(shot(size .. "_world_" .. id)) do add[#add + 1] = x end
        end
        add[#add + 1] = { 100, function() RT.charTab("loot"); RT.worldTab("loot") end }
        for _, it in ipairs(S.given) do
            add[#add + 1] = { 200, function()
                local w = RT.cw(); local c = w and w._mainContent
                c._selectedItems = { [it] = true }; w._updateDrawer(c)
            end }
            add[#add + 1] = { 1300, function() end }
            for _, x in ipairs(shot(size .. "_card_" .. it:getType())) do add[#add + 1] = x end
        end
        add[#add + 1] = { 100, function() local w = RT.cw(); local c = w and w._mainContent; c._selectedItems = {}; w._updateDrawer(c) end }
        insert(add)
    end)
    step(600, function() RT.pairShut(); ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end)
    step(1500, function() end)
    for _, x in ipairs(shot(size .. "_pause")) do steps[#steps + 1] = x end
    step(100, function() MM.openSandboxIG() end)
    step(1500, function() end)
    for _, x in ipairs(shot(size .. "_sandbox")) do steps[#steps + 1] = x end
    step(100, function() MM.pauseSandbox:joyB() end)
    step(800, function() if MM.openOptions then MM.openOptions() end end)
    step(1000, function()
        local w = MM.pauseOpts
        if not (w and w.pages) then say("no Options on the pause screen: view " .. tostring(MM.pauseView)); return end
        local add = {}
        for i = 1, #w:pages() do
            add[#add + 1] = { 100, function() w.pageIdx = i; w.scroll = 0 end }
            add[#add + 1] = { 900, function() end }
            for _, x in ipairs(shot(size .. "_options_" .. i)) do add[#add + 1] = x end
        end
        insert(add)
    end)
    step(300, function() if MM.pauseOpts and MM.pauseView == "options" then MM.pauseOpts:back() end end)
    step(800, function() if MainScreen.instance:isVisible() then ToggleEscapeMenu(Keyboard.KEY_ESCAPE) end end)
end
step(600, function()
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, S.size)
    for _, it in ipairs(S.given) do pcall(function() it:getContainer():Remove(it) end) end
    say("places told: " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.n) .. " in " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.frames) .. " redraws, errors " .. tostring(getLuaDebuggerErrorCount()))
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local at, tick = getTimestampMs(), nil
S.i = 1
tick = function()
    local s = steps[S.i]
    if not s then Events.OnTickEvenPaused.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    S.i = S.i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (S.i - 1) .. ": " .. tostring(e)) end
end
pcall(function() if isGamePaused() then UIManager.getSpeedControls():SetCurrentGameSpeed(1) end end)
Events.OnTickEvenPaused.Add(tick)
say("start")
