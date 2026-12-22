-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ModKinds.lua
-- ============================================================================
-- THE MODS SCREEN'S SORTS (1.2, what Mod Load Order Sorter and Mod Manager add):
-- a data module the Mods screen reads, with no UI of its own. Client.
--
-- KIND, read from the mod itself, nothing guessed past its files:
--   framework   another installed mod needs it (mod.info require=), or its name says so (not a map's)
--   map         a map folder (getMapFoldersForMod) or category=map
--   vehicle     category=vehicle or vehicle models (media/models_X/vehicles)
--   clothing    clothing (media/clothing) with its own pictures or models, or with no code on the
--               player's side (a code mod's few wearables in the game's look, ZeD's watch, are not)
--   gameplay    code or scripts (media/lua, media/scripts) or category=features
--   textures    pictures or models and no code (media/textures, texture packs, models)
--   translation only translations (media/lua/shared/Translate)
--   other       none of these (sounds only, an empty mod)
-- Each mod is read once a session, a few file checks; a long list is read a few ms a frame
-- (K.classify) so the screen never stalls.
--
-- ADDED: the game does not say when a mod was installed, so the screen remembers when it
-- first listed each one (Zomboid/Lua/ZeD_modsadded.txt, "id=seconds"). Mods there before the
-- file was made have no date (0) and sort after the dated ones.
--
-- UPDATED: Steam's own date for the Workshop item (ZeD_ModScan's Workshop poll).
-- ============================================================================

ZeD = ZeD or {}
ZeD.ModKinds = ZeD.ModKinds or {}
local K = ZeD.ModKinds

K.ORDER = { "framework", "map", "vehicle", "clothing", "textures", "gameplay", "translation", "other" }
K.KEY = { framework = "UI_ZeD_Mods_KindFramework", map = "UI_ZeD_Mods_KindMap", vehicle = "UI_ZeD_Mods_KindVehicle",
          clothing = "UI_ZeD_Mods_KindClothing", textures = "UI_ZeD_Mods_KindTextures", gameplay = "UI_ZeD_Mods_KindGameplay",
          translation = "UI_ZeD_Mods_KindTranslation", other = "UI_ZeD_Mods_KindOther" }
local RANK = {}
for i, k in ipairs(K.ORDER) do RANK[k] = i end
K.MODES = { "name", "kind", "added", "updated" }

local ADDED_FILE = "ZeD_modsadded.txt"
local SLICE_MS = 2   -- (a slice every frame until all are known; it was 4 ms, twice a second: Dec 22 2026)
local NAME_WORDS = { framework = true, frameworks = true, library = true, libraries = true, lib = true, api = true, utils = true }

K.kinds = K.kinds or {}     -- modId -> kind
K.need = K.need or {}       -- modId -> how many installed mods need it
K.gen = K.gen or 0          -- up one for each mod read (the screen's sorted list keeps it)

local function nowMs() return getTimestampMs() end

local function jsize(l)
    local n = 0
    pcall(function() n = l and l:size() or 0 end)
    return n
end

-- the mod's folders: its version folder and common folder (an old-style mod: its folder)
local function dirsOf(info)
    local t = {}
    pcall(function()
        local v, c = info:getVersionDir(), info:getCommonDir()
        if v and v ~= "" then t[#t + 1] = tostring(v) end
        if c and c ~= "" then t[#t + 1] = tostring(c) end
        if #t == 0 then local d = info:getDir(); if d and d ~= "" then t[#t + 1] = tostring(d) end end
    end)
    return t
end

local function neededCount(m, id)
    local r = m and m.requirements and m.requirements[id]
    local n = 0
    if r and r.neededFor then for _ in pairs(r.neededFor) do n = n + 1 end end
    return n
end

local function nameSaysFramework(name)
    for w in string.gmatch(string.lower(tostring(name or "")), "%w+") do
        if NAME_WORDS[w] then return true end
    end
    return false
end

--- One mod's kind, worked out now (see the header), and how many installed mods need it.
function K.read(d, m)
    local id, info = d.modId, d.modInfo
    local need = neededCount(m, id)
    if need > 0 then return "framework", need end
    local cat = tostring(d.category or "")
    if cat == "map" then return "map", need end
    local maps = nil
    pcall(function() maps = getMapFoldersForMod(id) end)
    if jsize(maps) > 0 then return "map", need end
    if nameSaysFramework(d.name) then return "framework", need end   -- (after the maps: a town's Library is a place)
    local dirs = dirsOf(info)
    local function has(rel)
        for _, dir in ipairs(dirs) do
            local ok, yes = pcall(fileExists, dir .. "/" .. rel)
            if ok and yes then return true end
        end
        return false
    end
    if cat == "vehicle" or has("media/models_X/vehicles") then return "vehicle", need end
    if has("media/clothing") and (has("media/textures/Clothes") or has("media/models_X") or not has("media/lua/client")) then
        return "clothing", need
    end
    if cat == "features" or has("media/lua/client") or has("media/lua/server") or has("media/scripts") then return "gameplay", need end
    local packs = 0
    pcall(function() packs = jsize(info:getPacks()) end)
    if packs > 0 or has("media/textures") or has("media/texturepacks") or has("media/models_X") then return "textures", need end
    if has("media/lua/shared/Translate") then return "translation", need end
    if has("media/lua/shared") then return "gameplay", need end
    return "other", need
end

--- A mod's kind (nil until read); K.kindNow reads it at once.
function K.kindOf(id) return K.kinds[id] end
function K.kindNow(d, m)
    local k = K.kinds[d.modId]
    if k then return k end
    local ok, kind, need = pcall(K.read, d, m)
    if not ok then kind, need = "other", 0 end
    K.kinds[d.modId], K.need[d.modId] = kind, need or 0
    K.gen = K.gen + 1
    return kind
end

--- Read the kinds the list still lacks, a few ms at most; true when every one is known.
function K.classify(list, m)
    local t0 = nowMs()
    for _, d in ipairs(list) do
        if not K.kinds[d.modId] then
            K.kindNow(d, m)
            if nowMs() - t0 >= SLICE_MS then
                for _, e in ipairs(list) do if not K.kinds[e.modId] then return false end end
                return true
            end
        end
    end
    return true
end

--- A kind's name, for its heading and the info pane.
function K.name(kind) return ZeD.tr(K.KEY[kind] or K.KEY.other) end

--- Forget what was read (the Mods screen opens: a mod may have changed on disk).
function K.forget()
    K.kinds, K.need = {}, {}
    K.gen = K.gen + 1
end

-- ----------------------------------------------------------------------------
-- WHEN EACH MOD WAS FIRST LISTED
-- ----------------------------------------------------------------------------
--- Read the dates once a session; then any mod in list not there yet gets now (0 when the file
--- is new: those were there before it). Written only when one was added.
function K.noteAdded(list)
    if not K.added then
        K.added = {}
        local lines = ZeD.ModFolders and ZeD.ModFolders.readLines(ADDED_FILE)
        K.fresh = lines == nil
        for _, l in ipairs(lines or {}) do
            local id, s = l:match("^(.-)=(%d+)$")
            if id and id ~= "" then K.added[id] = tonumber(s) or 0 end
        end
    end
    local stamp = K.fresh and 0 or (getTimestamp() or 0)
    local changed = false
    for _, d in ipairs(list) do
        if K.added[d.modId] == nil then K.added[d.modId] = stamp; changed = true end
    end
    K.fresh = false
    if changed and ZeD.ModFolders then
        local out = {}
        for id, s in pairs(K.added) do out[#out + 1] = id .. "=" .. tostring(math.floor(s)) end
        ZeD.ModOrder.sort(out)
        ZeD.ModFolders.writeLines(out, ADDED_FILE)
    end
end

--- When the screen first listed the mod, in seconds (0: before ZeD kept count).
function K.addedAt(id) return (K.added and K.added[id]) or 0 end

-- ----------------------------------------------------------------------------
-- THE SORT
-- ----------------------------------------------------------------------------
--- The rows in a mode's order, newest first for the dates; a tie keeps the order they came in
--- (A to Z). updatedOf(d) gives Steam's date (0 when not from the Workshop or not known yet).
function K.sort(rows, mode, updatedOf)
    if mode ~= "kind" and mode ~= "added" and mode ~= "updated" then return rows end
    -- (Dec 22 2026, c32-B2: by the merge sort of ZeD_ModOrder, which keeps equal rows in their order. The game's
    -- table.sort is slowest on rows nearly in order, and these are in order whenever the list is built again)
    local key = {}
    for _, d in ipairs(rows) do
        local k
        if mode == "kind" then k = RANK[K.kinds[d.modId] or "other"] or #K.ORDER
        elseif mode == "added" then k = -K.addedAt(d.modId)
        else k = -(updatedOf(d) or 0) end
        key[d] = k
    end
    return ZeD.ModOrder.sort(rows, function(a, b) return key[a] < key[b] end)
end

return K
