-- ZeD-UI/42/media/lua/shared/ZeD/GameCompat.lua
-- ============================================================================
-- GAME VERSION DIFFERENCES, in one place. Shared; small checks that let one
-- ZeD build run on the stable game (42.22) and the Pre-Release (42.23) alike.
-- Each check asks the game whether a call exists before making it, so nothing
-- here depends on reading the version number.
-- ============================================================================
ZeD = ZeD or {}
ZeD.Compat = ZeD.Compat or {}
local C = ZeD.Compat

--- True when the running game is at least major.minor (42.23: atLeast(42, 23)). Read once; false when the
--- game cannot say, so a newer rule never switches on by mistake on an older game.
function C.atLeast(major, minor)
    if C._ver == nil then
        C._ver = false
        pcall(function()
            local v = getCore():getGameVersion()
            C._ver = { v:getMajor(), v:getMinor() }
        end)
    end
    if not C._ver then return false end
    local ma, mi = C._ver[1], C._ver[2]
    return ma > major or (ma == major and mi >= minor)
end

--- True when a walkie-talkie or radio on the belt (the hotbar) works without being in the hands: 42.23 and later
--- (vanilla's ISRadioAndTvMenu and ISRadioWindow test getEquipWornOrHotbarParent). Older games want it in hand.
function C.beltRadios()
    return C.atLeast(42, 23)
end

--- True when the game's videos should play. 42.22 has a Video Effects option
--- (Core.getOptionDoVideoEffects); 42.23 removed it and always plays them, so
--- with the option gone the answer is yes.
function C.videoEffectsOn()
    local core = getCore and getCore()
    if not core or not core.getOptionDoVideoEffects then return true end
    local ok, on = pcall(function() return core:getOptionDoVideoEffects() end)
    if not ok then return true end
    return on and true or false
end
