-- ZeD-UI/42/media/lua/client/ZeD/TabFind.lua
-- ============================================================================
-- TAB FIND — client; the Find field in the heading of the Character window's
-- Skills and Equipment tabs, and the matching behind it.
-- Skills matches a skill's name and its group's name (a group that matches keeps
-- all its skills); a skill's Training materials row goes with the skill (book
-- titles are not matched). Equipment matches a worn or held item's name, its
-- slot's words and the body parts it covers (not the belt's hooks). Rows that don't
-- match are dimmed in place, never hidden, so nothing moves under the pointer;
-- the controller's hand skips them.
-- Each tab keeps its own text on the window (win._find): it stays while the
-- window is open, across tab switches, and goes with the window when it closes.
-- One thing to know: matches are worked out once per text (and again when the
-- tab's data refreshes) and kept; the tabs only look them up while they draw.
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.TabFind = ZeD.TabFind or {}
local F = ZeD.TabFind

local FIELD_W   = 200   -- the field's width at its widest (design units)
local FIELD_MIN = 64    -- narrower than this and the heading has no field
local DIM_A     = 0.65  -- a row that doesn't match: the window's base over it at this much

F.TABS = { "skills", "equip" }

-- ============================================================================
-- MATCHING (no drawing; ZeDUI/tools/qa/tab_search_sim.lua runs these as they are)
-- ============================================================================

-- Lower-cased words, kept: the same few hundred names come back every refresh
local _low, _lowN = {}, 0
local function low(s)
    if s == nil then return "" end
    local r = _low[s]
    if r then return r end
    r = string.lower(tostring(s))
    if _lowN > 4000 then _low, _lowN = {}, 0 end
    _low[s] = r
    _lowN = _lowN + 1
    return r
end
F.low = low

--- The typed text as it is matched: lower case, spaces trimmed off both ends; "" for none.
function F.norm(text)
    if text == nil or text == "" then return "" end
    local q = low(text)
    q = (string.gsub(q, "^%s+", ""))
    q = (string.gsub(q, "%s+$", ""))
    return q
end

--- Where q (already F.norm'ed, not empty) sits in s: its first and last place, or nil.
--- A plain find, so the typed text is never read as a pattern.
function F.find(s, q)
    if s == nil or q == nil or q == "" then return nil end
    return string.find(low(s), q, 1, true)
end

--- The Skills tab's matches for q over the tab's groups (each { name, skills = { { name } } })
--- and the Training materials rows (each { label, disp }). Returns
---   { q, total, shown, skill = { [name] = true }, group = { [group name] = skills kept },
---     groupHit = { [group name] = true }, train = { [label] = true } }
function F.matchSkills(cats, training, q)
    local r = { q = q, total = 0, shown = 0, skill = {}, group = {}, groupHit = {}, train = {} }
    for _, g in ipairs(cats or {}) do
        local gHit = F.find(g.name, q) ~= nil
        if gHit then r.groupHit[g.name] = true end
        local n = 0
        for _, s in ipairs(g.skills or {}) do
            r.total = r.total + 1
            -- a group whose name matches keeps every skill in it
            if gHit or F.find(s.name, q) then
                r.skill[s.name] = true
                n = n + 1
            end
        end
        r.group[g.name] = n
        r.shown = r.shown + n
    end
    -- a training row is a skill's books: kept by the skill's own name, or with the skill
    for _, t in ipairs(training or {}) do
        local disp = t.disp or t.label
        if F.find(disp, q) or r.skill[disp] then r.train[t.label] = true end
    end
    return r
end

--- One worn thing against q: "name" (its name holds the text), "slot" (one of the slot's
--- words does), or "covers" with the body parts it covers that hold the text; nil for none.
--- words: a string or a list of strings; parts: the body parts' names in the game's words.
function F.matchItem(name, words, parts, q)
    if F.find(name, q) then return "name" end
    if type(words) == "string" then
        if F.find(words, q) then return "slot" end
    elseif words then
        for _, w in ipairs(words) do
            if F.find(w, q) then return "slot" end
        end
    end
    local hits = nil
    for _, p in ipairs(parts or {}) do
        if F.find(p, q) then
            hits = hits or {}
            hits[#hits + 1] = p
        end
    end
    if hits then return "covers", hits end
    return nil
end

--- The Equipment list's matches for q over its groups (EquipmentTab.gatherData's: each
--- { id, slots = { { type, item } } }). wordsOf(slot) gives the slot's words, infoOf(item)
--- { name, parts }. Returns { q, worn, shown, hit = { [slot type] = "name" | "slot" | "covers" },
--- covers = { [slot type] = { part, ... } }, group = { [group id] = rows kept } }
--- (Only what is worn or held: the belt's hooks are not worn, and the Doll view leaves them out too.)
function F.matchEquip(groups, q, wordsOf, infoOf)
    local r = { q = q, worn = 0, shown = 0, hit = {}, covers = {}, group = {} }
    for _, g in ipairs(groups or {}) do
        local n = 0
        for _, s in ipairs(g.slots or {}) do
            if s.item then
                r.worn = r.worn + 1
                local inf = infoOf(s.item)
                local why, parts = F.matchItem(inf.name, wordsOf(s), inf.parts, q)
                if why then
                    r.hit[s.type] = why
                    if parts then r.covers[s.type] = parts end
                    n = n + 1
                    r.shown = r.shown + 1
                end
            end
        end
        r.group[g.id] = n
    end
    return r
end

--- The Doll view's matches for q: boxes = { { key = "doll:torso", words = "Torso",
--- items = { item, ... } } } (every layer of a slot counts). Returns { q, worn, shown,
--- hit = { [key] = why } }; a box with nothing in it never matches.
function F.matchBoxes(boxes, q, infoOf)
    local r = { q = q, worn = 0, shown = 0, hit = {}, covers = {}, group = {} }
    for _, b in ipairs(boxes or {}) do
        local items = b.items or {}
        if items[1] then
            r.worn = r.worn + 1
            local why = nil
            for _, it in ipairs(items) do
                local inf = infoOf(it)
                why = F.matchItem(inf.name, b.words, inf.parts, q)
                if why then break end
            end
            if why then
                r.hit[b.key] = why
                r.shown = r.shown + 1
            end
        end
    end
    return r
end

-- ============================================================================
-- WHAT A WORN ITEM IS CALLED AND COVERS (kept per item)
-- ============================================================================
local _info, _infoN = {}, 0
local function infoOf(item)
    local inf = _info[item]
    if inf then return inf end
    inf = { name = "", parts = {} }
    -- (types checked first, never a pcall around a call that may fail: a caught Java exception
    -- is still raised, costs a stack trace and is logged in -debug every time)
    if not instanceof(item, "InventoryItem") then return inf end
    inf.name = item:getDisplayName() or ""
    -- the body parts in the game's own words (BloodBodyPartType's display names, as the
    -- game's garment window lists them). Only Clothing has getCoveredParts: a held tool, a
    -- bag or a weapon has no such method and covers nothing.
    if instanceof(item, "Clothing") then
        local cp = item:getCoveredParts()
        if cp then
            for i = 0, cp:size() - 1 do
                local part = cp:get(i)
                local pn = part and part:getDisplayName()
                if pn and pn ~= "" then inf.parts[#inf.parts + 1] = pn end
            end
        end
    end
    if _infoN > 256 then _info, _infoN = {}, 0 end
    _info[item] = inf
    _infoN = _infoN + 1
    return inf
end
F.infoOf = infoOf

-- ============================================================================
-- PER WINDOW: the text, the kept matches
-- ============================================================================

--- The text typed on a tab of the window ("" when none).
function F.text(win, tab)
    local t = win and win._find
    return t and t[tab] or ""
end

--- Sets a tab's text (the field's own keystrokes come here, and the sims).
function F.setText(win, tab, text)
    win._find = win._find or {}
    win._find[tab] = text or ""
    -- the text as it is matched, worked out here once: the tabs ask for it several times a frame
    win._findQ = win._findQ or {}
    win._findQ[tab] = F.norm(text)
end

local function query(win, tab)
    local qs = win and win._findQ
    local q = qs and qs[tab]
    if q == nil then
        -- (a text set without its matched form, a window from before a reload of this file: worked out once here)
        local t = F.text(win, tab)
        if t == "" then return nil end
        F.setText(win, tab, t)
        q = win._findQ[tab]
    end
    if q == "" then return nil end
    return q
end

local function wordsOfSlot(s)
    local ET = ZeD.EquipmentTab
    return ET and ET.wordsOf(s) or ""
end

-- The tabs refresh their data four times a second (a new table each time) with the same names
-- and the same worn things nearly always. The matches depend only on those, so a refresh with
-- the same ones keeps them: what each tab matched over, in a list kept on the cache, compared
-- one by one (no strings built). True when unchanged; the list is refilled when not.
local function put(l, v)
    local n = l.n + 1
    l.n = n
    if l[n] ~= v then l[n] = v; l.changed = true end
end
local function begin(l) l.n, l.changed = 0, false end
local function finish(l)
    if #l ~= l.n then l.changed = true; for i = #l, l.n + 1, -1 do l[i] = nil end end
    return not l.changed
end
-- the Skills tab: its group and skill names and its book rows' ids, in order
local function sigSkills(l, data, training)
    begin(l)
    for _, g in ipairs(data and data.categories or {}) do
        put(l, g.name)
        for _, s in ipairs(g.skills or {}) do put(l, s.name) end
    end
    put(l, "|")
    for _, t in ipairs(training or {}) do put(l, t.label) end
    return finish(l)
end
-- the Equipment list: the thing in each slot, in order (false for an empty one)
local function sigList(l, data)
    begin(l)
    for _, g in ipairs(data and data.groups or {}) do
        for _, s in ipairs(g.slots or {}) do put(l, s.item or false) end
    end
    return finish(l)
end
-- the doll: every layer of every box, each box closed with a marker, then the hands (the belt's
-- hooks are not matched, so they are not part of it)
local function sigDoll(l, data)
    begin(l)
    local D = ZeD.EquipDoll
    if data and D then
        for _, def in ipairs(D.SLOTS or {}) do
            local s = data.slots and data.slots[def.id]
            for _, it in ipairs(s and s.items or {}) do put(l, it) end
            put(l, "|")
        end
        for _, sm in ipairs(D.SMALL or {}) do
            local s = data.small and data.small[sm.id]
            for _, it in ipairs(s and s.items or {}) do put(l, it) end
            put(l, "|")
        end
        put(l, data.main or false)
        put(l, data.off or false)
    end
    return finish(l)
end
F._runs = { skills = 0, equip = 0, doll = 0 }   -- (how often the matching ran: the sims read it)

-- The kept matches for a tab: c = { q, view, data, sig, res }. Worked out again only when the
-- text changes, or a data refresh brings other names or other worn things (sigFn says).
local function kept(c, q, view, data, extra, sigFn)
    if c and c.q == q and c.view == view then
        if c.data == data and c.extra == extra then return true end
        if sigFn(c.sig, data, extra) then c.data, c.extra = data, extra; return true end
    end
    return false
end

--- The Skills tab's matches (F.matchSkills) for its data, or nil when nothing is typed.
--- Worked out again only when the text or the names change.
function F.skills(win, data, training)
    local q = query(win, "skills")
    if not q then win._findSkills = nil; return nil end
    local c = win._findSkills
    if not kept(c, q, "skills", data, training, sigSkills) then
        F._runs.skills = F._runs.skills + 1
        local sig = c and c.sig or { n = 0 }
        sigSkills(sig, data, training)
        c = { q = q, view = "skills", data = data, extra = training, sig = sig,
              res = F.matchSkills(data and data.categories, training, q) }
        win._findSkills = c
    end
    win._findCount = win._findCount or {}
    win._findCount.skills = c.res
    return c.res
end

--- The Equipment list's matches (F.matchEquip), or nil when nothing is typed.
function F.equip(win, data)
    local q = query(win, "equip")
    if not q then win._findEquip = nil; return nil end
    local c = win._findEquip
    if not kept(c, q, "list", data, nil, sigList) then
        F._runs.equip = F._runs.equip + 1
        local sig = c and c.view == "list" and c.sig or { n = 0 }
        sigList(sig, data)
        c = { q = q, view = "list", data = data, sig = sig,
              res = F.matchEquip(data and data.groups, q, wordsOfSlot, infoOf) }
        win._findEquip = c
    end
    win._findCount = win._findCount or {}
    win._findCount.equip = c.res
    return c.res
end

-- the doll's boxes as F.matchBoxes takes them, from EquipDoll.gather's data: the worn and held ones.
-- The belt's hooks stay out, as the List view's belt rows do: a hooked tool is not worn, and with it
-- counted here "hammer" found one thing in the Doll view and nothing in the List view.
local function dollBoxes(data)
    local D = ZeD.EquipDoll
    local out = {}
    if not (data and D) then return out end
    for _, def in ipairs(D.SLOTS or {}) do
        local s = data.slots and data.slots[def.id]
        if s then out[#out + 1] = { key = "doll:" .. def.id, words = ZeD.tr(def.key), items = s.items } end
    end
    for _, sm in ipairs(D.SMALL or {}) do
        local s = data.small and data.small[sm.id]
        if s then out[#out + 1] = { key = "doll:" .. sm.id, words = ZeD.tr(sm.place), items = s.items } end
    end
    out[#out + 1] = { key = "doll:main", words = ZeD.tr("UI_ZeD_Doll_Main"), items = { data.main } }
    out[#out + 1] = { key = "doll:off", words = ZeD.tr("UI_ZeD_Doll_Off"), items = { data.off } }
    return out
end

--- The Doll view's matches (F.matchBoxes) for the doll's data, or nil when nothing is typed.
function F.doll(win, data)
    local q = query(win, "equip")
    if not q then win._findEquip = nil; return nil end
    local c = win._findEquip
    if not kept(c, q, "doll", data, nil, sigDoll) then
        F._runs.doll = F._runs.doll + 1
        local sig = c and c.view == "doll" and c.sig or { n = 0 }
        sigDoll(sig, data)
        c = { q = q, view = "doll", data = data, sig = sig, res = F.matchBoxes(dollBoxes(data), q, infoOf) }
        win._findEquip = c
    end
    win._findCount = win._findCount or {}
    win._findCount.equip = c.res
    return c.res
end

--- True when a skill row is dimmed (something typed, the skill not kept).
function F.skillOff(win, name)
    local c = win and win._findSkills
    return c ~= nil and not c.res.skill[name]
end

--- True when a Training materials row (by its skill id) is dimmed.
function F.trainOff(win, label)
    local c = win and win._findSkills
    return c ~= nil and not c.res.train[label]
end

--- True when an Equipment stop (a list slot's type, a doll box's key, a belt row's id) is dimmed.
function F.equipOff(win, key)
    local c = win and win._findEquip
    return c ~= nil and not c.res.hit[key]
end

--- True when a list group's heading is dimmed (nothing in it matches).
function F.equipGroupOff(win, id)
    local c = win and win._findEquip
    return c ~= nil and c.view == "list" and (c.res.group[id] or 0) == 0
end

--- True while something is typed on the tab.
function F.active(win, tab) return query(win, tab) ~= nil end

-- ============================================================================
-- DRAWING HELPERS (the tabs call these as they draw)
-- ============================================================================

--- A row that doesn't match: the window's base over it, so it reads dimmed in place.
function F.dim(panel, x, y, w, h)
    local b = ZeD.T.base
    panel:drawRect(x, y, w, h, DIM_A, b.r, b.g, b.b)
end

-- where q sits in a drawn text, in px from its left: the offset and the width, nil when it holds none
local function measureUnderline(text, font, q)
    local s, e = F.find(text, q)
    if not s then return nil, nil end
    local tm = ZeD.TM
    return tm:MeasureStringX(font, string.sub(text, 1, s - 1)), tm:MeasureStringX(font, string.sub(text, s, e))
end

-- The same, kept per drawn text for the current q: the matched rows draw every frame, and the two cuts
-- and measures come out the same each time. Started over when q or the measures change (a new scale,
-- font or language); not kept while the measures are not (the fonts still loading).
local _ul, _ulQ, _ulEp, _ulN = {}, nil, nil, 0
local function underlineAt(text, font, q)
    local X = ZeD.Text
    local ep = X and X.measureEpoch and X.measureEpoch() or nil
    if ep == nil or type(text) ~= "string" then return measureUnderline(text, font, q) end
    if q ~= _ulQ or ep ~= _ulEp or _ulN >= 512 then _ul, _ulQ, _ulEp, _ulN = {}, q, ep, 0 end
    local e = _ul[text]
    if not e or e.font ~= font then
        if not e then e = {}; _ul[text] = e; _ulN = _ulN + 1 end
        e.font = font
        e.ux, e.uw = measureUnderline(text, font, q)
    end
    return e.ux, e.uw
end

--- A 1u accent line under the part of text (drawn at x, y in font) that holds q; kept
--- left of maxX. Draws nothing when the drawn text doesn't hold it (a name cut short).
function F.underline(panel, text, font, x, y, q, maxX)
    local ox, uw = underlineAt(text, font, q)
    if not ox then return end
    local T, tm = ZeD.T, ZeD.TM
    local ux = x + ox
    if maxX and ux + uw > maxX then uw = maxX - ux end
    if uw <= 0 then return end
    local ac = T.accent
    panel:drawRect(ux, y + tm:getFontHeight(font), uw, T.px(1), 1, ac.r, ac.g, ac.b)
end

--- The "covers ..." line under a list row matched by a body part (res: F.equip's matches, key: the
--- slot's type), or nil. Kept on the matches in the language showing, so a row does not join the
--- parts and look the words up again every frame.
function F.coversLine(res, key)
    local parts = res and res.covers and res.covers[key]
    if not parts then return nil end
    local X = ZeD.Text
    local ep = X and X.wordsEpoch and X.wordsEpoch() or nil
    if ep == nil then return ZeD.tr("UI_ZeD_Find_Covers", table.concat(parts, ", ")) end
    local c = res.coversLine
    if not c or res.coversEp ~= ep then c = {}; res.coversLine, res.coversEp = c, ep end
    local s = c[key]
    if not s then s = ZeD.tr("UI_ZeD_Find_Covers", table.concat(parts, ", ")); c[key] = s end
    return s
end

--- Where a tab heading's title ends (ZeD.Molecules.drawTabHeader's own layout).
function F.titleRight(x, title)
    local T, tm = ZeD.T, ZeD.TM
    local font = T.fontF4
    local discSz = math.max(T.px(8), math.floor(tm:getFontHeight(font) * 0.5))
    return x + T.px(8) + discSz + T.px(6) + tm:MeasureStringX(font, ZeD.Atoms.textCase(title))
end

local HINT_KEY = { skills = "UI_ZeD_Find_SkillsHint", equip = "UI_ZeD_Find_EquipHint" }
local HELP_KEY = { skills = "UI_ZeD_Find_HelpSkills", equip = "UI_ZeD_Find_HelpEquip" }
local NONE_KEY = { skills = "UI_ZeD_Find_SkillsNone", equip = "UI_ZeD_Find_EquipNone" }
local LOOKS_KEY = { skills = "UI_ZeD_Find_SkillsLooks", equip = "UI_ZeD_Find_EquipLooks" }

local function help(win, text)
    if ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end
end

--- The field's place on the tab (drawer coordinates), or nil when the heading has no room.
function F.rect(win, tab)
    local r = win and win._findRect
    return r and r[tab] or nil
end

--- The Find part of a tab's heading: the field's place at the right (ending at right),
--- the count left of it ("3 of 35") while something is typed. focus = the controller's
--- mark options when the field has the focus. Returns where the heading's own stop should
--- end (the count's or the field's left edge, less a gap); right when there is no field.
function F.drawHead(panel, win, tab, x, y, headerH, titleRight, right, focus)
    local T, tm = ZeD.T, ZeD.TM
    local gap = T.px(8)
    local rects = win._findRect or {}
    win._findRect = rects
    local fw = math.min(T.px(FIELD_W), right - titleRight - gap)
    if fw < T.px(FIELD_MIN) then
        rects[tab] = nil
        return right
    end
    local fh = T.inputH
    local fx = right - fw
    local fy = y + math.floor((headerH - fh) / 2)
    local r = rects[tab] or {}
    rects[tab] = r
    r.x, r.y, r.w, r.h, r.drawn = fx, fy, fw, fh, true
    local left = fx
    local res = F.active(win, tab) and win._findCount and win._findCount[tab]
    if res then
        local s = ZeD.tr("UI_ZeD_Find_Count", res.shown, tab == "skills" and res.total or res.worn)
        local font = T.fontF1
        local cw = tm:MeasureStringX(font, s)
        local cx = fx - gap - cw
        if cx >= titleRight + gap then
            local c = res.shown > 0 and T.accent or T.textDim
            panel:drawText(s, cx, y + math.floor((headerH - tm:getFontHeight(font)) / 2), c.r, c.g, c.b, c.a or 1, font)
            left = cx
        end
    end
    -- the controller's mark: its wash sits under the field (the field draws its own accent
    -- frame); the hand is drawn on top of everything in the window's overlay pass
    if focus and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, fx, fy, fw, fh, focus) end
    local f = win._findFields and win._findFields[tab]
    if f then f._padFocus = focus ~= nil end
    if ZeD.Atoms.mouseIn(panel, fx, fy, fw, fh) then
        help(win, ZeD.tr((f and f._overClear) and "UI_ZeD_Find_HelpClear" or HELP_KEY[tab]))
    end
    return left - gap
end

--- True when the pointer is over the tab's field (the heading's hover wash stays off it).
function F.overField(win, tab, panel)
    local r = F.rect(win, tab)
    if not r then return false end
    local mx, my = panel:getMouseX(), panel:getMouseY()
    return mx >= r.x - ZeD.T.px(8) and mx < r.x + r.w and my >= r.y and my < r.y + r.h
end

-- the empty result's lines, wrapped to w
local function emptyLines(win, tab, w)
    local T, A = ZeD.T, ZeD.Atoms
    local main = A.wrapText(ZeD.tr(NONE_KEY[tab], F.text(win, tab)), T.fontF2, w) or {}
    local sub = A.wrapText(ZeD.tr(LOOKS_KEY[tab]), T.fontF1, w) or {}
    return main, sub
end

--- The empty result's height in a tab w wide (its lines, then the Clear key).
function F.emptyH(win, tab, w)
    local T, tm = ZeD.T, ZeD.TM
    local pad = T.px(10)
    local main, sub = emptyLines(win, tab, w - pad * 2)
    return pad + #main * tm:getFontHeight(T.fontF2) + T.px(2) + #sub * tm:getFontHeight(T.fontF1)
        + T.px(10) + T.buttonH + pad
end

--- Draws the empty result at (x, y), w wide: what was asked for, what the field looks at,
--- and Clear as the default key. focus = the Clear key's mark options. Returns its height.
--- Stamps the key's place (win._findClearBtn[tab]) for the mouse and the controller.
function F.drawEmpty(panel, win, tab, x, y, w, focus)
    local T, tm = ZeD.T, ZeD.TM
    local pad = T.px(10)
    local main, sub = emptyLines(win, tab, w - pad * 2)
    local cy = y + pad
    local tc, dc = T.text, T.textDim
    local h2, h1 = tm:getFontHeight(T.fontF2), tm:getFontHeight(T.fontF1)
    for _, ln in ipairs(main) do
        panel:drawText(ln, x + pad, cy, tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
        cy = cy + h2
    end
    cy = cy + T.px(2)
    for _, ln in ipairs(sub) do
        panel:drawText(ln, x + pad, cy, dc.r, dc.g, dc.b, dc.a or 1, T.fontF1)
        cy = cy + h1
    end
    cy = cy + T.px(10)
    local label = ZeD.tr("UI_ZeD_Find_Clear")
    local bw, bh = ZeD.Molecules.buttonW(label), T.buttonH
    local hover = ZeD.Atoms.mouseIn(panel, x + pad, cy, bw, bh)
    if hover then help(win, ZeD.tr("UI_ZeD_Find_HelpClear")) end
    ZeD.Molecules.drawButton(panel, x + pad, cy, bw, bh, label, "primary", false, nil,
        { hover = hover, focus = focus, win = win })
    local bs = win._findClearBtn or {}
    win._findClearBtn = bs
    local b = bs[tab] or {}
    bs[tab] = b
    b.x, b.y, b.w, b.h, b.drawn = x + pad, cy, bw, bh, true
    return cy + bh + pad - y
end

-- ============================================================================
-- THE FIELDS (one per tab, children of the drawer)
-- ============================================================================

-- A Find field with a clear x at its right while it holds text.
ZeD_TabFindField = ZeD_SearchField:derive("ZeD_TabFindField")

-- (this field draws its own x, which the pad reaches too: the text box's is off, or two x's stood side by side)
function ZeD_TabFindField:createChildren()
    ZeD_SearchField.createChildren(self)
    if self.input and self.input.setClearButton then pcall(function() self.input:setClearButton(false) end) end
end

function ZeD_TabFindField:prerender()
    ZeD_SearchField.prerender(self)
    local T = ZeD.T
    local has = self:getText() ~= ""
    if self.input then
        -- the typing room stops short of the clear box
        local iw = self.width - T.px(self.iconAreaW) - (has and self.height or 0)
        if self.input:getWidth() ~= iw then self.input:setWidth(iw) end
    end
    -- focused (the controller's, or the keyboard's caret in it): the accent frame
    local typing = self.input and self.input.isFocused and self.input:isFocused()
    if self._padFocus or typing then
        local ac = T.accent
        self:drawRectBorder(0, 0, self.width, self.height, 1, ac.r, ac.g, ac.b)
    end
end

function ZeD_TabFindField:render()
    ZeD_SearchField.render(self)
    self._overClear = false
    if self:getText() == "" then self._clearR = nil; return end
    local T, tm = ZeD.T, ZeD.TM
    local s = self.height - T.px(6)
    local cx, cy = self.width - s - T.px(3), T.px(3)
    -- (one box table, refilled each frame)
    local r = self._clearBox or {}
    self._clearBox = r
    r.x, r.y, r.w, r.h = cx, cy, s, s
    self._clearR = r
    local mx, my = self:getMouseX(), self:getMouseY()
    self._overClear = mx >= cx and mx < cx + s and my >= cy and my < cy + s
    -- (the x alone, as in every other field: a frame round it stood 3u inside the field's own: punch 351)
    local c = self._overClear and T.text or T.textDim
    local font = T.fontF1
    self:drawText("x", cx + math.floor((s - tm:MeasureStringX(font, "x")) / 2),
        cy + math.floor((s - tm:getFontHeight(font)) / 2) - T.px(1), c.r, c.g, c.b, c.a or 1, font)
end

function ZeD_TabFindField:onMouseDown(x, y)
    local r = self._clearR
    if r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h then
        if self.zedWin then F.clear(self.zedWin, self.zedTab) end
        return true
    end
    return false
end

-- The field's text box lets go of the game's keyboard. A text box that has it keeps it while hidden
-- and after its window is gone: every key types into it (WASD, the hotkeys), and while it holds the
-- keyboard the game takes no interact press, so the pad's A opens no door or window. Only a left click
-- elsewhere, or this, ends that.
local function release(f)
    local e = f and f.input
    if e and e:isFocused() then e:unfocus() end
end

-- the tab's field, made the first time the tab shows (as a child of the drawer)
local function makeField(win, tab, drawer)
    local f = ZeD_TabFindField:new(0, 0, ZeD.T.px(FIELD_W), ZeD.tr(HINT_KEY[tab]))
    f:initialise()
    f:setVisible(false)
    f.zedWin, f.zedTab = win, tab
    f.onFilter = function(_, text)
        F.setText(win, tab, text)
    end
    -- Enter: done typing (the text stays, the keys go back to the game)
    f.onSubmit = function() release(f) end
    drawer:addChild(f)
    win._findFields = win._findFields or {}
    win._findFields[tab] = f
    -- a text kept from before (a tab shown again after the field was made): back in the box
    local t = F.text(win, tab)
    if t ~= "" and f.input then f.input:setText(t); f._lastText = t end
    return f
end

--- Every frame of the Character window (ZeD_CharacterWindow.extFrame): each tab's field
--- shows only while its tab shows in the drawer and drew its heading last frame, at the
--- place it gave. A field that is hidden, or was hidden since last frame (an item card over
--- it), lets go of the game's keyboard.
function F.onWindowFrame(win, drawerW)
    local drawer = win._drawerPanel
    if not drawer then return end
    local rects = win._findRect or {}
    for _, tab in ipairs(F.TABS) do
        local show = win._activeTab == tab and win._drawerMode == "tab" and (drawerW or 0) > 0
        local r = rects[tab]
        local f = win._findFields and win._findFields[tab]
        if show and not f and r then f = makeField(win, tab, drawer) end
        local on = show and r ~= nil and r.drawn == true and r.x + r.w <= drawerW
        if r then r.drawn, r.live = false, on end
        local cb = win._findClearBtn and win._findClearBtn[tab]
        if cb then cb.live = show and cb.drawn == true; cb.drawn = false end
        if f then
            -- (the pad keyboard's own hide gives a field it typed into the keyboard back, even a hidden
            -- one, so this is asked every frame, not only when the field goes)
            if not (on and f:isVisible()) then release(f) end
            if on then
                if f:getX() ~= r.x or f:getY() ~= r.y then f:setX(r.x); f:setY(r.y) end
                if f:getWidth() ~= r.w or f:getHeight() ~= r.h then f:setWidth(r.w); f:setHeight(r.h) end
                -- placeholder words follow the language
                f.placeholder = ZeD.tr(HINT_KEY[tab])
            end
            if f:isVisible() ~= on then f:setVisible(on) end
        end
    end
end

--- Clears a tab's text: every row shows again, and with the controller the hand goes to the field.
function F.clear(win, tab)
    F.setText(win, tab, "")
    local f = win._findFields and win._findFields[tab]
    if f then f:clear() end
    local KB = ZeD.Keyboard
    if KB and KB.instance and f and KB.instance.textEntryBox == f.input then KB.hide() end
    win._findLand = { tab = tab, to = "field" }
    pcall(function() ZeD.uiSound("UIActivateButton") end)
end

--- The keyboard's Accept (RT): the hand lands on the first match.
function F.accepted(win, tab)
    local f = win._findFields and win._findFields[tab]
    if f and f.input and f.input.unfocus then pcall(function() f.input:unfocus() end) end
    win._findLand = { tab = tab, to = "match" }
end

--- The keyboard's Cancel (B): the text is back as it was, and the field lets go of the game's
--- keyboard (the keyboard's hide gives it the caret back); the hand stays on the field.
function F.canceled(win, tab)
    release(win._findFields and win._findFields[tab])
end

--- A on the field: ZeD's pad keyboard on it (the text narrows the tab as each key goes in);
--- RT accepts, B puts the text back. Only the controller's A comes here (a click goes to the
--- field itself), so the keyboard opens whether or not a pad is bound to the player (a press the
--- QA bridge drives has none). Without the game's keyboard call, the field takes the caret.
function F.edit(win, tab)
    local f = win._findFields and win._findFields[tab]
    if not (f and f.input) then return end
    local p = win._playerObj
    local pn = (p and p.getPlayerNum and p:getPlayerNum()) or win.playerNum or 0
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if OnScreenKeyboard and OnScreenKeyboard.Show then
        local ok, osk = pcall(OnScreenKeyboard.Show, pn, f.input, jd)
        if ok and osk then
            osk.onAccept = function() F.accepted(win, tab) end
            osk.onCancel = function() F.canceled(win, tab) end
            if jd and jd.focus ~= osk then
                osk.prevFocus = jd.focus
                jd.focus = osk
                if updateJoypadFocus then updateJoypadFocus(jd) end
            end
            -- the hand stays on the field under the keyboard (B puts it back there)
            F.focusId(win, tab .. ":find", true)
            return
        end
    end
    f.input:focus()
end

--- A press in the drawer (x, y in its coordinates) on the active tab: the field's clear box
--- or the empty result's Clear. True when it took the press.
function F.onClick(win, x, y)
    local tab = win._activeTab
    if tab ~= "skills" and tab ~= "equip" then return false end
    local f = win._findFields and win._findFields[tab]
    local r = F.rect(win, tab)
    local cr = f and f:isVisible() and f._clearR
    if r and cr and x >= r.x + cr.x and x < r.x + cr.x + cr.w and y >= r.y + cr.y and y < r.y + cr.y + cr.h then
        F.clear(win, tab)
        return true
    end
    local b = win._findClearBtn and win._findClearBtn[tab]
    if b and b.live and F.active(win, tab) and x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h then
        F.clear(win, tab)
        return true
    end
    return false
end

--- The window closing: the pad keyboard typing into one of its fields is put away, then both
--- fields let go of the game's keyboard (the keyboard's hide gives its field the caret back, and a
--- removed field keeps it as a hidden one does).
function F.onClose(win)
    local KB = ZeD.Keyboard
    local k = KB and KB.instance
    for _, tab in ipairs(F.TABS) do
        local f = win._findFields and win._findFields[tab]
        if f then
            if k and k.textEntryBox and k.textEntryBox == f.input then KB.hide() end
            release(f)
        end
    end
end

-- ============================================================================
-- THE CONTROLLER'S STOPS
-- ============================================================================
local _stopFns = {}
local function stopFns(tab)
    local s = _stopFns[tab]
    if s then return s end
    s = {
        onFocus = function(w, el) w._gpFocusedEquipSlot = el.slotType end,
        edit = function(w) F.edit(w, tab) end,
        clear = function(w) F.clear(w, tab) end,
        -- the help line's word for X on the field: Clear while it holds text, none while empty
        -- (without it the line read "X Menu", and X empties the field)
        promptClear = function(w) return F.active(w, tab) and ZeD.tr("UI_ZeD_Find_Clear") or false end,
    }
    _stopFns[tab] = s
    return s
end

--- Adds the tab's Find stops to a list of the controller's stops: the field (A types, X
--- clears) and, with nothing matching, the empty result's Clear. The help line names them as
--- the Inventory's Filter field does: A Type and X Clear on the field, A Clear on the key (X there
--- clears too, unnamed: the key says it already).
function F.stops(win, tab, elements)
    local fn = stopFns(tab)
    local r = F.rect(win, tab)
    if r and r.live then
        elements[#elements + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, id = tab .. ":find", slotType = "__find",
            findField = true, onFocus = fn.onFocus, onActivate = fn.edit, onContextMenu = fn.clear,
            promptA = ZeD.tr("UI_ZeD_Inv_PromptType"), promptX = fn.promptClear }
    end
    local b = win._findClearBtn and win._findClearBtn[tab]
    if b and b.live and F.active(win, tab) then
        elements[#elements + 1] = { x = b.x, y = b.y, w = b.w, h = b.h, id = tab .. ":findclear", slotType = "__findclear",
            findClear = true, onFocus = fn.onFocus, onActivate = fn.clear, onContextMenu = fn.clear,
            promptA = ZeD.tr("UI_ZeD_Find_Clear"), promptX = false }
    end
end

--- Where the hand lands after a clear (the field) or the keyboard's Accept (the first
--- stop isHit(el) says matches; the field when none does). Sets elements._focusIdx and
--- elements._findLand (the window rebuilds its stops at once). Called by the tab's builder.
function F.land(win, tab, elements, isHit)
    local L = win._findLand
    if not (L and L.tab == tab) or #elements == 0 then return end
    local fieldIdx, first = nil, nil
    for i, el in ipairs(elements) do
        if el.findField then fieldIdx = i end
        if not first and L.to == "match" and isHit(el) then first = i end
    end
    local idx = first or fieldIdx
    if not idx then return end
    win._findLand = nil
    elements._focusIdx = idx
    elements._findLand = true
    local el = elements[idx]
    if el.onFocus then el.onFocus(win, el) end
end

--- After a landing (F.land) is taken: the window's focus moves into the tab's zone too. Setting
--- the tab's stop alone leaves the hand wherever the window's focus was (the tab strip's Loot key,
--- say), since the keyboard held the controller meanwhile.
function F.handIntoTab(w)
    for zi, z in ipairs(w and w._focusRing or {}) do
        if z.zone == "charTabContent" then
            w._focusIdx = zi
            w._navLast = nil
            w._focusPendingEntry = nil
            return true
        end
    end
    return false
end

-- the controller's focus onto the stop with this id in the tab's zone (as a D-pad move; quiet = no sound)
function F.focusId(w, id, quiet)
    for zi, z in ipairs(w._focusRing or {}) do
        if z.zone == "charTabContent" then
            for j, e in ipairs(z.elements or {}) do
                if e.id == id then
                    w._focusIdx = zi
                    z.focusedElementIdx = j
                    if e.onFocus then e.onFocus(w, e) end
                    if not quiet then pcall(function() ZeD.uiSound("UISelectListItem") end) end
                    return true
                end
            end
        end
    end
    return false
end

--- The Skills tab's up and down order at its top. The heading holds the disclosure (left)
--- and the Find field (right); under it, the key line a mod adds (the Transcribe key) and
--- then the skill rows. A cone from a row's centre missed a key at the far right and went
--- on past it, so the order is set here:
---   Up from a top row (the first row of each column)  -> the first key, else as before
---   Up from a key                                     -> the field, else the disclosure
---   Down from the field or the disclosure             -> the first key, else as before
--- Rows without a key above them, and everything else, move as the cone sends them.
local _rowUp = {}
function F.skillsPadOrder(elements)
    local field, disc, firstKey = nil, nil, nil
    local topY = {}
    for _, el in ipairs(elements) do
        if el.findField then field = el
        elseif el.isDisclosure then disc = el
        elseif el.skillsStopId and not firstKey then firstKey = el
        elseif el.skillName then
            local t = topY[el.x]
            if not t or el.y < t then topY[el.x] = el.y end
        end
    end
    if not firstKey then return end
    local keyId = firstKey.id
    local upTo = field and field.id or (disc and disc.id)
    for _, el in ipairs(elements) do
        if el.skillName and topY[el.x] == el.y then
            local prev = el.onDpadDir
            local f = _rowUp[prev or false]
            if not f then
                f = function(w, e, dir)
                    if prev and prev(w, e, dir) then return true end
                    if dir == "up" then return F.focusId(w, e._findUpTo) end
                    return false
                end
                _rowUp[prev or false] = f
            end
            el.onDpadDir, el._findUpTo = f, keyId
        elseif el.skillsStopId and upTo then
            el.onDpadDir, el._findUpTo = F._keyDpad, upTo
        elseif (el == field or el == disc) then
            el.onDpadDir, el._findDownTo = F._headDpad, keyId
        end
    end
end
function F._keyDpad(w, e, dir)
    if dir == "up" and e._findUpTo then return F.focusId(w, e._findUpTo) end
    return false
end
function F._headDpad(w, e, dir)
    if dir == "down" and e._findDownTo then return F.focusId(w, e._findDownTo) end
    return false
end
