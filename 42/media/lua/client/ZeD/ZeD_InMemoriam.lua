-- ZeD-UI/42/media/lua/client/ZeD/ZeD_InMemoriam.lua
-- ============================================================================
-- IN MEMORIAM (punch list 278): a dead character's run, kept as a report. Client; the model, no drawing
-- (ZeD_InMemoriamView.lua draws it, in game over the death screen and on the main menu's desk).
--
-- At death (Overrides/PostDeath.lua's OnPlayerDeath hook calls IM.record) the character's run is read once
-- from the game and ZeD's own counts: the name, the profession, the traits, the first and last day, the days
-- survived, where they died (the nearest town on the game's own map, else nothing), zombies killed in all
-- and by kind (KillTracker), every skill above 0, the recipes known, the books read, the weight, the
-- favorite weapon (the game's own "Fav:" count), the fish landed (ZeD's fishing log), survivors killed,
-- whether a fall killed them and whether they were infected. Every field is optional: what the game does
-- not give is left out, never guessed.
--
-- The reports live in one file outside the save, so the desk still has them after the save is deleted:
-- IM.FILE through getFileWriter / getFileReader, which on 42.22 is Zomboid/Lua/ZeD_InMemoriam.txt and on
-- 42.23 ZeD's own Zomboid/mod_storage/<mod id>/ZeD_InMemoriam.txt (GameCompat.perModStorage). A header
-- line, then one report a line, newest first, at most IM.MAX (the oldest goes). A line is "key=value"
-- fields split by "|"; a list's items split by ";" and an item's parts by ","; a value's "\" is "\\", its
-- line break "\n", its "|" "\p", its ";" "\s" and its "," "\c", so a report is always one line. A line that
-- does not read is dropped, never the file; every read and write is in pcall.
-- Only a client keeps reports, and only for its own players (never a server, never another player's).
--
-- The obituary (IM.obituary) is written from the numbers: short past-tense sentences, one for each fact
-- that exists, the wording picked by a hash of the name (two characters read differently, one character
-- always the same), he or she from the character's sex. IM.facts lists the Life Facts label's rows and
-- IM.plainText the whole report as plain text for the clipboard.
--
-- For the sims: IM.io holds the two file calls (swap in your own) and IM.reset forgets what was read.
-- ============================================================================

require "ZeD/Tr"

ZeD = ZeD or {}
ZeD.InMemoriam = ZeD.InMemoriam or {}
local IM = ZeD.InMemoriam

IM.FILE = "ZeD_InMemoriam.txt"
IM.HEADER = "ZeD In Memoriam 1"
IM.MAX = 100                         -- reports kept; past that the oldest goes

IM.io = IM.io or {
    reader = function(name) return ZeD.Compat.fileReader(name) end,
    writer = function(name) return ZeD.Compat.fileWriter(name) end,
}

IM.seq = IM.seq or 0                 -- bumps on every change (the windows re-read)
local _list = nil                    -- the reports read, newest first (nil: not read yet)

local function tr(k, ...) return ZeD.tr(k, ...) end
-- pcall around one game call: its value, or nil when it throws
local function try(fn)
    local ok, v = pcall(fn)
    if ok then return v end
    return nil
end
-- a remainder that stays right in Kahlua (its % goes wrong on big numbers and below 0)
local function mod(a, b) return a - math.floor(a / b) * b end

-- ---------------------------------------------------------------------------
-- ONE LINE A REPORT
-- ---------------------------------------------------------------------------
-- (by character code and slices: the game's strings are UTF-16, and a slice keeps every character whole)
local ESC = { [92] = "\\\\", [10] = "\\n", [124] = "\\p", [59] = "\\s", [44] = "\\c", [13] = "" }
local UNESC = { [110] = "\n", [112] = "|", [115] = ";", [99] = ",", [92] = "\\" }

function IM.esc(s)
    s = tostring(s or "")
    local out, from = {}, 1
    for i = 1, #s do
        local rep = ESC[string.byte(s, i)]
        if rep then
            if i > from then out[#out + 1] = string.sub(s, from, i - 1) end
            out[#out + 1] = rep
            from = i + 1
        end
    end
    if from <= #s then out[#out + 1] = string.sub(s, from) end
    return table.concat(out)
end

function IM.unesc(s)
    s = tostring(s or "")
    local out, from, i = {}, 1, 1
    while i <= #s do
        if string.byte(s, i) == 92 and i < #s then
            if i > from then out[#out + 1] = string.sub(s, from, i - 1) end
            local c = string.byte(s, i + 1)
            out[#out + 1] = UNESC[c] or string.sub(s, i + 1, i + 1)
            i = i + 2
            from = i
        else
            i = i + 1
        end
    end
    if from <= #s then out[#out + 1] = string.sub(s, from) end
    return table.concat(out)
end

-- s cut at every sep (a plain character, never a pattern)
local function split(s, sep)
    local out, from = {}, 1
    while true do
        local at = string.find(s, sep, from, true)
        if not at then out[#out + 1] = string.sub(s, from); break end
        out[#out + 1] = string.sub(s, from, at - 1)
        from = at + 1
    end
    return out
end

-- the plain fields (numbers come back as numbers) and the three lists
local NUM = { t = true, fem = true, hrs = true, sy = true, sm = true, sd = true, dy = true, dm = true, dd = true,
              dh = true, dmin = true, x = true, y = true, kills = true, survK = true, recipes = true, books = true,
              lit = true, weight = true, fish = true, inf = true, fall = true }
local TEXT = { "id", "name", "prof", "profId", "town", "fav" }
local NUMS = { "t", "fem", "hrs", "sy", "sm", "sd", "dy", "dm", "dd", "dh", "dmin", "x", "y", "kills", "survK",
               "recipes", "books", "lit", "weight", "fish", "inf", "fall" }

--- A report as one line.
function IM.encode(r)
    local f = {}
    for _, k in ipairs(TEXT) do
        if r[k] ~= nil and r[k] ~= "" then f[#f + 1] = k .. "=" .. IM.esc(r[k]) end
    end
    for _, k in ipairs(NUMS) do
        if type(r[k]) == "number" then f[#f + 1] = k .. "=" .. tostring(r[k]) end
    end
    if r.traits and #r.traits > 0 then
        local t = {}
        for i, s in ipairs(r.traits) do t[i] = IM.esc(s) end
        f[#f + 1] = "traits=" .. table.concat(t, ";")
    end
    if r.skills and #r.skills > 0 then
        local t = {}
        for i, s in ipairs(r.skills) do t[i] = IM.esc(s.n) .. "," .. tostring(s.l or 0) .. "," .. (s.pas and "1" or "0") end
        f[#f + 1] = "skills=" .. table.concat(t, ";")
    end
    if r.kinds and #r.kinds > 0 then
        local t = {}
        for i, s in ipairs(r.kinds) do t[i] = IM.esc(s.k) .. "," .. tostring(s.n or 0) end
        f[#f + 1] = "kinds=" .. table.concat(t, ";")
    end
    return table.concat(f, "|")
end

-- a list field's items, each cut into its parts (unescaped)
local function items(v)
    local out = {}
    if v == "" then return out end
    for _, it in ipairs(split(v, ";")) do
        local parts = split(it, ",")
        for i = 1, #parts do parts[i] = IM.unesc(parts[i]) end
        out[#out + 1] = parts
    end
    return out
end

--- A line back to a report, or nil when it holds no report (no id or no name).
function IM.decode(line)
    if type(line) ~= "string" or line == "" then return nil end
    local r = {}
    for _, field in ipairs(split(line, "|")) do
        local eq = string.find(field, "=", 1, true)
        if eq then
            local k, v = string.sub(field, 1, eq - 1), string.sub(field, eq + 1)
            if k == "traits" then
                r.traits = {}
                for _, p in ipairs(items(v)) do r.traits[#r.traits + 1] = p[1] end
            elseif k == "skills" then
                r.skills = {}
                for _, p in ipairs(items(v)) do
                    r.skills[#r.skills + 1] = { n = p[1], l = tonumber(p[2]) or 0, pas = p[3] == "1" }
                end
            elseif k == "kinds" then
                r.kinds = {}
                for _, p in ipairs(items(v)) do r.kinds[#r.kinds + 1] = { k = p[1], n = tonumber(p[2]) or 0 } end
            elseif NUM[k] then
                r[k] = tonumber(v)
            else
                r[k] = IM.unesc(v)
            end
        end
    end
    if not r.id or r.id == "" or not r.name then return nil end
    return r
end

-- ---------------------------------------------------------------------------
-- THE FILE
-- ---------------------------------------------------------------------------
local function readLines(name)
    local ok, rd = pcall(IM.io.reader, name)
    if not ok or not rd then return nil end
    local out = {}
    local okR, err = pcall(function()
        local l = rd:readLine()
        while l ~= nil do
            out[#out + 1] = l
            l = rd:readLine()
        end
    end)
    pcall(function() rd:close() end)
    if not okR then
        if ZeD.logOnce then ZeD.logOnce("in memoriam: reading", err) end
        return nil
    end
    return out
end

local function writeAll(list)
    local lines = { IM.HEADER }
    for _, r in ipairs(list) do
        local ok, line = pcall(IM.encode, r)
        if ok and line then lines[#lines + 1] = line end
    end
    local ok, err = pcall(function()
        local w = IM.io.writer(IM.FILE)
        if not w then error("no writer") end
        w:write(table.concat(lines, "\n") .. "\n")
        w:close()
    end)
    if not ok and ZeD.logOnce then ZeD.logOnce("in memoriam: writing", err) end
    return ok
end

--- Every report kept, newest first (read from the file once, then kept).
function IM.list()
    if _list then return _list end
    _list = {}
    local lines = readLines(IM.FILE)
    IM._blank = lines == nil   -- (nothing read: IM.add looks once more before it writes)
    lines = lines or {}
    for i, l in ipairs(lines) do
        -- (the header line is skipped; a line that does not read is dropped)
        if not (i == 1 and string.sub(l, 1, 15) == "ZeD In Memoriam") then
            local ok, r = pcall(IM.decode, l)
            if ok and r and #_list < IM.MAX then _list[#_list + 1] = r end
        end
    end
    return _list
end

function IM.count() return #IM.list() end

function IM.get(id)
    for _, r in ipairs(IM.list()) do if r.id == id then return r end end
    return nil
end

--- Where a report is in the list (1: the newest), or nil.
function IM.indexOf(id)
    for i, r in ipairs(IM.list()) do if r.id == id then return i end end
    return nil
end

--- Keeps a report: first in the list, the oldest past IM.MAX dropped. True when the file was written.
function IM.add(r)
    if type(r) ~= "table" or not r.id then return false end
    -- (Dec 22 2026: a file held by another program for a moment read as none, and the next death wrote over it)
    if IM._blank then _list = nil end
    local list = IM.list()
    IM._blank = nil
    for i = #list, 1, -1 do if list[i].id == r.id then table.remove(list, i) end end
    table.insert(list, 1, r)
    while #list > IM.MAX do table.remove(list) end
    IM.seq = IM.seq + 1
    return writeAll(list)
end

--- Forgets one report. True when it was there and the file was written.
function IM.remove(id)
    local list = IM.list()
    for i = #list, 1, -1 do
        if list[i].id == id then
            table.remove(list, i)
            IM.seq = IM.seq + 1
            return writeAll(list)
        end
    end
    return false
end

--- Forget what was read (the next IM.list reads the file again).
function IM.reset() _list = nil; IM.seq = IM.seq + 1 end

-- ---------------------------------------------------------------------------
-- DATES (the game's calendar: real month lengths, Gregorian leap years)
-- ---------------------------------------------------------------------------
local MDAYS = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local function leap(y) return (mod(y, 4) == 0 and mod(y, 100) ~= 0) or mod(y, 400) == 0 end

--- Days from a fixed origin to a date (month 1 to 12, day 1 to 31).
function IM.dayNumber(y, m, d)
    local yy = y - 1
    local n = yy * 365 + math.floor(yy / 4) - math.floor(yy / 100) + math.floor(yy / 400)
    for i = 1, m - 1 do
        n = n + MDAYS[i]
        if i == 2 and leap(y) then n = n + 1 end
    end
    return n + d - 1
end

--- The date of a day number: year, month (1 to 12), day (1 to 31).
function IM.fromDayNumber(n)
    local y = math.floor(n / 365.2425) + 1
    while IM.dayNumber(y, 1, 1) > n do y = y - 1 end
    while IM.dayNumber(y + 1, 1, 1) <= n do y = y + 1 end
    local rest = n - IM.dayNumber(y, 1, 1)
    local m = 1
    while m < 12 do
        local len = MDAYS[m] + ((m == 2 and leap(y)) and 1 or 0)
        if rest < len then break end
        rest = rest - len
        m = m + 1
    end
    return y, m, rest + 1
end

--- The first day from the last (y, m, d, hour, minute) and the hours lived: year, month, day.
function IM.startDate(y, m, d, h, mi, hours)
    local minutes = IM.dayNumber(y, m, d) * 1440 + (h or 0) * 60 + (mi or 0) - math.floor((hours or 0) * 60 + 0.5)
    return IM.fromDayNumber(math.floor(minutes / 1440))
end

--- "August 2, 1993" in the player's language (the month names are the game's: its start month option).
function IM.dateText(y, m, d)
    if not (y and m and d) then return nil end
    return tr("UI_ZeD_Mem_Date", tr("Sandbox_StartMonth_option" .. tostring(m)), d, y)
end

-- ---------------------------------------------------------------------------
-- READING THE CHARACTER (at death)
-- ---------------------------------------------------------------------------
-- the kill kinds, in the Journal's order, and the words for each
IM.KINDS = {
    { k = "Blunt", tr = "IGUI_perks_Blunt" }, { k = "SmallBlunt", tr = "IGUI_perks_SmallBlunt" },
    { k = "LongBlade", tr = "IGUI_perks_LongBlade" }, { k = "SmallBlade", tr = "IGUI_perks_SmallBlade" },
    { k = "Axe", tr = "IGUI_perks_Axe" }, { k = "Spear", tr = "IGUI_perks_Spear" },
    { k = "Firearm", tr = "IGUI_perks_Firearm" }, { k = "Unarmed", tr = "UI_ZeD_Journal_WeaponUnarmed" },
    { k = "Other", tr = "UI_ZeD_Journal_WeaponOther" }, { k = "fire", tr = "UI_ZeD_Death_KillFire" },
    { k = "vehicle", tr = "UI_ZeD_Death_KillVehicle" }, { k = "explosion", tr = "UI_ZeD_Death_KillExplosion" },
}

function IM.kindName(k)
    for _, d in ipairs(IM.KINDS) do if d.k == k then return tr(d.tr) end end
    return tostring(k or "")
end

-- the name, sex and profession, from the descriptor
local function readWho(p, r)
    local d = try(function() return p:getDescriptor() end)
    if not d then return end
    local fore = try(function() return d:getForename() end) or ""
    local sur = try(function() return d:getSurname() end) or ""
    local name = tostring(fore) .. " " .. tostring(sur)
    name = string.gsub(string.gsub(name, "^%s+", ""), "%s+$", "")
    if name ~= "" then r.name = name end
    r.fem = try(function() return d:isFemale() end) and 1 or 0
    -- (as the Identity tab names it: the definition's own UI name)
    local prof = try(function() return d:getCharacterProfession() end)
    if prof then
        r.profId = try(function() return prof:toString() end)
        local def = try(function() return CharacterProfessionDefinition.getCharacterProfessionDefinition(prof) end)
        local nm = (def and try(function() return def:getUIName() end)) or try(function() return prof:getName() end)
        if nm and nm ~= "" then r.prof = tostring(nm) end
    end
end

-- the first and last day and the days lived, from the game's clock
local function readDates(p, r)
    local gt = try(getGameTime)
    if not gt then return end
    -- (the game's year is 1993 plus the sandbox start year less one; a save that holds a small number, as QA's
    -- test save does (0), counts from 1993 the same way, so no report reads year 0 or -1)
    r.dy = try(function() return gt:getYear() end)
    if type(r.dy) == "number" and r.dy < 1000 then r.dy = r.dy + 1993 end
    local mo = try(function() return gt:getMonth() end)
    local dy = try(function() return gt:getDay() end)
    r.dm = mo and (mo + 1) or nil                -- (the game counts months and days from 0)
    r.dd = dy and (dy + 1) or nil
    r.dh = try(function() return gt:getHour() end)
    r.dmin = try(function() return gt:getMinutes() end)
    r.hrs = try(function() return p:getHoursSurvived() end)
    if r.dy and r.dm and r.dd and r.hrs then
        r.sy, r.sm, r.sd = IM.startDate(r.dy, r.dm, r.dd, r.dh or 0, r.dmin or 0, r.hrs)
    end
end

-- the nearest town on the game's own map (the Survey's town labels), within its size's reach
local TOWN_REACH = { 700, 1100, 1800 }
function IM.townAt(x, y)
    local SD = ZeD.MapsSurveyData
    if not (SD and SD.towns and x and y) then return nil end
    local best, bestD = nil, nil
    for _, t in ipairs(SD.towns) do
        local dx, dy = t.x - x, t.y - y
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist <= (TOWN_REACH[t.size or 2] or 1100) and (not bestD or dist < bestD) then best, bestD = t.key, dist end
    end
    return best
end

local function readPlace(p, r)
    r.x = try(function() return math.floor(p:getX()) end)
    r.y = try(function() return math.floor(p:getY()) end)
    -- (the town labels are the game's own map's: on another map, coordinates only. The folders the ground comes from, as
    -- the Survey map asks: a server's Map=Riverside, KY names no Muldraugh, yet all of Knox County is there. Dec 22 2026)
    if try(function() return getLotDirectories():contains("Muldraugh, KY") end) then r.town = IM.townAt(r.x, r.y) end
end

-- zombies killed in all and by kind (KillTracker: the Journal's and the death screen's count)
local function readKills(p, r)
    local KT = ZeD.KillTracker
    if not KT then return end
    try(function() KT.settle(p) end)
    r.kills = try(function() return KT.total(p) end)
    local zk = try(function() return KT.data(p) end)
    if not zk then return end
    local kinds = {}
    -- (a kill the game counted and no row took is under Other, as in the Journal, so the rows add up. Dec 22 2026)
    local rest = KT.unsorted and try(function() return KT.unsorted(zk, r.kills) end) or 0
    for _, d in ipairs(IM.KINDS) do
        local n = (zk.weapon and zk.weapon[d.k]) or zk[d.k]
        n = (tonumber(n) or 0) + (d.k == "Other" and rest or 0)
        if n > 0 then kinds[#kinds + 1] = { k = d.k, n = n } end
    end
    table.sort(kinds, function(a, b) return a.n > b.n end)
    r.kinds = kinds
end

-- every skill above 0, highest first (passive: Fitness and Strength, which every character has)
local function readSkills(p, r)
    local out = {}
    try(function()
        for i = 0, PerkFactory.PerkList:size() - 1 do
            local perk = PerkFactory.PerkList:get(i)
            local parent = perk:getParent()
            if parent ~= Perks.None then
                local lv = p:getPerkLevel(perk:getType())
                if lv and lv > 0 then out[#out + 1] = { n = tostring(perk:getName()), l = lv, pas = parent == Perks.Passiv } end
            end
        end
    end)
    table.sort(out, function(a, b) if a.l ~= b.l then return a.l > b.l end return a.n < b.n end)
    if #out > 0 then r.skills = out end
end

-- the traits by their names (as the Identity tab reads them)
local function readTraits(p, r)
    local out = {}
    try(function()
        local known = p:getCharacterTraits():getKnownTraits()
        for i = 0, known:size() - 1 do
            local id = known:get(i)
            local def = CharacterTraitDefinition.getCharacterTraitDefinition(id)
            local nm = def and def:getLabel() or nil
            if nm and nm ~= "" then out[#out + 1] = tostring(nm) end
        end
    end)
    table.sort(out)
    if #out > 0 then r.traits = out end
end

-- the game's "Fav:" counts (a hit with each weapon): the weapon used most
local function favWeapon(p)
    local md = try(function() return p:getModData() end)
    if not md then return nil end
    local best, n = nil, 0
    for k, v in pairs(md) do
        if type(k) == "string" and type(v) == "number" and string.sub(k, 1, 4) == "Fav:" and v > n then
            best, n = string.sub(k, 5), v
        end
    end
    return best
end

-- the counts the game and ZeD keep
local function readCounts(p, r)
    r.recipes = try(function() return p:getKnownRecipes():size() end)
    r.books = try(function() return p:getAlreadyReadBook():size() end)    -- skill books read through
    r.lit = try(function() return p:getReadLiterature():size() end)       -- titled books and magazines
    local w = try(function() return p:getNutrition():getWeight() end)
    if w then r.weight = math.floor(w + 0.5) end   -- (rounded as the game's own Info page does)
    local sk = try(function() return p:getSurvivorKills() end)
    if sk and sk > 0 then r.survK = sk end
    r.fav = favWeapon(p)
    local fd = try(function() return p:getModData().ZeD_Fishing end)
    if type(fd) == "table" and type(fd.fish) == "number" and fd.fish > 0 then r.fish = fd.fish end
    if try(function() return p:getBodyDamage():IsInfected() end) then r.inf = 1 end
    if try(function() return p:isKilledByFall() end) then r.fall = 1 end
end

--- The report of a character, read now (every field optional).
function IM.build(p)
    local r = {}
    local now = try(getTimestamp) or 0
    IM._n = (IM._n or 0) + 1
    r.t = math.floor(now)
    r.id = tostring(r.t) .. "-" .. tostring(IM._n) .. "-" .. tostring(try(function() return p:getPlayerNum() end) or 0)
    readWho(p, r)
    if not r.name then r.name = tr("IGUI_WarManager_You") end
    readDates(p, r)
    readPlace(p, r)
    readKills(p, r)
    readSkills(p, r)
    readTraits(p, r)
    readCounts(p, r)
    return r
end

--- At death: the report is made and kept (a client, its own player). Returns it, or nil when none is kept.
function IM.record(p)
    if not p then return nil end
    if isServer and isServer() then return nil end
    local isLocal = try(function() return p:isLocalPlayer() end)
    if isLocal == false then return nil end
    local r = IM.build(p)
    IM.add(r)
    return r
end

-- ---------------------------------------------------------------------------
-- THE WORDS
-- ---------------------------------------------------------------------------
--- A town's name as people write it (the map's labels are in capitals).
function IM.townName(r)
    if not (r and r.town) then return nil end
    local s = getText(r.town)
    if not s or s == "" or s == r.town then return nil end
    s = string.lower(s)
    return (string.gsub(s, "%S+", function(w) return string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2) end))
end

function IM.days(r)
    if type(r.hrs) ~= "number" then return nil end
    return math.floor(r.hrs / 24)
end

function IM.daysText(n)
    if n == 1 then return tr("UI_ZeD_Mem_OneDay") end
    return tr("UI_ZeD_Mem_Days", n)
end

--- The line under the name: "July 9, 1993 to August 2, 1993 | 24 days | Muldraugh".
function IM.datesLine(r)
    local parts = {}
    local last = IM.dateText(r.dy, r.dm, r.dd)
    local first = IM.dateText(r.sy, r.sm, r.sd)
    if first and last then parts[#parts + 1] = tr("UI_ZeD_Mem_Span", first, last)
    elseif last then parts[#parts + 1] = last end
    local d = IM.days(r)
    if d then parts[#parts + 1] = IM.daysText(d) end
    local town = IM.townName(r)
    if town then parts[#parts + 1] = town end
    return table.concat(parts, " | ")
end

-- a stable number from a name (the same name, the same number), kept small for Kahlua's arithmetic
function IM.hash(s)
    s = tostring(s or "")
    local h = 7
    for i = 1, #s do
        h = h * 31 + (string.byte(s, i) or 0)
        h = mod(h, 1000003)
    end
    return h
end
-- which of n wordings a fact gets (1 to n), salted per fact so the facts do not all move together
local function pick(r, salt, n)
    return mod(IM.hash(tostring(r.name) .. salt), n) + 1
end

-- each sentence, he then she (both keys written out, so the translation guard sees them)
local OB = {
    Job1 = { "UI_ZeD_Mem_Ob_Job1_M", "UI_ZeD_Mem_Ob_Job1_F" }, Job2 = { "UI_ZeD_Mem_Ob_Job2_M", "UI_ZeD_Mem_Ob_Job2_F" },
    NoJob = { "UI_ZeD_Mem_Ob_NoJob_M", "UI_ZeD_Mem_Ob_NoJob_F" },
    Days1 = { "UI_ZeD_Mem_Ob_Days1_M", "UI_ZeD_Mem_Ob_Days1_F" }, Days2 = { "UI_ZeD_Mem_Ob_Days2_M", "UI_ZeD_Mem_Ob_Days2_F" },
    DayOne = { "UI_ZeD_Mem_Ob_DayOne_M", "UI_ZeD_Mem_Ob_DayOne_F" }, DayNone = { "UI_ZeD_Mem_Ob_DayNone_M", "UI_ZeD_Mem_Ob_DayNone_F" },
    Died = { "UI_ZeD_Mem_Ob_Died_M", "UI_ZeD_Mem_Ob_Died_F" }, DiedNoTown = { "UI_ZeD_Mem_Ob_DiedNoTown_M", "UI_ZeD_Mem_Ob_DiedNoTown_F" },
    Fall = { "UI_ZeD_Mem_Ob_Fall_M", "UI_ZeD_Mem_Ob_Fall_F" }, Infected = { "UI_ZeD_Mem_Ob_Infected_M", "UI_ZeD_Mem_Ob_Infected_F" },
    Kills1 = { "UI_ZeD_Mem_Ob_Kills1_M", "UI_ZeD_Mem_Ob_Kills1_F" }, Kills2 = { "UI_ZeD_Mem_Ob_Kills2_M", "UI_ZeD_Mem_Ob_Kills2_F" },
    KillOne = { "UI_ZeD_Mem_Ob_KillOne_M", "UI_ZeD_Mem_Ob_KillOne_F" }, KillNone = { "UI_ZeD_Mem_Ob_KillNone_M", "UI_ZeD_Mem_Ob_KillNone_F" },
    Fav = { "UI_ZeD_Mem_Ob_Fav_M", "UI_ZeD_Mem_Ob_Fav_F" },
    Skill1 = { "UI_ZeD_Mem_Ob_Skill1_M", "UI_ZeD_Mem_Ob_Skill1_F" }, Skill2 = { "UI_ZeD_Mem_Ob_Skill2_M", "UI_ZeD_Mem_Ob_Skill2_F" },
    Books = { "UI_ZeD_Mem_Ob_Books_M", "UI_ZeD_Mem_Ob_Books_F" }, Recipes = { "UI_ZeD_Mem_Ob_Recipes_M", "UI_ZeD_Mem_Ob_Recipes_F" },
    Fish = { "UI_ZeD_Mem_Ob_Fish_M", "UI_ZeD_Mem_Ob_Fish_F" },
}
local function say(r, what, ...)
    return tr(OB[what][(r.fem == 1) and 2 or 1], ...)
end

-- sentences joined into a paragraph: a space after a sentence, none after one ending in a CJK or Thai mark
local function join(list)
    local out = ""
    for i, s in ipairs(list) do
        if i > 1 then
            local prev = list[i - 1]
            local c = string.byte(prev, #prev) or 0
            if c < 0x0E00 then out = out .. " " end
        end
        out = out .. s
    end
    return out
end

-- the first paragraph: who, how long, where and how it ended
local function who(r)
    local s = {}
    if r.profId == "base:unemployed" then s[#s + 1] = say(r, "NoJob", r.name)
    elseif r.prof then s[#s + 1] = say(r, pick(r, "job", 2) == 1 and "Job1" or "Job2", r.name, r.prof) end
    local d = IM.days(r)
    if d then
        if d >= 2 then s[#s + 1] = say(r, pick(r, "days", 2) == 1 and "Days1" or "Days2", d)
        elseif d == 1 then s[#s + 1] = say(r, "DayOne")
        else s[#s + 1] = say(r, "DayNone") end
    end
    local date, town = IM.dateText(r.dy, r.dm, r.dd), IM.townName(r)
    if date and town then s[#s + 1] = say(r, "Died", date, town)
    elseif date then s[#s + 1] = say(r, "DiedNoTown", date) end
    if r.fall == 1 then s[#s + 1] = say(r, "Fall") end
    if r.inf == 1 then s[#s + 1] = say(r, "Infected") end
    return s
end

-- the second: the kills
local function kills(r)
    local s = {}
    local n = r.kills
    if type(n) == "number" then
        if n == 0 then s[#s + 1] = say(r, "KillNone")
        elseif n == 1 then s[#s + 1] = say(r, "KillOne")
        else
            s[#s + 1] = say(r, pick(r, "kills", 2) == 1 and "Kills1" or "Kills2", n)
            local top = r.kinds and r.kinds[1]
            -- (QA Dec 1: the catch-all kind read as a person, "Other accounted for ...": only a named kind is told)
            if top and top.n > 0 and top.k ~= "Other" then s[#s + 1] = tr("UI_ZeD_Mem_Ob_KindShare", IM.kindName(top.k), top.n) end
        end
    end
    if r.fav then s[#s + 1] = say(r, "Fav", r.fav) end
    return s
end

-- the third: what they learned
local function learned(r)
    local s = {}
    for _, sk in ipairs(r.skills or {}) do
        if not sk.pas then
            s[#s + 1] = say(r, pick(r, "skill", 2) == 1 and "Skill1" or "Skill2", sk.n, sk.l)
            break
        end
    end
    local books = (r.books or 0) + (r.lit or 0)
    if books >= 2 then s[#s + 1] = say(r, "Books", books) end
    if (r.recipes or 0) >= 2 then s[#s + 1] = say(r, "Recipes", r.recipes) end
    if (r.fish or 0) >= 2 then s[#s + 1] = say(r, "Fish", r.fish) end
    return s
end

--- The obituary: its paragraphs (only facts the report holds; an empty list when it holds none).
function IM.obituary(r)
    local out = {}
    for _, part in ipairs({ who(r), kills(r), learned(r) }) do
        if #part > 0 then out[#out + 1] = join(part) end
    end
    return out
end

--- The Life Facts label's rows: { k = "title" | "serving" | "thick" | "mid" | "rule" | "row" | "sub" | "foot",
--- label, value }.
function IM.facts(r)
    local rows = {}
    local function add(k, label, value) rows[#rows + 1] = { k = k, label = label, value = value } end
    add("title", tr("UI_ZeD_Mem_LifeFacts"))
    add("serving", tr("UI_ZeD_Mem_Serving"))
    add("thick")
    local d = IM.days(r)
    if d then add("row", tr("UI_ZeD_Mem_DaysSurvived"), tostring(d)) end
    local first, last = IM.dateText(r.sy, r.sm, r.sd), IM.dateText(r.dy, r.dm, r.dd)
    if first then add("sub", tr("UI_ZeD_Mem_FirstDay"), first) end
    if last then add("sub", tr("UI_ZeD_Mem_LastDay"), last) end
    add("mid")
    if type(r.kills) == "number" then
        add("row", tr("UI_ZeD_Mem_ZombiesKilled"), tostring(r.kills))
        for _, k in ipairs(r.kinds or {}) do add("sub", IM.kindName(k.k), tostring(k.n)) end
    end
    if r.survK then add("row", tr("UI_ZeD_Mem_SurvivorsKilled"), tostring(r.survK)) end
    if r.prof or r.traits then
        add("rule")
        if r.prof then add("row", tr("UI_ZeD_Mem_Profession"), r.prof) end
        if r.traits then
            add("row", tr("UI_ZeD_Mem_Traits"), "")
            for _, t in ipairs(r.traits) do add("sub", t, "") end
        end
    end
    if r.skills then
        add("rule")
        add("row", tr("UI_ZeD_Mem_Skills"), tr("UI_ZeD_Mem_Level"))
        for _, sk in ipairs(r.skills) do add("sub", sk.n, tostring(sk.l)) end
    end
    add("rule")
    if r.recipes then add("row", tr("UI_ZeD_Mem_Recipes"), tostring(r.recipes)) end
    if r.books or r.lit then
        add("row", tr("UI_ZeD_Mem_Books"), tostring((r.books or 0) + (r.lit or 0)))
        if r.books then add("sub", tr("UI_ZeD_Mem_SkillBooks"), tostring(r.books)) end
        if r.lit then add("sub", tr("UI_ZeD_Mem_OtherReading"), tostring(r.lit)) end
    end
    if r.fav then add("row", tr("UI_ZeD_Mem_FavWeapon"), r.fav) end
    if r.fish then add("row", tr("UI_ZeD_Mem_Fish"), tostring(r.fish)) end
    if r.weight then add("row", tr("UI_ZeD_Mem_Weight"), tr("UI_ZeD_Identity_WeightKg", r.weight)) end
    local town = IM.townName(r)
    if town then add("row", tr("UI_ZeD_Mem_Place"), town)
    elseif r.x and r.y then add("row", tr("UI_ZeD_Mem_Place"), tr("UI_ZeD_Mem_Coords", r.x, r.y)) end
    if r.inf == 1 then add("row", tr("UI_ZeD_Mem_Infected"), getText("UI_Yes")) end
    add("thick")
    add("foot", tr("UI_ZeD_Mem_Foot"))
    -- (a rule with nothing under it before another rule: the second goes)
    local out = {}
    local RULES = { thick = true, mid = true, rule = true }
    for i, row in ipairs(rows) do
        local nxt = rows[i + 1]
        if not (RULES[row.k] and row.k ~= "thick" and nxt and RULES[nxt.k]) then out[#out + 1] = row end
    end
    return out
end

--- The whole report as plain text (the clipboard's): the name, the dates, the obituary, the Life Facts.
function IM.plainText(r)
    local lines = { tr("UI_ZeD_Mem_Title"), "", tostring(r.name or "") }
    local dl = IM.datesLine(r)
    if dl ~= "" then lines[#lines + 1] = dl end
    for _, p in ipairs(IM.obituary(r)) do
        lines[#lines + 1] = ""
        lines[#lines + 1] = p
    end
    lines[#lines + 1] = ""
    for _, row in ipairs(IM.facts(r)) do
        if row.k == "title" or row.k == "serving" or row.k == "foot" then
            lines[#lines + 1] = row.label
        elseif row.k == "row" or row.k == "sub" then
            local lead = (row.k == "sub") and "  " or ""
            local v = row.value or ""
            lines[#lines + 1] = lead .. row.label .. ((v ~= "") and (": " .. v) or "")
        elseif row.k == "thick" or row.k == "mid" then
            lines[#lines + 1] = "----------------"
        end
    end
    return table.concat(lines, "\n")
end

--- The list's second line for a report: "Burger Flipper | 24 days | 412 killed".
function IM.rowLine(r)
    local parts = {}
    if r.prof then parts[#parts + 1] = r.prof end
    local d = IM.days(r)
    if d then parts[#parts + 1] = IM.daysText(d) end
    if type(r.kills) == "number" then parts[#parts + 1] = tr("UI_ZeD_Mem_Killed", r.kills) end
    return table.concat(parts, " | ")
end

return IM
