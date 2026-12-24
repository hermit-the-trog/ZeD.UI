-- ZeDUI/tools/qa/guide_pages_sim.lua  (Dec 23 2026, Build; punch 353, B3)
-- Every page of the Survival Guide as a book stays on its page: with Large text the last lines and the caption of Skill
-- Books' Occupations page stood under the foot, on the page number and past the paper. The real
-- ZeD_SurvivalGuideBook.lua lays the whole book out in every language, at both text sizes, in the keyboard's and the
-- pad's wording, with the game's own occupations, traits, skills and crops in its rules tables, and every page of it is
-- drawn on a recording panel.
--   FOOT    no word, box or picture under the foot of the text, on any page (the page number has its own place under it)
--   SIDES   no word past the sides of the text: a long title over a table shrinks to its bar
--   WHOLE   every row of every rules table is printed once, in order, the notes too; a part after the first says
--           "continued", and no part is without a row
--   FACES   a topic with rules still starts a left-hand page, its first rules page facing it
-- What it can't show: the real drawing, and a letter the faces lack (counted wide). Chinese, Japanese, Korean and Thai
-- never see the book (ZeD_SurvivalGuide.lua, NO_BOOK_LANGS), so they are left out.
-- The game's stand-ins and the book's words come from guide_contents_sim.lua, read up to its checks, so they never drift.
-- Run from the repo root:  lua51 ZeDUI/tools/qa/guide_pages_sim.lua   (GUIDE_PAGES=EN one language, with each rules
-- page's foot). It prints FAIL lines and a last line "guide_pages_sim: N checks, M failed", and exits 1 if any failed.

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]guide_pages_sim%.lua$", "")
local PZ = "E:/Project Zomboid/steamapps/common/ProjectZomboid/media/"
local ONLY = os.getenv("GUIDE_PAGES")
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end
local function readFile(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a"); f:close()
    return (s:gsub("\r\n", "\n"))
end

-- the stand-ins and the real book in a language
local src = assert(readFile(ROOT .. "ZeDUI/tools/qa/guide_contents_sim.lua"))
local cut = assert(src:find("\nlocal function spreadOf", 1, true), "guide_contents_sim.lua lost its mark")
src = (src:sub(1, cut - 1):gsub("local ROOT = [^\n]*", "local ROOT = ...", 1))
    .. "\nreturn { book = realBook, measure = measureCp, setText = setText, new = newBook, langs = LANGS, game = haveGame,"
    .. " logs = logs, sections = function(s) SECTIONS = s end, pad = function(p) onPad = p end, json = readJson,"
    .. " words = function(code) if code == 'EN' then cur = EN else cur = {}; readJson(ROOT .. '42/media/lua/shared/Translate/' .. code .. '/UI.json', cur) end end }"
local S = assert(loadstring(src, "@guide_contents_sim.lua"))(ROOT)
ZeD.Compat = { videoEffectsOn = function() return false end }

-- ---------------------------------------------------------------------------
-- THE RULES' TABLES as ZeD_SurvivalGuide.lua makes them, from the game's own scripts and translations
-- ---------------------------------------------------------------------------
-- (a skill's name is IGUI_perks_ and the word PerkFactory gives it; these differ from the skill's id)
local PERK = { Woodwork = "Carpentry", PlantScavenging = "Foraging", Lightfoot = "Lightfooted", Sneak = "Sneaking" }
local function defs(file)
    local out = {}
    for body in (readFile(PZ .. "scripts/generated/characters/" .. file) or ""):gmatch("character_%a+_definition [%w_:]+%s*(%b{})") do
        out[#out + 1] = { name = body:match("UIName = ([%w_]+)"), cost = tonumber(body:match("Cost = (%-?%d+)")), prof = body:find("IsProfessionTrait = true", 1, true) ~= nil,
                          xp = body:match("XPBoosts = ([^,]*)") or "" }
    end
    return out
end
local PROFS, TRAITS = defs("character_professions.txt"), defs("character_traits.txt")
local CROPS = {}
do
    local t, order = {}, {}
    S.json(PZ .. "lua/shared/Translate/EN/Farming.json", t, order)
    for _, k in ipairs(order) do if k:find("^Farming_") and #CROPS < 55 and #t[k] < 24 then CROPS[#CROPS + 1] = k end end
end
local GAME = {}
local function gameWords(code)
    if not GAME[code] then
        local t = {}
        for _, f in ipairs({ "UI", "IG_UI", "Farming" }) do S.json(PZ .. "lua/shared/Translate/" .. code .. "/" .. f .. ".json", t) end
        GAME[code] = t
    end
    return function(k) return GAME[code][k] or (GAME.EN or {})[k] or k end
end
local function tables(code)
    local g, tr = gameWords(code), ZeD.tr
    local function boosts(xp)
        local out = {}
        for id, n in xp:gmatch("(%w+)=(%d+)") do out[#out + 1] = g("IGUI_perks_" .. (PERK[id] or id)) .. " +" .. n end
        table.sort(out)
        return table.concat(out, ", ")
    end
    local function list(from, all)
        local out = {}
        for _, d in ipairs(from) do if all or not d.prof then out[#out + 1] = { g(d.name), tostring(d.cost), boosts(d.xp) } end end
        table.sort(out, function(a, b) return a[1] < b[1] end)
        return out
    end
    local vol, xp, crops, food = {}, {}, {}, {}
    for v = 1, 5 do vol[v] = { tostring(v), tr("UI_ZeD_Guide_SB_LevelRange", v * 2 - 1, v * 2), "300%", "200%" } end
    for n = 1, 10 do xp[n] = { tostring(n), "6000", "100000" } end
    for i, k in ipairs(CROPS) do crops[i] = { g(k), "116.7", "65%", "10-15" } end
    for i = 1, 30 do food[i] = { "Large Military Ration, Opened " .. i, "10", "120", "1250.5" } end
    local none = tr("UI_ZeD_Rules_WorldIs", "XP Multiplier", "1.5")
    return {
        SurvivalGuide_skill_books_title = {
            { cols = { tr("UI_ZeD_Guide_SB_Vol"), tr("UI_ZeD_Guide_SB_Levels"), tr("UI_ZeD_Guide_SB_Most"), g("IGUI_perks_Farming") .. ", " .. g("IGUI_perks_Cooking") }, rows = vol,
              notes = { tr("UI_ZeD_Guide_SB_Percent", "300%", "30"), tr("UI_ZeD_Guide_SB_Covers"), tr("UI_ZeD_Guide_SB_Partial"), tr("UI_ZeD_Guide_SB_Which", 20) } },
            { title = tr("UI_ZeD_Rules_XPTitle"), cols = { tr("UI_ZeD_Rules_Level"), tr("UI_ZeD_Rules_MostSkills"), g("IGUI_perks_Fitness") .. ", " .. g("IGUI_perks_Strength") }, rows = xp, notes = { none } },
            { title = tr("UI_ZeD_Rules_OccTitle"), cols = { tr("UI_ZeD_Rules_Occupation"), tr("UI_ZeD_Rules_Points"), tr("UI_ZeD_Rules_Skills") }, rows = list(PROFS, true), notes = { tr("UI_ZeD_Rules_OccNote") } },
            { title = tr("UI_ZeD_Rules_TraitTitle"), cols = { tr("UI_ZeD_Rules_Trait"), tr("UI_ZeD_Rules_Points"), tr("UI_ZeD_Rules_Skills") }, rows = list(TRAITS), notes = { tr("UI_ZeD_Rules_TraitNote") } },
        },
        SurvivalGuide_eating_drinking_title = { { title = tr("UI_ZeD_Rules_FoodTitle"), cols = { tr("UI_ZeD_Rules_Food"), tr("UI_ZeD_Rules_Fresh"), tr("UI_ZeD_Rules_Rotten"), tr("UI_ZeD_Rules_Calories") }, rows = food, notes = { none, none } } },
        SurvivalGuide_sow_seeds_title = { { title = tr("UI_ZeD_Rules_CropTitle"), cols = { tr("UI_ZeD_Rules_Crop"), tr("UI_ZeD_Rules_HoursStage"), tr("UI_ZeD_Rules_Water"), tr("UI_ZeD_Rules_Harvest") }, rows = crops, notes = { none, tr("UI_ZeD_Rules_CropNote") } } },
    }
end

-- ---------------------------------------------------------------------------
-- ONE BOOK, every page of it drawn (u 1: the page is laid out in its own units, so one scale speaks for all)
-- ---------------------------------------------------------------------------
local PW, PH, M, MT, FOOT = 520, 690, 40, 30, 26
local BASE = { SdfRobertoSans = 56, SdfRegular = 35, SdfBold = 35, SdfItalic = 35 }
local NO_BOOK = { CN = true, CH = true, JP = true, KO = true, TH = true }
local function footOf(bk, i)
    local low, what, side = 0, nil, nil
    local function at(y, s) if y > low then low, what = y, s end end
    -- (the page number's line stands at PH - 12, by design)
    bk.drawTextZoomed = function(_, s, x, y, z, _, _, _, _, font)
        if x < M - 0.5 or x + S.measure(font, s) * z > PW - M + 0.5 then side = side or s end
        local base = y + (BASE[font] or 25) * z
        if math.abs(base - (PH - 12)) > 0.01 then at(base, s) end
    end
    bk.drawRect = function(_, _, y, _, h) at(y + h, "a rule") end
    bk.drawRectBorder = function(_, _, y, _, h) at(y + h, "a box") end
    bk.drawTextureScaled = function(_, _, _, y, _, h) at(y + h, "a picture") end
    bk.drawTextureScaledAspect = bk.drawTextureScaled
    bk._spoilRects = nil
    bk:drawPage(i, 0, 0, PW, 1)
    return low, what, side
end
check("the game's words and scripts are here", S.game and #PROFS > 20 and #TRAITS > 80 and #CROPS > 20, #PROFS .. " " .. #TRAITS .. " " .. #CROPS)
gameWords("EN")
for _, code in ipairs(S.langs) do
    if (not ONLY or ONLY == code) and not NO_BOOK[code] then
        S.words(code)
        local T = tables(code)
        for _, m in ipairs({ 1, 1.15 }) do
            for _, pad in ipairs({ false, true }) do
                local at = code .. (m > 1 and ", Large" or ", Small") .. (pad and ", pad" or "")
                S.setText(m)
                S.pad(pad)
                local secs = S.book(code, pad)
                for _, s in ipairs(secs) do for _, t in ipairs(s.topics) do if T[t.titleKey] then t._rules = T[t.titleKey] end end end
                S.sections(secs)
                local bk = S.new()
                bk:readTopics(1)
                local low, seen, n, past = nil, {}, 0, nil
                local whole, faces, why = true, true, nil
                for i, p in ipairs(bk.pages) do
                    local y, what, side = footOf(bk, i)
                    if side then past = past or ("page " .. (i + 1) .. ": " .. side) end
                    -- (the front pages and the ads are full pages, laid to the paper's own foot; the rest ends at the text's)
                    local text = p.kind == "flow" or p.kind == "contents" or p.kind == "rules"
                    local foot = text and PH - FOOT - MT or PH - FOOT
                    if p.kind == "flow" then foot = foot + 0.35 * 12.5 * m end   -- (the rule under a last line)
                    if y > foot + 0.01 then
                        n = n + 1
                        low = low or string.format("page %d, %s: '%s' at %.0f of %.0f", i + 1, p.rules and (p.rules.title or "rules") or p.kind, tostring(what), y, foot)
                    end
                    if p.kind == "rules" then
                        if ONLY then print(string.format("%s, page %d, %s: %d rows, foot %.0f", at, i + 1, tostring(p.rules.title), #p.rules.rows, y)) end
                        local k = p.topic.id .. ":" .. p.ri
                        local e = seen[k]
                        if not e then
                            e = { topic = p.topic, ri = p.ri, rows = 0, notes = 0, parts = 0 }
                            seen[k] = e
                            seen[#seen + 1] = e
                        end
                        e.parts = e.parts + 1
                        local all = p.topic._rules[p.ri]
                        for _, r in ipairs(p.rules.rows) do
                            e.rows = e.rows + 1
                            if r ~= all.rows[e.rows] then whole, why = false, "a row out of its place in " .. k end
                        end
                        if #p.rules.rows == 0 then whole, why = false, "a page with no row in " .. k end
                        for ni = 1, #(all.notes or {}) do if p.rules.notes and p.rules.notes[ni] then e.notes = e.notes + 1 end end
                        if (e.parts > 1) ~= (tostring(p.rules.title):find(ZeD.tr("UI_ZeD_Guide_BookContinued"), 1, true) ~= nil) then whole, why = false, "continued: " .. tostring(p.rules.title) end
                        if p.ri == 1 and e.parts == 1 and bk.pages[i - 1].kind == "flow" and bk.pageOf[p.topic.id] % 2 ~= 1 then faces = false end
                    end
                end
                for _, e in ipairs(seen) do
                    local all = e.topic._rules[e.ri]
                    if e.rows ~= #all.rows or e.notes ~= #(all.notes or {}) then whole, why = false, e.topic.id .. " " .. e.ri .. ": " .. e.rows .. " rows, " .. e.notes .. " notes" end
                end
                check("FOOT " .. at, n == 0, (low or "") .. ", " .. n .. " pages")
                check("SIDES " .. at, past == nil, past)
                check("WHOLE " .. at, whole and #seen >= 8, why or #seen)
                check("FACES " .. at, faces)
            end
        end
    end
end
-- one sentence and no table (the TV page with no show on the air): no head, no thick rule under one, no room for them
-- (QA's one test, Dec 24 2026)
do
    S.words("EN")
    S.setText(1)
    local bk = S.new()
    local thick, lowest
    bk.drawTextZoomed = function() end
    bk.drawTextureScaled, bk.drawTextureScaledAspect = bk.drawTextZoomed, bk.drawTextZoomed
    bk.drawRect = function(_, _, _, _, h) if math.abs(h - 1.5) < 0.001 then thick = thick + 1 end end
    bk.drawRectBorder = function(_, _, y, _, h) lowest = math.max(lowest, y + h) end
    local function page(cols, row)
        thick, lowest = 0, 0
        bk:drawRulesPage({ kind = "rules", topic = { id = "t", title = "Television" }, ri = 1, rules = { title = "On TV", cols = cols, rows = { row }, notes = {} } }, 0, 0, PW, 1)
        return thick, lowest
    end
    local rule, foot = page({ "" }, { "No show." })
    local rule2, foot2 = page({ "Day" }, { "Today" })
    check("HEAD one sentence: no rule under a head it has not", rule == 0, rule)
    check("HEAD a table keeps the rule under its heads", rule2 == 1, rule2)
    check("HEAD one sentence: its box is the head's room shorter", foot2 - foot > 10, foot2 - foot)
end
check("the book's own pcalls caught nothing", #S.logs == 0, S.logs[1])
print("guide_pages_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed > 0 and 1 or 0)
