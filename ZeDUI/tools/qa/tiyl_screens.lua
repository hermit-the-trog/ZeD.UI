-- ZeDUI/tools/qa/tiyl_screens.lua  (Dec 1 2026, QA; tag tiyls): MAIN MENU ONLY, ZeD ON with This Is Your Life
-- (zedqa_menu_mods_run.ps1 -ModList tiyl_zed_mods.txt; tiyl_screens_run.ps1 runs it at 4K and in a 1280x800 window).
-- The mod's new-character pages in ZeD's parts, full screen over the desk (Build 702b236dc, ModSupport/TIYL_*.lua):
--   the town list -> the board (postcards, flyers, the Spawn Selector's note, the poster carousel) -> ZeD's Sandbox ->
--   the jobs (the newspaper, a clipping, the modded jobs) -> the trait form -> the ID record -> Play (held, counted);
--   every Back one step; the pad on each page (the D-pad walk, A, B; LB / RB in the carousel and on the looks figure;
--   X Randomise and Y Filed on the form); the art inside the screen and above ZeD's foot; NO page of the mod's own
--   ever left up over the desk (checked at every picture); a poster story runs the mod's own screens and presses Play.
-- The game's saved trait builds (Lua/saved_builds.txt) get one QA build for the Y check, removed again here; the run
-- script also puts the file back. Dark theme. Pictures tiyls_<size>_NN_<what>.png. grep "ZEDQA tiyls".
local TAG = "tiyls"
local MM = ZeD and ZeD.MainMenu
local Z = ZeD and ZeD.TIYL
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
local function ms() return MainScreen and MainScreen.instance end
local function prof() return ms() and ms().charCreationProfession end

-- any page of the mod's own (its classes, or anything of its in the UI list) up over the desk
local function modLeft()
    local out = {}
    for _, k in ipairs({ "OriginSelect", "OriginMapBoard", "ProfessionSelect", "TraitSelect" }) do
        local c = TIYL and TIYL[k]
        local inst = c and c.instance
        if inst then pcall(function() if inst:isVisible() then out[#out + 1] = "TIYL." .. k end end) end
    end
    pcall(function()
        local list = UIManager.getUI()
        for i = 0, list:size() - 1 do
            local o = list:get(i)
            local t = o:getTable()
            local ty = t and tostring(t.Type or "")
            if ty and not ty:find("ZeD_", 1, true) and o:isVisible() and (ty:find("Origin", 1, true) or ty:find("Profession", 1, true)
                or ty:find("TraitSelect", 1, true) or ty:find("Appearance", 1, true)) and ty:find("TIYL", 1, true) then out[#out + 1] = ty end
        end
    end)
    -- the game's own creation screens must stay hidden too (ZeD's redirect)
    local m = ms()
    for _, f in ipairs({ "charCreationProfession", "charCreationMain", "mapSpawnSelect", "sandOptions" }) do
        local s = m and m[f]
        if s then pcall(function() if s:isVisible() and s:getX() > -5000 then out[#out + 1] = "game's " .. f end end) end
    end
    return out
end
local function shot(what)
    S.n = S.n + 1
    local name = string.format("tiyls_%s_%02d_%s", SZ, S.n, what)
    local left = modLeft()
    check(#left == 0, "nothing of the mod's own (or the game's screens) over the desk at " .. what, table.concat(left, ", "))
    pcall(function() getCore():TakeFullScreenshot(name .. ".png") end)
    say("shot " .. name .. " (view " .. tostring(MM.view) .. ")")
end
-- the pad: ZeD's own controller entry points, as the main menu's joypad calls them
local function pad(b) pcall(MM.joyDown, ms(), b) end
local function dir(d) pcall(MM.joyDir, ms(), d) end
-- a rectangle inside the room between top and the foot
local function inside(r, top, foot, what)
    if not r then return check(false, what .. ": laid out") end
    local ok = r.x >= -1 and r.y >= top - 1 and r.x + r.w <= SW + 1 and r.y + r.h <= SH - foot + 1
    return check(ok, what .. " inside the screen and above ZeD's foot", string.format("%d,%d %dx%d; room %d..%d", r.x, r.y, r.w, r.h, top, SH - foot))
end
local function overlap(a, b)
    local ox = math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
    local oy = math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
    if ox <= 0 or oy <= 0 then return 0 end
    return (ox * oy) / math.min(a.w * a.h, b.w * b.h)
end
local function specIds(w)
    local t = {}
    for _, s in ipairs((w and w._specs) or {}) do t[#t + 1] = tostring(s.id) end
    return t
end
local function hasSpec(w, pre)
    for _, s in ipairs((w and w._specs) or {}) do if tostring(s.id):sub(1, #pre) == pre then return s end end
    return nil
end
local function toBoard()
    local w = win("spawn")
    if not w then return end
    for i, it in ipairs(w:items()) do
        if it.region and it.region.name == TIYL.REGION_NAME then pcall(function() w:pick(i) end); w.sel = i end
    end
    w:next()
end
local function traitIds()
    local t = {}
    pcall(function() for _, e in ipairs(prof().listboxTraitSelected.items) do t[#t + 1] = tostring(e.item:getType()) end end)
    table.sort(t)
    return table.concat(t, ",")
end

-- ---------------------------------------------------------------------------
step(60, function()
    check(MM ~= nil and TIYL ~= nil and TIYL.Flow ~= nil and Z ~= nil and Z.pick ~= nil, "ZeD, This Is Your Life and ZeD's pages for it are loaded")
    say("screen " .. SW .. "x" .. SH)
    pcall(function() S.themeWas = opt("baseTheme"):getValue() end)
    -- (the theme for the run: Dark; tiyl_screens_run.ps1 -Theme 3 makes a copy of this file with High contrast)
    S.themeIdx = 1
    S.themeKey = ({ "dark", "light", "hicon" })[S.themeIdx]
    setTheme(S.themeIdx)
    SandboxVars.ThisIsYourLife = SandboxVars.ThisIsYourLife or {}
    for _, k in ipairs({ "EnableOriginTraits", "EnableScriptedStarts", "EnableSurvivorJournal", "EnableThisIsYourVoice",
                         "EnableMilestonePopups", "EnableCustomProfession", "EnableCustomAppearance" }) do
        SandboxVars.ThisIsYourLife[k] = true
    end
    SandboxVars.ThisIsYourLife.QuickStart = false
    if MM.view ~= "main" then pcall(MM.showView, "main") end
end)
step(40, function() pcall(MM.act.newGame) end)
step(90, function()
    local w = win("newgame")
    local sb = nil
    for i, d in ipairs((w and w:items()) or {}) do if d.mode == GameMode.SANDBOX:toString() then sb = i end end
    if w and sb then w.sel = sb; w.focusId = "icon:" .. sb; w:next() end
end)
step(90, function() if up("world") then pcall(function() win("world"):next() end) end end)
step(60, function() check(up("spawn"), "Sandbox, then World: ZeD's town list", tostring(MM.view)); toBoard() end)

-- THE BOARD ----------------------------------------------------------------
step(90, function()
    local w = win("tiyl")
    check(up("tiyl"), "the mod's town's Next: the board, full screen", tostring(MM.view))
    check(w and w:getWidth() == SW and w:getHeight() == SH and w:getAbsoluteX() == 0 and w:getAbsoluteY() == 0, "the board covers the whole screen",
        w and string.format("%d,%d %dx%d", w:getAbsoluteX(), w:getAbsoluteY(), w:getWidth(), w:getHeight()))
    if not w then return end
    local top, foot = w:titleH(), w:footH()
    inside(w:mapLayout(), top, foot, "board: the map")
    local cards = w:cardLayout()
    check(#cards == 12, "board: twelve postcards", #cards)
    local out, worst = 0, 0
    for i, c in ipairs(cards) do
        if c.x < -1 or c.y < top - 1 or c.x + c.w > SW + 1 or c.y + c.h > SH - foot + 1 then out = out + 1 end
        for j = i + 1, #cards do worst = math.max(worst, overlap(c, cards[j])) end
    end
    check(out == 0, "board: every postcard inside the screen and above the foot", out .. " outside")
    check(worst < 0.35, "board: no postcard mostly hidden under another", string.format("largest overlap %.0f%%", worst * 100))
    local n = w:noteRect()
    if n then inside(n, top, foot, "board: the Spawn Selector's note") else say("board: no Spawn Selector note (its picture is missing)") end
    shot("board")
end)
-- the pad on the board: the D-pad walks the postcards, the flyers and the band
step(10, function() MM.forceGamepad = true; local w = win("tiyl"); if w then w.focusId = nil end; dir("right") end)
step(20, function()
    local w = win("tiyl")
    S.f1 = w and w.focusId
    dir("right"); dir("right")
end)
step(20, function()
    local w = win("tiyl")
    S.f2 = w and w.focusId
    dir("down"); dir("down")
end)
step(30, function()
    local w = win("tiyl")
    S.f3 = w and w.focusId
    say("board pad stops: " .. tostring(S.f1) .. " > " .. tostring(S.f2) .. " > " .. tostring(S.f3))
    check(S.f1 ~= nil and S.f2 ~= nil and S.f3 ~= nil and S.f2 ~= S.f1, "board pad: the D-pad walks its stops", table.concat(specIds(w), " "))
    shot("board_pad")
end)
-- the poster carousel by the pad: A on Posters, RB / LB turn, B closes
step(10, function() local w = win("tiyl"); if w then w.focusId = "posters" end; pad(Joypad.AButton) end)
step(40, function()
    local w = win("tiyl")
    check(w and w.posters == true, "board pad: A on Posters opens the carousel", tostring(w and w.focusId))
    S.pi0 = w and w.pi
    if w then inside(w:posterRect(nil), w:titleH(), w:footH(), "carousel: the poster") end
    shot("carousel")
    pad(Joypad.RBumper)
end)
step(30, function()
    local w = win("tiyl")
    check(w and w.pi == (S.pi0 or 1) + 1, "carousel pad: RB the next poster", tostring(w and w.pi))
    shot("carousel_rb")
    pad(Joypad.LBumper)
end)
step(30, function()
    local w = win("tiyl")
    check(w and w.pi == (S.pi0 or 1), "carousel pad: LB the poster before", tostring(w and w.pi))
    pad(Joypad.BButton)
end)
step(30, function()
    local w = win("tiyl")
    check(up("tiyl") and w and w.posters == false, "carousel pad: B closes it, the board stays", tostring(MM.view))
end)
-- a postcard by the pad: A picks it, B puts it back, B again leaves the board
step(10, function()
    local w = win("tiyl")
    local c = w and w:cardLayout()[2]
    S.card = c and c.origin
    if w and S.card then w.focusId = "card:" .. tostring(S.card.id) end
    pad(Joypad.AButton)
end)
step(60, function()
    local w = win("tiyl")
    check(w and S.card and w.sel == S.card, "board pad: A on a postcard picks it", tostring(S.card and S.card.id))
    if w then
        local top, foot = w:titleH(), w:footH()
        inside(w:reverseLayout(), top, foot, "board: the picked postcard's back")
        inside(w:mapLayout(), top, foot, "board: the map beside a picked postcard")
        check(#w:cardLayout() == 11, "board: eleven postcards with one picked", #w:cardLayout())
    end
    shot("board_card_picked")
    pad(Joypad.BButton)
end)
step(30, function()
    local w = win("tiyl")
    check(up("tiyl") and w and w.sel == nil, "board Back (B) with a card picked: the card put back, the board stays", tostring(MM.view))
    shot("board_back_card")
    pad(Joypad.BButton)
end)
step(60, function()
    check(up("spawn"), "board Back (B) again: ZeD's town list", tostring(MM.view))
    shot("back_board_to_towns")
    MM.forceGamepad = nil
    toBoard()
end)
-- a postcard's This is your life: on to ZeD's Sandbox
step(90, function()
    local w = win("tiyl")
    check(up("tiyl"), "the town list's Next again: the board", tostring(MM.view))
    local c = w and w:cardLayout()[1]
    S.card = c and c.origin
    if w and S.card then w:pickCard(S.card) end
end)
step(30, function()
    -- the band's "This is your life" by the pad (focus goes there as a card is picked); Build's blocker (Dec 1): the
    -- page's confirm FIELD shadows the board's confirm METHOD, so this fails until fixed. Then the pick by hand.
    local w = win("tiyl")
    MM.forceGamepad = true
    if w then w.focusId = "confirm" end
    local ok, err = pcall(MM.joyDown, ms(), Joypad.AButton)
    MM.forceGamepad = nil
    local took = TIYL.PendingOriginId ~= nil
    check(ok and took, "board: This is your life (pad A on the band's button) takes the hometown", tostring(err) .. ", hometown " .. tostring(TIYL.PendingOriginId))
    local ok2, err2 = pcall(function() w:enter() end)
    say("board: enter() " .. tostring(ok2) .. " " .. tostring(err2))
    if not TIYL.PendingOriginId and S.card then
        say("going past the board with Z.pick(origin, " .. tostring(S.card.id) .. ")")
        Z.pick("origin", S.card.id)
    end
end)
step(150, function()
    check(up("sandbox"), "a postcard's This is your life: ZeD's Sandbox", tostring(MM.view) .. ", hometown " .. tostring(TIYL.PendingOriginId))
    local w = win("sandbox")
    if w then for i, p in ipairs(w:pages()) do if tostring(p.title):find("Your Life", 1, true) then w.pageIdx = i end end end
    -- the mod's two options ticked on its Sandbox page (the screen's own boxes count first)
    pcall(function()
        local c = ms().sandOptions.controls
        for _, k in ipairs({ "EnableCustomProfession", "EnableCustomAppearance" }) do
            local b = c["ThisIsYourLife." .. k]
            if b and b.selected then b.selected[1] = true end
        end
    end)
    say("custom profession " .. tostring(Z.customProfession()) .. ", custom appearance " .. tostring(Z.customAppearance()))
    -- (Dec 1 2026, the TIYL pages in ZeD's Light colours: they swap ZeD.T for their own draw and put it back; outside
    -- them, here on ZeD's Sandbox, the player's theme must hold)
    local b = ZeD.T and ZeD.T.base
    local lum = b and (0.3 * b.r + 0.59 * b.g + 0.11 * b.b) or -1
    local want = S.themeKey or "dark"
    local okT = (want == "light") or (want == "dark" and lum < 0.35) or (want == "hicon" and lum < 0.2)
    check(okT and tostring(ZeD.currentBase) == want, "after the board, ZeD's own windows keep the player's theme (" .. want .. ")",
        string.format("currentBase %s, base luminance %.2f", tostring(ZeD.currentBase), lum))
end)
step(40, function() shot("sandbox_this_is_your_life") ; local w = win("sandbox"); if w then w:next() end end)

-- THE JOBS -------------------------------------------------------------------
step(150, function()
    local w = win("tiylJobs")
    check(up("tiylJobs"), "Sandbox's Next: the newspaper of jobs", tostring(MM.view))
    if w then inside(w:artLayout(), 0, w:footH(), "jobs: the newspaper") end
    say("jobs stops: " .. table.concat(specIds(w), " "))
    shot("jobs")
end)
step(10, function() MM.forceGamepad = true; local w = win("tiylJobs"); if w then w.focusId = nil end; dir("right") end)
step(20, function() local w = win("tiylJobs"); S.f1 = w and w.focusId; dir("right"); dir("down") end)
step(30, function()
    local w = win("tiylJobs")
    S.f2 = w and w.focusId
    check(S.f1 ~= nil and S.f2 ~= nil and S.f1 ~= S.f2, "jobs pad: the D-pad walks the paper's cells", tostring(S.f1) .. " > " .. tostring(S.f2))
    shot("jobs_pad")
    -- a cell with a job, by the pad
    local s = nil
    for _, sp in ipairs((w and w._specs) or {}) do if tostring(sp.id):find("^cell:") and sp.fn and not s then s = sp end end
    if w and s then w.focusId = s.id end
    pad(Joypad.AButton)
end)
step(40, function()
    local w = win("tiylJobs")
    check(w and w.def ~= nil, "jobs pad: A on a cell opens its clipping", tostring(w and w.def and Z.jobName(w.def)))
    if w then inside(w:clipLayout(), 0, w:footH(), "jobs: the clipping") end
    shot("jobs_clipping")
    pad(Joypad.BButton)
end)
step(30, function()
    local w = win("tiylJobs")
    check(up("tiylJobs") and w and w.def == nil, "jobs pad: B from the clipping, the paper again", tostring(MM.view))
    -- the modded jobs' list (when another mod adds jobs)
    S.extra = w and #(w.extra or {}) or 0
    say("modded jobs: " .. tostring(S.extra))
    if w and S.extra > 0 then w.focusId = "more"; pad(Joypad.AButton) end
end)
step(40, function()
    local w = win("tiylJobs")
    if S.extra > 0 then
        check(w and w.compat == true, "jobs: the modded jobs' list opens", tostring(w and w.compat))
        shot("jobs_modded")
        pad(Joypad.BButton)
    end
end)
-- Unemployed (no points to make up), accepted with the pad
step(30, function()
    local w = win("tiylJobs")
    if not w then return end
    local def = nil
    pcall(function() for _, e in ipairs(prof().listboxProf.items) do if e.item:getType():getName() == "unemployed" then def = e.item end end end)
    local cell = nil
    for _, sp in ipairs(w._specs) do if tostring(sp.id):find("^cell:") then
        -- (the cell's own index: open(def, i))
        local i = tonumber(tostring(sp.id):sub(6))
        if i and not cell then cell = i end
    end end
    if def then w:open(def, nil) end
    say("job opened: " .. tostring(def and Z.jobName(def)))
end)
step(30, function() shot("jobs_unemployed"); pad(Joypad.AButton) end)

-- THE TRAIT FORM -------------------------------------------------------------
step(90, function()
    local w = win("tiylTraits")
    check(up("tiylTraits"), "jobs pad: A on Accept: the trait form", tostring(MM.view) .. ", job " .. tostring(TIYL.ProfessionChosen))
    if w then inside(w:artLayout(), 0, w:footH(), "traits: the form") end
    shot("traits")
    S.tr0 = traitIds()
    if w then w.focusId = nil end
    dir("down")
end)
step(20, function() local w = win("tiylTraits"); S.f1 = w and w.focusId; dir("down"); dir("right") end)
step(30, function()
    local w = win("tiylTraits")
    S.f2 = w and w.focusId
    check(S.f1 ~= nil and S.f2 ~= nil and S.f1 ~= S.f2, "traits pad: the D-pad walks the lists", tostring(S.f1) .. " > " .. tostring(S.f2))
    shot("traits_pad")
    pad(Joypad.XButton)
end)
step(40, function()
    local t = traitIds()
    check(t ~= S.tr0, "traits pad: X Randomise", "before [" .. S.tr0 .. "] after [" .. t .. "]")
    check(up("tiylTraits") and (TIYL.ProfessionChosen == "unemployed"), "Randomise keeps the job and the form", tostring(TIYL.ProfessionChosen))
    shot("traits_random")
    -- one QA build filed, so Y has something to show (removed below)
    local w = win("tiylTraits")
    if w then pcall(function() w:askName() end) end
end)
step(20, function()
    local w = win("tiylTraits")
    if w and w.confirm == "save" then w.field:setText("ZeD QA build"); pcall(function() w:saveBuild() end) end
end)
step(30, function()
    local w = win("tiylTraits")
    say("filed build in use: " .. tostring(w and w.build))
    pad(Joypad.YButton)
end)
step(30, function()
    check(MM.ctx.open ~= nil, "traits pad: Y opens Filed assessments", tostring(MM.ctx.open))
    shot("traits_filed")
    pad(Joypad.BButton)
end)
step(20, function()
    check(MM.ctx.open == nil and up("tiylTraits"), "traits pad: B closes the list, the form stays", tostring(MM.view))
    local w = win("tiylTraits")
    if w and w.build then w:setConfirm("delete") end
end)
step(20, function() local w = win("tiylTraits"); if w and w.confirm == "delete" then shot("traits_remove_ask"); pcall(function() w:removeBuild() end) end end)
step(20, function()
    local w = win("tiylTraits")
    say("filed build after Remove: " .. tostring(w and w.build))
    pad(Joypad.BButton)
end)
step(60, function()
    check(up("tiylJobs"), "traits Back (B): the jobs", tostring(MM.view))
    shot("back_traits_to_jobs")
    MM.forceGamepad = nil
    local w = win("tiylJobs")
    local def = nil
    pcall(function() for _, e in ipairs(prof().listboxProf.items) do if e.item:getType():getName() == "unemployed" then def = e.item end end end)
    if w and def then w:open(def, nil) end
end)
step(20, function() local w = win("tiylJobs"); if w then w:accept() end end)
step(60, function()
    check(up("tiylTraits"), "the job again: the trait form", tostring(MM.view))
    local w = win("tiylTraits")
    if w then pcall(function() w:clear() end) end
end)
step(20, function()
    local pts = prof() and prof():PointToSpend()
    say("points to spend: " .. tostring(pts))
    local w = win("tiylTraits")
    if w then w:continue() end
end)

-- THE ID RECORD --------------------------------------------------------------
step(150, function()
    local w = win("tiylLooks")
    check(up("tiylLooks"), "the form's Approve and continue: the ID record", tostring(MM.view))
    if w then
        inside(w:artLayout(), 0, w:footH(), "looks: the ID record")
        check(w._model ~= nil and w._model:isVisible(), "looks: the 3D figure is up", tostring(w._model))
    end
    shot("looks")
    MM.forceGamepad = true
end)
step(10, function()
    local w = win("tiylLooks")
    S.d0 = w and w._model and tostring(w._model:getDirection())
    pad(Joypad.RBumper)
end)
step(30, function()
    local w = win("tiylLooks")
    S.d1 = w and w._model and tostring(w._model:getDirection())
    check(S.d1 ~= nil and S.d1 ~= S.d0, "looks pad: RB turns the figure", tostring(S.d0) .. " > " .. tostring(S.d1))
    shot("looks_rb")
    pad(Joypad.LBumper)
end)
step(30, function()
    local w = win("tiylLooks")
    local d = w and w._model and tostring(w._model:getDirection())
    check(d == S.d0, "looks pad: LB turns it back", tostring(S.d1) .. " > " .. tostring(d))
    if w then w.focusId = nil end
    dir("down")
end)
step(20, function() local w = win("tiylLooks"); S.f1 = w and w.focusId; dir("down"); dir("down") end)
step(30, function()
    local w = win("tiylLooks")
    S.f2 = w and w.focusId
    check(S.f1 ~= nil and S.f2 ~= nil and S.f1 ~= S.f2, "looks pad: the D-pad walks the record's rows", tostring(S.f1) .. " > " .. tostring(S.f2))
    shot("looks_pad")
    pad(Joypad.BButton)
end)
-- Back from the looks: ZeD's trait form, never the mod's own over the desk (QA's bug 1)
step(60, function()
    check(up("tiylTraits"), "looks Back (B): ZeD's trait form", tostring(MM.view))
    shot("back_looks_to_traits")
    pad(Joypad.BButton)
end)
step(60, function()
    check(up("tiylJobs"), "traits Back: the jobs", tostring(MM.view))
    shot("back_traits_to_jobs_2")
    pad(Joypad.BButton)
end)
step(120, function()
    check(up("sandbox"), "jobs Back (came from Sandbox): ZeD's Sandbox", tostring(MM.view))
    shot("back_jobs_to_sandbox")
    MM.forceGamepad = nil
    local w = win("sandbox")
    if w then w:back() end
end)
step(120, function()
    say("Sandbox's Back: view " .. tostring(MM.view) .. ", hometown " .. tostring(TIYL.PendingOriginId))
    check(up("tiyl") or up("spawn"), "Sandbox's Back: the board or the town list", tostring(MM.view))
    shot("back_sandbox")
end)

-- THE SPAWN SELECTOR'S NOTE --------------------------------------------------
step(20, function() if not up("tiyl") and up("spawn") then toBoard() end end)
step(60, function()
    local w = win("tiyl")
    local s = hasSpec(w, "note")
    say("the note is a stop: " .. tostring(s ~= nil))
    if s and s.fn then s.fn() end
end)
step(150, function()
    say("after the note: view " .. tostring(MM.view) .. ", selector " .. tostring(TIYL.PendingSpawnSelector))
    if hasSpec(win("tiyl"), "note") or MM.view ~= "tiyl" then
        check(up("sandbox") or up("traits") or up("tiylJobs"), "the Spawn Selector's note: on to the character", tostring(MM.view))
    end
    shot("after_note")
    local w = MM.activeWindow and MM.activeWindow()
    if up("sandbox") then win("sandbox"):back() end
end)
step(120, function()
    if not up("tiyl") then
        if up("spawn") then toBoard() elseif up("sandbox") then win("sandbox"):back() end
    end
end)

-- A POSTER STORY: the mod's own screens run and press Play (held here) ---------
step(90, function()
    if up("spawn") then toBoard() end
end)
step(60, function()
    local w = win("tiyl")
    check(up("tiyl"), "the board again for a story", tostring(MM.view))
    if w then w:openPosters() end
end)
step(30, function()
    local w = win("tiyl")
    local list = w and w:posterList() or {}
    local e = list[w and w.pi or 1]
    S.story = e and e.story and e.story.id
    say("story on the poster: " .. tostring(S.story))
    S.plays = 0
    S.playWas = CharacterCreationMain.onOptionMouseDown
    CharacterCreationMain.onOptionMouseDown = function(self, button, x, y)
        if button == self.playButton then S.plays = S.plays + 1; say("held: the looks screen's Play (the game would start)"); return end
        return S.playWas(self, button, x, y)
    end
    MM.forceGamepad = true
    if w then w.focusId = "poster" end
    pad(Joypad.AButton)
    MM.forceGamepad = nil
end)
step(90, function() say("after the story: view " .. tostring(MM.view)); shot("story_after_pick") end)
step(120, function()
    if up("sandbox") then shot("story_sandbox"); local w = win("sandbox"); if w then w:next() end end
end)
step(180, function()
    check((S.plays or 0) >= 1, "a poster story (pad A on the poster) runs the mod's own screens and presses Play (held here)",
        "Play pressed " .. tostring(S.plays) .. ", view " .. tostring(MM.view) .. ", job " .. tostring(TIYL.ProfessionChosen))
    shot("story_after_play")
    if S.playWas then CharacterCreationMain.onOptionMouseDown = S.playWas end
    pcall(TIYL.Flow.abandon)
    pcall(Z.closeModScreens)
    setTheme(S.themeWas or 1)
    MM.forceGamepad = nil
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
