-- ZeDUI/tools/qa/speed_compat_sim.lua  (Dec 22 2026, QA's hunt for falls in frames a second): what ZeD's support files
-- for other mods keep from one frame to the next, with no game running. For each: the answer is the one the file gave
-- before, nothing is worked out again while nothing it is made of moved, and each thing it is made of drops it.
--   Each file's own sim already builds the stand-ins it needs, so they are used here: with(name, extra) runs that sim's
--   text with these lines added before its last ones (they see its locals), its own output put away. Traits As Skills,
--   Container Capacity Indicator and TV and Radio ReInvented have small stand-ins below.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_compat_sim.lua [the top of an older copy]
-- With an older copy named (one from before Dec 22 2026) each part runs on its files too, and the answers must agree.
-- It prints FAIL lines and a last line "speed_compat_sim: N checks, M failed", and exits 1 if any failed.

local HERE = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_compat_sim%.lua$", "")
if HERE == "" then HERE = "./" end
local OLD = arg and arg[1] or nil
if OLD and not OLD:find("[/\\]$") then OLD = OLD .. "/" end
local MS = "42/media/lua/client/ZeD/ModSupport/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(s) print("-- " .. s) end
local function noop() end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

local realOpen, realLoadstring, realTostring, realPrint = io.open, loadstring, tostring, print
local function slurp(path)
    local f = realOpen(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r\n", "\n"))
end

-- A set of globals of its own, its file calls looking under root: the sims' own globals stay out of each other's way.
local function world(root)
    local env = setmetatable({}, { __index = _G })
    for k, v in pairs(_G) do env[k] = v end     -- (note_diary_words_sim gives its _G another metatable)
    env._G = env
    local function at(p)
        if p:find("^42/") or p:find("^ZeDUI/") then return root .. p end
        return p
    end
    env.loadstring = function(s, n) local f, e = realLoadstring(s, n); if f then setfenv(f, env) end; return f, e end
    env.loadfile = function(p)
        local s = slurp(at(p))
        if not s then return nil, "no file " .. p end
        return env.loadstring(s, "@" .. p)
    end
    env.dofile = function(p) return assert(env.loadfile(p))() end
    env.io = setmetatable({ open = function(p, m) return realOpen(at(p), m) end, write = noop }, { __index = io })
    env.os = setmetatable({ exit = function() end }, { __index = os })
    env.print = noop
    return env
end

-- The sim's text with extra put before its closing lines. The sim's text is this copy's; the files it loads are root's.
local function with(name, extra, root, out, old)
    local src = assert(slurp(HERE .. "ZeDUI/tools/qa/" .. name .. ".lua"), name)
    local lines, at = {}, nil
    for l in (src .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
    for i = #lines, 1, -1 do
        if lines[i]:find("^print%(") or lines[i]:find("^say%(") then at = i; break end
    end
    assert(at, "the end of " .. name)
    local env = world(root)
    env.arg = { [0] = root .. "ZeDUI/tools/qa/" .. name .. ".lua" }
    env.OUT = out
    env.CHK = function(n, ok, d) if not old then check(n, ok, d) end end
    local head = table.concat(lines, "\n", 1, at - 1)
    local fn, e = realLoadstring(head .. "\ndo\n" .. extra .. "\nend\n", "=" .. name .. " with speed_compat_sim's lines")
    assert(fn, e)
    setfenv(fn, env)
    local ok, err = pcall(fn)
    check(name .. (old and " (the older copy)" or "") .. ": runs", ok, err)
end

-- both copies' answers (OUT) must agree
local function both(title, run, file)
    section(title)
    -- (file: support that only one of the two lines has)
    if file and not slurp(HERE .. "42/media/lua/client/ZeD/ModSupport/" .. file) then realPrint("(left out, no " .. file .. " here)"); return end
    local new = {}
    run(HERE, new, false)
    if OLD then
        local was = {}
        run(OLD, was, true)
        for k, v in pairs(was) do
            check(title .. ": the same answer as before, " .. k, realTostring(new[k]) == realTostring(v), realTostring(new[k]) .. " / " .. realTostring(v))
        end
    end
end
local function sim(title, name, extra)
    -- (support that only one of the two lines has: its sim is not here either)
    if not slurp(HERE .. "ZeDUI/tools/qa/" .. name .. ".lua") then realPrint("(left out, no " .. name .. " here: " .. title .. ")"); return end
    both(title, function(root, out, old) with(name, extra, root, out, old) end)
end

-- ---------------------------------------------------------------------------
sim("Clear Skill Sheet's tags", "compat_r6_sim", [[
    local now, asks = 5000, 0
    getTimestampMs = function() return now end
    local boosts, books = { Axe = 1 }, { Axe = 3 }
    local function who()
        local c = char(boosts, {}, books)
        local xp = c.getXp
        c.getXp = function() asks = asks + 1; return xp() end
        return c
    end
    local tag = ZeD.SkillsTab.extras[1].tag
    local a, b = who(), who()
    local t1 = tag(a, P.Axe, { boost = 1 })
    OUT.text = t1 and t1.text
    local n = asks
    for _ = 1, 100 do tag(a, P.Axe, { boost = 1 }) end
    CHK("tags: a hundred frames ask the game nothing", n > 0 and asks == n, asks - n)
    tag(b, P.Axe, { boost = 1 })
    local n2 = asks
    for _ = 1, 50 do tag(a, P.Axe, { boost = 1 }); tag(b, P.Axe, { boost = 1 }) end
    CHK("tags: a second character has its own", n2 > n and asks == n2, asks - n2)
    boosts.Axe = 3
    local t2 = tag(a, P.Axe, { boost = 3 })
    OUT.boosted = t2 and t2.text
    CHK("tags: another boost shows at once", asks > n2 and t2.text ~= t1.text)
    books.Axe = 8
    now = now + 500
    local t3 = tag(a, P.Axe, { boost = 3 })
    OUT.book = t3 and t3.text
    CHK("tags: a book read shows within half a second", t3.text ~= t2.text)
    local t4 = tag(a, P.Cooking, { boost = 0 })
    OUT.none = t4 == nil
    CHK("tags: another skill has its own answer", t4 == nil)
]])

sim("Better Folders' headings", "compat_r6_sim", [[
    -- (a stand-in for the mod's own state: its file is not on every machine)
    local searched, folders = 0, { f1 = { id = "f1", name = "Tools" } }
    VIFState = { getController = function() searched = searched + 1; return { state = { folders = folders, order = { "f1" } } } end,
                 mutate = function(_, f) f(); return true end }
    local INV = {}
    local pl = { getPlayerNum = function() return 0 end, getInventory = function() return INV end }
    getSpecificPlayer = function() return pl end
    ZeD.ModSupport.VIF_DualRender_B42 = nil
    dofile(ROOT .. "42/media/lua/client/ZeD/ModSupport/VIF_DualRender_B42.lua")
    local BF = ZeD.ModSupport.VIF_DualRender_B42
    local G = BF.G
    OUT.name, OUT.none, OUT.other = G.label("vif:0:f1"), tostring(G.label("vif:0:zz")), tostring(G.label("Food"))
    local n = searched
    for _ = 1, 100 do G.label("vif:0:f1"); G.label("vif:0:zz") end
    CHK("folders: a hundred frames search for nobody", n > 0 and searched == n, searched - n)
    VIFState.mutate(nil, function() folders.f1.name = "Kit" end)
    OUT.renamed = G.label("vif:0:f1")
    CHK("folders: a new name shows at once", OUT.renamed == "Kit", OUT.renamed)
    VIFState.mutate(nil, function() folders.zz = { id = "zz", name = "New" } end)
    OUT.made = G.label("vif:0:zz")
    CHK("folders: a folder just made has its name", OUT.made == "New", OUT.made)
    G.label("vif:0:f1")
    INV = {}
    folders = { f1 = { id = "f1", name = "Other life" } }
    BF.pane(pl)
    OUT.life = G.label("vif:0:f1")
    CHK("folders: another character's are its own", OUT.life == "Other life", OUT.life)
]])

sim("Armor Makes Sense's rows", "ams_burden_sim", [[
    MODS = { "ZeD_UI", "\\ArmorMakesSense" }
    newMod()
    WIN._amsBurden = nil
    local B = load()
    B.openFor[0] = true
    local made, orig = 0, B.rows
    B.rows = function(...) made = made + 1; return orig(...) end
    OUT.height = frame()
    frame()     -- (the first look sets no clock of its own here: the second one does)
    local n = made
    for _ = 1, 20 do sec().draw(PANEL, WIN, 0, 100, 400, VIEW) end
    CHK("armor: twenty draws make the rows no more", n >= 1 and made == n, made .. " / " .. n)
    B.rows = function() error("not as expected") end
    WIN._amsBurden.force = true
    local ok, h = pcall(frame)
    CHK("armor: rows that cannot be made leave the fold's head and nothing thrown", ok and h ~= nil and h > 0, h)
]])

sim("Lifestyle's playlist window", "lifestyle_playlist_sim", [[
    local s = PL.newState({ { name = "Road", songs = { "Disco_A" } }, { name = "Two", songs = {} } })
    local sorts, orig = 0, PL.songs
    PL.songs = function(...) sorts = sorts + 1; return orig(...) end
    local function words() return table.concat(PL.left(s), ",") end
    OUT.first = words()
    local n = sorts
    for _ = 1, 100 do PL.left(s) end
    CHK("playlist: a hundred frames sort nothing", n == 1 and sorts == n, sorts)
    PL.add(s, "Disco_B"); OUT.added = words()
    CHK("playlist: a song added leaves the list", OUT.added ~= OUT.first)
    PL.remove(s, "Disco_A"); OUT.removed = words()
    CHK("playlist: a song taken out is back in the list", OUT.removed ~= OUT.added)
    s.find = "disco_c"; OUT.find = words()
    CHK("playlist: Find's words", OUT.find ~= OUT.removed)
    s.find = ""
    s.idx = 2; OUT.other = words()
    CHK("playlist: another playlist", OUT.other ~= OUT.find)
    PL.add(s, "Disco_A"); s.idx = 1
    OUT.same1 = words(); s.idx = 2; OUT.same2 = words()
    CHK("playlist: another playlist with as many songs", OUT.same1 ~= OUT.same2)
    PL.clear(s); OUT.clear = words()
    CHK("playlist: Clear puts them all back", OUT.clear ~= OUT.same2)
    s.idx = 1; words(); PL.reset(s); OUT.reset = words()
    CHK("playlist: Reset, the same number of songs", OUT.reset ~= OUT.same1 and OUT.reset == OUT.first, OUT.reset)
    PL.setStyle(s, "Metal"); OUT.style = words()
    CHK("playlist: another style", OUT.style ~= OUT.other)
    s.style = "tm"; OUT.tm0 = words()
    GlobalMusic = { CassetteAbbaSOS = "x" }; OUT.tm1 = words()
    CHK("playlist: True Music's songs loaded late", OUT.tm1 ~= OUT.tm0)
    GlobalMusic = nil
    PL.songs = orig
]])

sim("Lifestyle's folder pictures", "lifestyle_menu_sim", [[
    LM.stop()
    local seen, n, repeats, last = {}, 0, 0, nil
    for _ = 1, 400 do
        LM.start("music")
        local p = LM.P.tex.path
        if not seen[p] then seen[p] = true; n = n + 1 end
        if p == last then repeats = repeats + 1 end
        last = p
        LM.stop()
    end
    CHK("the folder: four hundred pictures shown are no more than 24 files", n <= 24 and n > 3, n)
    CHK("the folder: never the same one twice in a row", repeats == 0, repeats)
]])

sim("Skill Recovery Journal's numbers", "srj_transcribe_sim", [[
    local now = 90000
    getTimestampMs = function() return now end
    local a, b = char({ journal = true, pen = true }), char({ journal = true, pen = true })
    local walks, orig = 0, S.journal
    S.journal = function(...) walks = walks + 1; return orig(...) end
    OUT.found = S.journalShown(a) ~= nil
    for _ = 1, 100 do S.journalShown(a) end
    CHK("journal: a hundred frames walk the bags once", walks == 1, walks)
    S.journalShown(b)
    for _ = 1, 100 do S.journalShown(a); S.journalShown(b) end
    CHK("journal: two players' tabs do not throw each other's away", walks == 2, walks)
    CHK("journal: each has its own", S.journalShown(a) ~= S.journalShown(b))
    now = now + 250
    S.journalShown(a)
    CHK("journal: looked for again after a quarter second", walks == 3, walks)
    -- (the tab's head: what is not written, and whether the key may be pressed)
    local sums, whys, why = 0, 0, S.transcribeWhy
    PerkFactory.PerkList = { size = function() sums = sums + 1; return 0 end }
    S.transcribeWhy = function(...) whys = whys + 1; return why(...) end
    local wa, wb = fresh(), fresh()
    drawHeadFor(X, wa, a); drawHeadFor(X, wb, b)
    local s0, w0 = sums, whys
    for _ = 1, 50 do drawHeadFor(X, wa, a); drawHeadFor(X, wb, b) end
    CHK("journal: two players' heads count nothing again", s0 == 2 and sums == 2 and w0 == 2 and whys == 2, sums .. " " .. whys)
    now = now + 500
    drawHeadFor(X, wa, a)
    CHK("journal: counted again after half a second", sums == 3 and whys == 3, sums .. " " .. whys)
    S.transcribeWhy = why
    S.journal = orig
]])

sim("Mask Filter Indicator's box", "belt_mods_sim", [[
    boot(NEW, { "MaskFilterIndicator" })
    frame()
    local M = ZeD.ModSupport.MaskFilterIndicator
    local asks = 0
    local function who(delta, pn)
        local g = item({ name = "GasMask", display = "Gas Mask", maskCfg = { isTank = false }, fitted = true, delta = delta })
        return setmetatable({}, { __index = function(_, k)
            asks = asks + 1
            env.player.worn = { g }
            if k == "getPlayerNum" then return function() return pn end end
            return env.player[k]
        end })
    end
    env.clock = env.clock + 5000
    -- (the box is the first player's alone, as the mod's strip: QA's hunt c47-B1)
    local a, b = who(0.64, 0), who(0.2, 1)
    local sa, sb = M.state(a, 0), M.state(b, 1)
    OUT.read = tostring(sa ~= nil)
    CHK("mask: a mask was read for the first player alone", sa ~= nil and sb == nil)
    local n = asks
    for _ = 1, 50 do M.state(a, 0); M.state(b, 1) end
    CHK("mask: two belts ask for nothing more", n > 0 and asks == n, asks - n)
    CHK("mask: the first player keeps theirs", M.state(a, 0) == sa)
    env.clock = env.clock + 1000
    M.state(a, 0)
    CHK("mask: read again in its time", asks > n, asks)
]])

sim("Project Writing's strokes", "project_writing_sim", [[
    print = function() end
    fresh({ "ZeD_UI", "ProjectWriting" }, theMod)
    local world, page = { mapAPI = api }, { mapAPI = api, _paperItem = {} }
    for _ = 1, 100 do EXT.drawMap(world, win); EXT.drawMap(page, win) end
    OUT.reads = READS
    CHK("ink: a hundred frames of two maps read each store once", READS == 2, READS)
    page._paperItem = {}
    EXT.drawMap(page, win)
    CHK("ink: another paper on the same panel is read", READS == 3, READS)
    CHK("ink: the record goes with its panel", world._zedPW ~= nil and page._zedPW ~= world._zedPW)
]])

sim("Loot Tracker's part that throws", "loottracker_sim", [[
    local runs = 0
    ISWorldMap.zedTest = function() runs = runs + 1; error("broken") end
    for _ = 1, 100 do S.through(mp, "zedTest") end
    CHK("loot tracker: left alone after three errors", runs == 3, runs)
    CHK("loot tracker: the pass flag is down", rawget(mp, "_zedLootPass") == nil)
]])

sim("The Coroner's windows", "coroner_sim", [[
    local ui = { a = function() end }
    local need = C.need or function() end
    local err = select(2, pcall(need, ui, { "a", "gone" }, {}))
    CHK("coroner: a missing method is named", tostring(err):find("gone", 1, true) ~= nil, err)
    err = select(2, pcall(need, ui, { "a" }, { ["TCA.Exam"] = false }))
    CHK("coroner: a missing table is named", tostring(err):find("TCA.Exam", 1, true) ~= nil, err)
    CHK("coroner: all there, nothing thrown", (pcall(need, ui, { "a" }, { T = {} })))
    -- (the two windows themselves: a method gone from the mod's class, and one of its tables)
    local function windows() return newExam()._zed, newAutopsy()._zed end
    local e1, a1 = windows()
    CHK("coroner: both windows are ZeD's with all of it there", e1 == true and a1 == true)
    local arc, tool, organs = TCA_ExamUI.drawArc, TCA_AutopsyUI.drawTool, TCA.Organs
    TCA_ExamUI.drawArc, TCA_AutopsyUI.drawTool = nil, nil
    local e2, a2 = windows()
    CHK("coroner: a method gone, the mod's own windows", e2 == false and a2 == false)
    TCA_ExamUI.drawArc, TCA_AutopsyUI.drawTool = arc, tool
    TCA.Organs = nil
    local e3, a3 = windows()
    CHK("coroner: a table gone, the window that needs it is the mod's own", e3 == true and a3 == false)
    TCA.Organs = organs
]])

sim("The Coroner's lines on item cards", "coroner_sim", [[
    local asks, orig = 0, TCA.ItemTooltip.getItemLines
    TCA.ItemTooltip.getItemLines = function(...) asks = asks + 1; return orig(...) end
    local function words(it)
        rows = {}
        local h = draw(card, it, 10, 60, 300, false)
        local o = { h }
        for i = 2, #rows do o[#o + 1] = rows[i][1] .. "=" .. rows[i][2] end
        return table.concat(o, ",")
    end
    now = now + 5000
    local one = { lines = { { text = "Age: old", color = TEXT } } }
    local two = { lines = { { text = "Age: new", color = TEXT }, { text = "Weight: 2", color = TEXT } } }
    OUT.one = words(one)
    for _ = 1, 100 do words(one) end
    CHK("card: a hundred frames ask the mod once", asks == 1, asks)
    OUT.two = words(two)
    CHK("card: another item's lines at once", OUT.two ~= OUT.one and asks == 2, OUT.two)
    OUT.none = words({})
    CHK("card: an item the mod has nothing for shows nothing at once", OUT.none == "0", OUT.none)
    words(one)
    one.lines = two.lines
    now = now + 500
    OUT.later = words(one)
    CHK("card: a change shows within half a second", OUT.later == OUT.two, OUT.later)
    now = now - 100000
    local n = asks
    words(one)
    CHK("card: a clock set back is no reason to keep it", asks == n + 1)
]])

sim("SPN's Character Customisation's Looks rows", "spncc_fold_sim", [[
    local rows = { "kept" }
    local ok = pcall(S.looksRows, {}, rows, noop)
    CHK("looks: no panel of the mod's, no rows and no throw", ok and rows[1] == "kept" and #rows == 1)
    -- (a panel an update of the mod changed: two rows are made, then the face list has no getSelectedOption)
    SandboxVars.SPNCharCustom.MuscleVisuals, SandboxVars.SPNCharCustom.BodyHairGrowthEnabled = 3, 3
    local btn = { isSelected = function() return true end, setSelected = noop }
    local v = { characterCustomisationPanel = { muscleButton = btn, hairButton = btn, faceMenu = { options = dict("Face", 3) }, bodyDetailMenu = { options = {}, selectedOptions = {} } } }
    local ok2 = pcall(S.looksRows, v, rows, noop)
    CHK("looks: a panel that is not as expected, its rows left out and no throw", ok2 and rows[1] == "kept" and #rows == 1, tostring(ok2) .. " " .. #rows)
    v.characterCustomisationPanel.faceMenu.getSelectedOption = function(m) return m.options.Face2 end
    rows = {}
    local ok3 = pcall(S.looksRows, v, rows, noop)
    OUT.looks = #rows
    CHK("looks: as expected, its rows are there", ok3 and #rows == 3, #rows)
]])

sim("SPN's Character Customisation's tab", "spncc_fold_sim", [[
    local now, step = 1000, 8
    getTimestampMs = function() return now end
    debugOn = false
    local D = MODS["CharacterCustomisation/SPNCC_Data"]
    local lists, faces, dets = 0, D.GetFacesForCharacter, D.GetBodyDetailsForCharacter
    D.GetFacesForCharacter = function(...) lists = lists + 1; return faces(...) end
    D.GetBodyDetailsForCharacter = function(...) lists = lists + 1; return dets(...) end
    faceDict, detDict = dict("Face", 3), dict("Det", 4)
    detDict.Det1.bodylocation, detDict.Det2.bodylocation = "Same", "Same"
    faceDict.Face3.locked = true
    SPNCC = { ItemTag = { AppearanceChanger = "changer", AppearanceUnlocker = "unlocker" } }
    ItemTag.RAZOR = "razor"
    SandboxVars.SPNCharCustom.AllowCustomisationChange = 4
    local walks, most, carried, female, skin = 0, 0, {}, false, 1
    local w = newWin()
    local p = w._playerObj
    p.getInventory = function() return { containsEvalRecurse = function(_, fn)
        walks = walks + 1
        for tag in pairs(carried) do
            if fn({ hasTag = function(_, t) return t == tag end, isBroken = function() return false end }) then return true end
        end
        return false
    end } end
    p.isFemale = function() return female end
    p.getHumanVisual = function() return { getSkinTextureIndex = function() return skin end } end
    local st
    local function frames(n)
        for _ = 1, n do
            now = now + step
            local before = walks
            st = draw(w)
            most = math.max(most, walks - before)
        end
        return st
    end
    local function names(list) local o = {}; for i, v in ipairs(list) do o[i] = v.name end; return table.concat(o, ",") end
    frames(1)
    OUT.faces, OUT.dets, OUT.can = names(st.faces), names(st.dets), tostring(st.canFace)
    CHK("spncc: opening reads all at once", lists == 2 and walks == 3, lists .. " " .. walks)
    most = 0
    frames(90)
    CHK("spncc: the lists are not made again while nothing moves", lists == 2, lists)
    CHK("spncc: the walks of what is carried fall on frames of their own", most == 1 and walks == 12, most .. " " .. walks)
    carried.unlocker = true
    frames(61)
    OUT.unlocked = names(st.faces)
    CHK("spncc: an unlocker picked up shows the locked ones", OUT.unlocked ~= OUT.faces and lists == 4, OUT.unlocked)
    carried.changer = true
    frames(61)
    OUT.changer = tostring(st.canFace) .. tostring(st.canDet)
    CHK("spncc: an appearance changer lets the picks open", OUT.changer == "truetrue", OUT.changer)
    carried.razor = true
    frames(31)
    CHK("spncc: a razor is seen", st.razor == true)
    faceDict = dict("Other", 2)
    skin = 2
    frames(31)
    OUT.skin = names(st.faces)
    CHK("spncc: another skin makes the lists again", OUT.skin == "Other01,Other02", OUT.skin)
    faceDict = dict("Third", 2)
    female = true
    frames(31)
    OUT.sex = names(st.faces)
    CHK("spncc: the other sex makes them again", OUT.sex == "Third01,Third02", OUT.sex)
    faceDict = dict("Pack", 1)
    now = now + 2000
    frames(1)
    -- (no answer to hold against the older copy's: it could take thirty frames more)
    CHK("spncc: the tab opened again reads all at once", names(st.faces) == "Pack01", names(st.faces))
    -- the picks' words: each change is a change to save, and back again is none
    S.closed.det, S.view = false, "grid"
    local function press(id) frames(1); local _, at = stops(w); at[id].onActivate(w, at[id]); frames(1); return S.scrollKey(w) end
    local function saves() local _, at = stops(w); return tostring(at["spn:cancel"] ~= nil) end
    frames(1)
    local k0 = saves()
    press("spn:det:Det01"); local k1 = saves()
    local worn1 = st.det.Det01 and not st.det.Det02
    press("spn:det:Det02"); local k2 = saves()
    CHK("spncc: a pick on the same place takes the other's", worn1 and st.det.Det02 == true and st.det.Det01 == nil)
    press("spn:det:Det02"); local k3 = saves()
    OUT.picks = k0 .. k1 .. k2 .. k3
    CHK("spncc: Cancel comes with a pick and goes with it", OUT.picks == "falsetruetruefalse", OUT.picks)
]])

sim("This Is Your Life's journal", "note_diary_words_sim", [[
    local clock = 900000
    getTimestampMs = function() return clock end
    b = fresh(3)
    b:prerender()
    local asks, names = {}, { "lifeOf", "milestonesOf", "healthEventsOf", "diaryOf" }
    local origs = {}
    for _, k in ipairs(names) do
        asks[k], origs[k] = 0, J[k]
        J[k] = function(...) asks[k] = asks[k] + 1; return origs[k](...) end
    end
    for i, k in ipairs(names) do
        b:setPage(i)
        for _ = 1, 100 do b:prerender() end
        CHK("journal page " .. i .. ": a hundred frames read it once", asks[k] == 1, asks[k])
        clock = clock + 500
        b:prerender()
        CHK("journal page " .. i .. ": read again after half a second", asks[k] == 2, asks[k])
    end
    local function titles() local o = {}; for i, r in ipairs(b._diaryRows) do o[i] = r.title .. "#" .. r.index end; return table.concat(o, ",") end
    OUT.rows = titles()
    -- (the clock stands still from here: only what is done can drop the page)
    row(b, 1)
    b.titleBox:setText("Mine")
    button(b, "save")
    OUT.saved = titles()
    CHK("journal: a title saved shows at once", OUT.saved:find("Mine#3", 1, true) == 1, OUT.saved)
    list()[2].title = "Behind its back"
    b:setPage(1); b:prerender(); b:setPage(4); b:prerender()
    OUT.turned = titles()
    CHK("journal: a page turned to is read anew", OUT.turned:find("Behind its back", 1, true) ~= nil, OUT.turned)
    table.insert(list(), { id = "e9", number = 9, date = "July 9, 1993", time = "09:00", location = "x", text = "Nine" })
    b:prerender()
    OUT.more = titles()
    CHK("journal: one entry more shows at once", OUT.more ~= OUT.turned, OUT.more)
    J.closeBook(0)
    list()[1].title = "While shut"
    b = open()
    OUT.reopened = titles()
    CHK("journal: the book opened again reads anew", OUT.reopened:find("While shut", 1, true) ~= nil, OUT.reopened)
    J.closeBook(0)
    b = J.openBook(0, { name = "Bob", entries = { { id = "a1", number = 1, date = "May 1, 1993", time = "09:00", location = "x", text = "old" } } })
    b.page = 4
    b:prerender()
    OUT.archive = titles()
    CHK("journal: a preserved one shows its own entries", OUT.archive ~= OUT.reopened and #b._diaryRows == 1, OUT.archive)
    J.closeBook(0)
    for _, k in ipairs(names) do J[k] = origs[k] end
]])

sim("This Is Your Life's saved builds", "tiyl_screens_sim", [[
    local disk, reads = { Alpha = "chef;", Beta = "nurse;" }, 0
    BCRC = { readSaveFile = function() reads = reads + 1; local o = {}; for k, v in pairs(disk) do o[k] = v end; return o end,
        writeSaveFile = function(t) disk = t end }
    luautils = luautils or { split = function(s) return { (s:match("^[^;]*")) } end }
    local p = MainScreen.instance.charCreationProfession
    p.PointToSpend = p.PointToSpend or function() return 0 end
    p.listboxTraitSelected = { items = {} }
    p.profession = { getType = function() return { getName = function() return "chef" end } end, getLabel = function() return "Chef" end }
    local TF = ZeD_TIYLTraits:new()
    local shut
    Z.btn = function(id, _, _, _, off) if id == "builds" then shut = off end return {} end
    TF.drawFoot = noop or function() end
    TF.setConfirm = function() end
    local function band() TF:drawBand(p); return tostring(shut) end
    OUT.some = band()
    for _ = 1, 100 do band() end
    CHK("builds: a hundred frames read the disk once at most", reads <= 1, reads)
    TF.build = "Alpha"; TF:removeBuild(); TF.build = "Beta"; TF:removeBuild()
    OUT.none = band()
    CHK("builds: the last one removed, the button is gray at once", OUT.some == "false" and OUT.none == "true", OUT.none)
    TF._replace = "Gamma"
    TF:saveBuild(true)
    OUT.saved = band()
    CHK("builds: one saved, the button works at once", OUT.saved == "false" and disk.Gamma ~= nil, OUT.saved)
]])

sim("This Is Your Life's trait form", "tiyl_screens_sim", [[
    local held = 0
    local function tr(id, cost, foe)
        return { id = id, getCost = function() return cost end, isFree = function() return false end, getLabel = function() return id end,
            getDescription = function() return id .. "." end, getTexture = function() return nil end,
            getType = function() return { getName = function() return id end } end,
            isMutuallyExclusive = function(_, o) held = held + 1; return foe ~= nil and o.id == foe end }
    end
    local G = {}
    for i = 1, 40 do G[i] = tr("T" .. i, i <= 20 and 2 or -2, i == 3 and "T25" or nil) end
    local p = MainScreen.instance.charCreationProfession
    p.isTraitEnabled = function() return true end
    p.profession = {}
    p.listboxXpBoost = { items = {} }
    p.listboxTraitSelected = { items = { { item = G[21] }, { item = G[22] } } }
    MM.fontH = MM.fontH or function() return 16 end
    MM.ui.plain = MM.ui.plain or function(t) return t end
    local TF = ZeD_TIYLTraits:new()
    TF.width, TF.height = 1920, 1080
    TF.good, TF.bad = {}, {}
    for i = 1, 40 do local l = i <= 20 and TF.good or TF.bad; l[#l + 1] = G[i] end
    local got = {}
    TF.drawList = function(_, key, _, _, _, _, rows) got[key] = rows end
    local function draw() TF:drawBoxes({ x = 0, y = 0, w = 1000, h = 600, k = 1, s = 1 }, p) end
    local function words()
        draw()
        local o = {}
        for _, key in ipairs({ "good", "bad", "chosen" }) do
            for _, r in ipairs(got[key] or {}) do
                local ks = {}
                for k in pairs(r) do ks[#ks + 1] = k end
                table.sort(ks)
                for i, k in ipairs(ks) do
                    local v = r[k]
                    ks[i] = k .. "=" .. (type(v) == "table" and tostring(v.id) or type(v) == "function" and "fn" or tostring(v))
                end
                o[#o + 1] = key .. "{" .. table.concat(ks, ",") .. "}"
            end
        end
        return table.concat(o, "|")
    end
    OUT.first = words()
    local n = held
    local rows1 = got.good
    for _ = 1, 100 do draw() end
    CHK("traits: a hundred frames hold no trait against another", n > 0 and held == n and got.good == rows1, held - n)
    p.listboxTraitSelected.items[3] = { item = G[25] }
    OUT.taken = words()
    CHK("traits: one taken shows at once, with what it now rules out", OUT.taken ~= OUT.first and held > n)
    p.listboxTraitSelected.items[2] = { item = G[23] }
    OUT.swapped = words()
    CHK("traits: one swapped for another, the same number", OUT.swapped ~= OUT.taken)
    table.remove(p.listboxTraitSelected.items, 1)
    OUT.back = words()
    CHK("traits: one given back", OUT.back ~= OUT.swapped)
    p.listboxTraitSelected.items[#p.listboxTraitSelected.items] = nil
    OUT.last = words()
    CHK("traits: the last one given back", OUT.last ~= OUT.back)
    local h, fontH = got.good[1].h, MM.fontH
    MM.fontH = function() return 24 end
    OUT.large = words()
    CHK("traits: larger text, taller rows at once", got.good[1].h > h and got.chosen[1].h > 0, got.good[1].h)
    MM.fontH = fontH
    p.profession = {}
    local was = got.good
    draw()
    CHK("traits: another job makes the rows again", got.good ~= was)
    was = got.good
    TF.good = { G[1], G[2] }
    OUT.list = words()
    CHK("traits: another list of traits", got.good ~= was and #got.good == 2)
]])

sim("This Is Your Life's newspaper", "tiyl_screens_sim", [[
    local function job(id) return { id = id, getType = function() return { getName = function() return id end } end, getLabel = function() return "Job " .. id end } end
    local p = MainScreen.instance.charCreationProfession
    local ITEMS = {}
    for _, id in ipairs({ "chef", "nurse", "tailor", "zzmod", "chef" }) do ITEMS[#ITEMS + 1] = { item = job(id) } end
    p.listboxProf = { items = ITEMS }
    local J = ZeD_TIYLJobs:new()
    J:readExtra()
    OUT.extra = #J.extra
    CHK("jobs: the page keeps its cells", J.cellOf ~= nil)
    if J.cellOf then
        local opened
        J.open = function(_, def) opened = def end
        local c = J:cellOf(4, "chef")
        CHK("jobs: a cell is its job, the first of that id", c.def == ITEMS[1].item and c.opts.row == 10 and c.opts.col == 4 and c.opts.help ~= nil)
        c.fn()
        CHK("jobs: its press opens it", opened == ITEMS[1].item)
        CHK("jobs: the next frame gets the same cell", J:cellOf(4, "chef") == c)
        local none = J:cellOf(1, "burglar")
        CHK("jobs: a job the game has not has no press", none.def == nil and none.fn == nil and none.opts.help == nil)
        ITEMS[#ITEMS + 1] = { item = job("burglar") }
        CHK("jobs: one more job in the game's list is seen", J:cellOf(1, "burglar").def == ITEMS[6].item)
        p.listboxProf = { items = { { item = job("chef") } } }
        CHK("jobs: another list is read again", J:cellOf(4, "chef").def == p.listboxProf.items[1].item)
        p.listboxProf = { items = { { item = job("chef") } } }
        CHK("jobs: another list with as many jobs too", J:cellOf(4, "chef").def == p.listboxProf.items[1].item)
    end
    -- the help under the pointer
    local W2 = setmetatable({ kind = "tiylx", _specs = { { id = "cell:1", help = "one" }, { id = "good:2", help = "two" }, { id = 3, help = "three" } } },
        { __index = ZeD_TIYLScreen })
    local function help(h) MM.ctx.hot = h; local r = W2:hoverHelp(); MM.ctx.hot = nil; return tostring(r) end
    OUT.help = help("tiylx:good:2") .. help("tiylx:3") .. help("other:good:2") .. help("tiylx:none") .. help("tiylxx:3") .. help(nil)
    CHK("help: the pointed stop's, no other page's", OUT.help == "twothreenilnilnilnil", OUT.help)
]])

sim("Minimal Sidebar's options", "belt_mods_sim", [[
    stubMSBOptions()
    local asks, get = 0, PZAPI.ModOptions.getOptions
    PZAPI.ModOptions.getOptions = function(...) asks = asks + 1; return get(...) end
    local h = { playerNum = 0, _w = 100, _h = 50, getMouseX = function() return -900 end, getMouseY = function() return -900 end,
        getWidth = function() return 100 end, getHeight = function() return 50 end, player = function() return env.player end }
    env.clock = env.clock + 5000
    MS.frame(h)
    local n = asks
    for _ = 1, 100 do MS.frame(h) end
    CHK("sidebar: a hundred frames ask for no option", n > 0 and asks == n, asks - n)
    msbOpts.EnableMinimalSidebar = false
    env.clock = env.clock + 500
    MS.frame(h)
    OUT.off = MS.state[0].on
    CHK("sidebar: switched off, it stops within half a second", MS.state[0].on == false)
]])

sim("Lifestyle's ambitions, counted", "lifestyle_ambitions_sim", [[
    local sorts, sort = 0, table.sort
    table.sort = function(...) sorts = sorts + 1; return sort(...) end
    local a, n = A.counts(P)
    table.sort = sort
    local act, prog = 0, 0
    for _, v in ipairs(A.sorted(P)) do
        if v.isActive then act = act + 1; if not v.completed then prog = prog + 1 end end
    end
    OUT.counts = a .. "/" .. n
    CHK("ambitions: the counts are the list's own", a == act and n == prog, OUT.counts)
    CHK("ambitions: counting sorts nothing", sorts == 0, sorts)
]])

sim("This Is Your Life's lists and their help", "tiyl_screens_sim", [[
    local mods, active = 0, getActivatedMods
    getActivatedMods = function() mods = mods + 1; return active() end
    for _ = 1, 50 do Z.ready() end
    CHK("tiyl: ready walks no list of mods", mods == 0, mods)
    getActivatedMods = active
    local s = setmetatable({ kind = "page", _specs = {}, _hits = {} }, { __index = ZeD_TIYLScreen })
    s._specs = { { id = "a:1", help = "one" }, { id = "a:11", help = "eleven" }, { id = 7, help = "seven" }, { id = "b", fn = noop } }
    local ctx = MM.ctx
    MM.ctx = {}
    local function at(hot) MM.ctx.hot = hot; return tostring(s:hoverHelp()) end
    OUT.help = table.concat({ at("page:a:1"), at("page:a:11"), at("page:7"), at("page:b"), at("page:zz"), at("pagesa:1"), at("other:a:1"), at("page"), at(nil) }, ",")
    CHK("tiyl: the help is the pointed thing's", OUT.help == "one,eleven,seven,nil,nil,nil,nil,nil,nil", OUT.help)
    -- (the same rows, kept by the page, drawn in another place, another list and on another page)
    local gp, look, bar, mx, my = MM.gamepad, MM.rowLook, MM.scrollBar, getMouseX, getMouseY
    MM.gamepad, MM.rowLook, MM.scrollBar = function() return false end, noop, noop
    getMouseX, getMouseY = function() return -9 end, function() return -9 end
    s.scrolls, s._boxes = {}, {}
    s.getAbsoluteX, s.getAbsoluteY = function() return 0 end, function() return 0 end
    s.setStencilRect, s.clearStencilRect = noop, noop
    local r1, r2 = { h = 20, fn = noop }, { h = 20, fn = noop }
    local function names(key, rows)
        s._specs, s._hits = {}, {}
        s:drawList(key, 0, 0, 200, 100, rows, noop)
        local o = {}
        for i, h in ipairs(s._hits) do o[i] = s._specs[i].id .. "=" .. h.id end
        return table.concat(o, ",")
    end
    OUT.rows = names("a", { r1, r2 })
    CHK("tiyl: rows are named by list and place", OUT.rows == "a:1=page:a:1,a:2=page:a:2", OUT.rows)
    OUT.moved = names("a", { r2, r1 })
    CHK("tiyl: a kept row that moved has its new place's name", OUT.moved == OUT.rows, OUT.moved)
    OUT.list = names("b", { r2, r1 })
    CHK("tiyl: and another list's", OUT.list == "b:1=page:b:1,b:2=page:b:2", OUT.list)
    s.kind = "other"
    OUT.page = names("b", { r2, r1 })
    CHK("tiyl: and another page's", OUT.page == "b:1=other:b:1,b:2=other:b:2", OUT.page)
    MM.gamepad, MM.rowLook, MM.scrollBar, getMouseX, getMouseY = gp, look, bar, mx, my
    MM.ctx = ctx
]])

sim("The Lifestyle folder's song that cannot play", "lifestyle_menu_sim", [[
    LM.stop()
    local now = 5000
    getTimestampMs = function() return now end
    local tries, orig = 0, SM.playMusic
    SM.playMusic = function(_, n) tries = tries + 1 end      -- (the game's music at nothing: nothing plays)
    SND.playing = nil
    LM.start("home")
    local first = tries
    for _ = 1, 60 do LM.tick(); now = now + 8 end
    CHK("the folder: a silent song is tried once a second", tries == first + 1, tries - first)
    now = now + 1000
    LM.tick()
    CHK("the folder: and again a second later", tries == first + 2, tries - first)
    SM.playMusic = orig
    LM.stop()
]])

-- ---------------------------------------------------------------------------
both("Minimal Hotbar's options", function(root, out, old)
    local env = world(root)
    local spec
    env.require = noop
    env.getActivatedMods = function() return jlist({ "MinimalHotbar" }) end
    local now, asks = 1000, 0
    env.getTimestampMs = function() return now end
    env.getPlayerContextMenu = function() return nil end
    local opts = { enabled = true, fadeSpeed = 5, showSpeed = 5, fadeDelay = 1, hoverPad = 1 }
    env.PZAPI = { ModOptions = { getOptions = function() asks = asks + 1; return { getOption = function(_, k) return { getValue = function() return opts[k] end } end } end } }
    env.ZeD = { T = { px = function(n) return n end }, Belt = { addAlpha = function(_, s) spec = s end } }
    local okL, err = pcall(env.dofile, MS .. "MinimalHotbar.lua")
    check("hotbar" .. (old and " (the older copy)" or "") .. ": loads", spec ~= nil, err)
    if not spec then return end
    local mx = 0
    local hud = { playerNum = 0, getMouseX = function() return mx end, getMouseY = function() return 5 end, getWidth = function() return 100 end, getHeight = function() return 20 end }
    local function run(n) for _ = 1, n do now = now + 8; spec.frame(hud) end; return string.format("%.2f", spec.alpha(hud, "slot")) end
    out.over = run(60)
    mx = -80                    -- (past the smallest reach, inside the third)
    out.away = run(200)
    local n = asks
    run(50)
    if not old then check("hotbar: fifty frames read the options at most once", asks - n <= 5, asks - n) end
    opts.hoverPad = 3
    out.wide = run(200)
    if not old then check("hotbar: a wider reach is taken up", out.over == "1.00" and out.away == "0.00" and out.wide == "1.00", out.away .. " " .. out.wide) end
end, "MinimalHotbar.lua")

both("Drop n' Loot's buttons", function(root, out, old)
    local env = world(root)
    local provider
    env.require = noop
    env.getActivatedMods = function() return jlist({ "KADropnLoot" }) end
    env.getText = function(k) return k end
    env.EDNL_moveItemsByCategories = noop
    env.ZeD = { ContainerControls = { addProvider = function(_, fn) provider = fn end }, tr = function(k) return k end }
    env.dofile(MS .. "KADropnLoot.lua")
    local S = env.ZeD.ModSupport.KADropnLoot
    local asks = 0
    local function thing(cat, fav, worn) return { cat = cat, worn = worn, isFavorite = function() return fav == true end, getCategory = function() return "Item" end,
        getDisplayCategory = function() asks = asks + 1; return cat end } end
    local function box(...) local t = { ... }; return { getItems = function() return jlist(t) end, getType = function() return "crate" end } end
    local p = { isEquipped = function(_, i) return i.worn == true end, getPlayerNum = function() return 0 end }
    local src = box(thing("Food", true), thing("Tool", false, true), thing("Food"), thing("Tool"), thing("Junk"), thing("Food"))
    local function gray(a, b) local r = provider("char", { _playerObj = p }, a, b); return tostring(r and r[1] and r[1].enabled) end
    asks = 0
    out.some = gray(src, box(thing("Food"), thing("Tool")))
    if not old then check("drop n' loot: it stops at the first thing it could move", out.some == "true" and asks == 5, asks) end
    out.none = gray(src, box(thing("Weapon")))
    out.kept = gray(box(thing("Food", true), thing("Tool", false, true)), box(thing("Food"), thing("Tool")))
    out.all = #S.plan(p, src, box(thing("Food"), thing("Tool")))
    if not old then
        check("drop n' loot: gray with nothing of a kind, or only what is worn or a favorite", out.none == "false" and out.kept == "false", out.none .. out.kept)
        check("drop n' loot: a press still moves them all", out.all == 3, out.all)
    end
end)

-- ---------------------------------------------------------------------------
both("Container Capacity Indicator's records", function(root, out, old)
    local env = world(root)
    local dec
    env.require = noop
    env.getActivatedMods = function() return jlist({ "ContainerCapacityIndicator" }) end
    env.getTimestampMs = function() return 1 end
    env.ZeD = { T = { px = function(n) return n end, danger = {}, warning = {}, positive = {} }, tr = function(k) return k end,
        Atoms = { fillBarCompactH = function() return 4 end, fillBarMinW = function() return 5 end, drawFillBar = noop } }
    env.ZeD_CharacterWindow = { addStripDecorator = function(_, fn) dec = fn end }
    env.ZeD_WorldWindow = { addStripDecorator = noop }
    env.dofile(MS .. "ContainerCapacityIndicator.lua")
    local S = env.ZeD.ModSupport.ContainerCapacityIndicator
    local function box(w) return { getEffectiveCapacity = function() return 10 end, getCapacityWeight = function() return w end } end
    local win = { _playerObj = {} }
    local keep, last = S.last, nil
    for i = 1, 1000 do
        last = box(i % 11)
        dec(nil, { inventory = last }, 0, 0, 40, 40, win)
    end
    out.ratio, out.band = S.last[last].ratio, S.last[last].band
    local n = 0
    for _ in pairs(S.last) do n = n + 1 end
    if not old then
        check("capacity: a thousand containers leave at most 256 records", n <= 256, n)
        check("capacity: the records' table is the same one", S.last == keep)
    end
end)

both("TV and Radio ReInvented's sets", function(root, out, old)
    local env = world(root)
    local pic
    local made = 0
    env.require = noop
    env.getActivatedMods = function() return jlist({ "TVRadio_ReInvented" }) end
    env.ZeD = { RadioExtras = { addPicture = function(_, fn) pic = fn end } }
    env.RWMMergedTV = { chooseVideo = function(s)
        if not s.video then made = made + 1; s.video = { RenderFrame = noop, of = s.deviceData } end
    end }
    env.dofile(MS .. "TVRadio_ReInvented.lua")
    local function set() return { getIsTelevision = function() return true end } end
    local a, b = set(), set()
    out.own = pic({}, a).of == a and pic({}, b).of == b
    for _ = 1, 50 do pic({}, a); pic({}, b) end
    check("tv: two sets on the screen each keep their clip", made == 2, made)
    for _ = 1, 100 do pic({}, set()) end
    local n = made
    out.again = pic({}, a).of == a
    if not old then check("tv: a set shown long ago is let go, not kept for the session", made == n + 1, made - n) end
end, "TVRadio_ReInvented.lua")

both("Traits As Skills' tab", function(root, out, old)
    local env = world(root)
    local COLOR = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    local soft = { __index = function() return noop end }
    local A = setmetatable({ wrapText = function(t) return { tostring(t) } end, truncateText = function(t) return t end, radioSize = function() return 12 end,
        fillBarMinW = function() return 10 end, mouseIn = function() return false end }, soft)
    env.require = noop
    env.getActivatedMods = function() return jlist({ "traitsAsSkills" }) end
    env.getText = function(k) return k end
    env.getTextOrNull = function() return nil end
    env.getModInfoByID = function() return nil end
    env.isClient = function() return false end
    env.Events = setmetatable({}, { __index = function() return { Add = noop, Remove = noop } end })
    env.CharacterTraitDefinition = { getCharacterTraitDefinition = function(t)
        return { getLabel = function() return t.id end, getDescription = function() return "d" end, getCost = function() return t.bad and -1 or 1 end } end }
    env.ZeD_ScrollbarState = { new = function() return { scrollPos = 0, setScrollPos = function(s, v) s.scrollPos = v end, setBarSize = noop, draw = noop } end }
    env.ZeD = {
        T = setmetatable({ px = function(n) return n end, sp = setmetatable({ scrollbarW = 16, afterGroove = 4, rowGap = 2 }, { __index = function() return 4 end }),
            fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF4 = 4, fontF5 = 5, fillBarH = 10, inputH = 22, selectionA = 0.3 }, { __index = function() return COLOR end }),
        TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end },
        tr = function(k, ...) local o = { k }; for _, v in ipairs({ ... }) do o[#o + 1] = tostring(v) end; return table.concat(o, ":") end,
        textCase = function(s) return s end, uiSound = noop, Atoms = A,
        Molecules = setmetatable({ getTabHeaderH = function() return 30 end }, soft),
        Focus = setmetatable({ mark = function() return false end }, soft),
        Help = { set = noop },
        HairBeard = { hoverCard = noop },
        TraitsTab = setmetatable({ counts = function() return 0, 0, 0 end, layout = function(_, _, _, y) return y end, drawDetail = function() return false end }, soft),
    }
    env.ZeD_CharacterWindow = setmetatable({}, soft)
    local reads, owned, registry, levels = 0, {}, {}, {}
    for i = 1, 30 do
        local good, bad = { id = "Good" .. i }, { id = "Bad" .. i, bad = true }
        -- (a band's trait is a table to the mod only when it holds a pair, so one is named and found by Trait.get)
        registry["L" .. i] = { id = "L" .. i, source = "xp", cat = "other", name = string.format("Ladder %02d", 31 - i),
            bands = { { min = 0, max = 2, trait = { bad } }, { min = 3, max = 7 }, { min = 8, trait = { good } } } }
    end
    env.TAS = {
        Spectrum = { registry = registry, getDisplayName = function(d) return d.name end, getCategory = function(d) return d.cat end,
            getXpForLevel = function() return 100 end,
            getLevelInfo = function(d) return levels[d.id] or 4, 50, 100 end },
        ClientState = { request = noop, get = function() reads = reads + 1; return { base = 0, netXP = 0 } end },
        Trait = { get = function(t) return t end },
    }
    local okL, err = pcall(env.dofile, MS .. "traitsAsSkills.lua")
    local S = env.ZeD.ModSupport and env.ZeD.ModSupport.traitsAsSkills
    local tail = old and " (the older copy)" or ""
    check("ladders" .. tail .. ": loads", S ~= nil and S.render ~= nil, not okL and err or nil)
    if not (S and S.render) then return end
    local md = {}
    local p = { getModData = function() return md end, hasTrait = function(_, t) return owned[t] == true end, getPlayerNum = function() return 0 end,
        getNutrition = function() return nil end }
    local mouse, texts = { -1, -1 }, {}
    local panel = setmetatable({ drawText = function(_, t, x, y) texts[#texts + 1] = tostring(t) .. "@" .. x .. "," .. y end,
        getMouseX = function() return mouse[1] end, getMouseY = function() return mouse[2] end, getWidth = function() return 600 end, getHeight = function() return 500 end }, soft)
    local win = { _playerObj = p, playerNum = 0 }
    local function frame() texts = {}; S.render(panel, win, 0, 0, 600, 500); return table.concat(texts, "|") end
    out.first = frame()
    local st = win._tas
    if not old then
        check("ladders: the first look reads all at once", reads == 30 and #st.rows == 30, reads)
        local rows, shown = st.rows, st.shown
        local most, whole, seen = 0, true, {}
        for _ = 1, 120 do
            local r = reads
            frame()
            most = math.max(most, reads - r)
            if #st.rows ~= 30 then whole = false end
            seen[st.rows] = true
        end
        local n = 0
        for _ in pairs(seen) do n = n + 1 end
        check("ladders: later readings are a few a frame", most > 0 and most <= 2, most)
        check("ladders: the list shown is whole the while", whole)
        check("ladders: a new list about every thirty frames, as before", n >= 4 and n <= 5, n)
        check("ladders: the first shown list was made for the first rows", shown.rows == rows and st.shown.rows == st.rows)
        local same = 0
        for _ = 1, 10 do local a, b = st.rows, st.shown; frame(); if a == st.rows and b == st.shown then same = same + 1 end end
        check("ladders: matched and sorted once for the same rows", same >= 9, same)
    end
    -- a level moved and a trait gained show within the period
    levels.L3 = 9
    owned[registry.L3.bands[3].trait[1]] = true
    for _ = 1, 80 do frame() end
    out.level = frame()
    if not old then check("ladders: a level gained shows", out.level ~= out.first) end
    S.find = "ladder 1"
    out.find = frame()
    if not old then check("ladders: Find's words at once", out.find ~= out.level) end
    S.find = ""
    S.only = true
    out.only = frame()
    if not old then check("ladders: With a trait at once", #st.shown.by.other == 1, #(st.shown.by.other or {})) end
    S.only = false
    out.all = frame()
    if not old then check("ladders: and All again", out.all ~= out.only and #st.shown.by.other == 30, #(st.shown.by.other or {})) end
    -- another tab and back: all of them read at once
    if not old then
        win._activeTab = "skills"
        S.onWindowFrame(win, 600)
        local r = reads
        frame()
        check("ladders: the tab opened again reads all at once", reads - r == 30, reads - r)
    end
    -- the details of the picked row, and the step under the pointer
    local row
    for _, z in ipairs(st.zones) do if z.item.kind == "row" then row = z; break end end
    check("ladders" .. tail .. ": a row is on the screen", row ~= nil)
    if not row then return end
    S.onClick(win, row.x + 4, row.y + 4)
    out.picked = frame()
    if not old then
        local d = st.detKept
        frame()
        check("ladders: the details are kept with their row", d ~= nil and (st.detKept == d or st.detKept.row ~= d.row))
        local sel = st.sel
        for id in pairs(st.byId) do if id ~= sel then st.sel = id; break end end
        frame()
        check("ladders: another row's details at once", st.detKept.row == st.byId[st.sel] and st.sel ~= sel)
        st.sel = sel
        frame()
        for _, z in ipairs(st.zones) do if z.item.kind == "row" then row = z; break end end
        local it = row.item
        check("ladders: no table a step on the row, each step's place on asking", it.steps == nil and S.stepAt(it, 3).x == it.sx + 2 * (it.sw + it.sg))
    end
    local hits = {}
    for x = 0, 500 do
        mouse[1], mouse[2] = x, row.y + math.floor(row.h / 2)
        frame()
        local s = st.stepHover
        hits[#hits + 1] = s and (s.L .. "/" .. s.x .. "/" .. s.y .. "/" .. s.w .. "/" .. s.h) or "-"
    end
    out.steps = table.concat(hits, " ")
    if not old then check("ladders: the pointer finds the steps, first to last", out.steps:find(" 1/", 1, true) ~= nil and out.steps:find(" 10/", 1, true) ~= nil) end
    mouse[1], mouse[2] = -1, -1
    -- another character: all at once, never the last one's rows
    if not old then
        win._playerObj = { getModData = function() return {} end, hasTrait = function() return false end, getPlayerNum = function() return 0 end }
        local r = reads
        frame()
        check("ladders: another character is read at once", reads - r == 30, reads - r)
    end
end)

print("speed_compat_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
