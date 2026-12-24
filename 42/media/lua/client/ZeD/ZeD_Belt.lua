-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Belt.lua
-- ============================================================================
-- THE BELT — HOOK_MAP rows 5 + 6. Client-only.
--
-- Vanilla shows what you hold as two circles in the top-left corner
-- (ISEquippedItem) and what hangs on you as a bar of numbered squares at the
-- bottom (ISHotbar). Both become one HUD piece at the bottom centre:
--     (off)(MAIN) ==[1]=[2]={buckle}=[3]=[4]==
-- The belt reads as seen from behind — the left hand on the left — and the two
-- hands sit together at the left end, the main hand the bigger. The piece is
-- a decorative leather strap with a buckle in the middle (decoration,
-- theme-neutral: the character's profession buckle, 25
-- designs, the plain KENTUCKY plate for any other), the hotbar slots as ZeD boxes on the strap (a little taller
-- than it) on either side of the buckle in key order, the hands as circles
-- beside it. Every box on the row is the wheels' white block (paper, a one-unit
-- ink edge, System 7's hard shadow: WHITE BLOCKS below), the same in every theme;
-- the accent marks a key's tag, the speed in use and a drop that fits.
--
-- Vanilla's ISHotbar instance stays the data model (its slots, attachments,
-- refresh on clothing changes, key handlers); Overrides/Belt.lua parks its
-- own drawing. This file:
--   * ZeD.Belt — the belt API shared with the Equip tab (slots, keys, names,
--     what fits, attach / detach / draw, the slot list menu, drops);
--   * ZeD_BeltHUD — the organism (mouse, drag in / out, tooltips, controller).
-- Every layout number is a DESIGN UNIT and goes through T.px at use.
--
-- Two forms (the "Belt" option, a full and a simple version, as the
-- action bar and the context menu have): Full, the leather strap with each slot's material and the profession buckle;
-- Simple (Lite), the same hands, slots and ammo tab with no strap, no buckle and no wrist watch (Lite takes the
-- watch off the belt: ZeD_Watch.lua W.beltMode), the slots evenly
-- spaced after the hands, the middle of the slots on the screen's centre (where Full puts its buckle, so the slots
-- stay put while the hands change). Everything the belt does is the same in both.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/ZeD_Panel"
require "ZeD/SafeMode"
require "ZeD/ItemMore"
require "ZeD/DrawTape"

ZeD = ZeD or {}
ZeD.Belt = ZeD.Belt or {}
local B = ZeD.Belt
local DT = ZeD.DrawTape   -- (nil in the sims that stub the drawing: the belt draws for real)

-- False while ZeD_HudFade.lua has faded this player's HUD (left alone, the director, Dec 3 2026): a faded belt takes
-- no click, hover or drop, so they reach the world. True without the module (a QA sim) or with the setting Off.
-- (type tests, not truth tests: a sim may stand the module in with callable tables)
local function hudLive(pn)
    local HF = ZeD.HudFade
    if type(HF) ~= "table" or type(HF.live) ~= "function" then return true end
    return HF.live(pn or 0) ~= false
end

-- ----------------------------------------------------------------------------
-- Constants (design units)
-- ----------------------------------------------------------------------------
-- the hands side by side at the left end, the main hand bigger, as vanilla draws them
-- (vanilla's off hand is three quarters of the main; here
-- 56 and a slot's 44). One item in both hands keeps the main hand's circle; the off hand slides in under it and
-- shows PEEK units
local BOX, HAND, OFF_HAND = 44, 56, 44
local HAND_GAP, PEEK = 6, 14
local HAND_PIC = 34        -- the main hand's picture; the off hand's is a slot's (SLOT_PIC)
local HAND_ICON, HAND_ICON_OFF = 24, 16   -- an empty hand's icon box (155): the main hand's, the off hand's
local GAP, SIDE_GAP, PAD, END_GAP = 11, 14, 12, 10   -- GAP is wide enough that each slot's strap material shows between the boxes
local BUCKLE_W, BUCKLE_H = 58, 40   -- the profession buckle's own size (58 x 40 texels, one a unit)
local STRAP_H = 30
local BOTTOM = 16          -- above the bottom of the screen
local DRAG_PX = 5          -- design units before a press becomes a drag
local WRIST = 8            -- the mini watch's gap from its hand circle (WatchMini.lua)
local LAMP = 38            -- an icon button's size: the bag button, the chat key and the Messages notice's place on the
                           -- row (its element is ZeD_ErrorBox.lua's; Belt row, the director, Nov 23 2026)
-- on a server: the chat key at the row's right end (LAMP's size), and the PvP marker
-- (a status dot and "PvP on" / "PvP off", the seconds left while it switches, an outline inside a non-PvP zone)
local PVP_H, PVP_PAD = 26, 8
local AMMO_W = 100         -- the ammo tab's words and rounds, one segment per round. The tab comes out from under the
                           -- main hand rather than hanging on the strap, so it reads as part of the gun, not a clip
                           -- attached to the belt
local AMMO_ICON = 24       -- the ammo's picture in the tab
local AMMO_MS = 250        -- how often the rounds and magazines carried are counted again
local HINT_NOW = { now = true }   -- the controller's focus: a box's balloon once the pad has rested on it (punch list 230)
local LIST_ROW_H, LIST_W = 26, 290

local DOT = "|"   -- the separator: ZeD OS's pipe, never a middle dot
local SIMPLE_GAP = 6   -- the Simple belt's gap between slots (no strap material to show between them)

-- the Simple belt (the "Belt" option's second item), read as the belt lays out
function B.simple()
    return ZeD.Settings and ZeD.Settings.lite and ZeD.Settings.lite() or false   -- (Lite or Full, beta 21)
end

local function col(c) return c.r, c.g, c.b end
local function hex(h)
    local n = tonumber(string.sub(h, 2), 16) or 0
    return { r = math.floor(n / 65536) / 255, g = (math.floor(n / 256) % 256) / 255, b = (n % 256) / 255, a = 1 }
end
local LEATHER_TOP, LEATHER_BOT, LEATHER_EDGE = hex("#5c4129"), hex("#3b2a1b"), hex("#1a1108")

-- The strap in lit pixel art (no stitching, a light creaser line along each
-- edge; art by ZeDUI/tools/physpx/d_belt.py): the left end, a 64-pixel middle that repeats without a seam, the right
-- end, 30 texels tall, drawn at a whole multiple (like the buckle) so the pixels stay square.
local STRAP_DIR = "media/textures/ZeD/belt/strap_"
local STRAP_TEX_H, STRAP_TILE, STRAP_END = 30, 64, 8
local _strapTex = {}
local function strapTexture(part)
    local t = _strapTex[part]
    if t == nil then
        t = Texture.getSharedTexture(STRAP_DIR .. part .. ".png", 3) or false   -- 3 = nearest filtering
        _strapTex[part] = t
    end
    return t or nil
end

-- ----------------------------------------------------------------------------
-- Each slot on its own attachment material: one look says what is attached to
-- what. Every hotbar slot in vanilla comes from something worn (its AttachmentsProvided; the back slot is the
-- body, or the bag on it): the strap behind a slot's box is that thing's material. The waist belt (whatever gives
-- the belt slots) carries the buckle. Art: ZeDUI/tools/physpx/d_straps.py (the leather is d_belt.py's).
-- B.MATERIALS is open: a mod's item adds its own line (full type -> material name).
-- ----------------------------------------------------------------------------
-- (a method call that never throws; the file's own `call` is declared further down)
local function _call(o, m, ...)
    if o == nil or o[m] == nil then return nil end
    local ok, r = pcall(o[m], o, ...)
    if ok then return r end
    return nil
end

B.MATERIALS = B.MATERIALS or {}
for ft, m in pairs({
    ["Base.Belt2"] = "leather", ["Base.RopeBelt"] = "rope",
    ["Base.Bag_ALICE_BeltSus"] = "webbing_olive", ["Base.Bag_ALICE_BeltSus_Green"] = "webbing_green",
    ["Base.Bag_ALICE_BeltSus_Camo"] = "webbing_camo",
    ["Base.SCBA"] = "harness", ["Base.SCBA_notank"] = "harness",
    ["Base.Bag_NormalHikingBag"] = "pack", ["Base.Bag_BigHikingBag"] = "pack", ["Base.Bag_HikingBag_Travel"] = "pack",
    ["Base.Bag_BigHikingBag_Travel"] = "pack", ["Base.Bag_SurvivorBag"] = "pack",
    ["Base.Bag_ALICEpack"] = "webbing_olive", ["Base.Bag_ALICEpack_Army"] = "webbing_olive",
    ["Base.Bag_ALICEpack_DesertCamo"] = "webbing_olive",
    ["Base.Bag_CraftedFramepack_Large"] = "rope", ["Base.Bag_CraftedFramepack_Large2"] = "rope",
    ["Base.Bag_CraftedFramepack_Large3"] = "rope", ["Base.Bag_TarpFramepack_Large"] = "rope",
    ["Base.HolsterSimple"] = "holster_black", ["Base.HolsterSimple_Black"] = "holster_black",
    ["Base.HolsterSimple_Brown"] = "holster_brown", ["Base.HolsterSimple_Green"] = "holster_green",
    ["Base.Holster_DuctTape"] = "holster_tape", ["Base.Holster_Hide"] = "holster_hide",
    ["Base.HolsterDouble"] = "holster_brown", ["Base.HolsterShoulder"] = "holster_brown", ["Base.HolsterAnkle"] = "holster_black",
}) do if B.MATERIALS[ft] == nil then B.MATERIALS[ft] = m end end
-- a provider no one named: by the slot's kind
B.SLOT_MATERIAL = B.SLOT_MATERIAL or {
    SmallBeltLeft = "leather", SmallBeltRight = "leather", WebbingLeft = "webbing_olive", WebbingRight = "webbing_olive",
    HolsterRight = "holster_brown", HolsterLeft = "holster_brown", HolsterShoulder = "holster_brown", HolsterAnkle = "holster_black",
    BedrollBottom = "pack", BedrollBottomBig = "pack", BedrollBottomALICE = "webbing_olive", Back = "sling",
}
-- worn things that are not bags but put a harness over the back (the breathing pack's back slot
-- shows its harness, not the bare canvas sling); a bag on the back still wins. Open like B.MATERIALS.
B.BACK_WORN = B.BACK_WORN or {}
for ft, m in pairs({ ["Base.SCBA"] = "harness", ["Base.SCBA_notank"] = "harness" }) do
    if B.BACK_WORN[ft] == nil then B.BACK_WORN[ft] = m end
end
local MAT_DIR = "media/textures/ZeD/belt/"
local _matTex = {}
local function matTexture(mat, part)
    local key = mat .. "_" .. part
    local t = _matTex[key]
    if t == nil then
        local path = (mat == "leather") and (STRAP_DIR .. part .. ".png") or (MAT_DIR .. key .. ".png")
        t = Texture.getSharedTexture(path, 3) or false
        _matTex[key] = t
    end
    return t or nil
end
B._matTexture = matTexture

-- What closes the waist belt, by its material: the leather belt keeps the profession buckle; the rope belt is
-- tied in a knot; webbing and the breathing
-- pack's nylon belt shut with the classic flat web-belt clip (GI brass on olive drab, black
-- on black nylon). Art: ZeDUI/tools/physpx/d_closures.py, 58 x 40 like the buckle.
-- B.CLOSURE is open: a mod's material adds its own line (material -> "buckle" | "knot" | "clip_brass" | "clip_black" |
-- "clip_chrome"); none = no closure.
B.CLOSURE = B.CLOSURE or {}
for m, c in pairs({ leather = "buckle", rope = "knot", webbing_olive = "clip_brass", webbing_green = "clip_brass",
                    webbing_camo = "clip_black", harness = "clip_black" }) do
    if B.CLOSURE[m] == nil then B.CLOSURE[m] = c end
end
-- the rope belt stops under the knot between these two columns of the closure's 58 (d_closures.py KNOT_CUT): each
-- rope's own strand takes over there, so the belt never shows through the knot
B.KNOT_CUT = { 14, 44 }
-- a closure's own height when it is not the buckle's 40 (the knot stands the hands' full 52 rows, for its frayed ends);
-- centred on the buckle's place either way
B.CLOSURE_H = B.CLOSURE_H or { knot = 52 }
local _closureTex = {}
local function closureTexture(kind)
    local t = _closureTex[kind]
    if t == nil then
        t = Texture.getSharedTexture(MAT_DIR .. "closure_" .. kind .. ".png", 3) or false
        _closureTex[kind] = t
    end
    return t or nil
end

-- The closure splits the slots evenly, half on each side in key order, an odd one out on the right, away from the
-- hands. Returns how many slots sit left of it.
function B.closureAfter(slots)
    return math.floor(#slots / 2)
end

-- which worn item provides each slot type (the last to provide it, as vanilla gives the slot that item's icon),
-- the bag on the back if any, and a harness worn on the back (B.BACK_WORN): { [slotType] = item, Back = bag or nil,
-- BackWorn = item or nil }
local function providers(chr)
    local out = {}
    local worn = chr and _call(chr, "getWornItems")
    if not worn then return out end
    for i = 0, worn:size() - 1 do
        local item = worn:getItemByIndex(i)
        if item and not _call(chr, "isHandItem", item) then
            local ap = _call(item, "getAttachmentsProvided")
            if ap then for j = 0, ap:size() - 1 do out[tostring(ap:get(j))] = item end end
            if _call(item, "getAttachmentReplacement") == "Bag" then out.Back = item end
            if B.BACK_WORN[tostring(_call(item, "getFullType") or "")] then out.BackWorn = item end
        end
    end
    return out
end

-- the material behind a slot type, given the providers
function B.materialFor(slotType, prov)
    local item = prov and prov[slotType]
    if item then
        local m = B.MATERIALS[tostring(_call(item, "getFullType") or "")]
        if m then return m end
        if slotType == "Back" then return "pack" end            -- some other bag on the back
    end
    if slotType == "Back" and prov and prov.BackWorn then    -- no bag, but a harness over the back
        return B.BACK_WORN[tostring(_call(prov.BackWorn, "getFullType") or "")] or "harness"
    end
    return B.SLOT_MATERIAL[slotType] or "leather"
end

-- the runs of strap from left to right: each slot's own (box plus half the gaps, the outer ones to the strap's ends),
-- the waist belt's round the buckle, neighbours of one material merged into one piece. strap = {x, w}, boxes = the
-- slot boxes in order, k = how many sit left of the buckle, gap = the gap in screen pixels, hole = {x0, x1} or nil:
-- a stretch cut out of the strap (the rope's knot eye)
function B.strapRuns(strapX, strapW, boxes, mats, waist, k, gap, hole)
    local n = #boxes
    local half = math.floor(gap / 2)
    local runs = {}
    for i = 1, n do
        local b = boxes[i]
        local x0 = (i == 1 and k >= 1) and strapX or (b.x - half)
        local x1 = (i == n and k < n) and (strapX + strapW) or (b.x + b.w + half)
        runs[i] = { x0, x1, mats[i] }
    end
    local lx0 = (k >= 1) and runs[k][2] or strapX
    local lx1 = (k < n) and runs[k + 1][1] or (strapX + strapW)
    local seq = {}
    for i = 1, k do seq[#seq + 1] = runs[i] end
    seq[#seq + 1] = { lx0, lx1, waist }
    for i = k + 1, n do seq[#seq + 1] = runs[i] end
    local out = {}
    for _, r in ipairs(seq) do
        local last = out[#out]
        if r[2] > r[1] then
            if last and last[3] == r[3] and last[2] >= r[1] - 1 then last[2] = r[2]
            else out[#out + 1] = { r[1], r[2], r[3] } end
        end
    end
    if hole then
        -- the strap cut where the knot's eye is: a run across it becomes the piece up to it and the piece after it
        local cut = {}
        for _, r in ipairs(out) do
            if r[1] < hole[2] and r[2] > hole[1] then
                if hole[1] > r[1] then cut[#cut + 1] = { r[1], hole[1], r[3] } end
                if r[2] > hole[2] then cut[#cut + 1] = { hole[2], r[2], r[3] } end
            else
                cut[#cut + 1] = r
            end
        end
        out = cut
    end
    return out
end
local BRASS_A, BRASS_B, BRASS_C = hex("#e2c070"), hex("#9c7428"), hex("#4a3812")

-- The player's profession buckle (art by ZeDUI/tools/buckles/
-- gen_buckles.py: 25 stable professions, 58 x 40, one texel a design unit). Loaded with
-- nearest filtering like the main menu desk and drawn at a whole multiple, so the
-- pixels stay square. A modded or unknown profession wears the plain KENTUCKY plate
-- (unemployed); a missing texture falls back to the brass frame.
local BUCKLE_DIR = "media/textures/ZeD/buckles/buckle_"
local NEAREST = 3
local _buckleTex = {}
local function buckleTexture(id)
    local t = _buckleTex[id]
    if t == nil then
        t = Texture.getSharedTexture(BUCKLE_DIR .. id .. ".png", NEAREST) or false
        _buckleTex[id] = t
    end
    return t or nil
end
-- (the id kept per profession object: asked every frame)
local _profObj, _profId = nil, nil
local function professionId(p)
    local prof = nil
    pcall(function() prof = p:getDescriptor():getCharacterProfession() end)
    if prof == nil then return nil end
    if prof == _profObj then return _profId end
    local id = nil
    pcall(function() id = prof:getName() end)
    if id ~= nil then
        id = string.lower(tostring(id))
        id = id:match("([^:]+)$")   -- "base:farmer" -> "farmer"
    end
    _profObj, _profId = prof, id
    return id
end

local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end

-- ----------------------------------------------------------------------------
-- ZeD.Belt — slots, keys, names
-- ----------------------------------------------------------------------------
function B.hotbar(playerNum) return getPlayerHotbar and getPlayerHotbar(playerNum or 0) or nil end

-- The bound key's name for slot i ("1"), nil past the eighth (vanilla binds 1-8)
-- (the binding is read every time; a key code's name never changes, so it is kept per code)
local HOTBAR_KEY = {}
for i = 1, 8 do HOTBAR_KEY[i] = "Hotbar " .. tostring(i) end
local _keyName = {}
function B.keyLabel(i)
    if i < 1 or i > 8 then return nil end
    local code = getCore():getKey(HOTBAR_KEY[i])
    if not code or code == 0 then return nil end
    local name = _keyName[code]
    if name == nil then
        -- (pcall: Keyboard.getKeyName throws for a mouse button, which comes in as 10000 and up: the Mac check, Dec 7 2026)
        local ok, n = pcall(Keyboard.getKeyName, code)
        name = ok and n or nil
        if not name or name == "" then name = false end
        _keyName[code] = name
    end
    return name or nil
end

-- slot type -> the key of its short name on the box (Back is vanilla's own word, below)
-- (a slot on one side names only its kind; its side is the L / R mark in the box's top right corner: the director,
-- Nov 23 2026: "a left and right indicator up in the corner" rather than "Belt L, Belt R")
local SHORT = {
    SmallBeltLeft = "UI_ZeD_Belt_SlotBelt", SmallBeltRight = "UI_ZeD_Belt_SlotBelt",
    HolsterRight = "UI_ZeD_Belt_SlotHolster", HolsterLeft = "UI_ZeD_Belt_SlotHolster",
    HolsterShoulder = "UI_ZeD_Belt_SlotShoulder", HolsterAnkle = "UI_ZeD_Belt_SlotAnkle",
    WebbingLeft = "UI_ZeD_Belt_SlotWeb", WebbingRight = "UI_ZeD_Belt_SlotWeb",
    BedrollBottom = "UI_ZeD_Belt_SlotPack", BedrollBottomBig = "UI_ZeD_Belt_SlotPack", BedrollBottomALICE = "UI_ZeD_Belt_SlotPack",
}
ZeD.trDefaults({
    UI_ZeD_Belt_SlotBeltL = "Belt L", UI_ZeD_Belt_SlotBeltR = "Belt R", UI_ZeD_Belt_SlotHolster = "Holster",
    UI_ZeD_Belt_SlotHolsterL = "Holster L", UI_ZeD_Belt_SlotShoulder = "Shoulder", UI_ZeD_Belt_SlotAnkle = "Ankle",
    UI_ZeD_Belt_SlotWebL = "Web L", UI_ZeD_Belt_SlotWebR = "Web R", UI_ZeD_Belt_SlotPack = "Pack",
    UI_ZeD_Belt_SlotBelt = "Belt", UI_ZeD_Belt_SlotWeb = "Web", UI_ZeD_Belt_SideL = "L", UI_ZeD_Belt_SideR = "R",
    UI_ZeD_Belt_Tag = "Belt %1", UI_ZeD_Belt_InHand = "In hand",
    UI_ZeD_Belt_SlotKey = "%1 | key %2", UI_ZeD_Belt_Watch = "Watch", UI_ZeD_Belt_WatchSpeed = "Speed | %1x",
    UI_ZeD_Belt_WatchStart = "Start", UI_ZeD_Belt_WatchLight = "Light", UI_ZeD_Belt_WatchTuck = "%1 | Tuck away",
    UI_ZeD_Belt_WatchFull = "%1 | Full watch", UI_ZeD_Belt_Replace = "Replace %1",
    UI_ZeD_Belt_InBags = "Also on you", UI_ZeD_Belt_BestLight = "Best light: %1",
    UI_ZeD_Belt_AmmoEmpty = "Empty", UI_ZeD_Belt_AmmoMags = "%1 mag", UI_ZeD_Belt_AmmoRounds = "%1 rds",
    UI_ZeD_Belt_AmmoRoundsOne = "%1 rd",
    UI_ZeD_Belt_AmmoBoxes = "+%1 box", UI_ZeD_Belt_AmmoGunEmpty = "%1 | empty",
    UI_ZeD_Belt_AmmoInMag = "%1 | %2 in the magazine", UI_ZeD_Belt_AmmoInCyl = "%1 | %2 in the cylinder",
    UI_ZeD_Belt_AmmoLoaded = "%1 | %2 loaded", UI_ZeD_Belt_AmmoChambered = "%1, 1 chambered",
    UI_ZeD_Belt_AmmoCarried = "Carried: %1", UI_ZeD_Belt_AmmoCarriedNone = "Carried: no %1",
    UI_ZeD_Belt_AmmoCountOf = "%1 %2",
})
-- The names are asked for every frame: kept per slot kind until the language or the test language changes
-- (a draw-cost saving: no frame rebuilds a string)
local _nm = { gen = -1, test = nil, short = {}, hand = {}, slot = {} }
local function names()
    local st = ZeD._trState
    local on = (st and st.on) and true or false
    if _nm.gen ~= ZeD._trGen or _nm.test ~= on then
        _nm.gen, _nm.test, _nm.short, _nm.hand, _nm.slot = ZeD._trGen, on, {}, {}, {}
    end
    return _nm
end
function B.shortName(slotType, slot)
    local c = names().short
    local k = slotType or ""
    local s = c[k]
    if s then return s end
    if slotType == "Back" then s = getText("IGUI_HotbarAttachment_Back")
    else
        local key = SHORT[slotType]
        -- a slot ZeD has no short word for (a mod's): the game's name for it, as its hotbar shows
        if key then s = ZeD.tr(key)
        else s = getTextOrNull("IGUI_HotbarAttachment_" .. tostring(slotType)) or (slot and slot.name and tostring(slot.name)) or tostring(slotType or "") end
    end
    c[k] = s
    return s
end
-- the belt names its hands "Right hand" / "Left hand" (punch list 155, the director, Nov 10 2026: "Instead of saying
-- secondary, primary, let's just have a left hand and a right hand"), in the game's own words for the body parts; the
-- Equipment tab and the menus keep "Primary" / "Secondary" (the director, Nov 11: the belt only)
function B.handName(which)
    local c = names().hand
    local k = (which == "p") and "p" or "s"
    local s = c[k]
    if s then return s end
    s = getTextOrNull(k == "p" and "IGUI_health_Right_Hand" or "IGUI_health_Left_Hand")
    if s then
        s = ZeD.textCase and ZeD.textCase(s) or s
        c[k] = s
        return s
    end
    -- ZeD's own short word where the player's language has one (the game's Turkish "Ikincil Donanim"
    -- was cut off in the hand circle), else the game's word
    local zk = (k == "p") and "UI_ZeD_Radio_LocPrimary" or "UI_ZeD_Radio_LocSecondary"
    local own = ZeD.tr(zk)
    if ZeD.trEnglish and own ~= ZeD.trEnglish(zk) then s = own
    else s = getText(k == "p" and "IGUI_PrimaryTooltip" or "IGUI_SecondaryTooltip") end
    c[k] = s
    return s
end
-- slot type -> its side ("L" / "R"), for the mark in the box's top right corner; a slot with no side has none
local SIDE = {
    SmallBeltLeft = "L", SmallBeltRight = "R", HolsterLeft = "L", HolsterRight = "R",
    WebbingLeft = "L", WebbingRight = "R",
}
B.SIDE = SIDE
-- the side tags' two inks, the same in every theme: the near black and the toned-down white the accent tags' text
-- uses (no pure white: the whites are toned down)
local SIDE_BLACK = { r = 0x0C / 255, g = 0x0C / 255, b = 0x0C / 255 }
local SIDE_WHITE = { r = 0xF2 / 255, g = 0xF0 / 255, b = 0xEC / 255 }
B.SIDE_BLACK, B.SIDE_WHITE = SIDE_BLACK, SIDE_WHITE
-- a lit lamp's amber, the same in every theme (a light that is on glows; it is not a status word)
local LAMP_ON = { r = 1.0, g = 0.78, b = 0.24 }
B.LAMP_ON = LAMP_ON
-- WHITE BLOCKS (the director, Nov 23 2026: "The icon frames on the belt and other icons on the HUD strip currently
-- just look way too modern and boring. We have on the rotary wheels, there are those white block frames. We could do
-- something like that. I think that would read better than the current cleanly drawn square and circles."; then, of
-- the hands, "Keep B round. Stay round."): every box on the belt row is the wheels' cell (ZeD_Wheel.lua drawCell,
-- ZeD.Molecules.drawContextCell): paper, a one-unit ink edge and System 7's hard shadow (ZeD.Atoms.drawHardShadow),
-- in the context strip's locked paper and ink, so the row reads the same in every theme. The hands stay round: a
-- paper disc, a one-unit ink ring, the same shadow as a disc one unit right and down. On the paper: the pictures in
-- their own colors, the icons and words in ink (an empty slot's name dimmed). The accent still marks a key's tag, the
-- speed in use (the wheel's pointed cell: the accent with its bright edge) and a drop that fits; a box that will not
-- take what is dragged goes grey under an ink wash.
local PAPER = { r = 0.95, g = 0.95, b = 0.95, a = 1 }
local INK = { r = 0.08, g = 0.08, b = 0.08, a = 1 }
local INK_DIM = { r = 0.08, g = 0.08, b = 0.08, a = 0.6 }   -- an empty slot's name
local SHADOW = { r = 0, g = 0, b = 0, a = 1 }               -- (at 0.5, as drawHardShadow)
local NO_A = 0.45                                           -- the ink wash on a box that will not take the drag
B.PAPER, B.INK = PAPER, INK
--- The side mark's word for a slot type (the player's language: "L" / "R" in English), or nil for a slot with no side.
function B.sideMark(slotType)
    local sd = SIDE[slotType or ""]
    if not sd then return nil end
    -- (kept with the other names until the language changes: no frame rebuilds it)
    local c = names().short
    local k = "side:" .. sd
    local s = c[k]
    if not s then
        s = ZeD.tr(sd == "L" and "UI_ZeD_Belt_SideL" or "UI_ZeD_Belt_SideR")
        c[k] = s
    end
    return s
end

function B.slotName(slot)
    if not slot then return "" end
    local c = names().slot
    local k = tostring(slot.slotType)
    local s = c[k]
    if s == nil then
        s = getTextOrNull("IGUI_HotbarAttachment_" .. k) or false
        c[k] = s
    end
    return s or tostring(slot.name or slot.slotType)
end
-- "Belt 3" in the inventory lists (the key that draws it); read in sentence case whatever case the string is in
function B.tagFor(i) return ZeD.textCase(ZeD.tr("UI_ZeD_Belt_Tag", tostring(B.keyLabel(i) or i))) end

-- The worn item that gives a slot (Back is always there)
function B.provider(playerObj, slotType)
    if slotType == "Back" then return nil end
    local worn = playerObj and playerObj:getWornItems()
    if not worn then return nil end
    for i = 0, worn:size() - 1 do
        local it = worn:getItemByIndex(i)
        local prov = it and call(it, "getAttachmentsProvided")
        if prov then
            for j = 0, prov:size() - 1 do
                if prov:get(j) == slotType then return it end
            end
        end
    end
    return nil
end

-- 0..1 condition, or nil for items without one
function B.cond(item)
    local mx = call(item, "getConditionMax")
    if not mx or mx <= 0 then return nil end
    return math.max(0, math.min(1, (call(item, "getCondition") or 0) / mx))
end

-- ----------------------------------------------------------------------------
-- Other mods on the belt (ModSupport). General hooks, each keyed by an id (a second call with the
-- same id replaces the first), so a mod that draws on the game's hotbar or hand slots shows on the belt instead
-- (and B.addHold, below, for a mod that moves the belt while it draws):
--   B.addMeter(id, fn)  fn(item, where) -> f (0..1) and a kind ("fluid": T.info; "flat": one color, T.positive; nil:
--                       the condition's graduated colors; a color table {r, g, b}: ten segments in that color, read
--                       fresh each frame, e.g. one of ZeD.T's status colors: Better Walkie Talkies),
--                       or nil to leave the item to the next meter and then to ZeD's own condition. where: "slot" or
--                       "hand". Item Condition Restored (ModSupport/ItemConditionRestored.lua) is the first.
--   B.addBox(id, spec)  a box of the mod's own, a slot's size, after the strap (before the speed keys), while
--                       spec.state(playerObj) returns a table: { item, meter (0..1 or nil: no strip), kind, lit (the
--                       lamp of a light that is on), badge (a few characters on the box's top left, as a slot's key),
--                       key (a string: a change lays the belt out again); with no item: tex (a texture) or icon (a ZeD
--                       pixel icon id) }. spec.hint(st) words the hover hint;
--                       spec.menu(playerNum, st, x, y, pad) opens its context menu from a click, a right-click, A or X
--                       and returns it. Mask Filter Indicator (ModSupport/MaskFilterIndicator.lua) is the first.
--   B.setReorder(fn)    a mod that lets the slots be put in another order: fn(playerNum, from, to) moves slot from to
--                       slot to's place. While one is set, a slot dragged onto another moves there, and on the
--                       controller Y picks the slot up, Left / Right carry it, Y, A or B puts it down
--                       (ModSupport/REORDER_THE_HOTBAR.lua).
-- A meter or a box that throws is skipped for that frame; ZeD's own drawing goes on.
-- ----------------------------------------------------------------------------
B._meters = B._meters or {}
B._extras = B._extras or {}
local function addById(list, id, rec)
    rec.id = id
    for i, r in ipairs(list) do
        if r.id == id then list[i] = rec; return end
    end
    list[#list + 1] = rec
end
function B.addMeter(id, fn) addById(B._meters, id, { fn = fn }) end
function B.addBox(id, spec) addById(B._extras, id, { spec = spec }) end
function B.setReorder(fn) B._reorder = fn end
-- B.addHold(id, fn): fn(hud) true while a mod has moved the belt for the length of its drawing (Auto-Hide Hotbar slides
-- it and puts it back after): the belt then keeps the mod's place for that frame instead of putting itself home
B._holds = B._holds or {}
function B.addHold(id, fn) addById(B._holds, id, { fn = fn }) end
function B.held(hud)
    for _, h in ipairs(B._holds) do
        local ok, on = pcall(h.fn, hud)
        if ok and on then return true end
    end
    return false
end
-- B.addSplit(id, fn): fn(hud) gives the belt's real Java element while a mod is drawing this frame through a stand-in
-- of its own (the element moved, or its javaObject swapped for one that changes every draw), for the hotbar's part of
-- the belt only: the strap, the buckle and the slots take the mod's drawing; the hands, the ammo tab, the watch, the
-- bag button, the speed keys, the chat key, the PvP marker, other mods' boxes, the hover boxes and the tooltip are drawn on the
-- real element at the belt's home. nil: no split this frame. (So Auto-Hide Hotbar hides
-- the belt's item slots only.)
B._splits = B._splits or {}
function B.addSplit(id, fn) addById(B._splits, id, { fn = fn }) end
function B.split(hud)
    for _, h in ipairs(B._splits) do
        local ok, real = pcall(h.fn, hud)
        if ok and real ~= nil then return real end
    end
    return nil
end

-- B.addAlpha(id, spec): a mod that fades the HUD (Minimal Sidebar fades its column and keeps the hands that hold
-- something) fades the belt's parts the same way. spec.frame(hud) runs once at the start of each frame the belt draws
-- (the mod's own step); spec.alpha(hud, kind, box) returns 0..1 for a part or nil to leave it. kind: "strap" (the
-- strap and the buckle), "slot" (box.i), "hand" (box.which "p" or "s"), "ammo" (the tab under the main hand), "watch",
-- "bag", "speed", "chat", "pvp", "extra" (another mod's box) (the Messages notice's place, "notice", is drawn by its own
-- element, ZeD_ErrorBox.lua, and does not fade). Providers multiply. Every draw of the part
-- goes through a stand-in for the belt's Java element that scales its alpha; a part at 0 is not drawn. While a mod
-- holds the belt's drawing with B.addSplit (Auto-Hide Hotbar) the fade stands aside for that frame.
B._alphas = B._alphas or {}
function B.addAlpha(id, spec) addById(B._alphas, id, { spec = spec }) end
local ALPHA_LAST = {
    DrawTexture = true, DrawTextureCol = true, DrawTextureColor = true,
    DrawTextureScaled = true, DrawTextureScaledCol = true, DrawTextureScaledColor = true,
    DrawTextureScaledAspect = true, DrawTextureScaledAspect2 = true, DrawTextureScaledUniform = true,
    DrawTextureTiled = true, DrawTextureTiledX = true, DrawTextureTiledY = true,
    DrawTextureAngle = true, DrawTextureIgnoreOffset = true, DrawSubTextureRGBA = true,
    DrawText = true, DrawTextCentre = true, DrawTextRight = true, DrawTextUntrimmed = true,
}
-- a stand-in for the Java element: every draw's last number (its alpha) is scaled by px._a, the rest passes through
local function newFadeProxy(real)
    local px = { _fadeReal = real, _a = 1 }
    local fns = {}
    setmetatable(px, { __index = function(t, k)
        local f = fns[k]
        if f then return f end
        local okm, m = pcall(function() return real[k] end)
        if not okm or m == nil then return nil end
        if ALPHA_LAST[k] then
            f = function(_, ...)
                local a = px._a
                if a <= 0.002 then return end
                local n = select("#", ...)
                local t = { ... }
                if type(t[n]) == "number" then t[n] = t[n] * a end
                return m(real, unpack(t, 1, n))
            end
        else
            f = function(_, ...) return m(real, ...) end
        end
        fns[k] = f
        return f
    end })
    return px
end
-- the belt's fade for the part now drawing (a: nil or 1 draws as it is)
function B.fadeTo(hud, a)
    local st = rawget(hud, "_fade")
    if not st then
        if a == nil or a >= 0.999 then return end
        st = {}
        hud._fade = st
    end
    if a == nil or a >= 0.999 then
        if st.on then hud.javaObject = st.real; st.on = false end
        return
    end
    if not st.on then
        local j = hud.javaObject
        if not j then return end
        if not st.px or st.pxReal ~= j then st.px, st.pxReal = newFadeProxy(j), j end
        st.real, st.on = j, true
        hud.javaObject = st.px
    end
    st.px._a = a < 0 and 0 or a
end
-- once a frame, before the belt draws: the element back as it was (a frame that threw) and the providers' steps
function B.alphaFrame(hud)
    B.fadeTo(hud, nil)
    local on = false
    for _, h in ipairs(B._alphas) do
        local f = h.spec and h.spec.frame
        if f then pcall(f, hud) end
        on = true
    end
    hud._alphaOn = on
end
-- the product of the providers' answers for a part (1 when none speaks)
function B.alphaFor(hud, kind, box)
    local a = 1
    for _, h in ipairs(B._alphas) do
        local f = h.spec and h.spec.alpha
        if f then
            local ok, v = pcall(f, hud, kind, box)
            if ok and type(v) == "number" then a = a * v end
        end
    end
    return a
end

-- The strip or ring under an item: a mod's meter when one speaks for it, else the item's one bar, as the inventory's
-- COND / AMT column reads it (ZeD.ItemMeter; the director, Nov 11 2026: "yes, belt follows the same rule"): a liquid
-- how full ("fluid", ten blue cells), what runs down what is left ("uses", ten in a light neutral), what wears its
-- condition (the status five), anything else none (a water bottle no longer shows a full condition ring). Returns
-- f, kind.
function B.meter(item, where)
    if item == nil then return nil end
    for _, m in ipairs(B._meters) do
        local ok, f, kind = pcall(m.fn, item, where)
        if ok and type(f) == "number" and f == f then return math.max(0, math.min(1, f)), kind end
    end
    local IM = ZeD.ItemMeter
    if IM and IM.of then
        -- (kept a quarter second, as the lists' bars are: IM.ofStack; about seven game calls a box a frame before.
        -- Dec 6 2026, punch 292)
        local kind, f
        if IM.ofStack then kind, f = IM.ofStack(item, nil) else kind, f = IM.of(item) end
        if kind == "fluid" or kind == "uses" then return f, kind end
        if kind == "cond" then return f, nil end
        return nil
    end
    return B.cond(item), nil
end

-- a meter kind's fixed color, or nil for the graduated condition colors
function B.meterColor(T, kind)
    if type(kind) == "table" then return kind end     -- (a mod's own color: B.addMeter)
    if kind == "fluid" then return T.info end
    if kind == "flat" then return T.positive end
    if kind == "uses" then return T.text end          -- (the light neutral: ItemMeter.style)
    return nil
end

-- ----------------------------------------------------------------------------
-- Ammo: with a gun in the main hand, the rounds in it
-- and what a reload can use. For a gun with magazines, the loaded magazines carried, then the loose rounds; for a
-- shotgun or a revolver, the loose rounds. Unopened boxes are named ("+1 BOX") but not counted: the game will not
-- reload from a box. Bags count as carried, as the game's own reload counts them (getItemCountRecurse).
-- ----------------------------------------------------------------------------
local _scriptName, _scriptTex = {}, {}
local function scriptName(full)
    local s = _scriptName[full]
    if s == nil then
        local si = full and getScriptManager():FindItem(full)
        s = si and call(si, "getDisplayName") or tostring(full or "")
        _scriptName[full] = s
    end
    return s
end
local function scriptTex(full)
    local t = _scriptTex[full]
    if t == nil then
        local si = full and getScriptManager():FindItem(full)
        t = (si and call(si, "getNormalTexture")) or false
        _scriptTex[full] = t
    end
    return t or nil
end

-- the state of the gun in a player's main hand, or nil when it holds no gun that takes ammo:
-- { gun, name, inGun, chambered, max, n (in it with the chamber), f (how full, 0..1), mag (magazine type or nil),
--   mags (each magazine's rounds), loaded (magazines with rounds), loose, looseName, boxes, boxName, icon }
function B.ammo(playerObj)
    local gun = playerObj and playerObj:getPrimaryHandItem()
    if not (gun and instanceof(gun, "HandWeapon") and call(gun, "isRanged")) then return nil end
    local at = call(gun, "getAmmoType")
    -- an AmmoType object (its getItemKey is the round's full type); an older build's plain string is the full type
    local key = (type(at) == "string" and at ~= "") and at or (at and call(at, "getItemKey"))
    if not key then return nil end
    local inv = playerObj:getInventory()
    local a = { gun = gun, name = gun:getDisplayName(), key = key }
    a.inGun = call(gun, "getCurrentAmmoCount") or 0
    a.chambered = call(gun, "isRoundChambered") == true
    a.max = math.max(1, call(gun, "getMaxAmmo") or 1)
    a.n = a.inGun + (a.chambered and 1 or 0)
    a.jammed = call(gun, "isJammed") == true  -- a jammed gun says so, not its rounds (QA B5-11)
    a.f = math.min(1, a.n / a.max)
    a.mag = call(gun, "getMagazineType")
    a.chamber = call(gun, "haveChamber") ~= false
    a.mags, a.loaded = {}, 0
    if a.mag then
        local list = inv:getAllTypeRecurse(a.mag)
        for i = 0, (list and list:size() or 0) - 1 do
            local c = call(list:get(i), "getCurrentAmmoCount") or 0
            a.mags[#a.mags + 1] = c
            if c > 0 then a.loaded = a.loaded + 1 end
        end
        table.sort(a.mags, function(x, y) return x > y end)
    end
    a.loose = inv:getItemCountRecurse(key) or 0
    a.looseName = scriptName(key)
    local box = call(gun, "getAmmoBox")
    a.boxes = box and (inv:getCountTypeRecurse(box) or 0) or 0
    a.boxName = box and scriptName(box) or ""
    a.icon = (a.mag and scriptTex(a.mag)) or scriptTex(key)
    return a
end

-- the hover's two lines: what is in the gun, and what is carried
-- "Jammed, press X" with the player's own Rack key, plain "Jammed" when it is unbound (the card's words: KISS #54)
function B.jammedWords()
    local IC = ZeD.ItemCard
    if IC and IC.jammedWords then
        local ok, w = pcall(IC.jammedWords)
        if ok and type(w) == "string" and w ~= "" then return w end
    end
    return ZeD.tr("UI_ZeD_Jammed")
end

function B.ammoLines(a)
    local l1
    if a.jammed then l1 = B.jammedWords() .. ": " .. a.name  -- (QA B5-11; the Rack key named: KISS #54)
    elseif a.n == 0 then l1 = ZeD.tr("UI_ZeD_Belt_AmmoGunEmpty", a.name)
    else
        local k = a.mag and "UI_ZeD_Belt_AmmoInMag" or ((not a.chamber) and "UI_ZeD_Belt_AmmoInCyl" or "UI_ZeD_Belt_AmmoLoaded")
        l1 = ZeD.tr(k, a.name, a.inGun)
        if a.chambered then l1 = ZeD.tr("UI_ZeD_Belt_AmmoChambered", l1) end
    end
    local parts = {}
    if #a.mags > 0 then
        local counts = {}
        for i, c in ipairs(a.mags) do counts[i] = tostring(c) end
        parts[#parts + 1] = ZeD.tr("UI_ZeD_Belt_AmmoCountOf", #a.mags, scriptName(a.mag)) .. " (" .. table.concat(counts, ", ") .. ")"
    end
    if a.loose > 0 then parts[#parts + 1] = ZeD.tr("UI_ZeD_Belt_AmmoCountOf", a.loose, a.looseName) end
    if a.boxes > 0 then parts[#parts + 1] = ZeD.tr("UI_ZeD_Belt_AmmoCountOf", a.boxes, a.boxName) end
    local l2 = (#parts > 0) and ZeD.tr("UI_ZeD_Belt_AmmoCarried", table.concat(parts, " " .. DOT .. " "))
        or ZeD.tr("UI_ZeD_Belt_AmmoCarriedNone", a.looseName)
    return l1, l2
end

-- the box's words: the count ("12+1", "Empty") and what is carried under it (two short lines)
function B.ammoWords(a)
    -- (the tab's big count keeps the short "Jammed": its width is laid out for "88+1"; the hover card names the Rack key)
    local count = a.jammed and ZeD.textCase(ZeD.tr("UI_ZeD_Jammed")) or (a.n == 0) and ZeD.textCase(ZeD.tr("UI_ZeD_Belt_AmmoEmpty")) or (a.chambered and (tostring(a.inGun) .. "+1") or tostring(a.inGun))
    local s1, s2
    local rounds = (a.loose == 1) and "UI_ZeD_Belt_AmmoRoundsOne" or "UI_ZeD_Belt_AmmoRounds"
    if a.loaded > 0 then
        s1, s2 = ZeD.tr("UI_ZeD_Belt_AmmoMags", a.loaded), ZeD.tr(rounds, a.loose)
    elseif a.loose > 0 or a.boxes > 0 then
        s1 = ZeD.tr(rounds, a.loose)
        s2 = a.boxes > 0 and ZeD.tr("UI_ZeD_Belt_AmmoBoxes", a.boxes) or nil
    else
        s1 = getText("IGUI_None")
    end
    return count, s1, s2
end

-- Every slot: { i, slot, item, key, short, name, inHand }
function B.slots(playerNum)
    local hb = B.hotbar(playerNum)
    local out = {}
    if not (hb and hb.availableSlot) then return out end
    local chr = hb.chr or getSpecificPlayer(playerNum or 0)
    for i, slot in ipairs(hb.availableSlot) do
        local item = hb.attachedItems and hb.attachedItems[i] or nil
        out[#out + 1] = {
            i = i, slot = slot, item = item, key = B.keyLabel(i), short = B.shortName(slot.slotType, slot),
            name = B.slotName(slot), inHand = item ~= nil and chr ~= nil and chr:isEquipped(item),
        }
    end
    return out
end

-- Does item fit slot i? (vanilla's attachment rules, not broken, not "null")
function B.fits(hb, i, item)
    local slot = hb and hb.availableSlot and hb.availableSlot[i]
    if not (slot and item) then return false end
    if not call(item, "getAttachmentType") or call(item, "isBroken") then return false end
    local ok, r = pcall(hb.canBeAttached, hb, slot, item)
    return ok and r == true
end

-- ----------------------------------------------------------------------------
-- ZeD.Belt — verbs (vanilla's own calls)
-- ----------------------------------------------------------------------------
function B.activate(playerNum, i)
    local hb = B.hotbar(playerNum)
    if not hb then return end
    if hb:isAllowedToActivateSlot() then hb:activateSlot(i) end
end

function B.attach(playerNum, item, i)
    local hb = B.hotbar(playerNum)
    local slot = hb and hb.availableSlot and hb.availableSlot[i]
    if not (slot and item) or not B.fits(hb, i, item) then return false end
    local model = slot.def.attachments[item:getAttachmentType()]
    hb:attachItem(item, model, i, slot.def, true)
    return true
end

function B.detach(playerNum, item)
    local hb = B.hotbar(playerNum)
    if hb and item then hb:removeItem(item, true) end
end

-- Equip into a hand ("p", "s" or "both"), as vanilla's hand slots do on a drop
function B.equipHand(playerNum, item, which)
    local chr = getSpecificPlayer(playerNum)
    if not (chr and item) then return end
    if isForceDropHeavyItem and isForceDropHeavyItem(item) then
        ISInventoryPaneContextMenu.equipHeavyItem(chr, item); return
    end
    local both = call(item, "isRequiresEquippedBothHands") == true
    if which == "both" then
        ISInventoryPaneContextMenu.equipWeapon(item, true, true, playerNum)
    elseif which == "s" then
        ISInventoryPaneContextMenu.equipWeapon(item, false, both, playerNum)
    else
        ISInventoryPaneContextMenu.equipWeapon(item, true, both, playerNum)
    end
end

-- What a hand accepts from a drag (vanilla ISEquippedItem:getDraggedEquippableItem)
function B.handTakes(item)
    if not item or tostring(getCore():getGameMode()) == "Tutorial" then return false end
    local si = call(item, "getScriptItem")
    if si and call(si, "getReplaceWhenUnequip") then return false end
    if call(item, "IsWeapon") then return (call(item, "getCondition") or 0) > 0 end
    if call(item, "IsFood") or call(item, "IsClothing") then return false end
    return true
end

-- The slot's list (instead of vanilla's radial): what fits from the main
-- inventory, and REMOVE for what is in it. A context menu at (x, y).
function B.slotMenu(playerNum, i, x, y)
    local hb = B.hotbar(playerNum)
    local slot = hb and hb.availableSlot and hb.availableSlot[i]
    if not slot then return nil end
    local chr = hb.chr
    local context = ISContextMenu.get(playerNum, x, y)
    local any = false
    local inv = chr:getInventory():getItems()
    for n = 0, inv:size() - 1 do
        local item = inv:get(n)
        if not hb:isItemAttached(item) and call(item, "getAttachmentType") and (call(item, "getCondition") or 0) > 0
           and B.fits(hb, i, item) then
            local opt = context:addOption(item:getDisplayName(), hb, ISHotbar.onRadialAttach, item, i, slot.def.attachments[item:getAttachmentType()])
            opt.itemForTexture = item
            any = true
        end
    end
    local cur = hb.attachedItems and hb.attachedItems[i]
    if cur then
        local label = (string.gsub(getText("ContextMenu_HotbarRadialRemove", cur:getDisplayName()), "<br>", " "))
        context:addOption(label, hb, ISHotbar.onRadialRemove, cur)
        any = true
    end
    if not any then
        local o = context:addOption(getText("ContextMenu_NoWeaponsAvailable"))
        o.notAvailable = true
    end
    return context
end

-- A right-click on slot i: vanilla's slot menu (the item's own menu plus an
-- Attach list). Vanilla skips it while paused; then the item's menu, or the
-- slot's list when it is empty.
function B.rightMenu(playerNum, i, x, y)
    local hb = B.hotbar(playerNum)
    if not (hb and hb.availableSlot and hb.availableSlot[i]) then return end
    local paused = UIManager.getSpeedControls() and UIManager.getSpeedControls():getCurrentGameSpeed() == 0
    if not paused then
        pcall(hb.doMenu, hb, i)
        return
    end
    local item = hb.attachedItems and hb.attachedItems[i]
    if item then
        ISInventoryPaneContextMenu.createMenu(playerNum, true, { item }, x or getMouseX(), y or getMouseY())
    else
        B.slotMenu(playerNum, i, x or getMouseX(), y or getMouseY())
    end
end

-- The old D-pad Left wheel's content: weapons in the bags (not on the belt)
-- and the best light (vanilla ISDPadWheels.onDisplayLeft)
function B.otherWeapons(playerObj)
    local out = {}
    local hb = B.hotbar(playerObj:getPlayerNum())
    local best, bestEq = nil, nil
    local inv = playerObj:getInventory():getItems()
    for n = 0, inv:size() - 1 do
        local item = inv:get(n)
        if instanceof(item, "HandWeapon") and item:getCondition() > 0 then
            if not (hb and hb:isItemAttached(item)) and not playerObj:isEquipped(item) then
                out[#out + 1] = { item = item, kind = "weapon" }
            end
        elseif call(item, "canEmitLight") then
            if not best or best:getLightStrength() < item:getLightStrength() then best = item end
            if playerObj:isEquipped(item) or (hb and hb:isItemAttached(item)) then  -- (vanilla's isEquippedOrAttached is local to ISDPadWheels, out of reach: its test inline)
                if not bestEq or bestEq:getLightStrength() < item:getLightStrength() then bestEq = item end
            end
        end
    end
    best = bestEq or best
    if best then out[#out + 1] = { item = best, kind = "light" } end
    return out
end

-- ----------------------------------------------------------------------------
-- ZeD_BeltHUD — the organism (player one; a top-level panel)
-- ----------------------------------------------------------------------------
ZeD_BeltHUD = ZeD_BeltHUD or ZeD_Panel:derive("ZeD_BeltHUD")

function ZeD_BeltHUD:new(playerNum)
    local o = ZeD_Panel:new(0, 0, 10, 10)
    setmetatable(o, self)
    self.__index = self
    o.playerNum = playerNum or 0
    o._zedLabel = "Belt"
    o._hintsOverBoxes = true   -- (its names are kept inside it, over the boxes beside: ZeD.Atoms.drawPendingHover)
    o.backgroundColor = { r = 0, g = 0, b = 0, a = 0 }
    o.borderColor = { r = 0, g = 0, b = 0, a = 0 }
    o._boxes = {}
    -- the belt keeps its own focus model: it tells ZeD.Focus.mark which box has the controller (solid = no square
    -- wash under a round hand; padMark)
    o._mkOpts = { win = o, focused = true }
    o._mkSolid = { win = o, focused = true, solid = true }
    return o
end

function ZeD_BeltHUD:player() return getSpecificPlayer(self.playerNum) end

-- Should the belt show? (not dead, not in the driver's seat, UI not toggled off,
-- not in safe mode: SafeMode.lua, vanilla's hotbar is back then)
-- p at the wheel of v (a car that can't say: read as the driver's, the belt hidden as before) (KISS #56)
function B.driving(v, p)
    local ok, d = pcall(function() return v:isDriver(p) end)
    return (not ok) or d == true
end
function ZeD_BeltHUD:wanted()
    if ZeD.Safe.on("belt") then return false end
    local p = self:player()
    if not p or p:isDead() then return false end
    -- (only the driver loses it, to the dash, as the game hides its own bar only from the driver (ISHotbar);
    -- a passenger keeps the belt: KISS #56)
    local v = p:getVehicle()
    if v and B.driving(v, p) then return false end
    if ISUIHandler and ISUIHandler.allUIVisible == false then return false end
    if tostring(getCore():getGameMode()) == "Tutorial" then return false end
    return B.hotbar(self.playerNum) ~= nil
end

-- THE SPEED KEYS STAY PUT (time controls, the director, Nov 22 2026: "put the time controls in the same spot no matter
-- what"): while the belt hides from the driver (KISS #56) the panel stays up at its home with the speed keys alone,
-- laid out as the whole belt is, so the keys never move; nothing else of the belt draws or takes a click. Not on a
-- server (the server sets the time), and not where the whole belt is away for another reason (safe mode, the UI
-- hidden, the tutorial, no character).
function ZeD_BeltHUD:keysOnly()
    -- (the driver's seat first: the cheap test that rules out most ticks)
    local p = self:player()
    if not p or p:isDead() then return false end
    local v = p:getVehicle()
    if not (v and B.driving(v, p)) then return false end
    if (isClient and isClient()) or ZeD.Safe.on("belt") then return false end
    if ISUIHandler and ISUIHandler.allUIVisible == false then return false end
    if tostring(getCore():getGameMode()) == "Tutorial" then return false end
    return B.hotbar(self.playerNum) ~= nil
end

-- The driver's speed keys over a dash (QA 4K, Nov 22 2026: at the belt's home they drew inside the dash's plate).
-- Given the panel's home top sy, its boxes (panel pixels), the dash's top edge on screen (nil: no dash up) and the gap,
-- returns the panel's top: sy when the keys already clear the dash, else lifted so the lowest key's bottom stands gap
-- above the dash's top (the same rule the hint strip keeps). Only the top changes: the keys keep their x.
function B.keysClearOfDash(boxes, sy, dashTop, gap)
    if not dashTop then return sy end
    local bot = nil   -- the lowest key's bottom edge, in panel pixels
    for _, b in ipairs(boxes or {}) do
        if b.kind == "speed" and (not bot or b.y + b.h > bot) then bot = b.y + b.h end
    end
    if not bot then return sy end
    local limit = dashTop - gap   -- (where the keys' bottom may reach at most)
    if sy + bot > limit then return limit - bot end
    return sy
end

-- the same box across frames (the layout rebuilds the box tables every frame)
local function sameBox(a, b)
    return a ~= nil and b ~= nil and a.kind == b.kind and a.i == b.i and a.which == b.which and a.id == b.id
end

-- The controller's place is a box's number, and a new layout can put a box in before it or take one away (the ammo tab
-- when a gun is drawn, the notice, chat): it goes on with the box it was on; with that box gone, it stays inside the row
-- and off the ammo tab, which takes no press (QA's hunt c22-B1, Dec 22 2026: A then put the off hand's item away).
function ZeD_BeltHUD:_padFollow(was)
    local g, boxes = self._gp, self._boxes
    for i, b in ipairs(boxes) do
        if sameBox(was, b) and was.n == b.n then g.idx = i; return end
    end
    g.idx = math.max(1, math.min(g.idx, #boxes))
    if boxes[g.idx] and boxes[g.idx].kind == "ammo" then g.idx = g.idx - 1 end
end

-- The layout, kept while nothing it is built from changes (a draw-cost saving): the token table
-- (theme, accent, text size, UI scale and art zoom all make a new one), the character, the slots and their kinds,
-- the worn watch and its plate and wrist; the slots' materials are looked up again every second. Only
-- the boxes' slot records are refreshed every frame (what is in them, the key that draws them). Returns the size.
function ZeD_BeltHUD:_layoutCached(slots)
    local T = ZeD.T
    local p = self:player()
    local wItem, wPlate, wWrist = nil, nil, nil
    if ZeD.Watch and ZeD.Watch.beltWatch then wItem, wPlate, wWrist = ZeD.Watch.beltWatch(p) end
    local L = self._lk
    local n = #slots
    local chat = (ZeD.Chat and ZeD.Chat.onBelt and ZeD.Chat.onBelt()) or false
    local pvp = B.pvpWords(p) or false
    -- (the Messages notice's place on player one's row: Belt row, the director, Nov 23 2026)
    local notice = B.noticeOnRow(self.playerNum)
    -- (the gun's capacity too: the ammo tab is as wide as its rounds need)
    local am = self:_ammoState(p)
    local ammo = am and (tostring(am.max) .. (am.chamber and "c" or "")) or false
    -- (one item in both hands: the off hand slides in under the main hand)
    local pri = p and p:getPrimaryHandItem()
    local two = pri ~= nil and pri == p:getSecondaryHandItem()
    local now = getTimestampMs and getTimestampMs() or 0
    local simple = B.simple()
    local xsig = self:_extrasNow(p)    -- (other mods' boxes, B.addBox: which show, and their layout keys)
    local dirty = L == nil or L.T ~= T or L.p ~= p or L.n ~= n or L.wItem ~= wItem or L.wPlate ~= wPlate
        or L.wWrist ~= wWrist or L.ammo ~= ammo or L.two ~= two or L.simple ~= simple or L.chat ~= chat or L.pvp ~= pvp
        or L.notice ~= notice or L.xsig ~= xsig or not self._provAt or now - self._provAt > 1000
    if not dirty then
        local types = L.types
        for i = 1, n do
            local s = slots[i]
            if types[i] ~= (s and s.slot and s.slot.slotType) then dirty = true; break end
        end
    end
    if dirty then
        self._tailChat, self._tailPvp, self._tailNotice = chat, pvp, notice
        local was = self._gp and self._boxes and self._boxes[self._gp.idx]
        local w, h = self:_layout(slots, wItem, wPlate, wWrist, ammo, two)
        if was then self:_padFollow(was) end
        local types = {}
        for i = 1, n do
            local s = slots[i]
            types[i] = s and s.slot and s.slot.slotType
        end
        self._lk = { T = T, p = p, n = n, wItem = wItem, wPlate = wPlate, wWrist = wWrist, ammo = ammo, two = two,
                     simple = simple, types = types, w = w, h = h, chat = chat, pvp = pvp, notice = notice,
                     xsig = xsig }
        return w, h
    end
    for _, b in ipairs(self._boxes) do
        if b.kind == "slot" then b.s = slots[b.i] end
    end
    return L.w, L.h
end

-- Other mods' boxes (B.addBox) this frame: self._xs[id] = the state each spec gave, self._xlist the ids in order.
-- Returns the layout key ("" with none), so a box coming, going or changing its key lays the belt out again.
function ZeD_BeltHUD:_extrasNow(p)
    local xs, xlist, sig = {}, {}, ""
    for _, r in ipairs(B._extras) do
        local ok, st = pcall(r.spec.state, p, self.playerNum)
        if ok and type(st) == "table" then
            xs[r.id] = st
            xlist[#xlist + 1] = r.id
            sig = sig .. r.id .. "=" .. tostring(st.key or "") .. ";"
        end
    end
    self._xs, self._xlist = xs, xlist
    return sig
end

-- the boxes of other mods after the strap: returns the new x
function ZeD_BeltHUD:_extraBoxes(boxes, x, by, box)
    for _, id in ipairs(self._xlist or {}) do
        x = x + ZeD.T.px(END_GAP)
        boxes[#boxes + 1] = { kind = "extra", id = id, x = x, y = by, w = box, h = box }
        x = x + box
    end
    return x
end

local function extraSpec(id)
    for _, r in ipairs(B._extras) do if r.id == id then return r.spec end end
    return nil
end

-- A click, a right-click, A or X on another mod's box: its menu (pad: anchored on the box, the pad's focus in it)
function ZeD_BeltHUD:_extraMenu(b, pad)
    local spec, st = extraSpec(b.id), self._xs and self._xs[b.id]
    if not (spec and st and spec.menu) then return nil end
    local ax, ay = self:getAbsoluteX() + b.x + math.floor(b.w / 2), self:getAbsoluteY() + b.y
    local ok, ctx = pcall(spec.menu, self.playerNum, st, pad and ax or getMouseX(), pad and ay or getMouseY(), pad)
    if not ok then
        if ZeD.logOnce then ZeD.logOnce("Belt: a mod's box menu failed (" .. tostring(b.id) .. ")", ctx) end
        return nil
    end
    return ctx
end

-- Layout: boxes keyed for hit testing; returns the panel size
-- THE GAME'S SPEED KEYS AT THE BELT ROW'S RIGHT END (KISS #22; the one place for them, time controls, the director,
-- Nov 22 2026): a row of five, one press each, as the game's corner keys
-- (Pause, Play, Fast forward x1 and x2, Wait), the one in use lit. On a server the server sets the time: no row.
B.SPEED_KEY, B.SPEED_GAP = 20, 2                         -- a key's size and the gap between keys (design units)
-- the gap that sets the bag button off the belt on its left and the speed keys off it on its right: about one
-- icon's worth, the bag button's own size (LAMP) (Belt row, the director, Nov 22 2026; the speed keys took the
-- Messages note's place: time controls, the director, Nov 22 2026)
B.ICON_GAP = LAMP
B.SPEED_ICONS = { [0] = "pause", "play", "ff1", "ff2", "wait" }
B.SPEED_WORDS = { [0] = "UI_optionscreen_binding_Pause", "IGUI_BackButton_Play", "IGUI_BackButton_FF1", "IGUI_BackButton_FF2", "IGUI_BackButton_FF3" }
-- the row's boxes from x, on the belt's right, an icon's gap (B.ICON_GAP) after its end; returns the new x
-- (time controls, the director, Nov 22 2026: "Time controls to the right side of the belt, not on the left. And
-- since the note's moving into the corner, they can take the spot where the note was.")
function ZeD_BeltHUD:_speedBoxes(boxes, x, h)
    if isClient() then return x end
    local px = ZeD.T.px
    local k, g = px(B.SPEED_KEY), px(B.SPEED_GAP)
    x = x + px(B.ICON_GAP)
    for n = 0, 4 do
        boxes[#boxes + 1] = { kind = "speed", n = n, x = x, y = math.floor((h - k) / 2), w = k, h = k }
        x = x + k + ((n < 4) and g or 0)
    end
    return x
end
-- the speed in use, as the watch reads it (0 paused .. 4 Wait)
function B.speedNow()
    local sc = UIManager.getSpeedControls()
    return sc and sc:getCurrentGameSpeed() or 1
end
-- a speed key pressed: the watch's own speed keys (ZeD_Watch's _setSpeed, through the game's speed controls)
function B.speedKey(n)
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    if ZeD.Watch and ZeD.Watch.act then ZeD.Watch.act("speed" .. tostring(n)) end
end
-- the bag button pressed: the windows as the inventory key opens them (mouse), or the pad's Y tap (pad: both open, the
-- pad in the Character window) (KISS #16)
-- With a bag picked (B.bagChosen) it opens the windows on that bag alone; the Pocket (the main inventory) as before.
-- (Belt row, the director, Nov 22 2026)
function B.bagAct(pn, pad)
    local CW = ZeD_CharacterWindow
    if not CW then return end
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    local okP, pick = pcall(B.bagChosen, getSpecificPlayer(pn or 0), pn)
    if not okP then pick = nil end
    local inv = pick and pick.id and pick.inv   -- nil: the Pocket
    if not pad then
        -- a second click on the bag already showing alone closes the pair, as the Pocket's second click does
        local both = CW.isOpen and CW.isOpen(pn) and ZeD_WorldWindow and ZeD_WorldWindow.isOpen and ZeD_WorldWindow.isOpen(pn)
        if not inv or (both and CW.showsBagAlone and CW.showsBagAlone(pn, inv)) then
            if CW.toggleBothPaired then CW.toggleBothPaired(pn) end
            return
        end
        if not both and CW.toggleBothPaired then CW.toggleBothPaired(pn) end   -- (opens only what is shut)
        if CW.showBagAlone then pcall(CW.showBagAlone, pn, inv) end
        return
    end
    if CW.ensureBothOpenForGamepad then pcall(CW.ensureBothOpenForGamepad, pn) end
    local win = CW.getWindow and CW.getWindow(pn)
    local F = ZeD.Input and ZeD.Input.Focus
    if win and F and F.claimFocus then pcall(F.claimFocus, win) end
    if inv and CW.showBagAlone then pcall(CW.showBagAlone, pn, inv) end
end
-- THE BUCKLE OPENS INFO (buckle, the director, Nov 22 2026: "Clicking LMB on the belt buckle opens up the character
-- tab."): a left click on Full's profession buckle opens the Character window on its Info tab (the game's "Info" page,
-- tab id "identity"), as the game's Info key does: shut, it opens on Info; open on another tab, it goes to Info;
-- showing Info after this click opened it, it closes again (KISS #25, Overrides/CharacterInfo.lua openTab's toggle).
-- Lite has no buckle. The buckle is not a pad stop (the pad walks the boxes).
B.BUCKLE_TAB = "identity"
function B.buckleAct(pn)
    pcall(function() ZeD.uiSound("UIActivateButton") end)
    local CW = ZeD_CharacterWindow
    local ok, done = false, false
    if CW and CW.openTab then ok, done = pcall(CW.openTab, pn or 0, B.BUCKLE_TAB, true) end
    if ok and done then return end
    -- (ZeD's windows given back: the game's own window on its Info page, as the game's key opens it)
    pcall(function()
        local w = getPlayerInfoPanel(pn or 0)
        if w then w:toggleView(xpSystemText and xpSystemText.info or getText("IGUI_XP_Info")) end
    end)
end
-- true over the buckle's place (Full only: Lite has none), x and y in the belt's pixels
function ZeD_BeltHUD:_overBuckle(x, y)
    local k = self._buckle
    return k ~= nil and not B.simple() and x >= k.x and x < k.x + k.w and y >= k.y and y < k.y + k.h
end

-- the bag button's hover words: the game's "Inventory" and its key, or the picked bag's name
function B.bagWords(pn)
    local okP, pick = pcall(B.bagChosen, getSpecificPlayer(pn or 0), pn)
    if not okP then pick = nil end
    if pick and pick.id then return pick.name end
    local name = getText("IGUI_InventoryTooltip")
    local ok, key = pcall(function()
        local code = getCore():getKey("Toggle Inventory")
        return (code and code ~= 0) and getKeyName(code) or nil
    end)
    if ok and key and key ~= "" then return ZeD.tr("UI_ZeD_Belt_SlotKey", name, key) end
    return name
end

-- THE BAG BUTTON'S PICK (Belt row, the director, Nov 22 2026): a right-click (the pad's X) lists the Pocket and every
-- bag he has on; the one picked is the button's icon and what its click opens, kept per character in his modData as
-- { id, type } (never the item itself). A picked bag he no longer has on falls back to the Pocket, the pick kept for
-- when it comes back on.
B.BAG_KEY = "ZeD_BeltBag"
B._bagCache = {}
-- the Pocket and the bags he has on (the Character window's strip's rule: a container he wears or holds), in his
-- inventory's order: { name, tex, inv, id (nil for the Pocket), ftype }
function B.bagList(p)
    local list = { { name = getText("IGUI_InventoryTooltip"), tex = getTexture("media/ui/Container_Pocket.png"), inv = p:getInventory() } }
    local items = p:getInventory():getItems()
    for i = 0, items:size() - 1 do
        local it = items:get(i)
        if call(it, "getCategory") == "Container" and p:isEquipped(it) and call(it, "getInventory") then
            list[#list + 1] = { name = it:getName(), tex = it:getTex(), inv = it:getInventory(), id = it:getID(), ftype = it:getFullType() }
        end
    end
    return list
end
-- (Dec 22 2026: every item of the main inventory was asked its kind twice a second, for the button's icon alone.)
local function bagEntry(it)
    return { name = it:getName(), tex = it:getTex(), inv = it:getInventory(), id = it:getID(), ftype = it:getFullType() }
end
-- the bag rec names among what he wears and holds (the game's isEquipped is exactly those), as the list would find it:
-- by its id, else the one of the same kind. Returns the entry or nil, and whether the whole list is needed: the game's
-- worn list can't be read, or two of that kind are on him (the first in his inventory counts, and only the list knows)
local function bagWorn(p, rec)
    local inv, worn = p:getInventory(), call(p, "getWornItems")
    if not worn then return nil, true end
    local n = worn:size()
    local byType = nil
    for i = -1, n - 1 do
        local it
        if i == -1 then it = p:getPrimaryHandItem() else it = worn:get(i):getItem() end
        for k = 1, (i == -1) and 2 or 1 do
            if k == 2 then
                local pri = it
                it = p:getSecondaryHandItem()
                if it == pri then it = nil end
            end
            if it and call(it, "getCategory") == "Container" and call(it, "getInventory") and call(it, "getContainer") == inv then
                if it:getID() == rec.id then return bagEntry(it), false end
                if it ~= byType and it:getFullType() == rec.type then
                    if byType then return nil, true end
                    byType = it
                end
            end
        end
    end
    return byType and bagEntry(byType) or nil, false
end
-- the picked entry (the Pocket when none is picked or the bag is not on him), looked up twice a second
function B.bagChosen(p, pn)
    if not p then return nil end
    local c = B._bagCache[pn or 0]
    local now = getTimestampMs and getTimestampMs() or 0
    if c and c.p == p and now - c.at < (ZeD.Refresh and ZeD.Refresh.ms(500) or 500) then return c.e end
    local rec = p:getModData()[B.BAG_KEY]
    local e, whole = nil, false
    if type(rec) == "table" and rec.id then e, whole = bagWorn(p, rec) end
    if not e and not whole then
        e = { name = getText("IGUI_InventoryTooltip"), tex = getTexture("media/ui/Container_Pocket.png"), inv = p:getInventory() }
    end
    if whole then
        local list = B.bagList(p)
        e = list[1]
        -- the same bag by its id; else one of the same kind (the same backpack swapped for another)
        local byType = nil
        for i = 2, #list do
            if list[i].id == rec.id then e = list[i]; byType = nil; break end
            if not byType and list[i].ftype == rec.type then byType = list[i] end
        end
        if byType then e = byType end
    end
    B._bagCache[pn or 0] = { p = p, at = now, e = e }
    return e
end
-- a pick from the list (ISContextMenu calls target, then the params: the target is nil)
function B.bagPick(_, pn, id, ftype)
    local p = getSpecificPlayer(pn or 0)
    if not p then return end
    p:getModData()[B.BAG_KEY] = id and { id = id, type = ftype } or nil
    B._bagCache[pn or 0] = nil
end
-- the list as a ZeD context menu at (x, y), each row with its bag's icon; returns the menu
function B.bagMenu(pn, x, y)
    local p = getSpecificPlayer(pn or 0)
    if not p then return nil end
    local ctx = ISContextMenu.get(pn or 0, x, y)
    -- the rows in the order added (the Pocket first), each drawn with its own icon, not ZeD's name-to-icon map
    -- (QA belt row run, Nov 22 2026)
    ctx.zedKeepOrder = true
    for _, e in ipairs(B.bagList(p)) do
        local opt = ctx:addOption(e.name, nil, B.bagPick, pn or 0, e.id, e.ftype)
        opt.iconTexture = e.tex
    end
    return ctx
end
-- (the row, left to right: the bag button, an icon's gap, the belt, an icon's gap, the speed keys (always, none on a
-- server), an icon's gap, the Messages notice (player one's row), then the chat key and the PvP marker on a server.
-- Belt row, the director, Nov 23 2026: "Belt, space, time, space, messages, chat")
function ZeD_BeltHUD:_layout(slots, wItem, wPlate, wWrist, ammo, two)
    local T = ZeD.T
    local px = T.px
    local n = #slots
    local k = B.closureAfter(slots)       -- the buckle / knot / clip splits the slots evenly
    local boxes = {}
    local hand, off, box = px(HAND), px(OFF_HAND), px(BOX)
    local x = 0
    -- seen from behind, as the camera sees the character: the off hand (the game's left) on the left of the main hand (the
    -- right), the pair at the left end of the belt, then the strap with the slots in key
    -- order. Boxes go in left to right (the controller walks them in this order; the off hand stays
    -- before the main hand so the main hand draws over it while it peeks).
    -- the worn watch (the "Watch" option) beside its own hand: left wrist left of the off hand, right
    -- wrist right of the main hand (outside the ammo tab)
    -- (wItem, wPlate, wWrist: ZeD.Watch.beltWatch, asked by _layoutCached)
    -- the box is the mini watch as drawn: its art at the whole zoom T.art; where that is
    -- taller than the hands (1.5: 92 px art, 84 px hands) the belt grows to it and the rest centre on it
    local mw, mh = 44 * T.art, 46 * T.art
    if ZeD.WatchMini and ZeD.WatchMini.size then mw, mh = ZeD.WatchMini.size() end
    local h = (wItem and mh > hand) and mh or hand
    local handY = math.floor((h - hand) / 2)
    local by = math.floor((h - box) / 2)
    local watchBox = wItem and { kind = "watch", item = wItem, plate = wPlate, wrist = wWrist, y = math.floor((h - mh) / 2), w = mw, h = mh } or nil
    -- the bag button first: one click or one A opens both windows (KISS #16), then a gap of one icon (the bag
    -- button's size) before the belt (Belt row, the director, Nov 22 2026: "it adds a little separation from the
    -- belt"). The speed keys are on the belt's right now (time controls, the director, Nov 22 2026)
    local bagW = px(LAMP)
    boxes[#boxes + 1] = { kind = "bag", x = x, y = math.floor((h - bagW) / 2), w = bagW, h = bagW }
    x = x + bagW + px(B.ICON_GAP)
    if watchBox and wWrist ~= "right" then
        watchBox.x = x
        boxes[#boxes + 1] = watchBox
        x = x + mw + px(WRIST)
    end
    -- the off hand, HAND_GAP from the main hand; with one item in both hands it slides in under the main
    -- hand, PEEK showing (a left-wrist watch moves with it; the buckle keeps the rest of the belt in place).
    -- peekW: how far its visible crescent reaches, where the two circles cross (the controller's mark's width)
    local offBox = { kind = "hand", which = "s", x = x, y = math.floor((h - off) / 2), w = off, h = off }
    boxes[#boxes + 1] = offBox
    if two then
        local r1, r2, d = off / 2, hand / 2, px(PEEK) + (hand - off) / 2
        offBox.peek = true
        offBox.peekW = math.min(off, math.ceil(r1 + (d * d + r1 * r1 - r2 * r2) / (2 * d)))
        x = x + px(PEEK)
    else
        x = x + off + px(HAND_GAP)
    end
    local mainBox = { kind = "hand", which = "p", x = x, y = handY, w = hand, h = hand }
    boxes[#boxes + 1] = mainBox
    self._mainBox = mainBox
    x = x + hand
    -- the ammo while the main hand holds a gun: a tab out from under the main hand, part of the gun (no strap under
    -- it), a slot's height, its left end under the circle's middle; its words and rounds start at the circle's right
    -- edge (cx) and are as wide as they need in this language. Drawn before the hands, so the circle covers its end.
    if ammo then
        local am = self._ammo and self._ammo.a
        local aw = self:_ammoWidth(am and am.max or 0, am and am.chamber)
        local tx = mainBox.x + math.floor(hand / 2)
        boxes[#boxes + 1] = { kind = "ammo", x = tx, y = by, w = x + aw - tx, h = box, cx = x }
        x = x + aw
    end
    if watchBox and wWrist == "right" then
        x = x + px(WRIST)
        watchBox.x = x
        boxes[#boxes + 1] = watchBox
        x = x + mw
    end
    -- the hands and the belt are set apart by the same icon's gap as the bag button and the speed keys (the
    -- director, Nov 23 2026: "Add a space between primary and the belt ... watch, secondary, primary, watch, space,
    -- belt"; every group's space even)
    x = x + px(B.ICON_GAP)
    if B.simple() then
        -- the Simple belt: the slots evenly spaced after the hands, no strap and no buckle. The middle of the slots
        -- goes on the screen's centre, as Full's buckle does (centred on its own width, a second
        -- item in the off hand moved every slot by half the hands' change)
        local slotsX = x
        for i = 1, n do
            boxes[#boxes + 1] = { kind = "slot", i = i, s = slots[i], x = x, y = by, w = box, h = box }
            x = x + box + px(SIMPLE_GAP)
        end
        if n > 0 then x = x - px(SIMPLE_GAP) end
        self._anchorX = math.floor((slotsX + x) / 2)
        x = self:_extraBoxes(boxes, x, by, box)
        -- the game's speed keys (KISS #22), always, an icon's gap off the belt where the Messages note was: the one
        -- place for the time controls (time controls, the director, Nov 22 2026: "put the time controls in the same spot
        -- no matter what"; none on a server, _speedBoxes)
        x = self:_speedBoxes(boxes, x, h)
        x = self:_tailBoxes(boxes, x, h)
        self._boxes = boxes
        self._strap, self._buckle, self._runs, self._closure = nil, nil, nil, nil
        -- (the layout cache's once-a-second clock, as the full belt sets it: without it Lite re-laid out every frame) (beast W41)
        self._provAt = getTimestampMs and getTimestampMs() or 0
        return x, h
    end
    self._anchorX = nil
    local strapX = x
    x = x + px(PAD)                       -- the slots sit PAD in from the strap's end (the buckle's place counts it)
    -- the buckle's place is its art at the whole zoom (58 x 40 texels at T.art)
    local buckW, buckH = BUCKLE_W * T.art, BUCKLE_H * T.art
    for i = 1, n do
        if i == k + 1 then
            if k == 0 then x = x + buckW + px(SIDE_GAP)        -- the closure opens the strap
            else x = x + px(SIDE_GAP) + buckW + px(SIDE_GAP) - px(GAP) end
        end
        boxes[#boxes + 1] = { kind = "slot", i = i, s = slots[i], x = x, y = by, w = box, h = box }
        x = x + box + px(GAP)
    end
    if n > 0 then x = x - px(GAP) end
    local buckleX
    if k == n then
        -- every slot on the left (one or none): the buckle closes the strap
        buckleX = x + px(SIDE_GAP)
        x = buckleX + buckW
    elseif k == 0 then
        buckleX = strapX + px(PAD)
    else
        buckleX = strapX + px(PAD) + k * box + (k - 1) * px(GAP) + px(SIDE_GAP)
    end
    x = x + px(PAD)
    local strapW = x - strapX
    -- other mods' boxes (B.addBox), past the strap's end
    x = self:_extraBoxes(boxes, x, by, box)
    -- the game's speed keys (KISS #22), always, an icon's gap past the strap's end where the Messages note was: the one
    -- place for the time controls (time controls, the director, Nov 22 2026: "put the time controls in the same spot no
    -- matter what"; none on a server, _speedBoxes)
    x = self:_speedBoxes(boxes, x, h)
    x = self:_tailBoxes(boxes, x, h)
    self._boxes = boxes
    local strapH = STRAP_H * T.art   -- the strap art's height at its whole zoom (STRAP_TEX_H texels)
    self._strap = { x = strapX, y = math.floor((h - strapH) / 2), w = strapW, h = strapH }
    -- each slot's material, the waist belt's under the buckle: providers looked up once a second, and at once when
    -- the slots change (clothes put on or off)
    local now = getTimestampMs and getTimestampMs() or 0
    local sig = ""
    for _, bx in ipairs(boxes) do
        if bx.kind == "slot" then sig = sig .. tostring(bx.s and bx.s.slot and bx.s.slot.slotType or "") .. ";" end
    end
    if sig ~= self._provSig or not self._provAt or now - self._provAt > 1000 then
        self._provAt, self._provSig = now, sig
        self._prov = providers(self:player())
    end
    local prov = self._prov or {}
    local mats, slotBoxes = {}, {}
    for _, bx in ipairs(boxes) do
        if bx.kind == "slot" then
            slotBoxes[#slotBoxes + 1] = bx
            mats[#mats + 1] = B.materialFor(bx.s and bx.s.slot and bx.s.slot.slotType or "", prov)
        end
    end
    local waist = (prov.SmallBeltLeft or prov.SmallBeltRight) and
        B.materialFor(prov.SmallBeltLeft and "SmallBeltLeft" or "SmallBeltRight", prov) or "leather"
    self._buckle = { x = buckleX, y = math.floor((h - buckH) / 2), w = buckW, h = buckH }
    -- the closure's art: 58 x 40 at the whole multiple ck (T.art, the nearest whole zoom), filling the buckle's place
    local ck = T.art
    local cx = buckleX + math.floor((buckW - BUCKLE_W * ck) / 2)
    local kind = B.CLOSURE[waist]
    local hole = nil
    if kind == "knot" and closureTexture("knot") then hole = { cx + B.KNOT_CUT[1] * ck, cx + B.KNOT_CUT[2] * ck } end
    self._runs = B.strapRuns(strapX, strapW, slotBoxes, mats, waist, k, px(GAP), hole)
    self._waist = waist
    local chh = (kind and B.CLOSURE_H[kind]) or BUCKLE_H
    self._closure = { kind = kind, x = cx, y = self._buckle.y + math.floor((buckH - chh * ck) / 2), k = ck, h = chh }
    return x, h
end

function ZeD_BeltHUD:boxAt(x, y)
    for _, b in ipairs(self._boxes) do
        if x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h then
            -- the peeking off hand is only the part the main hand does not cover
            local m = b.peek and self._mainBox
            local r = m and m.w / 2
            if not (m and (x + 0.5 - m.x - r) ^ 2 + (y + 0.5 - m.y - r) ^ 2 < r * r) then return b end
        end
    end
    return nil
end

-- The dragged items (a ZeD inventory drag sets ISMouseDrag.dragging). The list is kept for one drag, made again every
-- DRAG_MS (Dec 22 2026: it was made on every frame of a drag, every stack opened up)
local DRAG_MS = 250
local function draggedItems()
    local d = ISMouseDrag and ISMouseDrag.dragging
    if not d then B._drag = nil; return nil end
    local now = getTimestampMs and getTimestampMs() or 0
    local c = B._drag
    if c and c.d == d and c.n == #d and now >= c.at and now - c.at < DRAG_MS then return c.items end
    local ok, items = pcall(ISInventoryPane.getActualItems, d)
    if ok and items and #items > 0 then
        B._drag = { d = d, n = #d, at = now, items = items }
        return items
    end
    B._drag = nil
    return nil
end

-- THE BAG BUTTON TAKES A DROP (Belt row, the director, Nov 23 2026: "Bag lights, speed keys grey"). Of the dragged
-- items, the ones the bag the button has picked (B.bagChosen: the Pocket, the main inventory, by default) can take:
-- not already in it, not the bag itself, allowed by the bag's own rules (isItemAllowed), let through by an add-on's
-- rule (ZeD.ItemRules) and with room for their weight (hasRoomFor); none while a mod's gate refuses the bag
-- (ZeD.ContainerGates). Returns the bag's container (nil: no character or no bag) and the list.
function B.bagTakes(pn, items)
    local p = getSpecificPlayer(pn or 0)
    if not (p and items) then return nil, {} end
    local okP, pick = pcall(B.bagChosen, p, pn)
    local dest = okP and pick and pick.inv or nil
    if not dest then return nil, {} end
    local G, IRu = ZeD.ContainerGates, ZeD.ItemRules
    if G and G.refuses and G.refuses(dest, p) then return dest, {} end
    local out = {}
    for _, it in ipairs(items) do
        local src = call(it, "getContainer")
        local ok = src ~= dest and call(it, "getInventory") ~= dest   -- (in that bag already; the bag itself)
        if ok then ok = call(dest, "isItemAllowed", it) == true end
        if ok and IRu and IRu.check then ok = IRu.check(it, dest, p, src) == true end
        -- (its own weight must fit what the bag has left: the move takes them one by one, as the game's transfer)
        if ok then ok = call(dest, "hasRoomFor", p, call(it, "getUnequippedWeight") or 0) == true end
        if ok then out[#out + 1] = it end
    end
    return dest, out
end

-- What a box would do with the current drag: "fit" / "no" / nil
-- (while the belt draws one drag, a hand's and a slot's answer is kept DRAG_MS, and what every slot asks of an item, a
-- belt attachment and not broken, is asked once a second for all of them: Dec 22 2026, a drag of fifty things that
-- fit nowhere asked the game about each one for every slot and both hands, on every frame. A drop asks everything
-- anew, B.takeDrop.)
function ZeD_BeltHUD:_dropState(b, items)
    if not items then return nil end
    local dc = B._drag
    if dc and dc.items == items and (b.kind == "hand" or b.kind == "slot") then
        local now = getTimestampMs and getTimestampMs() or 0
        local cur = b.s and b.s.item
        local key = b.kind == "hand" and "hand" or b.i
        local m = self._dropKept
        if not m or m.d ~= dc.d or m.n ~= #items then m = { d = dc.d, n = #items }; self._dropKept = m end
        local c = m[key]
        if c and c.cur == cur and now >= c.at and now - c.at < DRAG_MS then return c.st, c.it end
        if not c then c = {}; m[key] = c end
        local list = items
        if b.kind == "slot" then
            if not (m.att and now >= m.attAt and now - m.attAt < 1000) then
                m.att, m.attAt = {}, now
                for _, it in ipairs(items) do
                    if call(it, "getAttachmentType") and not call(it, "isBroken") then m.att[#m.att + 1] = it end
                end
            end
            list = m.att
        end
        c.at, c.cur = now, cur
        c.st, c.it = self:_dropAsk(b, list)
        return c.st, c.it
    end
    return self:_dropAsk(b, items)
end
function ZeD_BeltHUD:_dropAsk(b, items)
    if b.kind == "bag" then
        -- (asked again at most every 250 ms for one drag: a long drag list costs a rule check an item)
        local now = getTimestampMs and getTimestampMs() or 0
        local c = self._bagDrop
        local d = ISMouseDrag and ISMouseDrag.dragging
        if not (c and c.d == d and c.n == #items and now >= c.at and now - c.at < 250) then
            local _, list = B.bagTakes(self.playerNum, items)
            c = { d = d, n = #items, at = now, fit = #list > 0 }
            self._bagDrop = c
        end
        return c.fit and "fit" or "no"
    end
    if b.kind == "notice" or b.kind == "speed" or b.kind == "watch" or b.kind == "ammo" or b.kind == "chat" or b.kind == "pvp" or b.kind == "extra" then return "no" end
    if b.kind == "hand" then
        for _, it in ipairs(items) do if B.handTakes(it) then return "fit", it end end
        return "no"
    end
    local hb = B.hotbar(self.playerNum)
    for _, it in ipairs(items) do
        if it ~= (b.s and b.s.item) and B.fits(hb, b.i, it) then return "fit", it end
    end
    return "no"
end

-- ----------------------------------------------------------------------------
-- Drawing
-- ----------------------------------------------------------------------------
local function dashedBorder(p, x, y, w, h, c, t)
    local d, g = t * 4, t * 3
    local xx = x
    while xx < x + w do
        local l = math.min(d, x + w - xx)
        p:drawRect(xx, y, l, t, 1, col(c)); p:drawRect(xx, y + h - t, l, t, 1, col(c))
        xx = xx + d + g
    end
    local yy = y
    while yy < y + h do
        local l = math.min(d, y + h - yy)
        p:drawRect(x, yy, t, l, 1, col(c)); p:drawRect(x + w - t, yy, t, l, 1, col(c))
        yy = yy + d + g
    end
end

-- A filled circle in the box (x, y, s x s), made of one-pixel screen rows like ZeD.Atoms.drawStatusDot so its edge
-- is crisp at every scale; the hands are round, never square.
-- Its outline (ring), t screen pixels thick. The rows are worked out once per size (roundShape) and drawn as one
-- ready-made picture of exactly those pixels (ZeDUI/tools/physpx/d_rounds.py, media/textures/ZeD/belt/round/),
-- tinted: one draw instead of a rectangle per row (a draw-cost saving). A size with no picture
-- draws the rows, runs of equal rows merged into one rectangle.
local ROUND_DIR = "media/textures/ZeD/belt/round/"
local _round, _roundN = {}, 0
-- is there a picture for this size (the ranges d_rounds.py makes: RING_SIZES there, thickness -> first and last size)
-- (wide enough for the 56-unit main hand and the 44-unit off hand)
local RING_BAKED = { [1] = { 15, 78 }, [2] = { 17, 120 }, [3] = { 31, 84 }, [4] = { 23, 132 }, [6] = { 25, 132 },
                     [8] = { 50, 116 }, [12] = { 54, 120 } }
local function roundBaked(s, t)
    if not t then return s >= 31 and s <= 136 end
    local r = RING_BAKED[t]
    return r ~= nil and s >= r[1] and s <= r[2]
end
local function roundShape(s, t)
    local key = t and (s * 64 + t) or -s
    local e = _round[key]
    if e then return e end
    -- the rows: { y, x0, w } per run of pixels, exactly as the row-by-row drawing had them
    local rows = {}
    local rad = s / 2
    local inner = t and math.max(0, rad - t) or 0
    for row = 0, s - 1 do
        local dy = math.abs(row - rad + 0.5)
        local hw = math.floor(math.sqrt(math.max(0, rad * rad - dy * dy)) + 0.5)
        if hw > 0 then
            local cx = math.floor(rad)
            local iw = (t and dy < inner) and math.floor(math.sqrt(inner * inner - dy * dy) + 0.5) or 0
            if iw <= 0 then
                rows[#rows + 1] = { row, cx - hw, hw * 2 }
            else
                rows[#rows + 1] = { row, cx - hw, hw - iw }
                rows[#rows + 1] = { row, cx + iw, hw - iw }
            end
        end
    end
    -- the picture's box (what the rows cover) and the rows merged: a run under an identical run grows down
    local x0, x1, y0, y1 = nil, 0, 0, 0
    local rx, ry, rw, rh, n = {}, {}, {}, {}, 0
    local prevRow, prev, cur = -1, {}, {}     -- a run's key (x0, w) -> the rect it extends, on the row above / this row
    for _, r in ipairs(rows) do
        if r[3] > 0 then
            if x0 == nil then x0, x1, y0, y1 = r[2], r[2] + r[3], r[1], r[1] + 1 end
            if r[2] < x0 then x0 = r[2] end
            if r[2] + r[3] > x1 then x1 = r[2] + r[3] end
            if r[1] < y0 then y0 = r[1] end
            if r[1] + 1 > y1 then y1 = r[1] + 1 end
            if r[1] ~= prevRow then prev, cur, prevRow = cur, {}, r[1] end
            local k = (r[2] + 1024) * 4096 + r[3]
            local j = prev[k]
            if j and ry[j] + rh[j] == r[1] then
                rh[j] = rh[j] + 1
            else
                n = n + 1
                rx[n], ry[n], rw[n], rh[n] = r[2], r[1], r[3], 1
                j = n
            end
            cur[k] = j
        end
    end
    x0 = x0 or 0
    e = { ox = x0, oy = y0, bw = x1 - x0, bh = y1 - y0, n = n, x = rx, y = ry, w = rw, h = rh, tex = nil,
          path = roundBaked(s, t) and (ROUND_DIR .. (t and ("r" .. s .. "_" .. t) or ("d" .. s)) .. ".png") or nil }
    -- (a handful of sizes in use; a long scale walk starts the table over)
    _roundN = _roundN + 1
    if _roundN > 64 then _round, _roundN = {}, 1 end
    _round[key] = e
    return e
end
-- the picture, once it has loaded and matches the rows' box; false when there is none
local function roundTexture(e)
    if e.tex ~= nil then return e.tex end
    if not e.path then e.tex = false; return false end
    local tex = Texture.getSharedTexture(e.path, 3)    -- 3 = nearest filtering (drawn 1:1 either way)
    if not tex then e.tex = false; return false end
    if not tex:isReady() then return nil end           -- still loading: rows this frame
    if tex:getWidth() ~= e.bw or tex:getHeight() ~= e.bh then
        print("[ZeD] Belt: " .. e.path .. " is " .. tex:getWidth() .. "x" .. tex:getHeight() .. ", the rows need " .. e.bw .. "x" .. e.bh .. "; drawing rows")
        e.tex = false
        return false
    end
    e.tex = tex
    return tex
end
local function roundDraw(p, x, y, e, a, c)
    local tex = roundTexture(e)
    if tex then
        p:drawTextureScaledAspect(tex, x + e.ox, y + e.oy, e.bw, e.bh, a, c.r, c.g, c.b)
        return
    end
    local rx, ry, rw, rh = e.x, e.y, e.w, e.h
    for i = 1, e.n do p:drawRect(x + rx[i], y + ry[i], rw[i], rh[i], a, c.r, c.g, c.b) end
end
local function disc(p, x, y, s, a, c) roundDraw(p, x, y, roundShape(s, nil), a, c) end
local function ring(p, x, y, s, t, a, c) roundDraw(p, x, y, roundShape(s, t), a, c) end
-- a white block's hard shadow (WHITE BLOCKS): System 7's one unit right and down at 0.5, round under a round box
local function blockShadow(p, x, y, w, h, round)
    local u = ZeD.T.hair
    if round then disc(p, x + u, y + u, w, 0.5, SHADOW) else ZeD.Atoms.drawHardShadow(p, x, y, w, h) end
end
-- a white block's one-unit edge (the ink, or c): T.hair one-pixel borders, nested, as frameBox drew its lines. The
-- belt draws every frame, so this is one Java call a pixel of the edge's width where ZeD.Atoms.frame makes four
-- (Dec 6 2026, punch 292: a drawRectBorder is four Java calls itself, so at 4K, two pixels wide, that was eight;
-- an edge wider than a pixel is now four rects of its width, the same pixels)
local function inkEdge(p, x, y, w, h, c)
    c = c or INK
    local t = ZeD.T.hair
    if t > 1 and w > 2 * t and h > 2 * t then
        local a = c.a or 1
        p:drawRect(x, y, w, t, a, c.r, c.g, c.b)
        p:drawRect(x, y + h - t, w, t, a, c.r, c.g, c.b)
        p:drawRect(x, y + t, t, h - 2 * t, a, c.r, c.g, c.b)
        p:drawRect(x + w - t, y + t, t, h - 2 * t, a, c.r, c.g, c.b)
        return
    end
    for i = 0, t - 1 do p:drawRectBorder(x + i, y + i, w - 2 * i, h - 2 * i, c.a or 1, c.r, c.g, c.b) end
end
-- the part of a round shape inside (rx, ry, rw, rh) of its box: the same picture, cut (or its rows, cut)
local function roundDrawPart(p, x, y, e, a, c, rx, ry, rw, rh)
    local x0, y0 = math.max(rx, e.ox), math.max(ry, e.oy)
    local x1, y1 = math.min(rx + rw, e.ox + e.bw), math.min(ry + rh, e.oy + e.bh)
    if x1 <= x0 or y1 <= y0 then return end
    local tex = roundTexture(e)
    if tex then
        p:drawSubTexture(tex, x0 - e.ox, y0 - e.oy, x1 - x0, y1 - y0, x + x0, y + y0, x1 - x0, y1 - y0, a, c.r, c.g, c.b)
        return
    end
    local ex, ey, ew, eh = e.x, e.y, e.w, e.h
    for i = 1, e.n do
        local ax, ay = math.max(x0, ex[i]), math.max(y0, ey[i])
        local bx, by = math.min(x1, ex[i] + ew[i]), math.min(y1, ey[i] + eh[i])
        if bx > ax and by > ay then p:drawRect(x + ax, y + ay, bx - ax, by - ay, a, c.r, c.g, c.b) end
    end
end
-- A ring filled clockwise from twelve o'clock for f (0..1) of the way round: the hands' condition
-- (a straight bar looks odd in a circle; a ring slightly inset
-- sits better in it). Each quarter is the ring's picture cut
-- to that quarter; the last quarter is cut again where the fill ends, across the ring: down the
-- ring where it runs flat (near twelve, three, six, nine), along it where it runs upright, so a
-- thin ring ends square. Five draws at most, like the outline itself.
-- (its pieces: up to four boxes in the s x s box, { x0, y0, x1, y1 }, the last cut where the fill ends)
local function arcRects(s, t, f, out)
    out = out or {}
    for i = #out, 1, -1 do out[i] = nil end
    if f <= 0 then return out end
    local cx = math.floor(s / 2)
    local rad = s / 2 - t / 2                     -- the middle of the ring's thickness
    -- the quarters clockwise from twelve: their boxes (x0, y0, x1, y1) within the s x s box
    local Q = { { cx, 0, s, cx }, { cx, cx, s, s }, { 0, cx, cx, s }, { 0, 0, cx, cx } }
    local turn = math.min(1, f) * 4
    for q = 1, 4 do
        local part = math.min(1, turn - (q - 1))
        if part <= 0 then break end
        local b = Q[q]
        local x0, y0, x1, y1 = b[1], b[2], b[3], b[4]
        if part < 1 then
            local ang = part * math.pi / 2
            local early = part < 0.5               -- the first half of a quarter: the ring runs across the cut
            local d = math.floor(rad * (early and math.sin(ang) or math.cos(ang)) + 0.5)
            if q == 1 then if early then x1 = cx + d else y1 = cx - d end
            elseif q == 2 then if early then y1 = cx + d else x0 = cx + d end
            elseif q == 3 then if early then x0 = cx - d else y0 = cx + d end
            else if early then y0 = cx - d else x1 = cx - d end end
        end
        out[#out + 1] = { x0, y0, x1, y1 }
    end
    return out
end
local _arcBuf = {}
local function ringArc(p, x, y, s, t, f, a, c)
    if f <= 0 then return end
    local e = roundShape(s, t)
    for _, r in ipairs(arcRects(s, t, f, _arcBuf)) do
        roundDrawPart(p, x, y, e, a, c, r[1], r[2], r[3] - r[1], r[4] - r[2])
    end
end
-- A ring in n cells, cut like a pie (the director, Nov 11 2026: "you divide a ring like a pie or a clock from the
-- center to the edge ... You don't draw a grid. That's how you cut up a tin of brownies. Not a donut."): each pixel of
-- the band is the cell its middle's angle from twelve falls in, clockwise, and a gap g pixels wide runs along the
-- radius at every boundary, from the inner edge to the outer. The lit cells are drawn as ringArc draws a fill (the
-- picture, cut square where the fill ends) and then put right where that square cut and the radius part: those few
-- pixels, and the gaps, are worked out once per size and kept as rectangles.
--   ringSegs(s, t, n, g) -> { gaps = { rect }, fix = { [k] = { lit = { rect }, dark = { rect } } } }, rect = { x, y, w, h }
local _segs, _segsN = {}, 0
local function runsOf(px)
    -- pixels { [y * 4096 + x] = true } as rectangles: runs along each row, a run under an identical run grown down
    local keys = {}
    for k in pairs(px) do keys[#keys + 1] = k end
    table.sort(keys)
    local runs, prevRow, prev, cur = {}, -1, {}, {}
    local i = 1
    while i <= #keys do
        local y, x0 = math.floor(keys[i] / 4096), keys[i] % 4096
        local x1 = x0 + 1
        while i + 1 <= #keys and keys[i + 1] == y * 4096 + x1 do i = i + 1; x1 = x1 + 1 end
        if y ~= prevRow then prev, cur, prevRow = (y == prevRow + 1) and cur or {}, {}, y end
        local key = x0 * 4096 + (x1 - x0)
        local r = prev[key]
        if r and r[2] + r[4] == y then r[4] = r[4] + 1 else r = { x0, y, x1 - x0, 1 }; runs[#runs + 1] = r end
        cur[key] = r
        i = i + 1
    end
    return runs
end
local function ringSegs(s, t, n, g)
    local key = s .. ":" .. t .. ":" .. n .. ":" .. g
    local c = _segs[key]
    if c then return c end
    local e = roundShape(s, t)
    local cxp, cyp = math.floor(s / 2), s / 2          -- (the circle's middle as roundShape draws it)
    local step = 2 * math.pi / n
    local band = {}                                     -- [key] = the cell, or -1 in a gap
    local gaps = {}
    for i = 1, e.n do
        for yy = e.y[i], e.y[i] + e.h[i] - 1 do
            for xx = e.x[i], e.x[i] + e.w[i] - 1 do
                local dx, dy = xx + 0.5 - cxp, yy + 0.5 - cyp
                local ang = math.atan2(dx, -dy)
                if ang < 0 then ang = ang + 2 * math.pi end
                local cell = math.floor(ang / step) % n
                -- in a gap: within g/2 of a boundary's radius (measured square to it), on its side of the middle; a
                -- pixel exactly g/2 off counts on one side only, so a radius between two pixel columns (twelve, six)
                -- takes g of them, not g + 1
                for j = 0, n - 1 do
                    local th = j * step
                    local ux, uy = math.sin(th), -math.cos(th)
                    local off = dx * uy - dy * ux
                    if dx * ux + dy * uy > 0 and off > -g / 2 - 1e-9 + 1e-6 and off <= g / 2 + 1e-9 then cell = -1; break end
                end
                local k = yy * 4096 + xx
                band[k] = cell
                if cell < 0 then gaps[k] = true end
            end
        end
    end
    c = { gaps = runsOf(gaps), fix = {} }
    local buf = {}
    for k = 1, n - 1 do
        -- what ringArc lights for k cells, against what the pie says
        local rects = arcRects(s, t, k / n, buf)
        local lit, dark = {}, {}
        for pk, cell in pairs(band) do
            if cell >= 0 then
                local xx, yy = pk % 4096, math.floor(pk / 4096)
                local covered = false
                for _, r in ipairs(rects) do
                    if xx >= r[1] and xx < r[3] and yy >= r[2] and yy < r[4] then covered = true; break end
                end
                if covered and cell >= k then dark[pk] = true
                elseif not covered and cell < k then lit[pk] = true end
            end
        end
        c.fix[k] = { lit = runsOf(lit), dark = runsOf(dark) }
    end
    _segsN = _segsN + 1
    if _segsN > 32 then _segs, _segsN = {}, 1 end
    _segs[key] = c
    return c
end
B._disc, B._ring, B._roundShape, B._ringArc, B._ringSegs = disc, ring, roundShape, ringArc, ringSegs

function ZeD_BeltHUD:_drawStrap()
    local T = ZeD.T
    local s = self._strap
    local runs = self._runs or { { s.x, s.x + s.w, "leather" } }
    -- (performance mode draws the plain leather below: the art's pieces are clipped one by one, punch 292)
    if strapTexture("mid") and not (ZeD.Refresh and ZeD.Refresh.plain()) then
        -- the pixel-art straps: whole multiple k, centred on the strap's row; each run its own piece (its two
        -- cut ends and its middle repeated and clipped)
        local k = T.art   -- the nearest whole zoom
        local th, ew, tw = STRAP_TEX_H * k, STRAP_END * k, STRAP_TILE * k
        local y = s.y + math.floor((s.h - th) / 2)
        for _, r in ipairs(runs) do
            local rx0, rx1, mat = r[1], r[2], r[3]
            local L, M, R = matTexture(mat, "l"), matTexture(mat, "mid"), matTexture(mat, "r")
            if not (L and M and R) then L, M, R = strapTexture("l"), strapTexture("mid"), strapTexture("r") end
            local x0, x1 = rx0 + ew, rx1 - ew
            if x1 > x0 then
                self:setStencilRect(x0, y, x1 - x0, th)
                local xx = x0
                while xx < x1 do
                    self:drawTextureScaled(M, xx, y, tw, th, 1, 1, 1, 1)
                    xx = xx + tw
                end
                self:clearStencilRect()
            end
            self:drawTextureScaled(L, rx0, y, ew, th, 1, 1, 1, 1)
            self:drawTextureScaled(R, rx1 - ew, y, ew, th, 1, 1, 1, 1)
        end
        return
    end
    -- the art missing: the plain leather, no stitching
    local bands = 6
    for i = 0, bands - 1 do
        local f = i / (bands - 1)
        local y0 = s.y + math.floor(s.h * i / bands)
        local y1 = s.y + math.floor(s.h * (i + 1) / bands)
        self:drawRect(s.x, y0, s.w, y1 - y0, 1, LEATHER_TOP.r + (LEATHER_BOT.r - LEATHER_TOP.r) * f,
            LEATHER_TOP.g + (LEATHER_BOT.g - LEATHER_TOP.g) * f, LEATHER_TOP.b + (LEATHER_BOT.b - LEATHER_TOP.b) * f)
    end
    local e = T.px(1)
    self:drawRect(s.x, s.y, s.w, e, 1, col(LEATHER_EDGE))
    self:drawRect(s.x, s.y + s.h - e, s.w, e, 1, col(LEATHER_EDGE))
end

function ZeD_BeltHUD:_drawBuckle()
    local T = ZeD.T
    local b = self._buckle
    -- the closure by the waist belt's material (B.CLOSURE): the profession buckle on leather (and with no belt worn,
    -- the default leather strap), a knot on rope, the flat clip on webbing and nylon
    local c = self._closure
    local kind = c and c.kind or "buckle"
    if kind and kind ~= "buckle" then
        local tex = closureTexture(kind)
        if tex then self:drawTextureScaled(tex, c.x, c.y, BUCKLE_W * c.k, (c.h or BUCKLE_H) * c.k, 1, 1, 1, 1) end
        return
    end
    -- the profession's buckle, 58 x 40 at the whole zoom T.art (its place is that size), centred
    local p = self:player()
    local id = p and professionId(p)
    local tex = (id and buckleTexture(id)) or buckleTexture("unemployed")
    if tex then
        local k = T.art
        local w, h = 58 * k, 40 * k
        self:drawTextureScaledAspect(tex, b.x + math.floor((b.w - w) / 2), b.y + math.floor((b.h - h) / 2), w, h, 1, 1, 1, 1)
        return
    end
    local t = T.px(5)
    local half = math.floor(b.h / 2)
    -- the frame: brass, lit from above
    self:drawRect(b.x, b.y, b.w, t, 1, col(BRASS_A))
    self:drawRect(b.x, b.y + b.h - t, b.w, t, 1, col(BRASS_B))
    self:drawRect(b.x, b.y, t, half, 1, col(BRASS_A)); self:drawRect(b.x, b.y + half, t, b.h - half, 1, col(BRASS_B))
    self:drawRect(b.x + b.w - t, b.y, t, half, 1, col(BRASS_A)); self:drawRect(b.x + b.w - t, b.y + half, t, b.h - half, 1, col(BRASS_B))
    self:drawRectBorder(b.x, b.y, b.w, b.h, 1, col(BRASS_C))
    self:drawRectBorder(b.x + t, b.y + t, b.w - t * 2, b.h - t * 2, 1, col(BRASS_C))
    -- no bar across the middle (a buckle's frame is open); the
    -- strap shows through the open frame
end

-- The frame of a belt slot, from the live theme: the keyline in
-- the frame grey (T.frameS; Light's stands 3:1 off the slots' fill, where the strong border stood 2.3:1), inside a light
-- line where the theme has one (T.frameHi; Light's stands 3:1 off the leather strap), and the keyline doubled where the
-- theme's borders are thick (High contrast). Dark and High contrast keep the strong border.
local function frameBox(p, x, y, w, h, T)
    local fs, fh = T.frameS or T.borderS, T.frameHi
    local o = 0
    if fh and (fh.a or 1) > 0 then
        p:drawRectBorder(x, y, w, h, fh.a or 1, fh.r, fh.g, fh.b)
        o = 1
    end
    p:drawRectBorder(x + o, y + o, w - 2 * o, h - 2 * o, fs.a or 1, fs.r, fs.g, fs.b)
    if (T.borderW or 1) > 1 then
        local i = o + T.px(1)
        p:drawRectBorder(x + i, y + i, w - 2 * i, h - 2 * i, fs.a or 1, fs.r, fs.g, fs.b)
    end
end
B.frameBox = frameBox

-- The hands' condition: the slots' framed strip bent round inside the outline — the same chunky framed strip as
-- the other status bars, as the action bar's progress line is too (ZeD_ActionBar.lua).
-- One unit in from the two-unit outline and six units across: a frame line each side (T.borderS, two on
-- High contrast, as the strip's), the solid T.base well between, the cells clockwise from twelve. Whole
-- hairlines (T.line), so the frames and the outline keep one weight at every scale.
-- IN SEGMENTS, AS THE STRIPS ARE (the director, Nov 11 2026: "segmented bar on primary and secondary circle status
-- bar"): a condition in the status bar's five cells (ZeD.Atoms.statusSegsLit: rounded up, one red cell nearly
-- broken; its colour the status colour, the colour-blind set too), a fixed colour's meter (a liquid's) in the fill
-- bar's ten; the dark cells in T.surf3; a hairline gap in the well's colour between each two, cut like a pie, along
-- the radius (ringSegs). A ring: the well, the dark band, the lit arc and its few corrected pixels, the gaps, the
-- two frame lines.
local RING_IN, RING_T = 3, 6
local function rects(p, x, y, list, c)
    for _, r in ipairs(list) do p:drawRect(x + r[1], y + r[2], r[3], r[4], 1, c.r, c.g, c.b) end
end
local function condRing(p, b, f, T, fc)
    local ins, t, fw = T.line(RING_IN), T.line(RING_T), T.line(T.borderW)
    local x, y, s = b.x + ins, b.y + ins, b.w - ins * 2
    ring(p, x, y, s, t, 1, T.base)
    local A = ZeD.Atoms
    local n, k
    if fc then n = A.FILL_SEGS or 10; k = A.fillSegsLit(f, n)
    else n = A.STATUS_SEGS or 5; k = A.statusSegsLit(f) end
    local fx, fy, fs, ft = x + fw, y + fw, s - fw * 2, t - fw * 2
    local sg = ringSegs(fs, ft, n, T.hair or 1)
    ring(p, fx, fy, fs, ft, 1, T.surf3)                                     -- (the dark cells)
    if k > 0 then
        local lc = fc or A.statusColor(f)
        ringArc(p, fx, fy, fs, ft, k / n, 1, lc)
        local fix = sg.fix[k]
        if fix then rects(p, fx, fy, fix.lit, lc); rects(p, fx, fy, fix.dark, T.surf3) end
    end
    rects(p, fx, fy, sg.gaps, T.base)
    local bc, i = T.borderS, t - fw
    ring(p, x, y, s, fw, bc.a or 1, bc)
    ring(p, x + i, y + i, s - i * 2, fw, bc.a or 1, bc)
end
B._condRing = condRing

-- The pointer's wash (T.hover) on a pressable belt box; the hands' is a disc. Off while the controller's mark shows,
-- so a pointer left resting on the belt never lights a second box beside the pad's.
local function hoverWash(self, b, round)
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.cuesVisible and F.cuesVisible(self.playerNum) then return end   -- (this belt's player's marks)
    local hv = ZeD.T.hover
    if round then disc(self, b.x, b.y, b.w, hv.a or 0.2, hv)
    else self:drawRect(b.x, b.y, b.w, b.h, hv.a or 0.2, hv.r, hv.g, hv.b) end
end

-- The controller's mark on a belt box (ZeD.Focus.mark; the belt keeps its own focus model, so it says the box is
-- focused). The hands are circles: the one-wash look is a disc there (the same 0.55 ZeD_FocusPaint washes with), and
-- the other looks put a disc of the hover wash under the box and leave the hand, corners or ants to the overlay pass,
-- on the circle's bounding square. Returns true when the words must switch to T.textOnFocus.
local WASH_A = 0.55
local function padMark(self, b, round)
    local F = ZeD.Focus
    if not (F and F.mark) then return false end
    if not round then return F.mark(self, b.x, b.y, b.w, b.h, self._mkOpts) end
    if not F.isShowing(self, self._mkOpts) then return false end
    local T = ZeD.T
    if F.style() == "wash" then
        disc(self, b.x, b.y, b.w, WASH_A, T.accent)
        return true
    end
    local hv = T.hover
    disc(self, b.x, b.y, b.w, hv.a or 0.2, hv)
    -- solid: no square wash under the circle; the peeking off hand's mark is round its crescent only
    F.mark(self, b.x, b.y, b.peekW or b.w, b.h, self._mkSolid)
    return false
end

-- A slot's condition line is the library's framed strip (ZeD.Atoms.drawFillBar: 1u borderS frame, solid T.base well,
-- ten segments in the graduated status colours), 8u tall and 3u in from the box's sides and bottom; the picture
-- stands above it.
local STRIP_INSET = 3
local SLOT_PIC = 28
local SLOT_PIC_EDGE = 24   -- (with the edge strip over the condition strip)

-- a radio (a walkie) that is on lights its lamp as a light does (ZeD.ItemMore)
function B.radioOn(item)
    local IMo = ZeD.ItemMore
    return IMo ~= nil and IMo.radioOn(item) or false
end

-- A gun hanging on the belt: its rounds ("12+1") on a small paper tag at the box's right, over the strip; a jammed
-- one the jam's mark in the danger color instead (the hover card words it). bottom: the tag's foot.
function B.drawRounds(p, b, item, bottom)
    local IMo = ZeD.ItemMore
    local rounds, jammed = IMo.gun(item)
    if not rounds then return end
    local T, tm = ZeD.T, ZeD.TM
    if jammed then
        local s = T.px(12)
        local w = s + T.px(4)
        local x, y = b.x + b.w - w - T.px(2), bottom - s - T.px(4)
        p:drawRect(x, y, w, s + T.px(4), 1, col(T.danger))
        ZeD.Atoms.drawPxIcon(p, "unjam", x + T.px(2), y + T.px(2), s, 1, PAPER)
        return
    end
    local f1 = T.fontF1
    local th = tm:getFontHeight(f1)
    local tw = tm:MeasureStringX(f1, rounds) + T.px(4)
    local x, y = b.x + b.w - tw - T.px(2), bottom - th
    p:drawRect(x, y, tw, th, 1, col(PAPER))
    p:drawRectBorder(x, y, tw, th, 1, col(INK))
    p:drawText(rounds, x + T.px(2), y, INK.r, INK.g, INK.b, 1, f1)
end

function ZeD_BeltHUD:_drawBox(b, o)
    local T, tm = ZeD.T, ZeD.TM
    local p1 = T.px(1)
    local round = b.kind == "hand"
    -- a fill over the whole box: the hands' a circle, the slots' a square
    local function fill(a, c)
        if round then disc(self, b.x, b.y, b.w, a, c) else self:drawRect(b.x, b.y, b.w, b.h, a, col(c)) end
    end
    -- the white block: its hard shadow, then the paper (WHITE BLOCKS)
    blockShadow(self, b.x, b.y, b.w, b.h, round)
    fill(1, PAPER)
    if o.state == "fit" then fill(0.14, T.accent) end
    if o.state == "fitHover" then fill(0.22, T.accent) end
    -- the controller's mark, or the pointer's wash: under the picture and the words
    local onFocus = false
    if o.focus then onFocus = padMark(self, b, round)
    elseif o.hover then hoverWash(self, b, round) end
    local stripH = ZeD.Atoms.fillBarCompactH()
    local stripTop = b.h - T.px(STRIP_INSET) - stripH         -- (the slots: where the condition strip begins)
    -- (1.2, the extras list's #2) a blade's sharpness or a head's condition: a thin strip over the slot's condition
    -- strip, the picture a little smaller above both; a gun on the belt: its rounds, or its jam (ZeD.ItemMore)
    local IMo = (not round and o.item and not o.inHand and not o.ownMeter) and ZeD.ItemMore or nil
    local edgeF, edgeWord, edgeH = nil, nil, 0
    if IMo then edgeF, edgeWord = IMo.edge(o.item) end
    if edgeF then edgeH = IMo.edgeH(); stripTop = stripTop - edgeH - p1 end
    -- the item, or the slot's name when empty
    if o.item then
        local tex = call(o.item, "getTex")
        -- (the hands' picture fits inside their condition ring, centred; the slots' sits above their strip)
        local isz = (round and b.which == "p") and T.px(HAND_PIC) or T.px(edgeF and SLOT_PIC_EDGE or SLOT_PIC)
        if tex then
            local iy = round and (b.y + math.floor((b.h - isz) / 2)) or (b.y + math.floor((stripTop - isz) / 2))
            self:drawTextureScaledAspect(tex, b.x + math.floor((b.w - isz) / 2), iy, isz, isz, o.inHand and 0.25 or 1, 1, 1, 1)
        end
    elseif o.tex then
        -- (another mod's box with a picture of its own and no item: a side panel button, ZeD_SideButtons.lua)
        local isz = math.floor(b.w * 0.8)
        self:drawTextureScaledAspect(o.tex, b.x + math.floor((b.w - isz) / 2), b.y + math.floor((b.h - isz) / 2), isz, isz, 1, 1, 1, 1)
    elseif o.icon then
        -- an empty hand's icon, dim like the slots' names, centred in the ring (the main hand's larger)
        local box = T.px((b.which == "p") and HAND_ICON or HAND_ICON_OFF)
        local dc = onFocus and T.textOnFocus or INK
        ZeD.Atoms.drawPxIcon(self, o.icon, b.x + math.floor((b.w - box) / 2), b.y + math.floor((b.h - box) / 2), box, dc.a or 1, dc)
    elseif o.label then
        local f5 = T.fontF5
        local label = o.label
        local lw = tm:MeasureStringX(f5, label)
        -- a long name (a mod's slot) is cut to the box, ending in a full stop
        local room = b.w - T.px(4)
        if lw > room then
            while #label > 1 and tm:MeasureStringX(f5, label .. ".") > room do label = label:sub(1, -2) end
            label = label:gsub("%s+$", "") .. "."
            lw = tm:MeasureStringX(f5, label)
        end
        local dc = onFocus and T.textOnFocus or INK_DIM
        self:drawText(label, b.x + math.floor((b.w - lw) / 2), b.y + math.floor((b.h - tm:getFontHeight(f5)) / 2), dc.r, dc.g, dc.b, dc.a or 1, f5)
    end
    -- border: dashed accent while drawn, accent while a drop fits, else the block's ink edge (round on the hands)
    if round then
        if o.state == "fit" then ring(self, b.x, b.y, b.w, p1 * 2, 1, T.accent)
        elseif o.state == "fitHover" then ring(self, b.x, b.y, b.w, p1 * 3, 1, T.accent)
        else ring(self, b.x, b.y, b.w, T.hair, 1, INK) end
    elseif o.inHand then
        dashedBorder(self, b.x, b.y, b.w, b.h, T.accent, p1)
    elseif o.state == "fit" then
        self:drawRectBorder(b.x, b.y, b.w, b.h, 1, col(T.accent))
    elseif o.state == "fitHover" then
        self:drawRectBorder(b.x, b.y, b.w, b.h, 1, col(T.accent))
        self:drawRectBorder(b.x + p1, b.y + p1, b.w - p1 * 2, b.h - p1 * 2, 1, col(T.accent))
    else
        inkEdge(self, b.x, b.y, b.w, b.h)
    end
    -- the foot: In hand as a tag, or the condition (the framed ring inside the hands' outline, the framed strip on
    -- the slots)
    if round and o.item then
        local f, kind = B.meter(o.item, "hand")
        if f then condRing(self, b, f, T, B.meterColor(T, kind)) end
    elseif o.inHand then
        local text = ZeD.tr("UI_ZeD_Belt_InHand")
        local f5, th = T.fontF5, T.px(14)
        local tw = tm:MeasureStringX(f5, ZeD.textCase(text))
        local up = round and T.px(6) or 0                -- inside the circle's curve
        ZeD.Molecules.drawTag(self, b.x + math.max(0, math.floor((b.w - tw) / 2)), b.y + b.h - th - T.px(STRIP_INSET) - up, text, nil,
            { font = f5, h = th, textColor = onFocus and T.textOnFocus or nil })
    elseif o.item then
        -- (another mod's box brings its own meter, or none: o.ownMeter)
        local f, kind
        if o.ownMeter then f, kind = o.meter, o.meterKind else f, kind = B.meter(o.item, "slot") end
        if f then
            local ins = T.px(STRIP_INSET)
            local fc = B.meterColor(T, kind)
            ZeD.Atoms.drawFillBar(self, b.x + ins, b.y + b.h - ins - stripH, b.w - 2 * ins, f, fc == nil, fc, stripH)   -- (ten segments)
        end
        if edgeF then
            local ins = T.px(STRIP_INSET)
            ZeD.Atoms.drawFillBar(self, b.x + ins, b.y + stripTop, b.w - 2 * ins, edgeF, true, nil, edgeH, edgeWord)
        end
        if IMo then B.drawRounds(self, b, o.item, b.y + stripTop - p1) end
    end
    -- the key that draws it (another mod's box: its badge in the same place, on the dim tag)
    local keyTxt = o.key
    if keyTxt == nil and o.badge ~= nil then keyTxt = false end
    if keyTxt ~= nil then
        local f1 = T.fontF1
        local txt = o.key or o.badge or "-"
        local kh = tm:getFontHeight(f1)
        local kw = math.max(tm:MeasureStringX(f1, txt) + T.px(6), kh)
        local kc = o.key and T.accent or T.surf3
        self:drawRect(b.x, b.y, kw, kh, 1, col(kc))
        local tc = o.key and T.textOnAccent or (o.badge and T.text) or T.textDim
        self:drawText(txt, b.x + math.floor((kw - tm:MeasureStringX(f1, txt)) / 2), b.y, tc.r, tc.g, tc.b, 1, f1)
    end
    -- the side the slot is on, in the top right corner, as the key sits in the top left (the director, Nov 23 2026)
    local sideH = 0
    if o.side and not round then
        local f1 = T.fontF1
        local sh = tm:getFontHeight(f1)
        -- (a longer side word, e.g. Turkish "Sol" / "Sag", may not crowd the key's tag: past half the box less a
        -- gap it is cut to its first letter)
        local side = o.side
        local maxW = math.floor(b.w / 2) - T.px(2)
        if tm:MeasureStringX(f1, side) + T.px(6) > maxW then
            side = side:match("^[\1-\127\194-\244][\128-\191]*") or side
        end
        local sw = math.min(math.max(tm:MeasureStringX(f1, side) + T.px(6), sh), maxW)
        -- left and right are each other's negative, in every theme (the director, Nov 23 2026: "Black box, white
        -- text" for one, "Black text, white box" for the other): L the black box, R the white box
        local boxC = o.sideR and SIDE_WHITE or SIDE_BLACK
        local tc = o.sideR and SIDE_BLACK or SIDE_WHITE
        self:drawRect(b.x + b.w - sw, b.y, sw, sh, 1, boxC.r, boxC.g, boxC.b)
        -- (the white box on the paper: its ink edge, carrying on the block's own)
        if o.sideR then inkEdge(self, b.x + b.w - sw, b.y, sw, sh, SIDE_BLACK) end
        self:drawText(side, b.x + b.w - sw + math.floor((sw - tm:MeasureStringX(f1, side)) / 2), b.y, tc.r, tc.g, tc.b, 1, f1)
        sideH = sh
    end
    -- a light or walkie that is on
    if o.lit and not o.inHand then
        local d = T.px(6)
        local lx, ly = b.x + b.w - d - T.px(3), b.y + T.px(3) + sideH   -- (under the side mark)
        if round then                                       -- on the circle's upper right, inside its edge
            local rad = b.w / 2
            lx = b.x + math.floor(rad + rad * 0.62 - d / 2) - T.px(2); ly = b.y + math.floor(rad - rad * 0.62 - d / 2) + T.px(2)
        end
        -- a lamp on a lit light: hardware, so it stays round (status marks are squares; a lamp is a lamp)
        -- a lamp that is on glows the same in every theme: a bright amber on a thin near-black rim (QA, Nov 23 2026:
        -- the warning text colour it drew in is darkened to read as text, and in Light it was a brown dot, unlit)
        local p1 = T.px(1)
        ZeD.Atoms.drawLamp(self, lx - p1, ly - p1, d + 2 * p1, SIDE_BLACK)
        ZeD.Atoms.drawLamp(self, lx, ly, d, LAMP_ON)
    end
    if o.state == "no" then fill(NO_A, INK) end
end

-- a press on the chat key or the PvP marker (pad: from the controller)
-- pn: the belt's player (split view: the second player's marker opens their own Server tab)
function B.tailAct(kind, pad, pn)
    pn = pn or 0
    if kind == "chat" then
        if ZeD.Chat and ZeD.Chat.toggle then ZeD.Chat.toggle(pad) end
    elseif kind == "pvp" then
        -- the marker is a marker: the switch is in the Server tab, which it opens
        if ZeD_CharacterWindow and ZeD_CharacterWindow.openTab then
            local ok, shown = pcall(ZeD_CharacterWindow.openTab, pn, "server")
            -- (pressed on the controller: the pad goes to the Server tab, where the switch is)
            if pad and ok and shown and ZeD.AdminTab and ZeD.AdminTab.padFollow and ZeD_CharacterWindow.getWindow then
                ZeD.AdminTab.padFollow(ZeD_CharacterWindow.getWindow(pn), true)
            end
        end
    end
end

-- the PvP marker's words while the server's safety system is on ("PvP on", "PvP off 7"; nil otherwise), with "|z"
-- for the non-PvP zone outline: the layout's key (a change lays the belt out again)
-- (asked four times a second: the server's setting, the player's safety and the zone he stands in were eight guarded
-- questions on every frame of a server game. QA's hunt c22-S2, Dec 22 2026)
B.PVP_MS = 250
function B.pvpWords(p)
    if not (p and isClient() and ZeD.ServerTab and ZeD.ServerTab.pvpState) then return nil end
    local pn = p:getPlayerNum()
    B._pvpC = B._pvpC or {}
    local c = B._pvpC[pn]
    local now = getTimestampMs and getTimestampMs() or 0
    local ts = ZeD._trState and ZeD._trState.on
    if c and c.p == p and c.gen == ZeD._trGen and c.ts == ts and now >= c.at and now - c.at < (ZeD.Refresh and ZeD.Refresh.ms(B.PVP_MS) or B.PVP_MS) then return c.w end
    if not c then c = {}; B._pvpC[pn] = c end
    local pv = ZeD.ServerTab.pvpState(p)
    -- (kept per player: split view's two belts each show their own player's state)
    B._pvpOf = B._pvpOf or {}
    B._pvpOf[pn] = pv
    local t = nil
    if pv then
        t = ZeD.tr(pv.on and "UI_ZeD_Srv_PvPOn" or "UI_ZeD_Srv_PvPOff")
        if pv.left > 0 then t = t .. " " .. tostring(pv.left) end
        t = t .. (pv.zone and "|z" or "")
    end
    c.p, c.gen, c.ts, c.at, c.w = p, ZeD._trGen, ts, now, t
    return t
end

-- THE MESSAGES NOTICE ON THE ROW (Belt row, the director, Nov 23 2026: "Belt, space, time, space, messages, chat"; and,
-- asked whether he meant the Messages notice back on the row before chat: "Yes"). Player one's row keeps a place for
-- ZeD's Messages notice an icon's gap after the speed keys (after the belt on a server), the chat key an icon's gap
-- after it. The notice stays its own element (ZeD_ErrorBox.lua: its look, count, click, hint, the error marker and
-- Messages' balloons); it stands on this place while the belt draws (B.noticeScreen) and falls back to the screen's
-- corner when the belt is away (driving, hidden, dead, safe mode), so an error is never lost. The pad walks onto it
-- in row order; A opens Messages.
-- true when player pn's row has the notice's place: player one's, while the notice may show at all (E.rowWanted)
function B.noticeOnRow(pn)
    if (pn or 0) ~= 0 then return false end   -- (one notice for the whole screen, as the game's box was one)
    local E = ZeD.ErrorBox
    return E ~= nil and E.rowWanted ~= nil and E.rowWanted() == true
end
-- the notice's place, an icon's gap after x (the row's even group space); returns the new x
function ZeD_BeltHUD:_noticeBox(boxes, x, h)
    if not self._tailNotice then return x end
    local px = ZeD.T.px
    x = x + px(B.ICON_GAP)
    local lw = px(LAMP)   -- (the notice's own size, E.NOTE_U, is the same 38 units)
    boxes[#boxes + 1] = { kind = "notice", x = x, y = math.floor((h - lw) / 2), w = lw, h = lw }
    return x + lw
end
-- Where the notice stands on player pn's row: its screen x, y and size, or nil while the belt is not drawn or has no
-- place for it (the notice then stands in the screen's corner). The belt's home, not a mod's slide for one frame.
function B.noticeScreen(pn)
    local hud = B._huds[pn or 0]
    if not (hud and hud._drawn and hud:getIsVisible() and hud:wanted()) then return nil end
    for _, b in ipairs(hud._boxes) do
        if b.kind == "notice" then
            return (hud._homeX or hud:getX()) + b.x, (hud._homeY or hud:getY()) + b.y, b.w
        end
    end
    return nil
end

-- the tail at the row's right end (after the belt, or the speed keys): the Messages notice's place, the chat key,
-- then the PvP marker; returns the new x
function ZeD_BeltHUD:_tailBoxes(boxes, x, h)
    local T = ZeD.T
    local px = T.px
    x = self:_noticeBox(boxes, x, h)
    if self._tailChat then
        -- (the speed keys and the chat key: the row's even group space, the director, Nov 23 2026)
        x = x + px(B.ICON_GAP)
        local lw = px(LAMP)
        boxes[#boxes + 1] = { kind = "chat", x = x, y = math.floor((h - lw) / 2), w = lw, h = lw }
        x = x + lw
    end
    local pw = self._tailPvp
    if pw then
        local zone = pw:sub(-2) == "|z"
        local words = zone and pw:sub(1, -3) or pw
        local tw = ZeD.TM:MeasureStringX(T.fontF2, words)
        local bw = px(PVP_PAD) * 2 + px(6) + px(4) + tw
        local bh = px(PVP_H)
        x = x + px(END_GAP)
        boxes[#boxes + 1] = { kind = "pvp", words = words, zone = zone, x = x, y = math.floor((h - bh) / 2), w = bw, h = bh }
        x = x + bw
    end
    return x
end

-- the chat key: a box with a speech balloon in whole pixels and the count of new lines, as the Messages notice
function ZeD_BeltHUD:_drawChat(b, focus, hover)
    local T = ZeD.T
    local s1, ac = PAPER, T.accent      -- (the white block: the balloon in ink, its words' dots in the paper)
    blockShadow(self, b.x, b.y, b.w, b.h, false)
    self:drawRect(b.x, b.y, b.w, b.h, 1, s1.r, s1.g, s1.b)
    if focus then padMark(self, b, false)
    elseif hover then hoverWash(self, b, false) end
    inkEdge(self, b.x, b.y, b.w, b.h)
    local k = math.max(1, math.floor(b.h / 19))
    local bw, bh = 12 * k, 8 * k
    local bx, by = b.x + math.floor((b.w - bw) / 2), b.y + math.floor((b.h - bh - 2 * k) / 2)
    local c = INK
    self:drawRect(bx + k, by, bw - 2 * k, bh, 1, c.r, c.g, c.b)
    self:drawRect(bx, by + k, bw, bh - 2 * k, 1, c.r, c.g, c.b)
    self:drawRect(bx + 2 * k, by + bh, 2 * k, k, 1, c.r, c.g, c.b)
    self:drawRect(bx + 2 * k, by + bh + k, k, k, 1, c.r, c.g, c.b)
    -- three dots of words in the balloon
    for i = 0, 2 do self:drawRect(bx + 3 * k + i * 2 * k, by + 3 * k, k, 2 * k, 1, s1.r, s1.g, s1.b) end
    local un = ZeD.Chat and ZeD.Chat.unread and ZeD.Chat.unread() or 0
    if un > 0 then
        local t = tostring(un > 99 and "99" or un)
        local f = T.fontF1
        local tw, th = ZeD.TM:MeasureStringX(f, t), ZeD.TM:getFontHeight(f)
        local pw, ph = tw + T.px(6), th + T.px(2)
        local qx, qy = b.x + b.w - pw + T.px(4), b.y - T.px(4)
        -- (Hermit, Dec 2 2026: "dark colors only if there's going to be white text") the words in near-black or near-white, whichever reads on this fill (ZeD.textOn), not the theme's background: in Light that was a light gray on the light cards
        local ik = ZeD.textOn(ac)
        self:drawRect(qx, qy, pw, ph, 1, ac.r, ac.g, ac.b)
        self:drawText(t, qx + T.px(3), qy + T.px(1), ik.r, ik.g, ik.b, 1, f)
    end
end

-- the PvP marker: a status dot (danger while PvP is on, positive while off) and its words; a double outline in the
-- accent while inside a non-PvP zone
function ZeD_BeltHUD:_drawPvp(b, focus, hover)
    local T = ZeD.T
    blockShadow(self, b.x, b.y, b.w, b.h, false)
    self:drawRect(b.x, b.y, b.w, b.h, 1, PAPER.r, PAPER.g, PAPER.b)
    if focus then padMark(self, b, false)
    elseif hover then hoverWash(self, b, false) end
    -- (the block's ink edge; the accent's double line inside a non-PvP zone)
    local oc = b.zone and T.accent or INK
    inkEdge(self, b.x, b.y, b.w, b.h, oc)
    if b.zone then self:drawRectBorder(b.x + T.px(2), b.y + T.px(2), b.w - T.px(4), b.h - T.px(4), 1, oc.r, oc.g, oc.b) end
    local pv = B._pvpOf and B._pvpOf[self.playerNum or 0]
    local ds = T.px(6)
    local dc = (pv and pv.on) and T.danger or T.positive
    local fh = ZeD.TM:getFontHeight(T.fontF2)
    ZeD.Atoms.drawStatusDot(self, b.x + T.px(PVP_PAD), b.y + math.floor((b.h - ds) / 2), dc, ds)
    local tc = INK
    self:drawText(b.words, b.x + T.px(PVP_PAD) + ds + T.px(4), b.y + math.floor((b.h - fh) / 2), tc.r, tc.g, tc.b, tc.a or 1, T.fontF2)
end

-- a button box (the bag, a speed key: KISS #16, #22): the white block, the hover wash or the pad's mark, an icon. The
-- speed in use is the wheel's pointed cell: the accent, its bright edge, the icon in the accent's text color.
-- state: a drag's, as _drawBox draws it on a slot: "fit" / "fitHover" the accent's wash and edge (the bag button
-- while its bag can take the drag), "no" the ink wash over it all (Belt row, the director, Nov 23 2026)
function ZeD_BeltHUD:_drawButton(b, focus, hover, icon, lit, state)
    local T = ZeD.T
    blockShadow(self, b.x, b.y, b.w, b.h, false)
    local fill = lit and T.accent or PAPER
    self:drawRect(b.x, b.y, b.w, b.h, 1, fill.r, fill.g, fill.b)
    if state == "fit" then self:drawRect(b.x, b.y, b.w, b.h, 0.14, col(T.accent)) end
    if state == "fitHover" then self:drawRect(b.x, b.y, b.w, b.h, 0.22, col(T.accent)) end
    if focus then padMark(self, b, false)
    elseif hover then hoverWash(self, b, false) end
    if state == "fit" then
        self:drawRectBorder(b.x, b.y, b.w, b.h, 1, col(T.accent))
    elseif state == "fitHover" then
        -- (the pointer on it: the accent's edge doubled, as a slot's)
        local p1 = T.px(1)
        self:drawRectBorder(b.x, b.y, b.w, b.h, 1, col(T.accent))
        self:drawRectBorder(b.x + p1, b.y + p1, b.w - p1 * 2, b.h - p1 * 2, 1, col(T.accent))
    else
        inkEdge(self, b.x, b.y, b.w, b.h, lit and (T.accentBright or T.accent) or INK)
    end
    local ib = math.floor(b.h * 0.7)
    local ink = lit and (T.textOnAccent or T.base or T.text) or INK
    if type(icon) == "string" then
        ZeD.Atoms.drawPxIcon(self, icon, b.x + math.floor((b.w - ib) / 2), b.y + math.floor((b.h - ib) / 2), ib, 1, ink)
    elseif icon then
        -- a texture (the bag button's Pocket or picked bag): its own colors, as the Character window's strip draws it
        self:drawTextureScaledAspect(icon, b.x + math.floor((b.w - ib) / 2), b.y + math.floor((b.h - ib) / 2), ib, ib, 1, 1, 1, 1)
    end
    -- (a box that will not take the drag: the ink wash over the block, the slots' NO_A)
    if state == "no" then self:drawRect(b.x, b.y, b.w, b.h, NO_A, col(INK)) end
end

-- What the Messages note's count says (KISS #42): "ours" a new error from ZeD itself, "note" a new note (no error of
-- ours), "others" only other mods' or the game's new errors; nil nothing new. An error's source is the mod its stack
-- names (ZeD_Messages fileError), ZeD's by its mod name.
-- (ZeD's own name in the game's mod list, asked once: the error notice asks this of every source on every frame,
-- and the name does not change while the game runs. Dec 22 2026)
local _zedModName = nil
function B.isZeDSource(name)
    name = tostring(name or "")
    if name:sub(1, 7) == "ZeD-GUI" then return true end
    if _zedModName == nil then
        local ok, mine = pcall(function() local mi = getModInfoByID("ZeD_UI"); return mi and mi:getName() end)
        if ok and mine ~= nil then _zedModName = tostring(mine) end
    end
    return _zedModName ~= nil and name == _zedModName
end
function B.lampTone()
    local M = ZeD.Messages
    local ours, note, others = false, false, false
    for name, s in pairs(M and M.sources or {}) do
        -- (the notes over his head are kept already read: M.unread. Dec 22 2026)
        for _, it in ipairs(s.kind ~= "halo" and s.items or {}) do
            if not it.read then
                if s.kind ~= "err" and it.k ~= "err" then note = true
                elseif B.isZeDSource(name) then ours = true
                else others = true end
            end
        end
    end
    if ours then return "ours" elseif note then return "note" elseif others then return "others" end
    return nil
end

-- (the Messages note that stood here is the notice in the screen's corner now, ZeD_ErrorBox.lua; B.lampTone above
-- still says its count's color: Error box, the director, Nov 22 2026)

-- the gun's state (B.ammo), counted again every AMMO_MS and at once when the main hand changes
function ZeD_BeltHUD:_ammoState(p)
    local gun = p and p:getPrimaryHandItem()
    local now = getTimestampMs and getTimestampMs() or 0
    local c = self._ammo
    local S0 = ZeD.Settings
    -- (B.ammoMod: a mod that shows the gun's rounds has the tab on, ModSupport/CommonSense.lua)
    local on0 = (S0 and S0.ammoBoxOn and S0.ammoBoxOn()) or (B.ammoMod and B.ammoMod()) or false
    if c and c.gun == gun and c.p == p and c.on == on0 and now - c.t < (ZeD.Refresh and ZeD.Refresh.ms(AMMO_MS) or AMMO_MS) then return c.a end
    local a = nil
    -- (ZeD setup's "Ammo on the belt", off for a new player: off means no ammo tab)
    if on0 and gun and instanceof(gun, "HandWeapon") then a = B.ammo(p) end
    self._ammo = { gun = gun, p = p, t = now, a = a, on = on0 }
    return a
end

-- the tab's words and rounds' width: AMMO_W, or more where this language's words need it: the picture, the count (F3, with the
-- 6u status square after it) and what is carried (two F5 lines) side by side
function ZeD_BeltHUD:_ammoWidth(n, chamber)
    local T, tm = ZeD.T, ZeD.TM
    local cw = math.max(tm:MeasureStringX(T.fontF3, "88+1"), tm:MeasureStringX(T.fontF3, ZeD.textCase(ZeD.tr("UI_ZeD_Belt_AmmoEmpty")))) + T.px(4 + 6)
    local sw = math.max(tm:MeasureStringX(T.fontF5, ZeD.tr("UI_ZeD_Belt_AmmoMags", 8)), tm:MeasureStringX(T.fontF5, ZeD.tr("UI_ZeD_Belt_AmmoRounds", 888)),
        tm:MeasureStringX(T.fontF5, ZeD.tr("UI_ZeD_Belt_AmmoBoxes", 8)), tm:MeasureStringX(T.fontF5, getText("IGUI_None")))
    -- (and for a big magazine, room for its rounds two art pixels wide each: B.segLayout's grouping at sw 2, inside the
    -- strip's frame and a pixel clear of it on both sides)
    local k = math.max(1, T.art or 1)
    local segW = 0
    if n and n > 0 then
        local group = (n > 60 and 10) or (n > 15 and 5) or n
        local groups = math.ceil(n / group)
        segW = ((chamber and 6 or 0) + n * 2 + (n - groups) + (groups - 1) * ((group < n) and 3 or 1) + 2) * k
            + 2 * T.px(4) + 2 * T.line(T.borderW)
    end
    -- (whole pixels: the text widths come back fractional, and the strap and the slots follow the tab)
    return math.ceil(math.max(T.px(AMMO_W), T.px(4 + AMMO_ICON + 6) + cw + T.px(8) + sw + T.px(5), segW))
end

-- The rounds as segments (art pixels, a whole multiple k, like the strap and the buckle): one per round the gun
-- holds, filled for a round in it, dark for one spent; the chamber's round first, set apart and a pixel taller.
-- Up to 15 rounds stand one by one; more go in groups of five (over 60, of ten), a wider gap between the groups.
-- Returns the segments' layout { sw, gap, groupGap, group, chW, w } in art pixels for a width of room art pixels.
function B.segLayout(n, chamber, room)
    local chW = chamber and 3 or 0
    local lead = chamber and (chW + 3) or 0
    local group = (n > 60 and 10) or (n > 15 and 5) or n
    local gg = (group < n) and 3 or 1
    for sw = 6, 1, -1 do
        for gap = 1, 0, -1 do
            local groups = math.ceil(n / group)
            local w = lead + n * sw + (n - groups) * gap + (groups - 1) * gg
            if w <= room and (gap == 1 or sw == 1) then return { sw = sw, gap = gap, gg = gg, group = group, chW = chW, lead = lead, w = w } end
        end
    end
    return nil   -- (a drum of a hundred: no room for one pixel each)
end

-- The pouch's inks, from the live theme tokens: the rounds in the belt's wear colours (normal over half full, amber
-- over a quarter, red under); the count in the default text with a 6u status square after it (red when empty or low,
-- amber under half, none while the gun is full enough); a spent round is the strip's empty well (T.base), as the
-- slots' condition strips show their empty part.
function B.ammoInk(a)
    local T = ZeD.T
    local low = a.jammed or a.n == 0 or a.f <= 0.25  -- (a jam reads red: QA B5-11)
    return {
        fill = (low and T.danger) or (a.f > 0.5 and T.text) or T.warningText,
        text = T.text,
        mark = (low and T.danger) or (a.f <= 0.5 and T.warning) or nil,
        spent = T.base, spentA = 1, hollow = false,
    }
end

-- the ammo tab (t: the tab, its words and rounds from t.cx, the main hand's right edge): surf2 in the hands'
-- two-unit outline; the ammo's own picture (the magazine for a gun
-- that takes one, else the round); the rounds in the gun as a count in F3 in the default text with its status square
-- ("Empty" at nothing; "+1" for a chambered round); what is carried, right-aligned; and at the foot the same framed
-- strip the slots' condition lines are (1u borderS frame, solid T.base well, flat solid fills, 8u tall) with one
-- segment per round the gun holds: a round in it filled in the wear colour, a spent one the empty well, the chamber's
-- round set apart at the front
function ZeD_BeltHUD:_drawAmmo(t, a)
    local T, tm, A = ZeD.T, ZeD.TM, ZeD.Atoms
    -- the white block, as every other box on the row (WHITE BLOCKS; the director, Nov 24 2026: the ammo tab "did not
    -- receive the updated background and framing"): its hard shadow, then the paper
    blockShadow(self, t.x, t.y, t.w, t.h, false)
    self:drawRect(t.x, t.y, t.w, t.h, 1, PAPER.r, PAPER.g, PAPER.b)
    -- (the words and rounds: the part of the tab out from under the circle)
    local b = { x = t.cx or t.x, y = t.y, w = t.x + t.w - (t.cx or t.x), h = t.h }
    local ink = B.ammoInk(a)
    local c = ink.fill
    local k = math.max(1, T.art or 1)
    -- the foot: the strip, 4u in from the tab's edges and bottom
    local stripH = A.fillBarCompactH()
    local sx, sw = b.x + T.px(4), b.w - 2 * T.px(4)
    local sy = b.y + b.h - T.px(4) - stripH
    local topH = sy - b.y - T.px(2)                     -- the area over the strip
    -- the picture, centred in the area over the strip
    local isz = T.px(AMMO_ICON)
    if a.icon then
        self:drawTextureScaledAspect(a.icon, b.x + T.px(4), b.y + math.floor((topH - isz) / 2), isz, isz, a.n == 0 and 0.45 or 1, 1, 1, 1)
    end
    -- the count beside it, on the area's middle, and its status square; what is carried at the right, two lines on
    -- the same middle
    local count, s1, s2w = B.ammoWords(a)
    local cf = T.fontF3
    local ch = tm:getFontHeight(cf)
    local cx, cy = b.x + T.px(4 + AMMO_ICON + 6), b.y + math.floor((topH - ch) / 2)
    local tc = INK   -- (ink on the paper; ammoInk's text is for a dark ground)
    self:drawText(count, cx, cy, tc.r, tc.g, tc.b, tc.a or 1, cf)
    if ink.mark then
        A.drawStatusDot(self, cx + tm:MeasureStringX(cf, count) + T.px(4), cy + math.floor((ch - T.px(6)) / 2), ink.mark, T.px(6))
    end
    local f5, dc = T.fontF5, INK_DIM   -- (what is carried: dimmed ink, as an empty slot's name)
    local f5h = tm:getFontHeight(f5)
    local lines = s2w and 2 or 1
    local ly = b.y + math.floor((topH - f5h * lines) / 2)
    local rx = b.x + b.w - T.px(5)
    A.drawTextRight(self, s1, rx, ly, f5, dc)
    if s2w then A.drawTextRight(self, s2w, rx, ly + f5h, f5, dc) end
    -- the block's one-unit ink edge, the hands' ring's own weight: the tab reads as part of the gun's circle
    inkEdge(self, t.x, t.y, t.w, t.h)
    -- the rounds, inside the strip's frame and a pixel clear of it
    local bw = T.line(T.borderW)
    local ix, iy, iw, ih = sx + bw, sy + bw, sw - 2 * bw, stripH - 2 * bw
    local L = B.segLayout(a.max, a.chamber, math.floor((iw - 2 * k) / k))
    if not L then
        -- too many for one pixel each: the strip as a plain bar, ticked every ten
        A.drawSmoothBar(self, sx, sy, sw, a.f, false, c, stripH)   -- (its own ticks of ten: smooth under them)
        local bg = T.base
        for t = 10, a.max - 1, 10 do self:drawRect(ix + math.floor(iw * t / a.max), iy, k, ih, 1, bg.r, bg.g, bg.b) end
        return
    end
    A.drawSmoothBar(self, sx, sy, sw, 0, false, nil, stripH)      -- the frame and the well
    local x = ix + math.floor((iw - L.w * k) / 2)
    if a.chamber then
        -- the chamber's round, set apart from the magazine's by a wider gap
        if a.chambered then self:drawRect(x, iy, L.chW * k, ih, 1, c.r, c.g, c.b) end
        x = x + L.lead * k
    end
    for i = 1, a.max do
        if i <= a.inGun then self:drawRect(x, iy, L.sw * k, ih, 1, c.r, c.g, c.b) end
        x = x + L.sw * k
        if i < a.max then x = x + ((i % L.group == 0) and L.gg or L.gap) * k end
    end
end

-- B.addSplit's frame (sp: nil, or the mod's stand-in javaObject j, the real element and where the mod put it, x and y):
-- slots true draws through the mod's stand-in where the mod put the belt, false on the real element at the belt's home.
-- Switched only when it changes; the mod's own clean-up after the frame finds the belt either way.
local function drawPart(self, sp, slots)
    if not sp or sp.slid == slots then return end
    sp.slid = slots
    local r = sp.real
    local x, y
    if slots then self.javaObject, x, y = sp.j, sp.x, sp.y
    else self.javaObject, x, y = r, self._homeX, self._homeY end
    if r:getX() ~= x then r:setX(x) end
    if r:getY() ~= y then r:setY(y) end
    -- (the HUD fading: the real element put in place here is faded too, so the parts drawn at home fade with the slots)
    if rawget(self, "_hfOn") then
        local HF = ZeD.HudFade
        if type(HF) == "table" and type(HF.cover) == "function" then HF.cover(self) end
    end
end
B._drawPart = drawPart   -- (the QA sims reach it here)

-- The belt draws under the safe-mode guard (SafeMode.lua): a failing frame is
-- logged once and its stencils cleared, and repeated failures hand the screen
-- back to vanilla's hotbar rather than throwing every frame.
-- (faded by ZeD_HudFade.lua's HF.wrapAll when the HUD is left alone: nothing here changes, the draws are scaled)
function ZeD_BeltHUD:prerender()
    ZeD.Safe.guard(self, ZeD_BeltHUD._prerender, "belt")
end

function ZeD_BeltHUD:_prerender()
    local T = ZeD.T
    if not T then return end
    local p = self:player()
    -- (a drag whose release never came, the button no longer down: drop it, so the icon cannot stay on the pointer) (beast W40)
    -- (also a press that armed no drag, and also while the belt is hidden: a press left armed would pass onMouseUp's
    -- same-box test after the next press that starts off the belt) (QA B6-18)
    if (self._out or self._press) and not isMouseButtonDown(0) then
        self._out, self._press = nil, nil
        self:setCapture(false)
    end
    -- (the driver: the speed keys alone, in their own place: keysOnly)
    local keysOnly = false
    if not self:wanted() then
        self._drawn = false
        keysOnly = self:keysOnly()
        if not keysOnly then self._keysDrawn = false; return end
    end
    if ZeD.trTestOn then ZeD.trTestOn() end   -- keeps the test-language state fresh for the kept names
    local slots = B.slots(self.playerNum)
    local w, h = self:_layoutCached(slots)
    -- the buckle on the screen's centre: the belt may sit off centre;
    -- the buckle is where the eye goes
    local b = self._buckle
    local bx = b and (b.x + math.floor(b.w / 2)) or self._anchorX or math.floor(w / 2)   -- (Simple: the slots' middle)
    local sx = getPlayerScreenLeft(self.playerNum) + math.floor(getPlayerScreenWidth(self.playerNum) / 2) - bx
    local sy = getPlayerScreenTop(self.playerNum) + getPlayerScreenHeight(self.playerNum) - h - T.px(BOTTOM)
    if keysOnly then
        -- the driver's keys stand just above a dash that is up, never on it; the x stays (QA 4K, Nov 22 2026).
        -- The panel itself moves, so the mouse and pad hits (panel pixels) follow the keys drawn
        local dash = ZeD.Dashboard and ZeD.Dashboard.getInstance and ZeD.Dashboard.getInstance(self.playerNum)
        -- (QA, Nov 22 2026: on the first frame the dash stands at 0,0 until its _layout puts it flush on the screen's
        -- bottom edge; lifting over that sent the keys to the top for a frame, so no lift until it is laid out)
        local pn = self.playerNum
        local laidOut = dash and math.abs(dash:getY() + dash:getHeight() - (getPlayerScreenTop(pn) + getPlayerScreenHeight(pn))) <= 1
        if dash and laidOut and dash:getIsVisible() and dash.vehicle then
            sy = B.keysClearOfDash(self._boxes, sy, dash:getY(), T.px(6))
        end
    end
    -- (while a mod holds the belt for its drawing, B.addHold: set only when the home moves, so the mod's slide for this
    -- frame stands; the mod puts the belt back after, and visibilityTick puts it home between frames)
    if B.held(self) then
        if self._homeX ~= sx then self._homeX = sx; self:setX(sx) end
        if self._homeY ~= sy then self._homeY = sy; self:setY(sy) end
    else
        self._homeX, self._homeY = sx, sy
        if self:getX() ~= sx then self:setX(sx) end
        if self:getY() ~= sy then self:setY(sy) end
    end
    if self:getWidth() ~= w then self:setWidth(w) end
    if self:getHeight() ~= h then self:setHeight(h) end
    self._keysDrawn = true
    if keysOnly then
        if DT and DT.still then DT.still(self, "keys", B._drawKeys, nil, nil, self._drawButton == B._button0, B.speedNow(), self._boxes)
        else self:_drawKeysOnly() end
        return
    end
    self._drawn = true
    -- (B.addAlpha: a mod that fades the HUD; its steps for this frame)
    if #B._alphas > 0 then B.alphaFrame(self) else self._alphaOn = false end
    -- At rest its last draw is played back (DrawTape.lua's DT.still; Dec 22 2026: 180 calls of a frame, the largest part
    -- of the HUD's cost with nothing happening). Always for real: under the pointer, on the pad, a press or a drag, a mod's
    -- split or fade, a box someone draws themselves. A change in the hands, the speed, the rounds or the boxes shows at once.
    self._drawW, self._drawH = w, h
    if DT and DT.still then
        local rest = #B._splits == 0 and not self._alphaOn and not self._out and not self._press and self._gp == nil
            and draggedItems() == nil and self._drawBox == B._box0 and self._drawButton == B._button0
        local am = rest and self:_ammoState(p) or nil
        DT.still(self, "belt", B._drawAll, nil, nil, rest, p:getPrimaryHandItem(), p:getSecondaryHandItem(), B.speedNow(), self._boxes,
            am and am.n or nil, am and am.jammed or nil)
    else
        self:_drawFrame()
    end
end

-- everything the belt draws, once _prerender has put it in its place (self._drawW, self._drawH: its size)
function ZeD_BeltHUD:_drawFrame()
    local T, p = ZeD.T, self:player()
    local w, h = self._drawW, self._drawH
    -- (B.addSplit: a mod's drawing for the slots only. The rest is drawn on the real element at home: drawPart)
    local split = nil
    if #B._splits > 0 then
        local real = B.split(self)
        if real then
            split = self._split or {}
            self._split = split
            split.j, split.real, split.x, split.y, split.slid = self.javaObject, real, real:getX(), real:getY(), true
            drawPart(self, split, false)
        end
    end

    local fade = self._alphaOn and not split     -- (a mod's split holds the drawing: no fade this frame)
    if self._strap or self._buckle then drawPart(self, split, true) end
    -- (Dec 21 2026, the steady frame: a part a mod has faded right out is not drawn at all. With Minimal Hotbar on the
    -- slots and the strap are away most of the time, and each was still worked out every frame, to draw nothing)
    local aStrap = (fade and (self._strap or self._buckle)) and B.alphaFor(self, "strap") or 1
    if fade and (self._strap or self._buckle) then B.fadeTo(self, aStrap) end
    if aStrap > 0.002 then
        if self._strap then self:_drawStrap() end      -- (the Simple belt has neither)
        if self._buckle then self:_drawBuckle() end
    end
    if fade then B.fadeTo(self, nil) end
    drawPart(self, split, false)

    local mx, my = self:getMouseX(), self:getMouseY()
    -- (faded: no hover wash, hint, card, buckle hint or mini-watch hit; the pointer is the world's)
    if not hudLive(self.playerNum) then mx, my = -1, -1 end
    local over = (mx >= 0 and my >= 0 and mx < w and my < h) and self:boxAt(mx, my) or nil
    local dragging = (not self._out) and draggedItems() or nil
    local pri, sec = p:getPrimaryHandItem(), p:getSecondaryHandItem()
    local two = pri ~= nil and pri == sec
    -- (the pad's place is kept while the full watch has the pad: no mark here then, only where the pad is)
    local jdHere = JoypadState and JoypadState.players and JoypadState.players[(self.playerNum or 0) + 1]
    local padHere = self._gp ~= nil and not (jdHere and jdHere.focus ~= self)
    local gpTarget = padHere and not self._gp.inList and self:_gpBox() or nil
    self._hover = nil
    -- (a mod that fades the belt, B.addAlpha: a box it leaves at full strength keeps its tape; aBox below)
    local sheet = (not split and not dragging and not self._out and not padHere and DT)
                  and DT.sheet(self, "belt", self._boxes, T, w, h, T.art) or nil
    -- the ammo tab first: it comes out from under the main hand
    for _, b in ipairs(self._boxes) do
        if b.kind == "ammo" then
            local a = self:_ammoState(p)
            if a then
                if fade then B.fadeTo(self, B.alphaFor(self, "ammo", b)) end
                self:_drawAmmo(b, a)
                if fade then B.fadeTo(self, nil) end
            end
        end
    end

    for _, b in ipairs(self._boxes) do
        if split then drawPart(self, split, b.kind == "slot") end
        local aBox = fade and B.alphaFor(self, b.kind, b) or 1
        if fade then B.fadeTo(self, aBox) end
        local o = {}
        if b.kind == "bag" then
            -- (the picked bag's icon, the Pocket's by default: Belt row, the director, Nov 22 2026)
            local okP, pick = pcall(B.bagChosen, self:player(), self.playerNum)
            if not okP then pick = nil end
            -- (a drag lights it while the picked bag can take something, else greys it, as the slots: Belt row, the
            -- director, Nov 23 2026)
            local st = nil
            if dragging then
                st = (self:_dropState(b, dragging) == "fit") and ((b == over) and "fitHover" or "fit") or "no"
            end
            self:_buttonTaped(aBox >= 0.999 and sheet or nil, b, gpTarget == b, b == over and not dragging, (pick and pick.tex) or "backpack", false, st)   -- (KISS #16)
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "speed" then
            -- the key of the speed in use lit (Wait's key for any speed past it) (KISS #22)
            local sp = B.speedNow()
            local lit = (sp == b.n) or (b.n == 4 and sp > 4)
            -- (a drag greys them: boxes that cannot take it. Belt row, the director, Nov 23 2026)
            self:_buttonTaped(aBox >= 0.999 and sheet or nil, b, gpTarget == b, b == over and not dragging, B.SPEED_ICONS[b.n], lit, dragging and "no" or nil)
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "notice" then
            -- (the Messages notice's place: its own element draws it there, with its hint and the pad's mark,
            -- ZeD_ErrorBox.lua; the belt draws nothing here)
        elseif b.kind == "chat" then
            self:_drawChat(b, gpTarget == b, b == over and not dragging)
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "pvp" then
            self:_drawPvp(b, gpTarget == b, b == over and not dragging)
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "ammo" then
            -- (drawn before the loop, under the main hand)
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "watch" then
            ZeD.WatchMini.draw(self, b.x, b.y, b.plate, ZeD.Watch.miniState(p, b.item))
            if gpTarget == b then ZeD.Focus.mark(self, b.x, b.y, b.w, b.h, self._mkOpts) end
            if b == over and not dragging then self._hover = { b = b } end
        elseif b.kind == "hand" then
            -- (each hand its own: "p and pri or sec" drew the off hand's item in an empty main hand's box too. Dec 22 2026)
            local item
            if b.which == "p" then item = pri elseif not two then item = sec end
            o.item = item
            o.label = B.handName(b.which)
            -- an empty hand shows which hand it is, a right or a left hand (punch list 155, the director: "a left hand
            -- and a right hand. Keep it simple. Put icons there."); the word stays for the hint line and a missing icon
            if not item then
                local id = (b.which == "p") and "hand_right" or "hand_left"
                if ZeD.PxIcon and ZeD.PxIcon.has(id) then o.icon, o.label = id, nil end
            end
            -- one item in both hands: the off hand peeks from under the main hand, empty of picture and words
            if b.peek then o.label, o.icon, o.peek = nil, nil, true end
            o.lit = item and ((call(item, "canBeActivated") and call(item, "isActivated")) or B.radioOn(item))
        elseif b.kind == "extra" then
            -- another mod's box (B.addBox): its item, its own meter or none, its lamp and badge
            local st = self._xs and self._xs[b.id] or {}
            o.item, o.ownMeter, o.meter, o.meterKind, o.lit, o.badge = st.item, true, st.meter, st.kind, st.lit, st.badge
            o.tex, o.icon = st.tex, st.icon
        else
            local s = b.s
            o.item, o.key, o.label, o.inHand = s.item, s.key, s.short, s.inHand
            o.side = B.sideMark(s.slot and s.slot.slotType)
            o.sideR = o.side ~= nil and SIDE[s.slot.slotType] == "R"
            o.lit = s.item and not instanceof(s.item, "HandWeapon") and ((call(s.item, "canBeActivated") and call(s.item, "isActivated")) or B.radioOn(s.item))
        end
        if b.kind ~= "bag" and b.kind ~= "speed" and b.kind ~= "watch" and b.kind ~= "ammo" and b.kind ~= "chat" and b.kind ~= "pvp" and b.kind ~= "notice" then
            -- a drag in progress lights the boxes that take it (and dims the rest)
            if dragging then
                local st = self:_dropState(b, dragging)
                if st == "fit" then o.state = (b == over) and "fitHover" or "fit" else o.state = "no" end
            end
            if B._reorder and b.kind == "slot" then
                -- (the slot a dragged one would move to; the one the pad carries)
                local od = self._out
                if od and od.active and b == over and b.i ~= od.from.i then o.state = "fitHover" end
                if gpTarget == b and self._gp.lift then o.state = "fitHover" end
            end
            o.focus = gpTarget == b
            o.hover = b == over and not dragging
            -- (faded right out: nothing to draw; fading: drawn for real through the fade; else its tape)
            if aBox > 0.002 then self:_boxTaped(aBox >= 0.999 and sheet or nil, b, o) end
            if b == over and not dragging then self._hover = { b = b, item = o.item } end
        end
    end

    if fade then B.fadeTo(self, nil) end
    drawPart(self, split, false)

    -- the hovered box: its name and key, and the item tooltip (not while a
    -- menu is open over the belt)
    local ctx = getPlayerContextMenu(self.playerNum)
    if ctx and ctx:isAnyVisible() then self._hover = nil end
    local hv = self._hover
    -- the hover boxes are the library's, asked for each frame and drawn by the overlay pass at the end after the shared
    -- delay: a hint (one line) for a box's name, a detail card for the gun's count
    local A = ZeD.Atoms
    local tipUp = nil      -- the item tooltip stands above the hover box
    local hintKey, hintText = nil, nil
    -- (the pointer, or the controller's focus on the main hand: the ammo box is off the pad's path)
    local ahb = (hv and hv.b) or (gpTarget and gpTarget.kind == "hand" and gpTarget.which == "p" and gpTarget) or nil
    local am = (ahb and (ahb.kind == "ammo" or (ahb.kind == "hand" and ahb.which == "p"))) and self:_ammoState(p) or nil
    if am then
        -- the gun's full count (the ammo box, or the main hand holding the gun)
        local ab = ahb
        for _, bx in ipairs(self._boxes) do if bx.kind == "ammo" then ab = bx end end
        local l1, l2 = B.ammoLines(am)
        local card = { title = l1, lines = { l2 }, anchor = ab, key = "ammo" }
        tipUp = ZeD.Balloon and ZeD.Balloon.stackHeight(ZeD.Molecules.cardContent(card)) or nil
        -- (the controller's focus: once the pad has rested on the hand, punch list 230's one rule for the pad)
        A.requestDetailCard(self, "ammo", card, self, ab, (not hv) and HINT_NOW or nil)
    elseif hv and hv.b.kind == "slot" then
        local s = hv.b.s
        hintKey, hintText = "slot" .. hv.b.i, s.key and ZeD.tr("UI_ZeD_Belt_SlotKey", s.name, s.key) or s.name
    elseif hv and hv.b.kind == "hand" then
        hintKey, hintText = "hand" .. hv.b.which, B.handName(hv.b.which)
    elseif hv and hv.b.kind == "bag" then
        hintKey, hintText = "bag", B.bagWords(self.playerNum)
    elseif hv and hv.b.kind == "speed" then
        hintKey, hintText = "speed" .. hv.b.n, getText(B.SPEED_WORDS[hv.b.n])
    elseif not hv and not dragging and not self._out and self:_overBuckle(mx, my) then
        -- the buckle: the tab its click opens, the game's word for it (buckle, the director, Nov 22 2026)
        hintKey, hintText = "buckle", getText("IGUI_XP_Info")
    elseif hv and hv.b.kind == "chat" then
        local un = ZeD.Chat and ZeD.Chat.unread and ZeD.Chat.unread() or 0
        hintKey, hintText = "chat", ZeD.tr(un > 0 and "UI_ZeD_Chat_KeyNew" or "UI_ZeD_Chat_Title", un)
    elseif hv and hv.b.kind == "pvp" then
        hintKey, hintText = "pvp", ZeD.tr("UI_ZeD_Srv_PvPMarker")
    elseif hv and hv.b.kind == "extra" then
        local spec, st = extraSpec(hv.b.id), self._xs and self._xs[hv.b.id]
        local okH, words = false, nil
        if spec and st and spec.hint then okH, words = pcall(spec.hint, st) end
        if okH and type(words) == "string" and words ~= "" then hintKey, hintText = "x" .. tostring(hv.b.id), words end
    elseif hv and hv.b.kind == "watch" then
        local id = ZeD.WatchMini.hit(hv.b.plate, mx - hv.b.x, my - hv.b.y)
        local name = call(hv.b.item, "getDisplayName") or ZeD.tr("UI_ZeD_Belt_Watch")
        local sp = ZeD.Watch.miniState(p, hv.b.item).speed
        local lbl = (id == "speed" and ZeD.tr("UI_ZeD_Belt_WatchSpeed", math.max(sp, 1)))
            or (id == "start" and (sp == 0 and ZeD.tr("UI_ZeD_Belt_WatchStart") or getText("UI_Pause")))
            or (id == "light" and ZeD.tr("UI_ZeD_Belt_WatchLight"))
            or (id == "face" and ZeD.tr((ZeD.Watch.getInstance() and ZeD.Watch.getInstance()._popped) and "UI_ZeD_Belt_WatchTuck" or "UI_ZeD_Belt_WatchFull", name))
            or name
        hintKey, hintText = "watch" .. tostring(id), lbl
    elseif not hv and gpTarget and gpTarget.kind == "slot" and gpTarget.s then
        -- the controller's focus on a slot or a hand: the same balloon, once the pad has rested on it
        local s = gpTarget.s
        hintKey, hintText = "slot" .. gpTarget.i, s.key and ZeD.tr("UI_ZeD_Belt_SlotKey", s.name, s.key) or s.name
    elseif not hv and gpTarget and gpTarget.kind == "hand" then
        hintKey, hintText = "hand" .. gpTarget.which, B.handName(gpTarget.which)
    elseif not hv and gpTarget and gpTarget.kind == "bag" then
        hintKey, hintText = "bag", B.bagWords(self.playerNum)
    elseif not hv and gpTarget and gpTarget.kind == "speed" then
        hintKey, hintText = "speed" .. gpTarget.n, getText(B.SPEED_WORDS[gpTarget.n])
    elseif not hv and gpTarget and gpTarget.kind == "watch" then
        -- (the pad on the watch: A opens the full watch, punch list 250)
        hintKey, hintText = "watchpad", ZeD.tr("UI_ZeD_Belt_WatchFull", call(gpTarget.item, "getDisplayName") or ZeD.tr("UI_ZeD_Belt_Watch"))
    end
    -- the hint's balloon stands above its box; the game's item box stands above the balloon
    local hb = (hv and hv.b) or (hintKey == "buckle" and self._buckle) or (hintText and gpTarget) or nil
    if hintText and hb then
        -- (the pointer on the buckle waits the usual hover delay; the pad's focus shows at once)
        A.requestHint(self, hintKey, hintText, self, hb, (not hv and hintKey ~= "buckle") and HINT_NOW or nil)
        local hc = self._hintC
        if not hc or hc.title ~= hintText then hc = { kind = "plain", title = hintText }; self._hintC = hc end
        tipUp = ZeD.Balloon and ZeD.Balloon.stackHeight(hc) or nil
    end
    if dragging and over and over.kind == "slot" then
        local st, it = self:_dropState(over, dragging)
        local cur = over.s.item
        if st == "fit" and cur then A.requestHint(self, "replace" .. over.i, ZeD.tr("UI_ZeD_Belt_Replace", cur:getDisplayName()), self, over) end
    end
    self:_tooltip(hv and hv.item or nil, hv and hv.b or nil, tipUp)

    -- dragging an item off the belt: its icon follows the pointer
    if self._out and self._out.active then
        local tex = call(self._out.item, "getTex")
        if tex then
            local isz = T.px(32)
            self:drawTextureScaledAspect(tex, mx + T.px(10), my - T.px(4), isz, isz, 0.85, 1, 1, 1)
        elseif self._out.from and not self._out.item then
            -- (an empty slot, or one whose item is in hand, on its way to another place)
            self:drawText(self._out.from.s.short, mx + T.px(10), my, T.text.r, T.text.g, T.text.b, 1, T.fontF2)
        end
    end
    if padHere then self:_drawPadList() end
    -- the controller's mark (the hand, corners or ants) and the hover box, last, so nothing covers them
    ZeD.Focus.drawOverlay(self, self)
end

function ZeD_BeltHUD:render() end

-- (what DT.still draws for real: one function each, the same every frame; looked up here so a later override counts)
B._drawAll = function(hud) hud:_drawFrame() end
B._drawKeys = function(hud) hud:_drawKeysOnly() end

-- A box at rest plays its last draw back (DrawTape.lua; 1.2, Dec 14 2026): its item, condition, count and marks are worked
-- out again a few times a second, not every frame. Never kept: the box under the pointer or the pad, a drag's, a fading
-- belt's, a mod's split drawing (the caller leaves sheet nil for those).
-- (a box's or a button's draw that someone has put their own function over, a mod's or a test's that counts what
-- is drawn, is called on every frame as before: nothing of it goes on tape. QA's release test counts the speed keys
-- this way, rt_lite.lua, Dec 22 2026)
B._box0, B._button0 = ZeD_BeltHUD._drawBox, ZeD_BeltHUD._drawButton
function ZeD_BeltHUD:_boxTaped(sheet, b, o)
    if not sheet or o.focus or o.hover or o.state ~= nil or self._drawBox ~= B._box0 then return self:_drawBox(b, o) end
    local tp = DT.get(sheet, b)
    if tp and tp.item == o.item and tp.lit == o.lit and tp.label == o.label and tp.icon == o.icon and tp.meter == o.meter
       and tp.badge == o.badge and tp.inHand == o.inHand and tp.tex == o.tex then
        return DT.play(self, tp, 0)
    end
    if not DT.start(self, 0) then return self:_drawBox(b, o) end
    self:_drawBox(b, o)
    tp = DT.stop(sheet, b)
    if tp then
        tp.item, tp.lit, tp.label, tp.icon, tp.meter, tp.badge, tp.inHand, tp.tex = o.item, o.lit, o.label, o.icon, o.meter, o.badge, o.inHand, o.tex
    end
end

-- A button at rest the same way (the bag's, the speed keys'; Dec 21 2026): its block, edge and picture. Never kept: the
-- pointer's or the pad's, a drag's.
function ZeD_BeltHUD:_buttonTaped(sheet, b, focus, hover, icon, lit, state)
    if not sheet or focus or hover or state ~= nil or self._drawButton ~= B._button0 then
        return self:_drawButton(b, focus, hover, icon, lit, state)
    end
    lit = lit and true or false
    local tp = DT.get(sheet, b)
    if tp and tp.icon == icon and tp.lit == lit then return DT.play(self, tp, 0) end
    if not DT.start(self, 0) then return self:_drawButton(b, focus, hover, icon, lit, state) end
    self:_drawButton(b, focus, hover, icon, lit, state)
    tp = DT.stop(sheet, b)
    if tp then tp.icon, tp.lit = icon, lit end
end

-- the driver's frame (keysOnly): the speed keys where the whole belt puts them, their hover wash and hint, nothing else
-- (time controls, the director, Nov 22 2026)
function ZeD_BeltHUD:_drawKeysOnly()
    local mx, my = self:getMouseX(), self:getMouseY()
    if not hudLive(self.playerNum) then mx, my = -1, -1 end   -- (faded: no hover wash or hint)
    local over = nil
    local sp = B.speedNow()
    for _, b in ipairs(self._boxes) do
        if b.kind == "speed" then
            local hover = mx >= b.x and my >= b.y and mx < b.x + b.w and my < b.y + b.h
            if hover then over = b end
            self:_drawButton(b, false, hover, B.SPEED_ICONS[b.n], (sp == b.n) or (b.n == 4 and sp > 4))
        end
    end
    if over then ZeD.Atoms.requestHint(self, "speed" .. over.n, getText(B.SPEED_WORDS[over.n]), self, over, nil) end
    ZeD.Focus.drawOverlay(self, self)
end

-- THE HELD ITEM'S CARD (punch list 135; the director, Nov 9 2026: "Balloon it too"; Nov 11, after hovering the main
-- hand with an item held: "belt tooltips for items is still vanilla game UI"; rulings: the loot card, Alt for the
-- game's, in beta 11): ZeD's loot card, the one the loot lists show (ZeD_LootCard.lua, on ZeD_InvTip's layer above
-- every window), standing above the hovered box and its hint balloon (chipH: the room the hint takes). Holding Alt
-- shows the game's own item box there instead (ISToolTipInv, the same one the hotbar used), with every line other
-- mods add to it.
function ZeD_BeltHUD:_tooltip(item, b, chipH)
    local ctx = getPlayerContextMenu(self.playerNum)
    local show = item and b and not (ctx and ctx:isAnyVisible()) and not self._out
    local T = ZeD.T
    chipH = chipH or (ZeD.TM:getFontHeight(T.fontF2) + T.px(8))   -- (clear of a one-line hint box)
    local IT = ZeD.InvTip
    if show and IT and IT.want and ZeD.LootCard and not IT.altDown() then
        if self._tip then self._tip:setVisible(false) end
        IT.want(self, item, { x = b.x, y = b.y - chipH, w = b.w, h = b.h + chipH }, nil, nil, "above")
        return
    end
    if show then
        if not self._tip then
            self._tip = ISToolTipInv:new(item)
            self._tip:initialise()
            self._tip:addToUIManager()
            self._tip:setOwner(self)
            self._tip:setCharacter(self:player())
        else
            self._tip:setItem(item)
            -- (the belt outlives a respawn: the tooltip follows the character now playing)
            local p = self:player()
            if self._tipChr ~= p then self._tip:setCharacter(p) end
            self._tip:bringToTop()
        end
        self._tipChr = self:player()
        self._tip.followMouse = false
        self._tip.anchorBottomLeft = { x = self:getAbsoluteX() + b.x, y = self:getAbsoluteY() + b.y - chipH - T.px(12) }
        self._tip:setVisible(true)
    elseif self._tip then
        self._tip:setVisible(false)
    end
end

-- ----------------------------------------------------------------------------
-- Mouse (a top-level panel gets its own events; clicks off a box pass through)
-- ----------------------------------------------------------------------------
function ZeD_BeltHUD:onMouseDown(x, y)
    -- (faded: false, not nil: Java takes a press whose handler returns nil)
    if not hudLive(self.playerNum) then return false end
    if not self._drawn then
        -- the driver's speed keys alone (keysOnly): only they take a click
        if not self._keysDrawn then return false end
        local k = self:boxAt(x, y)
        if k and k.kind == "speed" then B.speedKey(k.n); return true end
        return false
    end
    local b = self:boxAt(x, y)
    if not b and self:_overBuckle(x, y) then B.buckleAct(self.playerNum); return true end   -- (the buckle: Info)
    if not b then return false end
    if b.kind == "bag" then B.bagAct(self.playerNum, false); return true end   -- (KISS #16)
    if b.kind == "speed" then B.speedKey(b.n); return true end              -- (KISS #22)
    if b.kind == "notice" then
        -- (the notice's own element is on top and takes the click first; one that reaches the belt opens Messages too)
        if ZeD.ErrorBox and ZeD.ErrorBox.press then ZeD.ErrorBox.press() end
        return true
    end
    if b.kind == "chat" or b.kind == "pvp" then
        pcall(function() ZeD.uiSound("UIActivateButton") end)
        B.tailAct(b.kind, nil, self.playerNum)
        return true
    end
    if b.kind == "watch" then
        local id = ZeD.WatchMini.hit(b.plate, x - b.x, y - b.y)
        if (self.playerNum or 0) ~= 0 then id = nil end   -- (split view: the one watch panel is the first player's)
        if id then
            pcall(function() ZeD.uiSound("UIActivateButton") end)
            ZeD.Watch.act(id)
        end
        return true
    end
    self._press = { b = b, x = getMouseX(), y = getMouseY() }
    local takes = b.kind == "slot" and b.s.item ~= nil and not b.s.inHand
    if takes or (b.kind == "slot" and B._reorder) then
        -- (no item: only the slot itself is dragged, B.setReorder)
        self._out = { item = takes and b.s.item or nil, from = b, active = false }
        self:setCapture(true)
    end
    return true
end

function ZeD_BeltHUD:onMouseMove(dx, dy)
    local o = self._out
    if o and not o.active and self._press then
        local T = ZeD.T
        if math.abs(getMouseX() - self._press.x) >= T.px(DRAG_PX) or math.abs(getMouseY() - self._press.y) >= T.px(DRAG_PX) then
            o.active = true
        end
    end
end
function ZeD_BeltHUD:onMouseMoveOutside(dx, dy) self:onMouseMove(dx, dy) end

function ZeD_BeltHUD:_finishOut(x, y)
    local o = self._out
    self._out = nil
    self:setCapture(false)
    if not (o and o.active) then return false end
    -- onto a hand: draw it into that hand
    local b = (x >= 0 and y >= 0 and x < self:getWidth() and y < self:getHeight()) and self:boxAt(x, y) or nil
    if b and b.kind == "slot" and B._reorder then
        if b.i ~= o.from.i then B._reorder(self.playerNum, o.from.i, b.i) end
        return true
    end
    if not o.item then return true end
    if b and b.kind == "hand" then
        B.equipHand(self.playerNum, o.item, b.which)
        return true
    end
    -- into the bags (a ZeD inventory list): take it off the belt
    -- (this belt's player's windows)
    local cw = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(self.playerNum)
    local ww = ZeD_WorldWindow and ZeD_WorldWindow.getWindow and ZeD_WorldWindow.getWindow(self.playerNum)
    for _, win in ipairs({ cw or false, ww or false }) do  -- (a closed window is false, not a nil hole that ends ipairs early)
        local c = win and win._contentPanel
        if c and c:isReallyVisible() and c:isMouseOver() then
            B.detach(self.playerNum, o.item)
            return true
        end
    end
    return true
end

-- What the hand of a hand box holds, nil when it is empty (Dec 22 2026: "p and main or off" read an empty main hand as
-- the off hand, so a press on the empty box put the flashlight away)
local function handItem(p, b)
    if not p then return nil end
    if b.which == "p" then return p:getPrimaryHandItem() end
    return p:getSecondaryHandItem()
end

function ZeD_BeltHUD:onMouseUp(x, y)
    if not self._drawn or not hudLive(self.playerNum) then
        -- (a belt that is not showing drops any drag it was holding, so it cannot stay armed) (beast W40); faded
        -- the same (a drag in hand holds the HUD up, so this is only a press that armed nothing)
        self._out = nil
        self._press = nil
        self:setCapture(false)
        return false
    end
    if self._out and self._out.active then return self:_finishOut(x, y) end
    self._out = nil
    self:setCapture(false)
    local pr = self._press
    self._press = nil
    local b = self:boxAt(x, y)
    if not (pr and b and sameBox(pr.b, b)) then return b ~= nil end
    if b.kind == "slot" then
        pcall(function() ZeD.uiSound("UIActivateButton") end)
        B.activate(self.playerNum, b.i)
    elseif b.kind == "extra" then
        -- another mod's box: its menu, on the release (a menu opened on the press could take the release)
        pcall(function() ZeD.uiSound("UIActivateButton") end)
        self:_extraMenu(b, false)
    elseif b.kind == "hand" then
        -- a click on a hand puts its item away, as the pad's A does (QA K2-2)
        local pl = getSpecificPlayer(self.playerNum)
        local item = handItem(pl, b)
        if item then
            pcall(function() ZeD.uiSound("UIActivateButton") end)
            ISInventoryPaneContextMenu.unequipItem(item, self.playerNum)
        end
    end
    return true
end
function ZeD_BeltHUD:onMouseUpOutside(x, y)
    if self._out and self._out.active then self:_finishOut(x, y) end
    self._out = nil
    self._press = nil
    self:setCapture(false)
end

function ZeD_BeltHUD:onRightMouseUp(x, y)
    if not self._drawn or not hudLive(self.playerNum) then return false end
    local b = self:boxAt(x, y)
    if not b then return false end
    -- the bag button: the list of the Pocket and his bags, to pick the button's (Belt row, the director, Nov 22 2026)
    if b.kind == "bag" then B.bagMenu(self.playerNum, getMouseX(), getMouseY()); return true end
    if b.kind == "speed" or b.kind == "watch" or b.kind == "ammo" or b.kind == "chat" or b.kind == "pvp" or b.kind == "notice" then return true end
    if b.kind == "extra" then self:_extraMenu(b, false); return true end
    local p = self:player()
    if b.kind == "slot" then
        B.rightMenu(self.playerNum, b.i)
    else
        local item = handItem(p, b)
        if item then ISInventoryPaneContextMenu.createMenu(self.playerNum, true, { item }, getMouseX(), getMouseY()) end
    end
    return true
end
function ZeD_BeltHUD:onRightMouseDown(x, y)
    if not hudLive(self.playerNum) then return false end
    return self._drawn and self:boxAt(x, y) ~= nil
end

-- A drop from a ZeD inventory list over the belt (InventoryRenderer.handleDrop
-- asks first): attach to a slot, equip into a hand, or into the bag the bag button has picked. True when taken.
-- content, srcInv: the list the drag came from and its container (handleDrop's), so a dragged row brings its whole
-- closed stack into the bag as a drop on a list does
function B.takeDrop(playerNum, items, content, srcInv)
    local hud = B._huds[playerNum or 0]
    if not (hud and hud._drawn and items and #items > 0) then return false end
    if not hudLive(playerNum) then return false end   -- (faded: the drop falls where it would without the belt)
    local mx, my = hud:getMouseX(), hud:getMouseY()
    if mx < 0 or my < 0 or mx >= hud:getWidth() or my >= hud:getHeight() then return false end
    -- (KISS #41) paused, a drop on the belt does nothing (it would equip): taken, so it doesn't fall to the floor
    if ZeD.PausedLook and ZeD.PausedLook.on and ZeD.PausedLook.on() == true then return true end
    local b = hud:boxAt(mx, my)
    if b and b.kind == "bag" then
        -- the bag button: the items its bag can take go in through ZeD's own move (ContainerControls.moveItems: the
        -- gates, the add-on rules and the game's transfer, from the floor too); the rest stay where they are
        -- (Belt row, the director, Nov 23 2026)
        local IR = ZeD.InventoryRenderer
        if content and content._dragSourceInv ~= nil and IR and IR.dragItems then
            local okD, all = pcall(IR.dragItems, content, items, srcInv or content._inventory)
            if okD and type(all) == "table" then items = all end
        end
        local dest, list = B.bagTakes(playerNum, items)
        local CT = ZeD.ContainerControls
        if dest and #list > 0 and CT and CT.moveItems then CT.moveItems(getSpecificPlayer(playerNum or 0), list, dest) end
        return true
    end
    if not b or b.kind == "notice" or b.kind == "speed" or b.kind == "watch" or b.kind == "ammo" or b.kind == "chat" or b.kind == "pvp" or b.kind == "extra" then return true end   -- over the strap, the watch, the ammo box, a key: no drop to the floor either
    local st, it = hud:_dropAsk(b, items)   -- (the drop itself: asked anew, never the drawing's kept answer)
    if st ~= "fit" then return true end
    if b.kind == "hand" then
        local two = call(it, "isTwoHandWeapon") == true or call(it, "isRequiresEquippedBothHands") == true
        B.equipHand(playerNum, it, two and "both" or b.which)
    else
        B.attach(playerNum, it, b.i)
    end
    return true
end

-- Where the small watch sits on screen: x, y, w and the side its full watch opens to ("left": its left edges
-- line up, the full watch reaching right; both wrists are at the belt's left end), or nil.
-- pn: whose belt (nil: the first player's)
function B.watchScreen(pn)
    local hud = B._huds[pn or 0]
    if not (hud and hud._drawn) then return nil end
    for _, b in ipairs(hud._boxes) do
        if b.kind == "watch" then
            return hud:getAbsoluteX() + b.x, hud:getAbsoluteY() + b.y, b.w, "left"
        end
    end
    return nil
end

-- Where a slot's box sits on screen (the hold-a-key list opens above it). pn: whose belt (nil: the first player's)
function B.boxScreen(i, pn)
    local hud = B._huds[pn or 0]
    if not (hud and hud._drawn) then return nil end
    for _, b in ipairs(hud._boxes) do
        if b.kind == "slot" and b.i == i then
            return hud:getAbsoluteX() + b.x + math.floor(b.w / 2), hud:getAbsoluteY() + b.y
        end
    end
    return nil
end

-- ----------------------------------------------------------------------------
-- Controller: the Character wheel's Belt slice gives the belt the pad (ZeD_DpadWheels.lua, H.beltSlice; D-pad Left
-- opens the wheel since beta 6). Punch list 250 (Nov 16 2026): it lands on the first slot; Left / Right walk the
-- boxes, Up opens IN YOUR BAGS; B, or a direction with nowhere to go, gives the pad back to the game. On the watch
-- A opens the full watch with the pad on it (B there comes back here, on the watch), X starts or pauses, Y lights it.
-- ----------------------------------------------------------------------------
function ZeD_BeltHUD:_gpBox()
    local g = self._gp
    if not g then return nil end
    return self._boxes[g.idx]
end

function B.focus(playerNum)
    local hud = B._huds[playerNum or 0]
    if not (hud and hud:wanted() and hud._drawn) then return false end
    local p = hud:player()
    -- start on the first slot (after the hands, their watch and the ammo tab)
    hud._gp = { idx = hud:_firstSlotIdx(), inList = false, row = 1, list = B.otherWeapons(p) }
    setJoypadFocus(playerNum, hud)
    p:setJoypadIgnoreAimUntilCentered(true)
    return true
end

function ZeD_BeltHUD:_firstSlotIdx()
    for i, b in ipairs(self._boxes) do if b.kind == "slot" then return i end end
    return math.min(2, #self._boxes)
end

-- Leaving the belt: back to the game, or to the ZeD window that held the pad
-- (control returns to the spot it came from)
function ZeD_BeltHUD:_leavePad()
    self._gp = nil
    -- (the full watch opened from here holds the pad: it is the watch's to give back, never taken from it here)
    local jd = JoypadState and JoypadState.players and JoypadState.players[(self.playerNum or 0) + 1]
    local wi = ZeD.Watch and ZeD.Watch.getInstance and ZeD.Watch.getInstance()
    if jd and wi and jd.focus == wi then return end
    setJoypadFocus(self.playerNum, nil)
    -- (a player whose windows are the game's own, ZeD.windowsFor: their pad goes back to their game; the others
    -- back to their own focused ZeD window)
    if type(self.playerNum) ~= "number" or not ZeD.windowsFor(self.playerNum) then return end
    local F = ZeD.Input and ZeD.Input.Focus
    local fw = F and F.getFocusedWindow and F.getFocusedWindow(self.playerNum)
    if fw and fw:isVisible() and not fw.windowShaded then F.reclaimEngineFocus(self.playerNum) end
end

-- The belt must never be a trap on the pad (no press does
-- nothing): a direction with nowhere to go on the belt leaves it, as B
-- does. Past either end, Down (the screen's edge), and Up with no list above.
-- (the ammo box is read, not pressed: the pad steps over it; the main hand's focus shows its count)
function ZeD_BeltHUD:_padStep(i, d)
    i = i + d
    while self._boxes[i] and self._boxes[i].kind == "ammo" do i = i + d end
    return self._boxes[i] and i or nil
end
-- The slot the pad carries (Y, B.setReorder) one place over; at the last slot it stays.
function ZeD_BeltHUD:_padCarry(d)
    local g = self._gp
    local a, b = self._boxes[g.idx], self._boxes[g.idx + d]
    if not (B._reorder and a and b and a.kind == "slot" and b.kind == "slot") then return end
    if B._reorder(self.playerNum, a.i, b.i) then g.idx = g.idx + d end
end
-- (the Messages notice is a box on the row now, "notice", walked in row order: the pad's mark on it is drawn by its
-- own element, ZeD.ErrorBox.padOn; A opens Messages. Belt row, the director, Nov 23 2026)
function ZeD_BeltHUD:onJoypadDirLeft()
    local g = self._gp
    if not g or g.inList then return end
    if g.lift then self:_padCarry(-1); return end
    local i = self:_padStep(g.idx, -1)
    if i then g.idx = i else self:_leavePad() end
end
function ZeD_BeltHUD:onJoypadDirRight()
    local g = self._gp
    if not g or g.inList then return end
    if g.lift then self:_padCarry(1); return end
    local i = self:_padStep(g.idx, 1)
    if i then g.idx = i else self:_leavePad() end
end
function ZeD_BeltHUD:onJoypadDirUp()
    local g = self._gp
    if not g then return end
    if g.lift then return end
    if not g.inList then
        if #g.list > 0 then g.inList, g.row = true, #g.list else self:_leavePad() end
    elseif g.row > 1 then g.row = g.row - 1 end
end
function ZeD_BeltHUD:onJoypadDirDown()
    local g = self._gp
    if not g then return end
    if g.lift then return end
    if not g.inList then self:_leavePad(); return end
    if g.row < #g.list then g.row = g.row + 1 else g.inList = false end
end

function ZeD_BeltHUD:onJoypadDown(button, joypadData)
    if ZeD.padStart and ZeD.padStart(button, joypadData, self.playerNum) then return end   -- (Start pauses: punch list 263)
    local g = self._gp
    if not g then return end
    local p = self:player()
    if g.lift then
        if button == Joypad.YButton or button == Joypad.AButton or button == Joypad.BButton then g.lift = nil end
        return
    end
    if button == Joypad.BButton then
        if g.inList then g.inList = false else self:_leavePad() end
        return
    end
    if g.inList then
        local e = g.list[g.row]
        if button == Joypad.AButton and e then
            if e.kind == "light" then ISDPadWheels.onToggleLight(p, e.item) else ISDPadWheels.onEquipPrimary(p, e.item) end
            self:_leavePad()
        end
        return
    end
    local b = self:_gpBox()
    if not b then return end
    if b.kind == "bag" then
        -- A: both windows, the pad in the Character window, as Y's tap (KISS #16)
        if button == Joypad.AButton then
            self._gp = nil
            B.bagAct(self.playerNum, true)
            -- (paused with both windows shut, none opens: the pad was still the belt's, with no mark on it and every
            -- button dead. punch 353, C1)
            local jd = JoypadState and JoypadState.players and JoypadState.players[(self.playerNum or 0) + 1]
            if jd and jd.focus == self then
                local F = ZeD.Input and ZeD.Input.Focus
                local fw = F and F.getFocusedWindow and F.getFocusedWindow(self.playerNum)
                if fw and fw:isVisible() and not fw.windowShaded then self:_leavePad() else self._gp = g end
            end
        elseif button == Joypad.XButton then
            -- X: the pick list (the press that opens a slot's or a hand's menu), the pad in it, back to this box after
            -- (Belt row, the director, Nov 22 2026)
            local ctx = B.bagMenu(self.playerNum, self:getAbsoluteX() + b.x + math.floor(b.w / 2), self:getAbsoluteY() + b.y)
            if ctx then
                ctx.origin = self
                ctx.mouseOver = 1
                setJoypadFocus(self.playerNum, ctx)
            end
        end
        return
    end
    if b.kind == "slot" and button == Joypad.YButton and B._reorder then g.lift = true; return end
    if b.kind == "speed" then
        if button == Joypad.AButton then B.speedKey(b.n) end   -- (KISS #22)
        return
    end
    if b.kind == "notice" then
        -- A on the Messages notice: the pad leaves the belt and Messages opens, as a click on it
        if button == Joypad.AButton then
            self:_leavePad()
            local E = ZeD.ErrorBox
            if E and E.press then E.press() end
        end
        return
    end
    if b.kind == "chat" or b.kind == "pvp" then
        if button == Joypad.AButton then B.tailAct(b.kind, self.playerNum or true, self.playerNum) end
        return
    end
    if b.kind == "extra" then
        -- another mod's box: A and X both open its menu, the pad's focus in it, back to the belt after
        if button == Joypad.AButton or button == Joypad.XButton then
            local ctx = self:_extraMenu(b, true)
            if ctx then
                ctx.origin = self
                ctx.mouseOver = 1
                setJoypadFocus(self.playerNum, ctx)
            end
        end
        return
    end
    if b.kind == "watch" then
        -- (split view: the one watch panel is the first player's, W.install; another player's belt watch only shows)
        if (self.playerNum or 0) ~= 0 then return end
        -- A: the full watch, the pad on it (its setting, speed and alarm; B there comes back to this box)
        if button == Joypad.AButton then
            if not (ZeD.Watch.padOpen and ZeD.Watch.padOpen(self.playerNum, self)) then ZeD.Watch.act("face") end
        elseif button == Joypad.XButton then ZeD.Watch.act("start")
        elseif button == Joypad.YButton and ZeD.Watch.hasLight(b.plate) then ZeD.Watch.act("light") end   -- Timez glow, CaZio bulb
        return
    end
    if button == Joypad.AButton then
        if b.kind == "slot" then
            B.activate(self.playerNum, b.i)
        elseif b.kind == "hand" then
            local item = handItem(p, b)
            if item then ISInventoryPaneContextMenu.unequipItem(item, self.playerNum) end
        end
    elseif button == Joypad.XButton then
        local ax, ay = self:getAbsoluteX() + b.x + math.floor(b.w / 2), self:getAbsoluteY() + b.y
        local ctx
        if b.kind == "slot" then
            ctx = B.slotMenu(self.playerNum, b.i, ax, ay)
        elseif b.kind == "hand" then
            local item = handItem(p, b)
            if item then ctx = ISInventoryPaneContextMenu.createMenu(self.playerNum, true, { item }, ax, ay) end
        end
        if ctx then
            ctx.origin = self
            ctx.mouseOver = 1
            setJoypadFocus(self.playerNum, ctx)
        end
    end
end

function ZeD_BeltHUD:onLoseJoypadFocus(joypadData)
    -- a context menu opened from X takes focus; come back to the belt after it
    -- (and the full watch opened from the belt's watch: the belt keeps its place for the pad's way back)
    local ctx = getPlayerContextMenu(self.playerNum)
    if not (ctx and ctx:isAnyVisible()) and not self._padHandoff then self._gp = nil end
    self._padHandoff = nil
end
function ZeD_BeltHUD:onGainJoypadFocus(joypadData)
    if not self._gp then self._gp = { idx = self:_firstSlotIdx(), inList = false, row = 1, list = B.otherWeapons(self:player()) } end
end
--- The pad back from what the belt opened (the full watch): true when the belt took it, on the box it left from.
function ZeD_BeltHUD:padReturn()
    if not (self._gp and self:wanted() and self._drawn) then self._gp = nil; return false end
    setJoypadFocus(self.playerNum, self)
    return true
end

-- IN YOUR BAGS: the rest of vanilla's D-pad Left wheel, above the belt
function ZeD_BeltHUD:_drawPadList()
    local g = self._gp
    local T, tm = ZeD.T, ZeD.TM
    local rows = g.list
    local rh = T.px(LIST_ROW_H)
    local lw = T.px(LIST_W)
    local hh = T.px(22)
    local total = hh + #rows * rh
    local x = math.floor((self:getWidth() - lw) / 2)
    local y = -total - T.px(10)
    -- a pop-up over the game: its fill is the prop's own (solid), the 1u frame and System 7's hard shadow
    ZeD.Atoms.drawHardShadow(self, x, y, lw, total)
    self:drawRect(x, y, lw, total, 0.96, col(T.surf1))
    self:drawRect(x, y, lw, hh, 1, col(T.surf2))
    local f1, f2 = T.fontF1, T.fontF2
    local ac = T.accentText
    self:drawText(ZeD.textCase(ZeD.tr("UI_ZeD_Belt_InBags")), x + T.px(8), y + math.floor((hh - tm:getFontHeight(f1)) / 2), ac.r, ac.g, ac.b, 1, f1)
    for n, e in ipairs(rows) do
        local ry = y + hh + (n - 1) * rh
        local focused = g.inList and g.row == n
        local onFocus = focused and ZeD.Focus.mark(self, x, ry, lw, rh, self._mkOpts)
        local tex = call(e.item, "getTex")
        local isz = T.px(18)
        if tex then self:drawTextureScaledAspect(tex, x + T.px(8), ry + math.floor((rh - isz) / 2), isz, isz, 1, 1, 1, 1) end
        local name = e.kind == "light" and ZeD.tr("UI_ZeD_Belt_BestLight", e.item:getDisplayName()) or e.item:getDisplayName()
        local tc = (focused and onFocus) and T.textOnFocus or T.text
        self:drawText(name, x + T.px(34), ry + math.floor((rh - tm:getFontHeight(f2)) / 2), tc.r, tc.g, tc.b, 1, f2)
        local where = getText("IGUI_InventoryTooltip")
        local c = e.item:getContainer()
        local bag = c and c:getContainingItem()
        if bag then where = bag:getName() end
        if e.item:getAttachedSlot() > 0 then where = B.tagFor(e.item:getAttachedSlot()) end
        ZeD.Atoms.drawTextRight(self, where, x + lw - T.px(8), ry + math.floor((rh - tm:getFontHeight(f1)) / 2), f1, (focused and onFocus) and T.textOnFocus or T.textDim)
        self:drawRect(x, ry + rh - T.px(1), lw, T.px(1), 1, col(T.border))
    end
    -- the frame last, over the rows' edges
    ZeD.Atoms.frame(self, x, y, lw, total, T.borderS)
end

-- ----------------------------------------------------------------------------
-- Lifecycle: one belt a local player. In split-screen the game's hotbar is parked for every
-- player (Overrides/Belt.lua), so every player needs a belt of their own here. Each sits on its player's screen (the
-- HUD places itself by its playerNum); B._hud stays the first player's, for the callers that know of one belt
-- ----------------------------------------------------------------------------
B._huds = B._huds or {}
function B.install(pn)
    pn = pn or 0
    local have = B._huds[pn]
    if have then return have end
    local hud = ZeD_BeltHUD:new(pn)
    hud:initialise()
    -- (split view: players 2 to 4 draw it in their own theme, PlayerTheme.lua; the first player's is left as it is)
    if ZeD.Theme and ZeD.Theme.adopt then ZeD.Theme.adopt(hud) end
    hud:addToUIManager()
    hud:setVisible(true)
    B._huds[pn] = hud
    if pn == 0 then B._hud = hud end
    print("[ZeD] Belt: hands + hotbar belt installed for player " .. tostring(pn + 1))
    return hud
end
-- pn: the local player's number (nil: the first player's belt)
function B.getHUD(pn) return B._huds[pn or 0] end

-- (Where ZeD's notices come out: the Messages notice, ZeD.ErrorBox.anchor, on player one's row while the belt draws
-- (B.noticeScreen), else in the screen's corner. Belt row, the director, Nov 23 2026)

-- hidden while it should not show (a top-level panel would still catch clicks)
local function visibilityTick()
    for _, hud in pairs(B._huds) do
        local want = hud:wanted()
        -- (the driver keeps the panel up for the speed keys alone, keysOnly: time controls, the director, Nov 22 2026)
        local vis = want or (hud.keysOnly ~= nil and hud:keysOnly())
        if vis ~= hud:getIsVisible() then hud:setVisible(vis) end
        -- back home between frames (a mod that slides the belt while it draws: Auto-Hide Hotbar; _prerender)
        if want and hud._homeX and (hud:getX() ~= hud._homeX or hud:getY() ~= hud._homeY) then
            hud:setX(hud._homeX); hud:setY(hud._homeY)
        end
        if not want then
            hud._drawn = false
            -- (no mouse-up reaches a hidden belt: drop a drag it was holding) (beast W40)
            if hud._out or hud._press then
                hud._out, hud._press = nil, nil
                hud:setCapture(false)
            end
            if hud._tip then hud._tip:setVisible(false) end
            if hud._gp then hud:_leavePad() end
        end
    end
end

-- (a game's start: the belts of a game before go; one for each player there is. The game creates its players before
-- OnGameStart, so a belt one of them got is taken off the screen first, never left drawing beside the new one)
Events.OnGameStart.Add(function()
    for _, hud in pairs(B._huds) do pcall(hud.removeFromUIManager, hud) end
    B._hud, B._huds = nil, {}
    B.install(0)
    for pn = 1, 3 do if getSpecificPlayer(pn) then pcall(B.install, pn) end end
end)
-- (a player who joins split-screen gets a belt; a respawn keeps the one there is: it reads its player each frame)
Events.OnCreatePlayer.Add(function(pn) if type(pn) == "number" and pn >= 0 and pn < 4 then pcall(B.install, pn) end end)
Events.OnTick.Add(visibilityTick)

print("[ZeD] Belt: module loaded")
return B
