-- ZeDUI/tools/qa/tiyl_zed.lua  (Dec 1 2026, QA; tag tiylz): MAIN MENU ONLY, ZeD ON with This Is Your Life
-- (zedqa_menu_mods_run.ps1 -ModList tiyl_zed_mods.txt). The ZeD side of the director's side by side: what ZeD puts in
-- each place of the mod's character screens (ModSupport/ThisIsYourLife.lua): New game, ZeD's town list with the mod's
-- town, the Hometown page (its hometowns and the five poster stories), Back, then a hometown through ZeD's Sandbox
-- (the mod's page there), Occupation and Traits, Looks, and Back from each; a poster story's pick (the mod's own
-- screens run and press Play: Play held and counted, no game starts). Dark theme. Pictures tiylz_NN_<what>.png.
-- Puts back the theme. grep "ZEDQA tiylz".
local TAG = "tiylz"
local MM = ZeD and ZeD.MainMenu
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0 }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylz_%02d_%s", S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local function win(view)
    local r = MM.root
    if not r then return nil end
    if view == "newgame" then return r.newWin end
    for _, rv in ipairs(MM.views or {}) do if rv.view == view then return r[rv.field] end end
    return nil
end
local function up(view) local w = win(view); return MM.view == view and w ~= nil and w:isVisible() end
local function opt(id) return ZeD.Settings.opts and ZeD.Settings.opts.dict and ZeD.Settings.opts.dict[id] end
local function setTheme(i) local o = opt("baseTheme"); if o then pcall(function() o:setValue(i) end); pcall(ZeD.Settings.applyThemeNow) end end
local function tiylRow(w, kind, id)
    for i, it in ipairs(w:items()) do
        if it.tiyl and it.tiyl.kind == kind and (id == nil or it.tiyl.id == id) then return i end
    end
    return nil
end
local function toTiylPage()
    local w = win("spawn")
    if not w then return end
    for i, it in ipairs(w:items()) do
        if it.region and it.region.name == TIYL.REGION_NAME then pcall(function() w:pick(i) end); w.sel = i end
    end
end

step(60, function()
    check(MM ~= nil and TIYL ~= nil and TIYL.Flow ~= nil, "ZeD and This Is Your Life are loaded")
    pcall(function() S.themeWas = opt("baseTheme"):getValue() end)
    setTheme(1)
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableScriptedStarts", "EnableSurvivorJournal", "EnableThisIsYourVoice",
                         "EnableMilestonePopups", "EnableCustomProfession", "EnableCustomAppearance" }) do
        SandboxVars.ThisIsYourLife[k] = true
    end
    SandboxVars.ThisIsYourLife.QuickStart = false
    if MM.view ~= "main" then pcall(MM.showView, "main") end
end)
step(40, function() shot("desk") ; pcall(MM.act.newGame) end)
step(90, function()
    local w = win("newgame")
    check(up("newgame"), "ZeD's New game is up")
    shot("new_game")
    local sb = nil
    for i, d in ipairs((w and w:items()) or {}) do if d.mode == GameMode.SANDBOX:toString() then sb = i end end
    if w and sb then w.sel = sb; w.focusId = "icon:" .. sb; w:next() end
end)
step(90, function() if up("world") then pcall(function() win("world"):next() end) end end)
step(60, function()
    check(up("spawn"), "Next: ZeD's town list", tostring(MM.view))
    toTiylPage()
end)
step(60, function()
    local w = win("spawn")
    local it = w and w:items()[w.sel]
    check(it and it.region and it.region.name == TIYL.REGION_NAME, "the mod's town is in ZeD's list and picked", tostring(it and it.name))
    shot("town_list_this_is_your_life")
    if w then w:next() end
end)
step(90, function()
    check(up("tiyl"), "Next: ZeD's Hometown page", tostring(MM.view))
    shot("hometown_page")
    local w = win("tiyl")
    local r = w and tiylRow(w, "origin", "riverside")
    if r then pcall(function() w:pick(r) end); w.sel = r end
end)
step(60, function() shot("hometown_riverside") end)
for _, id in ipairs({ "wizardskeep", "bakesale", "carfixation", "catfish", "dixiecabin" }) do
    step(10, function()
        local w = win("tiyl")
        local r = w and tiylRow(w, "story", id)
        if r then pcall(function() w:pick(r) end); w.sel = r; w.focusId = "town:" .. r end
    end)
    step(50, function() shot("story_" .. id) end)
end
-- Back from the Hometown page: the town list
step(10, function() local w = win("tiyl"); if w then w:back() end end)
step(60, function() check(up("spawn"), "Back from the Hometown page: the town list", tostring(MM.view)); shot("back_hometown_to_towns") end)
step(10, function() toTiylPage() end)
step(20, function() local w = win("spawn"); if w then w:next() end end)
step(60, function()
    local w = win("tiyl")
    local r = w and tiylRow(w, "origin", "riverside")
    if r then pcall(function() w:pick(r) end); w.sel = r end
end)
-- a hometown's Next: ZeD's Sandbox (the mod's page there), Occupation and Traits, Looks
step(20, function() local w = win("tiyl"); if w then w:next() end end)
step(120, function()
    check(up("sandbox"), "Next from the Hometown page: ZeD's Sandbox", tostring(MM.view))
    shot("sandbox")
    local w = win("sandbox")
    if w then
        for i, p in ipairs(w:pages()) do if tostring(p.title):find("Your Life", 1, true) then w.pageIdx = i end end
    end
end)
step(40, function() shot("sandbox_this_is_your_life") end)
step(10, function() local w = win("sandbox"); if w then w:next() end end)
step(120, function() check(up("traits"), "Next: ZeD's Occupation and Traits", tostring(MM.view)); shot("occupation_traits") end)
step(10, function() local w = win("traits"); if w then w:next() end end)
step(120, function() check(up("looks"), "Next: ZeD's Looks", tostring(MM.view)); shot("looks") end)
step(10, function() local w = win("looks"); if w then w:back() end end)
step(60, function() check(up("traits"), "Back from Looks: Occupation and Traits", tostring(MM.view)); shot("back_looks_to_traits") end)
step(10, function() local w = win("traits"); if w then w:back() end end)
step(60, function() check(up("sandbox"), "Back from Traits: Sandbox", tostring(MM.view)); shot("back_traits_to_sandbox") end)
step(10, function() local w = win("sandbox"); if w then w:back() end end)
step(90, function() say("Back from Sandbox: view " .. tostring(MM.view)); shot("back_sandbox") end)
-- a poster story's pick: the mod's own screens run and press Play (held here)
step(20, function()
    if not up("tiyl") then
        if up("spawn") then toTiylPage(); local w = win("spawn"); if w then w:next() end end
    end
end)
step(60, function()
    local w = win("tiyl")
    if not w then say("no Hometown page for the story"); return end
    local r = tiylRow(w, "story", "carfixation")
    if r then pcall(function() w:pick(r) end); w.sel = r end
    S.plays = 0
    S.playWas = CharacterCreationMain.onOptionMouseDown
    CharacterCreationMain.onOptionMouseDown = function(self, button, x, y)
        if button == self.playButton then S.plays = S.plays + 1; say("held: the looks screen's Play (the game would start)"); return end
        return S.playWas(self, button, x, y)
    end
    w:next()
end)
step(60, function() say("after the story's Next: view " .. tostring(MM.view)); shot("story_after_next") end)
step(120, function()
    if up("sandbox") then shot("story_sandbox"); local w = win("sandbox"); if w then w:next() end end
end)
step(150, function()
    check((S.plays or 0) >= 1, "a poster story runs the mod's own screens and presses Play (held here)", "Play pressed " .. tostring(S.plays) .. ", view " .. tostring(MM.view) .. ", job " .. tostring(TIYL.ProfessionChosen))
    shot("story_after_play")
    if S.playWas then CharacterCreationMain.onOptionMouseDown = S.playWas end
    pcall(TIYL.Flow.abandon)
    setTheme(S.themeWas or 1)
    pcall(MM.showView, "main")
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
