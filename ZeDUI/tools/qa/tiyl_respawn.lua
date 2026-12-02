-- ZeDUI/tools/qa/tiyl_respawn.lua  (Dec 1 2026, QA; tag tiylr): IN GAME WITH ZeD and This Is Your Life, ONLY ON THE
-- THROWAWAY SAVE Saves/Sandbox/ZeD-Shots-TiylZed (tiyl_book_run.ps1 -Respawn): the character dies.
--   1 Restart on the death screen: ZeD's respawn desk; the mod's town in ZeD's town list opens the board; a postcard's
--     This is your life goes on (the respawn screen's own Next) to the jobs, the trait form and the ID record, all full
--     screen over the desk; Back from the record is ZeD's trait form; nothing of the mod's own is ever left up.
--   2 Cancel back to the death screen, safe mode on, Restart again: no ZeD desk, the mod's own screens (its board).
-- Safe mode goes back to what it was at the end (the run script also puts ModOptions.ini back). Pictures
-- tiylr_<size>_NN_<what>.png. grep "ZEDQA tiylr".
local TAG = "tiylr"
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
-- wait (up to max frames) until cond(), then fn(timedOut)
local function waitFor(max, cond, fn) S.steps[#S.steps + 1] = { n = 1, max = max, cond = cond, fn = fn } end
local MM = ZeD and ZeD.MainMenu
local Z = ZeD and ZeD.TIYL
local p = getPlayer()
local pn = 0
local function win(view)
    local r = MM.root
    if not r then return nil end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
local function up(view) local w = win(view); return MM.view == view and w ~= nil and w:isVisible() end
local function safeSet(v) local o = ZeD.Settings and ZeD.Settings.safeModeOption; pcall(function() o:setValue(v) end); pcall(function() ZeD.Safe.reread() end) end
local function coop() return CoopCharacterCreation and CoopCharacterCreation.instance end
local function prof() local c = coop(); return c and c.charCreationProfession end
local function modUp()
    local out = {}
    for _, k in ipairs({ "OriginSelect", "OriginMapBoard", "ProfessionSelect", "TraitSelect" }) do
        local c = TIYL and TIYL[k]
        local inst = c and c.instance
        if inst then pcall(function() if inst:isVisible() then out[#out + 1] = "TIYL." .. k end end) end
    end
    return out
end
local function shot(what, modAllowed)
    S.n = S.n + 1
    local name = string.format("tiylr_%s_%02d_%s", SZ, S.n, what)
    if not modAllowed then
        local left = modUp()
        check(#left == 0, "nothing of the mod's own over the desk at " .. what, table.concat(left, ", "))
    end
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name .. " (view " .. tostring(MM and MM.view) .. ")")
end
local function toBoard()
    local w = win("spawn")
    if not w then return end
    for i, it in ipairs(w:items()) do
        if it.region and it.region.name == TIYL.REGION_NAME then pcall(function() w:pick(i) end); w.sel = i end
    end
    w:next()
end
local function unemployed()
    local def = nil
    pcall(function() for _, e in ipairs(prof().listboxProf.items) do if e.item:getType():getName() == "unemployed" then def = e.item end end end)
    return def
end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is the throwaway copy with the mod and ZeD (the character will die)", tostring(w))
    check(MM ~= nil and Z ~= nil and Z.pick ~= nil and ZeD.Respawn ~= nil, "ZeD's respawn and its This Is Your Life pages are loaded")
    if not S.ok then return end
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableCustomProfession", "EnableCustomAppearance" }) do SandboxVars.ThisIsYourLife[k] = true end
    SandboxVars.ThisIsYourLife.QuickStart = false
    pcall(function() S.safeWas = ZeD.Settings.safeModeOption:getValue() end)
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
waitFor(240, function() return MM.respawn ~= nil and up("spawn") end, function(timedOut)
    check(not timedOut, "Restart: ZeD's respawn desk with the town list", tostring(MM.view))
end)
step(90, function() shot("respawn_towns"); toBoard() end)
step(90, function()
    local w = win("tiyl")
    check(up("tiyl"), "respawn: the mod's town opens the board, full screen", tostring(MM.view))
    check(w and w:getWidth() == SW and w:getHeight() == SH and w:getAbsoluteX() == 0 and w:getAbsoluteY() == 0, "respawn: the board covers the screen",
        w and string.format("%d,%d %dx%d", w:getAbsoluteX(), w:getAbsoluteY(), w:getWidth(), w:getHeight()))
    shot("respawn_board")
    local c = w and w:cardLayout()[1]
    if c then w:pickCard(c.origin) end
end)
step(40, function()
    shot("respawn_card")
    local w = win("tiyl")
    local ok, err = pcall(function() w:enter() end)
    check(ok and TIYL.PendingOriginId ~= nil, "respawn: This is your life takes the hometown", tostring(err))
    -- (Build's blocker, Dec 1: the page's confirm field shadows the method; past it by hand)
    if not TIYL.PendingOriginId and w and w.sel then say("going past the board with Z.pick"); Z.pick("origin", w.sel.id) end
end)
step(150, function()
    say("after This is your life: view " .. tostring(MM.view) .. ", hometown " .. tostring(TIYL.PendingOriginId))
    check(up("tiylJobs"), "respawn: a postcard goes on to the jobs", tostring(MM.view))
    shot("respawn_jobs")
    local w = win("tiylJobs")
    local def = unemployed()
    if w and def then w:open(def, nil) end
end)
step(40, function() shot("respawn_clipping"); local w = win("tiylJobs"); if w then w:accept() end end)
step(90, function()
    check(up("tiylTraits"), "respawn: Accept, the trait form", tostring(MM.view))
    shot("respawn_traits")
    local w = win("tiylTraits")
    if w then pcall(function() w:clear() end) end
end)
step(20, function() local w = win("tiylTraits"); if w then w:continue() end end)
step(150, function()
    local w = win("tiylLooks")
    check(up("tiylLooks"), "respawn: Approve and continue, the ID record", tostring(MM.view))
    check(w and w._model ~= nil and w._model:isVisible(), "respawn: the 3D figure is up on the record")
    shot("respawn_looks")
    if w then w:back() end
end)
step(60, function()
    check(up("tiylTraits"), "respawn: Back from the record, ZeD's trait form", tostring(MM.view))
    shot("respawn_back_looks")
    local w = win("tiylTraits")
    if w then w:back() end
end)
step(60, function()
    check(up("tiylJobs"), "respawn: Back from the form, the jobs", tostring(MM.view))
    local w = win("tiylJobs")
    if w then w:back() end
end)
step(90, function()
    say("respawn: Back from the jobs: view " .. tostring(MM.view))
    shot("respawn_back_jobs")
    check(up("tiyl") or up("spawn"), "respawn: Back from the jobs, the board or the town list", tostring(MM.view))
    -- cancel: the death screen again
    local c = coop()
    if c then pcall(function() c:cancel() end) end
end)
step(90, function()
    check(MM.respawn == nil, "cancel: ZeD's desk is down")
    S.death = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn]
    check(S.death ~= nil and S.death:isVisible(), "cancel: the death screen is back")
    shot("respawn_cancel", true)
    -- safe mode, then Restart again: the mod's own screens
    safeSet(2)
end)
step(60, function()
    check(ZeD.Safe.on() == true, "safe mode is on")
    S.death = ISPostDeathUI and ISPostDeathUI.instance and ISPostDeathUI.instance[pn]
    if S.death then
        local ok, e = pcall(ISPostDeathUI.onRespawn, S.death)
        check(ok, "safe mode: Restart ran without an error", e)
    end
end)
waitFor(300, function() return #modUp() > 0 end, function(timedOut)
    check(MM.respawn == nil, "safe mode: no ZeD desk", tostring(MM.respawn))
    check(not timedOut, "safe mode: the mod's own screen comes up", table.concat(modUp(), ", "))
end)
step(60, function() shot("safe_mod_screen", true) end)
step(10, function()
    safeSet(S.safeWas or 1)
    say("safe mode back to " .. tostring(S.safeWas or 1))
end)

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
