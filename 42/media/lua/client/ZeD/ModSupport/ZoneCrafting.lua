-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ZoneCrafting.lua
-- ============================================================================
-- SUPPORT FOR ZONE CRAFTING (mod id home_inventory_zone_crafting, Workshop 3786669030; needs Home Inventory). Client.
--
-- The mod lets a craft draw on everything in the home zone the player stands in. Two things on ZeD's Craft tab:
--   * its options, a section of the recipe named for the mod: Enable, Output location, Drop output if inventory is
--     full, Show activity messages. Its own settings, in its own words, set through the mod.
--   * a craft in a home zone whose ingredients are not all on the character is started by the mod's own craft start
--     (ISWidgetHandCraftControl.startHandcraft, as it wraps it): it fetches each one, then crafts. ZeD's start moved them one by one,
--     and the game clears the queue at each walk, so only the last one was fetched.
--
-- Test: ZeDUI/tools/qa/craft_options_sim.lua
-- ============================================================================

local MOD_ID = "home_inventory_zone_crafting"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "HomeInventoryZoneCraftingInit"
require "ZeD/CraftingCore"
require "ZeD/ZeD_CraftOptions"

local S = HomeInventoryZoneCrafting and HomeInventoryZoneCrafting.Settings
local Manager = HomeInventory and HomeInventory.Manager
if type(S) ~= "table" or type(S.get) ~= "function" or type(S.set) ~= "function" then return end

local title = "Zone Crafting"
pcall(function() title = getModInfoByID(MOD_ID):getName() or title end)

-- one setting changed, the others as they are
local function set(playerObj, key, value)
    local now = S:get(playerObj)
    local v = { enabled = now.enabled, outputLocation = now.outputLocation, dropOutputWhenFull = now.dropOutputWhenFull, showStatusMessages = now.showStatusMessages }
    v[key] = value
    S:set(playerObj, v)
end

-- (the mod's label ends with a colon; ZeD's do not)
local function words(key) return (tostring(getText(key)):gsub("%s*:%s*$", "")) end

local specs = {}   -- player number -> its spec
local function specFor(playerObj)
    local pn = playerObj:getPlayerNum()
    local s = specs[pn]
    if s and s.who == playerObj then return s end
    local function check(id, key, label)
        return { kind = "check", id = id, label = words(label), press = function() set(playerObj, key, not S:get(playerObj)[key]) end }
    end
    s = { who = playerObj, title = title }
    s.enable = check("enable", "enabled", "UI_ZoneCrafting_Enable")
    s.where = { kind = "list", id = "where", label = words("UI_ZoneCrafting_OutputLocation"),
        choices = { { id = "inventory", label = words("UI_ZoneCrafting_OutputInventory") }, { id = "floor", label = words("UI_ZoneCrafting_OutputFloor") } },
        pick = function(id) set(playerObj, "outputLocation", id) end }
    s.drop = check("drop", "dropOutputWhenFull", "UI_ZoneCrafting_DropWhenFull")
    s.says = check("says", "showStatusMessages", "UI_ZoneCrafting_ShowStatusMessages")
    s.rows = { s.enable, s.where, s.drop, s.says }
    specs[pn] = s
    return s
end

ZeD.CraftOptions.add(MOD_ID, function(playerObj)
    local s, now = specFor(playerObj), S:get(playerObj)
    local off = not now.enabled
    s.enable.on = now.enabled
    s.where.active, s.where.disabled = now.outputLocation, off
    s.drop.on, s.drop.disabled = now.dropOutputWhenFull, off or now.outputLocation == "floor"   -- (as the mod's window grays it)
    s.says.on, s.says.disabled = now.showStatusMessages, off
    return s
end)

-- ---------------------------------------------------------------------------
-- the craft
-- ---------------------------------------------------------------------------
local function noop() end

local function queueOf(playerObj)
    local q = ISTimedActionQueue.getTimedActionQueue(playerObj)
    return q and q.queue or {}
end
-- what run() adds to the queue (it may empty it first)
local function added(playerObj, run)
    local had, out = {}, {}
    for _, a in ipairs(queueOf(playerObj)) do had[a] = true end
    run()
    for _, a in ipairs(queueOf(playerObj)) do if not had[a] then out[#out + 1] = a end end
    return out
end

if Manager and type(Manager.getZonePlayerIsIn) == "function" and ISWidgetHandCraftControl then
    ZeD.CraftingCore.addStarter(MOD_ID, function(playerObj, logic, qty, onCrafts)
        if not S:get(playerObj).enabled or not Manager:getZonePlayerIsIn(playerObj) then return nil end
        local data = logic:getRecipeData()
        local items = data and data:getAllInputItems()
        local away = false
        for i = 0, (items and items:size() or 0) - 1 do
            local c = items:get(i) and items:get(i):getContainer()
            if c and not c:isInCharacterInventory(playerObj) then away = true; break end
        end
        if not away then return nil end
        -- (QA, Dec 14 2026: with the parts in crates the craft fetched them, then made nothing and put them back,
        -- "expected argument of type KahluaTable, got Boolean" in ISHandcraftAction.new) the mod hands the logic on to the
        -- game's craft start, which reads the chosen inputs; ZeD's start check makes its logic without manual select, so
        -- there were none. The game's own craft window sets it and fills the slots (ISHandCraftPanel), and so does this.
        pcall(function()
            logic:setManualSelectInputs(true)
            logic:autoPopulateInputs()
        end)
        local list = added(playerObj, function()
            ISWidgetHandCraftControl.startHandcraft({
                player = playerObj, logic = logic, allowBatchCraft = true, craftTimes = math.max(1, qty or 1),
                onHandcraftActionStart = noop, onHandcraftActionComplete = noop, onHandcraftActionCancelled = noop,
                triggerEvent = noop,
            }, false)
        end)
        -- what ZeD follows: the crafts, and the mod's last step, which makes them when the fetching is done
        local mine = {}
        for _, a in ipairs(list) do
            local make = a.startCraft
            if type(make) == "function" then a.startCraft = function() onCrafts(added(playerObj, make)) end end
            if make or a.craftRecipe then mine[#mine + 1] = a end
        end
        return mine
    end)
end

print("[ZeD] ModSupport: Zone Crafting (its options on the Craft tab's recipe, and its own start in a home zone)")
