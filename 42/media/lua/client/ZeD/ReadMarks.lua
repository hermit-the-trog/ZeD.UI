-- ZeD-UI/42/media/lua/client/ZeD/ReadMarks.lua
-- ============================================================================
-- READ MARKS in the item lists — client; a helper, no component of its own
-- (InventoryRenderer and ItemFactsPanel ask it for statuses and marks).
--
-- The game remembers what the character has read: the pages read in each skill book, the maps, fliers and
-- brochures, the titled books, the tapes and discs, the recipes known. This reads those records (the same
-- calls as the game's own tick in ISInventoryPane:isLiteratureRead, and the ones Has Been Read makes) and
-- gives each readable item a status the lists draw:
--   * list view: a square mark and a word in the COND column (books have no condition, so it is empty for
--     them); where the column is hidden, the mark alone at the end of the name;
--   * grid view: the mark in the cell's free corner (bottom left);
--   * a "Next level" tag on a skill book that suits the character's next level (in the grid, and in a list too narrow
--     for the words, a small arrow);
--   * a hover card (the library's detail card) in the game's own words, but "Unread" (no period) for an unread one,
--     the one word for that state everywhere (punch list 175a, A2).
-- Shape carries the meaning, colour backs it up: the 6u status square, hollow for unread, its left half filled
-- for part read (or some recipes known), full for read; the accent for unread and part read, the green "good"
-- colour for read. A skill book below the character's level counts as read (the game teaches nothing more
-- from it). "Dim read items" in ZeD setup (off by default) fades the read ones.
-- One thing to know: statuses are cached for a second (R.state), so a page
-- just read can take up to a second to show in the list.
-- ============================================================================

require "ZeD/Tr"
require "ZeD/Tokens"

ZeD = ZeD or {}
ZeD.ReadMarks = ZeD.ReadMarks or {}
local R = ZeD.ReadMarks

ZeD.trDefaults({
    UI_ZeD_Read_Unread = "Unread", UI_ZeD_Read_Read = "Read", UI_ZeD_Read_Known = "Known",
    UI_ZeD_Read_Watched = "Watched", UI_ZeD_Read_NotWatched = "Not watched",
    UI_ZeD_Read_Heard = "Heard", UI_ZeD_Read_NotHeard = "Not heard",
    UI_ZeD_Read_Pages = "%1 of %2", UI_ZeD_Read_SomeKnown = "%1 of %2 known",
    UI_ZeD_Read_NextLevel = "Next level", UI_ZeD_Read_NextFor = "Good for your next level: %1",
    UI_ZeD_Read_PastLevels = "Your %1 is %2, past this book's levels (%3 to %4)",
    UI_ZeD_Read_ForLevels = "for %1 %2 to %3 (you have %4)",
    UI_ZeD_Read_KnownList = "Known: %1", UI_ZeD_Read_NotKnownList = "Not known: %1",
    UI_ZeD_Read_NotWatchedYet = "Not watched yet.", UI_ZeD_Read_NotHeardYet = "Not heard yet.",
    UI_ZeD_Read_AlreadyHeard = "Already heard.",
})

local CACHE_MS = 1000     -- a list asks for every visible row each frame: the records are read again once a second

-- o:m(...), or nil. The game's Java side can throw; pcall turns a crash into a nil we can test.
local function call(o, m, ...)
    if o == nil then return nil end
    local f = o[m]
    if not f then return nil end
    local ok, r = pcall(f, o, ...)
    if ok then return r end
    return nil
end

-- ----------------------------------------------------------------------------
-- The status
-- ----------------------------------------------------------------------------
local function recipeName(name)
    if getRecipeDisplayName then
        local ok, s = pcall(getRecipeDisplayName, name)
        if ok and s and s ~= "" then return s end
    end
    return tostring(name)
end

local function perkName(perk)
    local pk = perk and PerkFactory and PerkFactory.getPerk(perk)
    return pk and tostring(pk:getName()) or ""
end

--- How far the character has read this book, in pages (This Is Me keeps its own books under a key each, not the type).
function R.pagesRead(p, item)
    local md = call(item, "hasModData") and call(item, "getModData") or nil
    return p:getAlreadyReadPages(md and md.timUnique or item:getFullType()) or 0
end

-- a skill book's status, or nil when it is not one
local function skillBook(p, item, s)
    local skill = call(item, "getSkillTrained")
    local sb = skill and SkillBook and SkillBook[skill]
    if not (sb and sb.perk) then return nil end
    local lvl = p:getPerkLevel(sb.perk)
    local lo, hi = call(item, "getLvlSkillTrained") or 0, call(item, "getMaxLevelTrained") or 0
    local pname = perkName(sb.perk)
    local pages = call(item, "getNumberOfPages") or 0
    local done = (pages > 0) and R.pagesRead(p, item) or 0
    local pagesLine = getText("IGUI_Pages") .. " " .. ZeD.tr("UI_ZeD_Read_Pages", done, pages)
    if hi < lvl + 1 then
        -- past the book's levels: read, as the game (and its tick) has it
        s.st, s.word = "r", ZeD.tr("UI_ZeD_Read_Read")
        s.lines = { getText("Tooltip_literature_HasBeenRead"), ZeD.tr("UI_ZeD_Read_PastLevels", pname, lvl, lo, hi) }
        return s
    end
    if pages > 0 and done >= pages then
        s.st, s.word = "r", ZeD.tr("UI_ZeD_Read_Read")
        s.lines = { getText("Tooltip_literature_HasBeenRead"), pagesLine }
    elseif done > 0 then
        s.st, s.word = "p", ZeD.tr("UI_ZeD_Read_Pages", done, pages)
        s.short = tostring(math.floor(done * 100 / pages)) .. "%"   -- (the short word, for a narrow COND column)
        s.lines = { pagesLine }
    else
        s.st, s.word = "u", ZeD.tr("UI_ZeD_Read_Unread")
        s.lines = { ZeD.tr("UI_ZeD_Read_Unread"), pagesLine }
    end
    if s.st ~= "r" and lo <= lvl + 1 and lvl + 1 <= hi then
        s.next = pname .. " " .. tostring(lvl + 1)
    elseif s.st ~= "r" then
        s.lines[#s.lines] = s.lines[#s.lines] .. " | " .. ZeD.tr("UI_ZeD_Read_ForLevels", pname, lo, hi, lvl)
    end
    return s
end

-- a recipe magazine's status (the recipes it teaches against the ones known), or nil
local function recipeBook(p, item, s)
    local list = call(item, "getLearnedRecipes")
    local n = list and list:size() or 0
    if n == 0 then return nil end
    local known = p:getKnownRecipes()
    local yes, no = {}, {}
    for i = 0, n - 1 do
        local r = list:get(i)
        if known:contains(r) then yes[#yes + 1] = recipeName(r) else no[#no + 1] = recipeName(r) end
    end
    if #no == 0 then
        s.st, s.word = "r", ZeD.tr("UI_ZeD_Read_Known")
        s.lines = { getText("Tooltip_literature_HasBeenRead"), ZeD.tr("UI_ZeD_Read_KnownList", table.concat(yes, ", ")) }
    elseif #yes > 0 then
        s.st, s.word = "p", ZeD.tr("UI_ZeD_Read_SomeKnown", #yes, n)
        s.short = tostring(#yes) .. "/" .. tostring(n)
        s.lines = { getText("Tooltip_literature_AlreadyKnown"),
            ZeD.tr("UI_ZeD_Read_KnownList", table.concat(yes, ", ")) .. " | " .. ZeD.tr("UI_ZeD_Read_NotKnownList", table.concat(no, ", ")) }
    else
        s.st, s.word = "u", ZeD.tr("UI_ZeD_Read_Unread")
        s.lines = { ZeD.tr("UI_ZeD_Read_Unread"), getText("Tooltip_Literature_LearnedRecipes", table.concat(no, ", ")) }
    end
    return s
end

local function readOrNot(s, read)
    if read then s.st, s.word, s.lines = "r", ZeD.tr("UI_ZeD_Read_Read"), { getText("Tooltip_literature_HasBeenRead") }
    else s.st, s.word, s.lines = "u", ZeD.tr("UI_ZeD_Read_Unread"), { ZeD.tr("UI_ZeD_Read_Unread") } end
    return s
end

-- A mod's own answer to the game's read tick (its wrap of ISInventoryPane:isLiteratureRead: Working Knowledge's
-- documents stay read for good), or nil when the function is the game's. Whose it is, asked once per function.
local litAsked, litMod = nil, false
local function modSaysRead(p, item)
    local fn = ISInventoryPane and ISInventoryPane.isLiteratureRead
    if fn ~= litAsked then
        litAsked, litMod = fn, false
        if type(fn) == "function" and getFilenameOfClosure then
            local ok, file = pcall(getFilenameOfClosure, fn)
            if ok and type(file) == "string" and file ~= "" then
                litMod = string.gsub(file, "\\", "/"):match("ISUI/ISInventoryPane%.lua$") == nil
            end
        end
    end
    if not litMod then return nil end
    local ok, read = pcall(fn, nil, p, item)
    return ok and read == true
end

--- The status of an item for a player, or nil when it is nothing the game keeps a read record for:
--- { st = "u" | "p" | "r", word = the COND column's word, short = a shorter word for a narrow column or nil,
---   lines = the hover text, next = "Mechanics 4" or nil }
--- Not cached and not gated by ZeD setup; the lists use R.state. A mod's own read tick that says read wins.
local compute
function R.compute(p, item)
    local s = compute(p, item)
    if (s == nil or s.st ~= "r") and call(item, "IsLiterature") and not call(item, "canBeWrite") and modSaysRead(p, item) then
        return readOrNot({}, true)
    end
    return s
end
compute = function(p, item)
    if not (p and item) then return nil end
    local s = {}
    -- tapes and discs: all or nothing (the game says whether every line has been heard)
    if call(item, "isRecordedMedia") then
        local video = call(item, "getMediaType") == 1
        local done = call(item, "hasBeenSeen", p) or call(item, "hasBeenHeard", p)
        if video then
            s.st, s.word = done and "r" or "u", ZeD.tr(done and "UI_ZeD_Read_Watched" or "UI_ZeD_Read_NotWatched")
            s.lines = { done and getText("ContextMenu_Watched") or ZeD.tr("UI_ZeD_Read_NotWatchedYet") }
        else
            s.st, s.word = done and "r" or "u", ZeD.tr(done and "UI_ZeD_Read_Heard" or "UI_ZeD_Read_NotHeard")
            s.lines = { ZeD.tr(done and "UI_ZeD_Read_AlreadyHeard" or "UI_ZeD_Read_NotHeardYet") }
        end
        return s
    end
    if call(item, "IsMap") then return readOrNot(s, p:hasReadMap(item)) end
    if not call(item, "IsLiterature") then return nil end
    if call(item, "canBeWrite") then return nil end          -- a notebook or journal: written in, not read
    local md = item:hasModData() and item:getModData() or nil
    -- (the game titles every recipe magazine by its type, so the title read and the recipes known are both asked)
    local title = md and md.literatureTitle
    local titleRead = title and p:isLiteratureRead(title) or false
    if md then
        if md.printMedia ~= nil and md.printMedia.title then return readOrNot(s, p:isPrintMediaRead(md.printMedia.title)) end
        if md.learnedRecipe ~= nil then return readOrNot(s, titleRead or p:getKnownRecipes():contains(md.learnedRecipe)) end
    end
    local sk = skillBook(p, item, s)
    if sk then return sk end
    local rb = recipeBook(p, item, s)
    if rb then
        if titleRead and rb.st ~= "r" then rb.st, rb.word, rb.short = "r", ZeD.tr("UI_ZeD_Read_Read"), nil; table.insert(rb.lines, 1, getText("Tooltip_literature_HasBeenRead")) end
        return rb
    end
    if title then return readOrNot(s, titleRead) end
    -- pages kept with no skill (the game's own test)
    local pages = call(item, "getNumberOfPages") or 0
    if pages > 0 then
        local done = R.pagesRead(p, item)
        if done >= pages then return readOrNot(s, true) end
        if done > 0 then
            s.st, s.word = "p", ZeD.tr("UI_ZeD_Read_Pages", done, pages)
            s.lines = { getText("IGUI_Pages") .. " " .. ZeD.tr("UI_ZeD_Read_Pages", done, pages) }
            return s
        end
        return readOrNot(s, false)
    end
    return nil
end

--- R.compute's answer, kept for a second (keyed by item; the whole table starts over each second, at a
--- language change, when the clock goes back, and for a new character). One table a player number (Dec 22 2026,
--- c18-S4: in split screen the two players' lists threw one table out in turn, so every row was worked out on every
--- frame). Nil while read marks are off in ZeD setup.
local _byPn, _last = {}, nil   -- (_last: the table asked last, so a list's rows find theirs with one comparison)
local NONE = {}
function R.state(p, item)
    if not (p and item) then return nil end
    if not R.on() then return nil end
    local now = getTimestampMs()
    local c = _last
    if not c or c.p ~= p or now - c.at > CACHE_MS or now < c.at or c.gen ~= ZeD._trGen then
        local pn = p.getPlayerNum and p:getPlayerNum() or 0
        c = _byPn[pn]
        if not c or c.p ~= p or now - c.at > CACHE_MS or now < c.at or c.gen ~= ZeD._trGen then
            c = { p = p, at = now, gen = ZeD._trGen, rows = {} }
            _byPn[pn] = c
        end
        _last = c
    end
    local s = c.rows[item]
    if s == nil then
        local ok, r = pcall(R.compute, p, item)
        s = (ok and r) or NONE
        c.rows[item] = s
    end
    if s == NONE then return nil end
    return s
end
function R.clear() _byPn, _last = {}, nil end

--- ZeD setup's switches: "Read marks in item lists", "Next level on skill books" (both off for a new player,
--- the Vanilla preset); off, the lists are as before
function R.on()
    local S = ZeD.Settings
    return S and S.readMarksOn and S.readMarksOn() or false
end
function R.nextOn()
    local S = ZeD.Settings
    return S and S.readNextOn and S.readNextOn() or false
end

--- "Dim read items" (ZeD setup, off by default)
function R.dimOn()
    local S = ZeD.Settings
    return S and S.dimReadOn and S.dimReadOn() or false
end

-- ----------------------------------------------------------------------------
-- The marks: the library's 6u status squares; the grid's next-level arrow in
-- pixel art (one unit = one art pixel at the whole zoom T.art)
-- ----------------------------------------------------------------------------
local UP = { "..o..", ".oao.", "oaaao", "ooooo" }
-- each picture as runs { x, y, w, ch } (ch: the character that colours it)
local function runs(rows)
    local out = {}
    for y, row in ipairs(rows) do
        local x = 1
        while x <= #row do
            local ch = row:sub(x, x)
            if ch ~= "." then
                local x2 = x
                while x2 < #row and row:sub(x2 + 1, x2 + 1) == ch do x2 = x2 + 1 end
                out[#out + 1] = { x - 1, y - 1, x2 - x + 1, ch }
                x = x2 + 1
            else
                x = x + 1
            end
        end
    end
    return out
end
local UP_RUNS = runs(UP)
R.UP_W, R.UP_H = 5, 4

local function k() local T = ZeD.T; return math.max(1, (T and T.art) or 1) end
R.k = k
--- The mark's side in pixels: the one status square (6u).
function R.markSize() return ZeD.T.px(6) end
R.DOT_W = 6   -- (kept under its old name: callers once sized the mark as DOT_W * k(); R.markSize() is the size now)
--- The COND column's room for the mark and the short statuses (Unread, Read, Known) in F3, with the
--- mark's own lead (InventoryRenderer sizes the column from it).
function R.wordRoom()
    local T, tm = ZeD.T, ZeD.TM
    local w = 0
    for _, key in ipairs({ "UI_ZeD_Read_Unread", "UI_ZeD_Read_Read", "UI_ZeD_Read_Known" }) do
        w = math.max(w, tm:MeasureStringX(T.fontF3, ZeD.tr(key)))
    end
    return T.px(6) + R.markSize() + T.px(5) + w
end
-- the mark's colour: the green "good" colour for read, the accent text colour for the rest
function R.color(st)
    local T = ZeD.T
    return (st == "r") and T.positive or (T.accentText or T.accent)
end
--- The status square with its top left at x, y: full (read), its left half filled (part read), hollow (unread).
function R.drawMark(el, x, y, st)
    local A = ZeD.Atoms
    local c = R.color(st)
    local sq = R.markSize()
    if st == "r" then A.drawStatusDot(el, x, y, c, sq)
    elseif st == "p" then A.drawStatusHalf(el, x, y, c, sq)
    else A.drawStatusHollow(el, x, y, c, sq) end
end
R.drawDot = R.drawMark   -- (the older name: it was a round dot)
--- The next level's arrow (5 x 4 art pixels) in the grid and a narrow list, top left at x, y: the accent, outlined in the
--- window's strong line colour.
function R.drawUp(el, x, y)
    local T = ZeD.T
    local ac = T.accentText or T.accent
    local ol = T.borderS
    local kk = k()
    for _, r in ipairs(UP_RUNS) do
        local c = (r[4] == "a") and ac or ol
        el:drawRect(x + r[1] * kk, y + r[2] * kk, r[3] * kk, kk, (r[4] == "a") and 1 or (ol.a or 1), c.r, c.g, c.b)
    end
end

return R
