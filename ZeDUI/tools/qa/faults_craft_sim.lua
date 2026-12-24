-- ZeDUI/tools/qa/faults_craft_sim.lua  (Dec 22 2026, Build; QA's fault hunt, the Craft, Build, Cooking and Temperature
-- tabs' files): each fault shown on the files as they were and gone in the ones here, with the ordinary case beside it
-- still working. The real files over a stub world, no game running. The files as they were are read from ../base or the
-- folder in ZED_BASE; without them those checks are left out and said so. A click is pressed on one frame and let go
-- on a later one.
--   BUILD   a wall or stairs built from a crate: the materials' moves are kept, the build is counted (c03-B1)
--   COOK    the pot chosen stays chosen (c04-B2); a saved dish in the same bowl shows its own rows (c04-B1)
--   CLOCK   the minutes left forget the last heat's (c04-B3, the clock's half)
--   PAD     Down and Up walk every stop of the recipe card (c05-B1), and the alternatives past the fold (c05-B5)
--   NARROW  the half card: the wheel scrolls the card (c05-B3), the alternatives are drawn and chosen, by the mouse and
--           the controller, and take no press meant for the band under them (c05-B4)
--   PIN     a right-click on the band pins nothing (c05-B2)
--   LEARN   the Journal's card is as long as it is drawn (c05-B6)
--   SLOTS   two slots of one name
--   WARM    the Temperature tab's cells end above the block under them (c20-B1)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_craft_sim.lua
-- It prints FAIL lines and a last line "faults_craft_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_craft_sim%.lua$", "")
local BASE = os.getenv("ZED_BASE") or (ROOT .. "../base/")
if not string.find(BASE, "[/\\]$") then BASE = BASE .. "/" end
local LUA = "42/media/lua/client/ZeD/"
do
    local f = io.open(BASE .. LUA .. "CraftingCore.lua", "rb")
    if f then f:close() else BASE = nil end
end
if not BASE then print("(no copy of the old files: the checks that show each fault on them are left out)") end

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
-- fn(root) on the old files, then the new: faulty(answer) holds on the first and good(answer) on the second
local function both(name, fn, faulty, good)
    if BASE then
        local ok, r = pcall(fn, BASE)
        check(name .. ": the old file", ok and faulty(r), r);
    end
    local ok, r = pcall(fn, ROOT)
    check(name, ok and good(r), r)
end
local function is(v) return function(r) return r == v end end
local function read(p)
    local f = assert(io.open(p, "rb"), p)
    local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to)
    local a = assert(string.find(src, from, 1, true), "not found: " .. from)
    local _, b = string.find(src, to, a, true)
    return string.sub(src, a, assert(b)) .. "\n"
end
local function load(root, file)
    local ok, err = pcall(dofile, root .. LUA .. file)
    if not ok then error(file .. ": " .. tostring(err), 0) end
end

-- ---------------------------------------------------------------------------
-- the stub world
-- ---------------------------------------------------------------------------
local CLOCK = 100000
getTimestampMs = function() return CLOCK end
require = function() return nil end
Events = setmetatable({}, { __index = function(t, k) local e = { Add = noop, Remove = noop }; rawset(t, k, e); return e end })
local function list(t)
    return { size = function() return #t end, get = function(_, i) return t[i + 1] end, add = function(_, x) t[#t + 1] = x end,
             contains = function(_, x) for _, v in ipairs(t) do if v == x then return true end end return false end }
end
ArrayList = { new = function() return list({}) end }
getText = function(k) return k end
getTextOrNull = function() return nil end
isClient = function() return false end
instanceof = function(o, cls) return type(o) == "table" and o._cls == cls end
getTexture = function(p) return p end
CharacterTrait = {}

local MX, MY = -1, -1
local ALTS = {}          -- the alternatives drawn this frame
local PANEL = setmetatable({ getMouseX = function() return MX end, getMouseY = function() return MY end },
    { __index = function(_, k) if string.sub(k, 1, 1) ~= "_" then return noop end end })
local INK = { r = 1, g = 1, b = 1, a = 1 }
local TT = setmetatable({ px = function(v) return v end, scale = 1, fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF5 = 5,
    fontF1H = 10, fontF2H = 14, fontF3H = 12, buttonH = 20, inputH = 20, stripH = 26, sortBarH = 24, selectionA = 0.3, disabledAlpha = 0.4,
    borderW = 1, line = function(v) return v end, sp = { scrollbarW = 10, catHdrH = 20, sm = 8, xs = 4, afterLine = 6 } },
    { __index = function() return INK end })
local TM = { MeasureStringX = function(_, _, s) return 6 * #tostring(s) end, getFontHeight = function() return 14 end }
local function zero() return 0 end
local ATOMS = setmetatable({
    mouseIn = function(_, x, y, w, h) return MX >= x and MX < x + w and MY >= y and MY < y + h end,
    wrapText = function(s) return { s } end, truncateText = function(s) return s end, drawBadge = function() return 10 end,
}, { __index = function() return zero end })
local MOLS = setmetatable({
    drawBand = function() return 0, { buttons = {} } end, drawQtyStepper = function() return 0, {} end,
    drawAltRow = function(_, _, _, _, alt) ALTS[#ALTS + 1] = alt.fullType end,
    drawSortMenuList = function(_, x, y, modes)
        local zs = {}
        for i, m in ipairs(modes) do zs[i] = { id = m.id, x = x, y = y + (i - 1) * 20, w = 200, h = 20, disabled = m.disabled } end
        return 200, #modes * 20, zs
    end,
    drawAltBackStrip = function(_, x, y) return 20, { { id = "back", x = x, y = y, w = 60, h = 20 }, { id = "ownedOnly", x = x + 100, y = y, w = 60, h = 20 } } end,
    bandH = function() return 30 end, buttonW = function() return 60 end, popupListH = function(n) return n * 20 end,
    getTabHeaderH = function() return 20 end, getTabPad = function() return 8 end, getTabPadTop = function() return 8 end,
}, { __index = function() return zero end })
local MODDATA = {}
local PLAYER = { getModData = function() return MODDATA end, getPlayerNum = function() return 0 end }
getSpecificPlayer = function() return PLAYER end
local SM = { FindItem = noop, getItem = noop, getAllCraftRecipes = function() return list({}) end }
getScriptManager = function() return SM end
ScriptManager = { instance = SM }
BaseCraftingLogic = { getFavouriteModDataString = function(n) return "fav:" .. n end }

local function scroller()
    return { scrollPos = 0, setScrollPos = function(s, v) s.scrollPos = math.max(0, math.min(1, v)) end, setBarSize = noop, draw = noop,
             hitY = function() return nil end, handleMouseWheel = function(s, d) s:setScrollPos(s.scrollPos + d * 0.05) end }
end
ZeD_ScrollbarState = { new = scroller }
local function freshZeD()
    ZeD = { tr = function(k) return k end, textCase = function(s) return s end, upper = string.upper, T = TT, TM = TM, Atoms = ATOMS,
            Molecules = MOLS, Focus = { mark = function() return true end }, Help = { set = noop }, uiSound = noop, partLabel = function(k) return k end,
            Text = { wordsEpoch = function() return 1 end },
            Popups = { opts = function(_, k) return { key = k } end, shownAt = noop }, Safe = { on = function() return false end } }
end

-- ---------------------------------------------------------------------------
section("BUILD: a wall or stairs from a crate")
-- ---------------------------------------------------------------------------
do
    local q = { queue = {} }
    ISTimedActionQueue = {
        getTimedActionQueue = function() return q end,
        add = function(a) q.queue[#q.queue + 1] = a end,
        clear = function() for i = #q.queue, 1, -1 do q.queue[i] = nil end end,   -- (the game's: the same table, wiped)
    }
    local BEGUN, STOPPED, SAID, GIVEN
    local function act(Type, o)
        o = o or {}; o.Type = Type; o.perform = function(self) self.done = true end
        if Type == "ISBuildAction" then o.start = function() BEGUN = BEGUN + 1 end; o.forceStop = function() STOPPED = STOPPED + 1 end end
        ISTimedActionQueue.add(o); return o
    end
    HaloTextHelper = { addBadText = function(_, s) SAID = s end }
    -- the game's walks (luautils.lua, ISBuildIsoEntity.lua): the one to a wall or stairs clears the queue unless told to keep it
    local WALKED, NOWAY
    luautils = {
        stringEnds = function(s, e) return string.sub(s, -#e) == e end,
        walkAdjWall = function(_, sq, north, keep)
            if not keep then ISTimedActionQueue.clear() end
            WALKED = "wall " .. sq .. " " .. tostring(north); act("ISWalkToTimedAction"); return true
        end,
        walkAdj = function(_, sq, keep, ex)
            if not keep then ISTimedActionQueue.clear() end
            WALKED = "adj " .. sq .. " not " .. table.concat(ex, "+"); act("ISWalkToTimedAction"); return true
        end,
        walkAdjSquares = function(_, sqs, _, keep)
            if not keep then ISTimedActionQueue.clear() end
            if NOWAY then return false end
            WALKED = "squares " .. table.concat(sqs, "+"); act("ISPathFindAction"); return true
        end,
    }
    local DRAG, NAME
    local CELL = { getGridSquare = function(_, x, y, z) return x .. "," .. y .. "," .. z end, setDrag = function(_, d) DRAG = d end,
                   getDrag = function() return DRAG end }
    getCell = function() return CELL end
    ISBuildIsoEntity = {}
    ISBuildIsoEntity.new = function(_, chr, info, _, _, logic)
        return setmetatable({ character = chr, objectInfo = info, buildPanelLogic = logic }, { __index = ISBuildIsoEntity })
    end
    function ISBuildIsoEntity:getOccupiedTiles(sq) return { sq } end
    function ISBuildIsoEntity:walkTo(x, y, z)
        local sq = CELL:getGridSquare(x, y, z)
        local ex, name = self:getOccupiedTiles(sq), self.objectInfo:getScript():getName()
        if luautils.stringEnds(name, "Stairs") and self.north then return luautils.walkAdj(self.character, CELL:getGridSquare(x + 2, y, z), false, ex)
        elseif luautils.stringEnds(name, "Stairs") then return luautils.walkAdj(self.character, CELL:getGridSquare(x, y + 2, z), false, ex) end
        if self.isWallLike then return luautils.walkAdjWall(self.character, sq, self.north) end
        return luautils.walkAdjSquares(self.character, ex, true, true)
    end
    function ISBuildIsoEntity:tryBuild(x, y, z)
        if ISBuildMenu.cheat or self:walkTo(x, y, z) then act("ISBuildAction") end
    end
    ISBuildMenu = { cheat = false }
    ISInventoryPaneContextMenu = { transferIfNeeded = function(_, it) act("ISInventoryTransferAction", { item = it }) end }
    -- (ROOM: how much more he can carry; WEIGHS: each thing of the pile; WHERE: the container the materials are in)
    local ROOM, WEIGHS, WHERE = 50, 1, nil
    local INV, CRATE, PACK = { isInCharacterInventory = function() return true end, hasRoomFor = function(_, _, w) return w <= ROOM end },
        { isInCharacterInventory = function() return false end }, { isInCharacterInventory = function() return true end }
    -- (FAR: a crate past the game's reach from where he builds; CAN: what is left covers the build; NEAR: no such crate)
    local FAR, CAN, NEAR = { isInCharacterInventory = function() return false end }, true, true
    local function item(n) return { n = n, getContainer = function() return WHERE or CRATE end, getUnequippedWeight = function() return WEIGHS end } end
    local ITEMS, KEEP
    BuildLogic = { new = function()
        return setmetatable({ canPerformCurrentRecipe = function(l) return l.asked ~= true or CAN end, getWallCoveringParams = noop,
            setContainers = function(l, c) GIVEN = c end,
            isContainersAccessible = function(l, c) l.asked = true; return c:get(0) ~= FAR end,
            getAllBuildableRecipes = function() return list({}) end,
            getSelectedBuildObject = function() return { getScript = function() return { getName = function() return NAME end } end } end,
            getRecipeData = function() return { getAllInputItems = function() return list(ITEMS) end, getAllPutBackInputItems = function() return list(KEEP) end } end,
        }, { __index = function() return noop end })
    end }
    local chr = { tooDarkToRead = noop, getPlayerNum = function() return 0 end, isBuildCheat = function() return false end, getInventory = function() return INV end,
                  getCurrentSquare = noop }
    local function start(root, name, o)
        o = o or {}
        NAME, DRAG, q.queue, WALKED, NOWAY = name, nil, {}, nil, o.noway
        BEGUN, STOPPED, SAID = 0, 0, nil
        ArrayList = { new = function() return list({}) end }
        ITEMS = { item("plank"), item("nail"), item("nail"), item("saw") }
        KEEP = { ITEMS[4] }
        ISBuildMenu.cheat = o.cheat or false
        freshZeD(); ZeD.BuildingTab = {}
        local src = read(root .. LUA .. "BuildingTab.lua")
        local up = cut(src, "local _active = {}", "\nfunction ZeD.BuildingTab.buildInProgress(pn)")
        up = string.gsub(up, "\nfunction ZeD%.BuildingTab%.buildInProgress%(pn%)\n$", "\n")
        local CC = {}
        local core, pieces = read(root .. LUA .. "CraftingCore.lua"), "local CC = ...\n"
        for _, n in ipairs({ "countOnDone", "sayRefused", "refusedWords", "outOfReach", "leaveFar" }) do
            if string.find(core, "function CC." .. n .. "(", 1, true) then pieces = pieces .. cut(core, "function CC." .. n .. "(", "\nend\n") end
        end
        assert(loadstring(pieces))(CC)
        local counted, back = 0, nil
        CC.craftContainers = function() return list(NEAR and { INV, CRATE } or { INV, CRATE, FAR }) end
        CC.incrementCraftCount = function() counted = counted + 1 end
        CC.returnCraftInputs = function(_, l) back = #l end
        local r = setmetatable({}, { __index = function() return noop end })
        local fn = assert(loadstring("local CC, _recipeByName, getTool = ...\n" .. up .. cut(src, "function ZeD.BuildingTab.buildInProgress(pn)", "\nend\n")
            .. cut(src, "function ZeD.BuildingTab.startBuild(win, state)", "\nend\n")))
        fn(CC, { Thing = { recipe = r } }, noop)
        ZeD.BuildingTab.startBuild({ _playerObj = chr }, { selected = "Thing" })
        local c = assert(DRAG, "no cursor")
        c.isWallLike, c.north = o.wall or false, o.north or false
        for _ = 1, o.busy or 0 do act("ISReadABook") end
        if o.theirs then act("ISBuildAction") end
        if o.earlier then CC.countOnDone(act("ISBuildAction"), chr, "Thing", "k") end
        c:tryBuild(10, 20, 0)
        local s = { moves = 0 }
        for i, a in ipairs(q.queue) do
            s[i] = a.Type
            if a.Type == "ISInventoryTransferAction" then s.moves = s.moves + 1 end
        end
        for _, a in ipairs(q.queue) do if a.Type == "ISBuildAction" and a.start then a:start() end end   -- (he is there)
        for _, a in ipairs(q.queue) do if a.Type == "ISBuildAction" then a:perform() end end
        s.text, s.counted, s.back, s.walked, s.last = table.concat(s, " "), counted, back, WALKED, s[#s]
        return s
    end
    local M4 = string.rep("ISInventoryTransferAction ", 4)
    both("a wall: the crate's materials are fetched, then the walk, then the build", function(r) return start(r, "WoodWall", { wall = true, north = true }).text end,
        is("ISWalkToTimedAction ISBuildAction"), is(M4 .. "ISWalkToTimedAction ISBuildAction"))
    both("  ... the build is counted", function(r) return start(r, "WoodWall", { wall = true }).counted end, is(0), is(1))
    both("  ... only the saw goes back after it", function(r) return start(r, "WoodWall", { wall = true }).back end, is(4), is(1))
    check("  ... the walk is the game's own", start(ROOT, "WoodWall", { wall = true, north = true }).walked == "wall 10,20,0 true")
    both("  ... what the player was doing is still given up for it", function(r)
        return string.find(start(r, "WoodWall", { wall = true, busy = 2 }).text, "ISReadABook", 1, true) == nil
    end, is(true), is(true))
    both("stairs: the materials are fetched", function(r) return start(r, "WoodStairs", { north = true }).moves end, is(0), is(4))
    for _, north in ipairs({ true, false }) do
        local was = BASE and start(BASE, "WoodStairs", { north = north }).walked or nil
        local s = start(ROOT, "WoodStairs", { north = north })
        check("  ... walked to as the game does, north " .. tostring(north), s.walked == (north and "adj 12,20,0 not 10,20,0" or "adj 10,22,0 not 10,20,0") and (not BASE or was == s.walked), s.walked)
        check("  ... and counted", s.counted == 1, s.counted)
    end
    -- (QA's read of the fixes: log stairs, 12 logs of 9.0 each, ended at the fifth; planks in the worn bag took 7 s each)
    WEIGHS = 13
    local far = start(ROOT, "WoodStairs", { north = true })
    check("stairs from a pile he cannot hold together: nothing picked up, and built from where it lies", far.moves == 0 and far.last == "ISBuildAction" and far.counted == 1, far.text)
    WEIGHS, WHERE = 1, PACK
    local worn = start(ROOT, "WoodWall", { wall = true })
    check("a wall from the bag he wears: used from the bag", worn.moves == 0 and worn.last == "ISBuildAction" and (worn.back or 0) == 0, worn.text .. " " .. tostring(worn.back))
    WHERE = nil
    -- (punch 356: the containers as he starts to build, without the ones the game would refuse the whole build for)
    NEAR = false
    start(ROOT, "WoodWall", { wall = true })
    check("a crate left out of reach on the way: the build does not count on it", GIVEN and GIVEN:size() == 2 and BEGUN == 1 and STOPPED == 0,
        GIVEN and GIVEN:size() .. " " .. BEGUN .. " " .. STOPPED)
    WEIGHS, CAN = 13, false
    start(ROOT, "WoodStairs", { north = true })
    check("a pile too heavy to pick up, too far from the stairs: not started, and he says so", BEGUN == 0 and STOPPED == 1 and SAID == "IGUI_CraftingWindow_Error_Inputs",
        BEGUN .. " " .. STOPPED .. " " .. tostring(SAID))
    start(ROOT, "WoodStairs", { north = true, cheat = true })
    check("  ... with the game's build cheat it is started", BEGUN == 1 and STOPPED == 0)
    WEIGHS, CAN, NEAR = 1, true, true
    local asWas = is(M4 .. "ISPathFindAction ISBuildAction 1 1 squares 10,20,0")
    both("a cross (no wall): as before", function(r) local s = start(r, "Cross"); return table.concat({ s.text, s.counted, s.back, s.walked }, " ") end, asWas, asWas)
    both("a cross while something else runs: that goes on, as before", function(r) return start(r, "Cross", { busy = 1 })[1] end, is("ISReadABook"), is("ISReadABook"))
    local s = start(ROOT, "Cross", { earlier = true })
    check("an earlier build still queued is counted once", s.counted == 2, s.counted)
    -- a build of the game's own, or another mod's, still queued: not this one
    local other = function(r) local s = start(r, "Cross", { theirs = true, busy = 1, noway = true }); return s.counted .. " " .. s.back end
    both("no way to the cross, another build queued: nothing counted, all put back", other, is("0 4"), is("0 4"))
    s = start(ROOT, "Cross", { theirs = true })
    check("another build queued and the cross placed: one counted", s.counted == 1 and s.back == 1, s.counted .. " " .. s.back)
    s = start(ROOT, "WoodWall", { wall = true, cheat = true, busy = 1 })
    check("with the game's build cheat nothing is cleared, as in the game", s[1] == "ISReadABook" and s.last == "ISBuildAction", s.text)
end

-- ---------------------------------------------------------------------------
section("COOK: the pot chosen, and a saved dish")
-- ---------------------------------------------------------------------------
do
    Perks = { Cooking = "Cooking" }
    ZeD_CharacterWindow = { addTab = noop }
    local function derive(b) local c = {}; c.__index = c; setmetatable(c, { __index = b }); c.derive = function(s) return derive(s) end; return c end
    ISBaseTimedAction = derive({}); ISAddItemInRecipe = derive(ISBaseTimedAction)
    ISTimedActionQueue = { getTimedActionQueue = function() return { queue = {}, indexOf = function() return -1 end } end }
    getPlayerInventory = function() return {} end
    getPlayerLoot = getPlayerInventory
    local function box(name)
        local c = { items = {} }
        c.getType = function() return name end
        c.getContainingItem = noop
        c.getItems = function() return list(c.items) end
        c.getItemsFromFullType = function(_, ft) local o = {}; for _, it in ipairs(c.items) do if it._ft == ft then o[#o + 1] = it end end return list(o) end
        return c
    end
    local IDS = 0
    local function put(c, ft, name, o)
        o = o or {}
        IDS = IDS + 1
        local id = IDS
        o.getID = function() return id end
        o._ft, o._cont, o._cls = ft, c, o.food and "Food" or "x"
        for _, k in ipairs({ "getTex", "isRotten", "isCooked", "isBurnt", "isFrozen", "isSpice", "isNoRecipes", "haveExtraItems", "getExtraItems", "getFluidContainer" }) do o[k] = noop end
        o.getFullType = function(s) return s._ft end
        o.getDisplayName = function() return name end
        o.getContainer = function(s) return s._cont end
        o.isFresh = function() return true end
        o.getFoodType = function() return "Vegetables" end
        c.items[#c.items + 1] = o
        return o
    end
    local function dish(all, un, pots, takes)
        for _, pot in ipairs(pots) do
            local r = {}
            r.getUntranslatedName = function() return un end
            r.getName, r.isHidden, r.getBaseItem = r.getUntranslatedName, function() return false end, function() return pot end
            r.getFullResultItem = function() return pot .. un end
            r.getMinimumWater, r.hasMinimumWater, r.getMaxItems = function() return 0 end, function() return true end, function() return 4 end
            r.isAllowFrozenItem, r.needToBeCooked = function() return false end, function() return true end
            r.isCookable, r.isResultItem = r.needToBeCooked, function(_, it) return it._ft == pot .. un end
            r.getItemsCanBeUse = function(_, _, _, conts)
                local l = {}
                for i = 0, conts:size() - 1 do for _, x in ipairs(conts:get(i).items) do if takes[x._ft] then l[#l + 1] = x end end end
                return list(l)
            end
            r.getPossibleItems = function() return list({}) end
            all[#all + 1] = r
        end
    end
    local function world(root, all)
        getEvolvedRecipes = function() return list(all) end
        local me, floor = box("none"), box("floor")
        ISInventoryPaneContextMenu = { getContainers = function() return list({ me, floor }) end, getRealEvolvedItemUse = function() return 5 end }
        local md = {}
        local chr = { getPlayerNum = function() return 0 end, getInventory = function() return me end, getPerkLevel = function() return 5 end,
                      getModData = function() return md end, getUsername = function() return "sim" end }
        freshZeD(); ZeD.CraftingCore = { PANE_W_SPLIT = 240 }
        load(root, "CookingTab.lua")
        local W = { me = me, floor = floor, chr = chr, md = md, win = { _playerObj = chr, playerNum = 0 }, CK = ZeD.CookingTab }
        function W.frame() CLOCK = CLOCK + 16; ZeD._nowMs = CLOCK; W.CK.render(PANEL, W.win, 0, 0, 480, 400) end
        function W.wait(ms) for _ = 1, math.ceil(ms / 16) do W.frame() end end
        function W.click(id)
            local z = W.win._cook.byId[id]
            if not z then error("no " .. id, 0) end
            local x, y = z.x + 2, z.y + 2
            W.frame(); W.frame()
            W.CK.onClick(W.win, x, y)
            W.frame()
        end
        function W.base()
            local s = W.win._cook
            local b = s.bases[s.dish][s.baseIdx]
            return b and b.item
        end
        return W
    end
    local function pots(root, after)
        local all = {}
        dish(all, "Stew", { "Base.Bucket", "Base.Pot", "Base.Can" }, { ["Base.Carrot"] = true })
        local W = world(root, all)
        W.bucket, W.pot = put(W.floor, "Base.Bucket", "Bucket"), put(W.floor, "Base.Pot", "Cooking Pot")
        put(W.floor, "Base.Carrot", "Carrot", { food = true })
        W.wait(100)
        assert(W.base() == W.bucket, "opens on the bucket")
        after(W)
        local b = W.base()
        return b == W.pot and "pot" or (b == W.bucket and "bucket" or "another")
    end
    local function pickPot(W) W.click("cook:base"); W.click("cook:pop:base:2"); assert(W.base() == W.pot, "picked") end
    local function pickUp(W) table.remove(W.floor.items, 2); W.me.items[1] = W.pot; W.pot._cont = W.me end
    both("the pot chosen, then picked up: still the pot", function(r) return pots(r, function(W) pickPot(W); pickUp(W); W.wait(1200) end) end,
        is("bucket"), is("pot"))
    both("  ... a third one that sorts before it comes in reach", function(r)
        return pots(r, function(W) pickPot(W); put(W.floor, "Base.Can", "A can"); W.wait(1200) end)
    end, is("bucket"), is("pot"))
    both("  ... the bucket carried off", function(r)
        return pots(r, function(W) pickPot(W); put(W.floor, "Base.Can", "Zinc can"); table.remove(W.floor.items, 1); W.wait(1200) end)
    end, is("another"), is("pot"))
    -- on a server a moved item comes back as another object with the same id (AddInventoryItemToContainerPacket)
    local function pickUpServer(W)
        local was = W.pot
        W.pot = {}
        for k, v in pairs(was) do W.pot[k] = v end
        table.remove(W.floor.items, 2)
        W.me.items[#W.me.items + 1] = W.pot; W.pot._cont = W.me
    end
    both("  ... picked up on a server, two other pots carried", function(r)
        return pots(r, function(W)
            pickPot(W); put(W.me, "Base.Can", "A can"); put(W.me, "Base.Can", "A tin"); pickUpServer(W); W.wait(1200)
        end)
    end, is("another"), is("pot"))
    check("the pot chosen, then out of reach: the first one", pots(ROOT, function(W)
        pickPot(W); table.remove(W.floor.items, 2); W.wait(1200); assert(W.win._cook.baseId == nil) end) == "bucket")
    -- a saved dish takes the pot of its own kind: that is a choice too
    local function savedPot(r, base, after)
        return pots(r, function(W)
            W.md[assert(string.match(read(r .. LUA .. "CookingTab.lua"), 'MD_KEY%s*=%s*"([^"]+)"'), "the saved dishes' key")] =
                { { dish = "Stew", base = base, items = { { ft = "Base.Carrot", name = "Carrot", base = "Carrot" } } } }
            W.click("cook:dish"); W.click("cook:pop:saved:1")
            assert(#W.win._cook.plan == 1, "loaded")
            after(W); W.wait(1200)
        end)
    end
    both("a saved dish made in the pot, then it is picked up: still the pot", function(r) return savedPot(r, "Base.Pot", pickUp) end, is("bucket"), is("pot"))
    both("a saved dish whose own kind of pot is not here: no choice, the first of the list, as before", function(r) return savedPot(r, "Base.Can", pickUp) end, is("pot"), is("pot"))
    both("none chosen: the first of the list, as before", function(r) return pots(r, function(W) pickUp(W); W.wait(1200) end) end, is("pot"), is("pot"))
    both("the pot chosen, nothing moved: the pot, as before", function(r) return pots(r, function(W) pickPot(W); W.wait(5000) end) end, is("pot"), is("pot"))

    -- one bowl, Fruit salad with an apple planned, then a saved Salad with a lettuce
    local function saved(root)
        local all = {}
        dish(all, "FruitSalad", { "Base.Bowl" }, { ["Base.Apple"] = true })
        dish(all, "Salad", { "Base.Bowl" }, { ["Base.Lettuce"] = true })
        local W = world(root, all)
        put(W.floor, "Base.Bowl", "Bowl")
        put(W.floor, "Base.Apple", "Apple", { food = true }); put(W.floor, "Base.Lettuce", "Lettuce", { food = true })
        W.wait(100)
        local s = W.win._cook
        local function rows() local o = {}; for i, g in ipairs(W.CK._test.ingredients(s, W.chr)) do o[i] = g.ft end return table.concat(o, " ") end
        if s.dish ~= "FruitSalad" then W.click("cook:dish"); W.click("cook:pop:dish:FruitSalad") end
        assert(rows() == "Base.Apple", rows())
        W.click("cook:ing:Base.Apple")
        assert(#s.plan == 1, "planned")
        W.md[assert(string.match(read(root .. LUA .. "CookingTab.lua"), 'MD_KEY%s*=%s*"([^"]+)"'), "the saved dishes' key")] =
            { { dish = "Salad", base = "Base.Bowl", items = { { ft = "Base.Lettuce", name = "Lettuce", base = "Lettuce" } } } }
        local at = s.scanAt
        while s.scanAt == at do W.frame() end   -- (a look just taken: the next is a second off)
        at = s.scanAt
        W.click("cook:dish"); W.click("cook:pop:saved:1")
        assert(s.dish == "Salad" and s.scanAt == at, "loaded within one look")
        return rows()
    end
    both("a saved dish made in the same bowl: its own rows at once", saved, is("Base.Apple"), is("Base.Lettuce"))
end

-- ---------------------------------------------------------------------------
section("CLOCK: the minutes left after the heat was off")
-- ---------------------------------------------------------------------------
do
    local MIN = 0
    getGameTime = function() return { getWorldAgeHours = function() return 100 + MIN / 60 end } end
    -- the clock is shown 28 minutes left, the heat goes off (told so), then a new heat of the same rate leaves 29:
    -- held at 28 by the last heat's word on the old file
    both("the first minutes shown are the new heat's own", function(root)
        freshZeD(); MIN = 0
        load(root, "CookClock.lua")
        local C, food, ct, m = ZeD.CookClock, { getID = function() return 7 end }, 0, nil
        local function minute(target)
            MIN = MIN + 1; ct = ct + 1
            m = C.minutesLeft(food, ct, target or (ct + 28), true)
        end
        for _ = 1, 24 do minute() end
        assert(m == 28, "steady: " .. tostring(m))
        MIN = MIN + 1
        assert(C.minutesLeft(food, ct, ct + 29, false) == nil, "off the heat: none")
        m = nil
        while not m and MIN < 100 do minute(ct + 30) end
        return m
    end, is(28), is(29))
end

-- ---------------------------------------------------------------------------
-- the Craft tab's own parts: CraftingCore.lua, CraftingTab.lua's key and the controller's pick (SpatialNav.lua)
-- ---------------------------------------------------------------------------
local OPTS_ON = false
local HAS_OPTS = io.open(ROOT .. LUA .. "ZeD_CraftOptions.lua", "rb") ~= nil   -- (1.2's file: the stable line's card has no such choices)
-- a mod's choices at the card's foot, laid out as ZeD_CraftOptions.lua lays Zone Crafting's: a heading, a tick box, a
-- list whose box is at the right, two tick boxes: id, type, x, w, h, y
local OPTS = { { "zc", "modOptHead", 0, 228, 20, 6 }, { "zc:enable", "modOpt", 24, 198, 24, 26 }, { "zc:output", "modOpt", 110, 112, 20, 53 },
               { "zc:drop", "modOpt", 24, 198, 24, 76 }, { "zc:says", "modOpt", 24, 198, 24, 100 } }
local function loadCC(root)
    freshZeD()
    load(root, "Input/SpatialNav.lua")
    load(root, "CraftingCore.lua")
    ZeD.Stations = setmetatable({ gen = 1 }, { __index = function() return noop end })
    if HAS_OPTS then
        load(root, "ZeD_CraftOptions.lua")
        ZeD.CraftOptions.height = function() return OPTS_ON and 124 or 0 end
        ZeD.CraftOptions.draw = function(_, x, y, _, st)
            for _, o in ipairs(OPTS) do st.zones[#st.zones + 1] = { type = o[2], id = o[1], row = { id = o[1] }, x = x + o[3], y = y + o[6], w = o[4], h = o[5], _scrolled = true } end
        end
    end
    ISTimedActionQueue = { getTimedActionQueue = function() return { queue = {}, indexOf = function() return -1 end } end }
    ISEntityUI = { FindCraftSurface = noop }
    load(root, "CraftingTab.lua")
    ZeD.CraftingCore.placeSearch = noop   -- (the search box is a game control)
    return ZeD.CraftingCore
end
-- one recipe of n ingredient rows among sixty; w: the tab's width (482: the card beside the list, 220: the half card)
local function tab(root, n, w, h)
    local CC = loadCC(root)
    local S = { CC = CC, win = { _playerObj = PLAYER, playerNum = 0, _craftContainers = {} } }
    local function recipe(i)
        local e = { name = "R" .. i, displayName = "R" .. (100 + i), category = "c", inputDefs = {}, outputDefs = {} }
        return { entry = e, status = "craftable", learned = true, hasSkill = true, ingredients = {}, missingCount = 0, skills = {} }
    end
    S.data = { recipes = {}, flatRecipes = {}, byName = {}, categories = {} }
    for i = 1, 60 do
        local rd = recipe(i)
        S.data.recipes[i], S.data.flatRecipes[i], S.data.byName["R" .. i] = rd, rd.entry, rd
    end
    S.rd = S.data.recipes[1]
    S.rd.entry.outputDefs = { { name = "Out", amount = 1 }, { name = "Out2", amount = 1 } }
    for i = 1, n do S.rd.ingredients[i] = { name = "slot" .. i, have = 1, need = 1, altCount = 3 }; S.rd.entry.inputDefs[i] = { validTypes = {} } end
    S.config = { prefix = "craft", pinKey = "ZeD_SimPins", countKey = "ZeD_CraftCounts", startAction = noop, title = "Craft" }
    local st = CC.createState()
    st.scroll, st.cardScroll, st.altScroll, st.show = scroller(), scroller(), scroller(), "all"
    S.state, S.win._craftState = st, st
    function S.frame()
        CLOCK = CLOCK + 16; ZeD._nowMs = CLOCK
        ALTS = {}
        CC.render(PANEL, S.win, 0, 0, w, h, st, S.config, S.data)
    end
    function S.open() CC.openCraft(st, "R1"); for _ = 1, 60 do S.frame() end assert(st.splitFrac == 1, "open") end
    function S.zone(t, id) for _, z in ipairs(st.zones) do if z.type == t and (id == nil or z.id == id) then return z end end end
    function S.click(z)
        assert(z, "nothing to press")
        local x, y = z.x + 2, z.y + 2
        S.frame(); S.frame()
        CC.onClick(st, S.config, S.win, x, y, PLAYER)
        S.frame()
    end
    S.h = h
    return S
end
local function altTypes(n) local o = {}; for i = 1, n do o[i] = { fullType = "Base.A" .. i, displayName = "A" .. i, have = 1 } end return o end

-- ---------------------------------------------------------------------------
section("PAD: every stop of the card, and the alternatives past the fold")
-- ---------------------------------------------------------------------------
-- The World window's refresh (ZeD_WorldWindow.lua): the stops are made before the tab draws, from the last draw's zones,
-- and put in only when their count, their ends or the key changed. windowKey: the part of the key the card moves by.
local function pad(S, windowKey, bandX)
    local P = { ring = {} }
    local st = S.state
    function P.frame()
        local els = S.CC.buildFocusables(S.win, st, "craft", nil, noop)
        els[#els + 1] = { id = "craft:actBuild", craftKind = "actBuild", x = bandX, y = S.h - 25, w = 200, h = 20 }   -- (in the band: it never moves)
        local key = tostring(st.scroll.scrollPos) .. ":" .. windowKey(S)
        local o, n = P.ring, #els
        if key ~= P.key or #o ~= n or o[1].id ~= els[1].id or o[n].y ~= els[n].y then
            local at = P.at or 1
            P.ring, P.key, P.at = els, key, els._focusIdx
            for i, e in ipairs(els) do if not P.at and e.id == P.id then P.at = i end end
            if P.id then P.at = P.at or math.min(at, n); P.id = els[P.at].id end   -- (the focused stop gone: the one with its number)
        end
        S.frame()
    end
    function P.put(id) P.id, P.at = id, nil; for i, e in ipairs(P.ring) do if not P.at and e.id == id then P.at = i end end end
    function P.press(dir)
        local from = P.at and P.ring[P.at] or error("nothing has the focus: " .. tostring(P.id), 0)
        local l = {}
        for i, e in ipairs(P.ring) do if i ~= P.at then l[#l + 1] = e end end
        local e = ZeD.SpatialNav.pick(from, l, dir)
        if e then
            P.id = e.id
            for i, x in ipairs(P.ring) do if x == e then P.at = i end end
            if e.onFocus then e.onFocus(S.win, e) end
        end
        for _ = 1, 4 do P.frame() end
        return P.id
    end
    for _ = 1, 3 do P.frame() end
    return P
end
-- the window's lines as they are: the scroll as it stands, and the Craft tab's own key
local function keyNow(S) return tostring(S.state.cardScroll.scrollPos) .. ":" .. tostring(S.state.altScroll.scrollPos) .. ":" .. tostring(ZeD.CraftingTab.focusKey(S.win)) end
-- the two lines wanted there for the Build tab and the Journal, which have no key of their own
local function keyWanted(S)
    local cg, ag = S.state._cardGeo, S.state._altGeo
    return tostring(cg and cg.off) .. ":" .. tostring(cg and cg.total) .. ":" .. tostring(ag and ag.off)
end
-- walks the ids down from the first and up again; "all", or the first press that went elsewhere
local function along(P, want)
    P.put(want[1])
    for i = 2, #want do
        local got = P.press("down")
        if got ~= want[i] then return "Down from " .. want[i - 1] .. ": " .. got end
    end
    for i = #want - 1, 1, -1 do
        local got = P.press("up")
        if got ~= want[i] then return "Up from " .. want[i + 1] .. ": " .. got end
    end
    return "all"
end
local function walk(root, n, h, key)
    OPTS_ON = true
    local ok, r = pcall(function()
        local S = tab(root, n, 482, h)
        S.open()
        local P = pad(S, key or keyNow, 245)
        local want = { "craft:icon", "craft:card:req" }
        for i = 1, n do want[#want + 1] = "craft:slotAlt:slot" .. i end
        want[#want + 1] = "craft:card:out"
        for _, z in ipairs(P.ring) do if z.craftKind == "modOpt" or z.craftKind == "modOptHead" then want[#want + 1] = z.id end end
        assert(#want == n + (HAS_OPTS and 8 or 3), "stops: " .. #want)
        want[#want + 1] = "craft:actBuild"
        return along(P, want)
    end)
    OPTS_ON = false
    return ok and r or "error: " .. tostring(r)
end
for _, h in ipairs({ 260, 330, 420 }) do
    for _, n in ipairs({ 6, 12, 25 }) do
        both("a card of " .. n .. " rows, " .. h .. " px of tab: Down to Craft and Up again, every stop", function(r) return walk(r, n, h) end,
            function(v) return v ~= "all" and not string.find(v, "error", 1, true) end, is("all"))
    end
end
both("a card that fits: every stop, as before", function(r) return walk(r, 3, 700) end, is("all"), is("all"))
do
    local bad, bad2 = nil, nil
    for n = 0, 40, 5 do
        for h = 230, 500, 90 do
            local v = walk(ROOT, n, h)
            if v ~= "all" and not bad then bad = n .. " rows, " .. h .. ": " .. v end
        end
        local v = walk(ROOT, n, 300, keyWanted)
        if v ~= "all" and not bad2 then bad2 = n .. " rows: " .. v end
    end
    check("0 to 40 rows in four heights", bad == nil, bad)
    check("the same with the window's lines asked for, for the Build tab and the Journal", bad2 == nil, bad2)
end
-- Up from Craft with the card just opened, a row cut by the view's foot at any height: the last stop
local function upFromCraft(root)
    OPTS_ON = true
    local ok, r = pcall(function()
        for h = 300, 324, 2 do
            local S = tab(root, 12, 482, h)
            S.open()
            local P = pad(S, keyNow, 245)
            local last = HAS_OPTS and "craft:opt:zc:says" or "craft:card:out"
            P.put("craft:actBuild")
            local got = P.press("up")
            if got ~= last then return h .. " px: " .. got .. ", not " .. last end
        end
        return "last"
    end)
    OPTS_ON = false
    return ok and r or "error: " .. tostring(r)
end
both("Up from Craft on a card just opened: its last row, whatever the foot cuts", upFromCraft,
    function(v) return v ~= "last" and not string.find(v, "error", 1, true) end, is("last"))
local function altWalk(root, key)
    local S = tab(root, 2, 482, 300)
    S.CC.enumerateAlts = function() return { owned = altTypes(40), other = {} } end
    S.open()
    S.click(S.zone("slotAlt", "slot1"))
    local P = pad(S, key or keyNow, 5)
    local want = {}
    for i = 1, 40 do want[i] = "craft:altPick:Base.A" .. i end
    return along(P, want)
end
both("40 alternatives: Down to the last and Up to the first", altWalk, function(v) return v ~= "all" end, is("all"))
check("  ... with the window's lines asked for", altWalk(ROOT, keyWanted) == "all", altWalk(ROOT, keyWanted))

-- ---------------------------------------------------------------------------
section("NARROW: the half card")
-- ---------------------------------------------------------------------------
local function wheel(root, w, x, alt)
    local S = tab(root, 20, w, 300)
    S.CC.enumerateAlts = function() return { owned = altTypes(40), other = {} } end
    S.open()
    if alt then S.click(S.zone("slotAlt", "slot1")) end
    S.CC.onMouseWheel(S.state, 1, x, 150, 0, 480)
    local s = S.state
    return (s.scroll.scrollPos > 0 and "list" or "") .. (s.cardScroll.scrollPos > 0 and "card" or "") .. (s.altScroll.scrollPos > 0 and "alts" or "")
end
both("the wheel over the half card's recipe scrolls it", function(r) return wheel(r, 220, 100) end, is("list"), is("card"))
both("beside the list, over the card: the card, as before", function(r) return wheel(r, 482, 300) end, is("card"), is("card"))
both("beside the list, over the list: the list, as before", function(r) return wheel(r, 482, 100) end, is("list"), is("list"))
both("beside the card, over the alternatives: them, as before", function(r) return wheel(r, 482, 100, true) end, is("alts"), is("alts"))
both("beside the alternatives, over the card: the card, as before", function(r) return wheel(r, 482, 300, true) end, is("card"), is("card"))
check("the half card's alternatives scroll", wheel(ROOT, 220, 100, true) == "alts", wheel(ROOT, 220, 100, true))
both("an alternative pressed for on the half card, chosen, and Back", function(root)
    local S = tab(root, 2, 220, 300)
    S.CC.enumerateAlts = function() return { owned = altTypes(3), other = {} } end
    S.open()
    S.click(S.zone("slotAlt", "slot1"))
    if #ALTS == 0 then return "not drawn" end
    S.click(S.zone("altPick", "Base.A2"))
    local picked = S.CC.pickFor(S.state, "R1", 1)
    S.click(S.zone("altStrip_back"))
    return tostring(picked) .. (S.zone("slotAlt", "slot1") and S.zone("cardBack") and ", back on the card" or ", lost")
end, is("not drawn"), is("Base.A2, back on the card"))
-- the row the list's foot cuts reaches under the band: a press there is the band's (Craft, the amount)
for _, w in ipairs({ 220, 482 }) do
    local S = tab(ROOT, 2, w, 300)
    S.CC.enumerateAlts = function() return { owned = altTypes(40), other = {} } end
    S.open()
    S.click(S.zone("slotAlt", "slot1"))
    local g, cut = S.state._altGeo, nil
    for off = 0, 23 do
        S.state.altScroll.scrollPos = (off + 0.5) / (g.total - g.h); S.frame()
        for _, z in ipairs(S.state.zones) do if z.type == "altPick" and z.y + z.h > g.y + g.h + 8 then cut = z end end
        if cut then break end
    end
    assert(cut, "a row cut by the foot")
    S.CC.onClick(S.state, S.config, S.win, 20, g.y + g.h + 6, PLAYER)
    check("a press under the alternatives, " .. w .. " px: no hidden one is chosen", S.CC.pickFor(S.state, "R1", 1) == nil, S.CC.pickFor(S.state, "R1", 1))
    S.CC.onClick(S.state, S.config, S.win, 20, g.y + g.h - 2, PLAYER)
    check("  ... just above it: the one there", S.CC.pickFor(S.state, "R1", 1) == cut.id, S.CC.pickFor(S.state, "R1", 1))
end
-- the controller on the half card: A on an ingredient deep in the card, then B
local function padAlt(root, w, key)
    local S = tab(root, 12, w, 300)
    S.CC.enumerateAlts = function() return { owned = altTypes(3), other = {} } end
    S.open()
    local P = pad(S, key or keyNow, 5)
    P.put("craft:slotAlt:slot11")
    P.ring[P.at].onFocus(S.win, P.ring[P.at]); P.frame(); P.frame()
    P.ring[P.at].onActivate(S.win, P.ring[P.at])
    for _ = 1, 3 do P.frame() end
    local a = tostring(P.id)
    S.CC.padBack(S.state)
    for _ = 1, 3 do P.frame() end
    return a .. " " .. tostring(P.id)
end
check("A on an ingredient of the half card goes to its first alternative, B back to it",
    padAlt(ROOT, 220) == "craft:altPick:Base.A1 craft:slotAlt:slot11", padAlt(ROOT, 220))
check("  ... with the window's lines asked for", padAlt(ROOT, 220, keyWanted) == "craft:altPick:Base.A1 craft:slotAlt:slot11", padAlt(ROOT, 220, keyWanted))
both("beside the list the focus stays on the ingredient, as before", function(r) return padAlt(r, 482) end,
    is("craft:slotAlt:slot11 craft:slotAlt:slot11"), is("craft:slotAlt:slot11 craft:slotAlt:slot11"))

-- ---------------------------------------------------------------------------
section("PIN: a right-click on the band")
-- ---------------------------------------------------------------------------
local function pin(root, where, menu)
    local S = tab(root, 2, 482, 300)
    local pins = 0
    S.CC.togglePin = function() pins = pins + 1 end
    for _ = 1, 3 do S.frame() end
    local g = S.state._listGeo
    local y = where == "row" and g.viewY + 40 or g.viewY + g.viewH + 12
    if menu then S.state.showMenuOpen = true end
    S.CC.onRightClick(S.state, S.config, S.win, 20, y)
    return pins
end
both("on the Sort box: nothing pinned", function(r) return pin(r, "band") end, is(1), is(0))
both("on a row: pinned, as before", function(r) return pin(r, "row") end, is(1), is(1))
both("on a row with a list open over it: nothing", function(r) return pin(r, "row", true) end, is(1), is(0))

-- ---------------------------------------------------------------------------
section("LEARN: the Journal's card, a recipe a magazine teaches")
-- ---------------------------------------------------------------------------
-- how far the last row's foot is under the view with the card scrolled to its end
local function foot(root, magazine, skills)
    local S = tab(root, 20, 482, 300)
    S.config.readOnly, S.config.prefix = true, "jrecipe"
    S.rd.learned, S.rd.entry.needLearn = false, magazine
    for i = 1, skills do S.rd.skills[i] = { name = "s", required = 1, playerLevel = 0, met = false } end
    local lastY = 0
    MOLS.drawSlotRow = function(_, _, y) lastY = y + 24; return 24 end
    S.open()
    S.state.cardScroll.scrollPos = 1
    S.frame()
    MOLS.drawSlotRow = nil
    return lastY - (S.state._cardGeo.y + S.state._cardGeo.h)
end
both("its last row can be scrolled whole into view", function(r) return foot(r, true, 1) end, function(v) return v > 0 end, function(v) return v <= 0 and v > -20 end)
both("no magazine: as before", function(r) return foot(r, false, 2) <= 0 end, is(true), is(true))

-- ---------------------------------------------------------------------------
section("SLOTS: two ingredients of one name")
-- ---------------------------------------------------------------------------
local function twice(root, second)
    local S = tab(root, 3, 482, 500)
    S.rd.ingredients[2].name = "slot1"
    S.CC.enumerateAlts = function() return { owned = altTypes(3), other = {} } end
    S.open()
    local function slot(i) for _, z in ipairs(S.state.zones) do if z.type == "slotAlt" and z.idx == i then return z end end end
    S.click(slot(1))
    assert(S.state.altSlotIdx == 1, "opened")
    S.click(slot(second))   -- (where it stands now: the strip over the panes moved the card down)
    return tostring(S.state.altSlotName) .. " " .. tostring(S.state.altSlotIdx)
end
both("the second pressed while the first is open: its own alternatives", function(r) return twice(r, 2) end, is("nil nil"), is("slot1 2"))
-- the controller: each of the two its own stop, one mark, and Down goes past both
local function twins(root)
    local S = tab(root, 12, 482, 300)
    S.rd.ingredients[8].name, S.rd.ingredients[9].name = "slot7", "slot7"
    S.open()
    local P = pad(S, keyNow, 245)
    local lit = 0
    ZeD.Focus.mark = function() lit = lit + 1; return true end
    ZeD.Input = { Focus = { liveZone = function() return { zone = "worldTabContent" } end, liveElement = function() return { id = P.id } end } }
    P.put("craft:slotAlt:slot6"); P.ring[P.at].onFocus(S.win, P.ring[P.at])
    for _ = 1, 4 do P.frame() end
    local o = {}
    for i = 1, 4 do
        P.press("down"); lit = 0; P.frame()
        o[i] = tostring(P.ring[P.at].slotIdx) .. "x" .. lit
    end
    ZeD.Focus.mark = function() return true end
    ZeD.Input = nil
    return table.concat(o, " ")
end
both("the controller walks both and marks one", twins, function(r) return r ~= "7x1 8x1 9x1 10x1" end, is("7x1 8x1 9x1 10x1"))
both("the same one pressed again: shut, as before", function(r) return twice(r, 1) end, is("nil nil"), is("nil nil"))

-- ---------------------------------------------------------------------------
section("WARM: the Temperature tab's cells")
-- ---------------------------------------------------------------------------
do
    BodyPartType = setmetatable({}, { __index = function(_, k) return k end })
    -- how far the last cell reaches past the top of the block under the grid, and the columns drawn
    local function grid(root, w, h, wide)
        freshZeD()
        ZeD.CharacterWindow = {}
        local cells, picked = {}, nil
        ZeD.TabFill = { begin = noop, outOfView = function() return false end, focusOf = noop, followStop = noop,
            zone = function() local z = {}; cells[#cells + 1] = z; return z end }
        load(root, "ThermalTab.lua")
        local X = ZeD.ThermalTab
        local reg = { getNodeForType = noop, getCoreCelcius = function() return 37 end, getTemperatureAir = function() return 3 end,
                      getTemperatureAirAndWind = function() return 2 end, getHeatGenerationUI = function() return 0.4 end }
        local data = X.gatherData({ isFemale = function() return false end, getBodyDamage = function() return { getThermoregulator = function() return reg end } end })
        X.gatherData = function() return data end
        X.useCelsius = function() return true end
        X._measureReadings = function() return 60 end
        X._renderHeader, X._drawBodyFigure, X._renderBand, X._renderMenu = noop, noop, noop, noop
        X._renderPicked = function(p, _, _, _, y) if p then picked = y end return 100 end
        MOLS.drawCategoryRow = function() return 20 end
        ATOMS.fillBarMinW, ATOMS.rowBarW = function() return 20 end, function() return 92 end
        -- (wide: a name just as wide as a half cell's room with no scroll bar, too wide with one, as the stand-in fonts
        -- gave at some sizes)
        local measure = TM.MeasureStringX
        local colW = math.floor((w - 16 - 8) / 2)
        local room = colW - 4 - math.max(20, math.min(92, math.floor(colW * 0.4))) - 6 - (36 + 10) - 6
        TM.MeasureStringX = function(_, _, s) return s == "Forear" and (wide and room or 30) or 36 end
        local win = { _playerObj = PLAYER, playerNum = 0, _thermalScroll = scroller(), _thermalFigureExpanded = false }
        local ok, err = pcall(X.render, PANEL, win, 0, 0, w, h)
        TM.MeasureStringX, MOLS.drawCategoryRow = measure, nil
        if not ok then error(err, 0) end
        local last, n, xs = 0, 0, {}
        for _, z in ipairs(cells) do
            last = math.max(last, z.y + z.h)
            if not xs[z.x] then xs[z.x] = true; n = n + 1 end
        end
        assert(#cells > 10 and picked, "drawn")
        return n .. (last <= picked and " under" or " over")
    end
    both("wide words, the scroll bar showing: no cell over the block", function(r) return grid(r, 480, 200, true) end, is("1 over"), is("1 under"))
    both("  ... with ZeD's own fonts: two columns, as before", function(r) return grid(r, 480, 200) end, is("2 under"), is("2 under"))
    both("  ... and no scroll bar", function(r) return grid(r, 480, 1200) end, is("2 under"), is("2 under"))
    both("the half card: one column, as before", function(r) return grid(r, 180, 200) end, is("1 under"), is("1 under"))
end

print(string.format("faults_craft_sim: %d checks, %d failed", checks, failed))
if failed > 0 then os.exit(1) end
