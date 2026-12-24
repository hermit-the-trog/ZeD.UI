-- ZeDUI/tools/qa/fm_queue_server.lua  (Dec 23 2026, QA; tag fm_queue_server): MAIN MENU ONLY. Punch 347 point 5: Host with the mod
-- Better Mod Experience on. Both lines, once and unattended. Start it with fm_queue_server.txt, which says how.
--
-- Two servers are made in the test folder: QAfmq_bad names a mod that is not installed, QAfmq_good names the mods that are on. Each is
-- picked in Host's own list. CHECKS: with the bad one the mod's reason is drawn on the screen and Start is off (before the mend
-- the mod held Start back and nothing said why); with the good one no reason is drawn, Start is on, and pressed it starts the server.
-- THE SERVER IS A REAL ONE, a second process of the game on the test folder. The script waits until it says that it has started, up
-- to three minutes, and then presses Abort. The game's own next step, joining it, is held back: serverConnect is stood in for,
-- or the game would leave the main menu. It checks that the server is gone again.
-- PUTS BACK: serverConnect, the account name, the server that was picked, and it takes both servers' files away.
-- THREE PICTURES, with the screen's size at the end: zqa_fm_queue_server_1_missing_mod, _2_clean, _3_started.
local TAG = "fm_queue_server"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
if getPlayer() ~= nil or not (MM and MM.act and MainScreen and MainScreen.instance and CoopConnection and ServerSettings) then
    say("FAIL set-up: the main menu with ZeD-GUI on"); say("VERDICT FAIL 1"); say("DONE")
    return
end
local BAD, GOOD, GONE = "QAfmq_bad", "QAfmq_good", "ZeDQA_NotThere"
local SAY = "punch 347 point 5: "
local SIZE = getCore():getScreenWidth() .. "x" .. getCore():getScreenHeight()
local S = { pass = 0, fail = 0, stages = {}, si = 1, maxMs = 260000, start = getTimestampMs() }
local X = {}
local H = { heard = {} }

local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. (detail ~= nil and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function note(s) say("NOTE " .. tostring(s)) end
local function need(ok, what, detail)
    if ok then return true end
    check(false, what, detail)
    X.over = true
    return false
end
local function after(ms, fn) S.stages[#S.stages + 1] = { ms = ms, fn = fn } end
local function waitFor(cond, most, fn) S.stages[#S.stages + 1] = { ms = most, cond = cond, fn = fn } end
local function C(fn) return function(met) if not X.over then fn(met) end end end
local function over(cond) return function() return X.over or cond() end end
local function win() return MM.root and MM.root.hostWin end
local function coop() return MainScreen.instance.onlineCoopScreen end
local function spec(id) for _, s in ipairs((win() and win()._specs) or {}) do if s.id == id then return s end end return nil end
local function shoot(name) getCore():TakeFullScreenshot("zqa_fm_queue_server_" .. name .. "_" .. SIZE .. ".png") end
local function calm() local z = MM._life and MM._life.zap; if z then z.t0, z.nextAt = nil, 1e15 end end
local function deskUp()
    local m = MainScreen.instance
    return m ~= nil and MM.root ~= nil and MM.isUp(m) and not MM.waking and not MM.poweringOn() and not MM.powerOff and (m.delay or 0) <= 0
        and MM.root:isVisible() and not (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on())
end
-- the server's files of a name that are there
local function files(name)
    local n, list = 0, getServerSettingsManager():getSuffixes()
    for i = 0, list:size() - 1 do if serverFileExists(name .. tostring(list:get(i))) then n = n + 1 end end
    return n
end
local function make(name, mods)
    local ss = ServerSettings.new(name)
    ss:resetToDefault()
    ss:getServerOptions():getOptionByName("Mods"):setValue(table.concat(mods, ";"))
    return ss:saveFiles()
end
-- a server picked in Host's own list: the box pressed, its pop-up's row run
local function pick(name)
    after(300, C(function()
        local open, items = MM.openPopup, nil
        MM.openPopup = function(_, list) items = list end
        local s = spec("settings")
        local ok, e = pcall(function() s.fn() end)
        MM.openPopup = open
        local row
        for _, it in ipairs(items or {}) do if string.find(tostring(it.text), name, 1, true) == 1 then row = it end end
        if need(ok and row, "set-up: " .. name .. " is in Host's list of servers", tostring(e or #(items or {})) .. " rows") then row.fn() end
    end))
    waitFor(over(function() return tostring(CoopConnection.servername) == name end), 6000, C(function(met)
        need(met, "set-up: " .. name .. " is the server picked", "it is " .. tostring(CoopConnection.servername))
    end))
    after(500, C(function() H.heard = {} end))
    after(400, C(function() calm() end))
end
local function reason() return ZeD.ModSupport.BetterModExperience.plain(getText("UI_BME_Unavailable", GONE)) end
local function told(text) return string.find(table.concat(H.heard, " "), text, 1, true) ~= nil end

waitFor(deskUp, 30000, function() end)
after(1500, function() end)
waitFor(deskUp, 30000, C(function(met)
    if not need(met and win() and coop(), "set-up: the main menu's desk is up", "view " .. tostring(MM.view)) then return end
    if not need(ZeD.ModSupport and ZeD.ModSupport.BetterModExperience and BetterModExperience, "set-up: Better Mod Experience is on (start it with -ModFolders fm_queue_server_mods.txt)") then return end
    if not need(BetterModExperience.isEnabled("autoSort"), "set-up: its setting that checks a list before a start is on") then return end
    if not getCore():isModsPopupDone() then getCore():setModsPopupDone(true) end
    calm()
    local ids, l = {}, getActivatedMods()
    for i = 0, l:size() - 1 do ids[#ids + 1] = tostring(l:get(i)) end
    H.made = true
    getServerSettingsManager():readAllSettings()   -- (makes the folder Server, which a fresh test folder has not)
    local good = make(GOOD, ids)
    ids[#ids + 1] = GONE
    local bad = make(BAD, ids)
    if not need(good and bad and files(GOOD) > 0 and files(BAD) > 0, "set-up: the two servers' files are made in the test folder", files(GOOD) .. " and " .. files(BAD) .. " files") then return end
    H.server, H.user = CoopConnection.servername, CoopConnection.username
    MM.act.host()
end))
waitFor(over(function() return MM.view == "host" and win():isVisible() and spec("settings") ~= nil end), 15000, C(function(met)
    if not need(met, "set-up: Host is up", "view " .. tostring(MM.view)) then return end
    -- (outside Steam a server needs an account name, of three letters or more)
    win().account:setText("QAhost")
    coop().accountNameEntry:setText("QAhost")
    local w = win()
    local real = w.drawText
    w.drawText = function(self, str, x, y, r, g, b, a, font)
        H.heard[#H.heard + 1] = tostring(str)
        return real(self, str, x, y, r, g, b, a, font)
    end
end))

pick(BAD)
after(60, C(function()
    local s = spec("start")
    check(told(reason()) and s ~= nil and s.disabled == true, SAY .. "a server that names a mod not installed: the reason shows and Start is off",
        "looked for \"" .. reason() .. "\", drawn " .. tostring(told(reason())) .. ", Start off " .. tostring(s and s.disabled))
end))
after(300, C(function() shoot("1_missing_mod") end))
after(2000, function() end)

pick(GOOD)
after(60, C(function()
    local s = spec("start")
    check(not told(reason()) and win():problem() == nil and s ~= nil and not s.disabled, SAY .. "a clean server: no reason, and Start is on",
        "problem " .. tostring(win():problem()) .. ", Start off " .. tostring(s and s.disabled))
end))
after(300, C(function() shoot("2_clean") end))
after(2000, function() end)
after(60, C(function()
    local s = spec("start")
    if not need(s and not s.disabled, "set-up: Start can be pressed") then return end
    H.connect = serverConnect
    serverConnect = function() H.joined = true end
    H.at = getTimestampMs()
    H.started = true
    s.fn()
end))
waitFor(over(function() return coop().uiStatus ~= "idle" end), 10000, C(function(met)
    need(met, SAY .. "Start on a clean server launches it", "still " .. tostring(coop().uiStatus) .. ", " .. tostring(coop().serverStatus))
end))
waitFor(over(function() return H.joined or coop().uiStatus == "idle" end), 180000, C(function()
    check(H.joined == true, SAY .. "a clean server starts", "it said: " .. tostring(coop().serverStatus) .. ", after " .. math.floor((getTimestampMs() - H.at) / 1000) .. " s")
end))
after(300, C(function() calm(); shoot("3_started") end))
after(2000, function() end)

-- ----------------------------------------------------------------------------
-- The server gone, everything as it was, and the count (also when the time ran out)
-- ----------------------------------------------------------------------------
S.tail = #S.stages + 1
after(300, function()
    if H.started and coop().uiStatus ~= "idle" then
        local s = spec("abort")
        if s and s.fn and not s.disabled then s.fn() else coop():onAbortButtonDown() end
    end
end)
waitFor(function() return not H.started or coop().uiStatus == "idle" end, 90000, function(met)
    if H.started then
        check(met, "put back: Abort stops the server", "the screen is " .. tostring(coop().uiStatus) .. ", " .. tostring(coop().serverStatus) .. (met and "" or ": look for a second process of the game"))
    end
end)
after(1500, function()
    if H.connect then serverConnect = H.connect end
    local w = win()
    if w then w.drawText = nil end
    if H.made then
        for _, n in ipairs({ BAD, GOOD }) do if files(n) > 0 then pcall(function() ServerSettings.new(n):deleteFiles() end) end end
        check(files(BAD) + files(GOOD) == 0, "put back: the two servers' files are gone", files(BAD) + files(GOOD) .. " left")
    end
    if H.server ~= nil then
        CoopConnection.servername, CoopConnection.username = H.server, H.user
        coop().accountNameEntry:setText(tostring(H.user or ""))
    end
    MM.ctx.open = nil
    if MM.view ~= "main" then MM.leaveRun(function() MM.showView("main") end) end
end)
after(1000, function()
    note(math.floor((getTimestampMs() - S.start) / 1000) .. " s, " .. SIZE .. ", view " .. tostring(MM.view))
    say("VERDICT " .. (S.fail > 0 and ("FAIL " .. S.fail) or ("PASS " .. S.pass)))
    say("DONE")
end)

-- ----------------------------------------------------------------------------
-- What runs the stages
-- ----------------------------------------------------------------------------
local tick
tick = function()
    local s = S.stages[S.si]
    if not s then Events.OnFETick.Remove(tick); return end
    local now = getTimestampMs()
    if S.si < S.tail and now - S.start > S.maxMs then
        check(false, "set-up: out of time at stage " .. S.si .. " of " .. #S.stages .. ", on to the put-back", "view " .. tostring(MM.view))
        S.si, S.t0 = S.tail, nil
        return
    end
    if not S.t0 then S.t0, S.n = now, 0 end
    S.n = S.n + 1
    local go, met = false, false
    if s.cond then
        if S.n >= 2 then
            local ok, r = pcall(s.cond)
            if ok then met = r and true or false
            elseif not s.said then s.said = true; check(false, "stage " .. S.si .. " waits without an error", r) end
        end
        go = met or now - S.t0 >= s.ms
    else
        go = now - S.t0 >= s.ms and S.n >= 3
    end
    if not go then return end
    S.si, S.t0 = S.si + 1, nil
    local ok, e = pcall(s.fn, met)
    if not ok then X.over = true; check(false, "stage " .. (S.si - 1) .. " ran without an error", e) end
end
Events.OnFETick.Add(tick)
say("start (" .. #S.stages .. " stages, " .. SIZE .. ")")
