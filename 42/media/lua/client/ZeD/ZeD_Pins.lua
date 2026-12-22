-- ZeD-UI/42/media/lua/client/ZeD/ZeD_Pins.lua
-- ============================================================================
-- PINS ON THE CHARACTER WINDOW'S TITLE BAR. Client; a data module with no UI of its own: the Character window's
-- title bar draws the pins (P.stats), the Skills tab and an item's right-click menu set them. The kinds below are a
-- starting set, to grow with what players ask for.
-- Pinned from the right-click menu ("Pin to title bar"; X on a controller), never a plain click. Three at most: a
-- fourth replaces the oldest, said in a note over the head (ZeD_Bubbles.note), never a pop-up. Every pin is a number
-- the game already shows you (nothing hidden, vanilla's stakes kept).
--
--   skill     a skill's level and XP in it                     Carpentry 3 | 120/300
--   book      the book you read: pages read of its pages       Carpentry Vol. 2 | 48/220
--   fluid     a container of liquid: how full                  Water Bottle | 0.6/1.0 L
--   uses      a battery, a lighter, thread: how much is left   Flashlight | 62%
--   cond      a weapon or tool: its condition                  Axe | 7/10
-- Items are found by their id in what the player carries; one put down shows nothing until it is back.
-- Kept in the player's modData ZeD_Pins = { { k, id, name, ft }, ... } oldest first; ft, an item's full type, finds
-- the same kind of item when its id is gone (ZeD_PinnedSkills, the old skill pins, is read once into it). A skill
-- pin's id is the perk's id ("Woodwork"), its shown name found at draw (QA S15, Nov 27 2026).
-- ============================================================================

ZeD = ZeD or {}
ZeD.Pins = ZeD.Pins or {}
local P = ZeD.Pins

P.MAX = 3

-- the perk id a skill pin's key names (an id, a shown name or an old English name), or nil
local function skillId(key)
    local SK = ZeD.SkillsTab
    return SK and SK.perkIdOf and SK.perkIdOf(key) or nil
end

-- A skill pin kept by its shown name (before pins kept the perk's id) is moved to the id once the game's perks can
-- be looked up; one whose name matches no perk in this language is dropped, as it showed nothing on the title bar
-- yet still counted toward the three ("2 shown of 3 counted"). e.perk marks one already kept by id, so the title
-- bar's every-frame ask does no lookups. (QA S15, Nov 27 2026)
local function migrateSkills(L)
    local SK = ZeD.SkillsTab
    local i = 1
    local ready = nil
    while i <= #L do
        local e = L[i]
        if e.k == "skill" and not e.perk then
            if ready == nil then ready = (SK and SK.perksReady and SK.perksReady()) and true or false end
            if not ready then return end
            local pid = skillId(e.id)
            if pid then
                e.id, e.perk, e.name = pid, true, nil
                i = i + 1
            else
                table.remove(L, i)
            end
        else
            i = i + 1
        end
    end
end

local function list(p)
    if not p then return {} end
    local md = p:getModData()
    if not md.ZeD_Pins then
        md.ZeD_Pins = {}
        for _, name in ipairs(md.ZeD_PinnedSkills or {}) do md.ZeD_Pins[#md.ZeD_Pins + 1] = { k = "skill", id = name } end
        md.ZeD_PinnedSkills = nil
    end
    migrateSkills(md.ZeD_Pins)
    return md.ZeD_Pins
end
P.list = list

function P.find(p, k, id)
    -- (a skill is asked for by its shown name or its id; it is kept by its id)
    if k == "skill" then id = skillId(id) or id end
    for i, e in ipairs(list(p)) do if e.k == k and tostring(e.id) == tostring(id) then return i end end
    return nil
end
function P.isPinned(p, k, id) return P.find(p, k, id) ~= nil end

-- the name a pin shows for itself (an item's display name, a skill's)
-- (the title bar asks every frame, so the guarded calls are named
-- functions, not a closure per pin per frame)
local function carriedById(p, id) return p:getInventory():getItemWithIDRecursiv(tonumber(id)) end
local function carriedByType(p, ft) return p:getInventory():getAllTypeRecurse(ft) end
-- ids found this session (module-local, never saved): a pin whose id was found once is not re-targeted by type when
-- its item is put down (beast W7)
local foundIds = {}
-- each pin's built title bar entry, by kind and id (P.stats; cleared in P.toggle)
local entryCache = {}
-- the language (ZeD._trGen) and the test language the cache was built for (QA B6-8)
local entryGen, entryTest = nil, nil
-- is this item's id the id of any pin in the list?
local function heldByAPin(p, it)
    local iid = tostring(it:getID())
    for _, o in ipairs(list(p)) do if tostring(o.id) == iid then return true end end
    return false
end
local function itemOf(p, id, e)
    local ok, it = pcall(carriedById, p, id)
    if ok and it then
        foundIds[tostring(id)] = true
        -- (this pin's id is known to survive a load: it is never re-targeted by type again) (QA B6-10)
        if e and not e.byId then e.byId = true end
        return it
    end
    -- (the same kind of thing you carry, when its id is not found: only for a record made before ids were trusted
    -- (no byId mark), as ids did not survive a load then. A pin made now keeps its own id and shows nothing while its
    -- item is in a crate, the car or on the floor, never another item of its kind. Not for a pin whose id has been
    -- found this session, and never an item another pin already holds) (beast W7, QA B6-10)
    if e and e.ft and not e.byId and not foundIds[tostring(id)] then
        local ok2, all = pcall(carriedByType, p, e.ft)
        if ok2 and all then
            for i = 0, all:size() - 1 do
                local it2 = all:get(i)
                if it2 and not heldByAPin(p, it2) then
                    e.id = it2:getID()
                    foundIds[tostring(e.id)] = true
                    return it2
                end
            end
        end
    end
    return nil
end
-- the name a pin shows for itself (an item's display name, a skill's)
local function nameOf(p, e)
    if e.k == "skill" then
        local pd = ZeD.SkillsTab and ZeD.SkillsTab.getPinData and ZeD.SkillsTab.getPinData(p, e.id)
        return pd and pd.name or tostring(e.id)
    end
    local it = itemOf(p, e.id)
    return it and it:getDisplayName() or e.name or "?"
end

--- Pin or unpin (k, id) for player p; name, when given, is the pin's words in the note. A pin past MAX takes off
--- the oldest and says which. Returns true when it pinned, false when it unpinned.
function P.toggle(p, k, id, name)
    local L = list(p)
    local i = P.find(p, k, id)
    if i then table.remove(L, i); return false end
    local ft = nil
    local perk = nil
    if k == "skill" then
        -- (kept by the perk's id, never the words this language shows; the note still says the name) (QA S15,
        -- Nov 27 2026)
        local pid = skillId(id)
        if pid then id, perk = pid, true end
    else
        local it = itemOf(p, id)
        if it then pcall(function() ft = it:getFullType() end) end
    end
    -- (a pin made again starts from fresh words)
    local pk = p:getPlayerNum()
    entryCache[k .. tostring(id) .. (pk > 0 and (":" .. pk) or "")] = nil
    -- (an item pin made now is by id only, never moved to another item of its kind after a load) (QA B6-10)
    L[#L + 1] = { k = k, id = id, name = (k ~= "skill") and name or nil, ft = ft, byId = (k ~= "skill") or nil,
        perk = perk }
    if #L > P.MAX then
        local gone = table.remove(L, 1)
        local pn = p:getPlayerNum()
        local msg = ZeD.tr("UI_ZeD_Pin_Replaced", tostring(name or nameOf(p, L[#L])), tostring(gone.name or nameOf(p, gone)), P.MAX)
        if ZeD.Bubbles and ZeD.Bubbles.note then pcall(ZeD.Bubbles.note, pn, msg, nil) end
    end
    return true
end

--- The skill names pinned, as this language shows them (the Skills tab marks its rows by the shown name).
function P.skillNames(p)
    local out = {}
    local SK = ZeD.SkillsTab
    for _, e in ipairs(list(p)) do
        if e.k == "skill" then out[#out + 1] = (SK and SK.shownName and SK.shownName(e.id)) or e.id end
    end
    return out
end

-- what kind of pin an item can be (nil: none)
local function kindOf(item)
    if not item then return nil end
    local ok, r = pcall(function()
        if instanceof(item, "Literature") and (item:getNumberOfPages() or 0) > 0 then return "book" end
        local fc = nil
        pcall(function() fc = item:getFluidContainer() end)
        if fc and (fc:getCapacity() or 0) > 0 then return "fluid" end
        if instanceof(item, "DrainableComboItem") then return "uses" end
        if (item:getConditionMax() or 0) > 1 and (instanceof(item, "HandWeapon") or item:getCategory() == "Weapon") then return "cond" end
        return nil
    end)
    return ok and r or nil
end
P.kindOf = kindOf

-- a name short enough for the title bar (with a book's whole title only one pin would fit): the part before a colon
-- or a bracket, at most SHORT letters
local SHORT = 16
local function shortName(n, max)
    max = max or SHORT
    n = tostring(n or "")
    local head = n:match("^([^:%(]+)")
    if head and head:gsub("%s+$", "") ~= "" then n = head:gsub("%s+$", "") end
    if #n > max then n = n:sub(1, max - 1):gsub("%s+$", "") .. "..." end
    return n
end
P.shortName = shortName

-- A pin's words with its name n: mode "max" (a skill at 10), "level" (a skill: pd the skill's pin data) or "item"
-- (key a1 a2: the item's line). Every form keeps the name: the title bar drops a pin before it is bare numbers.
local function pinForm(mode, pd, key, a1, a2, n)
    if mode == "max" then return ZeD.tr("UI_ZeD_Char_PinMax", n) end
    if mode == "level" then return ZeD.tr("UI_ZeD_Char_PinLevel", n, pd.level, pd.xpInLevel .. "/" .. pd.xpForLevel) end
    return ZeD.tr(key, n, a1, a2)
end

-- an item pin's numbers: key, a1, a2, color (key nil: a kind with none); run guarded, as an item may lack a part
local function itemLine(k, it, T, p)
    local key, a1, a2, color
    if k == "book" then
        -- (what this character has read of it, as the lists and the card ask, not this copy's own count: a second
        -- copy of a book read to the end showed 0; Dec 22 2026, c37-B4)
        local RM = ZeD.ReadMarks
        local n, r = it:getNumberOfPages() or 0, nil
        if p then r = RM and RM.pagesRead and RM.pagesRead(p, it) or p:getAlreadyReadPages(it:getFullType()) end
        r = r or it:getAlreadyReadPages() or 0
        key, a1, a2 = "UI_ZeD_Pin_Of", r, n
        color = (n > 0 and r >= n) and T.positive or T.accent
    elseif k == "fluid" then
        local fc = it:getFluidContainer()
        local am, c = fc:getAmount() or 0, fc:getCapacity() or 0
        key, a1, a2 = "UI_ZeD_Pin_Litres", string.format("%.1f", am), string.format("%.1f", c)
        color = (c > 0 and am / c < 0.25) and T.warning or T.info
    elseif k == "uses" then
        local u = it:getCurrentUsesFloat() or 0
        key, a1 = "UI_ZeD_Pin_Pct", math.floor(u * 100 + 0.5)
        color = (u < 0.25) and T.warning or T.info
    elseif k == "cond" then
        local c, m = it:getCondition() or 0, it:getConditionMax() or 1
        key, a1, a2 = "UI_ZeD_Pin_Of", c, m
        color = (c <= 0 and T.danger) or ((c / m <= 0.25) and T.warning) or T.positive
    end
    return key, a1, a2, color
end

-- the title bar's entries for the pins: { text, color }, oldest first
-- (asked every frame by the title bar, so no closure per pin: the words come
-- from pinForm, the item's numbers from itemLine)
function P.stats(p)
    local T = ZeD.T
    local out = {}
    -- (the kept entries hold words in the language they were built in: dropped when the language or the test
    -- language changes, as ZeD.tr's own cache is) (QA B6-8)
    local trSt = ZeD._trState
    local trOn = (trSt and trSt.on) and true or false
    if entryGen ~= ZeD._trGen or entryTest ~= trOn then
        entryCache, entryGen, entryTest = {}, ZeD._trGen, trOn
    end
    local pk = p and p:getPlayerNum() or 0
    pk = pk > 0 and (":" .. pk) or ""
    for _, e in ipairs(list(p)) do
        -- the pin's words with its name, then with the name cut shorter (alts): the title bar fits the whole row
        -- in the longest forms it can, and drops a pin rather than show numbers with no word to them
        local mode, pd, key, a1, a2, color, full = nil, nil, nil, nil, nil, nil, nil
        if e.k == "skill" then
            pd = ZeD.SkillsTab and ZeD.SkillsTab.getPinData and ZeD.SkillsTab.getPinData(p, e.id)
            if pd then
                full = pd.name
                if pd.level >= 10 then
                    color = T.positive
                    mode = "max"
                else
                    color = T.accent
                    mode = "level"
                end
            end
        else
            local it = itemOf(p, e.id, e)
            if it then
                full = it:getDisplayName()
                local ok, k1, b1, b2, c1 = pcall(itemLine, e.k, it, T, p)
                if ok and k1 then mode, key, a1, a2, color = "item", k1, b1, b2, c1 end
            end
        end
        if mode then
            -- the entry built last time, handed back while the values match (beast W10): the title bar asks every
            -- frame and the numbers change a few times a minute. Module-local, keyed by kind and id, never saved.
            local v1, v2, v3 = a1, a2, nil
            if mode == "level" then v1, v2, v3 = pd.level, pd.xpInLevel, pd.xpForLevel end
            local ck = e.k .. tostring(e.id) .. pk   -- (the player too: two of them can pin the same skill, c37-S1)
            local c = entryCache[ck]
            if c and c.mode == mode and c.full == full and c.key == key and c.v1 == v1 and c.v2 == v2
                and c.v3 == v3 and c.color == color then
                out[#out + 1] = c.entry
            else
            local text = pinForm(mode, pd, key, a1, a2, shortName(full, SHORT))
            -- QA's visual audit B3, Nov 20 2026: a name of eight letters or fewer ("Cooking") had no shorter form,
            -- so the pin kept its whole length while the character's name was cut to "Ange...". A last form cuts
            -- the pin's name to four letters and the dots, so the pin gives way before the name does.
            local alts = { pinForm(mode, pd, key, a1, a2, shortName(full, 8)), pinForm(mode, pd, key, a1, a2, shortName(full, 5)) }
            local entry = { text = text, color = color, alts = alts }
            entryCache[ck] = { mode = mode, full = full, key = key, v1 = v1, v2 = v2, v3 = v3, color = color, entry = entry }
            out[#out + 1] = entry
            end
        end
    end
    return out
end

-- the right-click menu of an item the player carries: Pin to title bar / Unpin from title bar
local function onFillInventory(pn, context, rawItems)
    if ZeD.Safe and ZeD.Safe.on() then return end
    local p = getSpecificPlayer(pn)
    if not (p and context and rawItems) then return end
    local ok, items = pcall(ISInventoryPane.getActualItems, rawItems)
    if not ok or not items or #items ~= 1 then return end
    local it = items[1]
    local k = kindOf(it)
    if not k then return end
    local okc, carried = pcall(function() return it:isInPlayerInventory() end)
    if okc and carried == false then return end
    local id = it:getID()
    local pinned = P.isPinned(p, k, id)
    context:addOption(ZeD.tr(pinned and "UI_ZeD_Pin_Unpin" or "UI_ZeD_Pin_Pin"), p, function() P.toggle(p, k, id, it:getDisplayName()) end)
end
P.onFillInventory = onFillInventory

--- A skill row's menu (the Skills tab: right-click, or X / A on a controller), at screen x, y.
function P.skillMenu(pn, skillName, label, x, y)
    local p = getSpecificPlayer(pn)
    if not p or not ISContextMenu then return end
    local ctx = ISContextMenu.get(pn, x or getMouseX(), y or getMouseY())
    local pinned = P.isPinned(p, "skill", skillName)
    ctx:addOption(ZeD.tr(pinned and "UI_ZeD_Pin_Unpin" or "UI_ZeD_Pin_Pin"), p, function() P.toggle(p, "skill", skillName, label) end)
    if JoypadState.players[pn + 1] then
        ctx.origin = nil
        ctx.mouseOver = 1
        setJoypadFocus(pn, ctx)
    end
end

if not _G._zedPinsHooked then
    _G._zedPinsHooked = true
    Events.OnFillInventoryObjectContextMenu.Add(function(...) return ZeD.Pins.onFillInventory(...) end)
end

return P
