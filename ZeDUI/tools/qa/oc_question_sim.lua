-- ZeDUI/tools/qa/oc_question_sim.lua  (Dec 22 2026, Build; QA's bug hunt, c15-B1)
-- An object card's question ("Empty the Water Bottle? ...") acts only on what it named. Loads the real ObjectCards.lua
-- and the real ObjectCardFluid, Trough, Hook, Lock, Farm and Fire files, opens each card, draws it (prerender and
-- render) and presses with the mouse the way the game does (button down on one frame, up on the next).
--   FLUID   the question up: From on another row, Into on another row, then Yes; the bottle dropped, emptied, filled with
--           something else, drunk from; two bottles of the same name; the rain collector swapped by the game, gone,
--           walked away from; each also in the last instant before Yes, with no card refresh between
--   OTHERS  trough, butcher hook, padlock, farm plot and campfire: the thing changed under the question, and the
--           question left alone (Yes still acts; a level that moves is followed, not a reason to drop the question)
-- Run from the repo root:  lua51 ZeDUI/tools/qa/oc_question_sim.lua
-- The old code: put the card files as they were (git show <rev>:<file>) in a folder laid out like 42/media/lua/client/ZeD/
-- and name it in ZEDSIM_CARDS (with the last slash); it fails there.
-- It prints FAIL lines and a last line "oc_question_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]oc_question_sim%.lua$", "")
if ROOT == "" then ROOT = "./" end
local Z = os.getenv("ZEDSIM_CARDS") or (ROOT .. "42/media/lua/client/ZeD/")
local checks, failed = 0, 0
local out = print
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; out("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local realPrint = print
local function noop() end
local function jlist(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end

-- ---------------------------------------------------------------------------
-- the engine
-- ---------------------------------------------------------------------------
local NOW, MX, MY, DOWN = 100000, -1, -1, false
function getTimestampMs() return NOW end
function getMouseX() return MX end
function getMouseY() return MY end
function isMouseButtonDown() return DOWN end
function require() end
function getText(k, a) return a and (k .. ":" .. tostring(a)) or k end
function getTextOrNull() return nil end
function getTexture() return nil end
function getDebug() return false end
function getGameTime() return { getMonth = function() return 0 end } end
function instanceof(o, c) return type(o) == "table" and o._is == c end
Events = { OnTick = { Add = noop, Remove = noop } }
SandboxVars, Perks, HaloTextHelper = {}, { Butchering = 1 }, nil
ItemTag = setmetatable({}, { __index = function(_, k) return k end })
CharacterStat = { ENDURANCE = 1 }
Keyboard = { KEY_BACK = 14 }

local function class(base)
    local c = setmetatable({}, { __index = base })
    c.__index = c
    function c.derive(self) return class(self) end
    return c
end
ISPanel = class()
function ISPanel:new(x, y, w, h) return { x = x, y = y, width = w, height = h } end
function ISPanel:getWidth() return self.width end
function ISPanel:getHeight() return self.height end
function ISPanel:getAbsoluteX() return self.x end
function ISPanel:getAbsoluteY() return self.y end
function ISPanel:getIsVisible() return true end
for _, m in ipairs({ "drawRect", "drawRectBorder", "drawText", "drawTextureScaled", "drawTextureScaledAspect", "setStencilRect",
    "clearStencilRect", "update" }) do ISPanel[m] = noop end
ISBaseTimedAction = class()
function ISBaseTimedAction.new(self) return setmetatable({}, self) end

-- the action queue: the game's, as far as the cards read it; done() ends all of it
local Q = { queue = {} }
function Q:removeFromQueue(a) for i, v in ipairs(self.queue) do if v == a then table.remove(self.queue, i); return end end end
ISTimedActionQueue = { getTimedActionQueue = function() return Q end, add = function(a) Q.queue[#Q.queue + 1] = a end,
    clear = function() Q.queue = {} end }
local function act(kind) return { new = function(_, p, ...) return { Type = kind, args = { ... }, forceCancel = noop } end } end
local function queued(kind)
    local out = {}
    for _, a in ipairs(Q.queue) do if a.Type == kind then out[#out + 1] = a end end
    return out
end

-- ---------------------------------------------------------------------------
-- the world: the player, squares, liquids
-- ---------------------------------------------------------------------------
local P = { x = 100.5, y = 100.5, items = {}, _is = "IsoPlayer" }
function P:getX() return self.x end
function P:getY() return self.y end
function P:getZ() return 0 end
function P:getPlayerNum() return 0 end
function P:isDead() return false end
function P:getVehicle() return nil end
function P:getCurrentSquare() return nil end
function P:hasFullInventory() return false end
function P:getPrimaryHandItem() return nil end
function P:getSecondaryHandItem() return nil end
function P:getPerkLevel() return 0 end
function P:getStats() return { get = function() return 1 end } end
local INV = { getItems = function() return jlist(P.items) end, FindAndReturn = function() return P.combo end,
    FindAll = function() return jlist({}) end, getAllType = function() return jlist({}) end,
    getFirstTypeRecurse = function() return nil end, getFirstTagRecurse = function() return nil end,
    getFirstTypeEvalRecurse = function() return nil end, getFirstTagEvalRecurse = function() return nil end,
    getAllEvalRecurse = function(_, fn)
        local out = {}
        for _, it in ipairs(P.items) do if fn(it) then out[#out + 1] = it end end
        return jlist(out)
    end }
function P:getInventory() return INV end
function getSpecificPlayer(n) return n == 0 and P or nil end
function getPlayer() return P end

local function square(x, y)
    local s = { objs = {} }
    function s:getX() return x end
    function s:getY() return y end
    function s:getZ() return 0 end
    function s:getObjects() return jlist(self.objs) end
    return s
end
local function liquid(name)
    return { getTranslatedName = function() return name end, getColor = function() return nil end,
        getFluidType = function() return name end, isPoisonous = function() return false end }
end
local WATER, GAS = liquid("Water"), liquid("Gas")
Fluid = { getAllFluids = function() return jlist({ WATER, GAS }) end }
local function newFC(owner, liq, amt, cap)
    local fc = { liq = liq, amt = amt, cap = cap, _is = "FluidContainer" }
    function fc:getOwner() return owner end
    function fc:getAmount() return self.amt end
    function fc:getCapacity() return self.cap end
    function fc:isEmpty() return self.amt <= 0 end
    function fc:isHiddenAmount() return false end
    function fc:getColor() return nil end
    function fc:getPrimaryFluid() return self.liq end
    function fc:isPureFluid(f) return f == self.liq end
    function fc:isPoisonous() return false end
    function fc:canPlayerEmpty() return true end
    function fc:getSpecificFluidAmount(f) return f == self.liq and self.amt or 0 end
    function fc:getTranslatedContainerName() return owner.name end
    return fc
end
local ids = 0
local function item(name, liq, amt, cap)
    ids = ids + 1
    local id = ids
    local it = { name = name, _is = "InventoryItem", carried = true }
    function it:getDisplayName() return self.name end
    function it:getTex() return nil end
    function it:getID() return id end
    function it:getContainer() return INV end
    function it:isInPlayerInventory() return self.carried end
    if liq then it.fc = newFC(it, liq, amt, cap) end
    function it:getFluidContainer() return self.fc end
    return it
end

-- the game's fluid files, as far as the cards read them (shared/Fluids, 42.23)
ISFluidContainer = {}
function ISFluidContainer:new(fc)
    local c = { fc = fc }
    function c:getFluidContainer() return self.fc end
    function c:getFluidObject() return self.fc end
    function c:getOwner() return self.fc:getOwner() end
    function c:isItem() return self:getOwner()._is == "InventoryItem" end
    function c:isIsoPanel() return not self:isItem() end
    function c:isResource() return false end
    function c:isValid() return true end
    function c:copy() return self end
    return c
end
ISFluidUtil = { validateContainer = function(c)
    local o = c and c:getOwner()
    if not o then return false end
    if o._is == "InventoryItem" then return o:isInPlayerInventory() end
    return o:isExistInTheWorld()
end }
FluidContainer = { CanTransfer = function(a, b) return a ~= b and a.amt > 0 and b.amt < b.cap end, GetTransferReason = noop }
FluidUtil = { roundTransfer = function(v) return v end }
local EMPTIED = {}
ISFluidContainerMenu = { emptyFluidContainer = function(p, fc)
    EMPTIED[#EMPTIED + 1] = fc:getOwner().name; fc.amt = 0; ISTimedActionQueue.add({ Type = "ISFluidEmptyAction", forceCancel = noop }) end }
ISWorldObjectContextMenu = { onFluidEmpty = function(pn, fc) ISFluidContainerMenu.emptyFluidContainer(P, fc) end,
    equip = function(p, hand, it) return it end, getMoveableDisplayName = function() return "Trough" end }
luautils = { walkAdj = function() return true end }

-- ---------------------------------------------------------------------------
-- ZeD: the tokens and the library, words as their key and arguments
-- ---------------------------------------------------------------------------
local C = { r = 1, g = 1, b = 1, a = 1 }
local T = setmetatable({ px = function(v) return v end, buttonH = 22, stripH = 37, hair = 1, fillBarH = 8, selectionA = 0.3,
    sp = { scrollbarW = 12, buttonPadX = 8 }, fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF4 = 4, fontF5 = 5 }, { __index = function() return C end })
local QUESTION   -- the words of the question band as last drawn, nil with none up
ZeD = {
    T = T, TM = { getFontHeight = function() return 14 end, MeasureStringX = function(_, _, s) return #tostring(s or "") * 7 end },
    tr = function(k, ...) local s = k; for _, v in ipairs({ ... }) do s = s .. "|" .. tostring(v) end return s end,
    Atoms = setmetatable({ textCase = function(s) return s end, truncateText = function(s) return s end,
        wrapText = function(s) return { s } end, fillBarCompactH = function() return 6 end, fillSegsLit = function() return 0 end,
        mouseIn = function() return false end }, { __index = function() return noop end }),
    Molecules = setmetatable({ bandH = function() return 32 end, buttonW = function(l) return #tostring(l or "") * 7 + 16 end,
        drawTag = function() return 40, 16 end, tagW = function() return 40 end, drawSectionHeader = function() return 20 end,
        drawBand = function(p, x, y, w, spec)
            local out, right = { buttons = {} }, x + w - 8
            for i = #(spec.buttons or {}), 1, -1 do
                local b = spec.buttons[i]
                local bw = b.w or 60
                right = right - bw
                out.buttons[i] = { x = right, y = y + 5, w = bw, h = 22 }
                right = right - 8
            end
            return 32, out
        end,
        drawQuestionBand = function(p, x, y, w, text)
            QUESTION = text
            return 32, { x = w - 140, y = y + 5, w = 60, h = 22 }, { x = w - 68, y = y + 5, w = 60, h = 22 }
        end }, { __index = function() return function() return 0 end end }),
    Help = { set = noop }, Focus = { mark = noop },
    Disclose = { setting = function() return "all" end, split = function(v)
        local s = {}
        for _, b in ipairs(v) do if b.sensible ~= false then s[#s + 1] = b end end
        return s, {}
    end, needsLine = function() return "" end },
    CraftingCore = { truncText = function(s) return s end },
    btnCase = function(s) return s end, textCase = function(s) return s end, upper = string.upper,
    colorBlend = function(a) return a end,
    trDefaults = noop,
    logOnce = function(k, e) check("no error in " .. tostring(k), false, e) end,
    Px = {}, Plate = {}, PhysPx = { texdir = "" }, ObjectCardPlain = { on = function() return true end },
    StepAside = { ownerOfFn = noop },
}
ZeD_ScrollbarState = { new = function() return { scrollPos = 0, setScrollPos = function(s, v) s.scrollPos = v end, setBarSize = noop, draw = noop, hitY = noop } end }
local CARD
ZeD_WorldWindow = {
    openObjectCard = function(_, entry) CARD:setEntry(entry); return true end,
    getObjectCard = function() return CARD end,
    closeObjectCard = function() CARD:setEntry(nil) end,
}

print = noop   -- (the files say they loaded, and the fluid card reports a swapped object)
local function load(fn)
    local f = assert(io.open(Z .. fn, "rb"))
    local s = f:read("*a"):gsub("\r\n", "\n"):gsub("^\239\187\191", "")
    f:close()
    assert(loadstring(s, "@" .. fn))()
end
load("ObjectCards.lua")
local OC = ZeD.ObjectCards
OC.eachSquare = function(_, _, fn) for _, sq in ipairs(P.near or {}) do fn(sq) end end   -- (the squares in reach)
for _, k in ipairs({ "Fluid", "Trough", "Hook", "Lock", "Farm", "Fire" }) do load("ObjectCard" .. k .. ".lua") end
-- (only the fluid card's own body is needed here: its rows are what the mouse pressed)
for id, def in pairs(OC.kinds) do if id ~= "fluid" then def.body = function() return 0 end end end
CARD = ZeD_ObjectCard:new(0, 0, 480, 900, 0)

-- ---------------------------------------------------------------------------
-- frames and presses
-- ---------------------------------------------------------------------------
local function frame(ms)
    NOW = NOW + (ms or 16)
    QUESTION = nil
    if not CARD.entry then return end
    CARD:prerender()
    CARD:render()
end
local function zone(fid) for _, z in ipairs(CARD._zones) do if z.fid == fid then return z end end end
-- a click: the button down over the zone on one frame, up on the next. last: done after the card read the world
-- and before the button comes up, so nothing but the press itself can see it
local function click(fid, last)
    local z = zone(fid)
    if not z then return false end
    MX, MY, DOWN = z.x + z.w / 2, z.y + z.h / 2, true
    frame()
    NOW = NOW + 16
    if CARD.entry then CARD:prerender() end
    if last then last() end
    DOWN = false
    CARD:render()
    MX, MY = -1, -1
    return true
end
local function say(s, word) return s ~= nil and string.find(s, word, 1, true) ~= nil end
local YES, NO = "oc:confirm:yes", "oc:confirm:no"
-- opens a card, asks with the verb, and leaves the question drawn
local function ask(name, kind, obj, verb, word)
    Q.queue, EMPTIED = {}, {}
    CARD:setEntry(nil)
    check(name .. ": the card opens", OC.open(P, kind, obj))
    frame()
    check(name .. ": the verb is there to press", click("oc:verb:" .. verb))
    frame()
    check(name .. ": the question is up and names it", say(QUESTION, word), QUESTION)
end
-- the question must be gone after a while, and Yes (if it is still drawn) must do nothing
local function goes(name, acted)
    for _ = 1, 20 do frame() end
    check(name .. ": the question goes", QUESTION == nil and not (CARD.entry and CARD._confirm), QUESTION)
    click(YES)
    check(name .. ": nothing is done", acted() == 0, acted())
end

-- ---------------------------------------------------------------------------
-- FLUID
-- ---------------------------------------------------------------------------
local bottle, can, twin
local function carry()
    bottle, can, twin = item("Water Bottle", WATER, 0.5, 1), item("Gas Can", GAS, 8, 10), item("Water Bottle", WATER, 0.5, 1)
    P.items = { bottle, can }
end
local function askFluid(name, c, word)
    ask(name, "fluid", { container = ISFluidContainer:new(c.fc), source = true }, "empty", word or c.name)
end
local function emptied() return #EMPTIED end

carry()
askFluid("plain", bottle)
click(YES)
check("plain: Yes empties the bottle, once", emptied() == 1 and EMPTIED[1] == "Water Bottle", table.concat(EMPTIED, ","))
check("plain: the can keeps its gas", can.fc.amt == 8)

carry()
askFluid("no", bottle)
click(NO); frame()
check("no: Cancel does nothing", emptied() == 0 and QUESTION == nil)

-- QA's case
carry()
askFluid("From on the can", bottle)
check("From on the can: the can's From is under the mouse", click("fl:from:i" .. can:getID()))
frame()
check("From on the can: the can is on the left now", CARD.entry.t.from:getOwner() == can)
check("From on the can: the question goes at once", QUESTION == nil, QUESTION)
click(YES)
check("From on the can: the can keeps its gas", can.fc.amt == 8 and emptied() == 0, table.concat(EMPTIED, ","))
click("oc:verb:empty"); frame()
check("From on the can: asked again, it names the can", say(QUESTION, "Gas Can"), QUESTION)
click(YES)
check("From on the can: and Yes empties the can", EMPTIED[1] == "Gas Can")

-- the same name, the same amount, the same words: still another bottle
carry(); P.items = { bottle, twin }
askFluid("From on a twin", bottle)
click("fl:from:i" .. twin:getID())
goes("From on a twin", emptied)
check("From on a twin: it keeps its water", twin.fc.amt == 0.5)

-- Into leaves the left alone: the question is still about the bottle
carry()
askFluid("Into on the can", bottle)
click("fl:into:i" .. can:getID())
frame()
check("Into on the can: the can is on the right", CARD.entry.t.into and CARD.entry.t.into:getOwner() == can)
check("Into on the can: the question stays, about the bottle", say(QUESTION, "Water Bottle"), QUESTION)
click(YES)
check("Into on the can: Yes empties the bottle", EMPTIED[1] == "Water Bottle" and can.fc.amt == 8)

-- changes with no press on the card, seen by a frame, and in the last instant before Yes
local changes = {
    { "dropped", function() bottle.carried = false; P.items = { can } end },
    { "emptied by something else", function() bottle.fc.amt = 0 end },
    { "filled with gas", function() bottle.fc.liq = GAS end },
    { "another container on the left", function() CARD.entry.t.from = ISFluidContainer:new(can.fc) end },
}
for _, c in ipairs(changes) do
    carry()
    askFluid(c[1], bottle)
    c[2]()
    goes(c[1], emptied)
    carry()
    askFluid(c[1] .. " at the press", bottle)
    click(YES, c[2])
    check(c[1] .. " at the press: nothing is done", emptied() == 0, table.concat(EMPTIED, ","))
    frame()
    check(c[1] .. " at the press: the question is gone", QUESTION == nil, QUESTION)
end

-- the pad's A on Yes runs the same act (buildFocusables), here after a change the card has not read yet
local function padA(fid)
    for _, el in ipairs(CARD:buildFocusables(nil)) do if el.id == fid then el.onActivate(nil, el); return true end end
    return false
end
carry()
askFluid("pad", bottle)
check("pad: Yes is there for A", padA(YES))
check("pad: Yes empties the bottle", emptied() == 1 and EMPTIED[1] == "Water Bottle")
carry()
askFluid("pad, another container on the left", bottle)
CARD.entry.t.from = ISFluidContainer:new(can.fc)
padA(YES)
check("pad, another container on the left: nothing is done", emptied() == 0 and can.fc.amt == 8, table.concat(EMPTIED, ","))

-- the button goes down on Yes, the question goes while it is held (the verbs are drawn there now), then it comes up
carry(); P.items = { bottle, can, twin }
askFluid("held on Yes", bottle)
click("fl:into:i" .. twin:getID()); frame()
local zy = zone(YES)
MX, MY, DOWN = zy.x + zy.w / 2, zy.y + zy.h / 2, true
frame()
CARD.entry.t.from = ISFluidContainer:new(can.fc)
for _ = 1, 20 do frame() end
check("held on Yes: the question goes", QUESTION == nil, QUESTION)
DOWN = false
frame()
MX, MY = -1, -1
check("held on Yes: letting go does nothing", emptied() == 0 and #Q.queue == 0 and not CARD._confirm)

-- a level that moves is followed: the words stay true and the question stays
carry()
askFluid("drunk from", bottle, "0.50 L")
bottle.fc.amt = 0.3
for _ = 1, 20 do frame() end
check("drunk from: the question stays and names what is left", say(QUESTION, "0.30 L"), QUESTION)
click(YES)
check("drunk from: Yes empties the bottle", EMPTIED[1] == "Water Bottle")

-- a world container
local sq = square(103, 100)
local function collector(name, liq, amt)
    local o = { name = name, _is = "IsoObject", here = true }
    function o:getSquare() return self.here and sq or nil end
    function o:isExistInTheWorld() return self.here end
    function o:getTileName() return self.name end
    o.fc = newFC(o, liq, amt, 160)
    function o:getFluidContainer() return self.fc end
    sq.objs = { o }
    return o
end
P.items = {}
local rain = collector("Rain Collector", WATER, 40)
askFluid("collector", rain)
click(YES)
check("collector: Yes empties it", EMPTIED[1] == "Rain Collector")
rain = collector("Rain Collector", WATER, 40)
askFluid("collector swapped by the game", rain)
rain.here = false
local barrel = collector("Barrel of gas", GAS, 100)
goes("collector swapped by the game", emptied)
check("collector swapped by the game: the card stays, on the one that stands there now",
    CARD.entry ~= nil and CARD.entry.t.from:getOwner() == barrel)
rain = collector("Rain Collector", WATER, 40)
askFluid("collector swapped at the press", rain)
click(YES, function() rain.here = false; barrel = collector("Barrel of gas", GAS, 100) end)
check("collector swapped at the press: the new one keeps its gas", emptied() == 0 and barrel.fc.amt == 100)
rain = collector("Rain Collector", WATER, 40)
askFluid("collector gone", rain)
rain.here = false; sq.objs = {}
goes("collector gone", emptied)
check("collector gone: the card closes", CARD.entry == nil)
rain = collector("Rain Collector", WATER, 40)
askFluid("walked away", rain)
P.x = 90.5
goes("walked away", emptied)
check("walked away: the card closes", CARD.entry == nil)
P.x = 100.5

-- ---------------------------------------------------------------------------
-- TROUGH: the level moves (rain, an animal drinking), or it holds something else
-- ---------------------------------------------------------------------------
local tsq = square(102, 100)
local trough
local function newTrough()
    trough = { name = "Trough", _is = "IsoFeedingTrough" }
    trough.fc = newFC(trough, WATER, 20, 100)
    trough.fc.getColor = function() return { getRedFloat = noop, getGreenFloat = noop, getBlueFloat = noop } end
    function trough:getSquare() return tsq end
    function trough:getObjectIndex() return 1 end
    function trough:getContainer() return nil end
    function trough:getFluidContainer() return self.fc end
    function trough:getWater() return self.fc.amt end
end
newTrough()
ask("trough", "trough", trough, "empty", "20.0 L")
trough.fc.amt = 12
for _ = 1, 20 do frame() end
check("trough: the question stays with the level it has now", say(QUESTION, "12.0 L"), QUESTION)
click(YES)
check("trough: Yes empties it", emptied() == 1)
newTrough()
ask("trough refilled with gas", "trough", trough, "empty", "water")
trough.fc.liq = GAS
goes("trough refilled with gas", emptied)
newTrough()
ask("trough run dry", "trough", trough, "empty", "water")
click(YES, function() trough.fc.amt = 0 end)
check("trough run dry at the press: nothing is done", emptied() == 0)

-- ---------------------------------------------------------------------------
-- HOOK: another carcass on it
-- ---------------------------------------------------------------------------
ISRemoveAnimalFromHook = act("ISRemoveAnimalFromHook")
ButcheringUtil = { updateCorpseDatas = noop, getBuckets = noop }
local function carcass(n) return { getFullName = function() return n end } end
local hsq = square(101, 100)
local hook = { _is = "IsoButcherHook", getSquare = function() return hsq end, getAnimal = function(s) return s.animal end,
    setLuaHook = noop, isRemovingBlood = function() return false end, getUsingPlayer = noop }
local function removed() return #queued("ISRemoveAnimalFromHook") end
local cow, cow2 = carcass("Cow"), carcass("Cow")
hook.animal = cow
ask("hook", "hook", hook, "remove", "Cow")
click(YES)
check("hook: Yes takes the carcass down", removed() == 1 and queued("ISRemoveAnimalFromHook")[1].args[1] == cow)
ask("hook, another cow", "hook", hook, "remove", "Cow")
hook.animal = cow2
goes("hook, another cow", removed)
hook.animal = cow
ask("hook, another cow at the press", "hook", hook, "remove", "Cow")
click(YES, function() hook.animal = cow2 end)
check("hook, another cow at the press: it stays up", removed() == 0)

-- ---------------------------------------------------------------------------
-- LOCK: the code asked about, on a crate that is still open
-- ---------------------------------------------------------------------------
ISPadlockByCodeAction = act("ISPadlockByCodeAction")
P.combo = item("Combination Padlock")
local lsq = square(101, 101)
local crate = { _is = "IsoThumpable", code = 0, name = "Crate", getSquare = function() return lsq end, getObjectIndex = function() return 2 end,
    getLockedByCode = function(s) return s.code end, canBeLockByPadlock = function() return true end }
local function locked() return #queued("ISPadlockByCodeAction") end
local function askLock(name)
    crate.code = 0
    Q.queue = {}
    CARD:setEntry(nil)
    OC.open(P, "lock", { obj = crate, set = true })
    CARD.entry.t.digits = { 3, 1, 9 }
    frame()
    click("oc:verb:lock"); frame()
    check(name .. ": the question names the code", say(QUESTION, "3 1 9"), QUESTION)
end
askLock("lock")
click(YES)
check("lock: Yes locks with that code", locked() == 1 and queued("ISPadlockByCodeAction")[1].args[4] == 319)
askLock("lock, someone else locked it")
crate.code = 777
goes("lock, someone else locked it", locked)
askLock("lock, someone else locked it at the press")
click(YES, function() crate.code = 777 end)
check("lock, someone else locked it at the press: nothing is done", locked() == 0)

-- ---------------------------------------------------------------------------
-- FARM: another crop in the furrow, and the way on to the next plot when this one goes
-- ---------------------------------------------------------------------------
ISShovelAction = act("ISShovelAction")
ISFarmingMenu = { getShovel = function() return {} end, getWaterUsesInteger = function() return 0 end, walkToPlant = function() return true end }
farming_vegetableconf = { props = {}, getObjectName = function(p) return "Young " .. p.typeOfSeed end, calcWater = function() return 0 end }
local PLANTS = {}
CFarmingSystem = { instance = { getXp = function() return 0 end, getLuaObjectOnSquare = function(_, s) return PLANTS[s] end } }
local function plant(s, seed)
    local p = { state = "seeded", typeOfSeed = seed, waterLvl = 50, nbOfGrow = 2, alive = true }
    function p:isAlive() return self.alive end
    function p:canHarvest() return false end
    function p:getSquare() return s end
    function p:getIsoObject() return self end
    PLANTS[s] = p
    return p
end
local function dug() return #queued("ISShovelAction") end
local f1, f2 = square(101, 102), square(102, 102)
P.near = { f1, f2 }
local carrots = plant(f1, "Carrots"); plant(f2, "Potatoes")
ask("farm", "plant", carrots, "dig", "carrots")
click(YES)
check("farm: Yes digs up the carrots", dug() == 1 and queued("ISShovelAction")[1].args[2] == carrots)
carrots = plant(f1, "Carrots")
ask("farm, sown again", "plant", carrots, "dig", "carrots")
plant(f1, "Leeks")
goes("farm, sown again", dug)
carrots = plant(f1, "Carrots")
ask("farm, sown again at the press", "plant", carrots, "dig", "carrots")
click(YES, function() plant(f1, "Leeks") end)
check("farm, sown again at the press: nothing is done", dug() == 0)
carrots = plant(f1, "Carrots")
ask("farm, the plot is gone", "plant", carrots, "dig", "carrots")
PLANTS[f1] = nil
goes("farm, the plot is gone", dug)
P.near = nil

-- ---------------------------------------------------------------------------
-- FIRE: what is on it drops, so the question is about those things
-- ---------------------------------------------------------------------------
local csq = square(100, 102)
local taken = 0
local onFire = { item("Pot of Soup") }
local iso = { _is = "IsoObject", getContainer = function() return { getItems = function() return jlist(onFire) end } end }
local camp = { fuelAmt = 0, isLit = false, getSquare = function() return csq end, getIsoObject = function() return iso end }
CCampfireSystem = { instance = { getLuaObjectOnSquare = function(_, s) return s == csq and camp or nil end } }
ISCampingMenu = { getNearbyFuelInfo = function() return { fuelList = {}, tinderList = {}, starters = {}, itemCount = {} } end,
    getFuelDurationForItem = function() return 0 end, onRemoveCampfire = function() taken = taken + 1 end }
ask("campfire", "fire", camp, "take", "Pot of Soup")
click(YES)
check("campfire: Yes takes it apart", taken == 1, taken)
taken = 0
ask("campfire, more put on it", "fire", camp, "take", "Pot of Soup")
onFire[2] = item("Steak")
goes("campfire, more put on it", function() return taken end)
taken, onFire[2] = 0, nil
ask("campfire, more put on it at the press", "fire", camp, "take", "Pot of Soup")
click(YES, function() onFire[2] = item("Steak") end)
check("campfire, more put on it at the press: nothing is done", taken == 0, taken)

print = realPrint
print("oc_question_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
