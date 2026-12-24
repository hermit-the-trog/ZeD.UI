-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ModScan.lua
-- ============================================================================
-- WHAT THE MOD MANAGER KNOWS THAT VANILLA DOESN'T SAY. Client; a data module
-- the Mods screen reads, with no UI of its own: conflicts between the mods
-- running now, and each Workshop item's update state.
--
-- Two readers, both on the game's own data, nothing guessed:
--
-- CONFLICTS among the mods running now (the ones the game loaded):
--   * the same Lua file in two mods. The game runs only one copy: the mod
--     later in the load order wins and the other copy never loads (tested on
--     42.21.0). The loaded copies come from getLoadedLua; every other loaded
--     mod's matching folders are listed (listFilesInModDirectory, which reads a
--     mod's version folder and its common folder together) to find the losers.
--   * the same item, recipe, vehicle, building or model in two mods. Every
--     script object keeps one record per definition (getLoadedScriptBodies:
--     mod id, then the text, per definition), so a duplicate is any object with
--     more than one mod in its records. The last definition wins, and the game
--     reads script files in file-name order across all mods, NOT in load order
--     (tested on 42.21.0: renaming the file flips the winner; reordering does not).
--   A mod replacing one of the game's own scripts is counted (overrides), not
--   flagged: that is how mods change the game.
--   The scan is a coroutine that runs in slices, up to 3 ms of them a frame
--   while the Mods screen's list is up, so a long mod list never stalls the
--   menu. "Hide" is kept in Zomboid/Lua/ZeD_modconflicts_hidden.txt.
--
-- WORKSHOP state of every subscribed item (getSteamWorkshopItemIDs and
-- querySteamWorkshopItemDetails): installed, update waiting, downloading,
-- queued, subscribed but not installed; when it was updated and its size. Steam
-- does the downloading (the game's download and subscribe calls are closed to
-- Lua); this only reads it, every 10 s while the Mods screen is open (never from
-- the menu behind it: see below). An item that finishes an update while the game
-- runs is remembered: its new code needs a reload and its pictures a restart.
--
-- NEVER ASK STEAM OUTSIDE THE MODS SCREEN. Steam's reply comes on the main
-- thread and the game runs the Lua callback there whatever else is running; Lua
-- offers no way to cancel a query. This used to ask every 30 s at the main menu,
-- so a reply could land while a world loaded, with the loading thread in Lua:
-- two threads shared the game's pool of call records, one record was handed out
-- twice, and later calls failed in unrelated places, far from here ("Cannot
-- assign field callFrame because a is null", once from another mod's hair-trim
-- action). It only showed with a Workshop mod in the list (nothing to ask otherwise).
-- ============================================================================

ZeD = ZeD or {}
ZeD.ModScan = ZeD.ModScan or {}
local MS = ZeD.ModScan

local VANILLA = "pz-vanilla"
local PICKS = "ZeD_Picks"         -- ZeD's helper mod for file picks (ZeD_ModPicks)
local HIDE_FILE = "ZeD_modconflicts_hidden.txt"
local SLICE = 8                   -- folder listings per slice (the scan yields between slices; 60 of them, each a
                                  -- look at the disk, overran MS.step's share of a frame: Dec 22 2026)
local WS_POLL_MS, WS_POLL_OPEN_MS = 30000, 10000

-- the script kinds that are read, with the word the screen uses for each
-- ([2] and [3] are the ids the scan keys its counts by; one / many / thing / same are the translation
-- keys of "1 item", "3 items", an `item "Base.Axe"` line, and the "Same 3 items as ..." title)
local SCRIPT_KINDS = {
    { "getAllItems", "item", "items", one = "UI_ZeD_ModScan_CountItem", many = "UI_ZeD_ModScan_CountItems", thing = "UI_ZeD_ModScan_ThingItem", same = "UI_ZeD_ModScan_SameItems", sameOne = "UI_ZeD_ModScan_SameItem" },
    { "getAllCraftRecipes", "recipe", "recipes", one = "UI_ZeD_ModScan_CountRecipe", many = "UI_ZeD_ModScan_CountRecipes", thing = "UI_ZeD_ModScan_ThingRecipe", same = "UI_ZeD_ModScan_SameRecipes", sameOne = "UI_ZeD_ModScan_SameRecipe" },
    { "getAllVehicleScripts", "vehicle", "vehicles", one = "UI_ZeD_ModScan_CountVehicle", many = "UI_ZeD_ModScan_CountVehicles", thing = "UI_ZeD_ModScan_ThingVehicle", same = "UI_ZeD_ModScan_SameVehicles", sameOne = "UI_ZeD_ModScan_SameVehicle" },
    { "getAllGameEntities", "building", "buildings", one = "UI_ZeD_ModScan_CountBuilding", many = "UI_ZeD_ModScan_CountBuildings", thing = "UI_ZeD_ModScan_ThingBuilding", same = "UI_ZeD_ModScan_SameBuildings", sameOne = "UI_ZeD_ModScan_SameBuilding" },
    { "getAllModelScripts", "model", "models", one = "UI_ZeD_ModScan_CountModel", many = "UI_ZeD_ModScan_CountModels", thing = "UI_ZeD_ModScan_ThingModel", same = "UI_ZeD_ModScan_SameModels", sameOne = "UI_ZeD_ModScan_SameModel" },
}

--- The SCRIPT_KINDS row of a noun id such as "item" (nil for any other word).
function MS.kindOf(noun)
    for _, k in ipairs(SCRIPT_KINDS) do if k[2] == noun then return k end end
    return nil
end
--- A conflict's thing as words: a Lua file's path as it is, a script object
--- as `item "Base.Axe"`.
function MS.thingText(t)
    if type(t) ~= "table" then return tostring(t or "") end
    local k = MS.kindOf(t.kind)
    return k and ZeD.tr(k.thing, t.name) or tostring(t.name)
end

local function nowMs() return getTimestampMs() end
local function norm(p) return string.lower((tostring(p or ""):gsub("\\", "/"))) end

-- a Java list (or nil) as a Lua array
local function jlist(l)
    local t = {}
    if l then for i = 0, l:size() - 1 do t[#t + 1] = l:get(i) end end
    return t
end

--- A mod's display name, or its id when it has none.
local function modName(id)
    local m = getModInfoByID(id)
    local n = m and m:getName()
    return (n and n ~= "") and tostring(n) or tostring(id)
end
MS.modName = modName

-- ----------------------------------------------------------------------------
-- HIDDEN CONFLICTS ("Hide")
-- ----------------------------------------------------------------------------
local hidden = nil
local function hiddenLoad()
    hidden = {}
    local r = ZeD.Compat.fileReader(HIDE_FILE)
    if not r then return end
    local line = r:readLine()
    while line do
        if line ~= "" then hidden[line] = true end
        line = r:readLine()
    end
    r:close()
end
local function hiddenSave()
    local wr = ZeD.Compat.fileWriter(HIDE_FILE)
    if not wr then return end
    for k in pairs(hidden) do wr:write(k .. "\n") end
    wr:close()
end

--- Has "Hide" been pressed on this conflict?
function MS.isHidden(e)
    if not hidden then hiddenLoad() end
    return hidden[e.key] == true
end
--- Hide a conflict (written to the file at once) and forget the per-mod counts.
function MS.hide(e)
    if not hidden then hiddenLoad() end
    hidden[e.key] = true
    hiddenSave()
    MS.res.counts = nil
end

-- ----------------------------------------------------------------------------
-- THE SCAN
-- ----------------------------------------------------------------------------
-- MS.res.byMod[id] = { entry, ... }; an entry is shared by the two mods it names:
--   { kind = "file" | "script", loser = id, winner = id, things = { path or { kind, name }, ... }, nouns = { word = n }, key }
-- MS.res.overrides[id] = { total, kinds = { items = n, ... } }: the game's own scripts the mod replaces
-- MS.res.adds[id] = { item = n, recipe = n, vehicle = n, building = n, model = n }: what it adds of its own
MS.res = MS.res or { byMod = {}, overrides = {}, adds = {}, done = false }
local job = nil

local function addConflict(res, kind, loser, winner, thing, noun)
    local key = kind .. ":" .. loser .. ">" .. winner
    local e = res.index[key]
    if not e then
        e = { kind = kind, loser = loser, winner = winner, things = {}, nouns = {}, key = key }
        res.index[key] = e
        res.byMod[loser] = res.byMod[loser] or {}
        res.byMod[winner] = res.byMod[winner] or {}
        table.insert(res.byMod[loser], e)
        table.insert(res.byMod[winner], e)
    end
    e.things[#e.things + 1] = thing
    if noun then e.nouns[noun] = (e.nouns[noun] or 0) + 1 end
end

local function scanBody(res)
    local loaded = jlist(getActivatedMods())
    local roots, isLoaded = {}, {}
    for k, id in ipairs(loaded) do
        isLoaded[id] = true
        local m = getModInfoByID(id)
        if m then
            roots[norm(m:getVersionDir())] = id
            roots[norm(m:getCommonDir())] = id
        end
        if k % 50 == 0 then coroutine.yield() end
    end
    -- 1. the Lua files: which mod's copy loaded, by relative path
    local winner, shown, dirs, dirList = {}, {}, {}, {}
    local n = getLoadedLuaCount()
    local work = 0
    for i = 0, n - 1 do
        local raw = tostring(getLoadedLua(i)):gsub("\\", "/")
        local p = string.lower(raw)
        -- (the mod's folder ends before a "/media/": the first one that is a mod's folder, since a Steam
        -- library can sit in a folder called Media, "D:/Media/SteamLibrary/...", or under /run/media/)
        local at = p:find("/media/", 1, true)
        while at and not roots[p:sub(1, at - 1)] do at = p:find("/media/", at + 1, true) end
        local id = at and roots[p:sub(1, at - 1)]
        -- (only media/lua/: the game's code runs every mod's media/registries.lua, not one
        -- winner, so the same registries file in two mods is no conflict)
        if id and p:sub(at + 1, at + 10) == "media/lua/" then
            local rel = p:sub(at + 1)
            winner[rel] = id
            shown[rel] = raw:sub(at + 1)
            local dir = rel:match("^(.*)/[^/]+$")
            -- (listed by its true name: on Linux and the Steam Deck "isui" is not "ISUI"; c36-B8, Dec 22 2026)
            if dir and not dirs[dir] then dirs[dir] = true; dirList[#dirList + 1] = { shown[rel]:sub(1, #dir), dir } end
        end
        work = work + 1
        if work % 100 == 0 then coroutine.yield() end
    end
    -- every loaded mod's copy of those folders: a .lua there that another mod's copy beat.
    -- ZeD picks (ZeD_ModPicks) is not a side: a file it holds is still the two mods'
    -- conflict, with the winner load order would choose (the last one that ships it)
    work = 0
    local holders = {}
    for _, id in ipairs(loaded) do
        if id ~= PICKS then
            for _, pair in ipairs(dirList) do
                local dir = pair[2]
                local files = listFilesInModDirectory(id, pair[1])
                if files then
                    for k = 0, files:size() - 1 do
                        local f = string.lower(tostring(files:get(k)))
                        if f:sub(-4) == ".lua" then
                            local rel = dir .. "/" .. f
                            if winner[rel] then
                                local h = holders[rel]
                                if not h then h = {}; holders[rel] = h end
                                h[#h + 1] = id
                            end
                        end
                    end
                end
                work = work + 1
                if work % SLICE == 0 then coroutine.yield() end
            end
        end
    end
    -- (only the paths two mods or more hold are put in order: all the loaded files' paths, thousands, were
    -- sorted in one frame for the few that matter, Dec 22 2026)
    local rels = {}
    for rel, h in pairs(holders) do if #h >= 2 then rels[#rels + 1] = rel end end
    coroutine.yield()
    ZeD.ModOrder.sort(rels)
    for _, rel in ipairs(rels) do
        local h = holders[rel]
        local w = winner[rel]
        if w == PICKS then w = h[#h] end
        for _, id in ipairs(h) do
            if id ~= w then addConflict(res, "file", id, w, shown[rel] or rel) end
        end
    end
    -- copies that are the same, word for word, are no conflict (a grey note)
    work = 0
    for _, list in pairs(res.byMod) do
        for _, e in ipairs(list) do
            if e.kind == "file" and e.same == nil then
                e.same = 0
                for _, path in ipairs(e.things) do
                    if ZeD.ModPicks and ZeD.ModPicks.same(e.loser, e.winner, path) then e.same = e.same + 1 end
                    work = work + 1
                    coroutine.yield()   -- (after each: two whole files read)
                end
                e.sameAll = e.same == #e.things
            end
        end
    end
    -- 2. the scripts: an object defined by more than one mod
    local sm = getScriptManager()
    for _, k in ipairs(SCRIPT_KINDS) do
        local ok, list = pcall(function() return sm[k[1]](sm) end)
        if ok and list then
            for i = 0, list:size() - 1 do
                local o = list:get(i)
                -- the count holds two entries per definition (mod id, then text): 2 is one
                -- definition, more than 2 is several.
                -- What each mod adds of its own (the first definition is a mod's, not the
                -- game's) feeds the Mods screen's "if you turn it off" (ZeD_ModSafety).
                local n = o:getLoadedScriptBodyCount()
                if n >= 2 then
                    local first = tostring(o:getLoadedScriptBodies():get(0))
                    if first ~= VANILLA then
                        local a = res.adds[first] or {}
                        a[k[2]] = (a[k[2]] or 0) + 1
                        res.adds[first] = a
                    end
                end
                if n > 2 then
                    local bodies = o:getLoadedScriptBodies()
                    local mods, seen, vanilla = {}, {}, false
                    for b = 0, bodies:size() - 1, 2 do
                        local mid = tostring(bodies:get(b))
                        if mid == VANILLA then vanilla = true
                        elseif not seen[mid] then seen[mid] = true; mods[#mods + 1] = mid end
                    end
                    if #mods >= 2 then
                        local name = tostring(o:getScriptObjectFullType())
                        local w = mods[#mods]
                        for j = 1, #mods - 1 do addConflict(res, "script", mods[j], w, { kind = k[2], name = name }, k[2]) end
                    end
                    if vanilla then
                        for _, mid in ipairs(mods) do
                            local o2 = res.overrides[mid] or { total = 0, kinds = {} }
                            o2.total = o2.total + 1
                            o2.kinds[k[3]] = (o2.kinds[k[3]] or 0) + 1
                            res.overrides[mid] = o2
                        end
                    end
                end
                if i % 40 == 39 then coroutine.yield() end
            end
        end
    end
    -- mods no longer loaded are not reported (their entries name only loaded mods)
    res.done = true
end

-- start (or restart) the scan of the mods loaded now
function MS.start()
    local res = { byMod = {}, overrides = {}, adds = {}, index = {}, done = false, startedAt = nowMs() }
    MS.res = res
    job = coroutine.create(function() scanBody(res) end)
end

-- how much of a frame one MS.step call may take
local STEP_MS = 3   -- (6 ms was most of a 120 fps frame, every frame of the scan)
local errLogged = false
--- Run slices of the scan for up to STEP_MS; the Mods screen calls this every
--- frame its list page is up. The first call starts the scan itself.
function MS.step()
    if not job then
        if not MS.res.startedAt then MS.start() else return end
    end
    local t0 = nowMs()
    repeat
        if coroutine.status(job) == "dead" then job = nil; return end
        local ok, err = coroutine.resume(job)
        if not ok then
            if not errLogged then print("ZeD ModScan: " .. tostring(err)); errLogged = true end
            MS.res.done = true
            job = nil
            return
        end
    until nowMs() - t0 >= STEP_MS
end

function MS.scanning() return job ~= nil and not MS.res.done end

--- The conflicts that name a mod, without the hidden ones.
function MS.forMod(id)
    local out = {}
    for _, e in ipairs(MS.res.byMod[id] or {}) do
        if not MS.isHidden(e) then out[#out + 1] = e end
    end
    return out
end

-- a file conflict settled by file picks (ZeD_ModPicks): some of its files picked
function MS.isPicked(e)
    if e.kind ~= "file" or not ZeD.ModPicks then return false end
    return (ZeD.ModPicks.countIn(e.things)) > 0
end

--- Per mod, how many shown conflicts (kept until the scan, a hide or a pick
--- changes it): copies that are the same word for word, and conflicts settled
--- by picks, are not counted (c.same / c.picked hold how many of each, for the
--- row's grey and green tags). count / sameFor / pickedFor read one mod's
--- numbers; dirtyCounts forgets them all after a hide or a pick.
function MS.counts()
    local c, on = MS.res.counts, not (ZeD.ModPicks and ZeD.ModPicks.inForce) or ZeD.ModPicks.inForce()
    if not c or c.done ~= MS.res.done or c.on ~= on then
        c = { done = MS.res.done, on = on, n = {}, same = {}, picked = {} }
        for mid in pairs(MS.res.byMod) do
            for _, e in ipairs(MS.forMod(mid)) do
                local t = (e.sameAll and c.same) or (MS.isPicked(e) and c.picked) or c.n
                t[mid] = (t[mid] or 0) + 1
            end
        end
        MS.res.counts = c
    end
    return c
end
function MS.count(id) return MS.counts().n[id] or 0 end
function MS.sameFor(id) return MS.counts().same[id] or 0 end
function MS.pickedFor(id) return MS.counts().picked[id] or 0 end
function MS.dirtyCounts() MS.res.counts = nil end

-- ----------------------------------------------------------------------------
-- THE WORKSHOP
-- ----------------------------------------------------------------------------
-- MS.ws.items[idString] = { id, title, state, updated, size, children }; MS.ws.order holds
-- the same items sorted by title. updatedNow[id] marks an item that updated while the game
-- ran; steamOff, pending and asked tell the screen why the list may still be empty.
MS.ws = MS.ws or { items = {}, order = {}, at = 0, pending = false, first = {}, updatedNow = {}, asked = false }

-- Steam's state flags (a text like "Subscribed|Installed") as one word for the screen
function MS.wsState(st)
    st = tostring(st or "")
    if st:find("Downloading", 1, true) then return "downloading" end
    if st:find("DownloadPending", 1, true) then return "queued" end
    if st:find("NeedsUpdate", 1, true) then return "update" end
    if st:find("Installed", 1, true) then return "ok" end
    if st:find("Subscribed", 1, true) then return "missing" end
    return "none"
end

-- translation keys by state
MS.WS_TEXT = { downloading = "UI_WorkshopServerItemState_Downloading", queued = "UI_ZeD_ModScan_WsQueued", update = "UI_ZeD_ModScan_WsUpdate",
               ok = "UI_ZeD_ModScan_WsOk", missing = "UI_ZeD_ModScan_WsMissing", none = "UI_WorkshopServerItemState_NotSubscribed" }
--- A Workshop state as the player's words (nil for a state with no line).
function MS.wsText(state)
    local k = MS.WS_TEXT[state]
    return k and ZeD.tr(k) or nil
end

-- STEAM'S ANSWER, READ A LITTLE EACH FRAME (Dec 22 2026): every subscribed item, eight questions each and
-- then a sort, came in one frame each ten seconds the screen was up: 1,500 items is 12,000 calls. The items the
-- screen shows stay until the whole answer is read, and stay the same tables when Steam says nothing new.
local answer = nil   -- { info, i (the next), n, items, order, same (nothing new so far) }
local ANSWER_MS = 2
local function readAnswer()
    local a, ws = answer, MS.ws
    if not a then return end
    local info, items, order = a.info, a.items, a.order
    local t0 = nowMs()
    while a.i < a.n do
        local d = info:get(a.i)
        a.i = a.i + 1
        local id = tostring(d:getIDString())
        local it = { id = id, title = tostring(d:getTitle() or id), state = MS.wsState(d:getState()),
                     updated = tonumber(tostring(d:getTimeUpdated())) or 0, size = tonumber(tostring(d:getFileSize())) or 0,
                     children = d:getNumChildren() or 0 }
        -- an update that lands while the game runs: Steam was fetching it (or its time moved on)
        local f = ws.first[id]
        if not f then ws.first[id] = { state = it.state, updated = it.updated }
        elseif it.state == "ok" and (f.state ~= "ok" or it.updated > f.updated) then ws.updatedNow[id] = true end
        items[id] = it
        order[#order + 1] = it
        local old = ws.items[id]
        if not (old and old.title == it.title and old.state == it.state and old.updated == it.updated
                and old.size == it.size and old.children == it.children) then a.same = false end
        if a.i < a.n and nowMs() - t0 >= ANSWER_MS then return end
    end
    answer = nil
    ws.pending = false
    if a.same and #ws.order == #order then return end
    local low = {}
    for _, it in ipairs(order) do low[it] = string.lower(it.title) end
    ZeD.ModOrder.sort(order, function(x, y) return low[x] < low[y] end)
    ws.items, ws.order = items, order
end

-- (an answer that cannot be read is let go: asked again at the next poll)
local function stepAnswer()
    if answer and not pcall(readAnswer) then answer = nil; if MS.ws then MS.ws.pending = false end end
end

local function onDetails(target, status, info)
    local ws = MS.ws
    if not ws then return end   -- (a reply that outlived a Lua reload: nothing here to fill)
    if tostring(status) ~= "Completed" or not info then ws.pending = false; return end
    answer = { info = info, i = 0, n = info:size(), items = {}, order = {}, same = true }
    stepAnswer()   -- (a short answer is whole at once; MS.wsPoll reads the rest)
end

--- Ask Steam for every subscribed item's state: at most every 10 s with `open`
--- (the Mods screen is up), every 30 s otherwise. Steam answers later on the
--- main thread (onDetails). Only the Mods screen may call this (the header says why).
function MS.wsPoll(open)
    local ws = MS.ws
    if ws.fake then return end
    stepAnswer()
    local t = nowMs()
    -- a question still out: Steam gets 20 s to answer before it is asked again
    if ws.pending and t - ws.at < 20000 then return end
    if t - ws.at < (open and WS_POLL_OPEN_MS or WS_POLL_MS) then return end
    ws.at = t
    local ok = pcall(function()
        if not getSteamModeActive() then ws.steamOff = true; return end
        ws.steamOff = false
        local ids = getSteamWorkshopItemIDs()
        ws.subscribed = ids and ids:size() or 0
        if ids and ids:size() > 0 then
            ws.pending = true
            querySteamWorkshopItemDetails(ids, onDetails, MS)
        else
            ws.items, ws.order = {}, {}
        end
    end)
    if not ok then ws.pending = false end
    ws.asked = true
end

--- A mod's Workshop item (nil when it is not from the Workshop or Steam has not answered).
function MS.wsFor(modInfo)
    local wid = nil
    pcall(function() wid = modInfo:getWorkshopID() end)
    if not wid or wid == "" then return nil end
    return MS.ws.items[tostring(wid)]
end

--- The loaded mods whose Workshop item updated while the game ran.
local loadedWids = nil   -- { id, its item's number (false: none) } of each loaded mod, asked once (fixed until the next reload)
function MS.updatedLoaded()
    local out = {}
    -- (nothing updated, as nearly always: no mod is asked. The band asks once a second)
    local any = false
    for _ in pairs(MS.ws.updatedNow) do any = true; break end
    if not any then return out end
    if not loadedWids then
        loadedWids = {}
        for _, id in ipairs(jlist(getActivatedMods())) do
            local m = getModInfoByID(id)
            local wid = nil
            pcall(function() wid = m and m:getWorkshopID() end)
            loadedWids[#loadedWids + 1] = { id, wid and tostring(wid) or false }
        end
    end
    for _, e in ipairs(loadedWids) do
        if e[2] and MS.ws.updatedNow[e[2]] then out[#out + 1] = e[1] end
    end
    return out
end

-- the month names are the main menu's keys, translated where they show
local MONTHS = { "UI_ZeD_MainMenu_MonthJan", "UI_ZeD_MainMenu_MonthFeb", "UI_ZeD_MainMenu_MonthMar",
    "UI_ZeD_MainMenu_MonthApr", "UI_ZeD_MainMenu_MonthMay", "UI_ZeD_MainMenu_MonthJun",
    "UI_ZeD_MainMenu_MonthJul", "UI_ZeD_MainMenu_MonthAug", "UI_ZeD_MainMenu_MonthSep",
    "UI_ZeD_MainMenu_MonthOct", "UI_ZeD_MainMenu_MonthNov", "UI_ZeD_MainMenu_MonthDec" }
--- A unix time as "within the hour", "2 hours ago", "yesterday" or "3 days ago",
--- and past two weeks as a date, "Sep 30, 2026" ("" for none).
function MS.ago(secs)
    if not secs or secs <= 0 then return "" end
    local d = getTimestamp() - secs
    if d < 3600 then return ZeD.tr("UI_ZeD_ModScan_AgoHour") end
    if d < 7200 then return ZeD.tr("UI_ZeD_ModScan_AgoHourOne") end
    if d < 86400 then return ZeD.tr("UI_ZeD_ModScan_AgoHours", math.floor(d / 3600)) end
    if d < 86400 * 2 then return ZeD.tr("UI_ZeD_ModScan_AgoYesterday") end
    if d < 86400 * 14 then return ZeD.tr("UI_ZeD_ModScan_AgoDays", math.floor(d / 86400)) end
    local ok, s = pcall(function() local t = os.date("*t", secs); return ZeD.tr("UI_ZeD_ModScan_AgoDate", ZeD.tr(MONTHS[t.month]), t.day, t.year) end)
    return ok and s or ZeD.tr("UI_ZeD_ModScan_AgoDays", math.floor(d / 86400))
end

--- Bytes as "812 KB", "24 MB" or "1.2 GB" ("" for none).
function MS.size(bytes)
    if not bytes or bytes <= 0 then return "" end
    if bytes < 1048576 then return string.format("%.0f KB", bytes / 1024) end
    if bytes < 1073741824 then
        local mb = bytes / 1048576
        return (mb < 10 and string.format("%.1f MB", mb) or string.format("%.0f MB", mb))
    end
    return string.format("%.1f GB", bytes / 1073741824)
end

--- Steam's page for an item: the overlay when it is on, the browser otherwise.
function MS.openInSteam(wid)
    if not wid or wid == "" then return end
    local overlay = false
    pcall(function() overlay = isSteamOverlayEnabled() end)
    if overlay then activateSteamOverlayToWorkshopItem(tostring(wid))
    else openUrl("https://steamcommunity.com/sharedfiles/filedetails/?id=" .. tostring(wid)) end
end

--- A Workshop mod's change notes, on Steam's own page: the game's Steam link gives a mod's dates and size, never its
--- notes, so the button opens the page (the overlay when it is on, else the browser, as Open in Steam).
--- (Hermit, Dec 11 2026: "a direct link to the change note on Steam would be nice if we can't hook the text ourselves.")
function MS.changeNotesUrl(wid)
    return "https://steamcommunity.com/sharedfiles/filedetails/changelog/" .. tostring(wid)
end
function MS.openChangeNotes(wid)
    if not wid or wid == "" then return end
    local overlay = false
    pcall(function() overlay = isSteamOverlayEnabled() end)
    if overlay then activateSteamOverlayToWebPage(MS.changeNotesUrl(wid))
    else openUrl(MS.changeNotesUrl(wid)) end
end

local loadedSet = nil
--- Did the game load this mod? (Fixed until the next reload, which reloads this file too.)
function MS.isLoaded(id)
    if not loadedSet then
        loadedSet = {}
        for _, x in ipairs(jlist(getActivatedMods())) do loadedSet[x] = true end
    end
    return loadedSet[id] == true
end

--- The game's Workshop front page, the same way as openInSteam.
function MS.openWorkshop()
    local overlay = false
    pcall(function() overlay = isSteamOverlayEnabled() end)
    local url = "https://steamcommunity.com/app/108600/workshop/"
    if overlay then activateSteamOverlayToWebPage(url) else openUrl(url) end
end

--- What a mod replaces, as "the game's 3 items and 2 recipes" (nil: it replaces none).
function MS.overrideText(id)
    local o = MS.res.overrides[id]
    if not o or o.total == 0 then return nil end
    local parts = {}
    for _, k in ipairs(SCRIPT_KINDS) do
        local n = o.kinds[k[3]]
        if n then parts[#parts + 1] = ZeD.tr(n == 1 and k.one or k.many, n) end
    end
    local list = parts[1]
    if #parts == 2 then list = ZeD.tr("UI_ZeD_ModScan_ListAnd", parts[1], parts[2])
    elseif #parts > 2 then list = ZeD.tr("UI_ZeD_ModScan_ListAnd", table.concat(parts, ", ", 1, #parts - 1), parts[#parts]) end
    return ZeD.tr("UI_ZeD_ModScan_TheGames", list)
end

--- How many hidden conflicts name a mod.
function MS.hiddenFor(id)
    local n = 0
    for _, e in ipairs(MS.res.byMod[id] or {}) do if MS.isHidden(e) then n = n + 1 end end
    return n
end
--- Show a mod's hidden conflicts again.
function MS.unhideFor(id)
    if not hidden then hiddenLoad() end
    for _, e in ipairs(MS.res.byMod[id] or {}) do hidden[e.key] = nil end
    hiddenSave()
    MS.res.counts = nil
end
