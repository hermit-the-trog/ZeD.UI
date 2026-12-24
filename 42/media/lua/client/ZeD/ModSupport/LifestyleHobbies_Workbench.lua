-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/LifestyleHobbies_Workbench.lua
-- ============================================================================
-- LIFESTYLE: HOBBIES' INVENTION WORKBENCH AS ONE ZeD WINDOW (punch 284, piece 7). Client.
--
-- (Hermit, Dec 3 2026: one ZeD window with Research and Production as tabs, three columns inside, Cancel and Start
-- in the band; the mod's "abandon your project?" panels become ZeD's question.) An empty invention workbench's
-- Research and Production opened the mod's two picture windows (LSResearchMenu, LSProductionMenu), each with a
-- picker panel on top (LSResearchInvPanel, LSProductionInvPanel) and a button that swapped to the other. They open
-- ZeD's window instead, titled with the workbench's name:
--   * the tabs at the top: Research and Production (the mod's words). A tab the mod would not open is shut off,
--     its reason (the mod's: Eureka, Gloomy, a mental block, nothing known yet) on the help line;
--   * Research: the gadgets the player invented down the left, the picked one's improvements in the middle (the
--     mod's order, each with its level, e.g. 2/5; one still locked or blocked is dim, its reason on the help line),
--     and on the right the picked improvement: its effects and kind, difficulty and level, the skills it needs
--     (have/need, a status square: green has it, yellow half way, red far off) and the estimated costs by part;
--   * Production: the categories down the left (Gadgets, Curios, Toys, Costumes, the ones the player knows), the
--     things to make in the middle, and on the right the picked one: its description, its stats (level, how many
--     were made, its category) and its costs;
--   * the band at the foot: the time it takes (the mod's estimate), then Cancel and Start. Start is the mod's own:
--     the character walks to the workbench and sets the work up.
-- When the player is already on another project, Start asks the mod's question first, as ZeD's question; so does
-- Set-up for Inventing (the mod's LSInvForgetPanel). While it is up the window takes nothing, and walking off or the
-- workbench going shuts both, as the mod's menus did. Escape is Cancel. In safe mode (windows) all of it is the mod's.
-- On a controller the window holds the pad: the D-pad walks what is there (Up and Down step along a list; coming
-- into a list or the tabs lands on the picked row or the open tab), moving along the middle list picks the row under
-- it, A on it is Start; A on a gadget, a category or a tab opens it; B is Cancel; Start pauses the game. Where A
-- does nothing the pad's line says why. Up and Down on the details (when they run past the box) scroll them.
-- ============================================================================

local MOD_ID = "LifestyleHobbies"

-- Is the mod on? An id from getActivatedMods() can carry a leading backslash.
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

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/Molecules"
require "ZeD/Organisms"

ZeD = ZeD or {}
ZeD.ModSupport = ZeD.ModSupport or {}
local WB = ZeD.ModSupport.LifestyleWorkbench or {}
ZeD.ModSupport.LifestyleWorkbench = WB

-- the mod's category pictures (LSProductionMenu's groupRef)
WB.GROUP_ICONS = {
    Gadgets = "media/ui/IW_icon.png",
    Curios = "media/ui/gfclock_icon.png",
    Toys = "media/ui/toy_icon.png",
    Costumes = "media/ui/clothes_formal_icon.png",
}
-- the parts a research costs, in the order the details show them
WB.COST_GROUPS = { "base", "connector", "parts", "upgrades" }
WB.CLOSE_EVERY = 5          -- (updates between the mod's "walked off or busy" checks: 10 a second, so every 0.5 s)
WB.BENCH_EVERY = 300        -- (updates between its "is the workbench still there" checks: every 30 s, as the mod's)
WB.win = WB.win or {}       -- [playerNum] = the open window
WB.ctx = WB.ctx or {}       -- [playerNum] = { workbench, spriteName }: the workbench whose menu was built last

-- sizes in design units (px() scales them)
local U = { W = 920, PAD = 12, GAP = 12, LEFT_W = 210, MID_W = 290, ROWS = 12, INFO_PAD = 10, ICON = 20 }

-- ZeD's own words in the window (the rest are the mod's, in its languages)
if ZeD.trDefaults then
    ZeD.trDefaults({
        UI_ZeD_LSWB_Inventions = "Inventions",
        UI_ZeD_LSWB_Improvements = "Improvements",
        UI_ZeD_LSWB_Groups = "Categories",
        UI_ZeD_LSWB_Projects = "Things to make",
        UI_ZeD_LSWB_Difficulty = "Difficulty",
        UI_ZeD_LSWB_Time = "Time: %1",
        UI_ZeD_LSWB_Maxed = "This improvement is fully researched.",
        UI_ZeD_LSWB_NeedSkills = "Your skills are not high enough for its next level yet.",
        UI_ZeD_LSWB_NoneHere = "Nothing here yet.",
        UI_ZeD_LSWB_PickOne = "Pick one from the list to see it here.",
        UI_ZeD_LSWB_HelpPick = "Shows it in the middle.",
    })
end

local function tr(key, ...) return ZeD.tr and ZeD.tr(key, ...) or key end
local function px(n) return ZeD.T.px(n) end
local function fh(f) return ZeD.TM:getFontHeight(f) end
local function tw(f, s) return ZeD.TM:MeasureStringX(f, s) end
local function inRect(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end
local function sound(n) pcall(function() ZeD.uiSound(n or "UIActivateButton") end) end
local function trim(s)
    local t = tostring(s or ""):gsub("^%s+", "")
    t = t:gsub("%s+$", "")
    return t
end

-- the mod's text, or nil when it has none for the key (getText gives the key back)
local function txt(key, a, b)
    local ok, s
    if b ~= nil then ok, s = pcall(getText, key, a, b)
    elseif a ~= nil then ok, s = pcall(getText, key, a)
    else ok, s = pcall(getText, key) end
    if ok and s and s ~= key then return s end
    return nil
end

local function texOf(path)
    if not path then return nil end
    if type(path) ~= "string" then return path end
    local ok, t = pcall(getTexture, path)
    return ok and t or nil
end

-- ---------------------------------------------------------------------------
-- THE MOD'S FACTS
-- ---------------------------------------------------------------------------
--- Is ZeD drawing the workbench? (Safe mode for windows hands it back to the mod.)
function WB.inZeD()
    if ZeD.Safe and ZeD.Safe.on and ZeD.Safe.on("windows") then return false end
    return ZeD_Window ~= nil and ZeD.T ~= nil
end

--- The mod's rich text as plain words: a <LINE> or <BR> is a new line, the other tags go.
function WB.plain(s)
    s = tostring(s or "")
    s = s:gsub("<LINE>", "\n")
    s = s:gsub("<BR>", "\n")
    s = s:gsub("<[^>]*>", " ")
    s = s:gsub("[ \t]+", " ")
    s = s:gsub(" *\n *", "\n")
    s = s:gsub("\n\n+", "\n")
    return trim(s)
end

--- The player's Inventing level (the mod's hidden skill).
function WB.skillLevel(character)
    if not (character and HiddenSkills and HiddenSkills.getLevel) then return 0 end
    local ok, n = pcall(HiddenSkills.getLevel, character, "Inventing")
    return (ok and tonumber(n)) or 0
end

--- Which tabs the mod would open, and why not (its context menu's rules: Eureka under level 7, Gloomy or a mental
--- block shut Research; Gloomy or a block shut Production; nothing known shuts both).
--- (The mod's Production window has a Research button that skips the Eureka rule, LSProductionMenu.lua:113-119; in
--- ZeD's one window Eureka shuts the Research tab whichever way the player comes, as the mod's own words say.)
function WB.gates(character, knownInv, knownToys)
    local md = character and character:getModData() or {}
    local function moodle(name)
        local m = md.LSMoodles and md.LSMoodles[name]
        return (m and tonumber(m.Level)) or 0
    end
    local eureka = WB.skillLevel(character) < 7 and moodle("Eureka") > 0
    local gloomy = moodle("Gloomy") > 0
    local cd = md.LSCooldowns and tonumber(md.LSCooldowns.mentalBlock)
    local block = cd ~= nil and cd > 0
    local nInv, nToys = #(knownInv or {}), #(knownToys or {})
    local g = { research = true, production = true }
    if eureka or gloomy or block or nInv == 0 then
        g.research = false
        local k = (eureka and "Eureka") or (gloomy and "Gloomy") or (block and "MentalBlock") or "InvWorkbench_Research_NotAvailable"
        g.researchWhy = WB.plain(getText("Tooltip_" .. k))
    end
    if gloomy or block or (nInv == 0 and nToys == 0) then
        g.production = false
        local k = (gloomy and "Gloomy") or (block and "MentalBlock") or "InvWorkbench_Production_NotAvailable"
        g.productionWhy = WB.plain(getText("Tooltip_" .. k))
    end
    return g
end

--- A gadget's picture and name (the mod's getInvTexText).
function WB.invTexText(inv)
    local tex, text = nil, inv and inv.invName
    if not inv then return nil, "" end
    pcall(function()
        if inv.invType == "obj" or inv.invType == "invObj" then
            tex, text = LSUtil.getObjTexAndText(inv.invResult)
        elseif inv.invType == "item" or inv.invType == "invItem" then
            tex, text = LSUtil.getItemTexAndTextNew(inv.invResult)
        end
    end)
    return tex, tostring(text or inv.invName or "")
end

-- an improvement's name (the gadget's own word first, then the shared one)
local function improvName(invName, imp)
    return txt("IGUI_Inventions_" .. tostring(invName) .. "_" .. tostring(imp)) or getText("IGUI_Inventions_" .. tostring(imp))
end

-- the mod's order for improvements (getPriority): the furthest researched first, then the ones short of skill,
-- then the locked and blocked
local function impPriority(it)
    local score = -it[4]
    if it[6] then score = score + 2 end
    if it[5] or it[7] then score = score + 4 end
    return score
end

--- A gadget's improvements as the mod's research list has them (its getSortedItems and doTableSort): one row each,
--- { name, text, cur, max, inv, iso, invLvl, hidden, texture, diff, data, tip }.
function WB.improvements(character, charData, inv)
    local out = {}
    local invData = charData and charData.invData
    local mine = invData and inv and invData[inv.invName]
    local impList = LSInventionDefs and LSInventionDefs.Improvements and inv and LSInventionDefs.Improvements[inv.invName]
    if not (mine and impList and mine.improvementData) then return out end
    local improvData = mine.improvementData
    local inventionData = mine.inventionData
    local specialMax = invData.specialMax or 1
    local specialNum = 0
    for i, j in pairs(improvData) do
        if j and impList[i] and impList[i].special and j[1] and j[1] > 0 then specialNum = specialNum + 1 end
    end
    local items = {}
    for k, v in pairs(improvData) do
        if v and v[1] and v[2] and impList[k] then
            local isBlocked, isExclusiveWith, missLvls, missSkills, improvLvl = false, false, false, false, 0
            local currentLvl, nextLvl = 0, 1
            pcall(function() currentLvl, nextLvl = LSInv.getResearchLevel(improvData, tostring(k), false, 1) end)
            local isHard = string.find(tostring(impList[k].defs or ""), "Hard", 1, true) ~= nil
            local sp = impList[k].special
            if sp then
                isExclusiveWith = sp[5]
                local hasExclusive = isExclusiveWith and improvData[isExclusiveWith]
                isBlocked = v[1] == 0 and (specialNum >= specialMax or (hasExclusive and hasExclusive[1] and hasExclusive[1] > 0) or false)
                if not isBlocked then
                    local res = 0
                    for _, j in pairs(improvData) do
                        if j and j[1] and j[2] and j[1] >= (sp[2] or 0) then res = res + 1 end
                    end
                    local hasSpecific = sp[3]
                    local specificImp = hasSpecific and improvData[hasSpecific]
                    if (sp[1] or 0) > res or (specificImp and specificImp[1] < (sp[4] or 0)) then missLvls = sp end
                end
            end
            if not isBlocked and not missLvls then
                if v[1] < v[2] then
                    pcall(function()
                        local skills = LSInv.getInventionDefinitionsMult(false, nextLvl, impList[k].defs, inventionData, { false, true, false, true })
                        for name, lvl in pairs(skills or {}) do
                            local skill = PerkFactory.getPerkFromName(getText("IGUI_perks_" .. name))
                            local have = skill and character:getPerkLevel(skill)
                            if have and lvl and have < lvl then missSkills = true; break end
                        end
                    end)
                end
                if not missSkills and v[1] > 0 then improvLvl = currentLvl end
            end
            items[#items + 1] = { v[1], v[2], tostring(k), improvLvl or 0, missLvls, missSkills, isBlocked, sp, nextLvl or 1, isHard, isExclusiveWith }
        end
    end
    for _, it in ipairs(items) do it.text = improvName(inv.invName, it[3]) end
    table.sort(items, function(a, b)
        local pa, pb = impPriority(a), impPriority(b)
        if pa ~= pb then return pa < pb end
        return tostring(a.text) < tostring(b.text)
    end)
    for _, v in ipairs(items) do
        local difficulty = v[10] and 1 or 0
        if v[8] then difficulty = difficulty + 1 end
        if v[9] > 7 then difficulty = difficulty + 2 elseif v[9] > 3 then difficulty = difficulty + 1 end
        local texture = nil
        pcall(function() texture = LSInv.getInvStatIcon(v[3], inv.invName, true) end)
        local row = { name = v[3], text = v.text, cur = v[1], max = v[2], inv = inv.invName, iso = inv.invType,
            invLvl = inv.level, hidden = (v[5] or v[7]) and true or false, texture = texture,
            diff = math.min(4, difficulty), data = v }
        row.tip = WB.improvTip(row, inv.invName, specialMax)
        -- (the help line and the band hold one line: the same words run on)
        row.tipLine = WB.oneLine(row.tip)
        out[#out + 1] = row
    end
    return out
end

--- Lines run on into one (the help line and the band's help are one line).
function WB.oneLine(s)
    if not s then return s end
    return (string.gsub(s, "\n", " "))
end

--- What an improvement is, in the mod's words (its row tooltip): its kind, a locked one's needs, a special one's limit.
function WB.improvTip(row, invName, specialMax)
    local data = row.data
    local lines = {}
    local function add(s) if s and s ~= "" then lines[#lines + 1] = WB.plain(s) end end
    local tail = {}
    if data[8] then
        tail[#tail + 1] = WB.plain(getText("Tooltip_LSRSM_MaxSpecial", specialMax))
    end
    if data[11] then
        tail[#tail + 1] = WB.plain(getText("Tooltip_LSRSM_isExclusiveWith")) .. " " .. improvName(invName, data[11])
    end
    if row.hidden then
        if data[8] then add(getText("Tooltip_LSRSM_isSpecial")) end
        if data[7] then
            add(getText("Tooltip_LSRSM_isBlocked"))
        else
            add(getText("Tooltip_LSRSM_isHidden"))
            local sp = data[8] or {}
            if sp[1] then add(getText("Tooltip_LSRSM_isHidden_reqAny", sp[1], sp[2])) end
            if sp[3] then add("- " .. improvName(invName, sp[3]) .. " " .. getText("Tooltip_LSRSM_isHidden_req", sp[4])) end
        end
    elseif data[8] then
        add(getText("Tooltip_LSRSM_isSpecial"))
    else
        local kind = ((data[3] == "costDecrease" or data[3] == "standardization") and data[3]) or "common"
        add(getText("Tooltip_LSRSM_" .. kind) .. " " .. getText("Tooltip_LSRSM_Improvements_" .. kind .. "_desc"))
    end
    for _, t in ipairs(tail) do add(t) end
    return table.concat(lines, "\n")
end

-- the mod's minutes from its ticks (getClockMinutes)
function WB.minutes(ticks)
    local minPerFakeMin = 1
    pcall(function() minPerFakeMin = (getSandboxOptions():getDayLengthMinutes() / 24) / 60 end)
    if not minPerFakeMin or minPerFakeMin <= 0 then minPerFakeMin = 1 end
    local d = ((tonumber(ticks) or 0) / 48 / 60) / minPerFakeMin / 3
    return math.floor(d * 100 + 0.5) / 100
end

-- the plain time, a minute at the least (the mod's own window writes its minutes and "min"; this window is ZeD's.
-- punch 359, Dec 24 2026)
local function timeText(ticks)
    if not ticks then return nil end
    return "~" .. ZeD.hm(math.max(1, WB.minutes(ticks)))
end

-- a cost estimate's color (the mod's getCostTextColor: dearer than twice red, half or more yellow, else green)
local function costDot(mult)
    local T = ZeD.T
    if mult >= 2 then return T.danger end
    if mult >= 0.5 then return T.warning end
    return T.positive
end

--- The details of an improvement (the mod's doInfo for research): { title, tex, paras, facts, sections, time,
--- enable, why }.
function WB.researchInfo(character, charData, inv, row, skillLevel)
    local d = { title = row.text, tex = texOf(row.texture), paras = {}, facts = {}, sections = {}, enable = false }
    local key = tostring(inv.invName) .. "_"
    if not txt("IGUI_Inventions_" .. key .. row.name .. "_desc_short") then key = "" end
    local short = txt("IGUI_Inventions_" .. key .. row.name .. "_desc_short")
    local long = txt("IGUI_Inventions_" .. key .. row.name .. "_desc")
    if short then d.paras[#d.paras + 1] = { text = WB.plain(getText("IGUI_Inventions_Effects")) .. " " .. WB.plain(short) } end
    if long then d.paras[#d.paras + 1] = { text = WB.plain(long) } end
    if row.tip and row.tip ~= "" then d.paras[#d.paras + 1] = { text = row.tip, dim = true } end
    d.facts[#d.facts + 1] = { label = tr("UI_ZeD_LSWB_Difficulty"), value = getText("IGUI_Inventions_Difficulty_" .. tostring(math.min(3, row.diff or 0))) }
    d.facts[#d.facts + 1] = { label = getText("IGUI_Inventions_Stats_Level"), value = tostring(row.cur) .. "/" .. tostring(row.max) }
    if row.hidden then d.why = row.tipLine or WB.oneLine(row.tip); return d end
    if row.cur >= row.max then d.why = tr("UI_ZeD_LSWB_Maxed"); return d end
    local invData = charData.invData
    local enable = true
    local ok = pcall(function()
        local mine = invData[inv.invName]
        local improvLevel, nextLevel = LSInv.getResearchLevel(mine.improvementData, row.name, false, 1)
        if improvLevel >= 10 then enable = false end
        local defs = LSInventionDefs.Improvements[inv.invName][row.name].defs
        local inventionData = mine.inventionData
        local t = LSInv.getInventionDefinitionsMult(false, nextLevel, defs, inventionData, { false, true })
        -- the skills it needs, have/need
        local skills = {}
        for k, need in pairs(t.reqSkills or {}) do
            local name = getText("IGUI_perks_" .. k)
            local perk = PerkFactory.getPerkFromName(name)
            local have = (perk and character:getPerkLevel(perk)) or 0
            local dot = ZeD.T.positive
            if have < need then
                enable = false
                dot = (have < need / 2) and ZeD.T.danger or ZeD.T.warning
            end
            local icon = nil
            local tag = LSUtil.getSkillIcon and LSUtil.getSkillIcon(k)
            if tag then icon = texOf(string.match(tag, "<IMAGE:([^,>]+)")) end
            skills[#skills + 1] = { tex = icon, label = name, value = tostring(have) .. "/" .. tostring(need), dot = dot }
        end
        table.sort(skills, function(a, b) return a.label < b.label end)
        if #skills > 0 then d.sections[#d.sections + 1] = { head = WB.plain(getText("IGUI_Inventions_SkillReq")), rows = skills } end
        -- the estimated costs by part (the mod's sums, as it adds them)
        local costs = { base = 0, connector = 0, parts = 0, upgrades = 0 }
        local groups = LSInv.getResearchGroupedItems(defs, nextLevel) or {}
        for k, v in pairs(t.reqRes or {}) do
            local found
            for i, j in pairs(groups) do
                for n = 1, #j do
                    if j[n] == k then
                        costs[i] = (costs[i] or 0) + v
                        found = true
                        break
                    end
                    if found then break end
                end
            end
        end
        local mult = (tonumber(inventionData.costPenalty) or 1) / (tonumber(inventionData.costDecrease) or 1)
        local rows = {}
        for _, g in ipairs(WB.COST_GROUPS) do
            local list = groups[g]
            if list then
                local v = costs[g] or 0
                local est = "0"
                if v > 0 then
                    local a, b = math.ceil(v / 1.6), math.floor(v * 1.7)
                    est = (a ~= b) and (tostring(a) .. " ~ " .. tostring(b)) or ("~ " .. tostring(b))
                end
                local icon = list[1] and LSUtil.getItemTexAndTextNew(tostring(list[1])) or nil
                rows[#rows + 1] = { tex = icon, label = getText("IGUI_Inventions_Panel_" .. g), value = est, dot = costDot(mult) }
            end
        end
        if #rows > 0 then
            d.sections[#d.sections + 1] = { head = WB.plain(getText("IGUI_Inventions_CostEst")), rows = rows,
                foot = "*" .. WB.plain(getText("IGUI_Inventions_CostEstFN")) }
        end
        local w = InventionsMenu.workbench
        d.ticks = w.getResearchDuration(invData, skillLevel, { 1, false, inv.invName, false, row.name })
            + w.getResearchDuration(invData, skillLevel, { 2, false, inv.invName, false, row.name })
    end)
    if not ok then enable = false end
    d.time = timeText(d.ticks)
    d.enable = enable
    if not enable then d.why = tr("UI_ZeD_LSWB_NeedSkills") end
    return d
end

--- The categories the player can make things in (the mod's knownGroups): Gadgets when any gadget is known, then the
--- toys' categories in the order they come.
function WB.groups(knownInv, knownToys)
    local out = {}
    if knownInv and #knownInv > 0 then out[#out + 1] = "Gadgets" end
    local seen = {}
    for _, v in ipairs(knownToys or {}) do
        if v and v.group and not seen[v.group] then out[#out + 1] = v.group; seen[v.group] = true end
    end
    return out
end

-- the mod's order for things to make: the highest level first, the newly made (3 days) on top
local function prodPriority(it)
    local score = -(tonumber(it[1].level) or 0)
    if it[2] then score = score - 10 end
    return score
end

--- The things to make in a category (the mod's production getSortedItems and doTableSort): one row each,
--- { text, tex, desc, inv, iso, isNew, numCreated, cost, data }.
function WB.products(charData, group, knownInv, knownToys)
    local out = {}
    local invData = charData and charData.invData or {}
    local list = (group == "Gadgets" and knownInv) or knownToys or {}
    local worldHours = 0
    pcall(function() worldHours = getGameTime():getWorldAgeHours() end)
    local items = {}
    for _, v in ipairs(list) do
        if v and ((v.group and v.group == group) or group == "Gadgets") then
            local mine = invData[v.invName] or {}
            local isNew = mine.lastCreated and (mine.lastCreated + 72 > worldHours) or false
            items[#items + 1] = { v, isNew, mine.numCreated or 0 }
        end
    end
    for _, it in ipairs(items) do
        local inv = it[1]
        local name, tex = nil, nil
        pcall(function()
            if inv.invType == "obj" or inv.invType == "invObj" then
                name = LSUtil.getMoveableDisplayName(inv.invName, nil, nil, nil, inv.invResult)
                local t = getTexture((inv.invResult == "LS_Inventions_12" and "LS_Inventions_32") or inv.invResult)
                if t then tex = t:splitIcon() end
            else
                tex, name = LSUtil.getItemTexAndTextNew(inv.invResult)
            end
        end)
        it.text = tostring(name or inv.invName or "")
        it.tex = tex
    end
    table.sort(items, function(a, b)
        local pa, pb = prodPriority(a), prodPriority(b)
        if pa ~= pb then return pa < pb end
        return a.text < b.text
    end)
    for _, it in ipairs(items) do
        local inv = it[1]
        local desc = "Tooltip_Inventions_" .. tostring(inv.invName) .. "_desc"
        if not txt(desc) then desc = "Tooltip_Inventions_" .. tostring(group) .. "_desc" end
        local mine = invData[inv.invName] or {}
        out[#out + 1] = { text = it.text, tex = it.tex, desc = desc, inv = inv.invName, iso = inv.invType,
            isNew = it[2], numCreated = it[3], cost = inv.cost or mine.workCost, data = inv }
    end
    return out
end

--- The details of a thing to make (the mod's doInfo for production).
function WB.productionInfo(charData, row, skillLevel)
    local d = { title = row.text, tex = row.tex, paras = {}, facts = {}, sections = {}, enable = true }
    local data = row.data or {}
    local isGadget = string.sub(tostring(row.iso or ""), 1, 3) == "inv"
    local group = (isGadget and "Gadgets") or data.group or "Toys"
    local desc = txt(row.desc)
    if desc then d.paras[#d.paras + 1] = { text = WB.plain(desc) } end
    local note = txt("IGUI_Inventions_Panel_" .. group)
    if note then d.paras[#d.paras + 1] = { text = WB.plain(note), dim = true } end
    -- the stats (the mod's getPanelStatsText)
    local mine = (charData and charData.invData and charData.invData[row.inv]) or {}
    local category = nil
    pcall(function()
        local it = (row.iso == "item" or row.iso == "invItem") and getScriptManager():FindItem(data.invResult)
        category = it and it:getDisplayCategory()
    end)
    local stats = {
        { tex = texOf("media/ui/star_icon.png"), label = getText("IGUI_Inventions_Stats_Level"), value = tostring(data.level or 0) },
        { tex = texOf("media/ui/maintenance_icon.png"), label = getText("IGUI_Inventions_Stats_NumCreated"), value = tostring(mine.numCreated or 0) },
        { tex = texOf("media/ui/bookWrite_icon.png"), label = getText("IGUI_invpanel_Category"), value = tostring(category or getText("IGUI_ItemCat_Furniture")) },
    }
    d.sections[#d.sections + 1] = { head = WB.plain(getText("IGUI_Inventions_Stats")), rows = stats }
    -- what it costs, item by item
    local rows = {}
    for k, v in pairs(row.cost or {}) do
        local icon, name = nil, tostring(k)
        pcall(function() icon, name = LSUtil.getItemTexAndTextNew(tostring(k)) end)
        rows[#rows + 1] = { tex = icon, label = tostring(name or k), value = tostring(v) }
    end
    table.sort(rows, function(a, b) return a.label < b.label end)
    if #rows > 0 then d.sections[#d.sections + 1] = { head = WB.plain(getText("IGUI_Inventions_CostEst")), rows = rows } end
    pcall(function()
        d.ticks = InventionsMenu.workbench.getProductionDuration(charData.invData, skillLevel, { nil, nil, data.invName, data.invType })
    end)
    d.time = timeText(d.ticks)
    return d
end

-- ---------------------------------------------------------------------------
-- THE STATE (what each tab has picked; lists made when a pick changes)
-- ---------------------------------------------------------------------------
function WB.newState(character, workbench, spriteName, knownInv, knownToys, tab)
    local s = {
        character = character, workbench = workbench, spriteName = spriteName,
        charData = character and character:getModData() or {},
        knownInv = knownInv or {}, knownToys = knownToys or {},
        skill = WB.skillLevel(character),
        tab = tab or "research",
        r = { left = 1, mid = 1 }, p = { left = 1, mid = 1 },
        cache = {},
    }
    s.gates = WB.gates(character, s.knownInv, s.knownToys)
    -- the mod's first category: Gadgets when any gadget is known, else the first toy's
    local groups = WB.groups(s.knownInv, s.knownToys)
    s.groups = groups
    if s.tab == "research" and not s.gates.research and s.gates.production then s.tab = "production" end
    if s.tab == "production" and not s.gates.production and s.gates.research then s.tab = "research" end
    return s
end

function WB.pick(s, tab) return (tab or s.tab) == "research" and s.r or s.p end

--- The tab's lists and the picked one's details (made again only after a pick changes).
function WB.view(s, tab)
    tab = tab or s.tab
    local c = s.cache[tab]
    if c then return c end
    c = { left = {}, mid = {} }
    local pk = WB.pick(s, tab)
    if tab == "research" then
        for i, inv in ipairs(s.knownInv) do
            local tex, name = WB.invTexText(inv)
            c.left[i] = { text = name, tex = tex, inv = inv }
        end
        local inv = s.knownInv[pk.left]
        if inv then c.mid = WB.improvements(s.character, s.charData, inv) end
        local row = c.mid[pk.mid]
        if inv and row then c.info = WB.researchInfo(s.character, s.charData, inv, row, s.skill) end
    else
        for i, g in ipairs(s.groups) do
            c.left[i] = { text = getText("ContextMenu_Inventions_" .. g), tex = texOf(WB.GROUP_ICONS[g]), group = g }
        end
        local g = s.groups[pk.left]
        if g then c.mid = WB.products(s.charData, g, s.knownInv, s.knownToys) end
        local row = c.mid[pk.mid]
        if row then c.info = WB.productionInfo(s.charData, row, s.skill) end
    end
    s.cache[tab] = c
    return c
end

function WB.dirty(s, tab) s.cache[tab or s.tab] = nil end

--- Picks a row of the left list (a gadget or a category): the middle starts at its first row.
function WB.pickLeft(s, i)
    local pk = WB.pick(s)
    if pk.left == i then return false end
    pk.left, pk.mid = i, 1
    WB.dirty(s)
    return true
end

function WB.pickMid(s, i)
    local pk = WB.pick(s)
    if pk.mid == i then return false end
    pk.mid = i
    WB.dirty(s)
    return true
end

--- Switches tabs. Going from a gadget to the other tab opens the same gadget there.
function WB.setTab(s, tab)
    if s.tab == tab or not s.gates[tab] then return false end
    local from = WB.view(s)
    local fromPk = WB.pick(s)
    local name = nil
    if s.tab == "research" then
        local inv = s.knownInv[fromPk.left]
        name = inv and inv.invName
    else
        local row = from.mid[fromPk.mid]
        if row and string.sub(tostring(row.iso or ""), 1, 3) == "inv" then name = row.inv end
    end
    s.tab = tab
    if name then
        if tab == "research" then
            for i, inv in ipairs(s.knownInv) do
                if inv.invName == name and s.r.left ~= i then s.r.left, s.r.mid = i, 1; WB.dirty(s, "research") end
            end
        else
            for i, g in ipairs(s.groups) do
                if g == "Gadgets" then
                    if s.p.left ~= i then s.p.left = i; WB.dirty(s, "production") end
                    for j, row in ipairs(WB.view(s, "production").mid) do
                        if row.inv == name and s.p.mid ~= j then s.p.mid = j; WB.dirty(s, "production") end
                    end
                end
            end
        end
    end
    return true
end

--- Is the workbench taken (the mod keeps its Start off while it has an author)?
function WB.benchBusy(s)
    local ok, md = pcall(function() return s.workbench:getModData() end)
    return ok and md and md.author ~= nil and md.author ~= false
end

--- Can Start go, and if not, why (the mod's words where it has them).
function WB.startState(s)
    local c = WB.view(s)
    local research = s.tab == "research"
    local help = getText(research and "Tooltip_LSRSM_ResBtn" or "Tooltip_LSRSM_ProdBtn")
    if WB.benchBusy(s) then return false, WB.plain(getText("Tooltip_LSRSM_ResBtnOff_b")) end
    if not c.info then return false, WB.plain(getText("Tooltip_LSRSM_ResBtnOff_a")) end
    if not c.info.enable then return false, c.info.why or WB.plain(getText("Tooltip_LSRSM_ResBtnOff_a")) end
    return true, WB.plain(help)
end

-- the mod's "walked off or busy" (its menus close on it)
function WB.charGone(character)
    if not character then return true end
    local gone = false
    pcall(function()
        gone = (LSUtil.isCharBusy and LSUtil.isCharBusy(character)) or character:isAiming() or character:isPlayerMoving()
        -- (the keyboard is the first player's: split view's second player's window ignores it)
        if not gone and isKeyDown and character:getPlayerNum() == 0 then
            local core = getCore()
            gone = isKeyDown(core:getKey("Emote")) or isKeyDown(core:getKey("Shout"))
        end
    end)
    return gone and true or false
end

function WB.benchGone(workbench)
    if not workbench then return true end
    local ok, v = pcall(function() return LSUtil.isValidObj(workbench, "workbench") and LSUtil.isObjOnSqr(workbench) end)
    return not (ok and v)
end

--- The mod's start (its onInvPanelConfirmImprov / onInvPanelConfirmInv): the character walks to the workbench and the
--- work is set up there. tab: the tab Start was pressed on (the row is that tab's).
function WB.begin(s, row, tab)
    local character, workbench = s.character, s.workbench
    local research = (tab or s.tab) == "research"
    local workParams, cost
    if research then
        workParams = { 0, "Research", row.inv, row.iso, row.name, row.invLvl }
        cost = false
    else
        local data = row.data or {}
        workParams = { 0, "Production", data.invName, data.invType, data.invResult, data.level }
        cost = row.cost
    end
    local ok, err = pcall(function()
        if LSUtil.walkToFront(character, workbench) then
            local newID = LSInv.getNewID()
            if LSUtil.isValidObj(workbench, "workbench") and LSUtil.isObjOnSqr(workbench) then
                local spriteName = LSUtil.getObjSpriteName(workbench)
                if not LSInv.getWorkbenchEmptySprite(spriteName) then
                    ISTimedActionQueue.add(LSIWAddItems:new(character, workbench, { newID, workbench:getModData(), cost, spriteName, nil, workParams }))
                end
            end
        end
    end)
    if not ok then print("[ZeD] Lifestyle workbench: start failed: " .. tostring(err)) end
    return ok
end

--- The mod's question before a new project replaces the one the player is on (IGUI_Inventions_Abandon), as ZeD's
--- question. onYes runs on Yes. Returns the question (nil when it could not be asked).
function WB.askAbandon(character, onYes, backTo)
    if not (ISModalDialog and ISModalDialog.new) then return nil end
    local pn = character and character:getPlayerNum() or 0
    local function answer(_, button)
        if button and button.internal == "YES" then onYes() end
    end
    local ok, dlg = pcall(ISModalDialog.new, ISModalDialog, 0, 0, 320, 160, WB.plain(getText("IGUI_Inventions_Abandon")), true, nil,
        answer, pn)
    if not (ok and dlg) then return nil end
    dlg:initialise()
    dlg:addToUIManager()
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if jd and setJoypadFocus then
        setJoypadFocus(pn, dlg)
        -- (the question gives the pad back to what had it: the workbench window, when it asked)
        if backTo then dlg.prevFocus = backTo end
    end
    return dlg
end

-- ---------------------------------------------------------------------------
-- THE WINDOW
-- ---------------------------------------------------------------------------
ZeD_LSWorkbench = ZeD_Window:derive("ZeD_LSWorkbench")

function WB.title(workbench)
    local ok, name = pcall(LSUtil.getMoveableDisplayName, "Invention Workbench", workbench, "Invention", "Station")
    if ok and name and name ~= "" then return tostring(name) end
    return "Invention Workbench"
end

function ZeD_LSWorkbench:new(s)
    local o = ZeD_Window.new(self, 0, 0, 100, 100, WB.title(s.workbench))
    o.s = s
    o.player = s.character
    o.playerNum = s.character and s.character:getPlayerNum() or 0
    o.resizable = false
    o.pin = true
    o.anchorLeft, o.anchorRight, o.anchorTop, o.anchorBottom = true, false, true, false
    o.moveWithMouse = false
    o._scroll = { left = 0, mid = 0, info = 0 }
    o._infoTotal = 0
    o._foc = nil
    o._tick = 0
    return o
end

function ZeD_LSWorkbench:createChildren()
    ZeD_Window.createChildren(self)
    self.minimumWidth, self.minimumHeight = 0, 0
end

-- ---------------------------------------------------------------------------
-- LAYOUT (every frame, from the live tokens)
-- ---------------------------------------------------------------------------
function ZeD_LSWorkbench:layout()
    local T = ZeD.T
    local pad, gap = px(U.PAD), px(U.GAP)
    local w = px(U.W)
    local tb = self:titleBarHeight()
    local L = self._L or {}
    self._L = L
    L.pad = pad
    L.tabY, L.tabH = tb + pad, T.tabH
    L.colY = L.tabY + L.tabH + pad
    L.headH = fh(T.fontF1) + px(6)
    L.rowH = math.max(T.rowH, px(U.ICON) + px(4))
    L.listY = L.colY + L.headH
    L.listH = U.ROWS * L.rowH + 2 * px(1)
    local lx = pad
    local mx = lx + px(U.LEFT_W) + gap
    local ix = mx + px(U.MID_W) + gap
    L.box = {
        left = { x = lx, y = L.listY, w = px(U.LEFT_W), h = L.listH },
        mid = { x = mx, y = L.listY, w = px(U.MID_W), h = L.listH },
        info = { x = ix, y = L.listY, w = w - pad - ix, h = L.listH },
    }
    L.bandY = L.listY + L.listH + pad
    local h = L.bandY + ZeD.Molecules.bandH() + self:footerHeight()
    if self.width ~= w or self.height ~= h then self:setWidth(w); self:setHeight(h) end
    -- placed once: the middle of the player's own screen, kept on it
    if not self._placed then
        self._placed = true
        local pn = self.playerNum
        local sl, st = getPlayerScreenLeft(pn), getPlayerScreenTop(pn)
        local sw, sh = getPlayerScreenWidth(pn), getPlayerScreenHeight(pn)
        self:setX(sl + math.max(0, math.floor((sw - w) / 2)))
        self:setY(st + math.max(0, math.floor((sh - h) / 2)))
    end
end

-- a list's rows: the view inside its box, whether it scrolls
function ZeD_LSWorkbench:viewOf(key, n)
    local L = self._L
    local b = L.box[key]
    local hl = px(1)
    local v = { x = b.x + hl, y = b.y + hl, w = b.w - 2 * hl, h = b.h - 2 * hl }
    v.total = n * L.rowH
    v.scrolls = v.total > v.h
    v.sbw = ZeD.T.sp.scrollbarW
    v.rowW = v.scrolls and (b.w - v.sbw - hl) or v.w
    v.maxS = math.max(0, v.total - v.h)
    self._scroll[key] = math.max(0, math.min(self._scroll[key] or 0, v.maxS))
    return v
end

function ZeD_LSWorkbench:rowRect(key, i, n)
    local v = self:viewOf(key, n)
    return { x = v.x, y = v.y + (i - 1) * self._L.rowH - self._scroll[key], w = v.rowW, h = self._L.rowH }
end

function ZeD_LSWorkbench:showRow(key, i, n)
    local v = self:viewOf(key, n)
    local top = (i - 1) * self._L.rowH
    if top < self._scroll[key] then self._scroll[key] = top
    elseif top + self._L.rowH > self._scroll[key] + v.h then self._scroll[key] = top + self._L.rowH - v.h end
end

-- the details' scroll room
function ZeD_LSWorkbench:infoMax()
    local b = self._L.box.info
    return math.max(0, (self._infoTotal or 0) - (b.h - 2 * px(1)))
end

-- ---------------------------------------------------------------------------
-- THE CONTROLLER'S FOCUS
-- ---------------------------------------------------------------------------
-- _foc = { list = "left" | "mid", i = row } or { id = "tab1" | "tab2" | "info" | "cancel" | "start" }
local function focKey(f)
    if not f then return nil end
    if f.list then return "row:" .. f.list .. ":" .. tostring(f.i) end
    return "id:" .. tostring(f.id)
end

function ZeD_LSWorkbench:focusedKey() return self.joyfocus and focKey(self._foc) or nil end

-- the pad's pick follows its focus along the middle list (the details follow it)
function ZeD_LSWorkbench:followFocus()
    local f = self._foc
    if f and f.list == "mid" and WB.pickMid(self.s, f.i) then self._scroll.info = 0 end
end

-- the focus still on something there (a list that emptied hands it to the left list, then the tabs)
function ZeD_LSWorkbench:checkFocus()
    local f = self._foc
    if not f then return end
    local c = WB.view(self.s)
    if f.list then
        local n = #(c[f.list] or {})
        if n == 0 then
            self._foc = (f.list == "mid" and #c.left > 0) and { list = "left", i = WB.pick(self.s).left } or { id = "tab1" }
        elseif f.i > n then
            f.i = n
            self:followFocus()
        end
        return
    end
    local key = focKey(f)
    for _, st in ipairs(self._stops or {}) do if st.key == key then return end end
    local r = self._focRect
    if not r then return end
    local best, bd = nil, nil
    for _, st in ipairs(self._stops or {}) do
        local dx = (st.x + st.w / 2) - (r.x + r.w / 2)
        local dy = (st.y + st.h / 2) - (r.y + r.h / 2)
        local d = dx * dx + dy * dy
        if not bd or d < bd then best, bd = st, d end
    end
    if best then self._foc = best.foc; self:followFocus() end
end

-- the nearest stop in a direction: the ones in line first, the closest; else centre to centre, straight lines
-- preferred (the playlists' way)
local function nearest(stops, cur, dx, dy)
    if not cur then return nil end
    local cx, cy = cur.x + cur.w / 2, cur.y + cur.h / 2
    local best, bestScore, line, lineAlong, lineAcross = nil, nil, nil, nil, nil
    for _, h in ipairs(stops or {}) do
        local hx, hy = h.x + h.w / 2, h.y + h.h / 2
        local along = (hx - cx) * dx + (hy - cy) * dy
        local across = math.abs((hx - cx) * dy) + math.abs((hy - cy) * dx)
        if along > 2 then
            local ov
            if dx ~= 0 then ov = math.min(cur.y + cur.h, h.y + h.h) - math.max(cur.y, h.y)
            else ov = math.min(cur.x + cur.w, h.x + h.w) - math.max(cur.x, h.x) end
            if ov > 0 and (not lineAlong or along < lineAlong or (along == lineAlong and across < lineAcross)) then
                line, lineAlong, lineAcross = h, along, across
            end
            local score = along + across * 2.5
            if not bestScore or score < bestScore then best, bestScore = h, score end
        end
    end
    return line or best
end
WB.nearest = nearest

function ZeD_LSWorkbench:move(dx, dy)
    local f = self._foc
    local c = WB.view(self.s)
    if not f then
        self._foc = (#c.mid > 0) and { list = "mid", i = WB.pick(self.s).mid } or { list = "left", i = 1 }
        self:checkFocus(); self:followFocus(); return
    end
    local cur = self._focRect
    if f.list then
        local n = #(c[f.list] or {})
        self:showRow(f.list, f.i, n)
        cur = self:rowRect(f.list, f.i, n)
        if dy ~= 0 then
            local ni = f.i + dy
            if ni >= 1 and ni <= n then
                f.i = ni
                self:showRow(f.list, ni, n)
                self:followFocus()
                sound("UISelectListItem")
                return
            end
        end
    elseif f.id == "info" and dy ~= 0 then
        -- the details scroll under the pad, and it leaves them off their ends
        local old = self._scroll.info
        local new = math.max(0, math.min(self:infoMax(), old + dy * self._L.rowH * 2))
        if new ~= old then self._scroll.info = new; return end
    end
    local best = nearest(self._stops, cur, dx, dy)
    -- coming into the tabs from below lands on the open tab (the way a tab strip takes the focus)
    local onTab = f.id == "tab1" or f.id == "tab2"
    if best and not onTab and (best.foc.id == "tab1" or best.foc.id == "tab2") then
        local want = self.s.tab == "research" and "tab1" or "tab2"
        for _, st in ipairs(self._stops or {}) do if st.foc.id == want then best = st end end
    end
    -- coming into a list from outside it lands on its picked row (what is shown, and what A starts), not on the
    -- row nearest by place: the pick never changes by the way
    if best and best.foc.list and best.foc.list ~= f.list then
        local list = best.foc.list
        local n = #(c[list] or {})
        local pk = WB.pick(self.s)
        local i = math.max(1, math.min((list == "mid") and pk.mid or pk.left, n))
        self._foc = { list = list, i = i }
        self:showRow(list, i, n)
        sound("UISelectListItem")
        return
    end
    if best then
        self._foc = { list = best.foc.list, i = best.foc.i, id = best.foc.id }
        if best.foc.list then self:showRow(best.foc.list, best.foc.i, #(WB.view(self.s)[best.foc.list] or {})) end
        self:followFocus()
        sound("UISelectListItem")
    end
end

-- ---------------------------------------------------------------------------
-- DRAWING
-- ---------------------------------------------------------------------------
local function insetBox(p, x, y, w, h)
    local T = ZeD.T
    local b, bs = T.base, T.borderS
    p:drawRect(x, y, w, h, 1, b.r, b.g, b.b)
    p:drawRectBorder(x, y, w, h, bs.a or 1, bs.r, bs.g, bs.b)
    p:drawRect(x + px(1), y + px(1), w - 2 * px(1), px(1), 0.45, 0, 0, 0)
    p:drawRect(x + px(1), y + px(1), px(1), h - 2 * px(1), 0.45, 0, 0, 0)
end

local _fo = {}
local function focusOpts(self) _fo.win, _fo.pad, _fo.focused = self, true, true; return _fo end

-- one row: the pick's wash, the pointer's wash, the pad's mark, the picture, the words and a word at the right
local function drawRow(self, r, row, sel, hot, onF, meta)
    local T, A = ZeD.T, ZeD.Atoms
    local dim = row.hidden
    if sel then
        local ac = T.accent
        self:drawRect(r.x, r.y, r.w, r.h, (T.selectionA or 0.30) * (dim and T.disabledAlpha or 1), ac.r, ac.g, ac.b)
    end
    if hot then local hv = T.hover; self:drawRect(r.x, r.y, r.w, r.h, hv.a or 1, hv.r, hv.g, hv.b) end
    local swap = onF and ZeD.Focus.mark(self, r.x, r.y, r.w, r.h, focusOpts(self)) or false
    local alpha = dim and T.disabledAlpha or 1
    local x = r.x + px(6)
    local isz = px(U.ICON)
    local tex = texOf(row.tex or row.texture)
    if tex then
        self:drawTextureScaledAspect(tex, x, r.y + math.floor((r.h - isz) / 2), isz, isz, alpha, 1, 1, 1)
    end
    x = x + isz + px(6)
    local f2 = T.fontF2
    local room = r.x + r.w - px(8) - x
    if meta then
        local mw = tw(T.fontF3 or T.fontF1, meta)
        local mc = swap and T.textOnFocus or (T.textSec or T.textDim)
        local mf = T.fontF3 or T.fontF1
        self:drawText(meta, r.x + r.w - px(8) - mw, r.y + math.floor((r.h - fh(mf)) / 2), mc.r, mc.g, mc.b, (mc.a or 1) * alpha, mf)
        room = room - mw - px(8)
    end
    local c = swap and T.textOnFocus or T.text
    self:drawText(A.truncateText(tostring(row.text or ""), f2, math.max(px(10), room)), x, r.y + math.floor((r.h - fh(f2)) / 2),
        c.r, c.g, c.b, (c.a or 1) * alpha, f2)
end

function ZeD_LSWorkbench:drawList(key, rows, selI, metaOf, helpOf, mouse, mx, my, hits, stops)
    local b = self._L.box[key]
    local n = #rows
    local v = self:viewOf(key, n)
    insetBox(self, b.x, b.y, b.w, b.h)
    local f = self._foc
    local fk = self.joyfocus and f and f.list == key and f.i or nil
    self:setStencilRect(v.x, v.y, v.w, v.h)
    local sc = self._scroll[key]
    local first = math.max(1, math.floor(sc / self._L.rowH) + 1)
    for i = first, n do
        local r = { x = v.x, y = v.y + (i - 1) * self._L.rowH - sc, w = v.rowW, h = self._L.rowH }
        if r.y >= v.y + v.h then break end
        local hot = mouse and inRect(r, mx, my) and my >= v.y and my < v.y + v.h
        drawRow(self, r, rows[i], i == selI, hot, fk == i, metaOf and metaOf(rows[i]) or nil)
        local top, bot = math.max(r.y, v.y), math.min(r.y + r.h, v.y + v.h)
        if bot > top then
            hits[#hits + 1] = { x = r.x, y = top, w = r.w, h = bot - top, kind = "row", list = key, i = i }
            stops[#stops + 1] = { x = r.x, y = top, w = r.w, h = bot - top, key = "row:" .. key .. ":" .. i, foc = { list = key, i = i } }
        end
        if hot then
            local hp = helpOf and helpOf(rows[i])
            if hp and hp ~= "" then ZeD.Help.set(self, hp) end
        end
        if fk == i then self._focRect = { x = r.x, y = r.y, w = r.w, h = r.h } end
    end
    self:clearStencilRect()
    if n == 0 then ZeD.Molecules.drawEmptyLine(self, v.x + px(8), v.y + px(8), v.w - px(16), tr("UI_ZeD_LSWB_NoneHere")) end
    if v.scrolls then
        ZeD.Molecules.scrollBar(self, self, "lswb:" .. key, b.x + b.w - v.sbw, b.y, v.sbw, b.h, self._scroll[key], v.total,
            function(val) self._scroll[key] = val end, { step = self._L.rowH, view = v.h, inRight = true, inTop = true, inBottom = true })
    end
end

-- one line of facts: a picture, the words, then (at the right) a status square and the figure
local function drawFact(self, x, y, w, row)
    local T = ZeD.T
    local f2, f3 = T.fontF2, T.fontF3 or T.fontF2
    local h = math.max(fh(f2), fh(f3), px(16)) + px(4)
    local cx = x
    local tex = texOf(row.tex)
    if tex then
        local isz = px(16)
        self:drawTextureScaledAspect(tex, cx, y + math.floor((h - isz) / 2), isz, isz, 1, 1, 1, 1)
        cx = cx + isz + px(6)
    end
    local value = row.value and tostring(row.value) or nil
    local vw = value and tw(f3, value) or 0
    local right = x + w
    if value then
        local c = T.text
        self:drawText(value, right - vw, y + math.floor((h - fh(f3)) / 2), c.r, c.g, c.b, c.a or 1, f3)
        right = right - vw - px(6)
    end
    if row.dot then
        local sq = px(7)
        ZeD.Atoms.drawStatusDot(self, right - sq, y + math.floor((h - sq) / 2), row.dot, sq)
        right = right - sq - px(6)
    end
    local c = T.text
    self:drawText(ZeD.Atoms.truncateText(tostring(row.label or ""), f2, math.max(px(10), right - cx - px(4))), cx,
        y + math.floor((h - fh(f2)) / 2), c.r, c.g, c.b, c.a or 1, f2)
    return h
end

-- the right column: the picked one's details, scrolled when they run past the box
function ZeD_LSWorkbench:drawInfo(info, mouse, mx, my, stops)
    local T = ZeD.T
    local b = self._L.box.info
    insetBox(self, b.x, b.y, b.w, b.h)
    local hl = px(1)
    local v = { x = b.x + hl, y = b.y + hl, w = b.w - 2 * hl, h = b.h - 2 * hl }
    local scrolls = (self._infoTotal or 0) > v.h
    local sbw = T.sp.scrollbarW
    local ip = px(U.INFO_PAD)
    local x = v.x + ip
    local w = v.w - 2 * ip - (scrolls and sbw or 0)
    if not info then
        self._infoTotal = 0
        self._scroll.info = 0
        ZeD.Molecules.drawEmptyLine(self, v.x + px(8), v.y + px(8), v.w - px(16), tr("UI_ZeD_LSWB_PickOne"))
        return
    end
    self._scroll.info = math.max(0, math.min(self._scroll.info or 0, self:infoMax()))
    local top = v.y + ip - self._scroll.info
    local y = top
    self:setStencilRect(v.x, v.y, v.w, v.h)
    -- the title, with its picture
    local f4 = T.fontF4 or T.fontF2
    local tx = x
    local tex = texOf(info.tex)
    local th = math.max(fh(f4), px(24))
    if tex then
        self:drawTextureScaledAspect(tex, x, y + math.floor((th - px(24)) / 2), px(24), px(24), 1, 1, 1, 1)
        tx = x + px(24) + px(8)
    end
    local hc = T.textHead or T.text
    self:drawText(ZeD.Atoms.truncateText(tostring(info.title or ""), f4, math.max(px(10), x + w - tx)), tx, y + math.floor((th - fh(f4)) / 2),
        hc.r, hc.g, hc.b, hc.a or 1, f4)
    y = y + th + px(8)
    -- the words: what it is (a dim line for its kind or the category's note)
    local f2 = T.fontF2
    local lh = fh(f2)
    for _, p in ipairs(info.paras or {}) do
        local c = p.dim and (T.textSec or T.textDim) or T.text
        for _, line in ipairs(ZeD.Atoms.wrapText(p.text, f2, w)) do
            self:drawText(line, x, y, c.r, c.g, c.b, c.a or 1, f2)
            y = y + lh
        end
        y = y + px(6)
    end
    -- the facts (difficulty, level)
    for _, row in ipairs(info.facts or {}) do y = y + drawFact(self, x, y, w, row) end
    -- the sections (skills needed, costs, stats), each under its heading
    local f1 = T.fontF1
    for _, sec in ipairs(info.sections or {}) do
        y = y + px(8)
        self:drawText(tostring(sec.head or ""), x, y, hc.r, hc.g, hc.b, hc.a or 1, f1)
        y = y + fh(f1) + px(4)
        for _, row in ipairs(sec.rows or {}) do y = y + drawFact(self, x, y, w, row) end
        if sec.foot then
            local c = T.textSec or T.textDim
            for _, line in ipairs(ZeD.Atoms.wrapText(sec.foot, f1, w)) do
                self:drawText(line, x, y, c.r, c.g, c.b, c.a or 1, f1)
                y = y + fh(f1)
            end
        end
    end
    self:clearStencilRect()
    self._infoTotal = (y - top) + ip
    if (self._infoTotal or 0) > v.h then
        local total = self._infoTotal
        ZeD.Molecules.scrollBar(self, self, "lswb:info", b.x + b.w - sbw, b.y, sbw, b.h, self._scroll.info, total,
            function(val) self._scroll.info = val end, { step = self._L.rowH, view = v.h, inRight = true, inTop = true, inBottom = true })
        stops[#stops + 1] = { x = b.x, y = b.y, w = b.w, h = b.h, key = "id:info", foc = { id = "info" } }
        if self:focusedKey() == "id:info" then
            self._focRect = { x = b.x, y = b.y, w = b.w, h = b.h }
            ZeD.Focus.mark(self, b.x - px(2), b.y - px(2), b.w + px(4), b.h + px(4), focusOpts(self))
        end
    end
end

function ZeD_LSWorkbench:prerender()
    local T = ZeD.T
    self.minimumWidth, self.minimumHeight = 0, 0
    if self._done then return end
    self:layout()
    ZeD_Window.prerender(self)
    self.minimumWidth, self.minimumHeight = 0, 0
    local A, M = ZeD.Atoms, ZeD.Molecules
    local s = self.s
    local L = self._L
    local w = self.width
    local mx, my = self:getMouseX(), self:getMouseY()
    local mouse = not self.joyfocus and self:isMouseOver()
    local hits, stops = {}, {}
    self._hits, self._stops = hits, stops
    self._focRect = nil
    local fk = self:focusedKey()
    local c = WB.view(s)
    local pk = WB.pick(s)
    -- the two tabs (the line under them runs on to the right; the open one opens into the body)
    local x = L.pad
    local bw = T.line(T.borderW)
    local bc = T.borderS
    for n, tab in ipairs({ "research", "production" }) do
        local name = getText(tab == "research" and "ContextMenu_Inventions_Research" or "ContextMenu_Inventions_Production")
        local off = not s.gates[tab]
        local tabW = math.floor(tw(T.fontF2, A.textCase and A.textCase(name) or name) + T.sp.tabPadX * 2)   -- (as drawTab makes it)
        local hot = mouse and mx >= x and mx < x + tabW and my >= L.tabY and my < L.tabY + L.tabH
        local onF = fk == ("id:tab" .. n)
        local tw2 = M.drawTab(self, x, L.tabY, name, s.tab == tab, hot and not off, off, { focus = onF and focusOpts(self) or nil })
        local r = { x = x, y = L.tabY, w = tw2, h = L.tabH }
        hits[#hits + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, kind = "tab", tab = tab, disabled = off }
        stops[#stops + 1] = { x = r.x, y = r.y, w = r.w, h = r.h, key = "id:tab" .. n, foc = { id = "tab" .. n } }
        if onF then self._focRect = r end
        if hot and off then ZeD.Help.set(self, s.gates[tab .. "Why"]) end
        -- (neighbors share one upright line: the director's pick, Dec 24 2026. A tab that can't be opened yet draws its
        -- own edges dim, so the open tab's side is drawn again over it)
        if off and n > 1 then self:drawRect(x, L.tabY, bw, L.tabH, bc.a or 1, bc.r, bc.g, bc.b) end
        x = x + tw2 - bw
    end
    x = x + bw
    if x < w - L.pad then self:drawRect(x, L.tabY + L.tabH - bw, w - L.pad - x, bw, bc.a or 1, bc.r, bc.g, bc.b) end
    -- the column heads
    local research = s.tab == "research"
    local hc = T.textHead or T.text
    local f1 = T.fontF1
    local hy = L.colY + math.floor((L.headH - px(4) - fh(f1)) / 2)
    self:drawText(tr(research and "UI_ZeD_LSWB_Inventions" or "UI_ZeD_LSWB_Groups"), L.box.left.x, hy, hc.r, hc.g, hc.b, hc.a or 1, f1)
    self:drawText(tr(research and "UI_ZeD_LSWB_Improvements" or "UI_ZeD_LSWB_Projects"), L.box.mid.x, hy, hc.r, hc.g, hc.b, hc.a or 1, f1)
    -- the lists and the details
    self:drawList("left", c.left, pk.left, nil, function() return tr("UI_ZeD_LSWB_HelpPick") end, mouse, mx, my, hits, stops)
    local metaOf = research and function(row) return tostring(row.cur) .. "/" .. tostring(row.max) end or nil
    self:drawList("mid", c.mid, pk.mid, metaOf, function(row) return row.tipLine end, mouse, mx, my, hits, stops)
    self:drawInfo(c.info, mouse, mx, my, stops)
    -- the band: the time, then Cancel and Start (the main one last)
    local can, why = WB.startState(s)
    self._canStart, self._startWhy = can, why
    local list = {
        { label = getText("UI_Cancel"), id = "cancel", focus = (fk == "id:cancel") and focusOpts(self) or nil,
            hover = (not mouse) and false or nil },
        { label = getText("IGUI_Inventions_StartRes"), variant = "primary", id = "start", disabled = not can, help = why,
            focus = (fk == "id:start") and focusOpts(self) or nil, hover = (not mouse) and false or nil },
    }
    local status = c.info and c.info.time and tr("UI_ZeD_LSWB_Time", c.info.time) or nil
    local _, out = M.drawBand(self, 0, L.bandY, w, { buttons = list, win = self, status = status and { text = status } or nil })
    for i, k in ipairs({ "cancel", "start" }) do
        local rr = out and out.buttons and out.buttons[i]
        if rr then
            local off = (k == "start") and not can
            hits[#hits + 1] = { x = rr.x, y = rr.y, w = rr.w, h = rr.h, kind = "btn", id = k, disabled = off }
            if not off then stops[#stops + 1] = { x = rr.x, y = rr.y, w = rr.w, h = rr.h, key = "id:" .. k, foc = { id = k } } end
            if fk == ("id:" .. k) then self._focRect = { x = rr.x, y = rr.y, w = rr.w, h = rr.h } end
        end
    end
    self:checkFocus()
end

function ZeD_LSWorkbench:render() ZeD_Window.render(self) end

-- The pad's line: what A does on what it is on, then B. On a pad the help line shows these instead of the help
-- text, so where A does nothing (a shut tab, a row Start is off for) the reason leads, in plain words, cut to the
-- room the prompts leave it (measured as the line measures its pictures, so the cut note is never dropped whole).
local function padNote(self, note, prompts)
    if not note or note == "" then return end
    local room = ZeD.footerNoteRoom and ZeD.footerNoteRoom(self, prompts) or 0
    if room < px(40) then return end
    table.insert(prompts, 1, ZeD.Atoms.truncateText(WB.oneLine(note), ZeD.T.fontF2, room))
end

function ZeD_LSWorkbench:getFooterPrompts()
    if not self.joyfocus then return nil end
    local f = self._foc
    local s = self.s
    local out = {}
    local note = nil
    if f and f.list == "mid" then
        if self._canStart then out[#out + 1] = { glyph = "A", label = getText("IGUI_Inventions_StartRes") }
        else note = self._startWhy end
    elseif f and f.list == "left" then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Select") }
    elseif f and (f.id == "tab1" or f.id == "tab2") then
        local tab = (f.id == "tab1") and "research" or "production"
        if not s.gates[tab] then note = s.gates[tab .. "Why"]
        elseif s.tab ~= tab then out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Select") } end
    elseif f and f.id ~= "info" then
        out[#out + 1] = { glyph = "A", label = tr("UI_ZeD_Prompt_Press") }
    end
    out[#out + 1] = { glyph = "B", label = getText("UI_Cancel") }
    padNote(self, note, out)
    return out
end

-- ---------------------------------------------------------------------------
-- ACTING
-- ---------------------------------------------------------------------------
-- ZeD's question about the other project is up: the window waits (the mod's menus take no clicks while its panel
-- is up)
function ZeD_LSWorkbench:isAsking()
    local d = self._asking
    return d ~= nil and d.isVisible ~= nil and d:isVisible() and true or false
end

function ZeD_LSWorkbench:pressTab(tab)
    if self:isAsking() then return end
    if WB.setTab(self.s, tab) then
        sound("UIActivateButton")
        self._scroll.left, self._scroll.mid, self._scroll.info = 0, 0, 0
        local pk = WB.pick(self.s)
        local c = WB.view(self.s)
        self:showRow("left", pk.left, #c.left)
        self:showRow("mid", pk.mid, #c.mid)
    end
end

function ZeD_LSWorkbench:pressRow(list, i)
    if self:isAsking() then return end
    local s = self.s
    if list == "left" then
        if WB.pickLeft(s, i) then
            sound("UIActivateButton")
            self._scroll.mid, self._scroll.info = 0, 0
        end
    elseif list == "mid" then
        if WB.pickMid(s, i) then
            sound("UISelectListItem")
            self._scroll.info = 0
        end
    end
end

--- Start: the mod's checks, then its question when the player is on another project, then the work.
function ZeD_LSWorkbench:start()
    if self:isAsking() then return end
    local s = self.s
    local can = WB.startState(s)
    if not can then return end
    if WB.charGone(s.character) or WB.benchGone(s.workbench) then self:finish(); return end
    local c = WB.view(s)
    local row = c.mid[WB.pick(s).mid]
    if not row then return end
    -- (what Start does is fixed now: the row and the tab it was pressed on)
    local tab = s.tab
    sound("UIActivateButton")
    local invData = s.charData and s.charData.invData
    if invData and invData.lsWkID then
        local win = self
        self._asking = WB.askAbandon(s.character, function()
            win._asking = nil
            if win._done then return end
            -- (the mod's menu and its panel would have closed had the character walked off or the workbench gone)
            if WB.charGone(s.character) or WB.benchGone(s.workbench) then win:finish(); return end
            WB.begin(s, row, tab)
            win:finish()
        end, self.joyfocus and self or nil)
        if self._asking then return end
    end
    WB.begin(s, row, tab)
    self:finish()
end

function ZeD_LSWorkbench:pressButton(id)
    if self:isAsking() then return end
    if id == "cancel" then sound("UIActivateButton"); self:cancel()
    elseif id == "start" then self:start() end
end

--- Closes the window, and its question with it (as the mod's close() removes its panel); the controller goes back
--- where it was.
function ZeD_LSWorkbench:finish()
    if self._done then return end
    self._done = true
    -- (the question first: its destroy gives the pad back to this window, which then gives it on)
    local d = self._asking
    self._asking = nil
    if d and d.isVisible and d:isVisible() and d.destroy then pcall(function() d:destroy() end) end
    self:setVisible(false)
    self:removeFromUIManager()
    if WB.win[self.playerNum] == self then WB.win[self.playerNum] = nil end
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    if jd and jd.focus == self then
        local back = self.prevFocus
        if back and back.isVisible and not back:isVisible() then back = nil end
        jd.focus = back
        updateJoypadFocus(jd)
    end
end

function ZeD_LSWorkbench:cancel() self:finish() end
function ZeD_LSWorkbench:close() self:cancel() end

-- ---------------------------------------------------------------------------
-- MOUSE
-- ---------------------------------------------------------------------------
function ZeD_LSWorkbench:hitAt(x, y)
    for _, h in ipairs(self._hits or {}) do if inRect(h, x, y) then return h end end
    return nil
end

local function sameHit(a, b)
    if not (a and b) or a.kind ~= b.kind then return false end
    if a.kind == "row" then return a.list == b.list and a.i == b.i end
    if a.kind == "tab" then return a.tab == b.tab end
    return a.id == b.id
end

function ZeD_LSWorkbench:onMouseDown(x, y)
    if not self:getIsVisible() then return true end
    if self:isAsking() then return true end
    local cb = self:closeRect()
    if cb and inRect(cb, x, y) then return true end
    if y < self:titleBarHeight() then
        self.moving = true
        self:bringToTop()
        return true
    end
    self._down = self:hitAt(x, y)
    return true
end
function ZeD_LSWorkbench:onMouseDoubleClick(x, y) return self:onMouseDown(x, y) end

function ZeD_LSWorkbench:onMouseUp(x, y)
    self.moving = false
    local d = self._down
    self._down = nil
    if self:isAsking() then return true end
    local h = self:hitAt(x, y)
    if not (d and h and sameHit(d, h)) or h.disabled then return true end
    if h.kind == "btn" then self:pressButton(h.id)
    elseif h.kind == "tab" then self:pressTab(h.tab)
    elseif h.kind == "row" then self:pressRow(h.list, h.i) end
    return true
end

function ZeD_LSWorkbench:onMouseUpOutside(x, y) self.moving = false; self._down = nil; return true end

function ZeD_LSWorkbench:onMouseMove(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
    return true
end
function ZeD_LSWorkbench:onMouseMoveOutside(dx, dy)
    if self.moving then self:setX(self:getX() + dx); self:setY(self:getY() + dy) end
end

function ZeD_LSWorkbench:onMouseWheel(del)
    if self:isAsking() then return true end
    local mx, my = self:getMouseX(), self:getMouseY()
    local L = self._L
    if not L then return true end
    local step = ((del > 0) and 1 or -1) * L.rowH * 2
    local c = WB.view(self.s)
    for _, key in ipairs({ "left", "mid" }) do
        if inRect(L.box[key], mx, my) then
            local v = self:viewOf(key, #(c[key] or {}))
            self._scroll[key] = math.max(0, math.min(v.maxS, self._scroll[key] + step))
        end
    end
    if inRect(L.box.info, mx, my) then
        self._scroll.info = math.max(0, math.min(self:infoMax(), self._scroll.info + step))
    end
    return true
end

-- Escape: ZeD's key hook asks its takers (Overrides/Prompts.lua; a ZeD question on top answers it first), so the
-- window cancels and the pause menu stays shut
ZeD.EscapeTakers = ZeD.EscapeTakers or {}
-- (split view: Escape is the keyboard's, so only the first player's window takes it)
ZeD.EscapeTakers.lsWorkbench = function()
    local w = WB.win[0]
    if w and not w._done and w:isVisible() and not w:isAsking() then w:cancel(); return true end
    return false
end

function ZeD_LSWorkbench:update()
    ZeD_Window.update(self)
    if self._done then return end
    -- the mod's menus close when the character walks off, aims, shouts or gets busy, and when the workbench goes;
    -- also while its question about the other project is up (the mod's close() takes its panel with it; finish()
    -- shuts ZeD's question)
    -- (two counters that start over, not one that grows: Kahlua's % is not safe on large numbers)
    self._tick = (self._tick or 0) + 1
    self._benchTick = (self._benchTick or 0) + 1
    if self._tick >= WB.CLOSE_EVERY then
        self._tick = 0
        if WB.charGone(self.s.character) then self:finish(); return end
    end
    if self._benchTick >= WB.BENCH_EVERY then
        self._benchTick = 0
        if WB.benchGone(self.s.workbench) then self:finish(); return end
    end
    local jf = nil
    local jd = JoypadState and JoypadState.players and JoypadState.players[self.playerNum + 1]
    if jd and jd.focus == self then jf = jd end
    if WB.qaJoy then jf = WB.qaJoy end   -- (a test hook: the controller look without a controller)
    self.joyfocus = jf
    if jf and not self._foc then
        -- landing: the picked row of the middle list, what A starts (else the left list)
        local c = WB.view(self.s)
        self._foc = (#c.mid > 0) and { list = "mid", i = WB.pick(self.s).mid } or { list = "left", i = WB.pick(self.s).left }
        self:checkFocus()
    end
end

-- ---------------------------------------------------------------------------
-- CONTROLLER
-- ---------------------------------------------------------------------------
function ZeD_LSWorkbench:onGainJoypadFocus(jd) self.joyfocus = jd end
function ZeD_LSWorkbench:onLoseJoypadFocus(jd) self.joyfocus = nil end

function ZeD_LSWorkbench:pressFocus()
    local f = self._foc
    if not f then return end
    if f.list == "left" then
        self:pressRow("left", f.i)
    elseif f.list == "mid" then
        self:followFocus()
        self:start()
    elseif f.id == "tab1" then
        self:pressTab("research")
    elseif f.id == "tab2" then
        self:pressTab("production")
    elseif f.id == "cancel" or f.id == "start" then
        self:pressButton(f.id)
    end
end

function ZeD_LSWorkbench:onJoypadDown(button, jd)
    if ZeD.padStart and ZeD.padStart(button, jd, self.playerNum) then return end   -- (Start pauses: punch list 263)
    self.joyfocus = self.joyfocus or jd
    if self:isAsking() then return end
    if button == Joypad.AButton then
        self:pressFocus()
    elseif button == Joypad.BButton then
        sound("UIActivateButton")
        self:cancel()
    end
end
function ZeD_LSWorkbench:onJoypadDirUp() if not self:isAsking() then self:move(0, -1) end end
function ZeD_LSWorkbench:onJoypadDirDown() if not self:isAsking() then self:move(0, 1) end end
function ZeD_LSWorkbench:onJoypadDirLeft() if not self:isAsking() then self:move(-1, 0) end end
function ZeD_LSWorkbench:onJoypadDirRight() if not self:isAsking() then self:move(1, 0) end end

-- ---------------------------------------------------------------------------
-- OPENING
-- ---------------------------------------------------------------------------
--- Opens ZeD's workbench window on a tab ("research" or "production"). Takes the pad. A window already open for
--- the same workbench comes to the front on that tab.
function WB.open(character, workbench, spriteName, knownInv, knownToys, tab)
    if not (character and workbench) then return nil end
    local pn = character:getPlayerNum()
    local old = WB.win[pn]
    if old and not old._done then
        if old.s.workbench == workbench then
            old:pressTab(tab)
            old:bringToTop()
            return old
        end
        old:finish()
    end
    local s = WB.newState(character, workbench, spriteName, knownInv, knownToys, tab)
    if not (s.gates.research or s.gates.production) then return nil end
    local win = ZeD_LSWorkbench:new(s)
    win:initialise()
    win:instantiate()
    win:addToUIManager()
    win:setAlwaysOnTop(true)
    win:layout()
    WB.win[pn] = win
    local jd = JoypadState and JoypadState.players and JoypadState.players[pn + 1]
    if jd then
        win.prevFocus = jd.focus
        setJoypadFocus(pn, win)
    end
    return win
end

-- the mod's check before its menus open (its local isValidInteraction)
function WB.canOpen(character, workbench, spriteName)
    if not (character and workbench) then return false end
    local ok, v = pcall(function() return LSUtil.isValidObj(workbench, spriteName) and not LSUtil.isCharBusy(character) end)
    return ok and v and true or false
end

-- ---------------------------------------------------------------------------
-- HOOKING THE MOD
-- ---------------------------------------------------------------------------
-- Set-up for Inventing over a project the player is on: the mod's panel (LSInvForgetPanel) is ZeD's question. The
-- mod keeps the panel as InventionsMenu.workbench.invPanel and shuts it the next time the menu is built, so the
-- stand-in answers to that too. Its panel shut itself when the character walked or ran for more than 10 of its
-- updates, or (looked at every 100 updates) the workbench stopped being one or the character got busy: the question
-- does too, counted in the question's own updates, so at the pace the mod's panel kept.
WB.FORGET_WALK, WB.FORGET_EVERY = 10, 100

local function forgetWatch(stub)
    if not stub.dlg then return false end
    if not stub.parent then return true end
    local ch = stub.character
    local walking = false
    pcall(function() walking = ch and (ch:isWalking() or ch:IsRunning()) or false end)
    if walking then
        if stub.walkCount > WB.FORGET_WALK then return true end
        stub.walkCount = stub.walkCount + 1
    end
    -- (a counter that starts over: Kahlua's % is not safe on large numbers)
    stub.sanity = stub.sanity + 1
    if stub.sanity >= WB.FORGET_EVERY then
        stub.sanity = 0
        local ok, v = pcall(function()
            return LSUtil.isValidObj(stub.workbench, "Inv Workbench") and not LSUtil.isCharBusy(ch)
        end)
        if not (ok and v) then return true end
    end
    return false
end

local function wrapForget()
    local P = LSInvForgetPanel
    if not (P and type(P.new) == "function") or P._zedWB then return end
    local orig = P.new
    P._zedWB = orig
    P.new = function(cls, panel, character, workbench, workParams, ...)
        if not WB.inZeD() then return orig(cls, panel, character, workbench, workParams, ...) end
        local stub = { parent = panel, character = character, workbench = workbench, walkCount = 0, sanity = 0,
            params = { character = character, workbench = workbench, workParams = workParams } }
        local function shut()
            local d = stub.dlg
            stub.dlg = nil
            if d and d.isVisible and d:isVisible() then pcall(function() d:destroy() end) end
        end
        function stub:initialise() end
        function stub:addToUIManager()
            self.dlg = WB.askAbandon(character, function()
                self.dlg = nil
                local p = self.parent
                if p and p.onBeginInventOption then p.onBeginInventOption(false, self.params) end
            end)
            -- the watch rides on the question's own update (the mod's panel watched in its update)
            local d = self.dlg
            if d then
                local up = d.update
                local st = self
                d.update = function(dd, ...)
                    if up then up(dd, ...) end
                    if st.dlg == dd and forgetWatch(st) then st:close() end
                end
            end
        end
        function stub:setVisible(v) if not v then shut() end end
        function stub:removeFromUIManager() shut() end
        function stub:close() shut() end
        function stub:isVisible() return self.dlg ~= nil and self.dlg.isVisible ~= nil and self.dlg:isVisible() end
        return stub
    end
end

local function wrap()
    local W = InventionsMenu and InventionsMenu.workbench
    if not W then return end
    -- the workbench the menu is about (the mod keeps it in a local; its builder is called through the table)
    if type(W.doBuildMenu) == "function" and not W._zedWBBuild then
        local orig = W.doBuildMenu
        W._zedWBBuild = orig
        W.doBuildMenu = function(player, context, worldobjects, workbench, spriteName, ...)
            local pn = (type(player) == "number" and player) or (player and player.getPlayerNum and player:getPlayerNum()) or 0
            WB.ctx[pn] = { workbench = workbench, spriteName = spriteName }
            WB.lastPn = pn
            return orig(player, context, worldobjects, workbench, spriteName, ...)
        end
    end
    -- Research and Production open ZeD's window
    for name, tab in pairs({ onResearchUI = "research", onProductionUI = "production" }) do
        local mark = "_zedWB_" .. name
        if type(W[name]) == "function" and not W[mark] then
            local orig = W[name]
            W[mark] = orig
            W[name] = function(knownInventions, knownToys, ...)
                if WB.inZeD() then
                    -- (the player whose menu was clicked, for split screen: the game's menu and ZeD's both set it
                    -- just before the option runs; one who never built a workbench menu is not it)
                    local g = ISContextMenu and ISContextMenu.globalPlayerContext
                    local pn = (type(g) == "number" and WB.ctx[g] and g) or WB.lastPn or 0
                    local cx = WB.ctx[pn]
                    local character = getSpecificPlayer and getSpecificPlayer(pn)
                    if cx and character then
                        if not WB.canOpen(character, cx.workbench, cx.spriteName) then return end
                        if WB.open(character, cx.workbench, cx.spriteName, knownInventions, knownToys, tab) then return end
                    end
                end
                return orig(knownInventions, knownToys, ...)
            end
        end
    end
    wrapForget()
end
WB.wrap = wrap

pcall(wrap)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() pcall(wrap) end) end

return WB
