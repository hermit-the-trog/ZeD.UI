-- ZeD-UI/42/media/lua/client/ZeD/Stations.lua
-- ============================================================================
-- CRAFTING STATIONS (client) — discovery, binding and shared station chrome.
-- The World window's Craft tab works at a station as well as by hand. This
-- module owns the station side of that:
--   * discovery  — every usable station within reach of the player: craft
--                  benches (kilns, forges, pottery wheels...), drying racks
--                  and other craft machines (slots and a start / stop cycle),
--                  ovens and microwaves (appliances with knobs);
--   * binding    — which station the Craft tab is working at. All but ovens
--                  and microwaves take vanilla's one-player lock
--                  (setUsingPlayer), the same lock vanilla's station window
--                  takes, and release it when the tab goes back to Hand, the
--                  player walks away, gets in a vehicle, or the World window
--                  closes;
--   * drawing    — the STATION selector, its dropdown and the station band.
-- The bound views live in CraftingTab (benches), StationMachine (racks and
-- other machines), StationAppliance (oven, microwave) and StationGeneral (a
-- mod's other stations). Vanilla entry points are routed here by
-- Overrides/Stations.lua.
-- To end a binding, call ST.unbind: it lets go of the lock and bumps ST.gen,
-- which the Craft tab watches to reset itself.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/CraftingCore"
require "ZeD/ZeD_Popups"

ZeD = ZeD or {}
ZeD.Stations = ZeD.Stations or {}
local ST = ZeD.Stations

ST.REACH      = 4     -- tiles: vanilla's station windows close past 4
ST.OVEN_REACH = 3     -- tiles: vanilla's oven / microwave panel closes past 3
ST.SCAN_MS    = 1000  -- ms between nearby scans while a station view draws, and on a square change
ST.SCAN_GAP_MS = 250  -- the least ms between scans on square changes
ST.gen        = ST.gen or 0   -- bumped on every bind / unbind; views reset on change

local _bind = {}      -- [playerNum] = bound station (nil = Hand)
local _scan = {}      -- [playerNum] = { at = ms of the scan, sq = the player's square then, list = stations }

-- ----------------------------------------------------------------------------
-- Safe Java calls. Indexing a Java object by method name yields the method (or
-- nil); pcall keeps a missing or throwing method from breaking the frame.
-- ----------------------------------------------------------------------------
local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end
ST.call = call

--- The kinds backed by a game entity (they take vanilla's one-player lock);
--- ovens and microwaves are plain IsoStove objects.
local function isEntityKind(kind) return kind == "bench" or kind == "machine" or kind == "general" end
ST.isEntityKind = isEntityKind

-- ----------------------------------------------------------------------------
-- CLASSIFY — what kind of station an object is, and its working component.
-- ----------------------------------------------------------------------------
-- "general": a mod's entity the game would open its station window for
-- (ISEntityUI.OpenWindow) that is no bench, machine or appliance. Its working
-- part is the first cycle logic it has (FurnaceLogic, MashingLogic), or none
-- (a tank, a store). Only the open route asks for it (classify's general
-- flag): the nearby scan and the STATION list keep to benches, machines and
-- appliances, so every barrel in reach does not join the list. The game's own
-- few entities that open its station window (listed here) never count as
-- general, so they open as they always did.
local VANILLA_ENTITY = { butcherhook = true, logbench = true, logstool = true, logtable = true, otherlogstool = true }
local function squash(s) return string.lower((tostring(s or "")):gsub("[%s_%-]", "")) end
-- a mod's entity: its script names a mod that is not the game's, and it is none of the game's own above. Anything
-- unsure (no script, no mod named) stays the game's.
function ST.isModEntity(obj)
    local sc = call(obj, "getEntityScript")
    local name = sc and (call(sc, "getName") or call(sc, "getScriptObjectName"))
    if name and VANILLA_ENTITY[squash(name)] then return false end
    if VANILLA_ENTITY[squash(call(obj, "getEntityFullTypeDebug"))] then return false end
    local mod = sc and call(sc, "getModID")
    if not mod or mod == "" then return false end
    local m = string.lower(tostring(mod))
    return m ~= "pz-vanilla" and m ~= "base" and m ~= "vanilla"
end

--- What kind of station obj is: "oven", "micro", "bench", "machine" or
--- "general", and its working component second (none for the appliances);
--- nil for anything else. general = true lets a mod's other entities in.
function ST.classify(obj, general)
    if not obj then return nil end
    if instanceof(obj, "IsoStove") then
        if call(obj, "isMicrowave") then return "micro" end
        return "oven"
    end
    if not ComponentType then return nil end
    -- (a wall, a floor, a tree: no part of it to ask three times for. One question for most of what a scan meets. Dec 22 2026)
    if obj.hasComponents and not call(obj, "hasComponents") then return nil end
    local bench = call(obj, "getComponent", ComponentType.CraftBench)
    if bench then return "bench", bench end
    local dry = call(obj, "getComponent", ComponentType.DryingCraftLogic)
    if dry then
        -- (a mod that brings its own rack window takes the rack: ZeD neither lists it nor opens it, and the game's
        -- open goes on to that mod (ModSupport/ComfortableDryingRack.lua))
        if ST.handsOff and ST.handsOff(obj) then return nil end
        return "machine", dry
    end
    -- any other craft machine on the same contract (DryingCraftLogic is one): StationMachine's view
    local logic = ComponentType.CraftLogic and call(obj, "getComponent", ComponentType.CraftLogic)
    if logic then return "machine", logic end
    if general and call(obj, "hasComponents") and ST.isModEntity(obj) then
        local comp = nil
        for _, name in ipairs({ "FurnaceLogic", "MashingLogic" }) do
            local ct = ComponentType[name]
            comp = comp or (ct and call(obj, "getComponent", ct)) or nil
        end
        return "general", comp
    end
    return nil
end

-- Display name: the entity style's name (what vanilla's window title shows),
-- or the container title for ovens and microwaves.
function ST.nameOf(obj, kind)
    if kind == "oven" or kind == "micro" then
        local c = call(obj, "getContainer")
        local t = c and call(c, "getType")
        if t and getTextOrNull then
            local s = getTextOrNull("IGUI_ContainerTitle_" .. tostring(t))
            if s and s ~= "" then return s end
        end
        return getText(kind == "micro" and "IGUI_ContainerTitle_microwave" or "IGUI_ContainerTitle_stove")
    end
    local style = nil
    if ISEntityUI and ISEntityUI.GetEntityUiStyle then
        local ok, s = pcall(ISEntityUI.GetEntityUiStyle, obj)
        if ok then style = s end
    end
    local n = style and call(style, "getDisplayName")
    if not n or n == "" then n = call(obj, "getEntityDisplayName") end
    if not n or n == "" then n = ZeD.tr("UI_ZeD_Station_Fallback") end
    return tostring(n)
end

-- Icon: the entity style's icon (what vanilla's window header shows). World
-- tile sprites read as a speck at icon size, so appliances go without.
function ST.iconOf(obj, kind)
    if isEntityKind(kind) and ISEntityUI and ISEntityUI.GetEntityUiStyle then
        local ok, style = pcall(ISEntityUI.GetEntityUiStyle, obj)
        local tex = ok and style and call(style, "getIcon")
        if tex then return tex end
    end
    return nil
end

ST.DOT = "|"   -- the separator between facts on one line: ZeD's pipe, never a middle dot

-- the keys of the kind words on the station band (translated where they are drawn)
local KIND_LABEL = { bench = "UI_ZeD_Station_KindBench", machine = "UI_ZeD_Station_KindMachine",
    oven = "UI_ZeD_Station_KindAppliance", micro = "UI_ZeD_Station_KindAppliance", general = "UI_ZeD_Station_Fallback" }
ST.KIND_LABEL = KIND_LABEL

function ST.reachFor(kind)
    if kind == "oven" or kind == "micro" then return ST.OVEN_REACH end
    return ST.REACH
end

-- Distance in tiles from the player to the nearest square the station covers
-- (a two-tile drying rack counts from whichever half is closer).
local function partDist(player, st)
    local px, py = player:getX(), player:getY()
    local best = nil
    for _, s in ipairs(st.squares) do
        local dx, dy = (s[1] + 0.5) - px, (s[2] + 0.5) - py
        local d = math.sqrt(dx * dx + dy * dy)
        if not best or d < best then best = d end
    end
    return best or 999
end

--- "1 tile" / "N tiles" for a distance, one whole phrase per count.
function ST.tilesText(d)
    local n = math.max(1, math.floor((d or 0) + 0.5))
    return n == 1 and ZeD.tr("UI_ZeD_Station_TileOne") or ZeD.tr("UI_ZeD_Station_TileMany", n)
end

--- "The nearest is 3 tiles away." (a whole sentence per count, never glued)
function ST.nearestText(d)
    local n = math.max(1, math.floor((d or 0) + 0.5))
    return n == 1 and ZeD.tr("UI_ZeD_Station_NearestOne") or ZeD.tr("UI_ZeD_Station_NearestMany", n)
end

local function keyFor(sq, kind, obj)
    local spr = call(obj, "getSprite")
    local sn = spr and call(spr, "getName") or "?"
    return tostring(sq:getX()) .. "," .. tostring(sq:getY()) .. "," .. tostring(sq:getZ()) .. ":" .. kind .. ":" .. tostring(sn)
end

-- ----------------------------------------------------------------------------
-- SCAN — every station whose nearest square is within reach on the player's
-- floor. Multi-tile stations resolve to their master object and appear once.
-- ----------------------------------------------------------------------------
-- In columns of squares, so ST.nearby can take a scan over several frames: scanStart, scanColumn until it says true,
-- scanEnd for the list. ST.scan is all of it at once.
local function scanStart(player)
    local sq0 = player:getCurrentSquare()
    if not sq0 then return nil end
    local px, py, pz = sq0:getX(), sq0:getY(), sq0:getZ()
    local R = ST.REACH
    return { player = player, sq = sq0, cell = getCell(), z = pz, x = px - R, x1 = px + R, y0 = py - R, y1 = py + R, byObj = {} }
end

local function scanColumn(job)
    local player, byObj, x = job.player, job.byObj, job.x
    for y = job.y0, job.y1 do
        local sq = job.cell:getGridSquare(x, y, job.z)
        if sq then
            local objs = sq:getObjects()
            for i = 0, objs:size() - 1 do
                local o = objs:get(i)
                local m = call(o, "getMasterObject") or o
                local e = byObj[m]
                if e == nil then
                    local kind, comp = ST.classify(m)
                    if kind and isEntityKind(kind) and ISEntityUI and ISEntityUI.CanOpenWindowFor then
                        local ok, can = pcall(ISEntityUI.CanOpenWindowFor, player, m)
                        if not (ok and can) then kind = nil end
                    end
                    if kind then
                        local msq = call(m, "getSquare") or sq
                        e = { obj = m, kind = kind, comp = comp, key = keyFor(msq, kind, m), squares = {} }
                    else
                        e = false
                    end
                    byObj[m] = e
                end
                if e then e.squares[#e.squares + 1] = { x, y } end
            end
        end
    end
    job.x = x + 1
    return job.x > job.x1
end

local function scanEnd(job)
    local out, player = {}, job.player
    for _, e in pairs(job.byObj) do
        if e then
            e.dist = partDist(player, e)
            if e.dist <= ST.reachFor(e.kind) + 0.5 then
                e.name = ST.nameOf(e.obj, e.kind)
                local u = call(e.obj, "getUsingPlayer")
                e.inUse = isEntityKind(e.kind) and u ~= nil and u ~= player
                out[#out + 1] = e
            end
        end
    end
    table.sort(out, function(a, b)
        if math.abs(a.dist - b.dist) > 0.01 then return a.dist < b.dist end
        return a.name < b.name
    end)
    return out
end

function ST.scan(player)
    local job = player and scanStart(player)
    if not job then return {} end
    while not scanColumn(job) do end
    return scanEnd(job)
end

-- Throttled scan, cached per player: about once a second, and at once when the
-- player stands on another square. Lazily built fields (icon, recipe set) carry over to the fresh
-- entries for stations that are still there.
-- A scan that follows another goes a few columns a frame, about a millisecond, with the last list shown until it is
-- whole (81 squares and all that lies on them were a slow frame each second, and more often while walking; Dec 22
-- 2026). The first one, a forced one and one asked again after a while (the window was shut) are whole at once.
local STEP_MS, ASK_GAP_MS = 1, 250
function ST.nearby(player, force)
    if not player then return {} end
    local pn = player:getPlayerNum()
    local c = _scan[pn]
    local now = getTimestampMs()
    local sq = player:getCurrentSquare()
    local list = nil
    local often = c ~= nil and c.asked ~= nil and now >= c.asked and now - c.asked < ASK_GAP_MS
    if c then c.asked = now end
    if c and not force then
        local age = now - c.at
        -- (a new square rescans, but no sooner than SCAN_GAP_MS after the last: a sprint crosses 3-7 a second)
        if not c.job and age < ST.SCAN_MS and (c.sq == sq or age < ST.SCAN_GAP_MS) then
            return c.list
        end
        if sq and often and c.player == player then
            -- (asked many times a frame, by each recipe row: one share a frame)
            local tick = ZeD._nowMs
            if tick and c.tick == tick then return c.list end
            c.tick = tick
            local job = c.job or scanStart(player)
            c.job = nil
            job.at = job.at or now
            local whole = false
            repeat whole = scanColumn(job) until whole or getTimestampMs() - now >= STEP_MS
            if not whole then c.job = job; return c.list end
            list, now, sq = scanEnd(job), job.at, job.sq
        end
    end
    list = list or ST.scan(player)
    if c then
        local old = {}
        for _, e in ipairs(c.list) do old[e.key] = e end
        for _, e in ipairs(list) do
            local o = old[e.key]
            if o then e.recipeSet = o.recipeSet; e.icon = o.icon end
        end
    end
    _scan[pn] = { at = now, sq = sq, list = list, player = player, asked = getTimestampMs(), tick = ZeD._nowMs }
    return list
end

-- the station's icon, looked up once (false remembers "none" so it is not asked again)
function ST.icon(st)
    if st.icon == nil then st.icon = ST.iconOf(st.obj, st.kind) or false end
    return st.icon or nil
end

--- Recipe names a bench or machine can make (lazy, cached on the station).
function ST.recipeSet(st)
    if st.recipeSet then return st.recipeSet end
    local set = {}
    local list = st.comp and call(st.comp, "getRecipes")
    if list then
        for i = 0, list:size() - 1 do
            local r = list:get(i)
            local n = r and call(r, "getName")
            if n then set[n] = true end
        end
    end
    st.recipeSet = set
    return set
end

--- Nearest station within reach that makes a recipe (nil when none).
function ST.nearestFor(player, recipeName)
    for _, st in ipairs(ST.nearby(player)) do
        if isEntityKind(st.kind) and not st.inUse and ST.recipeSet(st)[recipeName] then
            return st
        end
    end
    return nil
end

-- ----------------------------------------------------------------------------
-- RECIPE STATION LABELS — which station a recipe needs, from its tags, with
-- vanilla's own names ("Primitive Kiln", "Simple or better Forge") and a
-- short row tag ("KILN", "FORGE").
-- ----------------------------------------------------------------------------
local SHORT_TAG = {
    WoodCharcoal = "UI_ZeD_Station_ShortCharcoal", CoffeeMachine = "UI_ZeD_Station_ShortCoffee",
    DryingRackGrain = "UI_ZeD_Station_ShortRack", DryingRackHerb = "UI_ZeD_Station_ShortRack",
    DryLeatherLarge = "UI_ZeD_Station_ShortRack", DryLeatherMedium = "UI_ZeD_Station_ShortRack", DryLeathersmall = "UI_ZeD_Station_ShortRack",
    Stone_Quern = "UI_ZeD_Station_ShortQuern", Stone_Mill = "UI_ZeD_Station_ShortMill",
    RemoveFlesh = "UI_ZeD_Station_ShortBeam", RemoveFur = "UI_ZeD_Station_ShortBeam", TanLeather = "UI_ZeD_Station_ShortBarrel",
}
local HEAT_TAG = { Forge = true, PrimitiveForge = true, AdvancedForge = true,
    Furnace = true, PrimitiveFurnace = true, AdvancedFurnace = true,
    KilnSmall = true, KilnLarge = true, DomeKiln = true, WoodCharcoal = true }

local _recipeStation = {}   -- recipe name -> info table or false

--- The station a recipe needs, as { label, short, heat }, or nil for any
--- surface. Cached per recipe name.
function ST.recipeStation(recipe)
    if not recipe then return nil end
    local name = call(recipe, "getName")
    if not name then return nil end
    local cached = _recipeStation[name]
    -- (the words are cached; the test language flips them, so a flip recomputes)
    if cached ~= nil and (cached == false or cached.tt == ZeD.trTestOn()) then return cached or nil end
    local info = false
    if call(recipe, "requiresSpecificWorkstation") then
        local tags = call(recipe, "getTags")
        local labels, short, heat = {}, nil, false
        if tags then
            for i = 0, tags:size() - 1 do
                local tag = tostring(tags:get(i))
                local lbl = getText("IGUI_CraftingWindow_" .. tag)
                if lbl == ("IGUI_CraftingWindow_" .. tag) then lbl = tag end
                labels[#labels + 1] = lbl
                if HEAT_TAG[tag] then heat = true end
                if not short then
                    short = SHORT_TAG[tag]
                    if short then
                        short = ZeD.tr(short)
                    else
                        local last = nil
                        for word in string.gmatch(lbl, "[%a%-]+") do last = word end
                        short = last or lbl   -- the game's own word, as it writes it
                    end
                end
            end
        end
        if #labels > 0 then
            local label = labels[1]
            for i = 2, #labels do
                label = ZeD.tr(i == #labels and "UI_ZeD_Station_ListOr" or "UI_ZeD_Station_ListComma", label, labels[i])
            end
            info = { label = label, short = short or ZeD.tr("UI_ZeD_Station_ShortFallback"), heat = heat, tt = ZeD.trTestOn() }
        end
    end
    _recipeStation[name] = info
    return info or nil
end

--- "Needs a Primitive Kiln." / "Needs an Advanced Forge." One sentence per article, so a
--- language with no articles writes the same words in both keys.
function ST.needsText(label)
    local first = string.lower(string.sub(label or "", 1, 1))
    if first == "a" or first == "e" or first == "i" or first == "o" or first == "u" then
        return ZeD.tr("UI_ZeD_Station_NeedsAn", label)
    end
    return ZeD.tr("UI_ZeD_Station_NeedsA", label)
end

-- ----------------------------------------------------------------------------
-- BINDING
-- ----------------------------------------------------------------------------
--- The station the player's Craft tab is bound to (nil = Hand).
function ST.current(player)
    if not player then return nil end
    return _bind[player:getPlayerNum()]
end

--- Bind the Craft tab to a station. Entity kinds take vanilla's one-player
--- lock; false when another player already holds it.
function ST.bind(player, st)
    if not (player and st) then return false end
    if isEntityKind(st.kind) then
        local u = call(st.obj, "getUsingPlayer")
        if u ~= nil and u ~= player then return false end
    end
    local pn = player:getPlayerNum()
    local cur = _bind[pn]
    if cur and cur.key == st.key then return true end
    if cur then ST.unbind(player) end
    if isEntityKind(st.kind) then call(st.obj, "setUsingPlayer", player) end
    st.dist = partDist(player, st)
    -- Opened from far away (a right-click on a station across the room): the
    -- leash starts at that distance and tightens as the player closes in.
    st.leash = math.max(ST.reachFor(st.kind) + 0.5, st.dist + 1)
    _bind[pn] = st
    ST.gen = ST.gen + 1
    return true
end

--- Back to Hand: drop the binding, and the lock while this player holds it.
function ST.unbind(player)
    if not player then return end
    local pn = player:getPlayerNum()
    local st = _bind[pn]
    if not st then return end
    _bind[pn] = nil
    if isEntityKind(st.kind) and call(st.obj, "getUsingPlayer") == player then
        call(st.obj, "setUsingPlayer", nil)
    end
    ST.gen = ST.gen + 1
end

--- Is a craft of his queued at it, the walk there still under way? The way round a wall may take him past its reach, or
--- over another floor, and the World window may be shut to watch him go: he keeps the bench until the craft is made.
local function craftWaits(player, st)
    local q = ISTimedActionQueue and ISTimedActionQueue.getTimedActionQueue(player)
    for _, a in ipairs(q and q.queue or {}) do if a.craftRecipe and a.isoObject == st.obj then return true end end
    return false
end

--- Keeps a binding honest: the station still exists, the player is near it and
--- out of a vehicle, and nobody else has taken it. Returns the station or nil.
function ST.validate(player)
    if not player then return nil end
    local st = _bind[player:getPlayerNum()]
    if not st then return nil end
    local obj = st.obj
    local sq = call(obj, "getSquare")
    local idx = call(obj, "getObjectIndex")
    if not sq or (idx ~= nil and idx < 0) or player:getVehicle() or player:isDead()
       or math.floor(player:getZ()) ~= sq:getZ() and not craftWaits(player, st) then
        ST.unbind(player)
        return nil
    end
    st.dist = partDist(player, st)
    st.leash = math.max(ST.reachFor(st.kind) + 0.5, math.min(st.leash or 0, st.dist + 1))
    if st.dist > st.leash and not craftWaits(player, st) then
        ST.unbind(player)
        return nil
    end
    if isEntityKind(st.kind) then
        local u = call(obj, "getUsingPlayer")
        if u == nil then
            call(obj, "setUsingPlayer", player)   -- something cleared it: take it back
        elseif u ~= player then
            _bind[player:getPlayerNum()] = nil    -- someone else has it now
            ST.gen = ST.gen + 1
            return nil
        end
    end
    return st
end

--- Resolve a world object (any tile of a station) to a bindable station entry (general: ST.classify's).
function ST.entryFor(player, obj, general)
    if not (player and obj) then return nil end
    local m = call(obj, "getMasterObject") or obj
    for _, e in ipairs(ST.nearby(player, true)) do
        if e.obj == m then return e end
    end
    local kind, comp = ST.classify(m, general)
    if not kind then return nil end
    local sq = call(m, "getSquare")
    if not sq then return nil end
    local e = { obj = m, kind = kind, comp = comp, squares = { { sq:getX(), sq:getY() } }, key = keyFor(sq, kind, m) }
    e.dist = partDist(player, e)
    e.name = ST.nameOf(m, kind)
    local u = call(m, "getUsingPlayer")
    e.inUse = isEntityKind(kind) and u ~= nil and u ~= player
    return e
end

-- Release the lock whenever the World window is gone (and no craft waits at it), and keep bindings valid
-- while the player moves around with the Craft tab hidden.
local _wdAt = nil   -- (ms of the last check: every 250 ms)
local function watchdog()
    local now = getTimestampMs()
    if _wdAt and now - _wdAt < 250 then return end
    _wdAt = now
    for pn, st in pairs(_bind) do
        local p = getSpecificPlayer(pn)
        if not p then
            _bind[pn] = nil
            ST.gen = ST.gen + 1
        -- each player's bench lock goes with that player's own World window
        elseif not (ZeD_WorldWindow and ZeD_WorldWindow.isOpen and ZeD_WorldWindow.isOpen(pn)) and not craftWaits(p, st) then
            ST.unbind(p)
        else
            ST.validate(p)
        end
    end
end
if Events and Events.OnTick then Events.OnTick.Add(watchdog) end

-- ----------------------------------------------------------------------------
-- OPEN — bind a station and show it in the World window's Craft tab.
-- ----------------------------------------------------------------------------
--- Bind the station obj belongs to and open the Craft tab on it. True when ZeD
--- took the open (a station another player holds gets the game's "already in
--- use" line instead); false leaves it to vanilla. general: as in ST.classify.
function ST.open(player, obj, general)
    if not (player and obj) then return false end
    if not (ZeD_WorldWindow and ZeD_WorldWindow.openTab) then return false end
    local st = ST.entryFor(player, obj, general)
    if not st then return false end
    if st.inUse then
        if getText then player:Say(getText("IGUI_ObjectAlreadyUsedSayMessage")) end
        return true
    end
    if not ST.bind(player, st) then return false end
    return ZeD_WorldWindow.openTab(player:getPlayerNum(), "craft") and true or false
end

-- ----------------------------------------------------------------------------
-- DRAWING — selector box, dropdown overlay, station band
-- ----------------------------------------------------------------------------

--- The label as a select draws it, with its colon in the player's language ("Station:",
--- French "Poste :"), in the label case.
function ST.selectLabel(label)
    return ZeD.Atoms.textCase(ZeD.tr("UI_ZeD_Select_Label", label))
end

--- The width a select needs to show its label and the whole value (pads, gap, arrow).
function ST.selectW(label, value)
    local T, tm = ZeD.T, ZeD.TM
    local w = T.sp.inputPadX * 2 + T.px(5) + T.px(4) + T.px(1) + tm:MeasureStringX(T.fontF2, value or "")
    if label and label ~= "" then w = w + tm:MeasureStringX(T.fontF1, ST.selectLabel(label)) + T.px(6) end
    return w
end

--- A select box in the pop-up menu's look (ZeD_Dropdown): surface 2 with a 1u outline,
--- the label in F1 textDim, the value in F2, the triangle at the right. Hover is the
--- T.hover wash; the controller's mark goes under the words. accentOn is accepted
--- but not drawn: a bound station reads from its name and the band under it.
--- disabled: the whole control at T.disabledAlpha (a select that cannot be opened now).
--- (Its label is drawn by ST.selectLabel, "Station:"; ST.selectW is the room it needs.)
function ST.drawSelect(panel, x, y, w, h, label, value, accentOn, focused, hovered, disabled)
    local T  = ZeD.T
    local A  = ZeD.Atoms
    local tm = ZeD.TM
    local da = disabled and T.disabledAlpha or 1
    A.surfaceFill(panel, x, y, w, h, "surf2")
    if hovered and not focused and not disabled then
        local hv = T.hover
        panel:drawRect(x, y, w, h, hv.a, hv.r, hv.g, hv.b)
    end
    local onFocus = focused and ZeD.Focus.mark(panel, x, y, w, h) or false
    A.frame(panel, x, y, w, h, T.borderS, da)
    local cx = x + T.sp.inputPadX
    local lf = T.fontF1
    local arrowSz = T.px(5)
    local arrowX = x + w - arrowSz - T.sp.inputPadX
    local vf = T.fontF2
    -- every dropdown reads "Label: Value" (design review C2, ruled Nov 12 2026): the label
    -- with its colon stays, and short of room the value is cut ("Station: Wood...");
    -- the label is cut too only when it alone would not leave the value one letter
    if label and label ~= "" then
        local s = ST.selectLabel(label)
        local room = arrowX - T.px(4) - cx
        local minV = tm:MeasureStringX(vf, "W...")
        local lw = tm:MeasureStringX(lf, s) + T.px(6)
        if lw > room - minV then
            s = ZeD.CraftingCore.truncText(s, lf, math.max(0, room - minV - T.px(6)))
            lw = tm:MeasureStringX(lf, s) + T.px(6)
        end
        local lc = onFocus and T.textOnFocus or T.textDim
        local ly = y + math.floor((h - tm:getFontHeight(lf)) / 2)
        panel:drawText(s, cx, ly, lc.r, lc.g, lc.b, (lc.a or 1) * da, lf)
        cx = cx + lw
    end
    local v = ZeD.CraftingCore.truncText(value or "", vf, arrowX - cx - T.px(4))
    local vy = y + math.floor((h - tm:getFontHeight(vf)) / 2)
    local tc = onFocus and T.textOnFocus or T.text
    panel:drawText(v, cx, vy, tc.r, tc.g, tc.b, (tc.a or 1) * da, vf)
    local ac = onFocus and T.textOnFocus or T.textDim
    local arc = (da < 1) and { r = ac.r, g = ac.g, b = ac.b, a = (ac.a or 1) * da } or ac
    A.drawTriangleDown(panel, arrowX, y + math.floor((h - arrowSz) / 2), arrowSz, arc)
end

-- Dropdown rows: Hand, a header, then each station in reach.
local OPT_H, HDR_H, DD_MAX_VIS = 26, 18, 9   -- row heights (design px); rows shown before it scrolls

function ST.dropdownRows(player)
    local rows = { { kind = "hand" } }
    local list = ST.nearby(player)
    rows[#rows + 1] = { kind = "hdr", label = ZeD.tr((#list > 0) and "UI_ZeD_Station_InReach" or "UI_ZeD_Station_NoneInReach") }
    for _, st in ipairs(list) do rows[#rows + 1] = { kind = "station", st = st } end
    return rows
end

function ST.dropdownMaxScroll(rows)
    return math.max(0, #rows - DD_MAX_VIS)
end

-- Layout of the visible dropdown rows (screen px) for draw, click and focus.
function ST.dropdownLayout(geo, rows, scrollOff)
    local T = ZeD.T
    local out = {}
    local y = geo.y
    local shown = 0
    for i = 1 + (scrollOff or 0), #rows do
        if shown >= DD_MAX_VIS then break end
        local r = rows[i]
        local h = T.px(r.kind == "hdr" and HDR_H or OPT_H)
        out[#out + 1] = { row = r, x = geo.x, y = y, w = geo.w, h = h, idx = i }
        y = y + h
        shown = shown + 1
    end
    return out, y - geo.y
end

-- Focus id of a dropdown row (shared by the cue paint and the focusables).
function ST.rowFocusId(prefix, row)
    if row.kind == "hand" then return prefix .. ":st:hand" end
    if row.kind == "station" then return prefix .. ":st:" .. row.st.key end
    return nil
end

function ST.drawDropdown(panel, geo, rows, scrollOff, current, focusId, prefix)
    local T  = ZeD.T
    local A  = ZeD.Atoms
    local tm = ZeD.TM
    local lay, listH = ST.dropdownLayout(geo, rows, scrollOff)
    -- a pop-up list: solid, System 7's hard shadow outside it
    A.drawHardShadow(panel, geo.x, geo.y, geo.w, listH)
    panel:setStencilRect(geo.x, geo.y, geo.w, listH)
    local bg = T.surf2
    panel:drawRect(geo.x, geo.y, geo.w, listH, 1, bg.r, bg.g, bg.b)
    for _, L in ipairs(lay) do
        local r = L.row
        if r.kind == "hdr" then
            local s1 = T.surf1
            panel:drawRect(L.x, L.y, L.w, L.h, 1, s1.r, s1.g, s1.b)
            local f = T.fontF1
            panel:drawText(A.textCase(r.label), L.x + T.px(8), L.y + math.floor((L.h - tm:getFontHeight(f)) / 2),
                T.textDim.r, T.textDim.g, T.textDim.b, T.textDim.a or 1, f)
        else
            local isOn = (r.kind == "hand" and not current) or (r.kind == "station" and current ~= nil and current.key == r.st.key)
            local dim = r.kind == "station" and r.st.inUse
            -- selected: the one accent wash; hover: T.hover over it
            if isOn then
                local ac = T.accent
                panel:drawRect(L.x, L.y, L.w, L.h, T.selectionA, ac.r, ac.g, ac.b)
            end
            if not dim and A.mouseIn(panel, L.x, L.y, L.w, L.h) then
                local hv = T.hover
                panel:drawRect(L.x, L.y, L.w, L.h, hv.a, hv.r, hv.g, hv.b)
            end
            local onFocus = false
            if focusId and focusId == ST.rowFocusId(prefix, r) then
                onFocus = ZeD.Focus.mark(panel, L.x, L.y, L.w, L.h)
            end
            local isz = T.px(16)
            local ix = L.x + T.px(8)
            local iy = L.y + math.floor((L.h - isz) / 2)
            local tex = (r.kind == "station") and ST.icon(r.st) or nil
            if tex then
                panel:drawTextureScaledAspect(tex, ix, iy, isz, isz, dim and 0.4 or 1, 1, 1, 1)
            else
                local s3 = T.surf3
                panel:drawRect(ix, iy, isz, isz, s3.a, s3.r, s3.g, s3.b)
                panel:drawRectBorder(ix, iy, isz, isz, T.border.a, T.border.r, T.border.g, T.border.b)
            end
            local name = (r.kind == "hand") and ZeD.tr("UI_ZeD_Station_Hand") or r.st.name
            local meta = A.textCase((r.kind == "hand") and ZeD.tr("UI_ZeD_Station_AnySurface") or (r.st.inUse and ZeD.tr("UI_ZeD_Station_InUse") or ST.tilesText(r.st.dist)))
            local mf = T.fontF1
            local mw = tm:MeasureStringX(mf, meta)
            local nf = T.fontF2
            local nx = ix + isz + T.px(6)
            local tc = onFocus and T.textOnFocus or (dim and T.textDim or T.text)
            local nstr = ZeD.CraftingCore.truncText(name, nf, L.x + L.w - T.px(16) - mw - nx)
            panel:drawText(nstr, nx, L.y + math.floor((L.h - tm:getFontHeight(nf)) / 2), tc.r, tc.g, tc.b, tc.a or 1, nf)
            A.drawTextRight(panel, meta, L.x + L.w - T.px(8), L.y + math.floor((L.h - tm:getFontHeight(mf)) / 2), mf, onFocus and T.textOnFocus or T.textDim)
        end
        A.drawDividerH(panel, L.x, L.y + L.h - T.px(1), L.w, false)
    end
    local maxScroll = ST.dropdownMaxScroll(rows)
    if maxScroll > 0 then
        local arrowC = T.textSec
        if (scrollOff or 0) > 0 then
            A.drawTriangleUp(panel, geo.x + math.floor((geo.w - T.px(6)) / 2), geo.y + T.px(2), T.px(6), arrowC)
        end
        if (scrollOff or 0) < maxScroll then
            A.drawTriangleDown(panel, geo.x + math.floor((geo.w - T.px(6)) / 2), geo.y + listH - T.px(8), T.px(6), arrowC)
        end
    end
    panel:drawRectBorder(geo.x, geo.y, geo.w, listH, T.borderS.a, T.borderS.r, T.borderS.g, T.borderS.b)
    panel:clearStencilRect()
    return lay, listH
end

-- What the band says about a station's state, and the dot colour for it.
function ST.stateText(st, player)
    local T = ZeD.T
    if st.kind == "bench" then
        return ZeD.tr("UI_ZeD_Station_StateInUseByYou"), T.positive
    elseif st.kind == "machine" or st.kind == "general" then
        if st.comp and call(st.comp, "isRunning") then return ZeD.tr("UI_ZeD_Station_StateRunning"), T.positive end
        return ZeD.tr("UI_ZeD_Station_StateIdle"), T.textDim
    else
        local c = call(st.obj, "getContainer")
        local powered = c and call(c, "isPowered")
        if not powered then return ZeD.tr("UI_ZeD_Station_StateNoPower"), T.danger end
        if call(st.obj, "Activated") then return getText("UI_On"), T.positive end
        return getText("UI_Off"), T.textDim
    end
end

--- The station band under the header: icon, name, distance and kind, state. Not row 2 (punch list 178):
--- it holds a heading line and an 18u icon, so it keeps its own 28u and its line falls below the sort row's
ST.BAND_H = 28
function ST.drawBand(panel, x, y, w, st, player)
    -- (QA's visual noise audit 4, Nov 20 2026: on an oven or a microwave the band said "Microwave 2 tiles | Appliance
    -- Off" under "Station: Microwave", with the state again in the card; the appliances have no band. The others keep
    -- it without the kind, which restated the name, and with "2 tiles away" for the distance.)
    if st and (st.kind == "oven" or st.kind == "micro") then return 0 end
    local T  = ZeD.T
    local A  = ZeD.Atoms
    local tm = ZeD.TM
    local h = T.px(ST.BAND_H)
    A.surfaceFill(panel, x, y, w, h, "surf2")
    A.drawDividerH(panel, x, y + h - T.px(1), w, true)
    local cx = x + T.px(10)
    local isz = T.px(18)
    local tex = ST.icon(st)
    if tex then
        panel:drawTextureScaledAspect(tex, cx, y + math.floor((h - isz) / 2), isz, isz, 1, 1, 1, 1)
        cx = cx + isz + T.px(6)
    end
    local stTxt, stCol = ST.stateText(st, player)
    local sf = T.fontF2
    local stW = tm:MeasureStringX(sf, stTxt)
    local dotSz = T.px(6)
    local stX = x + w - T.px(10) - stW
    panel:drawText(stTxt, stX, y + math.floor((h - tm:getFontHeight(sf)) / 2), T.text.r, T.text.g, T.text.b, T.text.a, sf)
    A.drawStatusDot(panel, stX - dotSz - T.px(5), y + math.floor((h - dotSz) / 2), stCol, dotSz)
    local nAway = math.max(1, math.floor((st.dist or 0) + 0.5))
    local meta = A.textCase(nAway == 1 and ZeD.tr("UI_ZeD_Station_AwayOne") or ZeD.tr("UI_ZeD_Station_AwayMany", nAway))
    local mf = T.fontF1
    local nf = T.fontF4
    local metaW = tm:MeasureStringX(mf, meta)
    local nameMax = (stX - dotSz - T.px(14)) - cx - metaW - T.px(8)
    local nstr = ZeD.CraftingCore.truncText(st.name or "", nf, math.max(T.px(40), nameMax))
    panel:drawText(nstr, cx, y + math.floor((h - tm:getFontHeight(nf)) / 2), T.text.r, T.text.g, T.text.b, T.text.a, nf)
    cx = cx + tm:MeasureStringX(nf, nstr) + T.px(8)
    panel:drawText(meta, cx, y + math.floor((h - tm:getFontHeight(mf)) / 2), T.textDim.r, T.textDim.g, T.textDim.b, T.textDim.a or 1, mf)
    return h
end

-- ----------------------------------------------------------------------------
-- DROPDOWN BEHAVIOUR — shared by the recipe view (CraftingCore) and the
-- machine / appliance / general views. State lives on the Craft tab's state
-- table: stDropdownOpen, stDropdownScroll, _stGeo (anchor), _stRows, _stLayout.
-- ----------------------------------------------------------------------------
--- Draw the open dropdown over a view (a no-op while closed). Views call it
--- last, so the list lies over everything they drew.
function ST.drawDropdownFor(panel, state, player, focusId, prefix)
    if not (state.stDropdownOpen and state._stGeo and player) then
        state._stLayout = nil
        return
    end
    local rows = ST.dropdownRows(player)
    state._stRows = rows
    local ms = ST.dropdownMaxScroll(rows)
    state.stDropdownScroll = math.max(0, math.min(ms, state.stDropdownScroll or 0))
    local lay, listH = ST.drawDropdown(panel, state._stGeo, rows, state.stDropdownScroll,
        ST.current(player), focusId, prefix or "craft")
    state._stLayout = lay
    ST.popupShown(panel, state, player, listH)
end

-- ZeD.Popups' hooks for the station select's list (ZeD_Popups.lua, the director, Nov 23 2026)
function ST.dropdownIsOpen(state) return state.stDropdownOpen == true end
function ST.closeDropdown(state)
    state.stDropdownOpen = false
    state.stDropdownScroll = 0
end

--- The open list tells ZeD.Popups it was drawn this frame: the list and its select (the view's
--- "stationDropdown" zone) count as inside; a press elsewhere, the view hidden, an action or a walk shuts it.
function ST.popupShown(panel, state, player, listH)
    local Pp = ZeD.Popups
    local geo = state._stGeo
    if not (Pp and geo) then return end
    local bx, by, bw, bh = nil, nil, nil, nil
    for _, z in ipairs(state.zones or {}) do
        if z.type == "stationDropdown" then bx, by, bw, bh = z.x, z.y, z.w, z.h; break end
    end
    local pn = 0
    if player and player.getPlayerNum then pn = player:getPlayerNum() end
    local po = Pp.opts(state, "station", ST.dropdownIsOpen, pn)
    Pp.shownAt(po.key, panel, ST.closeDropdown, po, geo.x, geo.y, geo.w, listH or 0, bx, by, bw, bh)
end

-- Choose a row: Hand unbinds, a station binds. Headers and taken stations
-- leave the dropdown open.
function ST.pickRow(state, player, row)
    if not (player and row) then return end
    if row.kind == "hdr" then return end
    if row.kind == "station" then
        if row.st.inUse then return end
        if not ST.bind(player, row.st) then return end
    else
        ST.unbind(player)
    end
    state.stDropdownOpen = false
    state.stDropdownScroll = 0
end

--- A click while the dropdown is open: a row picks, anywhere else closes.
function ST.dropdownClick(state, player, x, y)
    for _, L in ipairs(state._stLayout or {}) do
        if x >= L.x and x < L.x + L.w and y >= L.y and y < L.y + L.h then
            ST.pickRow(state, player, L.row)
            return true
        end
    end
    state.stDropdownOpen = false
    state.stDropdownScroll = 0
    return true
end

--- The wheel over the open dropdown: one row per notch. Always handled.
function ST.dropdownWheel(state, del)
    local ms = state._stRows and ST.dropdownMaxScroll(state._stRows) or 0
    -- PZ: positive del = scroll down
    state.stDropdownScroll = math.max(0, math.min(ms, (state.stDropdownScroll or 0) + (del > 0 and 1 or -1)))
    return true
end

--- Whether the open list's rows are drawn, so there are stops to give. It opens on a press and is drawn a frame later:
--- with no stop at all for that frame the tab lost the controller, and the mark stood out on the tabs, the list open
--- beside it. (QA's hunt, st-1, Dec 22 2026)
function ST.dropdownDrawn(state) return state.stDropdownOpen == true and state._stLayout ~= nil end

--- The open dropdown's rows as controller elements; B closes the list. Up on the first shown and Down on the last
--- scroll it a row, the wheel's way (a tenth row could not be reached with the pad. QA's hunt c20-B2, Dec 22 2026)
function ST.dropdownFocusables(state, player, prefix)
    local out = {}
    -- (as it opens, the mark goes to the station he has, else the first row; as it shuts, back to the box)
    local cur, want = player and ST.current(player), nil
    if state._stPadIn ~= true then want = cur and (prefix .. ":st:" .. cur.key) or "" end
    state._stPadIn = true
    for _, L in ipairs(state._stLayout or {}) do
        local fid = ST.rowFocusId(prefix, L.row)
        if fid and not (L.row.kind == "station" and L.row.st.inUse) then
            out[#out + 1] = {
                x = L.x, y = L.y, w = L.w, h = L.h, id = fid, craftKind = "stRow", row = L.row,
                onFocus = function(w, el) end,
                onActivate = function(w, el) ST.pickRow(state, w._playerObj, el.row) end,
                onCancel = function(w, el)
                    state.stDropdownOpen = false
                    state.stDropdownScroll = 0
                end,
                promptB = getText("UI_Close"),
                onDpadDir = function(w, el, dir)
                    local d = (dir == "down" and el == out[#out]) and 1 or ((dir == "up" and el == out[1]) and -1 or 0)
                    local s = (state.stDropdownScroll or 0) + d
                    if d == 0 or s < 0 or s > ST.dropdownMaxScroll(state._stRows or {}) then return false end
                    state.stDropdownScroll = s
                    return true
                end,
            }
            if want and (fid == want or not out._focusIdx) then out._focusIdx = #out end
        end
    end
    return out
end

--- B leaves the station from anywhere in the Craft tab while one is bound.
function ST.addLeaveCancel(elements, win, prefix)
    if prefix ~= "craft" then return end
    local state = win and win._craftState
    if state and state._stPadIn then
        state._stPadIn = nil
        for i, el in ipairs(elements) do if el.id == "craft:stDrop" then elements._focusIdx = i; break end end
    end
    local player = win and win._playerObj
    if not (player and ST.current(player)) then return end
    for _, el in ipairs(elements) do
        if not el.onCancel then
            el.onCancel = function(w, _el) ST.unbind(w._playerObj) end
            el.promptB = ZeD.tr("UI_ZeD_Station_Leave")
        end
    end
end

-- ----------------------------------------------------------------------------
-- STATION VIEW SCAFFOLD — shared by the machine, appliance and general views
-- ----------------------------------------------------------------------------

--- The focused gamepad element id when focus is in the World window's tab
--- content (same resolution CraftingCore.render does for the recipe view).
--- Only while the mark may show (the window has the controller and the pad is
--- in use): the views paint their focus cue from it.
function ST.focusedId(win)
    local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
    if not (Focus and Focus.liveZone and Focus.liveElement) then return nil end
    local fz = Focus.liveZone(win)
    if fz and (fz.zone == "worldTabContent" or fz.zone == "charTabContent") then
        local fe = Focus.liveElement(win)
        return fe and fe.id or nil
    end
    return nil
end

--- Full-width STATION select and the band. Stamps the select's zone and the
--- dropdown anchor; returns the height used.
function ST.renderViewHeader(panel, win, x, y, w, state, st)
    local T = ZeD.T
    state._viewOff = 0   -- (a view that scrolls says how far after it, ST.followFocus; a face in its own window never does)
    local pad = T.px(6)
    local h = T.inputH
    -- the Crafting tab's title on row 1, as the recipe list opens (design review C1), the
    -- select centered in the shared strip under it (punch list 178)
    -- (QA's visual noise audit 3, Nov 20 2026: that title row held the one word "Crafting" under the title bar's
    -- "+ Crafting"; gone, the select takes row 1)
    local titleH = 0
    local rowH = T.stripH
    local sx, sy, sw = x + pad, y + math.floor((rowH - h) / 2), w - pad * 2
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local hov = (not state.stDropdownOpen) and mx >= sx and mx < sx + sw and my >= sy and my < sy + h
    ST.drawSelect(panel, sx, sy, sw, h, ZeD.tr("UI_ZeD_Station_SelectLabel"), st.name, true, state._gpFocusedId == "craft:stDrop", hov)
    state.zones[#state.zones + 1] = { type = "stationDropdown", x = sx, y = sy, w = sw, h = h }
    state._stGeo = { x = sx, y = sy + h, w = math.floor(sw / 2) }
    ZeD.Atoms.drawDividerH(panel, x, y + rowH - T.px(1), w, true)
    local used = rowH
    used = used + ST.drawBand(panel, x, y + used, w, st, win._playerObj)
    return titleH + used
end

--- Shared click handling for a view's header: the dropdown when open, the
--- select itself. Returns true when handled.
function ST.viewHeaderClick(state, player, x, y)
    if state.stDropdownOpen then
        ST.dropdownClick(state, player, x, y)
        return true
    end
    for _, z in ipairs(state.zones or {}) do
        if z.type == "stationDropdown" and x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h then
            state.stDropdownOpen = true
            state.stDropdownScroll = 0
            return true
        end
    end
    return false
end

--- Whether a press at y is in the view's scrolled part: a row scrolled out under the band keeps its zone, and a press
--- on the band took or added what was under it. (QA's hunt c19-B1, Dec 22 2026)
function ST.inView(state, y)
    local vy = state._viewY
    return vy == nil or (y >= vy and y < vy + state._viewH)
end

--- The select as a gamepad element (views add it first).
-- (as far over the view as the view is scrolled, its place over the whole body: pinned, it stood nearer than the
-- controls scrolled out under it, and Up from a drying rack's first Add went past Take all. QA's F2, Dec 24 2026)
function ST.selectFocusable(state)
    for _, z in ipairs(state.zones or {}) do
        if z.type == "stationDropdown" then
            return {
                x = z.x, y = z.y - (state._viewOff or 0), w = z.w, h = z.h, id = "craft:stDrop", craftKind = "stDrop",
                onFocus = function(w, el) end,
                onActivate = function(w, el)
                    state.stDropdownOpen = not state.stDropdownOpen
                    state.stDropdownScroll = 0
                end,
            }
        end
    end
    return nil
end

--- Keep the focused element of a scrolling view inside its viewport. zones are
--- last frame's (screen px, scroll baked in); scroll is a ZeD_ScrollbarState.
function ST.followFocus(state, scroll, focusId, viewY, viewH, totalH)
    state._viewOff = (scroll and totalH > viewH) and math.floor(scroll.scrollPos * (totalH - viewH)) or 0   -- (ST.selectFocusable)
    if not (focusId and scroll and totalH > viewH) then return end
    if state._followId == focusId then return end
    state._followId = focusId
    -- (Nov 16 2026, punch list 257: the station select in the header is a top stop as the pop-out button is: landing
    -- on it scrolls the view to the very top)
    if focusId == "craft:stDrop" then
        if scroll.scrollPos > 0 then scroll:setScrollPos(0) end
        return
    end
    for _, z in ipairs(state._lastZones or {}) do
        if z.fid == focusId then
            local span = math.max(1, totalH - viewH)
            local off = math.floor(scroll.scrollPos * span)
            local cy = z.y - viewY + off
            local newOff = off
            if cy < off then newOff = cy
            elseif cy + z.h > off + viewH then newOff = cy + z.h - viewH end
            newOff = math.max(0, math.min(span, newOff))
            if newOff ~= off then scroll:setScrollPos(newOff / span) end
            return
        end
    end
end

--- The machine, appliance and general views have no recipe search.
function ST.hidesSearch(win)
    local player = win and win._playerObj
    local st = player and ST.current(player)
    return st ~= nil and st.kind ~= "bench"
end

print("[ZeD] Stations: station discovery and binding loaded")
return ST
