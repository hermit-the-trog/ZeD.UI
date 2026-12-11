-- ZeDUI/tools/qa/p311_old.lua (Dec 10 2026, QA): CC.logicScan as it was before punch 311 (db1de4cad^), kept under another name
-- for a before and after in one run. Test only; p311_craft.lua swaps it in and puts the shipped one back.
local CC = ZeD.CraftingCore
local LOGIC_EVERY_MS = 1200
local LOGIC_FULL_MS  = 6000

-- What the game's per-recipe answers rest on, read cheaply: each container in reach
-- with its item count and weight, the recipes known, every skill level,
-- the player's square. While it reads the same, setContainers / setRecipes (the game recomputes every
-- recipe) are not called again; they still are every LOGIC_FULL_MS, for what it does not see (an item's
-- condition, freshness or heat).
-- Returns the numbers as one string, and the square (compared as an object, as the containers are:
-- ItemContainer's toString is its type and owner, not which one it is).
local function logicSig(playerObj, containers)
    local parts = {}
    for i = 0, containers:size() - 1 do
        local c = containers:get(i)
        parts[#parts + 1] = tostring(c:getItems():size())
        parts[#parts + 1] = tostring(c:getContentsWeight())
    end
    local kr = playerObj:getKnownRecipes()
    parts[#parts + 1] = tostring(kr and kr:size() or -1)
    local pl = PerkFactory.PerkList
    for i = 0, pl:size() - 1 do parts[#parts + 1] = tostring(playerObj:getPerkLevel(pl:get(i))) end
    return table.concat(parts, "|"), playerObj:getCurrentSquare()
end

-- The same containers, in the same order, as the list the logic was last given.
local function sameContainers(a, b)
    if not a or a:size() ~= b:size() then return false end
    for i = 0, b:size() - 1 do
        if a:get(i) ~= b:get(i) then return false end
    end
    return true
end

-- always: skip the signature and set the recipes in full every scan (the Craft tab at a bench).
-- findSurface (optional): returns the table or counter the hand recipes are made on, asked once per
-- scan (not per recipe); the logic is handed it as vanilla's hand craft panel does, and a new one
-- sets the recipes again. Without it the game refuses every any-surface recipe. (QA B6-14)
function ZEDQA_oldLogicScan(data, win, prefix, makeLogic, always, findSurface)
    local recipes = data and data.recipes
    if not recipes or #recipes == 0 or not makeLogic then return false end
    local now = getTimestampMs()
    local atKey = "_" .. prefix .. "LogicAt"
    if win[atKey] and now - win[atKey] < LOGIC_EVERY_MS then return false end
    win[atKey] = now
    local lKey, dKey = "_" .. prefix .. "Logic", "_" .. prefix .. "LogicData"
    local sKey = "_" .. prefix .. "LogicSig"
    local logic = win[lKey]
    if not logic then
        local ok, l = pcall(makeLogic)
        if not ok or not l then
            for _, rd in ipairs(recipes) do rd.fromLogic = nil end   -- (as below: no answer, none held)
            return false
        end
        logic = l
        win[lKey], win[dKey], win[sKey] = logic, nil, nil
        win["_" .. prefix .. "LogicSurface"] = nil   -- (a new logic holds no surface yet) (QA B6-14)
    end
    local ok = pcall(function()
        -- the containers as they are now (and the quick scan's cache and the Craft button's start check
        -- follow them), then the recipes: setting them fills the per-recipe cache from those containers
        local containers = CC.craftContainers(win._playerObj)  -- (beast W25)
        win["_" .. prefix .. "Containers"] = containers
        win["_" .. prefix .. "TypeCache"] = nil
        -- the list is made again only when the rows' recipes change (data.listId: the tabs keep one
        -- data table and its rows and mark a change of membership; a table without it keys on itself)
        local lk = "_" .. prefix .. "LogicList"
        local listId = data.listId or data
        if win[dKey] ~= listId or not win[lk] then
            local list = ArrayList.new()
            for _, rd in ipairs(recipes) do if rd.entry.recipe then list:add(rd.entry.recipe) end end
            win[lk] = list
            win[dKey] = listId
            win[sKey] = nil
        end
        -- (always: a bench bound, whose fuel, heat or fluid the signature cannot see; set every scan)
        local okS, sig, sq = false, nil, nil
        if not always then okS, sig, sq = pcall(logicSig, win._playerObj, containers) end
        if not okS then sig = nil end
        -- the craft surface, looked up once for the whole scan; a different one (or none now) is handed
        -- to the logic and forces the full set below, as vanilla re-checks on a new surface (QA B6-14)
        local surfChanged = false
        if findSurface then
            local surfKey = "_" .. prefix .. "LogicSurface"
            local surf = findSurface()
            local held = win[surfKey]   -- (nil: a new logic, which holds none)
            if surf ~= held then
                logic:setIsoObject(surf)
                win[surfKey] = surf
                surfChanged = true
            end
        end
        local fKey, qKey, ckKey = "_" .. prefix .. "LogicFullAt", "_" .. prefix .. "LogicSq", "_" .. prefix .. "LogicConts"
        if always or surfChanged or sig == nil or win[sKey] ~= sig or win[qKey] ~= sq or not sameContainers(win[ckKey], containers)
           or not win[fKey] or now - win[fKey] >= LOGIC_FULL_MS then
            logic:setContainers(containers)
            logic:setRecipes(win[lk])
            win[sKey], win[qKey], win[ckKey], win[fKey] = sig, sq, containers, now
        end
    end)
    if not ok then
        -- (the game would not answer, so its last answers no longer stand: the quick scan and
        -- the card's count take the recipes back. Kept, a craftable answer would hold until the
        -- game answered again, carried over by the rows rebuilt every 30 frames)
        win[lKey] = nil
        for _, rd in ipairs(recipes) do rd.fromLogic = nil end
        return false
    end
    local changed = false
    local getInfo = logic.getCachedRecipeInfo   -- (pcall'd with its arguments: no closure per recipe)
    for _, rd in ipairs(recipes) do
        local r = rd.entry.recipe
        if r and rd.status ~= "station" then
            local okI, info = pcall(getInfo, logic, r)
            if okI and info then
                local st
                if not info:isValid() then st = "locked"
                elseif info:isCanPerform() then st = "craftable"
                else st = "missing" end
                -- (a recipe not learned or short of skill stays locked whatever the materials say)
                if (rd.learned == false or rd.hasSkill == false) then st = "locked" end
                rd.fromLogic = true
                if st ~= rd.status then rd.status = st; changed = true end
            end
        end
    end
    return changed
end

print("ZEDQA pold old scan loaded: " .. tostring(ZEDQA_oldLogicScan ~= nil))
local function done() Events.OnTick.Remove(done); print("ZEDQA pold DONE") end
Events.OnTick.Add(done)
