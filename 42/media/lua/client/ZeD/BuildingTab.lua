-- ZeD-UI/42/media/lua/client/ZeD/BuildingTab.lua
-- ============================================================================
-- BUILDING TAB — client; an organism: a thin wrapper over CraftingCore.
-- Owns: catalog building (lazy, needs player), gatherData (skill checks only),
-- gatherDetail (tool availability), startBuild (BuildLogic + placement cursor).
-- All rendering, filtering, pin management, state machine → CraftingCore.
-- ============================================================================

require "ZeD/CraftingCore"

ZeD = ZeD or {}
ZeD.BuildingTab = {}

local CC = ZeD.CraftingCore

-- ============================================================================
-- STATIC RECIPE CATALOG — built LAZILY on first render (needs player object).
-- ============================================================================

local _catalog        = nil
local _flatRecipes    = nil
local _categories     = nil
local _recipeByName   = nil
local _catalogBuilt   = false

-- The catalog is made in three parts, so it can also be made ahead a little at a time (buildCatalogAhead, the hitch
-- hunt, Dec 21 2026: made whole on the Build tab's first opening it was most of a 41 ms frame): catalogBegin asks the
-- game for its build recipes (nil, and an empty catalog, when it will not say), catalogStep writes their entries,
-- catalogEnd sorts them into the catalog.
local _pending = nil   -- a catalog begun ahead: { elements, i, last, byTag, flat, byName }

local function catalogBegin(playerObj)
    -- BuildLogic requires a player object
    local ok, logic = pcall(function()
        return BuildLogic.new(playerObj, nil, nil)
    end)
    if not ok or not logic then
        _catalog = {}
        _flatRecipes = {}
        _categories = { { id = "all", label = "All", full = "All", count = 0 } }
        _recipeByName = {}
        return
    end

    local ok2, allElements = pcall(function()
        return logic:getAllBuildableRecipes()
    end)
    if not ok2 or not allElements then
        _catalog = {}
        _flatRecipes = {}
        _categories = { { id = "all", label = "All", full = "All", count = 0 } }
        _recipeByName = {}
        return
    end

    return { elements = allElements, i = 0, last = allElements:size() - 1, byTag = {}, flat = {}, byName = {} }
end

-- The entries from where the last call stopped, until the clock reads `stop` (nil: all of them); true when all are in.
local function catalogStep(pd, stop)
    local allElements, byTag, flat, byName = pd.elements, pd.byTag, pd.flat, pd.byName
    local i = pd.i
    while i <= pd.last do
        local okEl, _ = pcall(function()
            local element = allElements:get(i)
            local recipe = element
            if not recipe then return end

            -- Resolve category (getCategory > getBuildCategory > skill > Miscellaneous)
            local category = nil
            pcall(function()
                local c = recipe:getCategory()
                if c and c ~= "" then category = tostring(c) end
            end)
            if not category then
                pcall(function()
                    local c = recipe:getBuildCategory()
                    if c and c ~= "" then category = tostring(c) end
                end)
            end

            local skillName = nil
            local requiredLevel = 0
            if recipe:getRequiredSkillCount() > 0 then
                local okS, rs = pcall(function() return recipe:getRequiredSkill(0) end)
                if okS and rs then
                    skillName = tostring(rs:getPerk():getName())
                    requiredLevel = rs:getLevel()
                end
            end

            if not category and skillName then
                category = skillName
            end

            local categoryDisplay
            if category and category ~= "" then
                categoryDisplay = ZeD.upper(string.sub(category, 1, 1)) .. string.sub(category, 2)
            else
                category = "miscellaneous"
                categoryDisplay = "Miscellaneous"
            end

            if not byTag[category] then
                byTag[category] = { label = categoryDisplay, tag = category, recipes = {} }
            end

            -- Pre-bake using CraftingCore helpers
            local inputDefs  = CC.prebakeInputs(recipe)
            local outputDefs = CC.prebakeOutputs(recipe)
            local skillDefs  = CC.prebakeSkills(recipe)

            -- Pre-bake tool slot refs (building-specific)
            local toolRight = nil
            pcall(function() toolRight = recipe:getToolRight() end)
            local toolLeft = nil
            pcall(function() toolLeft = recipe:getToolLeft() end)
            local toolBoth = nil
            pcall(function() toolBoth = recipe:getToolBoth() end)

            local toolRightName = toolRight and CC.getInputName(toolRight) or nil
            local toolLeftName  = toolLeft and CC.getInputName(toolLeft) or nil
            local toolBothName  = toolBoth and CC.getInputName(toolBoth) or nil

            -- Pre-bake icon texture
            local iconTex = nil
            pcall(function() iconTex = recipe:getIconTexture() end)

            -- Pre-bake description: the recipe's Tooltip (a translation key on 135 of the game's 189 build
            -- recipes, e.g. Tooltip_craft_BigMetalFenceDesc; vanilla's info box reads it the same way).
            -- Not getDescription: the game's build recipes do not have it, and asking for it left the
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

            -- (QA B13-1) whether it must be learned (metal and welding), so Show: Known leaves the unlearned ones out
            local needLearn = false
            pcall(function() if recipe:needToBeLearn() then needLearn = true end end)
            local entry = {
                recipe          = recipe,
                needLearn       = needLearn,
                element         = element,
                displayName     = recipe:getTranslationName() or recipe:getName(),
                name            = recipe:getName(),
                requiredLevel   = requiredLevel,
                skillName       = skillName,
                category        = categoryDisplay,
                inputDefs       = inputDefs,
                outputDefs      = outputDefs,
                skillDefs       = skillDefs,
                toolRight       = toolRight,
                toolLeft        = toolLeft,
                toolBoth        = toolBoth,
                toolRightName   = toolRightName,
                toolLeftName    = toolLeftName,
                toolBothName    = toolBothName,
                iconTex         = iconTex,
                description     = description,
                needSurface     = needSurface,
            }

            local list = byTag[category].recipes
            list[#list + 1] = entry
            flat[#flat + 1] = entry
            byName[entry.name] = entry
        end)
        -- If pcall failed, skip silently
        i = i + 1
        if stop and getTimestampMs() >= stop then break end
    end
    pd.i = i
    return i > pd.last
end

local function catalogEnd(pd)
    local byTag, flat, byName = pd.byTag, pd.flat, pd.byName

    -- Sort groups
    _catalog = {}
    for _, group in pairs(byTag) do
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
            id    = string.lower(group.tag),
            label = group.label,
            full  = group.label,
            count = #group.recipes,
        }
    end

    -- Sort flat list alphabetically
    table.sort(flat, function(a, b) return a.displayName < b.displayName end)
    _flatRecipes = flat
    if CC.textsAdd then CC.textsAdd(flat) end   -- (what the search reads, made ahead)
    _recipeByName = byName
end

local function buildBuildCatalog(playerObj)
    if _catalogBuilt then return end
    _catalogBuilt = true  -- set FIRST to prevent re-entry on slow frames
    local pd = _pending or catalogBegin(playerObj)   -- (one begun ahead is finished here)
    _pending = nil
    if not pd then return end
    catalogStep(pd, nil)
    catalogEnd(pd)
end

-- The catalog made ahead: CATALOG_AHEAD_MS of a tick's work a call; true once it is made.
local CATALOG_AHEAD_MS = 2
local function buildCatalogAhead(playerObj)
    if _catalogBuilt then return true end
    if not _pending then
        _pending = catalogBegin(playerObj)
        if not _pending then _catalogBuilt = true; return true end
    end
    if not catalogStep(_pending, getTimestampMs() + CATALOG_AHEAD_MS) then return false end
    local pd = _pending
    _pending, _catalogBuilt = nil, true
    catalogEnd(pd)
    return true
end

-- ============================================================================
-- DATA GATHERING — cheap per-frame: skill checks only (no learned checks)
-- ============================================================================

local ROWS_MS = 1000   -- the rows' refresh (once a second on the clock, not per frame)

-- The first required skill the player is short of, as the row's tag: the game's skill name and the level
-- ("Carpentry 3"); nil when none is short or it cannot be read. The words are kept on the entry per skill
-- and level, so a refresh makes no new string. (the director's call 6, Nov 25 2026)
local function skillTagOf(entry, playerObj)
    local recipe = entry and entry.recipe
    if not (recipe and playerObj) then return nil end
    local out = nil
    pcall(function()
        for i = 0, recipe:getRequiredSkillCount() - 1 do
            local rs = recipe:getRequiredSkill(i)
            local lv = rs:getLevel()
            if playerObj:getPerkLevel(rs:getPerk()) < lv then
                entry._skillTags = entry._skillTags or {}
                local t = entry._skillTags[i + 1]
                if not t then
                    t = tostring(rs:getPerk():getName()) .. " " .. tostring(lv)
                    entry._skillTags[i + 1] = t
                end
                out = t
                return
            end
        end
    end)
    return out
end

-- One recipe's row (CC.rowsRun): its skill and learned checks.
local function buildRow(p, entry, playerObj)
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

    -- (QA B11-2) some build recipes do need learning (metal and welding): ask whether the player really knows it
    -- (the second argument), as the game's build window does; a recipe that needs none reads learned
    local learned = true
    if entry.needLearn then
        pcall(function()
            if not playerObj:isRecipeKnown(entry.recipe, true) then learned = false end
        end)
    end
    -- (QA B13-1) the status weighs learned too, as the Craft tab's does: decided before it, the row read unlocked here
    -- and locked in the scan, and flipped every refresh
    local status = (hasSkill and learned) and "unlocked" or "locked"
    local rd = CC.refreshRow(p.pool, entry, p.gen, p.prevGen, status, hasSkill, learned, playerLevel)
    -- The list opens on Show: All, so a recipe short of skill is listed: its row carries the skill it is short of
    -- ("Carpentry 3") in the danger color, as the game's build list writes it in red (the director's call 6,
    -- Nov 25 2026). Asked only of a short row, once a refresh.
    rd.skillTag = (not hasSkill) and skillTagOf(entry, playerObj) or nil
    return rd
end

function ZeD.BuildingTab.gatherData(playerObj, win)
    buildBuildCatalog(playerObj)
    if not _flatRecipes then return { recipes = {}, categories = _categories, flatRecipes = _flatRecipes } end

    -- The rows are rewritten in place (CC.refreshRow), as the Craft tab's are; a dropped cache
    -- starts a new data table and nothing carries into it.
    local data = CC.rowsRun(win, "build", ROWS_MS, win._buildCache, _flatRecipes, buildRow, playerObj)
    data.categories, data.flatRecipes = _categories, _flatRecipes
    win._buildCache = data
    return data
end

-- The catalog made ahead (the hitch hunt, Dec 21 2026), a tick's worth; true once it is made. (The rows are not: 189
-- of them take 2 ms.)
if CC.aheadAdd then
    CC.aheadAdd(function(playerObj)
        return buildCatalogAhead(playerObj)
    end)
end

-- ============================================================================
-- DETAIL GATHERING — container scan + tool availability
-- ============================================================================

local function gatherDetail(rd, playerObj, win)
    local containers = CC.gatherDetail(rd, playerObj, win, "build")

    -- Building doesn't have batch qty — always 1
    rd.maxBatchQty = 1
end

-- ============================================================================
-- THE CURSOR'S UPKEEP: what the game's build panel does for its cursor while it is up
-- (QA cb sweep, Nov 25 2026). The game keeps one BuildLogic and one cursor per build
-- window (ISBuildPanel); ZeD has no panel, so each player's last build is kept here:
--   _active[pn] = { cursor, logic, player, sq = { x, y, z } }
-- ============================================================================

local _active = {}

-- The materials chosen on the build card (its alternatives list, CC.togglePick: picks[input index] = the item's
-- full type) put on the build's logic, as the game's build window does with its manual select: the logic goes to
-- manual select, its slots are filled the game's way first (autoPopulateInputs, as ISBuildPanel), then each chosen
-- slot is cleared and offered only items of the chosen type from the containers (ISCraftInventoryPanel's
-- offerInputItem). The logic is the cursor's (ISBuildIsoEntity.buildPanelLogic), so the build consumes the chosen
-- items, and the B7 move in tryBuild (getAllInputItems) carries them. (the director's call 7, Nov 25 2026)
-- picks: nil or { [input index] = full type }. Returns true when any pick was put on the logic.
local function applyPicks(logic, entry, picks, containers)
    if not (logic and entry and entry.inputDefs and picks and containers) then return false end
    local any = false
    for idx = 1, #entry.inputDefs do if picks[idx] then any = true end end
    if not any then return false end
    pcall(function()
        logic:setManualSelectInputs(true)
        logic:autoPopulateInputs()
        for idx, def in ipairs(entry.inputDefs) do
            local pick, script = picks[idx], def.inputRef
            if pick and script and script:getResourceType() == ResourceType.Item then
                logic:setManualSelectInputScriptFilter(script)
                local data = logic:getRecipeData():getDataForInputScript(script)
                logic:clearManualInputsFor(data)
                for ci = 0, containers:size() - 1 do
                    if data:isInputItemsSatisfied() then break end
                    local items = containers:get(ci):getItems()
                    for j = 0, items:size() - 1 do
                        if data:isInputItemsSatisfied() then break end
                        local it = items:get(j)
                        if it and it:getFullType() == pick then logic:offerInputItem(it) end
                    end
                end
            end
        end
        logic:setManualSelectInputScriptFilter(nil)
    end)
    return true
end

-- (B2, B7) The game's ISBuildPanel:createBuildIsoEntity(true): the cursor may build when the logic can
-- perform the recipe (or BuildCheat is on) and no build of it is under way; else it is blocked (drawn red).
local function rearm(a)
    if not (a and a.cursor and a.logic) then return end
    local canBuild = false
    pcall(function() canBuild = a.logic:canPerformCurrentRecipe() and true or false end)
    pcall(function() if a.player:isBuildCheat() then canBuild = true end end)
    pcall(function() if a.logic:isCraftActionInProgress() then canBuild = false end end)
    a.cursor.blockBuild = not canBuild
end

-- whether the cursor of a is still player pn's drag
local function cursorUp(a, pn)
    local cell = getCell and getCell()
    return cell ~= nil and a ~= nil and a.cursor ~= nil and cell:getDrag(pn) == a.cursor
end

-- (B7) The game's ISBuildPanel:update: when the player has moved a square, the containers are read again and
-- set on the logic, so a build placed away from where Build was pressed takes from what is in reach where it
-- is built. The list frozen at the press ran the build action there for nothing (QA: the cross 8 tiles away, 1
-- action, 0 objects, nothing used). Kept while the cursor is up or a build of it is still under way.
local function refreshContainers(player)
    if not player or not player.getPlayerNum then return end
    local pn = player:getPlayerNum()
    local a = _active[pn]
    if not a then return end
    if not a.logic then   -- (a paint or wallpaper cursor: nothing to keep but whether it is up)
        if not cursorUp(a, pn) then _active[pn] = nil end
        return
    end
    local busy = false
    pcall(function() busy = a.logic:isCraftActionInProgress() and true or false end)
    if not busy and not cursorUp(a, pn) then _active[pn] = nil; return end
    local sq = player:getCurrentSquare()
    if not sq then return end   -- (a teleport, as the game's hasPlayerMoved)
    local x, y, z = sq:getX(), sq:getY(), sq:getZ()
    local last = a.sq
    if last and last.x == x and last.y == y and last.z == z then return end
    a.sq = { x = x, y = y, z = z }
    local containers = CC.craftContainers(player)
    local changed = false
    pcall(function() changed = a.logic:setContainers(containers) and true or false end)
    if changed then
        a.cursor.containers = containers
        -- (the chosen materials offered again from what is now in reach, before a build is placed; while one is
        -- under way its items are left as they are, as the game's panel leaves manual inputs on a container change)
        if a.picks and not busy then applyPicks(a.logic, a.entry, a.picks, containers) end
        if cursorUp(a, pn) then rearm(a) end
    end
end

-- (one handler: a reload of this file swaps it for its own, which reads the new _active)
if Events and Events.OnPlayerUpdate then
    local ev = Events.OnPlayerUpdate
    if ZeD._buildCursorUpkeep and ev.Remove then ev.Remove(ZeD._buildCursorUpkeep) end
    ZeD._buildCursorUpkeep = function(player) pcall(refreshContainers, player) end
    ev.Add(ZeD._buildCursorUpkeep)
end

--- (B5) The World window closed: the build cursor the Build tab started for player pn goes with it, as the
--- game's build window's close clears its cursor (ISBuildPanel:OnCloseWindow). A cursor started elsewhere
--- (Furniture, Place item, the game's own windows) is left alone.
function ZeD.BuildingTab.dropCursor(pn)
    pn = pn or 0
    local a = _active[pn]
    if not a then return false end
    if not cursorUp(a, pn) then return false end
    getCell():setDrag(nil, pn)
    return true
end

--- (B3) A build of player pn's is queued or running (the walk counts: the game's tryBuild starts the craft
--- action before the walk). The game holds its Build button while one is (ISWidgetBuildControl:prerender).
function ZeD.BuildingTab.buildInProgress(pn)
    local a = _active[pn or 0]
    if not (a and a.logic) then return false end
    local busy = false
    pcall(function() busy = a.logic:isCraftActionInProgress() and true or false end)
    return busy
end

-- ============================================================================
-- BUILD EXECUTION — BuildLogic + placement cursor
-- ============================================================================

function ZeD.BuildingTab.startBuild(win, state)
    local playerObj = win._playerObj
    if not playerObj then return end

    local recipeName = state.selected
    if not recipeName then return end

    local entry = _recipeByName and _recipeByName[recipeName]
    if not entry then return end

    -- (B3, QA cb sweep, Nov 25 2026) no second cursor while a build is queued or running: Build pressed during
    -- the walk started a new usable cursor; the game's Build is held then (ISWidgetBuildControl.lua:163-172)
    local pn = playerObj:getPlayerNum()
    if ZeD.BuildingTab.buildInProgress(pn) then return end

    local recipe = entry.recipe
    local containers = CC.craftContainers(playerObj)  -- (the game's list, the floor too, as ISBuildPanel: beast W25)

    -- Create BuildLogic and set recipe
    local ok, logic = pcall(function()
        local l = BuildLogic.new(playerObj, nil, nil)
        -- (as the game's ISBuildPanel: fill the recipe lookup first, or getSelectedBuildObject and
        -- getWallCoveringParams throw a NullPointerException and no cursor starts) (QA B5-8)
        local list = l:getAllBuildableRecipes()
        l:setRecipes(list)
        l:setRecipe(recipe)
        l:setContainers(containers)
        return l
    end)
    if not ok or not logic then return end

    -- The materials chosen on the card (the director's call 7, Nov 25 2026): a copy, so a pick changed on the
    -- card later does not change the cursor already up
    local picks = nil
    local cardPicks = state.picks and state.picks[recipeName]
    if cardPicks then
        for k, v in pairs(cardPicks) do picks = picks or {}; picks[k] = v end
    end
    local picked = applyPicks(logic, entry, picks, containers)

    -- Validate
    local canPerform = false
    pcall(function() canPerform = logic:canPerformCurrentRecipe() end)
    if not canPerform and not playerObj:isBuildCheat() then
        -- (the chosen items no longer cover the build: nothing starts, in the game's words, rather than a build
        -- from other items; the craft card's refusal, CC.startPickedCraft)
        if picked and HaloTextHelper and HaloTextHelper.addBadText then
            pcall(HaloTextHelper.addBadText, playerObj, getText("IGUI_CraftingWindow_Error_Inputs"))
        end
        return
    end

    -- Get build object info
    local okInfo, objectInfo = pcall(function() return logic:getSelectedBuildObject() end)

    -- Check for wall covering params
    local okWC, wallCoveringParams = pcall(function() return logic:getWallCoveringParams() end)

    if okInfo and objectInfo then
        -- Standard build: ISBuildIsoEntity placement cursor.
        -- (B6, QA cb sweep, Nov 25 2026) It starts on the facing the preview card showed for this recipe
        -- (ObjectCardPreview leaves it on the state as nSprite, the cursor's own 1 W, 2 N, 3 E, 4 S); it
        -- started on W whatever the preview showed. No preview seen: W, as the game's panel starts it.
        local nSprite = 1
        local bf = state._buildFace
        if bf and bf.name == recipeName and type(bf.nSprite) == "number" and bf.nSprite >= 1 and bf.nSprite <= 4 then
            nSprite = bf.nSprite
        end
        local buildEntity = ISBuildIsoEntity:new(playerObj, objectInfo, nSprite, containers, logic)
        buildEntity.dragNilAfterPlace = false
        buildEntity.blockAfterPlace = true

        -- (the game's cursor equips a hammer itself, and the tool shown in the hands comes from the logic. No other tool
        -- is named here: tryBuild throws on a named one that is still in a crate. Dec 22 2026)

        local a = { cursor = buildEntity, logic = logic, player = playerObj, entry = entry, picks = picked and picks or nil }
        local sq0 = playerObj:getCurrentSquare()
        if sq0 then a.sq = { x = sq0:getX(), y = sq0:getY(), z = sq0:getZ() } end
        -- (B2, QA cb sweep, Nov 25 2026) After one placement blockAfterPlace leaves the cursor blocked, and
        -- every clear tile read red. The game's panel listens to its logic and re-arms the cursor when the
        -- build ends (onStopCraft, ISBuildPanel.lua:414-422) and when the containers change (onUpdateContainers);
        -- tryBuild and the build action's end call the logic's startCraftAction and stopCraftAction, which fire
        -- them. The same listeners here, on this cursor while it is still up (a cancelled one is not brought back).
        local function onStop()
            if _active[pn] ~= a then return end
            -- (the containers read afresh first, as the game's onStopCraft does: the build just used some)
            local cs = CC.craftContainers(playerObj)
            pcall(function() a.logic:setContainers(cs) end)
            a.cursor.containers = cs
            -- (the build used the chosen items: the next one is offered the same type again, call 7)
            if a.picks then applyPicks(a.logic, a.entry, a.picks, cs) end
            if cursorUp(a, pn) then rearm(a) end
        end
        local function onContainers()
            if _active[pn] == a and cursorUp(a, pn) then rearm(a) end
        end
        pcall(function() logic:addEventListener("onStopCraft", onStop, a) end)
        pcall(function() logic:addEventListener("onUpdateContainers", onContainers, a) end)
        -- (B7, QA cb sweep, Nov 25 2026) A cross placed 8 tiles from the crate holding its materials ran its build
        -- to the end and made nothing: the logic's containers, read again where the player stands, no longer held
        -- the crate when the build ended. The craft window's rule, as CC.moveCraftInputs does for crafts: the
        -- recipe's inputs not on the player are moved into the inventory before the walk, so the build has them;
        -- the kept ones (tools) go back after it, and every moved one goes back when the walk fails (no build).
        -- (Dec 22 2026, QA's read of the fixes, craft2-1 and craft2-3) What he carries, a worn bag's things too, goes with
        -- him and is used from where it is, as the game does. More than he can hold together is used where it lies, as
        -- the game does too: log stairs take 109 of weight, and the fifth log ended the queue, the build with it.
        -- (Dec 22 2026) The game's walk to a wall or to stairs clears the player's queue first (walkAdjWall, walkAdj):
        -- it threw away the moves queued just before it, so the build ran without its materials. The game queues
        -- nothing before that walk. Here the queue is cleared before the moves and the walk keeps them.
        local function isStairs(self)
            local ok, v = pcall(function() return luautils.stringEnds(self.objectInfo:getScript():getName(), "Stairs") end)
            return ok and v or false
        end
        buildEntity.walkTo = function(self, wx, wy, wz)
            local stairs = isStairs(self)
            if not stairs and not self.isWallLike then return ISBuildIsoEntity.walkTo(self, wx, wy, wz) end
            local sq = getCell():getGridSquare(wx, wy, wz)
            if not stairs then return luautils.walkAdjWall(playerObj, sq, self.north, true) end
            -- (the foot of the stairs, not their top, and none of the tiles they will stand on)
            local taken = self:getOccupiedTiles(sq)
            if self.north then sq = getCell():getGridSquare(wx + 2, wy, wz)
            else sq = getCell():getGridSquare(wx, wy + 2, wz) end
            return luautils.walkAdj(playerObj, sq, true, taken)
        end
        -- (punch 356) The containers read again as the build starts, those out of reach left out: with one left in, the
        -- game makes nothing at its end. They are read as he walks too, but another build picked meanwhile takes that
        -- over; and a pile too heavy to pick up may be too far from here: then he says so, and no time goes into it.
        local function startHere(act, start)
            local here = { containers = CC.craftContainers(playerObj), character = playerObj }
            pcall(CC.leaveFar, here, logic)
            local can = true
            pcall(function()
                logic:setContainers(here.containers)
                if a.picks then applyPicks(logic, entry, a.picks, here.containers) end
                can = logic:canPerformCurrentRecipe() or playerObj:isBuildCheat() or ISBuildMenu.cheat
            end)
            if can then return start(act) end
            CC.sayRefused(playerObj, CC.refusedWords(playerObj, recipe))
            act:forceStop()
        end
        buildEntity.tryBuild = function(self, bx, by, bz)
            if (self.isWallLike or isStairs(self)) and not (ISBuildMenu and ISBuildMenu.cheat) then
                ISTimedActionQueue.clear(playerObj)
            end
            local keep, all = {}, {}
            pcall(function()
                local lg = self.buildPanelLogic
                if not lg then return end
                lg:canPerformCurrentRecipe()   -- (fills the recipe's inputs from the containers)
                local data = lg:getRecipeData()
                if not data then return end
                local items = data:getAllInputItems()
                local back = data:getAllPutBackInputItems()
                local move, total = {}, 0
                for i = 0, items:size() - 1 do
                    local it = items:get(i)
                    local c = it and it:getContainer()
                    if c and not c:isInCharacterInventory(playerObj) then
                        move[#move + 1] = it
                        total = total + it:getUnequippedWeight()
                    end
                end
                if #move == 0 or not playerObj:getInventory():hasRoomFor(playerObj, total) then return end
                for _, it in ipairs(move) do
                    ISInventoryPaneContextMenu.transferIfNeeded(playerObj, it)
                    all[#all + 1] = it
                    if back:contains(it) then keep[#keep + 1] = it end
                end
            end)
            local q = ISTimedActionQueue.getTimedActionQueue(playerObj)
            local old = {}
            if q and q.queue then for i = 1, #q.queue do old[q.queue[i]] = true end end
            ISBuildIsoEntity.tryBuild(self, bx, by, bz)
            local built = false
            local after = q and q.queue
            if after then
                -- (the whole queue: the walk may have cleared what was there. One that was there is another build's)
                for i = 1, #after do
                    if after[i].Type == "ISBuildAction" and not old[after[i]] then
                        built = true
                        CC.countOnDone(after[i], playerObj, recipeName, "ZeD_BuildCounts")
                        local start = after[i].start
                        after[i].start = function(act) return startHere(act, start) end
                    end
                end
            end
            if #all > 0 then CC.returnCraftInputs(playerObj, built and keep or all) end
        end
        _active[pn] = a

        getCell():setDrag(buildEntity, pn)
    elseif okWC and wallCoveringParams then
        -- Wall covering: paint or wallpaper cursor
        local cursor
        -- (a mod's own wall work, "Wallpapers and More Paint": its siding, tiles and moldings name themselves paint or
        -- plaster, and the mod picks their cursor in the game's build panel; asked here on a stand-in for it. No cursor
        -- from it: the mod refused, and the character has said why)
        local theirs = ISBuildPanel and ISBuildPanel.createBuildIsoEntity
        if theirs and ZeD.StepAside and ZeD.StepAside.ownerOfFn and ZeD.StepAside.ownerOfFn(theirs) then
            local panel = { player = playerObj, logic = logic }
            local okM, err = pcall(theirs, panel)
            if not okM then
                print("[ZeD] Build: a mod's wall covering failed: " .. tostring(err))
            elseif panel.buildEntity then
                cursor = panel.buildEntity
            else
                return
            end
        end
        if cursor then
            -- (the mod's)
        elseif wallCoveringParams.actionType == WallCoveringType.WALLPAPER then
            cursor = ISPaperCursor:new(playerObj, wallCoveringParams.wallpaperType,
                WallPaper["wall"][wallCoveringParams.wallpaperType])
        else
            cursor = ISPaintCursor:new(playerObj, wallCoveringParams.actionType:toString(),
                wallCoveringParams)
        end
        -- (the cursor queues its paint, plaster or paper action last)
        local create = cursor.create
        cursor.create = function(self, x, y, z, north, sprite)
            create(self, x, y, z, north, sprite)
            local q = ISTimedActionQueue.getTimedActionQueue(playerObj)
            local last = q and q.queue and q.queue[#q.queue]
            local t = last and last.Type
            if t == "ISPaintAction" or t == "ISPlasterAction" or t == "ISWallpaperAction" or t == "ISPaintSignAction" then
                CC.countOnDone(last, playerObj, recipeName, "ZeD_BuildCounts")
            end
        end
        _active[pn] = { cursor = cursor, player = playerObj }   -- (B5: the window's close drops it too)
        getCell():setDrag(cursor, pn)
    end

    -- Reset state
    -- (the rows stay: dropped, they forgot the game's answers and Show: Ready emptied)
    state.qty = 1
    state.filterDirty = true
    win["_buildContainerAt"] = nil
    win["_buildTypeCache"] = nil      -- invalidate type cache
end

-- ============================================================================
-- CONFIG TABLE
-- ============================================================================

local buildConfig = {
    prefix      = "build",
    titleKey    = "UI_ZeD_World_TabBuilding",    -- the tab's title, the World window's word for it
    pinKey      = "ZeD_BuildPins",
    countKey    = "ZeD_BuildCounts",
    buildLabel  = "IGUI_CraftingWindow_Build",   -- a key (CraftingCore translates it where it draws)
    startAction = function(win, state)
        ZeD.BuildingTab.startBuild(win, state)
    end,
    -- The card's alternatives list picks the materials (the director's call 7, Nov 25 2026): the craft card's own
    -- pick list and marks (CC.togglePick, stampAltPick, the pad's altPick stops). startBuild puts the picks on the
    -- build's logic itself (applyPicks), so the craft's picked start (a handcraft logic) is not run: ownPicks.
    pickIngredients = true,
    ownPicks        = true,
}

-- ============================================================================
-- TAB STATE — per-window, stored on win object
-- ============================================================================

local function getState(win)
    if not win._buildState then
        win._buildState = CC.createState()
        -- Build opens on Show: All, every recipe listed, the ones short of skill with that skill in the danger
        -- color (rd.skillTag), as the game's build list shows them (the director's call 6, Nov 25 2026). It
        -- opened on Known (KISS #17), which hid them. The Craft tab's default is its own and stays.
        win._buildState.show = "all"
    end
    return win._buildState
end

-- ============================================================================
-- MAIN RENDERER
-- ============================================================================

function ZeD.BuildingTab.render(panel, win, x, y, w, h)
    local state = getState(win)

    -- Throttled data refresh
    local data = ZeD.BuildingTab.gatherData(win._playerObj, win)

    -- Can each be built now? Vanilla's build logic answers for every recipe
    -- (CC.logicScan); the quick round-robin scan covers the rest.
    if CC.logicScan(data, win, "build", function() return BuildLogic.new(win._playerObj, nil, nil) end) then
        state.filterDirty = true
    end
    CC.backgroundIngredientScan(data, win, "build")

    -- Gather detail for selected recipe
    if state.selected then
        local selRd = data.byName and data.byName[state.selected] or nil
        if selRd then
            gatherDetail(selRd, win._playerObj, win)
        end
    end

    -- Delegate to CraftingCore
    CC.render(panel, win, x, y, w, h, state, buildConfig, data)
end

-- ============================================================================
-- CLICK HANDLER
-- ============================================================================

-- A second click on the same row within this long is a double-click (the Equipment tab's time)
ZeD.BuildingTab.DOUBLE_MS = 300

-- The recipe row under (x, y) in this frame's zones, or nil: only a row inside the list's view, and none while a
-- list or select is open (that click only shuts it), as CC.onClick reads them.
local function rowAt(state, x, y)
    if state.catDropdownOpen or state.sortMenuOpen or state.showMenuOpen or state.stDropdownOpen then return nil end
    local lg = state._listGeo
    if lg and (y < lg.viewY or y >= lg.viewY + lg.viewH) then return nil end
    for _, z in ipairs(state.zones or {}) do
        if z.type == "recipeRow" and x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then return z.id end
    end
    return nil
end

function ZeD.BuildingTab.onClick(win, x, y)
    local state = getState(win)
    local row = rowAt(state, x, y)
    local took = CC.onClick(state, buildConfig, win, x, y, win._playerObj)
    -- A double-click on a recipe row starts placing it, as the game's build window does (ISBuildPanel:onDoubleClick);
    -- the first click has opened its card, so the second is Build pressed on it, with its checks (startBuild: the
    -- recipe can be built, no build under way). The pad's way is A on the row, which opens the card with the focus
    -- on Build, and A again. (the director's call 5, Nov 25 2026)
    if row then
        local now = getTimestampMs()
        local w1 = win._buildRowClick
        if w1 and w1.name == row and now - w1.t <= ZeD.BuildingTab.DOUBLE_MS and state.selected == row then
            win._buildRowClick = nil
            CC.runStart(win, state, buildConfig.startAction)
        else
            win._buildRowClick = { name = row, t = now }
        end
    end
    return took
end

-- ============================================================================
-- PAD B ON THE CARD (QA cb sweep, Nov 25 2026, B11)
-- ============================================================================

-- The card's stops (its sections, an input's alternatives, the header icon, Build) had no B: with no onCancel the
-- focus manager's B stopped the running action instead, perhaps the build itself, and the card stayed. B now
-- closes the card, as Escape does with the mouse (CC.takeEscape), and the focus goes back to its row. With no
-- card open the press falls through as before. Stops that already have a B (open lists) keep theirs.
-- (the alternatives list's stops too, now that it picks the materials: B there leaves the list first, as the
-- Craft tab's B does, CC.padBack; the director's call 7, Nov 25 2026)
local CARD_KINDS = { cardSection = true, slotAlt = true, icon = true, actBuild = true,
    altPick = true, altBack = true, altOwned = true, modBtn = true }

function ZeD.BuildingTab.cardCancels(win, elements)
    local state = win and win._buildState
    if not (state and elements) then return end
    for _, el in ipairs(elements) do
        if type(el) == "table" and CARD_KINDS[el.craftKind] and not el.onCancel then
            el.onCancel = function(w, e)
                if state.altSlotName then return CC.padBack(state, e) end
                local name = state.selected
                if not name then return false end
                CC.closeCraft(state)
                local Fo = ZeD.Input and ZeD.Input.Focus
                if Fo and Fo.focusByIdSoon then Fo.focusByIdSoon(w, "worldTabContent", "build:row:" .. tostring(name)) end
                return true
            end
        end
    end
end

-- ============================================================================
-- RIGHT-CLICK HANDLER
-- ============================================================================

function ZeD.BuildingTab.onRightClick(win, x, y)
    local state = getState(win)
    return CC.onRightClick(state, buildConfig, win, x, y)
end

-- ============================================================================
-- MOUSE WHEEL HANDLER
-- ============================================================================

function ZeD.BuildingTab.onMouseWheel(win, del, x, y)
    local T = ZeD.T
    local state = getState(win)
    return CC.onMouseWheel(state, del, x, y, 0, T.px(CC.DRAWER_W))
end

-- ============================================================================
-- REGISTRATION
-- ============================================================================

function ZeD.BuildingTab.register(dispatchTable)
    dispatchTable["build"] = ZeD.BuildingTab.render
end
