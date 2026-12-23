-- ZeD-UI/42/media/lua/client/ZeD/ZeD_PutBack.lua
-- ============================================================================
-- PUTTING THINGS BACK AFTER AN ACTION. Client; an override that wraps
-- vanilla's ISTimedActionQueue (add, onCompleted, resetQueue). Changing a
-- tire takes the jack and the pump out of the trunk; with this on, they go
-- back into the trunk after.
--
-- ZeD setup, "Put things back after an action" (Settings.lua putBack; off for
-- a new player). When on: the game queues an action as a run in one go (move
-- the things it needs into your main inventory, maybe put a tool in your hand,
-- then the action itself). ZeD notes the run as it is queued
-- (ISTimedActionQueue.add). Once the action finishes (ISTimedActionQueue
-- :onCompleted, where every finished action passes), what it moved in goes
-- back where it came from: a bag you carry, a container in reach (a trunk, a
-- shelf, a crate), the floor where you stand. A thing the action used up and
-- replaced (an opened can, an empty bottle) goes back in its place. Your
-- hands go back as they were, when the run changed them. Everything goes by
-- the game's own move and equip actions, so it takes the same game time as by
-- hand, and the game's own checks decide (no room: it stays on you). A place
-- you have walked away from is out of reach: it stays on you too (PB.inReach).
-- Not after an interruption: a run whose queue is cleared (stop, cancel, a
-- zombie) is forgotten. Where the game puts things back itself (crafting and
-- a few context menu actions since Build 42.8: their moves back are queued
-- in the same run), ZeD leaves those things to the game.
-- ============================================================================

require "TimedActions/ISTimedActionQueue"
require "TimedActions/ISInventoryTransferAction"
require "ZeD/SafeMode"

ZeD = ZeD or {}
ZeD.PutBack = ZeD.PutBack or {}
local PB = ZeD.PutBack

local function on()
    if ZeD.Safe.on() then return false end
    local S = ZeD.Settings
    return S and S.putBackOn and S.putBackOn() or false
end
PB.on = on

-- actions that are part of the way to an action, never the action itself
local LEAD = { ISInventoryTransferAction = true, ISEquipWeaponAction = true, ISUnequipAction = true, ISWalkToTimedAction = true,
               ISPathFindAction = true, ISWaitWhileGettingUp = true, ISGetUpAction = true, ISOpenCloseDoor = true, ISGrabCorpseItem = true }
local EQUIP = { ISEquipWeaponAction = true, ISUnequipAction = true }
-- actions the game queues from the end of their own move in, on a later tick (a run of their own): the move is
-- tied to them by the thing (PB.carried)
local CARRY = { ISReadMapItem = true }
PB.CARRY_MS = 30000    -- (the move's run is kept this long for the action that follows it)
PB.carried = PB.carried or {}   -- item -> { chr, m (where it came from), ms }

local tick = 0
Events.OnTick.Add(function() tick = tick + 1 end)

local runs = {}       -- character -> the run being queued this tick
local byMain = {}     -- main action -> its run
PB.queuing = false    -- (ZeD's own moves back are never noted as a run)
-- things on their way into the main inventory by a move the player asked for (an action marked _zedApart: ZeD's
-- Move To, Loot all, a drag). They are never an action's leftovers to put back. item -> true (L1-3)
PB.incoming = PB.incoming or {}
-- (a test hook: zedqa_put_back.lua sets PB.debug for a line per step)
local function trace(s) if PB.debug then print("[ZeD] PutBack: " .. s) end end

local function itemsOf(inv)
    local set = {}
    local items = inv and inv:getItems()
    if items then for i = 0, items:size() - 1 do set[items:get(i)] = true end end
    return set
end

-- an action queued: part of this tick's run for its character
function PB.noted(action)
    if PB.queuing or not on() or type(action) ~= "table" then return end
    -- a move the player asked for (ZeD's Move To, Loot all, a drag) is never part of an action's run, even when it
    -- is queued in the same tick as the action; what it brings in is remembered so it is not taken for the
    -- action's new thing either (QA lv_move 15) (L1-3)
    if action._zedApart then
        -- (only what is on its way into the main inventory: a thing put in a crate never arrives there, so its entry
        -- stayed for the session. Dec 22 2026, QA's hunt c38-S1)
        local who = action.character
        if action.Type == "ISInventoryTransferAction" and action.item and who and action.destContainer == who:getInventory() then
            PB.incoming[action.item] = true
        end
        return
    end
    local chr = action.character
    if not (chr and instanceof(chr, "IsoPlayer") and chr:isLocalPlayer()) then return end
    local run = runs[chr]
    if not run or run.tick ~= tick then
        -- a run of moves only, with no action of its own (the game's Read Map: the move in, and the read queued
        -- by the move's end, ticks later): its moves are kept a while for the action that follows from them
        if run and not run.main and #run.order > 0 then
            for _, item in ipairs(run.order) do PB.carried[item] = { chr = chr, m = run.moved[item], ms = run.ms or 0 } end
        end
        run = { chr = chr, tick = tick, ms = getTimestampMs(), moved = {}, order = {}, gameBack = {}, equips = false,
                hands = { chr:getPrimaryHandItem(), chr:getSecondaryHandItem() }, before = itemsOf(chr:getInventory()) }
        runs[chr] = run
        -- (what has already arrived is in run.before, so it can never look new: it needs no remembering) (L1-3)
        local arrived = {}
        for item in pairs(PB.incoming) do if run.before[item] then arrived[#arrived + 1] = item end end
        for _, item in ipairs(arrived) do PB.incoming[item] = nil end
        -- (a carried move is read for CARRY_MS only: the older ones go here too. Dec 22 2026, QA's hunt c38-S2)
        local old = {}
        for item, c in pairs(PB.carried) do if run.ms - c.ms > PB.CARRY_MS then old[#old + 1] = item end end
        for _, item in ipairs(old) do PB.carried[item] = nil end
    end
    local t = action.Type
    local main = chr:getInventory()
    trace("queued " .. tostring(t) .. " (tick " .. tick .. ")")
    if t == "ISInventoryTransferAction" then
        local item, src, dst = action.item, action.srcContainer, action.destContainer
        if not (item and src and dst) then return end
        if run.main and src == main and run.moved[item] then
            run.gameBack[item] = true   -- (the game puts it back itself)
        elseif not run.main and dst == main and src ~= main then
            if not run.moved[item] then run.order[#run.order + 1] = item end
            run.moved[item] = { src = src, floor = (src:getType() == "floor") }
            trace("  moved in: " .. tostring(item:getFullType()) .. " from " .. tostring(src:getType()))
        end
    elseif EQUIP[t] then
        if not run.main then run.equips = true end
    elseif not LEAD[t] then
        if run.main then byMain[run.main] = nil end
        run.main = action
        byMain[action] = run
        -- the game's Read Map queues the read from the move's end (ISInventoryPaneContextMenu.onCheckMap called
        -- again), a later tick: the move in is the read's own, tied by the map (QA MP53, Nov 27 2026)
        local item = action.item
        local c = item and PB.carried[item]
        if c then
            PB.carried[item] = nil
            if CARRY[t] and c.chr == chr and c.m and getTimestampMs() - c.ms <= PB.CARRY_MS and not run.moved[item] then
                run.order[#run.order + 1] = item
                run.moved[item] = c.m
                trace("  carried in: " .. tostring(item:getFullType()) .. " from the run before")
            end
        end
    end
end

-- the run's action finished: its moves back, then the hands
local function finish(run)
    local chr = run.chr
    trace("finished " .. tostring(run.main and run.main.Type) .. ": " .. #run.order .. " moved in, equips " .. tostring(run.equips))
    if not (chr and #run.order > 0) and not run.equips then return end
    local main = chr:getInventory()
    local now = itemsOf(main)
    local backs = {}   -- { item, container }
    local gone = {}
    for _, item in ipairs(run.order) do
        local m = run.moved[item]
        -- (what the run put on or hung on the belt was what it was for: it stays on)
        -- (Nov 14 2026, punch list 189: the run's own Wear or belt hang counts too. The queue calls this from the
        -- action's perform(), and on 42.22 the garment goes on in complete(), after it, so isEquippedClothing was
        -- still false and a shirt worn from a crate was taken off and put back.)
        local mainA = run.main
        local putOn = mainA and mainA.item == item and (mainA.Type == "ISWearClothing" or mainA.Type == "ISAttachItemHotbar")
        local kept = putOn or chr:isEquippedClothing(item) or chr:isAttachedItem(item)
        if not run.gameBack[item] and not kept then
            if now[item] then backs[#backs + 1] = { item, m.src }
            elseif item:getContainer() == nil then gone[#gone + 1] = m end   -- (used up)
        end
    end
    -- one thing used up and something new in its place (an opened can, an empty bottle): that goes back there
    if #gone == 1 then
        local fresh = {}
        -- (nor a thing he grabbed just before, by the game's own Grab, that arrived meanwhile: PB.carried holds the
        -- moves of the run before this one. Dec 22 2026, c38-B4)
        for item in pairs(now) do
            if not run.before[item] and not run.moved[item] and not PB.incoming[item] and not PB.carried[item] then fresh[#fresh + 1] = item end
        end
        if #fresh >= 1 and #fresh <= 2 then for _, item in ipairs(fresh) do backs[#backs + 1] = { item, gone[1].src } end end
    end
    -- An action whose thing stays out while it is used after the action ends: the game's Read Map ends with the
    -- paper up (ISReadMapItem:showUI), and the window shuts when the map leaves the main inventory. It is marked
    -- _zedBackLater (Overrides/PaperMap.lua) and its moves back wait until the paper is put away (PB.release).
    -- (QA MP53 / J29, the director's call, Nov 27 2026: with Put things back on, a read map goes back where it
    -- came from, like any other thing.)
    local mainA = run.main
    if mainA and mainA._zedBackLater and mainA.item and (#backs > 0 or run.equips) then
        PB.held[mainA.item] = { run = run, backs = backs }
        trace("  held until " .. tostring(mainA.item:getFullType()) .. " is put away")
        return
    end
    PB.queueBacks(run, backs)
end

-- Is this container still where his arms are? The game's own move does not ask in single player, so a map read out of
-- a crate went back into it from across the street. A bag on him and the floor under him always are; a vehicle is asked
-- from its middle, so it has a longer arm; a place that can't be told is left to the game. (Dec 22 2026, c38-B3)
PB.REACH, PB.REACH_CAR = 4, 7
function PB.inReach(chr, src)
    if not src or src:getType() == "floor" then return true end
    local ok, r = pcall(function()
        if src:isInCharacterInventory(chr) then return true end
        -- (a bag that lies on the ground, or one inside it, stands where the bag does: once listed it points at the
        -- windows' floor list, which has no place of its own)
        local sq, c = nil, src
        for _ = 1, 8 do
            local wi = c and c:getWorldItem()
            if wi then sq = wi:getSquare(); break end
            local it = c and c:getContainingItem()
            c = it and it:getContainer()
        end
        sq = sq or src:getSquare()
        if not sq then return true end
        local top = src:getOutermostContainer() or src
        local far = top:getVehiclePart() and PB.REACH_CAR or PB.REACH
        return math.abs(sq:getZ() - chr:getZ()) < 1
            and math.abs(sq:getX() + 0.5 - chr:getX()) <= far and math.abs(sq:getY() + 0.5 - chr:getY()) <= far
    end)
    return not ok or r
end

-- the moves back and the hands as they were, by the game's own actions
function PB.queueBacks(run, backs)
    local chr = run.chr
    local main = chr:getInventory()
    PB.queuing = true
    local ok, err = pcall(function()
        local held = { chr:getPrimaryHandItem(), chr:getSecondaryHandItem() }
        for _, b in ipairs(backs) do
            local item, src = b[1], b[2]
            if PB.inReach(chr, src) then
                -- (a tool the run put in a hand comes out of the hand first)
                if item == held[1] or item == held[2] then ISTimedActionQueue.add(ISUnequipAction:new(chr, item, 50)) end
                ISTimedActionQueue.add(ISInventoryTransferAction:new(chr, item, main, src))
            end
        end
        -- the hands as they were, when the run changed them and the things are still on you
        if run.equips then
            local p0, s0 = run.hands[1], run.hands[2]
            local pn = chr:getPlayerNum()
            if p0 and held[1] ~= p0 and p0:getContainer() == main then
                ISInventoryPaneContextMenu.equipWeapon(p0, true, p0:isTwoHandWeapon() and s0 == p0, pn)
            end
            if s0 and s0 ~= p0 and held[2] ~= s0 and s0:getContainer() == main then
                ISInventoryPaneContextMenu.equipWeapon(s0, false, false, pn)
            end
        end
    end)
    PB.queuing = false
    if not ok then print("[ZeD] PutBack: " .. tostring(err)) end
    PB.last = { backs = #backs, equips = run.equips }   -- (the last run's result, for zedqa_put_back.lua)
    trace("  " .. #backs .. " back")
end

-- runs whose moves back wait for a thing to be put away (an item -> { run, backs })
PB.held = PB.held or {}
--- The thing is put away (the paper map folded: MapsTab.closePopout): its run's moves back go now. A thing
--- that has left the main inventory since is left where it is (the game's move checks it).
function PB.release(item)
    local h = item and PB.held[item]
    if not h then return false end
    PB.held[item] = nil
    if not on() then return false end
    local ok, err = pcall(PB.queueBacks, h.run, h.backs)
    if not ok then print("[ZeD] PutBack: " .. tostring(err)) end
    return ok
end

-- wraps the queue once: it runs at load and again at game boot, and the _zedPutBack flag on vanilla's table
-- keeps the second call from wrapping the wrapper
local function apply()
    if not ISTimedActionQueue or ISTimedActionQueue._zedPutBack then return end
    ISTimedActionQueue._zedPutBack = true
    local origAdd = ISTimedActionQueue.add
    ISTimedActionQueue.add = function(action, ...)
        local a, b = origAdd(action, ...)
        local ok, err = pcall(PB.noted, action)
        if not ok then print("[ZeD] PutBack: " .. tostring(err)) end
        return a, b
    end
    local origDone = ISTimedActionQueue.onCompleted
    function ISTimedActionQueue:onCompleted(action)
        local run = action and byMain[action]
        if run then byMain[action] = nil end
        trace("completed " .. tostring(action and action.Type) .. (run and " (a run's)" or ""))
        origDone(self, action)
        if run and run.main == action and on() then
            local ok, err = pcall(finish, run)
            if not ok then print("[ZeD] PutBack: " .. tostring(err)) end
        end
    end
    -- an interruption clears the queue: the runs waiting on it are forgotten
    local origReset = ISTimedActionQueue.resetQueue
    function ISTimedActionQueue:resetQueue()
        for a, run in pairs(byMain) do if run.chr == self.character then byMain[a] = nil end end
        return origReset(self)
    end
    print("[ZeD] PutBack: after an action, what it took out goes back (when Put things back is on)")
end
PB._apply = apply

Events.OnGameBoot.Add(apply)
apply()
