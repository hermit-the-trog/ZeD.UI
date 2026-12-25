-- A count of one reads as one (QA's read, Dec 23 2026: "This server allows 1 VIPs in a safehouse.", "1 errors", "1 rds").
-- 1. Every English text with a number before a plural has its own words for one, or stands below with why it never is one.
-- 2. The code that shows a count picks them: each call is taken from its file and run with one and with two.
-- 3. Every language has them, with the same numbers in them.
--   lua51 ZeDUI/tools/qa/count_of_one_sim.lua
local ROOT = (debug.getinfo(1, "S").source:sub(2):gsub("\\", "/"):match("^(.*)/ZeDUI/tools/qa/") or ".") .. "/"
local LUA = ROOT .. "42/media/lua/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function read(p) local f = io.open(p, "rb"); if not f then return nil end; local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n")) end
local function texts(lang)
    local s = read(LUA .. "shared/Translate/" .. lang .. "/UI.json")
    if not s then return nil end
    local t = {}
    for k, v in s:gmatch('"(UI_ZeD_[%w_]+)"%s*:%s*"(.-[^\\])"%s*,?%s*\n') do t[k] = (v:gsub('\\"', '"')) end
    return t
end
local EN = texts("EN")

-- ---------------------------------------------------------------------------
-- 1. NO TEXT WITHOUT ITS WORDS FOR ONE
-- ---------------------------------------------------------------------------
local PLURAL = {}
for w in ([[animals birds eggs males zombies tiles containers items days books recipes layers plots hrs hours minutes seconds others boxes
    places pages mods conflicts definitions files options settings lines folders vehicles things buildings models errors changes stories
    points skills rds rounds rows separators players tickets replies warnings characters commands posts rules squares runs notes letters
    kinds catches tests regions bytes members maps worlds saves servers people times seats slots parts keys VIPs]]):gmatch("%S+") do PLURAL[w] = true end
-- (its words for one have another name)
local ONE = {
    Animals_StressZombies = "Animals_StressZombie", Fluid_NearbyTiles = "Fluid_NearbyTile", Hook_GroundTiles = "Hook_GroundTile",
    Hidden_InDays = "Hidden_Tomorrow", Machine_DaysEach = "Machine_DayEachOne", Machine_HoursEach = "Machine_HourEachOne", Map_SetPlaces = "Map_SetPlace",
    Machine_AboutDays = "Machine_AboutDayOne", Machine_AboutHours = "Machine_AboutHourOne", Machine_AboutMinutes = "Machine_AboutMinuteOne", ModScan_AgoHours = "ModScan_AgoHourOne",
    Mem_Days = "Mem_OneDay", Mem_Ob_Days1_M = "Mem_Ob_DayOne_M", Mem_Ob_Days1_F = "Mem_Ob_DayOne_F", Mem_Ob_Days2_M = "Mem_Ob_DayOne_M",
    Mem_Ob_Days2_F = "Mem_Ob_DayOne_F", Mem_Ob_Kills2_M = "Mem_Ob_KillOne_M", Mem_Ob_Kills2_F = "Mem_Ob_KillOne_F",
    Mods_ProfCountManyMissing = "Mods_ProfCountOneMissing", Mods_ProfCountManyOn = "Mods_ProfCountOneOn", Mods_SameDefinitions = "Mods_SameDefinition",
    Mods_SameFiles = "Mods_SameFile", Mods_SayFilesOff = "Mods_SayFileOff", Mods_SayFilesOn = "Mods_SayFileOn", Mods_ChipFilesOff = "Mods_ChipFileOff",
    Mods_FileTagErrors = "Mods_FileTagErrorOne", Mods_ChipErrors = "Mods_ChipErrorOne",
    ModScan_CountBuildings = "ModScan_CountBuilding", ModScan_CountItems = "ModScan_CountItem", ModScan_CountModels = "ModScan_CountModel",
    ModScan_CountRecipes = "ModScan_CountRecipe", ModScan_CountVehicles = "ModScan_CountVehicle", ModScan_SameBuildings = "ModScan_SameBuilding",
    ModScan_SameItems = "ModScan_SameItem", ModScan_SameModels = "ModScan_SameModel", ModScan_SameRecipes = "ModScan_SameRecipe",
    ModScan_SameVehicles = "ModScan_SameVehicle", Msg_Times = "Msg_Once", Power_ReachTiles = "Station_TileOne", Veh_TilesFromBack = "Veh_TileFromBack",
    Folders_MenuMoveHeadMany = "Folders_MenuMoveHead", Tk_Replies = "Tk_OneReply", Adm_Warns = "Adm_OneWarn", Adm_NPlayers = "Cl_OnePlayer",
    Cl_NPlayers = "Cl_OnePlayer", Log_Lines = "Log_OneLine", Cm_NPosts = "Cm_OnePost", Cm_NRules = "Cm_OneRule", Fish_WaterAt = "Fish_WaterNear",
}
-- (never one, or no count at all)
local NEVER = {
    Animals_MalesBadge = "a kind's name", Animals_ZoneSizeLimits = "the game's two limits", Animals_CreateZoneAsk = "a zone's two sides, 2 at the least",
    Craft_NoneWithin = "the reach, 4", Mem_Ob_Books_M = "told from two", Mem_Ob_Books_F = "told from two", Mem_Ob_Recipes_M = "told from two",
    Mem_Ob_Recipes_F = "told from two", DescEdit_Count = "Steam's limit", DescEdit_CountOver = "Steam's limit", Card_SwingSeconds = "with its hundredths", Join_HoursPlayed = "from two", Time_Min = "from two",
    Hutch_Boxes = "a hutch has four", Hutch_EggsBoxes = "a hutch has four", Meta_Pages = "the game's books have 220 and more",
    Meta_PagesRead = "the game's books have 220 and more", Mods_NMods = "three and more: one and two are named", ModScan_AgoDays = "yesterday has its own word",
    Papers_CountWithPlaces = "papers with places in them", Papers_HeadStories = "from two", Power_Days = "from 100 hours",
    Reader_Counts = "of a page's lines", Nearby_Places = "from two", TAS_FollowsAvg = "skills' names", Workshop_DescriptionTooLong = "Steam's limit",
    Health_HelpExercise = "10 minutes at the least", Folders_StatusPicked = "from two", Guide_SB_Which = "most of the skills", Tk_Err_many = "the limit, 5",
    Tk_Err_text = "the limit", Tk_NobodyNear = "the reach", Adm_AgoDays = "from two", Adm_AgoHours = "from two", Adm_AgoMin = "from two",
    Adm_SentRepeat = "15 at the least", Adm_EveryN = "15 at the least", Log_A_RepeatEvery = "15 at the least", Adm_WarnMost = "the limit",
    Ex_SpLotSub = "the lot's tiles", Cl_KeepDays = "from two days; hours under it", Cl_KeepHours = "the last hour has its own words", Cl_TitleLong = "the limit",
    Cl_WarTimes = "the server's seconds, 60 and more in the game's own", Log_AroundSub = "the reach", Cm_AppealLong = "the limit", Cm_MotdLong = "the limit",
    Cm_RuleLong = "the limit", Cm_RulesFull = "the limit", Adm_WeatherNow = "a weather front's hours, with a tenth", Adm_Hours = "6 at the least",
    Adm_ZoneSize = "a zone's two sides", Console_LineFull = "the limit", Console_HelpFileHistory = "the limit", Desk_Full = "the limit", Desk_DocsCount = "of the limit",
    Desk_NoteFull = "the limit", Mail_OutboxFull = "the limit", Mail_TooLong = "the limit", Mail_SubjLong = "the limit", Fish_UsedVal = "9 at the least",
    Fish_CastVal = "a tenth of a tile", Mods_FileErrCleaner = "from three", TCA_TestsDone = "of the tests there are", Msg_PlaceWhenMany = "has its own",
    Mods_SayUpdated = "a profile's name", Seps_SayFromFolders = "the count's own words stand in it", Server_PointsEmpty = "an occupation's name",
    Tk_DeleteAsk = "a ticket's number",
}
local bare, seen = {}, {}
for key, v in pairs(EN) do
    for a, b, c in v:gmatch("%%%d ([%a%-]+) ?([%a%-]*) ?([%a%-]*)") do
        if (PLURAL[a] or PLURAL[b] or PLURAL[c]) and not seen[key] then
            seen[key] = true
            local k = key:sub(8)
            local has = EN[key .. "One"] or EN[(key:gsub("Many$", "")) .. "One"] or EN[key .. "1"] or EN[(key:gsub("N$", "")) .. "1"]
                or EN[(key:gsub("Many(%u%l+)$", "One%1"))] ~= v and EN[(key:gsub("Many(%u%l+)$", "One%1"))] or (ONE[k] and EN["UI_ZeD_" .. ONE[k]])
            -- (the text for one itself, "%1 file from %2 ...")
            local isOne = key:find("One$") or key:find("One[_%u]") or key:find("1$")
            if not has and not NEVER[k] and not isOne then bare[#bare + 1] = k .. ": " .. v end
        end
    end
end
table.sort(bare)
check("every count has its words for one, or never is one", #bare == 0, #bare)
for _, b in ipairs(bare) do print("   " .. b) end
for k, one in pairs(ONE) do check("the words for one of " .. k .. " are there", EN["UI_ZeD_" .. k] == nil or EN["UI_ZeD_" .. one] ~= nil, one) end

-- ---------------------------------------------------------------------------
-- 2. THE CODE PICKS THEM
-- ---------------------------------------------------------------------------
local function fill(key, ...)
    local s = EN[key] or key
    local a = { ... }
    return (s:gsub("%%(%d)", function(i) return tostring(a[tonumber(i)]) end))
end
local base = { tr = fill, ZeD = { tr = fill }, tostring = tostring, math = math, ipairs = ipairs, pairs = pairs }
local function list(n) local t = {}; for i = 1, n do t[i] = i end; return t end
-- file, the text's key, where the expression stands (the call around the key when left out), what it reads for a count
-- of n, and the words expected for one and for two
local CALL = "([%w%.]*tr%b())"
local SITES = {
    { "ModSupport/GeneralMod.lua", "Sfm_VipFull", CALL, function(n) return { max = n } end,
      "This server allows 1 VIP in a safehouse.", "This server allows 2 VIPs in a safehouse." },
    { "AnimalsTab.lua", "Animals_HutchLine", CALL, function(n) return { eggs = n, o = {}, inside = { size = function() return 3 end },
        ocall = function(_, m) return m == "getMaxAnimals" and 6 or 20 end } end, "3 / 6 birds | 1 egg | dirt 20%", "3 / 6 birds | 2 eggs | dirt 20%" },
    { "ZeD_MainMenuMods.lua", "Mods_SaySaved", CALL, function(n) return { n = n, name = "Winter", extra = function() return { order = list(n) } end } end,
      "Saved Winter (1 mod)", "Saved Winter (2 mods)" },
    { "ZeD_MainMenuMods.lua", "Mods_WsCollectionItems", CALL, function(n) return { it = { children = n } } end, "Collection of 1 item", "Collection of 2 items" },
    { "ZeD_MainMenuModsPanes.lua", "Mods_SayPicksKept", CALL, function(n) return { n = n } end,
      "Pick kept (1 file). Reload to put it to work.", "Picks kept (2 files). Reload to put them to work." },
    { "ZeD_MainMenuModsPanes.lua", "Mods_PickPickedSub", CALL, function(n) return { n = n, one = n == 1 } end,
      "1 line | picked: runs after a reload", "2 lines | picked: runs after a reload" },
    { "ZeD_MainMenuModsPanes.lua", "Mods_PickLoadsLater", CALL, function(n) return { n = n, one = n == 1 } end, "1 line | loads later", "2 lines | loads later" },
    { "ZeD_MainMenuModsPanes.lua", "Mods_PickRunsNow", CALL, function(n) return { n = n, one = n == 1 } end,
      "1 line | loads later: runs now", "2 lines | loads later: runs now" },
    { "ZeD_MainMenuModsPanes.lua", "Mods_PickNeverRuns", CALL, function(n) return { n = n, one = n == 1 } end,
      "1 line | loads earlier: never runs", "2 lines | loads earlier: never runs" },
    { "ZeD_Messages.lua", "Msg_BugReportCopied", CALL, function(n) return { n = n } end,
      "1 error is copied, with ZeD-GUI's version and your mod list. Paste it into a thread on ZeD-GUI's Workshop page, or send it to Hermit.",
      "2 errors are copied, with ZeD-GUI's version and your mod list. Paste them into a thread on ZeD-GUI's Workshop page, or send them to Hermit." },
    { "ZeD_MessagesWindow.lua", "Msg_ErrorCount", CALL, function(n) return { it = { count = n }, cur = { name = "Some mod" } } end,
      "1 error from Some mod", "2 errors from Some mod" },
    { "ZeD_JournalReaders.lua", "Notebook_SubBlank", CALL, function(n) return { kind = "Sheet", all = n, n = 0 } end, "Sheet | blank | 1 page", "Sheet | blank | 2 pages" },
    { "ZeD_JournalReaders.lua", "Notebook_SubWritten", CALL, function(n) return { kind = "Sheet", all = n, n = 1 } end, "Sheet | 1 of 1 page", "Sheet | 1 of 2 pages" },
    { "ObjectCardPreview.lua", "Preview_OneOf", CALL, function(n) return { d = { others = n } } end, "or 1 other", "or one of 2 others" },
    { "FurnitureTab.lua", "Furn_More", CALL, function(n) return { f = { more = n } } end, "or 1 other", "or 2 others" },
    { "ZeD_ClaimCards.lua", "Cl_RuleClaimDay", "(add%b())", function(n) return { r = { claimDay = n }, add = function(_, k, v) return fill(k, v) end } end,
      "You can claim a safehouse after surviving 1 day.", "You can claim a safehouse after surviving 2 days." },
    { "ZeD_ClaimCards.lua", "Cl_RuleRemoval", "(add%b())", function(n) return { r = { removal = n }, add = function(_, k, v) return fill(k, v) end } end,
      "A safehouse nobody visits for 1 real hour is released.", "A safehouse nobody visits for 2 real hours is released." },
    { "ZeD_ClaimCards.lua", "Cl_NextDays", CALL, function(n) return { days = n, r = { factionDay = 7 } } end,
      "You've survived 1 day; this server asks for 7.", "You've survived 2 days; this server asks for 7." },
    { "ZeD_ClaimCards.lua", "Cl_NextTag", CALL, function(n) return { need = n, r = { tagNeeds = n } } end,
      "At 1 player you can give it a Tag, shown over your heads.", "At 2 players you can give it a Tag, shown over your heads." },
    { "ZeD_DebugConsole.lua", "Console_Exported", CALL, function(n) return { n = n, name = "log.txt" } end, "Saved 1 line to Zomboid/Lua/log.txt", "Saved 2 lines to Zomboid/Lua/log.txt" },
    { "ZeD_ConsoleLog.lua", "Console_RanMore", CALL, function(n) return { more = n } end, "(+1 line)", "(+2 lines)" },
    { "FishingTab.lua", "Fish_BobberAt", CALL, function(n) return { s = { bobber = { d = n, dir = "north" } } } end, "Bobber 1 tile north", "Bobber 2 tiles north" },
    { "FishingTab.lua", "Fish_RateCap", "cap = ([^\n]-), lines = lines", function(n) return { s = { ratedN = n }, bt = "w", itemName = function() return "Worm" end } end,
      "Worm for the one species you have caught", "Worm for the 2 species you have caught" },
    { "FishingWall.lua", "Fish_StillToCatch", "note = ([^\n]+)", function(n) return { left = n, d = 5, Log = { species = function() return list(5 + n) end } } end,
      "The last species still to catch.", "One of the 2 species still to catch." },
    { "ModSupport/LifestyleHobbies_Ambitions.lua", "Ambt_Wait", CALL, function(n) return { cd = n, A = { cooldown = function() return n end } } end,
      "Can change again in 1 hour.", "Can change again in 2 hours." },
    { "ModSupport/TheCoroner.lua", "TCA_RegionsLeft", CALL, function(n) return { left = n } end, "1 region not inspected yet.", "2 regions not inspected yet." },
    { "ObjectCardPower.lua", "Power_ReachTiles", "value = ([^\n]+),\n", function(n) return { here = true, n = n, PW = { reachRange = function() return n end } } end, "1 tile", "2 tiles" },
}
for _, s in ipairs(SITES) do
    local file, key, pat, env, one, two = s[1], "UI_ZeD_" .. s[2], s[3], s[4], s[5], s[6]
    if EN[key] then   -- (the stable line has no safehouse manager and no generator reach)
        local src = read(LUA .. "client/ZeD/" .. file) or ""
        local n = 0
        for ex in src:gmatch(pat) do
            if ex:find('"' .. key .. '"', 1, true) then
                n = n + 1
                local f, err = loadstring("return " .. ex)
                for c, want in ipairs({ one, two }) do
                    local got = err
                    if f then setfenv(f, setmetatable(env(c), { __index = base })); local ok, r = pcall(f); got = r end
                    check(s[2] .. " with " .. c .. ", call " .. n, got == want, got)
                end
            end
        end
        check(s[2] .. " is in " .. file, n > 0)
    end
end
-- the belt's carried rounds, the whole function
do
    local src = read(LUA .. "client/ZeD/ZeD_Belt.lua") or ""
    local body = src:match("\nfunction B%.ammoWords%(a%)(.-)\nend\n")
    local f = body and loadstring("return function(a)" .. body .. "\nend")
    check("the belt's ammo words read", f ~= nil)
    if f then
        setfenv(f, setmetatable({ ZeD = { tr = fill, textCase = function(s) return s end }, getText = function(k) return k end }, { __index = base }))
        local w = f()
        local function says(loaded, loose, boxes) local _, s1, s2 = w({ loaded = loaded, loose = loose, boxes = boxes, n = 5, inGun = 5 }); return tostring(s1) .. " / " .. tostring(s2) end
        check("belt: one loose round", says(0, 1, 0) == "1 rd / nil", says(0, 1, 0))
        check("belt: two loose rounds", says(0, 2, 0) == "2 rds / nil", says(0, 2, 0))
        check("belt: a magazine and one round", says(1, 1, 0) == "1 mag / 1 rd", says(1, 1, 0))
        check("belt: a magazine and no round", says(1, 0, 0) == "1 mag / 0 rds", says(1, 0, 0))
        check("belt: a box and no round", says(0, 0, 1) == "0 rds / +1 box", says(0, 0, 1))
        check("belt: nothing carried", says(0, 0, 0) == "IGUI_None / nil", says(0, 0, 0))
    end
end
-- a prompt's timer steps, and an error's notice: the lines that choose the words
do
    local src = read(LUA .. "client/ZeD/ZeD_Prompt.lua") or ""
    local lines = src:match("for _, r in ipairs%(g%.small%) do\n(.-drawAnswer%b())")
    local pre, call = (lines or ""):match("^(.-)%s*drawAnswer(%b())$")
    local f = pre and loadstring("return function(r)" .. pre .. "\nlocal function last(...) return (select(select('#', ...), ...)) end\nreturn last" .. call .. "\nend")
    check("the timer's steps read", f ~= nil)
    if f then
        setfenv(f, setmetatable({ select = select, self = { stateOf = function() end } }, { __index = base }))
        for t, want in pairs({ ["+1"] = "Add 1 second to the timer.", ["-1"] = "Take 1 second off the timer.", ["+5"] = "Add 5 seconds to the timer.", ["-10"] = "Take 10 seconds off the timer." }) do
            local got = f()({ text = t, id = t })
            check("timer step " .. t, got == want, got)
        end
    end
    local m = read(LUA .. "client/ZeD/ZeD_Messages.lua") or ""
    local at = m:find("\n[^\n]*for _, t in ipairs%(M%.toasts%) do if t%.source == name and t%.kind == \"crit\"")
    local loop = at and m:sub(at + 1):match("^[^\n]+")
    local before = at and m:sub(1, at):match("(    local words[^\n]+)\n$") or ""
    local g = loop and loadstring("return function(M, item, name) " .. before .. "\n" .. loop .. "\nend")
    check("an error's notice read", g ~= nil)
    if g then
        setfenv(g, setmetatable({}, { __index = base }))
        for n, want in ipairs({ "1 error", "2 errors" }) do
            local t = { source = "Some mod", kind = "crit", text = "" }
            g()({ toasts = { t } }, { count = n }, "Some mod")
            check("an error's notice with " .. n, t.text == want, t.text)
        end
    end
end

-- ---------------------------------------------------------------------------
-- 3. EVERY LANGUAGE HAS THEM
-- ---------------------------------------------------------------------------
local function marks(s) local t = {}; for d in s:gmatch("%%(%d)") do t[#t + 1] = d end; table.sort(t); return table.concat(t) end
local new = { "Prompt_HelpTimerMore", "Prompt_HelpTimerLess", "Msg_ToastErrors", "Belt_AmmoRounds" }
for _, s in ipairs(SITES) do if s[2] ~= "Power_ReachTiles" then new[#new + 1] = s[2] end end
for l in ("AR CA CH CN CS DA DE EN ES ES_CL ES_MX FI FR HU ID IT JP KO NL NO PL PT PTBR RO RU TH TR UA"):gmatch("%S+") do
    local t = texts(l)
    check(l .. " read", t ~= nil)
    for _, k in ipairs(new) do
        local many, one = EN["UI_ZeD_" .. k], EN["UI_ZeD_" .. k .. "One"]
        if t and many then
            local v = t["UI_ZeD_" .. k .. "One"]
            check(l .. " " .. k .. " for one", v ~= nil and one ~= nil and marks(v) == marks(one), v)
        end
    end
end

print(("count_of_one_sim: %d checks, %d failed"):format(checks, failed))
os.exit(failed == 0 and 0 or 1)
