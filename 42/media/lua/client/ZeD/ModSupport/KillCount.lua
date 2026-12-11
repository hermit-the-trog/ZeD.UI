-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/KillCount.lua
-- ============================================================================
-- SUPPORT FOR KILLCOUNT (Workshop 2553809727, mod id KillCount). Client.
--
-- The mod keeps each character's kills by weapon group and by weapon (and its car kills by car model)
-- and shows them on a Kills tab it adds to the game's character info window. ZeD replaces that window,
-- so the tab never shows. Instead the Journal's Zombies Killed fold (JournalTab) reads the mod's tree:
--
--   a weapon group   folds open to its weapons, most kills first, by the game's item names
--                    (KillCountWeaponType.getWpnTypeDisplayName); the numbers are the mod's
--   Vehicle          folds open to the car models (the mod's "Vehicles" group)
--   Fire, Explosion  stay ZeD's own (KillTracker); the head's total stays KillTracker.total. A bomb's kills
--                    (an item that explodes) are left out of the mod's groups: the mod files them under Other,
--                    and they are the Explosion row's already
--   a group ZeD does not list (a modded weapon's own) gets a row of its own, by the mod's name
--   Not counted by KillCount   the difference when the mod's rows add up to less than the total
--                    (the mod added partway through a life), so the rows always add up
--
-- Multiplayer, with the mod's shareOnServer option on and other players' rows on the server: a
-- Player pop-up at the top of the fold (the character's own name first), "Include dead characters"
-- beside it with the mod's keepTrackOfDead option on (the mod's own words), and a Server line, the
-- mod's sum over everyone. Picking a player shows their rows. None of this shows alone (solo).
--
-- The mod's own file export is left as it is. Without the mod none of this file past the check runs
-- and the Journal is unchanged.
-- ============================================================================

local MOD_ID = "KillCount"

-- is the mod in the game's list of active mods? (a mod id may come with a leading backslash)
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end

if not modOn() then
    print("[ZeD] KillCount support: the mod is off, nothing changes")
    return
end

ZeD = ZeD or {}
ZeD.KillCount = {}
local K = ZeD.KillCount

local VEH = "Vehicles"   -- the mod's car group (KillCountWeaponType.VEHICLE_CATEGORY)

--- The mod's code is loaded (its shared and client files define these).
function K.on()
    return KCShared ~= nil and KCShared.getLocalKills ~= nil and KillCountWeaponType ~= nil
end

-- the mod's name for a weapon (or a car model), the type itself when it has none
local function wpnName(t, cat)
    local ok, s = pcall(KillCountWeaponType.getWpnTypeDisplayName, t, cat)
    if ok and s ~= nil and tostring(s) ~= "" then return tostring(s) end
    return tostring(t)
end

-- the mod's name for a group
local function catName(cat)
    local ok, s = pcall(KillCountWeaponType.getWpnCategoryDisplayName, cat)
    if ok and s ~= nil and tostring(s) ~= "" then return tostring(s) end
    return tostring(cat)
end

-- a row the mod can read (as its ISCharacterKills.isUsableRow)
local function usable(d)
    return type(d) == "table" and type(d.WeaponCategory) == "table"
end

local function countOf(struct)
    if type(struct) ~= "table" then return 0 end
    return tonumber(struct.count) or 0
end

local function byCount(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return a.label < b.label
end

-- A weapon type that explodes (a pipe bomb, an aerosol bomb): the mod files its kills under the bomb's group
-- (Other), and ZeD's Explosion row counts them too (QA's kcb check, Dec 2 2026: one bomb, three kills, shown
-- twice). The script item keeps its explosion numbers to itself (no getter), so one copy of the item is made
-- and asked, once per type, the test KillTracker's Explosion row uses (isRealExplosive): power or range above 0.
local _boom = {}
local function explodes(t, cat)
    if cat == VEH then return false end
    t = tostring(t)
    local v = _boom[t]
    if v ~= nil then return v end
    v = false
    pcall(function()
        local sm = ScriptManager and ScriptManager.instance
        local s = sm and sm:getItem(t)
        local it = s and instanceItem and instanceItem(s:getFullName())
        if it and it.getExplosionPower then
            v = ((it:getExplosionPower() or 0) > 0) or ((it.getExplosionRange and it:getExplosionRange() or 0) > 0)
        end
    end)
    _boom[t] = v
    return v
end
K._explodes = explodes

-- one group's weapons, most kills first, and its count; a bomb's kills left out of both (they are the
-- Explosion row's)
local function itemsOf(cat, struct)
    local out = {}
    local n0 = countOf(struct)
    if type(struct) ~= "table" or type(struct.WeaponType) ~= "table" then return out, n0 end
    local bombs = 0
    for t, n in pairs(struct.WeaponType) do
        n = tonumber(n)
        if n and n > 0 then
            if explodes(t, cat) then bombs = bombs + n
            else out[#out + 1] = { label = wpnName(t, cat), count = n } end
        end
    end
    table.sort(out, byCount)
    return out, math.max(0, n0 - bombs)
end

local function options()
    return SandboxVars and SandboxVars.KillCount or nil
end

-- the other players' rows the server shares (multiplayer, shareOnServer on), else nil
local function shared()
    local o = options()
    if not (isClient() and o and o.shareOnServer) then return nil end
    local ok, gmd = pcall(KCShared.getModData)
    if ok and type(gmd) == "table" then return gmd end
    return nil
end

-- the Server line: the character's own count plus every other row's groups (the mod's computeServerKills)
local function serverTotal(playerObj, me, gmd)
    local n = playerObj:getZombieKills() or 0
    for name, d in pairs(gmd) do
        if tostring(name) ~= me and usable(d) then
            for _, s in pairs(d.WeaponCategory) do
                if type(s) == "table" and type(s.count) == "number" then n = n + s.count end
            end
        end
    end
    return n
end

-- the Player pop-up's names (own first, the others by name; a dead character's name has a dot and
-- shows only with "Include dead characters" ticked), or nil when no one else is on the server
local function picker(playerObj, win, gmd)
    if not gmd then return nil end
    local me = tostring(playerObj:getUsername() or "")
    local keepDead = options().keepTrackOfDead and true or false
    local withDead = keepDead and win._kcDead and true or false
    local others, any = {}, false
    for name, d in pairs(gmd) do
        name = tostring(name)
        if name ~= me and usable(d) then
            any = true
            if withDead or not string.find(name, ".", 1, true) then others[#others + 1] = name end
        end
    end
    if not any then return nil end
    table.sort(others)
    local names = { me }
    for i = 1, #others do names[#names + 1] = others[i] end
    local sel = 1
    for i = 2, #names do
        if names[i] == win._kcPick then sel = i end
    end
    if sel == 1 then win._kcPick = nil end   -- (the one picked left the list: back to the character's own)
    return { names = names, sel = sel, keepDead = keepDead, dead = withDead,
             server = serverTotal(playerObj, me, gmd) }
end

--- The fold's rows from the mod's tree, for the Journal (gatherData, every 250 ms).
-- zk: KillTracker's rows; total: KillTracker.total; order: the Journal's weapon groups { key, tr }.
-- @return { total, rows = { {kind = "dot" | "group" | "line", ...} }, picker }
function K.view(playerObj, win, zk, total, order)
    if not (playerObj and win) then return nil end
    local T = ZeD.T
    local gmd = shared()
    local pk = picker(playerObj, win, gmd)
    win._kcPicker = pk
    local own = not (pk and pk.sel > 1)
    local tree
    if own then
        local ok, t = pcall(KCShared.getLocalKills, playerObj)
        tree = ok and t or nil
    else
        tree = gmd[pk.names[pk.sel]]
    end
    local cats = usable(tree) and tree.WeaponCategory or {}

    local rows, sum = {}, 0
    local function group(key, label, skipEmpty)
        local items, n = itemsOf(key, cats[key])
        if skipEmpty and n == 0 and #items == 0 then return end
        sum = sum + n
        rows[#rows + 1] = { kind = "group", key = key, label = label, count = n, items = items,
                            id = "journal:__kgrp:" .. tostring(key) }
    end
    if own then
        local f = zk and zk.fire or 0
        sum = sum + f
        rows[#rows + 1] = { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillFire"), count = f, color = T.warning }
    end
    group(VEH, ZeD.tr("UI_ZeD_Journal_KillVehicle"))
    if own then
        local e = zk and zk.explosion or 0
        sum = sum + e
        rows[#rows + 1] = { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillExplosion"), count = e, color = T.danger }
    end
    local listed = { [VEH] = true }
    for _, def in ipairs(order) do
        listed[def.key] = true
        group(def.key, ZeD.tr(def.tr))
    end
    -- a group ZeD does not list (a modded weapon's own), by the mod's name
    local extra = {}
    for key in pairs(cats) do
        if not listed[tostring(key)] then extra[#extra + 1] = { key = tostring(key), label = catName(key), count = 0 } end
    end
    table.sort(extra, function(a, b) return a.label < b.label end)
    -- (one only of bombs is left out whole: its kills are the Explosion row's)
    for _, e in ipairs(extra) do group(e.key, e.label, true) end

    local headTotal = sum
    if own then
        headTotal = total or sum
        if headTotal > sum then
            rows[#rows + 1] = { kind = "line", label = ZeD.tr("UI_ZeD_Journal_KillNotCounted"), count = headTotal - sum }
        end
    end
    return { total = headTotal, rows = rows, picker = pk }
end

-- the fold itself (its stops, its clicks, its drawing and the Player list) is the Journal's: KillFold.lua
-- (asked here, as before: ZeD.KillCount.onClick and the rest are KillFold's)
setmetatable(K, { __index = function(_, k) return ZeD.KillFold and ZeD.KillFold[k] end })
