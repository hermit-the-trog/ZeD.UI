-- ZeD-UI/42/media/lua/client/ZeD/ItemCardOrganism.lua
-- ============================================================================
-- ITEM CARD ORGANISM - client; the draw half of O08 (ZeD_ItemCard).
-- Assembles atoms, molecules and facts panels into the complete universal
-- item card: renderBody, defined here, paints the whole card every frame.
--
-- Organism contract:
--   ZeD_ItemCard:renderBody({sourceContext, marks?})
--     sourceContext = "equipped" | "inventory" | "container" | "ground"
--     marks         = optional precomputed {fav, nocraft, dispose}
--
-- It branches on width, source context and categoryOf's coarse category
-- (verbs; clothing body vs generic). Finer item-type dispatch goes through
-- ZeD.ItemFactsPanel.factsFor(item), never through instanceof chains here.
--
-- Loads alphabetically after ItemCard.lua (defines the ZeD_ItemCard class)
-- and before ItemFactsPanel.lua (whose registry is read at runtime, not
-- load time).
-- ============================================================================

require "ZeD/Tr"
require "ZeD/ZeD_HerbalName"   -- (berry and mushroom names: QA K3)
ZeD = ZeD or {}
ZeD.ItemCard = ZeD.ItemCard or {}

-- The words on the card's verb buttons. A verb keeps its English id (the card
-- dispatches on it); the button shows the id's translation. Vanilla's own words where
-- vanilla has them.
ZeD.ItemCard.VERB_KEYS = {
    EQUIP = "UI_ZeD_Card_VerbEquip", UNEQUIP = "ContextMenu_Unequip", DROP = "ContextMenu_Drop",
    TAKE = "ContextMenu_Grab", EAT = "ContextMenu_Eat", READ = "ContextMenu_Read",   -- (TAKE reads Grab: punch list 227)
    USE = "UI_ZeD_Card_VerbUse", DRINK = "ContextMenu_Drink", WEAR = "ContextMenu_Wear",
    ["OFF HAND"] = "UI_ZeD_Card_VerbOffHand", ["TWO HANDS"] = "UI_ZeD_Card_VerbTwoHands", MORE = "ContextMenu_More",
    WASH = "ContextMenu_Wash", REPAIR = "ContextMenu_Repair",
    BANDAGE = "ContextMenu_Bandage",   -- (KISS #29: a bandage's card bandages, in the game's word)
    PAD = "UI_ZeD_Card_VerbPad", SHARPEN = "UI_ZeD_Card_VerbSharpen",
}
function ZeD.ItemCard.verbText(id)
    local k = ZeD.ItemCard.VERB_KEYS[id]
    if k then return ZeD.tr(k) end
    return id
end

-- The widest of the short zone words (Left, Right, Upper, Lower) in the player's
-- language, so the name column of a zone row fits them.
-- (Dec 22 2026, QA's hunt c10-S2: every zone row asks; kept per font while the words and the measures hold)
local _sideW = { ep = nil, w = {} }
function ZeD.ItemCard.sideW(font)
    local tm = ZeD.TM
    local X = ZeD.Text
    local ep = X and X.wordsEpoch and X.wordsEpoch() or nil
    if ep == nil or _sideW.ep ~= ep then _sideW.ep, _sideW.w = ep, {} end
    local w = _sideW.w[font]
    if w then return w end
    w = 0
    for _, k in ipairs({ "UI_ZeD_Card_ZoneLeft", "UI_ZeD_Card_ZoneRight", "UI_ZeD_Card_ZoneUpper", "UI_ZeD_Card_ZoneLower" }) do
        local m = tm:MeasureStringX(font, ZeD.tr(k))
        if m > w then w = m end
    end
    _sideW.w[font] = w
    return w
end

-- ---------------------------------------------------------------------------
-- Internal helpers (module-scope; not exported)
-- ---------------------------------------------------------------------------

local function safeGet(item, m, ...)
    if not item then return nil end
    local fn = item[m]; if not fn then return nil end
    local ok, r = pcall(fn, item, ...); if ok then return r end; return nil
end

-- Width preset: <320 → compact 220w; ≥320 → 480w.
-- Returns (compact:bool, presetName:"220"|"480") for downstream branches.
local function widthPreset(w)
    local T = ZeD.T
    if w < T.px(320) then return true, "220" end
    return false, "480"
end

-- Resolve the value-class string from a numeric ratio in [0..1]: dim at 0 or
-- nil, bad under 0.30, warn under 0.60, plain up to 0.85, good from there on.
-- Used for the cond-dot on CONDITION rows.
local function ratioClass(r)
    if not r or r <= 0 then return "dim" end
    if r < 0.30 then return "bad"  end
    if r < 0.60 then return "warn" end
    if r < 0.85 then return nil    end
    return "good"
end

local function ratioColor(r)
    local T = ZeD.T
    local cls = ratioClass(r)
    if cls == "bad"  then return T.danger end
    if cls == "warn" then return T.warning end
    if cls == "good" then return T.positive end
    if cls == "dim"  then return T.textDim end
    return T.text
end

-- Anatomical zone grouping. Each entry maps the full zone name (as produced
-- by ItemCard.lua's ZONE_DISPLAY_NAMES) to its group + the short within-group
-- child name. Consecutive same-group zones sit under one section header
-- (TORSO, UPPER ARM, ...) with the child name reduced to
-- "Upper"/"Lower"/"Left"/"Right".
-- Both entries are translation keys (the group heading, the child word); the group key
-- is also the identity that tells where one group ends and the next begins.
local ZONE_GROUP_MAP = {
    ["Upper Torso"]     = {"UI_ZeD_Card_ZoneTorso",    "UI_ZeD_Card_ZoneUpper"},
    ["Lower Torso"]     = {"UI_ZeD_Card_ZoneTorso",    "UI_ZeD_Card_ZoneLower"},
    ["Back"]            = {"UI_ZeD_Card_ZoneTorso",    "IGUI_health_Back"},
    ["Head"]            = {"IGUI_health_Head",     "IGUI_health_Head"},
    ["Neck"]            = {"IGUI_health_Head",     "IGUI_health_Neck"},
    ["Groin"]           = {"IGUI_health_Groin",    "IGUI_health_Groin"},
    ["Left Upper Arm"]  = {"UI_ZeD_Card_ZoneUpperArm", "UI_ZeD_Card_ZoneLeft"},
    ["Right Upper Arm"] = {"UI_ZeD_Card_ZoneUpperArm", "UI_ZeD_Card_ZoneRight"},
    ["Left Forearm"]    = {"UI_ZeD_Card_ZoneLowerArm", "UI_ZeD_Card_ZoneLeft"},
    ["Right Forearm"]   = {"UI_ZeD_Card_ZoneLowerArm", "UI_ZeD_Card_ZoneRight"},
    ["Left Thigh"]      = {"UI_ZeD_Card_ZoneThigh",    "UI_ZeD_Card_ZoneLeft"},
    ["Right Thigh"]     = {"UI_ZeD_Card_ZoneThigh",    "UI_ZeD_Card_ZoneRight"},
    ["Left Shin"]       = {"UI_ZeD_Card_ZoneShin",     "UI_ZeD_Card_ZoneLeft"},
    ["Right Shin"]      = {"UI_ZeD_Card_ZoneShin",     "UI_ZeD_Card_ZoneRight"},
    ["Left Foot"]       = {"UI_ZeD_Card_ZoneFoot",     "UI_ZeD_Card_ZoneLeft"},
    ["Right Foot"]      = {"UI_ZeD_Card_ZoneFoot",     "UI_ZeD_Card_ZoneRight"},
    ["Left Hand"]       = {"UI_ZeD_Card_ZoneHand",     "UI_ZeD_Card_ZoneLeft"},
    ["Right Hand"]      = {"UI_ZeD_Card_ZoneHand",     "UI_ZeD_Card_ZoneRight"},
}

-- 220w short labels for Facts rows: a row may carry a `short` label (translated by
-- ItemFactsPanel). Long labels overflow the narrow card, so the short one is used at
-- compact widths only - 480w keeps the full labels.

-- Resolve a zone's seg-bar segment color - patch material overrides
-- condition for the visual; otherwise the color ramps with condition.
local function _zoneSegColor(zCfg)
    local T = ZeD.T
    if zCfg.dock and zCfg.dock.flag then
        local flag = zCfg.dock.flag
        if     flag == "TORN"          then return T.danger
        elseif flag == "WORN"          then return T.warning
        elseif flag == "Leather"       then return T.matLeather or T.warning
        elseif flag == "Denim"         then return T.matDenim   or T.info
        elseif flag == "Fabric"
            or flag == "Ripped Sheets" then return T.matFabric  or T.text
        end
    end
    local ratio = math.max(0, math.min(1, (zCfg.pct or 100) / 100))
    return ratioColor(ratio)
end

-- A zone's dock: an icon button (the push button's outline, the hover wash, the
-- controller's mark) holding the zone's glyph: "+" repairs a hole (in the warning
-- colour), "x" takes a patch off, a greyed "v" is a sound zone (nothing to do).
-- zCfg.focus = the focus mark's opts when the controller is on it.
-- @return the button's rect when it can be pressed, else nil
local _dockOpts, _dockGlyph = {}, "v"
local function _dockGlyphFn(p, ix, iy, s, c)
    local f = ZeD.T.fontF1
    local tw = ZeD.TM:MeasureStringX(f, _dockGlyph)
    local th = ZeD.TM:getFontHeight(f)
    p:drawText(_dockGlyph, ix + math.floor((s - tw) / 2), iy + math.floor((s - th) / 2), c.r, c.g, c.b, c.a or 1, f)
end
local function _drawDockCell(panel, x, y, size, zCfg)
    local T = ZeD.T
    local action = zCfg.action
    _dockGlyph = (action == "repair" and "+") or (action == "remove-patch" and "x") or "v"
    local o = _dockOpts
    o.disabled = not action
    o.hover = action and ZeD.Atoms.mouseIn(panel, x, y, size, size) or false
    o.focus = action and zCfg.focus or nil
    o.tint = (action == "repair") and T.warning or nil
    o.help = action and ZeD.tr(action == "repair" and "UI_ZeD_Card_HelpDockRepair" or "UI_ZeD_Card_HelpDockPatch") or nil
    o.iconSize = size - T.px(4)
    ZeD.Molecules.drawIconButton(panel, x, y, size, _dockGlyphFn, o)
    if action then return {x = x, y = y, w = size, h = size} end
    return nil
end

-- A zone's condition: the framed strip (ZeD.Atoms.drawFillBar, ten segments) in the zone's
-- colour (its patch material, else its condition), at the list rows' height; label: the zone's
-- name, for the help line ("Front 64%")
local function _drawZoneBar(panel, x, y, w, rowH, ratio, segC, label)
    local A = ZeD.Atoms
    local h = (A.fillBarCompactH and A.fillBarCompactH()) or ZeD.T.px(8)
    A.drawFillBar(panel, x, y + math.floor((rowH - h) / 2), w, ratio, false, segC, h, label)
end

-- 220w single-row zone layout: NAME(measured) | gap | BAR(1fr) |
-- PCT(measured) | gap | DOCK(square). Row height + column widths scale with
-- font height so larger text-size presets don't clip. (480w rows go through
-- _drawZoneRow480 below.)
-- @return rowH, outDockRect (outDockRect = nil if no dock)
local function _drawZoneRow220(panel, x, y, w, zCfg)
    local T  = ZeD.T
    local tm = ZeD.TM
    local font  = T.fontF1
    local fontH = T.fontF1H or tm:getFontHeight(font)

    -- Row height: font height + generous breathing (8px = 4px above & below).
    -- Bar/dock track row. At fontH=10 → rowH=20; at fontH=18 → rowH=26.
    local rowH  = math.max(fontH + T.px(8), T.px(20))
    local dockH = math.max(fontH + T.px(6), T.px(18))
    local barH  = math.max(math.floor(fontH * 0.55), T.px(7))

    -- Column widths derived from text metrics - name fits widest typical
    -- short label ("Right"); pct fits "100%"; dock is square dockH.
    local nameW = math.max(ZeD.ItemCard.sideW(font) + T.px(6), T.px(40))
    local pctW  = math.max(tm:MeasureStringX(font, "100%") + T.px(4), T.px(28))
    local dockW = dockH + T.px(4)
    local gap   = T.px(6)

    local barX  = x + nameW + gap
    local pctX  = x + w - dockW - gap - pctW
    local dockX = x + w - dockW
    local barW  = pctX - barX - gap

    local textY  = y + math.floor((rowH - fontH) / 2)
    local pct    = math.max(0, math.min(100, zCfg.pct or 100))
    local ratio  = pct / 100
    local segC   = _zoneSegColor(zCfg)

    -- Name (mono, T.text)
    local nameStr = zCfg.name or ""
    panel:drawText(nameStr, x + T.px(4), textY,
        T.text.r, T.text.g, T.text.b, T.text.a or 1, font)

    -- Bar: the framed strip in the zone's colour (the colour says the state, the figure is plain text)
    _drawZoneBar(panel, barX, y, barW, rowH, ratio, segC, zCfg.name)

    -- Pct (mono, right-aligned)
    local pctStr   = tostring(math.floor(pct + 0.5)) .. "%"
    local pctTextW = ZeD.TM:MeasureStringX(font, pctStr)
    panel:drawText(pctStr, pctX + pctW - pctTextW, textY,
        T.text.r, T.text.g, T.text.b, T.text.a or 1, font)

    -- Dock cell, always drawn: an icon button, greyed for a sound zone. outDockRect
    -- only when it can be pressed, so the click router skips the greyed ones.
    local outDockRect = _drawDockCell(panel, dockX + math.floor((dockW - dockH) / 2), y + math.floor((rowH - dockH) / 2), dockH, zCfg)

    return rowH, outDockRect
end

-- 480w zone row layout: NAME(60) | gap | PCT(36, right) | gap | BAR(1fr)
-- | gap | FLAG-TEXT(measured) | gap | DOCK(24). The wide card's five
-- columns; 220w rows go through _drawZoneRow220 above.
-- @param flagWOverride  Caller-computed flag column width (max across all
--                       zones in the item) so columns align AND the column
--                       collapses for all-pristine clothing - bars expand.
-- @return rowH, outDockRect
local function _drawZoneRow480(panel, x, y, w, zCfg, flagWOverride)
    local T  = ZeD.T
    local tm = ZeD.TM
    local font  = T.fontF1
    local fontH = T.fontF1H or tm:getFontHeight(font)

    local rowH  = math.max(fontH + T.px(10), T.px(22))
    local dockH = math.max(fontH + T.px(6), T.px(20))
    local barH  = math.max(math.floor(fontH * 0.5), T.px(6))

    local nameW  = math.max(ZeD.ItemCard.sideW(font) + T.px(12), T.px(60))
    local pctW   = math.max(tm:MeasureStringX(font, "100%") + T.px(4), T.px(36))
    local flagW  = flagWOverride
                  or math.max(tm:MeasureStringX(font, ZeD.tr("UI_ZeD_Card_FlagLeather")) + T.px(8), T.px(76))
    local dockW  = dockH + T.px(4)
    local gap    = T.px(8)

    local pctX  = x + nameW + gap
    local barX  = pctX + pctW + gap
    local dockX = x + w - dockW
    local flagX = dockX - gap - flagW
    local barW  = flagX - barX - gap

    local nameY = y + math.floor((rowH - fontH) / 2)
    local pctY  = nameY
    local flagY = nameY

    local pct   = math.max(0, math.min(100, zCfg.pct or 100))
    local ratio = pct / 100
    local segC  = _zoneSegColor(zCfg)

    -- Name (mono, T.text)
    panel:drawText(zCfg.name or "", x, nameY,
        T.text.r, T.text.g, T.text.b, T.text.a or 1, font)

    -- Pct (right-aligned in pctW, plain text: the bar carries the colour)
    local pctStr  = tostring(math.floor(pct + 0.5)) .. "%"
    local pctTW   = tm:MeasureStringX(font, pctStr)
    panel:drawText(pctStr, pctX + pctW - pctTW, pctY,
        T.text.r, T.text.g, T.text.b, T.text.a or 1, font)

    -- Bar: the framed strip in the zone's colour
    _drawZoneBar(panel, barX, y, barW, rowH, ratio, segC, zCfg.name)

    -- Flag (right-aligned in flagW): the word in the text colour after a square
    -- mark in the state's colour (torn, worn, the patch's material)
    local flagStr  = "-"
    local flagC    = nil
    if zCfg.dock and zCfg.dock.flag then
        flagStr = zCfg.dock.flag
        if     flagStr == "TORN"          then flagStr, flagC = ZeD.tr("UI_ZeD_Card_FlagTorn"), T.danger
        elseif flagStr == "WORN"          then flagStr, flagC = ZeD.tr("UI_ZeD_Card_FlagWorn"), T.warning
        elseif flagStr == "Leather"       then flagStr, flagC = ZeD.tr("UI_ZeD_Card_FlagLeather"), T.matLeather or T.warning
        elseif flagStr == "Denim"         then flagStr, flagC = ZeD.tr("UI_ZeD_Card_FlagDenim"),   T.matDenim   or T.info
        elseif flagStr == "Fabric"
            or flagStr == "Ripped Sheets" then flagStr, flagC = ZeD.tr("UI_ZeD_Card_FlagFabric"),  T.matFabric  or T.text
        end
        flagStr = ZeD.textCase(flagStr)
    end
    local flagTW = tm:MeasureStringX(font, flagStr)
    local ftc = flagC and T.text or T.textDim
    panel:drawText(flagStr, flagX + flagW - flagTW, flagY,
        ftc.r, ftc.g, ftc.b, ftc.a or 1, font)
    if flagC then
        local sq = T.px(6)
        ZeD.Atoms.drawStatusDot(panel, flagX + flagW - flagTW - T.px(4) - sq, flagY + math.floor((fontH - sq) / 2), flagC, sq)
    end

    -- Dock cell: the same icon button as 220w
    local outDockRect = _drawDockCell(panel, dockX + math.floor((dockW - dockH) / 2), y + math.floor((rowH - dockH) / 2), dockH, zCfg)

    return rowH, outDockRect
end

-- Multi-segment ZONES bar - N equal-width segments, each colored per
-- _zoneSegColor of the corresponding zone. Sits inline in the 480w
-- disclosure header; at 220w it draws beneath the header when expanded.
local function _drawZoneSegBar(panel, x, y, w, h, zones)
    local T = ZeD.T
    if not zones or #zones == 0 then return end
    panel:drawRect(x, y, w, h,
        T.surf2.a or 1, T.surf2.r, T.surf2.g, T.surf2.b)
    panel:drawRectBorder(x, y, w, h,
        T.borderS.a or 1, T.borderS.r, T.borderS.g, T.borderS.b)
    local pad = T.px(1)
    local segGap = T.px(1)
    local innerW = w - pad * 2
    local n = #zones
    local segW = math.floor((innerW - segGap * (n - 1)) / n)
    local cx = x + pad
    for i, zCfg in ipairs(zones) do
        local sc = _zoneSegColor(zCfg)
        local thisW = (i == n) and (x + w - pad - cx) or segW
        panel:drawRect(cx, y + pad, thisW, h - pad * 2,
            sc.a or 1, sc.r, sc.g, sc.b)
        cx = cx + thisW + segGap
    end
end

-- The item's coarse category, for verb resolution and the clothing/generic
-- body split. ItemCard.lua's getItemCategory is file-local and can't be
-- reached from here, so the same logic is repeated - keep the two in step.
local function categoryOf(item)
    if not item then return "Item" end
    if safeGet(item, "getFluidContainer") or (ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item)) then return "Fluid" end   -- (on the floor: its world object's)
    if instanceof(item, "HandWeapon") then
        local ammo = safeGet(item, "getAmmoType")
        if ammo and ammo ~= "" then return "Firearm" end
        return "Weapon"
    end
    local cat = safeGet(item, "getCategory")
    if cat == "Food" then return "Food" end
    if cat == "Clothing" then return "Clothing" end
    if instanceof(item, "DrainableComboItem") then return "Drainable" end
    if cat == "Literature" then return "Literature" end
    local cap = safeGet(item, "getItemCapacity")
    if cat == "Container" or (cap and cap > 0) then return "Container" end
    if instanceof(item, "Key") then return "Key" end
    if safeGet(item, "canEmitLight") then return "Light" end
    return "Item"
end

-- The card's Drink and the controller's held A share this one rule (QA K1-2): Drink only where the
-- game's own menu and double-click offer it (vanilla ISInventoryPaneContextMenu 437-443 and 2318-2322,
-- ISInventoryPane 1039): fluid in it, not sealed, a beverage (water, pop, beer: never bleach, gasoline
-- or rubbing alcohol), not known to be tainted, in a container of 3 L or less. Bleach keeps its Drink
-- in the right-click menu only. Returns ok, then the game's reason when it is there but grayed
-- (stuffed, and the drink feeds you: Too full to eat more).
function ZeD.ItemCard.canDrink(item, playerObj)
    local fc = safeGet(item, "getFluidContainer")
    if not fc or safeGet(fc, "isEmpty") or safeGet(item, "isSealed") then return false end
    local fluid = safeGet(fc, "getPrimaryFluid")
    local okB, bev = pcall(function() return fluid:isCategory(FluidCategory.Beverage) end)
    if not (okB and bev) then return false end
    if safeGet(fc, "isTaintedStatusKnown") then return false end
    local cap = safeGet(fc, "getCapacity")
    if cap and cap > 3.0 then return false end
    if playerObj and ZeD.ItemCard.tooFull(playerObj) then
        local okH, feeds = pcall(function() return fc:getProperties():getHungerChange() ~= 0 end)
        if okH and feeds then return true, "Tooltip_CantEatMore" end
    end
    return true
end

-- Stuffed: the game lets nothing more be eaten (vanilla ISInventoryPaneContextMenu 499-503 grays its Eat
-- with Tooltip_CantEatMore; the Well Fed moodle at 3 or more, ZeD_QuickWheel's Q.tooFull) (QA K1-2)
function ZeD.ItemCard.tooFull(playerObj)
    local ok, full = pcall(function() return playerObj:getMoodles():getMoodleLevel(MoodleType.FOOD_EATEN) >= 3 end)
    return ok and full or false
end

-- The card's Eat and the controller's held A share this one rule (QA K1-2): the game grays Eat when
-- stuffed, on food that feeds (hunger below 0; a cigarette, which feeds nothing, is never grayed).
-- Returns the game's reason key when grayed, else nil.
-- Does a drainable get the card's Use? Only a consumable that isn't a poison-show one (pills, smokes): the game's
-- double-click does nothing on wipes or thread. The card's verb and the pad row's hold-A share this (QA K2 review)
function ZeD.ItemCard.drainableUse(item)
    local okT, usable = pcall(function() return item:hasTag(ItemTag.CONSUMABLE) and not item:hasTag(ItemTag.SHOW_POISON) end)
    return okT and usable and true or false
end
function ZeD.ItemCard.eatOff(item, playerObj)
    if not playerObj or not ZeD.ItemCard.tooFull(playerObj) then return nil end
    local h = safeGet(item, "getHungChange")
    if h and h < 0 then return "Tooltip_CantEatMore" end
    return nil
end

-- ---------------------------------------------------------------------------
-- Marks (FAV / NO-CRAFT / DISPOSE) - what the flag strip's chips show.
-- Fav is the game's own favorite flag; nocraft and dispose read through
-- ActionStrip.getState under its "protect" and "unwanted" keys - the chip
-- names and the state keys differ on purpose, so don't rename either side.
-- ---------------------------------------------------------------------------
local function readMarks(item, playerNum)
    if not item then return {fav=false, nocraft=false, dispose=false} end
    local fav = safeGet(item, "isFavorite") or false
    local nc, dis = false, false
    -- no-craft is vanilla's "Unusable in Recipes" (so the game's crafting
    -- honors it, not a ZeD-only mark nothing reads) and unwanted is per
    -- player: both through ActionStrip.getState
    if ZeD and ZeD.ActionStrip and ZeD.ActionStrip.getState then
        local ok, v = pcall(ZeD.ActionStrip.getState, item, "unwanted", playerNum)
        if ok then dis = v and true or false end
        local ok2, v2 = pcall(ZeD.ActionStrip.getState, item, "protect", playerNum)
        if ok2 then nc = v2 and true or false end
    end
    local m = {fav = fav, nocraft = nc, dispose = dis}
    -- an add-on's marks after the three (ZeD.ItemCard.addMark): m[id], m[id .. "Text"], m[id .. "Hint"];
    -- a mark whose state is nil (its add-on switched off) is no button and no stop
    if ZeD.ItemCard and ZeD.ItemCard.markStates then ZeD.ItemCard.markStates(m, item, playerNum or 0) end
    return m
end

-- ---------------------------------------------------------------------------
-- Header verb cluster (back-bar) - primary action by source context.
-- Returns an array of {id, label, primary, isMore?}. drawCardBackBar lays the
-- cluster out right-aligned: the last entry (MORE) sits at the right edge,
-- the primary (first) leftmost of the cluster.
-- ---------------------------------------------------------------------------
-- DROP: seated with the window shut nothing goes out to the ground, so it is grayed with the game's
-- reason, as the game's own Drop and the loot To floor are (QA eq_tab 14)
local function dropVerb(playerObj)
    local v = {id = "DROP", label = ZeD.ItemCard.verbText("DROP"), primary = false}
    local IR = ZeD.InventoryRenderer
    if playerObj and IR and IR.carWindowShut and IR.carWindowShut(playerObj) then
        v.disabled, v.offHelp = true, getText("ContextMenu_DropFromVehicle")
    end
    return v
end

local function headerVerbsForContext(ctx, item, playerObj)   -- (playerObj: the stuffed test, QA K1-2)
    if not item then return {} end
    local cat = categoryOf(item)

    -- MORE: the item's whole context menu, in the player's chosen look, at
    -- the button: everything the card has no room for (drop, put in, off
    -- hand, rename, vanilla's and mods' options) is one press away on every
    -- card, mouse or controller.
    local VT = ZeD.ItemCard.verbText
    local more = {id = "MORE", label = VT("MORE"), primary = false, isMore = true}
    if ctx == "equipped" then
        local out = { {id = "UNEQUIP", label = VT("UNEQUIP"), primary = true} }
        -- a weapon in hand: Off hand and Two hands are buttons of their own, not only under More (the director's
        -- call 8, Nov 25 2026). Off hand while it is in the main hand; Two hands while it is not in both.
        -- keepCompact: the 220 card keeps them where they fit (compactVerbs)
        if (cat == "Weapon" or cat == "Firearm") and playerObj then
            local pri, sec = playerObj:getPrimaryHandItem(), playerObj:getSecondaryHandItem()
            if pri == item or sec == item then
                if pri == item then out[#out + 1] = {id = "OFF HAND", label = VT("OFF HAND"), primary = false, keepCompact = true} end
                -- (as the game offers Equip in Both Hands: a two-handed weapon, or one that needs both hands; QA's read)
                local twoOK = safeGet(item, "isTwoHandWeapon") == true or safeGet(item, "isRequiresEquippedBothHands") == true
                if twoOK and not (pri == item and sec == item) then
                    out[#out + 1] = {id = "TWO HANDS", label = VT("TWO HANDS"), primary = false, keepCompact = true}
                end
            end
        end
        out[#out + 1] = dropVerb(playerObj)
        out[#out + 1] = more
        return out
    end

    -- inventory, container and ground share the same primary verb logic, modulo TAKE
    -- being needed when source is a non-player container or the floor.
    -- (Nov 14 2026, punch list 227, the design lead's "Show it": a thing on the floor shows Grab, its main action,
    -- More, as in a crate. The game's own handlers the verbs run (eat, wear, equip, read, drink) bring a floor item
    -- over first themselves, from the floor container the World window shares, as the game's context menu does.)
    local primary
    if cat == "Clothing" then
        -- (QA K1-13) clothes read Wear, the game's word, as a backpack's does; the same EQUIP action runs
        primary = {id = "EQUIP", label = VT("WEAR"), primary = true}
    elseif cat == "Weapon" or cat == "Firearm" then
        primary = {id = "EQUIP", label = VT("EQUIP"), primary = true}
    elseif cat == "Food" then
        -- a food item with a verb of its own (the game's CustomContextMenu: Smoke, Drink, Chew ...)
        -- shows that verb, the game's own words; the button still runs the game's eat, which smokes,
        -- drinks or chews it. EAT on a cigarette would read wrong.
        local own = safeGet(item, "getCustomMenuOption")
        primary = {id = "EAT", label = (own and own ~= "") and tostring(own) or VT("EAT"), primary = true}
        -- stuffed: grayed with the game's reason, as its own Eat is (QA K1-2)
        local off = ZeD.ItemCard.eatOff(item, playerObj)
        if off then primary.disabled, primary.offHelp = true, getText(off) end
    elseif cat == "Literature" then
        primary = {id = "READ", label = VT("READ"), primary = true}
    elseif cat == "Drainable" then
        -- USE is the game's double-click, which only takes pills and smokes (consumable, not a poison-show one):
        -- wipes, thread and the other drainables get no Use, it would do nothing (QA K2-7)
        if ZeD.ItemCard.drainableUse(item) then
            -- (KISS #29) pills read the game's own words, Take Pills; a smoke keeps Use. Same USE action either way.
            local okS, smoke = pcall(function() return item:hasTag(ItemTag.SMOKABLE) end)
            local word = (okS and not smoke) and getText("ContextMenu_Take_pills") or VT("USE")
            primary = {id = "USE", label = word, primary = true}
        end
    elseif cat == "Fluid" then
        -- DRINK: so bottles and canteens have a card verb at all; only where the game offers it (QA K1-2)
        local ok, off = ZeD.ItemCard.canDrink(item, playerObj)
        if ok then
            primary = {id = "DRINK", label = VT("DRINK"), primary = true}
            if off then primary.disabled, primary.offHelp = true, getText(off) end
        end
    elseif safeGet(item, "isCanBandage") == true then
        -- (KISS #29) a bandage's card bandages the worst wound, the game's Bandage (ItemCard's BANDAGE)
        primary = {id = "BANDAGE", label = VT("BANDAGE"), primary = true}
    elseif cat == "Container" then
        -- WEAR: so a backpack can be put on from its card
        local loc = safeGet(item, "canBeEquipped")
        if (loc and loc ~= "") or safeGet(item, "getBodyLocation") then primary = {id = "WEAR", label = VT("WEAR"), primary = true} end
    else
        primary = nil
    end

    local verbs = {}
    if primary then verbs[#verbs + 1] = primary end
    -- OFF HAND: equips the second hand, which otherwise only the context menu could
    if cat == "Weapon" or cat == "Firearm" then verbs[#verbs + 1] = {id = "OFF HAND", label = VT("OFF HAND"), primary = false} end
    if ctx == "container" or ctx == "ground" then
        table.insert(verbs, 1, {id = "TAKE", label = VT("TAKE"), primary = (primary == nil)})
    elseif ctx == "inventory" then
        verbs[#verbs + 1] = dropVerb(playerObj)
    end
    verbs[#verbs + 1] = more
    return verbs
end

-- ---------------------------------------------------------------------------
-- Maintenance verb cluster (verb-strip) - item-type-specific maintenance
-- actions. Empty array = strip skips render entirely (books).
-- Returns array of {label, glyph?, key?}. `key` is the dispatch tag the
-- click router uses.
-- ---------------------------------------------------------------------------
-- cat: the item's kind when the caller has it (the card's model holds it; c10-S2, Dec 22 2026), else read here.
local function maintenanceVerbsForItem(item, cat)
    if not item then return {} end
    cat = cat or categoryOf(item)
    -- (Every verb here does what it says. WASH washes, shown when the
    -- garment is dirty or bloody; SHARPEN sharpens, shown on a blade that
    -- isn't sharp. There is no CLEAN or COOK, as vanilla has no such
    -- action on the item: cooking happens on a heat source, and the card's
    -- progress band shows it.)
    if cat == "Clothing" then
        local verbs = {}
        local dirty = (safeGet(item, "getDirtiness") or 0) > 0 or (safeGet(item, "getBloodLevel") or 0) > 0
        local VT = ZeD.ItemCard.verbText
        if dirty then verbs[#verbs + 1] = {label = VT("WASH"), glyph = "~", key = "wash"} end
        verbs[#verbs + 1] = {label = VT("REPAIR"), glyph = "+", key = "repair_all"}
        verbs[#verbs + 1] = {label = VT("PAD"),    glyph = "#", key = "pad_all"}
        return verbs
    elseif cat == "Weapon" then
        local verbs = {{label = ZeD.ItemCard.verbText("REPAIR"), glyph = "+", key = "repair"}}
        if safeGet(item, "hasSharpness") and (safeGet(item, "getSharpness") or 1) < 1 then
            verbs[#verbs + 1] = {label = ZeD.ItemCard.verbText("SHARPEN"), glyph = "/", key = "sharpen"}
        end
        return verbs
    elseif cat == "Firearm" then
        return {{label = ZeD.ItemCard.verbText("REPAIR"), glyph = "+", key = "repair"}}
    end
    -- Food, Literature, Container, Drainable, Key, Light, Fluid → no maintenance verbs
    return {}
end

-- ---------------------------------------------------------------------------
-- TOP STATS: the grid (480w) / list (220w) beside the item's picture.
-- D4 (the director, Nov 12 2026): the top block keeps Kind and Weight only;
-- every other fact shows once, below, in the item's facts panel
-- (ItemFactsPanel.lua: the fabric, condition, cooked, fresh, rounds loaded,
-- pages read, capacity and what is left are there). Each entry:
-- {label, value, valueClass?, dotColor?, mirrorKey?}; a facts row's mirrorKey
-- ("cooked" | "progress" | "condition") is what the state mirror recolors.
-- playerNum: whose card it is (kept for the callers; the two rows don't need it).
-- ---------------------------------------------------------------------------
local function topStatsForItem(item, playerNum)
    if not item then return {} end
    local cat = categoryOf(item)
    local rows = {}

    -- Universal: KIND + WEIGHT. The kind in the game's own words, as the inventory's Category column has it
    -- (IGUI_ItemCat_<key>: "Gardening / Weapon", never the script's "GardeningWeapon")
    do
        local subtype = safeGet(item, "getDisplayCategory")
        if not subtype or subtype == "" then subtype = cat end
        local IR = ZeD.InventoryRenderer
        rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Card_Kind"),
                           value = (IR and IR.catLabel) and IR.catLabel(subtype) or tostring(subtype)}
        -- getUnequippedWeight as the lists, the picked line and the game's tooltip read it (a gun with its magazine
        -- and rounds, a bag with its contents); safeGet is a pcall, so the bare weight is the fallback (QA B8-1b)
        local wt = safeGet(item, "getUnequippedWeight") or safeGet(item, "getActualWeight") or safeGet(item, "getWeight") or 0
        rows[#rows + 1] = {label = ZeD.tr("UI_ZeD_Weight"), value = string.format("%.1f kg", wt)}
    end

    return rows
end

-- ---------------------------------------------------------------------------
-- B7: state mirror - apply ItemActionManager's active-action color to the
-- row whose mirrorKey matches (a top-stat row, or a facts row: D4 moved the
-- state rows into the facts panel). mirrorActiveStateOnRows returns the rows
-- to draw: `rows` itself when no row changes, else a new list where the
-- matching rows are copies (the card keeps `rows` in its model for a moment:
-- never written to). The facts rows take the color as they are drawn.
-- "cooking"   → COOKED row becomes warn (active) or bad (danger/burning)
-- "reading"   → PROGRESS row becomes warn-ish during read
-- "repairing" → CONDITION row becomes warn-ish during repair
-- ---------------------------------------------------------------------------
-- the mirror key of the item's running action ("cooked" | "progress" | "condition"), and whether it is dangerous
local function activeMirror(item)
    local mgr = ZeD.ItemActionManager
    if not mgr or not item then return nil end
    local action = mgr.getActiveAction(item)
    if not action then return nil end
    local kind   = action.kind  or action.label  -- accept either field
    local mirror
    if kind and kind:lower():find("cook")    then mirror = "cooked"    end
    if kind and kind:lower():find("read")    then mirror = "progress"  end
    if kind and kind:lower():find("repair")  then mirror = "condition" end
    return mirror, action.mode == "danger"
end

local function mirrorActiveStateOnRows(item, rows)
    if not rows then return rows end
    local mirror, danger = activeMirror(item)
    if not mirror then return rows end
    local out = nil
    for i, r in ipairs(rows) do
        if r.mirrorKey == mirror then
            if not out then
                out = {}
                for j = 1, #rows do out[j] = rows[j] end
            end
            local c = {}
            for k, v in pairs(r) do c[k] = v end
            c.valueClass = danger and "bad" or "warn"
            c.dotColor   = nil
            out[i] = c
        end
    end
    return out or rows
end

-- The facts panel's groups, a thin rule between them, at (x, cy); returns the y under them. A row whose mirrorKey
-- is the running action's takes its color (above). noZoneCond: the garment's zones heading already shows its overall
-- condition, so the facts' own Condition row (zoneCond) is left out: each fact once (D4).
local function drawFactsGroups(card, item, x, cy, w, panel, compact, noZoneCond)
    local M, T = ZeD.Molecules, ZeD.T
    local mirror, danger = activeMirror(item)
    local drawn = 0
    for _, group in ipairs(panel.groups or {}) do
        local any = false
        for _, row in ipairs(group.rows or {}) do
            if not (noZoneCond and row.zoneCond) then
                if not any then
                    any = true
                    drawn = drawn + 1
                    if drawn > 1 then
                        cy = cy + (M.drawFactsRuleThin and M.drawFactsRuleThin(card, x, cy, w) or 0) + T.px(2)
                    end
                end
                local lbl = row.label
                if compact and lbl and row.short then
                    lbl = row.short
                end
                local vc = row.valueClass
                if mirror and row.mirrorKey == mirror then vc = danger and "bad" or "warn" end
                if row.wrap and M.drawFactsRow then
                    -- a long text (another mod's, ItemFactsPanel.addSource): its lines, flush left
                    local room = w - (row.isSub and T.px(14) or 0)
                    for _, line in ipairs(ZeD.Atoms.wrapText(lbl, T.fontF2, math.max(1, room - T.px(8)))) do
                        cy = cy + M.drawFactsRow(card, x, cy, w, line, "", nil, true, nil, not row.isSub)
                    end
                else
                    cy = cy + (M.drawFactsRow and
                        M.drawFactsRow(card, x, cy, w,
                            lbl, row.value, vc, row.isSub, row.needsProbe) or 0)
                end
            end
        end
    end
    return cy
end

-- ---------------------------------------------------------------------------
-- THE CARD'S MODEL
-- What the card says about its item (the marks, the header verbs, the top
-- stats, the facts panel, the kind) is costly to build: dozens of pcalls,
-- translations and tables. Building it every frame would cost that a frame while a card shows. The card keeps
-- them for MODEL_MS, and builds them again at once when anything they show
-- changes: another item, player or source (worn or held, in the inventory, in
-- a container, on the ground), the item moving container, its condition, the
-- favorite mark, its uses, fluid (and a fluid container sealed or opened) or rounds, a bite eaten, food cooked, burnt or gone off, the
-- pages read, a bag's contents, an action starting
-- or ending (ItemActionManager.gen), a mark set (ActionStrip.gen), an add-on's
-- value (ZeD.ItemCard.addGen: Loadouts' lists changed or its switch), a mod's facts panel registered
-- (ItemFactsPanel.gen), the language or the test language, the theme or the
-- text size (a new ZeD.T); setItem and the fold toggles drop it (ItemCard.lua,
-- self._model = nil). What must move every frame is drawn live: the
-- progress band, the name, the zones, the care verbs, "Used to make" (its own
-- second), the hover and the focus. The kept tables are never written to: the
-- draw puts help and focus on the verbs each frame (the same words each time),
-- and the active action's colors go on copies of the rows (above).
-- ---------------------------------------------------------------------------
local MODEL_MS = 250

-- The cheap readings that say the model is out of date (into `out`, 1..n):
-- each is one getter, against the dozens a build takes.
local function liveProbe(item, m, out)
    out[1] = safeGet(item, "getContainer")
    out[2] = safeGet(item, "getCondition")
    out[3] = safeGet(item, "isFavorite")   -- the favorite mark, toggled from the card or the list
    local n = 3
    if m.pFood then
        -- a bite eaten, and the cooked / burnt / fresh / rotten rows (cooking, ageing)
        out[n + 1] = safeGet(item, "getHungerChange")
        out[n + 2] = safeGet(item, "isCooked")
        out[n + 3] = safeGet(item, "isBurnt")
        out[n + 4] = safeGet(item, "isRotten")
        out[n + 5] = safeGet(item, "isFresh")
        n = n + 5
    end
    if m.pUses then n = n + 1; out[n] = safeGet(item, "getCurrentUsesFloat") or safeGet(item, "getUsedDelta") end
    if m.pFluid then
        local fc = (ZeD.ItemMeter and ZeD.ItemMeter.fluidOf(item)) or safeGet(item, "getFluidContainer")
        n = n + 1; out[n] = fc and safeGet(fc, "getAmount")
        -- sealed or opened (InventoryItem.isSealed; read only for a fluid container)
        n = n + 1; out[n] = safeGet(item, "isSealed")
    end
    if m.pAmmo then n = n + 1; out[n] = safeGet(item, "getCurrentAmmoCount") end
    if m.pRead then
        -- (the card's own character: m.pn; with none, the game's player 1 as before)
        local p = (m.pn and getSpecificPlayer and getSpecificPlayer(m.pn)) or (getPlayer and getPlayer())
        n = n + 1; out[n] = p and m.ft and safeGet(p, "getAlreadyReadPages", m.ft)
        n = n + 1; out[n] = safeGet(item, "getAlreadyReadPages")
    end
    if m.pInv then
        local inv = safeGet(item, "getInventory")
        local its = inv and safeGet(inv, "getItems")
        n = n + 1; out[n] = inv and safeGet(inv, "getContentsWeight")
        n = n + 1; out[n] = its and safeGet(its, "size")
    end
    return n
end

-- the generations kept outside the card that the model hangs on (nil when a module is not loaded)
local function gens()
    local IAM, AS, FP, IC = ZeD.ItemActionManager, ZeD.ActionStrip, ZeD.ItemFactsPanel, ZeD.ItemCard
    -- (the add-ons' values, ZeD.ItemCard.addGen: one number that moves when any of them changes)
    local addonGen = IC and IC.genKey and IC.genKey() or 0
    local testOn = false
    if ZeD.trTestOn then
        local ok, v = pcall(ZeD.trTestOn)
        testOn = ok and v and true or false
    end
    return IAM and IAM.gen, AS and AS.gen, FP and FP.gen, addonGen, false,
        ZeD.T, ZeD._trGen, testOn
end

local function buildModel(card, item, ctx, playerNum, now, g1, g2, g3, g4, g5, g6, g7, g8)
    local m = {
        item = item, ctx = ctx, pn = playerNum, at = now,
        g1 = g1, g2 = g2, g3 = g3, g4 = g4, g5 = g5, g6 = g6, g7 = g7, g8 = g8,
    }
    -- a berry or mushroom named as the game's list names it, before the title reads getDisplayName (ZeD_HerbalName.lua;
    -- QA K3, Nov 25 2026)
    if ZeD.herbalName then pcall(ZeD.herbalName, item, getSpecificPlayer(playerNum or 0)) end
    m.cat    = categoryOf(item)
    m.marks  = readMarks(item, playerNum)
    m.verbs  = headerVerbsForContext(ctx, item, getSpecificPlayer(playerNum or 0))
    m.stats  = topStatsForItem(item, playerNum)
    m.facts  = ZeD.ItemFactsPanel and ZeD.ItemFactsPanel.factsFor(item, playerNum) or nil
    local fk = m.facts and m.facts._key
    m.ft     = safeGet(item, "getFullType")
    m.pFood  = (m.cat == "Food" or fk == "nutrition") or nil
    m.pUses  = (m.cat == "Drainable" or fk == "uses") or nil
    m.pFluid = (m.cat == "Fluid") or nil
    m.pAmmo  = (m.cat == "Firearm") or nil
    m.pRead  = (m.cat == "Literature" or fk == "reading") or nil
    m.pInv   = (m.cat == "Container" or fk == "container") or nil
    m.live   = {}
    m.nLive  = liveProbe(item, m, m.live)
    card._model = m
    return m
end

local _probe = {}
--- The card's model of its item now: kept, or built again (see above).
function ZeD_ItemCard:_cardModel(item, ctx)
    local playerNum = self.playerNum
    local now = getTimestampMs and getTimestampMs() or nil
    local g1, g2, g3, g4, g5, g6, g7, g8 = gens()
    local m = self._model
    if now == nil or not m or m.item ~= item or m.ctx ~= ctx or m.pn ~= playerNum
        or now - m.at >= (ZeD.Refresh and ZeD.Refresh.ms(MODEL_MS) or MODEL_MS) or now < m.at
        or m.g1 ~= g1 or m.g2 ~= g2 or m.g3 ~= g3 or m.g4 ~= g4 or m.g5 ~= g5
        or m.g6 ~= g6 or m.g7 ~= g7 or m.g8 ~= g8 then
        return buildModel(self, item, ctx, playerNum, now or 0, g1, g2, g3, g4, g5, g6, g7, g8)
    end
    local n = liveProbe(item, m, _probe)
    local same = n == m.nLive
    if same then
        for i = 1, n do
            if _probe[i] ~= m.live[i] then same = false; break end
        end
    end
    for i = 1, n do _probe[i] = nil end
    if not same then
        return buildModel(self, item, ctx, playerNum, now, g1, g2, g3, g4, g5, g6, g7, g8)
    end
    return m
end

-- ---------------------------------------------------------------------------
-- Render helper: rebuild ZeD_ItemCard's per-frame hit rect tables to match
-- the gamepad ring API contract in ItemCard.lua.
--
-- `toggleRects[i]` for i in 1..3 → flag-strip chips in DEFS order: fav,
--    protect (=nocraft), unwanted (=dispose). Mapped from `markRects`.
-- `verbRects[i]` for i in 1..#maintenance → maintenance verb-strip buttons.
-- `_verbDefs[i]` mirrors maintenance verb keys (gamepad onActivate dispatch).
-- `_zoneDockRects[]` populated by the clothing body's zone-row loop.
-- `_foldHitRects[]` populated by disclosure paint helpers.
-- `_cancelRect` → the progress band's Cancel (the gamepad ring picks it up).
-- ---------------------------------------------------------------------------
local function stampGamepadFields(card, markRects, verbStripRects, verbList, cancelRect)
    -- toggleRects / verbRects are ABSOLUTE screen coords: the card's pointer
    -- poll (_pointer, run from render) tests them against getMouseX/Y, the
    -- gamepad ring converts them to drawer-local and
    -- the focus outline subtracts the card's absolute origin. The draw helpers
    -- stamp card-local rects, so lift them here - left local, the chips and
    -- verbs take no clicks and the pad can never reach the card.
    local ax, ay = card:getAbsoluteX(), card:getAbsoluteY()
    local function abs(r)
        if not (r and r.x) then return nil end
        return {x = ax + r.x, y = ay + r.y, w = r.w, h = r.h}
    end

    -- Flag-strip chips → toggleRects (gamepad: fav/nocraft/dispose toggles).
    -- Existing TOGGLE_DEFS order: fav (i=1), protect (i=2), unwanted (i=3).
    card.toggleRects = card.toggleRects or {}
    card.toggleRects[1] = markRects and abs(markRects.fav)
    card.toggleRects[2] = markRects and abs(markRects.nocraft)
    card.toggleRects[3] = markRects and abs(markRects.dispose)
    -- an add-on's marks (not toggles: each its own activate; ZeD.ItemCard.addMark), by id
    local mr = nil
    for _, def in ipairs(ZeD.ItemCard and ZeD.ItemCard._marks and ZeD.ItemCard._marks.list or {}) do
        local r = markRects and markRects[def.id]
        if r and r.x then
            mr = mr or {}
            mr[def.id] = abs(r)
        end
    end
    card._markRects = mr

    -- Maintenance verb strip → verbRects + _verbDefs (gamepad: A activates).
    card.verbRects = {}
    for i, r in ipairs(verbStripRects or {}) do card.verbRects[i] = abs(r) end
    card._verbDefs = {}
    for i, v in ipairs(verbList or {}) do
        card._verbDefs[i] = {
            key      = v.key,
            iconKey  = v.glyph,            -- legacy field name; not a texture anymore
            active   = true,                -- enablement check happens at dispatch time
            tip      = v.label,
            label    = v.label,
        }
    end

    -- Progress band cancel button. Absolute coords for the pointer poll's hit test
    -- (matches _foldHitRects / _zoneDockRects convention). cancelRect is
    -- panel-local from drawProgressBand's outRect; absolutize here.
    card._cancelRect = abs(cancelRect)
end

-- ---------------------------------------------------------------------------
-- BODY: clothing - 480w grid + zones + DefenseFacts always-expanded;
--                  220w list + zones + DefenseFacts behind a disclosure.
-- ---------------------------------------------------------------------------
local function renderClothingBody(card, item, x, y, w, compact, scrollOff, contentClipBot, model)
    local T  = ZeD.T
    local M  = ZeD.Molecules
    local tm = ZeD.TM
    -- Section gap scales with font so the gap between top-stats / zones /
    -- facts breathes proportionally at larger text sizes.
    local f4H = T.fontF4H or tm:getFontHeight(T.fontF4)
    local sectionGap = math.max(compact and T.px(14) or T.px(16), math.floor(f4H * 1.0))

    local cy = y

    -- Top stats (icon + 2-col grid at 480w; single-col list at 220w)
    local rows = mirrorActiveStateOnRows(item, model.stats)
    if compact then
        cy = cy + M.drawTopStatsList(card, x, cy, w, rows)
    else
        local tex = safeGet(item, "getTexture")
        cy = cy + M.drawTopStatsGrid(card, x, cy, w, tex, rows)
    end
    cy = cy + sectionGap

    -- Zones disclosure + zone list.
    -- 220w: _drawZoneRow220's single rows (NAME|BAR|PCT|DOCK), grouped by anatomy.
    -- 480w: _drawZoneRow480's five columns (NAME|PCT|BAR|FLAG|DOCK), same grouping.
    -- (read with the card's model, every 250 ms or when the item changes, not every frame: each zone's
    -- holes, patches and repair walk the garment. punch 292. The model is new at each rebuild, so these
    -- go with it.)
    local zones = model and model.item == item and model.zones
    if not zones then
        zones = ZeD.ItemDetail and ZeD.ItemDetail.buildConfigs
                and ZeD.ItemDetail.buildConfigs(item) or {}
        if model and model.item == item then model.zones = zones end
    end
    if #zones > 0 then
        local discKey = "clothing_zones"
        local expanded = (card._foldStates and card._foldStates[discKey]) ~= false
        -- (QA's visual noise audit 34, Nov 20 2026: a jacket read "Zones 60%", a bar, then Upper, Lower and Back each
        -- with a bar and "60%", one number five times. Where every zone is at the garment's own figure and none has
        -- anything to do or show, the fold starts shut, under a key of its own, so opening it is kept apart from the
        -- usual Zones fold; and shut, the header gives the figure alone, no bar.)
        local uniform = true
        do
            local cm = safeGet(item, "getConditionMax") or 1
            local all = math.floor(math.max(0, math.min(1, (safeGet(item, "getCondition") or cm) / math.max(1, cm))) * 100)
            -- (a zone with a press of its own, a repair or a patch to take off, keeps the fold open: the controller
            -- reaches the zones' buttons only while they show)
            local flag1 = zones[1].dock and zones[1].dock.flag or "-"
            for _, zc in ipairs(zones) do
                if zc.action or zc.soiled or ((zc.dock and zc.dock.flag) or "-") ~= flag1
                   or math.abs((zc.pct or 100) - all) > 1 then
                    uniform = false
                    break
                end
            end
        end
        if uniform then
            discKey = "clothing_zones_uniform"
            expanded = (card._foldStates and card._foldStates[discKey]) == true
        end

        -- Padding tokens scale with font height. Generous breathing is the
        -- house rule (6-10px at the small font; 2px reads as nothing, 4px as
        -- barely anything), and larger text-size presets get proportional
        -- room instead of clipping. Each padding value floors at the
        -- small-font baseline + scales upward as fontH grows.
        local tm     = ZeD.TM
        local font   = T.fontF1
        local fontH  = T.fontF1H or tm:getFontHeight(font)
        local function scalePad(base) return math.max(T.px(base), math.floor(fontH * 0.6)) end  -- base is in design units
        local hdrH   = math.max(fontH + T.px(10), T.px(24))            -- ZONES disclosure
        local groupHdrH = math.max(fontH + T.px(8), T.px(20))          -- TORSO/UPPER ARM/...
        local groupPadAbove = scalePad(10)                 -- pad above each group (after first)
        local rowGap = scalePad(5)                         -- breathe between zone rows
        local segH   = math.max(math.floor(fontH * 0.8), T.px(12))
        local padAfterSegBar              = scalePad(12)
        local padAfterSoilRow             = scalePad(8)
        local padAfterDisclosureBeforeSegBar = scalePad(8)

        -- Overall garment condition for the disclosure summary text
        local condMax = safeGet(item, "getConditionMax") or 1
        local cond    = safeGet(item, "getCondition") or condMax
        local condR   = math.max(0, math.min(1, cond / math.max(1, condMax)))
        local condPctStr = string.format("%d%%", math.floor(condR * 100 + 0.5))
        local condColor  = ratioColor(condR)

        -- Resolve item-level soil up front - used inline in the 480w
        -- disclosure header AND in the 220w soil-row-below path.
        local soil = nil
        if model and model.item == item and model.soil ~= nil then
            soil = model.soil or nil   -- (kept with the model, as the zones are: false is "none")
        elseif ZeD.ItemDetail and ZeD.ItemDetail.buildItemSoil then
            soil = ZeD.ItemDetail.buildItemSoil(item)
            if model and model.item == item then model.soil = soil or false end
        end

        -- Disclosure header.
        -- 220w: chevron + ZONES label + overall %, with seg-bar + soil row
        --       drawn beneath when expanded.
        -- 480w: chevron + ZONES + seg-bar (inline middle) + % + DIRTY/WET
        --       chips (right) all on one row; the expanded body then
        --       skips the duplicate seg-bar + soil row below.
        do
            -- the disclosure: the pointer's hover wash and its help, then the triangle and the label
            local textY  = cy + math.floor((hdrH - fontH) / 2)
            if ZeD.Atoms.mouseIn(card, x, cy, w, hdrH) then
                local hv = T.hover
                card:drawRect(x, cy, w, hdrH, hv.a, hv.r, hv.g, hv.b)
                ZeD.Help.set(card, ZeD.tr(expanded and "UI_ZeD_Inv_CatFoldHelp" or "UI_ZeD_Inv_CatOpenHelp"))
            end
            local tri = math.min(T.px(8), hdrH - T.px(4))
            local triC = T.textDim
            if expanded then ZeD.Atoms.drawTriangleDown(card, x, cy + math.floor((hdrH - tri) / 2), tri, triC)
            else ZeD.Atoms.drawTriangleRight(card, x, cy + math.floor((hdrH - tri) / 2), tri, triC) end
            local labelC = T.textHead
            local zonesTxt = ZeD.textCase(ZeD.tr("UI_ZeD_Card_Zones"))
            card:drawText(zonesTxt, x + T.px(14), textY,
                labelC.r, labelC.g, labelC.b, labelC.a or 1, font)
            local labelEndX = x + T.px(14) + tm:MeasureStringX(font, zonesTxt) + T.px(8)
            local sq = T.px(6)

            if compact then
                -- Right-aligned overall %: plain text after its status square
                local sumW = tm:MeasureStringX(font, condPctStr)
                local tc = T.text
                card:drawText(condPctStr, x + w - sumW, textY, tc.r, tc.g, tc.b, tc.a or 1, font)
                ZeD.Atoms.drawStatusDot(card, x + w - sumW - T.px(4) - sq, textY + math.floor((fontH - sq) / 2), condColor, sq)
            else
                -- Inline composition: [triangle+label][seg-bar fills][%][Dirty][Wet]
                -- The soil as tags (the library's: a square mark in the soil's
                -- color and the word, no box), right side first, measured as
                -- drawTag draws them (tagW) so the last ends at the card's edge,
                -- then % left of them, the seg-bar fills the rest.
                local chipGap   = T.px(6)
                local chips = {}
                if soil and soil.dirt then
                    chips[#chips + 1] = {label = ZeD.tr("Tooltip_clothing_dirty"), color = T.soiledDirt or T.warning}
                end
                if soil and soil.wet then
                    chips[#chips + 1] = {label = ZeD.tr("UI_ZeD_Card_WetPct", tostring(soil.wet) .. "%"),
                                         color = T.soiledWet or T.info}
                end

                -- Compute right-anchored cursor walking left
                local chipH = T.px(16)
                local rightCursor = x + w
                local chipRects = {}
                for i = #chips, 1, -1 do
                    local c = chips[i]
                    local cw = ZeD.Atoms.tagW(c.label, true)
                    rightCursor = rightCursor - cw
                    chipRects[i] = {x = rightCursor, w = cw, y = cy + math.floor((hdrH - chipH) / 2), h = chipH}
                    if i > 1 then rightCursor = rightCursor - chipGap end
                end
                if #chips > 0 then rightCursor = rightCursor - chipGap end

                -- Overall % (right-aligned, left of the tags): plain text after its status square
                local sumW = tm:MeasureStringX(font, condPctStr)
                local sumX = rightCursor - sumW
                local tc = T.text
                card:drawText(condPctStr, sumX, textY, tc.r, tc.g, tc.b, tc.a or 1, font)
                ZeD.Atoms.drawStatusDot(card, sumX - T.px(4) - sq, textY + math.floor((fontH - sq) / 2), condColor, sq)
                local sumLeftEdge = sumX - T.px(4) - sq - T.px(8)

                -- Seg-bar fills middle (between label end and % left edge); none over zones that all read the same
                local barX = labelEndX
                local barW = sumLeftEdge - barX
                if barW > T.px(20) and not uniform then
                    local barH = math.max(math.floor(fontH * 0.7), T.px(10))
                    local barY = cy + math.floor((hdrH - barH) / 2)
                    _drawZoneSegBar(card, barX, barY, barW, barH, zones)
                end

                -- Draw the tags (after seg-bar so they layer cleanly)
                for i, c in ipairs(chips) do
                    local r = chipRects[i]
                    M.drawTag(card, r.x, r.y, c.label, c.color)
                end
            end
        end
        -- Hit rect for fold toggle. The card's pointer poll compares against
        -- ABSOLUTE mouse coords, so stamp absolute (add panel offsets).
        do
            local ax = card:getAbsoluteX()
            local ay = card:getAbsoluteY()
            card._foldHitRects[#card._foldHitRects + 1] = {
                x = ax + x, y = ay + cy, w = w, h = hdrH, key = discKey,
            }
        end
        cy = cy + hdrH

        if expanded then
            -- 220w: seg-bar + soil row below the disclosure (not inline).
            -- 480w: skip - already composed inline in the disclosure header.
            if compact then
                cy = cy + padAfterDisclosureBeforeSegBar
                if not uniform then
                    _drawZoneSegBar(card, x, cy, w, segH, zones)
                    cy = cy + segH + padAfterSegBar
                end

                if soil and ZeD.ItemDetail and ZeD.ItemDetail.drawSoilRow then
                    cy = cy + ZeD.ItemDetail.drawSoilRow(card, x, cy, w, soil)
                    cy = cy + padAfterSoilRow
                end
            end

            -- Per-zone rows w/ anatomical group headers. Both widths use the
            -- same grouping; 220w → _drawZoneRow220 (NAME/BAR/PCT/DOCK),
            -- 480w → _drawZoneRow480 (NAME/PCT/BAR/FLAG/DOCK).
            -- 480w flag column sized to the widest actual flag text in this
            -- item's zones - pristine-only clothing gets a collapsed column,
            -- bars expand to fill. Patched/torn items get the wider column.
            card._zoneDockRects = {}
            local maxFlagW = 0
            if not compact then
                local probeFont = T.fontF1
                local minDashW = tm:MeasureStringX(probeFont, "-") + T.px(4)
                for _, zCfg in ipairs(zones) do
                    local flagStr = "-"
                    if zCfg.dock and zCfg.dock.flag then
                        flagStr = zCfg.dock.flag
                        if flagStr == "TORN"          then flagStr = ZeD.tr("UI_ZeD_Card_FlagTorn")
                        elseif flagStr == "WORN"      then flagStr = ZeD.tr("UI_ZeD_Card_FlagWorn")
                        elseif flagStr == "Leather"   then flagStr = ZeD.tr("UI_ZeD_Card_FlagLeather")
                        elseif flagStr == "Denim"     then flagStr = ZeD.tr("UI_ZeD_Card_FlagDenim")
                        elseif flagStr == "Fabric"
                            or flagStr == "Ripped Sheets" then flagStr = ZeD.tr("UI_ZeD_Card_FlagFabric")
                        end
                    end
                    -- (a flag's word is drawn in sentence case after its 6u mark and 4u gap)
                    local fW = tm:MeasureStringX(probeFont, ZeD.textCase(flagStr)) + T.px(4)
                        + ((flagStr ~= "-") and T.px(10) or 0)
                    if fW > maxFlagW then maxFlagW = fW end
                end
                maxFlagW = math.max(maxFlagW, minDashW)
            end
            local prevGroup = nil
            for i, zCfg in ipairs(zones) do
                local gMap      = ZONE_GROUP_MAP[zCfg.name or ""]
                local groupName = gMap and gMap[1] or "UI_ZeD_Card_ZoneOther"
                local shortName = gMap and ZeD.tr(gMap[2]) or zCfg.name

                if groupName ~= prevGroup then
                    if prevGroup ~= nil then cy = cy + groupPadAbove end
                    -- the group's word, as a category row's: F1, sentence case, toneLo
                    local hdrTY = cy + math.floor((groupHdrH - fontH) / 2)
                    local hdrC  = T.toneLo or T.textDim
                    card:drawText(ZeD.textCase(ZeD.tr(groupName)), x, hdrTY,
                        hdrC.r, hdrC.g, hdrC.b, hdrC.a or 1, font)
                    cy = cy + groupHdrH
                    prevGroup = groupName
                end

                local zRow = {
                    name   = shortName,
                    pct    = zCfg.pct,
                    bar    = zCfg.bar,
                    dock   = zCfg.dock,
                    soiled = zCfg.soiled,
                    action = zCfg.action,
                    focus  = card.focusFor and card:focusFor("dock_" .. i) or nil,
                }
                local rowH, outDockRect
                if compact then
                    rowH, outDockRect = _drawZoneRow220(card, x, cy, w, zRow)
                else
                    rowH, outDockRect = _drawZoneRow480(card, x, cy, w, zRow, maxFlagW)
                end
                if outDockRect and zCfg.action then
                    -- Stamp absolute coords (the pointer poll compares vs absolute mouse).
                    local ax, ay = card:getAbsoluteX(), card:getAbsoluteY()
                    card._zoneDockRects[#card._zoneDockRects + 1] = {
                        x = ax + outDockRect.x, y = ay + outDockRect.y,
                        w = outDockRect.w, h = outDockRect.h,
                        zoneIdx = i, zone = zCfg,
                        id = "dock_" .. i,
                    }
                end
                cy = cy + rowH + rowGap
            end
        end
        cy = cy + sectionGap
    end

    -- Defense Facts panel via registry. At 220w it's behind a disclosure
    -- (zones competing for vertical); at 480w always-expanded.
    local panel = model.facts
    if panel then
        local discKey = "facts_defense"
        local hasDisc = compact and panel.hasDisclosure
        local expanded = hasDisc and ((card._foldStates and card._foldStates[discKey]) ~= false) or (not hasDisc)
        if hasDisc then
            local hdrH = T.px(18)
            local font = T.fontF2
            local labelH = T.fontF2H or ZeD.TM:MeasureStringY(font, "X")
            local textY = cy + math.floor((hdrH - labelH) / 2)
            if ZeD.Atoms.mouseIn(card, x, cy, w, hdrH) then
                local hv = T.hover
                card:drawRect(x, cy, w, hdrH, hv.a, hv.r, hv.g, hv.b)
                ZeD.Help.set(card, ZeD.tr(expanded and "UI_ZeD_Inv_CatFoldHelp" or "UI_ZeD_Inv_CatOpenHelp"))
            end
            local tri = T.px(8)
            if expanded then ZeD.Atoms.drawTriangleDown(card, x, cy + math.floor((hdrH - tri) / 2), tri, T.textDim)
            else ZeD.Atoms.drawTriangleRight(card, x, cy + math.floor((hdrH - tri) / 2), tri, T.textDim) end
            card:drawText(panel.title or ZeD.tr("UI_ZeD_Card_Facts"), x + T.px(12), textY, T.text.r, T.text.g, T.text.b, T.text.a, font)
            -- Absolute coords for fold hit (the pointer poll compares vs absolute mouse)
            local ax, ay = card:getAbsoluteX(), card:getAbsoluteY()
            card._foldHitRects[#card._foldHitRects + 1] = {
                x = ax + x, y = ay + cy, w = w, h = hdrH, key = discKey,
            }
            cy = cy + hdrH + T.px(2)
        end
        if expanded then
            -- Skip drawFactsTitle when the disclosure header already shows
            -- the panel title (avoids duplicate "Defense Facts" at 220w).
            if not hasDisc then
                cy = cy + (M.drawFactsTitle and M.drawFactsTitle(card, x, cy, w, panel.title or ZeD.tr("UI_ZeD_Card_Facts"), compact) or 0)
            end
            cy = cy + (M.drawFactsRuleThick and M.drawFactsRuleThick(card, x, cy, w) or 0) + T.px(2)
            cy = drawFactsGroups(card, item, x, cy, w, panel, compact, #zones > 0)
        end
    end

    return cy - y
end

-- ---------------------------------------------------------------------------
-- BODY: generic (food / weapon / book / container / drainable / etc.)
-- Always-expanded Facts panel; no zone list.
-- ---------------------------------------------------------------------------
local function renderGenericBody(card, item, x, y, w, compact, scrollOff, contentClipBot, model)
    local T  = ZeD.T
    local M  = ZeD.Molecules
    local tm = ZeD.TM
    local f4H = T.fontF4H or tm:getFontHeight(T.fontF4)
    local sectionGap = math.max(compact and T.px(14) or T.px(16), math.floor(f4H * 1.0))

    local cy = y

    -- Top stats
    local rows = mirrorActiveStateOnRows(item, model.stats)
    if compact then
        cy = cy + M.drawTopStatsList(card, x, cy, w, rows)
    else
        local tex = safeGet(item, "getTexture")
        cy = cy + M.drawTopStatsGrid(card, x, cy, w, tex, rows)
    end
    cy = cy + sectionGap

    -- Facts panel via registry
    local panel = model.facts
    if panel then
        cy = cy + (M.drawFactsTitle and M.drawFactsTitle(card, x, cy, w, panel.title or ZeD.tr("UI_ZeD_Card_Facts"), compact) or 0)
        cy = cy + (M.drawFactsRuleThick and M.drawFactsRuleThick(card, x, cy, w) or 0) + T.px(2)
        cy = drawFactsGroups(card, item, x, cy, w, panel, compact, false)
    end

    return cy - y
end

-- ---------------------------------------------------------------------------
-- The narrow card's header verbs: its main verb and MORE (everything else is in MORE's menu), with Grab before
-- them when the thing is in the world's container (Nov 14 2026, punch list 227, the design lead: "the top two
-- options ... up there for controller"; Grab is not one of the two). When the three would not fit
-- beside the close key (drawCardBackBar's compact sizes), Grab stays and the main verb goes into More instead: the
-- thing is not his yet, so Grab is the button he needs (loot KISS call 4, the director, Nov 24 2026).
-- ---------------------------------------------------------------------------
local function compactVerbs(verbs, w)
    local primary
    for _, v in ipairs(verbs) do
        if v.primary then primary = v; break end
    end
    local moreV = verbs[#verbs].isMore and verbs[#verbs] or nil
    local out = primary and {primary} or {verbs[1]}
    if moreV and out[1] ~= moreV then out[#out + 1] = moreV end
    local grab = verbs[1].id == "TAKE" and verbs[1] ~= out[1] and verbs[1] or nil
    if grab then
        local T = ZeD.T
        local gap, pad = T.px(4), T.px(8)
        local room = w - T.px(4) * 2 - (T.buttonH - T.px(4)) - gap
        local need = 0
        for _, v in ipairs({ grab, out[1], out[2] }) do
            need = need + ZeD.TM:MeasureStringX(T.fontF3, ZeD.btnCase(v.label or "")) + pad * 2 + gap
        end
        if need <= room then
            table.insert(out, 1, grab)
        else
            -- no room for all three: Grab and More stay, and the main verb goes into More (its menu is the item's
            -- whole context menu, which holds it) (loot KISS call 4, the director, Nov 24 2026)
            out = moreV and { grab, moreV } or { grab }
        end
    end
    -- the hand buttons on an equipped weapon's card stay where the row has room for them, before More;
    -- else they are in More's menu as before (the director's call 8: Lite and the 220 card)
    local T = ZeD.T
    local gap, pad = T.px(4), T.px(8)
    local room = w - T.px(4) * 2 - (T.buttonH - T.px(4)) - gap
    local function used()
        local n = 0
        for _, v in ipairs(out) do n = n + ZeD.TM:MeasureStringX(T.fontF3, ZeD.btnCase(v.label or "")) + pad * 2 + gap end
        return n
    end
    for _, v in ipairs(verbs) do
        if v.keepCompact then
            local add = ZeD.TM:MeasureStringX(T.fontF3, ZeD.btnCase(v.label or "")) + pad * 2 + gap
            if used() + add <= room then
                local at = (out[#out] == moreV) and #out or (#out + 1)
                table.insert(out, at, v)
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- The help line's words for a card verb (by its id; the label is its button word)
-- ---------------------------------------------------------------------------
local VERB_HELP = {
    EQUIP = "UI_ZeD_Card_HelpEquip", UNEQUIP = "UI_ZeD_Card_HelpUnequip", DROP = "UI_ZeD_Card_HelpDrop",
    TAKE = "UI_ZeD_Card_HelpTake", EAT = "UI_ZeD_Card_HelpEat", READ = "UI_ZeD_Card_HelpRead",
    USE = "UI_ZeD_Card_HelpUse", DRINK = "UI_ZeD_Card_HelpDrink", WEAR = "UI_ZeD_Card_HelpWear",
    BANDAGE = "UI_ZeD_Card_HelpBandage", ["OFF HAND"] = "UI_ZeD_Card_HelpOffHand", MORE = "UI_ZeD_Card_HelpMore",
    ["TWO HANDS"] = "UI_ZeD_Card_HelpTwoHands",
    wash = "UI_ZeD_Card_HelpWash", repair_all = "UI_ZeD_Card_HelpRepairHoles", pad_all = "UI_ZeD_Card_HelpPad",
    repair = "UI_ZeD_Card_HelpRepair", sharpen = "UI_ZeD_Card_HelpSharpen",
}
local function verbHelp(id, label, card)
    local k = VERB_HELP[id]
    if not k then return nil end
    -- (KISS #57) Repair names the fixer one click will spend: "Repair: repair it with Duct Tape"
    if id == "repair" and card and card.item and ZeD.ItemCard and ZeD.ItemCard.firstFixerName then
        -- (the fixer is found with the card's model, every 250 ms, not every frame: it searches the
        -- inventory. punch 292. false: none found.)
        local m = card._model
        local nm
        if m and m.item == card.item and m.fixerName ~= nil then
            nm = m.fixerName or nil
        else
            local okF, r = pcall(ZeD.ItemCard.firstFixerName, getSpecificPlayer(card.playerNum or 0), card.item)
            nm = okF and r or nil
            if m and m.item == card.item then m.fixerName = nm or false end
        end
        if nm then return ZeD.tr("UI_ZeD_Card_HelpRepairWith", ZeD.btnCase(label or ""), nm) end
    end
    return ZeD.tr(k, ZeD.btnCase(label or ""))
end

-- The care verbs (Wash, Repair, Pad, Sharpen) sorted by what the character can
-- do now (ZeD.Disclose.split over the card's verbAbility):
-- shown = in the band (in Show all, the ones it can't do yet greyed, each with
-- its NEEDS line), hidden = behind the folded row. One that makes no sense now
-- (Repair on a garment with no holes) is gone.
-- cat: the item's kind, from the card's model.
local function careVerbs(card, item, cat)
    local list = maintenanceVerbsForItem(item, cat)
    if #list == 0 or not ZeD.Disclose then return list, {} end
    for _, v in ipairs(list) do
        local a = card.verbAbility and card:verbAbility(v.key) or nil
        if a then v.canDo, v.sensible, v.needs, v.hint = a.canDo, a.sensible, a.needs, a.hint
        else v.canDo = true end
    end
    return ZeD.Disclose.split(list)
end

-- The care verbs' band at the card's foot (the library's band: surface 2, its
-- structure line on top, push buttons at the right); a verb the character
-- can't do yet is greyed (Show all) and still says why when pressed.
-- Returns the buttons' rects (card-local), in the verbs' order.
local _careSpec = { buttons = {} }
local function drawCareBand(card, y, w, verbs, progressActive)
    local btns = _careSpec.buttons
    for i = #btns, #verbs + 1, -1 do btns[i] = nil end
    for i, v in ipairs(verbs) do
        local b = btns[i] or {}
        btns[i] = b
        b.label, b.id = v.label, v.key
        b.disabled = (progressActive or v.canDo == false) and true or false
        b.focus = card.focusFor and card:focusFor("verb_" .. tostring(v.key)) or nil
        b.help = verbHelp(v.key, v.label, card)
    end
    local _, out = ZeD.Molecules.drawBand(card, 0, y, w, _careSpec)
    return out.buttons
end

-- After the card's body: the NEEDS line of each greyed care verb (Show all),
-- then the folded row of the ones the character can't do yet (Folded), with
-- its greyed verbs and their NEEDS lines while open (the library's
-- drawMoreRow). Stamps the row's and the verbs' absolute rects for the clicks
-- and the controller. Returns the height used.
local function drawCareNeeds(card, x, y, w, shown, hidden, cat)
    local M, T, DS = ZeD.Molecules, ZeD.T, ZeD.Disclose
    card._moreRowRect, card._moreVerbRects, card._moreVerbs = nil, nil, nil
    if not DS then return 0 end
    local h = 0
    for _, v in ipairs(shown) do
        if v.canDo == false then
            h = h + M.drawNeedsLine(card, x, y + h, w, DS.needsLine(v)) + T.px(4)
        end
    end
    if #hidden == 0 then return h end
    if h > 0 then h = h + T.px(4) end
    local key = "itemcard:" .. tostring(cat or categoryOf(card.item))
    card._moreKey = key
    for _, v in ipairs(hidden) do
        v.focus = card.focusFor and card:focusFor("more_" .. tostring(v.key)) or nil
        v.help = DS.needsLine(v)
    end
    local rh, rowRect, verbRects = M.drawMoreRow(card, x, y + h, w, hidden, key,
        { focus = card.focusFor and card:focusFor("more_row") or nil })
    local ax, ay = card:getAbsoluteX(), card:getAbsoluteY()
    if rowRect then card._moreRowRect = { x = ax + rowRect.x, y = ay + rowRect.y, w = rowRect.w, h = rowRect.h } end
    card._moreVerbs, card._moreVerbRects = hidden, {}
    for i, r in ipairs(verbRects or {}) do card._moreVerbRects[i] = { x = ax + r.x, y = ay + r.y, w = r.w, h = r.h } end
    return h + rh
end

-- What the character can make with the item: the game's own list of the recipes the item goes
-- into, as it would list them for the character (ZeD.RecipeIndex: its script item's getUsedInRecipes, the world's
-- See Not Known Recipes, each recipe's OnAddToMenu check), each Known or Unknown as the Craft tab's card says it,
-- known first. A press (or A) opens the recipe in the Craft or Build tab; past MAKES_MAX the last row opens the
-- Craft tab with the item in its search. Nothing when no recipe takes it. Its title is a section the controller's
-- Down scrolls to (getDisclosureYs), and only rows inside the body (viewTop..viewBot, card-local) are controller
-- stops: a row scrolled out of sight is never one. Returns the height.
local MAKES_MAX = 6
local MAKES_MS = 1000
local function drawMakes(card, item, x, y, w, compact, viewTop, viewBot)
    card._makeRects = {}
    card._makesSecY = nil
    local RI = ZeD.RecipeIndex
    if not RI then return 0 end
    local ft = safeGet(item, "getFullType")
    local si = safeGet(item, "getScriptItem")
    if not (ft and si) then return 0 end
    local p = getSpecificPlayer(card.playerNum or 0)
    local c = card._makesCache
    local t = getTimestampMs and getTimestampMs() or 0
    if not c or c.ft ~= ft or t >= c.at then
        local at = t + (ZeD.Refresh and ZeD.Refresh.ms(MAKES_MS) or MAKES_MS)
        -- (Dec 22 2026: a plank or nails go into hundreds of recipes, and the whole list was walked, asked for and
        -- sorted once a second in one frame. What it says hangs on what the character knows, RI.gen, and on the
        -- game's recipes, RI._recs: the beat asks only that, and the list is worked out when one of them changed.)
        local gen = RI.gen and RI.gen(p) or nil
        if c and gen and c.ft == ft and c.gen == gen and c.p == p and c.recs == RI._recs then
            c.at = at
        else
            local ok, rows, more = pcall(RI.forCard, p, si, MAKES_MAX)
            c = { ft = ft, at = at, rows = ok and rows or {}, more = ok and more or 0,
                  gen = ok and gen or nil, p = p, recs = RI._recs }
            card._makesCache = c
        end
    end
    if #c.rows == 0 then return 0 end
    local M, T = ZeD.Molecules, ZeD.T
    local gap = math.max(compact and T.px(14) or T.px(16), math.floor((T.fontF4H or ZeD.TM:getFontHeight(T.fontF4)) * 1.0))
    local cy = y + gap
    card._makesSecY = card:getAbsoluteY() + cy
    cy = cy + M.drawFactsTitle(card, x, cy, w, ZeD.tr("UI_ZeD_Card_MakesTitle"), compact)
    cy = cy + M.drawFactsRuleThick(card, x, cy, w) + T.px(2)
    local ax, ay = card:getAbsoluteX(), card:getAbsoluteY()
    local function row(i, label, value, cls, help, onPress)
        local id = "make_" .. i
        local h = M.drawFactsRow(card, x, cy, w, label, value, cls, true, nil, true)   -- (flush: no parent row above them)
        if ZeD.Atoms.mouseIn(card, x, cy, w, h) then
            local hv = T.hover
            card:drawRect(x, cy, w, h, hv.a, hv.r, hv.g, hv.b)
            ZeD.Help.set(card, help)
        end
        local f = card.focusFor and card:focusFor(id) or nil
        if f and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(card, x, cy, w, h, f) end
        card._makeRects[#card._makeRects + 1] = { x = ax + x, y = ay + cy, w = w, h = h, id = id, press = onPress,
            inView = ZeD.ItemCard.rowInView(cy, h, viewTop, viewBot) }
        cy = cy + h
    end
    for i, r in ipairs(c.rows) do
        local rec = r.rec
        row(i, rec.displayName, ZeD.tr(r.known and "UI_ZeD_Craft_BadgeKnown" or "UI_ZeD_Craft_BadgeUnknown"),
            r.known and "good" or "bad", ZeD.tr("UI_ZeD_Card_MakesHelp"),
            function() RI.open(getSpecificPlayer(card.playerNum or 0), rec) end)
    end
    if (c.more or 0) > 0 then
        row(#c.rows + 1, ZeD.tr("UI_ZeD_Card_MakesMore", c.more), "", nil, ZeD.tr("UI_ZeD_Card_MakesMoreHelp"),
            function() RI.openAll(getSpecificPlayer(card.playerNum or 0), ft) end)
    end
    return cy - y
end

-- ---------------------------------------------------------------------------
-- :renderBody(ctx) - the universal organism entry.
-- ---------------------------------------------------------------------------
function ZeD_ItemCard:renderBody(ctx)
    local T = ZeD.T
    if not self.item then return end
    local w = self:getWidth()
    if w < T.px(80) then return end

    local item     = self.item
    local sourceCx = (ctx and ctx.sourceContext) or self.sourceContext or "inventory"
    local model    = self:_cardModel(item, sourceCx)   -- (kept a moment: THE CARD'S MODEL)
    local marks    = (ctx and ctx.marks) or model.marks
    local compact  = select(1, widthPreset(w))
    local mgr      = ZeD.ItemActionManager
    local action   = mgr and mgr.getActiveAction(item) or nil
    local progressActive = action ~= nil

    local M  = ZeD.Molecules
    local T  = ZeD.T

    -- Reset per-frame hit rect tables before paint
    self._foldHitRects  = {}
    self._zoneDockRects = {}
    local backBarRects  = {back = nil, verbs = {}}
    local flagRects     = {fav = {}, nocraft = {}, dispose = {}}   -- (an add-on mark's rect: Molecules makes it)
    local verbStripRects = {}
    local cancelRect    = nil

    -- Paint chrome top-down -------------------------------------------------
    local cy = 0

    -- 1) Back bar (header verbs from source context).
    -- v15 220w spec shows ONE primary verb only (UNEQUIP / EQUIP / TAKE).
    -- 480w shows primary + 1 secondary (e.g. UNEQUIP + DROP).
    -- Item name is intentionally OMITTED from the back-bar - it lives on
    -- its own full-width row below so long names don't truncate and the
    -- row can host a rename input in a future iteration.
    local headerVerbs = model.verbs
    if compact and #headerVerbs > 1 then headerVerbs = compactVerbs(headerVerbs, w) end
    local displayName = safeGet(item, "getDisplayName") or "???"
    -- each verb's help line words and, on the one the controller is on, its focus mark
    for i, v in ipairs(headerVerbs) do
        v.help = v.offHelp or verbHelp(v.id, v.label, self)   -- (a grayed verb says the game's reason, QA K1-2)
        v.focus = self.focusFor and self:focusFor("hverb_" .. i) or nil
    end
    -- the back key's focus mark (when the controller is on it) and its help line words
    local bf = self.focusFor and self:focusFor("back") or nil
    local bbo = self._backBarOpts
    if not bbo then bbo = {}; self._backBarOpts = bbo end
    bbo.focusId, bbo.focus = bf and "back" or nil, bf
    bbo.backHelp = ZeD.tr("UI_ZeD_Card_HelpClose")
    bbo.close = true   -- the card's key is an X: it shuts the card, not a back step
    local bbH = M.drawCardBackBar(self, 0, cy, w, "",
        headerVerbs, progressActive, compact, backBarRects, bbo)
    self._backBarRects   = backBarRects
    self._lastHeaderVerbs = headerVerbs  -- the pointer poll reads the verb by hover index
    cy = cy + (bbH or 0)

    -- 1.5) Name row - full-width below the back-bar. Title font (T.fontF4),
    --      generous vertical padding, no fill of its own (the drawer surface
    --      shows through). Hit rect stamped to `self._nameRowRect`. The
    --      `_renaming` / `_renameInput` branch is left from the card's own
    --      inline field, which is never started (renaming goes through
    --      ZeD.ItemMenu.rename's prompt), so the name always draws.
    local hasMarks = not (ZeD.Settings and ZeD.Settings.lite and ZeD.Settings.lite())
    do
        local nameFont = T.fontF4
        local nameH    = T.fontF4H or ZeD.TM:getFontHeight(nameFont)
        local nameVPad = math.max(T.px(8), math.floor((T.fontF1H or T.px(10)) * 0.8))
        local nameHPad = math.max(T.px(10), math.floor((T.fontF1H or T.px(10)) * 1.0))
        local rowH     = nameH + nameVPad * 2
        -- (no fill of its own: the card's drawer surface is under it, one layer)
        -- (its line only where no marks follow it, in the Lite look: the marks' strip has the line the body scrolls under,
        -- and the marks touched both. pressH: the row that is pressed, clear of the marks. Punch 351)
        local pressH = rowH - T.px(1)
        if hasMarks then
            pressH = rowH - M.cardFlagLift(compact) - T.px(3)
        else
            local nsep = T.border
            self:drawRect(0, cy + rowH - T.px(1), w, T.px(1), nsep.a or 1, nsep.r, nsep.g, nsep.b)
        end
        -- A press renames: the pointer's hover wash and help, the controller's mark
        local onName = false
        if not self._renaming then
            if ZeD.Atoms.mouseIn(self, 0, cy, w, pressH) then
                local hv = T.hover
                self:drawRect(0, cy, w, pressH, hv.a, hv.r, hv.g, hv.b)
                ZeD.Help.set(self, ZeD.tr("UI_ZeD_Card_HelpRename"))
            end
            local nf = self.focusFor and self:focusFor("name_row") or nil
            if nf then onName = ZeD.Focus.mark(self, 0, cy, w, pressH, nf) and true or false end
        end
        if self._renaming and self._renameInput then
            -- Position input across the name row (overlay)
            local inp = self._renameInput
            inp:setX(nameHPad)
            inp:setY(cy + math.floor((rowH - (T.inputH or rowH)) / 2))
            inp:setWidth(w - nameHPad * 2)
            inp:setVisible(true)
        else
            local nameStr = displayName
            local maxW = w - nameHPad * 2
            if ZeD.TM:MeasureStringX(nameFont, nameStr) > maxW then
                nameStr = ZeD.Atoms.truncateText(nameStr, nameFont, maxW)
            end
            local nc = onName and T.textOnFocus or T.text
            self:drawText(nameStr, nameHPad, cy + nameVPad,
                nc.r, nc.g, nc.b, nc.a or 1, nameFont)
            if self._renameInput then self._renameInput:setVisible(false) end
        end
        self._nameRowRect = {x = 0, y = cy, w = w, h = hasMarks and pressH or rowH}
        cy = cy + rowH
    end

    -- 2) Flag strip (FAV / NO-CRAFT / DISPOSE); the chip the controller is on carries the mark
    local fo = self._flagOpts
    if not fo then fo = { focusParts = {} }; self._flagOpts = fo end
    local fp = fo.focusParts
    if self.focusFor then
        fp.fav, fp.nocraft, fp.dispose =
            self:focusFor("toggle_fav"), self:focusFor("toggle_protect"), self:focusFor("toggle_unwanted")
        -- (an add-on's marks: their stops are "toggle_<id>", ZeD.ItemCard.addMark)
        for _, def in ipairs(ZeD.ItemCard and ZeD.ItemCard._marks and ZeD.ItemCard._marks.list or {}) do fp[def.id] = self:focusFor(def._stopId) end
    else
        fp.fav, fp.nocraft, fp.dispose = nil, nil, nil
        for _, def in ipairs(ZeD.ItemCard and ZeD.ItemCard._marks and ZeD.ItemCard._marks.list or {}) do fp[def.id] = nil end
    end
    fo.win = self
    -- (beta 21, Lite: the marks strip (Favorite, No-craft, Dispose, an add-on's) is ZeD's own; Lite leaves it out, and the game's
    -- Favorite is still in More, the full right-click menu. No rects, so no clicks and no controller stops land there.)
    local fsH = 0
    if hasMarks then fsH = M.drawCardFlagStrip(self, 0, cy, w, marks, compact, flagRects, fo) end
    self._flagRects = flagRects
    cy = cy + (fsH or 0)

    -- 3) Progress band (renders only when getActiveAction(item) ~= nil)
    cancelRect = {}
    local pbo = self._progressOpts
    if not pbo then pbo = {}; self._progressOpts = pbo end
    pbo.focus = self.focusFor and self:focusFor("cancel_band") or nil   -- Cancel's mark, under its icon
    -- Cooking is not a timed action (the food cooks while it sits on the heat), so there is
    -- nothing for the band's X to stop: the band shows without it. (beast W4)
    local pba = ZeD.ItemActionManager and ZeD.ItemActionManager.getActiveAction(item)
    pbo.noCancel = (pba and pba.kind == "cooking") or nil
    local pbH = M.drawCardProgressBand(self, 0, cy, w, item, compact, cancelRect, pbo)
    cy = cy + (pbH or 0)
    if pbH == 0 then cancelRect = nil end

    self._headH = cy   -- chrome height = sticky head

    -- 4) Body - stenciled below chrome.
    -- Reserve bottom space for the care verbs' band when present so the body
    -- doesn't render under it AND the scrollbar ends cleanly above it.
    -- The care verbs the character can do (or, in Show all, every sensible one)
    -- sit in the band at the foot (the library's band, M.bandH() tall); none
    -- left, no band. The rest wait behind the folded row after the body.
    local maintVerbs, hiddenVerbs = careVerbs(self, item, model.cat)
    local verbStripResvH = (#maintVerbs > 0) and M.bandH() or 0
    self._verbStripResvH = verbStripResvH
    local sbW = (self._sb and self._sb.visible) and self._sb.width or 0
    local bodyW = w - sbW
    local bodyH = self:getHeight() - self._headH - verbStripResvH
    if bodyH > 0 then
        self:setStencilRect(0, self._headH, bodyW, bodyH)
        -- Body inner padding scales with font height - generous breathing
        -- around the entire scrollable region.
        local bodyPad = math.max(compact and T.px(12) or T.px(14), math.floor((T.fontF1H or T.px(10)) * 1.0))
        local bodyX, bodyY = bodyPad, self._headH + bodyPad
        local scrollOff = self._scrollPixels or 0
        local innerW = bodyW - bodyPad * 2
        local cat = model.cat
        -- a watch's own face first, worn or carried (ZeD.Watch.drawCard: its keys work the watch; the director,
        -- Dec 6 2026); 0 for anything else
        local WT = ZeD.Watch
        local faceH = (WT and WT.drawCard) and WT.drawCard(self, item, bodyX, bodyY - scrollOff, innerW,
            self._headH, self._headH + bodyH) or 0
        local contentH
        if cat == "Clothing" then
            contentH = renderClothingBody(self, item,
                bodyX, bodyY - scrollOff + faceH, innerW, compact, scrollOff,
                self._headH + bodyH, model)
        else
            contentH = renderGenericBody(self, item,
                bodyX, bodyY - scrollOff + faceH, innerW, compact, scrollOff,
                self._headH + bodyH, model)
        end
        contentH = (contentH or 0) + faceH
        -- an add-on's sections (ZeD.ItemCard.addSection; Loadouts: the loadouts and outfits it is on)
        contentH = (contentH or 0) + ZeD.ItemCard.drawSections(self, item, bodyX, bodyY - scrollOff + (contentH or 0), innerW, compact)
        -- what the character can make with it
        contentH = (contentH or 0) + drawMakes(self, item, bodyX, bodyY - scrollOff + (contentH or 0), innerW, compact,
            self._headH, self._headH + bodyH)
        -- what the character can't do yet: NEEDS lines / the folded row, after the content
        contentH = (contentH or 0) + drawCareNeeds(self, bodyX, bodyY - scrollOff + (contentH or 0), innerW, maintVerbs, hiddenVerbs, model.cat)
        self._contentH = (contentH or 0) + bodyPad * 2
        self:clearStencilRect()
    else
        self._moreRowRect, self._moreVerbRects, self._moreVerbs = nil, nil, nil
        self._makeRects, self._makesSecY = nil, nil
        self._watchRects = nil
    end

    -- 5) The care verbs' band - drawn AFTER body so it sits at the foot, under
    --    the scrollbar's end; not part of scrollable content. Its height is the
    --    band's own (M.bandH()), the reserve above.
    if #maintVerbs > 0 then
        local rects = drawCareBand(self, self:getHeight() - verbStripResvH, w, maintVerbs, progressActive)
        for i, r in ipairs(rects or {}) do verbStripRects[i] = r end
    end

    -- 6) Stamp gamepad ring API fields
    stampGamepadFields(self, flagRects, verbStripRects, maintVerbs, cancelRect)

    -- 7) The card has no border of its own (the window's lines bound it); only
    --    the edge where it lies over a tab's content (its host sets overlayEdge)
    if self.drawOverlayEdge then self:drawOverlayEdge() end
end

-- ---------------------------------------------------------------------------
-- Public namespace exports - the module's internals, published so other
-- files and add-on mods can reuse them; nothing in the mod calls them yet.
-- ---------------------------------------------------------------------------
ZeD.ItemCard.headerVerbsForContext   = headerVerbsForContext
ZeD.ItemCard.maintenanceVerbsForItem = maintenanceVerbsForItem
ZeD.ItemCard.topStatsForItem         = topStatsForItem
ZeD.ItemCard.readMarks               = readMarks
ZeD.ItemCard.categoryOf              = categoryOf
