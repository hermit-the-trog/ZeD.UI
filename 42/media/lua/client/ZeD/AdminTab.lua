-- ZeD-UI/42/media/lua/client/ZeD/AdminTab.lua
-- ============================================================================
-- THE ADMIN TAB — client; an organism.
-- In the World window, for admins only (the game's own test: the role has an admin tool), on a server only. One list:
--   TICKETS        the summary, as drawn; its row opens the queue (ZeD_TicketCards.lua: filters, Find, rows, pages) on a
--                  screen of its own behind st.screen, and a ticket card on top of that behind st.card
--   LOG            its row opens the Log card (ZeD_LogCards.lua)
--   PLAYERS        the one list, online and offline, with role, last seen, warning points and Find; a row opens the
--                  Player card
--   ADMIN POWERS   your own powers, the game's list (ISAdminPowerUI.OptionList), with a line on what each does
--   SERVER MESSAGE typed in place, Repeat every 15, 30, 60, 120 min, and the Stop list
--   ROLES, BANS, SPAWN ITEMS   a row each, opening their cards
--   RULES AND NEWS  a row that opens its card (ZeD_CommunityCards.lua), on a server with that part
--   SERVER EXTRAS  a row that opens its card (ZeD_ExtrasCards.lua)
--   USERS          a row that opens the users card: accounts, passwords, the whitelist (ZeD_AdminUsers.lua)
--   SAFEHOUSES     every safehouse and FACTIONS every faction. The Server tab's cards (ZeD_ClaimCards.lua) hold only your
--                  own, so staff see everyone else's here: pick one to open its staff card on this tab (osafe, ofac). Your
--                  own opens its card in the Server tab
--   MORE TOOLS     the remaining tools: ZeD's cards (statistics, PvP log, climate, zones, server sandbox options), Check
--                  your stats (the stats card, ZeD_StatsCards.lua) and the game's own server options window
-- A.openNext(what) opens this tab from elsewhere (the right-click View safehouse and Check stats, chat, a ticket) and its
-- next frame opens that card.
-- The list's parts above Safehouses and every card are in ZeD_AdminCards.lua. A control this role cannot use stays on
-- the list, gray, and the help band says the capability it needs and the role that has it.
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Tr"
require "ZeD/ServerTab"
require "ZeD/ZeD_WorldWindow"
require "ZeD/ZeD_TicketCards"
require "ZeD/ZeD_Admin"
require "ZeD/ZeD_AdminCards"
require "ZeD/ZeD_ExtrasCards"
require "ZeD/ZeD_LogCards"
require "ZeD/ZeD_CommunityCards"
require "ZeD/ZeD_ClaimCards"
require "ZeD/ZeD_StatsCards"
require "ZeD/ZeD_AdminUsers"
require "ZeD/ZeD_AdminTools"
require "ZeD/ZeD_AdminZones"

ZeD = ZeD or {}
local A = {}
ZeD.AdminTab = A

local TAB_ID = "admin"
local PAD, ROW_GAP, BTN_GAP, SEC_GAP = 10, 4, 6, 8   -- design units
local TAIL_MS = 1000                                 -- the safehouses, factions and tools are read this often

local function tr(k, ...) return ZeD.tr(k, ...) end
local function safe(fn, d) local ok, v = pcall(fn); if ok and v ~= nil then return v end; return d end
local function px(n) return ZeD.T.px(n) end
local function cap(p, name) return safe(function() return p:getRole():hasCapability(Capability[name]) end, false) end

function A.visible()
    if not isClient() then return false end
    local p = getPlayer()
    return p ~= nil and safe(function() return p:getRole():hasAdminTool() end, false)
end

-- ---------------------------------------------------------------------------
-- WHAT THE BUTTONS DO
-- ---------------------------------------------------------------------------
--- A card opened in the other window: on a controller the pad goes with it (Focus.follow). fromPad: the press was
--- the pad's even though no window held it (the world's right-click menu).
function A.padFollow(w, fromPad)
    local Fo = ZeD.Input and ZeD.Input.Focus
    if w and Fo and Fo.follow then pcall(Fo.follow, w, fromPad) end
end

local function openUI(ui) ui:initialise(); ui:addToUIManager(); if ui.setVisible then ui:setVisible(true) end end
local function closeOld(cls, how) if cls and cls.instance then pcall(function() cls.instance[how or "close"](cls.instance) end) end end

-- your own safehouse or faction: its card in the Server tab. False if the tab cannot open
local function ownCard(p, kind)
    if not (ZeD_CharacterWindow and ZeD_CharacterWindow.openTab) then return false end
    if not ZeD_CharacterWindow.openTab(p:getPlayerNum(), "server") then return false end
    ZeD.Claims.openNext = kind
    A.padFollow(ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(p:getPlayerNum()))
    return true
end
local function isOwnHouse(h) local C = ZeD.Claims; return C ~= nil and C.safe ~= nil and C.safe.obj == h end
local function isOwnFaction(f) local C = ZeD.Claims; return C ~= nil and C.fac ~= nil and C.fac.obj == f end

local DO = {}
-- someone else's opens its staff card here (ZeD_ClaimCards.lua, osafe and ofac); your own, its card in the Server tab
function DO.safehouse(p, st, win)
    local h = st.house
    if not h then return end
    if isOwnHouse(h) and ownCard(p, "safe") then return end
    ZeD.ClaimCards.openOther(win, st, "safe", h, "adm:b:safehouse")
end
function DO.faction(p, st, win)
    local f = st.faction
    if not f then return end
    if isOwnFaction(f) and ownCard(p, "faction") then return end
    ZeD.ClaimCards.openOther(win, st, "faction", f, "adm:b:faction")
end
-- the game's remaining windows, opened as its ISAdminPanelUI:onOptionMouseDown opens them; a row with card = true opens
-- ZeD's own card instead (C10 to C14: ZeD_AdminTools.lua, ZeD_AdminZones.lua; server sandbox options in ZeD_SandboxInGame.lua).
-- The users list is the Users row above (ZeD_AdminUsers.lua)
local function card(id) return function(p, win, st) return ZeD.AdminTools.open(win, st, id) end end
local MORE = {
    { id = "options", cap = "SeePublicServerOptions", key = "IGUI_AdminPanel_SeeServerOptions",
      -- (the Server tab's card, ServerTab.lua; it hands staff who change options on to the game's window)
      run = function(p)
          if ZeD.ServerTab and ZeD.ServerTab.openOptionsFor and ZeD.ServerTab.openOptionsFor(p) then return end
          closeOld(ISServerOptions); openUI(ISServerOptions:new(50, 50, 900, 800, p))
      end },
    { id = "sandbox", cap = "SandboxOptions",      key = "IGUI_AdminPanel_SandboxOptions", card = true, run = card("sandbox") },
    { id = "pvplog",  cap = "PVPLogTool",          key = "IGUI_AdminPanel_PVPLogTool", card = true, run = card("pvplog") },
    { id = "zones",   cap = "CanSetupSafehouses", capAlt = "CanSetupNonPVPZone", key = "IGUI_AdminPanel_ZoneEditor", card = true, run = card("zones") },
    { id = "statistics", cap = "GetStatistic",     key = "IGUI_AdminPanel_ShowStatistics", card = true, run = card("statistics") },
    -- your own stats: ZeD's stats card (ZeD_StatsCards.lua), on this tab
    { id = "mystats", cap = "CanSeePlayersStats",  key = "IGUI_AdminPanel_CheckYourStats", help = "UI_ZeD_Adm_HelpMyStats",
      run = function(p, win, st) ZeD.StatsCards.openStats(win, st, p:getUsername(), "adm:b:more:mystats") end },
    { id = "climate", cap = "ClimateManager",      key = "IGUI_Adm_Weather_ClimateControl", card = true, run = card("climate") },
}
A.MORE = MORE

-- Buttons mods add to the game's admin panel (a mod's wrap of its create: RV Interior Manager, PhunInteriors, VFE),
-- read once from a stand-in panel that is never shown: more rows, each pressing the mod's own button. The game's own
-- buttons are left out by name (a mod that wraps their click would make them look like its own). Nothing is made
-- while the panel's create is the game's.
local GAME_BTNS = { "checkStatsBtn", "adminPowerBtn", "itemListBtn", "seeOptionsBtn", "nonpvpzoneBtn", "seeFactionBtn",
    "seeRolesBtn", "seeUsersBtn", "seeSafehousesBtn", "safezoneBtn", "seeTicketsBtn", "miniScoreboardBtn",
    "sandboxOptionsBtn", "climateOptionsBtn", "showStatisticsBtn", "pvpLogTool", "zoneEditor", "cancel" }
local modBtns = nil
function A.modButtons()
    if modBtns then return modBtns end
    modBtns = {}
    local SA, MI = ZeD.StepAside, ZeD.MenuItems
    if not (ISAdminPanelUI and SA and SA.ownerOfFn and MI and MI.buttonsOn) then return modBtns end
    if not SA.ownerOfFn(ISAdminPanelUI.create) then return modBtns end
    local was = ISAdminPanelUI.instance
    local ok, out = pcall(function()
        local o = ISAdminPanelUI:new(-10000, -10000, 220, 400)
        o:initialise()
        local skip = {}
        for _, k in ipairs(GAME_BTNS) do if o[k] then skip[o[k]] = true end end
        return MI.buttonsOn(o, skip)
    end)
    ISAdminPanelUI.instance = was
    if ok and type(out) == "table" then modBtns = out else ZeD.logOnce("admin tab: the mods' admin buttons", out) end
    return modBtns
end

-- ---------------------------------------------------------------------------
-- LAYOUT
-- ---------------------------------------------------------------------------
local function state(win)
    local st = win._adminTab
    if not st then st = { scroll = ZeD_ScrollbarState:new(), items = {}, hits = {}, barRects = {} }; win._adminTab = st end
    return st
end
local function add(L, it) L[#L + 1] = it; return it end
local function head(L, text, count) add(L, { k = "head", text = text, count = count }) end
local function line(L, text) add(L, { k = "line", text = text }) end
local function pick(L, id, text, sub, on) add(L, { k = "pick", id = id, text = text, sub = sub, on = on }) end
local function btns(L, list) if #list > 0 then add(L, { k = "btns", list = list }) end end
local function B(id, text, help, disabled, danger)
    local S = ZeD.ServerTab
    return { id = id, text = (S and S.btnWords) and S.btnWords(text) or text, help = help, disabled = disabled, danger = danger }
end

-- the claims' lists a role may see: the list and how many, or nil and -1 without the capability
local function claimsOf(p, capName, get)
    if not cap(p, capName) then return nil, -1 end
    local list = safe(get, nil)
    return list, list and safe(function() return list:size() end, 0) or 0
end
local function safehouses() return SafeHouse.getSafehouseList() end
local function factions() return Faction.getFactions() end

-- The rows under the Users row. Kept (Dec 22 2026: every safehouse and faction was asked its title and owner, and every
-- tool its capability, on every frame. QA's hunt c01-S1) while the counts, the picks and the admin model hold; read
-- again each second for a claim renamed or given away, and for a role changed
local function tail(p, st)
    local houses, nh = claimsOf(p, "CanSetupSafehouses", safehouses)
    local facs, nf = claimsOf(p, "FactionCheat", factions)
    local M = ZeD.Admin
    local X = ZeD.Text
    local ep = X and X.wordsEpoch and X.wordsEpoch() or false
    local now = getTimestampMs()
    local c = st.tail
    if c and c.p == p and c.nh == nh and c.nf == nf and c.house == st.house and c.faction == st.faction and c.seq == M.seq and c.caps == M.qaCaps
            and c.ep == ep and now >= c.at and now - c.at < TAIL_MS then
        return c.items
    end
    local L = {}
    st.tail = { items = L, p = p, nh = nh, nf = nf, house = st.house, faction = st.faction, seq = M.seq, caps = M.qaCaps, ep = ep, at = now }
    -- SAFEHOUSES: every one. The Server tab's cards hold only your own
    if nh >= 0 then
        local list, n = houses, nh
        head(L, getText("IGUI_AdminPanel_SeeSafehouses"), n)
        if n == 0 then line(L, tr("UI_ZeD_Adm_NoSafehouses")) end
        for i = 0, n - 1 do
            local h = list:get(i)
            local title = safe(function() return h:getTitle() end, "")
            local owner = safe(function() return h:getOwner() end, "")
            local on = st.house == h
            pick(L, "h:" .. i, (title ~= "" and title) or owner, tr("UI_ZeD_Adm_OwnedBy", owner), on)
            L[#L].house = h
            if on then btns(L, { B("safehouse", tr("UI_ZeD_Adm_Open"), tr(isOwnHouse(h) and "UI_ZeD_Adm_HelpOpenOwn" or "UI_ZeD_Adm_HelpOpenSafeCard")) }) end
        end
    end
    -- FACTIONS: every one, the same
    if nf >= 0 then
        local list, n = facs, nf
        head(L, getText("IGUI_AdminPanel_SeeFaction"), n)
        if n == 0 then line(L, tr("UI_ZeD_Adm_NoFactions")) end
        for i = 0, n - 1 do
            local f = list:get(i)
            local on = st.faction == f
            pick(L, "f:" .. i, safe(function() return f:getName() end, ""), tr("UI_ZeD_Adm_OwnedBy", safe(function() return f:getOwner() end, "")), on)
            L[#L].faction = f
            if on then btns(L, { B("faction", tr("UI_ZeD_Adm_Open"), tr(isOwnFaction(f) and "UI_ZeD_Adm_HelpOpenOwn" or "UI_ZeD_Adm_HelpOpenFacCard")) }) end
        end
    end
    -- MORE TOOLS: the game's own windows
    local more = {}
    for _, m in ipairs(MORE) do
        local ok = M.can(m.cap) or (m.capAlt ~= nil and M.can(m.capAlt))
        more[#more + 1] = B("more:" .. m.id, getText(m.key), ok and tr(m.help or (m.card and "UI_ZeD_Adm_HelpMoreCard" or "UI_ZeD_Adm_HelpMore")) or M.why(m.cap), not ok)
    end
    for i, mb in ipairs(A.modButtons()) do more[#more + 1] = B("mod:" .. i, mb.text, tr("UI_ZeD_Msg_HelpCardButton", mb.text)) end
    add(L, { k = "head", text = tr("UI_ZeD_Adm_MoreTools"), right = tr("UI_ZeD_Adm_MoreLine") })
    btns(L, more)
    return L
end

local function build(p, st, win)
    local L = {}
    ZeD.AdminCards.homeItems(L, win, st, p)
    -- USERS: accounts, passwords and the whitelist (ZeD_AdminUsers.lua)
    ZeD.AdminUsers.homeRow(L, st, win)
    for _, it in ipairs(tail(p, st)) do L[#L + 1] = it end
    return L
end

-- each item's place; a row of buttons wraps to the next line when the width runs out
local function measure(L, w)
    local T = ZeD.T
    local M = ZeD.Molecules
    local f2h = ZeD.TM:getFontHeight(T.fontF2)
    local inner = w - 2 * px(PAD)
    local y = 0
    for i, it in ipairs(L) do
        if it.k == "head" then
            if i > 1 then y = y + px(SEC_GAP) end
            it.h = px(20)
        elseif it.k == "pick" then
            it.h = f2h + px(ROW_GAP) * 2
        elseif it.k == "line" then
            it.h = f2h + px(ROW_GAP)
        elseif it.k == "tk" then
            -- (a tick, a chip or a field that comes first under a heading stands 6u clear of the heading's line: punch
            -- 351. Its item may leave some of that itself)
            local room = i > 1 and L[i - 1].k == "head" and ZeD.TicketCards.topRoom(it)
            if room then y = y + math.max(0, px(6) - px(room)) end
            it.h = ZeD.TicketCards.itemH(it, inner)
        elseif it.k == "btns" then
            y = y + px(BTN_GAP)
            local bx, by = 0, 0
            for _, b in ipairs(it.list) do
                b.w = math.min(inner, M.buttonW(b.text))
                if bx > 0 and bx + b.w > inner then bx = 0; by = by + T.buttonH + px(BTN_GAP) end
                b.dx, b.dy = bx, by
                bx = bx + b.w + px(BTN_GAP)
            end
            it.h = by + T.buttonH + px(BTN_GAP)
        end
        it.y = y
        y = y + it.h
    end
    return y + px(PAD)
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
local _fo = {}
local function focusOf(win, id)
    local Fo = ZeD.Input and ZeD.Input.Focus
    if Fo and Fo.isFocused and Fo.isFocused(win, nil, id) then _fo.win = win; return _fo end
    return nil
end

local function drawPick(panel, win, st, it, x, dy, cw, mx, my)
    local T = ZeD.T
    local pad = px(PAD)
    local rx, rw = x + pad, cw - 2 * pad
    local hov = mx ~= nil and mx >= rx and mx < rx + rw and my >= dy and my < dy + it.h
    if it.on then local a = T.accent; panel:drawRect(rx, dy, rw, it.h, 0.25, a.r, a.g, a.b)
    elseif hov then local hv = T.hover; panel:drawRect(rx, dy, rw, it.h, hv.a or 0.1, hv.r, hv.g, hv.b) end
    local f = focusOf(win, "adm:" .. it.id)
    if f and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, rx, dy, rw, it.h, f) end
    local tc = T.text
    local ty = dy + px(ROW_GAP)
    panel:drawText(it.text, rx + px(4), ty, tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
    if it.sub then
        local td = T.textDim
        local sw = ZeD.TM:MeasureStringX(T.fontF2, it.sub)
        panel:drawText(it.sub, rx + rw - sw - px(4), ty, td.r, td.g, td.b, td.a or 1, T.fontF2)
    end
    st.hits[#st.hits + 1] = { x = rx, y = dy, w = rw, h = it.h, item = it }
end

local function drawItem(panel, win, st, it, x, dy, cw, mx, my)
    local T = ZeD.T
    local M = ZeD.Molecules
    local pad = px(PAD)
    if it.k == "head" then
        M.drawSectionHeader(panel, x + pad, dy, cw - pad, it.text, it.count, true, false, nil, nil, pad, nil, true)
        if it.right then
            ZeD.Atoms.drawTextRight(panel, it.right, x + cw - pad, dy + math.floor((it.h - ZeD.TM:getFontHeight(T.fontF1)) / 2), T.fontF1, T.textDim)
        end
    elseif it.k == "tk" then
        ZeD.TicketCards.drawItem(panel, win, st, it, x, dy, cw, mx, my)
    elseif it.k == "line" then
        M.drawEmptyLine(panel, x + pad, dy, cw - 2 * pad, it.text)
    elseif it.k == "pick" then
        drawPick(panel, win, st, it, x, dy, cw, mx, my)
    elseif it.k == "btns" then
        for _, b in ipairs(it.list) do
            local bx, by = x + pad + b.dx, dy + b.dy
            local hov = mx ~= nil and mx >= bx and mx < bx + b.w and my >= by and my < by + T.buttonH
            M.drawButton(panel, bx, by, b.w, T.buttonH, b.text, b.danger and "danger" or "default", hov and isMouseButtonDown(0), nil,
                { hover = hov, disabled = b.disabled, help = b.help, win = win, focus = focusOf(win, "adm:b:" .. b.id) })
            st.hits[#st.hits + 1] = { x = bx, y = by, w = b.w, h = T.buttonH, btn = b }
        end
    end
end

-- the controller's focus kept in view; returns the offset
local function follow(win, scroll, maxOff, sh)
    local Fo = ZeD.Input and ZeD.Input.Focus
    local fe = Fo and Fo.getFocusedWindow and Fo.getFocusedWindow(win.playerNum) == win and Fo.getFocusedElement and Fo.getFocusedElement(win)
    if fe and fe.adm and fe.cy and maxOff > 0 then
        local off0 = math.floor(scroll.scrollPos * maxOff)
        local off1 = off0
        if fe.cy < off0 then off1 = fe.cy elseif fe.cy + (fe.h or 0) > off0 + sh then off1 = fe.cy + (fe.h or 0) - sh end
        if off1 ~= off0 then scroll:setScrollPos(math.max(0, math.min(1, off1 / maxOff))) end
    end
end

local function backToTab(win, st)
    st.screen = nil
    st.homeKey = nil
    ZeD.TicketCards._D.focusId(win, st, "adm:tk:sum:tickets")
end

--- A card asked for from outside the tab. what: { kind = "osafe" | "ofac", obj } or { kind = "pstats" | "pinv", user, oid }.
--- True once the tab shows; false if it can't (not staff, the window away): the caller then opens the game's window.
function A.openNext(what, playerNum, fromPad)
    if not A.visible() or not (ZeD_WorldWindow and ZeD_WorldWindow.openTab) then return false end
    A.next = what
    local ok, shown = pcall(ZeD_WorldWindow.openTab, playerNum or 0, TAB_ID)
    if not (ok and shown) then
        A.next = nil
        return false
    end
    -- (opened from the Character window, a ticket's Player card: the pad comes along to the card)
    A.padFollow(ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerNum or 0), fromPad)
    return true
end

local function openWaiting(win, st)
    local n = A.next
    if not n then return end
    A.next = nil
    local held = ZeD.TicketCards.setAside(win, st)
    st.screen = nil
    local ok, err = pcall(function()
        if n.kind == "osafe" or n.kind == "ofac" then
            ZeD.ClaimCards.openOther(win, st, (n.kind == "osafe") and "safe" or "faction", n.obj, "adm:tk:sum:tickets")
        elseif n.kind == "pstats" then
            ZeD.StatsCards.openStats(win, st, n.user, "adm:tk:p:" .. tostring(n.user))
        elseif n.kind == "pinv" then
            ZeD.StatsCards.openInv(win, st, n.user, n.oid, "adm:tk:p:" .. tostring(n.user))
        end
    end)
    ZeD.TicketCards.over(st, held)
    if not ok then ZeD.logOnce("admin tab: open " .. tostring(n.kind), err) end
end

function A.render(panel, win, x, y, w, h)
    local T = ZeD.T
    local M = ZeD.Molecules
    local st = state(win)
    local p = win._playerObj or getPlayer()
    if not p then return end
    local TC = ZeD.TicketCards
    TC.bind(win, st, "adm:tk:", "worldTabContent")
    ZeD.AdminCards.frame(win, st)
    openWaiting(win, st)
    if st.card then
        TC.renderCard(panel, win, st, x, y, w, h)
        return
    end
    ZeD.Admin.watch()
    local onQueue = st.screen == "tickets"
    local L = {}
    if onQueue then
        TC.queueItems(L, win, st)
    else
        if ZeD.Admin.can("AnswerTickets") then TC.queueWatch(st) end
        L = build(p, st, win)
    end
    st.items = L
    local headH
    if onQueue then
        headH = M.drawCardBackBar(panel, x, y, w, getText("UI_userpanel_tickets"), nil, false, false, st.barRects,
            { win = win, focusParts = { back = focusOf(win, "adm:back") }, backHelp = tr("UI_ZeD_Tk_BackQueue") })
    else
        headH = M.getTabHeaderH()
    end
    -- with the controller the help band holds the prompts: a grayed stop's reason and a press's answer get a line here
    local words = (not onQueue) and TC.padWords(win, st) or nil   -- (the queue says these in its own list)
    local lineH, lineWords = TC._D.footLine({}, w, words, 0)
    local sy, sh = y + headH, h - headH - lineH
    local listH = measure(L, w - T.sp.scrollbarW)
    local scroll = st.scroll
    local needs = listH > sh
    scroll.visible = needs
    local maxOff = math.max(0, listH - sh)
    if needs then
        scroll.x, scroll.y, scroll.height = x + w - T.sp.scrollbarW, sy, sh
        scroll:setBarSize(sh / math.max(1, listH))
        follow(win, scroll, maxOff, sh)
    else
        scroll:setScrollPos(0)
    end
    local off = needs and math.floor(scroll.scrollPos * maxOff) or 0
    st.off, st.sy, st.x, st.w = off, sy, x, w
    local Fo = ZeD.Input and ZeD.Input.Focus
    local mx, my = panel:getMouseX(), panel:getMouseY()
    if not (mx >= x and mx < x + w and my >= sy and my < sy + sh) or (Fo and Fo.cuesVisible and Fo.cuesVisible()) then mx, my = nil, nil end
    local cw = w - (needs and T.sp.scrollbarW or 0)
    st.hits = {}
    TC.beginList(win, st, sy, sh, onQueue and TC.queueHelp(st) or ZeD.AdminCards.homeHelp())
    panel:setStencilRect(x, sy, w, sh)
    for _, it in ipairs(L) do
        local dy = sy + it.y - off
        if dy + it.h >= sy and dy <= sy + sh then drawItem(panel, win, st, it, x, dy, cw, mx, my) end
    end
    panel:clearStencilRect()
    -- (PZ clips do not nest: the list's rect, once cleared, stays shut to what draws next, so the
    -- whole tab is opened again for the scrollbar and the pop-up over the list...)
    panel:setStencilRect(0, 0, panel:getWidth(), panel:getHeight())
    if not onQueue then
        M.drawTabHeader(panel, x, y, w, TC.tabLabel(tr("UI_ZeD_World_TabAdmin")), false, false, true)
        ZeD.AdminCards.drawYou(panel, x, y, w, headH)
    end
    if needs then scroll:draw(panel) end
    if lineH > 0 then TC._D.drawFootLine(panel, x, y + h - lineH, w, lineH, lineWords) end
    TC.endList(panel, win, st, sy, sy + sh)
    -- (...and that clip comes off here: the tab ends with the clips it started with. One left on
    -- hides the window's tab strip and footer.)
    panel:clearStencilRect()
end

-- ---------------------------------------------------------------------------
-- INPUT
-- ---------------------------------------------------------------------------
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end

local function choose(st, it)
    if it.house then
        if st.house == it.house then st.house = nil else st.house = it.house end   -- (QA, Nov 20 2026: "(x == v) and nil or v" never gives nil, so a second click never cleared it)
    elseif it.faction then
        if st.faction == it.faction then st.faction = nil else st.faction = it.faction end   -- (QA, Nov 20 2026: "(x == v) and nil or v" never gives nil, so a second click never cleared it)
    end
    sound("UISelectListItem")
end

local function press(win, st, b)
    if b.disabled then return end
    local p = win._playerObj or getPlayer()
    if not p then return end
    sound()
    local id = b.id
    local ok, err = true, nil
    if id:sub(1, 5) == "more:" then
        local want = id:sub(6)
        for _, m in ipairs(MORE) do if m.id == want then ok, err = pcall(m.run, p, win, st) end end
    elseif id:sub(1, 4) == "mod:" then
        local mb = A.modButtons()[tonumber(id:sub(5))]
        if mb then ok, err = pcall(mb.fn) end
    elseif DO[id] then
        ok, err = pcall(DO[id], p, st, win)
    end
    if not ok then ZeD.logOnce("admin tab " .. id, err) end
end

function A.onClick(win, x, y)
    local st = state(win)
    local TC = ZeD.TicketCards
    if st.card then
        TC.cardClick(win, st, x, y)
        return
    end
    -- (the filters' list is modal, as on a card: this press answers it, or it stays open over the Admin home)
    if st.tk and st.tk.popup then
        TC.listClick(win, st, x, y)
        return
    end
    local r = st.barRects and st.barRects.back
    if st.screen == "tickets" and r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h then
        sound()
        backToTab(win, st)
        return
    end
    local sc = st.scroll
    if sc.visible and x >= sc.x and x < sc.x + sc.width and y >= sc.y and y < sc.y + sc.height then
        sc:handleMouseDown(y - sc.y)
        return
    end
    if TC.listClick(win, st, x, y) then return end
    for _, hz in ipairs(st.hits or {}) do
        if x >= hz.x and x < hz.x + hz.w and y >= hz.y and y < hz.y + hz.h then
            if hz.btn then press(win, st, hz.btn)
            else choose(st, hz.item) end
            return
        end
    end
end

-- the controller's stops: each row to pick, each tick box and each button, in reading order
function A.buildFocusables(win)
    local st = win._adminTab
    if not st then return {} end
    local TC = ZeD.TicketCards
    if st.card then return TC.cardStops(win, st) end
    local out = {}
    if TC.popupStops(st, out) then return out end
    local sy, off, x0 = st.sy or 0, st.off or 0, (st.x or 0) + px(PAD)
    local onQueue = st.screen == "tickets"
    local r = st.barRects and st.barRects.back
    if onQueue and r then
        out[#out + 1] = { x = r.x, y = math.min(r.y, sy - off - r.h), w = r.w, h = r.h, id = "adm:back", promptA = tr("UI_ZeD_Tk_PromptBack"),
            onFocus = function() end, onActivate = function(w) backToTab(w, st) end }
    end
    for _, it in ipairs(st.items or {}) do
        local dy = sy + it.y - off
        if it.k == "tk" then
            TC.itemStops(out, st, it, x0, dy, st.w or 0, "adm")
        elseif it.k == "pick" then
            local item = it
            out[#out + 1] = { x = x0, y = dy, w = px(200), h = it.h, cy = it.y, id = "adm:" .. it.id, adm = true,
                onFocus = function() end, onActivate = function() choose(st, item) end }
        elseif it.k == "btns" then
            for _, b in ipairs(it.list) do
                local bb = b
                out[#out + 1] = { x = x0 + b.dx, y = dy + b.dy, w = b.w, h = ZeD.T.buttonH, cy = it.y + b.dy, id = "adm:b:" .. b.id, adm = true,
                    help = b.help, tkWhy = function() return bb.disabled and bb.help or nil end,
                    onFocus = function() end, onActivate = function(w) press(w, st, bb) end }
            end
        end
    end
    if onQueue then
        for _, e in ipairs(out) do
            e.onCancel = function(w) backToTab(w, st) end
            e.promptB = tr("UI_ZeD_Tk_PromptBack")
        end
    end
    return out
end

-- the controller's stops are rebuilt when the list's shape or its scroll changes
function A.scrollKey(win)
    local st = win._adminTab
    if not st then return nil end
    if st.card then return ZeD.TicketCards.cardKey(st) end
    local parts = { tostring(st.off or 0), ZeD.TicketCards.listKey(st), tostring(st.screen) }
    for _, it in ipairs(st.items or {}) do
        if it.k == "btns" then parts[#parts + 1] = "b" .. #it.list
        elseif it.k == "pick" then parts[#parts + 1] = "p" end
    end
    return table.concat(parts, ",")
end

-- ---------------------------------------------------------------------------
-- THE TAB: admins on a server only
-- ---------------------------------------------------------------------------
require "ZeD/ZeD_TabPx"
if ZeD.TabPx and ZeD.TabPx.ICONS then ZeD.TabPx.ICONS[TAB_ID] = true end

ZeD_WorldWindow.addTab({
    id = TAB_ID, after = "vehicle", group = 2, glyph = "D",
    iconName = "admin-tab-white",
    label = function() return ZeD.TicketCards.tabLabel(tr("UI_ZeD_World_TabAdmin")) end,
    visible = function() return A.visible() end,
    wheelHide = function() return not A.visible() end,   -- (on the D-pad wheels only for an admin on a server)
    render = A.render,
    scroll = function(win)
        local st = win._adminTab
        return st and (ZeD.TicketCards.activeScroll(st) or st.scroll) or nil
    end,
    onClick = A.onClick,
    buildFocusables = A.buildFocusables,
    scrollKey = A.scrollKey,
})

return A
