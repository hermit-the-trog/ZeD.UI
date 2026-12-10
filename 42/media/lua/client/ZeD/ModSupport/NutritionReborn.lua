-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/NutritionReborn.lua
-- ============================================================================
-- SUPPORT FOR NUTRITION REBORN (mod id NutritionReborn, Workshop 3848118948, by maelann10). Client.
-- (Dec 10 2026, 1.1, Hermit: "All", a player's list of mods.)
--
-- The mod draws moodles of its own (illnesses, gut, habits, sun, healing, lasting harm, fitness, cravings, well
-- fed) in one element (NR_Moodles, NR.moodles), under the game's moodle column, found from where that column is.
-- In ZeD's bottom row the game's column is moved out of sight, so the mod's fell back to the top right corner,
-- apart from the rest.
--
-- Here they are handed to ZeD (ZeD.Moodles.addExtra), as Lifestyle: Hobbies' are: ZeD draws them after the
-- game's, in its column, row or columns, with the mod's pictures, its colours as ZeD's backing (bad or good, the
-- depth from the mod's own step) and its hover words in ZeD's note. The list follows the mod's own drawing
-- (NR_Symptoms.lua, NR_Moodles:render) in the same order, from the same reading (NR.last). While ZeD shows them
-- the mod's own element is hidden; when ZeD does not (safe mode, another mod drawing the moodles) it is back.
-- If reading the mod ever fails, the mod's own comes back too. ZeD stores nothing.
--
-- ModSupport/<mod id>.lua returns at once unless that mod is on.
-- ============================================================================

local MOD_ID = "NutritionReborn"

-- Is the mod on in this game? getActivatedMods() is a Java list of mod ids.
local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        -- some ids come back with a leading backslash; gsub strips it
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
if not modOn() then return end

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local S = {}
ZeD.ModSupport.NutritionReborn = S

-- The mod's table, a global it makes; nil if it failed to load
local function NRT() return type(NutritionReborn) == "table" and NutritionReborn or nil end

local said = {}
local function warnOnce(what, err)
    if said[what] then return end
    said[what] = true
    print("[ZeD] NutritionReborn: " .. what .. ": " .. tostring(err))
end

-- Set when reading the mod failed: the mod's own moodles are shown from then on
S.broken = false

-- The mod's pictures (media/ui/NutritionReborn/<icon>.png), drawn full size as the mod draws them
local texCache = {}
local function picture(icon)
    local t = texCache[icon]
    if t == nil then
        t = getTexture and getTexture("media/ui/NutritionReborn/" .. tostring(icon) .. ".png") or false
        texCache[icon] = t
    end
    return t or nil
end

-- The mod colours a disc from grey toward the player's bad (or good) colour in three steps (its ui.tint); ZeD's
-- backing does the same in four. Its step 1, 2, 3 is ZeD's level 2, 3, 4 (0.4, 0.7, 1 of the way against 0.5,
-- 0.75, 1). Past 3 the mod draws the full colour: level 4.
local function level(step)
    step = tonumber(step) or 1
    return math.max(1, math.min(4, step + 1))
end

-- A colour the mod already worked out (its energy tiles carry one): matched back to its step and side
local function fromColour(ui, c)
    if type(c) == "table" and ui and ui.tint then
        for _, good in ipairs({ false, true }) do
            for step = 1, 3 do
                local t = ui.tint(step, good)
                if math.abs(t[1] - c[1]) < 0.01 and math.abs(t[2] - c[2]) < 0.01 and math.abs(t[3] - c[3]) < 0.01 then
                    return level(step), good and 1 or 2
                end
            end
        end
    end
    return level(2), 2
end

-- One moodle into out: its key, picture, level, side (1 good, 2 bad) and its words (the first line the title)
local function add(out, key, icon, lvl, gbn, lines)
    local rest = {}
    for i = 2, #lines do
        if type(lines[i]) == "string" and lines[i] ~= "" then rest[#rest + 1] = lines[i] end
    end
    out[#out + 1] = { key = "NR:" .. key, level = lvl, gbn = gbn, tex = picture(icon),
        name = tostring(lines[1] or ""), desc = table.concat(rest, "\n") }
end

-- The list itself, in the mod's order (NR_Moodles:render)
function S.collect(NR, player, out)
    local r = NR.last
    if type(r) ~= "table" or player:isDead() then return end
    local ui, T = NR.ui, NR.T
    local s = NR.getState(player)
    -- illnesses
    for _, d in ipairs(NR.Diseases) do
        local stage = r.stages and r.stages[d.id] or 0
        if stage > 0 then
            local known = NR.isKnown(s, d.id)
            add(out, "d_" .. d.id, known and d.id or "unknown", level(stage), 2, {
                ui.diseaseName(s, d.id) .. " - " .. T("UI_NR_stage_" .. stage),
                known and ui.effectLine(d.stages[stage]) or T("UI_NR_hint_" .. d.id),
                getText(NR.knowsCure(s, d.id) and ("UI_NR_cure_" .. d.id) or "UI_NR_CureUnknown") })
        end
    end
    -- the gut
    for _, which in ipairs({ "full", "bladder", "bowel" }) do
        local lv = r.gut and r.gut[which] or 0
        if lv > 0 then
            add(out, "gut_" .. which, "gut_" .. which, level(lv + 1), 2, {
                getText("UI_NR_urge_" .. which .. "_" .. lv), getText("UI_NR_urge_" .. which .. "_tip") })
        end
    end
    if r.soiled then
        add(out, "soiled", "gut_bowel", level(3), 2, { T("UI_NR_Soiled"), T("UI_NR_Soiled_tip") })
    end
    -- habits: energy (the mod's own tiles), a sugar rush or crash, a hangover, caffeine withdrawal
    -- (keyed by picture, so one keeps its place in ZeD's row as others come and go; two "unknown" ones apart)
    local seen = {}
    for i, t in ipairs(ui.energyTiles(s, r)) do
        local lvl, gbn = fromColour(ui, t.c)
        local k = "energy_" .. tostring(t.icon)
        if seen[k] then k = k .. "_" .. i end
        seen[k] = true
        add(out, k, t.icon, lvl, gbn, { t.head, t.body, t.tip })
    end
    if r.sugar then
        add(out, "sugar", "sugar", level(2), (r.sugar == "rush") and 1 or 2, {
            T("UI_NR_Sugar_" .. r.sugar), T("UI_NR_Sugar_" .. r.sugar .. "_tip") })
    end
    if (r.hangover or 0) > 0 then
        add(out, "hangover", "hangover", level(r.hangover + 1), 2, {
            T("UI_NR_Hangover_" .. r.hangover), ui.effectLine(NR.Hangover[r.hangover]), T("UI_NR_Hangover_tip") })
    end
    if (r.withdrawal or 0) > 0 then
        add(out, "coffee", "coffee", level(r.withdrawal + 1), 2, {
            T("UI_NR_Caffeine_" .. r.withdrawal), ui.effectLine(NR.Withdrawal[r.withdrawal]), T("UI_NR_Caffeine_tip") })
    end
    -- sun
    if r.sun and r.sun < 2 then
        add(out, "sun", "sun", level(r.sun == 0 and 3 or 2), 2, {
            T("UI_NR_Sun") .. " : " .. T("UI_NR_Sun_" .. r.sun), T("UI_NR_Sun_effect"), T("UI_NR_Sun_tip") })
    end
    -- healing slowed
    local heal = r.heal
    if heal and (((heal.wounds or 0) > 0 and heal.f < 1) or ((heal.fractures or 0) > 0 and heal.bone < 1)) then
        add(out, "heal", "heal", level(heal.f < 0 and 3 or 2), 2, {
            T("UI_NR_Heal") .. " : " .. T("UI_NR_Heal_" .. ui.healKey(heal)), ui.healWhy(s, heal), T("UI_NR_Heal_tip") })
    end
    -- lasting harm
    for _, d in ipairs(NR.Diseases) do
        local tier = r.scars and r.scars[d.id] or 0
        if tier > 0 then
            add(out, "scar_" .. d.id, d.id, level(tier), 2, {
                T("UI_NR_Sequela") .. " - " .. T("UI_NR_d_" .. d.id) .. " (" .. T("UI_NR_Seq_" .. tier) .. ")",
                ui.sequelaLine(NR.Sequela[d.id][tier]), T("UI_NR_Seq_tip") })
        end
    end
    -- fitness, a craving, well fed
    if (r.formTier or 0) > 0 then
        add(out, "form", "form", level(r.formTier), 1, {
            T("UI_NR_Fitness") .. " : " .. T("UI_NR_Form_" .. r.formTier), T("UI_NR_Form_tip") })
    end
    if r.crave then
        add(out, "crave", "food", level(1), 2, {
            getText("UI_NR_Crave_tip", T("UI_NR_fam_" .. r.crave.fam)), T("UI_NR_Crave_hint") })
    end
    if r.wellFed then
        add(out, "wellfed", "wellfed", level(r.peak and 3 or 2), 1, { getText(r.peak and "UI_NR_Peak" or "UI_NR_WellFed") })
    end
end

-- ZeD's extras source: the mod's lit moodles, for the player the mod keeps them for (the first)
function S.listMoodles(player, playerNum, size, out)
    if S.broken or (playerNum or 0) ~= 0 or not player then return end
    local NR = NRT()
    if not (NR and NR.ui and NR.T and NR.getState and NR.Diseases) then return end
    local n = #out
    local ok, err = pcall(S.collect, NR, player, out)
    if not ok then
        for i = #out, n + 1, -1 do out[i] = nil end   -- (none half-made)
        S.broken = true
        warnOnce("moodles", err)
    end
end

-- True while ZeD shows them (the mod's own then hide)
function S.inZeD()
    if S.broken then return false end
    local M = ZeD.Moodles
    return M and M.extrasShown and M.extrasShown(0) == true or false
end

-- The mod's element draws nothing while ZeD shows the moodles (its class's render, wrapped once)
local function wrapRender()
    local cls = NR_Moodles
    if type(cls) ~= "table" or type(cls.render) ~= "function" or cls._zedWrapped then return end
    local orig = cls.render
    cls.render = function(self)
        if S.inZeD() then return end
        return orig(self)
    end
    cls._zedWrapped = true
end

-- ... and is hidden; shown again only if ZeD hid it
S._hid = false
function S.tick()
    local NR = NRT()
    local el = NR and NR.moodles
    if not el then return end
    if S.inZeD() then
        if el:isVisible() then el:setVisible(false); S._hid = true end
    elseif S._hid then
        S._hid = false
        if not el:isVisible() then el:setVisible(true) end
    end
end

local function setup()
    pcall(require, "NutritionReborn/NR_Symptoms")
    local ok, err = pcall(wrapRender)
    if not ok then warnOnce("render", err) end
end
setup()
if Events and Events.OnGameStart then Events.OnGameStart.Add(setup) end
if Events and Events.OnTick then
    Events.OnTick.Add(function()
        local ok, err = pcall(S.tick)
        if not ok then warnOnce("tick", err) end
    end)
end

pcall(require, "ZeD/ZeD_Moodles")
if ZeD.Moodles and ZeD.Moodles.addExtra then
    ZeD.Moodles.addExtra({ id = MOD_ID, list = S.listMoodles })
end

print("[ZeD] NutritionReborn: support loaded")
return S
