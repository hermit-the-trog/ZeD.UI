-- ZeDUI/tools/qa/mu_328.lua  (Dec 22 2026, QA; tag m328): MAIN MENU ONLY. Punch 328 with the game's own text boxes and screens:
-- a server and an account half typed in on Join, and a new server's settings changed and then left by the menu bar.
-- Writes nothing: no server is saved, no account is kept. Last step: Discard on the server settings (the game may
-- start its Lua again there, and the script ends with it).
local tag = "m328"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local passes, fails = 0, 0
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function errs() local n = 0; pcall(function() n = getLuaDebuggerErrorCount() end); return n end
local e0, shotN = errs(), 0
local function shot(n) shotN = shotN + 1; getCore():TakeFullScreenshot("zqa_m328_" .. shotN .. "_" .. n) end
local function J() return MM.root.joinWin end
local function V() return MM.root.srvWin end
local function S() return ServerSettingsScreen.instance end
local steps = {
    { 60, function() MM.showView("join") end },
    { 120, function() local w = J(); check(MM.view == "join" and w.page == "list", "Join is up", MM.view); w:openServerForm(nil) end },
    { 40, function() local w = J(); w.fName:setText("QA server"); w.fAddr:setText("127.0.0.1"); w.fPort:setText("16270"); w.fSrvPwd:setText("abc"); check(w:formTyped(), "a server half typed in") end },
    { 30, function() shot("server_form"); MM.act.mods() end },
    { 120, function() check(MM.view == "mods", "Mods from the menu bar", MM.view); MM.showView("join") end },
    { 90, function() local w = J(); check(w.page == "server" and w.fName:getText() == "QA server" and w.fAddr:getInternalText() == "127.0.0.1", "back on Join: the form as it was", tostring(w.page) .. " " .. tostring(w.fName:getText())); shot("server_form_again"); w:back() end },
    { 30, function() local w = J(); check(w.page == "list" and w.fSrvPwd:getInternalText() == "", "Cancel shuts it, the password gone", w.page); w:openServerForm(nil) end },
    { 30, function() local w = J(); check(w.fName:getText() == "QA server" and w.fPort:getInternalText() == "16270" and w.fSrvPwd:getInternalText() == "", "opened again: the words back, not the password", w.fName:getText()); w.fName:setText(""); w.fAddr:setText(""); w.fPort:setText("16261"); w:back() end },
    { 30, function() local w = J(); check(w._keptServer == nil, "emptied and shut: nothing kept") ; w:openServerForm(nil) end },
    { 30, function() local w = J(); check(w.fName:getText() == "", "and it opens empty", w.fName:getText()); w:back() end },
    { 30, function() getCore():setOptionStreamerMode(true); J():openServerForm(nil) end },
    { 40, function() local w = J(); w.fName:setText("QA"); w.fAddr:setText("127.0.0.1"); w.fPort:setText("16270") end },
    { 20, function() local w = J(); local p = w:serverProblems(); local n = 0; for k, v in pairs(p) do n = n + 1; say("problem " .. k .. ": " .. tostring(v)) end; check(n == 0, "streamer mode: the hidden address and port are accepted", tostring(w.fPort:getText())); shot("streamer"); getCore():setOptionStreamerMode(false); w.fName:setText(""); w.fAddr:setText(""); w.fPort:setText("16261"); w:back() end },
    -- the server settings
    { 60, function() MM.showView("host") end },
    { 120, function() check(MM.view == "host", "Host is up", MM.view); MM.root.hostWin:editSettings() end },
    { 120, function() check(MM.view == "srvset", "the server settings", MM.view .. " " .. V():mode()); V():act("new") end },
    { 60, function() local w = V(); say("mode " .. w:mode()); w.nameEntry:setText("QAleave") end },
    { 40, function() V():act("accept") end },
    { 180, function() local w = V(); say("mode " .. w:mode()); if w:mode() == "mods" then
        -- (the mods on at the menu picked for the server too: NEXT then has nothing to load again, and this script goes on)
        local cw, l, ids = S().pageEdit.chooseModsWindow, getActivatedMods(), {}
        for k = 0, l:size() - 1 do ids[#ids + 1] = l:get(k) end
        cw.settings:getServerOptions():getOptionByName("Mods"):setValue(table.concat(ids, ";")); cw:aboutToShow()
        w:act("next")
    end end },
    { 180, function() local w = V(); check(w:mode() == "edit", "a new server's settings are open to edit", w:mode())
        local c = S().pageEdit.controls
        local n = 0
        for cat, t in pairs(c) do for name, el in pairs(t) do if name == "MaxPlayers" or name == "PublicName" then local ok = pcall(function() el:setText(name == "MaxPlayers" and "7" or "QA words") end); if ok then n = n + 1 end; say("changed " .. tostring(cat) .. "." .. tostring(name) .. " " .. tostring(ok)) end end end
        check(n > 0, "a setting changed", n)
    end },
    { 60, function() MM.act.mods() end },
    { 60, function() local w = V(); check(MM.view == "srvset" and w.confirm == "discard", "left by the menu bar: it asks first", MM.view .. " " .. tostring(w.confirm)); check(w.focusId == "confirm:no", "the hand is on Keep editing", w.focusId); shot("server_ask") end },
    { 60, function() V():close() end },
    { 40, function() local w = V(); check(MM.view == "srvset" and w.confirm == false and w:mode() == "edit" and w:anyChanged(), "the close box keeps editing, the change is there", tostring(w.confirm) .. " " .. w:mode()); MM.showView("desktop") end },
    { 60, function() local w = V(); check(w.confirm == "discard", "an icon's way asks too", MM.view .. " " .. tostring(w.confirm)); w:keyEscape() end },
    { 40, function() local w = V(); check(w.confirm == false and w:anyChanged(), "Escape keeps editing"); say("errors new: " .. (errs() - e0) .. "; so far: " .. passes .. " pass, " .. fails .. " fail"); MM.act.mods() end },
    { 60, function() local w = V(); say("Discard now"); w.focusId = "confirm:yes"; w:joyA() end },
    { 180, function() check(MM.view == "mods", "Discard changes: then Mods opens", MM.view); shot("server_after") end },
    { 60, function() MM.showView("main") end },
}
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnFETick.Remove(on); say("errors new: " .. (errs() - e0) .. "; end: " .. passes .. " pass, " .. fails .. " fail"); say("DONE"); return end
    if n < s[1] then return end
    n, i = 0, i + 1
    local ok, err = pcall(s[2])
    if not ok then fails = fails + 1; say("ERR step " .. (i - 1) .. ": " .. tostring(err)) end
end
if not MM or getPlayer() ~= nil then say("NOTE main menu only"); say("DONE") else Events.OnFETick.Add(on) end
