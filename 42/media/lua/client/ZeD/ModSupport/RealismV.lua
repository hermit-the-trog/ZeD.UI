-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/RealismV.lua
-- ============================================================================
-- SUPPORT FOR REALISMV'S ROLLED BODY (mod id RealismV, Workshop 3701964565), IN
-- CHARACTER CREATION. Client; 1.2.
--
-- The mod rolls a body (height, weight, fat, muscle, age) when the game's own
-- looks screen comes up, puts it on the 3D figure, and adds a Body Type list
-- and a Re-roll Body button to that screen. ZeD's Character window stands in
-- that screen's place and never shows it, so nothing was rolled there and the
-- character got a body nobody had seen.
--
-- Here:
--   * as ZeD's window comes up the mod's own "screen shown" step runs on the
--     game's hidden screen: it rolls the body, or puts the one already rolled
--     back on (with the Strength the traits give now), and makes its two
--     controls. The game's screen is hidden again in the same breath, and what
--     the game itself does as it shows (new clothes, its layout) is left out;
--   * two rows under Skin Color (ZeD_MainMenuLooks.lua rowsNow): Body Type, the
--     mod's list, with its Re-roll Body beside it; and the body the character
--     starts with: 168 cm, 87 kg, BF 12%, Muscle 62 kg, Age 34. The words are
--     the mod's, "Body Type" the game's;
--   * after anything that changes the figure (Random, a preset, sex, clothes,
--     hair) the same step puts the body back on, a frame later; for an
--     Overweight or Obese body a few times more, as the mod does while such a
--     figure's model loads;
--   * the gray an older character's hair gets stays after a new hair color, and
--     the color list marks the color picked, not the gray. The skin color stays
--     the player's: the mod's look for 35 and over would set it to the second one.
--
-- Nothing shows when the mod rolls no body (its random start weight turned off)
-- or when Growing Up gives the child's body. The roll, the numbers and what the
-- game start takes from them (RSF.CharCreationPreview.preRoll) are the mod's own.
-- (The mockup: ZeDUI/mockups/v12_body_roll.png, Hermit, Dec 12 2026: "Build both".)
-- Test: ZeDUI/tools/qa/realismv_body_sim.lua
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "RealismV"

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

require "ZeD/ZeD_MainMenuLooks"
if not (ZeD and ZeD_MMLooks) then return end

ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.RealismV = S

local GRAY_AGE = 32                  -- (the mod's GREY_START_AGE)
local HEAVY = 4                      -- (its tiers: 4 Overweight, 5 Obese)
local RETRY, RETRY_EVERY = 30, 5     -- frames (its own retry for a heavy body's model)

local function preview() return type(RSF) == "table" and RSF.CharCreationPreview or nil end
local function desc() local m = MainScreen and MainScreen.instance; return m and m.desc end
local function looks() local m = MainScreen and MainScreen.instance; return m and m.charCreationMain end
local function noop() end

-- the natural colors back on the hair and beard (the mod grays from them; a younger body after an older one has no gray)
local function ungray(d)
    if not S.gray then return end
    S.gray = false
    local hv = d:getHumanVisual()
    local h, b = hv:getNaturalHairColor(), hv:getNaturalBeardColor()
    if h then hv:setHairColor(h) end
    if b then hv:setBeardColor(b) end
end

-- run one of the mod's steps that dress the figure; the player's skin color is the same after it
local function dressing(fn)
    local d, v = desc(), looks()
    if not d then return fn() end
    local skin = d:getHumanVisual():getSkinTextureIndex()
    ungray(d)
    fn()
    local hv = d:getHumanVisual()
    if hv:getSkinTextureIndex() ~= skin then
        hv:setSkinTextureIndex(skin)
        if v and v.avatarPanel then v.avatarPanel:setSurvivorDesc(d) end
    end
    local roll = preview().preRoll
    S.gray = (roll and not roll.isKid and (roll.startAge or 0) >= GRAY_AGE) and true or false
end

local function retryFor(C) S.retry = (C.preRoll and (C.preRoll.tier or 0) >= HEAVY) and RETRY or 0 end

-- every roll of the mod's (its button, its list, a new sex) keeps the skin color and starts the heavy body's retry
local function wrapRoll(C)
    if C._zedRoll then return end
    C._zedRoll = C.rollAndApply
    C.rollAndApply = function()
        dressing(C._zedRoll)
        retryFor(C)
    end
end

--- The mod's "looks screen shown" step on the game's hidden screen: a body rolled, or the one it has put back on.
--- again: one of a heavy body's few repeats (they start no new ones).
function S.apply(again)
    local C, v, d = preview(), looks(), desc()
    if not (C and C.rollAndApply and v and d and CharacterCreationMain) then return false end
    wrapRoll(C)
    -- what the game does as the screen shows stays out: ZeD has dressed the character, and lays out its own window
    local mine = { "randomGenericOutfit", "checkAllClothingOptions", "onResolutionChange" }
    local was = {}
    for i, k in ipairs(mine) do was[i] = rawget(v, k); v[k] = noop end
    local off = C.previewModeOff
    C.previewModeOff = noop          -- (hiding the screen would end the figure's preview shape)
    local ok, err = pcall(dressing, function()
        CharacterCreationMain.setVisible(v, true)
    end)
    local ok2, err2 = pcall(CharacterCreationMain.setVisible, v, false)
    C.previewModeOff = off
    for i, k in ipairs(mine) do v[k] = was[i] end
    S.dirty = false
    if not again then retryFor(C) end
    -- (the list starts on Random when the game's menu is made anew, the mod keeps the type picked before)
    local c = v._rsfBodyTypeCombo
    if c and C.bodyTypeFilter and c.selected == 1 then c.selected = C.bodyTypeFilter + 1 end
    if not (ok and ok2) and not S.said then
        S.said = true
        print("[ZeD] RealismV: the body in character creation: " .. tostring((not ok) and err or err2))
    end
    return ok and ok2
end

-- the game's screen says when a control changed the figure (disableBtn, at the end of every one of its handlers)
local function watch(v)
    if v._zedBodyWatch then return end
    v._zedBodyWatch = true
    local own = rawget(v, "disableBtn")
    v.disableBtn = function(self, ...)
        S.dirty = true
        return (own or CharacterCreationMain.disableBtn)(self, ...)
    end
end

-- ROWS ------------------------------------------------------------------------
local SHAPE = { Kid = "UI_RSF_BC_Shape_Kid", Skinny = "UI_RSF_BC_Shape_Skinny", Lean = "UI_RSF_BC_Shape_Lean",
                Normal = "UI_RSF_BC_Shape_Normal", Overweight = "UI_RSF_CC_Overweight", Obese = "UI_RSF_BC_Shape_Obese" }

--- The body's two rows for ZeD's Character window (none without a rolled body).
function S.looksRows(v)
    local C = preview()
    local roll = C and C.preRoll
    local c = v and v._rsfBodyTypeCombo
    if not (roll and c) or roll.isGUChild then return {} end
    local cells = { string.format("%d cm", math.floor((roll.heightCm or 170) + 0.5)), string.format("%.0f kg", roll.weight or 0),
                    getText("UI_RSF_CC_BodyFat", string.format("%.0f", (roll.bf or 0) * 100)),
                    getText("UI_RSF_CC_Muscle", string.format("%.0f", roll.leanMass or 0)) }
    if roll.startAge then cells[#cells + 1] = getText("UI_RSF_CC_Age", string.format("%d", roll.startAge)) end
    local name = SHAPE[roll.tierName] and getText(SHAPE[roll.tierName]) or tostring(roll.tierName or "")
    return {
        { kind = "combobtn", label = getText("UI_characreation_bodytype"), control = c, btn = getText("UI_RSF_CC_Reroll"),
          press = function() C.rollAndApply() end },
        { kind = "facts", label = getText("UI_RSF_CC_Body", name), cells = cells, noStop = true },
    }
end

--- The hair color the player picked, while the figure's is grayed by age; else nil.
function S.hairColor(hv)
    return S.gray and hv:getNaturalHairColor() or nil
end

-- THE WINDOW -------------------------------------------------------------------
-- (ZeD's own Character window only, not This Is Your Life's record, which is built on it)
local function mineToo(w) return w.kind == "looks" and preview() ~= nil end

local baseShow = ZeD_MMLooks.onShow
function ZeD_MMLooks:onShow()
    if not mineToo(self) or not desc() then return baseShow(self) end
    -- (the clothes onShow puts on reach the mod's own hook: with a new Strength it dresses the figure there)
    dressing(function() baseShow(self) end)
    local v = looks()
    if v then watch(v); S.apply() end
end

local basePrerender = ZeD_MMLooks.prerender
function ZeD_MMLooks:prerender()
    if mineToo(self) then
        if S.dirty then
            S.apply()
        elseif (S.retry or 0) > 0 then
            S.retry = S.retry - 1
            if S.retry % RETRY_EVERY == 0 then S.apply(true) end
        end
    end
    return basePrerender(self)
end

local baseReturn = ZeD_MMLooks.returnParts
function ZeD_MMLooks:returnParts()
    local C = mineToo(self) and preview() or nil
    if C and C.previewModeOff then pcall(C.previewModeOff, "creation hidden", true) end
    return baseReturn(self)
end

print("[ZeD] RealismV support loaded")
