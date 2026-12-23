-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TheShortcut.lua
-- ============================================================================
-- SUPPORT FOR THE SHORTCUT (mod id TheShortcut, Workshop 3470659758). Client.
--
-- The mod's bar of slots starts 100 pixels up from the bottom, in the middle:
-- behind ZeD's belt. It stands right above the belt instead, and above the
-- moodles when they are at the bottom. Once the player has dragged it, the mod
-- keeps that place and this leaves it alone. (Its buttons in the Craft tab's
-- header are ZeD_CraftExtras.lua's.)
--
-- A click on a recipe's or a building's slot opens ZeD's Craft or Build tab on
-- that recipe. (Dec 22 2026: the mod opens the game's window and then finds the
-- recipe in it; with ZeD's tab in its place there was nothing to look in, and a
-- tab already up closed.)
--
-- Its key does nothing while Options are up, ZeD's too, so picking a key for it
-- there does not switch the bar.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "TheShortcut"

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

-- The bar is made with the player, again by its key, its settings and after a death. put = { first = the mod's own
-- height for it, x, y = where ZeD put it }, nil once the player has dragged it.
local seen, put = nil, nil
local function near(a, b) return math.abs(a - b) <= 1 end

-- the mod's own first place for a bar of this size: in the middle, 100 pixels up
local function start(p)
    local c = getCore()
    return (c:getScreenWidth() - p:getWidth()) / 2, c:getScreenHeight() - p:getHeight() - 100
end

-- its height on the screen: above the belt, and above the moodles when they stand at the bottom (every row of them)
local function wanted(hud, h)
    local gap = ZeD.T.px(12)
    local y = hud:getY() - gap - h
    local M = ZeD.Moodles
    if M and M.place and M.place() == "bottom" then
        local r = M.rect and M.rect(0)
        local rows = r and r.place == "bottom" and r.rows or 1
        y = y - rows * (M.size() + 10) + 10 - gap   -- (10: the game's gap between moodles)
    end
    return y
end

local function place()
    local p = Shortcut and Shortcut.panel
    if not p then return end
    if ZeD.Safe and ZeD.Safe.on("belt") then return end
    -- the belt's height is known once it has drawn
    local hud = ZeD.Belt and ZeD.Belt.getHUD and ZeD.Belt.getHUD(0)
    if not (hud and hud._drawn and hud:getIsVisible()) then return end
    local x, y, h = p:getX(), p:getY(), p:getHeight()
    if p ~= seen then
        seen, put = p, nil
        -- the mod's own first place, or the one above the belt that the mod saved from ZeD (1.2.4 let it): for the bar as
        -- it is, or as the mod first makes it (312 x 80), whose place it kept when its settings made it bigger
        local mid, first = start(p)
        local belt = hud:getY() - ZeD.T.px(12)
        if near(x, (getCore():getScreenWidth() - 312) / 2) and near(y, belt - 80) then
            p:setX(mid); p:setY(first)
            x, y = p:getX(), p:getY()
        end
        if not (near(x, mid) and (near(y, first) or near(y, belt - h))) then return end
        put = { first = first, x = x, y = y }
    end
    if not put or p.moving then return end
    if not (near(x, put.x) and near(y, put.y)) then put = nil; return end   -- (dragged: it is the player's place now)
    -- (Dec 23 2026: looked at while it is up: the moodles can be moved to the bottom in play, and a second row of them
    -- can come. QA's rest-1)
    local to = math.max(0, math.floor(math.min(put.first, wanted(hud, h))))   -- (0: the game puts no panel higher)
    if to == y then return end
    p:setY(to)
    put.y = to
    if p.controlWidget and p.controlWidget.updatePosition then p.controlWidget:updatePosition() end
end
Events.OnTick.Add(function()
    local ok, e = pcall(place)
    if not ok then seen, put = Shortcut and Shortcut.panel, nil; print("[ZeD] The Shortcut: its bar stays where the mod puts it: " .. tostring(e)) end
end)

-- (at the start of the game: the mod's files may come after ZeD's)
local function hook()
    -- The mod keeps the bar's place at every change of its settings and at a death. A place ZeD gave it is not kept: the
    -- mod makes the bar where it starts and it goes above the belt from there, on any screen and at any size.
    if type(Shortcut) == "table" and type(Shortcut.setPanelPosition) == "function" and not Shortcut._zedPlace then
        local keep = Shortcut.setPanelPosition
        Shortcut._zedPlace = true
        Shortcut.setPanelPosition = function(x, y)
            local p = Shortcut.panel
            if p and type(x) == "number" and type(y) == "number" then
                local px, py
                if p ~= seen then px, py = start(p)   -- (not looked at yet: paused, or in a driver's seat)
                elseif put then px, py = put.x, put.y end
                if px and near(x, px) and near(y, py) then return keep(nil, nil) end
            end
            return keep(x, y)
        end
    end
    local N = TS_MenuNavigation
    if type(N) == "table" and type(N.open) == "function" and not N._zedOpen then
        N._zedOpen = N.open
        function N.open(player, target, kind)
            if not (player and target) or ZeD.Safe.on() then return N._zedOpen(player, target, kind) end
            -- (Neat Crafting's own window is the one in play: the mod's own way finds the row in it. QA's glue-3)
            local neat = ISEntityUI._NC_new_OpenHandcraftWindow
            if kind == "craft" and neat and ISEntityUI.OpenHandcraftWindow == neat then return N._zedOpen(player, target, kind) end
            local go = kind == "craft" and ISEntityUI.OpenHandcraftWindow or ISEntityUI.OpenBuildWindow
            go(player, nil, nil, nil, target)
            return true
        end
    end
    local ok, B = pcall(require, "TheShortcut/Shortcut_KeyBinding")
    if ok and type(B) == "table" and type(B.optionsVisible) == "function" and not B._zedOptions then
        B._zedOptions = B.optionsVisible
        function B.optionsVisible()
            local MM = ZeD.MainMenu
            local w = MM and (MM.pauseOpts or (MM.root and MM.root.optsWin))
            return (w ~= nil and w:isReallyVisible()) or B._zedOptions()
        end
    end
end
Events.OnGameStart.Add(hook)

print("[ZeD] ModSupport: The Shortcut (its bar starts above the belt, its slots open ZeD's tabs)")
