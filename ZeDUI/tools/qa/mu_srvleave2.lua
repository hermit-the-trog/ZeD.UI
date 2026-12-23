-- ZeDUI/tools/qa/mu_srvleave2.lua  (Dec 22 2026, QA; tag svm): after mu_srvleave.lua, once the game has loaded its Lua again:
-- is New game up, with the player's own mods loaded? Then Back.
local tag = "svm"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local function names(l) local t = {}; for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end; return table.concat(t, ", ") end
local differ = ActiveMods.requiresResetLua(ActiveMods.getById("currentGame"))
say((MM.view == "newgame" and "PASS" or "FAIL") .. " New game is up | " .. tostring(MM.view))
say((not differ and "PASS" or "FAIL") .. " with the player's own mods loaded | loaded: " .. names(getActivatedMods()) .. "; the new game's list: " .. names(ActiveMods.getById("currentGame"):getMods()))
getCore():TakeFullScreenshot("zqa_svm_newgame")
local n, on = 0, nil
on = function()
    n = n + 1
    if n == 60 then MM.root.newWin:back() end
    if n == 120 then
        Events.OnFETick.Remove(on)
        say((MM.view == "main" and "PASS" or "FAIL") .. " Back goes to the main window | " .. tostring(MM.view)); say("DONE")
    end
end
Events.OnFETick.Add(on)
