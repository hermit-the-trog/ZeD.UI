-- ZeD-UI/42/media/lua/client/ZeD/StationPopout.lua
-- ============================================================================
-- AN APPLIANCE IN ITS OWN WINDOW (client; organism — a ZeD_Window subclass)
--
-- The Craft tab's oven or microwave view (StationAppliance.render, without its
-- station select) in a ZeD window centred on the screen, at the largest whole zoom
-- that fits (never smaller than the tab's), so the knobs and keys are bigger. The
-- tab shows "In its own window" and Bring it back meanwhile. The window closes
-- with its close box, B or Escape, and by itself when the station is no longer
-- the one in use (walking away releases it, as in the tab).
-- Mouse: as in the tab (a knob's left half turns it down, the right half up;
-- the wheel turns it). Controller: the D-pad walks the controls, A presses a key,
-- B closes. A grabs a knob, then the D-pad turns it (Right / Up up, Left / Down
-- down, held: again and again); A or B lets go (punch list 228k on the stations).
-- The window keeps the pad meanwhile, so a held direction never walks the window
-- behind it (209).
-- With ZeD setup's Devices row on Simple the window holds the plain card
-- (StationAppliance.lua) at ZeD's own size; its controls are the face's, so
-- the mouse, the wheel and the controller work on it unchanged.
-- ============================================================================
require "ZeD/StationAppliance"
ZeD.StationPopout = ZeD.StationPopout or {}
local SP = ZeD.StationPopout
local SA = ZeD.StationAppliance
SP.windows = SP.windows or {}

local MAX_W_SHARE, MAX_H_SHARE = 0.45, 0.8  -- of the screen: the plate's zoom stops where it would pass these (a third or so of a 4K screen at 3x)

local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end

ZeD_StationPopout = ZeD_Window:derive("ZeD_StationPopout")

function ZeD_StationPopout:new(playerNum)
    local o = ZeD_Window.new(self, 0, 0, 100, 100, "")
    o.resizable = false
    o.pin = true
    o.anchorLeft, o.anchorRight, o.anchorTop, o.anchorBottom = true, false, true, false
    o.moveWithMouse = false
    o.playerNum = playerNum or 0
    o.state = { zones = {}, scroll = ZeD_ScrollbarState:new() }
    o.fi = 1             -- controller: the focused control, in reading order
    o._grab = false      -- the focused knob is grabbed (A): the D-pad turns it
    o._down = nil
    -- the focus mark: this window keeps its own focus (joypad focus on it), so the mark
    -- is told the element has it and the pad is in use (fid is only set with joypad focus)
    o._markOpts = { win = o, focused = true, pad = true }
    o:setWantKeyEvents(true)
    return o
end

function ZeD_StationPopout:createChildren()
    ZeD_Window.createChildren(self)
    self.minimumWidth, self.minimumHeight = 0, 0
end

function ZeD_StationPopout:close()
    SA.popped[self.playerNum] = nil
    self:setVisible(false)
    self:removeFromUIManager()
    if JoypadState.players[self.playerNum + 1] and JoypadState.players[self.playerNum + 1].focus == self then
        -- (the pad goes back to the window it came from, as the car radio's does; it was left on nothing. QA's F8, Dec 24 2026)
        if ZeD.Seats and ZeD.Seats.padBack then ZeD.Seats.padBack(self) else setJoypadFocus(self.playerNum, nil) end
    end
end

-- the largest whole zoom for this plate that fits the screen share, at least the screen's own
function ZeD_StationPopout:zoomFor(des)
    local Sc = ZeD.Scale
    local k0 = ZeD.Px.k((Sc and Sc.root and Sc.root()) or 1)
    if not des then return k0 end
    local sw, sh = getCore():getScreenWidth(), getCore():getScreenHeight()
    local k = k0
    -- (the plate gets 0.6 of the height share: the window's body also holds the lines under it)
    while des.w * (k + 1) <= sw * MAX_W_SHARE and des.h * (k + 1) <= sh * MAX_H_SHARE * 0.6 do k = k + 1 end
    return k
end

-- the controls the controller walks (the plate's, in drawing order = reading order)
function ZeD_StationPopout:controls()
    local out = {}
    for _, z in ipairs(self.state.zones or {}) do if z.type == "plate" then out[#out + 1] = z end end
    return out
end

function ZeD_StationPopout:focusId()
    if not self.joyfocus then return nil end
    local c = self:controls()
    local z = c[math.max(1, math.min(#c, self.fi))]
    return z and z.fid or nil
end

function ZeD_StationPopout:prerender()
    local T = ZeD.T
    if not T then return end
    local p = getSpecificPlayer(self.playerNum)
    local cur = p and ZeD.Stations and ZeD.Stations.current(p)
    if not (cur and self.st and cur.obj == self.st.obj and (cur.kind == "oven" or cur.kind == "micro")) then self:close(); return end
    self.st = cur
    self.title = cur.name or ""
    local des = SA.plateFor(cur)
    local k = self:zoomFor(des)
    local margin = T.px(16)
    local tbH = self:titleBarHeight()
    -- Simple (ZeD setup's Devices row): the plain card at ZeD's own size, the card's width (a switch applies at once)
    local simple = SA.simple and SA.simple() or false
    if simple ~= self._simple then self._simple, self._bodyH = simple, nil end
    local w, bodyH
    if simple then
        w = T.px(SA.PLAIN_POP_W) + T.sp.scrollbarW + 2 * margin
        bodyH = self._bodyH or T.px(420)
    else
        w = (des and des.w * k or T.px(400)) + 2 * margin
        bodyH = self._bodyH or (des and des.h * k + T.px(160)) or T.px(300)
    end
    -- (never past the screen: 15 things in an oven put the title bar above its top. What does not fit scrolls, by the
    -- bar, the wheel or the D-pad. QA's hunt c19-B3, Dec 22 2026)
    local most = getCore():getScreenHeight() - tbH - self:footerHeight() - T.px(16)
    local fits = bodyH <= most
    if not fits then bodyH = most end
    local sc = self.state.scroll
    if sc.dragging or sc.upPressed or sc.downPressed then
        if isMouseButtonDown(0) then sc:handleMouseMove(self:getMouseY() - sc.y) else sc:handleMouseUp() end
    end
    local h = tbH + bodyH + self:footerHeight()   -- the help line under the body
    if self.width ~= w or self.height ~= h then
        self:setWidth(w); self:setHeight(h)
        self:setX(math.floor((getCore():getScreenWidth() - w) / 2))
        self:setY(math.floor((getCore():getScreenHeight() - h) / 2))
    end
    -- ZeD_Window.prerender puts its own minimum size back every frame; this
    -- window sizes itself to the plate, so the minimums are zeroed either side
    self.minimumWidth, self.minimumHeight = 0, 0
    ZeD_Window.prerender(self)
    self.minimumWidth, self.minimumHeight = 0, 0
    -- a draw that fails logs once and closes the window, instead of failing every frame
    local ok, total = pcall(SA.render, self, { _playerObj = p }, margin, tbH, w - 2 * margin, bodyH, self.state, cur,
        { noHeader = true, k = k, fid = self:focusId(), markOpts = self._markOpts,
          grabId = self:knobGrabbed() and self:focusId() or nil, fits = fits })
    if not ok then ZeD.logOnce("station pop-out", total); self:close(); return end
    -- the view returns the height its content needs; the next frame sizes the window to it
    if total and total ~= self._bodyH then self._bodyH = total end
end

function ZeD_StationPopout:render() ZeD_Window.render(self) end

-- The help line's prompts while the controller is on this window (nil with the mouse:
-- the line then shows the help words). A grabs a knob (then D-pad Turn, A / B Let go); a key presses.
function ZeD_StationPopout:getFooterPrompts()
    if not self.joyfocus then return nil end
    if self:knobGrabbed() then return ZeD.Input.Focus.knobPrompts() end
    local c = self:controls()
    local z = c[math.max(1, math.min(#c, self.fi))]
    local out = {}
    if z and z.kind == "turn" then
        out[#out + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Prompt_KnobGrab") }
    elseif z then
        out[#out + 1] = { glyph = "A", label = ZeD.tr("UI_ZeD_Prompt_Press") }
    end
    out[#out + 1] = { glyph = "B", label = ZeD.tr("UI_ZeD_Close") }
    return out
end

-- (ZeD_Window's own update runs the close box and the window box; it calls ISPanel's)
function ZeD_StationPopout:update()
    ZeD_Window.update(self)
    if not self:getIsVisible() then return end
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    -- (SP.qaJoy: the controller look without a controller, for testing)
    self.joyfocus = (jd and jd.focus == self) and jd or (SP.qaJoy and self or nil)
end

-- ---------------------------------------------------------------------------
-- MOUSE
-- ---------------------------------------------------------------------------
function ZeD_StationPopout:hitAt(x, y)
    if not ZeD.Stations.inView(self.state, y) then return nil end
    for _, z in ipairs(self.state.zones or {}) do if z.type == "plate" and inRect(z, x, y) then return z end end
    return nil
end

function ZeD_StationPopout:onMouseDown(x, y)
    if not self:getIsVisible() then return true end
    local cb = self:closeRect()
    if cb and inRect(cb, x, y) then self._down = "close"; return true end
    local sy = self.state.scroll:hitY(x, y)
    if sy then self.state.scroll:handleMouseDown(sy); return true end
    local z = self:hitAt(x, y)
    if z then
        local p = getSpecificPlayer(self.playerNum)
        SA.act(p, self.st, z, (x < z.x + z.w / 2) and -1 or 1)
    end
    return true
end

-- (the close box itself closes the window in ZeD_Window.update, on the same release)
function ZeD_StationPopout:onMouseUp(x, y)
    local down = self._down
    self._down = nil
    if down == "close" then
        local cb = self:closeRect()
        if cb and inRect(cb, x, y) then pcall(function() ZeD.uiSound("UIActivateButton") end) end
    end
    return true
end
function ZeD_StationPopout:onMouseUpOutside(x, y) self._down = nil end

function ZeD_StationPopout:onMouseWheel(del)
    local z = self:hitAt(self:getMouseX(), self:getMouseY())
    if z and z.kind == "turn" then SA.act(getSpecificPlayer(self.playerNum), self.st, z, del > 0 and -1 or 1)
    elseif self.state.scroll.visible then self.state.scroll:handleMouseWheel(del) end
    return true
end

-- ---------------------------------------------------------------------------
-- KEYS AND CONTROLLER
-- ---------------------------------------------------------------------------
function ZeD_StationPopout:isKeyConsumed(key) return key == Keyboard.KEY_ESCAPE end
function ZeD_StationPopout:onKeyPress(key)
    if key == Keyboard.KEY_ESCAPE then self:close(); GameKeyboard.eatKeyPress(key) end
end

function ZeD_StationPopout:onGainJoypadFocus(joypadData) self.joyfocus = joypadData end
function ZeD_StationPopout:onLoseJoypadFocus(joypadData) self.joyfocus = nil end

function ZeD_StationPopout:move(d)
    local n = #self:controls()
    if n == 0 then return end
    -- (Up on the first control wraps to the last, as Down on the last wraps to the first: Kahlua's % keeps
    -- a negative dividend's sign, so the count goes in first)
    self.fi = ((math.max(1, math.min(n, self.fi)) - 1 + d + n) % n) + 1
    pcall(function() ZeD.uiSound("UISelectListItem") end)
end

-- (Nov 14 2026, punch list 209: the D-pad goes to the control that lies that way on the face, as everywhere else;
-- nothing that way, it stays put)
function ZeD_StationPopout:moveDir(dir)
    local c = self:controls()
    local N = ZeD.SpatialNav
    local from = c[math.max(1, math.min(#c, self.fi))]
    if from and not (N and from.x and from.w) then return self:move((dir == "up" or dir == "left") and -1 or 1) end
    local best, bt, bc = nil, nil, nil
    for i, z in ipairs(c) do
        if z ~= from and z.x and z.w then
            local t, cost = N.cost(from, z, dir)
            if t and (bt == nil or t < bt or (t == bt and cost < bc)) then best, bt, bc = i, t, cost end
        end
    end
    if best then self.fi = best; self._grab = false; pcall(function() ZeD.uiSound("UISelectListItem") end); return end
    -- (no control that way: the list of what is inside scrolls, or the pad could not see its end. c19-B3. An oven with
    -- no power has no control at all: pop-1, Dec 22 2026)
    local sc = self.state.scroll
    if sc.visible and (dir == "up" or dir == "down") then
        sc:setScrollPos(sc.scrollPos + (dir == "down" and 2 or -2) * sc:lineStep())
    end
end

-- the focused control (a zone), or nil
function ZeD_StationPopout:focusedZone()
    local c = self:controls()
    return c[math.max(1, math.min(#c, self.fi))]
end
--- The focused knob is grabbed (A): the D-pad turns it.
function ZeD_StationPopout:knobGrabbed()
    local z = self:focusedZone()
    return self._grab == true and z ~= nil and z.kind == "turn"
end

-- (Nov 14 2026, punch list 228k on the stations, the design lead's "Yes, all knobs": a grabbed knob turns, Right /
-- Up up and Left / Down down; anything else moves to the control that way (209). The window keeps the pad either way,
-- so a held direction never walks the window behind it.)
function ZeD_StationPopout:dirPad(dir, d)
    if self:knobGrabbed() then SA.act(getSpecificPlayer(self.playerNum), self.st, self:focusedZone(), d)
    else self:moveDir(dir) end
end

function ZeD_StationPopout:onJoypadDown(button, joypadData)
    if ZeD.padStart and ZeD.padStart(button, joypadData, self.playerNum) then return end   -- (Start pauses: punch list 263)
    local z = self:focusedZone()
    if button == Joypad.BButton then
        if self:knobGrabbed() then self._grab = false; pcall(function() ZeD.uiSound("UISelectListItem") end); return end
        self:close(); return
    end
    if button ~= Joypad.AButton then return end
    if z and z.kind == "turn" then
        self._grab = not self._grab
        pcall(function() ZeD.uiSound("UISelectListItem") end)
    elseif z then
        SA.act(getSpecificPlayer(self.playerNum), self.st, z, 1)
    end
end
function ZeD_StationPopout:onJoypadDirUp() self:dirPad("up", 1) end
function ZeD_StationPopout:onJoypadDirDown() self:dirPad("down", -1) end
function ZeD_StationPopout:onJoypadDirLeft() self:dirPad("left", -1) end
function ZeD_StationPopout:onJoypadDirRight() self:dirPad("right", 1) end

-- ---------------------------------------------------------------------------
-- ENTRY
-- ---------------------------------------------------------------------------
--- Pop the bound appliance out (StationAppliance's pop-out key). One window
--- per player, reused; the controller's focus moves onto it.
function SP.open(player, st)
    if not (player and st) then return nil end
    local pn = player:getPlayerNum()
    local win = SP.windows[pn]
    if not win then
        win = ZeD_StationPopout:new(pn)
        win:initialise()
        win:instantiate()
        SP.windows[pn] = win
    end
    win.st, win.fi, win._bodyH, win._grab = st, 1, nil, false
    win.state._followId = nil
    win.state.scroll:setScrollPos(0)
    SA.popped[pn] = st
    if not win:isReallyVisible() then
        win:setVisible(true)
        win:addToUIManager()
        win:setAlwaysOnTop(true)
    end
    local jd = JoypadState.players[pn + 1]
    if jd then jd.focus = win; updateJoypadFocus(jd) end
    return win
end

--- Bring it back (the tab's key): close the player's pop-out if it is on screen.
function SP.close(player)
    local pn = player and player:getPlayerNum() or 0
    local win = SP.windows[pn]
    if win and win:isReallyVisible() then win:close() else SA.popped[pn] = nil end
end

function SP.get(pn) return SP.windows[pn or 0] end

--- Escape from anywhere (the prompts' key hook asks): the pop-out on screen closes.
function SP.takeEscape()
    for _, win in pairs(SP.windows) do
        if win and win:isReallyVisible() then win:close(); return true end
    end
    return false
end
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
ZeD.EscapeTakers.stationPopout = SP.takeEscape

return SP
