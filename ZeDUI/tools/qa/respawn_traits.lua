-- ZeDUI/tools/qa/respawn_traits.lua  (Dec 6 2026, QA; tag rspt): IN GAME WITH ZeD ONLY, ONLY ON THE THROWAWAY SAVE
-- Saves/Sandbox/ZeD-Shots-Respawn (respawn_traits_run.ps1): the character dies.
-- Punch 299 after a death: the occupation and traits window on ZeD's respawn desk (Overrides/Respawn.lua).
--   1 The character dies; Restart on the death screen: ZeD's desk with the town list (with one place to start, as on
--     the QA save, the game skips it and Restart lands on traits; Back there is the death screen, Restart again).
--   2 The occupation and traits window, on the screen, with the game's occupations and traits.
--   3 An occupation picked (Lumberjack), a bad trait taken and given back, Random: the window keeps in step with the game's
--     own screen (the points, the picked occupation, the taken traits) and Random's occupation is in view.
--   4 Back (the town list or the death screen) and on to traits again; Next to the looks window; Back to traits; Next; Play: a new character in
--     the world and the desk down.
-- Pictures rspt_<size>_NN_<what>.png. grep "ZEDQA rspt".
local TAG = "rspt"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local SW, SH = getCore():getScreenWidth(), getCore():getScreenHeight()
local SZ = (SW >= 3000) and "4k" or "deck"
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local MM = ZeD and ZeD.MainMenu
local pn = 0
local function win(view)
    local r = MM.root
    if not r then return nil end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
local function up(view) local w = win(view); return MM.view == view and w ~= nil and w:isVisible() end
local function prof() local m = MainScreen and MainScreen.instance; return m and m.charCreationProfession end
local function onScreen(w)
    if not w then return false, "no window" end
    local x, y, ww, hh = w:getAbsoluteX(), w:getAbsoluteY(), w:getWidth(), w:getHeight()
    return x >= 0 and y >= 0 and x + ww <= SW and y + hh <= SH and ww > 0 and hh > 0, string.format("%d,%d %dx%d on %dx%d", x, y, ww, hh, SW, SH)
end
local function profName(p)
    local n = nil
    pcall(function() n = p.listboxProf.items[p.listboxProf.selected].item:getType():getName() end)
    return tostring(n)
end
local function nSel(p) local n = 0; pcall(function() n = #p.listboxTraitSelected.items end); return n end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("rspt_%s_%02d_%s", SZ, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name .. " (view " .. tostring(MM and MM.view) .. ")")
end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-Respawn")
    check(S.ok, "the game is the throwaway copy (the character will die)", tostring(w))
    check(MM ~= nil and ZeD.Respawn ~= nil and ZeD_MMTraits ~= nil, "ZeD's respawn desk and the traits window are loaded")
    if not S.ok then return end
    S.oldId = nil
    local p = getPlayer()
    S.oldP = tostring(p)
    pcall(function() p:setGodMod(false) end)
    pcall(function() p:setHealth(0) end)
    pcall(function() p:getBodyDamage():setOverallBodyHealth(0) end)
    pcall(function() p:Kill(nil) end)
    say("the character dies")
end)
waitFor(1800, function() return ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn] ~= nil end, function(timedOut)
    S.death = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn]
    check(not timedOut and S.death ~= nil, "the death screen came up")
end)
step(60, function()
    if not S.death then return end
    local ok, e = pcall(ISPostDeathUI.onRespawn, S.death)
    check(ok, "Restart ran without an error", e)
end)
-- (Dec 6 run 1: a solo game with one place to start skips the town list; Restart lands on traits)
waitFor(240, function() return MM.respawn ~= nil and (up("spawn") or up("traits")) end, function(timedOut)
    check(not timedOut, "Restart: ZeD's respawn desk (the town list or, with one place to start, traits)", tostring(MM.view))
    S.towns = up("spawn")
    say("Restart landed on " .. tostring(MM.view))
end)
step(60, function()
    shot("restart")
    local w = win("spawn")
    if S.towns and w then w:next() end
end)
waitFor(300, function() return up("traits") end, function(timedOut)
    check(not timedOut, "Next: the occupation and traits window on the desk", tostring(MM.view))
    local w = win("traits")
    local ok, d = onScreen(w)
    check(ok, "the traits window is all on the screen", d)
    local p = prof()
    local np, nt = 0, 0
    pcall(function() np = #p.listboxProf.items; nt = #p.listboxTrait.items + #p.listboxBadTrait.items end)
    check(np > 5 and nt > 10, "the game's occupations and traits are there", np .. " occupations, " .. nt .. " traits")
    check(w == MM.root.traitsWin, "it is the desk's traitsWin")
    S.pts0 = p and p:PointToSpend()
    say("points at the start " .. tostring(S.pts0) .. ", occupation " .. profName(p))
end)
step(60, function()
    shot("traits")
    local w, p = win("traits"), prof()
    S.lj = nil
    pcall(function() for i, e in ipairs(p.listboxProf.items) do if e.item:getType():getName() == "lumberjack" then S.lj = i end end end)
    if w and S.lj then w:pickProf(S.lj) end
end)
step(30, function()
    local p = prof()
    check(profName(p) == "lumberjack", "an occupation picked in the window is the game's pick", profName(p))
    say("points with Lumberjack " .. tostring(p and p:PointToSpend()))
    shot("lumberjack")
    -- a bad trait (it gives points, so any occupation allows it) with no traits of its own granted, taken from the window
    local w = win("traits")
    S.n0 = nSel(p)
    S.took = nil
    pcall(function()
        for _, e in ipairs(p.listboxBadTrait.items) do
            if not e.item:isFree() and e.item:getGrantedTraits():size() == 0 then S.took = e.item; break end
        end
    end)
    S.ptsBefore = p:PointToSpend()
    if w and S.took then w:takeTrait(S.took) end
end)
step(30, function()
    local p = prof()
    local name = "none"
    pcall(function() name = tostring(S.took:getLabel()) .. " (" .. tostring(S.took:getCost()) .. ")" end)
    check(S.took ~= nil and nSel(p) == S.n0 + 1, "a trait taken in the window is on the game's list", name .. ", " .. S.n0 .. " to " .. nSel(p))
    check(S.took ~= nil and p:PointToSpend() == S.ptsBefore - S.took:getCost(), "the points go down by its cost",
        tostring(S.ptsBefore) .. " to " .. tostring(p:PointToSpend()))
    shot("trait_taken")
    -- give it back (its row on the chosen list)
    local w = win("traits")
    local at = nil
    pcall(function() for i, e in ipairs(p.listboxTraitSelected.items) do if e.item == S.took then at = i end end end)
    if w and at then w:giveBack(at) end
end)
step(30, function()
    local p = prof()
    check(nSel(p) == S.n0 and p:PointToSpend() == S.ptsBefore, "giving it back puts the list and the points back", nSel(p) .. ", " .. tostring(p:PointToSpend()))
    local w = win("traits")
    if w then w:random() end
end)
step(45, function()
    local p, w = prof(), win("traits")
    check(p ~= nil and p:PointToSpend() >= 0, "Random: an occupation and traits with the points not below zero", profName(p) .. ", " .. tostring(p and p:PointToSpend()))
    -- (299 fix: Random's occupation scrolls into view; the occupation column is scroll[1])
    local i = p and p.listboxProf.selected or 0
    local sc = w and w.scroll and w.scroll[1] or 0
    say("Random picked row " .. i .. " (" .. profName(p) .. "), occupation column scroll " .. tostring(sc))
    shot("random")
    if w then w:back() end
end)
-- Back: the town list if there was one, else the death screen (the game's own respawn screens decide; Respawn.lua)
waitFor(240, function()
    if S.towns then return up("spawn") end
    local d = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn]
    return MM.respawn == nil and d ~= nil and d:isVisible()
end, function(timedOut)
    check(not timedOut, "Back from traits: " .. (S.towns and "the town list" or "the death screen, the desk down"), tostring(MM.view) .. ", desk " .. tostring(MM.respawn))
end)
step(40, function()
    shot("back_from_traits")
    if S.towns then
        local w = win("spawn"); if w then w:next() end
    else
        S.death = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn]
        local ok, e = false, "no death screen"
        if S.death then ok, e = pcall(ISPostDeathUI.onRespawn, S.death) end
        check(ok, "Restart again ran without an error", e)
    end
end)
waitFor(300, function() return MM.respawn ~= nil and up("traits") end, function(timedOut)
    check(not timedOut, "again: the traits window on the desk", tostring(MM.view))
end)
step(40, function()
    local p = prof()
    check(p ~= nil and p:PointToSpend() >= 0, "the points allow Next", tostring(p and p:PointToSpend()))
    local w = win("traits")
    if w then w:next() end
end)
waitFor(300, function() return up("looks") end, function(timedOut)
    check(not timedOut, "Next from traits: the looks window", tostring(MM.view))
end)
step(60, function()
    shot("looks")
    local w = win("looks")
    if w then w:back() end
end)
waitFor(240, function() return up("traits") end, function(timedOut)
    check(not timedOut, "Back from looks: the traits window", tostring(MM.view))
    local ok, d = onScreen(win("traits"))
    check(ok, "the traits window is all on the screen again", d)
end)
step(40, function() shot("back_to_traits"); local w = win("traits"); if w then w:next() end end)
waitFor(300, function() return up("looks") end, function(timedOut)
    check(not timedOut, "Next again: the looks window", tostring(MM.view))
end)
step(40, function()
    local w = win("looks")
    if w then w:play() end
    say("Play")
end)
waitFor(1800, function()
    local p = getPlayer()
    return MM.respawn == nil and p ~= nil and not p:isDead() and tostring(p) ~= S.oldP
end, function(timedOut)
    local p = getPlayer()
    check(not timedOut, "Play: the desk is down and a new character is in the world", tostring(p) .. ", desk " .. tostring(MM.respawn))
    local prf = nil
    pcall(function() prf = p:getDescriptor():getCharacterProfession():getName() end)
    if not prf then pcall(function() prf = tostring(p:getDescriptor():getProfession()) end) end
    say("the new character's occupation: " .. tostring(prf))
end)
step(120, function() shot("new_character") end)

local frames, fin, waited = 0, 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnRenderTick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
        return
    end
    if st.cond then
        waited = waited + 1
        local okc, done = pcall(st.cond)
        if (okc and done) or waited >= st.max then
            local to = not (okc and done)
            waited = 0
            S.i = S.i + 1
            local ok, err = pcall(st.fn, to)
            if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
        end
        return
    end
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
