-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Ambitions.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' AMBITIONS AS A PAGE OF ZeD's JOURNAL (punch 284, piece 3). Client.
--
-- (Hermit, Dec 3 2026: Ambitions as a Journal page.) The mod's own window (LSAmbitionsMenu, its picture
-- background, two lists and an icon to press) and its confirm (LSAmbitionsConfMenu, a fogged panel with a tick and
-- a cross) give way to a page of the Journal, after ZeD's four, in the Loadouts page's pattern:
--   * the page is "Ambitions" (the emote wheel slice's own word); the Journal's header search finds them by name;
--   * one list, one scroll: Active first (the ones taken up), then the mod's groups (Athletic, Collectibles,
--     Combat, Creativity, Handiness, Survival), each a fold, in the mod's order inside (completed, active, the
--     rest, passive, hidden). Each row: the ambition's picture, its name, its state at the right (Completed,
--     Active, Passive). A hidden one is "Hidden Ambition", its picture dark, its tip on the help line;
--   * pressing a row opens it in place under the row: its type and group, its words, what it must have and can't
--     have, its goals (a filled square when met, "3 out of 10 trees felled"), its active and passive effects, the
--     footer, and how long until it can change again;
--   * the band at the foot: "1/1 in progress | 2/3 total" (the mod's words and limits, from the sandbox), and the
--     open ambition's Activate or Deactivate, shut off (with the reason on the help line) when every slot is
--     taken or it is cooling down. Pressing it asks first, in the band (the mod's question: "Activate this
--     ambition?"); the hours it then can't change show over the band while it asks.
-- What a press does is the mod's own (LSAmbitionsMenu:onConfirm): isActive flips, an exclusive one resets the
-- ambitions it rules out (LSAmbtMng.resetAmbt), the cooldown starts (its hours, rounded at the half hour), and in
-- multiplayer the player's data goes to the server.
-- The emote wheel's Ambitions slice (LSAmbtMng.AmbitionsMenu) opens the Character window on this page. With
-- ambitions off in the sandbox the page is not in the strip and the slice is the mod's. Where ZeD's Character
-- window is not the one in use (a split-screen player on the game's), the mod's window opens as before.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local A = {}
ZeD.ModSupport.LifestyleAmbitions = A

A.PAGE_ID = "lsambitions"
A.CATS = { "Athletic", "Collectibles", "Combat", "Creativity", "Handiness", "Survival" }   -- (the mod's catList, All left out)
local ROW_H = 30    -- design units: a row
local PIC   = 24    -- its picture

-- ZeD's own words on the page (the rest are the mod's, in its languages)
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_Ambt_Activate = "Activate",
        UI_ZeD_Ambt_Deactivate = "Deactivate",
        UI_ZeD_Ambt_HelpActivate = "Work toward this ambition. It takes a slot.",
        UI_ZeD_Ambt_HelpDeactivate = "Stop working toward this ambition. Its slot opens.",
        UI_ZeD_Ambt_Full = "Every slot is taken. Deactivate an ambition first.",
        UI_ZeD_Ambt_Wait = "Can change again in %1 hours.",
        UI_ZeD_Ambt_WaitOne = "Can change again in %1 hour.",
        UI_ZeD_Ambt_NoMatch = "No ambition matches.",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
-- the mod's words for key, or nil when it has none (getText hands the key back) or hides it (" ")
local function modText(key)
    local s = getText(key)
    if s == nil or s == key or s == "" or s == " " then return nil end
    return s
end
local function plain(s)
    local L = ZeD.ModSupport.Lifestyle
    if L and L.plainWords then return L.plainWords(s) end
    return s
end

-- ---------------------------------------------------------------------------
-- THE DATA (the player's modData.Ambitions, the mod's own table)
-- ---------------------------------------------------------------------------
--- Ambitions on in this game: the sandbox's switch and the mod's manager there.
function A.on()
    local sv = SandboxVars and SandboxVars.LSAmbt
    if not (sv and sv.Toggle) then return false end
    return LSAmbtMng ~= nil
end

function A.all(p)
    local md = p and p.getModData and p:getModData()
    return md and md.Ambitions or nil
end

--- The sandbox's limits: in progress at once, taken up at once (at least the first), the cooldown's hours.
function A.limits()
    local sv = (SandboxVars and SandboxVars.LSAmbt) or {}
    local inProg = sv.MaxInProgress or 1
    local total = sv.MaxTotal or 3
    if total < inProg then total = inProg end
    return inProg, total, sv.Cooldown or 36
end

-- the mod's order (LSAmbitionsMenu's getPriority): completed and active 0, completed 1, active 2, the rest 3,
-- passive 6, hidden past them
local function priority(v)
    local s = 0
    if not v.isActive then s = s + 1 end
    if not v.completed then s = s + 2 end
    if (not v.completed) and v.isPassive then s = s + 3 end
    if v.isHidden then s = s + 4 end
    return s
end
A.priority = priority

function A.name(v)
    if v.isHidden then return getText("IGUI_LSAmbitions_Text_Hidden") end
    return getText("IGUI_LSAmbitions_" .. tostring(v.name))
end

--- Every ambition the menu would list (not disabled), in the mod's order, then by name.
function A.sorted(p)
    local out = {}
    local all = A.all(p)
    if not all then return out end
    for _, v in pairs(all) do
        if type(v) == "table" and v.name and not v.disable then out[#out + 1] = v end
    end
    table.sort(out, function(a, b)
        local pa, pb = priority(a), priority(b)
        if pa ~= pb then return pa < pb end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end

--- Taken up (active) and of those still in progress (not completed).
function A.counts(p)
    local active, inProg = 0, 0
    -- (counted from the mod's own list: no order is needed, and the page asks several times a frame)
    for _, v in pairs(A.all(p) or {}) do
        if type(v) == "table" and v.name and not v.disable and v.isActive then
            active = active + 1
            if not v.completed then inProg = inProg + 1 end
        end
    end
    return active, inProg
end

function A.cooldown(v)
    if v and type(v.cd) == "number" and v.cd > 0 then return v.cd end
    return nil
end

--- What the open ambition's button does, as the mod's icon would: { on = true (Activate) / false (Deactivate),
--- internal (the mod's: "Inactive", "Completed", "Active"), why ("full" / "wait" while it can't) }, or nil
--- (hidden; passive and not completed: always on, nothing to press).
function A.verb(p, v)
    if not v or v.isHidden then return nil end
    local inLimit, totLimit = A.limits()
    local active, inProg = A.counts(p)
    local cd = A.cooldown(v)
    if v.isActive then
        if v.isPassive then return nil end
        return { on = false, internal = "Active", why = cd and "wait" or nil }
    elseif v.completed then
        return { on = true, internal = "Completed", why = cd and "wait" or (active >= totLimit and "full" or nil) }
    elseif v.isPassive then
        return nil
    end
    local full = inProg >= inLimit or active >= totLimit
    return { on = true, internal = "Inactive", why = cd and "wait" or (full and "full" or nil) }
end

-- the hours a change locks it for: the sandbox's, one more past the half hour (LSAmbitionsMenu's getClosestTime)
local function lockHours(cooldown)
    local add = 0
    local ok, t = pcall(getHourMinute)
    if ok and type(t) == "string" then
        local _, m = t:match("(%d+):(%d+)")
        if tonumber(m) and tonumber(m) >= 30 then add = 1 end
    end
    return add + cooldown
end
A.lockHours = lockHours

--- Activate or deactivate the ambition named name as LSAmbitionsMenu:onConfirm does. True when done.
function A.apply(p, name, internal)
    local all = A.all(p)
    local d = all and all[name]
    if not d then return false end
    if internal == "Active" then
        d.isActive = false
    else
        d.isActive = true
        -- an exclusive one resets the ones it rules out (the mod's hideIncompatibles)
        if type(d.exclusive) == "table" and LSAmbtMng and LSAmbtMng.resetAmbt then
            for _, other in pairs(d.exclusive) do
                if other and all[other] and not all[other].isHidden then
                    pcall(LSAmbtMng.resetAmbt, p, other, true)
                end
            end
        end
    end
    local _, _, cooldown = A.limits()
    d.cd = lockHours(cooldown)
    if isClient and isClient() and sendClientCommand then
        pcall(sendClientCommand, p, "LS", "SavePlayerData", { p:getModData() })
    end
    return true
end

-- ---------------------------------------------------------------------------
-- THE PAGE'S STATE AND HELPERS (the Loadouts page's pattern, ZeD-Loadouts' ZeD_JournalLists.lua)
-- ---------------------------------------------------------------------------
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function twid(f, s) return ZeD.TM:MeasureStringX(f, s) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end

local function st(win)
    if not win._lsa then
        win._lsa = { scroll = ZeD_ScrollbarState:new(), fold = {}, search = "", frame = 0 }
    end
    return win._lsa
end
A.state = st

local function player(win)
    if ZeD.API and ZeD.API.player then return ZeD.API.player(win) end
    return getSpecificPlayer and getSpecificPlayer(win and win.playerNum or 0) or nil
end

local function zone(win, z)
    win._lsaZones = win._lsaZones or {}
    win._lsaZones[#win._lsaZones + 1] = z
    return z
end

local _focusOpts = {}
local function focusOf(win, id)
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.isFocused and F.isFocused(win, nil, "lsa:" .. id) then
        _focusOpts.win = win
        return _focusOpts
    end
    return nil
end
local function markFocus(panel, win, id, x, y, w, h)
    local fo = focusOf(win, id)
    if fo and ZeD.Focus and ZeD.Focus.mark then return ZeD.Focus.mark(panel, x, y, w, h, fo) end
    return false
end

local function help(win, text)
    if text and ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end
end

local function hoverRect(panel, win, x, y, w, h)
    local s = st(win)
    if s.clip and not inRect(s.clip, panel:getMouseX(), panel:getMouseY()) then return false end
    if s.ask then return false end
    return ZeD.Atoms.mouseIn(panel, x, y, w, h)
end

local function focusedId(win)
    local F = ZeD.Input and ZeD.Input.Focus
    if not (F and F.liveZone and F.liveElement) then return nil end
    local fz = F.liveZone(win)
    if not (fz and fz.zone == "charTabContent") then return nil end
    local fe = F.liveElement(win)
    return fe and fe.id or nil
end

-- an ambition's picture (kept per file; a missing one asked for again a second later)
local _pics = {}
local function picture(v)
    local path = "media/ui/Ambitions/" .. tostring(v.texture) .. ".png"
    local t = _pics[path]
    local now = getTimestampMs and getTimestampMs() or 0
    if t == nil or (type(t) == "number" and now - t > 1000) then
        t = getTexture(path) or now
        _pics[path] = t
    end
    if type(t) == "number" then return nil end
    return t
end

-- the ambitions shown, searched by name: active, then by group { cat = { ... } }
local function shown(win)
    local s = st(win)
    local q = string.lower(s.search or "")
    local active, byCat = {}, {}
    for _, v in ipairs(A.sorted(player(win))) do
        local nm = string.lower(A.name(v) or "")
        if q == "" or nm:find(q, 1, true) then
            if v.isActive then active[#active + 1] = v
            else
                local c = v.cat or "None"
                byCat[c] = byCat[c] or {}
                byCat[c][#byCat[c] + 1] = v
            end
        end
    end
    return active, byCat
end

-- the groups in the mod's order, then any other a newer version adds, then None
local function catOrder(byCat)
    local out, seen = {}, {}
    for _, c in ipairs(A.CATS) do out[#out + 1] = c; seen[c] = true end
    local extra = {}
    for c in pairs(byCat) do if not seen[c] and c ~= "None" then extra[#extra + 1] = c end end
    table.sort(extra)
    for _, c in ipairs(extra) do out[#out + 1] = c end
    out[#out + 1] = "None"
    return out
end

local function catName(c) return getText("IGUI_LSAmbitions_Cat_" .. tostring(c)) end

-- ---------------------------------------------------------------------------
-- ONE SCROLL (the Loadouts page's framed view)
-- ---------------------------------------------------------------------------
local function framed(panel, win, x, y, w, h, draw)
    local T = ZeD.T
    local s = st(win)
    local sc = s.scroll
    local total = s.total or h
    local sbW = T.sp.scrollbarW
    local needs = total > h
    local drawW = needs and (w - sbW - T.px(2)) or w
    sc.visible = needs
    if needs then
        sc.x, sc.y, sc.height = x + w - sbW, y, h
        sc:setBarSize(h / total)
    else
        sc:setScrollPos(0)
    end
    -- the controller's focus kept in view (last frame's zones; only when the focus moves)
    local fid = A._fid
    if needs and fid and fid ~= s.pinned and s.lastZones then
        for _, z in ipairs(s.lastZones) do
            if "lsa:" .. z.id == fid and z.scrolls then
                local off = sc.scrollPos * (total - h)
                local m = T.px(8)
                local newOff = off
                if z.y < y + m then newOff = off - (y + m - z.y)
                elseif z.y + z.h > y + h - m then newOff = off + (z.y + z.h - (y + h - m)) end
                newOff = math.max(0, math.min(total - h, newOff))
                if newOff ~= off then sc:setScrollPos(newOff / (total - h)) end
                break
            end
        end
    end
    s.pinned = fid
    local off = needs and math.floor(sc.scrollPos * (total - h)) or 0
    s.clip = { x = x, y = y, w = w, h = h }
    panel:setStencilRect(x, y, needs and (w - sbW) or w, h)
    local first = #(win._lsaZones or {})
    s.top, s.openTop, s.openBot = y - off, nil, nil
    local bottom = draw(drawW, y - off)
    panel:clearStencilRect()
    for i = first + 1, #(win._lsaZones or {}) do win._lsaZones[i].scrolls = true end
    s.total = math.max(1, bottom - (y - off) + T.sp.sm)
    if needs then sc:draw(panel) end
    -- a row just opened (or asking): the view moves to show its open part, its top kept in sight (QA, Dec 3 2026:
    -- at 1280x800 most of an opened row was below the fold); takes hold next frame
    if s.reveal then
        s.reveal = nil
        if s.openTop and s.total > h then
            local newOff = off
            if s.openBot - off > h then newOff = math.min(s.openTop, s.openBot - h) end
            if s.openTop < newOff then newOff = s.openTop end
            newOff = math.max(0, math.min(s.total - h, newOff))
            if newOff ~= off then sc:setScrollPos(newOff / (s.total - h)) end
        end
    end
end

-- ---------------------------------------------------------------------------
-- A ROW AND ITS OPEN PART
-- ---------------------------------------------------------------------------
-- the state at a row's right: its words and its mark's color (nil: none)
local function rowState(v)
    local T = ZeD.T
    if v.isHidden then return nil end
    if v.completed then return getText("IGUI_LSAmbitions_Text_Completed"), T.positive, false end
    if v.isActive then return getText("IGUI_LSAmbitions_Type_Active"), T.accent, false end
    if v.isPassive then return getText("IGUI_LSAmbitions_Type_Passive"), T.textDim, true end
    return nil
end

-- wrapped words from (x, y), w wide; returns the height
local function para(panel, text, x, y, w, font, color)
    if not text or text == "" then return 0 end
    local lines = ZeD.Atoms.wrapText(text, font, math.max(1, w))
    local step = fh(font) + ZeD.T.px(2)
    for i, s in ipairs(lines) do
        panel:drawText(s, x, y + (i - 1) * step, color.r, color.g, color.b, color.a or 1, font)
    end
    return #lines * step - ZeD.T.px(2)
end

-- "Label: words", the label dim and the words in the text color, wrapped as one paragraph
local function labelled(panel, label, words, x, y, w)
    local T = ZeD.T
    label = (label:gsub("%s+$", ""))   -- (the mod's "Must have: " carries its own space)
    local f2 = T.fontF2
    local lw = twid(f2, label) + T.px(4)   -- (the measure drops a trailing space: QA saw "Active Effects:+15%")
    if lw < w * 0.45 then
        local dc = T.textDim
        panel:drawText(label, x, y, dc.r, dc.g, dc.b, dc.a or 1, f2)
        return para(panel, words, x + lw, y, w - lw, f2, T.text)
    end
    return para(panel, label .. " " .. words, x, y, w, f2, T.text)
end

-- the goals, as the mod writes them: "3 out of 10 trees felled", or the goal's own words; met = a filled square
function A.goals(v)
    local out = {}
    for n = 1, 6 do
        local goal = v["goal" .. n]
        local prog = v["goal" .. n .. "progress"]
        if type(goal) == "number" and goal > 0 then
            local cur = tonumber(prog) or 0
            local unit = modText("IGUI_LSAmbitions_" .. tostring(v.name) .. "_unit" .. n) or ""
            local words = tostring(cur) .. " " .. getText("IGUI_LSAmbitions_GoalMiddle") .. " " .. tostring(goal)
            if unit ~= "" then words = words .. " " .. unit end
            out[#out + 1] = { text = plain(words), met = cur >= goal }
        elseif type(goal) == "string" and goal ~= " " and goal ~= "" then
            out[#out + 1] = { text = plain(getText("IGUI_LSAmbitions_" .. tostring(v.name) .. "_goal" .. n)), met = prog and true or false }
        end
    end
    return out
end

local function drawOpen(panel, win, v, x, y, w)
    local T, Atm = ZeD.T, ZeD.Atoms
    local s = st(win)
    local f1, f2 = T.fontF1, T.fontF2
    local gap = T.px(6)
    local cy = y + T.px(4)
    local key = "IGUI_LSAmbitions_" .. tostring(v.name)
    -- type and group
    local ty = getText("IGUI_LSAmbitions_Text_Type") .. getText(v.isPassive and "IGUI_LSAmbitions_Type_Passive" or "IGUI_LSAmbitions_Type_Active")
    local gr = getText("IGUI_LSAmbitions_Text_Cat") .. catName(v.cat or "None")
    cy = cy + para(panel, (plain(ty) .. " | " .. plain(gr)):gsub("  +", " "), x, cy, w, f1, T.textDim) + gap
    -- while the band asks: the hours a change locks it for, at the top of its open part (QA, Dec 3 2026: at its foot
    -- they were below the view, away from the question)
    if s.ask == v.name then
        local _, _, cooldown = A.limits()
        local warn = plain(getText("IGUI_LSAmbitions_Confirm_Warning")) .. " " .. tostring(lockHours(cooldown)) .. " " .. plain(getText("IGUI_Gametime_hours"))
        cy = cy + para(panel, warn, x, cy, w, f2, T.warning or T.text) + gap
    end
    -- its words
    local desc = modText(key .. "_desc")
    if desc then cy = cy + para(panel, plain(desc), x, cy, w, f2, T.text) + gap end
    -- what it must have and can't have
    if v.reqHas then
        local r = modText(key .. "_req")
        if r then cy = cy + labelled(panel, plain(getText("IGUI_LSAmbitions_Text_Req")), plain(r), x, cy, w) + gap end
    end
    if v.reqNotHas then
        local r = modText(key .. "_reqNot")
        if r then cy = cy + labelled(panel, plain(getText("IGUI_LSAmbitions_Text_ReqNot")), plain(r), x, cy, w) + gap end
    end
    -- the goals
    local sq = T.px(7)
    for _, g in ipairs(A.goals(v)) do
        local lh = fh(f2)
        if g.met then Atm.drawStatusDot(panel, x, cy + math.floor((lh - sq) / 2), T.positive, sq)
        else Atm.drawStatusHollow(panel, x, cy + math.floor((lh - sq) / 2), T.textDim, sq) end
        cy = cy + para(panel, g.text, x + sq + T.px(6), cy, w - sq - T.px(6), f2, T.text) + T.px(3)
    end
    cy = cy + T.px(3)
    -- the effects
    local give = modText(key .. "_give")
    if give then
        cy = cy + labelled(panel, plain(getText("IGUI_LSAmbitions_Text_RewardActive")) .. ":", plain(give), x, cy, w) + gap
    end
    local giveP = modText(key .. "_givePassive")
    if giveP then
        cy = cy + labelled(panel, plain(getText("IGUI_LSAmbitions_Text_RewardPassive")) .. ":", plain(giveP), x, cy, w) + gap
    end
    -- the footer
    local foot = modText(key .. "_footer")
    if foot then cy = cy + para(panel, plain(foot), x, cy, w, f1, T.textDim) + gap end
    -- how long until it can change; while the band asks, the hours a change locks it for
    local cd = A.cooldown(v)
    if cd then cy = cy + para(panel, tr(cd == 1 and "UI_ZeD_Ambt_WaitOne" or "UI_ZeD_Ambt_Wait", tostring(cd)), x, cy, w, f2, T.warning or T.text) + gap end
    return cy + T.px(4) - y
end

local function drawRow(panel, win, v, x, y, w)
    local T, Atm = ZeD.T, ZeD.Atoms
    local s = st(win)
    local h = T.px(ROW_H)
    local id = "row:" .. tostring(v.name)
    local open = (s.sel == v.name) and not v.isHidden
    if open then
        local ac = T.accent
        panel:drawRect(x, y, w, h, T.selectionA, ac.r, ac.g, ac.b)
    end
    if hoverRect(panel, win, x, y, w, h) then
        local hv = T.hover
        panel:drawRect(x, y, w, h, hv.a, hv.r, hv.g, hv.b)
        if v.isHidden then
            local tip = nil
            if not (SandboxVars and SandboxVars.LSAmbt and SandboxVars.LSAmbt.HideTips) then
                tip = modText("IGUI_LSAmbitions_" .. tostring(v.name) .. "_tip")
            end
            help(win, plain(tip or getText("Tooltip_LSABTM_Hidden")))
        end
    end
    local onFocus = markFocus(panel, win, id, x, y, w, h)
    local tc = onFocus and T.textOnFocus or (v.isHidden and T.textDim or T.text)
    local pic = picture(v)
    local psz = T.px(PIC)
    local px0 = x + T.px(6)
    local py0 = y + math.floor((h - psz) / 2)
    if pic then
        if v.isHidden then
            panel:drawTextureScaledAspect(pic, px0, py0, psz, psz, 0.5, 0.05, 0.05, 0.05)
        else
            panel:drawTextureScaledAspect(pic, px0, py0, psz, psz, (v.isActive or v.completed) and 1 or 0.7, 1, 1, 1)
        end
    end
    local f2 = T.fontF2
    local words, color, hollow = rowState(v)
    local right = x + w - T.px(8)
    if words then
        local sw = Atm.tagW(words, true)
        right = right - sw
        Atm.drawTag(panel, right, y + math.floor((h - T.px(16)) / 2), words, color, { hollow = hollow })
        right = right - T.px(8)
    end
    local nx = px0 + psz + T.px(8)
    panel:drawText(Atm.truncateText(A.name(v), f2, right - nx), nx, y + math.floor((h - fh(f2)) / 2), tc.r, tc.g, tc.b, tc.a or 1, f2)
    local nm = v.name
    zone(win, { id = id, x = x, y = y, w = w, h = h, fn = function()
        if v.isHidden then return end
        if s.sel == nm then s.sel = nil else s.sel = nm; s.reveal = true end   -- (pressed again: it closes)
    end })
    local cy = y + h
    if open then
        cy = cy + drawOpen(panel, win, v, nx, cy, x + w - T.px(8) - nx)
        s.openTop, s.openBot = y - s.top, cy - s.top   -- (in the list's own space, for the reveal)
    end
    Atm.drawDividerH(panel, x, cy - T.hair, w)
    return cy - y
end

local function drawSection(panel, win, key, label, list, x, y, w, cap)
    local T, M = ZeD.T, ZeD.Molecules
    local s = st(win)
    local folded = s.fold[key]
    local h = T.px(20)
    local id = "sec:" .. key
    local hover = hoverRect(panel, win, x, y, w, h)
    M.drawCategoryRow(panel, x, y, w, label, #list, not folded, { hover = hover, focus = focusOf(win, id), h = h, inset = T.px(6) })
    if cap then
        local f1 = T.fontF1
        local dc = T.textDim
        if twid(f1, cap) < w * 0.55 then
            panel:drawText(cap, x + w - T.px(6) - twid(f1, cap), y + math.floor((h - fh(f1)) / 2), dc.r, dc.g, dc.b, dc.a or 1, f1)
        end
    end
    zone(win, { id = id, x = x, y = y, w = w, h = h, fn = function() s.fold[key] = not s.fold[key] end })
    local cy = y + h
    if not folded then
        for _, v in ipairs(list) do cy = cy + drawRow(panel, win, v, x, cy, w) end
    end
    return cy + T.px(6) - y
end

-- "1/1 in progress | 2/3 total" (the mod's words)
function A.countText(p)
    local inLimit, totLimit = A.limits()
    local active, inProg = A.counts(p)
    return tostring(inProg) .. "/" .. tostring(inLimit) .. " " .. plain(getText("IGUI_LSAmbitions_Text_InProgress"))
        .. " | " .. tostring(active) .. "/" .. tostring(totLimit) .. " " .. plain(getText("IGUI_LSAmbitions_Text_Total"))
end

-- ---------------------------------------------------------------------------
-- THE SEARCH (the Journal's header strip) AND THE BAND
-- ---------------------------------------------------------------------------
local function searchField(win)
    if win._lsaSearch then return win._lsaSearch end
    local f = ZeD_SearchField:new(0, 0, ZeD.T.px(200))
    f:initialise()
    f:setVisible(false)
    f.onFilter = function(_, text)
        local s = st(win)
        s.search = text or ""
        s.scroll:setScrollPos(0)
    end
    ZeD_CharacterWindow.drawerPanel(win):addChild(f)
    win._lsaSearch = f
    return f
end

function A.placeSearch(win, x, y, w, h)
    if not A.on() then return end
    local s = st(win)
    local sf = searchField(win)
    if sf:getX() ~= x or sf:getY() ~= y then sf:setX(x); sf:setY(y) end
    if sf:getWidth() ~= w or sf:getHeight() ~= h then sf:setWidth(w); sf:setHeight(h) end
    s.searchShown = w > ZeD.T.px(40)
end

-- the open ambition (nil: none open, or it went)
local function openOne(win)
    local s = st(win)
    local all = A.all(player(win))
    local v = s.sel and all and all[s.sel]
    if not v or v.disable or v.isHidden then s.sel = nil; return nil end
    return v
end

function A.ask(win)
    local v = openOne(win)
    local vb = v and A.verb(player(win), v)
    if not (vb and not vb.why) then return end
    local s = st(win)
    s.ask, s.askInternal = v.name, vb.internal
    s.land = "lsa:ask:cancel"
    s.reveal = true   -- (the hours over its open part, in view while it asks)
end

function A.confirm(win)
    local s = st(win)
    local name, internal = s.ask, s.askInternal
    s.ask, s.askInternal, s.askRects = nil, nil, nil
    if name then A.apply(player(win), name, internal) end
    s.land = "lsa:verb"
end

function A.cancel(win)
    local s = st(win)
    s.ask, s.askInternal, s.askRects = nil, nil, nil
    s.land = "lsa:verb"
end

local _bandBtns = { {} }
local _bandSpec = { buttons = _bandBtns, status = {} }
local _noBtns = {}
local function drawPageBand(panel, win, x, y, w)
    local T, M = ZeD.T, ZeD.Molecules
    local s = st(win)
    local p = player(win)
    local inLimit, totLimit = A.limits()
    local active, inProg = A.counts(p)
    _bandSpec.win = win
    _bandSpec.status.text = A.countText(p)
    _bandSpec.status.color = (inProg < inLimit and active < totLimit) and T.positive or T.textDim
    local v = openOne(win)
    local vb = v and A.verb(p, v)
    s.verbRect = nil
    if vb then
        local b = _bandBtns[1]
        b.label = tr(vb.on and "UI_ZeD_Ambt_Activate" or "UI_ZeD_Ambt_Deactivate")
        b.variant = "primary"
        b.disabled = vb.why ~= nil
        b.focus = focusOf(win, "verb")
        b.id = "verb"
        if vb.why == "full" then b.help = tr("UI_ZeD_Ambt_Full")
        elseif vb.why == "wait" then
            local cd = A.cooldown(v)
            b.help = tr(cd == 1 and "UI_ZeD_Ambt_WaitOne" or "UI_ZeD_Ambt_Wait", tostring(cd))
        else b.help = tr(vb.on and "UI_ZeD_Ambt_HelpActivate" or "UI_ZeD_Ambt_HelpDeactivate") end
        -- (on a pad the help line follows the focus: a shut one says why; QA, Dec 3 2026)
        if b.focus then help(win, b.help) end
        _bandSpec.buttons = _bandBtns
    else
        _bandSpec.buttons = _noBtns
    end
    local _, out = M.drawBand(panel, x, y, w, _bandSpec)
    if vb then
        local r = out.buttons[1]
        if r then
            s.verbRect = r
            zone(win, { id = "verb", x = r.x, y = r.y, w = r.w, h = r.h, fn = (not vb.why) and function() A.ask(win) end or nil,
                stop = true })   -- (shut, still a pad stop: its reason on the help line)
        end
    end
end

-- ---------------------------------------------------------------------------
-- RENDER
-- ---------------------------------------------------------------------------
function A.render(panel, win, x, y, w, h)
    if not A.on() then win._lsaZones = {}; return end
    local T, M = ZeD.T, ZeD.Molecules
    local s = st(win)
    s.frame = s.frame + 1
    s.lastZones = win._lsaZones
    win._lsaZones = {}
    A._fid = focusedId(win)
    local p = player(win)
    local bandH = M.bandH()
    local ph = h - bandH
    framed(panel, win, x, y, w, ph, function(dw, ty)
        local active, byCat = shown(win)
        local cy = ty
        local any = #active > 0
        cy = cy + drawSection(panel, win, "active", getText("IGUI_LSAmbitions_Type_Active"), active, x, cy, dw)
        for _, c in ipairs(catOrder(byCat)) do
            local list = byCat[c]
            if list and #list > 0 then
                any = true
                cy = cy + drawSection(panel, win, c, catName(c), list, x, cy, dw)
            end
        end
        if not any and (s.search or "") ~= "" then
            cy = cy + T.px(6)
            cy = cy + M.drawEmptyLine(panel, x + T.px(8), cy, dw - T.px(16), tr("UI_ZeD_Ambt_NoMatch"))
        end
        return cy
    end)
    -- the band at the foot; the question before a change takes its place (Cancel and the verb)
    local by = y + h - bandH
    s.askRects = nil
    if s.ask then
        local v = openOne(win)
        if not v or v.name ~= s.ask then s.ask = nil
        else
            local q = getText(v.isActive and "IGUI_LSAmbitions_Confirm_Deactivate" or "IGUI_LSAmbitions_Confirm_Activate")
            local _, cancel, verb = M.drawQuestionBand(panel, x, by, w, plain(q),
                tr(v.isActive and "UI_ZeD_Ambt_Deactivate" or "UI_ZeD_Ambt_Activate"),
                { danger = false, win = win, cancelFocus = focusOf(win, "ask:cancel"), verbFocus = focusOf(win, "ask:verb") })
            s.askRects = { cancel = cancel, verb = verb }
        end
    end
    if not s.ask then drawPageBand(panel, win, x, by, w) end
end

-- ---------------------------------------------------------------------------
-- INPUT (routed by the Character window's drawer)
-- ---------------------------------------------------------------------------
function A.onClick(win, x, y)
    if not A.on() then return false end
    local s = st(win)
    if s.ask then
        local r = s.askRects
        if r and inRect(r.verb, x, y) then A.confirm(win); sound(); return true end
        if r and inRect(r.cancel, x, y) then A.cancel(win); return true end
        return true   -- (the question holds the page)
    end
    local zs = win._lsaZones
    if not zs then return false end
    for i = #zs, 1, -1 do
        local z = zs[i]
        if z.fn and inRect(z, x, y) and (not z.scrolls or inRect(s.clip, x, y)) then
            z.fn()
            sound("UISelectListItem")
            return true
        end
    end
    return false
end

function A.focusables(win)
    local s = st(win)
    local out = {}
    if not A.on() then return out end
    if s.ask then
        local r = s.askRects
        if not r then return out end
        for _, k in ipairs({ "cancel", "verb" }) do
            local b = r[k]
            if b then
                out[#out + 1] = { x = b.x, y = b.y, w = b.w, h = b.h, id = "lsa:ask:" .. k, onFocus = function() end,
                    onActivate = function(w) if k == "verb" then A.confirm(w) else A.cancel(w) end end,
                    onCancel = function(w) A.cancel(w) end }
            end
        end
        out._focusIdx = 1
        s.land = nil
        return out
    end
    for _, z in ipairs(win._lsaZones or {}) do
        local inView = not z.scrolls or (s.clip and z.y + z.h > s.clip.y and z.y < s.clip.y + s.clip.h)
        if (z.fn or z.stop) and inView then
            local fn = z.fn
            out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = "lsa:" .. z.id, onFocus = function() end,
                onActivate = function() if fn then fn() end end }
        end
    end
    if s.land then
        for i, e in ipairs(out) do
            if e.id == s.land then out._focusIdx = i; break end
        end
        if out._focusIdx or #out > 0 then s.land = nil end
    end
    return out
end

function A.scrollKey(win)
    local s = st(win)
    local fold = ""
    for _, c in ipairs(A.CATS) do if s.fold[c] then fold = fold .. c end end
    if s.fold.active then fold = fold .. "active" end
    if s.fold.None then fold = fold .. "None" end
    local active = A.counts(player(win))
    return tostring(s.scroll.scrollPos) .. ":" .. tostring(s.sel) .. ":" .. tostring(s.ask) .. ":" .. tostring(s.search)
        .. ":" .. fold .. ":" .. tostring(active)
end

function A.syncChildren(win, onPage)
    onPage = onPage and A.on()
    local f = win._lsaSearch
    if not f then return end
    local s = st(win)
    local show = onPage and s.searchShown ~= false and not ZeD_CharacterWindow.cardOpen(win) and not s.ask
    if f:isVisible() ~= show then f:setVisible(show and true or false) end
    if not show and f.input and f.input:isFocused() then f.input:unfocus() end
end

-- ---------------------------------------------------------------------------
-- REGISTERED WITH ZeD (the add-on API), and the emote wheel's slice opens it
-- ---------------------------------------------------------------------------
function A.register()
    if not (ZeD.JournalTab and ZeD.JournalTab.addPage) then return end
    ZeD.JournalTab.addPage(A.PAGE_ID, {
        key = "IGUI_LSAmbitions_RadialOption",   -- (the wheel slice's own word: "Ambitions")
        order = 20,
        visible = function() return A.on() end,
        render = function(panel, win, x, y, w, h) A.render(panel, win, x, y, w, h) end,
        onClick = function(win, x, y) return A.onClick(win, x, y) end,
        focusables = function(win) return A.focusables(win) end,
        modal = function(win) return st(win).ask and true or false end,
        scroll = function(win) return st(win).scroll end,
        scrollKey = function(win) return A.scrollKey(win) end,
        syncChildren = function(win, shownNow) A.syncChildren(win, shownNow) end,
        searchField = function(win) if st(win).searchShown ~= false then return win._lsaSearch end return nil end,
        placeSearch = function(win, x, y, w, h) A.placeSearch(win, x, y, w, h) end,
    })
end

--- Open the Character window on the Ambitions page for player number pn. True when ZeD's window took it.
function A.open(pn)
    pn = pn or 0
    if not A.on() then return false end
    if not (ZeD_CharacterWindow and ZeD_CharacterWindow.openTab and ZeD.JournalTab and ZeD.JournalTab.openPage) then return false end
    if ZeD.windowsFor and not ZeD.windowsFor(pn) then return false end
    local ok, opened = pcall(ZeD_CharacterWindow.openTab, pn, "journal")
    if not (ok and opened) then return false end
    return ZeD.JournalTab.openPage(pn, A.PAGE_ID) and true or false
end

-- the wheel's slice calls LSAmbtMng.AmbitionsMenu(): ZeD's page instead of the mod's window
local function wrapOpener()
    if not (LSAmbtMng and type(LSAmbtMng.AmbitionsMenu) == "function") or LSAmbtMng._zedAmbt then return end
    local orig = LSAmbtMng.AmbitionsMenu
    LSAmbtMng._zedAmbt = orig
    LSAmbtMng.AmbitionsMenu = function(...)
        -- (split view: the mod's call doesn't say which player, so with more than one local player its own window opens)
        local okN, n = pcall(getNumActivePlayers)
        if okN and type(n) == "number" and n > 1 then return orig(...) end
        local p = getPlayer and getPlayer()
        if p and A.open(p:getPlayerNum()) then return end
        return orig(...)
    end
end
A.wrapOpener = wrapOpener

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(A.register) end
if Events and Events.OnGameStart then Events.OnGameStart.Add(wrapOpener) end
