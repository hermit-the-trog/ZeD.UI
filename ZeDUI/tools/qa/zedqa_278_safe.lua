-- ZeDUI/tools/qa/zedqa_278_safe.lua  (Dec 1 2026, QA; tag q278s): IN GAME, punch list 278's safe mode case. RUN ONLY ON
-- THE THROWAWAY SAVE (zedqa_278_memoriam.ps1 -Safe): the character dies. Safe mode turned on through ZeD's own option
-- (ZeD.Settings.safeModeOption, read again at once), then the death: the death screen must be the game's own (ZeD
-- draws no alert: _zedVanilla, vanilla's buttons) and the report must still be kept (ZeD.InMemoriam.list grows by one).
-- Safe mode is turned off again at the end (the run script also puts ModOptions.ini back). Picture q278s_vanilla.
-- grep "ZEDQA q278s".
if not RT then
    print("ZEDQA q278s FAIL the kit (rt_kit.lua) is not loaded")
    print("ZEDQA q278s VERDICT FAIL 1")
    print("ZEDQA q278s DONE")
    return
end
local Q = RT.make("q278s")
Q.maxMs = 300000
local S = { p = RT.p, pn = RT.pn }
local function say(s) print("ZEDQA q278s " .. tostring(s)) end
local IM = ZeD.InMemoriam
Q.step(5, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-Memoriam")
    Q.check(S.ok, "the game is the throwaway copy (the character will die)", tostring(w))
    if not S.ok then return end
    pcall(function() IM.reset() end)
    S.n0 = #IM.list()
    local o = ZeD.Settings and ZeD.Settings.safeModeOption
    pcall(function() S.safeWas = o:getValue(); o:setValue(2) end)   -- (the switch: 1 Off, 2 On)
    pcall(function() ZeD.Safe.reread() end)
end)
Q.step(30, function()
    if not S.ok then return end
    local on = false
    pcall(function() on = ZeD.Safe.on() end)
    Q.check(on == true, "safe mode is on (ZeD's own option)", tostring(on))
    pcall(function() S.p:setGodMod(false) end)
    pcall(function() S.p:setHealth(0) end)
    pcall(function() S.p:getBodyDamage():setOverallBodyHealth(0) end)
    pcall(function() S.p:Kill(nil) end)
    say("the character dies")
end)
Q.waitFor(10, 1800, function()
    if not S.ok then return true end
    local a = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[S.pn]
    return a ~= nil and a:isVisible()
end, function(ok)
    if not S.ok then return end
    local a = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[S.pn]
    Q.check(ok and a ~= nil, "the death screen is up")
    Q.check(a ~= nil and a._zedVanilla == true and a.buttonRespawn ~= nil, "in safe mode it is the game's own (vanilla's buttons, no ZeD alert)",
        "vanilla " .. tostring(a and a._zedVanilla) .. ", respawn button " .. tostring(a and a.buttonRespawn ~= nil))
    pcall(function() IM.reset() end)
    local list = IM.list()
    Q.check(#list == (S.n0 or 0) + 1, "the report is still kept in safe mode", tostring(S.n0) .. " -> " .. #list .. (list[1] and (", newest " .. tostring(list[1].name)) or ""))
    pcall(function() getCore():TakeFullScreenshot("q278s_vanilla.png") end)
    say("shot q278s_vanilla")
end)
Q.step(20, function()
    local o = ZeD.Settings and ZeD.Settings.safeModeOption
    pcall(function() o:setValue(S.safeWas or 1) end)
    pcall(function() ZeD.Safe.reread() end)
    say("safe mode put back to " .. tostring(S.safeWas or 1))
end)
Q.start()
