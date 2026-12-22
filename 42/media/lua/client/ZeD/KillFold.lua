-- ZeD-UI/42/media/lua/client/ZeD/KillFold.lua
-- ============================================================================
-- THE JOURNAL'S KILLS FOLD -- client. Under the Zombies Killed head: Fire, Vehicle and Explosion, then each
-- weapon group, which folds open to the weapons that made its kills, most first, by the game's item names.
--
-- The rows are a view { total, rows = { {kind = "dot" | "group" | "line", ...} }, picker }:
--   ownView     ZeD's own count (KillTracker: ZeD_Kills.items keeps each weapon's kills under its group). A
--               group's kills from before the weapons were kept are one line, Weapon not noted, so its
--               weapons add up to the group.
--   KillCount   with that mod on, its tree instead (ModSupport/KillCount.lua K.view), its Player pop-up too.
-- Everything below the view (the stops, the clicks, the drawing, the Player list) serves both.
-- ============================================================================

ZeD = ZeD or {}
ZeD.KillFold = ZeD.KillFold or {}
local K = ZeD.KillFold

local PICK_ID = "journal:__kcpick"
local DEAD_ID = "journal:__kcdead"

-- a weapon's name: the game's item name, cached per type (the type itself when the game has none)
local _names = {}
local function itemName(full)
    local s = _names[full]
    if s then return s end
    local ok, n = pcall(function() return getItemNameFromFullType(full) end)
    s = (ok and n ~= nil and tostring(n) ~= "") and tostring(n) or tostring(full)
    _names[full] = s
    return s
end
K._itemName = itemName

local function byCount(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return a.label < b.label
end

--- The fold's rows from ZeD's own count, for the Journal (gatherData, every 250 ms).
-- zk: KillTracker.data's rows; total: KillTracker.total; order: the Journal's weapon groups { key, tr }.
function K.ownView(zk, total, order)
    local T = ZeD.T
    zk = zk or {}
    local weapon, items = zk.weapon or {}, type(zk.items) == "table" and zk.items or {}
    local rows = {
        { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillFire"), count = zk.fire or 0, color = T.warning },
        { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillVehicle"), count = zk.vehicle or 0, color = T.info },
        { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillExplosion"), count = zk.explosion or 0, color = T.danger },
    }
    local rest = ZeD.KillTracker.unsorted(zk, total)   -- (a kill no row took: under Other. QA's hunt c11-B6)
    for _, def in ipairs(order) do
        local n = (tonumber(weapon[def.key]) or 0) + (def.key == "Other" and rest or 0)
        local list, sum = {}, 0
        for full, c in pairs(items[def.key] or {}) do
            c = tonumber(c)
            if c and c > 0 then
                list[#list + 1] = { label = itemName(full), count = c }
                sum = sum + c
            end
        end
        table.sort(list, byCount)
        -- (kills counted before the weapons were kept: one line, last)
        if #list > 0 and n > sum then list[#list + 1] = { label = ZeD.tr("UI_ZeD_Journal_KillNotNoted"), count = n - sum } end
        rows[#rows + 1] = { kind = "group", key = def.key, label = ZeD.tr(def.tr), count = n, items = list,
                            id = "journal:__kgrp:" .. tostring(def.key) }
    end
    return { total = total, rows = rows }
end

-- ============================================================================
-- STATE (on the Character window)
--   _kcOpen       group key -> folded open
--   _kcPick       the picked player's name (nil: the character's own)
--   _kcDead       "Include dead characters" ticked
--   _kcListOpen   the Player list open
--   _kcZones      this frame's stops in the fold; _kcListZones the open list's rows
--   _kcFoldH      the fold's drawn height (the page's next height estimate)
-- ============================================================================

--- The Player list open (it holds the controller alone, and the click that lands outside it shuts it).
function K.listOpen(win)
    return win and win._kcListOpen and win._kcListZones ~= nil and true or false
end

function K.shutList(win)
    if win then win._kcListOpen = false; win._kcListZones = nil end
end

local function refresh(win)
    win._journalCache = nil
end

--- A stop in the fold pressed (a click or A).
function K.activate(win, z)
    if not (win and z) then return end
    if z.kind == "group" then
        win._kcOpen = win._kcOpen or {}
        win._kcOpen[z.key] = not win._kcOpen[z.key]
    elseif z.kind == "box" then
        win._kcListOpen = true
        win._kcListZones = nil   -- (its rows come with its first drawing)
    elseif z.kind == "dead" then
        win._kcDead = not win._kcDead
    end
    refresh(win)
end

--- A player picked from the list (i: its row).
function K.pick(win, i)
    local pk = win and win._kcPicker
    local name = pk and pk.names[i]
    win._kcPick = (name and i > 1) and name or nil
    K.shutList(win)
    win._kcLand = PICK_ID
    refresh(win)
end

local function inside(z, x, y)
    return z and x >= z.x and x < z.x + z.w and y >= z.y and y < z.y + z.h
end

--- A click on the Journal page: true when the fold took it. An open list takes every click: a row
-- picks, anything else shuts it.
function K.onClick(win, x, y)
    if not win then return false end
    if win._kcListOpen then
        for _, z in ipairs(win._kcListZones or {}) do
            if inside(z, x, y) then K.pick(win, z.idx); return true end
        end
        K.shutList(win)
        return true
    end
    for _, z in ipairs(win._kcZones or {}) do
        if inside(z, x, y) then K.activate(win, z); return true end
    end
    return false
end

--- The controller's stops: the open list's rows alone (modal; B shuts it), else the fold's.
function K.focusables(win)
    local out = {}
    if not win then return out end
    if K.listOpen(win) then
        local sel = win._kcPicker and win._kcPicker.sel or 1
        for _, z in ipairs(win._kcListZones) do
            out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = z.id,
                onFocus = function() end,
                onActivate = function(w) K.pick(w, z.idx) end,
                onCancel = function(w) K.shutList(w); w._kcLand = PICK_ID end }
            if z.idx == sel then out._focusIdx = #out end
        end
        if #out > 0 then out._menuRows = true end
        return out
    end
    for _, z in ipairs(win._kcZones or {}) do
        out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = z.id,
            isDisclosure = (z.kind == "group") or nil,
            onFocus = function() end,
            onActivate = function(w) K.activate(w, z) end }
    end
    return out
end

--- Where the focus lands after a pick or B (the Player box), once.
function K.takeLand(win)
    local id = win and win._kcLand
    if win then win._kcLand = nil end
    return id
end

--- The fold, open, under the Zombies Killed head. H: the Journal's helpers { help, focusOf, hoverIn }.
-- vy0, vy1: the log's view (the pointer counts only inside it). @return the y under it
function K.drawFold(panel, win, kc, x, y, w, vy0, vy1, H)
    local T, A, M, tm = ZeD.T, ZeD.Atoms, ZeD.Molecules, ZeD.TM
    local zones = {}
    win._kcZones = zones
    win._kcView0, win._kcView1 = vy0, vy1
    local curY = y
    local gap = T.sp.rowGap

    -- the Player pop-up, "Include dead characters" beside it, then the Server line
    local pk = kc.picker
    win._kcBox = nil
    if pk then
        local rowH = T.px(20)
        local bh = rowH - T.px(4)
        local label = ZeD.tr("UI_ZeD_Journal_KillPlayer", pk.names[pk.sel] or "")
        local bw = math.min(w, M.popupMenuW(label))
        local by = curY + T.px(2)
        local bHover = not win._kcListOpen and H.hoverIn(panel, x, by, bw, bh, vy0, vy1)
        if bHover then H.help(win, ZeD.tr("UI_ZeD_Journal_HelpKillPlayer")) end
        M.drawPopupMenu(panel, x, by, bw, bh, label, bHover or win._kcListOpen, H.focusOf(win, PICK_ID))
        local box = { x = x, y = by, w = bw, h = bh, id = PICK_ID, kind = "box" }
        zones[#zones + 1] = box
        win._kcBox = box
        if pk.keepDead then
            local font = T.fontF1
            local words = getText("UI_KCIncludeDead")
            local cb = T.checkboxSz
            local cx = x + bw + T.px(10)
            local cw = cb + T.px(4) + tm:MeasureStringX(font, words)
            local dHover = not win._kcListOpen and H.hoverIn(panel, cx, by, cw, bh, vy0, vy1)
            if dHover then H.help(win, ZeD.tr("UI_ZeD_Journal_HelpKillDead")) end
            local df = H.focusOf(win, DEAD_ID)
            local onFocus = df and ZeD.Focus and ZeD.Focus.mark and ZeD.Focus.mark(panel, cx - T.px(2), by, cw + T.px(4), bh, df)
            A.drawCheckbox(panel, cx, by + math.floor((bh - cb) / 2), pk.dead, dHover)
            local tc = onFocus and T.textOnFocus or T.text
            panel:drawText(words, cx + cb + T.px(4), by + math.floor((bh - tm:getFontHeight(font)) / 2),
                tc.r, tc.g, tc.b, tc.a or 1, font)
            zones[#zones + 1] = { x = cx, y = by, w = cw, h = bh, id = DEAD_ID, kind = "dead" }
        end
        curY = curY + rowH + gap
        local rh = M.drawStatRow(panel, x, curY, w, getText("UI_chat_server_chat_title_id"), tostring(pk.server or 0))
        curY = curY + rh + gap
    end

    local open = win._kcOpen or {}
    win._kcOpen = open
    local indent = T.sp.md
    for _, r in ipairs(kc.rows) do
        local rh
        if r.kind == "dot" then
            rh = M.drawStatRowDot(panel, x, curY, w, r.label, tostring(r.count), r.color)
        elseif r.kind == "line" then
            rh = M.drawStatRow(panel, x, curY, w, r.label, tostring(r.count))
        else
            local has = #r.items > 0
            local isOpen = has and open[r.key] and true or false
            local ch = T.px(15)
            local hov = has and not win._kcListOpen and H.hoverIn(panel, x, curY, w, ch, vy0, vy1)
            if hov then H.help(win, ZeD.tr(isOpen and "UI_ZeD_Journal_HelpKillGroupHide" or "UI_ZeD_Journal_HelpKillGroupShow")) end
            local opts = { hover = hov, focus = has and H.focusOf(win, r.id) or nil, h = ch }
            if not has then
                -- (no arrow: its words line up with the arrowed rows')
                opts.noArrow = true
                opts.inset = T.px(6) + math.min(T.px(8), ch - T.px(4)) + T.px(4)
            end
            rh = M.drawCategoryRow(panel, x, curY, w, r.label, r.count, isOpen, opts)
            if has then zones[#zones + 1] = { x = x, y = curY, w = w, h = rh, id = r.id, kind = "group", key = r.key } end
            if isOpen then
                curY = curY + rh + gap
                for i, it in ipairs(r.items) do
                    local ih = M.drawStatRow(panel, x + indent, curY, w - indent, it.label, tostring(it.count))
                    curY = curY + ih + (i < #r.items and gap or 0)
                end
                rh = 0
            end
        end
        curY = curY + rh + gap
    end
    win._kcFoldH = curY - y
    return curY
end

--- The open Player list, drawn last over the log (its top-left at the box's bottom-left).
function K.drawList(panel, win)
    if not (win and win._kcListOpen) then return end
    local box, pk = win._kcBox, win._kcPicker
    if not (box and pk) then K.shutList(win); return end
    local M = ZeD.Molecules
    local modes = {}
    for i, n in ipairs(pk.names) do modes[i] = { id = i, label = n } end
    -- the pointer's row (last frame's rows) and the controller's
    local hz, fparts = nil, nil
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local F = ZeD.Input and ZeD.Input.Focus
    for _, z in ipairs(win._kcListZones or {}) do
        if inside(z, mx, my) then hz = z.idx end
        if F and F.isFocused and F.isFocused(win, nil, z.id) then fparts = { [z.idx] = true } end
    end
    -- under the box; above it when it would run past the log's foot and there is room above
    local ly = box.y + box.h
    local lh = M.popupListH(#modes)
    if win._kcView1 and ly + lh > win._kcView1 and box.y - lh >= (win._kcView0 or 0) then ly = box.y - lh end
    local _, _, zs = M.drawSortMenuList(panel, box.x, ly, modes, pk.sel, hz,
        { focusParts = fparts, minW = box.w, win = win })
    local rows = {}
    for i, z in ipairs(zs) do
        rows[i] = { x = z.x, y = z.y, w = z.w, h = z.h, idx = z.id, id = "journal:__kcrow:" .. tostring(z.id) }
    end
    win._kcListZones = rows
end
