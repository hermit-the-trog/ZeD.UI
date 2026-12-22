-- ZeDUI/tools/qa/mu_newserver2.lua  (Dec 22 2026, QA; tag nsw): after mu_newserver.lua's reload. Is ZeD on, are the new
-- settings open to edit under their name, are the server's mods as picked (none)? Then Cancel, and after that reload the list.
local tag = "nsw"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local passes, fails = 0, 0
local function check(ok, what, d) if ok then passes = passes + 1 else fails = fails + 1 end; say((ok and "PASS " or "FAIL ") .. what .. (d ~= nil and (" | " .. tostring(d)) or "")) end
local function V() return MM.root.srvWin end
local function mods() local l = getActivatedMods(); local t = {}; for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end; return table.concat(t, ", ") end
local pe = ServerSettingsScreen.instance.pageEdit
check(MM and MM.view == "srvset" and V():mode() == "edit", "after the reload ZeD has the new settings open to edit", MM and (MM.view .. " " .. V():mode()))
check(pe.settings and pe.settings:getName() == "QAleave", "under the name given", pe.settings and pe.settings:getName())
local opt = pe.settings and pe.settings:getServerOptions():getOptionByName("Mods"):getValue()
check(opt == "", "the server's mods are as picked: none", "'" .. tostring(opt) .. "'; loaded now: " .. mods())
local mp = nil
for _, p in ipairs(pe.customui) do if p.Type == "ServerSettingsScreenModsPanel" then mp = p end end
check(mp and #mp.listbox.items == 0, "the editor's own list of mods is empty too", mp and #mp.listbox.items)
getCore():TakeFullScreenshot("zqa_nsv_editor")
say("end: " .. passes .. " pass, " .. fails .. " fail; Cancel now")
say("DONE")
local n, on = 0, nil
on = function() n = n + 1; if n == 90 then Events.OnFETick.Remove(on); V():act("back") end end
Events.OnFETick.Add(on)
