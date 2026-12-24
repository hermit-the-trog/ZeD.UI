-- ZeD-UI/42/media/lua/client/ZeD/ObjectCards.lua
-- ============================================================================
-- OBJECT CARDS (client): the card system and its organism, ZeD_ObjectCard
-- One card in the World window's card drawer for things vanilla answers with
-- a small window of its own — generators, fires, farm plots, troughs, hutches,
-- hooks, padlocks, fluids, laundry, animal tracks, 3D placement, trades,
-- medical checks — and for ZeD's own recipe preview.
--
-- The card is an organism (ZeD_ObjectCard) that lives beside the item card in
-- the drawer overlay. Each kind of object registers a definition here
-- (one ObjectCard* file per kind):
--   def.resolve(player, obj)  -> target table { obj, sq, key, ... } or nil
--   def.valid(t)              -> still in the world?
--   def.nearby(player)        -> targets of the same kind in reach (browse)
--   def.refresh(t, player)    -> fills t.d (data) and t.verbs every few frames
--   def.title(t) / def.icon(t) / def.pill(t) -> header (pill: the state tag's
--                                words, the status colour of its square mark or
--                                nil for a plain tag, and optionally a mark colour)
--   def.body(card, x, y, w, t, player) -> draws the body, returns its height
--   def.status(t)  (optional)  -> { text, c } a state line in the band at the foot
--   def.foot(t, player, card) (optional; the trade card uses it) -> the band at the
--                                foot with the card's own actions: { status = { text, c },
--                                check = { id, label, on, disabled, help, run },
--                                buttons = { { id, label, variant, disabled, help, run }, ... }
--                                (the main one last) }; run(player, t, card). Taken over
--                                def.status; a question still takes the band first. A kind with its own band
--                                has no verbs: they would sit in the same band (the trade card's are none).
--   def.pxIcon(t) (optional)  -> a ZeD pixel icon id for the header, when def.icon has no picture
--   def.keepShown (optional)  -> true: a target the card has shown is kept while the arrows step to another
--                                (its table holds an action under way)
--   def.vehicleOk (optional)  -> true: the card stays open in a vehicle (a medical check in
--                                the same car, a trade)
--   def.onKey(t, key, card) (optional) -> true when the card takes the key
--                                (asked only while the pointer is over the card)
--   def.onCancel(t, card) (optional) -> true when the kind spent the pad's B itself (a menu it
--                                put up shuts first); false lets the card's own B run
-- Verbs: { id, label, enabled, primary, danger, run(player, t, card), jump = fid,
--          confirm = "question", about = { thing, more }, help, sensible, needs, hint, needsLine }.
-- The verbs are push buttons in the band at the foot (the kind's state line at
-- their left), the primary one rightmost, a danger one leftmost; what a greyed
-- or hidden one needs reads under the name (Hermit, Nov 26 2026).
-- A verb with jump moves the view (and the controller focus) to a list in the
-- body; one with confirm asks in the band at the foot first (danger when it
-- cannot be undone). Its Yes acts only while the card would still ask that very thing: the same words, or, for a
-- question whose words move with a level, the same about (askStands). The card stays open within OC.LEASH tiles of
-- the object.
-- Hidden actions (ZeD.Disclose): an action the character cannot do yet is not
-- drawn as a button; sensible = false drops one that makes no sense now, needs
-- says in plain words what it wants ("a lighter or matches in your bags") and
-- hint what it would let you do ("light it").
-- Zones may carry wheel(del) (the mouse wheel over them), nofocus = true
-- (clickable, but not a controller stop) and help (the window footer's line
-- while the pointer is over them). knob(delta) makes the zone a dial on the
-- controller (punch list 228l): A grabs it, the D-pad turns it (+1 / -1), A or B
-- lets go; canTurn() false lets it go and the D-pad moves on (Focus.knobStop).
-- The card's _knobGrab names the grabbed zone's fid, for its drawing.
-- ============================================================================

require "ZeD/Molecules"
require "ZeD/CookClock"
require "ZeD/ZeD_CardWindows"   -- (what mods add to the game windows the cards stand in for)

ZeD = ZeD or {}
ZeD.ObjectCards = ZeD.ObjectCards or {}
local OC = ZeD.ObjectCards
local M, A = ZeD.Molecules, ZeD.Atoms

OC.LEASH   = 6       -- tiles: the card closes past this (vanilla's plant window rule)
OC.CARD_W  = 480     -- design units
-- The two counts are in 60ths of a second on the clock (a frame at
-- 60 FPS), not frames drawn, which would run them 2.4-4 times as often at 144-240 Hz: 15 is 250 ms
-- and 60 one second at any frame rate. The kinds' "refresh now" (_refreshT = OC.REFRESH) and
-- "in three" (OC.REFRESH - 3, 50 ms) keep their meaning.
OC.REFRESH = 15      -- 60ths of a second between data refreshes
OC.BROWSE_EVERY = 60 -- 60ths of a second between nearby-object scans
-- (performance mode: the sixtieths count slower, so a "refresh now" (_refreshT = OC.REFRESH) still runs at once)
OC.DOT = "|"   -- the separator: ZeD OS's pipe, never a middle dot
OC.kinds = OC.kinds or {}

-- Safe Java / Lua method call: nil when the method is missing or throws.
local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end
OC.call = call

function OC.register(def) OC.kinds[def.id] = def end

-- A word with its first letter a capital, the rest as it is (the game's lower-case
-- state words: "burning" reads "Burning" in a tag).
function OC.cap(s)
    s = tostring(s or "")
    local b = s:byte(1)
    if b and b >= 97 and b <= 122 then return ZeD.upper(s:sub(1, 1)) .. s:sub(2) end
    return s
end

-- The game's own display name for an item type ("Base.Lighter" or "Lighter"), else fb.
function OC.itemName(fullType, fb)
    local ft = tostring(fullType)
    if not ft:find(".", 1, true) then ft = "Base." .. ft end
    local si = getScriptManager():FindItem(ft)
    local n = si and call(si, "getDisplayName")
    if n and n ~= "" then return n end
    return fb or tostring(fullType)
end

function OC.keyOf(sq, tag)
    if not sq then return tostring(tag) end
    return tostring(sq:getX()) .. "," .. tostring(sq:getY()) .. "," .. tostring(sq:getZ()) .. ":" .. tostring(tag)
end

function OC.squareDist(player, sq)
    if not (player and sq) then return 999 end
    local dx, dy = sq:getX() + 0.5 - player:getX(), sq:getY() + 0.5 - player:getY()
    return math.sqrt(dx * dx + dy * dy)
end

-- Every loaded square within r tiles on the player's floor.
function OC.eachSquare(player, r, fn)
    local sq0 = player and player:getCurrentSquare()
    if not sq0 then return end
    local later = OC._later
    if later and not later.fn then
        -- (a browse scan taken over several frames, OC.browseStep: noted here, walked there)
        later.fn, later.cell, later.z = fn, getCell(), sq0:getZ()
        later.x0, later.y0, later.side, later.i = sq0:getX() - r, sq0:getY() - r, r * 2 + 1, 0
        return
    end
    local cell = getCell()
    for y = sq0:getY() - r, sq0:getY() + r do
        for x = sq0:getX() - r, sq0:getX() + r do
            local sq = cell:getGridSquare(x, y, sq0:getZ())
            if sq then fn(sq) end
        end
    end
end

-- Targets in reading order (rows, then columns): stable for the browse arrows.
function OC.sortTargets(list)
    table.sort(list, function(a, b)
        if a.sq:getY() ~= b.sq:getY() then return a.sq:getY() < b.sq:getY() end
        return a.sq:getX() < b.sq:getX()
    end)
    return list
end

-- A kind's list of what is in reach, a few squares a frame. The card looks once a second at 169 squares and all that
-- lies on them (225 for a hook or a hutch), over a thousand of the game's calls in one frame. A kind says its nearby
-- can be read so with def.browseLater: it fills one list from one OC.eachSquare, does nothing to it after but
-- OC.sortTargets and returns it. The card's first look, which it opens with, is whole. (Dec 22 2026)
local BROWSE_MS = 1
function OC.browseStart(def, player)
    local job = {}
    OC._later = job
    local ok, list = pcall(def.nearby, player)
    OC._later = nil
    job.list = ok and list or nil
    return job
end

--- One frame's share; true when job.list is whole (nil when it failed).
function OC.browseStep(job)
    if job.fn and job.list then
        local side, till = job.side, getTimestampMs() + BROWSE_MS
        local n, i = side * side, job.i
        while i < n do
            local sq = job.cell:getGridSquare(job.x0 + i % side, job.y0 + math.floor(i / side), job.z)
            i = i + 1
            if sq then
                local ok = pcall(job.fn, sq)
                if not ok then job.list = nil; return true end   -- (as a nearby that fails: this one only)
                if i % 4 == 0 and getTimestampMs() >= till then break end
            end
        end
        job.i = i
        if i < n then return false end
        OC.sortTargets(job.list)
    end
    return true
end

-- "2 h 20 m" / "45 m" / "0 m"
function OC.hm(minutes)
    minutes = math.max(0, math.floor((minutes or 0) + 0.5))
    local h, m = math.floor(minutes / 60), minutes % 60
    if h > 0 and m > 0 then return ZeD.tr("UI_ZeD_ObjCard_HoursMinutes", h, m) end
    if h > 0 then return ZeD.tr("UI_ZeD_ObjCard_Hours", h) end
    return ZeD.tr("UI_ZeD_ObjCard_Minutes", m)
end

-- Where an item sits, for list rows: Inventory or the bag's name (as the game writes them).
function OC.whereOf(item, player)
    local c = item and call(item, "getContainer")
    if not c or c == player:getInventory() then return ZeD.tr("ContextMenu_MoveToInventory") end
    local bag = call(c, "getContainingItem")
    local n = bag and call(bag, "getDisplayName")
    return n or ZeD.tr("UI_ZeD_ObjCard_WhereNearby")
end

-- Open the card on an object (World window opens if needed).
-- back: the entry of the card this one is opened from (OC.current). Its close (the close key, B) and, for a kind
-- that asks for it (t._returnNow: the fluid card once its pour is done), the end of its work bring that card back,
-- which reads fresh. The trough's Transfer left the fluid card up after the pour, and the trough card never came
-- back to show the new level (QA TG7, Nov 26 2026).
function OC.open(player, kindId, obj, back)
    local def = OC.kinds[kindId]
    if not (def and player and obj) then return false end
    if not (ZeD_WorldWindow and ZeD_WorldWindow.openObjectCard) then return false end
    -- A kind that closes in a vehicle says no here, so the hook that asked hands the call back to the game's own
    -- window; it said yes and the card shut on its first frame, and seated nothing opened at all (QA FL5, Nov 26 2026).
    if call(player, "getVehicle") and not def.vehicleOk then return false end
    local t = def.resolve(player, obj)
    if not t then return false end
    return ZeD_WorldWindow.openObjectCard(player:getPlayerNum(), { def = def, t = t, back = back }) and true or false
end

-- The entry of the card open in player's World window, or nil (what a card hands OC.open as back).
function OC.current(player)
    if not (player and ZeD_WorldWindow and ZeD_WorldWindow.getObjectCard) then return nil end
    local card = ZeD_WorldWindow.getObjectCard(player:getPlayerNum())
    return card and card.entry or nil
end

-- Bring back the card of entry back in player pn's window. False when it cannot be had again (its object is
-- gone, the player is seated or dead): then the caller closes as before. The Animals tab uses it too: a bird
-- opened from the hutch card's Info goes back to that card (QA TG7 / HU5, Nov 26 2026).
function OC.backTo(pn, back)
    if not (back and back.def and back.t and ZeD_WorldWindow and ZeD_WorldWindow.openObjectCard) then return false end
    local p = getSpecificPlayer(pn or 0)
    if not p or p:isDead() or (p:getVehicle() and not back.def.vehicleOk) then return false end
    local okV, v = pcall(back.def.valid, back.t)
    if not (okV and v) then return false end
    back._held, back._ownQ = nil, nil   -- (the leash's hold starts over, as on a fresh open)
    return ZeD_WorldWindow.openObjectCard(pn or 0, back) == true
end

-- Open the card on an object that may be out of reach (the Animals tab lists
-- hutches, troughs and hooks across a zone): past the kind's leash, walk next
-- to sq first, then open (a one-tick action at the end of the walk).
ZeDOpenCardAction = ZeDOpenCardAction or ISBaseTimedAction:derive("ZeDOpenCardAction")
function ZeDOpenCardAction:isValid() return true end
function ZeDOpenCardAction:update() end
function ZeDOpenCardAction:start() end
function ZeDOpenCardAction:stop() ISBaseTimedAction.stop(self) end
function ZeDOpenCardAction:getDuration() return 1 end
function ZeDOpenCardAction:perform()
    local ok, err = pcall(OC.open, self.character, self.kind, self.obj)
    if not ok then print("[ZeD] ObjectCards: open after walk failed: " .. tostring(err)) end
    ISBaseTimedAction.perform(self)
end
function ZeDOpenCardAction:new(character, kind, obj)
    local o = ISBaseTimedAction.new(self, character)
    o.kind, o.obj = kind, obj
    o.maxTime = 1
    o.stopOnWalk, o.stopOnRun = false, false
    return o
end

function OC.openNear(player, kindId, obj, sq)
    local def = OC.kinds[kindId]
    if not (def and player and obj) then return false end
    if def.instead and def.instead(player, obj) then return true end   -- (a mod's own window: ObjectCardHook.lua)
    local leash = def.leash or OC.LEASH
    if call(player, "getVehicle") and not def.vehicleOk then return false end   -- (no walk from a seat: QA FL5, Nov 26 2026)
    if sq and (math.floor(player:getZ()) ~= sq:getZ() or OC.squareDist(player, sq) > leash - 0.5) then
        if luautils.walkAdj(player, sq) then
            ISTimedActionQueue.add(ZeDOpenCardAction:new(player, kindId, obj))
            return true
        end
        -- no way there: say no, so a hook hands the call back to the game's own handler rather than doing
        -- nothing (QA PW9 / FI9, Nov 26 2026)
        return false
    end
    return OC.open(player, kindId, obj)
end

-- (Nov 15 2026, pop-outs) A machine's face in a card (the generator, the propane grill, the laundry): a click on it
-- away from its controls pops the face out on its own (FacePop.lua), or puts it away when it shows. The kind stamps
-- this before its controls, so a control's zone, stamped after, takes its own clicks. Not a controller stop: the
-- header's button is (def.popOut, drawHeader).
function OC.faceZone(card, x, y, w, h, obj)
    if not (card and card.zone and obj) or card.Type ~= "ZeD_ObjectCard" then return end
    card:zone({ fid = "oc:face", x = x, y = y, w = w, h = h, body = true, nofocus = true,
        run = function(cc, p) if ZeD.FacePop and ZeD.FacePop.toggle then ZeD.FacePop.toggle(p, obj) end end })
end

-- Sprite icon for a world object (a hutch, a trough): the tile's own icon.
function OC.spriteIcon(obj)
    local spr = obj and call(obj, "getSprite")
    local name = spr and call(spr, "getName")
    local tex = name and getTexture(name)
    if not tex then return nil end
    return call(tex, "splitIcon") or tex
end

-- The 60ths of a second since o[atKey] was last stamped (and stamps it now): 1 on the first call,
-- as a frame was. Only differences of the clock are taken (it is past 2^31).
local function sixtieths(o, atKey, now)
    local last = o[atKey]
    o[atKey] = now
    if last and now >= last then return (now - last) * 0.06 end
    return 1
end

-- A count that ran: what it carries over the period, so the runs keep a beat (a late frame doesn't
-- stretch the next period); 0 when it was forced early or comes after a gap, as the count went back to 0.
local function beat(count, period)
    local over = count - period
    if over > 0 and over < period then return over end
    return 0
end

-- The browse scan's phase, per card (the open entry): its second scan comes 4 to 11 sixtieths
-- early, so the scan keeps off the card's data refresh (both start on the card's first frame) by
-- more than a frame, and cards opened together (split screen) don't scan together. Later scans keep
-- the whole second.
local function browsePhase(e)
    if not e._zedPhase then
        ZeD._throttleN = (ZeD._throttleN or 0) + 1
        local g = ZeD._throttleN * 0.6180339887
        e._zedPhase = 4 + math.floor((g - math.floor(g)) * 8)
    end
    return e._zedPhase
end

-- (Nov 15 2026, QA's beta 16 pass, p336: "put the tank in" from the grill's card walked a path that swung 6.5
-- tiles out and back, and the leash closed the card on the way.) What the card itself starts (a press on the card,
-- its pop-out, a key) holds the leash while those actions are queued (the walk, then the action); then the leash
-- applies as before (OC.tick). (QA PL3/OC5, Nov 26 2026: the hold was any action, so a walk the card never started
-- kept the laundry's card open 8 tiles off and the placement card at 6. OC.ownRun marks the actions a press adds
-- to the queue with the card's entry, and only those hold it.)

-- Run fn(a, b) for the card entry e (a zone's run, a key, a pop-out's control) and mark each action it adds to
-- player's queue as the card's own, for the leash's hold. e nil: just runs fn.
function OC.ownRun(e, player, fn, a, b)
    local TAQ = ISTimedActionQueue
    if not (e and player and TAQ and TAQ.getTimedActionQueue) then return fn(a, b) end
    local before = {}
    local okQ, q = pcall(TAQ.getTimedActionQueue, player)
    if okQ and q and type(q.queue) == "table" then
        for _, act in ipairs(q.queue) do before[act] = true end
    end
    local r = fn(a, b)
    okQ, q = pcall(TAQ.getTimedActionQueue, player)
    if okQ and q and type(q.queue) == "table" then
        for _, act in ipairs(q.queue) do
            if type(act) == "table" and not before[act] then act._zedCard = e; e._ownQ = true end
        end
    end
    return r
end

-- Per-frame upkeep for the open entry: validity, leash, data and browse list.
-- Returns false when the card should close.
function OC.tick(e, player)
    local def, t = e.def, e.t
    if not (t and def.valid(t)) then
        -- a kind that keeps going (farm plots) steps to the next one in reach
        if not def.keepOnLoss then OC.closeWhy = "the object is gone (valid false)"; return false end
        local ok, list = pcall(def.nearby, player)
        if not (ok and list) then return false end
        local live = {}
        for _, o in ipairs(list) do
            local vok, v = pcall(def.valid, o)
            if vok and v then live[#live + 1] = o end
        end
        if #live == 0 then return false end
        e.list = live
        e._browse = nil
        e.idx = math.max(1, math.min(e.idx or 1, #live))   -- (kept inside the list, so live[e.idx] is always there)
        e.t = live[e.idx]
        e.t._refreshT = OC.REFRESH
        e._browseT = 0
        t = e.t
    end
    if (player:getVehicle() and not def.vehicleOk) or player:isDead() then OC.closeWhy = "in a vehicle or dead"; return false end
    -- the leash applies to a card about a tile (a fluid card about your own
    -- bottles has none)
    local sq = t.sq
    local leash = def.leash or OC.LEASH
    -- (the hold: one of the card's own actions is still queued, OC.ownRun; the queue is read only once the card
    -- has queued something. Read in place, no helper and no closure: it runs every frame the card is open.)
    local held = false
    local TAQ = ISTimedActionQueue
    if e._ownQ and TAQ then
        local okQ, q = pcall(TAQ.getTimedActionQueue, player)
        if okQ and q ~= nil and type(q.queue) == "table" then
            for _, act in ipairs(q.queue) do
                if type(act) == "table" and act._zedCard == e then held = true; break end
            end
        end
        if not held then e._ownQ = nil end
    end
    e._held = held or nil
    if sq and not held then
        -- a kind that stands in for a game window keeps that window's rule (def.gameDist): the game's DistToProper
        -- from his square to the object's against its own limit, the placement window's 3 (QA PL3, Nov 26 2026: the
        -- old 3 + 0.5 from the square's middle left the card open at the game's 3.16)
        local far, dist = math.floor(player:getZ()) ~= sq:getZ(), nil
        -- a kind may read reach as the game's own window does in its own way (def.farFrom: the hutch's DistToProper
        -- from the entry square past 5; QA HU8, Nov 26 2026)
        if not far and def.farFrom then
            far = def.farFrom(t, player) == true
        elseif not far and def.gameDist then
            local psq = player:getCurrentSquare()
            dist = psq and psq:DistToProper(sq) or 999
            far = dist > leash
        elseif not far then
            dist = OC.squareDist(player, sq)
            far = dist > leash + 0.5
        end
        if far then
            OC.closeWhy = string.format("out of reach (leash): %.2f tiles of %s, player z %.3f, square z %d, player at %.2f,%.2f", dist or OC.squareDist(player, sq), tostring(leash), player:getZ(), sq:getZ(), player:getX(), player:getY())
            return false
        end
    end
    local now = getTimestampMs()
    t._refreshT = (t._refreshT or OC.REFRESH) + sixtieths(t, "_refreshAt", now) / (ZeD.Refresh and ZeD.Refresh.factor() or 1)
    -- (a refresh that failed before it had any data waits for its next beat, not the next frame: a card whose object
    -- cannot be read was read again on every frame, QA's hunt c16-S4, Dec 22 2026)
    if t._refreshT >= OC.REFRESH or (not t.d and not t._refreshBad) then
        t._refreshT = beat(t._refreshT, OC.REFRESH)
        local ok, err = pcall(def.refresh, t, player)
        t._refreshBad = (not ok) or nil
        if not ok then ZeD.logOnce("ObjectCards refresh " .. tostring(def.id), err) end
    end
    local got = nil   -- (a new list for the arrows)
    local firstScan = e._browseT == nil
    e._browseT = (e._browseT or OC.BROWSE_EVERY) + sixtieths(e, "_browseAt", now) / (ZeD.Refresh and ZeD.Refresh.factor() or 1)
    if e._browseT >= OC.BROWSE_EVERY or not e.list then
        e._browseT = firstScan and browsePhase(e) or beat(e._browseT, OC.BROWSE_EVERY)
        if e.list and def.browseLater and def.nearby then
            if not e._browse then e._browse = OC.browseStart(def, player) end
        else
            local ok, list = pcall(def.nearby or function() return { t } end, player)
            got = ok and list or { t }
        end
    end
    local job = e._browse
    if job then
        e._browse = nil
        if OC.browseStep(job) then got = job.list or { t } else e._browse = job end
    end
    if got then
        e.list = got
        e.idx = 1
        -- (the look makes a new table for each object: of a kind whose table holds an action under way, def.keepShown,
        -- the ones the card has shown stay, so the arrows there and back find the pour still running. QA's hunt
        -- c15-B3, Dec 22 2026)
        local seen = nil
        if def.keepShown then
            seen = e._seen or {}
            e._seen = seen
            seen[t.key] = t
        end
        for i, o in ipairs(got) do
            local kept = seen and seen[o.key]
            if kept and kept ~= o and kept.obj == o.obj then got[i] = kept end
            if o.key == t.key then e.idx = i end
        end
    end
    -- the kind's work is done and the card it came from waits: close, which takes the player back there (QA TG7)
    if t._returnNow and e.back then
        t._returnNow = nil
        OC.closeWhy = "done: back to the card it was opened from"
        return false
    end
    return true
end

-- Step to the previous / next object of the same kind in reach.
function OC.browse(e, dir)
    if not (e.list and #e.list > 1) then return end
    if e._seen then e._seen[e.t.key] = e.t end   -- (def.keepShown: stepped off before the next look)
    local n = #e.list
    -- (Kahlua's % keeps the sign of a negative number: add the count first)
    local i = ((e.idx or 1) - 1 + dir + n) % n + 1
    e.idx = i
    local from = e.t
    e.t = e.list[i]
    -- (the controller's way back to the button that opened the card goes along: the laundry's and the dishwasher's t.back)
    if from ~= e.t and from.back then e.t.back, from.back = from.back, nil end
    e.t._refreshT = OC.REFRESH
end

-- ============================================================================
-- DRAWING PIECES — shared by the kinds (all sizes in design units via T.px)
-- The window parts are the library's: push buttons, tags, section heads, fill
-- bars, the band and the NEEDS line (ZeD.Molecules / ZeD.Atoms). Only the
-- hardware below (plates, lamps, gauges, the padlock) is drawn here by hand.
-- ============================================================================
OC.ui = OC.ui or {}
local UI = OC.ui

local function col(c) return c.r, c.g, c.b end

-- ---------------------------------------------------------------------------
-- A picture of plain rects that holds still (a tiled wall, a floor, a wall's specks), worked out once and kept as the
-- list of its rects: hundreds of random numbers and clips a frame are left out, and the same rects go to the screen.
-- OC.keptArt gives the list for `paint` with these numbers (its art pixels depend on nothing else), OC.drawArt draws
-- it at an art origin and zoom. `keep` is the caller's own table: the last few sizes, one after the other (a card with
-- and without its scroll bar, two players' cards). (QA's hunt c14-S3, Dec 22 2026)
-- ---------------------------------------------------------------------------
local ART_KEPT = 8
local REC = {}   -- (stands in for the card while a picture is worked out)
function REC:drawRect(x, y, w, h, a, r, g, b)
    local l = self.list
    local n = #l
    l[n + 1], l[n + 2], l[n + 3], l[n + 4], l[n + 5], l[n + 6], l[n + 7], l[n + 8] = x, y, w, h, a, r, g, b
end
local REC_CV = { el = REC, ox = 0, oy = 0, k = 1 }   -- (P.canvas's shape, at one screen pixel an art pixel)

function OC.keptArt(keep, paint, a, b, c, d, e, f, g)
    for i = 1, #keep do
        local m = keep[i]
        if m.paint == paint and m.a == a and m.b == b and m.c == c and m.d == d and m.e == e and m.f == f and m.g == g then
            return m.list
        end
    end
    local list = {}
    REC.list = list
    paint(REC_CV, a, b, c, d, e, f, g)
    REC.list = nil
    local at = keep.at or 1
    keep[at] = { paint = paint, a = a, b = b, c = c, d = d, e = e, f = f, g = g, list = list }
    keep.at = at >= ART_KEPT and 1 or at + 1
    return list
end

function OC.drawArt(el, list, ox, oy, k)
    for i = 1, #list, 8 do
        el:drawRect(ox + list[i] * k, oy + list[i + 1] * k, list[i + 2] * k, list[i + 3] * k,
            list[i + 4], list[i + 5], list[i + 6], list[i + 7])
    end
end

-- ---------------------------------------------------------------------------
-- Surfaces. A strip drawn over the card's body (a section head, the band) must
-- not add its opacity to the body's (see-through): the body is drawn as its rect
-- minus last frame's strips, the way the window draws its own. The card keeps
-- that body as a surface of its own (card._srf, made in drawBackground), so a
-- strip is claimed for it with the library's ZeD.Surface.claim (which also cuts
-- the claim to the clip in force: a head half scrolled out leaves no hole);
-- UI.fill draws a strip and claims it. On any panel but the card these are
-- plain fills.
-- ---------------------------------------------------------------------------
function UI.claim(card, x, y, w, h)
    local sp = card and card._srf
    if not sp then return end
    ZeD.Surface.claim(sp, x, y, w, h)
end

function UI.fill(card, x, y, w, h, token)
    A.surfaceFill(card, x, y, w, h, token or "surf2")
    UI.claim(card, x, y, w, h)
end

-- the pointer is over this zone (the card finds it once a frame from last frame's zones)
function UI.hovered(card, fid) return fid ~= nil and card._hoverFid == fid end

-- ---------------------------------------------------------------------------
-- Buttons and tags
-- ---------------------------------------------------------------------------

-- The library's push button; returns its width. opts: w, h (default T.buttonH), primary, danger,
-- disabled, selected (the current choice of a few: the selected wash under the outline), hover (else
-- the card's hover, or a pointer test off the card), focus (mark opts) or focused (the old flag), help;
-- with fid also stamps the zone (run, body, help) so one call does both.
local _bo = {}
local _selFill = { r = 0, g = 0, b = 0, a = 0 }
local _selColors = { fill = _selFill }
function UI.button(card, x, y, label, opts)
    opts = opts or {}
    local T = ZeD.T
    local w = opts.w or M.buttonW(label)
    local h = opts.h or T.buttonH
    local variant = "default"
    if opts.danger then variant = "danger" elseif opts.primary then variant = "primary" end
    local o = _bo
    if opts.hover ~= nil then o.hover = opts.hover
    elseif opts.fid then o.hover = card._hoverFid == opts.fid
    else o.hover = A.mouseIn(card, x, y, w, h) end
    o.disabled = opts.disabled
    o.focus = opts.focus
    if o.focus == nil and opts.focused then o.focus = card._fmark or true end
    o.help, o.win, o.compact = nil, nil, nil
    local colors = nil
    if opts.selected then
        local ac = T.accent
        _selFill.r, _selFill.g, _selFill.b, _selFill.a = ac.r, ac.g, ac.b, T.selectionA
        colors = _selColors
    end
    M.drawButton(card, x, y, w, h, label, variant, false, colors, o)
    if opts.fid then
        card:zone({ fid = opts.fid, x = x, y = y, w = w, h = h, body = opts.body,
            run = (not opts.disabled) and opts.run or nil, help = opts.help })
    end
    return w
end

function UI.buttonW(label) return M.buttonW(label) end

-- The width of a tag for these words (with its square mark when it has a status).
function UI.tagW(text, hasMark)
    local T = ZeD.T
    local s = A.textCase(text)
    return ZeD.TM:MeasureStringX(T.fontF1, s) + T.px(10) + (hasMark and (T.px(6) + T.px(4)) or 0)
end

-- The one tag look: 16u, a 1u outline, sentence case; a status adds its square mark before the
-- word (a plain tag has none). Returns the width.
function UI.tag(card, x, y, text, status)
    if status == ZeD.T.textDim then status = nil end
    local w = M.drawTag(card, x, y, text, status)
    return w
end

-- Section head: "Light with ......... right" (20u strip, sentence case). A number on the right is the
-- head's count "(4)"; other words sit at the right in the dim colour.
function UI.section(card, x, y, w, label, right)
    local T, tm = ZeD.T, ZeD.TM
    local inset = T.px(8)
    local count = nil
    -- (a count is digits alone: the game reads "Conan" as not-a-number and any word ending in "inf" as endless, so an
    -- item's name was drawn as a count in brackets. QA's hunt c16-B5, Dec 22 2026)
    local n = right
    if type(right) == "string" then n = string.match(right, "^%d+$") and tonumber(right) end
    if type(n) == "number" then count = math.floor(n) end
    local h = M.drawSectionHeader(card, x + inset, y, w - inset, label, count, false, false, nil, true, inset, nil, true)
    if right and right ~= "" and not count then
        local f1 = T.fontF1
        A.drawTextRight(card, A.textCase(right), x + w - inset, y + math.floor((h - tm:getFontHeight(f1)) / 2), f1, T.textDim)
    end
    UI.claim(card, x, y, w, h)
    return h
end

-- Label + value line over a fill bar. zone = {lo, hi} percent band (the good range), drawn as an
-- outline on the strip. lockText = the skill level that reads the bar (a tag instead of a fill).
function UI.meter(card, x, y, w, label, value, dotC, pct, fillC, zone, lockText)
    local T, tm = ZeD.T, ZeD.TM
    local f1, f2 = T.fontF1, T.fontF2
    local lineH = math.max(tm:getFontHeight(f1), tm:getFontHeight(f2))
    local ac = T.accent
    card:drawText(A.textCase(label), x, y + math.floor((lineH - tm:getFontHeight(f1)) / 2), ac.r, ac.g, ac.b, 1, f1)
    local vw = tm:MeasureStringX(f2, value or "")
    local vx = x + w - vw
    card:drawText(value or "", vx, y + math.floor((lineH - tm:getFontHeight(f2)) / 2), T.text.r, T.text.g, T.text.b, T.text.a, f2)
    if dotC then A.drawStatusDot(card, vx - T.px(10), y + math.floor((lineH - T.px(6)) / 2), dotC, T.px(6)) end
    local by = y + lineH + T.px(4)
    local bh = T.fillBarH
    -- ten segments; the help line the meter's own reading ("Water 64%", or the word a low
    -- skill reads), none while the skill locks it
    -- QA's visual audit B7, Nov 20 2026: a lock tag was drawn over the bar's right end; locked, the bar stops
    -- short and the tag sits in the room after it.
    local barW = lockText and math.max(A.FILL_SEGS, w - UI.tagW(lockText) - T.px(6)) or w
    if A.drawSegFill(card, x, by, barW, bh, A.FILL_SEGS, lockText and 0 or A.fillSegsLit(math.max(0, math.min(100, pct or 0)) / 100),
            fillC or ac) and not lockText and value and value ~= "" then
        ZeD.Help.set(card, ZeD.tr("UI_ZeD_Bar_Help", A.textCase(label), value))
    end
    if lockText then
        local tw = UI.tagW(lockText)
        UI.tag(card, x + w - tw, by + math.floor((bh - T.px(16)) / 2), lockText)
    elseif zone then
        local zx = x + math.floor(w * zone[1] / 100)
        local zw = math.floor(w * (zone[2] - zone[1]) / 100)
        A.frame(card, zx, by, zw, bh, T.textHead, 1, T.line(2))
    end
    return lineH + T.px(4) + bh
end

-- Two-column "Label value" row (pass nil to leave a side empty).
-- one label and its value in a column cw wide: the label at the left, the value right-aligned after it; a value too
-- long for the room after its label is cut short, never drawn over the label
local function pairOne(card, px, y, h, cw, l, v)
    if not l then return end
    local T, tm = ZeD.T, ZeD.TM
    local ac = T.accent
    local lt = A.textCase(l)
    card:drawText(lt, px, y + math.floor((h - tm:getFontHeight(T.fontF1)) / 2), ac.r, ac.g, ac.b, 1, T.fontF1)
    if type(v) == "function" then
        v(px + cw, y, h)
    elseif v then
        local room = cw - tm:MeasureStringX(T.fontF1, lt) - T.px(8)
        A.drawTextRight(card, A.truncateText(v, T.fontF2, math.max(0, room)), px + cw, y + math.floor((h - tm:getFontHeight(T.fontF2)) / 2), T.fontF2, T.text)
    end
end

function UI.pair(card, x, y, w, l1, v1, l2, v2)
    local T = ZeD.T
    local h = T.px(20)
    local half = math.floor((w - T.px(16)) / 2)
    pairOne(card, x, y, h, half, l1, v1)
    pairOne(card, x + half + T.px(16), y, h, half, l2, v2)
    return h
end

-- one label and value across the whole width (a value too long to share a row with a second pair)
function UI.pairWide(card, x, y, w, l, v)
    local h = ZeD.T.px(20)
    pairOne(card, x, y, h, w, l, v)
    return h
end

-- List row: icon, name, right value (dim mono)
function UI.row(card, x, y, w, tex, name, value, valueC)
    local T, tm = ZeD.T, ZeD.TM
    local h = T.px(24)
    local isz = T.px(16)
    local iy = y + math.floor((h - isz) / 2)
    if tex then
        card:drawTextureScaledAspect(tex, x + T.px(2), iy, isz, isz, 1, 1, 1, 1)
    end
    local nx = tex and (x + T.px(2) + isz + T.px(8)) or (x + T.px(2))
    local vf = T.fontF3
    local vw = value and tm:MeasureStringX(vf, value) or 0
    local nstr = ZeD.CraftingCore and ZeD.CraftingCore.truncText(name or "", T.fontF2, x + w - vw - T.px(10) - nx) or (name or "")
    card:drawText(nstr, nx, y + math.floor((h - tm:getFontHeight(T.fontF2)) / 2), T.text.r, T.text.g, T.text.b, T.text.a, T.fontF2)
    if value then
        local vc = valueC or T.textDim
        A.drawTextRight(card, value, x + w - T.px(2), y + math.floor((h - tm:getFontHeight(vf)) / 2), vf, vc)
    end
    card:drawRect(x, y + h - T.px(1), w, T.px(1), T.border.a, col(T.border))
    return h
end

-- Pick row: icon, name, location, gain, tag, push button. Stamps a zone; returns height.
-- opts = { tex, name, where, gain, gainC (the square's colour; default positive), button, fid, run,
--          enabled, tag, tagC (the tag's status colour; textDim or nil = plain), help }
function UI.pick(card, x, y, w, opts)
    local T, tm = ZeD.T, ZeD.TM
    local h = math.max(T.px(26), T.buttonH)
    local isz = T.px(16)
    if opts.tex then card:drawTextureScaledAspect(opts.tex, x + T.px(2), y + math.floor((h - isz) / 2), isz, isz, 1, 1, 1, 1) end
    local label = opts.button or getText("UI_btn_add")
    local bw = M.buttonW(label)
    local bh = T.buttonH - T.px(4)
    local bx = x + w - bw - T.px(2)
    local by = y + math.floor((h - bh) / 2)
    local rx = bx - T.px(8)
    -- (a full kind drawn at the half card, the director's call OC4, Nov 26 2026: the where, then the tag, give way
    -- when the name would keep less than 40 units, else the where was drawn over the icon and the name vanished)
    local nx0 = x + T.px(2) + isz + T.px(8)
    local need = T.px(40)
    local whereW = opts.where and (tm:MeasureStringX(T.fontF1, opts.where) + T.px(10)) or 0
    local tagW = opts.tag and (UI.tagW(opts.tag, opts.tagC ~= nil and opts.tagC ~= T.textDim) + T.px(10)) or 0
    local gainW = opts.gain and (tm:MeasureStringX(T.fontF3, opts.gain) + T.px(20)) or 0
    local showWhere, showTag = opts.where ~= nil, opts.tag ~= nil
    if showWhere and rx - gainW - tagW - whereW - nx0 < need then showWhere = false end
    if showTag and rx - gainW - tagW - nx0 < need then showTag = false end
    if opts.gain then
        local gf = T.fontF3
        local gw = tm:MeasureStringX(gf, opts.gain)
        card:drawText(opts.gain, rx - gw, y + math.floor((h - tm:getFontHeight(gf)) / 2), T.text.r, T.text.g, T.text.b, T.text.a or 1, gf)
        A.drawStatusDot(card, rx - gw - T.px(10), y + math.floor((h - T.px(6)) / 2), opts.gainC or T.positive, T.px(6))
        rx = rx - gw - T.px(10) - T.px(10)
    end
    if showTag then
        local tc = (opts.tagC ~= T.textDim) and opts.tagC or nil
        local tw = UI.tagW(opts.tag, tc ~= nil)
        UI.tag(card, rx - tw, y + math.floor((h - T.px(16)) / 2), opts.tag, tc)
        rx = rx - tw - T.px(10)
    end
    if showWhere then
        local lf = T.fontF1
        local lw = tm:MeasureStringX(lf, opts.where)
        card:drawText(opts.where, rx - lw, y + math.floor((h - tm:getFontHeight(lf)) / 2), T.textDim.r, T.textDim.g, T.textDim.b, T.textDim.a or 1, lf)
        rx = rx - lw - T.px(10)
    end
    local nx = x + T.px(2) + isz + T.px(8)
    local nstr = ZeD.CraftingCore and ZeD.CraftingCore.truncText(opts.name or "", T.fontF2, rx - nx) or (opts.name or "")
    local nc = (opts.enabled == false) and T.textDim or T.text
    card:drawText(nstr, nx, y + math.floor((h - tm:getFontHeight(T.fontF2)) / 2), nc.r, nc.g, nc.b, nc.a or 1, T.fontF2)
    UI.button(card, bx, by, label, { w = bw, h = bh, disabled = opts.enabled == false, fid = opts.fid, body = true,
        run = opts.run, help = opts.help, focus = opts.fid and card.focusOf and card:focusOf(opts.fid) or nil })
    -- (no line under it: the button is nearly the row's height, so the line lay on its foot. Place 6,
    -- the director's pick, Dec 24 2026)
    return h
end

-- Wrapped paragraph; returns height.
function UI.para(card, x, y, w, text, c, font)
    local T, tm = ZeD.T, ZeD.TM
    font = font or T.fontF2
    c = c or T.text
    local lines = A.wrapText(text or "", font, w) or { text or "" }
    local lh = tm:getFontHeight(font) + T.px(2)
    for i, ln in ipairs(lines) do
        card:drawText(ln, x, y + (i - 1) * lh, c.r, c.g, c.b, c.a or 1, font)
    end
    return #lines * lh
end

-- A line of plain words with a status square before it ("Someone else is using the hook.").
-- markC nil: a hollow square. Returns height.
function UI.note(card, x, y, w, text, markC)
    local T, tm = ZeD.T, ZeD.TM
    local f2 = T.fontF2
    local sq = T.px(6)
    local fh = tm:getFontHeight(f2)
    local tx = x + sq + T.px(8)
    if markC then A.drawStatusDot(card, x, y + math.floor((fh - sq) / 2), markC, sq)
    else A.drawStatusHollow(card, x, y + math.floor((fh - sq) / 2), T.textDim, sq) end
    local lines = A.wrapText(text or "", f2, x + w - tx) or { text or "" }
    local lh = fh + T.px(2)
    for i, ln in ipairs(lines) do
        card:drawText(ln, tx, y + (i - 1) * lh, T.text.r, T.text.g, T.text.b, T.text.a or 1, f2)
    end
    return #lines * lh
end

-- A warning box (the generator's fumes, a trough outside any zone): surface 2, a 1u frame, a red
-- square mark and the words in F2.
function UI.warn(card, x, y, w, text)
    local T, tm = ZeD.T, ZeD.TM
    local pad = T.px(8)
    local f2 = T.fontF2
    local sq = T.px(6)
    local fh = tm:getFontHeight(f2)
    local tx = x + pad + sq + T.px(8)
    local lines = A.wrapText(text or "", f2, x + w - pad - tx) or { text or "" }
    local lh = fh + T.px(2)
    local h = #lines * lh + pad * 2 - T.px(2)
    UI.fill(card, x, y, w, h, "surf2")
    A.frame(card, x, y, w, h, T.borderS)
    A.drawStatusDot(card, x + pad, y + pad + math.floor((fh - sq) / 2), T.danger, sq)
    for i, ln in ipairs(lines) do
        card:drawText(ln, tx, y + pad + (i - 1) * lh, T.text.r, T.text.g, T.text.b, T.text.a or 1, f2)
    end
    return h
end

-- The NEEDS lines of the old paragraph: one library line per part (each already a sentence).
function UI.needs(card, x, y, w, parts)
    if not parts or #parts == 0 then return 0 end
    local T = ZeD.T
    local h = 0
    for _, p in ipairs(parts) do h = h + M.drawNeedsLine(card, x, y + h, w, p) + T.px(4) end
    return h
end

-- Cooking rows for a container (the item card's cooking reading), "on" = heat on.
function UI.cookRows(card, x, y, w, container, on)
    local T, tm = ZeD.T, ZeD.TM
    local items = container and call(container, "getItems")
    if not items or items:size() == 0 then return 0 end
    local h0 = y
    local rowH = math.max(T.px(28), T.buttonH)
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if it then
            local name = call(it, "getDisplayName") or "?"
            local tex = call(it, "getTex")
            local tag, mode, p, left = nil, nil, nil, nil
            if instanceof(it, "Food") and call(it, "isCookable") then
                local ct = call(it, "getCookingTime") or 0
                local toCook = call(it, "getMinutesToCook") or 0
                local toBurn = call(it, "getMinutesToBurn") or 0
                -- (punch list 224: by the food's own heat, the game's test; an oven on with no power or gas heats nothing)
                local hot = on and not call(it, "isFrozen") and (call(it, "getHeat") or 0) > 1.6
                -- the minutes left are game minutes at this food's measured rate (ZeD.CookClock), nil until
                -- one is measured: the row shows its percent then (QA K12, Nov 25 2026)
                local CC = ZeD.CookClock
                if call(it, "isBurnt") then
                    tag, mode, p = ZeD.tr("IGUI_invpanel_Burnt"), "dng", 1
                elseif call(it, "isCooked") or (toCook > 0 and ct >= toCook) then
                    if hot then
                        tag, mode = ZeD.tr("IGUI_invpanel_Burning"), "dng"
                        p = math.max(0, math.min(1, (ct - toCook) / math.max(1, toBurn - toCook)))
                    else
                        tag, mode = ZeD.tr("Tooltip_food_Cooked"), "pos"
                    end
                    -- (asked off the heat too: the clock then forgets the last heat's rate. Dec 22 2026)
                    left = CC and CC.minutesLeft(it, ct, toBurn, hot) or nil
                else
                    p = toCook > 0 and math.max(0, math.min(1, ct / toCook)) or 0
                    tag, mode = hot and ZeD.tr("IGUI_invpanel_Cooking") or ZeD.tr("UI_ZeD_ObjCard_TagRaw"), hot and "acc" or "dim"
                    left = CC and CC.minutesLeft(it, ct, toCook, hot) or nil
                end
            end
            local isz = T.px(16)
            if tex then card:drawTextureScaledAspect(tex, x + T.px(2), y + math.floor((rowH - isz) / 2), isz, isz, 1, 1, 1, 1) end
            local barW, pctW = T.px(110), T.px(40)
            local rx = x + w - T.px(2)
            local nx = x + T.px(2) + isz + T.px(8)
            -- the tag's mark carries the colour (burnt / burning red, cooked green, cooking accent); raw has none
            local mc = (mode == "dng") and T.danger or ((mode == "pos") and T.positive or ((mode == "acc") and T.accent or nil))
            local tagW = tag and (UI.tagW(tag, mc ~= nil) + T.px(6)) or 0
            local nstr = ZeD.CraftingCore.truncText(name, T.fontF2, math.max(T.px(30), rx - pctW - barW - T.px(16) - nx - tagW))
            card:drawText(nstr, nx, y + math.floor((rowH - tm:getFontHeight(T.fontF2)) / 2), T.text.r, T.text.g, T.text.b, T.text.a, T.fontF2)
            if tag then UI.tag(card, nx + tm:MeasureStringX(T.fontF2, nstr) + T.px(6), y + math.floor((rowH - T.px(16)) / 2), tag, mc) end
            if p then
                local bx = rx - pctW - barW
                local bh = A.fillBarCompactH()
                A.drawFillBar(card, bx, y + math.floor((rowH - bh) / 2), barW, p, false, mc or T.textDim, bh, name)   -- ("Steak 64%")
                local ptxt = left and ZeD.tr("UI_ZeD_ObjCard_MinLeft", left) or (mode == "pos" and ZeD.tr("UI_ZeD_ObjCard_Done") or (tostring(math.floor(p * 100 + 0.5)) .. "%"))
                A.drawTextRight(card, ptxt, rx, y + math.floor((rowH - tm:getFontHeight(T.fontF3)) / 2), T.fontF3, T.text)
            end
            card:drawRect(x, y + rowH - T.px(1), w, T.px(1), T.border.a, col(T.border))
            y = y + rowH
        end
    end
    return y - h0
end

-- ---------------------------------------------------------------------------
-- Hardware: 1993 control-panel parts (design inventory A22-A26, M41)
-- Faceplates, lamps, gauges, knobs and the padlock keep their printed looks: they
-- are real parts, not window chrome.
-- ---------------------------------------------------------------------------
local function hex(h)
    local n = tonumber(string.sub(h, 2), 16) or 0
    return { r = math.floor(n / 65536) / 255, g = (math.floor(n / 256) % 256) / 255, b = (n % 256) / 255, a = 1 }
end
UI.hex = hex
UI.HW = {
    plateTop = hex("#34363A"), plateBot = hex("#26282B"), edge = hex("#000000"), text = hex("#E6E2D6"),
    hazard = hex("#E3B52A"), hazardDark = hex("#1B1B1B"),
    lcdBg = hex("#0F1A10"), lcdEdge = hex("#4A4A40"), lcdOn = hex("#66EE66"), lcdDim = hex("#3A8A3A"),
    ledOff = hex("#222222"), ledRim = hex("#444444"), green = hex("#3EE26A"), amber = hex("#FFB02A"), red = hex("#FF4A2A"),
    needle = hex("#FF7A2A"), face = hex("#555555"), tick = hex("#999999"),
    rockerDark = hex("#151515"), rockerLit = hex("#3A3A3A"),
    knob = hex("#343434"), knobHi = hex("#6A6A6A"),
}

-- A radial run of small squares (needles, pointers), deg 0 = up.
function UI.run(card, cx, cy, deg, r0, r1, c, thick)
    local a = (deg - 90) * math.pi / 180
    local ca, sa = math.cos(a), math.sin(a)
    local t = math.max(1, thick)
    local r = r0
    while r <= r1 do
        card:drawRect(math.floor(cx + ca * r - t / 2), math.floor(cy + sa * r - t / 2), t, t, c.a or 1, c.r, c.g, c.b)
        r = r + 1
    end
end

-- A filled round part (a lamp, a knob, the padlock's arc), in scan lines on the hairline grid:
-- real hardware is round (the status marks are not, and do not come here). a overrides the alpha.
function UI.disc(card, cx, cy, r, c, a)
    local T = ZeD.T
    local u = T.hair
    r = math.max(u, r)
    local rowH = (r > T.px(40)) and 2 * u or u   -- the biggest discs step in rows two hairlines tall
    local alpha = a or 1
    local rr = r * r
    local top = math.floor(cy - r + 0.5)
    local rows = math.max(1, math.floor(r * 2 / rowH))
    for i = 0, rows - 1 do
        local dy = -r + (i + 0.5) * rowH
        local half = math.sqrt(math.max(0, rr - dy * dy))
        local x0 = math.floor(cx - half + 0.5)
        local x1 = math.floor(cx + half + 0.5)
        if x1 > x0 then card:drawRect(x0, top + i * rowH, x1 - x0, rowH, alpha, c.r, c.g, c.b) end
    end
end

-- Vertical-gradient plate with a hazard stripe and a brand line. Returns inner top.
function UI.plate(card, x, y, w, h, brand, serial, palette)
    local T, HW = ZeD.T, UI.HW
    local top, bot = (palette and palette.top) or HW.plateTop, (palette and palette.bot) or HW.plateBot
    local bands = 10
    for i = 0, bands - 1 do
        local f = i / (bands - 1)
        local y0 = y + math.floor(h * i / bands)
        local y1 = y + math.floor(h * (i + 1) / bands)
        card:drawRect(x, y0, w, y1 - y0, 1, top.r + (bot.r - top.r) * f, top.g + (bot.g - top.g) * f, top.b + (bot.b - top.b) * f)
    end
    if not (palette and palette.noStripe) then
        local sh = T.px(4)
        local seg = T.px(8)
        local i = 0
        local sx = x
        while sx < x + w do
            local c = (i % 2 == 0) and HW.hazard or HW.hazardDark
            card:drawRect(sx, y, math.min(seg, x + w - sx), sh, 1, c.r, c.g, c.b)
            sx = sx + seg
            i = i + 1
        end
    end
    card:drawRectBorder(x, y, w, h, 1, HW.edge.r, HW.edge.g, HW.edge.b)
    local f5 = T.fontF5
    local tc = HW.text
    if brand then card:drawText(brand, x + T.px(12), y + h - T.px(5) - ZeD.TM:getFontHeight(f5), tc.r, tc.g, tc.b, 0.75, f5) end
    if serial then A.drawTextRight(card, serial, x + w - T.px(12), y + h - T.px(5) - ZeD.TM:getFontHeight(f5), f5, { r = tc.r, g = tc.g, b = tc.b, a = 0.5 }) end
end

-- Needle gauge: E..F arc, low red zone, label under. (cx, cy) = pivot.
function UI.needle(card, cx, cy, r, frac, label, lowZone)
    local T, HW = ZeD.T, UI.HW
    for d = -60, 60, 2 do UI.run(card, cx, cy, d, r - T.px(1), r, HW.face, T.px(1)) end
    if lowZone then for d = -56, -42, 2 do UI.run(card, cx, cy, d, r - T.px(4), r - T.px(1), HW.red, T.px(2)) end end
    for _, d in ipairs({ -60, -30, 0, 30, 60 }) do UI.run(card, cx, cy, d, r - T.px(7), r - T.px(3), HW.tick, T.px(1)) end
    local f5 = T.fontF5
    card:drawText(ZeD.tr("UI_ZeD_ObjCard_GaugeE"), cx - r - T.px(2), cy - ZeD.TM:getFontHeight(f5) + T.px(2), HW.tick.r, HW.tick.g, HW.tick.b, 1, f5)
    A.drawTextRight(card, ZeD.tr("UI_ZeD_ObjCard_GaugeF"), cx + r + T.px(2), cy - ZeD.TM:getFontHeight(f5) + T.px(2), f5, HW.tick)
    UI.run(card, cx, cy, -60 + 120 * math.max(0, math.min(1, frac or 0)), 0, r - T.px(4), HW.needle, T.px(2))
    UI.disc(card, cx, cy, T.px(4), HW.ledRim)
    if label then
        local f1 = T.fontF1
        local lw = ZeD.TM:MeasureStringX(f1, label)
        card:drawText(label, cx - math.floor(lw / 2), cy + T.px(6), HW.text.r, HW.text.g, HW.text.b, 1, f1)
    end
end

-- Green LCD window: big digits + small unit. Returns width.
function UI.lcd(card, x, y, big, small, minW)
    local T, tm, HW = ZeD.T, ZeD.TM, UI.HW
    local bf, sf = T.fontF4, T.fontF1
    local bw, sw = tm:MeasureStringX(bf, big), small and tm:MeasureStringX(sf, small) or 0
    local w = math.max(minW or 0, bw + (small and (sw + T.px(8)) or 0) + T.px(16))
    local h = T.px(30)
    card:drawRect(x, y, w, h, 1, HW.lcdBg.r, HW.lcdBg.g, HW.lcdBg.b)
    card:drawRectBorder(x, y, w, h, 1, HW.lcdEdge.r, HW.lcdEdge.g, HW.lcdEdge.b)
    do local i = T.px(1); card:drawRectBorder(x + i, y + i, w - 2 * i, h - 2 * i, 1, HW.lcdEdge.r, HW.lcdEdge.g, HW.lcdEdge.b) end  -- (the LCD's second bezel line, inset by the scaled border)
    local tx = x + math.floor((w - bw - (small and (sw + T.px(8)) or 0)) / 2)
    card:drawText(big, tx, y + math.floor((h - tm:getFontHeight(bf)) / 2), HW.lcdOn.r, HW.lcdOn.g, HW.lcdOn.b, 1, bf)
    if small then
        card:drawText(small, tx + bw + T.px(8), y + math.floor((h - tm:getFontHeight(sf)) / 2) + T.px(1), HW.lcdDim.r, HW.lcdDim.g, HW.lcdDim.b, 1, sf)
    end
    return w
end

-- Indicator lamp with a label to its right.
function UI.led(card, x, y, c, on, label)
    local T, HW = ZeD.T, UI.HW
    local r = T.px(4)
    UI.disc(card, x + r, y + r, r + T.px(1), HW.ledRim)
    UI.disc(card, x + r, y + r, r, on and c or HW.ledOff)
    if label then
        local f1 = T.fontF1
        card:drawText(label, x + r * 2 + T.px(6), y + r - math.floor(ZeD.TM:getFontHeight(f1) / 2), HW.text.r, HW.text.g, HW.text.b, 1, f1)
    end
end

-- I / O rocker switch (hardware: it keeps its own lit cue). Returns nothing; caller stamps the zone.
function UI.rocker(card, x, y, w, h, on, focused, label)
    local T, HW, tm = ZeD.T, UI.HW, ZeD.TM
    card:drawRect(x - T.px(2), y - T.px(2), w + 2 * T.px(2), h + 2 * T.px(2), 1, 0.07, 0.07, 0.07)
    local half = math.floor(h / 2)
    local topC = on and HW.rockerLit or HW.rockerDark
    local botC = on and HW.rockerDark or HW.rockerLit
    card:drawRect(x, y, w, half, 1, topC.r, topC.g, topC.b)
    card:drawRect(x, y + half, w, h - half, 1, botC.r, botC.g, botC.b)
    local f1 = T.fontF1
    local function glyph(s, gy, lit)
        local gw = tm:MeasureStringX(f1, s)
        local c = lit and HW.text or { r = 0.53, g = 0.53, b = 0.53 }
        card:drawText(s, x + math.floor((w - gw) / 2), gy + math.floor((half - tm:getFontHeight(f1)) / 2), c.r, c.g, c.b, 1, f1)
    end
    glyph("I", y, on)
    glyph("O", y + half, not on)
    if focused then
        local ac = T.accent
        card:drawRect(x - T.px(2), y - T.px(2), w + 2 * T.px(2), h + 2 * T.px(2), 0.55, ac.r, ac.g, ac.b)
    end
    if label then
        local lw = tm:MeasureStringX(f1, label)
        card:drawText(label, x + math.floor((w - lw) / 2), y + h + T.px(5), HW.text.r, HW.text.g, HW.text.b, 1, f1)
    end
end

-- Round knob with a pointer (hardware: it keeps its own lit cue); frac 0..1 sweeps -135..+135 degrees.
function UI.knob(card, cx, cy, r, frac, focused, label)
    local T, HW, tm = ZeD.T, UI.HW, ZeD.TM
    if focused then UI.disc(card, cx, cy, r + T.px(4), T.accent, 0.55) end
    UI.disc(card, cx, cy, r + T.px(2), HW.edge)
    UI.disc(card, cx, cy, r, HW.knob)
    UI.disc(card, cx - r * 0.15, cy - r * 0.2, r * 0.6, HW.knobHi, 0.5)
    UI.run(card, cx, cy, -135 + 270 * math.max(0, math.min(1, frac or 0)), r * 0.15, r * 0.8, { r = 0.88, g = 0.88, b = 0.88 }, T.px(3))
    if label then
        local f1 = T.fontF1
        local lw = tm:MeasureStringX(f1, label)
        card:drawText(label, cx - math.floor(lw / 2), cy + r + T.px(6), HW.text.r, HW.text.g, HW.text.b, 1, f1)
    end
end

-- Free-size number (big readouts): distance-field heading face at px design units.
function UI.big(card, text, x, y, px, c)
    c = c or ZeD.T.text
    if ZeD.Text and ZeD.Text.draw and ZeD.Font and ZeD.Font.sdf then
        return ZeD.Text.draw(card, ZeD.Font.sdf.head, text, x, y, ZeD.Text.zoomPx(px), c.r, c.g, c.b, c.a or 1, "l")
    end
    card:drawText(text, x, y, c.r, c.g, c.b, c.a or 1, ZeD.T.fontF4)
    return ZeD.TM:MeasureStringX(ZeD.T.fontF4, text)
end

-- ============================================================================
-- ZeD_ObjectCard — the organism
-- ============================================================================
-- "or": a hot reload redefines the methods on the live class table
ZeD_ObjectCard = ZeD_ObjectCard or ISPanel:derive("ZeD_ObjectCard")

function ZeD_ObjectCard:new(x, y, w, h, playerNum)
    local o = ISPanel:new(x, y, w, h)
    setmetatable(o, self)
    self.__index = self
    o.playerNum = playerNum or 0
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o.entry = nil
    o._zones, o._lastZones = {}, {}
    o.scroll = ZeD_ScrollbarState:new()
    o._bodyH = 0
    return o
end

function ZeD_ObjectCard:setEntry(entry)
    -- the outgoing kind may tidy up (the placement card puts its gizmo away)
    local old = self.entry
    if old and old ~= entry and old.def and old.def.onClose then
        local ok, err = pcall(old.def.onClose, old.t, self)
        if not ok then print("[ZeD] ObjectCards: onClose failed: " .. tostring(err)) end
    end
    local CW = ZeD.CardWindows
    if CW and old ~= entry then CW.close(self) end
    self.entry = entry
    self._confirm = nil
    self._pendingFocus = nil
    self._followId = nil
    self._wantGrab = entry ~= nil   -- pick the opening focus once the verbs exist
    -- until then hold focus on the back button, so the last card's focused
    -- row never scrolls the new card on its first frame
    self._pendingFocus = entry and "oc:back" or nil
    self.scroll:setScrollPos(0)
    if entry and entry.t then entry.t._refreshT = OC.REFRESH end
end

function ZeD_ObjectCard:zone(z) self._zones[#self._zones + 1] = z end

function ZeD_ObjectCard:player() return getSpecificPlayer(self.playerNum) end

-- pn: the card's player (the card sits in that player's World window)
local function worldWin(pn)
    return ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn) or nil
end

-- Focused gamepad element id when focus sits in the card's ring zone, the World window
-- has the focus and the controller is the thing in use (a mouse press clears it).
local function focusedId(pn)
    local win = worldWin(pn)
    local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
    if not (win and Focus and Focus.isFocused and Focus.liveElement) then return nil end
    if not Focus.isFocused(win, "worldItemCard") then return nil end
    local fe = Focus.liveElement(win)
    return fe and fe.id or nil
end

-- The focus mark's options for this element, or nil when the controller is not on it
-- (ZeD.Focus.mark opts: the window and the zone the mark belongs to).
function ZeD_ObjectCard:focusOf(fid)
    if fid and self._fid == fid then return self._fmark end
    return nil
end

function ZeD_ObjectCard:close()
    -- a card opened from another card goes back to it (the close key, B, its work done; QA TG7, Nov 26 2026)
    local back = self.entry and self.entry.back
    if back and OC.backTo(self.playerNum, back) then
        if ZeD_WorldWindow then ZeD_WorldWindow._closeWhy = nil end
        return
    end
    if ZeD_WorldWindow and not ZeD_WorldWindow._closeWhy then ZeD_WorldWindow._closeWhy = "the card's close (close key, B or a verb)" end
    if ZeD_WorldWindow and ZeD_WorldWindow.closeObjectCard then ZeD_WorldWindow.closeObjectCard(self.playerNum) end
end

-- True while the question cf, asked on t, still names what the card's verb would act on now. The verb is found again
-- by its id in the refreshed list: gone, or with nothing to ask, the question is void; else its about must hold the
-- same things (the words then follow the level they name), and with no about its words must be the same.
-- (QA's bug hunt, c15-B1, Dec 22 2026: with "Empty the Water Bottle?" up, a click on the gas can's From put the can
-- on the left, and Yes emptied the can. The key is the card's, one for every pair of containers. Bound to the thing
-- rather than holding the mouse to the two buttons, as the thing also changes with no press here: dropped, emptied,
-- filled with something else, another carcass on the hook.)
local function askStands(cf, t)
    for _, v in ipairs(t.verbs or {}) do
        if v.id == cf.id then
            if not v.confirm then return false end
            local a, b = cf.about, v.about
            if not a then return v.confirm == cf.text end
            if not b or a[1] ~= b[1] or a[2] ~= b[2] then return false end
            cf.text = v.confirm
            return true
        end
    end
    return false
end

-- Run a verb: confirm first, or jump to a list, or act.
function ZeD_ObjectCard:press(v)
    if not v or v.enabled == false then return end
    local player = self:player()
    local e = self.entry
    if not (player and e) then return end
    if v.confirm then
        -- (QA FA4, Nov 26 2026: a farm card that stepped to the next plot kept the question up, and Yes dug up the
        -- neighbour. The question remembers the object it asked about and is good for that one only.)
        self._confirm = { text = v.confirm, yes = v.label, run = v.run, danger = v.danger and true or false, help = v.help,
            id = v.id, about = v.about, key = e.t and e.t.key }
        -- (Nov 16 2026) a question opens on Cancel (digging up a crop, taking a grill apart, emptying), so a second A cannot act
        self._pendingFocus = "oc:confirm:no"
        return
    end
    if v.jump then
        self._jumpTo = v.jump
        self._pendingFocus = v.jump
        self._followId = nil
        return
    end
    if v.run then
        local ok, err = pcall(v.run, player, e.t, self)
        if not ok then print("[ZeD] ObjectCards: verb " .. tostring(v.id) .. " failed: " .. tostring(err)) end
        e.t._refreshT = OC.REFRESH - 3
    end
end

local function inView(self, z)
    if not z.body then return true end
    return z.y + z.h > (self._viewY or 0) and z.y < (self._viewY or 0) + (self._viewH or 0)
end

-- The element under the pointer, from last frame's zones: its wash, and its words in the
-- window's help line. Off while the controller's mark shows, so a resting pointer never
-- paints a second highlight beside it.
function ZeD_ObjectCard:updateHover()
    self._hoverFid = nil
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.cuesVisible and F.cuesVisible() then return end
    if not self:pointerOver() then return end
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    local zones = self._lastZones
    for i = #zones, 1, -1 do
        local z = zones[i]
        if mx >= z.x and mx < z.x + z.w and my >= z.y and my < z.y + z.h and inView(self, z) then
            self._hoverFid = z.fid
            if z.help and ZeD.Help and ZeD.Help.set then ZeD.Help.set(self, z.help) end
            return
        end
    end
end

-- The card's body surface: its rect less the strips drawn over it last frame (UI.claim), so a
-- strip never stacks opacity on the body.
function ZeD_ObjectCard:drawBackground(w, h)
    local S = ZeD.Surface
    if not (S and S.beginFrame and S.drawBody) then
        local s1 = ZeD.T.surf1
        self:drawRect(0, 0, w, h, s1.a or 1, s1.r, s1.g, s1.b)
        return
    end
    local sp = self._srf
    if not sp then
        local card = self
        -- The card's body surface: it stands in for a window to ZeD.Surface (the body and
        -- the claims on it are in the card's own coordinates)
        sp = {
            isZeDWindow = true,
            getWidth = function() return card:getWidth() end,
            getHeight = function() return card:getHeight() end,
            getAbsoluteX = function() return card:getAbsoluteX() end,
            getAbsoluteY = function() return card:getAbsoluteY() end,
        }
        -- (the pieces go through the library's fill, so the window leaves those rects alone too)
        sp.drawRect = function(_, px, py, pw, ph) A.surfaceFill(card, px, py, pw, ph, "surf1") end
        self._srf = sp
    end
    S.beginFrame(sp)
    S.drawBody(sp, 0, 0, w, h, "surf1")
end

-- a kind's own header call: a throw drops that piece, logged once, rather than every frame
local function kindCall(e, f, ...)
    if not f then return nil end
    local ok, a, b, c = pcall(f, ...)
    if ok then return a, b, c end
    ZeD.logOnce("ObjectCards header " .. tostring(e.def and e.def.id), a)
    return nil
end

-- the arrows of the browse buttons: a left and a right triangle
local function triGlyph(left)
    return function(p, x, y, s, c)
        local t = math.max(ZeD.T.px(6), math.floor(s * 0.6))
        local f = left and A.drawTriangleLeft or A.drawTriangleRight
        f(p, x + math.floor((s - t) / 2), y + math.floor((s - t) / 2), t, c)
    end
end
local GLYPH_PREV, GLYPH_NEXT = triGlyph(true), triGlyph(false)

-- the mark of a state tag: the status colour (a plain tag has none), or the mark colour a kind gives
local function tagMark(c, markC)
    local s = markC or c
    if s == nil or s == ZeD.T.textDim then return nil end
    return s
end

-- (Name first, QA Nov 23 2026: the laundry's half card read "Wh..."; the director's rule, as the inventory headings'
-- InventoryRenderer.headFit) How far the header's right-hand buttons give way so the name keeps its room. Returns
-- the level, the first that fits the whole name: 0 all shown; 1 the full-view key goes (the face still pops out
-- from a click on the face, a click on the machine in the world, A at the machine, or its info row: FacePop.lua);
-- 2 the "n / m" count goes too (the arrows stay). When even level 2 cuts the name, it stays at 2 unless that leaves
-- less than three letters and the dots; then 3: the arrows go too (walking to the next one still opens its card).
-- w: the card's width; cx: where the name starts; hasPop / browse: the buttons this card has; countW: the count's
-- width; pillW: the state tag's width with its gap (0: none). Measures only.
function ZeD_ObjectCard:headFit(w, cx, name, hasPop, browse, countW, pillW)
    local T, tm = ZeD.T, ZeD.TM
    local nf, bsz = T.fontF4, T.buttonH
    local nameW = tm:MeasureStringX(nf, name)
    -- (the tag and its gap beside the name; a narrow card's tag moves to its own row when the name needs the room:
    -- drawHeader's pillBelow)
    local tagW = (pillW > 0 and w >= T.px(300)) and (pillW + T.px(10)) or 0
    -- (the last level that changes anything: no arrows, no count to drop; no key, nothing at level 1)
    local top = browse and 2 or (hasPop and 1 or 0)
    local room2 = 0
    for lvl = 0, top do
        local r = w - T.px(8) - cx - tagW
        if hasPop and lvl < 1 then r = r - bsz - T.px(10) end              -- (the full-view key and its gap)
        if browse then
            r = r - bsz * 2 - T.px(6) - T.px(10)                           -- (the two arrows, their gaps)
            if lvl < 2 then r = r - countW - T.px(6) end                   -- (the count between them)
        end
        if nameW <= r then return lvl end
        room2 = r
    end
    -- (the floor: three letters and the dots, or the whole name when it is shorter)
    local floorW = math.min(nameW, tm:MeasureStringX(nf, string.sub(name, 1, 3) .. "..."))
    if browse and room2 < floorW then return 3 end
    return top
end

-- The header (37u, a structure line under): the back key, the thing's icon, its name and state
-- tag, and on the right the browse buttons when more of the same kind are in reach. The buttons give way to the
-- name (headFit); a button that gives way is not drawn and stamps no zone, so it has no click and no pad stop.
function ZeD_ObjectCard:drawHeader(e, hh, win)
    local T, tm = ZeD.T, ZeD.TM
    local def, t = e.def, e.t
    local w = self:getWidth()
    local hv = self._hoverFid
    local bsz = T.buttonH
    local by = math.floor((hh - bsz) / 2)
    local bx = T.px(8)
    -- the close key's X, as the item card's
    M.drawCloseKey(self, bx, by, bsz, { hover = hv == "oc:back", focus = self:focusOf("oc:back"), win = win })
    self:zone({ fid = "oc:back", x = bx, y = by, w = bsz, h = bsz, run = function() self:close() end,
        help = ZeD.tr("UI_ZeD_Card_HelpClose") })
    local cx = bx + bsz + T.px(6)
    local isz = T.px(22)
    local iy = math.floor((hh - isz) / 2)
    A.frame(self, cx, iy, isz, isz, T.borderS)
    local icon = kindCall(e, def.icon, t)
    if icon and t.iconBack then   -- (a dark picture's own ground: a track's prints)
        local bc, hl = t.iconBack, T.hair
        self:drawRect(cx + hl, iy + hl, isz - 2 * hl, isz - 2 * hl, bc.a, bc.r, bc.g, bc.b)
    end
    if icon then self:drawTextureScaledAspect(icon, cx + T.px(2), iy + T.px(2), isz - 2 * T.px(2), isz - 2 * T.px(2), 1, 1, 1, 1)
    else
        -- (a card about a person, not a thing: ZeD's own pixel icon in the frame)
        local px = def.pxIcon and kindCall(e, def.pxIcon, t)
        if px then A.drawPxIcon(self, px, cx + T.px(2), iy + T.px(2), isz - 2 * T.px(2)) end
    end
    cx = cx + isz + T.px(8)
    local rightX = w - T.px(8)
    -- (Nov 15 2026, pop-outs) a machine's face pops out on its own: the button the radio tab has (expand, or contract
    -- while it shows). (Nov 15 2026, punch list 248, the director: in the header's top right corner, right of the
    -- browse arrows, so the controller always has a stop at the top of a face, as the radio tab and the craft tab's
    -- stations have). It is the first to give way to the name (headFit).
    -- (the name, its tag and the browse count first: headFit weighs them against the buttons)
    local f3 = T.fontF3
    local pillTxt, pillC, pillMark = kindCall(e, def.pill, t)
    local mark = pillTxt and tagMark(pillC, pillMark) or nil
    local pillW = pillTxt and (UI.tagW(pillTxt, mark ~= nil) + T.px(8)) or 0
    local nf = T.fontF4
    local name = tostring(kindCall(e, def.title, t) or "?")
    local hasPop = (def.popOut and kindCall(e, def.popOut, t) and t.obj) and true or false
    local browse = (e.list and #e.list > 1) and true or false
    local txt = browse and (tostring(e.idx or 1) .. " / " .. tostring(#e.list)) or ""
    local tw = browse and tm:MeasureStringX(f3, txt) or 0
    local fit = self:headFit(w, cx, name, hasPop, browse, tw, pillW)
    self._headFit = fit   -- (for the sims and QA: 0 all shown, 1 no full-view key, 2 no count, 3 no arrows)
    if hasPop and fit < 1 then
        local TF = ZeD.TwoWayFull
        local open = TF and TF.showingObj and TF.showingObj(self.playerNum, t.obj) or false
        local popX = rightX - bsz
        local hint = ZeD.tr(open and "UI_ZeD_Radio_CloseFullView" or "UI_ZeD_Radio_FullView")
        M.drawIconButton(self, popX, by, bsz, open and "contract" or "expand", { hover = hv == "oc:pop", focus = self:focusOf("oc:pop"),
            hint = hint, id = "oc:pop", win = win })
        local obj = t.obj
        self:zone({ fid = "oc:pop", x = popX, y = by, w = bsz, h = bsz, help = hint,
            run = function(cc, p) if ZeD.FacePop and ZeD.FacePop.toggle then ZeD.FacePop.toggle(p, obj) end end })
        rightX = popX - T.px(10)
    end
    -- browse (right, left of the pop-out button)
    if browse and fit < 3 then
        local nextX = rightX - bsz
        M.drawIconButton(self, nextX, by, bsz, GLYPH_NEXT, { hover = hv == "oc:next", focus = self:focusOf("oc:next"),
            hint = ZeD.tr("UI_ZeD_ObjCard_Next"), id = "oc:next", win = win })
        self:zone({ fid = "oc:next", x = nextX, y = by, w = bsz, h = bsz, help = ZeD.tr("UI_ZeD_ObjCard_HelpNext"),
            run = function() OC.browse(e, 1); self._confirm = nil; self.scroll:setScrollPos(0) end })
        -- (the count "n / m" between the arrows, unless it gave way to the name: then the arrows sit side by side)
        local prevX = nextX - T.px(6) - bsz
        if fit < 2 then
            local tx = nextX - T.px(6) - tw
            self:drawText(txt, tx, by + math.floor((bsz - tm:getFontHeight(f3)) / 2), T.textDim.r, T.textDim.g, T.textDim.b, T.textDim.a or 1, f3)
            prevX = tx - T.px(6) - bsz
        end
        M.drawIconButton(self, prevX, by, bsz, GLYPH_PREV, { hover = hv == "oc:prev", focus = self:focusOf("oc:prev"),
            hint = ZeD.tr("UI_ZeD_ObjCard_Prev"), id = "oc:prev", win = win })
        self:zone({ fid = "oc:prev", x = prevX, y = by, w = bsz, h = bsz, help = ZeD.tr("UI_ZeD_ObjCard_HelpPrev"),
            run = function() OC.browse(e, -1); self._confirm = nil; self.scroll:setScrollPos(0) end })
        rightX = prevX - T.px(10)
    end
    -- (the tag's room and its gap; with no tag the name runs to the buttons' own gap: QA Nov 23 2026)
    local nameRoom = rightX - cx - (pillTxt and (pillW + T.px(10)) or 0)
    -- A narrow card (the half card, 220) with no room for the whole name beside the tag:
    -- the tag goes to a row of its own under the header (prerender draws it), and the name takes the
    -- whole row. A full card never does this, so its header is unchanged.
    local pillBelow = false
    if pillTxt and w < T.px(300) and tm:MeasureStringX(nf, tostring(name)) > nameRoom then
        pillBelow = true
        nameRoom = rightX - cx
    end
    local nstr = ZeD.CraftingCore.truncText(name, nf, math.max(T.px(40), nameRoom))
    local th = T.textHead
    self:drawText(nstr, cx, math.floor((hh - tm:getFontHeight(nf)) / 2), th.r, th.g, th.b, th.a or 1, nf)
    if pillTxt and not pillBelow then
        M.drawTag(self, cx + tm:MeasureStringX(nf, nstr) + T.px(8), math.floor((hh - T.px(16)) / 2), pillTxt, mark)
    end
    A.drawDividerH(self, 0, hh - T.hair, w, true)
    -- (the tag's words and mark when it moved under the header, for prerender to draw; else nothing)
    if pillBelow then return pillTxt, mark end
    return nil
end

-- The state tag on its own row under a narrow card's header (see drawHeader), cut with "..." to the
-- card's width. Returns the y under the row, where the verbs start.
function ZeD_ObjectCard:drawPillRow(y, txt, mark)
    local T, tm = ZeD.T, ZeD.TM
    local w = self:getWidth()
    local padX = T.px(8)
    local s = A.textCase(txt)
    -- (the tag's own padding and mark: its whole width less its words)
    local extra = UI.tagW(s, mark ~= nil) - tm:MeasureStringX(T.fontF1, s)
    s = A.truncateText(s, T.fontF1, w - padX * 2 - extra)
    local ty = y + T.px(6)
    M.drawTag(self, padX, ty, s, mark)
    return ty + T.px(16)
end

-- the verbs in the order the band at the foot reads them, left to right: the one that starts a
-- question first, then the rest, the primary one last, at the right where a band's default sits.
-- A primary verb that can't run keeps its place, greyed, so the default spot never moves
-- (Hermit, Nov 26 2026: the object cards' verbs go to the band at the foot, as the Mechanics tab's do).
local function inOrder(list)
    local first, mid, last = {}, {}, {}
    for _, v in ipairs(list) do
        if v.primary then last[#last + 1] = v
        elseif v.danger then first[#first + 1] = v
        else mid[#mid + 1] = v end
    end
    for _, v in ipairs(mid) do first[#first + 1] = v end
    for _, v in ipairs(last) do first[#first + 1] = v end
    return first
end

-- The verbs for the thing: which show (hidden actions per the ZeD setup), where the controller lands,
-- and under the name only what they need: a greyed verb's NEEDS line, or the one folded row that
-- opens to the hidden ones. The push buttons themselves are drawn in the band at the foot
-- (drawVerbBand). Returns the y under.
function ZeD_ObjectCard:drawVerbs(e, y, win)
    local T = ZeD.T
    local DS = ZeD.Disclose
    local def, t = e.def, e.t
    local w = self:getWidth()
    local verbs = t.verbs or {}
    for _, v in ipairs(verbs) do v.canDo = v.enabled ~= false end
    local setting = DS.setting()
    local shown, hidden = DS.split(verbs, setting)
    shown = inOrder(shown)
    self._shown = shown
    -- where a D-pad move into the card lands: the primary verb, else the first that can run
    local mainFid
    for i, v in ipairs(shown) do
        if v.primary and v.enabled ~= false then mainFid = "oc:verb:" .. tostring(v.id or i); break end
    end
    if not mainFid then
        for i, v in ipairs(shown) do
            if v.enabled ~= false then mainFid = "oc:verb:" .. tostring(v.id or i); break end
        end
    end
    self._mainFid = mainFid
    local greyed = false
    if setting == "all" then
        for _, v in ipairs(shown) do if not v.canDo then greyed = true; break end end
    end
    if #hidden == 0 and not greyed then return y end

    local padX = T.px(8)
    local hv = self._hoverFid
    local cy = y + T.px(6)
    -- Show all: one NEEDS line for each greyed verb
    if greyed then
        for _, v in ipairs(shown) do
            if not v.canDo then cy = cy + M.drawNeedsLine(self, padX, cy, w - 2 * padX, DS.needsLine(v)) + T.px(4) end
        end
    end
    -- Folded: one quiet row after the verbs; open, the hidden verbs greyed with their NEEDS lines
    if #hidden > 0 then
        local key = "oc:" .. tostring(def.id)
        for i, v in ipairs(hidden) do
            local hf = "oc:hv:" .. tostring(v.id or i)
            v.hover, v.focus = hv == hf, self:focusOf(hf)
        end
        local mh, rowRect, vrects = M.drawMoreRow(self, padX, cy, w - 2 * padX, hidden, key,
            { hover = hv == "oc:more", focus = self:focusOf("oc:more"), inset = T.px(2), win = win })
        if rowRect then
            self:zone({ fid = "oc:more", x = rowRect.x, y = rowRect.y, w = rowRect.w, h = rowRect.h,
                run = function() DS.toggle(key) end, help = ZeD.tr("UI_ZeD_ObjCard_HelpMore") })
        end
        for i, r in pairs(vrects) do
            local v = hidden[i]
            self:zone({ fid = "oc:hv:" .. tostring(v.id or i), x = r.x, y = r.y, w = r.w, h = r.h, help = DS.needsLine(v) })
        end
        cy = cy + mh + T.px(2)
    end
    cy = cy + T.px(4)
    A.drawDividerH(self, 0, cy, w, false)
    return cy + T.hair
end

-- A half card's foot line that will not fit the band (at 220 the padlock card once cut
-- "Lock the container? It shuts to everyone." to a word): its words wrapped into a strip above
-- the band instead. Only half cards do this, so a full card's foot is unchanged. The room is reckoned
-- as M.drawBand reckons it: the edges, the band's buttons and their gaps, and the dot before the words.
-- Returns the wrapped lines, or nil when the line fits the band.
local NO_LABELS = {}   -- (a state line's band: no buttons)
-- A half card: a kind marked half, or a full kind drawn at the half card where the drawer is held in (the World
-- window's held-in rule, the director's call OC4, Nov 26 2026). Under 300 units, as drawHeader reckons a narrow card.
local function narrowCard(def, w)
    return (def and def.half) or w < ZeD.T.px(300)
end
local function footLines(self, w, text, labels)
    if not (text and text ~= "") then return nil end
    local T = ZeD.T
    local f2 = T.fontF2
    local edge, gap, dotW = T.px(8), T.px(8), T.px(12)
    local room = w - edge * 2 - dotW
    for _, l in ipairs(labels) do room = room - M.buttonW(l) - gap end
    if ZeD.TM:MeasureStringX(f2, text) <= room then return nil end
    -- (kept between frames: the same words at the same width in the same font wrap the same way. The font
    -- and the measure epoch, which moves when the text size, UI scale or language changes, are part of the
    -- key, so a switch of text size while the card is open wraps them again; while the fonts are still
    -- loading there is no epoch, and the words are wrapped fresh each frame)
    local X = ZeD.Text
    local ep = X and X.measureEpoch and X.measureEpoch() or nil
    local c = self._footWrap
    if c and ep ~= nil and c.ep == ep and c.text == text and c.w == w and c.font == f2 then return c.lines end
    local lines = A.wrapText(text, f2, w - edge * 2 - dotW)
    self._footWrap = { text = text, w = w, font = f2, ep = ep, lines = lines }
    return lines
end
-- The strip's height for these lines.
local function footStripH(lines)
    local T = ZeD.T
    -- (whole pixels: a font's height is a fraction, and the game drops it from a rect's place and its height apart,
    -- so a row between the strip and the band under it went unpainted and the world showed through: 312, QA)
    return math.ceil(#lines * (ZeD.TM:getFontHeight(T.fontF2) + T.px(2)) + T.px(12))
end
-- Draw the strip: the band's own fill and line, the dot, then the lines.
local function drawFootStrip(self, fy, w, lines, dotC)
    local T, tm = ZeD.T, ZeD.TM
    local f2 = T.fontF2
    local h = footStripH(lines)
    A.surfaceFill(self, 0, fy, w, h, "surf2")
    A.drawDividerH(self, 0, fy, w, true)
    local edge, sq = T.px(8), T.px(6)
    local ty = fy + T.px(6)
    if dotC then A.drawStatusDot(self, edge, ty + math.floor((tm:getFontHeight(f2) - sq) / 2), dotC, sq) end
    local tc = T.text
    for _, ln in ipairs(lines) do
        self:drawText(A.truncateText(ln, f2, w - edge * 2 - T.px(12)), edge + T.px(12), ty, tc.r, tc.g, tc.b, tc.a or 1, f2)
        ty = ty + tm:getFontHeight(f2) + T.px(2)
    end
    return h
end

-- The band of a kind's own actions (def.foot): its check at the left, its buttons at the right (the
-- main one last), each a controller stop pinned with the band (foot = true). A run gets the card's
-- player, the target and the card, and the card refreshes right after, as after a verb.
local function footRun(self, e, run)
    return function()
        local p = self:player()
        if not (p and run) then return end
        local ok, err = pcall(run, p, e.t, self)
        if not ok then print("[ZeD] ObjectCards: foot action failed: " .. tostring(err)) end
        if e.t then e.t._refreshT = OC.REFRESH - 3 end
    end
end
local function drawOwnFoot(self, e, foot, fy, w, win)
    local hv = self._hoverFid
    local spec = { win = win, status = nil, buttons = {}, check = nil }
    if foot.status and foot.status.text then spec.status = { text = foot.status.text, color = foot.status.c } end
    local c = foot.check
    if c then
        local fid = "oc:foot:" .. tostring(c.id or "check")
        spec.check = { label = c.label, on = c.on and true or false, disabled = c.disabled, help = c.help,
            hover = hv == fid, focus = self:focusOf(fid), id = fid }
    end
    for i, b in ipairs(foot.buttons or {}) do
        local fid = "oc:foot:" .. tostring(b.id or i)
        spec.buttons[i] = { label = b.label, variant = b.variant, disabled = b.disabled, help = b.help,
            hover = hv == fid, focus = self:focusOf(fid), id = fid }
    end
    local _, rects = M.drawBand(self, 0, fy, w, spec)
    if c and rects.check then
        local r = rects.check
        self:zone({ fid = r.id, x = r.x, y = r.y, w = r.w, h = r.h, foot = true, help = c.help,
            run = (not c.disabled) and footRun(self, e, c.run) or nil })
    end
    for i, b in ipairs(foot.buttons or {}) do
        local r = rects.buttons[i]
        if r then
            self:zone({ fid = r.id, x = r.x, y = r.y, w = r.w, h = r.h, foot = true, help = b.help,
                primary = b.primary or nil, run = (not b.disabled) and footRun(self, e, b.run) or nil })
        end
    end
end

-- The verbs' rows in the band at the foot, top row first: as many as fit on a row, packed from the
-- right so the primary verb ends the bottom row; a card too narrow for them all (the half card, 220,
-- or long words in some languages) gets a second row above. A button wider than the whole row is cut
-- to it, its words ending in "..."; the help line still names the verb. Each item: { v, fid, label, bw }.
local function verbRows(self, w)
    local T = ZeD.T
    local shown = self._shown or {}
    if #shown == 0 then return nil end
    local edge, gap = T.px(8), T.px(8)   -- (M.drawBand's own edge and gap)
    local room = w - 2 * edge
    local rows, row, used = {}, {}, 0
    for i = #shown, 1, -1 do
        local v = shown[i]
        local label = v.label or ""
        local bw = M.buttonW(label)
        if bw > room then
            bw = room
            label = A.truncateText(ZeD.btnCase(label), T.fontF3, bw - T.sp.buttonPadX * 2)
        end
        if #row > 0 and used + gap + bw > room then
            table.insert(rows, 1, row)
            row, used = {}, 0
        end
        table.insert(row, 1, { v = v, fid = "oc:verb:" .. tostring(v.id or i), label = label, bw = bw })
        used = used + ((#row > 1) and gap or 0) + bw
    end
    table.insert(rows, 1, row)
    return rows
end

-- the bottom row's labels, for the room a state line has beside them (footLines)
local function rowLabels(row)
    local out = {}
    for i, b in ipairs(row) do out[i] = b.label end
    return out
end

-- Draw the verbs' band at fy: the state line's strip over it when its words don't fit beside the
-- buttons, then the rows. Each verb is a controller stop pinned with the band (foot = true).
function ZeD_ObjectCard:drawVerbBand(rows, fy, w, status, lines, win)
    local T = ZeD.T
    local hv = self._hoverFid
    local by = fy
    if lines then by = by + drawFootStrip(self, by, w, lines, status and status.c) end
    for ri, row in ipairs(rows) do
        local last = ri == #rows
        local spec = { win = win, buttons = {}, noLine = (by > fy) or nil }
        if last and status and status.text and not lines then spec.status = { text = status.text, color = status.c } end
        for j, b in ipairs(row) do
            local v = b.v
            local can = v.enabled ~= false
            spec.buttons[j] = { label = b.label, w = b.bw, id = b.fid, help = v.help, disabled = not can,
                variant = (v.primary and can and "primary") or (v.danger and "danger") or nil,
                hover = hv == b.fid, focus = self:focusOf(b.fid) }
        end
        local _, rects = M.drawBand(self, 0, by, w, spec)
        for j, b in ipairs(row) do
            local r = rects.buttons[j]
            if r then
                local vv = b.v
                self:zone({ fid = b.fid, x = r.x, y = r.y, w = r.w, h = r.h, foot = true, verb = true,
                    primary = (b.fid == self._mainFid) or nil, help = vv.help, run = function() self:press(vv) end })
            end
        end
        by = by + M.bandH()
    end
end

-- The card's upkeep (OC.tick), closing it when the tick says so. False when it closed.
-- (a card kind's own calls run every frame: a throw closes the card or drops that piece,
-- logged once, rather than repeating each frame)
function ZeD_ObjectCard:keep(e, player)
    local okT, alive = pcall(OC.tick, e, player)
    if not okT then ZeD.logOnce("ObjectCards tick " .. tostring(e.def and e.def.id), alive) end
    if not (okT and alive) then
        if ZeD_WorldWindow then ZeD_WorldWindow._closeWhy = "card tick: " .. tostring(okT and OC.closeWhy or alive) end
        OC.closeWhy = nil
        self:close()
        return false
    end
    return true
end

function ZeD_ObjectCard:prerender()
    local e = self.entry
    if not e then return end
    local player = self:player()
    if not player then return end
    self._drawnAt = getTimestampMs()   -- (the upkeep off the draw leaves a drawn card to this, OC.upkeep)
    if not self:keep(e, player) then return end
    local T, tm = ZeD.T, ZeD.TM
    local w, h = self:getWidth(), self:getHeight()
    self._lastZones = self._zones
    self._zones = {}
    self._fid = focusedId(self.playerNum)
    local win = worldWin(self.playerNum)
    local fm = self._fmark
    if not fm then fm = {}; self._fmark = fm end
    fm.win, fm.zone = win, "worldItemCard"
    self:updateHover()
    local def, t = e.def, e.t
    local CW = ZeD.CardWindows
    if CW then CW.frame(self, def, t, player) end
    -- (QA FA4, Nov 26 2026) the card now shows another object than the one the question asked about: the question
    -- goes without acting
    if self._confirm and self._confirm.key ~= (t and t.key) then
        self._confirm = nil
        self._pendingFocus = "oc:back"
    elseif self._confirm and not askStands(self._confirm, t) then   -- (the same card, another thing: c15-B1)
        self._confirm = nil
        self._pendingFocus = "oc:back"
    end

    self:drawBackground(w, h)
    local hh = T.stripH   -- row 1, the shared strip
    local pillTxt, pillMark = self:drawHeader(e, hh, win)
    local verbsY = hh
    -- (a narrow card's state tag that did not fit beside the name: its own row, then the verbs)
    if pillTxt then verbsY = self:drawPillRow(hh, pillTxt, pillMark) end
    local y = self:drawVerbs(e, verbsY, win)
    if self._wantGrab and t.verbs then
        -- the controller lands where the kind asks, else on the primary verb,
        -- else on the first live one
        -- (a kind's own pick that fails is no pick: the draw goes on. QA's hunt c16-S2, Dec 22 2026)
        local okF, pick = true, nil
        if def.openFocus then okF, pick = pcall(def.openFocus, t) end
        self._pendingFocus = okF and pick or self._mainFid or "oc:back"
        self._wantGrab = nil
    end

    -- BODY (one scrolling unit); the band at the foot holds a question, else the kind's own band, else the verbs with the
    -- kind's state line, else the state line alone
    local footH, status = 0, nil
    local foot = nil     -- (def.foot's band: the card's own actions)
    local fLines = nil   -- (a half card's foot words, wrapped into a strip when the band cannot hold them)
    local vRows = nil    -- (the verbs' rows in the band at the foot)
    local cf = self._confirm
    if cf then
        footH = M.bandH()
        -- (the question band's two buttons: Cancel, then the verb's own word)
        if narrowCard(def, w) then fLines = footLines(self, w, cf.text, { ZeD.tr("UI_Cancel"), cf.yes }) end
        if fLines then footH = footH + footStripH(fLines) end
    elseif def.foot then
        -- the card's own actions in the band (the trade's Seal offer, Cancel and Accept deal)
        local fok, fs = pcall(def.foot, t, player, self)
        if fok and fs then
            foot = fs
            footH = M.bandH()
        elseif not fok then
            ZeD.logOnce("ObjectCards foot " .. tostring(def.id), fs)
        end
    else
        local st = nil
        if def.status then
            local sok, s = pcall(def.status, t)
            if sok and s and s.text then st = s end
        end
        vRows = verbRows(self, w)
        if vRows then
            -- the verbs' band (a row more when they don't fit one), the state line at its left; words too long
            -- for the room beside the buttons go in a strip over the band, at either width
            status = st
            footH = #vRows * M.bandH()
            if st then fLines = footLines(self, w, st.text, rowLabels(vRows[#vRows])) end
            if fLines then footH = footH + footStripH(fLines) end
        elseif st then
            status = st
            footH = M.bandH()
            if narrowCard(def, w) then fLines = footLines(self, w, st.text, NO_LABELS) end
            -- (a state line has no buttons, so the strip stands in for the band)
            if fLines then footH = footStripH(fLines) end
        end
    end
    local viewY, viewH = y, h - y - footH
    self._viewY, self._viewH = viewY, viewH
    local scroll = self.scroll
    local totalH = self._bodyH or 0
    local needs = totalH > viewH
    scroll.visible = needs
    local sbw = T.sp.scrollbarW
    scroll.width, scroll.arrowH = sbw, sbw
    local bw = needs and (w - sbw) or w
    local off = 0
    if needs then
        scroll.x, scroll.y, scroll.height = w - sbw, viewY, viewH
        scroll:setBarSize(viewH / totalH)
        off = math.floor(scroll.scrollPos * (totalH - viewH))
    end
    self._off = off
    self._span = needs and (totalH - viewH) or 0   -- (how far the body scrolls in all: buildFocusables)
    if not needs then
        scroll:setScrollPos(0)
    end
    self:setStencilRect(0, viewY, bw, viewH)
    local pad = T.px(10)
    -- a machine plate's room: the body's width without the scrollbar, so the face picked and its zoom never flip
    -- with it (the plates fill the card; a face up to it overhangs the body by at most half the
    -- scrollbar's width each side, inside the margins)
    self._plateRoom = w - pad * 2
    local ok, bodyH = pcall(def.body, self, pad, viewY + T.px(8) - off, bw - pad * 2, t, player)
    if not ok then
        ZeD.logOnce("ObjectCards body " .. tostring(def.id), bodyH)
        bodyH = 0
    end
    bodyH = bodyH or 0
    -- (guarded as the body is: an error here left the card's clip set, over all that draws after it. c16-S2)
    if CW then
        local okW, hW = pcall(CW.draw, self, pad, viewY + T.px(8) - off + bodyH, bw - pad * 2, T, UI)
        if okW then bodyH = bodyH + (hW or 0) else ZeD.logOnce("ObjectCards CardWindows", hW) end
    end
    self._bodyH = bodyH + T.px(18)
    self:clearStencilRect()
    if needs then scroll:draw(self) end

    -- jump / follow focus inside the body
    local target = self._jumpTo or self._fid
    if target and needs and target ~= self._followId then
        -- (Nov 16 2026, punch list 257: the topmost stop is the card's top: a stop in the fixed header over the body
        -- (the pop-out button) or the body's highest one scrolls the body to the very top, the art over it with it)
        local topY
        for _, z in ipairs(self._zones) do
            if z.fid and z.body and not z.nofocus and (not topY or z.y < topY) then topY = z.y end
        end
        for _, z in ipairs(self._zones) do
            if z.fid == target and not z.body and z.y + (z.h or 0) <= viewY + 1 then
                if off > 0 then scroll:setScrollPos(0) end
                self._followId = target
                break
            end
            if z.fid == target and z.body then
                local span = math.max(1, totalH - viewH)
                local cy = z.y - viewY + off
                local newOff = off
                if topY and z.y <= topY + 1 and cy + z.h <= viewH - T.px(8) then newOff = 0
                elseif cy < off + T.px(8) then newOff = cy - T.px(8)
                elseif cy + z.h > off + viewH - T.px(8) then newOff = cy + z.h - viewH + T.px(8) end
                newOff = math.max(0, math.min(span, newOff))
                if newOff ~= off then scroll:setScrollPos(newOff / span) end
                self._followId = target
                break
            end
        end
    end
    self._jumpTo = nil

    -- the band at the foot: the question before the act that asks one, else the kind's own band, the verbs or the state line
    local fy = h - footH
    if cf then
        UI.claim(self, 0, fy, w, footH)
        -- (a half card's long question: its words in the strip, red-marked as the band marks a question, and
        -- the band under it with the buttons alone; "" draws no words there, and noLine leaves out the band's
        -- top line so the strip and the band read as one question band under the strip's one line)
        local qy = fy
        if fLines then qy = fy + drawFootStrip(self, fy, w, fLines, T.danger) end
        local _, cr, vr = M.drawQuestionBand(self, 0, qy, w, fLines and "" or cf.text, cf.yes, { danger = cf.danger, win = win,
            noLine = fLines and true or nil,
            cancelFocus = self:focusOf("oc:confirm:no"), verbFocus = self:focusOf("oc:confirm:yes"), verbHelp = cf.help,
            cancelHelp = ZeD.tr("UI_ZeD_ObjCard_HelpCancel") })
        self:zone({ fid = "oc:confirm:no", x = cr.x, y = cr.y, w = cr.w, h = cr.h, foot = true,
            run = function() self._confirm = nil end })
        self:zone({ fid = "oc:confirm:yes", x = vr.x, y = vr.y, w = vr.w, h = vr.h, foot = true,
            run = function()
                self._confirm = nil
                local p = self:player()
                -- (QA FA4: checked again at the press, so Yes never acts on an object it did not ask about)
                local tNow = e.t
                local same = tNow ~= nil and tNow.key == cf.key
                if same and def.valid then
                    local vok, v = pcall(def.valid, tNow)
                    same = vok and v and true or false
                end
                -- (c15-B1, Dec 22 2026: the card read again first, as its verbs can be a refresh old)
                if p and same then same = pcall(e.def.refresh, tNow, p) and askStands(cf, tNow) end
                if p and cf.run and same then
                    local ok2, err = pcall(cf.run, p, e.t, self)
                    if not ok2 then print("[ZeD] ObjectCards: confirm failed: " .. tostring(err)) end
                    e.t._refreshT = OC.REFRESH - 3
                end
            end })
    elseif foot then
        UI.claim(self, 0, fy, w, footH)
        drawOwnFoot(self, e, foot, fy, w, win)
    elseif vRows then
        UI.claim(self, 0, fy, w, footH)
        self:drawVerbBand(vRows, fy, w, status, fLines, win)
    elseif status then
        UI.claim(self, 0, fy, w, footH)
        if fLines then
            drawFootStrip(self, fy, w, fLines, status.c)
        else
            M.drawBand(self, 0, fy, w, { status = { text = status.text, color = status.c }, win = win })
        end
    end
end

-- The drawer's edge toward the inventory, over everything: a structure line meeting the title bar
-- above and the help line below.
function ZeD_ObjectCard:render()
    self:_pointer()   -- (every frame drawn: update() runs only every 100 ms)
    if not self.entry then return end
    A.drawDividerV(self, 0, 0, self:getHeight(), true)
end

-- Zone under a panel-local point (topmost first), or nil.
function ZeD_ObjectCard:zoneAt(x, y)
    local zones = self._zones
    for i = #zones, 1, -1 do
        local z = zones[i]
        if x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h and inView(self, z) then return z end
    end
    return nil
end

-- Mouse: nested drawer children don't get reliable mouse events, so clicks
-- are hit-tested here from the raw mouse state and fire on release over the
-- zone that was pressed (the item card's pattern). Polled on every frame drawn
-- (render): the engine runs update() only every 100 ms (42.22), and a click
-- between two updates was missed.
function ZeD_ObjectCard:update()
    ISPanel.update(self)
end

function ZeD_ObjectCard:_pointer()
    -- (a tap shorter than one drawn frame still counts, as on the item card: performance mode draws only 20 or 30 times
    -- a second. QA's hunt c16-B3, Dec 22 2026)
    local held = isMouseButtonDown(0)
    local D = ZeD.Input and ZeD.Input.Detector
    local down = held
    if D and D.leftDown then down = D.leftDown(self, "_tapSeen") end
    if not (self.entry and self:getIsVisible()) then
        self._wasDown, self._pressFid, self._sbDrag = down, nil, false
        return
    end
    local mx = getMouseX() - self:getAbsoluteX()
    local my = getMouseY() - self:getAbsoluteY()
    local inside = mx >= 0 and my >= 0 and mx < self:getWidth() and my < self:getHeight()
    -- (a menu, a prompt or another window over the card has the pointer: its click is not the card's too. QA's hunt
    -- c16-B1, Dec 22 2026)
    local was = self._covered   -- (something lay over the card at the last look)
    self._covered = nil
    if inside then
        local win = worldWin(self.playerNum)
        -- (nor under the pause's glass, which is the window's own child: QA's animals2-4)
        if win and (not win:pointerOn() or (ZeD.PausedLook and ZeD.PausedLook.on() == true)) then inside = false; self._covered = true end
    end
    -- (a tap already over when it is seen was the menu's, if one lay here till now: the menu went with it)
    if down and not self._wasDown and inside and (held or not was) then
        -- (on the bar as drawn: its strip reaches past the header's and the foot's last button. c16-B2, Dec 22 2026)
        if self.scroll:hitY(mx, my) then
            self.scroll:handleMouseDown(my - self.scroll.y)
            self._sbDrag = true
        else
            local z = self:zoneAt(mx, my)
            self._pressFid = z and z.fid or nil
        end
    end
    if self._sbDrag then
        if down then
            if self.scroll.dragging then self.scroll:handleMouseMove(my - self.scroll.y) end
        else
            self.scroll:handleMouseUp()
            self._sbDrag = false
        end
    end
    if down and self._pressFid then
        -- a zone with drag (a slider) follows the mouse while it is held
        for _, z in ipairs(self._zones) do
            if z.fid == self._pressFid then
                if z.drag then z.drag(self, mx, my) end
                break
            end
        end
    end
    local pressed = self._wasDown and not down and self._pressFid or nil
    -- (the press is over before its button runs: a button that failed was pressed again on every frame after, with an
    -- error in the log each time. QA's hunt c15-S1, Dec 22 2026)
    if not down then self._pressFid = nil end
    self._wasDown = down
    if pressed then
        local z = inside and self:zoneAt(mx, my)
        if z and z.fid == pressed then self:runZone(z) end
    end
end

-- A zone's button, by the mouse or the controller (the card's own: what it queues holds the leash, OC.ownRun).
-- One that fails says so in the log once and leaves the card working.
function ZeD_ObjectCard:runZone(z)
    if not z.run then return end
    local p = self:player()
    local ok, err = pcall(OC.ownRun, self.entry, p, z.run, self, p)
    if not ok then ZeD.logOnce("ObjectCards button " .. tostring(z.fid), err) end
end

-- Consume clicks so they never reach the tab or the world underneath.
function ZeD_ObjectCard:onMouseDown(x, y) return self.entry ~= nil end
function ZeD_ObjectCard:onMouseUp(x, y) return self.entry ~= nil end

function ZeD_ObjectCard:onMouseWheel(del)
    -- a zone with wheel (a dial) takes the wheel while the pointer is on it
    local z = self:zoneAt(getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY())
    if z and z.wheel then z.wheel(del); return true end
    if self.scroll.visible then self.scroll:handleMouseWheel(del) end
    return true
end

-- Pointer over the card (raw mouse state; nested children miss hover events)
function ZeD_ObjectCard:pointerOver()
    if not (self.entry and self:getIsVisible()) then return false end
    local mx, my = getMouseX() - self:getAbsoluteX(), getMouseY() - self:getAbsoluteY()
    if not (mx >= 0 and my >= 0 and mx < self:getWidth() and my < self:getHeight()) then return false end
    local win = worldWin(self.playerNum)
    return (not win or win:pointerOn()) and not (ZeD.PausedLook and ZeD.PausedLook.on() == true)   -- (under another window or a menu: not on the card. c16-B1)
end

-- Keys for the open card: the World window passes key presses here while a
-- card that reads keys is up and the pointer is over it. pn: whose window passed the key (nil: the first player's).
function OC.cardTakesKey(key, pn)
    local card = ZeD_WorldWindow and ZeD_WorldWindow.getObjectCard and ZeD_WorldWindow.getObjectCard(pn)
    local e = card and card.entry
    if not (e and e.def.onKey and card:pointerOver()) then return false end
    local ok, took = pcall(e.def.onKey, e.t, key, card, false)
    return ok and took == true
end
function OC.cardKey(key, pn)
    local card = ZeD_WorldWindow and ZeD_WorldWindow.getObjectCard and ZeD_WorldWindow.getObjectCard(pn)
    local e = card and card.entry
    if not (e and e.def.onKey and card:pointerOver()) then return end
    local ok, err = pcall(OC.ownRun, e, card:player(), function() return e.def.onKey(e.t, key, card, true) end)
    if not ok then print("[ZeD] ObjectCards: key failed: " .. tostring(err)) end
end

-- (QA PL1/OC2, Nov 26 2026) The upkeep off the draw: a card in a rolled-up or hidden window draws nothing, so
-- its prerender never ran the leash, valid() or the placement's end, and the card stayed open past its leash with
-- the game's placement on. A few times a second, each open card not drawn lately gets its tick here.
-- (every tick: a walk at fast-forward crosses more than a tile in 250 ms, and the placement card was still open at
-- the game's 4.00 past its 3; the tick's refresh and browse keep their own pace, so this costs the leash alone.
-- QA PL3 second pass, Nov 26 2026)
OC.UPKEEP_MS = 0
OC.UNDRAWN_MS = 100   -- (not drawn for this long: the window is rolled up or hidden)
function OC.upkeep()
    local now = getTimestampMs()
    if now - (OC._upkeepAt or 0) < OC.UPKEEP_MS then return end
    OC._upkeepAt = now
    if not (ZeD_WorldWindow and ZeD_WorldWindow.getObjectCard) then return end
    for pn = 0, 3 do
        local card = ZeD_WorldWindow.getObjectCard(pn)
        local e = card and card.entry
        if e and now - (card._drawnAt or 0) > OC.UNDRAWN_MS then   -- (a drawn card ticks in its own prerender)
            local player = getSpecificPlayer(pn)
            if player then card:keep(e, player) end
        end
    end
end
if Events and Events.OnTick then
    -- (a hot reload swaps the hook rather than adding a second)
    if OC._upkeepHook then Events.OnTick.Remove(OC._upkeepHook) end
    OC._upkeepHook = function() OC.upkeep() end
    Events.OnTick.Add(OC._upkeepHook)
end

-- The World window asks for key events once a card that reads keys opens
-- (UIManager offers keys only to top-level elements). Chains any handlers
-- the window already has. pn: the card's player (nil: the first player's).
function OC.armKeys(pn)
    local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn)
    if not win or win._ocKeysArmed then return end
    win._ocKeysArmed = true
    local prevPress, prevConsumed = win.onKeyPress, win.isKeyConsumed
    win.onKeyPress = function(self, key)
        OC.cardKey(key, self.playerNum)
        if prevPress then return prevPress(self, key) end
    end
    win.isKeyConsumed = function(self, key)
        if OC.cardTakesKey(key, self.playerNum) then return true end
        if prevConsumed then return prevConsumed(self, key) end
        return false
    end
    win:setWantKeyEvents(true)
end

-- Gamepad elements (panel-local; the card sits at 0,0 in the drawer overlay).
-- A runs the zone; B cancels a confirmation or closes the card; up / down in
-- a long card scroll-follows through the body.
-- (QA's F2, Dec 24 2026: the foot's stops stood where the screen shows them and the body's where the whole body has
-- them, so a long list ran on under the foot: Down from a campfire's 4th fuel was Add Fuel, and Down again the 5th.)
-- With the controller in the list the foot comes after all of the body. With it in the foot every stop is where the
-- screen shows it, and the rows still under the foot count as over the body's top: Up goes to the last row on show,
-- Down never back into the list.
function ZeD_ObjectCard:buildFocusables(win)
    local out = {}
    if not self.entry then return out end
    local card = self
    local confirming = self._confirm ~= nil
    local off, span = self._off or 0, self._span or 0
    local viewBottom = (self._viewY or 0) + (self._viewH or 0)
    local inFoot = false
    local Fo = ZeD.Input and ZeD.Input.Focus
    if span > 0 and not self._pendingFocus and Fo and Fo.getFocusedZone then
        local rz, el = Fo.getFocusedZone(win), Fo.getFocusedElement(win)
        inFoot = rz ~= nil and rz.zone == "worldItemCard" and el ~= nil and type(el.zone) == "table" and el.zone.foot == true
    end
    for _, z in ipairs(self._zones) do
        if z.fid and not z.nofocus and (not confirming or z.foot) then
            local zz = z
            -- body elements sit at their unscrolled place, so up / down walks
            -- the card top to bottom; scroll-follow brings the focused one in
            local y = z.y
            if inFoot then
                -- (turned round, so the first of them is the nearest: with none on show Up went to the list's last row)
                if z.body and y + (z.h or 0) * 0.5 >= viewBottom then y = viewBottom + (self._viewY or 0) - y - (z.h or 0) end
            elseif z.body then y = y + off
            elseif z.foot then y = y + span end
            out[#out + 1] = {
                x = z.x, y = y, w = z.w, h = z.h, id = z.fid, zone = z,
                isPrimary = z.primary,   -- (where a move into the card lands)
                -- (up from the foot into the list: Down goes on through the list then, not back the way he came, which
                -- shut the rows under the fold off. QA's F2, its second read, Dec 24 2026)
                onFocus = function(w, el) if inFoot and zz.body then w._navLast = nil end end,
                onActivate = function(w, el) card:runZone(zz) end,
                onCancel = function(w, el)
                    -- (QA MD4, Nov 26 2026) a kind's own B first (the medic card shuts the game's treatment menu
                    -- it put up, and the card stays): def.onCancel(t, card) true spends the B
                    local ce = card.entry
                    if ce and ce.def and ce.def.onCancel then
                        local okC, took = pcall(ce.def.onCancel, ce.t, card)
                        if okC and took then return true end
                    end
                    if card._confirm then card._confirm = nil else card:close() end
                end,
                onDpadDir = zz.dpad and function(w, el, dir)
                    if zz.dpad(dir) then return nil end
                    return false
                end or nil,
                promptB = confirming and getText("UI_Cancel") or ZeD.tr("UI_ZeD_ObjCard_CloseCard"),
            }
            local F = ZeD.Input and ZeD.Input.Focus
            if zz.knob and F and F.knobStop then
                F.knobStop(out[#out], function(w, el, d) zz.knob(d) end, {
                    holder = function() return card end,
                    canTurn = zz.canTurn and function() return zz.canTurn() end or nil })
            end
        end
    end
    return out
end

function ZeD_ObjectCard:focusKey()
    local e = self.entry
    if not e then return "none" end
    return tostring(e.t and e.t.key) .. "/" .. tostring(#self._zones) .. "/" .. tostring(self._confirm ~= nil)
        .. "/" .. tostring(self.scroll.scrollPos)
end

print("[ZeD] ObjectCards: object card loaded")
return OC
