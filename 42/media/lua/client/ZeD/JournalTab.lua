-- ZeD-UI/42/media/lua/client/ZeD/JournalTab.lua
-- ============================================================================
-- JOURNAL TAB — client; the Character window's journal drawer. Four pages and an add-on's (addPage),
-- picked from the tab strip under the tab's title (the search at the title's
-- right). Each page's own controls sit in a band at its foot; Notebooks has
-- none.
--   Journal:   survival logbook + BBS-style diary (full width); Save (the band)
--              can also write the entry into a carried notebook (Into); the
--              tags under the write box go with the entry (TAGS below)
--   Notebooks: carried notebooks, the page small, a quick note (ZeD_JournalReaders)
--   Papers:    carried newspapers, flyers, brochures; quick look (ZeD_JournalReaders)
--   Recipes:   every craft + build recipe grouped by category, read-only
--              (CraftingCore draws it)
--   an add-on's pages after them (ZeD.JournalTab.addPage; Loadouts is one)
-- ============================================================================

require "ZeD/Tokens"
require "ZeD/Atoms"
require "ZeD/AtomExtensions"
require "ZeD/Molecules"
require "ZeD/CraftingCore"
require "ZeD/RadioTab"   -- (ZeD.SubTabs, the sub-page tab strip)
require "ZeD/ZeD_JournalReaders"
require "ZeD/KillTracker"
require "ZeD/KillFold"
require "ZeD/ZeD_AddonAPI"

ZeD = ZeD or {}
-- (kept when it is there: an add-on's pages registered before this file loads stay)
ZeD.JournalTab = ZeD.JournalTab or {}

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

-- the footer help line's words for what the pointer is over
local function help(win, text)
    if ZeD.Help and ZeD.Help.set then ZeD.Help.set(win, text) end
end

-- the pointer over (x, y, w, h) with the mouse in use, and inside the view (vy0 .. vy1)
local function hoverIn(panel, x, y, w, h, vy0, vy1)
    local my = panel:getMouseY()
    if vy0 and (my < vy0 or my >= vy1) then return false end
    return ZeD.Atoms.mouseIn(panel, x, y, w, h)
end

-- the cross of the delete icon button
local function drawCross(p, x, y, s, c)
    local u = ZeD.T.hair
    local n = math.floor(s / u)
    for i = 0, n - 1 do
        -- both diagonals, two pixels wide (kept inside the n x n square)
        p:drawRect(x + i * u, y + i * u, (i < n - 1) and u * 2 or u, u, c.a or 1, c.r, c.g, c.b)
        local j = n - 1 - i
        p:drawRect(x + j * u - ((j > 0) and u or 0), y + i * u, (j > 0) and u * 2 or u, u, c.a or 1, c.r, c.g, c.b)
    end
end

-- an entry's head row: its date and the delete button
local function entryHeadH()
    local T = ZeD.T
    return math.max(ZeD.TM:getFontHeight(T.fontF1), T.buttonH - T.px(4))
end

-- ============================================================================
-- CONSTANTS
-- ============================================================================

-- Month names are translation keys, translated where they are drawn: the short ones are
-- ZeD's, the full ones the game's own (the sandbox start-month names).
local MONTHS = {
    "UI_ZeD_Journal_MonthJan", "UI_ZeD_Journal_MonthFeb", "UI_ZeD_Journal_MonthMar", "UI_ZeD_Journal_MonthApr",
    "UI_ZeD_Journal_MonthMay", "UI_ZeD_Journal_MonthJun", "UI_ZeD_Journal_MonthJul", "UI_ZeD_Journal_MonthAug",
    "UI_ZeD_Journal_MonthSep", "UI_ZeD_Journal_MonthOct", "UI_ZeD_Journal_MonthNov", "UI_ZeD_Journal_MonthDec",
}
local MONTHS_FULL = {
    "Sandbox_StartMonth_option1", "Sandbox_StartMonth_option2", "Sandbox_StartMonth_option3", "Sandbox_StartMonth_option4",
    "Sandbox_StartMonth_option5", "Sandbox_StartMonth_option6", "Sandbox_StartMonth_option7", "Sandbox_StartMonth_option8",
    "Sandbox_StartMonth_option9", "Sandbox_StartMonth_option10", "Sandbox_StartMonth_option11", "Sandbox_StartMonth_option12",
}

-- (tr: the translation key of the label; the game's own weapon skill names where it has them)
local WEAPON_CAT_ORDER = {
    { key = "Blunt",      tr = "IGUI_perks_Blunt" },
    { key = "SmallBlunt", tr = "IGUI_perks_SmallBlunt" },
    { key = "LongBlade",  tr = "IGUI_perks_LongBlade" },
    { key = "SmallBlade", tr = "IGUI_perks_SmallBlade" },
    { key = "Axe",        tr = "IGUI_perks_Axe" },
    { key = "Spear",      tr = "IGUI_perks_Spear" },
    { key = "Firearm",    tr = "IGUI_perks_Firearm" },
    { key = "Unarmed",    tr = "UI_ZeD_Journal_WeaponUnarmed" },
    { key = "Other",      tr = "UI_ZeD_Journal_WeaponOther" },
}

local ENTRY_INPUT_H = 48  -- 3-line text entry height
local _saveBandSpec = {}  -- the Journal page's band (its Save is the window's button, placed over it)

local wrapText = ZeD.Atoms.wrapText

-- the recipe grid's cell size and gap (the height estimate below uses them)
local RCELL_SZ   = 43
local RCELL_GAP  = 3

local truncText = ZeD.Atoms.truncateText
local _killsOpts = {}   -- the kills head's opts (M.drawCategoryRow), reused each frame
local _kcHelpers = {}   -- the page's helpers handed to KillCount's fold (ModSupport/KillCount.lua)

-- The pages the header's tab strip offers. The Character window reads these
-- by index (win._journalSubTab): 1 Journal, 2 Notebooks, 3 Papers, 4 Recipes,
-- then an add-on's pages (addPage, below) from 5 on, in their order.
local SUB_TABS = {
    { id = "journal",   key = "UI_ZeD_Journal_TabJournal" },
    { id = "notebooks", key = "UI_ZeD_Journal_TabNotebooks" },
    { id = "papers",    key = "UI_ZeD_Journal_TabPapers" },
    { id = "recipes",   key = "IGUI_LiteratureUI_Recipes" },   -- (the game's own "Recipes")
}
local OWN_PAGES = #SUB_TABS   -- ZeD's own pages; an add-on's come after, so 1 to 4 keep their numbers

-- ============================================================================
-- PLUG-IN POINT: A PAGE OF THE JOURNAL (1.0 add-on API; docs/ADDON_API.md)
--   ZeD.JournalTab.addPage(id, def), def:
--     key                 the tab's words (a translation key, or plain words)
--     order               lower comes first after ZeD's four pages (default 100)
--     visible()           false: not in the strip (an open page then goes back to the first)
--     render(panel, win, x, y, w, h)   draw the page under the header
--     onClick(win, x, y) / onRightClick(win, x, y)   true when taken (drawer coords)
--     focusables(win)     its controller stops (a list; _focusIdx lands the focus)
--     modal(win)          true: its stops alone hold the pad (a question band)
--     scroll(win)         the ZeD_ScrollbarState the wheel moves
--     scrollKey(win)      a string; the stops are built again when it changes
--     syncChildren(win, shown)   every frame: show or hide its own child panels
--     searchField(win)    its search box (an ISTextEntryBox it made) while it has one, else nil:
--                         the header's search stop focuses it
--     placeSearch(win, x, y, w, h)   put its search box where the header's search goes
--     listOpen(win) / shutList(win)  its own pop-up list open / shut it (the Page strip, the tab left)
-- Nothing registered: the strip holds ZeD's four pages, as before.
-- ============================================================================
ZeD.JournalTab._pages = ZeD.JournalTab._pages or { list = {}, byId = {}, rev = 0 }   -- (a registry, the shape ZeD.API.registry makes: nothing needs the API until one registers)

-- the strip's list: ZeD's four pages, then the registered ones in their order (an index is kept by id)
local function syncPages()
    for i = #SUB_TABS, OWN_PAGES + 1, -1 do SUB_TABS[i] = nil end
    for _, def in ipairs(ZeD.JournalTab._pages.list) do
        SUB_TABS[#SUB_TABS + 1] = { id = def.id, key = def.key or def.id, def = def }
    end
end

function ZeD.JournalTab.addPage(id, def)
    local ok = ZeD.API.add(ZeD.JournalTab._pages, "journal page", id, def)
    if ok then syncPages() end
    return ok
end
syncPages()   -- (pages added before this file loaded)

-- the registered page at index idx (nil for ZeD's own and an index past the end)
local function addPageAt(idx)
    local tab = idx and SUB_TABS[idx]
    return tab and tab.def or nil
end
ZeD.JournalTab.pageDef = addPageAt

-- call the open page's def[name](win, ...) safely when it has one (nil otherwise)
local function pageCall(win, name, ...)
    local def = addPageAt(win and win._journalSubTab)
    if not (def and def[name]) then return nil end
    return ZeD.API.call("journal page " .. def.id .. " " .. name, def[name], win, ...)
end
ZeD.JournalTab.pageCall = pageCall

-- An add-on's page is in the tab strip only while its visible() says so
local function subTabShown(tab)
    local def = tab and tab.def
    if not (def and def.visible) then return true end
    return ZeD.API.call("journal page " .. def.id .. " visible", def.visible) and true or false
end

--- The index of the page with this id (ZeD's "journal", "notebooks", "papers", "recipes", or an add-on's), or nil.
function ZeD.JournalTab.pageIndex(id)
    for i, tab in ipairs(SUB_TABS) do
        if tab.id == id then return i end
    end
    return nil
end

-- ============================================================================
-- TAGS: the marks an entry can carry (the director, Nov 11 2026: "Add tags for
-- common events one would track. Same as folder tag colors."). Eight, one for
-- each folder label color (ZeD.LABELS), so no two share a color: the square in
-- T.labels, the word in T.labelsText. The picks under the write box are
-- checkboxes whose box is the tag's square (hollow off, filled on); an entry
-- shows its tags between its date and its delete cross, a square and the word,
-- as the kills rows draw theirs. Past three on one entry, the squares alone
-- (the help line names each). An entry keeps the keys, never the words
-- (entry.tags = { "loot", "base" }, in this order), so a save played in another
-- language keeps its tags; an old entry has no tags field and draws as before.
-- ============================================================================
local TAGS = {
    -- (lc: the label color's key in ZeD.LABELS)
    { k = "danger",  lc = "red",    key = "UI_ZeD_Journal_Tag_Danger",  help = "UI_ZeD_Journal_Tag_DangerHelp" },
    { k = "loot",    lc = "orange", key = "UI_ZeD_Journal_Tag_Loot",    help = "UI_ZeD_Journal_Tag_LootHelp" },
    { k = "news",    lc = "yellow", key = "UI_ZeD_Journal_Tag_News",    help = "UI_ZeD_Journal_Tag_NewsHelp" },
    { k = "food",    lc = "green",  key = "UI_ZeD_Journal_Tag_Food",    help = "UI_ZeD_Journal_Tag_FoodHelp" },
    { k = "weather", lc = "blue",   key = "UI_ZeD_Journal_Tag_Weather", help = "UI_ZeD_Journal_Tag_WeatherHelp" },
    { k = "base",    lc = "teal",   key = "UI_ZeD_Journal_Tag_Base",    help = "UI_ZeD_Journal_Tag_BaseHelp" },
    { k = "travel",  lc = "purple", key = "UI_ZeD_Journal_Tag_Travel",  help = "UI_ZeD_Journal_Tag_TravelHelp" },
    { k = "injury",  lc = "pink",   key = "UI_ZeD_Journal_Tag_Injury",  help = "UI_ZeD_Journal_Tag_InjuryHelp" },
}
local TAG_BY = {}
for _, t in ipairs(TAGS) do TAG_BY[t.k] = t end
ZeD.JournalTab.TAGS = TAGS

local TAG_WORDS_MAX = 3   -- more tags than this on one entry: the squares alone
local TAG_BOX   = 7       -- the square's room (the status square inside it is 6u, as the kills rows')
local TAG_GAP   = 4       -- square to word
local PICK_GAP  = 9       -- between two picks under the write box
local TAG_SPACE = 10      -- between two tags on an entry, with their words
local SQ_SPACE  = 6       -- between two squares, without
local _noTags = {}

-- a tag's color on this theme: for the square, or as text (asText)
local function tagColor(t, asText)
    local T = ZeD.T
    local L = asText and T.labelsText or T.labels
    return (L and L[t.lc]) or T.textSec
end

--- The tags an entry carries that this version knows, in the order kept (none on an old entry).
local function entryTags(entry)
    local tags = entry and entry.tags
    if type(tags) ~= "table" or #tags == 0 then return _noTags end
    for i = 1, #tags do
        if not TAG_BY[tags[i]] then
            -- (a key a later version added: left out, not drawn)
            local known = {}
            for j = 1, #tags do if TAG_BY[tags[j]] then known[#known + 1] = tags[j] end end
            return known
        end
    end
    return tags
end
ZeD.JournalTab.entryTags = entryTags

-- the tags' words in lower case, for the search (the player's language; the test language changes them,
-- so the first tag's word is the check)
local _tagLow, _tagLowKey = {}, nil
local function tagWordsLower()
    local key = ZeD.tr(TAGS[1].key)
    if _tagLowKey ~= key then
        for _, t in ipairs(TAGS) do _tagLow[t.k] = string.lower(ZeD.tr(t.key)) end
        _tagLowKey = key
    end
    return _tagLow
end

--- Whether an entry is kept by the search q (in lower case): its words hold q, or one of its tags' words
--- does. low: the tags' words in lower case (tagWordsLower), when the caller has them.
local function entryMatches(entry, q, low)
    if string.lower(entry.text or ""):find(q, 1, true) then return true end
    local tags = entryTags(entry)
    if #tags == 0 then return false end
    low = low or tagWordsLower()
    for i = 1, #tags do
        if low[tags[i]]:find(q, 1, true) then return true end
    end
    return false
end
ZeD.JournalTab.entryMatches = entryMatches

--- Whether the pick for tag k is ticked under the write box.
function ZeD.JournalTab.isPicked(win, k)
    return win ~= nil and win._journalPicks ~= nil and win._journalPicks[k] == true
end

--- Tick or untick the pick for tag k.
function ZeD.JournalTab.togglePick(win, k)
    if not (win and TAG_BY[k]) then return end
    win._journalPicks = win._journalPicks or {}
    win._journalPicks[k] = (not win._journalPicks[k]) or nil
end

--- The ticked tags' keys in the row's order, or nil when none is ticked.
function ZeD.JournalTab.pickedTags(win)
    local p = win and win._journalPicks
    if not p then return nil end
    local out = nil
    for _, t in ipairs(TAGS) do
        if p[t.k] then
            out = out or {}
            out[#out + 1] = t.k
        end
    end
    return out
end

--- Untick every pick (Save has written the entry).
function ZeD.JournalTab.clearPicks(win)
    if win then win._journalPicks = nil end
end

--- Put text in the Journal page's search (the field shows it and the log filters at once).
function ZeD.JournalTab.setSearch(win, text)
    if not win then return end
    text = text or ""
    local f = win._journalSearch
    if f then
        if f.input then f.input:setText(text) end
        f._lastText = text   -- (so the field's own poll does not filter a second time)
    end
    win._journalSearchText = text
    win._journalCache = nil
    if win._journalScroll then win._journalScroll:setScrollPos(0) end
end

--- A tag on an entry pressed: its word goes in the search.
function ZeD.JournalTab.searchTag(win, k)
    local t = TAG_BY[k]
    if t then ZeD.JournalTab.setSearch(win, ZeD.tr(t.key)) end
end

--- Save: the entry goes into the log with the ticked tags, the box and the ticks clear. Into a
--- notebook, the character writes the words there first (the tags stay in the log only) and the
--- box and ticks clear once it is written. True when it took the save.
function ZeD.JournalTab.save(win, text)
    -- (QA B6, Nov 27 2026: four spaces were kept as an entry, and Into wrote a blank line: only
    -- whitespace is nothing to save)
    if not win or not text or not text:find("%S") then return false end
    local JR = ZeD.JournalReaders
    -- (QA J20, Nov 27 2026: a second Save while the line went into the notebook wrote it twice and
    -- logged it twice. Save is greyed then, and a press, the mouse's or the pad's A, does nothing.)
    if JR.logBusy and JR.logBusy(win) then return true end
    local tags = ZeD.JournalTab.pickedTags(win)
    if JR.saveLog(win, text, tags) then return true end
    JR.addLogEntry(win, text, nil, tags)
    if win._journalInput then win._journalInput:clear() end
    ZeD.JournalTab.clearPicks(win)
    return true
end

-- The picks' places under the write box, one row or more (they wrap at the width: the Deck's
-- size with Large text takes two); kept per width, scale, font and language. Two widths are
-- kept, the newest first: the page measures the picks at its width with the scrollbar and
-- draws them at the width it has, and while the log needs no scrollbar the two differ every
-- frame (one kept layout was made again twice a frame, its words measured each time).
-- Each pick's zone is made with its layout and moved, not made, each frame.
local function pickLayout(win, w)
    local T = ZeD.T
    local lang = ZeD.trTestOn() and 1 or 0
    local slots = win._journalPickLay
    if not slots then slots = {}; win._journalPickLay = slots end
    for i = 1, 2 do
        local c = slots[i]
        if c and c.w == w and c.scale == T.scale and c.font == T.fontF3 and c.lang == lang then return c end
    end
    local f3 = T.fontF3
    local box, gap, between = T.px(TAG_BOX), T.px(TAG_GAP), T.px(PICK_GAP)
    local rowH = math.max(ZeD.TM:getFontHeight(f3), box) + T.px(4)
    local items = {}
    local cx, row = 0, 0
    for i, t in ipairs(TAGS) do
        local word = ZeD.tr(t.key)
        local iw = box + gap + ZeD.TM:MeasureStringX(f3, word)
        if cx > 0 and cx + iw > w then row = row + 1; cx = 0 end
        if not t.pickId then t.pickId = "journal:tagpick:" .. t.k end
        items[i] = { t = t, word = word, dx = cx, dy = row * rowH, w = iw, zone = { k = t.k, id = t.pickId } }
        cx = cx + iw + between
    end
    local c = { w = w, scale = T.scale, font = T.fontF3, lang = lang, items = items, rows = row + 1, rowH = rowH, h = (row + 1) * rowH }
    slots[2] = slots[1]
    slots[1] = c
    return c
end
ZeD.JournalTab.pickLayout = pickLayout

-- the picks drawn at (x, y), w wide, inside the view vy0 .. vy1; their zones stamped (the
-- layout's own zone tables, in one list kept on the window). Returns their height.
local function drawPicks(panel, win, x, y, w, vy0, vy1)
    local T, A = ZeD.T, ZeD.Atoms
    local lay = pickLayout(win, w)
    local f3 = T.fontF3
    local fh3 = ZeD.TM:getFontHeight(f3)
    local box, gap, rowH = T.px(TAG_BOX), T.px(TAG_GAP), lay.rowH
    local zones = win._journalPickZones
    if not zones then zones = {}; win._journalPickZones = zones end
    for i = #zones, 1, -1 do zones[i] = nil end
    for _, it in ipairs(lay.items) do
        local t = it.t
        local ix, iy = x + it.dx, y + it.dy
        local id = t.pickId
        local on = ZeD.JournalTab.isPicked(win, t.k)
        local hov = hoverIn(panel, ix, iy, it.w, rowH, vy0, vy1)
        if hov then help(win, ZeD.tr(t.help)) end
        local fo = focusOf(win, id)
        local washed = fo and ZeD.Focus.mark(panel, ix, iy, it.w, rowH, fo)
        -- the checkbox: the tag's square, hollow off, filled on
        local by = iy + math.floor((rowH - box) / 2)
        if on then A.drawStatusDot(panel, ix, by, tagColor(t, false), box)
        -- (QA's visual noise audit 42, Nov 20 2026: eight picks in six colors over the writing box; a pick is one
        -- quiet color until it is ticked, then its own)
        else A.drawStatusHollow(panel, ix, by, T.textDim, box) end
        local tc = (washed and T.textOnFocus) or (on and tagColor(t, true)) or (hov and T.text) or T.textSec
        panel:drawText(it.word, ix + box + gap, iy + math.floor((rowH - fh3) / 2), tc.r, tc.g, tc.b, tc.a or 1, f3)
        local z = it.zone
        z.x, z.y, z.w, z.h = ix, iy, it.w, rowH
        zones[#zones + 1] = z
    end
    return lay.h
end

-- An entry's tags in its head row: their places, kept on the entry's row (room: the row's width
-- less the delete cross). The date keeps at least half the row; past three tags, or with no room
-- for the words, the squares alone. Kept while the room, the scale, the font and the language
-- hold (testOn: the test language's state, read once a frame by the page; nil reads it here):
-- compared field by field, so a kept layout costs no new string. Each tag's id and zone are
-- made with the layout and moved, not made, each frame.
local function tagLayout(wrapped, room, testOn)
    local src = wrapped.entry and wrapped.entry.tags
    if type(src) ~= "table" or #src == 0 then return nil end
    local T = ZeD.T
    if testOn == nil then testOn = ZeD.trTestOn() and true or false end
    local lay = wrapped.tagLay
    if lay and lay.src == src and lay.room == room and lay.scale == T.scale and lay.font == T.fontF3
       and lay.testOn == testOn then
        return lay.items[1] and lay or nil
    end
    local tags = entryTags(wrapped.entry)
    local box, gap = T.px(TAG_BOX), T.px(TAG_GAP)
    local items = {}
    local words = #tags <= TAG_WORDS_MAX
    local tw = 0
    if words then
        for i = 1, #tags do
            local t = TAG_BY[tags[i]]
            local word = ZeD.tr(t.key)
            local iw = box + gap + ZeD.TM:MeasureStringX(T.fontF3, word)
            items[i] = { t = t, word = word, w = iw }
            tw = tw + iw + ((i > 1) and T.px(TAG_SPACE) or 0)
        end
        if tw > math.floor(room / 2) then words = false end
    end
    local between = T.px(TAG_SPACE)
    if not words then
        between, tw = T.px(SQ_SPACE), 0
        for i = 1, #tags do
            items[i] = { t = TAG_BY[tags[i]], word = nil, w = box }
            tw = tw + box + ((i > 1) and between or 0)
        end
    end
    local dx = 0
    for _, it in ipairs(items) do
        it.dx = dx
        dx = dx + it.w + between
        local id = "journal:tag:" .. tostring(wrapped.idx) .. ":" .. it.t.k
        it.zone = { id = id, k = it.t.k, entryIdx = wrapped.idx }
    end
    -- (an entry whose every tag is one a later version added keeps an empty layout: no tags shown)
    lay = { src = src, room = room, scale = T.scale, font = T.fontF3, testOn = testOn, words = words, w = tw, items = items }
    wrapped.tagLay = lay
    return items[1] and lay or nil
end
ZeD.JournalTab.tagLayout = tagLayout

-- An entry's tags drawn in its head row, ending at `right`; their zones stamped. Returns the x
-- they start at (the date ends short of it), or nil when the entry has none.
local function drawEntryTags(panel, win, wrapped, right, rowY, rowH, room, vy0, vy1, zones, testOn)
    local lay = tagLayout(wrapped, room, testOn)
    if not lay then return nil end
    local T, A = ZeD.T, ZeD.Atoms
    local f3 = T.fontF3
    local fh3 = ZeD.TM:getFontHeight(f3)
    local box, gap = T.px(TAG_BOX), T.px(TAG_GAP)
    local x0 = right - lay.w
    for _, it in ipairs(lay.items) do
        local t = it.t
        local ix = x0 + it.dx
        local z = it.zone
        if hoverIn(panel, ix, rowY, it.w, rowH, vy0, vy1) then help(win, ZeD.tr(t.help)) end
        local fo = focusOf(win, z.id)
        local washed = fo and ZeD.Focus.mark(panel, ix, rowY, it.w, rowH, fo)
        A.drawStatusDot(panel, ix, rowY + math.floor((rowH - box) / 2), tagColor(t, false), box)
        if it.word then
            local tc = washed and T.textOnFocus or tagColor(t, true)
            panel:drawText(it.word, ix + box + gap, rowY + math.floor((rowH - fh3) / 2), tc.r, tc.g, tc.b, tc.a or 1, f3)
        end
        z.x, z.y, z.w, z.h = ix, rowY, it.w, rowH
        zones[#zones + 1] = z
    end
    return x0
end

-- the zone with this id in a list of zones (a tag pick, a tag on an entry), or nil
local function zoneById(list, id)
    for _, z in ipairs(list or _noTags) do
        if z.id == id then return z end
    end
    return nil
end

-- ============================================================================
-- JOURNAL ENTRY GROUPING — group entries by month_year, newest month first
-- ============================================================================

--- Groups journal entries by month_year key and returns sorted group array.
-- Each group: { key = "0_0", label = "January, Year 0", entries = {...}, count = N }
-- Groups sorted newest first (by year desc, then month desc).
-- Entries within each group keep their existing order (newest first from insert).
-- @param entries       array of entry tables
-- @param originalArray optional: the original (unfiltered) modData array for stable delete indices
local function groupEntriesByMonth(entries, originalArray)
    local byKey = {}
    local keyOrder = {}
    -- one pass over the original array, so a filtered list finds each
    -- entry's stable index without rescanning it per entry
    local origIndex = nil
    if originalArray and originalArray ~= entries then
        origIndex = {}
        for oi, oe in ipairs(originalArray) do
            if origIndex[oe] == nil then origIndex[oe] = oi end
        end
    end
    for i, entry in ipairs(entries) do
        local m = entry.month or 0
        local yr = entry.year or 0
        local key = m .. "_" .. yr
        if not byKey[key] then
            byKey[key] = {
                key     = key,
                month   = m,
                year    = yr,
                label   = ZeD.tr("UI_ZeD_Journal_GroupLabel", MONTHS_FULL[m + 1] and ZeD.tr(MONTHS_FULL[m + 1]) or "???", yr),
                entries = {},
            }
            keyOrder[#keyOrder + 1] = key
        end
        -- Find stable index in original array (for delete even when filtered)
        local origIdx = (origIndex and origIndex[entry]) or i
        byKey[key].entries[#byKey[key].entries + 1] = { idx = origIdx, entry = entry }
    end
    -- Sort groups newest first
    table.sort(keyOrder, function(a, b)
        local ga, gb = byKey[a], byKey[b]
        if ga.year ~= gb.year then return ga.year > gb.year end
        return ga.month > gb.month
    end)
    local result = {}
    for _, key in ipairs(keyOrder) do
        local g = byKey[key]
        g.count = #g.entries
        result[#result + 1] = g
    end
    return result
end

-- Wrapped lines for one entry's text, remembered per width and font. Wrapping
-- measures every word, so doing it for every entry twice a frame was the
-- journal's main cost. The memory is dropped when the font or text scale
-- changes, and when it has grown past a few thousand entries (window resizes
-- leave old widths behind).
local _wrap = { byWidth = {}, n = 0 }   -- (font, scale: what the lines were made for)
local function wrapHit(entry, font, width)
    local c, scale = _wrap, ZeD.T.scale
    if c.font ~= font or c.scale ~= scale or c.n > 4000 then
        c.font, c.scale, c.byWidth, c.n = font, scale, {}, 0
    end
    local byEntry = c.byWidth[width]
    local hit = byEntry and byEntry[entry]
    return hit and hit.text == entry.text and hit.lines or nil
end
local function wrappedLines(entry, font, width)
    local lines = wrapHit(entry, font, width)
    if lines then return lines end
    local c = _wrap
    local byEntry = c.byWidth[width]
    if not byEntry then
        byEntry = {}
        c.byWidth[width] = byEntry
    end
    lines = wrapText(entry.text, font, width)
    byEntry[entry] = { text = entry.text, lines = lines }
    c.n = c.n + 1
    return lines
end

-- How many lines an entry takes: from its wrapped lines, made now while getTimestampMs is before `till`; past that a
-- close guess from its length. (Dec 22 2026: a long log wrapped every entry, word by word, in the frame the Journal
-- opened. It takes WRAP_MS of a frame now, and the entries near the view are always wrapped for real.)
local WRAP_MS = 3
local function lineCount(entry, font, width, till)
    local lines = wrapHit(entry, font, width)
    if not lines and getTimestampMs() < till then lines = wrappedLines(entry, font, width) end
    if lines then return #lines end
    local text = entry.text
    if type(text) ~= "string" then return 1 end
    local perLine = math.max(1, math.floor(width * 11 / math.max(1, ZeD.TM:MeasureStringX(font, "they said n"))))
    local n = 0
    for par in string.gmatch(text, "[^\n]+") do n = n + math.max(1, math.ceil(#par / perLine)) end
    return math.max(1, n)
end

--- An entry's height down to its divider, as the log lays it out: the head row, the gap, each of its
--- n lines (bodyH and lineGap under it), and xs. The alternate entry's stripe is this tall.
function ZeD.JournalTab.entryH(headH, rowGap, n, bodyH, lineGap, xs)
    return headH + rowGap + n * (bodyH + lineGap) + xs
end

-- The month groups for the entries the search leaves (its words in what was
-- written, or in a tag's word: entryMatches), rebuilt only when the
-- entry list or the search text changes (the first and last entries and the
-- count catch an add or a delete, as the list is the player's live data).
local function journalGroups(win, entries, searchQ)
    local n = #entries
    local c = win._journalGroupCache
    local lang = ZeD.trTestOn() and 1 or 0   -- (the group names are translated; the test language changes them)
    if c and c.src == entries and c.n == n and c.first == entries[1]
            and c.last == entries[n] and c.q == searchQ and c.lang == lang then
        return c.groups
    end
    local filtered = entries
    if searchQ ~= "" then
        local q = string.lower(searchQ)
        local low = tagWordsLower()
        filtered = {}
        for _, entry in ipairs(entries) do
            if entryMatches(entry, q, low) then
                filtered[#filtered + 1] = entry
            end
        end
    end
    local groups = groupEntriesByMonth(filtered, entries)
    win._journalGroupCache = { src = entries, n = n, first = entries[1], last = entries[n], q = searchQ, lang = lang, groups = groups }
    return groups
end
ZeD.JournalTab.groups = journalGroups

-- ============================================================================
-- RECIPE CATALOG — combined craft + build, built once (module-level cache)
-- ============================================================================

local _jRecipeCatalog   = nil   -- grouped by category
local _jFlatRecipes     = nil   -- ordered flat list
local _jCategories      = nil   -- category bar entries
local _jRecipeByName    = nil   -- name → entry lookup

-- (Dec 22 2026, the hunt for frame falls: the catalog was made whole in the frame the Recipes page first opened, every
-- craft and build recipe with its inputs, outputs and skills. It is made in slices now: a little on each frame the
-- Journal is up on another page, and faster while the Recipes page itself waits for it.)
local _jCatalogPass = nil   -- the catalog being made: { byCat, flat, byName, craft, build, i, stage, .. }

-- process one recipe into the catalog
local function addJRecipe(pd, recipe, source)
    local CC = ZeD.CraftingCore
    local byCat, flat, byName = pd.byCat, pd.flat, pd.byName
    local skillName = nil
    local requiredLevel = 0
    if recipe:getRequiredSkillCount() > 0 then
        local ok, rs = pcall(function() return recipe:getRequiredSkill(0) end)
        if ok and rs then
            skillName = tostring(rs:getPerk():getName())
            requiredLevel = rs:getLevel()
        end
    end

    local category = CC.resolveCategory(recipe, skillName)
    local catKey = string.lower(category)
    if not byCat[catKey] then
        byCat[catKey] = { label = category, recipes = {} }
    end
    local name = recipe:getName()
    if byName[name] then return end  -- dedup (recipe in both craft+build)

    local inputDefs  = CC.prebakeInputs(recipe)
    local outputDefs = CC.prebakeOutputs(recipe)
    local skillDefs  = CC.prebakeSkills(recipe)

    local needLearn = false
    pcall(function() if recipe:needToBeLearn() then needLearn = true end end)

    local iconTex = nil
    pcall(function() iconTex = recipe:getIconTexture() end)

    -- the recipe's Tooltip: a translation key, read as the Crafting tab and the game's info box read it
    local description = nil
    if recipe.getTooltip then
        pcall(function()
            local k = recipe:getTooltip()
            if k and k ~= "" then
                local d = getText(k)
                if d and d ~= "" and d ~= k then description = tostring(d):gsub("<br>", " ") end
            end
        end)
    end

    local entry = {
        recipe        = recipe,
        displayName   = recipe:getTranslationName() or name,
        name          = name,
        category      = category,
        requiredLevel = requiredLevel,
        skillName     = skillName,
        inputDefs     = inputDefs,
        outputDefs    = outputDefs,
        skillDefs     = skillDefs,
        needLearn     = needLearn,
        iconTex       = iconTex,
        description   = description,
        source        = source,  -- "craft" or "build"
    }

    local list = byCat[catKey].recipes
    list[#list + 1] = entry
    flat[#flat + 1] = entry
    byName[name] = entry
end

local function byLevel(a, b)
    if a.requiredLevel ~= b.requiredLevel then return a.requiredLevel < b.requiredLevel end
    return a.displayName < b.displayName
end

-- One step of a merge sort of the flat list by name (two runs merged); true when it is whole.
local function sortStep(pd)
    local s = pd.sort
    if not s then s = { src = pd.flat, dst = {}, w = 1, i = 1 }; pd.sort = s end
    local src, dst, w, i, n = s.src, s.dst, s.w, s.i, #pd.flat
    if w >= n then return true end
    local a, b, aEnd, bEnd = i, i + w, math.min(i + w - 1, n), math.min(i + 2 * w - 1, n)
    for k = i, bEnd do
        if a <= aEnd and (b > bEnd or not (src[b].displayName < src[a].displayName)) then
            dst[k] = src[a]; a = a + 1
        else
            dst[k] = src[b]; b = b + 1
        end
    end
    s.i = bEnd + 1
    if s.i > n then s.src, s.dst, s.w, s.i = dst, src, w * 2, 1 end
    return s.w >= n
end

-- The catalog made on, until `stop` (getTimestampMs; nil: to its end). True once it stands.
local function buildJournalRecipeCatalog(playerObj, stop)
    if _jRecipeCatalog then return true end
    local pd = _jCatalogPass
    if not pd then
        pd = { byCat = {}, flat = {}, byName = {}, stage = 1, i = 0, list = ScriptManager.instance:getAllCraftRecipes() }
        _jCatalogPass = pd
    end
    while true do
        if pd.stage <= 2 then
            -- 1. Craft recipes, then 2. Build recipes
            local list = pd.list
            if list and pd.i < list:size() then
                pcall(function() addJRecipe(pd, list:get(pd.i), pd.stage == 1 and "craft" or "build") end)
                pd.i = pd.i + 1
            else
                pd.list, pd.i, pd.stage = nil, 0, pd.stage + 1
                if pd.stage == 2 and playerObj then   -- (needs player for BuildLogic)
                    pcall(function() pd.list = BuildLogic.new(playerObj, nil, nil):getAllBuildableRecipes() end)
                elseif pd.stage == 3 then
                    pd.groups = {}
                    for _, group in pairs(pd.byCat) do pd.groups[#pd.groups + 1] = group end
                end
            end
        elseif pd.stage == 3 then
            -- 3. each group sorted
            pd.i = pd.i + 1
            local g = pd.groups[pd.i]
            if g then table.sort(g.recipes, byLevel) else pd.stage = 4 end
        elseif sortStep(pd) then
            break
        end
        if stop and getTimestampMs() >= stop then return false end
    end

    table.sort(pd.groups, function(a, b) return a.label < b.label end)
    -- Build category list
    _jCategories = { { id = "all", label = "All", full = "All", count = #pd.flat } }
    for _, group in ipairs(pd.groups) do
        _jCategories[#_jCategories + 1] = {
            id    = string.lower(group.label),
            label = group.label,
            full  = group.label,
            count = #group.recipes,
        }
    end
    _jFlatRecipes = pd.sort and pd.sort.src or pd.flat
    _jRecipeByName = pd.byName
    _jRecipeCatalog = pd.groups
    _jCatalogPass = nil
    return true
end
ZeD.JournalTab._recipeCatalog = function(playerObj, stop)   -- (the sims: speed_maps_sim.lua)
    return buildJournalRecipeCatalog(playerObj, stop), _jFlatRecipes, _jCategories, _jRecipeByName
end

-- ============================================================================
-- DATA GATHERING — Journal
-- ============================================================================

function ZeD.JournalTab.gatherData(playerObj, win)
    local survived = playerObj:getTimeSurvived() or "Unknown"

    local md = playerObj:getModData()
    local fireKills = 0
    local carKills = 0
    local explosionKills = 0
    local weaponCats = {}

    -- through KillTracker: it runs (or retries) an old save's fix, and its rows add up
    -- to the total below even while that fix waits
    local zk = ZeD.KillTracker.data(playerObj)
    if zk then
        fireKills = zk.fire or 0
        carKills = zk.vehicle or 0
        explosionKills = zk.explosion or 0

        if zk.weapon then
            for _, def in ipairs(WEAPON_CAT_ORDER) do
                weaponCats[#weaponCats + 1] = { label = ZeD.tr(def.tr), count = zk.weapon[def.key] or 0 }
            end
        else
            for _, def in ipairs(WEAPON_CAT_ORDER) do
                weaponCats[#weaponCats + 1] = { label = ZeD.tr(def.tr), count = 0 }
            end
        end
    end

    -- The game's count already takes weapon, vehicle and explosion kills (it adds one
    -- to the attacker in hitConsequences and onHitByVehicleApplyDamage). A fire death
    -- clears the attacker first, so fire kills are the only ones it leaves out.
    -- KillTracker adds them, for the Identity tab and the death record too.
    local totalKills = ZeD.KillTracker.total(playerObj)

    -- (a kill the game counted and no row took is under Other, so the rows add up: QA's hunt c11-B6)
    local rest = zk and ZeD.KillTracker.unsorted(zk, totalKills) or 0
    if rest > 0 then
        for i, def in ipairs(WEAPON_CAT_ORDER) do
            if def.key == "Other" then weaponCats[i].count = weaponCats[i].count + rest end
        end
    end

    local journalEntries = {}
    if md and md.ZeD_Journal and md.ZeD_Journal.entries then
        journalEntries = md.ZeD_Journal.entries
    end

    -- the fold's rows (KillFold.lua): ZeD's own, each group's weapons; with KillCount on
    -- (ModSupport/KillCount.lua) the mod's tree, its weapons and car models
    -- (only for a window: the death record keeps ZeD's own rows)
    local kc = nil
    local KC = ZeD.KillCount
    if win and KC and KC.on() then
        local ok, v = pcall(KC.view, playerObj, win, zk, totalKills, WEAPON_CAT_ORDER)
        if ok then kc = v else print("[ZeD] KillCount support: " .. tostring(v)) end
    end
    if win and not kc and zk and ZeD.KillFold then
        local ok, v = pcall(ZeD.KillFold.ownView, zk, totalKills, WEAPON_CAT_ORDER)
        if ok then kc = v end
    end

    return {
        survived       = survived,
        totalKills     = totalKills,
        kc             = kc,
        fireKills      = fireKills,
        carKills       = carKills,
        explosionKills = explosionKills,
        weaponCats     = weaponCats,
        journalEntries = journalEntries,
    }
end

-- ============================================================================
-- DATA GATHERING — Recipes
-- ============================================================================

-- One recipe's row (CC.rowsRun, as the Craft tab's): its skill and learned checks; nil for one the game would not list
-- for the character (RecipeIndex.visible). Known recipes show as craftable-style, unknown as locked.
local function jRecipeRow(p, entry, playerObj)
    local CC, RI = ZeD.CraftingCore, ZeD.RecipeIndex
    if RI and not RI.visible(playerObj, entry.recipe, entry.source) then return nil end
    -- Skill check
    local hasSkill = true
    local playerLevel = 0
    if entry.skillName then
        playerLevel = CC.perkLevelOf(p.levels, playerObj, entry.skillName)
        hasSkill = playerLevel >= entry.requiredLevel
        -- (the game's rule for every required skill, not the first only: a recipe whose second skill is short
        -- is locked; playerLevel stays the first skill's, for the row)
        if entry.recipe then
            local okS, has = pcall(entry.recipe.characterHasRequiredSkills, entry.recipe, playerObj)
            if okS then hasSkill = has and true or false end
        end
    end
    -- Learned check
    local learned = true
    if entry.needLearn then
        local okK, known = pcall(playerObj.isRecipeKnown, playerObj, entry.recipe, true)   -- (really known: QA B11-2)
        learned = (okK and known) and true or false
    end
    -- (Dec 22 2026, QA's hunt c11-B1 and B4: the scan's answer, craftable or missing, stays on the row; every refresh put
    -- "known" over it. A recipe learned, or a skill reached, since the last refresh: the list is filtered again.)
    local status = (learned and hasSkill) and "unlocked" or "locked"
    local was = p.pool[entry]
    if was then
        if was.learned ~= learned or was.hasSkill ~= hasSkill then p.data.rowsTurned = true end
        if status == "unlocked" and (was.status == "craftable" or was.status == "missing") then status = was.status end
    end
    return CC.refreshRow(p.pool, entry, p.gen, p.prevGen, status, hasSkill, learned, playerLevel)
end

local JROWS_MS = 1000    -- the rows' refresh, as Craft's and Build's
local JPAGE_MS = 5       -- a frame's worth of the first list while the page waits for it
local JAHEAD_MS = 2      -- the same from another page of the Journal

-- The first list made ahead, a frame's worth (stop: getTimestampMs): the catalog, then this window's rows. True when
-- both stand.
local function recipesAhead(playerObj, win, stop)
    if win._jrecipeData then return true end
    if not buildJournalRecipeCatalog(playerObj, stop) then return false end
    local CC = ZeD.CraftingCore
    repeat
        if CC.rowsAhead(win, "jrecipe", _jFlatRecipes, jRecipeRow, playerObj, nil, nil) then return true end
    until getTimestampMs() >= stop
    return false
end

local _noRecipes, _noCategories = {}, { { id = "all", label = "All", full = "All", count = 0 } }

--- Gather recipe data in CraftingCore format (for CC.render).
-- Returns { recipes = [...], categories = [...], flatRecipes = [...] }; while the first list is still being made, what
-- there is of it (it is in the alphabet's order, so the rows in view come first).
function ZeD.JournalTab.gatherRecipeData(playerObj, win)
    local CC = ZeD.CraftingCore
    local data = win._jrecipeData
    if not data and not recipesAhead(playerObj, win, getTimestampMs() + JPAGE_MS) then
        local ah = win._jrecipeRowAhead
        data = ah and ah.data or { recipes = _noRecipes }
    else
        data = CC.rowsRun(win, "jrecipe", JROWS_MS, data, _jFlatRecipes, jRecipeRow, playerObj)
        win._jrecipeData = data
    end
    data.categories, data.flatRecipes = _jCategories or _noCategories, _jFlatRecipes or _noRecipes
    return data
end

-- ============================================================================
-- HEIGHT MEASUREMENT — Journal
-- ============================================================================

-- Under an open month's line, before its first entry: the entry's delete key stands clear of the line (punch 351).
-- The measure and the draw both read it.
local MONTH_GAP = 6   -- design units

-- groups: the month groups the draw pass will show (search applied); the
-- scrollbar is sized from the same list.
function ZeD.JournalTab._measureJournalContent(data, contentW, collapsedMap, groups)
    local T = ZeD.T
    local bodyH = ZeD.TM:getFontHeight(T.fontF2)
    local secH  = ZeD.TM:getFontHeight(T.fontF1)
    local groupHeaderH = T.px(15)   -- the category row (its line is inside it)

    groups = groups or groupEntriesByMonth(data.journalEntries)
    local totalH = 0
    local till = getTimestampMs() + WRAP_MS

    if #groups == 0 then
        totalH = totalH + secH + T.sp.sm
    else
        for _, group in ipairs(groups) do
            totalH = totalH + groupHeaderH
            if not (collapsedMap and collapsedMap[group.key]) then
                totalH = totalH + T.px(MONTH_GAP)
                for _, wrapped in ipairs(group.entries) do
                    local entry = wrapped.entry
                    totalH = totalH + entryHeadH() + T.sp.rowGap
                    totalH = totalH + lineCount(entry, T.fontF2, contentW, till) * (bodyH + T.px(2))
                    totalH = totalH + T.sp.xs + T.px(1) + T.sp.afterGroove
                end
            end
        end
    end

    return totalH
end

-- ============================================================================
-- HEIGHT MEASUREMENT — Recipes
-- ============================================================================

function ZeD.JournalTab._measureRecipeContent(recipeData, expandedMap, contentW)
    -- Grid-based measurement (expandedMap unused, kept for signature compat)
    local T = ZeD.T
    local secH = ZeD.TM:getFontHeight(T.fontF1)
    local pillH = secH + T.px(8)
    local catBarH = pillH + T.sp.xs
    local footerH = secH + T.sp.sm
    local pad = T.sp.sm

    local itemCount = 0
    if recipeData and recipeData.groups then
        for _, group in ipairs(recipeData.groups) do
            itemCount = itemCount + #group.items
        end
    end

    local cols = math.max(1, math.floor((contentW or T.px(200)) / (T.px(RCELL_SZ) + T.px(RCELL_GAP))))
    local rows = math.ceil(itemCount / cols)
    return catBarH + rows * (T.px(RCELL_SZ) + T.px(RCELL_GAP)) + pad + footerH
end

-- ============================================================================
-- RENDERER — JOURNAL SUB-TAB (full-width diary)
-- ============================================================================

local _reachProbe = {}   -- an entry's head row as inPadReach reads a rect (one table, refilled per entry)

-- (QA B10, Nov 27 2026: an old entry 70 days after a July 9 start read "Day 69" where the
-- calendar gives Day 71; the day was counted on 30-day months. The game keeps the real calendar,
-- so the count does too: the month lengths and the Gregorian leap years.)
local _monthDays = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }

--- Days from a fixed origin to a date as the game stores it (month and day from 0); two dates'
--- difference is the days between them.
function ZeD.JournalTab.dayNumber(year, month0, day0)
    year = math.floor(tonumber(year) or 0)
    month0 = math.max(0, math.min(11, math.floor(tonumber(month0) or 0)))
    local y = year - 1
    local n = y * 365 + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400)
    local leap = (year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0
    for m = 1, month0 do
        n = n + _monthDays[m]
        if m == 2 and leap then n = n + 1 end
    end
    return n + math.floor(tonumber(day0) or 0)
end

local function renderJournal(panel, win, x, y, w, h)
    local T    = ZeD.T
    local A    = ZeD.Atoms
    local M    = ZeD.Molecules

    -- Search field positioned by the Journal's header (drawHeader, right of the tab's title).
    -- The page's band at its foot (Save; the delete question takes its place):
    -- the log scrolls above it.
    local bandH = M.bandH()
    h = h - bandH

    -- Controller: resolve the currently focused element id for cue paints.
    -- Every element type on this page shares the charTabContent zone; the
    -- live element check is what decides whether a cue paints.
    local Focus = ZeD and ZeD.Input and ZeD.Input.Focus
    -- (for the scroll-follow below; the marks are asked of the library per element: focusOf)
    local gpFocusedId = nil
    if Focus and Focus.liveZone and Focus.liveElement then
        local fz = Focus.liveZone(win)
        if fz and fz.zone == "charTabContent" then
            local fe = Focus.liveElement(win)
            gpFocusedId = fe and fe.id or nil
        end
    end

    -- Throttled data refresh: every 250 ms, at once when the cache was dropped
    if ZeD.CraftingCore.due(win, "_journalAt", 250, not win._journalCache) then
        win._journalCache = ZeD.JournalTab.gatherData(win._playerObj, win)
    end
    local data = win._journalCache

    local bodyH = ZeD.TM:getFontHeight(T.fontF2)
    local secH  = ZeD.TM:getFontHeight(T.fontF1)

    -- Scroll setup
    local scroll  = win._journalScroll
    local scrollW = T.sp.scrollbarW
    local pad = T.sp.sm

    -- Inset content area by pad on each side (keep originals for stencil/scroll)
    local outerX = x
    local outerW = w
    x = x + pad
    w = w - pad * 2
    local contentW = w

    -- Measure Zone A (kills disclosure + entry box)
    local statRowEstH = math.max(secH, bodyH) + T.px(4)
    local zoneAEstH = T.sp.sm + T.px(20) + T.sp.rowGap   -- the kills section head is 20u
    if win._killsExpanded and data.kc and win._kcFoldH then
        -- (KillCount's fold: its height as last drawn)
        zoneAEstH = zoneAEstH + win._kcFoldH
    elseif win._killsExpanded then
        -- 3 fixed rows (fire, vehicle, explosion) + all weapon categories (KillCount's: its rows, the
        -- Player pop-up and the Server line, until it has drawn once)
        local killRows = 3 + #data.weaponCats
        if data.kc then killRows = #data.kc.rows + (data.kc.picker and 2 or 0) end
        zoneAEstH = zoneAEstH + killRows * (statRowEstH + T.sp.rowGap)
    end
    -- the write box, its tag picks, then Into (a carried notebook) on its own row when there is one
    -- (the picks measured at the narrower width, with the scrollbar: one row more at most)
    local intoShown = ZeD.JournalReaders.intoShown(win)
    zoneAEstH = zoneAEstH + T.sp.xs + T.px(1) + T.sp.afterGroove
        + T.px(ENTRY_INPUT_H) + T.sp.xs + pickLayout(win, contentW - scrollW - T.px(2)).h + T.sp.xs
        + (intoShown and (T.buttonH + T.sp.sm) or 0) + T.px(1) + T.sp.afterLine

    local entryGroups = journalGroups(win, data.journalEntries, win._journalSearchText or "")
    local entryContentH = ZeD.JournalTab._measureJournalContent(data, contentW - scrollW - T.px(2), win._journalGroupCollapsed, entryGroups)
    local totalContentH = zoneAEstH + entryContentH

    local needsScroll = totalContentH > h
    scroll.visible = needsScroll
    local drawW = contentW
    if needsScroll then
        scroll.x = outerX + outerW - scrollW
        scroll.y = y
        scroll.height = h
        scroll:setBarSize(h / totalContentH)
        drawW = contentW - scrollW - T.px(2)
    else
        scroll:setScrollPos(0)
    end

    -- Controller: scroll so the focus stays in view. Pin only when the
    -- focused id CHANGED — continuous pinning would fight input-mode
    -- oscillation. Uses LAST frame's zones (captured before clear) since
    -- this frame's zones aren't stamped yet. One-frame lag: imperceptible.
    if needsScroll and gpFocusedId and gpFocusedId ~= win._lastPinnedJournalId then
        local ty, th = nil, nil
        -- (Save is in the band, which does not scroll)
        local kcz = zoneById(win._kcZones, gpFocusedId) or zoneById(win._kcListZones, gpFocusedId)
        if gpFocusedId == "journal:__kills" and win._journalKillsZone then
            ty, th = win._journalKillsZone.y, win._journalKillsZone.h
        elseif kcz then
            ty, th = kcz.y, kcz.h
        elseif gpFocusedId == "journal:__write" and win._journalWriteZone then
            ty, th = win._journalWriteZone.y, win._journalWriteZone.h
        elseif gpFocusedId == "jr:into" and win._journalIntoZone then
            ty, th = win._journalIntoZone.y, win._journalIntoZone.h
        elseif win._journalGroupZones then
            for _, z in ipairs(win._journalGroupZones) do
                if ("journal:group:" .. tostring(z.id)) == gpFocusedId then
                    ty, th = z.y, z.h
                    break
                end
            end
        end
        if not ty and win._journalDeleteZones then
            for _, z in ipairs(win._journalDeleteZones) do
                if ("journal:del:" .. tostring(z.entryIdx)) == gpFocusedId then
                    ty, th = z.y, z.h
                    break
                end
            end
        end
        -- a tag pick, or a tag on an entry
        if not ty then
            local tz = zoneById(win._journalPickZones, gpFocusedId) or zoneById(win._journalTagZones, gpFocusedId)
            if tz then ty, th = tz.y, tz.h end
        end
        if ty and th then
            local prevScrollOff = math.floor(scroll.scrollPos * (totalContentH - h))
            local contentTy = ty - (y - prevScrollOff)  -- convert screen-space Y to content-space
            local margin = T.px(8)
            local viewTop = 0
            local viewBot = h
            local screenTop = contentTy - prevScrollOff
            local screenBot = screenTop + th
            local newOff = prevScrollOff
            if screenTop < viewTop + margin then
                newOff = math.max(0, contentTy - margin)
            elseif screenBot > viewBot - margin then
                newOff = math.min(totalContentH - h, contentTy + th - h + margin)
            end
            if newOff ~= prevScrollOff and totalContentH > h then
                scroll:setScrollPos(newOff / (totalContentH - h))
            end
        end
        win._lastPinnedJournalId = gpFocusedId
    end

    local stencilW = needsScroll and (outerW - scrollW) or outerW
    panel:setStencilRect(outerX, y, stencilW, h)
    -- the log's view (a tag's click counts only inside it)
    local view = win._journalView or {}
    win._journalView = view
    view.x, view.y, view.w, view.h = outerX, y, stencilW, h

    local scrollOff = 0
    if needsScroll then
        scrollOff = math.floor(scroll.scrollPos * (totalContentH - h))
    end

    local curY = y - scrollOff + T.sp.sm

    -- Kills: a section head that folds (the total is its count); the controller's mark and
    -- the hover wash come with the molecule
    win._killsRowY = curY
    local killsHover = hoverIn(panel, x, curY, drawW, T.px(20), y, y + h)
    if killsHover then
        help(win, ZeD.tr(win._killsExpanded and "UI_ZeD_Journal_HelpKillsHide" or "UI_ZeD_Journal_HelpKillsShow"))
    end
    -- (punch list 175, D6: the one section style, the small mono line that folds, as Moodles, Fitness and Presets)
    _killsOpts.hover, _killsOpts.focus, _killsOpts.h = killsHover, focusOf(win, "journal:__kills"), T.px(20)
    local rowH = M.drawCategoryRow(panel, x, curY, drawW, getText("IGUI_char_Zombies_Killed"),
        data.kc and data.kc.total or data.totalKills, win._killsExpanded, _killsOpts)
    win._killsRowH = rowH
    -- the kills head's hit zone for the focusable builder (the real height the molecule drew)
    win._journalKillsZone = { x = x, y = curY, w = drawW, h = rowH }
    curY = curY + rowH + T.sp.rowGap

    if win._killsExpanded and data.kc then
        -- each group folds open to its weapons (KillFold.lua; KillCount's tree with that mod on)
        _kcHelpers.help, _kcHelpers.focusOf, _kcHelpers.hoverIn = help, focusOf, hoverIn
        curY = ZeD.KillFold.drawFold(panel, win, data.kc, x + T.sp.md, curY, drawW - T.sp.md, y, y + h, _kcHelpers)
    elseif win._killsExpanded then
        local indent = T.sp.md
        local innerW = drawW - indent

        rowH = M.drawStatRowDot(panel, x + indent, curY, innerW, ZeD.tr("UI_ZeD_Journal_KillFire"), tostring(data.fireKills), T.warning)
        curY = curY + rowH + T.sp.rowGap
        rowH = M.drawStatRowDot(panel, x + indent, curY, innerW, ZeD.tr("UI_ZeD_Journal_KillVehicle"), tostring(data.carKills), T.info)
        curY = curY + rowH + T.sp.rowGap
        rowH = M.drawStatRowDot(panel, x + indent, curY, innerW, ZeD.tr("UI_ZeD_Journal_KillExplosion"), tostring(data.explosionKills), T.danger)
        curY = curY + rowH + T.sp.rowGap

        for _, cat in ipairs(data.weaponCats) do
            rowH = M.drawStatRow(panel, x + indent, curY, innerW, cat.label, tostring(cat.count))
            curY = curY + rowH + T.sp.rowGap
        end
    end

    curY = curY + T.sp.xs
    A.drawDividerH(panel, x, curY, drawW)
    curY = curY + T.px(1) + T.sp.afterGroove

    -- Text entry (positioned on the drawer panel — a drawer child); Save is in the band
    local entryBox = win._journalInput
    if entryBox then
        entryBox:setX(x)
        entryBox:setY(curY)
        -- (an item card open over the tab: the box ends where the card starts, so it and Save
        -- stay in use; a box the card would lie over hides, as a child panel can't be cut)
        local _, entryR = M.bandRoom(panel, x, drawW, T.px(80))
        entryBox:setWidth(entryR - x)
        entryBox:setHeight(T.px(ENTRY_INPUT_H))
        -- (a child panel isn't cut by the log's clip: scrolled even partly past the log's top or foot, under
        -- the band, it hides; the window reads this flag where it shows the box. QA, Dec 2 2026: with every
        -- KillCount group open the box ran under the band and Save)
        win._journalInputOut = curY < y or curY + T.px(ENTRY_INPUT_H) > y + h
        -- the controller's stop on it (punch list 252: A opens the pad keyboard) and its mark
        local wz = win._journalWriteZone or {}
        win._journalWriteZone = wz
        wz.x, wz.y, wz.w, wz.h = x, curY, entryR - x, T.px(ENTRY_INPUT_H)
        local wf = focusOf(win, "journal:__write")
        if wf and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, wz.x, wz.y, wz.w, wz.h, wf) end
        curY = curY + T.px(ENTRY_INPUT_H) + T.sp.xs
    end
    -- the tag picks under it (ticked ones go with the entry on Save)
    curY = curY + drawPicks(panel, win, x, curY, drawW, y, y + h) + T.sp.xs
    win._journalIntoZone = nil
    if intoShown then
        -- Into: the log only, or a carried notebook the character writes it in too (it stays
        -- with the write box); its place for the controller's scroll-follow (punch list 254)
        local iw = ZeD.JournalReaders.drawLogInto(panel, win, x, curY, drawW, T.buttonH)
        if iw and iw > 0 then
            local iz = win._journalIntoKeep or {}
            win._journalIntoKeep, win._journalIntoZone = iz, iz
            iz.x, iz.y, iz.w, iz.h = x, curY, iw, T.buttonH
        end
        curY = curY + T.buttonH + T.sp.sm
    end

    A.drawDividerH(panel, x, curY, drawW, true)
    curY = curY + T.px(1) + T.sp.afterLine

    -- Filter entries by search text (if any), then group by month
    -- (the grouped list is cached; it is rebuilt only when the entries or
    -- the search text change)
    local groups = journalGroups(win, data.journalEntries, win._journalSearchText or "")

    -- Journal entries — grouped by month, newest first
    local groupZones = {}
    local deleteZones = {}
    -- (the tags' zones: one list kept on the window, refilled each frame with the layouts' own
    -- zone tables; the loop draws every entry each frame, so it makes no table per tag)
    local tagZones = win._journalTagZones
    if not tagZones then tagZones = {}; win._journalTagZones = tagZones end
    for i = #tagZones, 1, -1 do tagZones[i] = nil end
    local delSz = T.buttonH - T.px(4)   -- the delete icon button: a list row's button size
    local headH = entryHeadH()
    -- the test language's state, read once a frame (the stamps and the tags' layouts key on it)
    local testOn = ZeD.trTestOn() and true or false
    local stampKey = testOn and "t" or "n"
    -- an entry's tags are drawn, and are stops, only near the view: the band the controller's
    -- stops come from (inPadReach); a long log's far entries cost no tag work each frame
    local reach = _reachProbe
    local underH = T.px(1) + T.sp.afterGroove   -- (an entry's divider and the space after it)

    if #groups == 0 then
        curY = curY + M.drawEmptyLine(panel, x, curY, drawW, ZeD.tr("UI_ZeD_Journal_NoEntries"))
    else
        for _, group in ipairs(groups) do
            local collapsed = win._journalGroupCollapsed[group.key]

            -- Group header: a category row ("v January, Year 0 (3)")
            local headerY = curY
            local gh = T.px(15)
            local gHover = hoverIn(panel, x, headerY, drawW, gh, y, y + h)
            if gHover then help(win, ZeD.tr(collapsed and "UI_ZeD_Journal_HelpGroupShow" or "UI_ZeD_Journal_HelpGroupHide", group.label)) end
            curY = curY + M.drawCategoryRow(panel, x, curY, drawW, group.label, group.count, not collapsed,
                { hover = gHover, focus = focusOf(win, "journal:group:" .. tostring(group.key)), inset = T.px(2) })
            groupZones[#groupZones + 1] = { id = group.key, x = x, y = headerY, w = drawW, h = gh }

            -- Entries (if not collapsed)
            if not collapsed then
                curY = curY + T.px(MONTH_GAP)
                local entryIdx = 0
                for _, wrapped in ipairs(group.entries) do
                  local entry = wrapped.entry
                  -- (an entry out of the pad's reach, a view's height past the view, is only stepped over: it was
                  -- drawn in full each frame under the clip, a dozen calls into the game an entry. QA's hunt c11-S1)
                  reach.y = curY
                  reach.h = ZeD.JournalTab.entryH(headH, T.sp.rowGap, lineCount(entry, T.fontF2, drawW, 0), bodyH, T.px(2), T.sp.xs)
                  if not ZeD.JournalTab.inPadReach(win, reach) then
                    entryIdx = entryIdx + 1
                    curY = curY + reach.h + underH
                  else
                    local lines = wrappedLines(entry, T.fontF2, drawW)
                    -- Alternating entry stripe, the entry's whole height (QA J8, Nov 27 2026: it covered
                    -- the date and one line, so a long striped entry read as two)
                    if entryIdx % 2 == 1 then
                        local st = T.stripe
                        panel:drawRect(x, curY, drawW, ZeD.JournalTab.entryH(headH, T.sp.rowGap, #lines, bodyH, T.px(2), T.sp.xs),
                            st.a, st.r, st.g, st.b)
                    end
                    entryIdx = entryIdx + 1
                    -- The stamp is built once per entry and language state (the loop draws every
                    -- entry each frame, and a translated phrase costs more than a concatenation).
                    local dateStr = wrapped.stamp
                    if dateStr == nil or wrapped.stampKey ~= stampKey then
                        local monthStr = MONTHS[(entry.month or 0) + 1] and ZeD.tr(MONTHS[(entry.month or 0) + 1]) or "???"
                        local dayStr   = tostring((entry.day or 0) + 1)
                        local hourStr  = string.format("%02d:%02d", entry.hour or 0, entry.minute or 0)

                        -- Compute survival day (stored on new entries; derive for old ones)
                        local survDay = entry.survivalDay
                        if not survDay then
                            local gt = getGameTime()
                            local dayNo = ZeD.JournalTab.dayNumber
                            survDay = math.max(1, dayNo(entry.year or 0, entry.month or 0, entry.day or 0)
                                - dayNo(gt:getStartYear(), gt:getStartMonth(), gt:getStartDay()) + 1)
                        end

                        -- (QA's visual noise audit 42, Nov 20 2026: "Day 7  Jul 23, 1993 - 10:05" under "July, Year
                        -- 1993". The year is the group's: "Day 7  Jul 23  10:05", from the day and short date phrases
                        -- the tickets use, so each language keeps its own day and month order)
                        dateStr = ZeD.tr("UI_ZeD_Tk_Day", survDay) .. "  " .. ZeD.tr("UI_ZeD_Tk_ShortDate", monthStr, dayStr)
                            .. "  " .. hourStr
                        -- written into a notebook too: which, and the page
                        if entry.source and entry.source.name then
                            dateStr = dateStr .. " | " .. ZeD.tr("UI_ZeD_Journal_EntrySource", tostring(entry.source.name), tostring(entry.source.page))
                        end
                        wrapped.stamp, wrapped.stampKey = dateStr, stampKey
                    end

                    -- its tags between the date and the delete cross (the date ends short of them)
                    local delX = x + drawW - delSz
                    local tagX = nil
                    reach.h = headH
                    if ZeD.JournalTab.inPadReach(win, reach) then
                        tagX = drawEntryTags(panel, win, wrapped, delX - T.px(8), curY, headH, drawW - delSz - T.px(8),
                            y, y + h, tagZones, testOn)
                    end
                    dateStr = truncText(dateStr, T.fontF3, (tagX or delX) - x - T.px(8))
                    panel:drawText(dateStr, x, curY + math.floor((headH - ZeD.TM:getFontHeight(T.fontF3)) / 2),
                        T.toneNorm.r, T.toneNorm.g, T.toneNorm.b, T.toneNorm.a or 1, T.fontF3)

                    -- Delete: an icon button that asks first (the question band at the foot)
                    local delY = curY + math.floor((headH - delSz) / 2)
                    local dHover = hoverIn(panel, delX, delY, delSz, delSz, y, y + h)
                    M.drawIconButton(panel, delX, delY, delSz, drawCross, {
                        hover = dHover, focus = focusOf(win, "journal:del:" .. tostring(wrapped.idx)), win = win,
                        hint = ZeD.tr("UI_ZeD_Journal_Delete"), id = "jdel:" .. tostring(wrapped.idx),
                        help = ZeD.tr("UI_ZeD_Journal_HelpDelete"), iconSize = T.px(8),
                    })
                    deleteZones[#deleteZones + 1] = {
                        entryIdx = wrapped.idx,
                        x = delX, y = delY, w = delSz, h = delSz,
                    }

                    curY = curY + headH + T.sp.rowGap

                    for _, line in ipairs(lines) do
                        A.drawBody(panel, line, x, curY)
                        curY = curY + bodyH + T.px(2)
                    end
                    curY = curY + T.sp.xs

                    A.drawDividerH(panel, x, curY, drawW)
                    curY = curY + underH
                  end
                end
            end
        end
    end
    win._journalGroupZones  = groupZones
    win._journalDeleteZones = deleteZones

    -- KillCount's Player list, open: last, over the log
    if data.kc and win._killsExpanded then
        ZeD.KillFold.drawList(panel, win)
    else
        win._kcZones = nil
        if ZeD.KillFold then ZeD.KillFold.shutList(win) end
    end

    panel:clearStencilRect()

    if needsScroll then
        scroll:draw(panel)
    end

    -- The band at the page's foot, under the log: Save at the right (the window's button, a
    -- drawer child, placed here). The question before a delete takes its place (Cancel and
    -- Delete) and Save hides while it asks.
    local ask = win._journalAsk
    local by = y + h
    local saveBtn = win._journalSaveBtn
    win._journalAskRects = nil
    win._journalSaveBtnZone = nil
    local br = win._journalBandRect or {}
    win._journalBandRect = br
    br.x, br.y, br.w, br.h = outerX, by, outerW, bandH
    if ask then
        if saveBtn then saveBtn:setVisible(false) end
        local _, cancel, verb = M.drawQuestionBand(panel, outerX, by, outerW, ZeD.tr("UI_ZeD_Journal_AskDelete"),
            ZeD.tr("UI_ZeD_Journal_Delete"), { danger = true, win = win,
                cancelFocus = focusOf(win, "journal:ask:cancel"), verbFocus = focusOf(win, "journal:ask:verb") })
        win._journalAskRects = { cancel = cancel, verb = verb, band = { x = outerX, y = by, w = outerW, h = bandH } }
    else
        _saveBandSpec.win = win
        M.drawBand(panel, outerX, by, outerW, _saveBandSpec)
        if saveBtn then
            local btnW, btnH = saveBtn:getWidth(), T.buttonH
            -- (an item card open over the tab: Save sits in the part it leaves showing, as the band's buttons do)
            local _, roomR = M.bandRoom(panel, outerX, outerW, btnW + 2 * T.px(8))
            local btnX, btnY = roomR - T.px(8) - btnW, by + math.floor((M.bandH() - btnH) / 2)
            if saveBtn:getX() ~= btnX or saveBtn:getY() ~= btnY then saveBtn:setX(btnX); saveBtn:setY(btnY) end
            -- greyed while a line ZeD queued is still going into a notebook (QA J20, Nov 27 2026)
            local JR = ZeD.JournalReaders
            saveBtn._zedOpts = saveBtn._zedOpts or {}
            saveBtn._zedOpts.disabled = (JR and JR.logBusy and JR.logBusy(win)) and true or nil
            -- Controller: stamp the save button's hit zone and mark it BEHIND the button's
            -- own render (the button is a drawer child, drawn after this panel, and
            -- transparent, so the mark shows through).
            win._journalSaveBtnZone = { x = btnX, y = btnY, w = btnW, h = btnH }
            local saveFocus = focusOf(win, "journal:__save")
            if saveFocus then ZeD.Focus.mark(panel, btnX, btnY, btnW, btnH, saveFocus) end
        end
    end
end

-- ============================================================================
-- DELETING AN ENTRY — asked first, as a band at the foot of the log
-- ============================================================================

-- the entries array on the player (nil when the character has none)
local function journalEntries(win)
    local md = win and win._playerObj and win._playerObj:getModData()
    return md and md.ZeD_Journal and md.ZeD_Journal.entries or nil
end

--- Ask whether to delete a log entry: shows the question band ("Delete the entry? It
-- can't be brought back." with Cancel and Delete) and deletes only on Delete.
-- @param win    the Character window
-- @param entry  the entry table (an element of the player's ZeD_Journal.entries); a number
--               (an index into them) or a delete zone carrying entryIdx also works
-- @param index  optional: the entry's index in the player's entries, when entry is nil
function ZeD.JournalTab.askDelete(win, entry, index)
    local entries = journalEntries(win)
    if not entries then return end
    local tbl = entry
    if tbl == nil then tbl = index end
    if type(tbl) == "number" then tbl = entries[tbl]
    elseif type(tbl) == "table" and tbl.entryIdx then tbl = entries[tbl.entryIdx] end
    if type(tbl) ~= "table" then return end
    win._journalAsk = { entry = tbl }
    ZeD.JournalTab._asking[win] = true
end

-- (QA B12, Nov 27 2026: after a visit to Skills the question was still up about the same entry.
-- The question belongs to the Journal tab: the windows asking are watched each frame and the
-- question goes once the tab is left or the window is shut. Only windows with a question are
-- in the list, so nothing runs while none asks.)
ZeD.JournalTab._asking = ZeD.JournalTab._asking or {}

--- Drop the delete question when its window no longer shows the Journal tab. True when it dropped one.
function ZeD.JournalTab.dropStaleAsk(win)
    if not (win and win._journalAsk) then return false end
    local shown = win._activeTab == "journal" and win._drawerMode == "tab" and win._drawerOpen ~= false
    if shown and win.isVisible then
        local ok, vis = pcall(win.isVisible, win)
        if ok and vis == false then shown = false end
    end
    -- (QA's leak check, Nov 27 2026: a window shut with the question up still answered visible once
    -- off the UI manager, so it stayed in the watch, read every frame. Only the player's open
    -- Character window (ZeD_CharacterWindow.getWindow, nil once shut) keeps a question.)
    local CW = ZeD_CharacterWindow
    if shown and CW and CW.getWindow then
        local ok, open = pcall(CW.getWindow, win.playerNum or 0)
        if ok and open ~= win then shown = false end
    end
    if shown then return false end
    win._journalAsk, win._journalAskRects = nil, nil
    return true
end

local function watchAsks()
    local list = ZeD.JournalTab._asking
    local gone
    for win in pairs(list) do
        ZeD.JournalTab.dropStaleAsk(win)
        if not win._journalAsk then gone = gone or {}; gone[#gone + 1] = win end
    end
    if gone then for _, w in ipairs(gone) do list[w] = nil end end
end
ZeD.JournalTab._watchAsks = watchAsks
if Events and Events.OnPreUIDraw then Events.OnPreUIDraw.Add(watchAsks) end

--- Delete the entry the question is about (the Delete answer); does nothing without one.
function ZeD.JournalTab.confirmDelete(win)
    local ask = win and win._journalAsk
    win._journalAsk, win._journalAskRects = nil, nil
    local entries = journalEntries(win)
    if not (ask and entries) then return end
    for i, e in ipairs(entries) do
        if e == ask.entry then
            table.remove(entries, i)
            -- the controller lands on the entry that took its place, else the one before it (JT.land)
            win._journalLand = { entry = entries[i] or entries[i - 1], at = i }
            break
        end
    end
    win._journalCache = nil
    win._journalGroupCache = nil
end

--- Drop the question (the Cancel answer): the controller goes back to the entry's delete cross.
function ZeD.JournalTab.cancelDelete(win)
    if not win then return end
    local ask = win._journalAsk
    win._journalAsk, win._journalAskRects = nil, nil
    if ask and ask.entry then win._journalLand = { entry = ask.entry } end
end

--- Where the controller lands after the delete question (the Log page's builder calls it with its stops): the
-- entry's delete cross on Cancel; after Delete the next entry's, else the one before. An entry out of the pad's
-- reach gives the nearest cross. Sets elements._focusIdx.
function ZeD.JournalTab.land(win, elements)
    local l = win and win._journalLand
    if not (l and elements) then return end
    win._journalLand = nil
    local entries = journalEntries(win)
    if not (entries and l.entry) then return end
    local want = l.at
    for i, e in ipairs(entries) do
        if e == l.entry then want = i; break end
    end
    if not want then return end
    local best, bestD = nil, nil
    for i, el in ipairs(elements) do
        if el.journalKind == "delete" and el.entryIdx then
            local d = math.abs(el.entryIdx - want)
            if not bestD or d < bestD then best, bestD = i, d end
        end
    end
    if best then elements._focusIdx = best
    elseif (l.tries or 0) < 5 then
        l.tries = (l.tries or 0) + 1   -- (the crosses not stamped yet: tried again on the next builds)
        win._journalLand = l
    end
end

--- A click on the question band's buttons (the Character window's click path reaches it
-- through ZeD.JournalReaders.onClick); true when it took the click.
function ZeD.JournalTab.onAskClick(win, x, y)
    local r = win and win._journalAsk and win._journalAskRects
    if not r then return false end
    local function inside(b) return b and x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h end
    if inside(r.verb) then ZeD.JournalTab.confirmDelete(win); return true end
    if inside(r.cancel) then ZeD.JournalTab.cancelDelete(win); return true end
    return inside(r.band)   -- (the band takes the click: nothing under it)
end

--- The controller's stops while a question is up: Cancel (first, where the focus lands)
-- and Delete. The window's builder returns these alone while win._journalAsk is set.
function ZeD.JournalTab.askFocusables(win)
    local r = win and win._journalAsk and win._journalAskRects
    if not r then return {} end
    local out = {}
    if r.cancel then
        out[#out + 1] = { x = r.cancel.x, y = r.cancel.y, w = r.cancel.w, h = r.cancel.h, id = "journal:ask:cancel", land = true,
            onFocus = function() end,
            onActivate = function(w) ZeD.JournalTab.cancelDelete(w) end,
            onCancel = function(w) ZeD.JournalTab.cancelDelete(w) end }
    end
    if r.verb then
        out[#out + 1] = { x = r.verb.x, y = r.verb.y, w = r.verb.w, h = r.verb.h, id = "journal:ask:verb",
            onFocus = function() end,
            onActivate = function(w) ZeD.JournalTab.confirmDelete(w) end,
            onCancel = function(w) ZeD.JournalTab.cancelDelete(w) end }
    end
    return out
end

-- ============================================================================
-- RECIPE DETAIL — helpers for ingredient checking (matches CraftingTab pattern)
-- ============================================================================


-- Detail (ingredients + skills) for the selected recipe. CraftingCore.gatherDetail
-- does the work; the journal is read-only, so batch quantity stays zero.
local function _gatherJRecipeDetail(rd, playerObj, win)
    local CC = ZeD.CraftingCore
    CC.gatherDetail(rd, playerObj, win, "jrecipe")
    rd.maxBatchQty = 0  -- readOnly, no batch
end

-- ============================================================================
-- RENDERER — RECIPES SUB-TAB (CraftingCore layout, read-only)
-- ============================================================================

-- Config table for journal recipe viewer (read-only — no craft/build/pin)
local _jrecipeConfig = {
    prefix      = "jrecipe",
    pinKey      = nil,
    countKey    = nil,
    buildLabel  = nil,
    readOnly    = true,
    startAction = nil,
    -- (KISS #40) the band's key: the picked recipe opened in the Craft or Build tab, by RecipeIndex.open
    openLabel   = function(rd)
        local e = rd and rd.entry
        if not (e and e.recipe) then return nil end
        return ZeD.tr(e.source == "build" and "UI_ZeD_Craft_OpenInBuild" or "UI_ZeD_Craft_OpenInCraft")
    end,
    openAction  = function(win, state, rd)
        local RI, e = ZeD.RecipeIndex, rd and rd.entry
        if not (RI and e and e.recipe) then return end
        RI.open(win._playerObj, RI.rec(e.recipe, e.source == "build" and "build" or "craft"))
    end,
}

-- Which known recipes can be made from what is in reach (Journal is read-only: no per-frame answer needed). A round
-- starts every 5 s and goes through the list a batch a frame (CC.backgroundIngredientScan). True as a round that
-- changed an answer ends, so the list is sorted again once a round at most. What is in reach is gathered again for a
-- round when its containers changed, and every sixth round for what their counts and weights do not show.
-- (Dec 22 2026, QA's hunt c11-B1: one batch every 5 s took minutes to come round, on what was in reach at the first.)
local JSCAN_MS = 5000
local function scanRecipes(win, data)
    local CC = ZeD.CraftingCore
    local s = win._jrecipeScan
    if not s then s = { rounds = 0 }; win._jrecipeScan = s end
    if not s.left then
        if not CC.due(win, "_jrecipeScanAt", JSCAN_MS) then return false end
        local list = CC.countContainers(win._playerObj, "jrecipe")
        local n, w = 0, 0
        for i = 0, list:size() - 1 do
            local c = list:get(i)
            n, w = n + c:getItems():size(), w + c:getContentsWeight()
        end
        if s.size ~= list:size() or s.n ~= n or s.w ~= w or s.rounds % 6 == 0 then
            win._jrecipeContainers, win._jrecipeTypeCache = list, nil
        end
        s.size, s.n, s.w, s.rounds, s.left = list:size(), n, w, s.rounds + 1, #data.recipes
    end
    CC.backgroundIngredientScan(data, win, "jrecipe")
    s.left = s.left - 15   -- (its batch)
    if s.left > 0 then return false end
    s.left = nil
    local turned = false
    for _, rd in ipairs(data.recipes) do
        if rd.said ~= rd.status then rd.said, turned = rd.status, true end
    end
    return turned
end

local function getJRecipeState(win)
    if not win._jrecipeState then
        win._jrecipeState = ZeD.CraftingCore.createState()
        win._jrecipeState.showAll = true  -- journal shows all recipes by default
    end
    return win._jrecipeState
end

local function renderRecipes(panel, win, x, y, w, h)
    local CC = ZeD.CraftingCore
    local state = getJRecipeState(win)

    -- Gather combined craft+build data in CC format
    local data = ZeD.JournalTab.gatherRecipeData(win._playerObj, win)
    -- (the list filtered again when its recipes changed: the first rows, the whole list, one learned since)
    local listId = data.listId or (#data.recipes > 0 and "part") or "none"
    if win._jrecipeListId ~= listId then win._jrecipeListId = listId; state.filterDirty = true end

    if data.rowsTurned then data.rowsTurned = nil; state.filterDirty = true end   -- (one learned since)
    if data.listId and scanRecipes(win, data) then state.filterDirty = true end

    -- Gather detail for selected recipe
    local selRd = state.selected and data.byName and data.byName[state.selected]
    if selRd then _gatherJRecipeDetail(selRd, win._playerObj, win) end

    -- Delegate to CraftingCore (readOnly config suppresses action strip, pins, stars)
    CC.render(panel, win, x, y, w, h, state, _jrecipeConfig, data)
end

--- Click handler for journal recipes sub-tab
function ZeD.JournalTab.onRecipeClick(win, x, y)
    local state = getJRecipeState(win)
    return ZeD.CraftingCore.onClick(state, _jrecipeConfig, win, x, y, win._playerObj)
end

--- Mouse wheel handler for journal recipes sub-tab
function ZeD.JournalTab.onRecipeMouseWheel(win, del, x, y)
    local T = ZeD.T
    local state = getJRecipeState(win)
    return ZeD.CraftingCore.onMouseWheel(state, del, x, y, 0, T.px(ZeD.CraftingCore.DRAWER_W))
end

-- ============================================================================
-- THE HEADER — two rows (punch list 175, C1 and C4): the tab's title with the
-- page's search at its right, then the pages as a tab strip (ZeD.SubTabs, the
-- library's tab, as Animals picks Ranch or Butcher). A tab's press (or A on it)
-- opens its page.
-- ============================================================================

local _pageItems = {}   -- the strip's tabs this frame { label, help, page }: reused, labels refreshed

-- the pages the strip offers (Loadouts only while Loadouts and outfits is on); returns them and the open one's place
local function pageItems(cur)
    local n, at = 0, 1
    for i, tab in ipairs(SUB_TABS) do
        if subTabShown(tab) then
            n = n + 1
            local m = _pageItems[n] or {}
            _pageItems[n] = m
            m.page, m.label, m.help = i, ZeD.tr(tab.key), ZeD.tr("UI_ZeD_Reader_HelpPage")
            if i == cur then at = n end
        end
    end
    for i = #_pageItems, n + 1, -1 do _pageItems[i] = nil end
    return _pageItems, at
end
ZeD.JournalTab._pageItems = pageItems

-- the controller's cues on: the pointer's hover washes stay off
local function cuesOn()
    local F = ZeD.Input and ZeD.Input.Focus
    return F and F.cuesVisible and F.cuesVisible() or false
end

-- A page's own list open (Recipes: Category, Sort, Show; Papers: Show; an add-on's page:
-- its listOpen): its rows alone are the controller's stops.
function ZeD.JournalTab.pageListOpen(win)
    local sub = win and win._journalSubTab or 1
    if sub == 4 then
        -- (as CraftingCore's builder: a list once it has drawn its rows)
        local s = win._jrecipeState
        return s and ((s.catDropdownOpen and s._ddGeo) or (s.sortMenuOpen and s._sortMenuZones)
            or (s.showMenuOpen and s._showMenuZones)) and true or false
    elseif sub == 3 then
        return ZeD.JournalReaders.listOpen(win)
    elseif sub == 1 then
        return ZeD.KillFold ~= nil and ZeD.KillFold.listOpen(win)
    elseif sub > OWN_PAGES then
        return pageCall(win, "listOpen") and true or false
    end
    return false
end

-- shut every page's own list (the Page list opening over them)
local function shutPageLists(win)
    local s = win._jrecipeState
    if s then s.catDropdownOpen, s.sortMenuOpen, s.showMenuOpen = false, false, false end
    ZeD.JournalReaders.shutList(win)
    if ZeD.KillFold then ZeD.KillFold.shutList(win) end
    -- (every add-on page's own list, not only the open page's)
    for _, def in ipairs(ZeD.JournalTab._pages.list) do
        if def.shutList then ZeD.API.call("journal page " .. def.id .. " shutList", def.shutList, win) end
    end
end

-- The page picked is kept for the session, per player (QA J1, the director's call, Nov 27 2026): the
-- Character window is made again on each open, so the page lives here and the new window starts on it
-- (ZeD_CharacterWindow.toggle asks keptPage). A page gone since (an add-on's switched off) falls back to
-- the log in render.
ZeD.JournalTab._kept = ZeD.JournalTab._kept or {}
function ZeD.JournalTab.keptPage(playerNum)
    local idx = (ZeD.JournalTab._kept or {})[playerNum or 0]
    if idx and SUB_TABS[idx] then return idx end
    return 1
end

--- Open a page of the Journal (1 Journal, 2 Notebooks, 3 Papers, 4 Recipes, 5 on an add-on's):
-- the search fields clear, so a stale filter does not follow to another page.
function ZeD.JournalTab.setPage(win, idx)
    if not (win and SUB_TABS[idx]) or win._journalSubTab == idx then return end
    win._journalSubTab = idx
    ZeD.JournalTab._kept = ZeD.JournalTab._kept or {}
    ZeD.JournalTab._kept[win.playerNum or 0] = idx
    if win._journalSearch then win._journalSearch:clear() end
    if win._jrecipeSearch then win._jrecipeSearch:clear() end
    if win._flyerSearch   then win._flyerSearch:clear() end
    win._journalSearchText = ""
    win._flyerSearchText   = ""
    if win._jrecipeState then
        win._jrecipeState.search = ""
        win._jrecipeState.filterDirty = true
    end
end

--- Open the Journal page with this id (ZeD's or an add-on's) on win, or on player number pn's
--- Character window (the window must be open on the Journal tab to show it: ZeD_CharacterWindow.openTab).
--- True when the page is there to open.
function ZeD.JournalTab.openPage(winOrPn, pageId)
    local win = winOrPn
    if type(winOrPn) == "number" then
        win = ZeD_CharacterWindow and ZeD_CharacterWindow.getWindow and ZeD_CharacterWindow.getWindow(winOrPn)
    end
    local idx = ZeD.JournalTab.pageIndex(pageId)
    if not (win and idx) then return false end
    ZeD.JournalTab.setPage(win, idx)
    return true
end

-- The open add-on page's parts the Character window asks for (each nil / false / {} with none open)
--- The open add-on page's scroll (the wheel's), or nil.
function ZeD.JournalTab.pageScroll(win) return pageCall(win, "scroll") end
--- The open add-on page's controller stops and whether they hold the pad alone (modal).
function ZeD.JournalTab.pageFocusables(win)
    if not addPageAt(win and win._journalSubTab) then return {}, false end
    local els = pageCall(win, "focusables")
    if type(els) ~= "table" then els = {} end
    return els, pageCall(win, "modal") and true or false
end
--- A press on the open add-on page; true when taken.
function ZeD.JournalTab.pageClick(win, x, y) return pageCall(win, "onClick", x, y) and true or false end
function ZeD.JournalTab.pageRightClick(win, x, y) return pageCall(win, "onRightClick", x, y) and true or false end
--- What moves the open add-on page's stops (nil with none open).
function ZeD.JournalTab.pageScrollKey(win)
    if not addPageAt(win and win._journalSubTab) then return nil end
    return tostring(pageCall(win, "scrollKey") or "")
end
--- Every add-on page shows or hides its own children (shown: the Journal tab is up on that page).
function ZeD.JournalTab.syncPageChildren(win, journalShown)
    local cur = win and win._journalSubTab or 1
    for i = OWN_PAGES + 1, #SUB_TABS do
        local def = SUB_TABS[i].def
        if def and def.syncChildren then
            ZeD.API.call("journal page " .. def.id .. " syncChildren", def.syncChildren, win, journalShown and cur == i)
        end
    end
end

-- The page's search field at (x, y, w, h); a page whose list has no search right now
-- (a paper's quick look) shows the box greyed.
local function placeSearch(panel, win, page, x, y, w, h)
    local f = nil
    -- the controller's stop on the page's search (punch list 252; JT.headerFocusables): stamped
    -- here for the Journal, Notebooks, Papers and Loadouts pages (Recipes' is CraftingCore's)
    local fz = win._journalFindZone or {}
    win._journalFindZone = fz
    fz.x, fz.y, fz.w, fz.h, fz.field = x, y, w, h, nil
    local pdef = page > OWN_PAGES and addPageAt(page) or nil
    if pdef and pdef.searchField then fz.field = pageCall(win, "searchField") end
    if page == 1 then f = win._journalSearch
    elseif page == 2 or page == 3 then
        if ZeD.JournalReaders.searchVisible(win, page) then
            f = win._flyerSearch
            if f then f.placeholder = ZeD.JournalReaders.searchHint(page) end
        end
    elseif page == 4 then
        ZeD.CraftingCore.placeSearch(win, _jrecipeConfig, getJRecipeState(win), x, y, w, h)
        return
    elseif page > OWN_PAGES then
        -- an add-on's page places its own search box (none: the header's place stays empty)
        if pdef and pdef.placeSearch then pageCall(win, "placeSearch", x, y, w, h) end
        local mf = fz.field and focusOf(win, "journal:__find")
        if mf and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, x, y, w, h, mf) end
        return
    end
    if f then
        if f:getX() ~= x or f:getY() ~= y then f:setX(x); f:setY(y) end
        if f:getWidth() ~= w or f:getHeight() ~= h then f:setWidth(w); f:setHeight(h) end
        fz.field = f
        local mf = focusOf(win, "journal:__find")
        if mf and ZeD.Focus and ZeD.Focus.mark then ZeD.Focus.mark(panel, x, y, w, h, mf) end
        return
    end
    -- greyed: the frame and the page's search words, dim
    local T, A = ZeD.T, ZeD.Atoms
    local da = T.disabledAlpha
    A.frame(panel, x, y, w, h, T.borderS, da)
    local font = T.fontF2
    local tc = T.textDim
    local s = truncText(ZeD.JournalReaders.searchHint(page), font, math.max(0, w - T.sp.inputPadX * 2))
    panel:drawText(s, x + T.sp.inputPadX, y + math.floor((h - ZeD.TM:getFontHeight(font)) / 2), tc.r, tc.g, tc.b, (tc.a or 1) * da, font)
end

-- the strip's opts (ZeD.SubTabs.draw); the mark goes on the tab the controller is on
local _stripWin = { win = nil }
local _stripOpts = { focusOf = function(i)
    local m = _pageItems[i]
    return m and focusOf(_stripWin.win, "jtab:" .. tostring(m.page)) or nil
end }

-- The header (the title and the search, then the pages' strip); returns its height.
local function drawHeader(panel, win, x, y, w)
    local T, A, M = ZeD.T, ZeD.Atoms, ZeD.Molecules
    local headerH = M.getTabHeaderH()
    local pad, gap = T.px(6), T.px(6)
    local ih = T.inputH
    local rowY = y + math.floor((headerH - ih) / 2)
    local cur = win._journalSubTab or 1
    -- row 1: the page's search across it (QA's visual noise audit 3, Nov 20 2026: the word "Journal" stood here under
    -- the title bar's "+ Journal" and over the first page's tab, also "Journal" then, now "Log"; the search has the row)
    M.drawTabHeader(panel, x, y, w, "", false, false, true)
    local sx = x + M.getTabPad()
    placeSearch(panel, win, cur, sx, rowY, x + w - pad - sx, ih)
    -- row 2: the pages, clear of row 1's line
    local tabsY = headerH + T.px(6)
    local items, at = pageItems(cur)
    _stripWin.win = win
    local F = ZeD.Input and ZeD.Input.Focus
    local fe = F and F.liveElement and F.liveElement(win)
    local fid = fe and fe.id
    local fpage = fid and tonumber(string.match(fid, "^jtab:(%d+)$") or "") or nil
    _stripOpts.focus = nil
    if fpage then
        for i, m in ipairs(items) do if m.page == fpage then _stripOpts.focus = i end end
    end
    _stripOpts.noHover, _stripOpts.win = cuesOn(), win
    local stripH, zones = ZeD.SubTabs.draw(panel, x, y + tabsY, w, items, at, _stripOpts)
    for _, z in ipairs(zones) do z.page = items[z.idx].page end
    win._journalTabZones = zones
    local hr = win._journalHeaderRect or {}
    win._journalHeaderRect = hr
    hr.x, hr.y, hr.w, hr.h = x, y, w, tabsY + stripH
    return tabsY + stripH
end

local function inside(r, x, y) return r and x >= r.x and x < r.x + r.w and y >= r.y and y < r.y + r.h end

-- ============================================================================
-- THE TAGS' CLICKS AND CONTROLLER STOPS (the Journal page)
-- ============================================================================

--- A click on the Journal page's log: a pick ticks or unticks, a tag on an entry puts its word
--- in the search. Only inside the log's view, and not while the delete question is up. True
--- when it took the click.
function ZeD.JournalTab.onBodyClick(win, x, y)
    if not win or (win._journalSubTab or 1) ~= 1 or win._journalAsk then return false end
    if not inside(win._journalView, x, y) then return false end
    for _, z in ipairs(win._journalPickZones or _noTags) do
        if inside(z, x, y) then ZeD.JournalTab.togglePick(win, z.k); return true end
    end
    for _, z in ipairs(win._journalTagZones or _noTags) do
        if inside(z, x, y) then ZeD.JournalTab.searchTag(win, z.k); return true end
    end
    return false
end

--- Whether a stop on the log lies within a view's height of the view (the rest are left out of
--- the controller's stops, and an entry's tags out of it are neither drawn nor stamped, so a
--- long log does not make hundreds a frame; the scroll-follow brings the next ones in).
function ZeD.JournalTab.inPadReach(win, z)
    local v = win and win._journalView
    if not (v and z) then return true end
    return z.y + z.h > v.y - v.h and z.y < v.y + v.h * 2
end

-- the pad's words and acts on the tag stops (one set of functions, shared by every stop)
local function pickPromptA(w, el)
    return ZeD.tr(ZeD.JournalTab.isPicked(w, el.tagKey) and "UI_ZeD_Journal_TagUntick" or "UI_ZeD_Journal_TagTick")
end
local function pickActivate(w, el) ZeD.JournalTab.togglePick(w, el.tagKey) end
local function tagActivate(w, el) ZeD.JournalTab.searchTag(w, el.tagKey) end
local function noFocus() end
local _helpPrompt = {}   -- [tag key] = { help line }, the help band's words beside the prompts

local function helpPrompt(t)
    local p = _helpPrompt[t.k]
    local s = ZeD.tr(t.help)
    if not p or p[1] ~= s then p = { s }; _helpPrompt[t.k] = p end
    return p
end

-- (QA J40, Nov 27 2026: Down from an entry's tag went to Save, past the next entry: an entry with no
-- tags has only its cross, which sits right of where the tags end, so nothing in its row lined up
-- under the tag and Save in the band did. Up and Down from a tag now go to the next row's nearest
-- stop, its tag or its cross, when that row comes before what the plain pick would take.)
-- (QA J41, Nov 27 2026: on a log of 80 entries Down from the first cross went del:1, del:2, then
-- Save. The rows past the view's foot are stops, but Save in the band sits nearer than the next of
-- them, so the plain pick left the log at its last row on show. A cross and a month head now step
-- as a tag does, and a pick that leaves the log (Save below, the header above) gives way to the log's
-- own stop that way while there is one; the scroll-follow then brings it into view.)
local ROW_KINDS = { tag = true, delete = true }
local FROM_KINDS = { tag = true, delete = true, group = true }
-- the stops that scroll with the log (the rest, the header and Save in the band, stay put)
local LOG_KINDS = { tag = true, delete = true, group = true, tagPick = true, into = true, write = true, kills = true }
local function midY(e) return e.y + (e.h or 0) * 0.5 end
local function midX(e) return e.x + (e.w or 0) * 0.5 end

--- Where Up or Down from an entry's tag or cross, or a month head, goes when the plain pick would
--- skip a log row or leave the log: the next row's stop nearest across (a tag or the cross), the
--- log's own nearest stop that way when it comes first (a month head), or nil to leave it to the plain pick.
function ZeD.JournalTab.rowStep(elements, from, dir)
    if not (elements and from and FROM_KINDS[from.journalKind]) then return nil end
    if dir ~= "up" and dir ~= "down" then return nil end
    local sgn = (dir == "down") and 1 or -1
    local fy, fx = midY(from), midX(from)
    -- the next row that way: the nearest row stop past this one
    local rowD = nil
    for i = 1, #elements do
        local e = elements[i]
        if e ~= from and ROW_KINDS[e.journalKind] and type(e.y) == "number" then
            local d = (midY(e) - fy) * sgn
            if d > 0.5 and (not rowD or d < rowD) then rowD = d end
        end
    end
    local best, bestX = nil, nil
    if rowD then
        for i = 1, #elements do
            local e = elements[i]
            if e ~= from and ROW_KINDS[e.journalKind] and type(e.y) == "number" and math.abs((midY(e) - fy) * sgn - rowD) < 1 then
                local dx = math.abs(midX(e) - fx)
                if not bestX or dx < bestX then best, bestX = e, dx end
            end
        end
    end
    -- what the plain pick takes (lined up first, then any that way), and the same pick among the log's stops
    local SN = ZeD.SpatialNav
    if not (SN and SN.cost) then return best end
    local pick, pTier, pCost = nil, nil, nil
    local lpick, lTier, lCost = nil, nil, nil
    for i = 1, #elements do
        local e = elements[i]
        if e ~= from and type(e.y) == "number" then
            local tier, c = SN.cost(from, e, dir)
            if tier then
                if pTier == nil or tier < pTier or (tier == pTier and c < pCost) then pick, pTier, pCost = e, tier, c end
                if LOG_KINDS[e.journalKind] and (lTier == nil or tier < lTier or (tier == lTier and c < lCost)) then
                    lpick, lTier, lCost = e, tier, c
                end
            end
        end
    end
    -- a pick in the log no further than the next row (that row itself, or a month head before it): left to it
    if pick and LOG_KINDS[pick.journalKind] then
        if not best or (midY(pick) - fy) * sgn <= rowD + 0.5 then return nil end
        return best
    end
    -- the pick leaves the log while some of it lies that way, out of view: the log's own stop first
    if lpick and (not best or (midY(lpick) - fy) * sgn <= rowD + 0.5) then return lpick end
    return best
end

-- a log row's stop's Up and Down, a tag's, a cross's or a month head's (the Focus manager's
-- onDpadDir: false hands the move to its plain pick)
local function tagDpad(w, el, dir)
    if dir ~= "up" and dir ~= "down" then return false end
    local F = ZeD.Input and ZeD.Input.Focus
    if not (F and F.focusWhere and w and w._focusRing) then return false end
    for _, z in ipairs(w._focusRing) do
        local els = z.elements
        if els then
            local mine = nil
            for i = 1, #els do if els[i] == el or (els[i].id == el.id) then mine = els[i]; break end end
            if mine then
                local to = ZeD.JournalTab.rowStep(els, mine, dir)
                if not to then return false end
                local id = to.id
                if not F.focusWhere(w, z.zone, function(e) return e.id == id end) then return false end
                pcall(function() ZeD.uiSound("UISelectListItem") end)
                return true
            end
        end
    end
    return false
end
-- (the Character window's crosses and month heads share it: one function for every stop, QA J41, Nov 27 2026)
ZeD.JournalTab.rowDpad = tagDpad

--- The controller's stops for the tags: the eight picks (left and right walk them, A ticks or
--- unticks), then each tag on an entry near the view (A puts its word in the search). The help
--- band names the tag and what it is for beside the prompts.
function ZeD.JournalTab.tagFocusables(win)
    local out = {}
    if not win then return out end
    for _, z in ipairs(win._journalPickZones or _noTags) do
        local t = TAG_BY[z.k]
        out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = z.id, journalKind = "tagPick", tagKey = z.k,
            onFocus = noFocus, onActivate = pickActivate, promptA = pickPromptA, extraPrompts = helpPrompt(t) }
    end
    for _, z in ipairs(win._journalTagZones or _noTags) do
        if ZeD.JournalTab.inPadReach(win, z) then
            local t = TAG_BY[z.k]
            out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = z.id, journalKind = "tag", tagKey = z.k,
                entryIdx = z.entryIdx, onFocus = noFocus, onActivate = tagActivate, onDpadDir = tagDpad,
                promptA = ZeD.tr("UI_ZeD_Journal_TagShow", ZeD.tr(t.key)), extraPrompts = helpPrompt(t) }
        end
    end
    return out
end

-- X on any of the Journal page's stops: the search clears (its prompt only while there is one)
local function padClear(w) if (w._journalSearchText or "") ~= "" then ZeD.JournalTab.setSearch(w, "") end end
local function padClearPrompt(w) return (w._journalSearchText or "") ~= "" and ZeD.tr("UI_ZeD_Inv_FilterClear") or false end

--- Give the Journal page's stops X to clear the search (those with no X of their own).
function ZeD.JournalTab.withClear(elements)
    for _, el in ipairs(elements) do
        if not el.onContextMenu then el.onContextMenu, el.promptX = padClear, padClearPrompt end
    end
    return elements
end

--- What moves the Journal page's stops besides its scroll (the kills folded or shown, an entry
--- saved or deleted, the search, the picks wrapping): the Character window rebuilds them when it changes.
function ZeD.JournalTab.padKey(win)
    local pz, tz, gz = win._journalPickZones, win._journalTagZones, win._journalGroupZones
    return tostring(pz and pz[1] and pz[1].y) .. ":" .. tostring(pz and pz[#pz] and pz[#pz].y) .. ":" .. tostring(tz and #tz)
        .. ":" .. tostring(gz and gz[1] and gz[1].y) .. ":" .. tostring(win._journalSearchText)
        -- (the Into picker comes and goes with a carried notebook, and its width with the notebook's name)
        .. ":" .. tostring(win._journalIntoZone and win._journalIntoZone.w)
end

--- A click on the header: a tab opens its page; the rest of the header takes its clicks too (nothing
-- under it), and so does the Journal page's band: its question's answers, else nothing (Save is the
-- window's own button; the log's rows scrolled out of view lie under the band).
-- True when it took the click.
function ZeD.JournalTab.onHeaderClick(win, x, y)
    if not win then return false end
    -- a page's own list open (it may hang over the header): the page takes the click
    local s = win._jrecipeState
    local sub = win._journalSubTab or 1
    if (sub == 4 and s and (s.catDropdownOpen or s.sortMenuOpen or s.showMenuOpen))
       or (sub ~= 4 and ZeD.JournalTab.pageListOpen(win)) then
        return false
    end
    for _, z in ipairs(win._journalTabZones or {}) do
        if inside(z, x, y) then
            ZeD.JournalTab.setPage(win, z.page)
            return true
        end
    end
    if inside(win._journalHeaderRect, x, y) then return true end
    if (win._journalSubTab or 1) == 1 and inside(win._journalBandRect, x, y) then
        ZeD.JournalTab.onAskClick(win, x, y)
        return true
    end
    return false
end

-- a tab's stop: A opens its page
local function tabActivate(w, el) ZeD.JournalTab.setPage(w, el.page) end
local function tabFocus() end

-- the page's search stop: A opens the pad keyboard on it (punch list 252); the keyboard's RT or B
-- gives the pad back to the box
local function findActivate(w, el)
    local z = w._journalFindZone
    local KB = ZeD.Keyboard
    if not (z and z.field and KB and KB.edit) then return end
    local pn = (w._playerObj and w._playerObj:getPlayerNum()) or w.playerNum or 0
    KB.edit(z.field, pn)
end

--- The header's controller stops: the page's search (right of the title; not on Recipes, whose
--- search is CraftingCore's stop) and the pages' tabs ("jtab:<page>", left to right).
function ZeD.JournalTab.headerFocusables(win)
    local out = {}
    if not win then return out end
    for _, z in ipairs(win._journalTabZones or {}) do
        out[#out + 1] = { x = z.x, y = z.y, w = z.w, h = z.h, id = "jtab:" .. tostring(z.page),
            journalKind = "pageTab", page = z.page, onFocus = tabFocus, onActivate = tabActivate }
    end
    -- (after the tabs, so landing on the tab still puts the hand on a page tab, not the search)
    local fz = win._journalFindZone
    if fz and fz.field and fz.field:isVisible() and (win._journalSubTab or 1) ~= 4 then
        out[#out + 1] = { x = fz.x, y = fz.y, w = fz.w, h = fz.h, id = "journal:__find", journalKind = "find",
            promptA = ZeD.tr("UI_ZeD_Inv_PromptType"), onFocus = tabFocus, onActivate = findActivate }
    end
    return out
end

--- Shut every page's own list. The window calls it when the tab is left, its drawer
-- folds or an item card opens over it.
function ZeD.JournalTab.shutLists(win)
    if not win then return end
    shutPageLists(win)
end

--- Any of the Journal's pop-up lists open (a page's own).
function ZeD.JournalTab.listsOpen(win)
    if not win then return false end
    local s = win._jrecipeState
    if s and (s.catDropdownOpen or s.sortMenuOpen or s.showMenuOpen) then return true end
    local sub = win._journalSubTab or 1
    return (sub == 1 or sub == 3 or sub > OWN_PAGES) and ZeD.JournalTab.pageListOpen(win) or false
end

--- The Page list open: never now (the pages are a tab strip, punch list 175 C4); kept for the window's builder.
function ZeD.JournalTab.pageMenuOpen(win)
    return false
end
-- ============================================================================
-- MAIN RENDERER — the header strip, then the open page
-- ============================================================================

function ZeD.JournalTab.render(panel, win, x, y, w, h)
    -- Initialize the page if needed
    if not (win._journalSubTab and SUB_TABS[win._journalSubTab]) then
        win._journalSubTab = 1
    end
    -- a page switched off while it was open (an add-on's visible() false): back to the log
    if not subTabShown(SUB_TABS[win._journalSubTab]) then
        win._journalSubTab = 1
    end
    -- a delete question belongs to the log: it goes when the player leaves it
    if win._journalSubTab ~= 1 then win._journalAsk = nil; win._journalAskRects = nil end

    -- the Papers / Notebooks / Into hit zones start empty each frame
    ZeD.JournalReaders.beginFrame(win)
    if win._journalSubTab ~= 1 then win._journalBandRect = nil end

    -- The header (the title and the search, the pages' strip); the page under it, its band at its foot
    local headerH = drawHeader(panel, win, x, y, w)
    local contentY = y + headerH
    local contentH = h - headerH

    -- Route to the open page (1 Journal, 2 Notebooks, 3 Papers, 4 Recipes, 5 on an add-on's)
    local activeIdx = win._journalSubTab
    -- (the Recipes page's list made ready a little at a time while another page is up)
    if activeIdx ~= 4 and not win._jrecipeReady and win._playerObj then
        local ok, done = pcall(recipesAhead, win._playerObj, win, getTimestampMs() + JAHEAD_MS)
        win._jrecipeReady = not ok or done
    end
    if activeIdx == 1 then
        renderJournal(panel, win, x, contentY, w, contentH)
    elseif activeIdx == 2 then
        ZeD.JournalReaders.renderNotebooks(panel, win, x, contentY, w, contentH)
    elseif activeIdx == 3 then
        ZeD.JournalReaders.renderPapers(panel, win, x, contentY, w, contentH)
    elseif activeIdx == 4 then
        renderRecipes(panel, win, x, contentY, w, contentH)
    elseif activeIdx > OWN_PAGES then
        local def = addPageAt(activeIdx)
        if def and def.render then ZeD.API.call("journal page " .. def.id .. " render", def.render, panel, win, x, contentY, w, contentH) end
    end

end

-- ============================================================================
-- REGISTRATION
-- ============================================================================

function ZeD.JournalTab.register(dispatchTable)
    dispatchTable["journal"] = ZeD.JournalTab.render
end
