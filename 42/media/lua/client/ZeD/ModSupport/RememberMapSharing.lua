-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/RememberMapSharing.lua
-- ============================================================================
-- SUPPORT FOR REMEMBER MAP SHARING (mod id RememberMapSharing, Workshop 3788701107). Client.
--
-- On a server the game makes each new map mark private, and the mod remembers
-- the last sharing a player chose (kept on the character: modData
-- "RememberMapSharing") and gives it to each new mark. It does that on the
-- game's own map (its mark and note tools, its Sharing panel); marks made on
-- ZeD's map stayed private.
--   * The choice made on ZeD's Sharing card (ZeD_MpLeftovers.lua) is kept as
--     the mod keeps it, in its own form, so the game's map and ZeD's share
--     one remembered choice.
--   * A mark or note put down on ZeD's map takes it, as the mod's tools do
--     (ZeD.MapNotes.addPlaced): nothing when the choice is private or the mark
--     can't be changed by this player.
-- Off a server there is no sharing, and nothing here does anything.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "RememberMapSharing"
local KEY = "RememberMapSharing"   -- the mod's own key on the character's modData

-- Is the mod switched on? getActivatedMods() is a Java list of mod ids; a
-- workshop id can carry a leading backslash, which is cut off before comparing.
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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.RememberMapSharing = S

-- the players named in a list, strings only, in order
local function names(list)
    local out = {}
    if type(list) == "table" then
        for _, u in ipairs(list) do
            if type(u) == "string" and u ~= "" then out[#out + 1] = u end
        end
    end
    return out
end

--- The remembered choice in the mod's form, from ZeD's Sharing card's state s (mode, faction, safehouse, players).
function S.fromCard(s)
    if type(s) ~= "table" or (s.mode ~= "private" and s.mode ~= "all" and s.mode ~= "other") then return nil end
    local players = {}
    if s.mode == "other" and type(s.players) == "table" then
        for u, on in pairs(s.players) do
            if on and type(u) == "string" and u ~= "" then players[#players + 1] = u end
        end
        table.sort(players)
    end
    return { mode = s.mode, faction = s.mode == "other" and s.faction == true, safehouse = s.mode == "other" and s.safehouse == true,
             players = players }
end

--- The remembered choice of playerObj, as the mod reads it; nil when none.
function S.read(playerObj)
    local p = playerObj and playerObj:getModData()[KEY]
    if type(p) ~= "table" or (p.mode ~= "private" and p.mode ~= "all" and p.mode ~= "other") then return nil end
    return { mode = p.mode, faction = p.faction == true, safehouse = p.safehouse == true, players = names(p.players) }
end

--- The game's sharing for a mark from a remembered choice (the mod's buildVanillaSharing), nil for private.
function S.sharing(p)
    if not p or p.mode == "private" then return nil end
    if p.mode == "all" then return { everyone = true } end
    return { everyone = false, faction = p.faction == true, safehouse = p.safehouse == true, players = names(p.players) }
end

-- a choice made on ZeD's card, kept for the next marks (and for the game's map)
local function remember(sym, s)
    if not (isClient and isClient()) then return end
    if not (sym and sym:canClientModify()) then return end
    local p = S.fromCard(s)
    local player = getPlayer and getPlayer()
    if not (p and player) then return end
    player:getModData()[KEY] = p
    player:transmitModData()
end

-- a new mark on ZeD's map takes the remembered choice
function S.onPlaced(sym, playerObj)
    if not (isClient and isClient()) then return end
    if not (sym and playerObj and sym:canClientModify()) then return end
    local share = S.sharing(S.read(playerObj))
    if share then sym:setSharing(share) end
end

-- wrapped once ZeD's files are in (ZeD_MpLeftovers.lua and MapNotes.lua run after ModSupport's files can)
function S.setup()
    local N = ZeD.MapNotes
    if N and N.addPlaced then N.addPlaced(MOD_ID, S.onPlaced) end
    local L = ZeD.MpLeftovers
    if L and type(L.shareApply) == "function" and not L._zedRememberWrapped then
        local orig = L.shareApply
        L.shareApply = function(sym, s)
            local r = orig(sym, s)
            local ok, err = pcall(remember, sym, s)
            if not ok then print("[ZeD] Remember Map Sharing: " .. tostring(err)) end
            return r
        end
        L._zedRememberWrapped = true
    end
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(S.setup) end
