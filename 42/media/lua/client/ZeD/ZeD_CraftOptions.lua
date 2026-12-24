-- ZeD-UI/42/media/lua/client/ZeD/ZeD_CraftOptions.lua
-- ============================================================================
-- A MOD'S CRAFTING CHOICES, AT THE FOOT OF THE CRAFT TAB'S RECIPE (client; Dec 13 2026, 1.2)
-- Some mods put a choice in the game's crafting window: where finished things go (Craft Output Destination), what a
-- home zone does (Zone Crafting). ZeD's Craft tab stands in for that window, so the choice sits on ZeD's recipe card,
-- under Outputs. The director picked it from ZeDUI/mockups/v12_pick_craft_output.png.
--
-- A support file adds one: CO.add(id, read). read(playerObj) is asked each frame a recipe is open and gives nil
-- (nothing to show) or { title =, rows = }:
--   title   words of a section head that folds (none: the rows stand alone)
--   rows    each one of
--     { kind = "list",  id =, label =, help =, choices = { { id =, label = }, ... }, active = a choice's id, pick = fn(id), disabled = }
--     { kind = "check", id =, label =, help =, on =, press = fn(), disabled = }
--
-- The list opens under its box, or over it when there is no room, MAX_VIS rows at a time; the wheel and the
-- controller scroll it. CraftingCore calls in: height and draw (the card), drawList, listClick, wheel, stops, listStops.
-- A mod's error is printed once, and after FAILS of them its choices are left off.
--
-- Test: ZeDUI/tools/qa/craft_options_sim.lua
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"

ZeD = ZeD or {}
ZeD.CraftOptions = ZeD.CraftOptions or {}
local CO = ZeD.CraftOptions

local FAILS   = 3
local MAX_VIS = 10
local LIST_H  = 20   -- a choice's row (design px)
local NO_FOCUS = {}  -- (the controller's mark with nothing to add)

CO.sources = CO.sources or {}

local fails = {}
-- (printed here: another mod's error does not count toward ZeD's safe mode)
local function failed(id, err)
    fails[id] = (fails[id] or 0) + 1
    if fails[id] == 1 then print("[ZeD] CraftOptions: " .. tostring(id) .. ": " .. tostring(err)) end
end

function CO.add(id, read)
    for _, s in ipairs(CO.sources) do if s.id == id then s.read = read; return end end
    CO.sources[#CO.sources + 1] = { id = id, read = read }
end

local function rowH() return ZeD.T.px(ZeD.CraftingCore.ROW_H) end
local function boxH() return ZeD.T.px(24) end
-- the room under a title row's line, so the first row's box stands 6u clear of it (punch 351)
local function underHead(spec) return ZeD.T.px(spec.rows[1].kind == "list" and 3 or 1) end

--- What the card needs at its foot, in px (0: no mod's choices). Keeps the specs on state for CO.draw.
function CO.height(state, config, playerObj, w)
    state._modOpts = nil
    if #CO.sources == 0 or config.prefix ~= "craft" or config.readOnly or not playerObj then return 0 end
    local T = ZeD.T
    local room = math.max(T.px(40), w - T.sp.scrollbarW - T.px(24) - T.px(6) - T.checkboxSz - T.px(8))
    local out, h = nil, 0
    for _, s in ipairs(CO.sources) do
        if (fails[s.id] or 0) < FAILS then
            local ok, spec = pcall(s.read, playerObj)
            if not ok then failed(s.id, spec)
            elseif spec and spec.rows and #spec.rows > 0 then
                out = out or {}
                spec.src = s.id
                out[#out + 1] = spec
                h = h + T.px(6)
                if spec.title then h = h + T.px(20) end
                if not (spec.title and state._modFold and state._modFold[s.id]) then
                    if spec.title then h = h + underHead(spec) end
                    for _, r in ipairs(spec.rows) do
                        if r.kind == "list" then r._h = boxH() + T.px(6)
                        else
                            r._lines = ZeD.Atoms.wrapText(r.label, T.fontF2, room)
                            if type(r._lines) ~= "table" or #r._lines == 0 then r._lines = { r.label } end
                            r._h = math.max(rowH(), #r._lines * (T.fontF2H + T.px(1)) + T.px(5))
                        end
                        h = h + r._h
                    end
                end
            end
        end
    end
    state._modOpts = out
    return h
end

local function focused(state, id) return state._gpFocusedId == "craft:opt:" .. id end
local function inside(mx, my, x, y, w, h) return mx >= x and mx < x + w and my >= y and my < y + h end

--- Draws them from y down, inside the card's clip, with a zone each ("modOpt", "modOptHead").
function CO.draw(panel, x, y, w, state, mx, my)
    local specs = state._modOpts
    state._optBox = nil
    if not specs then return y end
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local zones = state.zones
    if state._optOpen then mx, my = -1, -1 end   -- (the open list has the pointer)
    for _, spec in ipairs(specs) do
        y = y + T.px(6)
        local open = true
        if spec.title then
            open = not (state._modFold and state._modFold[spec.src])
            local hh = T.px(20)
            local o = state._modHeadOpts or {}
            state._modHeadOpts = o
            o.focus = focused(state, spec.src) and NO_FOCUS or nil
            o.hover, o.bleedLeft, o.h, o.inset, o.noArrow = inside(mx, my, x, y, w, hh), T.px(6), hh, 0, nil
            M.drawCategoryRow(panel, x + T.px(6), y, w - T.px(6), spec.title, nil, open, o)
            zones[#zones + 1] = { type = "modOptHead", id = spec.src, x = x, y = y, w = w, h = hh, _scrolled = true }
            y = y + hh + (open and underHead(spec) or 0)
        end
        for _, r in ipairs(open and spec.rows or {}) do
            local id = spec.src .. ":" .. tostring(r.id)
            local left, right = x + T.px(24), x + w - T.px(6)
            if r.kind == "list" then
                local bh = boxH()
                local by = y + T.px(3)
                local lw = math.min(ZeD.TM:MeasureStringX(T.fontF2, r.label), math.floor((right - left) * 0.5))
                local bx = left + lw + T.px(8)
                local c = r.disabled and T.textDim or T.text
                panel:drawText(A.truncateText(r.label, T.fontF2, lw), left, by + math.floor((bh - T.fontF2H) / 2), c.r, c.g, c.b, c.a or 1, T.fontF2)
                local hov = not r.disabled and inside(mx, my, bx, by, right - bx, bh)
                local value = ""
                for _, ch in ipairs(r.choices) do if ch.id == r.active then value = ch.label; break end end
                ZeD.Stations.drawSelect(panel, bx, by, right - bx, bh, nil, value, false, focused(state, id), hov, r.disabled)
                if hov and r.help then ZeD.Help.set(panel, r.help) end
                if not r.disabled then
                    zones[#zones + 1] = { type = "modOpt", id = id, row = r, x = bx, y = by, w = right - bx, h = bh, _scrolled = true }
                end
                if state._optOpen == id then state._optBox = { row = r, x = bx, y = by, w = right - bx, h = bh } end
            else
                local cb = T.checkboxSz
                local step = T.fontF2H + T.px(1)
                local hov = not r.disabled and inside(mx, my, left, y, right - left, r._h)
                local onF = focused(state, id) and ZeD.Focus.mark(panel, left - T.px(4), y, right - left + T.px(4), r._h) or false
                A.drawCheckbox(panel, left, y + math.floor((rowH() - cb) / 2), r.on and true or false, hov, r.disabled)
                local c = onF and T.textOnFocus or T.text
                local a = (c.a or 1) * (r.disabled and T.disabledAlpha or 1)
                local ty = y + math.floor((rowH() - T.fontF2H) / 2)
                for i, l in ipairs(r._lines) do
                    panel:drawText(l, left + cb + T.px(8), ty + (i - 1) * step, c.r, c.g, c.b, a, T.fontF2)
                end
                if hov and r.help then ZeD.Help.set(panel, r.help) end
                if not r.disabled then
                    zones[#zones + 1] = { type = "modOpt", id = id, row = r, x = left, y = y, w = right - left, h = r._h, _scrolled = true }
                end
            end
            y = y + r._h
        end
    end
    return y
end

-- ---------------------------------------------------------------------------
-- the open list
-- ---------------------------------------------------------------------------
local function activeIdx(row)
    for i, ch in ipairs(row.choices) do if ch.id == row.active then return i end end
    return 1
end

function CO.isOpen(state) return state._optOpen ~= nil end
--- Shuts it; the controller goes back to its box.
function CO.close(state)
    if not state._optOpen then return end
    state._gpReturnTo = "opt:" .. state._optOpen
    state._optOpen, state._optGeo, state._optBox = nil, nil, nil
end

local function visible(state, n)
    local g = state._optGeo
    return math.min(n, g and g.vis or MAX_VIS)
end
local function scrollTo(state, i, n)
    local vis = visible(state, n)
    local off = state._optOff or 0
    if i - 1 < off then off = i - 1 elseif i > off + vis then off = i - vis end
    state._optOff = math.max(0, math.min(math.max(0, n - vis), off))
end

--- A press on a row: a box opens its list, a check asks the mod.
function CO.press(state, z)
    local r = z.row
    if not r or r.disabled then return end
    if ZeD.uiSound then ZeD.uiSound("UIActivateButton") end
    if r.kind == "list" then
        state._optOpen, state._optGeo, state._optOff = z.id, nil, 0
        state.sortMenuOpen, state.showMenuOpen, state.catDropdownOpen, state.stDropdownOpen = false, false, false, false
        scrollTo(state, activeIdx(r), #r.choices)
    else
        local ok, err = pcall(r.press)
        if not ok then failed(z.id, err) end
    end
end
function CO.fold(state, id)
    state._modFold = state._modFold or {}
    state._modFold[id] = not state._modFold[id]
end

local function pick(state, row, choice)
    CO.close(state)
    if ZeD.uiSound then ZeD.uiSound("UIActivateButton") end
    local ok, err = pcall(row.pick, choice.id)
    if not ok then failed(tostring(row.id), err) end
end

--- Draws the open list, over everything of the tab: top and bottom are the room it has. Its box gone (the recipe shut, the
--- section folded): it shuts.
function CO.drawList(panel, win, state, top, bottom)
    if not state._optOpen then return end
    local b = state._optBox
    if not b or #b.row.choices == 0 then CO.close(state); return end
    local T, A = ZeD.T, ZeD.Atoms
    local rh, n = T.px(LIST_H), #b.row.choices
    local under, over = math.floor((bottom - b.y - b.h) / rh), math.floor((b.y - top) / rh)
    local want = math.min(n, MAX_VIS)
    local down = under >= want or under >= over
    local vis = math.max(1, math.min(want, down and under or over))
    local g = state._optGeo or {}
    local first = state._optGeo == nil
    state._optGeo = g
    g.row, g.vis, g.rowH = b.row, vis, rh
    g.x, g.w, g.h = b.x, b.w, vis * rh
    g.y = down and (b.y + b.h) or (b.y - g.h)
    if first then scrollTo(state, activeIdx(b.row), n) end
    local off = math.max(0, math.min(n - vis, state._optOff or 0))
    state._optOff = off

    A.drawHardShadow(panel, g.x, g.y, g.w, g.h)
    panel:setStencilRect(g.x, g.y, g.w, g.h)
    local bg = T.surf1
    panel:drawRect(g.x, g.y, g.w, g.h, 1, bg.r, bg.g, bg.b)
    local more = n > vis
    for v = 1, vis do
        local ch = b.row.choices[off + v]
        local ry = g.y + (v - 1) * rh
        if ch.id == b.row.active then panel:drawRect(g.x, ry, g.w, rh, T.selectionA, T.accent.r, T.accent.g, T.accent.b) end
        if A.mouseIn(panel, g.x, ry, g.w, rh) then
            local hv = T.hover
            panel:drawRect(g.x, ry, g.w, rh, hv.a or 1, hv.r, hv.g, hv.b)
        end
        local onF = focused(state, "row:" .. (off + v)) and ZeD.Focus.mark(panel, g.x, ry, g.w, rh) or false
        local c = onF and T.textOnFocus or T.text
        panel:drawText(A.truncateText(ch.label, T.fontF2, g.w - T.px(more and 22 or 12)), g.x + T.px(6), ry + math.floor((rh - T.fontF2H) / 2), c.r, c.g, c.b, c.a or 1, T.fontF2)
    end
    if more then
        local ax = g.x + g.w - T.px(12)
        if off > 0 then A.drawTriangleUp(panel, ax, g.y + T.px(4), T.px(6), T.textSec) end
        if off < n - vis then A.drawTriangleDown(panel, ax, g.y + g.h - T.px(10), T.px(6), T.textSec) end
    end
    panel:drawRectBorder(g.x, g.y, g.w, g.h, T.borderS.a, T.borderS.r, T.borderS.g, T.borderS.b)
    panel:clearStencilRect()

    local Pp = ZeD.Popups
    if Pp then
        local po = Pp.opts(state, "craft:opt", CO.isOpen, (win and win.playerNum) or 0)
        Pp.shownAt(po.key, panel, CO.close, po, g.x, g.y, g.w, g.h, b.x, b.y, b.w, b.h)
    end
end

--- A press while the list is open: a choice, or it shuts. Always taken.
function CO.listClick(state, x, y)
    local g = state._optGeo
    if g and inside(x, y, g.x, g.y, g.w, g.h) then
        local ch = g.row.choices[(state._optOff or 0) + math.floor((y - g.y) / g.rowH) + 1]
        if ch then pick(state, g.row, ch); return true end
    end
    CO.close(state)
    return true
end

--- The wheel while the list is open (positive: down).
function CO.wheel(state, del)
    local g = state._optGeo
    if not g then return end
    state._optOff = math.max(0, math.min(#g.row.choices - g.vis, (state._optOff or 0) + (del > 0 and 1 or -1)))
end

--- The open list's rows as the controller's stops, every one of them: landing on one out of view scrolls to it.
function CO.listStops(state)
    local g, els = state._optGeo, {}
    if not g then return els end
    local off = state._optOff or 0
    for i, ch in ipairs(g.row.choices) do
        local v = i - off
        els[i] = {
            x = g.x, y = g.y + (v - 1) * g.rowH, w = g.w, h = g.rowH,
            id = "craft:opt:row:" .. i, craftKind = "modOptRow",
            offscreen = (v < 1 or v > g.vis) or nil,
            onFocus = function() scrollTo(state, i, #g.row.choices) end,
            onActivate = function() pick(state, g.row, ch) end,
            onCancel = function() CO.close(state); return true end,
        }
        if ch.id == g.row.active then els._focusIdx = i end
    end
    els._menuRows = true
    return els
end

--- One of the card's zones as a controller stop. follow: scrolls the card to the stop.
function CO.stop(state, z, follow)
    local head = z.type == "modOptHead"
    return {
        x = z.x, y = z.y, w = z.w, h = z.h,
        id = "craft:opt:" .. z.id, craftKind = z.type, isDisclosure = head or nil,
        onFocus = function(_, el) follow(state, el) end,
        onActivate = function() if head then CO.fold(state, z.id) else CO.press(state, z) end end,
    }
end

--- What moves the stops, for the World window's rebuild key.
function CO.key(state)
    local n = 0
    for _, z in ipairs(state.zones or {}) do if z.type == "modOpt" or z.type == "modOptHead" then n = n + 1 end end
    return n .. ":" .. tostring(state._optOpen) .. ":" .. tostring(state._optOff or 0) .. ":" .. tostring(state._optGeo and state._optGeo.y)
end

return CO
