-- ZeD-UI/42/media/lua/client/ZeD/ObjectCardDishwasher.lua
-- ============================================================================
-- OBJECT CARD: DISHWASHER
-- Client; one card kind for ZeD.ObjectCards (ObjectCards.lua draws the frame,
-- this def fills it). The Dishes mod runs the game's two home dishwashers
-- (the ValuTech and the Premium Technologies, appliances_cooking_01_72..79);
-- each shows its own front panel in pixel art in the full card, as the
-- laundry machines do (ZeDUI/tools/physpx d_dishwasher.py, data in
-- DishwasherPx.lua, joined to PhysPx.lua, drawn by the shared plate template
-- ZeD_Plate.lua; the face is picked by Dishes.Dishwasher.kind through
-- PhysPx.dishwasher.kinds, at the width that fills the card). Without Dishes
-- there is no dishwasher and no card. The face replaces the picture, never
-- the rules: every press is Dishes' own timed action with Dishes' own checks
-- (its loot window handlers DishesDishwasherToggle / DishesDishwasherMode):
--   start      ISDishwasherToggle after luautils.walkAdj: starts the cycle
--              set, or stops a running one; needs power, dishes inside and,
--              for a cycle that washes, water
--   mode_full  ISDishwasherToggle with the cycle (full, wash, dry) when it
--   mode_wash  is not already set; needs power, and only while it is stopped
--   mode_dry
--   door       its contents in the Loot pane (ZeD_WorldWindow.selectContainer);
--              Dishes keeps the door shut while it runs
-- Live on the face, all from Dishes.Dishwasher.state: the run lamp (green) or
-- no power (red), the lit cycle key, the phase lamps (WASH, RINSE, DRY: Dishes
-- steps them by the game clock), FILL with no water, the water meter, the
-- cycle dial (ValuTech) or the time left in teal figures (Premium
-- Technologies). Under the face: the water and what is inside. The band at the
-- foot says what stops it running (no power, no water, nothing in it).
-- Where it opens: the World window's container buttons (ContainerControls:
-- one button in place of Dishes' two while DW.useFace says so). DW.useFace is
-- the one switch between the face and Dishes' plain buttons.
-- The Simple form (ZeD setup's Devices row; ZeD.ObjectCardPlain in
-- ObjectCardPower.lua): the cycle phase and the time left in large type over
-- the cycle as a segmented bar; then START as a switch, the cycle keys, the
-- water and what is inside with the door's Open key, each the face's own zone
-- (dwf:start, dwf:mode_full, dwf:mode_wash, dwf:mode_dry, dwf:door) with the
-- face's run and help.
-- ============================================================================

require "ZeD/ObjectCards"
require "ZeD/ZeD_PixelParts"
require "ZeD/ZeD_Plate"
require "ZeD/PhysPx"
require "ZeD/DishwasherPx"
require "ZeD/ObjectCardPower"   -- (the plain card's parts: ZeD.ObjectCardPlain)

local OC = ZeD.ObjectCards
local P = ZeD.Px
local PL = ZeD.Plate
local UI = OC.ui
local call = OC.call

ZeD.ObjectCardDishwasher = ZeD.ObjectCardDishwasher or {}
local DW = ZeD.ObjectCardDishwasher

local PHASES = { "phWash", "phRinse", "phDry" }
local PHASE_KEY = { phWash = "UI_ZeD_PlainCard_Wash", phRinse = "UI_ZeD_PlainCard_Rinse", phDry = "UI_ZeD_PlainCard_Dry" }
local MODE_OF = { mode_full = "full", mode_wash = "wash", mode_dry = "dry" }
local MODE_HELP = { full = "UI_ZeD_Dishwasher_HelpFull", wash = "UI_ZeD_Dishwasher_HelpWash", dry = "UI_ZeD_Dishwasher_HelpDry" }
-- the Simple form's cycle keys: face control, Dishes' cycle, the word
local PLAIN_MODES = { { "mode_full", "full", "UI_ZeD_Dishwasher_Full" }, { "mode_wash", "wash", "UI_ZeD_PlainCard_Wash" },
    { "mode_dry", "dry", "UI_ZeD_PlainCard_Dry" } }

--- Dishes' dishwasher, or nil when Dishes is not loaded.
function DW.api()
    local D = Dishes
    local A = D and D.Dishwasher
    if A and A.kind and A.state then return A end
    return nil
end

--- The plate id for this object ("dw_valutech", "dw_premium"), or nil when it is not a dishwasher Dishes runs.
function DW.plateId(obj)
    local A = DW.api()
    if not (A and obj) then return nil end
    local ok, kind = pcall(A.kind, obj)
    if not (ok and kind) then return nil end
    if ZeD.DishwasherPx and ZeD.DishwasherPx.merge then ZeD.DishwasherPx.merge() end
    local X = ZeD.PhysPx
    local kinds = X and X.dishwasher and X.dishwasher.kinds
    return kinds and kinds[kind] or nil
end

--- Faces or plain buttons: true shows the machine's face card in place of Dishes' two buttons; false leaves
--- them exactly as Dishes made them. The one switch: a setting goes here.
function DW.useFace(obj)
    local pid = DW.plateId(obj)
    return pid ~= nil and ZeD.PhysPx.plates[pid] ~= nil
end

-- the machine's name with its make, as Dishes writes it ("ValuTech Dishwasher"), else its container's title
local function nameOf(obj)
    local A = DW.api()
    local ok, n = false, nil
    if A and A.title then ok, n = pcall(A.title, obj) end
    if ok and n and n ~= "" then return n end
    local c = call(obj, "getContainer")
    local ty = c and call(c, "getType")
    local title = ty and getTextOrNull and getTextOrNull("IGUI_ContainerTitle_" .. tostring(ty))
    return title or call(obj, "getName") or "?"
end

local def = { id = "dishwasher" }

function def.resolve(player, obj)
    local pid = DW.plateId(obj)
    if not pid then return nil end
    local sq = obj:getSquare()
    if not sq then return nil end
    return { obj = obj, sq = sq, pid = pid, key = OC.keyOf(sq, "dishwasher") }
end

function def.valid(t)
    return t.obj ~= nil and t.obj:getSquare() ~= nil and t.obj:getObjectIndex() ~= -1
end

def.browseLater = true   -- (OC.browseStart: one list, one walk of the squares)
function def.nearby(player)
    local list = {}
    if not DW.api() then return list end
    OC.eachSquare(player, OC.LEASH, function(sq)
        local objs = sq:getObjects()
        for i = 0, objs:size() - 1 do
            local o = objs:get(i)
            if DW.plateId(o) then
                local t = def.resolve(player, o)
                if t then list[#list + 1] = t end
            end
        end
    end)
    return OC.sortTargets(list)
end

-- Dishes' timed action, after the walk (its loot window handlers' perform): mode nil starts or stops it
local function act(p, t, mode)
    local o = t.obj
    if not (ISDishwasherToggle and o:getSquare() and luautils.walkAdj(p, o:getSquare())) then return end
    ISTimedActionQueue.add(ISDishwasherToggle:new(p, o, mode))
end

local function toggle(p, t) act(p, t, nil) end

-- its contents in the Loot pane (the container the World window already lists)
local function openDoor(p, t)
    local c = call(t.obj, "getContainer")
    if c and ZeD_WorldWindow and ZeD_WorldWindow.selectContainer then ZeD_WorldWindow.selectContainer(c, 120, p:getPlayerNum()) end
end

-- Dishes' readings, each guarded: a broken read leaves the machine looking off, never the card in pieces
local OFF = { power = false, noPower = true, running = false, water = 0, mode = "full" }

function def.refresh(t, player)
    local o = t.obj
    local A = DW.api()
    local d = {}
    local ok, s = false, nil
    if A then ok, s = pcall(A.state, o) end
    d.s = (ok and type(s) == "table") and s or OFF
    d.on = d.s.running == true
    d.powered = d.s.power == true
    d.mode = d.s.mode or "full"
    -- why it cannot start (Dishes' rule): "power", "water", "empty" or nil
    d.why = nil
    if A and A.cannotStart then
        local okW, why = pcall(A.cannotStart, o)
        if okW then d.why = why end
    end
    -- the water: on the mains (Dishes reports a large number), from a plumbed barrel or tank, or none
    d.mains, d.fluid = false, 0
    if A and A.water then
        local okF, wv = pcall(A.water, o)
        if okF and type(wv) == "number" then
            if wv >= 10000 then d.mains = true else d.fluid = wv end
        end
    end
    local c = o:getContainer()
    local items = c and c:getItems()
    d.n = items and items:size() or 0
    d.name = nameOf(o)
    t.d = d
    t.verbs = {}   -- (the face is the control surface: no verb row under the header)
end

function def.title(t) return t.d and t.d.name or nameOf(t.obj) end
function def.icon(t) return OC.spriteIcon(t.obj) end
function def.pill(t)
    local T = ZeD.T
    if t.d and t.d.on then return ZeD.tr("UI_ZeD_Power_PillRunning"), T.positive end
    return ZeD.tr("UI_Off"), T.textDim
end
--- The controller lands on START.
function def.openFocus(t) return "dwf:start" end

--- What keeps it from running (the band shows only then): no power and no water in vanilla's words, an empty
--- machine in ours.
function def.status(t)
    local T = ZeD.T
    local d = t.d
    if not d then return nil end
    if not d.powered then return { text = ZeD.trBare("IGUI_RadioRequiresPowerNearby"), c = T.warning } end
    if d.on then return nil end
    if d.why == "water" then return { text = ZeD.trBare("IGUI_RequiresWaterSupply"), c = T.warning } end
    if d.why == "empty" then return { text = ZeD.tr("UI_ZeD_Dishwasher_Empty"), c = T.warning } end
    return nil
end

--- The card closed with the controller on it: back to the button that opened it
--- (GAMEPAD_SPEC focus rule 7: after an action, focus returns to the start).
function def.onClose(t, card)
    local b = t.back
    t.back = nil
    local F = ZeD.Input and ZeD.Input.Focus
    if not (b and card and card._fid and F and F.focusSoon) then return end
    F.focusSoon(b.win, b.zone, function(e)
        return e.id == b.id and not (ZeD_WorldWindow.getObjectCard and ZeD_WorldWindow.getObjectCard(card.playerNum))
    end, 1)
end

-- what the face's live parts read: Dishes' state as it is, and `powered` for the hits' needs
local function plateState(t, d)
    local st = {}
    for k, v in pairs(d.s) do st[k] = v end
    for _, k in ipairs(PHASES) do st[k] = st[k] == true end
    st.power = d.powered
    st.powered = d.powered
    st.running = d.on
    st.noPower = not d.powered
    st.water = st.water or 0
    st.cycleF = st.cycleF or 0
    st.cycleText = st.cycleText or ""
    return st
end
DW.plateState = plateState

local function plateTex(name) return P.tex(ZeD.PhysPx.texdir .. name .. ".png") end

-- each control: what it does now (nil = not now) and its help line
local function control(t, d, id)
    if id == "start" then
        if not d.powered then return nil, ZeD.tr("UI_ZeD_Laundry_HelpNoPower") end
        if d.on then return toggle, ZeD.tr("UI_ZeD_Dishwasher_HelpStop") end
        if d.why == "water" then return nil, ZeD.tr("UI_ZeD_Dishwasher_HelpNoWater") end
        if d.why == "empty" then return nil, ZeD.tr("UI_ZeD_Dishwasher_HelpEmpty") end
        return toggle, ZeD.tr("UI_ZeD_Dishwasher_HelpStart")
    elseif MODE_OF[id] then
        local mode = MODE_OF[id]
        local help = ZeD.tr(MODE_HELP[mode])
        if not d.powered then return nil, ZeD.tr("UI_ZeD_Laundry_HelpNoPower") end
        if d.on then return nil, ZeD.tr("UI_ZeD_Dishwasher_HelpSetStopped") end
        if mode == d.mode then return nil, help end
        return function(p, tt) act(p, tt, mode) end, help
    elseif id == "door" then
        return openDoor, ZeD.tr(d.on and "UI_ZeD_Dishwasher_HelpDoorShut" or "UI_ZeD_Laundry_HelpDoor")
    end
    return nil, nil
end

-- the water and what is inside, as words
local function waterText(d)
    if d.mains then return ZeD.tr("UI_ZeD_Laundry_WaterPiped") end
    if d.fluid > 0 then return ZeD.tr("UI_ZeD_Laundry_WaterL", string.format("%.1f", d.fluid)) end
    return ZeD.tr("IGUI_None")
end

local function insideText(d)
    if d.n == 0 then return ZeD.tr("IGUI_None") end
    return ZeD.tr(d.n == 1 and "UI_ZeD_Laundry_ItemsOne" or "UI_ZeD_Laundry_ItemsMany", d.n)
end

-- ---------------------------------------------------------------------------
-- the kitchen either side of the face (director, Nov 15 2026: the picture fills the card, no empty card beside
-- it). The face keeps the machine's own shape, so the room left over either side is base cabinets under a
-- countertop, drawn to whatever width is left at the face's zoom: honey oak beside the home machines. Their rows
-- line up with the face: the drawers with its control panel, the toe kick with its kick plate. Beside the
-- industrial one, a restaurant's wall instead (director, Nov 15: no cabinets, the white square tile of the day,
-- 4 1/4 inch, not subway): tileWall.
-- ---------------------------------------------------------------------------
local CAB = {
    oak = { top = "#d6cbb0", topHi = "#ebe2cb", topLo = "#9f927a", frame = "#a46f38", hi = "#c08a4e", lo = "#7a4e24",
            line = "#4a2e16", grain = "#93602f", panel = "#b07940", metal = "#cfa846", metalLo = "#6f5418", kick = "#2a221c" },
}
local function cabC(C, key) return P.color(C[key]) end
-- a small repeatable number stream (kept under 2^31: Kahlua's % breaks past it)
local function rng(seed)
    local s = (seed % 65521) + 1
    return function(n) s = (s * 75 + 74) % 65537; return s % n end
end
-- a raised panel: dark line round it, light top and left, dark bottom and right, a few grain streaks
local function cabPanel(cv, x, y, w, h, C, across, r)
    if w < 3 or h < 3 then return end
    P.rect(cv, x - 1, y - 1, w + 2, h + 2, cabC(C, "line"), 0.55)
    P.rect(cv, x, y, w, h, cabC(C, "panel"))
    local g = cabC(C, "grain")
    if across then
        for i = 1, math.max(1, math.floor(h / 6)) do
            local gx = x + 2 + r(math.max(1, math.floor(w / 3)))
            P.rect(cv, gx, y + 2 + r(math.max(1, h - 4)), math.max(2, math.floor(w / 3) + r(math.max(1, math.floor(w / 2)))), 1, g)
        end
    else
        for i = 1, math.max(1, math.floor(w / 6)) do
            local gy = y + 2 + r(math.max(1, math.floor(h / 3)))
            P.rect(cv, x + 2 + r(math.max(1, w - 4)), gy, 1, math.max(3, math.floor(h / 3) + r(math.max(1, math.floor(h / 2)))), g)
        end
    end
    P.rect(cv, x, y, w, 1, cabC(C, "hi"))
    P.rect(cv, x, y, 1, h, cabC(C, "hi"))
    P.rect(cv, x, y + h - 1, w, 1, cabC(C, "lo"))
    P.rect(cv, x + w - 1, y, 1, h, cabC(C, "lo"))
end
-- one cabinet: drawer over door; knobAt = 1 puts the door's knob at its right, -1 at its left
local function cabUnit(cv, ux, uw, H, C, knobAt, r)
    local drawerBot = math.floor(H * 0.235 + 0.5)
    local kickTop = math.floor(H * 0.954 + 0.5)
    P.rect(cv, ux, 6, uw, kickTop - 6, cabC(C, "frame"))
    P.rect(cv, ux, 6, 1, kickTop - 6, cabC(C, "line"), 0.6)
    P.rect(cv, ux + uw - 1, 6, 1, kickTop - 6, cabC(C, "line"), 0.6)
    if uw >= 16 then
        -- the drawer and its pull
        local dx, dw = ux + 4, uw - 8
        cabPanel(cv, dx, 10, dw, drawerBot - 12, C, true, r)
        local pw = math.max(6, math.min(18, math.floor(dw / 3)))
        local py = 10 + math.floor((drawerBot - 12) / 2) - 1
        P.rect(cv, dx + math.floor((dw - pw) / 2), py, pw, 2, cabC(C, "metal"))
        P.rect(cv, dx + math.floor((dw - pw) / 2), py + 2, pw, 1, cabC(C, "metalLo"))
        -- the door: its frame, the raised field inside it and the knob
        local ty, th = drawerBot + 4, kickTop - drawerBot - 9
        cabPanel(cv, dx, ty, dw, th, C, false, r)
        if dw > 22 and th > 30 then
            local m = math.max(4, math.floor(dw / 8))
            P.rect(cv, dx + m - 1, ty + m - 1, dw - m * 2 + 2, th - m * 2 + 2, cabC(C, "lo"))
            P.rect(cv, dx + m, ty + m, dw - m * 2, th - m * 2, cabC(C, "hi"))
            cabPanel(cv, dx + m + 1, ty + m + 1, dw - m * 2 - 2, th - m * 2 - 2, C, false, r)
        end
        local kx = knobAt > 0 and (dx + dw - 6) or (dx + 3)
        P.rect(cv, kx, ty + 6, 3, 3, cabC(C, "metal"))
        P.rect(cv, kx, ty + 9, 3, 1, cabC(C, "metalLo"))
    end
    -- the toe kick, set back
    P.rect(cv, ux, kickTop, uw, H - kickTop, cabC(C, "kick"))
    P.rect(cv, ux, kickTop, uw, 1, cabC(C, "line"))
end
-- one side: the countertop edge over cabinets about 100 art px each, from art x0 for aw; inward = the side the
-- machine is on (1 = right), so the knobs sit by the machine
local function cabSide(cv, x0, aw, H, inward, seed)
    if aw <= 0 then return end
    local C, r = CAB.oak, rng(seed)
    local n = math.max(1, math.floor(aw / 100 + 0.5))
    local ux = x0
    for i = 1, n do
        local uw = (i == n) and (x0 + aw - ux) or math.floor(aw / n)
        cabUnit(cv, ux, uw, H, C, inward, r)
        ux = ux + uw
    end
    -- the countertop's edge, a shadow under it
    P.rect(cv, x0, 0, aw, 5, cabC(C, "top"))
    P.rect(cv, x0, 0, aw, 1, cabC(C, "topHi"))
    P.rect(cv, x0, 4, aw, 1, cabC(C, "topLo"))
    P.rect(cv, x0, 5, aw, 1, cabC(C, "line"), 0.5)
end
-- a column of screen pixels narrower than one art pixel at the card's edge, in the cabinets' colours
local function cabSliver(card, sx, sw, y, k, H, C)
    if sw <= 0 then return end
    local function band(y0, y1, key) local c = cabC(C, key); card:drawRect(sx, y + y0 * k, sw, (y1 - y0) * k, 1, c.r, c.g, c.b) end
    local kickTop = math.floor(H * 0.954 + 0.5)
    band(0, 5, "top"); band(5, kickTop, "frame"); band(kickTop, H, "kick")
end
-- the wall tile: white glaze and grey grout as printed, shown at the paper tone (ZeD.PAPER_TONE, the level the
-- director set for every big light surface: no large bright white beside a dark game); a tile about 28 art px
-- square (4 1/4 inch beside the machine's 24 inch front), rows from the face's foot and columns from its edges
local TILE_PRINTED = { size = 28, face = "#edefea", hi = "#f7f9f5", lo = "#d1d4cf", grout = "#9ea3a0", speck = "#e0e3de" }
local TILE = nil
local function tileColors()
    if TILE then return TILE end
    TILE = { size = TILE_PRINTED.size }
    for k, v in pairs(TILE_PRINTED) do
        if k ~= "size" then TILE[k] = ZeD.paperTone and ZeD.paperTone(P.color(v)) or P.color(v) end
    end
    return TILE
end
local function tileClip(cv, x, y, w, h, hex, x0, x1, H)
    local a, b = math.max(x, x0), math.min(x + w, x1)
    local c, d = math.max(y, 0), math.min(y + h, H)
    if b > a and d > c then P.rect(cv, a, c, b - a, d - c, P.color(hex)) end   -- (hex: a colour table)
end
-- one side of tiled wall from art x0 for aw; edge = the art x the columns start from (the face's edge). A tile sits
-- inside its grout: glaze, light top and left, shaded bottom and right, a speck or two. Drawn as lines the whole wall
-- long, not tile by tile (five rects each): the glaze, every light line, every shaded one over them, the grout over
-- both, then the specks, which gives the same pixels (QA's hunt c14-S3, Dec 22 2026)
local function tileSide(cv, x0, aw, H, edge, seed)
    if aw <= 0 then return end
    local TILE = tileColors()
    local x1, s, r = x0 + aw, TILE.size, rng(seed)
    tileClip(cv, x0, 0, aw, H, TILE.face, x0, x1, H)
    local c0 = math.floor((x0 - edge) / s) - 1
    local c1 = math.floor((x1 - edge) / s) + 1
    local rows = math.floor(H / s) + 2
    local function lines(off, color)
        for row = 0, rows do tileClip(cv, x0, H - (row + 1) * s + off, aw, 1, color, x0, x1, H) end
        for col = c0, c1 do tileClip(cv, edge + col * s + off, 0, 1, H, color, x0, x1, H) end
    end
    lines(1, TILE.hi)
    lines(s - 1, TILE.lo)
    lines(0, TILE.grout)
    for row = 0, rows do
        local ty = H - (row + 1) * s
        for col = c0, c1 do
            local tx = edge + col * s
            for _ = 1, r(3) do tileClip(cv, tx + 3 + r(s - 6), ty + 3 + r(s - 6), 1, 1, TILE.speck, x0, x1, H) end
        end
    end
end
local function tileSliver(card, sx, sw, y, k, H)
    if sw <= 0 then return end
    local c = tileColors().face
    card:drawRect(sx, y, sw, H * k, 1, c.r, c.g, c.b)
end
--- The industrial machine's wall, the card's width across and behind the face (it shows round the machine's edges
--- and between its legs), as drawCabinets.
local KEPT = {}   -- (OC.keptArt: the wall and the cabinets, worked out once for each size)
local function tileWall(card, x, y, w, px0, des, k)
    local H = des.h
    local lg = px0 - x
    local la = math.floor(lg / k)
    local rx = px0 + des.w * k
    local rg = x + w - rx
    local ra = math.floor(rg / k)
    OC.drawArt(card, OC.keptArt(KEPT, tileSide, -la, la + des.w + ra, H, 0, 7), px0, y, k)
    tileSliver(card, x, lg - la * k, y, k, H)
    tileSliver(card, rx + ra * k, rg - ra * k, y, k, H)
end

--- The cabinets either side of a face drawn at screen x px0 (art 0) and zoom k, filling x .. x + w (the industrial
--- machine: its tiled wall).
local function drawCabinets(card, x, y, w, px0, des, k, faceId)
    if P.baseId(faceId) == "dw_industrial" then return tileWall(card, x, y, w, px0, des, k) end
    local C = CAB.oak
    local H = des.h
    local lg = px0 - x
    local la = math.floor(lg / k)
    OC.drawArt(card, OC.keptArt(KEPT, cabSide, -la, la, H, 1, 7), px0, y, k)
    cabSliver(card, x, lg - la * k, y, k, H, C)
    local rx = px0 + des.w * k
    local rg = x + w - rx
    local ra = math.floor(rg / k)
    OC.drawArt(card, OC.keptArt(KEPT, cabSide, des.w, ra, H, -1, 13), px0, y, k)
    cabSliver(card, rx + ra * k, rg - ra * k, y, k, H, C)
end

-- the face (whole zoom, centred), its controls as zones, and the lines under it
local function drawFace(card, x, y, w, t)
    local T = ZeD.T
    local d = t.d
    local X = ZeD.PhysPx
    if not (X and X.plates[t.pid]) then return 0 end
    -- the width that fills the card, else the narrow face where the main face at the whole zoom does not fit it
    -- (the card's plate room, the same with or without its scrollbar)
    local room = card._plateRoom or w
    local des, faceId = P.pick(t.pid, room)
    if not des then return 0 end
    t._face, t._k = faceId, nil   -- (the face drawn and its zoom, for the QA bridge)
    local Sc = ZeD.Scale
    local k = P.kFit((Sc and Sc.root and Sc.root()) or 1, des.w, room)   -- whole zoom, inside the card
    t._k = k
    local px0 = x + PL.centre(w, des.w, k)
    local cv = P.canvas(card, px0, y, k)
    drawCabinets(card, x, y, w, px0, des, k, faceId)
    local st = plateState(t, d)
    t._st = st
    PL.draw(cv, des, st, { tex = plateTex, now = getTimestampMs() })
    for _, c in ipairs(PL.controls(des, st)) do
        local fid = "dwf:" .. c.id
        local fn, help = control(t, d, c.id)
        -- every control a key: the pointer's wash while it can act, the controller's mark always
        if fn and UI.hovered(card, fid) then PL.hoverKey(cv, c) end
        local fm = card:focusOf(fid)
        if fm then PL.markKey(card, c, px0, y, k, fm) end
        card:zone({ fid = fid, x = px0 + c.x * k, y = y + c.y * k, w = c.w * k, h = c.h * k, body = true,
            primary = (c.id == "start") or nil, help = help,
            run = fn and function(cc, p) fn(p, t) end or nil })
    end
    local h = des.h * k + T.px(6)
    h = h + UI.pairWide(card, x, y + h, w, ZeD.tr("UI_ZeD_Laundry_Water"), waterText(d))
    h = h + UI.pairWide(card, x, y + h, w, ZeD.tr("UI_ZeD_Laundry_Inside"), insideText(d))
    return h
end

-- a face control as a plain control's zone: the face's run (nil = not now) and help, by its id
local function plainRun(t, d, id)
    local fn, help = control(t, d, id)
    return fn and function(cc, p) fn(p, t) end or nil, help
end

-- The Simple form: the cycle phase and the time left in large type over the cycle as a bar; then START (the run
-- lamp, NO POWER), the cycle keys (the lit one), the water (the meter, FILL), what is inside and the door. Same
-- zones as the face, so the mouse, the controller and the opening focus are unchanged.
local function drawPlain(card, x, y, w, t)
    local T = ZeD.T
    local d = t.d
    local OP = ZeD.ObjectCardPlain
    t._face, t._k = "plain", nil   -- (for the QA bridge)
    local st = plateState(t, d)
    t._st = st
    local phase = nil
    for _, k in ipairs(PHASES) do if st[k] then phase = k end end
    local y0 = y
    y = y + OP.readout(card, x, y, w, {
        cols = { { label = ZeD.tr("UI_ZeD_PlainCard_Cycle"), live = d.on,
                   big = phase and ZeD.tr(PHASE_KEY[phase]) or ZeD.tr("UI_ZeD_Plain_Stopped") },
                 { label = ZeD.tr("UI_ZeD_Dishwasher_Left"), live = d.on,
                   big = (d.powered and st.cycleText ~= "") and st.cycleText or "--" } },
        bar = st.cycleF or 0, barLabel = ZeD.tr("UI_ZeD_PlainCard_Cycle"),
    })
    local run, help = plainRun(t, d, "start")
    local pw, pdot = ZeD.tr("UI_Off"), nil
    if d.on then pw, pdot = ZeD.tr("UI_ZeD_Power_PillRunning"), T.positive
    elseif not d.powered then pw, pdot = ZeD.tr("UI_ZeD_Plain_NoPower"), T.warning end
    y = y + OP.row(card, x, y, w, { label = ZeD.tr("UI_ZeD_Dishwasher_Start"), value = pw, dot = pdot,
        ctl = { kind = "switch", fid = "dwf:start", on = d.on, run = run, help = help, primary = true } })
    local keys = {}
    for _, m in ipairs(PLAIN_MODES) do
        local r, hh = plainRun(t, d, m[1])
        keys[#keys + 1] = { fid = "dwf:" .. m[1], word = ZeD.tr(m[3]), sel = d.mode == m[2], run = r, help = hh,
            dis = (not d.powered) or d.on }
    end
    y = y + OP.row(card, x, y, w, { label = ZeD.tr("UI_ZeD_PlainCard_Cycle"), ctl = { kind = "pair", items = keys } })
    y = y + OP.row(card, x, y, w, { label = ZeD.tr("UI_ZeD_Laundry_Water"), value = waterText(d),
        dot = st.noWater and T.warning or nil })
    local dr, dh = plainRun(t, d, "door")
    y = y + OP.row(card, x, y, w, { label = ZeD.tr("UI_ZeD_Laundry_Inside"), value = insideText(d),
        dot = (d.why == "empty" and d.powered and not d.on) and T.warning or nil,
        ctl = { kind = "button", fid = "dwf:door", word = ZeD.tr("UI_ZeD_Open"), run = dr, help = dh } })
    return y - y0
end

function def.body(card, x, y, w, t, player)
    if not t.d then return 0 end
    -- the face, or its simple form (ZeD setup's Devices row: read as it draws, so a change applies at once)
    if ZeD.ObjectCardPlain.on() then return drawPlain(card, x, y, w, t) end
    return drawFace(card, x, y, w, t)
end

OC.register(def)

--- Open the card on a dishwasher. back = { win, zone, id }: the controller's stop to return to when it closes.
function DW.open(player, obj, back)
    if not (player and obj and ZeD_WorldWindow and ZeD_WorldWindow.openObjectCard) then return false end
    local t = def.resolve(player, obj)
    if not t then return false end
    t.back = back
    return ZeD_WorldWindow.openObjectCard(player:getPlayerNum(), { def = def, t = t }) and true or false
end

--- The World window's container button for a dishwasher (ContainerControls, in place of Dishes' two buttons):
--- the gears, as the laundry machines' and the stove's settings, opening the face card.
function DW.rowSpec(playerObj, obj)
    local label = ZeD.tr("UI_ZeD_Laundry_Controls")
    local id = "obj:ZeDDishwasher"
    return {
        id = id, label = label, enabled = true, icon = "gears", hint = label,
        run = function(ct, hit)
            local win = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(playerObj and playerObj:getPlayerNum())
            DW.open(playerObj, obj, { win = win, zone = "worldCtl", id = "worldCtl:" .. id })
        end,
    }
end

print("[ZeD] ObjectCardDishwasher: dishwasher card loaded")
return DW
