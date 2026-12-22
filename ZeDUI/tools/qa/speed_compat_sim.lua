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

local realOpen, realLoadstring, realTostring = io.open, loadstring, tostring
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
local function both(title, run)
    section(title)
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
    S.journal = orig
]])

sim("Mask Filter Indicator's box", "belt_mods_sim", [[
    boot(NEW, { "MaskFilterIndicator" })
    frame()
    local M = ZeD.ModSupport.MaskFilterIndicator
    local asks = 0
    local function who(delta)
        local g = item({ name = "GasMask", display = "Gas Mask", maskCfg = { isTank = false }, fitted = true, delta = delta })
        return setmetatable({}, { __index = function(_, k)
            asks = asks + 1
            env.player.worn = { g }
            return env.player[k]
        end })
    end
    env.clock = env.clock + 5000
    local a, b = who(0.64), who(0.2)
    local sa, sb = M.state(a), M.state(b)
    OUT.read = tostring(sa ~= nil) .. tostring(sb ~= nil)
    CHK("mask: a mask was read for each", sa ~= nil and sb ~= nil)
    local n = asks
    for _ = 1, 50 do M.state(a); M.state(b) end
    CHK("mask: two belts ask for nothing more", n > 0 and asks == n, asks - n)
    CHK("mask: each player has their own", M.state(a) == sa and M.state(b) == sb and sa ~= sb)
    env.clock = env.clock + 1000
    M.state(a)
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
]])

sim("SPN's Character Customisation's Looks rows", "spncc_fold_sim", [[
    local rows = { "kept" }
    local ok = pcall(S.looksRows, {}, rows, noop)
    CHK("a panel that is not as expected: no rows and no throw", ok and rows[1] == "kept" and #rows == 1)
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

both("TV and Radio ReInvented's sets", function(root, out)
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
    out.again = pic({}, a).of == a
end)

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
