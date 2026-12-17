-- ZeDUI/tools/qa/icon_packs_sim.lua  (Dec 13 2026, Build)
-- ModSupport/ContextMenuIconPacks.lua: a menu icon pack's picture goes before ZeD's on the rows it has one for; its
-- plain white pictures take the menu's ink, a color the player picked is kept, and without a pack nothing is wired.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/icon_packs_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]icon_packs_sim%.lua$", "")
local FILE = ROOT .. "42/media/lua/client/ZeD/ModSupport/ContextMenuIconPacks.lua"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
require = function() end
local mods = {}
function getActivatedMods() return { size = function() return #mods end, get = function(_, i) return mods[i + 1] end } end
local function load(ids)
    mods = ids
    local got
    ZeD = { ContextMenu = { addDecorator = function(_, fn) got = fn end,
        Registry = { keepsOrder = function(m) return m == "kept" end } } }
    dofile(FILE)
    return got
end
local function tex(n) return { getName = function() return n end } end
local W = "C:\\Steam\\steamapps\\workshop\\content\\108600\\"
local ZED = { z = 1 }
local function row(t, color, menu)
    local d = { iconTexture = ZED, pxIcon = "drop", iconTintable = true }
    ZeD.ModSupport.ContextMenuIconPacks.decorate(d, { iconTexture = t, color = color }, menu)
    return d
end

check("no pack: nothing is wired", load({ "\\SomeMod" }) == nil)
for _, id in ipairs({ "\\ContextMenuIconsCore", "SuperOl3gContextMenuIcons", "\\MutiesContextMenuIcons", "MutiesContextMenuIconsStorage42" }) do
    check("wired for " .. id, load({ "\\A", id }) ~= nil)
end

local simple = tex(W .. "3634921763\\mods\\SimpleContextMenuIcons\\common\\media\\ui\\cmi\\simple\\Drop.png")
local d = row(simple, { r = 1, g = 1, b = 1, a = 1 })
check("Simple: its picture, in the menu's ink", d.iconTexture == simple and d.pxIcon == nil and d.iconTintable == true and d.iconColor == nil)
d = row(simple, { r = 0.2, g = 0.6, b = 1, a = 1 })
check("Simple in the player's color: kept", d.iconTintable == false and d.iconColor and d.iconColor.g == 0.6)
d = row(tex(W .. "3830018449\\mods\\BetterContextMenuIcons\\42\\media\\ui\\BetterContextMenuIcons\\Drop.png"))
check("Better: in its own colors", d.pxIcon == nil and d.iconTintable == false and d.iconColor == nil)
d = row(tex(W .. "3830018449\\mods\\BetterContextMenuIcons\\42\\media\\ui\\BetterContextMenuIcons\\EquipPrimary.png"))
check("Better's white hand: in the ink", d.pxIcon == nil and d.iconTintable == true)
d = row(tex(W .. "3830018449\\mods\\BetterContextMenuIcons\\42\\media\\ui\\BetterContextMenuIcons\\Unwanted.png"))
check("Better's Set Unwanted hand: in the ink (it read nearly white on Light)", d.pxIcon == nil and d.iconTintable == true)
d = row(tex(W .. "3101668503\\mods\\MutiesContextMenuIcons\\common\\media\\ui\\icons\\Insert Link.png"))
check("Mutie's: in the ink", d.pxIcon == nil and d.iconTintable == true)
d = row(tex(W .. "3422112160\\mods\\MutiesExpandedContextMenuIcons\\common\\media\\ui\\iconPacks\\expanded\\Wash.png"))
check("Mutie's Expanded: in the ink", d.pxIcon == nil and d.iconTintable == true)
d = row(tex("Item_Wrench"))
check("the game's own picture: ZeD's stays", d.iconTexture == ZED and d.pxIcon == "drop" and d.iconTintable == true)
d = row(tex(W .. "111\\mods\\Other\\42\\media\\ui\\icons\\Star.png"))
check("another mod's picture: ZeD's stays", d.iconTexture == ZED)
d = row(nil)
check("a row with none: ZeD's", d.iconTexture == ZED)
d = row(simple, nil, "kept")
check("ZeD's own menu: left alone", d.iconTexture == ZED)
d = row({ getName = function() error("gone") end })
check("a picture that cannot say its name: ZeD's", d.iconTexture == ZED)

print(string.format("icon_packs_sim: %d checks, %d failed", checks, failed))
os.exit(failed == 0 and 0 or 1)
