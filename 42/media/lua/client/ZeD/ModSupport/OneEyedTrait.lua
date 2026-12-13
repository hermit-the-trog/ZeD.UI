-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/OneEyedTrait.lua
-- ============================================================================
-- SUPPORT FOR MATTNETIC'S ONE EYED TRAIT (mod id OneEyedTrait, Workshop
-- 3803330427). Client.
--
-- The mod asks which eye is missing on the game's occupation screen: a list box
-- it draws into the chosen One-Eyed row, with Next refused until an eye is
-- picked. ZeD's occupation window stands in front of that screen, so the
-- question never showed, and Next left no menu up at all (found Dec 12 2026).
--
--   Occupation and traits   under the chosen One-Eyed: "Missing eye:" with Left
--     eye and Right eye (the mod's words), through the window's trait hooks
--     (MM.addTraitHook, ZeD_MainMenuTraits.lua). Next waits for one, the
--     window's foot says why. The pick goes to the mod's own list box and its
--     handler, so the mod's checks, its marker trait and its eyepatch follow.
--     The trait's points are the sandbox's, as the mod counts them.
--   Character               the figure wears the eyepatch on that eye. The mod
--     puts it on from the game screen's render, which does not run while ZeD
--     shows; it must be on before Play (the mod hands that very patch to the
--     new character), so the same is done here, with the mod's own marks on it.
--
-- With This Is Your Life or Knox Inventory on, the mod leaves these screens
-- alone and asks once in the world; then there is no list box and this does
-- nothing. (The mockup: ZeDUI/mockups/v12_one_eyed.png, Hermit, Dec 12 2026:
-- "Build both".)
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "OneEyedTrait"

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

require "ZeD/ZeD_MainMenuTraits"
require "ZeD/ZeD_MainMenuLooks"

local MM = ZeD and ZeD.MainMenu
if not (MM and MM.addTraitHook and ZeD_MMLooks) then return end

ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.OneEyedTrait = S

local function prof() local m = MainScreen and MainScreen.instance; return m and m.charCreationProfession end

-- the mod's eye list on the game's screen: there only while the mod works on these screens
local function eyeList(p)
    return p and type(ROEV) == "table" and ROEV.Traits and ROEV.isValidSide and ROEV.resourceEquals and p.roevEyeCombo or nil
end
local function is(trait, which)
    local want = ROEV.Traits[which]
    return trait ~= nil and want ~= nil and ROEV.resourceEquals(trait:getType(), want) and true or false
end
local function taken(p)
    for _, it in ipairs(p.listboxTraitSelected.items) do
        if is(it.item, "ONE_EYED") then return true end
    end
    return false
end
-- the eye picked, or nil (the mod's order: its screen's, then the one it keeps between screens)
local function side(p)
    if ROEV.isValidSide(p.roevEyeSide) then return p.roevEyeSide end
    if ROEV.isValidSide(ROEV.PendingCreationSide) then return ROEV.PendingCreationSide end
    return nil
end

local function setSide(p, s)
    local c = p.roevEyeCombo
    if s then c:setSelectedData(s) else c:setSelected(1) end
    if p.ROEVOnEyeChoice then p:ROEVOnEyeChoice(c) end
    p.roevEyeSide = s
    ROEV.PendingCreationSide = s
end

-- the window comes up: the mod's marker trait (put on the chosen list by Next) comes off it again, its eye kept
function S.show(p)
    if not eyeList(p) then return end
    local s = nil
    local list = p.listboxTraitSelected
    for i = #list.items, 1, -1 do
        local t = list.items[i].item
        local eye = (is(t, "MISSING_LEFT") and ROEV.SIDE_LEFT) or (is(t, "MISSING_RIGHT") and ROEV.SIDE_RIGHT) or nil
        if eye then
            s = eye
            list:removeItemByIndex(i)   -- (never table.remove: the list keeps its own count)
        end
    end
    if s then setSide(p, s) end
end

-- the trait given back: the eye is forgotten, as the mod's screen does
function S.frame(p)
    if eyeList(p) and side(p) and not taken(p) then setSide(p, nil) end
end

function S.cost(p, trait)
    if not (eyeList(p) and ROEV.getSandboxTraitCost and is(trait, "ONE_EYED")) then return nil end
    return tonumber(ROEV.getSandboxTraitCost())
end

function S.choice(p, trait)
    if not (eyeList(p) and is(trait, "ONE_EYED")) then return nil end
    local s = side(p)
    return { label = getText("UI_ROEV_ChooseEyeLabel"), options = {
        { id = "left", text = getText("UI_ROEV_LeftEye"), on = (s == ROEV.SIDE_LEFT), pick = function() setSide(p, ROEV.SIDE_LEFT) end },
        { id = "right", text = getText("UI_ROEV_RightEye"), on = (s == ROEV.SIDE_RIGHT), pick = function() setSide(p, ROEV.SIDE_RIGHT) end } } }
end

function S.waits(p)
    if eyeList(p) and taken(p) and not side(p) then return getText("UI_ROEV_ChooseEyeRequired") end
    return nil
end

MM.addTraitHook(MOD_ID, { show = S.show, frame = S.frame, cost = S.cost, choice = S.choice, waits = S.waits })

-- ---------------------------------------------------------------------------
-- THE EYEPATCH (the mod's syncCreationEyepatchPreview, which is local to it)
-- ---------------------------------------------------------------------------
local function place(s)
    return ItemBodyLocation.get(ResourceLocation.of((s == ROEV.SIDE_LEFT) and "base:lefteye" or "base:righteye"))
end
local function patchType(s) return (s == ROEV.SIDE_LEFT) and ROEV.Items.LEFT_EYEPATCH or ROEV.Items.RIGHT_EYEPATCH end
-- a patch put on for the trait (not one the player picked among the clothes)
local function ours(item)
    if not item then return false end
    for _, kept in pairs(ROEV.CreationEyepatchHandoffItems or {}) do if kept == item then return true end end
    local md = item:getModData()
    return md ~= nil and md[ROEV.ITEMDATA_CREATION_PREVIEW] == true
end
local function takeOff(d, s)
    local at = place(s)
    local worn = d:getWornItem(at)
    if not ours(worn) then return false end
    d:setWornItem(at, nil)
    local kept = ROEV.CreationEyepatchHandoffItems
    if kept and kept[s] == worn then kept[s] = nil end
    return true
end

--- The figure's eyepatch as the trait and the eye say now; true when it changed.
function S.patch()
    local p = prof()
    local m = MainScreen and MainScreen.instance
    local d = m and m.desc
    if not (d and eyeList(p) and ROEV.Items and ROEV.ITEMDATA_CREATION_PREVIEW) or ROEV.SuppressCreationEyepatchPreview then return false end
    local s = taken(p) and side(p) or nil
    local changed = false
    for _, one in ipairs({ ROEV.SIDE_LEFT, ROEV.SIDE_RIGHT }) do
        if one ~= s then changed = takeOff(d, one) or changed end
    end
    if s then
        local at = place(s)
        local worn = d:getWornItem(at)
        if not worn or worn:getFullType() ~= patchType(s) then
            local item = instanceItem(patchType(s))
            if item then
                item:getModData()[ROEV.ITEMDATA_CREATION_PREVIEW] = true
                d:setWornItem(at, item)
                changed = true
            end
        end
    end
    local v = m.charCreationMain
    if changed and v and v.avatarPanel then v.avatarPanel:setSurvivorDesc(d) end
    return changed
end

local said = false
local basePrerender = ZeD_MMLooks.prerender
function ZeD_MMLooks:prerender()
    if not said then
        local ok, err = pcall(S.patch)
        if not ok then said = true; print("[ZeD] OneEyedTrait: the eyepatch: " .. tostring(err)) end
    end
    return basePrerender(self)
end

print("[ZeD] One Eyed Trait support loaded")
