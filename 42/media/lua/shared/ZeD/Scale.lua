-- ZeD-UI/42/media/lua/shared/ZeD/Scale.lua
-- ============================================================================
-- ZeD.Scale — the root scale of the whole UI, the layer under the tokens
-- ============================================================================
-- The rule: the UI adapts to the resolution by itself; the engine's font-size
-- option is only an extra multiplier on top.
--
-- Design base: a 1920x1080 screen is 1.0. Every layout number in ZeD is a
-- DESIGN UNIT (1 unit = 1 px at 1080p); multiply by ZeD.Scale.root() at draw
-- time (ZeD.Scale.px does that with rounding). A 4K screen lands at 2.0, 1440p
-- at 1.33, a 720p window at 0.75 (clamped).
--
-- Text: the engine draws any font at any zoom (ISUIElement:drawTextZoomed) and
-- distance-field atlases stay crisp. ZeD.Text wraps that so organisms never
-- touch UIFont sizes directly: zoom = root scale, width = MeasureStringX * zoom.
-- The one thing to know before touching it: this file also replaces the global
-- getTextManager with ZeD.TM (at the bottom), so every measure of a ZeD role
-- font, vanilla's included, comes back zoomed.
--
-- Shared: this file loads on the client and on a dedicated server alike, so
-- nothing client-only at file scope. A server process loads no fonts, and
-- X.noFonts (below) keeps the font work off there.
--
-- QA: ZeD.Scale.override = 1.0 / 1.333 / 2.0 forces the root scale; call
-- ZeD.Scale.refresh() afterwards (or wait a second).
-- ============================================================================

-- Reload-safe: loading this file twice reuses the tables instead of wiping them
ZeD = ZeD or {}
ZeD.Scale = ZeD.Scale or {}
local S = ZeD.Scale

S.BASE_H   = 1080
S.MIN      = 0.75
S.MAX      = 4.0
S.override = S.override or nil
-- Fixed UI scale chosen in the mod options (0.5 .. 2.0); nil = Auto (fit the screen).
-- Absolute: 1.0 is the 1080p design size, so a 4K player can pick 1.5 instead of 2.0.
S.userScale = S.userScale or nil

-- Engine font-size option. getOptionFontSize() is the options combo's own
-- 1-based index: 1 = 16px, 2 = 19px, 3 = 26px, 4 = 33px, 5 = 38px,
-- 6 = "Scale with window height" (the game's default). It does not touch ZeD
-- fonts, so it becomes the player's taste knob. 19px (the setting the look was
-- tuned at), 26px and the adaptive choice are neutral; 16px shrinks the UI a
-- step, 33px and 38px grow it. Keyed 1..6 to match the combo: keyed 0..5,
-- every fixed size would read the step above it and 38px would fall back to
-- neutral.
S.USER_MUL = { [1] = 0.85, [2] = 1.0, [3] = 1.0, [4] = 1.15, [5] = 1.3, [6] = 1.0 }

S._root = nil
S._tick = 0

--- the engine font-size option's multiplier (USER_MUL), 1.0 when it can't be read
function S.userMul()
    local ok, opt = pcall(function() return getCore():getOptionFontSize() end)
    if ok and opt ~= nil and S.USER_MUL[opt] then return S.USER_MUL[opt] end
    return 1.0
end

-- ---------------------------------------------------------------------------
-- THE UI SCALE CAP. Nobody plays at 2x on a 720p screen: the windows are too big
-- to fit more than a few words. So the UI scale is capped to what fits: on a small
-- screen ZeD setup's UI scale slider stops at the largest step whose windows still
-- fit; Auto stays the default.
--  1. A fixed step FITS when, at that step times the text size's multiplier
--     (Large: 1.15 on every T.px), one window at its narrowest useful width fits in
--     half the screen's width (both windows are capped there): the tab strip 36 +
--     the inventory's minimum beside a full card 180 (alone it keeps 200; beside a
--     full card it gives way to 180) + the full card 480 + the container strip 36 =
--     732 units. And the screen's height holds the windows' minimum useful height:
--     the title bar (26 units, Large 30, root scale only, as Tokens' SP() sizes it)
--     + a tab strip of 6 tabs (6 x 36) + the help line (22). The engine font-size
--     multiplier (USER_MUL) does not apply to a fixed step (S.compute hands
--     userScale back as is), so it is left out of the step test; it is in Auto's
--     scale, which sets the floor below.
--  2. The cap is the largest step that fits, never below the largest step at or
--     under what Auto picks on this screen (at 1280 wide with Large text Auto's 0.86
--     fits since the inventory gives way to 180 beside a full card)
--     and never below the smallest step. ZeD setup's slider, the Mods page's
--     drop-down and the controller's ZeD wheel offer the steps up to the cap; the
--     ones above it are dimmed and inert, the help line saying "Too big for this
--     screen". A saved step above the cap (picked on a bigger monitor) draws AT the
--     cap; the saved value is untouched, so the big monitor gets it back. Auto is
--     never capped. Nor is ZeD.Scale.override (QA): a stress probe still reaches
--     2.0 at 1280x720.
--  3. Live: worked out from the screen size and the text size each time it is
--     asked. S.compute runs every 30 ticks and after a resolution change, so a new
--     resolution or text size moves the cap within half a second.
-- ---------------------------------------------------------------------------
S.FIT_W_UNITS = 36 + 180 + 480 + 36   -- tab strip + inventory minimum beside a full card + full card + container strip
S.FIT_TABS    = 6
S.FIT_TAB_U   = 36
S.FIT_HELP_U  = 22
S.FIT_STEPS   = { 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0 }   -- (Settings.lua's fixed steps)

-- THE INVENTORY'S OPENING WIDTH ON A SMALL SCREEN (the director, Nov 11 2026: "Make steam deck inventory narrower for
-- those resolutions. They lose the condition column, but get rid of the window shifting and changing."; rulings: any
-- screen it would shift on, worked out rather than listed, and both windows). Where the two strips, the usual 372-unit
-- inventory and a full card (480) are wider than the window may grow (half the screen, and the room on its side of
-- the middle), opening a full card hit the cap: the inventory squeezed and the window pinned at the screen's edge,
-- and it moved again as the card closed (punch lists 125, 126). There the windows open at the inventory width that
-- fits beside a full card, so nothing moves: at 1280 x 800 (0.75) 296 units, 222 px, and the Cond column gives way.
-- Where even the 200-unit minimum wouldn't fit (Large text on the Deck), nothing changes: the squeeze as before.
S.INV_W_U, S.INV_MIN_U, S.FULL_CARD_U = 372, 200, 480

--- The inventory width (design units) a window opens at where the usual one would shift: room = the most the window
--- may be wide, screen px; stripsU = its two strips' width, design units. nil where the usual width fits, or where
--- nothing at the minimum would. A second return value tells the two nils apart: true where nothing fits (a restore
--- at a cramped place then uses the fresh-open width), false/nil otherwise (QA B9-2).
function S.fitInvW(T, room, stripsU)
    local half = math.floor((stripsU or 72) / 2)
    local function total(u) return T.px(half) + T.px(u) + T.px((stripsU or 72) - half) + T.px(S.FULL_CARD_U) end
    if total(S.INV_W_U) <= room then return nil, false end
    local u = math.floor((room - total(0)) / (T.scale or 1))
    while u >= S.INV_MIN_U and total(u) > room do u = u - 1 end
    if u < S.INV_MIN_U then return nil, true end   -- (nothing fits here) (QA B9-2)
    return math.min(u, S.INV_W_U)
end

--- the screen's width and height in px; 1920 x 1080 when the game can't say
function S.screenSize()
    local w, h = 1920, S.BASE_H
    pcall(function() w = getCore():getScreenWidth(); h = getCore():getScreenHeight() end)
    if type(w) ~= "number" or w <= 0 then w = 1920 end
    if type(h) ~= "number" or h <= 0 then h = S.BASE_H end
    return w, h
end

--- What Auto picks for a screen this tall: the height over the base, clamped, times the font-size knob.
function S.autoScale(h)
    local r = (h or S.BASE_H) / S.BASE_H
    if r < S.MIN then r = S.MIN elseif r > S.MAX then r = S.MAX end
    return r * S.userMul()
end

-- The text size's multiplier on T.px and its title bar height (units), read live.
local function textSizeFit()
    local TS = ZeD.TextSizes
    local sz = TS and TS[ZeD.currentSize or "small"]
    return (sz and sz.scale) or 1, (sz and sz.titleBarH) or 26
end

--- Does fixed step v fit a w x h screen (rule 1)? w and h default to this screen
function S.stepFits(v, w, h)
    if not (w and h) then w, h = S.screenSize() end
    local k, titleU = textSizeFit()
    local sc = v * k
    if S.FIT_W_UNITS * sc > math.floor(w * 0.5) then return false end
    return titleU * v + (S.FIT_TABS * S.FIT_TAB_U + S.FIT_HELP_U) * sc <= h
end

--- The largest fixed step offered on this screen (rule 2).
function S.fitCap(w, h)
    if not (w and h) then w, h = S.screenSize() end
    local auto = S.autoScale(h)
    local cap = nil
    for _, v in ipairs(S.FIT_STEPS) do
        if cap == nil then cap = v end
        if v > cap and (v <= auto + 1e-6 or S.stepFits(v, w, h)) then cap = v end
    end
    return cap or S.MAX
end

--- true when fixed step v is above this screen's cap (dimmed and inert in the menus).
function S.stepTooBig(v)
    return type(v) == "number" and v > S.fitCap() + 1e-6
end

-- The smallest fixed step offered: 0.5x does not look right at scale, so it is not offered in the beta. The step
-- stays in the list, because combos save by position: a saved 0.5 draws at the floor and keeps its saved value.
-- TODO: offer 0.5 again after the beta, for players who want smaller windows.
S.STEP_FLOOR = 0.75
--- true for a step below the floor: kept in the list, not offered
function S.stepRetired(v)
    return type(v) == "number" and v < S.STEP_FLOOR - 1e-6
end

--- Raw computation: screen height over the base, clamped, times the user knob.
--- A fixed step above the cap draws at the cap (S.userScale itself is left as saved).
--- (S.computeGame is the game's scale; S.compute below adds the main menu's clamp.)
function S.computeGame()
    if S.override then return S.override end
    if S.userScale then
        local cap = S.fitCap()
        if S.userScale > cap then return cap end
        if S.userScale < S.STEP_FLOOR then return S.STEP_FLOOR end   -- a retired step (0.5) draws at the floor
        return S.userScale
    end
    local h = S.BASE_H
    pcall(function() h = getCore():getScreenHeight() end)
    if type(h) ~= "number" or h <= 0 then h = S.BASE_H end
    local r = h / S.BASE_H
    if r < S.MIN then r = S.MIN elseif r > S.MAX then r = S.MAX end
    return r * S.userMul()
end

-- ---------------------------------------------------------------------------
-- THE MAIN MENU'S SCALE. While the desk is up and no game is loaded the root
-- is at least 1.0, so the menu's type meets Valve's readable size on a Steam
-- Deck, and at most sMax / 4, where sMax is the largest whole
-- multiple of the desk picture whose monitor (240 x 180 px) fits the screen: 4 on a Deck
-- or at 720p, 6 at 1080p, 12 at 4K. The game's own scale (S.computeGame, with the fit
-- cap) is untouched: a Deck plays at 0.75 and reads its menu at 1.0. At 1080p and up
-- nothing changes (the root is already 1.0 or more and under the cap). The desk leans
-- in to hold the 1080p menu where the room's monitor cannot (ZeD_MainMenu.lua).
-- S.menuUp is set by ZeD_MainMenu.lua; S.override (QA) bypasses the clamp.
-- ---------------------------------------------------------------------------
S.menuUp = S.menuUp or nil
S.MENU_TUBE_W, S.MENU_TUBE_H = 240, 180
--- the main menu's largest root scale on a w x h screen (this screen by default): sMax / 4
function S.menuMax(w, h)
    if not (w and h) then w, h = S.screenSize() end
    local sMax = math.max(1, math.floor(math.min(w / S.MENU_TUBE_W, h / S.MENU_TUBE_H)))
    return sMax / 4
end
--- the root scale as it stands now: the game's, clamped while the main menu is up
function S.compute()
    local r = S.computeGame()
    if S.override then return r end
    if S.menuUp and S.menuUp() then
        local mx = S.menuMax()
        if r < 1 then r = 1 end
        if r > mx then r = mx end
    end
    return r
end

--- Cached root scale (recomputed every 30 ticks, on resolution change, and on refresh()).
function S.root()
    if S._root == nil then S._root = S.compute() end
    return S._root
end

--- work the root scale out again now, and return it
function S.refresh() S._root = S.compute(); return S._root end

--- Design units -> screen pixels (rounded).
function S.px(v) return math.floor(v * S.root() + 0.5) end

-- ---------------------------------------------------------------------------
-- EVEN AT EVERY STEP: the in-between scales stay, and the UI is crisp at any of
-- them. Text and layout keep the exact scale; three things snap to whole pixels:
--   * pixel art draws at a whole zoom, the nearest whole number to the scale
--     (1.75 -> 2, 1.25 -> 1, exactly .5 rounds up), and the layout around a
--     prop uses the size it is drawn at;
--   * hairlines: a 1-unit line is the same whole number of pixels everywhere
--     (S.hair), and an n-unit line is n of them (S.line), never px(n) (at 1.5,
--     px(2) = 3 would sit beside 2 px one-unit lines);
--   * rectangles: snap the edges, then take the size from them (S.snapRect),
--     so neighbours share edges and repeated rows never drift.
-- At exactly 1x and 2x every helper returns what T.px / S.px did.
-- ---------------------------------------------------------------------------
--- The whole zoom pixel art draws at for scale s (default: the root scale), never below 1.
function S.artZoom(s)
    local k = math.floor((s or S.root()) + 0.5 + 1e-6)
    if k < 1 then k = 1 end
    return k
end
--- One design unit of line, in whole screen px (>= 1).
function S.hair(s)
    local v = math.floor((s or S.root()) + 0.5)
    if v < 1 then v = 1 end
    return v
end
--- A line `units` design units thick (default 1): a whole multiple of the hairline, >= 1 px.
function S.line(units, s)
    local v = math.floor((units or 1) * S.hair(s) + 0.5)
    if v < 1 then v = 1 end
    return v
end
--- A rectangle in design units -> screen px with snapped edges: x0 = px(x), x1 = px(x + w),
--- size = x1 - x0 (and the same down). Returns x, y, w, h.
function S.snapRect(x, y, w, h, s)
    s = s or S.root()
    local x0, y0 = math.floor(x * s + 0.5), math.floor(y * s + 0.5)
    return x0, y0, math.floor((x + w) * s + 0.5) - x0, math.floor((y + h) * s + 0.5) - y0
end

-- the root scale is worked out again every 30 ticks (about half a second), and on the next ask after a resolution change
if Events then
    if Events.OnTick then
        Events.OnTick.Add(function()
            S._tick = S._tick + 1
            if S._tick >= 30 then S._tick = 0; S._root = S.compute() end
        end)
    end
    if Events.OnResolutionChange then
        -- (beast W36) the new root and its re-theme at once: OnTick, which does it otherwise, stops while the game is paused
        Events.OnResolutionChange.Add(function()
            S._root = nil
            if S.applyRootNow then S.refresh(); pcall(S.applyRootNow) end
        end)
    end
end

-- ============================================================================
-- ZeD.Text — zoomed text drawing in design units
-- ============================================================================
ZeD.Text = ZeD.Text or {}
local X = ZeD.Text

-- A role font entry is { font = UIFont.*, px = N } (ZeD.Font.*); plain UIFont values work too.
-- uifont (X.uifont): the UIFont inside either one
local function uifont(f)
    if type(f) == "table" then return f.font end
    return f
end
X.uifont = uifont

--- Nominal size (px) at which the engine draws a font entry at zoom 1. SDF faces are normalised
--- by the engine; calibrate from the reported font height against the atlas line height.
function X.nominal(f)
    if type(f) ~= "table" then return nil end
    if f.nominal then return f.nominal end
    if f.sdf and f.face then
        -- measured: the engine draws a distance-field atlas at its native face size at zoom 1
        -- (32 px face -> 10 x "H" = 223 px for the body role), so the nominal IS the face size
        f.nominal = f.face
    else
        f.nominal = f.px
    end
    return f.nominal
end
--- Zoom for an explicit design px on a 64 px distance-field face (free-size text: licence name, radio frequency).
--- When the game's fonts stand in for ZeD's (X.fallback, below) the default face is the stand-in's.
function X.zoomPx(px, face) return px * S.root() / (face or X.freeFace or 64) end
--- Zoom that draws entry f `px` pixels tall (its design px times the root scale, usually).
function X.zoomFor(f, px)
    local n = X.nominal(f)
    if not n or n <= 0 then return 1 end
    return px / n
end

-- The engine TextManager, captured once (the global getTextManager is replaced below by the proxy).
-- Kept on S, so a reload of this file never captures the proxy instead.
S._realGetTextManager = S._realGetTextManager or getTextManager
--- the engine's own TextManager: measures with no zoom
function X.realTM() return S._realGetTextManager() end

-- ---------------------------------------------------------------------------
-- Text entries. The engine's Java text box (UITextBox2, under ISTextEntryBox)
-- draws its font at the font's native pixel size: it has no zoom. So typed
-- text follows the scale by switching faces: the Fira body face baked at
-- 13 / 15 (Small / Large) and 18 / 26 px (Dialogue and Intro: two slots no
-- vanilla text uses; the Sdf slots stay the game's, since they hold the
-- printed newspapers' faces), as bitmap faces:
-- media/fonts/generate_entry_fonts.py + EN/fonts.txt). The pick is the face
-- closest to the scaled body size (body role px x root).
-- ---------------------------------------------------------------------------
-- slot, face px (the engine reports a line height about a third taller than the face)
local ENTRY_SLOTS = { { "Small", 13 }, { "Large", 15 }, { "Dialogue", 18 }, { "Intro", 26 } }
-- While the game's fonts stand in for ZeD's (X.fallback, below), entries and roles
-- use the game's three text fonts; the face size is read off each one's line height.
local GAME_SLOTS = { "Small", "Medium", "Large" }
local GAME_ENTRY_SLOTS = { { "Small", 0 }, { "Medium", 0 }, { "Large", 0 } }
local _entryFaces, _entryTarget, _entryFont = nil, nil, nil

local function entryFaces()
    if _entryFaces then return _entryFaces end
    local faces = {}
    local tm = X.realTM()
    local slots = X.fallback and GAME_ENTRY_SLOTS or ENTRY_SLOTS
    for _, e in ipairs(slots) do
        local f = UIFont and UIFont[e[1]]
        if f then
            -- every slot measured, and each face's size read off its own line height when that is far from the one
            -- baked for the slot (the slot then holds another face than ZeD's). QA's Mac run, Nov 10 2026, at 4K
            -- with ZeD at 1.75x: Small 65 px, Large 76, Dialogue 23, Intro 33. The faces were kept only while each
            -- was taller than the one before, so Dialogue and Intro (ZeD's own entry faces, the right ones there)
            -- were dropped and the typing came out in Small at about 49 px. A slot that reports no height (still
            -- loading) is left out.
            local h = tm:getFontHeight(f)
            if h and h > 0 then
                local px = (e[2] > 0) and e[2] or h * 0.75
                if e[2] > 0 and math.abs(h * 0.75 - e[2]) > e[2] * 0.25 then px = h * 0.75 end
                faces[#faces + 1] = { font = f, px = px }
            end
        end
    end
    -- (kept only once the fonts have loaded: a slot still loading reports no height, and a list made
    -- then would leave every text box on the fallback face for the session)
    if #faces > 0 and X._fontsSettled then _entryFaces = faces end
    return faces
end

--- The UIFont a text entry should use right now.
function X.entryFont()
    local T = ZeD.T
    local bodyPx = (T and T.fontPx and T.fontF2 and T.fontPx[T.fontF2]) or 13
    local target = bodyPx * S.root()
    if _entryTarget == target and _entryFont then return _entryFont end
    local best, bestD = UIFont and UIFont.Small, nil
    for _, f in ipairs(entryFaces()) do
        local d = math.abs(f.px - target)
        if not bestD or d < bestD then best, bestD = f.font, d end
    end
    if _entryFaces then _entryTarget, _entryFont = target, best end
    return best
end

--- The entry face closest to `px` design pixels at the current scale (a larger
--- hand than the body: the notebook's page). Returns the font and its line height
--- in screen px, which is the text box's own line pitch.
function X.entryFontAt(px)
    local target = px * S.root()
    local best, bestD = UIFont and UIFont.Small, nil
    for _, f in ipairs(entryFaces()) do
        local d = math.abs(f.px - target)
        if not bestD or d < bestD then best, bestD = f.font, d end
    end
    return best, X.realTM():getFontHeight(best)
end

--- Keep a ZeD text entry on the scaled face and the theme's text colours.
--- Cheap enough to call every frame: it only touches Java on a change.
function X.fitEntry(entry)
    if not (entry and entry.javaObject) then return end
    local f = X.entryFont()
    if f and entry._zedFont ~= f then
        entry._zedFont = f
        entry:setFont(f)
    end
    local T = ZeD.T
    local c, d = T and T.text, T and T.textDim
    if c then
        -- (zedDrawsText: the owner draws the typed text itself in ZeD's face; the box keeps only the input)
        local hide = entry.zedDrawsText == true
        -- (the parts compared as they are, Dec 22 2026: this runs on every frame a text box is up)
        local k, a = entry._zedTextKey, c.a or 1
        if not k then k = {}; entry._zedTextKey = k end
        if k.r ~= c.r or k.g ~= c.g or k.b ~= c.b or k.a ~= a or k.hide ~= hide then
            k.r, k.g, k.b, k.a, k.hide = c.r, c.g, c.b, a, hide
            entry.javaObject:setTextRGBA(c.r, c.g, c.b, hide and 0 or (c.a or 1))
            if d then entry.javaObject:setPlaceholderTextRGBA(d.r, d.g, d.b, hide and 0 or (d.a or 1)) end
        end
    end
end

-- ---------------------------------------------------------------------------
-- When the game's fonts stand in for ZeD's.
-- The five role fonts are 64 px distance-field atlases on the slots named in
-- ZeD.Font.sdf, put there by media/fonts/EN/fonts.txt. The game reads a
-- language's own fonts.txt over the English one, so PL and RU carry copies of
-- ZeD's list (Fira covers Latin, Greek and Cyrillic). Two cases still swap the
-- atlases out, and ZeD cannot follow:
--   * Chinese, Traditional Chinese, Japanese, Korean and Thai: the game's list
--     for the language reloads those slots with its own bitmap faces, and Fira
--     has none of those scripts anyway.
--   * The Dyslexic font option (English only): the game then reads
--     EN/fontsDyslexic.txt in place of ZeD's list.
-- Zooming a bitmap face as if it were the 64 px atlas draws every label a few
-- pixels tall. So each role slot is checked against ZeD's atlas (a
-- distance-field font with the atlas's line height). If any is not, every role
-- draws in the game's own Small / Medium / Large font nearest its height, at
-- native size, and free-size text (headings, radio digits) zooms the tallest of
-- the three. Readable rather than the ZeD look. A string with letters those
-- faces lack still draws whole: X.standInSwap, further down.
-- ---------------------------------------------------------------------------
X.fallback = X.fallback or false        -- true while the game's fonts stand in
X.freeFace = X.freeFace or nil          -- the default face for zoomPx while they do
X._fontsSettled = X._fontsSettled or false
X._fontsLogged = X._fontsLogged or false
-- A server process draws nothing and never loads a font: the TextManager is there, its slots are
-- empty and getFontHeight throws. isServer() is true in a dedicated server and in the separate
-- server process a hosted game starts; the host's own game is a client and reads false, as does
-- single player. So font work stops only where there are no fonts. Set before any Lua loads.
X.noFonts = (isServer and isServer()) and true or false
local ROLE_KEYS = { "sec", "body", "stat", "head", "title" }

-- true = the slot holds ZeD's atlas, false = something else, nil = not loaded yet.
-- The engine reports a font's height as its tallest glyph's reach (about 78-83 on ZeD's 64 px
-- atlases, depending on the glyph set), so the test is "a distance-field font at least about a
-- face tall". Every font the game puts in these slots is a bitmap of 50 px or less.
local function slotIsZedAtlas(tm, e)
    local h = tm:getFontHeight(e.slot)
    if type(h) ~= "number" or h <= 0 then return nil end
    local okSdf, isSdf = pcall(function() return tm:isSdf(e.slot) end)
    if okSdf and isSdf == false then return false end
    return h >= (e.zedFace or 64) * 0.9
end

-- The game font whose line height is nearest `lineH` screen px.
local function gameFontNear(tm, lineH)
    local best, bestD = UIFont.Small, nil
    for _, name in ipairs(GAME_SLOTS) do
        local f = UIFont[name]
        local h = f and tm:getFontHeight(f)
        if h and h > 0 then
            local d = math.abs(h - lineH)
            if not bestD or d < bestD then best, bestD = f, d end
        end
    end
    return best
end

-- The tallest game font and its line height.
local function gameFontTallest(tm)
    local best, bestH = UIFont.Large, 0
    for _, name in ipairs(GAME_SLOTS) do
        local f = UIFont[name]
        local h = f and tm:getFontHeight(f)
        if h and h > bestH then best, bestH = f, h end
    end
    return best, bestH
end

-- "RU" or "EN, Dyslexic font on", for the log line.
local function fontSetName()
    local lang, dys = "?", false
    pcall(function() lang = tostring(Translator.getLanguage():name()) end)
    pcall(function() dys = getCore():getOptionEnableDyslexicFont() and true or false end)
    return lang .. (dys and ", Dyslexic font on" or "")
end

--- Checks the role slots and points ZeD.Font.sdf either at ZeD's atlases or at the
--- game's stand-in. Returns X.fallback. ZeD.applyTheme calls it before it registers
--- the role fonts; the tick below repeats it until the fonts have loaded.
function X.checkRoleFonts()
    local F = ZeD.Font and ZeD.Font.sdf
    if X.noFonts or not (F and UIFont) then return X.fallback end
    local tm = X.realTM()
    local foreign, unknown = false, false
    for _, k in ipairs(ROLE_KEYS) do
        local e = F[k]
        if e then
            e.slot = e.slot or e.font           -- the slot ZeD's list puts this atlas on
            e.zedFace = e.zedFace or e.face
            local zed = slotIsZedAtlas(tm, e)
            if zed == nil then unknown = true elseif zed == false then foreign = true end
        end
    end
    X._fontsSettled = not unknown
    local standIn, standH = nil, 0
    if foreign then standIn, standH = gameFontTallest(tm) end
    local was = X.fallback
    X.fallback = foreign and standH > 0
    for _, k in ipairs(ROLE_KEYS) do
        local e = F[k]
        if e then
            if X.fallback then
                -- the face size a bitmap of that line height matches, so zoomFor / zoomPx keep their px
                e.font = standIn
                e.face = standH * (e.zedFace or 64) / (e.lineH or 77)
            else
                e.font = e.slot
                e.face = e.zedFace
            end
            e.nominal = nil
        end
    end
    X.freeFace = X.fallback and (standH * 64 / 77) or nil
    if X._scriptReset then X._scriptReset() end   -- (the script faces are looked up again)
    if was ~= X.fallback then _entryFaces, _entryTarget, _entryFont = nil, nil, nil end
    if X._fontsSettled and (was ~= X.fallback or not X._fontsLogged) then
        X._fontsLogged = true
        if X.fallback then
            print("[ZeD] Fonts: the game's own fonts hold the role slots (" .. fontSetName() .. "); ZeD text draws in the game's Small / Medium / Large at native size")
        else
            print("[ZeD] Fonts: ZeD's distance-field role fonts are in place (" .. fontSetName() .. ")")
        end
    end
    return X.fallback
end

--- The game font a role of `px` design px draws in while X.fallback is on (native size, no zoom).
--- Target: the line height the role has on ZeD's atlas (face 64, line 77) at the current scale.
function X.roleFallbackFont(px)
    return gameFontNear(X.realTM(), (px or 13) * S.root() * 77 / 64)
end

--- The face, zoom and y shift (screen px) that draw `str` for f (a font entry or a UIFont) at `zoom`: when f's face
--- lacks some of the string's letters, the face that has them (X.scriptSwap, X.standInSwap, below); otherwise f's
--- own face at `zoom` with no shift. Every ZeD.Text measure and draw goes through it, so the two always agree.
function X.faceFor(f, str, zoom)
    zoom = zoom or 1
    local sf, zz, dy
    if X.fallback then
        sf, zz, dy = X.standInSwap(str, uifont(f), zoom)
    elseif type(f) == "table" then
        if f.sdf then sf, zz, dy = X.scriptSwap(str, zoom, f.face) end
    elseif X.zoomOf(f) ~= 1 then
        -- (a role font named by its UIFont, as T.fontF1 .. F5 are)
        local T = ZeD.T
        sf, zz, dy = X.scriptSwap(str, zoom, (T and T.fontFace and T.fontFace[f]) or 64)
    end
    if sf then return sf, zz, dy end
    return uifont(f), zoom, 0
end

--- Width / height in SCREEN px of `str` drawn at `zoom` (explicit zoom: measured on the raw manager).
function X.width(f, str, zoom)
    str = tostring(str)
    local sf, zz = X.faceFor(f, str, zoom)
    return X.realTM():MeasureStringX(sf, str) * zz
end
--- the font's line height in screen px at `zoom`
function X.height(f, zoom)
    return X.realTM():getFontHeight(uifont(f)) * (zoom or 1)
end

--- Draw `str` on element `el` at screen px (x, y) with `zoom`; align "l" | "c" | "r" around x.
--- Returns the drawn width in screen px.
function X.draw(el, f, str, x, y, zoom, r, g, b, a, align)
    str = tostring(str)
    local sf, zz, dy = X.faceFor(f, str, zoom)
    local w = X.realTM():MeasureStringX(sf, str) * zz
    if align == "r" then x = x - w elseif align == "c" then x = x - w / 2 end
    el:drawTextZoomed(str, math.floor(x), math.floor(y + dy), zz, r or 1, g or 1, b or 1, a or 1, sf)
    return w
end

-- ---------------------------------------------------------------------------
-- Zoom for a font value: the five ZeD role fonts are registered by
-- ZeD.applyTheme in ZeD.T.fontPx / fontFace; everything else (vanilla fonts) is 1.
-- ---------------------------------------------------------------------------
-- (kept per font while the token table and the root scale stay: every text draw and measure asks)
local _zoom = { T = false, root = false, z = {} }
X._zoom = _zoom   -- (the lean text draw reads it inline: Overrides/TextScale.lua)
-- One role font drawn and measured at a multiple of its size for the length of a call
-- (X.withFontScale: the game's Tooltip Font option on the tooltips, Overrides/Tooltip.lua).
-- The kept zooms and measures hold every font at its own size, so that font passes them by.
X._mulFont, X._mul = nil, 1
--- the zoom a font draws at now: a role font's px times the root over its face, 1 for anything else
function X.zoomOf(font)
    if font == nil then return 1 end
    local T = ZeD.T
    local root = S.root()
    if _zoom.T ~= T or _zoom.root ~= root then _zoom.T, _zoom.root, _zoom.z = T, root, {} end
    local z = _zoom.z[font]
    if z == nil then
        local px = T and T.fontPx and T.fontPx[font]
        if not px then z = 1
        else z = px * root / ((T.fontFace and T.fontFace[font]) or 64) end
        _zoom.z[font] = z
    end
    if font == X._mulFont then return z * X._mul end
    return z
end
--- Run fn(a) with role font `font` drawn and measured m times its size; nothing kept changes
--- (the zooms and measures kept per font stay at the font's own size). Returns what fn returns.
function X.withFontScale(font, m, fn, a)
    if font == nil or not m or m == 1 then return fn(a) end
    local pf, pm = X._mulFont, X._mul
    X._mulFont, X._mul = font, m
    local ok, r = pcall(fn, a)
    X._mulFont, X._mul = pf, pm
    if not ok then error(r) end
    return r
end

-- ---------------------------------------------------------------------------
-- Text in scripts the face drawing it does not carry (a folder named in Chinese drew "??").
-- The engine measures a letter its font lacks 0 wide and draws nothing for it, not even a gap (one
-- past the font's table draws "?"). ZeD's font lists put two faces nothing else draws with on two
-- slots: Noto Sans SC on Cred1 (ZeD's simplified Chinese face: a 32 px distance-field face,
-- 42/media/fonts/sdf/notoSC.fnt, from ZeDUI/tools/fonts/bake_sdf_sc.py, with ASCII, Latin-1, the 3,755
-- GB2312 level-1 letters, CJK punctuation and every other letter ZeD's and the game's Simplified Chinese
-- strings use) and the game's Japanese face on DebugConsole. A string
-- with a letter its face lacks is drawn and measured in whichever of those faces draws the most of its
-- letters, at the face's letter size and on its baseline. Decided once per string (kept, two
-- generations), glyphs probed once per face. One face draws a whole string, so a letter none of them
-- has (a rare one) still draws blank. Not covered: Korean and Thai letters while ZeD's atlases hold the
-- roles (no free slot for a face with them).
-- Two cases:
--   * ZeD's own atlases on the roles (Fira covers Latin, Greek and Cyrillic): X.scriptSwap, zoomed to
--     the role's size and set on the role's baseline.
--   * The game's own faces standing in for them (Chinese, Traditional Chinese, Japanese, Korean or
--     Thai language, or the Dyslexic font; X.fallback): X.standInSwap tests the stand-in instead and sets
--     the swapped face at the stand-in's letter size. Those faces carry their own language, mostly: the
--     game's Chinese face is Noto Sans TC, a traditional set with no simplified-only letters (U+72B6
--     U+6001 "status", U+56FE "map", U+4EEC, U+8FD9 ...), so under Simplified Chinese most lines lost
--     letters, with no gap where they were, until they drew in Noto Sans SC this way.
-- The game's own lists for Chinese, Traditional Chinese, Japanese and Korean reload Cred1 with its Latin-only
-- credits face, so ZeD ships copies of them without that slot (42/media/fonts/CN, CH, JP, KO/fonts.txt, the
-- game's lists as they were, minus Cred1): Noto Sans SC stays loaded in those languages. Thai keeps the game's
-- list: its Cred1 is a Thai credits face (Niramit, 87 Thai letters) that the game's windows draw Thai in, and
-- Noto Sans SC has no Thai. The second Cred1 row below keeps the game's
-- Chinese face working if another mod's list names it there (one row per slot is taken).
-- ---------------------------------------------------------------------------
local SCRIPT_SLOTS = {
    { name = "Cred1", em = 32, base = 38, probe = 0x56FE, own = true },   -- Noto Sans SC (ZeD's bake)
    { name = "Cred1", em = 23, base = 19, probe = 0x5730 },               -- the game's Chinese face
    { name = "DebugConsole", em = 23, base = 19, probe = 0x3042 },        -- the game's Japanese face
}
local ZED_BASE = 60 / 64      -- ZeD's distance-field atlases: baseline 60 px down a 64 px face
local SF_MAX = 4000
local SF = { ready = false, fonts = {}, zedFont = nil, has = {}, cur = {}, old = {}, n = 0, met = {}, home = {} }
X._scriptFonts = SF

local function sfHas(font, c, str, i)
    local byF = SF.has[font]
    if not byF then byF = {}; SF.has[font] = byF end
    local v = byF[c]
    if v == nil then
        v = X.realTM():MeasureStringX(font, string.sub(str, i, i)) > 0
        byF[c] = v
    end
    return v
end

-- SF.zedFont is the face a string is tested against first. With ZeD's atlases on the roles it is the body
-- atlas (the five share one set of letters); while the game's faces stand in it is the stand-in, and SF.home
-- holds the game's Small, Medium and Large, the fonts the roles then draw in (a language's three share one
-- set of letters too).
local function sfSetup()
    SF.ready = true
    SF.fonts, SF.has, SF.cur, SF.old, SF.n, SF.met, SF.home = {}, {}, {}, {}, 0, {}, {}
    SF.zedFont = nil
    if not UIFont then return end
    local body = ZeD.Font and ZeD.Font.sdf and ZeD.Font.sdf.body
    if X.fallback then
        SF.zedFont = body and body.font or nil
        for _, name in ipairs(GAME_SLOTS) do
            local f = UIFont[name]
            if f then SF.home[f] = true end
        end
    else
        SF.zedFont = body and (body.slot or body.font) or nil
    end
    local tm = X.realTM()
    local taken = {}
    for _, e in ipairs(SCRIPT_SLOTS) do
        local f = UIFont[e.name]
        -- (the slot must hold the face: a language's own list can put something else there)
        if f and not taken[e.name] and tm:MeasureStringX(f, string.char(e.probe)) > 0 then
            taken[e.name] = true
            SF.fonts[#SF.fonts + 1] = { font = f, em = e.em, base = e.base, own = e.own }
        end
    end
end
X._scriptReset = function() SF.ready = false end
-- (the faces' table, read by the lean text draw's fast path in Overrides/TextScale.lua: SF.cur[str] == false is a
-- string kept as drawn in its own face. Speed audit, Nov 20 2026.)
X._SF = SF
-- true once the faces have been looked up (not before the fonts have loaded)
local function sfReady()
    if SF.ready then return true end
    if not X._fontsSettled then return false end
    sfSetup()
    return true
end

-- A face's letter size and baseline in screen px at zoom 1, for setting one face's letters on another's
-- while the game's faces stand in. em: the advance of a full-width letter, which is an em in the game's
-- Noto faces and in Noto Sans SC alike, so the two draw their letters the same size; a face with none (Thai,
-- the Dyslexic font) is read off its capital H instead. base: the foot of H (the game's faces have no
-- padding round a letter). Noto Sans SC's own numbers are known from its bake. Kept per face until the faces
-- are looked up again.
local FULL_WIDTH = { 0x4E2D, 0xAC00, 0x3042 }   -- a Chinese, a Korean and a Japanese letter
local function sfMetrics(font, e)
    local m = SF.met[font]
    if m then return m end
    if e and e.own then
        m = { em = e.em, base = e.base }
    else
        local tm = X.realTM()
        local em, top, ink = 0, 0, 0
        for _, cp in ipairs(FULL_WIDTH) do
            local one = string.char(cp)
            local w1 = tm:MeasureStringX(font, one)
            if w1 > 0 then
                em = tm:MeasureStringX(font, one .. one) - w1   -- (the second letter adds its advance)
                break
            end
        end
        -- The game's Java side can throw; pcall turns a crash into a nil we can test.
        pcall(function() top, ink = tm:MeasureStringYOffset(font, "H"), tm:MeasureStringYReal(font, "H") end)
        if type(top) ~= "number" then top = 0 end
        if type(ink) ~= "number" then ink = 0 end
        if em <= 0 then em = (ink > 0) and (ink / 0.72) or 16 end   -- (a capital is about 0.72 em)
        local base = top + ink
        if base <= 0 then base = em * 1.16 end
        m = { em = em, base = base }
    end
    SF.met[font] = m
    return m
end

--- `str` cut at each line break: a list of its lines (an empty line is ""). A string drawn in a swapped face draws
--- one line at a time, because the engine's zoomed draw steps down by the face's own unzoomed line height.
function X.lines(str)
    local out, i = {}, 1
    while true do
        local j = string.find(str, "\n", i, true)
        if not j then
            out[#out + 1] = string.sub(str, i)
            return out
        end
        out[#out + 1] = string.sub(str, i, j - 1)
        i = j + 1
    end
end

-- Punctuation and symbols past ASCII: Latin-1's, General Punctuation (quote marks, the ellipsis, U+2027),
-- CJK punctuation and the full-width forms' punctuation. Everything else past ASCII counts as a letter.
local function sfPunct(c)
    return (c >= 0xA0 and c <= 0xBF) or c == 0xD7 or c == 0xF7 or (c >= 0x2000 and c <= 0x206F)
        or (c >= 0x3000 and c <= 0x303F) or (c >= 0xFF01 and c <= 0xFF0F) or (c >= 0xFF1A and c <= 0xFF20)
        or (c >= 0xFF3B and c <= 0xFF40) or (c >= 0xFF5B and c <= 0xFF65)
end

-- Which face draws `str`: false for the face it is in (SF.zedFont), or the entry of the face with more of its
-- letters. Letters count first and punctuation only breaks a tie. A line whose letters are all there but a quote
-- mark is missing moves only to ZeD's own Noto Sans SC (sharp at any size, and the Chinese UI's own letterforms)
-- and only when it has every letter: the game's Japanese face is a bitmap zoomed to the stand-in's size, soft and
-- in Japanese letterforms, a poor trade for a quote mark.
local function sfScan(str)
    local n = #str
    local zf = SF.zedFont
    local wide, miss, wideL, missL = 0, 0, 0, 0
    for i = 1, n do
        local c = string.byte(str, i)
        if c and c >= 128 then
            local letter = not sfPunct(c)
            wide = wide + 1
            if letter then wideL = wideL + 1 end
            if not sfHas(zf, c, str, i) then
                miss = miss + 1
                if letter then missL = missL + 1 end
            end
        end
    end
    if miss == 0 then return false end
    local best, bestL, bestN = false, wideL - missL, wide - miss
    for k = 1, #SF.fonts do
        local e = SF.fonts[k]
        if missL > 0 or e.own then
            local got, gotL = 0, 0
            for i = 1, n do
                local c = string.byte(str, i)
                if c and c >= 128 and sfHas(e.font, c, str, i) then
                    got = got + 1
                    if not sfPunct(c) then gotL = gotL + 1 end
                end
            end
            if gotL > bestL or (gotL == bestL and got > bestN) then best, bestL, bestN = e, gotL, got end
        end
    end
    return best
end

--- The face entry ({ font, em, base }) that draws `str` in place of ZeD's role fonts (or of the game's faces
--- standing in for them), or false.
function X.scriptFont(str)
    if not sfReady() then return false end
    if SF.zedFont == nil or #SF.fonts == 0 or type(str) ~= "string" then return false end
    local v = SF.cur[str]
    if v ~= nil then return v end
    v = SF.old[str]
    if v == nil then v = sfScan(str) end
    if SF.n >= SF_MAX then SF.old, SF.cur, SF.n = SF.cur, {}, 0 end
    SF.cur[str] = v
    SF.n = SF.n + 1
    return v
end

--- For a role font drawn at zoom z: the face, its zoom and the y shift that draw `str`, or nil
--- when the role font draws it itself. face: the role atlas's face px (64).
function X.scriptSwap(str, z, face)
    local e = X.scriptFont(str)
    if not e then return nil end
    local f = face or 64
    local zz = z * f / e.em
    return e.font, zz, z * f * ZED_BASE - e.base * zz
end

--- While the game's faces stand in (X.fallback): for text in `font`, one of the game's Small, Medium or
--- Large, at zoom z, the face, its zoom and the y shift that draw `str` with all its letters, or nil when
--- `font` draws them itself (or is another font). The swapped face draws its letters as large as the
--- stand-in's and on the same baseline.
function X.standInSwap(str, font, z)
    if not (X.fallback and font ~= nil and sfReady() and SF.home[font]) then return nil end
    local e = X.scriptFont(str)
    if not e then return nil end
    z = z or 1
    local a, b = sfMetrics(font), sfMetrics(e.font, e)
    local zz = z * a.em / b.em
    return e.font, zz, z * a.base - b.base * zz
end

--- Width in screen px of `str` in role font `font` at zoom z, in the face that draws it. While the game's faces
--- stand in, a string of several lines is as wide as its widest line, each line in the face that draws it (the
--- lines draw one at a time: Overrides/TextScale.lua).
function X.roleWidth(font, str, z)
    local sf, zz
    if X.fallback and string.find(str, "\n", 1, true) and X.standInSwap(str, font, z) then
        local w, lines = 0, X.lines(str)
        for k = 1, #lines do
            local lw = X.roleWidth(font, lines[k], z)
            if lw > w then w = lw end
        end
        return w
    end
    if X.fallback then
        sf, zz = X.standInSwap(str, font, z)
    elseif z ~= 1 then
        local T = ZeD.T
        sf, zz = X.scriptSwap(str, z, (T and T.fontFace and T.fontFace[font]) or 64)
    end
    if sf then return X.realTM():MeasureStringX(sf, str) * zz end
    return X.realTM():MeasureStringX(font, str) * z
end

-- ---------------------------------------------------------------------------
-- ZeD.TM — the text manager seen by ZeD code (ZeD files measure with ZeD.TM; one
-- that still calls getTextManager() gets the same proxy, since the global is
-- replaced at the bottom). Measurements of the role fonts are
-- multiplied by their zoom so layout math matches the zoomed draws; anything
-- else passes through to the engine's TextManager.
-- ---------------------------------------------------------------------------
ZeD.TM = ZeD.TM or {}
local TM = ZeD.TM
-- Widths and heights are kept, because every panel measures the same strings every frame,
-- each measure three Java calls. A kept value is exactly what the engine
-- answered for that font and string; the store starts over whenever an answer could differ: a
-- new token table (theme, accent, text size, UI scale, the role fonts moving to the game's own),
-- another root scale, another language, the game's font-size option, a resolution change. Nothing
-- is kept until the fonts have loaded. Two generations of MC_MAX strings: past that the older
-- half drops (a string still in use is carried over on its next measure).
local MC = { T = false, root = false, gen = false, fs = false, x = {}, xOld = {}, h = {}, n = 0 }
local MC_MAX = 3000
X._measureCache = MC
MC.epoch = 0
local function mcReset() MC.x, MC.xOld, MC.h, MC.n = {}, {}, {}, 0; MC.epoch = MC.epoch + 1 end
-- the font-size option, read once a frame (OnPreUIDraw) rather than on every measure
MC.fsNow = false
local function fontSizeOption() return getCore():getOptionFontSize() end
local function mcFrame()
    local ok, v = pcall(fontSizeOption)
    MC.fsNow = ok and v or false
end
local function mcOn()
    if not X._fontsSettled then return false end
    local T = ZeD.T
    if MC.T ~= T or MC.root ~= S._root or MC.gen ~= ZeD._trGen or MC.fs ~= MC.fsNow then
        MC.T, MC.root, MC.gen, MC.fs = T, S._root, ZeD._trGen, MC.fsNow
        mcReset()
    end
    return true
end
--- For caches built on measures (ZeD.Atoms.truncateText): a number that changes whenever the kept
--- measures start over, or nil while measures are not kept (the fonts still loading)
function X.measureEpoch()
    -- (mcOn's test inline first, as in MeasureStringX: every truncate asks this)
    if X._fontsSettled and MC.T == ZeD.T and MC.root == S._root and MC.gen == ZeD._trGen and MC.fs == MC.fsNow then
        return MC.epoch
    end
    if not mcOn() then return nil end
    return MC.epoch
end
--- For caches of words and their widths: measureEpoch, also changed by the test language
--- (ZeD.tr's stretched words); nil while measures are not kept
function X.wordsEpoch()
    local e = X.measureEpoch()
    if e == nil then return nil end
    local st = ZeD._trState
    return e * 2 + ((st and st.on) and 1 or 0)
end
if Events then
    if Events.OnPreUIDraw then Events.OnPreUIDraw.Add(mcFrame) end
    if Events.OnResolutionChange then Events.OnResolutionChange.Add(function() mcReset(); MC.T = false end) end
end
--- a string's width in screen px, zoomed for a role font; kept, as above
function TM:MeasureStringX(font, str)
    if str == nil then return 0 end   -- (as the game answers; "nil" was measured, so a mod's button with no title came out wide)
    if type(str) ~= "string" then str = tostring(str) end
    -- (a font drawn at a multiple of its size for now, X.withFontScale, is measured fresh and not kept)
    if font ~= nil and font == X._mulFont then return X.roleWidth(font, str, X.zoomOf(font)) end
    -- (mcOn's test inline: this runs a few hundred times a frame)
    if font == nil or not ((X._fontsSettled and MC.T == ZeD.T and MC.root == S._root and MC.gen == ZeD._trGen
                            and MC.fs == MC.fsNow) or mcOn()) then
        return X.roleWidth(font, str, X.zoomOf(font))
    end
    local byF = MC.x[font]
    if byF then
        local v = byF[str]
        if v then return v end
    else
        byF = {}
        MC.x[font] = byF
    end
    local old = MC.xOld[font]
    local v = old and old[str]
    if not v then v = X.roleWidth(font, str, X.zoomOf(font)) end
    if MC.n >= MC_MAX then
        MC.xOld, MC.x, MC.n = MC.x, {}, 0
        byF = {}
        MC.x[font] = byF
    end
    byF[str] = v
    MC.n = MC.n + 1
    return v
end
--- a string's height in screen px, zoomed for a role font (not kept)
function TM:MeasureStringY(font, str)
    if str == nil then return 0 end
    return X.realTM():MeasureStringY(font, tostring(str)) * X.zoomOf(font)
end
--- a font's line height in screen px, zoomed for a role font; kept, as above
function TM:getFontHeight(font)
    -- (as in MeasureStringX: a font at a multiple of its size for now is measured fresh and not kept)
    if font ~= nil and font == X._mulFont then return X.realTM():getFontHeight(font) * X.zoomOf(font) end
    -- (mcOn's test inline first, as in MeasureStringX)
    if font ~= nil and X._fontsSettled and MC.T == ZeD.T and MC.root == S._root and MC.gen == ZeD._trGen
       and MC.fs == MC.fsNow then
        local v = MC.h[font]
        if v then return v end
    end
    if font == nil or not mcOn() then
        return X.realTM():getFontHeight(font) * X.zoomOf(font)
    end
    local v = MC.h[font]
    if not v then
        v = X.realTM():getFontHeight(font) * X.zoomOf(font)
        MC.h[font] = v
    end
    return v
end
--- getFontFromEnum(font):getLineHeight() is how vanilla panels (ISRichTextPanel) size their lines:
--- for a zoomed font hand back a thin proxy whose getLineHeight is zoomed, everything else passes through.
function TM:getFontFromEnum(font)
    local real = X.realTM():getFontFromEnum(font)
    local z = X.zoomOf(font)
    if z == 1 or real == nil then return real end
    S._fontProxy = S._fontProxy or {}
    local c = S._fontProxy[font]
    if c and c.z == z and c.real == real then return c.proxy end
    local proxy = setmetatable({ getLineHeight = function() return real:getLineHeight() * z end },
        { __index = function(_, k) local v = real[k]; if type(v) == "function" then return function(_, ...) return v(real, ...) end end; return v end })
    S._fontProxy[font] = { z = z, real = real, proxy = proxy }
    return proxy
end
-- Java's String.split: pieces between each `sep` (plain), trailing empty pieces dropped.
local function javaSplit(str, sep)
    local out, i, n = {}, 1, #sep
    while true do
        local j = string.find(str, sep, i, true)
        if not j then out[#out + 1] = string.sub(str, i); break end
        out[#out + 1] = string.sub(str, i, j - 1)
        i = j + n
    end
    if #out == 1 then return out end   -- (no separator: the string itself, even "")
    while #out > 0 and out[#out] == "" do out[#out] = nil end
    return out
end
--- WrapText(font, str, w, maxLines, suffix): `str` broken into lines no wider than w (at spaces; a word too wide
--- for a line is cut into pieces ending "-"), cut to maxLines with `suffix` on the last when there are more.
--- The engine's own does the work, except while the game's faces stand in and `str` draws in a swapped face:
--- the engine would measure it in the stand-in, where a letter it lacks is 0 wide, and the line drawn in the
--- swapped face would run past w by an em per such letter. Then this port of the engine's WrapText (42.22)
--- measures through ZeD.TM, in the face each word draws in.
function TM:WrapText(font, str, w, maxLines, suffix)
    maxLines = maxLines or -1
    suffix = suffix or ""
    if not (X.fallback and type(str) == "string" and X.standInSwap(str, font, 1)) then
        local real = X.realTM()
        return real:WrapText(font, str, w, maxLines, suffix)
    end
    local out = {}
    local space = TM:MeasureStringX(font, " ")
    local paras = javaSplit((string.gsub(str, "\r\n", "\n")), "\n")
    for p = 1, #paras do
        local para = paras[p]
        if TM:MeasureStringX(font, para) <= w then
            out[#out + 1] = para
        else
            local words, cur, curW = javaSplit(para, " "), {}, 0
            for i = 1, #words do
                local word = words[i]
                local ww = TM:MeasureStringX(font, word)
                local t = curW + ww
                if t > w then
                    if #cur == 0 then
                        local per = math.max(math.floor(w / t * #word) - 1, 5)
                        local pieces = math.ceil(#word / per)
                        for j = 0, pieces - 2 do
                            out[#out + 1] = string.sub(word, j * per + 1, (j + 1) * per) .. "-"
                        end
                        local last = string.sub(word, (pieces - 1) * per + 1)
                        cur[1] = last
                        curW = TM:MeasureStringX(font, last) + space
                    else
                        out[#out + 1] = table.concat(cur, " ")
                        cur = { word }
                        curW = ww + space
                    end
                else
                    cur[#cur + 1] = word
                    curW = t + space
                end
                if i == #words then
                    out[#out + 1] = table.concat(cur, " ")
                    cur, curW = {}, 0
                end
            end
        end
    end
    if maxLines > 0 and #out > maxLines then
        local sw = TM:MeasureStringX(font, suffix)
        local last = out[maxLines]
        if w - TM:MeasureStringX(font, last) < sw then
            out[maxLines] = string.sub(last, 1, math.max(#last - #suffix, 0)) .. suffix
        else
            out[maxLines] = last .. suffix
        end
        for k = #out, maxLines + 1, -1 do out[k] = nil end
    end
    return table.concat(out, "\n")
end

-- Any other method: wrapped once and cached on TM (the TextManager is a singleton; the wrapper
-- re-fetches it per call so a Lua reload never holds a stale object). Plain values pass through.
setmetatable(TM, { __index = function(t, k)
    local tm = X.realTM(); local v = tm[k]
    if type(v) ~= "function" then return v end
    local wrapper = function(_, ...) local real = X.realTM(); return real[k](real, ...) end
    rawset(t, k, wrapper)
    return wrapper
end })
-- The global: vanilla panels that ZeD hands a role font (tooltip description, rich text) measure
-- through the proxy too, so their wrapping matches the zoomed draws. Vanilla fonts measure unchanged.
getTextManager = function() return TM end
print("[ZeD] Scale: text manager proxy installed (role fonts measure zoomed)")

-- Re-apply the theme (token table, font heights) when the root scale changes.
S._appliedRoot = S._appliedRoot or nil
-- Open windows keep their screen-px geometry, so after a root change every window that is
-- open is closed and reopened (it restores from design units). Two ticks apart so the close
-- settles first. Each window is closed and reopened on its own, so a lone Character or World
-- window comes back alone (the pair toggle would open or close the missing partner), and
-- neither needs the game running: a scale picked from the pause menu applies at once.
S._reopenAt = nil
S._reopenChar, S._reopenWorld = false, false
local function reopenWindowsIfOpen()
    local CW, WW = ZeD_CharacterWindow, ZeD_WorldWindow
    local charOpen  = (CW and CW.isOpen and CW.isOpen()) and true or false
    local worldOpen = (WW and WW.isOpen and WW.isOpen()) and true or false
    if not charOpen and not worldOpen then return end
    if charOpen and CW.toggle then pcall(CW.toggle, 0) end    -- close (saves the geometry at the old scale)
    if worldOpen and WW.close then pcall(WW.close) end
    S._reopenChar, S._reopenWorld = charOpen, worldOpen
    S._reopenAt = 3
end
local function reopenWindowsClosed()
    local p = getSpecificPlayer and getSpecificPlayer(0)
    if not p or p:isDead() then return end       -- a dead character's windows wait for the next one
    local CW, WW = ZeD_CharacterWindow, ZeD_WorldWindow
    if S._reopenChar and CW and CW.toggle and CW.isOpen and not CW.isOpen() then pcall(CW.toggle, 0) end
    if S._reopenWorld and WW and WW.open then pcall(WW.open, 0) end
    S._reopenChar, S._reopenWorld = false, false
end
local function rootChanged()
    if S._appliedRoot ~= nil and S._root ~= nil and math.abs(S._appliedRoot - S._root) > 0.001 and ZeD.applyTheme and not S._reapplying then
        S._reapplying = true
        pcall(reopenWindowsIfOpen)   -- close FIRST: the close path persists geometry divided by the current (old) scale
        pcall(ZeD.applyTheme)
        if ZeD.PxIcon and ZeD.PxIcon.warmNow then pcall(ZeD.PxIcon.warmNow) end   -- ask for the strip's icons at the new size (QA B8-2)
        S._reapplying = false
    end
end
-- (beast W36) the re-theme for a new root, run at once by Settings.applyScale and the resolution hook: OnTick
-- does not fire while the game is paused. The windows' reopen countdown (S._reopenAt) runs on OnTick and, while
-- no tick comes, on the UI draw (QA B6-6), so windows shut by a scale change while paused come back at once.
S.applyRootNow = rootChanged
-- one step of the reopen countdown; at 0 the windows that were shut open again (QA B6-6)
function S.stepReopen()
    S._reopenAt = S._reopenAt - 1
    if S._reopenAt <= 0 then S._reopenAt = nil; pcall(reopenWindowsClosed) end
end
-- The role-font check runs again until the fonts have loaded; if the answer changes, the theme
-- is re-applied so the roles move to (or off) the game's fonts.
local function fontsSettle()
    if X.noFonts or X._fontsSettled or not (ZeD.T and ZeD.applyTheme) or S._reapplying then return end
    local was = X.fallback
    X.checkRoleFonts()
    if X.fallback ~= was then
        S._reapplying = true
        pcall(ZeD.applyTheme)
        S._reapplying = false
    end
end
if Events and Events.OnTick then
    Events.OnTick.Add(function()
        if S._tick == 0 then rootChanged(); fontsSettle() end
        S._tickSeen = true   -- (the UI draw below leaves the countdown to the tick) (QA B6-6)
        if S._reopenAt then S.stepReopen() end
    end)
end
-- (QA B6-6) paused by the speed control, no tick comes but the UI still draws, and the windows are on screen: a
-- scale picked on the Select wheel, or a window resize on Auto, shut both and they stayed gone until the game ran.
-- A UI frame with no tick since the last one steps the countdown instead. Not under the game's pause menu: the
-- windows are hidden there, and they come back with the first tick after it, as before.
if Events and Events.OnPreUIDraw then
    Events.OnPreUIDraw.Add(function()
        if S._tickSeen then S._tickSeen = false; return end
        if not S._reopenAt then return end
        local ms = MainScreen and MainScreen.instance
        if ms and ms.isVisible and ms:isVisible() then return end   -- (the pause menu is up)
        S.stepReopen()
    end)
end

return S
