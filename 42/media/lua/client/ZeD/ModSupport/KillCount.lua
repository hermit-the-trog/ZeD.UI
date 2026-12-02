-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/KillCount.lua
-- ============================================================================
-- SUPPORT FOR KILLCOUNT (Workshop 2553809727, mod id KillCount). Client.
--
-- The mod keeps each character's kills by weapon group and by weapon (and its car kills by car model)
-- and shows them on a Kills tab it adds to the game's character info window. ZeD replaces that window,
-- so the tab never shows. Instead the Journal's Zombies Killed fold (JournalTab) reads the mod's tree:
--
--   a weapon group   folds open to its weapons, most kills first, by the game's item names
--                    (KillCountWeaponType.getWpnTypeDisplayName); the numbers are the mod's
--   Vehicle          folds open to the car models (the mod's "Vehicles" group)
--   Fire, Explosion  stay ZeD's own (KillTracker); the head's total stays KillTracker.total. A bomb's kills
--                    (an item that explodes) are left out of the mod's groups: the mod files them under Other,
--                    and they are the Explosion row's already
--   a group ZeD does not list (a modded weapon's own) gets a row of its own, by the mod's name
--   Not counted by KillCount   the difference when the mod's rows add up to less than the total
--                    (the mod added partway through a life), so the rows always add up
--
-- Multiplayer, with the mod's shareOnServer option on and other players' rows on the server: a
-- Player pop-up at the top of the fold (the character's own name first), "Include dead characters"
-- beside it with the mod's keepTrackOfDead option on (the mod's own words), and a Server line, the
-- mod's sum over everyone. Picking a player shows their rows. None of this shows alone (solo).
--
-- The mod's own file export is left as it is. Without the mod none of this file past the check runs
-- and the Journal is unchanged.
-- ============================================================================

local MOD_ID = "KillCount"

-- is the mod in the game's list of active mods? (a mod id may come with a leading backslash)
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end

if not modOn() then
    print("[ZeD] KillCount support: the mod is off, nothing changes")
    return
end

ZeD = ZeD or {}
ZeD.KillCount = {}
local K = ZeD.KillCount

local VEH = "Vehicles"   -- the mod's car group (KillCountWeaponType.VEHICLE_CATEGORY)
local PICK_ID = "journal:__kcpick"
local DEAD_ID = "journal:__kcdead"

--- The mod's code is loaded (its shared and client files define these).
function K.on()
    return KCShared ~= nil and KCShared.getLocalKills ~= nil and KillCountWeaponType ~= nil
end

-- the mod's name for a weapon (or a car model), the type itself when it has none
local function wpnName(t, cat)
    local ok, s = pcall(KillCountWeaponType.getWpnTypeDisplayName, t, cat)
    if ok and s ~= nil and tostring(s) ~= "" then return tostring(s) end
    return tostring(t)
end

-- the mod's name for a group
local function catName(cat)
    local ok, s = pcall(KillCountWeaponType.getWpnCategoryDisplayName, cat)
    if ok and s ~= nil and tostring(s) ~= "" then return tostring(s) end
    return tostring(cat)
end

-- a row the mod can read (as its ISCharacterKills.isUsableRow)
local function usable(d)
    return type(d) == "table" and type(d.WeaponCategory) == "table"
end

local function countOf(struct)
    if type(struct) ~= "table" then return 0 end
    return tonumber(struct.count) or 0
end

local function byCount(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return a.label < b.label
end

-- A weapon type that explodes (a pipe bomb, an aerosol bomb): the mod files its kills under the bomb's group
-- (Other), and ZeD's Explosion row counts them too (QA's kcb check, Dec 2 2026: one bomb, three kills, shown
-- twice). The script item keeps its explosion numbers to itself (no getter), so one copy of the item is made
-- and asked, once per type, the test KillTracker's Explosion row uses (isRealExplosive): power or range above 0.
local _boom = {}
local function explodes(t, cat)
    if cat == VEH then return false end
    t = tostring(t)
    local v = _boom[t]
    if v ~= nil then return v end
    v = false
    pcall(function()
        local sm = ScriptManager and ScriptManager.instance
        local s = sm and sm:getItem(t)
        local it = s and instanceItem and instanceItem(s:getFullName())
        if it and it.getExplosionPower then
            v = ((it:getExplosionPower() or 0) > 0) or ((it.getExplosionRange and it:getExplosionRange() or 0) > 0)
        end
    end)
    _boom[t] = v
    return v
end
K._explodes = explodes

-- one group's weapons, most kills first, and its count; a bomb's kills left out of both (they are the
-- Explosion row's)
local function itemsOf(cat, struct)
    local out = {}
    local n0 = countOf(struct)
    if type(struct) ~= "table" or type(struct.WeaponType) ~= "table" then return out, n0 end
    local bombs = 0
    for t, n in pairs(struct.WeaponType) do
        n = tonumber(n)
        if n and n > 0 then
            if explodes(t, cat) then bombs = bombs + n
            else out[#out + 1] = { label = wpnName(t, cat), count = n } end
        end
    end
    table.sort(out, byCount)
    return out, math.max(0, n0 - bombs)
end

local function options()
    return SandboxVars and SandboxVars.KillCount or nil
end

-- the other players' rows the server shares (multiplayer, shareOnServer on), else nil
local function shared()
    local o = options()
    if not (isClient() and o and o.shareOnServer) then return nil end
    local ok, gmd = pcall(KCShared.getModData)
    if ok and type(gmd) == "table" then return gmd end
    return nil
end

-- the Server line: the character's own count plus every other row's groups (the mod's computeServerKills)
local function serverTotal(playerObj, me, gmd)
    local n = playerObj:getZombieKills() or 0
    for name, d in pairs(gmd) do
        if tostring(name) ~= me and usable(d) then
            for _, s in pairs(d.WeaponCategory) do
                if type(s) == "table" and type(s.count) == "number" then n = n + s.count end
            end
        end
    end
    return n
end

-- the Player pop-up's names (own first, the others by name; a dead character's name has a dot and
-- shows only with "Include dead characters" ticked), or nil when no one else is on the server
local function picker(playerObj, win, gmd)
    if not gmd then return nil end
    local me = tostring(playerObj:getUsername() or "")
    local keepDead = options().keepTrackOfDead and true or false
    local withDead = keepDead and win._kcDead and true or false
    local others, any = {}, false
    for name, d in pairs(gmd) do
        name = tostring(name)
        if name ~= me and usable(d) then
            any = true
            if withDead or not string.find(name, ".", 1, true) then others[#others + 1] = name end
        end
    end
    if not any then return nil end
    table.sort(others)
    local names = { me }
    for i = 1, #others do names[#names + 1] = others[i] end
    local sel = 1
    for i = 2, #names do
        if names[i] == win._kcPick then sel = i end
    end
    if sel == 1 then win._kcPick = nil end   -- (the one picked left the list: back to the character's own)
    return { names = names, sel = sel, keepDead = keepDead, dead = withDead,
             server = serverTotal(playerObj, me, gmd) }
end

--- The fold's rows from the mod's tree, for the Journal (gatherData, every 250 ms).
-- zk: KillTracker's rows; total: KillTracker.total; order: the Journal's weapon groups { key, tr }.
-- @return { total, rows = { {kind = "dot" | "group" | "line", ...} }, picker }
function K.view(playerObj, win, zk, total, order)
    if not (playerObj and win) then return nil end
    local T = ZeD.T
    local gmd = shared()
    local pk = picker(playerObj, win, gmd)
    win._kcPicker = pk
    local own = not (pk and pk.sel > 1)
    local tree
    if own then
        local ok, t = pcall(KCShared.getLocalKills, playerObj)
        tree = ok and t or nil
    else
        tree = gmd[pk.names[pk.sel]]
    end
    local cats = usable(tree) and tree.WeaponCategory or {}

    local rows, sum = {}, 0
    local function group(key, label, skipEmpty)
        local items, n = itemsOf(key, cats[key])
        if skipEmpty and n == 0 and #items == 0 then return end
        sum = sum + n
        rows[#rows + 1] = { kind = "group", key = key, label = label, count = n, items = items,
                            id = "journal:__kgrp:" .. tostring(key) }
    end
    if own then
        local f = zk and zk.fire or 0
        sum = sum + f
        rows[#rows + 1] = { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillFire"), count = f, color = T.warning }
    end
    group(VEH, ZeD.tr("UI_ZeD_Journal_KillVehicle"))
    if own then
        local e = zk and zk.explosion or 0
        sum = sum + e
        rows[#rows + 1] = { kind = "dot", label = ZeD.tr("UI_ZeD_Journal_KillExplosion"), count = e, color = T.danger }
    end
    local listed = { [VEH] = true }
    for _, def in ipairs(order) do
        listed[def.key] = true
        group(def.key, ZeD.tr(def.tr))
    end
    -- a group ZeD does not list (a modded weapon's own), by the mod's name
    local extra = {}
    for key in pairs(cats) do
        if not listed[tostring(key)] then extra[#extra + 1] = { key = tostring(key), label = catName(key), count = 0 } end
    end
    table.sort(extra, function(a, b) return a.label < b.label end)
    -- (one only of bombs is left out whole: its kills are the Explosion row's)
    for _, e in ipairs(extra) do group(e.key, e.label, true) end

    local headTotal = sum
    if own then
        headTotal = total or sum
        if headTotal > sum then
            rows[#rows + 1] = { kind = "line", label = ZeD.tr("UI_ZeD_Journal_KillNotCounted"), count = headTotal - sum }
        end
    end
    return { total = headTotal, rows = rows, picker = pk }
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
