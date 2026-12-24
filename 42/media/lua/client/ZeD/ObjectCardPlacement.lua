-- ZeD-UI/42/media/lua/client/ZeD/ObjectCardPlacement.lua
-- ============================================================================
-- OBJECT CARD: 3D PLACEMENT (card definition, client)
-- Vanilla's "Extended 3D Placement" window (ISExtendedPlacementUI) becomes a
-- placement card in the World window's card drawer. Right-click an item lying
-- in the world that has a 3D model; vanilla walks next to it and the card
-- opens. Movement X / Y / Z (0..1 of the tile) and Rotation X / Y / Z
-- (0..360 degrees), each a slider with a readout and nudge buttons; Revert and
-- Done. Vanilla's world gizmo stays: the move arrows while you work in
-- Movement, the turn rings in Rotation, and dragging it updates the card.
-- Closes past vanilla's 3 tiles; closing saves the placement as vanilla does
-- (syncExtendedPlacement).
-- ============================================================================

require "ZeD/ObjectCards"

local OC = ZeD.ObjectCards
local UI = OC.ui
local DEG = string.char(176)

local MOVE_NUDGE, TURN_NUDGE = 0.01, 15
local MOVE_STEP, TURN_STEP = 0.05, 15   -- controller left / right on a slider

local function col(c) return c.r, c.g, c.b end
local AXIS_NAME = { x = "X", y = "Y", z = "Z" }   -- (the axes' letters)
local function round(v, dp) local m = 10 ^ (dp or 3) return math.floor(v * m + 0.5) / m end
-- a floored remainder: Kahlua's % keeps the dividend's sign (-10 % 360 is -10, not 350)
local function wrap360(a) return a - math.floor(a / 360) * 360 end

-- how far from the tile's corner a thing may be moved: 0 to 1, the tile. Decoholic (Workshop 3197857648) widens the
-- game's placement window the same on either side of 0, by its option; by 1 in multiplayer
local function moveLimits()
    local P = P4Decoholic
    if type(P) ~= "table" then return 0, 1 end
    local o = P.options and P.options.OffsetRange
    local r = not P.isMultiplay and o and tonumber(o.value) or 1
    return -r, r
end
local function moved(a) local lo, hi = moveLimits(); return math.max(lo, math.min(hi, a)) end

-- gameDist: the leash is the game's own, DistToProper from his square to the item's past 3 (ISExtendedPlacementUI)
-- (QA PL3, Nov 26 2026)
local def = { id = "place3d", leash = 3, gameDist = true }

function def.resolve(player, wi)
    if not (wi and instanceof(wi, "IsoWorldInventoryObject")) then return nil end
    local item = wi:getItem()
    local sq = wi:getSquare()
    if not (item and sq) then return nil end
    local t = { obj = wi, item = item, sq = sq, key = "p3:" .. tostring(item:getID()), group = "translate",
        pn = player:getPlayerNum() }
    t.orig = {
        mx = round(wi:getOffX()), my = round(wi:getOffY()), mz = round(wi:getOffZ()),
        rx = round(item:getWorldXRotation()), ry = round(item:getWorldYRotation()), rz = round(item:getWorldZRotation()),
    }
    -- the world gizmo calls back into this table when it is dragged (vanilla's names)
    t.gz = {
        onRotateGizmo = function(self, v)
            if not def.valid(t) then return end
            local function wrap(a) return a + (a < 0 and 360 or 0) end
            t.item:setWorldXRotation(wrap(v:x())); t.item:setWorldYRotation(wrap(v:y())); t.item:setWorldZRotation(wrap(v:z()))
            t.obj:setExtendedPlacement(true)
        end,
        onTranslateGizmo = function(self, v)
            if not def.valid(t) then return end
            t.obj:setOffX(moved(v:x() - t.obj:getX())); t.obj:setOffY(moved(v:y() - t.obj:getY())); t.obj:setOffZ(moved(v:z() - t.obj:getZ()))
            t.obj:setExtendedPlacement(true)
        end,
    }
    return t
end

function def.valid(t)
    return t.obj ~= nil and t.obj:getItem() ~= nil and t.obj:isExistInTheWorld()
end

-- the six values: getter, setter, range
local AXES = {
    move = {
        { id = "x", get = function(t) return t.obj:getOffX() end, set = function(t, v) t.obj:setOffX(v) end },
        { id = "y", get = function(t) return t.obj:getOffY() end, set = function(t, v) t.obj:setOffY(v) end },
        { id = "z", get = function(t) return t.obj:getOffZ() end, set = function(t, v) t.obj:setOffZ(v) end },
    },
    turn = {
        { id = "x", get = function(t) return t.item:getWorldXRotation() end, set = function(t, v) t.item:setWorldXRotation(v) end },
        { id = "y", get = function(t) return t.item:getWorldYRotation() end, set = function(t, v) t.item:setWorldYRotation(v) end },
        { id = "z", get = function(t) return t.item:getWorldZRotation() end, set = function(t, v) t.item:setWorldZRotation(v) end },
    },
}

local function setAxis(t, section, ax, v)
    if section == "move" then
        v = moved(v)
        t.group = "translate"
    else
        v = wrap360(v)   -- (0..360 as vanilla keeps it: "-15" from 5 is 350)
        t.group = "rotate"
    end
    ax.set(t, v)
    t.obj:setExtendedPlacement(true)
end

local function revert(t)
    local o = t.orig
    t.item:setWorldXRotation(o.rx); t.item:setWorldYRotation(o.ry); t.item:setWorldZRotation(o.rz)
    t.obj:setOffX(o.mx); t.obj:setOffY(o.my); t.obj:setOffZ(o.mz)
end

function def.refresh(t, player)
    t.d = { name = t.item:getDisplayName(), tex = t.item:getTex() }
    t.verbs = {
        { id = "done", label = getText("UI_mods_Done"), primary = true, help = ZeD.tr("UI_ZeD_Place_HelpDone"),
          run = function(p, tt, card) card:close() end },
        { id = "revert", label = getText("IGUI_ExtendedPlacement_Revert"), help = ZeD.tr("UI_ZeD_Place_HelpRevert"),
          run = function(p, tt) revert(tt) end },
    }
end

-- a controller lands on the first slider, ready to move
function def.openFocus(t) return "p3:move:x" end

function def.title(t) return t.d and t.d.name or ZeD.tr("UI_ZeD_Place_Item") end
function def.icon(t) return t.d and t.d.tex or nil end

-- the card leaves: save the placement and put the gizmo away (vanilla close())
function def.onClose(t)
    if t.obj and t.obj:getItem() then
        t.obj:getItem():setDoingExtendedPlacement(false)
        pcall(function() t.obj:syncExtendedPlacement() end)
    end
    pcall(function() Gizmos.getInstance():setGizmo(t.pn or 0, nil) end)
    -- (the card's own draw set its gizmos visible each frame; clearing the player's gizmo alone left the last one
    -- shown after the window's close box and U: QA PL1/OC2 second pass, Nov 26 2026)
    pcall(function()
        local G = Gizmos.getInstance()
        local r, m = G:getRotateGizmo(t.pn or 0), G:getTranslateGizmo(t.pn or 0)
        if r then r:setVisible(false) end
        if m then m:setVisible(false) end
    end)
end

-- the world gizmo, every frame the card shows
local function driveGizmo(t)
    local wi, item = t.obj, t.item
    item:setDoingExtendedPlacement(true)
    local G = Gizmos.getInstance()
    local gizmo = (t.group == "rotate") and G:getRotateGizmo(t.pn) or G:getTranslateGizmo(t.pn)
    gizmo:setWorldPosition(wi:getWorldPosX(), wi:getWorldPosY(), wi:getWorldPosZ())
    gizmo:setRotation(item:getWorldXRotation(), item:getWorldYRotation(), item:getWorldZRotation())
    gizmo:setVisible(true)
    gizmo:setTable(t.gz)
    G:setGizmo(t.pn, gizmo)
end

local function axisH() return ZeD.T.px(28) end   -- (one axis: no lines between the rows)

local function axisRow(card, x, y, w, t, section, ax)
    local T, tm = ZeD.T, ZeD.TM
    local A = ZeD.Atoms
    local h = axisH()
    local f1, f3 = T.fontF1, T.fontF3
    local ac = T.accent
    local isMove = section == "move"
    local v = ax.get(t)
    local lo, hi = moveLimits()
    local frac = isMove and (v - lo) / (hi - lo) or (wrap360(v) / 360)   -- (an angle saved below 0 still finds its place)
    card:drawText(AXIS_NAME[ax.id] or ax.id, x, y + math.floor((h - tm:getFontHeight(f1)) / 2), ac.r, ac.g, ac.b, 1, f1)
    -- nudges (right)
    local nud = isMove and MOVE_NUDGE or TURN_NUDGE
    local nl = isMove and "0.01" or "15"
    -- one button width for both groups, so the six sliders line up
    local bw = math.max(UI.buttonW("+" .. MOVE_NUDGE), UI.buttonW("-" .. MOVE_NUDGE))
    local bh = T.buttonH - T.px(4)
    local plusX = x + w - bw
    local minusX = plusX - T.px(3) - bw
    local by = y + math.floor((h - bh) / 2)
    local idm, idp = "p3:" .. section .. ":" .. ax.id .. ":-", "p3:" .. section .. ":" .. ax.id .. ":+"
    UI.button(card, minusX, by, "-" .. nl, { w = bw, h = bh, fid = idm, body = true, focus = card:focusOf(idm),
        help = ZeD.tr("UI_ZeD_Place_HelpNudgeDown", AXIS_NAME[ax.id] or ax.id),
        run = function() setAxis(t, section, ax, ax.get(t) - nud) end })
    UI.button(card, plusX, by, "+" .. nl, { w = bw, h = bh, fid = idp, body = true, focus = card:focusOf(idp),
        help = ZeD.tr("UI_ZeD_Place_HelpNudgeUp", AXIS_NAME[ax.id] or ax.id),
        run = function() setAxis(t, section, ax, ax.get(t) + nud) end })
    -- readout
    local val = isMove and string.format("%.2f", v) or (tostring(wrap360(math.floor(v + 0.5))) .. DEG)
    local vx = minusX - T.px(10)
    A.drawTextRight(card, val, vx, y + math.floor((h - tm:getFontHeight(f3)) / 2), f3, T.text)
    -- slider: the library's strip with a flat block on it; the controller's mark goes under the track
    local sx0 = x + T.px(26)
    local sw = vx - T.px(58) - sx0
    local trH = A.fillBarCompactH()
    local trY = y + math.floor((h - trH) / 2)
    local sid = "p3:" .. section .. ":" .. ax.id
    local fm = card:focusOf(sid)
    if fm then ZeD.Focus.mark(card, sx0 - T.px(6), y, sw + T.px(12), h, fm) end
    local f = math.max(0, math.min(1, frac))
    A.drawSmoothBar(card, sx0, trY, sw, f, false, ac, trH)   -- (a slider's track stays smooth)
    local bs = T.borderS
    for _, tf in ipairs({ 0.25, 0.5, 0.75 }) do
        card:drawRect(sx0 + math.floor(sw * tf), trY + trH + T.px(1), T.px(1), T.px(3), bs.a or 1, col(bs))
    end
    local thW, thH = T.px(12), T.px(18)
    local thX = sx0 + math.floor(sw * f) - math.floor(thW / 2)
    local thY = y + math.floor((h - thH) / 2)
    card:drawRect(thX, thY, thW, thH, T.surf3.a or 1, col(T.surf3))
    A.frame(card, thX, thY, thW, thH, T.borderS)
    card:zone({ fid = sid, x = sx0 - T.px(6), y = y, w = sw + T.px(12), h = h, body = true,
        help = ZeD.tr("UI_ZeD_Place_HelpSlider"),
        drag = function(c, mx, my)
            local fr = math.max(0, math.min(1, (mx - sx0) / math.max(1, sw)))
            -- (the right end is 359: 360 is 0, and the block jumped to the left end. QA's hunt c15-B4, Dec 22 2026)
            setAxis(t, section, ax, isMove and lo + fr * (hi - lo) or math.min(359, math.floor(fr * 360 + 0.5)))
        end,
        dpad = function(dir)
            local step = isMove and MOVE_STEP or TURN_STEP
            if dir == "left" then setAxis(t, section, ax, ax.get(t) - step)
            elseif dir == "right" then setAxis(t, section, ax, ax.get(t) + step)
            else return false end
            return true
        end })
    return h
end

function def.body(card, x, y, w, t, player)
    local T = ZeD.T
    if not def.valid(t) then return 0 end
    local y0 = y
    -- the gizmo follows the group you work in: the controller's focus, else the mouse
    -- (card._fid is set only while a controller drives the card)
    local fid = card._fid
    if fid and fid:sub(1, 8) == "p3:move:" then t.group = "translate"
    elseif fid and fid:sub(1, 8) == "p3:turn:" then t.group = "rotate" end
    local my = card:getMouseY()
    local mx = card:getMouseX()
    local inCard = mx >= 0 and mx < card:getWidth()
    local headGap = T.px(4)   -- (under a section's line, so the first row's - and + stand clear of it: punch 351)
    local sec = T.px(20) + headGap
    local rowH = axisH()
    local moveTop, moveBot = y, y + sec + rowH * 3
    local turnTop = moveBot + T.px(8)
    local turnBot = turnTop + sec + rowH * 3
    if not fid and inCard and not isMouseButtonDown(0) then
        if my >= moveTop and my < moveBot then t.group = "translate"
        elseif my >= turnTop and my < turnBot then t.group = "rotate" end
    end
    pcall(driveGizmo, t)

    y = y + UI.section(card, x, y, w, getText("IGUI_ExtendedPlacement_ModeMovement"), ZeD.tr("UI_ZeD_Place_WithinTile")) + headGap
    for _, ax in ipairs(AXES.move) do y = y + axisRow(card, x, y, w, t, "move", ax) end
    y = y + T.px(8)
    y = y + UI.section(card, x, y, w, getText("IGUI_ExtendedPlacement_ModeRotation"), ZeD.tr("UI_ZeD_Place_Degrees")) + headGap
    for _, ax in ipairs(AXES.turn) do y = y + axisRow(card, x, y, w, t, "turn", ax) end
    return y - y0
end

OC.register(def)
