-- ZeDUI/tools/qa/hermit_calls_sim.lua  (Dec 23 2026, Build; Hermit's "Yes, all six" to QA's small calls, punch 343)
-- No game needed. From the real files:
--   FILTER  (c08-B3) InventoryFilter.lua: a filter stays only on the crates the player filtered; one shown beside a
--           filtered one keeps nothing, and Clear holds along a row of crates
--   CAR     (c13-B4) MechanicsTab.lua verbsFor: no Open window and no Close window on a part's card, seated or not
--   ODDS    (c29-B3) ZeD_HiddenFacts.lua F.has: First Aid 10 opens the infection odds, nine does not, the TV page never
--   WORLD   (c43-B4) ZeD_WorldWindow.lua saveWorldState: no tab and no drawer in what the save keeps
--   GROUPS  (c04-B4) ContextMenuRegistry.lua: an English group word counts at the start of a word only
-- Run from the repo root:  lua51 ZeDUI/tools/qa/hermit_calls_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]hermit_calls_sim%.lua$", "")
local CLIENT, SHARED = ROOT .. "42/media/lua/client/ZeD/", ROOT .. "42/media/lua/shared/ZeD/"
local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then failed = failed + 1; print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or "")) end
end
local function readFile(p)
    local f = io.open(p, "rb"); if not f then return "" end
    local s = f:read("*a"); f:close(); return (s:gsub("\r\n", "\n"))
end
local function cut(src, from, to, ret, name, env)
    local a = src:find(from, 1, true)
    local b = a and src:find(to, a + #from, true)
    check("cut: " .. name, a ~= nil and b ~= nil)
    if not (a and b) then return nil end
    local fn, err = loadstring(src:sub(a, b - 1) .. "\n" .. ret, name)
    check("cut runs: " .. name, fn ~= nil, err)
    if fn and env then setfenv(fn, setmetatable(env, { __index = _G })) end
    return fn and fn()
end
function require() end

-- FILTER ------------------------------------------------------------------------------------------------------------
ZeD = { tr = function(k) return k end }
assert(loadstring(readFile(CLIENT .. "InventoryFilter.lua"), "@InventoryFilter.lua"))()
do
    local IF = ZeD.InvFilter
    local function fresh() local S = IF.of({}); S.store = {}; return S end
    local a, b, c, d = "obj:1,1,0:crate", "obj:2,1,0:crate", "obj:3,1,0:crate", "obj:4,1,0:crate"
    local S = fresh()
    IF.sync(S, { a, b }, 2); IF.setQuery(S, "nail")
    check("FILTER typed with two crates on show: both keep it", S.store[a] ~= nil and S.store[b] ~= nil)
    IF.sync(S, { b, c }, 2)
    check("FILTER the crate beside a filtered one is narrowed", S.q == "nail" and S.open == true)
    check("FILTER ... and keeps nothing", S.store[c] == nil, S.store[c])
    IF.sync(S, { c, d }, 2)
    check("FILTER two crates nobody filtered: the filter is off", S.q == "" and not IF.active(S), S.q)
    IF.sync(S, { b }, 1)
    check("FILTER the filtered crate opens filtered again", S.q == "nail")
    IF.clear(S)
    check("FILTER Clear takes it off the crate on show", S.store[b] == nil)
    IF.sync(S, { c }, 1); IF.sync(S, { b }, 1)
    check("FILTER Clear holds", S.q == "" and not IF.active(S), S.q)
    IF.sync(S, { a }, 1)
    check("FILTER the other crate he filtered still has it", S.q == "nail")
    IF.sync(S, { a, d }, 2); IF.setQuery(S, "nails")
    check("FILTER a word typed with both on show is both crates'", S.store[d] ~= nil and S.store[d] == S.store[a])
    IF.sync(S, { b }, 1)
    IF.toggleOpen(S)
    check("FILTER nothing is written by a look", S.store[b] == nil and S.store[c] == nil)
end

-- CAR ---------------------------------------------------------------------------------------------------------------
do
    local src = readFile(CLIENT .. "MechanicsTab.lua")
    ZeD.getFixes = function() return nil end
    ZeD.anyFixListed = function() return false end
    local verbsFor = cut(src, "local function verbsFor(part, chr)", "\nlocal function ", "return verbsFor", "verbsFor", { MT = { extras = {} } })
    local function part(open)
        local win = { isOpenable = function() return true end, isDestroyed = function() return false end, isOpen = function() return open end }
        return { getInventoryItem = function() return {} end, getItemType = function() return { isEmpty = function() return false end } end,
            getId = function() return "WindowFrontLeft" end, getTable = function(_, k) return k == "uninstall" and {} or nil end,
            getScriptPart = function() return { isRepairMechanic = function() return false end } end, isContainer = function() return false end,
            getWindow = function() return win end }
    end
    for _, seated in ipairs({ true, false }) do
        for _, open in ipairs({ true, false }) do
            local list = verbsFor and table.concat(verbsFor(part(open), { getVehicle = function() return seated and {} or nil end, getPlayerNum = function() return 0 end }), ",") or "none"
            check("CAR a window's card has Uninstall and Smash alone", list == "uninstall,smash", list)
        end
    end
    check("CAR no word and no press left for them", not src:find("openWindow", 1, true) and not src:find("closeWindow", 1, true))
    local en = readFile(ROOT .. "42/media/lua/shared/Translate/EN/UI.json")
    check("CAR no line left in the words", not en:find("UI_ZeD_Veh_%a+OpenWindow") and not en:find("UI_ZeD_Veh_%a+CloseWindow"))
end

-- ODDS --------------------------------------------------------------------------------------------------------------
do
    local src = readFile(CLIENT .. "ZeD_HiddenFacts.lua")
    Perks = { Doctor = "Doctor" }
    local lv, has = 0, nil
    has = cut(src, "function F.has(kind, p)", "\n-- a find read", "return F.has", "F.has", {
        F = { always = function() return false end, KINDS = { tv = { items = {}, literature = "TV" }, medical = { items = {}, pages = true } } },
        player = function(p) return p end, readLiterature = function() return false end, readToTheEnd = function() return false end })
    local p = { getModData = function() return {} end, getPerkLevel = function(_, k) return k == "Doctor" and lv or 0 end }
    for l = 0, 9 do lv = l; check("ODDS shut at First Aid " .. l, has and has("medical", p) == false) end
    lv = 10
    check("ODDS open at First Aid 10", has and has("medical", p) == true)
    check("ODDS the TV page still needs its magazine", has and has("tv", p) == false)
    check("ODDS a player that cannot say its level: shut, no error", has and has("medical", { getModData = function() return {} end }) == false)
end

-- WORLD -------------------------------------------------------------------------------------------------------------
do
    local src = readFile(CLIENT .. "ZeD_WorldWindow.lua")
    local save = cut(src, "local function saveWorldState(win)", "\n-- The remembered layout", "return saveWorldState", "saveWorldState",
        { worldStateOf = function() return { x = 3, y = 4, w = 5, h = 6, accentKey = "teal", activeTab = "maps", drawerMode = "tab", drawerOpen = true } end })
    local md = { ZeD_WinState = { char = { activeTab = "skills" } } }
    if save then save({ _playerObj = { getModData = function() return md end } }) end
    local w = md.ZeD_WinState.world or {}
    check("WORLD its place, size and color are kept", w.x == 3 and w.y == 4 and w.w == 5 and w.h == 6 and w.accentKey == "teal")
    check("WORLD no tab and no drawer", w.activeTab == nil and w.drawerMode == nil and w.drawerOpen == nil)
    check("WORLD the Character window's tab stays", md.ZeD_WinState.char.activeTab == "skills")
end

-- GROUPS ------------------------------------------------------------------------------------------------------------
do
    local stub
    stub = setmetatable({}, { __index = function(_, k) if type(k) == "number" then return nil end return stub end,
        __call = function() return stub end, __concat = function() return "" end })
    ZeD = setmetatable({}, { __index = function() return stub end })
    getText = function(k) return k end
    getTextOrNull = function() return nil end
    getItemNameFromFullType = function(k) return k end
    ISContextMenu = setmetatable({}, { __index = stub })
    local ok1, e1 = pcall(dofile, SHARED .. "ContextIcons.lua")
    check("GROUPS ContextIcons.lua loads", ok1, e1)
    rawset(ZeD, "tr", function(k) return k end)
    setmetatable(_G, { __index = function() return stub end })
    local ok2, e2 = pcall(dofile, CLIENT .. "ContextMenuRegistry.lua")
    setmetatable(_G, nil)
    check("GROUPS ContextMenuRegistry.lua loads", ok2, e2)
    local R = ok2 and ZeD.ContextMenu.Registry
    local want = {
        ["Treat Problem"] = "ACTION", ["Turn Headlights on"] = "ACTION", ["Turn Headlights off"] = "ACTION",
        ["Turn AC/Heater on"] = "ACTION", ["Turn AC/Heater off"] = "ACTION", ["Create Omelette"] = "ACTION", ["Remove Padlock"] = "ACTION",
        ["Eat"] = "USE", ["Eat half"] = "USE", ["Drink"] = "USE", ["Open and Drink"] = "USE", ["Read"] = "USE", ["Reread"] = "USE",
        ["Light"] = "USE", ["Turn on Light"] = "USE", ["Open door"] = "ACTION", ["Disassemble"] = "CRAFT", ["Unequip"] = "EQUIP",
        ["Mark"] = "INFO", ["Unmark"] = "INFO", ["Demarkeer Ongewenst"] = "INFO", ["Afmarkeren"] = "INFO", ["Part Info"] = "INFO", ["Equip Primary"] = "EQUIP", ["Grab one"] = "TRANSFER", ["Take all"] = "TRANSFER", ["Treat and Eat"] = "USE", ["(Eat)"] = "USE",
    }
    for name, g in pairs(want) do
        local got = R and R.categorize(name)
        check("GROUPS " .. name, got == g, tostring(got) .. ", not " .. g)
    end
    check("GROUPS a name with no group word has none", R and R.englishCategory("Treat Problem") == nil)
    -- a language whose word is the English one joins it to others: Norwegian's Info in Delinfo
    local function inLanguage(lang)
        ZeD = setmetatable({}, { __index = function() return stub end })
        Translator = { getLanguage = function() return { name = function() return lang end } end }
        getText = function(k) return k == "Sim_Info" and "Info" or k end
        getTextOrNull = function(k) return k == "Sim_Info" and "Info" or nil end
        rawset(ZeD, "tr", function(k) return k end)
        rawset(ZeD, "ContextCategoryKeys", { { "Info", "Sim_Info" } })
        rawset(ZeD, "ContextIcons", {}); rawset(ZeD, "ContextIconKeys", {}); rawset(ZeD, "ContextIconVerbKeys", {})
        setmetatable(_G, { __index = function() return stub end })
        local ok, e = pcall(dofile, CLIENT .. "ContextMenuRegistry.lua")
        setmetatable(_G, nil)
        check("GROUPS loads in " .. lang, ok, e)
        return ok and ZeD.ContextMenu.Registry
    end
    local no, en = inLanguage("NO"), nil
    check("GROUPS Norwegian's Delinfo stays with Info", no and no.categorize("Delinfo") == "INFO", no and no.categorize("Delinfo"))
    en = inLanguage("EN")
    check("GROUPS in English a word inside another is nothing", en and en.categorize("Delinfo") == "ACTION" and en.categorize("Part Info") == "INFO")
end

print("hermit_calls_sim: " .. checks .. " checks, " .. failed .. " failed")
os.exit(failed == 0 and 0 or 1)
