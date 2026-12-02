-- ZeDUI/tools/qa/tiyl_game.lua  (Dec 1 2026, QA; tag tiylg): IN GAME, This Is Your Life's in-game screens for the
-- director's side by side, the mod alone (ZeDQAShim's bridge, ZeD off) or with ZeD. ONLY ON A THROWAWAY SAVE
-- (Saves/Sandbox/ZeD-Shots-TiylVan or ZeD-Shots-TiylZed, copies of ZeD-QA with the mod added; deleted after):
--   the Survivor Journal, each of its four pages (Life, Milestones, Health, Diary), opened as its key does;
--   the Riverside Survey (TIYL.RiversideSurvey.open, as its key);
--   a milestone pop-up (the mod's own queueNotice with its first milestone);
--   the ability slot (off in this version of the mod: TIYL.Settings.abilitiesEnabled() is false; drawn on its own);
--   a voice line (the mod's voice engine reacting to "very_hungry"; the bubble is the game's Say, or ZeD's);
--   the design brief: a notebook, a pen and electronics scrap given, TIYL.DesignBrief.begin (its timed action), then
--   the schematic it makes and its "Study" option in the item's right-click menu.
-- The mod's sandbox options set on for the run. Pictures tiylg<v|z>_NN_<what>.png. Takes back what it gave.
-- grep "ZEDQA tiylg".
local TAG = "tiylg"
local Z = (ZeD ~= nil and ZeD_CharacterWindow ~= nil)
local SIDE = Z and "z" or "v"
local function say(s) print("ZEDQA " .. TAG .. " " .. tostring(s)) end
local S = { pass = 0, fail = 0, i = 1, steps = {}, n = 0, given = {} }
local function check(ok, what, detail)
    if ok then S.pass = S.pass + 1 else S.fail = S.fail + 1 end
    say((ok and "PASS " or "FAIL ") .. what .. ((detail ~= nil and detail ~= "") and (" | " .. tostring(detail)) or ""))
    return ok and true or false
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiylg%s_%02d_%s", SIDE, S.n, what)
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name)
end
local function step(frames, fn) S.steps[#S.steps + 1] = { n = frames, fn = fn } end
local p = getPlayer()
local function give(t) local it = nil; pcall(function() it = p:getInventory():AddItem(t) end); if it then S.given[#S.given + 1] = it end; return it end

step(30, function()
    local w = nil
    pcall(function() w = getWorld():getWorld() end)
    S.ok = (w == "ZeD-Shots-TiylVan" or w == "ZeD-Shots-TiylZed")
    check(S.ok, "the game is a throwaway copy with the mod", tostring(w) .. ", ZeD " .. tostring(Z))
    check(TIYL ~= nil and TIYL.SurvivorJournal ~= nil, "This Is Your Life is loaded")
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableScriptedStarts", "EnableSurvivorJournal", "EnableThisIsYourVoice",
                         "EnableMilestonePopups", "EnableCustomProfession", "EnableCustomAppearance" }) do
        SandboxVars.ThisIsYourLife[k] = true
    end
    pcall(function() p:setGodMod(true) end)
end)
-- ===================================================================== the Survivor Journal, its four pages
step(10, function()
    if not S.ok then return end
    local ok, err = pcall(function()
        local j = TIYL.SurvivorJournal:new(0)
        j:initialise(); j:addToUIManager()
        TIYL.SurvivorJournal.instance = j
        j:setVisible(true); j:bringToTop()
        S.j = j
    end)
    check(ok and S.j ~= nil, "the Survivor Journal opens", tostring(err or ""))
end)
for page = 1, 4 do
    step(10, function() if S.j then pcall(function() S.j:switchPage(page) end) end end)
    step(90, function() if S.j then say("journal page " .. page .. " (" .. tostring(S.j.page) .. ")"); shot("journal_page_" .. page) end end)
end
step(10, function() if S.j then pcall(function() S.j:setVisible(false); S.j:removeFromUIManager() end); TIYL.SurvivorJournal.instance = nil end end)
-- ===================================================================== the Riverside Survey
step(30, function()
    if not S.ok then return end
    local ok, err = pcall(function() TIYL.RiversideSurvey.open() end)
    check(ok, "the Riverside Survey opens", tostring(err or ""))
end)
step(60, function() shot("riverside_survey") end)
step(10, function()
    pcall(function()
        local list = UIManager.getUI()
        for i = list:size() - 1, 0, -1 do
            local t = list:get(i):getTable()
            if t and t.Type == "TIYLRiversideSurvey" then t:close() end
        end
    end)
end)
-- ===================================================================== a milestone pop-up
step(30, function()
    if not S.ok then return end
    local d = TIYL.Milestones and TIYL.Milestones.definitions and TIYL.Milestones.definitions[1]
    local ok, err = pcall(function() TIYL.Milestones.queueNotice(d) end)
    check(ok and d ~= nil, "a milestone pop-up is queued (the mod's first milestone)", tostring(d and (d.id or d.titleKey)) .. " " .. tostring(err or ""))
end)
step(45, function() shot("milestone_popup") end)
-- ===================================================================== the ability slot (off in this version)
step(90, function()
    if not S.ok then return end
    say("abilities in this version: " .. tostring(TIYL.Settings.abilitiesEnabled()) .. ", hotbar " .. tostring(TIYL.Settings.hotbarEnabled()))
    local ok, err = pcall(function()
        local s = TIYL.AbilitySlot:new(0)
        s:initialise(); s:addToUIManager(); s:setVisible(true)
        S.slot = s
    end)
    check(ok and S.slot ~= nil, "the ability slot draws on its own (the game never shows it in this version)", tostring(err or ""))
end)
step(45, function() shot("ability_slot") end)
step(10, function() if S.slot then pcall(function() S.slot:setVisible(false); S.slot:removeFromUIManager() end) end end)
-- ===================================================================== a voice line
step(20, function()
    if not S.ok then return end
    local en = false
    pcall(function() en = TIYV.isEnabled(p) end)
    say("This Is Your Voice on: " .. tostring(en))
    local ok, err = pcall(function() TIYV.Engine.react("very_hungry", p) end)
    check(ok, "the voice engine speaks a line (very_hungry)", tostring(err or ""))
end)
step(40, function() shot("voice_line") end)
-- ===================================================================== the design brief
step(10, function()
    if not S.ok then return end
    give("Base.Notebook"); give("Base.Pen"); give("Base.ElectronicsScrap"); give("Base.ElectronicsScrap")
    local ok, a, b = pcall(function() return TIYL.DesignBrief.begin(p) end)
    say("design brief: " .. tostring(ok) .. " " .. tostring(a) .. " " .. tostring(b))
    S.briefOk = ok and a == true
    check(ok, "the design brief starts (TIYL.DesignBrief.begin)", tostring(b))
end)
step(60, function() shot("design_brief_action") end)
step(10, function() pcall(function() setGameSpeed(4) end) end)
step(600, function()
    pcall(function() setGameSpeed(1) end)
    -- the schematic it made (an item with modData TIYLRecipe)
    local sch = nil
    pcall(function()
        local items = p:getInventory():getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            if it:getModData().TIYLRecipe then sch = it end
        end
    end)
    check(sch ~= nil, "the design brief made a schematic", tostring(sch and sch:getDisplayName()))
    S.sch = sch
    if sch then
        S.given[#S.given + 1] = sch
        local ok = pcall(function()
            local x, y = getCore():getScreenWidth() / 2, getCore():getScreenHeight() / 2
            S.menu = ISInventoryPaneContextMenu.createMenu(0, true, { sch }, x, y)
        end)
        check(ok, "the schematic's right-click menu opens")
    end
end)
step(40, function()
    if S.menu then
        local has = false
        pcall(function() for _, o in ipairs(S.menu.options or {}) do if tostring(o.name):find("Study", 1, true) or tostring(o.name) == getText("UI_TIYL_DesignBrief_StudyOption") then has = true end end end)
        check(has, "the menu has the schematic's Study option")
    end
    shot("design_brief_study_option")
end)
step(10, function()
    pcall(function() if S.menu then S.menu:setVisible(false); S.menu:removeFromUIManager() end end)
    pcall(function() if ISContextMenu and ISContextMenu.get then ISContextMenu.get(0, 0, 0):hideAndChildren() end end)
    for _, it in ipairs(S.given) do pcall(function() p:getInventory():Remove(it) end) end
    pcall(function() p:setGodMod(true) end)
end)

local frames, fin = 0, 0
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
    frames = frames + 1
    if frames >= st.n then
        frames = 0
        S.i = S.i + 1
        local ok, err = pcall(st.fn)
        if not ok then check(false, "step " .. (S.i - 1) .. " ran without an error", err) end
    end
end
Events.OnRenderTick.Add(tick)
