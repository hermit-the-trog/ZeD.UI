-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Tutorial.lua
-- ============================================================================
-- THE TOUR (beta 21, the director, Nov 18 2026: "Tutorial but it is an option up front to skip. Balloons guide
-- through each window."; the words approved Nov 19). Client.
--
-- Asked for on the first-launch setup (ZeD_MainMenuWelcome.lua: Tutorial, Show me around, which writes
-- Zomboid/Lua/ZeD_tutorial.txt "1", or "pad" when Playing with is Controller). The first game after that, a few
-- seconds after it is playable, a run of balloons (Balloon.lua, the one Balloon Help) points at one thing each: the
-- belt, the watch, the Character window, an item's card, the World window, a window's menu, the guide. Each step
-- opens what it shows. Under each balloon, Next and Stop tour (the controller: A and B). The last step's Next reads
-- Done. Stop or Done writes "0", so the tour never comes back by itself. A step whose thing is not on screen (no
-- watch worn, the belt off) is passed over.
--
-- The balloon draws on a click-through layer over the whole screen; the two keys are a small panel of their own
-- under it, the only part that takes the pointer (and, while the tour runs, the controller).
-- ============================================================================
require "ZeD/Tr"
require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Balloon"

ZeD = ZeD or {}
ZeD.Tutorial = ZeD.Tutorial or {}
local TU = ZeD.Tutorial
TU.FILE = "ZeD_tutorial.txt"
TU.WAIT_MS = 6000          -- after the game is playable
TU.WAIT_SHOW_MS = 2000     -- how long a step waits for what it opens to come up

local function tr(k, ...) return ZeD.tr(k, ...) end

local function readFirst()
    local ok, r = pcall(function() return ZeD.Compat.fileReader(TU.FILE) end)
    if not (ok and r) then return nil end
    local l = nil
    pcall(function() l = r:readLine() end)
    pcall(function() r:close() end)
    return l
end
local function writeWord(word)
    local ok, w = pcall(function() return ZeD.Compat.fileWriter(TU.FILE) end)
    if not (ok and w) then return end
    pcall(function() w:write(word) end)
    pcall(function() w:close() end)
end

--- "mouse", "pad" or nil (not asked for, or done)
function TU.wanted()
    local l = readFirst()
    if l == "1" then return "mouse" end
    if l == "pad" then return "pad" end
    return nil
end

-- a UI element's screen rect, or nil when it is not on screen
local function rectOf(el)
    if not el then return nil end
    local ok, vis = pcall(function() return el:isReallyVisible() end)
    if not (ok and vis) then return nil end
    -- (QA's bug hunt 3, Nov 20 2026: in Full with a watch worn, the watch's panel is tucked to 0 x 0 at the corner until
    -- it pops; a box with no size is nothing to point at, so the step is passed over)
    local w, h = el:getWidth(), el:getHeight()
    if not (w and h and w > 2 and h > 2) then return nil end
    return { x = el:getAbsoluteX(), y = el:getAbsoluteY(), w = w, h = h }
end
local function charWin(pn) return ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(pn) end
local function worldWin(pn) return ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(pn) end
-- (QA, Nov 19 2026: a window made earlier and since shut keeps its place in the window's table, hidden, so opening a tab
-- on it showed nothing and the tour passed the step over. A hidden window is closed for good first, toggle, and made
-- fresh, toggle again, as the player's own key does.)
local function ensureChar(pn)
    if not ZeD_CharacterWindow then return end
    local w = charWin(pn)
    if w and w:isReallyVisible() then return end
    if w and ZeD_CharacterWindow.toggle then pcall(ZeD_CharacterWindow.toggle, pn) end
    if ZeD_CharacterWindow.openTab then pcall(ZeD_CharacterWindow.openTab, pn, "loot") end
end
-- (the director, Nov 19 2026, from QA's report pictures: the card step described a card that was not on screen. It
-- opens one: the first thing the character carries and does not wear or hold, picked as a click picks it, so the
-- window's own drawer shows its card.)
-- (the director, Nov 19 2026: "Show me around should also go over the tabs quickly. The tabs are one item that changed
-- the way people are used to playing ... Those icons are no longer up in the top left corner of the screen." The tour
-- opens each tab it shows: Health, the ID card, Skills.)
local function ensureTab(pn, tabId)
    ensureChar(pn)
    if ZeD_CharacterWindow and ZeD_CharacterWindow.openTab then pcall(ZeD_CharacterWindow.openTab, pn, tabId) end
end
local function tabStrip(pn)
    local w = charWin(pn)
    return w and rectOf(w._tabStripPanel) or nil
end
local function ensureCard(pn)
    ensureChar(pn)
    -- (after the tabs: back to the inventory, so the card opens beside it)
    if ZeD_CharacterWindow and ZeD_CharacterWindow.openTab then pcall(ZeD_CharacterWindow.openTab, pn, "loot") end
    local w = charWin(pn)
    if not (w and w._contentPanel and w._updateDrawer) or w._drawerMode == "item" then return end
    local chr = getSpecificPlayer(pn)
    local inv = chr and chr:getInventory()
    if not inv then return end
    local pickIt = nil
    local ok = pcall(function()
        local items = inv:getItems()
        for i = 0, items:size() - 1 do
            local it = items:get(i)
            local worn = it and it:isEquipped()   -- (InventoryItem.isEquipped: worn, held or on the belt)
            if it and not worn then pickIt = it; break end
        end
    end)
    if not (ok and pickIt) then return end
    w._contentPanel._selectedItems = { [pickIt] = true }
    pcall(w._updateDrawer, w._contentPanel)
end
TU._ensureCard = ensureCard   -- (the test sim's way in)
local function ensureWorld(pn)
    if not ZeD_WorldWindow then return end
    local w = worldWin(pn)
    if w and w:isReallyVisible() then return end
    if w and ZeD_WorldWindow.toggle then pcall(ZeD_WorldWindow.toggle, pn) end
    if ZeD_WorldWindow.open then pcall(ZeD_WorldWindow.open, pn) end
end

-- The steps: the words' keys (UI_ZeD_Tut_<key>_Title, _Text, and _Pad for a controller's words), what to open, what
-- to point at, the side the balloon prefers.
TU.STEPS = {
    { key = "Belt", target = function(pn) return rectOf(ZeD.Belt and ZeD.Belt.getHUD and ZeD.Belt.getHUD(pn)) end, pref = "above" },
    { key = "Watch", target = function(pn) return rectOf(ZeD.Watch and ZeD.Watch._instance) end, pref = "below" },
    { key = "Char", prepare = ensureChar, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "Tabs", prepare = ensureChar, target = function(pn) return tabStrip(pn) or rectOf(charWin(pn)) end, pref = "right" },
    -- (the director, Nov 19 2026: "The tour also needs to show equipment tab. That's one thing that people are going to
    -- be like, hey, my inventory's empty. Where are all my clothing?")
    { key = "Equipment", prepare = function(pn) ensureTab(pn, "equip") end, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "Health", prepare = function(pn) ensureTab(pn, "health") end, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "Identity", prepare = function(pn) ensureTab(pn, "identity") end, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "Skills", prepare = function(pn) ensureTab(pn, "skills") end, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "Card", prepare = ensureCard, target = function(pn) return rectOf(charWin(pn)) end, pref = "right" },
    { key = "World", prepare = ensureWorld, target = function(pn) return rectOf(worldWin(pn)) end, pref = "left" },
    { key = "Menu", prepare = ensureWorld, target = function(pn)
        local w = worldWin(pn)
        if not (w and w:isReallyVisible() and w.windowBoxRect) then return nil end
        local ok, r = pcall(w.windowBoxRect, w)
        if not (ok and r and r.w) then return nil end
        return { x = w:getAbsoluteX() + r.x, y = w:getAbsoluteY() + r.y, w = r.w, h = r.h }
    end, pref = "below" },
    -- (the director, Nov 19 2026, on beta 21's report: the guide step pointed at the whole belt. It points at the belt's
    -- Messages note, where ZeD's guide bubble comes out on the first game with ZeD and where the guide's line stays;
    -- the whole belt only when the note is not drawn)
    -- (Error box, the director, Nov 22 2026: the note is the Messages notice in the screen's corner now; the step keeps
    -- it up while it points at it, ZeD.ErrorBox.showFor)
    { key = "Guide", target = function(pn)
        local E = ZeD.ErrorBox
        if E and E.rect and E.showFor and (pn or 0) == 0 then
            E.showFor(1000)
            local x, y, s = E.rect()
            return { x = x, y = y, w = s, h = s }
        end
        return rectOf(ZeD.Belt and ZeD.Belt.getHUD and ZeD.Belt.getHUD(pn))
    end, pref = "above" },
}

-- ---------------------------------------------------------------------------
-- THE KEYS UNDER THE BALLOON
-- ---------------------------------------------------------------------------
ZeD_TutorialKeys = ISPanel:derive("ZeD_TutorialKeys")

function ZeD_TutorialKeys:new()
    local o = ISPanel.new(self, 0, 0, 10, 10)
    o.background = false
    o._down = nil
    return o
end
function ZeD_TutorialKeys:keyRects()
    local T = ZeD.T
    local nextW = ZeD.Molecules.buttonW(self.nextWord or "")
    local stopW = ZeD.Molecules.buttonW(tr("UI_ZeD_Tut_Stop"))
    -- (QA's visual noise audit 13, Nov 20 2026: on the last step "Stop tour" sat beside "Done" and did the same
    -- thing; Done stands alone there. B still ends the tour on a controller.)
    if self.lastStep then
        return { x = 0, y = 0, w = nextW, h = T.buttonH, id = "next" }, { x = 0, y = 0, w = 0, h = T.buttonH, id = "stop" }
    end
    return { x = stopW + T.px(6), y = 0, w = nextW, h = T.buttonH, id = "next" }, { x = 0, y = 0, w = stopW, h = T.buttonH, id = "stop" }
end
-- (QA: the keys read as see-through over the game; each sits on the balloon's own light paper, solid)
function ZeD_TutorialKeys:prerender()
    local n, s = self:keyRects()
    -- (the balloon's light palette is ZeD.Balloon.LIGHT; PALETTE never existed, so the plates took the theme's dark
    -- surf2 in Dark: design system note, Nov 22 2026)
    local pal = ZeD.Balloon and ZeD.Balloon.LIGHT
    local c = (pal and pal.surf2) or ZeD.T.surf2
    for _, r in ipairs({ n, s }) do
        if r.w > 0 then ZeD.Atoms.fillRounded(self, r.x, r.y, r.w, r.h, c.r, c.g, c.b, 1) end
    end
end
local function drawTourKeys(self)
    local n, s = self:keyRects()
    local mx, my = self:getMouseX(), self:getMouseY()
    local function over(r) return mx >= r.x and mx < r.x + r.w and my >= r.y and my < r.y + r.h end
    if s.w > 0 then
        ZeD.Molecules.drawButton(self, s.x, s.y, s.w, s.h, tr("UI_ZeD_Tut_Stop"), "default", self._down == "stop", nil, { hover = over(s) })
    end
    ZeD.Molecules.drawButton(self, n.x, n.y, n.w, n.h, self.nextWord or "", "primary", self._down == "next", nil, { hover = over(n), default = true })
end
function ZeD_TutorialKeys:render()
    -- the keys' lines and words in the balloon's light palette too, so they match the paper they sit on in every theme
    local B = ZeD.Balloon
    if B and B.inLight then B.inLight(drawTourKeys, self) else drawTourKeys(self) end
end
function ZeD_TutorialKeys:onMouseDown(x, y)
    local n, s = self:keyRects()
    if x >= n.x and x < n.x + n.w then self._down = "next" elseif x < s.x + s.w then self._down = "stop" end
    return true
end
function ZeD_TutorialKeys:onMouseUp(x, y)
    local down = self._down
    self._down = nil
    local n, s = self:keyRects()
    if down == "next" and x >= n.x and x < n.x + n.w then TU.next()
    elseif down == "stop" and x >= s.x and x < s.x + s.w then TU.stop() end
    return true
end
function ZeD_TutorialKeys:onMouseUpOutside() self._down = nil end
function ZeD_TutorialKeys:onJoypadDown(button, jd)
    -- (QA's bug hunt 7, Nov 20 2026: Start did nothing while the tour held the controller; it pauses, as everywhere)
    -- (R, the tour's state, is declared further down: read it through TU._state, set by then)
    local st = TU._state
    if ZeD.padStart and ZeD.padStart(button, jd, st and st.pn or 0) then return end
    if button == Joypad.AButton then TU.next() elseif button == Joypad.BButton then TU.stop() end
end

-- ---------------------------------------------------------------------------
-- THE LAYER: the balloon, every frame, pointing at the step's thing
-- ---------------------------------------------------------------------------
local function newLayer()
    -- (1 x 1, as ZeD's other drawing layers: over the whole screen, a thing dragged in the tour found no window under the
    -- pointer and went to the floor. QA's click-2)
    local layer = ISPanel:new(0, 0, 1, 1)
    layer:initialise()
    layer:instantiate()
    layer.background = false
    layer.javaObject:setConsumeMouseEvents(false)
    layer.prerender = function() end
    layer.onMouseDown = function() return false end
    layer.onMouseUp = function() return false end
    layer.onMouseWheel = function() return false end
    layer.onRightMouseDown = function() return false end
    layer.onRightMouseUp = function() return false end
    layer.render = function(self) TU.draw(self) end
    return layer
end

local R = { on = false, i = 0, pn = 0, mode = "mouse", layer = nil, keys = nil, content = nil, anchor = {} }
TU._state = R   -- (the test sim's way in)

-- the player's own key for the game's Toggle Inventory, which opens both windows (read as the guide bubble reads its
-- key: the binding, else the default I) (QA K1-14)
local function invKeyName()
    local ok, code = pcall(function() return getCore():getKey("Toggle Inventory") end)
    if ok and code and code ~= 0 then
        local ok2, n = pcall(function() return getKeyName(code) end)
        if ok2 and n and n ~= "" then return tostring(n) end
    end
    return "I"
end

-- the player's own key for the survival guide (F1 unless rebound), as the guide bubble names it
local function guideKeyName()
    local G = ZeD.Guide
    -- the tour runs in one mode (R.mode): the pad's words (the Help wheel) only for a tour run with the pad, the
    -- player's key for a mouse tour even when a controller is joined (QA K1 review: K1-14)
    if R.mode == "pad" and G and G.bubbleKey then
        local ok, k = pcall(G.bubbleKey, R.pn)
        if ok and k then return tostring(k) end
    end
    local ok, code = pcall(function() return getCore():getKey(KeybindId.TOGGLE_SURVIVAL_GUIDE) end)
    if ok and code and code ~= 0 then
        local ok2, n = pcall(function() return getKeyName(code) end)
        if ok2 and n and n ~= "" then return tostring(n) end
    end
    return "F1"
end

local function stepWords(st)
    local base = "UI_ZeD_Tut_" .. st.key
    local text = tr(base .. "_Text", invKeyName(), guideKeyName())
    if R.mode == "pad" then
        local p = tr(base .. "_Pad")
        if p and p ~= "" and p ~= base .. "_Pad" then text = p end   -- (a step with no controller words keeps the mouse's)
    end
    return tr(base .. "_Title"), text
end

-- the next step with something on screen, from i (opening what it needs); nil past the last
local function findStep(i)
    while i <= #TU.STEPS do
        local st = TU.STEPS[i]
        if st.prepare then pcall(st.prepare, R.pn) end
        local ok, r = pcall(st.target, R.pn)
        -- (a step that opens what it shows waits for it: the window may come up a frame later; TU.draw passes the
        -- step over if it is still not there after WAIT_SHOW_MS)
        if (ok and r) or st.prepare then return i end
        i = i + 1
    end
    return nil
end

local function giveKeysThePad()
    local jd = JoypadState and JoypadState.players and JoypadState.players[R.pn + 1]
    if jd and R.keys then pcall(setJoypadFocus, R.pn, R.keys) end
    -- (KISS #51: the game is paused while a balloon is up, so the pad must still reach the keys)
    if jd then jd.activeWhilePaused = true end
end

local function show(i)
    local found = findStep(i)
    if not found then TU.finish(); return end
    R.i = found
    R.shownAt = getTimestampMs()
    local title, text = stepWords(TU.STEPS[found])
    R.content = { title = title, lines = { text, { text = tr("UI_ZeD_Tut_StepOf", found, #TU.STEPS), font = ZeD.T.fontF3 } } }
    R.keys.lastStep = (found == #TU.STEPS)
    R.keys.nextWord = (found == #TU.STEPS) and tr("UI_ZeD_Tut_Done") or tr("UI_ZeD_Tut_Next")
    giveKeysThePad()
end

local function holdOpen(w)
    if w and w.isReallyVisible and w:isReallyVisible() then w._outSince = getTimestampMs() + 500 end
end

function TU.draw(layer)
    if not R.on then return end
    local st = TU.STEPS[R.i]
    if not st then return end
    local ok, r = pcall(st.target, R.pn)
    if not (ok and r) then
        R.keys:setVisible(false)
        if R.shownAt and getTimestampMs() - R.shownAt > TU.WAIT_SHOW_MS then
            if R.i >= #TU.STEPS then TU.finish() else show(R.i + 1) end
        end
        return
    end
    -- (QA's bug hunt 2, Nov 20 2026: an unpinned window rolls up about 2 s after the pointer leaves it, mid-step. While a
    -- step shows a window, its roll-up waits, as openTab makes it wait: win._outSince.)
    -- (Dec 22 2026: one by one: with the Character window closed, a list of the two stopped at its place)
    holdOpen(charWin(R.pn))
    holdOpen(worldWin(R.pn))
    local a = R.anchor
    a.x, a.y, a.w, a.h, a.below, a.noFlip = r.x, r.y, r.w, r.h, nil, nil
    local x, y, w, h = ZeD.Balloon.draw(layer, R.content, a, st.pref, { key = "tutorial:" .. R.i, prio = 3, noClaim = true, owner = layer })
    if not x then R.keys:setVisible(false); return end
    -- the keys under the balloon's box (above it when the box is at the screen's foot)
    local T = ZeD.T
    local n, s = R.keys:keyRects()
    local kw = n.x + n.w
    local kx = x + w - kw
    -- (QA, Nov 19 2026: under the box, the keys lay over the belt the balloon points at. They go on the box's far
    -- side from the thing: above a box that sits above it, below a box that sits below or beside it.)
    local ax, ay = layer:getAbsoluteX(), layer:getAbsoluteY()
    local boxTop, boxBot = ay + y, ay + y + h
    local ky
    if boxBot <= r.y + T.px(2) then ky = y - T.buttonH - T.px(6)
    else ky = y + h + T.px(6) end
    if ay + ky + T.buttonH > getCore():getScreenHeight() then ky = y - T.buttonH - T.px(6) end
    if ay + ky < 0 then ky = y + h + T.px(6) end
    kx, ky = ax + kx, ay + ky
    R.keys:setX(kx); R.keys:setY(ky); R.keys:setWidth(kw); R.keys:setHeight(T.buttonH)
    if not R.keys:getIsVisible() then R.keys:setVisible(true) end
end

--- Start the tour for player pn (mode "mouse" or "pad").
function TU.start(pn, mode)
    if R.on then return end
    R.on, R.pn, R.mode = true, pn or 0, mode or "mouse"
    if not R.layer then R.layer = newLayer() end
    if not R.keys then
        R.keys = ZeD_TutorialKeys:new()
        R.keys:initialise()
        R.keys:instantiate()
    end
    R.layer:addToUIManager(); R.layer:setAlwaysOnTop(true)
    R.keys:addToUIManager(); R.keys:setAlwaysOnTop(true); R.keys:setVisible(false)
    -- (KISS #51: the game pauses while a tour balloon is up, as the guide pauses it; the speed it had comes back at
    -- the end, and the game's "Game Paused" box is hidden while the balloons show)
    local okSp, sp = pcall(getGameSpeed)
    R.prevSpeed = (okSp and type(sp) == "number" and sp > 0) and sp or 1
    pcall(setGameSpeed, 0)
    pcall(function() R.prevMsg = UIManager.isShowPausedMessage(); UIManager.setShowPausedMessage(false) end)
    show(1)
end

--- Start the tour again at any time (the "Show me around" row in a window's menu): the controller's words when a pad
--- drives the game, else the mouse's. Does nothing while the tour is already running. (KISS #51)
function TU.restart(pn)
    if R.on then return false end
    local G = ZeD.Guide
    local okPad, onPad = pcall(function() return G and G.onPad and G.onPad(pn or 0) end)
    TU.start(pn or 0, (okPad and onPad) and "pad" or "mouse")
    return true
end

function TU.next()
    if not R.on then return end
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    if R.i >= #TU.STEPS then TU.finish(); return end
    show(R.i + 1)
end

local function close()
    R.on = false
    if R.layer then R.layer:removeFromUIManager() end
    if R.keys then
        R.keys:setVisible(false)
        R.keys:removeFromUIManager()
        local jd = JoypadState and JoypadState.players and JoypadState.players[R.pn + 1]
        if jd and jd.focus == R.keys then pcall(setJoypadFocus, R.pn, nil) end
    end
    -- (KISS #51: the game runs again at the speed it had, its "Game Paused" box as it was)
    if R.prevSpeed then pcall(setGameSpeed, R.prevSpeed); R.prevSpeed = nil end
    if R.prevMsg ~= nil then pcall(function() UIManager.setShowPausedMessage(R.prevMsg) end); R.prevMsg = nil end
    writeWord("0")
end
function TU.stop() pcall(function() ZeD.uiSound("UIActivateButton") end); close() end
function TU.finish() close() end
function TU.running() return R.on end
function TU.step() return R.i end

-- (QA's bug hunt TU-1, Nov 20 2026: a death mid-tour left the keys holding the controller and Next opening windows on
-- a dead character. The tour stops for good, as Stop does.)
if Events and Events.OnPlayerDeath then
    Events.OnPlayerDeath.Add(function(p)
        if not R.on then return end
        local ok, n = pcall(function() return p:getPlayerNum() end)
        if not ok or n == R.pn then close() end
    end)
end

-- the first game after the setup asked for it: a few seconds after the game is playable, player one
local startAt = nil
local function tick()
    if not startAt then return end
    if getTimestampMs() < startAt then return end
    startAt = nil
    Events.OnTick.Remove(tick)
    local mode = TU.wanted()
    if not mode or (ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on()) then return end
    if not getSpecificPlayer(0) then return end
    -- (QA's bug hunt 4, Nov 20 2026: the game's own Tutorial teaches its own steps, as the guide's bubble knows; the tour
    -- waits for a real game and keeps its answer till then)
    local okm, gm = pcall(function() return tostring(getCore():getGameMode()) end)
    if okm and gm == "Tutorial" then return end
    TU.start(0, mode)
end
Events.OnGameStart.Add(function()
    if not TU.wanted() then return end
    startAt = getTimestampMs() + TU.WAIT_MS
    Events.OnTick.Remove(tick)
    Events.OnTick.Add(tick)
end)

return TU
