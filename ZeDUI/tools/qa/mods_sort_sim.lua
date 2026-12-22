-- ZeDUI/tools/qa/mods_sort_sim.lua  (Dec 11 2026, 1.2: the Mods screen's Sort, what Mod Load Order Sorter and Mod
-- Manager add). The real ZeD_ModKinds.lua runs on Lua 5.1 against stub mods (their folders a table of paths), and the
-- Mods screen's pieces (sortMode, nextSort, kindsOn, rows, rowNote from ZeD_MainMenuMods.lua; kindView from
-- ZeD_MainMenuModsFolders.lua) are cut from the files and run on a stub list. It checks:
--   KIND      each kind from the mod's own data: needed by another mod or named a framework, a map folder or
--             category, vehicle models, clothing, code, pictures with no code, translations only, nothing
--   SLICE     a long list is read a few ms at a time: classify says false until every kind is known
--   ADDED     a new file dates nobody (they were there before); a mod listed later gets the time; the file is
--             written only when one is added and read back the next session
--   SORT      kind order (frameworks first, then maps ...), A to Z inside; newest added first, the undated last;
--             last updated newest first, mods not from the Workshop last; a tie keeps A to Z
--   SCREEN    Sort cycles A to Z, kind, newest added, last updated and round, kept in the view file; the Simple
--             view stays A to Z; the list is sorted again when the sort or Steam's answer changes; kind headings
--             only when sorted by kind, without folders and not on the Workshop tab; a heading per kind with its
--             count over its mods; the second line says when the mod was added or updated, or that it is not
--             from the Workshop
-- Run from the repo root:  lua51 ZeDUI/tools/qa/mods_sort_sim.lua

local ROOT = string.gsub(arg and arg[0] or "", "ZeDUI[/\\]tools[/\\]qa[/\\]mods_sort_sim%.lua$", "")
local ZDIR = ROOT .. "42/media/lua/client/ZeD/"

local checks, failed = 0, 0
local function check(name, ok, detail)
    checks = checks + 1
    if not ok then
        failed = failed + 1
        print("FAIL " .. name .. (detail ~= nil and (" (" .. tostring(detail) .. ")") or ""))
    end
end

local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return "" end
    local s = f:read("*a")
    f:close()
    return (string.gsub(s, "\r\n", "\n"))
end
-- a top-level piece of a file, from its opening text to its first unindented "end"
local function cutFn(src, open)
    local a = src:find(open, 1, true)
    if not a then return nil end
    local e = src:find("\nend\n", a, true)
    if not e then return nil end
    return src:sub(a, e + 4)
end
local function cutLine(src, open)
    local a = src:find(open, 1, true)
    if not a then return nil end
    local e = src:find("\n", a, true)
    return src:sub(a, e)
end

-- ---------------------------------------------------------------------------
-- THE STUBS
-- ---------------------------------------------------------------------------
local clockMs, clockS = 0, 1700000000
getTimestampMs = function() clockMs = clockMs + 1; return clockMs end   -- (each look at the clock is 1 ms later)
getTimestamp = function() return clockS end
local FILES = {}     -- the folders that exist, by path
fileExists = function(p) return FILES[p] == true end
local MAPS = {}      -- mod id -> its map folders
local function jl(t) return { size = function() return #t end, get = function(_, i) return t[i + 1] end } end
getMapFoldersForMod = function(id) return jl(MAPS[id] or {}) end
local DISK = {}      -- Zomboid/Lua files: name -> lines
local writes = 0
ZeD = { tr = function(k, ...) local p = { k } for _, v in ipairs({ ... }) do p[#p + 1] = tostring(v) end return table.concat(p, "|") end }
ZeD.ModFolders = {
    readLines = function(file) local t = DISK[file]; if not t then return nil end local c = {} for i, l in ipairs(t) do c[i] = l end return c end,
    writeLines = function(lines, file) writes = writes + 1; DISK[file] = lines; return true end,
}

-- a stub mod: its record as vanilla's model keeps it (modId, name, category, modInfo)
local function mod(id, name, o)
    o = o or {}
    local dir = "mods/" .. id
    for _, rel in ipairs(o.files or {}) do FILES[dir .. "/42/" .. rel] = true end
    if o.maps then MAPS[id] = o.maps end
    local info = {
        getVersionDir = function() return dir .. "/42" end, getCommonDir = function() return dir .. "/common" end,
        getDir = function() return dir end, getPacks = function() return jl(o.packs or {}) end,
        getWorkshopID = function() return o.wid or "" end,
    }
    return { modId = id, name = name, category = o.category or "", modInfo = info }
end

ZeD = ZeD or {}; if rawget(ZeD, "Compat") == nil then rawset(ZeD, "Compat", {}) end; if rawget(rawget(ZeD, "Compat"), "fileReader") == nil then rawset(rawget(ZeD, "Compat"), "fileReader", function(n) return getFileReader(n, false) end) end; if rawget(rawget(ZeD, "Compat"), "fileWriter") == nil then rawset(rawget(ZeD, "Compat"), "fileWriter", function(n, a) return getFileWriter(n, true, a and true or false) end) end   -- (punch 314: ZeD.Compat's file helpers, over the stubs)
local f, err = loadfile(ZDIR .. "ZeD_ModKinds.lua")
if not f then print("mods_sort_sim: " .. tostring(err)); os.exit(1) end
f()
local K = ZeD.ModKinds
assert(loadfile(ZDIR .. "ZeD_ModOrder.lua"))()   -- (its merge sort, Dec 22 2026)

-- ---------------------------------------------------------------------------
-- KIND
-- ---------------------------------------------------------------------------
local LIB = mod("Lib", "Common Stuff", { files = { "media/lua/shared" } })
local recs = {
    LIB,
    mod("Api", "Mod Options API", { files = { "media/lua/client" } }),
    mod("Town", "Raven Town", { maps = { "RavenTown" }, files = { "media/lua/client" } }),
    mod("MapCat", "Some Place", { category = "map" }),
    mod("Car", "Big Truck", { files = { "media/models_X/vehicles", "media/scripts" } }),
    mod("Coat", "Long Coats", { files = { "media/clothing", "media/lua/client", "media/textures/Clothes" } }),
    mod("Play", "Better Sorting", { files = { "media/lua/server" } }),
    mod("Pics", "Retexture", { files = { "media/textures" } }),
    mod("Lang", "Polish words", { files = { "media/lua/shared/Translate" } }),
    mod("Blank", "Sounds only", {}),
    mod("Tiles", "Tile pack", { packs = { "pack" } }),
}
local M = { requirements = { Lib = { neededFor = { Play = true, Coat = true } } }, sortedMods = recs }
local want = { Lib = "framework", Api = "framework", Town = "map", MapCat = "map", Car = "vehicle", Coat = "clothing",
               Play = "gameplay", Pics = "textures", Lang = "translation", Blank = "other", Tiles = "textures" }
for _, d in ipairs(recs) do
    local k = K.read(d, M)
    check("KIND: " .. d.modId .. " is " .. want[d.modId], k == want[d.modId], k)
end
-- (QA, Dec 11: ZeD-GUI went under Clothing for its watch) what a mod's files or name say past its kind
local more = {
    { mod("Gui", "ZeD-GUI", { files = { "media/clothing", "media/lua/client", "media/textures", "media/scripts" } }), "gameplay",
      "an interface mod with a wearable in the game's look is not clothing" },
    { mod("Traits", "More Traits", { files = { "media/clothing", "media/lua/client" } }), "gameplay", "nor a traits mod with a few" },
    { mod("Pack", "Military Pack", { files = { "media/clothing", "media/lua/client", "media/textures/Clothes" } }), "clothing",
      "a clothing pack with code and its own pictures is" },
    { mod("Hats", "Hats", { files = { "media/clothing", "media/lua/server", "media/scripts" } }), "clothing", "and one with no code on his side" },
    { mod("Armor", "Armor", { files = { "media/clothing", "media/lua/client", "media/models_X" } }), "clothing", "or with its own models" },
    { mod("Lib2", "Riverside Library", { maps = { "RiversideLibrary" } }), "map", "a map named Library is a map" },
}
for _, c in ipairs(more) do
    local k = K.read(c[1], M)
    check("KIND: " .. c[3], k == c[2], k)
end
local _, need = K.read(LIB, M)
check("KIND: a framework says how many need it", need == 2, need)
check("KIND: a kind's name is its key", K.name("map") == "UI_ZeD_Mods_KindMap" and K.name("nonsense") == "UI_ZeD_Mods_KindOther")

-- ---------------------------------------------------------------------------
-- SLICE
-- ---------------------------------------------------------------------------
K.forget()
local done = K.classify(recs, M)
check("SLICE: a long list is not read in one go", done == false)
local rounds = 1
while not done and rounds < 50 do done = K.classify(recs, M); rounds = rounds + 1 end
check("SLICE: it is read over a few frames", done and rounds > 1, rounds)
check("SLICE: every kind known after", K.kindOf("Blank") == "other" and K.kindOf("Lib") == "framework" and K.need.Lib == 2)

-- ---------------------------------------------------------------------------
-- ADDED
-- ---------------------------------------------------------------------------
K.noteAdded(recs)
check("ADDED: a new file dates nobody", K.addedAt("Town") == 0 and K.addedAt("Lib") == 0)
check("ADDED: the file written once", writes == 1 and DISK["ZeD_modsadded.txt"] and #DISK["ZeD_modsadded.txt"] == #recs, writes)
K.noteAdded(recs)
check("ADDED: nothing new, nothing written", writes == 1, writes)
local NEW1 = mod("New1", "Zed Late Mod", { files = { "media/lua/client" }, wid = "111" })
local NEW2 = mod("New2", "Another Late", { files = { "media/lua/client" } })
clockS = 1700000000 + 86400 * 3
recs[#recs + 1] = NEW1
K.noteAdded(recs)
clockS = 1700000000 + 86400 * 5
recs[#recs + 1] = NEW2
K.noteAdded(recs)
check("ADDED: a mod listed later gets the time", K.addedAt("New1") == 1700000000 + 86400 * 3 and K.addedAt("New2") == 1700000000 + 86400 * 5)
check("ADDED: written for each new one", writes == 3, writes)
K.added = nil   -- (the next session reads the file)
K.noteAdded(recs)
check("ADDED: read back the next session", K.addedAt("New2") == 1700000000 + 86400 * 5 and K.addedAt("Town") == 0 and writes == 3)

-- ---------------------------------------------------------------------------
-- SORT
-- ---------------------------------------------------------------------------
local function ids(list) local t = {} for i, d in ipairs(list) do t[i] = d.modId end return table.concat(t, ",") end
local function copy(list) local t = {} for i, d in ipairs(list) do t[i] = d end return t end
K.classify(recs, M); K.classify(recs, M); K.classify(recs, M)
local byKind = K.sort(copy(recs), "kind", function() return 0 end)
check("SORT: by kind, A to Z (the order they came) inside", ids(byKind) == "Lib,Api,Town,MapCat,Car,Coat,Pics,Tiles,Play,New1,New2,Lang,Blank", ids(byKind))
local byAdded = K.sort(copy(recs), "added", function() return 0 end)
check("SORT: newest added first, the undated after in their order", ids(byAdded) == "New2,New1,Lib,Api,Town,MapCat,Car,Coat,Play,Pics,Lang,Blank,Tiles", ids(byAdded))
local UPD = { Town = 500, Car = 900, Pics = 900 }
local byUpd = K.sort(copy(recs), "updated", function(d) return UPD[d.modId] or 0 end)
check("SORT: last updated first, a tie in its order, the rest after", ids(byUpd):sub(1, 13) == "Car,Pics,Town", ids(byUpd))
check("SORT: A to Z leaves the list as it is", ids(K.sort(copy(recs), "name")) == ids(recs))

-- ---------------------------------------------------------------------------
-- SCREEN (the pieces cut from the Mods screen's files)
-- ---------------------------------------------------------------------------
local src = readFile(ZDIR .. "ZeD_MainMenuMods.lua")
local fsrc = readFile(ZDIR .. "ZeD_MainMenuModsFolders.lua")
local parts = { "local MM, MS, K = ...\n", "local function model() return MM._model end\n",
                "local saved = {}\nlocal function viewSave(v) saved[#saved + 1] = v.sort end\nMM._saved = saved\n" }
local pieces = {
    { src, "local SORT_KEYS", true }, { src, "local ROWS_MS", true }, { src, "function ZeD_MMMods:sortMode(" },
    { src, "function ZeD_MMMods:nextSort(" }, { src, "local function updatedOf(" }, { src, "function ZeD_MMMods:kindsOn(" },
    { src, "function ZeD_MMMods:hayFor(" }, { src, "function ZeD_MMMods:rows(" }, { src, "function ZeD_MMMods:rowNote(" }, { src, "function ZeD_MMMods:sortButton(" },
    { fsrc, "local ROW_H, HEAD_H", true }, { fsrc, "function ZeD_MMMods:kindView(" },
}
local okCut = true
for _, p in ipairs(pieces) do
    local piece = p[3] and cutLine(p[1], p[2]) or cutFn(p[1], p[2])
    if not piece then okCut = false; check("cut: " .. p[2], false) else parts[#parts + 1] = piece end
end
local MMs = { now = function() return clockMs end }
local wsItems = {}
local MSs
MSs = { ws = { items = wsItems }, count = function() return 0 end,
              wsFor = function(info) local w = info:getWorkshopID(); return w ~= "" and MSs.ws.items[w] or nil end,
              ago = function(s) if not s or s <= 0 then return "" end return "ago" .. tostring(math.floor((clockS - s) / 86400)) end }
ZeD.T = { px = function(v) return v end, scale = 1 }
ZeD_MMMods = {}
ZeD_MMMods.__index = ZeD_MMMods
if okCut then
    local chunk, cerr = loadstring(table.concat(parts), "=mods screen (cut)")
    check("the cut pieces load", chunk ~= nil, cerr)
    if chunk then chunk(MMs, MSs, K) end
end
if okCut and ZeD_MMMods.rows then
    MMs._model = M
    local w = setmetatable({ filter = "all", hideInc = false, sort = "name", _view = { sort = "name" },
                             find = { getInternalText = function() return "" end } }, ZeD_MMMods)
    local isSimple = false
    function w:simple() return isSimple end
    function w:problem() return nil end
    check("SCREEN: A to Z to start", w:sortMode() == "name" and ids(w:rows()) == ids(recs))
    w:nextSort()
    check("SCREEN: Sort steps to kind and keeps it", w:sortMode() == "kind" and MMs._saved[#MMs._saved] == "kind")
    check("SCREEN: the list is sorted again at once", ids(w:rows()) == ids(byKind), ids(w:rows()))
    check("SCREEN: kind headings while sorted by kind", w:kindsOn() == true)
    local v = w:kindView()
    local heads = {}
    for _, e in ipairs(v.ents) do if e.k == "kind" then heads[#heads + 1] = e.name .. "=" .. e.cnt end end
    check("SCREEN: a heading per kind with its count", table.concat(heads, ",") ==
        "UI_ZeD_Mods_KindFramework=2,UI_ZeD_Mods_KindMap=2,UI_ZeD_Mods_KindVehicle=1,UI_ZeD_Mods_KindClothing=1,UI_ZeD_Mods_KindTextures=2,UI_ZeD_Mods_KindGameplay=3,UI_ZeD_Mods_KindTranslation=1,UI_ZeD_Mods_KindOther=1",
        table.concat(heads, ","))
    check("SCREEN: a heading is 30 high, a mod 42, the total their sum", v.ents[1].h == 30 and v.ents[2].h == 42 and v.total == 8 * 30 + #recs * 42, v.total)
    check("SCREEN: the mods' rows are found by their stop", v.at["mrow:Town"] and v.ents[v.at["mrow:Town"]].d.modId == "Town" and v.ents[2].flat == true)
    check("SCREEN: no second line by kind", w:rowNote(NEW1) == nil)
    -- (Dec 22 2026: the headings are made once for each list of rows)
    check("SCREEN: the same rows, the same headings", w:kindView() == v)
    w.filter = "maps"
    local onlyMaps = w:kindView()
    check("SCREEN: other rows, their own headings", onlyMaps ~= v and #onlyMaps.ents < #v.ents, #onlyMaps.ents)
    w.filter = "all"
    w.filter = "ws"
    check("SCREEN: no kind headings on the Workshop tab", w:kindsOn() == false)
    w.filter = "all"
    function w:foldersOn() return true end
    check("SCREEN: no kind headings with folders (they group it)", w:kindsOn() == false)
    w.foldersOn = nil
    w:nextSort()
    check("SCREEN: then newest added", w:sortMode() == "added" and ids(w:rows()) == ids(byAdded), ids(w:rows()))
    check("SCREEN: no kind headings by a date", w:kindsOn() == false)
    check("SCREEN: the second line says when it was added", w:rowNote(NEW2) == "UI_ZeD_Mods_AddedAgo|ago0" and w:rowNote(LIB) == nil, w:rowNote(NEW2))
    w:nextSort()
    local before = ids(w:rows())
    MSs.ws.items = { ["111"] = { updated = clockS - 86400 } }   -- (Steam answers: New1 is from the Workshop)
    check("SCREEN: then last updated, sorted again when Steam answers", w:sortMode() == "updated" and ids(w:rows()):sub(1, 4) == "New1" and before:sub(1, 4) ~= "New1", ids(w:rows()))
    check("SCREEN: the second line says when Steam updated it", w:rowNote(NEW1) == "UI_ZeD_Mods_WsUpdatedAgo|ago1", w:rowNote(NEW1))
    check("SCREEN: or that it is not from the Workshop", w:rowNote(NEW2) == "UI_ZeD_Mods_NotWorkshop", w:rowNote(NEW2))
    w:nextSort()
    check("SCREEN: and round to A to Z", w:sortMode() == "name" and ids(w:rows()) == ids(recs))
    -- the button's words: "Sort: " on all four or on none (QA, Dec 11: the two long ones lost it, A to Z and Kind
    -- kept it). Room for "Sort: Kind" but not "Sort: Newest added", then room for all
    local words = { ["UI_ZeD_Mods_SortName"] = "A to Z", ["UI_ZeD_Mods_SortKind"] = "Kind", ["UI_ZeD_Mods_SortAdded"] = "Newest added", ["UI_ZeD_Mods_SortUpdated"] = "Last updated" }
    local keepTr = ZeD.tr
    ZeD.tr = function(k, a) if k == "UI_ZeD_Mods_Sort" then return "Sort: " .. a end return words[k] or k end
    ZeD.Molecules = { buttonW = function(t) return #t * 10 + 20 end }
    ZeD.T.fontF2, ZeD.T.buttonH = "F2", 22
    MMs.textW = function(_, t) return #t * 10 end
    local function texts(w0)
        local out, prefixed = {}, 0
        for _, mode in ipairs({ "name", "kind", "added", "updated" }) do
            w.sort, w._specs = mode, {}
            w:sortButton(0, 0, w0, 30)
            out[#out + 1] = w._sortSpec.text
            if w._sortSpec.text:sub(1, 6) == "Sort: " then prefixed = prefixed + 1 end
        end
        return prefixed, table.concat(out, ", ")
    end
    local room = 16 + (#"UI_ZeD_Options_Find" * 10 + 16 + 140)
    local n, t = texts(room + #"Sort: Kind" * 10 + 20 + 30)
    check("SCREEN: short of room, the sort alone on all four", n == 0, t)
    n, t = texts(room + #"Sort: Newest added" * 10 + 20 + 30)
    check("SCREEN: with room for the longest, Sort: on all four", n == 4, t)
    ZeD.tr = keepTr
    w.sort = "kind"
    isSimple = true
    check("SCREEN: the Simple view stays A to Z", w:sortMode() == "name" and w:kindsOn() == false and ids(w:rows()) == ids(recs))
end

print("mods_sort_sim: " .. checks .. " checks, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
