-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/CraftOutputDestination.lua
-- ============================================================================
-- SUPPORT FOR CRAFT OUTPUT DESTINATION (mod id CraftOutputDestination, Workshop 3776741805). Client.
--
-- The mod puts an Output list in the game's crafting window: where finished things go (the character, the ground, a
-- bag, furniture or a vehicle in reach). ZeD's Craft tab has the same list on the recipe, under Outputs, in the mod's own words
-- (ZeD_CraftOptions.lua). The mod's choice is kept and used by the mod: it puts the finished things away itself.
--
-- As the mod's window does, a place left behind (a bag put down, a crate walked away from) reads Character, and the
-- craft goes there.
--
-- Test: ZeDUI/tools/qa/craft_options_sim.lua
-- ============================================================================

local MOD_ID = "CraftOutputDestination"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        if tostring(list:get(i)):gsub("^\\", "") == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "CraftOutputDestination_UI"
require "ZeD/CraftingCore"
require "ZeD/ZeD_CraftOptions"

local COD = CraftOutputDestination
if type(COD) ~= "table" or type(COD.buildDestinationList) ~= "function" or type(COD.setSelection) ~= "function"
    or type(COD.getSelection) ~= "function" then return end

local EVERY_MS = 1000   -- the places in reach are read again after this

local function sameRef(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or a.type ~= b.type then return false end
    for _, k in ipairs({ "itemId", "vehicleId", "partId", "x", "y", "z", "index" }) do
        if tostring(a[k]) ~= tostring(b[k]) then return false end
    end
    return true
end
-- is this place the chosen one (as the mod's own window tells it)
local function isChosen(sel, d)
    if (sel.kind or "inventory") ~= d.kind then return false end
    if d.kind == "inventory" or d.kind == "ground" then return true end
    if sel.ref and d.ref then return sameRef(sel.ref, d.ref) end
    if sel.itemId and d.itemId then return tostring(sel.itemId) == tostring(d.itemId) end
    return sel.container ~= nil and sel.container == d.container
end
local function chosenIn(list, playerObj)
    local sel = COD.getSelection(playerObj) or {}
    for i, d in ipairs(list) do if isChosen(sel, d) then return i end end
    return 1   -- (the character, the mod's first)
end
local function choose(playerObj, d)
    COD.setSelection(playerObj, d.kind, d.container, d.itemId, d.label, d.ref)
end

local kept = {}   -- player number -> { who, at, list, spec }
ZeD.CraftOptions.add(MOD_ID, function(playerObj)
    local pn, now = playerObj:getPlayerNum(), getTimestampMs()
    local k = kept[pn]
    if not k or k.who ~= playerObj or now - k.at > EVERY_MS or now < k.at then
        local list = COD.buildDestinationList(playerObj)
        local row = { kind = "list", id = "output", label = getText("UI_CraftOutput_Label"), help = getText("UI_CraftOutput_Tip"), choices = {} }
        for i, d in ipairs(list) do row.choices[i] = { id = i, label = tostring(d.label or "?") } end
        row.pick = function(i) if list[i] then choose(playerObj, list[i]) end end
        k = { who = playerObj, at = now, list = list, row = row, spec = { rows = { row } } }
        kept[pn] = k
    end
    if #k.list == 0 then return nil end
    k.row.active = chosenIn(k.list, playerObj)
    return k.spec
end)

-- before a craft is queued the choice is set again from what is in reach now, as the mod's window does at its button
ZeD.CraftingCore.addStartGuard(MOD_ID, function(playerObj)
    local list = COD.buildDestinationList(playerObj)
    local d = list[chosenIn(list, playerObj)]
    if d then choose(playerObj, d) end
end)

-- each queued craft keeps the place it was started with (the mod stamps the game's crafts the same way)
if type(COD.stampAction) == "function" then
    local prep = ZeD.CraftingCore.prepCraftAction
    ZeD.CraftingCore.prepCraftAction = function(action, playerObj, ...)
        prep(action, playerObj, ...)
        if action then
            local ok, err = pcall(COD.stampAction, action, playerObj)
            if not ok then print("[ZeD] ModSupport: Craft Output Destination: " .. tostring(err)) end
        end
    end
end

print("[ZeD] ModSupport: Craft Output Destination (its Output list on the Craft tab's recipe)")
