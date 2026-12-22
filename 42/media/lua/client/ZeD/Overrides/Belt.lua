-- ZeD-UI/42/media/lua/client/ZeD/Overrides/Belt.lua
-- ============================================================================
-- HANDS + HOTBAR (override, client): vanilla's hotbar and hand slots become
-- the belt (ZeD_Belt.lua).
--
-- * ISHotbar keeps running as the data model (slots, attachments, clothing
--   refresh, the number keys) but no longer draws: its render / prerender are
--   empty and it is parked off-screen, so it never catches a click either.
-- * Holding a hotbar key opens the slot's list (ZeD.Belt.slotMenu, a context
--   menu above the slot) instead of vanilla's radial; the release that ends
--   the hold does not then draw the item.
-- * D-pad Left (vanilla's weapon wheel) opens ZeD's Character wheel
--   (ZeD_DpadWheels.lua), whose Weapons slice covers the belt's weapons.
-- * The vanilla left-edge column loses its hand slots (the belt shows the
--   hands); in single player without -debug the column itself goes once only
--   ZeD's replaced parts are left on it, since its window buttons were already
--   hidden (Overrides/ScreenIcons.lua). A button another mod added to the
--   column keeps it up. The multiplayer buttons (safety, user, admin, war)
--   stay until a multiplayer pass; Debug stays under -debug.
-- * The Tutorial keeps vanilla's column whole: its first lesson blinks the
--   heart button.
-- * Safe mode (SafeMode.lua, the "belt" hook) hands all of it back: vanilla's
--   hotbar methods (kept in ZeD.Safe._originals.ISHotbar) and its place on the
--   screen, the hand slots and the column, vanilla's hold-a-key radial and
--   D-pad Left; the belt hides.
-- The hooks keep vanilla's functions once (ZeD.Safe._originals and the
-- _zedBelt flags), so a Lua reload never wraps the wrapper.
-- ============================================================================

require "ZeD/ZeD_Belt"
require "ZeD/SafeMode"

local B = ZeD.Belt

-- the hold-a-key list: opened for this press, so its release is not a tap
local heldOpen = {}

local origKeyPressed, origKeepPressed

local function holdKeepPressed(key)
    -- safe mode: vanilla's own hold (its radial)
    if ZeD.Safe.on("belt") then
        if origKeepPressed then return origKeepPressed(key) end
        return
    end
    local playerObj = getSpecificPlayer(0)
    local hb = getPlayerHotbar(0)
    if not hb or not playerObj or playerObj:isDead() then return end
    if UIManager.getSpeedControls() and UIManager.getSpeedControls():getCurrentGameSpeed() == 0 then return end
    if JoypadState.players[1] then return end
    if playerObj:isAttacking() then return end
    local queue = ISTimedActionQueue.queues[playerObj]
    if queue and #queue.queue > 0 then return end
    local i = hb:getSlotForKey(key)
    if i == -1 or not hb.availableSlot[i] then return end
    if heldOpen[key] then return end
    if not hb.keyPressedMS or getTimestampMs() - hb.keyPressedMS <= 500 then return end
    local x, y = B.boxScreen(i)
    if not x then x, y = getMouseX(), getMouseY() end
    heldOpen[key] = true
    B.slotMenu(0, i, x, y)
end

-- The Tutorial teaches the heart button in vanilla's left-edge column (and
-- blinks it), so there vanilla's column stays exactly as it is.
local function inTutorial()
    return tostring(getCore():getGameMode()) == "Tutorial"
end

-- The column's own children: the hands the belt shows, the window buttons
-- ZeD's tabs replace (Overrides/ScreenIcons.lua) and the hover pop-ups that
-- belong to them. Anything else on the column (a button another mod added,
-- vanilla's Debug button under forceEnable) is not ours to hide.
local COLUMN_OWN = { "mainHand", "offHand", "invBtn", "healthBtn", "craftingBtn", "buildBtn",
    "movableBtn", "searchBtn", "zoneBtn", "mapBtn", "movableTooltip", "movablePopup", "metaPopup", "mapPopup" }
-- on a server, the column's buttons ZeD's multiplayer surfaces replace (the
-- PvP marker, the Server and Admin tabs)
local MP_OWN = { "safetyBtn", "radialIcon", "clientBtn", "adminBtn" }
-- frames the column waits before deciding, so other mods' hooks have added theirs
local COLUMN_SETTLE = 30

-- The column's hover list (vanilla checkToolTip tests bounds, not visibility) files the hands first, as stand-in
-- rects (ISEquippedItem.lua createFakeObject: a plain table of x, y, w, h), not as the hand panels, and reads ids
-- 1 and 2 as the hands (the held item's box) and 3 and up as the buttons (their labels). A hand's entry keeps its
-- place with no area, as a new entry: the list kept for safe mode shares vanilla's entries.
local NO_AREA = {
    getX = function() return -1000000 end, getY = function() return -1000000 end,
    getWidth = function() return 0 end, getHeight = function() return 0 end,
}
local function handZone(panel, i, v)
    local o = v and v.object
    if i > 2 or o == nil then return false end
    if o == panel.mainHand or o == panel.offHand then return true end
    return type(o) == "table" and rawget(o, "javaObject") == nil and rawget(o, "w") ~= nil and rawget(o, "h") ~= nil
end

local function columnForeignVisible(panel)
    local own = {}
    for _, key in ipairs(COLUMN_OWN) do
        local v = panel[key]
        if v then own[v] = true end
    end
    if panel.children then
        for _, child in pairs(panel.children) do
            if not own[child] and child.getIsVisible and child:getIsVisible() then return true end
        end
    end
    return false
end

-- WHAT THE GAME DRAWS FROM THE COLUMN BESIDE ITS BUTTONS (QA's hunt c50-B2, Dec 22 2026): the first player's Place Item
-- cursor writes its keys ("Rotate", "Surface") through it, and the Display FPS key's figures are its text. A hidden
-- element draws nothing, so with the column put away a small element of ZeD's own, under the rest of the interface,
-- draws the two in the places the game gives them, while the column is away.
local words = nil
local function drawWords(self)
    local pd = getPlayerData and getPlayerData(0)
    local eq = pd and pd.equipped
    if not (eq and eq._zedColHidden) or eq:getIsVisible() then return end
    local cell = getCell()
    local cursor = cell and cell:getDrag(0)
    if cursor and cursor.isPlace3DCursor and cursor.drawPrompt then cursor:drawPrompt(0, self) end
    if ISFPS and ISFPS.start and ISEquippedItem.renderFPS then ISEquippedItem.renderFPS(self) end
    if ISEquippedItem.text then
        self:drawText(ISEquippedItem.text, eq:getX() + eq:getRight(), eq:getY(), 1, 1, 1, 1, UIFont.Medium)
    end
end
local function columnWords()
    if words then return end
    local el = ISUIElement:new(0, 0, 1, 1)
    el:initialise()
    el.render = drawWords
    el:addToUIManager()
    pcall(function() el.javaObject:setConsumeMouseEvents(false) end)   -- (it takes no press)
    pcall(function() el:backMost() end)
    words = el
end

-- Single player without -debug: the column goes once nothing but ZeD's
-- replaced parts are left on it. Anything else showing keeps it up.
local function columnPrerender(self)
    if self._zedColKeep then return end
    local frames = (self._zedColFrames or 0) + 1
    self._zedColFrames = frames
    if frames < COLUMN_SETTLE then return end
    if frames == COLUMN_SETTLE and columnForeignVisible(self) then
        self._zedColKeep = true
        print("[ZeD] Overrides/Belt: the left-edge column has buttons from elsewhere; leaving it up")
        return
    end
    if self:getIsVisible() then
        self:setVisible(false)
        self._zedColHidden = true
        if ISUIElement then columnWords() end
    end
end

local function keyReleased(key)
    if heldOpen[key] then heldOpen[key] = nil; return end
    if origKeyPressed then return origKeyPressed(key) end
end

local swapped = false
local function swapKeyHandlers()
    if swapped or not ISHotbar then return end
    swapped = true
    origKeyPressed = ISHotbar.onKeyPressed
    origKeepPressed = ISHotbar.onKeyKeepPressed
    Events.OnKeyPressed.Remove(ISHotbar.onKeyPressed)
    Events.OnKeyKeepPressed.Remove(ISHotbar.onKeyKeepPressed)
    Events.OnKeyPressed.Add(keyReleased)
    Events.OnKeyKeepPressed.Add(holdKeepPressed)
end

-- The bar's own methods as they were before the belt first parked it. A hotbar mod that wraps the belt's empty ones
-- afterward (Clean HotBar and Comfy Grid do, at the game's boot) becomes what safe mode gives back, and its wrapper
-- calls the belt's: those pass on to these while the belt is off, or its bar stayed blank and off screen (whole
-- collections, Dec 13 2026).
local HB_FIRST = nil
local function firstHotbar(k, self)
    local f = not ISHotbar._zedBelt and HB_FIRST and HB_FIRST[k]
    if f then f(self); return true end
    return false
end

-- the belt draws; vanilla's bar stays alive but out of sight and reach
local ZED_HOTBAR = {
    render = function(self) firstHotbar("render", self) end,
    prerender = function(self) firstHotbar("prerender", self) end,
    setSizeAndPosition = function(self)
        if firstHotbar("setSizeAndPosition", self) then return end
        -- top-level panels clamp onto the screen unless told not to
        -- (ISUIElement:setX), which would leave it at the top-left corner
        self.keepOnScreen = false
        self:setX(-10000)
        self:setY(-10000)
    end,
}

-- each local player's hotbar / left-edge column
local function eachHotbar(fn)
    local n = getNumActivePlayers and getNumActivePlayers() or 1
    for i = 0, math.max(n, 1) - 1 do
        local hb = getPlayerHotbar and getPlayerHotbar(i)
        if hb then pcall(fn, hb) end
    end
end
local function eachColumn(fn)
    local n = getNumActivePlayers and getNumActivePlayers() or 1
    for i = 0, math.max(n, 1) - 1 do
        local pd = getPlayerData and getPlayerData(i)
        if pd and pd.equipped then pcall(fn, pd.equipped) end
    end
end

-- vanilla's three methods are kept (ZeD.Safe._originals.ISHotbar) the first time
local function parkHotbar()
    if not ISHotbar then return end
    local O = ZeD.Safe._originals
    HB_FIRST = HB_FIRST or O.ISHotbarFirst
    if ISHotbar._zedBelt then
        -- another mod set its own hotbar drawing after ours (Reorder The Hotbar does, on OnLoad, on
        -- purpose; the hotbar stayed off screen, but its drawing ran): its methods
        -- become the ones safe mode gives back, and the belt parks the hotbar again
        local moved = false
        for _, k in ipairs({ "render", "prerender", "setSizeAndPosition" }) do
            if ISHotbar[k] ~= ZED_HOTBAR[k] then O.ISHotbar[k] = ISHotbar[k]; moved = true end
        end
        if not moved then return end
        print("[ZeD] Belt: another mod set the hotbar's drawing again; the belt parks it (safe mode gives that mod's back)")
    else
        O.ISHotbar = O.ISHotbar or { render = ISHotbar.render, prerender = ISHotbar.prerender, setSizeAndPosition = ISHotbar.setSizeAndPosition }
        if not HB_FIRST then
            HB_FIRST = { render = O.ISHotbar.render, prerender = O.ISHotbar.prerender, setSizeAndPosition = O.ISHotbar.setSizeAndPosition }
            O.ISHotbarFirst = HB_FIRST   -- (a Lua reload of this file keeps them)
        end
        ISHotbar._zedBelt = true
    end
    ISHotbar.render = ZED_HOTBAR.render
    ISHotbar.prerender = ZED_HOTBAR.prerender
    ISHotbar.setSizeAndPosition = ZED_HOTBAR.setSizeAndPosition
    eachHotbar(function(hb) hb:setSizeAndPosition() end)
end

local function unparkHotbar()
    local orig = ZeD.Safe._originals.ISHotbar
    if not (ISHotbar and ISHotbar._zedBelt and orig) then return end
    ISHotbar._zedBelt = nil
    ISHotbar.render = orig.render
    ISHotbar.prerender = orig.prerender
    ISHotbar.setSizeAndPosition = orig.setSizeAndPosition
    eachHotbar(function(hb) hb.keepOnScreen = nil; hb:setSizeAndPosition() end)
end

local function apply()
    if not ZeD.Safe.on("belt") then parkHotbar() end
    -- (D-pad Left once focused the belt; it opens the Character
    -- wheel now, ZeD_DpadWheels.lua, whose Weapons slice covers the belt's
    -- weapons. That file also keeps a stray Left with a window open in the window.)
    if ISEquippedItem and not ISEquippedItem._zedBelt then
        ISEquippedItem._zedBelt = true
        local origRender = ISEquippedItem.render
        -- vanilla's render without the hand items (the belt shows them): the
        -- heart's shake on damage, the debug text, the button tooltips, FPS
        function ISEquippedItem:render()
            if ZeD.Safe.on("belt") or inTutorial() then return origRender(self) end   -- safe mode and the Tutorial: vanilla's, hands and all
            if self.mainHand and self.mainHand:getIsVisible() then self.mainHand:setVisible(false) end
            if self.offHand and self.offHand:getIsVisible() then self.offHand:setVisible(false) end
            -- the hands' hover zones go too, each kept in its place with no area (handZone, NO_AREA);
            -- vanilla's whole list is kept for safe mode to put back
            if self.mouseOverList and not self._zedHandsOut then
                self._zedOverAll = self._zedOverAll or self.mouseOverList
                local keep = {}
                for i, v in ipairs(self.mouseOverList) do
                    keep[i] = handZone(self, i, v) and { object = NO_AREA, displayString = v.displayString } or v
                end
                self.mouseOverList = keep
                self._zedHandsOut = true
            end
            local bd = self.chr:getBodyDamage()
            if bd:getHealth() ~= self.previousHealth then
                if self.previousHealth > bd:getHealth() then self.healthIconOscillatorLevel = 1 end
                self.previousHealth = bd:getHealth()
            end
            if self.healthBtn and self.healthIconOscillatorLevel > 0.01 then
                local fpsFrac = (UIManager.getMillisSinceLastRender() / 33.3) * 0.5
                self.healthIconOscillatorLevel = self.healthIconOscillatorLevel * self.healthIconOscillatorDecelerator
                self.healthIconOscillatorLevel = self.healthIconOscillatorLevel - (self.healthIconOscillatorLevel * (1 - self.healthIconOscillatorDecelerator) * fpsFrac)
                self.healthIconOscillatorStep = self.healthIconOscillatorStep + self.healthIconOscillatorRate * fpsFrac
                self.healthIconOscillator = math.sin(self.healthIconOscillatorStep)
                self.healthBtn:setX(self.healthIconOscillator * self.healthIconOscillatorLevel * self.healthIconOscillatorScalar)
            elseif self.healthBtn and self.healthIconOscillatorLevel < 0.01 then
                self.healthIconOscillatorLevel = 0
                self.healthBtn:setX(self.healthIconOscillator * self.healthIconOscillatorLevel * self.healthIconOscillatorScalar)
            end
            if self.invBtn == nil then return end
            if ISEquippedItem.text then
                self:drawText(ISEquippedItem.text, self:getRight(), 0, 1, 1, 1, 1, UIFont.Medium)
            end
            self:checkToolTip()
            self:renderFPS()
        end
        local origPre = ISEquippedItem.prerender
        function ISEquippedItem:prerender()
            -- on a server the game's prerender paints its safety button's background and countdown on the column
            -- itself, so hiding the button leaves them: a blank white square at the left edge. Those
            -- two draws are skipped while ZeD's PvP marker holds the job; everything else passes through.
            if isClient() and not self._zedSafetyDraws then
                self._zedSafetyDraws = true
                self.drawTextureScaled = function(me, tex, ...)
                    if tex == me.safetyBackground and not ZeD.Safe.on("belt") then return end
                    return ISUIElement.drawTextureScaled(me, tex, ...)
                end
                self.drawText = function(me, str, x, y, ...)
                    local b = me.safetyBtn
                    if b and x == b:getX() + b:getWidth() and y == b:getY() and not ZeD.Safe.on("belt") then return end
                    return ISUIElement.drawText(me, str, x, y, ...)
                end
            end
            origPre(self)
            if ZeD.Safe.on("belt") or inTutorial() then return end
            -- on a server: the game's Safety (and its countdown), Client and Admin buttons hide, as ZeD's PvP
            -- marker, Server tab and Admin tab hold them (without this they stayed at the top left)
            if isClient() then
                for _, k in ipairs(MP_OWN) do
                    local b = self[k]
                    if b and b:getIsVisible() then b:setVisible(false) end
                end
            end
            -- single player without -debug: the column goes when nothing but
            -- ZeD's replaced parts is left on it
            if not isClient() and not getCore():getDebug() then columnPrerender(self) end
        end
        -- a button added to the column after it was put away brings it back
        local origAddChild = ISEquippedItem.addChild
        function ISEquippedItem:addChild(child)
            origAddChild(self, child)
            if self._zedColHidden and child and child.getIsVisible and child:getIsVisible() then
                self._zedColKeep = true
                self._zedColHidden = nil
                if not (ISUIHandler and ISUIHandler.allUIVisible == false) then self:setVisible(true) end
            end
        end
    end
    if getPlayerHotbar and getPlayerHotbar(0) then swapKeyHandlers() end
    print("[ZeD] Overrides/Belt: hotbar and hand slots routed to the belt")
end

-- Safe mode (SafeMode.lua): vanilla's bar back in its place, the hand slots
-- and the column showing again with vanilla's whole hover list, the belt hidden
-- (its wanted() says no while safe). Taking over again parks the bar; the hands,
-- the column and their hover list go again on their next frame.
ZeD.Safe.register("belt", {
    leave = function()
        unparkHotbar()
        eachColumn(function(eq)
            if eq._zedOverAll then eq.mouseOverList = eq._zedOverAll; eq._zedOverAll = nil end
            eq._zedHandsOut = nil
            eq._zedColFrames, eq._zedColKeep, eq._zedColHidden = nil, nil, nil
            if eq.mainHand then eq.mainHand:setVisible(true) end
            if eq.offHand then eq.offHand:setVisible(true) end
            -- (on a server the User Panel button was hidden every frame; vanilla's prerender never shows it again) (beast W37)
            if isClient() and eq.clientBtn then pcall(eq.clientBtn.setVisible, eq.clientBtn, true) end
            if not (ISUIHandler and ISUIHandler.allUIVisible == false) then eq:setVisible(true) end
        end)
        for _, hud in pairs(B._huds or {}) do
            hud:setVisible(false)
            hud._drawn = false
        end
    end,
    enter = function()
        parkHotbar()
    end,
})

if Events and Events.OnGameBoot then Events.OnGameBoot.Add(apply) end
-- vanilla registers the hotbar's key handlers in OnGameStart (earlier files
-- first), so the swap runs in ours
Events.OnGameStart.Add(function()
    apply(); swapKeyHandlers()
    -- once more a moment later: a mod may set the hotbar's drawing in its own OnLoad or
    -- OnGameStart, after ours (parkHotbar then parks it again)
    local n = 0
    local function again()
        n = n + 1
        if n < 60 then return end
        Events.OnTick.Remove(again)
        apply()
    end
    Events.OnTick.Add(again)
end)
apply()
