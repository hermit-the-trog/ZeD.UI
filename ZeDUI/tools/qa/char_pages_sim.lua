-- ZeDUI/tools/qa/char_pages_sim.lua  (Dec 10 2026, 1.2): other mods' pages of the game's Character window as ZeD tabs,
-- with no game running. Runs the real ZeD_ModPages.lua against small stand-ins for the game's panels, ZeD's window and
-- a few mods' pages (made up here; no mod's code).
--   * none on: nothing is added, and the once-a-second look is all it does
--   * a page gets one tab under its own name, after Skills; the game's five pages, a tab ZeD already has and a
--     supported mod's page get none; a page taken away (or a new character without it) hides its tab
--   * shown: the game's tab panel is asked for the page, the panel moves into the drawer with its Lua parent still the
--     game's, placed under the heading, scrolled both ways, clipped only when larger, clear of an open card, sized
--   * given back: another tab, the drawer folded, the window closed or gone, safe mode; everything put over it undone
--   * errors: a page that keeps failing loses its tab, no error leaves the window, a clip left set comes off
--   * the pad: one stop; the D-pad scrolls then lets go; A in, B and the bumpers out; split screen's players apart
--   * the game's own pages: a mod's drawing function on a page's class or panel gives that page a tab under ZeD's own,
--     named for both; the rest (another function, an inherited one, a supported mod, one that only hides things) none
--   * the wiring: the icon alias, the two closes, plain ASCII
-- Run from the repo root:  lua51 ZeDUI/tools/qa/char_pages_sim.lua

local function slurp(p) local f = assert(io.open(p, "rb")); local s = f:read("*a"); f:close(); return (s:gsub("\r", "")) end
local L = "42/media/lua/client/ZeD/"

local pass, fail = 0, 0
local function ok(c, name) if c then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. name .. "\n") end end
local LOG = {}
print = function(s) LOG[#LOG + 1] = tostring(s) end

-- ---------------------------------------------------------------------------
-- THE GAME: elements with a Lua parent and a Java parent (jp), clips counted
-- ---------------------------------------------------------------------------
function require() end
function getText(k) return k end
function getTimestampMs() return 0 end
function isMouseButtonDown() return false end
Joypad = { AButton = "A", BButton = "B", LBumper = "LB", RBumper = "RB" }
local CLIPS = 0
ISUIElement = {}
ISUIElement.__index = ISUIElement
local IDS = 0
function ISUIElement:derive() local o = setmetatable({}, self); self.__index = self; return o end
function ISUIElement:new(x, y, w, h)
    IDS = IDS + 1
    self.__index = self
    return setmetatable({ x = x, y = y, width = w, height = h, vis = true, children = {}, ID = IDS,
        anchorRight = false, anchorBottom = false }, self)
end
function ISUIElement:initialise() end
function ISUIElement:addChild(c)
    if c.parent and c.parent ~= self then c.parent:removeChild(c) end
    self.children[c.ID] = c; c.parent = self; c.jp = self
end
function ISUIElement:removeChild(c) self.children[c.ID] = nil; if c.jp == self then c.jp = nil end end
for _, k in ipairs({ "X", "Y", "Width", "Height" }) do
    local f = k:lower()
    ISUIElement["get" .. k] = function(s) return s[f] end
    ISUIElement["set" .. k] = function(s, v) s[f] = v end
end
function ISUIElement:setHeightAndParentHeight(h) self:setHeight(h) end
function ISUIElement:setVisible(v) self.vis = v end
function ISUIElement:isVisible() return self.vis end
function ISUIElement:setAnchorRight(v) self.anchorRight = v end
function ISUIElement:setAnchorBottom(v) self.anchorBottom = v end
function ISUIElement:getMouseX() return 0 end
function ISUIElement:getMouseY() return 0 end
function ISUIElement:setStencilRect() CLIPS = CLIPS + 1 end
function ISUIElement:clearStencilRect() CLIPS = CLIPS - 1 end
function ISUIElement:onMouseWheel() return false end
function ISUIElement:onJoypadDown() end
function ISUIElement:onJoypadDirDown() end
function ISUIElement:prerender() end
function ISUIElement:render() end
function ISUIElement:update() end
local RECTS = {}
function ISUIElement:drawRect(x, y, w, h, a, r, g, b) RECTS[#RECTS + 1] = { x, y, w, h, a, r, g, b } end
ISPanel = ISUIElement:derive()
function ISPanel:new(x, y, w, h) return ISUIElement.new(self, x, y, w, h) end
function ISPanel:noBackground() end
ISPanelJoypad = ISPanel:derive()

-- Java draws a panel: prerender, its children, render
local function draw(el)
    if not el.vis then return end
    el:update(); el:prerender()
    for _, c in pairs(el.children) do draw(c) end
    el:render()
end

local function tabPanel()
    local tp = ISPanel:new(0, 24, 800, 600)
    tp.tabHeight, tp.viewList = 20, {}
    function tp:addView(name, view)
        self.viewList[#self.viewList + 1] = { name = name, view = view }
        view:setY(self.tabHeight); self:addChild(view); view:setVisible(false)
        self.activeView = self.activeView or self.viewList[1]
    end
    function tp:activateView(name)
        for _, v in ipairs(self.viewList) do
            if v.name == name then
                self.activeView.view:setVisible(false); v.view:setVisible(true); self.activeView = v
                if self.onActivateView then self.onActivateView(name) end
                return true
            end
        end
    end
    return tp
end
local INFO = {}
local function newInfo(pn)
    local info = ISPanel:new(0, 0, 400, 400)
    info.backgroundColor = { r = 0.1, g = 0.2, b = 0.3, a = 0.9 }
    info.panel = tabPanel()
    info:addChild(info.panel)
    local i = 0
    for _, f in ipairs({ "charScreen", "characterView", "healthView", "protectionView", "clothingView" }) do
        i = i + 1
        info[f] = ISPanel:new(0, 0, 400, 500)
        info.panel:addView(({ "IGUI_XP_Info", "IGUI_XP_Skills", "IGUI_XP_Health", "IGUI_XP_Protection", "IGUI_XP_ClothingIns" })[i], info[f])
    end
    INFO[pn] = info
    return info
end
local PLAYERS = { [0] = {} }
function getSpecificPlayer(pn) return PLAYERS[pn] end
function getPlayerInfoPanel(pn) return INFO[pn] end
local PAD = {}
function getJoypadFocus(pn) return PAD[pn] end
function setJoypadFocus(pn, w) PAD[pn] = w end
local function event() local e = { f = {} }; e.Add = function(f) e.f[#e.f + 1] = f end; return e end
Events = { OnGameStart = event(), OnTickEvenPaused = event() }
local function ticks(k) for _ = 1, k do for _, f in ipairs(Events.OnTickEvenPaused.f) do f() end end end

-- ---------------------------------------------------------------------------
-- ZeD
-- ---------------------------------------------------------------------------
local col = { r = 1, g = 1, b = 1, a = 1 }
local SAFE, BAR, MARK, DISPATCH, STYLE = false, nil, nil, nil, "hand"
ZeD = {
    T = { px = function(v) return v end, line = function(v) return v end, sp = { scrollbarW = 12 }, borderS = col, accent = col, stripH = 30 },
    Safe = { on = function(k) return k == "charinfo" and SAFE end },
    logOnce = function() error("logOnce counts towards safe mode") end,
    Molecules = {
        drawTabHeader = function(_, _, _, _, text) ZeD.headed = text; return 30 end,
        scrollBar = function(_, _, key, x, y, w, h, scroll, total, set) BAR = { x = x, y = y, h = h, scroll = scroll, total = total, set = set } end,
    },
    Atoms = { drawScrollThumb = function() ZeD.foot = true end, frame = function() ZeD.framed = true end },
    Focus = { style = function() return STYLE end, mark = function(_, x, y, w, h) MARK = { x, y, w, h } end },
    Input = { Focus = { liveElement = function(win) return win._el end, dispatchJoypadDown = function(w, b) DISPATCH = { w, b } end } },
    TabPx = { ICONS = {}, ALIAS = {} },
    StepAside = { SUPPORTED = { carried_mod = true }, reads = 0,
        mods = function() ZeD.StepAside.reads = ZeD.StepAside.reads + 1; return {} end,
        ownerOfFn = function(fn) return ZeD.StepAside.files[fn] end, files = {} },
}
local WINS, ORDER = {}, { "identity", "skills" }
ZeD_CharacterWindow = { _extTabs = { cooking = { id = "cooking", label = function() return "Cooking" end } },
    addTab = function(def)
        if ZeD_CharacterWindow._extTabs[def.id] then return end
        ZeD_CharacterWindow._extTabs[def.id] = def
        for i, id in ipairs(ORDER) do if id == def.after then table.insert(ORDER, i + 1, def.id); return end end
        ORDER[#ORDER + 1] = def.id
    end,
    getWindow = function(pn) return WINS[pn] end }
local function newWin(pn)
    local w = ISPanel:new(0, 0, 900, 700)
    w.playerNum, w._drawerMode, w._activeTab = pn, "tab", "loot"
    w.pointerOn = function() return true end
    w._drawerPanel = ISPanel:new(0, 0, 480, 600)
    w._drawerPanel.render = function(p)
        if w._cover then p._coverX = w._cover end
        local def = ZeD_CharacterWindow._extTabs[w._activeTab]
        if def and def.render and w._drawerMode == "tab" and def.visible(w) then
            local good, err = pcall(def.render, p, w, 0, 0, w.tw or 480, 600)
            if not good then ok(false, "the drawer's renderer threw: " .. tostring(err)) end
        end
        p._coverX = nil
    end
    -- (as the drawer does it: the renderer runs in prerender, before the children)
    w._drawerPanel.prerender, w._drawerPanel.render = w._drawerPanel.render, function() end
    WINS[pn] = w
    return w
end
local function frame(w)
    BAR, ZeD.foot, MARK, RECTS = nil, nil, nil, {}
    for _, e in pairs(ZeD_CharacterWindow._extTabs) do if e.onWindowFrame then e.onWindowFrame(w, w.dw or 480) end end
    if (w.dw or 480) > 0 then draw(w._drawerPanel) end   -- (folded, the drawer is hidden)
end

local MP = assert(loadfile(L .. "ZeD_ModPages.lua"))()

-- ---------------------------------------------------------------------------
-- 1. none on
-- ---------------------------------------------------------------------------
local info = newInfo(0)
local win = newWin(0)
for _, f in ipairs(Events.OnGameStart.f) do f() end
ticks(600)
frame(win)
ok(#ORDER == 2, "1: no page, no tab")
ok(ZeD.StepAside.reads <= 1, "1: the mods read once a game at most")
ok(win._modPage == nil and MP.pages[0] == nil, "1: nothing made")

-- ---------------------------------------------------------------------------
-- 2. found
-- ---------------------------------------------------------------------------
local page = ISPanelJoypad:new(0, 0, 400, 300)
function page:onJoypadDown(b) self.got = b end
function page:update() self.ticks = (self.ticks or 0) + 1 end
local tp = info.panel
tp:addView("Hygiene", page)
tp:addView("Cooking", ISPanel:new(0, 0, 10, 10))        -- ZeD has a tab of that name
local theirs = ISPanel:new(0, 0, 10, 10)
theirs.render = function() end
ZeD.StepAside.files[theirs.render] = { id = "carried_mod" }
tp:addView("Kills", theirs)                              -- a supported mod's
ticks(59); ok(#ORDER == 2, "2: not before a second")
ticks(1)
ok(#ORDER == 3 and ORDER[3] == "modpage:Hygiene", "2: one tab, after Skills")
local HY = "modpage:Hygiene"
local def = ZeD_CharacterWindow._extTabs[HY]
ok(def.label() == "Hygiene" and def.group == 2, "2: under the page's own name")
ok(ZeD.TabPx.ICONS[HY] and ZeD.TabPx.ALIAS[HY] == "craft", "2: with a plain icon")
ok(def.visible(win) == true, "2: it shows")
ok(MP.page(0, "modpage:Cooking") == nil and MP.page(0, "modpage:Kills") == nil, "2: the two already carried have none")
ok(page.jp == tp and not page.vis, "2: the page stays the game's until the tab opens")
ticks(60)
ok(#ORDER == 3 and ZeD.StepAside.reads == 1, "2: looked at again without doubling")

-- ---------------------------------------------------------------------------
-- 3. shown
-- ---------------------------------------------------------------------------
local asked
tp.onActivateView = function(name) asked = name end
win._activeTab = HY
frame(win)
local st = win._modPage
ok(asked == "Hygiene" and tp.activeView.view == page, "3: the game's tab panel was asked for it")
ok(page.jp == st.host and st.host.jp == win._drawerPanel, "3: the panel is in the drawer")
ok(page.parent == tp, "3: its Lua parent is still the game's")
ok(page.vis and st.host.vis and ZeD.headed == "Hygiene", "3: seen, under its name")
ok(st.host.y == 30 and st.host.width == 480 and st.host.height == 570, "3: below the heading, the drawer wide")
ok(page.width == 400 and page.height == 300 and page.x == 0 and page.y == 0, "3: at its own size")
ok(BAR == nil and not ZeD.foot and st.clip == false, "3: no bar and no clip when it fits")
local bgOk = false
for _, r in ipairs(RECTS) do if r[5] == 0.9 and r[6] == 0.1 and r[8] == 0.3 then bgOk = true end end
ok(bgOk, "3: the game's window color behind it")
ok(tp.width == 480 and tp.height == 590, "3: a page that asks its parent for a size gets the drawer's")
ok((page.ticks or 0) == 1, "3: its update runs")
frame(win)
ok(win._modPage.page ~= nil and CLIPS == 0, "3: it stays, clips even")

-- taller and wider
page.width, page.height = 900, 1400
frame(win)
ok(BAR ~= nil and BAR.x == 468 and BAR.h == 558 and BAR.total == 1400, "3: taller: ZeD's scroll bar")
ok(ZeD.foot == true, "3: wider: a bar along the foot")
ok(st.clip == true and CLIPS == 0, "3: clipped, and the clip taken off")
ok(MP.scroll(st, 0, 100) and MP.scroll(st, 50, 0), "3: it scrolls")
frame(win)
ok(page.y == -100 and page.x == -50, "3: the panel moves")
ok(st.host:onMouseWheel(1) == true and st.off == 140, "3: the wheel")
BAR.set(5000); frame(win)
ok(st.off == 1400 - 558, "3: never past its end")
win._cover = 260; frame(win); win._cover = nil
ok(st.host.width == 248, "3: clear of an open item card")
win.tw = 220; win._drawerPanel.width = 220; frame(win)
ok(st.host.width == 208 and BAR.x == 208, "3: a small screen's half drawer")
win._drawerPanel.width = 10; frame(win)
ok(st.host.vis == false, "3: hidden while the drawer slides in")
win.tw = nil; win._drawerPanel.width = 480; frame(win)
ok(st.host.vis == true, "3: and seen again")

-- ---------------------------------------------------------------------------
-- 4. the pad
-- ---------------------------------------------------------------------------
local stops = def.buildFocusables(win)
ok(#stops == 1 and stops[1].id == "modpage:view" and stops[1].onActivate ~= nil, "4: one stop, and A goes in")
st.off, st.offX = 0, 0
ok(stops[1].onDpadDir(win, stops[1], "up") == false, "4: Up at the top lets go")
ok(stops[1].onDpadDir(win, stops[1], "down") == true and st.off == 60, "4: Down scrolls")
for _ = 1, 40 do stops[1].onDpadDir(win, stops[1], "down") end
ok(stops[1].onDpadDir(win, stops[1], "down") == false, "4: Down at the end lets go")
ok(stops[1].onDpadDir(win, stops[1], "left") == false and stops[1].onDpadDir(win, stops[1], "right") == true, "4: Left and Right pan")
win._el = stops[1]; frame(win)
ok(MARK ~= nil and MARK[2] == 30, "4: the mark on it")
STYLE = "wash"; frame(win); ok(ZeD.framed == true and MARK == nil, "4: the wash look: an edge, not a wash over it")
STYLE = "hand"; win._el = nil
stops[1].onActivate(win)
ok(PAD[0] == page, "4: A hands the pad to the page")
page:onJoypadDown("A"); ok(page.got == "A", "4: which gets its buttons")
page:onJoypadDown("B"); ok(PAD[0] == win and page.got == "A", "4: B comes back")
PAD[0] = page; page:onJoypadDown("RB")
ok(PAD[0] == win and DISPATCH[1] == win and DISPATCH[2] == "RB", "4: a bumper comes back and steps")
local plain = ISPanel:new(0, 0, 50, 50)
local at = { page = { view = plain, id = HY }, stop = { x = 0, y = 0, w = 1, h = 1 } }
local keep = win._modPage
win._modPage = at; ok(def.buildFocusables(win)[1].onActivate == nil, "4: no A on a page with no pad of its own"); win._modPage = keep

-- ---------------------------------------------------------------------------
-- 5. given back
-- ---------------------------------------------------------------------------
local function back(name)
    ok(page.jp == tp and page.parent == tp and tp.children[page.ID] == page, name .. ": the game's again")
    ok(not page.vis and page.y == 20 and not st.host.vis, name .. ": in its place, hidden")
    ok(rawget(page, "prerender") == nil and rawget(page, "setStencilRect") == nil and page.kept == nil, name .. ": nothing left on it")
    ok(win._modPage.page == nil and MP.held[0] == nil, name .. ": let go")
end
PAD[0] = page
win._activeTab = "skills"; frame(win)
back("5: another tab")
ok(PAD[0] == win, "5: the pad with it")
ok(rawget(page, "onJoypadDown") ~= nil, "5: its own function put back")
page:onJoypadDown("B"); ok(page.got == "B", "5: and it is the mod's")
win._activeTab = HY; frame(win); ok(page.jp == st.host and st.off == 0, "5: and back in, from the top")
win.dw = 0; frame(win); frame(win); back("5: the drawer folded"); win.dw = nil
frame(win); win._drawerMode = "item"; frame(win); back("5: an item's own card"); win._drawerMode = "tab"
frame(win); MP.onClose(win); back("5: the window closed")
frame(win); WINS[0] = nil; ticks(60); back("5: the window gone"); WINS[0] = win
frame(win); SAFE = true; frame(win); ticks(60); back("5: safe mode"); ok(def.visible(win) == false, "5: safe mode hides the tab"); SAFE = false
ticks(60)
page.anchorRight = true; frame(win)
ok(page.anchorRight == false, "5: no stretching with the drawer"); MP.onClose(win); ok(page.anchorRight == true, "5: and its anchor back")
page.anchorRight = false
-- one that scrolls itself is no taller than the drawer
page.vscroll = {}; page.height = 1400; frame(win); frame(win)
ok(page.height == 558 and BAR == nil, "5: one with its own bar is kept to the drawer")
page:setHeight(2000); ok(page.height == 558, "5: and stays so"); page:setHeight(200); ok(page.height == 200, "5: smaller is its own")
MP.onClose(win); ok(page.height == 1400, "5: its height back"); page:setHeight(2000); ok(page.height == 2000, "5: free again")
page.vscroll = nil; page.width, page.height = 400, 300

-- ---------------------------------------------------------------------------
-- 6. errors
-- ---------------------------------------------------------------------------
local bad = ISPanel:new(0, 0, 100, 100)
function bad:render() self:setStencilRect(0, 0, 1, 1); error("their bug") end
tp:addView("Bad", bad); ticks(60)
local BAD = "modpage:Bad"
ok(ORDER[4] == BAD, "6: a second page after the first")
win._activeTab = BAD; CLIPS = 0; LOG = {}
frame(win)
ok(CLIPS == 0, "6: the clip it left set comes off")
ok(ZeD_CharacterWindow._extTabs[BAD].visible(win) == true, "6: one error is no reason to go")
for _ = 1, 8 do frame(win) end
ok(ZeD_CharacterWindow._extTabs[BAD].visible(win) == false, "6: one that keeps failing loses its tab")
ok(bad.jp == tp and CLIPS == 0, "6: and goes back")
ok(#LOG == 2, "6: two lines in the log, not one a frame")
ticks(120); ok(ZeD_CharacterWindow._extTabs[BAD].visible(win) == false, "6: for good")
ok(def.visible(win) == true, "6: the other page is untouched")
local broken = ISPanel:new(0, 0, 100, 100)
tp:addView("Broken", broken); ticks(60)
broken.getWidth = function() return 100 end
broken.setVisible = function(s, v) if v then error("no") end; s.vis = v end
win._activeTab = "modpage:Broken"
frame(win); frame(win)
ok(MP.page(0, "modpage:Broken") == nil and broken.jp == tp, "6: one that cannot be shown goes back at once")
win._activeTab = "loot"

-- ---------------------------------------------------------------------------
-- 7. a page taken away, a new character, the second player
-- ---------------------------------------------------------------------------
win._activeTab = HY; frame(win)
for i = #tp.viewList, 1, -1 do if tp.viewList[i].view == page then table.remove(tp.viewList, i) end end
ticks(60); frame(win); frame(win)
ok(def.visible(win) == false and win._modPage.page == nil, "7: a page taken away hides its tab")
INFO[0] = nil; ticks(60); ok(MP.pages[0] == nil, "7: no character, no pages")
for _, f in ipairs(Events.OnGameStart.f) do f() end
newInfo(0); local page0 = ISPanel:new(0, 0, 100, 100); INFO[0].panel:addView("Hygiene", page0)
PLAYERS[1] = {}; newInfo(1); local page1 = ISPanel:new(0, 0, 100, 100); INFO[1].panel:addView("Hygiene", page1)
local win1 = newWin(1)
ticks(60)
win._activeTab, win1._activeTab = HY, HY
frame(win); frame(win1)
ok(page0.jp == win._modPage.host and page1.jp == win1._modPage.host, "7: each player's own page in their own window")
MP.onClose(win1)
ok(page1.jp == INFO[1].panel and page0.jp == win._modPage.host, "7: one closed, the other stays")
ok(#ORDER == 5, "7: the same tab for both (Hygiene, Bad, Broken)")

-- ---------------------------------------------------------------------------
-- 8. the game's own pages (the second bridge)
-- ---------------------------------------------------------------------------
MP.onClose(win); MP.onClose(win1)
ISHealthPanel, ISCharacterScreen, ISCharacterProtection = ISPanelJoypad:derive(), ISPanelJoypad:derive(), ISPanelJoypad:derive()
ISClothingInsPanel, ISCharacterInfo, ISSkillProgressBar = ISPanelJoypad:derive(), ISPanelJoypad:derive(), ISPanel:derive()
local function by(id, name) local fn = function() end; ZeD.StepAside.files[fn] = { id = id, name = name }; return fn end
local function restart()
    WINS[1], PLAYERS[1], INFO[1] = nil, nil, nil
    for _, f in ipairs(Events.OnGameStart.f) do f() end
    newInfo(0); ticks(60)
end
local function gid(k) return "modpage:game:" .. k end
local before = #ORDER
ISPanelJoypad.prerender = by("base", "A mod of every panel")          -- (inherited: not the page's own)
ISHealthPanel.dropItemsOnBodyPart = by("band", "Bandages")            -- (not drawing)
ISCharacterScreen.loadTraits = by("words", "Trait words")
ISCharacterScreen.render = by("ImmersiveWeighing", "Hides the weight")
ISClothingInsPanel.render = by("carried_mod", "Supported")
ISSkillProgressBar.updateTooltip = by("tips", "Skill Tips")            -- (its lines are in ZeD's skill card: ZeD_SkillTipLines)
ISSkillProgressBar.render = by("EURY_DST", "Detailed Skill Tooltips")  -- (its drawing there is only the tooltip)
ISHealthBodyPartListBox = ISHealthBodyPartListBox or {}
ISHealthBodyPartListBox.doDrawItem = by("bones", "Bones")              -- (its lines are on ZeD's Health tab: ZeD_HealthPartLines)
restart()
ok(#ORDER == before and MP.pages[0] == nil, "8: none of these gives a tab")
ISHealthPanel.render = by("cure", "The Only Cure")
ISHealthPanel.createChildren = by("second", "Second")
ISHealthPanel.prerender = by("third", "Third")
ISSkillProgressBar.render = by("bars", "Skill Bars")
ok(#ORDER == before, "8: asked at the start of a game only")
restart()
local H = ZeD_CharacterWindow._extTabs[gid("health")]
ok(H ~= nil and ZeD_CharacterWindow._extTabs[gid("skills")] ~= nil and #ORDER == before + 2, "8: Health and Skills have one each")
ok(H.group == 1 and H.after == "health" and ZeD.TabPx.ALIAS[gid("health")] == "health" and H.iconName == "health-tab-white", "8: under ZeD's Health, with its icon")
local label = H.label()
ok(label:find("IGUI_XP_Health (", 1, true) == 1 and label:find(", ", 1, true) ~= nil and label ~= getText("IGUI_XP_Health"), "8: named for the page and two mods at most")
local _, commas = label:gsub(",", "")
ok(commas == 1, "8: two names, no more")
local ih
for i, id in ipairs(ORDER) do if id == "skills" then ih = i end end
ok(ORDER[ih + 1] == gid("skills"), "8: Skills' second tab right after Skills")
win._drawerMode = "tab"; win._activeTab = gid("health"); win.dw = nil
frame(win)
ok(INFO[0].healthView.jp == win._modPage.host and INFO[0].panel.activeView.view == INFO[0].healthView, "8: the game's own Health page in the drawer")
frame(win)
win._activeTab = gid("skills"); frame(win)
ok(INFO[0].healthView.jp == INFO[0].panel and INFO[0].characterView.jp == win._modPage.host, "8: one page for another")
MP.onClose(win)
ok(INFO[0].characterView.jp == INFO[0].panel, "8: and back")
INFO[0] = nil; ticks(60)
newInfo(0); rawset(INFO[0].protectionView, "render", by("armor", "On the panel")); for _, f in ipairs(Events.OnGameStart.f) do f() end; ticks(60)
ok(MP.page(0, gid("equip")) ~= nil, "8: a function put on the panel itself counts")
ISHealthPanel.render, ISHealthPanel.prerender, ISHealthPanel.createChildren = nil, nil, nil
restart()
ok(H.visible(win) == false, "8: a game without the mod: no tab")
ok(type(H.label()) == "string", "8: its label never fails")
ISSkillProgressBar.render = nil
ISSkillProgressBar.updateTooltip = by("TooltipLib", "TooltipLib")
restart()
ok(MP.page(0, gid("skills")) == nil, "8: the tooltip's words alone: no tab")

-- ---------------------------------------------------------------------------
-- 9. the wiring
-- ---------------------------------------------------------------------------
local src = slurp(L .. "ZeD_ModPages.lua")
ok(not src:find("[\128-\255]"), "9: ASCII")
ok(not src:find("%f[%w]next%("), "9: no next()")
local tabpx = slurp(L .. "ZeD_TabPx.lua")
ok(tabpx:find("id = TP.ALIAS[id] or id", 1, true) ~= nil, "9: the icon alias")
ok(tabpx:find("TP.ALIAS[id] or id", 1, true) > tabpx:find("function TP.drawIcon", 1, true), "9: read where the icon draws")
local cw = slurp(L .. "ZeD_CharacterWindow.lua")
local _, closes = cw:gsub("ZeD%.ModPages%.onClose", "")
ok(closes == 2, "9: both closes")
local sa = slurp(L .. "ZeD_StepAside.lua")
ok(sa:find("function SA.ownerOfFn", 1, true) ~= nil and sa:find("function SA.mods", 1, true) ~= nil, "9: the mods, from step aside")

io.write(string.format("char_pages_sim: %d checks, %d failed\n", pass + fail, fail))
os.exit(fail == 0 and 0 or 1)
