-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ModPages.lua
-- ============================================================================
-- OTHER MODS' PAGES OF THE GAME'S CHARACTER WINDOW, AS TABS (client; Dec 10 2026, 1.2)
-- A mod adds a page to the game's Character window with ISTabPanel:addView (on its own, or through TchernoLib's
-- addCharacterPageTab). ZeD shows its own window in its place, so the page had nowhere to show. Here each such page
-- is a tab on ZeD's Character window rail, under the page's own name, with the mod's OWN panel living in the drawer:
-- at its own size, scrolled where it is larger, the mouse, wheel and pad reaching it as in the game's window.
--
-- How a page is found: once a second the pages of getPlayerInfoPanel(n) are looked over; any that is not one of the
-- game's five, nor one ZeD already carries (a ModSupport tab of the same name, or a mod on ZeD.StepAside.SUPPORTED),
-- gets a tab (ZeD_CharacterWindow.addTab). No such page: that look is all it costs.
--
-- The game's own pages (the second bridge): a mod that draws on the game's Info, Skills, Health, Protection or
-- Temperature page drew on a page ZeD does not show. Such a page gets a tab of its own here, right under ZeD's tab of
-- the same page, named for the page and the mod: "Health (The Only Cure)". Told by the functions themselves: a drawing
-- function of the page's class (DRAWS) that a mod's file holds now, asked once a game, about a second in. A mod that
-- only changes what a button does, a menu or the trait words reaches ZeD's own tabs already, and gets none. Limit:
-- only the mod that wrapped a function last is seen. LEFT_OUT: mods whose drawing there only hides or fixes something
-- of the game's page, so their tab would show the player nothing new.
--
-- How it shows (host / release): the game's own tab panel is asked for the page first (activateView), so the mod's
-- "shown now" code runs as in the game; then the panel's element moves into a plain panel in ZeD's drawer. Its Lua
-- .parent stays the game's tab panel: mods climb it (self.parent.parent:close(), setWidthAndParentWidth), and the
-- game's SaveLayout reads it to tell a torn-off page. Only the Java side changes parents. Leaving the tab, closing
-- the window or safe mode hands the panel back.
--
-- The pad: the page is one stop in the drawer. The D-pad scrolls it; A hands the pad to the mod's panel when the
-- panel takes one; B, LB and RB there bring it back to ZeD's window (the bumpers step tabs as ever).
--
-- One mod's error never breaks the window: the panel's prerender, render and update run under pcall while it is
-- hosted, a clip it leaves set is taken off, and after FAILS errors its tab goes for the rest of the game.
--
-- Test: ZeDUI/tools/qa/char_pages_sim.lua
-- ============================================================================

require "ISUI/ISPanel"
require "ZeD/Tokens"
require "ZeD/SafeMode"
require "ZeD/Molecules"
require "ZeD/ZeD_TabPx"
require "ZeD/ZeD_StepAside"
require "ZeD/ZeD_CharacterWindow"
require "ZeD/ZeD_SkillTipLines"
require "ZeD/ZeD_HealthPartLines"

ZeD = ZeD or {}
ZeD.ModPages = ZeD.ModPages or {}
local MP = ZeD.ModPages

local FAILS = 5                 -- errors before a page's tab goes
local TAB = "modpage:"          -- an added tab's id: this and the page's name
local STOP = "modpage:view"     -- the pad's one stop, over the page
local PLAIN_ICON = "craft"      -- the tools: a plain icon for any mod's page (ZeD_TabPx)

MP.pages = MP.pages or {}       -- [player number] = { [tab id] = page }
MP.held = MP.held or {}         -- [player number] = the state of the page in that player's drawer
MP.tabs = MP.tabs or {}         -- [tab id] = true: a tab ZeD's window has
MP.last = MP.last or "skills"   -- the tab the next page goes after

local function safe(fn, ...) local ok, r = pcall(fn, ...); if ok then return r end return nil end

-- ---------------------------------------------------------------------------
-- finding the pages
-- ---------------------------------------------------------------------------
local GAME_VIEWS = { "charScreen", "characterView", "healthView", "protectionView", "clothingView" }
local GAME_NAMES = { "IGUI_XP_Info", "IGUI_XP_Skills", "IGUI_XP_Health", "IGUI_XP_Protection", "IGUI_XP_ClothingIns" }

local function gamesOwn(info, v)
    for _, f in ipairs(GAME_VIEWS) do if info[f] == v.view then return true end end
    for _, k in ipairs(GAME_NAMES) do if v.name == getText(k) then return true end end
    return false
end

-- the mod a page's panel came from: the first of its functions written in a mod's file
local function modOfView(mods, view)
    local t, hops = view, 0
    -- (as far as the game's own plain panels, which hold hundreds of functions and say nothing)
    while type(t) == "table" and hops < 6 and t ~= ISUIElement and t ~= ISPanel and t ~= ISPanelJoypad do
        for _, f in pairs(t) do
            if type(f) == "function" then
                local m = ZeD.StepAside.ownerOfFn(f, mods)
                if m then return m end
            end
        end
        t, hops = getmetatable(t), hops + 1
    end
    return nil
end

-- true when ZeD shows this page some other way already
local function carried(v)
    for id, def in pairs(ZeD_CharacterWindow._extTabs) do
        if not MP.tabs[id] and def.label and safe(def.label) == v.name then return true end
    end
    MP.mods = MP.mods or ZeD.StepAside.mods()
    local m = modOfView(MP.mods, v.view)
    return m ~= nil and ZeD.StepAside.SUPPORTED[m.id] == true
end

--- The page a tab shows for player pn, or nil (none, one that kept failing, or the window is the game's again).
function MP.page(pn, id)
    if ZeD.Safe.on("charinfo") then return nil end
    local of = MP.pages[pn or 0]
    local p = of and of[id]
    if p and not p.dead then return p end
    return nil
end

-- ---------------------------------------------------------------------------
-- the game's own pages, where a mod draws on one
-- ---------------------------------------------------------------------------
local DRAWS = { "render", "prerender", "create", "createChildren", "doDrawItem", "updateTooltip" }
local GAME_PAGES = {
    { key = "identity", view = "charScreen", word = "IGUI_XP_Info", group = 2, iconName = "identy-tab-white",
      classes = { "ISCharacterScreen" } },
    { key = "skills", view = "characterView", word = "IGUI_XP_Skills", group = 2, iconName = "skills-tab-white",
      classes = { "ISCharacterInfo", "ISSkillProgressBar" } },
    { key = "health", view = "healthView", word = "IGUI_XP_Health", group = 1, iconName = "health-tab-white",
      classes = { "ISHealthPanel", "ISHealthBodyPartListBox", "ISHealthBodyPartPanel" } },
    { key = "equip", view = "protectionView", word = "IGUI_XP_Protection", group = 1, iconName = "equipment-tab-white",
      classes = { "ISCharacterProtection" } },
    { key = "thermal", view = "clothingView", word = "IGUI_XP_ClothingIns", group = 1, iconName = "thermal-tab-white",
      classes = { "ISClothingInsPanel" } },
}
local LEFT_OUT = { BiggerCharacterAvatarMedium = true, BiggerCharacterAvatarLarge = true, BiggerCharacterAvatarExtraLarge = true,
    EURY_BETTERUI = true, ImmersiveWeighing = true, GrowStubble = true, ExactMinuteClock = true,
    twistbetterpause = true, twistbetterpause_cleanui_compat = true,
    -- (the hair menus are on ZeD's Info tab: ZeD_HairBeard; the blood draw and the vaccine are in the part's own menu)
    NeatUI_Hairstyler = true, improvedhairmenubuild42 = true, ZVirusVaccine42BETA = true }

-- mods whose drawing on a skill's bar is only its tooltip: their lines show in ZeD's skill card (ZeD_SkillTipLines), as do
-- those of every mod that words the tooltip (updateTooltip), so neither is a reason for a second Skills tab
local TIP_ONLY = { EURY_DST = true }

-- (the same for the lines under a body part, the list's doDrawItem: ZeD_HealthPartLines has them on ZeD's Health tab)

-- the names of the mods that draw on a game page (two at most), or nil
local function drawersOf(g, view)
    local names, seen = {}, {}
    local function look(t)
        if type(t) ~= "table" then return end
        local bar, parts = t == ISSkillProgressBar, t == ISHealthBodyPartListBox
        -- (Dec 22 2026, c36-B6: the game's rawget goes on to the class's parent when t has no k of its own, so a
        -- mod that draws on every list of the game was said to draw on this page: only what is t's own counts)
        local up = getmetatable(t)
        for _, k in ipairs(DRAWS) do
            local fn = rawget(t, k)
            if up and fn == up[k] then fn = nil end
            local m = not (bar and k == "updateTooltip") and not (parts and k == "doDrawItem") and ZeD.StepAside.ownerOfFn(fn, MP.mods)
            if m and not (bar and TIP_ONLY[m.id]) and not seen[m.id] and not LEFT_OUT[m.id] and not ZeD.StepAside.SUPPORTED[m.id] then
                seen[m.id] = true
                if #names < 2 then names[#names + 1] = m.name end
            end
        end
    end
    for _, c in ipairs(g.classes) do look(_G[c]) end
    look(view)
    return #names > 0 and table.concat(names, ", ") or nil
end

--- What each game page is drawn on by: { [the page's key] = the mods' names }, worked out once a game.
function MP.findDrawers(info)
    MP.mods = MP.mods or ZeD.StepAside.mods()
    MP.drawers = {}
    for _, g in ipairs(GAME_PAGES) do MP.drawers[g.key] = drawersOf(g, info[g.view]) end
end

local function pnOf(win) return win and win.playerNum or 0 end

--- A tab on the Character window's rail for the pages of one id. def: label(), icon (a ZeD_TabPx icon), iconName
--- (the wheels' icon), after (a tab id), group.
function MP.addTab(id, def)
    if MP.tabs[id] then return end
    MP.tabs[id] = true
    ZeD.TabPx.ICONS[id] = true
    ZeD.TabPx.ALIAS[id] = def.icon
    ZeD_CharacterWindow.addTab({
        id = id, after = def.after, group = def.group, glyph = "M", iconName = def.iconName,
        label = def.label,
        visible = function(win) return MP.page(pnOf(win), id) ~= nil end,
        render = function(panel, win, x, y, w, h) return MP.render(panel, win, id, x, y, w, h) end,
        onClick = function() end,   -- (the press is the page's own panel's; the rest of the drawer has none)
        buildFocusables = MP.focusables,
        scrollKey = MP.scrollKey,
        onWindowFrame = function(win, drawerW) return MP.frame(win, id, drawerW) end,
    })
end

local function scan(pn)
    local info = safe(getPlayerInfoPanel, pn)
    local tp = info and info.panel
    local old = MP.pages[pn]
    if not (tp and type(tp.viewList) == "table") then MP.pages[pn] = nil; return end
    if not MP.drawers then MP.findDrawers(info) end
    local of
    -- the page for a view of the game's tab panel: last second's, unless the view is another now
    local function note(id, v, skip)
        local p = old and old[id]
        if not (p and p.view == v.view) then
            p = { id = id, name = v.name, view = v.view, tabPanel = tp, info = info, pn = pn, fails = 0,
                skip = skip ~= nil and skip(v) }
            p.dead = p.skip
        end
        of = of or {}
        of[id] = p
        return p
    end
    for _, v in ipairs(tp.viewList) do
        if type(v.view) == "table" and type(v.name) == "string" and not gamesOwn(info, v) then
            local id = TAB .. v.name
            local p = note(id, v, carried)
            if not p.skip and not MP.tabs[id] then
                local name = v.name
                MP.addTab(id, { label = function() return name end, icon = PLAIN_ICON, iconName = "craft-tab-white",
                    after = MP.last, group = 2 })
                MP.last = id
                print("[ZeD] Mod pages: " .. name .. " is a tab on the Character window")
            end
        end
    end
    for _, g in ipairs(GAME_PAGES) do
        if MP.drawers[g.key] then
            for _, v in ipairs(tp.viewList) do
                if v.view ~= nil and v.view == info[g.view] then
                    local id = TAB .. "game:" .. g.key
                    note(id, v)
                    if not MP.tabs[id] then
                        MP.addTab(id, { label = function() return getText(g.word) .. " (" .. tostring(MP.drawers and MP.drawers[g.key]) .. ")" end,
                            icon = g.key, iconName = g.iconName, after = g.key, group = g.group })
                        -- (the next mod's page goes after Skills' own second tab, not between the two)
                        if g.key == MP.last then MP.last = id end
                        print("[ZeD] Mod pages: the game's " .. g.key .. " page is a tab: drawn on by " .. MP.drawers[g.key])
                    end
                end
            end
        end
    end
    MP.pages[pn] = of
end

-- ---------------------------------------------------------------------------
-- the panel in the drawer, and handed back
-- ---------------------------------------------------------------------------
local function fail(p, what, err)
    p.fails = p.fails + 1
    if p.fails == 1 or p.fails == FAILS then
        -- (its own line, not ZeD.logOnce: that counts towards ZeD's safe mode, and this error is not ZeD's)
        print("[ZeD] Mod pages: " .. tostring(p.name) .. " " .. what .. ": " .. tostring(err)
            .. (p.fails >= FAILS and " (its tab is off until the next game)" or ""))
    end
    if p.fails >= FAILS then p.dead = true end
end

-- an instance function of the panel, put over its class's while it is hosted
local function over(p, key, fn)
    p.kept[key] = rawget(p.view, key) or false
    p.view[key] = fn
end

-- true when the pad is on the page's panel or something in it
local function padOn(p)
    if not getJoypadFocus then return false end
    local f, n = safe(getJoypadFocus, p.pn), 0
    while type(f) == "table" and n < 32 do
        if f == p.view then return true end
        f, n = f.parent, n + 1
    end
    return false
end
local function padBack(p, win)
    if padOn(p) then setJoypadFocus(p.pn, win) end
end

-- true when the panel scrolls itself (its own bar, or its own wheel): it is kept as tall as the drawer, not scrolled twice
local function scrollsItself(view)
    return view.vscroll ~= nil or (view.onMouseWheel ~= nil and view.onMouseWheel ~= ISUIElement.onMouseWheel)
end

local function takesPad(view)
    return (view.onJoypadDown ~= nil and view.onJoypadDown ~= ISUIElement.onJoypadDown)
        or (view.onJoypadDirDown ~= nil and view.onJoypadDirDown ~= ISUIElement.onJoypadDirDown)
end

local function wrap(p, st)
    local view, win = p.view, st.win
    p.kept = {}
    -- its drawing and its tick, under pcall
    for _, key in ipairs({ "prerender", "render", "update" }) do
        local fn = view[key]
        if type(fn) == "function" then
            over(p, key, function(v, ...)
                if p.dead then return end
                local ok, err = pcall(fn, v, ...)
                if not ok then fail(p, key, err) end
            end)
        end
    end
    -- its clips, counted: one left set would hide everything drawn after it (the host takes it off)
    st.clips = 0
    local setClip, clearClip = view.setStencilRect, view.clearStencilRect
    over(p, "setStencilRect", function(v, ...) st.clips = st.clips + 1; return setClip(v, ...) end)
    over(p, "clearStencilRect", function(v, ...) st.clips = math.max(0, st.clips - 1); return clearClip(v, ...) end)
    -- a panel that scrolls itself: no taller than the drawer shows
    if scrollsItself(view) then
        for _, key in ipairs({ "setHeight", "setHeightAndParentHeight" }) do
            local fn = view[key]
            over(p, key, function(v, h, ...) return fn(v, (st.vh and type(h) == "number") and math.min(h, st.vh) or h, ...) end)
        end
    end
    -- the pad on it: B, LB and RB go back to ZeD's window, the rest to the panel
    local down = view.onJoypadDown
    if type(down) == "function" then
        over(p, "onJoypadDown", function(v, button, jd)
            if button == Joypad.BButton then setJoypadFocus(p.pn, win); return end
            if button == Joypad.LBumper or button == Joypad.RBumper then
                setJoypadFocus(p.pn, win)
                local F = ZeD.Input and ZeD.Input.Focus
                if F and F.dispatchJoypadDown then F.dispatchJoypadDown(win, button, jd) end
                return
            end
            return down(v, button, jd)
        end)
    end
end

local function unwrap(p)
    for key, fn in pairs(p.kept or {}) do
        p.view[key] = fn or nil
    end
    p.kept = nil
end

--- The page in a window's drawer goes back to the game's tab panel.
function MP.release(st)
    local p = st and st.page
    if not p then return end
    st.page = nil
    if MP.held[p.pn] == st then MP.held[p.pn] = nil end
    local view, tp = p.view, p.tabPanel
    padBack(p, st.win)
    unwrap(p)
    pcall(function()
        st.host:setVisible(false)
        st.host:removeChild(view)
        view.parent = nil
        tp:addChild(view)
        view:setX(0)
        view:setY(tp.tabHeight or 0)
        if p.oldH and view:getHeight() ~= p.oldH then view:setHeight(p.oldH) end
        if p.anchorR then view:setAnchorRight(true) end
        if p.anchorB then view:setAnchorBottom(true) end
    end)
    pcall(view.setVisible, view, false)
end

local function buildHost(st)
    local host = ISPanel:new(0, 0, 10, 10)
    host:initialise()
    host:noBackground()
    host.prerender = function(s)
        s._clipped = st.clip
        if st.clip then s:setStencilRect(0, 0, s.width, s.height) end
    end
    host.render = function(s)
        local p = st.page
        while p and st.clips > 0 do
            st.clips = st.clips - 1
            ISUIElement.clearStencilRect(p.view)
        end
        st.clips = 0
        if s._clipped then s:clearStencilRect(); s._clipped = false end
    end
    host.onMouseWheel = function(_, del)
        MP.scroll(st, 0, del * ZeD.T.px(40))
        return true
    end
    host:setVisible(false)
    st.win._drawerPanel:addChild(host)
    st.host = host
end

local function hold(win, p)
    local st = win._modPage
    if not st then st = { win = win, clips = 0, off = 0, offX = 0 }; win._modPage = st end
    if st.page == p then return st end
    MP.release(st)
    MP.release(MP.held[p.pn])          -- (another window of this player's had one)
    if not st.host then buildHost(st) end
    local view, tp = p.view, p.tabPanel
    -- (the game's own "show this page" first: the mod's setVisible and onActivateView run as in the game's window)
    local ok, err = pcall(function() tp:activateView(p.name) end)
    if not ok then fail(p, "shown", err) end
    p.oldH = scrollsItself(view) and view:getHeight() or nil
    p.anchorR, p.anchorB = view.anchorRight == true, view.anchorBottom == true
    ok, err = pcall(function()
        if p.anchorR then view:setAnchorRight(false) end
        if p.anchorB then view:setAnchorBottom(false) end
        st.host:addChild(view)
        view.parent = tp               -- (the mod's and the game's side of it: see the header)
        view:setVisible(true)
    end)
    st.page, st.off, st.offX, st.sized = p, 0, 0, nil
    MP.held[p.pn] = st
    wrap(p, st)
    if not ok then fail(p, "moved in", err); p.dead = true end
    return st
end

--- Scroll the page in a window's drawer by dx, dy px; true when it moved.
function MP.scroll(st, dx, dy)
    local x = math.max(0, math.min(st.maxX or 0, st.offX + dx))
    local y = math.max(0, math.min(st.maxY or 0, st.off + dy))
    if x == st.offX and y == st.off then return false end
    st.offX, st.off = x, y
    return true
end

-- the bar along the foot of a page wider than the drawer (ZeD's scroll bar look)
local function bottomBar(panel, st, x, y, w, h)
    local T = ZeD.T
    local bc = T.borderS
    panel:drawRect(x, y, w, T.px(1), bc.a, bc.r, bc.g, bc.b)
    panel:drawRect(x, y + h - T.px(1), w, T.px(1), bc.a, bc.r, bc.g, bc.b)
    local tw = math.min(w, math.max(T.px(20), math.floor(w * w / (w + st.maxX))))
    local range = w - tw
    local tx = x + ((st.maxX > 0) and math.floor(range * st.offX / st.maxX) or 0)
    local mx, my = panel:getMouseX(), panel:getMouseY()
    local down = isMouseButtonDown(0)
    local inside = mx >= x and mx < x + w and my >= y and my < y + h and st.win:pointerOn()
    if not down then st.drag = nil
    elseif inside and not st.wasDown then
        if mx < tx or mx >= tx + tw then st.offX = math.max(0, math.min(st.maxX, math.floor((mx - x - tw / 2) / math.max(1, range) * st.maxX))) end
        st.drag = { mx = mx, off = st.offX }
    end
    st.wasDown = down
    if st.drag and range > 0 then
        st.offX = math.max(0, math.min(st.maxX, math.floor(st.drag.off + (mx - st.drag.mx) * st.maxX / range)))
    end
    ZeD.Atoms.drawScrollThumb(panel, tx, y, tw, h, st.drag and "dragging" or (inside and "hover") or "default")
end

local function focusedHere(win)
    local F = ZeD.Input and ZeD.Input.Focus
    local el = F and F.liveElement and F.liveElement(win)
    return el ~= nil and el.id == STOP
end

--- The tab: its heading, the game's window color behind the page (its words are drawn for it, on every theme), the
--- page itself placed and scrolled, and its bars.
function MP.render(panel, win, id, x, y, w, h)
    local T = ZeD.T
    local p = MP.page(pnOf(win), id)
    if not p then return end
    local headH = ZeD.Molecules.drawTabHeader(panel, x, y, w, ZeD.ModPages.labelOf(id), false, false, true)
    local st = hold(win, p)
    if p.dead then return end
    st.drawn = true
    local view, host = p.view, st.host
    y, h = y + headH, h - headH
    if panel._coverX then w = math.min(w, panel._coverX - x) end   -- (an item card over the tab's right part)
    local sb = T.sp.scrollbarW
    local pw, ph = view:getWidth(), view:getHeight()
    local vw, vh = w, h
    local bars = ph > vh
    if bars then vw = w - sb end
    local across = pw > vw
    if across then
        vh = h - sb
        if not bars and ph > vh then bars = true; vw = w - sb end
    end
    st.vh = vh
    st.maxX, st.maxY = math.max(0, pw - vw), math.max(0, ph - vh)
    -- (the pad inside the page: the control it is on stays in sight)
    if st.maxY > 0 and padOn(p) and view.getJoypadFocus then
        local c = safe(view.getJoypadFocus, view)
        if type(c) == "table" and c.getY and c.parent == view then
            local cy, ch = c:getY(), c:getHeight()
            if cy < st.off then st.off = cy elseif cy + ch > st.off + vh then st.off = cy + ch - vh end
        end
    end
    MP.scroll(st, 0, 0)
    -- behind it: the game's own window color
    local bg = p.info.backgroundColor or { r = 0, g = 0, b = 0, a = 0.9 }
    panel:drawRect(x, y, vw, vh, bg.a, bg.r, bg.g, bg.b)
    if bars then
        ZeD.Molecules.scrollBar(panel, win, "modpage", x + vw, y, sb, vh, st.off, vh + st.maxY,
            function(v) st.off = v end, { step = T.px(24) })
    end
    if across then bottomBar(panel, st, x, y + vh, vw, sb) end
    MP.scroll(st, 0, 0)
    -- the page (no clip where none is needed: the game's 3D figure does not draw inside one)
    local shown = math.max(0, math.min(vw, math.floor(panel:getWidth()) - x))
    host:setX(x); host:setY(y); host:setWidth(shown); host:setHeight(vh)
    st.clip = pw > shown or ph > vh
    if view:getX() ~= -st.offX then view:setX(-st.offX) end
    if view:getY() ~= -st.off then view:setY(-st.off) end
    -- (a page that takes its size from the game's tab panel fills the drawer)
    local key = vw .. "x" .. vh
    if st.sized ~= key then
        st.sized = key
        local tp = p.tabPanel
        pcall(function()
            tp:setWidth(vw); tp:setHeight(vh + (tp.tabHeight or 0))
            if scrollsItself(view) and view:getHeight() > vh then view:setHeight(vh) end
        end)
    end
    local on = shown > T.px(20)
    if host:isVisible() ~= on then host:setVisible(on) end
    -- the pad's stop
    st.stop = { x = x, y = y, w = vw, h = vh }
    if focusedHere(win) and ZeD.Focus and ZeD.Focus.mark then
        if ZeD.Focus.style() == "wash" then ZeD.Atoms.frame(panel, x, y, vw, vh, T.accentBright or T.accent, 1, T.line(2))
        else ZeD.Focus.mark(panel, x, y, vw, vh, { win = win, zone = "charTabContent", solid = true }) end
    end
end

--- A tab's name (its def's label).
function MP.labelOf(id)
    local def = ZeD_CharacterWindow._extTabs[id]
    return def and def.label() or ""
end

--- Every frame the drawer draws: the page goes back when its tab is not the one showing.
function MP.frame(win, id, drawerW)
    local st = win._modPage
    local p = st and st.page
    if not p or p.id ~= id then return end
    local showing = drawerW > 0 and win._drawerMode == "tab" and win._activeTab == id and st.drawn and MP.page(p.pn, id) == p
    st.drawn = false
    if not showing then MP.release(st) end
end

--- The window is closing (ZeD_CharacterWindow).
function MP.onClose(win)
    if win and win._modPage then MP.release(win._modPage) end
end

-- ---------------------------------------------------------------------------
-- the pad
-- ---------------------------------------------------------------------------
local function dpad(win, _, dir)
    local st = win._modPage
    if not (st and st.page) then return false end
    local step = ZeD.T.px(60)
    if dir == "up" then return MP.scroll(st, 0, -step) end
    if dir == "down" then return MP.scroll(st, 0, step) end
    if dir == "left" then return MP.scroll(st, -step, 0) end
    if dir == "right" then return MP.scroll(st, step, 0) end
    return false
end
local function press(win)
    local st = win._modPage
    local p = st and st.page
    if p and st.host:isVisible() then setJoypadFocus(p.pn, p.view) end
end

function MP.focusables(win)
    local st = win._modPage
    local p, r = st and st.page, st and st.stop
    if not (p and r) or win._activeTab ~= p.id then return {} end
    return { { x = r.x, y = r.y, w = r.w, h = r.h, id = STOP, onFocus = function() end, onDpadDir = dpad,
        onActivate = takesPad(p.view) and press or nil } }
end

function MP.scrollKey(win)
    local st = win._modPage
    local r = st and st.stop
    if not r then return nil end
    return st.page and (st.page.id .. ":" .. r.w .. ":" .. r.h) or "-"
end

-- ---------------------------------------------------------------------------
-- the look once a second
-- ---------------------------------------------------------------------------
function MP.check()
    if not getPlayerInfoPanel or ZeD.Safe.on("charinfo") then
        for pn = 0, 3 do MP.release(MP.held[pn]) end   -- (release empties its own place in MP.held)
        return
    end
    for pn = 0, 3 do
        if pn == 0 or safe(getSpecificPlayer, pn) then
            local ok, err = pcall(scan, pn)
            if not ok and not MP.said then MP.said = true; print("[ZeD] Mod pages: " .. tostring(err)) end
        end
        -- a window that went some other way than its close
        local st = MP.held[pn]
        if st and ZeD_CharacterWindow.getWindow(pn) ~= st.win then MP.release(st) end
    end
end

local n = 0
local function tick()
    n = n + 1
    if n < 60 then return end
    n = 0
    if getSpecificPlayer(0) then MP.check() end
end
if Events then
    if Events.OnGameStart then Events.OnGameStart.Add(function() MP.pages, MP.mods, MP.drawers, n = {}, nil, nil, 0 end) end
    if Events.OnTickEvenPaused then Events.OnTickEvenPaused.Add(tick) elseif Events.OnTick then Events.OnTick.Add(tick) end
end

return MP
