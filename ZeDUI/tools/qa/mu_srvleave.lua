-- ZeDUI/tools/qa/mu_srvleave.lua  (Dec 22 2026, QA; tag svl): MAIN MENU ONLY, after mu_newserver.lua's reload: the new server's
-- settings are open, the server has none of the player's mods, so the game has loaded ZeD alone. Nothing is changed. Then New
-- game from the menu bar. The game starts a new world with the mods that are loaded, so New game has to come with the
-- player's own. Then mu_srvleave2.lua. Starts no game, writes no server file and no setting.
local tag = "svl"
local function say(s) print("ZEDQA " .. tag .. " " .. tostring(s)) end
local MM = ZeD and ZeD.MainMenu
local function names(l) local t = {}; for i = 0, l:size() - 1 do t[#t + 1] = tostring(l:get(i)) end; return table.concat(t, ", ") end
local function needs(id) return tostring(ActiveMods.requiresResetLua(ActiveMods.getById(id))) end
say("loaded now: " .. names(getActivatedMods()) .. "; the player's own list: " .. names(ActiveMods.getById("default"):getMods()))
say("view " .. tostring(MM.view) .. " " .. tostring(MM.root.srvWin:mode()) .. "; changed " .. tostring(MM.root.srvWin:anyChanged()))
say("New game from the menu bar now")
local n, on = 0, nil
on = function()
    n = n + 1
    if n == 20 then MM.act.newGame() end
    if n == 100 then   -- (a reload ends this script before it gets here)
        Events.OnFETick.Remove(on)
        say("view " .. tostring(MM.view) .. "; loaded: " .. names(getActivatedMods()) .. "; the new game's list: " .. names(ActiveMods.getById("currentGame"):getMods()) .. "; they differ: " .. needs("currentGame"))
        say((MM.view == "newgame" and needs("currentGame") == "false" and "PASS" or "FAIL") .. " New game is up with the player's own mods loaded")
        getCore():TakeFullScreenshot("zqa_svl_newgame")
        say("DONE")
    end
end
Events.OnFETick.Add(on)
