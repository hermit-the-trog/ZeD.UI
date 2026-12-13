-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/GeneralMod.lua
-- ============================================================================
-- SUPPORT FOR SAFEHOUSE & FACTION MANAGER (mod id GeneralMod, Workshop
-- 3702832442). Client.
--
-- The mod keeps a server's safehouse and faction rules on the game's own
-- windows, and tells its server log what was done there. ZeD's cards stand in
-- for those windows, so its limits were not kept and nothing was logged. Here:
--   the most members of a safehouse or a faction: Add Player counts them
--     ("Add Player (5 / 5)", as the mod writes it) and grays at the limit
--   its hidden admins stay out of the Add Player list
--   factions locked: no faction is opened or made
--   melee PVP in factions not allowed: the tick is off and grayed
--   each act goes to the mod's log, in the mod's own words
-- Its territory claims, VIP data and border highlight run on their own.
--
-- A VIP gets no more buttons than a member: the game's server takes an
-- invitation, or another player's removal, from the owner's connection alone
-- (AntiCheatSafeHouseOwner, AntiCheatSafeHouseMember), and counts a try by
-- anyone else toward a kick.
--
-- Test: ZeDUI/tools/qa/safehouse_manager_sim.lua
-- ============================================================================

local MOD_ID = "GeneralMod"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

require "ZeD/ZeD_Claims"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.GeneralMod = S
local C = ZeD.Claims

-- the server's settings for the mod (nil before they arrive)
local function vars() return SandboxVars and SandboxVars.GeneralMod or nil end

-- how many are in, as the mod counts them: the game's own list (a faction's leaves its owner out)
local function count(v)
    local list = v and v.obj and v.obj:getPlayers()
    return list and list:size() or 0
end

-- (the mod's own numbers where a server has none set: General_Hook.lua, Faction_UI.lua)
local function most(kind, sv)
    if kind == "safe" then return sv.MaxSafehouseMembers or 5 end
    return sv.MaxFactionMembers or 10
end

-- the admins the server hides: "name, name"
local hidText, hid = nil, {}
local function hidden(sv, who)
    if not (sv.SafehouseAdminsInvisible and sv.SafehouseAdmins) then return false end
    if hidText ~= sv.SafehouseAdmins then
        hidText, hid = sv.SafehouseAdmins, {}
        for name in string.gmatch(hidText, "([^,]+)") do hid[(string.gsub(name, "^%s*(.-)%s*$", "%1"))] = true end
    end
    return hid[who] == true
end

function S.guard(act, kind, v, who)
    local sv = vars()
    if not sv then return nil end
    if act == "add" then
        local n, max = count(v), most(kind, sv)
        local label = getText("IGUI_SafehouseUI_AddPlayer") .. " (" .. tostring(n) .. " / " .. tostring(max) .. ")"
        if n >= max then return label, label end
        return nil, label
    elseif act == "show" then
        -- (the mod hides them in the safehouse's list alone)
        if kind == "safe" and hidden(sv, who) then return true end
    elseif act == "faction" then
        if sv.SandboxFactionLock then return getText("IGUI_FactionUI_Disabled") end
    elseif act == "pvp" then
        if sv.AllowFactionPvp == false then
            -- (as the mod does while its window shows: a tick left on goes off, and the server hears)
            if v and v.pvp and not C.qaHold then C.factionPvp(false) end
            return ZeD.tr("UI_ZeD_Cl_RespawnOff")
        end
    end
    return nil
end

-- the mod's log lines, as its own windows send them (Vanilla_SafeHouse_Log.lua, Vanilla_Faction_Log.lua)
local HOUSE = { claim = "claim", invite = "addPlayer", remove = "removePlayer", owner = "changeOwner" }

function S.watch(act, kind, obj, value)
    if kind == "safe" then
        local command = HOUSE[act]
        if command then sendClientCommand("VanillaSafehouse", command, { target = value }) end
        return
    end
    local what = tostring(value)
    local name = obj and tostring(obj:getName()) or ""
    local text
    if act == "create" then text = " creo faccion " .. what
    elseif act == "invite" then text = " agrego a " .. what .. " a " .. name
    elseif act == "owner" then text = " cambio owner a " .. what .. " en " .. name
    elseif act == "remove" then text = " elimino a " .. what .. " de " .. name
    elseif act == "rename" then text = " cambio nombre a " .. what
    elseif act == "tag" then text = " cambio tag a " .. what
    elseif act == "disband" then text = " disolvio faccion " .. name end
    if text then sendClientCommand("FactionLog", "log", { text = "Owner: " .. C.me() .. text }) end
end

C.addGuard(MOD_ID, S.guard)
C.addWatch(MOD_ID, S.watch)

print("[ZeD] Safehouse & Faction Manager support loaded")
return S
