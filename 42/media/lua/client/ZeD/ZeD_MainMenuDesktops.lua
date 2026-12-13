-- ZeD-UI/42/media/lua/client/ZeD/ZeD_MainMenuDesktops.lua
-- ============================================================================
-- ZeD OS DESKTOPS (Desktops, Nov 22 2026). Client; no panels of its own: the options a player can lay on the
-- monitor's desktop, the player's color brought to the middle tone, and how each kind of desktop draws into the
-- monitor's tube and into a swatch of the Desktop window. ZeD_MainMenu.lua requires it: MM.drawWallpaper draws the
-- chosen desktop through D.draw (the game's own painting and title video stay with MM.drawWallpaper), and the Desktop
-- window (ZeD_MainMenuDesktopPick.lua) draws its swatches through D.drawChip.
--
-- Made from Design's reference (ZeDUI/art/desktops_20261122/_desktops.lua.txt; the handoff is
-- ZeDUI/HANDOFF_design_desktops_20261122.md). Design checked the reference against ZeDUI/tools/desktops/desktops.py.
-- Build's changes to it: the module is ZeD.Desktops; the pattern color is read once a frame (D.ground) and the
-- swatches reuse that read; no table is made in a frame unless the color changed.
--
-- One desktop for every theme: nothing here reads the base theme, High contrast or a colorblind mode. The patterns'
-- ground is the game's own Color of Highlighted Container (options.ini objHighlightColor), brought to the middle tone.
-- The textures are in media/textures/ZeD/mainmenu/desktops/ (22 PNGs from Design).
-- ============================================================================

ZeD = ZeD or {}
ZeD.Desktops = ZeD.Desktops or {}
local D = ZeD.Desktops

D.DIR = "media/textures/ZeD/mainmenu/desktops/"

-- ---------------------------------------------------------------------------
-- THE OPTIONS
-- ---------------------------------------------------------------------------
-- The Desktop window's groups, in order. An option's name is the key "UI_ZeD_Desktop_" .. Id and its note
-- "UI_ZeD_Desktop_" .. Id .. "_Note", where Id is the id with its first letter capitalized (D.nameKey, D.noteKey).
D.GROUPS = {
    { key = "UI_ZeD_Desktop_GroupGameArt", ids = { "painting", "video" } },
    { key = "UI_ZeD_Desktop_GroupPatterns", ids = { "classic", "weave", "bricks", "diagonal", "grid", "dots", "zeds",
                                                    "disks", "camo", "squiggle" } },
    { key = "UI_ZeD_Desktop_GroupQuiet", ids = { "solid", "accent", "slate", "fine", "pinstripe" } },
    { key = "UI_ZeD_Desktop_GroupFun", ids = { "topo", "carpet", "paneling", "flannel", "stars", "tally", "usa",
                                               "kentucky" } },
}

-- What each option is. kind:
--   game     the game's own pictures, the painting and the title video: MM.drawWallpaper keeps drawing them as before
--   pattern  the player's color at the middle tone, then an overlay (tex, w x h dots) tiled over it at the dot zoom
--   flat     the player's color at the middle tone, nothing over it
--   accent   the theme's accent, its Dark value whatever the theme, at the middle tone
--   fixed    one color, rgb (0..1)
--   art      a tile in its own colors (tex, w x h dots) at the dot zoom; at: the dot a swatch starts from
--   picture  a picture as big as the tube (tex, 960 x 720), drawn to fill it; chip: its small copy, for a swatch
-- (The textures are repeated to about 128 dots a side, so a tube takes about 50 draws, 180 at 4K with UI scale 1.)
D.OPT = {
    painting  = { kind = "game" },
    video     = { kind = "game" },
    classic   = { kind = "pattern", tex = "ov_classic.png", w = 128, h = 128 },
    weave     = { kind = "pattern", tex = "ov_weave.png", w = 128, h = 128 },
    bricks    = { kind = "pattern", tex = "ov_bricks.png", w = 128, h = 128 },
    diagonal  = { kind = "pattern", tex = "ov_diagonal.png", w = 128, h = 128 },
    grid      = { kind = "pattern", tex = "ov_grid.png", w = 128, h = 128 },
    dots      = { kind = "pattern", tex = "ov_dots.png", w = 128, h = 128 },
    zeds      = { kind = "pattern", tex = "ov_zeds.png", w = 128, h = 128 },
    disks     = { kind = "pattern", tex = "ov_disks.png", w = 120, h = 120 },
    camo      = { kind = "pattern", tex = "ov_camo.png", w = 128, h = 128 },
    squiggle  = { kind = "pattern", tex = "ov_squiggle.png", w = 120, h = 120 },
    solid     = { kind = "flat" },
    accent    = { kind = "accent" },
    -- (#5B6474, its three bytes written as decimals over 255)
    slate     = { kind = "fixed", rgb = { 91 / 255, 100 / 255, 116 / 255 } },
    fine      = { kind = "pattern", tex = "ov_fine.png", w = 128, h = 128 },
    pinstripe = { kind = "pattern", tex = "ov_pinstripe.png", w = 128, h = 128 },
    topo      = { kind = "art", tex = "art_topo.png", w = 192, h = 192, at = { 40, 60 } },
    carpet    = { kind = "art", tex = "art_carpet.png", w = 144, h = 144, at = { 4, 10 } },
    paneling  = { kind = "art", tex = "art_paneling.png", w = 96, h = 96 },
    flannel   = { kind = "art", tex = "art_flannel.png", w = 120, h = 120 },
    stars     = { kind = "art", tex = "art_stars.png", w = 160, h = 160, at = { 30, 40 } },
    tally     = { kind = "art", tex = "art_tally.png", w = 216, h = 160, at = { 4, 14 } },
    usa       = { kind = "picture", tex = "pic_usa.png", chip = "chip_usa.png" },
    kentucky  = { kind = "picture", tex = "pic_kentucky.png", chip = "chip_kentucky.png" },
}

local function cap(id) return id:sub(1, 1):upper() .. id:sub(2) end
--- the translation key of an option's name, e.g. "UI_ZeD_Desktop_Classic"
function D.nameKey(id) return "UI_ZeD_Desktop_" .. cap(id) end
--- the translation key of an option's note, e.g. "UI_ZeD_Desktop_Classic_Note"
function D.noteKey(id) return "UI_ZeD_Desktop_" .. cap(id) .. "_Note" end

-- ---------------------------------------------------------------------------
-- A MAIN MENU BACKGROUND MOD (1.2, Hermit's pick, Dec 12 2026: L4D2 Zombie Siege background Main Menu, Workshop
-- 3388808256, and its kind). Such a mod ships its own media/ui/Title*.png, the four tiles of the game's old title
-- painting, and the game hands those out in place of its own to whoever asks. So with one on there is no painting to
-- show, and its picture takes the painting's place: the same option ("painting" in the file), named for the mod,
-- drawn at the sizes the mod made its tiles (they need not be the game's) and centered, as the game does.
-- ---------------------------------------------------------------------------
local menuMod                                    -- (nil until asked: the mods loaded are the same until the Lua reloads)

--- { name, zap } of the mod whose title picture shows (the last loaded that ships one), else nil. zap: it ships the
--- lightning's tiles too
function D.menuMod()
    if menuMod == nil then
        menuMod = false
        pcall(function()
            local ids = getActivatedMods()
            for i = ids:size() - 1, 0, -1 do
                local id = ids:get(i)
                local has, files = {}, listFilesInModDirectory(id, "media/ui")
                for j = 0, (files and files:size() or 0) - 1 do
                    has[string.lower((string.gsub(tostring(files:get(j)), "^.*[/\\]", "")))] = true
                end
                if has["title.png"] then
                    local info = getModInfoByID(id)
                    menuMod = { name = info and info:getName() or id, zap = has["title_lightning.png"] == true }
                    return
                end
            end
        end)
    end
    return menuMod or nil
end

--- for the simulations: ask again
function D.qaForgetMenuMod() menuMod = nil end

--- a background mod's four tiles (textures a b over c d) filling the rect, centered, nothing stretched
function D.drawMenuMod(p, a, b, c, d, tx, ty, tw, th, alpha)
    local w1, h1, w2, h2 = a:getWidth(), a:getHeight(), b:getWidth(), c:getHeight()
    local W, H = w1 + w2, h1 + h2
    if W < 4 or H < 4 then return false end      -- (still loading)
    local k = math.max(tw / W, th / H)
    local pw, ph = math.ceil(W * k), math.ceil(H * k)
    local x0, y0 = tx - math.floor((pw - tw) / 2), ty - math.floor((ph - th) / 2)
    local x1, y1 = x0 + math.floor(w1 * k), y0 + math.floor(h1 * k)
    local x2, y2 = x0 + pw, y0 + ph
    p:setStencilRect(tx, ty, tw, th)
    p:drawTextureScaled(a, x0, y0, x1 - x0, y1 - y0, alpha, 1, 1, 1)
    p:drawTextureScaled(b, x1, y0, x2 - x1, y1 - y0, alpha, 1, 1, 1)
    p:drawTextureScaled(c, x0, y1, x1 - x0, y2 - y1, alpha, 1, 1, 1)
    p:drawTextureScaled(d, x1, y1, x2 - x1, y2 - y1, alpha, 1, 1, 1)
    p:clearStencilRect()
    return true
end

--- an option's name and its note, in the player's words
function D.nameText(id)
    if id == "painting" and D.menuMod() then return ZeD.tr("UI_ZeD_Desktop_MenuMod") end
    return ZeD.tr(D.nameKey(id))
end
function D.noteText(id)
    local m = id == "painting" and D.menuMod()
    if m then return ZeD.tr("UI_ZeD_Desktop_MenuMod_Note", m.name) end
    return ZeD.tr(D.noteKey(id))
end

--- true for the game's own pictures (the painting, the title video), which MM.drawWallpaper draws itself
function D.isGame(id)
    local o = D.OPT[id]
    return o ~= nil and o.kind == "game"
end

-- ---------------------------------------------------------------------------
-- THE CHOICE, kept where the wallpaper's was: Zomboid/Lua/ZeD_wallpaper.txt, one line, the option's id. The two old
-- words still read: "original" was the painting, "new" the title video. Anything else, or no file: the painting.
-- ---------------------------------------------------------------------------
local OLD = { original = "painting", new = "video" }

--- the option a line of the file names
function D.idOf(line)
    line = OLD[line] or line
    if line and D.OPT[line] then return line end
    return "painting"
end

-- ---------------------------------------------------------------------------
-- THE PLAYER'S COLOR AT THE MIDDLE TONE (desktops.py tone()). OKLab (Bjorn Ottosson, 2020) has a lightness that looks
-- the same in every hue, so "the middle" is the middle whatever the player picks. The hue is kept, the lightness set
-- to the middle grey's (#6B6760), the strength held to 0.09 (about Windows 95's teal), and lowered further where the
-- screen can't show that hue that strong at that lightness. White and black come out as the middle grey.
-- ---------------------------------------------------------------------------
local L_MID, C_MAX = 0.5152451091457795, 0.09
local atan2 = math.atan2 or math.atan             -- (Lua 5.3 and later fold atan2 into atan)

local function toLinear(c)                       -- a screen value 0..1 to light 0..1
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
end

local function toScreen(c)                       -- light 0..1 to a screen value 0..1
    if c < 0 then c = 0 elseif c > 1 then c = 1 end
    if c <= 0.0031308 then return 12.92 * c end
    return 1.055 * c ^ (1 / 2.4) - 0.055
end

-- the middle-tone color of strength C at hue h, as light (it may fall outside 0..1: the screen can't show it then)
local function atMiddle(C, h)
    local A, B = C * math.cos(h), C * math.sin(h)
    local l = (L_MID + 0.3963377774 * A + 0.2158037573 * B) ^ 3
    local m = (L_MID - 0.1055613458 * A - 0.0638541728 * B) ^ 3
    local s = (L_MID - 0.0894841775 * A - 1.2914855480 * B) ^ 3
    return 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
           -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
           -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
end

local function fits(C, h)
    local r, g, b = atMiddle(C, h)
    local lo, hi = -1e-9, 1 + 1e-9
    return r >= lo and r <= hi and g >= lo and g <= hi and b >= lo and b <= hi
end

--- r, g, b (0..1) brought to the middle tone: returns r, g, b (0..1)
function D.tone(r, g, b)
    r, g, b = toLinear(r), toLinear(g), toLinear(b)
    local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
    local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
    local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
    local a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    local bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    local h = atan2(bb, a)
    local C = math.min(math.sqrt(a * a + bb * bb), C_MAX)
    if not fits(C, h) then                       -- too strong for the screen this dark: the strongest that fits
        local lo, hi = 0, C
        for _ = 1, 32 do
            local mid = (lo + hi) / 2
            if fits(mid, h) then lo = mid else hi = mid end
        end
        C = lo
    end
    local R, G, B = atMiddle(C, h)
    return toScreen(R), toScreen(G), toScreen(B)
end

-- A toned color is worked out again only when the color it comes from changes (Options can change it in play).
-- Each slot's table is made once and then filled in place, so a frame makes no table. (Desktops, Nov 22 2026)
local cache = {}
local function toned(slot, r, g, b)
    local c = cache[slot]
    if not c then c = {}; cache[slot] = c end
    if c.r ~= r or c.g ~= g or c.b ~= b then
        c.r, c.g, c.b = r, g, b
        c.R, c.G, c.B = D.tone(r, g, b)
    end
    return c.R, c.G, c.B
end

--- The ground of the patterns, Solid, Fine and Pinstripe: the game's Color of Highlighted Container (options.ini
--- objHighlightColor; Options, Highlights in ZeD) at the middle tone. One read of the game's color per call.
function D.ground()
    local ci = getCore():getObjectHighlitedColor()
    return toned("container", ci:getR(), ci:getG(), ci:getB())
end

--- The ground as the last D.ground() worked it out, with no new read: the Desktop window reads the color once a
--- frame and its swatches share that read. Nil before the first read. (Desktops, Nov 22 2026)
function D.lastGround()
    local c = cache.container
    if not c then return nil end
    return c.R, c.G, c.B
end

--- Accent's color: the player's accent, its Dark value in any theme (the desktop is the same in every theme), toned.
function D.accentGround()
    local key = (ZeD.T and ZeD.T.accentKey) or ZeD.currentAccent
    local sets = ZeD.AccentColors or {}
    local set = sets[key] or sets.orange
    local a = set and set.dark and set.dark.accent
    if not a then return D.tone(0.5, 0.5, 0.5) end   -- (no accent table: the middle grey)
    return toned("accent", a.r, a.g, a.b)
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
-- The desktops' pixel art loads with nearest filtering, as the desk's does (ZeD_MainMenu.lua tex()), so every dot stays
-- square at any zoom; a picture's small copy for a swatch loads smooth.
local NEAREST = 3                                -- TextureFlags.FILTER_MIN_NEAREST 1 + FILTER_MAG_NEAREST 2
local texs = {}
local function tex(name, smooth)
    local path = D.DIR .. name
    local t = texs[path]
    if t == nil then
        if smooth then t = getTexture(path) else t = Texture.getSharedTexture(path, NEAREST) end
        t = t or false
        texs[path] = t
    end
    return t or nil
end

--- The dot zoom: the desktop icons' own whole zoom (ZeD_MainMenuDesktop.lua), 1 at 1080p, 2 at 4K with UI scale 1.75.
--- A pattern's dot is an icon's pixel.
function D.zoom()
    return math.max(1, math.floor(((ZeD.T and ZeD.T.scale) or 1) + 0.5))
end

-- a texture of w x h dots tiled over the rect x, y, rw, rh at zoom k, its first copy's corner at ox, oy
local function tiled(p, t, w, h, k, x, y, rw, rh, ox, oy)
    local tw, th = w * k, h * k
    p:setStencilRect(x, y, rw, rh)
    for yy = oy, y + rh - 1, th do
        for xx = ox, x + rw - 1, tw do
            p:drawTextureScaled(t, xx, yy, tw, th, 1, 1, 1, 1)
        end
    end
    p:clearStencilRect()
end

--- Draw desktop id into the rect x, y, w, h (the tube: L.tx, L.ty, L.tw, L.th), the tiles from its top left corner.
--- Nothing dims it: these are made at the middle tone. Returns false for a "game" desktop (or an id that names
--- nothing), which MM.drawWallpaper draws as before. reuse: take the color from the frame's earlier D.ground() read
--- (the Desktop window's swatches) instead of reading it again.
function D.draw(p, id, x, y, w, h, reuse)
    local o = D.OPT[id]
    if not o or o.kind == "game" then return false end
    if o.kind == "picture" then
        local t = tex(o.tex)
        if t then p:drawTextureScaled(t, x, y, w, h, 1, 1, 1, 1) end   -- (the tube is always 4:3, as the picture)
        return true
    end
    local r, g, b
    if o.kind == "accent" then
        r, g, b = D.accentGround()
    elseif o.kind == "fixed" then
        r, g, b = o.rgb[1], o.rgb[2], o.rgb[3]
    elseif o.kind ~= "art" then
        if reuse then r, g, b = D.lastGround() end
        if not r then r, g, b = D.ground() end
    end
    if r then p:drawRect(x, y, w, h, 1, r, g, b) end
    if o.tex then
        local t = tex(o.tex)
        if t then tiled(p, t, o.w, o.h, D.zoom(), x, y, w, h, x, y) end
    end
    return true
end

--- A swatch in the Desktop window: the desktop itself in the rect at its own dot size (an art tile from its `at`
--- dot), a picture as its small copy. Returns false for a "game" desktop: the window draws the game's own picture
--- there (the painting's tiles, or the title video's frame), as MM.drawWallpaper does (MM.drawGameArt).
--- The window calls D.ground() once a frame before its swatches; they reuse that read.
function D.drawChip(p, id, x, y, w, h)
    local o = D.OPT[id]
    if not o or o.kind == "game" then return false end
    if o.kind == "picture" then
        local t = tex(o.chip, true)
        if t then p:drawTextureScaled(t, x, y, w, h, 1, 1, 1, 1) end
        return true
    end
    if o.kind == "art" then
        local t = tex(o.tex)
        if t then
            local k = D.zoom()
            -- (no `at`: the tile's own corner; read as two numbers, so no table is made a frame)
            local ax, ay = 0, 0
            if o.at then ax, ay = o.at[1], o.at[2] end
            tiled(p, t, o.w, o.h, k, x, y, w, h, x - ax * k, y - ay * k)
        end
        return true
    end
    return D.draw(p, id, x, y, w, h, true)
end

return D
