-- ZeDUI/tools/qa/fx_shortcut.lua  (Dec 23 2026, QA; tag fx_shortcut): rest-1. The Shortcut's bar (mod TheShortcut, Workshop 3470659758; 1.2
-- only) stands above the belt, and above the moodles when they are at the bottom:
--   made new; the moodles moved to the bottom and back in play; two rows of them; the mod's own settings changed; the place 1.2.4 let the
--   mod save from ZeD; and a bar the player has dragged stays where he put it, whatever comes after.
-- zedqa_prelude.lua and rt_kit.lua first; start it with -ModFolders fx_shortcut_mods.txt. Picture: zqa_fx_shortcut.png.
if not RT then error("fx_shortcut: rt_kit.lua first") end
local Q = RT.make("fx_shortcut")
Q.maxMs = 120000
local M, O = ZeD.Moodles, ZeD.Settings.moodlePlaceOption
local S = { ok = true }
local function step(n, fn) Q.step(n, function() if S.ok then fn() end end) end
local function bar() return Shortcut and Shortcut.panel end
local function belt() return ZeD.Belt.getHUD(0):getY() end
local function low() return bar():getY() + bar():getHeight() end
local function row() local r = M.rect(0); return r and r.place == "bottom" and r.y or nil end
local function words() return "the bar " .. bar():getX() .. ", " .. bar():getY() .. " to " .. low() .. ", the moodles from " .. tostring(row()) .. ", the belt from " .. belt() end
local function above() return low() <= (row() or belt()) end
local function make() Shortcut.closePanel(); Shortcut.createPanel() end

Q.step(1, function()
    S.place = O:getValue()
    S.ok = Q.check(Shortcut ~= nil and TS_MenuNavigation ~= nil and M.rect ~= nil, "set-up: the mod is on") == true and Shortcut ~= nil
    if not S.ok then return end
    S.x, S.y = Shortcut.getPanelPosition()
    S.rows, S.cols, S.shown = Shortcut.getRowCount(), Shortcut.getColumnCount(), Shortcut.isPanelVisible()
    S.rect = M.rect
    O:setValue(1)
    Shortcut.setPanelPosition(nil, nil)
    make()
end)
step(40, function()
    S.first, S.high = bar():getY(), bar():getHeight()
    Q.check(above(), "rest-1 a new bar stands above the belt", words())
    O:setValue(3)
end)
step(60, function()
    Q.check(above() and bar():getY() < S.first, "rest-1 the moodles moved to the bottom in play: the bar goes above them", words())
    M.rect = function(pn) local r = S.rect(pn); if r and r.place == "bottom" then r.rows = 2 end; return r end
    S.one = bar():getY()
end)
step(30, function()
    Q.check(bar():getY() == S.one - M.size() - 10, "rest-1 a second row of moodles: the bar goes up by that row", words() .. ", with one row " .. S.one)
    M.rect = S.rect
end)
step(30, function()
    Q.check(bar():getY() == S.one, "rest-1 the second row gone: the bar is back", words())
    getCore():TakeFullScreenshot("zqa_fx_shortcut.png")
end)
step(60, function() Shortcut.setRowCount(S.rows + 1); Shortcut.refreshPanel() end)
step(40, function()
    Q.check(above() and Shortcut.getPanelPosition() == nil, "rest-1 a row of slots more in the mod's settings: the bar stands above the moodles, and no place is saved", words() .. ", saved " .. tostring(Shortcut.getPanelPosition()))
    Shortcut.setRowCount(S.rows)
    Shortcut.refreshPanel()
end)
-- 1.2.4: right above the belt, saved by the mod at a change of its settings or a death
step(40, function()
    local p = bar()
    S.old = belt() - ZeD.T.px(12) - p:getHeight()
    local x = p:getX()
    Shortcut.closePanel()
    Shortcut.setPanelPosition(x, S.old)
    S.kept = select(2, Shortcut.getPanelPosition())
    Shortcut.createPanel()
end)
step(40, function()
    Q.check(S.kept == S.old and above(), "rest-1 the place 1.2.4 let the mod save: the bar stands above the moodles", words() .. ", saved " .. tostring(S.kept))
end)
-- the same place, kept when the mod's settings had made the bar bigger than it first is
step(1, function()
    Shortcut.closePanel()
    Shortcut.setRowCount(3)
    Shortcut.setPanelPosition((getCore():getScreenWidth() - 312) / 2, belt() - ZeD.T.px(12) - 80)
    S.kept = select(2, Shortcut.getPanelPosition())
    Shortcut.createPanel()
end)
step(40, function()
    local p = bar()
    Q.check(S.kept ~= nil and p:getHeight() > 80 and above() and math.abs(p:getX() - (getCore():getScreenWidth() - p:getWidth()) / 2) <= 1,
        "punch 345 the place 1.2.4 let the mod save, with a bigger bar: in the middle, above the moodles", words() .. ", saved " .. tostring(S.kept))
end)
-- two of its settings changed while the game is paused
step(1, function() ZEDQA_SPEED(0) end)
step(20, function() Shortcut.setRowCount(2); Shortcut.refreshPanel() end)
step(20, function() Shortcut.setColumnCount(S.cols + 3); Shortcut.refreshPanel() end)
step(20, function() S.paused = getGameSpeed() == 0; ZEDQA_SPEED(1) end)
step(60, function()
    local p = bar()
    Q.check(S.paused and above() and math.abs(p:getX() - (getCore():getScreenWidth() - p:getWidth()) / 2) <= 1 and Shortcut.getPanelPosition() == nil,
        "punch 345 two of the mod's settings changed while paused: the bar is above the moodles and in the middle, no place is saved", words() .. ", saved " .. tostring(Shortcut.getPanelPosition()))
end)
-- taller than the screen
step(1, function() Shortcut.setRowCount(60); Shortcut.refreshPanel() end)
step(40, function() S.tall = bar():getY() end)
step(10, function()
    Q.check(bar():getHeight() > getCore():getScreenHeight() and S.tall == bar():getY() and S.tall >= 0, "punch 345 a bar taller than the screen stands still, from the top", words())
    Shortcut.setRowCount(S.rows)
    Shortcut.setColumnCount(S.cols)
    Shortcut.refreshPanel()
end)
step(40, function() Q.check(above() and bar():getHeight() == S.high, "punch 345 its own size again: above the moodles", words()) end)
-- dragged by the player
step(5, function()
    local p = bar()
    p.moving = true
    p:setX(300); p:setY(400)
    p:onMouseUp(5, 5)
end)
step(20, function() O:setValue(1) end)
step(40, function() O:setValue(3) end)
step(40, function()
    local x, y = Shortcut.getPanelPosition()
    Q.check(bar():getX() == 300 and bar():getY() == 400 and x == 300 and y == 400, "rest-1 a bar the player dragged stays where it is when the moodles move", words() .. ", saved " .. tostring(x) .. ", " .. tostring(y))
    Shortcut.refreshPanel()
end)
step(40, function()
    Q.check(bar():getX() == 300 and bar():getY() == 400, "rest-1 a bar the player dragged stays there when the mod makes it again", words())
end)
Q.mark()
Q.step(2, function()
    O:setValue(S.place)
    if not S.rows then return end
    M.rect = S.rect
    if getGameSpeed() == 0 then ZEDQA_SPEED(1) end
    Shortcut.closePanel()
    Shortcut.setRowCount(S.rows)
    Shortcut.setColumnCount(S.cols)
    Shortcut.setPanelPosition(S.x, S.y)
    if S.shown then Shortcut.createPanel() end
end)
Q.start()
