-- ZeD-UI/42/media/lua/client/ZeD/ZeD_ErrorColors.lua
-- ============================================================================
-- A COLOR FOR EACH ERROR SOURCE (punch list 274, the director, Nov 30 2026:
-- "Would it be possible to assign a different color for each mod or the vanilla
-- game itself? And add those colors to the message log."). Client; no drawing.
--
-- ZeD-GUI's own errors keep the danger red; the game's own (Messages files them
-- under "Project Zomboid", UI_ZeD_Msg_TheGame) a slate gray-blue; every other
-- mod one of ten light colors, picked from its name so a mod keeps its color from
-- game to game. The words on a card take near-black or near-white by its fill
-- (ZeD.textOn: near-black on the light colors, near-white only on a dark red such
-- as Light's), and the mod's name is always written beside the color in Messages, so
-- the color is never the only way to tell them apart (colorblind modes).
--   EC.of(sourceName)   { r, g, b } for that source
-- ============================================================================
ZeD = ZeD or {}
ZeD.ErrorColors = ZeD.ErrorColors or {}
local EC = ZeD.ErrorColors

EC.GAME = { r = 0.66, g = 0.71, b = 0.79 }
EC.PALETTE = {
    { r = 0.93, g = 0.62, b = 0.28 },   -- orange
    { r = 0.92, g = 0.79, b = 0.31 },   -- amber
    { r = 0.67, g = 0.82, b = 0.36 },   -- lime
    { r = 0.43, g = 0.78, b = 0.52 },   -- green
    { r = 0.37, g = 0.78, b = 0.74 },   -- teal
    { r = 0.46, g = 0.71, b = 0.93 },   -- sky
    { r = 0.63, g = 0.65, b = 0.95 },   -- periwinkle
    { r = 0.78, g = 0.59, b = 0.92 },   -- violet
    { r = 0.93, g = 0.59, b = 0.79 },   -- pink
    { r = 0.80, g = 0.69, b = 0.53 },   -- tan
}

-- a name's place in the palette: the same for the same name, every game (a small string hash)
local function slot(name)
    local h = 0
    for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 1000003 end
    return (h % #EC.PALETTE) + 1
end

local cache = {}
--- The color for errors from this source (a Messages source name).
function EC.of(name)
    name = tostring(name or "")
    local c = cache[name]
    if c then return c end
    local B = ZeD.Belt
    if B and B.isZeDSource and B.isZeDSource(name) then
        c = ZeD.T and ZeD.T.danger or { r = 0.77, g = 0.25, b = 0.25 }
        return c   -- (the theme's red, read fresh: not kept)
    elseif name == ZeD.tr("UI_ZeD_Msg_TheGame") then
        c = EC.GAME
    else
        c = EC.PALETTE[slot(name)]
    end
    cache[name] = c
    return c
end
