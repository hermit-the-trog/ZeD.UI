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
--   its VIPs (Hermit's pick, Dec 12 2026): the owner's Make VIP and Remove VIP in a member's opened row, the mod's word
--     after a VIP's status, how many beside the count of players
--   its Highlight, the safehouse's border on the ground, at the right of Add Player's line
-- Its territory claims run on their own.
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

-- ---------------------------------------------------------------------------
-- ITS VIPS AND ITS HIGHLIGHT
-- ---------------------------------------------------------------------------
-- the safehouse's VIPs, as the mod's server keeps them: by its corner and size (General_Vip.lua, getSafehouseID)
local function vipsOf(h)
    local data = ModData.get("GeneralModData")
    if not (data and data.vips and h) then return {} end
    return data.vips[tostring(h:getX()) .. ":" .. tostring(h:getY()) .. ":" .. tostring(h:getW()) .. ":" .. tostring(h:getH())] or {}
end

-- The mod's window counts to the server's MaxVip, its server stops at MaxSafehouseVips, or 3 where none is set
-- (General_Server.lua, SetVip), and says nothing when it does: the lower of the two is what can be had.
local function mostVips(sv) return math.min(sv.MaxVip or 5, sv.MaxSafehouseVips or 3) end

-- the mod's word for a VIP, 20 letters at most; "VIP" where the server set none
local function vipWord(sv)
    local s = string.gsub(tostring(sv.VipLabel or ""), "^%s*(.-)%s*$", "%1")
    if s == "" then return "VIP" end
    return string.sub(s, 1, 20)
end

local function vipAct(h, who, is, full, max)
    return {
        id = "vip", text = ZeD.tr(is and "UI_ZeD_Sfm_RemoveVip" or "UI_ZeD_Sfm_MakeVip"),
        help = ZeD.tr(is and "UI_ZeD_Sfm_HelpRemoveVip" or "UI_ZeD_Sfm_HelpMakeVip"),
        disabled = full and not is, why = (full and not is) and ZeD.tr(max == 1 and "UI_ZeD_Sfm_VipFullOne" or "UI_ZeD_Sfm_VipFull", max) or nil,
        done = ZeD.tr(is and "UI_ZeD_Sfm_NoVip" or "UI_ZeD_Sfm_NowVip", who),
        run = function(answer)
            GeneralMod.setVip(who, not is)
            C.expect(function() return (vipsOf(h)[who] == true) == (not is) end, answer)
        end,
    }
end

function S.extras(kind, v)
    local sv = vars()
    if kind ~= "safe" or not sv or not GeneralMod then return nil end
    local out = { sig = "", marks = {}, acts = {} }
    local vips, n, word, max = vipsOf(v.obj), 0, vipWord(sv), mostVips(sv)
    for _, who in ipairs(v.names) do
        if vips[who] == true then
            n = n + 1
            out.marks[who] = word
            out.sig = out.sig .. who .. ","
        end
    end
    -- (a server that allows none, with none made: nothing to show)
    if max > 0 or n > 0 then
        out.right = word .. " " .. tostring(n) .. "/" .. tostring(max)
        -- (the mod's server takes it from the owner alone, for the safehouse they live in)
        if v.isOwner and not v.other and GeneralMod.setVip then
            for _, who in ipairs(v.names) do
                if who ~= v.owner then out.acts[who] = vipAct(v.obj, who, vips[who] == true, n >= max, max) end
            end
            -- (owner, remove: the words on the row's other two buttons)
            out.rowHelp = function(owner, remove) return ZeD.tr("UI_ZeD_Sfm_HelpRow", ZeD.tr("UI_ZeD_Sfm_MakeVip"), owner, remove) end
        end
    end
    local H = GeneralMod.Highlight
    if sv.HighlightEnabled and not v.other and H and H.toggle and H.isEnabled then
        local p = getPlayer()
        local on = H.isEnabled(p) and true or false
        out.foot = { id = "border", text = ZeD.tr("UI_ZeD_Sfm_Highlight"), on = on,
            help = ZeD.tr(on and "UI_ZeD_Sfm_HelpHighlightOn" or "UI_ZeD_Sfm_HelpHighlight"),
            run = function() H.toggle(getPlayer()) end }
        out.sig = out.sig .. (on and "on" or "off")
    end
    out.sig = out.sig .. tostring(out.right)
    return out
end

C.addGuard(MOD_ID, S.guard)
C.addExtras(MOD_ID, S.extras)
C.addWatch(MOD_ID, S.watch)

print("[ZeD] Safehouse & Faction Manager support loaded")
return S
