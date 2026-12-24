-- ZeD-UI/42/media/lua/client/ZeD/StationMachine.lua
-- ============================================================================
-- MACHINE VIEW (client) — the Craft tab bound to a drying rack, or any other
-- craft machine on the same Java contract.
-- A drying rack is a machine, not a bench: items go into its input slots,
-- Start begins the drying cycle, finished items land in its output slots.
-- Vanilla shows this through ISCraftLogicPanel; ZeD draws it from scratch on
-- the same Java contract:
--   DryingCraftLogic : getInputResources / getOutputResources, isRunning,
--                      canStart / start / stop (wrapped in ISGenericCraftStart),
--                      getProgress(craftRecipeData), getCurrentRecipe,
--                      getPossibleRecipe, getFreeOutputSlotCount, getRecipes
--   CraftLogicUILogic: getItemsInProgress (craftRecipeData -> item -> count)
--   ResourceItem     : getStoredItems, getItemCapacity, getFreeItemCapacity,
--                      storedSize, acceptsItem
--   ISItemSlotAddAction / ISItemSlotRemoveAction move items in and out.
-- Layout: the station select and band, then one scrolling body: the recipe
-- line, the input grid (each drying slot with its own progress), Start / Stop
-- with the cycle's progress and time left, the output grid with a button that
-- takes them all, and the items in your bags the rack accepts, each with Add.
-- ============================================================================

require "ZeD/Stations"
require "ZeD/ZeD_Refresh"

ZeD = ZeD or {}
ZeD.StationMachine = ZeD.StationMachine or {}
local SM = ZeD.StationMachine
local ST = ZeD.Stations
local call = ST.call

local COLS    = 10    -- slots per grid row
local CELL_H  = 38    -- slot height; it and the three below are design px
local GAP     = 4
local PAD     = 10
local ROW_H   = 24
local REFRESH_MS = 330 -- ms between machine data refreshes

-- ----------------------------------------------------------------------------
-- DATA
-- ----------------------------------------------------------------------------
local function texOf(item)
    return call(item, "getTex") or call(item, "getNormalTexture")
end

local function nameOf(item)
    return call(item, "getDisplayName") or call(item, "getName") or "?"
end

local function containerLabel(c, player)
    if c == player:getInventory() then return getText("IGUI_InventoryTooltip") end
    local it = call(c, "getContainingItem")
    local n = it and call(it, "getDisplayName")
    return n or getText("IGUI_ItemCat_Bag")
end

-- Game seconds as "About 1 day" / "About 5 hours" / "About 20 minutes" (a whole phrase per count).
local function aboutTime(sec)
    sec = math.max(0, sec or 0)
    if sec >= 86400 * 1.5 then return ZeD.tr("UI_ZeD_Machine_AboutDays", math.floor(sec / 86400 + 0.5)) end
    if sec >= 86400 * 0.75 then return ZeD.tr("UI_ZeD_Machine_AboutDayOne") end
    if sec >= 5400 then return ZeD.tr("UI_ZeD_Machine_AboutHours", math.floor(sec / 3600 + 0.5)) end
    if sec >= 3000 then return ZeD.tr("UI_ZeD_Machine_AboutHourOne") end
    local m = math.max(1, math.floor(sec / 60 + 0.5))
    return ZeD.tr(m == 1 and "UI_ZeD_Machine_AboutMinuteOne" or "UI_ZeD_Machine_AboutMinutes", m)
end
SM.aboutTime = aboutTime

-- The recipe line's time for one item: "2 days each", "5 hours each", "20 minutes each".
local function durationText(sec)
    sec = math.max(0, sec or 0)
    if sec >= 86400 then
        local d = math.floor(sec / 86400 + 0.5)
        return d == 1 and ZeD.tr("UI_ZeD_Machine_DayEachOne") or ZeD.tr("UI_ZeD_Machine_DaysEach", d)
    end
    if sec >= 3600 then
        local h = math.floor(sec / 3600 + 0.5)
        return h == 1 and ZeD.tr("UI_ZeD_Machine_HourEachOne") or ZeD.tr("UI_ZeD_Machine_HoursEach", h)
    end
    local m = math.max(1, math.floor(sec / 60 + 0.5))
    return m == 1 and ZeD.tr("UI_ZeD_Machine_MinEachOne") or ZeD.tr("UI_ZeD_Machine_MinEach", m)
end

-- The game's CraftLogicUILogic for the station (it knows what is drying), made
-- once and kept on the station; false marks one that could not be made.
local function uiLogic(st, player)
    if st.uiLogic == nil then
        st.uiLogic = false
        if CraftLogicUILogic and CraftLogicUILogic.new then
            local ok, l = pcall(CraftLogicUILogic.new, player, st.obj, st.comp)
            if ok and l then st.uiLogic = l end
        end
    end
    return st.uiLogic or nil
end

-- Item types the rack's recipes take (cached on the station). The input slot
-- itself accepts anything, so this is what decides "fits".
local function inputTypes(st)
    if st.inTypes then return st.inTypes end
    local set = {}
    local list = st.comp and call(st.comp, "getRecipes")
    if list then
        for i = 0, list:size() - 1 do
            local ins = call(list:get(i), "getInputs")
            if ins then
                for j = 0, ins:size() - 1 do
                    local poss = call(ins:get(j), "getPossibleInputItems")
                    if poss then
                        for k = 0, poss:size() - 1 do
                            local it = poss:get(k)
                            local ft = call(it, "getFullName") or call(it, "getFullType")
                            if ft then set[ft] = true end
                        end
                    end
                end
            end
        end
    end
    st.inTypes = set
    return set
end

-- Snapshot of the machine: inputs waiting, items drying (with progress),
-- outputs, and what the player carries that the rack accepts.
local function gather(st, player)
    local comp = st.comp
    local d = { waiting = {}, drying = {}, outputs = {}, bag = {}, cap = 0, outCap = 0 }

    local ins = comp and call(comp, "getInputResources")
    if ins then
        for i = 0, ins:size() - 1 do
            local r = ins:get(i)
            local items = r and call(r, "getStoredItems")
            if items then
                d.inRes = d.inRes or r
                d.cap = d.cap + (call(r, "getItemCapacity") or 0)
                for j = 0, items:size() - 1 do
                    d.waiting[#d.waiting + 1] = { item = items:get(j), res = r }
                end
            end
        end
    end

    local outs = comp and call(comp, "getOutputResources")
    if outs then
        for i = 0, outs:size() - 1 do
            local r = outs:get(i)
            local items = r and call(r, "getStoredItems")
            if items then
                d.outCap = d.outCap + (call(r, "getItemCapacity") or 0)
                for j = 0, items:size() - 1 do
                    d.outputs[#d.outputs + 1] = { item = items:get(j), res = r }
                end
            end
        end
    end

    d.running = call(comp, "isRunning") and true or false
    -- The recipe follows what is loaded: the running one, else what the
    -- waiting items would make, else none
    if d.running then
        d.recipe = call(comp, "getCurrentRecipe")
    elseif #d.waiting > 0 then
        d.recipe = call(comp, "getPossibleRecipe")
    end
    d.canStart = (not d.running) and (call(comp, "canStart", player) and true or false) or false

    -- Items drying, each craft with its own progress
    local logic = uiLogic(st, player)
    local prog = logic and call(logic, "getItemsInProgress")
    local pSum, pN = 0, 0
    if prog then
        for crd, sub in pairs(prog) do
            local p = call(comp, "getProgress", crd) or 0
            pSum, pN = pSum + p, pN + 1
            -- sub: item -> count (a Lua table built on the Java side)
            pcall(function()
                for item, count in pairs(sub) do
                    local n = tonumber(tostring(count)) or 1   -- a Java number: read it through its text
                    for _ = 1, math.max(1, math.min(n, 64)) do
                        d.drying[#d.drying + 1] = { item = item, p = p }
                    end
                end
            end)
        end
    end
    d.progress = pN > 0 and (pSum / pN) or 0
    local t = d.recipe and call(d.recipe, "getTime") or nil
    d.time = t
    d.left = (d.running and t) and (1 - d.progress) * t or nil

    -- What the player carries that the rack takes, grouped by type
    if d.inRes then
        local conts = ZeD.CraftingCore.buildContainers(player)
        local fits = inputTypes(st)
        local groups = {}
        for i = 0, conts:size() - 1 do
            local c = conts:get(i)
            local items = c and call(c, "getItems")
            if items then
                for j = 0, items:size() - 1 do
                    local it = items:get(j)
                    if it and fits[it:getFullType()] and not player:isEquipped(it) and call(d.inRes, "acceptsItem", it) then
                        local ft = it:getFullType()
                        local g = groups[ft]
                        if not g then
                            g = { type = ft, name = nameOf(it), tex = texOf(it), items = {}, where = containerLabel(c, player) }
                            groups[ft] = g
                            d.bag[#d.bag + 1] = g
                        end
                        g.items[#g.items + 1] = it
                    end
                end
            end
        end
        table.sort(d.bag, function(a, b) return a.name < b.name end)
    end
    return d
end

-- The snapshot, gathered again every REFRESH_MS on the shared clock (as StationGeneral's; QA's hunt c19-S3, Dec 22
-- 2026); dirty() makes the next frame gather again, so an action shows at once.
local function data(st, player)
    if ZeD.Refresh.due(st, "_mdAt", REFRESH_MS, st._mdDirty or not st._md) then
        st._mdDirty = nil
        st._md = gather(st, player)
    end
    return st._md
end

local function dirty(st) st._mdDirty = true end

-- ----------------------------------------------------------------------------
-- ACTIONS (all walk to the rack first, as vanilla does)
-- ----------------------------------------------------------------------------
local function walk(player, st)
    return ISEntityUI and ISEntityUI.WalkToEntity and ISEntityUI.WalkToEntity(player, st.obj)
end

--- Put a kind from the bags (group, from gather) into the first input, as many as fit.
function SM.add(player, st, group)
    local d = st._md
    local res = d and d.inRes
    if not (res and group) then return end
    if not walk(player, st) then return end
    -- an item goes in only while an output slot is left for it (free output
    -- slots less what is already loaded); each action asks again (canAddItem)
    local free = call(res, "getFreeItemCapacity") or 0
    local outFree = call(st.comp, "getFreeOutputSlotCount")
    local maxItems = free
    if outFree then maxItems = math.min(free, math.max(0, outFree - (call(res, "storedSize") or 0))) end
    for i, it in ipairs(group.items) do
        if i > maxItems then break end
        local a = ISItemSlotAddAction:new(player, st.obj, it, res, nil)
        a.component = st.comp
        a.canAddItem = function(self)
            return self.component:getFreeOutputSlotCount() - self.resource:storedSize() > 0
        end
        ISTimedActionQueue.add(a)
    end
    dirty(st)
end

--- Take entries ({ item, res } from gather) out of their slots.
function SM.take(player, st, entries)
    if not (entries and #entries > 0) then return end
    if not walk(player, st) then return end
    for _, e in ipairs(entries) do
        ISTimedActionQueue.add(ISItemSlotRemoveAction:new(player, st.obj, e.res, nil, e.item))
    end
    dirty(st)
end

function SM.start(player, st)
    if not (ISEntityUI and ISEntityUI.GenericCraftStart) then return end
    ISEntityUI.GenericCraftStart(player, st.obj, st.comp,
        function(p, e, c) return c:canStart(p) end,
        function(p, e, c) c:start(p) end)
    dirty(st)
end

-- (QA's release test, Nov 18 2026, beside the game's own Cancel in safe mode: the stop queued as ISGenericCraftStart
-- (the game's cancelCraft) is thrown away on a running dryer, because the player stops "using" the entity before the
-- action performs (isValid: isUsingPlayer false), so neither the game's Cancel nor ZeD's stopped it. The stop is the
-- logic's own call, which is all that action performs; the craft logic sends it on to the server itself in
-- multiplayer (CraftLogic.sendStopRequest).)
function SM.stop(player, st)
    if not (player and st and st.comp) then return end
    call(st.comp, "stop", player)
    dirty(st)
end

-- ----------------------------------------------------------------------------
-- RENDER
-- ----------------------------------------------------------------------------
local function gridRows(n) return math.max(1, math.ceil(n / COLS)) end

-- One slot. kind: "dry" (with progress), "wait", "out", "empty". The controller's
-- mark goes under the picture; a drying slot's progress is the framed strip.
local function drawCell(panel, x, y, w, h, kind, item, p, focused, hovered)
    local T = ZeD.T
    local A = ZeD.Atoms
    if kind == "empty" then
        local b = T.border
        panel:drawRectBorder(x, y, w, h, (b.a or 1) * 0.6, b.r, b.g, b.b)
        return
    end
    A.surfaceFill(panel, x, y, w, h, "surf2")
    if hovered then
        local hv = T.hover
        panel:drawRect(x, y, w, h, hv.a, hv.r, hv.g, hv.b)
    end
    if focused then ZeD.Focus.mark(panel, x, y, w, h) end
    panel:drawRectBorder(x, y, w, h, T.border.a, T.border.r, T.border.g, T.border.b)
    local isz = T.px(20)
    local tex = item and texOf(item)
    if tex then
        panel:drawTextureScaledAspect(tex, x + math.floor((w - isz) / 2), y + T.px(4), isz, isz, 1, 1, 1, 1)
    end
    if kind == "dry" then
        local bh = A.fillBarCompactH()
        A.drawSmoothBar(panel, x + T.px(3), y + h - T.px(3) - bh, w - T.px(6), math.max(0, math.min(1, p or 0)), false, T.accent, bh)   -- progress is smooth, not the ten-segment bar
    end
end

-- a part's label (Recipe, Inputs, Outputs, From your bags): F1 in the heading ink,
-- sentence case; a count beside one passes its own colour
local function label(panel, text, x, y, h, color)
    local T = ZeD.T
    local f = T.fontF1
    local c = color or T.textHead
    local s = ZeD.textCase(text)
    panel:drawText(s, x, y + math.floor((h - ZeD.TM:getFontHeight(f)) / 2), c.r, c.g, c.b, c.a or 1, f)
    return ZeD.TM:MeasureStringX(f, s)
end

--- The view's whole frame: station header, the scrolling body, the dropdown
--- overlay last. CraftingTab hands the tab over while a machine is bound.
function SM.render(panel, win, x, y, w, h, state, st)
    local T  = ZeD.T
    local A  = ZeD.Atoms
    local M  = ZeD.Molecules
    local tm = ZeD.TM
    local player = win._playerObj
    state._lastZones = state.zones
    state.zones = {}
    state._gpFocusedId = ST.focusedId(win)
    local fid = state._gpFocusedId
    local zones = state.zones

    local headH = ST.renderViewHeader(panel, win, x, y, w, state, st)
    local d = data(st, player)

    -- Body metrics (screen px)
    local pad, gap = T.px(PAD), T.px(8)
    local rowH, cellH, cg = T.px(ROW_H), T.px(CELL_H), T.px(GAP)
    local inRows = gridRows(math.max(d.cap, #d.drying + #d.waiting))
    local outRows = gridRows(math.max(COLS, #d.outputs))
    local bagN = math.max(1, #d.bag)
    local totalH = pad + rowH + gap + rowH + inRows * cellH + (inRows - 1) * cg + gap
        + rowH + gap + rowH + outRows * cellH + (outRows - 1) * cg + gap
        + rowH + bagN * rowH + pad

    local viewY, viewH = y + headH, h - headH
    state._viewY, state._viewH = viewY, viewH   -- (ST.inView)
    local scroll = state.scroll
    local needsScroll = totalH > viewH
    scroll.visible = needsScroll
    local scrollW = T.sp.scrollbarW
    local cw = needsScroll and (w - scrollW) or w
    local off = 0
    if needsScroll then
        scroll.x, scroll.y, scroll.height = x + w - scrollW, viewY, viewH
        scroll:setBarSize(viewH / totalH)
        off = math.floor(scroll.scrollPos * (totalH - viewH))
    else
        scroll:setScrollPos(0)
    end
    ST.followFocus(state, scroll, fid, viewY, viewH, totalH)

    local mx, my = panel:getMouseX(), panel:getMouseY()
    if state.stDropdownOpen then mx, my = -1, -1 end
    local function hov(zx, zy, zw, zh) return mx >= zx and mx < zx + zw and my >= zy and my < zy + zh and my >= viewY end

    panel:setStencilRect(x, viewY, cw, viewH)
    local lx, rx = x + pad, x + cw - pad
    local iw = rx - lx
    local cy = viewY + pad - off

    -- RECIPE line
    local lw = label(panel, ZeD.tr("UI_ZeD_Machine_Recipe"), lx, cy, rowH)
    local rname = d.recipe and (call(d.recipe, "getTranslationName") or call(d.recipe, "getName")) or getText("UI_None")
    local nf = T.fontF2
    local tc = d.recipe and T.text or T.textDim
    local dur = d.time and ZeD.textCase(durationText(d.time)) or ""
    local durW = tm:MeasureStringX(T.fontF1, dur)
    local shown = ZeD.CraftingCore.truncText(rname, nf, iw - lw - durW - T.px(20))
    panel:drawText(shown, lx + lw + T.px(8),
        cy + math.floor((rowH - tm:getFontHeight(nf)) / 2), tc.r, tc.g, tc.b, tc.a or 1, nf)
    -- (a name cut short is whole in the help line, with its time: the whole words of a time leave it less room in some
    -- languages. punch 359, Dec 24 2026)
    if shown ~= rname and hov(lx, cy, iw, rowH) then ZeD.Help.set(panel, ZeD.tr("UI_ZeD_Bar_Help", rname, dur)) end
    if dur ~= "" then A.drawTextRight(panel, dur, rx, cy + math.floor((rowH - tm:getFontHeight(T.fontF1)) / 2), T.fontF1, T.textDim) end
    cy = cy + rowH + gap

    -- INPUT grid: drying first (with progress), then waiting, then empty
    lw = label(panel, ZeD.tr("EC_CraftLogic_Inputs"), lx, cy, rowH)
    label(panel, tostring(#d.drying + #d.waiting) .. " / " .. tostring(d.cap), lx + lw + T.px(8), cy, rowH, T.textDim)
    cy = cy + rowH
    local cellW = math.floor((iw - (COLS - 1) * cg) / COLS)
    local slots = {}
    for _, e in ipairs(d.drying) do slots[#slots + 1] = { kind = "dry", e = e } end
    for _, e in ipairs(d.waiting) do slots[#slots + 1] = { kind = "wait", e = e } end
    for i = 1, inRows * COLS do
        local s = slots[i]
        local col, row = (i - 1) % COLS, math.floor((i - 1) / COLS)
        local sx, sy = lx + col * (cellW + cg), cy + row * (cellH + cg)
        if i <= math.max(d.cap, #slots) then
            local kind = s and s.kind or "empty"
            local id = "craft:m:in:" .. tostring(i)
            drawCell(panel, sx, sy, cellW, cellH, kind, s and s.e.item, s and s.e.p, fid == id, kind == "wait" and hov(sx, sy, cellW, cellH))
            if kind == "wait" then
                zones[#zones + 1] = { type = "mInRemove", fid = id, entry = s.e, x = sx, y = sy, w = cellW, h = cellH }
            elseif kind == "dry" then
                zones[#zones + 1] = { type = "mInfo", fid = id, x = sx, y = sy, w = cellW, h = cellH }
            end
        end
    end
    cy = cy + inRows * cellH + (inRows - 1) * cg + gap

    -- START / STOP + progress (push buttons at the list-row height; the progress is the framed strip)
    local bh = math.min(T.buttonH - T.px(4), rowH)
    local btnLabel = ZeD.tr(d.running and "UI_ZeD_Machine_Stop" or "UI_ZeD_Machine_Start")
    local bw = math.max(T.px(70), M.buttonW(btnLabel))
    local by = cy + math.floor((rowH - bh) / 2)
    local enabled = d.running or d.canStart
    M.drawButton(panel, lx, by, bw, bh, btnLabel, d.running and "default" or "primary", false, nil,
        { disabled = not enabled, hover = enabled and hov(lx, by, bw, bh), focus = (fid == "craft:m:start") or nil })
    zones[#zones + 1] = { type = "mStart", fid = "craft:m:start", enabled = enabled, running = d.running, x = lx, y = by, w = bw, h = bh }
    local ptxt = ""
    if d.running then
        ptxt = tostring(math.floor(d.progress * 100 + 0.5)) .. "%"
        if d.left then ptxt = ptxt .. "  " .. ST.DOT .. "  " .. ZeD.textCase(ZeD.tr("UI_ZeD_Machine_Left", aboutTime(d.left))) end
    end
    local ptw = tm:MeasureStringX(T.fontF3, ptxt)
    local px0 = lx + bw + T.px(8)
    local pbw = math.max(T.px(30), rx - px0 - (ptw > 0 and (ptw + T.px(8)) or 0))
    local pbh = T.fillBarH
    A.drawSmoothBar(panel, px0, cy + math.floor((rowH - pbh) / 2), pbw, d.running and d.progress or 0, false, T.accent, pbh)   -- progress is smooth, not the ten-segment bar
    if ptw > 0 then
        A.drawTextRight(panel, ptxt, rx, cy + math.floor((rowH - tm:getFontHeight(T.fontF3)) / 2), T.fontF3, T.text)
    end
    cy = cy + rowH + gap

    -- OUTPUT grid + TAKE ALL
    lw = label(panel, ZeD.tr("EC_CraftLogic_Outputs"), lx, cy, rowH)
    label(panel, tostring(#d.outputs), lx + lw + T.px(8), cy, rowH, T.textDim)
    if #d.outputs > 0 then
        local tl = ZeD.tr("IGUI_invpage_Loot_all")
        local tw = math.max(T.px(80), M.buttonW(tl))
        local ty = cy + math.floor((rowH - bh) / 2)
        M.drawButton(panel, rx - tw, ty, tw, bh, tl, "primary", false, nil,
            { hover = hov(rx - tw, ty, tw, bh), focus = (fid == "craft:m:takeAll") or nil })
        zones[#zones + 1] = { type = "mTakeAll", fid = "craft:m:takeAll", x = rx - tw, y = ty, w = tw, h = bh }
    end
    cy = cy + rowH
    for i = 1, outRows * COLS do
        local e = d.outputs[i]
        local col, row = (i - 1) % COLS, math.floor((i - 1) / COLS)
        local sx, sy = lx + col * (cellW + cg), cy + row * (cellH + cg)
        local id = "craft:m:out:" .. tostring(i)
        drawCell(panel, sx, sy, cellW, cellH, e and "out" or "empty", e and e.item, nil, fid == id, e and hov(sx, sy, cellW, cellH))
        if e then zones[#zones + 1] = { type = "mOutTake", fid = id, entry = e, x = sx, y = sy, w = cellW, h = cellH } end
    end
    cy = cy + outRows * cellH + (outRows - 1) * cg + gap

    -- FROM YOUR BAGS
    lw = label(panel, ZeD.tr("UI_ZeD_Machine_FromBags"), lx, cy, rowH)
    cy = cy + rowH
    if #d.bag == 0 then
        -- a drying rack's line names the rack; any other machine gets the plain words
        local dryer = st.comp and instanceof(st.comp, "DryingCraftLogic")
        M.drawEmptyLine(panel, lx, cy + math.floor((rowH - tm:getFontHeight(T.fontF2)) / 2), iw,
            ZeD.tr(dryer and "UI_ZeD_Machine_NothingFits" or "UI_ZeD_Machine_NothingFitsAny"))
    end
    local addL = ZeD.tr("UI_ZeD_Machine_Add")
    local addW = math.max(T.px(48), M.buttonW(addL))
    for _, g in ipairs(d.bag) do
        local id = "craft:m:add:" .. g.type
        local isz = T.px(16)
        if g.tex then panel:drawTextureScaledAspect(g.tex, lx, cy + math.floor((rowH - isz) / 2), isz, isz, 1, 1, 1, 1) end
        local where = g.where or ""
        local whereW = tm:MeasureStringX(T.fontF1, where)
        local nameMax = rx - addW - T.px(8) - whereW - T.px(8) - (lx + isz + T.px(6))
        local nstr = ZeD.CraftingCore.truncText(g.name .. " (" .. tostring(#g.items) .. ")", T.fontF2, nameMax)
        panel:drawText(nstr, lx + isz + T.px(6), cy + math.floor((rowH - tm:getFontHeight(T.fontF2)) / 2),
            T.text.r, T.text.g, T.text.b, T.text.a, T.fontF2)
        A.drawTextRight(panel, where, rx - addW - T.px(8), cy + math.floor((rowH - tm:getFontHeight(T.fontF1)) / 2), T.fontF1, T.textDim)
        local ay = cy + math.floor((rowH - bh) / 2)
        M.drawButton(panel, rx - addW, ay, addW, bh, addL, "default", false, nil,
            { hover = hov(rx - addW, ay, addW, bh), focus = (fid == id) or nil })
        zones[#zones + 1] = { type = "mAdd", fid = id, group = g, x = rx - addW, y = ay, w = addW, h = bh }
        cy = cy + rowH   -- (no line under it: it lay between one Add and the next. Place 10, the director's pick, Dec 24 2026)
    end

    panel:clearStencilRect()
    if needsScroll then scroll:draw(panel) end

    -- Station dropdown overlay last
    ST.drawDropdownFor(panel, state, player, fid, "craft")
end

-- ----------------------------------------------------------------------------
-- INPUT
-- ----------------------------------------------------------------------------
local function hit(z, x, y) return x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h end

--- Run a hit zone's action: take one, take all, add, or start / stop the cycle.
local function activate(player, st, z)
    if z.type == "mInRemove" then SM.take(player, st, { z.entry })
    elseif z.type == "mOutTake" then SM.take(player, st, { z.entry })
    elseif z.type == "mTakeAll" then SM.take(player, st, st._md and st._md.outputs or {})
    elseif z.type == "mAdd" then SM.add(player, st, z.group)
    elseif z.type == "mStart" then
        -- (QA's release test, Nov 18 2026: a press read the drawn flag, which can lag the drying logic by up to
        -- REFRESH frames, so a running rack took Start again and never offered Stop. The live state decides.)
        if call(st.comp, "isRunning") then SM.stop(player, st)
        elseif z.enabled then SM.start(player, st) end
        dirty(st)
    end
end

--- A left click in the view: the header (select, open dropdown) first, then
--- the zones. Always handled — nothing falls through to the tab under it.
function SM.onClick(win, state, st, x, y)
    local player = win._playerObj
    if ST.viewHeaderClick(state, player, x, y) then return true end
    if ZeD.CraftingCore.barPress(state, x, y, state.scroll) then return true end   -- (its scroll bar: QA's craft1-2)
    if not ST.inView(state, y) then return true end   -- (a row scrolled out of sight takes no press)
    for _, z in ipairs(state.zones or {}) do
        if z.type ~= "stationDropdown" and hit(z, x, y) then
            activate(player, st, z)
            return true
        end
    end
    return true
end

--- The wheel scrolls the open dropdown, else the body. Always handled.
function SM.onMouseWheel(win, state, st, del, x, y)
    if state.stDropdownOpen then return ST.dropdownWheel(state, del) end
    if state.scroll and state.scroll.visible then state.scroll:handleMouseWheel(del) end
    return true
end

--- The controller's elements for this frame: the station select, then every
--- zone but the read-only drying slots, each activating as a click would.
function SM.buildFocusables(win, state, st)
    if ST.dropdownDrawn(state) then return ST.dropdownFocusables(state, win._playerObj, "craft") end
    local out = {}
    local sel = ST.selectFocusable(state)
    if sel then out[#out + 1] = sel end
    for _, z in ipairs(state.zones or {}) do
        if z.fid and z.type ~= "mInfo" then
            out[#out + 1] = {
                x = z.x, y = z.y, w = z.w, h = z.h, id = z.fid, craftKind = z.type, zone = z,
                onFocus = function(w, el) end,
                onActivate = function(w, el) activate(w._playerObj, st, el.zone) end,
            }
        end
    end
    ST.addLeaveCancel(out, win, "craft")
    return out
end

--- A key that changes when the machine's contents change shape or the body
--- scrolls; a new key makes the World window rebuild the controller's elements.
function SM.focusKey(win, state, st)
    local d = st._md
    if not d then return "m" end
    return "m" .. tostring(#d.waiting) .. "/" .. tostring(#d.drying) .. "/" .. tostring(#d.outputs) .. "/"
        .. tostring(#d.bag) .. "/" .. tostring(d.running) .. "/" .. tostring(state.scroll and state.scroll.scrollPos or 0)
end

print("[ZeD] StationMachine: drying rack view loaded")
return SM
