-- ZeDUI/tools/qa/collections/look_gapmenu.lua  (Dec 23 2026, Build; tag lok): punch 351 at the main menu. Puts each of the main
-- menu's windows up, at both text sizes, for gap_watch.lua (--gaps) to measure the lines beside the buttons.
-- ZEDQA_LOOK_ARG "pics": a full picture of each too.
--   py -3 whole_run.py 0 --look look_gapmenu --menu --gaps --wait 15 [--arg pics --gamecam] [--ref <commit>] [--small]
local function say(s) print("ZEDQA lok " .. tostring(s)) end
local MM, PICS = ZeD.MainMenu, ZEDQA_LOOK_ARG == "pics"
local steps, i, at, fails = {}, 1, getTimestampMs(), 0
local size0 = ZeD.currentSize
local function step(ms, fn) steps[#steps + 1] = { ms, fn } end
local function vwin(view) for _, rv in ipairs(MM.views) do if rv.view == view then return MM.root[rv.field] end end end
local size
local function see(tag, fn, ms)
    local name = size .. "_" .. tag
    step(100, function() ZEDQA_GAPS_AT = tag; fn() end)
    step(ms or 1300, function() end)
    if PICS then
        step(100, function() getCore():TakeFullScreenshot("look_gapmenu_" .. name .. ".png") end)
        step(2500, function() end)
    end
end
for _, s in ipairs({ "small", "large" }) do
    size = s
    step(300, function() MM.showView("main"); ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, s) end)
    see("desk", function() MM.showView("main") end)
    see("load", function() MM.showView("load") end)
    see("mods", function() MM.showView("main"); MM.openMods() end)
    for n = 2, 6 do
        see("mods_" .. n, function() local w = MM.activeWindow(); if w.joyBumper then w:joyBumper(1) end end, 900)
    end
    see("options", function() MM.showView("main"); MM.openOptions() end)
    see("credits", function() MM.showView("main"); MM.showView("credits") end)
    see("join", function() MM.showView("join") end)
    see("docs", function() MM.showView("docs") end)
    see("trash", function() MM.showView("trash") end)
    see("desktopPick", function() MM.showView("desktopPick") end)
    see("notepad", function() MM.showView("notepad") end)
    see("mail", function() MM.showView("mail") end)
    see("memoriam", function() MM.showView("memoriam") end)
    see("workshop", function() MM.showView("workshop") end)
    see("terms", function() MM.showView("terms") end)
    see("host", function() MM.showView("main"); MM.act.host() end)
    see("srvset", function() MM.root.hostWin:editSettings() end)
    step(200, function() vwin("srvset"):act("back") end)
    see("newgame", function() MM.showView("main"); MM.showView("newgame") end)
    see("spawn", function()
        local nw = MM.root.newWin
        for k, d in ipairs(nw:items()) do if d.mode == "Sandbox" then nw.sel = k end end
        nw:next()
    end)
    see("sandbox", function() vwin("spawn"):next() end)
    see("traits", function() vwin("sandbox"):next() end)
    see("looks", function() vwin("traits"):next() end, 2500)
    step(300, function() vwin("looks"):back() end)
    step(300, function() vwin("traits"):back() end)
    step(300, function() vwin("sandbox"):back() end)
    step(300, function() vwin("spawn"):back() end)
    step(300, function() MM.root.newWin:back(); MM.showView("main") end)
end
step(500, function()
    ZeD.applyTheme(ZeD.currentBase, ZeD.currentAccent, size0)
    say("places told: " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.n) .. " in " .. tostring(ZEDQA_GAPS and ZEDQA_GAPS.frames) .. " redraws")
    say("VERDICT " .. (fails == 0 and "PASS" or "FAIL"))
end)
local tick
tick = function()
    local s = steps[i]
    if not s then Events.OnFETick.Remove(tick); say("DONE"); return end
    if getTimestampMs() - at < s[1] then return end
    i = i + 1; at = getTimestampMs()
    local ok, e = pcall(s[2])
    if not ok then fails = fails + 1; say("FAIL step " .. (i - 1) .. " (" .. tostring(ZEDQA_GAPS_AT) .. "): " .. tostring(e)) end
end
Events.OnFETick.Add(tick)
say("start, scale " .. ZeD.T.scale .. ", " .. #steps .. " steps")
