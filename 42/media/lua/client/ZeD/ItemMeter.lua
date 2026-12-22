-- ============================================================================
-- ItemMeter.lua: what an item's one bar shows, its condition or how full it is (punch list 152)
-- ============================================================================
-- The director, Nov 11 2026: "condition is not always condition. Sometimes it's how much is in something." The
-- inventory's COND / AMT column, the grid cells' strip and the loot card read one bar per item from here:
--   "fluid"  a liquid container (a bottle, a pot, a gas can): how full, the fill bar's ten cells in the liquid
--            blue (T.info); its condition, if it has one, on the item card (the director: "One bar: amount wins")
--   "uses"   something that runs down (a lighter, a battery, thread, glue, propane, a walkie's battery): what is left, ten cells in a light
--            neutral, the text's own tone (the director, Nov 11 2026, after QA saw the accent's teal sit close to the
--            liquid blue: "A light neutral"), never close to the liquid blue or any accent, and no status colour
--   "cond"   something that wears: a weapon (any tool, pot or bottle swung), clothing, or anything already below
--            its full condition (a vehicle part, say): the status bar's five cells in the status colours
--   "hidden" a liquid container whose level the game hides (it shows none either)
--   nil      nothing to show: something that neither wears nor holds anything, at its full condition (a can of
--            beans, a book, a key), so the bar no longer reads "full" on things that can't change
-- ============================================================================

ZeD = ZeD or {}
ZeD.ItemMeter = ZeD.ItemMeter or {}
local IM = ZeD.ItemMeter

local function safe(o, m, ...)
    if not o then return nil end
    local f = o[m]
    if type(f) ~= "function" then return nil end
    local ok, v = pcall(f, o, ...)
    if ok then return v end
    return nil
end
local function isA(o, cls) local ok, v = pcall(instanceof, o, cls); return ok and v end
local function clamp(v) return math.max(0, math.min(1, v or 0)) end

--- An item's liquid container: its own, or, lying on the floor, its world object's (the game keeps the liquid there:
--- QA's Mac run on test 8, Nov 11 2026, found the floor's bottles with no liquid on their cards)
function IM.fluidOf(item)
    local fc = safe(item, "getFluidContainer")
    if fc then return fc end
    local wi = safe(item, "getWorldItem")
    return wi and safe(wi, "getFluidContainer") or nil
end

--- kind, f (0..1): see above
function IM.of(item)
    if not item then return nil end
    local fc = IM.fluidOf(item)
    if fc then
        local cap = safe(fc, "getCapacity") or 0
        if cap > 0 then
            if safe(fc, "isHiddenAmount") then return "hidden", nil end
            return "fluid", clamp((safe(fc, "getAmount") or 0) / cap)
        end
    end
    -- a battery radio (a walkie): its power, as a battery's (1.2, the extras list's #2); none in it reads empty
    if isA(item, "Radio") then
        local dd = safe(item, "getDeviceData")
        if dd and safe(dd, "getIsBatteryPowered") then return "uses", safe(dd, "getHasBattery") and clamp(safe(dd, "getPower")) or 0 end
    end
    if isA(item, "DrainableComboItem") then
        local u = safe(item, "getCurrentUsesFloat") or safe(item, "getUsedDelta")
        if type(u) == "number" then return "uses", clamp(u) end
    end
    local cm = safe(item, "getConditionMax")
    if cm and cm > 0 then
        local c = safe(item, "getCondition") or cm
        if isA(item, "HandWeapon") or isA(item, "Clothing") or c < cm then return "cond", clamp(c / cm) end
    end
    return nil
end

--- A stack's one bar (punch list 162, the director, Nov 11 2026): the lowest of its items of the head's kind, so a
--- stack of full and empty bottles never reads fuller than its emptiest. items: the stack's items (nil or one: the head's)
-- (A row's or a cell's bar is asked every frame: about 7 game calls and pcalls an item, every item of a stack.
-- The answer is kept per head and its stack's list for KEEP_MS, so a worn condition or a drained lighter shows at most
-- a quarter second late. QA's speed audit, Nov 20 2026.)
-- (Dec 22 2026: each answer on a clock of its own. The whole table started over every KEEP_MS, so every row and box on
-- screen, and every bottle of their stacks, was read again in one frame, four times a second. Past the first few
-- (TOGETHER) read in one frame, an answer's turn is cut short by a share that differs from thing to thing, never made
-- longer, so they part. At every read, not only a thing's first: one frame longer than KEEP_MS makes them all due at
-- once, and they stayed together from then on. What is not asked for any more goes with the older of two tables, a
-- table every SWEEP_MS: Kahlua keeps no weak keys.)
IM.KEEP_MS = 250
IM.SWEEP_MS = 4000
IM.TOGETHER = 4
local _kept, _old, _sweptAt, _share = {}, {}, 0, 0
local _readAt, _reads = 0, 0   -- (this frame's clock and how many it has read)
function IM.ofStack(head, items)
    local clock = getTimestampMs
    if not (head and clock) then return IM.ofStackNow(head, items) end
    local now = ZeD._nowMs or clock()
    local period = ZeD.Refresh and ZeD.Refresh.ms(IM.KEEP_MS) or IM.KEEP_MS
    if now - _sweptAt >= IM.SWEEP_MS or now < _sweptAt then _old, _kept, _sweptAt = _kept, {}, now end
    local r = _kept[head]
    if not r then
        r = _old[head]
        if r then _kept[head] = r end
    end
    if r and r.items == items and now < r.due and r.due - now <= period then return r.k, r.f end
    local k, f = IM.ofStackNow(head, items)
    if not r then r = {}; _kept[head] = r end
    if now ~= _readAt then _readAt, _reads = now, 0 end
    _reads = _reads + 1
    local wait = period
    if _reads > IM.TOGETHER then
        _share = _share + 0.6180339887
        if _share >= 1 then _share = _share - 1 end
        wait = period * (0.2 + 0.8 * _share)
    end
    r.items, r.k, r.f, r.due = items, k, f, now + wait
    return k, f
end
function IM.ofStackNow(head, items)
    local kind, f = IM.of(head)
    if not items or #items < 2 or kind == nil or kind == "hidden" then return kind, f end
    for i = 1, #items do
        local k2, f2 = IM.of(items[i])
        if k2 == kind and f2 and f2 < f then f = f2 end
    end
    return kind, f
end

--- The bar's colour and whether it is the status bar's graduated five (cond) or the fill bar's ten
function IM.style(kind)
    if kind == "cond" then return nil, true end
    if kind == "fluid" then return ZeD.T and ZeD.T.info, false end
    return ZeD.T and ZeD.T.text, false   -- (uses: the light neutral, the text's tone)
end

--- What the bar's help line calls it ("Condition 64%", "Remaining 50%")
-- (kept per kind while the phrase is the same: every bar drawn asked for it, a new string and a gsub
-- each frame per row. QA's speed audit, Nov 20 2026)
local _labelRaw, _labelOut = {}, {}
function IM.label(kind)
    local k = (kind == "cond") and "cond" or "other"
    local s = ZeD.tr((kind == "cond") and "IGUI_invpanel_Condition" or "IGUI_invpanel_Remaining")
    if _labelOut[k] ~= nil and _labelRaw[k] == s then return _labelOut[k] end
    local out = ((tostring(s or "")):gsub("%s*:%s*$", ""))
    _labelRaw[k], _labelOut[k] = s, out
    return out
end

--- The sort key: the bar's share; no bar sorts below an empty one
function IM.sortKey(item)
    local kind, f = IM.of(item)
    if kind == nil or kind == "hidden" then return -1 end
    return f
end

return IM
