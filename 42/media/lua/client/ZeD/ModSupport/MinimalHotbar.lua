-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/MinimalHotbar.lua
-- ============================================================================
-- SUPPORT FOR MINIMAL HOTBAR (mod id MinimalHotbar, Workshop 3688576740).
-- Client.
--
-- The mod fades the game's hotbar out until the pointer is near it. ZeD's belt
-- replaces that bar, so this file fades the belt's strap, buckle and slots the
-- same way (ZeD.Belt.addAlpha), with the mod's numbers and its options
-- (Options > Mods > Minimal Hotbar), read the way the mod reads them. The belt
-- stays shown while it is in use: the controller on it, a slot dragged, a menu
-- open from it while it shows. The hands, the watch and the rest of the row
-- stay, as they do with the mod.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "MinimalHotbar"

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

require "ZeD/ZeD_Belt"

-- the mod's numbers, by each option's item
local RATES  = { 0.04, 0.07, 0.10, 0.15, 0.20 }   -- of the gap a frame, in and out
local REACH  = { 30, 50, 100, 150 }               -- the pointer's reach around the bar (pixels at 1x)
local WAITS  = { 0, 1000, 2000, 3000, 4000, 5000, 6000 }   -- ms before it fades

-- one option's value as the mod reads it, or the mod's own default
local function value(id, default)
    local P = PZAPI and PZAPI.ModOptions
    if type(P) ~= "table" or type(P.getOptions) ~= "function" then return default end
    local ok, v = pcall(function() return P:getOptions(MOD_ID):getOption(id):getValue() end)
    if ok and v ~= nil then return v end
    return default
end

local state = {}   -- by player: a (0..1), left (when the pointer left)

local function near(hud, a, reach)
    if hud._gp or (hud._out and hud._out.active) then return true end
    local ctx = getPlayerContextMenu and getPlayerContextMenu(hud.playerNum or 0)
    if ctx and ctx.isAnyVisible and ctx:isAnyVisible() and a > 0.5 then return true end
    local m = ZeD.T.px(reach)
    local mx, my = hud:getMouseX(), hud:getMouseY()
    return mx > -m and my > -m and mx < hud:getWidth() + m and my < hud:getHeight() + m
end

-- the options are read twice a second, the fade steps every frame
local opt, readAt = nil, nil
local function options(now)
    if not opt or now < readAt or now - readAt > 500 then
        readAt = now
        opt = { on = value("enabled", true) ~= false, out = RATES[value("fadeSpeed", 3)] or 0.09,
                back = RATES[value("showSpeed", 3)] or 0.35, wait = WAITS[value("fadeDelay", 1)] or 0,
                reach = REACH[value("hoverPad", 2)] or 60 }
    end
    return opt
end

local function frame(hud)
    local pn = hud.playerNum or 0
    local st = state[pn]
    if not st then st = { a = 1 }; state[pn] = st end
    local now = getTimestampMs()
    local o = options(now)
    local goal = 0
    if not o.on or near(hud, st.a, o.reach) then
        goal, st.left = 1, nil
    else
        if not st.left or now < st.left then st.left = now end
        if now - st.left < o.wait then goal = 1 end
    end
    local d = goal - st.a
    st.a = math.abs(d) > 0.001 and st.a + d * (d > 0 and o.back or o.out) or goal
end

local function alpha(hud, kind)
    if kind ~= "strap" and kind ~= "slot" then return nil end
    local st = state[hud.playerNum or 0]
    return st and st.a or nil
end

ZeD.Belt.addAlpha(MOD_ID, { frame = frame, alpha = alpha })

print("[ZeD] ModSupport: Minimal Hotbar (the belt's slots fade as the mod's hotbar does)")
