-- ZeDUI/tools/qa/speed_guide_sim.lua  (Dec 22 2026): the slow spots of the guide, the hair section, the "whose function is
-- this" question and the staff cards, with no game running. The real files run on Lua 5.1 stand-ins that count what is
-- asked of the game. For each fix: the answer is the one it was, nothing is worked out again while nothing changed, and
-- each thing the kept answer hangs on drops it.
--   OWNER   ZeD_StepAside.lua: the mod list read once a game; every ask gives the same mod
--   HAIR    ZeD_HairBeard.lua, ZeD_MakeUp.lua: the reads by the clock, the walk over what is carried, the menus kept,
--           the figures two a frame, one stand-in a window
--   WINDOW  ZeD_SurvivalGuide.lua: the list and the topic kept
--   BOOK    ZeD_SurvivalGuideBook.lua: words measured once, the pages kept from one open to the next, the drawn pages kept
--   STAFF   the Admin tab, the zones and users cards, the extras and the server's two failure lines
-- With an untouched copy of the code beside this one (the folder in ZEDQA_BASE, or ../base), the old files run too and
-- what the two give or draw is compared.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/speed_guide_sim.lua   (a word after it runs only the sections it names)
-- It prints FAIL lines and a last line "speed_guide_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]speed_guide_sim%.lua$", "")
local ONLY = arg and arg[1] and string.upper(arg[1]) or nil
local CLIENT, SHARED, SERVER = "42/media/lua/client/ZeD/", "42/media/lua/shared/ZeD/", "42/media/lua/server/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function section(name, fn)
    if ONLY and not name:find(ONLY, 1, true) then return end
    print("-- " .. name)
    local ok, err = xpcall(fn, debug.traceback)
    check(name .. " runs to its end", ok, err)
end
local function noop() end
local function readFile(path)
    local f = io.open(path, "rb"); if not f then return nil end
    local s = f:read("*a"); f:close(); return s
end
-- the untouched copy, when there is one
local BASE = os.getenv("ZEDQA_BASE") or (ROOT .. "../base")
if not readFile(BASE .. "/" .. CLIENT .. "ZeD_StepAside.lua") then BASE = nil end
print(BASE and "(compared with the old files at " .. BASE .. ")" or "(no old copy beside this one: the new files alone)")
local VERSIONS = BASE and { new = ROOT, old = BASE .. "/" } or { new = ROOT }

local function list(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
--- runs a file of a version in env (a table standing for the globals)
local function load(ver, path, env)
    local src = readFile(VERSIONS[ver] .. path)
    if not src then error("no " .. path) end
    local fn, err = loadstring(src, "@" .. ver .. ":" .. path)
    if not fn then error(err) end
    setfenv(fn, env)
    return fn()
end
--- a fresh set of globals: Lua's own, then base's
local function newEnv(base)
    local env = {}
    for k, v in pairs(base) do env[k] = v end
    env._G = env
    env.require = noop
    return setmetatable(env, { __index = function(_, k) return _G[k] end })
end
-- calls into the game, counted by name
local function counter()
    local c = { n = 0, by = {} }
    function c.hit(name) c.n = c.n + 1; c.by[name] = (c.by[name] or 0) + 1 end
    function c.reset() c.n, c.by = 0, {} end
    return c
end

-- ===========================================================================
section("OWNER", function()
    local function world(ver)
        local C = counter()
        local ids = { "\\ZeD_UI", "\\ModA", "\\ModB", "\\BigFolder" }
        for i = 1, 60 do ids[#ids + 1] = "\\Filler" .. i end
        local src = readFile(VERSIONS[ver] .. CLIENT .. "ZeD_StepAside.lua")
        ids[1] = "\\" .. src:match('local ZED_ID = "([^"]+)"')
        local files = {}
        local added = {}
        local env
        env = newEnv({
            ZeD = { Safe = {}, Compat = {}, tr = function(k) return k end },
            getActivatedMods = function() C.hit("list"); return list(ids) end,
            getModInfoByID = function(id)
                C.hit("info")
                local bare = id:gsub("^\\", "")
                return { getDir = function() C.hit("dir"); return "C:\\mods\\" .. bare end, getName = function() return "Name " .. bare end,
                         getId = function() return id end }
            end,
            getFilenameOfClosure = function(fn) return files[fn] end,
            instanceof = function(o, c) return c == "LuaClosure" and type(o) == "function" end,
            Events = setmetatable({}, { __index = function(t, k)
                local e = { Add = function(f) added[k] = added[k] or {}; table.insert(added[k], f) end }
                rawset(t, k, e); return e
            end }),
        })
        load(ver, CLIENT .. "ZeD_StepAside.lua", env)
        return env, C, files, added, ids
    end
    local answers = {}
    for ver in pairs(VERSIONS) do
        local env, C, files = world(ver)
        local SA = env.ZeD.StepAside
        local fns = {}
        for i, path in ipairs({ "C:/mods/ModA/42/media/lua/client/a.lua", "C:/mods/ModB/common/b.lua", "D:/other/mods/bigfolder/x.lua",
                                "C:/game/media/lua/client/ISUI/ISButton.lua", false }) do
            local f = function() return i end
            fns[i] = f
            if path then files[f] = path end
        end
        local out = {}
        C.reset()
        for i, f in ipairs(fns) do local m = SA.ownerOfFn(f); out[i] = m and m.id or "-" end
        out[#out + 1] = tostring(SA.ownerOfFn("not a function"))
        answers[ver] = table.concat(out, " ")
        if ver == "new" then
            check("five asks read the mod list once", C.by.list == 1, C.by.list)
            C.reset()
            for _ = 1, 100 do SA.ownerOfFn(fns[1]); SA.mods() end
            check("a hundred more ask the game nothing", C.n == 0, C.n)
            check("the list is one table for all", SA.mods() == SA.mods())
        end
    end
    check("each function's mod", answers.new == "ModA ModB BigFolder - - nil", answers.new)
    if BASE then check("... as the old file says", answers.new == answers.old, answers.old) end
    -- a game starting, and the main menu, read it again
    local env, C, files, added, ids = world("new")
    local SA = env.ZeD.StepAside
    local f = function() end
    files[f] = "C:/mods/Late/x.lua"
    check("not a mod that is on: nobody's", SA.ownerOfFn(f) == nil)
    ids[#ids + 1] = "\\Late"
    for _, h in ipairs(added.OnGameStart) do h() end
    local m = SA.ownerOfFn(f)
    check("a game's start reads the mods again", m and m.id == "Late", m and m.id)
    ids[#ids] = nil
    env.ZeD.Compat.fileReader = function() return nil end
    for _, h in ipairs(added.OnMainMenuEnter) do h() end
    check("the main menu too", SA.ownerOfFn(f) == nil)
    -- an empty list is not kept
    local all = {}
    for i, v in ipairs(ids) do all[i] = v end
    for i = #ids, 1, -1 do ids[i] = nil end
    for _, h in ipairs(added.OnGameStart) do h() end
    files[f] = "C:/mods/ModA/x.lua"
    check("no mods read yet: nobody's", SA.ownerOfFn(f) == nil)
    for i, v in ipairs(all) do ids[i] = v end
    m = SA.ownerOfFn(f)
    check("... and the next ask reads", m and m.id == "ModA", m and m.id)
end)

-- ===========================================================================
section("HAIR", function()
    local function world(ver, theirs)
        local C = counter()
        local W = { now = 100000, inv = {}, hair = "Long", beard = "Full", female = false, attached = nil, worn = {}, models = 0, dressed = 0, descs = 0, ep = 1 }
        local function style(name, level, o)
            o = o or {}
            return { getName = function() C.hit("style"); return name end, getLevel = function() return level end, isAttachedHair = function() return o.tie == true end,
                     isNoChoose = function() return false end, getTrimChoices = function() return list(o.trim or {}) end, isGrowReference = function() return false end }
        end
        local hairs = { style("Bald", 0), style("Buzz", 1), style("Spike", 1), style("Buffont", 1), style("GreasedBack", 1), style("Bob", 1),
                        style("Tail", 1, { tie = true }), style("Long", 2, { trim = { "Mohawk" } }), style("Mohawk", 2), style("Longer", 3) }
        local beards = { style("", 0), style("Goatee", 1), style("Full", 2, { trim = { "Goatee" } }), style("Long", 3) }
        local function find(l, n) for _, s in ipairs(l) do if s.getName() == n then return s end end end
        local function item(ft, o)
            o = o or {}
            local ty = ft:match("%.(.+)$")
            local it = { ft = ft, o = o }
            it.getFullType = function() C.hit("fullType"); return ft end
            it.getType = function() C.hit("type"); return ty end
            it.hasTag = function(_, t) C.hit("tag"); return o.tag == t end
            it.isBroken = function() C.hit("broken"); return o.broken == true end
            it.getMakeUpType = function() C.hit("makeup"); return o.makeup end
            it.getDisplayName = function() return ty end
            it.getInventory = function() return o.bag end
            it.getID = function() return ft end
            return it
        end
        local function inv(items)
            local I = { getItems = function() return list(items) end }
            -- (the game's own searches: they count, and call the test back)
            local function deep(l, test) for _, it in ipairs(l) do if test(it) or (it.o.bag and deep(it.o.bag.raw, test)) then return true end end return false end
            I.raw = items
            I.containsTagEvalRecurse = function(_, tag, test) C.hit("java search"); return deep(items, function(it) return it.o.tag == tag and test(it) end) end
            I.containsTypeRecurse = function(_, t) C.hit("java search"); return deep(items, function(it) return it.ft:match("%.(.+)$") == t or it.ft == t end) end
            I.containsRecursive = function() return true end
            return I
        end
        W.item, W.invOf = item, inv
        local visual = { getHairModel = function() return W.hair end, getBeardModel = function() return W.beard end, getNonAttachedHair = function() return W.attached end,
                         getSkinTextureIndex = function() return 0 end, getSkinTexture = function() return "s" end, getHairColor = function() return nil end,
                         getBeardColor = function() return nil end, getBodyHairIndex = function() return 0 end }
        local real = inv(W.inv)
        W.p = { isFemale = function() return W.female end, getHumanVisual = function() return visual end, getVisual = function() return visual end,
                getInventory = function() return real end, getPlayerNum = function() return 0 end, getJoypadBind = function() return -1 end,
                getWornItems = function() return { size = function() return #W.worn end, getItemByIndex = function(_, i) return W.worn[i + 1] end, getLocation = function() return "Shirt" end } end }
        local T = setmetatable({ px = function(n) return n end, rowH = 20, buttonH = 20, fillBarH = 6, sp = setmetatable({}, { __index = function() return 6 end }),
                                 textHead = nil, disabledAlpha = 0.5 }, { __index = function(_, k) if type(k) == "string" and k:find("^font") then return k end return { r = 1, g = 1, b = 1, a = 1 } end })
        local tag = { RAZOR = "razor", SCISSORS = "scissors", DO_HAIRDO = "hairdo" }
        local env
        local function notBroken(it) return not it:isBroken() end
        local function razor(it) return not it:isBroken() and (it:hasTag(tag.RAZOR) or it:getType() == "Razor") end
        local function scissors(it) return not it:isBroken() and (it:hasTag(tag.SCISSORS) or it:getType() == "Scissors") end
        local function hairdo(it) return it:hasTag(tag.DO_HAIRDO) or it:getType() == "Hairspray2" or it:getType() == "Hairgel" end
        local function slick(it) return it:getType() == "Hairgel" end
        -- (the game's menus, in short: client/XpSystem/ISUI/ISCharacterScreen.lua hairMenu and beardMenu, the same asks)
        local CS = {}
        CS.onCutHair, CS.onTrimBeard = function() end, function() end
        function CS:hairMenu()
            C.hit("hairMenu")
            local ctx = env.ISContextMenu.get(0, 0, 0)
            local p = self.char
            local cur = find(hairs, p:getHumanVisual():getHairModel())
            if not cur or cur:getLevel() == 0 then return end
            if p:getVisual():getNonAttachedHair() then ctx:addOption("ContextMenu_UntieHair", p, CS.onCutHair, p:getVisual():getNonAttachedHair(), 100); return end
            for _, h in ipairs(hairs) do
                local n = h:getName()
                if h:isAttachedHair() then ctx:addOption("Tie " .. n, p, CS.onCutHair, n, 100)
                elseif h:getLevel() < cur:getLevel() then
                    local o = ctx:addOption("Cut " .. n, p, CS.onCutHair, n, 300)
                    if n == "Bald" then if not p:getInventory():containsEvalRecurse(razor) and not p:getInventory():containsEvalRecurse(scissors) then self:addTooltip(o, "rs") end
                    elseif n == "Spike" then if not p:getInventory():containsEvalRecurse(hairdo) then self:addTooltip(o, "gs") end
                    elseif n == "GreasedBack" then if not p:getInventory():containsEvalRecurse(slick) then self:addTooltip(o, "g") end
                    elseif n == "Buffont" then if not p:getInventory():containsTypeRecurse("Hairspray2") then self:addTooltip(o, "sp") end
                    elseif not p:getInventory():containsTagEvalRecurse(tag.SCISSORS, notBroken) then self:addTooltip(o, "s") end
                end
            end
        end
        function CS:beardMenu()
            C.hit("beardMenu")
            local ctx = env.ISContextMenu.get(0, 0, 0)
            local p = self.char
            local cur = find(beards, p:getHumanVisual():getBeardModel())
            for _, b in ipairs(beards) do
                if b:getLevel() < cur:getLevel() then
                    local o = ctx:addOption("Trim " .. b:getName(), p, CS.onTrimBeard, b:getName())
                    if not p:getInventory():containsEvalRecurse(razor) and not p:getInventory():containsEvalRecurse(scissors) then self:addTooltip(o, "rs") end
                end
            end
        end
        W.CS = CS
        local pre = {}
        local function panel()
            local o = { x = 0, y = 0, w = 10, h = 10, vis = false }
            o.javaObject = setmetatable({ isVisible = function() return o.jvis end, setVisible = function(_, v) o.jvis = v end }, { __index = function() return noop end })
            local M = { isVisible = function() return o.vis end, setVisible = function(_, v) o.vis = v end, getX = function() return o.x end, getY = function() return o.y end,
                        setX = function(_, v) o.x = v end, setY = function(_, v) o.y = v end, getWidth = function() return o.w end, getHeight = function() return o.h end,
                        setWidth = function(_, v) o.w = v end, setHeight = function(_, v) o.h = v end, setSurvivorDesc = function() W.dressed = W.dressed + 1 end,
                        getMouseX = function() return -1 end, getMouseY = function() return -1 end }
            return setmetatable(o, { __index = function(_, k)
                if M[k] then return M[k] end
                if type(k) == "string" and k:match("^%l") and not k:match("^on") then return noop end
            end })
        end
        W.panel = panel
        env = newEnv({
            ZeD = { T = T, TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s) * 6 end },
                    tr = function(k, a, b) return k .. (a and (":" .. tostring(a)) or "") .. (b and (":" .. tostring(b)) or "") end, logOnce = function(k, e) error(k .. ": " .. tostring(e)) end,
                    Text = { wordsEpoch = function() return W.ep end }, Refresh = { ms = function(b) return b * (W.factor or 1) end }, Input = nil, uiSound = noop,
                    StepAside = { ownerOfFn = function(fn) return theirs and fn == theirs and { id = "HairMod" } or nil end },
                    Atoms = setmetatable({ radioSize = function() return 12 end, wrapText = function(s) return { s } end, truncateText = function(s) return s end, tagW = function() return 20 end },
                        { __index = function() return noop end }),
                    Molecules = setmetatable({ buttonW = function() return 50 end, measureMoreRow = function() return 20 end }, { __index = function() return noop end }),
                    Disclose = { open = {}, setting = function() return "folded" end, isOpen = function(k) return env.ZeD.Disclose.open[k] == true end,
                        setOpen = function(k, v) env.ZeD.Disclose.open[k] = v and true or nil end, needsLine = function(v) return v.needs end,
                        split = function(l) local a, b = {}, {}; for _, v in ipairs(l) do if v.canDo then a[#a + 1] = v else b[#b + 1] = v end end return a, b end } },
            ItemTag = tag, instanceof = function(it) C.hit("instanceof"); return it.o and it.o.bag ~= nil end,
            getTimestampMs = function() return W.now end, getText = function(k, a) return k .. (a and (" " .. tostring(a)) or "") end,
            getHairStylesInstance = function() return { FindMaleStyle = function(_, n) return find(hairs, n) end, FindFemaleStyle = function(_, n) return find(hairs, n) end,
                getAllMaleStyles = function() return list(hairs) end, getAllFemaleStyles = function() return list(hairs) end } end,
            getBeardStylesInstance = function() return { FindStyle = function(_, n) return find(beards, n) end, getAllStyles = function() return list(beards) end } end,
            getItemNameFromFullType = function(ft) return ft end, getActivatedMods = function() return list({}) end, getDebug = function() return false end,
            ISCharacterScreen = CS, ISContextMenu = { get = noop }, IsoDirections = { SE = 1, S = 2 },
            ISTimedActionQueue = { hasActionType = function() return false end, add = noop },
            ISInventoryPaneContextMenu = { doMakeUpMenu = function(rec, it) rec:addOption("m", it) end },
            MakeUpDefinitions = { makeup = { { name = "Lips1", category = "Lips", item = "Base.MakeUp_Lips1", makeuptypes = { Lipstick = true } } } },
            ISUI3DModel = { new = function() W.models = W.models + 1; return panel() end }, ISPanel = { new = function() return panel() end },
            SurvivorFactory = { CreateSurvivor = function()
                W.descs = W.descs + 1
                return { setFemale = noop, getHumanVisual = function() return { copyFrom = noop, setHairModel = noop, setBeardModel = noop } end,
                         getWornItems = function() return { clear = noop, setItem = noop } end }
            end },
            Events = { OnPreUIDraw = { Add = function(f) pre[#pre + 1] = f end } },
        })
        if theirs then CS.hairMenu = theirs end
        load(ver, CLIENT .. "ZeD_MakeUp.lua", env)
        load(ver, CLIENT .. "ZeD_HairBeard.lua", env)
        W.env, W.C, W.HB, W.pre = env, C, env.ZeD.HairBeard, function() for _, f in ipairs(pre) do f() end end
        W.win = { _playerObj = W.p, addChild = noop, removeChild = noop }
        return W
    end
    -- what the section shows for an inventory, in words
    local function told(W)
        local st = W.HB.state(W.win)
        local out = {}
        for _, part in ipairs({ "hair", "beard", "makeup" }) do
            W.HB.setPart(W.win, part)
            out[#out + 1] = part .. "(" .. tostring(st.counts[part]) .. ")"
            for _, r in ipairs(st.rows) do out[#out + 1] = r.key .. (r.ok and "+" or "-") .. tostring(r.reason) .. "/" .. tostring(r.tool) .. "/" .. tostring(r.req) end
            for _, r in ipairs(st.out) do out[#out + 1] = "out " .. r.key .. tostring(r.why) end
        end
        W.HB.setPart(W.win, "hair")
        for _, k in ipairs({ "razor", "scissors", "gel", "spray", "hairdo" }) do
            local it = st.tools[k]
            out[#out + 1] = k .. "=" .. (it and (it.ft .. (it.o.mark or "")) or "-")
        end
        return table.concat(out, "\n")
    end
    local carries = {
        nothing = function() return {} end,
        ["scissors in a bag, a broken pair before"] = function(W) return { W.item("Base.Scissors", { tag = "scissors", broken = true }), W.item("Base.Apple"),
            W.item("Base.Bag", { bag = W.invOf({ W.item("Base.Scissors", { tag = "scissors", mark = "2" }), W.item("Base.Hairgel") }) }) } end,
        ["a razor and hair spray"] = function(W) return { W.item("Base.Razor"), W.item("Base.Hairspray2"), W.item("Base.Apple"), W.item("Base.Apple") } end,
        ["another mod's hairdo thing and lipstick"] = function(W) return { W.item("Mod.Wax", { tag = "hairdo" }), W.item("Base.Lipstick", { makeup = "Lipstick" }) } end,
        ["the bag's razor after the pocket's"] = function(W) return { W.item("Base.Bag", { bag = W.invOf({ W.item("Base.Razor", { tag = "razor", mark = "bag" }) }) }), W.item("Base.Razor", { tag = "razor", mark = "pocket" }) } end,
    }
    for name, make in pairs(carries) do
        local got = {}
        for ver in pairs(VERSIONS) do
            local W = world(ver)
            for _, it in ipairs(make(W)) do W.inv[#W.inv + 1] = it end
            W.HB.layout(W.win, 400)
            got[ver] = told(W)
            if ver == "new" then check(name .. ": no search handed to Java", not W.C.by["java search"], W.C.by["java search"]) end
        end
        check(name .. ": the rows are there", #got.new > 40, got.new)
        if BASE then check(name .. ": the rows, their reasons and the tools as before", got.new == got.old, got.new .. "\n---- old\n" .. got.old) end
    end
    -- the clock and the walk
    local W = world("new")
    for i = 1, 300 do W.inv[i] = W.item("Base.Thing" .. (i % 40)) end
    W.HB.layout(W.win, 400)
    W.C.reset()
    for _ = 1, 40 do W.now = W.now + 8; W.HB.layout(W.win, 400) end
    check("320 ms of frames: nothing read", W.C.n == 0, W.C.n)
    W.now = W.now + 200
    W.HB.layout(W.win, 400)
    check("past half a second: the things carried are read once, two asks a thing (the tools and the make-up)", W.C.n > 0 and W.C.n <= 620, W.C.n)
    check("... and the menus, which hang on none of it, are not", not W.C.by.hairMenu, W.C.by.hairMenu)
    if BASE then
        local O = world("old")
        for i = 1, 300 do O.inv[i] = O.item("Base.Thing" .. (i % 40)) end
        O.HB.layout(O.win, 400)
        O.C.reset()
        for _ = 1, 30 do O.HB.layout(O.win, 400) end
        print(string.format("   a read with 300 things carried: %d asks of the game, %d before", W.C.n, O.C.n))
        check("fewer than a quarter of the old read's asks", W.C.n * 4 < O.C.n, O.C.n)
    end
    local L = W.HB.layout(W.win, 400)
    for _ = 1, 20 do W.now = W.now + 501; W.HB.layout(W.win, 400) end
    check("ten seconds with nothing changed: the game's menus are not read again", not W.C.by.hairMenu)
    check("... and the layout is the same table", W.HB.layout(W.win, 400) == L)
    local function rereads(what, change)
        W.C.reset()
        change()
        W.now = W.now + 501
        W.HB.layout(W.win, 400)
        check(what .. ": the menus are read again", W.C.by.hairMenu == 1, W.C.by.hairMenu)
    end
    local sc = W.item("Base.Scissors", { tag = "scissors" })
    rereads("scissors picked up", function() W.inv[#W.inv + 1] = sc end)
    local st = W.HB.state(W.win)
    local bob; for _, r in ipairs(st.rows) do if r.style == "Bob" then bob = r end end
    check("... and the cut can be done", bob and bob.ok == true)
    rereads("the scissors broken", function() sc.o.broken = true end)
    for _, r in ipairs(st.rows) do if r.style == "Bob" then bob = r end end
    check("... and it cannot", bob and bob.ok == false)
    rereads("another cut", function() W.hair = "Mohawk" end)
    rereads("another beard", function() W.beard = "Goatee" end)
    rereads("the words changed", function() W.ep = 2 end)
    rereads("the hair tied", function() W.attached = "Long" end)
    -- performance mode stretches the clock
    W.factor = 4
    W.C.reset()
    W.now = W.now + 501
    W.HB.layout(W.win, 400)
    check("performance mode, Strong: not read at half a second", W.C.n == 0, W.C.n)
    W.now = W.now + 1500
    W.HB.layout(W.win, 400)
    check("... but at two", W.C.n > 0)
    W.factor = nil
    -- a make-up item's Make Up option reads at once
    W.C.reset()
    W.HB.showMakeUp(W.win, sc)
    W.HB.layout(W.win, 400)
    check("the Make Up option reads the rows at once", W.C.n > 0)
    -- another mod's menu keeps the fourth read
    local M = world("new", function() end)
    local theirs = 0
    M.env.ISCharacterScreen.hairMenu = function() theirs = theirs + 1 end
    M.HB.layout(M.win, 400)
    for _ = 1, 8 do M.now = M.now + 501; M.HB.layout(M.win, 400) end
    check("behind another mod's menu every fourth read is still made", theirs == 3, theirs)
    local own; own = function() theirs = theirs + 1 end
    theirs = 0
    M = world("new", own)   -- (there before ZeD loaded)
    M.HB.layout(M.win, 400)
    for _ = 1, 8 do M.now = M.now + 501; M.HB.layout(M.win, 400) end
    check("... one that loaded before ZeD too", theirs == 3, theirs)
    -- the figures
    W = world("new")
    W.inv[1] = W.item("Base.Scissors", { tag = "scissors" })
    local panel = W.panel(); panel.w, panel.h = 400, 900
    local function frame()
        W.now = W.now + 8
        W.pre()
        W.HB.onWindowFrame(W.win)
        W.HB.draw(panel, W.win, W.HB.layout(W.win, 400), 0, 0, 400, 0, 900)
    end
    frame()
    local most, mostD, m0, d0 = 0, 0, W.models, W.dressed
    for _ = 1, 40 do
        frame()
        most, mostD = math.max(most, W.models - m0), math.max(mostD, W.dressed - d0)
        m0, d0 = W.models, W.dressed
    end
    check("the figures come, two a frame at most", most == 2 and mostD == 2, most .. ", " .. mostD)
    local n = W.HB.poolSize(W.win)
    check("... until each frame in view has its own", n > 4 and #W.HB.figures(W.win) == n, n .. " / " .. #W.HB.figures(W.win))
    check("... and then none is dressed again", W.dressed == n, W.dressed)
    for _ = 1, 5 do
        W.pre(); W.pre(); W.pre()   -- (frames the section is not drawn: its figures leave)
        check("not drawn: the figures leave", W.HB.poolSize(W.win) == 0)
        for _ = 1, 20 do frame() end
    end
    check("six showings, one stand-in survivor", W.descs == 1, W.descs)
    check("... and the figures are back", #W.HB.figures(W.win) == n, #W.HB.figures(W.win))
end)

-- ===========================================================================
-- The guide's own stand-ins (guide_open_freeze_sim.lua's, with every draw written down and every measure counted)
local PZ = "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/"
local function readJson(path, into, order)
    local s = readFile(path); if not s then return false end
    for line in s:gmatch("[^\n]+") do
        local k, v = line:match('^%s*"([^"]+)"%s*:%s*"(.*)"%s*,?%s*$')
        if k then into[k] = (v:gsub('\\"', '"'):gsub("\\n", "\n"):gsub("\\\\", "\\")); if order then order[#order + 1] = k end end
    end
    return true
end
local function guideWorld(ver, o)
    o = o or {}
    local W = { ops = {}, measured = 0, screen = { w = 1920, h = 1080 }, ms = 1700000000000, drawn = 0 }
    local EN, ORDER = {}, {}
    readJson(ROOT .. "42/media/lua/shared/Translate/EN/UI.json", EN)
    if not readJson(PZ .. "lua/shared/Translate/EN/SurvivalGuide.json", EN, ORDER) then
        for i, n in ipairs({ "Moving", "Food", "Looting" }) do
            for k, v in pairs({ title = n, category_image = "x", description = string.rep("Press %1 to do the thing. ", 20) }) do
                EN["SurvivalGuide_entry" .. i .. "_" .. k] = v; ORDER[#ORDER + 1] = "SurvivalGuide_entry" .. i .. "_" .. k
            end
        end
    end
    W.EN = EN
    local function JL(t) return list(t) end
    local entries = {}
    for _, k in ipairs(ORDER) do
        local stem = k:match("^SurvivalGuide_(.+)_title$")
        if stem then
            local desc = "SurvivalGuide_" .. stem .. "_description"
            local keys = {}
            for _ in (EN[desc] or ""):gmatch("%%%d") do keys[#keys + 1] = "Forward" end
            local cat = EN["SurvivalGuide_" .. stem .. "_category_image"] ~= nil
            entries[#entries + 1] = setmetatable({ getTitle = function() return k end, getSubCategory = function() return (not cat) and "sub" or nil end,
                getDescription = function() return EN[desc] and desc or nil end, getKeys = function() return JL(keys) end, getJoypadKeys = function() return JL(keys) end,
                getVideo = function() return "media/videos/" .. stem .. ".bk2" end, getThumbnail = function() return nil end }, { __tostring = function() return stem end })
        end
    end
    local function J(name, m) return setmetatable({ __name = name }, { __index = function(_, k) local v = m[k]; if type(v) == "function" then return v end; return function() return v end end,
        __tostring = function() return name end }) end
    local tm = { MeasureStringX = function(_, font, s) W.measured = W.measured + 1; s = tostring(s); local w = 0; for i = 1, #s do w = w + 6 + (string.byte(s, i) % 5) end; return w end,
                 MeasureStringY = function() return 16 end, getFontHeight = function() return 16 end, getFontFromEnum = noop }
    W.key = 59
    local core = J("Core", { getScreenWidth = function() return W.screen.w end, getScreenHeight = function() return W.screen.h end, getOptionFontSize = 2, getOptionShowSurvivalGuide = true,
        getOptionDoVideoEffects = false, getGameMode = "Sandbox", getKey = function() return W.key end, getOptionControllerButtonStyleString = function() return W.style or "XBOX" end,
        getGoodHighlitedColor = J("Color", { getR = 0, getG = 1, getB = 0 }), getBadHighlitedColor = J("Color", { getR = 1, getG = 0, getB = 0 }) })
    local fonts = setmetatable({}, { __index = function(t, k) local v = setmetatable({}, { __tostring = function() return "UIFont." .. k end }); rawset(t, k, v); return v end })
    local function word(v)
        if type(v) == "number" then return string.format("%.4f", v) end
        if type(v) == "table" and v.__name then return v.__name end
        return tostring(v)
    end
    local function panelClass(ty)
        local P = { Type = ty }; P.__index = P
        function P:derive(n) local c = { Type = n }; setmetatable(c, self); self.__index = self; c.__index = c; return c end
        function P:new(x, y, w, h) return setmetatable({ x = x, y = y, width = w, height = h, _vis = false }, self) end
        function P:setVisible(v) self._vis = v end
        function P:isReallyVisible() return self._vis == true end
        function P:isVisible() return self._vis == true end
        function P:getMouseX() return (W.mx or -5000) - (self.x or 0) end
        function P:getMouseY() return (W.my or -5000) - (self.y or 0) end
        function P:getAbsoluteX() return self.x or 0 end
        function P:getAbsoluteY() return self.y or 0 end
        function P:getX() return self.x or 0 end
        function P:getY() return self.y or 0 end
        function P:getWidth() return self.width end
        function P:getHeight() return self.height end
        function P:setX(v) self.x = v end
        function P:setY(v) self.y = v end
        function P:setWidth(v) self.width = v end
        function P:setHeight(v) self.height = v end
        function P:removeFromUIManager() self._vis = false end
        setmetatable(P, { __index = function(_, k)
            if type(k) == "string" and k:match("^%l") then
                if k:sub(1, 4) == "draw" or k:find("tencil") then
                    return function(_, ...)
                        if W.quiet then W.drawn = W.drawn + 1; return end   -- (counted only: for the instructions)
                        local a = { k }
                        for i = 1, select("#", ...) do a[#a + 1] = word((select(i, ...))) end
                        W.ops[#W.ops + 1] = table.concat(a, " ")
                    end
                end
                return noop
            end
        end })
        return P
    end
    local base = {
        UIFont = fonts, getTimestampMs = function() return W.ms end, getTimestamp = function() return math.floor(W.ms / 1000) end, getCore = function() return core end, getTextManager = function() return tm end,
        getText = function(k) return EN[k] or k end, getTextOrNull = function(k) return EN[k] end,
        getTexture = function(p) return J("Tex:" .. tostring(p), { getWidth = 32, getHeight = 32, getWidthOrig = 32, getHeightOrig = 32, isReady = true }) end,
        isServer = function() return false end, isClient = function() return false end, getDebug = function() return false end, isDebugEnabled = function() return false end,
        getPlayerScreenWidth = function() return W.screen.w end, getPlayerScreenHeight = function() return W.screen.h end, getPlayerScreenLeft = function() return 0 end, getPlayerScreenTop = function() return 0 end,
        getSpecificPlayer = noop, getPlayer = noop, Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; rawset(t, k, e); return e end }),
        UIManager = { getMillisSinceLastRender = function() return 16 end, isShowPausedMessage = function() return true end, setShowPausedMessage = noop },
        Keyboard = setmetatable({}, { __index = function() return 0 end }), Joypad = setmetatable({}, { __index = function() return 0 end }), JoypadState = { players = {} },
        KeybindId = setmetatable({}, { __index = function(_, k) return k end }), isKeyDown = function() return false end, getMouseX = function() return W.mx or -5000 end, getMouseY = function() return W.my or -5000 end,
        getSoundManager = function() return J("SoundManager", {}) end, getGameSpeed = function() return 1 end, setGameSpeed = noop,
        Translator = { getLanguage = function() W.lang = W.lang or J("Language", { name = "EN", toString = "EN" }); return W.lang end }, getFileReader = noop, getFileWriter = noop,
        SurvivalGuideEntry = { getAll = function() return JL(entries) end }, ZombRand = function() return 0 end, triggerEvent = noop, updateJoypadFocus = noop, print = noop,
    }
    for _, n in ipairs({ "ISPanelJoypad", "ISPanel", "ISUIElement", "ISButton", "ISScrollBar", "ISToolTip", "ISRichTextPanel", "ISCollapsableWindow", "ISTextEntryBox" }) do base[n] = panelClass(n) end
    local str = {}; for k, v in pairs(string) do str[k] = v end
    str.char = function(...) local t = { ... }; for i, c in ipairs(t) do if c > 255 then t[i] = 63 end end; return string.char(unpack(t)) end
    base.string = str
    if o.layer then
        W.nodes = {}
        local N = {}; N.__index = N
        for k, f in pairs({ setText = "text", setX = "x", setY = "y", setScaleX = "scaleX", setScaleY = "scaleY", setVisible = "visible", setFont = "font" }) do N[k] = function(n, v) n[f] = v end end
        function N.setColor(n, r, g, b, a) n.r, n.g, n.b, n.a = r, g, b, a end
        base.PZAPI = { UI = { Node = function(t) t.visible = true; return setmetatable(t, N) end, Text = function(t) t.visible = true; W.nodes[#W.nodes + 1] = t; return setmetatable(t, N) end,
            _setParentChildRelationship = noop, _applyHooks = noop, _createAtomObjs = noop, _internalInit = noop, _initElement = noop, _initResize = noop, _addChild = noop } }
    end
    local env = {}
    base._G, base.require = env, noop
    setmetatable(env, { __index = function(_, k)
        local v = base[k]; if v ~= nil then return v end
        if type(k) == "string" and (k:sub(1, 4) == "ZeD_" or k:sub(1, 2) == "IS") then local c = panelClass(k); rawset(env, k, c); return c end
        return k ~= "PZAPI" and k ~= "arg" and _G[k] or nil
    end })
    for _, f in ipairs({ "shared/ZeD/Scale", "shared/ZeD/Tokens", "shared/ZeD/Tr", "shared/ZeD/GameCompat", "client/ZeD/ZeD_Surface", "client/ZeD/Atoms", "client/ZeD/AtomExtensions", "client/ZeD/Molecules",
                         "client/ZeD/Balloon", "client/ZeD/RichTip", "client/ZeD/PixelFonts", "client/ZeD/ZeD_PadGlyphs", "client/ZeD/ZeD_GuideChapters", "client/ZeD/ZeD_SurvivalGuide", "client/ZeD/ZeD_SurvivalGuideBook" }) do
        -- (the guide's files of the version; all else from the working copy)
        load(f:find("Guide") and ver or "new", "42/media/lua/" .. f .. ".lua", env)
    end
    env.ZeD_Window.titleBarHeight, env.ZeD_Window.footerHeight = function() return 24 end, function() return 22 end
    local Z = env.ZeD
    W.logs = {}
    Z.logOnce = function(k, e) W.logs[#W.logs + 1] = tostring(k) .. ": " .. tostring(e) end
    Z.Text._fontsSettled = true
    Z.Text.fallback = false
    Z.Text.checkRoleFonts = function() return false end
    Z.Scale._root = 1
    Z.Scale.root = function() return Z.Scale._root end
    Z.applyTheme("dark", "orange", "small")
    W.Z, W.env = Z, env
    -- (two topics' rules in numbers: the real ones ask the game for its foods and its options)
    W.bonus = ""
    local n = 0
    for _, e in ipairs(entries) do
        if n < 2 and e.getDescription() then
            n = n + 1
            local spoiler = n == 2
            Z.Guide.Rules[e.getTitle()] = function()
                local rows = {}
                for i = 1, 12 do rows[i] = { "Thing " .. i, tostring(i * 7) .. W.bonus, "what it does when it is worn and wet" } end
                return { title = "Numbers", cols = { "What", "How much", "Why" }, rows = rows, notes = { "A note before the table, long enough to wrap over a line.", "And one after it." }, spoiler = spoiler or nil }
            end
        end
    end
    --- one frame of a panel: what it drew
    function W.frame(p)
        W.ms = W.ms + 16
        W.ops = {}
        p:prerender()
        p:render()
        local s = table.concat(W.ops, "\n")
        if W.nodes then
            for _, n in ipairs(W.nodes) do
                if n.visible then s = s .. "\nnode " .. table.concat({ tostring(n.font), n.text, word(n.x), word(n.y), word(n.scaleX), word(n.r), word(n.g), word(n.b), word(n.a) }, " ") end
            end
        end
        return s
    end
    return W
end
local function firstDiff(a, b)
    local la, lb = {}, {}
    for l in (a .. "\n"):gmatch("(.-)\n") do la[#la + 1] = l end
    for l in (b .. "\n"):gmatch("(.-)\n") do lb[#lb + 1] = l end
    for i = 1, math.max(#la, #lb) do if la[i] ~= lb[i] then return "op " .. i .. ": " .. tostring(la[i]) .. " / old: " .. tostring(lb[i]) end end
end
local function instructions(W, f)
    W.quiet = true
    local n = 0
    debug.sethook(function() n = n + 1 end, "", 100)
    local ok, e = pcall(f)
    debug.sethook()
    W.quiet = nil
    if not ok then error(e) end
    return n * 100
end

section("BOOK", function()
    local worlds = {}
    for ver in pairs(VERSIONS) do worlds[ver] = guideWorld(ver) end
    local N, O = worlds.new, worlds.old
    -- the same steps in both; every spread compared
    local function both(name, step)
        for _, W in pairs(worlds) do step(W) end
        if not O then return end
        local bk, old = N.Z.GuideBook.books[0], O.Z.GuideBook.books[0]
        check(name .. ": as many pages", #bk.pages == #old.pages, #bk.pages .. "/" .. #old.pages)
        local bad
        for s = 1, math.floor(#bk.pages / 2) do
            bk.spread, old.spread = s, s
            for _ = 1, 2 do   -- (the frame that writes the list and one that draws from it)
                local a, b = N.frame(bk), O.frame(old)
                if a ~= b and not bad then bad = "spread " .. s .. ": " .. firstDiff(a, b) end
            end
        end
        check(name .. ": every spread draws what it drew", bad == nil, bad)
    end
    local function open(W) W.Z.Guide.open(0) end
    both("small text", open)
    local bk = N.Z.GuideBook.books[0]
    check("nothing went wrong on the way", #N.logs == 0, N.logs[1])
    check("a real book", #bk.pages > 20, #bk.pages)
    -- a spread in view: no word measured, a fraction of the work
    local function steady(W, b)
        local most, meas = 0, 0
        for s = 1, math.floor(#b.pages / 2) do
            b.spread = s
            W.frame(b)
            local m = W.measured
            most = math.max(most, instructions(W, function() W.frame(b) end))
            meas = math.max(meas, W.measured - m)
        end
        return most, meas
    end
    local n1, m1 = steady(N, bk)
    check("a page in view measures no word", m1 == 0, m1)
    if O then
        local n0, m0 = steady(O, O.Z.GuideBook.books[0])
        print(string.format("   the dearest spread, a frame: %d instructions and %d measures; before %d and %d", n1, m1, n0, m0))
        check("the dearest spread takes less than half the work", n1 * 2 < n0, n1 .. " / " .. n0)
    end
    -- opened again: the pages stay
    local function reopen(W) W.Z.GuideBook.close(0); W.Z.Guide.open(0) end
    local pages = bk.pages
    local m = N.measured
    local again = instructions(N, function() reopen(N) end)
    check("opened again: the same pages, no word measured", bk.pages == pages and N.measured == m, N.measured - m)
    if O then
        local was = instructions(O, function() reopen(O) end)
        print(string.format("   opened again: %d instructions, %d before", again, was))
        check("... for a small part of the work", again * 3 < was, again .. " / " .. was)
        both("opened again", reopen)
    end
    -- what lays it out again
    local function drops(name, change)
        local was = bk.pages
        both(name, function(W) change(W); reopen(W) end)
        check(name .. ": laid out again", bk.pages ~= was)
    end
    drops("a word of a topic changed", function(W) for k, v in pairs(W.EN) do if k:find("^SurvivalGuide_.*_description$") then W.EN[k] = v .. " More."; end end end)
    drops("large text", function(W) W.Z.applyTheme("dark", "orange", "large") end)
    drops("the text at 1.75", function(W) W.Z.Scale._root = 1.75; W.screen.w, W.screen.h = 3840, 2160 end)
    drops("a key bound anew", function(W) W.key = 60; W.env.getKeyName = function(c) return "Key " .. tostring(c) end end)
    drops("a controller", function(W) W.Z.Guide.onPad = function() return true end end)
    drops("the controller's pictures", function(W) W.style = "PlayStation"; W.Z.Settings = W.Z.Settings or {}; W.Z.Settings.glyphKey = function() return "ps" end end)
    drops("a rule's numbers changed", function(W)
        W.bonus = "!"
    end)
    -- the spoilers shown: the page is drawn again, the bar's place given up
    local hidden
    for i, p in ipairs(bk.pages) do if p.rules and p.rules.spoiler then hidden = hidden or i end end
    check("a page behind its spoiler bar", hidden ~= nil)
    if hidden then
        bk.spread = math.floor((hidden + 1) / 2)
        N.frame(bk); N.frame(bk)
        check("a spoiler's bar can be pressed on every frame", bk._spoilRects and #bk._spoilRects >= 1)
        both("the spoilers shown", function(W)
            local b = W.Z.GuideBook.books[0]
            for _, p in ipairs(b.pages) do if p.rules and p.rules.spoiler then W.Z.Guide.spoil[W.Z.Guide.spoilKey(p.topic, p.ri or 1)] = true end end
        end)
        bk.spread = math.floor((hidden + 1) / 2)
        N.frame(bk)
        check("... and no bar is left", not bk._spoilRects or #bk._spoilRects == 0)
        both("opened again they hide", reopen)
    end
    -- the fonts still loading: nothing kept
    N.Z.Text._fontsSettled = false
    bk.spread = 4
    N.frame(bk)
    m = N.measured
    N.frame(bk)
    check("while the fonts load the words are measured fresh", N.measured > m)
    N.Z.Text._fontsSettled = true
    -- the book through the game's text layer
    worlds = {}
    for ver in pairs(VERSIONS) do worlds[ver] = guideWorld(ver, { layer = true }) end
    N, O = worlds.new, worlds.old
    both("through the game's text layer", open)
    check("the layer has the words", #N.nodes > 0 or not O, #N.nodes)
end)

section("WINDOW", function()
    local worlds = {}
    for ver in pairs(VERSIONS) do
        local W = guideWorld(ver)
        W.Z.Settings = W.Z.Settings or {}
        worlds[ver] = W
    end
    local N, O = worlds.new, worlds.old
    local function win(W) return W.win end
    for _, W in pairs(worlds) do
        W.win = W.env.ZeD_GuideWindow:new(0)
        W.win:initialise()
        W.win.sections, W.win.byId, W.win.flat = W.Z.Guide.readTopicList(false)
        W.win._joyRead = false
        W.win.sel = W.win.flat[1].id
        W.win:setVisible(true)
        W.frame(W.win)
    end
    check("nothing went wrong on the way", #N.logs == 0, N.logs[1])
    local function rowsSay(w)
        local s = {}
        for _, r in ipairs(w._g.rows) do s[#s + 1] = table.concat({ r.id, r.x, r.y, r.w, r.h, tostring(r.count), tostring(r.folded), tostring(r.chapter) }, " ") end
        return table.concat(s, "\n")
    end
    local function both(name, step)
        for _, W in pairs(worlds) do step(W, W.win) end
        if not O then for _ = 1, 3 do N.frame(N.win) end return end
        local bad
        for _ = 1, 3 do
            local a, b = N.frame(N.win), O.frame(O.win)
            if a ~= b and not bad then bad = firstDiff(a, b) end
            a, b = rowsSay(N.win), rowsSay(O.win)
            if a ~= b and not bad then bad = "rows " .. firstDiff(a, b) end
            if N.win.listScroll ~= O.win.listScroll or N.win.scroll ~= O.win.scroll then bad = bad or "a scroll" end
        end
        check(name .. ": draws what it drew", bad == nil, bad)
    end
    both("opened", noop)
    -- each topic
    local bad
    if O then
        for i, t in ipairs(N.win.flat) do
            N.win.sel, O.win.sel = t.id, t.id
            local a, b = N.frame(N.win), O.frame(O.win)
            if a ~= b then bad = bad or (t.title .. ": " .. firstDiff(a, b)) end
            a, b = N.frame(N.win), O.frame(O.win)
            if a ~= b then bad = bad or (t.title .. " again: " .. firstDiff(a, b)) end
        end
        check("every topic draws what it drew, on its first frame and the next", bad == nil, bad)
    end
    local W, w = N, N.win
    local items, rows
    local function hold() W.frame(w); items, rows = w._g.items, w._g.rows end
    hold(); W.frame(w)
    check("a still window keeps its lines and its rows", w._g.items == items and w._g.rows == rows)
    local function drops(name, what, step)
        hold()
        both(name, step)
        W.frame(w)
        if what == "topic" then check(name .. ": the topic is laid out again", w._g.items ~= items)
        elseif what == "list" then check(name .. ": the list is made again", w._g.rows ~= rows and w._g.items == items)
        else check(name .. ": both made again", w._g.rows ~= rows and w._g.items ~= items) end
    end
    drops("another topic", "topic", function(_, x) x.sel = x.flat[2].id end)
    drops("a Find", "list", function(_, x) x.find = "fo" end)
    drops("the Find cleared", "list", function(_, x) x.find = "" end)
    drops("a section folded", "list", function(_, x) x.closed[x.sections[1].id] = true end)
    drops("... and open again", "list", function(_, x) x.closed[x.sections[1].id] = nil end)
    drops("large text", "both", function(V) V.Z.applyTheme("dark", "orange", "large") end)
    drops("the light theme", "topic", function(V) V.Z.applyTheme("light", "orange", "large") end)
    drops("a narrower screen", "topic", function(V) V.screen.w = 560 end)
    drops("the topics read again", "both", function(V, x) x.sections, x.byId, x.flat = V.Z.Guide.readTopicList(false) end)
    drops("a controller picked up", "both", function(V) V.env.JoypadState.players[1] = {} end)
    drops("the controller's pictures", "topic", function(V) V.Z.Settings.glyphKey = function() return "ps" end end)
    drops("the controller put down", "both", function(V) V.env.JoypadState.players[1] = nil end)
    -- the scroll moves the same rows
    hold()
    both("the list scrolled", function(_, x) x.listScroll = 60 end)
    check("the list scrolled: the same rows moved", w._g.rows == rows and w.listScroll == 60, w.listScroll)
    both("scrolled past the end", function(_, x) x.listScroll = 99999 end)
    local long
    for _, t in ipairs(w.flat) do
        w.sel = t.id
        N.frame(w)
        if (w._maxS or 0) > 30 then long = long or t.id end
    end
    check("a topic longer than its place", long ~= nil)
    both("the long topic", function(_, x) x.sel = long end)
    hold()
    local offY = w._g.textOffY
    both("the topic scrolled", function(_, x) x.scroll = 30 end)
    check("... it moved and its lines are kept", w._g.items == items and w.scroll == 30 and w._g.textOffY == offY - 30, w.scroll)
    both("the topic scrolled past its end", function(_, x) x.scroll = 99999 end)
    -- a topic with a hidden table
    local hid
    for _, t in ipairs(w.flat) do
        for i, tb in ipairs(N.Z.Guide.rulesList(t) or {}) do if N.Z.Guide.spoilHidden(t, i, tb) then hid = hid or t.id end end
    end
    check("a topic with a hidden table", hid ~= nil)
    if hid then
        both("a hidden table", function(_, x) x.sel = hid end)
        drops("its numbers shown", "topic", function(V, x) V.Z.Guide.showSpoilers(x.byId[hid]) end)
    end
    if O then
        local most, was = 0, 0
        for _, t in ipairs(w.flat) do
            w.sel, O.win.sel = t.id, t.id
            N.frame(w); O.frame(O.win)
            most = math.max(most, instructions(N, function() N.frame(w) end))
            was = math.max(was, instructions(O, function() O.frame(O.win) end))
        end
        print(string.format("   the dearest topic, a frame: %d instructions, %d before", most, was))
        check("the dearest topic takes less than two thirds of the work", most * 3 < was * 2, most .. " / " .. was)
    end
end)

-- ===========================================================================
section("STAFF", function()
    -- a stand-in for all a file only names as it loads: any field is another, any call gives another
    local function loose()
        local t = {}
        return setmetatable(t, { __index = function(_, k) local v = loose(); rawset(t, k, v); return v end, __call = function() return loose() end })
    end
    local CLIENTS = { "Admin", "AdminUsers", "AdminZones" }
    local function world(ver)
        local C = counter()
        local W = { now = 5000000, users = {}, zones = {}, houses = {}, facs = {}, caps = {}, items = {}, C = C }
        local role = { getName = function() return "admin" end, getPosition = function() return 3 end,
                       hasCapability = function(_, c) C.hit("cap"); return W.caps[c] ~= false end, hasAdminTool = function() return true end }
        W.p = { getRole = function() return role end, getPlayerNum = function() return 0 end, getUsername = function() return "Me" end, checkZonesInterception = function() return false end,
                getX = function() return 5 end, getY = function() return 5 end, isSeeNonPvpZone = function() return false end }
        local ZeD = { T = setmetatable({ px = function(n) return n end, buttonH = 20, sp = { scrollbarW = 12 } }, { __index = function(_, k) return k end }),
                      tr = function(k, ...) C.hit("tr"); local a = { k }; for i = 1, select("#", ...) do a[#a + 1] = tostring((select(i, ...))) end return table.concat(a, ":") end,
                      logOnce = function(k, e) error(k .. ": " .. tostring(e)) end, uiSound = noop, Text = { wordsEpoch = function() return W.ep or 1 end },
                      TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #s * 6 end } }
        W.ZeD = ZeD
        local env = newEnv({ ZeD = ZeD, getTimestampMs = function() return W.now end, getTimestamp = function() return math.floor(W.now / 1000) end, isClient = function() return true end, isServer = function() return false end,
            getPlayer = function() return W.p end, getText = function(k) return k end, getTextOrNull = function(k) return k end, Capability = setmetatable({}, { __index = function(_, k) return k end }),
            getSteamModeActive = function() return false end, requestUsers = noop, requestRoles = noop, getBannedIPs = noop, getRoles = function() return list({}) end, isMouseButtonDown = function() return false end,
            getUsers = function() C.hit("getUsers"); return list(W.users) end, getAllItems = function() C.hit("getAllItems"); return list(W.items) end,
            NonPvpZone = { getAllZones = function() C.hit("zones"); return list(W.zones) end, addNonPvpZone = noop, removeNonPvpZone = function(t) for i, z in ipairs(W.zones) do if z:getTitle() == t then table.remove(W.zones, i); return end end end },
            SafeHouse = { getSafehouseList = function() C.hit("houses"); return list(W.houses) end }, Faction = { getFactions = function() return list(W.facs) end },
            getPlayerFromUsername = function() return W.p end, addAreaHighlight = noop, Events = loose(), triggerEvent = noop })
        W.env = env
        load(ver, SHARED .. "ZeD_TicketProto.lua", env)
        load(ver, SHARED .. "ZeD_AdminProto.lua", env)
        load("new", CLIENT .. "ZeD_ModOrder.lua", env)
        ZeD.ServerPart, ZeD.ServerLink, ZeD.Tickets = loose(), loose(), loose()
        ZeD.TicketCards = { _D = loose(), _B = loose(), kinds = {}, items = {}, bind = noop, queueWatch = noop, padWords = noop, beginList = noop, endList = noop, tabLabel = function(s) return s end, itemStops = noop }
        ZeD.TicketCards._D.footLine = function() return 0, nil end
        ZeD.AdminCards = { _F = loose(), homeItems = function(L) L[#L + 1] = { k = "line", text = "home" } end, frame = noop, homeHelp = noop, drawYou = noop }
        ZeD.AdminTools, ZeD.ClaimCards, ZeD.StatsCards = loose(), loose(), loose()
        ZeD.MapsTab = { addExtension = noop }
        ZeD.StepAside = { ownerOfFn = noop }
        ZeD.Molecules = { buttonW = function(s) C.hit("buttonW"); return #s * 6 + 20 end, getTabHeaderH = function() return 30 end, drawTabHeader = noop, drawSectionHeader = noop, drawEmptyLine = noop, drawButton = noop }
        ZeD.Atoms = { drawTextRight = noop }
        env.ZeD_WorldWindow = { addTab = noop }
        env.ZeD_ScrollbarState = { new = function() return { scrollPos = 0, setBarSize = noop, setScrollPos = noop, draw = noop, width = 12 } end }
        load(ver, CLIENT .. "ZeD_Admin.lua", env)
        ZeD.Admin.live = function() return false end
        load(ver, CLIENT .. "ZeD_AdminUsers.lua", env)
        load(ver, CLIENT .. "ZeD_AdminZones.lua", env)
        ZeD.AdminUsers.homeRow = function(L) L[#L + 1] = { k = "line", text = "users" } end
        load(ver, CLIENT .. "AdminTab.lua", env)
        return W
    end
    local worlds = {}
    for ver in pairs(VERSIONS) do worlds[ver] = world(ver) end
    local N, O = worlds.new, worlds.old
    local function each(f) for _, W in pairs(worlds) do f(W) end end

    -- THE USERS LIST
    local seed = 7
    local function rnd(n) seed = (seed * 1103 + 12345) % 65536; return seed % n end
    local function user(name, on, o)
        o = o or {}
        local C = o.C
        local function g(v) return function() C.hit("user"); if o.throws and v == o.throws then error("no such field") end return v end end
        return { getUsername = g(name), isOnline = g(on), getRole = g(o.role and { getName = function() return o.role end, getPosition = function() return 2 end } or nil), getLastConnection = g(o.last), getWarningPoints = g(o.warn),
            getSuspicionPoints = g(1), getKicks = g(2), getSteamid = g("765"), getIpBanned = g(o.ip), getSteamIdBanned = g(nil), isInWhitelist = g(true), getAuthTypeName = g("pw"), getPing = g(o.ping), isConnectedDirectly = g(o.throws or false) }
    end
    local plain = {}
    for i = 1, 400 do plain[i] = { "User" .. string.char(65 + rnd(26)) .. (i * 7919 % 1000) .. "x" .. i, rnd(5) == 0, { role = (i % 3 > 0) and "player" or nil, last = (i % 2 == 0) and "Dec 1" or nil, warn = (i % 4 == 0) and 3 or nil, ping = i, ip = (i % 9 == 0) and "1.2.3.4" or nil, throws = (i == 50) and "boom" or nil } } end
    each(function(W) for i, u in ipairs(plain) do local o = {}; for k, v in pairs(u[3]) do o[k] = v end; o.C = W.C; W.users[i] = user(u[1], u[2], o) end end)
    local FIELDS = { "user", "on", "role", "pos", "last", "warn", "susp", "kicks", "sid", "ipBan", "sidBan", "white", "auth", "ping", "direct" }
    local function rowsSay(rows, fields)
        local out = {}
        for _, r in ipairs(rows) do local a = {}; for i, f in ipairs(fields) do a[i] = tostring(r[f]) end; out[#out + 1] = table.concat(a, ",") end
        return table.concat(out, "\n")
    end
    each(function(W) W.ZeD.AdminUsers._U.read(); W.ZeD.Admin.refreshRows() end)
    local U = N.ZeD.AdminUsers._U
    check("every account is read, the one that throws too", #U.rows == 400, #U.rows)
    if O then
        check("the accounts, their fields and their order as before", rowsSay(U.rows, FIELDS) == rowsSay(O.ZeD.AdminUsers._U.rows, FIELDS), firstDiff(rowsSay(U.rows, FIELDS), rowsSay(O.ZeD.AdminUsers._U.rows, FIELDS)))
        local f2 = { "user", "on", "role", "warn", "kicks", "ipBan" }
        check("the Players rows as before", #N.ZeD.Admin.rows == 400 and rowsSay(N.ZeD.Admin.rows, f2) == rowsSay(O.ZeD.Admin.rows, f2))
        for _, q in ipairs({ "", "usera", "PLAYER", "1.2.3", "zzz" }) do
            check("a Find for '" .. q .. "' as before", rowsSay(U.find(q), FIELDS) == rowsSay(O.ZeD.AdminUsers._U.find(q), FIELDS) and rowsSay(N.ZeD.Admin.findRows(q), f2) == rowsSay(O.ZeD.Admin.findRows(q), f2))
        end
        local function cost(W) W.quiet = nil; return instructions(W, function() W.ZeD.AdminUsers._U.read() end) end
        print(string.format("   400 accounts read: %d instructions, %d before", cost(N), cost(O)))
    end
    -- how often
    local function reads(W, ms)
        W.C.reset()
        for _ = 1, ms / 100 do W.now = W.now + 100; W.ZeD.AdminUsers._U.watch() end
        return W.C.by.getUsers or 0
    end
    -- the Admin tab's own list, by the same pace
    local function tabReads(ms)
        N.C.reset()
        for _ = 1, ms / 100 do N.now = N.now + 100; N.ZeD.Admin.watch() end
        return N.C.by.getUsers or 0
    end
    check("the Admin tab just opened reads a long list each second", tabReads(4900) == 5, N.C.by.getUsers)
    tabReads(3000)
    check("... then each three", tabReads(9000) == 3, N.C.by.getUsers)
    N.env.SendCommandToServer, N.env.banUnbanUserAction = noop, noop
    for act, f in pairs({ ban = function(A) A.ban("UserA", "x", "perm") end, unban = function(A) A.unban({ user = "UserA" }) end }) do
        tabReads(9000)
        f(N.ZeD.Admin)
        N.ZeD.Admin.watch()
        check("after a " .. act .. " it is each second again", tabReads(4000) >= 3, N.C.by.getUsers)
    end
    tabReads(9000)
    N.now = N.now + 5000
    check("the tab opened again: each second", tabReads(4900) == 5, N.C.by.getUsers)
    N.ZeD.Admin.watch = noop
    U.readAt = nil
    check("a long list just opened is read each second", reads(N, 4900) == 5, N.C.by.getUsers)
    reads(N, 3000)
    check("... then each three", reads(N, 9000) == 3, N.C.by.getUsers)
    U.readAt = nil
    N.now = N.now + 100
    U.watch()
    check("after an act it is each second again", reads(N, 4000) == 4, N.C.by.getUsers)
    for i = #N.users, 21, -1 do N.users[i] = nil end
    reads(N, 9000)
    check("a short list each second always", reads(N, 9000) == 9, N.C.by.getUsers)

    -- THE ITEMS A STAFF MEMBER MAY SPAWN
    each(function(W)
        for i = 1, 600 do
            local name = "Thing " .. (i * 7919 % 601)
            W.items[i] = { getObsolete = function() return i % 50 == 0 end, isHidden = function() return i % 77 == 0 end, getDisplayName = function() return name end, getFullName = function() return "Base.T" .. i end,
                getDisplayCategory = function() return (i % 3 > 0) and ("Cat" .. i % 3) or nil end }
        end
    end)
    if O then
        for _, q in ipairs({ "", "thing 5", "BASE.T44", "cat2", "nothing" }) do
            local a, b = rowsSay(N.ZeD.Admin.findItems(q), { "name", "full", "cat" }), rowsSay(O.ZeD.Admin.findItems(q), { "name", "full", "cat" })
            check("items found for '" .. q .. "' as before", a == b, a ~= b and firstDiff(a, b) or nil)
        end
    end

    -- THE ZONES CARD
    local Z = N.ZeD.AdminZones._Z
    local function zone(t, x) return { getTitle = function() return t end, getX = function() return x end, getY = function() return x end, getX2 = function() return x + 9 end, getY2 = function() return x + 9 end, getSize = function() return 40 end } end
    local function house(t, o, x) return { getTitle = function() N.C.hit("title"); return t end, getOwner = function() return o end, getX = function() return x end, getY = function() return x end, getW = function() return 10 end, getH = function() return 10 end } end
    N.zones = { zone("Market", 100), zone("Church", 200) }
    for i = 1, 30 do N.houses[i] = house("House " .. i, "Owner" .. i, i * 50) end
    N.C.reset()
    for _ = 1, 60 do Z.titleTaken("safe", "x"); Z.overlapsSafe({ x1 = 1, y1 = 1, x2 = 2, y2 = 2 }); Z.zones(); N.now = N.now + 8 end
    check("sixty frames of adding a zone read the two lists once", N.C.by.zones == 1 and N.C.by.houses == 1, tostring(N.C.by.zones) .. "/" .. tostring(N.C.by.houses))
    check("the answers hold", Z.titleTaken("safe", "House 3") and not Z.titleTaken("safe", "House 99") and Z.titleTaken("nonpvp", "Church") and Z.overlapsSafe({ x1 = 55, y1 = 55, x2 = 56, y2 = 56 }) and not Z.overlapsSafe({ x1 = 1, y1 = 1, x2 = 9, y2 = 9 }))
    N.zones[3] = zone("Mall", 300)
    check("a zone another staff member adds is not seen for the moment", not Z.titleTaken("nonpvp", "Mall"))
    N.now = N.now + 1000
    check("... and is within the second", Z.titleTaken("nonpvp", "Mall"))
    N.zones[4] = zone("Dock", 400)
    Z.stale()
    check("dropped (an add, a remove, the Add button): read at once", Z.titleTaken("nonpvp", "Dock"))
    -- the card's own moments: its tick, the Add button's press, a remove
    local D, F, asked, shut = N.ZeD.TicketCards._D, N.ZeD.AdminCards._F, nil, 0
    D.btn = function(id, _, run) return { id = id, run = run } end
    D.flash = function(_, s) asked = s end
    F.text = function(_, id) return id == "zname" and "Quay" or "Owner1" end
    N.env.NonPvpZone.addNonPvpZone = function(t) shut = shut + 1; N.zones[#N.zones + 1] = zone(t, 600) end
    local card = { readAt = N.now - 500 }
    N.now = N.now + 1000
    Z.zones()
    N.zones[5] = zone("Pier", 500)
    N.now = N.now + 500
    N.ZeD.TicketCards.kinds.zones.tick({}, {}, {}, card)
    check("the card's tick reads the lists as they are", card.sig and card.sig:find("Pier", 1, true) ~= nil, card.sig)
    card.add, card.area = "nonpvp", { x1 = 900, y1 = 900, x2 = 920, y2 = 920 }
    local add = N.ZeD.AdminZones._P.addBtn({}, {}, {}, card)
    N.zones[6] = zone("Quay", 600)
    add.run({})
    check("a name taken since the last read stops the press", shut == 0 and asked == "IGUI_PvpZone_ZoneAlreadyExistTitle", asked)
    N.zones[6] = nil
    add.run({})
    check("a free one goes in and is in the list at once", shut == 1 and Z.titleTaken("nonpvp", "Quay"), shut)
    local t = { confirm = { title = "Quay" } }
    N.ZeD.TicketCards.kinds.zones.foot({}, {}, t, card).main[2].run({})
    check("one removed is out of it at once", not Z.titleTaken("nonpvp", "Quay"))
    Z.qaZones = {}
    check("QA's own zones still win", not Z.titleTaken("nonpvp", "Dock"))
    Z.qaZones = nil

    -- THE ADMIN TAB
    each(function(W)
        W.users = {}
        W.houses, W.facs = {}, {}
        for i = 1, 5 do W.houses[i] = { getTitle = function() W.C.hit("title"); return W.renamed or (i % 2 == 0 and "House " .. i or "") end, getOwner = function() return "Owner" .. i end } end
        for i = 1, 3 do W.facs[i] = { getName = function() W.C.hit("title"); return "Faction " .. i end, getOwner = function() return "Head" .. i end } end
        W.win = { _playerObj = W.p, playerNum = 0 }
        W.panel = setmetatable({}, { __index = function(_, k) if k:find("^get") then return function() return 0 end end return noop end })
        W.ZeD.Admin.watch = noop
    end)
    local function say(W)
        W.ZeD.AdminTab.render(W.panel, W.win, 0, 0, 300, 2000)
        local out = {}
        for _, it in ipairs(W.win._adminTab.items) do
            out[#out + 1] = table.concat({ it.k, tostring(it.text), tostring(it.count), tostring(it.sub), tostring(it.on), tostring(it.right), tostring(it.y), tostring(it.h) }, "|")
            for _, b in ipairs(it.list or {}) do out[#out + 1] = "  " .. table.concat({ b.id, b.text, tostring(b.help), tostring(b.disabled), tostring(b.dx), tostring(b.dy) }, "|") end
        end
        return table.concat(out, "\n")
    end
    local function both(name, rebuilt, step)
        each(function(W) W.now = W.now + 8 end)
        local t0 = N.win._adminTab and N.win._adminTab.tail
        N.C.reset()
        each(step)
        local a = say(N)
        if O then local b = say(O); check(name .. ": the rows as before", a == b, a ~= b and firstDiff(a, b) or nil) end
        local again = N.win._adminTab.tail ~= t0
        check(name .. (rebuilt and ": read again" or ": kept"), again == rebuilt)
        check(name .. ": the tab's own rows are there", #a > 200)
    end
    both("the Admin tab", true, noop)
    both("the next frame", false, noop)
    check("... no title asked", not N.C.by.title, N.C.by.title)
    both("a safehouse picked", true, function(W) local st = W.win._adminTab; st.house = W.houses[2] end)
    both("a faction picked", true, function(W) local st = W.win._adminTab; st.faction = W.facs[1] end)
    both("a safehouse gone", true, function(W) table.remove(W.houses, 1) end)
    both("a faction gone", true, function(W) table.remove(W.facs, 3) end)
    both("the admin model changed", true, function(W) W.ZeD.Admin.bump() end)
    both("the role may not see safehouses now", true, function(W) W.caps.CanSetupSafehouses = false end)
    both("... nor factions", true, function(W) W.caps.FactionCheat = false end)
    both("both again", true, function(W) W.caps = {} end)
    both("other words", true, function(W) W.ep = 9 end)
    each(function(W) W.renamed = "New name"; W.now = W.now + 1000 end)
    both("a safehouse renamed shows within the second", true, noop)
    check("... with its name", N.win._adminTab.tail.items[2].text == "New name", N.win._adminTab.tail.items[2].text)

    -- THE EXTRAS: the same answers
    local envs = {}
    for ver in pairs(VERSIONS) do
        local env = newEnv({ ZeD = {}, Events = loose() })
        load(ver, SHARED .. "ZeD_TicketProto.lua", env)
        load(ver, SHARED .. "ZeD_ExtrasProto.lua", env)
        envs[ver] = env.ZeD
    end
    local Ex; for _, v in pairs(envs.new) do if type(v) == "table" and v.defaults then Ex = v end end
    local bad
    for g, fields in pairs(Ex.defaults()) do
        for k, v in pairs(fields) do
            local a, b = Ex.defaults(), Ex.defaults()
            if not Ex.same(a, b) then bad = "same" end
            if type(v) == "boolean" then b[g][k] = not v else b[g][k] = v + 1 end
            if Ex.same(a, b) then bad = g .. "." .. k end
        end
    end
    check("two sets of extras differ by any one field", bad == nil, bad)

    -- THE SERVER'S TWO FAILURE LINES, one a minute
    for _, f in ipairs({ { "ZeD_ServerAdmin.lua", "OnTickEvenPaused", "adminTick" }, { "ZeD_ServerExtras.lua", "OnClientCommand", "cmdWatch" } }) do
        local src = readFile(ROOT .. SERVER .. f[1]):gsub("\r\n", "\n")
        local at = src:find((f[1]:find("Admin")) and "if Srv.adminHooked == nil then" or "function F.armWatch()", 1, true)
        local cut = src:sub(at, (src:find("\nend\n", at, true)) + 4)
        local now, lines, tick = 1000, 0, nil
        local Srv = { action = function(_, _, _, _, e) lines = lines + 1; if type(e) ~= "string" then error("not words") end end }
        Srv.adminTick = function() error("standing fault") end
        Srv.X = { cmdWatch = Srv.adminTick }
        local ev = setmetatable({}, { __index = function(_, k) return { Add = function(fn) if k == f[2] then tick = fn end end } end })
        local env = newEnv({ Srv = Srv, ZeD = { Srv = Srv }, F = {}, Tk = { SYS = "sys" }, Events = ev, print = noop, getTimestamp = function() return now end })
        local fn = assert(loadstring(cut)); setfenv(fn, env); fn()
        if env.F.armWatch then env.F.armWatch() end
        for _ = 1, 59 do tick(); now = now + 1 end
        check(f[1] .. ": the first failure writes a line, the rest of the minute none", lines == 1, lines)
        for _ = 1, 121 do tick(); now = now + 1 end
        check(f[1] .. ": then one a minute", lines == 3 or lines == 4, lines)
    end
end)

-- ===========================================================================
--@@NEXT
-- ===========================================================================
print(string.format("speed_guide_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
