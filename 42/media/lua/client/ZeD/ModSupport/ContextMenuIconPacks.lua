-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/ContextMenuIconPacks.lua
-- ============================================================================
-- SUPPORT FOR THE RIGHT-CLICK MENU ICON PACKS. Client.
--   Context Menu Icons      ContextMenuIconsCore, with Simple and More Simple      Workshop 3634921455
--   Better Context Menu Icons              SuperOl3gContextMenuIcons               Workshop 3830018449
--   Mutie's Context Menu Icons             MutiesContextMenuIcons                  Workshop 3101668503
--   Mutie's Expanded and Redrawn           MutiesContextMenuIconsStorage42         Workshop 3422112160
--
-- Each pack puts its picture on the game's menu rows (option.iconTexture). ZeD
-- draws its own pictures first and a mod's where it has none, so a menu came
-- out half one set and half the other. A player who adds a pack chose it: with
-- one of these on, a row the pack has a picture for draws the pack's, and
-- ZeD's shows on the rows it has none for. (Hermit's pick, Dec 13 2026)
--
-- The packs' plain white pictures take the menu's ink, as ZeD's own do, so they
-- read on the light themes too. Context Menu Icons lets the player pick a color:
-- a color other than white is kept (def.iconColor).
--
-- A picture is the pack's when its file is in the pack's folder. Item pictures a
-- pack borrows from the game (a wrench, a needle) are not told from the game's
-- own, so ZeD's stay there.
-- ============================================================================

-- mod id -> true; getActivatedMods() is a Java list whose ids can carry a leading backslash
local PACK_MODS = {
    ContextMenuIconsCore = true, SuperOl3gContextMenuIcons = true,
    MutiesContextMenuIcons = true, MutiesContextMenuIconsStorage42 = true,
}
local function packOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        local id = tostring(list:get(i)):gsub("^\\", "")
        if PACK_MODS[id] then return true end
    end
    return false
end
if not packOn() then return end

require "ZeD/ContextMenuRegistry"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.ContextMenuIconPacks = S

-- the packs' folders, in small letters; white = every picture there is plain white
local FOLDERS = {
    { "/media/ui/cmi/", white = true },
    { "/media/ui/iconpacks/", white = true },
    { "/mutiescontextmenuicons/", white = true },
    { "/media/ui/bettercontextmenuicons/" },
}
-- Better Context Menu Icons is in color but for these, which are plain white
local WHITE_FILES = {
    ["equipprimary.png"] = true, ["equipsecondary.png"] = true, ["equiptwohands.png"] = true, ["more.png"] = true,
    ["unwanted.png"] = true,   -- (a white hand drawn in gray, nearly white on Light: QA, Dec 14 2026)
}

--- For a pack's picture: true, and whether it is plain white. nil for any other.
-- (Texture:getName() is the whole Windows path for a picture from a file; a packed one has only its name)
function S.packArt(tex)
    local ok, name = pcall(function() return tex:getName() end)
    if not ok or type(name) ~= "string" then return nil end
    name = "/" .. name:gsub("\\", "/"):lower()
    for _, f in ipairs(FOLDERS) do
        if name:find(f[1], 1, true) then
            return true, (f.white or WHITE_FILES[name:match("[^/]*$")]) and true or false
        end
    end
    return nil
end

--- Gives a row the pack's picture, when the pack put one on it.
function S.decorate(def, option, vanillaMenu)
    local tex = option.iconTexture
    if not tex then return end
    local R = ZeD.ContextMenu.Registry
    if R and R.keepsOrder and R.keepsOrder(vanillaMenu) then return end   -- (ZeD's own menu: its rows' own pictures)
    local ours, white = S.packArt(tex)
    if not ours then return end
    def.iconTexture, def.pxIcon, def.iconTrim = tex, nil, nil
    def.iconTintable = white
    -- the player's own color for the pack (its settings); white means none was picked
    local c = white and option.color or nil
    if type(c) == "table" and type(c.r) == "number" and type(c.g) == "number" and type(c.b) == "number"
            and (c.r < 0.99 or c.g < 0.99 or c.b < 0.99) then
        def.iconColor = { r = c.r, g = c.g, b = c.b }
        def.iconTintable = false
    end
end

ZeD.ContextMenu.addDecorator("ContextMenuIconPacks", S.decorate)
