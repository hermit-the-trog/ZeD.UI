-- ZeDUI/tools/qa/mu_newserver.lua  (Dec 22 2026, QA; tag nsv): MAIN MENU ONLY, ZeD and one more mod on. New server settings
-- with no mods picked: NEXT makes the game load its Lua again without the other mod. ZeD has to be back after it with the
-- new settings open to edit. Part 1; the reload ends this script. Then mu_newserver2.lua. Writes no server file.
local tag = "nsv"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local function V() return MM.root.srvWin end
local steps = {
    { 30, function() MM.showView("host") end },
    { 90, function() MM.root.hostWin:editSettings() end },
    { 90, function() say((MM.view == "srvset" and "PASS" or "FAIL") .. " the server settings are up | " .. MM.view); V():act("new") end },
    { 60, function() V().nameEntry:setText("QAleave") end },
    { 40, function() V():act("accept") end },
    { 120, function()
        local w = V()
        local cw = ServerSettingsScreen.instance.pageEdit.chooseModsWindow
        local l = getActivatedMods(); local t = {}
        for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end
        say((w:mode() == "mods" and "PASS" or "FAIL") .. " Choose Mods is up, a new server starts with no mods | " .. w:mode() .. ", " .. #cw.listbox.items .. " picked; on at the menu: " .. table.concat(t, ", "))
        say("NEXT now"); say("DONE")
        w:act("next")
    end },
}
local i, n, on = 1, 0, nil
on = function()
    n = n + 1
    local s = steps[i]
    if not s then Events.OnFETick.Remove(on); return end
    if n < s[1] then return end
    n, i = 0, i + 1
    local ok, err = pcall(s[2])
    if not ok then say("ERR step " .. (i - 1) .. ": " .. tostring(err)) end
end
if not MM or getPlayer() ~= nil then say("NOTE main menu only"); say("DONE") else Events.OnFETick.Add(on) end
