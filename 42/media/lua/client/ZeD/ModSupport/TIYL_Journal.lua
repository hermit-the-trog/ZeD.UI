-- ZeD-UI/42/media/lua/client/ZeD/ModSupport/TIYL_Journal.lua
-- ============================================================================
-- THIS IS YOUR LIFE (Workshop 3773911887, mod id ThisIsYourLife): THE SURVIVOR JOURNAL, the data and the hook.
-- Client. TIYL_JournalBook.lua draws the book; this file reads the mod's records into plain tables for it and
-- sends the mod's own ways in (the K key, the item's Open Journal, a preserved journal's Read) to that book.
--
-- The hook: every way the mod opens its journal makes a TIYL.SurvivorJournal with :new(playerIndex, archive), then
-- calls initialise, addToUIManager, setVisible and bringToTop on it (its toggleLiveJournal and openPreservedJournal
-- are locals of its file, so :new is the one place they share). While ZeD's look holds (not safe mode, and ZeD setup's
-- Windows screen not given back) :new hands back a stand-in (J.Proxy) whose setVisible opens or closes ZeD's book; the
-- mod keeps it as its instance and never builds its own window. In safe mode :new is the mod's own again, and its
-- window runs untouched. Going into safe mode closes the book and drops the stand-ins; coming out of it puts away any
-- window of the mod's still around (ZeD.Safe.register below).
--
-- What is read: player:getModData().TIYL (journal: name, origin, profession, started, timeline, entries; milestones;
-- healthLog) and a preserved journal's item modData TIYLArchive. Nothing is changed except the diary, and the diary is
-- written by the mod's own methods (TIYL.SurvivorJournal.saveDiaryEntry and friends, run on J.diaryState below), so
-- both views share every entry.
--
-- Two fixes over the mod's own page: a place shows a town's name, never a zone's id (J.place), and a date with a year
-- under 1000 counts from 1993, as In Memoriam does (J.fixYear).
-- ============================================================================

local MOD_ID = "ThisIsYourLife"

local function modOn()
    local list = getActivatedMods and getActivatedMods()
    if not list then return false end
    for i = 0, list:size() - 1 do
        -- (a mod id may come with a leading backslash from the game's list)
        local id = tostring(list:get(i)):gsub("^\\", "")
        if id == MOD_ID then return true end
    end
    return false
end
-- (without the mod nothing here loads: the file stops at once)
if not modOn() then return end

ZeD = ZeD or {}
ZeD.TIYLJournal = ZeD.TIYLJournal or {}
local J = ZeD.TIYLJournal
J.modOn = modOn

-- ---------------------------------------------------------------------------
-- SMALL READS
-- ---------------------------------------------------------------------------
-- a call that may throw (a game getter on a stale object): its answer, or nil
local function try(fn, ...)
    local ok, v = pcall(fn, ...)
    if ok then return v end
    return nil
end

-- the mod's word for a key, else the fallback (getText hands the key back when it has no text)
local function word(key, fallback)
    local s = getText and getText(key)
    if s == nil or s == "" or s == key then return fallback or key end
    return s
end
J.word = word

--- A date string's year under 1000 counted from 1993 ("January 8, 0" -> "January 8, 1993"), anywhere in the text:
--- the mod writes "<month> <day>, <year>", so a day number, a comma and a space come right before the year.
function J.fixYear(s)
    if type(s) ~= "string" then return s end
    -- (QA Dec 1: the game's Lua, Kahlua, hands a gsub function only the FIRST capture, so the year came in nil
    -- and every page with a date failed. The whole match is taken with no captures and split inside.)
    return (s:gsub("%d+, %d+", function(m)
        local day, year = m:match("^(%d+, )(%d+)$")
        local y = tonumber(year)
        if day and y and y < 1000 then return day .. tostring(y + 1993) end
        return m
    end))
end

--- True for a zone's id the mod shows as a place (a UUID such as 785e7b85-adb6-4cae-a4ee-33999f71bcba, or a long
--- run of hex digits): no reader can use it.
function J.looksLikeId(s)
    if type(s) ~= "string" then return false end
    if s:match("^%x+%-%x+%-%x+%-%x+%-%x+$") then return true end
    if #s >= 16 and s:match("^[%x%-]+$") then return true end
    return false
end

--- A place already written down (a diary entry's, a preserved journal's last one): itself, or the mod's
--- Unknown when it is a zone's id or empty.
function J.placeShown(s)
    if s == nil or s == "" or J.looksLikeId(tostring(s)) then return word("UI_TIYL_Common_Unknown", "Unknown") end
    return tostring(s)
end

--- The place at x, y: the mod's hometown whose home area holds it, else the nearest town on the game's own map
--- (In Memoriam's IM.townAt), else the zone's name when it is a name and not an id, else the wilderness outdoors,
--- else Unknown. info = { zoneName, outside } (the sim passes its own).
function J.place(x, y, info)
    info = info or {}
    local O = TIYL and TIYL.Origins
    if O and x and y then
        for _, origin in ipairs(O) do
            local a = origin.homeArea
            if a and x >= a.x1 and x <= a.x2 and y >= a.y1 and y <= a.y2 then
                local name = O.getText and try(O.getText, origin, "name")
                if name and name ~= "" then return name end
            end
        end
    end
    local IM = ZeD.InMemoriam
    local key = IM and IM.townAt and x and y and try(IM.townAt, x, y)
    if key then
        local s = getText(key)
        if s and s ~= "" and s ~= key then return s end
    end
    local zn = info.zoneName
    if zn and zn ~= "" and not J.looksLikeId(zn) then return tostring(zn) end
    if info.outside then return ZeD.tr("UI_ZeD_TIYLJ_Wilderness") end
    return word("UI_TIYL_Common_Unknown", "Unknown")
end

-- the place a character stands on, read from the game
function J.placeOf(player)
    if not player then return word("UI_TIYL_Common_Unknown", "Unknown") end
    local sq = try(function() return player:getCurrentSquare() end)
    local zone = sq and try(function() return sq:getZone() end)
    return J.place(try(function() return player:getX() end), try(function() return player:getY() end), {
        zoneName = zone and try(function() return zone:getName() end),
        outside = sq and try(function() return sq:isOutside() end) or false,
    })
end

local MONTHS = { "UI_TIYL_Common_Month1", "UI_TIYL_Common_Month2", "UI_TIYL_Common_Month3", "UI_TIYL_Common_Month4",
    "UI_TIYL_Common_Month5", "UI_TIYL_Common_Month6", "UI_TIYL_Common_Month7", "UI_TIYL_Common_Month8",
    "UI_TIYL_Common_Month9", "UI_TIYL_Common_Month10", "UI_TIYL_Common_Month11", "UI_TIYL_Common_Month12" }

--- Today in the mod's own date form (its month words), the year by the rule above.
function J.dateNow()
    local t = try(getGameTime)
    local m = (t and try(function() return t:getMonth() end)) or 0
    local d = (t and try(function() return t:getDay() end)) or 0
    local y = (t and try(function() return t:getYear() end)) or 1993
    return J.fixYear(getText(MONTHS[m + 1] or MONTHS[7]) .. " " .. tostring(d + 1) .. ", " .. tostring(y))
end

-- ---------------------------------------------------------------------------
-- THE PAGES' DATA: plain tables the book draws from
-- ---------------------------------------------------------------------------
-- the mod's record for a living character (nil when it has none yet)
local function record(player)
    local md = player and try(function() return player:getModData() end)
    local life = md and md.TIYL
    return life and life.journal or nil, life
end
J.record = record

-- a character's traits by the game's names, the mod's hidden origin traits left out, sorted (the mod's own rule)
local function traitNames(player)
    local out = {}
    local list = try(function() return player:getCharacterTraits():getKnownTraits() end)
    if not list then return out end
    for i = 0, list:size() - 1 do
        local t = list:get(i)
        local def = CharacterTraitDefinition and try(CharacterTraitDefinition.getCharacterTraitDefinition, t)
        local label = def and try(function() return def:getLabel() end)
        if label and not string.find(string.lower(tostring(t)), "origin_", 1, true) then out[#out + 1] = label end
    end
    table.sort(out)
    return out
end

local function fixedList(list)
    local out = {}
    for i, s in ipairs(list or {}) do out[i] = J.fixYear(tostring(s)) end
    return out
end

local function daysHours(hours)
    hours = hours or 0
    return getText("UI_TIYL_Common_DaysHours", tostring(math.floor(hours / 24)), tostring(math.floor(hours % 24)))
end

--- The Life page: { name, rows = { {label, value} ... } (the left page's three or four), traits, record = { {label,
--- value} ... } (the right page's four), timeline, final (true for a preserved journal) }.
function J.lifeOf(player, archive)
    local unknown = word("UI_TIYL_Common_Unknown", "Unknown")
    local L = { traits = {}, rows = {}, record = {}, timeline = {} }
    if archive then
        L.final = true
        L.name = archive.name or word("UI_TIYL_Common_UnknownSurvivor")
        L.rows = { { getText("UI_TIYL_Field_Origin"), archive.origin or unknown },
            { getText("UI_TIYL_Field_Profession"), archive.profession or unknown },
            { getText("UI_TIYL_Field_RecordBegan"), J.fixYear(archive.started) or unknown },
            { getText("UI_TIYL_Field_RecordEnded"), J.fixYear(archive.ended) or unknown } }
        for i, t in ipairs(archive.traits or {}) do L.traits[i] = tostring(t) end
        L.record = { { getText("UI_TIYL_Field_TimeSurvived"), daysHours(archive.hoursSurvived) },
            { getText("UI_TIYL_Field_ZombiesKilled"), tostring(archive.zombiesKilled or 0) },
            { getText("UI_TIYL_Field_FinalWeight"), string.format("%.1f", archive.weight or 0) },
            { getText("UI_TIYL_Field_FinalLocation"), J.placeShown(archive.finalLocation) } }
        L.timeline = fixedList(archive.timeline)
        return L
    end
    local rec = record(player) or {}
    local desc = player and try(function() return player:getDescriptor() end)
    local fallbackName = desc and (tostring(try(function() return desc:getForename() end) or "") .. " " ..
        tostring(try(function() return desc:getSurname() end) or "")) or word("UI_TIYL_Common_UnknownSurvivor")
    L.name = rec.name or fallbackName
    L.rows = { { getText("UI_TIYL_Field_Origin"), rec.origin or unknown },
        { getText("UI_TIYL_Field_Profession"), rec.profession or unknown },
        { getText("UI_TIYL_Field_RecordBegan"), J.fixYear(rec.started) or J.dateNow() } }
    L.traits = player and traitNames(player) or {}
    local hours = player and try(function() return player:getHoursSurvived() end) or 0
    local kills = player and try(function() return player:getZombieKills() end) or 0
    local weight = player and try(function() return player:getNutrition():getWeight() end) or 0
    L.record = { { getText("UI_TIYL_Field_TimeSurvived"), daysHours(hours) },
        { getText("UI_TIYL_Field_ZombiesKilled"), tostring(kills) },
        { getText("UI_TIYL_Field_CurrentWeight"), string.format("%.1f", weight) },
        { getText("UI_TIYL_Field_CurrentLocation"), J.placeOf(player) } }
    L.timeline = fixedList(rec.timeline)
    return L
end

-- the mod's category colours (its own, drawn as a solid status square, never a tint)
J.CATEGORY = {
    SURVIVAL = { key = "UI_TIYL_Milestone_CategorySurvival", color = { r = 0.34, g = 0.52, b = 0.25 } },
    ["THE DEAD"] = { key = "UI_TIYL_Milestone_CategoryTheDead", color = { r = 0.62, g = 0.20, b = 0.16 } },
    TRAVEL = { key = "UI_TIYL_Milestone_CategoryTravel", color = { r = 0.24, g = 0.40, b = 0.60 } },
    SKILLS = { key = "UI_TIYL_Milestone_CategorySkills", color = { r = 0.67, g = 0.48, b = 0.15 } },
}
local INK_BROWN = { r = 0.42, g = 0.27, b = 0.16 }

--- The Milestones page: achieved and inProgress, each a list of cards { tag, color, title, desc, detail }.
--- A preserved journal lists what was achieved; its right page stays the mod's "no career milestones" line.
function J.milestonesOf(player, archive)
    local M = TIYL and TIYL.Milestones
    local out = { achieved = {}, inProgress = {} }
    if not (M and M.definitions) then return out end
    local state
    if archive then
        state = archive.milestones or {}
    else
        -- (the mod's own refresh: the days, kills and skills counted again, as its page does when drawn)
        state = (M.refreshMetrics and try(M.refreshMetrics, player)) or (M.getState and try(M.getState, player)) or {}
    end
    local unlocked = state.unlocked or {}
    for _, def in ipairs(M.definitions) do
        local cat = J.CATEGORY[def.category]
        local card = {
            id = def.id,
            tag = cat and getText(cat.key) or tostring(def.category),
            color = cat and cat.color or INK_BROWN,
            title = M.title and try(M.title, def) or tostring(def.id),
            desc = M.getDescription and try(M.getDescription, def) or nil,
        }
        local u = unlocked[def.id]
        if u then
            card.detail = getText("UI_TIYL_Milestone_CompletedOn", J.fixYear(tostring(u.date or "")))
            out.achieved[#out.achieved + 1] = card
        elseif not archive then
            local v = (M.getProgress and try(M.getProgress, player, def)) or 0
            card.detail = M.formatProgress and try(M.formatProgress, def, math.min(v, def.target or v)) or ""
            out.inProgress[#out.inProgress + 1] = card
        end
    end
    return out
end

--- The health events, newest first: { when = "<date>  <time>", text }.
function J.healthEventsOf(player, archive)
    local list
    if archive then list = archive.healthLog or {}
    else
        local _, life = record(player)
        list = life and life.healthLog or {}
    end
    local out = {}
    for i = #list, 1, -1 do
        local e = list[i]
        if type(e) == "table" then
            out[#out + 1] = { when = J.fixYear(tostring(e.date or getText("UI_TIYL_Common_Undated"))) .. "  " ..
                tostring(e.time or ""), text = tostring(e.text or "") }
        end
    end
    return out
end

-- the mod's default title for an entry ("<date>  Entry #<n>")
function J.defaultTitle(e)
    return getText("UI_TIYL_Diary_EntryLabel", J.fixYear(tostring(e.date or getText("UI_TIYL_Common_Undated"))),
        tostring(e.number or 1))
end

--- The diary's list, newest first: { index (in the mod's list), id, title, line (time and place), label }.
function J.diaryOf(entries)
    local out = {}
    entries = entries or {}
    for i = #entries, 1, -1 do
        local e = entries[i]
        if type(e) == "table" then
            local t = tostring(e.title or ""):gsub("^%s+", ""):gsub("%s+$", "")
            out[#out + 1] = {
                index = i, id = e.id,
                title = (t ~= "" and t) or J.defaultTitle(e),
                line = getText("UI_TIYL_Diary_TimeLocation", tostring(e.time or ""), J.placeShown(e.location)),
                label = J.defaultTitle(e),
            }
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- THE DIARY, through the mod's own methods
-- ---------------------------------------------------------------------------
-- The mod's diary methods (selectDiaryEntry, newDiaryEntry, saveDiaryEntry, deleteDiaryEntry, prepareDiary) read and
-- write through self.diaryEditor and self.diaryTitleEditor. J.diaryState makes a "self" for them: a plain table that
-- looks the methods up on the mod's class, with two stand-in editors that read and write ZeD's text boxes (getBody and
-- getTitle hand back the boxes; nil in the sim). So a save is the mod's own: the same record, numbering and status.
local function editorFor(get)
    -- (the mod calls these with a colon, ed:getText(), so each takes the table first and ignores it)
    local ed = { _text = "", _editable = true }
    function ed.getText() local b = get(); if b then return b:getText() or "" end; return ed._text end
    function ed.setText(_, s) ed._text = s or ""; local b = get(); if b then b:setText(s or "") end end
    function ed.setEditable(_, on) ed._editable = on and true or false; local b = get(); if b and b.setEditableZeD then b:setEditableZeD(on) end end
    -- (the mod focuses the text box after a new entry; ZeD leaves the focus where the player put it)
    function ed.focus() end
    function ed.unfocus() end
    return ed
end

function J.diaryState(pn, archive, getTitle, getBody)
    local st = { playerIndex = pn, archive = archive, diaryListScroll = 0 }
    st.diaryTitleEditor = editorFor(getTitle or function() return nil end)
    st.diaryEditor = editorFor(getBody or function() return nil end)
    -- (the mod's methods are found on its class: st:saveDiaryEntry() runs TIYL.SurvivorJournal.saveDiaryEntry(st))
    return setmetatable(st, { __index = TIYL and TIYL.SurvivorJournal or {} })
end

--- A new draft gets ZeD's place and the year rule (the mod's draft carries a zone's id and the raw year); its title
--- box shows the default title for those.
function J.fixDraft(st, player)
    local d = st.diaryDraft
    if not d or d._zed then return end
    d._zed = true
    d.date = J.fixYear(d.date) or J.dateNow()
    d.location = J.placeOf(player)
    st.diaryTitleEditor:setText(J.defaultTitle(d))
end

-- one of the mod's methods on the state, in pcall (a newer mod may rename one: logged once, nothing breaks)
function J.run(st, method, ...)
    local fn = st[method]
    if type(fn) ~= "function" then
        if ZeD.logOnce then ZeD.logOnce("tiyl journal " .. method, "the mod has no " .. method) end
        return false
    end
    local ok, err = pcall(fn, st, ...)
    if not ok and ZeD.logOnce then ZeD.logOnce("tiyl journal " .. method, err) end
    return ok
end

-- ---------------------------------------------------------------------------
-- THE HOOK
-- ---------------------------------------------------------------------------
--- True while ZeD's book stands in for the mod's journal: ZeD's look holds (not safe mode, ZeD setup's Windows screen
--- not given back to the game) and the book file loaded.
function J.active()
    if not (ZeD.Safe and ZeD.Safe.on) then return false end
    if ZeD.Safe.on("windows") then return false end
    return J.openBook ~= nil
end

-- The stand-in the mod keeps as its journal while ZeD's book is in use: the calls its toggle and its preserved
-- journal make, each sent to the book. playerIndex and archive as the mod passed them.
J.Proxy = {}
J.Proxy.__index = J.Proxy
function J.Proxy:initialise() end
function J.Proxy:instantiate() end
function J.Proxy:addToUIManager() end
function J.Proxy:bringToTop() end
function J.Proxy:setVisible(on)
    if on then
        if J.openBook then J.openBook(self.playerIndex or 0, self.archive) end
    elseif J.isBookOpen and J.isBookOpen(self.playerIndex or 0, self.archive) then
        -- (K pressed while typing in the diary: the letter goes into the box, the book stays open)
        if J.typing and J.typing(self.playerIndex or 0) then return end
        J.closeBook(self.playerIndex or 0)
    end
end
function J.Proxy:getIsVisible()
    return (J.isBookOpen and J.isBookOpen(self.playerIndex or 0, self.archive)) or false
end
J.Proxy.isReallyVisible = J.Proxy.getIsVisible
J.Proxy.isVisible = J.Proxy.getIsVisible
function J.Proxy:removeFromUIManager()
    if J.isBookOpen and J.isBookOpen(self.playerIndex or 0, self.archive) then J.closeBook(self.playerIndex or 0) end
end

local function isProxy(o) return type(o) == "table" and getmetatable(o) == J.Proxy end
J.isProxy = isProxy

--- Wrap the mod's TIYL.SurvivorJournal:new once: a stand-in while ZeD's book is in use, the mod's own window else.
function J.install()
    local SJ = TIYL and TIYL.SurvivorJournal
    if not (SJ and type(SJ.new) == "function") then return false end
    if SJ._zedOrigNew then return true end
    SJ._zedOrigNew = SJ.new
    SJ.new = function(cls, playerIndex, archive)
        if J.active() then
            return setmetatable({ playerIndex = playerIndex or 0, archive = archive }, J.Proxy)
        end
        return SJ._zedOrigNew(cls, playerIndex, archive)
    end
    return true
end

-- safe mode's way in and out: in, the book shut and the stand-ins dropped (the mod makes its own window next time);
-- out, any window of the mod's put away (the mod makes a stand-in next time)
function J.handBack()
    if J.closeAll then J.closeAll() end
    local SJ = TIYL and TIYL.SurvivorJournal
    if not SJ then return end
    if isProxy(SJ.instance) then SJ.instance = nil end
    if isProxy(SJ.archiveInstance) then SJ.archiveInstance = nil end
end
function J.takeOver()
    local SJ = TIYL and TIYL.SurvivorJournal
    if not SJ then return end
    for _, k in ipairs({ "instance", "archiveInstance" }) do
        local w = SJ[k]
        if w and not isProxy(w) then
            pcall(function() w:removeFromUIManager() end)
            SJ[k] = nil
        end
    end
end

local function setup()
    if not J.install() then return end
    if ZeD.Safe and ZeD.Safe.register and not J._registered then
        J._registered = true
        ZeD.Safe.register("tiyl journal", { leave = J.handBack, enter = J.takeOver, screen = "windows" })
    end
end
J.setup = setup

-- (the mod's class exists once its files have loaded: try now, and again as the game starts)
setup()
if Events and Events.OnGameStart then Events.OnGameStart.Add(setup) end
print("[ZeD] This Is Your Life journal support loaded")
