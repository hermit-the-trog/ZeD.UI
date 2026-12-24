-- ZeDUI/tools/qa/mp_ow1_s37.lua  (Dec 23 2026, QA; tag mp_o1s7): punch S37, on the 1.2 build alone: the three buttons of a member's
-- opened row on the safehouse card (Make VIP or Remove VIP, the game's own Change ownership, Remove) in French, Hungarian and Russian. In single
-- player, after rt_kit.lua, one start of the game per language (mp_ow1_s37.txt).
-- Safehouse & Faction Manager itself does not load on this game (its Workshop copy names a version the game cannot read) and needs a
-- server, so its part is stood in for: ZeD's own claims model is held (ZeD.Claims.qaHold, nothing reaches the game), it holds a
-- made-up safehouse, and that carries what ZeD's support file for the mod (ModSupport/GeneralMod.lua) hands the card, with the
-- same words from the same language file. The card, the row and the press that opens it are the real ones.
-- Pictures: zqa_ow1_s37_<language>_make, zqa_ow1_s37_<language>_remove: each button's words whole, the three clear of each other, of
-- the name and of the window's edge.
if not RT then error("mp_ow1_s37: rt_kit.lua first") end
if isClient() then error("mp_ow1_s37: this one is for single player") end
local Q = RT.make("mp_o1s7")
Q.maySkip = {}
Q.maxMs = 100000
local C, CC, TC, ST = ZeD.Claims, ZeD.ClaimCards, ZeD.TicketCards, ZeD.ServerTab
local M = ZeD.Molecules
local P = { was = {}, ok = true }
P.lang = tostring(Translator.getLanguage():name())
local function tr(k, ...) return ZeD.tr(k, ...) end
local def = ZeD_CharacterWindow._extTabs["server"]

local function hold()
    local w = RT.cw()
    if not w then return end
    w._autoShaded = false
    if w.windowShaded and w.setWindowShaded then w:setWindowShaded(false) end
    w._outSince = getTimestampMs() + 600000
end
local function step(n, fn) Q.step(n, function() hold(); if P.ok then fn() end end) end
local function waitFor(n, max, cond, fn) Q.waitFor(n, max, function() hold(); return not P.ok or cond() end, function(ok) if P.ok then fn(ok) end end) end
local function need(ok, what, detail)
    if ok then return true end
    Q.check(false, "set-up: " .. what, detail)
    P.ok = false
    return false
end
local function st() local w = RT.cw(); return w and w._serverTab end
local function row(name)
    local t = TC.qaState(st())
    for _, it in ipairs(t.items or {}) do if it.k == "member" and it.name == name then return it, t end end
    return nil, t
end
local function hitOf(t, c) for _, h in ipairs(t.hits or {}) do if h.c == c then return h end end; return nil end

-- a member's button, as S.extras in ModSupport/GeneralMod.lua makes it
local function vip(who, is)
    return { id = "vip", text = tr(is and "UI_ZeD_Sfm_RemoveVip" or "UI_ZeD_Sfm_MakeVip"), help = tr(is and "UI_ZeD_Sfm_HelpRemoveVip" or "UI_ZeD_Sfm_HelpMakeVip"),
        done = tr(is and "UI_ZeD_Sfm_NoVip" or "UI_ZeD_Sfm_NowVip", who), run = function() end }
end

step(5, function()
    if not need(C ~= nil and C.addExtras ~= nil and tr("UI_ZeD_Sfm_MakeVip") ~= "UI_ZeD_Sfm_MakeVip", "this is the 1.2 build, which has the mod's buttons") then return end
    need(P.lang == "FR" or P.lang == "HU" or P.lang == "RU", "the game runs in French, Hungarian or Russian (-Language FR, HU or RU)", "language " .. P.lang)
end)
step(2, function()
    local me = RT.p:getUsername()
    for _, k in ipairs({ "qaHold", "qaCaps", "qaCanCreate", "qaHours", "qaTaken", "qaOthers", "rules", "safe", "fac", "wars", "invites", "info", "sent", "claim" }) do P.was[k] = C[k] end
    P.tcHold, P.players, P.askedAt, P.visible = TC.qaHold, ST.players, ST.askedAt, def.visible
    P.staged = true
    C.qaHold, TC.qaHold = true, true
    C.qaCaps, C.qaTaken, C.qaCanCreate, C.qaHours, C.qaOthers = {}, {}, true, 288, { safe = {}, fac = {} }
    C.rules = { player = true, admin = false, claimDay = 5, anyBuilding = false, trespass = false, loot = false, fire = false, respawn = true,
        removal = 72, ownerOff = false, faction = true, factionDay = 3, tagNeeds = 3, war = true, warDelay = 600, warLength = 3600 }
    C.fac, C.wars, C.invites, C.info, C.sent = nil, {}, {}, {}, { safe = {}, fac = {} }
    C.claim = { ok = false, lines = {}, at = "x", t = getTimestampMs() + 600000 }
    C.safe = { id = "s1", title = "Riverside Motel", owner = me, x = 6347, y = 5372, location = "Riverside", created = "Nov 2, 1993",
        respawn = true, isOwner = true, manage = true, names = { me, "Rosa", "tjk" } }
    C.safe.extras = { { id = "qa", sig = "tjk,VIP 1/3", right = "VIP 1/3", marks = { tjk = "VIP" }, acts = { Rosa = vip("Rosa", false), tjk = vip("tjk", true) },
        rowHelp = function(owner, remove) return tr("UI_ZeD_Sfm_HelpRow", tr("UI_ZeD_Sfm_MakeVip"), owner, remove) end,
        foot = { id = "border", text = tr("UI_ZeD_Sfm_Highlight"), on = false, help = tr("UI_ZeD_Sfm_HelpHighlight"), run = function() end } } }
    C.seq = (C.seq or 0) + 1
    ST.players = { { user = me, name = me }, { user = "Rosa", name = "Rosa" }, { user = "tjk", name = "tjk" } }
    ST.askedAt = getTimestampMs() + 600000
    def.visible = function() return true end      -- (the tab is there on a server alone)
    RT.pairOpen()
end)
do
    local n = 0
    waitFor(20, 900, function()
        n = n + 1
        local w, s = RT.cw(), st()
        if w and w._activeTab == "server" and s and s.sh then return true end
        if n % 20 == 0 then ZeD_CharacterWindow.openTab(RT.pn, "server") end
        return false
    end, function(ok) if need(ok, "the Server tab shows", "tab " .. tostring(RT.cw() and RT.cw()._activeTab)) then CC.qaOpen(RT.cw(), st(), "safe") end end)
end
waitFor(5, 300, function() return st().card ~= nil and row("Rosa") ~= nil and TC.qaState(st()).csh ~= nil end, function(ok) need(ok, "the safehouse card is open with its members") end)

-- one member's row brought into sight, opened with a click, its three buttons measured as they are drawn, a picture
local function look(name, is)
    local function toSight()
        local it, t = row(name)
        local max = math.max(0, (t.listH or 0) - (t.csh or 0))
        if max > 0 then t.scroll:setScrollPos(math.max(0, math.min(1, (it.y - t.csh / 3) / max))) end
    end
    step(6, toSight)
    step(8, function()
        local it, t = row(name)
        local h = hitOf(t, it.c)
        if not need(h ~= nil, name .. "'s row is drawn") then return end
        local w = RT.cw()
        w._drawerPanel:onMouseDown(math.floor(h.x + 20), math.floor(h.y + 8))
        w._drawerPanel:onMouseUp(math.floor(h.x + 20), math.floor(h.y + 8))
    end)
    waitFor(4, 200, function() local it = row(name); return it ~= nil and it.acts ~= nil end, function(ok) need(ok, "a click opens " .. name .. "'s row") end)
    step(4, toSight)
    step(30, function()
        local it, t = row(name)
        local r = hitOf(t, it.c)
        local bad, words, boxes = {}, {}, {}
        for i, c in ipairs(it.acts) do
            local h = hitOf(t, c)
            words[i] = "'" .. tostring(c.text) .. "'"
            if not h then bad[#bad + 1] = words[i] .. " is not drawn"
            else
                boxes[#boxes + 1] = h
                words[i] = words[i] .. " " .. math.floor(h.w) .. " wide at " .. math.floor(h.x - r.x) .. "," .. math.floor(h.y - r.y)
                if M.buttonW(c.text) > h.w then bad[#bad + 1] = "'" .. c.text .. "' needs " .. math.floor(M.buttonW(c.text)) .. " and is cut" end
                if h.x < r.x - 1 or h.x + h.w > r.x + r.w + 1 or h.y < r.y - 1 or h.y + h.h > r.y + r.h + 1 then bad[#bad + 1] = "'" .. c.text .. "' sticks out of the row" end
            end
        end
        for i = 1, #boxes do
            for j = i + 1, #boxes do
                local a, b = boxes[i], boxes[j]
                if a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h then bad[#bad + 1] = "buttons " .. i .. " and " .. j .. " overlap" end
            end
        end
        local first = it.acts[1] and it.acts[1].text
        if first == (is and "Remove VIP" or "Make VIP") then bad[#bad + 1] = "the first button is in English" end
        Q.check(#it.acts == 3 and #bad == 0, P.lang .. ", " .. (is and "a VIP's" or "a member's") .. " opened row: its three buttons stand whole and apart inside the row",
            table.concat(words, ", ") .. ", the row " .. math.floor(r.w) .. " wide" .. (#bad > 0 and ("; " .. table.concat(bad, "; ")) or ""))
        getCore():TakeFullScreenshot("zqa_ow1_s37_" .. string.lower(P.lang) .. "_" .. (is and "remove" or "make") .. ".png")
    end)
    step(90, function() end)
end
look("Rosa", false)
look("tjk", true)

Q.mark()
Q.step(3, function()
    if not P.staged then return end
    local w, s = RT.cw(), st()
    if s then s.card = nil end
    def.visible = P.visible
    if w and w._activeTab == "server" then ZeD_CharacterWindow.openTab(RT.pn, "equip") end
    for _, k in ipairs({ "qaHold", "qaCaps", "qaCanCreate", "qaHours", "qaTaken", "qaOthers", "rules", "safe", "fac", "wars", "invites", "info", "sent", "claim" }) do C[k] = P.was[k] end
    C.seq = (C.seq or 0) + 1
    TC.qaHold, ST.players, ST.askedAt = P.tcHold, P.players, P.askedAt
end)
Q.start()
