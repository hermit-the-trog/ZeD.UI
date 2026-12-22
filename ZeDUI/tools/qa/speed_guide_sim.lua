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
--@@NEXT
-- ===========================================================================
print(string.format("speed_guide_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
