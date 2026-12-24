-- ZeD-UI/42/media/lua/client/ZeD/ContextMenuRegistry.lua
-- ============================================================================
-- CONTEXT MENU REGISTRY (client; pure data, no drawing).
-- Turns vanilla ISContextMenu.options[] into the ActionDef tree that the ZeD
-- menus render (ZeD_ContextMenu, the strip; ZeD_ContextList, the list). Also
-- here:
--   - the category each option sorts under (keyword lists, English and the
--     player's language)
--   - pinned actions, kept in the player's ModData
--   - the target card's meta line (food / weapon / clothing / fluid /
--     literature)
--   - the icon for an option's name (ZeD's own map first, vanilla's after)
-- Drawing lives in the organisms and molecules. The one reach into the game's
-- UI is the outline on what an option acts on: Registry.highlight tells the
-- game's own menu (parked off screen) which row is lit, and two small wraps
-- of vanilla functions, right after it, keep that outline steady.
-- The lookups are built on first use and kept (translations, icons, groups);
-- a mod that adds icon entries later calls Registry.resetTranslatedCaches.
-- ============================================================================

require "ZeD/ContextIcons"   -- provides ZeD.ContextIcons
require "ZeD/ContextPxIcons" -- provides ZeD.ContextPxIcons (the pixel icon for each picture)
require "ZeD/Tr"              -- ZeD.tr

ZeD = ZeD or {}
ZeD.ContextMenu = ZeD.ContextMenu or {}

--- A supported mod's touch on each row ZeD builds from the game's menu: fn(def, option, vanillaMenu), run in pcall
--- after the row is made (def.onFire, the row's run, may be wrapped). Registered again under the same id: replaced.
ZeD.ContextMenu.decorators = ZeD.ContextMenu.decorators or {}
function ZeD.ContextMenu.addDecorator(id, fn)
    for _, d in ipairs(ZeD.ContextMenu.decorators) do
        if d.id == id then d.fn = fn; return end
    end
    ZeD.ContextMenu.decorators[#ZeD.ContextMenu.decorators + 1] = { id = id, fn = fn }
end

local Registry = {}

-- ============================================================================
-- CATEGORY KEYWORD MAP
-- Matched at the start of a word in option names, first match wins, case-insensitive:
-- "Treat Problem" is no Eat and "Turn Headlights on" no Light (Hermit, Dec 23 2026; QA's c04-B4).
-- A list of (keyword, category) pairs rather than a plain table: pairs()
-- walks a table in no fixed order, and the match order must never change.
--
-- Category order: USE -> ACTION -> CRAFT -> EQUIP -> TRANSFER -> INFO -> ADMIN
-- Unknown names fall back to ACTION. DEBUG_LOG_UNKNOWN_CATEGORIES logs each
-- unknown name once, so the map can grow from real play.
-- ============================================================================

Registry.CATEGORIES = { "USE", "ACTION", "CRAFT", "EQUIP", "TRANSFER", "INFO", "ADMIN" }

Registry.CATEGORY_KEYWORDS = {
    -- USE
    { "Eat",         "USE" },
    { "Drink",       "USE" },
    { "Refill",      "USE" },
    { "Empty",       "USE" },
    { "Sleep",       "USE" },
    { "Rest",        "USE" },
    { "Read",        "USE" },
    { "Reread",      "USE" },
    { "Light",       "USE" },
    { "Extinguish",  "USE" },

    -- ACTION
    { "Open",        "ACTION" },
    { "Close",       "ACTION" },
    { "Unlock",      "ACTION" },
    { "Lock",        "ACTION" },
    { "Climb",       "ACTION" },
    { "Walk to",     "ACTION" },
    { "Loot",        "ACTION" },
    { "Attach",      "ACTION" },
    { "Detach",      "ACTION" },
    { "Rotate",      "ACTION" },
    { "Sit",         "ACTION" },
    { "Stand",       "ACTION" },

    -- CRAFT
    { "Craft",       "CRAFT" },
    { "Cook",        "CRAFT" },
    { "Cut",         "CRAFT" },
    { "Mix",         "CRAFT" },
    { "Rip",         "CRAFT" },
    { "Sew",         "CRAFT" },
    { "Repair",      "CRAFT" },
    { "Sharpen",     "CRAFT" },
    { "Disassemble", "CRAFT" },
    { "Recipe",      "CRAFT" },

    -- EQUIP
    { "Equip",       "EQUIP" },
    { "Wear",        "EQUIP" },
    { "Unequip",     "EQUIP" },
    { "Hold",        "EQUIP" },

    -- TRANSFER
    { "Transfer",    "TRANSFER" },
    { "Grab",        "TRANSFER" },
    { "Take",        "TRANSFER" },
    { "Drop",        "TRANSFER" },
    { "Give",        "TRANSFER" },

    -- INFO
    { "Examine",     "INFO" },
    { "Inspect",     "INFO" },
    { "Info",        "INFO" },
    { "Mark",        "INFO" },
    { "Unmark",      "INFO" },
    { "Demark",      "INFO" },   -- (Dutch and Danish: the game's Unset Unwanted stays beside Set Unwanted)
    { "Afmark",      "INFO" },
    { "Share",       "INFO" },

    -- ADMIN
    { "Admin",       "ADMIN" },
    { "Teleport",    "ADMIN" },
    { "Spawn",       "ADMIN" },
    { "Godmode",     "ADMIN" },
    { "Toggle",      "ADMIN" },
    { "Rename",      "ADMIN" },
    { "Destroy",     "ADMIN" },
}

-- When true, each unknown option name prints once, so CATEGORY_KEYWORDS can
-- grow from real play. Flip it in the game console:
--   ZeD.ContextMenu.Registry.DEBUG_LOG_UNKNOWN_CATEGORIES = true
Registry.DEBUG_LOG_UNKNOWN_CATEGORIES = false
Registry._loggedUnknowns = {}

-- ----------------------------------------------------------------------------
-- TRANSLATED KEYS
-- The keyword list above and the icon table are written in English. For other
-- languages the same words come from vanilla's own translation keys
-- (ZeD.ContextIconKeys and ZeD.ContextCategoryKeys, generated into
-- ContextIcons.lua by tools/i18n/rekey_icons.py). Each key is read through
-- getText once, the first time a menu needs it; the English words stay as the
-- fallback for options that mods add without keys.
-- ----------------------------------------------------------------------------

-- Stand-ins passed as getText arguments, so a key with %1..%4 in it comes back
-- with these marks where the values go. That is how a label with a changing
-- part ("Empty %1") becomes a pattern instead of one fixed word.
local SENTINELS = { string.char(1), string.char(2), string.char(3), string.char(4) }

-- A key is a translation key ("ContextMenu_Walk_to") or an item type
-- ("Base.Sausage"); anything with spaces is an English display name.
local function looksLikeKey(name)
    if type(name) ~= "string" then return false end
    return name:find("^%a[%w]*_[%w_]+$") ~= nil or name:find("^%a+%.[%w_]+$") ~= nil
end

local function isItemType(key)
    return key:find("^%a+%.[%w_]+$") ~= nil
end

-- Returns the key's text in the player's language and whether it holds
-- placeholders, or nil when the game has no text for it.
local function translateKey(key)
    local ok, text
    if isItemType(key) then
        if not getItemNameFromFullType then return nil end
        ok, text = pcall(getItemNameFromFullType, key)
        if ok and type(text) == "string" and text ~= "" and text ~= key then return text, false end
        return nil
    end
    ok, text = pcall(getText, key, SENTINELS[1], SENTINELS[2], SENTINELS[3], SENTINELS[4])
    if not ok or type(text) ~= "string" or text == "" or text == key then return nil end
    for i = 1, #SENTINELS do
        if text:find(SENTINELS[i], 1, true) then return text, true end
    end
    return text, false
end

local _localizedCategories = nil   -- { {lowercase word, category}, ... } in the player's language

-- WHAT A ROW'S NAME ALONE DECIDES (its group, its icon, its id), kept by name (the hitch hunt, Dec 21 2026): a menu
-- with 1,200 recipe rows inside asked each of these 1,200 times, each a walk through the group words, the label
-- patterns and four gsubs (50 ms for the groups alone). Forgotten with the translations (resetTranslatedCaches),
-- and whole past NAMES_MAX things kept (three to a name: a big collection's blow torch alone brings 1,231 names, and
-- 4,000 held less than two such menus, so the next one found them forgotten).
local NAMES_MAX = 36000
local _byName = { n = 0, cat = {}, icon = {}, id = {}, word = {} }
local function namesForget() _byName.n, _byName.cat, _byName.icon, _byName.id, _byName.word = 0, {}, {}, {}, {} end
local function nameKept(kind, name, v)
    if _byName.n >= NAMES_MAX then namesForget() end
    _byName[kind][name] = v
    _byName.n = _byName.n + 1
    return v
end

local function firstWordOf(s)
    local sp = s:find(" ", 1, true)
    if sp then return s:sub(1, sp - 1) end
    return s
end

-- True when the text holds a Chinese, Japanese or Korean character (code 0x2E80
-- and up), where one character is already a whole word. Kahlua strings are
-- Java strings, so byte() reads a whole character's code, not one UTF-8 byte.
local function hasWideChar(s)
    for i = 1, #s do
        if string.byte(s, i) >= 0x2E80 then return true end
    end
    return false
end

-- A group word has to be long enough not to turn up inside unrelated labels:
-- three letters, or a single character in Chinese, Japanese or Korean.
local function wordLongEnough(low)
    return #low >= 3 or (#low >= 1 and hasWideChar(low))
end

local function buildLocalizedCategories()
    _localizedCategories = {}
    local rows = ZeD.ContextCategoryKeys
    if not rows then return end
    local byKeyword = {}
    for _, row in ipairs(rows) do
        local list = byKeyword[row[1]]
        if not list then list = {}; byKeyword[row[1]] = list end
        list[#list + 1] = row
    end
    -- (a word that is the English one too, Norwegian's Info, is the English pass's in an English game alone: that pass
    -- wants the start of a word, and a language that joins its words has it inside them, Delinfo. Dec 23 2026)
    local okLang, lang = pcall(function() return tostring(Translator.getLanguage():name()) end)
    local inEnglish = not okLang or lang == "EN"
    local seen = {}
    -- Words taken whole from a key go first. Words that are only the first word
    -- of a longer key ("first" rows) come second, so a common opening word such
    -- as "Take" never claims a label a whole-word key already owns. Within each
    -- round the English list order is kept, which is the category order.
    for round = 1, 2 do
        local wantFirstWord = (round == 2)
        for _, pair in ipairs(Registry.CATEGORY_KEYWORDS) do
            local english = string.lower(pair[1])
            for _, row in ipairs(byKeyword[pair[1]] or {}) do
                local firstOnly = row[#row] == "first"
                if firstOnly == wantFirstWord then
                    local last = #row
                    if firstOnly then last = last - 1 end
                    for i = 2, last do
                        local text, hasPlaceholder = translateKey(row[i])
                        if text and not hasPlaceholder then
                            if firstOnly then text = firstWordOf(text) end
                            local low = string.lower(text)
                            if wordLongEnough(low) and (low ~= english or not inEnglish) and not seen[low] then
                                seen[low] = true
                                _localizedCategories[#_localizedCategories + 1] = { low, pair[2] }
                            end
                        end
                    end
                end
            end
        end
    end
end

-- True when word (small letters) stands at the start of a word in lower.
local function atWordStart(lower, word)
    local at = string.find(lower, word, 1, true)
    while at do
        if at == 1 or not string.find(string.sub(lower, at - 1, at - 1), "%a") then return true end
        at = string.find(lower, word, at + 1, true)
    end
    return false
end

-- The group the English keyword list gives a name, or nil when no keyword is in it.
function Registry.englishCategory(name)
    local lower = string.lower(tostring(name or ""))
    for _, pair in ipairs(Registry.CATEGORY_KEYWORDS) do
        if atWordStart(lower, string.lower(pair[1])) then return pair[2] end
    end
    return nil
end

-- Whole labels in the player's language with a known group: { lowercase label = group }.
-- A label that is exactly a known option ("Equip Primary" in Russian opens with the word for
-- "take") keeps that option's group, ahead of any group word found inside it.
function Registry.exactCategories()
    if Registry._exactCategories then return Registry._exactCategories end
    local exact = {}
    Registry._exactCategories = exact
    local function add(key, cat)
        if not (key and cat) then return end
        local text, hasPlaceholder = translateKey(key)
        if text and not hasPlaceholder then
            local low = string.lower(text)
            -- a label the English keyword list already places elsewhere keeps that group
            -- (English "Open and Drink" stays with Drink, not Open)
            local eng = Registry.englishCategory(text)
            if exact[low] == nil and (eng == nil or eng == cat) then exact[low] = cat end
        end
    end
    local groupOf = {}
    for _, pair in ipairs(Registry.CATEGORY_KEYWORDS) do groupOf[pair[1]] = pair[2] end
    -- the group rows: the whole-text rows first, then the first-word rows' whole text
    for round = 1, 2 do
        for _, row in ipairs(ZeD.ContextCategoryKeys or {}) do
            local last = #row
            local firstOnly = row[last] == "first"
            if firstOnly then last = last - 1 end
            if firstOnly == (round == 2) then
                for i = 2, last do add(row[i], groupOf[row[1]]) end
            end
        end
    end
    -- the icon rows: each key's text takes the group its English name has
    for _, rows in ipairs({ ZeD.ContextIconKeys or {}, ZeD.ContextIconVerbKeys or {} }) do
        for _, row in ipairs(rows) do
            local cat = Registry.englishCategory(row[1])
            if cat then
                for i = 2, #row do add(row[i], cat) end
            end
        end
    end
    return exact
end

-- The English group words in small letters, made once (the hitch hunt, Dec 21 2026: a name not seen before lowered
-- each of them again, some 150 new strings a name, 1,200 names in a big collection's blow torch menu). Made anew when
-- the list is another or has another length (a mod may add its own words).
local _kwLow, _kwOf, _kwN = nil, nil, 0
local function keywordsLow()
    local kw = Registry.CATEGORY_KEYWORDS
    if _kwLow and _kwOf == kw and _kwN == #kw then return _kwLow end
    local l = {}
    for i = 1, #kw do l[i] = { string.lower(kw[i][1]), kw[i][2] } end
    _kwLow, _kwOf, _kwN = l, kw, #kw
    return l
end

-- The group an option's name sorts under: a whole known label first, then the
-- player's language's group words, then the English keywords; ACTION when
-- nothing matches.
function Registry.categorize(optionName)
    if not optionName or optionName == "" then return "ACTION" end
    local kept = _byName.cat[optionName]
    if kept then return kept end
    local lower = string.lower(optionName)
    -- a label that is exactly a known option keeps that option's group
    local whole = Registry.exactCategories()[lower]
    if whole then return nameKept("cat", optionName, whole) end
    -- the player's language first, then the English words
    if not _localizedCategories then buildLocalizedCategories() end
    local lc = _localizedCategories
    for i = 1, #lc do
        local pair = lc[i]
        if string.find(lower, pair[1], 1, true) then
            return nameKept("cat", optionName, pair[2])
        end
    end
    local kw = keywordsLow()
    for i = 1, #kw do
        local pair = kw[i]
        if atWordStart(lower, pair[1]) then
            return nameKept("cat", optionName, pair[2])
        end
    end
    nameKept("cat", optionName, "ACTION")
    if Registry.DEBUG_LOG_UNKNOWN_CATEGORIES and not Registry._loggedUnknowns[optionName] then
        Registry._loggedUnknowns[optionName] = true
        print("[ZeD.ContextMenu] uncategorized option name: '" .. optionName .. "' -> ACTION")
    end
    return "ACTION"
end

-- ============================================================================
-- ICON TEXTURE RESOLUTION
-- Vanilla options may already carry iconTexture or itemForTexture; otherwise
-- option.name is looked up in ZeD.ContextIcons, a large English-keyed map to
-- the SmashIcons PNG set. Translation keys are resolved to display names
-- first, so the lookup works in every language.
-- ============================================================================

-- A picture name with a ZeD pixel icon (ZeD.ContextPxIcons) gives its texture
-- for a 16 px box and its id: the cell draws the id's drawing that fits its
-- icon box, at its own size (ZeD.Atoms.drawPxIcon). A name a mod adds keeps
-- its picture from icons/.
local _iconCache = {}
local function getIconTexture(codepoint)
    if not codepoint then return nil end
    local id = ZeD.ContextPxIcons and ZeD.ContextPxIcons[codepoint]
    if id and ZeD.PxIcon and ZeD.PxIcon.has(id) then return ZeD.PxIcon.tex(id, 16), id end
    if _iconCache[codepoint] == nil then
        _iconCache[codepoint] = getTexture("media/textures/ZeD/icons/" .. codepoint .. ".png") or false
    end
    return _iconCache[codepoint] or nil
end

-- Exact-match cache: full option name (localized or raw) -> codepoint.
local _translatedNameCache = nil
-- First-word cache: leading word only -> codepoint. The fallback for option
-- names with a changing tail ("Read Doctor Magazine", "Repair Baseball Bat")
-- that the exact-match path would miss. Vanilla composes many labels as
-- getText("ContextMenu_X") .. " " .. target; the leading word survives that
-- and carries the action.
local _firstWordCache = nil

local function _firstWord(s)
    if not s then return nil end
    -- A plain find for a literal space. With plain=true a "%s" pattern is the
    -- two characters '%' and 's', not the whitespace class: it never matches,
    -- and "Place Item" would come back whole.
    local sp = s:find(" ", 1, true)
    if sp then return s:sub(1, sp - 1) end
    return s
end

-- Labels with a changing part ("Empty %1"): { Lua pattern, codepoint } pairs.
local _patternList = nil

-- A Lua pattern for a label that holds placeholders: the fixed words must match,
-- each placeholder matches any text. Returns nil when too little is fixed (a
-- label that is nearly all placeholder would match everything). Spaces and
-- punctuation do not count as fixed: "%2 (%1)" says nothing about the label.
local function patternForPlaceholderText(text)
    local fixed = text
    for i = 1, #SENTINELS do fixed = fixed:gsub(SENTINELS[i], "") end
    fixed = fixed:gsub("[%s%p]", "")
    if #fixed < 3 and not (#fixed >= 2 and hasWideChar(fixed)) then return nil end
    local p = text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
    for i = 1, #SENTINELS do p = p:gsub(SENTINELS[i], ".-") end
    -- the longest piece between the placeholders, as written: a label without it cannot match, and looking for it
    -- as plain text is far cheaper than trying the pattern (resolveIconForName; the hitch hunt, Dec 21 2026)
    local lit, piece = "", ""
    for i = 1, #text + 1 do
        local c = i <= #text and text:sub(i, i) or SENTINELS[1]
        if c == SENTINELS[1] or c == SENTINELS[2] or c == SENTINELS[3] or c == SENTINELS[4] then
            if #piece > #lit then lit = piece end
            piece = ""
        else
            piece = piece .. c
        end
    end
    return "^" .. p .. "$", lit
end

-- English names whose keys are put in the cache before everything else, so they keep
-- their icon when another option's translation reads exactly the same.
Registry.PRIORITY_NAMES = { ["Walk to"] = true }

local function buildTranslatedCache()
    _translatedNameCache = {}
    _firstWordCache = {}
    _patternList = {}
    local icons = ZeD.ContextIcons
    if not icons then return end

    -- A name already in the cache keeps its first icon, so the order below is
    -- the order of authority: keyed entries, then keys found for the English
    -- names, then the English names themselves.
    local function put(name, cp)
        if name and cp and _translatedNameCache[name] == nil then
            _translatedNameCache[name] = cp
        end
    end
    local function putKey(key, cp)
        local text, hasPlaceholder = translateKey(key)
        if not text then return end
        if hasPlaceholder then
            local pat, lit = patternForPlaceholderText(text)
            if pat then _patternList[#_patternList + 1] = { pat, cp, lit } end
        else
            put(text, cp)
        end
    end

    -- Pass 1a and 1b run twice. The first round takes the vanilla context-menu
    -- keys ("ContextMenu_...") only, the second everything else (interface and
    -- fluid wording, item names), so when two words read alike the option the
    -- player actually right-clicks wins over a label from another screen.
    -- Within a round, keyed entries come before the keys found for the English
    -- names, and the keyed entries are sorted so the result never changes
    -- between runs.
    local keyed = {}
    for name in pairs(icons) do
        if looksLikeKey(name) then keyed[#keyed + 1] = name end
    end
    table.sort(keyed)
    -- Rows are { English name, key, key, ... }; the icon is the English name's.
    -- ZeD.ContextIconKeys holds the keys that read exactly as the name;
    -- ZeD.ContextIconVerbKeys holds the keys that only start with a one-word
    -- name ("Open Door" under "Open"), so they come after.
    local rowSets = { ZeD.ContextIconKeys or {}, ZeD.ContextIconVerbKeys or {} }
    for round = 1, 2 do
        local contextOnly = (round == 1)
        -- Pass 0: the names that win when a language gives two options the same words
        -- (Chinese reads "Walk to" and "Move To" alike; Walk to keeps its icon).
        for _, rows in ipairs(rowSets) do
            for _, row in ipairs(rows) do
                local cp = icons[row[1]]
                if cp and Registry.PRIORITY_NAMES[row[1]] then
                    for i = 2, #row do
                        if (row[i]:sub(1, 12) == "ContextMenu_") == contextOnly then putKey(row[i], cp) end
                    end
                end
            end
        end
        -- Pass 1a: entries keyed by a translation key.
        for _, key in ipairs(keyed) do
            if (key:sub(1, 12) == "ContextMenu_") == contextOnly then putKey(key, icons[key]) end
        end
        -- Pass 1b: the keys found for the English names.
        for _, rows in ipairs(rowSets) do
            for _, row in ipairs(rows) do
                local cp = icons[row[1]]
                if cp then
                    for i = 2, #row do
                        if (row[i]:sub(1, 12) == "ContextMenu_") == contextOnly then putKey(row[i], cp) end
                    end
                end
            end
        end
    end

    -- Pass 1c: the display names as written (English, and any a mod adds
    -- without a key).
    for name, cp in pairs(icons) do put(name, cp) end

    -- Pass 2: the first-word index, built from the finished exact-match cache
    -- so names resolved from translation keys contribute their localized
    -- first words too. Only single-word entries go in: a bare "Equip" is the
    -- answer for any "Equip <thing>" label, while a multi-word entry such as
    -- "Equip Primary" stays out, so its leading word never claims labels that
    -- belong to the bare verb.
    for name, cp in pairs(_translatedNameCache) do
        local fw = _firstWord(name)
        if fw and fw ~= name then
            -- A multi-word entry stays out of the first-word index: its
            -- leading word must not claim other labels. With no bare entry,
            -- no answer is the right answer.
        elseif fw then
            -- Single-word map entry: it IS the first-word answer.
            if _firstWordCache[fw] == nil then
                _firstWordCache[fw] = cp
            end
        end
    end
end

-- When true, prints each unmatched option name once, so the icon map can grow
-- from real play. Flip it in the game console:
--   ZeD.ContextMenu.Registry.DEBUG_LOG_UNKNOWN_ICONS = true
Registry.DEBUG_LOG_UNKNOWN_ICONS = false
Registry._loggedUnknownIcons = {}

-- (also hands back "word" or "pattern" when the name is not on the map itself, only its first word or a "Fill %1")
local function resolveIconForName(optionName)
    if not optionName or not ZeD.ContextIcons then return nil end
    if not _translatedNameCache then buildTranslatedCache() end

    -- Exact match wins. Handles both direct display labels ("Walk to") and
    -- IGUI/ContextMenu_* localized forms ("Eat" from ContextMenu_Eat).
    local cp = _translatedNameCache[optionName]
    if cp then return getIconTexture(cp) end

    -- (a name seen before: the icon its patterns or first word gave, false for none)
    local kept = _byName.icon[optionName]
    if kept then
        local tex, px = getIconTexture(kept)
        return tex, px, _byName.word[optionName] and "word" or "pattern"
    end
    if kept == false and not Registry.DEBUG_LOG_UNKNOWN_ICONS then return nil end

    -- Labels with a changing part ("Empty %1" in the player's language).
    -- (its longest fixed piece first, as plain text: only a label that holds it is tried against the pattern)
    local pl = _patternList
    for i = 1, #pl do
        local entry = pl[i]
        local lit = entry[3]
        if (lit == nil or lit == "" or string.find(optionName, lit, 1, true)) and string.find(optionName, entry[1]) then
            local tex, px = getIconTexture(nameKept("icon", optionName, entry[2]))
            return tex, px, "pattern"
        end
    end

    -- First-word fallback for labels with a changing tail: "Read Doctor
    -- Magazine" -> first word "Read" -> the Read icon. Only labels with a
    -- space get here; bare words already took the exact path.
    local fw = _firstWord(optionName)
    if fw and fw ~= optionName then
        cp = _firstWordCache and _firstWordCache[fw]
        if cp then
            nameKept("icon", optionName, cp)
            nameKept("word", optionName, true)
            local tex, px = getIconTexture(cp)
            return tex, px, "word"
        end
    end
    if kept == nil and type(optionName) == "string" then nameKept("icon", optionName, false) end

    if Registry.DEBUG_LOG_UNKNOWN_ICONS and not Registry._loggedUnknownIcons[optionName] then
        Registry._loggedUnknownIcons[optionName] = true
        print("[ZeD.ContextMenu] no icon mapping for option name: '"
              .. tostring(optionName) .. "' (first word: '"
              .. tostring(fw) .. "')")
    end
    return nil
end

--- The icon for an option's name: its texture and, for a ZeD pixel icon, the
--- icon's id; nil when the map has none.
Registry.resolveIconForName = resolveIconForName

--- Forget what was read from the translations, so the next menu reads it again.
--- Call after a mod adds entries to ZeD.ContextIcons once menus are already open.
function Registry.resetTranslatedCaches()
    _translatedNameCache = nil
    _firstWordCache = nil
    _patternList = nil
    _localizedCategories = nil
    Registry._exactCategories = nil
    namesForget()
end

-- For checking another language in the game console: how much of the map the
-- current language filled in, and what a given label resolves to.
--   ZeD.ContextMenu.Registry.debugTranslated("Marcher vers")
function Registry.debugTranslated(label)
    if not _translatedNameCache then buildTranslatedCache() end
    if not _localizedCategories then buildLocalizedCategories() end
    local names, patterns, words = 0, #_patternList, #_localizedCategories
    for _ in pairs(_translatedNameCache) do names = names + 1 end
    print("[ZeD.ContextMenu] language map: " .. names .. " names, " .. patterns
          .. " patterns, " .. words .. " group words")
    if label then
        local cp = _translatedNameCache[label]
        local how = cp and "exact" or nil
        if not cp then
            for _, entry in ipairs(_patternList) do
                if string.find(label, entry[1]) then cp = entry[2]; how = "pattern"; break end
            end
        end
        if not cp then
            local fw = _firstWord(label)
            cp = fw ~= label and _firstWordCache[fw] or nil
            if cp then how = "first word" end
        end
        print("[ZeD.ContextMenu] '" .. tostring(label) .. "' icon: " .. tostring(cp)
              .. " (" .. tostring(how) .. "), group: " .. Registry.categorize(label))
    end
end

-- ============================================================================
-- ACTIONDEF CONSTRUCTION
-- Walks ISContextMenu.options and their submenus to build the tree the ZeD
-- menus render. An ActionDef: id, name, category, the icon fields, live
-- disabled/stateKind/state functions, body (the balloon's text), onFire,
-- children, and vanillaRef - the vanilla option table itself, kept so:
--   - onFire can dispatch through the original onSelect
--   - onHighlight callbacks (the game's own outline on what an option acts
--     on, and some mods' server-side gating) still fire - the menus tell the
--     game's menu through Registry.highlight on selection change
--   - notAvailable / isDisabled / badColor flags stay live when mods mutate
--     them after the menu is built
-- ============================================================================

local function tellMenu(menu, opt)
    -- an option that throws while it is let go would stay held and every row after it
    -- would throw too: forget it and light the new one
    if not pcall(menu.checkHighlightedOption, menu, opt) and menu.highlightedOption ~= opt then
        menu.highlightedOption = nil
        pcall(menu.checkHighlightedOption, menu, opt)
    end
end

--- The row a menu of ours has selected, told to the game's menu: the game's own
--- checkHighlightedOption, so the option's onHighlight gets what the game gives
--- it (option, menu, on/off, its params), the last row is let go first, and an
--- animal row that asks to be called every frame gets those calls. Calling
--- onHighlight(option, true) directly would hand the object through as nil: no
--- outline, and an exception on the rows that index it. holder is the strip or
--- the list; a nil def lets go of whatever is lit (a menu closing must, or the
--- outline stays on the world object). A row of a submenu lives on that
--- submenu's menu, so leaving one lets the old menu go.
function Registry.highlight(holder, def)
    local opt = def and def.vanillaRef or nil
    local menu = opt and def._vanillaMenu or nil
    if menu and not menu.checkHighlightedOption then menu = nil end
    local was = holder._hlMenu
    if was and was ~= menu then
        was._zedLit = nil
        tellMenu(was, nil)
    end
    holder._hlMenu = menu
    holder._hlDef = def   -- (the lit row, found again when the menu is rebuilt in place: ModSupport/ResponsiveUI.lua)
    if menu then
        menu._zedLit = true
        tellMenu(menu, opt)
    end
end

-- The game's menu stays in the UI, parked off screen, so every mouse move lands outside it
-- and the game's handler puts its lit option out. ZeD lights it again only at the next
-- prerender, after the world has drawn, so the outline flickered while the mouse moved.
-- While ZeD holds the menu its option stays lit; the rest of the game's handler still runs.
-- (A Lua reload wraps the wrapper again; harmless, each layer only sets the lit option
-- aside and puts it back.)
require "ISUI/ISContextMenu"
local origMoveOutside = ISContextMenu.onMouseMoveOutside
function ISContextMenu:onMouseMoveOutside(dx, dy)
    if not self._zedLit then return origMoveOutside(self, dx, dy) end
    local lit = self.highlightedOption
    self.highlightedOption = nil
    origMoveOutside(self, dx, dy)
    self.highlightedOption = lit
end

-- The game's highlight functions end by telling the inventory pages, which then light
-- their own open container. With ZeD's windows up those pages are hidden and their
-- update never runs, so nothing would ever put that outline out: a page that isn't
-- showing has nothing to light. (Safe mode's pages show, and go on as the game does.)
-- (A Lua reload wraps it again; harmless, each layer asks the same question.)
require "ISUI/ISInventoryPage"
local origObjHl = ISInventoryPage.OnObjectHighlighted
function ISInventoryPage.OnObjectHighlighted(playerNum, object, isHighlighted)
    local vi, vl = getPlayerInventory(playerNum), getPlayerLoot(playerNum)
    if (vi and vi:getIsVisible()) or (vl and vl:getIsVisible()) then
        return origObjHl(playerNum, object, isHighlighted)
    end
end

-- A stable id from the option name; a name with nothing usable in it falls
-- back to opt_<index>.
local function idFromName(name, index)
    local base = name and _byName.id[name]
    if not base then
        base = (name or "opt"):lower():gsub("[^%w]+", "_"):gsub("_+", "_"):gsub("^_", ""):gsub("_$", "")
        if name and type(name) == "string" then nameKept("id", name, base) end
    end
    if base == "" then base = "opt_" .. tostring(index) end
    return base
end

-- Vanilla tooltip text carries rich-text tags (<LINE>, <INDENT:20>, <RGB:1,0,0>).
-- The strip's bubble and the list draw plain text, so line breaks become real
-- ones and every other tag is dropped.
local function plainTip(s)
    s = tostring(s or "")
    s = s:gsub("<[Ll][Ii][Nn][Ee]>", "\n"):gsub("<[Bb][Rr]>", "\n")
    s = s:gsub("<[^>]*>", " ")
    s = s:gsub("[ \t]+", " "):gsub(" *\n *", "\n")
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- (Nov 14 2026, punch list 200: the last way to a picture when nothing above gave one, so the
-- strip shows the thing (Disassemble's furniture) instead of a letter: the tooltip's picture,
-- else the sprite of the world object in the option's target or parameters. Item and world
-- sprites are already colored: never tinted.)
local function objectIconOf(option)
    local tt = option.toolTip
    local ok, tex = pcall(function() return tt and tt.texture end)
    if ok and tex then return tex end
    local cands = { option.target, option.param1, option.param2, option.param3 }
    for i = 1, 4 do
        local c = cands[i]
        local ok2, t = pcall(function()
            if type(c) == "table" and c.moveProps and c.moveProps.spriteName then
                return getTexture(c.moveProps.spriteName)
            end
            local obj = c
            if type(c) == "table" and c.object then obj = c.object end
            -- (not a person or an animal: a player's sprite is named "Male" or "Female", and the game's DBG rows, which
            -- carry the player as their target, drew that sprite's sign. Hermit's odd icon, punch 313, found by QA Dec 11)
            if obj and instanceof(obj, "IsoObject") and not instanceof(obj, "IsoGameCharacter") and obj:getSprite() then
                return getTexture(obj:getSprite():getName())
            end
        end)
        if ok2 and t then return t end
    end
    return nil
end

--- True when the game's menu (or the menu its submenu hangs from) set zedKeepOrder = true: both looks keep its
--- rows in the order they were added and draw each option's own iconTexture (no name-to-icon map, no regrouping,
--- no pins first, no "More" flattening). ISContextMenu.get clears it (Overrides/ContextMenu.lua), so a caller sets
--- it after get, before the next frame. (QA belt row run, Nov 22 2026)
function Registry.keepsOrder(menu)
    local m, hops = menu, 0
    while type(m) == "table" and hops < 8 do
        if m.zedKeepOrder == true then return true end
        m, hops = m.parent, hops + 1
    end
    return false
end

-- (punch 313, Dec 11 2026) The game's debug rows draw its beetle item picture (ISContextMenu:addDebugOption) or its
-- bug icon; on a server an admin's every right-click has one, Tools. True for either picture.
local function isGameBug(tex)
    local ok, name = pcall(function() return tex:getName() end)
    if not ok or type(name) ~= "string" then return false end
    return name:find("Plumpabug", 1, true) ~= nil or name:find("BugIcon", 1, true) ~= nil
end

-- (punch 313) The game names a bed's row for its tile and draws a cut piece of the bed's sprite there; the row opens
-- Rest and Sleep (ISWorldObjectContextMenuLogic.doBedMenu; a chair's row opens Rest too). True when a child row acts
-- on something with the tile's bed flag, which that menu asks for, that is named as one: seats, benches, tables and
-- coffins have the flag too. CustomName is the game's own English, in every language. (punch 353, B10 and C3)
-- (QA's F9, Dec 24 2026: it asked for a bed type, and the Crafted Bed, the Prisoners Bed and the Makeshift Mattress have
-- none: the game sleeps on them as an average bed)
local BED_NAMES = { "Bed", "Sleeping Bag", "Tent", "Shelter", "Mattress" }
local function opensBed(children)
    for _, ch in ipairs(children) do
        local o = ch.vanillaRef
        if o then
            local cands = { o.target, o.param1, o.param2, o.param3 }
            for i = 1, 4 do
                local c = cands[i]
                local ok, bed = pcall(function()
                    local pr = instanceof(c, "IsoObject") and c:getProperties()
                    if not pr or not pr:has(IsoFlagType.bed) then return false end
                    local nm = tostring(pr:get("CustomName") or "")
                    for _, b in ipairs(BED_NAMES) do if string.find(nm, b, 1, true) then return true end end
                    return false
                end)
                if ok and bed then return true end
            end
        end
    end
    return false
end

-- (Dec 17 2026, QA's release test with -debug) The rows under the game's Debug row (Researchable Recipe, Show Recipes
-- Used In and its list) come with no picture; each that found none takes the Debug row's bug, all the way down.
local function bugDown(def)
    if def.pxIcon ~= "bug" or not def.children then return end
    for _, ch in ipairs(def.children) do
        if not ch.iconTexture then ch.iconTexture, ch.pxIcon, ch.iconTintable = ZeD.PxIcon.tex("bug", 16), "bug", true end
        bugDown(ch)
    end
end

-- (punch 353, B10) A row named after a thing and not after what it does: "Single Bed with Black Frame" drew the gun of
-- "Single", "Blue Armchair" the paint. how: what resolveIconForName found the icon by. A piece of furniture in the
-- Disassemble list carries its moveProps; the world menu's rows for a bed, a chair or a sink open a list and have the
-- thing's own picture ("Fill <bucket>" with a list says what it does, so a pattern keeps its icon there).
-- The clothing dryer's row, and a combo washer/dryer's, open a list and have no picture: named after a thing when the
-- list's first row acts on one of that name; its picture then, cut as the game cuts the others' (C4).
local function listsAThing(option, menu)
    local ok, tex = pcall(function()
        local sub = menu:getSubMenu(option.subOption)
        local o = sub and sub.options and sub.options[1]
        if not o then return nil end
        local cands = { o.target, o.param1, o.param2, o.param3 }
        for i = 1, 4 do
            local c = cands[i]
            local pr = c ~= nil and instanceof(c, "IsoObject") and c:getProperties()
            local nm = pr and pr:get("CustomName")
            if nm then
                local gr = pr:get("GroupName")
                if Translator.getMoveableDisplayName(gr and (gr .. " " .. nm) or nm) == option.name then
                    local t = c:getSpriteName() and getTexture(c:getSpriteName())
                    return t and t:splitIcon() or true
                end
            end
        end
        return nil
    end)
    return ok and tex or nil
end

local function namesAThing(option, how, menu)
    if how == nil then return false end
    if how == "word" and option.subOption then
        if option.iconTexture then return true end
        local tex = listsAThing(option, menu)
        if tex then return true, tex ~= true and tex or nil end
    end
    local cands = { option.target, option.param1, option.param2, option.param3 }
    for i = 1, 4 do
        local ok, props = pcall(function() local c = cands[i]; return type(c) == "table" and c.moveProps end)
        if ok and props then return true end
    end
    return false
end

-- Translate a single vanilla option into an ActionDef
local function makeActionDef(option, index, vanillaMenu, target)
    local def = {}
    def.id = idFromName(option.name, index)
    def.name = option.name
    def.category = Registry.categorize(option.name)
    def.vanillaRef = option   -- for onHighlight / reactivity
    -- ZeD's icon map comes first: the action's own icon (a needle for
    -- "Suture") instead of the item sprite vanilla ships via itemForTexture,
    -- which put the cigarette-pack picture on every option of a cigarette
    -- pack. Vanilla's texture is the fallback when the map has no entry.
    -- ZeD textures are white-on-transparent shapes, so the renderer tints
    -- them to the cell's foreground color (iconTintable = true). Vanilla's
    -- iconTexture / itemForTexture are already colored and must not be
    -- tinted: an item sprite collapsed to one color is destroyed.
    -- A menu that set zedKeepOrder (the belt's bag menu) draws each row's own icon as it was added: no
    -- name-to-icon map, no bag fallback, no tint, and one group for every row, so no rule splits the rows.
    -- (QA belt row run, Nov 22 2026)
    local keep = Registry.keepsOrder ~= nil and Registry.keepsOrder(vanillaMenu)
    local own   -- (a thing's own picture, where the game gave its row none)
    if keep then
        def.category = "ACTION"
        def.iconTexture = option.iconTexture or nil
    else
        local how
        def.iconTexture, def.pxIcon, how = resolveIconForName(option.name)
        if how then
            local thing, tex = namesAThing(option, how, vanillaMenu)
            if thing then def.iconTexture, def.pxIcon, own = nil, nil, tex end
        end
    end
    if def.iconTexture then
        -- (a kept-order row's own texture is already colored: never tinted)
        def.iconTintable = not keep
    else
        def.iconTexture = option.iconTexture or own or nil
        if not def.iconTexture and option.itemForTexture and option.itemForTexture.getTexture then
            local ok, tex = pcall(function() return option.itemForTexture:getTexture() end)
            if ok then def.iconTexture = tex end
        end
    end
    -- (punch 313) the game's debug picture: ZeD's own bug
    if not keep and option.iconTexture and def.iconTexture == option.iconTexture and isGameBug(option.iconTexture)
            and ZeD.PxIcon and ZeD.PxIcon.has("bug") then
        def.iconTexture, def.pxIcon, def.iconTintable = ZeD.PxIcon.tex("bug", 16), "bug", true
    end

    -- An option ZeD adds may say more than vanilla's fields (the loadouts'
    -- Save to outfit / Save to loadout): zedPx = its pixel icon's id,
    -- zedCategory = its group (a rule between groups in the list look), zedCheck =
    -- a checkbox (true / false) in the icon's place in both looks.
    if option.zedPx and ZeD.PxIcon and ZeD.PxIcon.has(option.zedPx) then
        def.iconTexture, def.pxIcon, def.iconTintable = ZeD.PxIcon.tex(option.zedPx, 16), option.zedPx, true
    end
    -- (Nov 21 2026, QA B0-1) A row whose target is a bag (vanilla's Move to lists each worn or
    -- held bag by its own name, with the bag's ItemContainer as param1) gets the backpack icon
    -- when its name found none: Fanny Pack, Leather Satchel and every modded bag read alike.
    if not keep and not def.iconTexture and ZeD.PxIcon and ZeD.PxIcon.has("backpack") then
        local ok, isBag = pcall(function()
            local c = option.param1
            return c and instanceof(c, "ItemContainer") and c:getContainingItem() ~= nil
        end)
        if ok and isBag then
            def.iconTexture, def.pxIcon, def.iconTintable = ZeD.PxIcon.tex("backpack", 16), "backpack", true
        end
    end
    -- (QA rt_menus, Nov 24 2026: "no icon: Corpse") A row that moves things into a container named by its own name
    -- (Move to's loot row, called after the World window's container on show: a body, a car's trunk, a crate) gets
    -- that container's picture from the World window's strip, else the game's box. The container is the option's
    -- param1 (ZeD's Move to), or the game's loot page's for its Put in / loot row (onPutItems, param1 the player).
    if not keep and not def.iconTexture and ZeD_WorldWindow and ZeD_WorldWindow.containerIcon then
        local ok, inv, pn = pcall(function()
            local c = option.param1
            if c and instanceof(c, "ItemContainer") then return c, option.param2 end
            if ISInventoryPaneContextMenu and option.onSelect == ISInventoryPaneContextMenu.onPutItems and type(c) == "number" then
                local lp = getPlayerLoot(c)
                return lp and lp.inventory, c
            end
            return nil
        end)
        if ok and inv then
            def.iconTexture = ZeD_WorldWindow.containerIcon(inv, type(pn) == "number" and pn or 0)
            def.iconTrim = def.iconTexture ~= nil   -- (the game's container art: colored, cropped like an object's)
        end
    end
    if not keep and not def.iconTexture then   -- (punch list 200; untinted, cropped to its drawn pixels)
        def.iconTexture = objectIconOf(option)
        def.iconTrim = def.iconTexture ~= nil
    end
    if option.zedCategory then def.category = option.zedCategory end
    if option.zedCheck ~= nil then def.check = option.zedCheck and true or false end

    -- Live state: these close over the option table, so a flag a mod flips
    -- after the menu is built still reads true.
    def.disabled = function(_target)
        return option.isDisabled or option.notAvailable or false
    end
    def.stateKind = function(_target)
        if option.notAvailable or option.badColor then return "bad" else return "ok" end
    end
    -- The state row is the reason an action is gated ("Missing: Can Opener"),
    -- so it fills in only then. On a live action the balloon body already
    -- says the outcome; the same tooltip twice would say nothing new.
    def.state = function(_target)
        local gated = option.isDisabled or option.notAvailable or option.badColor
        if gated and option.toolTip and option.toolTip.description then
            return plainTip(option.toolTip.description)
        end
        return ""
    end

    -- Body text comes from the tooltip description alone. With none the body
    -- stays empty - never the option name, which the floating label already
    -- shows. The molecule collapses an empty body section.
    if option.toolTip and option.toolTip.description then
        def.body = plainTip(option.toolTip.description)
        -- the game's requirement list (label and value columns, green and red) kept as rows, so the
        -- balloon draws it in two columns with a check or cross per row (ZeD.RichTip); the tooltip's
        -- picture (the furniture's sprite) goes with it
        local RT = ZeD.RichTip
        if RT and RT.parse then
            local okR, rich = pcall(RT.parse, option.toolTip.description, option.name)
            if okR then def.bodyRich = rich end
        end
        local tex = option.toolTip.texture
        if tex and type(tex) ~= "string" then def.tipTex = tex end
    else
        def.body = nil
    end

    -- Fire: call original onSelect with target + preserved params.
    -- floor items stay in vanilla's shared floor container; vanilla's handlers transfer them themselves.
    def.onFire = function(_target)
        if not option.onSelect then return end
        local params = {}
        for i = 1, 10 do
            params[i] = option["param" .. i]
        end
        -- Vanilla onSelect signature: function(target_or_nil, param1, ..., param10)
        local selfArg = option.target
        if selfArg == nil then selfArg = _target end

        -- the player whose menu this is, set just before the option runs, as the game's own menu does
        -- (ISContextMenu:onMouseUp and onJoypadDown); a mod's handler reads it to know who clicked in split screen
        if ISContextMenu and vanillaMenu and type(vanillaMenu.player) == "number" then
            ISContextMenu.globalPlayerContext = vanillaMenu.player
        end
        pcall(option.onSelect, selfArg,
            params[1], params[2], params[3], params[4], params[5],
            params[6], params[7], params[8], params[9], params[10])
    end

    -- Recurse into submenus. Depth is not capped here; the organism shows one
    -- level at a time through its path state. Vanilla keeps submenus in
    -- instanceMap, reached by :getSubMenu(num) (ISContextMenu.lua:1225);
    -- there is no .subMenus field to read - a drill-in that looks for one
    -- sees no children and the menu closes as a leaf.
    def.subOption   = option.subOption   -- kept for the lazy drill-in (Registry._makeActionDef, below)
    def._vanillaMenu = vanillaMenu
    if option.subOption and vanillaMenu and vanillaMenu.getSubMenu then
        local ok, sub = pcall(function() return vanillaMenu:getSubMenu(option.subOption) end)
        if ok and sub and sub.options and #sub.options > 0 then
            def.children = {}
            for j, subOpt in ipairs(sub.options) do
                def.children[#def.children + 1] = makeActionDef(subOpt, j, sub, target)
            end
        end
    end
    if bugDown then bugDown(def) end   -- (sims load makeActionDef alone)
    -- (punch 313) a bed's row: ZeD's bed in place of the cut piece of the bed's sprite
    if not keep and def.children and option.iconTexture and def.iconTexture == option.iconTexture
            and ZeD.PxIcon and ZeD.PxIcon.has("bed") and opensBed(def.children) then
        def.iconTexture, def.pxIcon, def.iconTintable, def.iconTrim = ZeD.PxIcon.tex("bed", 16), "bed", true, nil
    end

    -- an option the game or a mod marks on or off (ISContextMenu:setOptionChecked sets checkMark): the row's
    -- checkbox, read live. Was: never drawn, on and off looked the same (QA, the admin map's switches, Dec 5 2026)
    if option.checkMark ~= nil then
        def.check = function() return option.checkMark == true end
    end

    -- a supported mod may add to the def (ModSupport/ResponsiveUI.lua: its keep-open options); unset without it.
    -- More than one mod: each adds its own through ZeD.ContextMenu.addDecorator (ModSupport/M13ReadingTweaks.lua)
    local deco = ZeD.ContextMenu and ZeD.ContextMenu.decorateDef
    if deco then pcall(deco, def, option, vanillaMenu) end
    for _, d in ipairs((ZeD.ContextMenu and ZeD.ContextMenu.decorators) or {}) do pcall(d.fn, def, option, vanillaMenu) end

    return def
end

--- The lazy drill-in path (ZeD_ContextMenu:confirm, ZeD_ContextList): some
--- mods fill a submenu only on hover, through option.onSubMenu, so the
--- build-time snapshot can miss children that appear when the player drills in.
Registry._makeActionDef = makeActionDef

--- A def's place among its siblings that outlives a rebuild of the menu: its name and which one of that name it
--- is (1 for the first). A menu rebuilt in place (ModSupport/ResponsiveUI.lua) finds its open submenus and its
--- selected row again by it. nil for a def not in the list.
function Registry.keyOf(list, def)
    if not def then return nil end
    local n = 0
    for _, d in ipairs(list or {}) do
        if d.name == def.name then n = n + 1 end
        if d == def then return def.name, n end
    end
    return nil
end

--- The index and def in list with that key (Registry.keyOf), or nil.
function Registry.findByKey(list, name, nth)
    if name == nil then return nil end
    local n = 0
    for i, d in ipairs(list or {}) do
        if d.name == name then
            n = n + 1
            if n == nth then return i, d end
        end
    end
    return nil
end

--- A def's children, filled the lazy way (onSubMenu, as the menus' drill-in does) when the build had none.
function Registry.childrenOf(def, target)
    if def.subOption and def._vanillaMenu and (not def.children or #def.children == 0) then
        local vm, opt = def._vanillaMenu, def.vanillaRef
        if opt and opt.onSubMenu then pcall(function() opt:onSubMenu(vm, opt) end) end
        if vm.getSubMenu then
            local ok, sub = pcall(function() return vm:getSubMenu(def.subOption) end)
            if ok and sub and sub.options and #sub.options > 0 then
                def.children = {}
                for j, so in ipairs(sub.options) do def.children[#def.children + 1] = makeActionDef(so, j, sub, target) end
                if bugDown then bugDown(def) end   -- (sims load makeActionDef alone)
            end
        end
    end
    return def.children
end

-- Names of submenus flattened into the parent list. Vanilla buckets overflow
-- inventory actions (Rename, Show Build Recipes Used...) under "More" so its
-- menu stays short. ZeD's strip carries overflow itself, so the extra drill
-- level is pure friction: those children are promoted to the top level at
-- the parent's position.
local FLATTEN_NAMES = {}
local function rememberFlattenName(key)
    FLATTEN_NAMES[key] = true
    if getText then
        local ok, t = pcall(getText, key)
        if ok and t then FLATTEN_NAMES[t] = true end
    end
end
rememberFlattenName("ContextMenu_More")
FLATTEN_NAMES["More"] = true   -- the English word too, should the key's text be missing

-- Returns true if name reads as a "More"-style overflow label, tolerating
-- trailing dots / ellipses / whitespace and localized forms (registered via
-- rememberFlattenName above).
local function looksLikeMore(name)
    if not name then return false end
    if FLATTEN_NAMES[name] then return true end
    -- Strip trailing dots / ellipses / whitespace, case-fold.
    local s = tostring(name):lower():gsub("[%s%.%?]+$", "")
    return s == "more"
end

-- Walks a tree once, in place. An entry whose name reads as "More":
--   - with children: they are spliced into the parent list at its position
--   - without: the entry goes (vanilla sometimes leaves a "More" stub with
--     nothing underneath)
-- Recurses into every surviving entry with children.
local function flattenMoreSubmenus(list)
    if not list then return end
    local i = 1
    while i <= #list do
        local def = list[i]
        if def.children and #def.children > 0 then
            -- Recurse first so child "More" entries flatten before splice
            flattenMoreSubmenus(def.children)
        end
        if looksLikeMore(def.name) then
            if def.children and #def.children > 0 then
                local children = def.children
                table.remove(list, i)
                for j = 1, #children do
                    table.insert(list, i + j - 1, children[j])
                end
                -- i stays put: the freshly spliced entries get looked at too
            else
                -- an orphan "More" with no children goes
                table.remove(list, i)
            end
        else
            i = i + 1
        end
    end
end

--- Builds the top-level ActionDef array from a vanilla ISContextMenu.
--- options:     vanillaMenu.options (array, 1-based)
--- target:      the world object(s) or inventory item(s) the menu acts on
--- vanillaMenu: the ISContextMenu instance (its getSubMenu reaches the submenus)
function Registry.buildActionsFromVanilla(options, target, vanillaMenu)
    local tree = {}
    if not options then return tree end
    for i, opt in ipairs(options) do
        tree[#tree + 1] = makeActionDef(opt, i, vanillaMenu, target)
    end
    -- a kept-order menu stays as built; the mark tells applyPins to leave it be (QA belt row run, Nov 22 2026)
    if Registry.keepsOrder(vanillaMenu) then
        tree.zedKeepOrder = true
        return tree
    end
    flattenMoreSubmenus(tree)
    return tree
end

-- ============================================================================
-- PINNED ACTIONS
-- Kept in the menu's player's ModData (pn; missing: player 1) under "ZeD_PinnedContextIds", as
-- { ["eat"] = true, ["disassemble"] = true, ... }. Matching is on
-- ActionDef.id, which derives from the option name as the player's language
-- writes it, so pins do not carry across languages.
-- ============================================================================

local function getPinsModData(pn)
    -- (a number only: split view hands in the menu's player; anything else is player 1, as before)
    local player = getSpecificPlayer(type(pn) == "number" and pn or 0)
    if not player then return nil end
    local md = player:getModData()
    if not md.ZeD_PinnedContextIds then
        md.ZeD_PinnedContextIds = {}
    end
    return md.ZeD_PinnedContextIds
end

--- The pinned ids ({ id = true }), straight from ModData.
function Registry.getPinnedIds(pn)
    return getPinsModData(pn) or {}
end

function Registry.isPinned(actionId, pn)
    local pins = getPinsModData(pn)
    return pins and pins[actionId] == true
end

function Registry.togglePin(actionId, pn)
    local pins = getPinsModData(pn)
    if not pins or not actionId then return end
    if pins[actionId] then pins[actionId] = nil else pins[actionId] = true end
end

--- Applies pins to a tree, in place: the tree comes back grouped in category
--- order, pinned actions first within their category, each stamped
--- def.pinned = true so the cell can draw the pin mark without asking again.
--- Lua's table.sort is not stable, so the order comes from buckets instead:
--- pinned in input order, then the rest in input order.
function Registry.applyPins(tree, _target, pn)
    -- (a kept-order menu's rows stay in the order they were added: Registry.keepsOrder) (QA belt row run, Nov 22 2026)
    if tree and tree.zedKeepOrder then return tree end
    local pins = getPinsModData(pn) or {}
    -- Mark pinned flags first
    for _, def in ipairs(tree) do
        if pins[def.id] then def.pinned = true end
        if def.children then
            for _, child in ipairs(def.children) do
                if pins[child.id] then child.pinned = true end
            end
        end
    end
    -- Group by category preserving input order, then flatten in CATEGORIES
    -- order with pinned-first per category
    local buckets = {}
    for _, cat in ipairs(Registry.CATEGORIES) do buckets[cat] = { pinned = {}, rest = {} } end
    local unknown = { pinned = {}, rest = {} }
    for _, def in ipairs(tree) do
        local b = buckets[def.category] or unknown
        if def.pinned then b.pinned[#b.pinned + 1] = def
        else               b.rest[#b.rest + 1] = def end
    end
    local flat = {}
    for _, cat in ipairs(Registry.CATEGORIES) do
        local b = buckets[cat]
        for _, def in ipairs(b.pinned) do flat[#flat + 1] = def end
        for _, def in ipairs(b.rest)   do flat[#flat + 1] = def end
    end
    for _, def in ipairs(unknown.pinned) do flat[#flat + 1] = def end
    for _, def in ipairs(unknown.rest)   do flat[#flat + 1] = def end
    -- Replace input contents in place so the caller's reference stays valid
    for i = #tree, 1, -1 do tree[i] = nil end
    for i, def in ipairs(flat) do tree[i] = def end
    return tree
end

-- ============================================================================
-- META FORMATTERS - the target card's meta line.
-- A short string for the item type, or "" when nothing is worth saying.
-- Checked most specific first.
-- ============================================================================

local function getField(obj, method) return obj[method] end   -- (one function for every lookup below, Dec 22 2026: a heading's scan makes hundreds)
local function safeCall(obj, method, ...)
    -- (the lookup itself inside pcall: a Java object the game doesn't expose to Lua, such as a java.lang.Class,
    -- throws on obj[method] before any pcall around the call could catch it. A player's report, Dec 5 2026)
    local okF, fn = pcall(getField, obj, method)
    if not okF or not fn then return nil end
    local ok, result = pcall(fn, obj, ...)
    if ok then return result end
    return nil
end

local function formatFluidMeta(item)
    local fc = safeCall(item, "getFluidContainer")
    if not fc then return nil end
    local amount = safeCall(fc, "getAmount") or 0
    local capacity = safeCall(fc, "getCapacity") or 0
    local fluidPart = ""
    local primary = safeCall(fc, "getPrimaryFluid")
    if primary then
        fluidPart = safeCall(primary, "getTranslatedName") or ""
    end
    if capacity > 0 then
        local txt = ZeD.tr("UI_ZeD_Meta_FluidAmount", string.format("%.1f", amount), string.format("%.1f", capacity))
        if fluidPart ~= "" then txt = txt .. " | " .. fluidPart end
        return txt
    end
    return fluidPart ~= "" and fluidPart or nil
end

local function formatFoodMeta(item)
    if not item or not item.getFreshness and not item.getHungerChange then return nil end
    local parts = {}
    local count = safeCall(item, "getCount") or safeCall(item, "getCurrentUses")
    if count and count > 1 then parts[#parts + 1] = "(" .. tostring(count) .. ")" end
    local hunger = safeCall(item, "getHungerChange")
    if hunger then
        parts[#parts + 1] = ZeD.tr("UI_ZeD_Meta_Hunger", string.format("%+d", math.floor(hunger * 100 + 0.5)))
    end
    local age = safeCall(item, "getAge")
    local offAge = safeCall(item, "getOffAge")
    if age and offAge and offAge > 0 then
        local freshPct = math.floor((1 - age / offAge) * 100 + 0.5)
        if freshPct < 50 then parts[#parts + 1] = ZeD.tr("Tooltip_food_Stale")
        elseif freshPct < 85 then parts[#parts + 1] = ZeD.tr("UI_ZeD_Meta_Ripe")
        else parts[#parts + 1] = ZeD.tr("Tooltip_food_Fresh") end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " | ")
end

local function formatWeaponMeta(item)
    local parts = {}
    -- weapons only: every item has a condition, and a clothing item must fall through to its own meta below
    if instanceof(item, "HandWeapon") then
        local c, m = safeCall(item, "getCondition"), safeCall(item, "getConditionMax")
        if c and m and m > 0 then
            parts[#parts + 1] = ZeD.tr("UI_ZeD_Meta_Condition", tostring(math.floor(c / m * 100 + 0.5)))
        end
    end
    local current = safeCall(item, "getCurrentAmmoCount")
    local max = safeCall(item, "getMaxAmmo")
    if current and max and max > 0 then
        parts[#parts + 1] = string.format("%d / %d", current, max)
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " | ")
end

local function formatClothingMeta(item)
    local parts = {}
    local wet = safeCall(item, "getWetness")
    if wet and wet > 0 then
        parts[#parts + 1] = ZeD.tr("UI_ZeD_Meta_Wet", math.floor(wet))
    end
    local bite = safeCall(item, "getBiteDefense")
    if bite and bite > 0 then
        parts[#parts + 1] = ZeD.tr("UI_ZeD_Meta_Bite", math.floor(bite))
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " | ")
end

local function formatLiteratureMeta(item)
    local pages = safeCall(item, "getNumberOfPages")
    local read = safeCall(item, "getAlreadyReadPages")
    if pages and pages > 0 then
        if read and read > 0 then
            return ZeD.tr("UI_ZeD_Meta_PagesRead", read, pages)
        end
        return ZeD.tr("UI_ZeD_Meta_Pages", pages)
    end
    return nil
end

-- A Java ArrayList (a world right-click's target: ArrayList<IsoObject>).
-- Java userdata in Kahlua exposes .size() and .get(i); that pair is the test.
local function isJavaList(v)
    return type(v) == "userdata" and v.size ~= nil and v.get ~= nil
end

-- A world right-click's target as the game really sends it: a Lua table of IsoObjects (vanilla's
-- ISObjectClickHandler builds it), where an inventory right-click's table holds items. The first entry tells
-- them apart: a userdata that is no InventoryItem is a world object (QA B5-5)
local function isWorldTable(v)
    if type(v) ~= "table" then return false end
    local first = v[1]
    if type(first) ~= "userdata" then return false end
    return not (instanceof and instanceof(first, "InventoryItem"))
end

-- A world target of either kind: how many objects it holds, and the one at index i (0-based, as a Java list is)
local function worldCount(list)
    if type(list) == "table" then return #list end
    local sz = 0
    pcall(function() sz = list:size() end)
    return sz
end
local function worldGet(list, i)
    if type(list) == "table" then return list[i + 1] end
    return list:get(i)
end

-- The first InventoryItem of an inventory selection. An inventory right-click
-- sends either { item1, item2, ... } or an ISInventoryPane-style wrapper
-- { items = { item1, ... }, ... }; both are read.
local function firstInventoryItem(t)
    if type(t) ~= "table" then return nil end
    local first = t[1]
    if type(first) == "table" and first.items and first.items[1] then
        return first.items[1]
    end
    return first
end

--- The target card's meta line for a menu target. Dispatches by probing for
--- methods rather than instanceof, which is the dearer check; only a weapon's
--- condition asks instanceof.
function Registry.getMetaFor(target)
    if not target then return "" end
    -- a world right-click (a Java ArrayList): no item meta applies - the
    -- target card shows the object's name and the meta stays empty
    if isJavaList(target) or isWorldTable(target) then return "" end
    -- an inventory right-click: the first selected item speaks for the selection
    local item = target
    if type(target) == "table" then
        item = firstInventoryItem(target) or item
    end
    if type(item) ~= "userdata" and type(item) ~= "table" then return "" end
    -- most specific first
    local m = formatFluidMeta(item)
    if m then return m end
    m = formatLiteratureMeta(item)
    if m then return m end
    m = formatFoodMeta(item)
    if m then return m end
    m = formatWeaponMeta(item)
    if m then return m end
    m = formatClothingMeta(item)
    if m then return m end
    return ""
end

-- The most telling object of a world right-click's ArrayList, for the target
-- card. In order:
--   1. a character (player, zombie, animal, NPC) - anything with the
--      getDescriptor method
--   2. a named world object (door, window, vehicle, container) - a
--      getName()/getObjectName() that is non-empty and no placeholder
--   3. any IsoDeadBody
-- Nothing fits: returns nil, and the caller shows the floor.
-- (QA Dec 1: some objects answer a code name, "IsoHutch", "ButcherHook": not words for a heading) True for a
-- name that reads as code: an Iso class name, or one run of capitalised words with no space ("ButcherHook").
local function looksLikeCode(name)
    if name:match("^Iso%u") then return true end
    if not name:find(" ") and name:match("^%u%l+%u%l") then return true end
    return false
end
-- the game's own words for an object: its moveable name as the game translates it, or nil
local function moveableName(obj)
    local ok, n = pcall(function() return ISWorldObjectContextMenu.getMoveableDisplayName(obj) end)
    if ok and n and n ~= "" then return tostring(n) end
    return nil
end

local function pickWorldObject(list, actions)
    if not (isJavaList(list) or isWorldTable(list)) then return nil end
    local sz = worldCount(list)
    -- Pass 1: characters
    for i = 0, sz - 1 do
        local obj = worldGet(list, i)
        if obj and safeCall(obj, "getDescriptor") then
            return obj, (safeCall(obj, "getFullName")
                         or safeCall(obj, "getDisplayName")
                         or safeCall(obj, "getName")
                         or ZeD.tr("UI_ZeD_Target_Survivor"))
        end
    end
    -- Pass 1a (QA Dec 1: a car's menu had nothing to name it, then the game's untranslated "Vehicle" row named it): a car on the clicked square heads the menu with its
    -- name as the game writes it ("Chevalier Dart"), as the simple dash's heading does
    for i = 0, sz - 1 do
        local o = worldGet(list, i)
        local sq = o and safeCall(o, "getSquare")
        local car = sq and safeCall(sq, "getVehicleContainer")
        if car then
            local given = ZeD.Names and ZeD.Names.car(car)   -- (the name the player gave it: ZeD_Names.lua)
            if given then return car, given end
            local key = nil
            pcall(function() local sc = car:getScript(); key = sc:getCarModelName() or sc:getName() end)
            local nm = key and getTextOrNull and getTextOrNull("IGUI_VehicleName" .. tostring(key)) or nil
            if not nm and key and tostring(key):find("Burnt") then
                nm = getTextOrNull("IGUI_VehicleName" .. (tostring(key):gsub("Burnt", "")))
            end
            if nm and tostring(nm) ~= "" then return car, tostring(nm) end
            break
        end
    end
    -- Pass 1b (QA Dec 1: a neighbour's name, "Egg", and a mod's group, "Extended 3D Placement", headed menus about
    -- something else): the heading is the first of the menu's top rows that names an object on the square, matched
    -- against each object's names: its own, its code name read as words ("IsoHutch" Hutch, "ButcherHook" Butcher
    -- Hook) and the game's moveable name, all compared without case or spaces
    if actions and #actions > 0 then
        local known = {}
        local function add(n)
            if n == nil then return end
            local k = string.lower((tostring(n):gsub("%s", "")))
            if k ~= "" then known[k] = true end
        end
        local function addObj(obj)
            local n1, n2 = safeCall(obj, "getName"), safeCall(obj, "getObjectName")
            for _, n in ipairs({ n1 or false, n2 or false }) do
                if n then
                    add(n)
                    local w = tostring(n):gsub("^Iso", "")
                    add(w)
                end
            end
            add(moveableName(obj))
            local it = safeCall(obj, "getItem")
            if it then add(safeCall(it, "getDisplayName")) end
        end
        local sq = nil
        for i = 0, sz - 1 do
            local obj = worldGet(list, i)
            if obj then
                addObj(obj)
                sq = sq or safeCall(obj, "getSquare")
            end
        end
        -- (QA Dec 1: a hutch spans tiles and the game also lists what stands beside the clicked square, so the
        -- objects on the squares around it count too: two squares each way, the same floor)
        local cell = getCell and getCell()
        if sq and cell then
            pcall(function()
                local x0, y0, z = sq:getX(), sq:getY(), sq:getZ()
                for dx = -2, 2 do
                    for dy = -2, 2 do
                        local s2 = cell:getGridSquare(x0 + dx, y0 + dy, z)
                        if s2 then
                            for _, getter in ipairs({ "getObjects", "getMovingObjects" }) do
                                local objs = safeCall(s2, getter)
                                if objs then for k = 0, objs:size() - 1 do addObj(objs:get(k)) end end
                            end
                        end
                    end
                end
            end)
        end
        for _, def in ipairs(actions) do
            if type(def) == "table" and def.name then
                local nm = tostring(def.name)
                if known[string.lower((nm:gsub("%s", "")))] then return true, nm end
            end
        end
    end
    -- Pass 2: a named object, only when it is the one named thing on the square (else a neighbour's name could
    -- head a menu about something else)
    local only, onlyName, named = nil, nil, 0
    for i = 0, sz - 1 do
        local obj = worldGet(list, i)
        -- (QA Dec 1: the floor tile's own name, "Black Diagonal Tiles", headed a bare floor and outnumbered a hammer
        -- lying on it: the floor is the ground, not a thing on it)
        if obj and safeCall(obj, "isFloor") == true then obj = nil end
        if obj then
            local name = safeCall(obj, "getName") or safeCall(obj, "getObjectName")
            -- (QA, Nov 30 2026) an item on the ground answers the class's placeholder "WorldInventoryItem": its
            -- item's own name instead
            -- (QA, Nov 30 2026) an item on the ground answers the class's placeholder "WorldInventoryItem": its
            -- item's own name instead (an egg by a butcher hook no longer heads the hook's menu: the hook's row
            -- matches it above, the squares around counted)
            if name == "WorldInventoryItem" or name == "IsoWorldInventoryObject" then
                local it = safeCall(obj, "getItem")
                name = it and safeCall(it, "getDisplayName") or nil
            end
            -- a code name: the game's own words for the object instead, else the object is passed over
            if name and name ~= "" and looksLikeCode(tostring(name)) then name = moveableName(obj) end
            if name and name ~= "" and name ~= "null" and name ~= "IsoObject" then
                named = named + 1
                only, onlyName = obj, name
            end
        end
    end
    if named == 1 then return only, onlyName end
    -- Pass 3: corpses, by class (the getCorpse / isCorpse flags vary). instanceof, as isWorldTable uses: the
    -- class object getClass returns can't be read from Lua (indexing it threw "getName of non-table", Lark's report
    -- on ZeD-GUI 1.0.17, Dec 5 2026, and the heading fell back on every such square)
    for i = 0, sz - 1 do
        local obj = worldGet(list, i)
        if obj then
            local okI, dead = pcall(function() return instanceof(obj, "IsoDeadBody") end)
            if okI and dead then
                return obj, ZeD.tr("IGUI_ItemCat_Corpse")
            end
        end
    end
    return nil
end

--- Name and icon for the target card.
---   - an inventory right-click: the first selected item's name and texture
---   - a world right-click: the first telling world object, else the floor
function Registry.getTargetDisplay(target, actions)
    if not target then return "", nil end

    -- a world right-click (a Java ArrayList); actions: the menu's top rows, when the caller has them
    if isJavaList(target) or isWorldTable(target) then
        local obj, name = pickWorldObject(target, actions)
        if obj and name then
            local tex = (obj ~= true) and (safeCall(obj, "getTexture") or safeCall(obj, "getSprite")) or nil
            return name, tex
        end
        return ZeD.tr("IGUI_ContainerTitle_floor"), nil
    end

    -- an inventory right-click (a Lua table)
    if type(target) == "table" then
        local item = firstInventoryItem(target)
        if item then
            local name = safeCall(item, "getDisplayName")
                         or safeCall(item, "getName") or ZeD.tr("IGUI_Item")
            local tex = safeCall(item, "getTexture")
            return name, tex
        end
        return ZeD.tr("UI_ZeD_Target_Selection"), nil
    end

    -- a single userdata object (the rare direct IsoObject)
    if type(target) == "userdata" then
        local name = safeCall(target, "getDisplayName") or safeCall(target, "getName")
        if name and name ~= "" then
            local tex = safeCall(target, "getTexture")
            return name, tex
        end
    end

    return "", nil
end

--- Reads the translations in now (the group words, the icon names and patterns), not on the first menu: that read
--- cost the session's first right-click about 34 ms, its one slow menu (QA's window timings, Dec 7 2026). Once, as
--- the game starts; a mod that adds icon entries later still resets and the next menu reads them again.
function Registry.warm()
    local word = "zed warm"   -- (a name nothing matches: every lookup runs to its end, building what it reads)
    pcall(Registry.categorize, word)
    pcall(resolveIconForName, word)
end
if Events and Events.OnGameStart then Events.OnGameStart.Add(function() Registry.warm() end) end

ZeD.ContextMenu.Registry = Registry

return Registry
