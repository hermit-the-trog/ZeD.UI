-- ZeD-UI/42/media/lua/client/ZeD/SkillsTab.lua
-- ============================================================================
-- SKILLS TAB — client; the Character window's Skills tab.
-- A 2-column skill grid, category-grouped, a ten-segment level bar on each
-- row (one segment per level), boost tags, and the Training materials book
-- list below. The layout follows the CharInfoOverhaul mod's XP screen.
-- The drawer widens to 480 design px for this tab (the per-tab drawer widths
-- in ZeD_CharacterWindow). A click on a row pins that skill to the title
-- bar; other mods add to the rows through ROW EXTRAS, below.
-- One thing to know: this file draws and stamps hit zones on the window
-- (win._skillRowZones, win._trainingGroupZones, win._skillsGridZone); the
-- clicks and the controller's stops that read them live in
-- ZeD_CharacterWindow.
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.SkillsTab = {}

-- The tab's data refreshes run on the clock, not on frames drawn: 15
-- and 30 frames are 250 and 500 ms at 60 FPS but run 2.4-4 times as often at 144-240 Hz. True once
-- periodMs has passed since owner[key] (or on the first call, or forced: the cache was dropped). The
-- runs keep a beat of periodMs; a forced run, or one after a gap (the tab not drawn, the section
-- scrolled away), starts the period again, as the frame count went back to 0. A window's first run starts at its
-- own phase (owner._zedPhase, shared by the tabs of one window), so windows opened together don't
-- refresh on the same frame. Only differences of the clock are taken (no %: it is past 2^31).
-- (the one copy now lives in ZeD_Refresh.lua R.due, where performance mode stretches the period, punch 292)
require "ZeD/ZeD_Refresh"
local dueMs = ZeD.Refresh.due

-- The controller's mark options for the element with this id: set only when the
-- window is the focused one, the controller is in use and that element has the focus.
local _focusOpts = {}
local function focusOf(win, id)
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.isFocused and F.isFocused(win, nil, id) then
        _focusOpts.win = win
        return _focusOpts
    end
    return nil
end

-- the pad's help balloon's row (ZeD.Atoms.padHelp; one table, refilled)
local _padR = {}
local function padRect(x, y, w, h)
    _padR.x, _padR.y, _padR.w, _padR.h = x, y, w, h
    return _padR
end

-- the footer help line's words for what the pointer is over
local function help(win, text)
    if ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end
end

-- ============================================================================
-- XP HELPERS (ported from vanilla ISSkillProgressBar)
-- ============================================================================

local function getPreviousXpLvl(perk, level)
    if level == 0 then return 0 end
    level = level - 1
    local prev = perk:getXp1()
    if level >= 1 then prev = prev + perk:getXp2() end
    if level >= 2 then prev = prev + perk:getXp3() end
    if level >= 3 then prev = prev + perk:getXp4() end
    if level >= 4 then prev = prev + perk:getXp5() end
    if level >= 5 then prev = prev + perk:getXp6() end
    if level >= 6 then prev = prev + perk:getXp7() end
    if level >= 7 then prev = prev + perk:getXp8() end
    if level >= 8 then prev = prev + perk:getXp9() end
    if level >= 9 then prev = prev + perk:getXp10() end
    return prev
end

-- ============================================================================
-- THE LEVEL BAR — the segments give the level at a glance.
-- Each row carries ten segments at its right, one per
-- level, the levels reached lit (ZeD.Atoms.drawSegFill): green, yellow for the
-- skill pinned to the title bar and for a maxed one (vanilla's gold). The XP
-- toward the next level is in the help line while the pointer is on the bar
-- ("Fitness 5, 40% to level 6") and in the title bar for a pinned skill.
-- ============================================================================

local function levelBarColor(T, level, pinned)
    if pinned or level >= 10 then return T.warning end
    return T.positive
end

--- The help line's words for a skill's level bar: "Fitness 5, 40% to level 6"; "Fitness 10" at the top
function ZeD.SkillsTab.barHelp(skill)
    if skill.level >= 10 then return ZeD.tr("UI_ZeD_Bar_Help", skill.name, skill.level) end
    return ZeD.tr("UI_ZeD_Skills_BarHelp", skill.name, skill.level,
        ZeD.Atoms.pctText(skill.xpProgress or 0), skill.level + 1)
end

-- ============================================================================
-- LEVEL BADGE DRAW HELPER
-- 20px rect with centered level number.
-- ============================================================================

local BADGE_W = 20

local function drawLevelBadge(panel, x, y, h, level, font, bw)
    local T = ZeD.T
    bw = bw or T.px(BADGE_W)
    local bgA = level > 0 and 0.25 or 0.12
    local bg = T.surf3
    panel:drawRect(x, y, bw, h, bgA, bg.r, bg.g, bg.b)

    local lvStr = tostring(level)
    local lvW = ZeD.TM:MeasureStringX(font, lvStr)
    local lvX = x + math.floor((bw - lvW) / 2)
    local lvY = y + math.floor((h - ZeD.TM:getFontHeight(font)) / 2)

    if level <= 0 then
        local c = T.textDim
        panel:drawText(lvStr, lvX, lvY, c.r, c.g, c.b, c.a * 0.7, font)
    else
        local c = T.text
        panel:drawText(lvStr, lvX, lvY, c.r, c.g, c.b, c.a, font)
    end
end

-- ============================================================================
-- BOOST TAG DRAW HELPER
-- Right-aligned tag showing "+75% XP" etc: the one tag look, with a positive square.
-- ============================================================================

-- A skill's name width in the row font, kept per scale (a row gives its bar's room to it)
local _skNameW, _skNameSig = {}, nil
local function skillNameW(name, font)
    local sig = ZeD.T.scale   -- (the number itself: a row asks two or three times a frame, c19-S4)
    if _skNameSig ~= sig then _skNameW = {}; _skNameSig = sig end
    local byF = _skNameW[font]
    if not byF then byF = {}; _skNameW[font] = byF end
    name = name or ""
    local w = byF[name]
    if not w then w = ZeD.TM:MeasureStringX(font, name); byF[name] = w end
    return w
end

-- One column when two would cut a name: true
-- when a column of the two-column grid, at the usual spacing and the bar at its least, is
-- narrower than the longest skill name needs. The one column then holds every name and its
-- full bar, and scrolls.
local function skillsOneColumn(cats, colW2, font)
    local T, A = ZeD.T, ZeD.Atoms
    local longest = 0
    for _, g in ipairs(cats or {}) do
        for _, s in ipairs(g.skills or {}) do
            local nw = skillNameW(s.name, font)
            if nw > longest then longest = nw end
        end
    end
    local barMin = math.min(A.rowBarW(), A.fillBarMinW(10))
    return colW2 - T.px(BADGE_W) - T.px(6) * 2 - T.px(4) - barMin < longest
end

-- A row's spacing: the bar gives way first, down to its least
-- (on the Deck's screen: 21 px, its ten 1-unit segments), but the two ~96u columns there leave a
-- name ~36u. When even the bar at its least leaves the longest name short, the level badge
-- closes to its number ("10" and 2u either side) and the spaces round the name to 3u, the
-- row's right margin to 2u. One choice for the whole grid, so the names stay in line.
local _skFit = {}
local function skillRowFit(columns, colW, barMin, font)
    local T = ZeD.T
    local longest = 0
    for c = 1, 2 do
        for _, g in ipairs(columns[c] or {}) do
            for _, s in ipairs(g.skills or {}) do
                local nw = skillNameW(s.name, font)
                if nw > longest then longest = nw end
            end
        end
    end
    local f = _skFit
    f.badge, f.gap, f.edge = T.px(BADGE_W), T.px(6), T.px(4)
    if colW - f.badge - f.gap * 2 - f.edge - barMin < longest then
        f.badge = math.min(f.badge, math.ceil(ZeD.TM:MeasureStringX(font, "10")) + T.px(4))
        f.gap, f.edge = T.px(3), T.px(2)
    end
    return f
end

-- a row tag's width with the gap after it: the tag as ZeD.Atoms.drawTag draws it (the status square
-- and the word; the old box's side padding is gone with the box, and measuring it left a hole
-- between the tag and the bar)
local function rowTagW(text)
    return ZeD.Atoms.tagW(text, true) + ZeD.T.sp.xs
end

-- a tag ending at x, centred on the row; returns its left edge (the name stops short of it)
local function drawRowTag(panel, x, y, rowH, text, color)
    local T = ZeD.T
    local tagH = T.px(16)
    local tx = x - rowTagW(text)
    ZeD.Molecules.drawTag(panel, tx, y + math.floor((rowH - tagH) / 2), text, color)
    return tx
end

-- the boost tag's words ("+100% XP")
local function boostText(boost)
    local pctStr = "75%"
    if boost == 2 then pctStr = "100%"
    elseif boost >= 3 then pctStr = "125%"
    end
    return ZeD.tr("UI_ZeD_Skills_Boost", pctStr)
end

-- ============================================================================
-- PERK LOOKUP CACHE — maps display name → PerkFactory.Perk for pin data
-- ============================================================================

-- A pin is kept by the perk's id ("Woodwork"), the same in every language; a name is only what the language shows.
-- A pin saved before that was kept by its shown name, mostly the English one, so the English names that differ
-- from their ids still find their perk (QA S15, Nov 27 2026)
local EN_PERK = {
    ["Carpentry"] = "Woodwork", ["Agriculture"] = "Farming", ["Running"] = "Sprinting", ["Survival"] = "Survivalist",
    ["First Aid"] = "Doctor", ["Long Blunt"] = "Blunt", ["Short Blunt"] = "SmallBlunt", ["Long Blade"] = "LongBlade",
    ["Short Blade"] = "SmallBlade", ["Electrical"] = "Electricity", ["Animal Care"] = "Husbandry",
    ["Knapping"] = "FlintKnapping", ["Blacksmithing"] = "Blacksmith", ["Welding"] = "MetalWelding",
    ["Smelting"] = "Melting", ["Lightfooted"] = "Lightfoot", ["Sneaking"] = "Sneak",
}
ZeD.SkillsTab._EN_PERK = EN_PERK   -- (the QA sims read it: ZeDUI/tools/qa/sk_fixes_sim.lua)

local _perkById, _perkByShown = nil, nil

-- (built once the game's perk list is filled: a list asked for too early would stay empty)
local function perkTables()
    if _perkById then return true end
    local n = 0
    pcall(function() n = PerkFactory.PerkList:size() end)
    if n <= 0 then return false end
    local byId, byShown = {}, {}
    for i = 0, n - 1 do
        local perk = PerkFactory.PerkList:get(i)
        byId[tostring(perk:getId())] = perk
        byShown[perk:getName()] = perk
    end
    _perkById, _perkByShown = byId, byShown
    return true
end

-- the perk a pin's key names: its id first, then the name this language shows, then an old English name
local function perkOf(key)
    if key == nil or not perkTables() then return nil end
    key = tostring(key)
    local perk = _perkById[key] or _perkByShown[key]
    if not perk and EN_PERK[key] then perk = _perkById[EN_PERK[key]] end
    return perk
end

--- True once the game's perks can be looked up (ZeD_Pins waits for it before it drops a stale pin).
function ZeD.SkillsTab.perksReady() return perkTables() end

--- The perk id ("Woodwork") a skill pin's key names (an id, a shown name or an old English name), or nil.
function ZeD.SkillsTab.perkIdOf(key)
    local perk = perkOf(key)
    return perk and tostring(perk:getId()) or nil
end

--- The name the language shows for a skill pin's key, or nil.
function ZeD.SkillsTab.shownName(key)
    local perk = perkOf(key)
    return perk and perk:getName() or nil
end

--- Returns live XP data for a pinned skill (called every frame from title bar). key: the perk's id, or a shown name.
function ZeD.SkillsTab.getPinData(playerObj, key)
    local perk = perkOf(key)
    if not perk then return nil end
    local perkType = perk:getType()
    if perkType == Perks.None then return nil end
    -- (the name is the one this language shows, found at draw: the pin keeps only the id)
    local perkName = perk:getName()
    local level = playerObj:getPerkLevel(perkType)
    if level >= 10 then
        return { name = perkName, level = 10, xpInLevel = 0, xpForLevel = 0, xpPct = 1.0 }
    end
    local totalXp = playerObj:getXp() and playerObj:getXp():getXP(perkType) or 0
    local prevXp = getPreviousXpLvl(perk, level)
    local xpInLevel = math.floor(totalXp - prevXp)
    local xpForLevel = math.floor(perk:getXpForLevel(level + 1))
    if xpForLevel <= 0 then xpForLevel = 1 end
    if xpInLevel < 0 then xpInLevel = 0 end
    return {
        name = perkName,
        level = level,
        xpInLevel = xpInLevel,
        xpForLevel = xpForLevel,
        xpPct = xpInLevel / xpForLevel,
    }
end

-- ============================================================================
-- DATA AGGREGATION
-- Iterates all perks, groups by parent category, computes XP progress.
-- ============================================================================

-- (Lifestyle: Hobbies, Dec 3 2026: the mod hides a skill of its own whose sandbox switch is off, in the game's Skills
-- page) a mod can hide a skill here too: ZeD.SkillsTab.hideHooks holds functions of the perk, true to leave it out.
-- A group left with no skills is left out with them.
ZeD.SkillsTab.hideHooks = ZeD.SkillsTab.hideHooks or {}
local function hiddenPerk(perk)
    for _, fn in ipairs(ZeD.SkillsTab.hideHooks) do
        local ok, hide = pcall(fn, perk)
        if ok and hide then return true end
    end
    return false
end

-- (1.2, Dec 12 2026) A mod that moves skills between groups, or hides some, on the game's Skills page does it in
-- ISCharacterInfo.loadPerk (Kaoe's Mod Patches: Science under Crafting, an Integrity group, the amputation skills
-- hidden). With such a mod's hand on it, the game's own function is asked once a game on a stand-in page, and the
-- groups it hands back are ZeD's: [perk id] = the group it is in; a skill not in them is left out. Nil: no mod's.
local _mg, _mgFn = nil, nil
local function modGroups()
    local fn = ISCharacterInfo and ISCharacterInfo.loadPerk
    if type(fn) ~= "function" then return nil end
    if _mgFn == fn then return _mg or nil end
    _mgFn, _mg = fn, false
    local SA = ZeD.StepAside
    if not (SA and SA.ownerOfFn and SA.ownerOfFn(fn)) then return nil end
    local ok, map = pcall(fn, { txtLen = 0 })
    if not ok or type(map) ~= "table" then
        print("[ZeD] Skills: a mod's skill groups (ISCharacterInfo.loadPerk): " .. tostring(map))
        return nil
    end
    local by = {}
    for parent, list in pairs(map) do
        if type(list) == "table" then
            for _, p in ipairs(list) do
                local okId, id = pcall(function() return tostring(p:getId()) end)
                if okId then by[id] = parent end
            end
        end
    end
    _mg = by
    return by
end
ZeD.SkillsTab._modGroups = modGroups   -- (the sim asks it)
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() _mg, _mgFn = nil, nil end) end

function ZeD.SkillsTab.gatherData(playerObj)
    local groupMap = {}
    local parentOrder = {}
    local mg = modGroups()

    for i = 0, PerkFactory.PerkList:size() - 1 do
        local perk = PerkFactory.PerkList:get(i)
        local parentType = perk:getParent()
        if mg then parentType = mg[tostring(perk:getId())] end
        if parentType and parentType ~= Perks.None and not hiddenPerk(perk) then
            if not groupMap[parentType] then
                local parentPerk = PerkFactory.getPerk(parentType)
                groupMap[parentType] = {
                    name     = parentPerk:getName(),
                    isPassive = parentPerk:isPassiv(),
                    skills   = {},
                }
                parentOrder[#parentOrder + 1] = parentType
            end

            local perkType = perk:getType()
            local level = playerObj:getPerkLevel(perkType)
            local xpProgress = 0

            if level >= 10 then
                xpProgress = 1.0
            elseif playerObj:getXp() then
                local totalXp = playerObj:getXp():getXP(perkType)
                local prevXp = getPreviousXpLvl(perk, level)
                local xpInLevel = totalXp - prevXp
                local xpForLevel = perk:getXpForLevel(level + 1)
                if xpForLevel <= 0 then xpForLevel = 1 end
                if xpInLevel < 0 then xpInLevel = 0 end
                if xpInLevel > xpForLevel then xpInLevel = xpForLevel end
                xpProgress = xpInLevel / xpForLevel
            end

            local boost = 0
            if playerObj:getXp() then
                boost = playerObj:getXp():getPerkBoost(perkType)
            end

            groupMap[parentType].skills[#groupMap[parentType].skills + 1] = {
                perk       = perk,      -- (the row extras read it: ZeD.SkillsTab.addExtras)
                name       = perk:getName(),
                level      = level,
                xpProgress = xpProgress,
                boost      = boost,
            }
        end
    end

    -- Sort: passive groups first, then alphabetical
    table.sort(parentOrder, function(a, b)
        local ga, gb = groupMap[a], groupMap[b]
        if ga.isPassive and not gb.isPassive then return true end
        if gb.isPassive and not ga.isPassive then return false end
        return ga.name < gb.name
    end)

    -- Sort skills within each group alphabetically
    for _, pt in ipairs(parentOrder) do
        table.sort(groupMap[pt].skills, function(a, b) return a.name < b.name end)
    end

    -- Build ordered category list + totals
    local categories = {}
    local totalSkills = 0
    local totalLevels = 0
    for _, pt in ipairs(parentOrder) do
        local grp = groupMap[pt]
        categories[#categories + 1] = grp
        for _, sk in ipairs(grp.skills) do
            totalSkills = totalSkills + 1
            totalLevels = totalLevels + sk.level
        end
    end

    return {
        categories  = categories,
        totalSkills = totalSkills,
        totalLevels = totalLevels,
    }
end

-- ============================================================================
-- TRAINING MATERIALS — the skill book catalog
-- Groups ALL literature by trained skill. Four statuses: read/reading/collected/missing.
-- Static catalog cached at module level (script items never change mid-game).
-- ============================================================================

local _tmCatalog = nil  -- built once from getScriptManager():getAllItems()

local function buildTMCatalog()
    if _tmCatalog then return _tmCatalog end
    _tmCatalog = {}

    local allItems = getScriptManager():getAllItems()
    for i = 0, allItems:size() - 1 do
        local item = allItems:get(i)
        if item:isItemType(ItemType.LITERATURE) then
            local skillTrained = item:getSkillTrained()
            if skillTrained and skillTrained ~= "" and SkillBook[skillTrained] then
                if not _tmCatalog[skillTrained] then
                    _tmCatalog[skillTrained] = { label = skillTrained, items = {} }
                end
                -- (lvl orders the volumes; maxLvl is the game's known-by-level rule, ISLiteratureUI.lua:91)
                local lvl, maxLvl = 0, 99
                pcall(function() lvl = item:getLevelSkillTrained() or 0 end)
                pcall(function() maxLvl = item:getMaxLevelTrained() or 99 end)
                _tmCatalog[skillTrained].items[#_tmCatalog[skillTrained].items + 1] = {
                    title    = item:getDisplayName(),
                    fullName = item:getFullName(),
                    numPages = item:getNumberOfPages() or 0,
                    lvl      = lvl,
                    maxLvl   = maxLvl,
                }
            end
        end
    end

    -- Convert to sorted list, assign volume numbers, strip redundant skill prefix
    local volNumerals = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" }
    local list = {}
    for _, v in pairs(_tmCatalog) do
        -- (volumes in the order of the level each book starts training at, as the game reads them: by title the
        -- numbers followed the alphabet) (QA S25, Nov 27 2026)
        table.sort(v.items, function(a, b)
            if a.lvl ~= b.lvl then return a.lvl < b.lvl end
            return a.title < b.title
        end)
        -- the names a title may begin with: the one this language shows for the skill, then its id
        local heads = { ZeD.SkillsTab.perkName(v.label), v.label }
        for i, entry in ipairs(v.items) do
            entry.volume = volNumerals[i] or tostring(i)
            -- Strip skill name prefix + any roman numeral/number + colon/dash
            -- e.g. "Trapping III: Expert Trapping" → "Expert Trapping"
            -- e.g. "Cooking for Beginners" with skill "Cooking" → "for Beginners"
            local clean = entry.title
            -- (a title's own head, "<name> <numeral>:", whatever name it starts with: the skill's id is not what the
            -- title says, "Agriculture I:" for Farming, so 40 titles kept their numeral before the Vol.) (QA S25,
            -- Nov 27 2026)
            local stripped = clean:match("^[^:]-%s+[IVXLC]+%s*:%s*(.+)$")
            for _, hd in ipairs(heads) do
                if stripped then break end
                if hd and hd ~= "" then
                    local esc = (string.gsub(hd, "(%W)", "%%%1"))
                    stripped = clean:match("^" .. esc .. "[:%s%-]+%s*(.+)$") or clean:match("^" .. esc .. "%s+(.+)$")
                end
            end
            if stripped and stripped ~= "" then
                -- Capitalize first letter
                entry.shortTitle = ZeD.upper(stripped:sub(1, 1)) .. stripped:sub(2)
            else
                entry.shortTitle = clean
            end
        end
        list[#list + 1] = v
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    _tmCatalog = list
    return _tmCatalog
end

-- The catalog reads every item script there is (thousands with mods): built on the third tick of a game, behind the
-- game's own first frames, not on the frame the Skills tab first opens. After OnGameStart, so what mods change there
-- is in it. (Dec 22 2026, the hunt for long frames)
if Events and Events.OnGameStart and Events.OnTick then
    local ticks = 0
    local function warm()
        ticks = ticks + 1
        if ticks < 3 then return end
        Events.OnTick.Remove(warm)
        -- (one that failed half way is not kept: the tab builds it again and says why, as before)
        if not pcall(buildTMCatalog) then _tmCatalog = nil end
    end
    Events.OnGameStart.Add(function() ticks = 0; if not _tmCatalog then Events.OnTick.Add(warm) end end)
end

-- a skill id from the skill-book catalog ("Cooking") as the game names it in the
-- player's language; the id itself when the game has no perk for it
function ZeD.SkillsTab.perkName(skillId)
    local ok, name = pcall(function()
        return PerkFactory.getPerk(SkillBook[skillId].perk):getName()
    end)
    if ok and name and name ~= "" then return name end
    return skillId
end

-- the Training materials rows in the order of the names they show, any case (the catalog is in the
-- skills' ids' order, and an id is not the name: Farming showed as Agriculture between Electrical
-- and First Aid, Husbandry as Animal Care after Glassmaking)
local function byShownName(a, b)
    if a.sortKey ~= b.sortKey then return a.sortKey < b.sortKey end
    return a.label < b.label
end

function ZeD.SkillsTab.gatherTrainingData(playerObj)
    local catalog = buildTMCatalog()

    -- Build inventory lookup for "collected" status. Walks into bags too: a plain loop over a stack of containers
    -- (the main inventory first, then each InventoryContainer item's own inventory) (beast W17)
    local inventoryHas = {}
    local inv = playerObj:getInventory()
    if inv then
        local stack = { inv }
        local seen = 0
        while #stack > 0 and seen < 200 do   -- 200 containers is a safety stop
            local cont = table.remove(stack)
            seen = seen + 1
            local items = cont:getItems()
            for i = 0, items:size() - 1 do
                local it = items:get(i)
                inventoryHas[it:getFullType()] = true
                if instanceof(it, "InventoryContainer") then
                    local sub = it:getInventory()
                    if sub then stack[#stack + 1] = sub end
                end
            end
        end
    end

    -- (the sandbox's MetaKnowledge read as the game's Literature list reads it: at 3 a book not known is left out
    -- of the list, ISLiteratureUI.lua:78, 124) (QA S24, Nov 27 2026)
    local hideUnknown = false
    pcall(function() hideUnknown = getSandboxOptions():getOptionByName("MetaKnowledge"):getValue() == 3 end)

    -- Evaluate status per book
    local groups = {}
    for _, catGroup in ipairs(catalog) do
        local books = {}
        -- (the skill's level: the game counts a book known once its last level is at most one past it, read or
        -- not, ISLiteratureUI.lua:91; Carpentry 10 showed its five books as not found) (QA S23, Nov 27 2026)
        local skLvl = -1
        pcall(function() skLvl = playerObj:getPerkLevel(SkillBook[catGroup.label].perk) or -1 end)
        for _, entry in ipairs(catGroup.items) do
            local status = "missing"
            local numPages = entry.numPages
            local readPages = playerObj:getAlreadyReadPages(entry.fullName) or 0

            if numPages > 0 and readPages >= numPages then
                status = "read"
            elseif playerObj:getAlreadyReadBook():contains(entry.fullName) then
                status = "read"
            elseif skLvl >= 0 and (entry.maxLvl or 99) <= skLvl + 1 then
                status = "read"
            elseif readPages > 0 then
                status = "reading"
            elseif inventoryHas[entry.fullName] then
                status = "collected"
            end

            if status == "read" or not hideUnknown then
                books[#books + 1] = {
                    title      = entry.shortTitle or entry.title,
                    volume     = entry.volume or nil,
                    status     = status,
                }
            end
        end
        -- (a skill with no book the game would list has no row)
        if #books > 0 then
            local disp = ZeD.SkillsTab.perkName(catGroup.label)
            groups[#groups + 1] = {
                label = catGroup.label,                                   -- the skill id: expand keys
                disp  = disp,                                             -- what the row shows
                sortKey = string.lower(disp),                             -- (its place in the list)
                items = books,
            }
        end
    end
    table.sort(groups, byShownName)

    return groups
end

-- ============================================================================
-- ROW EXTRAS -- the general way for another mod's support file
-- (ModSupport/<mod id>.lua) to add to the skill grid without touching this
-- file again. Nothing here draws anything until an extra is added, so the tab
-- is exactly as built without one. An extra is a table:
--   laneH   design px each skill row grows by, for a strip in its own lane
--           under the row (the row keeps its level bar above it); the strip is
--           the standard framed bar, ZeD.Atoms.fillBarCompactH (8u) tall, so ask for 10
--   lane(playerObj, perk, level, xpProgress)
--           -> nil, or { span = 0..1 of the row's width, segs = { { share = 0..1,
--              color = {r,g,b} }, ... } }: drawn left to right in the lane
--   headHeight(win, w) / drawHead(panel, win, x, y, w)
--           a block at the top of the tab's scroll (above the grid; it goes
--           with the grid when the header folds it away)
--   card(playerObj, perk, skill)
--           -> nil, or { label = "Heading", lines = { { color = {r,g,b} | nil,
--              text = "...", value = "...", total = true | nil } }, note = "..." }:
--              the row's hover card (mouse over a row, or the controller's
--              focus on it) shows the skill's level and these lines
--   tag(playerObj, perk, skill)          (Clear Skill Sheet's support answers it)
--           -> nil, or { text = "...", color = {r,g,b} }: a row tag beside the
--              boost tag, left of it — never in its place; the first extra
--              that answers wins
--   cardLines(playerObj, perk, skill)    (Clear Skill Sheet's support answers it)
--           -> nil, or a list of lines as card's: added under any extra's card
--              lines, and a card of their own when no extra has one
--   A key or button in the head block (drawHead) registers itself as a stop with
--   ZeD.SkillsTab.stampStop(win, id, x, y, w, h, onPress): the mouse press and the
--   controller's A both run onPress, and the controller's focus walks to it.
-- First used by ModSupport/SkillRecoveryJournal.lua; ExpRecovery.lua and
-- Clear_SkillSheet.lua add theirs the same way.
-- ============================================================================
ZeD.SkillsTab.extras = ZeD.SkillsTab.extras or {}

--- Register a stop in the head block for this frame (call it from drawHead). The
--- tab clears the list at the start of each frame, so a stop the block stops
--- drawing goes away. Returns the stop's controller mark options when it has the focus, else nil.
function ZeD.SkillsTab.stampStop(win, id, x, y, w, h, onPress)
    local list = win._skillsStops
    if not list then list = { n = 0 }; win._skillsStops = list end
    local n = list.n + 1
    local s = list[n]
    if not s then s = {}; list[n] = s end
    s.id, s.x, s.y, s.w, s.h, s.onPress = id, x, y, w, h, onPress
    list.n = n
    local F = ZeD.Input and ZeD.Input.Focus
    if F and F.isFocused and F.isFocused(win, nil, "skills:stop:" .. tostring(id)) then
        return { win = win }
    end
    return nil
end

--- A press at (x, y) in the drawer: runs the stop under it. True when one took it.
function ZeD.SkillsTab.onClick(win, x, y)
    local list = win._skillsStops
    if not list then return false end
    local v = win._skillsHoverView
    for i = 1, list.n do
        local s = list[i]
        if x >= s.x and x <= s.x + s.w and y >= s.y and y <= s.y + s.h
           and (not v or (y >= v.y and y <= v.y + v.h)) then
            if s.onPress then s.onPress(win) end
            return true
        end
    end
    return false
end

--- Add a mod's extra (the table above) under its id; adding the same id again replaces it in place.
function ZeD.SkillsTab.addExtras(id, def)
    for i, e in ipairs(ZeD.SkillsTab.extras) do
        if e.id == id then ZeD.SkillsTab.extras[i] = def; def.id = id; return end
    end
    def.id = id
    ZeD.SkillsTab.extras[#ZeD.SkillsTab.extras + 1] = def
end

-- design px the rows grow by (the largest lane any extra asks for)
local function extrasLaneH()
    local h = 0
    for _, e in ipairs(ZeD.SkillsTab.extras) do
        if e.laneH and e.laneH > h then h = e.laneH end
    end
    return h
end

-- The extras' blocks' heights at width w, together; each one is kept for the draw in the frame
-- (win._skillsExtraH, one table refilled), which asks no extra again: an extra's height can be dear
-- (Skill Recovery Journal's looks for the journal in every bag the character carries).
local function extrasHeadH(win, w)
    local hs = win._skillsExtraH
    if not hs then hs = {}; win._skillsExtraH = hs end
    local extras = ZeD.SkillsTab.extras
    local h = 0
    for i, e in ipairs(extras) do
        local eh = 0
        if e.headHeight then
            local ok, v = pcall(e.headHeight, win, w)
            if ok and v then eh = v end
        end
        hs[i] = eh
        h = h + eh
    end
    for i = #extras + 1, #hs do hs[i] = nil end
    return h
end

-- The strip in a row's lane: the standard framed strip (a dark well, a 1u frame), the
-- extra's segments inside it, flat and solid (the length the extra asks for, split by its shares)
local function drawLane(panel, x, y, w, playerObj, skill)
    local T, A = ZeD.T, ZeD.Atoms
    for _, e in ipairs(ZeD.SkillsTab.extras) do
        if e.lane and skill.perk then
            local ok, L = pcall(e.lane, playerObj, skill.perk, skill.level, skill.xpProgress)
            if ok and L and L.segs then
                local h = A.fillBarCompactH()
                A.drawSmoothBar(panel, x, y, w, 0, false, nil, h)   -- the well and the frame
                local bw = T.hair
                local innerW = w - bw * 2
                local span = math.floor(innerW * math.max(0, math.min(1, L.span or 1)))
                local sx = x + bw
                for i, sg in ipairs(L.segs) do
                    local sw = math.max(1, math.floor(span * (sg.share or 0) + 0.5))
                    if i == #L.segs then sw = math.max(1, x + bw + span - sx) end
                    if sg.share and sg.share > 0 then
                        local c = sg.color
                        panel:drawRect(sx, y + bw, sw, h - bw * 2, 1, c.r, c.g, c.b)
                        sx = sx + sw
                    end
                end
                return
            end
        end
    end
end

-- A row's tag from an extra (beside the boost tag), or nil.
local function extrasTag(playerObj, skill)
    if not skill.perk then return nil end
    for _, e in ipairs(ZeD.SkillsTab.extras) do
        if e.tag then
            local ok, t = pcall(e.tag, playerObj, skill.perk, skill)
            if ok and t and t.text then return t end
        end
    end
    return nil
end
ZeD.SkillsTab.extrasTag = extrasTag   -- (the QA scripts in ZeDUI/tools/qa read it)

-- A row's tags, the one next to the bar first: the boost tag (the skill's boost), then
-- an extra's tag beside it. Each { text = "...", color = {r,g,b} | nil, boost = true | nil }.
function ZeD.SkillsTab.rowTags(playerObj, skill)
    local out = {}
    if skill.boost and skill.boost > 0 then
        out[1] = { text = boostText(skill.boost), color = ZeD.T and ZeD.T.positive, boost = true }
    end
    local xtag = extrasTag(playerObj, skill)
    if xtag then out[#out + 1] = xtag end
    return out
end

-- Draw a row's tags right to left from x (the bar's left edge); returns where the name must
-- stop. A tag after the first is drawn only while the name keeps minNameW of room (at the
-- least "A...", the rule the bar follows).
local function drawRowTags(panel, playerObj, skill, x, y, rowH, nameX, minNameW)
    local T = ZeD.T
    local nameR = x
    local at = x - T.px(2)
    -- (ZeD.SkillsTab.rowTags' tags in its order, walked without building its list: rows draw every frame)
    local first = true
    if skill.boost and skill.boost > 0 then
        at = drawRowTag(panel, at, y, rowH, boostText(skill.boost), T.positive)
        nameR = at
        first = false
    end
    local xtag = extrasTag(playerObj, skill)
    if xtag and (first or at - rowTagW(xtag.text) - nameX >= minNameW) then
        at = drawRowTag(panel, at, y, rowH, xtag.text, xtag.color or T.positive)
        nameR = at
    end
    return nameR
end
ZeD.SkillsTab._drawRowTags = drawRowTags   -- (the QA sims draw it: ZeDUI/tools/qa/compat_r6_sim.lua)

-- The row's hover card (the shared detail card): the skill's name as its title, its
-- level, then the first extra's lines and every extra's cardLines. nil when no extra
-- has anything for the skill.
local function skillCard(win, skill)
    if not (skill and skill.perk) then return nil end
    local card = nil
    local foot = nil
    for _, e in ipairs(ZeD.SkillsTab.extras) do
        if e.card and not card then
            local ok, c = pcall(e.card, win._playerObj, skill.perk, skill)
            if ok and c then card = c end
        end
        if e.cardLines then
            local ok, ls = pcall(e.cardLines, win._playerObj, skill.perk, skill)
            if ok and ls and #ls > 0 then
                foot = foot or {}
                for _, ln in ipairs(ls) do foot[#foot + 1] = ln end
            end
        end
    end
    if not card and not foot then return nil end
    card = card or { lines = {} }
    ZeD.SkillsTab._cardShown = skill.name   -- (the QA scripts read which card is up)
    local T = ZeD.T
    local sub
    if skill.level >= 10 then
        sub = ZeD.tr("UI_ZeD_Skills_CardMax", skill.level)
    else
        local pd = ZeD.SkillsTab.getPinData(win._playerObj, skill.name)
        sub = ZeD.tr("UI_ZeD_Skills_CardLevel", skill.level, pd and pd.xpInLevel or 0, pd and pd.xpForLevel or 0, skill.level + 1)
    end
    local lines = { { text = sub, font = "F2", color = T.textDim } }
    if card.label and card.label ~= "" then
        lines[#lines + 1] = { text = ZeD.textCase(card.label), font = "F2", color = T.textDim }
    end
    for _, ln in ipairs(card.lines or {}) do
        local text = ln.text or ""
        if ln.value then text = ZeD.tr("UI_ZeD_Skills_CardLine", text, ln.value) end
        lines[#lines + 1] = { text = text, font = ln.total and "F3" or "F2" }
    end
    for _, ln in ipairs(foot or {}) do
        local text = ln.text or ""
        if ln.value then text = ZeD.tr("UI_ZeD_Skills_CardLine", text, ln.value) end
        lines[#lines + 1] = { text = text, font = ln.total and "F3" or "F2" }
    end
    if card.note and card.note ~= "" then
        lines[#lines + 1] = { text = card.note, font = "F2", color = T.textDim }
    end
    return { title = skill.name, lines = lines, maxW = 260 }
end
ZeD.SkillsTab._skillCard = skillCard   -- (the QA sims read it: ZeDUI/tools/qa/compat_r6_sim.lua)

-- A row extra's card points at its row from beside it (the rows are a column). (Nov 14 2026, punch list 230: the
-- controller's focused row asks the window's overlay too, after the pad's rest; the card layer that drew it at once
-- on the window is gone.)
local SKILL_SIDE = { side = "right" }
local SKILL_SIDE_PAD = { side = "right", pad = true }

-- ============================================================================
-- COLUMN HEIGHT MEASUREMENT
-- Measures the total pixel height a column of groups would consume.
-- ============================================================================

local function measureColumnHeight(colGroups, rowH, headerH, groupGap, rowGap)
    local totalH = 0
    for _, group in ipairs(colGroups) do
        totalH = totalH + headerH  -- header + rule
        totalH = totalH + #group.skills * (rowH + rowGap)
        totalH = totalH + groupGap
    end
    return totalH
end

-- ============================================================================
-- TRAINING MATERIALS — MEASUREMENT & RENDERING
-- Collapsed row: [chevron] [skill label] [status dots...]
-- Expanded row:  [badge pill] [book title]
-- Four statuses: read (green), reading (yellow), collected (red), missing (ghost)
-- ============================================================================

-- Status → token mapping (resolved at render time from ZeD.T)
-- Dot colors come from theme tokens; badge uses A.drawBadge variants.
local TM_STATUS_MAP = {
    read      = { token = "positive", variant = "positive", key = "UI_ZeD_Skills_StatusRead" },
    reading   = { token = "warning",  variant = "warning",  key = "UI_ZeD_Skills_StatusReading" },
    collected = { token = "danger",   variant = "danger",   key = "UI_ZeD_Skills_StatusCollected" },
    missing   = { token = "textDim",  variant = "neutral",  key = "UI_ZeD_Skills_StatusMissing", ghost = true },
}

local TM_DOT_GAP   = 4
local TM_DETAIL_PAD = 26

-- The tab's hit zones (rows, training rows) are kept on the window and filled again each frame in the
-- tables they had: a new table a row a frame otherwise, all garbage. list.n is how many are live.
-- The section heads' draw options: the one section style (design review D6), the tab fill's
-- mono line (ZeD_TabFill's fold head), 20u, the words at the column's edge, no triangle (the
-- heads here do not fold). Kept: a frame makes no new table.
local _headOpts = {}
local function sectionHeadOpts()
    local o = _headOpts
    o.noArrow, o.inset, o.h = true, 0, ZeD.T.px(20)
    return o
end

local function zoneList(win, field)
    local l = win and win[field]
    if not l then l = {}; if win then win[field] = l end end
    l.n = 0
    return l
end
local function nextZone(list)
    local n = list.n + 1
    list.n = n
    local z = list[n]
    if not z then z = {}; list[n] = z end
    return z
end
local function endZones(list) for i = list.n + 1, #list do list[i] = nil end end
local LEGEND = { TM_STATUS_MAP.read, TM_STATUS_MAP.reading, TM_STATUS_MAP.collected, TM_STATUS_MAP.missing }
local _col1, _col2 = {}, {}                  -- (the training rows' two columns, refilled each frame)
local _columns, _colCounts = { {}, {} }, { 0, 0 }   -- (the skill groups' two columns, refilled each frame)
local function clearList(l) for i = #l, 1, -1 do l[i] = nil end end

local _rowIds = {}     -- a skill row's controller id by skill name ("skill:Carpentry")
local _trainIds = {}   -- a training row's controller id by its expand key ("training:col1_Cooking")
local _trainKeys = {}  -- a training row's expand key by column and skill ("col1" -> "Cooking" -> "col1_Cooking")

-- Truncate text to fit within maxW, appending "..." if clipped.
local function truncTextRaw(str, font, maxW)
    local tm = ZeD.TM
    if tm:MeasureStringX(font, str) <= maxW then return str end
    local ellW = tm:MeasureStringX(font, "...")
    local target = maxW - ellW
    if target <= 0 then return "..." end
    local lo, hi = 1, #str
    while lo < hi do
        local mid = math.floor((lo + hi + 1) / 2)
        if tm:MeasureStringX(font, string.sub(str, 1, mid)) <= target then
            lo = mid
        else
            hi = mid - 1
        end
    end
    return string.sub(str, 1, lo) .. "..."
end

-- (a drawing-cost fix) the answer is kept per font, room and string:
-- the binary search above asked the measurer up to eight times per row per frame
-- (about 140 measures a frame on a well-stocked character). Dropped with the token
-- table or the root scale, as ZeD.TM drops its own; the strings come translated, so a
-- language change brings new keys by itself.
local _trunc = { T = false, root = false, byFont = {} }
local function truncText(str, font, maxW)
    local T, root = ZeD.T, ZeD.Scale and ZeD.Scale._root
    if _trunc.T ~= T or _trunc.root ~= root then _trunc.T, _trunc.root, _trunc.byFont = T, root, {} end
    local m = _trunc.byFont[font]
    if not m then m = {}; _trunc.byFont[font] = m end
    local key = maxW .. "|" .. str
    local r = m[key]
    if r == nil then r = truncTextRaw(str, font, maxW); m[key] = r end
    return r
end

-- The training section's header: the gap above, the section head (20u, its content line
-- under it), then the legend row
local function trainingHeaderH(secH)
    local T = ZeD.T
    return T.px(12) + T.px(20) + T.sp.afterGroove + secH + T.px(4) + T.px(2)
end

-- Measure training section height for scroll content.
-- Must match the draw layout: half-split into col1/col2 with prefixed expand keys.
local function measureTrainingHeight(training, headH, secH, bodyH, rowH, rowGap, headerH, groupGap, expandedMap)
    local T = ZeD.T
    if not training or #training == 0 then return 0 end

    local collapsedRowH = math.max(secH + T.px(10), T.px(26))
    local detailRowH    = secH + T.px(12)

    -- Header area: gap + section head + legend row
    local headerArea = trainingHeaderH(secH)

    -- Split groups same way as draw: first half col1, second half col2
    local half = math.ceil(#training / 2)

    local function measureColumn(startIdx, endIdx, colKey)
        local colH = 0
        for i = startIdx, endIdx do
            local group = training[i]
            colH = colH + collapsedRowH + T.px(1)
            local expandKey = colKey .. "_" .. group.label
            if expandedMap and expandedMap[expandKey] then
                colH = colH + #group.items * (detailRowH + T.px(1))
            end
        end
        return colH
    end

    local col1H = measureColumn(1, half, "col1")
    local col2H = measureColumn(half + 1, #training, "col2")

    return headerArea + math.max(col1H, col2H)
end

-- Draw training section. Returns click zones array.
local function drawTrainingSection(panel, startY, x, w, col1X, col2X, colW, colGap,
                                    training, expandedMap, secH, bodyH, rowH, rowGap,
                                    headerH, groupGap, font, win, view, find)
    local T = ZeD.T
    local A = ZeD.Atoms
    local zones = zoneList(win, "_trainingZoneList")

    if not training or #training == 0 then endZones(zones); return zones end

    local collapsedRowH = math.max(secH + T.px(10), T.px(26))
    local detailRowH    = secH + T.px(12)
    local cy = startY + T.px(12)

    -- ── Header: the section head "Training materials" (not folding): the one section style
    -- (design review D6), the tab fill's mono line, 20u, no triangle ──
    local tm = ZeD.TM
    cy = cy + ZeD.Molecules.drawCategoryRow(panel, x, cy, w, ZeD.tr("UI_ZeD_Skills_TrainingMaterials"),
        nil, true, sectionHeadOpts()) + T.sp.afterGroove

    -- Legend row (left-aligned below heading)
    local legendDefs = LEGEND
    local legRowH = secH + T.px(4)
    local legX = x
    local legDotY = cy + math.floor((legRowH - T.px(A.SWATCH_H)) / 2)

    for _, def in ipairs(legendDefs) do
        local dotColor = T[def.token]
        A.drawLegendSwatch(panel, legX, legDotY, dotColor, def.ghost)
        legX = legX + T.px(A.SWATCH_W) + T.sp.xs
        local lc = T.toneLo
        local defLabel = ZeD.textCase(ZeD.tr(def.key))
        panel:drawText(defLabel, legX, cy + math.floor((legRowH - secH) / 2),
            lc.r, lc.g, lc.b, lc.a or 1, T.fontF1)
        legX = legX + tm:MeasureStringX(T.fontF1, defLabel) + T.px(TM_DOT_GAP) + T.sp.sm
    end

    cy = cy + legRowH + T.px(2)

    -- ── Split groups into 2 columns (a plain half-split) ──
    local half = math.ceil(#training / 2)
    local col1, col2 = _col1, _col2
    clearList(col1); clearList(col2)
    for i, group in ipairs(training) do
        if i <= half then
            col1[#col1 + 1] = group
        else
            col2[#col2 + 1] = group
        end
    end

    local colStartY = cy

    -- the widest row of book squares: the squares start at one place in every row, and a skill's
    -- name takes the room they leave it (a third of the column cut "Blacksmithing" with room to spare)
    local maxBooks = 0
    for _, group in ipairs(training) do
        if #group.items > maxBooks then maxBooks = #group.items end
    end
    local booksW = maxBooks > 0 and (maxBooks * (T.px(A.SWATCH_W) + T.px(TM_DOT_GAP)) - T.px(TM_DOT_GAP)) or 0

    -- ── Draw a training materials column ──
    local keysByCol = _trainKeys   -- (the rows' expand keys, made once)

    local function drawTMColumn(startX, colWidth, dataList, columnKey, find, booksW)   -- (find and booksW passed in: a captured one is a new upvalue a frame)
        local dy = colStartY
        local keys = keysByCol[columnKey]
        if not keys then keys = {}; keysByCol[columnKey] = keys end

        for si, skillGroup in ipairs(dataList) do
            local expandKey = keys[skillGroup.label]
            if not expandKey then expandKey = columnKey .. "_" .. skillGroup.label; keys[skillGroup.label] = expandKey end
            local isExpanded = expandedMap and expandedMap[expandKey]
            local dispName = skillGroup.disp or skillGroup.label
            -- a row wholly outside the scroll view is laid out, not drawn
            local vis = (not view) or ((dy + collapsedRowH > view.y) and (dy < view.y + view.h))

            -- the row's hover wash, then the controller's mark (under the words)
            local hover = view and win and A.mouseIn(panel, startX, dy, colWidth, collapsedRowH, view)
            if hover then
                local hv = T.hover
                panel:drawRect(startX, dy, colWidth, collapsedRowH, hv.a, hv.r, hv.g, hv.b)
                help(win, ZeD.tr(isExpanded and "UI_ZeD_Skills_HelpBooksHide" or "UI_ZeD_Skills_HelpBooksShow", dispName))
            end
            local onFocus = false
            local tid = _trainIds[expandKey]
            if not tid then tid = "training:" .. expandKey; _trainIds[expandKey] = tid end
            local fo = win and focusOf(win, tid)
            if fo then
                onFocus = ZeD.Focus.mark(panel, startX, dy, colWidth, collapsedRowH, fo)
                -- (Nov 14 2026, punch list 230: the pointer's help words, beside the row once the pad rests on it)
                A.padHelp(panel, ZeD.tr(isExpanded and "UI_ZeD_Skills_HelpBooksHide" or "UI_ZeD_Skills_HelpBooksShow", dispName),
                    padRect(startX, dy, colWidth, collapsedRowH), "right")
            end

            if vis then
            -- Chevron icon (scaled smaller than font height for visual balance)
            local chevSz = math.max(T.px(8), math.floor(secH * 0.7))
            local chevX = startX + T.px(8)
            local chevY = dy + math.floor((collapsedRowH - chevSz) / 2)
            local chevC = onFocus and T.textOnFocus or T.arrow
            if isExpanded then
                A.drawTriangleDown(panel, chevX, chevY, chevSz, chevC)
            else
                A.drawTriangleRight(panel, chevX, chevY, chevSz, chevC)
            end

            -- Skill label: the room the widest row of squares leaves it, at the least ~35% of the column
            local labelX = startX + T.px(8) + chevSz + T.px(8)
            local labelMaxW = math.max(math.floor(colWidth * 0.35),
                startX + colWidth - T.px(8) - booksW - T.px(8) - labelX)
            local labelStr = truncText(dispName, font, labelMaxW)
            local labelC = onFocus and T.textOnFocus or T.toneNorm
            panel:drawText(labelStr, labelX, dy + math.floor((collapsedRowH - secH) / 2),
                labelC.r, labelC.g, labelC.b, labelC.a or 1, font)

            -- Status dots (one per book, after label region) — theme tokens
            local dotsX = labelX + labelMaxW + T.px(8)
            local dotsY = dy + math.floor((collapsedRowH - T.px(A.SWATCH_H)) / 2)

            for _, bookItem in ipairs(skillGroup.items) do
                local def = TM_STATUS_MAP[bookItem.status] or TM_STATUS_MAP.missing
                local dotColor = T[def.token]
                A.drawLegendSwatch(panel, dotsX, dotsY, dotColor, def.ghost)
                dotsX = dotsX + T.px(A.SWATCH_W) + T.px(TM_DOT_GAP)
            end

            -- Row separator
            local bd = T.border
            panel:drawRect(startX, dy + collapsedRowH, colWidth, T.px(1), bd.a * 0.15, bd.r, bd.g, bd.b)
            -- the Find text: a row that doesn't match is dimmed in place
            if find and not find.train[skillGroup.label] then
                ZeD.TabFind.dim(panel, startX, dy, colWidth, collapsedRowH)
            end
            end -- vis

            -- Click zone
            local zn = nextZone(zones)
            zn.id, zn.x, zn.y, zn.w, zn.h = expandKey, startX, dy, colWidth, collapsedRowH
            zn.label = skillGroup.label   -- (the skill id: the Find text's stops read it)
            zn.book = nil

            dy = dy + collapsedRowH + T.px(1)

            -- ── Expanded detail rows ──
            if isExpanded then
                local detailPad = startX + T.px(TM_DETAIL_PAD)

                for bookIdx, bookItem in ipairs(skillGroup.items) do
                    local def = TM_STATUS_MAP[bookItem.status] or TM_STATUS_MAP.missing
                    local dvis = (not view) or ((dy + detailRowH > view.y) and (dy < view.y + view.h))
                    -- (Nov 14 2026, punch list 192: an open group's books are controller stops too, so Down from
                    -- Blacksmithing reaches its first book, not Butchering; A on a book does nothing)
                    local bkey = expandKey .. "#" .. bookIdx
                    local bz = nextZone(zones)
                    bz.id, bz.x, bz.y, bz.w, bz.h = bkey, startX, dy, colWidth, detailRowH
                    bz.label, bz.book = skillGroup.label, true
                    local btid = _trainIds[bkey]
                    if not btid then btid = "training:" .. bkey; _trainIds[bkey] = btid end
                    local bfo = win and focusOf(win, btid)
                    if bfo then ZeD.Focus.mark(panel, startX, dy, colWidth, detailRowH, bfo) end
                    if dvis then
                    -- Color chip (same dot as collapsed row)
                    local chipX = detailPad
                    local chipY = dy + math.floor((detailRowH - T.px(A.SWATCH_H)) / 2)
                    local dotColor = T[def.token]
                    A.drawLegendSwatch(panel, chipX, chipY, dotColor, def.ghost)

                    -- Book title + volume (truncated)
                    local titleX = chipX + T.px(A.SWATCH_W) + T.px(6)
                    local titleMaxW = (startX + colWidth - T.px(8)) - titleX
                    local displayStr = bookItem.title
                    if bookItem.volume then
                        displayStr = ZeD.tr("UI_ZeD_Skills_Volume", displayStr, bookItem.volume)
                    end
                    local titleStr = truncText(displayStr, font, titleMaxW)
                    local titleC = T.toneNorm
                    panel:drawText(titleStr, titleX, dy + math.floor((detailRowH - secH) / 2),
                        titleC.r, titleC.g, titleC.b, titleC.a or 1, T.fontF1)

                    -- Detail row separator
                    local bd = T.border
                    panel:drawRect(startX, dy + detailRowH, colWidth, T.px(1), bd.a * 0.1, bd.r, bd.g, bd.b)
                    if find and not find.train[skillGroup.label] then
                        ZeD.TabFind.dim(panel, startX, dy, colWidth, detailRowH)
                    end
                    end -- dvis
                    dy = dy + detailRowH + T.px(1)
                end
            end
        end

        return dy
    end

    local y1 = drawTMColumn(col1X, colW, col1, "col1", find, booksW)
    local y2 = drawTMColumn(col2X, colW, col2, "col2", find, booksW)
    endZones(zones)

    return zones, math.max(y1, y2) - startY
end

-- ============================================================================
-- RENDERER
-- Draws 2-column skill grid in the wide drawer panel.
-- Called by the tab dispatch in ZeD_CharacterWindow.
-- ============================================================================

function ZeD.SkillsTab.render(panel, win, x, y, w, h)
    local T    = ZeD.T
    local A    = ZeD.Atoms
    local M    = ZeD.Molecules
    local pad    = M.getTabPad()      -- 8px outer pad
    local padTop = M.getTabPadTop()   -- 8px top pad below pinned header

    -- Throttled data refresh (every 250 ms on the clock: 15 frames at 60 FPS)
    -- (the books' read below, on every second of these beats, waits for the next frame: win._skillsReadNow;
    -- not two frames in a row, where a frame is as long as the beat)
    win._skillsReadWas = win._skillsReadNow
    win._skillsReadNow = false
    if dueMs(win, "_skillsAt", 250, not win._skillsCache) then
        win._skillsReadNow = not win._skillsReadWas
        win._skillsCache = ZeD.SkillsTab.gatherData(win._playerObj)
    end
    local data = win._skillsCache

    -- cache last frame's row/chevron zones BEFORE we clear/overwrite
    -- them mid-render. Scroll-follow (below) reads these to find the focused
    -- element's absolute y for scroll-to-viewport math. One-frame lag is
    -- imperceptible (same trick HealthTab uses for injury scroll-follow).
    local lastSkillRowZones = win._skillRowZones or {}
    local lastTrainingZones = win._trainingGroupZones or {}
    local lastStops = win._skillsStops
    local lastStopN = lastStops and lastStops.n or 0
    if lastStops then lastStops.n = 0 end   -- (the scroll-follow reads last frame's entries before the head draws over them)

    -- resolve the focused element once per frame for the scroll-follow
    -- below (the marks themselves are asked of the library per element: focusOf).
    local focusedSkillName = nil
    local focusedTrainingId = nil
    local focusedStopId = nil
    do
        local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
        if Focus and Focus.getFocusedWindow and Focus.getFocusedElement
           and Focus.getFocusedWindow(win.playerNum) == win then
            local el = Focus.getFocusedElement(win)
            if el then
                focusedSkillName   = el.skillName
                focusedTrainingId  = el.trainingId
                focusedStopId      = el.skillsStopId
            end
        end
    end

    -- Font metrics
    local headH = ZeD.TM:getFontHeight(T.fontF4)
    local secH  = ZeD.TM:getFontHeight(T.fontF1)
    local bodyH = ZeD.TM:getFontHeight(T.fontF2)

    -- Skill row dimensions (the row font's height + 8); a row extra's lane
    -- (ZeD.SkillsTab.addExtras) adds its own band under it
    local baseRowH = secH + T.px(8)
    local laneH = extrasLaneH()
    local rowH = baseRowH + (laneH > 0 and T.px(laneH) or 0)
    local rowGap = T.sp.rowGap
    local headerH = T.px(20) + T.sp.afterGroove   -- skill group header: the section head (20u) and its gap
    local groupGap = T.sp.sm

    -- Pinned tab header (37px, not in scroll content)
    local tabHeaderH = M.getTabHeaderH()

    -- the disclosure hit-zone is stamped EARLY, not at the end of render, so
    -- the very first prerender after a tab-switch sees valid bounds and the
    -- disclosure focusable builds into element[1]. Without this, the first
    -- frame of Skills returns [skill rows, chevrons] only, idx=1 lands on
    -- the first skill row, and the disclosure-first entry point is missed.
    local gz = win._skillsGridZone or {}   -- (one table, refilled)
    gz.x, gz.y, gz.w, gz.h = x, y, w, tabHeaderH
    -- (with the Find field in the heading the disclosure's zone stops short of it and its
    -- count: last frame's place, as the field itself is placed a frame behind)
    local TF = ZeD.TabFind
    if TF and win._skillsHeadEnd and TF.rect(win, "skills") then
        gz.w = math.max(T.px(40), math.min(w, win._skillsHeadEnd - x))
    end
    win._skillsGridZone = gz

    -- ================================================================
    -- SCROLL SETUP (area starts below pinned tab header)
    -- ================================================================
    local scroll  = win._skillsScroll
    local scrollW = T.sp.scrollbarW

    -- Column layout (colW computed after scroll setup, see below)
    local colGap = T.sp.sm

    -- Distribute groups across 2 columns (load-balanced by skill count); all in the first when
    -- two columns would cut a name (the width taken as if the scroll bar shows)
    win._skillsOneCol = skillsOneColumn(data.categories, math.floor((w - scrollW - pad * 2 - colGap) / 2), T.fontF2)
    local columns, colCounts = _columns, _colCounts
    clearList(columns[1]); clearList(columns[2])
    colCounts[1], colCounts[2] = 0, 0

    for _, group in ipairs(data.categories) do
        local minCol = 1
        if colCounts[2] < colCounts[1] and not win._skillsOneCol then minCol = 2 end
        columns[minCol][#columns[minCol] + 1] = group
        colCounts[minCol] = colCounts[minCol] + #group.skills + 1
    end

    -- Training data (separate throttle — literature changes less often: 500 ms on the clock, 30
    -- frames at 60 FPS). The first gather is here, as the measure below needs the rows; the later
    -- ones wait for the draw, where they run only while some of the section is in
    -- the scroll view: the walk of the inventory and every skill book is skipped while the section
    -- is scrolled away (the rows always come from the same catalog, so the measure is the same).
    if not win._trainingCache then
        dueMs(win, "_trainingAt", 500, true)
        win._trainingCache = ZeD.SkillsTab.gatherTrainingData(win._playerObj)
    end
    local training = win._trainingCache
    win._trainingExpanded = win._trainingExpanded or {}

    -- The Find text's matches (worked out again only when the text or the data changes);
    -- nothing matching: the grid and the books give way to the empty result
    local findRes = TF and TF.skills(win, data, training) or nil
    local findEmpty = findRes ~= nil and findRes.shown == 0

    -- Measure content height (max of both columns + training section)
    local col1H = measureColumnHeight(columns[1], rowH, headerH, groupGap, rowGap)
    local col2H = measureColumnHeight(columns[2], rowH, headerH, groupGap, rowGap)
    local xpGridH = math.max(col1H, col2H)
    local trainingH = 0
    if not findEmpty then
        trainingH = measureTrainingHeight(training, headH, secH, bodyH, rowH, rowGap, headerH, groupGap, win._trainingExpanded)
        -- the tab's last rows once sat past the end of the scroll:
        -- the range covers what the last frame really drew too
        trainingH = math.max(trainingH, (#(training or {}) > 0) and (win._skillsTrainDrawnH or 0) or 0)
    end
    local emptyH = findEmpty and TF.emptyH(win, "skills", w - scrollW) or 0
    local gridExpanded = win._skillsGridExpanded
    local gridShown = gridExpanded and not findEmpty
    -- the extras' block at the top of the scroll (width: the scroll's, less its bar)
    local extraHeadH = (gridExpanded and #ZeD.SkillsTab.extras > 0) and extrasHeadH(win, w - scrollW - pad * 2) or 0
    local totalContentH = padTop + (gridExpanded and extraHeadH or 0) + (gridShown and xpGridH or 0) + trainingH + emptyH
    local view = win._skillsHoverView or {}   -- (what the pointer may hover; one table, refilled)
    view.x, view.y, view.w, view.h = x, y + tabHeaderH, w, h - tabHeaderH
    win._skillsHoverView = view

    -- Scroll area starts below pinned tab header
    local scrollY = y + tabHeaderH
    local scrollH = h - tabHeaderH
    local needsScroll = totalContentH > scrollH
    scroll.visible = needsScroll
    local contentW = w
    if needsScroll then
        scroll.x = x + w - scrollW
        scroll.y = scrollY
        scroll.height = scrollH
        scroll:setBarSize(scrollH / math.max(1, totalContentH))
        contentW = w - scrollW
    else
        scroll:setScrollPos(0)
    end

    -- cw = inner width between outer pads (passed to drawTrainingSection for groove/separator widths)
    local cw   = contentW - pad * 2
    -- colW accounts for outer pad on both sides within contentW
    local colW = win._skillsOneCol and cw or math.floor((cw - colGap) / 2)

    -- gamepad scroll-follow. When the focused ring element is a skill
    -- row or training chevron, adjust scroll.scrollPos BEFORE scrollOff is
    -- computed so the focused element stays in the viewport. Reads last
    -- frame's stamped zone geometry (cached at render top).
    -- DELTA GATE: only pin scroll when the focused id actually CHANGED this
    -- render. A mode gate (getMode() == "gamepad") is unreliable because
    -- the input detector oscillates kbm↔gamepad within consecutive frames;
    -- the delta gate fires exactly once per focus change regardless of mode,
    -- so a KBM mousewheel past the focused row doesn't snap it back.
    local _focKey = focusedSkillName or focusedTrainingId or focusedStopId
    if needsScroll and _focKey and _focKey ~= win._lastPinnedSkillsFoc then
        local focAbsY, focH = nil, nil
        if focusedStopId then
            for i = 1, lastStopN do
                local z = lastStops[i]
                if z.id == focusedStopId then focAbsY = z.y; focH = z.h; break end
            end
        elseif focusedSkillName then
            for i = 1, #lastSkillRowZones do
                local z = lastSkillRowZones[i]
                if z.name == focusedSkillName then
                    focAbsY = z.y; focH = z.h; break
                end
            end
        elseif focusedTrainingId then
            for i = 1, #lastTrainingZones do
                local z = lastTrainingZones[i]
                if z.id == focusedTrainingId then
                    focAbsY = z.y; focH = z.h; break
                end
            end
        end
        if focAbsY and focH then
            local span    = math.max(1, totalContentH - scrollH)
            local oldOff  = math.floor(scroll.scrollPos * span)
            local logicalY = focAbsY - scrollY + oldOff
            if logicalY < oldOff then
                scroll:setScrollPos(logicalY / span)
            elseif logicalY + focH > oldOff + scrollH then
                scroll:setScrollPos((logicalY + focH - scrollH) / span)
            end
        end
        win._lastPinnedSkillsFoc = _focKey
    end
    -- (a group the controller opens or folds changes the height the scroll is a share of, and the heading just pressed
    -- slid out of view: its row is brought in again on the next frame, which has its new place, as in the Equip tab.
    -- Dec 22 2026)
    if totalContentH ~= win._skillsPinH then
        local Focus = win._skillsPinH and _focKey and ZeD.Input and ZeD.Input.Focus
        local z = Focus and Focus.liveZone and Focus.liveZone(win)
        if z and z.zone == "charTabContent" then win._lastPinnedSkillsFoc = nil end
        win._skillsPinH = totalContentH
    end

    panel:setStencilRect(x, scrollY, contentW, scrollH)

    local scrollOff = 0
    if needsScroll then
        scrollOff = math.floor(scroll.scrollPos * math.max(0, totalContentH - scrollH))
    end
    if ZeD.Input and ZeD.Input.Focus then ZeD.Input.Focus.stampView(win, "_skillsView", scroll, scrollY, scrollH, scrollOff, totalContentH) end

    local drawY = scrollY - scrollOff + padTop
    local curY = drawY

    -- ----------------------------------------------------------------
    -- ZONE B: 2-Column Skill Grid (collapsible), under zone A at the top of the
    -- scroll: the extras' block, when an extra has one (zoneABottom is its foot)
    -- ----------------------------------------------------------------
    if gridExpanded and extraHeadH > 0 then
        local hy = curY
        local hs = win._skillsExtraH   -- (each one's height, from extrasHeadH above in this frame)
        for i, e in ipairs(ZeD.SkillsTab.extras) do
            local eh = hs and hs[i] or 0
            if e.drawHead and eh > 0 then
                pcall(e.drawHead, panel, win, x + pad, hy, contentW - pad * 2)
                hy = hy + eh
            end
        end
        curY = curY + extraHeadH
    end
    local zoneABottom = curY

    local font = T.fontF2
    local barW, barH = A.rowBarW(), A.fillBarCompactH()   -- (each row's level bar)
    local barMin = math.min(barW, A.fillBarMinW(10))          -- (its least: ten 1-unit segments)
    local fit = skillRowFit(columns, colW, barMin, font)      -- (the badge and spaces: the spacing rule above)
    local col1X = x + pad
    local col2X = x + pad + colW + colGap

    -- Skill row hit zones for click-to-pin (rebuilt each frame)
    local rowZones = zoneList(win, "_skillRowZoneList")
    win._skillRowZones = rowZones
    local pins = win._pinnedSkills or {}

    if gridShown then

    -- (the drawing-cost fix again) rows wholly above or below the scroll view
    -- are laid out but not drawn: the stencil clipped them before, at the full cost of
    -- their draws (the Skills tab took 4.8 ms a frame at 4K on a well-stocked character)
    local bandTop, bandBot = scrollY, scrollY + scrollH
    local rowIds = _rowIds   -- (each row's controller id, "skill:<name>", made once)
    local function drawColumn(startX, colWidth, colGroups, find)   -- (find: the Find matches, passed in, not captured: no new upvalue a frame)
        local cy = zoneABottom
        local skillRowIdx = 0

        for _, group in ipairs(colGroups) do
            -- Group header: the one section style (design review D6), the tab fill's mono line,
            -- the category's name in sentence case (the molecule draws its content line)
            local hy = cy
            cy = cy + ZeD.Molecules.drawCategoryRow(panel, startX, cy, colWidth, group.name,
                nil, true, sectionHeadOpts()) + T.sp.afterGroove
            -- the Find text: a group with nothing kept is dimmed with its rows
            if find and (find.group[group.name] or 0) == 0 then
                ZeD.TabFind.dim(panel, startX, hy, colWidth, cy - hy)
            end

            for _, skill in ipairs(group.skills) do
                local vis = (cy + rowH > bandTop) and (cy < bandBot)   -- the row reaches the view

                -- Alternating row stripe
                if vis and skillRowIdx % 2 == 1 then
                    local st = T.stripe
                    panel:drawRect(startX, cy, colWidth, rowH, st.a, st.r, st.g, st.b)
                end

                -- Pinned skill: selected, the one accent wash
                local isPinned = false
                for _, p in ipairs(pins) do
                    if p == skill.name then isPinned = true; break end
                end
                if isPinned and vis then
                    local ac = T.accent
                    panel:drawRect(startX, cy, colWidth, rowH, T.selectionA or 0.30, ac.r, ac.g, ac.b)
                end

                -- Hover (the mouse in use, inside the scroll view) and the controller's mark,
                -- both under the words
                local hovered = A.mouseIn(panel, startX, cy, colWidth, rowH)
                    and panel:getMouseY() >= view.y and panel:getMouseY() < view.y + view.h
                if hovered then
                    local hv = T.hover
                    panel:drawRect(startX, cy, colWidth, rowH, hv.a, hv.r, hv.g, hv.b)
                    help(win, ZeD.tr(isPinned and "UI_ZeD_Skills_HelpUnpin" or "UI_ZeD_Skills_HelpPin", skill.name))
                end
                local onFocus = false
                local fid = rowIds[skill.name]
                if not fid then fid = "skill:" .. tostring(skill.name); rowIds[skill.name] = fid end
                local fo = focusOf(win, fid)
                if fo then
                    onFocus = ZeD.Focus.mark(panel, startX, cy, colWidth, rowH, fo)
                    -- (Nov 14 2026, punch list 230: what the pointer reads on the level bar, the XP to the next level,
                    -- beside the row once the pad rests on it)
                    A.padHelp(panel, ZeD.SkillsTab.barHelp(skill), padRect(startX, cy, colWidth, rowH), "right")
                end

                if vis then
                    -- Level badge
                    drawLevelBadge(panel, startX, cy, baseRowH, skill.level, font, fit.badge)

                    -- The level bar at the right: ten segments, one per level (its help line: the XP to the next).
                    -- A name short of room takes it from the bar first, down to the bar's least; the
                    -- level number (the badge) stays (without this, at 1280x720,
                    -- UI scale 2.0, Large text, the names read "A...")
                    local nameX = startX + fit.badge + fit.gap
                    local rowBar = barW
                    local over = skillNameW(skill.name, font) - (startX + colWidth - fit.edge - barW - fit.gap - nameX)
                    if over > 0 then rowBar = math.max(barMin, barW - over) end
                    local barX = startX + colWidth - fit.edge - rowBar
                    -- (QA's visual noise audit 12, Nov 20 2026: the bar lit one segment per level, the badge's number
                    -- again; it now shows the way to the next level, which only the help line knew. Full at 10.)
                    if A.drawSegFill(panel, barX, cy + math.floor((baseRowH - barH) / 2), rowBar, barH, 10,
                            A.fillSegsLit(skill.xpProgress or 0, 10), levelBarColor(T, skill.level, isPinned)) then
                        help(win, ZeD.SkillsTab.barHelp(skill))
                    end

                    -- The boost tag (right-aligned, before the bar), a row extra's tag beside it
                    local nameR = drawRowTags(panel, win._playerObj, skill, barX, cy, baseRowH, nameX,
                        fit.gap + ZeD.TM:MeasureStringX(font, "A..."))

                    -- Skill name (bodyH: the row font's height, measured once above), shortened clear of the tag and bar
                    local nameY = cy + math.floor((baseRowH - bodyH) / 2)
                    local nc = onFocus and T.textOnFocus or T.toneNorm
                    local shownName = A.truncateText(skill.name, font, nameR - fit.gap - nameX)
                    panel:drawText(shownName, nameX, nameY, nc.r, nc.g, nc.b, nc.a or 1, font)
                    -- the Find text: the matched letters underlined in the accent; a row not
                    -- kept dimmed in place (its group's name may keep it with no letters to mark)
                    if find and find.skill[skill.name] then
                        ZeD.TabFind.underline(panel, shownName, font, nameX, nameY, find.q, nameR - fit.gap)
                    end

                    -- a row extra's strip in its own lane under the row
                    if laneH > 0 then
                        drawLane(panel, startX, cy + baseRowH + T.px(1), colWidth, win._playerObj, skill)
                    end
                    if find and not find.skill[skill.name] then
                        ZeD.TabFind.dim(panel, startX, cy, colWidth, rowH)
                    end
                end

                -- Register hit zone for click-to-pin
                local rz = nextZone(rowZones)
                rz.x, rz.y, rz.w, rz.h, rz.name, rz.skill = startX, cy, colWidth, rowH, skill.name, skill

                cy = cy + rowH + rowGap
                skillRowIdx = skillRowIdx + 1
            end

            cy = cy + groupGap
        end
    end

    drawColumn(col1X, colW, columns[1], findRes)
    drawColumn(col2X, colW, columns[2], findRes)

    -- Column separator (XP grid only; none for the one column)
    if not win._skillsOneCol then
        local sepX = x + pad + colW + math.floor(colGap / 2)
        local sepTop = zoneABottom
        local sepBot = sepTop + xpGridH
        local sepC = T.border
        panel:drawRect(sepX, sepTop, T.px(1), sepBot - sepTop, sepC.a, sepC.r, sepC.g, sepC.b)
    end

    end -- gridExpanded
    endZones(rowZones)   -- (the rows not drawn this frame leave the list)

    -- Training materials section (below XP grid when expanded, or directly below header when collapsed);
    -- it keeps its own two columns when the skills are in one
    if win._skillsOneCol then
        colW = math.floor((cw - colGap) / 2)
        col2X = x + pad + colW + colGap
    end
    local trainingStartY = zoneABottom + (gridShown and xpGridH or 0)
    if findEmpty then
        -- nothing matches the Find text: what was asked for, what the field looks at, Clear
        local cz = zoneList(win, "_trainingZoneList")
        endZones(cz)
        win._trainingGroupZones = cz
        TF.drawEmpty(panel, win, "skills", x, trainingStartY, contentW, focusOf(win, "skills:findclear"))
    else
    -- (the training refresh: due, and the section shows in the scroll view)
    -- (Dec 22 2026: never on the frame that read the skills: the walk of the bags and of every skill book, and the
    -- forty perks, take a frame each)
    if trainingStartY < scrollY + scrollH and trainingStartY + trainingH > scrollY
       and not win._skillsReadNow and dueMs(win, "_trainingAt", 500) then
        win._trainingCache = ZeD.SkillsTab.gatherTrainingData(win._playerObj)
        training = win._trainingCache
    end
    local tmZones, tmActualH = drawTrainingSection(
        panel, trainingStartY, col1X, cw, col1X, col2X, colW, colGap,
        training, win._trainingExpanded, secH, bodyH, rowH, rowGap,
        headerH, groupGap, font, win, view, findRes
    )
    win._trainingGroupZones = tmZones
    -- (plus the gap under the last row, as the measure leaves)
    win._skillsTrainDrawnH = (tmActualH or 0) + pad
    end

    -- Training column separator
    if trainingH > 0 then
        local tmSepX = x + pad + colW + math.floor(colGap / 2)
        local tmHeaderH = trainingHeaderH(secH)
        local tSepTop = trainingStartY + tmHeaderH
        local tSepBot = trainingStartY + trainingH
        if tSepBot > tSepTop then
            local sepC = T.stripe
            panel:drawRect(tmSepX, tSepTop, T.px(1), tSepBot - tSepTop, sepC.a, sepC.r, sepC.g, sepC.b)
        end
    end

    panel:clearStencilRect()

    -- Pinned tab header, drawn on top of the scroll content: the hover wash and the
    -- controller's mark on the disclosure come with the molecule
    -- (_skillsGridZone is stamped at the top of render, not here: see there why)
    local title = getText("IGUI_XP_Skills")
    local hdrHover = A.mouseIn(panel, x, y, w, tabHeaderH) and not (TF and TF.overField(win, "skills", panel))
    if hdrHover then help(win, ZeD.tr("UI_ZeD_Skills_HelpHeader")) end
    M.drawTabHeader(panel, x, y, w, title, gridExpanded, hdrHover, nil,
        { focus = focusOf(win, "skills:__disclosure") })
    -- the Find field at the heading's right, the count left of it
    if TF then
        win._skillsHeadEnd = TF.drawHead(panel, win, "skills", x, y, tabHeaderH, TF.titleRight(x, title),
            x + w - T.px(10), focusOf(win, "skills:find"))
    end

    -- Draw scrollbar on top (outside stencil)
    if needsScroll then
        scroll:draw(panel)
    end

    -- A row extra's hover card (ZeD.SkillsTab.addExtras): the row under the pointer
    -- (asked of the window's overlay: the shared detail card, after its pause), or the
    -- controller's focused row (asked the same way, shown once the pad has rested on it)
    if gridExpanded and #ZeD.SkillsTab.extras > 0 then
        local F = ZeD.Input and ZeD.Input.Focus
        local live = F and F.liveElement and F.liveElement(win)
        local liveName = live and live.skillName or nil
        local hz = nil
        local padMode = liveName ~= nil
        if padMode then
            for _, z in ipairs(win._skillRowZones) do
                if z.name == liveName then hz = z; break end
            end
        else
            local mx, my = panel:getMouseX(), panel:getMouseY()
            local over = mx >= x and mx < x + contentW and my >= scrollY and my < scrollY + scrollH
                and (not panel.isMouseOver or panel:isMouseOver())
                and not (F and F.cuesVisible and F.cuesVisible())
            if over then
                for _, z in ipairs(win._skillRowZones) do
                    if mx >= z.x and mx < z.x + z.w and my >= z.y and my < z.y + z.h then hz = z; break end
                end
            end
        end
        if hz and hz.y + hz.h > scrollY and hz.y < scrollY + scrollH then
            local card = skillCard(win, hz.skill)
            if card then
                -- (Nov 14 2026, punch list 230: the focused row's card is asked of the window's overlay too, above
                -- the drawer's siblings, and shows once the pad has rested on the row: ZeD.Atoms' pad rule. The
                -- card layer, which drew it at once, is no longer used.)
                ZeD.Atoms.requestDetailCard(win, "skill:" .. tostring(hz.name), card, panel, hz,
                    padMode and SKILL_SIDE_PAD or SKILL_SIDE)
            end
        end
    end
end

-- ============================================================================
-- REGISTRATION — called by ZeD_CharacterWindow to wire into tab dispatch
-- ============================================================================

function ZeD.SkillsTab.register(dispatchTable)
    dispatchTable["skills"] = ZeD.SkillsTab.render
end
