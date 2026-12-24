-- ZeDUI/tools/qa/faults_cards_sim.lua  (Dec 22 2026): the faults of QA's hunt mended in the item cards, the Equip and
-- Identity tabs, the pins, Put things back and the World window, with no game running. The real source is loaded; each
-- fault is shown on the old file (the tree next door, ../base/, when it is there) and gone in the new one, and the
-- ordinary case beside it still works. A click is pressed on one frame and let go on a later one, as a player's is.
--   PTR      the card's click poll and what stands over it (c10-B3)
--   WASH     a garment in a bag is brought over before the wash (c10-B2); a patch comes off by the game's own (c10-B9)
--   FOLD     the Defense facts' heading answers its first press and is remembered (c10-B4)
--   PREVIEW  the recipe preview's facts: the numbers, Unhappiness, the player's language (c10-B5)
--   FACTS    Remaining on a lighter (c10-B1), Fresh only on what goes off (c30-B2), a factory that throws (c10-B7),
--            player 2's Maintenance (c10-B8)
--   TIPS     the tooltip recorder never keeps itself as its own original (c10-B6)
--   EQUIP    a thing worn at a place no slot lists (c06-B1), a drawn belt weapon put away (c06-B2), the scroll (c06-B3)
--   IDENTITY body hair (c08-B2)
--   HEALTH   the game's debug lines (c29-B6)
--   LOOT     the Fresh tag (c30-B2)
--   PINS     a book's pages are the character's (c37-B4)
--   PUTBACK  not into a place he walked away from (c38-B3), nor what he grabbed (c38-B4)
--   WORLD    the kept width (c43-B1), bodies and car boxes opened up (c43-B2), hold X (c43-B3), the main list's stops
--            (c43-B6), the pen before the pencil (c12-B3), the file loaded a second time (c43-B5)
-- What it can't show: the engine's own picking (isMouseOver) and what a server does with a move or a fill.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/faults_cards_sim.lua [the old tree's root, with a last slash]
-- It prints FAIL lines and a last line "faults_cards_sim: N checks, M failed"; exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]faults_cards_sim%.lua$", "")
local DIR = "42/media/lua/client/ZeD/"
local OLDROOT = arg and arg[1] or (ROOT .. "../base/")

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return (s:gsub("\r", ""))
end
local function src(name) return assert(readFile(ROOT .. DIR .. name), name) end
local haveOld = readFile(OLDROOT .. DIR .. "ItemMeter.lua") ~= nil
if not haveOld then print("NOTE no old tree at " .. OLDROOT .. ": the faults are not shown on the old code") end
-- run(which, source) for the old file (when there is one and it differs) and the new one
local ONLY12 = { ["ItemTipRows.lua"] = true, ["ItemMore.lua"] = true, ["ZeD_HealthPartLines.lua"] = true }   -- (1.2's files: the stable line has none of them)
local function each(name, run)
    if ONLY12[name] and not readFile(ROOT .. DIR .. name) then return end
    local new = src(name)
    local old = haveOld and readFile(OLDROOT .. DIR .. name) or nil
    if old and old ~= new then run("old", old) end
    run("new", new)
end
-- the fault is there in the old code and gone in the new
local function fault(which, name, good, detail)
    if which == "old" then check("(the old code shows it) " .. name, not good, detail)
    else check(name, good, detail) end
end
local function between(s, from, to)
    local a = string.find(s, from, 1, true)
    assert(a, "not found: " .. from)
    local b = string.find(s, to, a + #from, true)
    assert(b, "no end: " .. to)
    return string.sub(s, a, b - 1)
end
local function fn(s, from)
    local a = string.find(s, from, 1, true)
    assert(a, "not found: " .. from)
    local _, b = string.find(s, "\nend\n", a, true)
    return string.sub(s, a, b)
end
local function load(name, text, env)
    local f, err = loadstring(text, "=" .. name)
    assert(f, tostring(err))
    setmetatable(env, { __index = _G })
    setfenv(f, env)
    return f
end
local function arr(l) return { size = function() return #l end, get = function(_, i) return l[i + 1] end } end
-- a thing whose methods answer with these values
local function obj(t)
    local o = {}
    for k, v in pairs(t) do o[k] = type(v) == "function" and v or function() return v end end
    return o
end
local function safeGet(o, m, ...)
    local f = o and o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end
local function noop() end
local NOW = 1766400000000
local function clock() return NOW end

-- ---------------------------------------------------------------------------
-- PTR: the real _pointer, the real leftDown and Detector.leftDown, the real mark strip
-- ---------------------------------------------------------------------------
do
    local det = fn(readFile(ROOT .. DIR .. "Input/InputModeDetector.lua"), "function Detector.leftDown(owner, key)")
    local strip = fn(readFile(ROOT .. DIR .. "Molecules.lua"), "function ZeD.Molecules.updateActionStrip(")
    local onIt = fn(readFile(ROOT .. DIR .. "Organisms.lua"), "function ZeD_Window:pointerOn()")   -- (the window's own answer)
    each("ItemCard.lua", function(which, s)
        local W = { x = 0, y = 0, down = false, over = false, glass = false }
        -- (over: something stands over the window there; glass: a see-through layer over the whole screen)
        local done = {}
        local function did(n) done[#done + 1] = n end
        local env = { _leftPressN = 0, getMouseX = function() return W.x end, getMouseY = function() return W.y end,
                      isMouseButtonDown = function() return W.down end, getTimestampMs = clock, Detector = {}, ZeD_ItemCard = {} }
        -- the screen's elements as the engine lists them, the last on top; isMouseOver says no under any of them
        local function el(x, y, w, h, takes, parts)
            return obj({ isVisible = true, getX = x, getY = y, getWidth = w, getHeight = h, getMaxDrawHeight = -1,
                         isConsumeMouseEvents = takes, getControls = function() return arr(parts or {}) end })
        end
        local frameEl, menuEl, aside = el(0, 0, 200, 400, true), el(0, 0, 300, 420, true), el(600, 0, 50, 50, true)
        local glassEl = el(0, 0, 1920, 1080, false)
        local win = { javaObject = frameEl, x = 0, y = 0, width = 200, height = 400,
                      isMouseOver = function() return not (W.over or W.glass) and W.x < 200 and W.y < 400 end }
        env.ZeD_Window = {}
        load("onIt", onIt, env)()
        win.pointerOn = env.ZeD_Window.pointerOn
        env.UIManager = { getUI = function()
            local l = { frameEl, aside }
            if W.over then l[#l + 1] = menuEl end
            if W.glass then l[#l + 1] = glassEl end
            return arr(l)
        end }
        env.ZeD = { Input = { Detector = env.Detector }, Atoms = { windowOf = function() return win end }, Molecules = {},
                    ActionStrip = { TOGGLE_DEFS = { { key = "fav" } }, getState = function() return false end,
                                    setState = function() did("mark") end }, ItemCard = {} }
        load("det", det, env)(); load("strip", strip, env)()
        env.VERB_DISPATCH = { wash = function() did("wash") end }
        load("ptr", "local VERB_DISPATCH = VERB_DISPATCH\n" .. between(s, "local function leftDown(owner, key)", "function ZeD_ItemCard:prerender()"), env)()
        local card = setmetatable({ item = {}, playerNum = 0, _headH = 40, _verbStripResvH = 20,
            _backBarRects = { back = { x = 0, y = 0, w = 20, h = 20 }, verbs = { { x = 60, y = 0, w = 40, h = 20 }, { x = 110, y = 0, w = 40, h = 20 } } },
            _lastHeaderVerbs = { { id = "EAT" }, { id = "MORE" } },
            toggleRects = { { x = 10, y = 22, w = 16, h = 16 } }, verbRects = { { x = 10, y = 385, w = 40, h = 14 } },
            _verbDefs = { { key = "wash", active = true } },
            _foldHitRects = { { x = 0, y = 100, w = 200, h = 18, key = "facts_defense" } },
            _zoneDockRects = { { x = 100, y = 200, w = 40, h = 14, zoneIdx = 1, zone = {} } } }, { __index = env.ZeD_ItemCard })
        function card:getAbsoluteX() return 0 end
        function card:getAbsoluteY() return 0 end
        function card:getWidth() return 200 end
        function card:getHeight() return 400 end
        function card:_dispatchHeaderVerb(v) did(v) end
        function card:onBackClick() did("back") end
        function card:_toggleFold() did("fold") end
        function card:_onZonePress() did("dock") end
        local sbMoves = 0
        card._sb = { visible = true, x = 190, y = 40, width = 10, handleMouseMove = function() sbMoves = sbMoves + 1 end }
        local function frame(n) for _ = 1, n or 1 do NOW = NOW + 8; card:_pointer() end end
        local function press() if not W.down then env._leftPressN = env._leftPressN + 1 end; W.down = true end
        local function click(x, y) W.x, W.y = x, y; frame(2); press(); frame(3); W.down = false; frame(2) end
        local function took() local r = table.concat(done, ","); done = {}; NOW = NOW + 500; W.over = false; frame(2); return r end
        frame(2)
        for _, c in ipairs({ { "Eat", 80, 10, "EAT" }, { "More", 130, 10, "MORE" }, { "the X", 10, 10, "back" }, { "a mark", 18, 30, "mark" },
                             { "a care verb", 20, 390, "wash" }, { "a heading", 50, 108, "fold" }, { "a part's dock", 110, 206, "dock" } }) do
            click(c[2], c[3])
            check("PTR " .. which .. ": a click on " .. c[1], took() == c[4])
            W.over = true
            click(c[2], c[3])
            fault(which, "PTR a window over " .. c[1] .. " takes the click alone", took() == "")
            -- a drag begun off the card, let go over it
            W.x, W.y = 400, 300; frame(2); press(); frame(3); W.x, W.y = c[2], c[3]; frame(3); W.down = false; frame(2)
            fault(which, "PTR a drag let go over " .. c[1] .. " presses nothing", took() == "")
            -- under the first tour's layer, which lets every click through
            W.glass = true
            click(c[2], c[3])
            check("PTR " .. which .. ": a click through a see-through layer on " .. c[1], took() == c[4])
            W.over = true
            click(c[2], c[3])
            fault(which, "PTR and not through a window under that layer, on " .. c[1], took() == "")
            W.glass = false
        end
        -- the window itself (its close box, window box, pins and edges ask it): through a see-through layer yes, off it,
        -- under a menu or with a parent of its own no
        if which == "new" then
            W.x, W.y = 100, 200
            W.glass = true
            check("PTR the window answers through a see-through layer", win:pointerOn() == true)
            W.x = 250
            check("PTR but not where the window is not", win:pointerOn() == false)
            W.x, W.over = 100, true
            check("PTR and not under a menu under that layer", win:pointerOn() == false)
            W.over, win.parent = false, {}
            check("PTR a window inside another keeps the engine's answer", win:pointerOn() == false)
            W.glass, win.parent = false, nil
        end
        -- More opens a menu under the pointer; the second click is the menu's, which shuts on it
        click(130, 10); W.over = true; frame(3); press(); frame(3); W.down = false; frame(1); W.over = false; frame(3)
        fault(which, "PTR a second click on the menu More opened does not open another", took() == "MORE")
        -- the same as one tap shorter than a frame on the menu
        W.x, W.y = 130, 10; W.over = true; frame(3); env._leftPressN = env._leftPressN + 1; frame(1); W.over = false; frame(3)
        fault(which, "PTR a short tap on a menu over More is not the card's", took() == "")
        env._leftPressN = env._leftPressN + 1; frame(3)
        check("PTR " .. which .. ": a tap shorter than a frame on More", took() == "MORE")
        -- a press on the card's bare part let go on a heading
        W.x, W.y = 50, 300; frame(2); press(); frame(2); W.x, W.y = 50, 108; frame(2); W.down = false; frame(2)
        if which == "new" then check("PTR a press that began on the card, let go on a heading, works as before", took() == "fold") else took() end
        -- a press that opened the card (still down on its first frame) and is let go on Eat
        card._ptrDown, card._ptrOwn = nil, nil
        W.x, W.y = 80, 10; press(); frame(3); W.down = false; frame(2)
        if which == "new" then check("PTR the press that opened the card presses nothing on it", took() == "") else took() end
        -- the scrollbar's drag goes on when the pointer leaves the card
        card._sb.dragging = true; sbMoves = 0; W.x, W.y = 260, 300; press(); frame(3)
        check("PTR " .. which .. ": the scrollbar follows a drag off the card", sbMoves >= 3, sbMoves)
        card._sb.dragging = false; W.down = false; frame(2); done = {}
    end)
end

-- ---------------------------------------------------------------------------
-- WASH, FOLD, PREVIEW: ItemCard's other functions
-- ---------------------------------------------------------------------------
each("ItemCard.lua", function(which, s)
    local q = {}
    local main, bag = {}, {}
    main.getSoapList = function() return {} end
    main.getFirstTagRecurse = function() return "needle" end
    local function mk(cont) return { getContainer = function() return cont end } end
    local player = { getInventory = function() return main end }
    local env = { getSpecificPlayer = function() return player end, VERB_DISPATCH = {}, waterInReach = function() return "sink" end, note = noop,
        ISInventoryPaneContextMenu = {
            transferIfNeeded = function(_, it) if it:getContainer() ~= main then q[#q + 1] = "move" end end,
            removePatch = function() q[#q + 1] = "brought over, patch off" end },
        ISWorldObjectContextMenu = { onWashClothing = function() q[#q + 1] = "wash" end },
        ISTimedActionQueue = { add = function(a) q[#q + 1] = a end }, ISRemovePatch = { new = function() return "patch off, nothing brought" end },
        ItemTag = {}, findClothingMaterials = noop, safeGet = safeGet, ZeD = { ItemDetail = {} }, ZeD_ItemCard = {}, print = noop }
    load("wash", between(s, "VERB_DISPATCH.wash = function(card)", "\n-- -----"), env)()
    env.VERB_DISPATCH.wash({ playerNum = 0, item = mk(bag) })
    fault(which, "WASH a shirt in a bag is brought over, then washed", table.concat(q, ",") == "move,wash", table.concat(q, ","))
    q = {}
    env.VERB_DISPATCH.wash({ playerNum = 0, item = mk(main) })
    check("WASH " .. which .. ": a shirt in the main inventory is only washed", table.concat(q, ",") == "wash", table.concat(q, ","))
    q = {}
    load("zone", fn(s, "function ZeD_ItemCard:_onZonePress(") .. "\n" .. fn(s, "function ZeD.ItemDetail.dispatchZoneAction("), env)()
    local shirt = obj({ getCoveredParts = function() return arr({ "arm" }) end, getPatchType = "patch" })
    env.ZeD_ItemCard._onZonePress({ item = shirt, playerNum = 0 }, 1, { dock = true })
    env.ZeD.ItemDetail.dispatchZoneAction(player, shirt, "arm", "remove-patch")
    fault(which, "WASH a patch comes off by the game's own, needle and garment brought over",
        #q == 2 and q[1] == q[2] and q[1] == "brought over, patch off", q[1])

    -- FOLD
    local md = {}
    env.getSpecificPlayer = function() return { getModData = function() return md end } end
    load("fold", fn(s, "function ZeD_ItemCard:_loadFoldStates()") .. "\n" .. fn(s, "function ZeD_ItemCard:_toggleFold(key)"), env)()
    local function card()
        return setmetatable({ playerNum = 0, mode = "drawer", _contentH = 100, _scrollPixels = 0,
            getHeight = function() return 400 end }, { __index = env.ZeD_ItemCard })
    end
    local function open(c) return c._foldStates.facts_defense ~= false end   -- (as ItemCardOrganism draws it)
    local c = card(); c:_loadFoldStates()
    check("FOLD " .. which .. ": the Defense facts start open", open(c))
    c:_toggleFold("facts_defense")
    fault(which, "FOLD the first press shuts them", not open(c))
    md.ZeD_fold_facts_defense = false
    local c2 = card(); c2:_loadFoldStates()
    fault(which, "FOLD the next garment's card has them shut too", not open(c2))
    c2:_toggleFold("clothing_zones")
    check("FOLD " .. which .. ": the zones' heading folds on one press", c2._foldStates.clothing_zones == false)

    -- PREVIEW
    local kind = "Food"
    local e2 = { safeGet = safeGet, getItemCategory = function() return kind end, instanceof = function() return false end,
        getText = function(k) return "fr:" .. k end, getCore = noop,
        ZeD = { T = { positive = 1, warning = 2, danger = 3, info = 4 }, tr = function(k) return "fr:" .. k end, ItemCard = {}, Atoms = { ammoOf = noop } } }
    load("facts", between(s, "local function formatWeapon(item)", "local function getNutritionForItem("), e2)()
    local function rows(it) local r = {}; for _, f in ipairs((e2.ZeD.itemFacts(it))) do r[f.label] = f.value end; return r end
    local f15 = -0.15000000596046448
    local r = rows(obj({ getHungerChange = f15, getThirstChange = -0.10000000149011612, getUnhappyChange = 10, getBoredomChange = -5, isCooked = true }))
    fault(which, "PREVIEW a hunger of -15 reads -15, in the player's language", r["fr:Tooltip_food_Hunger"] == "-15", r.Hunger)
    fault(which, "PREVIEW a thirst of -10 reads -10", r["fr:Tooltip_food_Thirst"] == "-10", r.Thirst)
    fault(which, "PREVIEW unhappiness and boredom have a row each", r["fr:Tooltip_food_Unhappiness"] == "+10" and r["fr:Tooltip_food_Boredom"] == "-5", r.Boredom)
    local known = true
    for l, v in pairs(r) do if not l:find("^fr:") or (type(v) == "string" and v:find("^%a") and not v:find("^fr:")) then known = false end end
    fault(which, "PREVIEW no English word left on a food", known)
    r = rows(obj({ getHungerChange = -0.25, getThirstChange = 0, getUnhappyChange = 0, getBoredomChange = 0 }))
    check("PREVIEW " .. which .. ": -25 reads -25 and a nought has no row",
        (r["fr:Tooltip_food_Hunger"] or r.Hunger) == "-25" and r["fr:Tooltip_food_Thirst"] == nil and r.Thirst == nil)
    kind = "Weapon"
    r = rows(obj({ getMinDamage = 1, getMaxDamage = 2, getBaseSpeed = 0.5 }))
    check("PREVIEW " .. which .. ": a weapon's damage", (r["fr:Tooltip_weapon_Damage"] or r.Damage) == "1.0 - 2.0")
    kind = "Fluid"
    r = rows(obj({ getFluidContainer = obj({ getAmount = 1, getCapacity = 2, getProperties = obj({ getHungerChange = f15, getUnhappyChange = 20 }) }), getHungerChange = -0.5 }))
    fault(which, "PREVIEW a drink: its own hunger once, its unhappiness by name",
        r["fr:Tooltip_food_Hunger"] == "-15" and r["fr:Tooltip_food_Unhappiness"] == "+20", r.Boredom)
    kind = "Drainable"
    local tenth = 0.10000000149011612   -- (a tenth, as the game's float comes over)
    local function uses(left, delta, most)
        local rr = rows(obj({ getCurrentUsesFloat = left, getUseDelta = delta, getMaxUses = most }))
        return rr["fr:Attributes_Type_Uses"] or rr.Uses      -- (cards-4: in the player's language)
    end
    fault(which, "PREVIEW a full one of ten uses reads 10/10", uses(1, tenth, 10) == "10/10", uses(1, tenth, 10))
    check("PREVIEW " .. which .. ": a use of a quarter, three left", uses(0.75, 0.25, 4) == "3/4", uses(0.75, 0.25, 4))
    check("PREVIEW " .. which .. ": a use of 0.15 holds six, as the game counts", uses(0.90000003576278687, 0.15000000596046448, 6) == "6/6",
        uses(0.90000003576278687, 0.15000000596046448, 6))
    -- (Dec 23 2026: the last words that were English in every language)
    e2.ZeD.SkillsTab = { perkName = function(id) return "fr:perk " .. id end }
    local function english(rr)
        for l, v in pairs(rr) do if not l:find("^fr:") or (type(v) == "string" and v:find("^%a") and not v:find("^fr:")) then return l .. " = " .. tostring(v) end end
    end
    kind = "Weapon"
    r = rows(obj({ getMinDamage = 1, getMaxDamage = 2, getTreeDamage = 35 }))
    fault(which, "PREVIEW an axe's tree damage has a name in the player's language", r["fr:UI_ZeD_Card_TreeDamage"] == "35" and not english(r), english(r))
    kind = "Fluid"
    r = rows(obj({ getFluidContainer = obj({ getAmount = 1, getCapacity = 2, getPrimaryFluid = obj({ getTranslatedName = "fr:water" }) }) }))
    fault(which, "PREVIEW ... a bottle's contents", r["fr:UI_ZeD_Card_Contents"] == "fr:water" and not english(r), english(r))
    kind = "Food"
    r = rows(obj({ isBadCold = true }))
    fault(which, "PREVIEW ... a food that is bad cold", r["fr:UI_ZeD_Map_NoteDefault"] == "fr:UI_ZeD_Card_BadCold" and not english(r), english(r))
    kind = "Literature"
    r = rows(obj({ getSkillTrained = "Electricity", getLvlSkillTrained = 1, getMaxLevelTrained = 2 }))
    fault(which, "PREVIEW ... a skill book's skill as the game names it, and its levels",
        r["fr:IGUI_Skill"] == "fr:perk Electricity" and r["fr:UI_ZeD_Card_MaxLevel"] == 2 and not english(r), english(r))
    r = rows(obj({ getSkillTrained = "", getNumberOfPages = 10 }))
    fault(which, "PREVIEW a notebook has no Skill row with nothing in it", r["fr:IGUI_Skill"] == nil and r["fr:UI_ZeD_Loot_Pages"] == "0/10")
    -- (a padlock gets a key's number as it is made, another each time the preview makes one: "Key ID 4830221", in English)
    kind = "Key"
    r = rows(obj({ getKeyId = 4830221 }))
    fault(which, "PREVIEW a padlock's number is no row", not english(r), english(r))
    -- the words each formatter writes: every label has an entry
    local text = between(s, "local function formatWeapon(item)", "local function getStatsForItem(item)")
    local LAB = e2.ZeD.ItemCard.FACT_LABELS or {}
    local none = {}
    for w in text:gmatch('label="([^"]+)"') do if not LAB[w] then none[#none + 1] = w end end
    fault(which, "PREVIEW every label has its word", #none == 0, table.concat(none, ", "))
end)
do  -- every word of the preview is one the game or ZeD has
    local s = src("ItemCard.lua")
    local text = between(s, "ZeD.ItemCard.FACT_LABELS = {", "ZeD.itemFacts = function")
    local ui, n = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json"), 0
    for k in text:gmatch('"(UI_ZeD_[%w_]+)"') do
        n = n + 1
        check("PREVIEW ZeD has " .. k, ui:find('"' .. k .. '"', 1, true) ~= nil)
    end
    check("PREVIEW (its ZeD words were read)", n > 3, n)
end

-- ---------------------------------------------------------------------------
-- FACTS: the real ItemFactsPanel
-- ---------------------------------------------------------------------------
each("ItemFactsPanel.lua", function(which, s)
    local players = { [0] = "p0", [1] = "p1" }
    local logged = {}
    local env = { require = noop, getText = function(k) return k end, getTextOrNull = noop, getPlayer = function() return "p0" end,
        getSpecificPlayer = function(n) return players[n] end, instanceof = function(o, c) return o._cls ~= nil and o._cls()[c] == true end,
        ZeD = { Atoms = { safeGet = safeGet, loadText = tostring }, tr = function(k, a) return a ~= nil and (k .. ":" .. tostring(a)) or k end,
                logOnce = function(k) logged[k] = true end, seesNutrition = function() return false end } }
    load("ifp", s, env)()
    local M = env.ZeD.ItemFactsPanel
    local function row(p, label)
        for _, g in ipairs(p and p.groups or {}) do for _, r in ipairs(g.rows) do if r.label == label then return r.value end end end
    end
    local lighter = obj({ _cls = function() return { DrainableComboItem = true } end, getCurrentUsesFloat = 0.62 })
    local okL, p = pcall(M.factsFor, lighter, 0)
    fault(which, "FACTS a lighter's Remaining", okL and row(p, "IGUI_invpanel_Remaining") == "62%")
    local function food(offAge, fresh)
        return obj({ _cls = function() return { Food = true } end, isFresh = fresh, getOffAge = offAge, getOffAgeMax = offAge + 1 })
    end
    local function freshRow(it) return row(M.NutritionFacts(it, 0), "Tooltip_food_Fresh") end
    env.ZeD.SkillsTab = { perkName = function(id) return "perk " .. id end }
    fault(which, "FACTS a book's skill as the game names it", row(M.ReadingFacts(obj({ _cls = function() return { Literature = true } end, getSkillTrained = "Electricity", getLvlSkillTrained = 1, getMaxLevelTrained = 2 }), 0),
        "IGUI_Skill") == "perk Electricity")
    check("FACTS " .. which .. ": a magazine has none", row(M.ReadingFacts(obj({ _cls = function() return { Literature = true } end, getSkillTrained = "" }), 0), "IGUI_Skill") == "-")
    fault(which, "FACTS no Fresh on chips that never go off", freshRow(food(1000000000, true)) == nil)
    check("FACTS " .. which .. ": an apple is Fresh", freshRow(food(5, true)) == "Tooltip_food_Fresh")
    check("FACTS " .. which .. ": and Stale after", freshRow(food(5, false)) == "Tooltip_food_Stale")
    -- a pot of water swung by player 2
    env.ZeD.ItemMeter = { fluidOf = function(it) return safeGet(it, "getFluidContainer") end }
    local water = obj({ getCapacity = 1, getAmount = 1, isEmpty = true })
    local pot = obj({ _cls = function() return { HandWeapon = true } end, getFluidContainer = function() return water end,
        getConditionLowerChance = 10, getConditionMax = 10, getMaintenanceMod = function(_, _, chr) return chr == "p1" and 7 or 2 end })
    if string.find(s, "UI_ZeD_Card_WearHit", 1, true) then   -- (1.2's row: the stable line's facts have no wear chance)
    fault(which, "FACTS player 2's pot wears by his own Maintenance", row(M.factsFor(pot, 1), "UI_ZeD_Card_WearHit") == "UI_ZeD_Card_OneIn:17")
    check("FACTS " .. which .. ": player 1's by his", row(M.factsFor(pot, 0), "UI_ZeD_Card_WearHit") == "UI_ZeD_Card_OneIn:12")
    end
    table.insert(M._registry, 1, { key = "boom", factory = function() error("boom") end })
    local ok, r = pcall(M.factsFor, pot, 0)
    fault(which, "FACTS an add-on's factory that throws is passed over", ok and r ~= nil and r._key == "liquid", r)
    if which == "new" then check("FACTS ... and is said once in the log", logged["item facts boom"] == true) end
end)
each("ItemCardOrganism.lua", function(which, s)
    local env = { safeGet = safeGet, ZeD = {} }
    load("probe", fn(s, "local function liveProbe(item, m, out)") .. "\nPROBE = liveProbe\n", env)()
    local u = 0.5
    local it = obj({ getCurrentUsesFloat = function() return u end })
    local a, b = {}, {}
    env.PROBE(it, { pUses = true }, a); u = 0.4; env.PROBE(it, { pUses = true }, b)
    fault(which, "FACTS a drained lighter's card is built again at once", a[4] ~= b[4], a[4])
end)

-- ---------------------------------------------------------------------------
-- TIPS: the recorder's swaps
-- ---------------------------------------------------------------------------
each("ItemTipRows.lua", function(which, s)
    local env = {}
    load("slots", "local A = nil\nlocal SPECIAL = {}\n" .. between(s, "local function silent() end", "-- A layout method: always passed on")
        .. "\nADD, ON, OFF, DRAW = addSlot, slotsOn, slotsOff, drawSlot\n", env)()
    local calls = 0
    local class = { DrawText = function() calls = calls + 1 end }
    env.ADD(class, "DrawText", env.DRAW("DrawText"))
    local game = class.DrawText
    env.ON(); class.DrawText({}); env.OFF()
    check("TIPS " .. which .. ": swapped in, passed on, put back", calls == 1 and class.DrawText == game, calls)
    env.ON(); local kept = class.DrawText; env.OFF(); class.DrawText = kept   -- (a mod saved ours and puts it back later)
    env.ON()
    calls = 0
    local ok = pcall(class.DrawText, {})
    fault(which, "TIPS ours put back by a mod still draws the game's text", ok and calls == 1, calls)
end)
if readFile(ROOT .. DIR .. "ItemTipRows.lua") then check("TIPS a reading asked for inside a reading does nothing",
    fn(src("ItemTipRows.lua"), "function R._read(item, player)"):find("if A then return true, nil, nil end", 1, true) ~= nil) end

-- ---------------------------------------------------------------------------
-- EQUIP
-- ---------------------------------------------------------------------------
local function worn(list)
    local l = {}
    for i, w in ipairs(list) do l[i] = { getItem = function() return w[1] end, getLocation = function() return w[2] end } end
    return arr(l)
end
local cap = obj({ getDisplayName = "Cap", isHidden = false })
local wound = obj({ getDisplayName = "Wound", isHidden = true })
local jacket = obj({ getDisplayName = "Jacket", isHidden = false })
local scarf = obj({ getDisplayName = "Scarf", isHidden = false })
local function wearer(list)
    return { getWornItems = function() return worn(list) end, getPrimaryHandItem = noop, getSecondaryHandItem = noop, isFemale = function() return false end }
end
local WORN = { { wound, "base:wound" }, { cap, "base:legs5" }, { jacket, "base:Jacket_Bulky" }, { scarf, "base:scarf" } }
each("EquipmentTab.lua", function(which, s)
    local acts = {}
    local env = { getTimestampMs = clock, getTexture = noop, getMouseX = function() return 0 end, getMouseY = function() return 0 end,
        ISInventoryPaneContextMenu = { unequipItem = function() acts[#acts + 1] = "put away" end },
        ZeD = { Atoms = { safeGet = safeGet }, EquipmentTab = {}, Belt = { detach = function() acts[#acts + 1] = "unhooked" end }, tr = function(k) return k end } }
    load("equip", between(s, "local EQUIP_GROUPS = {", "-- ============================================================================\n-- LAYOUT CONSTANTS") .. "\n"
        .. between(s, "local safeGet = ZeD.Atoms.safeGet\n\n-- Condition ratio", "-- ============================================================================\n-- DATA GATHERING")
        .. "\n" .. fn(s, "function ZeD.EquipmentTab.gatherData(playerObj)") .. "\n" .. fn(s, "function ZeD.EquipmentTab.dragRelease(win, panel)"), env)()
    local E = env.ZeD.EquipmentTab
    local d = E.gatherData(wearer(WORN))
    local where = {}
    for _, g in ipairs(d.groups) do for _, sl in ipairs(g.slots) do if sl.item then where[sl.item] = { g = g.id, sl = sl } end end end
    fault(which, "EQUIP a cap worn at Legs5 has a row", where[cap] ~= nil)
    check("EQUIP " .. which .. ": the jacket and the scarf keep theirs", where[jacket] ~= nil and where[jacket].sl.type == "OUT" and where[scarf].sl.type == "SCF")
    check("EQUIP " .. which .. ": the game's hidden wound has none", where[wound] == nil)
    if which == "new" and where[cap] then
        check("EQUIP its row: the torso's, by ZeD's word, no slot of its own", where[cap].g == "torso" and where[cap].sl.layerOf ~= nil
            and E.shortOf(where[cap].sl) == "UI_ZeD_Doll_Torso", E.shortOf(where[cap].sl))
        local n = 0
        for _, g in ipairs(E.gatherData(wearer({ { jacket, "base:jacket" } })).groups) do n = n + #g.slots end
        check("EQUIP with nothing odd worn the slots are the 23 of old", n == 23, n)
    end
    -- the double-click: two presses, each let go on a later frame
    local bat = obj({ getAttachedSlot = 1 })
    local hammer = obj({ getAttachedSlot = -1 })
    local function dbl(win, zone)
        for _ = 1, 2 do
            local pend = true
            win._equipPress = zone
            win._equipDrag = { isActive = function() return false end, isPending = function() return pend end, cancel = function() pend = false end }
            NOW = NOW + 60
            E.dragRelease(win, {})
            NOW = NOW + 60
        end
        local r = table.concat(acts, ","); acts = {}; NOW = NOW + 1000
        return r
    end
    fault(which, "EQUIP a double-click on the Main hand puts a drawn belt weapon away", dbl({}, { type = "PRI", item = bat }) == "put away")
    fault(which, "EQUIP ... and on the doll's Main box", dbl({}, { type = "doll:main", item = bat }) == "put away")
    check("EQUIP " .. which .. ": a weapon never on the belt is put away", dbl({}, { type = "PRI", item = hammer }) == "put away")
    check("EQUIP " .. which .. ": a belt box's thing still comes off the belt", dbl({}, { type = "doll:belt1", item = bat }) == "unhooked")
    local bw = {}
    E.beltRowClick(bw, { item = bat }); NOW = NOW + 100; E.beltRowClick(bw, { item = bat })
    check("EQUIP " .. which .. ": the belt row's own double-click unhooks", table.concat(acts, ",") == "unhooked"); acts = {}

    -- the scroll: 40 rows of 20 in a view of 200, the map a frame late as in the tab
    local body = "return function(win, scroll, needsScroll, totalH, scrollH, scrollY, T)\n"
        .. between(s, "    -- Gamepad scroll-follow", "    local scrollOff = 0\n") .. "\nend"
    local pad = false   -- (the controller's marks show: the tab's own eqFocus)
    local follow = load("follow", body, { eqFocus = function(w, id) return pad and id ~= nil and w._gpFocusedEquipSlot == id and w or nil end })()
    local scroll = { scrollPos = 0 }
    function scroll:setScrollPos(p) self.scrollPos = math.max(0, math.min(1, p)) end
    local win, tall = {}, 800
    local function frame()
        follow(win, scroll, true, tall, 200, 0, { rowH = 20 })
        local off = math.floor(scroll.scrollPos * (tall - 200) + 0.0001)
        for i = 1, 40 do win._equipSlotYMap["r" .. i] = (i - 1) * 20 - off end
        if win._equipSlotHMap then win._equipSlotHMap.r30 = 34 end
        return off
    end
    frame(); frame()
    win._gpFocusedEquipSlot = "r20"
    frame(); frame()
    local at = frame()
    check("EQUIP " .. which .. ": the focused row is brought in", at == 200, at)
    scroll:setScrollPos(0); frame(); frame(); at = frame()   -- (the wheel, back to the top)
    fault(which, "EQUIP the wheel goes past the focused row and stays", at == 0, at)
    win._gpFocusedEquipSlot = "r21"; frame(); frame(); at = frame()
    check("EQUIP " .. which .. ": the next move of the focus follows again", at == 220, at)
    win._gpFocusedEquipSlot = "r30"; frame(); frame(); at = frame()
    fault(which, "EQUIP a row higher than the rest is brought in whole", at >= 413 and at <= 414, at)   -- (a pixel for the rounding)
    win._gpFocusedEquipSlot = "__disclosure"; frame(); scroll:setScrollPos(0); frame()
    win._gpFocusedEquipSlot = "r30"; frame(); frame(); at = frame()
    check("EQUIP " .. which .. ": back from the heading to the same row follows", at >= 400, at)
    -- a heading at the top of the view, and its group opened below it by the controller
    pad = true
    win._gpFocusedEquipSlot = "r1"; frame(); frame()
    scroll:setScrollPos(1); frame(); win._gpFocusedEquipSlot = "r16"; frame(); frame()
    tall = 960
    frame(); frame(); at = frame()
    check("EQUIP " .. which .. ": the heading the controller opens stays in view", at <= 300 and at + 200 >= 320, at)
    -- the pointer in use: wheeled away from the focused row, a group that opens does not pull the view back to it
    pad = false
    scroll:setScrollPos(0); frame(); tall = 1000
    frame(); frame(); at = frame()
    fault(which, "EQUIP under the pointer the view stays when a group opens", at == 0, at)
end)
-- SkillsTab: a training group the controller opens keeps its heading in view too
each("SkillsTab.lua", function(which, s)
    if which == "old" then return end
    local body = "return function(win, scroll, needsScroll, totalContentH, scrollH, scrollY, focusedTrainingId, lastTrainingZones)\n"
        .. "local focusedSkillName, focusedStopId, lastSkillRowZones, lastStops, lastStopN = nil, nil, {}, {}, 0\n"
        .. between(s, "    local _focKey = focusedSkillName", "    panel:setStencilRect(x, scrollY, contentW, scrollH)") .. "\nend"
    local pad = true
    local env = { ZeD = { Input = { Focus = { liveZone = function() return pad and { zone = "charTabContent" } or nil end } } } }
    local follow = load("skillsFollow", body, env)()
    local scroll = { scrollPos = 0 }
    function scroll:setScrollPos(p) self.scrollPos = math.max(0, math.min(1, p)) end
    local win, tall, foc, zones = {}, 800, nil, {}
    local function frame()
        follow(win, scroll, true, tall, 200, 0, foc, zones)
        local off = math.floor(scroll.scrollPos * (tall - 200) + 0.0001)
        for i = 1, 40 do zones[i] = { id = "g" .. i, y = (i - 1) * 20 - off, h = 20 } end
        return off
    end
    frame()
    scroll:setScrollPos(1); frame(); foc = "g16"; frame(); frame()
    tall = 960
    frame(); frame()
    local at = frame()
    check("SKILLS the group the controller opens stays in view", at <= 300 and at + 200 >= 320, at)
    pad = false
    scroll:setScrollPos(0); frame(); tall = 1000
    frame(); frame(); at = frame()
    check("SKILLS under the pointer the view stays when a group opens", at == 0, at)
end)
each("EquipDoll.lua", function(which, s)
    local env = { require = noop, ZeD = {} }
    load("doll", between(s, "ZeD = ZeD or {}\nZeD.EquipDoll", "-- The items behind a doll slot key"), env)()
    local D = env.ZeD.EquipDoll
    for _, bands in ipairs({ true, false }) do
        local d = D.gather(wearer(WORN), 0, bands)
        fault(which, "EQUIP the doll shows the cap in Torso" .. (bands and " (the bands)" or ""), d.slots.torso.items[1] == cap)
        check("EQUIP " .. which .. ": the doll's jacket and scarf", d.slots.outer.items[1] == jacket and d.slots.neck.items[1] == scarf and #d.slots.outer.items == 1)
        local n = 0
        for _, sl in pairs(d.slots) do for _, it in ipairs(sl.items) do if it == wound then n = n + 1 end end end
        check("EQUIP " .. which .. ": the doll shows no wound", n == 0)
    end
end)

-- ---------------------------------------------------------------------------
-- IDENTITY, HEALTH, LOOT, PINS
-- ---------------------------------------------------------------------------
each("IdentityTab.lua", function(which, s)
    local env = { getText = function(k) return k end, ZeD = { tr = function(k) return k end } }
    load("hair", fn(s, "local function getBodyHairName(char)") .. "\nHAIR = getBodyHairName\n", env)()
    local function hair(i, woman)
        return env.HAIR({ isFemale = function() return woman == true end, getHumanVisual = function() return { getBodyHairIndex = function() return i end } end })
    end
    fault(which, "IDENTITY chest hair reads Yes", hair(0) == "UI_Yes", hair(0))
    check("IDENTITY " .. which .. ": none reads None", hair(-1) == "IGUI_None")
    check("IDENTITY " .. which .. ": a mod's heavier one", hair(3) == "UI_ZeD_Identity_BodyHairHeavy")
    check("IDENTITY " .. which .. ": a woman whose maker had the man's box ticked reads None", hair(0, true) == "IGUI_None")
end)
each("ZeD_HealthPartLines.lua", function(which, s)
    local env = { L = {}, getText = function(k) return k == "IGUI_health_DebugInvisibleStiffness" and "(Debug - NO EFFECT!)" or k end }
    load("lines", between(s, "local MAX_LINES = 8", "-- true when a mod's function draws the list") .. "\n"
        .. between(s, "local out, partName = nil, nil", "local function nothing()") .. "\nout = {}\nOUT, WRITE = out, write\n", env)()
    local function w(t) env.WRITE(nil, t, 0, 0, 0.9, 0.3, 0.3) end
    w("- (Debug - NO EFFECT!) 12.3/100"); w("- (Debug) 12.3/100")
    fault(which, "HEALTH the game's debug stiffness lines are not a mod's", #env.OUT == 0, #env.OUT)
    w("- IGUI_health_Bleeding")
    local n = #env.OUT
    w("- Amputated (left)")
    check("HEALTH " .. which .. ": a mod's line is kept, the game's Bleeding is not", #env.OUT == n + 1 and env.OUT[n + 1].text == "Amputated (left)")
end)
each("ZeD_LootCard.lua", function(which, s)
    local env = { require = noop, getText = function(k) return k end, instanceof = function(o, c) return o._cls ~= nil and o._cls()[c] == true end,
        LC = {}, ZeD = { tr = function(k) return k end } }
    load("loot", between(s, "local function safe(o, m, ...)", "    -- the item's one bar (ItemMeter.lua)") .. "\nreturn f\nend\n", env)()
    local function tag(offAge, fresh)
        local f = env.LC.facts(obj({ _cls = function() return { Food = true } end, isFresh = fresh, getOffAge = offAge, getOffAgeMax = offAge + 1 }))
        return f.tags[1] and f.tags[1][1] or nil
    end
    fault(which, "LOOT no Fresh tag on chips", tag(1000000000, true) == nil)
    check("LOOT " .. which .. ": an apple's Fresh and Stale", tag(5, true) == "Tooltip_food_Fresh" and tag(5, false) == "Tooltip_food_Stale")
end)
each("ZeD_Pins.lua", function(which, s)
    local env = { ZeD = {} }
    load("pin", fn(s, "local function itemLine(k, it, T") .. "\nLINE = itemLine\n", env)()
    local function book(n)
        return { getNumberOfPages = function() return 220 end, getAlreadyReadPages = function() return n end, getFullType = function() return "Base.BookCarpentry1" end }
    end
    local T = { positive = "green", accent = "blue" }
    local function who(n) return { getAlreadyReadPages = function(_, ft) return ft == "Base.BookCarpentry1" and n or 0 end } end
    local _, a, b, c = env.LINE("book", book(0), T, who(220))
    fault(which, "PINS a second copy of a book read to the end reads 220 of 220", a == 220 and b == 220 and c == "green", a)
    _, a = env.LINE("book", book(220), T, who(0))
    fault(which, "PINS a copy someone else finished reads 0", a == 0, a)
    _, a, b, c = env.LINE("book", book(48), T, who(48))
    check("PINS " .. which .. ": a book half read", a == 48 and b == 220 and c == "blue", a)
end)

-- ---------------------------------------------------------------------------
-- PUTBACK: the real file on a small queue
-- ---------------------------------------------------------------------------
each("ZeD_PutBack.lua", function(which, s)
    local ticks, queue = {}, {}
    local main
    local function cont(ty, x, y, mine)
        local c = { items = {} }
        function c:getType() return ty end
        function c:getItems() return arr(self.items) end
        function c:isInCharacterInventory() return mine == true or self == main end
        function c:getOutermostContainer() return self end
        function c:getVehiclePart() return ty == "TruckBed" and {} or nil end
        function c:getWorldItem() return self.wi end      -- (a bag on the ground: cards-2)
        function c:getContainingItem() return self.of end
        function c:getSquare() return x and { getX = function() return x end, getY = function() return y end, getZ = function() return 0 end } or nil end
        return c
    end
    local function move(it, a, b)
        for i, v in ipairs(a.items) do if v == it then table.remove(a.items, i) break end end
        if b then b.items[#b.items + 1] = it end
        it.c = b
    end
    main = cont("none")
    local chr = { x = 10.5, y = 10.5 }
    function chr:getX() return self.x end
    function chr:getY() return self.y end
    function chr:getZ() return 0 end
    function chr:isLocalPlayer() return true end
    function chr:getInventory() return main end
    function chr:getPrimaryHandItem() return nil end
    function chr:getSecondaryHandItem() return nil end
    function chr:isEquippedClothing() return false end
    function chr:isAttachedItem() return false end
    local Q = { add = function(a) queue[#queue + 1] = a end, onCompleted = noop, resetQueue = noop }
    local env = { require = noop, print = noop, getTimestampMs = clock, instanceof = function() return true end,
        Events = { OnTick = { Add = function(f) ticks[#ticks + 1] = f end }, OnGameBoot = { Add = noop } },
        ISTimedActionQueue = Q, ISInventoryTransferAction = { new = function(_, c, it, a, b)
            return { Type = "ISInventoryTransferAction", character = c, item = it, srcContainer = a, destContainer = b } end },
        ZeD = { Safe = { on = function() return false end }, Settings = { putBackOn = function() return true end } } }
    load("pb", s, env)()
    local function tick() NOW = NOW + 8; for _, f in ipairs(ticks) do f() end end
    local function thing(c, name)
        local it = { c = c, getContainer = function(self) return self.c end, getFullType = function() return name end }
        c.items[#c.items + 1] = it
        return it
    end
    -- the queue run to its end: a move moves, an action does its own
    local function run()
        while #queue > 0 do
            local a = table.remove(queue, 1)
            if a.destContainer then move(a.item, a.srcContainer, a.destContainer) end
            if a.act then a.act() end
            Q.onCompleted(Q, a)
            tick()
        end
    end
    local function transfer(it, a, b) return env.ISInventoryTransferAction:new(chr, it, a, b) end
    -- a map read out of a container, the paper folded where he stands then: is it back in there?
    local function readMap(ty, x, walk)
        local crate = cont(ty, x, 10, ty == "Bag")
        local map = thing(crate, "Map")
        tick()
        Q.add(transfer(map, crate, main))
        Q.add({ Type = "ISReadMapItem", character = chr, item = map, _zedBackLater = true })
        run()
        chr.x = chr.x + walk
        env.ZeD.PutBack.release(map)
        run()
        chr.x = chr.x - walk
        local r = map.c == crate
        if map.c == main then move(map, main, nil) end
        return r
    end
    fault(which, "PUTBACK a map is not filed into a crate 15 tiles off", readMap("crate", 11, 15) == false)
    check("PUTBACK " .. which .. ": the crate beside him gets its map back", readMap("crate", 11, 0))
    check("PUTBACK " .. which .. ": and from two steps off", readMap("crate", 11, 2))
    check("PUTBACK " .. which .. ": a bag on him, wherever he walks", readMap("Bag", nil, 40))
    check("PUTBACK " .. which .. ": a trunk, asked from the car's middle", readMap("TruckBed", 16, 0))
    fault(which, "PUTBACK a trunk down the street gets nothing", readMap("TruckBed", 16, -20) == false)
    -- two things grabbed, and before they land a food eaten out of the fridge
    local shelf, fridge = cont("shelves", 11, 10), cont("fridge", 9, 10)
    local a, b, pie = thing(shelf, "A"), thing(shelf, "B"), thing(fridge, "Pie")
    tick()
    Q.add(transfer(a, shelf, main)); Q.add(transfer(b, shelf, main))
    tick(); tick()
    Q.add(transfer(pie, fridge, main))
    Q.add({ Type = "ISEatFoodAction", character = chr, item = pie, act = function() move(pie, main, nil) end })
    run()
    fault(which, "PUTBACK what he grabbed stays on him after the meal", a.c == main and b.c == main)
    -- an opened can still goes back where the can was
    local can = thing(fridge, "Can")
    local opened
    tick()
    Q.add(transfer(can, fridge, main))
    Q.add({ Type = "ISOpenCan", character = chr, item = can, act = function() move(can, main, nil); opened = thing(main, "OpenCan") end })
    run()
    check("PUTBACK " .. which .. ": an opened can goes back in the can's place", opened.c == fridge)
end)

-- ---------------------------------------------------------------------------
-- WORLD
-- ---------------------------------------------------------------------------
each("ZeD_WorldWindow.lua", function(which, s)
    -- the kept width, opened thirty times over
    local function opens(scale, invU)
        local T = { scale = scale, px = function(v) return math.floor(v * scale + 0.5) end }
        local env = { CONTAINER_STRIP_W = 36, ACTION_TAB_STRIP_W = 36, fitWorldToScreen = noop,
            ZeD = { T = T, screenOf = function() return 5000, 3000, 0, 0 end } }
        load("aws", fn(s, "local function applyWorldState(win, ws)") .. "\nAPPLY = applyWorldState\n", env)()
        local ws, first, last = { w = 72 + invU, h = 600, x = 40, y = 60 }, nil, nil
        for _ = 1, 30 do
            local win = { _maxWinW = 2500 }
            function win:setX(v) self.x = v end
            function win:setY(v) self.y = v end
            function win:setWidth(v) self.w = v end
            function win:setHeight(v) self.h = v end
            function win:getX() return self.x end
            env.APPLY(win, ws)
            -- the first frame measures it against the fresh-open width, the next ones against its own
            win._baseInvW = 372
            for _ = 1, 3 do
                local want = T.px(36) + T.px(win._baseInvW) + T.px(36)
                if win.w ~= want then win._baseInvW = (win.w - 2 * T.px(36)) / T.scale end
            end
            ws.w = 72 + win._baseInvW
            first, last = first or win.w, win.w
        end
        return first, last
    end
    for _, c in ipairs({ { 0.85, 340 }, { 1.15, 250 }, { 1.4815, 300 }, { 2.0125, 380 } }) do
        local a, b = opens(c[1], c[2])
        fault(which, "WORLD the window's width stands after thirty opens at " .. c[1], a == b, a .. " -> " .. b)
    end
    local a, b = opens(1, 340)
    check("WORLD " .. which .. ": and at 1.0", a == b and a == 412, a .. " -> " .. b)

    -- what is in reach: a body, a car's trunk, a cupboard, a bag on the ground
    local filled, music = {}, 0
    local client = false
    local function box(name, items)
        local c = { name = name, ex = false, items = items or {} }
        function c:isExplored() return self.ex end
        function c:setExplored(v) self.ex = v end
        function c:requestServerItemsForContainer() filled[#filled + 1] = "ask " .. name end
        function c:getType() return name end
        function c:getItems() return arr(self.items) end
        function c:removeItemsFromProcessItems() end
        function c:clear() end
        function c:AddItem() end
        return c
    end
    local function world(seated)
        filled, music = {}, 0
        local corpse, trunk, cupboard, bagIn, done = box("inventorymale"), box("TruckBed"), box("counter"), box("Bag"), box("fridge")
        done.ex = true
        local bag = { getCategory = function() return "Container" end, getInventory = function() return bagIn end, getName = function() return "Bag" end, getTex = noop }
        local part = { getItemContainer = function() return trunk end, getId = function() return "TruckBed" end, getCategory = function() return "trunk" end }
        local car = { getPartCount = function() return 1 end, getPartByIndex = function() return part end, canAccessContainer = function() return true end }
        local function furniture(c) return { getContainerCount = function() return 1 end, getContainerByIndex = function() return c end, getName = noop } end
        local here = { getWorldObjects = function() return arr({ { getItem = function() return bag end } }) end,
            getStaticMovingObjects = function() return arr({ { getContainer = function() return corpse end } }) end,
            getObjects = function() return arr({ furniture(cupboard), furniture(done) }) end, getVehicleContainer = function() return car end }
        local env = { ZeD_WorldWindow = { floorFills = {} }, _floorContainers = {}, ItemContainer = { new = function() return box("floor") end },
            ItemPicker = { fillContainer = function(c) filled[#filled + 1] = c.name end }, isClient = function() return client end,
            getCell = function() return { getGridSquare = function(_, x, y) return x == 5 and y == 5 and here or nil end } end,
            getText = function(k) return k end, getTextOrNull = noop, instanceof = function() return false end, resolveContainerIcon = noop,
            SafeHouse = { isSafehouseAllowLoot = function() return true end },
            ZeD = { PageButtons = { dress = function(_, _, l) return l end }, ExtraContainers = { merge = function(_, _, l) return l end } } }
        local from = s:find("function ZeD_WorldWindow._explore(", 1, true) and "function ZeD_WorldWindow._explore("
            or "local function buildWorldContainers(playerObj)"
        load("scan", between(s, from, "-- ============================================================================\n-- CONTAINER STRIP") .. "\nSCAN = buildWorldContainers\n", env)()
        local p = { getPlayerNum = function() return 0 end, getX = function() return 5.5 end, getY = function() return 5.5 end, getZ = function() return 0 end,
            getCurrentSquare = function() return here end, getVehicle = function() return seated and car or nil end, getInventory = noop,
            isLocalPlayer = function() return true end,
            triggerMusicIntensityEvent = function(_, e) if e == "SearchNewContainer" then music = music + 1 end end }
        local n = #env.SCAN(p)
        local first = table.concat(filled, ",")
        env.SCAN(p)
        return n, first, table.concat(filled, ",") == first
    end
    local n, got, once = world(false)
    fault(which, "WORLD a body and a trunk in reach are filled, as the furniture", got == "inventorymale,counter,TruckBed", got)
    check("WORLD " .. which .. ": each once, and what was searched stays", once and not got:find("fridge") and got:find("counter") ~= nil, got)
    check("WORLD " .. which .. ": the list is as before", n == 6, n)
    fault(which, "WORLD the game's music hears of each one searched, once", music == 3, music)
    n, got = world(true)
    fault(which, "WORLD seated, the car's own boxes too", n == 1 and got == "TruckBed", got)
    client = true
    n, got = world(false)
    fault(which, "WORLD on a server they are asked for", got == "ask inventorymale,ask counter,ask TruckBed", got)

    -- the main list's stops: rows a b c d, then a c b d
    local body = "return function(win, self)\n" .. between(s, "                    local oldSnap = win._lastInvRowSnapshot\n", "                    -- MC state transition forces rebuild even")
        .. "\nif dirty then win._lastInvRowSnapshot = {}; for i, v in ipairs(newItems or {}) do win._lastInvRowSnapshot[i] = v end end\nreturn dirty\nend"
    local ask = load("rows", body, {})()
    local win, l = {}, { _invRowItems = { "a", "b", "c", "d" } }
    check("WORLD " .. which .. ": the first list builds the stops", ask(win, l) == true)
    check("WORLD " .. which .. ": the same list does not", ask(win, l) == false)
    l._invRowItems = { "a", "b", "c", "d" }
    check("WORLD " .. which .. ": nor a new one with the same rows", ask(win, l) == false)
    l._invRowItems = { "a", "c", "b", "d" }
    fault(which, "WORLD a sort that keeps both ends builds them again", ask(win, l) == true)
    check("WORLD " .. which .. ": once", ask(win, l) == false)
    l._invRowItems = {}
    check("WORLD " .. which .. ": an emptied list", ask(win, l) == true and ask(win, l) == false)
    l._invRowItems = nil
    check("WORLD " .. which .. ": no list at all", ask(win, l) == false)

    -- the file loaded again keeps its table, which marks the two hooks it has wrapped
    local again = { _hlWrapped = true }
    local env = { ZeD_WorldWindow = again }
    load("head", between(s, "ZeD = ZeD or {}\nZeD_WorldWindow =", "-- The shared list renderer"), env)()
    fault(which, "WORLD a second load knows its hooks are wrapped", env.ZeD_WorldWindow == again and env.ZeD_WorldWindow._hlWrapped == true)

    -- hold X on a container's button
    check("WORLD " .. which .. ": hold X still counts as a hold, so its release is no Take all", s:find("onHoldContextDrag = ", 1, true) ~= nil)
    fault(which, "WORLD hold X and the D-pad leave the chosen sort", s:find("_gpReorderWorldContainer", 1, true) == nil)
    -- the ink
    local start = s:match("win%._mapActiveColor%s*=%s*(%w+)")
    local env = { MAP_COLORS = { 1, 2, 3, 4, 5 } }
    load("ink", between(src("MapsTab.lua"), "local GAME_INK_ORDER = ", "-- the ink the toolbar shows") .. "\nINK = _inkColor\n", env)()
    local both = { pen = { [1] = true, [2] = true } }
    local w = { _mapActiveColor = tonumber(start) }
    fault(which, "WORLD with a pen and a pencil the first mark is the pen's", env.INK(w, both) == 2)
    w._mapActiveColor = 1
    check("WORLD " .. which .. ": the pencil picked stays picked", env.INK(w, both) == 1)
    w = { _mapActiveColor = tonumber(start) }
    check("WORLD " .. which .. ": a pencil alone marks in pencil", env.INK(w, { pen = { [1] = true } }) == 1)
end)

print("faults_cards_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
