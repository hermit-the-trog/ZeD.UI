-- ZeDUI/tools/qa/mech_trailer_card_sim.lua  (Dec 22 2026, Build; QA's bug hunt c13-B1, c13-B3)
-- An animal's card on a trailer's page, and the Towing row's key. The real MechanicsTab.lua, MechTrailer.lua and
-- Molecules.lua load on Lua 5.1 stubs of the game and of the drawing atoms; the pages are drawn by MT.render, the
-- presses go through MT.onClick, the stops through MT.buildFocusables.
--   CARD    the card draws to its end with the lid shut, open, a dead animal, a short and a tall window
--   BAR     its scroll bar: beside the body, only when it runs over; the arrow, the track and the thumb move the card
--   WHEEL   the wheel stops at both ends
--   BAND    Open lid at the foot, only with the lid shut; a press queues the walk and the door
--   PAD     a feed row under the fold comes into view once; the pad scroll brings the figure back and it stays
--   PAD HEAD  with no stop in its body, the header's stops read the card to its end and back, and only then let go
--   BACK    back on the page the right pane is at its top
--   TOW     the Towing row's key answers after a part's card was open on the trailer's page
--   TOW PAD the key pressed with the pad: the other page's own Towing row comes into view under the focus
--   BLANK   a press on the card's empty space chooses no part of the page's diagram drawn there before
-- Then the two files as they were (git show BASE), where the CARD, BAR, BAND, PAD, TOW and BLANK checks must fail; and
-- MechanicsTab.lua before the header's stops read the card (git show BASE2), where PAD HEAD must fail and the rest pass.
-- What it can't show: the real drawing, the 3D figure, the pad's dispatch.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mech_trailer_card_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mech_trailer_card_sim%.lua$", "")
local BASE = "1e0345559"   -- before the fix
local BASE2 = "206681f57"  -- before PAD HEAD
local Z = "42/media/lua/client/ZeD/"
local out = print
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(ROOT .. p, "rb")
    if not f then return "" end
    local s = f:read("*a"); f:close()
    return s
end
local function gitShow(p, rev)
    local pipe = io.popen('git -C "' .. (ROOT ~= "" and ROOT or ".") .. '" show ' .. (rev or BASE) .. ":" .. p .. " 2>NUL")
    local s = pipe and pipe:read("*a") or ""
    if pipe then pipe:close() end
    return s
end

local W
local function jlist(t)
    local l = {}
    function l:size() return #t end
    function l:get(i) return t[i + 1] end
    function l:contains(x) for _, v in ipairs(t) do if v == x then return true end end return false end
    function l:iterator()
        local k = 0
        return { hasNext = function() return k < #t end, next = function() k = k + 1; return t[k] end }
    end
    return l
end

-- ---------------------------------------------------------------------------
-- THE GAME AND THE ATOMS, as far as these pages ask
-- ---------------------------------------------------------------------------
local function load(srcMT, srcTR)
    W = { t = 1000, mx = -1, my = -1, down = false, queue = {}, gp = nil, labels = {}, texts = {} }
    require = function() end
    print = function() end
    Events = nil
    ISMouseDrag, ISTextEntryBox = {}, {}
    ISPanel = { derive = function() return {} end }
    ISVehicleAnimal3DModel = nil
    getText = function(k, a) return a and (k .. " " .. tostring(a)) or k end
    getTextOrNull = function() return nil end
    getTimestampMs = function() return W.t end
    isMouseButtonDown = function() return W.down end
    getMouseX = function() return W.mx end
    getMouseY = function() return W.my end
    getTexture = function() return nil end
    getSquare = function() return nil end
    getSpecificPlayer = function() return W.chr end
    instanceof = function(o, c) return o ~= nil and o.cls == c end
    CharacterStat = { THIRST = "thirst", HUNGER = "hunger", STRESS = "stress" }
    Perks = { Mechanics = "Mechanics", FromString = function(n) return n end }
    Fluid = { AnimalMilk = "milk", Get = function(n) return n end }
    luautils = { walkAdj = function() return true end }
    VehicleUtils = { getItems = function() return {}, {} end, RequiredKeyNotFound = function() return false end,
                     getItemScripts = function() return {} end, calculateInstallationSuccess = function() return 100, 0 end }
    ISVehicleMechanics = { getWrench = function() end, getScrewdriver = function() end }
    ISTimedActionQueue = { add = function(a) W.queue[#W.queue + 1] = a end, clear = function() W.queue = {} end,
                           getTimedActionQueue = function() return { queue = W.busy or {} } end }
    ISPathFindAction = { pathToVehicleArea = function() return "walk" end }
    ISVehicleMenu = { onOpenDoor = function() W.queue[#W.queue + 1] = "open" end, onCloseDoor = function() W.queue[#W.queue + 1] = "close" end }
    AnimalContextMenu = { onGiveWater = function() end, onFeedAnimalFood = function() end }
    ZeD_WorldWindow = { isOpen = function() return true end, open = function() end, getWindow = function() return W.win end }

    local col = { r = 0.5, g = 0.5, b = 0.5, a = 1 }
    local num = { stripH = 24, tabH = 20, buttonH = 22, fillBarH = 10, hair = 1, borderW = 1, inputH = 20, checkboxSz = 12,
                  fontF1H = 10, fontF2H = 12, fontF3H = 11, fontF4H = 16, disabledAlpha = 0.4, selectionA = 0.3,
                  fontF1 = "f1", fontF2 = "f2", fontF3 = "f3", fontF4 = "f4" }
    local T = setmetatable(num, { __index = function() return col end })
    T.px = function(n) return n end
    T.line = function(n) return n end
    T.sp = setmetatable({ scrollbarW = 14, scrollGripOff = 3, scrollGripMar = 6 }, { __index = function() return 4 end })
    local A = {
        mouseIn = function(_, x, y, w, h, clip)
            local mx, my = W.mx, W.my
            return mx >= x and mx < x + w and my >= y and my < y + h
                and (not clip or (mx >= clip.x and mx < clip.x + clip.w and my >= clip.y and my < clip.y + clip.h))
        end,
        truncateText = function(t) return t end, wrapText = function(t) return { t } end,
        fillBarCompactH = function() return 6 end, statusColor = function() return col end, tagW = function() return 40 end,
        ctlRowH = function(h) return h + 2 * 7 end,   -- (Molecules' band asks it, punch 351)
        STATUS_SEGS = 5, drawFillBar = function() return false end, drawRadio = function() return 10 end,
        drawProgressBand = function(_, x, y, w, _, _, _, _, rect) if rect then rect.x, rect.y, rect.w, rect.h = x, y, 20, 20 end; return 20 end,
        drawScrollTrack = function(_, x, y, w, h) W.track = { x = x, y = y, w = w, h = h } end,
    }
    setmetatable(A, { __index = function() return function() return 0 end end })
    ZeD = {
        T = T, Atoms = A,
        TM = { MeasureStringX = function(_, _, s) return #tostring(s) * 5 end, getFontHeight = function() return 12 end },
        tr = function(k) return k end, trBare = function(k) return k end, textCase = function(s) return s end,
        btnCase = function(s) return s end, colorBlend = function() return col end, uiSound = function() end,
        playerNumOf = function() return 0 end, getFixes = function() return jlist({}) end, fixListed = function() return true end,
        anyFixListed = function() return false end,
        Help = { set = function() end },
        Focus = { mark = function() return true end },
        Input = { Detector = { getMode = function() return W.gp and "gamepad" or "mouse" end },
                  Focus = { liveZone = function() return W.gp and { zone = "worldTabContent" } or nil end,
                            getFocusedElement = function() return W.gp and { id = W.gp } or nil end } },
        SubTabs = { draw = function(_, x, y, _, items)
            local zs = {}
            for i = 1, #items do zs[i] = { idx = i, x = x + (i - 1) * 60, y = y, w = 60, h = 20 } end
            return 20, zs
        end },
        AnimalsData = {
            getDisplayName = function(a) return a.name end, getStress = function() return 10 end, getHealth = function() return 80 end,
            getAnimalType = function() return "cow" end, isFemale = function() return true end, isBaby = function() return false end,
            getHealthText = function() return "ok" end, getStressText = function() return "calm" end, getAgeText = function() return "2" end,
            canSee = function() return true end, getWeight = function() return 400 end, resolvePortrait = function() return nil end,
        },
    }
    assert(loadstring(readFile(Z .. "Molecules.lua"), "@Molecules.lua"))()
    assert(loadstring(readFile("42/media/lua/client/ZeD/Input/FocusManager.lua"):gsub("\r\n", "\n"):match("(\nfunction Focus%.scrollView.-\nfunction Focus%.padScroll.-\nend\n)")
        :gsub("^", "local Focus = ZeD.Input.Focus\n", 1), "@FocusManager.lua"))()
    assert(loadstring(srcTR, "@MechTrailer.lua"))()
    assert(loadstring(srcMT, "@MechanicsTab.lua"))()
    -- (what the page writes on a button, for the Open lid band)
    local real = ZeD.Molecules.drawButton
    ZeD.Molecules.drawButton = function(p, x, y, w, h, label, ...)
        W.labels[label] = true
        return real(p, x, y, w, h, label, ...)
    end
    return ZeD.MechanicsTab, ZeD.MechTrailer
end

local function part(id, f)
    f = f or {}
    local p = {}
    function p:getId() return id end
    function p:getVehicle() return f.v end
    function p:getInventoryItem() return f.item end
    function p:getItemType() return nil end
    function p:getTable() return nil end
    function p:getScriptPart() return { isRepairMechanic = function() return false end } end
    function p:getCondition() return 90 end
    function p:getCategory() return "Other" end
    function p:getArea() return "TruckBed" end
    function p:getContainerSeatNumber() return -1 end
    function p:getItemContainer() return nil end
    function p:getWindow() return nil end
    function p:getDoor() return f.door end
    function p:getModData() return {} end
    function p:isContainer() return false end
    function p:getLight() return nil end
    function p:getWheelFriction() return 0 end
    return p
end

local function vehicle(id, x, f)
    local v = { f = f, order = {} }
    f.parts = f.parts or {}
    for k in pairs(f.parts) do v.order[#v.order + 1] = k end
    function v:getId() return id end
    function v:getX() return x end
    function v:getY() return 10 end
    function v:getZ() return 0 end
    function v:getSquare() return self.sq end
    function v:isRemovedFromWorld() return false end
    function v:getPartById(k) return f.parts[k] end
    function v:getPartCount() return #self.order end
    function v:getPartByIndex(i) return f.parts[self.order[i + 1]] end
    function v:getScript()
        return { getName = function() return f.name end, getFullName = function() return f.name end, getCarModelName = function() return nil end,
                 getMechanicType = function() return 1 end, getEngineRepairLevel = function() return 4 end }
    end
    function v:getScriptName() return "Base." .. f.name end
    function v:getAnimalTrailerSize() return f.size or 0 end
    function v:getCurrentTotalAnimalSize() return 100 end
    function v:getAnimals() return jlist(f.animals or {}) end
    function v:getVehicleTowing() return f.towing end
    function v:getVehicleTowedBy() return f.towedBy end
    function v:isInArea() return false end
    function v:isEngineRunning() return false end
    function v:isEngineStarted() return false end
    function v:isHotwired() return false end
    function v:isKeysInIgnition() return false end
    function v:getKeyId() return 1 end
    function v:canInstallPart() return true end
    function v:canUninstallPart() return true end
    function v:getAreaCenter() return nil end
    function v:setMechanicUIOpen() end
    function v:setActiveInBullet() end
    v.sq = { getX = function() return x end, getY = function() return 10 end, getZ = function() return 0 end }
    return v
end

local function item(name)
    return { getName = function() return name end, getDisplayName = function() return name end, getFullType = function() return "Base." .. name end,
             getFluidContainer = function() return nil end, isAnimalFeed = function() return true end,
             getAnimalFeedType = function() return "feed" end, getContainer = function() return nil end, getTex = function() return nil end,
             getBrakeForce = function() return 0 end, getEngineLoudness = function() return 0 end }
end

-- a cow in a livestock trailer behind a pickup; waters / feeds: how much of each he carries
local function world(o)
    local cow = { name = "Bess", getAnimalID = function() return 7 end, isDead = function() return o.dead == true end,
                  getAnimalTrailerSize = function() return 100 end,
                  getStats = function() return { get = function(_, k) return k == "stress" and 0 or (o.need or 0.6) end } end,
                  canBePicked = function() return o.light == true end, getEatTypePossibleFromHand = function() return jlist({ "feed" }) end }
    W.lid = { open = o.lidOpen == true }
    function W.lid:isOpen() return self.open end
    function W.lid:isLocked() return false end
    function W.lid:isLockBroken() return false end
    local waters, feeds = {}, {}
    for i = 1, o.waters or 0 do waters[i] = item("Bottle" .. i) end
    for i = 1, o.feeds or 0 do feeds[i] = item("Hay" .. i) end
    W.chr = { getPlayerNum = function() return 0 end, getX = function() return 10 end, getY = function() return 10 end, getZ = function() return 0 end,
              getVehicle = function() return nil end, getPerkLevel = function() return 5 end, isRecipeActuallyKnown = function() return true end,
              getPrimaryHandItem = function() return nil end, getSecondaryHandItem = function() return nil end,
              getInventory = function() return { getAllWaterFluidSources = function() return jlist(waters) end,
                  getAllEvalRecurse = function() return jlist(feeds) end, haveThisKeyId = function() return nil end,
                  getNumberOfItem = function() return 0 end } end }
    W.trailer = vehicle(2, 12, { name = "Trailer_Livestock", size = 400, animals = { cow },
        parts = { TrunkDoor = part("TrunkDoor", { door = W.lid, item = item("Door") }) } })
    W.pickup = vehicle(1, 13, { name = "PickUpTruck", parts = { Battery = part("Battery", { item = item("Battery") }) } })
    W.trailer.f.towedBy, W.pickup.f.towing = W.pickup, W.trailer
    for _, v in ipairs({ W.trailer, W.pickup }) do
        for _, p in pairs(v.f.parts) do p.getVehicle = function() return v end end
    end
    getCell = function() return { getVehicles = function() return jlist({ W.trailer, W.pickup }) end } end
    W.cow = cow
    W.win = { playerNum = 0, _playerObj = W.chr, _activeTab = "vehicle" }
    W.panel = setmetatable({ getMouseX = function() return W.mx end, getMouseY = function() return W.my end,
        getAbsoluteX = function() return 0 end, getAbsoluteY = function() return 0 end,
        setStencilRect = function() W.stencil = true end, clearStencilRect = function() W.stencil = false end },
        { __index = function(_, k) if tostring(k):find("^draw") then return function() end end end })
    return W.win
end

local X, Y, WIDE = 0, 40, 600
local function run(srcMT, srcTR)
    local r, why = {}, {}
    local MT, TR, H
    local function draw() W.t = W.t + 16; W.track = nil; W.labels = {}; return pcall(MT.render, W.panel, W.win, X, Y, WIDE, H) end
    local function try(name, fn)
        local ok, pass, d = pcall(fn)
        r[name] = ok and pass == true
        why[name] = ok and d or pass
    end
    local function start(o, h)
        MT, TR = load(srcMT, srcTR)
        H = h
        local win = world(o)
        MT.refresh(win)
        local ok, e = draw()
        local s = MT.getState(win)
        if not ok then error("the page: " .. tostring(e)) end
        TR.openAnimal(win, s, W.cow)
        return s, win
    end

    for _, c in ipairs({ { "lid shut", {}, 300 }, { "lid open", { lidOpen = true, waters = 3, feeds = 4 }, 300 }, { "dead", { dead = true }, 300 },
                         { "tall", { lidOpen = true }, 2000 }, { "short", { waters = 1 }, 120 } }) do
        try("CARD " .. c[1], function()
            local s = start(c[2], c[3])
            local ok, e = draw()
            local ok2 = draw()
            return ok and ok2 and s.view == "animal" and not W.stencil, e
        end)
    end

    try("BAR", function()
        local s, win = start({ lidOpen = true, waters = 4, feeds = 6 }, 300)
        local ok, e = draw()
        if not ok then return false, e end
        local sb = win._zedBars and win._zedBars["mech:animal"]
        if not (sb and W.track) then return false, "no bar" end
        local beside = sb.x == X + WIDE - 14 and sb.y == Y + 24 and sb.height == H - 24 and s.maxScroll > 100
        local function press(y)
            W.mx, W.my, W.down = sb.x + 5, y, false; draw()
            W.down = true; draw(); draw()
        end
        local function up() W.down = false; draw() end
        press(sb.y + sb.height - 5); up()          -- the down arrow
        local a = s.cardScroll
        press(sb.y + sb.height - 20); up()         -- the track under the thumb
        local b = s.cardScroll
        s.cardScroll = 0; draw()
        local ty = sb.y + sb:getThumbY() + 5
        press(ty); W.my = ty + 4000; draw(); draw(); up()  -- the thumb, past the end
        local c = s.cardScroll
        return beside and a > 0 and b > a and c == s.maxScroll, "arrow " .. a .. ", track " .. b .. ", thumb " .. c .. " of " .. s.maxScroll
    end)
    try("BAR none when it all fits", function()
        local s = start({ lidOpen = true, need = 0 }, 2000)
        local ok, e = draw()
        return ok and W.track == nil and s.maxScroll == 0, e
    end)

    try("WHEEL", function()
        local s, win = start({ lidOpen = true, waters = 4, feeds = 6 }, 300)
        draw()
        for _ = 1, 50 do MT.onMouseWheel(win, 1); draw() end
        local a = s.cardScroll
        for _ = 1, 50 do MT.onMouseWheel(win, -1); draw() end
        return a == s.maxScroll and a > 0 and s.cardScroll == 0, a .. " of " .. s.maxScroll
    end)

    try("BAND", function()
        local s, win = start({}, 300)
        draw()
        local z = s.byId["mech:openlid"]
        if not z then return false, "no Open lid" end
        local foot = z.footer == true and z.y >= Y + H - ZeD.Molecules.bandH() and z.y + z.h <= Y + H and W.labels.ContextMenu_OpenLid
        W.queue = {}
        MT.onClick(win, z.x + 2, z.y + 2)
        local did = table.concat(W.queue, ",")
        W.lid.open = true
        local ok = draw()
        return foot and did == "walk,open" and ok and s.byId["mech:openlid"] == nil, did
    end)

    try("PAD", function()
        local s, win = start({ lidOpen = true, waters = 4, feeds = 6 }, 300)
        W.gp = "mech:back"; draw()
        local still = s.cardScroll == 0
        W.gp = "mech:feed:1"; draw(); draw()   -- (the rows are one text: the foods of one name are one row)
        local z = s.byId["mech:feed:1"]
        local body = { y = Y + 24, h = H - 24 }
        local inView = z.y >= body.y and z.y + z.h <= body.y + body.h and s.cardScroll > 0
        local at = s.cardScroll
        -- the pad scroll the stop carries (FocusManager.lua's padScroll calls set)
        local view
        for _, el in ipairs(MT.buildFocusables(win)) do if el.id == "mech:feed:1" then view = el.scrollView end end
        if not view then return false, "in view " .. tostring(inView) .. ", no pad scroll" end
        view.set(0); draw(); draw()
        return still and inView and view.span == s.maxScroll and s.cardScroll == 0, "followed to " .. at .. ", then " .. s.cardScroll
    end)

    -- a light animal that wants nothing, the lid open: Remove, Grab and Info in the header and no stop under them
    -- (FocusManager.lua's own rule, padScroll, with the stop the move would land on: none, or the band's)
    local function press(win, id, dir, landId)
        local el, land
        for _, e in ipairs(MT.buildFocusables(win)) do
            if e.id == id then el = e elseif e.id == landId then land = e end
        end
        local function view(e) local v = e and e.scrollView; if type(v) == "function" then v = v(win, e) end; return v end
        if not el then error("no stop " .. id) end
        local kept = view(el) ~= nil and ZeD.Input.Focus.padScroll(view(el), dir, view(land), land and { y = land.y, h = land.h }) or false
        assert(draw())
        return kept, el
    end
    local function readsAll(s, win, id, landId)
        local n = 0
        while press(win, id, "down", landId) and n < 200 do n = n + 1 end
        local low = s.cardScroll
        local up = 0
        while press(win, id, "up") and up < 200 do up = up + 1 end
        return n > 0 and low == s.maxScroll and low > 0 and up > 0 and s.cardScroll == 0, n .. " down to " .. low .. " of " .. tostring(s.maxScroll) .. ", " .. up .. " up to " .. s.cardScroll
    end
    try("PAD HEAD", function()
        local s, win = start({ lidOpen = true, need = 0, light = true }, 120)
        W.gp = "mech:av:remove"; draw()
        for _, z in ipairs(s.zones) do if z.pane == "right" then return false, "a stop in the body: " .. z.id end end
        local a, why1 = readsAll(s, win, "mech:av:remove")
        if not a then return false, why1 end
        local b, why2 = readsAll(s, win, "mech:back")
        local _, el = press(win, "mech:back", "up")
        -- as tall as the card: nothing to read, the press goes on; made short again under the same stops, it reads
        local keep = H
        local els = MT.buildFocusables(win)
        H = 2000; draw()
        local tall = els[1].scrollView() == nil and not press(win, "mech:back", "down")
        H = keep; draw()
        return a and b and el.scrollFixed == true and tall and els[1].scrollView() ~= nil, why1 .. "; " .. why2 .. "; tall " .. tostring(tall)
    end)
    -- "Show all" with the lid shut: the greyed verbs in the header, Open lid in the band; the card is read before the band
    try("PAD HEAD band", function()
        local s, win = start({ need = 0, light = true }, 160)
        local split = ZeD.Disclose.split
        ZeD.Disclose.split = function(l) return split(l, "all") end
        W.gp = "mech:back"; draw()
        if not s.byId["mech:openlid"] then return false, "no Open lid" end
        local a, d = readsAll(s, win, "mech:back", "mech:openlid")
        local foot
        for _, e in ipairs(MT.buildFocusables(win)) do if e.id == "mech:openlid" then foot = e end end
        ZeD.Disclose.split = split
        return a and foot.scrollView == nil, d
    end)
    try("ROWS with stops in the body the header reads nothing", function()
        local s, win = start({ lidOpen = true, waters = 4, feeds = 6 }, 300)
        draw()
        for _, e in ipairs(MT.buildFocusables(win)) do
            if (e.scrollView ~= nil) ~= (s.byId[e.id].pane == "right") then return false, e.id end
        end
        return s.maxScroll > 0
    end)

    try("BACK", function()
        local s, win = start({ lidOpen = true, waters = 4, feeds = 6 }, 300)
        draw()
        for _ = 1, 50 do MT.onMouseWheel(win, 1) end
        local z = s.byId["mech:back"]
        MT.onClick(win, z.x + 2, z.y + 2)
        local top = s.cardScroll
        local ok, e = draw()
        return ok and s.view == "overview" and top == 0 and s.cardScroll == 0, e or top
    end)

    try("TOW", function()
        MT, TR = load(srcMT, srcTR)
        H = 900
        local win = world({ lidOpen = true })
        MT.openFromAction(W.chr, W.trailer)
        local s = MT.getState(win)
        assert(draw())
        local row = s.byId["mech:row:TrunkDoor"]
        MT.onClick(win, row.x + 5, row.y + 5)
        assert(draw())
        if s.card ~= "TrunkDoor" then return false, "no part card" end
        local tab = s.byId["mech:veh:2"]
        MT.onClick(win, tab.x + 5, tab.y + 5)
        assert(draw())
        if s.vehicles[s.idx].id ~= 1 then return false, "not on the pickup" end
        local z = s.byId["mech:tow"]
        MT.onClick(win, z.x + 2, z.y + 2)
        return s.vehicles[s.idx].id == 2 and z.pane == "right", "on vehicle " .. s.vehicles[s.idx].id
    end)

    try("TOW PAD", function()
        MT, TR = load(srcMT, srcTR)
        H = 130
        local win = world({ lidOpen = true })
        MT.openFromAction(W.chr, W.trailer)
        local s = MT.getState(win)
        for i, e in ipairs(s.vehicles) do if e.id == 1 then MT.vehicleTabFn(s, i)() end end
        W.gp = "mech:tow"
        for _ = 1, 3 do assert(draw()) end
        local function shown()
            local z = s.byId["mech:tow"]
            local c = s.rightClip
            return z ~= nil and z.y >= c.y and z.y + z.h <= c.y + c.h
        end
        if s.vehicles[s.idx].id ~= 1 then return false, "not on the pickup" end
        local a = shown() and s.cardScroll > 0
        s.byId["mech:tow"].fn()
        for _ = 1, 3 do assert(draw()) end
        return a and s.vehicles[s.idx].id == 2 and s.maxRight > 0 and shown(),
            "pickup " .. tostring(a) .. ", trailer " .. tostring(shown()) .. ", scroll " .. s.cardScroll .. " of " .. s.maxRight
    end)

    try("BLANK", function()
        MT, TR = load(srcMT, srcTR)
        H = 300
        local win = world({ lidOpen = true, waters = 4, feeds = 6 })
        MT.openFromAction(W.chr, W.trailer)
        local s = MT.getState(win)
        assert(draw())
        -- (the stubs have no pictures: the lid's place on the diagram, as drawFigure leaves it)
        local c = s.figClip
        s.figZones = { { id = "TrunkDoor", x = c.x + 20, y = c.y + 60, w = 40, h = 20 } }
        TR.openAnimal(win, s, W.cow)
        draw()
        MT.onMouseWheel(win, 1)
        local at = s.cardScroll
        MT.onClick(win, c.x + 30, c.y + 65)
        return at > 0 and s.card == nil and s.cardScroll == at, "part card " .. tostring(s.card) .. ", scroll " .. at .. " then " .. s.cardScroll
    end)
    return r, why
end

-- ---------------------------------------------------------------------------
local FAULT = { "CARD lid shut", "CARD lid open", "CARD dead", "CARD short", "CARD tall", "BAR", "BAR none when it all fits", "BAND", "PAD", "PAD HEAD", "PAD HEAD band", "BACK", "TOW", "TOW PAD", "BLANK" }
local r, why = run(readFile(Z .. "MechanicsTab.lua"), readFile(Z .. "MechTrailer.lua"))
for _, n in ipairs(FAULT) do check(n, r[n], why[n]) end
check("WHEEL", r.WHEEL, why.WHEEL)
local ROWS = "ROWS with stops in the body the header reads nothing"
check(ROWS, r[ROWS], why[ROWS])

local oldMT, oldTR = gitShow(Z .. "MechanicsTab.lua"), gitShow(Z .. "MechTrailer.lua")
if oldMT ~= "" and oldTR ~= "" then
    local ro, wo = run(oldMT, oldTR)
    for _, n in ipairs(FAULT) do
        check(n .. " fails on the old files", ro[n] ~= true)
        if n:sub(1, 4) == "CARD" then
            check(n .. " failed on the bar's arguments", tostring(wo[n]):find("^MechanicsTab.lua:%d+: attempt to compare number with nil") ~= nil
                or tostring(wo[n]):find("^MechanicsTab.lua:%d+: attempt to compare nil with number") ~= nil, wo[n])
        end
        if n == "TOW" then check("TOW failed on the dead key", wo[n] == "on vehicle 1", wo[n]) end
        out("old files, " .. n .. ": " .. tostring(wo[n]))
    end
else
    out("(no git: the old files' checks skipped)")
end
local midMT = gitShow(Z .. "MechanicsTab.lua", BASE2)
if midMT ~= "" then
    local rm, wm = run(midMT, readFile(Z .. "MechTrailer.lua"))
    for _, n in ipairs(FAULT) do
        local new = n == "PAD HEAD" or n == "PAD HEAD band"
        check(n .. (new and " fails" or " passes") .. " before the header's stops read the card", (rm[n] == true) ~= new, wm[n])
        if new then out("before, " .. n .. ": " .. tostring(wm[n])) end
    end
end

out("mech_trailer_card_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
