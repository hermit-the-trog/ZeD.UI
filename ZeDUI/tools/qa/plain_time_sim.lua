-- ZeDUI/tools/qa/plain_time_sim.lua  (Dec 24 2026, Build; punch 359, the director's word): a span of time is the plain
-- time, "1:20", never a number and a letter or a cut word after it.
--   1. ZeD.hm (minutes to hours:minutes) and ZeD.ms (seconds to minutes:seconds), taken from shared/ZeD/Tr.lua.
--   2. Each place's own code, taken from its file and run with the English texts: what it writes.
--      (Limber Up's note: limberup_nutrition_sim. The flamethrower's lungs: v12_whole_sim. The Log's line: log_sim.)
--   3. The words: no removed key is named anywhere under 42/, no English text has a number with a cut time word, and in
--      every language a text drawn around a plain time has no unit after it and a text in words has the whole word.
--   4. The widths of the mod's own letters (42/media/fonts): the cell beside a cooking bar, the choices of a repeating
--      message on one row of the narrowest card, the marks under a fire's fuel, a weapon's swing on the half card, an
--      animal's Last milked and a drying rack's recipe on the half card.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/plain_time_sim.lua
local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]plain_time_sim%.lua$", "")
local LUA = ROOT .. "42/media/lua/"
local Z = LUA .. "client/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, d)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (d ~= nil and " (" .. tostring(d) .. ")" or "")) end
end
local function read(p) local f = assert(io.open(p, "rb"), p); local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local function cut(src, from, to, withEnd)
    local a = assert(src:find(from, 1, true), "not found: " .. from)
    local b, c = src:find(to, a, true)
    assert(b, "not found: " .. to)
    return src:sub(a, withEnd and c or b - 1)
end
local function fn(src, head) return cut(src, head, "\nend\n", true) end
-- the call or the brackets that hold words, whole: tr("KEY", ...)
local function call(src, words) return assert(src:match("([%w%.]*tr%b())", (assert(src:find(words, 1, true), words)) - 12), words) end

local TEXT = {}
local LANGS = {}
for l in ("AR CA CH CN CS DA DE EN ES ES_CL ES_MX FI FR HU ID IT JP KO NL NO PL PT PTBR RO RU TH TR UA"):gmatch("%S+") do
    local t = {}
    for k, v in read(LUA .. "shared/Translate/" .. l .. "/UI.json"):gmatch('"(UI_ZeD_[%w_]+)": "(.-)",?\n') do t[k] = v end
    LANGS[#LANGS + 1] = l
    TEXT[l] = t
end
local EN = TEXT.EN
local function tr(key, ...)
    local a = { ... }
    return ((EN[key] or key):gsub("%%(%d)", function(i) return tostring(a[tonumber(i)]) end):gsub("%%%%", "%%"))
end

-- ---------------------------------------------------------------------------
-- 1. THE TWO FUNCTIONS
-- ---------------------------------------------------------------------------
ZeD = { tr = tr, textCase = function(s) return s end, upper = function(s) return s end }
local TR = read(LUA .. "shared/ZeD/Tr.lua")
for _, n in ipairs({ "hm", "hmLeft", "ms", "msWords" }) do
    local src = n == "hmLeft" and TR:match("function ZeD%.hmLeft%(.- end\n") or TR:match("function ZeD%." .. n .. "%(.-\nend\n")
    check("Tr.lua has ZeD." .. n, src ~= nil)
    if src then assert(loadstring(src))() end
end
local function is(name, f, v, want)
    local ok, got = pcall(function() return ZeD[f](v) end)
    check(name, ok and got == want, got)
end
for _, c in ipairs({ { 0, "0:00" }, { nil, "0:00" }, { -5, "0:00" }, { 0.4, "0:00" }, { 0.5, "0:01" }, { 1, "0:01" }, { 9, "0:09" }, { 45, "0:45" }, { 59, "0:59" },
    { 59.4, "0:59" }, { 59.6, "1:00" }, { 60, "1:00" }, { 80, "1:20" }, { 605, "10:05" }, { 1999, "33:19" }, { 5999, "99:59" }, { 6000, "100:00" } }) do
    is("hm " .. tostring(c[1]), "hm", c[1], c[2])
end
-- (what is left rounds up: 0:00 is nothing left; a hair of the sum is let go)
for _, c in ipairs({ { 0, "0:00" }, { nil, "0:00" }, { -1, "0:00" }, { 0.2, "0:01" }, { 0.9, "0:01" }, { 1, "0:01" }, { 1.2, "0:02" }, { 59.4, "1:00" }, { 2000.0001, "33:20" },
    { 5999.99, "100:00" } }) do
    is("hmLeft " .. tostring(c[1]), "hmLeft", c[1], c[2])
end
for _, c in ipairs({ { 0, "0:00" }, { nil, "0:00" }, { -1, "0:00" }, { 8, "0:08" }, { 45, "0:45" }, { 59.4, "0:59" }, { 59.6, "1:00" }, { 60, "1:00" }, { 80, "1:20" },
    { 3599, "59:59" }, { 3600, "1:00:00" }, { 3900, "1:05:00" }, { 3909, "1:05:09" }, { 360000, "100:00:00" } }) do
    is("ms " .. tostring(c[1]), "ms", c[1], c[2])
end
-- (in words, for a line beside hours:minutes: seconds up to two minutes, a second begun is whole)
for _, c in ipairs({ { 0, "0 seconds" }, { nil, "0 seconds" }, { -3, "0 seconds" }, { 1, "1 second" }, { 46.2, "47 seconds" }, { 55, "55 seconds" }, { 90, "90 seconds" }, { 119, "119 seconds" }, { 119.5, "2 minutes" },
    { 120, "2 minutes" }, { 121, "2 minutes 1 second" }, { 200, "3 minutes 20 seconds" }, { 3600, "60 minutes" }, { 5999, "99 minutes 59 seconds" } }) do
    is("msWords " .. tostring(c[1]), "msWords", c[1], c[2])
end

-- ---------------------------------------------------------------------------
-- 2. EACH PLACE
-- ---------------------------------------------------------------------------
-- what src gives, run with the names in env and then the game's own
local function run(src, env, ...)
    local f = assert(loadstring(src))
    setfenv(f, setmetatable(env or {}, { __index = _G }))
    return f(...)
end
local function place(name, want, f)
    local ok, got = pcall(f)
    check(name, ok and got == want, tostring(got) .. ", not " .. want)
end
local function col() return { r = 1, g = 1, b = 1, a = 1 } end
local T = setmetatable({ px = function(v) return v end, fillBarH = 8, fontF1 = 1, fontF2 = 2, fontF3 = 3, fontF5 = 5 }, { __index = col })
ZeD.T, ZeD.TM = T, { MeasureStringX = function(_, _, s) return #s * 7 end, getFontHeight = function() return 13 end }
ZeD.colorBlend = col

-- a generator: the plate's pair of facts and the plain card's large time
do
    local P = read(Z .. "ObjectCardPower.lua")
    local function gen(name, d, pair, big, unit)
        place("generator, " .. name, pair, function()
            local out
            run(fn(P, "local function runTime(d)") .. cut(P, "    local left, inDays = runTime(d)\n    h = h", "\n    return h"),
                { d = d, h = 0, w = 0, x = 0, y = 0, UI = { pair = function(_, _, _, _, _, v) out = v; return 0 end } })
            return out
        end)
        place("generator, the plain card, " .. name, big .. " / " .. tostring(unit), function()
            local out
            run(fn(P, "local function runTime(d)") .. cut(P, "    local left, inDays = runTime(d)\n    y = y", "\n    })", true),
                { d = d, w = 0, x = 0, y = 0, st = {}, OP = { readout = function(_, _, _, _, s) out = s.cols[1]; return 0 end } })
            return out.big .. " / " .. tostring(out.unit)
        end)
    end
    local function d(on, fuel, total) return { on = on, fuel = fuel, total = total, base = total, max = 10 } end
    gen("33 hours", d(true, 10, 0.3), "33:20", "33:20", nil)
    gen("under ten hours, no 0 before it", d(true, 2, 0.21), "9:32", "9:32", nil)
    gen("under an hour", d(true, 0.225, 0.3), "0:45", "0:45", nil)
    gen("a part of a minute counts as one", d(true, 1.99, 1), "2:00", "2:00", nil)
    gen("the last drops, still running", d(true, 0.001, 1), "0:01", "0:01", nil)
    gen("more than 100 hours", d(true, 10, 0.08), "5 days", "5", "days")
    gen("empty", d(false, 0, 0.3), "0:00", "0:00", nil)
    gen("off with gas in it", d(false, 5, 0.3), "--:--", "--:--", nil)
end

-- a fire: the fuel's strip, its rows, the gas of a grill
do
    local F = read(Z .. "ObjectCardFire.lua")
    local drew = {}
    local function strip(fuel, max)
        drew = {}
        local card = { drawText = function(_, s) drew[#drew + 1] = s end }
        ZeD.Atoms = { drawFillBar = function() return true end, drawTextRight = function(_, s) drew[#drew + 1] = s end }
        ZeD.Help = { set = function(_, s) drew.help = s end }
        run(fn(F, "local function drawFuelStrip(") .. "\ndrawFuelStrip(card, 0, 0, 400, { fuel = fuel, max = max, lit = true })",
            { card = card, fuel = fuel, max = max, ZeD = ZeD, UI = { big = function(_, s) drew.big = s; return 60 end }, OC = { hm = function(v) return ZeD.hm(v) end } })
        return drew
    end
    place("fire, the time left", "1:20", function() return strip(80, 480).big end)
    place("fire, none left", "0:00", function() return strip(0, 480).big end)
    place("fire, about to go out", "0:01", function() return strip(0.3, 480).big end)
    place("fire, a long one", "10:05", function() return strip(605, 1440).big end)
    place("fire, what it holds", "of fuel | holds 8:00", function() return strip(80, 480)[1] end)
    place("fire, the bar's help line", "IGUI_GlobalObject_Fuel 1:20", function() return strip(80, 480).help end)
    place("fire, the strip's marks", "Now Full +2:00 +4:00 +6:00", function() local s = strip(80, 480); return table.concat({ s[2], s[3], s[4], s[5], s[6] }, " ") end)
    place("fire, marks at part hours", "+0:45 +1:30 +2:15", function() local s = strip(80, 180); return table.concat({ s[4], s[5], s[6] }, " ") end)
    local function row(n, dur)
        return run(cut(F, "local gain = r.count > 1 and", "\n") .. "\nreturn gain", { r = { count = n, dur = dur }, ZeD = ZeD, OC = { hm = function(v) return ZeD.hm(v) end } })
    end
    place("fuel, one piece", "+0:45", function() return row(1, 45) end)
    place("fuel, several", "+1:20 each", function() return row(2, 80) end)
    local _, times = F:gsub('"%+" %.%. ZeD%.hm%(', "")
    check("fuel, every gain is a plain time", times == 5, times)
    local GAS = cut(F, "local function gasText(d)", "\n\n") .. "\n"
    place("grill, the gas left", "12:30", function() return run(GAS .. "return gasText({ tank = true, fuel = 749.2 })") end)
    place("grill, no tank", "0:00", function() return run(GAS .. "return gasText({ tank = false, fuel = 750 })") end)
    place("grill, no unit on the plain card", "12:30 / nil", function()
        local c
        run(GAS .. cut(F, "    y = y + OP.readout(card, x, y, w, { cols = {\n        { label = ZeD.tr(\"UI_ZeD_Fire_GasLeft\")", "\n    } })", true),
            { x = 0, y = 0, w = 0, d = { tank = true, fuel = 750 }, OP = { readout = function(_, _, _, _, s) c = s.cols[1]; return 0 end } })
        return c.big .. " / " .. tostring(c.unit)
    end)
    place("grill, the plate's fact", "12:30", function()
        local out
        run(GAS .. (assert(F:match("y = y (%+ UI%.pair%(card, x, y, w, ZeD%.tr%(\"UI_ZeD_Fire_GasLeft\"%).-) %+ gap\n")):gsub("^%+ ", "local _ = ")),
            { x = 0, y = 0, w = 0, d = { tank = true, fuel = 750 }, UI = { pair = function(_, _, _, _, _, v) out = v; return 0 end } })
        return out
    end)
end

-- food: on a fire's card, in an oven's rows, the band of an item's card
do
    local env = function(left) return { left = left, p = 0.5, mode = "acc", rw = { left = left, mode = "warn", p = 0.5 } } end
    local C, A = read(Z .. "ObjectCards.lua"), read(Z .. "StationAppliance.lua")
    for _, c in ipairs({ { 12, "0:12" }, { 0, "0:00" }, { 80, "1:20" } }) do
        place("food on the fire, " .. c[1], c[2], function() return run(cut(C, "local ptxt = left and", "\n") .. "\nreturn ptxt", env(c[1])) end)
        place("food in the oven, " .. c[1], c[2], function() return run(cut(A, "local ptxt = rw.left and", "\n") .. "\nreturn ptxt", env(c[1])) end)
    end
    local function band(ct, toCook, toBurn)
        local said
        local f = { isCookable = function() return true end, isFrozen = function() return false end, getHeat = function() return 2 end, isBurnt = function() return false end,
            isCooked = function() return false end, getCookingTime = function() return ct end, getMinutesToCook = function() return toCook end, getMinutesToBurn = function() return toBurn end }
        run(cut(read(Z .. "ItemActionHooks.lua"), "local _cookTracked = {}", "-- The queue poll above is already") .. "\n_pollCooking()",
            { instanceof = function() return true end, _safeNotify = function(_, _, d) said = d.timeStr end,
              ZeD_CharacterWindow = { getWindow = function(pn) return pn == 0 and { _drawerItem = f } or nil end }, ZeD_WorldWindow = { getWindow = function() end } })
        return said
    end
    place("the item's band, cooking", "0:07", function() return band(3.2, 10, 20) end)
    place("the item's band, more than an hour", "1:35", function() return band(5, 100, 200) end)
    place("the item's band, burning", "0:08", function() return band(12, 10, 20) end)
    place("the item's band, past it", "0:00", function() return band(21, 10, 20) end)

    -- the line under an oven and a microwave
    local LINE = cut(A, "-- an oven timer", "\n\n") .. "\n" .. fn(A, "local function stateLine(st, r)") .. "\nreturn (stateLine(...))"
    local function line(kind, r)
        r.powered, r.temp = true, 200
        return run(LINE, { ST = { DOT = "|" }, DEG = " ", isCelsius = function() return true end, nearestIdx = function() return 1 end, MW_POWERS = {}, MW_POWER_TXT = { "High" } }, { kind = kind }, r)
    end
    place("oven, on", "UI_On  |  200 C  |  1:30 left", function() return line("stove", { on = true, timer = 1, left = 5400 }) end)
    place("oven, a minute begun is whole", "UI_On  |  200 C  |  0:24 left", function() return line("stove", { on = true, timer = 1, left = 1381 }) end)
    place("oven, set and off", "UI_Off  |  set to 200 C  |  Timer 0:45", function() return (line("stove", { on = false, timer = 1, left = 2700 }):gsub("|  [^|]*200 C", "|  set to 200 C")) end)
    place("microwave, on: in words, for the food under it counts hours and minutes", "IGUI_invpanel_Cooking  |  High  |  47 seconds left", function() return line("micro", { on = true, timer = 1, left = 47 }) end)
    place("microwave, minutes and seconds", "UI_Off  |  High  |  3 minutes 20 seconds set", function() return line("micro", { on = false, timer = 1, left = 200 }) end)
    place("microwave, a full hour", "UI_Off  |  High  |  60 minutes set", function() return line("micro", { on = false, timer = 1, left = 3600 }) end)
end

-- a craft's time, a drying rack's
do
    local C = cut(read(Z .. "CraftingCore.lua"), "    if rd.craftTime and rd.craftTime > 0 then", "\n    end\n", true)
    for _, c in ipairs({ { 80, "1:20" }, { 45.9, "0:45" }, { 60, "1:00" }, { 3900, "1:05:00" }, { 1, "0:01" } }) do
        place("craft time, " .. c[1] .. " seconds", c[2], function()
            local out
            run(C, { rd = { craftTime = c[1] }, chipX = 0, curY = 0, T = T, A = { drawBadge = function(_, s) out = s; return 30 end } })
            return out
        end)
    end
    local D = fn(read(Z .. "StationMachine.lua"), "local function durationText(sec)") .. "\nreturn durationText(...)"
    for _, c in ipairs({ { 0, "1 minute each" }, { 60, "1 minute each" }, { 1200, "20 minutes each" }, { 3600, "1 hour each" }, { 18000, "5 hours each" }, { 86400, "1 day each" }, { 172800, "2 days each" } }) do
        place("drying rack, " .. c[1] .. " seconds", c[2], function() return run(D, nil, c[1]) end)
    end
end

-- the Lifestyle: Hobbies workbench: the mod's minutes in ZeD's window (the window whole: lifestyle_workbench_sim)
do
    local W = read(Z .. "ModSupport/LifestyleHobbies_Workbench.lua")
    local src = fn(W, "function WB.minutes(ticks)") .. fn(W, "local function timeText(ticks)") .. "\nreturn timeText(...)"
    for _, c in ipairs({ { 8640, "~0:24" }, { 27000, "~1:15" }, { 100, "~0:01" } }) do
        place("Lifestyle's workbench, " .. c[1] .. " ticks", c[2], function()
            return run(src, { WB = {}, getText = function() return "min" end, getSandboxOptions = function() return { getDayLengthMinutes = function() return 60 end } end }, c[1])
        end)
    end
end

-- "... ago": an animal's page, the Mods screen, the staff's cards
do
    local A = cut(read(Z .. "AnimalsTab.lua"), "        local lastMilked = ad.getLastMilkedHours(animal)", "\n        end\n", true)
    for _, c in ipairs({ { 0.4, "within the hour" }, { 1.9, "1 hour ago" }, { 5, "5 hours ago" }, { 60, "60 hours ago" } }) do
        place("last milked, " .. c[1] .. " hours", c[2], function()
            local out
            run(A, { ad = { getLastMilkedHours = function() return c[1] end }, x = 0, curY = 0, w = 0, T = { sp = { scrollbarW = 14 } },
                ZeD = setmetatable({ Molecules = { getTabPad = function() return 8 end } }, { __index = ZeD }), drawTextRow = function(_, _, _, _, v) out = v; return 0 end })
            return out
        end)
    end
    local function ago(src, sec) return run(src, { MS = {}, F = {}, tr = tr, MONTHS = {}, getTimestamp = function() return 1000000000 end }, 1000000000 - sec) end
    local M = fn(read(Z .. "ZeD_ModScan.lua"), "function MS.ago(secs)") .. "\nreturn MS.ago(...)"
    for _, c in ipairs({ { 1800, "within the hour" }, { 3600, "1 hour ago" }, { 7199, "1 hour ago" }, { 7200, "2 hours ago" }, { 11000, "3 hours ago" }, { 86399, "23 hours ago" },
        { 86400, "yesterday" }, { 259200, "3 days ago" } }) do
        place("Mods screen, " .. c[1] .. " seconds", c[2], function() return ago(M, c[1]) end)
    end
    local S = fn(read(Z .. "ZeD_AdminCards.lua"), "function F.ago(sec)") .. "\nreturn F.ago(...)"
    for _, c in ipairs({ { 120, "2 minutes ago" }, { 720, "12 minutes ago" }, { 7199, "119 minutes ago" }, { 7200, "2 hours ago" }, { 172799, "47 hours ago" }, { 172800, "2 days ago" } }) do
        place("staff, " .. c[1] .. " seconds", c[2], function() return ago(S, c[1]) end)
    end
end

-- the staff's repeating message, a kicked player's screen, chat, PvP, the main menu, a weapon
local CHIPS = {}
do
    local A = read(Z .. "ZeD_AdminCards.lua")
    check("the word stands once after the choices", A:find('style = "text", text = tr("UI_ZeD_Adm_RepeatMin")', 1, true) ~= nil and EN.UI_ZeD_Adm_RepeatMin == "minutes")
    place("repeat every", "15 30 60 120", function()
        local ctls = {}
        run(cut(A, "    for _, m in ipairs(Adm.EVERY) do", "\n    end\n", true), { ctls = ctls, tr = tr, st = {}, M = {}, F = { gate = function(c) return c end }, Adm = { EVERY = { 15, 30, 60, 120 } } })
        for i, c in ipairs(ctls) do CHIPS[i] = c.text end
        return table.concat(CHIPS, " ")
    end)
    place("a repeating message", "every 15 minutes", function() return run("return " .. call(A, '"UI_ZeD_Adm_EveryN"'), { tr = tr, r = { every = 15 } }) end)
    place("leaving", "Leaving the server in 0:08.", function() return run("return " .. call(A, '"UI_ZeD_Adm_SeeLeaving"'), { tr = tr, left = 8 }) end)
    local C = read(Z .. "ZeD_Chat.lua")
    local a = call(C, '"UI_ZeD_Chat_Slow"')
    local b = call(C:sub((C:find('"UI_ZeD_Chat_Slow"', 1, true)) + 20), '"UI_ZeD_Chat_Slow"')
    for i, src in ipairs({ a, b }) do
        place("slow mode " .. i, "Slow mode: 0:45 before the next line", function() return run("return " .. src, { tr = tr, slow = 45, C = { slowLeft = function() return 45 end } }) end)
    end
    local S = cut(read(Z .. "ServerTab.lua"), "local val = (pv.left > 0)", "\n") .. "\nreturn val"
    place("PvP turning", "0:09", function() return run(S, { tr = tr, pv = { left = 9 } }) end)
    place("PvP not turning", "", function() return run(S, { tr = tr, pv = { left = 0 } }) end)
    local M = cut(read(Z .. "ZeD_MainMenu.lua"), 'rows[#rows + 1] = { "kv", ZeD.tr("UI_ZeD_MainMenu_AboutUptime")', "\n") .. "\nreturn rows[1][3]"
    place("uptime", "2:05", function() return run(M, { up = 125, rows = {}, T = T }) end)
    place("uptime under an hour", "0:07", function() return run(M, { up = 7, rows = {}, T = T }) end)
    -- (beside the date and time an account was last on, 12:40 would read as a time of day: in words, as "3 hours ago" is)
    local J = fn(read(Z .. "ZeD_MainMenuJoin.lua"), "local function playedLine(min)") .. "\nreturn playedLine(...)"
    for _, c in ipairs({ { nil, "Not played yet" }, { 0, "0 minutes played" }, { 1, "1 minute played" }, { 40, "40 minutes played" }, { 119, "119 minutes played" },
        { 120, "2 hours played" }, { 760, "12 hours played" }, { 6000, "100 hours played" } }) do
        place("time played " .. tostring(c[1]), c[2], function() return run(J, {}, c[1]) end)
    end
    check("the account's line asks playedLine", read(Z .. "ZeD_MainMenuJoin.lua"):find("local played = playedLine(acc:getTimePlayed())", 1, true) ~= nil)
    place("a weapon's swing", "1.35 seconds", function()
        return run("return " .. assert(read(Z .. "ItemFactsPanel.lua"):match('{label = ZeD%.tr%("UI_ZeD_Card_Swing"%),%s*value = (.-)},\n')), { swingTime = 1.35 })
    end)
end

-- ---------------------------------------------------------------------------
-- 3. THE WORDS
-- ---------------------------------------------------------------------------
local GONE = {}
for k in ([[ObjCard_Hours ObjCard_HoursMinutes ObjCard_Minutes ObjCard_MinLeft Appliance_MinLeft Appliance_MinShort ItemAct_MinutesShort
    Craft_TimeMinSec Craft_TimeSec Fire_Hrs Fire_ScaleHours PlainCard_HrsUnit Power_Hrs Srv_PvPLeft MainMenu_UptimeHours MainMenu_UptimeMinutes
    Adm_EveryMin Animals_HoursAgo Log_A_Repeat]]):gmatch("%S+") do GONE["UI_ZeD_" .. k] = 0 end
do
    local win = package.config:sub(1, 1) == "\\"
    local dir = (ROOT == "" and "" or ROOT) .. "42"
    local p = assert(io.popen(win and ('dir /s /b "' .. dir:gsub("/", "\\") .. '\\*.lua" "' .. dir:gsub("/", "\\") .. '\\*.json"')
        or ('find "' .. dir .. '" -name "*.lua" -o -name "*.json"')))
    local files = 0
    for path in p:lines() do
        files = files + 1
        for key in read(path):gmatch("UI_ZeD_[%w_]+") do if GONE[key] then GONE[key] = GONE[key] + 1 end end
    end
    p:close()
    check("the mod's files are read", files > 300, files)
    for k, n in pairs(GONE) do check("nothing names " .. k, n == 0, n) end
    local ctx = read(ROOT .. "ZeDUI/i18n/UI_ZeD.context.md")
    for k in pairs(GONE) do check("the translators' table has no row for " .. k, not ctx:find("`" .. k .. "`", 1, true)) end
end

-- the word straight after a number (%1 or digits), to the next space or stop; its letters may be of any script
local function unitsIn(text, only)
    local out = {}
    for num, word in text:gmatch("(%%?%d+)[ \194\160\226\128\175]*([^%s%p%d\194\226]*)") do
        if word ~= "" and (only == nil or num == only) then out[#out + 1] = word end
    end
    return out
end
local function set(s) local t = {}; for w in s:gmatch("%S+") do t[w] = true end; return t end
-- a time word cut short: in any language, and in each
local CUT = set("h H hr hrs Hrs min mins Min s S sec secs seg sek Sek Std d")
local CUTS = { DA = set("t T tim"), NO = set("t T tim"), FI = set("t pv"), NL = set("u"), PL = set("g godz"), TR = set("sa dk sn"), ID = set("j mnt dtk"), HU = set("ó p mp"),
    RU = set("ч мин с сек дн"), UA = set("год хв с дн"), TH = set("ชม"), CS = set("hod") }
-- a whole one, by how it begins
local WHOLE = { DA = "time minut sekund", NO = "time minutt sekund", FI = "tun minuut sekun", NL = "uur uren minu seconde", PL = "godzin minut sekund", TR = "saat dakika saniye",
    ID = "jam menit detik", HU = "óra perc másodperc", RU = "час минут секунд", UA = "годин хвилин секунд", TH = "ชั่วโมง นาที วินาที", CS = "hodin minut sekund vteřin",
    DE = "Stunde Minute Sekunde", FR = "heure minute seconde", IT = "or minut second", RO = "or minut secund", PT = "hora minuto segundo", PTBR = "hora minuto segundo",
    CA = "hor minut segon", ES = "hora minuto segundo", AR = "hora minuto segundo", ES_CL = "hora minuto segundo", ES_MX = "hora minuto segundo", EN = "hour minute second",
    JP = "時間 分 秒", KO = "시간 분 초", CN = "小时 分 秒", CH = "小時 分 秒" }
local function isCut(lang, w) return CUT[w] or (CUTS[lang] and CUTS[lang][w]) or false end
local function isUnit(lang, w)
    if isCut(lang, w) then return true end
    for stem in WHOLE[lang]:gmatch("%S+") do if w:sub(1, #stem) == stem then return true end end
    return false
end
check("the reader of units finds them", isUnit("RU", unitsIn("Ещё %1 мин.")[1]) and isUnit("JP", unitsIn("残り%1分")[1]) and isCut("DA", unitsIn("%1t siden")[1])
    and isUnit("FR", unitsIn("%1 heures")[1]) and not isUnit("EN", unitsIn("%1 left")[1]) and #unitsIn("noch %1") == 0)

-- in English: no number and a cut time word, in any text (a distance and the watch's printed -1H +1H are not spans)
local NOT_TIME = { UI_ZeD_Map_AwayM = true, UI_ZeD_Watch_SetHint = true }
for k, v in pairs(EN) do
    if not NOT_TIME[k] then
        local bad = nil
        for _, w in ipairs(unitsIn(v)) do if CUT[w] or w == "m" or w == "M" then bad = w end end
        if bad then check("EN " .. k .. " has a cut time word", false, v) end
    end
end

-- texts around a plain time, and which number it is: no unit after it or before it ("minutes: 1:20"), in any language
local SPAN = { Appliance_Left = 1, Appliance_Set = 1, Appliance_TimerMin = 1, Fire_OfFuelHolds = 1, Fire_GainEach = 1, Adm_SeeLeaving = 1, Chat_Slow = 1,
    LimberUp_Step = 3, LimberUp_Top = 1 }
for _, l in ipairs(LANGS) do
    for k, n in pairs(SPAN) do
        local v = TEXT[l]["UI_ZeD_" .. k]
        if v then
            local bad = nil
            for _, w in ipairs(unitsIn(v, "%" .. n)) do if isUnit(l, w) then bad = w end end
            local before = v:match("([^%s%p]+):? ?%%" .. n)
            if before and isUnit(l, before) then bad = before end
            check(l .. " " .. k .. ": the plain time stands alone", bad == nil, v)
        end
    end
end

-- texts in words (English names hours, minutes, seconds or days): the whole word in every language, after the number and
-- anywhere else in the text ("%1 real hours"). Russian, Ukrainian, Polish, Czech and Romanian bend the word by the
-- count, which one text can't follow: theirs take a form that holds for every count ("przed %1 godzinami", "около %1
-- часов назад") or put the word before the number ("dní/kus: %1")
local ALONE = { RU = set("ч мин сек дн"), UA = set("год хв сек дн"), PL = set("godz min sek"), CS = set("hod min sek"), RO = set("min sec"), FI = set("min pv"),
    DE = set("Std min Min Sek"), TH = set("ชม"), TR = set("dk sn"), ID = set("mnt dtk"), DA = set("min sek"), NO = set("min sek"), FR = set("min sec") }
local timedN = 0
for k, v in pairs(EN) do
    local timed = false
    for w in v:lower():gmatch("%a+") do if w:find("^days?$") or w:find("^hours?$") or w:find("^minutes?$") or w:find("^seconds?$") then timed = true end end
    if timed then
        timedN = timedN + 1
        for _, l in ipairs(LANGS) do
            local s = TEXT[l][k]
            if s then
                local bad = nil
                for _, w in ipairs(unitsIn(s)) do if isCut(l, w) then bad = w end end
                for w in s:gmatch("[^%s%p%d]+") do if ALONE[l] and ALONE[l][w] then bad = w end end
                check(l .. " " .. k:sub(8) .. ": the whole word", bad == nil, s)
            end
        end
    end
end
check("the texts that name a time are found", timedN > 60, timedN)
for _, l in ipairs(LANGS) do
    for k in pairs(set("Machine_MinEachOne ModScan_AgoHourOne Card_SwingSeconds Log_A_RepeatEvery")) do
        check(l .. " " .. k .. " is in its own words", (TEXT[l]["UI_ZeD_" .. k] or "") ~= "")
    end
end

-- an "... ago" text inside the text around it: no word twice running ("visto há há 3 horas")
for _, l in ipairs(LANGS) do
    for around, agos in pairs({ Adm_LastHere = "Adm_AgoNow Adm_AgoMin Adm_AgoHours Adm_AgoDays",
        Mods_WsUpdatedAgo = "ModScan_AgoHour ModScan_AgoHourOne ModScan_AgoHours ModScan_AgoYesterday ModScan_AgoDays" }) do
        for ago in agos:gmatch("%S+") do
            local inner = (TEXT[l]["UI_ZeD_" .. ago]:gsub("%%1", "3"))
            local s = (TEXT[l]["UI_ZeD_" .. around]:gsub("%%1", function() return inner end))
            local last, twice = nil, false
            for w in s:gmatch("%S+") do if w == last then twice = true end; last = w end
            check(l .. " " .. around .. " around " .. ago .. ": no word twice", not twice, s)
        end
    end
end
-- the hour gone by is not told with the words of the hour to come (entro, dans, belül, dalam, w ciągu: "within")
for l, w in pairs({ IT = "entro", FR = "dans", HU = "belül", ID = "dalam", PL = "w ciągu" }) do
    check(l .. " ModScan_AgoHour: the hour gone by", not TEXT[l].UI_ZeD_ModScan_AgoHour:find(w, 1, true), TEXT[l].UI_ZeD_ModScan_AgoHour)
end
-- the broadcast's day: "days left: 3", since "in days: 3" is no phrase in either
check("RU Hidden_InDays: days left", TEXT.RU.UI_ZeD_Hidden_InDays == "Осталось дней: %1", TEXT.RU.UI_ZeD_Hidden_InDays)
check("UA Hidden_InDays: days left", TEXT.UA.UI_ZeD_Hidden_InDays == "Залишилося днів: %1", TEXT.UA.UI_ZeD_Hidden_InDays)

-- ---------------------------------------------------------------------------
-- 4. THE WIDTHS
-- ---------------------------------------------------------------------------
local function face(name)
    local w = {}
    for l in io.lines(ROOT .. "42/media/fonts/" .. name .. ".fnt") do
        local id, adv = l:match("^char id=(%d+).-xadvance=(%d+)")
        if id then w[tonumber(id)] = tonumber(adv) end
    end
    return w
end
local function code(ch)
    local a, b, c = ch:byte(1, 3)
    if a < 0x80 then return a end
    if a < 0xE0 then return (a - 0xC0) * 64 + (b - 0x80) end
    return (a - 0xE0) * 4096 + (b - 0x80) * 64 + (c - 0x80)
end
local function measure(w, s)
    local n = 0
    for ch in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + (w[code(ch)] or 13) end
    return n
end
-- (the narrowest card: 480 units of window at small text, 552 at large, less 12 on each side)
for _, z in ipairs({ { "small", 1, "", 26, 456 }, { "large", 1.15, "Lg", 30, 528 } }) do
    local name, sc, lg = z[1], z[2], z[3]
    local F2, F3, F5 = face("body" .. lg), face("stat" .. lg), face("title" .. lg)
    local px = function(v) return math.floor(v * sc + 0.5) end
    check(name .. ": 10:05 fits the cell beside a cooking bar", measure(F3, "10:05") <= px(40), measure(F3, "10:05"))
    -- the real layout of the staff's row, with the tick before the choices and Send after them
    local A = read(Z .. "ZeD_AdminCards.lua")
    local tm = { MeasureStringX = function(_, f, s) return measure(f, s) end, getFontHeight = function() return 13 end }
    local function rows(texts, l, word)
        local ctls = { { style = "tick", text = TEXT[l or "EN"].UI_ZeD_Adm_RepeatEvery } }
        for _, s in ipairs(texts) do ctls[#ctls + 1] = { style = "chip", text = s } end
        if word then ctls[#ctls + 1] = { style = "text", text = TEXT[l or "EN"].UI_ZeD_Adm_RepeatMin } end
        ctls[#ctls + 1] = { text = TEXT[l or "EN"].UI_ZeD_Adm_Send, push = true }
        local F = {}
        run(fn(A, "function F.ctlSize(c)") .. fn(A, "function F.flowLayout(win, it, w)"),
            { F = F, px = px, GAP = 6, D = { chipW = function(s) return measure(F3, s) + px(16) end, chipH = function() return 20 end },
              ZeD = { T = { fontF2 = F2, fontF3 = F3, buttonH = z[4], checkboxSz = px(13) }, TM = tm, Molecules = { buttonW = function(s) return measure(F2, s) + 2 * px(14) end } } })
        F.flowLayout(nil, { ctls = ctls }, z[5])
        local n, y = 1, ctls[1].dy + ctls[1].h / 2
        for _, c in ipairs(ctls) do if c.dy > y then n, y = n + 1, c.dy + c.h / 2 end end
        return n
    end
    check(name .. ": Repeat every, its four choices, their word and Send are one row", #CHIPS == 4 and rows(CHIPS, "EN", true) == 1, #CHIPS == 4 and rows(CHIPS, "EN", true))
    for _, l in ipairs(LANGS) do
        local now, was = rows(CHIPS, l, true), rows({ "0:15", "0:30", "1:00", "2:00" }, l)
        check(name .. " " .. l .. ": the row of choices is no taller than with 0:15 to 2:00", now <= was, now .. " rows, " .. was)
    end
    check(name .. ": in words they would not be", rows({ "15 minutes", "30 minutes", "60 minutes", "120 minutes" }) > 1)
    for _, l in ipairs(LANGS) do
        local half = measure(F5, "+10:00") / 2
        local a, b = measure(F5, TEXT[l].UI_ZeD_Fire_ScaleNow or ""), measure(F5, TEXT[l].UI_ZeD_Fire_ScaleFull or "")
        check(name .. " " .. l .. ": the fuel strip's marks clear Now and Full", math.max(a, b) + px(4) <= z[5] / 4 - half, a .. " " .. b)
    end
end

-- a weapon's swing on the half card (220 units), with the card's scrollbar: the label whole and the time beside it, one
-- line, in every language that uses these letters
do
    local ROW = fn(read(Z .. "Molecules.lua"), "function ZeD.Molecules.drawFactsRow(") .. "\nreturn ZeD.Molecules.drawFactsRow(panel, 0, 0, w, label, value)"
    for _, z in ipairs({ { "small", 1, "", 182 }, { "large", 1.15, "Lg", 209 } }) do
        local F1, F4 = face("sec" .. z[3]), face("head" .. z[3])
        for _, l in ipairs(LANGS) do
            local label, value = TEXT[l].UI_ZeD_Card_Swing, (tostring(TEXT[l].UI_ZeD_Card_SwingSeconds):gsub("%%1", "1.35"))
            local ours = true
            for ch in (label .. value):gmatch("[%z\1-\127\194-\244][\128-\191]*") do if not F4[code(ch)] then ours = false end end
            if ours then
                local drew = {}
                local TT = setmetatable({ px = function(v) return math.floor(v * z[2] + 0.5) end, fontF1 = F1, fontF4 = F4, fontF1H = 12, fontF4H = 16 }, { __index = col })
                local env = { panel = setmetatable({ drawText = function(_, s, x, y) drew[#drew + 1] = { s, y } end }, { __index = function() return function() end end }),
                    w = z[4], label = label, value = value, _statClassMark = function() end, _resolveStatValColor = col,
                    ZeD = { T = TT, Molecules = {}, TM = { MeasureStringX = function(_, f, s) return measure(f, s) end, getFontHeight = function() return 12 end },
                        Atoms = { truncateText = function(s, f, room) return measure(f, s) <= room and s or "cut" end } } }
                local ok, e = pcall(run, ROW, env)
                check(z[1] .. " " .. l .. ": a weapon's swing is one line on the half card", ok and #drew == 2 and drew[1][1] == label and drew[2][1] == value
                    and math.abs(drew[1][2] - drew[2][2]) < 8, ok and label .. " " .. value or e)
            end
        end
    end
end

-- a microwave's line: whole on one row of the full card, and on the half card (220 units, with the scrollbar and the
-- mark) the time under the rest, each row whole; it stays so while the time runs down
do
    local A = read(Z .. "StationAppliance.lua")
    local SRC = cut(A, "-- an oven timer", "\n\n") .. "\n" .. fn(A, "local function stateLine(st, r)") .. cut(A, "local LONG_S", "\n") .. "\n" .. fn(A, "local function stateLines(st, r, room)") .. "\nreturn stateLines(...)"
    for _, z in ipairs({ { "small", 1, "", 220, 456 }, { "large", 1.15, "Lg", 253, 524 } }) do
        local F2 = face("body" .. z[3])
        local less = math.floor(34 * z[2] + 0.5)
        for _, l in ipairs(LANGS) do
            local function ltr(key, ...)
                local a = { ... }
                local t = TEXT[l][key] or (key == "IGUI_invpanel_Cooking" and ({ ES = "Cocinándose", PL = "Przygotowywanie", FI = "Ruoanlaitto", DA = "Madlavning" })[l]) or EN[key] or "Cooking"
                return (t:gsub("%%(%d)", function(i) return tostring(a[tonumber(i)]) end))
            end
            local tr0, tm0 = ZeD.tr, ZeD.TM
            ZeD.tr, ZeD.TM = ltr, { MeasureStringX = function(_, _, s) return measure(F2, s) end }
            local function at(on, left, room)
                local ok, _, one, two = pcall(run, SRC, { ST = { DOT = "|" }, nearestIdx = function() return 1 end, MW_POWERS = {}, MW_POWER_TXT = { "UI_ZeD_Appliance_PowerMedLo" } },
                    { kind = "micro" }, { powered = true, on = on, timer = 1, left = left, temp = 100 }, room)
                return ok and one, two
            end
            local ours = true
            for ch in (at(true, 620, 9999) or "?"):gmatch("[%z\1-\127\194-\244][\128-\191]*") do if not F2[code(ch)] then ours = false end end
            if ours then
                for _, on in ipairs({ true, false }) do
                    local one, two = at(on, 620, z[5] - less)
                    check(z[1] .. " " .. l .. ": the microwave's line is one row on the full card", one and not two, one)
                    one, two = at(on, 620, z[4] - less)
                    check(z[1] .. " " .. l .. ": and whole on the half card", one and two and measure(F2, one) <= z[4] - less and measure(F2, two) <= z[4] - math.floor(14 * z[2] + 0.5),
                        tostring(one) .. " / " .. tostring(two) .. " " .. measure(F2, two or "") .. " of " .. (z[4] - less))
                    local same = true
                    for left = 1, 620, 7 do local _, t = at(on, left, z[4] - less); if (t ~= nil) ~= (two ~= nil) then same = false end end
                    check(z[1] .. " " .. l .. ": the same number of rows all the time", same)
                end
            end
            ZeD.tr, ZeD.TM = tr0, tm0
        end
    end
end

-- an animal's Last milked and a drying rack's recipe on the half card (220 units, the page's scrollbar over its end), by
-- their own code: no words past the scrollbar or over the label, a value with no room beside the label is under it, and
-- a recipe's name cut short is whole in the help line
do
    local A = read(Z .. "AnimalsTab.lua")
    local MILK = "local VITAL_ROW_H = 22\n" .. fn(A, "local function drawTextRow(") .. cut(A, "        local lastMilked = ad.getLastMilkedHours(animal)", "\n        end\n", true) .. "\nreturn curY"
    local M = read(Z .. "StationMachine.lua")
    local RACK = fn(M, "local function durationText(sec)") .. fn(M, "local function label(") .. cut(M, "    -- RECIPE line\n", "    cy = cy + rowH + gap\n")
    local TRUNC = fn(read(Z .. "CraftingCore.lua"), "function CC.truncText(str, font, maxW)")
    local NAME = "Dry Large Leather"
    for _, z in ipairs({ { "small", 1, "" }, { "large", 1.15, "Lg" } }) do
        local F1, F2, F3 = face("sec" .. z[3]), face("body" .. z[3]), face("stat" .. z[3])
        local px = function(v) return math.floor(v * z[2] + 0.5) end
        local TT = setmetatable({ px = px, fontF1 = F1, fontF2 = F2, fontF3 = F3, sp = { scrollbarW = px(14) } }, { __index = col })
        local tm = { MeasureStringX = function(_, f, s) return measure(f, s) end, getFontHeight = function() return 12 end }
        local card, bar = px(220), px(14)
        for _, l in ipairs(LANGS) do
            local lt = function(key, ...)
                local a = { ... }
                return ((TEXT[l][key] or key):gsub("%%(%d)", function(i) return tostring(a[tonumber(i)]) end))
            end
            local CC = {}
            run(TRUNC, { CC = CC, ZeD = { TM = tm } })
            local Zl = { T = TT, TM = tm, tr = lt, textCase = function(s) return s end, CraftingCore = CC,
                Molecules = { getTabPad = function() return px(8) end },
                Atoms = { truncateText = function(s, f, room) return measure(f, s) <= room and s or "..." end } }
            -- (a language ZeD's letters lack is drawn with the game's own, whose widths are not known here)
            local ours = true
            for ch in (TEXT[l].UI_ZeD_Machine_Recipe .. TEXT[l].UI_ZeD_Machine_DaysEach):gmatch("[%z\1-\127\194-\244][\128-\191]*") do if not F1[code(ch)] then ours = false end end
            for _, h in ipairs({ 0.4, 1.5, 5, 30 }) do
                for _, w in ipairs({ card, px(456) }) do
                    local drew = {}
                    local ok, y = pcall(run, MILK, { panel = { drawText = function(_, s, x, yy, _, _, _, _, f) drew[#drew + 1] = { s = s, x = x, y = yy, r = x + measure(f, s) } end },
                        tc = function(s) return s end, x = px(8), curY = 0, w = w - 2 * px(8), T = TT, ZeD = Zl, ad = { getLastMilkedHours = function() return h end } })
                    local a, b = drew[1], drew[2]
                    local name = z[1] .. " " .. l .. ": Last milked " .. h .. " hours" .. (w == card and "" or ", the wide card")
                    check(name .. " ends before the scrollbar", ok and b.r <= w - bar, ok and b.s .. " ends at " .. b.r .. " of " .. w - bar or y)
                    if ok then
                        check(name .. " is clear of its label, the row as tall as it is", (b.y == a.y and b.x > a.r and y == px(22)) or (b.y == a.y + px(22) and y == 2 * px(22)), b.x .. " " .. y)
                        if ours then check(name .. " is whole", b.s ~= "...", b.s) end
                        if l == "EN" or w ~= card then check(name .. " is one row", y == px(22), y) end
                        if l == "EN" and w ~= card then check(name .. " starts where the other rows' values do", b.x == px(8) + px(100), b.x) end
                    end
                end
            end
            for _, sec in ipairs({ 86400, 172800, 604800, 3600, 43200, 60, 1200 }) do
                local drew, help = {}, nil
                Zl.Help = { set = function(_, s) help = s end }
                Zl.Atoms.drawTextRight = function(_, s, r) drew.time, drew.timeX = s, r - measure(F1, s) end
                local iw = px(220) - 2 * px(10)
                local ok, e = pcall(run, RACK, { panel = { drawText = function(_, s, x, _, _, _, _, _, f) if f == F2 then drew.name, drew.r = s, x + measure(f, s) end end },
                    ZeD = Zl, T = TT, A = Zl.Atoms, tm = tm, lx = px(10), rx = px(10) + iw, iw = iw, cy = 0, rowH = px(22),
                    d = { recipe = { getTranslationName = function() return NAME end }, time = sec }, call = function(o, m) return o[m](o) end, hov = function() return true end })
                local name = z[1] .. " " .. l .. ": a rack's recipe, " .. sec .. " seconds"
                check(name .. ": it is drawn", ok, e)
                if ours then check(name .. ": the name is clear of the time", ok and drew.r <= drew.timeX, ok and drew.name .. " ends at " .. drew.r .. ", " .. drew.time .. " starts at " .. drew.timeX or e) end
                check(name .. ": a name cut short is whole in the help line", ok and (drew.name == NAME or help == NAME .. " " .. drew.time), help)
                -- (the base game's racks take 1, 2 or 7 days)
                if ours and sec >= 86400 then check(name .. ": three letters of the name at the least", ok and #drew.name >= 6, drew.name) end
            end
        end
    end
end

print("plain_time_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
