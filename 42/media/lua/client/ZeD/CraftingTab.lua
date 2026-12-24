-- ZeD-UI/42/media/lua/client/ZeD/CraftingTab.lua
-- ============================================================================
-- CRAFTING TAB — client; the World window's Craft tab, a thin wrapper over
-- CraftingCore. Owns: catalog building (eager, game start), gatherData
-- (skill + learn checks), gatherDetail (the start check and the batch's most,
-- via HandcraftLogic), startCraft (one ISHandcraftAction per craft).
-- All rendering, filtering, pin management, state machine → CraftingCore.
-- Before touching startCraft: it builds each ISHandcraftAction field by
-- field, because the action's own new() crashes on the inputs ZeD leaves
-- empty (CRAFT EXECUTION, below).
--
-- Stations: the tab works by hand or at a station. In Hand mode, recipes
-- that need a station keep their place with the station as a tag and are
-- not craftable; bound to a bench, the list is the bench's recipes and CRAFT
-- works at it (vanilla's lock and walk-to); bound to a drying rack or an oven
-- the tab shows that machine's own view instead (StationMachine,
-- StationAppliance, StationGeneral).
-- ============================================================================

require "ZeD/CraftingCore"
require "ZeD/Stations"

ZeD = ZeD or {}
ZeD.CraftingTab = {}

local CC = ZeD.CraftingCore

-- ============================================================================
-- STATIC RECIPE CATALOG — built ONCE at game load via OnGameStart event (or
-- by the first gatherData, should that come first). Pre-bakes all expensive
-- Java bridge calls so per-frame work is pure Lua.
-- ============================================================================

local _catalog       = nil   -- grouped by category
local _flatRecipes   = nil   -- ordered flat list
local _categories    = nil   -- category bar entries
local _recipeByName  = nil   -- name → entry lookup

local function buildCatalog()
    if _catalog then return end

    local allRecipes = ScriptManager.instance:getAllCraftRecipes()
    if not allRecipes then
        _catalog = {}
        _flatRecipes = {}
        _categories = { { id = "all", label = "All", full = "All", count = 0 } }
        _recipeByName = {}
        return
    end

    local byCat = {}
    local flat = {}
    local byName = {}

    for i = 0, allRecipes:size() - 1 do
        local recipe = allRecipes:get(i)

        -- Resolve category (getCategory > skill > Miscellaneous)
        local skillName = nil
        local requiredLevel = 0
        if recipe:getRequiredSkillCount() > 0 then
            local ok, rs = pcall(function() return recipe:getRequiredSkill(0) end)
            if ok and rs then
                skillName = tostring(rs:getPerk():getName())
                requiredLevel = rs:getLevel()
            end
        end

        local category = CC.resolveCategory(recipe, skillName)
        local catKey = string.lower(category)

        if not byCat[catKey] then
            byCat[catKey] = { label = category, recipes = {} }
        end

        -- Pre-bake using CraftingCore helpers
        local inputDefs  = CC.prebakeInputs(recipe)
        local outputDefs = CC.prebakeOutputs(recipe)
        local skillDefs  = CC.prebakeSkills(recipe)

        -- Pre-bake batch flag
        local allowBatch = false
        pcall(function() allowBatch = recipe:isAllowBatchCraft() end)

        -- Pre-bake needToBeLearn flag (force Lua boolean)
        local needLearn = false
        pcall(function() if recipe:needToBeLearn() then needLearn = true end end)

        -- Pre-bake icon texture
        local iconTex = nil
        pcall(function() iconTex = recipe:getIconTexture() end)

        -- Pre-bake description: the recipe's Tooltip (a translation key; vanilla's info box reads it the
        -- same way). Not getDescription: the game's recipes do not have it, and asking for it leaves the
        -- header's description slot empty.
        local description = nil
        if recipe.getTooltip then
            pcall(function()
                local k = recipe:getTooltip()
                if k and k ~= "" then
                    local d = getText(k)
                    if d and d ~= "" and d ~= k then description = tostring(d):gsub("<br>", " ") end
                end
            end)
        end

        -- Pre-bake surface requirement (same guard)
        local needSurface = false
        if recipe.isAnySurfaceCraft then
            pcall(function() if recipe:isAnySurfaceCraft() then needSurface = true end end)
        end

        -- Station this recipe needs (nil for hand recipes)
        local stationInfo = ZeD.Stations and ZeD.Stations.recipeStation(recipe) or nil

        local entry = {
            stationInfo   = stationInfo,
            heatStation   = stationInfo and stationInfo.heat or false,
            recipe        = recipe,
            displayName   = recipe:getTranslationName() or recipe:getName(),
            name          = recipe:getName(),
            category      = category,
            requiredLevel = requiredLevel,
            skillName     = skillName,
            inputDefs     = inputDefs,
            outputDefs    = outputDefs,
            skillDefs     = skillDefs,
            allowBatch    = allowBatch,
            needLearn     = needLearn,
            iconTex       = iconTex,
            description   = description,
            needSurface   = needSurface,
        }

        local list = byCat[catKey].recipes
        list[#list + 1] = entry
        flat[#flat + 1] = entry
        byName[entry.name] = entry
    end

    -- Sort groups
    _catalog = {}
    for _, group in pairs(byCat) do
        table.sort(group.recipes, function(a, b)
            if a.requiredLevel ~= b.requiredLevel then return a.requiredLevel < b.requiredLevel end
            return a.displayName < b.displayName
        end)
        _catalog[#_catalog + 1] = group
    end
    table.sort(_catalog, function(a, b) return a.label < b.label end)

    -- Build category list
    _categories = { { id = "all", label = "All", full = "All", count = #flat } }
    for _, group in ipairs(_catalog) do
        _categories[#_categories + 1] = {
            id    = string.lower(group.label),
            label = group.label,
            full  = group.label,
            count = #group.recipes,
        }
    end

    -- Sort flat list alphabetically
    table.sort(flat, function(a, b) return a.displayName < b.displayName end)
    _flatRecipes = flat
    if CC.textsAdd then CC.textsAdd(flat, true) end   -- (what the search and the pins read, made ahead)
    _recipeByName = byName
end

-- Hook: build catalog once at game start
local function onGameStart()
    buildCatalog()
end
Events.OnGameStart.Add(onGameStart)

-- ============================================================================
-- DATA GATHERING — cheap per-frame: skill/learn checks only
-- ============================================================================

-- The recipe list and categories for a bench: the catalog entries the bench
-- makes, in catalog order. Cached per station.
local _benchSource = {}
local ROWS_MS = 1000   -- the rows' refresh (once a second on the clock, not per frame)
local function benchSource(bench)
    local c = _benchSource[bench.key]
    if c then return c.list, c.cats, c.short end
    local set = ZeD.Stations.recipeSet(bench)
    local list, counts, order = {}, {}, {}
    for _, entry in ipairs(_flatRecipes or {}) do
        if set[entry.name] then
            list[#list + 1] = entry
            local id = string.lower(entry.category)
            if not counts[id] then
                counts[id] = 0
                order[#order + 1] = { id = id, label = entry.category }
            end
            counts[id] = counts[id] + 1
        end
    end
    table.sort(order, function(a, b) return a.label < b.label end)
    local cats = { { id = "all", label = "All", full = "All", count = #list } }
    for _, o in ipairs(order) do
        cats[#cats + 1] = { id = o.id, label = o.label, full = o.label, count = counts[o.id] }
    end
    -- (the bench's short name, for the rows of recipes that name no station: the first that does)
    local short = nil
    for _, e in ipairs(list) do
        if e.stationInfo then short = e.stationInfo.short; break end
    end
    _benchSource[bench.key] = { list = list, cats = cats, short = short }
    return list, cats, short
end

local function boundBench(playerObj)
    local st = ZeD.Stations and playerObj and ZeD.Stations.current(playerObj)
    if st and st.kind == "bench" then return st end
    return nil
end

-- One recipe's row (CC.rowsRun): its skill and learned checks; nil for one the game would not list for the character
-- (RecipeIndex.visible: See Not Known Recipes off hides a must-learn recipe not learned; a failed OnAddToMenu check
-- hides one).
local function craftRow(p, entry, playerObj, bench, boundCase)
    local RI = ZeD.RecipeIndex
    if RI and not RI.visible(playerObj, entry.recipe, "craft") then return nil end
    -- Skill check
    local hasSkill = true
    local playerLevel = 0
    if entry.skillName then
        playerLevel = CC.perkLevelOf(p.levels, playerObj, entry.skillName)
        hasSkill = playerLevel >= entry.requiredLevel
        -- (the game's rule for every required skill, not the first only: a recipe whose second skill is short
        -- is locked; playerLevel stays the first skill's, for the row)
        if entry.recipe then
            local okS, has = pcall(entry.recipe.characterHasRequiredSkills, entry.recipe, playerObj)
            if okS then hasSkill = has and true or false end
        end
    end

    -- Learned check (force Lua boolean; pcall'd with its arguments, no closure)
    local learned = true
    if entry.needLearn then
        -- (QA B11-2) the second argument asks whether the player really knows it: with "See Not Known Recipes" on,
        -- the one-argument form answers true without looking, so the row's status flipped every scan
        local okK, known = pcall(playerObj.isRecipeKnown, playerObj, entry.recipe, true)
        learned = (okK and known) and true or false
    end

    local status
    if not learned or not hasSkill then
        status = "locked"
    else
        status = "unlocked"
    end

    -- Hand mode: a recipe that needs a station cannot be made by hand
    local needs = (not bench) and entry.stationInfo or nil
    if needs and status == "unlocked" then status = "station" end

    -- the station's short name in sentence case, once per recipe (ZeD.textCase is a pure function of it;
    -- false holds "none")
    local shortCase = nil
    if entry.stationInfo then
        local sc = entry._shortCase
        if sc == nil then
            sc = ZeD.textCase(entry.stationInfo.short)
            if sc == nil then sc = false end
            entry._shortCase = sc
        end
        shortCase = sc or nil
    end

    local rd = CC.refreshRow(p.pool, entry, p.gen, p.prevGen, status, hasSkill, learned, playerLevel)
    rd.stationNeed = needs
    rd.stationTag  = needs and shortCase or nil   -- (a tag reads in sentence case)
    rd.boundShort  = bench and (entry.stationInfo and shortCase or boundCase) or nil
    return rd
end

--- The tab's recipes ({ recipes, categories, flatRecipes }): the catalog, or the bound
--- bench's part of it, with each recipe's skill and learned checks; gathered again every ROWS_MS.
function ZeD.CraftingTab.gatherData(playerObj, win)
    buildCatalog()
    if not _flatRecipes then return { recipes = {}, categories = _categories, flatRecipes = _flatRecipes } end

    local bench = boundBench(playerObj)
    local srcKey = bench and bench.key or "hand"
    -- (The hand's list is put aside while a bench's is up, with its rows, and comes back as it stood: it is every
    -- recipe there is, and leaving a bench or an appliance made it all in one frame, 45 ms and up. Its rows are
    -- gathered again at once, a slice a frame, as every refresh is. Dec 22 2026)
    if win._craftCacheKey ~= srcKey then
        if win._craftCacheKey then
            if win._craftCacheKey == "hand" then
                win._craftHand = { cache = win._craftCache, pool = win._craftRowPool }
            end
            local back = srcKey == "hand" and win._craftHand or nil
            win._craftCache = back and back.cache or nil
            win._craftRowPool = back and back.pool or nil
            win._craftRowsAt = nil
        end
        win._craftCacheKey = srcKey
    end

    local source, categories, boundShort = _flatRecipes, _categories, nil
    if bench then source, categories, boundShort = benchSource(bench) end
    local boundCase = bench and ZeD.textCase(boundShort) or nil

    -- The rows are rewritten in place (CC.refreshRow), one table per recipe kept for the tab, into one
    -- data table kept while the cache stands; a dropped cache starts a new one,
    -- and nothing carries into it.
    local data = CC.rowsRun(win, "craft", ROWS_MS, win._craftCache, source, craftRow, playerObj, bench, boundCase)
    data.categories, data.flatRecipes = categories, source
    win._craftCache = data
    return data
end

-- The first list made ahead (CC.rowsAhead: the hitch hunt, Dec 21 2026) for a World window whose Craft tab has not
-- opened yet, a tick's worth; true when there is nothing to do. The hand's list only: at a bench the tab makes that
-- bench's own, and a window that opened at one is left alone.
if CC.aheadAdd then
    CC.aheadAdd(function(playerObj, win)
        if not win or win._craftCache or win._craftAheadOff then return true end
        local ah = win._craftRowAhead
        if ah and ah.i > #ah.source then return true end      -- (made, and waiting for the tab)
        buildCatalog()
        if not _flatRecipes or boundBench(playerObj) then
            win._craftAheadOff = true
            return true
        end
        return CC.rowsAhead(win, "craft", _flatRecipes, craftRow, playerObj, nil, nil)
    end)
end

-- ============================================================================
-- DETAIL GATHERING — container scan + batch qty via HandcraftLogic
-- ============================================================================

-- The check vanilla's HandcraftStart makes before it queues a craft (a HandcraftLogic with the
-- bench, the containers, then the recipe, canPerformCurrentRecipe). ISHandcraftAction:start asks
-- it again only for hand-picked inputs; ZeD's actions have none, so without this a craft the
-- check would refuse runs its time, makes nothing (performCurrentRecipe fails) and is counted at
-- the press. The list's craftable answer is vanilla's per-recipe cache (CC.logicScan), refreshed
-- every 1.2 s: on that alone Craft can stand enabled on a stale answer (Required 1/4).
-- Returns true / false, or nil when the game would not answer (the button then goes by the
-- list's answer); and the batch's most.
-- The check also wants the player within 3 tiles of the bench (isCharacterInRangeOfWorkbench,
-- for a station recipe and an any-surface one), but ZeD keeps a bench bound out to its leash
-- (Stations.lua: 4.5 tiles, more from a right-click across the room) and Craft walks there
-- first (WalkToEntity). Out of that reach, the craft is judged as it will be at the bench:
-- by what the recipe takes (getPossibleCraftCount; the list's answer already holds the skill
-- and the recipe known, and the bench's recipe set the station). surface: an any-surface
-- recipe's table in Hand mode (craftSurface), as vanilla's craft window passes it.
-- The third return is the check's logic (nil when the game would not answer), for the input
-- moves at Craft (CC.moveCraftInputs, beast W25).
function ZeD.CraftingTab.startCheck(playerObj, bench, containers, recipe, allowBatch, surface)
    local ok, most, logic = nil, 1, nil
    pcall(function()
        local l = HandcraftLogic.new(playerObj, bench and bench.comp or nil, bench and bench.obj or surface or nil)
        l:setContainers(containers)
        l:setRecipe(recipe)
        ok = l:canPerformCurrentRecipe() and true or false
        if not ok and bench and not l:isCharacterInRangeOfWorkbench() then
            ok = l:getPossibleCraftCount(true) > 0
        end
        if ok and allowBatch then most = l:getPossibleCraftCount(true) end
        logic = l
    end)
    return ok, most, logic
end

-- An any-surface recipe in Hand mode: the table or counter it is made on (CC.craftSurface, shared
-- with the chosen-ingredients start: beast W23). nil when there is none (the start check then
-- refuses, as vanilla's does), at a bench or for a recipe that needs no surface.
local function craftSurface(playerObj, entry, bench)
    return CC.craftSurface(playerObj, entry, bench)
end

-- The logic the list's craftable answer comes from. The game says no to an any-surface recipe 3 tiles and more from the
-- logic's object, so at a chopping block picked across the room Craft was gray over ingredients all green, where a
-- recipe that needs that very bench is live. Craft walks him there either way (CC.fetchAndWalk): past that reach the
-- list asks from the floor he stands on. (punch 356)
local function listLogic(playerObj, bench)
    local l = HandcraftLogic.new(playerObj, bench and bench.comp or nil, bench and bench.obj or nil)
    if bench and l.isCharacterInRangeOfWorkbench and not l:isCharacterInRangeOfWorkbench() then
        local sq = playerObj:getCurrentSquare()
        local floor = sq and sq:getFloor()
        if floor then l:setIsoObject(floor) end
    end
    return l
end

-- What the count of a batch of chosen ingredients rests on besides the picks: each slot's count as the card shows
-- it, how many of its chosen type are in reach, how many of its chosen items. (Asked when the check is made anew.)
local PICK_FULL_MS, PICK_FRAME_MS = 6000, 3
local function pickReach(state, entry, picks, rd, playerObj, win)
    local cache = win._craftTypeCache or {}
    local parts = {}
    for i = 1, #(entry.inputDefs or {}) do
        local ing, ft = rd.ingredients and rd.ingredients[i], picks[i]
        parts[#parts + 1] = tostring(ing and ing.have)
        parts[#parts + 1] = tostring(ft and cache[ft])
        parts[#parts + 1] = tostring(ft and CC.pickedInReach(state, playerObj, CC.itemPicksFor(state, entry.name, i)))
    end
    return table.concat(parts, "|")
end

local function gatherDetail(rd, playerObj, win)
    local containers = CC.gatherDetail(rd, playerObj, win, "craft")

    -- Can the craft start, and the batch's most (crafting-specific — uses HandcraftLogic).
    -- Asked again when the containers are gathered again (every 90 frames, after a craft and
    -- with each vanilla scan), the recipe, the bench or the list's answer change.
    local entry = rd.entry
    local bench = boundBench(playerObj)
    local benchKey = bench and tostring(bench.obj) or "hand"
    local chk = win._craftStartChk
    if not (chk and chk.name == entry.name and chk.cont == containers and chk.bench == benchKey
            and chk.status == rd.status and chk.learned == rd.learned) then
        local was = chk and chk.name == entry.name and chk or nil
        if was then was.was = nil end
        chk = { name = entry.name, cont = containers, bench = benchKey, status = rd.status, learned = rd.learned, ok = nil, most = 1,
                was = was }
        win._craftStartChk = chk
        local surface = craftSurface(playerObj, entry, bench)
        local logic = nil
        if entry.recipe and rd.status == "craftable" then
            chk.ok, chk.most, logic = ZeD.CraftingTab.startCheck(playerObj, bench, containers, entry.recipe, entry.allowBatch,
                surface)
            local CX = ZeD.CraftExtras
            if chk.ok and entry.allowBatch and CX and CX.most then chk.most = CX.most(logic, chk.most) end
        end
        -- The card's have counts, as the game's craft window counts them (QA cb sweep, Nov 25 2026,
        -- C4): the start check's logic when it ran, else one made for the count alone
        if not logic and entry.recipe then
            pcall(function()
                local l = HandcraftLogic.new(playerObj, bench and bench.comp or nil, bench and bench.obj or surface or nil)
                l:setContainers(containers)
                l:setRecipe(entry.recipe)
                logic = l
            end)
        end
        chk.counts = CC.gameInputCounts(logic, entry)
        chk.surface = surface
    end
    CC.applyGameCounts(rd, chk.counts)

    -- Chosen ingredients: Max and the amount count only the crafts they cover, as the game's Max does
    -- (QA cb sweep, Nov 25 2026, C7). Worked out again when the picks or the check above change.
    local most = chk.most
    local state = win._craftState
    local picks = state and state.picks and state.picks[entry.name]
    if chk.ok and picks then
        -- (the chosen items count in the key too: the director's call 1, Nov 25 2026)
        local sig = CC.pickSig(state, entry.name, #(entry.inputDefs or {}))
        if chk.pickSig ~= sig then
            -- (the containers are gathered anew every 1.2 s, and the count made a crafting logic for each craft of the
            -- batch, fifty of them in one frame. While the picks and what is in reach of them read the same, the last
            -- check's count stands, PICK_FULL_MS at most. When something did change the last count shows for the few
            -- frames the new one takes; a new pick is counted at once. QA's hunt c05-S3, Dec 22 2026)
            local was, t = chk.was, getTimestampMs()
            local reach = pickReach(state, entry, picks, rd, playerObj, win)
            chk.pickSig, chk.pickReach, chk.pickRun = sig, reach, nil
            if not (was and was.pickSig == sig) then was = nil end
            local same = was and was.pickReach == reach and was.bench == chk.bench and was.most == chk.most
                and was.surface == chk.surface
            -- (a count the last check left unfinished goes on where it was: begun again with each gathering, a big
            -- batch on a slow computer was never counted to its end. Cut short by a change three times running, it
            -- is made whole. Dec 22 2026)
            local cut = was and was.pickRun and not same and (was.pickCut or 0) + 1 or 0
            if same and was.pickAt and t - was.pickAt < PICK_FULL_MS then
                chk.pickMost, chk.pickAt = was.pickMost, was.pickAt
            elseif same and was.pickRun then
                chk.pickMost, chk.pickAt, chk.pickRun, chk.pickCut = was.pickMost, nil, was.pickRun, was.pickCut
            elseif was and was.pickMost and cut < 3 then
                chk.pickMost, chk.pickAt, chk.pickRun, chk.pickCut = was.pickMost, nil, {}, cut
            else
                chk.pickMost = CC.pickedCraftCount(playerObj, state, entry, bench, containers, chk.surface, chk.most or 1)
                chk.pickAt = t
            end
        end
        if chk.pickRun then
            local t = getTimestampMs()
            local n, more = CC.pickedCraftCount(playerObj, state, entry, bench, containers, chk.surface, chk.most or 1,
                chk.pickRun, t + PICK_FRAME_MS)
            if not more then chk.pickMost, chk.pickAt, chk.pickRun = n, t, nil end
        end
        chk.was = nil
        if chk.pickMost then most = math.min(most or 1, chk.pickMost) end
    end
    rd.canStart = chk.ok
    rd.maxBatchQty = most
    -- Craft grays while a craft ZeD queued is still waiting or running (C1)
    rd.busy = CC.craftBusy(win, playerObj)
end

-- ============================================================================
-- CRAFT EXECUTION — the start check (HandcraftLogic), then the batch
-- ============================================================================

-- A craft ZeD's own start refuses, where a mod starts the game's crafts its own way (ZeD_CraftExtras: ingredients from
-- a pallet, a batch that reuses its crucible): its check, the moves and the walk as below, then the mod's actions.
-- True when they are queued. (The mod is asked first: to an any-surface recipe's table its start walks, as the game's
-- does, and that empties the queue.)
local function startByMod(win, state, playerObj, bench, surface, entry, qty)
    local CX = ZeD.CraftExtras
    if not (CX and CX.starts and CX.starts()) then return false end
    local ok, most, logic = ZeD.CraftingTab.startCheck(playerObj, bench, CC.countContainers(playerObj, "craft"), entry.recipe,
        qty > 1, surface)
    if not (ok and logic) or CX.most(logic, most) < qty then return false end
    if CC.guardRefuses and CC.guardRefuses(playerObj, logic) then return true end   -- (a mod refused it and said why: nothing queued)
    local list = CX.start(playerObj, logic, qty)
    if not list then return false end
    -- (more than the first craft's is not fetched where a mod counts what is no item yet, a pallet's)
    local whole, left = not CX.containers(playerObj), #list
    local back, can = CC.fetchAndWalk(playerObj, { logic }, bench and bench.obj or surface, whole and qty or 1)
    if not back then return false end
    if whole then left = can end   -- (the crafts he can carry it for: he said so when it is fewer)
    local queued = {}
    for _, action in ipairs(list) do
        if action.craftRecipe then
            if left < 1 then break end
            left = left - 1
            action._zedGiveBack = back.giveBack
            CC.countOnDone(action, playerObj, state.selected, "ZeD_CraftCounts")
            if action.start == ISHandcraftAction.start then action.start = CC.checkedCraftStart end   -- (the game's own, made by a mod)
        end
        ISTimedActionQueue.add(action)
        queued[#queued + 1] = action
    end
    CC.returnCraftInputs(playerObj, back)
    CC.trackCraftActions(win, queued, state.selected)
    state.qty = 1
    state.filterDirty = true
    win["_craftContainerAt"] = nil
    win["_craftTypeCache"] = nil
    return true
end

--- Craft (the band's button, the pad's A): queues state.qty crafts of the selected
--- recipe, after the start check and a walk to the bench or the table.
function ZeD.CraftingTab.startCraft(win, state)
    local playerObj = win._playerObj
    if not playerObj then return end

    local recipeName = state.selected
    if not recipeName then return end

    local entry = _recipeByName and _recipeByName[recipeName]
    if not entry then return end

    local recipe = entry.recipe
    local qty = state.qty or 1

    -- A craft ZeD queued is still waiting or running: refused, as the game's window refuses a
    -- second press while its craft runs (QA cb sweep, Nov 25 2026, C1). The click and the pad's A
    -- both come here.
    if CC.craftBusy(win, playerObj) then return end

    -- At a bench: still bound and in reach, walk over if needed (vanilla's
    -- HandcraftStartMultiple does the same), and the action carries the bench
    -- so it keeps vanilla's one-player check (ISHandcraftAction:isValid).
    local bench = nil
    if ZeD.Stations then
        local st = ZeD.Stations.validate(playerObj)
        if st and st.kind == "bench" then bench = st end
    end
    if entry.stationInfo and not bench then return end
    if bench and not ZeD.Stations.recipeSet(bench)[recipe:getName()] then return end

    -- Build containers (the game's list: the floor and nearby containers too, as vanilla; beast W25)
    local containers = CC.craftContainers(playerObj)

    -- The craft's own start check, now, as vanilla's HandcraftStart asks it before it queues:
    -- refused, nothing is queued or counted, and the tab asks again from the containers as they
    -- are (the button and the list catch up the same frame). A bench out of the check's reach
    -- is judged from the bench, and the walk below takes the player there.
    local surface = craftSurface(playerObj, entry, bench)
    local canStart, most, checkLogic = ZeD.CraftingTab.startCheck(playerObj, bench, containers, recipe, qty > 1, surface)
    if canStart == false or (canStart and qty > 1 and most < qty) then
        if startByMod(win, state, playerObj, bench, surface, entry, qty) then return end
        win._craftStartChk = nil
        win["_craftLogicAt"] = nil
        win["_craftLogicFullAt"] = nil   -- (the next scan sets the game's recipes in full: a refusal its signature cannot see)
        win["_craftContainerAt"] = nil
        win["_craftTypeCache"] = nil
        state.qty = canStart and math.max(1, most or 1) or 1
        return
    end

    -- a mod's refusal (CC.addStartGuard: Legend Craft Evolved keeps an upgraded weapon): nothing moved or queued
    if checkLogic and CC.guardRefuses and CC.guardRefuses(playerObj, checkLogic) then return end

    -- a mod that makes it its own way (CC.addStarter: Zone Crafting fetches from across the home zone)
    if checkLogic and CC.startedByMod and CC.startedByMod(win, playerObj, checkLogic, qty, recipeName, "ZeD_CraftCounts") then
        state.qty = 1
        state.filterDirty = true
        win["_craftContainerAt"], win["_craftTypeCache"] = nil, nil
        return
    end

    -- inputs off the floor or out of a crate move into the inventory first when the recipe cannot
    -- be made from the floor, as vanilla's craft window does (startHandcraft); the kept ones are
    -- queued back after the crafts (beast W25). Then the walk to the bench, or to an any-surface
    -- recipe's table (as vanilla's HandcraftStart does). No way there: no craft is queued, and every
    -- input moved goes back where it was, as the game's window sends its kept inputs back when its
    -- walk fails (QA cb sweep, Nov 25 2026, C9: the moves stood, no craft, the plank and the
    -- screwdriver left in the inventory)
    local at = bench and bench.obj or surface
    local back, most = CC.fetchAndWalk(playerObj, { checkLogic }, at, qty)
    if not back then return end

    -- Build actions directly — ISHandcraftAction:new calls
    -- convertToPZNetTable(manualInputs) which crashes on nil AND false.
    -- But :start() needs manualInputs to be falsy so it auto-resolves
    -- inputs from the recipe.  Fix: construct via ISBaseTimedAction:new
    -- and set fields manually, skipping convertToPZNetTable entirely.
    local queued = {}
    pcall(function()
        for i = 1, most do
            local action = ISBaseTimedAction.new(ISHandcraftAction, playerObj)
            action.stopOnAim    = false
            action.character    = playerObj
            action.isoObject    = at
            action.craftBench   = bench and bench.comp or nil
            action.containers   = containers
            action.manualInputs = nil  -- falsy → :start() auto-resolves inputs
            action.craftRecipe  = recipe
            action.actionScript = recipe:getTimedActionScript()
            action.stopOnWalk   = not recipe:isCanWalk()
            action.stopOnRun    = true
            action.variableInputRatio = 1
            action.eatPercentage = 0
            action.maxTime      = recipe:getTime(playerObj) * 5
            if playerObj:hasTrait(CharacterTrait.ALL_THUMBS) or playerObj:isWearingAwkwardGloves() then
                action.stopOnWalk = true
            end
            -- (its use count goes up when it starts, and its start asks the game's check: C1, C19)
            CC.prepCraftAction(action, playerObj, recipeName, "ZeD_CraftCounts")
            action._zedGiveBack = back.giveBack   -- (refused at the bench: what was fetched goes back)
            ISTimedActionQueue.add(action)
            queued[#queued + 1] = action
        end
    end)
    CC.returnCraftInputs(playerObj, back)   -- (beast W25)
    -- Craft stays gray while these are in the queue (C1)
    CC.trackCraftActions(win, queued, recipeName)   -- (and the card's progress band names it: the director's call 2, Nov 25 2026)

    -- Reset state
    -- (the rows stay: dropped, they forgot the game's answers and Show: Ready emptied)
    state.qty = 1
    state.filterDirty = true
    win["_craftContainerAt"] = nil  -- force container rescan
    win["_craftTypeCache"] = nil      -- invalidate type cache
end

-- ============================================================================
-- CONFIG TABLE
-- ============================================================================

local craftConfig = {
    stations    = true,   -- STATION select, band, station recipes (Stations.lua)
    prefix      = "craft",
    titleVKey   = "IGUI_CraftingWindow_Title",   -- the tab's title, the World window's word for it
    pinKey      = "ZeD_CraftPins",
    countKey    = "ZeD_CraftCounts",
    buildLabel  = "IGUI_CraftingWindow_Craft",   -- a key (CraftingCore translates it where it draws)
    startAction = function(win, state)
        ZeD.CraftingTab.startCraft(win, state)
    end,
}

-- ============================================================================
-- TAB STATE — per-window, stored on win object
-- ============================================================================

local function getState(win)
    if not win._craftState then
        win._craftState = CC.createState()
    end
    return win._craftState
end

-- ============================================================================
-- MAIN RENDERER
-- ============================================================================

-- A bind or unbind elsewhere (dropdown, USE button, vanilla hook, walking
-- away) resets what depends on the recipe source.
local function syncStation(win, state)
    local ST = ZeD.Stations
    if not ST or state._stGen == ST.gen then return end
    state._stGen = ST.gen
    state.filterDirty = true
    state.activeCat = "all"
    state.catDropdownOpen = false
    state.stDropdownOpen = false
    state.stDropdownScroll = 0
    if state.altSlotName then CC.exitAltMode(state) end
    local bench = boundBench(win._playerObj)
    if state.selected and bench and not ST.recipeSet(bench)[state.selected] then
        CC.closeCraft(state)
    end
    if state.scroll then state.scroll:setScrollPos(0) end
    win._craftRowsAt = nil   -- (the rows are gathered again at once; another bench's list: gatherData)
end

-- The view that replaces the recipe list for a machine or an appliance.
local function stationView(win)
    local ST = ZeD.Stations
    local st = ST and win._playerObj and ST.current(win._playerObj)
    if not st then return nil, nil end
    if st.kind == "machine" and ZeD.StationMachine then return ZeD.StationMachine, st end
    if (st.kind == "oven" or st.kind == "micro") and ZeD.StationAppliance then return ZeD.StationAppliance, st end
    if st.kind == "general" and ZeD.StationGeneral then return ZeD.StationGeneral, st end
    return nil, st
end

--- The tab's frame (the World window's renderer for "craft"): a bound station's own view
--- (a machine, an appliance, a general station), else the recipe list through CraftingCore.
function ZeD.CraftingTab.render(panel, win, x, y, w, h)
    local state = getState(win)
    if ZeD.Stations and win._playerObj then ZeD.Stations.validate(win._playerObj) end
    syncStation(win, state)

    local view, st = stationView(win)
    if view then
        if state._barHeld then CC.barHold(state, panel) end
        view.render(panel, win, x, y, w, h, state, st)
        return
    end

    -- Throttled data refresh
    local data = ZeD.CraftingTab.gatherData(win._playerObj, win)

    -- Can each recipe be made now? Vanilla's crafting logic answers for every
    -- recipe at once (CC.logicScan); the quick scan (CC.backgroundIngredientScan,
    -- every 5 s) only covers recipes it could not answer. A changed
    -- answer re-filters the list.
    local bench = boundBench(win._playerObj)
    local benchKey = bench and tostring(bench.obj) or "hand"
    -- (a new bench or none: asked again at once, not up to 1.2 s later)
    if win._craftLogicBench ~= benchKey then win._craftLogic = nil; win._craftLogicBench = benchKey; win._craftLogicAt = nil end
    -- In Hand mode the scan hands the game the table or counter nearby, as the start check does, so
    -- any-surface recipes read ready beside one. Made once per window, not per frame. (QA B6-14)
    if not win._craftFindSurface then
        win._craftFindSurface = function() return CC.findHandSurface(win._playerObj) end
    end
    if CC.logicScan(data, win, "craft", function() return listLogic(win._playerObj, bench) end, bench ~= nil, not bench and win._craftFindSurface or nil) then state.filterDirty = true end   -- (at a bench: the full set every scan)
    -- (the quick scan: at once, then every 5 s)
    if CC.due(win, "_craftScanAt", 5000) then
        CC.backgroundIngredientScan(data, win, "craft")
    end

    -- Gather detail for selected recipe (expensive — full container scan)
    if state.selected then
        local selRd = data.byName and data.byName[state.selected] or nil
        if selRd then
            gatherDetail(selRd, win._playerObj, win)
        end
    end

    -- Delegate to CraftingCore
    CC.render(panel, win, x, y, w, h, state, craftConfig, data)
end

-- ============================================================================
-- CLICK HANDLER
-- ============================================================================

--- A press in the tab: the station view's, else CraftingCore's.
function ZeD.CraftingTab.onClick(win, x, y)
    local state = getState(win)
    local view, st = stationView(win)
    if view then return view.onClick(win, state, st, x, y) end
    return CC.onClick(state, craftConfig, win, x, y, win._playerObj)
end

-- ============================================================================
-- RIGHT-CLICK HANDLER
-- ============================================================================

--- A right-click: pins or unpins a recipe row (a station view takes it and does nothing).
function ZeD.CraftingTab.onRightClick(win, x, y)
    local state = getState(win)
    if stationView(win) then return true end
    return CC.onRightClick(state, craftConfig, win, x, y)
end

-- ============================================================================
-- MOUSE WHEEL HANDLER
-- ============================================================================

--- The wheel: the station view's, else CraftingCore's.
function ZeD.CraftingTab.onMouseWheel(win, del, x, y)
    local T = ZeD.T
    local state = getState(win)
    local view, st = stationView(win)
    if view then return view.onMouseWheel(win, state, st, del, x, y) end
    return CC.onMouseWheel(state, del, x, y, 0, T.px(CC.DRAWER_W))
end

--- Gamepad focusables for the World window (recipe view or station view).
function ZeD.CraftingTab.buildFocusables(win)
    local state = win and win._craftState
    if not state then return {} end
    local view, st = stationView(win)
    if view then return view.buildFocusables(win, state, st) end
    return CC.buildFocusables(win, state, "craft", "ZeD_CraftPins", ZeD.CraftingTab.startCraft)
end

--- Focus-refresh key: changes whenever the station select or the station view's controls move.
function ZeD.CraftingTab.focusKey(win)
    local state = win and win._craftState
    if not state then return nil end
    local view, st = stationView(win)
    local k = tostring(ZeD.Stations and ZeD.Stations.gen or 0) .. ":" .. tostring(state.stDropdownOpen) .. ":" .. tostring(state.stDropdownScroll or 0)
    -- (the Station box shown or not moves the stops too) (KISS #48)
    k = k .. ":" .. tostring(CC.stationShown(win, ZeD.Stations))
    -- (the progress band's Cancel comes and goes with the running craft: the director's call 2, Nov 25 2026;
    -- the chosen type's item rows come and go in the alternatives list: call 1)
    k = k .. ":" .. tostring(state._progOn) .. ":" .. tostring(state._altItemN or 0)
    if ZeD.CraftOptions then k = k .. ":" .. ZeD.CraftOptions.key(state) end   -- (a mod's choices at the card's foot)
    -- (the card's scroll and height as its last draw stamped the zones. The scroll itself changes a frame before the
    -- zones do: stops made then stood at their old places, and Down went from the first of them to Craft. Dec 22 2026)
    local cg = state._cardGeo
    if cg then k = k .. ":" .. tostring(cg.off) .. ":" .. tostring(cg.total) end
    if state.altSlotName and state._altGeo then k = k .. ":" .. tostring(state._altGeo.off) end   -- (the alternatives' too)
    if view and view.focusKey then k = k .. ":" .. tostring(view.focusKey(win, state, st)) end
    return k
end

-- ============================================================================
-- REGISTRATION
-- ============================================================================

--- Puts the tab's renderer in the World window's table (WORLD_TAB_RENDERERS).
function ZeD.CraftingTab.register(dispatchTable)
    dispatchTable["craft"] = ZeD.CraftingTab.render
end
