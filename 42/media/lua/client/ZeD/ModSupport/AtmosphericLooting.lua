-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/AtmosphericLooting.lua
-- ============================================================================
-- SUPPORT FOR BEK'S ATMOSPHERIC LOOTING (mod id Atmospheric_Looting_by_bek,
-- Workshop 3849562887, by bek; read at 1.0.152, Dec 7 2026). Client.
--
-- The mod hides a container's things until the character searches it: its own
-- timed action (AL_bek_2026_SearchContainerAction: its sounds, the Loot
-- animation, about 120 ticks times its sandbox multiplier and the light), and
-- the whole container shows when the search ends. In the game's pages it wraps
-- ISInventoryPane refreshContainer / rendericons / renderdetails (nothing
-- listed until searched), the loot window's Take all, Same type and To floor
-- (hidden until searched), ISInventoryPage lootAll / transferAll, the item
-- menu's container list (only searched ones), and adds a Search button, a
-- corner mark on the page's container buttons and its key (Z by default).
-- Exempt: your own inventory, the floor, car seats, zombie bodies, a
-- safehouse's containers it allows. Bags you pick up unsearched need a search
-- too. Things can be put into an unsearched container. ZeD's windows list
-- containers themselves, so none of that reached them.
--
-- What this file does, through ZeD's general hooks and the mod's public
-- AL_bek_2026.SearchAPI (nothing of the mod is changed or copied):
--   * the strips (StripDecorators.lua): the small "?" chip in the top right of
--     a container's button while it is not searched (a search under way too);
--   * the lists (ContainerGates.lua): an unsearched container lists nothing;
--     the empty line reads "Not searched.", the weight line "Not searched" or
--     "Searching...";
--   * the band (ContainerControls.lua): Take all, Same type and To floor (and
--     on your side Transfer all) are left out while the mod's canTakeAll says
--     no, as it hides the game's; a status line, the moving bar while the
--     search runs (the mod's own action, its job delta) and Search, the main
--     button, which starts the mod's search (SearchAPI.start: its checks, its
--     time, its sounds stay the mod's);
--   * its key: the mod's key searches the container on the game's hidden loot
--     page (or, with that one searched, a bag you carry). When the key goes
--     down ZeD puts that page on the container the World window shows
--     (ZeD_WorldWindow.syncLootPage), so the key searches what you see.
-- Picking a container does not start a search (the mod's page doesn't either).
-- Its pad A on the game's loot page has ZeD's Search in its place (the band's
-- buttons are on the pad's ring); its prompt in the world works as without ZeD.
-- In this version the mod's per-item reveal is off (isItemRevealMode is always
-- false), so a gated list shows nothing at all; were it back, the lists would
-- need SearchAPI.canShowItem per thing.
-- Speed: the mod's isContainerSearched reads mod data and can walk the items
-- of an unsearched container, so its answer is kept per container and player:
-- a "searched" until the mod's revision() changes, a "not searched" for
-- RECHECK_MS. ZeD stores nothing.
-- ============================================================================

local MOD_ID = "Atmospheric_Looting_by_bek"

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

require "ZeD/Tokens"
require "ZeD/Tr"
require "ZeD/Atoms"
require "ZeD/ContainerGates"
require "ZeD/StripDecorators"
require "ZeD/ContainerControls"
require "ZeD/ZeD_CharacterWindow"   -- (it loads the World window too)

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.AtmosphericLooting = S

local ACTION_TYPE = "AL_bek_2026_SearchContainerAction"
local KEY_NAME    = "AL_bek_2026Search"   -- the mod's key binding
local RECHECK_MS  = 300    -- how long a "not searched" answer is kept
local PENDING_MS  = 1500   -- a search asked for, not yet in the queue (the character turns to face it first)
local KEEP_MAX    = 256    -- tables keyed by container start over past this (the game's Lua has no weak keys)

-- The QA scripts read these: the last search ZeD started (reused table) and the decorator's stamps
S.lastStart = { inv = nil, how = nil, at = 0, ok = false }
S.badged = {}   -- container -> time its "?" was last drawn
S._badgedN = 0

-- ---------------------------------------------------------------------------
-- THE MOD'S OWN ANSWERS (looked up at the moment of use: its files can load
-- after ours)
-- ---------------------------------------------------------------------------
local function api()
    local AL = AL_bek_2026
    local A = type(AL) == "table" and AL.SearchAPI
    if type(A) ~= "table" or type(AL.isContainerSearched) ~= "function" then return nil, nil end
    return A, AL
end

local function revision(A)
    local ok, r = pcall(A.revision)
    return ok and r or 0
end

-- searched (or the mod not ready or switched off, or a container it never hides): true
local cache = {}   -- pn -> container -> { rev, at, yes }
local cacheN = 0
local function isSearched(po, inv)
    if not (po and inv) then return true end
    local A, AL = api()
    if not A then return true end
    local okE, on = pcall(A.isEnabled)
    if okE and not on then return true end
    local pn = po:getPlayerNum() or 0
    local per = cache[pn]
    if not per then per = {}; cache[pn] = per end
    local rev, now = revision(A), getTimestampMs()
    local c = per[inv]
    if c and c.rev == rev and (c.yes or now - c.at < RECHECK_MS) then return c.yes end
    local ok, yes = pcall(AL.isContainerSearched, inv, po)
    yes = (not ok) or (yes and true or false)
    if not c then
        cacheN = cacheN + 1
        if cacheN > KEEP_MAX then cache = { [pn] = {} }; per = cache[pn]; cacheN = 1 end
        c = {}; per[inv] = c
    end
    c.rev, c.at, c.yes = rev, now, yes
    return yes
end
S.isSearched = isSearched

-- The mod's search of this container in the player's action queue: the
-- action and its place (1 = running now), or nil.
local function searchAction(po, inv)
    local q = ISTimedActionQueue and ISTimedActionQueue.queues and ISTimedActionQueue.queues[po]
    local list = q and q.queue
    if not list then return nil end
    for i, a in ipairs(list) do
        if a and a.Type == ACTION_TYPE and a.container == inv then return a, i end
    end
    return nil
end
S.searchAction = searchAction

local function progressOf(a)
    if not (a and a.action) then return 0 end
    local ok, d = pcall(a.getJobDelta, a)
    if ok and type(d) == "number" then return math.max(0, math.min(1, d)) end
    return 0
end

-- may Take all and the other moves show? (the mod's BlockLootAll rule)
local function canTakeAll(po, inv)
    local A = api()
    if not A then return true end
    local ok, yes = pcall(A.canTakeAll, po, inv)
    return (not ok) or (yes and true or false)
end

-- ---------------------------------------------------------------------------
-- STARTING A SEARCH: the mod's own start (no page: the mod's page keeps a
-- "searching" lock of its own that would hold back the next one)
-- ---------------------------------------------------------------------------
local pending = {}   -- container -> when ZeD asked (bounded: see KEEP_MAX)
local pendingN = 0

function S.start(po, inv, how)
    if not (po and inv) or isSearched(po, inv) then return false end
    if searchAction(po, inv) then return false end
    local A = api()
    if not A then return false end
    local okS, running = pcall(A.isSearching, inv)
    if okS and running then return false end
    local now = getTimestampMs()
    local ok, started = pcall(A.start, po, inv, nil)
    if not ok then print("[ZeD] AtmosphericLooting: starting a search failed: " .. tostring(started)) end
    started = ok and started and true or false
    if started then
        if pending[inv] == nil then
            pendingN = pendingN + 1
            if pendingN > KEEP_MAX then pending = {}; pendingN = 1 end
        end
        pending[inv] = now
    end
    local L = S.lastStart
    L.inv, L.how, L.at, L.ok = inv, how, now, started
    return started
end

-- ---------------------------------------------------------------------------
-- THE GATE (ContainerGates.lua): one table per container, updated in place
-- ---------------------------------------------------------------------------
local gates = {}   -- (bounded: see KEEP_MAX)
local gatesN = 0

local function newGate(inv)
    local g = { inv = inv, keep = nil, sig = 0, refuse = false, band = {} }
    g.specs = function(side, content, inv2)
        return S.specs(side, content, inv2, g)
    end
    return g
end

local function gateFor(inv, po)
    if isSearched(po, inv) then return nil end
    local g = gates[inv]
    if not g then
        gatesN = gatesN + 1
        if gatesN > KEEP_MAX then gates = {}; gatesN = 1 end
        g = newGate(inv); gates[inv] = g
    end
    local A = api()
    local a, place = searchAction(po, inv)
    local okS, running = pcall(A.isSearching, inv)
    running = okS and running
    local T = ZeD.T
    local band = g.band
    if a and place == 1 then
        g.mode = "searching"
        band.text, band.progress, band.color = ZeD.tr("UI_ZeD_Search_Searching"), progressOf(a), T.info
    elseif a or running or (pending[inv] and getTimestampMs() - pending[inv] < PENDING_MS) then
        g.mode = "waiting"
        band.text, band.progress, band.color = ZeD.tr("UI_ZeD_Search_Waiting"), nil, T.info
    else
        g.mode = "unsearched"
        band.text, band.progress, band.color = ZeD.tr("UI_ZeD_Search_NotSearched"), nil, T.warning
    end
    g.status = band.text
    g.empty = ZeD.tr("UI_ZeD_Search_EmptyNot")
    g.noMoves = not canTakeAll(po, inv)
    return g
end

-- The band's button for an unsearched container: Search, the main one, last
-- at the right (until the search is queued).
function S.specs(side, content, inv, g)
    if g.mode ~= "unsearched" then return nil end
    return { { id = "al:search", label = ZeD.tr("UI_ZeD_Search_Search"), enabled = true, primary = true,
        help = ZeD.tr("UI_ZeD_Search_SearchHelp"),
        run = function(ct) S.start(ct._playerObj, ct._inventory, "search") end } }
end

ZeD.ContainerGates.add(MOD_ID, gateFor)
-- the mod's own Search on the game's loot page (its handler) stays off the band: ZeD's is there (QA Dec 7 2026)
local CC = ZeD.ContainerControls
if CC and CC.leaveOut then
    CC.leaveOut("AL_bek_2026_Search")
    CC.leaveOut("AL_bek_2026_SearchFloor")
end

-- ---------------------------------------------------------------------------
-- THE MOD'S KEY: the game's hidden loot page put on what the World window
-- shows as the key goes down (the mod acts when it comes up)
-- ---------------------------------------------------------------------------
function S.onKeyDown(key)
    local core = getCore and getCore()
    if not (core and core.isKey) then return end
    local ok, is = pcall(core.isKey, core, KEY_NAME, key)
    if not (ok and is) then return end
    if ZeD_WorldWindow and ZeD_WorldWindow.syncLootPage then ZeD_WorldWindow.syncLootPage(0) end
    S.keySynced = getTimestampMs()
end
if Events and Events.OnKeyStartPressed then Events.OnKeyStartPressed.Add(S.onKeyDown) end

-- ---------------------------------------------------------------------------
-- THE "?" ON THE STRIP BUTTON (the chip StripDecorators draws)
-- ---------------------------------------------------------------------------
function S.decorate(panel, entry, x, y, w, h, win)
    local inv = entry and entry.inventory
    if not inv or entry.isFloor or entry.locked then return end
    local po = (win and win._playerObj) or getSpecificPlayer(0)
    if isSearched(po, inv) then return end
    ZeD.StripDecorators.questionChip(panel, x, y, w)
    if S.badged[inv] == nil then
        S._badgedN = S._badgedN + 1
        if S._badgedN > KEEP_MAX then S.badged = {}; S._badgedN = 1 end
    end
    S.badged[inv] = getTimestampMs()
end

ZeD_CharacterWindow.addStripDecorator(MOD_ID, S.decorate)
ZeD_WorldWindow.addStripDecorator(MOD_ID, S.decorate)
