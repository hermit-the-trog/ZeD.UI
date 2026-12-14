-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TheShortcut.lua
-- ============================================================================
-- SUPPORT FOR THE SHORTCUT (mod id TheShortcut, Workshop 3470659758). Client.
--
-- The mod's bar of slots starts 100 pixels up from the bottom, in the middle:
-- behind ZeD's belt. It starts right above the belt instead. Once the player
-- has dragged it, the mod keeps that place and this leaves it alone. (Its
-- buttons in the Craft tab's header are ZeD_CraftExtras.lua's.)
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

-- The bar is made with the player, again by its key, its settings and after a death.
local seen = nil
local function place()
    local p = Shortcut and Shortcut.panel
    if not p then seen = nil; return end
    if p == seen then return end
    if ZeD.Safe and ZeD.Safe.on("belt") then return end
    -- the belt's height is known once it has drawn
    local hud = ZeD.Belt and ZeD.Belt.getHUD and ZeD.Belt.getHUD(0)
    if not (hud and hud._drawn and hud:getIsVisible()) then return end
    seen = p
    -- the mod's own first place, with nothing saved, or saved by the mod without a drag
    local c = getCore()
    local x0 = (c:getScreenWidth() - p:getWidth()) / 2
    local y0 = c:getScreenHeight() - p:getHeight() - 100
    if math.abs(p:getX() - x0) > 1 or math.abs(p:getY() - y0) > 1 then return end
    local y = hud:getY() - ZeD.T.px(12) - p:getHeight()
    if y >= p:getY() then return end
    p:setY(y)
    if p.controlWidget and p.controlWidget.updatePosition then p.controlWidget:updatePosition() end
end
Events.OnTick.Add(function()
    local ok, e = pcall(place)
    if not ok then seen = Shortcut and Shortcut.panel; print("[ZeD] The Shortcut: its bar stays where the mod puts it: " .. tostring(e)) end
end)

print("[ZeD] ModSupport: The Shortcut (its bar starts above the belt)")
