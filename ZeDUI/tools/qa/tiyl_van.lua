-- ZeDUI/tools/qa/tiyl_van.lua  (Dec 1 2026, QA; tag tiylv): MAIN MENU ONLY, ZeD OFF (default.txt holds ZeDQAShim and
-- ThisIsYourLife; the shim's bridge runs this). This Is Your Life's own character screens as a player meets them, for
-- the director's side by side (Build: "ZeD drawing the mod's new character screens in ZeD's own style"):
-- the game's New game, a playstyle, then the mod's takeover: the map board (its towns, a hometown's card, the five
-- poster flyers, the world name and seed), the postcard screen (the mod's other origin screen), the job clippings,
-- a job's details, the compatibility jobs, the traits (and a random set), the looks screen, and Back from each.
-- Every sandbox option of the mod on but Quick Start (it skips the screens). Nothing starts a game: no Play is pressed.
-- Pictures tiylv_NN_<what>.png. grep "ZEDQA tiylv".
local TAG = "tiylv"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
if ZeD and ZeD_CharacterWindow then say("ERR ZeD is loaded: this run is the mod alone"); say("VERDICT FAIL 1"); say("DONE"); return end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylv_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local MS = function() return MainScreen and MainScreen.instance end
local function board() return TIYL and TIYL.OriginMapBoard and TIYL.OriginMapBoard.instance end
local function jobs() return TIYL and TIYL.ProfessionSelect and TIYL.ProfessionSelect.instance end
local function traits() return TIYL and TIYL.TraitSelect and TIYL.TraitSelect.instance end
local function vis(ui) local v = false; pcall(function() v = ui ~= nil and ui:isReallyVisible() end); return v end
local function firstOrigin()
    for _, o in ipairs((TIYL and TIYL.Origins) or {}) do if o.id ~= "random" then return o end end
    return nil
end

-- the mod's sandbox options: all on but Quick Start
step(60, function()
    check(TIYL ~= nil and TIYL.Flow ~= nil, "This Is Your Life is loaded", tostring(TIYL and TIYL.MOD_ID))
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableScriptedStarts", "EnableSurvivorJournal", "EnableThisIsYourVoice",
                         "EnableMilestonePopups", "EnableCustomProfession", "EnableCustomAppearance" }) do
        SandboxVars.ThisIsYourLife[k] = true
    end
    SandboxVars.ThisIsYourLife.QuickStart = false
    pcall(function() if DebugScenarios and DebugScenarios.instance then DebugScenarios.instance:setVisible(false) end end)
    shot("main_menu")
end)
-- the game's own New game: Solo, a playstyle
step(30, function()
    local ok, err = pcall(function() MainScreen.onMenuItemMouseDownMainMenu({ internal = "SOLO" }, 0, 0) end)
    if not ok then pcall(function() MS():onMenuItemMouseDownMainMenu({ internal = "SOLO" }, 0, 0) end) end
end)
step(60, function()
    local ng = MS() and MS().soloScreen
    check(vis(ng), "the game's New game screen is up")
    shot("new_game")
    local pick = nil
    for _, p in ipairs((ng and ng.panels) or {}) do
        local m = p.data and p.data.mode
        if m and m ~= "PREV" and m ~= "NEXT" and m ~= GameMode.CHALLENGES:toString() and not pick then pick = p end
        if m == GameMode.SANDBOX:toString() then pick = p end
    end
    if pick then ng:onItemClick(pick, 0, 0); say("playstyle " .. tostring(pick.data.mode)); ng:clickPlay() end
end)
-- the mod: its town chosen for the player, then its map board over the sandbox settings
step(120, function()
    local b = board()
    check(vis(b), "the mod's map board is up (it took the spawn and sandbox screens over)", tostring(b ~= nil))
    shot("board")
end)
step(10, function()
    local b, o = board(), firstOrigin()
    if b and o then b:selectOrigin(o); say("hometown " .. tostring(o.id)) end
end)
step(150, function() shot("board_hometown_card") end)
step(10, function() local b = board(); if b then b:onChooseAnother() end end)
step(90, function() local b = board(); if b then b:onOpenPosters() end end)
step(60, function() check(board() and board().postersView, "the poster flyers open"); shot("poster_1") end)
for k = 2, 5 do
    step(10, function() local b = board(); if b then b:onPosterNext() end end)
    step(50, function() shot("poster_" .. k) end)
end
step(10, function() local b = board(); if b then b:onClosePosters() end end)
-- the postcard screen (the mod's other origin screen, TIYLOriginSelect), over the board for its picture
step(40, function()
    local ok = pcall(function()
        local pc = TIYL.OriginSelect:new()
        pc:initialise(); pc:instantiate(); pc:addToUIManager(); pc:setAlwaysOnTop(true)
        S.pc = pc
    end)
    check(ok and S.pc ~= nil, "the postcard screen opens")
end)
step(60, function() shot("postcards_page_1") end)
step(10, function() if S.pc then pcall(function() S.pc:onNextPile() end) end end)
step(60, function() shot("postcards_page_2") end)
step(10, function() if S.pc then pcall(function() S.pc:onNextPile() end) end end)
step(60, function() shot("postcards_page_3") end)
step(10, function()
    if S.pc then pcall(function() S.pc:setVisible(false); S.pc:removeFromUIManager() end); S.pc = nil end
    local b, o = board(), firstOrigin()
    if b and o then b:selectOrigin(o) end
end)
-- a hometown confirmed: the job clippings
step(150, function()
    local b = board()
    if b then
        pcall(function() if b.saveNameEntry and (b.saveNameEntry:getText() or "") == "" then b.saveNameEntry:setText("tiylqa") end end)
        b:onConfirm()
    end
end)
-- the hometown's Next: the game's own Sandbox Options (the mod's page among them), then their Next
step(90, function()
    local so = MS() and MS().sandOptions
    check(vis(so), "Next from the board: the game's Sandbox Options")
    shot("sandbox_options")
    local hit = nil
    for i, it in ipairs((so and so.listbox and so.listbox.items) or {}) do
        if it.text == "This Is Your Life" or tostring(it.text):find("Your Life", 1, true) then hit = i end
    end
    if hit then so.listbox.selected = hit; so:onMouseDownListbox(so.listbox.items[hit].item) end
    check(hit ~= nil, "the Sandbox Options have the mod's page", tostring(hit))
end)
step(40, function() shot("sandbox_this_is_your_life") end)
step(10, function()
    local so = MS() and MS().sandOptions
    if so then so:onOptionMouseDown({ internal = "PLAY" }, 0, 0) end
end)
step(120, function()
    check(vis(jobs()), "Next: the mod's job clippings", tostring(jobs() ~= nil))
    shot("jobs")
end)
step(10, function() local j = jobs(); if j then j:openDetails(1) end end)
step(60, function() check(jobs() and jobs().selectedDefinition ~= nil, "a clipping opens its job's details"); shot("job_details") end)
step(10, function() local j = jobs(); if j then j:onChooseAnother() end end)
step(30, function()
    local j = jobs()
    local n = j and j.additionalProfessions and #j.additionalProfessions or 0
    say("compatibility jobs: " .. n)
    if j and n > 0 then j:populateCompatibilityJobs(); j:onNextPage() end
end)
step(60, function() shot("compatibility_jobs") end)
step(10, function() local j = jobs(); if j and j.compatibilityOpen then j:closeCompatibilityJobs() end end)
-- a job confirmed: the traits
step(20, function() local j = jobs(); if j then j:openDetails(1) end end)
step(30, function() local j = jobs(); if j then j:onConfirm() end end)
step(90, function() check(vis(traits()), "Next: the mod's traits", tostring(traits() ~= nil)); shot("traits") end)
step(10, function() local t = traits(); if t then t:onRandom() end end)
step(60, function() shot("traits_random") end)
-- Back from the traits: the jobs again; then forward again
step(10, function() local t = traits(); if t then t:onBack() end end)
step(60, function() check(vis(jobs()), "Back from the traits: the job clippings"); shot("back_traits_to_jobs") end)
-- (for the looks: a job that leaves the points at zero, Unemployed; the first clipping's job costs points)
step(10, function()
    local j = jobs()
    local pr = MS() and MS().charCreationProfession
    local def, idx = nil, nil
    for i, e in ipairs((pr and pr.listboxProf and pr.listboxProf.items) or {}) do
        local id = nil
        pcall(function() id = e.item:getType():getName() end)
        if id == "unemployed" then def, idx = e.item, i end
    end
    if j and def then j:openDefinition(def, idx); say("job for the looks: unemployed") elseif j then j:openDetails(1) end
end)
step(20, function() local j = jobs(); if j then j:onConfirm() end end)
-- Next from the traits: the looks (the game's own screen, the mod's skin on it); the form cleared first (a random
-- set can leave the points below zero, and the mod rightly holds Next then)
step(40, function() local t = traits(); if t then pcall(function() t:onReset() end) end end)
step(40, function() local t = traits(); if t then t:onContinue() end end)
step(120, function()
    local cm = MS() and MS().charCreationMain
    check(vis(cm), "Next: the looks screen (the game's own, the mod's skin)")
    shot("looks")
end)
step(10, function() pcall(TIYL.Flow.returnToTraitsFromAppearance) end)
step(60, function() check(vis(traits()), "Back from the looks: the traits"); shot("back_looks_to_traits") end)
step(10, function() local t = traits(); if t then t:onBack() end end)
step(40, function() local j = jobs(); if j then j:onBack() end end)
step(90, function()
    local so = MS() and MS().sandOptions
    check(vis(so), "Back from the jobs: the Sandbox Options (the game's own Back path)")
    shot("back_jobs_to_sandbox")
    if so then so:onOptionMouseDown({ internal = "BACK" }, 0, 0) end
end)
step(120, function() check(vis(board()), "Back from the Sandbox Options: the map board"); shot("back_sandbox_to_board") end)
-- the controller: the board with a pad's focus (the mod's own nav: TIYLJoypadNav)
step(20, function()
    local b = board()
    if b then
        S.fakePad = { focus = b }
        pcall(function() b:onGainJoypadFocus(S.fakePad) end)
        pcall(function() b:onJoypadDirRight(S.fakePad) end)
        say("pad focus on " .. tostring(b.joypadFocusKey))
    end
end)
step(40, function() shot("board_pad_focus") end)
-- a poster story's pick: what follows (the story fills in the job and the look and presses Play itself; Play is held
-- here and only counted, so no game starts)
step(20, function()
    local b = board()
    if b then pcall(function() b:onLoseJoypadFocus(S.fakePad) end) end
    S.plays = 0
    S.playWas = CharacterCreationMain.onOptionMouseDown
    CharacterCreationMain.onOptionMouseDown = function(self, button, x, y)
        if button == self.playButton then S.plays = S.plays + 1; say("held: the looks screen's Play (the game would start)"); return end
        return S.playWas(self, button, x, y)
    end
    local ok, err = pcall(function() TIYL.Flow.completePosterStory("wizardskeep") end)
    say("poster story wizardskeep: " .. tostring(ok) .. " " .. tostring(err or ""))
end)
-- (the poster's pick resumes where the board came over: the game's Sandbox Options first, then their Next)
step(90, function()
    local so = MS() and MS().sandOptions
    say("after the poster pick: Sandbox Options up " .. tostring(vis(so)))
    shot("poster_story_sandbox")
    if vis(so) then so:onOptionMouseDown({ internal = "PLAY" }, 0, 0) end
end)
step(150, function()
    local d = MS() and MS().desc
    local who = nil
    pcall(function() who = d:getForename() .. " " .. d:getSurname() end)
    check(S.plays >= 1, "a poster story fills in the character and presses Play by itself (held here)", "Play pressed " .. S.plays .. " time(s), the character " .. tostring(who) .. ", job " .. tostring(TIYL.ProfessionChosen))
    shot("poster_story_after_pick")
    CharacterCreationMain.onOptionMouseDown = S.playWas
end)
step(10, function()
    for _, id in ipairs({ "wizardskeep", "bakesale", "carfixation", "catfish", "dixiecabin" }) do
        local st = TIYL.PosterStories and TIYL.PosterStories.get and TIYL.PosterStories.get(id)
        if st and st.player then
            local p = st.player
            say("story " .. id .. ": " .. tostring(p.forename) .. " " .. tostring(p.surname) .. ", job " .. tostring(p.professionId) .. ", female " .. tostring(p.female))
        end
    end
    pcall(TIYL.Flow.abandon)
end)

local frames, fin = 0, 0
local function tick()
    if fin > 0 then
        fin = fin + 1
        if fin > 3 then Events.OnFETick.Remove(tick); say("DONE") end
        return
    end
    local st = S.steps[S.i]
    if not st then
        say("end: " .. S.pass .. " pass, " .. S.fail .. " fail")
        say((S.fail == 0) and ("VERDICT PASS " .. S.pass) or ("VERDICT FAIL " .. S.fail))
        fin = 1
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
Events.OnFETick.Add(tick)
